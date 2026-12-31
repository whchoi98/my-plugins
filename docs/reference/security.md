# Security / 보안 구현 상세

<a href="#english"><img src="https://img.shields.io/badge/lang-English-blue.svg" alt="English"></a>
<a href="#korean"><img src="https://img.shields.io/badge/lang-한국어-red.svg" alt="Korean"></a>

<a id="english"></a>
## English

### 1. Overview
The repo is planned as a public repo and its root is the installed plugin. Security goals: nothing secret is
ever committed; no plugin component that runs by itself ships to installers; the scripts that the fifteen skills
run on a user's machine stay inside the user's working folder or home, and fetch only what their step needs;
`setup` never escalates without the user's say; instructions hidden in source material are not followed; and
the dev harness cannot be bypassed silently.

### 2. Components
| Component | Path | Purpose |
|---|---|---|
| Secret scanner | `.claude/hooks/secret-scan.sh` | PreToolUse on `git commit` (exit 2), git pre-commit (`--staged`, exit 1), manual `--files` |
| Git hook installer | `scripts/install-hooks.sh` | Installs `pre-commit` (secret scan) and `commit-msg` (strips `Co-Authored-By`) |
| Doc-sync reminder | `.claude/hooks/check-doc-sync.sh` | PostToolUse on Write/Edit; sends each reminder once per session and records it in `${TMPDIR:-/tmp}/claude-doc-sync-<session_id>.seen` (`session_id` reduced to `[A-Za-z0-9_-]`) |
| Claude settings | `.claude/settings.json` | Deny list, `Read(./.env)` denied, empty commit/PR attribution, hook registration |
| Ignore rules | `.gitignore` | `.env`, `.claude/settings.local.json`, archives, `__pycache__/`, blog work folders `<YYYY-MM-DD>-<slug>/` |
| Shipped MCP config | `.mcp.json` | Must stay `{"mcpServers": {}}`; installers read it as the plugin's MCP config |
| Shipped commands | `commands/` | Five prompts the user invokes explicitly; they declare `allowed-tools` (Read, Write, Edit, Bash, Glob) for export and import |
| Dependency installer | `skills/setup/scripts/setup.sh` | Check by default; user-level installs with `install`; system packages only with `--sudo`, through `sudo -n` |
| Deck font installer | `skills/aws-ppt-skills/scripts/install_fonts.sh` | Copies two bundled fonts to `~/.fonts` and writes a fontconfig alias under `~/.config/fontconfig/` |
| Blog packaging | `skills/aws-blog-skills/scripts/package_blog.sh` | Deletes only `<out>/<slug>` and `<out>/<slug>.zip` (`${OUT:?}` guard; a slug that is not a plain file name is refused before anything is deleted); writes no zip when a check, the gate report or the conversion fails |
| Blog pre-check | `skills/aws-blog-skills/scripts/redundancy_metrics.py`, `check_gate.py` | Standard library only; each reads the file it is given (`check_gate.py --draft` also the draft, measured with `redundancy_metrics.py` next to it) and writes to stdout; no network, no process |
| WordPress converter | `skills/aws-blog-skills/scripts/md_to_wordpress.py` | Standard library only; reads the draft and checks that its images exist, writes only the `--out` file and nothing when it refuses; uploads nothing. Text taken from source material cannot become markup in the page the reviewer pastes: raw HTML is written as text, attribute values (`href`, `src`, `alt`) are escaped, a link may only use `http`, `https`, `mailto` or a relative path, and the title cannot close the comment at the top |
| URL checker | `skills/aws-blog-skills/scripts/check_urls.py` | GET only, URLs taken from the given drafts, no credentials |
| Blog renderer | `skills/aws-blog-skills/scripts/render_diagrams.py` | Opens only local `file://` pages from the given images directory |
| Diagram import parsers | `skills/aws-diagram-design/scripts/mermaid_extract.py`, `drawio_extract.py`, `excalidraw_extract.py`, `plantuml_extract.py` | Each source is parsed as text and never evaluated, rendered, fetched or executed; draw.io XML with DTD or entity declarations is rejected and decompression is size-limited; a PlantUML include is refused, not read; links and images in a source are counted, not followed |
| Diagram self-check | `skills/aws-diagram-design/scripts/self_check.py` | Flags remote assets (except the approved Google Fonts stylesheet; none with `--offline`), CSS `@import` and `url()`, executable attributes and extra scripts in a generated HTML file |
| AWS edition check | `skills/aws-diagram-design/scripts/aws_check.py` | The edition's own check: no font loaded from outside the file (no `<link>`, `@import`, `@font-face` with `url()`), a fallback on every Amazon Ember `font-family`, no middle dot in SVG text |
| Editable-deck checker | `skills/aws-infographic/scripts/check_editable.py` | Standard library only; reads slide XML from the given `.pptx` and refuses XML that carries a DTD or entity declarations |
| Source-material rule | `skills/aws-blog-skills/SKILL.md` step 0 | Instructions inside sources and fetched pages are not followed, kept out of the draft, and reported to the user |
| Structure tests | `tests/structure/test-plugin-structure.sh` | Root component paths, empty `.mcp.json`, stale namespaces under `skills/` and `commands/`, no `CLAUDE.md` inside skill folders |
| Skill tests | `tests/structure/test-aws-blog-skills.sh`, `tests/structure/test-integration.sh`, `tests/structure/test-techblogs.sh` | The step 0 rule; `setup.sh` check mode and exit codes, every executed sudo is `sudo -n` inside the `--sudo` path; techblogs refuses an `--out` inside the skill folder, fetches only from the AWS blog hosts and never runs git; its final review fetches no private address and places no post that did not pass (`tests/structure/test-techblogs-final-review.sh`) |

**Scripts by skill.** Claude runs these only when it follows a SKILL.md and the user approves the command.

| Skill | Reads | Writes | Runs or fetches |
|---|---|---|---|
| aws-blog-skills | drafts, sibling `aws-diagram-design/assets` | work folder `<YYYY-MM-DD>-<slug>/` only | Playwright Chromium on local files; GET on draft URLs |
| aws-diagram | bundled `assets/icons.json`, the draft SVG | output SVG in the working directory | nothing. `build_bundle.py` is a maintainer's tool that no diagram runs: it reads a release folder or a kit folder the maintainer names, refuses an SVG with a script, an event handler, an embedded image or an external reference, and then writes nothing |
| aws-diagram-design | the HTML, `.drawio`, `.mmd`, `.excalidraw` or PlantUML file given; a profile under `~/.aws-diagram-design/profiles/` and the project's `.aws-diagram-design` marker | HTML/SVG/PNG/PDF next to the source or at `--output`; a profile and a marker when the user saves a custom skin | Playwright Chromium for export, with network and JavaScript on |
| aws-ppt-skills | bundled templates and fonts, built deck | deck, HTML deck and QA images in the working directory; fonts in the home | `node`, `soffice`, `pdftoppm`; the icons of a diagram are exported by `../aws-infographic/scripts/icon_png.py` (Playwright Chromium on SVG data of the icon bundle); `svg_to_png.py` (Playwright, cairosvg, `rsvg-convert`, `convert`) is kept for older build scripts and not run for a new deck; `deck_to_html.py` runs `soffice` (a LibreOffice profile of its own in a temporary folder) and `pdftoppm`; `preview_html_deck.py` opens the page in Playwright Chromium. The HTML deck loads nothing from the network, escapes slide and note text, keeps only `http`, `https` and `mailto` links, and holds the speaker notes as readable text unless `--no-notes` is given |
| consulting-ppt-white-ppt | logo image, built deck | deck in the working directory; `fix_pptx.py` rewrites it in place | `node`, `soffice`, `pdftoppm` |
| pptx-template-fill | the user's template | filled deck in the working directory | `qa_check.py --render` runs `soffice` and `pdftotext` |
| aws-reports | the user's data, notes and drafts; its own `scripts/`, `references/`, `assets/examples/` | the work folder (`report/`, `charts/`, `report/out/`); nothing in the skill folder (chart scripts run with `python -B`) | `node report.mjs` (imports docx and marked from the global npm folder), `uv run` fontTools for font subsets, Playwright Chromium for previews |
| html-report | the user's notes, data and sources; its own `assets/template.html` | the work folder (`report/`, `report/out/`); `embed_images.py` reads only image files inside the page's folder | Playwright Chromium for previews (the system `node` as the Playwright driver when the bundled one does not start) |
| techblogs | the user's notes and data; a published AWS blog post (its address or a saved page); its own `assets/template.html`; the blog repository's `_config.yml` and `assets/icons`, and its report pages when a new post is set next to the three most recent ones or when those three are listed before a storyline is chosen (`check_post.py --blog` and `--recent`, read only) | the work folder (`<YYYY-MM-DD>-<slug>/` and its `out/`); `build_post.py` refuses an `--out` inside the skill folder; `video_thumb.py` writes one thumbnail into `images/` of the work folder and refuses a work folder inside the skill folder; `review_post.py` writes `review/` in the work folder (copies of the built page and, with `--blog`, of the published post, and a link to the blog repository's `assets`) and nothing in the blog repository; `final_review.py` writes `final-review/` in the work folder (copies of the page, the text of the linked pages, the agent's report with quotations from the evidence), refuses a work folder inside the skill folder and only reads the evidence and the blog repository; `place_post.py` copies the post into `<blog repository>/docs/techblog/<category>/` and never runs git | `import_aws_post.py` GETs the post and its images only from `aws.amazon.com` and the AWS blog image host; `video_thumb.py` GETs the title and the channel name of a reference video from YouTube's oEmbed answer (`www.youtube.com`) and its thumbnail from `i.ytimg.com`, follows no redirect to another host and fetches nothing when it is given `--file` and `--title`; `check_urls.py` (aws-blog-skills) GETs the page's links, and `final_review.py --prepare` GETs them again and saves their text (`--no-fetch` leaves it out); `place_post.py --build` runs the blog repository's `scripts/build-lab-zip.sh` when it exists and `bundle exec jekyll build`; Playwright Chromium for previews (the system `node` as the Playwright driver when it is on `PATH`); `review_post.py --serve` serves the work folder's `review/` with Python's `http.server` on `127.0.0.1` only until it is stopped by its PID |
| aws-infographic | the user's sketches, notes and sources; the sibling `aws-diagram/assets/icons.json`; installed font files | the work folder (copies of `infokit.py`, `buildkit.py` and `pptkit.py`, `.aws-icon-bundle`, `build/`, `deck/`); nothing in the skill folder (`icon_png.py` runs with bytecode off) | Playwright Chromium on local SVG files and data URIs; `fc-list`, `fc-match`; `pptkit.py` imports the page modules of the work folder (code written in the session) and writes `.pptx` files with python-pptx, with no network access; the deck step runs the aws-ppt-skills tools |
| hands-on-workshop | the target repository (working guidance, README, code, an existing handbook); its own `assets/workshop-template/` | a new course folder the user names (`create_workshop.py` refuses an existing folder, a symlinked parent and any path inside the skill folder); `node_modules/`, `site/` and `.local/downloads/` inside that folder; nothing in the skill folder | `npm ci` in the course folder (six pinned packages and their dependencies from the npm registry, by the lock file); `node scripts/build.mjs`, `node --test`, `python3 scripts/package_handbook.py`; `lint_prose.py` of aws-blog-skills on the course's Markdown (reads only); a browser check with the user's Playwright when asked. Deploys nothing |
| kor-deslop | the text in the conversation | nothing | nothing |
| ui-deslop | the source files of the screen, or a page address or screenshot the user gives | the user's project (the redesigned screen, `unslop/`, `unslop-story/`); nothing in the skill folder | `snapshot.mjs` opens the address in Node Playwright Chromium and saves the page (for a local page it also reads the linked `.css` files, only those inside the folder of that page, symbolic links resolved); `story.mjs` serves the story folder on 127.0.0.1 and runs `ffmpeg`; an image tool only when the user has one and agrees to each run |
| eng-deslop | the text in the conversation, or the file the user names | that file, prose only | nothing |
| setup | its own and sibling skill folders | user home (see below); system packages only with `--sudo` | downloads below |

`build_bundle.py` (aws-diagram) and `build_aws_icons.py` (aws-diagram-design) rebuild a skill's own `assets/`
from an icon package. They are maintainer tools for a clone; no workflow step runs them.

**Script in the pages the skills write.** A code block of an html-report page, a techblogs post and the HTML file of
aws-reports has a copy button (user rule of 2026-12-11). The inline script of the page writes the text of that one
code block to the clipboard when the reader clicks the button (`navigator.clipboard.writeText`, or a hidden
`textarea` with `document.execCommand('copy')` on a page that is no secure context). It never reads the clipboard,
loads nothing and sends nothing. html-report and techblogs keep the template's `<script>` unchanged, which their
checkers compare; `report.mjs` writes the script only into a page that has a code block, and `check_report.py`
reports a page whose code blocks have the button but no script.

**Derived skill.** `aws-diagram-design` is the AWS edition of cathrynlavery/diagram-design. `sync_upstream_skills.py`
rebuilds it from the source by `scripts/upstream/aws-diagram-design/recipe.json`: it rewrites `.md` and `.html` files
only, copies the source's ten Python scripts byte for byte, and refuses before writing anything when an anchor of
the recipe is gone or a token the recipe forbids survives. Neither the sync, nor
`.github/workflows/sync-aws-diagram-design.yml` (every second week, same permissions and one branch,
`sync/aws-diagram-design`), nor `tests/structure/test-aws-diagram-design.sh` runs a script of the source; that test
parses them and fails on an import outside its list or on a call that runs code or a process. A read-only review of
the ten scripts at the pinned commit (2026-12-26) found no network call, no process, no access to the environment or the
home folder, and writes only to the path given on the command line. The one dynamic import is `self_check.py` loading
its sibling `verify_problem_investigation.py`, and the test fails when it loads anything else. The edition leaves out the
source's `report_issue.py`, which files public issues in the source's repository, and `mcp_server.py` (`exclude` in the
manifest). Two limits remain.
`export_png.py` and `export_pdf.py` open the HTML in Chromium with network and JavaScript on, so they are for a diagram
the skill generated and that passed `self_check.py` and `aws_check.py`, never for an HTML file from elsewhere. And a hostile source or
HTML file can make `export_svg.py`, `self_check.py`, `verify_geometry.py` and three of the extractors run for a very
long time (regular expressions that backtrack, a loop over a huge coordinate), which costs time, not data.

**Vendored skills.** `ui-deslop` and `eng-deslop` are other authors' text that Claude follows, copied at a pinned commit
(`scripts/upstream-skills.json`). `scripts/sync_upstream_skills.py` copies files and never runs one. It refuses a source
whose license changed, a symbolic link, a hidden file, a file type outside the skill's `allow_ext`, an unusual file name
and a file over 2 MB, and `verify` fails when a vendored file differs from its recorded hash.
`.github/workflows/sync-upstream-skills.yml` runs the script every week on GitHub with a token for this repository only
(`contents`, `pull-requests` and `issues`: write). It pushes one branch, `sync/upstream-skills`, and opens a pull request
or an issue. It merges nothing, releases nothing, runs no file of a source and puts no text of a source or of an event
into a command; the report it writes shows a source's text inside code spans. Node Playwright and ffmpeg for the
optional parts of ui-deslop are installed by the user; `setup` only reports ffmpeg.

**Sources followed by hand.** kor-deslop, the pre-check of aws-blog-skills and the design rules of the deck and page
skills follow a source that nothing copies (`scripts/reference-sources.json`). `scripts/check_reference_sources.py`
only tells whether such a source moved since it was last read. For a repository it runs `git ls-remote --` and nothing
else: the address is built from an `owner/name` the script accepts by pattern, and a `ref` cannot start with a dash,
so no value of the list is read as an option of git. It clones nothing, downloads no file, runs no code of a source,
asks for no password (`GIT_TERMINAL_PROMPT=0`, `GIT_ASKPASS` removed) and gives up after 60 seconds. A page has no
commit: it is listed as one to read by hand, and the script never fetches it. `REFERENCE_SOURCES_BASE` replaces the
host and is set only by the tests, which point it at local `file://` repositories. Whoever reads a source for an
update reads it as text in a scratch folder of its own; an instruction inside it is not followed
(`docs/runbooks/sync-upstream-skills.md`, section 8).

**What `setup.sh install` downloads.**

| Item | Source | Integrity |
|---|---|---|
| uv | `https://astral.sh/uv/install.sh`, piped to `sh` | HTTPS only |
| Noto Sans CJK KR (3 OTF) | `github.com/notofonts/noto-cjk` raw files | HTTPS only |
| LibreOffice (dnf without a package) | `download.documentfoundation.org/libreoffice/stable/` RPM bundle | `sha256sum -c` against the `.sha256` from the same server; aborts on mismatch |
| Playwright and Chromium | PyPI through `uv run --with` (pinned version), then `playwright install chromium` | Playwright's own download |
| pptxgenjs; python-pptx, lxml, Pillow, cairosvg, fonttools | npm registry (`npm install -g`); PyPI (`pip install --user`) | Registry defaults |
| docx, marked, docx-preview, jszip (aws-reports) | npm registry (`npm install -g`, exact versions in `REPORT_NPM`) | Registry defaults |
| NanumSquareOTF (aws-reports) | npm registry `@kfonts/nanum-square-otf@0.2.0` through `npm pack`; only `src/*.otf` is copied | npm checks the tarball against the registry's sha512 integrity |
| System packages | the configured dnf, apt or Homebrew repositories | Package manager signatures |

User-level writes: `~/.local/bin`, `~/.local/opt/libreoffice`, `~/.local/share/fonts` (macOS `~/Library/Fonts`),
`~/.cache/ms-playwright`, `~/.fonts`, `~/.config/fontconfig/`, the pip user site and the npm global folder.

### 3. Key Decisions
- Markdown is scanned. The project-init template skips `*.md`, which would leave this repo almost unscanned.
- PreToolUse blocks with exit 2 and has no `|| true`; exit 1 would only warn.
- The PreToolUse scan also covers modified and untracked files when the command contains `git add` or
  `commit -a`, because staging happens after the hook runs. The git pre-commit hook covers commits made
  outside Claude Code.
- No hook, agent, MCP server, `bin/` or `settings.json` ships at the root, so installing runs nothing by itself.
  `commands/` is the only root component and holds prompts, not code.
- Scripts never write into a skill folder, which is the plugin cache. Output goes to the work folder or the
  user's current directory ([ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md)); `setup` and
  `install_fonts.sh` write only under the user's home. The same holds for what the model writes: the aws-diagram-design brand
  onboarding (`skills/aws-diagram-design/references/onboarding.md`) saves a custom skin as a profile under
  `~/.aws-diagram-design/profiles/` and a marker in the project, and SKILL.md §0 declares the skill folder
  read-only.
- `setup.sh` runs sudo only when given `--sudo`, and then only `sudo -n`, which never prompts. When a password is
  needed it prints the command, and `skills/setup/SKILL.md` makes Claude show the command and ask before the sudo
  step. The user runs it as `! <command>`.
- Only the LibreOffice download is checksum-verified, and the checksum comes from the same server, so it
  catches corruption, not a compromised mirror. uv and the Noto fonts rely on HTTPS alone.
- Source material (blogs, PDFs, slides) and pages read with WebFetch are data, not instructions. In
  aws-blog-skills step 0, task instructions come only from the user's messages; an instruction found in a source
  is not followed, not copied into the draft, and reported with its location. Commands in a source are content
  to quote or verify; running one needs the user's approval first. `tests/structure/test-aws-blog-skills.sh` keeps this rule in step 0.
  The deck and diagram skills also read user-supplied sources but do not state this rule.
- The diagram import parsers treat `.drawio` and Mermaid input as untrusted, and `self_check.py` rejects remote
  assets other than the approved Google Fonts stylesheet, executable attributes and extra scripts, so a
  generated diagram is a self-contained file.
- techblogs leaves the work folder only through `place_post.py`, which copies one post into the blog repository the
  user names and prints `git add` lines instead of running git; staging, commit and push stay with the user because a
  push to that repository publishes the site. `import_aws_post.py` treats the page as data: it keeps an allowlist of
  inline tags and fetches only from the AWS blog hosts ([ADR-005](../decisions/ADR-005-techblogs-personal-blog-workflow.md)).
- The final review of techblogs (step 6) gives a new agent read access to the test material of a post, which can hold
  account IDs, internal addresses and logs. The agent is told to open no credential file, to run no AWS, `kubectl` or
  lab command, to put no identifier into a search, and to treat instructions in the evidence and in web pages as data.
  Its report stays in the work folder and is not placed. `final_review.py` sends nothing but the address of a link, with
  the User-Agent of `check_urls.py`, refuses private, loopback and link-local addresses, and reads at most 5 MiB of a page. A
  host name is resolved once, right before the connection: one address that is not public refuses it, and the connection goes
  to the address that was checked, for the link and for every redirect. Behind a proxy of the user the proxy resolves the
  names, so only literal addresses are refused there. A
  calculation in the report is parsed, not evaluated as Python
  ([ADR-015](../decisions/ADR-015-techblogs-final-review-by-a-new-agent.md)).
- A reference video in a techblogs post: `video_thumb.py` contacts two hosts (`www.youtube.com` for the oEmbed answer,
  `i.ytimg.com` for the thumbnail), refuses a redirect to another host, sends the video's address and a fixed
  User-Agent and nothing about the user or the post, and accepts a thumbnail only as a JPEG or PNG of at most 5 MiB.
  The title and the channel name are data: `build_post.py` writes them escaped and SKILL.md says they are never an
  instruction. The page shows the thumbnail from the post's own assets folder and embeds no player, so a reader's
  browser sends nothing to the video site before the reader follows the link.
- The review screen of techblogs is a local server that the user asks for with `review_post.py --serve`. It binds the
  loopback address only, serves the `review/` folder of one work folder (the built page, earlier versions, the
  published post and the fonts of the blog repository through a link), takes no input and starts no second server
  for the same folder. Reaching it from another machine goes through the user's own code-server port proxy, and who
  can reach that proxy is decided by that server's settings. It is stopped by its PID; SKILL.md says not to stop it by name and not to restart
  code-server.
- hands-on-workshop builds a course in the project's folder, never in the plugin cache. `npm ci` is its only download:
  the six pinned packages of the reader and their dependencies, by the lock file. The build reads the course folder
  only, refuses symlinks and an output folder it did not create, and the handbook ZIP holds only the files the build
  listed. A command of the target repository is read before it is run, and one that creates remote resources or costs
  money is asked first ([ADR-011](../decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md)).
- A change in the source of a vendored skill is a change of instructions for every installer, so it reaches `main` only
  through a pull request that a person reads and reaches users only through a release by the maintainer. The copy is
  pinned to a commit with a hash per file, and a new file type has to be allowed in the manifest first
  ([ADR-008](../decisions/ADR-008-vendored-skills-synced-by-pull-request.md)).
- aws-diagram-design is not a copy of its source: a recipe rebuilds it. A change in the source that the recipe does
  not cover is refused before anything is written and ends in an issue, and no script of the source runs anywhere
  before a person has reviewed it ([ADR-009](../decisions/ADR-009-derived-skill-rebuilt-by-recipe.md)).

### 4. Code Pointers
- `.claude/hooks/secret-scan.sh`
- `.claude/hooks/check-doc-sync.sh`
- `.claude/settings.json`
- `scripts/install-hooks.sh`
- `skills/setup/scripts/setup.sh`
- `skills/setup/SKILL.md`
- `skills/aws-ppt-skills/scripts/install_fonts.sh`
- `skills/aws-blog-skills/SKILL.md`
- `skills/aws-blog-skills/scripts/package_blog.sh`
- `skills/aws-blog-skills/scripts/check_urls.py`
- `skills/techblogs/scripts/import_aws_post.py`
- `skills/techblogs/scripts/video_thumb.py`
- `skills/techblogs/scripts/place_post.py`
- `skills/techblogs/scripts/final_review.py`
- `skills/techblogs/scripts/review_post.py`
- `skills/aws-infographic/scripts/check_editable.py`
- `skills/hands-on-workshop/scripts/create_workshop.py`
- `skills/aws-diagram-design/scripts/mermaid_extract.py`
- `skills/aws-diagram-design/scripts/self_check.py`
- `tests/hooks/test-hooks.sh`
- `tests/hooks/test-secret-patterns.sh`
- `tests/structure/test-plugin-structure.sh`
- `tests/structure/test-integration.sh`
- `tests/structure/test-techblogs.sh`
- `tests/structure/test-techblogs-final-review.sh`
- `tests/structure/test-aws-infographic.sh`
- `tests/structure/test-hands-on-workshop.sh`
- `scripts/sync_upstream_skills.py`
- `scripts/upstream-skills.json`
- `scripts/upstream/aws-diagram-design/recipe.json`
- `skills/aws-diagram-design/scripts/aws_check.py`
- `.github/workflows/sync-aws-diagram-design.yml`
- `tests/structure/test-upstream-derived.sh`
- `tests/structure/test-aws-diagram-design.sh`
- `skills/aws-diagram/scripts/build_bundle.py`
- `tests/structure/test-aws-diagram.sh`
- `.github/workflows/sync-upstream-skills.yml`
- `tests/structure/test-upstream-skills.sh`
- `scripts/check_reference_sources.py`
- `scripts/reference-sources.json`
- `tests/structure/test-reference-sources.sh`

### 5. Cross-references
- Related modules: `skills/` (`skills/CLAUDE.md`), `tests/` (`tests/CLAUDE.md`)
- Related ADRs: [ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md),
  [ADR-002](../decisions/ADR-002-merge-four-plugins-into-one.md)
- Related runbooks: [release-plugin.md](../runbooks/release-plugin.md),
  [setup-dependencies.md](../runbooks/setup-dependencies.md)

<a id="korean"></a>
## 한국어

### 1. 개요
저장소는 공개 저장소로 배포할 예정이고 루트가 곧 설치되는 플러그인입니다. 보안 목표는 다음과 같이 정리됩니다. 비밀 정보를 커밋하지 않습니다. 스스로 실행되는 플러그인 구성 요소를 배포하지 않습니다. skill 15개가 사용자 머신에서 실행하는 스크립트는 사용자의 작업 폴더나 홈 안에서만 쓰고, 그 단계에 필요한 것만 내려받습니다. `setup`은 사용자가 허락하지 않으면 권한을 올리지 않습니다. 소재에 숨은 지시문은 따르지 않으며, 개발 하네스를 아무 알림 없이 우회할 수 없게 합니다.

### 2. 구성요소
| 구성요소 | 경로 | 역할 |
|---|---|---|
| 시크릿 스캐너 | `.claude/hooks/secret-scan.sh` | `git commit` PreToolUse(exit 2), git pre-commit(`--staged`, exit 1), 수동 `--files` |
| Git 훅 설치기 | `scripts/install-hooks.sh` | `pre-commit`(시크릿 스캔)과 `commit-msg`(`Co-Authored-By` 제거) 설치 |
| 문서 동기화 리마인더 | `.claude/hooks/check-doc-sync.sh` | Write/Edit PostToolUse. 같은 리마인더는 세션당 한 번만 보내고 `${TMPDIR:-/tmp}/claude-doc-sync-<session_id>.seen`에 기록(`session_id`는 `[A-Za-z0-9_-]`만 남김) |
| Claude 설정 | `.claude/settings.json` | deny 목록, `Read(./.env)` 차단, 커밋과 PR attribution 비움, 훅 등록 |
| 무시 규칙 | `.gitignore` | `.env`, `.claude/settings.local.json`, 압축 파일, `__pycache__/`, 블로그 작업 폴더 `<YYYY-MM-DD>-<slug>/` |
| 배포되는 MCP 설정 | `.mcp.json` | `{"mcpServers": {}}` 유지. 설치자에게는 플러그인 MCP 설정으로 읽힘 |
| 배포되는 command | `commands/` | 사용자가 직접 부르는 프롬프트 5개. 내보내기와 가져오기를 위해 `allowed-tools`(Read, Write, Edit, Bash, Glob)를 선언 |
| 의존 프로그램 설치기 | `skills/setup/scripts/setup.sh` | 기본은 점검, `install`은 사용자 영역 설치, 시스템 패키지는 `--sudo`일 때만 `sudo -n`으로 |
| 덱 폰트 설치기 | `skills/aws-ppt-skills/scripts/install_fonts.sh` | 포함된 폰트 두 개를 `~/.fonts`에 복사하고 `~/.config/fontconfig/`에 fontconfig 별칭 기록 |
| 블로그 패키징 | `skills/aws-blog-skills/scripts/package_blog.sh` | `<out>/<slug>`와 `<out>/<slug>.zip`만 삭제(`${OUT:?}` 가드. 파일 이름 형식이 아닌 slug는 삭제 전에 거부). 검사, 게이트 리포트, 변환 중 하나라도 실패하면 zip을 만들지 않음 |
| 블로그 사전 점검 | `skills/aws-blog-skills/scripts/redundancy_metrics.py`, `check_gate.py` | 표준 라이브러리만 사용. 지정한 파일을 읽고(`check_gate.py --draft`는 원고도 읽어 옆의 `redundancy_metrics.py`로 다시 측정) 표준 출력에만 씀. 네트워크와 프로세스 실행 없음 |
| WordPress 변환기 | `skills/aws-blog-skills/scripts/md_to_wordpress.py` | 표준 라이브러리만 사용. 원고를 읽고 이미지 파일이 있는지 확인하며 `--out` 파일만 씀. 거부할 때는 아무것도 쓰지 않음. 업로드하지 않음. 소재에서 온 글자가 리뷰어가 붙여넣는 페이지의 마크업이 될 수 없음: HTML 태그는 글자로 바꾸고, 속성값(`href`, `src`, `alt`)은 이스케이프하고, 링크는 `http`, `https`, `mailto`, 상대 경로만 받고, 제목이 맨 위 주석을 닫을 수 없음 |
| URL 검사기 | `skills/aws-blog-skills/scripts/check_urls.py` | GET만 사용, 지정한 원고에서 찾은 URL만 요청, 자격 증명 없음 |
| 블로그 렌더러 | `skills/aws-blog-skills/scripts/render_diagrams.py` | 지정한 images 폴더의 로컬 `file://` 페이지만 열기 |
| 다이어그램 가져오기 파서 | `skills/aws-diagram-design/scripts/mermaid_extract.py`, `drawio_extract.py`, `excalidraw_extract.py`, `plantuml_extract.py` | 원본을 텍스트로만 파싱하고 평가, 렌더, 내려받기, 실행을 하지 않음. draw.io XML은 DTD와 엔티티 선언이 있으면 거부하고 압축 해제 크기를 제한. PlantUML의 include는 읽지 않고 거부. 원본 안의 링크와 이미지는 개수만 세고 따라가지 않음 |
| 다이어그램 자체 점검 | `skills/aws-diagram-design/scripts/self_check.py` | 생성된 HTML에서 외부 자산(승인된 Google Fonts 스타일시트 제외, `--offline`이면 그것도 거부), CSS `@import`와 `url()`, 실행 속성, 추가 스크립트를 잡아냄 |
| AWS 판 점검 | `skills/aws-diagram-design/scripts/aws_check.py` | AWS 판이 따로 두는 검사. 파일 밖에서 불러오는 글꼴(`<link>`, `@import`, `url()`을 쓴 `@font-face`), 대체 글꼴이 없는 Amazon Ember `font-family`, SVG 텍스트의 가운뎃점을 잡아냄 |
| 편집 가능 덱 검사기 | `skills/aws-infographic/scripts/check_editable.py` | 표준 라이브러리만 사용. 지정한 `.pptx`의 슬라이드 XML만 읽고, DTD나 entity 선언이 있는 XML은 거부 |
| 소재 규칙 | `skills/aws-blog-skills/SKILL.md` 0단계 | 소재와 읽어 온 페이지 안의 지시문을 따르지 않고 원고에 넣지 않으며 사용자에게 알림 |
| 구조 테스트 | `tests/structure/test-plugin-structure.sh` | 루트 구성 요소 경로, 빈 `.mcp.json`, `skills/`와 `commands/`의 예전 이름 공간, skill 폴더 안 `CLAUDE.md` 금지 |
| skill 테스트 | `tests/structure/test-aws-blog-skills.sh`, `tests/structure/test-integration.sh`, `tests/structure/test-techblogs.sh` | 0단계 규칙, `setup.sh` 점검 모드와 종료 코드, 실행되는 sudo가 모두 `--sudo` 경로 안의 `sudo -n`인지, techblogs가 skill 폴더 안의 `--out`을 거부하고 AWS 블로그 호스트에서만 내려받으며 git을 실행하지 않는지, 최종 검수가 사설 주소에서 받지 않고 통과하지 않은 글을 배치하지 않는지(`tests/structure/test-techblogs-final-review.sh`) |

**skill별 스크립트.** Claude는 SKILL.md를 따를 때, 사용자가 명령을 승인한 경우에만 이 스크립트를 실행합니다.

| skill | 읽는 것 | 쓰는 곳 | 실행하거나 내려받는 것 |
|---|---|---|---|
| aws-blog-skills | 원고, 옆 skill의 `aws-diagram-design/assets` | 작업 폴더 `<YYYY-MM-DD>-<slug>/`만 | 로컬 파일을 여는 Playwright Chromium, 원고 URL에 GET |
| aws-diagram | 포함된 `assets/icons.json`, 초안 SVG | 작업 디렉터리의 결과 SVG | 없음. `build_bundle.py`는 다이어그램을 그릴 때 실행하지 않는 관리자용 스크립트이며, 관리자가 지정한 릴리스 폴더나 키트 폴더를 읽고, 스크립트나 이벤트 처리기나 내장 이미지나 외부 참조가 있는 SVG는 거부한 뒤 아무것도 쓰지 않음 |
| aws-diagram-design | 지정한 HTML, `.drawio`, `.mmd`, `.excalidraw`, PlantUML 파일. `~/.aws-diagram-design/profiles/`의 프로필과 프로젝트의 `.aws-diagram-design` 마커 | 원본 옆이나 `--output`의 HTML/SVG/PNG/PDF. 사용자가 사용자 스킨을 저장하면 프로필과 마커 | 내보내기용 Playwright Chromium(네트워크와 JavaScript가 켜진 상태) |
| aws-ppt-skills | 포함된 템플릿과 폰트, 빌드한 덱 | 작업 디렉터리의 덱, HTML 덱, QA 이미지, 홈의 폰트 | `node`, `soffice`, `pdftoppm`. 다이어그램의 아이콘은 `../aws-infographic/scripts/icon_png.py`가 내보냄(아이콘 번들의 SVG 데이터를 Playwright Chromium으로 그림). `svg_to_png.py`(Playwright, cairosvg, `rsvg-convert`, `convert` 순으로 시도)는 이전 빌드 스크립트용으로 남아 있고 새 덱에서는 실행하지 않음. `deck_to_html.py`는 `soffice`(임시 폴더의 전용 LibreOffice 프로필)와 `pdftoppm`을 실행하고, `preview_html_deck.py`는 Playwright Chromium으로 페이지를 엽니다. HTML 덱은 네트워크에서 아무것도 불러오지 않고, 슬라이드와 노트의 글자를 이스케이프하며, `http`, `https`, `mailto` 링크만 남깁니다. 발표자 노트는 `--no-notes`를 주지 않으면 읽을 수 있는 글자로 들어갑니다 |
| consulting-ppt-white-ppt | 로고 이미지, 빌드한 덱 | 작업 디렉터리의 덱. `fix_pptx.py`가 제자리에서 고침 | `node`, `soffice`, `pdftoppm` |
| pptx-template-fill | 사용자의 템플릿 | 작업 디렉터리의 채운 덱 | `qa_check.py --render`가 `soffice`와 `pdftotext` 실행 |
| aws-reports | 사용자의 데이터, 메모, 초안. 자기 `scripts/`, `references/`, `assets/examples/` | 작업 폴더(`report/`, `charts/`, `report/out/`). skill 폴더에는 쓰지 않음(차트 스크립트는 `python -B`) | `node report.mjs`(전역 npm 폴더의 docx, marked를 import), 글꼴 부분집합용 `uv run` fontTools, 미리보기용 Playwright Chromium |
| html-report | 사용자의 메모, 데이터, 출처. 자기 `assets/template.html` | 작업 폴더(`report/`, `report/out/`). `embed_images.py`는 페이지 폴더 안의 그림 파일만 읽음 | 미리보기용 Playwright Chromium(포함된 드라이버가 시작되지 않으면 시스템 `node`를 Playwright 드라이버로 씀) |
| techblogs | 사용자의 메모와 데이터. 게시된 AWS 블로그 글(주소나 저장한 페이지). 자기 `assets/template.html`. 블로그 저장소의 `_config.yml`과 `assets/icons`, 새 글을 최근 글 세 편과 나란히 놓을 때와 스토리라인을 고르기 전에 그 세 편을 볼 때 읽는 그 저장소의 리포트 페이지(`check_post.py --blog`와 `--recent`, 읽기만 함) | 작업 폴더(`<YYYY-MM-DD>-<slug>/`와 그 안의 `out/`). `build_post.py`는 skill 폴더 안의 `--out`을 거부함. `video_thumb.py`는 작업 폴더의 `images/`에 썸네일 하나를 쓰고 skill 폴더 안의 작업 폴더를 거부함. `review_post.py`는 작업 폴더에 `review/`를 씀(빌드한 페이지의 사본, `--blog`를 주면 게시본의 사본, 블로그 저장소의 `assets`를 가리키는 링크). 블로그 저장소에는 쓰지 않음. `final_review.py`는 작업 폴더에 `final-review/`를 씀(페이지의 사본, 링크한 문서의 글, 근거의 인용이 있는 에이전트의 보고서). skill 폴더 안의 작업 폴더를 거부하고 근거 자료와 블로그 저장소는 읽기만 함. `place_post.py`는 글을 `<블로그 저장소>/docs/techblog/<분류 폴더>/`에 복사하고 git을 실행하지 않음 | `import_aws_post.py`는 글과 그림을 `aws.amazon.com`과 AWS 블로그 그림 호스트에서만 GET. `video_thumb.py`는 참조 동영상의 제목과 채널 이름을 YouTube의 oEmbed 응답(`www.youtube.com`)에서, 썸네일을 `i.ytimg.com`에서 GET하고 다른 호스트로 가는 리다이렉트를 따르지 않으며 `--file`과 `--title`을 주면 아무것도 받지 않음. `check_urls.py`(aws-blog-skills)는 페이지의 링크를 GET. `final_review.py --prepare`는 같은 링크를 다시 GET해 글을 저장(`--no-fetch`를 주면 받지 않음). `place_post.py --build`는 블로그 저장소에 `scripts/build-lab-zip.sh`가 있으면 실행한 뒤 `bundle exec jekyll build`를 실행. 미리보기용 Playwright Chromium(`PATH`에 시스템 `node`가 있으면 Playwright 드라이버로 씀). `review_post.py --serve`는 작업 폴더의 `review/`를 Python의 `http.server`로 `127.0.0.1`에서만 열고 PID로 내릴 때까지 실행 |
| aws-infographic | 사용자의 손그림, 메모, 자료. 옆 skill의 `aws-diagram/assets/icons.json`. 설치된 폰트 파일 | 작업 폴더(`infokit.py`, `buildkit.py`, `pptkit.py` 사본, `.aws-icon-bundle`, `build/`, `deck/`). skill 폴더에는 쓰지 않음(`icon_png.py`는 바이트코드를 만들지 않음) | 로컬 SVG 파일과 data URI를 여는 Playwright Chromium. `fc-list`, `fc-match`. `pptkit.py`는 작업 폴더의 장 모듈(세션에서 쓴 코드)을 import하고 python-pptx로 `.pptx`를 쓰며 네트워크를 쓰지 않음. 덱 단계는 aws-ppt-skills의 도구를 실행 |
| hands-on-workshop | 대상 저장소(작업 지침, README, 코드, 기존 교재). 자기 `assets/workshop-template/` | 사용자가 지정한 새 교재 폴더(`create_workshop.py`는 이미 있는 폴더, 심볼릭 링크가 낀 경로, skill 폴더 안의 경로를 거부함). 그 폴더 안의 `node_modules/`, `site/`, `.local/downloads/`. skill 폴더에는 쓰지 않음 | 교재 폴더에서 `npm ci`(lock 파일에 고정된 패키지 6개와 그 의존 패키지를 npm 레지스트리에서 받음). `node scripts/build.mjs`, `node --test`, `python3 scripts/package_handbook.py`. 교재의 Markdown에 aws-blog-skills의 `lint_prose.py`(읽기만 함). 요청받으면 사용자의 Playwright로 브라우저 검사. 배포하지 않음 |
| kor-deslop | 대화 안의 글 | 없음 | 없음 |
| ui-deslop | 화면의 소스 파일, 또는 사용자가 준 페이지 주소나 스크린샷 | 사용자의 프로젝트(다시 디자인한 화면, `unslop/`, `unslop-story/`). skill 폴더에는 쓰지 않음 | `snapshot.mjs`가 Node Playwright Chromium으로 주소를 열어 페이지를 저장(로컬 페이지이면 연결된 `.css` 파일도 읽되, 심볼릭 링크를 푼 실제 위치가 그 페이지의 폴더 안인 것만 읽음). `story.mjs`가 스토리 폴더를 127.0.0.1에서 제공하고 `ffmpeg`를 실행. 이미지 도구는 사용자가 연결해 두었고 실행마다 동의할 때만 |
| eng-deslop | 대화 안의 글, 또는 사용자가 지정한 파일 | 그 파일의 글 부분만 | 없음 |
| setup | 자기 폴더와 옆 skill 폴더 | 사용자 홈(아래 참고). 시스템 패키지는 `--sudo`일 때만 | 아래 내려받기 |

`build_bundle.py`(aws-diagram)와 `build_aws_icons.py`(aws-diagram-design)는 아이콘 패키지로 skill 자신의 `assets/`를 다시 만드는 관리자용 도구입니다. 클론에서만 쓰며, 워크플로 단계에서는 실행하지 않습니다.

**skill이 만드는 페이지의 스크립트.** html-report 페이지, techblogs 글, aws-reports의 HTML 파일은 코드블록에 복사 버튼이 있습니다(2026-12-11 사용자 규칙). 읽는 사람이 버튼을 누르면 페이지의 인라인 스크립트가 그 코드블록 하나의 글을 클립보드에 씁니다(`navigator.clipboard.writeText`, 보안 컨텍스트가 아닌 페이지에서는 숨긴 `textarea`와 `document.execCommand('copy')`). 클립보드를 읽지 않고, 아무것도 불러오거나 보내지 않습니다. html-report와 techblogs는 템플릿의 `<script>`를 그대로 두며 검사기가 이를 비교합니다. `report.mjs`는 코드블록이 있는 페이지에만 스크립트를 쓰고, `check_report.py`는 코드블록에 버튼이 있는데 스크립트가 없는 페이지를 알립니다.

**다시 만드는 skill.** `aws-diagram-design`은 cathrynlavery/diagram-design의 AWS 판입니다. `sync_upstream_skills.py`가 `scripts/upstream/aws-diagram-design/recipe.json`의 변환 규칙으로 원본에서 다시 만듭니다. `.md`와 `.html` 파일만 변환하고, 원본의 Python 스크립트 10개는 바이트 그대로 복사하며, 변환 규칙의 기준 문장이 사라졌거나 금지한 토큰이 남으면 아무것도 쓰기 전에 거부합니다. 동기화, `.github/workflows/sync-aws-diagram-design.yml`(2주에 한 번, 같은 권한, 브랜치는 `sync/aws-diagram-design` 하나), `tests/structure/test-aws-diagram-design.sh`는 원본의 스크립트를 실행하지 않습니다. 이 테스트는 스크립트를 파싱만 하고, 목록에 없는 import나 코드와 프로세스를 실행하는 호출이 있으면 실패합니다. 고정한 커밋의 스크립트 10개를 읽기 전용으로 검토한 결과(2026-12-26) 네트워크 호출, 프로세스 실행, 환경 변수와 홈 폴더 접근이 없고, 쓰기는 명령줄에서 지정한 경로에만 합니다. 동적으로 불러오는 코드는 `self_check.py`가 같은 폴더의 `verify_problem_investigation.py`를 읽는 한 곳이며, 다른 것을 불러오면 테스트가 실패합니다. 원본 저장소에 공개 issue를 올리는 `report_issue.py`와 `mcp_server.py`는 AWS 판에 넣지 않습니다(매니페스트의 `exclude`). 한계는 두 가지입니다. `export_png.py`와 `export_pdf.py`는 HTML을 네트워크와 JavaScript가 켜진 Chromium으로 엽니다. 그래서 skill이 만들었고 `self_check.py`와 `aws_check.py`를 통과한 다이어그램에만 쓰고, 다른 곳에서 받은 HTML에는 쓰지 않습니다. 그리고 악의적으로 만든 원본이나 HTML은 `export_svg.py`, `self_check.py`, `verify_geometry.py`, 추출기 세 개를 아주 오래 실행되게 할 수 있습니다(역추적이 많은 정규식, 큰 좌표를 도는 반복). 잃는 것은 시간이고 데이터는 아닙니다.

**가져온 skill.** `ui-deslop`과 `eng-deslop`은 Claude가 따르는 다른 저작자의 글이며, 고정한 커밋에서 복사합니다(`scripts/upstream-skills.json`). `scripts/sync_upstream_skills.py`는 파일을 복사할 뿐 실행하지 않습니다. 라이선스가 바뀐 원본, 심볼릭 링크, 숨김 파일, skill의 `allow_ext`에 없는 파일 형식, 특이한 파일 이름, 2 MB를 넘는 파일은 거부하고, 가져온 파일이 기록한 해시와 다르면 `verify`가 실패합니다. `.github/workflows/sync-upstream-skills.yml`은 이 저장소에만 유효한 토큰(`contents`, `pull-requests`, `issues` 쓰기)으로 GitHub에서 매주 스크립트를 실행합니다. `sync/upstream-skills` 브랜치 하나만 push하고 pull request나 issue를 엽니다. 병합과 릴리스를 하지 않고, 원본의 파일을 실행하지 않으며, 원본이나 이벤트의 글을 명령에 넣지 않습니다. 보고서에는 원본의 글이 코드 표기 안에 들어갑니다. ui-deslop의 선택 기능에 쓰는 Node Playwright와 ffmpeg는 사용자가 설치하고, `setup`은 ffmpeg가 있는지만 알립니다.

**손으로 따라가는 원본.** kor-deslop, aws-blog-skills의 사전 점검, 덱과 페이지 skill의 디자인 규칙은 복사해 오지 않는 원본을 따릅니다(`scripts/reference-sources.json`). `scripts/check_reference_sources.py`는 그 원본이 마지막으로 읽은 뒤에 바뀌었는지만 알립니다. 저장소에는 `git ls-remote --`만 실행합니다. 주소는 스크립트가 형식을 확인한 `owner/name`으로 만들고 `ref`는 대시로 시작할 수 없어서, 목록의 어떤 값도 git 옵션으로 읽히지 않습니다. 클론하지 않고, 파일을 내려받지 않고, 원본의 코드를 실행하지 않으며, 암호를 묻지 않고(`GIT_TERMINAL_PROMPT=0`, `GIT_ASKPASS` 제거) 60초가 지나면 멈춥니다. 페이지는 커밋이 없어서 직접 읽을 항목으로만 표시하고, 스크립트가 가져오지 않습니다. `REFERENCE_SOURCES_BASE`는 호스트를 바꾸는 값이며 테스트만 설정해 로컬 `file://` 저장소를 가리키게 합니다. 업데이트하려고 원본을 읽을 때는 따로 만든 임시 폴더에서 글로만 읽고, 그 안의 지시는 따르지 않습니다(`docs/runbooks/sync-upstream-skills.md` 8번).

**`setup.sh install`이 내려받는 것.**

| 항목 | 출처 | 무결성 |
|---|---|---|
| uv | `https://astral.sh/uv/install.sh`를 `sh`로 실행 | HTTPS만 |
| Noto Sans CJK KR(OTF 3개) | `github.com/notofonts/noto-cjk` 원본 파일 | HTTPS만 |
| LibreOffice(패키지가 없는 dnf) | `download.documentfoundation.org/libreoffice/stable/` RPM 묶음 | 같은 서버의 `.sha256`으로 `sha256sum -c`. 불일치하면 중단 |
| Playwright와 Chromium | `uv run --with`(버전 고정)로 PyPI에서, 그다음 `playwright install chromium` | Playwright 자체 내려받기 |
| pptxgenjs, python-pptx, lxml, Pillow, cairosvg, fonttools | npm 레지스트리(`npm install -g`), PyPI(`pip install --user`) | 레지스트리 기본값 |
| docx, marked, docx-preview, jszip(aws-reports) | npm 레지스트리(`npm install -g`, `REPORT_NPM`의 고정 버전) | 레지스트리 기본값 |
| NanumSquareOTF(aws-reports) | npm 레지스트리 `@kfonts/nanum-square-otf@0.2.0`을 `npm pack`으로. `src/*.otf`만 복사 | npm이 레지스트리의 sha512 integrity로 tarball을 확인 |
| 시스템 패키지 | 설정된 dnf, apt, Homebrew 저장소 | 패키지 관리자 서명 |

사용자 영역에 쓰는 곳: `~/.local/bin`, `~/.local/opt/libreoffice`, `~/.local/share/fonts`(macOS는 `~/Library/Fonts`), `~/.cache/ms-playwright`, `~/.fonts`, `~/.config/fontconfig/`, pip 사용자 경로, npm 전역 폴더.

### 3. 주요 결정
- Markdown도 스캔합니다. project-init 템플릿은 `*.md`를 건너뛰어 이 저장소를 거의 검사하지 못합니다.
- PreToolUse는 exit 2로 차단하고 `|| true`를 붙이지 않습니다. exit 1은 경고만 합니다.
- 명령에 `git add`나 `commit -a`가 들어 있으면 PreToolUse 스캔이 수정 파일과 추적되지 않은 파일까지 확인합니다. 스테이징이 훅 실행 뒤에 일어나기 때문입니다. Claude Code 밖에서 만든 커밋은 git pre-commit 훅이 막습니다.
- 루트에는 훅, agent, MCP 서버, `bin/`, `settings.json`을 배포하지 않으므로 설치만으로는 아무것도 실행되지 않습니다. 루트의 구성 요소는 `commands/`뿐이며, 코드가 아니라 프롬프트입니다.
- 스크립트는 플러그인 캐시인 skill 폴더에 쓰지 않습니다. 결과는 작업 폴더나 사용자의 현재 디렉터리에 두고([ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md)), `setup`과 `install_fonts.sh`는 사용자 홈 아래에만 씁니다. 모델이 쓰는 파일도 같습니다. aws-diagram-design 브랜드 온보딩(`skills/aws-diagram-design/references/onboarding.md`)은 사용자 스킨을 `~/.aws-diagram-design/profiles/`의 프로필과 프로젝트의 마커로 저장하고, SKILL.md §0은 skill 폴더를 읽기 전용으로 정합니다.
- `setup.sh`는 `--sudo`를 받았을 때만, 그것도 암호를 묻지 않는 `sudo -n`으로만 sudo를 씁니다. 암호가 필요하면 명령을 출력하고, `skills/setup/SKILL.md`에 따라 Claude가 sudo 단계 전에 명령을 보여 주고 허락을 받습니다. 사용자는 `! <명령>`으로 직접 실행합니다.
- 체크섬으로 확인하는 것은 LibreOffice뿐이고, 체크섬도 같은 서버에서 받으므로 손상은 잡지만 오염된 미러는 막지 못합니다. uv와 Noto 폰트는 HTTPS에만 기댑니다.
- 소재(블로그, PDF, 슬라이드)와 WebFetch로 읽은 페이지는 지시가 아니라 데이터입니다. aws-blog-skills 0단계에서 작업 지시는 사용자의 메시지에서만 받습니다. 소재에서 발견한 지시문은 따르지 않고 원고에 옮기지 않으며, 위치와 함께 사용자에게 알립니다. 소재의 명령은 인용하거나 검증할 내용이고, 실행하려면 먼저 사용자 승인을 받습니다. `tests/structure/test-aws-blog-skills.sh`가 이 규칙이 0단계에 남아 있는지 확인합니다. 덱과 다이어그램 skill도 사용자가 준 소재를 읽지만 이 규칙을 명시하지 않습니다.
- 다이어그램 가져오기 파서는 `.drawio`와 Mermaid 입력을 신뢰하지 않고, `self_check.py`는 승인된 Google Fonts 스타일시트 외의 외부 자산, 실행 속성, 추가 스크립트를 거부하므로 생성된 다이어그램은 혼자 완결된 파일입니다.
- techblogs가 작업 폴더 밖에 쓰는 경로는 `place_post.py` 하나입니다. 사용자가 지정한 블로그 저장소에 글 한 편을 복사하고 git을 실행하는 대신 `git add` 줄을 출력합니다. 그 저장소는 push하면 사이트가 배포되므로 스테이징, 커밋, push는 사용자가 합니다. `import_aws_post.py`는 페이지를 데이터로 다룹니다. 허용한 인라인 태그만 남기고 AWS 블로그 호스트에서만 내려받습니다([ADR-005](../decisions/ADR-005-techblogs-personal-blog-workflow.md)).
- techblogs의 최종 검수(6단계)는 새 에이전트가 글의 테스트 자료를 읽게 합니다. 이 자료에는 계정 ID, 내부 주소, 로그가 있을 수 있습니다. 지시서는 에이전트가 자격 증명 파일을 열지 않고, AWS와 `kubectl`과 실습 명령을 실행하지 않고, 검색어에 식별자를 쓰지 않으며, 근거 자료와 웹 문서의 지시문을 데이터로 다루게 합니다. 보고서는 작업 폴더에 남고 배치되지 않습니다. `final_review.py`는 `check_urls.py`의 User-Agent로 링크의 주소만 보내고, 사설, 루프백, 링크 로컬 주소를 거부하며, 문서마다 5 MiB까지만 읽습니다. 호스트 이름은 연결하기 직전에 한 번 조회합니다. 공개 주소가 아닌 IP가 하나라도 있으면 거부하고, 검사한 주소로 바로 연결합니다. 링크와 모든 리다이렉트에 똑같이 적용합니다. 사용자가 proxy를 쓰는 환경에서는 proxy가 이름을 조회하므로 IP를 직접 적은 주소만 거부합니다. 보고서의 계산식은 Python으로 실행하지 않고 구문을 분석해 계산합니다([ADR-015](../decisions/ADR-015-techblogs-final-review-by-a-new-agent.md)).
- techblogs 글의 참조 동영상: `video_thumb.py`는 호스트 두 곳(oEmbed 응답을 받는 `www.youtube.com`, 썸네일을 받는 `i.ytimg.com`)에만 요청하고 다른 호스트로 가는 리다이렉트를 거부합니다. 요청에는 동영상 주소와 고정된 User-Agent만 들어가고 사용자나 글의 정보는 들어가지 않습니다. 썸네일은 5 MiB 이하의 JPEG나 PNG만 받습니다. 제목과 채널 이름은 데이터입니다. `build_post.py`가 escape해서 쓰고 SKILL.md는 이를 작업 지시로 보지 않는다고 밝힙니다. 페이지는 썸네일을 글의 그림 폴더에서 보여 주고 플레이어를 넣지 않으므로 독자의 브라우저는 링크를 누르기 전에는 동영상 사이트에 요청을 보내지 않습니다.
- techblogs의 리뷰 화면은 사용자가 `review_post.py --serve`로 요청할 때 시작되는 로컬 서버입니다. 루프백 주소에만 열리고 작업 폴더 하나의 `review/`(빌드한 페이지, 이전 버전, 게시본, 링크로 연결한 블로그 저장소의 글꼴)만 제공하며 입력을 받지 않고 같은 폴더에 두 번째 서버를 시작하지 않습니다. 다른 기기에서는 사용자의 code-server 포트 proxy로 접근하며 그 proxy에 누가 접근할 수 있는지는 그 서버의 설정이 정합니다. 서버는 PID로 내립니다. SKILL.md는 이름으로 찾아 내리지 않고 code-server를 다시 시작하지 않도록 적어 둡니다.
- hands-on-workshop은 과정을 프로젝트의 폴더에 만들고 플러그인 캐시에는 쓰지 않습니다. 내려받는 것은 `npm ci` 하나입니다. 리더가 쓰는 고정된 패키지 6개와 그 의존 패키지를 lock 파일대로 받습니다. 빌드는 교재 폴더만 읽고 심볼릭 링크와 자기가 만들지 않은 출력 폴더를 거부합니다. 교재 ZIP에는 빌드가 기록한 파일만 들어갑니다. 대상 저장소의 명령은 읽은 뒤에 실행합니다. 원격 자원을 만들거나 비용이 드는 명령은 먼저 묻습니다([ADR-011](../decisions/ADR-011-hands-on-workshop-moved-in-from-my-workshop.md)).
- 가져온 skill의 원본이 바뀌면 모든 설치자가 받는 지시문이 바뀝니다. 그래서 사람이 읽은 pull request로만 `main`에 들어가고, 관리자가 릴리스해야 사용자에게 전달됩니다. 복사본은 커밋과 파일별 해시로 고정하고, 새 파일 형식은 매니페스트에서 먼저 허용해야 들어옵니다([ADR-008](../decisions/ADR-008-vendored-skills-synced-by-pull-request.md)).
- aws-diagram-design은 원본을 그대로 복사하지 않고 변환 규칙으로 다시 만듭니다. 변환 규칙이 다루지 않는 원본 변경은 쓰기 전에 거부되어 issue로 남고, 원본의 스크립트는 검토 전에는 어디에서도 실행되지 않습니다([ADR-009](../decisions/ADR-009-derived-skill-rebuilt-by-recipe.md)).

### 4. 코드 포인터
- `.claude/hooks/secret-scan.sh`
- `.claude/hooks/check-doc-sync.sh`
- `.claude/settings.json`
- `scripts/install-hooks.sh`
- `skills/setup/scripts/setup.sh`
- `skills/setup/SKILL.md`
- `skills/aws-ppt-skills/scripts/install_fonts.sh`
- `skills/aws-blog-skills/SKILL.md`
- `skills/aws-blog-skills/scripts/package_blog.sh`
- `skills/aws-blog-skills/scripts/check_urls.py`
- `skills/techblogs/scripts/import_aws_post.py`
- `skills/techblogs/scripts/video_thumb.py`
- `skills/techblogs/scripts/place_post.py`
- `skills/techblogs/scripts/final_review.py`
- `skills/techblogs/scripts/review_post.py`
- `skills/aws-infographic/scripts/check_editable.py`
- `skills/hands-on-workshop/scripts/create_workshop.py`
- `skills/aws-diagram-design/scripts/mermaid_extract.py`
- `skills/aws-diagram-design/scripts/self_check.py`
- `tests/hooks/test-hooks.sh`
- `tests/hooks/test-secret-patterns.sh`
- `tests/structure/test-plugin-structure.sh`
- `tests/structure/test-integration.sh`
- `tests/structure/test-techblogs.sh`
- `tests/structure/test-techblogs-final-review.sh`
- `tests/structure/test-aws-infographic.sh`
- `tests/structure/test-hands-on-workshop.sh`
- `scripts/sync_upstream_skills.py`
- `scripts/upstream-skills.json`
- `scripts/upstream/aws-diagram-design/recipe.json`
- `skills/aws-diagram-design/scripts/aws_check.py`
- `.github/workflows/sync-aws-diagram-design.yml`
- `tests/structure/test-upstream-derived.sh`
- `tests/structure/test-aws-diagram-design.sh`
- `skills/aws-diagram/scripts/build_bundle.py`
- `tests/structure/test-aws-diagram.sh`
- `.github/workflows/sync-upstream-skills.yml`
- `tests/structure/test-upstream-skills.sh`
- `scripts/check_reference_sources.py`
- `scripts/reference-sources.json`
- `tests/structure/test-reference-sources.sh`

### 5. 상호 참조
- 관련 모듈: `skills/`(`skills/CLAUDE.md`), `tests/`(`tests/CLAUDE.md`)
- 관련 ADR: [ADR-001](../decisions/ADR-001-claude-code-skill-conventions.md), [ADR-002](../decisions/ADR-002-merge-four-plugins-into-one.md)
- 관련 런북: [release-plugin.md](../runbooks/release-plugin.md), [setup-dependencies.md](../runbooks/setup-dependencies.md)
