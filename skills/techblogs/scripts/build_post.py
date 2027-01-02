#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Build a techblogs post from a work folder.

Usage: python3 build_post.py <work-dir> [--out DIR]

Reads <work-dir>/meta.json, ko.body.html, en.body.html and images/, fills ../assets/template.html and
writes, under --out (default <work-dir>/out). A "video" in meta.json becomes the reference video part: the last
chapter of both bodies, right above the references (the thumbnail as a link, and the link under the video's title).
A "related" list (two or three posts of this blog to read next) and a "series" (the parts of a series) become parts
of their own between the last chapter and the references.
Deliverables:
  <slug>-report.html   the bilingual report page (style and script copied from the template unchanged)
  <slug>.md            the front matter file of the blog's report layout
  <slug>-assets/       the images the page refers to
Nothing is written into the skill folder. Exit code 1 when a required value is missing.
"""
import html
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TEMPLATE = os.path.join(HERE, "..", "assets", "template.html")
SITE = "https://whchoi98.github.io"
READ_CHARS_PER_MIN = 700  # reading time: characters of the Korean body per minute (check_post.py uses the same value)
# The reading time counts the main layer only: what a reader passes without opening a folding box (details.more).
# check_post.py leaves the same element out (references/writing-rules.md, "2층 구조").
FOLD = re.compile(r'<details class="more">.*?</details>', re.S)


# The storylines a new post can follow (references/storylines.md); design-spec.md lists the same keys
STORYLINES = ("qa", "troubleshoot", "measure", "compare", "build", "anatomy", "change", "retro", "scenario")
# The kinds of post that carry elements of their own (references/storylines.md, "기능 테스트 글"): a feature-test post
# opens with an introduction of the feature and closes with a table of use cases. check_post.py reads the kind and the
# storyline from the basis line of the head (data-kind, data-storyline).
KINDS = ("feature",)


def die(msg):
    print("ERROR " + msg)
    sys.exit(1)


def esc(s):
    return html.escape(str(s), quote=False)


def attr(s):
    return html.escape(str(s), quote=True)


# The line at the top of a new post that says what it rests on (references/writing-rules.md, "근거").
# check_post.py reads the Korean words (BASIS_KO there).
BASIS = {"test": ("직접 테스트", "Tested first-hand"), "docs": ("문서 정리", "From the documentation")}
# The notice under the date row of a post written for this blog (2026-12-06). A post republished from the AWS blog
# (meta.json has origin.url) carries none. check_post.py reads the Korean sentence (NOTICE_KO there).
NOTICE = ("이 글은 AWS의 공식 입장과 무관하며 개인이 테스트한 환경과 결과입니다.",
          "This post does not represent the official position of AWS. It reports the environment and the results of the "
          "author's own tests.")
# A chapter number is written in front of the title, inside the h2: <h2>1. 제목</h2> (2026-12-06). The small number
# above the title (p.eyebrow) is no longer used; check_post.py checks the order of the numbers.
EYEBROW = '<p class="eyebrow">'
# The reference video part (user rule of 2026-12-15): a video the post refers to is not a sentence in a chapter and
# not a row of the references. meta.json "video" becomes a part of its own right above the references: the last
# chapter of both bodies, with a one-line finding, the thumbnail as a figure that links to the video, and the link
# under the video's own title. check_post.py knows the part by the linked thumbnail (video_links there).
VIDEO_TITLE = {"ko": "참조 동영상", "en": "Reference video"}
VIDEO_SIZE = (640, 360)  # the size the thumbnail is shown at (CSS px) when meta.json gives none
VIDEO_SITE = "YouTube"
VIDEO_THUMB = re.compile(r'<div class="canvas[^"]*">\s*<a\b')  # a thumbnail that a body already holds
SENTENCE_END = "?!.…"  # a video title that ends in one of these closes its own sentence
HANGUL = re.compile(r"[가-힣]")
# The summary paragraph (meta.json "thesis") is one paragraph: the introduction, the insight and the conclusion in up to
# four sentences (user rule of 2027-01-02; it was three short paragraphs from 2026-12-19 on, and a post of that time still
# builds). A blank line inside thesis.ko and thesis.en is a paragraph break. The page keeps the single p.thesis that the
# template and check_post.py know: each break becomes THESIS_BREAK inside the language span. The newlines keep a space
# between the sentences when a checker reads the text.
THESIS_BREAK = "\n<br><br>\n"
# The end of a post (user rule of 2027-01-02): the parts of its series and the posts of this blog to read next, each with a
# sentence on why it follows from this post. check_post.py knows the two parts by their ids and, with --blog, looks the
# addresses and the titles up in the blog repository.
NEXT_TITLE = {"ko": "이어서 읽을 글", "en": "Read next"}
NEXT_MAX = 3
SERIES_TITLE = {"ko": "연재", "en": "Series"}
POST_PATH = re.compile(r"^/docs/techblog/[a-z0-9-]+/[a-z0-9][a-z0-9-]*/$")  # a post of this blog, by its path


def pair(ko, en):
    return '<span class="l-ko">%s</span><span class="l-en">%s</span>' % (ko, en)


def both(d, key, name=None):
    v = d.get(key) or {}
    if not isinstance(v, dict) or not str(v.get("ko", "")).strip() or not str(v.get("en", "")).strip():
        die("meta.json: %s 에 ko와 en 값이 모두 있어야 합니다." % (name or key))
    return v["ko"], v["en"]


def post_path(url, name):
    if not POST_PATH.match(str(url or "")):
        die("meta.json: %s는 이 블로그의 글 주소입니다(/docs/techblog/<분류 폴더>/<slug>/ 꼴): %s" % (name, url))
    return attr(url)


def series_part(meta):
    """The parts of a series in reading order, the post itself marked, or "" when the post belongs to none."""
    s = meta.get("series")
    if not s:
        return ""
    if not isinstance(s, dict) or not isinstance(s.get("parts"), list) or len(s["parts"]) < 2:
        die('meta.json: series는 {"name": {...}, "parts": [{"title": {...}, "url": ...}, {"title": {...}, "now": true}]} 꼴이고 편이 둘 이상입니다.')
    if len([p for p in s["parts"] if isinstance(p, dict) and p.get("now") is True]) != 1:
        die('meta.json: series.parts에서 이 글 하나에만 "now": true를 씁니다.')
    name_ko, name_en = both(s, "name", "series.name")
    rows = []
    for n, p in enumerate(s["parts"]):
        t = pair(*map(esc, both(p, "title", "series.parts[%d].title" % n)))
        rows.append('<li class="now">%s %s</li>' % (t, pair("(지금 읽는 글)", "(this post)")) if p.get("now") is True
                    else '<li><a href="%s" target="_top">%s</a></li>' % (post_path(p.get("url"), "series.parts[%d].url" % n), t))
    return ('<section class="sec series" id="series"><header class="sec-head"><h2>%s</h2></header><div class="prose">\n<ol>\n%s\n</ol>\n</div></section>\n'
            % (pair("%s: %s" % (SERIES_TITLE["ko"], esc(name_ko)), "%s: %s" % (SERIES_TITLE["en"], esc(name_en))), "\n".join(rows)))


def related_part(meta):
    """Two or three posts of this blog to read next, or "" when meta.json names none."""
    posts = meta.get("related")
    if not posts:
        return ""
    if not isinstance(posts, list) or len(posts) > NEXT_MAX or not all(isinstance(p, dict) for p in posts):
        die('meta.json: related는 {"url": ..., "title": {...}, "why": {...}}의 목록이고 %d편까지입니다.' % NEXT_MAX)
    rows = []
    for n, p in enumerate(posts):
        rows.append('<li><a href="%s" target="_top">%s</a><p>%s</p></li>'
                    % (post_path(p.get("url"), "related[%d].url" % n), pair(*map(esc, both(p, "title", "related[%d].title" % n))),
                       pair(*map(esc, both(p, "why", "related[%d].why" % n)))))
    return ('<section class="sec" id="next"><header class="sec-head"><h2>%s</h2></header><div class="prose">\n<ul class="next-list">\n%s\n</ul>\n</div></section>\n'
            % (pair(NEXT_TITLE["ko"], NEXT_TITLE["en"]), "\n".join(rows)))


def paragraphs(text):
    """The paragraphs of a note: the pieces between blank lines."""
    return [p.strip() for p in re.split(r"\n\s*\n", str(text).strip()) if p.strip()]


def walk_todo(v, path=""):
    if isinstance(v, dict):
        for k, x in v.items():
            walk_todo(x, path + "." + k if path else k)
    elif isinstance(v, list):
        for i, x in enumerate(v):
            walk_todo(x, "%s[%d]" % (path, i))
    elif isinstance(v, str) and v.strip() == "TODO":
        die("meta.json: %s 가 TODO로 남아 있습니다." % path)


def sections(body, lang):
    """[(id, h2 text)] in order; ids must be <lang>-s1, <lang>-s2, ..."""
    found = re.findall(r'<section class="sec" id="([^"]+)">\s*<header class="sec-head">.*?<h2>(.*?)</h2>', body, re.S)
    for n, (sid, _) in enumerate(found, 1):
        if sid != "%s-s%d" % (lang, n):
            die("%s.body.html: %d번째 챕터의 id가 %s-s%d 가 아니라 %s 입니다." % (lang, n, lang, n, sid))
    if not found:
        die("%s.body.html: 챕터(section.sec)가 없습니다." % lang)
    return found


def video_meta(meta, work):
    """The values of meta.json "video", checked: the address, the video's own title, the thumbnail file in images/,
    the one-line finding and the alt text in both languages; channel, site, width and height are optional."""
    v = meta["video"]
    if not isinstance(v, dict):
        die('meta.json: video는 {"url": ..., "title": ..., "thumb": ..., "lede": {...}, "alt": {...}} 꼴의 값입니다.')
    url, title, thumb = (str(v.get(k) or "").strip() for k in ("url", "title", "thumb"))
    if not re.match(r"^https?://[^\s\"<>]+$", url):
        die("meta.json: video.url은 http나 https로 시작하는 동영상 주소입니다: %s" % url)
    if not title:
        die("meta.json: video.title 값이 없습니다. 동영상에 적힌 제목을 그대로 씁니다.")
    if not thumb or os.path.basename(thumb) != thumb or not os.path.isfile(os.path.join(work, "images", thumb)):
        die("meta.json: video.thumb은 images/ 안에 있는 썸네일 파일의 이름입니다: %s" % thumb)
    size = []
    for k, default in zip(("width", "height"), VIDEO_SIZE):
        n = v.get(k, default)
        if isinstance(n, bool) or not isinstance(n, int) or n <= 0:
            die("meta.json: video.%s 는 화면에 보일 크기(CSS px)인 1 이상의 정수입니다: %s" % (k, n))
        size.append(n)
    return {"url": url, "title": title, "thumb": thumb, "size": size,
            "channel": str(v.get("channel") or "").strip(), "site": str(v.get("site") or "").strip() or VIDEO_SITE,
            "lede": dict(zip(("ko", "en"), both(v, "lede", "video.lede"))),
            "alt": dict(zip(("ko", "en"), both(v, "alt", "video.alt")))}


def video_part(v, lang, body, republished):
    """The reference video part of one language, written as the chapter after the last one of the body."""
    heads = re.findall(r'<section class="sec" id="[^"]+">\s*<header class="sec-head">.*?<h2>(.*?)</h2>', body, re.S)
    nums = [int(m.group(1)) for m in (re.match(r"\s*(\d+)\.\s", re.sub(r"<[^>]+>", "", h)) for h in heads) if m]
    # The number continues the numbers of the body. A body without numbers stays without one, except the second
    # chapter of a new post, which is number 1 (a new post numbers every chapter after the first).
    no = max(nums) + 1 if nums else (1 if not republished and len(heads) == 1 else None)
    link = '<a href="%s" target="_blank" rel="noopener">%s</a>' % (attr(v["url"]), esc(v["title"]))
    site, channel = esc(v["site"]), esc(v["channel"])
    closed = v["title"][-1:] in SENTENCE_END
    if lang == "ko":
        word = "그림"
        cap = "%s 채널 %s의 참조 동영상 썸네일" % (site, channel) if channel else "참조 동영상 썸네일"
        text = ("동영상 링크: %s 썸네일을 눌러도 %s에서 같은 동영상이 열립니다." if closed
                else "동영상 링크는 %s입니다. 썸네일을 눌러도 %s에서 같은 동영상이 열립니다.") % (link, site)
    else:
        word = "Figure"
        cap = "Thumbnail of the reference video" + (" on the %s channel %s" % (site, channel) if channel else "")
        if HANGUL.search(v["title"] + v["channel"]):
            cap += " (labels in Korean)"  # one file for both languages (design-spec.md, "그림")
        text = ("Link to the video: %s Selecting the thumbnail opens the same video on %s." if closed
                else "The link to the video is %s. Selecting the thumbnail opens the same video on %s.") % (link, site)
    return ('<section class="sec" id="%s-s%d"><header class="sec-head"><h2>%s%s</h2><p class="lede">%s</p></header><div class="prose">\n'
            '<figure class="fig"><div class="canvas"><a href="%s" target="_blank" rel="noopener"><img src="images/%s" alt="%s" '
            'width="%d" height="%d" loading="lazy"></a></div><figcaption><b>%s %d.</b> %s</figcaption></figure>\n'
            "<p>%s</p>\n</div></section>"
            % (lang, len(heads) + 1, "%d. " % no if no else "", VIDEO_TITLE[lang], esc(v["lede"][lang]),
               attr(v["url"]), attr(v["thumb"]), attr(v["alt"][lang]), v["size"][0], v["size"][1],
               word, len(re.findall(r"<figcaption\b", body)) + 1, cap, text))


def main():
    argv = sys.argv[1:]
    out = None
    if "--out" in argv[:-1]:  # the value after --out is not the work folder
        i = argv.index("--out")
        out = os.path.abspath(argv[i + 1])
        del argv[i:i + 2]
    if len(argv) != 1 or argv[0].startswith("--"):
        raise SystemExit(__doc__)
    work = os.path.abspath(argv[0])
    out = out or os.path.join(work, "out")
    if os.path.commonpath([out, os.path.abspath(os.path.join(HERE, ".."))]) == os.path.abspath(os.path.join(HERE, "..")):
        die("skill 폴더 안에는 쓰지 않습니다: %s" % out)
    try:
        meta = json.load(open(os.path.join(work, "meta.json"), encoding="utf-8"))
    except (OSError, ValueError) as e:
        die("meta.json을 읽지 못했습니다: %s" % e)
    walk_todo(meta)
    slug = meta.get("slug", "")
    if not re.match(r"^[a-z0-9][a-z0-9-]*$", slug):
        die("meta.json: slug는 영문 소문자, 숫자, 하이픈만 씁니다.")
    for k in ("category", "category_dir", "icon", "date"):
        if not str(meta.get(k, "")).strip():
            die("meta.json: %s 값이 없습니다." % k)
    if not re.match(r"^\d{4}-\d{2}-\d{2}$", meta["date"]):
        die("meta.json: date는 YYYY-MM-DD 형식입니다.")
    if not re.match(r"^[a-z0-9-]+$", meta["category_dir"]):
        die("meta.json: category_dir는 블로그 docs/techblog 아래의 폴더 이름입니다.")
    storyline = str(meta.get("storyline") or "").strip()
    if storyline and storyline not in STORYLINES:
        die("meta.json: storyline은 %s 가운데 하나입니다: %s" % (", ".join(STORYLINES), storyline))
    post_kind = str(meta.get("kind") or "").strip()  # not "kind": the sources below have a kind of their own
    if post_kind and post_kind not in KINDS:
        die('meta.json: kind는 "feature"(기능 테스트 글)만 쓰거나 비워 둡니다: %s' % post_kind)
    if post_kind == "feature" and (not isinstance(meta.get("basis"), dict) or meta["basis"].get("type") != "test"):
        die('meta.json: 기능 테스트 글(kind가 "feature")은 직접 테스트한 글입니다. basis.type이 "test"여야 합니다.')
    reader = meta.get("reader")  # who the post is written for: a note for the writer, never on the page
    if reader is not None and (not isinstance(reader, str) or not reader.strip()):
        die("meta.json: reader는 대상 독자 한 사람을 적은 한 문장입니다.")
    title_ko, title_en = both(meta, "title")
    excerpt_ko, excerpt_en = both(meta, "excerpt")
    thesis_ko, thesis_en = both(meta, "thesis")
    t_ko, t_en = paragraphs(thesis_ko), paragraphs(thesis_en)
    if len(t_ko) != len(t_en):
        die("meta.json: thesis의 문단 수가 다릅니다(ko %d, en %d). 두 언어를 같은 자리에서 빈 줄로 나눕니다." % (len(t_ko), len(t_en)))
    if len(t_ko) < 2:  # one paragraph: the text as it is, so that a post built before the rule keeps its page
        thesis_ko, thesis_en = esc(thesis_ko), esc(thesis_en)
    else:
        thesis_ko, thesis_en = (THESIS_BREAK.join(esc(p) for p in t) for t in (t_ko, t_en))
    bodies = {}
    for lang in ("ko", "en"):
        p = os.path.join(work, lang + ".body.html")
        if not os.path.isfile(p):
            die("%s 가 없습니다." % p)
        bodies[lang] = open(p, encoding="utf-8").read().strip()
        if "<!-- 안내:" in bodies[lang] or re.search(r"<(h2|h3|p|li|span)(?: [^>]*)?>\s*(?:\d+\.\s*)?TODO\s*</\1>", bodies[lang]):
            die("%s.body.html: 템플릿의 TODO나 안내 주석이 남아 있습니다." % lang)
        if EYEBROW in bodies[lang]:
            die("%s.body.html: 챕터 번호를 제목 위에 따로 두지 않습니다(p.eyebrow). 제목 앞에 직접 씁니다: <h2>1. 제목</h2>" % lang)
    secs = {lang: sections(bodies[lang], lang) for lang in ("ko", "en")}
    if len(secs["ko"]) != len(secs["en"]):
        die("챕터 수가 다릅니다: ko %d, en %d" % (len(secs["ko"]), len(secs["en"])))
    if meta.get("video"):
        video = video_meta(meta, work)
        for lang in ("ko", "en"):
            if VIDEO_THUMB.search(bodies[lang]):
                die("%s.body.html: 본문에 이미 링크를 건 썸네일이 있습니다. 참조 동영상은 meta.json의 video나 본문 가운데 "
                    "한 곳에만 씁니다." % lang)
            bodies[lang] += "\n\n" + video_part(video, lang, bodies[lang], bool((meta.get("origin") or {}).get("url")))
        secs = {lang: sections(bodies[lang], lang) for lang in ("ko", "en")}

    assets = slug + "-assets"
    used = sorted(set(re.findall(r'src="images/([^"]+)"', bodies["ko"] + bodies["en"])))
    if os.path.isdir(os.path.join(out, assets)):
        shutil.rmtree(os.path.join(out, assets))  # a renamed picture must not leave its old file behind
    os.makedirs(os.path.join(out, assets), exist_ok=True)
    for name in used:
        src = os.path.join(work, "images", name)
        if os.path.basename(name) != name or not os.path.isfile(src):
            die("그림 파일이 없습니다: images/%s" % name)
        shutil.copyfile(src, os.path.join(out, assets, name))
    for lang in bodies:
        bodies[lang] = bodies[lang].replace('src="images/', 'src="%s/' % assets)

    origin = meta.get("origin") or {}
    report_src = "/docs/techblog/%s/%s-report.html" % (meta["category_dir"], slug)
    post_url = "%s/docs/techblog/%s/%s/" % (SITE, meta["category_dir"], slug)
    canonical = origin.get("url") or post_url
    minutes = int(meta.get("minutes") or 0)
    if minutes <= 0:
        text = re.sub(r"<[^>]+>", "", re.sub(r"<pre>.*?</pre>", "", FOLD.sub("", bodies["ko"]), flags=re.S))
        minutes = max(3, round(len(re.sub(r"\s+", "", text)) / READ_CHARS_PER_MIN))

    meta_top = ['<span class="mono">%s</span>' % pair("게시 " + esc(meta["date"]), "Published " + esc(meta["date"])),
                "<span>%s</span>" % esc(meta["category"]),
                "<span>%s</span>" % pair("읽는 시간 %d분" % minutes, "%d min read" % minutes)]
    basis = meta.get("basis") or {}
    if basis:
        if not isinstance(basis, dict) or basis.get("type") not in BASIS:
            die('meta.json: basis.type은 "test"(직접 테스트)나 "docs"(문서 정리)입니다.')
        b_ko, b_en = both(meta, "basis")
        kind_ko, kind_en = BASIS[basis["type"]]
        marks = "".join(' data-%s="%s"' % (k, attr(v)) for k, v in (("storyline", storyline), ("kind", post_kind)) if v)
        meta_top.append('<span class="wide basis"%s>%s</span>'
                        % (marks, pair("%s: %s" % (kind_ko, esc(b_ko)), "%s: %s" % (kind_en, esc(b_en)))))
    if not origin.get("url"):
        meta_top.append('<span class="wide notice">%s</span>' % pair(esc(NOTICE[0]), esc(NOTICE[1])))
    if origin.get("url"):
        name_ko, name_en = both(origin, "name")
        link = '<a href="%s" target="_blank" rel="noopener">%%s</a>' % attr(origin["url"])
        meta_top.append('<span class="wide">%s</span>' % pair("원문 " + link % esc(name_ko), "First published on " + link % esc(name_en)))
    tags = "".join("<span>#%s</span>" % esc(t) for t in meta.get("tags") or [])
    facts = ""
    if meta.get("facts"):
        facts = '<ul class="facts">%s</ul>' % "".join("<li>%s</li>" % pair(f["ko"], f["en"]) for f in meta["facts"])

    srcs = meta.get("sources") or []
    related = series_part(meta) + related_part(meta)
    toc = {}
    for lang, label in (("ko", "참고 자료"), ("en", "References")):
        links = ['<a href="#%s">%s</a>' % (sid, re.sub(r"<[^>]+>", "", t).strip()) for sid, t in secs[lang]]
        if 'id="next"' in related:
            links.append('<a href="#next">%s</a>' % NEXT_TITLE[lang])
        if srcs:
            links.append('<a href="#sources">%s</a>' % label)
        toc[lang] = "".join(links)
    # The contents that follow the reader on the right: the template's script paints them, and the blog's report layout
    # copies them out of the page (front matter "rail: true"), because a page inside an iframe cannot follow the scroll
    rail = ('<div class="rail-box" data-min="%d"><p class="rail-h">%s</p><div class="rail-prog"><i></i></div>'
            '<nav class="rail-links l-ko" aria-label="목차">%s</nav><nav class="rail-links l-en" aria-label="Contents">%s</nav>'
            '<p class="rail-left"></p></div>' % (minutes, pair("목차", "Contents"), toc["ko"], toc["en"]))
    sources = ""
    if srcs:
        rows = []
        for n, s in enumerate(srcs, 1):
            kind = s.get("kind") or {}
            rows.append('<tr id="src-%d"><td class="num"><b>%d</b></td><td class="t"><a href="%s" target="_blank" rel="noopener">%s</a></td>'
                        '<td class="nowrap">%s</td><td class="nowrap num">%s</td></tr>'
                        % (n, n, attr(s["url"]), esc(s["title"]), pair(esc(kind.get("ko", "")), esc(kind.get("en", ""))), esc(s.get("accessed", ""))))
        sources = ('<section class="sec" id="sources"><header class="sec-head"><h2>%s</h2></header><div class="prose">\n'
                   '<div class="scroll"><table class="src-t"><thead><tr><th>No.</th><th>%s</th><th>%s</th><th>%s</th></tr></thead>\n<tbody>\n%s\n</tbody></table></div>\n'
                   "</div></section>") % (pair("참고 자료", "References"), pair("출처", "Source"), pair("종류", "Kind"),
                                          pair("확인한 날", "Checked"), "\n".join(rows))

    foot = ["<h2>%s</h2>" % pair("이 글에 대하여", "About this post"), "<ul>"]
    if origin.get("url"):
        name_ko, name_en = both(origin, "name")
        link = '<a href="%s" target="_blank" rel="noopener">%%s</a>' % attr(origin["url"])
        foot.append("<li>%s</li>" % pair(
            "<b>원문</b> %s, %s 게시. 이 페이지는 같은 글을 옮겨 실으면서 문장을 다듬은 것입니다." % (link % esc(name_ko), esc(origin.get("date", ""))),
            "<b>Original</b> %s, published %s. This page republishes the same post with edited wording; the English text is a translation."
            % (link % esc(name_en), esc(origin.get("date", "")))))
    if meta.get("author"):
        a_ko, a_en = both(meta, "author")
        foot.append("<li>%s</li>" % pair("<b>글쓴이</b> " + esc(a_ko), "<b>Author</b> " + esc(a_en)))
    foot.append("</ul>")
    note = meta.get("note") or {}
    if str(note.get("ko", "")).strip():
        n_ko, n_en = both(meta, "note")
        # A blank line inside note.ko and note.en is a paragraph break: one <p> per paragraph, the two languages in step
        p_ko, p_en = paragraphs(n_ko), paragraphs(n_en)
        if len(p_ko) != len(p_en):
            die("meta.json: note의 문단 수가 다릅니다(ko %d, en %d). 두 언어를 같은 자리에서 빈 줄로 나눕니다." % (len(p_ko), len(p_en)))
        if len(p_ko) < 2:
            foot.append("<p>%s</p>" % pair(esc(n_ko), esc(n_en)))
        else:
            foot.extend("<p>%s</p>" % pair(esc(a), esc(b)) for a, b in zip(p_ko, p_en))
    colophon = ""
    if meta.get("colophon"):
        c_ko, c_en = both(meta, "colophon")
        colophon = '<p class="colophon">%s</p>' % pair(esc(c_ko), esc(c_en))
    site = meta.get("site") or {}

    fill = {
        "title_ko": esc(title_ko), "title_en": esc(title_en), "excerpt_ko": attr(excerpt_ko), "canonical": attr(canonical),
        "home_url": attr(site.get("url", "/")), "home_ko": esc(site.get("ko", "기술 블로그 홈")), "home_en": esc(site.get("en", "Tech blog home")),
        "meta_top": "".join(meta_top), "thesis_ko": thesis_ko, "thesis_en": thesis_en, "tags": tags, "facts": facts,
        "toc_ko": toc["ko"], "toc_en": toc["en"], "body_ko": bodies["ko"], "body_en": bodies["en"],
        "related": related.strip(), "rail": rail, "sources": sources, "foot": "\n".join(foot), "colophon": colophon,
    }
    page = open(TEMPLATE, encoding="utf-8").read()
    page = re.sub(r"\[\[([a-z_]+)\]\]", lambda m: fill[m.group(1)] if m.group(1) in fill else die("템플릿 토큰을 채우지 못했습니다: " + m.group(1)), page)
    report = os.path.join(out, slug + "-report.html")
    open(report, "w", encoding="utf-8").write(page)

    def q(s):
        return json.dumps(str(s), ensure_ascii=False)

    front = ["---", "title: " + q(title_ko), "title_en: " + q(title_en), "layout: report", "rail: true", "report_src: " + report_src,
             "date: " + meta["date"], "category: " + meta["category"], "tags: " + json.dumps(meta.get("tags") or [], ensure_ascii=False),
             "icon: " + meta["icon"], "minutes: %d" % minutes, "excerpt: " + q(excerpt_ko), "excerpt_en: " + q(excerpt_en), "---", ""]
    md = os.path.join(out, slug + ".md")
    open(md, "w", encoding="utf-8").write("\n".join(front))
    if storyline:
        print("storyline: " + storyline)
    elif not origin.get("url"):
        print("WARN  meta.json에 storyline이 없습니다. 새 글은 references/storylines.md에서 스토리라인을 골라 적습니다.")
    if post_kind:
        print("kind: %s (기능 테스트 글: 기능 소개로 시작하고 마지막 챕터에 사용 사례 표를 둡니다)" % post_kind)
    if meta.get("video"):
        print("video: %s (참조 동영상 파트를 참고 자료 바로 위에 만들었습니다)" % video["url"])
    if not related and not origin.get("url"):
        print("WARN  meta.json에 related가 없습니다. 새 글은 이어서 읽을 글 두세 편을 이유 한 문장과 함께 적습니다.")
    if not basis and not origin.get("url"):
        print("WARN  meta.json에 basis가 없습니다. 새 글은 머리에 유형(직접 테스트, 문서 정리)과 환경, 반복 횟수를 한 줄로 밝힙니다.")
    if reader is None and not origin.get("url"):
        print("WARN  meta.json에 reader가 없습니다. 새 글은 대상 독자 한 사람을 한 문장으로 적습니다.")
    print("deliverables:")
    print("  " + report)
    print("  " + md)
    for name in used:
        print("  " + os.path.join(out, assets, name))


if __name__ == "__main__":
    main()
