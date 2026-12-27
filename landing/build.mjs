// Builds dist/ from the app's own bundled data, so the site shows exactly what the app shows.
import { createHash } from 'node:crypto';
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { strings, parts } from './src/strings.mjs';
import { page } from './src/template.mjs';

const read = (p) => JSON.parse(readFileSync(new URL(p, import.meta.url)));
const out = new URL('./dist/', import.meta.url);
const write = (p, s) => { mkdirSync(new URL('.', new URL(p, out)), { recursive: true }); writeFileSync(new URL(p, out), s); };
const config = read('./config.json');
// SITE_URL wins over config.json. A site in a folder (GitHub Pages: /bayan) needs that folder before every address in the HTML.
if (process.env.SITE_URL) config.site = process.env.SITE_URL.replace(/\/+$/, '');
const folder = new URL(config.site).pathname.replace(/\/+$/, '');
const inFolder = (html) => html.replace(/ (href|src|poster)="\/(?!\/)/g, (_, k) => ` ${k}="${folder}/`);
if (process.argv.includes('--emulator')) Object.assign(config, { firebase: { project: 'demo-bayan', apiKey: '', appId: '', recaptchaKey: '' }, endpoint: 'http://127.0.0.1:8085' });

if (process.argv.includes('--emulator')) // same headers as production, plus the local database
  writeFileSync(new URL('./firebase.emulator.json', import.meta.url), readFileSync(new URL('./firebase.json', import.meta.url), 'utf8').replace("connect-src 'self'", "connect-src 'self' http://127.0.0.1:8085"));

const quran = read('../assets/quran/quran.json').surahs, en = read('../assets/quran/en.json');
// Same rule as lib/domain/quran/text.dart: a sign without a letter belongs to the word before it.
const letter = /[\u0621-\u063F\u0641-\u064A\u066E-\u06D3\u06FA-\u06FF]/;
export const words = (t) => t.split(' ').filter((w) => letter.test(w));
const quoted = (s) => s.replace(/\{\{ayah:(\d+):(\d+):(\d+)-(\d+)\}\}/g, (_, s, a, f, t) => `⟦${words(quran[s - 1].ayahs[a - 1]).slice(+f, +t + 1).join(' ')}⟧`);

const cards = {};
const load = (dir) => { for (const f of readdirSync(new URL(dir, import.meta.url), { withFileTypes: true })) {
  if (f.isDirectory()) load(`${dir}${f.name}/`);
  else if (f.name.endsWith('.json') && f.name !== 'version.json') { const d = read(dir + f.name); if (d.ayahs) Object.assign(cards[d.surah] ??= {}, d.ayahs); }
} };
load('../assets/commentary/');

rmSync(out, { recursive: true, force: true });
cpSync(new URL('./public/', import.meta.url), out, { recursive: true });
let total = 0;
quran.forEach((s, i) => {
  const c = Object.fromEntries(Object.entries(cards[s.n] ?? {}).map(([a, card]) => [a, Object.fromEntries(Object.entries(card).filter(([k]) => k !== 'sources').map(([k, v]) =>
    [k, Array.isArray(v) ? v.map(({ w, en, ar }) => ({ w, en: quoted(en), ar: quoted(ar) })) : { en: quoted(v.en), ar: quoted(v.ar) }]))]));
  total += Object.keys(c).length;
  write(`data/${String(s.n).padStart(3, '0')}.json`, JSON.stringify({ v: s.ayahs, t: en[i], w: s.ayahs.map(words), c }));
});
write('data/index.json', JSON.stringify(quran.map((s) => [s.n, s.ar, s.tr, s.ayahs.length])));
for (const f of ['style.css', 'grove.mjs', 'page.mjs', 'report.mjs', 'report-core.mjs']) cpSync(new URL(`./src/${f}`, import.meta.url), new URL(f, out));
cpSync(new URL('../assets/icon.png', import.meta.url), new URL('icon.png', out));

const sample = { verse: quran[113].ayahs[3], en: en[113][3], card: cards[114][4] };
const surahs = Object.entries(cards).filter(([s, c]) => Object.keys(c).length === quran[s - 1].ayahs.length).length;
// The file's own hash in its address: a new picture is seen at once, an old one stays cached.
const stamp = (html) => html.replace(/\/media\/([a-z0-9-]+\.(?:webp|mp4))/g, (all, f) => existsSync(new URL(`./public/media/${f}`, import.meta.url))
  ? `${all}?v=${createHash('sha256').update(readFileSync(new URL(`./public/media/${f}`, import.meta.url))).digest('hex').slice(0, 8)}` : all);
// The dhikr on the page comes from the app's data with its reference, like everything else.
const books = { bukhari: { en: 'Sahih al-Bukhari', ar: 'صحيح البخاري' } }, first = read('../assets/duas/duas.json').beads.find((b) => b.id === 'subhan');
const bead = { ...first, source: books[first.book] };
const info = {
  config, sample, bead, total, surahs, version: read('../assets/commentary/version.json').version,
  media: (f) => existsSync(new URL(`./public/media/${f}`, import.meta.url)),
};
for (const lang of ['en', 'ar']) {
  const t = { ...strings[lang], parts: parts[lang] }, base = lang === 'ar' ? 'ar/' : '';
  write(`${base}index.html`, inFolder(stamp(page(lang, t, info, 'home'))));
  write(`${base}report.html`, inFolder(page(lang, t, info, 'report')));
}
write('404.html', inFolder(page('en', strings.en && { ...strings.en, parts: parts.en }, info, 'missing')));
write('robots.txt', `User-agent: *\nAllow: /\nSitemap: ${config.site}/sitemap.xml\n`);
write('sitemap.xml', `<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">${['', '/ar', '/report', '/ar/report'].map((p) => `<url><loc>${config.site}${p}</loc></url>`).join('')}</urlset>`);
console.log(`dist/ ready: ${total} ayahs with commentary, ${surahs} complete surahs, content version ${info.version}`);
