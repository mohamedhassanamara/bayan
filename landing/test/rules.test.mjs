// Rules against the emulator, over the same REST calls the page and app make.
// Run: npm test   (needs Java 21)
import assert from 'node:assert/strict';
import test from 'node:test';
import { commitBody, newReference, reportId } from '../src/report-core.mjs';

const host = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8085', P = 'demo-bayan';
const root = `http://${host}/v1/projects/${P}/databases/(default)/documents`;
const base = () => ({ ref: newReference(), lang: 'en', content: 1, text: `Something is wrong ${Math.random()}`, surah: 114, ayah: 4, field: 'meaning', part: 'word:1' });
const post = async (b, headers = {}) => (await fetch(`${root}:commit`, { method: 'POST', headers: { 'Content-Type': 'application/json', ...headers }, body: JSON.stringify(b) })).status;
const send = async (r) => post(await commitBody(P, r));
const edited = async (r, f) => { const b = await commitBody(P, r); f(b.writes[0]); return post(b); };

test('valid reports are stored', async () => {
  assert.equal(await send(base()), 200);
  assert.equal(await send({ ref: newReference(), lang: 'ar', content: 0, text: 'التطبيق توقف عند فتح الدرس ' + Math.random() }), 200);
  for (const [field, part] of [['benefits', 'benefit:2'], ['surah', 'goals'], ['surah', 'virtues']]) assert.equal(await send({ ...base(), field, part, work: 'surah-info@dbbfa775', sum: '0123456789abcdef' }), 200);
  for (const field of ['text', 'tajweed', 'words']) assert.equal(await send({ ...base(), field, part: 'word:2' }), 200);
  assert.equal(await send({ ...base(), text: 'x'.repeat(1990) + Math.random().toString().slice(2, 10), fix: 'f'.repeat(1000), source: 's'.repeat(500), contact: 'c'.repeat(200) }), 200);
  assert.equal(await send({ ...base(), surah: 2, ayah: 286 }), 200);
});

test('the same report is stored once', async () => {
  const r = base();
  assert.equal(await send(r), 200);
  assert.equal(await send({ ...r, ref: newReference(), text: `  ${r.text.toUpperCase()} ` }), 409);
});

test('invalid reports are refused', async () => {
  const cases = {
    'too short': { text: 'hi' }, 'too long': { text: 'x'.repeat(2001) }, 'long fix': { fix: 'x'.repeat(1001) }, 'long source': { source: 'x'.repeat(501) }, 'long contact': { contact: 'x'.repeat(201) },
    'no such surah': { surah: 115 }, 'no such ayah': { ayah: 7 }, 'ayah 0': { ayah: 0 }, 'unknown field': { field: 'everything' }, 'odd part': { part: '<script>' }, 'part with more': { part: 'goals; drop' }, 'odd work': { work: 'a b' }, 'odd checksum': { sum: 'xyz' }, 'bad language': { lang: 'xx' }, 'bad reference': { ref: 'hello' }, 'huge version': { content: 1e9 },
  };
  for (const [name, c] of Object.entries(cases)) assert.equal(await send({ ...base(), ...c }), 403, name);
  assert.equal(await edited(base(), (w) => { w.update.fields.admin = { booleanValue: true }; }), 403, 'extra field');
  assert.equal(await edited(base(), (w) => { delete w.updateTransforms; w.update.fields.at = { timestampValue: '2020-01-01T00:00:00Z' }; }), 403, 'own time');
  assert.equal(await edited(base(), (w) => { delete w.updateTransforms; }), 403, 'no time');
  assert.equal(await edited(base(), (w) => { delete w.update.fields.surah; }), 403, 'no surah');
  assert.equal(await edited(base(), (w) => { w.update.fields.kind = { stringValue: 'app' }; }), 403, 'app report with an ayah');
  assert.equal(await edited(base(), (w) => { w.update.name = w.update.name.replace(/[0-9a-f]{40}$/, 'mine'); }), 403, 'own id');
  assert.equal(await edited(base(), (w) => { w.update.name = w.update.name.replace('/reports/', '/users/'); }), 403, 'other collection');
});

test('nobody can read, list, change or delete', async () => {
  const r = base(), id = await reportId(r);
  assert.equal(await send(r), 200);
  assert.equal((await fetch(`${root}/reports/${id}`)).status, 403);
  assert.equal((await fetch(`${root}/reports`)).status, 403);
  assert.equal((await fetch(`${root}:runQuery`, { method: 'POST', body: JSON.stringify({ structuredQuery: { from: [{ collectionId: 'reports' }] } }) })).status, 403);
  assert.equal((await fetch(`${root}/reports/${id}`, { method: 'DELETE' })).status, 403);
  assert.equal(await edited({ ...r, fix: 'changed' }, (w) => { delete w.currentDocument; }), 403);
  // the owner's tool can
  assert.equal((await fetch(`${root}/reports/${id}`, { headers: { Authorization: 'Bearer owner' } })).status, 200);
});

test('the id matches the app', async () => {
  assert.equal(await reportId({ surah: 114, ayah: 4, field: 'meaning', part: 'word:1', text: 'Wrong word' }), '53f5bf8f46054402ab59212a6806e483b20a1586');
});
