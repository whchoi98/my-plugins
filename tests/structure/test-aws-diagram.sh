#!/bin/bash
# aws-diagram: the icon bundle (set counts, the light and dark sets hold the same names, only plain SVG in it);
# build_bundle.py on bundles and sources made in $TEST_TMP (it lists without an option, only adds official icons,
# writes the four kit sets, refuses a bad source and then writes nothing); find_icon.py (--set, official icons first,
# the -dark sets left out); embed.py (--bold); and the rule "a service takes its official icon, what is not a service
# takes a pictogram or a concept icon" in every skill that draws (sourced by tests/run-all.sh).
# Nothing is written into skills/: the shipped bundle has the same hash at the end.

DG_DIR=skills/aws-diagram
DG_BUNDLE="$DG_DIR/assets/icons.json"
DG_PY=(python3 -I -X pycache_prefix="$TEST_TMP/dgm-pycache")   # standard library only
DG_W="$TEST_TMP/dgm"
mkdir -p "$DG_W"
DG_HASH=$(sha256sum "$DG_BUNDLE" 2>/dev/null | cut -d' ' -f1)
DG_SVG='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><path d="M10 10h180" style="fill:none;stroke:#232f3e;stroke-width:2px"/></svg>'
DG_SVG_WHITE=${DG_SVG//#232f3e/#fff}

for dg_f in SKILL.md references/diagram_guide.md scripts/find_icon.py scripts/embed.py scripts/build_bundle.py assets/icons.json; do
    assert_file_exists "aws-diagram: $dg_f" "$DG_DIR/$dg_f"
done

# --- The bundle ---
DG_FACTS=$("${DG_PY[@]}" - "$DG_BUNDLE" <<'PY' 2>&1
import json, re, sys
sets = json.load(open(sys.argv[1], encoding="utf-8"))["sets"]
kit = ("pictogram", "pictogram-dark", "concept", "concept-dark")
themes = ("analytics", "energy", "genomics", "healthcare", "iot", "life-sciences", "machine-learning", "migration",
          "public-sector", "storage", "travel")
unsafe = re.compile(r"<script|<foreignObject|<image|<iframe|<!ENTITY|javascript:|\son[a-z]+\s*=|"
                    r"""href\s*=\s*["'](?!#)|url\(\s*["']?(?!#)""", re.I)
name = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*\Z")
print("counts=" + " ".join(f"{k}:{len(v)}" for k, v in sets.items()))
print("total=%d" % sum(len(v) for v in sets.values()))
for light in ("pictogram", "concept"):
    a, b = sets.get(light, {}), sets.get(light + "-dark", {})
    print(f"{light}-names-differ=%d" % len(set(a) ^ set(b)))
    print(f"{light}-same-drawing=%d" % sum(1 for n in a if n in b and a[n]["data"] == b[n]["data"]))
print("kit-not-svg=%d" % sum(1 for s in kit for e in sets.get(s, {}).values() if e["type"] != "svg"))
print("kit-bad-name=%d" % sum(1 for s in kit for n in sets.get(s, {}) if not name.match(n)))
print("unsafe=%d" % sum(1 for v in sets.values() for e in v.values() if e["type"] == "svg" and unsafe.search(e["data"])))
concept = sets.get("concept", {})
print("concept-no-theme=%d" % sum(1 for n in concept if not n.startswith(tuple(t + "-" for t in themes))))
print("themes-in-use=%d" % sum(1 for t in themes if any(n.startswith(t + "-") for n in concept)))
new = ("Amazon-Bedrock-AgentCore", "Amazon-Quick", "Amazon-WorkSpaces", "AWS-DevOps-Agent", "AWS-Security-Agent",
       "AWS-FinOps-Agent", "AWS-Elemental-Inference", "AWS-Interconnect", "AWS-Partner-Central", "AWS-RTB-Fabric",
       "AWS-Sustainability")
print("new-service-missing=" + ",".join(n for n in new if n not in sets.get("service", {})))
kept = ("service/AWS-Lambda", "service/Amazon-EC2", "resource/User", "resource/Users", "resource/Internet",
        "group/AWS-Cloud_32", "group/Virtual-private-cloud-VPC_32", "agentcore-dark/Runtime", "agentcore-extra/Bedrock")
print("kept-missing=" + ",".join(r for r in kept if r.split("/")[1] not in sets.get(r.split("/")[0], {})))
PY
)
dg_fact() { printf '%s\n' "$DG_FACTS" | sed -n "s/^$1=//p"; }
assert_eq "aws-diagram bundle: the sets and their sizes" \
    "service:318 resource:466 group:15 category:25 agentcore-dark:11 agentcore-light:11 agentcore-extra:1 pictogram:227 pictogram-dark:227 concept:159 concept-dark:159" \
    "$(dg_fact counts)"
assert_eq "aws-diagram bundle: 1,619 icons" "1619" "$(dg_fact total)"
for dg_s in pictogram concept; do
    assert_eq "aws-diagram bundle: $dg_s and $dg_s-dark hold the same names" "0" "$(dg_fact "$dg_s-names-differ")"
    assert_eq "aws-diagram bundle: no $dg_s-dark icon is the drawing of the light set" "0" "$(dg_fact "$dg_s-same-drawing")"
done
assert_eq "aws-diagram bundle: pictograms and concept icons are SVG" "0" "$(dg_fact kit-not-svg)"
assert_eq "aws-diagram bundle: their names are lower case with hyphens" "0" "$(dg_fact kit-bad-name)"
assert_eq "aws-diagram bundle: no SVG holds a script, an external reference or an embedded image" "0" "$(dg_fact unsafe)"
assert_eq "aws-diagram bundle: every concept icon is named <theme>-<name>" "0" "$(dg_fact concept-no-theme)"
assert_eq "aws-diagram bundle: 11 themes of concept icons" "11" "$(dg_fact themes-in-use)"
assert_eq "aws-diagram bundle: the 11 services of release 07312026 are in it" "" "$(dg_fact new-service-missing)"
assert_eq "aws-diagram bundle: icons that figures already refer to are still there" "" "$(dg_fact kept-missing)"

# --- build_bundle.py: without an option it lists and writes nothing ---
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/build_bundle.py" 2>&1); DG_RC=$?
assert_eq "build_bundle.py: no option exits 0" "0" "$DG_RC"
assert_contains "build_bundle.py: no option lists the sets" "$DG_OUT" "  pictogram-dark: 227"
assert_contains "build_bundle.py: no option says that nothing is written" "$DG_OUT" "Nothing written: pass --official or --kit"
printf '%s\n' '{"version": 1, "sets": {"service": {"Amazon-EC2": {"type": "svg", "data": "<svg>kept</svg>"}}}}' > "$DG_W/list.json"
DG_STAT=$(stat -c '%i %s' "$DG_W/list.json"; sha256sum "$DG_W/list.json" | cut -d' ' -f1)
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/build_bundle.py" --bundle "$DG_W/list.json" 2>&1)
assert_contains "build_bundle.py: no option reads the bundle named by --bundle" "$DG_OUT" "  service: 1"
assert_eq "build_bundle.py: no option leaves the file as it was (same file, same bytes)" "$DG_STAT" \
    "$(stat -c '%i %s' "$DG_W/list.json"; sha256sum "$DG_W/list.json" | cut -d' ' -f1)"

# --- build_bundle.py --official: the shipped bundle already holds the release that ships in aws-diagram-design ---
cp "$DG_BUNDLE" "$DG_W/shipped.json"   # a copy: a writing mode is never given the shipped file
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/build_bundle.py" --bundle "$DG_W/shipped.json" --official --out "$DG_W/official.json" 2>&1); DG_RC=$?
assert_eq "build_bundle.py --official: exit 0 on the shipped bundle" "0" "$DG_RC"
assert_contains "build_bundle.py --official: no service icon left to add" "$DG_OUT" "  service: +0"
assert_contains "build_bundle.py --official: no resource icon left to add" "$DG_OUT" "  resource: +0"
assert_eq "build_bundle.py --official: the written bundle equals the shipped one" "same" \
    "$("${DG_PY[@]}" -c 'import json,sys; a,b=(json.load(open(p,encoding="utf-8")) for p in sys.argv[1:3]); print("same" if a==b else "differ")' "$DG_BUNDLE" "$DG_W/official.json" 2>&1)"

# --- build_bundle.py --official on a small bundle: only missing names are added ---
mkdir -p "$DG_W/rel/Arch_Compute/48" "$DG_W/rel/Arch_Compute/64" "$DG_W/rel/Res_General/Res_48_Light" "$DG_W/rel/Res_General/Res_48_Dark"
printf '%s\n' '{"version": 1, "sets": {"service": {"Amazon-EC2": {"type": "svg", "data": "<svg>kept</svg>"}}, "group": {"AWS-Cloud_32": {"type": "svg", "data": "<svg>group</svg>"}}}}' > "$DG_W/small.json"
printf '%s' "${DG_SVG/M10 10/M1 1}" > "$DG_W/rel/Arch_Compute/48/Arch_Amazon-EC2_48.svg"
printf '%s' "${DG_SVG/M10 10/M48 48}" > "$DG_W/rel/Arch_Compute/48/Arch_Amazon-New_48.svg"
printf '%s' "${DG_SVG/M10 10/M64 64}" > "$DG_W/rel/Arch_Compute/64/Arch_Amazon-New_64.svg"
printf '%s' "$DG_SVG" > "$DG_W/rel/Arch_Compute/48/Arch_AWS-Backup-&-Restore_48.svg"
printf '%s' "$DG_SVG" > "$DG_W/rel/Res_General/Res_48_Light/Res_Thing_48_Light.svg"
printf '%s' "$DG_SVG_WHITE" > "$DG_W/rel/Res_General/Res_48_Dark/Res_Thing_48_Dark.svg"
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/build_bundle.py" --bundle "$DG_W/small.json" --official "$DG_W/rel" 2>&1); DG_RC=$?
assert_eq "build_bundle.py --official: exit 0 on a small bundle" "0" "$DG_RC"
DG_SMALL=$("${DG_PY[@]}" - "$DG_W/small.json" <<'PY' 2>&1
import json, sys
s = json.load(open(sys.argv[1], encoding="utf-8"))["sets"]
print("service=" + " ".join(s["service"]))
print("resource=" + " ".join(s.get("resource", {})))
print("ec2=" + s["service"]["Amazon-EC2"]["data"])
print("new=" + ("64" if "M64 64" in s["service"].get("Amazon-New", {}).get("data", "") else "other"))
print("group=" + s["group"]["AWS-Cloud_32"]["data"])
PY
)
assert_contains "build_bundle.py --official: missing service names are added, '&' written 'and', in sorted order" \
    "$DG_SMALL" "service=AWS-Backup-and-Restore Amazon-EC2 Amazon-New"
assert_contains "build_bundle.py --official: the light resource icon is added, the dark one is not a name of its own" "$DG_SMALL" "resource=Thing"
assert_contains "build_bundle.py --official: an icon already in the bundle is not replaced" "$DG_SMALL" "ec2=<svg>kept</svg>"
assert_contains "build_bundle.py --official: the 64 px file is taken before the 48 px one" "$DG_SMALL" "new=64"
assert_contains "build_bundle.py --official: other sets stay" "$DG_SMALL" "group=<svg>group</svg>"

# --- build_bundle.py: a bad source writes nothing ---
dg_refused() {   # description, expected text, arguments...: exit 2, the text, "Nothing written", $DG_W/guard.json unchanged
    local desc="$1" text="$2" out rc before
    shift 2
    cp "$DG_W/small.json" "$DG_W/guard.json"
    before=$(sha256sum "$DG_W/guard.json" | cut -d' ' -f1)
    out=$("${DG_PY[@]}" "$DG_DIR/scripts/build_bundle.py" --bundle "$DG_W/guard.json" "$@" 2>&1); rc=$?
    assert_eq "build_bundle.py: $desc exits 2" "2" "$rc"
    assert_contains "build_bundle.py: $desc says why" "$out" "$text"
    assert_contains "build_bundle.py: $desc says that nothing is written" "$out" "Nothing written."
    assert_eq "build_bundle.py: $desc leaves the bundle as it was" "$before" "$(sha256sum "$DG_W/guard.json" | cut -d' ' -f1)"
    [ -e "$DG_W/guard.json.tmp" ] && fail "build_bundle.py: $desc leaves no .tmp file" "$DG_W/guard.json.tmp exists" \
        || pass "build_bundle.py: $desc leaves no .tmp file"
}
dg_refused "a release folder that does not exist" "no such folder" --official "$DG_W/no-such-release"
mkdir -p "$DG_W/rel-empty"
dg_refused "a release folder without icon files" "no Arch_*_48.svg" --official "$DG_W/rel-empty"
mkdir -p "$DG_W/rel-script"
printf '%s' "${DG_SVG/<path/<script>alert(1)</script><path}" > "$DG_W/rel-script/Arch_Amazon-Bad_48.svg"
dg_refused "a release icon with a script" "only plain drawing elements go into the bundle" --official "$DG_W/rel-script"
mkdir -p "$DG_W/rel-href"
printf '%s' "${DG_SVG/<path/<use href=\"https://example.com/a.svg#x\"/><path}" > "$DG_W/rel-href/Arch_Amazon-Bad_48.svg"
dg_refused "a release icon with an external reference" "only plain drawing elements go into the bundle" --official "$DG_W/rel-href"

printf 'not json' > "$DG_W/broken.json"
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/build_bundle.py" --bundle "$DG_W/broken.json" --official "$DG_W/rel" 2>&1); DG_RC=$?
assert_eq "build_bundle.py: a file that is not a bundle exits 2" "2" "$DG_RC"
assert_contains "build_bundle.py: a file that is not a bundle is named" "$DG_OUT" "not an icon bundle"
assert_eq "build_bundle.py: a file that is not a bundle is left as it was" "not json" "$(cat "$DG_W/broken.json")"

# --- build_bundle.py --kit: the four sets, a missing variant made by swapping the line color ---
dg_kit() {   # folder: a small kit with one pictogram pair and three concept icons in two themes
    mkdir -p "$1/pictograms/light" "$1/pictograms/dark" "$1/concepts/storage" "$1/concepts/life-sciences"
    printf '%s' "$DG_SVG" > "$1/pictograms/light/user-desktop.svg"
    printf '%s' "$DG_SVG_WHITE" > "$1/pictograms/dark/user-desktop.svg"
    printf '%s' "${DG_SVG/stroke:#232f3e/stroke:#252F3E;color:#fdc500}" > "$1/concepts/storage/box.svg"   # dark line only
    printf '%s' "$DG_SVG_WHITE" > "$1/concepts/storage/cube_white.svg"                                    # white only
    printf '%s' "$DG_SVG" > "$1/concepts/life-sciences/lab.svg"
    printf '%s' "${DG_SVG_WHITE/M10 10/M7 7}" > "$1/concepts/life-sciences/lab_white.svg"
}
dg_kit "$DG_W/kit"
cp "$DG_W/small.json" "$DG_W/kitted.json"
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/build_bundle.py" --bundle "$DG_W/kitted.json" --kit "$DG_W/kit" 2>&1); DG_RC=$?
assert_eq "build_bundle.py --kit: exit 0" "0" "$DG_RC"
DG_KIT=$("${DG_PY[@]}" - "$DG_W/kitted.json" <<'PY' 2>&1
import json, sys
s = json.load(open(sys.argv[1], encoding="utf-8"))["sets"]
for k in ("pictogram", "pictogram-dark", "concept", "concept-dark"):
    print(k + "=" + " ".join(s.get(k, {})))
d = lambda k, n: s.get(k, {}).get(n, {}).get("data", "")
print("box-dark=" + ("white" if "#fff" in d("concept-dark", "storage-box") and "#252F3E" not in d("concept-dark", "storage-box") else "other"))
print("box-accent=" + ("kept" if "#fdc500" in d("concept-dark", "storage-box") else "lost"))
print("cube-light=" + ("ink" if "#232f3e" in d("concept", "storage-cube") and "#fff" not in d("concept", "storage-cube") else "other"))
print("lab-dark=" + ("file" if "M7 7" in d("concept-dark", "life-sciences-lab") else "derived"))
print("others=" + " ".join(k for k in s if not k.startswith(("pictogram", "concept"))) + " " + s["service"]["Amazon-EC2"]["data"])
PY
)
assert_contains "build_bundle.py --kit: the pictogram set" "$DG_KIT" "pictogram=user-desktop"
assert_contains "build_bundle.py --kit: the pictogram-dark set holds the same name" "$DG_KIT" "pictogram-dark=user-desktop"
assert_contains "build_bundle.py --kit: a concept icon is named <theme>-<name>" "$DG_KIT" "concept=life-sciences-lab storage-box storage-cube"
assert_contains "build_bundle.py --kit: concept-dark holds the same names" "$DG_KIT" "concept-dark=life-sciences-lab storage-box storage-cube"
assert_contains "build_bundle.py --kit: an icon without a white file gets a white line" "$DG_KIT" "box-dark=white"
assert_contains "build_bundle.py --kit: the accent color stays" "$DG_KIT" "box-accent=kept"
assert_contains "build_bundle.py --kit: an icon with a white file only gets a dark line" "$DG_KIT" "cube-light=ink"
assert_contains "build_bundle.py --kit: a white file of the kit is used as it is" "$DG_KIT" "lab-dark=file"
assert_contains "build_bundle.py --kit: the sets it does not write stay" "$DG_KIT" "others=service group resource <svg>kept</svg>"

dg_kit "$DG_W/kit-odd";     printf '%s' "$DG_SVG" > "$DG_W/kit-odd/pictograms/light/alone.svg"
dg_refused "a pictogram without its dark file" "pictograms/light and pictograms/dark hold different names: alone" --kit "$DG_W/kit-odd"
dg_kit "$DG_W/kit-name";    printf '%s' "$DG_SVG" > "$DG_W/kit-name/concepts/storage/Big_Box.svg"
dg_refused "a kit file name with capitals" "the name is lower case with hyphens" --kit "$DG_W/kit-name"
dg_kit "$DG_W/kit-script";  printf '%s' "${DG_SVG/<path/<path onload=\"x()\"}" > "$DG_W/kit-script/concepts/storage/bad.svg"
dg_refused "a kit icon with an event handler" "only plain drawing elements go into the bundle" --kit "$DG_W/kit-script"
dg_kit "$DG_W/kit-nocolor"; printf '%s' "${DG_SVG//#232f3e/#123456}" > "$DG_W/kit-nocolor/concepts/storage/odd.svg"
dg_refused "a kit icon whose line color is not known" "no line color to turn white" --kit "$DG_W/kit-nocolor"
dg_refused "a folder that is not a kit" "--kit takes a folder with pictograms/light" --kit "$DG_W/rel"

# --- find_icon.py ---
DG_FIND=$("${DG_PY[@]}" "$DG_DIR/scripts/find_icon.py" sns user thumbprint "data center" 2>&1)
assert_eq "find_icon.py: a service that also has a pictogram is found as the service first" \
    "  [ 80] service/Amazon-Simple-Notification-Service" "$(printf '%s\n' "$DG_FIND" | sed -n '2p')"
assert_contains "find_icon.py: matches that are left out are counted" "$DG_FIND" "more — narrow the keyword or search one set with --set"
assert_contains "find_icon.py: a search without --set finds a pictogram where no official icon matches" "$DG_FIND" "[100] pictogram/thumbprint"
assert_not_contains "find_icon.py: a search without --set leaves pictogram-dark out" "$DG_FIND" "pictogram-dark/"
assert_not_contains "find_icon.py: a search without --set leaves concept-dark out" "$DG_FIND" "concept-dark/"
assert_not_contains "find_icon.py: no pictogram before the official icons of a keyword" \
    "$(printf '%s\n' "$DG_FIND" | sed -n '/^# data center/,$p')" "pictogram/data-center"
DG_FIND=$("${DG_PY[@]}" "$DG_DIR/scripts/find_icon.py" --set pictogram,concept user cost "data center" 2>&1); DG_RC=$?
assert_eq "find_icon.py --set: exit 0" "0" "$DG_RC"
assert_contains "find_icon.py --set pictogram,concept: a pictogram" "$DG_FIND" "pictogram/user-desktop"
assert_contains "find_icon.py --set pictogram,concept: a concept icon" "$DG_FIND" "concept/migration-cost-savings"
assert_contains "find_icon.py --set pictogram,concept: an exact name scores 100" "$DG_FIND" "[100] pictogram/data-center"
assert_eq "find_icon.py --set pictogram,concept: nothing from another set" "0" \
    "$(printf '%s\n' "$DG_FIND" | grep '^  \[' | grep -vc ' pictogram/\| concept/')"
DG_FIND=$("${DG_PY[@]}" "$DG_DIR/scripts/find_icon.py" --set pictogram-dark,concept-dark bucket 2>&1)
assert_contains "find_icon.py --set: the dark sets are searched when named" "$DG_FIND" "concept-dark/storage-s3-bucket"
DG_FIND=$("${DG_PY[@]}" "$DG_DIR/scripts/find_icon.py" --set nosuch,pictogram user 2>&1); DG_RC=$?
assert_eq "find_icon.py --set: an unknown set exits 2" "2" "$DG_RC"
assert_contains "find_icon.py --set: an unknown set is named" "$DG_FIND" "no such set: nosuch"
assert_contains "find_icon.py --set: the sets of the bundle are listed" "$DG_FIND" "pictogram-dark (227), concept (159), concept-dark (159)"
assert_eq "find_icon.py --list concept-dark: 159 names" "159" "$("${DG_PY[@]}" "$DG_DIR/scripts/find_icon.py" --list concept-dark 2>/dev/null | grep -c '^concept-dark/')"
DG_FIND=$("${DG_PY[@]}" "$DG_DIR/scripts/find_icon.py" "bedrock agentcore" "devops agent" workspaces 2>&1)
for dg_n in Amazon-Bedrock-AgentCore AWS-DevOps-Agent Amazon-WorkSpaces; do
    assert_contains "find_icon.py: a service added from release 07312026 ($dg_n)" "$DG_FIND" "[ 80] service/$dg_n"
done

# --- embed.py --bold ---
cat > "$DG_W/draft.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 100">
<image href="bundle:pictogram/user-desktop" x="0" y="0" width="80" height="80"/>
<image href="bundle:concept/storage-s3-bucket" x="100" y="0" width="80" height="80"/>
<image href="bundle:service/AWS-Lambda" x="200" y="0" width="56" height="56"/>
<image href="bundle:pictogram/no-such-icon" x="300" y="0" width="56" height="56"/>
</svg>
SVG
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/embed.py" "$DG_W/draft.svg" "$DG_W/plain.svg" 2>&1)
assert_contains "embed.py: three icons embedded" "$DG_OUT" "Embedded 3 icon(s)"
assert_contains "embed.py: a reference that is not in the bundle is reported" "$DG_OUT" "bundle:pictogram/no-such-icon"
DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/embed.py" "$DG_W/draft.svg" "$DG_W/bold.svg" --bold 2 2>&1); DG_RC=$?
assert_eq "embed.py --bold 2: exit 0" "0" "$DG_RC"
DG_BOLD=$("${DG_PY[@]}" - "$DG_W/plain.svg" "$DG_W/bold.svg" <<'PY' 2>&1
import base64, re, sys
def icons(path):
    return [base64.b64decode(u).decode("utf-8") for u in re.findall(r'href="data:image/svg\+xml;base64,([^"]+)"', open(path, encoding="utf-8").read())]
def widths(svg):
    return [float(w) for w in re.findall(r'stroke-width\s*[:=]\s*"?\s*(\d*\.?\d+)', svg)]
plain, bold = icons(sys.argv[1]), icons(sys.argv[2])
for label, i in (("pictogram", 0), ("concept", 1)):
    a, b = widths(plain[i]), widths(bold[i])
    print(f"{label}=" + ("doubled" if a and len(a) == len(b) and all(abs(y - 2 * x) < 1e-9 for x, y in zip(a, b)) else f"{a[:3]} {b[:3]}"))
print("service=" + ("same" if plain[2] == bold[2] else "changed"))
print("service-width=" + ("yes" if widths(plain[2]) else "no"))
PY
)
assert_contains "embed.py --bold 2: the line width of a pictogram is doubled" "$DG_BOLD" "pictogram=doubled"
assert_contains "embed.py --bold 2: the line width of a concept icon is doubled" "$DG_BOLD" "concept=doubled"
assert_contains "embed.py --bold 2: an official icon is embedded as it is" "$DG_BOLD" "service=same"
assert_contains "embed.py --bold 2: that official icon has a line width that could have been changed" "$DG_BOLD" "service-width=yes"
for dg_b in 5 0.5 x; do
    DG_OUT=$("${DG_PY[@]}" "$DG_DIR/scripts/embed.py" "$DG_W/draft.svg" "$DG_W/refused-$dg_b.svg" --bold "$dg_b" 2>&1); DG_RC=$?
    assert_eq "embed.py --bold $dg_b: refused" "1" "$DG_RC"
    assert_contains "embed.py --bold $dg_b: the range is named" "$DG_OUT" "--bold takes a value from 1 to 4"
    [ -e "$DG_W/refused-$dg_b.svg" ] && fail "embed.py --bold $dg_b: no file written" "$DG_W/refused-$dg_b.svg exists" \
        || pass "embed.py --bold $dg_b: no file written"
done

# --- The rule in the documents of every skill that draws ---
DG_SKILL=$(cat "$DG_DIR/SKILL.md" 2>/dev/null)
DG_DESC=$(sed -n '2,/^---$/s/^description: //p' "$DG_DIR/SKILL.md" 2>/dev/null)
assert_contains "aws-diagram description: pictograms and concept icons for what is not a service" "$DG_DESC" \
    "pictograms and concept icons for what is not an AWS service"
assert_contains "aws-diagram description: 318 service icons" "$DG_DESC" "318 service icons"
for dg_t in "**Which icon for which subject.**" "Never draw a service with a pictogram" \
            '`service` (318), `resource` (466), `group` (15), `category` (25)' \
            '`pictogram` / `pictogram-dark` (227 each), `concept` / `concept-dark` (159 each)' \
            'find_icon.py" --set pictogram,concept' "All 1,619 icons are packed into one JSON bundle" \
            "Don't put \`pictogram/*\` or \`concept/*\` icons (dark lines) on a dark background" \
            'add `--bold 2` (1 to 4)' "Without an option it lists the sets and writes nothing"; do
    assert_contains "aws-diagram SKILL.md: '$dg_t'" "$DG_SKILL" "$dg_t"
done
dg_doc() {   # file, text...
    local file="$1" body text
    shift
    body=$(cat "$file" 2>/dev/null)
    for text in "$@"; do
        assert_contains "icon rule in $file: '$text'" "$body" "$text"
    done
}
dg_doc "$DG_DIR/references/diagram_guide.md" "## Pictograms and concept icons" \
    "Never draw an AWS service with one of these" '--set pictogram,concept' '`pictogram-dark/*`, `concept-dark/*` (white lines, same names)'
dg_doc skills/aws-infographic/SKILL.md "서비스가 아닌 것(사람, 기기, 데이터, 보안, 비용, 산업)은 픽토그램" \
    'find_icon.py" --set pictogram,concept' "서비스를 픽토그램으로 그리지 않고" \
    '다크 테마에서는 같은 이름의 흰색 아이콘(`pictogram-dark`, `concept-dark`)이 자동으로 쓰인다' "--bold 2"
dg_doc skills/aws-infographic/references/ppt-deck.md "서비스가 아닌 것(사람, 기기, 데이터, 보안, 비용, 산업)은 픽토그램이나 주제별 아이콘으로 놓는다" "--theme dark --bold 2"
dg_doc skills/aws-infographic/references/detailed-architecture.md "서비스가 아닌 구성 요소(사용자, 온프레미스 장비, 외부 시스템)는 픽토그램이나 주제별 아이콘"
dg_doc skills/aws-ppt-skills/SKILL.md "### Pictograms and concept icons" "a service is never drawn with a pictogram" \
    'find_icon.py" --set pictogram,concept' "function addIconTiles(s, tiles, opts = {})" "--bold 2"
dg_doc skills/aws-ppt-skills/references/diagrams.md "takes a pictogram or a concept icon from the same bundle" \
    "Never show a service with a pictogram" "find_icon.py --set pictogram,concept"
dg_doc skills/aws-diagram-design/references/primitive-aws-icons.md "## Pictograms and concept icons (what is not an AWS service)" \
    "Never draw a service with a pictogram" "find_icon.py --set pictogram,concept" "embed.py my-diagram.html my-diagram.html --bold 2" \
    "**Embed before the checks.**"
dg_doc skills/aws-blog-skills/references/diagrams.md "서비스가 아닌 것(사용자, 단말, 사내 시스템, 문서, 절차, 개념)은 aws-diagram 번들의 픽토그램" \
    "find_icon.py --set pictogram,concept" "embed.py --bold 2"

# --- The decision and the terms of the icons ---
assert_file_exists "ADR-014: one bundle holds every icon set" docs/decisions/ADR-014-one-icon-bundle-holds-every-set.md
dg_doc third_party/THIRD_PARTY_LICENSES-aws-diagrams.md "## AWS pictograms and concept icons" \
    "not** covered by the MIT" "holds no license file" "facebook-desktop"
dg_doc NOTICE.md "the AWS pictograms and concept icons in \`skills/aws-diagram/assets/icons.json\`"

# --- Nothing above wrote into the skill ---
assert_eq "aws-diagram: the shipped bundle is unchanged by this test" "$DG_HASH" "$(sha256sum "$DG_BUNDLE" 2>/dev/null | cut -d' ' -f1)"
[ -e "$DG_BUNDLE.tmp" ] && fail "aws-diagram: no .tmp file next to the bundle" "$DG_BUNDLE.tmp exists" \
    || pass "aws-diagram: no .tmp file next to the bundle"
