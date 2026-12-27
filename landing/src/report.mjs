import { FIELDS, commitBody, newReference, problem } from './report-core.mjs';

const form = document.querySelector('#report-form');
const T = JSON.parse(document.querySelector('#report-text').textContent);
const C = JSON.parse(document.querySelector('#report-config').textContent);
const ar = document.documentElement.lang === 'ar';
const $ = (s) => form.querySelector(s);
const el = (tag, props = {}, ...kids) => { const e = Object.assign(document.createElement(tag), props); e.append(...kids); return e; };
const json = (u) => fetch(new URL(u, import.meta.url)).then((r) => { if (!r.ok) throw Error(u); return r.json(); });
const strip = (s) => s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f\u064b-\u065f\u0670\u06d6-\u06ed\u0640'’-]/g, '').replace(/[\u0671أإآ]/g, 'ا').replace(/ى/g, 'ي').replace(/ة/g, 'ه').replace(/\s+/g, ' ').trim();

const st = { kind: 'content', surah: null, ayah: null, app: null, content: C.content, data: null };
let index;
const from = new URLSearchParams(location.search);

function radios(box, name, list, onPick) {
  box.replaceChildren(...list.map(([value, label, checked]) => {
    const i = el('input', { type: 'radio', name, value, checked: !!checked });
    i.addEventListener('change', () => onPick?.(value));
    return el('label', {}, i, el('span', { textContent: label }));
  }));
}

function fill(node, text) { // ⟦…⟧ marks Quran words taken from the text by index
  text.split(/[⟦⟧]/).forEach((t, i) => node.append(i % 2 ? el('span', { className: 'q', lang: 'ar', textContent: t }) : t));
  return node;
}

function surahs() {
  const raw = $('#find').value.trim(), m = raw.match(/^(\d+)\s*[:\s]\s*(\d+)$/), q = strip(raw);
  if (m && index[m[1] - 1]?.[3] >= +m[2] && +m[2] > 0) return choose(+m[1], +m[2]);
  const hit = index.filter((s) => !q || String(s[0]) === q || strip(s[1]).includes(q) || strip(s[2]).replace(/ /g, '').includes(q.replace(/ /g, '')));
  $('#list').replaceChildren(...(hit.length ? hit.map((s) => {
    const b = el('button', { type: 'button' }, el('span', { className: 'n', textContent: s[0] }), el('span', { className: 'grow', textContent: ar ? s[1] : s[2] }), el('span', { lang: ar ? 'en' : 'ar', textContent: ar ? s[2] : s[1] }));
    b.onclick = () => pickSurah(s[0]);
    return b;
  }) : [el('p', { textContent: T.none })]));
}

async function pickSurah(n) {
  st.surah = n; st.ayah = null;
  st.data = await json(`./data/${String(n).padStart(3, '0')}.json`);
  $('#find').value = '';
  $('#find-label').textContent = `${name(n)}: ${T.ayahOf.replace('{n}', st.data.v.length)}`;
  $('#back').hidden = false;
  ayahs();
  $('#find').focus();
}

function ayahs() {
  const q = strip($('#find').value);
  const hit = st.data.v.map((v, i) => [i + 1, v]).filter(([n, v]) => !q || String(n).startsWith(q) || strip(v).includes(q) || strip(st.data.t[n - 1]).includes(q));
  $('#list').replaceChildren(...(hit.length ? hit.map(([n, v]) => {
    const b = el('button', { type: 'button' }, el('span', { className: 'n', textContent: n }), el('span', { className: 'grow v', lang: 'ar', textContent: v }));
    b.onclick = () => choose(st.surah, n);
    return b;
  }) : [el('p', { textContent: T.none })]));
}

const name = (n) => (ar ? index[n - 1][1] : index[n - 1][2]);

async function choose(s, a, field, part) {
  if (st.surah !== s || !st.data) st.data = await json(`./data/${String(s).padStart(3, '0')}.json`);
  st.surah = s; st.ayah = a;
  const card = st.data.c[a];
  const box = $('#chosen');
  const change = el('button', { type: 'button', className: 'link', textContent: T.change, onclick: reopen });
  box.replaceChildren(
    el('header', {}, el('span', { textContent: `${name(s)} ${s}:${a}` }), change),
    el('p', { className: 'verse', lang: 'ar', textContent: st.data.v[a - 1] }),
    el('p', { className: 'tr', lang: 'en', dir: 'ltr', textContent: st.data.t[a - 1] }),
  );
  if (card) {
    const d = el('details', {}, el('summary', { textContent: T.showCard }));
    for (const k of Object.keys(T.parts)) if (card[k] && k !== 'vocab') d.append(fillItem(T.parts[k], card[k][ar ? 'ar' : 'en']));
    if (card.vocab) for (const v of card.vocab) d.append(fillItem(T.parts.vocab, v[ar ? 'ar' : 'en']));
    box.append(d);
  } else box.append(el('p', { className: 'fine', textContent: T.noCard }));
  $('#picker').hidden = true; box.hidden = false; $('#what').hidden = false;
  radios($('#fields'), 'field', FIELDS.map((f) => [f, T.fields[f], f === field]), showParts);
  if (field) showParts(field, part);
  sync();
}
const fillItem = (h, t) => el('div', { className: 'c-item' }, el('b', { textContent: h }), fill(el('p'), t));

function reopen() {
  st.surah = st.ayah = st.data = null;
  $('#chosen').hidden = $('#what').hidden = $('#part').hidden = true;
  $('#picker').hidden = false; $('#back').hidden = true;
  $('#find-label').textContent = T.chooseSurah;
  surahs(); sync(); $('#find').focus();
}

function showParts(field, part) {
  const box = $('#parts'), card = st.data.c[st.ayah];
  let list = [];
  const words = ['text', 'tajweed', 'words'].includes(field);
  if (words) list = st.data.w[st.ayah - 1].map((w, i) => [`word:${i}`, w]);
  else if (field === 'commentary' && card) list = Object.keys(T.parts).filter((k) => card[k]).map((k) => [k, T.parts[k]]);
  $('#part-title').textContent = words ? T.pickWord : T.pickPart;
  box.classList.toggle('words', words);
  radios(box, 'part', list.map(([v, l]) => [v, l, v === part]));
  if (words) box.querySelectorAll('span').forEach((s) => { s.lang = 'ar'; });
  $('#part').hidden = !list.length;
  sync();
}

function sync() {
  st.kind = form.kind.value;
  $('#about-ayah').hidden = st.kind === 'app';
  const ready = st.kind === 'app' || (st.ayah && form.querySelector('[name=field]:checked'));
  $('#write').hidden = !ready;
  form.text.placeholder = st.kind === 'app' ? T.appHint : T.hint;
}

let appCheck;
async function token() {
  if (!C.recaptchaKey) return null;
  const base = `https://www.gstatic.com/firebasejs/${C.firebaseJs}`;
  const [{ initializeApp }, ac] = await Promise.all([import(`${base}/firebase-app.js`), import(`${base}/firebase-app-check.js`)]);
  appCheck ??= ac.initializeAppCheck(initializeApp({ projectId: C.project, apiKey: C.apiKey, appId: C.appId }), { provider: new ac.ReCaptchaEnterpriseProvider(C.recaptchaKey), isTokenAutoRefreshEnabled: false });
  return (await ac.getToken(appCheck)).token;
}

const opened = Date.now();
form.addEventListener('submit', async (e) => {
  e.preventDefault();
  const say = (t) => { $('#error').textContent = t; $('#error').hidden = !t; };
  const r = {
    ref: newReference(), lang: document.documentElement.lang, content: st.content, app: st.app,
    text: form.text.value, fix: form.fix.value, source: form.source.value, contact: form.contact.value,
    ...(st.kind === 'content' && { surah: st.surah, ayah: st.ayah, field: form.querySelector('[name=field]:checked').value, part: form.querySelector('[name=part]:checked')?.value }),
  };
  const p = problem(r);
  if (p) { say(p === 'short' ? T.short : T.long); return form.text.focus(); }
  if (!C.project) return say(T.closed);
  const button = $('#send'); button.disabled = true; say('');
  try {
    // A filled hidden field or an instant send is a robot. It is told the same as everyone and nothing is sent.
    if (!form.website.value && Date.now() - opened > 3000) {
      const t = await token();
      const res = await fetch(`${C.endpoint}/v1/projects/${C.project}/databases/(default)/documents:commit${C.apiKey ? `?key=${C.apiKey}` : ''}`, {
        method: 'POST', headers: { 'Content-Type': 'application/json', ...(t && { 'X-Firebase-AppCheck': t }) }, body: JSON.stringify(await commitBody(C.project, r)),
      });
      if (res.status === 409) return say(T.already);
      if (!res.ok) throw Error(res.status);
    }
    const again = el('button', { type: 'button', className: 'btn', textContent: T.another, onclick: () => { location.href = location.pathname + (location.hash || ''); location.reload(); } });
    const done = el('div', { className: 'done', tabIndex: -1 }, el('h3', { textContent: T.thanks }), el('p', { textContent: T.number }), el('p', { className: 'ref', textContent: r.ref }), el('p', { className: 'lead', textContent: T.sent }), el('p', {}, again));
    form.replaceChildren(done); done.focus();
  } catch { say(T.failed); } finally { button.disabled = false; }
});

index = await json('./data/index.json');
form.hidden = false;
form.addEventListener('change', sync);
$('#find').addEventListener('input', () => (st.data ? ayahs() : surahs()));
$('#find').addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); $('#list button')?.click(); } });
$('#back').onclick = reopen;
surahs();
// Opened from the app: /report?s=114&a=4&field=commentary&part=theme&app=1.0.0&content=3
const s = +from.get('s'), a = +from.get('a');
if (from.get('app')) st.app = from.get('app').slice(0, 40);
if (/^\d{1,5}$/.test(from.get('content') ?? '')) st.content = +from.get('content');
if (from.get('kind') === 'app') { form.kind.value = 'app'; sync(); }
else if (index[s - 1] && a >= 1 && a <= index[s - 1][3]) await choose(s, a, FIELDS.includes(from.get('field')) ? from.get('field') : undefined, from.get('part'));
else sync();
