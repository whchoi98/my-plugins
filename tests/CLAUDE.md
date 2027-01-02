# Tests Module

## Role
Harness tests for the dev hooks, for invariants of the shipped my-plugins plugin (fifteen skills, five
commands, manifests, licenses, docs), and for the behavior of the scripts it ships. Bash + `jq` + Python 3;
no model calls. Network: only local HTTP servers on 127.0.0.1, for the URL checker and for the review screen of
techblogs, and one refused connection to a proxy address on 127.0.0.1 (`video_thumb.py` of techblogs asked for a title
it was not given); the reference-source checker is pointed at git repositories made in `$TEST_TMP` (`file://`). Optional tools
(`node`, `claude`) are skipped when absent. Run with `bash tests/run-all.sh [filter]`.

## Key Files
- `run-all.sh` — runner. Defines `pass`/`fail`/`skip` and `assert_*`, `cd`s to the repo root, exports
  `CLAUDE_PROJECT_DIR` and a scratch dir `$TEST_TMP`, then **sources** every `tests/**/test-*.sh`.
  Uses `set -uo pipefail` without `-e`, so a `grep` that finds nothing cannot abort the run.
  `assert_contains` and `assert_not_contains` compare inside the shell (`[[ … == *needle* ]]`): a
  `printf | grep -q` under `pipefail` fails by SIGPIPE on an early match in a long text. Where a pattern is needed,
  write `grep -q PATTERN <<<"$X"`; `test-plugin-structure.sh` fails on a pipe into `grep -q` in any test. The filter is
  a grep regex matched against the path under `tests/` without `.sh`: `hooks` and `structure` select a
  directory, `scripts`, `integration`, `kor-deslop`, `plugin-structure` select one file.
- `hooks/test-hooks.sh` — hook files, settings registration, stdin-JSON behavior, exit codes
  (PreToolUse exit 2, `--staged` exit 1), commit-msg trailer removal, all in throwaway git repos;
  check-doc-sync sends each reminder once per `session_id` (state under a scratch `TMPDIR`; no dedupe
  without a session_id or in manual runs; a path-like id stays inside `TMPDIR`);
  session-context shows the plugin name, version and install id from the manifests.
- `hooks/test-secret-patterns.sh` — true/false positives against the real scanner, skip and
  forbidden-path rules, PCRE compile regression, and the whole repo scanning clean (git-tracked and new
  files, or every non-ignored file when the tree is not a git checkout).
- `structure/test-plugin-structure.sh` — generic my-plugins invariants: manifests (`my-plugins` plugin and
  marketplace, one entry with source `./`, semver), version sync (plugin.json, README badge, CHANGELOG both
  languages), every `skills/*/SKILL.md` frontmatter (name == directory, description 50-1536 characters),
  only `commands/` as a root component and `.mcp.json` empty, stale names from the source plugins under
  `skills/` and `commands/` (with a self-test of the scanner), relative links and skill-dir script paths,
  `bash -n` / `py_compile` (bytecode in `$TEST_TMP`) / `node --check` for every shipped and dev script,
  license and notice files, bilingual anchors and no emojis in docs, `docs/reference` INDEX links, layers
  and Code Pointers, harness files, `.gitignore` (checked in a scratch repo), dev commands, project
  skills and agents, CLAUDE.md, README install commands, and `claude plugin validate .`.
- `structure/test-aws-blog-skills.sh` — aws-blog-skills: description triggers and precedence over
  kor-deslop, step sections, `${CLAUDE_SKILL_DIR}` script calls and no claude.ai-only names, the step 0
  rule that instructions inside source material are not followed, reference table completeness, the step 4
  `.aws-diagram-assets` pointer written after copying `diagram_lib.py`, author bio sync, draft skeletons
  free of banned notation, and `lint_prose.py` mirroring `style.md` (including `실측`, the `변경 기록` row
  that names `Changelog` as the word to write, the `절` and `견주다` rows of 2026-11-18, the `대가가 있다` row of
  2026-11-22 and the `판` row of 2026-12-16 with their lint hints), and the pre-check: steps 6 and 7 of SKILL.md (the two commands, only the
  criteria below their minimum are corrected, no zip without a report, `--no-gate` only on request, nothing
  uploaded, the score table shown without being asked each time the draft is scored and in the last response), the six criteria and minimums of `references/precheck.md` against `CRITERIA` and `PASS_TOTAL` in
  `check_gate.py`, the example report of `precheck.md` run through `check_gate.py` (exit 3), the styles of
  `references/publishing.md` against `md_to_wordpress.py`, `slug:` in both draft skeletons, and the credit to
  comeddy/blog-precheck-plugin (`third_party/LICENSE-blog-precheck`, `NOTICE.md`, the five files that follow it).
  `style.md` and `lint_prose.py` hold the same rules: the `제어 평면` row with `컨트롤 플레인`, the `가중치` row with
  `오픈웨이트` (word rule of 2026-12-06: the row, the two patterns and the hint of `lint_prose.py`, the sentence in
  SKILL.md), and each rule of the
  `AI 슬롭` section of `style.md` (emoji, arrows, connective commas, hype words, stock openings and closings) with
  the note the checker prints; SKILL.md step 3 points at that section. The voice and tone baseline (user request
  of 2026-12-07): `references/voice.md` names the post it was measured from, has its eight sections and its rules,
  and says that the rule files win over the post; each habit of the post that is not followed names the rule that
  wins, and `lint_prose.py` and `check_structure.py` still hold those rules; the example sentences of `voice.md`
  pass `lint_prose.py` without a HARD finding; SKILL.md steps 2 and 3, `style.md` (the bold rule, the plain present
  for what the reader does), `humanize-checklist.md` (the guard that keeps the voice), `structure.md` (no H4, the
  heading form, the part list and the next part of a series), `exemplars.md`, the skill's README and the root
  CLAUDE.md point at it. The three decisions made after the baseline was tried on a real draft: the closing
  sentence in `structure.md` and `blog-template.md` has no "여러분", the 서법 보존 guard and SKILL.md step 3 allow
  a recommendation to become the plain present only on the user's request with every changed sentence reported,
  and `voice.md` gives way to a confirmed form of `style.md` (the forms it names are in `style.md`).
  The word rule of 2026-12-08 (kor-deslop D-10: a figurative verb or adverb put on a thing or an abstract idea):
  one row per word in the table of `style.md` (갈리다, 가르다, 조용히, 무너지다, 터지다, 짚다, 닫힌다, 점유하다,
  배선하다), each with the plain words to write, what the row leaves alone and the same hint in `lint_prose.py`;
  nine patterns of `HARD_RE` that carry the date of the rule; the sentence of the first row that states the rule
  for all nine; and the two sentences of SKILL.md (the words with their replacements, the linter with what it
  leaves alone).
  The second batch of 2026-12-08: twelve more rows of the table, each ending with the marker of the batch
  (`2026-12-08 확정, 둘째 묶음`) and holding the plain words and what the row leaves alone; twelve hints of
  `HARD_RE` with that marker beside the nine of the first batch; the paragraph of SKILL.md that names the twelve;
  and the 문장 원칙 bullet on the length of a paragraph (four sentences, split where the content changes).
- `structure/test-aws-blog-skills-scripts.sh` — runs the aws-blog-skills scripts on fixture drafts in
  `$TEST_TMP`: `lint_prose.py` and `check_structure.py` exit codes, the `실측` and `축` rules (the axis
  metaphor flagged, chart axes and compounds such as `x축`, `압축` not), the `변경 기록` rule (both spellings
  flagged with `Changelog` as the hint, `Changelog` itself not), the word rule of 2026-11-18 (`절` for a part
  of the text in four forms and every form of `견주다` flagged; `절차`, `절반`, SQL clauses, `관형절` and
  `의견 주시면` not; a numbered `절` reported once; `이 챕터에서는` counted as C-6; a numbered `챕터`
  reference flagged, a count of `챕터` not), the word rule of 2026-11-22 (every form of `대가가 있다` flagged with
  `트레이드 오프가 있다` as the hint; `시간대가 있고` and `기대가 있습니다` not), the word rule of 2026-12-16 (`판` for a version
  flagged with `버전` as the hint; `판단`, `판정`, `게시판`, `배포판`, `개정판` and a counted `판` not), the bold rule of 2026-12-07 (a bold
  lead sentence and bold list labels not counted, bold in the middle of a sentence counted as J-1 without
  changing the exit code, a bold lead sentence measured apart from the sentence after it), `package_blog.sh` bundle
  (`wordpress.md` and `gate-report.md` inside) and no zip on a failure, without a gate report, on a 반려 report,
  on a verdict the scores do not support and on an image name the converter refuses (`--no-gate` packages
  without the report), the score table at the end of the output (`scores:`, the whole block for a pass, the
  round and the failing criterion for a round 2 hand-over, `scores: none` with `--no-gate`), `redundancy_metrics.py` (each of the six measures with a penalty worked out by hand,
  table rows, code, the reference list and the bio not counted, `--restated`), `check_gate.py` (totals and
  verdicts worked out by the fixture writer, not by the checker: the boundary at total 70, a criterion below
  its minimum under a high total, round 2, a lowered minimum, missing evidence, a missing pair, criterion 4
  against the script's number), `md_to_wordpress.py` (the comment, no h1, byline or hr, the exact markup of
  tables, captions, images, code and nested lists, escaped raw HTML, the three slug sources, refused images
  including a name with U+202F, the second count, nothing written on a failure, the draft template),
  the optional `slug:` in `check_structure.py`, the inputs that gave a wrong result in the review of the first
  version (a title that closes the comment, a code span inside `href` or `alt`, `javascript:` links, a fence
  with an info string, a change of list kind, lost list items, `C#` in a heading, italic before a Korean
  particle, an image followed by text, a byte-order mark, CRLF, a form feed in code; quotation pairing, a
  sentence ending in a bracket and similar sentences in the metrics; impossible scores, fewer than three
  compared posts, tampered metrics and `--draft` in the checker; a path in the slug, `jpg` images and a stale
  report in the packaging), `check_urls.py` OK/FAIL/REDIRECT against a local server, `render_diagrams.py`
  argument guard, and the diagram generator set up by running SKILL.md step 4's copy lines with an empty
  `HOME`. Also the word rule of 2026-11-21 (`제어 평면` in both spellings flagged, `컨트롤 플레인` not), the word
  rule of 2026-12-06 (`가중치` flagged only in a text about an open-weight model; routing, scoring and quantization
  weights and `오픈웨이트` not) and the
  AI-slop rules of 2026-11-29: an emoji in a sentence or a heading is a HARD finding (one per emoji with a
  variation selector or a keycap; none in a table or a code block; a prompt mark, a circled digit, © and ™ are
  not emoji), while arrows in a sentence, commas right after a connective ending (also before a line break; not after a noun that ends in
  고), hype words, stock openings and closings and `~라고 할 수 있다` are counted without a HARD finding, and the
  clean draft has no count over its threshold.
  The word rule of 2026-12-08: for each of the nine words a sentence with several of its forms (exit 1, the count
  and the hint, no other finding) and a sentence with its look-alikes and literal uses, which is left alone
  (엇갈리다, 헷갈리다, 가르치다, 되짚다, 점유율, 배선 as a noun, a connection or a file that is closed,
  `클러스터지만`); `문서가 짚는` is reported once, by the rule it already had.
  The second batch of 2026-12-08: for each of the twelve words a sentence with several of its forms (exit 1, the
  count and the hint with the marker of the batch) and a sentence of look-alikes and literal uses that is left
  alone (눈에 띄다, 띄어쓰기, 글자가 깨지다, 손이 닿다, 일정이 잡히다, 내용을 담은 파일, 규칙을 지키다, an item
  put into a list, 달라야, 골라야, 벌써, `이 편이 빠릅니다`). The paragraph rule: a paragraph of five sentences is
  one soft `[!]` finding with `hard_findings=0`, a paragraph of four is none, and a list item of five sentences is
  not counted.
  The context corrections of 2026-12-15 (`CONTEXT_WORDING`, no word rule): four sentences of the GPU draft give four
  `[검토]` lines with exit 0, and stacked layers, things that interact, a choice without an object, quotations, code,
  a URL, a block quote and fenced text give none; the last alternative of each pattern (2026-12-16) finds the
  sentences that were corrected and the same wording on other objects (two for each of the three hints, each
  named, exit 0 and `hard_findings=0`) and leaves `고르게`, `편집자가 고른`, a stacked `층`, a floor and the
  corrected sentences alone; one pattern per hint in `lint_prose.py`; the sentence on how a `[검토]` line is
  handled in SKILL.md of aws-blog-skills, techblogs (steps 3 and 5), html-report, aws-reports and
  hands-on-workshop, the limit sentence of a docs-type post in techblogs `writing-rules.md` and the bullets of
  "출처 서술" in `style.md`.
  The context correction of 2026-12-18 (SQL 문 for 문장 said of an SQL statement): four sentences give four `[검토]`
  lines with exit 0 and `hard_findings=0`, each named (`SQL 문장`, `문장을 실행하면`, `실행한 문장`, `UPDATE 문장`);
  a sentence of prose, the corrected sentence, code and a quotation give none; one pattern carries the hint; the
  sentence of the six documents (SKILL.md of the five skills, `style.md`) and the row of kor-deslop `patterns.md`.
  The corrections of 2026-12-26: `이득` and `까닭` flagged with the hint, `부당이득`, the gain of an antenna or an
  amplifier and `까닭 없이` left alone; four sentences give four `[검토]` lines, each named with its hint, and the
  corrected sentences, a named person, `두 리전`, a quotation and code give none. `test-techblogs.sh` compares the
  two patterns of both scripts, `test-integration.sh` looks for both words in the text of the writing skills.
- `structure/test-kor-deslop.sh` — kor-deslop: pattern table integrity (A-J severities, K without,
  unique IDs, A-17 reserved, category placement, cited IDs exist), one pattern count (A-J + K rows of
  `patterns.md`) in README (both languages), `skills/CLAUDE.md`, CLAUDE.md, SKILL.md and the
  aws-blog-skills `humanize-checklist.md`, description triggers, sections, `Changelog` among the English terms
  the polish leaves untouched, the D-9 word row (S1, its words and exclusions, not content anchors), the change-rate
  snippet, the humanize-korean notice, D-9 naming `가중치` for the published files of a model with `오픈웨이트`
  (2026-12-06), and the rows changed on 2026-11-29: D-9 names `제어 평면`, D-4 names
  강력한 and 완벽한, K-1 the stock openings and closings, and the E-5, F-5 and C-8 prescriptions follow
  humanize-korean v2.4.8 (`humanize-checklist.md` quotes the same E-5 and F-5; the notice names the version).
  The update of 2026-12-08, read from the source up to the commit `scripts/reference-sources.json` records: the
  fifteen rows brought over from the source (S2), the sentences of the header and of the D section, 23 rows by the
  phrase each must hold, the G-3, H-1 and H-4 prescriptions, the D-10 row (S1, the nine words, the plain word for
  each, what it leaves alone) and the content-anchor line of SKILL.md that names the same nine words; the second
  batch of the same day (eight more verbs in D-10 and four words in D-9 with the plain word for each and what is
  left alone, the sentence of the anchor line that names the twelve, the D-9 note on how it differs from X-16 of
  the word list), the paragraph rule (row K-10, ten K principles, the bound of four sentences in E-3), the D-10
  row of `humanize-checklist.md` naming the second batch, and the count of 98 patterns;
  `references/lexicon.md` (197 rows with 197 different IDs, both tables holding the number of rows their headings
  give, no empty cell, no arrow, dash, middle dot, slash or plus sign); the count of 197 in SKILL.md, the README in
  both languages, `skills/CLAUDE.md`, CLAUDE.md, `docs/architecture.md` and `docs/reference/agent-llm.md`; the source
  note and the notice with the commit that was read, the last release and the five differences from the source;
  the update of 2026-12-16 (lexicon 1.5: 68 `WEB-` and 14 `ISS-` rows, only WEB-003 and WEB-010 under a condition,
  no comma right after a connective ending in a new row, WEB-010 leaving 레이어 for a level of a technical
  structure, WEB-099 reporting a whole sentence as a candidate, WEB-038 and WEB-028 following the author's word
  rules; the bound of self-check 2 for a short text with its example worked out from the numbers of the sentence,
  the same bound in `humanize-checklist.md`; the table of context corrections in `patterns.md` with the sentences
  corrected on 2026-12-15, without a middle dot and without a pattern ID);
  and `humanize-checklist.md`, every row of which is a row of `patterns.md` with the same severity, twelve of them
  compared by their text, the D-10 row among them.
- `structure/test-aws-reports.sh` — aws-reports: description triggers for both report types, the source-material
  guard, `style_terms.json` (valid patterns, `실측`, `축` and `레버` flagged but chart axes and
  compounds not, known profiles, no stale `고객 권고` outside the rule rows), no
  `node_modules` or `__pycache__` in the skill, examples' `make_charts.py` writing outside the skill folder; when
  `node` and the npm packages are reachable (local, `NODE_PATH` or `npm root -g`), both examples built into
  `$TEST_TMP` and checked clean with their profile, the table-header and caption-note layout rules on a fixture,
  negative checks (uncentered two-line header, flipped note alignment, PoC wording and structure), and the
  `npm root -g` lookup through a scratch npm prefix. Skipped parts say why. SKILL.md step 7 (AI slop removed
  from the manuscript before the build: the rules, the `lint_prose.py` command given once, kor-deslop check-only,
  what stays unchanged), the pointers back to it in steps 9 and 11, and both example manuscripts passing
  `lint_prose.py`.
  The code block of 2026-12-11 (a macOS terminal window with a copy button in the HTML file, the plain box in Word):
  the statements of SKILL.md step 6 and `markdown-spec.md`, the styles of `report.mjs` (the dark window, the three
  window buttons, no shadow, nothing that moves, the print rule), the copy script written only for a page with a
  code block, and the five messages of `check_report.py`; with node and the packages, a manuscript written in
  `$TEST_TMP` with three blocks (a language, none, one inside a box): three windows with the names `bash`, `text`
  and `yaml`, three copy buttons, one script after `main`, escaped code, and the Word file holding the code without
  the button label or the language name; the PoC example page carries no script; seven changed copies of the page
  that the checker refuses (a block outside a window, no copy button, a button without `type="button"`, no language
  name, no copy script, a changed button color, a light box).
- `structure/test-html-report.sh` — html-report: description triggers, sections, the sharing scope asked for,
  design-spec.md token colors present in the template, the raw template failing only on its placeholders, a
  filled copy passing `check_html.py` and its `--dump-ko` text passing `lint_prose.py`, one mutation per rule
  (missing pair, `·`, `→`, a dash in the tab title, a template sample sentence left in the summary and in a
  method item, `border-left`, appended CSS, inline `style`, removed toggle script, changed token, caption number,
  citation, source-mix count, Korean outside a pair, page order, 한다체, 해요체 and a 한다체 list item, general
  mode), and `embed_images.py` embedding an image and refusing a path outside the page folder. The filled copy
  breaks every remaining sample sentence through `check_html.template_samples()` (bytecode to `$TEST_TMP`).
  SKILL.md step 5 (AI slop removed before the page is bundled: the rules, `check_html.py --dump-ko` on the page,
  kor-deslop check-only as a step and not an option, eng-deslop for the English side, no ui-deslop), the pointers
  in steps 6 and 8, and `--dump-ko` writing the Korean text of a page whose pictures are not embedded yet (exit 1).
  The design rule of 2026-12-08 (no side accent bar, side-tab card or pill badge): a status of the template is bold
  text in its color (`.pill` with no padding, radius or fill, no `-bg` token left), the language and theme switch
  is the only capsule, no rule draws a border on the left or the right only, `CSS_RULES` of `check_html.py` pins the
  status rule, `design-spec.md` and SKILL.md state it, and a page whose status is drawn as a capsule again is an
  ERROR that names the rule (exit 1).
  The code block of 2026-12-11 (a macOS terminal window with a copy button): the styles of the template (the dark
  window, the three window buttons drawn by CSS, no shadow, nothing that moves, the print rule, no `pre.box` and no
  `--code` token left), the sample markup, the copy script with its fallback, the 13 colors of the code block
  section of `design-spec.md` all present in the template, the statements of `design-spec.md`, the description and
  SKILL.md step 4, three `CSS_RULES` of `check_html.py`; ten changed copies of the filled page (a block in the
  earlier plain box, a block that is no window, no copy button, a button without `type="button"`, no language name,
  no `code` element, a changed button color, a light box, a changed button rule, a changed copy script), each an
  ERROR with exit 1; and `--dump-ko` leaving the label of the copy button out of the Korean text.
- `structure/test-techblogs.sh` — techblogs: skill files, description routing, sections and the commit and push rule,
  every path, script and skill named in SKILL.md and references, the template names the blog layout and `preview.py`
  depend on, the title fit (`fitTitle`, `h1.one`) named in both the template and design-spec.md, the `Changelog`
  rule and the word rule of 2026-11-18 in SKILL.md step 3 and in the text rules of design-spec.md, template `[[tokens]]`
  equal to the keys `build_post.py` fills, the meta.json example in design-spec.md, and the background paragraph
  rule (SKILL.md steps 0, 2 and 3, the `배경 문단` section and the line of every storyline in storylines.md before its
  opening line, design-spec.md; `new_post.py` puts the place of the paragraph with that line first in the first section).
  The reading-time rule of 2026-11-22, since 2026-12-05 for the main layer and 10 minutes (detail into folding boxes
  first, then overlap cut, then a series): SKILL.md steps 0, 2 and 5, storylines.md, design-spec.md and the line
  `new_post.py` prints.
  The opening rule of 2026-11-28 (a new post opens with the meaning or the insight of its content, results from the
  second section on): SKILL.md steps 0, 2, 3, 5 and 7, the `서두` section of storylines.md with its two example
  paragraphs counted by `check_post.py` (the one to follow passes, the one to avoid warns, the count the text names is
  the count of the checker), the `서두의 의미` line of every storyline between its background line and its opening
  line, design-spec.md, and the guide and the line `new_post.py` writes.
  The development rule of 2026-12-19 (the summary paragraph as an introduction, an insight and a conclusion, key points
  that are findings it does not state, a chapter as reason, explanation, result, cause and judgement, all of it fitted
  to the topic): the statements of SKILL.md steps 0, 2, 3, 5 and 7 and of the follow-up, the `전개` section of
  storylines.md held against `STORYLINES` of `build_post.py` (one row per storyline, the five parts of a chapter, the
  six kinds of chapter), the example to follow in one paragraph (`THESIS_PARAS`, `PARA_MAX`), design-spec.md, the
  line `new_post.py` prints, `build_post.py` on a summary paragraph with blank lines (one `p.thesis`, both languages,
  a different paragraph count stops the build, one paragraph is left as it was), and `check_post.py` on changed copies
  (three paragraphs, five sentences in one paragraph, four key points, a key point that repeats a measured value, the Korean side only,
  `--dump-ko` with one paragraph per part). The key point of the fixture is a finding of its own for that reason.
  The reading-flow rule of 2027-01-02 (a short opening, one example for the whole post, a chapter that starts from the
  result of the one before it, one or two folding boxes, 6 to 7 minutes as the target, posts to read next): the
  statements of SKILL.md, the limits held as one value in the scripts and the documents (`TARGET_MINUTES`, `FACTS_MAX`,
  `FOLD_MAX`, `NEXT_MAX`), the names in the template that the blog's report layout uses (`.cols`, `.main`, `.rail-box`,
  `readingState`, `paintRail`, `data-embed`), `rail: true` in the front matter, the two parts `#next` and `#series` with
  every value that stops the build, the addresses and titles looked up with `--blog`, and `place_post.py` stopping at a
  blog whose layout has no `page.rail`. The fake blogs hold that layout and the post the fixture leads to.
  The fixture `fixtures/techblogs/work/` is built in `$TEST_TMP` and passes `check_post.py` (ERROR 0, WARN 0) and
  `lint_prose.py`; then one edit of the built copy per `check_post.py` rule (`<style>`, `<script>`, leftover token, TODO,
  inline `style`, layout hooks, section ids, menu links, component and section counts, caption numbers, image file,
  alt, remote image, canvas, table scroll box, code box, `·`, `—`, inline code exempt, the WARN rules (among them
  `변경 기록` and `변경기록` in a table cell or a heading, with `Changelog` left alone, and `절` and `견주다`
  with `절차`, `절반` and an SQL clause left alone, `대가가 있다` with `시간대가 있고` and `기대가 있습니다` left
  alone, `판` for a version with `판단`, `게시판`, `배포판` and a counted `판` left alone, the same pattern in
  `check_post.py` and `lint_prose.py`, and the background paragraph: a Korean first paragraph of three
  sentences or a first section that does not start with a paragraph, with inline code, the dots of a date, the
  English sentence count and republished posts left alone, and the opening: three measured values in the summary
  paragraph, in a key point, in the excerpt or in the Korean first section, or one in its title, with minutes followed
  by seconds as one value and dates, versions, counts of things, caption numbers, inline code, neighbouring table
  cells, the English side and republished posts left alone), front matter,
  the reading time (a Korean body of 7,280 characters builds as 10 minutes and passes, 7,420 builds as 11 and
  warns with that number; `minutes` written by hand, a long code box and a republished post do not change it),
  `--blog`). `build_post.py` stops on unfinished input and on an `--out` inside the skill folder (tried on a copy of
  the skill); `import_aws_post.py` reads the saved page `fixtures/techblogs/aws-post.html` (sections, table, code box,
  references; an image on another host is warned about, not fetched); `place_post.py` runs on a fake blog repository
  with `git` and `bundle` stubbed (existing slug, `--replace`, category and icon checks), always with `--no-review`:
  the gate of the final review has its own file. `preview.py` and `--build`
  are not run.
  The writing rules of 2026-11-29: `references/writing-rules.md` (five groups, the twenty rules word for word, not for
  republished posts), the SKILL.md statements that apply them (scope, body, polishing, figures, checks, report, rule
  registration), the analogy as a condition and no fixed lead-in sentence, the same rules in `storylines.md` (no analogy
  in a `measure` post), `design-spec.md` and `publish.md`, and the limits of the documents equal to the checker's
  (`TITLE_NUM_MAX`, `RECENT`, `EMPHASIS`, `BASIS_KO` and `BASIS`, twelve titles that do or do not hold a number).
  The rest of the same draft (brought over on 2026-12-26): the statements in SKILL.md, `writing-rules.md`,
  `storylines.md` and `design-spec.md` (one reader in `meta.json`, a value named in words outside its chapter, no
  separate paragraph on where an analogy ends, no figure that lays a table or a list out again); `build_post.py`
  on an empty `reader`, a pair instead of one sentence, none in a new and in a republished post, and the sentence
  absent from the page; `check_post.py` on an analogy that opens with a fixed sentence, on one in a `measure` post,
  and on what is neither (its content first, words that only contain the syllables, inline code, another storyline).
  The title form of 2026-12-03 (a chapter title and a small title are a noun phrase, not a sentence): the rule in
  `writing-rules.md`, SKILL.md, `storylines.md` and `design-spec.md`, no question as a chapter title any more, the six
  pairs of `writing-rules.md` and the seven example titles of `storylines.md` held against `sentence_heading()`,
  twenty-one sentences by ending and twenty nouns and noun phrases that only look like one; `check_post.py` on a
  sentence as a chapter title, a question with a small title, a closing parenthesis, look-alike nouns, an English
  sentence (not checked) and a republished post (checked: the rule holds for every post); the line `new_post.py` prints.
  The feature-test post and the storyline chosen by the topic (2026-12-04): the statements in `storylines.md` (the
  section `기능 테스트 글` and the choice by the question of the topic), SKILL.md, `writing-rules.md` and `design-spec.md`;
  the documents against the scripts (the question table with one row per storyline of `build_post.py`, the topic table
  naming known storylines only and `measure` in fewer than half of its rows, the example table of use cases with the
  header word of `check_post.py`, the example summary with two measured values at most and the example feature
  introduction with none, one kind in `build_post.py`, `check_post.py` and `new_post.py`). `build_post.py`: the kind in
  the output, `data-storyline` and `data-kind` on the basis line, an unknown kind, a feature-test post with a `docs`
  basis or without a basis. `check_post.py` on a feature-test page built from the fixture with a table of use cases:
  it passes; the header renamed, the table in another chapter, the English header renamed (not read), no kind, a
  republished post, the header word in a post that is no feature test. With `--blog`: three recent posts with the
  storyline of this one warn, one other storyline or one post without the mark ends the run, a post without a
  storyline is not compared, posts without the mark on both sides are no run, the row of a feature-test post says so.
  `check_post.py --recent`: the three newest posts written for the blog, newest first, an empty blog, a folder that is
  no blog repository. `new_post.py`: nine storylines, the two closing lines of `--list`, no kind and no feature guide
  without `--feature`; with it the kind between storyline and basis, a tested basis, the feature introduction after
  the background paragraph of the first section and the table of use cases at the end of the last one in both bodies,
  and the filled template built and told by the checker that the table is missing.
  `check_post.py` on copies of the fixture page: no basis line, a basis line without a type (ERROR), without the number
  of runs, a post written from documents; three and two titles with a number; key points with and without a summary
  section; a three-digit value in two sections and a two-digit one; a paragraph that opens or closes on a question, one
  with a question inside and a quoted one; emphasis words. With `--blog` on a fake repository: no other post, a twin
  (opening, make-up of the sections), a post of the same day with the same figures, the same ending of the opening
  sentence, the three newest only, republished posts and the post itself left out. `build_post.py`: an unknown basis
  type, a basis without English, a new post without basis (WARN), a `docs` basis. `new_post.py`: the basis TODO and the
  line that names the rule file.
  The two layers of 2026-12-05 (a one-line finding under each chapter title after the first, detail in folding
  boxes, the reading time of the main layer): the statements in SKILL.md, `writing-rules.md` (a sixth group between the
  five of 2026-11-29, whose twenty rules are still counted without it), `design-spec.md` and `storylines.md`; the
  limits, the characters of 10 minutes and the markup of the box as one value in `check_post.py`, `build_post.py`,
  `new_post.py` and the documents; the styles of the template. `check_post.py` on copies of the fixture page, whose
  second section has a finding: no finding, a finding on one side only (ERROR), two sentences, three and two measured
  values, more than 110 characters; a box in the right form, with a table and an unnumbered caption, with a numbered
  caption, a figure, no title, a title outside a `span`, markup next to the `span`, no class, a box in a box, content
  outside `div.more-body`, a box on one side only (ERRORs), a title that reads as a sentence (WARN), a middle dot in
  a title; a code box inside a box and measured values inside a box of the first chapter counted apart; the last
  `INFO` line; `--dump-ko` with the finding and the box title; a republished post without findings. `build_post.py`:
  12,000 characters inside a box are no reading time and the same text in the main layer is, a finding left as
  `TODO`, a note split by a blank line, in one language only (stops) and not at all. `new_post.py`: the place of the
  finding in every section after the first, its guide, the markup of the box once and the line it prints.
  `review_post.py` (the review screen): the statements in SKILL.md step 7 and `publish.md`; an unbuilt folder, the
  first screen (one frame, the counts, relative addresses, the kept version with its figure and digest), an unchanged
  run, a revision (the earlier version left, the new one right, both heads), a second revision with the link to the
  first, a figure changed under its name, a published post that equals the build and one that differs on a fake blog
  repository (left frame, fonts linked, nothing written there), the later comparison with the kept version, the
  refusals, and `--serve` through a driver that starts two servers on a free port of 127.0.0.1, reads the screen over
  HTTP, checks the listening address in `/proc/net/tcp`, asks a second time for the same folder, and stops both by PID.
  The detailed architecture figure (user rule of 2026-12-06): the statements of step 4 (the wording and its two
  other spellings, `my-plugins:aws-infographic`, the reference it reads, next to the overview figure, untested
  setups stated, no environment identifier, both languages from one module), the follow-up bullet, and that the
  reference exists. The word rule of 2026-12-06 (`가중치` for the published files of a model is written `오픈웨이트`):
  the bullet of step 3, the line of the text rules, the two patterns shared with `lint_prose.py`, and
  `check_post.py` warning in a post about an open-weight model only, with routing weights left alone.
  The chapter number in the title and the notice in the head (user rules of 2026-12-06): no `eyebrow` in the
  template, `new_post.py` and `import_aws_post.py`, the notice style of the template, one notice sentence in
  `build_post.py` (`NOTICE`), `check_post.py` (`NOTICE_KO`), SKILL.md, `design-spec.md` and `writing-rules.md`, and
  the statements of the rule in those documents and the root `CLAUDE.md`. `build_post.py`: the notice closes the date
  row once and in both languages, the number is inside the `h2` and in the menu of both languages, a post with an
  origin carries no notice, a `p.eyebrow` in either body and a numbered title left as `TODO` stop the build.
  `check_post.py` on copies of the built fixture: a number above a title, numbers that do not start at 1 and numbers
  that differ between the languages (ERRORs), a later chapter without a number and a numbered first chapter (WARN),
  two titles with a number next to a numbered chapter (not counted), no notice, another sentence, the sentence in
  the body only (ERRORs); on a republished post: the notice (ERROR), no numbers and a numbered first chapter (no
  warning), numbers out of order (ERROR). `new_post.py`: 1, 2, 3 in the titles after the first in both bodies.
  The design rule of 2026-12-08 in the template: a status is bold text in its color (no fill, no `-bg` token), a
  quotation has a soft fill and no border on one side, the menu links are the only capsule, and `design-spec.md`
  says both. The word rule of 2026-12-08: the statements in SKILL.md step 3 and in the text rules of
  `design-spec.md` (the nine words, what is left alone), `WORDING` of `check_post.py` against `HARD_RE` of
  `lint_prose.py`, both modules imported (nine patterns each, eight equal, `짚다` differing only by the `문서가`
  exclusion that `lint_prose.py` needs for its older rule), and `check_post.py` on copies of the built fixture: one
  WARN per word with its hint, and a paragraph of look-alikes and literal uses that raises none.
  The second batch of 2026-12-08: the bullet of step 3 and the bullet of `design-spec.md`, twelve more patterns in
  both modules that are equal one by one, one WARN per word on a copy of the fixture and none for its look-alikes.
  The paragraph rule: `PARA_MAX` is 4, a paragraph of five sentences in a new post is one WARN that names how many
  there are, a paragraph of four is none, and the rule is stated in `writing-rules.md`
  (the paragraph after the sentence bullets and the checker table), SKILL.md step 2 (with the summary paragraph,
  one element of the template, left alone when the linter reports it) and `design-spec.md`.
  The code box of 2026-12-11 (a macOS terminal window with a copy button, markup unchanged): the styles of the
  template (the dark window, the three window buttons drawn by CSS, the `pre` without a box of its own, no shadow,
  nothing that moves, the print rules), the copy script, the 13 colors of the `코드 상자` section of
  `design-spec.md` all present in the template, the statements of `design-spec.md`, the description and SKILL.md
  step 2, and `check_post.py` on copies of the built fixture: a `pre` outside a code box (now an ERROR), a box
  without its language name, and a changed button color (the `<style>` differs from the template).
  The reference video of 2026-12-15 (a part of its own right above the references, with the thumbnail and the link
  under the video's title): the statements in SKILL.md (the table row, the part of step 4, steps 5 and 7, the
  follow-up, the description) and in `design-spec.md` (the `video` key, the section, three text rules); one Python
  block that imports `build_post.py` and `video_thumb.py` and holds the documents against them (the two titles, the
  size 640 by 360, the default site, the two hosts in `docs/reference/security.md`, no other address in
  `video_thumb.py`, twelve address forms of which six are YouTube videos, a redirect to another host refused and one
  to the same host followed, the size read from a PNG and from a JPEG header, and the example part of
  `design-spec.md` equal to what `video_part` writes). `video_thumb.py` runs behind a proxy address that refuses every
  connection, with a thumbnail file and a title: the block it prints (parsed with `jq`), no overwrite without
  `--replace`, the file in `images/` given as the file itself, a YouTube address without a title (stops, nothing
  written), another site with and without file and title, a look-alike host, a file that is no image, a file over
  5 MiB, a narrow 8x8 thumbnail (two WARNs), a work folder inside the skill, a folder without `meta.json`, an address
  that is not http(s), no arguments. `build_post.py`: the block goes into `meta.json` (TODO stops the build), the
  part is the last chapter of both bodies with the next chapter and figure number and stands in both menus in front
  of the references, no player and no remote picture in the page, the thumbnail in the assets folder; a title that
  ends in a question mark, no channel name, another site with its own size and characters that HTML reserves, a
  republished post with and without chapter numbers, a new post of one chapter, a feature-test post, and eleven
  inputs that stop the build. `check_post.py`: the built page has no finding although the video's Korean title
  stands on the English side, `--dump-ko` leaves the paragraph with the title out, `--urls` lists the address, the
  part is a section and not a chapter (`chapters`, also in the counts of `review_post.py`), a part without the link
  under the title (WARN in both languages), another address on the English side (ERROR), a linked thumbnail in a
  chapter of the body (WARN), a figure that links inside the site (not a video), a question and a measured value in
  the video's title (not held against the post), the table of use cases of a feature-test post in the chapter in
  front of the part. `place_post.py` places the thumbnail with the post. Four older checks of this file read a long
  document from a here-string instead of a pipe into `grep -q`, which failed at random under `pipefail`.
- `structure/test-techblogs-final-review.sh` — step 6 of techblogs (user rule of 2026-12-31), on the fixture of
  `test-techblogs.sh` and without an agent: `final_review.py --prepare` (the ten items of the fixture, the files of a
  round, several paths after one `--evidence`, a page that fails `check_post.py`, numbers that differ between the
  languages); one complete report that passes, and 50 checks of it with one thing wrong or different each
  (`cases.py`, one Python process: quotations, files of the post as evidence, calculations, items that only point at
  each other, results without a finding, readings, findings, a page, a front matter file or a figure changed after the
  review); `fetch` against a server on 127.0.0.1 in the same process (title and text, 404, a redirect, a redirect into a
  private network, names that resolve to a private address, a name fetched from the address that was checked, a proxy, a post shown in a
  frame of its own site) and
  the addresses that are not public; the gate of `place_post.py` with the number of files in the
  fake blog repository; the second round (only the changed paragraph, its text per language, a change at the
  end of a long block, the old finding with each status), three rounds
  with an open finding, a decision of the user that stays, `--changes-only`; nothing written into the skill. The
  statements of SKILL.md step 6, the table and the example report of `references/final-review.md` against
  `READINGS`, the result words and `wrong_sum` of the script. Each rule was broken once in a copy of the tree: 43
  mutations, 43 failing runs.
- `structure/test-aws-infographic.sh` — aws-infographic: skill files, description routing, sections, the script
  calls in SKILL.md and no claude.ai-only paths, the PPT step (deck through `my-plugins:aws-ppt-skills`, no picture of
  the infographic, `addIcon()`, `check_editable.py`) and the same rule in `references/ppt-deck.md`, whose code blocks
  place no figure and name no SVG, and which draws flows and AWS architectures with the aws-ppt-skills diagram helpers
  (no `addPhoto()`, QA item 17 no longer set aside). `infokit.py`: icon bundle lookup (sibling skill, `.aws-icon-bundle` next to
  a copy, `AWS_ICON_BUNDLE`, exit 1 with a scratch `HOME`), the dark tint of `icon_source()` (a glyph-only icon is
  lightened; the AWS Cloud badges, which draw white as well, and a service icon stay as they are), font lookup by file name under `INFOKIT_FONTS`, and no
  module-level Pillow or Playwright import. With Pillow: the page template rendered in both themes and sizes with a
  clean `buildkit.lint`, the lint rules on a made-up SVG, and `icon_png.py` (unknown name, a PNG icon without a
  browser). `check_editable.py` on decks zipped in `$TEST_TMP`, one per rule (linked SVG, SVG inside a picture,
  picture that is not an icon, oversized icon, `--icon-max`, no slides, XML with a DTD). The aws-ppt-skills side:
  `addIcon()`, one `ICON_MAX_IN`, the drawing rule named in SKILL.md, and with python-pptx, lxml and Pillow the picture
  rules of `check_deck.py`, one deck per rule (an icon of icon size passes; any other picture, an oversized icon and an
  SVG inside a picture, also under the icon name, are errors; a `photo:` picture is a warning). With node, pptxgenjs,
  python-pptx and lxml: the example deck assembled from the aws-ppt-skills helper block and the two blocks of
  `ppt-deck.md`, built, templated, passed through `check_deck.py` (0 errors, 0 warnings) and `check_editable.py`; the
  same deck with a timeline (`addLanes()`) and a table without a header row (`addGrid(s, null, rows)`); the same deck
  with numbered rows that carry an icon (`addSteps()` with `{ text, icon }` items: a 0.48 icon at the right end of
  its row, the text ending 0.10 before it, a row without an icon keeping the full width); and the same
  deck with one pasted picture refused. `pptkit.py` (the PowerPoint of the same layout): the statements of SKILL.md
  step 8 and of steps 1, 9 and 10, every drawing method of `infokit.Doc` recorded by `RecDoc`, no module-level
  Playwright, python-pptx, lxml or Pillow import; with the standard library `parse_path()` (closed and open contours,
  relative and implicit commands, curves, both arc directions, the center of a quarter and of a large arc, unreadable
  data, the output of `poly_d()`) and exit 2 without python-pptx; with Pillow the recording (the SVG is unchanged,
  one record per drawn element of the page template, arrow heads, dashes, opacities, rich text, the gap of `runs()`,
  a module loaded before the recorder, SVG added with `Doc.add()`); with python-pptx and lxml the files built from
  `fixtures/aws-infographic/` in `$TEST_TMP`: counts, `check_editable.py`, slide size and background, picture names,
  no theme style, dashes, arrow heads, alpha, freeforms, connectors, line ends, corner radii, text boxes without
  wrapping, typefaces, the bold code face, raised and lowered runs, character spacing, colors, document
  properties, 4:5, `--themes`, the default file name, exit 3 with the list of what was left out, an unknown size, a
  page on another canvas, and an SVG icon without Playwright. ADR-013 exists. The detailed architecture figure (user
  rule of 2026-12-06): the wording in the description ("상세 아키텍처", "상세 아키텍쳐", "detailed architecture") and
  the exception to the aws-diagram routing, the statements of the `상세 아키텍처 그림` section and its commands, the
  file table, the element rows and headings of `references/detailed-architecture.md`, every helper the reference
  names defined in `assets/detail_arch_template.py`, the template importing `infokit` and `os` only and holding no
  account ID, ARN or resource ID, and the handover in the description and "When to use" of aws-diagram; with
  Pillow the template rendered without `FIG_LANG`, with `ko` and with `en` in both themes (canvas, icons, boxes,
  Hangul only in the Korean figure, a clean `buildkit.lint`), `T_KO` and `T_EN` of the same shape with three
  panels, and the path numbered 1 to 6. The word rule of 2026-12-06 in the text rules of step 4 and in the
  template (no `가중치`, no spaced `오픈 웨이트`). Pictograms and concept icons (2026-12-08), with the standard
  library only: `infokit.icon_source()` gives the icon's own drawing on a light theme and the white icon of the same
  name on a dark theme, takes a reference to a `-dark` set as written, doubles the line with `bold=2`, leaves an
  official icon alone and refuses a factor outside 1 to 4; `infokit.line_bold()` at five sizes and for an official
  and an unknown icon; `Doc.icon()` with and without `bold`; `pptkit.RecDoc.icon()` recording the factor of the
  SVG; and, with a stand-in for Playwright that keeps the SVG the browser is given, `icon_png.py --theme dark
  --bold 2` (the white icon with a doubled line under the name of the reference, an official icon as without it,
  a factor out of range refused with nothing written) and `pptkit.icon_pngs()` (one picture per icon and factor).
  No side accent bar in a box (user request of 2026-12-08), with the standard library only: `buildkit.lint()`
  reports a thin filled bar on the left edge, inset from it and on the right edge of a card as `side-bar`, and
  reports none for a chart column away from the sides, an element across the edge, a short tick, an outline and
  the last piece of a stacked bar; the rule in step 5 of SKILL.md, the issue in the list of step 8 and its fix.
  Skipped parts say why. `buildkit.py build` and the drawing of an SVG icon (both Playwright) are not run.
- `structure/test-hands-on-workshop.sh` — hands-on-workshop: skill files, description routing, the SKILL.md statements
  (skill folder as the plugin cache, the generator call, existing handbooks, the source-material guard, build commands,
  the Node range, the calls to other skills), and what must not ship (an `agents/` folder or Codex manifest, generated
  state, symlinks, the Codex invocation). The AI-slop step (user rule of 2026-11-29): the sections of SKILL.md in
  order, the statements of step 4 (meaning kept, the word and format rules, the `lint_prose.py` loop with
  `hard_findings=0`, kor-deslop check-only, eng-deslop, ui-deslop, `ai-prompt` blocks that were run left alone), the
  result in the report of step 6 and in the description; `lint_prose.py` on the example course and the writing
  templates (16 files, nothing found), titles written `# NN. 제목`, and no middle dot, dash, arrow, 계약 or 절 for a
  part of a text in any Markdown file of the skill. The earlier name `my-workshop` appears only in the reader's kept identifiers
  and the SKILL.md note, and `build.mjs`, `package_handbook.py`, `theme.js` and `pwa.mjs` hold the values SKILL.md
  names. The template: `course.json` against its documents, cards, references, time budget, days and diagram; one
  `ai-prompt` block per card; every manifest field of `references/reader.md` read by `build.mjs`; pinned packages equal
  to the lock; one Node range (`24.18.1`) in SKILL.md, the template's README and AGENTS.md, `setup.sh` and the setup
  SKILL.md, with `.nvmrc` inside it; the fonts next to their license and the NOTICE.md row. `create_workshop.py` in
  `$TEST_TMP`: a new folder under a path with a space and Korean, every template file copied, an existing folder
  refused and left as it was, an id that is not a slug, no course inside the skill folder. The unit tests of
  `fixtures/hands-on-workshop/test_workshop.py` (8). With Node 24.18.1+ of the 24 line and the reader's packages in the
  npm cache: `npm ci --offline`, `npm run check` and `npm run package` in the generated course, then the marker, the
  archive root, the entry point, the checksum, the local fonts and the brand; skipped otherwise with the reason.
  `check_workshop()` of `setup.sh`, cut out of the script and run with a `node` that reports a given version: three
  versions inside the range, five outside (a note, never a `[miss]`), and no node. The rows in `skills/CLAUDE.md`, the
  README in both languages and `docs/reference/agent-llm.md`. The skill folder is the same before and after.
  The design rule of 2026-12-08 in the reader: a quotation and the no-script note are boxes with one hairline border
  all around, the current chapter has no bar on its edge (no `::before` on the link; border, fill and weight mark
  it), no rule of `reader.css` draws a one-sided border thicker than a hairline or a capsule, and
  `references/reader.md` states the rule.
- `structure/test-aws-ppt-skills.sh` — aws-ppt-skills: the output format asked first in the Workflow (five items, the
  three answers, the question, the aws-infographic default), the HTML Deck section (commands, never edited by hand,
  `--no-notes`), the bundled-assets rows, `references/html-deck.md` (every key of the page's own help listed, tools,
  limits, presenter guide), and the runtime files (`deck.css`, `deck.js`: one stage size, nothing from the network,
  `.pic` without a background shorthand). The template of 2026-12-07 (one file, `AWS-PPT-Template-2027.pptx`, whose
  dark and light slide masters are the two themes): the file, `TEMPLATE` of `apply_template.py`, no 2026 template
  name in a text file of the skill, the two template files of 2026 kept in the folder next to it (user decision of
  2026-12-07; three files, and SKILL.md says nothing reads them), and the statements in SKILL.md and `html-deck.md` (the two themes as masters,
  the master taken by its color map, no page number, the body font); with python-pptx and lxml the template itself
  (two masters, the five layouts of each theme under the names the SKILL.md table gives, one background in the
  template, `THEMES`, the palette and the text, no slide number on a layout in use) and `find_master()` and
  `find_layout()` refusing two dark masters, no light master and an unknown layout. The drawing rule of 2026-11-29 (a diagram is drawn from shapes, lines and
  AWS icons, never placed as a picture): the statements in SKILL.md (description, "Charts and Diagrams", the helper
  block with `addPhoto()` and without `addDiagram()`, the build workflow, QA item 17, the forbidden list) and in
  `references/diagrams.md`, whose code blocks call no `addImage()` and name no SVG; the group table of `diagrams.md`
  against the colors of its helper; and no name shared by the three helper blocks (SKILL.md, `diagrams.md`, the
  infographic's `ppt-deck.md`). With python-pptx and lxml: the helpers of `deck_to_html.py` that need no
  deck (number formats, tick scale, preset shapes, color and font-name checks, the external-file pattern), `--help`,
  a missing file and a file that is not a deck. With node, pptxgenjs, Pillow, `soffice` and `pdftoppm`: the fixture
  deck (`fixtures/aws-ppt-skills/html-deck.js` behind the SKILL.md helper block and the diagram helpers) built
  and templated on both masters (every slide on the master of its theme and on the layout of its type, no slide
  number, nothing drawn on the logo box, the corner art or the template's own text of the cover, divider and closing
  slides; a deck without the template told apart as a self-test), converted, and the page read back (one section and
  one notes block per slide, one chrome picture for the slides of a layout and no patch, `deck.css` and `deck.js` in the page unchanged, no network load, embedded fonts,
  charts as SVG, the table, pictures, escaped slide and note text, a `javascript:` link dropped, number formats in
  data labels, and the slide drawn from shapes: node text, the decision polygon, arrowheads at either end, a dashed
  arrow, the dashed Region boundary and the subnet tint); a copy of the deck with a slide number on each content slide,
  converted (a page-number patch on every content slide after the first, one shared chrome picture); `check_deck.py` on that deck, whose one picture named
  `svg:` is its only error; the page
  without fontTools (shadowed module: whole fonts, PNG diagram), `--no-notes`, `--lang`, `--title`; a raw deck, a
  `PATH` without `soffice` and a bad `--chrome-width` refused without writing a page. With node, pptxgenjs,
  python-pptx and lxml: the example of `diagrams.md` behind both helper blocks, built on the dark and the light
  master (both slides on the master of the theme), passed through `check_deck.py` (0 errors, 0 warnings) and `check_editable.py` (lines and icon pictures
  counted per slide, no slide linking an SVG), its objects read with python-pptx (a node is one shape that holds its
  text, the decision is a diamond, one arrowhead per arrow and the dashes on each segment, the 14% tint of both
  subnets, icon pictures only), then the same deck with a figure pasted as one picture (an error) and with
  `addPhoto()` (a warning that names it; refused by `check_editable.py`). With node, pptxgenjs,
  python-pptx and lxml: the pictogram deck (`fixtures/aws-ppt-skills/pictogram-deck.js` behind the helper block; the
  helper block names `addIconTiles()` and the `icon` field of an agenda row and a card) built on both masters and
  passed through `check_deck.py` (0 errors, 0 warnings) and `check_editable.py`, its pictures read with python-pptx:
  three icons at the right end of the agenda rows, three in the top right corner of their cards and nine tiles in
  rows of six and three, each an `icon:` picture of the documented size, inside one card and clear of every text
  box; and on a slide of its own eight tiles handed over in one call, which wrap after the sixth (rows of six and
  two, each icon still in a card of its own). With uv and a cached
  Playwright 1.64.1 (offline): `preview_html_deck.py` on the page (a picture per slide, the list, the presenter view
  following the audience window) and on a copy whose `go()` does nothing (exit 1 with WARN lines, no traceback).
  Skipped parts say why.
  The design tells of 2026-12-08 (no side accent bar, side-tab card or pill badge): the two rule lines, QA item 23
  and the forbidden list of SKILL.md; the helper block read by Python (the cover draws no shape, an agenda row and a
  definition box are one box each, a data bar is named `data:<label>`, the corner radii the helpers use, the limits
  `design_tells()` states); with node, pptxgenjs, python-pptx and lxml the deck of
  `fixtures/aws-ppt-skills/design-tells.js` built on both masters: exit 1 with eight errors and no warning, the
  four slides drawn by the helpers alone or with allowed shapes clean (a data bar, a number in a circle, a label
  box with small corners, a thick arrow and a thick dashed line beside a label), and the exact message for each of
  slides 4 to 11 (a bar on the left, right and top edge of a card, a thick line on a card edge, a bar beside a
  title, a capsule that holds its label, one with the label in a text box over it, one under a wider text box).
  The same rule in consulting-ppt-white-ppt (HARD RULE 9, `header()` draws no shape before the chapter number), in
  the chip row of the infographic's `ppt-deck.md` and in `deck.css` (the number on a thumbnail sits in a box with a
  small radius, the control bar and its buttons are the only capsules, no one-sided border).
  Lists, line breaks and icons of 2026-12-13 (a list is numbered by PowerPoint, one item per line, icons on by
  default): the three rule lines, QA item 24, the forbidden list and the table of icon places of SKILL.md, the helper
  names and the header of `check_deck.py`; with node the helpers on their own (the bullet of `numbered()`, the widths
  `lineW()` gives for four lines, the five outcomes of `fitList()` and its one WARN line) and, with python-pptx, the
  same widths from `_line_em()` of `check_deck.py`, with and without the space LibreOffice adds, and the 95 numbers
  of `ASCII_W` on both sides; with node, pptxgenjs, python-pptx and lxml the
  deck of `fixtures/aws-ppt-skills/list-deck.js` built on both masters: the WARN line of the build for the item that
  does not fit and no NOTE line, `check_deck.py` with exit 0 and four warnings, all on slide 7 (a bulleted list,
  numbers typed into the text, a numbered item that wraps, and one that wraps in the QA picture only because of that
  space), `check_editable.py`, and the slides read with python-pptx
  (every paragraph of a list numbered, no bullet, the number in the color and font of its text, the list box in the
  text column or on the whole card width, plain lines in a title card, size and place of each icon, the label of a
  two-column card ending 0.08 before its icon); with Pillow, `soffice` and `pdftoppm` the page of that deck (a number
  for every numbered item, each list starting at 1, a bullet still shown). The pictogram deck names its agenda row
  and its card without an icon in two NOTE lines, and `auto_number()` of `deck_to_html.py` is among the unit cases.
- `structure/test-upstream-skills.sh` — the vendored skills (ui-deslop from heydamir/unslop, eng-deslop from
  blader/humanizer): `sync_upstream_skills.py verify` on the repository, the manifest's sources, licenses and pinned
  commits, the frontmatter of each copy (our name and description, the source's license field, the three metadata
  lines), the description routing between the three deslop skills, the NOTICE.md rows, the license copies and the kept
  credit. On a scratch copy: a vendored file edited, added or removed by hand, a changed license copy and a description
  changed in the manifest only are found, and `render` writes the description without touching the body. With a source
  folder passed by `--source` (no network): first import, a changed source (added, changed and removed files, the
  CHANGELOG line replaced under `### Changed` of `[Unreleased]` in both languages, the report with the source's text in
  code spans), an update with nothing new, and thirteen sources that are refused without writing anything (changed
  license, symbolic link, linked folder, file type outside `allow_ext`, no extension, over 2 MB, unusual name, hidden
  file, no frontmatter, no SKILL.md, no license file, metadata that has our keys, no skill folder). Manifest and
  argument errors, the helpers of the script, and the workflow: schedule, permissions, actions pinned to a commit id,
  one push to `sync/upstream-skills`, no merge or release, no file of a source run, every command block valid bash.
  Needs python3 and git only, because the workflow runs this file on a GitHub runner. The copies used for the
  hand-edit checks get the manifest without the derived skill (`us_vendored_manifest`).
- `structure/test-upstream-derived.sh` — the `derived` mode of `sync_upstream_skills.py`, on a made-up source and a
  made-up recipe in `$TEST_TMP` (nothing of a real source is read or run): the first build (pairs in order, a regex
  step, the separator transform in SVG text only, a section replaced by a block, a line inserted before its anchor, a
  kept text, a block that the steps do not rewrite and that may hold a forbidden token, a script copied byte for byte,
  a replaced file and the edition's files kept, an extra file written outside the skill folder, the edition's own
  license file), the manifest fields, the report, `render`, `--schedule`; nine hand changes that `verify` finds (a
  rebuilt file, a script, SKILL.md, an extra file, a stray file, a removed edition file, a removed source file, a
  changed recipe, a changed block) and the edition file that may change; a changed source (the notes for a replaced
  file and for the text an edit replaces, a new and a dropped file); twenty sources or recipes that are refused with
  nothing written (anchor gone or doubled, the end of a section gone, a kept text doubled, a surviving token, a file
  at an edition path, a dropped replaced or extra file, a missing edition file or license file, a changed license, a
  symbolic link, an edit on a script or on a file the source lacks, a doubled edit id, a block outside the recipe
  folder, an unknown key, an extra path that leaves the repository, a replaced file not listed as local, a regex
  that does not compile); `check` saying whether the recipe applies; parts of the script that need no source; and the
  workflow `sync-aws-diagram-design.yml` (one weekly cron line, the even-week gate with the manual run let through,
  `update --schedule biweekly`, `verify`, the two test filters, one push to `sync/aws-diagram-design`, the issue when
  the recipe does not apply, backticks and `@` taken out of the quoted log, actions pinned, no merge or release, no
  file of the skill run, every command block valid bash and gated on the week). Needs python3 and git only.
- `structure/test-aws-diagram-design.sh` — the real aws-diagram-design, read as text: `verify`, the manifest entry
  (derived, biweekly, source, pinned commit, version), the frontmatter and description, the edition's sections in
  SKILL.md and in the drawing checklist, every shipped script named in SKILL.md, the files the edition leaves out (the
  issue reporter, the MCP server, the preset skins, the doctor) and no text that points to them, the Playwright version
  equal to `PW_SPEC` of setup.sh, no font, web font, color or name of the source's skin in the documents, templates and
  commands, the AWS tokens of the templates (light and dark in one file for `template-explore.html`), every role and every linked
  section in the edition's style guide, the edition's files (icons, fonts, the README block without `url()`), the
  set of shipped scripts, the five commands, the read-only rule in onboarding and profiles, the type sizes in the
  ramp and the core markup. The source's scripts are parsed with `ast`, never run: they must parse on this Python,
  import only the modules in the test's list (`importlib.util` in `self_check.py` only, for its sibling verifier) and call
  nothing that runs code or a process. `aws_check.py` is run on
  pages made in `$TEST_TMP` (twelve cases), on the five templates and on every shipped page (no middle dot in SVG
  text). The sync workflow runs this file, so it must never run a script of the source.
- `structure/test-aws-diagram.sh` — aws-diagram and the icon rule of 2026-12-08 (a service takes its official icon,
  what is not a service takes a pictogram or a concept icon). The bundle: the eleven sets and their sizes (1,619
  icons), `pictogram` and `concept` holding the same names as their `-dark` sets and never the same drawing, kit
  names in lower case with hyphens, every concept icon named `<theme>-<name>` in 11 themes, no SVG in the whole
  bundle with a script, an event handler, an embedded image or an external reference, the 11 services of release
  07312026 and a sample of the icons that figures already refer to. `build_bundle.py` on bundles and sources made
  in `$TEST_TMP`: without an option it lists the sets and leaves the file as it was (same file, same bytes);
  `--official` adds nothing to a copy of the shipped bundle, and on a small bundle adds only missing names (`&`
  written `and`, the 64 px file before the 48 px one, the light resource icon, an icon of the bundle not replaced,
  other sets kept); `--kit` writes the four sets (a concept icon named by its theme, a white line made for an icon
  without a white file and a dark line for one with a white file only, the accent color kept, a white file of the
  kit used as it is); ten bad sources exit 2 with the reason and "Nothing written", the bundle unchanged and no
  `.tmp` file left (a missing or empty release folder, a script, an external reference, a pictogram without its
  dark file, a name with capitals, an event handler, an unknown line color, a folder that is not a kit, a file
  that is not a bundle). `find_icon.py`: a service that also has a pictogram comes first as the service, the
  `-dark` sets are left out without `--set`, `--set pictogram,concept` lists nothing else, an unknown set exits 2
  with the list of sets, `--list`, the count of matches left out, three services of the new release.
  `embed.py --bold`: the line width of a pictogram and of a concept icon doubled, an official icon that has a line
  width embedded as it is, values outside 1 to 4 refused without a file. The rule and the lookup command in the
  documents of the five skills that draw, the set counts of SKILL.md, ADR-014, the third-party notice and the
  NOTICE.md row. The shipped bundle has the same hash at the end. Needs python3 only.
- `structure/test-reference-sources.sh` — the sources a skill follows by hand (user rule of 2026-12-08: a skill is
  updated together with its sources). `scripts/reference-sources.json` loaded by the checker's own `load()`: three
  sources, every `into` path and every skill exists, `read` is a list, no source is also in
  `upstream-skills.json`, dates and full commits; the commit read for kor-deslop equal in its SKILL.md, its notice,
  NOTICE.md and CLAUDE.md. `check_reference_sources.py` read as text (one `subprocess.run`, `git ls-remote --`, no
  clone, fetch, shell or HTTP library, no prompt, no askpass helper, a time limit, exit 10) and run against a
  repository made in `$TEST_TMP` through `REFERENCE_SOURCES_BASE`: a source at the reviewed commit, a short
  commit, a moved source (exit 10 with the compare address and the `read` and `into` lines), the review recorded
  again, a page entry listed and never fetched, `--skill`, a remote that cannot be read (exit 2, never CURRENT),
  eleven registries that are refused with their reason (among them a `repo` that is an address or starts with a
  dash and a `ref` that git would read as an option) and a missing file; nothing is written next to the
  registries. Section 8 of the sync runbook in both languages and the statements in CLAUDE.md and
  `skills/CLAUDE.md`. Needs python3 and git; no network.
- `structure/test-integration.sh` — behavior of the merge fixes, each run with `HOME` on a scratch folder:
  `diagram_lib.py` asset lookup order (sibling skill, `AWS_DIAGRAM_ASSETS`, `.aws-diagram-assets`, plugin
  caches in numeric version order), `skills/setup/scripts/setup.sh` check mode and usage exit codes, sudo
  only as `sudo -n` inside the `--sudo`-gated function (with a mutation self-test), `NODE_PATH` in the deck
  skills, the skill inventory (skills/CLAUDE.md table, README tables, `my-plugins:<name>` references), and the
  word rules of 2026-11-18 and 2026-11-22 kept by the skills themselves: no `절` for a part of a text, no `견주다`
  and no `대가가 있다` in the
  documents and scripts of aws-blog-skills, techblogs, html-report, kor-deslop and hands-on-workshop (rule statements, the E-5
  rows, regex definitions and `lint_prose.py` are left out; the templates are not read).
  The word rule of 2026-12-16, with the pattern read from `HARD_RE` of `lint_prose.py`: no `판` for a version of a
  text, a figure or a page in the documents and Python scripts of any skill of the author (rule statements, the
  `style.md` row, regex definitions and `lint_prose.py` are left out; the scanner has a self-test on made-up lines).
  The word rule of 2026-12-08, with the patterns read from `HARD_RE` of `lint_prose.py`: none of the nine words in
  the documents and Python scripts of any skill of the author (the two vendored skills and aws-diagram-design are
  not read; lines that state the rule, the nine rows of `style.md`, the five rows of `lexicon.md` whose headword is
  one of the words, regex definitions and `lint_prose.py` are left out), with a self-test of the scanner on
  made-up lines.
  The second batch of 2026-12-08, with the twelve patterns that carry the marker of the batch: none of the twelve
  words in the same files (lines that quote one of the words to state the rule, the twelve rows of `style.md`,
  row X-16 of `lexicon.md`, regex definitions and `lint_prose.py` are left out), again with a self-test of the
  scanner, the number of patterns read and the number of files scanned.
- `fixtures/secret-samples.txt` — TAB-separated `name / prefix / body`; joined at runtime so no full
  token is stored. `fixtures/false-positives.txt` — one non-secret per line.
- `fixtures/aws-ppt-skills/` — `pictogram-deck.js` (an agenda, a card grid, two rows of icon tiles and a list of eight tiles that wraps, with pictograms and
  concept icons; the test puts the SKILL.md helper block in front of it), `html-deck.js` (deck content with one slide per kind of element the HTML deck carries,
  among them a diagram drawn from shapes; the test puts the SKILL.md helper block and the diagram helpers of
  `references/diagrams.md` in front of it) and `arch.svg` (a three-box diagram for the one picture named `svg:`, the
  way a deck built before the drawing rule carries a diagram) and `design-tells.js` (twelve slides behind the SKILL.md
  helper block: the helpers' own cover, agenda and closing slides, one slide of shapes the design rule allows and
  eight slides with one design tell each). Invented text only.
- `fixtures/aws-infographic/` — `pptkit_page.py` (a page that makes every drawing call of `infokit.Doc` once, with a
  PNG icon of the bundle so that no browser is needed), `pptkit_raw.py` (the same page with SVG added through
  `Doc.add()` and path data that cannot be read) and `pptkit_probe.py` (prints facts about `parse_path()`, the
  recording `Doc` and a written `.pptx`, one per line, for the test to compare). Invented text only.
- `fixtures/techblogs/` — `work/` (a made-up two-section post with a one-line finding in its second section, whose title carries the chapter number 1: `meta.json`, `ko.body.html`, `en.body.html`, one 8x8 PNG; the thumbnails of the reference-video checks are written into `$TEST_TMP` by the test, not kept here)
  and `aws-post.html` (a made-up saved AWS blog page without images). Invented text only: no real customer, account
  or internal data.
- `fixtures/hands-on-workshop/test_workshop.py` — the unit tests of the generator and the handbook packager, carried
  over from the tests of the skill's source (whchoi98/my-workshop). They load the two scripts by path and write only
  into a temporary folder; `test-hands-on-workshop.sh` runs them with the bytecode cache in `$TEST_TMP`.

## Rules
- Test files are sourced, not executed: do not `exit`, do not `set -e`, guard commands that may return
  non-zero (`|| true`, or capture `$?`). Run `cd` only in a subshell.
- Sourcing shares the runner's scope. Never assign `TOTAL`, `PASSED`, `FAILED`, `SKIPPED`, `FAILURES`,
  `FILTER`, `TEST_TMP`, `PROJECT_ROOT` or `SCRIPT_DIR`; a structure test rejects it. Prefix test-local
  names per file (`PS_`, `AB_`, `SCR_`, `KD_`, `IT_`, `HK_`, `SP_`, `AR_`, `HR_`, `TB_`, `IG_`, `PP_`, `US_`, `UD_`, `AD_`, `DG_`, `HW_`, `RS_`). Never export or assign `HOME`; pass it
  per command (`env HOME="$TEST_TMP/..." ...`).
- Never write a complete secret literal anywhere; split it into prefix and body.
- Use `$TEST_TMP` for scratch files and repos; it is removed on exit. Never write into `skills/`
  (Python bytecode goes to `$TEST_TMP` via `-X pycache_prefix`).
- Never run `setup.sh install`; tests use check mode only (`UV_OFFLINE=1` keeps it off the network).
- A background process (the local HTTP server) must be killed in the same test file.
- A new invariant needs a test that fails when the invariant is broken. Prove it once by breaking the
  file (mutation) and watching the test go red; scanners with regexes carry a self-test on a fixture.
