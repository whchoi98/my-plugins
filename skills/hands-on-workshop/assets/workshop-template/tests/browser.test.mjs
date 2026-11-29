import assert from 'node:assert/strict';
import { cp, mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { dirname, extname, isAbsolute, join, resolve, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import test from 'node:test';

const template = fileURLToPath(new URL('../', import.meta.url));
const terminal = 'printf "%s\\n" "$COURSE"  \n\tprintf \'<hello> & 실습\\n\'\n';
const prompt = '현재 폴더의 코드를 설명하세요.\n\n<tag> & "$COURSE"를 그대로 유지하세요.  \n';

async function makeSite(root, id, buildSite) {
  const source = join(root, id, 'course');
  const outputDir = join(root, id, 'site');
  await mkdir(source, { recursive: true });
  await cp(join(template, 'assets'), join(source, 'assets'), { recursive: true });
  const course = {
    id, title: '독립 실습 교재', subtitle: '브라우저 회귀 확인', language: 'ko',
    coreChapterCount: 2, bufferMinutes: 5, targetMinutes: 20,
    chapters: [
      { id: '00', slug: '00-start', title: '읽기 시작', day: 1, minutes: 5 },
      { id: '01', slug: '01-tools', title: '도구 준비', day: 1, minutes: 10 },
      { id: '02', slug: '02-extra', title: '선택 실습', day: 2, minutes: 7 },
    ],
    references: [],
  };
  const docs = {
    'chapters/00-start.md': `# 00 · 읽기 시작\n\n## 학습 목표\n\n[설치 확인](01-tools.md#설치-확인)\n\n`
      + `\`\`\`shell\n${terminal}\`\`\`\n\n\`\`\`ai-prompt\n${prompt}\`\`\`\n\n`
      + `\`\`\`json\n{"long":"${'x'.repeat(240)}"}\n\`\`\`\n\n`
      + `| 항목 | 값 |\n| --- | --- |\n| 긴 값 | ${'wide-table-'.repeat(30)} |\n`,
    'chapters/01-tools.md': '# 01 · 도구 준비\n\n## 설치 확인\n\n아직 방문하지 않은 장도 오프라인으로 읽을 수 있습니다.\n',
    'chapters/02-extra.md': '# 02 · 선택 실습\n\n## 추가 확인\n\n본 실습 시간과 별도로 진행합니다.\n',
  };
  const coursePath = join(source, 'course.json');
  await writeFile(coursePath, JSON.stringify(course));
  for (const [file, content] of Object.entries(docs)) {
    await mkdir(dirname(join(source, file)), { recursive: true });
    await writeFile(join(source, file), content);
  }
  await buildSite({ coursePath, outputDir });
  return outputDir;
}

async function noOverflow(page) {
  await page.evaluate(() => document.fonts.ready);
  const size = await page.evaluate(() => ({ viewport: innerWidth, document: document.documentElement.scrollWidth }));
  assert.ok(size.document <= size.viewport + 1, `Horizontal page overflow: ${JSON.stringify(size)}`);
}

async function reading(page, count) {
  await page.waitForFunction(value => {
    const progress = document.querySelector('[data-reading-progress]');
    return progress?.value === value && progress.max === 2;
  }, count);
  assert.equal(await page.locator('[data-progress-count]').textContent(), `${count} / 2 읽음`);
}

// Opt in with WORKSHOP_BROWSER_TEST=1. No Playwright import or browser launch on ordinary node --test.
test('standalone reader: file, nested HTTP, interaction isolation and offline navigation', {
  skip: process.env.WORKSHOP_BROWSER_TEST !== '1',
  timeout: 90000,
}, async t => {
  const moduleName = process.env.PLAYWRIGHT_MODULE || 'playwright';
  const { chromium } = await import(isAbsolute(moduleName) ? pathToFileURL(moduleName).href : moduleName);
  const { buildSite } = await import('../scripts/build.mjs');
  const root = await mkdtemp(join(tmpdir(), 'workshop-browser-'));
  const errors = [];
  const externalRequests = [];
  let browser;
  let server;
  t.after(async () => {
    try { await browser?.close(); } finally {
      try {
        if (server?.listening) {
          server.closeAllConnections();
          await new Promise((done, reject) => server.close(error => error ? reject(error) : done()));
        }
      } finally { await rm(root, { recursive: true, force: true }); }
    }
    assert.deepEqual(errors, [], 'Uncaught reader exceptions');
    assert.deepEqual(externalRequests, [], 'Reader requested a resource outside the local fixture');
  });
  const original = await makeSite(root, 'reader-a', buildSite);
  const otherCourse = await makeSite(root, 'reader-b', buildSite);
  const mounts = new Map([['/workshop-a/', original], ['/workshop-b/', original]]);
  const mime = {
    '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css',
    '.webmanifest': 'application/manifest+json', '.svg': 'image/svg+xml', '.png': 'image/png',
    '.woff': 'font/woff', '.woff2': 'font/woff2', '.txt': 'text/plain',
  };
  server = createServer(async (request, response) => {
    try {
      const pathname = decodeURIComponent(new URL(request.url, 'http://127.0.0.1').pathname);
      const mount = [...mounts].find(([prefix]) => pathname.startsWith(prefix));
      if (!mount) throw new Error('Outside workshop');
      const [prefix, directory] = mount;
      const path = resolve(directory, pathname.slice(prefix.length) || 'index.html');
      if (!path.startsWith(`${directory}${sep}`)) throw new Error('Outside fixture');
      const content = await readFile(path);
      response.writeHead(200, { 'Content-Type': mime[extname(path)] || 'application/octet-stream', 'Cache-Control': 'no-store' });
      response.end(content);
    } catch {
      response.writeHead(404, { 'Content-Type': 'text/plain', 'Cache-Control': 'no-store' });
      response.end('Not found');
    }
  });
  await new Promise((done, reject) => {
    server.once('error', reject);
    server.listen(0, '127.0.0.1', done);
  });
  const origin = `http://127.0.0.1:${server.address().port}`;
  const baseA = `${origin}/workshop-a/`;
  const baseB = `${origin}/workshop-b/`;
  browser = await chromium.launch({
    headless: true, args: ['--no-sandbox', '--disable-dev-shm-usage'],
    ...(process.env.CHROME_EXECUTABLE ? { executablePath: process.env.CHROME_EXECUTABLE } : {}),
  });
  async function context(options = {}) {
    const ctx = await browser.newContext({
      viewport: { width: 1440, height: 960 }, locale: 'ko-KR',
      colorScheme: 'light', reducedMotion: 'reduce', ...options,
    });
    ctx.setDefaultTimeout(10000);
    ctx.on('page', page => page.on('pageerror', error => errors.push(`${page.url()}: ${error.message}`)));
    await ctx.route('**/*', route => {
      const url = new URL(route.request().url());
      if (['file:', 'data:', 'blob:'].includes(url.protocol) || url.origin === origin) return route.continue();
      externalRequests.push(url.href);
      return route.abort();
    });
    return ctx;
  }

  await t.test('real file pages load local assets and follow chapter links without a service worker', async () => {
    const ctx = await context();
    try {
      const workers = [];
      ctx.on('serviceworker', worker => workers.push(worker.url()));
      const page = await ctx.newPage();
      const requests = [];
      page.on('request', request => requests.push(request.url()));
      await page.goto(pathToFileURL(join(original, 'index.html')).href);
      assert.equal(await page.locator('h1').textContent(), '독립 실습 교재');
      await noOverflow(page);
      await page.locator('[data-resume-link]').click();
      await page.waitForURL('**/chapters/00-start.html');
      assert.equal(await page.locator('h1').textContent(), '읽기 시작');
      assert.equal(await page.locator('[data-code-kind="terminal"] code').textContent(), terminal);
      assert.equal(await page.locator('[data-prompt-screen] code').textContent(), prompt);
      await page.locator('.prose a').click();
      await page.waitForURL('**/chapters/01-tools.html#heading-*');
      assert.equal(await page.locator('h1').textContent(), '도구 준비');
      assert.equal(await page.locator('link[rel="manifest"]').getAttribute('href'), null);
      assert.equal(await page.locator('[data-workshop-pwa]').isVisible(), false);
      assert.deepEqual(workers, []);
      assert.deepEqual(requests.filter(url => /(?:sw\.js|manifest\.webmanifest|\.md)(?:[?#]|$)/.test(url)), []);
      assert.equal(await page.evaluate(() => document.fonts.check('16px NanumSquare')), true);
    } finally { await ctx.close(); }
  });

  await t.test('prompt copy, themes, progress and mobile navigation work across isolated mounts and course IDs', async sub => {
    // Block workers here so replacing the course at one URL tests storage, not a waiting cached edition.
    const ctx = await context({ serviceWorkers: 'block' });
    try {
      let nativeClipboard = await ctx.grantPermissions(['clipboard-read', 'clipboard-write'], { origin }).then(() => true, () => false);
      const a = await ctx.newPage();
      const b = await ctx.newPage();
      const mirror = await ctx.newPage();
      await a.goto(`${baseA}chapters/00-start.html`);
      await b.goto(`${baseB}chapters/00-start.html`);
      await mirror.goto(`${baseA}index.html`);
      for (const page of [a, b, mirror]) await reading(page, 0);
      await noOverflow(a);
      assert.equal(await a.locator('[data-nav-toggle]').isVisible(), false);
      await a.bringToFront();
      if (nativeClipboard) nativeClipboard = await a.evaluate(async () => {
        try { await navigator.clipboard.writeText('probe'); return await navigator.clipboard.readText() === 'probe'; } catch { return false; }
      });
      if (!nativeClipboard) {
        sub.diagnostic('Native clipboard unavailable; capturing only Clipboard.writeText for copy assertions.');
        await a.evaluate(() => Object.defineProperty(navigator, 'clipboard', {
          configurable: true, value: { writeText: async value => { window.workshopCopiedText = value; } },
        }));
      }
      async function copy(selector, expected) {
        await a.locator(`${selector} [data-copy-code]`).click();
        await a.waitForFunction(selector => !document.querySelector(`${selector} [data-copy-code]`).disabled, selector);
        assert.equal(await a.evaluate(native => native ? navigator.clipboard.readText() : window.workshopCopiedText, nativeClipboard), expected);
      }
      await copy('[data-code-kind="terminal"]', terminal);
      for (const [tool, label] of [['codex', 'Codex'], ['kiro', 'Kiro CLI'], ['claude', 'Claude Code']]) {
        await a.locator(`[data-prompt-tool="${tool}"]`).click();
        assert.equal(await a.locator('[data-prompt-app]').textContent(), label);
        assert.equal(await a.locator('[data-prompt-screen]').getAttribute('data-assistant'), tool);
        assert.equal(await a.locator('[data-prompt-tool][aria-pressed="true"]').count(), 1);
        assert.equal(await a.locator(`[data-prompt-tool="${tool}"]`).getAttribute('aria-pressed'), 'true');
        assert.equal(await a.locator('[data-prompt-screen] code').textContent(), prompt);
        await copy('[data-prompt-screen]', prompt);
      }
      await a.locator('[data-progress-toggle]').click();
      await a.locator('[data-theme-toggle]').click();
      await reading(mirror, 1);
      await mirror.waitForFunction(() => document.documentElement.dataset.theme === 'dark');
      await a.reload();
      await reading(a, 1);
      assert.equal(await a.locator('html').getAttribute('data-theme'), 'dark');
      assert.equal(await a.locator('[data-prompt-screen]').getAttribute('data-assistant'), 'claude');
      await reading(b, 0);
      assert.equal(await b.locator('html').getAttribute('data-theme'), 'light');
      await a.goto(`${baseA}chapters/02-extra.html`);
      await a.locator('[data-progress-toggle]').click();
      await reading(a, 1);
      await a.goto(`${baseA}index.html`);
      assert.equal(await a.locator('[data-resume-link]').getAttribute('href'), 'chapters/01-tools.html');
      mounts.set('/workshop-a/', otherCourse);
      await a.goto(`${baseA}chapters/00-start.html`);
      await reading(a, 0);
      assert.equal(await a.locator('[data-progress-toggle]').getAttribute('aria-pressed'), 'false');
      mounts.set('/workshop-a/', original);
      await a.reload();
      await reading(a, 1);
      assert.equal(await a.locator('[data-progress-toggle]').getAttribute('aria-pressed'), 'true');
      await a.setViewportSize({ width: 375, height: 812 });
      await noOverflow(a);
      assert.equal(await a.locator('[data-code-kind="file"] pre').evaluate(el => el.scrollWidth > el.clientWidth), true);
      assert.equal(await a.locator('#course-nav').evaluate(el => el.inert), true);
      await a.locator('[data-nav-toggle]').click();
      assert.equal(await a.locator('[data-nav-toggle]').getAttribute('aria-expanded'), 'true');
      assert.equal(await a.locator('#course-nav').getAttribute('aria-modal'), 'true');
      assert.equal(await a.locator('[data-workspace]').evaluate(el => el.inert), true);
      assert.equal(await a.locator('[data-nav-close]').evaluate(el => el === document.activeElement), true);
      await noOverflow(a);
      await a.locator('#chapter-search').fill('설치 확인');
      assert.equal(await a.locator('[data-nav-entry]:visible').count(), 1);
      await a.locator('#chapter-search').fill('no-matching-heading');
      assert.equal(await a.locator('[data-search-empty]').isVisible(), true);
      await a.keyboard.press('Escape');
      assert.equal(await a.locator('#chapter-search').inputValue(), '');
      await a.keyboard.press('Escape');
      assert.equal(await a.locator('[data-nav-toggle]').getAttribute('aria-expanded'), 'false');
      assert.equal(await a.locator('[data-workspace]').evaluate(el => el.inert), false);
      assert.equal(await a.locator('[data-nav-toggle]').evaluate(el => el === document.activeElement), true);
    } finally {
      mounts.set('/workshop-a/', original);
      await ctx.close();
    }
  });

  await t.test('secure localhost workers stay in their nested scopes and serve unread pages offline', async () => {
    const ctx = await context();
    try {
      const a = await ctx.newPage();
      const b = await ctx.newPage();
      for (const [page, base] of [[a, baseA], [b, baseB]]) {
        await page.goto(`${base}index.html`);
        assert.equal(await page.evaluate(() => isSecureContext), true);
        await page.waitForFunction(base => navigator.serviceWorker.controller?.scriptURL === `${base}sw.js`
          && document.querySelector('[data-pwa-status]').textContent.includes('전체 교재'), base);
        assert.equal(await page.evaluate(async base => (await navigator.serviceWorker.getRegistration(base)).scope, base), base);
        assert.equal(await page.evaluate(async url => Boolean(await caches.match(url)), `${base}chapters/01-tools.html`), true);
      }
      assert.deepEqual(await a.evaluate(async () => (await navigator.serviceWorker.getRegistrations()).map(r => r.scope).sort()), [baseA, baseB]);
      await ctx.setOffline(true);
      for (const [page, base] of [[a, baseA], [b, baseB]]) {
        const response = await page.goto(`${base}chapters/01-tools.html?offline=1#heading-설치-확인`);
        assert.equal(response.status(), 200);
        assert.equal(response.fromServiceWorker(), true, 'An unread document must come from the worker cache');
        assert.equal(await page.locator('h1').textContent(), '도구 준비');
        assert.equal(await page.locator('#heading-설치-확인').textContent(), '설치 확인');
        await page.waitForFunction(() => document.querySelector('[data-pwa-status]').textContent.includes('오프라인'));
        await noOverflow(page);
      }
      assert.equal(await a.evaluate(async url => {
        try { await fetch(url); return false; } catch { return true; }
      }, `${origin}/outside.html`), true, 'Out-of-scope requests must not receive a cached workshop page');
    } finally { await ctx.close(); }
  });
});
