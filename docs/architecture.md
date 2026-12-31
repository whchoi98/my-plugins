# Architecture

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

---

<a id="english"></a>

# English

## System Overview
`my-plugins` is one Claude Code plugin that bundles five earlier plugins by WooHyung Choi: aws-blog-skills
1.2.2, aws-diagrams 1.0.0, kor-writing 1.0.0, aws-deck 1.0.0 and aws-reports 1.0.0. It ships fifteen skills and five slash
commands. Each skill is Markdown instructions plus bundled Python, Bash or Node.js scripts that Claude runs on
the user's machine when the workflow calls for them. Skills call each other inside the plugin with the Skill
tool as `my-plugins:<skill>`, and reach each other's files only by paths relative to their own folder.
Output goes to the user's current directory, never into the plugin cache.

## Components

### Distribution Layer
- `.claude-plugin/marketplace.json` — marketplace `my-plugins` with one plugin entry, `"source": "./"`
- `.claude-plugin/plugin.json` — name, `version` (the update key for installed copies) and `license: MIT`;
  upstream parts and bundled templates, fonts and icons keep their own terms, see `NOTICE.md`
- GitHub `whchoi98/my-plugins` (public repo) — installers get the repo root in
  `~/.claude/plugins/cache/my-plugins/my-plugins/<version>/` and call skills as `/my-plugins:<skill>`

### AI/ML Layer: skills and commands
| Skill / command | Source | Role |
|---|---|---|
| `aws-blog-skills` | aws-blog-skills 1.2.2 | AWS Korea Tech Blog draft from source to zip, steps 0-8 (a scored pre-check before packaging, HTML for WordPress in the bundle), references per step |
| `aws-diagram` | aws-diagrams 1.0.0 | AWS architecture SVG with the icon bundle: official AWS and Bedrock AgentCore icons, and pictograms and concept icons for what is not a service |
| `aws-diagram-design` | cathrynlavery/diagram-design (MIT), AWS edition rebuilt by a recipe | Structure diagrams and charts in the source's visual types as HTML/SVG/PNG/PDF, with draw.io, Mermaid, Excalidraw and PlantUML import; holds the shared `assets/` |
| `kor-deslop` | kor-writing 1.0.0 | Korean AI-tell removal in one pass from a 98-pattern rulebook and a 197-word checklist, content unchanged |
| `aws-ppt-skills` | aws-deck 1.0.0 | Seminar decks on the bundled 2027 AWS template (black or white theme, the two slide masters of one file) with pptxgenjs, delivered as PowerPoint, as one HTML file presented in a browser, or both; diagrams are drawn from editable shapes and AWS icons |
| `consulting-ppt-white-ppt` | aws-deck 1.0.0 | Dense, light consulting-report decks with a customer brand accent |
| `pptx-template-fill` | aws-deck 1.0.0 | Fills a user-supplied .pptx in place with python-pptx |
| `aws-reports` | aws-reports 1.0.0 | Benchmark and PoC result reports as MS Word + standalone HTML from one Markdown draft |
| `html-report` | new | One shareable HTML page in the common report design (bilingual, light and dark), filled from a fixed template and checked |
| `techblogs` | new | Posts for the author's personal tech blog: a bilingual report page and a front matter file built from work-folder fragments and a fixed template (findings in the main text, detail in folding boxes), checked, reviewed by a new agent against the evidence and the sources, shown on a review screen, then placed into the blog repository |
| `aws-infographic` | new | Fact-checked technical infographics (16:9 dark and light SVG and PNG, 4:5 on request), a PowerPoint of the same layout drawn from editable objects, and the same content as an editable PowerPoint deck built through aws-ppt-skills |
| `hands-on-workshop` | the author's my-workshop plugin, renamed | Hands-on workshop handbooks written from a real repository: Markdown chapters, prompt cards and facilitator notes in a new folder of that project, built there into a static reader and a reading ZIP |
| `ui-deslop` | heydamir/unslop (CC BY 4.0), vendored | AI-slop removal for UI: audit, a direction taken from the product, ordered passes on an existing screen |
| `eng-deslop` | blader/humanizer (MIT), vendored | AI-slop removal for English text by the source's numbered patterns, content unchanged |
| `setup` | new | Checks and installs the external tools and fonts the other skills need |
| `commands/export-diagram.md`, `import-drawio.md`, `import-mermaid.md` | aws-diagrams 1.0.0 | Thin prompts that follow `skills/aws-diagram-design/references/` |

### Processing Layer: bundled scripts
- aws-blog-skills — `lint_prose.py`, `check_structure.py`, `check_urls.py`, `diagram_lib.py` +
  `example_diagrams.py`, `render_diagrams.py` (Playwright), `package_blog.sh`
- aws-diagram — `find_icon.py` (`--set` for chosen sets), `embed.py` (inline icons as base64, `--bold` for the line of pictograms and concept icons), `build_bundle.py` (maintainer: adds icons to the bundle, never changes one)
- aws-diagram-design — from the source, copied byte for byte: `self_check.py`, `verify_geometry.py`,
  `verify_problem_investigation.py`, `drawio_extract.py`, `mermaid_extract.py`, `excalidraw_extract.py`,
  `plantuml_extract.py`, `export_svg.py`, `export_png.py`, `export_pdf.py`; the edition's own: `aws_check.py`, `build_aws_icons.py` (maintainer)
- aws-ppt-skills — `apply_template.py`, `check_deck.py`, `svg_to_png.py`, `install_fonts.sh`, `deck_to_html.py`, `preview_html_deck.py`
- consulting-ppt-white-ppt — `lib/consult_helpers.js`, `tools/extract_brand_color.py`, `fix_pptx.py`, `fix_notes.py`
- pptx-template-fill — `tfill.py`, `inventory.py`, `swap_font.py`, `qa_check.py`, `example_fill.py`
- aws-reports — `report.mjs` (Markdown to docx + HTML, Node.js), `check_report.py` (style contract, `--profile benchmark|poc`),
  `chart_style.py`, `fonts.py` (font subsets), `preview.py` (Playwright), `svg2png.py`
- html-report — `check_html.py` (design contract, `--dump-ko`), `embed_images.py` (images as data URIs, page folder
  only), `preview.py` (Playwright, four views)
- techblogs — `new_post.py` (a work folder from the storyline chosen for the topic; `--feature` for a feature-test post),
  `import_aws_post.py` (a published AWS blog post into a work folder), `video_thumb.py` (the title, the channel
  name and the thumbnail of a reference video into a work folder; prints the `video` block of `meta.json`),
  `build_post.py` (fragments into the template; a `video` in `meta.json` becomes the reference video part right
  above the references), `check_post.py` (design contract, the writing rules a script can see, `--dump-ko`, `--urls`, with `--blog` the new post next to the three most recent posts, and `--recent` to print those three before a storyline is chosen), `review_post.py` (the review screen in the work folder: the built page alone, or a revision next to the version shown before or to the published post; `--serve` on `127.0.0.1`), `final_review.py` (`--prepare` writes the work list of the review agent with every table, code box, figure, link and number of the page; without it the agent's report is checked and the verdict computed), `place_post.py` (copy into the blog repository, only after a passed final review of this page,
  `--build` for Jekyll, no git), `preview.py` (Playwright, the report page and the post page that embeds it)
- aws-infographic — `infokit.py` (SVG builder: palette, text metrics, components, icons), `buildkit.py` (render with
  Playwright, layout QA, text lint), `pptkit.py` (the pages as PowerPoint slides of the same layout: it records the
  drawing calls of the page modules and writes one shape, line, text box or icon picture per call; python-pptx),
  `icon_png.py` (bundle icons as PNG for a deck), `check_editable.py` (a deck holds
  only text boxes, shapes, tables, charts and icon pictures; standard library); the starting modules are
  `assets/page_template.py` (an infographic page) and `assets/detail_arch_template.py` (the detailed architecture
  figure a request with the wording "상세 아키텍처" gets: zones, component cards, subnet marks, a numbered path,
  network elements with their charges, three panels)
- hands-on-workshop — `create_workshop.py` (copies the reader template into a new folder; refuses an existing folder,
  a symlinked parent and any path inside the skill folder); in the copied template `scripts/build.mjs` (Markdown to the
  static reader with unified, remark and rehype; link, time-budget and output-ownership checks), `pwa.mjs` (a service
  worker scoped to the handbook) and `package_handbook.py` (the reading ZIP and its SHA-256, standard library)
- setup — `scripts/setup.sh` (check, `install`, `install --sudo`)

### Dependency Layer
- `skills/setup/scripts/setup.sh` checks uv, Playwright Chromium, Amazon Ember, Noto Sans CJK KR,
  NanumSquareOTF, D2Coding, pptxgenjs, python-pptx, lxml, Pillow, cairosvg, fonttools, LibreOffice, Poppler,
  rsvg-convert and the aws-reports packages (docx, marked, docx-preview, jszip, NanumSquareOTF Regular), and installs them into the user's home; system packages only with `--sudo`, through `sudo -n`
  ([runbook](runbooks/setup-dependencies.md))

### Security Layer
- `.claude/settings.json` deny list and empty attribution; `.claude/hooks/secret-scan.sh` (PreToolUse, exit 2)
- git `pre-commit` and `commit-msg` hooks from `scripts/install-hooks.sh`
- No hooks, agents, MCP servers or `bin/` ship at the root; `.mcp.json` stays empty
- aws-blog-skills step 0 treats source material and fetched pages as data, not instructions

### Quality Layer
- `tests/run-all.sh` with hook, secret-pattern, structure and shipped-script suites
- `claude plugin validate .`; `scripts/diagrams/` holds the aws-diagrams repo gates and fixtures

## Cross-Skill Calls

```mermaid
flowchart LR
    BLOG["aws-blog-skills"]
    PPT["aws-ppt-skills"]
    CONS["consulting-ppt-white-ppt"]
    FILL["pptx-template-fill"]
    DIAG["aws-diagram"]
    DD["aws-diagram-design"]
    DESLOP["kor-deslop"]
    UIDESLOP["ui-deslop"]
    ENGDESLOP["eng-deslop"]
    SETUP["setup"]
    REPORTS["aws-reports"]
    HTML["html-report"]
    TB["techblogs"]
    INFO["aws-infographic"]
    HOW["hands-on-workshop"]
    CMDS["commands: export-diagram, import-drawio, import-mermaid"]
    LIB["aws-blog-skills/scripts/diagram_lib.py"]
    ASSETS[("aws-diagram-design/assets: aws-icons, fonts/ttf")]
    DFONTS["aws-ppt-skills/scripts/install_fonts.sh"]

    BLOG -->|Skill tool| DIAG
    BLOG -->|Skill tool| DD
    BLOG -->|Skill tool| DESLOP
    BLOG -->|Skill tool| SETUP
    BLOG -->|references/diagrams.md| CMDS
    PPT -->|"find_icon.py (icon names)"| DIAG
    PPT -->|"SKILL.md §3 (form of a diagram)"| DD
    PPT -->|Skill tool| SETUP
    CONS -->|Skill tool| SETUP
    REPORTS -->|Skill tool| DIAG
    REPORTS -->|Skill tool| SETUP
    REPORTS -->|"../aws-blog-skills/scripts/lint_prose.py"| BLOG
    HTML -->|Skill tool| DIAG
    HTML -->|Skill tool| DD
    HTML -->|Skill tool| DESLOP
    HTML -->|Skill tool| SETUP
    HTML -->|"../aws-blog-skills/scripts/lint_prose.py"| BLOG
    TB -->|Skill tool| DIAG
    TB -->|Skill tool| DD
    TB -->|"Skill tool (detailed architecture figure)"| INFO
    TB -->|Skill tool| DESLOP
    TB -->|Skill tool| SETUP
    TB -->|"../aws-blog-skills/scripts/lint_prose.py, check_urls.py"| BLOG
    INFO -->|Skill tool| PPT
    INFO -->|Skill tool| SETUP
    HOW -->|Skill tool| DESLOP
    HOW -->|Skill tool| ENGDESLOP
    HOW -->|Skill tool| UIDESLOP
    HOW -->|"../aws-blog-skills/scripts/lint_prose.py"| BLOG
    HOW -->|Skill tool| DIAG
    HOW -->|Skill tool| DD
    HOW -->|Skill tool| SETUP
    INFO -->|"../aws-diagram/assets/icons.json"| DIAG
    DD -->|"../aws-diagram/scripts/find_icon.py, embed.py"| DIAG
    PPT -->|"../aws-infographic/scripts/icon_png.py, check_editable.py"| INFO
    CMDS -->|follow references/| DD
    BLOG --- LIB
    LIB -->|"../aws-diagram-design/assets"| ASSETS
    DD --- ASSETS
    SETUP -->|"copies Amazon Ember from fonts/ttf"| ASSETS
    SETUP -->|runs| DFONTS
```

`kor-deslop`, `ui-deslop`, `eng-deslop` and `pptx-template-fill` call no other skill. `setup` reaches the two sibling folders through
`$SKILLS/aws-diagram-design/assets/fonts/ttf` and `$SKILLS/aws-ppt-skills/scripts/install_fonts.sh`, where
`$SKILLS` is two levels above its own script. Renaming or moving a skill breaks these links
(`skills/CLAUDE.md`).

## Diagram Asset Lookup
`find_assets()` in `skills/aws-blog-skills/scripts/diagram_lib.py` returns the first candidate that contains
`aws-icons/`:

1. `AWS_DIAGRAM_ASSETS` environment variable
2. `.aws-diagram-assets` next to the running `diagram_lib.py`. SKILL.md step 4 writes this pointer with
   `diagram_lib.py --assets` when it copies the library into `<workdir>/diagrams/`, because the copy no longer
   sits next to the sibling skill
3. The sibling skill `../../aws-diagram-design/assets`, relative to the script
4. Claude Code plugin caches `~/.claude/plugins/cache/*/my-plugins/*/skills/aws-diagram-design/assets`, then the
   same path for the old standalone `aws-diagrams`, each sorted by numeric version, newest first
5. claude.ai-synced copies `~/.claude/plugins/synced/*/*/skills/aws-diagram-design/assets` under the user's home
   and `/root`, newest modification first
6. claude.ai container paths `/mnt/skills/plugin-files/{my-plugins,aws-diagrams}/skills/aws-diagram-design/assets`

If none matches, it raises `FileNotFoundError` and asks for `AWS_DIAGRAM_ASSETS`.

## Data Flow Summary

```mermaid
flowchart LR
    REQ(["User request"]) --> MATCH["description match, SKILL.md body"]
    MATCH --> REF["references read per step"]
    REF --> RUN["bundled scripts via CLAUDE_SKILL_DIR or SKILL_DIR"]
    RUN --> OUT(["Files in the user's directory: md, SVG, PNG, HTML, pptx, zip"])
    RUN -.->|"tool or font missing"| SETUP["my-plugins:setup"]
    SETUP -.-> RUN
```

## Packaging

| Path | Ships to installers | Loaded as plugin component | Notes |
|---|---|---|---|
| `.claude-plugin/` | yes | yes | Manifests |
| `skills/<name>/` (15 skills) | yes | yes | Description always, body and references on invoke |
| `commands/` | yes | yes | Five Markdown prompts of aws-diagram-design, written by the sync from the source's commands; the only root component directory |
| `.mcp.json` | yes | yes | Must stay `{"mcpServers": {}}` |
| `skills/CLAUDE.md` | yes | no | Module doc, outside any skill folder |
| `third_party/`, `LICENSE`, `NOTICE.md`, `README.md`, `CHANGELOG.md` | yes | no | Licenses and docs |
| `.claude/` | yes | no | Dev harness, active only when this repo is the working directory |
| `.github/workflows/` | yes | no | Weekly check of the vendored skills; it runs on GitHub, never on an installer's machine |
| `docs/`, `docs/diagrams/`, `scripts/`, `tests/`, `CLAUDE.md` | yes | no | Inert for installers |

The installed copy is about 42 MB, mostly the aws-ppt-skills templates and fonts (about 22 MB, of which the two
template files of 2026 that are kept and no longer read are about 10 MB) and the aws-diagram-design and aws-diagram
icons and fonts (about 14 MB).

## Key Design Decisions
- **One plugin, one namespace** — four plugins merged so cross-skill calls resolve inside one install
  ([ADR-002](decisions/ADR-002-merge-four-plugins-into-one.md)).
- **Sibling-relative paths** — a skill reaches another skill's files by `../<skill>/...`; plugin-cache globs are
  only a fallback ([ADR-002](decisions/ADR-002-merge-four-plugins-into-one.md)).
- **Dependencies through `setup`** — one script checks and installs every external tool and font; sudo only on
  request ([runbook](runbooks/setup-dependencies.md)).
- **One report skill, two report types** — benchmark and PoC reports share one engine, one description and one
  checker profile switch; npm packages are global and `report.mjs` finds them itself
  ([ADR-003](decisions/ADR-003-one-report-skill-global-npm.md)).
- **HTML reports from a fixed template** — html-report copies `assets/template.html` and fills content only; the
  design spec, template and checker hold the same values, and Korean and English are element pairs in one file
  ([ADR-004](decisions/ADR-004-html-report-template-fill.md)).
- **Blog posts built from fragments** — techblogs writes `meta.json` and one body fragment per language, and
  `build_post.py` fills the skill's own template. That template keeps the names the blog's report layout depends on,
  so it is not shared with html-report ([ADR-005](decisions/ADR-005-techblogs-personal-blog-workflow.md)).
- **A post is reviewed by an agent that did not write it** — techblogs starts a new general-purpose agent with the
  instructions in `references/final-review.md`; `final_review.py` looks up every quotation it gives as evidence and
  computes the verdict, and `place_post.py` places only a page with a passed review. The plugin root stays without
  `agents/` ([ADR-015](decisions/ADR-015-techblogs-final-review-by-a-new-agent.md)).
- **Infographic content rebuilt as an editable deck** — aws-infographic hands its content to aws-ppt-skills and
  rebuilds each section from text boxes, shapes, native tables, native charts and icon PNGs. The picture of the
  infographic never goes on a slide, and `check_editable.py` refuses a deck that has one
  ([ADR-006](decisions/ADR-006-infographic-editable-deck.md)).
- **The infographic itself as a PowerPoint of the same layout** — `pptkit.py` runs the page modules a second time
  with a `Doc` that records every drawing call and writes one PowerPoint object per call at the same place, one
  slide per page. No SVG is converted and no picture is pasted; SVG that a page adds outside the drawing methods is
  listed and the exit code is 3 ([ADR-013](decisions/ADR-013-infographic-same-layout-powerpoint.md)).
- **Deck diagrams drawn from shapes** — a diagram in an aws-ppt-skills deck is group rectangles, one shape per node
  with its text inside, one line per arrow segment and one PNG per AWS icon, built with the helpers of
  `references/diagrams.md`. No diagram is placed as a PNG or SVG picture, the diagram skills give icon names and the
  choice of form only, and `check_deck.py` reports any picture that is not an icon or a user-supplied photo
  ([ADR-012](decisions/ADR-012-deck-diagrams-drawn-from-shapes.md)).
- **One icon bundle for every drawing skill** — `skills/aws-diagram/assets/icons.json` holds the official AWS and
  AgentCore icons and, for what is not an AWS service, pictograms and concept icons with a set of white icons for
  dark backgrounds. aws-diagram, aws-diagram-design, aws-infographic and aws-ppt-skills read the same file through
  `find_icon.py`, `embed.py`, `infokit.py` and `icon_png.py`. `build_bundle.py` only adds, and the line width of a
  pictogram is set in the output, never in the bundle
  ([ADR-014](decisions/ADR-014-one-icon-bundle-holds-every-set.md)).
- **HTML deck converted from the finished deck** — aws-ppt-skills asks for the output format first (PPT, HTML or
  both). The HTML deck is never authored: `deck_to_html.py` reads the final `.pptx` and writes one self-contained
  page with the slide content as HTML and SVG, the template chrome as pictures rendered by LibreOffice, subset
  fonts and the notes for a presenter view ([ADR-007](decisions/ADR-007-html-deck-converted-from-pptx.md)).
- **Vendored skills synced by pull request** — `ui-deslop` and `eng-deslop` are copies of heydamir/unslop and
  blader/humanizer at a pinned commit. `scripts/upstream-skills.json` records the source, the commit and a hash of
  every file; `sync_upstream_skills.py` writes the folders and replaces only the `name` and `description`. A weekly
  workflow opens a pull request when a source changed and never merges or releases
  ([ADR-008](decisions/ADR-008-vendored-skills-synced-by-pull-request.md)).
- **aws-diagram-design rebuilt from its source by a recipe** — the skill is the AWS edition of
  cathrynlavery/diagram-design. `scripts/upstream/aws-diagram-design/recipe.json` states what the edition changes
  (token replacements, anchored edits, the edition's own files), and `sync_upstream_skills.py` rebuilds the skill and
  the five commands from the source with it. A change the recipe does not cover is refused before anything is
  written. A second workflow runs every second week and opens a pull request or an issue
  ([ADR-009](decisions/ADR-009-derived-skill-rebuilt-by-recipe.md)).
- **A skill is updated together with the sources it follows by hand** — kor-deslop (humanize-korean), the pre-check
  of aws-blog-skills (blog-precheck-plugin) and the design tells the decks and pages avoid (the slop catalog of
  impeccable.style) follow a source that no sync copies. `scripts/reference-sources.json` records the commit or the
  date each was last read, `scripts/check_reference_sources.py` tells when one moved (`git ls-remote` only), and a
  change to such a skill starts with reading what moved (user rule of 2026-12-08;
  [runbook, section 8](runbooks/sync-upstream-skills.md)). A rule of the author stays where it differs from the
  source, and the difference is written down.
- **The blog pre-check is part of aws-blog-skills and its gate is a script** — the six criteria, minimums and report
  layout follow comeddy/blog-precheck-plugin (MIT), measured with the skill's own check scripts.
  `check_gate.py` recomputes the verdict, `md_to_wordpress.py` writes the WordPress form, and `package_blog.sh`
  writes no zip without a gate report it accepts
  ([ADR-010](decisions/ADR-010-blog-precheck-adapted-into-aws-blog-skills.md)).
- **A workshop skill moved in, not vendored** — hands-on-workshop is the author's my-workshop plugin under a new name.
  It is edited in this repository like the author's other skills, and the reader's identifiers keep the earlier name so
  that handbooks already built keep working ([ADR-011](decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md)).
- **aws-blog-skills targets Claude Code** — `${CLAUDE_SKILL_DIR}` paths, a work folder, checks on the assembled
  bundle ([ADR-001](decisions/ADR-001-claude-code-skill-conventions.md)).
- **Scripts for mechanical rules** — banned words, structure, URLs, diagram geometry and deck lint are scripts
  with exit codes; the model keeps judgment calls.

## Operations
- Release: [docs/runbooks/release-plugin.md](runbooks/release-plugin.md)
- User dependencies: [docs/runbooks/setup-dependencies.md](runbooks/setup-dependencies.md)
- Vendored skills: [docs/runbooks/sync-upstream-skills.md](runbooks/sync-upstream-skills.md)
- Onboarding: [docs/onboarding.md](onboarding.md)

---

<a id="korean"></a>

# 한국어

## 시스템 개요
`my-plugins`는 WooHyung Choi의 플러그인 다섯 개(aws-blog-skills 1.2.2, aws-diagrams 1.0.0, kor-writing 1.0.0, aws-deck 1.0.0, aws-reports 1.0.0)를 묶은 Claude Code 플러그인 하나입니다. skill 15개와 슬래시 command 5개를 배포합니다. 각 skill은 Markdown 지침과 함께 배포되는 Python, Bash, Node.js 스크립트로 이루어지며, 워크플로가 필요로 할 때 Claude가 사용자 머신에서 스크립트를 실행합니다. skill끼리는 플러그인 안에서 Skill 도구로 `my-plugins:<skill>`을 부르고, 다른 skill의 파일은 자기 폴더 기준 상대 경로로만 찾습니다. 결과물은 사용자의 현재 디렉터리에 만들며 플러그인 캐시에는 쓰지 않습니다.

## 구성 요소

### Distribution Layer
- `.claude-plugin/marketplace.json` — 마켓플레이스 `my-plugins`, 플러그인 항목 하나, `"source": "./"`
- `.claude-plugin/plugin.json` — 이름과 `version`(설치본 갱신 기준). `license`는 MIT이고, 원 저작물과 함께 든 템플릿, 폰트, 아이콘은 각자의 조건을 따릅니다(`NOTICE.md` 참고)
- GitHub `whchoi98/my-plugins`(공개 저장소) — 설치하면 저장소 루트가 `~/.claude/plugins/cache/my-plugins/my-plugins/<version>/`에 들어가고, skill은 `/my-plugins:<skill>`로 부릅니다

### AI/ML Layer: skill과 command
| skill / command | 출처 | 역할 |
|---|---|---|
| `aws-blog-skills` | aws-blog-skills 1.2.2 | 소재부터 zip까지 AWS Korea Tech Blog 원고. 0~8단계(패키징 전 사전 점검 채점, 번들에 WordPress용 HTML 포함), 단계별 참조 파일 |
| `aws-diagram` | aws-diagrams 1.0.0 | 아이콘 번들로 그리는 AWS 아키텍처 SVG. 번들에는 공식 AWS 아이콘과 Bedrock AgentCore 아이콘, 서비스가 아닌 것을 그리는 픽토그램과 주제별 아이콘이 있음 |
| `aws-diagram-design` | cathrynlavery/diagram-design(MIT)의 AWS 판, 변환 규칙으로 다시 만듦 | 원본의 시각 유형으로 그리는 구조 다이어그램과 차트 HTML/SVG/PNG/PDF. draw.io, Mermaid, Excalidraw, PlantUML 가져오기. 공용 `assets/`를 가짐 |
| `kor-deslop` | kor-writing 1.0.0 | 패턴 98개 규칙집과 낱말 점검 목록 197개로 한국어 AI 티를 한 번에 제거. 내용은 그대로 |
| `aws-ppt-skills` | aws-deck 1.0.0 | 포함된 2027 AWS 템플릿(블랙, 화이트 테마가 한 파일의 두 슬라이드 마스터) 위에 pptxgenjs로 만드는 세미나 덱. PowerPoint, 브라우저에서 발표하는 HTML 한 파일, 또는 둘 다로 전달. 다이어그램은 편집 가능한 도형과 AWS 아이콘으로 그림 |
| `consulting-ppt-white-ppt` | aws-deck 1.0.0 | 고객 브랜드 색을 쓰는 밝은 고밀도 컨설팅 리포트 덱 |
| `pptx-template-fill` | aws-deck 1.0.0 | 사용자가 준 .pptx를 python-pptx로 제자리에서 채우기 |
| `aws-reports` | aws-reports 1.0.0 | Markdown 원고 하나로 만드는 벤치마크·PoC 결과 보고서(MS Word + 단일 HTML) |
| `html-report` | 신규 | 고정 템플릿을 채우고 검사하는 공통 디자인의 공유용 단일 HTML 보고서(한영 전환, 라이트와 다크) |
| `techblogs` | 신규 | 글쓴이 개인 기술 블로그에 올릴 글. 작업 폴더의 조각 파일과 고정 템플릿으로 한영 리포트 페이지(본문에는 발견과 판단, 세부는 접는 상자)와 front matter 파일을 빌드하고 검사한 뒤, 새 에이전트가 근거와 출처를 대조해 검수하고 리뷰 화면으로 보여 준 다음 블로그 저장소에 배치 |
| `aws-infographic` | 신규 | 사실 검증한 기술 인포그래픽(16:9 다크와 라이트 SVG, PNG, 요청하면 4:5), 편집 가능한 개체로 그린 같은 배치의 PowerPoint, 같은 내용을 aws-ppt-skills로 만든 편집 가능한 PowerPoint 덱 |
| `hands-on-workshop` | 글쓴이의 my-workshop 플러그인(이름 변경) | 실제 저장소를 읽고 만드는 핸즈온 워크숍 교재. 그 프로젝트의 새 폴더에 Markdown 장, 프롬프트 카드, 진행자 안내를 쓰고 그 폴더에서 정적 리더와 읽기용 ZIP으로 빌드 |
| `ui-deslop` | heydamir/unslop(CC BY 4.0)에서 가져옴 | 화면의 AI 슬롭 제거: 점검, 제품에서 정한 방향, 기존 화면에 정해진 순서로 수정 |
| `eng-deslop` | blader/humanizer(MIT)에서 가져옴 | 원본의 패턴 목록으로 영어 글의 AI 슬롭 제거. 내용은 그대로 |
| `setup` | 신규 | 다른 skill이 쓰는 외부 프로그램과 폰트 점검·설치 |
| `commands/export-diagram.md`, `import-drawio.md`, `import-mermaid.md` | aws-diagrams 1.0.0 | `skills/aws-diagram-design/references/`를 따르는 짧은 프롬프트 |

### Processing Layer: 함께 배포되는 스크립트
- aws-blog-skills — `lint_prose.py`, `check_structure.py`, `check_urls.py`, `diagram_lib.py` + `example_diagrams.py`, `render_diagrams.py`(Playwright), `package_blog.sh`
- aws-diagram — `find_icon.py`(`--set`으로 세트 지정), `embed.py`(아이콘을 base64로 내장, `--bold`로 픽토그램과 주제별 아이콘의 선 굵기 조정), `build_bundle.py`(관리자용: 번들에 아이콘을 더하고 있는 아이콘은 바꾸지 않음)
- aws-diagram-design — 원본에서 바이트 그대로 복사한 것: `self_check.py`, `verify_geometry.py`, `verify_problem_investigation.py`, `drawio_extract.py`, `mermaid_extract.py`, `excalidraw_extract.py`, `plantuml_extract.py`, `export_svg.py`, `export_png.py`, `export_pdf.py`. AWS 판의 것: `aws_check.py`, `build_aws_icons.py`(관리자용)
- aws-ppt-skills — `apply_template.py`, `check_deck.py`, `svg_to_png.py`, `install_fonts.sh`, `deck_to_html.py`, `preview_html_deck.py`
- consulting-ppt-white-ppt — `lib/consult_helpers.js`, `tools/extract_brand_color.py`, `fix_pptx.py`, `fix_notes.py`
- pptx-template-fill — `tfill.py`, `inventory.py`, `swap_font.py`, `qa_check.py`, `example_fill.py`
- aws-reports — `report.mjs`(Markdown을 docx + HTML로, Node.js), `check_report.py`(스타일 계약, `--profile benchmark|poc`), `chart_style.py`, `fonts.py`(글꼴 부분집합), `preview.py`(Playwright), `svg2png.py`
- html-report — `check_html.py`(디자인 계약, `--dump-ko`), `embed_images.py`(그림을 data URI로, 페이지 폴더 안만), `preview.py`(Playwright, 화면 네 가지)
- techblogs — `new_post.py`(주제에 맞게 고른 스토리라인의 작업 폴더, 기능 테스트 글이면 `--feature`), `import_aws_post.py`(게시된 AWS 블로그 글을 작업 폴더로), `video_thumb.py`(참조 동영상의 제목, 채널 이름, 썸네일을 작업 폴더로 받고 `meta.json`의 `video` 값을 출력), `build_post.py`(조각 파일을 템플릿에 채움. `meta.json`의 `video`는 참고 자료 바로 위의 참조 동영상 파트가 됨), `check_post.py`(디자인 계약, 스크립트가 볼 수 있는 글쓰기 규칙, `--dump-ko`, `--urls`, `--blog`를 주면 새 글을 최근 글 세 편과 나란히 놓음, `--recent`는 스토리라인을 고르기 전에 그 세 편을 출력), `review_post.py`(작업 폴더의 리뷰 화면. 빌드한 페이지 하나, 또는 고친 버전을 이전에 보여 준 버전이나 게시본과 나란히 놓음. `--serve`는 `127.0.0.1`에서 실행), `final_review.py`(`--prepare`는 페이지의 표, 코드 상자, 그림, 링크, 숫자가 있는 문단을 모두 적은 검수 에이전트의 작업 목록을 만들고, 옵션 없이 실행하면 에이전트의 보고서를 검사해 판정을 계산), `place_post.py`(지금 페이지의 최종 검수가 통과했을 때만 블로그 저장소에 복사, `--build`로 Jekyll 빌드, git 실행 없음), `preview.py`(Playwright, 리포트 페이지와 그 페이지를 넣은 글 페이지)
- aws-infographic — `infokit.py`(SVG 빌더: 팔레트, 글자 폭 측정, 컴포넌트, 아이콘), `buildkit.py`(Playwright 렌더, 레이아웃 QA, 문구 lint), `pptkit.py`(장을 같은 배치의 PowerPoint 슬라이드로: 장 모듈의 그리기 호출을 기록해서 호출마다 도형, 선, 텍스트 상자, 아이콘 그림 하나를 씀, python-pptx), `icon_png.py`(번들 아이콘을 덱용 PNG로), `check_editable.py`(덱이 텍스트 상자, 도형, 표, 차트, 아이콘 그림으로만 되어 있는지 검사, 표준 라이브러리). 시작 모듈은 `assets/page_template.py`(인포그래픽 한 장)와 `assets/detail_arch_template.py`(요청에 "상세 아키텍처"라는 말이 있을 때 만드는 상세 아키텍처 그림: 영역, 구성 요소 카드, 서브넷 표시, 번호 붙은 경로, 네트워크 요소와 요금, 패널 세 개)
- hands-on-workshop — `create_workshop.py`(리더 템플릿을 새 폴더에 복사. 이미 있는 폴더, 심볼릭 링크가 낀 경로, skill 폴더 안의 경로는 거부). 복사된 템플릿의 `scripts/build.mjs`(unified, remark, rehype로 Markdown을 정적 리더로 빌드. 링크, 시간 예산, 출력 폴더 소유 검사), `pwa.mjs`(교재 범위의 서비스 워커), `package_handbook.py`(읽기용 ZIP과 SHA-256, 표준 라이브러리)
- setup — `scripts/setup.sh`(점검, `install`, `install --sudo`)

### Dependency Layer
- `skills/setup/scripts/setup.sh`가 uv, Playwright Chromium, Amazon Ember, Noto Sans CJK KR, NanumSquareOTF, D2Coding, pptxgenjs, python-pptx, lxml, Pillow, cairosvg, fonttools, LibreOffice, Poppler, rsvg-convert와 aws-reports 패키지(docx, marked, docx-preview, jszip, NanumSquareOTF Regular)를 점검하고 사용자 홈에 설치합니다. 시스템 패키지는 `--sudo`를 줄 때만 `sudo -n`으로 설치합니다([런북](runbooks/setup-dependencies.md))

### Security Layer
- `.claude/settings.json` deny 목록과 비운 attribution, `.claude/hooks/secret-scan.sh`(PreToolUse, exit 2)
- `scripts/install-hooks.sh`가 설치하는 git `pre-commit`과 `commit-msg` 훅
- 루트에는 hooks, agents, MCP 서버, `bin/`을 배포하지 않고 `.mcp.json`은 비워 둡니다
- aws-blog-skills 0단계는 소재와 읽어 온 페이지를 지시가 아니라 데이터로 다룹니다

### Quality Layer
- 훅, 시크릿 패턴, 구조, 배포 스크립트 테스트를 묶은 `tests/run-all.sh`
- `claude plugin validate .`. `scripts/diagrams/`에는 aws-diagrams 저장소의 검사 스크립트와 fixture가 있습니다

## skill 사이의 호출

```mermaid
flowchart LR
    BLOG["aws-blog-skills"]
    PPT["aws-ppt-skills"]
    CONS["consulting-ppt-white-ppt"]
    FILL["pptx-template-fill"]
    DIAG["aws-diagram"]
    DD["aws-diagram-design"]
    DESLOP["kor-deslop"]
    UIDESLOP["ui-deslop"]
    ENGDESLOP["eng-deslop"]
    SETUP["setup"]
    REPORTS["aws-reports"]
    HTML["html-report"]
    TB["techblogs"]
    INFO["aws-infographic"]
    HOW["hands-on-workshop"]
    CMDS["commands: export-diagram, import-drawio, import-mermaid"]
    LIB["aws-blog-skills/scripts/diagram_lib.py"]
    ASSETS[("aws-diagram-design/assets: aws-icons, fonts/ttf")]
    DFONTS["aws-ppt-skills/scripts/install_fonts.sh"]

    BLOG -->|Skill tool| DIAG
    BLOG -->|Skill tool| DD
    BLOG -->|Skill tool| DESLOP
    BLOG -->|Skill tool| SETUP
    BLOG -->|references/diagrams.md| CMDS
    PPT -->|"find_icon.py (icon names)"| DIAG
    PPT -->|"SKILL.md §3 (form of a diagram)"| DD
    PPT -->|Skill tool| SETUP
    CONS -->|Skill tool| SETUP
    REPORTS -->|Skill tool| DIAG
    REPORTS -->|Skill tool| SETUP
    REPORTS -->|"../aws-blog-skills/scripts/lint_prose.py"| BLOG
    HTML -->|Skill tool| DIAG
    HTML -->|Skill tool| DD
    HTML -->|Skill tool| DESLOP
    HTML -->|Skill tool| SETUP
    HTML -->|"../aws-blog-skills/scripts/lint_prose.py"| BLOG
    TB -->|Skill tool| DIAG
    TB -->|Skill tool| DD
    TB -->|"Skill tool (detailed architecture figure)"| INFO
    TB -->|Skill tool| DESLOP
    TB -->|Skill tool| SETUP
    TB -->|"../aws-blog-skills/scripts/lint_prose.py, check_urls.py"| BLOG
    INFO -->|Skill tool| PPT
    INFO -->|Skill tool| SETUP
    HOW -->|Skill tool| DESLOP
    HOW -->|Skill tool| ENGDESLOP
    HOW -->|Skill tool| UIDESLOP
    HOW -->|"../aws-blog-skills/scripts/lint_prose.py"| BLOG
    HOW -->|Skill tool| DIAG
    HOW -->|Skill tool| DD
    HOW -->|Skill tool| SETUP
    INFO -->|"../aws-diagram/assets/icons.json"| DIAG
    DD -->|"../aws-diagram/scripts/find_icon.py, embed.py"| DIAG
    PPT -->|"../aws-infographic/scripts/icon_png.py, check_editable.py"| INFO
    CMDS -->|follow references/| DD
    BLOG --- LIB
    LIB -->|"../aws-diagram-design/assets"| ASSETS
    DD --- ASSETS
    SETUP -->|"copies Amazon Ember from fonts/ttf"| ASSETS
    SETUP -->|runs| DFONTS
```

`kor-deslop`, `ui-deslop`, `eng-deslop`, `pptx-template-fill`은 다른 skill을 부르지 않습니다. `setup`은 자기 스크립트에서 두 단계 위인 `$SKILLS`를 기준으로 `$SKILLS/aws-diagram-design/assets/fonts/ttf`와 `$SKILLS/aws-ppt-skills/scripts/install_fonts.sh`를 찾습니다. skill 이름을 바꾸거나 옮기면 이 연결이 끊어집니다(`skills/CLAUDE.md`).

## 다이어그램 assets 탐색 순서
`skills/aws-blog-skills/scripts/diagram_lib.py`의 `find_assets()`는 `aws-icons/`가 들어 있는 첫 후보를 돌려줍니다.

1. 환경 변수 `AWS_DIAGRAM_ASSETS`
2. 실행 중인 `diagram_lib.py` 옆의 `.aws-diagram-assets`. SKILL.md 4단계가 라이브러리를 `<workdir>/diagrams/`로 복사할 때 `diagram_lib.py --assets`로 이 포인터를 씁니다. 사본은 옆 skill 곁에 있지 않기 때문입니다
3. 스크립트 기준 옆 skill `../../aws-diagram-design/assets`
4. Claude Code 플러그인 캐시 `~/.claude/plugins/cache/*/my-plugins/*/skills/aws-diagram-design/assets`, 그다음 예전 단독 플러그인 `aws-diagrams`의 같은 경로. 각각 버전을 숫자로 비교해 높은 순
5. 사용자 홈과 `/root` 아래의 claude.ai 동기화 사본 `~/.claude/plugins/synced/*/*/skills/aws-diagram-design/assets`, 최근 수정 순
6. claude.ai 컨테이너 경로 `/mnt/skills/plugin-files/{my-plugins,aws-diagrams}/skills/aws-diagram-design/assets`

모두 없으면 `FileNotFoundError`를 내고 `AWS_DIAGRAM_ASSETS`를 지정하라고 안내합니다.

## 데이터 흐름 요약

```mermaid
flowchart LR
    REQ(["User request"]) --> MATCH["description match, SKILL.md body"]
    MATCH --> REF["references read per step"]
    REF --> RUN["bundled scripts via CLAUDE_SKILL_DIR or SKILL_DIR"]
    RUN --> OUT(["Files in the user's directory: md, SVG, PNG, HTML, pptx, zip"])
    RUN -.->|"tool or font missing"| SETUP["my-plugins:setup"]
    SETUP -.-> RUN
```

## 패키징

| 경로 | 설치자에게 배포 | 플러그인 구성 요소로 로드 | 비고 |
|---|---|---|---|
| `.claude-plugin/` | 예 | 예 | 매니페스트 |
| `skills/<name>/`(skill 15개) | 예 | 예 | description은 항상, 본문과 참조 파일은 호출할 때 |
| `commands/` | 예 | 예 | Markdown 프롬프트 3개. 루트의 유일한 구성 요소 폴더 |
| `.mcp.json` | 예 | 예 | `{"mcpServers": {}}` 유지 |
| `skills/CLAUDE.md` | 예 | 아니요 | 모듈 문서, skill 폴더 밖 |
| `third_party/`, `LICENSE`, `NOTICE.md`, `README.md`, `CHANGELOG.md` | 예 | 아니요 | 라이선스와 문서 |
| `.claude/` | 예 | 아니요 | 개발 하네스, 이 저장소가 작업 디렉터리일 때만 동작 |
| `.github/workflows/` | 예 | 아니요 | 가져온 skill의 주간 점검. GitHub에서만 실행되고 설치자의 머신에서는 실행되지 않음 |
| `docs/`, `docs/diagrams/`, `scripts/`, `tests/`, `CLAUDE.md` | 예 | 아니요 | 설치자에게는 동작하지 않음 |

설치본은 약 42 MB입니다. 대부분 aws-ppt-skills의 템플릿과 폰트(약 22 MB, 이 가운데 남겨 두고 더는 읽지 않는 2026 템플릿 파일 둘이 약 10 MB), aws-diagram-design과 aws-diagram의 아이콘과 폰트(약 14 MB)입니다.

## 주요 설계 결정
- **플러그인 하나, 이름 공간 하나** — 네 플러그인을 합쳐 skill 사이의 호출이 설치본 하나 안에서 풀리게 했습니다([ADR-002](decisions/ADR-002-merge-four-plugins-into-one.md)).
- **보고서 skill 하나, 보고서 유형 둘** — 벤치마크와 PoC 보고서가 변환기, description, 검사 프로필 전환을 함께 씁니다. npm 패키지는 전역에 두고 `report.mjs`가 직접 찾습니다([ADR-003](decisions/ADR-003-one-report-skill-global-npm.md)).
- **고정 템플릿으로 만드는 HTML 보고서** — html-report는 `assets/template.html`을 복사해 내용만 채웁니다. 디자인 규격, 템플릿, 검사기가 같은 값을 갖고, 한국어와 영어는 한 파일 안의 요소 짝입니다([ADR-004](decisions/ADR-004-html-report-template-fill.md)).
- **조각 파일로 빌드하는 블로그 글** — techblogs는 `meta.json`과 언어별 본문 조각을 쓰고 `build_post.py`가 skill의 템플릿에 채웁니다. 이 템플릿은 블로그의 report 레이아웃이 의존하는 이름을 유지해야 하므로 html-report와 공유하지 않습니다([ADR-005](decisions/ADR-005-techblogs-personal-blog-workflow.md)).
- **글을 쓰지 않은 에이전트가 검수** — techblogs는 `references/final-review.md`의 지시서를 읽는 general-purpose 에이전트를 새로 호출합니다. `final_review.py`가 근거로 적은 인용을 파일에서 모두 찾고 판정을 계산하며, `place_post.py`는 검수를 통과한 페이지만 배치합니다. 플러그인 루트에는 `agents/`를 두지 않습니다([ADR-015](decisions/ADR-015-techblogs-final-review-by-a-new-agent.md)).
- **인포그래픽 내용을 편집 가능한 덱으로 다시 만들기** — aws-infographic은 내용을 aws-ppt-skills에 넘겨 섹션마다 텍스트 상자, 도형, 표, 차트, 아이콘 PNG로 다시 만듭니다. 인포그래픽 그림은 슬라이드에 넣지 않고, 그림이 들어간 덱은 `check_editable.py`가 거부합니다([ADR-006](decisions/ADR-006-infographic-editable-deck.md)).
- **인포그래픽을 같은 배치의 PowerPoint로** — `pptkit.py`는 그리기 호출을 기록하는 `Doc`으로 장 모듈을 한 번 더 실행하고, 호출 하나를 같은 자리의 PowerPoint 개체 하나로 씁니다. 장 하나가 슬라이드 한 장입니다. SVG를 변환하거나 그림을 붙이지 않으며, 장이 그리기 메서드 밖에서 넣은 SVG는 목록으로 알리고 종료 코드 3을 냅니다([ADR-013](decisions/ADR-013-infographic-same-layout-powerpoint.md)).
- **덱의 다이어그램은 도형으로 그리기** — aws-ppt-skills 덱의 다이어그램은 그룹 사각형, 글자를 품은 노드 도형, 화살표 구간마다 선 하나, AWS 아이콘마다 PNG 한 개로 만듭니다. `references/diagrams.md`의 helper를 씁니다. 다이어그램을 PNG나 SVG 그림으로 넣지 않고, 다이어그램 skill에서는 아이콘 이름과 형태 선택만 가져옵니다. 아이콘도 사용자가 준 사진도 아닌 그림은 `check_deck.py`가 ERROR로 알립니다([ADR-012](decisions/ADR-012-deck-diagrams-drawn-from-shapes.md)).
- **그리는 skill이 함께 쓰는 아이콘 번들 하나** — `skills/aws-diagram/assets/icons.json`에 공식 AWS 아이콘과 AgentCore 아이콘, 그리고 AWS 서비스가 아닌 것을 그리는 픽토그램과 주제별 아이콘이 어두운 배경용 흰색 세트와 함께 들어 있습니다. aws-diagram, aws-diagram-design, aws-infographic, aws-ppt-skills가 `find_icon.py`, `embed.py`, `infokit.py`, `icon_png.py`로 같은 파일을 읽습니다. `build_bundle.py`는 더하기만 하고, 픽토그램의 선 굵기는 번들이 아니라 결과물에서 정합니다([ADR-014](decisions/ADR-014-one-icon-bundle-holds-every-set.md)).
- **완성한 덱을 변환해 만드는 HTML 덱** — aws-ppt-skills는 출력 형식(PPT, HTML, 둘 다)을 먼저 묻습니다. HTML 덱은 따로 작성하지 않습니다. `deck_to_html.py`가 최종 `.pptx`를 읽어 한 파일짜리 페이지를 만듭니다. 슬라이드 내용은 HTML과 SVG로, 템플릿의 배경과 로고는 LibreOffice가 그린 그림으로 들어가고, 글꼴은 쓰인 글자만 포함하며, 노트는 발표자 보기에 나옵니다([ADR-007](decisions/ADR-007-html-deck-converted-from-pptx.md)).
- **가져온 skill은 pull request로 동기화** — `ui-deslop`과 `eng-deslop`은 heydamir/unslop과 blader/humanizer를 고정한 커밋에서 복사한 것입니다. `scripts/upstream-skills.json`이 원본, 커밋, 파일별 해시를 기록하고, `sync_upstream_skills.py`가 폴더를 쓰면서 `name`과 `description`만 바꿉니다. 주간 워크플로는 원본이 바뀌면 pull request를 열 뿐 병합하거나 릴리스하지 않습니다([ADR-008](decisions/ADR-008-vendored-skills-synced-by-pull-request.md)).
- **aws-diagram-design은 변환 규칙으로 원본에서 다시 만듦** — 이 skill은 cathrynlavery/diagram-design의 AWS 판입니다. `scripts/upstream/aws-diagram-design/recipe.json`이 AWS 판에서 바꾸는 내용(토큰 치환, 원본 문장을 기준으로 한 편집, AWS 판의 파일)을 적고, `sync_upstream_skills.py`가 이 규칙으로 skill과 command 5개를 원본에서 다시 만듭니다. 변환 규칙이 다루지 않는 변경은 쓰기 전에 거부합니다. 두 번째 워크플로가 2주에 한 번 실행되어 pull request나 issue를 엽니다([ADR-009](decisions/ADR-009-derived-skill-rebuilt-by-recipe.md)).
- **손으로 따라가는 원본은 skill을 고칠 때 함께 확인** — kor-deslop(humanize-korean), aws-blog-skills의 사전 점검(blog-precheck-plugin), 덱과 페이지가 피하는 디자인 세 가지(impeccable.style의 슬롭 목록)는 동기화 스크립트가 복사하지 않는 원본을 따릅니다. `scripts/reference-sources.json`이 마지막으로 읽은 커밋이나 날짜를 기록하고, `scripts/check_reference_sources.py`가 원본이 바뀌었는지 알립니다(`git ls-remote`만 실행). 이런 skill을 고치는 작업은 바뀐 내용을 읽는 데서 시작합니다(2026-12-08 사용자 규칙, [런북 8번](runbooks/sync-upstream-skills.md)). 작성자가 정한 규칙이 원본과 다르면 작성자의 규칙을 유지하고 그 차이를 적어 둡니다.
- **블로그 사전 점검은 aws-blog-skills 안에 두고 게이트는 스크립트가 판정** — 여섯 기준, 최저선, 리포트 형식은 comeddy/blog-precheck-plugin(MIT)을 따르고, 측정은 이 skill의 검사 스크립트로 합니다. `check_gate.py`가 판정을 다시 계산하고, `md_to_wordpress.py`가 WordPress 형식을 만들며, `package_blog.sh`는 통과한 게이트 리포트가 없으면 zip을 만들지 않습니다([ADR-010](decisions/ADR-010-blog-precheck-adapted-into-aws-blog-skills.md)).
- **워크숍 skill은 가져와서 이 저장소에서 관리** — hands-on-workshop은 글쓴이의 my-workshop 플러그인에 새 이름을 붙인 것입니다. 글쓴이의 다른 skill처럼 이 저장소에서 수정합니다. 리더의 식별자는 이전 이름을 유지해서 이미 만든 교재가 계속 동작합니다([ADR-011](decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md)).
- **옆 skill 기준 상대 경로** — 다른 skill의 파일은 `../<skill>/...`로 찾고, 플러그인 캐시 glob은 대비책으로만 씁니다([ADR-002](decisions/ADR-002-merge-four-plugins-into-one.md)).
- **의존 프로그램은 `setup`으로** — 스크립트 하나가 모든 외부 프로그램과 폰트를 점검하고 설치하며, sudo는 요청할 때만 씁니다([런북](runbooks/setup-dependencies.md)).
- **aws-blog-skills는 Claude Code 대상** — `${CLAUDE_SKILL_DIR}` 경로, 작업 폴더, 조립한 번들 검사([ADR-001](decisions/ADR-001-claude-code-skill-conventions.md)).
- **기계적 규칙은 스크립트로** — 금지어, 구조, URL, 다이어그램 기하, 덱 lint는 종료 코드가 있는 스크립트로 두고, 모델은 판단만 맡습니다.

## 운영
- 릴리스: [docs/runbooks/release-plugin.md](runbooks/release-plugin.md)
- 사용자 의존 프로그램: [docs/runbooks/setup-dependencies.md](runbooks/setup-dependencies.md)
- 가져온 skill 동기화: [docs/runbooks/sync-upstream-skills.md](runbooks/sync-upstream-skills.md)
- 온보딩: [docs/onboarding.md](onboarding.md)
