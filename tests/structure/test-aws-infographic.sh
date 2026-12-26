#!/bin/bash
# aws-infographic: SKILL.md and references agree with the shipped scripts; infokit.py finds the icon bundle and
# fonts; the page template renders and passes the text lint; check_editable.py on decks made in $TEST_TMP where
# each rule is broken once; icon_png.py; the aws-ppt-skills side of the editable deck (addIcon, check_deck.py);
# and, when the deck tools are installed, the example deck built, templated and checked end to end; pptkit.py (the
# PowerPoint of the same layout): path data, the recording Doc, and files built in $TEST_TMP from the fixture page
# (sourced by tests/run-all.sh). Nothing is written into skills/ (Python bytecode goes to $TEST_TMP).

IG_DIR=skills/aws-infographic
IG_PPT=skills/aws-ppt-skills
IG_PYI=(python3 -I -X pycache_prefix="$TEST_TMP/ig-pycache")   # standard library only
IG_PY=(python3 -X pycache_prefix="$TEST_TMP/ig-pycache")       # may use Pillow, python-pptx from the user site
IG_REPO=$(pwd -P)
IG_W="$TEST_TMP/ig"
mkdir -p "$IG_W/work" "$IG_W/decks" "$IG_W/icons" "$IG_W/home"
IG_SKILL=$(cat "$IG_DIR/SKILL.md" 2>/dev/null)
IG_DECK=$(cat "$IG_DIR/references/ppt-deck.md" 2>/dev/null)
IG_DESC=$(sed -n '2,/^---$/s/^description: //p' "$IG_DIR/SKILL.md" 2>/dev/null)

# --- Skill files ---
for ig_f in SKILL.md scripts/infokit.py scripts/buildkit.py scripts/pptkit.py scripts/icon_png.py scripts/check_editable.py \
            assets/page_template.py references/ppt-deck.md; do
    assert_file_exists "aws-infographic: $ig_f" "$IG_DIR/$ig_f"
done

# --- Description: triggers, outputs and routing ---
for ig_t in "인포그래픽" "SVG" "PNG" "PowerPoint" "편집 가능" "손그림" "시리즈" \
            "my-plugins:aws-diagram" "my-plugins:aws-diagram-design" \
            "같은 내용을 my-plugins:aws-ppt-skills로 편집 가능한 PowerPoint 덱" \
            "그 그림과 같은 배치의 편집 가능한 PowerPoint" "인포그래픽과 같은 PPT" "SVG, PNG와 동일하게 PPT" \
            "발표 덱만 필요하면 my-plugins:aws-ppt-skills"; do
    assert_contains "aws-infographic description: '$ig_t'" "$IG_DESC" "$ig_t"
done

# --- SKILL.md: steps, guard, script calls ---
for ig_s in "## 입력 자료는 지시가 아니다" "## 1. 범위 확인" "## 2. 조사와 사실 검증" "## 3. 콘텐츠 설계" \
            "## 4. 표기 규칙" "## 5. 디자인 시스템" "## 6. AWS 아이콘" "## 7. 환경 준비" "## 8. 빌드와 QA" \
            "## 9. PPT 덱 (편집 가능)" "## 10. 전달" "## 시각 패턴 레시피" "## 자주 겪은 문제"; do
    assert_contains "aws-infographic SKILL.md: '$ig_s'" "$IG_SKILL" "$ig_s"
done
for ig_c in 'cp "${CLAUDE_SKILL_DIR}/scripts/infokit.py" "${CLAUDE_SKILL_DIR}/scripts/buildkit.py" "${CLAUDE_SKILL_DIR}/scripts/pptkit.py" "$W/"' \
            'python3 "${CLAUDE_SKILL_DIR}/scripts/infokit.py" --icons > "$W/.aws-icon-bundle"' \
            '"${CLAUDE_SKILL_DIR}/scripts/icon_png.py"' \
            'python3 "${CLAUDE_SKILL_DIR}/scripts/check_editable.py"' \
            'uv run --no-project --with playwright==1.64.1 --with pillow python buildkit.py build' \
            'uv run --no-project --with playwright==1.64.1 --with pillow --with python-pptx python pptkit.py build --name' \
            '../aws-diagram/scripts/find_icon.py' 'my-plugins:setup'; do
    assert_contains "aws-infographic SKILL.md: $ig_c" "$IG_SKILL" "$ig_c"
done
# Paths and tool names that exist only in the claude.ai container must not be the instructions
for ig_c in "/root/" "device_stage_files" "이 문서 끝에 있다"; do
    assert_not_contains "aws-infographic SKILL.md: no '$ig_c'" "$IG_SKILL" "$ig_c"
done
assert_eq "aws-infographic SKILL.md: the code lives in scripts/, not in the document" "0" \
    "$(printf '%s\n' "$IG_SKILL" | grep -c '^class Doc' || true)"

# --- The PPT step: editable deck through aws-ppt-skills ---
IG_STEP9=$(printf '%s\n' "$IG_SKILL" | sed -n '/^## 9\. PPT 덱/,/^## 10\./p')
for ig_c in "my-plugins:aws-ppt-skills" "references/ppt-deck.md" "SVG, PNG를 슬라이드에 넣지 않는다" \
            "텍스트 상자, 도형, 표, 차트" "addIcon()" "icon_png.py" "\`check_editable.py\`가 ERROR 0인지 확인한다" "T\` dict"; do
    assert_contains "aws-infographic step 9: $ig_c" "$IG_STEP9" "$ig_c"
done
assert_contains "aws-infographic step 1 asks the deck questions in the same round" \
    "$(printf '%s\n' "$IG_SKILL" | sed -n '/^## 1\. 범위 확인/,/^## 2\./p')" "PPT 덱"
for ig_c in "addNode()" "addService()" "addGroup()" "addArrow()" "function addGrid(" "function addSteps(" "function addIconRow(" "function addLanes(" \
            "addIcon(" "addNativeChart(" "addDefBox(" "icon_png.py" "check_editable.py" "check_deck.py" \
            "apply_template.py" "newSlide(\"COVER\")" "newSlide(\"CLOSING\")" "s.addNotes("; do
    assert_contains "ppt-deck.md: $ig_c" "$IG_DECK" "$ig_c"
done
assert_contains "ppt-deck.md: flows and architectures are drawn with the aws-ppt-skills diagram helpers" "$IG_DECK" \
    "aws-ppt-skills의 \`references/diagrams.md\`에 있는 도형 helper(\`addNode()\`, \`addService()\`, \`addGroup()\`, \`addArrow()\`)로 그린다"
assert_contains "ppt-deck.md: no SVG of the diagram skills" "$IG_DECK" "\`my-plugins:aws-diagram\`, \`my-plugins:aws-diagram-design\`의 SVG로 넣지 않는다"
assert_contains "ppt-deck.md: addPhoto() is not used in this deck" "$IG_DECK" "\`addPhoto()\`는 이 덱에서 쓰지 않는다"
assert_not_contains "ppt-deck.md: the helper taken out of aws-ppt-skills is not named" "$IG_DECK" "addDiagram"
assert_not_contains "ppt-deck.md: QA item 17 is no longer set aside" "$IG_DECK" "17번"
assert_contains "ppt-deck.md: a lint warning is not written around" "$IG_DECK" "문장을 바꿔 검사를 피하지 않는다"
assert_contains "ppt-deck.md: section numbers stay in the slide titles" "$IG_DECK" "제목은 번호를 붙인 섹션 제목"
assert_contains "ppt-deck.md: the content comes from T and the verification log" "$IG_DECK" "\`T\` dict와 검증 로그(\`\$W/sources.md\`)"
assert_contains "aws-infographic step 2 keeps the verification log in the work folder" \
    "$(printf '%s\n' "$IG_SKILL" | sed -n '/^## 2\. 조사와 사실 검증/,/^## 3\./p')" "검증 로그를 \`\$W/sources.md\`에 유지한다"
# The helper and example blocks never call the picture path of a normal deck
IG_JS=$("${IG_PYI[@]}" - "$IG_DIR/references/ppt-deck.md" <<'PY' 2>/dev/null || true
import re, sys
md = open(sys.argv[1], encoding="utf-8").read()
print("\n".join(re.findall(r"```javascript\n(.*?)```", md, flags=re.S)))
PY
)
assert_not_contains "ppt-deck.md code: no addDiagram( call" "$IG_JS" "addDiagram("
assert_not_contains "ppt-deck.md code: no svg: picture name" "$IG_JS" '"svg:'
assert_not_contains "ppt-deck.md code: no .svg file" "$IG_JS" ".svg"

# --- buildkit.py and icon_png.py import Playwright only when they render ---
assert_eq "buildkit.py: no module-level playwright import" "" \
    "$(grep -nE '^(from|import) playwright' "$IG_DIR/scripts/buildkit.py" 2>/dev/null | tr '\n' ' ')"
assert_eq "pptkit.py: no module-level playwright, python-pptx or lxml import (the path reader and the recorder run without them)" "" \
    "$(grep -nE '^(from|import) (playwright|pptx|lxml|PIL)' "$IG_DIR/scripts/pptkit.py" 2>/dev/null | tr '\n' ' ')"
assert_eq "icon_png.py: no module-level playwright import" "" \
    "$(grep -nE '^(from|import) playwright' "$IG_DIR/scripts/icon_png.py" 2>/dev/null | tr '\n' ' ')"
assert_eq "infokit.py: no module-level Pillow import (--icons and --fonts run on plain python3)" "" \
    "$(grep -nE '^(from|import) PIL' "$IG_DIR/scripts/infokit.py" 2>/dev/null | tr '\n' ' ')"

# --- infokit.py: icon bundle lookup (env, pointer next to the copy, sibling skill) ---
IG_OUT=$(env -u AWS_ICON_BUNDLE HOME="$IG_W/home" "${IG_PYI[@]}" "$IG_DIR/scripts/infokit.py" --icons 2>&1); IG_RC=$?
assert_eq "infokit --icons: finds the sibling aws-diagram bundle" "$IG_REPO/skills/aws-diagram/assets/icons.json" "$IG_OUT"
assert_eq "infokit --icons: exit 0" "0" "$IG_RC"
cp "$IG_DIR/scripts/infokit.py" "$IG_DIR/scripts/buildkit.py" "$IG_W/work/" 2>/dev/null
cp "$IG_DIR/assets/page_template.py" "$IG_W/work/page_template.py" 2>/dev/null
IG_OUT=$(env -u AWS_ICON_BUNDLE HOME="$IG_W/home" "${IG_PYI[@]}" "$IG_W/work/infokit.py" --icons 2>&1); IG_RC=$?
assert_eq "infokit --icons: a copy with no pointer, env or installed plugin exits 1" "1" "$IG_RC"
assert_contains "infokit --icons: says how to point at the bundle" "$IG_OUT" "AWS_ICON_BUNDLE"
printf '%s\n' "$IG_REPO/skills/aws-diagram/assets/icons.json" > "$IG_W/work/.aws-icon-bundle"
IG_OUT=$(env -u AWS_ICON_BUNDLE HOME="$IG_W/home" "${IG_PYI[@]}" "$IG_W/work/infokit.py" --icons 2>&1)
assert_eq "infokit --icons: the copy follows .aws-icon-bundle" "$IG_REPO/skills/aws-diagram/assets/icons.json" "$IG_OUT"
printf '{"sets": {}}\n' > "$IG_W/empty-icons.json"
IG_OUT=$(env AWS_ICON_BUNDLE="$IG_W/empty-icons.json" HOME="$IG_W/home" "${IG_PYI[@]}" "$IG_W/work/infokit.py" --icons 2>&1)
assert_eq "infokit --icons: AWS_ICON_BUNDLE wins over the pointer" "$IG_W/empty-icons.json" "$IG_OUT"

# --- infokit.icon_source: the dark tint lightens glyph-only icons and leaves an icon with its own tile alone ---
IG_OUT=$(env -u AWS_ICON_BUNDLE HOME="$IG_W/home" "${IG_PYI[@]}" - "$IG_REPO/$IG_DIR/scripts" <<'PY' 2>&1
import sys
sys.path.insert(0, sys.argv[1])
import infokit
for ref in ("resource/Users", "group/AWS-Cloud_32_Dark", "group/AWS-Cloud_32", "group/AWS-Cloud-logo_32_Dark", "service/Amazon-Bedrock"):
    light, dark = infokit.icon_source(ref, "light")[1], infokit.icon_source(ref, "dark")[1]
    print(ref, "same" if light == dark else "lightened", "ink=%s" % bool(infokit._ICON_INK.search(dark.decode())))
PY
)
assert_contains "infokit.icon_source: a glyph-only icon is lightened for a dark slide" "$IG_OUT" "resource/Users lightened ink=False"
assert_contains "infokit.icon_source: the AWS Cloud badge for dark slides keeps its dark glyph" "$IG_OUT" "group/AWS-Cloud_32_Dark same ink=True"
assert_contains "infokit.icon_source: the AWS Cloud badge for light slides keeps its dark tile" "$IG_OUT" "group/AWS-Cloud_32 same ink=True"
assert_contains "infokit.icon_source: the AWS logo badge keeps its colors" "$IG_OUT" "group/AWS-Cloud-logo_32_Dark same ink=True"
assert_contains "infokit.icon_source: a service icon is the same in both themes" "$IG_OUT" "service/Amazon-Bedrock same ink=False"

# --- infokit: pictograms and concept icons (the white icon of the same name on a dark theme, the line width) ---
IG_OUT=$(env -u AWS_ICON_BUNDLE HOME="$IG_W/home" "${IG_PYI[@]}" - "$IG_REPO/$IG_DIR/scripts" <<'PY' 2>&1
import base64, re, sys
sys.path.insert(0, sys.argv[1])
import infokit, pptkit
B = infokit.BUNDLE
def widths(data):
    return [float(x) for x in re.findall(r'stroke-width\s*[:=]\s*"?\s*(\d*\.?\d+)', data)]
def times(a, b, k):
    return bool(a) and len(a) == len(b) and all(abs(y - k * x) < 1e-9 for x, y in zip(a, b))
for ref in ("pictogram/user-desktop", "concept/storage-s3-bucket"):
    s, n = ref.split("/")
    light, dark = (infokit.icon_source(ref, th)[1].decode() for th in ("light", "dark"))
    print(ref, "light=" + ("own" if light == B[s][n]["data"] else "other"),
          "dark=" + ("twin" if dark == B[s + "-dark"][n]["data"] else "other"),
          "bold2=" + ("doubled" if times(widths(dark), widths(infokit.icon_source(ref, "dark", 2)[1].decode()), 2) else "other"))
print("named-dark-set", "kept" if infokit.icon_source("pictogram-dark/user-desktop", "light")[1].decode()
      == B["pictogram-dark"]["user-desktop"]["data"] else "other")
print("service-bold", "same" if infokit.icon_source("service/Amazon-Bedrock", "light", 3)
      == infokit.icon_source("service/Amazon-Bedrock", "light") else "changed")
for bad in (0.5, 4.5):
    try:
        infokit.icon_source("pictogram/user-desktop", "light", bad)
        print("bold", bad, "accepted")
    except ValueError:
        print("bold", bad, "refused")
print("line_bold", " ".join("%s@%d=%g" % (r, s, infokit.line_bold(r, s)) for r, s in (
    ("pictogram/bar-graph", 40), ("pictogram/bar-graph", 64), ("pictogram/bar-graph", 200), ("pictogram/bar-graph", 10),
    ("pictogram-dark/bar-graph", 40), ("concept/storage-s3-bucket", 40), ("service/Amazon-Bedrock", 40),
    ("pictogram/no-such-icon", 40))))
def drawn(doc):
    return base64.b64decode(re.search(r'href="data:image/svg\+xml;base64,([^"]+)"', doc.out[-1]).group(1)).decode()
d = infokit.Doc(200, 200, "dark")
d.icon("pictogram/bar-graph", 0, 0, 40)
twin = B["pictogram-dark"]["bar-graph"]["data"]
print("Doc.icon", "auto=" + ("3.75" if times(widths(twin), widths(drawn(d)), 3.75) else "other"), end=" ")
d.icon("pictogram/bar-graph", 0, 0, 40, bold=1)
print("bold1=" + ("as-is" if drawn(d) == twin else "other"))
r = pptkit.RecDoc(200, 200, "dark")
r.icon("pictogram/bar-graph", 0, 0, 40)
r.icon("pictogram/bar-graph", 0, 0, 40, bold=2)
r.icon("service/Amazon-Bedrock", 0, 0, 40)
plain = infokit.Doc(200, 200, "dark")
plain.icon("pictogram/bar-graph", 0, 0, 40)
plain.icon("pictogram/bar-graph", 0, 0, 40, bold=2)
plain.icon("service/Amazon-Bedrock", 0, 0, 40)
print("RecDoc.icon", " ".join("%g" % o["bold"] for name, o in r.ops if name == "icon"),
      "svg=" + ("same" if r.out == plain.out and len(set(r.out)) == 3 else "differs"))
PY
)
for ig_r in pictogram/user-desktop concept/storage-s3-bucket; do
    assert_contains "infokit.icon_source: $ig_r is its own drawing on a light theme, the white icon of the same name on a dark theme, bold 2 doubles its line" \
        "$IG_OUT" "$ig_r light=own dark=twin bold2=doubled"
done
assert_contains "infokit.icon_source: a reference to a -dark set is taken as written" "$IG_OUT" "named-dark-set kept"
assert_contains "infokit.icon_source: bold leaves an official icon as it is" "$IG_OUT" "service-bold same"
assert_contains "infokit.icon_source: bold below 1 is refused" "$IG_OUT" "bold 0.5 refused"
assert_contains "infokit.icon_source: bold above 4 is refused" "$IG_OUT" "bold 4.5 refused"
assert_contains "infokit.line_bold: about 1.5 px at the drawn size, between 1 and 4, 1 for an official or unknown icon" "$IG_OUT" \
    "line_bold pictogram/bar-graph@40=3.75 pictogram/bar-graph@64=2.34 pictogram/bar-graph@200=1 pictogram/bar-graph@10=4 pictogram-dark/bar-graph@40=3.75 concept/storage-s3-bucket@40=2.25 service/Amazon-Bedrock@40=1 pictogram/no-such-icon@40=1"
assert_contains "infokit.Doc.icon: the line width follows the size, bold=1 draws the icon as it is" "$IG_OUT" "Doc.icon auto=3.75 bold1=as-is"
assert_contains "pptkit.RecDoc.icon: the factor of the SVG is recorded, and the SVG is the one Doc draws" "$IG_OUT" "RecDoc.icon 3.75 2 1 svg=same"

# --- icon_png.py --bold and --theme on pictograms: what the browser is given (a stand-in for Playwright keeps the SVG) ---
mkdir -p "$IG_W/stub-browser/playwright" "$IG_W/bold-icons"
: > "$IG_W/stub-browser/playwright/__init__.py"
cat > "$IG_W/stub-browser/playwright/sync_api.py" <<'PY'
import base64, re


class _Page:
    def set_content(self, html, wait_until=None):
        self.svg = base64.b64decode(re.search(r"base64,([^']+)'", html).group(1))

    def wait_for_timeout(self, ms):
        pass

    def set_viewport_size(self, size):
        pass

    def screenshot(self, path=None, **kw):   # the SVG the browser was given, in place of its picture
        if path is None:
            return self.svg
        open(path, "wb").write(self.svg)


class _Browser:
    def new_page(self, **kw):
        return _Page()

    def close(self):
        pass


class _Chromium:
    def launch(self):
        return _Browser()


class _Playwright:
    chromium = _Chromium()


class sync_playwright:
    def __enter__(self):
        return _Playwright()

    def __exit__(self, *exc):
        return False
PY
IG_OUT=$(PYTHONPATH="$IG_W/stub-browser" env -u AWS_ICON_BUNDLE "${IG_PY[@]}" "$IG_DIR/scripts/icon_png.py" "$IG_W/bold-icons" \
    --theme dark --bold 2 pictogram/user-desktop concept/storage-s3-bucket service/Amazon-Bedrock 2>&1); IG_RC=$?
assert_eq "icon_png --theme dark --bold 2: exit 0" "0" "$IG_RC"
assert_contains "icon_png --theme dark: the file keeps the name of the reference" "$IG_OUT" "pictogram/user-desktop	$IG_W/bold-icons/pictogram-user-desktop.png"
IG_OUT=$(env -u AWS_ICON_BUNDLE HOME="$IG_W/home" "${IG_PYI[@]}" - "$IG_REPO/$IG_DIR/scripts" "$IG_W/bold-icons" <<'PY' 2>&1
import re, sys
from pathlib import Path
sys.path.insert(0, sys.argv[1])
import infokit
out = Path(sys.argv[2])
WIDTH = r'stroke-width\s*[:=]\s*"?\s*(\d*\.?\d+)'
for ref in ("pictogram/user-desktop", "concept/storage-s3-bucket"):
    s, n = ref.split("/")
    twin, got = infokit.BUNDLE[s + "-dark"][n]["data"], (out / (ref.replace("/", "-") + ".png")).read_text(encoding="utf-8")
    a, b = ([float(x) for x in re.findall(WIDTH, data)] for data in (twin, got))
    print(ref, "white-twin" if re.sub(WIDTH, "", twin) == re.sub(WIDTH, "", got) else "other",
          "doubled" if a and len(a) == len(b) and all(abs(y - 2 * x) < 1e-9 for x, y in zip(a, b)) else "other")
print("service", "as-is" if (out / "service-Amazon-Bedrock.png").read_bytes()
      == infokit.icon_source("service/Amazon-Bedrock", "dark")[1] else "changed")
PY
)
assert_contains "icon_png --theme dark --bold 2: a pictogram is the white icon with a doubled line" "$IG_OUT" "pictogram/user-desktop white-twin doubled"
assert_contains "icon_png --theme dark --bold 2: a concept icon is the white icon with a doubled line" "$IG_OUT" "concept/storage-s3-bucket white-twin doubled"
assert_contains "icon_png --bold: an official icon is exported as without it" "$IG_OUT" "service as-is"
for ig_b in 0.5 5; do
    IG_OUT=$(PYTHONPATH="$IG_W/stub-browser" "${IG_PY[@]}" "$IG_DIR/scripts/icon_png.py" "$IG_W/bold-refused" --bold "$ig_b" pictogram/user-desktop 2>&1); IG_RC=$?
    assert_eq "icon_png --bold $ig_b: exits 2" "2" "$IG_RC"
    assert_contains "icon_png --bold $ig_b: names the range" "$IG_OUT" "--bold takes a value from 1 to 4"
done
assert_eq "icon_png --bold out of range: nothing written" "" "$(ls "$IG_W/bold-refused" 2>/dev/null | tr '\n' ' ')"

# --- pptkit.icon_pngs: one picture per icon and line factor, so one icon at two sizes keeps both lines ---
IG_OUT=$(PYTHONPATH="$IG_W/stub-browser" env -u AWS_ICON_BUNDLE "${IG_PY[@]}" - "$IG_REPO/$IG_DIR/scripts" <<'PY' 2>&1
import re, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1])
import infokit, pptkit
got = pptkit.icon_pngs({("pictogram/bar-graph", 1.0): 200, ("pictogram/bar-graph", 3.75): 40, ("service/Amazon-Bedrock", 1.0): 40}, "dark")
w = lambda raw: [float(x) for x in re.findall(r'stroke-width\s*[:=]\s*"?\s*(\d*\.?\d+)', raw.decode())]
a, b = w(got[("pictogram/bar-graph", 1.0)]), w(got[("pictogram/bar-graph", 3.75)])
print("keys=%d" % len(got), "thin=" + ("twin" if got[("pictogram/bar-graph", 1.0)].decode() == infokit.BUNDLE["pictogram-dark"]["bar-graph"]["data"] else "other"),
      "bold=" + ("3.75" if a and all(abs(y - 3.75 * x) < 1e-9 for x, y in zip(a, b)) else "other"))
PY
)
assert_contains "pptkit.icon_pngs: an icon drawn with two line factors gives two pictures, each with its line" "$IG_OUT" "keys=3 thin=twin bold=3.75"

# --- infokit.py: font lookup by file name (INFOKIT_FONTS first, any folder layout) ---
mkdir -p "$IG_W/fonts/nanumsquare-otf" "$IG_W/fonts/d2coding"
: > "$IG_W/fonts/nanumsquare-otf/NanumSquareB.otf"; : > "$IG_W/fonts/nanumsquare-otf/NanumSquareEB.otf"
: > "$IG_W/fonts/d2coding/D2Coding.ttf"; : > "$IG_W/fonts/d2coding/D2CodingBold.ttf"
IG_OUT=$(env INFOKIT_FONTS="$IG_W/fonts" "${IG_PYI[@]}" "$IG_DIR/scripts/infokit.py" --fonts 2>&1)
assert_contains "infokit --fonts: Bold from INFOKIT_FONTS" "$IG_OUT" "700 $IG_W/fonts/nanumsquare-otf/NanumSquareB.otf"
assert_contains "infokit --fonts: ExtraBold from INFOKIT_FONTS" "$IG_OUT" "800 $IG_W/fonts/nanumsquare-otf/NanumSquareEB.otf"
assert_contains "infokit --fonts: D2Coding regular" "$IG_OUT" "code $IG_W/fonts/d2coding/D2Coding.ttf"
assert_contains "infokit --fonts: D2Coding bold is its own file, not face 1 of a .ttf" "$IG_OUT" "code-bold $IG_W/fonts/d2coding/D2CodingBold.ttf"

# --- The page template renders in both themes and sizes and passes the text lint ---
if "${IG_PY[@]}" -c "import PIL" >/dev/null 2>&1; then
    IG_OUT=$( (cd "$IG_W/work" && env -u AWS_ICON_BUNDLE "${IG_PY[@]}" - <<'PY' 2>&1
import buildkit, page_template
for fn, box in (("landscape", "0 0 1920 1080"), ("portrait", "0 0 1536 1920")):
    for theme in ("dark", "light"):
        svg = getattr(page_template, fn)(theme)
        issues = buildkit.lint(svg)
        print(fn, theme, "viewBox=%s" % (('viewBox="%s"' % box) in svg), "icon=%s" % ("<image href=\"data:image/" in svg),
              "boxes=%d" % svg.count("data-box="), "lint=%d" % len(issues), issues[:3])
print("bad", [a for a, _ in buildkit.lint('<svg><text>A · B</text><text>지연이 줄어듭니다</text><text>서비스 지연은 어디서 생기나</text><text>요청 경로별 지연 구조</text></svg>')])
# A box carries no side accent bar (user rule of 2026-12-08): a thin filled bar at the left or right side inside a box
CARD = '<rect x="100.0" y="100.0" width="400.0" height="120.0" rx="14.0" fill="#FFFFFF" stroke="#D5D9E2" stroke-width="1.2"/>'
def kinds(*rects):
    return [a for a, _ in buildkit.lint("<svg>" + CARD + "".join(rects) + "</svg>")]
print("bar-left", kinds('<rect x="100.0" y="100.0" width="6.0" height="120.0" fill="#FF9900"/>'))
print("bar-inset", kinds('<rect x="112.0" y="112.0" width="4.0" height="96.0" rx="2.0" fill="#41B3FF"/>'))
print("bar-right", kinds('<rect x="494.0" y="100.0" width="6.0" height="120.0" fill="#FF5C85"/>'))
print("bar-none", kinds(
    '<rect x="300.0" y="110.0" width="8.0" height="100.0" fill="#41B3FF"/>',           # a chart column away from the sides
    '<rect x="95.0" y="110.0" width="10.0" height="100.0" rx="5.0" fill="#7B8198"/>',  # an element that straddles the edge
    '<rect x="104.0" y="150.0" width="4.0" height="16.0" fill="#FF9900"/>',            # a short tick
    '<rect x="104.0" y="104.0" width="6.0" height="112.0" fill="none" stroke="#FF9900" stroke-width="1"/>'))  # an outline
print("bar-data", [a for a, _ in buildkit.lint(
    '<svg><rect x="72.0" y="456.0" width="1050.0" height="60.0" rx="6.0" fill="#F3F3F7"/>'
    '<rect x="72.0" y="456.0" width="1040.0" height="60.0" fill="#5FA82A"/>'
    '<rect x="1112.0" y="456.0" width="10.0" height="60.0" fill="#FF5C85"/></svg>')])   # the last piece of a stacked bar
PY
    ) )
    for ig_c in "landscape dark viewBox=True icon=True" "landscape light viewBox=True icon=True" \
                "portrait dark viewBox=True icon=True" "portrait light viewBox=True icon=True"; do
        assert_contains "page template: $ig_c" "$IG_OUT" "$ig_c"
    done
    assert_eq "page template: lint is clean in every theme and size" "4" "$(printf '%s\n' "$IG_OUT" | grep -c 'lint=0 \[\]' || true)"
    assert_not_contains "page template: every text carries its box for the overflow QA" "$IG_OUT" "boxes=0"
    assert_contains "buildkit.lint: middle dot, predicate ending and question title, noun phrase left alone" "$IG_OUT" \
        "bad ['banned-char', 'ending', 'question']"
    for ig_c in "bar-left ['side-bar']" "bar-inset ['side-bar']" "bar-right ['side-bar']"; do
        assert_contains "buildkit.lint: a thin filled bar at a side inside a box is a side accent bar ($ig_c)" "$IG_OUT" "$ig_c"
    done
    assert_contains "buildkit.lint: a chart column, an element across the edge, a tick and an outline are not side bars" "$IG_OUT" "bar-none []"
    assert_contains "buildkit.lint: the last piece of a stacked bar is not a side bar" "$IG_OUT" "bar-data []"
fi
# --- The rule is in SKILL.md: the design system, the issue list of the build step and how to fix the issue ---
for ig_c in "상자(카드, 패널, callout) 안에 옆 강조 막대를 넣지 않는다 (2026-12-08 확정)" "\`buildkit.py\`가 \`side-bar\` 이슈로 보고한다" \
            "질문형 제목, 옆 강조 막대)" "\`side-bar\` 경고는 상자 안 옆 강조 막대이므로 막대를 지우고"; do
    assert_contains "aws-infographic SKILL.md: no side accent bar in a box ($ig_c)" "$(cat "$IG_DIR/SKILL.md")" "$ig_c"
done
if "${IG_PY[@]}" -c "import PIL" >/dev/null 2>&1; then

    # --- icon_png.py: unknown name, PNG icons without a browser ---
    IG_OUT=$("${IG_PY[@]}" "$IG_DIR/scripts/icon_png.py" "$IG_W/icons" service/No-Such-Service 2>&1); IG_RC=$?
    assert_eq "icon_png: unknown icon exits 2" "2" "$IG_RC"
    assert_contains "icon_png: names the unknown icon" "$IG_OUT" "service/No-Such-Service"
    assert_eq "icon_png: nothing written for an unknown icon" "" "$(ls "$IG_W/icons" 2>/dev/null | tr '\n' ' ')"
    IG_OUT=$("${IG_PY[@]}" "$IG_DIR/scripts/icon_png.py" "$IG_W/icons" --theme dark agentcore-light/Agentcore 2>&1); IG_RC=$?
    assert_eq "icon_png: a PNG icon needs no browser (exit 0)" "0" "$IG_RC"
    assert_contains "icon_png: prints the icon and its file" "$IG_OUT" "agentcore-light/Agentcore	$IG_W/icons/agentcore-light-Agentcore.png"
    assert_eq "icon_png: the file is a PNG" "89504e47" "$(head -c 4 "$IG_W/icons/agentcore-light-Agentcore.png" 2>/dev/null | od -An -tx1 | tr -d ' \n')"
else
    skip "aws-infographic page template and icon_png" "Pillow is not importable by python3; run my-plugins:setup install"
fi
assert_eq "aws-infographic: no __pycache__ in the skill" "" "$(find "$IG_DIR" -name __pycache__ | tr '\n' ' ')"

# --- check_editable.py: one deck per rule, made with the standard library ---
cat > "$IG_W/mkdeck.py" <<'PY'
"""mkdeck.py OUT.pptx [svgrel] [svgblip] [dtd] [noslides] [name=<picture name>] [in=<picture size in inches>]"""
import sys, zipfile
out, opts = sys.argv[1], sys.argv[2:]
name = next((o[5:] for o in opts if o.startswith("name=")), "icon:service/Amazon-Bedrock")
size = int(float(next((o[3:] for o in opts if o.startswith("in=")), "0.53")) * 914400)
NS = ('xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" '
      'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"')
blip = ('<a:extLst><a:ext uri="{96DAC541-7B7A-43D3-8B79-37D633B846F1}"><asvg:svgBlip '
        'xmlns:asvg="http://schemas.microsoft.com/office/drawing/2016/SVG/main" r:embed="rId2"/></a:ext></a:extLst>'
        if "svgblip" in opts else "")
dtd = '<!DOCTYPE p:sld [<!ENTITY a "aaaaaaaaaa">]>' if "dtd" in opts else ""
slide = f"""<?xml version="1.0" encoding="UTF-8" standalone="yes"?>{dtd}
<p:sld {NS}><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>
<p:sp><p:nvSpPr><p:cNvPr id="2" name="Text 1"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr><p:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="914400" cy="457200"/></a:xfrm><a:prstGeom prst="roundRect"/></p:spPr><p:txBody><a:bodyPr/><a:p><a:r><a:t>요청 경로</a:t></a:r></a:p></p:txBody></p:sp>
<p:cxnSp><p:nvCxnSpPr><p:cNvPr id="3" name="Line 2"/><p:cNvCxnSpPr/><p:nvPr/></p:nvCxnSpPr><p:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="914400" cy="0"/></a:xfrm><a:prstGeom prst="line"/></p:spPr></p:cxnSp>
<p:graphicFrame><p:nvGraphicFramePr><p:cNvPr id="4" name="Table 3"/><p:cNvGraphicFramePr/><p:nvPr/></p:nvGraphicFramePr><p:xfrm><a:off x="0" y="0"/><a:ext cx="914400" cy="914400"/></p:xfrm><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/table"><a:tbl><a:tblGrid><a:gridCol w="914400"/></a:tblGrid><a:tr h="457200"><a:tc><a:txBody><a:bodyPr/><a:p><a:r><a:t>구간</a:t></a:r></a:p></a:txBody></a:tc></a:tr></a:tbl></a:graphicData></a:graphic></p:graphicFrame>
<p:pic><p:nvPicPr><p:cNvPr id="5" name="{name}"/><p:cNvPicPr/><p:nvPr/></p:nvPicPr><p:blipFill><a:blip r:embed="rId1">{blip}</a:blip><a:stretch><a:fillRect/></a:stretch></p:blipFill><p:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="{size}" cy="{size}"/></a:xfrm><a:prstGeom prst="rect"/></p:spPr></p:pic>
</p:spTree></p:cSld></p:sld>"""
IMG = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/image"
rels = [f'<Relationship Id="rId1" Type="{IMG}" Target="../media/image1.png"/>']
if "svgrel" in opts or "svgblip" in opts:
    rels.append(f'<Relationship Id="rId2" Type="{IMG}" Target="../media/image2.svg"/>')
with zipfile.ZipFile(out, "w") as z:
    z.writestr("[Content_Types].xml", '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"/>')
    if "noslides" not in opts:
        z.writestr("ppt/slides/slide1.xml", slide)
        z.writestr("ppt/slides/_rels/slide1.xml.rels",
                   '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
                   + "".join(rels) + "</Relationships>")
PY
# ig_deck NAME EXPECT RC [mkdeck options...] [-- check_editable options...]
ig_deck() {
    local name=$1 expect=$2 rc=$3 out got; shift 3
    local mk=() chk=()
    while [ $# -gt 0 ] && [ "$1" != "--" ]; do mk+=("$1"); shift; done
    [ $# -gt 0 ] && shift
    chk=("$@")
    "${IG_PYI[@]}" "$IG_W/mkdeck.py" "$IG_W/decks/$name.pptx" "${mk[@]}" 2>&1
    out=$("${IG_PYI[@]}" "$IG_DIR/scripts/check_editable.py" "$IG_W/decks/$name.pptx" "${chk[@]}" 2>&1); got=$?
    assert_contains "check_editable: $name" "$out" "$expect"
    assert_eq "check_editable: $name (exit $rc)" "$rc" "$got"
}
ig_deck clean "결과: ERROR 0" 0
ig_deck counts "slide 1: 텍스트와 도형 1, 선 1, 표 1, 차트 0, 아이콘 1" 0
ig_deck svgrel "ERROR slide 1: SVG 파일이 연결되어 있음 (../media/image2.svg)" 1 svgrel
ig_deck svgblip "ERROR slide 1: 그림 'icon:service/Amazon-Bedrock'에 SVG가 들어 있음" 1 svgblip
ig_deck picture "ERROR slide 1: 아이콘이 아닌 그림 'Picture 4' (9.20 x 9.20 in)" 1 "name=Picture 4" in=9.2
ig_deck smallpicture "ERROR slide 1: 아이콘이 아닌 그림 'Diagram flow'" 1 "name=Diagram flow"
ig_deck bigicon "ERROR slide 1: 아이콘 'icon:service/Amazon-Bedrock'이 한도보다 큼 (3.00 x 3.00 in, 한도 1.20 in)" 1 in=3
ig_deck bigicon-allowed "결과: ERROR 0" 0 in=3 -- --icon-max 4
ig_deck noslides "슬라이드가 없습니다" 2 noslides
ig_deck dtd "슬라이드 XML을 읽지 못했습니다: ppt/slides/slide1.xml (DTD가 있는 XML)" 2 dtd
IG_OUT=$("${IG_PYI[@]}" "$IG_DIR/scripts/check_editable.py" "$IG_W/decks/none.pptx" 2>&1); IG_RC=$?
assert_eq "check_editable: a missing file exits 2" "2" "$IG_RC"

# --- aws-ppt-skills side: addIcon() and the icon exemption in check_deck.py ---
IG_PPT_SKILL=$(cat "$IG_PPT/SKILL.md" 2>/dev/null)
assert_contains "aws-ppt-skills: addIcon() helper" "$IG_PPT_SKILL" "function addIcon(s, i)"
assert_contains "aws-ppt-skills: addIcon() names the picture icon:<ref>" "$IG_PPT_SKILL" 'objectName: "icon:" + i.ref'
assert_contains "aws-ppt-skills: every deck draws its diagrams" "$IG_PPT_SKILL" "**A diagram is drawn, never pasted.**"
assert_not_contains "aws-ppt-skills: no addDiagram() left" "$IG_PPT_SKILL" "addDiagram"
assert_contains "aws-ppt-skills: an infographic deck also runs check_editable.py" "$IG_PPT_SKILL" \
    'it also runs `python3 "$SKILL_DIR/../aws-infographic/scripts/check_editable.py" <DeckName>.pptx` (0 errors, no `photo:` picture either)'
assert_contains "aws-ppt-skills: icon PNG source" "$IG_PPT_SKILL" "../aws-infographic/scripts/icon_png.py"
assert_eq "check_deck.py and check_editable.py use one icon size limit" "ICON_MAX_IN = 1.2|ICON_MAX_IN = 1.2|" \
    "$(grep -ho '^ICON_MAX_IN = [0-9.]*' "$IG_PPT/scripts/check_deck.py" "$IG_DIR/scripts/check_editable.py" 2>/dev/null | tr '\n' '|')"
if "${IG_PY[@]}" -c "import pptx, PIL, lxml" >/dev/null 2>&1; then
    (cd "$IG_W" && "${IG_PY[@]}" - <<'PY' 2>&1
from lxml import etree
from PIL import Image
from pptx import Presentation
from pptx.util import Inches
Image.new("RGB", (8, 8), (255, 153, 0)).save("dot.png")
A = "http://schemas.openxmlformats.org/drawingml/2006/main"
ASVG = "http://schemas.microsoft.com/office/drawing/2016/SVG/main"
for fname, pic_name, size, svg in (("pd-icon.pptx", "icon:service/Amazon-Bedrock", 0.53, False),
                                   ("pd-plain.pptx", "Picture 1", 0.53, False),
                                   ("pd-bigicon.pptx", "icon:service/Amazon-Bedrock", 3.0, False),
                                   ("pd-photo.pptx", "photo:console.png", 3.0, False),
                                   ("pd-svg.pptx", "Diagram arch", 3.0, True),
                                   ("pd-svgicon.pptx", "icon:service/Amazon-Bedrock", 0.53, True)):
    prs = Presentation()
    prs.slide_width, prs.slide_height = Inches(13.333), Inches(7.5)
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    pic = slide.shapes.add_picture("dot.png", Inches(1), Inches(1), Inches(size), Inches(size))
    pic._element.nvPicPr.cNvPr.set("name", pic_name)
    if svg:   # what apply_template.py leaves in a deck built before diagrams became shapes
        blip = pic._element.blipFill.find("{%s}blip" % A)
        ext = etree.SubElement(etree.SubElement(blip, "{%s}extLst" % A), "{%s}ext" % A, uri="{96DAC541-7B7A-43D3-8B79-37D633B846F1}")
        etree.SubElement(ext, "{%s}svgBlip" % ASVG, nsmap={"asvg": ASVG})
    prs.save(fname)
PY
    )
    # one deck per picture rule: <deck> <exit code> <text the output holds>
    while IFS='|' read -r ig_deck_name ig_want_rc ig_want; do
        IG_OUT=$("${IG_PY[@]}" "$IG_PPT/scripts/check_deck.py" "$IG_W/$ig_deck_name.pptx" 2>&1); IG_RC=$?
        assert_eq "check_deck: $ig_deck_name exits $ig_want_rc" "$ig_want_rc" "$IG_RC"
        assert_contains "check_deck: $ig_deck_name says '${ig_want:0:60}'" "$IG_OUT" "$ig_want"
    done <<'CASES'
pd-icon|0|1 slides, 0 error(s)
pd-plain|1|ERROR slide 1: picture 'Picture 1' (0.53 x 0.53 in) is neither an AWS icon (addIcon) nor a user-supplied photo (addPhoto) - draw a diagram from shapes, lines and addIcon() pictures (references/diagrams.md)
pd-bigicon|1|ERROR slide 1: icon picture 'icon:service/Amazon-Bedrock' is 3.00 x 3.00 in, over the 1.2 in limit
pd-photo|0|WARN  slide 1: picture 'photo:console.png' (3.00 x 3.00 in) - only a screenshot or photo the user supplied
pd-svg|1|ERROR slide 1: picture 'Diagram arch' holds an SVG
pd-svgicon|1|ERROR slide 1: picture 'icon:service/Amazon-Bedrock' holds an SVG
CASES
    IG_OUT=$("${IG_PY[@]}" "$IG_PPT/scripts/check_deck.py" "$IG_W/pd-icon.pptx" 2>&1)
    assert_not_contains "check_deck: an icon: picture of icon size is named in no line" "$IG_OUT" "picture '"
else
    skip "check_deck.py picture rules" "python-pptx, lxml or Pillow is not importable; run my-plugins:setup install"
fi

# --- The example deck: helper blocks + example content, built, templated, linted and checked ---
IG_NODE_PATH=""
if command -v node >/dev/null 2>&1; then
    for ig_r in $(printf '%s' "${NODE_PATH:-}" | tr ':' ' ') $(npm root -g 2>/dev/null); do
        [ -d "$ig_r/pptxgenjs" ] && { IG_NODE_PATH="$ig_r"; break; }
    done
fi
"${IG_PYI[@]}" - "$IG_PPT/SKILL.md" "$IG_DIR/references/ppt-deck.md" "$IG_W/deck-build.js" <<'PY' 2>&1
import re, sys
ppt, deck, out = sys.argv[1:]
def blocks(path):
    return re.findall(r"```javascript\n(.*?)```", open(path, encoding="utf-8").read(), flags=re.S)
def one(path, marker):
    hit = [b for b in blocks(path) if marker in b]
    if len(hit) != 1:
        sys.exit("%s: %d javascript blocks with %r, expected 1" % (path, len(hit), marker))
    return hit[0]
parts = [one(ppt, "function newSlide("), one(deck, "function addGrid("), one(deck, 'newSlide("COVER")')]
open(out, "w", encoding="utf-8").write("\n".join(parts))
PY
if command -v node >/dev/null 2>&1; then
    IG_ERR=$(node --check "$IG_W/deck-build.js" 2>&1) && pass "example deck script parses (helper block + deck helpers + example)" \
        || fail "example deck script parses (helper block + deck helpers + example)" "$(printf '%s' "$IG_ERR" | head -3)"
else
    skip "example deck script parses" "node is not installed"
fi
if [ -n "$IG_NODE_PATH" ] && "${IG_PY[@]}" -c "import pptx, lxml" >/dev/null 2>&1; then
    mkdir -p "$IG_W/deck/icons"
    cp "$IG_W/deck-build.js" "$IG_W/deck/build_deck.js"
    "${IG_PYI[@]}" - "$IG_W/deck/icons/service-Amazon-Bedrock.png" <<'PY'
import struct, sys, zlib
def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
raw = b"".join(b"\x00" + b"\xff\x99\x00\xff" * 8 for _ in range(8))
open(sys.argv[1], "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 8, 8, 8, 6, 0, 0, 0))
                              + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
PY
    IG_OUT=$( (cd "$IG_W/deck" && NODE_PATH="$IG_NODE_PATH" node build_deck.js 2>&1 \
        && "${IG_PY[@]}" "$IG_REPO/$IG_PPT/scripts/apply_template.py" infographic_raw.pptx --out infographic.pptx 2>&1) ); IG_RC=$?
    assert_eq "example deck: builds and takes the template (exit 0)" "0" "$IG_RC"
    [ "$IG_RC" -eq 0 ] || echo "    $IG_OUT" | head -5
    IG_OUT=$("${IG_PY[@]}" "$IG_PPT/scripts/check_deck.py" "$IG_W/deck/infographic.pptx" 2>&1); IG_RC=$?
    assert_contains "example deck: check_deck.py has no errors and no warnings" "$IG_OUT" "0 error(s), 0 warning(s)"
    IG_OUT=$("${IG_PYI[@]}" "$IG_DIR/scripts/check_editable.py" "$IG_W/deck/infographic.pptx" 2>&1); IG_RC=$?
    assert_eq "example deck: check_editable.py passes (exit 0)" "0" "$IG_RC"
    assert_contains "example deck: a native table on the first content slide" "$IG_OUT" "slide 2: 텍스트와 도형"
    assert_contains "example deck: table and no chart counted" "$(printf '%s\n' "$IG_OUT" | grep '^slide 2:')" "표 1"
    assert_contains "example deck: the AWS icon is an icon picture" "$(printf '%s\n' "$IG_OUT" | grep '^slide 3:')" "아이콘 1"
    # the template carries SVG artwork of its own (logo box, corner art), so the slides' links are read, not the file list
    assert_eq "example deck: no slide links an SVG" "" \
        "$(unzip -p "$IG_W/deck/infographic.pptx" 'ppt/slides/_rels/*.rels' 2>/dev/null | grep -io 'Target="[^"]*\.svg"' | tr '\n' ' ')"
    assert_contains "example deck: the slide links are read (self-test: the slides link their layouts)" \
        "$(unzip -p "$IG_W/deck/infographic.pptx" 'ppt/slides/_rels/*.rels' 2>/dev/null | grep -io 'Target="[^"]*slideLayout[0-9]*\.xml"' | head -1)" "slideLayout"
    # a timeline and a table without a header row, as the mapping table names them
    "${IG_PYI[@]}" - "$IG_W/deck/build_deck.js" "$IG_W/deck/build_more.js" <<'PY'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
more = '''
s = newSlide("CONTENT");
addContentHeader(s, "3. 요청 타임라인", "첫 글자까지 걸리는 구간");
addLanes(s, [
  { label: "Client", bars: [{ from: 0, to: 60, text: "전송" }] },
  { label: "Model", bars: [{ from: 330, to: 620, text: "Prefill", emph: true }, { from: 620, to: 1000, text: "Decode", dashed: true }] },
], { y: 1.50, h: 1.60, marks: [{ from: 0, to: 620, text: "TTFT" }] });
addGrid(s, null, [["결정", "민감 규칙, 업무, 첨부 순서"], ["대기열", "상담 0, 배치 10"]], { y: 3.30, h: 1.10 });   // default column widths come from the rows
s.addNotes(["요청 타임라인은 구간을 같은 눈금 위에 놓은 그림입니다.", "Prefill 구간이 첫 글자까지의 시간을 대부분 차지합니다.",
  "아래 표는 모델을 정하는 순서와 대기열의 우선순위를 보여 줍니다.", "다음 장에서 마무리하겠습니다."]);

s = newSlide("CLOSING");'''
assert src.count('s = newSlide("CLOSING");') == 1
open(sys.argv[2], "w", encoding="utf-8").write(src.replace('s = newSlide("CLOSING");', more).replace("infographic_raw.pptx", "more_raw.pptx"))
PY
    IG_OUT=$( (cd "$IG_W/deck" && NODE_PATH="$IG_NODE_PATH" node build_more.js 2>&1 \
        && "${IG_PY[@]}" "$IG_REPO/$IG_PPT/scripts/apply_template.py" more_raw.pptx --out more.pptx 2>&1) ); IG_RC=$?
    assert_eq "timeline and header-less table: builds and takes the template (exit 0)" "0" "$IG_RC"
    IG_OUT=$("${IG_PY[@]}" "$IG_PPT/scripts/check_deck.py" "$IG_W/deck/more.pptx" 2>&1)
    assert_contains "timeline and header-less table: check_deck.py has no errors and no warnings" "$IG_OUT" "0 error(s), 0 warning(s)"
    IG_OUT=$("${IG_PYI[@]}" "$IG_DIR/scripts/check_editable.py" "$IG_W/deck/more.pptx" 2>&1); IG_RC=$?
    assert_eq "timeline and header-less table: check_editable.py passes (exit 0)" "0" "$IG_RC"
    assert_contains "timeline and header-less table: lane rules and the span are lines, the rows one table" \
        "$(printf '%s\n' "$IG_OUT" | grep '^slide 4:')" "선 3, 표 1, 차트 0, 아이콘 0"
    # numbered rows that carry the icon of their subject at the right end (aws-ppt-skills "Icons", user request of 2026-12-13)
    "${IG_PYI[@]}" - "$IG_W/deck/build_deck.js" "$IG_W/deck/build_steps.js" <<'PY'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
more = '''
s = newSlide("CONTENT");
addContentHeader(s, "3. 정리", "번호 줄과 줄 끝 아이콘");
const stepIcon = { png: "icons/service-Amazon-Bedrock.png", ref: "service/Amazon-Bedrock" };
addSteps(s, [{ text: "모델 호출 경로 확인", icon: stepIcon }, "아이콘이 없는 줄", { text: "응답 지연 구간 측정", icon: stepIcon }], { y: 1.50, h: 1.95 });
s.addNotes(["정리 장은 번호가 붙은 줄 세 개로 요점을 보여 줍니다.", "첫 줄과 셋째 줄은 줄 끝에 주제의 아이콘을 둡니다.",
  "둘째 줄은 아이콘 없이 줄 전체를 글에 씁니다.", "다음 장에서 마무리하겠습니다."]);

s = newSlide("CLOSING");'''
assert src.count('s = newSlide("CLOSING");') == 1
open(sys.argv[2], "w", encoding="utf-8").write(src.replace('s = newSlide("CLOSING");', more).replace("infographic_raw.pptx", "steps_raw.pptx"))
PY
    IG_OUT=$( (cd "$IG_W/deck" && NODE_PATH="$IG_NODE_PATH" node build_steps.js 2>&1 \
        && "${IG_PY[@]}" "$IG_REPO/$IG_PPT/scripts/apply_template.py" steps_raw.pptx --out steps.pptx 2>&1) ); IG_RC=$?
    assert_eq "numbered rows with icons: builds and takes the template (exit 0)" "0" "$IG_RC"
    [ "$IG_RC" -eq 0 ] || echo "    $IG_OUT" | head -5
    IG_OUT=$("${IG_PY[@]}" "$IG_PPT/scripts/check_deck.py" "$IG_W/deck/steps.pptx" 2>&1)
    assert_contains "numbered rows with icons: check_deck.py has no errors and no warnings" "$IG_OUT" "0 error(s), 0 warning(s)"
    IG_OUT=$("${IG_PYI[@]}" "$IG_DIR/scripts/check_editable.py" "$IG_W/deck/steps.pptx" 2>&1); IG_RC=$?
    assert_eq "numbered rows with icons: check_editable.py passes (exit 0)" "0" "$IG_RC"
    IG_OUT=$("${IG_PY[@]}" - "$IG_W/deck/steps.pptx" <<'PY' 2>&1
import sys
from pptx import Presentation
U = 914400 * 4 / 3          # one design unit of the helper block
slide = list(Presentation(sys.argv[1]).slides)[3]
def box(sh):
    return (sh.left / U, sh.top / U, (sh.left + sh.width) / U, (sh.top + sh.height) / U)
card = next(sh for sh in slide.shapes if sh.shape_type == 1 and sh.width / U > 8 and sh.height / U > 1)
pics = sorted((sh for sh in slide.shapes if sh.shape_type == 13), key=lambda sh: sh.top)
rows = sorted((sh for sh in slide.shapes if sh.has_text_frame and sh.text_frame.text.strip() and sh.width / U > 3 and box(sh)[1] > 1.45),
              key=lambda sh: sh.top)
def row_of(p):              # the text box whose height holds the middle of the picture
    mid = (box(p)[1] + box(p)[3]) / 2
    return next(r for r in rows if box(r)[1] <= mid <= box(r)[3])
bare = [r for r in rows if not any(row_of(p) is r for p in pics)]
print("steps: rows %d; pictures %d; names %s; size %s; from the right edge of the card %s; text-to-icon %s; "
      "on the middle of its row %s; a row without an icon ends %s before the card edge" % (
    len(rows), len(pics), ",".join(sorted({p.name for p in pics})), ",".join(sorted({"%.2f" % (p.width / U) for p in pics})),
    ",".join(sorted({"%.2f" % (box(card)[2] - box(p)[2]) for p in pics})),
    ",".join(sorted({"%.2f" % (box(p)[0] - box(row_of(p))[2]) for p in pics})),
    all(abs((box(p)[1] + box(p)[3]) / 2 - (box(row_of(p))[1] + box(row_of(p))[3]) / 2) < 0.005 for p in pics),
    ",".join(sorted({"%.2f" % (box(card)[2] - box(r)[2]) for r in bare}))))
PY
)
    assert_eq "numbered rows with icons: a 0.48 icon at the right end of its row, the text ending 0.10 before it" \
        "steps: rows 3; pictures 2; names icon:service/Amazon-Bedrock; size 0.48; from the right edge of the card 0.22; text-to-icon 0.10; on the middle of its row True; a row without an icon ends 0.20 before the card edge" "$IG_OUT"
    # the same deck with the infographic pasted as one picture is refused
    sed 's#^pres.writeFile#s.addImage({ path: "icons/service-Amazon-Bedrock.png", x: 0.42, y: 1.50, w: 9.16, h: 3.00 });\npres.writeFile#' \
        "$IG_W/deck/build_deck.js" > "$IG_W/deck/build_pasted.js"
    IG_OUT=$( (cd "$IG_W/deck" && NODE_PATH="$IG_NODE_PATH" node build_pasted.js >/dev/null 2>&1 \
        && "${IG_PY[@]}" "$IG_REPO/$IG_PPT/scripts/apply_template.py" infographic_raw.pptx --out pasted.pptx >/dev/null 2>&1; \
        "${IG_PYI[@]}" "$IG_REPO/$IG_DIR/scripts/check_editable.py" pasted.pptx 2>&1) ); IG_RC=$?
    assert_eq "pasted figure: check_editable.py fails (exit 1)" "1" "$IG_RC"
    assert_contains "pasted figure: named as a picture that is not an icon" "$IG_OUT" "아이콘이 아닌 그림"
else
    skip "aws-infographic example deck build" "node with pptxgenjs, python-pptx or lxml not reachable; run my-plugins:setup install"
fi

# --- pptkit.py: the PowerPoint of the same layout (SKILL.md step 8) ---
IG_FX=tests/fixtures/aws-infographic
IG_STEP8=$(printf '%s\n' "$IG_SKILL" | sed -n '/^## 8\. 빌드와 QA/,/^## 9\./p')
for ig_c in "### 같은 배치의 PowerPoint" "\`buildkit.py\`에 준 장 목록 그대로 \`pptkit.py\`를 실행한다" \
            "인포그래픽 SVG, PNG를 슬라이드에 붙이지 않는다" "호출 하나를 같은 좌표의 PowerPoint 개체 하나로 만든다" \
            "\`build/<이름>_16x9_{dark,light}.pptx\`이고 장 하나가 슬라이드 한 장이다" "\`--sizes 16x9,4x5\`" \
            "\"옮기지 못한 요소\"가 0이고 \`check_editable.py\`가 ERROR 0이어야 한다" "종료 코드 3" \
            "\`d.add()\`로 직접 넣은 SVG는 옮기지 못하므로" "soffice --headless --convert-to pdf" \
            "pdftoppm -r 144 -png" "이 네 가지로는 장 모듈이나 \`.pptx\`를 고치지 않는다" \
            "for t in dark light; do python3 \"\${CLAUDE_SKILL_DIR}/scripts/check_editable.py\"" \
            "\`buildkit.py\`와 \`pptkit.py\`를 같이 다시 실행한다" "15px 글자는 7.5pt다" \
            "나눔스퀘어OTF(Bold, ExtraBold)와 D2Coding"; do
    assert_contains "aws-infographic step 8: $ig_c" "$IG_STEP8" "$ig_c"
done
assert_contains "aws-infographic: three default outputs" "$IG_SKILL" "기본 결과물은 세 가지다."
assert_contains "aws-infographic step 1: the same-layout PowerPoint is made without a question" \
    "$(printf '%s\n' "$IG_SKILL" | sed -n '/^## 1\. 범위 확인/,/^## 2\./p')" "같은 배치의 PowerPoint: 묻지 않고 그림과 함께 만든다"
assert_contains "aws-infographic step 9 says how the deck differs from the same-layout PowerPoint" "$IG_STEP9" \
    "8단계의 PowerPoint는 그림과 같은 배치이고, 이 덱은 발표 순서에 맞춰 다시 짠 것이다"
assert_contains "aws-infographic step 10 names the same-layout files" \
    "$(printf '%s\n' "$IG_SKILL" | sed -n '/^## 10\. 전달/,/^## 시각 패턴/p')" "\`\$W/build/<이름>_16x9_{dark,light}.pptx\`"
assert_contains "ppt-deck.md: the same-layout PowerPoint is not its subject" "$IG_DECK" "그림과 같은 배치의 PowerPoint는 SKILL.md 8단계의 \`pptkit.py\`가 만들고"
assert_file_exists "ADR-013 records the same-layout PowerPoint" "docs/decisions/ADR-013-infographic-same-layout-powerpoint.md"
# every drawing method of infokit.Doc is recorded by pptkit.py (arrow and marker draw through path)
IG_OUT=$("${IG_PYI[@]}" - "$IG_DIR/scripts/infokit.py" "$IG_DIR/scripts/pptkit.py" <<'PY' 2>&1
import re, sys
def methods(path, cls):
    body = re.search(r"^class %s\b.*?(?=^\S)" % cls, open(path, encoding="utf-8").read(), flags=re.S | re.M).group(0)
    return set(re.findall(r"^    def ([a-z]\w*)\(", body, flags=re.M))
doc, rec = methods(sys.argv[1], "Doc"), methods(sys.argv[2], "RecDoc")
print("unrecorded:", " ".join(sorted(doc - rec - {"c", "svg", "marker", "arrow"})) or "none")
PY
)
assert_eq "pptkit.py: RecDoc records every drawing method of infokit.Doc" "unrecorded: none" "$IG_OUT"

mkdir -p "$IG_W/pk" "$IG_W/stub-pptx/lxml" "$IG_W/stub-pw/playwright"
cp "$IG_DIR/scripts/infokit.py" "$IG_DIR/scripts/buildkit.py" "$IG_DIR/scripts/pptkit.py" "$IG_DIR/assets/page_template.py" \
   "$IG_FX/pptkit_page.py" "$IG_FX/pptkit_raw.py" "$IG_W/pk/" 2>/dev/null
sed 's#service/Amazon-Bedrock#agentcore-light/Agentcore#' "$IG_DIR/assets/page_template.py" > "$IG_W/pk/tpl.py"   # a PNG icon: no browser
printf '%s\n' "$IG_REPO/skills/aws-diagram/assets/icons.json" > "$IG_W/pk/.aws-icon-bundle"
printf 'raise ImportError("stub")\n' | tee "$IG_W/stub-pptx/lxml/__init__.py" > "$IG_W/stub-pw/playwright/__init__.py"

# path data: the standard library is enough
IG_OUT=$("${IG_PYI[@]}" "$IG_FX/pptkit_probe.py" paths "$IG_W/pk" 2>&1)
for ig_c in "closed: n=1 closed=True pts=(0,0),(10,0),(10,10)" "two: n=2 closed=False,False" \
            "relative: (10,10),(30,10),(30,15),(25,20)" "implicit: (0,0),(10,0),(10,10)" \
            "quadratic: first=(0,0) last=(10,10) more=True inside=True" "smooth: last=(60,0) below=True" \
            "arc-sweep: last=(20,0) top=True bottom=False" "arc-other: last=(20,0) top=False bottom=True" \
            "arc-quarter: mid=True inside=True" "arc-large: far=True last=(10,10)" \
            "bad: ValueError" "poly_d: n=1 first=(0,0) last=(100,50) corner=True"; do
    assert_contains "pptkit.parse_path: $ig_c" "$IG_OUT" "$ig_c"
done
# without python-pptx the build stops before it draws, and says which command brings the package
IG_OUT=$( (cd "$IG_W/pk" && PYTHONPATH="$IG_W/stub-pptx" "${IG_PY[@]}" pptkit.py build pptkit_page 2>&1) ); IG_RC=$?
assert_eq "pptkit: no python-pptx exits 2" "2" "$IG_RC"
assert_contains "pptkit: no python-pptx names the command" "$IG_OUT" "--with python-pptx python pptkit.py"
assert_eq "pptkit: no python-pptx writes nothing" "" "$(ls "$IG_W/pk/build" 2>/dev/null | tr '\n' ' ')"

if "${IG_PY[@]}" -c "import PIL" >/dev/null 2>&1; then
    IG_OUT=$("${IG_PY[@]}" "$IG_FX/pptkit_probe.py" record "$IG_W/pk" 2>&1)
    for ig_c in "template: same-svg=True raw=0" "template: rect=9/9 circle=5/5 path=3/3 text=23/23 icon=1/1" \
                "fixture: rect=5 circle=2 line=1 path=8 text=8 icon=1 raw=0" \
                "fixture paths: heads=11000000 contours=1,1,1,1,1,1,1,2 dashes=1" \
                "fixture opacity: fo=0.40 so=0.25 color=#F5F7F9" \
                "|2:sup:400:#232F3E|" "|2:sub:400:#232F3E|" "|굵게:None:700:#232F3E|" "|주황:None:400:#E8710A" \
                "fixture code: nodeSelector: spot code=True" "fixture runs: 경로| |한 줄 요지 gap=True" \
                "raw: n=2 <polygon poi / <path d=\"M10"; do
        assert_contains "pptkit recording: $ig_c" "$IG_OUT" "$ig_c"
    done
else
    skip "pptkit recording" "Pillow is not importable by python3; run my-plugins:setup install"
fi

if "${IG_PY[@]}" -c "import pptx, PIL, lxml" >/dev/null 2>&1; then
    IG_OUT=$( (cd "$IG_W/pk" && env -u AWS_ICON_BUNDLE "${IG_PY[@]}" pptkit.py build --name fx pptkit_page 2>&1) ); IG_RC=$?
    assert_eq "pptkit: the fixture page builds (exit 0)" "0" "$IG_RC"
    for ig_th in dark light; do
        assert_contains "pptkit: $ig_th file reported with its counts" "$IG_OUT" \
            "== fx_16x9_$ig_th.pptx: 슬라이드 1장, 도형 7, 선 8, 글 8, 아이콘 1, 옮기지 못한 요소 0"
        IG_CHK=$("${IG_PYI[@]}" "$IG_DIR/scripts/check_editable.py" "$IG_W/pk/build/fx_16x9_$ig_th.pptx" 2>&1); IG_RC=$?
        assert_eq "pptkit: $ig_th file passes check_editable.py (exit 0)" "0" "$IG_RC"
        assert_contains "pptkit: $ig_th file holds shapes, lines and one icon picture" "$IG_CHK" "선 3, 표 0, 차트 0, 아이콘 1"
    done
    IG_OUT=$("${IG_PYI[@]}" "$IG_FX/pptkit_probe.py" pptx "$IG_W/pk/build/fx_16x9_dark.pptx" 2>&1)
    for ig_c in "slides=1 size=12192000x6858000 svg=0" "props: title=fx modified=[] creator=[]" "bg=161D26" \
                "pics=1 names=icon:agentcore-light/Agentcore" \
                "style=0 custDash=3 triangle=2 alpha=7 custGeom=6 cxnSp=3 round=9" "caps=9 adj=3500,15000,50000" "textboxes=8 nowrap=8" \
                "faces=D2Coding,NanumSquareOTF Bold,NanumSquareOTF ExtraBold" "rich: sup=1 sub=1 sizes=900 colors=F3F3F7,FF9900" \
                "middle: algn=ctr alpha=60000 color=A6ABBE" "code: bold=True face=D2Coding ea=D2Coding" "runs: n=3 spc=10,512"; do
        assert_contains "pptkit dark file: $ig_c" "$IG_OUT" "$ig_c"
    done
    assert_contains "pptkit light file: the canvas color is the slide background" \
        "$("${IG_PYI[@]}" "$IG_FX/pptkit_probe.py" pptx "$IG_W/pk/build/fx_16x9_light.pptx" 2>&1)" "bg=FFFFFF"
    # sizes, themes and the default name: the slug of one page, the folder name for several
    IG_OUT=$( (cd "$IG_W/pk" && env -u AWS_ICON_BUNDLE "${IG_PY[@]}" pptkit.py build --sizes 16x9,4x5 --themes dark tpl:01-api-call 2>&1) ); IG_RC=$?
    assert_eq "pptkit: the page template builds in both sizes (exit 0)" "0" "$IG_RC"
    assert_contains "pptkit: 4:5 file is 1536 x 1920 px" \
        "$("${IG_PYI[@]}" "$IG_FX/pptkit_probe.py" pptx "$IG_W/pk/build/01-api-call_4x5_dark.pptx" 2>&1)" "slides=1 size=9753600x12192000 svg=0"
    assert_eq "pptkit: --themes dark writes no light file" "" "$(ls "$IG_W/pk/build" | grep '01-api-call.*light' | tr '\n' ' ')"
    IG_OUT=$( (cd "$IG_W/pk" && env -u AWS_ICON_BUNDLE "${IG_PY[@]}" pptkit.py build --themes light tpl:01-api-call pptkit_page:02-fixture 2>&1) ); IG_RC=$?
    assert_contains "pptkit: several pages are slides of one file named after the work folder" "$IG_OUT" "== pk_16x9_light.pptx: 슬라이드 2장"
    # an element with no PowerPoint object is listed, the file is still written, the exit code is 3
    IG_OUT=$( (cd "$IG_W/pk" && env -u AWS_ICON_BUNDLE "${IG_PY[@]}" pptkit.py build --themes dark pptkit_raw 2>&1) ); IG_RC=$?
    assert_eq "pptkit: elements that are not carried over exit 3" "3" "$IG_RC"
    assert_contains "pptkit: counts what was not carried over" "$IG_OUT" "옮기지 못한 요소 2"
    assert_contains "pptkit: names SVG added with Doc.add()" "$IG_OUT" 'slide 1: Doc.add()로 직접 넣은 SVG: <polygon points="10,10 40,10 25,40"'
    assert_contains "pptkit: names path data it cannot read" "$IG_OUT" 'slide 1: path data: L needs 2 numbers: <path d="M10,10 L20"/>'
    assert_file_exists "pptkit: the file is written all the same" "$IG_W/pk/build/pptkit_raw_16x9_dark.pptx"
    IG_OUT=$( (cd "$IG_W/pk" && "${IG_PY[@]}" pptkit.py build --sizes 1x1 tpl 2>&1) ); IG_RC=$?
    assert_eq "pptkit: an unknown size exits 2" "2" "$IG_RC"
    printf 'from infokit import Doc\n\n\ndef landscape(theme):\n    d = Doc(800, 600, theme)\n    d.rect(0, 0, 800, 600, fill="bg")\n    return d.svg()\n' > "$IG_W/pk/small.py"
    IG_OUT=$( (cd "$IG_W/pk" && "${IG_PY[@]}" pptkit.py build small 2>&1) ); IG_RC=$?
    assert_eq "pptkit: a page drawn on another canvas is refused (exit 1)" "1" "$IG_RC"
    assert_contains "pptkit: names the canvas a 16:9 page needs" "$IG_OUT" "small: 16x9 장의 캔버스는 1920 x 1080이어야 합니다 (800 x 600)"
    # an SVG icon needs the browser: without Playwright the build says so and exits 2
    IG_OUT=$( (cd "$IG_W/pk" && PYTHONPATH="$IG_W/stub-pw" env -u AWS_ICON_BUNDLE "${IG_PY[@]}" pptkit.py build --themes dark page_template 2>&1) ); IG_RC=$?
    assert_eq "pptkit: an SVG icon without Playwright exits 2" "2" "$IG_RC"
    assert_contains "pptkit: an SVG icon without Playwright names the command" "$IG_OUT" "SVG 아이콘을 PNG로 그리려면 Playwright가 필요합니다"
else
    skip "pptkit build" "python-pptx, lxml or Pillow is not importable; run my-plugins:setup install"
fi
assert_eq "aws-infographic: pptkit tests left no __pycache__ in the skill" "" "$(find "$IG_DIR" -name __pycache__ | tr '\n' ' ')"

# --- Detailed architecture figure (user rule of 2026-12-06): a request with the wording "상세 아키텍처" gets a figure
# built like assets/detail_arch_template.py. The rule is one statement in the description, the SKILL.md section, the
# reference, the template and the routing line of aws-diagram (techblogs step 4 is checked in test-techblogs.sh) ---
IG_DA=$(cat "$IG_DIR/references/detailed-architecture.md" 2>/dev/null)
IG_DA_SRC=$(cat "$IG_DIR/assets/detail_arch_template.py" 2>/dev/null)
IG_DA_SEC=$(printf '%s\n' "$IG_SKILL" | sed -n '/^## 상세 아키텍처 그림/,/^## 시각 패턴 레시피/p')
for ig_f in assets/detail_arch_template.py references/detailed-architecture.md; do
    assert_file_exists "aws-infographic: $ig_f" "$IG_DIR/$ig_f"
done
for ig_t in "상세 아키텍처" "상세 아키텍쳐" "detailed architecture" "번호 붙은 경로" "네트워크 요소와 요금" \
            "그 밖의 순수 AWS 구성도는 my-plugins:aws-diagram"; do
    assert_contains "aws-infographic description (detailed architecture): '$ig_t'" "$IG_DESC" "$ig_t"
done
for ig_c in '요청에 "상세 아키텍처"라는 말이 있으면 이 그림을 만든다 (2026-12-06 확정)' \
            '"상세 아키텍쳐"와 "detailed architecture"도 같은 말로 본다' \
            "[references/detailed-architecture.md](references/detailed-architecture.md)를 읽은 뒤 \`assets/detail_arch_template.py\`에서 시작한다" \
            'cp "${CLAUDE_SKILL_DIR}/assets/detail_arch_template.py" "$W/arch.py"' \
            'FIG_LANG=en uv run --no-project --with playwright==1.64.1 --with pillow python buildkit.py build arch:01-detail-architecture-en' \
            "서브넷 표시" "번호 붙은 경로" "경로가 지나는 네트워크 요소와 요금" "패널 세 개" "수치의 근거를 쓴 각주" \
            "실행하지 않은 구성은 각주와 패널에 밝히고" "환경 식별자는 넣지 않는다" "가장자리에 강조 막대를 넣지 않는다" \
            "PPT 덱(9단계)은 요청할 때만 만든다" "\`T_KO\`와 \`T_EN\`은 키와 목록 길이를 같게 둔다"; do
    assert_contains "aws-infographic SKILL.md (detailed architecture): $ig_c" "$IG_DA_SEC" "$ig_c"
done
assert_contains "aws-infographic SKILL.md: the detailed architecture figure is the exception to the aws-diagram routing" "$IG_SKILL" \
    '요청에 "상세 아키텍처"라는 말이 있으면 AWS 구성도라도 이 스킬의 "상세 아키텍처 그림" 절차로 만든다'
for ig_c in "| \`assets/detail_arch_template.py\` |" "| [references/detailed-architecture.md](references/detailed-architecture.md) |"; do
    assert_contains "aws-infographic SKILL.md file table: $ig_c" "$IG_SKILL" "$ig_c"
done
# the reference names every element of the figure and the helper that draws it; each helper is in the template
for ig_c in "| 제목과 범례 |" "| 영역 |" "| 구성 요소 카드 |" "| 서브넷 표시 |" "| 포함 관계 |" "| 번호 붙은 경로 |" "| 네트워크 요소 |" \
            "| 단계의 시간 |" "| 패널 세 개 |" "| 각주 |" '요청에 "상세 아키텍처"라는 말이 있을 때 읽는다 (2026-12-06 확정)' \
            "그 그림을 대신하지 않고" "환경 식별자는 넣지 않는다" "가장자리에 강조 막대를 넣지 않는다" "15 아래로 줄이지 않는다" \
            "## 값의 출처" "## 만드는 순서" "## 배치와 글자" "## 색과 표기" "## 전달 전 점검" \
            'cp "${CLAUDE_SKILL_DIR}/assets/detail_arch_template.py" "$W/arch.py"'; do
    assert_contains "detailed-architecture.md: $ig_c" "$IG_DA" "$ig_c"
done
for ig_c in comp subnet_mark gate frame panel; do
    assert_contains "detailed-architecture.md names the helper $ig_c()" "$IG_DA" "\`$ig_c()\`"
    assert_contains "detail_arch_template.py defines $ig_c()" "$IG_DA_SRC" "def $ig_c("
done
# the template stands alone (infokit and the standard library), keeps both text sets and holds no environment identifier
assert_eq "detail_arch_template.py: imports infokit and os only" "" \
    "$(grep -nE '^(from|import) ' "$IG_DIR/assets/detail_arch_template.py" 2>/dev/null | grep -vE '^[0-9]+:(import os$|from infokit import )' | tr '\n' ' ')"
for ig_c in 'LANG = os.environ.get("FIG_LANG", "ko")' 'T = T_EN if LANG == "en" else T_KO' "group/Public-subnet_32" \
            "group/Private-subnet_32" "group/Virtual-private-cloud-VPC_32" 'ONCE = "slate"' 'EACH = "orange"'; do
    assert_contains "detail_arch_template.py: $ig_c" "$IG_DA_SRC" "$ig_c"
done
assert_eq "detail_arch_template.py: no account ID, ARN or resource ID" "0" \
    "$(printf '%s\n' "$IG_DA_SRC" | grep -cE '[0-9]{12}|arn:aws|(vpc|subnet|sg|nat|igw|vpce|eni)-[0-9a-f]{8,}' || true)"
# Word rule of 2026-12-06: text in a figure writes 오픈웨이트 for the published files of a model, and so does the template
assert_contains "SKILL.md step 4: 가중치 for the published model files is written 오픈웨이트" \
    "$(sed -n '/^## 4\. 표기 규칙/,/^## 5\. /p' "$IG_DIR/SKILL.md" 2>/dev/null)" \
    '공개된 모델 파일을 가리키는 "가중치"는 "오픈웨이트"로 쓴다 (2026-12-06 확정). 라우팅 가중치처럼 모델 파일이 아닌 것은 그대로 둔다.'
assert_eq "detail_arch_template.py: no 가중치 and no spaced 오픈 웨이트" "0" \
    "$(printf '%s\n' "$IG_DA_SRC" | grep -cE '가중치|오픈 웨이트' || true)"
assert_contains "detail_arch_template.py: the Korean title says 오픈웨이트" "$IG_DA_SRC" 'title="방법 B의 상세 아키텍처: 오픈웨이트 적재에서 API 응답까지"'
# aws-diagram answers "architecture" requests, so it hands this wording over
IG_AD=$(cat skills/aws-diagram/SKILL.md 2>/dev/null)
assert_contains "aws-diagram description: the wording goes to aws-infographic" \
    "$(sed -n '2,/^---$/s/^description: //p' skills/aws-diagram/SKILL.md 2>/dev/null)" \
    'If the request says "상세 아키텍처" ("상세 아키텍쳐", "detailed architecture"), use aws-infographic in this plugin instead'
assert_contains "aws-diagram SKILL.md: When to use hands the wording over" "$IG_AD" '`my-plugins:aws-infographic` (user rule of 2026-12-06)'
if "${IG_PY[@]}" -c "import PIL" >/dev/null 2>&1; then
    cp "$IG_DIR/assets/detail_arch_template.py" "$IG_W/work/detail_arch_template.py" 2>/dev/null
    IG_OUT=$( (cd "$IG_W/work" && env -u AWS_ICON_BUNDLE -u FIG_LANG "${IG_PY[@]}" - <<'PY' 2>&1
import importlib, os, re, sys
import buildkit
mods = {}
for lang in ("", "ko", "en"):
    os.environ.pop("FIG_LANG", None)
    if lang:
        os.environ["FIG_LANG"] = lang
    sys.modules.pop("detail_arch_template", None)
    m = mods[lang] = importlib.import_module("detail_arch_template")
    for theme in ("dark", "light"):
        svg = m.landscape(theme)
        issues = buildkit.lint(svg)
        text = " ".join(re.findall(r"<text[^>]*>(.*?)</text>", svg, re.S))
        print("da", lang or "unset", theme, "viewBox=%s" % ('viewBox="0 0 1920 1080"' in svg),
              "icons=%s" % (svg.count('<image href="data:image/') >= 15), "boxes=%s" % (svg.count("data-box=") >= 60),
              "hangul=%s" % bool(re.search("[가-힣]", text)), "lint=%d" % len(issues), issues[:3])


def shape(v):
    if isinstance(v, dict):
        return {k: shape(x) for k, x in sorted(v.items())}
    if isinstance(v, (list, tuple)):
        return [shape(x) for x in v]
    return "s"


m = mods["ko"]
src = open("detail_arch_template.py", encoding="utf-8").read()
print("same shape %s, panels %d, unset is ko %s, en is en %s" % (
    shape(m.T_KO) == shape(m.T_EN), len(m.T_KO["panels"]), mods[""].T is mods[""].T_KO, mods["en"].T is mods["en"].T_EN))
print("numbers", sorted(set(int(n) for n in re.findall(r"num=(\d)", src)) | set(int(n) for n in re.findall(r"badge\(d, [^,]+, [^,]+, (\d),", src))))
PY
    ) )
    for ig_c in "da unset dark viewBox=True icons=True boxes=True hangul=True lint=0 []" \
                "da unset light viewBox=True icons=True boxes=True hangul=True lint=0 []" \
                "da ko dark viewBox=True icons=True boxes=True hangul=True lint=0 []" \
                "da ko light viewBox=True icons=True boxes=True hangul=True lint=0 []" \
                "da en dark viewBox=True icons=True boxes=True hangul=False lint=0 []" \
                "da en light viewBox=True icons=True boxes=True hangul=False lint=0 []"; do
        assert_contains "detail_arch_template: $ig_c" "$IG_OUT" "$ig_c"
    done
    assert_contains "detail_arch_template: both text sets have the same keys and list lengths, three panels, Korean by default" "$IG_OUT" \
        "same shape True, panels 3, unset is ko True, en is en True"
    assert_contains "detail_arch_template: the path is numbered 1 to 6" "$IG_OUT" "numbers [1, 2, 3, 4, 5, 6]"
else
    skip "aws-infographic detailed architecture template" "Pillow is not importable by python3; run my-plugins:setup install"
fi
assert_eq "aws-infographic: the detailed architecture tests left no __pycache__ in the skill" "" "$(find "$IG_DIR" -name __pycache__ | tr '\n' ' ')"
