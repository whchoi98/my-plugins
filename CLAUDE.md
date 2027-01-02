# Project Context

## Overview
`my-plugins` 1.28.0 is one Claude Code plugin that bundles five earlier plugins by WooHyung Choi:
aws-blog-skills (AWS Korea Tech Blog drafts), aws-diagrams (AWS architecture and structure diagrams),
kor-writing (Korean AI-tell removal), aws-deck (AWS PowerPoint decks) and aws-reports (benchmark and PoC
reports as MS Word + HTML), plus the new html-report skill (common-design bilingual HTML reports), the new
techblogs skill (posts for the author's personal tech blog) and the new aws-infographic skill (fact-checked
infographics, a PowerPoint of the same layout and an editable deck of the same content), and two skills vendored from other authors' repositories:
ui-deslop (heydamir/unslop, AI slop in UI) and eng-deslop (blader/humanizer, AI slop in English text). aws-diagram-design
is the AWS edition of cathrynlavery/diagram-design, rebuilt from that repository by a recipe. hands-on-workshop
(workshop handbooks written from a real repository and built into an offline reader) is the author's my-workshop
plugin under a new name. It ships fifteen
skills, five slash commands, and Python, Bash and Node.js scripts that Claude runs on the user's machine. The `setup`
skill checks and installs the external tools and fonts the other skills need.

The repo root **is** the shipped plugin and its marketplace (`.claude-plugin/marketplace.json`,
`"source": "./"`). Users install it as `my-plugins@my-plugins` and invoke `/my-plugins:<skill>`.
Public repo `github.com/whchoi98/my-plugins`, MIT (bundled third-party files keep their own terms, `NOTICE.md`).

## Tech Stack
- **Content** — Markdown skills (`skills/<name>/SKILL.md`) with on-demand references, templates and assets
- **Shipped scripts** — Python 3 (blog lint, structure, URL, diagram generation, pre-check metrics and report check, WordPress HTML conversion; icon lookup and embedding;
  diagram self-checks; python-pptx template tools and the deck-to-HTML converter; HTML report checks and image embedding; personal blog post import,
  build, check, review screen, final review and placement; infographic SVG builder, render QA, the same-layout PowerPoint writer and the editable-deck check), Playwright for Python (`uv run --no-project --with playwright`),
  Node.js + pptxgenjs v4 (deck builds), Node.js + docx 9 + marked 18 (report builds, `report.mjs`),
  Bash (`package_blog.sh`, `install_fonts.sh`, `setup.sh`), the ES modules of ui-deslop (Node Playwright and ffmpeg,
  both optional and left to the user); the course generator, the reader build (Node.js 24 with unified, remark and
  rehype, installed in each workshop folder by `npm ci`) and the handbook packager of hands-on-workshop
- **Render QA tools** — LibreOffice `soffice`, Poppler `pdftoppm`/`pdftotext`, `rsvg-convert` or cairosvg
- **Packaging** — Claude Code plugin manifests (`.claude-plugin/plugin.json`, `marketplace.json`), JSON
- **Harness** — Bash 5 hooks and tests, `jq` 1.7, Python 3; `scripts/sync_upstream_skills.py` and two GitHub Actions
  workflows keep the vendored skills (weekly) and aws-diagram-design (every second week) in step with their sources;
  `scripts/check_reference_sources.py` tells when a source that a skill follows by hand has moved
- **Tooling** — Claude Code CLI (`claude plugin validate|details|marketplace|update`), git, GitHub

## Project Structure
```
.claude-plugin/   - plugin.json (name, version) + marketplace.json (source ./)        [ships, loaded]
skills/           - Shipped skills; module doc skills/CLAUDE.md                        [ships, loaded]
  aws-blog-skills/  aws-diagram/  aws-diagram-design/  kor-deslop/
  aws-ppt-skills/  consulting-ppt-white-ppt/  pptx-template-fill/  aws-reports/  html-report/  techblogs/
  aws-infographic/  hands-on-workshop/  ui-deslop/  eng-deslop/  setup/
commands/         - export-diagram, import-drawio, import-excalidraw, import-mermaid, import-plantuml
                    (aws-diagram-design; written by the sync from the source's commands)  [ships, loaded]
third_party/      - upstream licenses and notices                                        [ships, inert]
.github/          - workflows/sync-upstream-skills.yml (weekly, vendored skills) and
                    sync-aws-diagram-design.yml (every second week)                      [ships, inert]
LICENSE, NOTICE.md, README.md, CHANGELOG.md                                              [ships, inert]
.mcp.json         - Must stay empty: it is also the plugin's MCP config                  [ships, loaded]
.claude/          - Dev harness: settings, hooks, project skills, commands, agents       [ships, inert]
docs/             - architecture, onboarding, ADRs, runbooks, reference/; docs/diagrams/ [ships, inert]
scripts/          - setup.sh, install-hooks.sh, sync_upstream_skills.py + upstream-skills.json (vendored and derived
                    skills); check_reference_sources.py + reference-sources.json (sources followed by hand);
                    scripts/upstream/aws-diagram-design/ (recipe.json and blocks/ of the AWS edition);
                    scripts/diagrams/ (diagram repo gates, fixtures)
tests/            - run-all.sh, hooks/, structure/, fixtures/; module doc tests/CLAUDE.md
```
"Ships" means it is copied into every installer's plugin cache. "Loaded" means Claude Code reads it as
a plugin component there. Everything under `.claude/` is only active when this repo is the working directory.

## Conventions
- **Plugin components at the root are limited to `commands/`** (five Markdown prompts of aws-diagram-design, written by the sync).
  Never add `hooks/`, `agents/`, `settings.json`, `bin/`, or entries in `.mcp.json`; they would run for every
  user. Dev-only tooling goes under `.claude/`. `tests/structure` enforces this.
- **One namespace**: skills call each other as `my-plugins:<skill>` (Skill tool) or `/my-plugins:<name>`.
  Old names (`aws-diagrams:`, `kor-writing:`, `aws-deck@`, `whchoi:`, `/aws-diagram-design:`, bare
  `/aws-diagram`) must not come back; tests reject them.
- **Any change under `skills/` or `commands/` is a release**: installed copies update only when
  `.claude-plugin/plugin.json` `version` changes. Bump it, update the README badge and add a bilingual
  CHANGELOG entry (`docs/runbooks/release-plugin.md`). Users then need both
  `claude plugin marketplace update my-plugins` and `claude plugin update my-plugins@my-plugins`.
- **Skill paths**: a SKILL.md calls its scripts through `${CLAUDE_SKILL_DIR}` (aws-blog-skills, setup) or the
  `SKILL_DIR` / `<skill-dir>` the skill defines from "Base directory for this skill". Nothing is written into a
  skill folder, which is the plugin cache. A skill reaches another skill's files only by a path relative to
  its own folder (`../aws-diagram-design/assets`), never by a cache glob alone.
- **Diagram assets**: `skills/aws-blog-skills/scripts/diagram_lib.py` `find_assets()` order is
  `AWS_DIAGRAM_ASSETS` → `.aws-diagram-assets` next to the file → sibling skill → plugin caches (numeric
  version order) → synced copies → claude.ai container paths. Keep the pointer step in SKILL.md when the
  work-folder copy step changes.
- **Dependencies go through `setup`**: a new external tool or font is added to `skills/setup/scripts/setup.sh`
  (check and install), `skills/setup/SKILL.md` and the README in both languages. `setup.sh` never runs sudo
  without `--sudo`, and then only `sudo -n`.
- **Per-skill rules carried over from the source repos**:
  - aws-blog-skills: confirmed rules are appended to references with `(YYYY-MM-DD 확정)`; a term added to
    `style.md` or `humanize-checklist.md` is mirrored in `scripts/lint_prose.py`; the AI-slop rules of the
    author's writing rules live in the `AI 슬롭` section of `style.md` and in `lint_prose.py` together (2026-11-29:
    an emoji is a HARD finding outside tables and code blocks; an arrow in a sentence, a comma right after a
    connective ending, hype words and stock openings and closings are counts that never change the exit code);
    the author bio is verbatim in
    `references/structure.md` and `assets/templates/blog-template.md`; keep the description trigger phrases.
    The voice and tone of a draft follow `references/voice.md` (user request of 2026-12-07): it was measured from one
    published post the user named, and SKILL.md steps 2 and 3, `style.md`, `structure.md`, `humanize-checklist.md` and
    `exemplars.md` point at it. Where that post differs from a rule of the skill the rule wins, and the last table of
    `voice.md` lists each such habit; its example sentences break no HARD rule. Bold is the first sentence of a
    paragraph or the label of a list item, never a word inside a sentence: `lint_prose.py` counts only the latter
    (J-1) and measures a bold lead sentence apart from the sentence after it. Three decisions of the user after the
    baseline was tried on a real draft (2026-12-07): the closing sentence of 마치며 does not address the reader (no
    "여러분의" in `structure.md` and `blog-template.md`); a recommendation in an existing draft becomes the plain
    present only when the user asks for the voice, and every changed sentence is reported (the 서법 보존 guard of
    `humanize-checklist.md`, SKILL.md step 3); a confirmed form of `style.md` wins over lower case in mid-sentence.
    The pre-check (step 6) is one rule in three places: the criteria and minimums of `references/precheck.md` equal
    `CRITERIA` and `PASS_TOTAL` in `scripts/check_gate.py`, and the example report in `precheck.md` is one the checker
    accepts. `scripts/package_blog.sh` writes no zip without a gate report it accepts (`--no-gate` only when the user
    asked), and ends its output with the score table (`scores:`) that the last response of a session shows without
    being asked (user rule of 2026-11-25; SKILL.md steps 6 and 7 and `precheck.md` say so together). The markup `scripts/md_to_wordpress.py` writes is the one `references/publishing.md` shows; the converter
    uploads nothing and escapes raw HTML. The criteria, the report layout and the measures follow
    comeddy/blog-precheck-plugin (MIT, `third_party/LICENSE-blog-precheck`), so keep the report's names and verdict words.
  - kor-deslop: the pattern count (98) comes from `references/patterns.md` and is the same in `skills/CLAUDE.md`, this file
    and the README in both languages. The patterns and `references/lexicon.md` (197 words in two tables: fixed at the
    first use, or only under a condition) are a hand-made digest of humanize-korean (epoko77-ai/im-not-ai) that no
    sync copies: `scripts/reference-sources.json` records the commit that was last read (main `2b38e63`, 2026-12-16;
    the last release is v2.5.4), and SKILL.md, `third_party/NOTICE-kor-deslop.md` and `humanize-checklist.md`, which
    quotes some rows, change with a row. Five differences from the source are kept on purpose and written in the
    source note of SKILL.md: D-8, D-9, D-10 and K are the author's own rows, so the source's D-8 to D-14 are D-11 to
    D-17 here; A-1 and A-10 keep the author's rule where the source now leaves the phrase; A-17 is not carried over;
    C-11 removes every comma right after a connective ending where the source now acts only at four or more per
    1,000 characters and removes about half; 레이어 (WEB-010 of the word list) stays for a level of an architecture
    where the source swaps a repeated one for 측면 or 층. Self-check 2 of SKILL.md and `humanize-checklist.md` carry
    the source's bound for a short text (150 characters or fewer: 55% and 75%, back to 30% and 50% at 400).
    A word rule of the author is one statement in six places that change together: a row of D-8, D-9 or D-10 with the
    content-anchor line of SKILL.md, the table "금지어와 대체 표현" of aws-blog-skills `style.md` and its SKILL.md,
    `HARD` or `HARD_RE` of `lint_prose.py`, and for techblogs `WORDING` of `check_post.py` (the same regular
    expression), `design-spec.md` and SKILL.md step 3. The skills' own text follows the rule
    (`tests/structure/test-integration.sh`). D-10 (user rule of 2026-12-08) is the figurative verbs and adverbs put on
    things and abstract ideas: 갈린다, 가르는, 조용히, 무너지다, 터지다, 짚다, 닫힌다 said of a text or a discussion,
    점유한다, 배선한다.
    The second batch of the same day adds eight verbs to D-10 (뜨다, 띄우다, 깨지다, 닿다, 잡히다, 담다, 지키다, and
    그리다 said of a figure) and four words to D-9 (한 벌, 넣다 said of a value or a setting, ~라야, ~하는 편이
    좋습니다), each with the look-alikes it leaves alone. Its hints end with `(2026-12-08 확정, 둘째 묶음)` and the
    sentences of the first batch stay as they are, so a later batch gets a marker of its own. Where the word list
    differs (X-16 writes "~하면 좋다"), the row of the author is followed and says so.
    The corrections of 2026-12-15 (레이어 for a level of an architecture, 선택하다 for deciding a technical option,
    참조 문서의 값 where the values of documents are compared) are context corrections and no word rule: 층, 고르다
    and 끼리 are ordinary Korean, so nothing is HARD, the six places do not apply and the skills' own text is not
    renamed. `CONTEXT_WORDING` and `context_hints()` of `lint_prose.py` print a `[검토]` line for the object and
    the predicate together (the exit code and `hard_findings` stay; code, quotations, block quotes and URLs are
    skipped), techblogs `check_post.py` gives the same hints for table cells and captions as a `표현 검토` WARN,
    the examples are the table "문맥에 따라 달라지는 교정 예" of kor-deslop `patterns.md` and the bullets of
    "출처 서술" in `style.md`, and SKILL.md of the five skills that run the lint says how such a line is handled.
    The correction of 2026-12-18 (SQL 문 for 문장 said of an SQL statement) is a fourth pattern of the same kind
    with a hint of its own: 문장 is read only right after SQL, 쿼리 or a statement keyword, or as what is run,
    committed or rolled back, and a sentence of prose (첫 문장, 긴 문장을 나눈다) is left alone.
    The corrections of 2026-12-26 are of both kinds. 이득 (장점 or 이점) and 까닭 (이유) are a word rule: row D-9, the
    six places, the hint `(2026-12-26 확정)`. 모은 이력 (수집한), 관리할 사람은 많지 (인력), 네 리전 (4개 리전) and 남은 질문
    (남은 과제) are context corrections with one pattern and one hint each, which read only the shape of the corrected
    sentences. ~므로 is an example in the two tables and no pattern: the author changed two of them and kept twelve.
    A post about a website the author runs links the website and its repository in the first and the last chapter and
    carries the figure of its structure screen (techblogs SKILL.md steps 2 and 4); a post about anything else has neither.
    A paragraph holds four sentences at most (user rule of 2026-12-08): K-10 and the bound in E-3 of `patterns.md`,
    the 문장 원칙 bullet of `style.md` and a soft finding of `lint_prose.py` (`PARA_MAX`), and for techblogs
    `PARA_MAX` of `check_post.py` (a WARN on a new post), `writing-rules.md`, `design-spec.md` and SKILL.md step 2.
    A split removes, merges and reorders nothing; a list item, a table cell, a quotation, a caption and the summary
    paragraph of a post (`thesis`, one element of the template) are not counted.
  - aws-ppt-skills: slides keep the template's background, logo and footer; no `·` or `—`. The template is one file,
    `assets/templates/AWS-PPT-Template-2027.pptx`, whose dark and light slide masters are the black and the white
    theme (user request of 2026-12-07). `apply_template.py` takes the master by its color map (`THEMES`) and a layout
    by either of its names (`LAYOUTS`); the template shows no page number, so a deck carries none. What rests on the
    template changes together: `TEMPLATE`, `THEMES` and `LAYOUTS` of `apply_template.py`, the `bg` of both palettes,
    the layout table and "What the layouts already contain" of SKILL.md, and the coordinates of `addCoverSlide()`,
    `addSectionDivider()` and `addClosingSlide()`, which stay clear of the logo box, the corner art and the
    template's own text. The body font stays `NanumSquareOTF Bold`; the template does not embed it. The two template files of 2026
    stay in the folder, unread (user decision of 2026-12-07): no script and no text of the skill names them. The HTML
    deck is only ever converted from the finished `.pptx` (`scripts/deck_to_html.py`); a key or a control of the page
    goes into `assets/html/deck.js`, the key table of `references/html-deck.md` and `scripts/preview_html_deck.py`
    together, and the output format (PPT, HTML or both) stays the first question of the Workflow. A diagram is
    drawn from shapes, lines and `icon:` PNG pictures and never placed as a PNG or SVG picture
    ([ADR-012](docs/decisions/ADR-012-deck-diagrams-drawn-from-shapes.md)): the rule lives in SKILL.md ("Charts and
    Diagrams"), `references/diagrams.md` (the helper block and the group table must agree) and
    `scripts/check_deck.py` together; `addPhoto()` is only for a picture the user supplied; `svg_to_png.py` and the
    `svg:` step of `apply_template.py` stay until a major version and are not used by a new deck.
    A deck and a page carry none of three design tells (user rule of 2026-12-08): an accent bar along an edge of a
    card, a row or a box or beside a title (side accent bar), a card with a thick colored border on one side only
    (side-tab card), and a label in a capsule (pill badge). For a deck the rule is SKILL.md (the rules, the cover
    eyebrow as plain text, `addAgendaSlide()` and `addDefBox()` without a bar, the QA checklist and the forbidden
    list) and `design_tells()` of `scripts/check_deck.py` together, which reports each as an ERROR; a data bar is
    named `data:<label>` and a number in a circle is not a badge. `consulting-ppt-white-ppt` states the same rule
    (HARD RULE 9, `header()` without the bar beside the title) and `../aws-infographic/references/ppt-deck.md` its
    row on chips. Controls of a page (the bar and buttons of the HTML deck, a language or theme switch, the menu of a
    post) are not badges and keep their shape. A box of an infographic carries no side accent bar either (user
    request of 2026-12-08, see aws-infographic below); a tag of a figure is not covered.
    A list of a deck is a PowerPoint numbered list with one item per paragraph and one line per item, and every
    Agenda row and every card of a card grid carries an icon (user rules of 2026-12-13). The rule is SKILL.md (the
    three rule lines of "Core Constraints", `numbered()`, `lineW()`, `fitList()`, `wantIcon()`, `addCardGrid()` and
    `add2Col()` of the helper block, the table of icon places, QA item 24 and the forbidden list), `list_tells()` of
    `scripts/check_deck.py` (a bulleted list, a typed marker and an item that wraps, each a WARN; an item that is
    too wide only with the space LibreOffice adds beside Hangul has a WARN of its own),
    `normalize_bullets()` of `apply_template.py` (the number in the color and font of its text) and `auto_number()`
    of `deck_to_html.py` together. The advance widths in `lineW()` and in `_line_em()` of `check_deck.py` are one
    set of numbers (`ASCII_W`, Hangul 0.91 em, 0.25 em where Hangul meets a Latin letter, a digit or a mark), measured
    in the font files and in a LibreOffice PDF. `addSteps()` of `../aws-infographic/references/ppt-deck.md` takes the icon of a numbered row.
    A code block of a page made from an HTML template is a macOS terminal window with a copy button (user rule of
    2026-12-11): a title bar with the three window buttons (red, yellow, green; drawn by CSS, so the markup holds
    none), the language name and the copy button, and the code below it. The window is the same dark window in the
    light and the dark theme and turns light when printed. The rule holds for html-report (`div.snippet`), techblogs
    (`div.snippet`, markup unchanged, so a post already published takes the look when it is rebuilt) and the HTML file
    of aws-reports (`div.br-term`, written by `report.mjs`; the Word file keeps its gray box). The three skills use
    one set of values (window `#181d25`, text `#edf1f7`, buttons `#ff5f57`, `#febc2e`, `#28c840`); the window has no
    wide shadow, blinking cursor or moving dot. A `<pre>` outside the window is an ERROR of each checker. The reader
    of hands-on-workshop already draws a shell block as a terminal window and gives every block a copy button, and is
    left as it is; the HTML deck of aws-ppt-skills is converted from the `.pptx`, whose code is drawn by
    `addCodeBox()`, and is not covered.
  - aws-reports: a wording correction goes into `references/style-rules.md` and `scripts/style_terms.json`
    together (`"profiles": ["poc"]` for PoC-only terms); a layout rule goes into `report.mjs` `tableLayout()`
    and `check_report.py` together; example numbers come from each example's `make_charts.py`. `report.mjs`
    is ESM, so it finds the global npm packages itself (`NODE_PATH`, then `npm root -g`). AI slop is removed from
    the manuscript in SKILL.md step 7, before the build (user rule of 2026-11-29): the rules for a report,
    `../aws-blog-skills/scripts/lint_prose.py` with `hard_findings=0`, then `my-plugins:kor-deslop` check-only;
    measured values, success-criteria targets and verdict words stay as they are, and both example manuscripts are
    text the checker accepts. In the HTML file a code block is a terminal window with a copy button (user rule of
    2026-12-11): `code()`, the styles and the copy script of `report.mjs` (the script is written only for a page
    that has a code block), `references/markdown-spec.md` and `check_html()` of `check_report.py` together.
  - html-report: a design rule goes into `references/design-spec.md`, `assets/template.html` and
    `scripts/check_html.py` together; a report keeps the template's `<style>` and `<script>`; Korean and English
    are element pairs (`lang="ko"`, then the same tag with `lang="en"`). AI slop is removed from the text in
    SKILL.md step 5, before the page is bundled (user rule of 2026-11-29): `check_html.py --dump-ko` on the page,
    `lint_prose.py` with `hard_findings=0`, `my-plugins:kor-deslop` check-only and `my-plugins:eng-deslop` for the
    English side; `my-plugins:ui-deslop` is not used, because the template fixes the screen. A status is bold text
    in its color (`.pill`, the class name kept for pages already written), with no capsule and no fill, and a callout
    or a card has one hairline border all around, never a bar or a thick border on one side (user rule of
    2026-12-08; `design-spec.md`, the template and `CSS_RULES` of `check_html.py` together). Code and commands go
    into the code block `div.snippet`, a terminal window with a copy button (user rule of 2026-12-11): the markup
    and the value table of `design-spec.md`, the styles and the copy script of the template, three `CSS_RULES` and
    two ERRORs of `check_html.py` (a `<pre>` outside the window, a window without its language name, copy button or
    `pre > code`) together; `--dump-ko` leaves the title bar out.
  - techblogs: a design rule goes into `references/design-spec.md`, `assets/template.html` and
    `scripts/check_post.py` together; a report keeps the template's `<style>` and `<script>`; the page body is
    built from the fragment files in the work folder (`meta.json`, `ko.body.html`, `en.body.html`). A new post
    opens with the background paragraph (one or two sentences on the background of the topic or why it is needed):
    the rule lives in `references/storylines.md` (one `배경 문단` line per storyline, which `scripts/new_post.py`
    reads), SKILL.md step 2, `references/design-spec.md` and the WARN of `scripts/check_post.py` together.
    A new post opens with the meaning or the insight of its content, not with test results (user rule of
    2026-11-28): the opening is the summary paragraph and key points of the head and the first section, and each
    of its places holds two measured values at most. The rule lives in `references/storylines.md` (the `서두`
    section and one `서두의 의미` line per storyline, which `scripts/new_post.py` reads), SKILL.md steps 0, 2, 3 and 5, `references/design-spec.md` and the WARN of
    `scripts/check_post.py` (`OPEN_MAX`, `MEASURE`) together; the two example paragraphs of the `서두` section
    are what the checker says they are.
    A new post is developed for a reader who sees the topic for the first time (user rule of 2026-12-19): the
    summary paragraph is an introduction, an insight and a conclusion (since 2027-01-02 in one paragraph of up to
    four sentences; a blank line in `thesis` of `meta.json` still builds, `scripts/build_post.py` joins the parts
    with `THESIS_BREAK` inside the one `p.thesis`), the key points are findings it does not state, and a chapter after the first goes reason,
    explanation of terms, result as a small table, cause, judgement, with the full table in a folding box. What
    each part holds depends on the storyline and on what the chapter is about, and a part the material lacks is
    left out: no frame is filled for its own sake. The rule lives in `references/storylines.md` (the `전개`
    section: one row per storyline for the three parts, one row per kind of chapter), SKILL.md steps 0, 2, 3, 5
    and 7 with the follow-up for a post from before the rule, `references/writing-rules.md`,
    `references/design-spec.md`, the line `scripts/new_post.py` prints and the WARNs of `scripts/check_post.py`
    (`THESIS_PARAS`, `PARA_MAX`, a key point that repeats a measured value of the summary paragraph) together.
    Facts, values and conditions never change with the development; what leaves the main layer moves into a
    folding box.
    A new post keeps the reader to the end (user rule of 2027-01-02): a short opening (one summary paragraph, up to
    three key points, a first section that does not explain the summary again), one example for the whole post, a
    chapter that starts from the result of the one before it, one or two folding boxes per chapter, 6 to 7 minutes
    as the target (an INFO line; 10 minutes stays the limit, and accuracy is never cut for it), and at the end two
    or three posts of this blog to read next with the reason (`related` of `meta.json`) and the parts of a series
    (`series`). On the page the contents follow the reader on the right. The rule lives in SKILL.md steps 0, 2, 3, 5
    and 7 with the follow-up for a post from before the rule, `references/storylines.md`,
    `references/writing-rules.md`, `references/design-spec.md`, `assets/template.html`, `scripts/build_post.py`
    (`NEXT_MAX`, `series_part`, `related_part`, `rail: true` in the front matter), the lines `scripts/new_post.py`
    prints and `scripts/check_post.py` (`TARGET_MINUTES`, `FACTS_MAX`, `FOLD_MAX`, `onward`) together.
    The blog's `_layouts/report.html` paints those contents outside the report's iframe and uses names of the
    template: `.rail-box`, `readingState`, `paintRail` and the address `?embed=rail`. Change a name in both
    repositories; `scripts/place_post.py` stops at a blog whose layout has no `page.rail`.
    A new post is written in two layers (user rule of 2026-12-05): the main layer, which is read without opening
    anything, holds a one-line finding under each chapter title after the first (`p.lede`), the table or figure that
    carries it and the verdict; commands, logs, full results and the detail of the method go into folding boxes
    (`details.more`, the title in `summary > span`), and nothing is deleted. The rule lives in
    `references/writing-rules.md` ("2층 구조"), SKILL.md steps 0, 2, 3 and 5, `references/storylines.md`,
    `references/design-spec.md` (the markup and the checks), `assets/template.html` (the styles),
    `scripts/new_post.py` (the place of the finding, the markup in the guide of the second section) and
    `scripts/check_post.py` (`FOLD`, `LEDE_SENTENCES`, `LEDE_MEASURES`, `LEDE_CHARS`) together.
    The main layer of a new post stays within a reading time of 10 minutes (detail goes into folding boxes first,
    then overlap is cut, then the post is split into a series): SKILL.md steps 0, 2 and 5, `references/storylines.md`,
    `references/design-spec.md`, `references/writing-rules.md`, the WARN of `scripts/check_post.py` (`MAX_MINUTES`) and
    the line `scripts/new_post.py` prints change together; `READ_CHARS_PER_MIN` is the same number in
    `scripts/build_post.py` and `scripts/check_post.py`, and both leave the folding boxes out of the count.
    Before the user is asked for a review, the built page is shown on a review screen (user rule of 2026-12-05):
    `scripts/review_post.py` writes `<work-dir>/review/`, keeps every version it showed and sets a revision next to the
    version before it, or next to the published post of the blog repository; `--serve` binds `127.0.0.1` only and
    prints the local address and the code-server proxy path. SKILL.md step 7, `references/publish.md` and the script
    change together, and every link of the screen stays relative.
    The last step before a post is placed is a final review by a new agent (user rule of 2026-12-31): the rules, the
    numbers and the test material against the evidence, the sources against what the post says, and errors
    ([ADR-015](docs/decisions/ADR-015-techblogs-final-review-by-a-new-agent.md)). SKILL.md step 6 starts one new
    `general-purpose` agent (no `fork`, no model named, no opinion about the post in the message; the plugin root
    stays without `agents/`) that reads `references/final-review.md` and fills in `report.json` of a round under
    `<work-dir>/final-review/NN/`. `scripts/final_review.py` makes the round (`--prepare`: every table, code box,
    figure, link and paragraph with a number gets an id) and checks the report: a quotation is looked up in its file,
    a calculation is computed again, the post is no evidence for itself, and the verdict comes from the findings and
    not from the report. `scripts/place_post.py` places only a page whose review passed and that did not change since;
    `--no-review` is for the user's explicit request. The table of the reference and `READINGS`, the result words and
    the form of the report change together with the script, and a passed review is no approval to commit or push.
    A new post follows the writing rules of `references/writing-rules.md` (user rules of 2026-11-29: sentences,
    structure, evidence, length, publishing). An analogy is a condition, no longer a step of every post (none in a
    `measure` post, no fixed lead-in sentence); a figure only for what a table or a list cannot show; one value in
    the summary and in one section; a `basis` line at the top (`meta.json` `basis`, put into the date row by
    `build_post.py`); and before publishing the post is set next to the three most recent posts of the blog
    (`check_post.py --blog` prints `INFO` rows and warns). `meta.json` names the one reader of a new post (`reader`,
    a sentence for the writer that `build_post.py` checks and never prints on the page), and `check_post.py` warns
    about a fixed lead-in sentence and about an analogy in a `measure` post (`ANALOGY_LEAD`, `ANALOGY`,
    `NO_ANALOGY`). A rule changes in `writing-rules.md`, the SKILL.md step
    that applies it, `references/storylines.md`, `references/design-spec.md` and the WARN of `check_post.py` together
    (`TITLE_NUM_MAX`, `RECENT`, `EMPHASIS`, and `BASIS_KO` equal to `BASIS` of `build_post.py`). No rule puts the same
    step or element into every post: that is what the rules of 2026-11-29 took out.
    A chapter number stands in front of the chapter title, inside the `h2`, in the font and size of the title
    (`<h2>1. 제목</h2>`), and no longer as a small number above it (user rule of 2026-12-06 for every post of the
    blog): `p.eyebrow` is gone from `assets/template.html`, `scripts/new_post.py` and `scripts/import_aws_post.py`
    write the number into the title, `scripts/build_post.py` stops on a `p.eyebrow`, and `scripts/check_post.py`
    (`CHAPTER_NO`) reports an eyebrow, numbers out of order and numbers that differ between the two languages as
    ERROR, and a new post whose first chapter is numbered or whose later chapters are not as WARN. The same rule is in
    SKILL.md steps 2 and 5, `references/design-spec.md` ("챕터") and `references/writing-rules.md`.
    A post written for this blog carries a notice under the date row of its head (user rule of 2026-12-06; a post
    republished from the AWS blog carries none): `NOTICE` of `scripts/build_post.py` (`span.wide.notice` in
    `div.meta-top`) and `NOTICE_KO` of `scripts/check_post.py` are the same sentence, the style is
    `.meta-top .notice` of the template, and SKILL.md step 0, `references/design-spec.md` ("머리의 고지") and
    `references/writing-rules.md` quote it. It is the one element a rule puts into every post written for the blog.
    A chapter title (`h2`) and a small title (`h3`) are a noun phrase, not a sentence (user rule of 2026-12-03 for
    every post of the blog, so it is the one writing rule that also holds for a republished post): no title that
    ends in a predicate or in a question, and the content of the chapter stays in the title. The rule lives in `references/writing-rules.md` ("챕터 제목과 작은 제목": the order of shortening and the
    pairs), `references/storylines.md` (the common rules, the first chapter, the `qa` opening), SKILL.md steps 2, 3
    and 5, `references/design-spec.md`, the WARN of `scripts/check_post.py` (`HEAD_SENTENCE`, `HEAD_NOUN`, Korean
    side only) and the line `scripts/new_post.py` prints together; every example title in those documents is what
    the checker says it is.
    A feature-test post (one feature, switched on and tested first-hand; `"kind": "feature"` in `meta.json`,
    `new_post.py --feature`) opens with a short introduction of the feature and one sentence on what it means and
    closes with a table of use cases in its last chapter (user rule of 2026-12-04). It is the one element that a rule
    puts into every post of a kind, so the chapters between the two are meant to differ: a storyline is chosen by what
    the reader wants to know about the topic, never because a tested post has numbers (`measure` only when the number
    is the answer), and a feature-test post by the topic of the feature (the table "주제에 따라 고르는 스토리라인").
    The rule lives in `references/storylines.md` (the section "기능 테스트 글", the question table with one row per
    storyline, the ninth storyline `scenario`), SKILL.md steps 0, 2, 3, 5, 7 and 8, `references/writing-rules.md`,
    `references/design-spec.md` (the `kind` key), `scripts/new_post.py` (the two guides), `scripts/build_post.py`
    (`KINDS`; `data-storyline` and `data-kind` on the basis line) and the WARNs of `scripts/check_post.py` (`FEATURE`,
    `USE_CASE`: no table with "사례" in a header of the last chapter; with `--blog`, the three most recent posts all
    with the storyline of this one) together. `check_post.py --recent <blog>` prints the three most recent posts before
    a storyline is chosen. The storyline keys are one list in `build_post.py` (`STORYLINES`), `storylines.md`,
    `design-spec.md` and SKILL.md.
    A status in a table is bold text in its color (`.pill`, no capsule and no fill) and a quotation has a soft fill
    and no bar on its left (user rule of 2026-12-08: no side accent bar, side-tab card or pill badge);
    `design-spec.md` and the template say so together, and the checker keeps a post on the template's `<style>`.
    The code box (`div.snippet`) is a terminal window with a copy button (user rule of 2026-12-11): SKILL.md step 2,
    the "코드 상자" section of `design-spec.md` with its value table, the styles of the template and the ERRORs of
    `check_post.py` (a `pre` outside the box, a box without its language name, copy button or `pre > code`)
    together. The rule holds for a republished post as well.
    A reference video is a part of its own right above the references, with the thumbnail and the link under the
    video's title, never a sentence in a chapter or a row of the references (user rule of 2026-12-15). The part is
    built, not written: `meta.json` `video` becomes the last chapter of both bodies in `scripts/build_post.py`
    (`video_meta`, `video_part`; the titles `VIDEO_TITLE`, the size `VIDEO_SIZE`), `scripts/video_thumb.py` gets the
    title, the channel name and the thumbnail (YouTube's oEmbed answer on `www.youtube.com` and `i.ytimg.com` only,
    no redirect to another host, nothing fetched with `--file` and `--title`) and prints the block, and
    `scripts/check_post.py` knows the part by its linked thumbnail (`video_links`) and does not count it as a
    chapter (`chapters`, which `scripts/review_post.py` uses too). SKILL.md (step 4 "참조 동영상", steps 5 and 7, the
    follow-up), `references/design-spec.md` (the `video` key, the section "참조 동영상", three text rules) and these
    scripts change together. The page embeds no player and no remote picture, and the template is unchanged.
  - aws-infographic: the code lives in `scripts/` and is copied into the work folder, never pasted into SKILL.md;
    the icon bundle lookup in `infokit.py` and the `.aws-icon-bundle` step in SKILL.md change together; the deck
    of an infographic holds text boxes, shapes, tables, charts and `icon:` PNG pictures only, so a rule about it
    goes into `references/ppt-deck.md`, `scripts/check_editable.py` and the aws-ppt-skills `addIcon()` and
    `check_deck.py` together (one `ICON_MAX_IN`). The PowerPoint of the same layout (SKILL.md step 8, user request of
    2026-12-05, [ADR-013](docs/decisions/ADR-013-infographic-same-layout-powerpoint.md)) is written by `scripts/pptkit.py`,
    which runs the page modules with a `Doc` that records the drawing calls: a drawing method added to `infokit.Doc`
    gets its recording method in `RecDoc` and its object in `render()` together, the file holds shapes, lines, text
    boxes and `icon:` PNG pictures only and passes `check_editable.py`, an element with no object is listed and
    never dropped silently (exit 3), and the `cp` line of SKILL.md step 7 carries `pptkit.py` into the work folder.
    The detailed architecture figure (user rule of 2026-12-06: a request with the wording "상세 아키텍처", also
    "상세 아키텍쳐" and "detailed architecture", gets a figure built like the method B figure of the Amazon Ergo
    post) is one statement in six places that change together: the description and the `상세 아키텍처 그림` section
    of SKILL.md, `references/detailed-architecture.md` (the elements of the figure and the helper that draws
    each), `assets/detail_arch_template.py` (stands alone on `infokit`, `T_KO` and `T_EN` with the same keys and
    list lengths, no accent bar, no environment identifier), techblogs SKILL.md step 4 with its follow-up bullet,
    and the routing line in the description and "When to use" of aws-diagram.
    A box (a card, a panel, a callout) carries no side accent bar (user request of 2026-12-08). The rule in step 5
    of SKILL.md, the issue and its fix in step 8, and `side_bars()` of `scripts/buildkit.py` (the `side-bar` issue
    of `lint()`) change together. A box is set apart by its border and a faint fill, emphasis is the title color, a
    tag or the border color, and a piece of a stacked bar is data and is left alone.
  - hands-on-workshop: the author's my-workshop plugin (whchoi98/my-workshop at `c88aad7`) under a new name, moved in
    and edited here, not vendored ([ADR-011](docs/decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md)). The reader's identifiers keep the earlier
    name (`my-workshop/v1` in `build.mjs` and `package_handbook.py`, the storage namespace in `theme.js`, the cache
    prefix in `pwa.mjs`, the package name `my-workshop-reader`, the default brand "My Workshop"): a change breaks
    handbooks already built, SKILL.md lists them, and the earlier name appears in no other file. `create_workshop.py`
    creates a course only in a new folder outside the skill folder; `npm ci` and the build run in that folder. The
    Node range (`>=24.18.1 <25`) is one value in the template's `package.json` and lock, `.nvmrc` (inside it), SKILL.md,
    the template's `README.md` and `AGENTS.md`, `check_workshop()` of `setup.sh` and the setup SKILL.md. A field of
    `course.json` goes into `references/reader.md` and `build.mjs` together. The skill ships no `agents/` folder, Codex
    manifest, `node_modules/`, `site/` or `.local/`. AI slop is removed from a course in SKILL.md step 4 (user rule of
    2026-11-29): the word and format rules, `../aws-blog-skills/scripts/lint_prose.py` on every chapter, reference
    document and card (`hard_findings=0`), then `my-plugins:kor-deslop` check-only (`my-plugins:eng-deslop` for English
    text, `my-plugins:ui-deslop` for a changed screen); code fences and `ai-prompt` blocks that were run stay as they
    are. The example course and the three writing templates are text the checker accepts, with titles written
    `# 00. 제목`. The reader shows a quotation and the no-script note in a box with a hairline border all around and
    marks the current chapter without a bar on its edge (user rule of 2026-12-08, `assets/reader.css` and
    `references/reader.md`).
  - aws-diagram: `assets/icons.json` is the one icon bundle of the plugin
    ([ADR-014](docs/decisions/ADR-014-one-icon-bundle-holds-every-set.md)): the official AWS and AgentCore icons, and
    the sets `pictogram`, `pictogram-dark`, `concept` and `concept-dark` for what is not an AWS service (user request
    of 2026-12-08). The rule "a service takes its official icon, what is not a service takes a pictogram or a concept
    icon" is one statement in five skills that change together: aws-diagram (SKILL.md, `references/diagram_guide.md`),
    aws-infographic (SKILL.md section 6, `references/ppt-deck.md`, `references/detailed-architecture.md`),
    aws-ppt-skills (SKILL.md "Pictograms and concept icons", `references/diagrams.md`), aws-diagram-design
    (`references/primitive-aws-icons.md`) and aws-blog-skills (`references/diagrams.md`). The bundle is written only
    by `scripts/build_bundle.py`, which reads it first and never changes or removes an icon outside the four kit
    sets; the kit folder is not in the repository. A `-dark` set holds white icons for a dark background and the
    names of a pair of sets are equal, so `infokit.icon_source()` picks the twin on the dark theme and a page or a
    deck writes one reference for both themes. Line width is set in the output (`embed.py --bold`,
    `icon_png.py --bold`, `infokit.line_bold()`), never in the bundle, and an official icon is never redrawn. The
    icons keep their own terms (`third_party/THIRD_PARTY_LICENSES-aws-diagrams.md`).
  - aws-diagram-design: the AWS edition of cathrynlavery/diagram-design (MIT), `"mode": "derived"` in
    `scripts/upstream-skills.json`. `sync_upstream_skills.py update` rebuilds it from the source by
    `scripts/upstream/aws-diagram-design/recipe.json`: literal replacements (AWS colors, Amazon Ember, plugin names),
    anchored edits that put the edition's blocks in, and a list of tokens that may not survive. A file that comes from
    the source, the five `commands/*.md` included, is never edited by hand: change the recipe or a block, then run
    `update --skill aws-diagram-design --pinned`. The edition's own files are the ones the recipe lists as `local`
    (`references/style-guide.md`, `references/primitive-aws-icons.md`, `assets/aws-icons/`, `assets/fonts/`,
    `scripts/aws_check.py`, `scripts/build_aws_icons.py`); `style-guide.md` keeps the roles and section headings of the
    source's style guide. The sync, the workflows and `tests/structure/test-aws-diagram-design.sh` run no script of the
    source: the scripts are copied byte for byte and read as text.
  - ui-deslop, eng-deslop: vendored from heydamir/unslop (CC BY 4.0) and blader/humanizer (MIT) and never edited by
    hand. `scripts/upstream-skills.json` holds the source, the pinned commit, a hash of every file and the `name` and
    `description` my-plugins gives the skill; `scripts/sync_upstream_skills.py update` writes the folders, `render`
    writes a description changed in the manifest, `verify` checks the copy. A file type that is new in a source goes
    into `allow_ext` only after the file was read, and a sync reaches `main` through a reviewed pull request.
- **Module docs**: never put `CLAUDE.md` inside `skills/<name>/`; that directory ships as the skill.
- **Docs**: user-facing docs are bilingual (English first, `<a id="english">` / `<a id="korean">`),
  Korean sections in 합니다체, skill text in 한다체, no emojis, Mermaid for diagrams.
- **Commits**: Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`). No `Co-Authored-By`
  (settings `attribution` is empty and the `commit-msg` hook strips it).

## Key Commands
```bash
bash scripts/setup.sh                     # dev: check tools, chmod hooks and scripts, install git hooks
bash skills/setup/scripts/setup.sh        # user deps: check; add "install" or "install --sudo"
python3 scripts/sync_upstream_skills.py check   # vendored and derived skills against their sources (exit 10: update); update [--pinned], render, verify
python3 scripts/check_reference_sources.py      # sources a skill follows by hand (scripts/reference-sources.json; exit 10: a source moved)
bash tests/run-all.sh                     # all harness tests
bash tests/run-all.sh structure           # structure and shipped-script tests
claude plugin validate .                  # manifest + skill validation (ICON_MISSING warning is expected)
claude --plugin-dir . plugin details my-plugins   # token cost of the working tree, before installing
claude plugin details my-plugins@my-plugins   # components and always-on / on-invoke token cost (installed)
claude --plugin-dir .                     # session with this working tree loaded as a plugin
claude plugin marketplace update my-plugins && claude plugin update my-plugins@my-plugins
```

## Implementation References
<!-- AUTO-MANAGED:references -->
Layer-by-layer implementation guides in `docs/reference/`. See [INDEX](docs/reference/INDEX.md).
- [Security](docs/reference/security.md)
- [Agent · LLM](docs/reference/agent-llm.md)
<!-- /AUTO-MANAGED -->

---

## Auto-Sync Rules

Rules below are applied automatically after Plan mode exit and on major changes.

### Post-Plan Mode Actions
After exiting Plan mode (`/plan`), before starting implementation:

1. **Architecture decision made** -> Update `docs/architecture.md`
2. **Technical choice/trade-off made** -> Create `docs/decisions/ADR-NNN-title.md`
3. **New module added** -> Create `CLAUDE.md` in that module directory (not inside `skills/<name>/`)
4. **Operational procedure defined** -> Create runbook in `docs/runbooks/`
5. **Changes needed in this file** -> Update relevant sections above

### Change Sync Rules
- New skill under `skills/` -> Update `skills/CLAUDE.md`, README skill table (both languages), `docs/reference/agent-llm.md`
- New external tool or font -> Update `skills/setup/scripts/setup.sh`, `skills/setup/SKILL.md`, README (both languages)
- New or changed aws-blog-skills script -> Update its SKILL.md and `tests/structure/test-aws-blog-skills-scripts.sh`
- Changed `skills/aws-ppt-skills/scripts/deck_to_html.py`, `preview_html_deck.py` or `assets/html/` -> Run `bash tests/run-all.sh aws-ppt-skills` with the deck tools and a cached Playwright (the fixture deck is converted and opened in a browser there)
- Changed `skills/aws-infographic/assets/detail_arch_template.py` or `references/detailed-architecture.md` -> Keep the helper names of the reference and the template equal, both text sets of the same shape and the template free of environment identifiers, and run `bash tests/run-all.sh aws-infographic` with Pillow (the figure is rendered in both languages and themes there)
- Changed deck helper in `skills/aws-infographic/references/ppt-deck.md` or `addIcon()` -> Run `bash tests/run-all.sh aws-infographic` with the deck tools installed (the example deck is built there)
- Changed a list or icon helper of aws-ppt-skills (`numbered()`, `lineW()`, `fitList()`, `wantIcon()`, `addCardGrid()`, `add2Col()`, `addAgendaSlide()`) or `list_tells()` of `check_deck.py` -> Keep the advance widths of `lineW()` and of `_line_em()` equal, and run `bash tests/run-all.sh aws-ppt-skills` and `bash tests/run-all.sh aws-infographic` with the deck tools installed (the list deck is built on both themes there)
- Changed `skills/aws-ppt-skills/references/diagrams.md` (helper block, group table, example) or the picture rules of `check_deck.py` -> Run `bash tests/run-all.sh aws-ppt-skills` and `bash tests/run-all.sh aws-infographic` with the deck tools installed (the example of `diagrams.md` is built on both themes)
- Changed `skills/aws-ppt-skills/assets/templates/`, `TEMPLATE`, `THEMES` or `LAYOUTS` of `apply_template.py`, a palette `bg` or the cover, divider or closing helper -> Run `bash tests/run-all.sh aws-ppt-skills` and `bash tests/run-all.sh aws-infographic` with the deck tools installed (the template's masters, layouts and background are read and the fixture deck is built on both masters there), then render a deck of each theme and look at the cover, divider and closing slides
- Changed `skills/hands-on-workshop/assets/workshop-template/` or `scripts/create_workshop.py` -> Run `bash tests/run-all.sh hands-on-workshop` with Node 24 and the reader's packages in the npm cache (the example course is built and packaged there; without them that part is skipped)
- Changed `skills/aws-diagram/assets/icons.json` or `scripts/build_bundle.py` -> Write the bundle only with `build_bundle.py` (`--official`, or `--kit <folder>` with the kit), keep the set counts equal in aws-diagram SKILL.md, `references/diagram_guide.md`, `primitive-aws-icons.md`, the aws-ppt-skills SKILL.md, ADR-014 and the third-party notice, then run `bash tests/run-all.sh aws-diagram`, `aws-infographic` and `aws-ppt-skills`
- A skill that has a source is changed (any rule, pattern, word or design rule) -> First run `python3 scripts/sync_upstream_skills.py check` and `python3 scripts/check_reference_sources.py`, read what moved in the source of that skill, bring over what applies in the same change and set `reviewed` and `reviewed_on` in `scripts/reference-sources.json` (user rule of 2026-12-08; `docs/runbooks/sync-upstream-skills.md`, section 8). A rule of the author stays where it differs from the source, and the difference is written down
- New word rule of the author -> kor-deslop row D-8, D-9 or D-10 and the content-anchor line of its SKILL.md, `style.md` and SKILL.md of aws-blog-skills, `lint_prose.py`, techblogs `check_post.py` (`WORDING`), `design-spec.md` and SKILL.md step 3, then fix the skills' own text and run `bash tests/run-all.sh scripts`, `kor-deslop`, `techblogs` and `integration`. A later batch of the same day gets its own marker in the hints (as `둘째 묶음` does) and leaves the pinned sentences of the earlier batch alone
- Changed the final review of techblogs (an item kind, a reading, a result word, the form of `report.json`, the gate) -> Keep `scripts/final_review.py`, the table and the example of `references/final-review.md`, SKILL.md step 6 and `references/publish.md` equal, then run `bash tests/run-all.sh techblogs` (both test files) and try the step once with a real agent on a copy of a post
- New context correction of the author (a wording that depends on what is compared or decided, not a forbidden word) -> one more alternative in `CONTEXT_WORDING` of `lint_prose.py` (a pattern with a hint of its own when the correction is a new one, as SQL 문 of 2026-12-18) with a sentence that is found and a look-alike that is left alone in `tests/structure/test-aws-blog-skills-scripts.sh`, an example row in the table "문맥에 따라 달라지는 교정 예" of kor-deslop `patterns.md` and a bullet of "출처 서술" in `style.md`; no `HARD` entry and no rename of the skills' own text, then run `bash tests/run-all.sh scripts`, `kor-deslop` and `techblogs`
- Changed the paragraph bound (four sentences) -> K-10 and E-3 of kor-deslop `patterns.md`, the 문장 원칙 bullet of `style.md` and `PARA_MAX` of `lint_prose.py`, `PARA_MAX` of techblogs `check_post.py`, `writing-rules.md`, `design-spec.md` and SKILL.md step 2, then run `bash tests/run-all.sh scripts`, `kor-deslop`, `aws-blog-skills` and `techblogs`
- Changed `side_bars()` or its sizes in `skills/aws-infographic/scripts/buildkit.py` -> Keep steps 5 and 8 of SKILL.md equal, run `bash tests/run-all.sh aws-infographic`, and try the new sizes on figures already built (a stacked bar must not be reported)
- Vendored skill (`skills/ui-deslop`, `skills/eng-deslop`) -> Change it only with `scripts/sync_upstream_skills.py` (`update`, or `render` for the description), read the source's diff first, run `bash tests/run-all.sh upstream-skills` (`docs/runbooks/sync-upstream-skills.md`)
- aws-diagram-design -> Never edit a file of the source or `commands/*.md` by hand. Change `scripts/upstream/aws-diagram-design/recipe.json` or a block, run `python3 scripts/sync_upstream_skills.py update --skill aws-diagram-design --pinned`, then `bash tests/run-all.sh upstream` and `bash tests/run-all.sh 'aws-diagram-design$'`. An edition file (`local` in the recipe) is edited directly (`docs/runbooks/sync-upstream-skills.md`)
- New vendored skill -> Manifest entry, NOTICE.md row, the lists of a new skill above, and the expected names in `tests/structure/test-upstream-skills.sh`
- Changed the code block of an HTML page (the terminal window, its colors or its copy button) -> Keep one set of values in `skills/html-report/assets/template.html`, `skills/techblogs/assets/template.html` and `skills/aws-reports/scripts/report.mjs`, with the value tables of the two `design-spec.md` files, `markdown-spec.md` and the three checkers, and run `bash tests/run-all.sh 'html-report\|techblogs\|aws-reports'`; a published post takes a template change only when it is rebuilt
- Anything under `skills/` or `commands/` changed -> Version bump + CHANGELOG `[Unreleased]` (both languages)
- Harness changed (`.claude/`, `tests/`, `scripts/`) -> Update `tests/CLAUDE.md` and `docs/reference/security.md`

### ADR Numbering
Find the highest number in `docs/decisions/ADR-*.md` and increment by 1.
Format: `ADR-NNN-concise-title.md`
