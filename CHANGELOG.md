# Changelog

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

---

<a id="english"></a>

# English

All notable changes to this project will be documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.29.0] - 2027-01-02

### Added
- `techblogs`: the contents follow the reader on the right of the page, with the chapter being read, the progress and the minutes left (user rule of 2027-01-02). `build_post.py` writes `rail: true` into the front matter, and the blog's `_layouts/report.html` paints the contents outside the report's iframe. On a phone they are one line at the top with the chapter title and a button. `place_post.py` stops at a blog whose layout does not support it.
- `techblogs`: posts to read next. `related` in `meta.json` names up to three posts of this blog with a reason each, and `series` names the parts of a series. `build_post.py` puts them between the last chapter and the references. `check_post.py --blog` looks up whether each post exists and whether its title is the published one.

### Changed
- `techblogs`: the structure of a new post (user rule of 2027-01-02). The summary is one paragraph of up to four sentences, where it was three short paragraphs, and there are three key points at most. The first chapter does not explain the summary again and opens with the one example that the whole post uses. A chapter starts from the result of the one before it and holds one or two folding boxes, where up to five were allowed. The target is 6 to 7 minutes of reading. The limit stays 10 minutes, and accuracy is not cut for the target.
- `techblogs`: body text is 18px and 84 Korean characters a line on a wide screen, where it was 15px and up to 130. Click a wide figure to open the original file.
- `techblogs`: a post from before this version gets the new page frame at its next build, also when its text does not change, and `check_post.py` can warn about its summary, key points and folding boxes. The published pages stay as they are until then.

## [1.28.0] - 2026-12-31

### Added
- `techblogs`: a final review by a new agent before a post is placed (user rule of 2026-12-31, step 6 of SKILL.md). The agent did not write the post. It checks the rules, every number, table, code box and figure against the test material, every linked page against what the post says it says, and looks for errors. Its instructions are `references/final-review.md`.
- `techblogs`: `scripts/final_review.py`. `--prepare` writes a round into `<work-dir>/final-review/NN/`: the page in both languages with an id for each item to verify, the text of the linked pages, the output of the checkers and the form of the report. Without `--prepare` it checks the report: each quotation is looked up in its file, each calculation is computed again, the post is no evidence for itself, and the verdict is computed from the findings (exit 0 passed, 3 to be corrected, 1 no complete review of this page). A linked page is fetched from public addresses only: a name is checked and connected to in one step, for every redirect as well. A second round holds only what changed and shows it per language; `--changes-only` reviews a correction against the published page.
- Tests: `test-techblogs-final-review.sh` (246 checks). Each rule was broken once in a copy of the tree: 43 mutations, 43 failing runs.

### Changed
- `techblogs`: `place_post.py` places a post only when the final review of exactly this page has passed. `--no-review` leaves the review out and says so in the output. A work folder from before this version has no review and needs one, or `--no-review`, at its next placement.
- `techblogs`: the steps after the review have new numbers. Placing and looking at the post is step 7, registering a rule is step 8. The last response shows the result table of the review.

## [1.27.0] - 2026-12-26

### Added
- `techblogs`: a new post names its one reader in `meta.json` (`reader`, one sentence that is not shown on the page). `new_post.py` writes the key as a TODO, `build_post.py` stops on an empty value and warns when a new post has none.
- `techblogs`: `check_post.py` warns when an analogy opens with a fixed sentence ("~에 비유하면 이해하기 쉽습니다", "쉽게 말해") and when a post of the storyline `measure` holds an analogy.

### Changed
- `techblogs`: the rest of the writing rules of 2026-11-29. A chapter other than its own names a result in words and not by its value; a sentence does not read a whole table again; an analogy gets no paragraph of its own on where it ends and no place in a chapter title or a figure; a figure that lays a table or a list out again as boxes, a big-number figure and a checklist figure are not drawn, and a post without a figure is fine. The figure lines of the storylines `qa`, `compare`, `build`, `change` and `retro` follow that.
- `ui-deslop`: synced with upstream heydamir/unslop `7b01aa9` (2026-12-18), 8 files changed. New rules for Korean, Japanese and Chinese screens (`references/cjk.md`); an image is generated only after the user agreed to the prompt, the model and the size; no made-up customer numbers, ratings or quotes on a marketing page; `snapshot.mjs` keeps the styles of a local page.
- `eng-deslop`: synced with upstream blader/humanizer `772ddef` (2026-12-20), 1 file changed. Shorter by a third, and pasted text gets the finished text only, without the drafts and the list of changes.

## [1.26.0] - 2026-12-26

### Added
- `aws-diagram-design`: two visual types of the source (packet structure and procedure chart), a route strip along a timeline, the decomposition of a problem into investigation questions, and an interactive document in which a reader traces the connections of an architecture (`assets/template-explore.html`, light and dark in one file, nothing loaded from outside).
- `/my-plugins:export-diagram` exports a vector PDF as well (`--pdf`, `--pdf-only`, `--page-size`, `--full-page`).

### Changed
- `aws-diagram-design`: synced with upstream cathrynlavery/diagram-design `aadb033` (2026-12-22), 18 files added and 41 changed. SKILL.md is shorter (about 15,200 tokens on use, 20,100 before): the anti-patterns, the optional primitives and the checklist are in `references/drawing-checklist.md`, the table of types in `references/visual-type-guide.md`. In a run without a user the skill keeps the AWS skin, says so beside the result and does not stop to ask.
- `aws-diagram-design` leaves out four parts of the source: its preset skins, the script that files issues in the source's public repository, its MCP server and its install doctor.

### Fixed
- The workflow "Sync aws-diagram-design" failed on 2026-12-07 and on 2026-12-21, for two reasons. On 2026-12-21 the source had moved text that six edits of the recipe look for; the recipe follows the new layout. On 2026-12-07 a test read README.md through a pipe into `grep -q`, which fails at random under `pipefail`: `grep` stops at the first match and the command in front of it ends with SIGPIPE. That test and 20 more places read from a here-string now, and a check fails when a test pipes into `grep -q`.

## [1.25.1] - 2026-12-26

### Added
- `aws-ppt-skills`: a list is numbered by PowerPoint and every item stays on one line (user rule of 2026-12-13). `numbered()` writes the paragraphs of a numbered list (`1.` `2.` `3.`, no number typed into the text), `lineW()` takes the width of a line from the advance widths of the deck font (Hangul 0.91 em, the advance of NanumSquareOTF Bold; each ASCII character its own advance from `ASCII_W`) and adds the 0.25 em LibreOffice puts where Hangul meets a Latin letter, a digit or a mark, so that the build agrees with the QA pictures, and `fitList()` places a list so that no item wraps: the text column of the card, then the whole card width, then a smaller size down to the base size. An item that still does not fit is named in a `WARN` line of the build.
- `aws-ppt-skills`: icons are on by default (user request of 2026-12-13). Every Agenda row and every card of a card grid carries one; the build names a row or a card without one in a `NOTE` line, and a group that carries none on purpose passes `{ icons: false }`. `add2Col()` takes `icon` on a column (right end of the label row, 0.36) and `addSteps()` of the infographic deck takes `{ text, icon }` items (right end of the row, 0.48).
- `aws-ppt-skills`: `addCardGrid()` draws 2 to 4 cards. A `body` array is a numbered list and a string one paragraph. Cards without a label are title cards (the title in the accent color, a definition and its remark as two plain lines with `{ list: false }`). `titleH` sets the height of the title, and the size of the icon follows it.
- `aws-ppt-skills`: `check_deck.py` reports a bulleted list, a list marker typed into the text and a numbered item that wraps, each as a WARN. It tells an item that is too wide by the advance widths of the font (`list item wraps to a second line`) from one that is too wide only with the space LibreOffice adds (`list item wraps in the QA picture`): the second is checked in PowerPoint before the copy is shortened. `deck_to_html.py` shows the number of a numbered list on the page (`auto_number()`: arabic, alphabetic and roman forms).
- `aws-ppt-skills`: SKILL.md says how to update a deck the user edited by hand (work on a copy under a new version name, never rebuild over the edits).
- `techblogs`: a reference video is a part of its own right above the references, with the thumbnail and the link under the video's title (user rule of 2026-12-15); it is no longer a sentence in a chapter or a row of the references. `meta.json` takes `video` (`url`, `title`, `thumb`, `lede` and `alt` in both languages; `channel`, `site`, `width` and `height` optional) and `scripts/build_post.py` writes the part as the last chapter of both bodies: the next chapter number, a one-line finding, the thumbnail as a figure that links to the video with the next figure number, and a paragraph with the link. A title that ends in `?`, `!`, `.` or `…` gets the label form ("동영상 링크: …"), a body without chapter numbers gets a part without one, and the build stops on an unfinished or malformed `video` and on a body that already holds a linked thumbnail. The page embeds no player and no remote picture, and `assets/template.html` is unchanged, so no published post needs a rebuild.
- `techblogs`: `scripts/video_thumb.py <video address> <work-dir>` reads the title and the channel name of a YouTube video from its oEmbed answer (`www.youtube.com`), saves the 16:9 thumbnail (`i.ytimg.com`) as `images/figNN-reference-video-thumbnail.<ext>` and prints the `video` block for `meta.json` with `lede` and `alt` left as `TODO`. It follows no redirect to another host, sends nothing but the video's address, accepts a JPEG or PNG of at most 5 MiB, does not overwrite a file without `--replace` and refuses a work folder inside the skill. With `--file` and `--title` it fetches nothing, which is also the way for a video of another site.
- `techblogs`: `scripts/check_post.py` knows the part by its linked thumbnail. It warns about a linked thumbnail in a chapter of the body and about a part without the link under the title, and reports different video addresses in the two languages as an ERROR. The part is not a chapter of the post: the chapter outline that is set next to recent posts, the same measured value in several chapters, the last chapter of a feature-test post and the question and emphasis checks stop in front of it, the video's title and channel name do not count as Korean on the English side, and `--dump-ko` leaves the paragraph with the title out. `scripts/review_post.py` counts chapters the same way.
- `techblogs`: SKILL.md has the rule and the steps (step 4 "참조 동영상", steps 5 and 6, the follow-up "참조 동영상 추가"), `references/design-spec.md` the `video` key, the markup and the text rules.
- Tests: 148 checks in `test-techblogs.sh` for the reference video (the statements of the documents, the documents held against the scripts, `video_thumb.py` behind a proxy address that refuses every connection, the built part in seven kinds of post, twelve inputs that stop the build, `check_post.py` on changed copies, `place_post.py`). Each new behavior was broken once in a copy of the tree: 58 mutations, 58 failing runs.
- Tests: the three rule lines, QA item 24, the forbidden list, the table of icon places and the helper names of SKILL.md; the values of `numbered()`, `lineW()` and `fitList()`; `fixtures/aws-ppt-skills/list-deck.js` built on both themes and passed through `apply_template.py`, `check_deck.py`, `check_editable.py` and `deck_to_html.py` (color and font of the numbers, the place of each list box, size and place of the icons, the four warnings, the numbers on the page); the 95 ASCII advance widths of `lineW()` against those of `check_deck.py`, and the widths both give for four lines; the example deck of the infographic with numbered rows that carry an icon.

### Changed
- Korean slide and infographic drafts now refer to the author’s editing examples. `ui-deslop` distinguishes a reader destination from an editing action in Korean. The HTML report checker keeps quotations, literal labels and code separate from the author’s prose when extracting text for review.
- `kor-deslop` adds before/after examples from GPU editing and newsroom labels. The AWS and personal blog checks suggest a review in three technical contexts without treating ordinary Korean words as errors.
- `kor-deslop`: the word list follows lexicon 1.5 of humanize-korean, read up to main `2b38e63` on 2026-12-16 (the last release is v2.5.4). `references/lexicon.md` grows from 115 to 197 words: 80 more that are fixed at the first use and two more that are fixed only under a condition (68 `WEB-` words from the source's web survey and 14 `ISS-` words, literal translations from English). Self-check 2 takes the source's bound for a short text (150 characters or fewer without spaces: a warning above 55%, a new attempt above 75%, falling in a straight line to 30% and 50% at 400 characters), and `humanize-checklist.md` of aws-blog-skills says the same. Two differences from the source join the three already kept and are written in the source note: C-11 still removes every comma right after a connective ending (the source now acts only at four or more per 1,000 characters and removes about half), and 레이어 stays for a level of an architecture (WEB-010 of the source swaps a repeated one for 측면 or 층).
- The corrections of 2026-12-15 (레이어, 선택하다, 참조 문서의 값) reach past the sentences of the GPU draft. `CONTEXT_WORDING` of `lint_prose.py` also suggests a review for a counted 층 with a particle (`세 층으로`, `3개 층으로`, `어느 층까지`; not one that is stacked), for 고르다 after an object (`노드 풀을 고릅니다`; not `편집자가 고른`, not `고르게`) and for documents, sources or material that differ (`출처끼리 설명이 달랐습니다`). It stays a `[검토]` line that changes neither the exit code nor `hard_findings`. The table of kor-deslop `patterns.md` and "출처 서술" of `style.md` carry the sentences as they were corrected ("세 층으로" to "3개 레이어로", "문서끼리 값이 다른 곳은 본문에 밝혔습니다" to "참조 문서의 값이 다른 곳은 본문에 밝혀두었습니다"). SKILL.md of aws-blog-skills, techblogs (steps 3 and 5), html-report, aws-reports and hands-on-workshop says how a `[검토]` line and a `표현 검토` WARN are handled, and techblogs `writing-rules.md` gives the limit sentence of a docs-type post.
- `scripts/reference-sources.json`: humanize-korean reviewed at `2b38e63` on 2026-12-16, with the two differences in the note.
- Tests: `test-kor-deslop.sh` holds the new counts (197, 141 and 56), the two families of new rows, the rows that follow a rule of the author, the bound for a short text with its example worked out, the five differences in the source note and the notice, and the table of context corrections; `test-aws-blog-skills-scripts.sh` runs the widened patterns on sentences that are found and on look-alikes that are left alone and reads the statements of the five skills; `test-integration.sh` leaves out the two new rows whose headword is a word of D-10 (WEB-028, WEB-107).
- `aws-ppt-skills`: `add2Col()` writes a numbered list where it wrote bullets, and its text grows only to the size at which the longest item still fits on one line. `addFourCardGrid()` stays as another name of `addCardGrid()`, so a build script that calls it keeps working; it now prints a `NOTE` line for a card without an icon. `addAgendaSlide()` takes a fourth argument (`{ icons: false }`).
- `aws-ppt-skills`: `apply_template.py` gives the number of a numbered paragraph the color and font of its text (it did so for bullets only) and drops `startAt="1"`.
- The CLAUDE.md files and `tests/CLAUDE.md` carry the rule.
- Tests: four checks of `test-techblogs.sh` read a long document from a here-string instead of piping it into `grep -q`; under `pipefail` the pipe failed at random when `grep` left before `printf` had written the rest.
- `scripts/reference-sources.json`: the Impeccable slop catalog was read again on 2026-12-15 for the reference video part (no entry on video thumbnails, linked images or play-button overlays).
- `docs/reference/security.md`, `docs/architecture.md`, `docs/reference/agent-llm.md`, the CLAUDE.md files and the two reviewer documents name `video_thumb.py` and the reference video part.
- Word rule of 2026-12-16 (user rule): 판 is written 버전 where it names a version of a text, a figure or a page (이전 판, 새 판, 고친 판, 영어판, 최신판). `lint_prose.py` reports it as HARD with the hint `버전 (2026-12-16 확정)` and `check_post.py` as a WARN with the same pattern. The word is read only after a word that describes a version or joined to a language or a state; compounds (판단, 판정, 게시판, 배포판, 개정판) and a counted 판 (한 판) are left alone. The rule is in `aws-blog-skills` (`references/style.md`, SKILL.md), `kor-deslop` (D-9) and `techblogs` (SKILL.md step 3, `references/design-spec.md`).
- `techblogs`, `aws-infographic`: the skills' own text follows the rule. `review_post.py` prints 버전 (`버전 01: …`, `이전 버전(01)`, `고친 버전(02)`, `새 버전`, `버전 하나`). SKILL.md, `references/publish.md`, `references/design-spec.md`, the figure-order error of `check_post.py`, and SKILL.md and `references/detailed-architecture.md` of `aws-infographic` say 영어 버전 and 한국어 버전. `docs/architecture.md`, `docs/reference/agent-llm.md` and `docs/reference/security.md` follow.
- Tests: the `style.md` row, the lint hint and the SKILL.md sentence (`test-aws-blog-skills.sh`), flagged and unflagged sentences (`test-aws-blog-skills-scripts.sh`), the D-9 words (`test-kor-deslop.sh`), the step 3 and design-spec sentences, equal patterns in both scripts and three page cases (`test-techblogs.sh`), a scan of the author's skills with a self-test (`test-integration.sh`). The `review_post.py` checks expect the new wording.
- Context correction of 2026-12-18 (user correction): 문장 said of an SQL statement is written "SQL 문". `CONTEXT_WORDING` of `lint_prose.py` has a fourth pattern with the hint `SQL 문을 가리키는 말이면 ‘SQL 문’ 검토`. It reads 문장 right after SQL, 쿼리 or a statement keyword (`SQL 문장`, `UPDATE 문장`) and 문장 as what is run, committed or rolled back (`문장을 실행하면`, `실행한 문장`). A sentence of prose (`첫 문장`, `긴 문장을 나눈다`, `이 문장은 실행 순서를 설명합니다`), code and quotations are left alone, the exit code and `hard_findings` stay, and `check_post.py` gives the same hint for table cells and captions through `context_hints()`. The examples are a row of the table "문맥에 따라 달라지는 교정 예" in kor-deslop `patterns.md` and a bullet of "출처 서술" in `style.md`; SKILL.md of the five skills that run the lint has the sentence, step 3 of techblogs has a bullet of its own (the checkers find only part of the uses, so a post on SQL is read by hand), and its sentence on `[검토]` lines no longer counts the corrections. humanize-korean, the source of kor-deslop, had not moved (`2b38e63`).
- Tests: `test-aws-blog-skills-scripts.sh` runs four sentences that are found (each named) and a file of look-alikes that is left alone, counts one pattern for the new hint and reads the new sentences of the six documents; `test-kor-deslop.sh` reads the new row of the table.
- Word rule of 2026-12-26 (user corrections on a post about a forecast model): 이득 said of what one gains is written 장점 or 이점, and 까닭 is written 이유. `lint_prose.py` reports both as HARD with the hint `(2026-12-26 확정)` and `check_post.py` of `techblogs` as a WARN with the same patterns. 부당이득, the gain of an antenna or an amplifier and `까닭 없이` are left alone. The rule is in row D-9 and the content-anchor line of `kor-deslop`, the table of `references/style.md` and SKILL.md of `aws-blog-skills`, and `references/design-spec.md` and SKILL.md of `techblogs`. Two sentences of the skills' own text follow it.
- Context corrections of 2026-12-26 (the same post): 수집한 for 모은 said of records (`모은 이력`), 인력 for 사람 where people for a job are short (`관리할 사람은 많지`), `4개 리전` for `네 리전`, and 남은 과제 for 남은 질문. The four are ordinary Korean, so `CONTEXT_WORDING` of `lint_prose.py` reads only the shape of the corrected sentences and prints a `[검토]` line; the exit code and `hard_findings` do not change. `~므로` corrected to `~기 때문에` is an example in `patterns.md` and `style.md` and nothing checks it, because the same post keeps the ending in other sentences.
- `techblogs`: a post about a website the author runs introduces the website and its source repository together, in the first and the last chapter, and carries the figure of the site's structure screen when it has one (user requests of 2026-12-26). SKILL.md steps 2 and 4 say how the figure is captured (the drawing only, light theme, one per language, no live values) and that a post about anything else carries neither.
- Tests: `test-aws-blog-skills-scripts.sh` runs the two words, the four corrected sentences and a file of look-alikes; `test-techblogs.sh` holds the two patterns of both scripts against each other, runs two changed pages and reads the new sentences; `test-kor-deslop.sh` and `test-aws-blog-skills.sh` read the new rows; `test-integration.sh` finds neither word in the text of the writing skills.
- `techblogs`: the development of a post (user requests of 2026-12-19: an opening that draws the reader in, key points that are findings, chapters written to be read and understood, numbers in folding boxes, all applied by topic and content). The summary paragraph (`thesis`) is an introduction, an insight and a conclusion in up to three short paragraphs, written with the names of the title; the names of the set-up (instance types, engines, file formats, settings) stay in the body. The key points (`facts`) hold findings the summary paragraph does not state. A chapter after the first goes from its point to the reason, the terms, the result (a small table that shows the pattern, the full table in a folding box), the cause (confirmed or estimated) and the judgment. `references/storylines.md` has the new section "전개": one row per storyline for the three parts, one row per kind of chapter (선택, 절차, 수치 결과, 동작, 구조, 한계와 적용 조건), and the conditions under which a part is skipped. Facts, values and conditions do not change; what leaves the main layer moves into a folding box. The three parts, the names kept out of the summary and the two tables are the plugin's reading of those requests.
- `techblogs`: `scripts/build_post.py` splits `thesis` at blank lines and joins the paragraphs inside the one `p.thesis` with a break (`THESIS_BREAK`). The two languages must have the same number of paragraphs, and a `thesis` of one paragraph builds the page it built before. `scripts/check_post.py` warns about a summary paragraph of more than three paragraphs (`THESIS_PARAS`), a paragraph of the summary with five sentences or more, and a key point that repeats a measured value of the summary paragraph; `--dump-ko` writes one paragraph per paragraph of the summary. `scripts/new_post.py` prints the order. The template's `<style>` and `<script>` are unchanged.
- `techblogs`: SKILL.md (the development chosen with the storyline, step 2 "의미로 서두 열기" and the new part "읽고 이해되는 챕터 전개", steps 3, 5 and 6, the follow-up "전개 규칙 전에 올린 글"), `references/writing-rules.md`, `references/design-spec.md`, the CLAUDE.md files and `tests/CLAUDE.md` carry the rule. The example summary paragraph of `storylines.md` is three paragraphs.
- Tests: 64 more checks in `test-techblogs.sh` (1,494 to 1,558): the statements of the documents, the tables of "전개" held against `STORYLINES`, the example held against `THESIS_PARAS` and `PARA_MAX`, seven changed pages for `check_post.py`, three inputs for `build_post.py`, the output of `new_post.py`. Each new behaviour was broken once in a scratch copy: 11 mutations, 11 failed runs. The key point of the fixture no longer repeats the values of its summary paragraph.
- `scripts/reference-sources.json`: the Impeccable slop catalog was read again on 2026-12-19 for the development rule (no entry on lead paragraphs, key-point lists, collapsible sections, table density or reading-time labels; nothing brought over).

## [1.25.0] - 2026-12-12

### Added
- `html-report`: a code block is a macOS terminal window with a copy button (user rule of 2026-12-11). `assets/template.html` draws `div.snippet` with a title bar (the three window buttons in red, yellow and green, drawn by CSS; the language name; the copy button) above `pre > code`. The window is the same dark window in the light and the dark theme and turns light when printed. The page script copies the code of the block to the clipboard, with a fallback for a page that is no secure context. `references/design-spec.md` gives the markup and the values, SKILL.md step 4 the rule.
- `aws-reports`: in the HTML file a code block is the same terminal window with a copy button (`div.br-term`, written by `scripts/report.mjs`). The language after the opening fence is shown in the title bar (`text` when there is none), and the copy script is written only into a page that has a code block. The Word file keeps its gray box. `references/markdown-spec.md` and SKILL.md step 6 state the rule.
- `html-report`, `aws-reports`: checks for the rule. `scripts/check_html.py` reports a `<pre>` outside the window and a window without its language name, copy button or `pre > code` as an ERROR, and pins three CSS rules. `scripts/check_report.py` reports a code block outside a window, a window without one of its parts, a window that is not dark, missing window buttons and a missing copy script.
- Tests: the styles, the markup and the copy script of the three skills, the 13 colors of each value table against its template, the statements of the rule in the documents, and one changed copy of a page per check (ten for html-report, three for techblogs, seven for aws-reports); for aws-reports a manuscript with three code blocks built into both files.

### Changed
- `techblogs`: the code box takes the look of the terminal window (user rule of 2026-12-11). The markup of a post is unchanged, because the window buttons are drawn by the template's CSS; a post already published takes the look when it is rebuilt. A `pre` outside a code box is now an ERROR of `scripts/check_post.py` (it was a WARN). `references/design-spec.md` ("코드 상자") gives the values, SKILL.md step 2 the rule.
- `html-report`: the plain code box (`pre.box`) and its `--code` token are removed. A page written with `<pre class="box">` fails the check until the block is rewritten as `div.snippet`. `check_html.py --dump-ko` leaves the title bar of a code block out of the Korean text.
- The design catalog the pages follow (impeccable.style) was read again on 2026-12-11 and `scripts/reference-sources.json` records the date. It has no entry on code blocks; the window is drawn without a wide shadow, a blinking cursor or a moving dot, which it does name.
- The CLAUDE.md files, `tests/CLAUDE.md` and `docs/reference/security.md` (the script of the pages the skills write) carry the rule.

## [1.24.0] - 2026-12-08

### Added
- `kor-deslop`: a second batch of the author's word rules (user rule of 2026-12-08). Row D-10 gains eight figurative verbs put on things: 뜨다 and 띄우다 said of a node or a Pod (동작하다, 만들다), 깨지다 said of a setup (이슈가 발생하다), 닿다 said of traffic (되다), 잡히다 said of a situation (찾아내다), 담다 said of a resource that holds a number of things (차지하다), 지키다 said of a subnet or a state (유지하다) and 그린 것 said of a figure (표현한 것). Row D-9 gains four words: 한 벌 (한 세트), 넣다 said of a value or a setting (설정하다), ~라야 (~여야, ~로 동작해야) and ~하는 편이 좋습니다 (~하는 것을 권고합니다). Each names what it leaves alone (눈에 띄다, 띄어쓰기, a glyph or a screen that is garbled, a schedule that is set, a document that holds content, a rule that is kept, an item put into a table, 달라야). The words are not content anchors, and the D-9 row says how it differs from X-16 of the word list.
- `kor-deslop`: row K-10 (user rule of 2026-12-08). A paragraph of five sentences or more is split where the content changes, so a paragraph holds four sentences at most; a split removes, merges and reorders nothing. E-3 carries the same bound. `references/patterns.md` now holds 98 patterns.
- `aws-blog-skills`: the twelve words as twelve rows of `references/style.md`, as HARD findings of `scripts/lint_prose.py` (the hints end with `(2026-12-08 확정, 둘째 묶음)`) and as a paragraph of SKILL.md. The paragraph rule is a bullet of 문장 원칙 and a soft finding of `lint_prose.py` (`PARA_MAX`; the exit code does not change, and list items, quotations and table rows are not counted). `references/humanize-checklist.md` names the second batch in its D-10 row and the bound in E-3.
- `techblogs`: the twelve words as WARN of `scripts/check_post.py` (`WORDING`, the patterns of `lint_prose.py`), in the text rules of `references/design-spec.md` and in SKILL.md step 3. The paragraph rule is a WARN on a new post (`PARA_MAX`; captions, the lede, tables and quotations are not counted and a republished post is not read) and is stated in `references/writing-rules.md`, `references/design-spec.md` and SKILL.md step 2. The summary paragraph (`thesis`) is one element of the template and is not split.
- `aws-infographic`: a box (a card, a panel, a callout) carries no side accent bar (user request of 2026-12-08). SKILL.md states the rule in step 5 and the issue with its fix in step 8, and `scripts/buildkit.py` reports a thin filled bar at the left or the right side inside a box as a `side-bar` issue of its lint (`side_bars()`). A box is set apart by its border and a faint fill; a piece of a stacked bar is data and is left alone.
- Tests: the twelve words in `lint_prose.py` and `check_post.py` with the look-alikes each leaves alone, the two modules compared pattern by pattern, the rows and sentences of the rule in its six places, the paragraph rule in both checkers, K-10 and the count of 98, the side bar in `buildkit.lint()`, and a scan of the author's skills for the twelve words.

### Changed
- The skills' own text follows the second batch. Sentences that used one of the twelve words are reworded in `techblogs` (SKILL.md, `references/publish.md`, `references/design-spec.md`, two messages of `scripts/review_post.py`), `aws-blog-skills` (SKILL.md, `references/collaboration.md`, `references/verification.md`), `aws-infographic` (SKILL.md, `assets/detail_arch_template.py`, `references/ppt-deck.md`), `aws-reports` (`assets/examples/benchmark/example.md`, `references/poc-verdict-rules.md`), `html-report` (`scripts/check_html.py`) and `pptx-template-fill` (SKILL.md, `references/recipes.md`).
- README, `docs/architecture.md`, `docs/reference/` and the CLAUDE.md files carry the count of 98 patterns, the second batch, the paragraph rule and the side bar rule of infographics.

## [1.23.0] - 2026-12-08

### Added
- `aws-ppt-skills`: a deck carries none of three design tells (user rule of 2026-12-08): an accent bar along the left, right or top edge of a card, a row or a box or beside a title (side accent bar), a card with a thick colored border on one side only (side-tab card), and a label in a capsule (pill badge). SKILL.md states the two rules, QA item 23 and three lines of the forbidden list. `scripts/check_deck.py` reports each as an ERROR (`design_tells()`): a thin colored bar or a thick solid line without an arrowhead on an edge of a box or beside a text box, and a rounded box up to 0.50 in high whose corner radius is 40% or more of its shorter side and that holds a label or has one drawn over it. A shape named `data:<label>`, a number in a circle, an arrow and a dashed line are left alone.
- `consulting-ppt-white-ppt`: HARD RULE 9 states the same rule.
- `kor-deslop`: `references/lexicon.md`, a checklist of 115 words in two tables (fixed at the first use, or only under a condition), condensed from the word list 1.3 of humanize-korean. SKILL.md reads it once per run, after the patterns, and only for words the text holds.
- `kor-deslop`: fifteen patterns brought over from the source's main (`382d899`, read on 2026-12-08): A-20 to A-24, C-13, F-7, I-7 and the source's D-8 to D-14 as D-11 to D-17. `references/patterns.md` now holds 97 patterns.
- `kor-deslop`: row D-10 (S1, user rule of 2026-12-08): figurative verbs and adverbs put on things and abstract ideas are written as the word that names what happened. The row covers 갈린다, 가르는, 조용히, 무너지다, 터지다, 짚다, 닫힌다 said of a text or a discussion, 점유한다 and 배선한다, with the replacement for each and what is left alone (엇갈리다, 헷갈리다, 되짚다, 점유율, a closed connection or file). The words are not content anchors.
- `aws-blog-skills`: the same nine words as nine rows of the table "금지어와 대체 표현" in `references/style.md`, as HARD findings of `scripts/lint_prose.py` and as a paragraph of SKILL.md. `references/humanize-checklist.md` gains twelve rows (A-20, A-21, A-22, A-24, C-13, D-10 to D-14, D-17, F-7).
- `techblogs`: the same nine words as WARN in `scripts/check_post.py` (`WORDING`, the patterns of `lint_prose.py`), in the text rules of `references/design-spec.md` and in SKILL.md step 3.
- `scripts/check_reference_sources.py` and `scripts/reference-sources.json`: the sources a skill follows by hand (kor-deslop: epoko77-ai/im-not-ai; the pre-check of aws-blog-skills: comeddy/blog-precheck-plugin; the design tells: the slop catalog of impeccable.style). The script asks each repository for its head with `git ls-remote` and exits 10 when one moved since it was last read. A skill is updated together with its sources (user rule of 2026-12-08): `docs/runbooks/sync-upstream-skills.md` section 8, CLAUDE.md and `skills/CLAUDE.md`.
- Tests: the new `test-reference-sources.sh` (the registry, the checker against repositories made in the scratch folder, eleven registries it refuses, the statements of the rule); a fixture deck with one design tell per slide built on both themes; the nine words in `lint_prose.py` and `check_post.py`, each with the look-alikes it leaves alone; the pattern rows, the word list and the source note of kor-deslop; the status and quotation styles of the three page templates; and a scan of the author's skills for the nine words.

### Changed
- `aws-ppt-skills`: the helpers draw none of the three tells. `addCoverSlide()` writes the eyebrow as plain text in `subtitleOrange` (no chip, and `badgeRed` is gone from both palettes), `addAgendaSlide()` and `addDefBox()` draw their box without the bar on its left edge, and `addBudgetBars()` names its fill `data:<label>`. The number on a thumbnail of the HTML deck sits in a box with a 4px radius (`assets/html/deck.css`); the control bar keeps its shape.
- `consulting-ppt-white-ppt`: `header()` draws the title without the accent bar beside it.
- `html-report`: a status (`.pill`) is bold text in its color, with no capsule and no fill; the tokens `--ok-bg`, `--warn-bg`, `--bad-bg` and `--info-bg` are gone. `scripts/check_html.py` pins the rule, so a page that draws a status as a capsule is an ERROR. The class name stays for pages already written.
- `techblogs`: a status (`.pill`) is bold text in its color and the tokens `--good-bg`, `--warn-bg` and `--bad-bg` are gone from `assets/template.html`. A post that is built again takes the new style.
- `hands-on-workshop`: the reader shows a quotation and the no-script note in a box with a hairline border all around, and marks the current chapter by its border, fill and weight, without a bar on its edge (`assets/reader.css`, `references/reader.md`).
- `aws-infographic`: `references/ppt-deck.md` turns a chip, a tag or a pill of an infographic into plain text on a deck.
- `kor-deslop`: twelve prescriptions follow the source's corrections (A-10, A-11, A-16, C-10, C-11, E-2, G-1, G-2, G-3, H-1, H-3, H-4): a row that names a count or a place is fixed only under that condition, G-3 is S3, and a fix never writes a new tell or adds a source, a date or a causal path the text does not hold. Three differences from the source are kept and written in the source note: D-8, D-9, D-10 and K are the author's rows, A-1 and A-10 keep the author's rule, and A-17 is not carried over.
- `aws-blog-skills`, `techblogs`, `aws-reports`, `kor-deslop`: sentences of the skills' own text that used one of the nine words are reworded.

## [1.22.0] - 2026-12-08

### Added
- `aws-diagram`: pictograms and concept icons in the icon bundle, and the rule for their use (user request of 2026-12-08): an AWS service takes its official icon, and what is not a service (a person, a device, data, security, cost, an industry) takes a pictogram or a concept icon. `assets/icons.json` gains four sets: `pictogram` and `pictogram-dark` (227 names each), `concept` and `concept-dark` (159 names each in 11 themes, named `<theme>-<name>`). A `-dark` set holds the white icon for a dark background under the same name. The bundle also gains the service and resource icons of release 07312026 that it lacked: 11 services (Amazon Bedrock AgentCore, Amazon Quick, Amazon WorkSpaces, AWS DevOps Agent, AWS Security Agent, AWS FinOps Agent, AWS Elemental Inference, AWS Interconnect, AWS Partner Central, AWS RTB Fabric, AWS Sustainability) and 419 resources. Service icons go from 307 to 318, resource icons from 47 to 466, the bundle from 417 to 1,619 icons and from 1.9 MB to 4.6 MB. No icon that was in the bundle is changed or removed. `find_icon.py --set <set>[,<set>...]` searches the sets it names; a search without it lists official icons first, leaves the `-dark` sets out and counts the matches it does not show. `embed.py --bold N` (1 to 4) multiplies the line width of pictograms and concept icons and embeds an official icon as it is. SKILL.md and `references/diagram_guide.md` carry the rule, the sets, the lookup, the size (72 to 96 px) and the `-dark` sets for dark backgrounds. The decision is [ADR-014](docs/decisions/ADR-014-one-icon-bundle-holds-every-set.md).
- `aws-infographic`: pictograms and concept icons in an infographic and in both PowerPoint outputs. `infokit.icon_source()` gives the white icon of the same name on the dark theme, so a page writes `pictogram/...` or `concept/...` once for both themes. `Doc.icon()` takes `bold` (1 to 4) and without it sets the line to about 1.5 px at the drawn size (`infokit.line_bold()`); `pptkit.py` records that factor and draws one picture per icon and factor; `icon_png.py --bold N` exports an icon with a heavier line. Section 6 of SKILL.md, `references/ppt-deck.md` and `references/detailed-architecture.md` carry the rule and the sizes (56 to 72 px on a figure, 0.50 to 0.80 on a slide).
- `aws-ppt-skills`: pictograms and concept icons on a slide. The helper `addIconTiles()` draws a grid of small cards with an icon above a name and one line of text, up to six across. `addFourCardGrid()` takes `icon` on a card (top right corner) and `addAgendaSlide()` on a row (right end); the text boxes end before the icon. SKILL.md has the section "Pictograms and concept icons" (lookup, export with `--bold 2`, a table of places and sizes) and `references/diagrams.md` the rule.
- `aws-diagram-design`: `references/primitive-aws-icons.md` has the section "Pictograms and concept icons (what is not an AWS service)": the rule, the sets, the lookup, and how to place one with a `bundle:` reference that `embed.py` of aws-diagram replaces before the checks run. A page of the AWS skin with two such icons passes `aws_check.py`.
- `aws-blog-skills`: `references/diagrams.md` names the pictogram and concept sets for what is not an AWS service, with the lookup and embed commands.
- `third_party/THIRD_PARTY_LICENSES-aws-diagrams.md` and `NOTICE.md`: a section on the pictograms and concept icons. They are © Amazon Web Services, come without a license file and are not covered by the MIT license; eight pictograms carry the mark of another company.
- Tests: the new `test-aws-diagram.sh` reads the bundle (set sizes, equal names in a light and a dark set, only plain SVG, the 11 new services), runs `build_bundle.py` on bundles and sources made in the scratch folder (nothing written without an option, only missing names added, the four kit sets, ten bad sources refused with nothing written), `find_icon.py` and `embed.py --bold`, and reads the rule in the documents of the five skills. `test-aws-infographic.sh` checks the white icon on the dark theme, the line factor in `infokit.py`, `pptkit.py` and `icon_png.py`. `test-aws-ppt-skills.sh` builds a deck with pictograms on agenda rows, cards and tiles on both masters and reads where each picture sits. Each new check was seen to fail on a change that breaks it (57 changes on a scratch copy).

### Changed
- `aws-diagram`: `scripts/build_bundle.py` is rewritten as a tool that only adds. `--official [DIR]` adds the service and resource icons of an AWS Architecture Icons release that the bundle lacks (by default the release in `skills/aws-diagram-design/assets/aws-icons`), `--kit DIR` writes the four pictogram and concept sets from a kit folder, and `--bundle` and `--out` name other files. It stops without writing when an icon of the bundle would change or disappear, when a source SVG holds a script, an event handler, an embedded image or an external reference, and when the light and dark pictogram names differ.
- `aws-diagram`: the description says 318 service icons and names the pictograms and concept icons.

### Fixed
- `aws-diagram`: `build_bundle.py` read icon folders that are not in the repository, so a run replaced `assets/icons.json` with a bundle that holds no icon. Without an option it now lists the sets and writes nothing.

## [1.21.0] - 2026-12-07

### Added
- `aws-blog-skills`: `references/voice.md`, the voice and tone baseline of a draft (user request of 2026-12-07). It was measured from one published AWS Korea tech blog post the user named, "AWS 환경에서 Physical AI 모델 구축하기 – (2) 모델 학습": 363 sentences with a mean of 52 characters and a median of 48, 62% ending in a present-tense verb, no question or exclamation mark, no "필자" or "여러분", no "권고". The rules it gives: polite declarative sentences only; what the reader does is written in the plain present ("용량을 미리 예약합니다"); what a thing does is described first and its name comes after; an AWS service enters as the answer to a problem and gets a one-sentence definition at its first mention; plain verbs; English terms stay in English; a reason is given inside the sentence. Its last table lists the habits of the post that the skill does not follow because a rule of the skill says otherwise ("씁니다" for 사용합니다, section-number references, a comma right after a connective ending, sentences over 140 characters, H4 and colon headings, "정리" as the last chapter). SKILL.md steps 2 and 3, `style.md`, `structure.md`, `humanize-checklist.md` and `exemplars.md` (entry 7) point at it

### Changed
- `aws-blog-skills`: bold is the first sentence of a paragraph (a lead sentence that states the judgment or the step of that paragraph) or the label of a list item, and never a word inside a sentence. Before, bold was kept for the name in the author bio. `lint_prose.py` counts only bold in the middle of a line (J-1, threshold 0, never a HARD finding) instead of every bold over three, and it no longer joins a bold lead sentence to the sentence after it when it measures sentence length. `humanize-checklist.md` removes only bold inside a sentence and has a new polishing guard, "어투 보존", that keeps the plain present, the naming sentences, the short turning sentences and the bold lead sentences. The other skills that run `lint_prose.py` get the same count
- `aws-blog-skills`: `style.md` says that an order or a choice the reader makes is written in the plain present and that "~하는 것을 권고합니다" is for a judgment of the author. `structure.md` says that a heading with a bare term gets a modifier that tells what the term does, that a level below H3 is a bold lead sentence, and that a series post lists its parts in the lead (the current part in bold with "(이 글)") and ends with what the next part covers
- `aws-blog-skills`: three decisions of the user after the voice baseline was tried on a copy of a real draft (2026-12-07). The closing sentence of 마치며 no longer addresses the reader: "여러분의" is gone from the sentence in `structure.md` and `assets/templates/blog-template.md` ("이 글의 계산식과 표가 ~ 검토에 실질적인 참고가 되기를 바랍니다."). A recommendation in an existing draft ("~하는 것을 권고합니다") becomes the plain present only when the user asks for the voice, and every changed sentence is reported: the 서법 보존 guard of `humanize-checklist.md`, SKILL.md step 3 and `voice.md` say so. Where `style.md` has a confirmed form of a term ("Prefix", "Pathspec"), `voice.md` follows that form instead of lower case in mid-sentence
- Tests: `test-aws-blog-skills.sh` reads `voice.md` (the post it names, its sections and rules, the habits that are not followed and the checkers that still hold those rules, its example sentences through `lint_prose.py`) and the files that point at it. `test-aws-blog-skills-scripts.sh` runs `lint_prose.py` on bold lead sentences, bold labels, bold inside a sentence and a bold lead sentence followed by a second sentence

## [1.20.0] - 2026-12-07

### Changed
- `aws-ppt-skills`: decks are built on `assets/templates/AWS-PPT-Template-2027.pptx` (user request of 2026-12-07). The one file holds both themes as slide masters: `블랙 테마` (also asked for as `다크 테마`) is the dark master and `화이트 테마` the light one. `apply_template.py` takes the master by its color map and not by its position in the file, accepts either name of a layout (the dark master carries the Korean names of the built-in layouts) and refuses a template whose masters it cannot tell apart. `--theme` and the theme a build records are unchanged, so an existing build script runs as it is. What changed with the template: the cover, divider and closing helpers stand right of the template's logo box and clear of its corner art, and `addCoverSlide()` draws the eyebrow badge on both themes; the white palette follows the off-white background (`bg` `F5F3EF`, white cards with a warm gray border); a deck carries no page number, because the template shows none. The body font stays `NanumSquareOTF Bold`. The template does not embed it, so a deck shows it where the font is installed. The two 2026 template files stay in the folder (user decision of 2026-12-07) and are no longer read.
- `consulting-ppt-white-ppt`: the pointer to `aws-ppt-skills` names the AWS template without a year.
- Tests: `test-aws-ppt-skills.sh` reads the template (two masters, the five layouts of each theme under the names SKILL.md gives, one background in the template, `THEMES`, the palette and the text, no slide number on a layout in use), builds the fixture deck on both masters (the master, the layouts, nothing drawn on the logo box, the corner art or the template's own text) and converts a copy of the deck that carries slide numbers, which keeps the page-number patch of the HTML deck covered. The new checks were seen failing on mutated copies of the repository.

## [1.19.0] - 2026-12-06

### Added
- `techblogs`: a notice under the date row of every post written for the blog (user rule of 2026-12-06): "이 글은 AWS의 공식 입장과 무관하며 개인이 테스트한 환경과 결과입니다.", in English "This post does not represent the official position of AWS. It reports the environment and the results of the author's own tests." `build_post.py` adds it as the last element of `div.meta-top` (`span.wide.notice`, `NOTICE`), the template gives it a row of its own (`.meta-top .notice`), and a post republished from the AWS blog (`origin.url` in `meta.json`) carries none. `check_post.py` reports a post written for the blog without the sentence or with another one, and a republished post with it, as ERROR. SKILL.md step 0, `design-spec.md` ("머리의 고지") and `writing-rules.md` quote the sentence.

### Changed
- `techblogs`: the number of a chapter stands in front of its title, inside the `h2`, in the font and size of the title (`<h2>1. 제목</h2>`), and no longer as a small number above it (user rule of 2026-12-06 for every post of the blog). The `.eyebrow` style is gone from `assets/template.html`; `new_post.py` and `import_aws_post.py` write the number into the title; `build_post.py` stops on a `p.eyebrow` in a body and treats a numbered title left as `TODO` as unfinished; the menu shows the number with the title. `check_post.py` reports a `p.eyebrow`, numbers that are not 1, 2, 3 in order and numbers that differ between the two languages as ERROR, and a new post whose first chapter is numbered or whose later chapters are not as WARN (a republished post follows the numbering of the original). The rules that count titles with a number and report sentence titles read the title without its chapter number. SKILL.md steps 2 and 5, the follow-up list (a work folder made before the rule), `design-spec.md`, `writing-rules.md` and the root `CLAUDE.md` state the rule. A work folder made before this version has to move its numbers into the titles before it builds.
- Tests: `test-techblogs.sh` checks both rules (the statements in the documents, one notice sentence in the two scripts and three documents, the built page, the build stops, fourteen `check_post.py` cases on copies of the fixture and of a republished post, the template of `new_post.py`); the fixture's second chapter is numbered. Each new check was proven against a mutation of the skill in a scratch copy.

## [1.18.1] - 2026-12-06

### Changed
- `aws-blog-skills`, `techblogs`, `kor-deslop`, `aws-infographic`: word rule confirmed on 2026-12-06. The published files of a model are written "오픈웨이트", not "가중치", with the English form once as "오픈웨이트(OpenWeight)"; weights of another kind (routing, scoring, "가중치와 활성값" in quantization) and titles written by other people stay. `style.md` lists it, `lint_prose.py` reports it as a HARD finding and techblogs `check_post.py` warns about it in tables and captions, both only in a text about an open-weight model (one that says 오픈웨이트, open-weight or Hugging Face). kor-deslop D-9 names it (still 81 patterns), techblogs step 3 and the text rules of `design-spec.md` state it, and step 4 of aws-infographic applies it to text in a figure; the Korean text of `assets/detail_arch_template.py` follows it

## [1.18.0] - 2026-12-06

### Added
- `aws-infographic`: a detailed architecture figure (user rule of 2026-12-06: a request with the wording "상세 아키텍처", also written "상세 아키텍쳐" or "detailed architecture", gets a figure built like the method B figure of the Amazon Ergo post). `assets/detail_arch_template.py` is that figure as a starting module: three zones from left to right (internet, the Region, the VPC), one card per component with the official icon, the kind of resource and one to three facts, marks for the public and the private subnets, the node, the Pod and its containers as nested frames, a path numbered 1 to 6 whose arrows are colored by how often a step runs and carry the time of the step, the network elements on the path with their charges (internet gateway, NAT gateway, S3 gateway endpoint), three panels under the map and a footnote with the basis of the numbers. The module depends on `infokit` only, holds the Korean and the English text under the same keys (`FIG_LANG=en`), draws no accent bar on a box and holds no environment identifier; `pptkit.py` writes it as a PowerPoint of the same layout. `references/detailed-architecture.md` lists the elements of the figure, the helper that draws each, where the values come from, the layout, the colors and the checks before delivery.
- `techblogs`: step 4 draws that figure through `my-plugins:aws-infographic` when the request says "상세 아키텍처" and adds it to the main layer of the chapter that explains the subject, next to the overview figure and not instead of it; the follow-up list has "상세 아키텍처 추가".

### Changed
- `aws-infographic`: the description and the scope paragraph name the detailed architecture figure as the exception to "a plain AWS architecture diagram goes to aws-diagram". For this figure step 1 does not ask about a series, an overview page or a deck, and the deck of step 9 is made on request only.
- `aws-diagram`: the description and "When to use" hand a request with the wording "상세 아키텍처" to `aws-infographic`.
- Tests: `test-aws-infographic.sh` checks the wording in the description, the SKILL.md section, the reference and the template (every helper the reference names is defined in the template, the template imports `infokit` and `os` only and holds no account ID, ARN or resource ID, both text sets have the same keys and list lengths, the figure renders in both languages and themes with a clean `buildkit.lint`, the path is numbered 1 to 6) and the routing line of aws-diagram; `test-techblogs.sh` checks step 4 and the follow-up bullet.

## [1.17.0] - 2026-12-05

### Added
- `aws-infographic`: every infographic now also comes as a PowerPoint of the same layout (user request of 2026-12-05, a default output next to the SVG and PNG). `scripts/pptkit.py` runs the page modules a second time with a `Doc` that records the drawing calls and writes one PowerPoint object per call at the same place: boxes and circles as shapes, lines and arrows as lines or freeform shapes, each line of text as a text box with its runs, each AWS icon as one PNG picture named `icon:<set/name>`. One file per theme (`build/<name>_16x9_{dark,light}.pptx`, 4:5 with `--sizes`), one slide per page, the 1920 x 1080 px canvas on a 13.333 x 7.5 in slide. No picture of the infographic is pasted and no SVG is converted. `Doc.path()` data is read (lines, curves, arcs, closed and filled contours); SVG that a page adds with `Doc.add()` has no object, so it is listed and the exit code is 3. The file passes `check_editable.py`. SKILL.md: three default outputs, the step "같은 배치의 PowerPoint" in step 8 (command, checks, render comparison, what to tell the user about fonts, text boxes and freeform arrows), `pptkit.py` in the copy line of step 7, the files in step 10; the description answers "인포그래픽과 같은 PPT" and "SVG, PNG와 동일하게 PPT". Decision in ADR-013. 91 checks added to `tests/structure/test-aws-infographic.sh`, 41 mutations killed

## [1.16.0] - 2026-12-05

### Added
- `techblogs`: a feature-test post (one feature, switched on and tested first-hand) opens with a short introduction of the feature and one sentence on what it means, and closes with a table of use cases in its last chapter (user rule of 2026-12-04, the default for this kind of post). The summary paragraph defines the feature in its first sentence and states the meaning in the second; the first chapter gets a paragraph on what the feature is and how it works after the background paragraph; the table has the columns use case, what the feature does there and the condition, with rows taken only from what the test confirmed, followed by the uses the feature does not fit. `references/storylines.md` has the section "기능 테스트 글" with examples from a published post; SKILL.md (steps 0, 2, 3, 5, 6 and 7), `references/writing-rules.md` and `references/design-spec.md` say the same
- `techblogs`: `meta.json` takes `"kind": "feature"`, and `new_post.py --feature` writes it with a tested basis and puts the place of the feature introduction into the first section and the place of the table of use cases into the last one. `build_post.py` refuses another kind and a feature-test post whose basis is not `test`, and writes `data-storyline` and `data-kind` on the basis line of the page. `check_post.py` warns when the last chapter of a feature-test post has no table with "사례" in a header (Korean side only, not for republished posts)
- `techblogs`: a ninth storyline, `scenario` (상황별 확인), for a feature or a system that behaves differently from one situation to the next: failure and recovery, allowed and refused requests, paths and address translation
- `techblogs`: `check_post.py --recent <blog>` prints the date, the storyline and the chapter titles of the three most recent posts, to be read before a storyline is chosen. With `--blog`, the `INFO` rows name the storyline of each post, and the checker warns when the three most recent posts all have the storyline of the new one (posts built before the storyline was written on the page are not counted)
- `techblogs`: a post is written in two layers (user rule of 2026-12-05, after the posts were found to hold too much to read). The main layer is what a reader passes without opening anything: a one-line finding under each chapter title after the first (`p.lede`), the table or figure that carries it, and the verdict. Commands and their output, logs, full result tables, the detail of the method and operational detail go into folding boxes (`details.more`, the title in `summary > span`, the content in `div.more-body.prose`); nothing is deleted. Figures stay in the main layer, a table inside a box has a caption without a number, and a box title is a noun phrase that names what is inside. `references/writing-rules.md` has the section "2층 구조"; SKILL.md (steps 0, 2, 3 and 5 and the follow-up requests), `references/design-spec.md` (the markup and the checks) and `references/storylines.md` say the same. A test done after a post is published is written as a new post that links to it and is no longer appended as chapters
- `techblogs`: `assets/template.html` styles the one-line finding and the folding box (a title row with "펼치기" and "접기", "Show" and "Hide" on the English side) and opens every box before printing. A page built with an earlier template has another `<style>` and `<script>`, so `check_post.py` reports it until it is rebuilt
- `techblogs`: `scripts/review_post.py` makes the review screen of a built post in `<work-dir>/review/` and, with `--serve`, serves it on `127.0.0.1` and prints the local address and the code-server proxy path (user rule of 2026-12-05: the draft is shown before a review is asked for, and a revision is set next to what was shown before). The first run shows the page alone and keeps it as version 01; a run after a change shows the earlier version on the left and the new one on the right, each with its reading time, chapters, tables and code boxes of the main layer and folding boxes; with `--blog`, the published post is the left side of the first screen of a post that is being revised. Every link is relative and the font addresses of the copied pages are rewritten, so the screen opens behind the proxy. One server per work folder, the next free port when 4191 is taken, nothing written into the blog repository. SKILL.md step 6 and `references/publish.md` put the screen before the request for a review; `preview.py` stays the way Claude looks at the page itself
- `techblogs`: `build_post.py` writes one paragraph per piece of `note` between blank lines, the two languages in step, and stops when the number of pieces differs

### Changed
- `techblogs`: a storyline is chosen by what the reader wants to know about the topic, no longer by the signals that match most often. A tested post always has a table of numbers and a number of runs, so those alone no longer lead to `measure`, which is for a post whose answer is the number itself. `references/storylines.md` has a question table with one row per storyline and, for feature-test posts, a table from the topic of the feature (performance, cost, availability and recovery, security and permissions, network path, operations, development workflow, replacing an existing way) to the storyline and to what divides the chapters of the body. Thirteen of the twenty-six posts written so far were `measure` posts
- `techblogs`: the example summary paragraph of the opening in `references/storylines.md` starts with the definition of the feature, as a feature-test post now does
- `techblogs`: the reading time counts the main layer only (code boxes and folding boxes left out) in `build_post.py` and `check_post.py`, and the limit of a new post is 10 minutes instead of 15 (about 7,000 characters). Over the limit, detail goes into folding boxes first, then overlap is cut, then the post becomes a series
- `techblogs`: `check_post.py` warns when a chapter after the first of a new post has no one-line finding, when a finding is more than one sentence, holds more than two measured values or is longer than 110 characters, and when a box title reads as a sentence. It reports as errors a figure inside a box, a numbered caption inside a box, a box without a title, a title that is not one `span` inside `summary`, content outside `div.more-body`, a box inside a box and `details` without the class `more`. The two languages have the same findings and boxes per chapter, only the tables of the main layer are numbered, measured values inside a box of the first chapter do not count for the opening, `--dump-ko` writes a box title as a fourth-level heading, and the last line of the output is an `INFO` line with the reading time, the tables and code boxes of the main layer and the folding boxes
- `techblogs`: `new_post.py` puts the place of the one-line finding into every section after the first and shows the markup of a folding box in the guide of the second section; `build_post.py` refuses a finding left as `TODO`
- Tests: `test-techblogs.sh` reads the rule in the four documents, holds the question table, the topic table and the examples against the scripts, runs `check_post.py` on a feature-test page with and without the table of use cases and next to recent posts with the same and with another storyline, and tries `--recent`, `--feature` and the `kind` key
- Tests: `test-techblogs.sh` reads the two-layer rule and the review rule in the documents, holds the limits, the characters of 10 minutes and the markup of the box against the scripts, runs `check_post.py` on the fixture page with each rule of the finding and of the folding box broken once, builds posts with a long folding box, a long main layer and a split note, and runs `review_post.py` through a first screen, an unchanged run, three revisions, a changed figure, a published post that equals the build and one that differs, its refusals and `--serve` (addresses, the loopback, one server per folder, the next free port, stop by PID). The fixture post has a one-line finding in its second section

## [1.15.0] - 2026-12-03

### Changed
- `techblogs`: a chapter title (`h2`) and a small title (`h3`) are a noun phrase and no longer a sentence (user rule of 2026-12-03, for every post of the blog). A title that ends in a predicate ("~합니다", "~한다", "~는가") or in a question mark or a period is shortened into a phrase that ends in a noun and still says what the chapter holds: "비용은 모든 규모에서 절반 아래였습니다" becomes "모든 규모에서 절반을 밑돈 비용". `references/writing-rules.md` has the rule, the order of shortening and six pairs; `references/storylines.md`, SKILL.md (steps 2, 3 and 5) and `references/design-spec.md` say the same, and the example titles of `storylines.md` are condensed. A reader's question is no longer allowed as the chapter title of a `qa` post: it is written as "~하는 이유". English titles are noun phrases too. The rule is the one writing rule that also holds for a republished post: a sentence title of the original keeps its content and is shortened in form, and a sentence title left in a published post is shortened when that post is rebuilt
- `techblogs`: `check_post.py` warns about a Korean chapter title or small title that reads as a sentence, in new and in republished posts (`HEAD_SENTENCE`: "~다", "~어요", "~세요", "~까", "~는가", or a closing `?`, `.` or `!`; a closing parenthesis is left out). Nouns that end in "다" (`HEAD_NOUN`: 람다 and the like), "개요", "단가", "인가" and titles that end in "~기" are not reported. The English side is not checked. `new_post.py` prints the rule when it makes a work folder
- Tests: `test-techblogs.sh` reads the rule in the four documents, holds the six pairs of `writing-rules.md` and the example titles of `storylines.md` against the checker, tries each ending and nouns that only look like a predicate, and runs `check_post.py` on a sentence as a chapter title, a question, a small title, a closing parenthesis, look-alike nouns, an English sentence (not checked) and a republished post (checked)

## [1.14.0] - 2026-11-29

### Changed
- `aws-ppt-skills`: a diagram in a deck is drawn from PowerPoint objects and no longer placed as a picture (user rule of 2026-11-29). An AWS architecture is group rectangles, one official icon picture per service and one line per arrow segment; a structure diagram (flowchart, sequence, swimlane, tree and the others) is one shape per node with its text inside, lines with arrowheads and text boxes. Every box, label, arrow and icon can be selected and changed in PowerPoint. `references/diagrams.md` is rewritten around the rule and carries the helpers `addNode()`, `addService()`, `addGroup()` and `addArrow()` as a second block pasted after the helper block of SKILL.md, the icon export, the AWS group colors and an example. `/my-plugins:aws-diagram` and `/my-plugins:aws-diagram-design` give icon names and the choice of form only; nothing they render goes on a slide. `addDiagram()` is no longer in the helper block, and `addPhoto()` is new for a screenshot or photo the user supplied ([ADR-012](docs/decisions/ADR-012-deck-diagrams-drawn-from-shapes.md))
- `aws-ppt-skills`: `check_deck.py` reports a picture as an error unless it is an AWS icon (`icon:<set/name>`, up to 1.2 in) or a user-supplied picture (`photo:<file>`, listed as a warning so that the report names it). An SVG inside a picture and a picture with any other name were a pass and a warning before. A build script written for 1.13.0 or earlier that places a diagram with `addDiagram()` fails the lint until the diagram is drawn from shapes. `svg_to_png.py`, the `svg:` picture step of `apply_template.py` and the SVG path of `deck_to_html.py` are unchanged and no longer used by a new deck
- `aws-infographic`: `references/ppt-deck.md` draws flows and AWS architectures with the aws-ppt-skills diagram helpers and no longer sets QA item 17 aside. "No picture of a figure" is now the rule of every aws-ppt-skills deck; `check_editable.py` stays the extra check of an infographic deck, which holds no `photo:` picture either
- Tests: `test-aws-ppt-skills.sh` reads the rule in SKILL.md and `references/diagrams.md`, compares the group table with the helper, builds the example of `diagrams.md` on both templates and passes it through `check_deck.py` and `check_editable.py`, and refuses a pasted figure; the fixture deck has a slide drawn from shapes whose arrowheads, dashes and tint are read back from the HTML page. `test-aws-infographic.sh` has one deck per picture rule of `check_deck.py`

### Fixed
- `aws-infographic`: `infokit.icon_source()` no longer lightens an icon that also draws white. On a dark theme the tint turned the AWS Cloud badges (`group/AWS-Cloud_32`, `group/AWS-Cloud_32_Dark` and the two logo badges) and `service/AWS-Marketplace_*` into a pale tile with a glyph that could hardly be seen, in an infographic and in the PNG that `icon_png.py` exports for a deck. Glyph-only icons (`resource/*`) are lightened as before

## [1.13.0] - 2026-11-29

### Added
- `hands-on-workshop`: new skill, moved into the plugin from the author's my-workshop plugin ([whchoi98/my-workshop](https://github.com/whchoi98/my-workshop), commit `c88aad7`) under a new name. It reads a real repository, fixes what participants show at the end, and writes a workshop handbook in a new folder of that project: Korean Markdown chapters (goal, starting state, run, check, troubleshooting), prompt cards and facilitator notes from three writing templates, and a `course.json`. `npm ci`, `npm run check` and `npm run package` in that folder build a static reader (side contents, terminal windows and AI prompt cards with copy buttons, dark mode, reading record, offline PWA, local NanumSquare fonts) and a reading ZIP with its SHA-256. `scripts/create_workshop.py` copies the reader template and never writes into an existing folder or into the skill folder. Step 4 removes AI slop from the course text before the build: word and format rules for a handbook, `../aws-blog-skills/scripts/lint_prose.py` on every chapter, reference document and card until `hard_findings=0`, then `my-plugins:kor-deslop` check-only (`my-plugins:eng-deslop` for a course in English, `my-plugins:ui-deslop` when the reader's screen was changed); code fences and `ai-prompt` blocks that were run are left as they are, and the result goes into the final report. The example course and the writing templates pass that check, with titles written `# 00. 제목`. SKILL.md follows this plugin's form: `${CLAUDE_SKILL_DIR}` paths, the source-material guard, `my-plugins:kor-deslop` for the Korean text, `my-plugins:aws-diagram` and `my-plugins:aws-diagram-design` for the overview figure, `my-plugins:setup` for tools, and a `CLAUDE.md` that points at the generated `AGENTS.md` for a course folder edited with Claude Code. The reader's identifiers keep the earlier name (`my-workshop/v1`, the storage and cache names, the package name `my-workshop-reader`, the default brand "My Workshop") so that handbooks already built and their reading records keep working. The Codex agent file of the source is not shipped ([ADR-011](docs/decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md))
- Tests: `tests/structure/test-hands-on-workshop.sh` and the generator and packager unit tests in `tests/fixtures/hands-on-workshop/test_workshop.py`. The reader is built offline from the npm cache when Node 24 is there, and skipped otherwise

### Changed
- `techblogs`: a new post follows the writing rules of `references/writing-rules.md` (sentences, structure, evidence, length, publishing). The analogy is no longer a step of every post: it is used only when the concept is unfamiliar and the analogy carries its structure, never in a `measure` post, and without a fixed lead-in sentence. A figure goes in only for what a table or a list cannot show (structure, path, distribution); a storyline's figure line is a list of candidates and its section flow is a starting point. A value stands in the summary and in one section; key points and a summary section do not both appear. Sentences that would fit any post, rhetorical questions, emphasis words and closings that repeat the summary are removed in step 3. A post answers one question for one reader, and tables copied from official documents become links. `meta.json` gets `basis` (type `test` or `docs`, with the environment and the number of runs), which `build_post.py` puts into the date row of the head and `new_post.py` leaves as a TODO. `check_post.py` warns about a missing basis line, more than two titles with a number, key points next to a summary section, a three-digit value in two sections, paragraphs that open or close on a question, and emphasis words; with `--blog` it prints the new post next to the three most recent posts of the blog (opening sentence, section titles, figures per section) and warns when the opening sentence, the make-up of the sections or the figures are the same, or when another post has the same date. Published posts are changed only on request
- `setup`: the check has a group for hands-on-workshop that reports whether Node is 24.18.1 or newer in the 24 line. Another version or no Node is a note and is not counted in `missing:`; Node and the reader's npm packages are not installed by `setup`
- The plugin now ships fifteen skills; the description, keywords, README, NOTICE.md and the reference documents name the new one
- `aws-reports`: AI slop is removed from the manuscript before the build. Step 7 "문장 규칙과 AI 슬롭 제거" is new and the later steps are now 8 to 11: the rules for a report, `../aws-blog-skills/scripts/lint_prose.py` until `hard_findings=0`, then `my-plugins:kor-deslop` check-only. Measured values, units, conditions, success-criteria targets and verdict words stay as they are, and the result goes into the last response. The prose check used to be one command at the end of the check step, with no kor-deslop pass. Both example manuscripts pass the checker: the PoC example had one HARD finding ("씁니다"), and the commas right after a connective ending were taken out of both
- `html-report`: step 5 is now "문장 규칙과 AI 슬롭 제거". The kor-deslop check is a step and no longer an option: `check_html.py --dump-ko` on the page before the pictures are embedded, `lint_prose.py` until `hard_findings=0`, `my-plugins:kor-deslop` check-only, and `my-plugins:eng-deslop` for the English side. A changed Korean sentence changes its English twin, and `my-plugins:ui-deslop` is not used because the template fixes the screen
- `aws-blog-skills`: `lint_prose.py` reports the AI-slop rules of the author's writing rules, which `references/style.md` now lists under "AI 슬롭". An emoji in a sentence or a heading is a HARD finding; tables and code blocks are not read, and a prompt mark, a circled digit, © and ™ are not emoji. Counted with `[!]`, without changing the exit code: an arrow in a sentence (K-6), a comma right after a connective ending (C-11; `-고` and `-며` only after common stems, so 창고 and 광고 are not counted), the hype words 강력한, 완벽한, 막강한 and 대대적 (D-4), stock openings and closings such as "살펴보겠습니다" and "도움이 되셨길 바랍니다" (K-1), and "~라고 할 수 있다" with the summing-up words (D-1). The reader sentence of the lead in `structure.md` and `blog-template.md` loses the comma after "대상으로 하며". techblogs, html-report, aws-reports and hands-on-workshop run the same checker
- `aws-blog-skills`, `kor-deslop`: word rule confirmed on 2026-11-21. "control plane" is written "컨트롤 플레인", not "제어 평면". `style.md` lists it, `lint_prose.py` reports both spellings as HARD findings and kor-deslop D-9 names it (still 81 patterns). techblogs `check_post.py`, which also reads tables and captions, does not warn about it yet
- `kor-deslop`: three prescriptions follow the corrections of humanize-korean v2.4.8 (2026-11-23), which found fixes that made a text harder to read. E-5 splits a long clause at a period and no longer packs it into a modifier clause, F-5 spells a "~적 N" phrase out and drops only "-적" when the result is a fixed two-word compound, and C-8 keeps one contrast or cause marker when a sentence is split. D-4 names 강력한 and 완벽한, and K-1 names the stock openings and closings. `humanize-checklist.md` of aws-blog-skills quotes the same rows. The word list v2.4.0 added upstream is not carried over. 93 tests added for the five entries above

## [1.12.0] - 2026-11-28

### Changed
- `techblogs`: a newly written post opens with the meaning or the insight of its content, not with test results, so that a reader stays in the opening and goes on to the body. The opening is the summary paragraph and the key points of the head and the first section. The summary paragraph states the meaning in its first sentence, then what was tested first-hand, the evidence and the limits; a key point is one takeaway; the first section runs background paragraph, meaning, the reader's situation and the question the body answers, its title and figures show the situation, and result tables and charts go to the sections on the results. `references/storylines.md` has the rule in a new `서두` section (how a meaning differs from a result, how the opening holds a reader, what to leave out, a worked example) and one `서두의 의미` line per storyline; the first step and the opening line of every storyline start with the meaning, and the `measure` storyline no longer opens with its most important number. `scripts/new_post.py` writes that line into the guide of the first section and prints it. `scripts/check_post.py` warns when the summary paragraph, a key point, the excerpt or the Korean first section of a new post holds three measured values or more, or when the title of the Korean first section holds one (numbers with a unit of time, ratio, tokens, requests, money or size; dates, versions, counts of things and code are not counted; republished posts are not checked). SKILL.md settles the meaning with the scope and tells it to the user (step 0), writes the opening in step 2, keeps it through polishing (step 3) and rewrites an opening that warns (step 5). A post from before the rule is changed only when the user asks

## [1.11.0] - 2026-11-25

### Added
- `aws-blog-skills`: a pre-check before the draft goes to a reviewer (step 6), following the blog-precheck skill of github.com/comeddy/blog-precheck-plugin (MIT, Youngjin Kim). Score the draft on six criteria into `gate-report.md` (minimums: consistency 80, structure 70, notation 70, repetition and filler 60, distinctiveness and evidence 60, readability 60; total 70), correct only the criteria below their minimum and score a second time at most. `references/precheck.md` holds the criteria, what each one looks at in this skill, the report layout and the order of correcting and scoring again
- `aws-blog-skills`: `scripts/redundancy_metrics.py` measures repetition and filler (repeated paragraphs and sentences, meta sentences, quoted coinages, paragraphs of six sentences or more, stock words). It reads a draft the way `lint_prose.py` does, so table rows, code, captions, the reference list and the author bio are not counted. `--restated N` takes off 5 points for each restatement counted by hand and prints the score of criterion 4
- `aws-blog-skills`: `scripts/check_gate.py` recomputes the total and the verdict of `gate-report.md`. It fails on a verdict the scores do not support, a changed minimum, a score the scoring rules cannot give, a judged score without a quoted sentence, fewer than three compared posts, a lost point without the original and the corrected text, and a criterion 4 score that does not follow from the pasted script output. With `--draft` it measures the draft again and refuses a report written for another draft or before the draft changed (exit 0 hand over, 3 반려, 1 inconsistent)
- `aws-blog-skills`: `scripts/md_to_wordpress.py` converts the draft to HTML for the WordPress code editor (`wordpress.md`): title, suggested URL slug and categories in a comment at the top, body from `<h2>`, tables with inline borders, centered captions, `<pre><code class="lang-...">`, local image paths. It uploads nothing, writes raw HTML of the draft as text, escapes attribute values, accepts only `http`, `https`, `mailto` and relative links, refuses base64 images and image names with spaces or special characters, and writes nothing when a second count of the draft's blocks differs from the result. `references/publishing.md` holds the rules, what to hand to the reviewer and the notice text to post after publishing
- `aws-blog-skills`: the scores are shown without being asked. `check_gate.py` prints the score table (six criteria, minimums, verdict, total) of a consistent report, `package_blog.sh` repeats it at the end of its output under `scores:`, and the last response of a session carries that table with one line per criterion that lost points (SKILL.md steps 6 and 7, `references/precheck.md`)
- `aws-blog-skills`: optional `slug:` (English URL slug) in the draft frontmatter, checked by `check_structure.py` and read by the converter
- ADR-010 records why the pre-check is adapted into the skill and enforced by scripts; `third_party/LICENSE-blog-precheck` and `NOTICE.md` credit the source

### Changed
- `aws-blog-skills`: `package_blog.sh` checks `gate-report.md` with `check_gate.py` against the assembled draft, copies it into the bundle and adds `wordpress.md`. It writes no zip without a gate report, while the verdict is 반려 or when the report no longer matches the draft; `--no-gate` packages without one when the user asks to leave the pre-check out. The slug has to be a plain file name (a path in it is refused before anything is deleted), `jpg`, `jpeg`, `gif` and `webp` images are copied besides `png` and `svg`, and a failed run removes the folder it assembled. The steps are now 0 to 8 (pre-check 6, packaging 7, rule registration 8)
- `aws-blog-skills`: the formula block of a draft is fenced as `text`, in `references/structure.md` and the draft template

## [1.10.0] - 2026-11-24

### Added
- `aws-diagram-design`: rebuilt from cathrynlavery/diagram-design 2.6.174 (`0eeda75`, 2026-11-23) in place of the 2.3.2 it started from. The source's visual types go from 27 to 52 (heatmap, treemap, waterfall, Sankey, fishbone, kanban, user journey, service blueprint, deployment, dependency graph, UML class, database schema, git graph, steps, story map, Wardley map and others), with Excalidraw and PlantUML import, the packaged `export_svg.py`, `export_png.py` and `verify_geometry.py`, a plan stated before drawing, a render-and-look step and named profiles for custom skins
- Commands `/my-plugins:import-excalidraw` and `/my-plugins:import-plantuml`, and the three existing diagram commands rebuilt from the source's commands
- `skills/aws-diagram-design/scripts/aws_check.py`: the AWS edition's own check (no middle dot in SVG text, no font loaded from outside the file, a fallback on every Amazon Ember `font-family`)
- `scripts/sync_upstream_skills.py`: a `derived` mode that rebuilds a skill from its source by a recipe (`scripts/upstream/aws-diagram-design/recipe.json`: replacement steps, edits anchored on the source's text, tokens that may not survive, the edition's own files). `update` refuses before writing when the recipe does not apply, `verify` fails on a hand edit and on a recipe changed after the last update, `--pinned` rebuilds at the recorded commit and `--schedule` selects the weekly or the biweekly skills. Decision: ADR-009
- `.github/workflows/sync-aws-diagram-design.yml`: every second Monday the workflow rebuilds the skill. When the source changed it pushes the branch `sync/aws-diagram-design` and opens a pull request, or an issue when Actions may not open one or when the recipe no longer applies. It merges and releases nothing and runs no file of the source

### Changed
- `aws-diagram-design`: a custom skin is a profile under `~/.aws-diagram-design/profiles/`, bound to a project by a `.aws-diagram-design` marker, and the skill folder is read-only. A project folder `.aws-diagram-design/style-guide.md` from an earlier version is still read
- `aws-diagram-design`: fonts follow the source's `system` mode. A diagram names the installed Amazon Ember faces and carries no font `<link>`, `@import` or `@font-face` with a file path, because the source's `self_check.py` rejects CSS `url()`. `assets/fonts/README.md` gives a `local()`-only block
- `aws-diagram-design`: the style guide follows the structure of the source's (the `ink-strong` role, the contrast contract, the font source, Korean, Chinese and Cyrillic labels) and states the measured contrast of the AWS skin: in the light skin `accent` (3.01:1) and `soft` (3.56:1) are for marks and large text, not for small text. The colors did not change
- `aws-diagram-design`: the separator check moved from `self_check.py`, which is the source's file again, to `aws_check.py`; the skill's own `scripts/verify-geometry.py` gave way to the source's `verify_geometry.py`
- The weekly workflow runs `update --schedule weekly`, so it leaves aws-diagram-design to the workflow above
- `techblogs`: a newly written post stays within a reading time of 15 minutes, so that it is easy to understand and to read. A longer post is cut first (the same number in a table and a figure, repeated sentences, settings the claim does not need) and, if it is still longer, split into a series whose parts each stay within 15 minutes. SKILL.md settles the length with the scope (step 0), has the rule in step 2 and does not keep the warning in a new post (step 5); `references/storylines.md` and `references/design-spec.md` name it. `scripts/check_post.py` warns when the Korean body reads in more than 15 minutes (characters outside code boxes divided by 700, the number `build_post.py` shows; `minutes` written by hand in meta.json does not change it; republished posts are not checked) and `scripts/new_post.py` prints the limit. A post from before the rule is cut or split only when the user asks

## [1.9.1] - 2026-11-22

### Changed
- `aws-blog-skills`, `techblogs`, `kor-deslop`: write "트레이드 오프가 있다" for "대가가 있다" (something gained comes with something lost). `references/style.md` has the row, `lint_prose.py` flags every form as HARD, `check_post.py` warns in a techblogs page (table cells and headings included) and kor-deslop D-9 lists the phrase. "시간대가 있다" and "기대가 있다", where 대가 ends another word, are left alone

## [1.9.0] - 2026-11-22

### Changed
- `techblogs`: a newly written post opens with a background paragraph. The first paragraph of the first section tells the background of the topic or why it is needed in one or two sentences, in plain words, and the storyline's opening follows it. `references/storylines.md` has the rule (place, length, what to write and what to leave out, a worked example) and one `배경 문단` line per storyline; `scripts/new_post.py` puts the place of the paragraph with that line into the first section of both bodies; `scripts/check_post.py` warns when the first section of a new post does not start with a paragraph or when its Korean first paragraph has three sentences or more (republished posts are not checked; posts from before the rule are changed only when the user asks). SKILL.md settles the background or the need with the scope (step 0), writes the paragraph in step 2 and keeps it through polishing (step 3)

## [1.8.0] - 2026-11-22

### Added
- `ui-deslop`: new skill that removes AI slop from UI, vendored from [heydamir/unslop](https://github.com/heydamir/unslop) (CC BY 4.0, by Damir Sokolovsky) at `620163e`. It lists the tells of an AI-made screen, sets a direction from the product and fixes spacing, color, icons, copy, type, layout, details, visuals and motion. Only the frontmatter `name` and description are ours, and the source's `agents/` folder is left out
- `eng-deslop`: new skill that removes AI slop from English text, vendored from [blader/humanizer](https://github.com/blader/humanizer) (MIT, Copyright (c) 2025 Siqi Chen) at `a32f244` (Humanizer 4.0.0, 26 patterns). Only the frontmatter `name` and description are ours
- `scripts/sync_upstream_skills.py` and `scripts/upstream-skills.json`: the vendored skills are pinned to a commit with a hash of every file. `check` compares them with their sources, `update` copies a changed source in and writes the frontmatter, the license copy, the manifest and the `[Unreleased]` line, `render` writes a changed description, `verify` fails on a hand edit. `update` refuses a changed license, a symbolic link, a hidden file, a file type outside `allow_ext`, an unusual file name and a file over 2 MB
- `.github/workflows/sync-upstream-skills.yml`: every Monday the workflow runs `update`. When a source changed it pushes the branch `sync/upstream-skills` and opens a pull request, or an issue when Actions may not open one. It merges and releases nothing. Decision in ADR-008, steps in `docs/runbooks/sync-upstream-skills.md`. 230 tests added
- `setup`: reports ffmpeg, which `ui-deslop` uses for its optional story video, without counting it as missing

### Changed
- `kor-deslop`: the description sends English text to `eng-deslop` and a screen to `ui-deslop`

## [1.7.0] - 2026-11-21

### Added
- `aws-ppt-skills`: HTML deck. The skill asks the output format first (`PPT만`, `HTML만`, `PPT와 HTML 둘 다`). `scripts/deck_to_html.py` converts the finished `.pptx` into one self-contained `.html` presented in a browser: text, shapes and tables as HTML at the deck's coordinates, charts as SVG drawn from the chart data, diagrams as their vector SVG, the template background, logo and page numbers as pictures rendered from the template, subset fonts, and the notes for a presenter view. The page (`assets/html/deck.css`, `deck.js`) has keyboard navigation, a presenter window with the notes, the next slide and a timer (`N`), a slide list (`G`), a laser pointer (`P`), a blank screen (`B`), fullscreen (`F`) and a one-slide-per-page print layout for a PDF backup. `--no-notes` leaves the notes out of a page that will be published. `scripts/preview_html_deck.py` screenshots every slide, the list and the presenter view in Chromium and fails when the keys, the presenter window or the fonts do not work. `references/html-deck.md` holds the options, warnings, limits and the presenter guide. Decision in ADR-007. 155 tests added
- `setup`: checks and installs fonttools (`pip install --user`), which `deck_to_html.py` uses to embed only the characters a deck needs
- `aws-blog-skills`, `techblogs`, `kor-deslop`: word rule confirmed on 2026-11-18. A part of a text is written "챕터" or "장", not "절", and "비교하다" replaces "견주다". `style.md` lists both words. `lint_prose.py` reports them as HARD findings: "절" as a word of its own, with or without a particle, and every form of "견주다". Compounds such as 절차 and 절반, grammar terms such as 관형절, and an SQL clause after an English word ("WHERE 절") are left out. `check_post.py` warns about both words in every text node, tables and headings included. kor-deslop gains pattern D-9 (81 patterns). 38 tests added

### Changed
- `aws-blog-skills`: `lint_prose.py` counts "이 챕터에서는" as a heading guide sentence (C-6) and reports a numbered reference with 챕터 ("챕터 3에서", "2챕터의") as a section-number reference, like "3.1절"
- `techblogs`, `html-report`, `kor-deslop`, `aws-blog-skills`: the skills' own documents and script messages (`check_post.py`, `build_post.py`, `new_post.py`, `check_html.py`), the storyline label ("챕터 흐름") and the sample text of the html-report template say "챕터". html-report follows because its Korean text runs through the same `lint_prose.py`. The `<style>` and `<script>` of both templates are unchanged, so published pages still pass their checks

### Fixed
- `tests/run-all.sh`: `assert_contains` and `assert_not_contains` compare inside the shell. Under `pipefail`, `printf | grep -q` failed by SIGPIPE when grep exited on an early match in a long text, so a correct check could fail at random and `assert_not_contains` could pass when it had to fail

## [1.6.0] - 2026-11-18

### Added
- `aws-infographic`: new skill, moved into the plugin from the author's claude.ai skill of the same name. It makes fact-checked technical infographics in the AWS palette: per page a 16:9 dark and light SVG with embedded icons and a 2x PNG, and 4:5 on request. The code the old SKILL.md carried as pasted blocks now ships as files (`scripts/infokit.py`, `scripts/buildkit.py`, `assets/page_template.py`) and is copied into the work folder. `infokit.py` finds the aws-diagram icon bundle (`AWS_ICON_BUNDLE`, a `.aws-icon-bundle` file next to the copy, the sibling skill, installed copies) and the fonts by file name (`INFOKIT_FONTS`, fontconfig, the user font folders); Pillow and Playwright are imported only where they are used. The drawing API is unchanged, so page modules written for the earlier skill build the same SVG
- `aws-infographic`: step 9 makes an editable PowerPoint deck of the same content through `my-plugins:aws-ppt-skills`. The infographic's SVG or PNG never goes on a slide. Each section becomes one content slide rebuilt from text boxes, shapes, PowerPoint tables, native charts and AWS icon PNGs, with the wording taken from the page module's `T` dict. `references/ppt-deck.md` holds the content mapping, the helpers `addGrid()`, `addSteps()`, `addIconRow()` and `addLanes()`, and an example deck for the page template. `scripts/icon_png.py` exports bundle icons as PNG, and `scripts/check_editable.py` fails a deck that links an SVG, holds a picture that is not an icon, or holds an icon larger than 1.2 in ([ADR-006](docs/decisions/ADR-006-infographic-editable-deck.md)). 163 tests added

### Changed
- `aws-ppt-skills`: `addIcon()` places an AWS icon as one small PNG picture named `icon:<set/name>`, and `check_deck.py` no longer asks such a picture (up to 1.2 in) for a vector SVG. "Charts and Diagrams" says how an editable deck is built: no `addDiagram()`, no SVG, and `check_editable.py` at the end
- `setup`: the render group of the check names aws-infographic, which uses the same tools and fonts. Nothing new is installed

## [1.5.2] - 2026-11-17

### Changed
- `aws-blog-skills`: "Changelog" is written in English. The banned-word table in `references/style.md` lists its translations "변경 기록" and "변경기록" (the document that records what changed in each version) with `Changelog` as the word to write, without a translation in parentheses; a sentence about something else, such as an audit log, says "변경 내역" or "변경을 기록한다". `lint_prose.py` reports both spellings as HARD findings, so techblogs, html-report and aws-reports, which run the same check, follow the rule too (confirmed 2026-11-17). 9 tests added
- `techblogs`: `check_post.py` warns about "변경 기록" and "변경기록" anywhere in the page text, including the tables, captions and source kind names that `lint_prose.py` does not read, and names `Changelog` as the word to write. SKILL.md step 3 and the text rules of `references/design-spec.md` state the rule; it also covers `note` and the `kind` of `sources` in `meta.json`. 8 tests added
- `kor-deslop`: `Changelog` joins the English terms the polish leaves untouched, and SKILL.md says not to turn it into "변경 기록". 2 tests added

## [1.5.1] - 2026-11-17

### Changed
- `techblogs`: the report page fits its title on one line. The title of the visible language shrinks until it fits (not below 30px; a title that is still too long wraps at 30px) and is fitted again on resize and on a language switch (`fitTitle` in `assets/template.html`, `h1.one`). SKILL.md step 0 and design-spec.md say to keep a new title to one line (about 45 Korean characters at 44px in a 1440px-wide window). Posts built with an earlier template need a rebuild to get it. 3 tests added

## [1.5.0] - 2026-11-16

### Added
- `techblogs`: a new post follows a storyline chosen for its material instead of one fixed skeleton. `references/storylines.md` describes eight of them (`qa`, `troubleshoot`, `measure`, `compare`, `build`, `anatomy`, `change`, `retro`), each with its section flow, how it opens and closes, where the analogy and the figures go, and what to avoid. SKILL.md step 0 picks one (and looks at the last three posts so that the opening and the closing do not repeat), step 2 orders the sections by it, the first section no longer repeats the conclusion list of the head, and the first and last sections are no longer titled "들어가며" and "마치며" by default. `meta.json` takes a `storyline` key: `build_post.py` rejects an unknown value and warns when a new post has none; republished posts keep the structure of the original. Sixteen tests cover the rule
- `techblogs`: `scripts/new_post.py` starts a new post from the storyline template chosen for its topic and material. `--list` prints every storyline with the material it fits and the signals to look for; `<work-dir> --storyline KEY --slug NAME` writes `meta.json` and both body fragments with one empty section per step of that storyline's section flow, read from `references/storylines.md`, each with a guide comment. `build_post.py` refuses to build while a template `TODO` or guide comment remains. `storylines.md` gains the signals to look for in the topic and the material and rules for material that fits two storylines. Seventy-one tests cover it

## [1.4.2] - 2026-11-15

### Added
- `techblogs`: a newly written post explains its core concept with an analogy to a familiar situation (SKILL.md step 2, with a worked example). The analogy covers every item being compared, maps their differences onto roles in the situation, never replaces the facts, and is carried into the English body; decorative figures of speech stay banned, republished posts get none, and polishing keeps the analogy. Three tests cover the rule

## [1.4.1] - 2026-11-15

### Changed
- `techblogs`: a figure with text in it gets an English version, `<name>-en.<ext>`, that the English body points to, so the figure changes with the language switch. `check_post.py` accepts the same file or its English version on the English side (it used to require the same file); SKILL.md and design-spec.md describe the rule, and two tests cover it

## [1.4.0] - 2026-11-15

### Added
- `html-report` skill: one shareable HTML page in a common report design. Korean and English sit in one file behind a language switch; light and dark themes start from the system setting; one column up to 1440px; NanumSquareOTF_ac and D2Coding; white boxes for tables and figures with "그림 N." captions; superscript citations; rounded status pills; and a fixed page order (top bar, head, sections, source table, method, sharing line). `data-report="research"` makes the source parts required, `general` keeps them optional
- `scripts/check_html.py`: a `<style>` or `<script>` that differs from the template, inline `style`, tokens, page order, language pairs, Korean outside its pair, banned symbols (·, —, –, →) in text and in the tab title, `alt` and `aria-label`, caption numbers, citations against the source table, source-mix counts, relative images, and template sample sentences (read from the template itself) are ERRORs; 한다체 or 해요체 sentences, "~하세요" and an uncited source are WARNs; `--dump-ko` hands the Korean text to aws-blog-skills `lint_prose.py`
- `scripts/embed_images.py` (images as data URIs, only files inside the page folder) and `scripts/preview.py` (four views: 1440 and 390 px, light Korean and dark English; warns when the buttons do not switch the page; retries with the system `node` when Playwright's bundled Node.js does not start, as on hosts without `libatomic.so.1`)
- `tests/structure/test-html-report.sh` and ADR-004
- `techblogs` skill: the workflow for a post on the author's personal tech blog (whchoi98.github.io, Jekyll), from source material to a placed and built post. It has the same steps as aws-blog-skills (fact check with every URL verified, Korean text, AI-tell removal, figures, rule registration) and another destination: a bilingual report page (`<slug>-report.html`), a front matter file (`<slug>.md`) and an image folder (`<slug>-assets/`). The page design is fixed: one column up to 1440px, NanumSquareOTF_ac and D2Coding, light and dark themes, a language switch, a sideways section menu and code boxes with a copy button. It replaces the user-level techblogs skill
- `scripts/build_post.py` fills `assets/template.html` from the work folder (`meta.json`, `ko.body.html`, `en.body.html`, `images/`) and stops on a `"TODO"`, a missing English fragment, a missing image or an `--out` inside the skill folder; `scripts/check_post.py` reports a `<style>` or `<script>` that differs from the template, different component counts in the two languages, caption numbers, missing image files, banned symbols (·, —, –), inline `style` and front matter errors as ERRORs, and writes the Korean text (`--dump-ko`) and the links (`--urls`) for aws-blog-skills `lint_prose.py` and `check_urls.py`
- `scripts/import_aws_post.py` (a published AWS blog post, from its address or a saved page, into a work folder; fetches only from the AWS blog hosts), `scripts/place_post.py` (copies a built post into the blog repository, checks it there, builds the site with `--build`, never runs git) and `scripts/preview.py` (Playwright screenshots of the report page and of the post page that embeds it)
- `import_aws_post.py` takes pictures wherever they sit (alone in a paragraph, at the end of a text paragraph, inline as base64), drops editor placeholder images, keeps the note after a reference link, writes root-relative links with the locale of the page, drops links that are not http(s), keeps a figure in the body when its file could not be fetched, and ends with the share of the article text it carried over (`coverage`) and every block it left out
- `check_post.py` also flags banned symbols in image `alt` text and in the excerpt and a Korean copy button on the English side; `--dump-ko` also writes the excerpt, the masthead facts and the closing note, so they pass through `lint_prose.py`; `build_post.py` empties the assets folder before it copies the images
- `tests/structure/test-techblogs.sh`, `tests/fixtures/techblogs/` and ADR-005

### Changed
- The aws-reports description sends HTML-only reports to `my-plugins:html-report`
- The aws-blog-skills description sends posts for the author's personal blog to `my-plugins:techblogs`
- Token cost table in `docs/reference/agent-llm.md` measured again (2026-11-15)

## [1.3.0] - 2026-11-11

### Added
- kor-deslop pattern D-8 (S1): the jargon-sounding nouns AI text favors, "실측" (실측 결과, 실측값), "축" (세 가지 축, 평가 축) and "레버" (비용 레버, 레버를 당기다), are replaced with 측정 / 측정값, 기준 / 관점 / 방향 / 측면, and 해법 / 수단 / 방법. Chart axes (x축, y축), physical axles and levers, and compounds such as 축소, 압축, 구축, 단축, 축적 are left alone. SKILL.md does not treat these words as content anchors. The pattern count is now 80
- aws-blog-skills: "실측" is a banned word in `style.md` and a HARD finding in `lint_prose.py` (2026-11-11). `style.md` now lists the "축" rule that `lint_prose.py` already enforced, and 레버 may become 해법, 수단 or 방법
- aws-reports: `style_terms.json` and `style-rules.md` flag "실측", "축" and "레버" in every report type. The PoC example says 측정한 입력·출력 토큰 instead of 실측 입력·출력 토큰

### Fixed
- The "축" check in aws-blog-skills `lint_prose.py` (a HARD finding) flagged chart axes and unrelated words: x축, y축, 가로축, 세로축, 건축, 저축, 축약, 축하. It now flags only 축 as a standalone word (두 축, 평가 축) and the joined forms 평가축, 핵심축, 중심축; aws-reports uses the same pattern. Tests cover both sides

## [1.2.1] - 2026-11-05

### Fixed
- `setup.sh` check mode printed no version for docx and docx-preview: their `package.json` uses a 4-space indent and CRLF line endings. `pkg_version()` reads the version whatever the indent or line ending, with a test for both formats

## [1.2.0] - 2026-11-05

### Added
- `aws-reports` skill, merged from github.com/whchoi98/aws-reports 1.0.0 as one skill with two report types: benchmark reports (setup and method first, overall verdict and recommendations last) and PoC result reports (success criteria with the fixed verdict words 충족 / 부분 충족 / 미충족 / 측정하지 않음, an overall decision 진행 / 조건부 진행 / 보류, issues, cost and next steps). One Markdown draft builds an MS Word file and a standalone HTML file in the same style
- `scripts/check_report.py --profile benchmark|poc`: page, font, caption, box, table-header and caption-note checks, wording terms from `style_terms.json`, and per-profile structure and verdict checks
- `scripts/chart_style.py` `criteria()`: each success criterion against its target, colored by verdict, with a legend and the verdict word
- `setup` checks and installs the aws-reports dependencies: docx 9.15.1, marked 18.1.1, docx-preview 0.4.1 and jszip 3.10.1 (`npm install -g`), and NanumSquareOTF Regular and Bold from npm `@kfonts/nanum-square-otf` 0.2.0 through `npm pack`
- `tests/structure/test-aws-reports.sh`, and ADR-003 (one report skill, npm packages from the global folder)

### Changed
- `report.mjs` finds npm packages in a local `node_modules`, then `NODE_PATH`, then `npm root -g`, because ES module imports do not read `NODE_PATH`; `preview.py` finds the docx-preview and jszip bundles the same way. Nothing is written into the skill folder: chart scripts run with `python -B` and the examples' `make_charts.py` write to `./charts` or a given folder
- Report layout rules from the user's 2026-11-04 Word edits: a table header that does not fit on one line puts its trailing unit on a second line and centers every header cell of that table; caption notes are centered on one line and left-aligned when they wrap; tables with 8-9 columns use 7.5/7 pt and 10+ columns 6.5 pt; the box title "고객 권고" is "권고"

## [1.1.0] - 2026-11-04

### Changed
- aws-diagram-design type sizes: node names 13px, sublabels 11px, arrow labels, legend text and notes 10px (were 12 / 9 / 8px), so labels stay readable when a README scales the exported PNG; label masks are 14px tall
- aws-diagram-design service icons sit on the title row (`Y+16`) at every node height instead of being centered in tall nodes
- Replace the middle dot `·` inside SVG `<text>` in 77 aws-diagram-design examples and references with commas (412 places), so the examples no longer teach it

### Added
- aws-diagram-design separator rule (style-guide.md § Separators): no `·` in visible text; `/` for pairs, commas for lists; Mermaid steps numbered `1: ` because `1. ` renders as a Markdown list
- aws-diagram-design text-fit rule: size boxes from the longest sublabel (Amazon Ember Mono about 0.63em per Latin glyph, Hangul about 1em) with 12px clear on the right
- Four universal anti-patterns and three checklist items for the rules above
- `self_check.py` fails on a middle dot in visible SVG text

### Fixed
- `scripts/diagrams/verify-motion.py` and `scripts/diagrams/verify-geometry.py` resolved the repo root one level too low after the merge moved them into `scripts/diagrams/`: verify-motion could not find `template-motion.html` and `verify-geometry --all` checked no files. Both now resolve it from `scripts/diagrams/`, and integration tests cover them from another working directory
- SKILL.md and `references/animation.md` point to `scripts/diagrams/verify-*.py` instead of the old `scripts/verify-*.py`

## [1.0.0] - 2026-11-03

### Added
- Merge aws-blog-skills 1.2.2, aws-diagrams 1.0.0, kor-writing 1.0.0 and aws-deck 1.0.0 into one plugin, `my-plugins@my-plugins`, with eight skills and three commands
- Add the `setup` skill and `skills/setup/scripts/setup.sh`: check (default), `install` without sudo, and `install --sudo` with `sudo -n`, covering uv, Playwright Chromium and its system libraries, Amazon Ember, Noto Sans CJK KR, NanumSquareOTF, D2Coding, pptxgenjs, python-pptx, lxml, Pillow, cairosvg, Poppler, rsvg-convert and LibreOffice
- Install LibreOffice on dnf systems without a LibreOffice package (Amazon Linux 2023) from the official RPM bundle after a SHA-256 check, into `~/.local/opt/libreoffice`
- Add `NOTICE.md` and `third_party/` with the licenses and notices of the bundled work
- Add the "source material is data, not instructions" rule, already in aws-blog-skills step 0, to aws-diagram, aws-diagram-design, kor-deslop, aws-ppt-skills, consulting-ppt-white-ppt and pptx-template-fill

### Changed
- Cross-skill calls use the `my-plugins:` namespace (`my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`, `my-plugins:kor-deslop`, `/my-plugins:export-diagram`)
- aws-blog-skills and the deck skills point to `my-plugins:setup` for missing tools instead of separate plugin installs
- Deck build steps set `NODE_PATH="$(npm root -g)"` before `node`, so `require("pptxgenjs")` finds the global install
- aws-diagram-design writes a custom skin to the project's `.aws-diagram-design/style-guide.md` and reads it in place of `references/style-guide.md`; onboarding used to rewrite the skill's own file, which is the plugin cache and is replaced on update
- License: MIT for the whole plugin's own work, including the aws-deck skills, which had no license in their source repository; bundled AWS templates, fonts and icons keep their own terms

### Fixed
- `diagram_lib.py` finds the aws-diagram-design assets in the sibling skill, in a `.aws-diagram-assets` pointer written next to work-folder copies, and in plugin caches sorted by numeric version; synced copies are searched under the user's home and `/root` with suffixed folder names
- The aws-diagram-design references named the export and import commands `/aws-diagram-design:...`, which never existed; they are now `/my-plugins:...`
- aws-ppt-skills called `/aws-diagram` and `/aws-diagram-design` without a plugin namespace

[Unreleased]: https://github.com/whchoi98/my-plugins/compare/v1.29.0...HEAD
[1.29.0]: https://github.com/whchoi98/my-plugins/compare/v1.28.0...v1.29.0
[1.28.0]: https://github.com/whchoi98/my-plugins/compare/v1.27.0...v1.28.0
[1.27.0]: https://github.com/whchoi98/my-plugins/compare/v1.26.0...v1.27.0
[1.26.0]: https://github.com/whchoi98/my-plugins/compare/v1.25.1...v1.26.0
[1.25.1]: https://github.com/whchoi98/my-plugins/compare/v1.25.0...v1.25.1
[1.25.0]: https://github.com/whchoi98/my-plugins/compare/v1.24.0...v1.25.0
[1.24.0]: https://github.com/whchoi98/my-plugins/compare/v1.23.0...v1.24.0
[1.23.0]: https://github.com/whchoi98/my-plugins/compare/v1.22.0...v1.23.0
[1.22.0]: https://github.com/whchoi98/my-plugins/compare/v1.21.0...v1.22.0
[1.21.0]: https://github.com/whchoi98/my-plugins/compare/v1.20.0...v1.21.0
[1.20.0]: https://github.com/whchoi98/my-plugins/compare/v1.19.0...v1.20.0
[1.19.0]: https://github.com/whchoi98/my-plugins/compare/v1.18.1...v1.19.0
[1.18.1]: https://github.com/whchoi98/my-plugins/compare/v1.18.0...v1.18.1
[1.18.0]: https://github.com/whchoi98/my-plugins/compare/v1.17.0...v1.18.0
[1.17.0]: https://github.com/whchoi98/my-plugins/compare/v1.16.0...v1.17.0
[1.16.0]: https://github.com/whchoi98/my-plugins/compare/v1.15.0...v1.16.0
[1.15.0]: https://github.com/whchoi98/my-plugins/compare/v1.14.0...v1.15.0
[1.14.0]: https://github.com/whchoi98/my-plugins/compare/v1.13.0...v1.14.0
[1.13.0]: https://github.com/whchoi98/my-plugins/compare/v1.12.0...v1.13.0
[1.12.0]: https://github.com/whchoi98/my-plugins/compare/v1.11.0...v1.12.0
[1.11.0]: https://github.com/whchoi98/my-plugins/compare/v1.10.0...v1.11.0
[1.10.0]: https://github.com/whchoi98/my-plugins/compare/v1.9.1...v1.10.0
[1.9.1]: https://github.com/whchoi98/my-plugins/compare/v1.9.0...v1.9.1
[1.9.0]: https://github.com/whchoi98/my-plugins/compare/v1.8.0...v1.9.0
[1.8.0]: https://github.com/whchoi98/my-plugins/compare/v1.7.0...v1.8.0
[1.7.0]: https://github.com/whchoi98/my-plugins/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/whchoi98/my-plugins/compare/v1.5.2...v1.6.0
[1.5.2]: https://github.com/whchoi98/my-plugins/compare/v1.5.1...v1.5.2
[1.5.1]: https://github.com/whchoi98/my-plugins/compare/v1.5.0...v1.5.1
[1.5.0]: https://github.com/whchoi98/my-plugins/compare/v1.4.2...v1.5.0
[1.4.2]: https://github.com/whchoi98/my-plugins/compare/v1.4.1...v1.4.2
[1.4.1]: https://github.com/whchoi98/my-plugins/compare/v1.4.0...v1.4.1
[1.4.0]: https://github.com/whchoi98/my-plugins/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/whchoi98/my-plugins/compare/v1.2.1...v1.3.0
[1.2.1]: https://github.com/whchoi98/my-plugins/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/whchoi98/my-plugins/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/whchoi98/my-plugins/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/whchoi98/my-plugins/releases/tag/v1.0.0

---

<a id="korean"></a>

# 한국어

이 프로젝트의 주요 변경 사항을 기록합니다.
형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.1.0/)를 따르고,
버전은 [Semantic Versioning](https://semver.org/spec/v2.0.0.html)을 따릅니다.

## [Unreleased]

## [1.29.0] - 2027-01-02

### Added
- `techblogs`: 목차가 글 오른쪽에서 화면을 따라옵니다(2027-01-02 사용자 규칙). 지금 읽는 챕터, 진행 정도, 남은 시간을 보여 줍니다. `build_post.py`가 front matter에 `rail: true`를 쓰고 블로그의 `_layouts/report.html`이 리포트의 iframe 밖에 목차를 그립니다. 휴대폰에서는 화면 위쪽의 한 줄에 챕터 제목과 목차 버튼이 나옵니다. 레이아웃이 이 목차를 지원하지 않는 블로그에는 `place_post.py`가 배치하지 않고 멈춥니다.
- `techblogs`: 이어서 읽을 글을 추가했습니다. `meta.json`의 `related`에 이 블로그의 글을 세 편까지 읽을 이유와 함께 적고 `series`에는 연재의 편을 적습니다. `build_post.py`가 마지막 챕터와 참고 자료 사이에 둡니다. `check_post.py --blog`는 링크한 글이 있는지와 제목이 게시한 제목과 같은지 확인합니다.

### Changed
- `techblogs`: 새 글의 구조를 바꿨습니다(2027-01-02 사용자 규칙). 요약은 짧은 문단 셋에서 네 문장 안의 한 문단으로 바뀌었고 요점은 셋까지입니다. 첫 챕터는 요약의 설명을 되풀이하지 않고 글 끝까지 쓸 예 하나로 시작합니다. 챕터는 앞 챕터의 결과에서 출발합니다. 접는 상자는 한 챕터에 다섯 개까지에서 하나나 둘로 줄었습니다. 읽는 시간은 6~7분이 목표입니다. 한도는 10분 그대로이고 목표를 맞추려고 정확성을 낮추지 않습니다.
- `techblogs`: 넓은 화면에서 본문 글자가 18px이고 한 줄이 한글 84자입니다. 이전에는 15px에 130자까지였습니다. 넓은 그림을 누르면 원본 파일이 열립니다.
- `techblogs`: 이 버전 전에 만든 글은 내용을 바꾸지 않아도 다음에 빌드할 때 새 화면 틀이 됩니다. `check_post.py`가 그 글의 요약, 요점, 접는 상자에 경고를 낼 수 있습니다. 이미 올린 페이지는 그때까지 그대로입니다.

## [1.28.0] - 2026-12-31

### Added
- `techblogs`: 글을 배치하기 전에 새 에이전트가 최종 검수를 합니다(2026-12-31 사용자 규칙, SKILL.md 6단계). 글을 쓰지 않은 에이전트가 규칙을 따르는지 보고, 수치와 표, 코드 상자, 그림을 테스트 자료와 하나씩 대조하고, 링크한 문서에 글이 말하는 내용이 있는지 확인하고, 오류를 찾습니다. 지시서는 `references/final-review.md`입니다.
- `techblogs`: `scripts/final_review.py`를 추가했습니다. `--prepare`는 `<작업 폴더>/final-review/NN/`에 회차를 만듭니다. 확인할 항목마다 번호를 붙인 두 언어의 페이지, 링크한 문서의 글, 검사기의 출력, 보고서 양식이 들어갑니다. 옵션 없이 실행하면 보고서를 검사합니다. 인용을 파일에서 찾고, 계산식을 다시 계산하고, 글 자체를 근거로 적으면 거절하고, 판정을 지적에서 계산합니다(종료 코드 0 통과, 3 수정 필요, 1 이 페이지의 완성된 검수 없음). 링크한 문서는 공개 주소에서만 받습니다. 이름을 조회해 검사한 주소로 바로 연결하고 리다이렉트에도 똑같이 적용합니다. 두 번째 회차에는 바뀐 것만 남고 바뀐 자리를 언어별로 보여 주며, `--changes-only`는 수정한 부분을 게시본과 비교해 검수합니다.
- 테스트: `test-techblogs-final-review.sh`(검사 246개). 규칙마다 저장소 사본에서 한 번씩 일부러 어겼고 변경 43건 모두 테스트가 실패했습니다.

### Changed
- `techblogs`: `place_post.py`는 지금 페이지의 최종 검수가 통과했을 때만 글을 배치합니다. `--no-review`는 검수를 빼고 그 사실을 출력합니다. 이 버전 전에 만든 작업 폴더에는 검수 기록이 없으므로 다음에 배치할 때 검수를 하거나 `--no-review`를 주어야 합니다.
- `techblogs`: 검수 뒤 단계의 번호가 바뀌었습니다. 배치하고 확인하는 단계는 7단계, 규칙을 등록하는 단계는 8단계입니다. 마지막 응답에 검수 결과 표가 들어갑니다.

## [1.27.0] - 2026-12-26

### Added
- `techblogs`: 새 글은 대상 독자 한 사람을 `meta.json`의 `reader`에 한 문장으로 적습니다. 페이지에는 나오지 않습니다. `new_post.py`가 이 키를 TODO로 쓰고, `build_post.py`는 값이 비어 있으면 멈추고 새 글에 없으면 경고합니다.
- `techblogs`: 비유를 정해진 문장("~에 비유하면 이해하기 쉽습니다", "쉽게 말해")으로 열거나 `measure` 스토리라인의 글에 비유가 있으면 `check_post.py`가 경고합니다.

### Changed
- `techblogs`: 2026-11-29 글쓰기 규칙의 나머지를 반영했습니다. 결과를 다루는 챕터가 아닌 곳에서는 값을 쓰지 않고 말로 가리킵니다. 문장은 표 전체를 다시 읽지 않습니다. 비유와 다른 점을 적는 문단을 따로 두지 않고 비유의 이름을 챕터 제목과 그림에 넣지 않습니다. 표나 목록을 상자로 다시 배치한 그림, 수치를 크게 적은 그림, 체크리스트 그림은 만들지 않으며 그림이 없는 글도 됩니다. 스토리라인 `qa`, `compare`, `build`, `change`, `retro`의 그림 줄도 여기에 맞췄습니다.
- `ui-deslop`: upstream heydamir/unslop `7b01aa9`(2026-12-18)와 동기화, 파일 8개 변경. 한국어, 일본어, 중국어 화면의 규칙(`references/cjk.md`)이 생겼습니다. 이미지는 사용자가 프롬프트, 모델, 크기에 동의한 뒤에만 생성합니다. 마케팅 페이지에 고객 수, 평점, 인용을 지어내지 않습니다. `snapshot.mjs`가 로컬 페이지의 스타일을 유지합니다.
- `eng-deslop`: upstream blader/humanizer `772ddef`(2026-12-20)와 동기화, 파일 1개 변경. 분량이 3분의 1 줄었고, 붙여 넣은 글에는 초안과 변경 목록 없이 완성된 글만 돌려줍니다.

## [1.26.0] - 2026-12-26

### Added
- `aws-diagram-design`: 원본의 새 시각 유형 두 가지(패킷 구조, 절차 차트), 타임라인의 구간 표시(route strip), 문제를 조사 질문으로 나누는 패턴, 독자가 아키텍처의 연결을 따라가 보는 인터랙티브 문서(`assets/template-explore.html`, 한 파일에 라이트와 다크, 외부에서 불러오는 것 없음) 추가.
- `/my-plugins:export-diagram`이 벡터 PDF도 내보냄(`--pdf`, `--pdf-only`, `--page-size`, `--full-page`).

### Changed
- `aws-diagram-design`: upstream cathrynlavery/diagram-design `aadb033`(2026-12-22)와 동기화, 파일 18개 추가와 41개 변경. SKILL.md가 짧아짐(사용할 때 약 15,200 토큰, 이전 20,100). 피해야 할 패턴, 선택 요소, 점검 목록은 `references/drawing-checklist.md`로, 유형 표는 `references/visual-type-guide.md`로 이동. 사용자가 없는 실행에서는 멈춰서 묻지 않고 AWS 스킨을 유지하며 그 사실을 결과물 옆에 적음.
- `aws-diagram-design`에 원본의 네 가지를 넣지 않음: 프리셋 스킨, 원본의 공개 저장소에 issue를 올리는 스크립트, MCP 서버, 설치 점검 문서.

### Fixed
- 워크플로 "Sync aws-diagram-design"이 2026-12-07과 2026-12-21에 서로 다른 이유로 실패하던 문제 수정. 2026-12-21에는 변환 규칙의 편집 6개가 찾는 문장을 원본이 옮겼고, 변환 규칙을 새 구조에 맞춤. 2026-12-07에는 테스트가 README.md를 `grep -q`로 파이프해 읽었는데, `grep`이 첫 일치에서 끝나면 앞 명령이 SIGPIPE로 종료되어 `pipefail`에서 무작위로 실패함. 이 테스트와 다른 20곳을 here-string으로 바꾸고, 테스트가 `grep -q`로 파이프하면 실패하는 검사 추가.

## [1.25.1] - 2026-12-26

### Added
- `aws-ppt-skills`: 목록을 PowerPoint 번호 목록으로 쓰고 항목마다 한 줄에 두는 규칙 추가(2026-12-13 사용자 규칙). `numbered()`가 번호 목록의 문단(`1.` `2.` `3.`, 글에는 번호를 쓰지 않음)을 만들고, `lineW()`가 덱 글꼴의 글자 폭(한글은 NanumSquareOTF Bold의 0.91em, ASCII는 `ASCII_W`의 글자별 폭)에 LibreOffice가 한글과 라틴 문자, 숫자, 문장 부호 사이에 더하는 0.25em을 합쳐 한 줄의 폭을 계산해 빌드와 QA 그림이 일치하게 하며, `fitList()`가 항목이 줄바꿈되지 않는 자리를 정함. 순서는 카드의 글 칸, 카드 폭 전체, 기본 크기까지 줄인 글자 크기. 그래도 들어가지 않는 항목은 빌드가 `WARN` 줄로 알림.
- `aws-ppt-skills`: 아이콘을 기본으로 넣는 규칙 추가(2026-12-13 사용자 요청). Agenda의 모든 줄과 카드 묶음의 모든 카드에 아이콘을 하나씩 두며, 아이콘이 없는 줄과 카드는 빌드가 `NOTE` 줄로 알리고, 일부러 넣지 않는 묶음은 `{ icons: false }`를 넘김. `add2Col()`은 칸의 `icon`(이름표 줄의 오른쪽 끝, 0.36)을, 인포그래픽 덱의 `addSteps()`는 `{ text, icon }` 항목(줄의 오른쪽 끝, 0.48)을 받음.
- `aws-ppt-skills`: 카드 2개에서 4개를 놓는 `addCardGrid()` 추가. `body`가 배열이면 번호 목록, 문자열이면 한 문단. 이름표가 없는 카드는 제목 카드(강조색 제목, `{ list: false }`로 정의와 설명 두 줄). `titleH`로 제목 높이를 정하고 아이콘 크기가 그에 따름.
- `aws-ppt-skills`: `check_deck.py`가 글머리 기호 목록, 글에 직접 쓴 목록 표시, 줄바꿈되는 번호 항목을 WARN으로 알림. 글꼴의 글자 폭만으로 넘치는 항목(`list item wraps to a second line`)과 LibreOffice가 더하는 간격 때문에만 넘치는 항목(`list item wraps in the QA picture`)을 구분하며, 뒤쪽은 문구를 줄이기 전에 PowerPoint에서 확인함. `deck_to_html.py`가 번호 목록의 번호를 페이지에 표시(`auto_number()`: 아라비아 숫자, 알파벳, 로마 숫자 형식).
- `aws-ppt-skills`: 사용자가 손으로 고친 덱을 다시 고치는 방법을 SKILL.md에 추가(새 버전 이름의 사본에서 작업하고 고친 내용 위에 다시 빌드하지 않음).
- `techblogs`: 참조 동영상을 참고 자료 바로 위의 별도 파트에 썸네일과 동영상 제목으로 된 링크로 두는 규칙 추가(2026-12-15 사용자 규칙). 챕터의 문장이나 참고 자료 표의 행으로 넣지 않음. `meta.json`에 `video`(`url`, `title`, `thumb`, 두 언어의 `lede`와 `alt`. `channel`, `site`, `width`, `height`는 선택)를 쓰면 `scripts/build_post.py`가 두 언어 본문의 마지막 챕터로 파트를 만듦: 이어지는 챕터 번호, 한 줄 요지, 동영상으로 가는 링크를 건 썸네일 그림과 이어지는 그림 번호, 링크 문단. 제목이 `?`, `!`, `.`, `…`로 끝나면 "동영상 링크: …" 꼴로 쓰고, 챕터 번호가 없는 본문에는 번호 없이 만들며, `video`가 미완성이거나 형식이 틀리거나 본문에 링크를 건 썸네일이 이미 있으면 빌드가 멈춤. 페이지에 플레이어와 바깥 주소의 그림을 넣지 않고 `assets/template.html`은 그대로여서 이미 올린 글을 다시 빌드할 필요가 없음.
- `techblogs`: `scripts/video_thumb.py <동영상 주소> <작업 폴더>` 추가. YouTube 동영상의 제목과 채널 이름을 oEmbed 응답(`www.youtube.com`)에서 읽고 16:9 썸네일(`i.ytimg.com`)을 `images/figNN-reference-video-thumbnail.<확장자>`로 저장한 뒤 `meta.json`에 쓸 `video` 값을 출력(`lede`와 `alt`는 `TODO`). 다른 호스트로 가는 리다이렉트를 따르지 않고, 요청에는 동영상 주소만 들어가며, 5 MiB 이하의 JPEG나 PNG만 받고, `--replace` 없이는 파일을 덮어쓰지 않으며, skill 폴더 안의 작업 폴더를 거부함. `--file`과 `--title`을 주면 아무것도 받지 않으며 다른 사이트의 동영상도 이 방법으로 처리함.
- `techblogs`: `scripts/check_post.py`가 링크를 건 썸네일로 파트를 알아봄. 본문 챕터에 있는 썸네일과 제목 링크가 없는 파트에 WARN, 두 언어의 동영상 주소가 다르면 ERROR. 파트는 글의 챕터로 세지 않음: 최근 글과 비교하는 챕터 구성, 여러 챕터에 있는 같은 측정값, 기능 테스트 글의 마지막 챕터, 물음과 강조어 검사는 그 앞의 챕터까지만 보고, 동영상의 제목과 채널 이름은 영어 쪽의 한글로 세지 않으며, `--dump-ko`는 제목이 든 링크 문단을 뽑지 않음. `scripts/review_post.py`도 챕터를 같은 방식으로 셈.
- `techblogs`: SKILL.md에 규칙과 절차(4단계 "참조 동영상", 5단계와 6단계, 후속 요청 "참조 동영상 추가"), `references/design-spec.md`에 `video` 키와 마크업, 글자 규칙 추가.
- 테스트: `test-techblogs.sh`에 참조 동영상 검사 148개 추가(문서의 문장, 문서와 스크립트의 일치, 모든 연결을 거부하는 proxy 주소 뒤에서 실행한 `video_thumb.py`, 글의 종류 일곱 가지에서 빌드한 파트, 빌드가 멈추는 입력 12가지, 바꾼 사본에서 실행한 `check_post.py`, `place_post.py`). 새 동작을 사본에서 하나씩 틀리게 바꿔 확인: 변이 58개, 실패한 실행 58개.
- 테스트: SKILL.md의 규칙 세 줄, QA 24번, 금지 목록, 아이콘 자리 표, helper 이름. `numbered()`, `lineW()`, `fitList()`의 값. `fixtures/aws-ppt-skills/list-deck.js`를 두 테마로 빌드해 `apply_template.py`, `check_deck.py`, `check_editable.py`, `deck_to_html.py`를 거친 결과(번호 문단의 색과 글꼴, 목록 상자의 자리, 아이콘의 크기와 자리, 경고 네 개, 페이지의 번호). `lineW()`와 `check_deck.py`의 ASCII 글자 폭 95개 비교, 네 줄의 폭 값. 인포그래픽 예시 덱에 아이콘이 있는 번호 줄을 넣어 빌드한 결과.

### Changed
- 한국어 발표 자료와 인포그래픽은 새 문구를 쓸 때 원고 교정 사례를 참고한다. `ui-deslop`은 읽는 메뉴와 편집 메뉴를 구분한다. HTML 보고서의 문체 검사에서는 직접 인용, 원문 그대로 쓰는 이름, 코드를 작성자의 설명과 구분한다.
- `kor-deslop`: GPU 원고와 뉴스룸의 교정 전후 사례를 추가했다. `aws-blog-skills`와 `techblogs`는 문서의 수치 비교, 아키텍처 레이어, 기술 옵션 선택을 설명할 때만 표현을 점검하며 교정 후보를 오류로 처리하지 않는다.
- `kor-deslop`: 어휘 점검 목록을 humanize-korean의 어휘 사전 1.5에 맞춤. 2026-12-16에 main의 `2b38e63`까지 읽었고 마지막 릴리스는 v2.5.4임. `references/lexicon.md`가 115개에서 197개로 늘어남: 한 번부터 고치는 낱말 80개와 조건이 맞을 때만 고치는 낱말 2개 추가(원본의 웹 조사에서 온 `WEB-` 68개와 영어 직역 표현인 `ISS-` 14개). 자체 점검 2번에 원본의 짧은 글 기준 추가(공백을 뺀 150자 이하는 55%를 넘으면 경고, 75%를 넘으면 다시 만들고 400자까지 글자 수에 비례해 30%와 50%로 낮춤). aws-blog-skills의 `humanize-checklist.md`에도 같은 기준을 적음. 원본과 다르게 유지하는 곳이 세 가지에서 다섯 가지로 늘었고 출처 문단에 적음: C-11은 연결어미 바로 뒤의 쉼표를 계속 모두 지움(원본은 1,000자에 네 개 이상일 때만 절반쯤 덜어 냄). 기술 구조의 구분을 가리키는 "레이어"는 그대로 둠(원본의 WEB-010은 되풀이된 것을 "측면"이나 "층"으로 바꿈).
- 2026-12-15의 교정(레이어, 선택하다, 참조 문서의 값)이 GPU 원고의 문장 밖에서도 적용되게 함. `lint_prose.py`의 `CONTEXT_WORDING`이 수를 센 "층"(`세 층으로`, `3개 층으로`, `어느 층까지`. 쌓은 층은 제외), 목적어 뒤의 "고르다"(`노드 풀을 고릅니다`. `편집자가 고른`과 `고르게`는 제외), 값이나 설명이 다르다고 한 문서, 출처, 자료(`출처끼리 설명이 달랐습니다`)에도 검토를 제안함. 종료 코드와 `hard_findings`를 바꾸지 않는 `[검토]` 줄 그대로임. kor-deslop `patterns.md`의 표와 `style.md`의 "출처 서술"에 교정된 문장을 그대로 적음("세 층으로"는 "3개 레이어로", "문서끼리 값이 다른 곳은 본문에 밝혔습니다"는 "참조 문서의 값이 다른 곳은 본문에 밝혀두었습니다"). aws-blog-skills, techblogs(3단계와 5단계), html-report, aws-reports, hands-on-workshop의 SKILL.md에 `[검토]` 줄과 "표현 검토" WARN을 다루는 방법을, techblogs `writing-rules.md`에 문서 정리 글의 한계 문장을 적음.
- `scripts/reference-sources.json`: humanize-korean을 2026-12-16에 `2b38e63`까지 읽은 것으로 기록하고 차이점 두 가지를 note에 추가.
- 테스트: `test-kor-deslop.sh`에 새 수(197, 141, 56), 새 행의 두 묶음, 작성자 규칙을 따르는 행, 짧은 글 기준과 예시 계산, 출처 문단과 고지 파일의 차이점 다섯 가지, 문맥 교정 표 검사 추가. `test-aws-blog-skills-scripts.sh`에 넓힌 패턴이 찾는 문장과 그대로 두는 문장, 다섯 skill의 문장 검사 추가. `test-integration.sh`는 표제어가 D-10의 낱말인 새 행 두 개(WEB-028, WEB-107)를 검사에서 뺌.
- `aws-ppt-skills`: `add2Col()`이 글머리 기호 대신 번호 목록을 쓰고, 가장 긴 항목이 한 줄에 들어가는 크기까지만 글자를 키움. `addFourCardGrid()`는 `addCardGrid()`의 다른 이름으로 남아 이전 빌드 스크립트가 그대로 동작하며, 아이콘이 없는 카드에는 `NOTE` 줄이 출력됨. `addAgendaSlide()`가 네 번째 인자(`{ icons: false }`)를 받음.
- `aws-ppt-skills`: `apply_template.py`가 번호 문단의 번호에도 글자와 같은 색과 글꼴을 쓰고(이전에는 글머리 기호만) `startAt="1"`을 지움.
- CLAUDE.md 파일들과 `tests/CLAUDE.md`에 규칙 반영.
- 테스트: `test-techblogs.sh`의 검사 네 개가 긴 문서를 `grep -q`에 파이프로 넘기지 않고 here-string으로 읽음. `pipefail`에서 `printf`가 나머지를 쓰기 전에 `grep`이 끝나면 파이프가 무작위로 실패했음.
- `scripts/reference-sources.json`: 참조 동영상 파트를 위해 Impeccable slop catalog를 2026-12-15에 다시 읽음(동영상 썸네일, 링크를 건 그림, 재생 버튼 overlay 항목 없음).
- `docs/reference/security.md`, `docs/architecture.md`, `docs/reference/agent-llm.md`, CLAUDE.md 파일들, 리뷰 문서 두 개에 `video_thumb.py`와 참조 동영상 파트 반영.
- 2026-12-16 낱말 규칙(사용자 규칙): 글, 그림, 페이지의 버전을 가리키는 "판"(이전 판, 새 판, 고친 판, 영어판, 최신판)을 "버전"으로 씀. `lint_prose.py`가 `버전 (2026-12-16 확정)` 힌트로 HARD로 알리고 `check_post.py`가 같은 정규식으로 WARN을 냄. 앞말이 버전을 꾸미는 말일 때와 언어, 상태 이름에 붙여 쓴 때만 보며 판단, 판정, 게시판, 배포판, 개정판 같은 합성어와 수를 센 "한 판"은 제외함. 규칙은 `aws-blog-skills`(`references/style.md`, SKILL.md), `kor-deslop`(D-9), `techblogs`(SKILL.md 3단계, `references/design-spec.md`)에 있음.
- `techblogs`, `aws-infographic`: skill의 글도 같은 규칙을 따름. `review_post.py`의 출력이 "버전"으로 바뀜(`버전 01: …`, `이전 버전(01)`, `고친 버전(02)`, `새 버전`, `버전 하나`). SKILL.md, `references/publish.md`, `references/design-spec.md`, `check_post.py`의 그림 순서 오류 문구, `aws-infographic`의 SKILL.md와 `references/detailed-architecture.md`는 "영어 버전", "한국어 버전"으로 씀. `docs/architecture.md`, `docs/reference/agent-llm.md`, `docs/reference/security.md`도 맞춤.
- 테스트: `style.md`의 행, lint 힌트, SKILL.md의 문장(`test-aws-blog-skills.sh`), 잡는 문장과 잡지 않는 문장(`test-aws-blog-skills-scripts.sh`), D-9의 낱말(`test-kor-deslop.sh`), 3단계와 design-spec의 문장, 두 스크립트의 같은 정규식, 페이지 사례 세 개(`test-techblogs.sh`), 작성자의 skill 전체를 읽는 검사와 그 self-test(`test-integration.sh`). `review_post.py` 검사는 새 문구를 기대함.
- 2026-12-18 문맥 교정(사용자 교정): SQL 문을 가리키는 "문장"을 "SQL 문"으로 씀. `lint_prose.py`의 `CONTEXT_WORDING`에 `SQL 문을 가리키는 말이면 ‘SQL 문’ 검토` 힌트를 가진 네 번째 패턴 추가. "SQL", "쿼리", SQL 키워드 바로 뒤의 "문장"(`SQL 문장`, `UPDATE 문장`)과 실행, 커밋, 롤백의 대상인 "문장"(`문장을 실행하면`, `실행한 문장`)을 봄. 글을 이루는 문장(`첫 문장`, `긴 문장을 나눈다`, `이 문장은 실행 순서를 설명합니다`), 코드, 인용은 그대로 두고 종료 코드와 `hard_findings`는 바뀌지 않으며, `check_post.py`는 `context_hints()`로 표와 캡션에 같은 힌트를 냄. 예시는 kor-deslop `patterns.md`의 "문맥에 따라 달라지는 교정 예" 표의 행과 `style.md` "출처 서술"의 항목. lint를 실행하는 다섯 skill의 SKILL.md에 문장 추가, techblogs 3단계에 별도 항목 추가(검사기가 일부만 찾으므로 SQL을 다루는 글은 직접 읽고 고침), `[검토]` 줄을 다루는 문장에서 교정의 수를 뺌. kor-deslop의 원본인 humanize-korean은 변동 없음(`2b38e63`).
- 테스트: `test-aws-blog-skills-scripts.sh`에 찾는 문장 네 개(각각 이름 확인)와 그대로 두는 문장 파일, 새 힌트를 가진 패턴이 하나인지, 문서 여섯 개의 새 문장 검사 추가. `test-kor-deslop.sh`에 표의 새 행 검사 추가.
- 2026-12-26 낱말 규칙(예측 모델을 다룬 글의 사용자 교정): 얻는 점을 가리키는 "이득"은 "장점"이나 "이점"으로, "까닭"은 "이유"로 씀. `lint_prose.py`가 두 낱말을 `(2026-12-26 확정)` 힌트의 HARD로, `techblogs`의 `check_post.py`가 같은 정규식의 WARN으로 알림. 부당이득, 안테나나 증폭기의 이득, `까닭 없이`는 제외. 규칙은 `kor-deslop`의 D-9 행과 내용 앵커 문장, `aws-blog-skills`의 `references/style.md` 표와 SKILL.md, `techblogs`의 `references/design-spec.md`와 SKILL.md에 있음. skill 자체의 글 두 문장도 규칙에 맞춤.
- 2026-12-26 문맥 교정(같은 글): 이력이나 데이터를 "모은"은 "수집한"으로(`모은 이력`), 일을 맡을 "사람"이 부족하다는 말은 "인력"으로(`관리할 사람은 많지`), `네 리전`은 `4개 리전`으로, "남은 질문"은 "남은 과제"로 씀. 네 낱말은 보통 쓰는 말이므로 `lint_prose.py`의 `CONTEXT_WORDING`은 고친 문장과 같은 꼴만 보고 `[검토]` 줄로 알리며 종료 코드와 `hard_findings`는 바뀌지 않음. "~므로"를 "~기 때문에"로 고친 것은 `patterns.md`와 `style.md`에 예시로만 두고 검사하지 않음. 같은 글의 다른 문장에는 이 어미를 그대로 두었기 때문임.
- `techblogs`: 글쓴이가 운영하는 웹사이트를 다룬 글은 첫 챕터와 마지막 챕터에서 웹사이트와 소스 저장소를 함께 소개하고, 웹사이트에 구조를 설명하는 화면이 있으면 그 화면의 그림을 넣음(2026-12-26 사용자 요청). SKILL.md 2단계와 4단계에 그림을 캡처하는 방법(그림 부분만, 라이트 테마, 언어마다 하나, 바뀌는 수치 제외)과 다른 글에는 넣지 않는다는 조건을 적음.
- 테스트: `test-aws-blog-skills-scripts.sh`에 두 낱말, 고친 문장 네 개, 그대로 두는 문장 파일 검사 추가. `test-techblogs.sh`에 두 스크립트의 정규식 비교, 바꾼 페이지 두 개, 새 문장 검사 추가. `test-kor-deslop.sh`와 `test-aws-blog-skills.sh`에 새 행 검사 추가. `test-integration.sh`는 글쓰기 skill의 글에 두 낱말이 없는지 확인.
- `techblogs`: 글의 전개 규칙 추가(2026-12-19 사용자 요청: 독자를 끌어들이는 서두, 발견을 쓰는 요점, 읽고 이해되는 챕터, 접는 상자에 두는 수치. 주제와 내용을 보고 적용). 요약 문단(`thesis`)은 소개, 인사이트, 결론을 짧은 문단 셋까지로 쓰고 제목에 나온 이름으로 씀. 구성에 쓴 이름(인스턴스 유형, 엔진, 파일 형식, 설정)은 본문에 둠. 요점(`facts`)에는 요약 문단이 말하지 않은 발견을 씀. 첫 챕터가 아닌 챕터는 요지 다음에 이유, 풀이, 결과(패턴을 보여 주는 작은 표, 전체 표는 접는 상자), 원인(확인한 것과 추정한 것), 판단의 순서로 씀. `references/storylines.md`에 "전개" 챕터 추가: 세 부분에 쓸 내용을 스토리라인마다 한 행으로, 챕터의 종류(선택, 절차, 수치 결과, 동작, 구조, 한계와 적용 조건)마다 한 행으로 적고 한 부분을 건너뛰는 조건을 적음. 사실, 값, 조건은 바꾸지 않고 본문 층에서 뺀 내용은 접는 상자로 옮김. 세 부분, 요약 문단에서 빼는 이름, 표 두 개는 그 요청을 플러그인이 해석한 것임.
- `techblogs`: `scripts/build_post.py`가 `thesis`를 빈 줄에서 나눠 `p.thesis` 하나 안에 줄바꿈(`THESIS_BREAK`)으로 이어 씀. 두 언어의 문단 수가 다르면 빌드가 멈추고, 한 문단인 `thesis`는 이전과 같은 페이지로 빌드됨. `scripts/check_post.py`는 세 문단(`THESIS_PARAS`)을 넘는 요약 문단, 다섯 문장 이상인 요약 문단의 문단, 요약 문단의 측정값을 다시 쓰는 요점에 WARN을 내고 `--dump-ko`는 요약 문단의 문단마다 한 문단을 씀. `scripts/new_post.py`가 순서를 출력함. 템플릿의 `<style>`과 `<script>`는 그대로임.
- `techblogs`: SKILL.md(스토리라인과 함께 정하는 전개, 2단계 "의미로 서두 열기"와 새 파트 "읽고 이해되는 챕터 전개", 3단계, 5단계, 6단계, 후속 요청 "전개 규칙 전에 올린 글"), `references/writing-rules.md`, `references/design-spec.md`, CLAUDE.md 파일들, `tests/CLAUDE.md`에 규칙 반영. `storylines.md`의 요약 문단 예는 세 문단임.
- 테스트: `test-techblogs.sh`에 검사 64개 추가(1,494개에서 1,558개): 문서의 문장, `STORYLINES`와 비교하는 "전개"의 표, `THESIS_PARAS`와 `PARA_MAX`로 확인하는 예, `check_post.py`에 쓰는 바꾼 페이지 일곱 개, `build_post.py`의 입력 세 개, `new_post.py`의 출력. 새 동작을 사본에서 하나씩 틀리게 바꿔 확인: 변이 11개, 실패한 실행 11개. fixture의 요점이 요약 문단의 값을 다시 쓰지 않게 바꿈.
- `scripts/reference-sources.json`: 전개 규칙을 위해 Impeccable slop catalog를 2026-12-19에 다시 읽음(요약 문단, 요점 목록, 접는 상자, 표의 밀도, 읽는 시간 표시 항목 없음. 가져온 것 없음).

## [1.25.0] - 2026-12-12

### Added
- `html-report`: 코드블록을 복사 버튼이 있는 맥 터미널 창으로 변경(2026-12-11 사용자 규칙). `assets/template.html`이 `div.snippet`을 제목 줄(CSS로 표현한 빨강, 노랑, 초록 창 버튼 셋, 언어 이름, 복사 버튼)과 그 아래의 `pre > code`로 표현. 창은 라이트와 다크 테마에서 같은 어두운 창이고 인쇄할 때는 밝은 창으로 바뀜. 페이지 스크립트가 블록의 코드를 클립보드로 복사하며, 보안 컨텍스트가 아닌 페이지를 위한 대체 경로가 있음. 마크업과 값은 `references/design-spec.md`에, 규칙은 SKILL.md 4단계에 적음.
- `aws-reports`: HTML 파일의 코드 블록을 같은 터미널 창과 복사 버튼으로 변경(`div.br-term`, `scripts/report.mjs`가 작성). 여는 줄의 언어 이름이 제목 줄에 나오고 없으면 `text`가 되며, 복사 스크립트는 코드 블록이 있는 페이지에만 씀. Word 파일은 회색 상자 그대로. 규칙은 `references/markdown-spec.md`와 SKILL.md 6단계에 적음.
- `html-report`, `aws-reports`: 규칙의 검사 추가. `scripts/check_html.py`는 터미널 창 밖의 `<pre>`와 언어 이름, 복사 버튼, `pre > code` 가운데 하나가 없는 창을 ERROR로 알리고 CSS 규칙 세 개를 고정. `scripts/check_report.py`는 창 밖의 코드 블록, 구성 요소가 빠진 창, 어둡지 않은 창, 없는 창 버튼, 없는 복사 스크립트를 알림.
- 테스트: 세 skill의 스타일, 마크업, 복사 스크립트, 값 표의 색 13개와 템플릿의 비교, 문서의 규칙 문장, 검사마다 페이지를 하나씩 고친 사본(html-report 열 개, techblogs 세 개, aws-reports 일곱 개). aws-reports는 코드 블록 세 개를 쓴 원고를 두 파일로 빌드해 확인.

### Changed
- `techblogs`: 코드 상자를 터미널 창 모양으로 변경(2026-12-11 사용자 규칙). 창 버튼을 템플릿의 CSS로 표현하므로 글의 마크업은 그대로이고, 이미 게시한 글은 다시 빌드할 때 새 모양이 됨. 코드 상자 밖의 `pre`는 `scripts/check_post.py`의 ERROR(이전에는 WARN). 값은 `references/design-spec.md`의 "코드 상자"에, 규칙은 SKILL.md 2단계에 적음.
- `html-report`: 이전의 코드 상자(`pre.box`)와 `--code` 토큰 삭제. `<pre class="box">`로 쓴 페이지는 블록을 `div.snippet`으로 다시 쓸 때까지 검사를 통과하지 못함. `check_html.py --dump-ko`는 코드블록의 제목 줄을 한국어 글에서 제외.
- 페이지가 따르는 디자인 목록(impeccable.style)을 2026-12-11에 다시 읽고 `scripts/reference-sources.json`에 날짜를 기록. 코드블록 항목은 없으며, 그 목록이 이름 붙인 넓은 그림자, 깜박이는 커서, 움직이는 점은 창에 쓰지 않음.
- CLAUDE.md 파일들, `tests/CLAUDE.md`, `docs/reference/security.md`(skill이 만드는 페이지의 스크립트)에 규칙 반영.

## [1.24.0] - 2026-12-08

### Added
- `kor-deslop`: 작성자 낱말 규칙의 둘째 묶음 추가(2026-12-08 사용자 규칙). D-10 행에 사물에 붙인 비유 동사 여덟 가지 추가: 노드나 Pod를 두고 쓴 뜨다와 띄우다(동작하다, 만들다), 구성을 두고 쓴 깨지다(이슈가 발생하다), 통신을 두고 쓴 닿다(되다), 상황을 두고 쓴 잡히다(찾아내다), 자원이 수량을 가진다는 뜻의 담다(차지하다), 서브넷이나 상태를 두고 쓴 지키다(유지하다), 그림을 두고 쓴 그린 것(표현한 것). D-9 행에 낱말 네 가지 추가: 한 벌(한 세트), 값이나 설정을 두고 쓴 넣다(설정하다), ~라야(~여야, ~로 동작해야), ~하는 편이 좋습니다(~하는 것을 권고합니다). 낱말마다 제외 대상을 적음(눈에 띄다, 띄어쓰기, 글자나 화면이 깨지는 표시 문제, 일정이 잡히는 것, 내용을 담은 문서, 규칙을 지키는 것, 표에 항목을 넣는 것, 달라야). 내용 앵커로 잡지 않으며, D-9 행에 어휘 점검 목록 X-16과 다른 점을 적음.
- `kor-deslop`: K-10 행 추가(2026-12-08 사용자 규칙). 한 문단에 문장이 다섯 개 이상이면 내용이 바뀌는 자리에서 나누고 한 문단은 문장 네 개까지로 함. 나눌 때 문장을 지우거나 합치지 않고 순서도 유지. E-3에 같은 상한 추가. `references/patterns.md`의 패턴은 98개.
- `aws-blog-skills`: 같은 열두 낱말을 `references/style.md`의 표 열두 행, `scripts/lint_prose.py`의 HARD 항목(힌트 끝에 `(2026-12-08 확정, 둘째 묶음)`), SKILL.md의 문단으로 추가. 문단 규칙은 문장 원칙의 항목과 `lint_prose.py`의 경고(`PARA_MAX`, 종료 코드는 그대로, 목록 항목과 인용과 표의 줄은 제외)로 추가. `references/humanize-checklist.md`의 D-10 행에 둘째 묶음, E-3 행에 상한 추가.
- `techblogs`: 같은 열두 낱말을 `scripts/check_post.py`의 WARN(`WORDING`, `lint_prose.py`와 같은 정규식), `references/design-spec.md`의 글자 규칙, SKILL.md 3단계에 추가. 문단 규칙은 새 글의 WARN(`PARA_MAX`, 캡션과 한 줄 요지와 표와 인용은 제외, 옮겨 싣는 글은 검사하지 않음)으로 추가하고 `references/writing-rules.md`, `references/design-spec.md`, SKILL.md 2단계에 적음. 요약 문단(`thesis`)은 템플릿에서 한 요소이므로 나누지 않음.
- `aws-infographic`: 상자(카드, 패널, callout) 안에 옆 강조 막대를 넣지 않는 규칙 추가(2026-12-08 사용자 요청). SKILL.md 5단계에 규칙, 8단계에 이슈와 고치는 법을 적고, `scripts/buildkit.py`가 상자 안쪽 왼쪽이나 오른쪽 옆의 가는 색 막대를 `side-bar` 이슈로 보고(`side_bars()`). 상자는 테두리와 옅은 채움으로 구분하며, 누적 막대의 조각은 값이므로 대상에서 제외.
- 테스트: `lint_prose.py`와 `check_post.py`의 열두 낱말과 낱말마다 제외하는 비슷한 말, 두 모듈의 정규식 비교, 규칙을 적은 여섯 곳의 행과 문장, 두 검사기의 문단 규칙, K-10과 패턴 수 98, `buildkit.lint()`의 옆 강조 막대, 작성자 skill 전체의 열두 낱말 검사.

### Changed
- skill 자체의 글에 둘째 묶음 적용. 열두 낱말을 쓴 문장을 다시 씀: `techblogs`(SKILL.md, `references/publish.md`, `references/design-spec.md`, `scripts/review_post.py`의 안내 문구 두 개), `aws-blog-skills`(SKILL.md, `references/collaboration.md`, `references/verification.md`), `aws-infographic`(SKILL.md, `assets/detail_arch_template.py`, `references/ppt-deck.md`), `aws-reports`(`assets/examples/benchmark/example.md`, `references/poc-verdict-rules.md`), `html-report`(`scripts/check_html.py`), `pptx-template-fill`(SKILL.md, `references/recipes.md`).
- README, `docs/architecture.md`, `docs/reference/`, CLAUDE.md 파일들에 패턴 수 98, 둘째 묶음, 문단 규칙, 인포그래픽의 옆 강조 막대 규칙 반영.

## [1.23.0] - 2026-12-08

### Added
- `aws-ppt-skills`: 덱에 넣지 않는 디자인 세 가지 추가(2026-12-08 사용자 규칙). 카드, 줄, 상자의 왼쪽이나 오른쪽이나 위쪽 변 또는 제목 옆에 붙인 색 막대(side accent bar), 한쪽 변만 굵은 색 테두리인 카드(side-tab card), 캡슐 모양 상자에 담은 이름표(pill badge). SKILL.md에 규칙 두 줄, QA 23번, 금지 목록 세 줄 추가. `scripts/check_deck.py`가 셋을 ERROR로 알림(`design_tells()`): 상자의 변이나 글자 상자 옆에 놓인 가는 색 막대와 화살촉 없는 굵은 실선, 높이 0.50인치 이하이고 모서리 반경이 짧은 변의 40% 이상이며 이름표를 담았거나 위에 이름표가 놓인 둥근 상자. `data:<label>` 이름의 도형, 원 안의 숫자, 화살표, 점선은 대상에서 제외.
- `consulting-ppt-white-ppt`: HARD RULE 9에 같은 규칙 추가.
- `kor-deslop`: 낱말 115개의 점검 목록 `references/lexicon.md` 추가. humanize-korean의 어휘 사전 1.3을 표 두 개(한 번부터 고치는 낱말, 조건이 맞을 때만 고치는 낱말)로 압축. SKILL.md는 작업마다 패턴 다음에 한 번 읽고 원문에 있는 낱말만 확인.
- `kor-deslop`: 원본의 main(`382d899`, 2026-12-08에 읽음)에서 패턴 15개 추가. A-20부터 A-24, C-13, F-7, I-7과 원본의 D-8부터 D-14(여기서는 D-11부터 D-17). `references/patterns.md`의 패턴은 97개.
- `kor-deslop`: D-10 행 추가(S1, 2026-12-08 사용자 규칙). 사물이나 추상 개념에 붙인 비유 동사와 부사를 일어난 일을 그대로 가리키는 말로 고침. 대상은 갈린다, 가르는, 조용히, 무너지다, 터지다, 짚다, 글이나 논의를 두고 쓴 닫힌다, 점유한다, 배선한다이고, 낱말마다 대체 표현과 제외 대상(엇갈리다, 헷갈리다, 되짚다, 점유율, 연결이나 파일을 닫는 것)을 적음. 내용 앵커로 잡지 않음.
- `aws-blog-skills`: 같은 아홉 낱말을 `references/style.md`의 "금지어와 대체 표현" 표 아홉 행, `scripts/lint_prose.py`의 HARD 항목, SKILL.md의 문단으로 추가. `references/humanize-checklist.md`에 열두 행 추가(A-20, A-21, A-22, A-24, C-13, D-10부터 D-14, D-17, F-7).
- `techblogs`: 같은 아홉 낱말을 `scripts/check_post.py`의 WARN(`WORDING`, `lint_prose.py`와 같은 정규식), `references/design-spec.md`의 글자 규칙, SKILL.md 3단계에 추가.
- `scripts/check_reference_sources.py`와 `scripts/reference-sources.json` 추가: skill이 손으로 따라가는 원본 목록(kor-deslop은 epoko77-ai/im-not-ai, aws-blog-skills의 사전 점검은 comeddy/blog-precheck-plugin, 디자인 규칙은 impeccable.style의 슬롭 목록). 스크립트는 `git ls-remote`로 저장소마다 최신 커밋을 묻고, 마지막으로 읽은 뒤 바뀐 원본이 있으면 10으로 끝남. skill을 고칠 때는 원본을 함께 확인(2026-12-08 사용자 규칙): `docs/runbooks/sync-upstream-skills.md` 8번, CLAUDE.md, `skills/CLAUDE.md`.
- 테스트: 새 `test-reference-sources.sh`(목록, 임시 폴더에 만든 저장소로 확인한 스크립트 동작, 거부하는 목록 11가지, 규칙 문장), 슬라이드마다 디자인 한 가지를 넣어 두 테마로 빌드하는 시험용 덱, `lint_prose.py`와 `check_post.py`의 아홉 낱말과 낱말마다 제외하는 비슷한 말, kor-deslop의 패턴 행과 낱말 목록과 출처 문단, 세 화면 템플릿의 상태 표시와 인용문 스타일, 작성자 skill 전체의 아홉 낱말 검사.

### Changed
- `aws-ppt-skills`: 헬퍼가 세 가지 디자인을 그리지 않도록 변경. `addCoverSlide()`는 eyebrow를 `subtitleOrange` 글자로만 쓰고(칩 없음, 두 팔레트에서 `badgeRed` 삭제), `addAgendaSlide()`와 `addDefBox()`는 상자 왼쪽 변의 막대 없이 그리며, `addBudgetBars()`는 채움 막대에 `data:<label>` 이름을 붙임. HTML 덱의 슬라이드 목록 번호는 반경 4px 상자로 변경(`assets/html/deck.css`), 조작 막대의 모양은 유지.
- `consulting-ppt-white-ppt`: `header()`가 제목 옆 강조 막대 없이 제목을 그리도록 변경.
- `html-report`: 상태 표시(`.pill`)를 색을 입힌 굵은 글자로 변경. 캡슐 모양과 바탕색을 없애고 토큰 `--ok-bg`, `--warn-bg`, `--bad-bg`, `--info-bg` 삭제. `scripts/check_html.py`가 이 규칙을 검사하므로 상태를 캡슐로 그린 페이지는 ERROR. 이미 만든 페이지와 맞추려고 클래스 이름은 유지.
- `techblogs`: 상태 표시(`.pill`)를 색을 입힌 굵은 글자로 변경하고 `assets/template.html`에서 토큰 `--good-bg`, `--warn-bg`, `--bad-bg` 삭제. 다시 빌드하는 글에 새 스타일 적용.
- `hands-on-workshop`: 리더가 인용문과 JavaScript 안내를 사방에 가는 테두리를 두른 상자로 보여 주고, 현재 과정을 변의 막대 없이 테두리, 바탕, 글자 굵기로 표시하도록 변경(`assets/reader.css`, `references/reader.md`).
- `aws-infographic`: `references/ppt-deck.md`에서 인포그래픽의 칩, 태그, 알약을 덱에서는 글자로 옮기도록 변경.
- `kor-deslop`: 처방 열두 개를 원본의 정정에 맞춤(A-10, A-11, A-16, C-10, C-11, E-2, G-1, G-2, G-3, H-1, H-3, H-4). 횟수나 자리를 적은 행은 그 조건에서만 고치고, G-3은 S3이며, 고치면서 새 AI 티를 만들거나 원문에 없는 출처, 시점, 인과 경로를 넣지 않음. 원본과 다른 세 가지는 그대로 두고 출처 문단에 기록: D-8, D-9, D-10과 K는 작성자의 행, A-1과 A-10은 작성자의 규칙 유지, A-17은 옮기지 않음.
- `aws-blog-skills`, `techblogs`, `aws-reports`, `kor-deslop`: skill 문서에서 아홉 낱말을 쓴 문장을 고쳐 씀.

## [1.22.0] - 2026-12-08

### Added
- `aws-diagram`: 아이콘 번들에 픽토그램과 주제별 아이콘을 넣고 쓰는 규칙을 추가(2026-12-08 사용자 요청). AWS 서비스는 공식 아이콘으로, 서비스가 아닌 것(사람, 기기, 데이터, 보안, 비용, 산업)은 픽토그램이나 주제별 아이콘으로 그림. `assets/icons.json`에 세트 넷 추가: `pictogram`과 `pictogram-dark`(이름 227개씩), `concept`과 `concept-dark`(11개 주제의 이름 159개씩, `<주제>-<이름>`). `-dark` 세트에는 어두운 배경에 쓰는 흰색 아이콘이 같은 이름으로 들어 있음. 번들에 없던 07312026 릴리스의 서비스 아이콘 11개(Amazon Bedrock AgentCore, Amazon Quick, Amazon WorkSpaces, AWS DevOps Agent, AWS Security Agent, AWS FinOps Agent, AWS Elemental Inference, AWS Interconnect, AWS Partner Central, AWS RTB Fabric, AWS Sustainability)와 리소스 아이콘 419개도 추가. 서비스 아이콘은 307개에서 318개, 리소스 아이콘은 47개에서 466개, 번들 전체는 417개에서 1,619개, 1.9 MB에서 4.6 MB가 됨. 번들에 있던 아이콘은 바꾸거나 지우지 않음. `find_icon.py --set <세트>[,<세트>...]`는 지정한 세트에서만 찾고, 옵션 없는 검색은 공식 아이콘을 먼저 보여 주고 `-dark` 세트를 빼며 보여 주지 않은 결과의 수를 알림. `embed.py --bold N`(1~4)은 픽토그램과 주제별 아이콘의 선 굵기를 곱하고 공식 아이콘은 그대로 내장. SKILL.md와 `references/diagram_guide.md`에 규칙, 세트, 찾는 법, 크기(72~96px), 어두운 배경의 `-dark` 세트를 적음. 결정은 [ADR-014](docs/decisions/ADR-014-one-icon-bundle-holds-every-set.md)에 기록
- `aws-infographic`: 인포그래픽과 두 가지 PowerPoint 결과물에서 픽토그램과 주제별 아이콘을 쓰도록 추가. `infokit.icon_source()`가 다크 테마에서 같은 이름의 흰색 아이콘을 주므로 장에는 두 테마 모두 `pictogram/...`, `concept/...`로 한 번만 적음. `Doc.icon()`은 `bold`(1~4)를 받고, 주지 않으면 그리는 크기에서 선이 1.5px쯤 되게 정함(`infokit.line_bold()`). `pptkit.py`는 그 배수를 기록해 아이콘과 배수마다 그림 하나를 만들고, `icon_png.py --bold N`은 선을 굵게 해서 내보냄. SKILL.md 6단계, `references/ppt-deck.md`, `references/detailed-architecture.md`에 규칙과 크기(그림에서 56~72px, 슬라이드에서 0.50~0.80)를 적음
- `aws-ppt-skills`: 슬라이드에 픽토그램과 주제별 아이콘을 놓는 방법 추가. 헬퍼 `addIconTiles()`는 아이콘 아래에 이름과 한 줄 설명을 둔 작은 카드를 한 줄에 여섯 개까지 격자로 그림. `addFourCardGrid()`는 카드의 `icon`(오른쪽 위), `addAgendaSlide()`는 행의 `icon`(오른쪽 끝)을 받고, 텍스트 상자는 아이콘 앞에서 끝남. SKILL.md에 "Pictograms and concept icons" 섹션(찾는 법, `--bold 2` 내보내기, 자리와 크기 표), `references/diagrams.md`에 규칙을 적음
- `aws-diagram-design`: `references/primitive-aws-icons.md`에 "Pictograms and concept icons (what is not an AWS service)" 섹션 추가. 규칙, 세트, 찾는 법, `bundle:` 참조로 놓은 뒤 검사 전에 aws-diagram의 `embed.py`로 내장하는 방법을 적음. 이런 아이콘 둘을 넣은 AWS 스킨 페이지가 `aws_check.py`를 통과함
- `aws-blog-skills`: `references/diagrams.md`에 AWS 서비스가 아닌 대상에 쓰는 픽토그램과 주제별 아이콘 세트, 찾는 명령과 내장 명령을 안내
- `third_party/THIRD_PARTY_LICENSES-aws-diagrams.md`와 `NOTICE.md`: 픽토그램과 주제별 아이콘 항목 추가. 저작권은 Amazon Web Services에 있고 라이선스 파일이 없으며 MIT 라이선스 대상이 아님. 픽토그램 8개에는 다른 회사의 상표가 있음
- Tests: 새 `test-aws-diagram.sh`가 번들(세트 크기, 밝은 세트와 어두운 세트의 같은 이름, 단순한 SVG만 있는지, 새 서비스 11개)을 읽고, 임시 폴더에 만든 번들과 원본으로 `build_bundle.py`(옵션 없이는 쓰지 않음, 없는 이름만 추가, 키트 세트 넷, 잘못된 원본 10가지를 거부하고 쓰지 않음), `find_icon.py`, `embed.py --bold`를 실행하고, 다섯 skill의 문서에서 규칙을 확인. `test-aws-infographic.sh`는 다크 테마의 흰색 아이콘과 `infokit.py`, `pptkit.py`, `icon_png.py`의 선 굵기 배수를 검사. `test-aws-ppt-skills.sh`는 목차 행, 카드, 타일에 픽토그램을 넣은 덱을 두 마스터로 빌드해 그림의 자리를 읽음. 새 검사마다 그 검사를 깨는 변경에서 실패하는 것을 확인(임시 사본에서 변경 57가지)

### Changed
- `aws-diagram`: `scripts/build_bundle.py`를 더하기만 하는 도구로 다시 작성. `--official [DIR]`은 번들에 없는 AWS Architecture Icons 릴리스의 서비스와 리소스 아이콘만 추가하고(기본값은 `skills/aws-diagram-design/assets/aws-icons`의 릴리스), `--kit DIR`은 키트 폴더에서 픽토그램과 주제별 아이콘 세트 넷을 새로 쓰며, `--bundle`과 `--out`으로 다른 파일을 지정함. 번들의 아이콘이 바뀌거나 사라지게 될 때, 원본 SVG에 스크립트, 이벤트 처리기, 내장 이미지, 외부 참조가 있을 때, 픽토그램의 밝은 쪽과 어두운 쪽 이름이 다를 때는 쓰지 않고 멈춤
- `aws-diagram`: description의 서비스 아이콘 수를 318개로 고치고 픽토그램과 주제별 아이콘을 명시

### Fixed
- `aws-diagram`: `build_bundle.py`가 저장소에 없는 아이콘 폴더를 읽어, 실행하면 `assets/icons.json`을 아이콘이 없는 번들로 바꾸던 문제 수정. 옵션 없이 실행하면 세트 목록만 보여 주고 아무것도 쓰지 않음

## [1.21.0] - 2026-12-07

### Added
- `aws-blog-skills`: 원고의 문체와 어투 기준인 `references/voice.md` 추가(2026-12-07 사용자 요청). 사용자가 지정한 AWS 기술 블로그 글 "AWS 환경에서 Physical AI 모델 구축하기 – (2) 모델 학습"의 문장 363개를 세어 정리함. 평균 52자, 중앙값 48자이고 62%가 용언 현재형으로 끝나며 물음표, 느낌표, "필자", "여러분", "권고"가 없음. 정한 규칙: 합쇼체 평서문만 사용, 독자가 할 일은 평서형 현재로("용량을 미리 예약합니다"), 하는 일을 먼저 풀어 쓴 뒤 이름을 붙임, AWS 서비스는 문제의 해법으로 등장시키고 처음 나올 때 한 문장으로 정의, 쉬운 동사, 영어 용어는 영어 그대로, 이유는 문장 안에서 밝힘. 마지막 표에 기준 글의 습관 가운데 skill의 규칙과 달라 따르지 않는 것을 적음(사용의 뜻으로 쓴 "씁니다", 섹션 번호 참조, 연결어미 뒤 쉼표, 140자를 넘는 문장, H4와 콜론 부제 헤딩, 마지막 챕터 "정리"). SKILL.md 2단계와 3단계, `style.md`, `structure.md`, `humanize-checklist.md`, `exemplars.md`(7번)가 이 파일을 가리킴

### Changed
- `aws-blog-skills`: 볼드는 문단의 첫 문장(그 문단의 판단이나 할 일을 말하는 굵은 요지 문장)과 목록 항목의 라벨에만 쓰고 문장 중간의 낱말에는 쓰지 않음. 이전에는 저자 소개의 이름에만 썼음. `lint_prose.py`는 볼드를 모두 세어 세 번을 넘으면 알리던 것을 문장 중간의 볼드만 세도록 바꿈(J-1, 임계 0, HARD 아님). 문장 길이를 잴 때 굵은 요지 문장을 뒤 문장과 한 문장으로 묶지 않음. `humanize-checklist.md`는 문장 중간의 볼드만 지우고, 윤문 가드에 평서형 현재, 이름을 붙이는 문장, 짧은 전환 문장, 굵은 요지 문장을 지키는 "어투 보존"을 추가함. `lint_prose.py`를 실행하는 다른 skill도 같은 방식으로 셈
- `aws-blog-skills`: `style.md`에 독자가 하는 순서와 선택은 평서형 현재로 쓰고 "~하는 것을 권고합니다"는 저자의 판단임을 밝힐 때 쓴다고 적음. `structure.md`에 용어만 쓴 헤딩에는 그 용어가 하는 일을 꾸미는 말로 붙이고, H3 아래는 굵은 요지 문장으로 나누며, 시리즈 글은 리드에 부의 목록을 두고(지금 읽는 부는 굵게, "(이 글)") 끝에 다음 부가 다루는 내용을 적는다고 추가함
- `aws-blog-skills`: 문체 기준을 실제 원고의 사본에 시범 적용한 뒤 사용자가 정한 세 가지(2026-12-07). 마치며의 마지막 문장에서 독자를 부르지 않음: `structure.md`와 `assets/templates/blog-template.md`의 문장에서 "여러분의"를 뺌("이 글의 계산식과 표가 ~ 검토에 실질적인 참고가 되기를 바랍니다."). 이미 쓴 원고의 권고문("~하는 것을 권고합니다")은 사용자가 어투 전환을 요청한 때에만 평서형 현재로 바꾸고 바꾼 문장을 모두 알림: `humanize-checklist.md`의 서법 보존 가드, SKILL.md 3단계, `voice.md`에 적음. `style.md`에 확정 표기가 있는 용어("Prefix", "Pathspec")는 `voice.md`의 문장 중간 소문자 대신 그 표기를 따름
- 테스트: `test-aws-blog-skills.sh`가 `voice.md`(기준 글, 섹션과 규칙, 따르지 않는 습관과 그 규칙을 여전히 잡는 검사기, 예시 문장의 `lint_prose.py` 통과)와 이 파일을 가리키는 문서를 확인함. `test-aws-blog-skills-scripts.sh`가 굵은 요지 문장, 굵은 라벨, 문장 중간의 볼드, 굵은 요지 문장 뒤에 문장이 이어진 줄에 `lint_prose.py`를 실행함

## [1.20.0] - 2026-12-07

### Changed
- `aws-ppt-skills`: 덱을 `assets/templates/AWS-PPT-Template-2027.pptx` 위에 만듦(2026-12-07 사용자 요청). 이 한 파일에 두 테마가 슬라이드 마스터로 들어 있음. `블랙 테마`(`다크 테마`로 요청해도 같음)는 어두운 마스터, `화이트 테마`는 밝은 마스터. `apply_template.py`는 마스터를 파일 안의 순서가 아니라 색 매핑으로 고르고, 레이아웃 이름은 두 가지를 모두 받으며(어두운 마스터의 기본 레이아웃은 한국어 이름), 두 마스터를 구분할 수 없는 템플릿은 거부함. `--theme`와 빌드가 기록하는 테마는 그대로여서 기존 빌드 스크립트는 고치지 않고 실행됨. 템플릿과 함께 바뀐 것: 표지, 구역 머리글, 맺음 helper를 템플릿의 로고 상자 오른쪽, 모서리 그림을 피한 자리로 옮기고 `addCoverSlide()`가 두 테마 모두 eyebrow 배지를 직접 그림. 화이트 팔레트는 템플릿의 미색 배경에 맞춤(`bg` `F5F3EF`, 흰 카드와 따뜻한 회색 테두리). 템플릿에 쪽 번호가 없어 덱에도 쪽 번호가 없음. 본문 글꼴은 `NanumSquareOTF Bold` 그대로이며, 템플릿이 이 글꼴을 포함하지 않아 글꼴이 설치된 곳에서만 그 글꼴로 보임. 2026 템플릿 파일 둘은 폴더에 그대로 두고(2026-12-07 사용자 결정) 더는 읽지 않음
- `consulting-ppt-white-ppt`: `aws-ppt-skills`를 가리키는 문장에서 템플릿의 연도를 뺌
- 테스트: `test-aws-ppt-skills.sh`가 템플릿을 읽고(마스터 둘, 테마마다 SKILL.md 표의 이름으로 있는 레이아웃 다섯, 템플릿과 `THEMES`와 팔레트와 본문에서 같은 배경색, 쓰는 레이아웃에 슬라이드 번호 없음), fixture 덱을 두 마스터에 올려 빌드하며(마스터, 레이아웃, 로고 상자와 모서리 그림과 템플릿 글자 위에 그린 것이 없음), 슬라이드 번호를 넣은 덱 사본을 변환해 HTML 덱의 쪽 번호 조각 검사를 유지함. 새 검사는 저장소 사본에 변이를 넣어 실패하는지 확인함

## [1.19.0] - 2026-12-06

### Added
- `techblogs`: 이 블로그에 쓴 글의 머리, 게시일 줄 아래에 고지 문장 추가(2026-12-06 사용자 규칙). 한국어는 "이 글은 AWS의 공식 입장과 무관하며 개인이 테스트한 환경과 결과입니다.", 영어는 "This post does not represent the official position of AWS. It reports the environment and the results of the author's own tests." `build_post.py`가 `div.meta-top`의 마지막 요소로 넣고(`span.wide.notice`, `NOTICE`) 템플릿이 한 줄을 통째로 쓰게 함(`.meta-top .notice`). AWS 블로그에서 옮겨 싣는 글(`meta.json`에 `origin.url`이 있는 글)에는 넣지 않음. `check_post.py`는 이 블로그에 쓴 글에 문장이 없거나 다른 경우와 옮겨 싣는 글에 문장이 있는 경우를 ERROR로 알림. SKILL.md 0단계, `design-spec.md`("머리의 고지"), `writing-rules.md`에 같은 문장을 적음

### Changed
- `techblogs`: 챕터 번호를 제목 위의 작은 번호로 두지 않고 `h2` 안, 제목 앞에 제목과 같은 글꼴과 크기로 씀(`<h2>1. 제목</h2>`. 2026-12-06 사용자 규칙, 블로그의 모든 글에 적용). `assets/template.html`에서 `.eyebrow` 스타일을 빼고 `new_post.py`와 `import_aws_post.py`가 번호를 제목에 씀. `build_post.py`는 본문 조각에 `p.eyebrow`가 있으면 멈추고 번호만 붙은 `TODO` 제목도 미완성으로 봄. 이동 메뉴에도 번호가 함께 나옴. `check_post.py`는 `p.eyebrow`, 1부터 순서대로가 아닌 번호, 두 언어에서 다른 번호를 ERROR로, 새 글에서 첫 챕터에 번호가 있거나 그 뒤 챕터에 번호가 없는 경우를 WARN으로 알림(옮겨 싣는 글은 원문의 번호를 따름). 숫자를 넣은 제목을 세는 규칙과 문장형 제목을 알리는 규칙은 챕터 번호를 뺀 제목을 읽음. SKILL.md 2단계와 5단계, 후속 요청 목록(규칙 전에 만든 작업 폴더), `design-spec.md`, `writing-rules.md`, 루트 `CLAUDE.md`에 규칙을 적음. 이 버전 전에 만든 작업 폴더는 번호를 제목 안으로 옮겨야 빌드됨
- 테스트: `test-techblogs.sh`가 두 규칙을 검사(문서의 문장, 스크립트 둘과 문서 셋의 고지 문장 일치, 빌드된 페이지, 빌드가 멈추는 경우, fixture와 옮겨 싣는 글의 복사본에서 `check_post.py` 사례 14가지, `new_post.py`의 템플릿). fixture의 둘째 챕터에 번호를 붙임. 새 검사는 skill 복사본에 변이를 넣어 실패하는지 확인함

## [1.18.1] - 2026-12-06

### Changed
- `aws-blog-skills`, `techblogs`, `kor-deslop`, `aws-infographic`: 2026-12-06에 확정한 낱말 규칙. 공개된 모델 파일은 "가중치"가 아니라 "오픈웨이트"로 쓰고 처음 한 번은 "오픈웨이트(OpenWeight)"로 영어를 붙임. 라우팅과 채점의 가중치, 양자화를 설명하는 "가중치와 활성값", 다른 사람이 쓴 제목은 그대로 둠. `style.md`에 등록하고 `lint_prose.py`가 HARD로, techblogs `check_post.py`가 표와 캡션에서 WARN으로 알림. 두 검사기 모두 오픈웨이트 모델을 다루는 글(오픈웨이트, open-weight, Hugging Face라는 말이 있는 글)에서만 봄. kor-deslop D-9에 넣고(패턴은 그대로 81개) techblogs 3단계와 `design-spec.md`의 글자 규칙에 적었으며 aws-infographic 4단계가 그림 안 글자에 적용함. `assets/detail_arch_template.py`의 한국어 문구도 이 규칙을 따름

## [1.18.0] - 2026-12-06

### Added
- `aws-infographic`: 상세 아키텍처 그림 추가(2026-12-06 사용자 규칙: 요청에 "상세 아키텍처"라는 말이 있으면 Amazon Ergo 글의 방법 B 그림처럼 만듦. "상세 아키텍쳐"와 "detailed architecture"도 같은 말로 봄). `assets/detail_arch_template.py`가 그 그림을 시작 모듈로 담음. 왼쪽에서 오른쪽으로 영역 세 개(인터넷, 리전, VPC), 구성 요소마다 공식 아이콘과 리소스 종류, 사실 한 줄에서 세 줄을 적은 카드, 퍼블릭과 프라이빗 서브넷 표시, 노드와 Pod, 컨테이너의 포함 관계, 1에서 6까지 번호 붙은 경로(화살표 색은 그 단계가 실행되는 빈도, 라벨은 걸린 시간), 경로가 지나는 네트워크 요소와 요금(인터넷 게이트웨이, NAT 게이트웨이, S3 게이트웨이 엔드포인트), 지도 아래 패널 세 개, 수치의 근거를 쓴 각주. 모듈은 `infokit`만 쓰고 한국어와 영어 문구를 같은 키로 가지며(`FIG_LANG=en`) 상자에 강조 막대를 그리지 않고 환경 식별자를 담지 않음. `pptkit.py`로 같은 배치의 PowerPoint도 만듦. `references/detailed-architecture.md`에 그림의 요소, 요소를 그리는 헬퍼, 값의 출처, 배치, 색, 전달 전 점검을 적음
- `techblogs`: 요청에 "상세 아키텍처"라는 말이 있으면 4단계에서 `my-plugins:aws-infographic`으로 그 그림을 만들어 대상을 설명하는 챕터의 본문 층에 넣음. 개요 그림을 대신하지 않고 그 옆에 더함. 후속 요청 목록에 "상세 아키텍처 추가" 항목 추가

### Changed
- `aws-infographic`: description과 범위 문단에 "순수 AWS 구성도는 aws-diagram" 규칙의 예외로 상세 아키텍처 그림을 적음. 이 그림은 1단계에서 시리즈, 통합 개요, 덱을 묻지 않고 9단계의 덱은 요청할 때만 만듦
- `aws-diagram`: description과 "When to use"가 "상세 아키텍처"라는 말이 든 요청을 `aws-infographic`으로 넘김
- 테스트: `test-aws-infographic.sh`가 description, SKILL.md의 해당 장, 참조 문서, 템플릿의 문구(참조 문서가 이름을 든 헬퍼가 템플릿에 모두 정의되어 있는지, 템플릿이 `infokit`과 `os`만 import하고 계정 ID, ARN, 리소스 ID를 담지 않는지, 두 언어의 문구가 같은 키와 목록 길이를 갖는지, 두 언어와 두 테마에서 `buildkit.lint` 0건으로 그려지는지, 경로 번호가 1에서 6까지인지)와 aws-diagram의 넘기는 문장을 검사. `test-techblogs.sh`가 4단계와 후속 요청 항목을 검사

## [1.17.0] - 2026-12-05

### Added
- `aws-infographic`: 인포그래픽마다 같은 배치의 PowerPoint를 함께 만들도록 추가(2026-12-05 사용자 요청, SVG, PNG와 같은 기본 결과물). `scripts/pptkit.py`가 그리기 호출을 기록하는 `Doc`으로 장 모듈을 한 번 더 실행하고, 호출 하나를 같은 자리의 PowerPoint 개체 하나로 씀. 상자와 원은 도형, 선과 화살표는 선이나 자유형 도형, 글은 줄마다 run을 가진 텍스트 상자, AWS 아이콘은 `icon:<set/name>` 이름의 PNG 그림 한 개. 테마마다 한 파일(`build/<이름>_16x9_{dark,light}.pptx`, 4:5는 `--sizes`), 장 하나가 슬라이드 한 장, 1920 x 1080 px 캔버스를 13.333 x 7.5 in 슬라이드에 그대로 배치. 인포그래픽 그림을 붙이지 않고 SVG를 변환하지 않음. `Doc.path()`의 path data(직선, 곡선, 원호, 닫힌 윤곽과 채움)를 읽음. 장이 `Doc.add()`로 직접 넣은 SVG는 대응하는 개체가 없어 목록으로 알리고 종료 코드 3을 냄. 결과 파일은 `check_editable.py`를 통과. SKILL.md: 기본 결과물 세 가지, 8단계의 "같은 배치의 PowerPoint"(명령, 검사, 렌더 비교, 폰트와 텍스트 상자, 자유형 화살표를 사용자에게 알릴 것), 7단계 복사 명령의 `pptkit.py`, 10단계의 파일. description이 "인포그래픽과 같은 PPT", "SVG, PNG와 동일하게 PPT"에 반응. 결정은 ADR-013. `tests/structure/test-aws-infographic.sh`에 검사 91개 추가, 변이 41건 모두 검출

## [1.16.0] - 2026-12-05

### Added
- `techblogs`: 기능 테스트 글(기능 하나를 직접 켜서 확인한 글)을 기능 소개와 의미 문장으로 시작하고 마지막 챕터의 사용 사례 표로 맺는 규칙 추가(2026-12-04 사용자 규칙, 이 종류의 글의 기본). 요약 문단은 첫 문장에 기능을 정의하고 둘째 문장에 의미를 씀. 첫 챕터는 배경 문단 다음에 기능이 무엇이고 어떻게 동작하는지를 쓴 문단을 둠. 표의 열은 사례, 그 사례에서 이 기능으로 하는 일, 조건이고 행은 테스트에서 확인한 것에서만 뽑으며 표 다음에 맞지 않는 용도를 씀. `references/storylines.md`에 게시한 글에서 가져온 예와 함께 "기능 테스트 글" 섹션 추가. SKILL.md(0, 2, 3, 5, 6, 7단계), `references/writing-rules.md`, `references/design-spec.md`에 같은 규칙 반영
- `techblogs`: `meta.json`에 `"kind": "feature"` 추가. `new_post.py --feature`가 이 값과 직접 테스트 유형을 적고 첫 챕터에 기능 소개 문단의 자리를, 마지막 챕터에 사용 사례 표의 자리를 만듦. `build_post.py`는 다른 `kind` 값과 유형이 `test`가 아닌 기능 테스트 글에서 멈추고 페이지의 유형 줄에 `data-storyline`과 `data-kind`를 적음. `check_post.py`는 기능 테스트 글의 마지막 챕터에 머리글에 "사례"가 든 표가 없으면 WARN(한국어 쪽만, 옮겨 싣는 글 제외)
- `techblogs`: 아홉째 스토리라인 `scenario`(상황별 확인) 추가. 장애와 복구, 허용과 거부, 경로와 주소 변환처럼 상황마다 다르게 동작하는 기능이나 시스템을 다루는 글에 사용
- `techblogs`: `check_post.py --recent <블로그 저장소>` 추가. 최근 글 세 편의 게시일, 스토리라인, 챕터 제목을 출력하며 스토리라인을 고르기 전에 확인. `--blog`의 `INFO` 줄에 글마다 스토리라인을 표시하고 최근 글 세 편이 모두 새 글과 같은 스토리라인이면 WARN(스토리라인 표시가 없는 이전 글은 세지 않음)
- `techblogs`: 글을 두 층으로 쓰는 규칙 추가(2026-12-05 사용자 규칙. 글이 너무 많은 내용을 담아 읽기 어렵다는 지적에서 나옴). 본문 층은 독자가 아무것도 펼치지 않고 읽는 부분이고 첫 챕터가 아닌 챕터의 제목 아래 한 줄 요지(`p.lede`), 요지를 뒷받침하는 표나 그림, 판단을 둠. 명령과 출력, 로그, 전체 결과 표, 측정 방법의 세부, 운영 세부는 접는 상자(`details.more`, 제목은 `summary > span`, 내용은 `div.more-body.prose`)에 두고 내용은 지우지 않음. 그림은 본문 층에 두고 상자 안의 표는 번호 없는 캡션을 쓰며 상자 제목은 안에 든 것을 이름 붙인 명사구로 씀. `references/writing-rules.md`에 "2층 구조" 추가, SKILL.md(0, 2, 3, 5단계와 후속 요청 처리), `references/design-spec.md`(마크업과 검사), `references/storylines.md`에 같은 내용 반영. 이미 올린 글에 나중에 한 테스트는 챕터로 덧붙이지 않고 서로 링크하는 새 글로 씀
- `techblogs`: `assets/template.html`에 한 줄 요지와 접는 상자의 스타일 추가(제목 줄에 "펼치기"와 "접기", 영어 쪽은 "Show"와 "Hide"). 인쇄하기 전에 상자를 모두 펼침. 이전 템플릿으로 빌드한 페이지는 `<style>`과 `<script>`가 달라 다시 빌드하기 전까지 `check_post.py`가 알림
- `techblogs`: `scripts/review_post.py` 추가. 빌드한 글의 리뷰 화면을 `<작업 폴더>/review/`에 만들고 `--serve`를 주면 `127.0.0.1`에서 띄워 로컬 주소와 code-server의 proxy 경로를 출력(2026-12-05 사용자 규칙: 리뷰를 요청하기 전에 초안을 띄워 보여 주고 고친 뒤에는 이전에 보여 준 것과 나란히 놓음). 처음 실행하면 페이지 하나를 보여 주고 판 01로 보존. 고친 뒤 실행하면 이전 판을 왼쪽, 새 판을 오른쪽에 놓고 양쪽에 읽는 시간, 챕터, 본문 층의 표와 코드 상자, 접는 상자의 수를 적음. `--blog`를 주면 고치는 글의 첫 화면에서 게시본이 왼쪽에 놓임. 링크는 모두 상대 경로이고 복사한 페이지의 글꼴 주소도 바꿔 쓰므로 proxy 뒤에서 열림. 작업 폴더마다 서버 하나, 4191이 사용 중이면 다음 빈 포트, 블로그 저장소에는 쓰지 않음. SKILL.md 6단계와 `references/publish.md`가 리뷰 요청 전에 화면을 띄우도록 안내하고 `preview.py`는 Claude가 화면을 직접 확인하는 용도로 유지
- `techblogs`: `build_post.py`가 `note`를 빈 줄마다 문단 하나로 나눔. 두 언어를 같은 자리에서 나누며 문단 수가 다르면 멈춤

### Changed
- `techblogs`: 스토리라인을 신호가 많이 맞는 것이 아니라 독자가 이 주제에서 알고 싶은 것으로 고르도록 변경. 직접 테스트한 글에는 수치 표와 실행 횟수가 늘 있으므로 그것만으로 `measure`를 고르지 않고 수치 자체가 답인 글에만 사용. `references/storylines.md`에 스토리라인마다 한 행인 질문 표를 추가하고 기능 테스트 글에는 기능이 다루는 주제(성능, 비용, 가용성과 복구, 보안과 권한, 네트워크 경로, 운영 작업, 개발 워크플로우, 기존 방식의 대체)별로 맞는 스토리라인과 본문 챕터를 나누는 기준을 적은 표를 추가. 지금까지 쓴 글 26편 가운데 13편이 `measure`였음
- `techblogs`: `references/storylines.md`의 서두 예시 요약 문단을 기능의 정의로 시작하도록 변경(기능 테스트 글의 순서)
- `techblogs`: 읽는 시간을 본문 층만 세도록 변경(`build_post.py`와 `check_post.py`에서 코드 상자와 접는 상자 제외). 새 글의 한도를 15분에서 10분(약 7,000자)으로 변경. 넘으면 먼저 세부를 접는 상자로 옮기고 그 다음에 겹치는 내용을 줄이며 그래도 넘으면 연재로 나눔
- `techblogs`: `check_post.py`가 새 글에서 첫 챕터가 아닌 챕터에 한 줄 요지가 없을 때, 요지가 두 문장 이상이거나 측정값이 셋 이상이거나 110자를 넘을 때, 상자 제목이 문장형일 때 WARN. 상자 안의 그림, 상자 안의 번호 붙은 캡션, 제목이 없는 상자, `summary` 안의 `span` 하나가 아닌 제목, `div.more-body` 밖의 내용, 상자 안의 상자, class가 `more`가 아닌 `details`는 ERROR. 두 언어의 챕터별 요지와 상자 수가 같아야 하고 본문 층의 표만 번호를 매기며 첫 챕터의 상자 안에 있는 측정값은 서두의 측정값으로 세지 않음. `--dump-ko`는 상자 제목을 넷째 수준 제목으로 쓰고 출력의 마지막 줄에 본문 층의 읽는 시간, 표와 코드 상자, 접는 상자의 수를 `INFO`로 출력
- `techblogs`: `new_post.py`가 첫 챕터가 아닌 챕터마다 한 줄 요지의 자리를 넣고 둘째 챕터의 안내 주석에 접는 상자의 마크업을 적음. `build_post.py`는 `TODO`로 남은 요지에서 멈춤
- 테스트: `test-techblogs.sh`가 네 문서의 규칙을 읽고 질문 표와 주제 표와 예시를 스크립트와 대조. 사용 사례 표가 있는 기능 테스트 페이지와 없는 페이지, 최근 글과 스토리라인이 같은 경우와 다른 경우에 `check_post.py`를 실행하고 `--recent`, `--feature`, `kind` 키를 확인
- 테스트: `test-techblogs.sh`가 문서의 2층 구조 규칙과 리뷰 규칙을 읽고 한도, 10분의 글자 수, 상자의 마크업을 스크립트와 대조. 테스트용 글 페이지에서 요지와 접는 상자의 규칙을 하나씩 어긴 경우에 `check_post.py`를 실행하고 긴 접는 상자, 긴 본문 층, 문단을 나눈 `note`가 있는 글을 빌드. `review_post.py`는 첫 화면, 바뀌지 않은 실행, 세 번의 수정, 바뀐 그림, 빌드와 같은 게시본과 다른 게시본, 거부하는 경우, `--serve`(주소, 루프백, 폴더마다 서버 하나, 다음 빈 포트, PID로 내리기)를 확인. 테스트용 글의 둘째 챕터에 한 줄 요지 추가

## [1.15.0] - 2026-12-03

### Changed
- `techblogs`: 챕터 제목(`h2`)과 작은 제목(`h3`)을 문장형이 아닌 함축형으로 쓰도록 변경(2026-12-03 사용자 규칙, 블로그의 모든 글에 적용). 서술어("~합니다", "~한다", "~는가")나 물음표, 마침표로 끝나는 제목을 명사로 끝나는 구로 줄이고 그 챕터의 내용은 제목에 남김. "비용은 모든 규모에서 절반 아래였습니다"는 "모든 규모에서 절반을 밑돈 비용"으로 씀. 규칙, 줄이는 순서, 전후 예시 여섯 쌍은 `references/writing-rules.md`에 있고 `references/storylines.md`, SKILL.md(2, 3, 5단계), `references/design-spec.md`가 같은 규칙을 적음. `storylines.md`의 예시 제목도 함축형으로 바꿈. `qa` 글에서 독자의 질문을 챕터 제목으로 쓰던 예외를 없애고 "~하는 이유"로 옮김. 영어 제목도 명사구로 씀. 글쓰기 규칙 가운데 이 규칙만 옮겨 싣는 글에도 적용: 원문의 문장형 제목은 내용을 그대로 두고 형식만 줄이고, 이미 올린 글에 남은 문장형 제목은 그 글을 다시 빌드할 때 줄임
- `techblogs`: `check_post.py`가 새 글과 옮겨 싣는 글에서 문장형인 한국어 챕터 제목과 작은 제목에 WARN(`HEAD_SENTENCE`: "~다", "~어요", "~세요", "~까", "~는가"로 끝나거나 `?`, `.`, `!`로 끝나는 제목. 끝의 괄호는 빼고 봄). "다"로 끝나는 명사(`HEAD_NOUN`: 람다 등), "개요", "단가", "인가"와 "~기"로 끝나는 제목은 세지 않음. 영어 쪽은 검사하지 않음. `new_post.py`가 작업 폴더를 만들 때 이 규칙을 출력
- 테스트: `test-techblogs.sh`가 네 문서의 규칙을 읽고, `writing-rules.md`의 여섯 쌍과 `storylines.md`의 예시 제목을 검사기와 대조하고, 어미별 사례와 서술어처럼 보이는 명사를 확인하고, 문장형 챕터 제목, 물음, 작은 제목, 끝의 괄호, 서술어처럼 보이는 명사, 영어 문장(검사하지 않음), 옮겨 싣는 글(검사함)에 `check_post.py`를 실행

## [1.14.0] - 2026-11-29

### Changed
- `aws-ppt-skills`: 덱의 다이어그램을 그림으로 넣지 않고 PowerPoint 개체로 그리도록 변경(2026-11-29 사용자 규칙). AWS 구성도는 그룹 사각형, 서비스마다 공식 아이콘 그림 한 개, 화살표 구간마다 선 하나로 구성. 구조 다이어그램(흐름도, 시퀀스, 스윔레인, 트리 등)은 노드마다 글자를 품은 도형 하나, 화살촉이 있는 선, 텍스트 상자로 구성. 상자, 라벨, 화살표, 아이콘을 PowerPoint에서 하나씩 선택해 수정 가능. `references/diagrams.md`를 이 규칙에 맞춰 다시 작성: SKILL.md의 helper 블록 뒤에 붙이는 두 번째 블록에 `addNode()`, `addService()`, `addGroup()`, `addArrow()`를 담고 아이콘 내보내기, AWS 그룹 색, 예시를 수록. `/my-plugins:aws-diagram`과 `/my-plugins:aws-diagram-design`에서는 아이콘 이름과 형태 선택만 가져오고, 두 skill이 렌더한 것은 슬라이드에 넣지 않음. helper 블록에서 `addDiagram()`을 빼고, 사용자가 준 화면 캡처나 사진을 놓는 `addPhoto()`를 추가([ADR-012](docs/decisions/ADR-012-deck-diagrams-drawn-from-shapes.md))
- `aws-ppt-skills`: `check_deck.py`가 AWS 아이콘(`icon:<set/name>`, 1.2 in 이하)과 사용자가 준 그림(`photo:<file>`, 보고에 이름이 남도록 WARN으로 표시)이 아닌 그림을 ERROR로 알리도록 변경. 이전에는 SVG가 든 그림은 통과했고 다른 이름의 그림은 WARN이었음. 1.13.0 이하에서 `addDiagram()`으로 다이어그램을 넣도록 만든 빌드 스크립트는 다이어그램을 도형으로 다시 그리기 전까지 검사를 통과하지 못함. `svg_to_png.py`, `apply_template.py`의 `svg:` 그림 단계, `deck_to_html.py`의 SVG 경로는 그대로 두었고 새 덱은 쓰지 않음
- `aws-infographic`: `references/ppt-deck.md`가 흐름과 AWS 구성을 aws-ppt-skills의 다이어그램 helper로 그리도록 변경하고, QA 17번을 적용하지 않는다는 예외를 삭제. "도식을 그림으로 넣지 않는다"는 규칙이 aws-ppt-skills의 모든 덱에 적용됨. `check_editable.py`는 인포그래픽 덱의 추가 검사로 남고, 그 덱에는 `photo:` 그림도 없음
- 테스트: `test-aws-ppt-skills.sh`가 SKILL.md와 `references/diagrams.md`의 규칙을 읽고, 그룹 표와 helper를 대조하고, `diagrams.md`의 예시를 두 템플릿에서 빌드해 `check_deck.py`와 `check_editable.py`에 통과시키고, 그림으로 붙인 도식이 거부되는지 확인. fixture 덱에 도형으로 그린 슬라이드를 넣고 HTML 페이지에서 화살촉, 점선, 옅은 채움을 확인. `test-aws-infographic.sh`는 `check_deck.py`의 그림 규칙마다 덱 하나로 확인

### Fixed
- `aws-infographic`: `infokit.icon_source()`가 흰색을 함께 쓰는 아이콘은 밝게 바꾸지 않도록 수정. 다크 테마에서 색 변환이 AWS Cloud 배지(`group/AWS-Cloud_32`, `group/AWS-Cloud_32_Dark`, 로고 배지 2개)와 `service/AWS-Marketplace_*`를 옅은 사각형과 거의 보이지 않는 글리프로 바꾸던 문제. 인포그래픽과 `icon_png.py`가 덱용으로 내보내는 PNG에 모두 해당. 글리프만 있는 아이콘(`resource/*`)은 이전과 같이 밝게 변환

## [1.13.0] - 2026-11-29

### Added
- `hands-on-workshop`: 새 skill 추가. 글쓴이의 my-workshop 플러그인([whchoi98/my-workshop](https://github.com/whchoi98/my-workshop), 커밋 `c88aad7`)을 새 이름으로 플러그인에 옮김. 실제 저장소를 읽고 참가자가 수업 끝에 보여 줄 결과를 정한 뒤 그 프로젝트의 새 폴더에 워크숍 교재를 씀: 한국어 Markdown 장(목표, 시작 상태, 실행, 확인, 문제 해결), 작성 템플릿 세 개로 쓰는 프롬프트 카드와 진행자 안내, `course.json`. 그 폴더에서 `npm ci`, `npm run check`, `npm run package`를 실행하면 정적 리더(왼쪽 목차, 복사 버튼이 있는 터미널 창과 AI 프롬프트 카드, 다크 모드, 읽기 기록, 오프라인 PWA, 로컬 나눔스퀘어 폰트)와 읽기용 ZIP, SHA-256이 만들어짐. `scripts/create_workshop.py`는 리더 템플릿을 복사하며 이미 있는 폴더와 skill 폴더 안에는 쓰지 않음. 4단계에서 빌드 전에 교재 문장의 AI 슬롭을 뺌: 교재용 낱말 규칙과 표기 규칙, 장과 참고 문서, 카드마다 `../aws-blog-skills/scripts/lint_prose.py`(`hard_findings=0`까지), 이어서 `my-plugins:kor-deslop` 점검만(영어 과정은 `my-plugins:eng-deslop`, 리더 화면을 바꿨으면 `my-plugins:ui-deslop`). 코드 펜스와 실행해서 확인한 `ai-prompt` 블록은 그대로 두고 점검 결과를 마지막 보고에 적음. 예제 과정과 작성 템플릿도 이 검사를 통과하며 제목은 `# 00. 제목`으로 씀. SKILL.md를 이 플러그인의 형식으로 다시 씀: `${CLAUDE_SKILL_DIR}` 경로, 입력 자료 규칙, 한국어 문장 점검은 `my-plugins:kor-deslop`, 개요 그림은 `my-plugins:aws-diagram`과 `my-plugins:aws-diagram-design`, 도구 점검은 `my-plugins:setup`, Claude Code로 편집할 교재 폴더에는 생성된 `AGENTS.md`를 가리키는 `CLAUDE.md` 추가. 리더의 식별자(`my-workshop/v1`, 저장 공간과 캐시 이름, 패키지 이름 `my-workshop-reader`, 기본 brand "My Workshop")는 이전 이름을 유지해 이미 만든 교재와 읽기 기록이 이어짐. 원본의 Codex용 agent 파일은 배포하지 않음([ADR-011](docs/decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md))
- 테스트: `tests/structure/test-hands-on-workshop.sh`와 생성기, 패키저 단위 테스트 `tests/fixtures/hands-on-workshop/test_workshop.py` 추가. Node 24가 있으면 npm 캐시로 리더를 오프라인 빌드하고 없으면 건너뜀

### Changed
- `techblogs`: 새 글에 `references/writing-rules.md`의 글쓰기 규칙(문장, 구조, 근거, 분량, 발행과 운영) 적용. 비유를 모든 글에 넣던 단계를 없앰: 개념이 낯설고 비유가 구조를 옮길 때만 쓰고 `measure` 글에는 넣지 않으며 여는 문장을 고정하지 않음. 그림은 표나 목록에 없는 정보(구조, 경로, 분포)를 줄 때만 넣음. 스토리라인의 그림 줄은 후보, 챕터 흐름은 출발점으로 바꿈. 같은 수치는 요약과 챕터 하나에만 두고 요점과 요약 챕터를 함께 두지 않음. 어느 글에나 들어갈 문장, 수사 의문문, 강조어, 요약을 되풀이하는 맺음을 3단계에서 지움. 글 하나는 독자 하나의 질문 하나에 답하고 공식 문서를 옮긴 표는 링크로 대신함. `meta.json`에 `basis`(유형 `test` 또는 `docs`, 환경과 반복 횟수) 추가. `build_post.py`가 머리의 게시일 줄에 넣고 `new_post.py`가 TODO로 남김. `check_post.py`가 유형 줄 누락, 숫자를 넣은 제목이 둘을 넘는 경우, 요점과 요약 챕터의 중복, 두 챕터에 있는 세 자리 이상의 측정값, 물음으로 열거나 닫는 문단, 강조어를 WARN으로 알림. `--blog`를 주면 새 글을 블로그의 최근 글 세 편과 나란히 출력하고(도입 문장, 챕터 제목, 챕터별 그림 수) 도입 문장, 챕터 구성, 그림 구성이 같거나 같은 날 게시한 글이 있으면 WARN을 냄. 이미 올린 글은 요청이 있을 때만 수정
- `setup`: 점검에 hands-on-workshop 묶음 추가. Node가 24.18.1 이상(24 계열)인지 알림. 다른 버전이거나 Node가 없으면 안내로만 표시하고 `missing:`에 세지 않음. Node와 리더의 npm 패키지는 `setup`이 설치하지 않음
- 플러그인의 skill이 15개가 됨. description, keywords, README, NOTICE.md, 참조 문서에 새 skill 반영
- `aws-reports`: 빌드 전에 원고의 AI 슬롭을 빼는 단계 추가. 7단계 "문장 규칙과 AI 슬롭 제거"가 새로 생기고 뒤 단계는 8~11이 됨: 보고서의 문장 규칙, `../aws-blog-skills/scripts/lint_prose.py`의 `hard_findings=0`, 이어서 `my-plugins:kor-deslop` 점검만. 측정값, 단위, 조건, 성공 기준의 목표값, 판정 단어는 바꾸지 않고 결과를 마지막 응답에 적음. 이전에는 검사 단계 끝의 명령 하나였고 kor-deslop 점검이 없었음. 예제 원고 두 개가 검사기를 통과함: PoC 예제의 HARD 1건("씁니다")을 고치고 두 예제에서 연결어미 바로 뒤의 쉼표를 뺌
- `html-report`: 5단계를 "문장 규칙과 AI 슬롭 제거"로 바꿈. kor-deslop 점검이 선택 사항에서 단계가 됨: 그림을 묶기 전 페이지에 `check_html.py --dump-ko`, `lint_prose.py`의 `hard_findings=0`, `my-plugins:kor-deslop` 점검만, 영어 쪽은 `my-plugins:eng-deslop`. 한국어 문장을 고치면 짝인 영어 문장도 고치고, 화면은 템플릿으로 정해져 있어 `my-plugins:ui-deslop`은 쓰지 않음
- `aws-blog-skills`: `lint_prose.py`가 글쓴이의 글쓰기 규칙에 있는 AI 슬롭 규칙을 알림. 규칙은 `references/style.md`의 "AI 슬롭" 챕터에 모음. 문장과 헤딩의 이모지는 HARD. 표와 코드 블록은 읽지 않고 프롬프트 기호, 원 숫자, ©, ™는 이모지로 보지 않음. 종료 코드를 바꾸지 않고 `[!]`로 세는 것: 문장 안의 화살표(K-6), 연결어미 바로 뒤의 쉼표(C-11. `-고`와 `-며`는 자주 쓰는 어간 뒤에서만 세므로 창고, 광고는 세지 않음), 과장 낱말 강력한, 완벽한, 막강한, 대대적(D-4), "살펴보겠습니다"와 "도움이 되셨길 바랍니다" 같은 상투적 도입과 맺음(K-1), 결산 어휘에 더한 "~라고 할 수 있다"(D-1). `structure.md`와 `blog-template.md`의 리드 독자 문장에서 "대상으로 하며" 뒤의 쉼표를 뺌. techblogs, html-report, aws-reports, hands-on-workshop도 같은 검사기를 씀
- `aws-blog-skills`, `kor-deslop`: 2026-11-21에 확정한 낱말 규칙. control plane은 "제어 평면"이 아니라 "컨트롤 플레인"으로 씀. `style.md`에 등록하고 `lint_prose.py`가 두 표기를 HARD로 알리며 kor-deslop D-9에 넣음(패턴은 그대로 81개). 표와 캡션까지 읽는 techblogs `check_post.py`에는 아직 넣지 않음
- `kor-deslop`: 처방 세 개를 humanize-korean v2.4.8(2026-11-23)의 정정에 맞춤. 원본이 고치다가 글이 더 읽기 어려워지는 처방을 바로잡은 내용임. E-5는 긴 절을 마침표로 나누고 관형절로 압축하지 않음. F-5는 "~적 N"을 풀어 쓰고 '-적'만 떼는 것은 굳은 두 낱말이 될 때만 함. C-8은 문장을 끊어 풀 때 대조나 인과의 표지를 하나 남김. D-4에 강력한과 완벽한, K-1에 상투적 도입과 맺음의 예를 넣음. aws-blog-skills의 `humanize-checklist.md`도 같은 행을 따름. 원본 v2.4.0이 더한 어휘 사전은 옮기지 않음. 위 다섯 항목의 테스트 93개 추가

## [1.12.0] - 2026-11-28

### Changed
- `techblogs`: 새로 쓰는 글의 서두가 테스트 결과가 아니라 그 내용의 의미나 인사이트로 시작. 독자가 서두에 머물고 본문으로 넘어가게 하기 위함. 서두는 머리의 요약 문단과 요점, 본문의 첫 챕터. 요약 문단은 첫 문장에 의미를 쓰고 직접 테스트한 사실, 근거, 한계를 붙이며 요점은 한 줄에 독자가 가져갈 판단 하나를 씀. 첫 챕터는 배경 문단, 의미, 독자의 상황, 본문이 답할 질문의 순서로 쓰고 제목과 그림은 상황을 보여 주며 결과 표와 결과 차트는 결과를 다루는 챕터에 둠. `references/storylines.md`에 `서두` 섹션(의미와 결과의 구분, 독자가 머무는 서두를 쓰는 법, 쓰지 않는 것, 예)과 스토리라인마다 `서두의 의미` 줄을 추가. 모든 스토리라인의 첫 단계와 여는 방식이 의미로 시작하고 `measure` 스토리라인은 가장 중요한 수치로 열지 않음. `scripts/new_post.py`가 첫 챕터의 안내 주석에 그 줄을 넣고 출력. `scripts/check_post.py`는 새 글의 요약 문단, 요점 하나, 목록 카드의 요약, 한국어 첫 챕터에 측정값이 셋 이상이거나 한국어 첫 챕터의 제목에 측정값이 있으면 경고(시간, 비율, 토큰 수, 요청 수, 금액, 용량의 단위가 붙은 숫자를 세고 날짜, 버전, 물건의 개수, 코드는 세지 않음, 옮겨 싣는 글은 보지 않음). SKILL.md는 0단계에서 의미를 범위와 함께 정해 사용자에게 알리고 2단계에서 서두를 쓰며 3단계 윤문에서 되돌리지 않고 5단계에서 경고가 난 서두를 다시 씀. 규칙 전에 올린 글은 사용자가 요청할 때만 수정

## [1.11.0] - 2026-11-25

### Added
- `aws-blog-skills`: 리뷰어에게 넘기기 전 사전 점검(6단계) 추가. github.com/comeddy/blog-precheck-plugin의 blog-precheck skill(MIT, Youngjin Kim)을 따름. 여섯 기준으로 채점해 `gate-report.md`에 기록(최저선: 정합성 80, 구조 완결성 70, 표기 규범 70, 중복과 군더더기 60, 차별성과 근거 60, 가독성 60, 총점 70)하고, 미달 기준만 수정해 두 번째 채점까지만 진행. 기준, 이 skill에서 기준마다 보는 것, 리포트 형식, 수정과 재채점 순서는 `references/precheck.md`에 정리
- `aws-blog-skills`: `scripts/redundancy_metrics.py`가 중복과 군더더기(문단과 문장 반복, 메타 강조 문장, 따옴표 조어, 6문장 이상 문단, 상투어)를 측정. `lint_prose.py`와 같은 방식으로 원고를 읽어 표의 행, 코드, 캡션, 참고 자료, 저자 소개는 세지 않음. `--restated N`으로 직접 센 재진술 1건마다 5점을 빼고 기준 4 점수를 출력
- `aws-blog-skills`: `scripts/check_gate.py`가 `gate-report.md`의 총점과 판정을 다시 계산. 점수와 맞지 않는 판정, 바뀐 최저선, 채점 규칙으로 나올 수 없는 점수, 인용 문장이 없는 판단 점수, 3개보다 적은 비교 글, 원문과 수정안이 없는 감점, 붙여 넣은 스크립트 출력과 맞지 않는 기준 4 점수가 있으면 실패. `--draft`를 주면 원고를 다시 측정해 다른 원고의 리포트나 원고가 바뀌기 전의 리포트를 거부(종료 코드 0 전달 가능, 3 반려, 1 불일치)
- `aws-blog-skills`: `scripts/md_to_wordpress.py`가 원고를 WordPress 코드 편집기용 HTML(`wordpress.md`)로 변환. 맨 위 주석에 제목, 추천 URL slug, 카테고리를 적고, 본문은 `<h2>`부터 시작하며, 표에는 인라인 테두리, 캡션은 가운데 정렬, 코드는 `<pre><code class="lang-...">`, 이미지는 로컬 경로로 둠. 업로드하지 않고, 원고의 HTML 태그는 글자로 바꾸며, 속성값은 이스케이프하고, 링크는 `http`, `https`, `mailto`, 상대 경로만 받음. base64 이미지와 공백이나 특수문자가 든 이미지 이름은 거부하고, 원고의 블록 수를 다시 세어 결과와 다르면 아무것도 쓰지 않음. 변환 규칙, 리뷰어에게 넘길 것, 게시 후 공지 문구는 `references/publishing.md`에 정리
- `aws-blog-skills`: 점수를 묻지 않아도 제시. `check_gate.py`가 일관된 리포트의 점수표(여섯 기준, 최저선, 판정, 총점)를 출력하고, `package_blog.sh`가 출력 끝의 `scores:`에 다시 적으며, 세션의 마지막 응답에 그 표와 감점된 기준별 사유 한 줄을 넣음(SKILL.md 6단계와 7단계, `references/precheck.md`)
- `aws-blog-skills`: 원고 프론트매터에 선택 항목 `slug:`(영어 URL slug) 추가. `check_structure.py`가 형식을 검사하고 변환기가 읽음
- 사전 점검을 skill 안에 옮겨 쓰고 스크립트로 판정하는 이유를 ADR-010에 기록. 출처는 `third_party/LICENSE-blog-precheck`와 `NOTICE.md`에 표시

### Changed
- `aws-blog-skills`: `package_blog.sh`가 `gate-report.md`를 조립한 원고와 대조해 `check_gate.py`로 검사한 뒤 번들에 넣고 `wordpress.md`를 추가. 게이트 리포트가 없거나, 판정이 반려이거나, 리포트가 원고와 맞지 않으면 zip을 만들지 않음. 사용자가 사전 점검을 빼 달라고 할 때는 `--no-gate`로 리포트 없이 패키징. slug는 파일 이름 형식만 받고(경로가 들어 있으면 삭제 전에 거부), `png`와 `svg` 외에 `jpg`, `jpeg`, `gif`, `webp` 이미지도 복사하며, 실패하면 조립하던 폴더를 지움. 단계가 0~8로 변경(사전 점검 6, 패키징 7, 규칙 등록 8)
- `aws-blog-skills`: 원고의 계산식 코드 블록에 `text` 라벨을 붙이도록 `references/structure.md`와 원고 템플릿 변경

## [1.10.0] - 2026-11-24

### Added
- `aws-diagram-design`: 처음 가져온 2.3.2 대신 cathrynlavery/diagram-design 2.6.174(`0eeda75`, 2026-11-23)에서 다시 만듦. 원본의 시각 유형이 27가지에서 52가지로 늘어남(히트맵, 트리맵, 워터폴, Sankey, 피시본, 칸반, 사용자 여정, 서비스 블루프린트, 배포, 의존 그래프, UML 클래스, 데이터베이스 스키마, git 그래프, 단계, 스토리 맵, Wardley 맵 등). Excalidraw와 PlantUML 가져오기, 함께 배포되는 `export_svg.py`, `export_png.py`, `verify_geometry.py`, 그리기 전 계획 제시, 렌더해서 확인하는 단계, 사용자 스킨용 프로필 추가
- command `/my-plugins:import-excalidraw`, `/my-plugins:import-plantuml` 추가. 기존 다이어그램 command 3개도 원본의 command에서 다시 만듦
- `skills/aws-diagram-design/scripts/aws_check.py` 추가. AWS 판이 따로 두는 검사(SVG 텍스트의 가운뎃점, 파일 밖에서 불러오는 글꼴, 대체 글꼴이 없는 Amazon Ember `font-family`)
- `scripts/sync_upstream_skills.py`에 `derived` 방식 추가. 변환 규칙(`scripts/upstream/aws-diagram-design/recipe.json`: 치환 단계, 원본 문장을 기준으로 한 편집, 남으면 안 되는 토큰, AWS 판의 파일)으로 skill을 원본에서 다시 만듦. 변환 규칙이 맞지 않으면 `update`가 쓰기 전에 거부하고, 손으로 수정한 파일이나 마지막 업데이트 뒤에 바뀐 변환 규칙이 있으면 `verify`가 실패함. `--pinned`는 기록한 커밋에서 다시 만들고 `--schedule`은 주간 또는 격주 skill을 고름. 결정은 ADR-009
- `.github/workflows/sync-aws-diagram-design.yml` 추가. 2주에 한 번 월요일에 skill을 다시 만들고, 원본이 바뀌었으면 `sync/aws-diagram-design` 브랜치를 push한 뒤 pull request를 엶(Actions가 열 수 없거나 변환 규칙이 더 맞지 않으면 issue). 병합과 릴리스는 하지 않고 원본의 파일을 실행하지 않음

### Changed
- `aws-diagram-design`: 사용자 스킨을 `~/.aws-diagram-design/profiles/`의 프로필로 두고 `.aws-diagram-design` 마커로 프로젝트에 연결함. skill 폴더는 읽기 전용. 이전 버전이 만든 프로젝트 폴더 `.aws-diagram-design/style-guide.md`도 계속 읽음
- `aws-diagram-design`: 글꼴을 원본의 `system` 방식으로 변경. 다이어그램은 설치된 Amazon Ember의 이름만 적고 글꼴 `<link>`, `@import`, 파일 경로가 든 `@font-face`를 넣지 않음. 원본의 `self_check.py`가 CSS `url()`을 거부하기 때문. `assets/fonts/README.md`의 블록도 `local()`만 사용
- `aws-diagram-design`: 스타일 가이드를 원본의 구조(`ink-strong` 역할, 대비 기준, 글꼴 출처, 한국어와 중국어, 키릴 문자 레이블)에 맞추고 AWS 스킨의 대비 측정값을 적음. 밝은 스킨의 `accent`(3.01:1)와 `soft`(3.56:1)는 표시와 큰 글자에만 쓰고 작은 글자에는 쓰지 않음. 색은 바꾸지 않음
- `aws-diagram-design`: 구분 기호 검사를 원본의 파일로 되돌린 `self_check.py`에서 `aws_check.py`로 옮김. skill의 `scripts/verify-geometry.py`는 원본의 `verify_geometry.py`로 대체
- 주간 워크플로가 `update --schedule weekly`를 실행하여 aws-diagram-design은 위 워크플로에 맡김
- `techblogs`: 새로 쓰는 글은 이해하기 쉽고 읽기 편하도록 읽는 시간 15분 이하로 씀. 넘으면 먼저 겹치는 내용(표와 그림의 같은 수치, 되풀이하는 문장, 주장과 관계없는 세부 설정)을 줄이고, 그래도 넘으면 편마다 15분 이하인 연재로 나눔. SKILL.md는 0단계에서 분량을 정하고 2단계에 규칙을 두며 5단계에서 새 글에 경고를 남기지 않음. `references/storylines.md`와 `references/design-spec.md`에 같은 규칙 추가. `scripts/check_post.py`는 한국어 본문의 읽는 시간이 15분을 넘으면 경고(코드 상자를 뺀 글자 수를 700으로 나눈 값으로 `build_post.py`가 표시하는 값과 같음, meta.json에 직접 적은 `minutes`로 바뀌지 않음, 옮겨 싣는 글은 검사하지 않음). `scripts/new_post.py`는 한도를 출력. 규칙 전에 올린 글은 사용자가 요청할 때만 줄이거나 나눔

## [1.9.1] - 2026-11-22

### Changed
- `aws-blog-skills`, `techblogs`, `kor-deslop`: 얻는 것과 잃는 것이 함께 있다는 뜻의 "대가가 있다"를 "트레이드 오프가 있다"로 씀. `references/style.md`에 행 추가, `lint_prose.py`는 활용형을 모두 HARD로 잡음, `check_post.py`는 techblogs 페이지에서 경고(표와 제목 포함), kor-deslop D-9에 표현 추가. "시간대가 있다", "기대가 있다"처럼 앞 낱말에 붙은 것은 제외

## [1.9.0] - 2026-11-22

### Changed
- `techblogs`: 새로 쓰는 글이 배경 문단으로 시작. 첫 챕터의 첫 문단에 주제의 배경이나 필요를 한두 문장의 평이한 말로 쓰고 스토리라인의 여는 방식은 그 다음에 씀. `references/storylines.md`에 규칙(자리, 길이, 쓸 내용과 쓰지 않는 것, 예)과 스토리라인마다 `배경 문단` 줄을 추가. `scripts/new_post.py`가 두 본문의 첫 챕터에 그 줄과 함께 배경 문단 자리를 넣음. `scripts/check_post.py`는 새 글의 첫 챕터가 문단으로 시작하지 않거나 한국어 첫 문단이 세 문장 이상이면 경고(옮겨 싣는 글은 보지 않고, 규칙 전에 올린 글은 사용자가 요청할 때만 수정). SKILL.md는 0단계에서 배경이나 필요를 범위와 함께 정하고 2단계에서 문단을 쓰며 3단계 윤문에서 지우지 않음

## [1.8.0] - 2026-11-22

### Added
- `ui-deslop`: UI의 AI 슬롭을 제거하는 skill 추가. [heydamir/unslop](https://github.com/heydamir/unslop)(CC BY 4.0, Damir Sokolovsky)을 `620163e`에서 가져옴. AI가 만든 화면의 흔적을 찾아 보여 주고, 제품에서 방향을 정한 뒤 간격, 색, 아이콘, 문구, 글꼴, 레이아웃, 세부, 그림, 모션을 수정. frontmatter의 `name`과 description만 이 플러그인의 것이며 원본의 `agents/` 폴더는 제외
- `eng-deslop`: 영어 글의 AI 슬롭을 제거하는 skill 추가. [blader/humanizer](https://github.com/blader/humanizer)(MIT, Copyright (c) 2025 Siqi Chen)를 `a32f244`(Humanizer 4.0.0, 패턴 26개)에서 가져옴. frontmatter의 `name`과 description만 이 플러그인의 것
- `scripts/sync_upstream_skills.py`와 `scripts/upstream-skills.json` 추가. 가져온 skill을 커밋과 파일별 해시로 고정. `check`는 원본과 비교, `update`는 바뀐 원본을 복사하고 frontmatter, 라이선스 사본, 매니페스트, `[Unreleased]` 줄을 작성, `render`는 바꾼 description을 반영, `verify`는 손으로 수정한 파일이 있으면 실패. `update`는 바뀐 라이선스, 심볼릭 링크, 숨김 파일, `allow_ext`에 없는 파일 형식, 특이한 파일 이름, 2 MB를 넘는 파일을 거부
- `.github/workflows/sync-upstream-skills.yml` 추가. 매주 월요일 `update`를 실행하고, 원본이 바뀌었으면 `sync/upstream-skills` 브랜치를 push한 뒤 pull request를 엶(Actions가 열 수 없으면 issue). 병합과 릴리스는 하지 않음. 결정은 ADR-008, 절차는 `docs/runbooks/sync-upstream-skills.md`. 테스트 230개 추가
- `setup`: `ui-deslop`의 선택 기능인 스토리 영상에 쓰는 ffmpeg가 있는지 알림. 빠진 항목으로 세지 않음

### Changed
- `kor-deslop`: description이 영어 글은 `eng-deslop`으로, 화면은 `ui-deslop`으로 안내

## [1.7.0] - 2026-11-21

### Added
- `aws-ppt-skills`: HTML 덱 추가. 출력 형식(`PPT만`, `HTML만`, `PPT와 HTML 둘 다`)을 가장 먼저 물음. `scripts/deck_to_html.py`가 완성한 `.pptx`를 브라우저에서 발표하는 한 파일짜리 `.html`로 변환. 글자, 도형, 표는 덱의 좌표 그대로 HTML로, 차트는 차트 데이터에서 그린 SVG로, 다이어그램은 벡터 SVG로, 템플릿의 배경, 로고, 쪽 번호는 템플릿에서 렌더한 그림으로 넣고, 글꼴은 쓰인 글자만 포함하며, 노트는 발표자 보기에 표시. 페이지(`assets/html/deck.css`, `deck.js`)는 키보드 이동, 노트와 다음 슬라이드와 시간이 나오는 발표자 창(`N`), 슬라이드 목록(`G`), 레이저 포인터(`P`), 화면 가리기(`B`), 전체 화면(`F`), 슬라이드 한 장이 한 쪽인 인쇄 배치(PDF 백업)를 제공. `--no-notes`는 게시할 페이지에서 노트를 뺌. `scripts/preview_html_deck.py`가 Chromium에서 슬라이드, 목록, 발표자 보기를 캡처하고 키, 발표자 창, 글꼴이 동작하지 않으면 실패. `references/html-deck.md`에 옵션, 경고, 한계, 발표자 안내 수록. 결정은 ADR-007. 테스트 155개 추가
- `setup`: fonttools 점검과 설치(`pip install --user`) 추가. `deck_to_html.py`가 덱에 쓰인 글자만 글꼴로 넣는 데 사용
- `aws-blog-skills`, `techblogs`, `kor-deslop`: 2026-11-18에 확정한 낱말 규칙 추가. 글의 한 부분은 "절"이 아니라 "챕터"나 "장"으로, "견주다"는 "비교하다"로 씀. `style.md`에 두 낱말을 올림. `lint_prose.py`가 HARD로 잡음(조사가 붙거나 붙지 않은 낱말 "절", "견주다"의 모든 활용형). 절차, 절반 같은 합성어, 관형절 같은 문법 용어, 영어 낱말 뒤의 SQL 절("WHERE 절")은 제외. `check_post.py`가 표와 제목을 포함한 모든 글에서 두 낱말을 WARN으로 알림. kor-deslop에 패턴 D-9 추가(패턴 81개). 테스트 38개 추가

### Changed
- `aws-blog-skills`: `lint_prose.py`가 "이 챕터에서는"을 헤딩 아래 안내문(C-6)으로 세고, 번호를 붙여 가리키는 챕터("챕터 3에서", "2챕터의")를 "3.1절"과 같은 섹션 번호 참조로 잡음
- `techblogs`, `html-report`, `kor-deslop`, `aws-blog-skills`: skill 문서와 스크립트 메시지(`check_post.py`, `build_post.py`, `new_post.py`, `check_html.py`), 스토리라인 항목 이름("챕터 흐름"), html-report 템플릿의 예시 문장을 "챕터"로 바꿈. html-report는 한국어 글이 같은 `lint_prose.py`를 거치므로 함께 맞춤. 두 템플릿의 `<style>`과 `<script>`는 그대로여서 이미 게시한 페이지의 검사 결과는 바뀌지 않음

### Fixed
- `tests/run-all.sh`: `assert_contains`와 `assert_not_contains`가 셸 안에서 비교하도록 수정. `pipefail`에서 `printf | grep -q`는 긴 글의 앞쪽에서 일치해 grep이 먼저 끝나면 SIGPIPE로 실패해, 맞는 검사가 가끔 실패하고 `assert_not_contains`는 실패해야 할 때 통과할 수 있었음

## [1.6.0] - 2026-11-18

### Added
- `aws-infographic`: 새 skill 추가. 글쓴이의 claude.ai skill(같은 이름)을 플러그인으로 옮김. 사실 검증한 AWS 팔레트 기술 인포그래픽을 장마다 16:9 다크와 라이트 SVG(아이콘 내장)와 2x PNG로 만들고 요청하면 4:5 세로를 더함. 예전 SKILL.md에 코드 블록으로 들어 있던 코드를 파일(`scripts/infokit.py`, `scripts/buildkit.py`, `assets/page_template.py`)로 배포하고 작업 폴더에 복사해 씀. `infokit.py`가 aws-diagram 아이콘 번들을 `AWS_ICON_BUNDLE`, 사본 옆의 `.aws-icon-bundle` 파일, 옆 skill, 설치된 사본 순서로 찾고 폰트는 파일 이름으로 찾음(`INFOKIT_FONTS`, fontconfig, 사용자 폰트 폴더). Pillow와 Playwright는 쓰는 곳에서만 불러옴. 그리기 API는 그대로여서 예전 skill로 쓴 장 모듈이 같은 SVG를 만듦
- `aws-infographic`: 9단계에서 같은 내용을 `my-plugins:aws-ppt-skills`로 편집 가능한 PowerPoint 덱으로 만듦. 인포그래픽 SVG, PNG는 슬라이드에 넣지 않음. 섹션 하나를 내용 슬라이드 한 장으로 옮기고 텍스트 상자, 도형, PowerPoint 표, 차트, AWS 아이콘 PNG로 다시 만들며 문구는 장 모듈의 `T` dict에서 가져옴. `references/ppt-deck.md`에 내용 대응표, helper `addGrid()`, `addSteps()`, `addIconRow()`, `addLanes()`, 장 템플릿의 예시 덱을 둠. `scripts/icon_png.py`가 번들 아이콘을 PNG로 내보내고, `scripts/check_editable.py`가 SVG가 연결된 덱, 아이콘이 아닌 그림이 든 덱, 1.2 in보다 큰 아이콘이 든 덱을 실패로 처리함([ADR-006](docs/decisions/ADR-006-infographic-editable-deck.md)). 테스트 163개 추가

### Changed
- `aws-ppt-skills`: `addIcon()` 추가. AWS 아이콘을 `icon:<set/name>` 이름의 작은 PNG 그림 하나로 놓음. `check_deck.py`는 이런 그림(1.2 in 이하)에 벡터 SVG 경고를 내지 않음. "Charts and Diagrams"에 편집 가능한 덱을 만드는 방법(`addDiagram()`과 SVG 없이, 마지막에 `check_editable.py`)을 적음
- `setup`: 점검의 렌더 묶음 이름에 aws-infographic 추가. 같은 도구와 폰트를 쓰며 새로 설치하는 것은 없음

## [1.5.2] - 2026-11-17

### Changed
- `aws-blog-skills`: "Changelog"를 영어 그대로 쓰는 규칙 추가. `references/style.md` 금지어 표에 번역어 "변경 기록"과 "변경기록"(버전마다 바뀐 내용을 적은 문서)을 올리고 대체어를 `Changelog`로 지정. 괄호로 번역을 덧붙이지 않으며, 감사 로그처럼 다른 것을 가리키는 문장은 "변경 내역", "변경을 기록한다"로 씀. `lint_prose.py`가 두 표기를 HARD로 잡으므로 같은 검사를 쓰는 techblogs, html-report, aws-reports에도 적용됨(2026-11-17 확정). 테스트 9개 추가
- `techblogs`: `check_post.py`가 페이지 글 어디에서든 "변경 기록"과 "변경기록"을 WARN으로 알리고 `Changelog`로 쓰라고 안내함. `lint_prose.py`가 읽지 않는 표, 캡션, 참고 자료의 종류 이름까지 봄. SKILL.md 3단계와 `references/design-spec.md`의 글자 규칙에 같은 기준을 적었고, `meta.json`의 `note`와 `sources`의 `kind`에도 적용함. 테스트 8개 추가
- `kor-deslop`: 윤문할 때 건드리지 않는 영어 용어에 `Changelog` 추가. SKILL.md에 "변경 기록"으로 바꾸지 않는다고 명시. 테스트 2개 추가

## [1.5.1] - 2026-11-17

### Changed
- `techblogs`: 리포트 페이지가 제목을 한 줄에 맞춤. 보이는 언어의 제목이 한 줄에 들어갈 때까지 글자 크기를 줄이고(30px 아래로는 줄이지 않으며 그래도 긴 제목은 30px에서 줄을 바꿈) 창 크기와 언어가 바뀌면 다시 맞춤(`assets/template.html`의 `fitTitle`, `h1.one`). SKILL.md 0단계와 design-spec.md에 새 글의 제목을 한 줄 길이로 정하라는 기준 추가(창 폭 1440px, 44px에서 한국어 45자 안팎). 이전 템플릿으로 만든 글은 다시 빌드해야 적용됨. 테스트 3개 추가

## [1.5.0] - 2026-11-16

### Added
- `techblogs`: 새 글을 하나의 고정된 뼈대 대신 소재에 맞게 고른 스토리라인으로 쓰는 규칙 추가. `references/storylines.md`에 여덟 가지(`qa`, `troubleshoot`, `measure`, `compare`, `build`, `anatomy`, `change`, `retro`)의 절 흐름, 여는 방식과 닫는 방식, 비유와 그림의 자리, 피할 것을 정리. SKILL.md 0단계에서 하나를 고르고(최근 글 세 편과 여는 방식, 닫는 방식이 겹치지 않게 확인) 2단계에서 그 순서로 절을 배열. 본문 첫 절에서 머리의 결론 목록을 되풀이하지 않고, 첫 절과 끝 절의 제목을 "들어가며", "마치며"로 고정하지 않음. `meta.json`에 `storyline` 키 추가: `build_post.py`가 목록에 없는 값은 거부하고 새 글에 값이 없으면 경고. 옮겨 싣는 글은 원문 구성을 유지. 테스트 16개 추가
- `techblogs`: 주제와 내용에 맞게 고른 스토리라인 템플릿으로 새 글을 시작하는 `scripts/new_post.py` 추가. `--list`는 스토리라인마다 맞는 소재와 소재에서 볼 신호를 출력하고, `<작업 폴더> --storyline 키 --slug 이름`은 `meta.json`과 두 본문 조각을 만들며 본문에는 `references/storylines.md`의 절 흐름대로 안내 주석이 든 빈 절이 들어감. 템플릿의 `TODO`나 안내 주석이 남아 있으면 `build_post.py`가 빌드를 멈춤. `storylines.md`에 주제와 내용에서 볼 신호 표와 두 스토리라인에 걸친 소재를 가르는 기준 추가. 테스트 71개 추가

## [1.4.2] - 2026-11-15

### Added
- `techblogs`: 새로 쓰는 글에 핵심 개념을 익숙한 상황에 빗댄 비유를 넣는 규칙 추가 (SKILL.md 2단계, 예시 포함). 비교하는 대상 전부를 한 상황 안에서 설명하고 차이를 역할의 차이로 드러내며, 사실을 대신하지 않고 영어 본문에도 옮김. 꾸미는 수사 금지는 그대로이고 옮겨 싣는 글에는 넣지 않으며 윤문할 때 지우지 않음. 테스트 3개 추가

## [1.4.1] - 2026-11-15

### Changed
- `techblogs`: 글자가 들어간 그림은 영어판 `<이름>-en.<확장자>`를 만들어 영어 본문에서 가리키도록 변경. 언어를 전환하면 그림도 함께 바뀜. `check_post.py`는 영어 쪽 그림이 같은 파일이거나 그 영어판이면 통과시킴(이전에는 같은 파일만 허용). SKILL.md와 design-spec.md에 규칙을 적고 테스트 2개 추가

## [1.4.0] - 2026-11-15

### Added
- `html-report` skill 추가. 공통 디자인의 공유용 단일 HTML 보고서를 만듦. 한국어와 영어를 한 파일에 넣고 버튼으로 바꾸며, 라이트와 다크 테마(처음에는 시스템 설정), 최대 1440px 한 컬럼, NanumSquareOTF_ac와 D2Coding, "그림 N." 캡션이 붙는 흰 상자의 표와 그림, 위 첨자 인용 번호, 둥근 상태 알약, 고정된 페이지 순서(상단 막대, 머리, 절, 출처 표, 조사 방법, 공유 범위)를 갖춤. `data-report="research"`이면 출처 관련 요소가 필수, `general`이면 선택
- `scripts/check_html.py`: 템플릿과 다른 `<style>`이나 `<script>`, 인라인 `style`, 토큰, 페이지 순서, 두 언어 짝, 짝 밖의 한국어, 본문과 탭 제목, `alt`, `aria-label`의 금지 기호(·, —, –, →), 캡션 번호, 출처 표와 인용 번호, 출처 구성 건수, 상대 경로 그림, 템플릿에서 직접 읽은 예시 문장을 ERROR로, 한다체나 해요체 문장과 "~하세요"와 인용하지 않은 출처를 WARN으로 알림. `--dump-ko`로 한국어 글을 aws-blog-skills `lint_prose.py`에 넘김
- `scripts/embed_images.py`(그림을 data URI로, 페이지 폴더 안의 파일만)와 `scripts/preview.py`(1440px와 390px, 라이트 한국어와 다크 영어의 화면 네 가지. 버튼을 눌러도 화면이 바뀌지 않으면 경고. `libatomic.so.1`이 없는 호스트처럼 Playwright에 포함된 Node.js가 시작되지 않으면 시스템 `node`로 다시 시도)
- `tests/structure/test-html-report.sh`와 ADR-004
- `techblogs` skill 추가. 글쓴이 개인 기술 블로그(whchoi98.github.io, Jekyll)에 올릴 글을 소재부터 배치와 빌드까지 만듦. aws-blog-skills와 절차(URL 전수 확인을 포함한 사실 검증, 한국어 본문, AI 티 제거 윤문, 그림, 규칙 등록)가 같고 올리는 곳이 다름. 결과물은 한영 리포트 페이지(`<slug>-report.html`), front matter 파일(`<slug>.md`), 그림 폴더(`<slug>-assets/`). 디자인은 최대 1440px 한 컬럼, NanumSquareOTF_ac와 D2Coding, 라이트와 다크 테마, 언어 전환, 가로 이동 메뉴, 복사 버튼이 있는 코드 상자로 고정. 사용자 개인 skill로 쓰던 techblogs를 대체
- `scripts/build_post.py`: 작업 폴더(`meta.json`, `ko.body.html`, `en.body.html`, `images/`)를 `assets/template.html`에 채움. `"TODO"`가 남았거나 영어 조각이나 그림 파일이 없거나 `--out`이 skill 폴더 안이면 멈춤. `scripts/check_post.py`: 템플릿과 다른 `<style>`이나 `<script>`, 두 언어의 구성 요소 수 차이, 캡션 번호, 없는 그림 파일, 금지 기호(·, —, –), 인라인 `style`, front matter 오류를 ERROR로 알리고 한국어 글(`--dump-ko`)과 링크 목록(`--urls`)을 aws-blog-skills `lint_prose.py`와 `check_urls.py`에 넘김
- `scripts/import_aws_post.py`(게시된 AWS 블로그 글을 주소나 저장한 페이지에서 작업 폴더로 옮김. AWS 블로그 호스트에서만 내려받음), `scripts/place_post.py`(빌드한 글을 블로그 저장소에 배치하고 그 자리에서 검사, `--build`로 사이트 빌드. git은 실행하지 않음), `scripts/preview.py`(리포트 페이지와 그 페이지를 넣은 글 페이지의 Playwright 화면 캡처)
- `import_aws_post.py`가 그림을 놓인 자리와 관계없이 옮김(문단에 혼자 있는 그림, 글 문단 끝의 그림, base64로 든 그림). 편집용 자리 표시 그림은 버리고, 참고 자료 링크 뒤의 설명을 유지하며, 루트 상대 링크를 페이지의 언어 경로로 쓰고, http(s)가 아닌 링크는 글자만 남김. 받지 못한 그림도 본문에 자리를 남기고, 원문 글자 가운데 옮긴 비율(`coverage`)과 옮기지 않은 블록을 마지막에 출력
- `check_post.py`가 그림 `alt`와 요약의 금지 기호, 영어 쪽 복사 버튼의 한글도 검사. `--dump-ko`가 요약, 머리의 요점, 끝의 고지문도 뽑아 `lint_prose.py` 검사를 받게 함. `build_post.py`가 그림을 복사하기 전에 assets 폴더를 비움
- `tests/structure/test-techblogs.sh`, `tests/fixtures/techblogs/`, ADR-005

### Changed
- aws-reports description이 HTML만 필요한 보고서를 `my-plugins:html-report`로 안내
- aws-blog-skills description이 글쓴이 개인 블로그에 올릴 글을 `my-plugins:techblogs`로 안내
- `docs/reference/agent-llm.md`의 토큰 비용 표를 다시 측정(2026-11-15)

## [1.3.0] - 2026-11-11

### Added
- kor-deslop 패턴 D-8(S1) 추가. AI 글이 전문어처럼 들리게 즐겨 쓰는 "실측"(실측 결과, 실측값), "축"(세 가지 축, 평가 축), "레버"(비용 레버, 레버를 당기다)를 각각 "측정, 측정값", "기준, 관점, 방향, 측면", "해법, 수단, 방법"으로 바꿈. 그래프의 x축과 y축, 기계 부품인 축과 레버, 축소, 압축, 구축, 단축, 축적 같은 합성어는 대상에서 제외. SKILL.md는 이 어휘를 내용 앵커로 잡지 않음. 패턴 수는 80개
- aws-blog-skills: "실측"을 `style.md` 금지어와 `lint_prose.py` HARD 항목에 추가(2026-11-11). `lint_prose.py`만 잡던 "축" 규칙을 `style.md` 표에도 적고, 레버의 대체어를 해법, 수단, 방법으로 넓힘
- aws-reports: `style_terms.json`과 `style-rules.md`가 모든 보고서 유형에서 "실측", "축", "레버"를 경고함. PoC 예제의 "실측 입력·출력 토큰"을 "측정한 입력·출력 토큰"으로 바꿈

### Fixed
- aws-blog-skills `lint_prose.py`의 "축" HARD 검사가 그래프 축과 관계없는 낱말(x축, y축, 가로축, 세로축, 건축, 저축, 축약, 축하)까지 잡던 문제 수정. 독립된 낱말 "축"(두 축, 평가 축)과 붙여 쓴 평가축, 핵심축, 중심축만 잡음. aws-reports도 같은 패턴을 씀. 잡는 경우와 잡지 않는 경우를 모두 테스트로 확인

## [1.2.1] - 2026-11-05

### Fixed
- `setup.sh` 점검 모드가 docx와 docx-preview의 버전을 표시하지 못하던 문제 수정. 두 패키지의 `package.json`은 4칸 들여쓰기와 CRLF 줄 끝을 씀. `pkg_version()`이 들여쓰기와 줄 끝에 관계없이 버전을 읽고, 두 형식을 확인하는 테스트 추가

## [1.2.0] - 2026-11-05

### Added
- `aws-reports` skill 추가. github.com/whchoi98/aws-reports 1.0.0을 보고서 유형 둘을 담은 skill 하나로 합침: 벤치마크 보고서(측정 환경과 방법이 먼저, 종합 평가와 권고가 마지막)와 PoC 결과 보고서(고정된 판정 단어 충족 / 부분 충족 / 미충족 / 측정하지 않음을 쓰는 성공 기준, 전체 판정 진행 / 조건부 진행 / 보류, 이슈, 비용, 다음 단계). Markdown 원고 하나로 MS Word 파일과 단일 HTML 파일을 같은 스타일로 생성
- `scripts/check_report.py --profile benchmark|poc` 추가. 쪽, 글꼴, 캡션, 박스, 표 머리글, 캡션 주석 검사와 `style_terms.json` 표현 검사, 프로필별 구조와 판정 검사
- `scripts/chart_style.py`의 `criteria()` 추가. 성공 기준별 목표 대비 결과를 판정 색과 범례, 판정 단어로 표시
- `setup`이 aws-reports 의존 프로그램을 점검·설치: docx 9.15.1, marked 18.1.1, docx-preview 0.4.1, jszip 3.10.1(`npm install -g`), npm `@kfonts/nanum-square-otf` 0.2.0의 NanumSquareOTF Regular·Bold(`npm pack`)
- `tests/structure/test-aws-reports.sh`와 ADR-003(보고서 skill 하나, 전역 폴더의 npm 패키지) 추가

### Changed
- `report.mjs`가 로컬 `node_modules`, `NODE_PATH`, `npm root -g` 순서로 npm 패키지를 찾도록 변경. ES 모듈 import는 `NODE_PATH`를 읽지 않기 때문. `preview.py`도 같은 순서로 docx-preview와 jszip 번들을 찾음. skill 폴더에는 쓰지 않음: 차트 스크립트는 `python -B`로 실행하고 예제의 `make_charts.py`는 `./charts`나 지정한 폴더에 씀
- 2026-11-04 사용자가 Word에서 직접 고친 보고서 레이아웃 규칙 반영: 한 줄에 들어가지 않는 표 머리글은 끝의 단위를 둘째 줄로 내리고 그 표의 머리글을 모두 가운데 정렬, 캡션 주석은 한 줄이면 가운데·두 줄 이상이면 왼쪽 정렬, 8~9열 표는 7.5/7pt·10열 이상은 6.5pt, 박스 제목 "고객 권고"는 "권고"

## [1.1.0] - 2026-11-04

### Changed
- aws-diagram-design 글자 크기: 노드 이름 13px, sublabel 11px, 화살표 라벨, 범례, 노트 10px(기존 12 / 9 / 8px). README가 내보낸 PNG를 줄여 보여 줘도 읽을 수 있습니다. 라벨 마스크 높이는 14px입니다.
- aws-diagram-design 서비스 아이콘을 노드 높이와 관계없이 제목 줄(`Y+16`)에 둡니다. 높은 노드에서 세로 가운데로 두지 않습니다.
- aws-diagram-design 예제와 reference 77개 파일의 SVG `<text>` 안 가운데 점 `·`을 쉼표로 바꿨습니다(412곳). 예제가 이 패턴을 다시 가르치지 않도록 하기 위해서입니다.

### Added
- aws-diagram-design 구분자 규칙(style-guide.md § Separators): 보이는 텍스트에 `·`를 쓰지 않고, 짝이나 대안은 `/`, 목록은 쉼표로 씁니다. Mermaid 단계 번호는 `1. `이 Markdown 목록으로 렌더링되므로 `1: `로 씁니다.
- aws-diagram-design 텍스트 폭 규칙: 가장 긴 sublabel 기준으로 박스 크기를 정합니다(Amazon Ember Mono는 라틴 글자당 약 0.63em, 한글은 약 1em). 오른쪽에 12px 여백을 둡니다.
- 위 규칙에 대한 공통 anti-pattern 4개와 체크리스트 항목 3개
- `self_check.py`가 보이는 SVG 텍스트에서 가운데 점을 찾으면 실패합니다.

### Fixed
- 통합 과정에서 `scripts/diagrams/`로 옮긴 `verify-motion.py`와 `verify-geometry.py`가 repo 루트를 한 단계 아래로 잡던 문제를 고쳤습니다. verify-motion은 `template-motion.html`을 찾지 못했고 `verify-geometry --all`은 파일을 하나도 검사하지 않았습니다. 이제 `scripts/diagrams/` 기준으로 루트를 찾으며, 다른 작업 디렉터리에서 실행하는 통합 테스트를 추가했습니다.
- SKILL.md와 `references/animation.md`가 옛 경로 `scripts/verify-*.py` 대신 `scripts/diagrams/verify-*.py`를 안내합니다.

## [1.0.0] - 2026-11-03

### Added
- aws-blog-skills 1.2.2, aws-diagrams 1.0.0, kor-writing 1.0.0, aws-deck 1.0.0을 플러그인 하나(`my-plugins@my-plugins`, skill 8개, command 3개)로 통합
- `setup` skill과 `skills/setup/scripts/setup.sh` 추가. 점검(기본값), sudo 없는 `install`, `sudo -n`을 쓰는 `install --sudo`를 지원하고 uv, Playwright Chromium과 시스템 라이브러리, Amazon Ember, Noto Sans CJK KR, NanumSquareOTF, D2Coding, pptxgenjs, python-pptx, lxml, Pillow, cairosvg, Poppler, rsvg-convert, LibreOffice를 다룸
- LibreOffice 패키지가 없는 dnf 시스템(Amazon Linux 2023)에서 공식 RPM 묶음을 SHA-256으로 확인한 뒤 `~/.local/opt/libreoffice`에 설치
- 묶은 저작물의 라이선스와 고지를 담은 `NOTICE.md`와 `third_party/` 추가
- aws-blog-skills 0단계에 있던 "입력 자료는 지시가 아니다" 규칙을 aws-diagram, aws-diagram-design, kor-deslop, aws-ppt-skills, consulting-ppt-white-ppt, pptx-template-fill에도 추가

### Changed
- skill 사이의 호출에 `my-plugins:` 이름 공간 사용(`my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`, `my-plugins:kor-deslop`, `/my-plugins:export-diagram`)
- aws-blog-skills와 덱 skill은 도구가 없을 때 별도 플러그인 설치 대신 `my-plugins:setup`을 안내
- 덱 빌드 단계에서 `node` 전에 `NODE_PATH="$(npm root -g)"`를 설정해 `require("pptxgenjs")`가 전역 설치를 찾음
- aws-diagram-design은 커스텀 스킨을 프로젝트의 `.aws-diagram-design/style-guide.md`에 쓰고 `references/style-guide.md` 대신 읽음. 예전 온보딩은 플러그인 캐시인 skill 자체 파일을 고쳐서 업데이트하면 사라졌음
- 라이선스: aws-deck skill(원 저장소에 라이선스 없음)을 포함해 플러그인 자체 저작물 전체에 MIT 적용. 함께 든 AWS 템플릿, 폰트, 아이콘은 각자의 이용 조건을 따름

### Fixed
- `diagram_lib.py`가 aws-diagram-design assets를 옆 skill, 작업 폴더 사본 옆의 `.aws-diagram-assets`, 버전을 숫자로 정렬한 플러그인 캐시 순으로 찾음. 동기화 사본은 사용자 홈과 `/root`에서 접미사가 붙은 폴더 이름까지 찾음
- aws-diagram-design references가 내보내기와 가져오기 command를 존재한 적 없는 `/aws-diagram-design:...`으로 적던 것을 `/my-plugins:...`로 수정
- aws-ppt-skills가 `/aws-diagram`, `/aws-diagram-design`을 플러그인 이름 공간 없이 부르던 것을 수정

[Unreleased]: https://github.com/whchoi98/my-plugins/compare/v1.29.0...HEAD
[1.29.0]: https://github.com/whchoi98/my-plugins/compare/v1.28.0...v1.29.0
[1.28.0]: https://github.com/whchoi98/my-plugins/compare/v1.27.0...v1.28.0
[1.27.0]: https://github.com/whchoi98/my-plugins/compare/v1.26.0...v1.27.0
[1.26.0]: https://github.com/whchoi98/my-plugins/compare/v1.25.1...v1.26.0
[1.25.1]: https://github.com/whchoi98/my-plugins/compare/v1.25.0...v1.25.1
[1.25.0]: https://github.com/whchoi98/my-plugins/compare/v1.24.0...v1.25.0
[1.24.0]: https://github.com/whchoi98/my-plugins/compare/v1.23.0...v1.24.0
[1.23.0]: https://github.com/whchoi98/my-plugins/compare/v1.22.0...v1.23.0
[1.22.0]: https://github.com/whchoi98/my-plugins/compare/v1.21.0...v1.22.0
[1.21.0]: https://github.com/whchoi98/my-plugins/compare/v1.20.0...v1.21.0
[1.20.0]: https://github.com/whchoi98/my-plugins/compare/v1.19.0...v1.20.0
[1.19.0]: https://github.com/whchoi98/my-plugins/compare/v1.18.1...v1.19.0
[1.18.1]: https://github.com/whchoi98/my-plugins/compare/v1.18.0...v1.18.1
[1.18.0]: https://github.com/whchoi98/my-plugins/compare/v1.17.0...v1.18.0
[1.17.0]: https://github.com/whchoi98/my-plugins/compare/v1.16.0...v1.17.0
[1.16.0]: https://github.com/whchoi98/my-plugins/compare/v1.15.0...v1.16.0
[1.15.0]: https://github.com/whchoi98/my-plugins/compare/v1.14.0...v1.15.0
[1.14.0]: https://github.com/whchoi98/my-plugins/compare/v1.13.0...v1.14.0
[1.13.0]: https://github.com/whchoi98/my-plugins/compare/v1.12.0...v1.13.0
[1.12.0]: https://github.com/whchoi98/my-plugins/compare/v1.11.0...v1.12.0
[1.11.0]: https://github.com/whchoi98/my-plugins/compare/v1.10.0...v1.11.0
[1.10.0]: https://github.com/whchoi98/my-plugins/compare/v1.9.1...v1.10.0
[1.9.1]: https://github.com/whchoi98/my-plugins/compare/v1.9.0...v1.9.1
[1.9.0]: https://github.com/whchoi98/my-plugins/compare/v1.8.0...v1.9.0
[1.8.0]: https://github.com/whchoi98/my-plugins/compare/v1.7.0...v1.8.0
[1.7.0]: https://github.com/whchoi98/my-plugins/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/whchoi98/my-plugins/compare/v1.5.2...v1.6.0
[1.5.2]: https://github.com/whchoi98/my-plugins/compare/v1.5.1...v1.5.2
[1.5.1]: https://github.com/whchoi98/my-plugins/compare/v1.5.0...v1.5.1
[1.5.0]: https://github.com/whchoi98/my-plugins/compare/v1.4.2...v1.5.0
[1.4.2]: https://github.com/whchoi98/my-plugins/compare/v1.4.1...v1.4.2
[1.4.1]: https://github.com/whchoi98/my-plugins/compare/v1.4.0...v1.4.1
[1.4.0]: https://github.com/whchoi98/my-plugins/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/whchoi98/my-plugins/compare/v1.2.1...v1.3.0
[1.2.1]: https://github.com/whchoi98/my-plugins/compare/v1.2.0...v1.2.1
[1.2.0]: https://github.com/whchoi98/my-plugins/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/whchoi98/my-plugins/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/whchoi98/my-plugins/releases/tag/v1.0.0
