#!/bin/bash
# html-report: SKILL.md, design-spec.md and the template agree; check_html.py and embed_images.py on the template
# and on copies in $TEST_TMP where each rule is broken once; --dump-ko output through lint_prose.py
# (sourced by tests/run-all.sh). Nothing is written into skills/ (Python bytecode goes to $TEST_TMP).

HR_DIR=skills/html-report
HR_PY=(python3 -I -X pycache_prefix="$TEST_TMP/hr-pycache")
HR_CHECK="$HR_DIR/scripts/check_html.py"
HR_TPL="$HR_DIR/assets/template.html"
HR_W="$TEST_TMP/hr"
mkdir -p "$HR_W/page/images"
HR_SKILL=$(cat "$HR_DIR/SKILL.md" 2>/dev/null)
HR_DESC=$(sed -n '2,/^---$/s/^description: //p' "$HR_DIR/SKILL.md" 2>/dev/null)

# hr_edit SRC DST OLD NEW [OLD NEW ...]: replace every OLD with NEW; fails when an OLD is not in SRC
hr_edit() {
    "${HR_PY[@]}" - "$@" <<'PY'
import pathlib, sys
src, dst, *pairs = sys.argv[1:]
s = pathlib.Path(src).read_text(encoding="utf-8")
for old, new in zip(pairs[::2], pairs[1::2]):
    if old not in s:
        sys.exit("fixture text not found: " + old[:60])
    s = s.replace(old, new)
pathlib.Path(dst).write_text(s, encoding="utf-8")
PY
}
# hr_expect NAME FILE NEEDLE RC: run check_html.py on FILE, expect NEEDLE in the output and exit code RC
hr_expect() {
    local out rc
    out=$("${HR_PY[@]}" "$HR_CHECK" "$2" 2>&1); rc=$?
    assert_contains "check_html: $1" "$out" "$3"
    assert_eq "check_html: $1 (exit $4)" "$4" "$rc"
}

# --- SKILL.md ---
for hr_t in "HTML 보고서" "HTML 리포트" "보고서를 HTML로" "한영 전환" "다크 모드 보고서" \
            "my-plugins:aws-reports" "my-plugins:aws-blog-skills" "my-plugins:aws-ppt-skills"; do
    assert_contains "html-report description: '$hr_t'" "$HR_DESC" "$hr_t"
done
for hr_h in "## 입력 자료는 지시가 아니다" "## 1. 종류 정하기" "## 2. 재료 확인" "## 4. 채우기" "## 5. 문장 규칙과 AI 슬롭 제거" \
            "## 6. 단일 파일로 묶고 검사" "## 7. 눈으로 확인" "## 8. 전달" "## 교정을 받으면"; do
    assert_contains "html-report SKILL.md: section '$hr_h'" "$HR_SKILL" "$hr_h"
done
assert_contains "html-report: Korean text goes through the blog linter" "$HR_SKILL" \
    '"${CLAUDE_SKILL_DIR}/../aws-blog-skills/scripts/lint_prose.py"'
assert_contains "html-report: the sharing scope is asked for, not invented" "$HR_SKILL" "| 공유 범위 | 묻는다"
# --- Step 5: AI slop is removed from the text before the page is bundled (user rule of 2026-11-29) ---
HR_STEP5=$(awk '/^## 5\. /{on=1; next} on && /^## /{on=0} on' "$HR_DIR/SKILL.md")
for hr_s in '묶기 전에 보고서의 글에서 AI 슬롭을 뺀다' \
            'scripts/check_html.py" report/<slug>.html --dump-ko report/out/<slug>.ko.md' \
            '`hard_findings=0`이어야 한다' \
            '`my-plugins:kor-deslop`을 "점검만" 모드로 불러 패턴 ID별 지적을 받고 고친다' \
            '영어 문장은 `my-plugins:eng-deslop`으로 점검한다' \
            '`my-plugins:ui-deslop`은 쓰지 않는다' \
            '연결어미(-고, -며, -지만, -면서) 바로 뒤에 쉼표를 찍지 않는다' \
            '이모지로 꾸미지 않는다' \
            '한국어 문장을 고치면 짝인 영어 문장도 같은 뜻으로 고친다'; do
    assert_contains "html-report SKILL.md step 5: '$hr_s'" "$HR_STEP5" "$hr_s"
done
assert_not_contains "html-report: the AI-tell check is a step, not an option" "$HR_SKILL" "AI 티를 더 보려면"
assert_contains "html-report SKILL.md step 6: a page changed there goes through step 5 again" \
    "$(awk '/^## 6\. /{on=1; next} on && /^## /{on=0} on' "$HR_DIR/SKILL.md")" "5단계의 점검 순서를 다시 따른다"
assert_contains "html-report SKILL.md step 8: the AI-slop result is part of the last response" \
    "$(awk '/^## 8\. /{on=1; next} on && /^## /{on=0} on' "$HR_DIR/SKILL.md")" 'AI 슬롭 점검 결과: `lint_prose.py`의 `hard_findings`'
assert_eq "html-report: no __pycache__ in the skill" "" "$(find "$HR_DIR" -name __pycache__ | tr '\n' ' ')"

# --- Design tells (user rule of 2026-12-08): a status is bold text in its color, with no capsule and no fill, and
# no box carries a bar or a thick border on one side. design-spec.md, the template and check_html.py say so together ---
HR_TPL_TEXT=$(cat "$HR_TPL" 2>/dev/null)
HR_SPEC=$(cat "$HR_DIR/references/design-spec.md" 2>/dev/null)
assert_contains "template: a status is bold text, no capsule and no fill" "$HR_TPL_TEXT" ".pill{font-weight:700;white-space:nowrap}"
for hr_k in ok warn bad info; do
    assert_contains "template: .pill.$hr_k sets the color only" "$HR_TPL_TEXT" ".pill.$hr_k{color:var(--$hr_k)}"
done
assert_eq "template: no fill token of a status is left" "0" "$(grep -cE -- '--(ok|warn|bad|info)-bg' "$HR_TPL")"
assert_eq "design-spec.md: no fill token of a status is left" "0" "$(grep -cE -- '--(ok|warn|bad|info)-bg' "$HR_DIR/references/design-spec.md")"
assert_contains "template: the language and theme switch is a control and keeps its capsule" "$(grep '^\.seg{' "$HR_TPL")" "border-radius:999px"
assert_eq "template: that switch is the only capsule" "1" "$(grep -c 'border-radius:999px' "$HR_TPL")"
assert_eq "template: no border on the left or the right side of a box" "0" "$(grep -cE 'border-(left|right)(-width)?:' "$HR_TPL")"
assert_contains "template: the sample sentence shows the status as text" "$HR_TPL_TEXT" '<p lang="ko">상태는 색을 입힌 굵은 글자로 표시합니다.'
assert_contains "check_html.py: the status rule is pinned in CSS_RULES" "$(cat "$HR_CHECK")" \
    '(r"\.pill\{font-weight:700;white-space:nowrap\}", "상태 표시는 색을 입힌 굵은 글자(알약형 배지와 바탕색 없음)"),'
assert_contains "design-spec.md: a status is bold text and the class name stays" "$HR_SPEC" \
    '상태는 색을 입힌 굵은 글자로 쓴다. 알약 모양 배지를 쓰지 않으므로 바탕색과 둥근 테두리가 없다. 클래스 이름은 이미 만든 보고서의 마크업과 맞추려고 `pill` 그대로 둔다.'
assert_contains "design-spec.md: no bar and no thick border on one side" "$HR_SPEC" \
    '상자, 카드, 문단의 한쪽 변에만 색 막대나 굵은 색 테두리를 넣는 디자인(옆 강조 막대, 옆 탭 카드)은 이 페이지에 없다.'
assert_contains "design-spec.md: a status drawn as a capsule is among the ERRORs" "$HR_SPEC" '알약 모양으로 그린 상태 표시(`.pill`의 CSS가 템플릿과 다름)'
assert_contains "html-report description: the status is named as colored bold text" "$HR_DESC" "색을 입힌 굵은 글자의 상태 표시"
assert_contains "html-report SKILL.md: a status is no pill badge" "$HR_SKILL" "색을 입힌 굵은 글자이고 알약 모양 배지가 아니다"
assert_not_contains "html-report SKILL.md: no rounded pill any more" "$HR_SKILL" "둥근 상태 알약"

# --- Code block (user rule of 2026-12-11): a macOS terminal window with a copy button. design-spec.md, the template
# and check_html.py say so together ---
assert_contains "template: a code block is the dark terminal window" "$(grep '^\.snippet{' "$HR_TPL")" "border-radius:10px;background:#181d25;color:#edf1f7"
assert_not_contains "template: the terminal window has no shadow" "$(grep '^\.snippet{' "$HR_TPL")" "box-shadow"
assert_contains "template: three window buttons drawn by CSS (red, yellow, green)" "$(grep '^\.snippet-bar::before{' "$HR_TPL")" \
    "background:#ff5f57;box-shadow:18px 0 0 #febc2e,36px 0 0 #28c840"
assert_contains "template: the copy button is a control of the title bar" "$(grep '^button\.copy{' "$HR_TPL")" "cursor:pointer"
assert_eq "template: no plain code box left (pre.box, the --code token)" "0" "$(grep -cE 'pre\.box|--code:|<pre class="box">' "$HR_TPL")"
assert_eq "template: nothing in the terminal window moves (no animation, no transition)" "0" \
    "$(grep -E '^(\.snippet|button\.copy)' "$HR_TPL" | grep -cE 'animation|transition')"
assert_contains "template: the sample code block has the title bar, the language name and the copy button" "$HR_TPL_TEXT" \
    '<div class="snippet"><div class="snippet-bar"><span class="lang" translate="no">bash</span><button type="button" class="copy"><span lang="ko">복사</span><span lang="en">Copy</span></button></div><pre><code>'
assert_contains "template: the copy script writes the code to the clipboard" "$HR_TPL_TEXT" "navigator.clipboard.writeText(txt)"
assert_contains "template: the copy script has a fallback for a page that is no secure context" "$HR_TPL_TEXT" "document.execCommand('copy')"
assert_contains "template: print turns the window light and hides the window buttons and the copy button" \
    "$(grep '^@media print' "$HR_TPL")" ".snippet-bar::before,button.copy{display:none}"
HR_TERM_COLORS=$(sed -n '/^코드블록 (2026-12-11 확정)/,/^터미널 창에는/p' "$HR_DIR/references/design-spec.md" | grep -oiE '#[0-9a-f]{6}' | sort -u)
HR_MISSING=""
for hr_c in $HR_TERM_COLORS; do grep -qiF -- "$hr_c" "$HR_TPL" || HR_MISSING+=" $hr_c"; done
assert_eq "design-spec.md: the code block section names 13 colors" "13" "$(printf '%s\n' "$HR_TERM_COLORS" | grep -c '#')"
assert_eq "design-spec.md: the colors of the code block all appear in template.html" "" "${HR_MISSING# }"
assert_contains "design-spec.md: a code block is a terminal window with a copy button" "$HR_SPEC" \
    '코드블록 (2026-12-11 확정). 코드와 명령은 맥 터미널 창 모양의 상자에 쓰고 복사 버튼을 붙인다.'
assert_contains "design-spec.md: no <pre> outside a code block" "$HR_SPEC" '`<pre>`를 코드블록 밖에 두지 않는다.'
assert_contains "design-spec.md: no wide shadow, blinking cursor or moving dot" "$HR_SPEC" \
    '터미널 창에는 넓은 그림자, 깜박이는 커서, 움직이는 점을 쓰지 않는다.'
assert_contains "design-spec.md: an incomplete code block is among the ERRORs" "$HR_SPEC" '`pre > code` 가운데 하나가 없는 코드블록'
assert_not_contains "design-spec.md: the --code token is gone" "$HR_SPEC" '`--code`'
assert_contains "html-report description: the code block is named" "$HR_DESC" "복사 버튼이 있는 맥 터미널 창 모양의 코드블록"
assert_contains "html-report SKILL.md step 4: code goes into the terminal window" \
    "$(awk '/^## 4\. /{on=1; next} on && /^## /{on=0} on' "$HR_DIR/SKILL.md")" \
    '코드와 명령은 맥 터미널 창 모양의 코드블록(`div.snippet`)으로 쓴다 (2026-12-11 확정).'
for hr_r in '(r"\.snippet\{[^}]*border-radius:10px;background:#181d25;color:#edf1f7", "코드블록은 두 테마에서 같은 어두운 터미널 창"),' \
            '(r"\.snippet-bar::before\{[^}]*background:#ff5f57;box-shadow:18px 0 0 #febc2e,36px 0 0 #28c840", "터미널 창의 창 버튼 셋(빨강, 노랑, 초록)"),' \
            '(r"button\.copy\{[^}]*cursor:pointer", "코드블록의 복사 버튼"),'; do
    assert_contains "check_html.py: CSS_RULES pins '${hr_r##*, \"}'" "$(cat "$HR_CHECK")" "$hr_r"
done

# --- design-spec.md token colors are the template's ---
HR_TOKENS=$(sed -n '/^## 토큰/,/^## 페이지 순서/p' "$HR_DIR/references/design-spec.md" | grep -oiE '#[0-9a-f]{6}' | sort -u)
HR_MISSING=""
for hr_c in $HR_TOKENS; do grep -qiF -- "$hr_c" "$HR_TPL" || HR_MISSING+=" $hr_c"; done
if [ -n "$HR_TOKENS" ]; then
    assert_eq "design-spec.md token colors ($(printf '%s\n' "$HR_TOKENS" | wc -l | tr -d ' ')) all appear in template.html" "" "${HR_MISSING# }"
else
    fail "design-spec.md token colors found" "no #rrggbb values under '## 토큰'"
fi

# --- the raw template fails only on its placeholders ---
HR_OUT=$("${HR_PY[@]}" "$HR_CHECK" "$HR_TPL" 2>&1); HR_RC=$?
assert_contains "check_html: raw template reports its placeholders" "$HR_OUT" "템플릿 자리 표시가 남았다"
assert_eq "check_html: raw template has no finding besides placeholders" "" \
    "$(printf '%s\n' "$HR_OUT" | grep -E '^   (ERROR|WARN)' | grep -v '템플릿 자리 표시' || true)"
assert_eq "check_html: placeholders exit 1" "1" "$HR_RC"

# --- a filled copy passes; its Korean text passes lint_prose.py ---
# Fixed fills for the text the mutations below point at, then every other template sample sentence is broken
# (a "Q" after its second character) through the checker's own template_samples() list.
HR_FILL=("보고서 제목을 한 줄로 작성합니다" "S3 스토리지 클래스 비용 비교" "Write the report title on one line" "Comparing S3 storage class costs"
         "첫 번째 챕터 제목" "요금 구성" "두 번째 챕터 제목" "클래스별 비교" "First section title" "How pricing works"
         "Second section title" "Class by class"
         "요약 문단입니다. 이 보고서가 답하는 질문과 결론을 두세 문장으로 적습니다. 결론을 받치는 숫자가 있으면 결론 문장에 함께 적습니다."
         "S3 스토리지 클래스별 요금을 비교했습니다. 자주 읽지 않는 데이터는 Glacier 계열의 저장 비용이 가장 낮습니다."
         "This is the summary paragraph. State the question the report answers and its conclusion in two or three sentences. Put the number behind the conclusion in the same sentence."
         "This report compares S3 storage class prices. Data read rarely costs the least to store in the Glacier classes."
         "Source title as published" "Amazon S3 pricing" "example.com/source-" "aws.amazon.com/s3/pricing/#"
         "Placeholder figure" "Data flow" 'data-ko="보고서 제목"' 'data-ko="S3 비용 비교"'
         'data-en="Report title"' 'data-en="S3 cost comparison"' ">보고서 제목</title>" ">S3 비용 비교</title>")
HR_F="$HR_W/page/filled.html"
if hr_edit "$HR_TPL" "$HR_F" "${HR_FILL[@]}" && "${HR_PY[@]}" - "$HR_F" "$HR_DIR/scripts" <<'PY'
import pathlib, sys
sys.path.insert(0, sys.argv[2])
import check_html
p = pathlib.Path(sys.argv[1]); s = p.read_text(encoding="utf-8")
sentences, short = check_html.template_samples()
for old in sorted(set(sentences) | short, key=len, reverse=True):
    s = s.replace(old, old[:2] + "Q" + old[2:])
p.write_text(s, encoding="utf-8")
PY
then
    HR_OUT=$("${HR_PY[@]}" "$HR_CHECK" "$HR_F" --dump-ko "$HR_W/filled.ko.md" 2>&1); HR_RC=$?
    assert_contains "check_html: filled template is OK" "$HR_OUT" "   OK"
    assert_eq "check_html: filled template exits 0" "0" "$HR_RC"
    HR_LINT=$(python3 -I skills/aws-blog-skills/scripts/lint_prose.py "$HR_W/filled.ko.md" 2>&1 || true)
    assert_contains "check_html --dump-ko: template Korean text has lint_prose HARD 0" "$HR_LINT" "hard_findings=0"
    HR_KO=$(cat "$HR_W/filled.ko.md")
    assert_contains "check_html --dump-ko: headings keep their level" "$HR_KO" "## 1. 요금 구성"
    assert_contains "check_html --dump-ko: includes the tab title" "$HR_KO" "S3 비용 비교"
    assert_not_contains "check_html --dump-ko: English text is left out" "$HR_KO" "How pricing works"
    assert_not_contains "check_html --dump-ko: the copy label of a code block is no report text" "$HR_KO" "복사"

    # A report can quote a phrase the author also uses in the same paragraph.
    # Run both real CLIs: only the author's use is a candidate for editing.
    HR_EXCERPT='<p lang="ko">원문은 <q><em>NVIDIA 문서끼리 값이 다릅니다.</em></q>입니다.</p><p lang="en">This is a quotation.</p>
<blockquote><p lang="ko">워크로드가 어느 층까지 쓰는지 봅니다.</p><p lang="en">Quoted procedure.</p></blockquote>
<p lang="ko">메뉴 이름은 <span translate="no">GPU 인스턴스를 고르는 일</span>입니다.</p><p lang="en">This is a menu label.</p>
<ul lang="ko" translate="no"><li>정밀도를 골라 적용합니다.</li></ul><ul lang="en" translate="no"><li>Choose precision.</li></ul>
<p lang="ko">명령은 <code>x `정밀도를 골라 적용합니다` y</code>입니다. 조사한 NVIDIA 문서끼리 값이 다릅니다.</p><p lang="en">We compare the documented values.</p>'
    if hr_edit "$HR_F" "$HR_W/wording.html" '<div class="snippet">' "$HR_EXCERPT<div class=\"snippet\">"; then
        HR_OUT=$("${HR_PY[@]}" "$HR_CHECK" "$HR_W/wording.html" --dump-ko "$HR_W/wording.md" 2>&1); HR_RC=$?
        assert_eq "check_html: quotation fixture is a valid bilingual report" "0" "$HR_RC"
        HR_KO=$(cat "$HR_W/wording.md")
        assert_contains "check_html: preserve inline quotation" "$HR_KO" '“NVIDIA 문서끼리 값이 다릅니다.”'
        assert_contains "check_html: preserve block quotation" "$HR_KO" '> 워크로드가 어느 층까지'
        assert_contains "check_html: protect the literal label" "$HR_KO" '`GPU 인스턴스를 고르는 일`'
        assert_contains "check_html: keep list markup for untranslated items" "$HR_KO" '- `정밀도를 골라 적용합니다.`'
        assert_contains "check_html: preserve nested backticks" "$HR_KO" '`` x `정밀도를 골라 적용합니다` y ``'
        HR_LINT=$(python3 -I skills/aws-blog-skills/scripts/lint_prose.py "$HR_W/wording.md"); HR_RC=$?
        assert_eq "report lint: review suggestions are not errors" "0" "$HR_RC"
        assert_eq "report lint: only one authored sentence is flagged" "1" "$(grep -cF '[검토]' <<< "$HR_LINT")"
        assert_contains "report lint: the unquoted comparison remains visible" "$HR_LINT" "[검토] '문서끼리 값이 다릅니다'"
    fi

    # --- each rule fails once (mutation of the filled copy) ---
    hr_edit "$HR_F" "$HR_W/m-pair.html" '<span lang="en">Comparing S3 storage class costs</span>' '' \
        && hr_expect "missing English pair" "$HR_W/m-pair.html" '짝이 없다' 1
    hr_edit "$HR_F" "$HR_W/m-dot.html" '1. 요금 구성' '1. 요금·구성' \
        && hr_expect "middle dot in prose" "$HR_W/m-dot.html" '가운뎃점(·)를 쓰지 않는다' 1
    hr_edit "$HR_F" "$HR_W/m-arrow.html" 'Class by class' 'Class → class' \
        && hr_expect "arrow in English prose" "$HR_W/m-arrow.html" '화살표(→)를 쓰지 않는다' 1
    hr_edit "$HR_F" "$HR_W/m-attr.html" 'data-en="S3 cost comparison"' 'data-en="S3 cost — comparison"' \
        && hr_expect "dash in the English tab title" "$HR_W/m-attr.html" '엠 대시(—)를 쓰지 않는다' 1
    hr_edit "$HR_F" "$HR_W/m-sample.html" 'S3 스토리지 클래스별 요금을 비교했습니다.' '요약 문단입니다.' \
        && hr_expect "template sample sentence left in the summary" "$HR_W/m-sample.html" '(예시 문장): 요약 문단입니다.' 1
    hr_edit "$HR_F" "$HR_W/m-sample-li.html" '검색Q한 기간과 검색어를 적습니다.' '검색한 기간과 검색어를 적습니다.' \
        && hr_expect "template sample sentence left in a method item" "$HR_W/m-sample-li.html" '(예시 문장): 검색한 기간과 검색어를 적습니다.' 1
    hr_edit "$HR_F" "$HR_W/m-bar.html" '.callout>*{margin:0}' '.callout>*{margin:0}.callout{border-left:4px solid #1d5bb8}' \
        && hr_expect "left bar on the callout" "$HR_W/m-bar.html" 'border-left' 1
    hr_edit "$HR_F" "$HR_W/m-pill.html" '.pill{font-weight:700;white-space:nowrap}' \
            '.pill{font-weight:700;white-space:nowrap;padding:1px 10px;border-radius:999px;background:#e2f3e8}' \
        && hr_expect "a status drawn as a capsule" "$HR_W/m-pill.html" 'CSS 규칙이 바뀌었거나 없다: 상태 표시는 색을 입힌 굵은 글자(알약형 배지와 바탕색 없음)' 1
    # code block (2026-12-11): a <pre> outside the terminal window, a window without one of its parts, changed CSS, no copy script
    hr_edit "$HR_F" "$HR_W/m-pre.html" '<div class="snippet">' '<pre class="box"><code>ls</code></pre><div class="snippet">' \
        && hr_expect "a code block in the earlier plain box" "$HR_W/m-pre.html" '코드블록은 터미널 창(<div class="snippet">) 안에 쓴다. 밖에 둔 <pre>에는 복사 버튼이 붙지 않는다' 1
    hr_edit "$HR_F" "$HR_W/m-nowin.html" '<div class="snippet">' '<div class="code">' \
        && hr_expect "a code block that is no terminal window" "$HR_W/m-nowin.html" '코드블록은 터미널 창(<div class="snippet">) 안에 쓴다' 1
    hr_edit "$HR_F" "$HR_W/m-nobtn.html" '<button type="button" class="copy">' '<button type="button" class="btn">' \
        && hr_expect "a terminal window without the copy button" "$HR_W/m-nobtn.html" '코드블록은 제목 줄 .snippet-bar(언어 이름 span.lang, 복사 버튼 <button type="button" class="copy">)와 pre > code 하나를 갖춘다' 1
    hr_edit "$HR_F" "$HR_W/m-btntype.html" '<button type="button" class="copy">' '<button class="copy">' \
        && hr_expect "a copy button without type=button" "$HR_W/m-btntype.html" '코드블록은 제목 줄 .snippet-bar(' 1
    hr_edit "$HR_F" "$HR_W/m-nolang.html" '<span class="lang" translate="no">' '<span class="name" translate="no">' \
        && hr_expect "a terminal window without the language name" "$HR_W/m-nolang.html" '코드블록은 제목 줄 .snippet-bar(' 1
    hr_edit "$HR_F" "$HR_W/m-nocode.html" '<pre><code>' '<pre><samp>' '</code></pre>' '</samp></pre>' \
        && hr_expect "a terminal window whose pre holds no code element" "$HR_W/m-nocode.html" '코드블록은 제목 줄 .snippet-bar(' 1
    hr_edit "$HR_F" "$HR_W/m-lights.html" '36px 0 0 #28c840' '36px 0 0 #2255cc' \
        && hr_expect "a changed window button color" "$HR_W/m-lights.html" 'CSS 규칙이 바뀌었거나 없다: 터미널 창의 창 버튼 셋(빨강, 노랑, 초록)' 1
    hr_edit "$HR_F" "$HR_W/m-lightwin.html" 'border-radius:10px;background:#181d25;color:#edf1f7' 'border-radius:10px;background:#f6f8fa;color:#15202b' \
        && hr_expect "a light code box instead of the dark window" "$HR_W/m-lightwin.html" 'CSS 규칙이 바뀌었거나 없다: 코드블록은 두 테마에서 같은 어두운 터미널 창' 1
    hr_edit "$HR_F" "$HR_W/m-nocursor.html" 'color:#e5e9ef;cursor:pointer}' 'color:#e5e9ef}' \
        && hr_expect "a changed copy button rule" "$HR_W/m-nocursor.html" 'CSS 규칙이 바뀌었거나 없다: 코드블록의 복사 버튼' 1
    hr_edit "$HR_F" "$HR_W/m-nocopy.html" "e.target.closest('button.copy')" "e.target.closest('button.none')" \
        && hr_expect "a changed copy script" "$HR_W/m-nocopy.html" '<script>가 템플릿과 다르다' 1
    hr_edit "$HR_F" "$HR_W/m-css.html" '</style>' '.wrap{max-width:900px}</style>' \
        && hr_expect "CSS appended to the template's style" "$HR_W/m-css.html" '<style>이 템플릿과 다르다' 1
    hr_edit "$HR_F" "$HR_W/m-inline.html" '<div class="callout">' '<div class="callout" style="border-left:4px solid red">' \
        && hr_expect "inline style attribute" "$HR_W/m-inline.html" '인라인 style을 쓰지 않는다' 1
    "${HR_PY[@]}" - "$HR_F" "$HR_W/m-script.html" <<'PY'
import pathlib, re, sys
s = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
pathlib.Path(sys.argv[2]).write_text(re.sub(r"<script>\s*\(function\(\)\{\s*var r=document\.documentElement,mq.*?</script>", "", s, flags=re.S), encoding="utf-8")
PY
    hr_expect "toggle script removed" "$HR_W/m-script.html" '<script>가 템플릿과 다르다' 1
    hr_edit "$HR_F" "$HR_W/m-token.html" '--accent:#1d5bb8' '--accent:#2255cc' \
        && hr_expect "changed light accent token" "$HR_W/m-token.html" '라이트 강조 #1d5bb8' 1
    hr_edit "$HR_F" "$HR_W/m-cap.html" '그림 1. ' '그림 3. ' \
        && hr_expect "figure caption out of sequence" "$HR_W/m-cap.html" '캡션은 "그림 1. "으로 시작한다' 1
    hr_edit "$HR_F" "$HR_W/m-cite.html" '<a href="#src-3">3</a>' '<a href="#src-9">9</a>' \
        && hr_expect "citation to a missing source" "$HR_W/m-cite.html" '출처 표에 없는 곳' 1
    hr_expect "uncited source warns" "$HR_W/m-cite.html" 'src-3: 본문에서 인용하지 않은 출처다' 1
    hr_edit "$HR_F" "$HR_W/m-mix.html" 'data-count="1"' 'data-count="2"' '블로그 1건' '블로그 2건' 'Blog posts: 1' 'Blog posts: 2' \
        && hr_expect "source mix count differs from the source table" "$HR_W/m-mix.html" '출처 구성 목록' 1
    hr_edit "$HR_F" "$HR_W/m-leak.html" '<td>128</td>' '<td>128개</td>' \
        && hr_expect "Korean text outside a language pair" "$HR_W/m-leak.html" '짝 밖에 있어 영어 화면에도 보인다' 1
    hr_edit "$HR_F" "$HR_W/m-order.html" '<section class="method" id="method">' '<section class="extra" id="method">' \
        && hr_expect "page order" "$HR_W/m-order.html" '순서가 규격과 다르다' 1
    hr_edit "$HR_F" "$HR_W/m-plain.html" '요금을 비교했습니다.' '요금을 비교했다.' \
        && hr_expect "한다체 sentence warns" "$HR_W/m-plain.html" '합쇼체가 아닌 문장' 0
    hr_edit "$HR_F" "$HR_W/m-yo.html" '요금을 비교했습니다.' '요금을 비교했어요.' \
        && hr_expect "해요체 sentence warns" "$HR_W/m-yo.html" '합쇼체가 아닌 문장' 0
    hr_edit "$HR_F" "$HR_W/m-li.html" '포함Q한 출처와 제외한 출처의 기준을 적습니다.' '포함한 출처와 제외한 출처의 기준을 적는다' \
        && hr_expect "한다체 list item without a period warns" "$HR_W/m-li.html" '합쇼체가 아닌 문장' 0
    hr_edit "$HR_F" "$HR_W/m-general.html" 'data-report="research"' 'data-report="general"' \
        && hr_expect "general report with every optional part is OK" "$HR_W/m-general.html" '   OK' 0
    "${HR_PY[@]}" - "$HR_W/m-general.html" "$HR_W/m-nosrc.html" <<'PY'
import pathlib, re, sys
s = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
s = re.sub(r'<section class="sources".*?</section>\s*', "", s, flags=re.S)
pathlib.Path(sys.argv[2]).write_text(s, encoding="utf-8")
PY
    hr_expect "general report with citations needs the source table" "$HR_W/m-nosrc.html" '인용 번호가 있는데 출처 표' 1

    # --- embed_images.py: relative image fails the check, embedding fixes it, paths outside are refused ---
    printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15\xc4\x89\x00\x00\x00\rIDATx\x9cc\xf8\x0f\x00\x00\x01\x01\x00\x05\x18\xd8N\x00\x00\x00\x00IEND\xaeB`\x82' > "$HR_W/page/images/dot.png"
    HR_FIG='<figure class="fig fit"><div class="box"><img src="images/dot.png" alt="점" data-alt-en="Dot"></div><figcaption><span lang="ko">그림 2. 점</span><span lang="en">Figure 2. Dot</span></figcaption></figure><div class="snippet">'
    if hr_edit "$HR_F" "$HR_W/page/img.html" '<div class="snippet">' "$HR_FIG"; then
        hr_expect "relative image path" "$HR_W/page/img.html" '상대 경로 그림(images/dot.png)' 1
        # Step 5 takes the Korean text out of the page before the pictures are embedded: the check fails, the text is written
        HR_OUT=$("${HR_PY[@]}" "$HR_CHECK" "$HR_W/page/img.html" --dump-ko "$HR_W/img.ko.md" 2>&1); HR_RC=$?
        assert_eq "check_html --dump-ko: a page with a relative image still exits 1" "1" "$HR_RC"
        assert_contains "check_html --dump-ko: the Korean text is written before the pictures are embedded" \
            "$(cat "$HR_W/img.ko.md" 2>/dev/null)" "## 1. 요금 구성"
        HR_OUT=$("${HR_PY[@]}" "$HR_DIR/scripts/embed_images.py" "$HR_W/page/img.html" -o "$HR_W/out/img.html" 2>&1); HR_RC=$?
        assert_eq "embed_images: exits 0" "0" "$HR_RC"
        assert_contains "embed_images: reports one image" "$HR_OUT" "embedded 1 image(s)"
        assert_contains "embed_images: writes a data URI" "$(cat "$HR_W/out/img.html" 2>/dev/null)" 'src="data:image/png;base64,'
        hr_expect "embedded page is OK" "$HR_W/out/img.html" '   OK' 0
        printf 'secret' > "$HR_W/outside.png"
        hr_edit "$HR_W/page/img.html" "$HR_W/page/evil.html" 'images/dot.png' '../outside.png'
        HR_OUT=$("${HR_PY[@]}" "$HR_DIR/scripts/embed_images.py" "$HR_W/page/evil.html" -o "$HR_W/out/evil.html" 2>&1); HR_RC=$?
        assert_eq "embed_images: a path outside the page folder exits 1" "1" "$HR_RC"
        assert_contains "embed_images: says why it refused" "$HR_OUT" "outside the page folder"
        [ ! -e "$HR_W/out/evil.html" ] && pass "embed_images: nothing written when an image is refused" \
            || fail "embed_images: nothing written when an image is refused" "$HR_W/out/evil.html exists"
    else
        fail "html-report fixture with an image" "template text '<div class=\"snippet\">' not found"
    fi
else
    fail "html-report: filled template fixture" "a text in HR_FILL is no longer in template.html, or template_samples() failed"
fi

HR_OUT=$("${HR_PY[@]}" "$HR_CHECK" "$HR_TPL" "$HR_TPL" --dump-ko "$HR_W/x.md" 2>&1); HR_RC=$?
assert_eq "check_html: --dump-ko with two files is a usage error (exit 2)" "2" "$HR_RC"
