// Builds dist/ from the app's own bundled data, so the site shows exactly what the app shows.
import { createHash } from 'node:crypto';
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { gzipSync } from 'node:zlib';
import { strings } from './src/strings.mjs';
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

rmSync(out, { recursive: true, force: true });
cpSync(new URL('./public/', import.meta.url), out, { recursive: true });
quran.forEach((s, i) => write(`data/${String(s.n).padStart(3, '0')}.json`, JSON.stringify({ v: s.ayahs, t: en[i], w: s.ayahs.map(words) })));
write('data/index.json', JSON.stringify(quran.map((s) => [s.n, s.ar, s.tr, s.ayahs.length])));
for (const f of ['style.css', 'grove.mjs', 'page.mjs', 'report.mjs', 'report-core.mjs']) cpSync(new URL(`./src/${f}`, import.meta.url), new URL(f, out));
cpSync(new URL('../assets/icon.png', import.meta.url), new URL('icon.png', out));

// The file's own hash in its address: a new picture is seen at once, an old one stays cached.
const stamp = (html) => html.replace(/\/media\/([a-z0-9-]+\.(?:webp|mp4))/g, (all, f) => existsSync(new URL(`./public/media/${f}`, import.meta.url))
  ? `${all}?v=${createHash('sha256').update(readFileSync(new URL(`./public/media/${f}`, import.meta.url))).digest('hex').slice(0, 8)}` : all);
// The dhikr on the page comes from the app's data with its reference, like everything else.
const books = { bukhari: { en: 'Sahih al-Bukhari', ar: 'صحيح البخاري' } }, first = read('../assets/duas/duas.json').beads.find((b) => b.id === 'subhan');
const bead = { ...first, source: books[first.book] };
const published = read('../assets/published/sources.json');
// The texts as one pack, so a corrected edition reaches phones without a new app version.
// The app takes it only when its version is newer and its checksum fits (lib/services/content_pack.dart).
const texts = new URL('../assets/published/', import.meta.url);
const files = Object.fromEntries(readdirSync(texts, { recursive: true }).filter((f) => f.endsWith('.json')).sort().map((f) => [f, JSON.parse(readFileSync(new URL(f, texts)))]));
const pack = gzipSync(JSON.stringify({ schema_version: published.schema_version, files }), { level: 9 }), packFile = `texts-${published.version}.json.gz`;
write(`content/${packFile}`, pack);
write('content/texts.json', JSON.stringify({ schema_version: published.schema_version, version: published.version, file: packFile, sha256: createHash('sha256').update(pack).digest('hex') }));
const info = {
  config, bead, version: published.version, published: published.sources, credits: read('../assets/credits.json'),
  media: (f) => existsSync(new URL(`./public/media/${f}`, import.meta.url)),
};
for (const lang of ['en', 'ar']) {
  const t = strings[lang], base = lang === 'ar' ? 'ar/' : '';
  write(`${base}index.html`, inFolder(stamp(page(lang, t, info, 'home'))));
  write(`${base}sources.html`, inFolder(page(lang, t, info, 'sources')));
  write(`${base}report.html`, inFolder(page(lang, t, info, 'report')));
}
write('404.html', inFolder(page('en', strings.en, info, 'missing')));
write('robots.txt', `User-agent: *\nAllow: /\nSitemap: ${config.site}/sitemap.xml\n`);
write('sitemap.xml', `<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">${['', '/ar', '/sources', '/ar/sources', '/report', '/ar/report'].map((p) => `<url><loc>${config.site}${p}</loc></url>`).join('')}</urlset>`);
console.log(`dist/ ready: texts version ${info.version}`);
