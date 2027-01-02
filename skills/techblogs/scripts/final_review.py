#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""The final review of a built techblogs post: the work list of the review agent, and the check of its report.

Usage: python3 final_review.py <work-dir> --prepare [--evidence PATH ...] [--blog <blog-repo>] [--changes-only] [--no-fetch]
       python3 final_review.py <work-dir>

--prepare  start a round for the page in <work-dir>/out. check_post.py has to pass first. Writes <work-dir>/final-review/NN/:
             page.md            the page to read: Korean and English block by block, every item to verify under its id
             report.json        the form the review agent fills in
             request.json       what the check below compares the report with (not edited by anybody)
             check_post.txt, lint_prose.txt   what the two checkers say about this page
             pages/UNN.txt      the text of every linked page, fetched now
             <slug>-report.html, <slug>.md    the page as it was reviewed
           From the second round on, an item that did not change since the last complete round is settled, and the
           changed text is listed on top of page.md.
--evidence     a file or folder with what the post was measured from (logs, result files, manifests, notes); may be given
               more than once or with several paths, and is remembered for the next round
--blog         blog repository, passed on to check_post.py
--changes-only a post that is already published is corrected: what equals the published page in --blog is settled
--no-fetch     fetch no linked page (the agent reads them with its own tools)

Without --prepare the report of the last round is checked: every item has a result, a quotation given as evidence is
in the file it names, a calculation gives the value it states, a mismatch has a finding, and the page was not changed
after the review. The verdict is computed from the findings and printed as a table.
Exit code 0: 통과. 3: 수정 필요 (a blocking finding is open). 1: no complete review of the page in out/. 2: usage.

place_post.py places a post only when this check passes. The rules of the review are in references/final-review.md.
Nothing is written into the skill folder or the blog repository, and nothing but the address of a link is sent out.
"""
import ast
import datetime
import difflib
import glob
import hashlib
import http.client
import ipaddress
import json
import operator
import os
import re
import runpy
import shutil
import socket
import subprocess
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import urljoin, urlsplit

HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = os.path.dirname(HERE)
BLOG_SKILL = os.path.join(SKILL, "..", "aws-blog-skills", "scripts")
sys.dont_write_bytecode = True  # importing the neighbours must not leave a __pycache__ in the skill folder
sys.path.insert(0, HERE)
import check_post  # noqa: E402  (the same parser as the checker)
import review_post  # noqa: E402  (the same digest of a page and its figures as the review screen)

squash = check_post.squash

KINDS = {"T": "표", "P": "문단", "C": "코드 상자", "F": "그림", "U": "링크"}
SAME, DIFFERENT, MISSING, NOT_A_CLAIM = "일치", "불일치", "근거 없음", "해당 없음"
RESULTS = (SAME, DIFFERENT, MISSING, NOT_A_CLAIM)
# What is judged by reading, one row each in report.json (references/final-review.md has the same table)
READINGS = ("검사기 결과", "서두와 전개", "두 층과 분량", "제목과 번호", "문장과 용어", "그림과 코드 상자", "두 언어",
            "공개 범위", "내용 오류")
KEPT, BROKEN = "준수", "위반"
AREAS = ("규칙", "수치", "출처", "오류")
BLOCK, ADVICE = "차단", "권고"
SOLVED, WITHDRAWN, STILL, USER = "해결", "철회", "유지", "사용자 결정"
FOLLOWED = (SOLVED, WITHDRAWN, STILL, USER)
REVIEWERS = {"agent": "검수 에이전트", "self": "글을 쓴 세션(에이전트 없음)"}
QUOTE_MIN = 8  # characters: a bare number would be found in almost any file
ROUNDS = 3  # rounds with an open blocking finding before the user is asked
PICTURES = (".png", ".jpg", ".jpeg", ".gif", ".webp", ".svg", ".pdf")
READ_MAX = 64 * 1024 * 1024  # a quotation is looked up in this much of a file
PAGE_MAX = 5 * 1024 * 1024  # a linked page is read up to this size

LABEL = re.compile(r"^(?:표|그림|Table|Figure)\s\d+\.|^\d+\.\s")  # a caption label or a chapter number is no claim
NUMBER = re.compile(r"\d+(?:[.,]\d+)*")


def die(msg, code=1):
    print("ERROR " + msg)
    sys.exit(code)


def load(path):
    with open(path, encoding="utf-8-sig") as f:
        return json.load(f)


def save(path, data):
    with open(path, "w", encoding="utf-8") as f:
        f.write(json.dumps(data, ensure_ascii=False, indent=1) + "\n" if not isinstance(data, str) else data)


def slug_of(out):
    """The slug of the built post in a folder: the front matter file that has its report next to it."""
    found = [m[:-3] for m in glob.glob(os.path.join(out, "*.md")) if os.path.isfile(m[:-3] + "-report.html")]
    return os.path.basename(found[0]) if len(found) == 1 else None


def digest(out, slug):
    """The state of a built post: page, figures and front matter file."""
    with open(os.path.join(out, slug + ".md"), "rb") as f:
        return hashlib.sha256(review_post.digest(out, slug).encode() + f.read()).hexdigest()


# --- the items of a page ---------------------------------------------------------------------------------------------

def bare(text):
    """A block without its caption label or chapter number."""
    return LABEL.sub("", squash(text))


def numbers(text):
    return sorted(set(n.replace(",", "") for n in NUMBER.findall(bare(text))))


def blocks(col):
    """(kind, node) of a body column in reading order. A paragraph inside a table, a figure or a code box belongs to it."""
    for n in col.walk():
        if n.tag == "table":
            yield "T", n
        elif n.tag == "div" and "snippet" in n.cls():
            yield "C", n
        elif n.tag == "figure" and "fig" in n.cls():
            yield "F", n
        elif n.tag in ("p", "li", "h2", "h3", "summary", "dt", "dd") and not (
                n.inside("table") or n.inside("figure") or n.inside("div", "snippet")):
            yield "P", n


def words(kind, node):
    """The text of a block the way it is read."""
    if kind == "T":
        rows = [[squash(c.text()) for c in tr.kids if isinstance(c, check_post.Node) and c.tag in ("th", "td")]
                for tr in node.find("tr")]
        return "\n".join("| " + " | ".join(r) + " |" for r in rows)
    if kind == "C":
        return "\n".join(p.text().strip("\n") for p in node.find("pre"))
    if kind == "F":
        img = (node.find("img") or [check_post.Node("img")])[0].attrs
        return "%s\n파일: %s\nalt: %s" % (squash(" ".join(c.text() for c in node.find("figcaption"))), img.get("src", ""), img.get("alt", ""))
    return squash(node.text(skip=("ul", "ol", "p") if node.tag == "li" else ()))


def read_page(out, slug):
    """(blocks, links, note) of a built page. A block: kind, chapter, tag, fold, ko, en, sign, number (holds a digit)."""
    with open(os.path.join(out, slug + "-report.html"), encoding="utf-8") as f:
        root = check_post.parse(f.read())
    found, note = [], ""

    def add(kind, chapter, tag, ko, en, fold=False, files=()):
        h = hashlib.sha256("\0".join((kind, ko, en)).encode("utf-8"))
        for rel in files:
            path = os.path.join(out, rel)
            if os.path.isfile(path):
                with open(path, "rb") as f:
                    h.update(f.read())
        found.append({"kind": kind, "chapter": chapter, "tag": tag, "fold": fold, "ko": ko, "en": en, "sign": h.hexdigest(),
                      "number": bool(re.search(r"\d", bare(ko)))})

    # the head, the list card and the foot: Korean and English spans next to each other
    for m in root.find("meta"):
        if m.attrs.get("name") == "description":
            add("P", "목록 카드의 요약", "p", squash(m.attrs.get("content", "")), "")
    for where, tag, cls in (("제목", "h1", None), ("유형 줄", "span", "basis"), ("요약 문단", "p", "thesis"), ("요점", "ul", "facts"),
                            ("연재", "section", "series"), ("이어서 읽을 글", "ul", "next-list"), ("끝의 글", "footer", "foot")):
        for box in root.find(tag, cls):
            pairs = [[squash(s.text()) for s in box.find("span", c)] for c in ("l-ko", "l-en")]
            for i, ko in enumerate(pairs[0]):
                add("P", where, "p", ko, pairs[1][i] if len(pairs[0]) == len(pairs[1]) else "")
    # the two bodies: the same blocks in the same order
    cols = [[n for n in root.find("div", "col") if c in n.cls()] for c in ("l-ko", "l-en")]
    if not cols[0]:
        die("리포트 페이지가 아닙니다(div.col.l-ko가 없음): %s" % slug)
    ko, en = [list(blocks(c[0])) if c else [] for c in cols]
    paired = [(k, n.tag) for k, n in ko] == [(k, n.tag) for k, n in en]
    if not paired:
        note = "한국어와 영어의 블록 순서가 달라 짝을 짓지 못했습니다. 두 언어의 일치는 영어 본문 전체를 읽고 확인합니다."
    chapter = ""
    for i, (kind, n) in enumerate(ko):
        text = words(kind, n)
        if n.tag == "h2":
            chapter = text
        pair = words(*en[i]) if paired else ""
        srcs = [img.attrs.get("src", "") for node in (n, en[i][1] if paired else n) for img in node.find("img")] if kind == "F" else ()
        add(kind, chapter, n.tag, text, pair, n.inside(*check_post.FOLD), srcs)
    if not paired:
        for kind, n in en:
            add(kind, "영어 본문", n.tag, "", words(kind, n))
    # the links, with the sentences that lean on them
    links = {}
    for a in root.find("a"):
        url = a.attrs.get("href", "")
        if not re.match(r"^https?://", url):
            continue
        host = a.parent
        while host is not None and host.tag not in ("p", "li", "tr", "figcaption", "figure"):
            host = host.parent
        node = host or a
        text = squash(" | ".join(c.text() for c in node.kids if isinstance(c, check_post.Node)) if node.tag == "tr" else node.text())[:400]
        if text and text not in links.setdefault(url, []):
            links[url].append(text)
    return found, links, note


# --- the linked pages ------------------------------------------------------------------------------------------------

class PublicOnly(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if not public(newurl):
            raise urllib.error.URLError("redirect to an address that is not public")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def global_ip(text):
    """True for an address of the public internet; ValueError when the text is no IP address."""
    ip = ipaddress.ip_address(text.split("%")[0])
    return ip.is_global and not ip.is_multicast


def public(url):
    """http(s) and no literal private, loopback or link-local address. A name is checked by connect() when it is used."""
    p = urlsplit(url)
    if p.scheme not in ("http", "https") or not p.hostname:
        return False
    try:
        return global_ip(p.hostname)
    except ValueError:
        return True


def connect(address, timeout=None, source=None):
    """socket.create_connection for public addresses only: the name is resolved once, every address it has is checked, and
    the connection goes to a checked address, so that a second answer of the name server changes nothing. The user's
    own proxy is reached wherever it is; it resolves the names itself."""
    host, port = address
    proxies = [v if "://" in v else "http://" + v for k, v in urllib.request.getproxies().items() if k != "no"]
    if host in [urlsplit(v).hostname for v in proxies]:
        return socket.create_connection(address, timeout, source)
    found = [i[4] for i in socket.getaddrinfo(host, port, type=socket.SOCK_STREAM)]
    if not found or not all(global_ip(a[0]) for a in found):
        raise OSError("not a public address: %s" % host)
    for n, a in enumerate(found, 1):
        try:
            return socket.create_connection(a[:2], timeout, source)
        except OSError:
            if n == len(found):
                raise


class PublicHTTP(http.client.HTTPConnection):
    def __init__(self, *args, **kw):
        super().__init__(*args, **kw)
        self._create_connection = connect


class PublicHTTPS(http.client.HTTPSConnection):  # the certificate is still checked against the name
    def __init__(self, *args, **kw):
        super().__init__(*args, **kw)
        self._create_connection = connect


class OpenHTTP(urllib.request.HTTPHandler):
    def http_open(self, req):
        return self.do_open(PublicHTTP, req)


class OpenHTTPS(urllib.request.HTTPSHandler):
    def https_open(self, req):
        return self.do_open(PublicHTTPS, req, context=self._context)


def fetch(url, tools, frames=True):
    """(state, note, title, text) of a linked page. The states are those of check_urls.py. A page that shows its text in a
    frame of its own site (a post of this blog) is read with that frame."""
    if tools["skip"](url) or not public(url):
        return "SKIP", "예시 주소이거나 공개 주소가 아닙니다", "", ""
    req = urllib.request.Request(url, headers={  # a page made by its script may answer 404 without the Accept header
        "User-Agent": tools["UA"], "Accept": "text/html,application/xhtml+xml,*/*;q=0.8", "Accept-Language": "ko,en;q=0.8"})
    try:
        with urllib.request.build_opener(PublicOnly, OpenHTTP, OpenHTTPS).open(req, timeout=20) as r:
            final, kind, body = r.geturl(), r.headers.get_content_type(), r.read(PAGE_MAX)
            charset = r.headers.get_content_charset() or "utf-8"
    except urllib.error.HTTPError as e:
        return "FAIL", "HTTP %d" % e.code, "", ""
    except Exception as e:  # DNS, TLS, timeout
        return "ERROR", "%s: %s" % (type(e).__name__, e), "", ""
    title, text = "", ""
    if kind.startswith("text/") or kind.endswith(("json", "xml")):
        try:
            text = body.decode(charset, "replace")
        except LookupError:
            text = body.decode("utf-8", "replace")
        if "html" in kind:
            root = check_post.parse(re.sub(r"(?is)<(script|style|noscript|svg)\b.*?</\1\s*>", " ", text))
            title = squash(" ".join(t.text() for t in root.find("title")[:1]))
            text = "\n".join(s for s in (squash(x) for x in check_post.strings(root, skip=())) if s)
            inner = [urljoin(final, f.attrs.get("src") or "") for f in root.find("iframe")] if frames else []
            for src in [s for s in inner if urlsplit(s)[:2] == urlsplit(final)[:2]][:3]:
                text += "\n" + fetch(src, tools, False)[3]
    state = "OK" if tools["norm"](final) == tools["norm"](url) else "REDIRECT"
    return state, "" if state == "OK" else final, title, text


def fetch_all(links, folder, want):
    """Save the text of every linked page as pages/UNN.txt; one row per link."""
    tools = runpy.run_path(os.path.join(BLOG_SKILL, "check_urls.py"))
    os.makedirs(os.path.join(folder, "pages"))
    urls = list(links)
    with ThreadPoolExecutor(max_workers=8) as pool:
        got = list(pool.map(lambda u: fetch(u, tools), urls)) if want else [("-", "받지 않았습니다(--no-fetch)", "", "")] * len(urls)
    rows = []
    for i, (url, (state, why, title, text)) in enumerate(zip(urls, got), 1):
        rel = ""
        if len(text) >= 200:  # less is a page that is written by its script: the agent opens it with its own tools
            rel = "pages/U%02d.txt" % i
            save(os.path.join(folder, rel), "%s\n%s\n\n%s\n" % (url, title, text))
        elif state == "OK":
            why = "글을 뽑지 못했습니다. WebFetch로 엽니다"
        rows.append({"id": "U%02d" % i, "url": url, "state": state, "note": why, "title": title, "file": rel, "said": links[url]})
    return rows


# --- rounds ----------------------------------------------------------------------------------------------------------

def rounds(work):
    return sorted(d for d in glob.glob(os.path.join(work, "final-review", "[0-9][0-9]")) if os.path.isfile(os.path.join(d, "request.json")))


def last_complete(work):
    """(folder, result of judge) of the newest round whose report is complete, or None."""
    for d in reversed(rounds(work)):
        issues, result = judge(work, d)
        if not issues:
            return d, result
    return None


def published(blog, slug):
    """The folder of the blog repository that holds the post, or None."""
    found = glob.glob(os.path.join(blog, "docs", "techblog", "*", slug + "-report.html"))
    return os.path.dirname(found[0]) if found else None


def prepare(work, opts):
    out = os.path.join(work, "out")
    slug = slug_of(out)
    if not slug:
        die("빌드한 글이 없습니다. build_post.py를 먼저 실행합니다: %s" % out)
    if os.path.realpath(work).startswith(os.path.realpath(SKILL) + os.sep):
        die("skill 폴더 안에는 쓰지 않습니다: %s" % work)
    page = os.path.join(out, slug + "-report.html")
    blog = opts["blog"]
    if opts["changes"] and not (blog and published(blog, slug)):
        die("--changes-only는 블로그 저장소에 이미 있는 글에 씁니다. --blog에 그 글이 없습니다: %s" % slug)
    checked = subprocess.run([sys.executable, os.path.join(HERE, "check_post.py"), page] + (["--blog", blog] if blog else []),
                             capture_output=True, text=True, encoding="utf-8")
    if checked.returncode:
        print(checked.stdout)
        die("check_post.py를 통과한 글만 검수합니다. ERROR를 고치고 다시 빌드합니다.")
    state = digest(out, slug)
    done = rounds(work)
    if done and load(os.path.join(done[-1], "request.json"))["page"] == state:
        # an open finding may be answered with new evidence or an objection and without a change of the page: a new round
        issues, last = judge(work, done[-1])
        if issues or not last["open"]:
            print("%s회차가 이 페이지의 것입니다. %s" % (os.path.basename(done[-1]), "report.json을 이어서 채웁니다: " + done[-1] if issues
                                           else "통과한 검수이므로 새 회차를 만들지 않습니다."))
            return 0
    before = last_complete(work)
    evidence = [os.path.abspath(p) for p in opts["evidence"]]
    for p in evidence:
        if not os.path.exists(p):
            die("근거 자료가 없습니다: %s" % p)
    for p in load(os.path.join(done[-1], "request.json"))["evidence"] if done else []:
        if p not in evidence and os.path.exists(p):
            evidence.append(p)

    found, links, note = read_page(out, slug)
    # what is settled: the items of the last complete round, or the published page when only the changes are reviewed
    settled, old = {}, []
    if before:
        settled = {i["sign"]: "앞 회차에서 결정" if i["id"] in before[1]["decided"] else i["settled"] or "앞 회차에서 확인"
                   for i in before[1]["request"]["items"] if i["id"] in before[1]["settled"]}
        old = read_page(before[0], slug)[0]
    if opts["changes"]:
        there = published(blog, slug)
        pub, pub_links, _ = read_page(there, slug)
        for b in pub:
            settled.setdefault(b["sign"], "게시본과 같음")
        for url, said in pub_links.items():
            settled.setdefault(link_sign(url, said), "게시본과 같음")
        old = old or pub
    folder = os.path.join(work, "final-review", "%02d" % (len(done) + 1))
    os.makedirs(folder)
    shutil.copyfile(page, os.path.join(folder, slug + "-report.html"))
    shutil.copyfile(os.path.join(out, slug + ".md"), os.path.join(folder, slug + ".md"))
    if os.path.isdir(os.path.join(out, slug + "-assets")):
        shutil.copytree(os.path.join(out, slug + "-assets"), os.path.join(folder, slug + "-assets"))
    save(os.path.join(folder, "check_post.txt"), checked.stdout)
    ko = os.path.join(folder, "ko.md")
    check_post.dump_ko(check_post.parse(open(page, encoding="utf-8").read()), ko)
    lint = subprocess.run([sys.executable, os.path.join(BLOG_SKILL, "lint_prose.py"), ko], capture_output=True, text=True, encoding="utf-8")
    save(os.path.join(folder, "lint_prose.txt"), lint.stdout)

    count, items, lines = dict.fromkeys(KINDS, 0), [], []
    chapter = None
    for b in found:
        if b["chapter"] != chapter:
            chapter = b["chapter"]
            lines.append("## " + (chapter or "(제목 없는 챕터)"))
        head = ""
        if b["kind"] != "P" or b["number"]:
            count[b["kind"]] += 1
            name = "%s%02d" % (b["kind"], count[b["kind"]])
            why = settled.get(b["sign"], "")
            items.append({"id": name, "kind": b["kind"], "chapter": b["chapter"], "sign": b["sign"], "settled": why, "text": squash(b["ko"] or b["en"])[:80]})
            ko_n, en_n = numbers(b["ko"]), numbers(b["en"])
            head = "**[%s]** %s%s%s" % (name, KINDS[b["kind"]], ", 접는 상자 안" if b["fold"] else "", ", " + why if why else "")
            if b["en"] and b["ko"] and ko_n != en_n:
                head += " (두 언어의 숫자가 다름: 한국어에만 %s, 영어에만 %s)" % (
                    ", ".join(n for n in ko_n if n not in en_n) or "없음", ", ".join(n for n in en_n if n not in ko_n) or "없음")
        fence = b["kind"] == "C"
        body = [("```\n%s\n```" % t if fence else t) for t in (b["ko"], b["en"]) if t]
        lines.append("\n\n".join(([head] if head else []) + body))
    rows = fetch_all(links, folder, opts["fetch"])
    lines.append("## 링크")
    for r in rows:
        sign = link_sign(r["url"], r["said"])
        why = settled.get(sign, "")
        items.append({"id": r["id"], "kind": "U", "chapter": "링크", "sign": sign, "settled": why, "text": r["url"], "state": r["state"]})
        lines.append("\n".join(["**[%s]** %s%s" % (r["id"], r["url"], ", " + why if why else ""),
                                "상태: %s%s" % (r["state"], " (%s)" % r["note"] if r["note"] else ""),
                                "페이지 제목: %s" % (r["title"] or "-"), "받은 글: %s" % (r["file"] or "-")]
                               + ["글에서 쓴 곳: " + s for s in r["said"]]))
    todo = [i for i in items if not i["settled"]]
    top = ["# 최종 검수 %d회차: %s" % (len(done) + 1, slug),
           "확인할 항목 %d개(%s). 이미 확인한 항목 %d개." % (len(todo), tally(todo), len(items) - len(todo)),
           "근거 자료: " + (", ".join(evidence) or "없음")]
    if note:
        top.append(note)
    # the open findings of the last round, with their items under the ids of this round
    # an item that was changed is found by its place: the same id, when the round has as many items of that kind as before
    now, was = {i["sign"]: i["id"] for i in items}, before[1]["request"]["items"] if before else []
    place = {(i["id"], i["chapter"]) for i in items if count_of(items, i["kind"]) == count_of(was, i["kind"])}
    then = {i["id"]: now.get(i["sign"]) or (i["id"] if (i["id"], i["chapter"]) in place else None) for i in was}
    still = [dict(f, items=[then[i] for i in f.get("items") or [] if then.get(i)]) for f in before[1]["open"]] if before else []
    if still:
        top.append("## 앞 회차의 차단 지적")
        top += ["**%s** [%s] %s (항목: %s)\n원문: %s\n문제: %s\n수정안: %s" % (
            f["id"], f["area"], f["where"], ", ".join(f["items"]) or "바뀌었거나 없음", squash(str(f.get("quote") or "-")), f["problem"], f["fix"]) for f in still]
    changed = differences(old, found) if (before or opts["changes"]) else []
    if changed:
        top += ["## %s 뒤에 바뀐 글" % ("앞 회차" if before else "게시본")] + changed
    save(os.path.join(folder, "page.md"), "\n\n".join(top + lines) + "\n")
    save(os.path.join(folder, "request.json"), {
        "round": len(done) + 1, "date": datetime.date.today().isoformat(), "slug": slug, "page": state, "evidence": evidence,
        "items": items, "previous": still})
    save(os.path.join(folder, "report.json"), {
        "round": len(done) + 1, "page": state, "reviewer": "",
        "previous": [{"id": f["id"], "status": "", "note": ""} for f in still],
        "checks": [], "readings": [{"name": n, "result": "", "note": ""} for n in READINGS], "findings": []})
    print("최종 검수 %d회차: %s" % (len(done) + 1, folder))
    print("  확인할 항목 %d개 (%s), 이미 확인한 항목 %d개" % (len(todo), tally(todo), len(items) - len(todo)))
    print("  앞 회차의 차단 지적 %d개" % len(still) if before else "  첫 회차")
    print("  근거 자료: %s" % (", ".join(evidence) or "없음"))
    if not evidence and any(i["kind"] != "U" for i in todo) and any(b["chapter"] == "유형 줄" and b["ko"].startswith(check_post.BASIS_KO[0]) for b in found):
        print("WARN  직접 테스트한 글인데 근거 자료가 없습니다. 로그, 결과 파일, 매니페스트의 위치를 --evidence로 줍니다.")
    for r in rows:
        if r["state"] not in ("OK", "-", "SKIP"):
            print("  [%s] %s %s" % (r["state"], r["url"], r["note"]))
    return 0


def link_sign(url, said):
    return hashlib.sha256("\0".join(["U", url] + said).encode("utf-8")).hexdigest()


def differences(old, new):
    """The blocks that differ between two versions of the page, as Markdown."""
    a, b = [[(x["ko"], x["en"]) for x in side] for side in (old, new)]
    out = []
    for op, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        rows = []
        for n, name in enumerate(("한국어", "영어")):
            was, now = [" / ".join(squash(pair[n]) for pair in part if pair[n]) for part in (a[i:j], b[k:m])]
            if was == now:
                rows.append("- %s: 바뀌지 않음" % name if now else "")
            else:
                rows.append("- 이전(%s): %s\n- 지금(%s): %s" % ((name, around(was, now)) + (name, around(now, was))))
        out.append("\n".join(r for r in rows if r))
    return out


def around(text, other):
    """The part of a text that differs from the other one, with what stands next to it."""
    start = len(os.path.commonprefix([text, other]))
    same = len(os.path.commonprefix([text[start:][::-1], other[start:][::-1]]))
    first, last = max(0, start - 80), min(len(text), len(text) - same + 80)
    return ("…" if first else "") + text[first:last][:1500] + ("…" if last < len(text) or last - first > 1500 else "") or "(없음)"


def count_of(items, kind):
    return sum(i["kind"] == kind for i in items)


def tally(items):
    n = {k: count_of(items, k) for k in KINDS}
    return ", ".join("%s %d" % (KINDS[k], v) for k, v in n.items() if v) or "없음"


# --- the check of a report -------------------------------------------------------------------------------------------

OPERATORS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv, ast.Pow: operator.pow,
             ast.USub: operator.neg, ast.UAdd: operator.pos}
CALLS = {"sum": lambda *v: sum(v), "min": min, "max": max, "avg": lambda *v: sum(v) / len(v)}


def compute(node):
    """The value of an arithmetic expression: numbers, + - * / **, parentheses, sum(), min(), max(), avg()."""
    if isinstance(node, ast.Expression):
        return compute(node.body)
    if isinstance(node, ast.Constant) and type(node.value) in (int, float):
        return node.value
    if isinstance(node, ast.BinOp) and type(node.op) in OPERATORS:
        a, b = compute(node.left), compute(node.right)
        if isinstance(node.op, ast.Pow) and (abs(b) > 64 or abs(a) > 1e6):
            raise ValueError("too large")
        return OPERATORS[type(node.op)](a, b)
    if isinstance(node, ast.UnaryOp) and type(node.op) in OPERATORS:
        return OPERATORS[type(node.op)](compute(node.operand))
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id in CALLS and node.args and not node.keywords:
        return CALLS[node.func.id](*[compute(a) for a in node.args])
    raise ValueError("not arithmetic")


def wrong_sum(expression, value):
    """Why a calculation does not give the stated value, or "". The value is right when it is the result rounded to its decimals."""
    stated = str(value).replace(",", "").strip()
    try:
        got = compute(ast.parse(str(expression).replace(",", ", "), mode="eval"))
        step = 10.0 ** -(len(stated.split(".")[1]) if "." in stated else 0)
        return "" if abs(got - float(stated)) <= step / 2 + 1e-9 * abs(got) else "%s의 값은 %.6g입니다. 적은 값은 %s입니다" % (expression, got, stated)
    except (ValueError, SyntaxError, ZeroDivisionError, OverflowError, TypeError):
        return "계산식을 읽지 못했습니다: %s = %s" % (expression, value)


class Files:
    """Looks up quotations; every file is read once."""

    def __init__(self, work):
        self.work, self.seen = os.path.realpath(work), {}

    def own(self, path):
        """True for a file that is the post itself: text of the post is no evidence for the post."""
        rel = os.path.relpath(os.path.realpath(path), self.work)
        parts = rel.split(os.sep)
        if parts[0] == "final-review":
            return len(parts) < 4 or parts[2] != "pages"
        return parts[0] in ("out", "review", "images") or rel in ("meta.json", "ko.body.html", "en.body.html", "ko.md")

    def holds(self, path, quote):
        if path not in self.seen:
            with open(path, "rb") as f:
                self.seen[path] = squash(f.read(READ_MAX).decode("utf-8", "replace"))
        return squash(quote) in self.seen[path]


def judge(work, folder):
    """(issues, result) of a round. No issues: the report is complete and says what its evidence supports."""
    issues = []
    say = issues.append
    request = load(os.path.join(folder, "request.json"))
    try:
        report = load(os.path.join(folder, "report.json"))
        assert isinstance(report, dict)
        for key in ("previous", "checks", "readings", "findings"):
            assert isinstance(report.get(key), list) and all(isinstance(x, dict) for x in report[key])
    except (OSError, ValueError, AssertionError) as e:
        return ["report.json을 읽지 못했습니다(키: previous, checks, readings, findings): %s" % (e or "형식이 다름")], None
    if (report.get("round"), report.get("page")) != (request["round"], request["page"]):
        say("report.json의 round와 page는 바꾸지 않습니다.")
    if report.get("reviewer") not in REVIEWERS:
        say('reviewer는 "agent"나 "self"입니다.')
    slug, files, by_eye = request["slug"], Files(work), []
    items = {i["id"]: i for i in request["items"]}
    page = read_page(folder, slug)[0]
    with open(os.path.join(folder, slug + ".md"), encoding="utf-8") as f:
        text = squash(" ".join(b["ko"] + " " + b["en"] for b in page) + " " + " ".join(i["text"] for i in request["items"]) + " " + f.read())

    # findings
    ids, about, broken = set(), set(), set()
    for f in report["findings"]:
        name = str(f.get("id", ""))
        if not re.match(r"^%d-\d+$" % request["round"], name) or name in ids:
            say("지적의 id는 '%d-1'처럼 회차와 번호이고 겹치지 않습니다: %s" % (request["round"], name or "(없음)"))
        ids.add(name)
        if f.get("level") not in (BLOCK, ADVICE) or f.get("area") not in AREAS:
            say("%s: level은 %s, %s이고 area는 %s 가운데 하나입니다." % (name, BLOCK, ADVICE, ", ".join(AREAS)))
        for key in ("where", "problem", "fix"):
            if not str(f.get(key) or "").strip():
                say("%s: %s가 비어 있습니다." % (name, key))
        quote = squash(str(f.get("quote") or ""))
        if quote and quote not in text:
            say("%s: 글에 없는 문장을 인용했습니다: %s" % (name, quote[:60]))
        for i in f.get("items") or []:
            if i not in items:
                say("%s: 없는 항목입니다: %s" % (name, i))
            elif f.get("level") == BLOCK:
                about.add(i)
        if f.get("reading"):
            broken.add(f["reading"])

    # items: one result each, with evidence that is there
    result, proof = {}, {}
    for n, c in enumerate(report["checks"], 1):
        names, verdict = c.get("items") or [], c.get("result")
        label = ", ".join(map(str, names[:4])) + (" 외" if len(names) > 4 else "") or "checks의 %d번째" % n
        if verdict not in RESULTS:
            say("%s: result는 %s 가운데 하나입니다." % (label, ", ".join(RESULTS)))
        for i in names:
            if i not in items:
                say("없는 항목입니다: %s" % i)
            elif i in result:
                say("%s: 결과가 두 번 있습니다." % i)
            else:
                result[i], proof[i] = verdict, c.get("evidence") or []
        if verdict == NOT_A_CLAIM and not str(c.get("note") or "").strip():
            say("%s: '%s'이면 note에 이유를 씁니다." % (label, NOT_A_CLAIM))
        if verdict == SAME and not c.get("evidence"):
            say("%s: '%s'이면 evidence가 있어야 합니다." % (label, SAME))
        for e in c.get("evidence") or []:
            if not isinstance(e, dict):
                say("%s: evidence의 항목은 file, url, item, calc 가운데 하나를 갖는 객체입니다." % label)
                continue
            quote = squash(str(e.get("quote") or ""))
            if "file" in e:
                path = os.path.join(folder, str(e["file"]))  # an absolute path stays as it is
                if not os.path.isfile(path):
                    say("%s: 근거 파일이 없습니다: %s" % (label, e["file"]))
                elif files.own(path):
                    say("%s: 글 자체는 근거가 되지 않습니다: %s" % (label, e["file"]))
                elif len(quote) < QUOTE_MIN:
                    say("%s: 인용은 %d자 이상입니다. 값이 있는 줄을 옮깁니다: %s" % (label, QUOTE_MIN, quote or "(없음)"))
                elif path.lower().endswith(PICTURES):
                    by_eye.append("%s %s" % (label, e["file"]))
                elif not files.holds(path, quote):
                    say("%s: 근거 파일에 없는 인용입니다: %s: %s" % (label, e["file"], quote[:60]))
            elif "url" in e:
                if not re.match(r"^https?://", str(e["url"])) or len(quote) < QUOTE_MIN:
                    say("%s: url 근거에는 주소와 %d자 이상의 인용이 있어야 합니다." % (label, QUOTE_MIN))
                by_eye.append("%s %s" % (label, e["url"]))
            elif "calc" in e:
                why = wrong_sum(e["calc"], e.get("value"))
                if why:
                    say("%s: %s" % (label, why))
            elif "item" in e:
                if e["item"] not in items:
                    say("%s: 없는 항목을 근거로 적었습니다: %s" % (label, e["item"]))
            else:
                say("%s: evidence에는 file, url, item, calc 가운데 하나가 있어야 합니다." % label)

    def grounded(i, path=()):
        """An item is grounded in a file or a page, directly or through another item that is."""
        if items[i]["settled"] and i not in result:
            return True
        if i in path or result.get(i) != SAME:
            return False
        ev = [e for e in proof[i] if isinstance(e, dict)]
        return any("file" in e or "url" in e for e in ev) or any(e.get("item") in items and grounded(e["item"], path + (i,)) for e in ev)

    left = [i for i in items if i not in result and not items[i]["settled"]]
    if left:
        say("결과가 없는 항목 %d개: %s" % (len(left), ", ".join(left[:12]) + (" 외" if len(left) > 12 else "")))
    old = {f["id"]: f for f in request["previous"]}
    said = {p.get("id"): p for p in report["previous"]}
    decided = {i for n in old for i in old[n]["items"] if (said.get(n) or {}).get("status") in (WITHDRAWN, USER)}
    about |= {i for n in old for i in old[n]["items"] if (said.get(n) or {}).get("status") == STILL}  # the old finding says it
    for i, verdict in result.items():
        if verdict == SAME and proof[i] and not grounded(i):
            say("%s: 계산식이나 다른 항목만 적었습니다. 그 끝에 파일이나 문서의 인용이 있어야 합니다." % i)
        if verdict in (DIFFERENT, MISSING) and i not in about and i not in decided:
            say("%s: '%s'이면 그 항목을 items에 적은 %s 지적이 있어야 합니다." % (i, verdict, BLOCK))
        if verdict == SAME and items[i]["kind"] == "U" and items[i].get("state") in ("FAIL", "ERROR", "REDIRECT"):
            row = [c for c in report["checks"] if i in (c.get("items") or [])][0]
            if not str(row.get("note") or "").strip():
                say("%s: 링크 상태가 %s입니다. 어떻게 확인했는지 note에 씁니다." % (i, items[i]["state"]))

    # readings: one row each, with what was looked at
    rows = {r.get("name"): r for r in report["readings"]}
    for name in READINGS:
        r = rows.get(name) or {}
        if r.get("result") not in (KEPT, BROKEN, NOT_A_CLAIM) or not str(r.get("note") or "").strip():
            say("readings의 '%s': result(%s, %s, %s)와 note(무엇을 보았는지)를 채웁니다." % (name, KEPT, BROKEN, NOT_A_CLAIM))
        elif r["result"] == BROKEN and name not in broken:
            say("readings의 '%s'이 %s이면 reading에 그 이름을 적은 지적이 있어야 합니다." % (name, BROKEN))
    for name in sorted(map(str, broken - set(READINGS))):
        say("지적의 reading은 readings의 이름입니다: %s" % name)

    # what the last round left open
    for name in old:
        p = said.get(name) or {}
        if p.get("status") not in FOLLOWED:
            say("previous의 %s: status는 %s 가운데 하나입니다." % (name, ", ".join(FOLLOWED)))
        elif p["status"] in (WITHDRAWN, USER) and not str(p.get("note") or "").strip():
            say("previous의 %s: '%s'이면 note에 %s 씁니다." % (name, p["status"], "사용자의 말을" if p["status"] == USER else "이유를"))
    still = [old[n] for n in old if (said.get(n) or {}).get("status") == STILL]
    still += [f for f in report["findings"] if f.get("level") == BLOCK]
    settled = {i for i in items if i in decided or result.get(i, SAME if items[i]["settled"] else None) in (SAME, NOT_A_CLAIM)}
    return issues, {"request": request, "report": report, "open": still, "result": result, "settled": settled, "decided": decided,
                    "by_eye": by_eye}


def check(work, out=None):
    """(exit code, lines) for the last round of a work folder and the page in out/."""
    out = out or os.path.join(work, "out")
    slug = slug_of(out)
    done = rounds(work)
    if not slug:
        return 1, ["빌드한 글이 없습니다: %s" % out]
    if not done:
        return 1, ["최종 검수를 한 기록이 없습니다. final_review.py --prepare로 시작합니다."]
    issues, r = judge(work, done[-1])
    if issues:
        return 1, ["%s회차의 report.json이 완성되지 않았습니다: %s" % (os.path.basename(done[-1]), done[-1])] + ["  [!] " + i for i in issues]
    request, report = r["request"], r["report"]
    if (request["slug"], request["page"]) != (slug, digest(out, slug)):
        return 1, ["검수한 뒤에 글이 바뀌었습니다. final_review.py --prepare로 바뀐 부분을 검수할 회차를 만듭니다."]
    failed = bool(r["open"])
    lines = ["최종 검수 %d회차: %s (%s, %s)" % (request["round"], "수정 필요" if failed else "통과", REVIEWERS[report["reviewer"]], request["date"]),
             "| 영역 | 확인한 것 | 결과 |", "|---|---|---|"]

    def results(kinds):
        mine = [i for i in request["items"] if i["kind"] in kinds]
        n = {v: sum(r["result"].get(i["id"]) == v for i in mine) for v in RESULTS}
        for i in mine:
            if i["id"] not in r["result"]:
                n[i["settled"]] = n.get(i["settled"], 0) + 1
        return "| %s | %s |" % (tally(mine), ", ".join("%s %d" % kv for kv in n.items() if kv[1]) or "-")

    found = lambda area: [f for f in report["findings"] if f["area"] == area]
    named = {x["name"]: x["result"] for x in report["readings"]}
    lines.append("| 규칙 | 읽고 판단한 항목 %d개 | %s, 지적 %d |" % (
        len(READINGS), ", ".join("%s %d" % (v, list(named.values()).count(v)) for v in (KEPT, BROKEN, NOT_A_CLAIM) if v in named.values()), len(found("규칙"))))
    lines.append("| 수치와 테스트 자료 " + results("TPCF"))
    lines.append("| 참조 자료 " + results("U"))
    lines.append("| 오류 | 본문 전체 | 지적 %d |" % len(found("오류")))
    for f in r["open"]:
        lines.append("차단 %s [%s] %s: %s 수정안: %s" % (f["id"], f["area"], f["where"], squash(f["problem"]), squash(f["fix"])))
    for f in report["findings"]:
        if f["level"] == ADVICE:
            lines.append("권고 %s [%s] %s: %s 수정안: %s" % (f["id"], f["area"], f["where"], squash(f["problem"]), squash(f["fix"])))
    for p in report["previous"]:
        if p.get("status") in (WITHDRAWN, USER):
            lines.append("앞 회차의 지적 %s: %s. %s" % (p["id"], p["status"], squash(p["note"])))
    if r["by_eye"]:
        lines.append("스크립트가 인용을 대조하지 못한 근거 %d건(그림이나 웹 문서를 에이전트가 직접 읽음): %s" % (
            len(r["by_eye"]), "; ".join(r["by_eye"][:6]) + (" 외" if len(r["by_eye"]) > 6 else "")))
    if failed and sum(1 for d in done if not judge(work, d)[0] and judge(work, d)[1]["open"]) >= ROUNDS:
        lines.append("차단 지적이 %d회차 동안 남았습니다. 더 고치지 않고 남은 지적을 사용자에게 보여 주고 결정을 받습니다." % ROUNDS)
    return 3 if failed else 0, lines


def main(argv):
    opts = {"evidence": [], "blog": None, "changes": False, "fetch": True}
    start, rest = False, []
    while argv:
        a = argv.pop(0)
        if a in ("--evidence", "--blog"):
            if not argv or argv[0].startswith("--"):
                die("%s 뒤에 경로가 있어야 합니다." % a, 2)
            if a == "--blog":
                opts["blog"] = os.path.abspath(argv.pop(0))
                continue
            opts["evidence"].append(argv.pop(0))
            while rest and argv and not argv[0].startswith("--"):  # several paths after one --evidence
                opts["evidence"].append(argv.pop(0))
        elif a == "--prepare":
            start = True
        elif a == "--changes-only":
            opts["changes"] = True
        elif a == "--no-fetch":
            opts["fetch"] = False
        elif a.startswith("--"):
            die("없는 옵션입니다: %s" % a, 2)
        else:
            rest.append(a)
    if len(rest) != 1 or not os.path.isdir(rest[0]):
        print(__doc__.strip())
        return 2
    work = os.path.abspath(rest[0])
    if start:
        return prepare(work, opts)
    code, lines = check(work)
    print("\n".join(lines))
    return code


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
