#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Check a techblogs report page (and its front matter file) against the template rules.

Usage: python3 check_post.py <slug>-report.html [--front <slug>.md] [--blog <blog-repo>] [--dump-ko FILE] [--urls FILE]
       python3 check_post.py ko.body.html --dump-ko FILE        (fragment: text dump only)
       python3 check_post.py --recent <blog-repo>                (the three most recent posts, before a storyline is chosen)

ERROR lines are rule violations and make the exit code 1. WARN lines need a human decision.
--front   front matter file to check (default: <slug>.md next to the report, when it exists)
--blog    blog repository; the category and icon are checked against its _config.yml and assets/icons, the posts to
          read next and the parts of a series are looked up there, and a new post is set next to the three most recent
          posts (opening sentence, chapters, figures, date)
--dump-ko write the Korean text as Markdown for lint_prose.py (tables and code are left out)
--urls    write every outside link of the page (not the canonical link), one per line, for check_urls.py
--recent  no check: print the date, the storyline and the chapter titles of the three most recent posts of the blog
"""
import os
import re
import runpy
import sys
from html.parser import HTMLParser

HERE = os.path.dirname(os.path.abspath(__file__))
TEMPLATE = os.path.join(HERE, "..", "assets", "template.html")
VOID = {"br", "img", "hr", "col", "input", "meta", "link", "wbr"}
HANGUL = re.compile(r"[가-힣]")
BANNED = {"·": "가운뎃점", "—": "엠 대시", "–": "엔 대시"}
LEAD_MAX = 2  # 배경 문단의 문장 수 (references/storylines.md의 "배경 문단")
PARA_MAX = 4  # 한 문단의 문장 수 (references/writing-rules.md의 "문단 길이", 2026-12-08 확정)
READ_CHARS_PER_MIN = 700  # 읽는 시간: 한국어 본문의 글자 수를 이 값으로 나눈다 (build_post.py와 같은 값)
MAX_MINUTES = 10  # 새 글 하나의 본문 층 읽는 시간 한도 (SKILL.md의 "본문 층의 읽는 시간 10분 이하로 쓰기")
TARGET_MINUTES = 7  # 목표로 하는 읽는 시간: 6~7분 (2027-01-02 확정). 넘으면 INFO로만 알린다
# 2층 구조(references/writing-rules.md의 "2층 구조", 2026-12-05 확정): 본문 층은 접는 상자(details.more)를 펼치지 않고 읽는
# 부분이다. 읽는 시간과 표 캡션 번호는 본문 층만 세고, 첫 챕터가 아닌 챕터는 제목 아래에 한 줄 요지(p.lede)를 둔다.
FOLD = ("details", "more")
LEDE_SENTENCES = 1  # 한 줄 요지의 문장 수
LEDE_MEASURES = 2  # 한 줄 요지에 쓰는 측정값의 수
LEDE_CHARS = 110  # 한 줄 요지의 길이(공백 포함 글자 수)
# 읽는 흐름(2027-01-02 확정): 서두는 짧게, 접는 상자는 적게, 글 끝에는 이어서 읽을 글을 둔다
THESIS_PARAS = 1  # 요약 문단의 문단 수: 소개, 인사이트, 결론을 한 문단에 쓴다 (references/storylines.md의 "전개")
FACTS_MAX = 3  # 요점(facts)의 수
FOLD_MAX = 2  # 한 챕터에 두는 접는 상자의 수 (references/writing-rules.md의 "접는 상자에 두는 것")
OPEN_MAX = 2  # 서두의 한 곳(요약 문단, 요점 하나, 목록 카드의 요약, 첫 챕터)에 쓰는 측정값의 수 (references/storylines.md의 "서두")
# 측정값: 시간, 비율, 토큰 수, 요청 수, 금액, 용량의 단위가 붙은 숫자. "5분 28초"처럼 이어진 것은 하나로 센다.
# 날짜(년, 월, 일), 버전(2.1.7), 물건의 개수(개, 대, 가지)는 단위 목록에 없어서 세지 않는다.
# 한 글자 단위(초, 분, 배, 건, 회, 원)는 숫자나 "만" 같은 자릿수 말에 붙은 것만 센다. 캡션의 "그림 1. 배치"와
# "버전 2 배포"는 측정값이 아니다.
_VALUE = (r"\d+(?:[.,]\d+)*(?:\s?(?:[kKM]|천|만|억))?"
          r"(?:\s?(?:ms|%|USD|KB|MB|GB|TB|rps|RPS|TPS|QPS|밀리초|퍼센트|토큰|달러|바이트|시간)"
          r"|(?:(?<=[kKM천만억])\s)?(?:초|분|배|건|회|원))")
MEASURE = re.compile(r"(?<![\w.])%s(?:\s%s)*" % (_VALUE, _VALUE))
# 글쓰기 규칙(references/writing-rules.md, 2026-11-29 확정)의 검사 값
TITLE_NUM_MAX = 2  # 숫자를 넣은 제목과 챕터 제목의 수 ("구조")
SPREAD_DIGITS = 3  # 같은 측정값이 여러 챕터에 있는지 볼 때 세는 값: 숫자가 이만큼 이상인 값만 ("2배"는 여러 뜻으로 쓰인다)
RECENT = 3  # 게시 전에 나란히 놓고 보는 최근 글의 수 ("발행과 운영")
SAME_HEAD = 10  # 도입 문장이 같다고 보는 길이: 공백을 뺀 앞이나 뒤의 글자 수
# 개수로 묶는 표현: "7가지", "세 단계", "3개의". 한 글자 단위(개, 종, 편, 곳)는 숫자에 붙고 뒤에 조사만 올 때 센다.
# "3개월"과 "2편집"은 세지 않는다.
COUNTED = re.compile(r"(?<![\w.])(?:(?:\d+|한|두|세|네|다섯|여섯|일곱|여덟|아홉|열)\s?(?:가지|단계|번째)"
                     r"|\d+\s?(?:개|종|편|곳)(?=[의를을가이는은로에와과만도]?(?![가-힣])))")
EMPHASIS = ("핵심", "근본적으로", "한눈에")  # 수치와 조건으로 바꿔 쓸 강조어 ("문장")
# 비유를 여는 정해진 문장("구조"). "더 쉽게 말해야"처럼 다른 뜻으로 이어지는 말은 세지 않는다.
ANALOGY_LEAD = re.compile(r"비유하면[^.?!]{0,30}(?:쉽습니다|보입니다|읽힙니다|나뉩니다)|쉽게 말(?:해|하면|하자면)(?![가-힣])")
# "비유"라는 낱말. "설비유지", "소비유형", "비유동 자산" 안의 두 글자는 세지 않는다.
ANALOGY = re.compile(r"(?<![가-힣])비유(?!동|클리드)")
NO_ANALOGY = "measure"  # 비유를 넣지 않는 스토리라인
# 챕터 제목(h2)과 작은 제목(h3)은 문장이 아니라 명사로 끝나는 구로 쓴다 ("챕터 제목과 작은 제목", 2026-12-03 확정).
# 새 글과 옮겨 싣는 글 모두에 적용한다.
# 문장형: 서술어("~합니다", "~한다", "~어요", "~세요", "~까", "~는가")나 문장 부호(? . !)로 끝나는 제목.
# "~기"("만들기")로 끝나는 제목은 명사형이므로 여기에 걸리지 않는다. "개요", "필요", "단가", "전문가", "인가(認可)"는
# 명사이므로 "~요"와 "~가"는 어미로 쓰이는 꼴만 적는다.
HEAD_SENTENCE = re.compile(r"(?:[가-힣]다|[가-힣](?:세요|나요|까요|네요|어요|아요|에요|예요|해요|지요|군요"
                           r"|는가|은가|인가|던가|른가|린가|한가|운가)|큰가|죠|까)$")
HEAD_NOUN = ("람다", "바다", "판다", "캐나다", "아젠다", "어젠다", "소다")  # "다"로 끝나는 명사는 문장으로 보지 않는다
BASIS_KO = ("직접 테스트", "문서 정리")  # 머리의 유형 줄이 시작하는 말 (build_post.py의 BASIS와 같은 값)
# 기능 테스트 글(references/storylines.md의 "기능 테스트 글", 2026-12-04 확정): build_post.py가 유형 줄에 적은 data-kind가
# "feature"인 글. 마지막 챕터에 사용 사례 표를 두고 그 표의 머리글에 이 말을 넣는다.
FEATURE = "feature"
USE_CASE = "사례"
RUNS = re.compile(r"\d+\s?(?:회|번|차례)")  # 유형 줄의 반복 횟수
# 챕터 번호(references/design-spec.md의 "챕터", 2026-12-06 확정): 번호는 제목 위에 따로 두지 않고 제목 앞에 같은 글꼴과
# 크기로 직접 쓴다(<h2>1. 제목</h2>). 번호는 1부터 순서대로이고 두 언어가 같다. 새 글은 첫 챕터에 번호를 붙이지 않는다.
CHAPTER_NO = re.compile(r"^(\d+)\.\s+(?=\S)")
# 고지(2026-12-06 확정): 이 블로그에 쓴 글은 머리의 게시일 줄 아래에 이 문장을 둔다(build_post.py의 NOTICE와 같은 값).
# AWS 블로그에서 옮겨 싣는 글에는 넣지 않는다.
NOTICE_KO = "이 글은 AWS의 공식 입장과 무관하며 개인이 테스트한 환경과 결과입니다."
# 낱말 규칙: (정규식, 메시지에 보일 낱말, 대신 쓸 말). 낱말이 None이면 찾은 글자를 그대로 보인다.
# ../aws-blog-skills/references/style.md의 금지어 표와 같고, 정규식은 lint_prose.py의 HARD_RE와 같다.
# lint_prose.py는 표를 읽지 않으므로 표, 캡션, 참고 자료의 종류 이름은 여기서 본다.
WORDING = [
    (re.compile(r"변경\s?기록"), None, "Changelog로"),
    (re.compile(r"(?<![가-힣A-Za-z0-9])(?<![A-Za-z`] )절(?:은|이|을|의|에|에서|에는|에서는|로|과|만|마다|별|부터|까지|들)?(?![가-힣])"), "절", "챕터나 장으로"),
    (re.compile(r"(?<![가-힣])견[주줍줘줬준줄줌]"), "견주다", "비교하다로"),
    (re.compile(r"(?<![가-힣])대가가\s?있"), "대가가 있다", "트레이드 오프가 있다로"),
    # 얻는 점을 가리키는 "이득"과 "이유" 대신 쓴 "까닭" (2026-12-26 확정)
    (re.compile(r"(?<![가-힣])(?<!부당 )(?<!안테나 )(?<!증폭기 )(?<!신호 )이득"), "이득", "장점이나 이점으로"),
    (re.compile(r"까닭(?!\s?없)"), "까닭", "이유로"),
    # 글, 그림, 페이지의 버전을 가리키는 "판" (2026-12-16 확정). 정규식은 lint_prose.py의 HARD_RE와 같다.
    (re.compile(r"(?<![가-힣])(?:(?:이전|새|새로운|고친|바꾼|지난|다음|최신|최종|첫|마지막|현재|이번|원래|예전|기존|같은|다른|수정한|게시한|보여\s?준|보여\s?드린|보존한|앞의)\s|한국어|영어|한글|영문|국문|일본어|중국어|최신|최종|수정|요약|축약|확장|정식|베타|시험|체험|무료|유료|모바일|라이트|다크)판(?:을|이|의|과|와|은|에|에서|에는|에도|에서는|으로|으로는|만|보다|마다|까지|부터|처럼|이나|이라|이라는|과는|입니다|이다|이고|이며|이면|인|도)?(?![가-힣])"), "판", "버전으로"),
    # 사물이나 추상 개념에 붙인 비유 동사와 부사 아홉 가지 (2026-12-08 확정). 정규식은 lint_prose.py의 HARD_RE와 같다.
    # 짚다만 다르다: lint_prose.py는 "문서가 짚는"을 따로 잡으므로 그 앞말을 제외하고, 여기서는 제외하지 않는다.
    (re.compile(r"(?<![가-힣])갈(?:린다|립니다|리는|렸|릴|리고|리며|리면|리지|려)"), "갈리다", "달라지다, 나뉘다로"),
    (re.compile(r"[을를]\s?(?:가르[는고며면지기]|가른다|가른(?=\s)|가릅니다|갈랐)"), "가르다", "결정하다, 나누다로"),
    (re.compile(r"조용히|조용한\s(?:실패|오류|장애|변화|혁명)"), "조용히", "오류나 경고 없이로"),
    (re.compile(r"무너[지진질졌집져뜨트]"), "무너지다", "성립하지 않는다, 크게 떨어진다로"),
    (re.compile(r"(?<![가-힣])터[지진질졌집져뜨트]"), "터지다", "발생하다, 생기다로"),
    (re.compile(r"(?<![가-힣])짚[어고는었을자으은습지기]"), "짚다", "확인하다, 설명하다로"),
    (re.compile(r"(?<![가-힣])(?:질문|문장|물음|한 줄|한마디|결론|말)(?:\s?(?:하나|한 개))?(?:으로|로)\s?닫[히힌힙힐혔혀는았아습으을고]"
                r"|(?<![가-힣])(?:글|논의|이야기|문단|단락|챕터|본문|설명|발표)[을를은는이가]\s?닫[히힌힙힐혔혀는았아습으을고]"), "닫힌다", "끝난다, 마무리한다로"),
    (re.compile(r"점유(?:하|한|해|했|합|됩|되|된|됐)"), "점유하다", "차지하다, 사용하다로"),
    (re.compile(r"배선(?:하|한|해|했|합|됩|되|된|됐)"), "배선하다", "연결하다로"),
    # 같은 규칙의 둘째 묶음 (2026-12-08 확정): 비유 동사 여덟 가지와 낱말 네 가지. 정규식은 lint_prose.py의 HARD_RE와 같고
    # 낱말마다 제외하는 것은 그 파일의 주석에 있다.
    (re.compile(r"(?<![가-힣])(?<!눈을 )(?<!자리를 )(?:뜹니다|뜬다|떴[습다고는으을지]|뜨[지는면고며]|뜰\s?(?:때|수)|뜬\s|떠\s?있|떠야|떠서)"), "뜨다", "동작하다, 실행되다로"),
    (re.compile(r"(?<![가-힣])(?<!살짝 )(?<!간격을 )(?<!사이를 )띄(?:우|운|울|웁|웠|워(?!\s?쓰))"), "띄우다", "만들다, 실행하다로"),
    (re.compile(r"(?<![가-힣])(?<!글자가 )(?<!글자 )(?<!한글이 )(?<!문자가 )(?<!글리프가 )(?<!기호가 )(?<!폰트가 )(?<!글꼴이 )(?<!화면이 )(?<!레이아웃이 )깨[지진질졌집져뜨트]"), "깨지다", "이슈가 발생하다, 동작하지 않다로"),
    (re.compile(r"(?<![가-힣])(?<!손이 )(?<!손에 )닿[지는았을으습아고게]"), "닿다", "되다, 도달하다로"),
    (re.compile(r"(?<![가-힣])(?<!일정이 )(?<!약속이 )(?<!회의가 )(?<!자리가 )(?<!자리 )(?<!균형이 )(?<!균형 )잡[히힌힙힐혔혀]"), "잡히다", "찾아내다, 확인되다로"),
    (re.compile(r"(?:주소|IP|Pod|파드|컨테이너|노드|인스턴스|요청|연결|토큰)\s?\d+\s?[개대건]?[을를]\s?담"), "담다", "차지하다, 수용하다로"),
    (re.compile(r"(?:서브넷|주소|용량|여유|가용성|상태|세션|연결)[을를은는도]\s?지[키켰킬킨킵켜]"), "지키다", "유지하다로"),
    (re.compile(r"(?:그림\s?\d+|이 그림|아래 그림|위 그림|구성도|다이어그램|도식)[은는이가]\s[^.\n]{0,60}?그(?:린 것|렸습니다|립니다|린다)"), "그리다", "표현하다, 나타내다로"),
    (re.compile(r"(?<![가-힣])(?:[한두세네]|여러|\d+)\s?벌(?=[을를이가의로은는도만과와,.\s)]|$)"), "한 벌", "한 세트로"),
    (re.compile(r"(?:전역으로|전역에|환경 변수로|configurationValues로)\s?(?:직접\s)?넣|(?<![가-힣])(?:설정값|기본값|환경 변수|옵션|플래그|파라미터|매개변수|보안 그룹)[을를만도]\s?(?:직접\s|함께\s|모두\s)?넣|(?:높은|낮은|전역|같은)\s값[을를만도]\s?넣"), "넣다", "설정하다, 지정하다로"),
    (re.compile(r"(?:(?<=[가-힣])이|순서|구조|단계|형태|버전|모드|경우|차례|크기|개수)라야(?=[\s,])"), "~라야", "~여야, ~로 동작해야로"),
    (re.compile(r"편이\s?좋(?:습니다|다|겠|을|은)"), "~하는 편이 좋다", "~하는 것을 권고합니다로"),
]
# 공개된 모델 파일을 가리키는 "가중치"는 "오픈웨이트"로 쓴다 (2026-12-06 확정). 라우팅 가중치처럼 다른 뜻으로도 쓰는 낱말이라
# 오픈웨이트 모델을 다루는 글(OPEN_WEIGHT_DOC의 낱말이 있는 글)에서만 본다. 정규식 두 개는 lint_prose.py의 것과 같다.
OPEN_WEIGHT_DOC = re.compile(r"오픈\s?웨이트|open[- ]?weights?|Hugging Face|허깅\s?페이스", re.I)
OPEN_WEIGHT_WORD = (re.compile(r"(?<!라우팅 )(?<!트래픽 )(?<!채점 )가중치(?! 기반)(?! 라우팅)(?! 분산)(?!와 활성값)"), "가중치", "오픈웨이트로")


class Node:
    def __init__(self, tag, attrs=None, parent=None):
        self.tag, self.attrs, self.parent, self.kids = tag, dict(attrs or []), parent, []

    def cls(self):
        return (self.attrs.get("class") or "").split()

    def text(self, skip=()):
        return "".join(k if isinstance(k, str) else ("" if k.tag in skip else k.text(skip)) for k in self.kids)

    def markdown_text(self, skip=()):
        """Retain code and quotation boundaries for the Markdown prose checker."""
        if self.tag in skip:
            return ""
        s = "".join(k if isinstance(k, str) else k.markdown_text(skip) for k in self.kids)
        if self.tag == "code":
            ticks = "`" * (1 + max((len(m) for m in re.findall(r"`+", s)), default=0))
            return ticks + " " + s + " " + ticks
        return "“" + s + "”" if self.tag == "q" else s

    def walk(self):
        for k in self.kids:
            if isinstance(k, Node):
                yield k
                yield from k.walk()

    def find(self, tag=None, cls=None):
        return [n for n in self.walk() if (tag is None or n.tag == tag) and (cls is None or cls in n.cls())]

    def inside(self, tag=None, cls=None):
        n = self.parent
        while n is not None:
            if (tag is None or n.tag == tag) and (cls is None or cls in n.cls()):
                return True
            n = n.parent
        return False


class Tree(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = Node("root")
        self.cur = self.root

    def handle_starttag(self, tag, attrs):
        n = Node(tag, attrs, self.cur)
        self.cur.kids.append(n)
        if tag not in VOID:
            self.cur = n

    def handle_startendtag(self, tag, attrs):
        self.cur.kids.append(Node(tag, attrs, self.cur))

    def handle_endtag(self, tag):
        n = self.cur
        while n is not self.root and n.tag != tag:
            n = n.parent
        if n is not self.root:
            self.cur = n.parent

    def handle_data(self, data):
        self.cur.kids.append(data)


def parse(s):
    t = Tree()
    t.feed(s)
    return t.root


def blocks(s, tag):
    return [m.group(1).strip() for m in re.finditer(r"<%s\b[^>]*>(.*?)</%s>" % (tag, tag), s, re.S)]


def squash(s):
    return re.sub(r"\s+", " ", s).strip()


def topic(word):
    """The topic particle after a Hangul word: 은 after a final consonant, 는 otherwise."""
    c = word[-1:]
    return "은" if "가" <= c <= "힣" and (ord(c) - 0xAC00) % 28 else "는"


def sentences(text):
    """Count the sentences of a Korean paragraph: the pieces between sentence ends that hold Hangul."""
    return len([p for p in re.split(r"(?<=[.?!])\s+", squash(text)) if HANGUL.search(p)])


def strings(node, skip=("pre", "code")):
    """The text pieces of a node, one per text run, so that neighbouring elements (table cells) do not run together."""
    for k in node.kids:
        if isinstance(k, str):
            yield k
        elif k.tag not in skip:
            yield from strings(k, skip)


def measures(node_or_text):
    """The measured values in a node or a text: numbers with a unit of time, ratio, tokens, requests, money or size."""
    text = node_or_text if isinstance(node_or_text, str) else " ".join(strings(node_or_text))
    return [squash(m.group(0)) for m in MEASURE.finditer(squash(text))]


def title_numbers(node):
    """Numbers used as a device in a title: measured values and counting expressions ("54회", "42%", "7가지")."""
    text = squash(" ".join(strings(node)))
    return measures(text) + [squash(m.group(0)) for m in COUNTED.finditer(text)]


def sentence_heading(text):
    """True when a Korean heading reads as a sentence: it ends in a predicate or a sentence mark, not in a noun."""
    t = re.sub(r"\s*\([^()]*\)$", "", squash(text)).rstrip("\"'”’ ")  # a closing parenthesis is not the end of the title
    if not HANGUL.search(t):
        return False
    return t[-1] in "?.!" or (bool(HEAD_SENTENCE.search(t)) and not t.endswith(HEAD_NOUN))


def chapter(h2):
    """A chapter title as (number, title without the number); the number is None when the title carries none."""
    t = squash(h2 if isinstance(h2, str) else h2.text())
    m = CHAPTER_NO.match(t)
    return (int(m.group(1)), t[m.end():]) if m else (None, t)


def first_sentence(text):
    parts = [p for p in re.split(r"(?<=[.?!])\s+", squash(text)) if p]
    return parts[0] if parts else ""


def marks(root):
    """The storyline and the kind of a post: what build_post.py wrote on the basis line of the head ("" when absent)."""
    for d in root.find("div", "meta-top"):
        for b in d.find("span", "basis"):
            return b.attrs.get("data-storyline", ""), b.attrs.get("data-kind", "")
    return "", ""


def ko_sections(root):
    cols = [n for n in root.find("div", "col") if "l-ko" in n.cls()]
    return [n for n in (cols[0].kids if cols else []) if isinstance(n, Node) and n.tag == "section"]


def video_links(node):
    """The addresses of the reference videos in a node. A figure whose picture is a link to an outside address is the
    thumbnail of a video (2026-12-15). build_post.py writes the part from meta.json "video" as the last chapter, right
    above the references; a chapter that holds such a figure is the reference video part and not a chapter of the post."""
    return [a.attrs.get("href", "") for f in node.find("figure", "fig") for a in f.find("a")
            if a.attrs.get("href", "").startswith("http") and a.find("img")]


def video_text(sec):
    """What the reference video part shows of the video itself: the caption of the thumbnail and the paragraph with the
    link. The title and the channel name in them are the video's own words, so the wording checks pass them by."""
    links = video_links(sec)
    return sec.find("figcaption") + [p for p in sec.find("p") if any(a.attrs.get("href") in links for a in p.find("a"))]


def chapters(root):
    """The chapters of a post (Korean side): its sections without the reference video part."""
    return [s for s in ko_sections(root) if not video_links(s)]


def outline(root):
    """What a post looks like from the outside (Korean side): date, opening sentence, chapter titles, what each chapter holds."""
    secs = chapters(root)
    top = " ".join(squash(d.text()) for d in root.find("div", "meta-top"))
    date = re.search(r"\d{4}-\d{2}-\d{2}", top)
    thesis = [sp for p in root.find("p", "thesis") for sp in p.find("span", "l-ko")]
    return {
        "date": date.group(0) if date else "",
        "republished": any(squash(b.text()) == "원문" for f in root.find("footer", "foot") for b in f.find("b")),
        "opening": first_sentence(thesis[0].text(skip=("code",))) if thesis else "",
        "titles": [chapter(h)[1] for s in secs for h in s.find("h2")[:1]],
        "figures": [len(s.find("figure", "fig")) for s in secs],
        "kinds": [(bool(s.find("figure", "fig")), bool(s.find("table")), bool(s.find("div", "snippet"))) for s in secs],
        "storyline": marks(root)[0],
        "kind": marks(root)[1],
    }


def told(o):
    """The storyline of a post the way an INFO row shows it: "-" for a post built before the storyline was written."""
    return (o["storyline"] or "-") + ("(기능 테스트)" if o["kind"] == FEATURE else "")


def recent_posts(blog, path):
    """The newest posts of the blog repository that were written for it (not republished), without this one."""
    found = []
    for d in sorted(os.listdir(os.path.join(blog, "docs", "techblog"))):
        folder = os.path.join(blog, "docs", "techblog", d)
        for name in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
            if not name.endswith("-report.html") or name == os.path.basename(path):
                continue
            try:
                o = outline(parse(open(os.path.join(folder, name), encoding="utf-8").read()))
            except (OSError, UnicodeDecodeError):
                continue
            if o["date"] and not o["republished"]:
                o["slug"] = name[:-len("-report.html")]
                found.append(o)
    return sorted(found, key=lambda o: (o["date"], o["slug"]), reverse=True)


def read_minutes(col):
    """Reading time of a body column the way build_post.py computes it: characters of the main layer (no folding box),
    outside code boxes, no whitespace."""
    return max(3, round(len(re.sub(r"\s+", "", col.text(skip=("pre", FOLD[0])))) / READ_CHARS_PER_MIN))


def thesis_paragraphs(root):
    """The Korean paragraphs of the summary paragraph: the text of the l-ko span of p.thesis, split where build_post.py
    wrote a paragraph break (<br>, from a blank line in meta.json)."""
    out = []
    for p in root.find("p", "thesis"):
        for sp in p.find("span", "l-ko"):
            cur = []
            for k in sp.kids + [None]:
                if k is None or (isinstance(k, Node) and k.tag == "br"):
                    if squash("".join(cur)):
                        out.append(squash("".join(cur)))
                    cur = []
                else:
                    cur.append(k if isinstance(k, str) else k.markdown_text())
    return out


def onward(root):
    """The posts a page leads to in its series part and its "read next" part: [(address, Korean title, English title)]."""
    out = []
    for s in root.find("section", "sec"):
        if s.attrs.get("id") in ("series", "next"):
            for a in s.find("a"):
                names = [squash(" ".join(sp.text() for sp in a.find("span", c))) for c in ("l-ko", "l-en")]
                out.append((a.attrs.get("href", ""), *names))
    return out


def main_layer(node):
    """Tables, code boxes and folding boxes of a body column: (tables outside a folding box, code boxes outside, boxes)."""
    out = lambda found: len([n for n in found if not n.inside(*FOLD)])
    return out(node.find("table")), out(node.find("div", "snippet")), len(node.find(*FOLD))


def dump_ko(root, path):
    """Korean prose as Markdown. Tables become table rows (lint skips them); code is dropped."""
    col = [n for n in root.find("div", "col") if "l-ko" in n.cls()]
    scope = col[0] if col else root
    # 참조 동영상 파트의 링크 문단은 동영상의 제목이므로 문장 검사에 넘기지 않는다
    theirs = {id(p) for s in ko_sections(root) if video_links(s) for p in video_text(s) if p.tag == "p"}
    lines = []
    for h in root.find("h1"):
        ko = [s for s in h.find("span", "l-ko")]
        lines.append("# " + squash((ko[0] if ko else h).text()))
    lines.extend(thesis_paragraphs(root))  # 요약 문단은 문단마다 따로 문장 검사를 받는다
    # 목록 카드에 보이는 요약, 머리의 요점, 이어서 읽을 글의 이유, 끝의 글도 문장 검사를 받는다.
    for m in root.find("meta"):
        if m.attrs.get("name") == "description" and m.attrs.get("content", "").strip():
            lines.append(squash(m.attrs["content"]))
    for box in root.find("ul", "facts") + root.find("ul", "next-list") + root.find("footer", "foot"):
        for sp in box.find("span", "l-ko"):
            if squash(sp.text()):
                lines.append(squash(sp.markdown_text()))
    for n in scope.walk():
        if n.inside("pre") or n.inside("table") or n.tag in ("pre", "code"):
            continue
        t = squash(n.markdown_text(skip=("pre",)))
        if not t:
            continue
        if n.tag == "h2":
            lines.append("## " + t)
        elif n.tag == "h3":
            lines.append("### " + t)
        elif n.tag == "summary":
            lines.append("#### " + t)  # the title of a folding box
        elif n.tag == "p" and not n.inside("li"):
            if id(n) not in theirs:
                lines.append(("> " if n.inside("blockquote") else "") + t)
        elif n.tag == "li":
            own = squash(n.markdown_text(skip=("ul", "ol", "pre")))
            if own:
                lines.append(("> " if n.inside("blockquote") else "") + "- " + own)
        elif n.tag == "figcaption":
            lines.append(t)
        elif n.tag == "table":
            pass
    for table in scope.find("table"):
        for tr in table.find("tr"):
            cells = [squash(c.text()) for c in tr.kids if isinstance(c, Node) and c.tag in ("th", "td")]
            lines.append("| " + " | ".join(cells) + " |")
    open(path, "w", encoding="utf-8").write("\n\n".join(lines) + "\n")


def main():
    argv = sys.argv[1:]
    if argv[:1] == ["--recent"] and len(argv) == 2:
        # 새 글의 스토리라인과 본문을 나누는 기준을 고르기 전에 보는 것 (references/storylines.md의 "주제와 내용을 보고 고르기")
        if not os.path.isdir(os.path.join(argv[1], "docs", "techblog")):
            print("ERROR 블로그 저장소의 docs/techblog 폴더가 없습니다: %s" % argv[1])
            return 1
        posts = recent_posts(argv[1], "")[:RECENT]
        print("최근 글 %d편(게시일, 스토리라인, 챕터 제목). 새 글의 스토리라인과 본문 챕터를 나누는 기준을 고르기 전에 봅니다." % len(posts))
        for o in posts:
            print("  %s %s | 스토리라인 %s | 챕터 %d: %s" % (o["date"], o["slug"], told(o), len(o["titles"]),
                                                     " / ".join(t[:24] for t in o["titles"])))
        return 0
    opts = {}
    for k in ("--front", "--blog", "--dump-ko", "--urls"):
        if k in argv:
            i = argv.index(k)
            opts[k] = argv[i + 1]
            del argv[i:i + 2]
    if len(argv) != 1:
        raise SystemExit(__doc__)
    path = argv[0]
    src = open(path, encoding="utf-8").read()
    root = parse(src)
    if "--dump-ko" in opts:
        dump_ko(root, opts["--dump-ko"])
    if "--urls" in opts:
        seen = []
        for a in root.find("a"):
            h = a.attrs.get("href", "")
            if re.match(r"^https?://", h) and h not in seen:
                seen.append(h)
        open(opts["--urls"], "w", encoding="utf-8").write("".join("- %s\n" % u for u in seen))
    if "<html" not in src:
        print("fragment: 글만 뽑았습니다 (%s)" % opts.get("--dump-ko", "-"))
        return 0

    errors, warns = [], []
    E, W = errors.append, warns.append
    tpl = open(TEMPLATE, encoding="utf-8").read()

    # 1. 템플릿의 style과 script를 그대로 쓰는가
    if blocks(src, "style") != blocks(tpl, "style"):
        E("<style>이 템플릿과 다릅니다. 디자인은 템플릿에서만 고칩니다.")
    if blocks(src, "script") != blocks(tpl, "script"):
        E("<script>가 템플릿과 다릅니다.")
    if re.search(r"\[\[[a-z_]+\]\]", src):
        E("채우지 않은 템플릿 토큰이 남아 있습니다: %s" % ", ".join(sorted(set(re.findall(r"\[\[[a-z_]+\]\]", src)))))
    if re.search(r"\bTODO\b", re.sub(r"<pre>.*?</pre>", "", src, flags=re.S)):
        E("TODO 표시가 남아 있습니다.")
    for n in root.walk():
        if "style" in n.attrs:
            E("인라인 style 속성은 쓰지 않습니다: <%s style=\"%s\">" % (n.tag, n.attrs["style"][:40]))
            break

    # 2. 페이지 뼈대
    def need(desc, found, exactly=None):
        if (exactly is not None and len(found) != exactly) or (exactly is None and not found):
            E("%s: %d개 (필요: %s)" % (desc, len(found), exactly if exactly is not None else "1개 이상"))
        return found

    wrap = [n for n in root.find("div", "wrap") if "page" in n.cls()]
    need("div.wrap.page (블로그 레이아웃이 찾는 요소)", wrap, 1)
    need("nav.top.theme-bar (블로그 레이아웃이 숨기는 상단 막대)", [n for n in root.find("nav", "top") if "theme-bar" in n.cls()], 1)
    need("header.masthead", root.find("header", "masthead"), 1)
    need("h1", root.find("h1"), 1)
    need("p.thesis", root.find("p", "thesis"), 1)
    need("div.main (본문 칸)", [n for n in root.find("div", "main") if n.inside("div", "cols")], 1)
    need("aside.rail 안의 div.rail-box (블로그 레이아웃이 옮겨 그리는 목차)",
         [n for n in root.find("div", "rail-box") if n.inside("aside", "rail") and n.attrs.get("data-min", "").isdigit()], 1)
    need("footer.foot", root.find("footer", "foot"), 1)
    if not re.search(r'<link rel="canonical" href="https?://[^"]+">', src):
        E("canonical 링크가 없습니다.")
    title = blocks(src, "title")
    if not title or not title[0]:
        E("<title>이 비어 있습니다.")
    if not re.search(r'<meta name="description" content="[^"]+">', src):
        E("meta description이 비어 있습니다.")

    ids = [n.attrs["id"] for n in root.walk() if "id" in n.attrs]
    for d in sorted({i for i in ids if ids.count(i) > 1}):
        E("id가 겹칩니다: %s" % d)

    # 3. 두 언어의 챕터와 구성 요소
    cols = {}
    for lang in ("ko", "en"):
        c = [n for n in root.find("div", "col") if "l-" + lang in n.cls()]
        need("div.col.l-%s" % lang, c, 1)
        cols[lang] = c[0] if c else Node("div")
    shape, numbering = {}, {}
    for lang, col in cols.items():
        secs = [n for n in col.kids if isinstance(n, Node) and n.tag == "section"]
        # 챕터 번호: 제목 위의 작은 번호(p.eyebrow)는 쓰지 않고 제목 앞에 직접 쓴 번호가 1부터 순서대로인지 본다
        numbering[lang] = [chapter(s.find("h2")[0])[0] if s.find("h2") else None for s in secs]
        if [s for s in secs if s.find("p", "eyebrow")]:
            E("%s 챕터 번호를 제목 위에 따로 두지 않습니다(p.eyebrow). 제목 앞에 같은 글자로 직접 씁니다: <h2>1. 제목</h2>" % lang)
        seq = [x for x in numbering[lang] if x is not None]
        if seq != list(range(1, len(seq) + 1)):
            E("%s 챕터 번호가 1부터 순서대로가 아닙니다: %s" % (lang, ", ".join(map(str, seq))))
        for n, s in enumerate(secs, 1):
            if s.attrs.get("id") != "%s-s%d" % (lang, n):
                E("%s %d번째 챕터의 id가 %s-s%d 가 아닙니다: %s" % (lang, n, lang, n, s.attrs.get("id")))
            if len(s.find("h2")) != 1 or not s.find("header", "sec-head") or not s.find("div", "prose"):
                E("%s 절 %s: header.sec-head 안의 h2 하나와 div.prose가 필요합니다." % (lang, s.attrs.get("id")))
        shape[lang] = [(len(s.find("h3")), len(s.find("figure", "fig")), len(s.find("table")), len(s.find("div", "snippet")),
                        len(s.find("blockquote")), len([p for h in s.find("header", "sec-head") for p in h.find("p", "lede")]),
                        len(s.find(*FOLD))) for s in secs]
        nav = [n for n in root.find("nav", "toc") if "l-" + lang in n.cls()]
        need("nav.toc.l-%s" % lang, nav, 1)
        hrefs = [a.attrs.get("href", "") for a in (nav[0].find("a") if nav else [])]
        for h in hrefs:
            if not h.startswith("#") or h[1:] not in ids:
                E("%s 목차 링크가 가리키는 곳이 없습니다: %s" % (lang, h))
        for s in secs:
            if "#" + s.attrs.get("id", "") not in hrefs:
                E("%s 목차에 챕터가 빠졌습니다: %s" % (lang, s.attrs.get("id")))
    if len(shape["ko"]) != len(shape["en"]):
        E("챕터 수가 다릅니다: ko %d, en %d" % (len(shape["ko"]), len(shape["en"])))
    else:
        if numbering["ko"] != numbering["en"]:
            E("두 언어의 챕터 번호가 다릅니다: ko %s, en %s" % tuple(
                ", ".join("-" if x is None else str(x) for x in numbering[lang]) for lang in ("ko", "en")))
        names = ("h3", "그림", "표", "코드 상자", "인용 상자", "한 줄 요지", "접는 상자")
        for n, (a, b) in enumerate(zip(shape["ko"], shape["en"]), 1):
            for name, x, y in zip(names, a, b):
                if x != y:
                    E("챕터 %d의 %s 수가 다릅니다: ko %d, en %d" % (n, name, x, y))
    # 참조 동영상 (2026-12-15 확정): 글에 넣는 동영상은 본문 챕터의 문장이나 참고 자료 표의 행으로 두지 않고 참고 자료 바로
    # 위의 별도 파트에 썸네일과 링크로 둔다. build_post.py가 meta.json의 video로 마지막 챕터에 만든다. 옮겨 싣는 글도 본다.
    vids = {}
    for lang, col in cols.items():
        secs = [n for n in col.kids if isinstance(n, Node) and n.tag == "section"]
        vids[lang] = [h for s in secs for h in video_links(s)]
        for n, s in enumerate(secs, 1):
            links = video_links(s)
            if links and n != len(secs):
                W("%s 챕터 %d에 동영상 썸네일이 있습니다. 참조 동영상은 본문 챕터에 넣지 않고 참고 자료 바로 위의 별도 파트(마지막 "
                  "챕터)에 둡니다. meta.json의 video에 쓰면 build_post.py가 그 자리에 만듭니다." % (lang, n))
            named = [a.attrs.get("href", "") for p in s.find("p") for a in p.find("a") if not a.find("img")]
            for h in links:
                if h not in named:
                    W("%s 참조 동영상 파트에 동영상 제목으로 된 링크가 없습니다. 썸네일과 함께 같은 주소의 링크를 둡니다: %s" % (lang, h[:70]))
    if vids["ko"] != vids["en"]:
        E("두 언어의 참조 동영상 주소가 다릅니다: ko %s, en %s" % tuple(", ".join(vids[lang]) or "없음" for lang in ("ko", "en")))
    # 배경 문단: 새 글의 첫 챕터는 주제의 배경이나 필요를 말하는 한두 문장짜리 문단으로 시작한다.
    # 옮겨 싣는 글(끝의 글에 "원문" 줄이 있다)은 원문의 구성을 유지하므로 보지 않는다.
    republished = any(squash(b.text()) == "원문" for f in root.find("footer", "foot") for b in f.find("b"))
    # 고지: 이 블로그에 쓴 글은 게시일 줄 아래에 고지 문장이 있고 옮겨 싣는 글에는 없다. build_post.py가 넣는다.
    notice = [squash(sp.text()) for d in root.find("div", "meta-top") for n in d.find("span", "notice") for sp in n.find("span", "l-ko")]
    if republished and notice:
        E("옮겨 싣는 글의 머리에 고지 문장이 있습니다. 고지는 이 블로그에 쓴 글에만 둡니다: %s" % notice[0][:40])
    elif not republished and notice != [NOTICE_KO]:
        E("머리의 게시일 줄 아래에 고지 문장이 없거나 다릅니다('%s'). build_post.py가 넣으므로 다시 빌드합니다." % NOTICE_KO)
    # 새 글의 챕터 번호: 첫 챕터에는 붙이지 않고 둘째 챕터부터 1, 2, 3을 붙인다. 옮겨 싣는 글은 원문의 번호를 따른다.
    if not republished and numbering["ko"] and (numbering["ko"][0] is not None or None in numbering["ko"][1:]):
        W("챕터 번호가 규칙과 다릅니다(%s). 새 글은 첫 챕터에 번호를 붙이지 않고 둘째 챕터부터 제목 앞에 1, 2, 3을 "
          "붙입니다: <h2>1. 제목</h2>" % ", ".join("-" if x is None else str(x) for x in numbering["ko"]))
    for lang, col in ([] if republished else cols.items()):
        secs = [n for n in col.kids if isinstance(n, Node) and n.tag == "section"]
        prose = secs[0].find("div", "prose") if secs else []
        first = next((k for k in (prose[0].kids if prose else []) if isinstance(k, Node)), None)
        if first is None:
            continue
        if first.tag != "p":
            W("%s 첫 챕터가 문단으로 시작하지 않습니다. 새 글의 첫 챕터는 배경 문단(주제의 배경이나 필요, 한두 문장)으로 "
              "시작합니다. 이전에 올린 글은 사용자가 요청할 때 고칩니다." % lang)
        elif lang == "ko" and sentences(first.text(skip=("pre", "code"))) > LEAD_MAX:
            W("ko 첫 챕터의 첫 문단이 %d문장입니다. 배경 문단은 한두 문장으로 씁니다. 이전에 올린 글은 사용자가 요청할 때 "
              "고칩니다: %s" % (sentences(first.text(skip=("pre", "code"))), squash(first.text())[:60]))
    # 서두: 새 글은 테스트 결과가 아니라 그 내용의 의미로 연다. 요약 문단, 요점 하나, 목록 카드의 요약, 한국어 첫 챕터에
    # 측정값이 OPEN_MAX개를 넘거나 한국어 첫 챕터의 제목에 측정값이 있으면 알린다. 의미를 말하는지는 쓰는 사람이 본다.
    if not republished:
        tail = ("서두는 의미로 열고 측정값은 한 곳에 %d개까지 쓰며 나머지는 결과를 다루는 챕터에 둡니다. 이전에 올린 글은 "
                "사용자가 요청할 때 고칩니다" % OPEN_MAX)
        spots = []
        for p in root.find("p", "thesis"):
            for sp in p.find("span", "l-ko"):
                spots.append(("요약 문단(thesis)", sp))
        many = []
        for n, li in enumerate([li for ul in root.find("ul", "facts") for li in ul.find("li")], 1):
            if any(len(measures(sp)) > OPEN_MAX for sp in li.find("span", "l-ko")):
                many.append(str(n))
        if many:
            W("요점(facts) %s번에 측정값이 %d개 넘게 있습니다. 요점 하나에는 발견 하나를 한 문장으로 씁니다. %s."
              % (", ".join(many), OPEN_MAX, tail))
        # 전개: 요약 문단은 소개, 인사이트, 결론의 순서로 THESIS_PARAS문단에 쓰고 한 문단은 PARA_MAX문장까지다(2027-01-02).
        # 요점은 요약 문단이 말하지 않은 발견이므로 요약 문단의 측정값을 다시 쓰지 않는다. 발견이 주목할 만한지는 쓰는 사람이 본다.
        old = "이전에 올린 글은 사용자가 요청할 때 고칩니다"
        paras = thesis_paragraphs(root)
        if len(paras) > THESIS_PARAS:
            W("요약 문단(thesis)이 %d문단입니다. 소개, 인사이트, 결론을 %d문단, %d문장 안에 씁니다. 넘는 설명은 본문에 둡니다. %s."
              % (len(paras), THESIS_PARAS, PARA_MAX, old))
        for n, para in enumerate(paras, 1):
            if sentences(para) > PARA_MAX:
                W("요약 문단(thesis)의 %d번째 문단이 %d문장입니다. %d문장까지 쓰고 나누지 않습니다. 본문에 있는 설명을 뺍니다. %s."
                  % (n, sentences(para), PARA_MAX, old))
        points = [li for ul in root.find("ul", "facts") for li in ul.find("li")]
        if len(points) > FACTS_MAX:
            W("요점(facts)이 %d개입니다. 요점은 %d개까지 쓰고 나머지 발견은 그 결과를 다루는 챕터에 둡니다. %s." % (len(points), FACTS_MAX, old))
        said = set(measures(" ".join(paras)))
        again = []
        for n, li in enumerate([li for ul in root.find("ul", "facts") for li in ul.find("li")], 1):
            same = [v for sp in li.find("span", "l-ko") for v in measures(sp) if v in said]
            if same:
                again.append("%d번(%s)" % (n, ", ".join(dict.fromkeys(same))))
        if again:
            W("요점(facts) %s이 요약 문단의 측정값을 다시 씁니다. 요점에는 요약 문단이 말하지 않은 발견을 씁니다. %s."
              % (", ".join(again), old))
        for m in root.find("meta"):
            if m.attrs.get("name") == "description":
                spots.append(("목록 카드의 요약(excerpt)", m.attrs.get("content", "")))
        first = [n for n in cols["ko"].kids if isinstance(n, Node) and n.tag == "section"][:1]
        for s in first:
            # 접는 상자 안의 값은 독자가 펼쳐야 보는 것이므로 서두의 측정값으로 세지 않는다
            spots.append(("ko 첫 챕터", " ".join(strings(s, ("pre", "code", FOLD[0])))))
        for name, where in spots:
            found = measures(where)
            if len(found) > OPEN_MAX:
                W("%s에 측정값이 %d개 있습니다(%s%s). %s." % (name, len(found), ", ".join(found[:4]),
                                                      " 등" if len(found) > 4 else "", tail))
        for s in first:
            for h in s.find("h2"):
                if measures(h):
                    W("ko 첫 챕터의 제목에 측정값이 있습니다(%s). 첫 챕터의 제목은 의미나 독자의 상황으로 짓습니다. 이전에 올린 글은 "
                      "사용자가 요청할 때 고칩니다." % ", ".join(measures(h)))
    # 읽는 시간: 새 글의 본문 층(접는 상자를 펼치지 않고 읽는 부분)은 10분을 넘기지 않는다. 넘으면 세부를 접는 상자로 옮기고
    # 그래도 넘으면 줄이거나 연재로 나눈다. 옮겨 싣는 글은 원문의 분량을 유지한다.
    if not republished and read_minutes(cols["ko"]) > MAX_MINUTES:
        W("본문 층의 읽는 시간이 %d분입니다. 새 글은 %d분을 넘기지 않습니다. 명령과 출력, 전체 결과, 측정 방법 같은 세부를 접는 "
          "상자로 옮기고 그래도 넘으면 겹치는 내용을 줄이거나 연재(1부, 2부)로 나눕니다." % (read_minutes(cols["ko"]), MAX_MINUTES))
    # 한 줄 요지: 새 글에서 첫 챕터가 아닌 챕터는 제목 아래에 그 챕터의 발견이나 판단을 한 문장으로 둔다(header.sec-head 안의
    # p.lede). 첫 챕터는 배경 문단으로 시작하므로 보지 않는다. 요지가 발견을 말하는지는 쓰는 사람이 본다. 한국어 쪽만 본다.
    if not republished:
        ledes = [[p for h in s.find("header", "sec-head") for p in h.find("p", "lede")] for s in ko_sections(root)]
        missing = [str(n) for n, found in enumerate(ledes, 1) if n > 1 and not found]
        if missing:
            W("챕터 %s에 한 줄 요지가 없습니다. 첫 챕터가 아닌 챕터는 제목 아래에 그 챕터의 발견이나 판단을 한 문장으로 씁니다"
              "(header.sec-head 안의 p.lede)." % ", ".join(missing))
        for n, found in enumerate(ledes, 1):
            for p in found[:1]:
                t, vals, bad = squash(p.text()), measures(p), []
                if sentences(p.text(skip=("code",))) > LEDE_SENTENCES:
                    bad.append("%d문장" % sentences(p.text(skip=("code",))))
                if len(vals) > LEDE_MEASURES:
                    bad.append("측정값 %d개(%s)" % (len(vals), ", ".join(vals[:4])))
                if len(t) > LEDE_CHARS:
                    bad.append("%d자" % len(t))
                if bad:
                    W("챕터 %d의 한 줄 요지가 %s입니다. 요지는 한 문장으로 쓰고 측정값은 %d개까지, 길이는 %d자까지 씁니다. 범위와 "
                      "회차별 값은 표에 둡니다: %s" % (n, ", ".join(bad), LEDE_MEASURES, LEDE_CHARS, t[:50]))
        # 접는 상자: 한 챕터에 하나나 둘. 상자가 줄지어 있으면 독자는 무엇을 펼쳐야 하는지 상자마다 판단하게 된다
        crowded = ["%d(%d개)" % (n, len(s.find(*FOLD))) for n, s in enumerate(ko_sections(root), 1) if len(s.find(*FOLD)) > FOLD_MAX]
        if crowded:
            W("챕터 %s에 접는 상자가 많습니다. 한 챕터에 %d개까지 두고 같은 독자가 함께 펼칠 상자를 하나로 합칩니다(내용은 지우지 않음). "
              "이전에 올린 글은 사용자가 요청할 때 고칩니다." % (", ".join(crowded), FOLD_MAX))
        if not root.find("ul", "next-list"):
            W("이어서 읽을 글이 없습니다. 새 글은 끝에 같은 주제의 글 두세 편을 읽을 이유 한 문장과 함께 둡니다(meta.json의 related).")
    # 제목의 형식: 한국어 챕터 제목(h2)과 작은 제목(h3)은 문장이 아니라 명사로 끝나는 구로 쓴다(함축형). 블로그의 모든 글에
    # 적용하는 규칙이므로 옮겨 싣는 글도 본다.
    spoken = [(chapter(h)[1] if h.tag == "h2" else squash(h.text()))[:30]  # 챕터 번호는 제목의 일부로 보이지 않게 뺀다
              for s in ko_sections(root) for h in s.find("h2")[:1] + s.find("h3") if sentence_heading(h.text())]
    if spoken:
        W("문장형 제목이 %d개 있습니다(%s%s). 챕터 제목과 작은 제목은 서술어나 물음으로 끝내지 않고 명사로 끝나는 구로 줄여 "
          "씁니다(함축형). 옮겨 싣는 글에도 적용합니다." % (len(spoken), " / ".join(spoken[:3]), " 등" if len(spoken) > 3 else ""))
    boxed = [squash(m.text())[:30] for d in cols["ko"].find(*FOLD) for m in d.kids
             if isinstance(m, Node) and m.tag == "summary" and sentence_heading(m.text())]
    if boxed:
        W("접는 상자의 제목이 문장형입니다(%s%s). 안에 든 것을 이름 붙인 명사구로 씁니다(\"명령과 출력: 볼륨 생성, 상태 확인\")."
          % (" / ".join(boxed[:3]), " 등" if len(boxed) > 3 else ""))
    # 글쓰기 규칙(references/writing-rules.md): 스크립트가 볼 수 있는 것만 알린다. 문장이 어느 글에나 들어갈 말인지,
    # 비유와 그림이 필요한지, 근거를 구분했는지는 쓰는 사람이 본다. 옮겨 싣는 글은 보지 않는다.
    infos = []
    if not republished:
        old = "이전에 올린 글은 사용자가 요청할 때 고칩니다"
        me = outline(root)
        # 참조 동영상 파트는 글의 챕터가 아니다: 같은 수치, 마지막 챕터의 사용 사례 표, 문단의 문장은 그 앞의 챕터에서 본다
        secs = chapters(root)
        # 근거: 머리의 유형 줄
        basis = [squash(sp.text()) for d in root.find("div", "meta-top") for b in d.find("span", "basis")
                 for sp in b.find("span", "l-ko")]
        if not basis:
            W("머리에 글의 유형을 밝히는 줄이 없습니다. meta.json의 basis에 유형(직접 테스트, 문서 정리)과 환경, 반복 횟수를 "
              "한 줄로 씁니다. %s." % old)
        elif not basis[0].startswith(BASIS_KO):
            E("머리의 유형 줄은 '%s'로 시작합니다: %s" % ("'이나 '".join(BASIS_KO), basis[0][:40]))
        elif basis[0].startswith(BASIS_KO[0]) and not RUNS.search(basis[0]):
            W("유형 줄에 반복 횟수가 없습니다(%s). 직접 테스트한 글은 환경과 함께 몇 번 실행했는지 씁니다." % basis[0][:50])
        # 구조: 숫자를 넣은 제목, 요약의 중복, 같은 수치가 있는 챕터
        heads = [sp for h in root.find("h1") for sp in h.find("span", "l-ko")] + [h for s in secs for h in s.find("h2")[:1]]
        numbered = [chapter(h)[1][:30] for h in heads if title_numbers(h)]  # 제목 앞의 챕터 번호는 세지 않고 보이지도 않는다
        if len(numbered) > TITLE_NUM_MAX:
            W("숫자를 넣은 제목이 %d개입니다(%s%s). 제목과 챕터 제목에 숫자를 넣는 방식은 글마다 %d번까지 씁니다. %s."
              % (len(numbered), " / ".join(numbered[:3]), " 등" if len(numbered) > 3 else "", TITLE_NUM_MAX, old))
        recap = [t for t in me["titles"] if "요약" in t]
        if recap and root.find("ul", "facts"):
            W("머리의 요점 목록과 요약 챕터(%s)가 함께 있습니다. 요약 목록과 결과 요약 챕터는 하나만 둡니다. %s." % (recap[0][:30], old))
        where = {}
        for n, s in enumerate(secs, 1):
            for v in set(measures(s)):
                if len(re.sub(r"\D", "", v)) >= SPREAD_DIGITS:
                    where.setdefault(v, []).append(n)
        spread = sorted((v, ns) for v, ns in where.items() if len(ns) > 1)
        if spread:
            W("같은 측정값이 여러 챕터에 있습니다(%s%s). 같은 수치는 요약과 해당 챕터 두 곳에만 둡니다. 서로 다른 것을 잰 값이면 "
              "둡니다. %s." % ("; ".join("%s: 챕터 %s" % (v, ", ".join(map(str, ns))) for v, ns in spread[:3]),
                           " 등" if len(spread) > 3 else "", old))
        # 기능 테스트 글: 마지막 챕터에 사용 사례 표를 둔다. 표의 머리글에 "사례"가 있는지만 본다. 기능을 소개했는지와 표의
        # 행이 테스트에서 확인한 것인지는 쓰는 사람이 본다.
        if me["kind"] == FEATURE:
            heads = [squash(th.text()) for t in (secs[-1].find("table") if secs else []) for th in t.find("th")]
            if not any(USE_CASE in h for h in heads):
                W("기능 테스트 글의 마지막 챕터에 사용 사례 표가 없습니다. 이 기능을 사용하기 좋은 사례를 표로 정리하고 첫 칸의 머리글에 "
                  "'%s'를 넣습니다(사례, 그 사례에서 이 기능으로 하는 일, 조건). 행은 이번 테스트에서 확인한 것에서만 뽑습니다." % USE_CASE)
        # 문장: 물음으로 열거나 닫는 문단, 강조어, 문장이 PARA_MAX개를 넘는 문단, 정해진 문장으로 연 비유, 측정 글의 비유.
        # 비유가 필요했는지와 구조를 정확히 옮기는지는 쓰는 사람이 본다.
        asks, strong, first_hit, long_paras, leads, analogies = [], {}, "", [], [], []
        for s in secs:
            for p in s.find("p") + s.find("li"):
                if p.inside("table") or p.inside("blockquote") or p.inside("pre") or "cap" in p.cls():
                    continue
                t = squash(p.text(skip=("pre", "code")))
                parts = [x for x in re.split(r"(?<=[.?!])\s+", t) if x]
                if p.tag == "p" and parts and (parts[0].endswith("?") or parts[-1].endswith("?")):
                    asks.append(t[:40])
                if p.tag == "p" and "lede" not in p.cls() and sentences(t) > PARA_MAX:
                    long_paras.append(t[:40])
                leads += [x[:60] for x in parts if ANALOGY_LEAD.search(x)]
                analogies += [x[:60] for x in parts if ANALOGY.search(x)]
                for w in EMPHASIS:
                    if w in t:
                        strong[w] = strong.get(w, 0) + t.count(w)
                        first_hit = first_hit or t[:50]
        if asks:
            W("문단을 물음으로 열거나 닫는 곳이 %d곳 있습니다: %s. 수사 의문문으로 문단을 열거나 닫지 않습니다. 독자의 실제 질문을 "
              "옮긴 곳이면 둡니다." % (len(asks), asks[0]))
        if long_paras:
            W("ko 문단 %d개가 다섯 문장 이상입니다. 한 문단은 문장 네 개까지로 하고 내용이 바뀌는 자리에서 나눕니다. 영어 조각도 같은 "
              "자리에서 나눕니다. %s: %s" % (len(long_paras), old, long_paras[0]))
        if strong:
            W("강조어가 있습니다(%s). 강조어 대신 수치와 조건을 씁니다: %s"
              % (", ".join("%s %d" % (w, strong[w]) for w in EMPHASIS if w in strong), first_hit))
        if leads:
            W("비유를 정해진 문장으로 엽니다: %s 비유의 내용부터 씁니다. %s." % (leads[0], old))
        if me["storyline"] == NO_ANALOGY and analogies:
            W("측정 글(%s)의 본문에 비유가 있습니다: %s 측정 글은 조건과 수치로 설명합니다. %s." % (NO_ANALOGY, analogies[0], old))
        # 발행과 운영: 블로그 저장소의 최근 글과 나란히 놓는다
        if "--blog" in opts:
            posts = recent_posts(opts["--blog"], path)
            same_day = [o["slug"] for o in posts if me["date"] and o["date"] == me["date"]]
            if same_day:
                W("같은 날(%s) 게시한 글이 있습니다: %s. 하루에 여러 편을 올리지 않습니다. 게시일은 사용자가 정합니다."
                  % (me["date"], ", ".join(same_day[:3])))
            def row(name, o):
                return "%s | %s | 챕터 %d: %s | 그림 %s | 스토리라인 %s" % (
                    name, o["opening"][:50], len(o["titles"]), " / ".join(t[:16] for t in o["titles"]),
                    ",".join(map(str, o["figures"])), told(o))
            if posts:
                infos.append("최근 글 %d편과 나란히 놓은 것(도입 문장, 챕터 제목, 챕터별 그림 수, 스토리라인). 같으면 다시 씁니다."
                             % len(posts[:RECENT]))
                infos.append("  " + row("이 글", me))
            # 스토리라인: 최근 글 세 편이 모두 이 글과 같으면 알린다. 표시가 없는 이전 글이 섞여 있으면 세지 않는다.
            if me["storyline"] and len(posts) >= RECENT and all(o["storyline"] == me["storyline"] for o in posts[:RECENT]):
                W("최근 글 %d편이 모두 이 글과 같은 스토리라인(%s)입니다. 주제의 질문에 맞는 다른 스토리라인이 있는지 다시 봅니다. "
                  "이 스토리라인만 맞으면 본문 챕터를 나누는 기준을 최근 글과 다르게 잡습니다." % (RECENT, me["storyline"]))
            def edge(s):
                s = re.sub(r"\s+", "", s)
                return s[:SAME_HEAD], s[-SAME_HEAD:]
            for o in posts[:RECENT]:
                infos.append("  " + row("%s (%s)" % (o["slug"], o["date"]), o))
                a, b = edge(me["opening"]), edge(o["opening"])
                if me["opening"] and o["opening"] and min(len(re.sub(r"\s+", "", x)) for x in (me["opening"], o["opening"])) >= SAME_HEAD \
                        and (a[0] == b[0] or a[1] == b[1]):
                    how = "시작합니다" if a[0] == b[0] else "끝납니다"
                    part = me["opening"][:SAME_HEAD + 4] if a[0] == b[0] else me["opening"][-(SAME_HEAD + 4):]
                    W("요약 문단의 첫 문장이 최근 글 %s와 같은 말로 %s('%s'). 도입 문장이 같으면 다시 씁니다."
                      % (o["slug"], how, part.strip()))
                if len(me["kinds"]) > 1 and me["kinds"] == o["kinds"]:
                    W("챕터 구성이 최근 글 %s와 같습니다(챕터 %d개, 그림과 표와 코드 상자가 있는 자리가 같음). 챕터의 순서를 이 글의 "
                      "내용에 맞게 바꿉니다." % (o["slug"], len(me["kinds"])))
                elif sum(me["figures"]) > 0 and me["figures"] == o["figures"]:
                    W("그림 구성이 최근 글 %s와 같습니다(챕터별 그림 수 %s). 표나 목록에 없는 정보를 주는 그림만 남깁니다."
                      % (o["slug"], ",".join(map(str, me["figures"]))))
    imgs = {lang: [i.attrs.get("src", "") for i in col.find("img")] for lang, col in cols.items()}
    # The English side shows the same file or its English version: <name>-en.<ext> for <name>.<ext>.
    if len(imgs["ko"]) != len(imgs["en"]) or any(e not in (k, "%s-en%s" % os.path.splitext(k))
                                                 for k, e in zip(imgs["ko"], imgs["en"])):
        E("두 언어의 그림 파일 순서가 다릅니다. 영어 쪽은 같은 파일이거나 그 영어 버전(<이름>-en.<확장자>)이어야 합니다.")

    # 4. 그림, 표, 코드 상자
    base = os.path.dirname(os.path.abspath(path))
    for img in root.find("img"):
        s = img.attrs.get("src", "")
        if not img.attrs.get("alt", "").strip():
            E("그림에 alt가 없습니다: %s" % s)
        if re.match(r"^(https?:)?//", s) or s.startswith("data:"):
            E("그림은 페이지 옆의 파일로 둡니다(원격 주소와 data URI는 쓰지 않음): %s" % s[:80])
        elif not os.path.isfile(os.path.join(base, s)):
            E("그림 파일이 없습니다: %s" % s)
        if not (img.attrs.get("width", "").isdigit() and img.attrs.get("height", "").isdigit()):
            W("그림에 width와 height가 없습니다: %s" % s)
        if not img.inside("figure", "fig") or not img.inside("div", "canvas"):
            E("그림은 figure.fig 안의 div.canvas에 둡니다: %s" % s)
    for lang, word, tword in (("ko", "그림", "표"), ("en", "Figure", "Table")):
        caps = [squash(f.text()) for f in cols[lang].find("figcaption")]
        for n, c in enumerate(caps, 1):
            if not c.startswith("%s %d." % (word, n)):
                E("%s 그림 캡션 번호가 순서대로가 아닙니다 (%s %d. 이어야 함): %s" % (lang, word, n, c[:50]))
        # 본문 층의 표만 번호를 매긴다. 접는 상자 안의 표는 번호 없는 캡션을 쓴다(상자의 제목이 그 표를 가리킨다).
        tcaps = [squash(p.text()) for p in cols[lang].find("p", "cap") if not p.inside(*FOLD)]
        for n, c in enumerate(tcaps, 1):
            if not c.startswith("%s %d." % (tword, n)):
                E("%s 표 캡션 번호가 순서대로가 아닙니다 (%s %d. 이어야 함): %s" % (lang, tword, n, c[:50]))
        for p in cols[lang].find("p", "cap"):
            if p.inside(*FOLD) and re.match(r"%s \d+\." % tword, squash(p.text())):
                E("%s 접는 상자 안의 표 캡션에는 번호를 붙이지 않습니다: %s" % (lang, squash(p.text())[:50]))
        for d in cols[lang].find("details"):
            title = [k for k in d.kids if isinstance(k, Node) and k.tag == "summary"]
            if FOLD[1] not in d.cls():
                E('%s 접는 상자는 <details class="more">로 씁니다.' % lang)
            if d.inside("details"):
                E("%s 접는 상자 안에 접는 상자를 넣지 않습니다." % lang)
            if d.find("figure", "fig"):
                E("%s 그림은 접는 상자 안에 두지 않습니다: %s" % (lang, squash(title[0].text())[:40] if title else ""))
            if len(title) != 1 or not squash(title[0].text()):
                E("%s 접는 상자에 제목(summary)이 없습니다." % lang)
            else:
                # summary는 flex로 놓이므로 제목을 span 하나로 감싼다. 감싸지 않으면 제목 안의 <code>와 글자 사이가 벌어진다.
                inner = [k for k in title[0].kids if not (isinstance(k, str) and not k.strip())]
                if len(inner) != 1 or isinstance(inner[0], str) or inner[0].tag != "span":
                    E("%s 접는 상자의 제목은 <summary><span>제목</span></summary>으로 씁니다: %s" % (lang, squash(title[0].text())[:40]))
            if not [k for k in d.kids if isinstance(k, Node) and k.tag == "div" and "more-body" in k.cls()]:
                E("%s 접는 상자의 내용은 summary 다음의 div.more-body.prose 안에 둡니다." % lang)
        for f in cols[lang].find("figure", "fig"):
            if len(f.find("figcaption")) != 1:
                E("%s 그림에 캡션이 하나 있어야 합니다." % lang)
    for t in root.find("table"):
        if not t.inside("div", "scroll"):
            E("표는 div.scroll 안에 둡니다.")
    for s in root.find("div", "snippet"):
        if not s.find("span", "lang") or not s.find("button", "copy") or not [c for c in s.find("code") if c.inside("pre")]:
            E("코드 상자는 .snippet-bar(span.lang, button.copy)와 pre > code를 갖춥니다.")
    for p in root.find("pre"):
        if not p.inside("div", "snippet"):
            E("pre가 코드 상자(.snippet) 밖에 있습니다. 코드는 터미널 창 모양의 코드 상자 안에 쓰고 복사 버튼을 붙입니다.")

    # 5. 글자: 금지 기호, 영어 페이지의 한글
    def prose_nodes(scope):
        for n in scope.walk():
            if n.tag in ("p", "li", "h1", "h2", "h3", "td", "th", "figcaption", "blockquote", "summary") and not n.inside("pre"):
                yield n

    wrapn = wrap[0] if wrap else root
    seen = set()
    wording = WORDING + ([OPEN_WEIGHT_WORD] if OPEN_WEIGHT_DOC.search(wrapn.text(skip=("pre",))) else [])
    # The companion Markdown checker skips table rows and captions. Use the
    # same advisory rules for those elements, without treating them as errors.
    review_terms = runpy.run_path(os.path.join(HERE, "..", "..", "aws-blog-skills",
                                              "scripts", "lint_prose.py"))["context_hints"]
    for n in prose_nodes(wrapn):
        t = n.text(skip=("pre", "code"))
        if ((n.tag in ("td", "th", "figcaption") or (n.tag == "p" and "cap" in n.cls())) and n.inside("div", "l-ko")
                and not n.inside("blockquote")):
            for example, hint in review_terms(n.markdown_text(skip=("pre",))):
                W("표현 검토: %s (%s)" % (example, hint))
        for ch, name in BANNED.items():
            if ch in t and (ch, squash(t)[:30]) not in seen:
                seen.add((ch, squash(t)[:30]))
                E("%s(%s)은 쓰지 않습니다: %s" % (name, ch, squash(t)[:60]))
        if "→" in t and n.tag in ("p", "li") and not n.inside("table"):
            W("문장 안의 화살표(→)는 말로 풉니다: %s" % squash(t)[:60])
        # 낱말 규칙은 인라인 코드를 남긴 글에서 찾는다. <code>WHERE</code> 절의 "절"은 SQL의 절이다.
        tc = n.text(skip=("pre",))
        for pat, word, use in wording:
            m = pat.search(tc)
            shown = word or (squash(m.group(0)) if m else "")
            if m and (shown, squash(t)[:30]) not in seen:
                seen.add((shown, squash(t)[:30]))
                W("'%s'%s %s 씁니다. 다른 것을 가리키는 말이면 둡니다: %s" % (shown, topic(shown), use, squash(t)[:60]))
    for img in root.find("img"):
        for ch, name in BANNED.items():
            if ch in img.attrs.get("alt", ""):
                E("%s(%s)은 그림 alt에도 쓰지 않습니다: %s" % (name, ch, img.attrs["alt"][:60]))
    desc = re.search(r'<meta name="description" content="([^"]*)">', src)
    for ch, name in BANNED.items():
        if desc and ch in desc.group(1):
            E("%s(%s)은 요약(meta description, excerpt)에도 쓰지 않습니다: %s" % (name, ch, desc.group(1)[:60]))
    leaks = []
    for b in cols["en"].find("button", "copy"):
        if HANGUL.search(b.text()):
            leaks.append("복사 버튼: " + squash(b.text()))
    # 참조 동영상의 제목과 채널 이름은 동영상에 적힌 대로 두므로 영어 쪽의 한글로 세지 않는다
    theirs = {id(x) for s in cols["en"].kids if isinstance(s, Node) and s.tag == "section" for x in video_text(s)}
    for n in prose_nodes(cols["en"]):
        t = n.text(skip=("pre", "code"))
        if HANGUL.search(t) and id(n) not in theirs:
            leaks.append(squash(t)[:60])
    for n in wrapn.find("span", "l-en"):
        if not n.inside("div", "col") and HANGUL.search(n.text(skip=("code",))):
            leaks.append(squash(n.text())[:60])
    if leaks:
        W("영어 쪽에 한글이 있습니다 %d곳 (고유한 화면 이름이 아니면 번역): %s" % (len(leaks), " / ".join(leaks[:3])))
    for a in wrapn.find("a"):
        h = a.attrs.get("href", "")
        if h.startswith("http") and a.attrs.get("target") != "_blank":
            W("바깥 링크는 target=\"_blank\" rel=\"noopener\"로 엽니다: %s" % h[:70])
            break

    # 연재와 이어서 읽을 글: 이 블로그의 글을 가리키므로 check_urls.py가 보지 않는다. 저장소에서 글이 있는지와 제목이 같은지 본다
    for href, ko, en in onward(root):
        if os.path.basename(path) == href.rstrip("/").rsplit("/", 1)[-1] + "-report.html":
            E("이어서 읽을 글이나 연재의 링크가 이 글을 가리킵니다: %s" % href)
        elif "--blog" in opts:
            post = os.path.join(opts["--blog"], href.strip("/") + ".md")
            if not os.path.isfile(post):
                E("이어서 읽을 글이나 연재의 링크가 가리키는 글이 블로그에 없습니다: %s" % href)
                continue
            names = dict(re.findall(r'^(title|title_en):\s*"?(.*?)"?\s*$', open(post, encoding="utf-8").read(), re.M))
            for key, shown in (("title", ko), ("title_en", en)):
                real = squash(names.get(key, "").replace('\\"', '"'))
                if real and real != shown:
                    W("링크한 글의 제목이 게시한 제목과 다릅니다: %s (게시한 제목: %s)" % (shown, real))

    # 6. front matter
    front = opts.get("--front") or re.sub(r"-report\.html$", ".md", path)
    if os.path.isfile(front) and front != path:
        fm = open(front, encoding="utf-8").read()
        m = re.match(r"^---\n(.*?)\n---\n?(.*)$", fm, re.S)
        if not m:
            E("front matter 파일 형식이 아닙니다: %s" % front)
        else:
            kv = dict(re.findall(r"^([a-z_]+):\s*(.*)$", m.group(1), re.M))
            for k in ("title", "title_en", "layout", "report_src", "date", "category", "tags", "icon", "minutes", "excerpt", "excerpt_en"):
                if not kv.get(k, "").strip().strip('"'):
                    E("front matter에 %s 값이 없습니다." % k)
            if kv.get("layout") != "report":
                E("front matter의 layout은 report여야 합니다.")
            if kv.get("rail") != "true":
                E("front matter에 rail: true가 없습니다. 블로그의 레이아웃이 이 값을 보고 따라오는 목차를 그립니다.")
            if not kv.get("report_src", "").endswith("/" + os.path.basename(path)):
                E("front matter의 report_src가 이 파일을 가리키지 않습니다: %s" % kv.get("report_src"))
            if not re.match(r"^\d{4}-\d{2}-\d{2}$", kv.get("date", "")):
                E("front matter의 date는 YYYY-MM-DD 형식입니다.")
            if not kv.get("minutes", "").isdigit() or int(kv.get("minutes", "0")) <= 0:
                E("front matter의 minutes는 1 이상의 정수입니다.")
            if m.group(2).strip():
                E("front matter 파일에는 본문을 쓰지 않습니다. 본문은 리포트 HTML에 둡니다.")
            if "--blog" in opts:
                cfg = open(os.path.join(opts["--blog"], "_config.yml"), encoding="utf-8").read()
                cats = dict(re.findall(r"- name:\s*(.+?)\s*\n(?:\s+[a-z_]+:.*\n)*?\s+url:\s*(\S+)", cfg))
                if kv.get("category") not in cats:
                    E("category가 블로그 _config.yml의 blog_categories에 없습니다: %s" % kv.get("category"))
                elif not kv.get("report_src", "").startswith(cats[kv["category"]]):
                    E("report_src가 분류 폴더(%s) 아래가 아닙니다: %s" % (cats[kv["category"]], kv.get("report_src")))
                if not os.path.isfile(os.path.join(opts["--blog"], "assets", "icons", kv.get("icon", "") + ".svg")):
                    E("icon 파일이 블로그 assets/icons에 없습니다: %s" % kv.get("icon"))
    else:
        W("front matter 파일을 찾지 못해 검사하지 않았습니다: %s" % front)

    for i in infos:
        print("INFO  " + i)
    for e in errors:
        print("ERROR " + e)
    for w in warns:
        print("WARN  " + w)
    tables, code, folds = main_layer(cols["ko"])
    print("INFO  본문 층(ko): 읽는 시간 %d분, 표 %d개, 코드 상자 %d개, 접는 상자 %d개(안에 표 %d개, 코드 상자 %d개)"
          % (read_minutes(cols["ko"]), tables, code, folds, len(cols["ko"].find("table")) - tables,
             len(cols["ko"].find("div", "snippet")) - code))
    if not republished and read_minutes(cols["ko"]) > TARGET_MINUTES:
        print("INFO  읽는 시간의 목표는 6~%d분입니다. 정확성에 필요한 설명이 아니면 줄이거나 접는 상자로 옮깁니다." % TARGET_MINUTES)
    print("결과: ERROR %d / WARN %d" % (len(errors), len(warns)))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
