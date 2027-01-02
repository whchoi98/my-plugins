#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Start a new techblogs post from the storyline template chosen for its topic and material.

Usage: python3 new_post.py --list
       python3 new_post.py <work-dir> --storyline KEY --slug NAME [--feature] [--date YYYY-MM-DD]

--list prints every storyline with the material it fits and the signals to look for, so that one can
be chosen after reading the topic and the material (references/storylines.md has the full text).
--feature marks a feature-test post (one feature, switched on and tested first-hand): meta.json gets
"kind": "feature", the first section gets the place of the feature introduction after the background
paragraph, and the last section gets the place of the table of use cases.

The second form writes a work folder for a new post:
  meta.json       the storyline key, the slug and the date; every other field is "TODO"
  ko.body.html    one section per step of the storyline's section flow, each with a guide comment;
                  the first section starts with the place of the background paragraph (one or two
                  sentences on the background of the topic or why it is needed), and its guide names
                  the meaning the opening states before any result
                  every later section has the place of the one-line finding under its title
                  (p.lede), and the guide of the second section shows the markup of a folding box
  en.body.html    the same sections for the English body
  images/         empty
The section flow is read from ../references/storylines.md, so the templates and the document cannot
drift apart. Titles and paragraphs are "TODO", and build_post.py refuses to build while a "TODO" or a
guide comment remains. An existing meta.json or body file is never overwritten. Nothing is written
into the skill folder.
"""
import datetime
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
STORYLINES_MD = os.path.join(HERE, "..", "references", "storylines.md")
GUIDE = "안내:"   # build_post.py looks for "<!-- 안내:" in a body
# A feature-test post (references/storylines.md, "기능 테스트 글"): what its first and its last section hold
FEATURE_INTRO = ("기능 소개 문단. 기능이 무엇이고 어떻게 동작하는지를 두세 문장으로 쓰고 이 기능의 의미를 한 문장으로 맺는다. "
                 "확인한 문서의 내용으로 쓰고 측정값은 넣지 않는다.")
FEATURE_CASES = ('사용 사례 표. 이 기능을 사용하기 좋은 사례를 표로 정리한다(사례, 그 사례에서 이 기능으로 하는 일, 조건). '
                 '첫 칸의 머리글에 "사례"(영어 조각은 "Use case")를 넣고 행은 이번 테스트에서 확인한 것에서만 뽑는다. '
                 "표 다음에 맞지 않는 용도를 쓴다.")
# The two-layer structure (references/writing-rules.md, "2층 구조"): a section after the first states its finding in one
# line under the title, and the detail goes into folding boxes
LEDE_GUIDE = " 제목 아래의 한 줄 요지(p.lede)에는 이 챕터의 발견이나 판단을 한 문장으로 쓴다."
FOLD_GUIDE = (" 본문 층에는 요지를 뒷받침하는 표나 그림과 판단을 두고 명령과 출력, 전체 결과 표, 측정 방법은 접는 상자에 둔다: "
              '<details class="more"><summary><span>안에 든 것을 이름 붙인 명사구</span></summary><div class="more-body prose"> ... </div></details>')


def die(msg):
    print("ERROR " + msg)
    sys.exit(1)


def split_flow(text):
    """Split the section flow on commas that are not inside parentheses."""
    items, depth, cur = [], 0, ""
    for ch in text:
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth = max(0, depth - 1)
        if ch == "," and depth == 0:
            items.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        items.append(cur.strip())
    return items


def load():
    """Read the storylines: key, name, the material it fits, the signals, flow, background, meaning, opening and closing."""
    try:
        text = open(STORYLINES_MD, encoding="utf-8").read()
    except OSError as e:
        die("storylines.md를 읽지 못했습니다: %s" % e)
    rows = {}
    for line in text.splitlines():
        m = re.match(r"^\| `([a-z]+)` \| (.+?) \| (.+?) \| (.+?) \| (.+?) \|$", line)
        if m:
            rows[m.group(1)] = dict(name=m.group(2), fits=m.group(3), signals=m.group(4), gives=m.group(5))
    out = []
    for sec in re.split(r"^## ", text, flags=re.M)[1:]:
        head, _, body = sec.partition("\n")
        m = re.match(r"([a-z]+): (.+)$", head.strip())
        if not m or m.group(1) not in rows:
            continue
        item = dict(rows[m.group(1)], key=m.group(1))
        for label, field in (("챕터 흐름", "flow"), ("배경 문단", "background"), ("서두의 의미", "meaning"),
                             ("여는 방식", "opening"), ("닫는 방식", "closing")):
            lm = re.search(r"^- \*\*%s\*\*: (.+)$" % label, body, re.M)
            if not lm:
                die("storylines.md의 %s에 '%s' 줄이 없습니다." % (item["key"], label))
            item[field] = lm.group(1).strip()
        item["flow"] = split_flow(item["flow"])
        out.append(item)
    if not out:
        die("storylines.md에서 스토리라인을 찾지 못했습니다.")
    return out


def section(lang, n, total, step, extra, background="", intro="", cases=""):
    # The first chapter has no number; the others carry theirs in front of the title: <h2>1. 제목</h2>
    number = "" if n == 1 else "%d. " % (n - 1)
    guide = "<!-- %s %d번째 챕터. %s%s%s%s -->" % (GUIDE, n, step, extra, LEDE_GUIDE if n > 1 else "", FOLD_GUIDE if n == 2 else "")
    lede = "" if n == 1 else '<p class="lede">TODO</p>'  # the first section opens with the background paragraph instead
    lead = tail = ""
    if background:
        # The first section opens with the background paragraph; the storyline's opening comes after it.
        lead = "<!-- %s 배경 문단. 한두 문장으로 쓴다. %s -->\n<p>TODO</p>\n" % (GUIDE, background)
    if intro:
        # A feature-test post introduces the feature right after the background paragraph.
        lead += "<!-- %s %s -->\n<p>TODO</p>\n" % (GUIDE, intro)
    if cases:
        # A feature-test post closes with the table of use cases.
        tail = "<!-- %s %s -->\n<p>TODO</p>\n" % (GUIDE, cases)
    return ('<section class="sec" id="%s-s%d"><header class="sec-head"><h2>%sTODO</h2>%s</header><div class="prose">\n'
            "%s%s\n<p>TODO</p>\n%s</div></section>\n" % (lang, n, number, lede, lead, guide, tail))


def body(lang, item, feature=False):
    total = len(item["flow"])
    parts = []
    for n, step in enumerate(item["flow"], 1):
        extra = ""
        if n == 1:
            # The first section leads in with one example; the meaning is stated by the summary paragraph above it.
            extra = (" 여는 방식: " + item["opening"] + " 여기서 보여 준 예 하나를 글 끝까지 이어 씁니다. 서두의 의미는 요약 문단에 "
                     "쓰고 첫 챕터에서 그 설명을 되풀이하지 않습니다: " + item["meaning"])
        elif n == total:
            extra = " 닫는 방식: " + item["closing"]
        parts.append(section(lang, n, total, step, extra, item["background"] if n == 1 else "",
                             FEATURE_INTRO if feature and n == 1 else "", FEATURE_CASES if feature and n == total else ""))
    return "\n".join(parts)


def main():
    argv = sys.argv[1:]
    items = load()
    keys = [i["key"] for i in items]
    if argv == ["--list"]:
        for i in items:
            print("%s (%s)" % (i["key"], i["name"]))
            print("  맞는 소재: " + i["fits"])
            print("  보이는 신호: " + i["signals"])
            print("  챕터 흐름: " + ", ".join(i["flow"]))
        print("스토리라인은 독자가 이 주제에서 알고 싶은 것으로 고릅니다. 직접 테스트한 글이라는 이유만으로 measure를 고르지 않습니다.")
        print("기능 하나를 직접 테스트한 글은 --feature를 붙여 만듭니다. 기능 소개로 시작하고 사용 사례 표로 맺습니다.")
        return
    feature = "--feature" in argv
    if feature:
        argv.remove("--feature")
    opts = {}
    for name in ("--storyline", "--slug", "--date"):
        if name in argv[:-1]:  # the value after an option is not the work folder
            k = argv.index(name)
            opts[name] = argv[k + 1]
            del argv[k:k + 2]
    if len(argv) != 1 or argv[0].startswith("--") or "--storyline" not in opts or "--slug" not in opts:
        raise SystemExit(__doc__)
    work = os.path.abspath(argv[0])
    skill = os.path.abspath(os.path.join(HERE, ".."))
    if os.path.commonpath([work, skill]) == skill:
        die("skill 폴더 안에는 쓰지 않습니다: %s" % work)
    key = opts["--storyline"]
    if key not in keys:
        die("storyline은 %s 가운데 하나입니다: %s" % (", ".join(keys), key))
    slug = opts["--slug"]
    if not re.match(r"^[a-z0-9][a-z0-9-]*$", slug):
        die("slug는 영문 소문자, 숫자, 하이픈만 씁니다: %s" % slug)
    date = opts.get("--date") or datetime.date.today().isoformat()
    if not re.match(r"^\d{4}-\d{2}-\d{2}$", date):
        die("date는 YYYY-MM-DD 형식입니다: %s" % date)
    for name in ("meta.json", "ko.body.html", "en.body.html"):
        if os.path.exists(os.path.join(work, name)):
            die("이미 있는 파일은 덮어쓰지 않습니다: %s" % os.path.join(work, name))
    item = items[keys.index(key)]
    os.makedirs(os.path.join(work, "images"), exist_ok=True)
    pair = {"ko": "TODO", "en": "TODO"}
    meta = {"slug": slug, "category": "TODO", "category_dir": "TODO", "icon": "TODO", "date": date, "minutes": 0,
            "storyline": key}
    if feature:
        meta["kind"] = "feature"  # a feature-test post is tested first-hand, so its basis type is "test"
    meta.update({
        "basis": {"type": "test" if feature else "TODO", "ko": "TODO", "en": "TODO"}, "reader": "TODO", "tags": [],
        "title": dict(pair), "excerpt": dict(pair), "thesis": dict(pair), "facts": [],
        "author": dict(pair), "note": dict(pair), "related": [], "sources": [],
    })
    open(os.path.join(work, "meta.json"), "w", encoding="utf-8").write(json.dumps(meta, ensure_ascii=False, indent=2) + "\n")
    for lang in ("ko", "en"):
        open(os.path.join(work, lang + ".body.html"), "w", encoding="utf-8").write(body(lang, item, feature))
    print("storyline: %s (%s), sections: %d" % (key, item["name"], len(item["flow"])))
    print("work folder: " + work)
    for n, step in enumerate(item["flow"], 1):
        print("  %d. %s" % (n, step))
    print("첫 챕터는 배경 문단(주제의 배경이나 필요, 한두 문장)으로 시작합니다: " + item["background"])
    print("서두(요약 문단, 요점, 첫 챕터)는 테스트 결과가 아니라 의미로 엽니다. 측정값은 한 곳에 둘까지 쓰고 나머지는 결과를 다루는 "
          "챕터에 둡니다: " + item["meaning"])
    print("요약 문단(thesis)은 한 문단, 네 문장까지이고 소개, 인사이트, 결론의 순서로 씁니다. 요점(facts)은 요약 문단이 말하지 않은 "
          "발견으로 셋까지 씁니다. 첫 챕터는 요약 문단의 설명을 되풀이하지 않고 글 끝까지 쓸 예 하나로 들어갑니다.")
    print("챕터는 앞 챕터의 결과에서 출발합니다. 요지 다음에 이유, 풀이, 결과, 원인, 판단의 순서로 쓰고 소재에 없는 부분은 "
          "건너뜁니다(references/storylines.md의 \"전개\").")
    print("첫 챕터가 아닌 챕터는 제목 아래에 한 줄 요지(p.lede)를 둡니다. 본문 층에는 요지, 핵심 표나 그림, 판단을 두고 명령과 출력, "
          "전체 결과, 측정 방법은 접는 상자(details.more)에 둡니다. 접는 상자는 한 챕터에 하나나 둘입니다.")
    print("본문 층의 읽는 시간은 6~7분을 목표로 하고 10분을 넘기지 않습니다(한국어 본문 약 4,900자와 약 7,000자, 코드 상자와 "
          "접는 상자 제외). 넘으면 세부를 접는 상자로 옮기고 그래도 넘으면 줄이거나 연재로 나눕니다.")
    print("글 끝에는 이어서 읽을 글 두세 편을 둡니다(meta.json의 related: 이 블로그의 글 주소, 제목, 읽을 이유 한 문장). 연재이면 "
          "series에 편마다 제목과 주소를 적습니다.")
    print("meta.json의 basis에 글의 유형(type: test는 직접 테스트, docs는 문서 정리)과 환경, 반복 횟수를 한 줄로 씁니다. "
          "문장, 구조, 근거, 분량, 발행 규칙은 references/writing-rules.md에 있습니다.")
    print("대상 독자 한 사람을 meta.json의 reader에 한 문장으로 적습니다. 페이지에는 보이지 않고 무엇을 풀이하고 무엇을 뺄지 정하는 "
          "기준입니다.")
    print("챕터 제목(h2)과 작은 제목(h3)은 문장이 아니라 명사로 끝나는 구로 씁니다(함축형). \"~합니다\", \"~는가\"로 끝내지 않고 "
          "내용이 남게 줄입니다.")
    if feature:
        print("기능 테스트 글입니다(meta.json의 kind: feature). 요약 문단은 기능을 한 문장으로 정의한 뒤 의미를 쓰고 첫 챕터는 배경 문단 "
              "다음에 기능 소개 문단을 둡니다. 마지막 챕터에는 사용 사례 표(사례, 그 사례에서 이 기능으로 하는 일, 조건)를 둡니다.")
    print("본문 챕터는 주제에서 나온 기준(규모의 단계, 상황, 경로의 구간, 작업의 종류)으로 나눕니다. 같은 스토리라인을 쓴 최근 글과 "
          "기준이 같으면 다른 기준을 찾습니다.")
    print("TODO와 안내 주석을 모두 채우고 지운 뒤 build_post.py를 실행합니다. 챕터는 소재에 맞게 더하거나 뺄 수 있습니다.")


if __name__ == "__main__":
    main()
