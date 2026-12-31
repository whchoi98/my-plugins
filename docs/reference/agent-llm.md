# Agent · LLM / 에이전트 · LLM 구현 상세

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

<a id="english"></a>
## English

### 1. Overview
The plugin's "model logic" is fifteen skills and three command prompts: Markdown instructions Claude follows
inside the user's Claude Code session. There is no SDK call, prompt template file, subagent or model
configuration. Claude Code loads every skill and command `description` in every session, the SKILL.md body when
one fires, and reference files only when a step asks for them. Skills chain through the Skill tool as
`my-plugins:<skill>`; deterministic checks are bundled scripts the model must run instead of judging by eye.

### 2. Components
| Skill | Entry | What the model does | Read on demand |
|---|---|---|---|
| aws-blog-skills | `skills/aws-blog-skills/SKILL.md` | Steps 0-8: scope, fact and URL check, skeleton and draft, style rules and 윤문, diagrams, structure check, pre-check (six criteria scored into `gate-report.md`, checked by `check_gate.py`; the score table is shown to the user without being asked), packaging (with `wordpress.md` from `md_to_wordpress.py`), rule registration; the notice text after publishing as a follow-up | `references/` per step: structure, style, humanize-checklist, verification, diagrams, exemplars, collaboration, precheck, publishing |
| aws-diagram | `skills/aws-diagram/SKILL.md` | Map the system to AWS services, look up exact icons with `find_icon.py` (the official icon for a service, a pictogram or a concept icon with `--set pictogram,concept` for what is not a service), compose SVG, inline icons with `embed.py` | `references/diagram_guide.md` (read in full) |
| aws-diagram-design | `skills/aws-diagram-design/SKILL.md` | Apply the AWS edition rules (§0 and the block after it), pick a semantic pattern and one of the source's visual types, state the plan, draw HTML/SVG on the 4px grid, render and look, pass the taste gate, export | `visual-type-guide.md` to choose the type and `references/type-*.md` for it, `drawing-checklist.md`, `style-guide.md` and `primitive-aws-icons.md` (the edition's), `primitives-core.md`, `layout-budget.md`, `semantic-patterns.md`, `animation.md`, `profiles.md`, export and import references |
| kor-deslop | `skills/kor-deslop/SKILL.md` | One pass: rule priority, meaning preservation, severity-based fixes, six self-checks, three output modes | `references/patterns.md` (98 patterns and principles) and `references/lexicon.md` (197 words), each read once per run |
| aws-ppt-skills | `skills/aws-ppt-skills/SKILL.md` | Confirm the output format (PPT, HTML or both), theme, audience, presenter and content; paste the pptxgenjs helpers; build, apply template, lint, render, inspect; a diagram is drawn from shapes, lines and AWS icons with the helpers of `references/diagrams.md`, never placed as a picture; for an HTML deck convert the checked `.pptx` and check the page in a browser | `references/diagrams.md` (before the first diagram), `references/html-deck.md` |
| consulting-ppt-white-ppt | `skills/consulting-ppt-white-ppt/SKILL.md` | Confirm client, logo and chapters; derive the accent; compose with `consult_helpers.js`; fix and render | `examples/build_sample.js` |
| pptx-template-fill | `skills/pptx-template-fill/SKILL.md` | Inventory shapes, write a mapping table, fill runs, cells and chart caches in place, unify fonts, QA | `references/recipes.md` |
| aws-reports | `skills/aws-reports/SKILL.md` | Pick the report type (benchmark or PoC), gather data and the PoC success criteria, compute numbers and verdicts in Python, write one Markdown draft, remove AI slop from it (step 7: `lint_prose.py` with `hard_findings=0`, then kor-deslop check-only), build Word + HTML with `report.mjs`, run `check_report.py --profile`, look at the previews | `references/` per type: `benchmark-structure.md`, or `poc-structure.md` + `poc-verdict-rules.md`; always `markdown-spec.md`, `style-rules.md`; `assets/examples/<type>/` |
| html-report | `skills/html-report/SKILL.md` | Pick research or general, gather content, sources and the sharing scope, copy the template, fill Korean and English pairs, remove AI slop from the text (step 5: `lint_prose.py` on the Korean text, kor-deslop check-only, eng-deslop for the English side), embed images, run `check_html.py`, look at the four previews | `references/design-spec.md` (read once), `assets/template.html` |
| techblogs | `skills/techblogs/SKILL.md` | Fix the material and scope (a new post with a storyline chosen by the question of its topic, a feature-test post among them, or a published AWS blog post brought in with `import_aws_post.py`), verify facts and links, write the Korean fragment, remove AI tells, write the English fragment, put a reference video into `meta.json` (`video_thumb.py`; the build writes its part right above the references), build with `build_post.py`, run `check_post.py`, `lint_prose.py` and `check_urls.py`, have a new general-purpose agent review the whole post (step 6: `final_review.py --prepare`, the agent, the check of its report, corrections, the next round), show the review screen with `review_post.py --serve` before the user is asked for a review (a revision next to the version shown before), place into the blog repository with `place_post.py --build`, look at the previews | `references/writing-rules.md` (when fixing the scope), `references/design-spec.md` (before writing), `references/publish.md` (for the review screen and when placing); the review agent reads `references/final-review.md`; aws-blog-skills `references/style.md`, `humanize-checklist.md`, `verification.md` |
| aws-infographic | `skills/aws-infographic/SKILL.md` | Fix the scope in one round of questions (sizes, sources, AWS mapping, deck theme and audience), verify every number against primary sources, design sections around one visual each, write the page modules, build with `buildkit.py` until the QA report is empty, write the PowerPoint of the same layout with `pptkit.py` (nothing left out, `check_editable.py` clean), then rebuild the content as an editable deck through aws-ppt-skills and run `check_editable.py`. A request with the wording "상세 아키텍처" gets one detailed architecture figure started from `assets/detail_arch_template.py` (no series, overview or deck question; the deck on request only) | `references/ppt-deck.md` (before the deck), `references/detailed-architecture.md` (before a detailed architecture figure) |
| hands-on-workshop | `skills/hands-on-workshop/SKILL.md` | Read the repository and fix the scope (participants, result, time; 120 minutes when none is given), create the course folder with `create_workshop.py`, write the chapters, prompt cards and facilitator notes from the writing templates, edit `course.json`, remove AI slop from the text (`lint_prose.py` with `hard_findings=0`, then kor-deslop check-only), then run `npm ci`, `npm run check` and `npm run package` in that folder and report the paths, the checks that ran and what was not verified | `references/authoring.md`, `references/reader.md`, `references/verification.md`, `assets/chapter.md`, `assets/prompt.md`, `assets/facilitator.md` |
| ui-deslop | `skills/ui-deslop/SKILL.md` | Audit the screen against the signs (a Korean, Japanese or Chinese screen with the rules of `cjk.md` first), decide how much to change, write a five-line direction and wait for the user, who also agrees to a generated image, fix in ordered passes (spacing, color, icons, copy, type, layout, details, visuals, motion), check and report; a story video on request | `references/signs.md`, `tokens.md`, `visuals.md`, `effects.md`, `rtl.md`, `cjk.md`, `refs.md` |
| eng-deslop | `skills/eng-deslop/SKILL.md` | Read the whole piece, rewrite the affected passages, read the result aloud, compare it with the original so that no fact changed; pasted text and text inside another task get the finished text only, a named file is edited | none (the patterns are in the body) |
| setup | `skills/setup/SKILL.md` | Check, install user-level items, ask before the sudo step, re-check and report `missing:` | none |
| commands | `commands/*.md` | `export-diagram`, `import-drawio`, `import-excalidraw`, `import-mermaid`, `import-plantuml` follow the aws-diagram-design references instead of restating them; the sync writes them from the source's commands | `skills/aws-diagram-design/references/export.md`, `import-*.md`, `output-spec.md` |

**How skills chain.**

| Caller | Calls | When |
|---|---|---|
| aws-blog-skills | `my-plugins:aws-diagram` | AWS service architecture figures (step 4) |
| aws-blog-skills | `my-plugins:aws-diagram-design`, then `/my-plugins:export-diagram`; `/my-plugins:import-drawio`, `/my-plugins:import-mermaid` | Structure diagrams, and redrawing existing draw.io or Mermaid figures (step 4, `references/diagrams.md`) |
| aws-blog-skills | `my-plugins:kor-deslop` (check-only) | Self-check for remaining AI tells after the draft and before packaging (step 3, `references/humanize-checklist.md`) |
| aws-ppt-skills | files of `aws-diagram` and `aws-diagram-design`, without a Skill call | Icon names from `find_icon.py` and the form of a structure diagram from §3 of the design skill. The diagram itself is drawn from shapes in the deck, and graphs stay native pptxgenjs charts |
| aws-reports | `my-plugins:aws-diagram` | Architecture figure in the method section, converted with `svg2png.py` |
| aws-reports | `my-plugins:kor-deslop` (check-only) | AI slop in the manuscript after the draft and before the build (step 7) |
| html-report | `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`, `my-plugins:kor-deslop` (check-only), `my-plugins:eng-deslop` | Figures; AI slop in the Korean and the English text before the page is bundled (step 5) |
| techblogs | `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`, `my-plugins:aws-infographic`, `my-plugins:kor-deslop` (check-only) | Figures (step 4; aws-infographic for the detailed architecture figure when the request says "상세 아키텍처"); the AI-tell check after the Korean draft (step 3) |
| techblogs | the Agent tool, one new `general-purpose` agent (no `fork`, no model named) | The final review of a built post before it is placed (step 6). Without the Agent tool the session reviews by the same instructions and the report says `self` |
| aws-diagram | `my-plugins:aws-infographic` | A request with the wording "상세 아키텍처" is handed over |
| aws-infographic | `my-plugins:aws-ppt-skills` | The editable deck once the infographic passes QA (step 9) |
| hands-on-workshop | `my-plugins:kor-deslop` (check-only), `my-plugins:eng-deslop`, `my-plugins:ui-deslop`, `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design` | AI slop in the course text after the draft (step 4): Korean, English, and the screen when it was changed; the overview figure of the course (an SVG) |
| aws-blog-skills, aws-ppt-skills, consulting-ppt-white-ppt, aws-reports, html-report, techblogs, aws-infographic, hands-on-workshop | `my-plugins:setup` | A tool or font is missing, or the Node version is outside the range of the workshop reader |

Charts and comparison figures specific to the blog are drawn by aws-blog-skills itself with `diagram_lib.py`,
which reads icons and fonts from `../aws-diagram-design/assets` (see [architecture.md](../architecture.md)).

**Token cost** (`claude --plugin-dir . plugin details my-plugins`, 2026-12-08; estimates):

| Component | Always-on | On invoke |
|---|---|---|
| aws-blog-skills | ~640 | ~7.5k |
| aws-diagram | ~920 | ~5.5k |
| aws-diagram-design (2026-12-26) | ~840 | ~15.2k |
| kor-deslop | ~210 | ~1.5k |
| aws-ppt-skills | ~460 | ~40.9k |
| consulting-ppt-white-ppt | ~590 | ~7.8k |
| pptx-template-fill | ~580 | ~3.9k |
| aws-reports | ~550 | ~4.7k |
| html-report | ~370 | ~3.6k |
| techblogs (2026-12-31) | ~560 | ~19.9k |
| aws-infographic | ~540 | ~8k |
| hands-on-workshop | ~450 | ~3.7k |
| ui-deslop (2026-12-26) | ~490 | ~18.1k |
| eng-deslop (2026-12-26) | ~380 | ~11.8k |
| setup | ~410 | ~1.8k |
| export-diagram, import-drawio, import-excalidraw, import-mermaid, import-plantuml (2026-12-26) | ~80, ~70, ~80, ~70, ~90 | ~2.3k, ~1.7k, ~1.8k, ~2.6k, ~1.7k |
| **Total always-on** | **~8.4k** | |

References come on top of the on-invoke figure. A chained run pays for each skill that fires: a blog post with
a structure diagram loads aws-blog-skills, aws-diagram-design and kor-deslop bodies in the same session.

### 3. Key Decisions
- Progressive disclosure: only descriptions are always loaded; bodies and references load on invoke, and
  references load per step, so a sentence fix does not pull in the diagram profile.
- aws-reports is one skill with two report types: one description (~430 always-on tokens; two skills cost ~980),
  and SKILL.md sends the model to the benchmark or PoC references after it picks the type
  ([ADR-003](../decisions/ADR-003-one-report-skill-global-npm.md)).
- Delegate, don't copy: aws-blog-skills calls the diagram skills and kor-deslop through the Skill tool instead of
  copying their rules ([ADR-002](../decisions/ADR-002-merge-four-plugins-into-one.md)). aws-ppt-skills reads the icon
  finder and the selection step of the diagram skills, and draws the diagram itself from shapes
  ([ADR-012](../decisions/ADR-012-deck-diagrams-drawn-from-shapes.md)).
- html-report fills a fixed template instead of rendering a draft: the model edits content only, and
  `check_html.py` verifies pairs, order, numbering and tokens ([ADR-004](../decisions/ADR-004-html-report-template-fill.md)).
- techblogs builds the page from fragments: the model writes `meta.json` and one body fragment per language,
  `build_post.py` copies the template's `<style>` and `<script>` unchanged, and `check_post.py` compares the two
  languages ([ADR-005](../decisions/ADR-005-techblogs-personal-blog-workflow.md)).
- The final review of techblogs runs in the context of its own agent: about 3.8k tokens of instructions, then the page in
  both languages, the evidence it opens and the linked pages. Measured once on 2026-12-31 with a published post (68 items,
  266 evidence files): about 188k tokens and 11 minutes for the whole post, about 89k more and 2.6 minutes for the second
  round. The session that wrote the post reads only the result table. A script checks the report instead of the session reading it
  ([ADR-015](../decisions/ADR-015-techblogs-final-review-by-a-new-agent.md)).
- aws-infographic keeps one source of content for three outputs: the page modules hold the text in a `T` dict,
  `buildkit.py` checks the drawing, `pptkit.py` writes the same drawing calls as PowerPoint objects of the same
  layout ([ADR-013](../decisions/ADR-013-infographic-same-layout-powerpoint.md)), and the deck is rebuilt from the same
  text with native PowerPoint objects instead of a pasted picture ([ADR-006](../decisions/ADR-006-infographic-editable-deck.md)).
- hands-on-workshop writes a course as Markdown and `course.json` in a folder of the target project; the model does
  not write the reader's HTML. `build.mjs` renders the pages and fails on a missing document, a broken link or a time
  budget that does not add up, and the reader's identifiers keep the skill's earlier name
  ([ADR-011](../decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md)).
- Descriptions route between neighbours: aws-diagram and aws-diagram-design each name the other "in this
  plugin" for the other kind of figure; consulting-ppt-white-ppt names aws-ppt-skills for seminar decks;
  aws-blog-skills states that it takes precedence over kor-deslop for blog drafts.
- ui-deslop and eng-deslop are other authors' prompts, copied at a pinned commit and never edited, so my-plugins
  controls only their `name` and `description`. The three deslop descriptions name each other: Korean text goes to
  kor-deslop, English text to eng-deslop, a screen to ui-deslop
  ([ADR-008](../decisions/ADR-008-vendored-skills-synced-by-pull-request.md)).
- aws-diagram-design is the source's prompt with the edition's text put in by a recipe: §0, the AWS edition rules
  and the checklist group of SKILL.md are blocks under `scripts/upstream/aws-diagram-design/blocks/`, and the rest is
  the source's text with its fonts, colors and names replaced. A rule of the edition is stated once, in the rules
  block, as what the output is, and the style guide carries the values
  ([ADR-009](../decisions/ADR-009-derived-skill-rebuilt-by-recipe.md)).
- Mechanical rules are scripts with exit codes (`lint_prose.py`, `check_structure.py`, `check_urls.py`, `check_gate.py`, geometry
  asserts in `diagram_lib.py`, `self_check.py`, `check_deck.py`, `qa_check.py`); SKILL.md keeps judgment and order.
- Paths: `${CLAUDE_SKILL_DIR}` is substituted in SKILL.md only (aws-blog-skills, setup); the diagram and deck
  skills define `SKILL_DIR` from "Base directory for this skill". Bash state does not persist between calls, so
  the model uses absolute paths ([ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md)).
- kor-deslop only subtracts: user request, then meaning preservation, then patterns; whole-sentence deletions are
  reported as candidates.
- aws-ppt-skills builds on empty masters and moves slides onto the bundled template with `apply_template.py`, so
  the template stays the only source of background, logo and footer. The template is one file
  (`AWS-PPT-Template-2027.pptx`): its dark slide master is the black theme, its light one the white theme, and it
  shows no page number.
- aws-blog-skills appends confirmed rules with `(YYYY-MM-DD 확정)` so later sessions can tell rule age from the text.

### 4. Code Pointers
- `skills/aws-blog-skills/SKILL.md`
- `skills/aws-blog-skills/references/diagrams.md`
- `skills/aws-blog-skills/references/humanize-checklist.md`
- `skills/aws-diagram/SKILL.md`
- `skills/aws-diagram-design/SKILL.md`
- `skills/kor-deslop/SKILL.md`
- `skills/kor-deslop/references/patterns.md`
- `skills/ui-deslop/SKILL.md`
- `skills/eng-deslop/SKILL.md`
- `scripts/upstream-skills.json`
- `skills/aws-ppt-skills/SKILL.md`
- `skills/aws-ppt-skills/references/diagrams.md`
- `skills/aws-ppt-skills/references/html-deck.md`
- `skills/consulting-ppt-white-ppt/SKILL.md`
- `skills/pptx-template-fill/SKILL.md`
- `skills/aws-reports/SKILL.md`
- `skills/aws-reports/references/poc-verdict-rules.md`
- `skills/html-report/SKILL.md`
- `skills/html-report/references/design-spec.md`
- `skills/techblogs/SKILL.md`
- `skills/techblogs/references/design-spec.md`
- `skills/techblogs/references/final-review.md`
- `skills/aws-infographic/SKILL.md`
- `skills/hands-on-workshop/SKILL.md`
- `skills/hands-on-workshop/references/reader.md`
- `skills/aws-infographic/references/ppt-deck.md`
- `skills/setup/SKILL.md`
- `commands/export-diagram.md`
- `skills/CLAUDE.md`

### 5. Cross-references
- Related modules: `skills/` (`skills/CLAUDE.md`)
- Related ADRs: [ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md),
  [ADR-002](../decisions/ADR-002-merge-four-plugins-into-one.md),
  [ADR-003](../decisions/ADR-003-one-report-skill-global-npm.md),
  [ADR-004](../decisions/ADR-004-html-report-template-fill.md),
  [ADR-005](../decisions/ADR-005-techblogs-personal-blog-workflow.md),
  [ADR-006](../decisions/ADR-006-infographic-editable-deck.md),
  [ADR-011](../decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md),
  [ADR-012](../decisions/ADR-012-deck-diagrams-drawn-from-shapes.md),
  [ADR-013](../decisions/ADR-013-infographic-same-layout-powerpoint.md)
- Related runbooks: [release-plugin.md](../runbooks/release-plugin.md),
  [setup-dependencies.md](../runbooks/setup-dependencies.md)

<a id="korean"></a>
## 한국어

### 1. 개요
이 플러그인의 "모델 로직"은 skill 15개와 command 프롬프트 3개입니다. 사용자의 Claude Code 세션 안에서 Claude가 따르는 Markdown 지침이며, SDK 호출, 프롬프트 템플릿 파일, 하위 에이전트, 모델 설정은 없습니다. Claude Code는 모든 skill과 command의 `description`을 매 세션 로드하고, skill이 실행될 때 SKILL.md 본문을, 단계가 요구할 때만 참조 파일을 읽습니다. skill끼리는 Skill 도구로 `my-plugins:<skill>`을 불러 이어지며, 결정적 검사는 모델이 눈으로 판단하는 대신 실행해야 하는 함께 배포되는 스크립트입니다.

### 2. 구성요소
| skill | 진입점 | 모델이 하는 일 | 필요할 때 읽는 것 |
|---|---|---|---|
| aws-blog-skills | `skills/aws-blog-skills/SKILL.md` | 0~8단계: 범위, 사실과 URL 검증, 골격과 초안, 문장 규칙과 윤문, 다이어그램, 구조 검사, 사전 점검(여섯 기준을 채점해 `gate-report.md`에 쓰고 `check_gate.py`로 확인. 점수표는 묻지 않아도 사용자에게 제시), 패키징(`md_to_wordpress.py`가 만든 `wordpress.md` 포함), 규칙 등록. 게시 후 공지 문구는 후속 요청으로 처리 | 단계별 `references/`: structure, style, humanize-checklist, verification, diagrams, exemplars, collaboration, precheck, publishing |
| aws-diagram | `skills/aws-diagram/SKILL.md` | 시스템을 AWS 서비스로 대응시키고, `find_icon.py`로 정확한 아이콘을 찾아(서비스는 공식 아이콘, 서비스가 아닌 것은 `--set pictogram,concept`으로 픽토그램이나 주제별 아이콘) SVG를 짜고, `embed.py`로 아이콘을 내장 | `references/diagram_guide.md`(전체를 읽음) |
| aws-diagram-design | `skills/aws-diagram-design/SKILL.md` | AWS 판 규칙(§0과 그 뒤 블록)을 적용하고, 의미 패턴과 원본의 시각 유형 중 하나를 골라 계획을 밝힌 뒤 4px 그리드로 HTML/SVG를 그리고, 렌더해서 확인하고 taste gate를 통과시킨 뒤 내보내기 | 유형을 고르는 `visual-type-guide.md`와 고른 유형의 `references/type-*.md`, `drawing-checklist.md`, AWS 판의 `style-guide.md`와 `primitive-aws-icons.md`, `primitives-core.md`, `layout-budget.md`, `semantic-patterns.md`, `animation.md`, `profiles.md`, 내보내기와 가져오기 참조 |
| kor-deslop | `skills/kor-deslop/SKILL.md` | 한 번에 처리: 규칙 우선순위, 의미 보존, 심각도별 수정, 자체 점검 6항목, 결과 전달 방식 3가지 | `references/patterns.md`(패턴과 원칙 98개)와 `references/lexicon.md`(낱말 197개), 실행마다 한 번씩 |
| aws-ppt-skills | `skills/aws-ppt-skills/SKILL.md` | 출력 형식(PPT, HTML, 둘 다), 테마, 청중, 발표자, 내용을 확인하고 pptxgenjs 헬퍼를 붙여 빌드, 템플릿 적용, lint, 렌더, 눈으로 확인. HTML 덱은 확인을 마친 `.pptx`를 변환한 뒤 브라우저에서 확인. 다이어그램은 그림으로 넣지 않고 `references/diagrams.md`의 helper로 도형, 선, AWS 아이콘을 써서 그림 | `references/diagrams.md`(첫 다이어그램을 그리기 전), `references/html-deck.md` |
| consulting-ppt-white-ppt | `skills/consulting-ppt-white-ppt/SKILL.md` | 고객 이름, 로고, 챕터를 확인하고 강조색을 뽑은 뒤 `consult_helpers.js`로 짜고, 고치고 렌더 | `examples/build_sample.js` |
| pptx-template-fill | `skills/pptx-template-fill/SKILL.md` | 도형 인벤토리, 매핑 표 작성, run, 표 셀, 차트 캐시를 제자리에서 채우고 폰트 통일, QA | `references/recipes.md` |
| aws-reports | `skills/aws-reports/SKILL.md` | 보고서 유형(벤치마크, PoC)을 고르고 데이터와 PoC 성공 기준을 모아 숫자와 판정을 Python으로 계산한 뒤, Markdown 원고 하나를 쓰고 원고의 AI 슬롭을 뺀 뒤(7단계: `lint_prose.py`의 `hard_findings=0`, 이어서 kor-deslop 점검만) `report.mjs`로 Word + HTML을 빌드하고 `check_report.py --profile`로 검사하고 미리보기를 확인 | 유형별 `references/`: `benchmark-structure.md` 또는 `poc-structure.md` + `poc-verdict-rules.md`, 항상 `markdown-spec.md`, `style-rules.md`, `assets/examples/<유형>/` |
| html-report | `skills/html-report/SKILL.md` | 조사 보고서인지 일반 보고서인지 정하고, 내용과 출처와 공유 범위를 모은 뒤, 템플릿을 복사해 한국어와 영어 짝을 채우고, 글의 AI 슬롭을 빼고(5단계: 한국어 글의 `lint_prose.py`, kor-deslop 점검만, 영어는 eng-deslop), 그림을 넣고, `check_html.py`를 실행하고, 미리보기 네 가지 화면을 확인 | `references/design-spec.md`(한 번), `assets/template.html` |
| techblogs | `skills/techblogs/SKILL.md` | 소재와 범위를 정하고(주제의 질문으로 스토리라인을 고른 새 글과 그 가운데 기능 테스트 글, 또는 `import_aws_post.py`로 가져온 게시된 AWS 블로그 글) 사실과 링크를 검증한 뒤 한국어 조각을 쓰고 AI 티를 없앤 다음 영어 조각을 쓰고 참조 동영상이 있으면 `video_thumb.py`로 받아 `meta.json`에 쓴 뒤(빌드가 참고 자료 바로 위에 파트를 만듦) `build_post.py`로 빌드해 `check_post.py`, `lint_prose.py`, `check_urls.py`를 실행하고 새 general-purpose 에이전트가 글 전체를 검수하게 한 뒤(6단계: `final_review.py --prepare`, 에이전트 호출, 보고서 검사, 수정, 다음 회차) 사용자에게 리뷰를 요청하기 전에 `review_post.py --serve`로 리뷰 화면을 열고(고친 버전은 이전에 보여 준 버전과 나란히) `place_post.py --build`로 블로그 저장소에 배치한 뒤 미리보기 화면을 확인 | `references/writing-rules.md`(범위를 정할 때), `references/design-spec.md`(본문을 쓰기 전), `references/publish.md`(리뷰 화면을 열 때와 배치할 때), 검수 에이전트는 `references/final-review.md`, aws-blog-skills의 `references/style.md`, `humanize-checklist.md`, `verification.md` |
| aws-infographic | `skills/aws-infographic/SKILL.md` | 범위를 한 번에 확인하고(크기, 원본, AWS 연계, 덱 테마와 청중 규모) 모든 수치를 1차 출처로 검증한 뒤 섹션마다 시각 표현 하나를 정해 장 모듈을 쓰고 `buildkit.py`로 QA 이슈가 0건이 될 때까지 빌드. `pptkit.py`로 같은 배치의 PowerPoint를 쓰고(옮기지 못한 요소 0, `check_editable.py` 통과), 이어서 같은 내용을 aws-ppt-skills로 편집 가능한 덱으로 다시 만들고 `check_editable.py` 실행. 요청에 "상세 아키텍처"라는 말이 있으면 `assets/detail_arch_template.py`에서 시작해 상세 아키텍처 그림 한 장을 만듦(시리즈, 통합 개요, 덱은 묻지 않고 덱은 요청할 때만) | `references/ppt-deck.md`(덱을 만들기 전), `references/detailed-architecture.md`(상세 아키텍처 그림을 만들기 전) |
| hands-on-workshop | `skills/hands-on-workshop/SKILL.md` | 저장소를 읽고 범위를 정한 뒤(참가자, 결과, 시간. 시간을 주지 않으면 120분) `create_workshop.py`로 교재 폴더를 만들고, 작성 템플릿으로 장과 프롬프트 카드, 진행자 안내를 쓰고 `course.json`을 편집한 뒤 문장의 AI 슬롭을 빼고(`lint_prose.py`의 `hard_findings=0`, 이어서 kor-deslop 점검만) 그 폴더에서 `npm ci`, `npm run check`, `npm run package`를 실행하고 경로, 실행한 검사, 검증하지 못한 범위를 보고 | `references/authoring.md`, `references/reader.md`, `references/verification.md`, `assets/chapter.md`, `assets/prompt.md`, `assets/facilitator.md` |
| ui-deslop | `skills/ui-deslop/SKILL.md` | 화면을 흔적 목록과 대조해 점검하고(한국어, 일본어, 중국어 화면은 `cjk.md`의 규칙을 먼저 읽음), 수정 범위를 정하고, 다섯 줄 방향을 써서 사용자 답을 기다린 뒤(이미지 생성도 이때 동의를 받음), 정해진 순서(간격, 색, 아이콘, 문구, 글꼴, 레이아웃, 세부, 그림, 모션)로 수정하고 확인해 보고. 요청하면 스토리 영상 | `references/signs.md`, `tokens.md`, `visuals.md`, `effects.md`, `rtl.md`, `cjk.md`, `refs.md` |
| eng-deslop | `skills/eng-deslop/SKILL.md` | 글 전체를 읽고 해당하는 부분을 다시 쓴 뒤 소리 내어 읽고 원문과 대조해 사실이 바뀌지 않았는지 확인. 붙여 넣은 글과 다른 작업에 포함된 글은 완성된 글만 돌려주고 지정한 파일은 그 파일을 수정 | 없음(패턴이 본문에 있음) |
| setup | `skills/setup/SKILL.md` | 점검, 사용자 영역 설치, sudo 단계 전에 허락받기, 재점검과 `missing:` 보고 | 없음 |
| command | `commands/*.md` | `export-diagram`, `import-drawio`, `import-excalidraw`, `import-mermaid`, `import-plantuml`은 aws-diagram-design 참조를 다시 적지 않고 따름. 동기화가 원본의 command에서 만듦 | `skills/aws-diagram-design/references/export.md`, `import-*.md`, `output-spec.md` |

**skill이 이어지는 방식.**

| 호출하는 쪽 | 부르는 것 | 언제 |
|---|---|---|
| aws-blog-skills | `my-plugins:aws-diagram` | AWS 서비스 아키텍처 그림(4단계) |
| aws-blog-skills | `my-plugins:aws-diagram-design` 뒤 `/my-plugins:export-diagram`, `/my-plugins:import-drawio`, `/my-plugins:import-mermaid` | 구조 다이어그램, 기존 draw.io나 Mermaid 그림 다시 그리기(4단계, `references/diagrams.md`) |
| aws-blog-skills | `my-plugins:kor-deslop`(점검만) | 초안 완성 직후와 패키징 직전의 자가 점검에서 남은 AI 티 확인(3단계, `references/humanize-checklist.md`) |
| aws-ppt-skills | `aws-diagram`과 `aws-diagram-design`의 파일(Skill 호출 없음) | 아이콘 이름은 `find_icon.py`에서, 구조 다이어그램의 형태는 design skill의 3번에서 가져옴. 다이어그램은 덱에서 도형으로 그리고, 그래프는 pptxgenjs 기본 차트로 유지 |
| aws-reports | `my-plugins:aws-diagram` | 측정 환경 섹션의 구성도. `svg2png.py`로 PNG 변환 |
| aws-reports | `my-plugins:kor-deslop`(점검만) | 원고를 쓴 뒤 빌드하기 전의 AI 슬롭 점검(7단계) |
| html-report | `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`, `my-plugins:kor-deslop`(점검만), `my-plugins:eng-deslop` | 그림, 묶기 전 한국어와 영어 글의 AI 슬롭 점검(5단계) |
| techblogs | `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`, `my-plugins:aws-infographic`, `my-plugins:kor-deslop`(점검만) | 그림(4단계. 요청에 "상세 아키텍처"라는 말이 있으면 aws-infographic으로 상세 아키텍처 그림), 한국어 초안을 쓴 뒤의 AI 티 점검(3단계) |
| techblogs | Agent 도구, 새 `general-purpose` 에이전트 하나(`fork`를 쓰지 않고 모델을 지정하지 않음) | 빌드한 글을 배치하기 전의 최종 검수(6단계). Agent 도구가 없으면 세션이 같은 지시서로 검수하고 보고서에 `self`로 적음 |
| aws-diagram | `my-plugins:aws-infographic` | "상세 아키텍처"라는 말이 든 요청을 넘김 |
| aws-infographic | `my-plugins:aws-ppt-skills` | 인포그래픽 QA가 끝난 뒤의 편집 가능한 덱(9단계) |
| hands-on-workshop | `my-plugins:kor-deslop`(점검만), `my-plugins:eng-deslop`, `my-plugins:ui-deslop`, `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design` | 초안을 쓴 뒤 교재 문장의 AI 슬롭 점검(4단계): 한국어, 영어, 화면을 바꿨을 때의 화면. 과정의 개요 그림(SVG) |
| aws-blog-skills, aws-ppt-skills, consulting-ppt-white-ppt, aws-reports, html-report, techblogs, aws-infographic, hands-on-workshop | `my-plugins:setup` | 도구나 폰트가 없을 때, Node 버전이 워크숍 리더의 범위 밖일 때 |

블로그 고유의 차트와 비교 그림은 aws-blog-skills가 `diagram_lib.py`로 직접 그리며, 아이콘과 폰트는 `../aws-diagram-design/assets`에서 읽습니다([architecture.md](../architecture.md) 참고).

**토큰 비용**(`claude --plugin-dir . plugin details my-plugins`, 2026-12-08, 추정치):

| 구성 요소 | 항상 로드 | 호출할 때 |
|---|---|---|
| aws-blog-skills | ~640 | ~7.5k |
| aws-diagram | ~920 | ~5.5k |
| aws-diagram-design (2026-12-26) | ~840 | ~15.2k |
| kor-deslop | ~210 | ~1.5k |
| aws-ppt-skills | ~460 | ~40.9k |
| consulting-ppt-white-ppt | ~590 | ~7.8k |
| pptx-template-fill | ~580 | ~3.9k |
| aws-reports | ~550 | ~4.7k |
| html-report | ~370 | ~3.6k |
| techblogs (2026-12-31) | ~560 | ~19.9k |
| aws-infographic | ~540 | ~8k |
| hands-on-workshop | ~450 | ~3.7k |
| ui-deslop (2026-12-26) | ~490 | ~18.1k |
| eng-deslop (2026-12-26) | ~380 | ~11.8k |
| setup | ~410 | ~1.8k |
| export-diagram, import-drawio, import-excalidraw, import-mermaid, import-plantuml (2026-12-26) | ~80, ~70, ~80, ~70, ~90 | ~2.3k, ~1.7k, ~1.8k, ~2.6k, ~1.7k |
| **항상 로드 합계** | **~8.4k** | |

참조 파일은 호출 비용에 더해집니다. 이어서 실행하면 실행된 skill마다 비용이 붙습니다. 구조 다이어그램이 있는 블로그 원고는 한 세션에서 aws-blog-skills, aws-diagram-design, kor-deslop 본문을 모두 로드합니다.

### 3. 주요 결정
- 점진적 공개: description만 항상 로드하고 본문과 참조 파일은 호출할 때 로드합니다. 참조 파일은 단계마다 읽으므로 문장 교정 때 다이어그램 프로필까지 불러오지 않습니다.
- aws-reports는 보고서 유형 둘을 담은 skill 하나입니다. description이 하나라 항상 로드 비용이 ~430토큰이고(skill 두 개면 ~980), SKILL.md가 유형을 고른 뒤 벤치마크나 PoC 참조 파일로 보냅니다([ADR-003](../decisions/ADR-003-one-report-skill-global-npm.md)).
- 복사하지 않고 위임: aws-blog-skills는 다이어그램 skill과 kor-deslop의 규칙을 복사하지 않고 Skill 도구로 부릅니다([ADR-002](../decisions/ADR-002-merge-four-plugins-into-one.md)). aws-ppt-skills는 다이어그램 skill의 아이콘 찾기와 형태 선택 단계를 읽고, 다이어그램은 도형으로 직접 그립니다([ADR-012](../decisions/ADR-012-deck-diagrams-drawn-from-shapes.md)).
- html-report는 원고를 변환하지 않고 고정 템플릿을 채웁니다. 모델은 내용만 고치고, `check_html.py`가 짝, 순서, 번호, 토큰을 확인합니다([ADR-004](../decisions/ADR-004-html-report-template-fill.md)).
- techblogs는 조각 파일로 페이지를 빌드합니다. 모델은 `meta.json`과 언어별 본문 조각을 쓰고 `build_post.py`가 템플릿의 `<style>`과 `<script>`를 그대로 옮기며 `check_post.py`가 두 언어를 비교합니다([ADR-005](../decisions/ADR-005-techblogs-personal-blog-workflow.md)).
- techblogs의 최종 검수는 에이전트의 별도 컨텍스트에서 실행됩니다. 지시서 약 3.8k 토큰에 두 언어의 페이지, 열어 본 근거, 링크한 문서가 더해집니다. 게시된 글 한 편(항목 68개, 근거 파일 266개)으로 2026-12-31에 한 번 측정했을 때 글 전체 검수에 약 188k 토큰과 11분, 두 번째 회차에 약 89k 토큰과 2.6분이 들었습니다. 글을 쓴 세션은 결과 표만 읽습니다. 보고서는 세션이 읽는 대신 스크립트가 검사합니다([ADR-015](../decisions/ADR-015-techblogs-final-review-by-a-new-agent.md)).
- aws-infographic은 결과물 세 가지가 같은 내용을 씁니다. 장 모듈의 `T` dict가 문구를 갖고 `buildkit.py`가 그림을 검사하며, `pptkit.py`가 같은 그리기 호출을 같은 배치의 PowerPoint 개체로 씁니다([ADR-013](../decisions/ADR-013-infographic-same-layout-powerpoint.md)). 덱은 그림을 붙이지 않고 같은 문구를 PowerPoint 기본 개체로 다시 만듭니다([ADR-006](../decisions/ADR-006-infographic-editable-deck.md)).
- hands-on-workshop은 과정을 대상 프로젝트의 폴더에 Markdown과 `course.json`으로 씁니다. 모델은 리더의 HTML을 쓰지 않습니다. `build.mjs`가 페이지를 만들고 문서 누락, 끊어진 링크, 맞지 않는 시간 예산에서 실패합니다. 리더의 식별자는 skill의 이전 이름을 유지합니다([ADR-011](../decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md)).
- description이 이웃 skill로 안내: aws-diagram과 aws-diagram-design은 다른 종류의 그림에는 "이 플러그인의" 상대 skill을 쓰라고 적고, consulting-ppt-white-ppt는 세미나 덱에 aws-ppt-skills를 안내하며, aws-blog-skills는 블로그 원고에서 kor-deslop보다 자신이 우선한다고 적습니다.
- ui-deslop과 eng-deslop은 다른 저작자의 프롬프트를 고정한 커밋에서 복사한 것이고 수정하지 않으므로, 이 플러그인이 정하는 것은 `name`과 `description`뿐입니다. 세 deslop skill의 description은 서로를 안내합니다. 한국어 글은 kor-deslop, 영어 글은 eng-deslop, 화면은 ui-deslop으로 갑니다([ADR-008](../decisions/ADR-008-vendored-skills-synced-by-pull-request.md)).
- aws-diagram-design은 원본의 프롬프트에 변환 규칙으로 AWS 판의 글을 넣은 것입니다. SKILL.md의 §0, AWS 판 규칙, 체크리스트 묶음은 `scripts/upstream/aws-diagram-design/blocks/`의 블록이고, 나머지는 글꼴, 색, 이름을 치환한 원본의 글입니다. AWS 판의 규칙은 규칙 블록 한 곳에 결과물의 모습으로 적고, 값은 스타일 가이드에 둡니다([ADR-009](../decisions/ADR-009-derived-skill-rebuilt-by-recipe.md)).
- 기계적 규칙은 종료 코드가 있는 스크립트로 둡니다(`lint_prose.py`, `check_structure.py`, `check_urls.py`, `check_gate.py`, `diagram_lib.py`의 기하 assert, `self_check.py`, `check_deck.py`, `qa_check.py`). SKILL.md에는 판단과 작업 순서만 남깁니다.
- 경로: `${CLAUDE_SKILL_DIR}`는 SKILL.md에서만 치환됩니다(aws-blog-skills, setup). 다이어그램과 덱 skill은 "Base directory for this skill"에서 `SKILL_DIR`을 정합니다. Bash 호출 사이에 셸 상태가 남지 않으므로 모델은 절대 경로를 씁니다([ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md)).
- kor-deslop은 빼기만 합니다. 사용자 요청, 의미 보존, 패턴 순으로 우선하며, 문장 전체 삭제는 후보로만 알립니다.
- aws-ppt-skills는 빈 마스터 위에 빌드한 뒤 `apply_template.py`로 슬라이드를 포함된 템플릿으로 옮기므로, 배경, 로고, 바닥글의 출처는 템플릿 하나뿐입니다. 템플릿은 한 파일(`AWS-PPT-Template-2027.pptx`)이며, 어두운 슬라이드 마스터가 블랙 테마, 밝은 슬라이드 마스터가 화이트 테마입니다. 쪽 번호는 템플릿에 없습니다.
- aws-blog-skills는 확정한 규칙에 `(YYYY-MM-DD 확정)`을 붙여, 이후 세션이 본문만 보고도 규칙이 언제 생겼는지 알 수 있게 합니다.

### 4. 코드 포인터
- `skills/aws-blog-skills/SKILL.md`
- `skills/aws-blog-skills/references/diagrams.md`
- `skills/aws-blog-skills/references/humanize-checklist.md`
- `skills/aws-diagram/SKILL.md`
- `skills/aws-diagram-design/SKILL.md`
- `skills/kor-deslop/SKILL.md`
- `skills/kor-deslop/references/patterns.md`
- `skills/ui-deslop/SKILL.md`
- `skills/eng-deslop/SKILL.md`
- `scripts/upstream-skills.json`
- `skills/aws-ppt-skills/SKILL.md`
- `skills/aws-ppt-skills/references/diagrams.md`
- `skills/aws-ppt-skills/references/html-deck.md`
- `skills/consulting-ppt-white-ppt/SKILL.md`
- `skills/pptx-template-fill/SKILL.md`
- `skills/aws-reports/SKILL.md`
- `skills/aws-reports/references/poc-verdict-rules.md`
- `skills/html-report/SKILL.md`
- `skills/html-report/references/design-spec.md`
- `skills/techblogs/SKILL.md`
- `skills/techblogs/references/design-spec.md`
- `skills/techblogs/references/final-review.md`
- `skills/aws-infographic/SKILL.md`
- `skills/hands-on-workshop/SKILL.md`
- `skills/hands-on-workshop/references/reader.md`
- `skills/aws-infographic/references/ppt-deck.md`
- `skills/setup/SKILL.md`
- `commands/export-diagram.md`
- `skills/CLAUDE.md`

### 5. 상호 참조
- 관련 모듈: `skills/`(`skills/CLAUDE.md`)
- 관련 ADR: [ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md), [ADR-002](../decisions/ADR-002-merge-four-plugins-into-one.md), [ADR-003](../decisions/ADR-003-one-report-skill-global-npm.md), [ADR-004](../decisions/ADR-004-html-report-template-fill.md), [ADR-005](../decisions/ADR-005-techblogs-personal-blog-workflow.md), [ADR-006](../decisions/ADR-006-infographic-editable-deck.md), [ADR-011](../decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md), [ADR-012](../decisions/ADR-012-deck-diagrams-drawn-from-shapes.md), [ADR-013](../decisions/ADR-013-infographic-same-layout-powerpoint.md)
- 관련 런북: [release-plugin.md](../runbooks/release-plugin.md), [setup-dependencies.md](../runbooks/setup-dependencies.md)
