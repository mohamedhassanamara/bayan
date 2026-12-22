const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
const script = (o) => JSON.stringify(o).replace(/</g, '\\u003c');

const hills = `<svg class="hills" viewBox="0 0 1200 340" preserveAspectRatio="none" aria-hidden="true">
<path fill="var(--far,#8dbb95)" d="M0 96C260 20 500 92 720 62S1080 78 1200 48V340H0Z"/>
<path fill="var(--grove)" d="M0 190C340 130 600 250 860 186 1030 146 1140 150 1200 174V340H0Z"/></svg>`;

export function page(lang, t, info, kind) {
  const { config, media } = info, ar = lang === 'ar', root = ar ? '/ar' : '/', to = kind === 'report' ? '/report' : '';
  const shot = (name, alt, eager) => `<div class="phone"><img src="/media/${name}-${lang}.webp" alt="${esc(alt)}" width="1206" height="2622"${eager ? ' fetchpriority="high"' : ' loading="lazy"'}></div>`;
  const get = (url, label, soon) => (url ? `<a class="btn" href="${esc(url)}">${label}</a>` : `<span class="soon">${soon}<small>${t.soon}</small></span>`);
  const nav = `<nav class="wrap"><a class="brand" href="${root}"><img src="/icon.png" alt="" width="38" height="38">${t.foot}</a>${t.nav.map(([h, n]) => `<a href="${h.startsWith('#') && kind !== 'home' ? root + h : h}">${n}</a>`).join('')}<a class="lang" lang="${ar ? 'en' : 'ar'}" hreflang="${ar ? 'en' : 'ar'}" href="${ar ? to || '/' : `/ar${to}`}">${t.other}</a></nav>`;
  const report = (h) => `<section class="report" id="report"><div class="wrap two"><div><${h}${h === 'h1' ? ' style="font-size:clamp(32px,4.4vw,52px)"' : ''}>${t.reportH}</${h}><p class="lead" style="margin-top:18px">${t.reportP}</p><p class="lead" style="margin-top:14px">${t.reportP2}</p></div>${form(t.f)}</div></section>`;
  const body = { home, report: () => `<header class="bar">${nav}</header><main id="main">${report('h1')}</main>`, missing: () => `<header class="bar">${nav}</header><main id="main"><section class="wrap"><h1>${t.missing}</h1><p style="margin-top:28px"><a class="btn" href="/">${t.home}</a></p></section></main>` }[kind]();

  function home() {
    const c = info.sample.card;
    const item = (k, v) => `<div class="c-item"><b>${t.parts[k]}</b><p>${esc(v[lang])}</p></div>`;
    const video = media(`lesson-${lang}.mp4`)
      ? `<div class="phone"><video src="/media/lesson-${lang}.mp4" poster="/media/lesson-${lang}.webp" autoplay muted loop playsinline preload="metadata" width="1206" height="2622" aria-label="${esc(t.altLesson)}"></video></div>`
      : shot('lesson', t.altLesson);
    return `<header class="hero"><div class="sun" hidden></div>${hills}${nav}<div class="wrap in"><div class="say"><h1>${t.h1}</h1><p>${t.p}</p><div class="get">${get(config.androidUrl, t.android, t.soonA)}${get(config.iosUrl, t.ios, t.soonI)}</div></div>${shot('home', t.altHome, true)}</div></header>
<main id="main">
<section id="lesson" style="padding-top:clamp(150px,14vw,190px)"><div class="wrap two"><div><h2>${t.lessonH}</h2><p class="lead" style="margin-top:18px">${t.lessonP}</p><ol class="steps">${t.steps.map(([a, b]) => `<li class="rise"><h3>${a}</h3><p>${b}</p></li>`).join('')}</ol></div>${video}</div></section>
<section class="grove"><div class="wrap two"><div class="phones">${shot('garden', t.altGarden)}${shot('tree', t.altTree)}</div><div><h2>${t.growH}</h2><p class="lead" style="margin-top:20px">${t.growP}</p></div></div></section>
<section class="day"><div class="wrap"><h2>${t.dayH}</h2><div class="row">${t.day.map(([h, p, f, alt]) => `<figure class="rise">${shot(f, alt)}<figcaption><b>${h}</b>${p}</figcaption></figure>`).join('')}</div></div></section>
<section class="made" id="commentary"><div class="wrap two"><div><h2>${t.madeH}</h2><p class="lead" style="margin-top:18px">${t.madeP}</p><ol class="how">${t.how.map(([a, b]) => `<li><b>${a}</b><span>${b}</span></li>`).join('')}</ol><p class="count">${t.count(info.total)}</p></div>
<figure class="card"><figcaption class="fine">${t.sampleRef}</figcaption><p class="verse" lang="ar">${info.sample.verse}</p>${ar ? '' : `<p class="tr">${esc(info.sample.en)}</p>`}<div style="height:18px"></div>${['theme', 'note', 'reflection', 'action', 'prayer'].filter((k) => c[k]).map((k) => item(k, c[k])).join('')}<div class="label"><b>${t.ai}</b><ul>${c.sources.map((s) => `<li>${esc(s.name[lang])} (${s.ref})</li>`).join('')}</ul></div></figure></div></section>
${report('h2')}
<section id="privacy" style="padding-top:0"><div class="wrap plain"><div><h2>${t.privacyH}</h2><ul>${t.privacy.map((p) => `<li>${p}</li>`).join('')}</ul></div><div id="sources"><h2>${t.sourcesH}</h2><dl>${t.sources.map(([a, b, u]) => `<div><dt>${a}</dt><dd><a href="${u}">${b}</a></dd></div>`).join('')}</dl></div></div></section>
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
<script type="application/json" id="report-text">${script({ ...f, parts: t.parts })}</script>
<script type="application/json" id="report-config">${script({ project, apiKey, appId, recaptchaKey, firebaseJs: config.firebaseJs, endpoint: config.endpoint ?? 'https://firestore.googleapis.com', content: info.version })}</script>`;
  }

  const path = `${ar ? '/ar' : ''}${to}` || '/';
  return `<!doctype html><html lang="${lang}" dir="${t.dir}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${kind === 'report' ? `${t.reportH} · ${t.foot}` : t.title}</title><meta name="description" content="${esc(t.desc)}">
<link rel="canonical" href="${config.site}${path}"><link rel="alternate" hreflang="en" href="${config.site}${to || '/'}"><link rel="alternate" hreflang="ar" href="${config.site}/ar${to}">
<meta property="og:title" content="${esc(t.title)}"><meta property="og:description" content="${esc(t.desc)}"><meta property="og:image" content="${config.site}/icon.png"><meta name="theme-color" content="#1d3f2c"><link rel="icon" href="/icon.png">
<link rel="preload" href="/fonts/${ar ? 'plex-Bold' : 'jakarta'}.woff2" as="font" type="font/woff2" crossorigin><link rel="stylesheet" href="/style.css"><script type="module" src="/page.mjs"></script>${kind === 'missing' ? '' : '<script type="module" src="/report.mjs"></script>'}</head>
<body><a class="skip" href="#main">${t.skip}</a>${body}<footer><div class="wrap"><span>${t.foot} ${config.version}</span><a href="${kind === 'home' ? '' : root}#privacy">${t.privacyH}</a><a href="${kind === 'home' ? '' : root}#sources">${t.sourcesH}</a><a href="${ar ? '/ar' : ''}/report">${t.nav[3][1]}</a></div></footer></body></html>`;
}
