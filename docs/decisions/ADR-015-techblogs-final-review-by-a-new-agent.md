# ADR-015: A new agent reviews a techblogs post, and a script decides whether the post may be placed

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

---

<a id="english"></a>

# English

## Status
Accepted (2026-12-31)

## Context
The author asked for a review agent at the last step of techblogs: it checks whether the post follows the rules,
verifies the numbers and the test material, verifies the sources and looks for errors, and the post is published after
that review.

Until then the session that wrote a post also checked it. `check_post.py`, `lint_prose.py` and `check_urls.py` see form,
words and whether a link opens. None of them sees that a table differs from the log it was taken from, that a linked page
does not say what the post says it does, or that a cause contradicts the configuration shown next to it. The writing
session is a weak reader for exactly these: it remembers what it meant to write.

Two constraints come from this repository. The plugin ships no `agents/` folder at its root, so that an install runs
nothing and adds no agent to every session (`docs/reference/security.md`). And a rule that is only a sentence in SKILL.md
is skipped in a long session; the pre-check of aws-blog-skills became reliable when a script enforced it (ADR-010).

## Options Considered

### Option 1: An agent definition in `agents/`
- **Pros**: The tools can be limited in the definition; the agent has a name of its own.
- **Cons**: The first component of the plugin that is loaded in every session of every user, for one skill of fifteen.
  The structure tests forbid it for that reason. The instructions would sit apart from the skill they belong to.

### Option 2: A review step in SKILL.md, done by the writing session
- **Pros**: No second agent, so fewer tokens.
- **Cons**: The writer reviews its own text with its own memory of it. Nothing shows whether the step was done.

### Option 3: A new general-purpose agent with instructions from the skill, and a script as the gate
- **Pros**: The agent starts without the writer's context and reads the evidence itself. The instructions are one
  reference file of the skill. What can be decided by a script is decided by one, so an unfinished or outdated review
  cannot pass as a finished one.
- **Cons**: A review reads the whole post, its evidence and its sources in a context of its own, and that costs tokens
  for every new post.

## Decision
Option 3.

- **Who reviews**: SKILL.md step 6 starts one new `general-purpose` agent. Not a `fork`, which inherits the writer's
  judgement, and without a model of its own. The message holds paths, the kind of post and what the user decided, and no
  opinion about the post. The agent reads `references/final-review.md`, changes nothing in the post, runs no test again
  and writes one `report.json`.
- **What it reads**: `final_review.py --prepare` makes a round: both languages block by block, one id for every table,
  code box, figure, link and paragraph with a number, the text of each linked page fetched at that moment, and the output
  of the two checkers. The list of items is made by the script, so nothing is left out by the choice of the reviewer.
- **Evidence**: a result "일치" needs a quotation from a file or a saved page. The script looks the quotation up in the
  file, computes every calculation again and refuses the post itself as evidence. A value without evidence is a
  blocking finding.
- **The verdict** is computed from the findings and is no field of the report. A finding blocks or advises; a post passes
  when no blocking finding is open.
- **The gate**: a review belongs to one state of the page, its figures and its front matter file (a digest).
  `place_post.py` stops when that state has no passed review, and step 7 runs the check once more before a commit.
  `--no-review` is for a user who asks to leave the review out, and it says so in its output.
- **Rounds**: after a correction only what changed is open. An item that did not match stays open even when nothing
  changed. After three rounds with an open blocking finding the user decides. `--changes-only` reviews the correction of
  a published post against the published page.
- **Publishing stays with the user**: a passed review is no approval to commit or push.

aws-blog-skills is unchanged. Its posts are reviewed by people at AWS, and its pre-check (ADR-010) prepares for that.

## Consequences

### Positive
- A number, a source or a cause that is wrong in both languages is looked for by a reader who did not write it.
- The user sees a table of what was checked, with the count of each result, and the evidence stays in the work folder.
- A page that was changed after its review cannot be placed by mistake.

### Negative
- A new post costs one more agent run, and a corrected one a shorter second run (measured once: about 188k tokens and
  11 minutes, then about 89k and 2.6 minutes).
- The script proves that a quotation exists, not that it supports the sentence. That judgement stays with the agent, and
  evidence read from a picture or from a page that could not be saved is listed separately for that reason.
- A post without kept evidence cannot pass with its measured values. The logs of a test have to be kept until the post is
  published.
- A work folder from before this change has no review, so its next placement asks for one.

## References
- `skills/techblogs/SKILL.md` (steps 6 and 7), `skills/techblogs/references/final-review.md`
- `skills/techblogs/scripts/final_review.py`, `skills/techblogs/scripts/place_post.py`
- `tests/structure/test-techblogs-final-review.sh`
- [ADR-005](ADR-005-techblogs-personal-blog-workflow.md), [ADR-010](ADR-010-blog-precheck-adapted-into-aws-blog-skills.md)

---

<a id="korean"></a>

# 한국어

## 상태
채택 (2026-12-31)

## 배경
저자가 techblogs의 마지막 단계에 검수 에이전트를 두어 달라고 요청했습니다. 에이전트가 글이 규칙을 따르는지 보고, 수치와
테스트 자료를 검증하고, 참조 자료를 검증하고, 오류를 찾은 뒤에 글을 발행하는 구성입니다.

그전에는 글을 쓴 세션이 검사도 했습니다. `check_post.py`, `lint_prose.py`, `check_urls.py`는 형식과 낱말, 링크가 열리는지를
봅니다. 표가 원본 로그와 다른지, 링크한 문서에 글이 말하는 내용이 있는지, 원인 설명이 바로 옆의 설정과 모순되는지는 어느
스크립트도 보지 못합니다. 글을 쓴 세션은 쓰려고 했던 내용을 기억하므로 이런 오류를 찾기 어렵습니다.

이 저장소의 제약이 두 가지 있습니다. 플러그인은 루트에 `agents/` 폴더를 두지 않습니다. 설치만으로 실행되는 것이 없고
모든 세션에 에이전트가 추가되지 않게 하기 위해서입니다(`docs/reference/security.md`). 그리고 SKILL.md의 문장으로만 둔
규칙은 긴 세션에서 건너뛰게 됩니다. aws-blog-skills의 사전 점검도 스크립트가 강제한 뒤에 확실히 지켜졌습니다(ADR-010).

## 검토한 옵션

### 옵션 1: `agents/`에 에이전트 정의 두기
- **장점**: 정의에서 도구를 제한할 수 있고 에이전트에 고유한 이름이 생깁니다.
- **단점**: skill 열다섯 개 가운데 하나를 위해 모든 사용자의 모든 세션에 로드되는 첫 구성 요소가 됩니다. 구조 테스트가 같은
  이유로 막고 있습니다. 지시문도 그 지시문이 속한 skill과 떨어진 곳에 있게 됩니다.

### 옵션 2: 글을 쓴 세션이 SKILL.md의 검수 단계를 직접 실행하기
- **장점**: 두 번째 에이전트가 없어 토큰이 적게 듭니다.
- **단점**: 글쓴이가 자기 기억을 가진 채 자기 글을 검수합니다. 단계를 실행했는지 보여 주는 기록이 없습니다.

### 옵션 3: skill의 지시서를 읽는 새 general-purpose 에이전트와 관문 역할을 하는 스크립트
- **장점**: 에이전트가 글쓴이의 맥락 없이 시작해 근거를 직접 읽습니다. 지시문은 skill의 참조 파일 하나입니다. 스크립트로
  판정할 수 있는 것은 스크립트가 판정하므로 끝나지 않았거나 오래된 검수가 끝난 검수로 처리되지 않습니다.
- **단점**: 검수마다 글 전체와 근거, 출처를 별도의 컨텍스트에서 읽으므로 새 글마다 토큰이 듭니다.

## 결정
옵션 3을 선택했습니다.

- **검수하는 주체**: SKILL.md 6단계가 `general-purpose` 에이전트 하나를 새로 호출합니다. `fork`는 글쓴이의 판단을
  물려받으므로 쓰지 않고 모델은 지정하지 않습니다. 메시지에는 경로, 글의 종류, 사용자가 정한 것만 적고 글에 대한 의견은
  적지 않습니다. 에이전트는 `references/final-review.md`를 읽고, 글을 고치거나 테스트를 다시 실행하지 않으며
  `report.json` 하나를 씁니다.
- **읽는 자료**: `final_review.py --prepare`가 회차를 만듭니다. 두 언어를 블록마다 나란히 놓고, 표, 코드 상자, 그림, 링크,
  숫자가 있는 문단마다 번호를 붙이고, 링크한 문서의 글을 그 시점에 받고, 두 검사기의 출력을 함께 둡니다. 항목의 목록은
  스크립트가 만들므로 검수자의 선택으로 빠지는 항목이 없습니다.
- **근거**: "일치"라는 결과에는 파일이나 저장한 문서의 인용이 있어야 합니다. 스크립트가 파일에서 인용을 찾고, 계산식을 다시
  계산하고, 글 자체를 근거로 적으면 거절합니다. 근거가 없는 수치는 차단 지적입니다.
- **판정**은 지적에서 계산하며 보고서의 항목으로 두지 않습니다. 지적은 차단과 권고로 나누고, 남은 차단 지적이 없으면
  통과입니다.
- **관문**: 검수는 페이지, 그림, front matter 파일의 한 상태(digest)에 속합니다. `place_post.py`는 지금 상태의 검수가
  통과하지 않았으면 멈추고, 7단계는 커밋하기 전에 검사를 한 번 더 실행합니다. `--no-review`는 사용자가 검수를 빼라고 한
  때에 쓰며 출력에 그 사실을 적습니다.
- **회차**: 글을 고친 뒤에는 바뀐 부분만 확인할 항목으로 남습니다. 일치하지 않은 항목은 글이 바뀌지 않아도 남습니다. 차단
  지적이 세 회차 동안 남으면 사용자가 결정합니다. `--changes-only`는 게시된 글의 수정을 게시본과 비교해 검수합니다.
- **발행은 사용자의 결정**: 검수를 통과했다고 커밋이나 push를 승인받은 것은 아닙니다.

aws-blog-skills는 바꾸지 않았습니다. 그 글은 AWS의 사람이 리뷰하며, 사전 점검(ADR-010)은 그 리뷰를 준비하는 단계입니다.

## 결과

### 긍정적
- 두 언어에 똑같이 틀리게 쓴 수치, 출처, 원인을 글을 쓰지 않은 독자가 찾습니다.
- 사용자는 확인한 것과 결과별 개수를 표로 보고, 근거는 작업 폴더에 남습니다.
- 검수한 뒤에 바뀐 페이지가 실수로 배치되지 않습니다.

### 부정적
- 새 글마다 에이전트 실행이 한 번 더 필요하고, 고친 글에는 더 짧은 두 번째 실행이
  필요합니다(한 번 측정한 값: 약 188k 토큰과 11분, 이어서 약 89k 토큰과 2.6분).
- 스크립트는 인용이 있다는 사실을 증명하지만 그 인용이 문장을 뒷받침하는지는 증명하지 못합니다. 그 판단은 에이전트의
  몫입니다. 같은 이유로 그림이나 저장하지 못한 문서에서 읽은 근거는 따로 표시합니다.
- 근거 자료를 남기지 않은 글은 측정값을 가진 채로 통과할 수 없습니다. 테스트 로그는 글을 발행할 때까지 보관해야 합니다.
- 이 변경 전에 만든 작업 폴더에는 검수 기록이 없으므로 다음에 배치할 때 검수를 먼저 해야 합니다.

## 참고 자료
- `skills/techblogs/SKILL.md`(6단계와 7단계), `skills/techblogs/references/final-review.md`
- `skills/techblogs/scripts/final_review.py`, `skills/techblogs/scripts/place_post.py`
- `tests/structure/test-techblogs-final-review.sh`
- [ADR-005](ADR-005-techblogs-personal-blog-workflow.md), [ADR-010](ADR-010-blog-precheck-adapted-into-aws-blog-skills.md)
