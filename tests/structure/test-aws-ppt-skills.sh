#!/bin/bash
# aws-ppt-skills: the output-format question and the HTML deck. SKILL.md and references/html-deck.md agree with
# the shipped scripts and the runtime files; the helpers of deck_to_html.py that need no deck (number formats,
# tick scale, preset shapes); and, when the deck tools are installed, a deck built from the SKILL.md helper
# block, templated, converted to HTML and opened in a browser (sourced by tests/run-all.sh). The deck content is
# tests/fixtures/aws-ppt-skills/html-deck.js. Nothing is written into skills/ (Python bytecode goes to $TEST_TMP).
# Also the rule that a diagram is drawn from shapes, lines and AWS icons and never placed as a picture: the
# statements in SKILL.md and references/diagrams.md, the helper blocks, and the example of diagrams.md built,
# templated and passed through check_deck.py and check_editable.py.
# Also numbered lists, one item per line and icons on by default (user rule of 2026-12-13): the statements, the list
# helpers on their own, and the fixture list-deck.js built, templated, linted and converted.

PP_DIR=skills/aws-ppt-skills
PP_FIX=tests/fixtures/aws-ppt-skills
PP_PY=(python3 -X pycache_prefix="$TEST_TMP/pp-pycache")        # may use python-pptx, lxml, Pillow, fontTools from the user site
PP_PYI=(python3 -I -X pycache_prefix="$TEST_TMP/pp-pycache")    # standard library only
PP_REPO=$(pwd -P)
PP_W="$TEST_TMP/pp"
mkdir -p "$PP_W/deck/icons" "$PP_W/emptybin"
PP_SKILL=$(cat "$PP_DIR/SKILL.md" 2>/dev/null)
PP_REF=$(cat "$PP_DIR/references/html-deck.md" 2>/dev/null)
PP_DESC=$(sed -n '2,/^---$/s/^description: //p' "$PP_DIR/SKILL.md" 2>/dev/null)
PP_JS=$(cat "$PP_DIR/assets/html/deck.js" 2>/dev/null)
PP_CSS=$(cat "$PP_DIR/assets/html/deck.css" 2>/dev/null)
touch "$PP_W/before"

# --- Skill files ---
for pp_f in SKILL.md scripts/deck_to_html.py scripts/preview_html_deck.py assets/html/deck.css assets/html/deck.js \
            references/html-deck.md; do
    assert_file_exists "aws-ppt-skills: $pp_f" "$PP_DIR/$pp_f"
done

# --- The 2027 template: one file whose dark and light slide masters are the two themes (user request of 2026-12-07) ---
PP_TPL=AWS-PPT-Template-2027.pptx
assert_file_exists "template: assets/templates/$PP_TPL" "$PP_DIR/assets/templates/$PP_TPL"
assert_contains "apply_template.py: opens the 2027 template" "$(cat "$PP_DIR/scripts/apply_template.py" 2>/dev/null)" "TEMPLATE = \"$PP_TPL\""
assert_eq "no text file of the skill names a 2026 template file" "" \
    "$(grep -rIl '2026_aws_powerpoint_template' "$PP_DIR" 2>/dev/null | tr '\n' ' ')"
# the two templates of 2026 stay in the folder, unread (user decision of 2026-12-07)
for pp_t in black white; do
    assert_file_exists "template: the 2026 $pp_t template is kept" "$PP_DIR/assets/templates/2026_aws_powerpoint_template_whchoi_$pp_t.pptx"
done
assert_eq "templates folder: the 2027 template and the two kept files of 2026" "3" \
    "$(find "$PP_DIR/assets/templates" -maxdepth 1 -type f | wc -l | tr -d ' ')"
assert_contains "SKILL.md: the 2026 template files are kept and not read" "$PP_SKILL" \
    "The folder also keeps the two template files of 2026; no script reads them and no deck is built on them"
assert_contains "description: the 2027 template and its two slide masters" "$PP_DESC" \
    "on the bundled AWS 2027 template, whose dark and light slide masters (black or white theme) supply backgrounds, AWS logo and copyright footer"
assert_not_contains "description: no page numbers from the template" "$PP_DESC" "page numbers"
for pp_t in "Both are slide masters of the one template \`$PP_TPL\`:" \
            '   - `블랙 테마` - the dark slide master → `THEME = "black"` (a request for `다크 테마` means this one)' \
            '   - `화이트 테마` - the light slide master → `THEME = "white"`' \
            "| \`assets/templates/$PP_TPL\` | The template: one file with two slide masters" \
            '`apply_template.py` takes the master by its color map (dark or light background), not by its position in the file, and accepts either name of a layout.' \
            '- **Page numbers**: none. The five layouts of the template show no slide number, so a deck carries none; never draw one.' \
            '- **Body font**: `NanumSquareOTF Bold` only (나눔스퀘어OTF Bold).' \
            'nothing drawn covers the logo box or the corner art of the cover, divider and closing slides' \
            'a page number on any slide (the template shows none)'; do
    assert_contains "SKILL.md: '$pp_t'" "$PP_SKILL" "$pp_t"
done
assert_contains "html-deck.md: a page-number patch only for a layout that shows a slide number" "$PP_REF" \
    "A layout that shows a slide number gets a small patch per page number; the layouts of the bundled template show none"
# the facts the statements above rest on, read from the template itself; and the deck facts used further down
cat > "$PP_W/deck_facts.py" <<'PY'
"""Facts about a deck that took the template: its master, its layouts, slide numbers, shapes on the artwork."""
import importlib.util, sys
from pptx import Presentation
from pptx.enum.shapes import MSO_SHAPE_TYPE as T
P = "{http://schemas.openxmlformats.org/presentationml/2006/main}"
spec = importlib.util.spec_from_file_location("apply_template", sys.argv[1])
at = importlib.util.module_from_spec(spec)
spec.loader.exec_module(at)
prs = Presentation(sys.argv[2])
kind_of = {name: kind for kind, names in at.LAYOUTS.items() for name in names}
print("masters %s" % sorted({s.slide_layout.slide_master._element.find(P + "clrMap").get("bg1") for s in prs.slides}))
print("layouts %s" % " ".join(kind_of.get(s.slide_layout.name, "?") for s in prs.slides))
print("slide-number placeholders %d" % sum(1 for s in prs.slides for ph in s._element.iter(P + "ph") if ph.get("type") == "sldNum"))
tol = prs.slide_width * 0.001                      # 0.01 design unit
def rect(sh):
    if sh.left is None or sh.width is None:
        return None
    return (sh.left, sh.top, sh.left + sh.width, sh.top + sh.height)
hits, checked = [], []
for no, s in enumerate(prs.slides, 1):
    if kind_of.get(s.slide_layout.name) not in ("COVER", "DIVIDER", "CLOSING"):
        continue
    # the logo box, the corner art, the copyright and "Thank you!"; the plain rectangles only hide the master's footer
    art = [(a.name, rect(a)) for a in s.slide_layout.shapes
           if not a.is_placeholder and a.shape_type in (T.PICTURE, T.GROUP, T.TEXT_BOX) and rect(a)]
    checked.append(len(art))
    for sh in s.shapes:
        r = rect(sh)
        for name, a in art:
            if r and min(r[2], a[2]) - max(r[0], a[0]) > tol and min(r[3], a[3]) - max(r[1], a[1]) > tol:
                hits.append("slide %d %r on %r" % (no, sh.name, name))
print("artwork checked on %d slides, none without artwork %s" % (len(checked), all(checked)))
print("drawn on the artwork %s" % ("; ".join(hits) or "nothing"))
PY
if "${PP_PY[@]}" -c "import pptx, lxml" >/dev/null 2>&1; then
    PP_OUT=$("${PP_PY[@]}" - "$PP_REPO/$PP_DIR" <<'PY' 2>&1
import importlib.util, re, sys
from lxml import etree
from pptx import Presentation
from pptx.opc.constants import RELATIONSHIP_TYPE as RT
A = "{http://schemas.openxmlformats.org/drawingml/2006/main}"
P = "{http://schemas.openxmlformats.org/presentationml/2006/main}"
skill = sys.argv[1]
spec = importlib.util.spec_from_file_location("apply_template", skill + "/scripts/apply_template.py")
at = importlib.util.module_from_spec(spec)
spec.loader.exec_module(at)
md = open(skill + "/SKILL.md", encoding="utf-8").read()
prs = Presentation(str(at.TEMPLATE_DIR / at.TEMPLATE))
print("masters %d, themes %s" % (len(prs.slide_masters), sorted(at.THEMES)))
def background(master):
    el = next(e for e in master._element.find(P + "cSld/" + P + "bg").iter() if e.tag in (A + "srgbClr", A + "schemeClr"))
    if el.tag == A + "srgbClr":
        return el.get("val").upper()
    name = master._element.find(P + "clrMap").get(el.get("val"), el.get("val"))
    color = etree.fromstring(master.part.part_related_by(RT.THEME).blob).find(".//%sclrScheme/%s%s" % (A, A, name))[0]
    return (color.get("lastClr") or color.get("val")).upper()      # a system color keeps its value in lastClr
block = [b for b in re.findall(r"```javascript\n(.*?)```", md, flags=re.S) if "function newSlide(" in b][0]
table = {kind: {"black": dark, "white": light} for kind, dark, light in
         re.findall(r'^\| [A-E] [^|]+\| `"(\w+)"` \| `([^`]+)` \| `([^`]+)` \|$', md, flags=re.M)}
text = re.search(r"\*\*Background\*\*: always the template's \(black theme `#(\w{6})`, white theme `#(\w{6})`\)", md)
for no, theme in enumerate(("black", "white")):
    master = at.find_master(prs, at.THEMES[theme]["bg1"])
    found = {kind: at.find_layout(master, names).name for kind, names in at.LAYOUTS.items()}
    print("%s: %d of 5 layouts on its master, named as in SKILL.md %s" % (
        theme, len(found), sorted(table) == sorted(found) and all(table[k][theme] == v for k, v in found.items())))
    palette = re.search(r'\b%s:\s*\{[^}]*?\bbg:\s*"(\w{6})"' % theme, block)
    colors = {background(master), at.THEMES[theme]["bg"], palette.group(1) if palette else "no palette",
              text.group(no + 1) if text else "no text"}
    print("%s: one background in the template, THEMES, the palette and the text %s" % (theme, sorted(colors)))
    names = set(found.values())
    print("%s: layouts with a slide number %d" % (theme, sum(
        1 for lay in master.slide_layouts if lay.name in names
        for ph in lay._element.iter(P + "ph") if ph.get("type") == "sldNum")))
def refused(call):
    try:
        call()
    except SystemExit as exc:
        return "refused: %s" % exc
    return "accepted"
light = at.find_master(prs, "lt1")
clr_map = light._element.find(P + "clrMap")
clr_map.set("bg1", "dk1")
print("two dark masters %s" % refused(lambda: at.find_master(prs, "dk1")))
print("no light master %s" % refused(lambda: at.find_master(prs, "lt1")))
clr_map.set("bg1", "lt1")
print("unknown layout %s" % refused(lambda: at.find_layout(light, ("No such layout",))))
PY
)
    assert_contains "template: two slide masters for the two themes" "$PP_OUT" "masters 2, themes ['black', 'white']"
    for pp_th in black white; do
        assert_contains "template ($pp_th): its master holds the five layouts under the names SKILL.md gives" "$PP_OUT" \
            "$pp_th: 5 of 5 layouts on its master, named as in SKILL.md True"
        assert_contains "template ($pp_th): no layout in use shows a slide number" "$PP_OUT" "$pp_th: layouts with a slide number 0"
    done
    assert_contains "template (black): the master's background is the one of THEMES, the palette and the text" "$PP_OUT" \
        "black: one background in the template, THEMES, the palette and the text ['000000']"
    assert_contains "template (white): the master's background is the one of THEMES, the palette and the text" "$PP_OUT" \
        "white: one background in the template, THEMES, the palette and the text ['F5F3EF']"
    assert_contains "apply_template.py: a template with two dark masters is refused" "$PP_OUT" \
        "two dark masters refused: $PP_TPL: 2 slide masters with bg1='dk1', expected 1"
    assert_contains "apply_template.py: a template without a light master is refused" "$PP_OUT" \
        "no light master refused: $PP_TPL: 0 slide masters with bg1='lt1', expected 1"
    assert_contains "apply_template.py: a master without the layout is refused" "$PP_OUT" \
        "unknown layout refused: $PP_TPL: no layout named 'No such layout' in the slide master"
else
    skip "aws-ppt-skills template facts" "python-pptx or lxml is not importable by python3; run my-plugins:setup install"
fi

# --- Diagrams are drawn from shapes, lines and AWS icons, never placed as a picture (user rule of 2026-11-29) ---
assert_file_exists "aws-ppt-skills: references/diagrams.md" "$PP_DIR/references/diagrams.md"
PP_DG=$(cat "$PP_DIR/references/diagrams.md" 2>/dev/null)
assert_contains "description: diagrams are editable shapes, never a picture" "$PP_DESC" \
    "drawn from editable shapes, lines and AWS icons, never placed as a PNG or SVG picture"
PP_CD=$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Charts and Diagrams$/,/^## Korean Speaker Script Rules$/p')
for pp_t in '**A diagram is drawn, never pasted.**' \
            'No diagram, graph or text goes on a slide as a PNG, an SVG or a screenshot, whole or cropped.' \
            '| AWS architecture / cloud infrastructure | `addGroup()`, `addService()`, `addArrow()` |' \
            '| `addNode()`, `addArrow()`, plain shapes |' \
            '| Screenshot or photo the user supplied | `addPhoto()` |' \
            'Read `references/diagrams.md` before the first diagram of a deck.' \
            'give knowledge here, not pictures' 'Nothing they render is placed on a slide.' \
            'Every AWS service is shown with its official icon; none is drawn from shapes.' \
            '`check_deck.py` enforces the rule'; do
    assert_contains "Charts and Diagrams: '$pp_t'" "$PP_CD" "$pp_t"
done
assert_not_contains "SKILL.md: addDiagram() is gone" "$PP_SKILL" "addDiagram"
PP_BLOCK=$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Reusable Helper Functions/,/^Deck content then follows this shape:/p')
assert_contains "helper block: addPhoto() for a picture the user supplied" "$PP_BLOCK" "function addPhoto(s, p)"
assert_contains "helper block: addPhoto() names the picture photo:<file>" "$PP_BLOCK" 'objectName: "photo:" + p.path.split("/").pop()'
assert_contains "helper block: addIcon() names the picture icon:<ref>" "$PP_BLOCK" 'objectName: "icon:" + i.ref'
assert_not_contains "helper block: no picture named svg:" "$PP_BLOCK" '"svg:'
assert_not_contains "helper block: no .svg file" "$PP_BLOCK" ".svg"
PP_BUILD=$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Build Workflow Detail/,/^## HTML Deck/p')
assert_contains "build workflow: icons are exported as PNG" "$PP_BUILD" '"$SKILL_DIR/../aws-infographic/scripts/icon_png.py"'
assert_not_contains "build workflow: no SVG is rendered to a PNG" "$PP_BUILD" "svg_to_png.py"
assert_not_contains "build workflow: no --assets-dir" "$PP_BUILD" "assets-dir"
assert_contains "QA checklist: item 17 is the drawing rule" "$(printf '%s\n' "$PP_SKILL" | grep '^17\. ')" \
    "no diagram, graph or text placed as a PNG or SVG picture"
PP_FORBID=$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Forbidden/,/^## Default Presenter/p')
assert_contains "forbidden list: a diagram placed as a picture" "$PP_FORBID" "A diagram placed as a picture (PNG, SVG, a screenshot of a figure"
assert_contains "forbidden list: an icon drawn from shapes, a figure under an icon or photo name" "$PP_FORBID" \
    'An AWS icon drawn from shapes, or a figure placed under an `icon:` or `photo:` name'
for pp_t in '## 1. The rule: a diagram is drawn, never pasted' \
            'No diagram goes on a slide as a picture: no PNG, no SVG, no screenshot of a figure' \
            'No text is baked into a picture.' 'Never draw an icon from shapes.' \
            'The two diagram skills are sources of knowledge here, not of pictures' 'Do not run its export.' \
            '"$SKILL_DIR/../aws-diagram/scripts/find_icon.py"' '"$SKILL_DIR/../aws-infographic/scripts/icon_png.py"' \
            'function addNode(s, n)' 'function addService(s, v)' 'function addGroup(s, g)' 'function addArrow(s, a)' \
            'The lines are not glued to the boxes' '12 nodes or fewer on one slide' \
            'confirmed by the user who opens the file'; do
    assert_contains "diagrams.md: '$pp_t'" "$PP_DG" "$pp_t"
done
assert_not_contains "diagrams.md: addDiagram() is gone" "$PP_DG" "addDiagram"
assert_not_contains "diagrams.md: no SVG is rendered to a PNG" "$PP_DG" "svg_to_png"
PP_DGJS=$("${PP_PYI[@]}" - "$PP_DIR/references/diagrams.md" <<'PY' 2>/dev/null || true
import re, sys
print("\n".join(re.findall(r"```javascript\n(.*?)```", open(sys.argv[1], encoding="utf-8").read(), flags=re.S)))
PY
)
assert_not_contains "diagrams.md code: no .svg file" "$PP_DGJS" ".svg"
assert_not_contains "diagrams.md code: no picture besides addIcon()" "$PP_DGJS" "addImage("
# the group table and the helper name the same kinds and colors; the three helper blocks share no name
PP_KINDS=$("${PP_PYI[@]}" - "$PP_DIR/SKILL.md" "$PP_DIR/references/diagrams.md" skills/aws-infographic/references/ppt-deck.md <<'PY' 2>&1
import re, sys
skill, dg_path, deck = (open(p, encoding="utf-8").read() for p in sys.argv[1:])
dg = dict(re.findall(r'\b(\w+): "([0-9A-F]{6})"', re.search(r"const DG = \{(.*?)\};", dg_path, flags=re.S).group(1)))
cloud = re.search(r'cloud: THEME === "black" \? "([0-9A-F]{6})" : "([0-9A-F]{6})"', dg_path).groups()
rows = [r for r in re.findall(r"^\| [^|]+ \| `(\w+)` \| ([^|]+) \|", dg_path, flags=re.M) if r[0] != "kind"]   # not the header row
bad = []
for kind, border in rows:
    if kind == "cloud":
        ok = all("#" + c in border for c in cloud)
    elif kind == "plain":
        ok = "C.steel" in border
    else:
        ok = kind in dg and "#" + dg[kind] in border
    if not ok:
        bad.append("%s: %s" % (kind, border.strip()))
print("kinds %s" % ("ok %d" % len(rows) if not bad else "; ".join(bad)))
def names(md, marker):
    block = [b for b in re.findall(r"```javascript\n(.*?)```", md, flags=re.S) if marker in b]
    return set(re.findall(r"^(?:function|const|let) (\w+)", block[0], flags=re.M)) if len(block) == 1 else {"<%d blocks>" % len(block)}
main, helpers, info = names(skill, "function newSlide("), names(dg_path, "function addArrow("), names(deck, "function addGrid(")
print("shared names %s" % sorted((main & helpers) | (main & info) | (helpers & info)))
print("helpers %s" % sorted(helpers))
PY
)
assert_contains "diagrams.md: the group table and the helper agree on every kind and color" "$PP_KINDS" "kinds ok 7"
assert_contains "the three helper blocks share no name (main, diagrams, infographic)" "$PP_KINDS" "shared names []"
assert_contains "diagrams.md: the helper block defines the four helpers and their two tables" "$PP_KINDS" \
    "helpers ['DG', 'DG_SZ', 'addArrow', 'addGroup', 'addNode', 'addService', 'boxGeo', 'textW']"
PP_CHK=$(cat "$PP_DIR/scripts/check_deck.py" 2>/dev/null)
assert_contains "check_deck.py: a picture that is neither an icon nor a photo is an error" "$PP_CHK" 'errors.append(f"{tag}: picture'
assert_not_contains "check_deck.py: no pointer to addDiagram()" "$PP_CHK" "addDiagram"
assert_contains "html-deck.md: diagrams are carried as shapes" "$PP_REF" \
    '| Diagrams (`addNode()`, `addService()`, `addGroup()`, `addArrow()`) | The same shapes with their text, lines with their arrowheads and dashes, and one picture per icon |'

# --- Description: both outputs are named, and it still triggers on decks ---
for pp_t in "PowerPoint" "HTML" "presenter view" "browser"; do
    assert_contains "aws-ppt-skills description: '$pp_t'" "$PP_DESC" "$pp_t"
done

# --- Workflow: the output format is asked first, as one question with three answers ---
assert_contains "workflow: five things are confirmed" "$PP_SKILL" "always confirm five things BEFORE generating"
assert_not_contains "workflow: the old count is gone" "$PP_SKILL" "confirm four things"
PP_WF=$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Workflow (mandatory first step)/,/^---$/p')
PP_FIRST=$(printf '%s\n' "$PP_WF" | grep -m1 '^1\. ')
assert_contains "workflow: item 1 is the output format" "$PP_FIRST" "1. **Output format**"
assert_contains "workflow: the question is part of item 1" "$PP_FIRST" 'PPT와 HTML 두 가지를 모두 만들까요, 한 가지만 만들까요? (PPT만 / HTML만 / PPT와 HTML 둘 다)'
for pp_t in '   - `PPT만` - ' '   - `HTML만` - ' '   - `PPT와 HTML 둘 다` - ' \
            'Never pick a format for the user' \
            'the format is `PPT만` unless the user asked for an HTML deck' \
            '`HTML만` or `PPT와 HTML 둘 다`: convert the checked `.pptx` and check the page'; do
    assert_contains "workflow: '$pp_t'" "$PP_WF" "$pp_t"
done
PP_ITEMS=$(printf '%s\n' "$PP_WF" | sed -n '1,/^After generation:/p' | grep -c '^[0-9]\. \*\*')
assert_eq "workflow: five numbered items" "5" "$PP_ITEMS"
assert_contains "forbidden list: the format is never chosen without asking" "$PP_SKILL" "Choosing the output format (PPT, HTML or both) without asking"

# --- HTML Deck section: where the page comes from, the two commands, the rules ---
PP_SEC=$(printf '%s\n' "$PP_SKILL" | sed -n '/^## HTML Deck$/,/^## /p')
for pp_t in 'python3 "$SKILL_DIR/scripts/deck_to_html.py" <DeckName>.pptx' \
            'uv run --no-project --with playwright==1.64.1 python "$SKILL_DIR/scripts/preview_html_deck.py" <DeckName>.html --out-dir qa-html' \
            'converted from the finished `.pptx`' 'Never write or edit the HTML by hand' '`--no-notes`' \
            'references/html-deck.md' '`HTML만`' 'one self-contained file' 'key N'; do
    assert_contains "HTML Deck section: '$pp_t'" "$PP_SEC" "$pp_t"
done
for pp_t in '`scripts/deck_to_html.py`' '`scripts/preview_html_deck.py`' '`assets/html/deck.css`, `assets/html/deck.js`' \
            '`references/html-deck.md`'; do
    assert_contains "bundled assets table: $pp_t" "$(printf '%s\n' "$PP_SKILL" | grep '^| ')" "$pp_t"
done
assert_contains "build workflow: the HTML step" "$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Build Workflow Detail/,/^---$/p')" 'deck_to_html.py'
assert_contains "final delivery: the .html is named" "$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Final Delivery/,$p')" '<DeckName>.html'
assert_contains "final delivery: the key guide goes with the page" "$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Final Delivery/,$p')" '발표자 안내'

# --- references/html-deck.md: tools, presenter guide, handoff, limits ---
for pp_t in '| `--no-notes` |' '| `--chrome-width N` |' '| `--out FILE` |' '| `--title TEXT` |' '| `--lang ko` or `--lang en` |' \
            'Never edit the HTML' '발표자 보기' 'fontTools' 'LibreOffice' 'my-plugins:setup' \
            '## 발표자 안내' '## Handoff' '## What the page does not carry' 'PDF' '팝업'; do
    assert_contains "html-deck.md: '$pp_t'" "$PP_REF" "$pp_t"
done
# every key the page's own help lists is in the guide, so the two never drift
PP_KEYS=$("${PP_PYI[@]}" - "$PP_DIR/assets/html/deck.js" "$PP_DIR/references/html-deck.md" <<'PY' 2>&1
import re, sys
js = open(sys.argv[1], encoding="utf-8").read()
md = open(sys.argv[2], encoding="utf-8").read()
blocks = re.findall(r"keys:\s*\[(.*?)\]\]", js, flags=re.S)
if len(blocks) != 2:
    sys.exit("deck.js: %d key lists, expected 2 (ko, en)" % len(blocks))
labels = [re.findall(r'\[\s*"([^"]+)"\s*,', b) for b in blocks]
if len(labels[0]) != len(labels[1]) or len(labels[0]) < 8:
    sys.exit("deck.js: the ko and en key lists differ in length (%d, %d)" % (len(labels[0]), len(labels[1])))
missing = [k for k in labels[0] if "\n| `%s` |" % k not in md]      # a row of the key table, not a mention in a sentence
print("missing: " + ", ".join(missing) if missing else "ok %d keys" % len(labels[0]))
PY
)
assert_contains "html-deck.md lists every key of the page's help" "$PP_KEYS" "ok "
for pp_f in "$PP_DIR/references/html-deck.md" "$PP_DIR/assets/html/deck.js" "$PP_DIR/assets/html/deck.css"; do
    assert_eq "$(basename "$pp_f"): no middle dot or em dash" "" "$(grep -n '[·—]' "$pp_f" 2>/dev/null | head -3)"
done

# --- Runtime files: one stage size, no network, both windows in one file ---
for pp_t in 'W = 1280, H = 720' '#presenter' 'postMessage' 'window.open(' 'requestFullscreen' 'localStorage'; do
    assert_contains "deck.js: '$pp_t'" "$PP_JS" "$pp_t"
done
for pp_t in 'width: 1280px; height: 720px' '@page { size: 13.333in 7.5in; margin: 0; }' '@media print' 'body.presenter' \
            'background-position: center; background-size: 100% 100%; background-repeat: no-repeat;'; do
    assert_contains "deck.css: '$pp_t'" "$PP_CSS" "$pp_t"
done
assert_not_contains "deck.css: .pic sets no background shorthand (it would reset the picture)" "$PP_CSS" ".slide .pic { background:"
assert_eq "runtime files load nothing from the network" "" "$(grep -nE 'https?://|@import' "$PP_DIR/assets/html/deck.js" "$PP_DIR/assets/html/deck.css" 2>/dev/null | head -3)"
if command -v node >/dev/null 2>&1; then
    PP_ERR=$(node --check "$PP_DIR/assets/html/deck.js" 2>&1) && pass "deck.js parses" || fail "deck.js parses" "$(printf '%s' "$PP_ERR" | head -3)"
else
    skip "deck.js parses" "node is not installed"
fi
for pp_s in deck_to_html.py preview_html_deck.py; do
    PP_ERR=$("${PP_PYI[@]}" -c 'import ast, sys; ast.parse(open(sys.argv[1], encoding="utf-8").read())' "$PP_DIR/scripts/$pp_s" 2>&1) \
        && pass "$pp_s parses" || fail "$pp_s parses" "$(printf '%s' "$PP_ERR" | tail -1)"
done
assert_contains "preview_html_deck.py: retries with the system node" "$(cat "$PP_DIR/scripts/preview_html_deck.py" 2>/dev/null)" 'os.environ["PLAYWRIGHT_NODEJS_PATH"] = node'

# --- deck_to_html.py helpers that need no deck ---
if "${PP_PY[@]}" -c "import pptx, lxml" >/dev/null 2>&1; then
    PP_OUT=$("${PP_PY[@]}" - "$PP_REPO/$PP_DIR/scripts" <<'PY' 2>&1
import sys
from lxml import etree
sys.path.insert(0, sys.argv[1])
import deck_to_html as d
A = "http://schemas.openxmlformats.org/drawingml/2006/main"
def fill(val):
    return etree.fromstring('<a:ln xmlns:a="%s"><a:solidFill><a:srgbClr val="%s"/></a:solidFill></a:ln>' % (A, val))
cases = [
    (d.format_number(0.55, "0%"), "55%"), (d.format_number(0.125, "0.0%"), "12.5%"),
    (d.format_number(1234.5, "#,##0"), "1,234"), (d.format_number(1234.56, "#,##0.0"), "1,234.6"),
    (d.format_number(38, '0"ms"'), "38ms"), (d.format_number(7, '"$"0'), "$7"),
    (d.format_number(12, "General"), "12"), (d.format_number(2.5, None), "2.5"), (d.format_number(None, "0%"), ""),
    (d.format_number(3, "0.00"), "3.00"),
    (d.nice_scale(0, 410, 5), (0, 500, 100)), (d.nice_scale(0, 1, 4), (0, 1, 0.25)), (d.nice_scale(0, 0, 5)[:2], (0, 1)),
    (d.polygon_points("nope", 10, 10), None), (len(d.polygon_points("diamond", 10, 20)), 4),
    (d.polygon_points("triangle", 10, 20), [(5.0, 0), (10, 20), (0, 20)]),
    (d.n(1.0), "1"), (d.n(0.126), "0.13"), (d.n(-0.001), "0"),
    (d.css_family("D2Coding").endswith("monospace"), True), (d.css_family("NanumSquareOTF Bold").endswith("sans-serif"), True),
    (d.LINE_EM, 1.2),
    (d.color(fill("FF9900")), "#FF9900"), (d.color(fill("red;}&lt;/style&gt;")), None),
    (d.css_family('x"}</style><script>'), '"xstylescript",' + d.SANS_FALLBACK),
    ('</style>' in d.font_face('a"}</style>', b"x", "woff"), False),
    (bool(d.EXTERNAL.search('<img src="https://example.com/a.png">')), True),
    (bool(d.EXTERNAL.search('.a{background:url(//cdn.example.com/a.png)}')), True),
    (bool(d.EXTERNAL.search('<a href="https://example.com/">x</a> url(data:image/png;base64,AAAA)')), False),
    (d.auto_number("arabicPeriod", 3), "3."), (d.auto_number("arabicParenR", 12), "12)"), (d.auto_number("arabicPlain", 2), "2"),
    (d.auto_number("alphaLcPeriod", 28), "ab."), (d.auto_number("alphaUcParenBoth", 2), "(B)"), (d.auto_number("romanUcPeriod", 14), "XIV."),
    (d.auto_number("romanLcParenR", 4), "iv)"), (d.auto_number(None, 1), "1."), (d.auto_number("circleNumDbPlain", 5), "5."),
]
bad = ["case %d: got %r, want %r" % (i, got, want) for i, (got, want) in enumerate(cases) if got != want]
print("\n".join(bad) if bad else "ok %d cases" % len(cases))
PY
)
    assert_eq "deck_to_html.py: number formats, tick scale, shapes, safe colors and font names, external-file pattern, list numbers" "ok 38 cases" "$PP_OUT"
    PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/deck_to_html.py" --help 2>&1); PP_RC=$?
    assert_eq "deck_to_html.py --help (exit 0)" "0" "$PP_RC"
    for pp_t in "--no-notes" "--chrome-width" "--lang" "--title" "--out"; do
        assert_contains "deck_to_html.py --help: $pp_t" "$PP_OUT" "$pp_t"
    done
    PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/deck_to_html.py" "$PP_W/none.pptx" 2>&1); PP_RC=$?
    assert_eq "deck_to_html.py: a missing file fails (exit 1)" "1" "$PP_RC"
    printf 'not a deck' > "$PP_W/broken.pptx"
    PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/deck_to_html.py" "$PP_W/broken.pptx" 2>&1); PP_RC=$?
    assert_eq "deck_to_html.py: a file that is not a deck fails (exit 1)" "1" "$PP_RC"
    assert_contains "deck_to_html.py: says the file cannot be opened" "$PP_OUT" "PowerPoint 파일로 열 수 없습니다"
else
    skip "deck_to_html.py helpers" "python-pptx or lxml is not importable by python3; run my-plugins:setup install"
fi

# --- End to end: build the fixture deck, apply the template, convert, read the page ---
PP_NODE_PATH=""
if command -v node >/dev/null 2>&1; then
    for pp_r in $(printf '%s' "${NODE_PATH:-}" | tr ':' ' ') $(npm root -g 2>/dev/null); do
        [ -d "$pp_r/pptxgenjs" ] && { PP_NODE_PATH="$pp_r"; break; }
    done
fi
PP_HTML="$PP_W/deck/fixture.html"
if [ -n "$PP_NODE_PATH" ] && "${PP_PY[@]}" -c "import pptx, lxml, PIL" >/dev/null 2>&1 \
   && command -v soffice >/dev/null 2>&1 && command -v pdftoppm >/dev/null 2>&1; then
    "${PP_PYI[@]}" - "$PP_DIR/SKILL.md" "$PP_DIR/references/diagrams.md" "$PP_FIX/html-deck.js" "$PP_W/deck/build_fixture.js" "$PP_W/deck/icons/service-Amazon-Bedrock.png" "$PP_W/deck/arch.png" <<'PY' 2>&1
import re, struct, sys, zlib
skill, dg, content, out, icon, arch = sys.argv[1:]
def one(path, marker):
    hit = [b for b in re.findall(r"```javascript\n(.*?)```", open(path, encoding="utf-8").read(), flags=re.S) if marker in b]
    if len(hit) != 1:
        sys.exit("%s: %d javascript blocks with %r, expected 1" % (path, len(hit), marker))
    return hit[0]
open(out, "w", encoding="utf-8").write(one(skill, "function newSlide(") + "\n" + one(dg, "function addArrow(") + "\n" + open(content, encoding="utf-8").read())
def png(path, w, h, rgba):
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
    raw = b"".join(b"\x00" + rgba * w for _ in range(h))
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
                           + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
png(icon, 16, 16, b"\xff\x99\x00\xff")
png(arch, 88, 32, b"\x16\x1d\x26\xff")
PY
    cp "$PP_FIX/arch.svg" "$PP_W/deck/arch.svg"
    PP_OUT=$( (cd "$PP_W/deck" && NODE_PATH="$PP_NODE_PATH" node build_fixture.js 2>&1 \
        && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" fixture_raw.pptx --out fixture.pptx 2>&1) ); PP_RC=$?
    assert_eq "fixture deck: builds and takes the template (exit 0)" "0" "$PP_RC"
    [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | head -5
    assert_contains "apply_template.py: names the master and the template the deck sits on" "$PP_OUT" \
        "9 slides on the dark master of $PP_TPL (theme black; COVER->"
    # the same deck on the light master: the theme line of the helper block is the only difference
    sed -e 's/^const THEME    = "black";/const THEME    = "white";/' -e 's/fixture_raw\.pptx/fixture_white_raw.pptx/' \
        "$PP_W/deck/build_fixture.js" > "$PP_W/deck/build_fixture_white.js"
    PP_OUT=$( (cd "$PP_W/deck" && NODE_PATH="$PP_NODE_PATH" node build_fixture_white.js 2>&1 \
        && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" fixture_white_raw.pptx --out fixture_white.pptx 2>&1) ); PP_RC=$?
    assert_eq "fixture deck (white): builds and takes the template (exit 0)" "0" "$PP_RC"
    [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | head -5
    assert_contains "apply_template.py: the white theme sits on the light master" "$PP_OUT" \
        "9 slides on the light master of $PP_TPL (theme white; COVER->"
    for pp_th in black white; do
        [ "$pp_th" = black ] && { pp_f=fixture.pptx; pp_m=dk1; } || { pp_f=fixture_white.pptx; pp_m=lt1; }
        PP_OUT=$("${PP_PY[@]}" "$PP_W/deck_facts.py" "$PP_REPO/$PP_DIR/scripts/apply_template.py" "$PP_W/deck/$pp_f" 2>&1)
        assert_contains "fixture deck ($pp_th): every slide on the one master of its theme" "$PP_OUT" "masters ['$pp_m']"
        assert_contains "fixture deck ($pp_th): each slide type on its layout" "$PP_OUT" \
            "layouts COVER AGENDA DIVIDER CONTENT CONTENT CONTENT CONTENT CONTENT CLOSING"
        assert_contains "fixture deck ($pp_th): no slide number, the template shows none" "$PP_OUT" "slide-number placeholders 0"
        assert_contains "fixture deck ($pp_th): cover, divider and closing carry the template's artwork" "$PP_OUT" \
            "artwork checked on 3 slides, none without artwork True"
        assert_contains "fixture deck ($pp_th): the helpers draw nothing on the logo box, the corner art or the template's text" "$PP_OUT" \
            "drawn on the artwork nothing"
    done
    PP_OUT=$("${PP_PY[@]}" "$PP_W/deck_facts.py" "$PP_REPO/$PP_DIR/scripts/apply_template.py" "$PP_W/deck/fixture_raw.pptx" 2>&1)
    assert_contains "deck facts: a deck without the template is told apart (self-test)" "$PP_OUT" "layouts ? ? ? ? ? ? ? ? ?"

    PP_OUT=$( (cd "$PP_W/deck" && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" fixture.pptx 2>&1) ); PP_RC=$?
    assert_eq "deck_to_html.py: converts the fixture deck (exit 0)" "0" "$PP_RC"
    [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | head -5
    assert_file_exists "deck_to_html.py: writes <Deck>.html next to the deck by default" "$PP_HTML"
    assert_contains "deck_to_html.py: reports slides and notes" "$PP_OUT" "슬라이드 9장, 노트 9장"
    assert_contains "deck_to_html.py: reports charts, the table and the pictures" "$PP_OUT" "차트 3, 표 1, 그림 4"
    PP_PAGE=$(cat "$PP_HTML" 2>/dev/null)
    PP_FACTS=$("${PP_PY[@]}" - "$PP_HTML" "$PP_DIR/assets/html/deck.css" "$PP_DIR/assets/html/deck.js" "$PP_W/deck/fixture.pptx" <<'PY' 2>&1
import re, sys
from pptx import Presentation
page = open(sys.argv[1], encoding="utf-8").read()
css = open(sys.argv[2], encoding="utf-8").read()
js = open(sys.argv[3], encoding="utf-8").read()
prs = Presentation(sys.argv[4])
slides = re.findall(r'<section class="slide".*?</section>', page, flags=re.S)
print("slides %d of %d" % (len(slides), len(prs.slides)))
print("notes %d" % sum(1 for s in slides if '<aside class="notes">' in s))
print("chrome on every slide %s" % all('<div class="chrome im' in s for s in slides))
by_layout = {}
for s, section in zip(prs.slides, slides):
    by_layout.setdefault(s.slide_layout.name, set()).update(re.findall(r'<div class="chrome (im\d+)"', section))
print("layouts %d, one chrome picture each %s" % (len(by_layout), all(len(v) == 1 for v in by_layout.values())))
print("patches %d" % page.count('<div class="patch"'))
runtime = re.search(r'<style id="deck-runtime">\n(.*?)</style>', page, flags=re.S)
script = re.search(r'<script id="deck-script">\n(.*?)</script>', page, flags=re.S)
print("runtime css verbatim %s" % (runtime is not None and runtime.group(1) == css))
print("runtime js verbatim %s" % (script is not None and script.group(1) == js))
print("scripts %d" % len(re.findall(r"<script\b", page)))
body = re.sub(r"<style.*?</style>|<script.*?</script>", "", page, flags=re.S)
loads = re.findall(r"""(?i)(?:\bsrc\s*=\s*["']?|url\(\s*["']?)\s*(?:https?:)?//[^"')\s]*""", page)
print("network loads %d" % len(loads))
print("font faces %s" % sorted(set(re.findall(r'@font-face\{font-family:"([^"]+)"', re.search(r'<style id="deck-fonts">(.*?)</style>', page, flags=re.S).group(1)))))
print("charts %d tables %d pictures %d svg pictures %d" % (body.count('<svg class="chart'), body.count("<table"), body.count('class="pic '), page.count("data:image/svg+xml;base64,")))
print("links %s" % re.findall(r'<a href="([^"]+)"', body))
print("title %s" % re.search(r"<title>(.*?)</title>", page).group(1))
print("lang %s" % re.search(r'<html lang="(\w+)"', page).group(1))
print("first slide title %s" % re.search(r'id="s1"[^>]*data-title="([^"]*)"', page).group(1))
PY
)
    assert_contains "page: one section per slide" "$PP_FACTS" "slides 9 of 9"
    assert_contains "page: every slide carries its notes" "$PP_FACTS" "notes 9"
    assert_contains "page: template chrome behind every slide" "$PP_FACTS" "chrome on every slide True"
    assert_contains "page: the slides of a layout share one chrome picture" "$PP_FACTS" "layouts 5, one chrome picture each True"
    assert_contains "page: no page-number patch, the template shows no slide number" "$PP_FACTS" "patches 0"
    # a deck whose content slides carry a slide number (no layout of the bundled template has one): the first
    # slide of the layout gives the shared picture, each later one a small patch with its own number
    PP_NUM=$("${PP_PY[@]}" - "$PP_W/deck/fixture.pptx" "$PP_W/deck/numbered.pptx" "$PP_REPO/$PP_DIR/scripts/apply_template.py" <<'PY' 2>&1
import importlib.util, sys
from lxml import etree
from pptx import Presentation
spec = importlib.util.spec_from_file_location("apply_template", sys.argv[3])
at = importlib.util.module_from_spec(spec)
spec.loader.exec_module(at)
SP = """<p:sp xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">
<p:nvSpPr><p:cNvPr id="%d" name="Slide Number"/><p:cNvSpPr/><p:nvPr><p:ph type="sldNum" sz="quarter" idx="12"/></p:nvPr></p:nvSpPr>
<p:spPr><a:xfrm><a:off x="10607040" y="6217920"/><a:ext cx="1097280" cy="365760"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>
<p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:pPr algn="r"/><a:fld id="{B6F15528-21DE-4FAA-801E-634DDDAF4B2B}" type="slidenum"><a:rPr lang="en-US" sz="1400"><a:solidFill><a:srgbClr val="FFFFFF"/></a:solidFill></a:rPr><a:t>0</a:t></a:fld></a:p></p:txBody></p:sp>"""
prs = Presentation(sys.argv[1])
content = [s for s in prs.slides if s.slide_layout.name in at.LAYOUTS["CONTENT"]]
for s in content:
    s.shapes._spTree.append(etree.fromstring(SP % (at.max_shape_id(s) + 1)))
prs.save(sys.argv[2])
print("numbered %d" % len(content))
PY
)
    assert_eq "numbered deck: a slide number on each content slide" "numbered 5" "$PP_NUM"
    PP_NUM=$( (cd "$PP_W/deck" && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" numbered.pptx 2>&1) ); PP_NRC=$?
    assert_eq "numbered deck: converts (exit 0)" "0" "$PP_NRC"
    [ "$PP_NRC" -eq 0 ] || echo "    $PP_NUM" | head -5
    PP_NUM=$("${PP_PYI[@]}" - "$PP_W/deck/numbered.html" <<'PY' 2>&1
import re, sys
slides = re.findall(r'<section class="slide".*?</section>', open(sys.argv[1], encoding="utf-8").read(), flags=re.S)
by_layout = {}
for section in slides:
    by_layout.setdefault(re.search(r'data-layout="([^"]*)"', section).group(1), []).append(section)
content = max(by_layout.values(), key=len)
print("page-number patches %d on %d content slides, first without %s, elsewhere %d" % (
    sum(1 for s in content if '<div class="patch"' in s), len(content), '<div class="patch"' not in content[0],
    sum(s.count('<div class="patch"') for v in by_layout.values() if v is not content for s in v)))
print("chrome pictures on the content slides %d" % len({c for s in content for c in re.findall(r'<div class="chrome (im\d+)"', s)}))
PY
)
    assert_contains "numbered deck: content slides after the first get a page-number patch" "$PP_NUM" \
        "page-number patches 4 on 5 content slides, first without True, elsewhere 0"
    assert_contains "numbered deck: the content slides still share one chrome picture" "$PP_NUM" "chrome pictures on the content slides 1"
    assert_contains "page: deck.css is in the page unchanged" "$PP_FACTS" "runtime css verbatim True"
    assert_contains "page: deck.js is in the page unchanged" "$PP_FACTS" "runtime js verbatim True"
    assert_contains "page: one script, the runtime" "$PP_FACTS" "scripts 1"
    assert_contains "page: nothing is loaded from the network" "$PP_FACTS" "network loads 0"
    assert_contains "page: both deck fonts are embedded" "$PP_FACTS" "font faces ['D2Coding', 'NanumSquareOTF Bold']"
    assert_contains "page: charts are SVG, the table is a table, pictures are there" "$PP_FACTS" "charts 3 tables 1 pictures 4"
    assert_contains "page: only the http link becomes a link" "$PP_FACTS" "links ['https://aws.amazon.com/bedrock/']"
    assert_contains "page: title from the cover" "$PP_FACTS" "title HTML 덱 변환 검증"
    assert_contains "page: Korean controls for a Korean deck" "$PP_FACTS" "lang ko"
    assert_contains "page: slide title for the list" "$PP_FACTS" "first slide title HTML 덱 변환 검증"
    if "${PP_PY[@]}" -c "import fontTools" >/dev/null 2>&1; then
        assert_contains "page: fonts are WOFF subsets" "$PP_PAGE" 'format("woff")'
        assert_contains "page: a picture with an SVG inside (a deck from before the rule) is the vector SVG" "$PP_FACTS" "svg pictures 1"
        assert_contains "deck_to_html.py: reports the SVG picture" "$PP_OUT" "그림 4(SVG 1)"
        PP_SIZE=$(wc -c < "$PP_HTML")
        [ "$PP_SIZE" -lt 3000000 ] && pass "page: under 3 MB with subset fonts ($PP_SIZE bytes)" || fail "page: under 3 MB with subset fonts" "$PP_SIZE bytes"
    else
        skip "page: WOFF subsets and the vector diagram" "fontTools is not importable; run my-plugins:setup install"
    fi
    assert_contains "page: slide text is HTML text" "$PP_PAGE" "정의 상자와 카드"
    assert_contains "page: markup in slide text is escaped" "$PP_PAGE" "&lt;b&gt;굵게 아님&lt;/b&gt; &amp; 꺾쇠"
    assert_not_contains "page: slide text cannot open a tag" "$PP_PAGE" "<b>굵게 아님</b>"
    assert_contains "page: markup in notes is escaped" "$PP_PAGE" "&lt;/aside&gt;&lt;script&gt;alert(1)&lt;/script&gt; 노트 안의 꺾쇠"
    assert_not_contains "page: a javascript: link is dropped" "$PP_PAGE" "javascript:alert"
    assert_contains "page: the link text of the dropped link stays" "$PP_PAGE" "나쁜 링크"
    assert_contains "page: code keeps its spaces" "$PP_PAGE" "status:   READY"
    assert_contains "page: data labels use the chart's number format" "$PP_PAGE" ">1,280</text>"
    assert_contains "page: doughnut labels are shares of the total, not the raw values" "$PP_PAGE" ">55%</text>"
    assert_not_contains "page: no raw value under a percent format" "$PP_PAGE" ">11000%</text>"
    assert_contains "page: the picture keeps its description" "$PP_PAGE" 'aria-label="요청 흐름 그림"'
    assert_eq "page: the two lists of the two-column card are numbered 1. and 2." "2 2" \
        "$(for pp_n in 1 2; do printf '%s' "$PP_PAGE" | grep -oE "<span class=\"bu [^\"]*\">$pp_n\.</span>" | wc -l | tr -d ' '; done | tr '\n' ' ' | sed 's/ $//')"
    # the diagram drawn from shapes: every object of it is in the page as its own element
    assert_contains "page: a diagram node keeps its text" "$PP_PAGE" "요청 처리"
    assert_contains "page: the decision is a polygon" "$PP_PAGE" '<svg class="geo"'
    assert_contains "page: arrowheads at the end of diagram lines" "$PP_PAGE" 'marker-end="url(#m'
    assert_contains "page: an arrowhead at the start of a two-way arrow" "$PP_PAGE" 'marker-start="url(#m'
    assert_contains "page: a dashed arrow stays dashed" "$PP_PAGE" 'stroke-dasharray="'
    assert_contains "page: the Region boundary is dashed in its color" "$PP_PAGE" "dashed #00A4A6;"
    assert_contains "page: the subnet keeps its 14% tint" "$PP_PAGE" "rgba(0,164,166,0.14)"
    # check_deck.py on the same deck: the one picture named svg: is the only error
    PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/check_deck.py" "$PP_W/deck/fixture.pptx" 2>&1); PP_RC=$?
    assert_eq "check_deck.py: the fixture deck fails on its SVG picture (exit 1)" "1" "$PP_RC"
    assert_contains "check_deck.py: names the SVG picture and how a diagram is made" "$PP_OUT" \
        "ERROR slide 7: picture 'Diagram arch' holds an SVG - draw a diagram from shapes, lines and addIcon() pictures (references/diagrams.md)"
    assert_contains "check_deck.py: the diagram drawn from shapes raises nothing" "$PP_OUT" "9 slides, 1 error(s), 0 warning(s)"

    # without fontTools the page still comes out: whole font files, and the diagram's PNG instead of its SVG
    mkdir -p "$PP_W/nofont/fontTools" && printf 'raise ImportError("shadowed by the test")\n' > "$PP_W/nofont/fontTools/__init__.py"
    PP_OUT=$( (cd "$PP_W/deck" && PYTHONPATH="$PP_W/nofont" "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" fixture.pptx --out sub/nofont.html 2>&1) ); PP_RC=$?
    assert_eq "without fontTools: still converts, into a new folder (exit 0)" "0" "$PP_RC"
    assert_contains "without fontTools: says the fonts are whole files" "$PP_OUT" "글꼴 파일을 통째로 넣었습니다"
    assert_contains "without fontTools: says the diagram is its PNG" "$PP_OUT" "다이어그램을 SVG 대신 PNG로 넣었습니다"
    PP_NOFONT=$(cat "$PP_W/deck/sub/nofont.html" 2>/dev/null)
    assert_contains "without fontTools: the whole OpenType file is embedded" "$PP_NOFONT" 'format("opentype")'
    assert_not_contains "without fontTools: no SVG picture without its fonts" "$PP_NOFONT" "data:image/svg+xml;base64,"

    # the notes can be left out, and then no sentence of them is in the file
    PP_OUT=$( (cd "$PP_W/deck" && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" fixture.pptx --no-notes --out share.html --lang en --title "Shared deck" 2>&1) ); PP_RC=$?
    assert_eq "deck_to_html.py --no-notes (exit 0)" "0" "$PP_RC"
    assert_contains "deck_to_html.py --no-notes: says so" "$PP_OUT" "노트 없음(--no-notes)"
    PP_SHARE=$(cat "$PP_W/deck/share.html" 2>/dev/null)
    assert_not_contains "--no-notes: no notes element" "$PP_SHARE" '<aside class="notes">'
    assert_not_contains "--no-notes: no note sentence" "$PP_SHARE" "표지 노트 첫 문장입니다."
    assert_contains "--no-notes: the slides are still there" "$PP_SHARE" "정의 상자와 카드"
    assert_contains "--lang en: English controls" "$PP_SHARE" '<html lang="en">'
    assert_contains "--title: the page title" "$PP_SHARE" "<title>Shared deck</title>"

    # a deck that never got the template is refused: its chrome would be empty masters
    PP_OUT=$( (cd "$PP_W/deck" && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" fixture_raw.pptx --out raw.html 2>&1) ); PP_RC=$?
    assert_eq "deck_to_html.py: a raw deck fails (exit 1)" "1" "$PP_RC"
    assert_contains "deck_to_html.py: names the missing template step" "$PP_OUT" "템플릿을 적용하기 전 파일입니다"
    [ -e "$PP_W/deck/raw.html" ] && fail "deck_to_html.py: a raw deck writes no page" "raw.html exists" || pass "deck_to_html.py: a raw deck writes no page"
    # without LibreOffice the chrome cannot be drawn: fail and point to setup, never a page without the template
    PP_OUT=$( (cd "$PP_W/deck" && PATH="$PP_W/emptybin" "$(command -v python3)" -X pycache_prefix="$TEST_TMP/pp-pycache" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" fixture.pptx --out notool.html 2>&1) ); PP_RC=$?
    assert_eq "deck_to_html.py: no soffice on PATH fails (exit 1)" "1" "$PP_RC"
    assert_contains "deck_to_html.py: missing tools point to the setup skill" "$PP_OUT" "my-plugins:setup"
    [ -e "$PP_W/deck/notool.html" ] && fail "deck_to_html.py: no page without the template chrome" "notool.html exists" || pass "deck_to_html.py: no page without the template chrome"
    PP_OUT=$( (cd "$PP_W/deck" && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" fixture.pptx --chrome-width 100 2>&1) ); PP_RC=$?
    assert_eq "deck_to_html.py: an unusable --chrome-width fails (exit 1)" "1" "$PP_RC"
else
    skip "aws-ppt-skills HTML deck end to end" "node with pptxgenjs, python-pptx, lxml, Pillow, soffice or pdftoppm not reachable; run my-plugins:setup install"
fi

# --- The example of references/diagrams.md: both helper blocks and the example, built, templated, checked ---
if [ -n "$PP_NODE_PATH" ] && "${PP_PY[@]}" -c "import pptx, lxml" >/dev/null 2>&1; then
    mkdir -p "$PP_W/dg/icons"
    PP_OUT=$("${PP_PYI[@]}" - "$PP_DIR/SKILL.md" "$PP_DIR/references/diagrams.md" "$PP_W/dg" <<'PY' 2>&1
import re, struct, sys, zlib
skill, dg, out = sys.argv[1:]
def one(path, marker):
    hit = [b for b in re.findall(r"```javascript\n(.*?)```", open(path, encoding="utf-8").read(), flags=re.S) if marker in b]
    if len(hit) != 1:
        sys.exit("%s: %d javascript blocks with %r, expected 1" % (path, len(hit), marker))
    return hit[0]
main, helpers = one(skill, "function newSlide("), one(dg, "function addArrow(")
example = one(dg, 'pres.writeFile({ fileName: "diagram_raw.pptx" });')
def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
raw = b"".join(b"\x00" + b"\xff\x99\x00\xff" * 8 for _ in range(8))
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 8, 8, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
refs = sorted(set(re.findall(r'"((?:service|group|resource)/[\w-]+)"', example)))
for ref in refs:
    open("%s/icons/%s.png" % (out, ref.replace("/", "-")), "wb").write(png)
for theme in ("black", "white"):
    src = main.replace('const THEME    = "black";', 'const THEME    = "%s";' % theme)
    if ('const THEME    = "%s";' % theme) not in src:
        sys.exit("helper block: the THEME line was not found")
    open("%s/build_%s.js" % (out, theme), "w", encoding="utf-8").write(
        src + "\n" + helpers + "\n" + example.replace("diagram_raw.pptx", "diagram_%s_raw.pptx" % theme))
# the same deck with a figure pasted as one picture, and with a screenshot the user supplied
black = open(out + "/build_black.js", encoding="utf-8").read()
tail = 'pres.writeFile({ fileName: "diagram_black_raw.pptx" });'
if black.count(tail) != 1:
    sys.exit("example: the writeFile line was not found once")
open(out + "/build_pasted.js", "w", encoding="utf-8").write(black.replace(tail,
    's.addImage({ path: "icons/service-Amazon-Aurora.png", x: 0.42, y: 1.50, w: 9.16, h: 3.00 });\npres.writeFile({ fileName: "pasted_raw.pptx" });'))
open(out + "/build_photo.js", "w", encoding="utf-8").write(black.replace(tail,
    'addPhoto(s, { path: "icons/service-Amazon-Aurora.png", x: 0.42, y: 4.40, w: 1.20, h: 0.60, alt: "콘솔 화면" });\npres.writeFile({ fileName: "photo_raw.pptx" });'))
print("icons %d" % len(refs))
PY
)
    assert_eq "diagram example: an icon file for every icon it names" "icons 10" "$PP_OUT"
    for pp_th in black white; do
        PP_OUT=$( (cd "$PP_W/dg" && NODE_PATH="$PP_NODE_PATH" node "build_$pp_th.js" 2>&1 \
            && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" "diagram_${pp_th}_raw.pptx" --out "diagram_$pp_th.pptx" 2>&1) ); PP_RC=$?
        assert_eq "diagram example ($pp_th): builds and takes the template (exit 0)" "0" "$PP_RC"
        [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | head -5
        [ "$pp_th" = black ] && pp_m=dk1 || pp_m=lt1
        assert_contains "diagram example ($pp_th): both slides on the master of the theme" \
            "$("${PP_PY[@]}" "$PP_W/deck_facts.py" "$PP_REPO/$PP_DIR/scripts/apply_template.py" "$PP_W/dg/diagram_$pp_th.pptx" 2>&1)" \
            "masters ['$pp_m']"
        PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/check_deck.py" "$PP_W/dg/diagram_$pp_th.pptx" 2>&1)
        assert_contains "diagram example ($pp_th): check_deck.py has no errors and no warnings" "$PP_OUT" "2 slides, 0 error(s), 0 warning(s)"
        PP_OUT=$("${PP_PYI[@]}" skills/aws-infographic/scripts/check_editable.py "$PP_W/dg/diagram_$pp_th.pptx" 2>&1); PP_RC=$?
        assert_eq "diagram example ($pp_th): check_editable.py passes (exit 0)" "0" "$PP_RC"
        assert_contains "diagram example ($pp_th): the architecture is lines and icon pictures" \
            "$(printf '%s\n' "$PP_OUT" | grep '^slide 1:')" "선 4, 표 0, 차트 0, 아이콘 9"
        assert_contains "diagram example ($pp_th): the flowchart has one line per arrow segment" \
            "$(printf '%s\n' "$PP_OUT" | grep '^slide 2:')" "선 9, 표 0, 차트 0, 아이콘 1"
        # the template carries SVG artwork of its own, so the slides' links are read, not the file list
        assert_eq "diagram example ($pp_th): no slide links an SVG" "" \
            "$(unzip -p "$PP_W/dg/diagram_$pp_th.pptx" 'ppt/slides/_rels/*.rels' 2>/dev/null | grep -io 'Target="[^"]*\.svg"' | tr '\n' ' ')"
    done
    PP_OUT=$("${PP_PY[@]}" - "$PP_W/dg/diagram_black.pptx" <<'PY' 2>&1
import sys
from pptx import Presentation
A = "{http://schemas.openxmlformats.org/drawingml/2006/main}"
P = "{http://schemas.openxmlformats.org/presentationml/2006/main}"
arch, flow = (s.shapes._spTree for s in Presentation(sys.argv[1]).slides)
def prst(sp):
    g = sp.find(f"{P}spPr/{A}prstGeom")
    return g.get("prst") if g is not None else None
def text(sp):
    return "|".join("".join(t.text or "" for t in p.iter(f"{A}t")) for p in sp.iter(f"{A}p"))
def end(sp, tag):
    el = sp.find(f"{P}spPr/{A}ln/{A}{tag}")
    return el.get("type") if el is not None else None
def dash(sp):
    el = sp.find(f"{P}spPr/{A}ln/{A}prstDash")
    return el.get("val") if el is not None else "solid"
nodes = {text(sp): prst(sp) for sp in flow.iter(f"{P}sp") if prst(sp) in ("roundRect", "diamond")}
print("node %s" % nodes.get("테스트 실행|단위, 통합"))
print("decision %s" % nodes.get("통과 여부"))
lines = [sp for sp in flow.iter(f"{P}sp") if prst(sp) == "line"]
print("flow lines %d heads %d dashed %d" % (len(lines), sum(1 for sp in lines if end(sp, "tailEnd") == "triangle"),
                                         sum(1 for sp in lines if dash(sp) != "solid")))
print("subnet tints %s" % sorted(a.get("val") for a in arch.iter(f"{A}alpha")))
names = [p.find(f"{P}nvPicPr/{P}cNvPr").get("name") for p in arch.iter(f"{P}pic")]
print("pictures %d, all icons %s" % (len(names), all(n.startswith("icon:") for n in names)))
PY
)
    assert_contains "diagram example: a node is one shape that holds its own text" "$PP_OUT" "node roundRect"
    assert_contains "diagram example: a decision is a diamond with its text inside" "$PP_OUT" "decision diamond"
    assert_contains "diagram example: five arrows on nine segments, the three of the way back dashed" "$PP_OUT" "flow lines 9 heads 5 dashed 3"
    assert_contains "diagram example: both subnets carry the 14% tint" "$PP_OUT" "subnet tints ['14000', '14000']"
    assert_contains "diagram example: every picture of the architecture is an icon" "$PP_OUT" "pictures 9, all icons True"
    # a figure pasted as one picture is an error; a screenshot the user supplied passes with its name in a warning
    PP_OUT=$( (cd "$PP_W/dg" && NODE_PATH="$PP_NODE_PATH" node build_pasted.js >/dev/null 2>&1 \
        && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" pasted_raw.pptx --out pasted.pptx >/dev/null 2>&1; \
        "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/check_deck.py" pasted.pptx 2>&1) ); PP_RC=$?
    assert_eq "pasted figure: check_deck.py fails (exit 1)" "1" "$PP_RC"
    assert_contains "pasted figure: named as neither an icon nor a photo" "$PP_OUT" "(12.21 x 4.00 in) is neither an AWS icon (addIcon) nor a user-supplied photo (addPhoto)"
    PP_OUT=$( (cd "$PP_W/dg" && NODE_PATH="$PP_NODE_PATH" node build_photo.js >/dev/null 2>&1 \
        && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" photo_raw.pptx --out photo.pptx >/dev/null 2>&1; \
        "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/check_deck.py" photo.pptx 2>&1) ); PP_RC=$?
    assert_eq "user-supplied picture: check_deck.py passes (exit 0)" "0" "$PP_RC"
    assert_contains "user-supplied picture: fitted into its box and named in a warning" "$PP_OUT" \
        "WARN  slide 2: picture 'photo:service-Amazon-Aurora.png' (0.80 x 0.80 in) - only a screenshot or photo the user supplied"
    PP_OUT=$("${PP_PYI[@]}" skills/aws-infographic/scripts/check_editable.py "$PP_W/dg/photo.pptx" 2>&1); PP_RC=$?
    assert_eq "user-supplied picture: check_editable.py of an infographic deck refuses it (exit 1)" "1" "$PP_RC"
else
    skip "aws-ppt-skills diagram example build" "node with pptxgenjs, python-pptx or lxml not reachable; run my-plugins:setup install"
fi

# --- Pictograms and concept icons on a deck (the fixture pictogram-deck.js behind the SKILL.md helper block): the
# icon of an agenda row, of a card and of a tile is one icon picture each, placed clear of the text ---
for pp_t in "function addIconTiles(s, tiles, opts = {})" "rows = [{ num, title, meta, icon }]" "cards = [{ label, title, body, icon }]" \
            "tiles = [{ png, ref, name, desc }]"; do
    assert_contains "helper block: '$pp_t'" "$PP_BLOCK" "$pp_t"
done
if [ -n "$PP_NODE_PATH" ] && "${PP_PY[@]}" -c "import pptx, lxml" >/dev/null 2>&1; then
    mkdir -p "$PP_W/pg/icons"
    PP_OUT=$("${PP_PYI[@]}" - "$PP_DIR/SKILL.md" "$PP_FIX/pictogram-deck.js" "$PP_W/pg" <<'PY' 2>&1
import re, struct, sys, zlib
skill, content, out = sys.argv[1:]
hit = [b for b in re.findall(r"```javascript\n(.*?)```", open(skill, encoding="utf-8").read(), flags=re.S) if "function newSlide(" in b]
if len(hit) != 1:
    sys.exit("SKILL.md: %d helper blocks, expected 1" % len(hit))
content = open(content, encoding="utf-8").read()
def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
raw = b"".join(b"\x00" + b"\xff\x99\x00\xff" * 8 for _ in range(8))
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 8, 8, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
refs = sorted(set(re.findall(r'icon\("([\w-]+/[\w-]+)"\)', content)))
for ref in refs:
    open("%s/icons/%s.png" % (out, ref.replace("/", "-")), "wb").write(png)
for theme in ("black", "white"):
    src = hit[0].replace('const THEME    = "black";', 'const THEME    = "%s";' % theme)
    if ('const THEME    = "%s";' % theme) not in src:
        sys.exit("helper block: the THEME line was not found")
    open("%s/build_%s.js" % (out, theme), "w", encoding="utf-8").write(
        src + "\n" + content.replace("pictogram_raw.pptx", "pictogram_%s_raw.pptx" % theme))
print("icons %d" % len(refs))
PY
)
    assert_eq "pictogram deck: an icon file for every icon it names" "icons 9" "$PP_OUT"
    for pp_th in black white; do
        PP_OUT=$( (cd "$PP_W/pg" && NODE_PATH="$PP_NODE_PATH" node "build_$pp_th.js" 2>&1 \
            && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" "pictogram_${pp_th}_raw.pptx" --out "pictogram_$pp_th.pptx" 2>&1) ); PP_RC=$?
        assert_eq "pictogram deck ($pp_th): builds and takes the template (exit 0)" "0" "$PP_RC"
        [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | head -5
        assert_contains "pictogram deck ($pp_th): the build names the agenda row without an icon" "$PP_OUT" 'NOTE agenda row "아이콘이 없는 줄": no icon'
        assert_contains "pictogram deck ($pp_th): the build names the card without an icon" "$PP_OUT" 'NOTE card "아이콘이 없는 카드의 긴 제목 두 줄": no icon'
        assert_eq "pictogram deck ($pp_th): two notes, one for each item without an icon" "2" "$(printf '%s\n' "$PP_OUT" | grep -c '^NOTE ')"
        PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/check_deck.py" "$PP_W/pg/pictogram_$pp_th.pptx" 2>&1)
        assert_contains "pictogram deck ($pp_th): check_deck.py has no errors and no warnings" "$PP_OUT" "6 slides, 0 error(s), 0 warning(s)"
        PP_OUT=$("${PP_PYI[@]}" skills/aws-infographic/scripts/check_editable.py "$PP_W/pg/pictogram_$pp_th.pptx" 2>&1); PP_RC=$?
        assert_eq "pictogram deck ($pp_th): check_editable.py passes (exit 0)" "0" "$PP_RC"
        PP_OUT=$("${PP_PY[@]}" - "$PP_W/pg/pictogram_$pp_th.pptx" <<'PY' 2>&1
import sys
from collections import Counter
from pptx import Presentation
from pptx.util import Emu
U = 914400 * 4 / 3          # one design unit of the helper block (10 x 5.625 grid on a 13.333 x 7.5 in slide)
slides = list(Presentation(sys.argv[1]).slides)
def box(sh):
    return (sh.left / U, sh.top / U, (sh.left + sh.width) / U, (sh.top + sh.height) / U)
def parts(slide):
    pics = [sh for sh in slide.shapes if sh.shape_type == 13]
    texts = [sh for sh in slide.shapes if sh.has_text_frame and sh.text_frame.text.strip()]
    cards = [sh for sh in slide.shapes if sh.shape_type == 1 and not (sh.has_text_frame and sh.text_frame.text.strip())
             and sh.width / U > 0.9 and sh.height / U > 0.9]
    return pics, texts, cards
def clear(pics, texts):
    def hit(a, b):
        return a[0] < b[2] - 1e-6 and b[0] < a[2] - 1e-6 and a[1] < b[3] - 1e-6 and b[1] < a[3] - 1e-6
    return not any(hit(box(p), box(t)) for p in pics for t in texts)
def inside(pics, cards):
    def holds(c, p):
        return c[0] - 1e-6 <= p[0] and p[2] <= c[2] + 1e-6 and c[1] - 1e-6 <= p[1] and p[3] <= c[3] + 1e-6
    return all(sum(holds(box(c), box(p)) for c in cards) == 1 for p in pics)
def sizes(pics):
    return sorted({"%.2f" % (p.width / U) for p in pics} | {"%.2f" % (p.height / U) for p in pics})
for label, slide in (("agenda", slides[1]), ("cards", slides[2]), ("tiles", slides[3]), ("wrap", slides[4])):
    pics, texts, cards = parts(slide)
    facts = ["pictures %d" % len(pics), "size %s" % ",".join(sizes(pics)),
             "names %s" % ("icon" if all(p.name.startswith("icon:") for p in pics) else "other"),
             "clear-of-text %s" % clear(pics, texts)]
    if label == "agenda":
        facts.append("right-edge %s" % ",".join(sorted({"%.2f" % box(p)[2] for p in pics})))
    else:
        facts.append("one-card-each %s" % inside(pics, cards))
    if label == "cards":
        mine = [next(c for c in cards if box(c)[0] <= box(p)[0] and box(p)[2] <= box(c)[2] + 1e-6) for p in pics]
        facts.append("corner %s" % ",".join(sorted({"%.2f/%.2f" % (box(c)[2] - box(p)[2], box(p)[1] - box(c)[1]) for p, c in zip(pics, mine)})))
    if label in ("tiles", "wrap"):
        rows = Counter("%.2f" % box(p)[1] for p in pics)
        mine = [next(c for c in cards if box(c)[0] <= box(p)[0] and box(p)[2] <= box(c)[2] + 1e-6 and box(c)[1] <= box(p)[1] <= box(c)[3]) for p in pics]
        centered = all(abs((box(p)[0] + box(p)[2]) - (box(c)[0] + box(c)[2])) < 0.01 for p, c in zip(pics, mine))   # EMU rounding
        kinds = Counter(p.name.split(":", 1)[1].split("/")[0] for p in pics)
        facts += ["rows %s" % ",".join(str(rows[k]) for k in sorted(rows)), "centered %s" % centered,
                  "kinds %s" % ",".join("%s:%d" % kv for kv in sorted(kinds.items()))]
    print(label + ": " + "; ".join(facts))
PY
)
        assert_contains "pictogram deck ($pp_th): an agenda row carries its icon at the right end, clear of the title and the meta text" "$PP_OUT" \
            "agenda: pictures 3; size 0.38; names icon; clear-of-text True; right-edge 9.44"
        assert_contains "pictogram deck ($pp_th): a card carries its icon in the top right corner, clear of label, title and body" "$PP_OUT" \
            "cards: pictures 3; size 0.50; names icon; clear-of-text True; one-card-each True; corner 0.14/0.14"
        assert_contains "pictogram deck ($pp_th): a tile carries its icon centered above the name; six across, then three" "$PP_OUT" \
            "tiles: pictures 9; size 0.60; names icon; clear-of-text True; one-card-each True; rows 6,3; centered True; kinds concept:3,pictogram:5,service:1"
        assert_contains "pictogram deck ($pp_th): eight tiles in one call wrap after the sixth, each icon still in a card of its own" "$PP_OUT" \
            "wrap: pictures 8; size 0.60; names icon; clear-of-text True; one-card-each True; rows 6,2; centered True; kinds concept:2,pictogram:5,service:1"
    done
else
    skip "aws-ppt-skills pictogram deck build" "node with pptxgenjs, python-pptx or lxml not reachable; run my-plugins:setup install"
fi

# --- Design tells (user rule of 2026-12-08): no side accent bar, no side-tab card, no pill badge. The statements of
# SKILL.md, the helpers that used to draw one, and design_tells() of check_deck.py on a deck with one tell per slide ---
PP_RULES=$(printf '%s\n' "$PP_SKILL" | grep -E '^- \*\*(Accent bars on an edge|Pill badges)\*\*: Never\.')
assert_eq "SKILL.md rules: one line on accent bars and one on pill badges, both 'Never'" "2" "$(printf '%s\n' "$PP_RULES" | grep -c .)"
for pp_t in "No colored bar along the left, right or top edge of a card, a row or a callout box (side accent bar)" \
            "no card with a thick colored border on one side only (side-tab card)" \
            "A box is set apart by its fill and one hairline border all around" \
            'the helper names its shape `data:<label>`' \
            "a rounded box whose corner radius is 40% or more of its shorter side" \
            "A label is plain text in the label color" \
            'it is a rectangle with `rectRadius` 0.04" to 0.06"' \
            "A number in a circle (a step marker) is not a badge"; do
    assert_contains "SKILL.md rules: '$pp_t'" "$PP_RULES" "$pp_t"
done
assert_contains "SKILL.md QA checklist: item 23 names the three tells and the checker" "$PP_SKILL" \
    '23. No accent bar on an edge of a card, a row or a box, no side-tab card and no pill badge: `check_deck.py` reports each as an ERROR.'
assert_contains "SKILL.md QA checklist: the cover eyebrow is plain text" "$PP_SKILL" "eyebrow on ONE line as plain text above the title (no chip behind it)"
for pp_t in "Accent bars on an edge of a card, a row or a box: left or right (side accent bar) and top" \
            "Side-tab cards: a card with a thick colored border on one side only" \
            "Pill badges: a status, a tag, a count or an eyebrow in a capsule"; do
    assert_contains "SKILL.md forbidden list: '$pp_t'" "$PP_FORBID" "- ❌ $pp_t"
done
PP_OUT=$("${PP_PYI[@]}" - "$PP_DIR/SKILL.md" "$PP_DIR/scripts/check_deck.py" <<'PY' 2>&1
import re, sys
md = open(sys.argv[1], encoding="utf-8").read()
chk = open(sys.argv[2], encoding="utf-8").read()
hit = [b for b in re.findall(r"```javascript\n(.*?)```", md, flags=re.S) if "function newSlide(" in b]
block = hit[0] if len(hit) == 1 else ""
fn = {m.group(1): m.group(0) for m in re.finditer(r"^function (\w+)\(.*?^}\n", block, flags=re.S | re.M)}
def shapes(name):
    return len(re.findall(r"\baddShape\(", fn.get(name, "")))
print("cover: shapes %d" % shapes("addCoverSlide"))
print("agenda: shapes %d" % shapes("addAgendaSlide"))
print("defbox: shapes %d" % shapes("addDefBox"))
print("budget: data-name %d" % fn.get("addBudgetBars", "").count('objectName: "data:" + r.label'))
radii = sorted({float(v) for v in re.findall(r"rectRadius:\s*([\d.]+)", block)})
print("radii: %s" % ",".join("%.2f" % v for v in radii))
def num(name):
    m = re.search(r"^%s = ([\d.]+)" % name, chk, flags=re.M)
    return m.group(1) if m else "?"
print("checker: pill at %s/100000 of the shorter side, up to %s in high" % (num("PILL_ADJ"), num("PILL_MAX_H")))
print("checker: data bars %s" % ("left alone" if 'name.startswith("data:")' in chk else "not told apart"))
PY
)
assert_contains "helper block: the cover draws no shape (the eyebrow is text, no chip)" "$PP_OUT" "cover: shapes 0"
assert_contains "helper block: an agenda row is one box, no bar on it" "$PP_OUT" "agenda: shapes 1"
assert_contains "helper block: a definition box is one box, no bar on it" "$PP_OUT" "defbox: shapes 1"
assert_contains "helper block: addBudgetBars() names its fill 'data:<label>'" "$PP_OUT" "budget: data-name 1"
assert_contains "helper block: every corner radius is 0.05 or 0.06 in (no capsule)" "$PP_OUT" "radii: 0.05,0.06"
assert_contains "check_deck.py: a pill is the 40% of SKILL.md, on a small box" "$PP_OUT" "checker: pill at 40000/100000 of the shorter side, up to 0.50 in high"
assert_contains "check_deck.py: a shape named data: is a data bar" "$PP_OUT" "checker: data bars left alone"

if [ -n "$PP_NODE_PATH" ] && "${PP_PY[@]}" -c "import pptx, lxml" >/dev/null 2>&1; then
    mkdir -p "$PP_W/dt"
    PP_OUT=$("${PP_PYI[@]}" - "$PP_DIR/SKILL.md" "$PP_FIX/design-tells.js" "$PP_W/dt" <<'PY' 2>&1
import re, sys
skill, content, out = sys.argv[1:]
hit = [b for b in re.findall(r"```javascript\n(.*?)```", open(skill, encoding="utf-8").read(), flags=re.S) if "function newSlide(" in b]
if len(hit) != 1:
    sys.exit("SKILL.md: %d helper blocks, expected 1" % len(hit))
content = open(content, encoding="utf-8").read()
for theme in ("black", "white"):
    src = hit[0].replace('const THEME    = "black";', 'const THEME    = "%s";' % theme)
    if ('const THEME    = "%s";' % theme) not in src:
        sys.exit("helper block: the THEME line was not found")
    open("%s/build_%s.js" % (out, theme), "w", encoding="utf-8").write(
        src + "\n" + content.replace("tells_raw.pptx", "tells_%s_raw.pptx" % theme))
print("written")
PY
)
    assert_eq "design-tell deck: build scripts written for both themes" "written" "$PP_OUT"
    for pp_th in black white; do
        PP_OUT=$( (cd "$PP_W/dt" && NODE_PATH="$PP_NODE_PATH" node "build_$pp_th.js" 2>&1 \
            && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" "tells_${pp_th}_raw.pptx" --out "tells_$pp_th.pptx" 2>&1) ); PP_RC=$?
        assert_eq "design-tell deck ($pp_th): builds and takes the template (exit 0)" "0" "$PP_RC"
        [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | head -5
        PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/check_deck.py" "$PP_W/dt/tells_$pp_th.pptx" 2>&1); PP_RC=$?
        assert_eq "design-tell deck ($pp_th): check_deck.py fails (exit 1)" "1" "$PP_RC"
        assert_contains "design-tell deck ($pp_th): eight errors, one per tell, and no warning" "$PP_OUT" "12 slides, 8 error(s), 0 warning(s)"
        # the cover with its eyebrow, the agenda rows, the definition box, a thin data bar, a number in a circle, a
        # label in a box with a small radius, a thick arrow and a thick dashed line: none of them is a tell
        assert_eq "design-tell deck ($pp_th): the helpers' own slides and the closing slide raise nothing" "" \
            "$(printf '%s\n' "$PP_OUT" | grep -E '^(ERROR|WARN) slide (1|2|3|12):' | head -3)"
        assert_eq "design-tell deck ($pp_th): one error on each of the slides 4 to 11" "4 5 6 7 8 9 10 11" \
            "$(printf '%s\n' "$PP_OUT" | sed -n 's/^ERROR slide \([0-9]*\):.*/\1/p' | tr '\n' ' ' | sed 's/ $//')"
        assert_contains "design-tell deck ($pp_th): a bar on the left edge of a card" "$PP_OUT" \
            "ERROR slide 4: accent bar on the left edge of a box at (1.00, 1.60) in - a card, a row or a callout is set apart by its fill and a hairline border only (side accent bar, side-tab card)"
        assert_contains "design-tell deck ($pp_th): a bar on the right edge of a card" "$PP_OUT" "ERROR slide 5: accent bar on the right edge of a box at (3.94, 1.60) in"
        assert_contains "design-tell deck ($pp_th): a bar on the top edge of a card" "$PP_OUT" "ERROR slide 6: accent bar on the top edge of a box at (1.00, 1.60) in"
        assert_contains "design-tell deck ($pp_th): a thick line on one edge of a card (side-tab card)" "$PP_OUT" "ERROR slide 7: accent bar on the left edge of a box at"
        assert_contains "design-tell deck ($pp_th): a bar beside a title" "$PP_OUT" \
            "ERROR slide 8: accent bar beside the text '막대 옆의 제목' at (0.42, 1.60) in - a title or a text block carries no colored bar at its side"
        assert_contains "design-tell deck ($pp_th): a capsule that holds its label" "$PP_OUT" \
            "ERROR slide 9: pill badge 'NEW' (0.90 x 0.26 in, corner radius 49% of the shorter side) - write the label as plain text, or use a rectRadius of 0.04 to 0.06 in"
        assert_contains "design-tell deck ($pp_th): a capsule with a text box over it" "$PP_OUT" "ERROR slide 10: pill badge 'STATUS' (1.10 x 0.28 in, corner radius 50% of the shorter side)"
        assert_contains "design-tell deck ($pp_th): a capsule under a wider text box that starts inside it" "$PP_OUT" "ERROR slide 11: pill badge 'EYEBROW' (1.30 x 0.28 in, corner radius 50% of the shorter side)"
    done
else
    skip "aws-ppt-skills design-tell deck build" "node with pptxgenjs, python-pptx or lxml not reachable; run my-plugins:setup install"
fi

# --- Lists, line breaks and icons (user rule of 2026-12-13): a list is numbered by PowerPoint, every item is its own
# paragraph on one line, and icons are on by default. The statements of SKILL.md, the helpers on their own, and the
# fixture list-deck.js through apply_template.py, check_deck.py, check_editable.py and deck_to_html.py ---
PP_RULES=$(printf '%s\n' "$PP_SKILL" | sed -n '/^## Core Constraints/,/^## Color Palette/p' | grep -E '^- \*\*(Lists|One item, one line|Icons)\*\*: ')
assert_eq "SKILL.md rules: one line each on lists, on one item per line and on icons" "3" "$(printf '%s\n' "$PP_RULES" | grep -c .)"
for pp_t in '**Lists**: Numbered, never bulleted (user rule of 2026-12-13).' \
            'are a PowerPoint numbered list, `1.` `2.` `3.`' \
            'the number is never typed into the text, and PowerPoint renumbers the list when an item is added or removed' \
            'No `•` bullet, and no dash or symbol typed in front of an item.' \
            'Not a list: a definition and its remark in a title card (`list: false`), the phrases of a definition box, the rows of a table, code.' \
            '**One item, one line**: Every list item is its own paragraph and stays on one line (user rule of 2026-12-13).' \
            'never join two items in one string and never break an item with `\n`' \
            'the list takes the text column of the card, then the whole width of the card, then a smaller size down to the base size' \
            'shorten the item' 'a list item never wraps' 'or split it into two items' \
            'Items can be reordered or removed one at a time; lines that read on from each other cannot, and stay plain lines.' \
            '**Icons**: On by default (user request of 2026-12-13).' \
            'Every Agenda row and every card of a card grid carries one icon for its subject.' \
            'a group that carries none on purpose passes `{ icons: false }`'; do
    assert_contains "SKILL.md rules: '$pp_t'" "$PP_RULES" "$pp_t"
done
assert_contains "SKILL.md QA checklist: item 24 names lists, lines and icons" "$PP_SKILL" \
    '24. Lists are numbered by PowerPoint (no bullet, no marker typed into the text), every item is its own paragraph on one line, and every Agenda row and card carries its icon: `check_deck.py` reports a bulleted list, a typed marker and an item that wraps as a WARN.'
assert_contains "SKILL.md QA checklist: item 24 tells the two wrap warnings apart" "$PP_SKILL" \
    'A second WARN, `list item wraps in the QA picture`, names an item that fits by the advance widths of the font and is too wide only with the space LibreOffice adds where Hangul meets a Latin letter, a digit or a mark.'
for pp_t in 'Bulleted lists (`•`), or a number, a dash or a symbol typed in front of a list item' \
            'A list item that wraps to a second line, or two items on one line'; do
    assert_contains "SKILL.md forbidden list: '$pp_t'" "$PP_FORBID" "- ❌ $pp_t"
done
for pp_t in "function lineW(t, size)" "function numbered(items, size, color)" "function fitList(items, w, inset, size, floor, where)" \
            "function wantIcon(kind, item, opts = {})" "function addCardGrid(s, cards, opts = {})" "const addFourCardGrid = addCardGrid;" \
            "function addAgendaSlide(s, subtitle, rows, opts = {})" 'bullet: { type: "number", style: "arabicPeriod"'; do
    assert_contains "helper block: '$pp_t'" "$PP_BLOCK" "$pp_t"
done
assert_not_contains "helper block: no helper writes a bullet" "$PP_BLOCK" 'code: "2022"'
PP_PICTO=$(printf '%s\n' "$PP_SKILL" | sed -n '/^### Pictograms and concept icons$/,/^## Korean Speaker Script Rules$/p')
for pp_t in '| Card of a card grid | `addCardGrid()` with `icon: { png, ref }` on a card: top right corner, label and title end before it | 0.50 under a two-line title, 0.38 under a one-line title and in a title card |' \
            '| Two-column card | `add2Col()` with `icon: { png, ref }` on a column: right end of the label row, the label ends before it | 0.36 |' \
            '| Agenda row | `addAgendaSlide()` with `icon: { png, ref }` on a row: right end of the row | 0.38 |' \
            '| Numbered row | `addSteps()` of `../aws-infographic/references/ppt-deck.md` with `{ text, icon }` items: right end of the row | 0.48 |'; do
    assert_contains "SKILL.md icon places: '${pp_t:0:60}'" "$PP_PICTO" "$pp_t"
done
PP_CHKDOC=$(sed -n '1,/^"""$/p' "$PP_DIR/scripts/check_deck.py" 2>/dev/null)
for pp_t in "a bulleted list (lists are numbered by PowerPoint)" "a list marker typed into the text" "a numbered item that wraps to a second line" \
            "a numbered item that wraps in the QA picture"; do
    assert_contains "check_deck.py: the header names '$pp_t'" "$PP_CHKDOC" "$pp_t"
done
if [ -n "$PP_NODE_PATH" ] && "${PP_PY[@]}" -c "import pptx, lxml" >/dev/null 2>&1; then
    mkdir -p "$PP_W/ls/icons"
    PP_OUT=$("${PP_PYI[@]}" - "$PP_DIR/SKILL.md" "$PP_FIX/list-deck.js" "$PP_W/ls" <<'PY' 2>&1
import re, struct, sys, zlib
skill, content, out = sys.argv[1:]
hit = [b for b in re.findall(r"```javascript\n(.*?)```", open(skill, encoding="utf-8").read(), flags=re.S) if "function newSlide(" in b]
if len(hit) != 1:
    sys.exit("SKILL.md: %d helper blocks, expected 1" % len(hit))
content = open(content, encoding="utf-8").read()
def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff)
raw = b"".join(b"\x00" + b"\xff\x99\x00\xff" * 8 for _ in range(8))
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 8, 8, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
refs = sorted(set(re.findall(r'icon\("([\w-]+/[\w-]+)"\)', content)))
for ref in refs:
    open("%s/icons/%s.png" % (out, ref.replace("/", "-")), "wb").write(png)
for theme in ("black", "white"):
    src = hit[0].replace('const THEME    = "black";', 'const THEME    = "%s";' % theme)
    if ('const THEME    = "%s";' % theme) not in src:
        sys.exit("helper block: the THEME line was not found")
    open("%s/build_%s.js" % (out, theme), "w", encoding="utf-8").write(src + "\n" + content.replace("list_raw.pptx", "list_%s_raw.pptx" % theme))
# the list helpers on their own: the number, the width of a line, and where fitList() puts a list
open("%s/unit.js" % out, "w", encoding="utf-8").write(hit[0] + r'''
const f = (b) => [b.dx, b.w, b.size].map((v) => v.toFixed(2)).join(" ");
console.log("number " + JSON.stringify(numbered(["가", "나"], 13)[1].options.bullet));
console.log("em " + ["가나다 12 Ab.", "EKS 클러스터 3대", "노드 수, 샤드 배치, 업그레이드 계획", "A→B 3×4"].map((t) => (lineW(t, 12) * 6).toFixed(3)).join(" "));
console.log("mixed " + f(fitList(["노드 수, 샤드 배치, 업그레이드 계획"], 3, 0.14, 11, 11, "unit")));
console.log("column " + f(fitList(["사용량 만큼 지불"], 3, 0.14, 11, 11, "unit")));
console.log("card " + f(fitList(["가속기와 추론 엔진 관리는 서비스 담당"], 3, 0.14, 11, 11, "unit")));
console.log("smaller " + f(fitList(["가속기와 추론 엔진 관리는 서비스 담당"], 3, 0.14, 16, 11, "unit")));
console.log("long " + f(fitList(["짧은 항목", "가속기와 추론 엔진 관리는 서비스에서 모두 담당하는 방식"], 3, 0.14, 11, 11, "unit")));
''')
print("icons %d" % len(refs))
PY
)
    assert_eq "list deck: an icon file for every icon it names" "icons 9" "$PP_OUT"
    PP_OUT=$(cd "$PP_W/ls" && NODE_PATH="$PP_NODE_PATH" node unit.js 2>&1)
    assert_contains "numbered(): PowerPoint numbers the item (1. 2. 3.), with a hanging indent of 1.6 times the size" "$PP_OUT" \
        'number {"type":"number","style":"arabicPeriod","indent":21}'
    # Hangul 0.91 em (NanumSquareOTF Bold, the font the slides name; the bundled _ac stand-in is 0.86), ASCII by its own
    # advance, and 0.25 em wherever Hangul meets a Latin letter, a digit or a mark (measured in the LibreOffice PDF:
    # 6.258 em for the first line). An arrow between two Latin letters adds none.
    assert_contains "lineW(): the width of a line from the advance widths of the deck font and the space the renderer adds" "$PP_OUT" \
        "em 6.263 8.279 15.578 4.598"
    assert_contains "fitList(): an item that mixes Hangul with marks needs the card width once that space is counted" "$PP_OUT" \
        "mixed 0.00 3.00 11.00"
    assert_contains "fitList(): a short list stays in the text column of the card" "$PP_OUT" "column 0.14 2.72 11.00"
    assert_contains "fitList(): a longer item takes the whole width of the card" "$PP_OUT" "card 0.00 3.00 11.00"
    assert_contains "fitList(): then the size goes down, no further than the base size" "$PP_OUT" "smaller 0.00 3.00 11.50"
    assert_contains "fitList(): an item that still wraps keeps the base size" "$PP_OUT" "long 0.00 3.00 11.00"
    assert_contains "fitList(): and the build names the item to shorten" "$PP_OUT" \
        'WARN unit: a list item does not fit on one line, shorten it: "가속기와 추론 엔진 관리는 서비스에서 모두 담당하는 방식"'
    assert_eq "fitList(): one warning, for the one list that does not fit" "1" "$(printf '%s\n' "$PP_OUT" | grep -c '^WARN ')"
    PP_OUT=$("${PP_PY[@]}" - "$PP_DIR/SKILL.md" "$PP_DIR/scripts/check_deck.py" <<'PY' 2>&1
import importlib.util, re, sys
skill, checker = sys.argv[1:]
js = re.search(r"const ASCII_W = \[([\d,\s]+)\];", open(skill, encoding="utf-8").read())
py = re.search(r"^ASCII_W = \(([\d,\s]+)\)", open(checker, encoding="utf-8").read(), flags=re.M)
a = [int(v) for v in js.group(1).split(",") if v.strip()] if js else []
b = [int(v) for v in py.group(1).split(",") if v.strip()] if py else []
print("tables %d %d equal %s; space %s, zero %s, W %s" % (len(a), len(b), bool(a) and a == b, a[:1], a[16:17], a[55:56]))
spec = importlib.util.spec_from_file_location("check_deck", checker)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
print("em " + " ".join("%.3f" % mod._line_em(t) for t in ("가나다 12 Ab.", "EKS 클러스터 3대", "노드 수, 샤드 배치, 업그레이드 계획", "A→B 3×4")))
print("bare " + " ".join("%.3f" % mod._line_em(t, False) for t in ("가나다 12 Ab.", "EKS 클러스터 3대", "노드 수, 샤드 배치, 업그레이드 계획", "A→B 3×4")))
PY
)
    assert_contains "lineW() and check_deck.py hold the same 95 ASCII advance widths" "$PP_OUT" \
        "tables 95 95 equal True; space [250], zero [610], W [975]"
    assert_contains "check_deck.py: _line_em() gives the widths of lineW()" "$PP_OUT" "em 6.263 8.279 15.578 4.598"
    assert_contains "check_deck.py: and the widths of the font alone, without the space the renderer adds" "$PP_OUT" "bare 6.013 7.529 14.578 4.598"
    for pp_th in black white; do
        PP_OUT=$( (cd "$PP_W/ls" && NODE_PATH="$PP_NODE_PATH" node "build_$pp_th.js" 2>&1 \
            && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/apply_template.py" "list_${pp_th}_raw.pptx" --out "list_$pp_th.pptx" 2>&1) ); PP_RC=$?
        assert_eq "list deck ($pp_th): builds and takes the template (exit 0)" "0" "$PP_RC"
        [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | head -5
        assert_contains "list deck ($pp_th): the build names the item that does not fit on one line" "$PP_OUT" \
            'WARN addCardGrid: a list item does not fit on one line, shorten it: "응답이 늦어지는 구간을 찾기 위한'
        assert_not_contains "list deck ($pp_th): every row and card has its icon, or its grid says it carries none" "$PP_OUT" "NOTE "
        PP_OUT=$("${PP_PY[@]}" "$PP_DIR/scripts/check_deck.py" "$PP_W/ls/list_$pp_th.pptx" 2>&1); PP_RC=$?
        assert_eq "list deck ($pp_th): check_deck.py passes with warnings (exit 0)" "0" "$PP_RC"
        assert_contains "list deck ($pp_th): four warnings, none of them on a slide the helpers made alone" "$PP_OUT" "8 slides, 0 error(s), 4 warning(s)"
        assert_eq "list deck ($pp_th): the four warnings are on slide 7" "7 7 7 7" \
            "$(printf '%s\n' "$PP_OUT" | sed -n 's/^WARN  slide \([0-9]*\):.*/\1/p' | tr '\n' ' ' | sed 's/ $//')"
        assert_contains "list deck ($pp_th): a bulleted list" "$PP_OUT" \
            "WARN  slide 7: bulleted list ('글머리 기호 첫 항목') - a list is numbered by PowerPoint: numbered(), add2Col(), addCardGrid()"
        assert_contains "list deck ($pp_th): numbers typed into the text" "$PP_OUT" \
            "WARN  slide 7: list marker typed into the text ('1. 손으로 쓴 첫 번호') - let PowerPoint number the list: numbered()"
        assert_contains "list deck ($pp_th): a numbered item that wraps" "$PP_OUT" \
            "WARN  slide 7: list item wraps to a second line ('응답이 늦어지는 구간을 찾기') - one item, one line: shorten it, or let fitList() place the list"
        assert_contains "list deck ($pp_th): a numbered item that fits by the widths of the font and wraps with the space LibreOffice adds" "$PP_OUT" \
            "WARN  slide 7: list item wraps in the QA picture ('수집, 색인, 질의, 권한,') - it fits by the advance widths of the font; LibreOffice adds space where Hangul meets a Latin letter, a digit or a mark: check the slide in PowerPoint before shortening it"
        PP_OUT=$("${PP_PYI[@]}" skills/aws-infographic/scripts/check_editable.py "$PP_W/ls/list_$pp_th.pptx" 2>&1); PP_RC=$?
        assert_eq "list deck ($pp_th): check_editable.py passes (exit 0)" "0" "$PP_RC"
        PP_OUT=$("${PP_PY[@]}" - "$PP_W/ls/list_$pp_th.pptx" <<'PY' 2>&1
import sys
from pptx import Presentation
A = "{http://schemas.openxmlformats.org/drawingml/2006/main}"
U = 914400 * 4 / 3          # one design unit of the helper block (10 x 5.625 grid on a 13.333 x 7.5 in slide)
slides = list(Presentation(sys.argv[1]).slides)
def box(sh):
    return (sh.left / U, sh.top / U, (sh.left + sh.width) / U, (sh.top + sh.height) / U)
def text(el):
    return "".join(t.text or "" for t in el.iter(A + "t")).strip()
def holder(cards, b):       # the card that holds the middle of a box
    mx, my = (b[0] + b[2]) / 2, (b[1] + b[3]) / 2
    return next(c for c in cards if box(c)[0] <= mx <= box(c)[2] and box(c)[1] <= my <= box(c)[3])
def hit(a, b):
    return a[0] < b[2] - 1e-6 and b[0] < a[2] - 1e-6 and a[1] < b[3] - 1e-6 and b[1] < a[3] - 1e-6
for label, slide in (("column", slides[2]), ("card", slides[3]), ("title", slides[4]), ("twocol", slides[5])):
    pics = [sh for sh in slide.shapes if sh.shape_type == 13]
    texts = [sh for sh in slide.shapes if sh.has_text_frame and sh.text_frame.text.strip()]
    cards = [sh for sh in slide.shapes if sh.shape_type == 1 and not (sh.has_text_frame and sh.text_frame.text.strip())
             and sh.width / U > 0.9 and sh.height / U > 0.9]
    lists, marks, sizes, plain = [], [], set(), []
    for sh in texts:
        paras = [p for p in sh.text_frame._txBody.iter(A + "p") if text(p)]
        nums = [p for p in paras if p.find(A + "pPr") is not None and p.find(A + "pPr").find(A + "buAutoNum") is not None]
        if not nums:
            if box(sh)[1] > 1.45:      # below the slide header: titles, labels and plain lines
                plain.append(len(paras))
            continue
        lists.append((sh, len(paras), len(nums)))
        for p in nums:
            ppr, rpr = p.find(A + "pPr"), p.find(A + "r").find(A + "rPr")
            clr, font = ppr.find(A + "buClr/" + A + "srgbClr"), ppr.find(A + "buFont")
            marks.append(clr is not None and clr.get("val") == rpr.find(A + "solidFill/" + A + "srgbClr").get("val")
                         and font is not None and font.get("typeface") == rpr.find(A + "latin").get("typeface") == "NanumSquareOTF Bold")
            sizes.add(int(rpr.get("sz")) // 100)
    insets = sorted({"%.2f/%.2f" % (abs(box(sh)[0] - box(holder(cards, box(sh)))[0]), abs(box(holder(cards, box(sh)))[2] - box(sh)[2])) for sh, _, _ in lists})
    corners = sorted({"%.2f/%.2f" % (box(holder(cards, box(p)))[2] - box(p)[2], box(p)[1] - box(holder(cards, box(p)))[1]) for p in pics})
    facts = ["numbered %d in %d boxes" % (sum(n for _, _, n in lists), len(lists)),
             "every paragraph of a list numbered %s" % all(a == n for _, a, n in lists),
             "bullets %d" % sum(1 for _ in slide.shapes._spTree.iter(A + "buChar")),
             "inset %s" % (",".join(insets) or "-"),
             "number in the color and font of its text %s" % (all(marks) if marks else "-"),
             "size %s" % (",".join(str(v) for v in sorted(sizes)) or "-"),
             "plain paragraphs %s" % ",".join(str(v) for v in sorted(plain)),
             "icons %d of %s at %s" % (len(pics), ",".join(sorted({"%.2f" % (p.width / U) for p in pics})), ",".join(corners)),
             "clear-of-text %s" % (not any(hit(box(p), box(t)) for p in pics for t in texts))]
    if label == "twocol":       # the label of a column ends 0.08 before its icon
        gaps = sorted({"%.2f" % (box(p)[0] - max(box(t)[2] for t in texts if abs(box(t)[1] - box(p)[1]) < 0.01 and box(t)[0] < box(p)[0])) for p in pics})
        facts.append("label-to-icon %s" % ",".join(gaps))
    print(label + ": " + "; ".join(facts))
PY
)
        assert_contains "list deck ($pp_th): a card list is numbered by PowerPoint and stays in the text column; the icon in the corner" "$PP_OUT" \
            "column: numbered 9 in 3 boxes; every paragraph of a list numbered True; bullets 0; inset 0.14/0.14; number in the color and font of its text True; size 15; plain paragraphs 1,1,1,1,1,1; icons 3 of 0.38 at 0.14/0.14; clear-of-text True"
        assert_contains "list deck ($pp_th): one long item gives the list of every card the whole card width" "$PP_OUT" \
            "card: numbered 9 in 3 boxes; every paragraph of a list numbered True; bullets 0; inset 0.00/0.00; number in the color and font of its text True; size 15; plain paragraphs 1,1,1,1,1,1; icons 3 of 0.38 at 0.14/0.14; clear-of-text True"
        assert_contains "list deck ($pp_th): a title card keeps two plain lines, one phrase each; the icon beside the title" "$PP_OUT" \
            "title: numbered 0 in 0 boxes; every paragraph of a list numbered True; bullets 0; inset -; number in the color and font of its text -; size -; plain paragraphs 1,1,1,2,2,2; icons 3 of 0.38 at 0.14/0.06; clear-of-text True"
        assert_contains "list deck ($pp_th): a two-column card is a numbered list under a label with its icon at the right end" "$PP_OUT" \
            "twocol: numbered 6 in 2 boxes; every paragraph of a list numbered True; bullets 0; inset 0.16/0.16; number in the color and font of its text True; size 17; plain paragraphs 1,1; icons 2 of 0.36 at 0.16/0.08; clear-of-text True; label-to-icon 0.08"
    done
    if "${PP_PY[@]}" -c "import PIL" >/dev/null 2>&1 && command -v soffice >/dev/null 2>&1 && command -v pdftoppm >/dev/null 2>&1; then
        PP_OUT=$( (cd "$PP_W/ls" && "${PP_PY[@]}" "$PP_REPO/$PP_DIR/scripts/deck_to_html.py" list_black.pptx 2>&1) ); PP_RC=$?
        assert_eq "list deck: deck_to_html.py converts it (exit 0)" "0" "$PP_RC"
        PP_LIST=$(cat "$PP_W/ls/list_black.html" 2>/dev/null)
        assert_eq "list page: every numbered item shows its number (9 + 9 + 6 and the 4 of slide 7)" "28" \
            "$(printf '%s' "$PP_LIST" | grep -oE '<span class="bu [^"]*">[0-9]+\.</span>' | wc -l | tr -d ' ')"
        assert_eq "list page: a list of three counts 1. 2. 3., and each list starts again at 1." "10 10 8" \
            "$(for pp_n in 1 2 3; do printf '%s' "$PP_LIST" | grep -oE "<span class=\"bu [^\"]*\">$pp_n\.</span>" | wc -l | tr -d ' '; done | tr '\n' ' ' | sed 's/ $//')"
        assert_eq "list page: a bullet is still shown as it is" "2" "$(printf '%s' "$PP_LIST" | grep -oE '<span class="bu [^"]*">•</span>' | wc -l | tr -d ' ')"
    else
        skip "aws-ppt-skills list deck as an HTML page" "Pillow, soffice or pdftoppm not reachable; run my-plugins:setup install"
    fi
else
    skip "aws-ppt-skills list deck build" "node with pptxgenjs, python-pptx or lxml not reachable; run my-plugins:setup install"
fi

# --- The same rule in the other deck skill, in the deck of an infographic and in the page of the HTML deck ---
PP_CONS=$(cat skills/consulting-ppt-white-ppt/SKILL.md 2>/dev/null)
assert_contains "consulting-ppt-white-ppt: HARD RULE 9 names the three tells" "$PP_CONS" "9. **No accent bar on an edge, no side-tab card, no pill badge.**"
assert_contains "consulting-ppt-white-ppt: the rule gives the measure of a pill" "$(printf '%s\n' "$PP_CONS" | tr '\n' ' ' | tr -s ' ')" \
    "never in a capsule whose corner radius is 40% or more of its shorter side (pill badge)"
assert_contains "consulting-ppt-white-ppt: header() is described without the bar" "$PP_CONS" '`header()` (title and top-right chapter tag, no accent bar beside the title)'
assert_not_contains "consulting-ppt-white-ppt: no accent bar beside each title in the description" "$PP_CONS" "a short accent bar beside each title"
PP_OUT=$("${PP_PYI[@]}" - skills/consulting-ppt-white-ppt/lib/consult_helpers.js <<'PY' 2>&1
import re, sys
js = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"^  function header\(.*?^  }\n", js, flags=re.S | re.M)
body = m.group(0) if m else ""
before_tag = body.split("if (chNum)")[0]
print("header: shapes before the chapter tag %d" % len(re.findall(r"\baddShape\(", before_tag)))
print("header: title starts at the left edge %s" % ("s.addText(title, { x: IX," in before_tag))
print("header: found %s" % bool(m))
PY
)
assert_contains "consult_helpers.js: header() is read" "$PP_OUT" "header: found True"
assert_contains "consult_helpers.js: header() draws no shape beside the title" "$PP_OUT" "header: shapes before the chapter tag 0"
assert_contains "consult_helpers.js: the title starts at the left edge of the content" "$PP_OUT" "header: title starts at the left edge True"
PP_OUT=$(grep '^| 칩, 태그, 알약 |' skills/aws-infographic/references/ppt-deck.md)
assert_contains "ppt-deck.md: a chip of an infographic becomes plain text on a deck" "$PP_OUT" "글자만 쓰는 텍스트 상자"
assert_contains "ppt-deck.md: no pill badge and no bar on one edge of a box" "$PP_OUT" "알약 모양 배지(모서리 반경이 짧은 변의 40% 이상인 상자에 든 이름표)를 넣지 않고, 상자 한쪽 변의 색 막대도 넣지 않는다"
assert_not_contains "ppt-deck.md: no radius of half the height any more" "$PP_OUT" "높이의 절반"
# a label of the page (the number on a thumbnail) is no capsule; the bar and its buttons are controls and keep their shape
assert_contains "deck.css: the number on a thumbnail sits in a box with a small radius" "$(printf '%s\n' "$PP_CSS" | grep '^\.thumb \.no ')" "border-radius: 4px;"
assert_contains "deck.css: a button of the control bar keeps its capsule" "$(printf '%s\n' "$PP_CSS" | grep '^#bar button {')" "border-radius: 999px;"
assert_eq "deck.css: the control bar and its buttons are the only capsules" "2" "$(printf '%s\n' "$PP_CSS" | grep -c 'border-radius: 999px')"
assert_eq "deck.css: no rule draws a border on one side only" "0" "$(printf '%s\n' "$PP_CSS" | grep -cE 'border-(left|right|top)(-width)?:')"

# --- In a browser: every slide is shown, the keys work, the presenter window follows (offline: cached Playwright only) ---
if [ -f "$PP_HTML" ] && command -v uv >/dev/null 2>&1 \
   && (cd "$TEST_TMP" && UV_OFFLINE=1 uv run --quiet --no-project --with playwright==1.64.1 python -c 'import playwright') >/dev/null 2>&1; then
    PP_OUT=$(cd "$PP_W/deck" && UV_OFFLINE=1 uv run --quiet --no-project --with playwright==1.64.1 python -B \
             "$PP_REPO/$PP_DIR/scripts/preview_html_deck.py" fixture.html --out-dir "$PP_W/shots" 2>&1); PP_RC=$?
    if printf '%s' "$PP_OUT" | grep -qE "Executable doesn't exist|BrowserType.launch|playwright install"; then
        skip "preview_html_deck.py in a browser" "Playwright has no usable Chromium here; run my-plugins:setup install"
    else
        assert_eq "preview_html_deck.py: the fixture page passes (exit 0)" "0" "$PP_RC"
        [ "$PP_RC" -eq 0 ] || echo "    $PP_OUT" | grep -v '\.png$' | head -5
        assert_eq "preview_html_deck.py: one picture per slide" "9" "$(find "$PP_W/shots" -name 'fixture-[0-9][0-9].png' | wc -l | tr -d ' ')"
        assert_file_exists "preview_html_deck.py: the slide list picture" "$PP_W/shots/fixture-list.png"
        assert_file_exists "preview_html_deck.py: the presenter view picture" "$PP_W/shots/fixture-presenter.png"
        # a page whose script is broken must not pass
        sed 's/function go(i, fromPeer) {/function go(i, fromPeer) { return;/' "$PP_HTML" > "$PP_W/deck/stuck.html"
        PP_OUT=$(cd "$PP_W/deck" && UV_OFFLINE=1 uv run --quiet --no-project --with playwright==1.64.1 python -B \
                 "$PP_REPO/$PP_DIR/scripts/preview_html_deck.py" stuck.html --out-dir "$PP_W/shots-stuck" 2>&1); PP_RC=$?
        assert_eq "preview_html_deck.py: a deck that does not move fails (exit 1)" "1" "$PP_RC"
        assert_contains "preview_html_deck.py: says which key did nothing" "$PP_OUT" "WARN the → key did not move to slide 2"
        assert_contains "preview_html_deck.py: says which slide never showed" "$PP_OUT" "WARN slide 1 did not show when the address asked for it"
        assert_not_contains "preview_html_deck.py: a stuck deck is reported, not a traceback" "$PP_OUT" "Traceback"
    fi
else
    skip "preview_html_deck.py in a browser" "no converted page, or uv with a cached Playwright 1.64.1 is not available (tests stay offline)"
fi

# --- The new dependency goes through setup, and the README says what the skill delivers ---
assert_eq "setup.sh: fonttools in the check list and in the install list" "2" "$(grep -c 'fontTools:fonttools' skills/setup/scripts/setup.sh)"
assert_contains "setup SKILL.md: fonttools in the install table" "$(grep '^| ' skills/setup/SKILL.md)" "python-pptx, lxml, Pillow, cairosvg, fonttools"
PP_README_EN=$(sed -n '/<a id="english"><\/a>/,/<a id="korean"><\/a>/p' README.md)
PP_README_KO=$(sed -n '/<a id="korean"><\/a>/,$p' README.md)
assert_contains "README (English): fonttools among the dependencies" "$PP_README_EN" "Pillow, cairosvg, fonttools"
assert_contains "README (Korean): fonttools among the dependencies" "$PP_README_KO" "Pillow, cairosvg, fonttools"
assert_contains "README (English): the aws-ppt-skills row names the HTML deck" "$(printf '%s\n' "$PP_README_EN" | grep '^| `/my-plugins:aws-ppt-skills`')" "one HTML file presented in a browser"
assert_contains "README (Korean): the aws-ppt-skills row names the HTML deck" "$(printf '%s\n' "$PP_README_KO" | grep '^| `/my-plugins:aws-ppt-skills`')" "브라우저에서 발표하는 HTML 한 파일"
assert_file_exists "ADR-007 records the conversion decision" "docs/decisions/ADR-007-html-deck-converted-from-pptx.md"
assert_file_exists "ADR-012 records the drawing rule" "docs/decisions/ADR-012-deck-diagrams-drawn-from-shapes.md"
assert_contains "README (English): the aws-ppt-skills row names the drawing rule" "$(printf '%s\n' "$PP_README_EN" | grep '^| `/my-plugins:aws-ppt-skills`')" "Diagrams are drawn from editable shapes and AWS icons, never pasted as a picture"
assert_contains "README (Korean): the aws-ppt-skills row names the drawing rule" "$(printf '%s\n' "$PP_README_KO" | grep '^| `/my-plugins:aws-ppt-skills`')" "다이어그램은 그림으로 넣지 않고 편집 가능한 도형과 AWS 아이콘으로 그림"

assert_eq "aws-ppt-skills: nothing written into the skill folder" "" \
    "$(find "$PP_DIR" \( -name __pycache__ -o -newer "$PP_W/before" \) -print 2>/dev/null | tr '\n' ' ')"
