// Scroll scenes. Each .scene is taller than the screen and holds a .pin that stays in view;
// how far the visitor is through the scene (0 to 1) sets what it shows. Nothing here moves by itself
// except the sky and the leaves, and nothing at all when the visitor asks for less motion.
import { drawSky, drawTree, skyAt, surface } from './grove.mjs';

const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v)), ease = (t) => t * t * (3 - 2 * t), span = (p, a, b) => clamp((p - a) / (b - a));
const moving = matchMedia('(prefers-reduced-motion: no-preference) and (min-height: 540px)'), rtl = document.dir === 'rtl';
const progress = (el) => { const b = el.getBoundingClientRect(), d = b.height - innerHeight; return d > 0 ? clamp(-b.top / d) : 0; };
const only = (els, i) => els.forEach((e, n) => e.classList.toggle('on', n === i));
const swell = (t) => (t <= 0 ? 0 : t >= 1 ? 1 : 1 + 2 ** (-9 * t) * Math.sin((t * 8 - .75) * Math.PI * 2 / 3) * (1 - t)); // an olive swells into place

const scenes = [];
const scene = (sel, make) => { const el = $(sel); if (el) scenes.push({ el, seen: false, draw: make(el) }); };

// The day: from Fajr to Isha, with the app's Home at each time.
scene('#day', (el) => {
  const canvas = $('canvas', el), clock = $('.clock', el), says = $$('.moment', el), shots = $$('.phone img', el), stops = [380, 800, 910, 1050, 1230];
  let shown = -1;
  return (p, t, live) => {
    const x = p * 4, i = Math.min(3, Math.floor(x)), at = live ? stops[i] + (stops[i + 1] - stops[i]) * ease(span(x - i, .22, .78)) : stops[0];
    const { ink } = drawSky(surface(canvas), skyAt(at), t, { arc: innerWidth > 860 ? [.5, .97] : [.08, .92], rtl });
    el.style.setProperty('--sky-ink', ink);
    const now = Math.round(x);
    if (clock) clock.textContent = `${String(Math.floor(at / 60)).padStart(2, '0')}:${String(Math.floor(at % 60)).padStart(2, '0')}`;
    if (now !== shown) { shown = now; only(says, now); only(shots, now); el.classList.toggle('begun', now > 0); }
  };
});

// The lesson: thirteen pictures of one real lesson. They change at once, as the text of an ayah is never animated.
scene('#lesson', (el) => {
  const shots = $$('.phone img', el), steps = $$('.steps li', el), leaves = $$('.branch li', el), stage = [0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 4, 5], hold = [1.7, .8, .55, .55, .55, 1.1, .9, .9, .9, 1.2, 1.7, 1.7, 1.5];
  const total = hold.reduce((a, b) => a + b), ends = hold.map(((s) => (v) => (s += v) / total)(0));
  let shown = -1;
  return (p, t, live) => {
    const i = live ? Math.max(0, ends.findIndex((e) => p < e)) || (p >= 1 ? 12 : 0) : 5;
    if (i === shown) return; shown = i;
    only(shots, i); only(steps, stage[i]); leaves.forEach((l, n) => { l.classList.toggle('reached', live ? n <= stage[i] : true); l.classList.toggle('now', n === stage[i]); });
  };
});

// The grove: Al-Fatihah grows ayah by ayah, turns golden with reviews, then other surahs join it.
scene('#grove', (el) => {
  const canvas = $('canvas', el), says = $$('.moment', el), learned = $('#learned'), golden = $('#golden'), others = [[114, 6, .1, .5], [113, 5, .24, .4], [112, 4, .37, .46], [111, 5, .92, .42]];
  return (p, t, live) => {
    const s = surface(canvas), { g, w, h } = s, wide = w > 860, q = live ? p : 1;
    const { ink } = drawSky(s, { phase: 3.9 + q * .52, sun: .7 + q * .2, moon: null }, t, { arc: wide ? [.1, .9] : [.08, .92], rtl });
    el.style.setProperty('--sky-ink', ink);
    const olives = Array.from({ length: 7 }, (_, i) => [swell(span(q, .14 + i * .04, .24 + i * .04)), span(q, .5 + i * .03, .56 + i * .03)]);
    const X = (v) => w * (rtl ? 1 - v : v), size = wide ? Math.min(h * .74, w * .5) : Math.min(h * .5, w * 1.05);
    for (const [surah, n, x, z] of others) {
      const k = others.findIndex((o) => o[0] === surah), grow = ease(span(q, .78 + k * .04, .88 + k * .04));
      if (wide || x < .3 || x > .9) drawTree(g, { surah, olives: Array(n).fill([1, k < 2 ? 1 : 0]), x: X(x), y: h * (wide ? .9 : .87) + z * 18, size: size * z * grow * (wide ? .8 : .62), time: t, simple: true });
    }
    drawTree(g, { surah: 1, olives, x: X(wide ? .7 : .55), y: h * .93, size: size * (.72 + .28 * ease(span(q, 0, .5))), time: t });
    learned.textContent = olives.filter((o) => o[0] > .5).length; golden.textContent = olives.filter((o) => o[1] >= 1).length;
    only(says, q < .12 ? 0 : q < .47 ? 1 : q < .76 ? 2 : 3);
  };
});

// The rest of the app passes by sideways.
scene('#beside', (el) => {
  const track = $('.track', el);
  return (p, t, live) => { track.style.translate = live && innerWidth > 860 ? `${(rtl ? 1 : -1) * p * Math.max(0, track.scrollWidth - track.parentElement.clientWidth)}px 0` : ''; };
});

let dirty = true, last = 0;
const seen = new IntersectionObserver((es) => { for (const e of es) scenes.find((s) => s.el === e.target).seen = e.isIntersecting; dirty = true; });
scenes.forEach((s) => seen.observe(s.el));
const paint = (now) => { const live = moving.matches; for (const s of scenes) if (s.seen) s.draw(live ? progress(s.el) : 0, live ? now / 1000 : 0, live); };
function frame(now) {
  // drift and twinkle need about 20 frames a second; scrolling gets every frame
  if (dirty || (moving.matches && now - last > 50)) { dirty = false; last = now; paint(now); }
  requestAnimationFrame(frame);
}
for (const e of ['scroll', 'resize']) addEventListener(e, () => { dirty = true; }, { passive: true });
moving.addEventListener('change', () => { dirty = true; });
requestAnimationFrame(frame);

const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add('in-view'); io.unobserve(e.target); if (e.target.dataset.count) count(e.target); } }), { rootMargin: '0px 0px -8% 0px' });
$$('.rise, [data-count]').forEach((e) => io.observe(e));
function count(el) {
  const to = +el.dataset.count; if (!moving.matches) return;
  const from = performance.now();
  const step = (now) => { const p = clamp((now - from) / 1100); el.textContent = Math.round(to * (1 - (1 - p) ** 3)); if (p < 1) requestAnimationFrame(step); };
  requestAnimationFrame(step);
}

// The tasbih works here as it does in the app: every tap is a bead, and the full ring lets out one ripple.
const bead = $('#beads');
if (bead) {
  const dots = $$('circle.bead', bead), n = $('#bead-n'), of = $('#bead-of'), words = [of.textContent, of.dataset.done];
  let c = 0;
  bead.addEventListener('click', () => {
    c = c === dots.length ? 1 : c + 1;
    dots.forEach((d, i) => d.classList.toggle('on', i < c));
    n.textContent = c; of.textContent = words[+(c === dots.length)];
    bead.classList.toggle('full', c === dots.length); navigator.vibrate?.(c === dots.length ? 60 : 8);
  });
}
