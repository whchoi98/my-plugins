#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Sweep an AWS Korea Tech Blog Markdown draft for prohibited words and AI-tell patterns.

Usage: python3 lint_prose.py <draft.md>
Exit code 1 when a hard-prohibited term, an emoji or a sentence over 140 characters is found (so it can gate packaging).
The term lists mirror references/style.md and humanize-checklist.md; when a rule is added there, add it here too.
Tables, code blocks, image lines, frontmatter and the author bio are excluded from the sweep;
the title (H1/frontmatter) is excluded from the dash check only.
"""
import io, re, sys

HARD = [  # term, replacement hint
    ("레버", "해법, 수단, 방법"),
    ("실측", "측정, 측정값, 직접 측정한 (2026-11-11 확정)"),
    ("돌린다", "실행한다"), ("돌립니다", "실행합니다"), ("돌아가", "실행되"),
    ("·", "쉼표나 와, 과, 및 (다이어그램 텍스트만 슬래시)"),
    ("—", "하이픈/쉼표/문장 분리"), ("–", "하이픈/쉼표/문장 분리 (제목 제외)"),
    ("낭비 절감", "비용 절감"),
    ("붙는다", "과금됩니다/부과됩니다"), ("붙습니다", "과금됩니다/부과됩니다"),
    ("암시적 캐싱", "묵시적 캐싱(Implicit Prompt Caching)"),
    ("미국 본토", "미국 리전"),
    ("변경 기록", "Changelog (영어 그대로 쓴다, 2026-11-17 확정)"), ("변경기록", "Changelog (영어 그대로 쓴다, 2026-11-17 확정)"),
    ("제어 평면", "컨트롤 플레인 (2026-11-21 확정)"), ("제어평면", "컨트롤 플레인 (2026-11-21 확정)"),
    ("문서가 짚는", "직접 서술"), ("문서가 안내합니다", "직접 서술"),
    ("다음과 같습니다", "도입구 삭제"), ("크게 세 가지", "도입구 삭제"),
    ("하세요", "~하는 것을 권고합니다"),
    ("쓸 수 있", "사용할 수 있"), ("씁니다", "사용합니다"), ("쓰면", "사용하면"),
    ("4쪽", "내용 지칭"), ("앞서 ", "내용 지칭 (섹션 번호 참조 여부 확인)"),
]

# 예외가 있어 정규식으로 잡는 HARD 규칙
HARD_RE = [
    (r"계약", "요구 사항, 조건, 기준 (contract 직역, 2026-10-24 확정)"),
    # 독립된 낱말 "축"(두 축, 평가 축)과 붙여 쓴 "평가축", "핵심축"만 잡는다. x축, 가로축, 압축, 축소, 축약은 제외
    (r"(?<![가-힣A-Za-z])(?<![A-Za-z] )축(?=[은는이가을를의에과와도으만]|[^가-힣]|$)|(?:평가|핵심|중심|성장|분석|비교|전략)축", "기준, 방식, 관점, 측면 (axis 직역, 2026-10-24 확정, 제외 범위 2026-11-11 정리)"),
    # 번호가 붙은 절은 항상 위치 참조, 장과 챕터는 조사가 붙어 위치를 가리킬 때만 참조로 본다("슬라이드 12장을 만들었습니다", "챕터 3개"는 개수)
    (r"\d+(?:\.\d+)*절|\d+장(?=의|에서|에 )|\d+챕터(?=의|에서|에 )|챕터 \d+(?:\.\d+)*(?=의|에서|에 )", "섹션 번호 참조 금지, 내용으로 지칭 (2026-10-28 확정)"),
    # 글의 한 부분을 가리키는 낱말 "절"(이 절, 다음 절, 절 제목, 절마다)만 잡는다. 번호가 붙은 "3.1절"은 위의 번호 참조 규칙이 잡는다.
    # 절차, 절반, 조절, 적절, 관형절 같은 합성어와 SQL의 "WHERE 절"처럼 영어 낱말 뒤에 오는 절은 제외
    (r"(?<![가-힣A-Za-z0-9])(?<![A-Za-z`] )절(?:은|이|을|의|에|에서|에는|에서는|로|과|만|마다|별|부터|까지|들)?(?![가-힣])", "챕터, 장 (2026-11-18 확정)"),
    # 견주다의 활용형(견주어, 견줘, 견준, 견줄, 견줍니다). "의견주신"처럼 앞 낱말에 붙은 것은 제외
    (r"(?<![가-힣])견[주줍줘줬준줄줌]", "비교하다 (2026-11-18 확정)"),
    # "대가가 있다"(얻는 것과 잃는 것이 함께 있다는 뜻)의 활용형. "시간대가 있고", "기대가 있습니다"처럼 앞 낱말에 붙은 것은 제외
    (r"(?<![가-힣])대가가\s?있", "트레이드 오프가 있다 (2026-11-22 확정)"),
    # 사물이나 추상 개념에 붙인 비유 동사와 부사 아홉 가지 (2026-12-08 확정, kor-deslop D-10). 일어난 일을 그대로 가리키는 말로 쓴다.
    # techblogs의 check_post.py가 같은 정규식으로 표와 캡션을 본다.
    # 갈리다의 활용형. 엇갈리다, 헷갈리다처럼 앞 낱말에 붙은 것은 제외
    (r"(?<![가-힣])갈(?:린다|립니다|리는|렸|릴|리고|리며|리면|리지|려)", "달라지다, 나뉘다, 결정되다 (2026-12-08 확정)"),
    # 목적어 뒤의 가르다(성패를 가르는, 둘을 가른다). 가르치다는 제외
    (r"[을를]\s?(?:가르[는고며면지기]|가른다|가른(?=\s)|가릅니다|갈랐)", "결정하다, 나누다, 구분하다 (2026-12-08 확정)"),
    (r"조용히|조용한\s(?:실패|오류|장애|변화|혁명)", "오류나 경고 없이, 알림 없이. 뜻이 더해지지 않으면 삭제 (2026-12-08 확정)"),
    (r"무너[지진질졌집져뜨트]", "성립하지 않는다, 크게 떨어진다, 동작하지 않는다 (2026-12-08 확정)"),
    # 터지다, 터뜨리다의 활용형. "클러스터지만", "데이터진"처럼 앞 낱말에 붙은 것은 제외
    (r"(?<![가-힣])터[지진질졌집져뜨트]", "발생하다, 생기다, 드러나다 (2026-12-08 확정)"),
    # 짚다의 활용형. 되짚다는 제외하고, "문서가 짚는"은 위의 HARD가 잡는다
    (r"(?<![가-힣])(?<!문서가 )짚[어고는었을자으은습지기]", "확인하다, 설명하다, 지적하다. 도입구면 삭제 (2026-12-08 확정)"),
    # 글, 논의, 문장, 질문을 두고 쓴 닫다와 닫히다. 연결, 파일, 창, 포트, 이슈를 닫는 것과 "정말로 닫힌다"는 제외
    (r"(?<![가-힣])(?:질문|문장|물음|한 줄|한마디|결론|말)(?:\s?(?:하나|한 개))?(?:으로|로)\s?닫[히힌힙힐혔혀는았아습으을고]"
     r"|(?<![가-힣])(?:글|논의|이야기|문단|단락|챕터|본문|설명|발표)[을를은는이가]\s?닫[히힌힙힐혔혀는았아습으을고]", "끝난다, 마무리한다, 정리된다 (2026-12-08 확정)"),
    # 점유하다, 배선하다의 활용형. 점유율과 명사 배선은 제외
    (r"점유(?:하|한|해|했|합|됩|되|된|됐)", "차지하다, 사용하다 (2026-12-08 확정)"),
    (r"배선(?:하|한|해|했|합|됩|되|된|됐)", "연결하다, 설정하다 (2026-12-08 확정)"),
]

# 공개된 모델 파일을 가리키는 "가중치"는 "오픈웨이트"로 쓴다 (2026-12-06 확정). 라우팅 가중치처럼 다른 뜻으로도 쓰는 낱말이라
# 오픈웨이트 모델을 다루는 글(OPEN_WEIGHT_DOC의 낱말이 하나라도 있는 글)에서만 잡는다. 그런 글에서도 라우팅과 채점의 가중치,
# 양자화를 설명하는 "가중치와 활성값"은 제외한다. techblogs의 check_post.py가 같은 정규식 두 개로 표와 캡션을 본다
OPEN_WEIGHT_DOC = re.compile(r"오픈\s?웨이트|open[- ]?weights?|Hugging Face|허깅\s?페이스", re.I)
OPEN_WEIGHT_RE = (r"(?<!라우팅 )(?<!트래픽 )(?<!채점 )가중치(?! 기반)(?! 라우팅)(?! 분산)(?!와 활성값)",
                  "오픈웨이트, 처음 한 번은 오픈웨이트(OpenWeight). 공개된 모델 파일을 가리킬 때 (2026-12-06 확정)")

# 이모지: 그림 문자, 날씨와 표지 기호, 체크와 가위표, 별, 키캡. 뒤따르는 변형 선택자(U+FE0F)는 같은 글자로 센다.
# 프롬프트 기호(U+276F), 원 숫자(U+2776~), 저작권과 상표 기호, 화살표(U+2192)는 이모지로 보지 않는다.
# 표와 코드 블록은 검사 범위 밖이므로 표의 상태 표시는 잡지 않는다 (style.md "AI 슬롭", 2026-11-29 추가)
EMOJI_RE = re.compile(
    "(?:[\U0001F000-\U0001FAFF\u2600-\u26FF\u2700-\u2767\u2795-\u2797\u27A1\u27B0\u27BF"
    "\u231A\u231B\u23E9-\u23F3\u23F8-\u23FA\u2B05-\u2B07\u2B1B\u2B1C\u2B50\u2B55]"
    "|[0-9#*]\uFE0F?\u20E3)\uFE0F?")

SENT_WARN, SENT_HARD = 120, 140  # 2026-11-01 확정: 120자 초과는 분리 검토, 140자 초과는 반드시 분리

COUNT = [  # pattern, threshold, note
    (r"를 통해|을 통해", 3, "번역투 A-2"),
    (r"에 대해", 2, "번역투 A-1"),
    (r"할 수 있습니다", 4, "A-10 단언으로"),
    (r"^(또한|따라서|즉|나아가|아울러|게다가|더욱이)[ ,]", 5, "문두 접속사 H-1"),
    (r"결론적으로|요약하면|정리하자면|이를 통해|[라다]고 할 수 있", 3, "결산 lexicon D-1"),
    (r"시사하는 바|주목할 만|매우 중요", 1, "의의 과장 D-2"),
    (r"혁신적|획기적|압도적|파격적|폭발적|전례 없는|강력한|완벽한|막강한|대대적", 1, "hype D-4"),
    (r"가 아니라 ", 2, "대구 C-8"),
    (r"가지고 있", 1, "A-7"),
    (r"되어진|지게 된", 1, "이중 피동 A-8"),
    (r"에 의해", 1, "A-9"),
    (r"것입니다", 3, "형식명사 I-3"),
    # 2026-11-01 추가 (kor-deslop 기준)
    (r"에 있어(서)?", 0, "번역투 A-3"),
    (r"라는 점에서|와 관련하여|과 관련하여|에 기반하여|을 바탕으로|를 바탕으로", 2, "번역투 A-4~A-6"),
    (r"을 위해|를 위해", 3, "목적절 A-11"),
    (r"이루어[지집졌]|만들어[지집졌]", 2, "자동 피동 A-12"),
    (r"^그리고[ ,]", 1, "문두 그리고 A-14"),
    (r"에서의|에로의|으로의|으로부터의|로부터의", 1, "이중 조사 A-19"),
    (r"(?i)\b(seamless|robust|leverage)\b", 0, "광고성 영어 B-2"),
    (r"라고 알려진|로 일컬어지는", 0, "B-4"),
    (r"이 (섹션|절|장|챕터)에서는", 0, "헤딩 아래 안내문 C-6"),
    (r"^\d\) ", 0, "괄호 번호 C-9"),
    (r"을 넘어 |를 넘어 ", 1, "변환 공식 D-7"),
    (r"매우 |정말 |대단히 |극히 ", 3, "정도부사 F-1"),
    (r"작업을 진행|을 진행했|를 진행했|을 진행합|를 진행합", 1, "명사화 F-4"),
    (r"양쪽 모두|장점도 있지만|신중하게|균형", 4, "균형 어휘 G-3"),
    (r"^(하지만|그러나)[ ,]", 3, "역접 H-2"),
    (r"^이는 |^이 점에서", 3, "지시 반복 H-3"),
    (r"이 필요합니다|가 필요합니다", 2, "I-5 주어와 동사로"),
    (r"능력", 2, "I-6"),
    # 2026-11-29 추가 (style.md "AI 슬롭"). 횟수만 알리고 종료 코드는 바꾸지 않는다
    (r"→", 0, "문장 안의 화살표 K-6"),
    # 명사 끝의 "고"(창고, 광고, 보고)를 피하려고 자주 쓰는 어간 뒤의 -고와 -며만 본다
    (r"(?:지만|면서|[하되이으]며|[하되이있없않]고),\s", 0, "연결어미 뒤 쉼표 C-11"),
    (r"살펴보겠습니다|알아보겠습니다|알아보도록 하겠습니다|도움이 되셨길 바랍니다|도움이 되(?:셨기|었기|기)를 바랍니다|궁금한 점은 말씀해 주세요|궁금한 점이 있으시면", 0, "상투적 도입과 맺음 K-1"),
]


BOLD_RE = re.compile(r"\*\*[^*\n]+\*\*")
LIST_MARK_RE = re.compile(r"^\s*(?:[-*]|\d+\.)\s+")


def mid_bold(body):
    """Bold that is not the first thing of a paragraph or a list item.

    voice.md (2026-12-07): the first sentence of a paragraph and the label of a list item may be bold;
    a word in the middle of a sentence may not. Only the second kind is counted (J-1).
    """
    return sum(1 for line in body.splitlines()
               for m in BOLD_RE.finditer(LIST_MARK_RE.sub("", line)) if m.start() > 0)


def body_text(md):
    md = re.sub(r"^---.*?---\n", "", md, flags=re.S)
    md = md.split("## 저자 소개")[0]
    md = re.sub(r"```.*?```", "", md, flags=re.S)
    lines = [l for l in md.splitlines() if not l.startswith("|") and not l.startswith("![")]
    return "\n".join(lines)


def prose_only(body):
    """Drop headings, captions, byline and reference-list links for sentence-level checks."""
    keep = []
    for l in body.splitlines():
        if l.startswith("#") or l.startswith("*표 ") or l.startswith("*그림 ") or l.startswith("by WOO") or l.startswith("- ["):
            continue
        keep.append(l)
    return "\n".join(keep)


def main(path):
    md = io.open(path, encoding="utf-8").read()
    body = body_text(md)
    body_no_title = prose_only(body)
    bad = 0
    print(f"== {path}")
    for term, hint in HARD:
        src = body_no_title if term in ("—", "–") else body
        n = src.count(term)
        if n:
            bad += 1
            print(f"  [HARD] {term!r} ×{n} → {hint}")
            for m in re.finditer(re.escape(term), src):
                ctx = src[max(0, m.start()-30): m.end()+30].replace("\n", " ")
                print(f"         …{ctx}…")
    for pat, hint in HARD_RE + ([OPEN_WEIGHT_RE] if OPEN_WEIGHT_DOC.search(body) else []):
        ms = list(re.finditer(pat, body_no_title))
        if ms:
            bad += 1
            print(f"  [HARD] /{pat}/ ×{len(ms)} → {hint}")
            for m in ms:
                ctx = body_no_title[max(0, m.start()-30): m.end()+30].replace("\n", " ")
                print(f"         …{ctx}…")
    ems = list(EMOJI_RE.finditer(body))
    if ems:
        bad += 1
        print(f"  [HARD] 이모지 ×{len(ems)} → 삭제 (style.md AI 슬롭. 표와 코드 블록은 검사하지 않음)")
        for m in ems:
            ctx = body[max(0, m.start()-30): m.end()+30].replace("\n", " ")
            print(f"         …{ctx}…")
    for pat, th, note in COUNT:
        n = len(re.findall(pat, body, flags=re.M))
        flag = "!" if n > th else " "
        if n:
            print(f"  [{flag}] {pat} ×{n} (임계 {th}) {note}")
    n = mid_bold(body)
    if n:
        print(f"  [!] 문장 중간의 볼드 ×{n} (임계 0) J-1 (문단 첫머리의 요지 문장, 목록 라벨, 저자 소개 제외)")
    # long sentences: 줄(문단, 불릿) 단위로 나눈 뒤 문장 부호로 자른다. 링크는 표시 텍스트, 인라인 코드는 내용만 센다.
    # 볼드 표시(**)는 글자로 세지 않는다: 굵은 요지 문장("**…합니다.** 다음 문장")이 뒤 문장과 한 문장으로 묶이지 않게 한다
    sents = []
    for line in prose_only(body).splitlines():
        line = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", line)
        line = LIST_MARK_RE.sub("", line).replace("`", "").replace("**", "").strip()
        sents += [x.strip() for x in re.split(r"(?<=[.?!])\s+", line) if x.strip()]
    hard_long = [x for x in sents if len(x) > SENT_HARD]
    warn_long = [x for x in sents if SENT_WARN < len(x) <= SENT_HARD]
    if hard_long:
        bad += 1
        print(f"  [HARD] {SENT_HARD}자 초과 문장 {len(hard_long)}개 → 반드시 분리 (style.md 문장 원칙)")
        for x in hard_long:
            print(f"      ({len(x)}자) {x[:90]}…")
    if warn_long:
        print(f"  [!] {SENT_WARN}자 초과 문장 {len(warn_long)}개 → 분리 검토")
        for x in warn_long:
            print(f"      ({len(x)}자) {x[:90]}…")
    print(f"  chars={len(md)}  hard_findings={bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
