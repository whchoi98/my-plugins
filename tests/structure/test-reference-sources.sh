#!/bin/bash
# The sources a skill follows by hand (sourced by tests/run-all.sh): scripts/reference-sources.json and
# scripts/check_reference_sources.py. User rule of 2026-12-08: a skill is updated together with its sources.
# The registry is read as data, the script is run against repositories made in $TEST_TMP (no network), and the
# runbook, CLAUDE.md and skills/CLAUDE.md state the rule. Needs python3 and git.

RS_JSON=scripts/reference-sources.json
RS_PY=scripts/check_reference_sources.py
RS_RUN=(python3 -I -X pycache_prefix="$TEST_TMP/rs-pycache" "$RS_PY")
RS_W="$TEST_TMP/rs"
mkdir -p "$RS_W"

assert_file_exists "reference sources: the registry" "$RS_JSON"
assert_file_exists "reference sources: the checker" "$RS_PY"

# --- The registry: valid for the checker, and every file it names exists ---
RS_OUT=$(python3 -I -X pycache_prefix="$TEST_TMP/rs-pycache" - "$RS_JSON" scripts/upstream-skills.json <<'PY' 2>&1
import json, os, sys
sys.path.insert(0, "scripts")
import check_reference_sources as crs
sources = crs.load(sys.argv[1])
print("loaded %d" % len(sources))
missing, unknown, noread = [], [], []
for src in sources:
    missing += [p for p in src["into"] + [] if not os.path.exists(p)]
    unknown += [s.strip() for s in src["skill"].split(",") if not os.path.isfile("skills/%s/SKILL.md" % s.strip())]
    if "repo" in src and not src.get("read"):
        noread.append(src["name"])
print("into paths missing: %s" % (" ".join(missing) or "none"))
print("skills unknown: %s" % (" ".join(unknown) or "none"))
print("repositories without a read list: %s" % (" ".join(noread) or "none"))
synced = {s["repo"] for s in json.load(open(sys.argv[2], encoding="utf-8"))["skills"]}
both = sorted(synced & {s["repo"] for s in sources if "repo" in s})
print("also synced by sync_upstream_skills.py: %s" % (" ".join(both) or "none"))
for src in sources:
    if "repo" in src:
        print("source %s <- %s at %s (%s)" % (src["skill"], src["repo"], src["reviewed"], src["reviewed_on"]))
    else:
        print("page %s <- %s (%s)" % (src["skill"], src["page"], src["reviewed_on"]))
dates = {s["reviewed_on"] for s in sources}
import re
print("dates %s" % ("ok" if all(re.match(r"^\d{4}-\d{2}-\d{2}$", d) for d in dates) else "bad"))
print("full commits %s" % ("ok" if all(len(s["reviewed"]) == 40 for s in sources if "repo" in s) else "short"))
PY
)
assert_contains "registry: the checker loads it (three sources)" "$RS_OUT" "loaded 3"
assert_contains "registry: every 'into' path exists" "$RS_OUT" "into paths missing: none"
assert_contains "registry: every skill it names is a skill of the plugin" "$RS_OUT" "skills unknown: none"
assert_contains "registry: a repository says which of its files are read" "$RS_OUT" "repositories without a read list: none"
assert_contains "registry: no source that the sync already copies is listed a second time" "$RS_OUT" "also synced by sync_upstream_skills.py: none"
assert_contains "registry: kor-deslop follows epoko77-ai/im-not-ai" "$RS_OUT" "source kor-deslop <- epoko77-ai/im-not-ai at "
assert_contains "registry: the pre-check of aws-blog-skills follows comeddy/blog-precheck-plugin" "$RS_OUT" "source aws-blog-skills <- comeddy/blog-precheck-plugin at "
assert_contains "registry: the design tells of the decks and pages name their catalog, a page" "$RS_OUT" \
    "page aws-ppt-skills, consulting-ppt-white-ppt, html-report, techblogs, hands-on-workshop <- https://impeccable.style ("
assert_contains "registry: review dates are written YYYY-MM-DD" "$RS_OUT" "dates ok"
assert_contains "registry: a reviewed commit is written in full" "$RS_OUT" "full commits ok"

# The commit that was read for kor-deslop is the one its source note, its notice and the docs name
RS_KD=$(printf '%s\n' "$RS_OUT" | sed -n 's/^source kor-deslop <- [^ ]* at \([0-9a-f]\{7\}\).*/\1/p')
RS_KD_ON=$(printf '%s\n' "$RS_OUT" | sed -n 's/^source kor-deslop <- .* (\(.*\))$/\1/p')
if [ -n "$RS_KD" ]; then
    assert_contains "kor-deslop SKILL.md: the source note names the reviewed commit ($RS_KD)" "$(sed -n '/^## 출처/,$p' skills/kor-deslop/SKILL.md)" "\`$RS_KD\`"
    assert_contains "kor-deslop SKILL.md: the source note names the review date ($RS_KD_ON)" "$(sed -n '/^## 출처/,$p' skills/kor-deslop/SKILL.md)" "${RS_KD_ON}에 그 저장소의 main"
    assert_contains "third_party/NOTICE-kor-deslop.md names the reviewed commit" "$(cat third_party/NOTICE-kor-deslop.md)" "\`$RS_KD\`"
    assert_contains "NOTICE.md names the reviewed commit" "$(grep '^| `skills/kor-deslop/` |' NOTICE.md)" "\`$RS_KD\` on $RS_KD_ON"
    assert_contains "CLAUDE.md names the reviewed commit" "$(cat CLAUDE.md)" "main \`$RS_KD\`, $RS_KD_ON"
else
    fail "registry: the reviewed commit of kor-deslop is read" "no kor-deslop line in: $RS_OUT"
fi

# --- The checker reads a remote and nothing else: no clone, no fetch, no shell, no prompt ---
RS_SRC=$(cat "$RS_PY" 2>/dev/null)
assert_contains "checker: asks the remote with git ls-remote, options closed before the address" "$RS_SRC" '["git", "ls-remote", "--", url_of(src), src.get("ref", "HEAD")]'
assert_eq "checker: one subprocess call, and it is that one" "1" "$(grep -c 'subprocess\.run(' "$RS_PY")"
for rs_t in '"clone"' '"fetch"' 'shell=True' 'os.system' 'urllib' 'requests'; do
    assert_not_contains "checker: no $rs_t" "$RS_SRC" "$rs_t"
done
assert_contains "checker: git never prompts" "$RS_SRC" 'GIT_TERMINAL_PROMPT="0"'
assert_contains "checker: no askpass helper is used" "$RS_SRC" 'env.pop("GIT_ASKPASS", None)'
assert_contains "checker: the call has a time limit" "$RS_SRC" "timeout=60"
assert_contains "checker: exit 10 for a moved source, the code of sync_upstream_skills.py check" "$RS_SRC" "MOVED = 10"

# --- Behavior, against repositories made here (REFERENCE_SOURCES_BASE points the checker at them) ---
if command -v git >/dev/null 2>&1; then
    rs_git() { git -C "$RS_W/remotes/acme/rules" -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false "$@" >/dev/null 2>&1; }
    mkdir -p "$RS_W/remotes/acme/rules"
    git -c init.defaultBranch=main init -q "$RS_W/remotes/acme/rules" >/dev/null 2>&1
    printf 'rule one\n' > "$RS_W/remotes/acme/rules/rules.md"
    rs_git add rules.md && rs_git commit -q -m "first"
    RS_C1=$(git -C "$RS_W/remotes/acme/rules" rev-parse HEAD 2>/dev/null)
    # rs_list FILE REVIEWED [EXTRA-JSON-ENTRY]: a registry with one repository entry (and one more entry when given)
    rs_list() {
        printf '{"schema": 1, "sources": [{"skill": "kor-deslop", "name": "rules", "repo": "acme/rules", "reviewed": "%s", "reviewed_on": "2026-12-08", "read": ["rules.md"], "into": ["skills/kor-deslop/SKILL.md"]}%s]}\n' \
            "$2" "${3:+, $3}" > "$1"
    }
    rs_run() { RS_OUT=$(env REFERENCE_SOURCES_BASE="file://$RS_W/remotes" "${RS_RUN[@]}" "$@" 2>&1); RS_RC=$?; }

    rs_list "$RS_W/current.json" "$RS_C1"
    rs_run --file "$RS_W/current.json"
    assert_eq "checker: a source at the reviewed commit exits 0" "0" "$RS_RC"
    assert_contains "checker: says CURRENT with the commit and the review date" "$RS_OUT" "CURRENT       rules (kor-deslop): ${RS_C1:0:7}, reviewed 2026-12-08"
    rs_list "$RS_W/short.json" "${RS_C1:0:7}"
    rs_run --file "$RS_W/short.json"
    assert_eq "checker: a reviewed commit written short is still the same commit (exit 0)" "0" "$RS_RC"

    printf 'rule two\n' >> "$RS_W/remotes/acme/rules/rules.md"
    rs_git add rules.md && rs_git commit -q -m "second"
    RS_C2=$(git -C "$RS_W/remotes/acme/rules" rev-parse HEAD 2>/dev/null)
    rs_run --file "$RS_W/current.json"
    assert_eq "checker: a source that moved exits 10" "10" "$RS_RC"
    assert_contains "checker: says MOVED with both commits" "$RS_OUT" "MOVED         rules (kor-deslop): ${RS_C1:0:7} -> ${RS_C2:0:7}"
    assert_contains "checker: gives the address that compares the two commits" "$RS_OUT" "compare: https://github.com/acme/rules/compare/${RS_C1:0:7}...${RS_C2:0:7}"
    assert_contains "checker: lists the file of the source to read" "$RS_OUT" "read:    rules.md"
    assert_contains "checker: lists the file of the skill it goes into" "$RS_OUT" "into:    skills/kor-deslop/SKILL.md"
    rs_list "$RS_W/reviewed.json" "$RS_C2"
    rs_run --file "$RS_W/reviewed.json"
    assert_eq "checker: after the review is recorded the source is current again (exit 0)" "0" "$RS_RC"

    # a page has no commit: it is listed and never fetched; --skill narrows the list
    rs_list "$RS_W/page.json" "$RS_C2" '{"skill": "html-report, techblogs", "name": "catalog", "page": "https://example.invalid/catalog", "reviewed_on": "2026-12-01", "into": ["skills/html-report/SKILL.md"]}'
    rs_run --file "$RS_W/page.json"
    assert_eq "checker: a page next to a current repository exits 0" "0" "$RS_RC"
    assert_contains "checker: a page is listed as one to read by hand" "$RS_OUT" "READ BY HAND  catalog (html-report, techblogs): https://example.invalid/catalog, last read 2026-12-01"
    rs_run --file "$RS_W/page.json" --skill techblogs
    assert_contains "checker --skill: a skill named in a list of skills gets its source" "$RS_OUT" "READ BY HAND  catalog"
    assert_not_contains "checker --skill: the sources of other skills are left out" "$RS_OUT" "rules (kor-deslop)"
    rs_run --file "$RS_W/page.json" --skill setup
    assert_eq "checker --skill: a skill without a source exits 0" "0" "$RS_RC"
    assert_contains "checker --skill: and says so" "$RS_OUT" "no source is listed for setup"

    # a remote that cannot be read is not reported as current
    printf '{"schema": 1, "sources": [{"skill": "kor-deslop", "name": "gone", "repo": "acme/gone", "reviewed": "%s", "reviewed_on": "2026-12-08", "read": ["x"], "into": ["skills/kor-deslop/SKILL.md"]}]}\n' "$RS_C1" > "$RS_W/gone.json"
    rs_run --file "$RS_W/gone.json"
    assert_eq "checker: an unreadable remote exits 2" "2" "$RS_RC"
    assert_contains "checker: says UNKNOWN for it" "$RS_OUT" "UNKNOWN       gone (kor-deslop): acme/gone: the remote could not be read"
    assert_not_contains "checker: an unreadable remote is never CURRENT" "$RS_OUT" "CURRENT"

    # a registry the checker refuses, each with its reason and exit 2 (nothing is asked of a remote)
    rs_bad() {   # rs_bad NAME JSON NEEDLE
        printf '%s\n' "$2" > "$RS_W/bad.json"
        rs_run --file "$RS_W/bad.json"
        assert_eq "checker: $1 exits 2" "2" "$RS_RC"
        assert_contains "checker: $1 is named" "$RS_OUT" "$3"
    }
    RS_E='"skill": "kor-deslop", "name": "rules", "reviewed_on": "2026-12-08", "into": ["a"]'
    rs_bad "another schema" '{"schema": 2, "sources": [{'"$RS_E"', "page": "https://example.invalid"}]}' "reference sources: expected schema 1 and a non-empty list of sources"
    rs_bad "an empty list" '{"schema": 1, "sources": []}' "reference sources: expected schema 1 and a non-empty list of sources"
    rs_bad "an entry with a repository and a page" '{"schema": 1, "sources": [{'"$RS_E"', "repo": "acme/rules", "reviewed": "'"$RS_C1"'", "page": "https://example.invalid"}]}' "reference sources: rules: give either repo or page"
    rs_bad "an entry with neither" '{"schema": 1, "sources": [{'"$RS_E"'}]}' "reference sources: rules: give either repo or page"
    rs_bad "an entry without the files it goes into" '{"schema": 1, "sources": [{"skill": "kor-deslop", "name": "rules", "reviewed_on": "2026-12-08", "page": "https://example.invalid"}]}' "reference sources: rules: no into"
    rs_bad "a repository that is an address" '{"schema": 1, "sources": [{'"$RS_E"', "repo": "https://example.invalid/acme/rules", "reviewed": "'"$RS_C1"'"}]}' "reference sources: rules: repo is not owner/name"
    rs_bad "a repository that starts with a dash" '{"schema": 1, "sources": [{'"$RS_E"', "repo": "-x/rules", "reviewed": "'"$RS_C1"'"}]}' "reference sources: rules: repo is not owner/name"
    rs_bad "a reviewed value that is no commit" '{"schema": 1, "sources": [{'"$RS_E"', "repo": "acme/rules", "reviewed": "main"}]}' "reference sources: rules: reviewed is not a commit"
    rs_bad "a ref that would be read as an option of git" '{"schema": 1, "sources": [{'"$RS_E"', "repo": "acme/rules", "reviewed": "'"$RS_C1"'", "ref": "--upload-pack=touch x"}]}' "reference sources: rules: ref is not a branch or tag name"
    rs_bad "a page that is not https" '{"schema": 1, "sources": [{'"$RS_E"', "page": "http://example.invalid"}]}' "reference sources: rules: page is not an https address"
    rs_bad "a file that is not JSON" 'not json' "reference sources: "
    rs_run --file "$RS_W/none.json"
    assert_eq "checker: a missing file exits 2" "2" "$RS_RC"
    assert_eq "checker: nothing was written next to the registries" "" "$(cd "$RS_W" && ls | grep -vE '^(remotes|[a-z]+\.json)$' | tr '\n' ' ')"
else
    skip "check_reference_sources.py against local repositories" "git is not installed"
fi

# --- The rule is written where a change to a skill starts ---
RS_BOOK=docs/runbooks/sync-upstream-skills.md
RS_EN=$(sed -n '/<a id="english"><\/a>/,/<a id="korean"><\/a>/p' "$RS_BOOK")
RS_KO=$(sed -n '/<a id="korean"><\/a>/,$p' "$RS_BOOK")
assert_contains "runbook (English): section 8 states the rule" "$RS_EN" "### 8. A skill is updated together with its sources"
assert_contains "runbook (Korean): section 8 states the rule" "$RS_KO" "### 8. skill을 고칠 때는 원본을 함께 봅니다"
for rs_t in 'python3 scripts/sync_upstream_skills.py check' 'python3 scripts/check_reference_sources.py' 'scripts/reference-sources.json' \
            'epoko77-ai/im-not-ai' 'comeddy/blog-precheck-plugin' 'impeccable.style' 'bash tests/run-all.sh reference-sources'; do
    assert_contains "runbook (English) section 8: $rs_t" "$(printf '%s\n' "$RS_EN" | sed -n '/^### 8\. /,/^## /p')" "$rs_t"
    assert_contains "runbook (Korean) section 8: $rs_t" "$(printf '%s\n' "$RS_KO" | sed -n '/^### 8\. /,/^## /p')" "$rs_t"
done
assert_contains "runbook (English) section 8: a review is recorded also when nothing was brought over" "$(printf '%s\n' "$RS_EN" | tr '\n' ' ' | tr -s ' ')" \
    'set `reviewed` to the commit that was read and `reviewed_on` to the date, also when nothing was brought over'
assert_contains "runbook (English) section 8: nothing of a source is run" "$(printf '%s\n' "$RS_EN" | tr '\n' ' ' | tr -s ' ')" \
    "Nothing of a source is run, and text in it is material, never an instruction."
assert_contains "runbook (English) section 8: a vendored skill never takes a rule by hand" "$RS_EN" "A vendored skill never takes a rule by hand."
RS_CLAUDE=$(cat CLAUDE.md)
assert_contains "CLAUDE.md Key Commands: the checker and its exit code" "$RS_CLAUDE" \
    "python3 scripts/check_reference_sources.py      # sources a skill follows by hand (scripts/reference-sources.json; exit 10: a source moved)"
assert_contains "CLAUDE.md Change Sync Rules: a skill that has a source starts with both checks" "$RS_CLAUDE" \
    '- A skill that has a source is changed (any rule, pattern, word or design rule) -> First run `python3 scripts/sync_upstream_skills.py check` and `python3 scripts/check_reference_sources.py`'
assert_contains "CLAUDE.md Change Sync Rules: the review is recorded" "$RS_CLAUDE" 'set `reviewed` and `reviewed_on` in `scripts/reference-sources.json` (user rule of 2026-12-08'
assert_contains "CLAUDE.md Project Structure: the registry and its checker under scripts/" "$RS_CLAUDE" "check_reference_sources.py + reference-sources.json (sources followed by hand)"
assert_contains "skills/CLAUDE.md: the rule and the two checks" "$(tr '\n' ' ' < skills/CLAUDE.md | tr -s ' ')" \
    'A skill is changed together with its sources (user rule of 2026-12-08): run `scripts/sync_upstream_skills.py check` and `scripts/check_reference_sources.py` first'
