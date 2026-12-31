# my-plugins

[![Version](https://img.shields.io/badge/Version-1.27.0-green.svg)](CHANGELOG.md)
<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

One Claude Code plugin that bundles aws-blog-skills, aws-diagrams, kor-writing, aws-deck and aws-reports | aws-blog-skills, aws-diagrams, kor-writing, aws-deck, aws-reports를 하나로 묶은 Claude Code 플러그인

---

<a id="english"></a>

# English

## Overview

`my-plugins` merges five plugins into one install: the AWS Korea Tech Blog drafting workflow, AWS architecture
and structure diagrams, Korean AI-tell removal, AWS PowerPoint decks, and customer reports as MS Word + HTML
(benchmarks and PoC results), and adds a common design for single-file bilingual HTML reports, a workflow for posts
on the author's personal tech blog, fact-checked technical infographics that also come as a PowerPoint of the same layout and an editable PowerPoint
deck, and hands-on workshop handbooks written from a real repository and built into an offline reader. The skills call each other inside
the same plugin, so a blog post can draw its diagrams and run the 윤문 check without a second plugin, and a
deck can embed the same diagrams. A `setup` skill checks and installs every external tool and font the skills
need, including the cases that broke on Amazon Linux 2023. Two more skills are copies of other authors' work, kept in
step with their repositories: `ui-deslop` (heydamir/unslop) removes AI slop from a screen and `eng-deslop`
(blader/humanizer) removes it from English text.

## Included Skills and Commands

| Skill / command | Source plugin | What it does |
|---|---|---|
| `/my-plugins:aws-blog-skills` | aws-blog-skills 1.2.2 | Korean AWS Korea Tech Blog draft from source to zip: scope, fact and URL check, diagrams, 윤문, a pre-check before review (six criteria, `gate-report.md`; the scores are shown at the end without being asked), HTML for the WordPress code editor (`wordpress.md`), packaging, and the notice text after publishing |
| `/my-plugins:aws-diagram` | aws-diagrams 1.0.0 | AWS architecture diagrams with the official AWS and Bedrock AgentCore icon sets, and pictograms and concept icons for what is not an AWS service |
| `/my-plugins:aws-diagram-design` | [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) (MIT), AWS edition | AWS-branded structure diagrams and charts in the source's visual types (flowchart, sequence, timeline, ER, heatmap, Sankey, kanban and more), with draw.io, Mermaid, Excalidraw and PlantUML import |
| `/my-plugins:export-diagram`, `/my-plugins:import-drawio`, `/my-plugins:import-excalidraw`, `/my-plugins:import-mermaid`, `/my-plugins:import-plantuml` | cathrynlavery/diagram-design (MIT), AWS edition | Export an aws-diagram-design HTML file to SVG/PNG/PDF; redraw draw.io, Excalidraw, Mermaid or PlantUML sources |
| `/my-plugins:kor-deslop` | kor-writing 1.0.0 | Removes AI tells from Korean text in one pass (98 patterns and a 197-word checklist), content unchanged |
| `/my-plugins:aws-ppt-skills` | aws-deck 1.0.0 | AWS Korea decks on the 2027 AWS template (black or white theme, the two slide masters of one file) with pptxgenjs and Korean speaker notes, as PowerPoint, as one HTML file presented in a browser (presenter view with the notes), or both; the skill asks which. Diagrams are drawn from editable shapes and AWS icons, never pasted as a picture. Lists are PowerPoint numbered lists with one line per item, and every Agenda row and card carries an icon |
| `/my-plugins:consulting-ppt-white-ppt` | aws-deck 1.0.0 | Dense consulting-report decks with a customer brand accent |
| `/my-plugins:pptx-template-fill` | aws-deck 1.0.0 | Fills an existing .pptx template in place, keeping its layout |
| `/my-plugins:aws-reports` | aws-reports 1.0.0 | Customer reports as MS Word + standalone HTML from one Markdown draft: benchmarks, and PoC results with success criteria, verdicts and next steps |
| `/my-plugins:html-report` | new | One shareable HTML page in a common report design: Korean and English in one file, light and dark, a 1440px column, and a source table and method for research reports |
| `/my-plugins:techblogs` | new | Posts for the author's personal tech blog (whchoi98.github.io, Jekyll): fact check, Korean and English text, a bilingual report page built from a fixed template in two layers (findings in the main text, detail in folding boxes), checks, a final review by a separate agent (rules, numbers against the test material, sources, errors) that has to pass before the post is placed, a review screen served on the local machine, placing into the blog repository and the Jekyll build |
| `/my-plugins:aws-infographic` | new (replaces the claude.ai-synced aws-infographic skill) | Fact-checked technical infographics in the AWS palette: 16:9 dark and light SVG and PNG (4:5 on request), a PowerPoint of the same layout whose boxes, lines, text and icons are separate objects, and the same content as an editable PowerPoint deck made of text boxes, shapes, tables, charts and icon pictures. A request with the wording "상세 아키텍처" gets a detailed architecture figure (zones and subnets, a numbered path, network elements with their charges) |
| `/my-plugins:hands-on-workshop` | the author's my-workshop plugin ([whchoi98/my-workshop](https://github.com/whchoi98/my-workshop)), renamed | Hands-on workshop handbooks written from a real repository: Korean Markdown chapters, prompt cards and facilitator notes with AI slop removed from the text, built into a static reader (side contents, terminal and AI prompt cards, dark mode, reading record, offline PWA) and a reading ZIP |
| `/my-plugins:ui-deslop` | [heydamir/unslop](https://github.com/heydamir/unslop) (CC BY 4.0), vendored | Removes AI slop from UI: lists the tells of an AI-made screen (purple gradients, glows, emoji labels, uneven spacing), sets a direction from the product and fixes spacing, color, icons, copy, type, layout, details, visuals and motion |
| `/my-plugins:eng-deslop` | [blader/humanizer](https://github.com/blader/humanizer) (MIT), vendored | Removes AI slop from English text by the source's numbered patterns (not-X-but-Y, one-line closers, forced triads, dashes, inflated claims, stock AI words), content unchanged |
| `/my-plugins:setup` | new | Checks and installs the external tools and fonts above |

`ui-deslop` and `eng-deslop` are copied from the repositories above at a pinned commit; only the name and the
description are ours. A GitHub Actions workflow compares them with their sources every week and opens a pull request
when a source changed ([runbook](docs/runbooks/sync-upstream-skills.md)). If you also install the sources as plugins
(`unslop@heydamir`, `humanizer@humanizer`), two skills answer the same request; keep one. The same holds for the
pre-check of `aws-blog-skills` and the plugin it follows (`blog-precheck@comeddy`).

`aws-diagram-design` is the AWS edition of cathrynlavery/diagram-design: the AWS skin, the AWS Architecture Icons and
the edition's rules are ours, the rest is rebuilt from that repository by a recipe. A second workflow checks the
source every second week and opens a pull request with the rebuilt skill, or an issue when the recipe no longer
applies.

## What Changed from the Four Plugins

- **One namespace**: every cross-skill call uses `my-plugins:<skill>`. The originals mixed `aws-diagrams:`,
  `kor-writing:`, bare `/aws-diagram`, and a wrong `/aws-diagram-design:export-diagram`.
- **Diagram assets are found in place**: `diagram_lib.py` (aws-blog-skills) reads the icons and Amazon Ember
  fonts from the sibling `aws-diagram-design` skill. When the skill copies `diagram_lib.py` into a work folder,
  it also writes `.aws-diagram-assets` next to the copy, so the copy finds the same folder. The old lookup only
  searched `/root` for synced plugins and sorted cache versions as strings.
- **One installer for dependencies**: `/my-plugins:setup` covers what each plugin left to the user: Playwright
  Chromium and its system libraries, Noto Sans CJK KR, Amazon Ember, NanumSquareOTF and D2Coding (the deck
  fonts were installed only when a deck build ran), pptxgenjs, python-pptx, lxml, Pillow, cairosvg, fonttools, Poppler,
  rsvg-convert and LibreOffice. LibreOffice is not in the Amazon Linux 2023 repositories, so `setup` unpacks the
  official RPM bundle into `~/.local/opt/libreoffice` after a SHA-256 check.
- **pptxgenjs is found**: deck build steps set `NODE_PATH="$(npm root -g)"` before `node`, because a global
  npm install is not on `require()`'s search path.
- **One marketplace name**: aws-deck was published as `aws-deck@whchoi`; everything is now `my-plugins@my-plugins`.

## Prerequisites

- [Claude Code](https://code.claude.com) with plugin support
- Python 3, Node.js and npm, `zip`, `curl`
- Everything else is installed by `/my-plugins:setup` (see [Usage](#usage))
- Optional, for `ui-deslop` only: Node Playwright in the project you work on (`npm install -D playwright`, then
  `npx playwright install chromium`) to save a live page, and ffmpeg for the story video. `setup` reports ffmpeg
  and installs neither
- For `hands-on-workshop`: Node.js 24.18.1 or newer in the 24 line to build the reader. `setup` reports the
  version and does not install Node; the reader's npm packages are installed in each workshop folder by `npm ci`

## Installation

```bash
claude plugin marketplace add whchoi98/my-plugins
claude plugin install my-plugins@my-plugins
```

From a local clone instead of GitHub:

```bash
claude plugin marketplace add /path/to/my-plugins
claude plugin install my-plugins@my-plugins
```

### Moving from the standalone plugins

The standalone plugins load the same skills under their old names, so remove them after installing:

```bash
claude plugin uninstall aws-blog-skills@aws-blog-skills
claude plugin uninstall aws-diagrams@aws-diagrams
claude plugin uninstall kor-writing@kor-writing
claude plugin uninstall aws-deck@whchoi
claude plugin uninstall aws-reports@aws-reports
claude plugin marketplace remove aws-blog-skills
claude plugin marketplace remove aws-diagrams
claude plugin marketplace remove kor-writing
claude plugin marketplace remove whchoi
claude plugin marketplace remove aws-reports
```

If the same plugins are also attached to your claude.ai account, Claude Code loads those synced copies
(`aws-diagrams@synced`, `kor-writing@synced`, `aws-deck@synced`) once the local plugins with the same names are
gone. Remove them from the claude.ai account, or turn their skills off with `skillOverrides` in
`~/.claude/settings.json`. The same goes for a claude.ai skill named `aws-infographic`
(`anthropic-skills:aws-infographic`): it answers the same requests as `/my-plugins:aws-infographic` and has no deck
step.

### Update

```bash
claude plugin marketplace update my-plugins
claude plugin update my-plugins@my-plugins
```

Run `/reload-plugins` in open sessions afterwards.

## Usage

Check the machine once, then install what is missing:

```text
/my-plugins:setup
```

The skill runs `skills/setup/scripts/setup.sh`: without arguments it only checks; `install` installs everything
that needs no sudo; `install --sudo` also installs system packages with `sudo -n` and prints the command when
sudo needs a password. Claude asks before running the sudo step.

aws-reports builds its Word and HTML files with the npm packages docx, marked, docx-preview and jszip and the
NanumSquareOTF font; `setup` installs them (`npm install -g` at fixed versions, the font from npm `@kfonts`).

techblogs places its result into a local clone of the blog repository and builds the site there with that
repository's own Bundler and Jekyll (`bundle exec jekyll build`). `setup` does not install Ruby, Bundler or Jekyll.

aws-infographic draws with Pillow and Playwright Chromium and measures text with the NanumSquareOTF fonts; the PowerPoint
of the same layout is written with python-pptx, and the deck step uses the deck tools of aws-ppt-skills (pptxgenjs, python-pptx, LibreOffice). `setup` installs all of them.

hands-on-workshop creates the handbook in a new folder of the project it is written for and builds it there
(`npm ci`, `npm run check`, `npm run package`). It needs Node.js 24.18.1 or newer in the 24 line and deploys nothing.

Then ask in plain Korean, or call a skill directly:

```text
이 PDF를 AWS 블로그 스타일로 블로그 초안 작성해줘
이 원고 리뷰 요청 전에 블로그 사전 점검해줘
이 구성을 AWS 아키텍처 다이어그램으로 그려줘
이 글 AI 티 빼줘
이 영문 README에서 AI 슬롭 제거해줘
이 대시보드 화면의 UI 슬롭 제거해줘
화이트 테마로 50명 미만 기술 세미나 덱 만들어줘
이 발표 자료를 PPT와 브라우저에서 발표하는 HTML 둘 다로 만들어줘
이 CSV로 Graviton vs Intel 벤치마크 보고서 Word랑 HTML로 만들어줘
PoC 결과를 성공 기준별 판정으로 정리해서 보고서로 만들어줘
이 조사 내용을 한영 전환되는 HTML 보고서로 만들어줘
이 측정 결과를 내 블로그에 올릴 글로 정리해줘
LLM 추론 과정을 인포그래픽으로 만들고 편집 가능한 PPT로도 만들어줘
/my-plugins:pptx-template-fill
```

## Configuration

| Variable | Description | Default |
|---|---|---|
| `AWS_DIAGRAM_ASSETS` | aws-diagram-design `assets` folder for `diagram_lib.py`, when auto-detection fails | `.aws-diagram-assets` next to the file, then the sibling skill, then the plugin cache |
| `BLOG_IMAGES` | Output folder for the blog diagram generator and `render_diagrams.py` | None (required) |
| `NODE_PATH` | Set to `$(npm root -g)` so deck build scripts find the global pptxgenjs (aws-reports also asks `npm root -g` itself) | Unset |
| `CLAUDE_NOTIFY_WEBHOOK` | Dev harness only: webhook for Claude Code notifications | Unset |

## Project Structure

```text
.claude-plugin/          # plugin.json and marketplace.json (source ./)
skills/
├── aws-blog-skills/     # blog workflow, references, scripts, template
├── aws-diagram/         # AWS architecture diagrams, icon finder and embedder
├── aws-diagram-design/  # structure diagrams; assets/ holds AWS icons and Amazon Ember fonts
├── kor-deslop/          # Korean AI-tell removal, references/patterns.md
├── aws-ppt-skills/      # AWS template decks, bundled templates and fonts, HTML deck converter
├── consulting-ppt-white-ppt/  # consulting-report decks
├── pptx-template-fill/  # fill an existing template
├── aws-reports/         # benchmark and PoC reports: Word + HTML engine, references, examples
├── html-report/         # common-design HTML reports: template, design spec, checker
├── techblogs/           # personal tech blog posts: storylines, writing rules, template, design spec, new post, import, build, check, final review by an agent, review screen, place
├── aws-infographic/     # fact-checked infographics: SVG builder, build and QA, same-layout PowerPoint, page template, editable deck rules and checks
├── hands-on-workshop/   # workshop handbooks: authoring guide, reader format, checks, generator, standalone reader template
├── ui-deslop/           # AI-slop removal for UI, vendored from heydamir/unslop (CC BY 4.0)
├── eng-deslop/          # AI-slop removal for English text, vendored from blader/humanizer (MIT)
└── setup/               # dependency check and install (scripts/setup.sh)
commands/                # export-diagram, import-drawio, import-excalidraw, import-mermaid, import-plantuml
third_party/             # upstream licenses and notices
scripts/                 # dev setup, git hooks, sync_upstream_skills.py for the vendored and derived skills, scripts/upstream/ (the recipe of aws-diagram-design); scripts/diagrams/ holds the diagram repo gates
.github/workflows/       # weekly check of the vendored skills, and of aws-diagram-design every second week
docs/                    # architecture, onboarding, ADRs, runbooks; docs/diagrams/ holds diagram guides and samples
tests/                   # run-all.sh, hooks/, structure/, fixtures/
```

## Testing

```bash
bash tests/run-all.sh             # hooks, secret patterns, plugin structure, shipped scripts
claude plugin validate .          # Claude Code manifest and skill validation (ICON_MISSING is expected)
```

## License

MIT ([LICENSE](LICENSE)) for the plugin's own work: aws-blog-skills, kor-deslop, the aws-deck skills, aws-reports and setup.
Details per part are in [NOTICE.md](NOTICE.md). aws-diagram-design is MIT from its upstream
([third_party/LICENSE-aws-diagram-design](third_party/LICENSE-aws-diagram-design)); AWS icons (the Architecture Icons, pictograms and concept icons), Amazon Ember and
the AWS PowerPoint templates and deck fonts follow their own terms and are not covered by the MIT license.
`ui-deslop` is CC BY 4.0 by Damir Sokolovsky ([third_party/LICENSE-ui-deslop](third_party/LICENSE-ui-deslop)) and
`eng-deslop` is MIT by Siqi Chen ([third_party/LICENSE-eng-deslop](third_party/LICENSE-eng-deslop)); both are copies of
their repositories, not the plugin's own work. The pre-check of `aws-blog-skills` follows the blog-precheck skill by
Youngjin Kim (MIT, [third_party/LICENSE-blog-precheck](third_party/LICENSE-blog-precheck)).

## Contact

WooHyung Choi, [github.com/whchoi98](https://github.com/whchoi98)

---

<a id="korean"></a>

# 한국어

## 개요

`my-plugins`는 플러그인 다섯 개를 하나로 합친 Claude Code 플러그인입니다. AWS Korea Tech Blog 원고 작성, AWS
아키텍처와 구조 다이어그램, 한국어 AI 티 제거 윤문, AWS PowerPoint 덱 제작, 벤치마크·PoC 결과 보고서(MS Word +
HTML)를 한 번에 설치하고, 공통 디자인의 한영 단일 HTML 보고서 skill, 개인 기술 블로그 글을 만드는 skill, 사실 검증한
기술 인포그래픽을 편집 가능한 PowerPoint 덱과 함께 만드는 skill, 실제 저장소를 읽고 핸즈온 워크숍 교재와 오프라인
리더를 만드는 skill을 더했습니다. skill끼리 같은
플러그인 안에서 서로를 부르므로 블로그 원고가 다른 플러그인 없이 다이어그램을 그리고 윤문 점검을 하며, 덱도 같은
다이어그램을 넣습니다. `setup` skill은 skill들이 쓰는 외부 프로그램과 폰트를 점검하고 설치하며, Amazon Linux
2023에서 막혔던 경우도 처리합니다. 다른 저작자의 저장소에서 가져와 원본과 맞춰 두는 skill도 두 개 있습니다.
`ui-deslop`(heydamir/unslop)은 화면의 AI 슬롭을, `eng-deslop`(blader/humanizer)은 영어 글의 AI 슬롭을 제거합니다.

## 포함된 skill과 command

| skill / command | 원래 플러그인 | 하는 일 |
|---|---|---|
| `/my-plugins:aws-blog-skills` | aws-blog-skills 1.2.2 | 소재부터 zip까지 AWS Korea Tech Blog 한국어 원고: 범위, 사실과 URL 검증, 다이어그램, 윤문, 리뷰 전 사전 점검(여섯 기준, `gate-report.md`. 점수는 묻지 않아도 마지막에 제시), WordPress 코드 편집기용 HTML(`wordpress.md`), 패키징, 게시 후 공지 문구 |
| `/my-plugins:aws-diagram` | aws-diagrams 1.0.0 | 공식 AWS 아이콘과 Bedrock AgentCore 아이콘, 서비스가 아닌 것을 그리는 픽토그램과 주제별 아이콘으로 그리는 AWS 아키텍처 구성도 |
| `/my-plugins:aws-diagram-design` | [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design)(MIT)의 AWS 판 | 원본의 시각 유형(흐름도, 시퀀스, 타임라인, ER, 히트맵, Sankey, 칸반 등)을 AWS 브랜드 스킨으로 그리는 구조 다이어그램과 차트. draw.io, Mermaid, Excalidraw, PlantUML 가져오기 지원 |
| `/my-plugins:export-diagram`, `/my-plugins:import-drawio`, `/my-plugins:import-excalidraw`, `/my-plugins:import-mermaid`, `/my-plugins:import-plantuml` | cathrynlavery/diagram-design(MIT)의 AWS 판 | aws-diagram-design HTML을 SVG/PNG/PDF로 내보내기, draw.io, Excalidraw, Mermaid, PlantUML 다시 그리기 |
| `/my-plugins:kor-deslop` | kor-writing 1.0.0 | 한국어 글의 AI 티를 한 번에 제거(패턴 98개, 낱말 점검 목록 197개). 내용은 그대로 둡니다 |
| `/my-plugins:aws-ppt-skills` | aws-deck 1.0.0 | 2027 AWS 템플릿의 블랙, 화이트 테마 덱(한 파일의 두 슬라이드 마스터. pptxgenjs, 한국어 발표 대본). PowerPoint, 브라우저에서 발표하는 HTML 한 파일(노트가 나오는 발표자 보기 포함), 또는 둘 다로 만들며 어느 것을 만들지 skill이 물어봄. 다이어그램은 그림으로 넣지 않고 편집 가능한 도형과 AWS 아이콘으로 그림. 목록은 PowerPoint 번호 목록으로 항목마다 한 줄에 쓰고, Agenda의 줄과 카드마다 아이콘을 둠 |
| `/my-plugins:consulting-ppt-white-ppt` | aws-deck 1.0.0 | 고객 브랜드 색을 쓰는 고밀도 컨설팅 리포트 덱 |
| `/my-plugins:pptx-template-fill` | aws-deck 1.0.0 | 기존 .pptx 템플릿의 레이아웃을 유지하며 내용 채우기 |
| `/my-plugins:aws-reports` | aws-reports 1.0.0 | Markdown 원고 하나로 만드는 고객 공유용 Word + 단일 HTML 보고서: 벤치마크, 성공 기준별 판정과 다음 단계를 담은 PoC 결과 |
| `/my-plugins:html-report` | 신규 | 공통 디자인의 공유용 단일 HTML 보고서: 한국어와 영어를 한 파일에, 라이트와 다크, 1440px 한 컬럼, 조사 보고서의 출처 표와 조사 방법 |
| `/my-plugins:techblogs` | 신규 | 글쓴이 개인 기술 블로그(whchoi98.github.io, Jekyll)에 올릴 글: 사실 검증, 한국어와 영어 본문, 고정 템플릿으로 빌드하는 2층 구조의 한영 리포트 페이지(본문에는 발견과 판단, 세부는 접는 상자), 규격 검사, 별도 에이전트의 최종 검수(규칙, 수치와 테스트 자료, 참조 자료, 오류. 통과해야 배치), 로컬 서버에서 여는 리뷰 화면, 블로그 저장소 배치와 Jekyll 빌드 |
| `/my-plugins:aws-infographic` | 신규 (claude.ai 동기화 skill aws-infographic을 대체) | 사실 검증한 AWS 팔레트 기술 인포그래픽: 16:9 다크와 라이트 SVG, PNG(요청하면 4:5 세로), 상자, 선, 글, 아이콘이 따로 편집되는 같은 배치의 PowerPoint, 같은 내용을 텍스트 상자, 도형, 표, 차트, 아이콘 그림으로 만든 편집 가능한 PowerPoint 덱. 요청에 "상세 아키텍처"라는 말이 있으면 상세 아키텍처 그림(영역과 서브넷, 번호 붙은 경로, 네트워크 요소와 요금)을 만듦 |
| `/my-plugins:hands-on-workshop` | 글쓴이의 my-workshop 플러그인([whchoi98/my-workshop](https://github.com/whchoi98/my-workshop))에서 이름을 바꿔 가져옴 | 실제 저장소를 읽고 만드는 핸즈온 워크숍 교재: 한국어 Markdown 장, 프롬프트 카드, 진행자 안내를 쓰고 문장의 AI 슬롭을 뺀 뒤 정적 리더(왼쪽 목차, 터미널과 AI 프롬프트 카드, 다크 모드, 읽기 기록, 오프라인 PWA)와 읽기용 ZIP으로 빌드 |
| `/my-plugins:ui-deslop` | [heydamir/unslop](https://github.com/heydamir/unslop)(CC BY 4.0)에서 가져옴 | UI의 AI 슬롭 제거: AI가 만든 화면의 흔적(보라색 그라데이션, 글로우, 이모지 레이블, 고르지 않은 간격)을 찾아 보여 주고, 제품에서 방향을 정한 뒤 간격, 색, 아이콘, 문구, 글꼴, 레이아웃, 세부, 그림, 모션을 수정합니다 |
| `/my-plugins:eng-deslop` | [blader/humanizer](https://github.com/blader/humanizer)(MIT)에서 가져옴 | 영어 글의 AI 슬롭 제거: 원본의 패턴 목록(not-X-but-Y, 한 줄 맺음 문장, 셋으로 맞춘 나열, 대시, 부풀린 표현, AI 상투어)에 따라 수정합니다. 내용은 그대로 둡니다 |
| `/my-plugins:setup` | 신규 | 위 skill들의 외부 프로그램과 폰트 점검·설치 |

`ui-deslop`과 `eng-deslop`은 위 저장소를 고정한 커밋에서 복사한 것이고, 이름과 description만 이 플러그인의 것입니다.
GitHub Actions 워크플로가 매주 원본과 비교해 원본이 바뀌었으면 pull request를 엽니다([런북](docs/runbooks/sync-upstream-skills.md)).
원본 플러그인(`unslop@heydamir`, `humanizer@humanizer`)을 함께 설치하면 같은 요청에 skill 두 개가 반응하므로 하나만 둡니다.
`aws-blog-skills`의 사전 점검과 그 바탕이 된 플러그인(`blog-precheck@comeddy`)도 같습니다.

`aws-diagram-design`은 cathrynlavery/diagram-design의 AWS 판입니다. AWS 스킨, AWS Architecture Icons, AWS 판의 규칙은
이 플러그인의 것이고 나머지는 정해 둔 변환 규칙(recipe)으로 원본 저장소에서 다시 만듭니다. 두 번째 워크플로가 2주에 한 번
원본을 확인해 다시 만든 skill로 pull request를 열고, 변환 규칙이 더 맞지 않으면 issue를 남깁니다.

## 네 플러그인에서 달라진 점

- **이름 공간 통일**: skill 사이의 호출은 모두 `my-plugins:<skill>`을 씁니다. 원래는 `aws-diagrams:`,
  `kor-writing:`, 이름 공간 없는 `/aws-diagram`, 잘못된 `/aws-diagram-design:export-diagram`이 섞여 있었습니다.
- **다이어그램 assets를 제자리에서 찾음**: aws-blog-skills의 `diagram_lib.py`는 옆에 있는 `aws-diagram-design`
  skill에서 아이콘과 Amazon Ember 폰트를 읽습니다. skill이 `diagram_lib.py`를 작업 폴더로 복사할 때는 사본 옆에
  `.aws-diagram-assets`를 함께 써서 사본도 같은 폴더를 찾습니다. 예전에는 동기화 플러그인을 `/root`에서만 찾았고,
  캐시 버전을 문자열로 정렬했습니다.
- **의존 프로그램 설치를 한곳에서**: `/my-plugins:setup`이 각 플러그인이 사용자에게 맡겼던 것을 처리합니다.
  Playwright Chromium과 시스템 라이브러리, Noto Sans CJK KR, Amazon Ember, NanumSquareOTF와 D2Coding(덱 폰트는
  덱을 빌드할 때만 설치되었습니다), pptxgenjs, python-pptx, lxml, Pillow, cairosvg, fonttools, Poppler, rsvg-convert,
  LibreOffice입니다. Amazon Linux 2023 저장소에는 LibreOffice가 없으므로 공식 RPM 묶음을 SHA-256으로 확인한 뒤
  `~/.local/opt/libreoffice`에 풉니다.
- **pptxgenjs를 찾음**: 전역 npm 모듈은 `require()`가 찾지 않으므로 덱 빌드 단계에서 `node` 전에
  `NODE_PATH="$(npm root -g)"`를 설정합니다.
- **마켓플레이스 이름 통일**: aws-deck은 `aws-deck@whchoi`로 배포되었습니다. 이제 모두 `my-plugins@my-plugins`입니다.

## 사전 요구 사항

- 플러그인을 지원하는 [Claude Code](https://code.claude.com)
- Python 3, Node.js와 npm, `zip`, `curl`
- 나머지는 `/my-plugins:setup`이 설치합니다([사용법](#사용법) 참고)
- 선택 사항(`ui-deslop`만 해당): 라이브 페이지를 저장하려면 작업하는 프로젝트에 Node Playwright(`npm install -D playwright`,
  `npx playwright install chromium`)가, 스토리 영상을 만들려면 ffmpeg가 필요합니다. `setup`은 ffmpeg가 있는지만 알리고
  둘 다 설치하지 않습니다
- `hands-on-workshop`: 리더를 빌드하려면 Node.js 24.18.1 이상(24 계열)이 필요합니다. `setup`은 버전만 알리고 Node를
  설치하지 않습니다. 리더의 npm 패키지는 교재 폴더마다 `npm ci`로 설치합니다

## 설치 방법

```bash
claude plugin marketplace add whchoi98/my-plugins
claude plugin install my-plugins@my-plugins
```

GitHub 대신 로컬 클론에서 설치할 때:

```bash
claude plugin marketplace add /path/to/my-plugins
claude plugin install my-plugins@my-plugins
```

### 단독 플러그인에서 옮겨 올 때

단독 플러그인은 같은 skill을 예전 이름으로 불러오므로 설치 후 제거합니다.

```bash
claude plugin uninstall aws-blog-skills@aws-blog-skills
claude plugin uninstall aws-diagrams@aws-diagrams
claude plugin uninstall kor-writing@kor-writing
claude plugin uninstall aws-deck@whchoi
claude plugin uninstall aws-reports@aws-reports
claude plugin marketplace remove aws-blog-skills
claude plugin marketplace remove aws-diagrams
claude plugin marketplace remove kor-writing
claude plugin marketplace remove whchoi
claude plugin marketplace remove aws-reports
```

같은 플러그인이 claude.ai 계정에도 연결되어 있으면, 이름이 같은 로컬 플러그인이 사라진 뒤 Claude Code가 동기화
사본(`aws-diagrams@synced`, `kor-writing@synced`, `aws-deck@synced`)을 불러옵니다. claude.ai 계정에서 제거하거나
`~/.claude/settings.json`의 `skillOverrides`로 해당 skill을 끕니다. claude.ai의 skill `aws-infographic`
(`anthropic-skills:aws-infographic`)도 같습니다. `/my-plugins:aws-infographic`과 같은 요청에 반응하고 덱 단계가
없습니다.

### 갱신

```bash
claude plugin marketplace update my-plugins
claude plugin update my-plugins@my-plugins
```

열려 있는 세션에서는 `/reload-plugins`를 실행합니다.

## 사용법

머신마다 한 번 점검하고 빠진 것을 설치합니다.

```text
/my-plugins:setup
```

이 skill은 `skills/setup/scripts/setup.sh`를 실행합니다. 인자 없이 실행하면 점검만 하고, `install`은 sudo가 필요
없는 것을 설치하며, `install --sudo`는 시스템 패키지까지 `sudo -n`으로 설치하고 sudo에 암호가 필요하면 명령만
출력합니다. sudo 단계는 Claude가 실행 전에 묻습니다.

aws-reports는 npm 패키지 docx, marked, docx-preview, jszip과 NanumSquareOTF 폰트로 Word와 HTML을 만듭니다.
`setup`이 이들을 설치합니다(`npm install -g` 고정 버전, 폰트는 npm `@kfonts`).

techblogs는 결과물을 블로그 저장소의 로컬 클론에 배치하고 그 저장소의 Bundler와 Jekyll로 사이트를
빌드합니다(`bundle exec jekyll build`). Ruby, Bundler, Jekyll은 `setup`이 설치하지 않습니다.

aws-infographic은 Pillow와 Playwright Chromium으로 그리고 NanumSquareOTF 폰트로 글자 폭을 잽니다. 같은 배치의 PowerPoint는
python-pptx로 쓰고, 덱 단계는 aws-ppt-skills의 덱 도구(pptxgenjs, python-pptx, LibreOffice)를 씁니다. 모두 `setup`이 설치합니다.

hands-on-workshop은 교재를 대상 프로젝트의 새 폴더에 만들고 그 폴더에서 빌드합니다(`npm ci`, `npm run check`,
`npm run package`). Node.js 24.18.1 이상(24 계열)이 필요하며 아무것도 배포하지 않습니다.

그다음 한국어로 요청하거나 skill을 직접 부릅니다.

```text
이 PDF를 AWS 블로그 스타일로 블로그 초안 작성해줘
이 원고 리뷰 요청 전에 블로그 사전 점검해줘
이 구성을 AWS 아키텍처 다이어그램으로 그려줘
이 글 AI 티 빼줘
이 영문 README에서 AI 슬롭 제거해줘
이 대시보드 화면의 UI 슬롭 제거해줘
화이트 테마로 50명 미만 기술 세미나 덱 만들어줘
이 발표 자료를 PPT와 브라우저에서 발표하는 HTML 둘 다로 만들어줘
이 CSV로 Graviton vs Intel 벤치마크 보고서 Word랑 HTML로 만들어줘
PoC 결과를 성공 기준별 판정으로 정리해서 보고서로 만들어줘
이 조사 내용을 한영 전환되는 HTML 보고서로 만들어줘
이 측정 결과를 내 블로그에 올릴 글로 정리해줘
LLM 추론 과정을 인포그래픽으로 만들고 편집 가능한 PPT로도 만들어줘
/my-plugins:pptx-template-fill
```

## 설정

| 변수 | 설명 | 기본값 |
|---|---|---|
| `AWS_DIAGRAM_ASSETS` | 자동 탐색이 실패할 때 `diagram_lib.py`가 쓸 aws-diagram-design `assets` 폴더 | 파일 옆 `.aws-diagram-assets`, 옆 skill, 플러그인 캐시 순으로 탐색 |
| `BLOG_IMAGES` | 블로그 다이어그램 생성기와 `render_diagrams.py`의 출력 폴더 | 없음(필수) |
| `NODE_PATH` | 덱 빌드 스크립트가 전역 pptxgenjs를 찾도록 `$(npm root -g)`로 설정(aws-reports는 `npm root -g`를 직접 찾습니다) | 없음 |
| `CLAUDE_NOTIFY_WEBHOOK` | 개발 하네스 전용: Claude Code 알림 웹훅 | 없음 |

## 프로젝트 구조

```text
.claude-plugin/          # plugin.json, marketplace.json(source ./)
skills/
├── aws-blog-skills/     # 블로그 워크플로우, references, scripts, 템플릿
├── aws-diagram/         # AWS 아키텍처 구성도, 아이콘 검색과 내장
├── aws-diagram-design/  # 구조 다이어그램. assets/에 AWS 아이콘과 Amazon Ember 폰트
├── kor-deslop/          # 한국어 AI 티 제거, references/patterns.md
├── aws-ppt-skills/      # AWS 템플릿 덱, 템플릿과 폰트 포함, HTML 덱 변환기
├── consulting-ppt-white-ppt/  # 컨설팅 리포트 덱
├── pptx-template-fill/  # 기존 템플릿 채우기
├── aws-reports/         # 벤치마크·PoC 보고서: Word + HTML 변환기, references, 예제
├── html-report/         # 공통 디자인 HTML 보고서: 템플릿, 디자인 규격, 검사기
├── techblogs/           # 개인 기술 블로그 글: 스토리라인, 글쓰기 규칙, 템플릿, 디자인 규격, 새 글 시작, 가져오기, 빌드, 검사, 에이전트의 최종 검수, 리뷰 화면, 배치
├── aws-infographic/     # 사실 검증 인포그래픽: SVG 빌더, 빌드와 QA, 같은 배치의 PowerPoint, 장 템플릿, 편집 가능한 덱 규칙과 검사
├── hands-on-workshop/   # 워크숍 교재: 집필 가이드, 리더 형식, 검증 안내, 생성기, 독립 실행 리더 템플릿
├── ui-deslop/           # UI의 AI 슬롭 제거, heydamir/unslop(CC BY 4.0)에서 가져옴
├── eng-deslop/          # 영어 글의 AI 슬롭 제거, blader/humanizer(MIT)에서 가져옴
└── setup/               # 의존 프로그램 점검과 설치(scripts/setup.sh)
commands/                # export-diagram, import-drawio, import-excalidraw, import-mermaid, import-plantuml
third_party/             # 원 저작물의 라이선스와 고지
scripts/                 # 개발 설정, git hooks, 가져온 skill과 다시 만드는 skill을 맞추는 sync_upstream_skills.py, scripts/upstream/(aws-diagram-design의 변환 규칙). scripts/diagrams/에 다이어그램 저장소 검사 스크립트
.github/workflows/       # 가져온 skill은 매주, aws-diagram-design은 2주에 한 번 원본과 비교하는 워크플로
docs/                    # 아키텍처, 온보딩, ADR, 런북. docs/diagrams/에 다이어그램 가이드와 샘플
tests/                   # run-all.sh, hooks/, structure/, fixtures/
```

## 테스트

```bash
bash tests/run-all.sh             # hooks, 시크릿 패턴, 플러그인 구조, 포함된 스크립트
claude plugin validate .          # Claude Code manifest와 skill 검증(ICON_MISSING 경고는 정상)
```

## 라이선스

플러그인 자체 저작물(aws-blog-skills, kor-deslop, aws-deck skill, aws-reports, setup)은 MIT([LICENSE](LICENSE))입니다.
부분별 내용은 [NOTICE.md](NOTICE.md)에 있습니다. aws-diagram-design은 원 저작물의 MIT
([third_party/LICENSE-aws-diagram-design](third_party/LICENSE-aws-diagram-design))이고, AWS 아이콘(Architecture Icons, 픽토그램, 주제별 아이콘), Amazon Ember,
AWS PowerPoint 템플릿, 덱 폰트는 MIT 대상이 아니며 각자의 이용 조건을 따릅니다.
`ui-deslop`은 Damir Sokolovsky의 CC BY 4.0 저작물([third_party/LICENSE-ui-deslop](third_party/LICENSE-ui-deslop))이고
`eng-deslop`은 Siqi Chen의 MIT 저작물([third_party/LICENSE-eng-deslop](third_party/LICENSE-eng-deslop))입니다. 둘 다 원본
저장소를 복사한 것이며 이 플러그인의 저작물이 아닙니다. `aws-blog-skills`의 사전 점검은 Youngjin Kim의 blog-precheck skill
(MIT, [third_party/LICENSE-blog-precheck](third_party/LICENSE-blog-precheck))을 따랐습니다.

## 연락처

WooHyung Choi, [github.com/whchoi98](https://github.com/whchoi98)
