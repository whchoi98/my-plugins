---
name: plugin-review
description: Review changes to the my-plugins plugin (any skills/<name>/ SKILL.md, references, scripts and assets, commands/, skills/setup/scripts/setup.sh, .claude-plugin manifests, README) with confidence-based scoring, reporting only issues >= 75. Use when asked to review a diff or changes before commit or release. Named plugin-review so it does not shadow the built-in /code-review.
---

# Plugin Review Skill

Review changed files with confidence-based scoring to filter false positives.

## Review Scope

By default, review unstaged changes from `git diff`, then staged changes from `git diff --cached`.
The user may specify different files or a git ref.

## Review Criteria

### Shipped-Content Invariants (highest priority)
Everything in the repo root ships to users (`marketplace.json` has `"source": "./"`); users call
`/my-plugins:<skill>`.

**All skills and commands**
- `skills/<name>/SKILL.md` frontmatter `name` equals the directory name; `description` keeps its trigger phrases
  and the routing to neighbouring skills (aws-diagram vs aws-diagram-design, aws-ppt-skills vs
  consulting-ppt-white-ppt, aws-blog-skills before kor-deslop for blog drafts)
- Bundled files are called through `${CLAUDE_SKILL_DIR}` (aws-blog-skills, setup) or the `SKILL_DIR` /
  `<skill-dir>` the skill defines from "Base directory for this skill"; every script or asset a SKILL.md or
  reference names exists in that skill
- Nothing is written into a skill folder (it is the plugin cache); no `CLAUDE.md` or dev-only file inside
  `skills/<name>/`
- Cross-skill calls use `my-plugins:<skill>` or `/my-plugins:<name>`; old names do not come back (`aws-diagrams:`,
  `kor-writing:`, `aws-deck@`, `whchoi:`, `/aws-diagram-design:`, bare `/aws-diagram`)
- A skill reaches another skill's files by a path relative to its own folder (`../aws-diagram-design/assets`),
  never by a plugin-cache glob alone; renaming or moving a skill updates `skills/CLAUDE.md`, the relative links,
  the `my-plugins:<name>` calls and the README skill tables
- No new executable component at the root: `hooks/`, `agents/`, `bin/`, `settings.json`; `commands/` is the only
  root component; `.mcp.json` stays empty

**aws-blog-skills**
- No claude.ai-only names come back (`present_files`, `/mnt/user-data`, `web_fetch`, `web_search`, `` `view` ``)
- Every `references/*.md` file is listed in the SKILL.md reference table
- Rule sync: a term added to or removed from `references/style.md` or `humanize-checklist.md` is mirrored in
  `scripts/lint_prose.py` (`HARD`, `HARD_RE`, `COUNT`); confirmed rules carry `(YYYY-MM-DD 확정)`
- The author bio is identical in `references/structure.md` and `assets/templates/blog-template.md`, and its first
  sentence matches `BIO_HEAD` in `scripts/check_structure.py`
- Pre-check: the criteria and minimums of `references/precheck.md` equal `CRITERIA` and `PASS_TOTAL` in
  `scripts/check_gate.py`; the report keeps the names and verdict words of the source it follows
  (comeddy/blog-precheck-plugin, credited in `NOTICE.md`); `md_to_wordpress.py` writes the markup
  `references/publishing.md` shows and uploads nothing
- Script behavior: `package_blog.sh` checks the assembled bundle and writes no zip on failure (a missing gate
  report or a 반려 verdict included); `check_urls.py`
  treats a redirect to a different page as a failure; `render_diagrams.py` refuses to run without an images directory
- Step 0 keeps the rule that instructions inside source material are not followed; step 4 keeps the
  `.aws-diagram-assets` pointer line after copying `diagram_lib.py`, and `find_assets()` keeps its order
  (env, pointer, sibling skill, caches by numeric version, synced copies, claude.ai paths)

**kor-deslop**
- One pattern count (97) in SKILL.md, `references/patterns.md`, the README (both languages), `skills/CLAUDE.md`
  and CLAUDE.md; existing pattern IDs are never renumbered

**html-report**
- A design value (color, size, width, page order, component) changes in `references/design-spec.md`,
  `assets/template.html` and `scripts/check_html.py` together; the raw template fails only on its placeholders
- `embed_images.py` reads only image files inside the page's folder

**techblogs**
- A design value changes in `references/design-spec.md`, `assets/template.html` and `scripts/check_post.py` together;
  the template keeps the names the blog's report layout depends on (`div.wrap.page`, `nav.top.theme-bar`, the
  `techblogs-lang` and `techblogs-theme` storage keys) and its `[[tokens]]` are the keys `build_post.py` fills
- `build_post.py` writes nothing into the skill folder; `import_aws_post.py` fetches only from the AWS blog hosts;
  `video_thumb.py` fetches only YouTube's oEmbed answer (`www.youtube.com`) and the thumbnail (`i.ytimg.com`), follows
  no redirect to another host and writes one image into the work folder;
  `place_post.py` never runs git; `review_post.py` writes only `review/` in the work folder, and its `--serve` binds
  `127.0.0.1` only
- The final review (step 6): `READINGS`, the result words and the form of the report in `scripts/final_review.py` are the
  table and the example of `references/final-review.md`; every quotation is looked up, the post is no evidence for
  itself, the verdict is computed; `place_post.py` stops without a passed review of exactly this page; the agent is new
  (no `fork`) and nothing is added under `agents/`
- The two layers: a one-line finding (`p.lede`) and a folding box (`details.more`, the title in `summary > span`) change
  in `references/writing-rules.md`, `references/design-spec.md`, `assets/template.html`, `scripts/new_post.py` and
  `scripts/check_post.py` together; `build_post.py` and `check_post.py` leave the same box out of the reading time
- The reference video part (the last chapter, right above the references): `meta.json` `video`, `video_part` of
  `build_post.py`, `video_links` and `chapters` of `check_post.py`, SKILL.md step 4 and the section "참조 동영상" of
  `references/design-spec.md` change together; the page embeds no player and no remote picture

**aws-infographic**
- The code is in `scripts/` (copied into the work folder), never pasted into SKILL.md; the icon bundle lookup in
  `infokit.py` matches the `.aws-icon-bundle` step in SKILL.md; nothing is written into the skill folder
- The deck of an infographic holds text boxes, shapes, native tables, native charts and `icon:` PNG pictures only:
  no SVG, no `photo:` picture, no picture of the infographic. `references/ppt-deck.md`, `scripts/check_editable.py`
  and the aws-ppt-skills `addIcon()` and `check_deck.py` change together and share `ICON_MAX_IN`
- The PowerPoint of the same layout (ADR-013) is written by `scripts/pptkit.py` from the recorded drawing calls of
  the page modules: every drawing method of `infokit.Doc` has its method in `RecDoc` and its object in `render()`,
  the file holds shapes, lines, text boxes and `icon:` PNG pictures only, nothing is dropped without being listed
  (exit 3), and SKILL.md step 7 copies `pptkit.py` into the work folder
- The detailed architecture figure (the wording "상세 아키텍처", user rule of 2026-12-06) is stated the same way in
  the description and the `상세 아키텍처 그림` section of SKILL.md, `references/detailed-architecture.md`,
  `assets/detail_arch_template.py`, techblogs SKILL.md step 4 and the routing line of aws-diagram; the helpers the
  reference names exist in the template, `T_KO` and `T_EN` have the same keys and list lengths, and the template
  holds no accent bar and no environment identifier (account ID, ARN, bucket, cluster or resource ID)
- Every aws-ppt-skills deck draws its diagrams from shapes, lines and `icon:` PNG pictures (ADR-012): the rule in
  SKILL.md, the helper block and group table of `references/diagrams.md` and the picture rules of `check_deck.py`
  agree; no helper places a diagram as a picture, and `addPhoto()` is only for a picture the user supplied
- The helper and example blocks in `references/ppt-deck.md` build with the aws-ppt-skills helper block
  (`bash tests/run-all.sh aws-infographic` builds the example when the deck tools are installed)

**hands-on-workshop**
- The earlier name `my-workshop` stays only in the reader's identifiers (`my-workshop/v1` in `build.mjs` and
  `package_handbook.py`, the storage namespace in `theme.js`, the cache prefix in `pwa.mjs`, the package name, the
  default brand) and in the SKILL.md note that lists them; a change there breaks handbooks already built
- `create_workshop.py` writes only into a new folder outside the skill folder; the skill ships no `agents/` folder,
  Codex manifest, `node_modules/`, `site/` or `.local/`
- The Node range is the same in the template's `package.json` and lock, SKILL.md, the template's README and AGENTS.md,
  `setup.sh` and the setup SKILL.md; a `course.json` field is in `references/reader.md` and `build.mjs` together
  (`bash tests/run-all.sh hands-on-workshop` builds the example course when Node 24 and the npm cache allow it)
- AI slop is removed in SKILL.md step 4, before the build: the rules, `../aws-blog-skills/scripts/lint_prose.py` on
  every chapter, reference document and card (`hard_findings=0`), then kor-deslop check-only; code fences and
  `ai-prompt` blocks that were run stay as they are. The example course and the writing templates pass the checker

**Deck skills (aws-ppt-skills, consulting-ppt-white-ppt, pptx-template-fill)**
- Slides keep the template's background, logo and footer; no `·` or `—` in slide copy. An aws-ppt-skills deck sits
  on the dark or the light slide master of `AWS-PPT-Template-2027.pptx` and carries no page number
- `node` build steps set `NODE_PATH="$(npm root -g)"` first; templates in `assets/templates/` are never edited
- `install_fonts.sh` keeps its path; `skills/setup/scripts/setup.sh` calls it

**aws-diagram and the icon bundle**
- `skills/aws-diagram/assets/icons.json` is the one icon bundle (ADR-014) and is written only by
  `scripts/build_bundle.py`, which reads it first: an icon outside the sets `pictogram`, `pictogram-dark`, `concept`
  and `concept-dark` is never changed or removed, and no kit file is added to the repository
- The rule "an AWS service takes its official icon, what is not a service takes a pictogram or a concept icon" reads
  the same in aws-diagram, aws-infographic, aws-ppt-skills, `primitive-aws-icons.md` of aws-diagram-design and
  `references/diagrams.md` of aws-blog-skills; no document draws a service with a pictogram
- A `-dark` set holds white icons under the names of its light set; a page or a deck writes `pictogram/...` and
  `concept/...` for both themes, and the set counts in the documents equal the bundle
- The line width of a pictogram changes in the output only (`embed.py --bold`, `icon_png.py --bold`,
  `infokit.line_bold()`); an official AWS icon is never redrawn or recolored

**aws-diagram-design and commands**
- `commands/*.md` follow `references/export.md`, `import-drawio.md`, `import-mermaid.md` and `output-spec.md`;
  an argument change lands in both the reference and the command's `argument-hint`
- `assets/aws-icons/` and `assets/fonts/ttf` keep their paths (`diagram_lib.py` and `setup.sh` read them)

**setup**
- A new external tool or font is added to `skills/setup/scripts/setup.sh` (check and install),
  `skills/setup/SKILL.md` and the README in both languages
- Check mode changes nothing; sudo only with `--sudo`, and then only `sudo -n`; downloads keep HTTPS and the
  LibreOffice `.sha256` check; the Playwright version stays pinned

### Release Hygiene
- Any change under `skills/` or `commands/` comes with a `plugin.json` version bump and a CHANGELOG
  `[Unreleased]` entry in both languages
- README version badge equals `plugin.json` version

### Korean Writing Quality
- New rules follow the owning skill's style rules (aws-blog-skills: no 가운데점, no em/en dash in prose,
  140자 sentence limit; kor-deslop: subtract-only examples)
- Prescriptions are concrete (before/after example or command), not vague
- New rules do not contradict another rule of the same skill

### Harness
- Hooks read event JSON from stdin; PreToolUse blocks with exit 2; no `|| true` on PreToolUse
- Tests are not vacuous (a broken invariant must fail `bash tests/run-all.sh`)

## Confidence Scoring

Rate each issue 0-100:
- **0-24**: Likely false positive or pre-existing issue. Do not report.
- **25-49**: Might be real but possibly a nitpick. Do not report.
- **50-74**: Real issue but minor. Report only if critical.
- **75-89**: Verified real issue, important. Report with fix suggestion.
- **90-100**: Confirmed critical issue. Must report.

**Only report issues with confidence >= 75.**

## Output Format

For each issue:
### [CRITICAL|IMPORTANT] <issue title> (confidence: XX)
**File:** `path/to/file.ext:line`
**Issue:** Clear description of the problem
**Guideline:** Reference to CLAUDE.md rule or the invariant above
**Fix:** Concrete suggestion

If no high-confidence issues are found, confirm the change meets standards with a brief summary.
