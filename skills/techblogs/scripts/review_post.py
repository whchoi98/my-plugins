#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Make the review screen of a built techblogs post, and serve it on this machine.

Usage: python3 review_post.py <work-dir> [--blog <blog-repo>] [--port N] [--serve]

Reads <work-dir>/out/<slug>-report.html (run build_post.py first) and writes <work-dir>/review/:
  index.html             the review screen
  versions/NN/           one folder per version that was shown: the page, its figures and a digest
  published/             the post as it is in the blog repository, when the screen compares with it
  assets                 a link to the blog repository's assets (fonts), with --blog

The first run shows the built page alone and keeps it as version 01. A later run whose page differs from the
last kept version keeps it under the next number and shows the earlier version on the left and the new one on
the right. A run whose page is the same only writes the screen again. When no earlier version is kept and
--blog holds a post with the same slug, the published post goes on the left (a post that is being revised).
Each side names its reading time, chapters, tables and code boxes of the main layer, and folding boxes.

Every link of the screen is relative and the font addresses of the copied pages are made relative, so the
screen also opens behind the code-server port proxy (<code-server address>/proxy/<port>/index.html).

--blog   blog repository: its assets folder is linked for the fonts, and its copy of the post is the left side
         of the first screen. Nothing is written there.
--serve  serve <work-dir>/review with http.server bound to 127.0.0.1 and print the local address and the proxy
         path. The first free port from --port (default 4191) is used. The command stays in the foreground: run
         it in the background and stop it by its PID when the review is over. When a server started by an
         earlier run is still up, its address is printed and no second server is started.
Nothing is written into the skill folder or into the blog repository.
"""
import glob
import hashlib
import html
import http.server
import json
import os
import re
import shutil
import socket
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True  # importing check_post.py must not leave a __pycache__ in the skill folder
sys.path.insert(0, HERE)
import check_post  # noqa: E402  (the same parser and the same counts as the checker)

PORT = 4191
PORT_TRIES = 50

STYLE = """
:root{--bg:#f3f5f8;--ink:#15202b;--muted:#5a6774;--line:#d9e0e7;--surface:#fff;--link:#1d5bb8}
@media (prefers-color-scheme:dark){:root{--bg:#10161d;--ink:#e6edf3;--muted:#9aa7b4;--line:#2b3642;--surface:#18212b;--link:#7fb2f0}}
*{box-sizing:border-box}
html,body{height:100%}
body{margin:0;background:var(--bg);color:var(--ink);font-family:"NanumSquareOTF_ac","NanumSquare_ac","Apple SD Gothic Neo","Malgun Gothic",sans-serif;font-size:14px;display:grid;grid-template-rows:auto 1fr}
a{color:var(--link);text-decoration:none}
a:hover{text-decoration:underline}
header{padding:10px 16px;border-bottom:1px solid var(--line);background:var(--surface)}
h1{margin:0;font-size:16px}
header p{margin:4px 0 0;color:var(--muted)}
.cols{display:grid;grid-template-columns:1fr 1fr;min-height:0}
.cols.one{grid-template-columns:1fr}
.col{display:grid;grid-template-rows:auto 1fr;min-width:0;min-height:0;border-right:1px solid var(--line)}
.col h2{margin:0;padding:8px 16px;font-size:13.5px;background:var(--surface);border-bottom:1px solid var(--line)}
.col h2 span{font-weight:400;color:var(--muted)}
.col h2 a{float:right;font-weight:400}
iframe{width:100%;height:100%;border:0;background:var(--bg)}
@media (max-width:900px){.cols{grid-template-columns:1fr;grid-template-rows:1fr 1fr}.cols.one{grid-template-rows:1fr}}
"""


def die(msg):
    print("ERROR " + msg)
    sys.exit(1)


def digest(folder, slug):
    """What a version is: the bytes of the page and of every figure next to it."""
    h = hashlib.sha256()
    files = [os.path.join(folder, slug + "-report.html")]
    files += sorted(glob.glob(os.path.join(folder, slug + "-assets", "*")))
    for f in files:
        if os.path.isfile(f):
            h.update(os.path.basename(f).encode("utf-8") + b"\0")
            h.update(open(f, "rb").read())
    return h.hexdigest()


def keep(src, dst, slug, depth):
    """Copy a page and its figures into the review folder; the font addresses become relative to the review root."""
    if os.path.isdir(dst):
        shutil.rmtree(dst)
    os.makedirs(dst)
    page = open(os.path.join(src, slug + "-report.html"), encoding="utf-8").read()
    page = page.replace('url("/assets/', 'url("%sassets/' % ("../" * depth))
    open(os.path.join(dst, slug + "-report.html"), "w", encoding="utf-8").write(page)
    figures = os.path.join(src, slug + "-assets")
    if os.path.isdir(figures):
        shutil.copytree(figures, os.path.join(dst, slug + "-assets"))


def counts(page):
    """Reading time, chapters, tables and code boxes of the main layer, and folding boxes of the Korean side. The
    reference video part is not counted as a chapter (check_post.chapters)."""
    root = check_post.parse(open(page, encoding="utf-8").read())
    col = [n for n in root.find("div", "col") if "l-ko" in n.cls()]
    if not col:
        die("리포트 페이지가 아닙니다(div.col.l-ko가 없음): %s" % page)
    tables, code, folds = check_post.main_layer(col[0])
    return "읽는 시간 %d분, 챕터 %d개, 표 %d개, 코드 상자 %d개, 접는 상자 %d개" % (
        check_post.read_minutes(col[0]), len(check_post.chapters(root)), tables, code, folds)


def column(label, rel, note):
    return ('<div class="col"><h2>%s <span>%s</span><a href="%s" target="_blank" rel="noopener">새 창에서 열기</a></h2>'
            '<iframe src="%s" title="%s"></iframe></div>' % (html.escape(label), html.escape(note), rel, rel, html.escape(label)))


def listening(port):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(0.3)
        return s.connect_ex(("127.0.0.1", port)) == 0


def alive(pid):
    if pid <= 0:
        return False
    try:
        os.kill(pid, 0)
    except (OSError, ValueError):
        return False
    return True


def addresses(port, pid):
    print("로컬 주소: http://127.0.0.1:%d/index.html" % port)
    print("proxy 경로: <code-server 주소>/proxy/%d/index.html" % port)
    print("서버 PID: %d (127.0.0.1에만 열려 있습니다. 리뷰가 끝나면 kill %d 로 내립니다)" % (pid, pid))


def main():
    argv = sys.argv[1:]
    serve = "--serve" in argv
    if serve:
        argv.remove("--serve")
    opts = {}
    for name in ("--blog", "--port"):
        if name in argv[:-1]:  # the value after an option is not the work folder
            k = argv.index(name)
            opts[name] = argv[k + 1]
            del argv[k:k + 2]
    if len(argv) != 1 or argv[0].startswith("--"):
        raise SystemExit(__doc__)
    work = os.path.abspath(argv[0])
    skill = os.path.abspath(os.path.join(HERE, ".."))
    if os.path.commonpath([work, skill]) == skill:
        die("skill 폴더 안에는 쓰지 않습니다: %s" % work)
    try:
        port = int(opts.get("--port", PORT))
    except ValueError:
        die("--port는 숫자입니다: %s" % opts["--port"])
    if not 1024 <= port <= 65000:
        die("--port는 1024에서 65000 사이입니다: %d" % port)
    try:
        meta = json.load(open(os.path.join(work, "meta.json"), encoding="utf-8"))
    except (OSError, ValueError) as e:
        die("meta.json을 읽지 못했습니다: %s" % e)
    slug = str(meta.get("slug", ""))
    if not re.match(r"^[a-z0-9][a-z0-9-]*$", slug):
        die("meta.json: slug는 영문 소문자, 숫자, 하이픈만 씁니다.")
    out = os.path.join(work, "out")
    name = slug + "-report.html"
    if not os.path.isfile(os.path.join(out, name)):
        die("빌드한 페이지가 없습니다. build_post.py를 먼저 실행합니다: %s" % os.path.join(out, name))
    blog = os.path.abspath(opts["--blog"]) if "--blog" in opts else ""
    if blog and not os.path.isdir(os.path.join(blog, "docs", "techblog")):
        die("블로그 저장소의 docs/techblog 폴더가 없습니다: %s" % blog)

    review = os.path.join(work, "review")
    os.makedirs(os.path.join(review, "versions"), exist_ok=True)
    link = os.path.join(review, "assets")
    if blog and os.path.isdir(os.path.join(blog, "assets")):
        if os.path.islink(link):
            os.remove(link)
        if not os.path.exists(link):
            os.symlink(os.path.join(blog, "assets"), link)

    # versions: keep the built page when it differs from the last kept one
    kept = sorted(d for d in os.listdir(os.path.join(review, "versions")) if re.match(r"^\d{2,}$", d))
    now = digest(out, slug)
    last = ""
    if kept:
        try:
            last = open(os.path.join(review, "versions", kept[-1], "digest"), encoding="utf-8").read().strip()
        except OSError:
            last = ""
    if not kept or last != now:
        number = "%02d" % (int(kept[-1]) + 1 if kept else 1)
        folder = os.path.join(review, "versions", number)
        keep(out, folder, slug, 2)
        open(os.path.join(folder, "digest"), "w", encoding="utf-8").write(now + "\n")
        kept.append(number)
        print("버전 %s: 지금 빌드한 페이지를 보존했습니다." % number)
    else:
        print("버전 %s: 마지막으로 보존한 버전과 같습니다. 화면만 다시 만듭니다." % kept[-1])

    after = "versions/%s/%s" % (kept[-1], name)
    after_note = counts(os.path.join(review, "versions", kept[-1], name))
    title = html.escape(str((meta.get("title") or {}).get("ko", slug)))
    before = None
    lead = "지금 빌드한 페이지입니다. 고친 뒤에 다시 만들면 이 버전이 왼쪽에, 고친 버전이 오른쪽에 나란히 나옵니다."
    if len(kept) >= 2:
        before = ("이전 버전(%s)" % kept[-2], "versions/%s/%s" % (kept[-2], name),
                  counts(os.path.join(review, "versions", kept[-2], name)))
        lead = "왼쪽은 이전에 보여 드린 버전, 오른쪽은 고친 버전입니다. 두 쪽을 각각 스크롤해 비교합니다."
    elif blog:
        found = sorted(glob.glob(os.path.join(blog, "docs", "techblog", "*", name)))
        if found and digest(os.path.dirname(found[0]), slug) != now:
            keep(os.path.dirname(found[0]), os.path.join(review, "published"), slug, 1)
            before = ("게시본", "published/" + name, counts(os.path.join(review, "published", name)))
            lead = "왼쪽은 지금 게시된 글, 오른쪽은 고친 버전입니다. 두 쪽을 각각 스크롤해 비교합니다."
        elif found:
            lead = "지금 빌드한 페이지입니다. 블로그 저장소의 게시본과 같습니다."
    cols = (column(before[0], before[1], before[2]) if before else "") + column(
        "고친 버전(%s)" % kept[-1] if before else "초안(%s)" % kept[-1], after, after_note)
    earlier = ""
    if len(kept) > 2:
        earlier = " 그 앞의 버전: " + ", ".join('<a href="versions/%s/%s" target="_blank" rel="noopener">%s</a>' % (v, name, v)
                                           for v in kept[:-2]) + "."
    page = ("<!doctype html>\n<html lang=\"ko\">\n<head>\n<meta charset=\"utf-8\">\n"
            "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n<title>%s: 리뷰</title>\n<style>%s</style>\n"
            "</head>\n<body>\n<header>\n<h1>%s</h1>\n<p>%s%s</p>\n</header>\n<div class=\"cols%s\">\n%s\n</div>\n</body>\n</html>\n"
            % (title, STYLE, title, lead, earlier, "" if before else " one", cols))
    open(os.path.join(review, "index.html"), "w", encoding="utf-8").write(page)
    print("리뷰 화면: %s (%s)" % (os.path.join(review, "index.html"), "나란히 보기: 왼쪽 %s, 오른쪽 새 버전" % before[0] if before else "버전 하나"))
    print("  새 버전: " + after_note)
    if before:
        print("  %s: %s" % (before[0], before[2]))
    if not os.path.exists(link):
        print("글꼴: --blog가 없어 블로그의 글꼴 파일을 불러오지 못합니다. 글꼴이 설치되지 않은 브라우저에서는 대체 글꼴로 보입니다.")

    state = os.path.join(review, "server.json")
    try:
        running = json.load(open(state, encoding="utf-8"))
    except (OSError, ValueError):
        running = {}
    up = bool(running) and alive(int(running.get("pid", 0) or 0)) and listening(int(running.get("port", 0) or 0))
    if up:
        print("서버가 이미 실행 중입니다. 같은 주소에서 새 화면이 열립니다.")
        addresses(int(running["port"]), int(running["pid"]))
        return 0
    if not serve:
        print("화면을 열려면 --serve를 붙여 백그라운드로 실행합니다.")
        return 0
    class Quiet(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *a, **kw):
            super().__init__(*a, directory=review, **kw)

        def log_message(self, *a):
            pass

    # the first port from --port that can be bound; a port another process holds is passed over
    server = free = None
    for candidate in range(port, port + PORT_TRIES):
        try:
            server = http.server.ThreadingHTTPServer(("127.0.0.1", candidate), Quiet)
        except OSError:
            continue
        free = candidate
        break
    if server is None:
        die("%d번부터 %d개의 포트가 모두 사용 중입니다. --port로 다른 번호를 줍니다." % (port, PORT_TRIES))
    json.dump({"pid": os.getpid(), "port": free}, open(state, "w", encoding="utf-8"))
    if free != port:
        print("%d번 포트가 사용 중이어서 %d번을 씁니다." % (port, free))
    addresses(free, os.getpid())
    sys.stdout.flush()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
        if os.path.exists(state):
            os.remove(state)
    return 0


if __name__ == "__main__":
    sys.exit(main())
