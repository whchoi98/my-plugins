#!/bin/bash
# kor-deslop skill invariants (sourced by tests/run-all.sh), ported from the kor-writing repo:
# pattern table integrity, one pattern count everywhere it is quoted, description triggers, sections,
# the change-rate snippet, and the humanize-korean license notice.

KD_SKILL=skills/kor-deslop/SKILL.md
KD_PATTERNS=skills/kor-deslop/references/patterns.md
KD_NOTICE=third_party/NOTICE-kor-deslop.md
KD_BODY=$(cat "$KD_SKILL" 2>/dev/null)

# --- Pattern table integrity ---
# A-J rows carry a severity (S1-S3); K rows are writer principles without one. The total is A-J + K.
KD_AJ=$(grep -cE '^\| [A-J]-[0-9]+ \|' "$KD_PATTERNS" || true)
KD_AJ_SEV=$(grep -cE '^\| [A-J]-[0-9]+ \| S[123] \|' "$KD_PATTERNS" || true)
KD_K=$(grep -cE '^\| K-[0-9]+ \|' "$KD_PATTERNS" || true)
KD_TOTAL=$((KD_AJ + KD_K))
[ "$KD_TOTAL" -gt 0 ] && pass "patterns.md: $KD_TOTAL patterns ($KD_AJ in A-J, $KD_K in K)" \
    || fail "patterns.md: pattern rows found" "no '| X-N |' rows in $KD_PATTERNS"
assert_eq "every A-J pattern has severity S1-S3" "$KD_AJ" "$KD_AJ_SEV"
assert_eq "K principles carry no severity" "0" "$(grep -cE '^\| K-[0-9]+ \| S[123] \|' "$KD_PATTERNS" || true)"
assert_eq "pattern IDs are unique" "" \
    "$(grep -oE '^\| [A-K]-[0-9]+ ' "$KD_PATTERNS" | tr -d '| ' | sort | uniq -d | tr '\n' ' ')"
assert_eq "A-17 stays reserved (no row)" "0" "$(grep -cE '^\| A-17 \|' "$KD_PATTERNS" || true)"
for kd_cat in A B C D E F G H I J K; do
    grep -qE "^## ${kd_cat}\. " "$KD_PATTERNS" && pass "patterns.md: category $kd_cat present" \
        || fail "patterns.md: category $kd_cat present" "heading '## $kd_cat. ' not found"
done
KD_MISPLACED=$(awk '/^## [A-K]\. /{cat=substr($2,1,1)} /^\| [A-K]-[0-9]+ \|/{split($2,id,"-"); if (id[1]!=cat) printf "%s ", $2}' "$KD_PATTERNS")
assert_eq "every pattern sits under its own category" "" "$KD_MISPLACED"
grep -qF "## 장르별 허용과 금기" "$KD_PATTERNS" && pass "patterns.md: genre table present" \
    || fail "patterns.md: genre table present" "missing"
# Pattern IDs cited in prose (SKILL.md procedure, cross-references inside patterns.md) must exist as rows
KD_IDS=$(grep -oE '^\| [A-K]-[0-9]+ ' "$KD_PATTERNS" | tr -d '| ' | sort -u)
KD_DANGLING=""
for kd_id in $(grep -ohE '\b[A-K]-[0-9]+\b' "$KD_SKILL" <(grep -vE '^\| [A-K]-[0-9]+ \|' "$KD_PATTERNS") | sort -u); do
    [ "$kd_id" = "A-17" ] && continue
    printf '%s\n' "$KD_IDS" | grep -qx -- "$kd_id" || KD_DANGLING+=" $kd_id"
done
assert_eq "pattern IDs cited in SKILL.md and patterns.md prose exist" "" "${KD_DANGLING# }"

# --- The pattern count is the same everywhere it is quoted ---
KD_README=$(cat README.md)
KD_README_EN=$(sed -n '/<a id="english"><\/a>/,/<a id="korean"><\/a>/p' README.md)
KD_README_KO=$(sed -n '/<a id="korean"><\/a>/,$p' README.md)
assert_contains "count: README English says '${KD_TOTAL} patterns'" "$KD_README_EN" "${KD_TOTAL} patterns"
assert_contains "count: README Korean says '패턴 ${KD_TOTAL}개'" "$KD_README_KO" "패턴 ${KD_TOTAL}개"
assert_contains "count: skills/CLAUDE.md says '${KD_TOTAL} patterns'" "$(cat skills/CLAUDE.md)" "${KD_TOTAL} patterns"
assert_contains "count: CLAUDE.md convention says '(${KD_TOTAL})'" "$(cat CLAUDE.md)" "pattern count (${KD_TOTAL})"
# No other count may be quoted anywhere these files talk about kor-deslop patterns
KD_STALE=$(grep -noE '[0-9]+ patterns|패턴 [0-9]+개|[0-9]+개 패턴' README.md skills/CLAUDE.md "$KD_SKILL" "$KD_PATTERNS" \
    skills/aws-blog-skills/references/humanize-checklist.md 2>/dev/null \
    | grep -vE "(^|[^0-9])${KD_TOTAL} patterns|패턴 ${KD_TOTAL}개|(^|[^0-9])${KD_TOTAL}개 패턴" | tr '\n' ' ')
assert_eq "count: no conflicting pattern count in README, skills/CLAUDE.md, SKILL.md, patterns.md, humanize-checklist.md" "" "$KD_STALE"
if printf '%s\n' "$KD_BODY" | grep -qE '[0-9]+ patterns|패턴 [0-9]+개|[0-9]+개 패턴'; then
    pass "count: SKILL.md quotes the pattern count"
else
    skip "count: SKILL.md quotes the pattern count ($KD_TOTAL)" "SKILL.md states no count, only the conflict check applies"
fi

# --- Skill text ---
KD_DESC=$(sed -n '2,/^---$/s/^description: //p' "$KD_SKILL" | head -1)
assert_contains "kor-deslop: description keeps trigger phrase" "$KD_DESC" "윤문해줘"
assert_contains "kor-deslop: description keeps check-only trigger" "$KD_DESC" "점검만 해줘"
assert_contains "kor-deslop: description keeps exclusions" "$KD_DESC" "맞춤법만"
for kd_section in "우선순위" "의미 보존 규칙" "절차" "자체 점검" "결과 전달" "출처"; do
    assert_contains "kor-deslop: section '$kd_section'" "$KD_BODY" "## $kd_section"
done
# The English terms the polish leaves as they are include "Changelog" (not translated to "변경 기록")
KD_KEEP=$(grep -m1 -F -- '- **건드리지 않는 것**' "$KD_SKILL" || true)
assert_contains "kor-deslop: Changelog is among the English terms left untouched" "$KD_KEEP" "Changelog"
assert_contains "kor-deslop: says not to translate Changelog to 변경 기록" "$KD_KEEP" "변경 기록"
# Word rule of 2026-11-18 (D-9): a part of a text is 챕터 or 장, not 절; 비교하다, not 견주다.
# Added 2026-11-22: 트레이드 오프가 있다, not 대가가 있다
KD_D9=$(grep -m1 -E '^\| D-9 \| S1 \|' "$KD_PATTERNS" || true)
[ -n "$KD_D9" ] && pass "patterns.md: D-9 is an S1 row" || fail "patterns.md: D-9 is an S1 row" "no '| D-9 | S1 |' row"
for kd_w in '"절"' '"챕터"' '"장"' '"견주다"' '"비교하다"' 'WHERE 절' '관형절' '"대가가 있다"' '"트레이드 오프가 있다"' \
            '"제어 평면"' '"컨트롤 플레인"'; do
    assert_contains "patterns.md D-9 names $kd_w" "$KD_D9" "$kd_w"
done
# Added 2026-12-06: 오픈웨이트 for the published files of a model, not 가중치; weights of another kind stay
for kd_w in '공개된 모델 파일을 가리키는 "가중치"' '가중치는 "오픈웨이트"로(처음 한 번은 "오픈웨이트(OpenWeight)")' \
            '라우팅 가중치와 채점 가중치처럼 모델 파일이 아닌 가중치는 대상 아님'; do
    assert_contains "patterns.md D-9 names $kd_w" "$KD_D9" "$kd_w"
done
KD_ANCHOR=$(grep -m1 -F -- '- **내용 앵커**' "$KD_SKILL" || true)
assert_contains "kor-deslop: the D-9 words are not content anchors" "$KD_ANCHOR" 'D-9 낱말("절", "견주다", "대가가 있다", "제어 평면", 공개된 모델 파일을 가리키는 "가중치")'
# AI-slop words of the author's writing rules (2026-11-29): D-4 names 강력한 and 완벽한, K-1 the stock openings and closings
KD_D4=$(grep -m1 -E '^\| D-4 \|' "$KD_PATTERNS" || true)
for kd_w in 강력한 완벽한; do assert_contains "patterns.md D-4 names $kd_w" "$KD_D4" "$kd_w"; done
KD_K1=$(grep -m1 -E '^\| K-1 \|' "$KD_PATTERNS" || true)
for kd_w in '"살펴보겠습니다"' '"알아보겠습니다"' '"도움이 되셨길 바랍니다"' '"궁금한 점은 말씀해 주세요"'; do
    assert_contains "patterns.md K-1 names $kd_w" "$KD_K1" "$kd_w"
done
# Prescriptions corrected after humanize-korean v2.4.8 (2026-11-23): a fix must not make the text harder to read
KD_E5=$(grep -m1 -E '^\| E-5 \|' "$KD_PATTERNS" || true)
assert_contains "patterns.md E-5: a long clause is split at a period" "$KD_E5" "마침표로 나눈다"
assert_contains "patterns.md E-5: it is not packed into a modifier clause (that would make A-18)" "$KD_E5" "관형절로 압축하지 않는다"
KD_F5=$(grep -m1 -E '^\| F-5 \|' "$KD_PATTERNS" || true)
assert_contains "patterns.md F-5: the default is to spell the phrase out" "$KD_F5" '"실천적 기반" 대신 "실천의 기반"'
assert_contains "patterns.md F-5: dropping only -적 needs a fixed two-word compound" "$KD_F5" '"학술적 연구" 대신 "학술 연구"'
assert_not_contains "patterns.md F-5: no longer offers 전략 함의" "$KD_F5" '"전략 함의"'
KD_C8=$(grep -m1 -E '^\| C-8 \|' "$KD_PATTERNS" || true)
assert_contains "patterns.md C-8: one contrast or cause marker stays when the sentence is split" "$KD_C8" '"그런데", "그래서"'
# humanize-checklist.md of aws-blog-skills quotes the same rows
KD_HC=skills/aws-blog-skills/references/humanize-checklist.md
assert_contains "humanize-checklist.md E-5 says not to pack a clause into a modifier clause" "$(grep -m1 -E '^\| E-5 \|' "$KD_HC" || true)" "관형절로 압축하지 않는다"
assert_not_contains "humanize-checklist.md F-5 no longer offers 전략 함의" "$(grep -m1 -E '^\| F-5 \|' "$KD_HC" || true)" '"전략 함의"'
assert_contains "kor-deslop: the source note names the corrections of v2.4.8" "$(sed -n '/^## 출처/,$p' "$KD_SKILL")" "v2.4.8"
assert_contains "kor-deslop: points to references/patterns.md" "$KD_BODY" "references/patterns.md"
assert_contains "kor-deslop: points to its notice under third_party/" "$KD_BODY" "$KD_NOTICE"

# The change-rate one-liner in SKILL.md must actually run
KD_SNIPPET=$(grep -m1 -oP '^\s*\Kpython3 -c ".*difflib.*" before\.txt after\.txt' "$KD_SKILL" || true)
if [ -z "$KD_SNIPPET" ]; then
    fail "kor-deslop: change-rate snippet found" "python3 difflib one-liner missing from SKILL.md"
else
    mkdir -p "$TEST_TMP/kd"
    printf '데이터를 논의했다.\n' > "$TEST_TMP/kd/before.txt"
    cp "$TEST_TMP/kd/before.txt" "$TEST_TMP/kd/after.txt"
    assert_eq "kor-deslop: change-rate snippet reports 0.0% for identical text" "0.0%" \
        "$(cd "$TEST_TMP/kd" && bash -c "$KD_SNIPPET" 2>&1)"
    printf '완전히 다른 문장으로 바꿨다.\n' > "$TEST_TMP/kd/after.txt"
    KD_RATE=$(cd "$TEST_TMP/kd" && bash -c "$KD_SNIPPET" 2>&1)
    [[ "$KD_RATE" =~ ^[0-9]+\.[0-9]%$ && "$KD_RATE" != "0.0%" ]] && pass "kor-deslop: change-rate snippet reports a change ($KD_RATE)" \
        || fail "kor-deslop: change-rate snippet reports a change" "got '$KD_RATE'"
fi

# --- License notice for the derived pattern set ---
KD_NOTICE_TEXT=$(cat "$KD_NOTICE" 2>/dev/null)
assert_contains "notice: names humanize-korean" "$KD_NOTICE_TEXT" "humanize-korean v"
assert_contains "notice: names the corrections taken from v2.4.8" "$KD_NOTICE_TEXT" "v2.4.8"
assert_contains "notice: keeps upstream copyright" "$KD_NOTICE_TEXT" "Copyright (c) 2026 epoko77-ai"
assert_contains "notice: keeps MIT text" "$KD_NOTICE_TEXT" "Permission is hereby granted"
assert_contains "NOTICE.md links the kor-deslop notice" "$(cat NOTICE.md 2>/dev/null)" "($KD_NOTICE)"
