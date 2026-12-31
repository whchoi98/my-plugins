# skills/

Shipped skills. Each directory is one skill, invoked as `/my-plugins:<name>`. This file sits directly in
`skills/`, so it is not part of any skill.

| Skill | Source | Entry points |
|---|---|---|
| `aws-blog-skills/` | aws-blog-skills 1.2.2; the pre-check follows comeddy/blog-precheck-plugin (MIT) | SKILL.md (steps 0 to 8), `references/` (rule files per step; `precheck.md` for the gate, `publishing.md` for WordPress and the notice text), `scripts/` (lint, structure, URL, diagram lib, render; redundancy_metrics, check_gate, md_to_wordpress; package), `assets/templates/` |
| `aws-diagram/` | aws-diagrams 1.0.0 | SKILL.md (a service takes its official icon, what is not a service a pictogram or a concept icon), `scripts/find_icon.py` (`--set` for chosen sets), `embed.py` (`--bold` for the line of pictograms and concept icons), `build_bundle.py` (a maintainer's tool: adds icons, never changes one), `assets/icons.json` (the icon bundle every drawing skill reads: official AWS and AgentCore icons, `pictogram` and `concept` with their `-dark` sets of white icons) |
| `aws-diagram-design/` | cathrynlavery/diagram-design (MIT), AWS edition rebuilt by a recipe (first from aws-diagrams 1.0.0) | SKILL.md (§0 and the AWS edition rules are the edition's blocks), `references/` (the edition's `style-guide.md` and `primitive-aws-icons.md`; the source's types, profiles, onboarding, export, import), `scripts/` (the source's self_check, verify_geometry, four extractors, export_svg, export_png; the edition's aws_check, build_aws_icons), `assets/` (templates in the AWS skin, the source's examples, `aws-icons/`, `fonts/`). Files of the source are never edited by hand |
| `kor-deslop/` | kor-writing 1.0.0; the patterns and the word list are a hand-made digest of epoko77-ai/im-not-ai (MIT) | SKILL.md, `references/patterns.md` (A~K, 98 patterns), `references/lexicon.md` (197 words: fixed at the first use, or only under a condition) |
| `aws-ppt-skills/` | aws-deck 1.0.0 | SKILL.md (output format asked first: PPT, HTML or both; a diagram is drawn from shapes, lines and AWS icons, never placed as a picture), `scripts/` (apply_template, check_deck, install_fonts.sh; deck_to_html and preview_html_deck for the HTML deck; svg_to_png for build scripts from before the drawing rule), `assets/templates/` (`AWS-PPT-Template-2027.pptx`: one file, the dark slide master is the black theme and the light one the white theme), `assets/fonts/`, `assets/html/` (deck.css, deck.js: the page's stage, controls and presenter view), `references/` (diagrams, html-deck) |
| `consulting-ppt-white-ppt/` | aws-deck 1.0.0 | SKILL.md, `lib/consult_helpers.js`, `tools/` (fix_pptx, fix_notes, extract_brand_color), `examples/` |
| `pptx-template-fill/` | aws-deck 1.0.0 | SKILL.md, `scripts/` (tfill, inventory, qa_check, swap_font) |
| `aws-reports/` | aws-reports 1.0.0 | SKILL.md (report type, then one procedure; step 7 removes AI slop from the manuscript before the build), `references/` (markdown-spec, style-rules, benchmark-structure, poc-structure, poc-verdict-rules), `scripts/` (report.mjs, check_report.py, chart_style.py, fonts.py, preview.py, svg2png.py, style_terms.json), `assets/examples/` (benchmark, poc) |
| `html-report/` | new | SKILL.md (step 5 removes AI slop from the text before the page is bundled), `references/design-spec.md` (tokens, page order, language pairs, components), `assets/template.html`, `scripts/` (check_html, embed_images, preview) |
| `techblogs/` | new (replaces the user-level techblogs skill) | SKILL.md, `references/storylines.md` (nine storylines chosen by the question of the topic, the opening, the development of the summary paragraph and of a chapter, the feature-test post), `references/writing-rules.md` (sentences, structure with the form of chapter titles, the two layers, evidence, length, publishing; what the checker reports), `references/design-spec.md` (meta.json keys, fragment markup with the one-line finding, the folding box and the reference video part, text rules), `references/final-review.md` (what the review agent of step 6 reads: the four areas, the readings, the form of its report), `references/publish.md` (review screen, placing, build, viewing, git rules), `assets/template.html`, `scripts/` (new_post with `--feature`, import_aws_post, video_thumb, build_post, check_post with `--recent`, final_review with `--prepare`, review_post with `--serve`, place_post, preview) |
| `aws-infographic/` | new (replaces the claude.ai-synced aws-infographic skill) | SKILL.md, `scripts/` (infokit: SVG builder; buildkit: render, layout QA, text lint; pptkit: the pages as PowerPoint slides of the same layout, drawn from shapes, lines, text boxes and icon pictures; icon_png: icons for a deck; check_editable: deck made of editable objects only), `assets/page_template.py`, `assets/detail_arch_template.py` (the detailed architecture figure as a starting module: zones, component cards, subnet marks, a numbered path, network elements with their charges, three panels; Korean and English from one module), `references/ppt-deck.md` (content mapping, deck helpers, example), `references/detailed-architecture.md` (the elements of that figure, the helper for each, sources of the values, layout, checks) |
| `hands-on-workshop/` | the author's my-workshop plugin (whchoi98/my-workshop at `c88aad7`), renamed and adapted | SKILL.md, `references/` (authoring: a course written from a repository; reader: the screen and `course.json`; verification: checks and the report); SKILL.md step 4 removes AI slop from the course text (`lint_prose.py`, then kor-deslop check-only), `scripts/create_workshop.py` (a new course folder, never an existing one and never inside the skill), `assets/` (chapter, prompt and facilitator writing templates; `workshop-template/`: the standalone reader with `build.mjs`, `pwa.mjs`, `package_handbook.py`, its tests, local NanumSquare WOFF and a 60-minute example course) |
| `ui-deslop/` | heydamir/unslop (CC BY 4.0), vendored | SKILL.md (audit, direction, ordered passes on an existing screen), `references/` (signs, tokens, visuals, effects, rtl, cjk, refs and `refs/*.webp`), `scripts/` (snapshot.mjs, story.mjs, story-path.mjs: Node Playwright and ffmpeg, both optional). Never edited by hand |
| `eng-deslop/` | blader/humanizer (MIT), vendored | SKILL.md only (numbered patterns for English text). Never edited by hand |
| `setup/` | new | SKILL.md, `scripts/setup.sh` (check, install, install --sudo) |

## Cross-skill links
- aws-ppt-skills, consulting-ppt-white-ppt and aws-infographic → `../kor-deslop/references/patterns.md`
  for examples when drafting Korean slide text, presenter notes or figure captions; approved text is not re-edited on export.
- aws-blog-skills → `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`, `my-plugins:kor-deslop`,
  `my-plugins:setup`; `scripts/diagram_lib.py` reads `../aws-diagram-design/assets` (fonts, icons)
- aws-ppt-skills → `../aws-diagram/scripts/find_icon.py` (icon names) and §3 of `../aws-diagram-design/SKILL.md` with
  its `references/type-*.md` (the form of a structure diagram), read as knowledge: nothing those two skills render
  goes on a slide; `my-plugins:setup`;
  `scripts/deck_to_html.py` reads `../aws-diagram-design/assets/fonts/ttf` (Amazon Ember, for diagram SVGs that name it)
- aws-reports → `my-plugins:aws-diagram` (architecture figures), `my-plugins:kor-deslop` (check-only),
  `my-plugins:setup` (npm packages, fonts); `../aws-blog-skills/scripts/lint_prose.py` and
  `../aws-blog-skills/references/style.md` (the manuscript's text, step 7)
- html-report → `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design` (figures), `my-plugins:kor-deslop`
  (check-only), `my-plugins:eng-deslop` (the English side), `my-plugins:setup` (Playwright);
  `../aws-blog-skills/scripts/lint_prose.py` and `../aws-blog-skills/references/style.md` (Korean text, step 5)
- techblogs → `my-plugins:kor-deslop` (check-only), `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design`
  (figures), `my-plugins:aws-infographic` and `../aws-infographic/references/detailed-architecture.md` (the detailed
  architecture figure, when the request says "상세 아키텍처"), `my-plugins:setup` (Playwright); `../aws-blog-skills/scripts/lint_prose.py` and `check_urls.py`
  (`final_review.py` runs the first and takes the User-Agent, the skipped hosts and the address comparison of the second),
  `../aws-blog-skills/references/style.md`, `humanize-checklist.md` and `verification.md`
- aws-diagram → `my-plugins:aws-infographic` (a request with the wording "상세 아키텍처" is handed over);
  `scripts/build_bundle.py --official` reads `../aws-diagram-design/assets/aws-icons` (the release in the repository)
- aws-diagram-design → `../aws-diagram/scripts/find_icon.py` and `embed.py` (pictograms and concept icons of the bundle,
  named in `references/primitive-aws-icons.md`)
- aws-blog-skills → `../aws-diagram/scripts/find_icon.py` and `embed.py` (the same icons, named in `references/diagrams.md`)
- aws-infographic → `my-plugins:aws-ppt-skills` (the editable deck), `my-plugins:setup` (Pillow, Playwright, fonts,
  python-pptx for the same-layout PowerPoint, deck tools); `../aws-diagram/assets/icons.json` and `scripts/find_icon.py` (icons), `../aws-ppt-skills/scripts/`
  `apply_template.py` and `check_deck.py`
- aws-ppt-skills → `../aws-infographic/scripts/icon_png.py` (the icons of every deck, `addIcon()`), and
  `check_editable.py` and `references/ppt-deck.md` (the extra check and the helpers of an infographic deck)
- hands-on-workshop → `my-plugins:kor-deslop` (check-only), `my-plugins:eng-deslop` (a course in English),
  `my-plugins:ui-deslop` (a changed reader screen), `my-plugins:aws-diagram`, `my-plugins:aws-diagram-design` (the
  overview figure), `my-plugins:setup` (the Node version); `../aws-blog-skills/scripts/lint_prose.py` and
  `../aws-blog-skills/references/style.md` (the Korean text of a course, step 4)
- setup → `../aws-diagram-design/assets/fonts/ttf` (Amazon Ember), `../aws-ppt-skills/scripts/install_fonts.sh`
- ui-deslop, eng-deslop → no other skill and no file outside their folders; the three deslop descriptions name each other (`my-plugins:kor-deslop` for Korean text, `my-plugins:eng-deslop` for English text, `my-plugins:ui-deslop` for a screen)

## Rules
- Do not add `CLAUDE.md` or dev-only files inside `skills/<name>/`; everything there ships.
- Renaming or moving a skill breaks the relative links above and the `my-plugins:<name>` calls; update both
  and the README skill table.
- Trigger phrases of aws-blog-skills overlap with the claude.ai-synced `anthropic-skills:aws-blog-skills` and
  `blog-writing`, and those of aws-infographic with `anthropic-skills:aws-infographic`; README explains how to turn
  the synced copies off.
- `ui-deslop/` and `eng-deslop/` are copies of other repositories. `scripts/upstream-skills.json` holds the source, the
  pinned commit, a hash of every file and the name and description my-plugins gives the skill.
  `scripts/sync_upstream_skills.py update` is the only thing that writes those folders (`render` after a description
  change in the manifest); `verify` and `tests/structure/test-upstream-skills.sh` fail on a hand edit. A rule that should
  change goes to the source's repository, not into the copy.
- `aws-diagram-design/` is rebuilt from cathrynlavery/diagram-design by `scripts/upstream/aws-diagram-design/recipe.json`.
  The recipe lists the edition's own files as `local`; every other file there, and `commands/*.md`, is written by
  `scripts/sync_upstream_skills.py update` and checked by `verify`. A rule of the edition goes into a block of the
  recipe (`blocks/skill-section-0.md` for SKILL.md) or into `references/style-guide.md`, never into a rebuilt file.
- `hands-on-workshop/` keeps the earlier name in the reader's identifiers (`my-workshop/v1` in `build.mjs` and
  `package_handbook.py`, the storage namespace in `theme.js`, the cache prefix in `pwa.mjs`, the package name
  `my-workshop-reader`, the default brand "My Workshop"): handbooks built before the rename and their reading records
  depend on them. SKILL.md lists them and `tests/structure/test-hands-on-workshop.sh` fails when the earlier name
  appears in any other file. No `agents/` folder, Codex manifest, `node_modules/`, `site/` or `.local/` ships in the skill.
- A skill is changed together with its sources (user rule of 2026-12-08): run `scripts/sync_upstream_skills.py check` and
  `scripts/check_reference_sources.py` first, read what moved, bring over what applies and record the commit that was read in
  `scripts/reference-sources.json` (`docs/runbooks/sync-upstream-skills.md`, section 8). kor-deslop follows
  epoko77-ai/im-not-ai by hand, the pre-check of aws-blog-skills follows comeddy/blog-precheck-plugin.
- No deck and no page carries a side accent bar, a side-tab card or a pill badge (user rule of 2026-12-08): aws-ppt-skills
  (`check_deck.py` reports each as an ERROR), consulting-ppt-white-ppt, html-report, techblogs and the reader of
  hands-on-workshop. A control of a page is not a badge. A box of an infographic carries no side accent bar either
  (aws-infographic: `buildkit.py` reports it as a `side-bar` issue of its lint); a tag of a figure stays.
- A list of a deck is a PowerPoint numbered list, one item per paragraph and one line per item, and every Agenda row
  and card carries an icon (user rules of 2026-12-13): aws-ppt-skills (`numbered()`, `fitList()`, `addCardGrid()`,
  `add2Col()`; `check_deck.py` reports a bulleted list, a typed marker and an item that wraps as a WARN) and the
  numbered rows of an infographic deck (`addSteps()` of aws-infographic `references/ppt-deck.md`, `{ text, icon }`).
- A code block of a page made from an HTML template is a macOS terminal window with a copy button (user rule of
  2026-12-11): html-report and techblogs (`div.snippet`; `check_html.py` and `check_post.py` report a `<pre>` outside it
  as an ERROR) and the HTML file of aws-reports (`div.br-term`, written by `report.mjs` and checked by
  `check_report.py`; the Word file keeps its gray box). One set of values in the three skills, the same dark window
  in both themes, no wide shadow. The reader of hands-on-workshop already has it for shell blocks and is unchanged.
- A Korean paragraph holds four sentences at most (user rule of 2026-12-08): kor-deslop K-10, aws-blog-skills
  (`style.md`, a soft finding of `lint_prose.py`) and techblogs (`writing-rules.md`, a WARN of `check_post.py` on a
  new post). The word rules of the author gained a second batch of twelve on the same day; the list is in the
  root CLAUDE.md and in the D-9 and D-10 rows of kor-deslop.
- A user who also installs the sources (`unslop@heydamir`, `humanizer@humanizer`) or another humanizer skill gets two
  skills for the same request; the README says so.
