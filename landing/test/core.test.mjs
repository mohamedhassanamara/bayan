// The pages as built: words rejoin to the text, both languages say the same things, nothing secret or missing.
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import test from 'node:test';
import { createHash } from 'node:crypto';
import { gunzipSync } from 'node:zlib';
import { execFileSync } from 'node:child_process';
import { LIMITS, newReference, problem } from '../src/report-core.mjs';
import { strings } from '../src/strings.mjs';

const root = new URL('../', import.meta.url);
execFileSync('node', ['build.mjs'], { cwd: root });
const dist = (p) => new URL(`dist/${p}`, root), read = (p) => readFileSync(dist(p), 'utf8');

test('Quran text on the site is the app text, and words are cut from it', () => {
  const q = JSON.parse(readFileSync(new URL('../assets/quran/quran.json', root))).surahs;
  let n = 0;
  for (const s of q) {
    const d = JSON.parse(read(`data/${String(s.n).padStart(3, '0')}.json`));
    assert.deepEqual(d.v, s.ayahs);
    d.w.forEach((w, i) => { let at = 0; for (const x of w) { at = s.ayahs[i].indexOf(x, at); assert.ok(at >= 0, `${s.n}:${i + 1}`); at += x.length; } n++; });
    assert.deepEqual(Object.keys(d), ['v', 't', 'w']);
  }
  assert.equal(n, 6236);
});
test('both languages have every string, and only normal digits', () => {
  const keys = (o, p = '') => Object.entries(o).flatMap(([k, v]) => (v && typeof v === 'object' ? keys(v, `${p}${k}.`) : [p + k]));
  assert.deepEqual(keys(strings.ar), keys(strings.en));
  assert.ok(!/[٠-٩۰-۹]/.test(JSON.stringify(strings.ar)));
});
test('every local link and file exists', () => {
  for (const p of ['index.html', 'report.html', 'sources.html', 'ar/index.html', 'ar/report.html', 'ar/sources.html', '404.html']) {
    for (const [, u] of read(p).matchAll(/(?:src|href|poster)="(\/[^"#?]*)/g)) assert.ok([u, `${u}.html`, `${u}/index.html`].some((x) => existsSync(dist(x.slice(1) || 'index.html'))), `${p}: ${u}`);
  }
});
test('every picture is used, and the pages have no broken placeholders', () => {
  const pages = ['index.html', 'ar/index.html'].map(read).join('');
  for (const f of readdirSync(dist('media/'))) assert.ok(pages.includes(`/media/${f}`), f);
  assert.ok(!/undefined|NaN|\[object/.test(pages.replace(/<script type="application\/json".*?<\/script>/gs, '')));
});
test('no secrets', () => {
  for (const f of readdirSync(dist(''), { recursive: true })) if (/\.(html|m?js|json|css)$/.test(f)) assert.ok(!/BEGIN PRIVATE KEY|client_secret|APINEX|QF_PRO/i.test(read(f)), f);
});
test('the text pack is the app\'s own texts, whole and unchanged', () => {
  const m = JSON.parse(read('content/texts.json')), raw = readFileSync(dist(`content/${m.file}`));
  assert.equal(createHash('sha256').update(raw).digest('hex'), m.sha256);
  assert.ok(raw.length < 12 * 1024 * 1024);
  const { schema_version, files } = JSON.parse(gunzipSync(raw)), ids = files['sources.json'].sources.map((s) => s.id);
  assert.deepEqual([schema_version, m.schema_version, m.version], [2, 2, files['sources.json'].version]);
  assert.equal(Object.keys(files).length, 4 * 114 + 4);
  for (const [f, j] of Object.entries(files)) {
    assert.deepEqual(j, JSON.parse(readFileSync(new URL(`../assets/published/${f}`, root))));
    if (f !== 'sources.json') assert.ok(ids.includes(j.source) && /^[a-z-]+(\/\d{3})?\.json$/.test(f), f);
  }
  for (const w of files['sources.json'].works) assert.equal(createHash('sha256').update(readFileSync(dist(`content/${w.file}`))).digest('hex'), w.sha256);
});
test('phones with the old app get a pack without a single card', () => {
  const m = JSON.parse(read('content/manifest.json')), raw = readFileSync(dist(`content/${m.file}`));
  assert.equal(m.schema_version, 1);
  assert.equal(createHash('sha256').update(raw).digest('hex'), m.sha256);
  const old = JSON.stringify(JSON.parse(gunzipSync(raw)));
  assert.ok(!/understand|scenario|reflect|lesson_/i.test(old), old.slice(0, 300));
});
test('the sources page credits every work with publisher and licence', () => {
  const j = (p) => JSON.parse(readFileSync(new URL(p, root))), all = [...j('../assets/published/sources.json').sources, ...j('../assets/credits.json')];
  for (const [f, lang] of [['sources.html', 'en'], ['ar/sources.html', 'ar']]) {
    const html = read(f);
    for (const s of all) for (const x of [s.work[lang], s.publisher[lang], s.licence_url, s.url]) assert.ok(html.includes(x), `${f}: ${x}`);
  }
});
test('limits', () => {
  assert.equal(problem({ text: ' ab ' }), 'short');
  assert.equal(problem({ text: 'x'.repeat(LIMITS.text + 1) }), 'long');
  assert.equal(problem({ text: 'fine text' }), null);
  assert.match(newReference(), /^B-[2-9A-HJ-NP-Z]{6}$/);
});
