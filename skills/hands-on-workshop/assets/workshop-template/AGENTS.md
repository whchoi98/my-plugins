# Workshop sources

Read `README.md` and `course.json` first. This directory is a self-contained
Markdown workshop and static reader.

- Edit `course.json`, `chapters/`, `reference/`, `prompts/`, and `assets/`.
  Build `site/`; do not edit generated pages.
- Keep chapter order, IDs, durations, links, and prompt cards aligned.
  If a core time budget is set, core lesson minutes plus buffer equal the target.
- Use shell fences for terminal commands, `ai-prompt` for assistant input, and
  language fences for files. Preserve the destination labels and copy behavior.
- Course progress means "read", independently of tests, deployments, or model calls.
- Use Node 24.18.1 or newer within the Node 24 line and Python 3.10+.
  `npm ci`, `npm run check`, `npm run build`, and `npm run package` run here.
- Set `WORKSHOP_BROWSER_TEST=1` for browser checks with Playwright and Chromium.
  Report a skipped browser check when the environment is unavailable.
- Keep all reader assets local, including font licenses. PWA caches are scoped to
  this directory. When embedding in an app, exclude this path from the app cache.
- Package the generated site with `scripts/package_handbook.py`. Keep keys,
  participant state, model outputs, databases, and infrastructure archives outside
  `site/` and the handbook.
- The bundled curriculum is a local reader example. Replace it with the target
  project's measured commands and learning outcomes before delivering a course.
