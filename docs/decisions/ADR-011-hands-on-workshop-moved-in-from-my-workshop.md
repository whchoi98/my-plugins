# ADR-011: The workshop skill moves in from the my-workshop plugin as hands-on-workshop

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

---

<a id="english"></a>

# English

## Status
Accepted (2026-11-29)

## Context
The author wrote workshop handbooks with `my-workshop`, a plugin for another coding tool (Codex):
github.com/whchoi98/my-workshop, one commit `c88aad7` of 2026-09-15, version `0.1.0+codex.20260915140926`. Its one skill
reads a real repository, writes a Korean Markdown course (chapters, prompt cards, facilitator notes, `course.json`) and
builds a static reader and a reading ZIP. The reader and the authoring patterns were extracted from the author's Jeju
Atlas repository.

The plugin was installed only in Codex, so Claude Code did not list the skill. The author asked for it to be available
in Claude Code, to be renamed from `my-workshop` to `hands-on-workshop`, and to be included in my-plugins.

## Options Considered

### Option 1: A separate Claude Code plugin from the my-workshop repository
Add `.claude-plugin/plugin.json` and a marketplace file to that repository and install it next to my-plugins.
- **Pros**: One source for both tools. Nothing new in my-plugins.
- **Cons**: A second plugin to install and release. The marketplace of my-plugins holds exactly one plugin (a test
  enforces it), so the plugin needs a marketplace of its own. The skill stays outside this repository's tests and
  release flow, and it is not `my-plugins:<skill>`, the one namespace the other skills call. Installed together with a
  copy in my-plugins, two skills would answer one request.

### Option 2: Vendor the skill (the mode of ui-deslop)
Copy `skills/my-workshop/` at a pinned commit through `scripts/sync_upstream_skills.py`.
- **Pros**: The source stays in one repository and the copy is checked against it.
- **Cons**: A vendored copy is never edited by hand, and this one needs edits: the new name, the paths and the calls
  of this plugin, the guard section. Every later correction would need a commit in the source, a sync and a pull
  request, for a skill whose author is the author of this repository.

### Option 3: Move the skill in as a native skill under the new name
- **Pros**: One install and one release. The skill is covered by the harness, it is called as
  `my-plugins:hands-on-workshop`, and it calls kor-deslop, the diagram skills and setup. A correction is one edit here.
- **Cons**: The Codex plugin keeps its own copy under the earlier name and does not follow. The reader template brings
  a Node build (run in each course folder) and two font files into the plugin.

## Decision
Option 3. `skills/my-workshop/` of the source at `c88aad7` is copied to `skills/hands-on-workshop/` and edited here.

What was left out: `agents/openai.yaml` (an agent file of the other tool) and the plugin-level files of the source
(its two manifests, README, screenshots, `scripts/package_plugin.py`).

What changed:
- SKILL.md is rewritten in the form of this plugin: a Korean description with trigger phrases and the neighbouring
  skills, `${CLAUDE_SKILL_DIR}` paths and the plugin-cache rule, the source-material guard section, calls to
  `my-plugins:kor-deslop`, `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design` and `my-plugins:setup`, and a
  `CLAUDE.md` that points at the generated `AGENTS.md` for a course folder edited with Claude Code. The workflow and
  its rules are the source's.
- A step that removes AI slop from the course text was added at the author's request (step 4): word and format rules
  for a handbook, `../aws-blog-skills/scripts/lint_prose.py` on every chapter, reference document and card, then
  `my-plugins:kor-deslop` check-only (`my-plugins:eng-deslop` for English text, `my-plugins:ui-deslop` for a changed
  screen). It is the way techblogs and html-report check their text, so one set of word rules covers every writing
  skill. The example course, the writing templates and the references were brought in line with those rules
  (`# 00. 제목` titles, no middle dot, 조건 for 계약, no 절 for a part of a text).
- `scripts/create_workshop.py` refuses an output path anywhere inside the skill folder (the source refused the template
  folder only), because the skill folder is the plugin cache.
- The authoring guide and the card template name `CLAUDE.md` next to `AGENTS.md`; the template's README names the skill.

What was kept on purpose: the reader's identifiers. `build.mjs` writes `my-workshop/v1` into `site/.workshop-site.json`
and `package_handbook.py` accepts that value only; `theme.js` keys the reading record and the theme by `my-workshop:`;
`pwa.mjs` names its caches `my-workshop-…`; the reader package is `my-workshop-reader`; the default brand is
"My Workshop". A new value would make the builder treat a site built before the rename as another generator's and would
drop the reading records of handbooks already published. SKILL.md lists these names, and a test fails when the earlier
name appears in any other file of the skill.

The unit tests of the source (`tests/test_workshop.py`) are carried over to
`tests/fixtures/hands-on-workshop/test_workshop.py`. The reader's own tests stay in the template, because they are
copied into every course. `setup` reports the Node version (the reader needs 24.18.1 or newer in the 24 line) as a note
and installs nothing for this skill.

The author owns both repositories. The copy here ships under this repository's MIT license; the two bundled NanumSquare
font files keep the SIL Open Font License, with the license file next to them.

## Consequences

### Positive
- The skill is installed with my-plugins and listed by Claude Code as `my-plugins:hands-on-workshop`.
- `tests/structure/test-hands-on-workshop.sh` checks the skill, runs the generator and the unit tests, and builds and
  packages the example course offline when Node 24 and the npm cache allow it.
- A correction to workshop writing is made in one place, next to the author's other writing skills.

### Negative
- Two copies exist. The Codex plugin `my-workshop@personal` keeps the earlier name and does not receive changes made
  here; the Codex port of my-plugins has to be ported again to carry the new skill.
- The plugin grows by about 0.9 MB, most of it the two font files.
- The reader build downloads its packages with `npm ci` on the first run in a course folder, so a first build needs
  the network; the tests therefore build only from the npm cache.
- The AI prompt card of the reader opens on the Codex tab first, as in the source. Nothing was changed there.

## References
- Source: https://github.com/whchoi98/my-workshop (`c88aad7`)
- `skills/hands-on-workshop/SKILL.md`, `skills/CLAUDE.md`, `NOTICE.md`
- [ADR-002](ADR-002-merge-four-plugins-into-one.md): one plugin and one namespace
- [ADR-008](ADR-008-vendored-skills-synced-by-pull-request.md): what vendoring is for

---

<a id="korean"></a>

# 한국어

## 상태
승인 (2026-11-29)

## 배경
글쓴이는 워크숍 교재를 `my-workshop`으로 만들어 왔습니다. 다른 코딩 도구(Codex)용 플러그인이며
github.com/whchoi98/my-workshop에 2026-09-15의 커밋 `c88aad7` 하나가 있고 버전은 `0.1.0+codex.20260915140926`입니다.
이 플러그인의 skill 하나가 실제 저장소를 읽고 한국어 Markdown 과정(장, 프롬프트 카드, 진행자 안내, `course.json`)을 쓴 뒤
정적 리더와 읽기용 ZIP을 빌드합니다. 리더와 집필 방식은 글쓴이의 Jeju Atlas 저장소에서 추출했습니다.

이 플러그인은 Codex에만 설치되어 있어서 Claude Code의 skill 목록에 나오지 않았습니다. 글쓴이는 세 가지를 요청했습니다.
Claude Code에서도 쓸 수 있게 할 것, 이름을 `my-workshop`에서 `hands-on-workshop`으로 바꿀 것, my-plugins에 포함할 것입니다.

## 검토한 옵션

### 옵션 1: my-workshop 저장소를 별도의 Claude Code 플러그인으로 설치
그 저장소에 `.claude-plugin/plugin.json`과 마켓플레이스 파일을 더해 my-plugins 옆에 설치합니다.
- **장점**: 두 도구가 원본 하나를 씁니다. my-plugins에는 새로 들어오는 것이 없습니다.
- **단점**: 설치하고 릴리스할 플러그인이 하나 늘어납니다. my-plugins의 마켓플레이스는 플러그인을 하나만 담으므로(테스트가
  강제) 따로 마켓플레이스가 필요합니다. skill이 이 저장소의 테스트와 릴리스 절차 밖에 남습니다. 다른 skill이 부르는 이름인
  `my-plugins:<skill>`도 되지 않습니다. my-plugins의 사본과 함께 설치하면 한 요청에 skill 두 개가 반응합니다.

### 옵션 2: skill을 vendoring(ui-deslop의 방식)
`scripts/sync_upstream_skills.py`로 `skills/my-workshop/`을 고정한 커밋에서 복사합니다.
- **장점**: 원본이 저장소 한 곳에 남고 사본을 원본과 대조합니다.
- **단점**: vendoring한 사본은 손으로 수정하지 않는데, 이 skill은 수정이 필요합니다. 새 이름, 이 플러그인의 경로와 호출,
  입력 자료 규칙이 그렇습니다. 이후의 교정마다 원본 커밋, 동기화, pull request가 필요합니다. 원본의 작성자는 이 저장소의
  작성자입니다.

### 옵션 3: 새 이름의 skill로 이 저장소에 옮김
- **장점**: 설치와 릴리스가 한 번입니다. skill이 하네스의 검사를 받고 `my-plugins:hands-on-workshop`으로 불리며
  kor-deslop, 다이어그램 skill, setup을 부릅니다. 교정은 이 저장소에서 한 번 수정하면 됩니다.
- **단점**: Codex 플러그인은 이전 이름의 사본을 따로 갖고 있어 변경이 전달되지 않습니다. 리더 템플릿과 함께 Node
  빌드(교재 폴더마다 실행)와 폰트 파일 두 개가 플러그인에 들어옵니다.

## 결정
옵션 3을 선택합니다. 원본 `c88aad7`의 `skills/my-workshop/`을 `skills/hands-on-workshop/`으로 복사하고 이 저장소에서
수정합니다.

가져오지 않은 것: `agents/openai.yaml`(다른 도구의 agent 파일)과 원본의 플러그인 단위 파일(매니페스트 두 개, README,
화면 캡처, `scripts/package_plugin.py`).

바꾼 것:
- SKILL.md를 이 플러그인의 형식으로 다시 썼습니다. 트리거 문구와 이웃 skill을 적은 한국어 description,
  `${CLAUDE_SKILL_DIR}` 경로와 플러그인 캐시 규칙, 입력 자료 규칙, `my-plugins:kor-deslop`, `my-plugins:aws-diagram`,
  `my-plugins:aws-diagram-design`, `my-plugins:setup` 호출, Claude Code로 편집할 교재 폴더에 두는 `CLAUDE.md`(생성된
  `AGENTS.md`를 가리킴)가 들어갔습니다. 작업 순서와 규칙은 원본의 것입니다.
- 글쓴이의 요청으로 교재 문장의 AI 슬롭을 빼는 단계(4단계)를 더했습니다. 교재용 낱말 규칙과 표기 규칙을 적용하고, 장과 참고
  문서, 카드마다 `../aws-blog-skills/scripts/lint_prose.py`를 실행한 뒤 `my-plugins:kor-deslop`으로 점검만 합니다(영어 문장은
  `my-plugins:eng-deslop`, 화면을 바꿨으면 `my-plugins:ui-deslop`). techblogs와 html-report가 글을 검사하는 방식과 같아서 낱말
  규칙 한 벌이 글을 쓰는 skill 전체에 적용됩니다. 예제 과정, 작성 템플릿, 참조 문서도 이 규칙에 맞췄습니다(제목은
  `# 00. 제목`, 가운뎃점 없음, 계약은 조건으로, 글의 한 부분을 가리키는 절은 쓰지 않음).
- `scripts/create_workshop.py`가 skill 폴더 안의 모든 출력 경로를 거부합니다(원본은 템플릿 폴더만 거부). skill 폴더가
  플러그인 캐시이기 때문입니다.
- 집필 가이드와 카드 템플릿에 `AGENTS.md`와 함께 `CLAUDE.md`를 적었고, 템플릿의 README가 이 skill의 이름을 씁니다.

일부러 그대로 둔 것은 리더의 식별자입니다. `build.mjs`는 `site/.workshop-site.json`에 `my-workshop/v1`을 쓰고
`package_handbook.py`는 그 값만 받습니다. `theme.js`는 읽기 기록과 테마를 `my-workshop:`으로 구분해 저장합니다. `pwa.mjs`는
캐시 이름을 `my-workshop-…`으로 짓습니다. 리더 패키지 이름은 `my-workshop-reader`, 기본 brand는 "My Workshop"입니다.
값을 바꾸면 빌더가 이름을 바꾸기 전에 만든 사이트를 다른 생성기의 것으로 취급합니다. 이미 게시한 교재의 읽기 기록도
사라집니다. SKILL.md가 이 이름들을 나열합니다. skill의 다른 파일에 이전 이름이 나오면 테스트가 실패합니다.

원본의 단위 테스트(`tests/test_workshop.py`)는 `tests/fixtures/hands-on-workshop/test_workshop.py`로 옮겼습니다. 리더의
테스트는 교재 폴더마다 복사되는 파일이므로 템플릿에 그대로 둡니다. `setup`은 Node 버전(리더는 24.18.1 이상, 24 계열이
필요)을 안내로만 알리고 이 skill을 위해 설치하는 것은 없습니다.

두 저장소의 소유자는 글쓴이입니다. 이 저장소의 사본은 이 저장소의 MIT 라이선스로 배포됩니다. 함께 들어 있는 나눔스퀘어
폰트 파일 두 개는 SIL Open Font License를 유지하며 라이선스 파일이 같은 폴더에 있습니다.

## 결과

### 긍정적
- skill이 my-plugins와 함께 설치되고 Claude Code에 `my-plugins:hands-on-workshop`으로 나옵니다.
- `tests/structure/test-hands-on-workshop.sh`가 skill을 검사하고 생성기와 단위 테스트를 실행합니다. Node 24와 npm 캐시가
  있으면 예제 과정을 오프라인으로 빌드하고 패키징합니다.
- 워크숍 집필 규칙의 교정을 글쓴이의 다른 글쓰기 skill과 같은 곳에서 한 번만 합니다.

### 부정적
- 사본이 둘입니다. Codex 플러그인 `my-workshop@personal`은 이전 이름을 유지하고 이 저장소의 변경을 받지 않습니다.
  my-plugins의 Codex 이식본은 다시 이식해야 새 skill이 들어갑니다.
- 플러그인이 약 0.9 MB 커집니다. 대부분 폰트 파일 두 개입니다.
- 리더 빌드는 교재 폴더에서 처음 실행할 때 `npm ci`로 패키지를 내려받으므로 첫 빌드에 네트워크가 필요합니다. 그래서
  테스트는 npm 캐시로만 빌드합니다.
- 리더의 AI 프롬프트 카드는 원본처럼 Codex 탭이 먼저 열립니다. 이 부분은 바꾸지 않았습니다.

## 참고 자료
- 원본: https://github.com/whchoi98/my-workshop (`c88aad7`)
- `skills/hands-on-workshop/SKILL.md`, `skills/CLAUDE.md`, `NOTICE.md`
- [ADR-002](ADR-002-merge-four-plugins-into-one.md): 플러그인 하나와 이름공간 하나
- [ADR-008](ADR-008-vendored-skills-synced-by-pull-request.md): vendoring의 용도
