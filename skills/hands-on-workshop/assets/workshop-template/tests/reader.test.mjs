import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { cp, mkdir, mkdtemp, readFile, readdir, rm, stat, symlink, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { dirname, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { runInNewContext } from 'node:vm';
import test from 'node:test';
import { buildSite } from '../scripts/build.mjs';
import { createPwaAssets } from '../scripts/pwa.mjs';

const template = fileURLToPath(new URL('../', import.meta.url));
const terminal = 'printf \'<hello> & 실습\\n\'\nprintf "%s\\n" "$COURSE"  \n';
const prompt = '현재 폴더의 코드를 설명하세요.\n\n<tag> & "$COURSE"를 그대로 유지하세요.  \n';
const manifest = () => ({
  id: 'reader-regression', title: '독립 실습 교재', subtitle: '로컬에서 읽는 작은 과정', language: 'ko',
  coreChapterCount: 2, bufferMinutes: 5, targetMinutes: 20,
  chapters: [
    { id: '00', slug: '00-start', title: '읽기 시작', day: 1, minutes: 5 },
    { id: '01', slug: '01-tools', title: '도구 준비', day: 1, minutes: 10 },
    { id: '02', slug: '02-extra', title: '선택 실습', day: 2, minutes: 7 },
  ],
  references: [{ slug: 'commands', title: '명령어 참고' }],
});
const documents = {
  'chapters/00-start.md': `# 00 · 읽기 시작

[다음 장](01-tools.md?from=start&mode=local#설치-확인)
[참고](../reference/commands.md#명령어)

## 학습 목표

- [x] 준비 확인
- [ ] 결과 확인

| 도구 | 용도 |
| --- | --- |
| 터미널 | 실습 |

\`\`\`shell
${terminal}\`\`\`

본문 각주[^note]와 [현재 절](#학습-목표).

[^note]: 독립 교재의 각주입니다.
`,
  'chapters/01-tools.md': `# 01 · 도구 준비

## 설치 확인

[첫 장](00-start.md#%ED%95%99%EC%8A%B5-%EB%AA%A9%ED%91%9C)
[선택 장](02-extra.html#추가-확인)
[저장소 참고](../../README.md)

## 설치 확인

[중복 제목](#설치-확인-1)
`,
  'chapters/02-extra.md': '# 02 · 선택 실습\n\n## 추가 확인\n\n선택한 사람만 진행합니다.\n',
  'reference/commands.md': '# 명령어 참고\n\n## 명령어\n\n[도구로](../chapters/01-tools.md#설치-확인)\n',
};

async function fixture(t, course = manifest()) {
  const root = await mkdtemp(join(tmpdir(), 'workshop-reader-'));
  t.after(() => rm(root, { recursive: true, force: true }));
  const source = join(root, 'course');
  const coursePath = join(source, 'course.json');
  const outputDir = join(root, 'site');
  await mkdir(source);
  await cp(join(template, 'assets'), join(source, 'assets'), { recursive: true });
  await writeFile(coursePath, JSON.stringify(course));
  for (const [name, content] of Object.entries(documents)) {
    await mkdir(dirname(join(source, name)), { recursive: true });
    await writeFile(join(source, name), content);
  }
  return { root, source, course, coursePath, outputDir };
}
const read = (directory, file) => readFile(join(directory, file), 'utf8');
const decode = value => value.replace(/&(#x[\da-f]+|#\d+|amp|lt|gt|quot|apos);/gi, (_, name) =>
  name.startsWith('#') ? String.fromCodePoint(parseInt(name.slice(name[1] === 'x' ? 2 : 1), name[1] === 'x' ? 16 : 10))
    : ({ amp: '&', lt: '<', gt: '>', quot: '"', apos: "'" })[name]);
const attributes = html => [...html.matchAll(/<[a-z][^>]*>/gi)]
  .flatMap(([tag]) => [...tag.matchAll(/\s(id|href|src|aria-describedby)="([^"]*)"/g)]
    .map(([, name, value]) => ({ name, value: decode(value) })));

async function assertClosedSite(directory, pages) {
  const parsed = new Map(await Promise.all(pages.map(async page => [page, attributes(await read(directory, page))])));
  const ids = new Map();
  for (const [page, attrs] of parsed) {
    const values = attrs.filter(a => a.name === 'id').map(a => a.value);
    assert.equal(new Set(values).size, values.length, `${page}: duplicate IDs`);
    ids.set(page, new Set(values));
  }
  for (const [page, attrs] of parsed) {
    for (const { name, value } of attrs) {
      if (name === 'id') continue;
      if (name === 'aria-describedby') {
        for (const id of value.split(/\s+/)) assert.ok(ids.get(page).has(id), `${page}: missing description ${id}`);
        continue;
      }
      if (/^(https?:|mailto:)/.test(value)) continue;
      const url = new URL(value, pathToFileURL(join(directory, page)));
      const target = fileURLToPath(url);
      assert.ok(target.startsWith(`${resolve(directory)}${sep}`), `${page}: escaping link ${value}`);
      assert.ok((await stat(target)).isFile(), `${page}: missing target ${value}`);
      if (url.hash && target.endsWith('.html')) {
        const key = relative(directory, target).split(sep).join('/');
        assert.ok(ids.get(key)?.has(decodeURIComponent(url.hash.slice(1))), `${page}: unresolved anchor ${value}`);
      }
    }
  }
}

async function fingerprint(directory, prefix = '') {
  const result = {};
  for (const entry of (await readdir(join(directory, prefix), { withFileTypes: true })).sort((a, b) => a.name.localeCompare(b.name))) {
    const path = join(prefix, entry.name);
    if (entry.isDirectory()) Object.assign(result, await fingerprint(directory, path));
    else result[path] = createHash('sha256').update(await readFile(join(directory, path))).digest('hex');
  }
  return result;
}

test('builds a portable, owned site with rewritten links, real anchors and course-local assets', async t => {
  const f = await fixture(t);
  await writeFile(join(f.source, 'assets/reader.js'), `${await read(f.source, 'assets/reader.js')}\n// course-local asset\n`);
  await writeFile(join(f.source, 'chapters/unlisted.md'), '# Unpublished notes');
  await writeFile(join(f.source, '.env'), 'FIXTURE_ONLY=not-public\n');
  const result = await buildSite(f);
  const pages = ['index.html', 'chapters/00-start.html', 'chapters/01-tools.html', 'chapters/02-extra.html', 'reference/commands.html'];
  assert.deepEqual(result.pages, pages);
  const marker = JSON.parse(await read(f.outputDir, '.workshop-site.json'));
  assert.equal(marker.generator, 'my-workshop/v1');
  assert.equal(marker.id, 'reader-regression');
  assert.equal(marker.title, '독립 실습 교재');
  assert.deepEqual(marker.pages, pages);
  assert.deepEqual([...marker.files].sort(), Object.keys(await fingerprint(f.outputDir))
    .filter(file => file !== '.workshop-site.json').map(file => file.split(sep).join('/')).sort());
  await assertClosedSite(f.outputDir, pages);
  const first = await read(f.outputDir, pages[1]);
  const tools = await read(f.outputDir, pages[2]);
  assert.match(decode(first), /href="01-tools.html\?from=start&mode=local#heading-설치-확인"/);
  assert.match(first, /href="\.\.\/reference\/commands.html#heading-명령어"/);
  assert.match(tools, /href="00-start.html#heading-학습-목표"/);
  assert.match(tools, /href="02-extra.html#heading-추가-확인"/);
  assert.match(tools, /id="heading-설치-확인-1"/);
  assert.match(tools, /href="#heading-설치-확인-1"/);
  assert.match(await read(f.outputDir, pages[4]), /href="\.\.\/chapters\/01-tools.html#heading-설치-확인"/);
  assert.equal((first.match(/<h1\b/g) ?? []).length, 1);
  assert.match(first, /<table>/);
  assert.match(first, /type="checkbox"[^>]*disabled/);
  assert.match(first, /data-footnote-ref/);
  assert.match(tools, /source-reference/);
  assert.doesNotMatch(tools, /href="[^"]*README\.md/);
  assert.match(await read(f.outputDir, 'index.html'), /My Workshop/);
  assert.doesNotMatch(await read(f.outputDir, 'index.html'), /id="architecture"/);
  for (const name of ['reader.js', 'fonts/NanumSquareR.woff', 'fonts/OFL-NanumSquare.txt']) {
    assert.deepEqual(await readFile(join(f.outputDir, 'assets', name)), await readFile(join(f.source, 'assets', name)));
  }
  for (const name of ['.env', 'chapters/unlisted.html']) {
    await assert.rejects(stat(join(f.outputDir, name)), { code: 'ENOENT' });
  }
});

test('only core lessons contribute to the budget, progress and automatic next chapter', async t => {
  const f = await fixture(t);
  await buildSite(f);
  const overview = await read(f.outputDir, 'index.html');
  assert.match(overview, /20분 과정/);
  assert.match(overview, /실습 15분 \+ 여유 5분/);
  assert.match(overview, /본 실습 2개 장/);
  assert.match(overview, /data-reading-progress max="2"/);
  assert.equal((overview.match(/data-core-chapter="true"/g) ?? []).length, 2);
  assert.equal((overview.match(/data-core-chapter="false"/g) ?? []).length, 1);
  const first = await read(f.outputDir, 'chapters/00-start.html');
  const lastCore = await read(f.outputDir, 'chapters/01-tools.html');
  assert.match(first, /rel="next"[^>]*href="01-tools.html"/);
  assert.match(lastCore, /href="01-tools.html"[^>]*aria-current="page"/);
  assert.match(lastCore, /rel="prev"[^>]*href="00-start.html"/);
  assert.match(lastCore, /class="pagination-link next"[^>]*href="\.\.\/index.html"/);
  assert.doesNotMatch(lastCore, /rel="next"/);
  assert.match(await read(f.outputDir, 'chapters/02-extra.html'), /심화 선택[\s\S]*별도 일정/);
});

test('custom branding, diagram and terminal labels preserve exact terminal and prompt inputs', async t => {
  const f = await fixture(t, {
    ...manifest(), brand: 'Lab & <Team>', terminalLabel: 'Project terminal <local>',
    diagram: { asset: 'architecture.svg', title: 'Local <flow>', caption: 'Read & verify' },
    includePromptCards: true,
  });
  await writeFile(join(f.source, 'assets/architecture.svg'),
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><path d="M0 0h16v16H0z"/></svg>\n');
  await mkdir(join(f.source, 'prompts'));
  const card = `# Teaching notes\n\nThese notes are not assistant input.\n\n\`\`\`text\n${prompt}\`\`\`\n`;
  for (const chapter of f.course.chapters) await writeFile(join(f.source, `prompts/${chapter.slug}.md`), card);
  await buildSite(f);
  const html = await read(f.outputDir, 'chapters/00-start.html');
  const overview = await read(f.outputDir, 'index.html');
  assert.match(html, /Lab &amp; &lt;Team&gt;/);
  assert.match(html, /data-code-kind="terminal"/);
  assert.match(html, /Project terminal &#x3C;local>|Project terminal &lt;local&gt;/);
  assert.equal(decode(html.match(/<code[^>]*class="language-shell"[^>]*>([\s\S]*?)<\/code>/)?.[1] ?? ''), terminal);
  assert.equal(decode(html.match(/<code[^>]*class="language-ai-prompt"[^>]*>([\s\S]*?)<\/code>/)?.[1] ?? ''), prompt);
  for (const tool of ['codex', 'kiro', 'claude']) assert.match(html, new RegExp(`data-prompt-tool="${tool}"`));
  assert.match(html, /data-copy-code="code-\d+"/);
  assert.match(html, /href="\.\.\/prompts\/00-start.md"[^>]*download="00-start.md"/);
  assert.equal(await read(f.outputDir, 'prompts/00-start.md'), card);
  assert.match(overview, /src="assets\/architecture.svg"[^>]*alt="Local &lt;flow&gt;"/);
  assert.match(overview, /<figcaption>Read &amp; verify<\/figcaption>/);
  await assertClosedSite(f.outputDir, ['index.html', 'chapters/00-start.html', 'chapters/01-tools.html', 'chapters/02-extra.html', 'reference/commands.html']);
});

test('an owned rebuild is deterministic and removes obsolete generated pages without erasing unrelated files', async t => {
  const f = await fixture(t);
  await buildSite(f);
  const before = await fingerprint(f.outputDir);
  await buildSite(f);
  assert.deepEqual(await fingerprint(f.outputDir), before);
  await writeFile(join(f.outputDir, 'keep.txt'), 'publication note');
  f.course.references.push({ slug: 'extra', title: 'Extra reference' });
  await writeFile(join(f.source, 'reference/extra.md'), '# Extra reference\n');
  await writeFile(f.coursePath, JSON.stringify(f.course));
  await buildSite(f);
  assert.ok((await stat(join(f.outputDir, 'reference/extra.html'))).isFile());
  f.course.references.pop();
  await writeFile(f.coursePath, JSON.stringify(f.course));
  await buildSite(f);
  await assert.rejects(stat(join(f.outputDir, 'reference/extra.html')), { code: 'ENOENT' });
  assert.equal(await read(f.outputDir, 'keep.txt'), 'publication note');
});

test('invalid documents, links and time budgets leave the entire previous build intact', async t => {
  const cases = [
    ['missing documents', async f => {
      await rm(join(f.source, 'chapters/01-tools.md'));
      await rm(join(f.source, 'reference/commands.md'));
    }, /Missing workshop documents:[\s\S]*chapters\/01-tools.md[\s\S]*reference\/commands.md/],
    ['incorrect time sum', async f => {
      f.course.targetMinutes = 21;
      await writeFile(f.coursePath, JSON.stringify(f.course));
    }, /core lessons and buffer.*targetMinutes/],
    ['unlisted chapter link', f => writeFile(join(f.source, 'chapters/02-extra.md'), `${documents['chapters/02-extra.md']}\n[Missing](03-missing.md)\n`), /Invalid course link.*02-extra.md/],
    ['missing heading', f => writeFile(join(f.source, 'chapters/02-extra.md'), `${documents['chapters/02-extra.md']}\n[Missing](01-tools.md#absent)\n`), /Unknown heading.*02-extra.md.*absent/],
  ];
  for (const [name, change, error] of cases) await t.test(name, async sub => {
    const f = await fixture(sub);
    await buildSite(f);
    const before = await fingerprint(f.outputDir);
    await change(f);
    await assert.rejects(buildSite(f), error);
    assert.deepEqual(await fingerprint(f.outputDir), before);
  });
});

test('unsafe manifests and private or absolute links fail before publishing anything', async t => {
  const cases = [
    ['missing course ID', c => { delete c.id; }],
    ['uppercase course ID', c => { c.id = 'Reader-Course'; }],
    ['path traversal slug', c => { c.chapters[0].slug = '../../outside'; }],
    ['duplicate route', c => { c.chapters[1].slug = '00-start'; }],
    ['zero optional duration', c => { c.chapters[2].minutes = 0; }],
    ['misplaced core lesson', c => { c.chapters[1].day = 2; }],
    ['unsafe diagram', c => { c.diagram = { asset: '../outside.svg', title: 'Outside', caption: 'Outside' }; }],
  ];
  for (const [name, change] of cases) await t.test(name, async sub => {
    const course = manifest();
    change(course);
    const f = await fixture(sub, course);
    await assert.rejects(buildSite(f), /Invalid course manifest/);
    await assert.rejects(stat(f.outputDir), { code: 'ENOENT' });
  });
  for (const href of ['../../.env', '../%252elocal/secret.txt', 'file:///private.txt', '/outside.html']) {
    await t.test(href, async sub => {
      const f = await fixture(sub);
      await writeFile(join(f.source, 'chapters/02-extra.md'), `${documents['chapters/02-extra.md']}\n[Unsafe](${href})\n`);
      await assert.rejects(buildSite(f), /unsafe|private/i);
      await assert.rejects(stat(f.outputDir), { code: 'ENOENT' });
    });
  }
});

test('output ownership and source boundaries prevent adopting or erasing other directories', async t => {
  const f = await fixture(t);
  const before = await fingerprint(f.source);
  for (const outputDir of [f.root, f.source, join(f.source, 'chapters/site'), join(f.source, 'assets/site')]) {
    await assert.rejects(buildSite({ ...f, outputDir }), /output.*source|source.*output/i);
  }
  assert.deepEqual(await fingerprint(f.source), before);
  await mkdir(f.outputDir);
  await writeFile(join(f.outputDir, 'keep.txt'), 'unrelated output');
  for (const marker of [null, { generator: 'another-tool/v1' }]) {
    if (marker) await writeFile(join(f.outputDir, '.workshop-site.json'), JSON.stringify(marker));
    const outputBefore = await fingerprint(f.outputDir);
    await assert.rejects(buildSite(f), /not an owned workshop site/i);
    assert.deepEqual(await fingerprint(f.outputDir), outputBefore);
  }
});

test('source, asset, output and ownership-marker symlinks cannot redirect a build', async t => {
  for (const kind of ['document', 'asset', 'output', 'output ancestor', 'marker']) await t.test(kind, async sub => {
    const f = await fixture(sub);
    const outside = join(f.root, 'outside');
    await mkdir(outside);
    await buildSite({ ...f, outputDir: outside });
    await writeFile(join(outside, 'keep.txt'), 'untouched');
    await writeFile(join(outside, 'private.md'), '# Private\n');
    const before = await fingerprint(outside);
    let target = join(outside, 'private.md');
    let link = join(f.source, 'assets/linked.txt');
    let type = 'file';
    if (kind === 'document') {
      link = join(f.source, 'chapters/02-extra.md');
      await rm(link);
    } else if (kind === 'output' || kind === 'output ancestor') {
      target = outside;
      link = f.outputDir;
      type = 'dir';
      if (kind === 'output ancestor') f.outputDir = join(link, 'new-site');
    } else if (kind === 'marker') {
      await mkdir(f.outputDir);
      link = join(f.outputDir, '.workshop-site.json');
      target = join(outside, '.workshop-site.json');
    }
    try { await symlink(target, link, type); } catch (error) {
      if (['EPERM', 'EACCES', 'ENOTSUP'].includes(error.code)) return sub.skip('Symbolic links unavailable in this environment');
      throw error;
    }
    await assert.rejects(buildSite(f), /symbolic link|not an owned workshop site/i);
    assert.deepEqual(await fingerprint(outside), before);
  });
});

function pwaFixture() {
  return {
    course: { ...manifest(), brand: 'Reader' },
    pages: new Map([['index.html', 'Overview'], ['chapters/00-start.html', 'First lesson']]),
    assets: new Map([
      ['assets/icons/workshop-192.png', Buffer.from('small icon')],
      ['assets/icons/workshop-512.png', Buffer.from('large icon')],
      ['assets/reader.js', Buffer.from('reader code')],
      ['prompts/00-start.md', Buffer.from('prompt')],
      ['downloads/handbook.zip', Buffer.from('not a reader asset')],
      ['assets/maps/tile.png', Buffer.from('map data')],
      ['assets/.private.txt', Buffer.from('hidden data')],
    ]),
  };
}

test('PWA revisions change with published pages and assets, but not excluded downloads', () => {
  const f = pwaFixture();
  const worker = input => createPwaAssets(input).get('sw.js').toString();
  const original = worker(f);
  assert.equal(worker(f), original);
  for (const [collection, path, content] of [
    ['pages', 'chapters/00-start.html', 'Revised lesson'],
    ['pages', 'chapters/01-new.html', 'New lesson'],
    ['assets', 'assets/reader.js', Buffer.from('fixed reader')],
    ['assets', 'prompts/00-start.md', Buffer.from('revised prompt')],
  ]) {
    const changed = { ...f, [collection]: new Map(f[collection]).set(path, content) };
    assert.notEqual(worker(changed), original, `${path} must create a new cache revision`);
  }
  const excluded = { ...f, assets: new Map(f.assets).set('downloads/handbook.zip', Buffer.from('new archive')) };
  assert.equal(worker(excluded), original);
  const webmanifest = JSON.parse(createPwaAssets(f).get('manifest.webmanifest'));
  assert.equal(webmanifest.scope, './');
  assert.equal(webmanifest.start_url, './');
  assert.equal(webmanifest.name, '독립 실습 교재');
  assert.equal(Object.hasOwn(webmanifest, 'id'), false, 'A root-relative app ID would collide across mounts');
});

test('the generated worker handles only listed, in-scope GETs and normalizes navigation queries', async () => {
  const f = pwaFixture();
  const scope = 'https://reader.example/workshop-a/';
  const listeners = new Map();
  // CacheStorage and the network are browser boundaries; execute the actual generated worker.
  const cached = new Map([['index.html', 'Overview'], ['chapters/00-start.html', 'First lesson']]);
  runInNewContext(createPwaAssets(f).get('sw.js').toString(), {
    URL, Request, Response,
    self: { registration: { scope }, addEventListener: (name, listener) => listeners.set(name, listener) },
    caches: { open: async () => ({ match: async url => {
      const content = cached.get(url.startsWith(scope) ? url.slice(scope.length) : '');
      return content === undefined ? undefined : new Response(content);
    } }) },
    fetch: async () => { throw new Error('offline'); },
  });
  const dispatch = (url, options) => {
    let response;
    listeners.get('fetch')({ request: new Request(new URL(url, scope), options), respondWith: value => { response = value; } });
    return response;
  };
  assert.equal(await (await dispatch('./?from=home')).text(), 'Overview');
  assert.equal(await (await dispatch('chapters/00-start.html?edition=2#heading')).text(), 'First lesson');
  for (const path of [
    '../workshop-b/index.html', '../workshop-a-other/index.html', '/index.html',
    'https://other.example/workshop-a/index.html', 'chapters/missing.html',
    'chapters%2F00-start.html', 'api/config', 'downloads/handbook.zip', 'assets/maps/tile.png', 'assets/.private.txt',
  ]) assert.equal(dispatch(path), undefined, `${path} must fall through`);
  assert.equal(dispatch('index.html', { method: 'POST' }), undefined);
  assert.equal(dispatch('index.html', { headers: { Range: 'bytes=0-9' } }), undefined);
  cached.clear();
  const unavailable = await dispatch('chapters/00-start.html');
  assert.equal(unavailable.status, 503);
  assert.match(unavailable.headers.get('content-type'), /text\/plain/);
});
