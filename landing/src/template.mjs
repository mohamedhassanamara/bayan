const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const script = (o) => JSON.stringify(o).replace(/</g, '\\u003c');

export function page(lang, t, info, kind) {
  const { config, media } = info, ar = lang === 'ar', root = ar ? '/ar' : '/', to = ['report', 'sources'].includes(kind) ? `/${kind}` : '';
  const shot = (name, alt, eager) => `<div class="phone"><img src="/media/${name}-${lang}.webp" alt="${esc(alt)}" width="1206" height="2622"${eager ? ' fetchpriority="high"' : ' loading="lazy"'}></div>`;
  const get = (url, label, soon) => (url ? `<a class="btn" href="${esc(url)}">${label}</a>` : `<span class="soon">${soon}<small>${t.soon}</small></span>`);
  const nav = `<nav class="wrap"><a class="brand" href="${root}"><img src="/icon.png" alt="" width="38" height="38">${t.foot}</a>${t.nav.map(([h, n]) => `<a href="${h.startsWith('#') && kind !== 'home' ? root + h : h}">${n}</a>`).join('')}<a class="lang" lang="${ar ? 'en' : 'ar'}" hreflang="${ar ? 'en' : 'ar'}" href="${ar ? to || '/' : `/ar${to}`}">${t.other}</a></nav>`;
  const report = (h) => `<section class="report" id="report"><div class="wrap two"><div><${h}${h === 'h1' ? ' style="font-size:clamp(32px,4.4vw,52px)"' : ''}>${t.reportH}</${h}><p class="lead" style="margin-top:18px">${t.reportP}</p><p class="lead" style="margin-top:14px">${t.reportP2}</p></div>${form(t.f)}</div></section>`;
  const credit = (s) => { const o = t.sourcesOf, terms = s.licence === 'Terms of the source' ? o.terms : esc(s.licence); return `<article class="credit"><h3>${esc(s.work[lang])}</h3><dl>${[s.author && [o.author, esc(s.author[lang])], [o.publisher, esc(s.publisher[lang])], s.version && [o.version, esc(s.version)], [o.licence, `<a href="${esc(s.licence_url)}">${terms}</a>`], [o.changes, esc(s.changes?.[lang] ?? o.none)]].filter(Boolean).map(([k, v]) => `<div><dt>${k}</dt><dd>${v}</dd></div>`).join('')}</dl><p><a href="${esc(s.url)}">${o.open}</a>${s.lang === 'ar' && !ar ? ` <small>${o.arabic}</small>` : ''}</p></article>`; };
  const sources = () => `<header class="bar">${nav}</header><main id="main"><section class="credits"><div class="wrap"><h1>${t.sourcesH}</h1><p class="lead">${t.sourcesIntro}</p><h2>${t.sourcesOf.published}</h2><div class="cards">${info.published.map(credit).join('')}</div><p class="count">${t.madeNote}</p><h2>${t.sourcesOf.other}</h2><div class="cards">${info.credits.map(credit).join('')}</div></div></section></main>`;
  const body = { home, sources, report: () => `<header class="bar">${nav}</header><main id="main">${report('h1')}</main>`, missing: () => `<header class="bar">${nav}</header><main id="main"><section class="wrap"><h1>${t.missing}</h1><p style="margin-top:28px"><a class="btn" href="/">${t.home}</a></p></section></main>` }[kind]();

  function home() {
    const stack = (names, alt, eager) => `<div class="phone stack">${names.map((n, i) => `<img src="/media/${n}-${lang}.webp" alt="${i ? '' : esc(alt)}"${i ? ' aria-hidden="true"' : ' class="on"'} width="1206" height="2622"${eager && !i ? ' fetchpriority="high"' : ' loading="lazy"'}>`).join('')}</div>`;
    const stores = `<div class="get">${get(config.androidUrl, t.android, t.soonA)}${get(config.iosUrl, t.ios, t.soonI)}</div>`;
    const lesson = Array.from({ length: 13 }, (_, i) => `lesson-${String(i).padStart(2, '0')}`);
    const { bead } = info, beads = Array.from({ length: bead.target }, (_, i) => { const a = i / bead.target * Math.PI * 2 - Math.PI / 2; return `<circle class="bead" cx="${(100 + Math.cos(a) * 88).toFixed(1)}" cy="${(100 + Math.sin(a) * 88).toFixed(1)}" r="6.6"/>`; }).join('');
    return `<header class="scene hero" id="day"><div class="pin"><canvas aria-hidden="true"></canvas>${nav}<div class="wrap in"><div class="says">
<div class="moment on say"><h1>${t.h1}</h1><p>${t.p}</p>${stores}</div>
${t.day.slice(1).map(([, name, h, p]) => `<div class="moment"><b class="when">${name}</b><h2>${h}</h2><p>${p}</p></div>`).join('')}</div>
${stack(t.day.map(([k]) => `home-${k}`), t.altHome, true)}</div><p class="hint" aria-hidden="true"><span>${t.scroll}</span><b class="clock">06:20</b></p></div></header>
<main id="main">
<section class="scene" id="lesson"><div class="pin"><div class="wrap two"><div class="tell"><h2>${t.lessonH}</h2><p class="lead">${t.lessonP}</p><ol class="branch" aria-hidden="true">${t.steps.slice(0, 5).map(([a]) => `<li><svg viewBox="-8 -18 40 26"><path d="M0 0Q10-13 26-5 13 7 0 0Z"/></svg><span>${a}</span></li>`).join('')}</ol><ol class="steps">${t.steps.map(([a, b]) => `<li><h3>${a}</h3><p>${b}</p></li>`).join('')}</ol></div>${stack(lesson, t.altLesson)}</div></div></section>
<section class="scene" id="grove" aria-labelledby="grow"><div class="pin"><canvas aria-hidden="true"></canvas><div class="wrap in"><h2 id="grow">${t.growH}</h2><div class="says">${t.grow.map(([h, p]) => `<div class="moment"><h3>${h}</h3><p>${p}</p></div>`).join('')}</div>
<dl class="tally" aria-hidden="true"><div><dd><b id="learned">0</b>/7</dd><dt>${t.learned}</dt></div><div><dd><b id="golden">0</b>/7</dd><dt>${t.mastered}</dt></div></dl></div></div></section>
<section class="scene" id="beside"><div class="pin"><div class="wrap"><h2>${t.besideH}</h2></div><div class="rail"><div class="track">${t.beside.map(([h, p, f, alt]) => `<figure>${shot(f, alt)}<figcaption><b>${h}</b>${p}</figcaption></figure>`).join('')}</div></div></div></section>
<section class="tasbih"><div class="wrap two"><div class="rise"><h2>${t.beadH}</h2><p class="lead">${t.beadP}</p><p class="dhikr" lang="ar" dir="rtl">${bead.ar}</p><p class="fine">${ar ? '' : `${esc(bead.tr)}. ${esc(bead.en)}<br>`}${bead.source[lang]} ${bead.number}</p></div>
<button type="button" id="beads" aria-label="${t.beadTap}" aria-describedby="bead-state"><svg viewBox="0 0 200 200" aria-hidden="true"><circle class="ripple" cx="100" cy="100" r="88"/>${beads}</svg><span id="bead-state" aria-live="polite"><b id="bead-n">0</b><span id="bead-of" data-done="${t.beadDone}">${t.beadOf(bead.target)}</span></span></button></div></section>
<section class="made" id="explanations"><div class="wrap two"><div><h2>${t.madeH}</h2><p class="lead" style="margin-top:18px">${t.madeP}</p><p class="count">${t.madeNote}</p></div><ol class="how">${t.how.map(([a, b]) => `<li class="rise"><b>${a}</b><span>${b}</span></li>`).join('')}</ol></div></section>
${report('h2')}
<section id="privacy" style="padding-top:0"><div class="wrap plain"><div><h2>${t.privacyH}</h2><ul>${t.privacy.map((p) => `<li>${p}</li>`).join('')}</ul></div><div id="sources"><h2>${t.sourcesH}</h2><dl>${t.sources.map(([a, b, u]) => `<div><dt>${a}</dt><dd><a href="${u}">${b}</a></dd></div>`).join('')}</dl><p style="margin-top:22px"><a href="${ar ? '/ar' : ''}/sources">${t.sourcesLink}</a></p></div></div></section>
<section class="end"><div class="wrap rise"><h2>${t.endH}</h2>${stores}</div></section>
</main>`;
  }

  function form(f) {
    const field = (name, label, tag = 'input') => `<label><span>${label} <small>(${f.optional})</small></span>${tag === 'input' ? `<input name="${name}"${name === 'contact' ? ' type="email" autocomplete="email" maxlength="200"' : ' maxlength="500"'}>` : `<textarea name="${name}" maxlength="1000" style="min-height:80px"></textarea>`}</label>`;
    const { recaptchaKey, project, apiKey, appId } = config.firebase;
    return `<form class="form" id="report-form" hidden novalidate>
<fieldset><legend>${f.about}</legend><div class="seg"><label><input type="radio" name="kind" value="content" checked><span>${f.ayah}</span></label><label><input type="radio" name="kind" value="app"><span>${f.app}</span></label></div></fieldset>
<div id="about-ayah" class="form" style="padding:0;background:none"><div id="picker"><label for="find"><span id="find-label">${f.chooseSurah}</span></label><input id="find" type="search" autocomplete="off"><div class="list" id="list"></div><button type="button" class="link" id="back" hidden>${f.back}</button></div>
<div class="chosen" id="chosen" hidden></div>
<fieldset id="what" hidden><legend>${f.what}</legend><div class="chips" id="fields"></div></fieldset>
<fieldset id="part" hidden><legend id="part-title"></legend><div class="chips" id="parts"></div></fieldset></div>
<div id="write" class="form" style="padding:0;background:none" hidden>
<label><span>${f.describe}</span><textarea name="text" maxlength="2000" aria-describedby="error"></textarea></label>
${field('fix', f.fix, 'textarea')}${field('source', f.source)}${field('contact', f.contact)}
<label class="hp" aria-hidden="true">Website<input name="website" tabindex="-1" autocomplete="off"></label>
<p class="err" id="error" role="alert" hidden></p><button class="btn" id="send">${f.send}</button></div>
</form><noscript><p>${f.nojs}</p></noscript>
<script type="application/json" id="report-text">${script(f)}</script>
<script type="application/json" id="report-config">${script({ project, apiKey, appId, recaptchaKey, firebaseJs: config.firebaseJs, endpoint: config.endpoint ?? 'https://firestore.googleapis.com', content: info.version })}</script>`;
  }

  const path = `${ar ? '/ar' : ''}${to}` || '/';
  return `<!doctype html><html lang="${lang}" dir="${t.dir}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${kind === 'report' ? `${t.reportH} · ${t.foot}` : kind === 'sources' ? `${t.sourcesH} · ${t.foot}` : t.title}</title><meta name="description" content="${esc(t.desc)}">
<link rel="canonical" href="${config.site}${path}"><link rel="alternate" hreflang="en" href="${config.site}${to || '/'}"><link rel="alternate" hreflang="ar" href="${config.site}/ar${to}">
<meta property="og:title" content="${esc(t.title)}"><meta property="og:description" content="${esc(t.desc)}"><meta property="og:image" content="${config.site}/icon.png"><meta name="theme-color" content="#1d3f2c"><link rel="icon" href="/icon.png">
<link rel="preload" href="/fonts/${ar ? 'plex-Bold' : 'jakarta'}.woff2" as="font" type="font/woff2" crossorigin><link rel="stylesheet" href="/style.css"><script type="module" src="/page.mjs"></script>${['missing', 'sources'].includes(kind) ? '' : '<script type="module" src="/report.mjs"></script>'}</head>
<body><a class="skip" href="#main">${t.skip}</a>${body}<footer><div class="wrap"><span>${t.foot} ${config.version}</span><a href="${kind === 'home' ? '' : root}#privacy">${t.privacyH}</a><a href="${ar ? '/ar' : ''}/sources">${t.sourcesH}</a><a href="${ar ? '/ar' : ''}/report">${t.nav[3][1]}</a></div></footer></body></html>`;
}
