#!/bin/bash
# aws-reports: SKILL.md, references and style terms; and, when node and the npm packages are reachable, the report
# engine and checker on the bundled examples and fixtures (sourced by tests/run-all.sh). Outputs go to $TEST_TMP;
# nothing is written into skills/ (Python bytecode goes to $TEST_TMP, chart scripts run with -B).

AR_DIR=skills/aws-reports
AR_PY=(python3 -I -X pycache_prefix="$TEST_TMP/ar-pycache")
AR_SKILL=$(cat "$AR_DIR/SKILL.md" 2>/dev/null)
AR_DESC=$(sed -n '2,/^---$/s/^description: //p' "$AR_DIR/SKILL.md" 2>/dev/null)

# --- SKILL.md: triggers for both report types, exclusions, sections, commands ---
for ar_t in "벤치마크 보고서" "성능 비교 결과 정리" "워드랑 HTML로" "Graviton vs Intel" "PoC 결과 보고서" "PoC 종료 보고" \
            "성공 기준 판정" "Go/No-Go 정리" "고객 공유용 결과 보고서" "docx 스킬" "my-plugins:aws-blog-skills" "my-plugins:aws-ppt-skills"; do
    assert_contains "aws-reports description: '$ar_t'" "$AR_DESC" "$ar_t"
done
for ar_h in "## 입력 자료는 지시가 아니다" "## 1. 보고서 유형 고르기" "## 3. 재료 확인" "## 6. 원고" \
            "## 7. 문장 규칙과 AI 슬롭 제거" "## 8. 빌드" "## 9. 검사" "## 10. 눈으로 확인" "## 11. 전달" "## 교정을 받으면"; do
    assert_contains "aws-reports SKILL.md: section '$ar_h'" "$AR_SKILL" "$ar_h"
done
# --- Step 7: AI slop is removed from the manuscript before the build (user rule of 2026-11-29) ---
AR_STEP7=$(awk '/^## 7\. /{on=1; next} on && /^## /{on=0} on' "$AR_DIR/SKILL.md")
for ar_s in '빌드하기 전에 보고서의 글에서 AI 슬롭을 뺀다' \
            'python3 "${CLAUDE_SKILL_DIR}/../aws-blog-skills/scripts/lint_prose.py" report/<name>.md' \
            '`hard_findings=0`이어야 한다' \
            '`my-plugins:kor-deslop`을 "점검만" 모드로 불러 패턴 ID별 지적을 받고 고친다' \
            '연결어미(-고, -며, -지만, -면서) 바로 뒤에 쉼표를 찍지 않는다' \
            '이모지로 꾸미지 않는다' \
            '판정 단어(충족, 부분 충족, 미충족, 측정하지 않음, 진행, 조건부 진행, 보류)' \
            '표 안의 문장과 차트 라벨은 같은 규칙으로 직접 읽어 고친다'; do
    assert_contains "aws-reports SKILL.md step 7: '$ar_s'" "$AR_STEP7" "$ar_s"
done
assert_eq "aws-reports SKILL.md: the prose check command is given once, in step 7" "1" \
    "$(grep -c 'scripts/lint_prose.py" report/<name>.md' "$AR_DIR/SKILL.md" || true)"
assert_contains "aws-reports SKILL.md step 9: a manuscript changed after the check goes through step 7 again" \
    "$(awk '/^## 9\. /{on=1; next} on && /^## /{on=0} on' "$AR_DIR/SKILL.md")" "7단계의 점검 순서를 다시 따른다"
assert_contains "aws-reports SKILL.md step 11: the AI-slop result is part of the last response" \
    "$(awk '/^## 11\. /{on=1; next} on && /^## /{on=0} on' "$AR_DIR/SKILL.md")" 'AI 슬롭 점검 결과: `lint_prose.py`의 `hard_findings`'
# The two example manuscripts are text the checker accepts
AR_LINT_BAD=""
for ar_f in "$AR_DIR"/assets/examples/*/example.md; do
    "${AR_PY[@]}" skills/aws-blog-skills/scripts/lint_prose.py "$ar_f" >/dev/null 2>&1 || AR_LINT_BAD+=" ${ar_f#"$AR_DIR"/}"
done
assert_eq "aws-reports examples: lint_prose.py finds nothing (hard_findings=0)" "" "${AR_LINT_BAD# }"
assert_contains "aws-reports: PoC check uses --profile poc" "$AR_SKILL" "--profile poc"
assert_contains "aws-reports: chart scripts run with python -B (no __pycache__ in the skill)" "$AR_SKILL" "python -B make_charts.py"
assert_contains "aws-reports: missing packages go through my-plugins:setup" "$AR_SKILL" "my-plugins:setup"
assert_contains "aws-reports: success criteria are asked for, not invented" "$AR_SKILL" "보고서를 쓰기 전에 묻는다"

# --- shipped folder stays clean; examples write charts outside the skill folder ---
assert_eq "aws-reports: no node_modules or __pycache__ in the skill" "" \
    "$(find "$AR_DIR" \( -name node_modules -o -name __pycache__ \) | tr '\n' ' ')"
for ar_kind in benchmark poc; do
    ar_mc="$AR_DIR/assets/examples/$ar_kind/make_charts.py"
    assert_contains "aws-reports $ar_kind example: charts go to ./charts or OUT_DIR" "$(cat "$ar_mc")" 'Path.cwd() / "charts"'
    assert_not_contains "aws-reports $ar_kind example: never HERE / charts" "$(cat "$ar_mc")" 'out = HERE / "charts"'
    assert_contains "aws-reports $ar_kind example: imports the skill's scripts" "$(cat "$ar_mc")" 'HERE.parents[2] / "scripts"'
done

# --- style_terms.json, verdict words, '고객 권고' only in the rule rows ---
AR_TERMS=$("${AR_PY[@]}" - "$AR_DIR" <<'PY' 2>&1 || true
import json, pathlib, re, sys
d = pathlib.Path(sys.argv[1])
terms = json.loads((d / "scripts/style_terms.json").read_text(encoding="utf-8"))["terms"]
bad = []
for t in terms:
    try:
        re.compile(t["pattern"])
    except re.error as e:
        bad.append("bad regex %r: %s" % (t["pattern"], e))
    if not set(t.get("profiles", ["benchmark"])) <= {"benchmark", "poc"}:
        bad.append("unknown profile in %r" % t["pattern"])
    if not t.get("use"):
        bad.append("no 'use' for %r" % t["pattern"])
if not any(re.search(t["pattern"], "> **고객 권고**") for t in terms):
    bad.append("no term flags '고객 권고'")
for s in ("실측값을 봅니다", "세 가지 축으로 비교합니다", "핵심축", "비용 레버"):
    if not any(re.search(t["pattern"], s) for t in terms):
        bad.append("no term flags %r" % s)
for s in ("x축은 시간", "가로축", "세로축", "로그 압축", "인프라 구축", "축약본", "축소"):
    if any(re.search(t["pattern"], s) for t in terms):
        bad.append("a term flags %r" % s)
words = ["충족", "부분 충족", "미충족", "측정하지 않음"]
check = (d / "scripts/check_report.py").read_text(encoding="utf-8")
chart = (d / "scripts/chart_style.py").read_text(encoding="utf-8")
rules = (d / "references/poc-verdict-rules.md").read_text(encoding="utf-8")
for w in words:
    if w not in re.search(r"VERDICT_WORD = re\.compile\((.*)\)", check).group(1):
        bad.append("check_report VERDICT_WORD lacks %s" % w)
    if '"%s"' % w not in chart:
        bad.append("chart_style VERDICT_COLOR lacks %s" % w)
    if "| %s |" % w not in rules:
        bad.append("poc-verdict-rules table lacks %s" % w)
for f in sorted(d.rglob("*.md")):
    for no, line in enumerate(f.read_text(encoding="utf-8").split("\n"), 1):
        if "고객 권고" in line and not re.search(r'"고객 권고"', line):
            bad.append("%s:%d still uses 고객 권고" % (f, no))
print("\n".join(bad))
PY
)
assert_eq "aws-reports: style terms compile, flag 실측/축/레버 but not chart axes, profiles known, verdict words agree, no stale '고객 권고'" "" "$AR_TERMS"

# --- setup checks the report dependencies (check mode only, scratch HOME, offline) ---
AR_SETUP_HOME="$TEST_TMP/ar-setup-home"; mkdir -p "$AR_SETUP_HOME"
AR_SETUP=$(cd "$TEST_TMP" && env HOME="$AR_SETUP_HOME" UV_OFFLINE=1 bash "$PROJECT_ROOT/skills/setup/scripts/setup.sh" 2>&1 || true)
assert_contains "setup.sh check: has the aws-reports group" "$AR_SETUP" "== 보고서 (aws-reports)"
for ar_item in "NanumSquareOTF Regular" docx marked docx-preview jszip; do
    printf '%s\n' "$AR_SETUP" | grep -qE "^  \[(ok|miss)\] +${ar_item} " && pass "setup.sh check: reports '$ar_item'" \
        || fail "setup.sh check: reports '$ar_item'" "no [ok]/[miss] line for $ar_item"
done
# pkg_version reads the version whatever the indent or line ending (docx: 4 spaces, docx-preview: CRLF)
AR_PV="$TEST_TMP/ar-pkgver"; mkdir -p "$AR_PV"
printf '{\n    "name": "a",\n    "version": "9.15.1",\n' > "$AR_PV/four.json"
printf '{\r\n  "name": "b",\r\n  "version": "0.4.1",\r\n' > "$AR_PV/crlf.json"
printf '{\n  "name": "c",\n  "version": "18.1.1",\n  "x": {"version": "0.0.0"}\n' > "$AR_PV/two.json"
AR_PV_OUT=$(bash -c "$(sed -n '/^pkg_version() /p' skills/setup/scripts/setup.sh); for f in four crlf two; do pkg_version \"$AR_PV/\$f.json\"; done" 2>&1 | tr '\n' ' ')
assert_eq "setup.sh pkg_version: 4-space, CRLF and 2-space package.json" "9.15.1 0.4.1 18.1.1 " "$AR_PV_OUT"
AR_PINS=$(sed -n 's/^REPORT_NPM=(\(.*\))$/\1/p' skills/setup/scripts/setup.sh)
assert_eq "setup.sh REPORT_NPM pins the four report packages" "docx@9.15.1 marked@18.1.1 docx-preview@0.4.1 jszip@3.10.1" "$AR_PINS"
for ar_pin in $AR_PINS; do
    assert_contains "setup SKILL.md names the pinned ${ar_pin%@*} version" "$(cat skills/setup/SKILL.md)" "${ar_pin%@*} ${ar_pin#*@}"
done

# --- Code block (user rule of 2026-12-11): in the HTML file a code block is a macOS terminal window with a copy
# button; the Word file keeps its plain box. SKILL.md, markdown-spec.md, report.mjs and check_report.py say so together ---
AR_SPEC=$(cat "$AR_DIR/references/markdown-spec.md" 2>/dev/null)
AR_MJS=$(cat "$AR_DIR/scripts/report.mjs" 2>/dev/null)
AR_CHECK_TEXT=$(cat "$AR_DIR/scripts/check_report.py" 2>/dev/null)
assert_contains "aws-reports SKILL.md step 6: a code block is a terminal window in HTML and a plain box in Word" \
    "$(awk '/^## 6\. /{on=1; next} on && /^## /{on=0} on' "$AR_DIR/SKILL.md")" \
    'HTML에서는 복사 버튼이 있는 맥 터미널 창으로, Word에서는 옅은 회색 상자로 나온다 (2026-12-11 확정)'
for ar_s in 'Word에서는 옅은 회색 상자이고 HTML에서는 맥 터미널 창 모양이다 (2026-12-11 확정).' \
            '터미널 창은 제목 줄에 창 버튼 셋(빨강, 노랑, 초록), 언어 이름, 복사 버튼이 있고 라이트와 다크 테마에서 같은 어두운 창이다.' \
            '이름은 터미널 창의 제목 줄에 나오고, 쓰지 않으면 `text`가 된다.' \
            '인쇄할 때 터미널 창은 흰 바탕과 어두운 글자로 바뀌고 창 버튼과 복사 버튼은 나오지 않는다.' \
            '원고에는 코드 블록만 쓰고 HTML을 직접 쓰지 않는다.'; do
    assert_contains "aws-reports markdown-spec.md: '${ar_s:0:28}'" "$AR_SPEC" "$ar_s"
done
assert_not_contains "aws-reports markdown-spec.md: the code block is no longer a gray box in both files" "$AR_SPEC" "코드 블록은 옅은 회색 상자에 D2Coding으로"
assert_contains "report.mjs: a code block is the dark terminal window" "$(printf '%s\n' "$AR_MJS" | grep '^\.br-term{')" \
    "border-radius:10px;background:#181d25;color:#edf1f7"
assert_not_contains "report.mjs: the terminal window has no shadow" "$(printf '%s\n' "$AR_MJS" | grep '^\.br-term{')" "box-shadow"
assert_contains "report.mjs: three window buttons drawn by CSS (red, yellow, green)" "$(printf '%s\n' "$AR_MJS" | grep '^\.br-term-bar::before{')" \
    "background:#ff5f57;box-shadow:18px 0 0 #febc2e,36px 0 0 #28c840"
assert_eq "report.mjs: nothing in the terminal window moves (no animation, no transition)" "0" \
    "$(printf '%s\n' "$AR_MJS" | grep -E '^\.br-(term|copy)' | grep -cE 'animation|transition')"
assert_contains "report.mjs: the window has the language name and the copy button" "$AR_MJS" \
    '<button type="button" class="br-copy">복사</button></div><pre class="br-code"><code>'
assert_contains "report.mjs: the copy script is written only for a page with a code block" "$AR_MJS" 'const copyScript = terms ? `<script>'
assert_contains "report.mjs: the copy script has a fallback for a page that is no secure context" "$AR_MJS" "document.execCommand('copy')"
assert_contains "report.mjs: print turns the window light and hides the buttons" "$AR_MJS" ".br-term-bar::before,.br-copy{display:none}"
for ar_s in "outside a terminal window (div.br-term): no copy button" "a terminal window needs one language name (span.br-term-lang), one copy button" \
            "terminal window is not the dark window" "terminal window has no window buttons in CSS" "code blocks have a copy button but the page has no copy script"; do
    assert_contains "check_report.py: reports '$ar_s'" "$AR_CHECK_TEXT" "$ar_s"
done

# --- engine: only when node and the npm packages are reachable ---
AR_ROOT=""
if command -v node >/dev/null 2>&1; then
    for ar_r in $(printf '%s' "${NODE_PATH:-}" | tr ':' ' ') $(npm root -g 2>/dev/null); do
        if [ -f "$ar_r/docx/package.json" ] && [ -f "$ar_r/marked/package.json" ]; then AR_ROOT="$ar_r"; break; fi
    done
fi
if [ -z "$AR_ROOT" ]; then
    skip "aws-reports engine tests" "node, docx or marked not reachable (NODE_PATH, npm root -g); run my-plugins:setup install"
else
    AR_NODE=(env NODE_PATH="$AR_ROOT" node "$AR_DIR/scripts/report.mjs")
    for ar_kind in benchmark poc; do
        AR_LOG=$("${AR_NODE[@]}" "$AR_DIR/assets/examples/$ar_kind/example.md" --out-dir "$TEST_TMP/ar-$ar_kind" 2>&1); AR_RC=$?
        assert_eq "aws-reports $ar_kind example: report.mjs exits 0" "0" "$AR_RC"
        assert_contains "aws-reports $ar_kind example: no converter warnings" "$AR_LOG" "warnings=0"
        AR_OUT=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-$ar_kind/example.docx" "$TEST_TMP/ar-$ar_kind/example.html" \
                 --profile "$ar_kind" 2>&1); AR_RC=$?
        assert_eq "aws-reports $ar_kind example: check_report --profile $ar_kind exits 0" "0" "$AR_RC"
        assert_eq "aws-reports $ar_kind example: both files OK (no ERROR, no WARN)" "2" "$(printf '%s\n' "$AR_OUT" | grep -c '^   OK$')"
    done
    AR_OUT=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-poc/example.docx" --profile benchmark 2>&1)
    assert_contains "aws-reports: profiles differ (PoC example warns under benchmark)" "$AR_OUT" "첫 번째 섹션이 측정 환경"

    # Layout rules from the user's 2026-11-04 Word edits, on a fixture with 11-, 7-, 3-column and <br> tables
    "${AR_NODE[@]}" tests/fixtures/aws-reports-layout.md --out-dir "$TEST_TMP/ar-layout" >/dev/null 2>&1
    AR_LAYOUT=$("${AR_PY[@]}" - "$TEST_TMP/ar-layout/aws-reports-layout.docx" "$TEST_TMP/ar-layout/aws-reports-layout.html" <<'PY' 2>&1 || true
import re, sys, zipfile
doc = zipfile.ZipFile(sys.argv[1]).read("word/document.xml").decode()
html = open(sys.argv[2], encoding="utf-8").read()
tbls = re.findall(r"<w:tbl>.*?</w:tbl>", doc, re.S)
def head(t): return re.findall(r"<w:tc>.*?</w:tc>", re.findall(r"<w:tr[ >].*?</w:tr>", t, re.S)[0], re.S)
def centered(cells): return all('<w:jc w:val="center"/>' in c for c in cells)
h11, h7, h3, hbr = (head(t) for t in tbls[:4])
checks = [
    ("11-column table text 6.5 pt", set(re.findall(r'<w:sz w:val="(\d+)"/>', tbls[0])) <= {"13", "12"}),
    ("11-column headers centered", centered(h11)),
    ("7-column: unit on the second line", "<w:br/>" in h7[2] and ">On-Demand<" in h7[2]),
    ("7-column headers centered", centered(h7)),
    ("3-column headers keep column alignment", '<w:jc w:val="center"/>' not in "".join(h3) and '<w:jc w:val="right"/>' in h3[1]),
    ("<br> header splits and centers", "<w:br/>" in hbr[1] and centered(hbr)),
    ("html: same header splits", "On-Demand<br>(USD/시간)" in html and "JVM 사용<br>코어" in html),
    ("html: short note centered, long note not", '<p class="br-capnote one">짧은' in html and '<p class="br-capnote">아주 긴' in html),
]
print("\n".join(name for name, ok in checks if not ok))
PY
)
    assert_eq "aws-reports layout: header split and centering, wide-table size, caption-note alignment (Word, HTML)" "" "$AR_LAYOUT"

    # Negative checks: the checker catches an uncentered two-line header and a flipped caption note
    mkdir -p "$TEST_TMP/ar-neg/x" && cp "$TEST_TMP/ar-layout/aws-reports-layout.docx" "$TEST_TMP/ar-neg/n.docx"
    (cd "$TEST_TMP/ar-neg/x" && unzip -q ../n.docx word/document.xml 2>/dev/null) || true
    "${AR_PY[@]}" - "$TEST_TMP/ar-neg/x/word/document.xml" <<'PY' >/dev/null 2>&1 || true
import sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
i = s.index("<w:tbl>"); j = s.index("</w:tr>", i)
s = s[:i] + s[i:j].replace('<w:jc w:val="center"/>', '<w:jc w:val="left"/>') + s[j:]
k = s.index("짧은 주석"); a = max(s.rfind("<w:p>", 0, k), s.rfind("<w:p ", 0, k))
s = s[:a] + s[a:k].replace('<w:jc w:val="center"/>', "") + s[k:]
open(p, "w", encoding="utf-8").write(s)
PY
    (cd "$TEST_TMP/ar-neg/x" && zip -q ../n.docx word/document.xml 2>/dev/null) || true
    AR_OUT=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-neg/n.docx" 2>&1); AR_RC=$?
    assert_eq "aws-reports checker: broken Word layout exits 1" "1" "$AR_RC"
    assert_contains "aws-reports checker: reports the uncentered two-line header" "$AR_OUT" "two-line table header is not centered"
    assert_contains "aws-reports checker: reports the caption note alignment" "$AR_OUT" "caption note alignment"
    sed -e 's/<th class="ctr">인스턴스<\/th>/<th>인스턴스<\/th>/' -e 's/br-capnote one/br-capnote/' \
        "$TEST_TMP/ar-layout/aws-reports-layout.html" > "$TEST_TMP/ar-neg/n.html"
    AR_OUT=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-neg/n.html" 2>&1)
    assert_contains "aws-reports checker: html header rule" "$AR_OUT" "two-line table header is not centered"
    assert_contains "aws-reports checker: html caption note rule" "$AR_OUT" "caption note alignment class"

    # Code blocks (2026-12-11): three blocks (a language, none, one inside a box), each a terminal window in the HTML file
    mkdir -p "$TEST_TMP/ar-code"
    cat > "$TEST_TMP/ar-code/code.md" <<'MD'
---
title: 코드 블록 시험
---
리드 문단입니다.

## 측정 환경과 방법

부하 명령은 다음과 같습니다.

```bash
wrk -t8 -c200 <host> & echo "done"
```

언어 이름을 쓰지 않은 블록입니다.

```
plain output
```

<!-- pagebreak -->

## 종합 평가

> **확인한 설정**
>
> ```yaml
> replicas: 3
> ```

끝 문단입니다.
MD
    "${AR_NODE[@]}" "$TEST_TMP/ar-code/code.md" --out-dir "$TEST_TMP/ar-code/out" >/dev/null 2>&1
    AR_CODE=$("${AR_PY[@]}" - "$TEST_TMP/ar-code/out/code.html" "$TEST_TMP/ar-code/out/code.docx" <<'PY' 2>&1 || true
import re, sys, zipfile
s = open(sys.argv[1], encoding="utf-8").read()
body = s[s.index("<main"):]
print("windows", len(re.findall(r'<div class="br-term[ "]', body)))
print("langs", ",".join(re.findall(r'<span class="br-term-lang">([^<]*)</span>', body)))
print("buttons", body.count('<button type="button" class="br-copy">복사</button>'))
print("pres", len(re.findall(r"<pre\b", body)), body.count('</div><pre class="br-code"><code>'))
print("scripts", s.count("<script>"), "after-main", s.index("<script>") > s.index("</main>"))
print("escaped", 'wrk -t8 -c200 &lt;host&gt; &amp; echo &quot;done&quot;' in body)
print("in-box", bool(re.search(r'<aside class="br-note[^>]*>.*?<div class="br-term">.*?</aside>', body, re.S)))
doc = zipfile.ZipFile(sys.argv[2]).read("word/document.xml").decode("utf-8")
print("word", "replicas: 3" in doc, "복사" in doc, ">bash<" in doc)
PY
)
    assert_eq "aws-reports code blocks: three terminal windows with language names, copy buttons and one script; Word has the code only" \
        "windows 3|langs bash,text,yaml|buttons 3|pres 3 3|scripts 1 after-main True|escaped True|in-box True|word True False False" \
        "$(printf '%s' "$AR_CODE" | tr '\n' '|')"
    AR_OUT=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-code/out/code.html" 2>&1); AR_RC=$?
    assert_eq "aws-reports code blocks: check_report exits 0 on the page" "0" "$AR_RC"
    assert_not_contains "aws-reports code blocks: no ERROR on the page" "$AR_OUT" "ERROR"
    assert_eq "aws-reports: a page without a code block carries no script (PoC example)" "0" "$(grep -c '<script' "$TEST_TMP/ar-poc/example.html")"
    assert_eq "aws-reports: the benchmark example has one terminal window" "1" "$(grep -c '<div class="br-term">' "$TEST_TMP/ar-benchmark/example.html")"
    # ar_code_neg NAME OLD NEW NEEDLE: the page with every OLD replaced must fail with NEEDLE
    ar_code_neg() {
        local out rc
        "${AR_PY[@]}" - "$TEST_TMP/ar-code/out/code.html" "$TEST_TMP/ar-code/neg-$1.html" "$2" "$3" <<'PY' >/dev/null 2>&1 || { fail "aws-reports checker: $1" "fixture text not found: $2"; return; }
import sys
src, dst, old, new = sys.argv[1:]
s = open(src, encoding="utf-8").read()
if old not in s:
    sys.exit(1)
open(dst, "w", encoding="utf-8").write(s.replace(old, new))
PY
        out=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-code/neg-$1.html" 2>&1); rc=$?
        assert_contains "aws-reports checker: $1" "$out" "$4"
        assert_eq "aws-reports checker: $1 (exit 1)" "1" "$rc"
    }
    ar_code_neg "a code block outside a terminal window" '<div class="br-term">' '<div class="br-box">' \
        "3 code block(s) outside a terminal window (div.br-term): no copy button"
    ar_code_neg "a terminal window without the copy button" '<button type="button" class="br-copy">복사</button>' '' \
        "a terminal window needs one language name (span.br-term-lang), one copy button"
    ar_code_neg "a copy button without type=button" '<button type="button" class="br-copy">' '<button class="br-copy">' \
        "a terminal window needs one language name"
    ar_code_neg "a terminal window without the language name" '<span class="br-term-lang">' '<span class="br-name">' \
        "a terminal window needs one language name"
    ar_code_neg "a page without the copy script" "closest('.br-copy')" "closest('.br-none')" \
        "code blocks have a copy button but the page has no copy script"
    ar_code_neg "a changed window button color" '36px 0 0 #28c840' '36px 0 0 #2255cc' \
        "terminal window has no window buttons in CSS"
    ar_code_neg "a light code box instead of the dark window" 'border-radius:10px;background:#181d25;color:#edf1f7' \
        'border-radius:10px;background:#f7f8fa;color:#16191f' "terminal window is not the dark window"

    # PoC wording and structure warnings on a deliberately bad draft
    "${AR_NODE[@]}" tests/fixtures/aws-reports-poc-bad.md --out-dir "$TEST_TMP/ar-bad" >/dev/null 2>&1
    AR_OUT=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-bad/aws-reports-poc-bad.docx" \
             "$TEST_TMP/ar-bad/aws-reports-poc-bad.html" --profile poc 2>&1)
    for ar_w in '판정 "PASS"' '판정 "거의 충족"' '용어 "PASS"' '용어 "성공적으로"' '용어 "고객 권고"' \
                '첫 번째 섹션이 PoC 개요가 아님' '성공 기준 섹션이 없음' '마지막 섹션이 종합 평가와 다음 단계가 아님' '전체 판정'; do
        assert_contains "aws-reports poc profile warns: $ar_w" "$AR_OUT" "$ar_w"
    done
    AR_OUT=$("${AR_PY[@]}" "$AR_DIR/scripts/check_report.py" "$TEST_TMP/ar-bad/aws-reports-poc-bad.docx" --profile benchmark 2>&1)
    assert_not_contains "aws-reports benchmark profile skips PoC-only terms" "$AR_OUT" '용어 "PASS"'
    assert_contains "aws-reports benchmark profile still warns 고객 권고" "$AR_OUT" '용어 "고객 권고"'

    # Package lookup: npm root -g of a scratch prefix (symlinks to the found packages), and the setup hint when nothing is found
    mkdir -p "$TEST_TMP/ar-npmg/lib/node_modules" "$TEST_TMP/ar-npm-empty"
    ln -s "$AR_ROOT/docx" "$TEST_TMP/ar-npmg/lib/node_modules/docx"
    ln -s "$AR_ROOT/marked" "$TEST_TMP/ar-npmg/lib/node_modules/marked"
    if [ -d "$(env npm_config_prefix="$TEST_TMP/ar-npmg" npm root -g 2>/dev/null)" ]; then
        AR_LOG=$(env -u NODE_PATH npm_config_prefix="$TEST_TMP/ar-npmg" node "$AR_DIR/scripts/report.mjs" \
                 "$AR_DIR/assets/examples/poc/example.md" --out-dir "$TEST_TMP/ar-npmg-out" --only html 2>&1); AR_RC=$?
        assert_eq "aws-reports: report.mjs finds packages through npm root -g (no NODE_PATH)" "0" "$AR_RC"
    else
        skip "aws-reports: npm root -g lookup" "npm masked the scratch prefix path (UUID-like name in TMPDIR)"
    fi
    AR_LOG=$(cd "$TEST_TMP" && env -u NODE_PATH npm_config_prefix="$TEST_TMP/ar-npm-empty" node "$PROJECT_ROOT/$AR_DIR/scripts/report.mjs" \
             "$PROJECT_ROOT/$AR_DIR/assets/examples/poc/example.md" --out-dir "$TEST_TMP/ar-none" 2>&1); AR_RC=$?
    assert_eq "aws-reports: missing packages exit 1" "1" "$AR_RC"
    assert_contains "aws-reports: missing packages point to the setup skill" "$AR_LOG" "my-plugins setup skill"
fi

# --- example charts: verdicts computed from data.json (uv with a cached matplotlib; never the network) ---
if command -v uv >/dev/null 2>&1 && (cd "$TEST_TMP" && UV_OFFLINE=1 uv run --quiet --no-project --with matplotlib python -c 'import matplotlib') >/dev/null 2>&1; then
    touch "$TEST_TMP/ar-before-charts"
    AR_LOG=$(cd "$TEST_TMP" && UV_OFFLINE=1 uv run --quiet --no-project --with matplotlib python -B \
             "$PROJECT_ROOT/$AR_DIR/assets/examples/poc/make_charts.py" "$TEST_TMP/ar-charts" 2>&1)
    assert_contains "aws-reports poc example: verdicts computed from data.json" "$AR_LOG" "필수 5개 중 충족 4개"
    assert_file_exists "aws-reports poc example: criteria chart written to OUT_DIR" "$TEST_TMP/ar-charts/chart-criteria.png"
    assert_eq "aws-reports poc example: nothing written into the skill folder" "" \
        "$(find "$AR_DIR" \( -name __pycache__ -o -newer "$TEST_TMP/ar-before-charts" \) -print | tr '\n' ' ')"
else
    skip "aws-reports example charts" "uv or a cached matplotlib is not available (tests stay offline)"
fi
