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
# Added 2026-12-16: 버전 for 판 where it names a version of a text, a figure or a page; compounds and a counted 판 stay
for kd_w in '글이나 그림, 페이지의 버전을 가리키는 "판"(이전 판, 새 판, 고친 판, 영어판)' '판은 "버전"으로("이전 버전", "영어 버전")' \
            '판단, 판정, 게시판, 배포판, 개정판 같은 합성어와 수를 센 "한 판"도 대상 아님'; do
    assert_contains "patterns.md D-9 names $kd_w" "$KD_D9" "$kd_w"
done
# Added 2026-12-26: 장점 or 이점 for 이득, 이유 for 까닭
for kd_w in '얻는 점을 가리키는 "이득"' '"이유" 대신 쓴 "까닭"' '이득은 "장점"이나 "이점"으로' '까닭은 "이유"로' '부당이득과 안테나나 증폭기의 이득, "까닭 없이"도 대상 아님'; do
    assert_contains "patterns.md D-9 names $kd_w" "$KD_D9" "$kd_w"
done
assert_contains "kor-deslop: 이득 and 까닭 are no content anchors" "$(cat "$KD_SKILL")" '2026-12-26에 더한 "이득"과 "까닭"도 앵커로 잡지 않는다.'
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
assert_contains "kor-deslop: the source note names the last release of the source that was read" "$(sed -n '/^## 출처/,$p' "$KD_SKILL")" "v2.5.4(2026-12-09)"
assert_contains "kor-deslop: points to references/patterns.md" "$KD_BODY" "references/patterns.md"
assert_contains "kor-deslop: points to its notice under third_party/" "$KD_BODY" "$KD_NOTICE"

# --- Read up to the source's main on 2026-12-08: the rows brought over, the prescriptions that changed ---
KD_PAT_TEXT=$(cat "$KD_PATTERNS" 2>/dev/null)
KD_MISSING=""
for kd_id in A-20 A-21 A-22 A-23 A-24 C-13 D-11 D-12 D-13 D-14 D-15 D-16 D-17 F-7 I-7; do
    grep -qE "^\| $kd_id \| S2 \|" "$KD_PATTERNS" || KD_MISSING+=" $kd_id"
done
assert_eq "patterns.md: the fifteen rows brought over from the source are S2 rows" "" "${KD_MISSING# }"
assert_contains "patterns.md header: a count or a place written in a row is the condition of that row" "$KD_PAT_TEXT" \
    "행에 횟수나 자리 조건이 적혀 있으면 그 조건을 따른다."
assert_contains "patterns.md D: the author's rows and the source's numbering are told apart" "$KD_PAT_TEXT" \
    "D-8, D-9, D-10은 이 플러그인 작성자의 낱말 규칙이고, D-11부터 D-17까지는 humanize-korean의 D-8부터 D-14까지다(번호에 3을 더한다)."
# kd_row ID: the row of patterns.md
kd_row() { grep -m1 -E "^\| $1 \|" "$KD_PATTERNS" || true; }
# A fix must not make a new tell and must not add what the source text does not hold
while IFS='|' read -r kd_id kd_t; do
    [ -n "$kd_id" ] || continue
    assert_contains "patterns.md $kd_id: $kd_t" "$(kd_row "$kd_id")" "$kd_t"
done <<'KD_ROWS'
A-10|의학, 법률, 정책 글은 완곡 표현이 곧 뜻이므로 원문 유지
A-11|따로 떨어진 것은 사람도 쓰므로 둠
A-16|지우는 비율을 목표로 삼지 않음
A-21|"X만이 아니라 Y다"로 풀지 않음(C-8 대구가 새로 생긴다)
A-23|없는 경로를 지어내지 않음
A-24|부정 명제를 긍정 단언으로 올리지 않음
C-10|콜론을 대시로 바꾸지 않음(J-3)
C-11|문장을 다시 쓰면서 이 쉼표를 새로 만들지 않음
C-13|새 주장을 만들지 않음
D-12|결말을 다듬으면서 "결국", "~로 이어진다"를 새로 넣지 않음
D-13|결말을 다듬으면서 이 도치를 새로 만들지 않음
D-14|없는 시점을 지어내지 않음
D-15|짧은 전환 문장을 두기로 정한 글의 전환 문장은 대상 아님
D-17|원문에 없던 관용구나 은유로 바꾸지 않음
E-2|따로 떨어진 "~고 있다"는 둠
F-7|실제 작업을 가리키는 말, 실제 구조나 기준을 가리키는 말은 대상 아님
G-1|단정으로 바꾸지 않음
G-2|부정이 든 겹침과 의학, 법률, 정책, 협상 글은 원문 유지
G-3|이 항목만으로는 고치지 않음
H-1|문서 전체에서 한꺼번에 지우지 않음
H-3|문서 전체에서 한꺼번에 지우지 않음
H-4|"곧", "말하자면", "다시 말해"로 바꾸지 않음
I-7|출처를 지어내지 않음
KD_ROWS
assert_contains "patterns.md G-3 is an S3 row (never fixed on its own)" "$(kd_row G-3)" "| G-3 | S3 |"
assert_contains "patterns.md H-1: the count is per paragraph" "$(kd_row H-1)" "한 문단에 3회 이상"
assert_contains "patterns.md H-4: a restating 즉 stays whatever its count" "$(kd_row H-4)" '앞말을 다시 설명하는 "즉"은 횟수와 상관없이 둠'

# --- D-10 (user rule of 2026-12-08): figurative verbs and adverbs put on things and abstract ideas ---
KD_D10=$(grep -m1 -E '^\| D-10 \| S1 \|' "$KD_PATTERNS" || true)
[ -n "$KD_D10" ] && pass "patterns.md: D-10 is an S1 row" || fail "patterns.md: D-10 is an S1 row" "no '| D-10 | S1 |' row"
for kd_w in '"갈린다"' '"~를 가르는"' '"조용히"' '"무너지다"' '"터지다"' '"짚다"' '"~로 닫힌다"' '"점유한다"' '"배선한다"'; do
    assert_contains "patterns.md D-10 names $kd_w" "$KD_D10" "$kd_w"
done
for kd_w in '갈린다는 "달라진다", "나뉜다", "결정된다"로' '가르는은 "결정하는", "나누는", "구분하는"으로' \
            '조용히는 "오류나 경고 없이", "알림 없이"로 바꾸거나 삭제' '무너지다는 "성립하지 않는다", "크게 떨어진다", "동작하지 않는다"로' \
            '터지다는 "발생한다", "생긴다", "드러난다"로' '짚다는 "확인하다", "설명하다", "지적하다"로' \
            '닫힌다는 "끝난다", "마무리한다"로' '점유한다는 "차지한다", "사용한다"로' '배선한다는 "연결한다", "설정한다"로'; do
    assert_contains "patterns.md D-10 gives the plain word: $kd_w" "$KD_D10" "$kd_w"
done
for kd_w in '엇갈리다와 헷갈리다' '실제 소리나 사람의 행동인 "조용히"' '건물이 무너지는 일' '연결과 파일과 창을 닫는 일' '점유율' '전기 배선'; do
    assert_contains "patterns.md D-10 leaves alone: $kd_w" "$KD_D10" "$kd_w"
done
assert_contains "kor-deslop: the D-10 words are not content anchors" "$KD_ANCHOR" \
    'D-10 낱말("갈린다", "가르는", "조용히", "무너지다", "터지다", "짚다", "닫힌다", "점유한다", "배선한다")도 앵커로 잡지 않고 일어난 일을 그대로 가리키는 말로 바꾼다.'

# --- Second batch of 2026-12-08: eight more verbs in D-10, four words in D-9, and the paragraph rule K-10 ---
for kd_w in '"뜨다"와 "띄우다"' '"깨지다"' '"닿다"' '"잡히다"' '"담다"' '"지키다"' '"그린 것"'; do
    assert_contains "patterns.md D-10 names (second batch) $kd_w" "$KD_D10" "$kd_w"
done
for kd_w in '뜨다는 "동작하다", "실행되다"로' '띄우다는 "만들다", "실행하다"로' '깨지다는 "이슈가 발생하다", "동작하지 않다"로' \
            '닿다는 "되다", "도달하다"로' '잡히다는 "찾아내다", "확인되다"로' '담다는 "차지하다", "수용하다"로' \
            '지키다는 "유지하다"로' '그린 것은 "표현한 것"으로'; do
    assert_contains "patterns.md D-10 gives the plain word (second batch): $kd_w" "$KD_D10" "$kd_w"
done
for kd_w in '눈에 띄다와 띄어쓰기' '글자와 화면이 깨지는 표시 문제' '일정이 잡히는 것' '내용을 담은 문서' '규칙이나 조건을 지키는 것' '사람이 그림을 그리는 것'; do
    assert_contains "patterns.md D-10 leaves alone (second batch): $kd_w" "$KD_D10" "$kd_w"
done
for kd_w in '"한 벌"' '"넣다"' '"~라야"' '"~하는 편이 좋습니다"'; do
    assert_contains "patterns.md D-9 names (second batch) $kd_w" "$KD_D9" "$kd_w"
done
for kd_w in '한 벌은 "한 세트"로' '넣다는 "설정하다", "지정하다"로' '~라야는 "~여야", "~로 동작해야"로' '~하는 편이 좋습니다는 "~하는 것을 권고합니다"로' \
            '문서나 표에 항목을 넣는 것' '달라야와 골라야'; do
    assert_contains "patterns.md D-9 (second batch): $kd_w" "$KD_D9" "$kd_w"
done
assert_contains "patterns.md D-9: the difference from the word list (X-16) is written down" "$KD_D9" \
    '어휘 점검 목록 X-16은 되풀이되는 권고 말투를 "~하면 좋다"로 바꾸지만 이 행을 먼저 따름'
assert_contains "kor-deslop: the words of the second batch are not content anchors" "$KD_ANCHOR" \
    '둘째 묶음의 낱말("뜨다", "띄우다", "깨지다", "닿다", "잡히다", "담다", "지키다", "그린 것", "한 벌", "넣다", "~라야", "~하는 편이 좋습니다")도 같다.'
KD_K10=$(grep -m1 -E '^\| K-10 \|' "$KD_PATTERNS" || true)
assert_contains "patterns.md K-10: a paragraph of five sentences or more is split" "$KD_K10" \
    "| K-10 | 한 문단에 문장이 다섯 개 이상 | 내용이 바뀌는 자리에서 문단을 나눔. 한 문단은 문장 네 개까지."
assert_contains "patterns.md K-10: splitting removes, merges and reorders nothing" "$KD_K10" "문장을 지우거나 합치지 않고 순서도 그대로 둠."
assert_contains "patterns.md K-10: quotations, list items and table cells are left alone" "$KD_K10" "인용문, 목록 항목, 표의 칸은 대상 아님"
assert_contains "patterns.md E-3: the long paragraph it mixes in is bounded by K-10" "$(kd_row E-3)" "한 문장 문단과 긴 문단을 섞음. 긴 문단도 문장 네 개까지(K-10)"
assert_eq "patterns.md: ten K principles" "10" "$KD_K"

# --- The word list (references/lexicon.md): 197 rows in two tables, read once per run ---
KD_LEX=skills/kor-deslop/references/lexicon.md
KD_OUT=$(python3 -I - "$KD_LEX" <<'PY' 2>&1
import collections, re, sys
text = open(sys.argv[1], encoding="utf-8").read()
row = re.compile(r"^\| ([A-Z]+-[0-9]+) \|")
sec, per, ids, bad = None, collections.OrderedDict(), [], []
for line in text.splitlines():
    if line.startswith("## "):
        sec = line[3:]
        per.setdefault(sec, 0)
    m = row.match(line)
    if m:
        ids.append(m.group(1))
        per[sec] = per.get(sec, 0) + 1
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) != 5 or not all(cells):
            bad.append(m.group(1))
print("rows %d, unique %d" % (len(ids), len(set(ids))))
for name, n in per.items():
    said = re.search(r"\((\d+)개\)$", name)
    if n or said:
        print("table '%s': %d rows, heading says %s" % (re.sub(r" \(\d+개\)$", "", name), n, said.group(1) if said else "nothing"))
print("rows without five filled cells: %s" % (" ".join(bad) or "none"))
print("glyphs: %s" % (" ".join(g for g in ("→", "—", "·", "/", "+") if g in text) or "none"))
PY
)
assert_contains "lexicon.md: 197 rows, each ID once" "$KD_OUT" "rows 197, unique 197"
assert_contains "lexicon.md: the first table holds the words fixed at the first use, and its heading gives the count" "$KD_OUT" "table '한 번부터 고치는 낱말': 141 rows, heading says 141"
assert_contains "lexicon.md: the second table holds the words fixed only under a condition, and its heading gives the count" "$KD_OUT" "table '조건이 맞을 때만 고치는 낱말': 56 rows, heading says 56"
assert_contains "lexicon.md: every row has an ID, a headword, when to change, when to keep and how" "$KD_OUT" "rows without five filled cells: none"
assert_contains "lexicon.md: no arrow, dash, middle dot, slash or plus sign (K-6 and J-3 of its own skill)" "$KD_OUT" "glyphs: none"
KD_LEX_TEXT=$(cat "$KD_LEX" 2>/dev/null)
assert_contains "lexicon.md: a word rule of the author wins where both name a word" "$KD_LEX_TEXT" '글쓴이가 정한 낱말 규칙(`patterns.md`의 D-8, D-9, D-10)과 겹치는 낱말은 그 규칙을 따른다.'
assert_contains "lexicon.md: a headword is never newly written" "$KD_LEX_TEXT" "윤문하면서 이 목록의 표제어를 새로 넣지 않는다."
assert_contains "lexicon.md: a word is read in its context, not replaced in bulk" "$KD_LEX_TEXT" "낱말을 일괄로 바꾸지 않고 문맥을 읽는다."
assert_contains "lexicon.md: names the word list it condenses" "$KD_LEX_TEXT" "어휘 사전 1.5(2026-12-09, 197개)"
# One count of words wherever it is quoted
assert_contains "count: SKILL.md says 197 words" "$KD_BODY" '낱말 197개의 점검 목록은 `references/lexicon.md`에 있다'
assert_contains "count: README English says a 197-word checklist" "$KD_README_EN" "98 patterns and a 197-word checklist"
assert_contains "count: README Korean says 낱말 점검 목록 197개" "$KD_README_KO" "낱말 점검 목록 197개"
assert_contains "count: skills/CLAUDE.md says 197 words" "$(grep '^| `kor-deslop/` |' skills/CLAUDE.md)" '`references/lexicon.md` (197 words'
assert_contains "count: CLAUDE.md says 197 words in two tables" "$(tr '\n' ' ' < CLAUDE.md | tr -s ' ')" '`references/lexicon.md` (197 words in two tables'
for kd_f in docs/architecture.md docs/reference/agent-llm.md; do
    assert_not_contains "count: $kd_f no longer says 115 words" "$(grep 'kor-deslop' "$kd_f")" "115"
    assert_eq "count: $kd_f says 197 in both languages" "2" "$(grep 'kor-deslop' "$kd_f" | grep -c '197')"
done
# SKILL.md: where the list is read and what wins
assert_contains "kor-deslop SKILL.md: both reference files are read once at the start" "$KD_BODY" "작업을 시작할 때 둘을 한 번씩 읽는다."
assert_contains "kor-deslop SKILL.md priority 3: the author's word rules win over the word list" "$KD_BODY" \
    '어휘 점검 목록(`references/lexicon.md`). 둘이 겹치면 패턴 목록의 작성자 낱말 규칙(D-8, D-9, D-10)을 따른다'
KD_SUB=$(grep -m1 -F -- '- **빼기 전용**' "$KD_SKILL" || true)
assert_contains "kor-deslop SKILL.md: a D row or a headword is never newly written" "$KD_SUB" "는 지울 대상이므로 고치면서 새로 쓰지 않는다."
assert_contains "kor-deslop SKILL.md: no source, date or causal path is made up" "$KD_SUB" "출처, 시점, 인과의 경로처럼 원문에 없는 내용을 지어내 빈자리를 채우지 않는다."
assert_contains "kor-deslop SKILL.md step 3: S2 follows the condition of its row" "$KD_BODY" "S2는 문서 안에서 반복될 때(행에 조건이 있으면 그 조건일 때) 밀도를 낮추고"
assert_contains "kor-deslop SKILL.md step 3: the word list is read after the patterns, only for words the text holds" "$KD_BODY" \
    "이어서 어휘 점검 목록의 표제어가 원문에 있는지 찾아, 있는 낱말만 그 행의 조건대로 본다."
assert_contains "kor-deslop SKILL.md self-check 6: D rows, headwords and connective commas do not grow" "$KD_BODY" \
    "패턴 목록의 D 항목과 어휘 점검 목록의 표제어, 연결어미 뒤 쉼표가 원문보다 늘지 않았는가"

# --- The source note and the notice: the commit that was read, and the five differences kept on purpose ---
KD_SRC=$(sed -n '/^## 출처/,$p' "$KD_SKILL")
for kd_t in '2026-12-16에 그 저장소의 main(`2b38e63`, 2026-12-15)까지 읽고 맞췄다.' \
            "같은 저작물의 어휘 사전 1.5를 압축했다." \
            "마지막 릴리스는 v2.5.4(2026-12-09)이고 그 뒤의 변경은 아직 릴리스되지 않은 것이다." \
            "원본과 다른 곳은 다섯 가지다." \
            "C-11(연결어미 뒤 쉼표)은 원본이 1,000자에 네 개 이상일 때만 절반쯤 덜어 내도록 바꾼 뒤에도 작성자의 규칙대로 모두 지운다." \
            '어휘 점검 목록의 "레이어"(WEB-010)는 원본이 되풀이될 때 "측면"이나 "층"으로 바꾸게 하지만 기술 구조의 구분이면 작성자의 교정(2026-12-15)대로 "레이어"로 둔다.' \
            "D-8, D-9, D-10과 K 항목은 이 플러그인 작성자의 규칙이고, 원본의 D-8부터 D-14까지는 여기서 D-11부터 D-17까지다." \
            'A-1("~에 대해")과 A-10("~할 수 있다")은 원본이 기본 보존으로 바꾼 뒤에도 작성자의 규칙대로 고친다.' \
            "원본이 보류한 A-17은 옮기지 않았다." \
            "패턴이나 낱말을 고칠 때는 먼저 원본의 그 항목을 다시 읽는다."; do
    assert_contains "kor-deslop source note: $kd_t" "$KD_SRC" "$kd_t"
done
KD_NOTICE_TEXT=$(cat "$KD_NOTICE" 2>/dev/null)
for kd_t in '2026-12-08에 main의 `382d899`(2026-12-05)까지 읽고 맞췄다.' \
            "새로 옮긴 패턴은 A-20부터 A-24, C-13, F-7, I-7과 원본의 D-8부터 D-14(여기서는 D-11부터 D-17)이고" \
            "처방을 맞춘 패턴은 A-10, A-11, A-16, C-10, C-11, E-2, G-1, G-2, G-3, H-1, H-3, H-4다." \
            '2026-12-16에 main의 `2b38e63`(2026-12-15)까지 다시 읽고 맞췄다. 마지막 릴리스는 v2.5.4(2026-12-09)이고 그 뒤의 변경은 릴리스되지 않은 것이다.' \
            "어휘 사전 1.5의 새 낱말 82개를 옮겼다. 자체 점검의 변경률 기준에는 짧은 글의 기준(공백을 뺀 150자 이하는 55%와 75%, 400자까지 글자 수에 비례해 30%와 50%)을 더했다." \
            'references/lexicon.md는 `skills/humanize-korean/references/lexicon.json` 1.5(2026-12-09, 197개)에서' \
            "C-11은 원본이 1,000자에 네 개 이상일 때만 절반쯤 덜어 내도록 바꾼 뒤에도 작성자의 규칙대로 연결어미 바로 뒤의 쉼표를 모두 지운다." \
            '어휘 점검 목록의 "레이어"(WEB-010)는 기술 구조의 구분이면 작성자의 교정(2026-12-15)대로 그대로 쓰고 "층"으로 바꾸지 않는다.' \
            "A-1과 A-10은 작성자의 규칙대로 고치며 원본의 기본 보존을 따르지 않는다."; do
    assert_contains "notice: $kd_t" "$KD_NOTICE_TEXT" "$kd_t"
done
assert_contains "NOTICE.md: the kor-deslop row names the commit that was read" "$(grep '^| `skills/kor-deslop/` |' NOTICE.md)" 'read up to main `2b38e63` on 2026-12-16'
assert_not_contains "notice: no sentence says that nothing was released after v2.4.8" "$KD_NOTICE_TEXT" "v2.4.8 뒤의 변경은 릴리스되지 않은 것이다."
assert_contains "reference-sources.json: the note names the two differences added on 2026-12-16" "$(cat scripts/reference-sources.json)" \
    "C-11 removes every comma right after a connective ending where the source now acts only at four or more per 1,000 characters and removes about half. WEB-010 of the word list leaves 레이어 for a level of an architecture"

# --- The update of 2026-12-16: lexicon 1.5 of the source (68 WEB words from a web survey, 14 ISS words from issue reports) ---
KD_OUT=$(python3 -I - "$KD_LEX" <<'PY' 2>&1
import re, sys
sec, where = None, {}
for line in open(sys.argv[1], encoding="utf-8").read().splitlines():
    if line.startswith("## "):
        sec = re.sub(r" \(\d+개\)$", "", line[3:])
    m = re.match(r"^\| ((?:WEB|ISS)-[0-9]+) \|", line)
    if m:
        where[m.group(1)] = (sec, line)
print("WEB %d, ISS %d" % (sum(i.startswith("WEB-") for i in where), sum(i.startswith("ISS-") for i in where)))
print("under a condition: %s" % (" ".join(sorted(i for i in where if where[i][0] == "조건이 맞을 때만 고치는 낱말")) or "none"))
comma = re.compile(r"[가-힣](?:고|며|지만|면서|아서|어서|해서),")
hits = [m.group(0) for _, l in where.values() for m in comma.finditer(l) if m.group(0) not in ("수고,", "보고,")]
print("comma after a connective ending: %s" % (" ".join(hits) or "none"))
PY
)
assert_contains "lexicon.md: the 68 WEB words and the 14 ISS words of lexicon 1.5" "$KD_OUT" "WEB 68, ISS 14"
assert_contains "lexicon.md: of the new words only WEB-003 and WEB-010 are fixed under a condition" "$KD_OUT" "under a condition: WEB-003 WEB-010"
assert_contains "lexicon.md: no new row writes a comma right after a connective ending (C-11 of its own skill)" "$KD_OUT" "comma after a connective ending: none"
kd_lex_row() { grep -m1 -E "^\| $1 \|" "$KD_LEX" || true; }
assert_contains "lexicon.md WEB-010: 레이어 for a level of a technical structure is not swapped for 층" "$(kd_lex_row WEB-010)" '기술 구조의 구분을 가리키는 "레이어"는 "층"으로 바꾸지 않는다.'
assert_contains "lexicon.md WEB-010: points to the table of context corrections" "$(kd_lex_row WEB-010)" '`patterns.md`의 "문맥에 따라 달라지는 교정 예"'
assert_not_contains "lexicon.md WEB-010: 층 is not offered as a replacement" "$(kd_lex_row WEB-010)" '"측면", "층"'
assert_contains "lexicon.md: a context correction of the author wins where both name a word" "$KD_LEX_TEXT" \
    '글쓴이가 문맥에 따라 정한 표현(`patterns.md`의 "문맥에 따라 달라지는 교정 예")과 겹치는 낱말은 그 교정을 따른다.'
assert_contains "lexicon.md WEB-099: a whole sentence is reported as a candidate and not deleted" "$(kd_lex_row WEB-099)" "삭제 후보로 알린다. 문장 전체는 직접 지우지 않는다."
assert_contains "lexicon.md WEB-038: the replacement follows the author's word rule for 계약" "$(kd_lex_row WEB-038)" '"요구 사항", "조건", "기준"'
assert_contains "lexicon.md WEB-028: the author's D-10 comes first" "$(kd_lex_row WEB-028)" "D-10을 따른다."
assert_contains "lexicon.md WEB-076: 결국 is not put in its place" "$(kd_lex_row WEB-076)" '"결국"으로 바꾸지 않는다.'

# Self-check 2: the bound for a short text, with the example worked out from the numbers of the sentence
KD_OUT=$(python3 -I - "$KD_SKILL" "$KD_HC" <<'PY' 2>&1
import re, sys
skill = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"공백을 뺀 글자 수가 (\d+)자 이하이면 (\d+)%를 넘을 때 경고하고 (\d+)%를 넘을 때 다시 만든다\. "
              r"(\d+)자와 (\d+)자 사이에서는 글자 수에 비례해 (\d+)%와 (\d+)%까지 낮춘다\((\d+)자이면 ([\d.]+)%와 ([\d.]+)%\)", skill)
if not m:
    print("sentence: missing")
else:
    full, warn_s, stop_s, full2, end, warn, stop, n, ex_w, ex_s = [float(x) for x in m.groups()]
    t = (n - full) / (end - full)
    print("sentence: found")
    print("numbers %d %d %d %d %d %d, the same start %s" % (full, end, warn_s, stop_s, warn, stop, full == full2))
    good = abs(warn_s + (warn - warn_s) * t - ex_w) < 1e-9 and abs(stop_s + (stop - stop_s) * t - ex_s) < 1e-9
    print("example %s" % ("ok" if good and full < n < end else "wrong"))
hc = open(sys.argv[2], encoding="utf-8").read()
same = "공백을 뺀 글자 수가 150자 이하인 글은 55%와 75%를 기준으로 하고 400자까지 글자 수에 비례해 30%와 50%로 낮춘다" in hc
print("checklist: %s" % ("same" if same else "differs"))
PY
)
assert_contains "kor-deslop self-check 2: the bound for a short text is stated" "$KD_OUT" "sentence: found"
assert_contains "kor-deslop self-check 2: 150 and 400 characters, 55% and 75%, 30% and 50% (the values of the source)" "$KD_OUT" "numbers 150 400 55 75 30 50, the same start True"
assert_contains "kor-deslop self-check 2: the example of the sentence follows from its numbers" "$KD_OUT" "example ok"
assert_contains "humanize-checklist.md: the change-rate guard gives the same bound for a short text" "$KD_OUT" "checklist: same"

# The context corrections of 2026-12-15: examples of patterns.md, no pattern row and no word rule
KD_CTX=$(sed -n '/^### 문맥에 따라 달라지는 교정 예/,/^## /p' "$KD_PATTERNS")
assert_contains "patterns.md context table: 세 층으로 becomes 3개 레이어로 (the sentence that was corrected)" "$KD_CTX" \
    "| 칩, 인스턴스, 클러스터의 세 층으로 정리했습니다 | 칩, 인스턴스, 클러스터의 3개 레이어로 정리했습니다 |"
assert_contains "patterns.md context table: 문서끼리 값이 다른 곳 becomes 참조 문서의 값이 다른 곳" "$KD_CTX" \
    "| 문서끼리 값이 다른 곳은 본문에 밝혔습니다 | 참조 문서의 값이 다른 곳은 본문에 밝혀두었습니다 |"
assert_contains "patterns.md context table: 고르는 일 becomes 선택하는 일" "$KD_CTX" "GPU 인스턴스를 선택하는 일"
assert_contains "patterns.md context table: SQL 문장 becomes SQL 문 (2026-12-18)" "$KD_CTX" \
    "| 라우팅 계층이 SQL 문장을 받아 전달합니다 / 같은 문장을 실행하면 | 라우팅 계층이 SQL 문을 받아 전달합니다 / 같은 SQL 문을 실행하면 |"
# The corrections of 2026-12-26 on a post about a forecast model
for kd_w in '| 모은 이력에서도 | 수집한 이력에서도 |' '| 시계열마다 모델을 학습하고 관리할 사람은 많지 않습니다 | 시계열마다 모델을 학습하고 관리할 인력은 많지 않습니다 |' \
            '| 네 리전의 가격 | 4개 리전의 가격 |' '| 남은 질문은 비용을 낼 만큼인지 확인하는 것이었습니다 | 남은 과제는 비용을 낼 만큼인지 확인하는 것이었습니다 |' \
            '| 비교 대상에 따라 크게 달라 보이므로 / 예측을 돌려주므로 | 비교 대상에 따라 크게 차이가 생기기 때문에 / 예측을 돌려주기 때문에 |'; do
    assert_contains "patterns.md context table (2026-12-26): $kd_w" "$KD_CTX" "$kd_w"
done
assert_contains "patterns.md context table: a sentence of prose keeps 문장" "$KD_CTX" "글을 이루는 문장은 그대로 둔다."
assert_contains "patterns.md context table: a stacked 층 keeps its word" "$KD_CTX" "실제로 쌓은 층의 수는 “세 층”으로 둔다."
assert_contains "patterns.md context table: a word is not counted as an error by itself" "$KD_CTX" "낱말 자체를 오류로 세지 않는다."
assert_not_contains "patterns.md context table: no middle dot (K-6)" "$KD_CTX" "·"
assert_eq "patterns.md context table: its rows carry no pattern ID" "0" "$(printf '%s\n' "$KD_CTX" | grep -cE '^\| [A-K]-[0-9]+ \|')"
assert_contains "kor-deslop SKILL.md: a word is not replaced in other sentences" "$KD_BODY" "같은 낱말을 다른 문장까지 일괄 치환하지 않는다."

# --- humanize-checklist.md of aws-blog-skills quotes rows of patterns.md: same ID, same severity ---
KD_OUT=$(python3 -I - "$KD_PATTERNS" "$KD_HC" <<'PY' 2>&1
import re, sys
row = re.compile(r"^\| ([A-K]-[0-9]+) \|(?: (S[123]) \|)?", flags=re.M)     # a K row carries no severity
ours = dict(row.findall(open(sys.argv[1], encoding="utf-8").read()))
quoted = row.findall(open(sys.argv[2], encoding="utf-8").read())
print("quoted %s" % ("some" if len(quoted) > 30 else "too few: %d" % len(quoted)))
print("unknown: %s" % (" ".join(i for i, _ in quoted if i not in ours) or "none"))
print("severity differs: %s" % (" ".join(i for i, s in quoted if i in ours and ours[i] != s) or "none"))
PY
)
assert_contains "humanize-checklist.md: its rows are read" "$KD_OUT" "quoted some"
assert_contains "humanize-checklist.md: every row it quotes is a row of patterns.md" "$KD_OUT" "unknown: none"
assert_contains "humanize-checklist.md: a quoted row has the severity of patterns.md" "$KD_OUT" "severity differs: none"
for kd_id in A-20 A-21 A-22 A-24 C-13 D-10 D-11 D-12 D-13 D-14 D-17 F-7; do
    grep -qE "^\| $kd_id \|" "$KD_HC" && pass "humanize-checklist.md: quotes $kd_id" || fail "humanize-checklist.md: quotes $kd_id" "no row"
done
assert_contains "humanize-checklist.md D-10: the nine words, fixed by the table of style.md and caught as HARD" "$(grep -m1 -E '^\| D-10 \| S1 \|' "$KD_HC" || true)" \
    '사물이나 추상 개념에 붙인 "갈린다", "가르는", "조용히", "무너지다", "터지다", "짚다", "닫힌다", "점유한다", "배선한다" | style.md 금지어 표의 대체 표현으로. `lint_prose.py`가 HARD로 잡음'
assert_contains "humanize-checklist.md D-10: the second batch follows the same table" "$(grep -m1 -E '^\| D-10 \| S1 \|' "$KD_HC" || true)" \
    '둘째 묶음("뜨다", "띄우다", "깨지다", "닿다", "잡히다", "담다", "지키다", "그린 것")도 같음'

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
