// The app's own sky and olive tree, drawn on a canvas. Ported from lib/design/sky.dart, lib/design/tree.dart
// and lib/domain/orchard.dart: same colours, same shapes, same positions. Change them there first.
const TAU = Math.PI * 2, clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);
const css = (c, a = 1) => `rgb(${c.map(Math.round).join(' ')} / ${a})`;

const SKY = [
  ['#0B1828', '#12293A', '#1E3C45', '#14302A', '#0C1E17'], ['#233457', '#55618A', '#DBA88F', '#2B4A44', '#173029'],
  ['#86B1C2', '#F1CFA8', '#FAE2B8', '#7DA283', '#386549'], ['#93CCD9', '#C4E5E1', '#EEF5E4', '#8DBB95', '#3F7F59'],
  ['#9CC6C4', '#F2DDA9', '#F6CC80', '#93A96B', '#466F47'], ['#4A4776', '#D67A60', '#F5B76D', '#5A5B4E', '#263D30'],
  ['#111F38', '#1D3650', '#33525F', '#18332D', '#0E221A'], ['#0B1828', '#12293A', '#1E3C45', '#14302A', '#0C1E17'],
].map((k) => k.map(rgb));
const skyColours = (phase) => { const p = clamp(phase, 0, 7), i = Math.min(Math.floor(p), 6); return SKY[i].map((c, n) => mix(c, SKY[i + 1][n], p - i)); };
const ground = (near) => mix(near, rgb('#102519'), .5);
const light = (c) => { const l = c.map((v) => { v /= 255; return v <= .03928 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4; }); return .2126 * l[0] + .7152 * l[1] + .0722 * l[2]; };

// Tunis on the day of the screenshots, in minutes: Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha
const [F, R, D, A, M, I] = [356, 449, 738, 890, 1028, 1121];
export function skyAt(now) {
  const f = (a, b) => clamp((now - a) / (b - a));
  const phase = now < F ? f(F - 75, F) : now < R ? 1 + f(F, R) : now < D ? 3 - (1 - f(R, D)) ** 2 : now < A ? 3 + f(D, A) ** 2 : now < M ? 4 + f(A, M) ** 2 : now < I ? 5 + f(M, I) : 6 + f(I, I + 90);
  const up = now >= R && now < M;
  return { phase, sun: up ? f(R, M) : null, moon: up ? null : now < R ? f(M - 1440, R) : f(M, R + 1440) };
}
const nightOf = (p) => (p <= 1 ? 1 - p * .35 : p < 2 ? .65 * (2 - p) : p > 5 ? clamp(p - 5) : 0);

function random(seed) {
  let t = seed >>> 0;
  return () => { t = (t + 0x6d2b79f5) >>> 0; let x = Math.imul(t ^ (t >>> 15), t | 1); x = (x ^ (x + Math.imul(x ^ (x >>> 7), x | 61))) >>> 0; return ((x ^ (x >>> 14)) >>> 0) / 4294967296; };
}
const stars = (() => { const r = random(114); return Array.from({ length: 150 }, () => [r(), r() * .72, .5 + r() * 1.2, r() * 6.28]); })();
const oval = (g, x, y, w, h) => { g.beginPath(); g.ellipse(x, y, w / 2, h / 2, 0, 0, TAU); g.fill(); };

/** Sizes a canvas to its box and hands back a drawing surface in CSS pixels. */
export function surface(canvas) {
  const w = canvas.clientWidth, h = canvas.clientHeight, k = Math.min(devicePixelRatio || 1, 2);
  if (canvas.width !== Math.round(w * k) || canvas.height !== Math.round(h * k)) { canvas.width = Math.round(w * k); canvas.height = Math.round(h * k); }
  const g = canvas.getContext('2d'); g.setTransform(k, 0, 0, k, 0, 0); g.clearRect(0, 0, w, h);
  return { g, w, h };
}

/** Paints the sky. Returns the ink that reads on it. */
export function drawSky({ g, w, h }, m, time, { horizon = .8, arc = [.08, .92], rtl = false } = {}) {
  const [top, mid, low, far, near] = skyColours(m.phase), hz = h * horizon, night = nightOf(m.phase), soil = ground(near), s = clamp(w / 900, .8, 1.5);
  const sky = g.createLinearGradient(0, 0, 0, hz);
  sky.addColorStop(0, css(top)); sky.addColorStop(.62, css(mid)); sky.addColorStop(1, css(low));
  g.fillStyle = sky; g.fillRect(0, 0, w, h);
  if (night > .02) for (const [x, y, r, ph] of stars) { g.fillStyle = `rgb(255 246 220 / ${clamp(night * (.65 + .35 * Math.sin(time * .9 + ph)) * (1 - y))})`; oval(g, x * w, y * hz, r * 2, r * 2); }
  const at = (v) => { const x = arc[0] + (arc[1] - arc[0]) * v; return [w * (rtl ? 1 - x : x), hz * (.98 - .66 * Math.sin(Math.PI * v))]; };
  if (m.sun !== null) {
    const [x, y] = at(m.sun), c = mix(rgb('#FFF7DA'), rgb('#FFD27A'), Math.abs(m.sun - .5) * 2);
    for (const [r, a] of [[54, .16], [36, .28], [21, 1]]) { g.fillStyle = css(c, a); oval(g, x, y, r * 2 * s, r * 2 * s); }
  }
  if (m.moon !== null && night > .1) {
    const [x, y] = at(m.moon), r = 17 * s, k = Math.cos(TAU * 14 / 29.53);
    g.fillStyle = `rgb(253 243 211 / ${.07 * night})`; oval(g, x, y, 80 * s, 80 * s);
    g.fillStyle = `rgb(253 243 211 / ${night})`; g.beginPath(); g.arc(x, y, r, -Math.PI / 2, Math.PI / 2); g.ellipse(x, y, Math.abs(k) * r, r, 0, Math.PI / 2, -Math.PI / 2, k > 0); g.fill();
  }
  if (night < .95) {
    g.fillStyle = `rgb(255 255 255 / ${.34 * (1 - night)})`;
    for (const [x, y, z, v] of [[.12, .3, 1, 3], [.62, .2, .75, 4.5], [.86, .46, .6, 2.2], [.38, .12, .85, 3.6]]) {
      const c = z * s * 1.3, cx = ((x * w + time * v) % (w + 240)) - 90, cy = y * hz;
      g.beginPath(); g.roundRect(cx - 46 * c, cy - 8 * c, 92 * c, 16 * c, 8 * c); g.roundRect(cx - 9 * c, cy - 18 * c, 50 * c, 16 * c, 8 * c); g.fill();
    }
  }
  const H = Math.min(h, w * 1.2); // hills keep their shape on a wide screen
  g.fillStyle = css(far); g.beginPath(); g.moveTo(0, hz + 6);
  g.bezierCurveTo(w * .22, hz - H * .1, w * .42, hz + 2, w * .6, hz - H * .035); g.bezierCurveTo(w * .78, hz - H * .085, w * .9, hz - H * .02, w, hz - H * .05);
  g.lineTo(w, h); g.lineTo(0, h); g.fill();
  g.fillStyle = css(mix(far, near, .55));
  for (const [x, y, z] of [[.17, .032, .5], [.27, .026, .4], [.8, .05, .5], [.88, .034, .38]]) miniTree(g, x * w, hz - H * y, z * s * 1.6);
  g.fillStyle = css(soil); g.beginPath(); g.moveTo(0, hz + h * .06);
  g.bezierCurveTo(w * .28, hz + h * .02, w * .5, hz + h * .1, w * .72, hz + h * .055); g.bezierCurveTo(w * .86, hz + h * .028, w * .95, hz + h * .03, w, hz + h * .05);
  g.lineTo(w, h); g.lineTo(0, h); g.fill();
  return { ink: light(top) > .22 ? '#12291e' : '#fdf8ea' };
}
function miniTree(g, x, y, s) {
  g.beginPath(); g.moveTo(x - 3 * s, y + 6); g.quadraticCurveTo(x - s, y - 14 * s, x - 5 * s, y - 26 * s); g.lineTo(x + 5 * s, y - 26 * s); g.quadraticCurveTo(x + 2 * s, y - 12 * s, x + 4 * s, y + 6); g.fill();
  for (const [dx, dy, rx, ry] of [[0, -40, 26, 17], [-17, -31, 17, 12], [18, -32, 16, 12]]) oval(g, x + dx * s, y + dy * s, rx * 2 * s, ry * 2 * s);
}

// ---- the olive tree, in a box of 240 by 270 ----
const golden = Math.PI * (3 - Math.sqrt(5));
const phaseOf = (surah) => { let t = Math.imul(surah, 2654435761 | 0) >>> 0; t = (t ^ (t >>> 15)) >>> 0; return (t % 628) / 100; };
const oliveRadius = (n) => Math.max(4.5, Math.min(15, 130 / Math.sqrt(Math.max(n, 1) * 9)));
const olivePosition = (surah, k, n) => { const r = Math.sqrt((k + .5) / Math.max(n, 1)) * .92, a = k * golden + phaseOf(surah); return [120 + Math.cos(a) * r * 84, 100 + Math.sin(a) * r * 62]; };
const T = Object.fromEntries(Object.entries({ bark: '#6B5A43', leafDark: '#3F6B4A', leaf: '#5B8A60', leafLight: '#86AC78', olive: '#9DB35C', gold: '#E0A72E' }).map(([k, v]) => [k, rgb(v)]));

/** As in the app, but a new clump swells in instead of appearing, because here the visitor's scroll sets the pace. */
function foliage(surah, pct) {
  const p = clamp(pct), scale = .62 + .38 * p, ph = phaseOf(surah + 7), out = [];
  for (let i = 0; i < 10; i++) {
    const on = clamp(4 + p * 6 - i); if (on <= 0) break;
    const a = i * golden + ph, ring = i ? .35 + .55 * ((i % 3) / 2 + .2) : 0;
    out.push({ x: 120 + Math.cos(a) * ring * 84 * .8, y: 100 + Math.sin(a) * ring * 62 * .7, r: (i ? 26 + (i % 3) * 4 : 40) * scale * on, i });
  }
  return out;
}
function leaf(g, x, y, angle, len, c, a = 1) {
  const dx = Math.cos(angle) * len / 2, dy = Math.sin(angle) * len / 2, nx = -dy * .42, ny = dx * .42;
  g.fillStyle = css(c, a); g.beginPath(); g.moveTo(x - dx, y - dy); g.quadraticCurveTo(x + nx, y + ny, x + dx, y + dy); g.quadraticCurveTo(x - nx, y - ny, x - dx, y - dy); g.fill();
}
function olive(g, x, y, r, full, tilt) {
  if (r <= 0) return;
  g.save(); g.translate(x, y); g.rotate(tilt * .12);
  g.beginPath(); g.ellipse(0, 0, r * .64, r * .96, 0, 0, TAU); g.fillStyle = css(T.olive); g.fill();
  if (full > 0) { g.save(); g.clip(); g.fillStyle = css(T.gold); g.fillRect(-r, r * .96 - r * 1.92 * full, r * 2, r * 1.92 * full); g.restore(); }
  g.fillStyle = 'rgb(255 255 255 / .42)'; oval(g, -r * .2, -r * .4, r * .26, r * .55);
  g.strokeStyle = css(T.bark); g.lineWidth = Math.max(1, r * .14); g.lineCap = 'round'; g.beginPath(); g.moveTo(0, -r * 1.02); g.lineTo(r * .18, -r * 1.42); g.stroke();
  g.restore();
}
/** olives: for each ayah, [grown 0..1, golden 0..1]. (x, y) is the foot of the trunk, size the height. */
export function drawTree(g, { surah, olives, x, y, size, time = 0, simple = false }) {
  if (size <= 1) return;
  const n = olives.length, pct = olives.reduce((a, [l, m]) => a + Math.min(l, 1) * .45 + m * .55, 0) / n, k = size / 270, cx = 120 + ((phaseOf(surah + 3) % 3) - 1.5) * 8;
  g.save(); g.translate(x - 120 * k, y - 262 * k); g.scale(k, k);
  g.fillStyle = css(T.leafDark, .18); oval(g, 120, 262, 120, 12);
  g.fillStyle = css(T.bark); g.beginPath(); g.moveTo(100, 262); g.bezierCurveTo(112, 238, 103, 214, cx - 13, 176); g.bezierCurveTo(cx - 20, 158, cx - 38, 142, 82, 124); g.lineTo(90, 118);
  g.bezierCurveTo(104, 134, cx - 8, 142, cx - 1, 152); g.bezierCurveTo(cx + 4, 138, cx + 16, 126, 152, 112); g.lineTo(159, 119); g.bezierCurveTo(cx + 30, 140, cx + 16, 158, cx + 11, 178);
  g.bezierCurveTo(130, 212, 130, 240, 144, 262); g.quadraticCurveTo(122, 256, 100, 262); g.fill();
  if (!simple) {
    g.strokeStyle = css(T.leafDark, .28); g.lineWidth = 1.6; g.lineCap = 'round';
    g.beginPath(); g.moveTo(116, 250); g.bezierCurveTo(118, 226, 110, 206, cx - 3, 172); g.moveTo(127, 246); g.bezierCurveTo(122, 224, 122, 206, cx + 4, 186); g.stroke();
  }
  g.translate(Math.sin(time * .8 + phaseOf(surah)) * 1.6, 0);
  const all = foliage(surah, pct);
  g.fillStyle = css(T.leafDark); for (const l of all) oval(g, l.x, l.y + 5, l.r * 2.7, l.r * 2);
  for (const l of all) { g.fillStyle = css(mix(T.leaf, l.i % 2 ? T.leafLight : T.leafDark, .22)); oval(g, l.x, l.y, l.r * 2.3, l.r * 1.65); }
  if (!simple) for (const l of all) {
    const z = Math.min(1, l.r / 18);
    for (let i = 0; i < 11; i++) { const a = i / 11 * TAU + l.i * .7; leaf(g, l.x + Math.cos(a) * l.r * 1.2, l.y + Math.sin(a) * l.r * .88, a + (i % 2 ? -.9 : .9), 13 * z, i % 3 ? T.leaf : T.leafLight); }
    for (let i = 0; i < 9; i++) { const a = i * 2.4 + l.i, r = l.r * (.2 + (i % 3) * .28); leaf(g, l.x + Math.cos(a) * r, l.y + Math.sin(a) * r * .72, a * 1.7, 12 * z, i % 2 ? T.leafDark : T.leafLight, .55); }
  }
  olives.forEach(([grown, gold], i) => { const [ox, oy] = olivePosition(surah, i, n); olive(g, ox, oy, oliveRadius(n) * grown, gold, phaseOf(surah + i) - 3); });
  g.restore();
}
