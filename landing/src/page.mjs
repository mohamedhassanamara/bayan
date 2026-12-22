// The sky follows the visitor's own clock, as it follows prayer times in the app.
const S = [
  [0, '#0b1828', '#12293a', '#1e3c45', '#14302a'], [5, '#233457', '#55618a', '#dba88f', '#2b4a44'], [6.5, '#86b1c2', '#f1cfa8', '#fae2b8', '#7da283'],
  [12, '#93ccd9', '#c4e5e1', '#eef5e4', '#8dbb95'], [16, '#9cc6c4', '#f2dda9', '#f6cc80', '#93a96b'], [18.5, '#4a4776', '#d67a60', '#f5b76d', '#5a5b4e'],
  [20, '#111f38', '#1d3650', '#33525f', '#18332d'], [24, '#0b1828', '#12293a', '#1e3c45', '#14302a'],
];
const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const mix = (a, b, t) => `rgb(${rgb(a).map((v, i) => Math.round(v + (rgb(b)[i] - v) * t)).join(' ')})`;
const hero = document.querySelector('.hero');
if (hero) {
  const d = new Date(), q = new URLSearchParams(location.search).get('hour'), h = q ? +q : d.getHours() + d.getMinutes() / 60;
  const i = S.findLastIndex((s) => s[0] <= h), a = S[i], b = S[i + 1] ?? a, t = b === a ? 0 : (h - a[0]) / (b[0] - a[0]);
  ['--s1', '--s2', '--s3', '--far'].forEach((k, n) => hero.style.setProperty(k, mix(a[n + 1], b[n + 1], t)));
  const night = h < 6 || h > 17.6;
  hero.style.setProperty('--sky-ink', night ? '#fdf8ea' : '#12291e');
  if (night) hero.querySelectorAll('.btn').forEach((x) => { x.style.color = '#12291e'; });
  const day = Math.min(1, Math.max(0, (h - 5.5) / 13));
  hero.style.setProperty('--x', `${(document.dir === 'rtl' ? 1 - (.52 + .4 * day) : .52 + .4 * day) * 100}%`);
  hero.style.setProperty('--y', `${62 - 50 * Math.sin(Math.PI * day)}%`);
  hero.querySelector('.sun').hidden = h < 5.5 || h > 18.5;
}
const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add('in-view'); io.unobserve(e.target); } }), { rootMargin: '0px 0px -8% 0px' });
document.querySelectorAll('.rise').forEach((e) => io.observe(e));
if (matchMedia('(prefers-reduced-motion: reduce)').matches) document.querySelectorAll('video').forEach((v) => { v.autoplay = false; v.pause(); v.controls = true; });
