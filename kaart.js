// SPDX-License-Identifier: GPL-3.0-or-later
// Het startblad: zet de plaatsen uit plaatsen.json op de kaart, en laat de rivier leven. Alles rekent in kunstpixels van het blad (beeld/rivier.js).
(() => {
'use strict';
const R = window.RIVIER, P = R.platen, wortel = document.documentElement;
const $ = (s, w = document) => w.querySelector(s), maak = (t, k, x) => { const e = document.createElement(t); if (k) e.className = k; if (x !== undefined) e.textContent = x; return e; };
const schuif = $('#schuif'), land = $('#land'), blad = $('#blad'), doek = $('#leven'), lijst = $('#plaatsen'), haakVak = $('#haak'), zegt = $('#zegt'), uitleg = $('#uitleg');
const breed = matchMedia('(min-aspect-ratio: 1/1)'), wilRust = matchMedia('(prefers-reduced-motion: reduce)');
const bewaar = (n, w) => { try { if (w === undefined) return localStorage.getItem('rivier.' + n); localStorage.setItem('rivier.' + n, w); } catch (e) { return null; } };
const hak = (x) => { const s = Math.sin(x * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); };       // vaste ruis, 0 tot 1

const BORD = 33;                     // zo hoog is een bord: de naam van het spel, en eronder de plaats (ook in stijl.css)
let vorm = 'staand', p = 1, B = 330, H = 2236, M = R.staand, plaatsen = [], rust = false, licht = wortel.dataset.licht;
const zetRust = () => { const k = bewaar('beweegt'); rust = k === 'nee' || (k !== 'ja' && wilRust.matches); wortel.classList.toggle('rust', rust); };

// ------------------------------------------------------------------ plaatjes
const laad = (naam) => new Promise((ok) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => ok(null); i.src = 'beeld/' + naam + '.webp'; });
let vel = null, velNacht = null, water = null, voor = null;
// De avond op wat beweegt: hetzelfde vel, met een blauwe waas erover.
function nachtvel(bron) {
  const d = document.createElement('canvas'), c = d.getContext('2d'); d.width = bron.width; d.height = bron.height;
  c.drawImage(bron, 0, 0); c.globalCompositeOperation = 'multiply'; c.fillStyle = '#8f98c8'; c.fillRect(0, 0, d.width, d.height);
  c.globalCompositeOperation = 'destination-in'; c.drawImage(bron, 0, 0); return d;
}
async function zetBlad(vloeiend) {
  const naam = vorm + (licht === 'avond' ? '-nacht' : '-dag'), i = $('img:not(.vorig)', blad);
  if (i.dataset.naam === naam) return;
  const nieuw = await laad(naam); if (!nieuw || naam !== vorm + (licht === 'avond' ? '-nacht' : '-dag')) return;
  if (vloeiend && !rust) { const o = i.cloneNode(); o.className = 'vorig'; o.alt = ''; blad.append(o); requestAnimationFrame(() => requestAnimationFrame(() => { o.style.opacity = 0; })); setTimeout(() => o.remove(), 1000); }
  blad.querySelectorAll('source').forEach((s) => s.remove());
  i.dataset.naam = naam; i.src = nieuw.src;
}
async function zetMaskers() { const v = vorm, [w, o] = await Promise.all([laad(v + '-water'), laad(v + '-voor')]); if (v === vorm) { water = w; voor = o; } }

// ------------------------------------------------------------------ maat: een kunstpixel is een heel aantal schermpuntjes
function pas() {
  const oud = [schuif.scrollLeft + schuif.clientWidth / 2, schuif.scrollTop + schuif.clientHeight / 2], waar = vorm === 'staand' ? oud[1] / (H * p) : oud[0] / (B * p), was = vorm;
  vorm = breed.matches ? 'liggend' : 'staand'; M = R[vorm]; [B, H] = M.maat;
  const dpr = window.devicePixelRatio || 1, vw = schuif.clientWidth, vh = schuif.clientHeight, zicht = vorm === 'staand' ? vw : vh, ideaal = vorm === 'staand' ? 286 : 404, min = vorm === 'staand' ? 236 : 302, max = vorm === 'staand' ? B : 1e9;
  let beste = 1e9; p = zicht / ideaal;
  for (let k = 1; k < 16; k++) { const z = zicht * dpr / k, af = Math.abs(z - ideaal); if (z >= min && z <= max && af < beste) { beste = af; p = k / dpr; } }
  const s = wortel.style; s.setProperty('--p', p + 'px'); s.setProperty('--B', B); s.setProperty('--H', H);
  s.setProperty('--zichtb', Math.min(vw, B * p) + 'px');
  // liggend: is het scherm lager dan het blad, dan valt er vooral lucht weg
  const te = H * p - vh; s.setProperty('--top', (te > 0 ? -te + Math.min(te * 0.35, 40 * p) : -te) + 'px');
  doek.width = B; doek.height = H; cx.imageSmoothingEnabled = false;
  if (was !== vorm || !loop) { loop = spoor(M.rivier); maakGlans(); zetBoten(); reiger = walvis = null; zetBlad(false); zetMaskers(); }
  if (begonnen) { if (vorm === 'staand') schuif.scrollTop = waar * H * p - vh / 2; else schuif.scrollLeft = waar * B * p - vw / 2; }
  pijlen(); if (rust) tekenStil();
}
const zichtbaar = () => { const x = vorm === 'staand' ? Math.max(0, (B - schuif.clientWidth / p) / 2) : schuif.scrollLeft / p, top = land.offsetTop, y = vorm === 'staand' ? schuif.scrollTop / p : Math.max(0, -top / p); return { x, y, b: schuif.clientWidth / p, h: schuif.clientHeight / p }; };
const naarPlaats = (id, zacht = true) => { const [x, y] = M.midden[id], o = { behavior: zacht && !rust ? 'smooth' : 'auto' }; if (vorm === 'staand') o.top = y * p - schuif.clientHeight * 0.5; else o.left = x * p - schuif.clientWidth / 2; schuif.scrollTo(o); };

// ------------------------------------------------------------------ de rivier als lijn
let loop = null, glans = [];
function spoor(r) { let s = 0; const l = r.map((q, i) => { if (i) s += Math.hypot(q[0] - r[i - 1][0], q[1] - r[i - 1][1]); return [q[0], q[1], q[2], s]; }); l.lang = s; return l; }
function op(s) {
  let a = 0, b = loop.length - 1; while (b - a > 1) { const m = (a + b) >> 1; if (loop[m][3] <= s) a = m; else b = m; }
  const q = loop[a], w = loop[b], t = Math.max(0, Math.min(1, (s - q[3]) / (w[3] - q[3] || 1))), dx = w[0] - q[0], dy = w[1] - q[1], vx = (dy + dx / 2) / 2, vz = (dy - dx / 2) / 2, n = Math.hypot(vx, vz) || 1;
  return { x: q[0] + dx * t, y: q[1] + dy * t, r: q[2] + (w[2] - q[2]) * t, dx, dy, hoek: Math.atan2(vz, vx), nx: (-vz / n - vx / n) * 2, ny: -vz / n + vx / n };
}
const bij = (x, y) => { let d = 1e9, s = 0; for (const q of loop) { const a = Math.hypot(q[0] - x, q[1] - y); if (a < d) { d = a; s = q[3]; } } return s; };
// Streepjes licht die met de stroom mee drijven, en op zee op hun plaats blijven.
function maakGlans() {
  glans = []; let i = 0;
  for (let s = 0; s < loop.lang - 90; s += 90 / op(s).r / 1.5) glans.push({ s, d: (hak(i) - 0.5) * 1.7, f: hak(i + 0.3) * 5200, l: 2 + Math.floor(hak(i + 0.6) * 4), v: 4 + hak(i++ + 0.8) * 5 });
  for (let k = 0; k < 260; k++) glans.push(vorm === 'staand' ? { x: hak(k + 0.1) * B, y: 1990 + hak(k + 0.5) * (H - 1990), f: hak(k) * 5200, l: 3 + Math.floor(hak(k + 0.7) * 5) } : { x: 2370 + hak(k + 0.1) * (B - 2370), y: 134 + hak(k + 0.5) * (H - 134), f: hak(k) * 5200, l: 3 + Math.floor(hak(k + 0.7) * 5) });
}

// ------------------------------------------------------------------ tekenen
const cx = doek.getContext('2d'), klad = document.createElement('canvas'), kx = klad.getContext('2d'), nat = document.createElement('canvas'), nx = nat.getContext('2d');
const teken = (naam, x, y, c = cx, fel = false) => { const q = P[naam], v = licht === 'avond' && !fel ? velNacht : vel; if (q && v) c.drawImage(v, q.x, q.y, q.b, q.h, Math.round(x) + q.dx, Math.round(y) + q.dy, q.b, q.h); };
const inBeeld = (z, x, y, m = 60) => x > z.x - m && x < z.x + z.b + m && y > z.y - m && y < z.y + z.h + m;
// Iets op het water: wat ervoor staat (een brug, een boom) blijft ervoor.
function vaart(naam, x, y) {
  const q = P[naam]; if (!q) return; x = Math.round(x); y = Math.round(y);
  klad.width = q.b; klad.height = q.h; teken(naam, -q.dx, -q.dy, kx);
  if (voor) { kx.globalCompositeOperation = 'destination-out'; kx.drawImage(voor, x + q.dx, y + q.dy, q.b, q.h, 0, 0, q.b, q.h); }
  cx.drawImage(klad, x + q.dx, y + q.dy);
}
const boten = [{ d: 0, v: 9 }, { d: 0.36, v: 9 }, { d: 0.68, v: 10 }], fles = { v: 7, duik: -1e9 };
let haven = 0;                                                        // hier, net na de stapstenen, begint een boot
function zetBoten() { haven = bij(...M.midden.hup) + 52; for (const b of boten) b.s = haven + b.d * (loop.lang - haven); fles.s = bij(...M.midden.los) + 60; }
let deur = [0, 0], reiger = null, walvis = null, zwerm = [], spektakel = null, haak = null, blij = {}, wijst = null, begonnen = false, sindsdien = 0;

function deuren(dt) {
  const d = M.sluisdeur || [];
  d.forEach((q, i) => {
    const s = q.s ?? (q.s = bij(q.x, q.y)), open = spektakel?.id === 'tenzij' || [...boten, fles].some((b) => Math.abs(b.s - s) < 74);
    deur[i] = Math.max(0, Math.min(2, deur[i] + (open ? 1 : -1) * dt / 420)); teken('sluisdeur#' + Math.round(rust ? 0 : deur[i]), q.x, q.y);
  });
}
function beeld(t, dt) {
  const z = zichtbaar(), avond = licht === 'avond';
  cx.clearRect(z.x - 4, z.y - 4, z.b + 8, z.h + 8);
  // wolken
  const wolken = vorm === 'staand' ? 4 : 11;
  for (let i = 0; i < wolken; i++) { const w = P['wolk#' + i % 4].b, x = ((hak(i + 9) * B + (rust ? 0 : t / 1000 * (1.2 + hak(i) * 1.6)) + i * B / wolken) % (B + w * 2)) - w, y = 24 + hak(i + 4) * 62; if (inBeeld(z, x, y)) { cx.globalAlpha = avond ? 0.35 : 0.94; teken('wolk#' + i % 4, x, y); cx.globalAlpha = 1; } }
  // licht op het water
  if (water) {
    const b = Math.ceil(z.b) + 2, h = Math.ceil(z.h) + 2, ox = Math.floor(z.x), oy = Math.floor(z.y);
    if (nat.width !== b || nat.height !== h) { nat.width = b; nat.height = h; }
    nx.globalCompositeOperation = 'source-over'; nx.clearRect(0, 0, b, h); nx.fillStyle = avond ? '#b9cdfc' : '#fbffff';
    for (const g of glans) {
      const f = ((rust ? 2600 : t) + g.f) % 5200 / 5200; if (f > 0.5) continue; let x = g.x, y = g.y;
      if (g.s !== undefined) { const q = op(g.s + f * 5.2 * g.v); if (!inBeeld(z, q.x, q.y, 70)) continue; x = q.x + q.nx * g.d * q.r; y = q.y + q.ny * g.d * q.r; } else if (!inBeeld(z, x, y, 8)) continue;
      const a = Math.sin(f * 2 * Math.PI); nx.globalAlpha = (avond ? 0.55 : 0.85) * a; const l = Math.max(1, Math.round(g.l * a)); nx.fillRect(Math.round(x - ox - l / 2), Math.round(y - oy), l, 1);
    }
    nx.globalAlpha = 1; nx.globalCompositeOperation = 'destination-in'; nx.drawImage(water, ox, oy, b, h, 0, 0, b, h); cx.drawImage(nat, ox, oy);
  }
  deuren(dt);
  // wat er vaart
  for (const b of boten) { if (!rust) b.s += b.v * dt / 1000; if (b.s > loop.lang) b.s = haven; const q = op(b.s); if (inBeeld(z, q.x, q.y)) vaart('sloep#' + ((Math.round(q.hoek / (Math.PI / 8)) % 16 + 16) % 16), q.x, q.y + Math.round(Math.sin(t / 620 + b.v) * 0.8)); }
  { if (!rust) fles.s += fles.v * dt / 1000; if (fles.s > loop.lang) fles.s = bij(...M.midden.los); const q = op(fles.s), weg = t - fles.duik < 1300; if (!weg && inBeeld(z, q.x, q.y)) vaart('fles#' + ((Math.round(q.hoek / (Math.PI / 4) + Math.sin(t / 1700) * 0.7) % 8 + 8) % 8), q.x + q.nx * 0.3 * q.r, q.y + q.ny * 0.3 * q.r + Math.round(Math.sin(t / 480) * 0.9)); }
  const po = M.pont?.[0]; if (po) { const u = rust ? 0 : Math.sin(t / 9000) * 46; if (inBeeld(z, po.x + u, po.y)) teken('pont#0', po.x + u, po.y + Math.round(Math.sin(t / 800) * 0.8)); }
  { const s = (rust ? 0.45 : t / 90000 % 1), x = vorm === 'staand' ? -60 + s * 460 : 2440 + s * 260, y = vorm === 'staand' ? 2096 + s * 120 : 196 + s * 70; if (inBeeld(z, x, y, 90)) teken('zeilschip#0', x, y); }
  if (walvis && !rust) { const f = (t - walvis.t) / 420; if (f < 9) teken('walvis#' + [0, 1, 2, 3, 2, 3, 4, 1, 0][Math.floor(f)], walvis.x, walvis.y); else walvis = null; }
  eenden(z, t);
  // wieken, rook
  for (const w of M.wieken || []) if (inBeeld(z, w.x, w.y)) teken('wieken#' + (rust ? 0 : Math.floor(t / 130) % 8), w.x, w.y);
  for (const r of M.rook || []) { if (!inBeeld(z, r.x, r.y)) continue; const dik = spektakel?.id === 'hup' && r.y < M.midden.hup[1] ? 2 : 1; for (let i = 0; i < 4 * dik; i++) { const f = ((rust ? 900 : t) / 3600 + i / (4 * dik)) % 1; teken('pluim#' + Math.min(3, Math.floor(f * 4)), r.x + f * 9 + Math.sin(f * 6 + i) * 1.5, r.y - f * 24 * dik); } }
  if (avond) avondlicht(z, t); else vlinders(z, t);
  // maatjes en vlaggen, bij het bord
  for (const q of plaatsen) {
    const [mx, my] = M.midden[q.id], [bx, by, paal] = M.bord[q.id], x = mx + bx, top = my + by - paal - BORD; if (!inBeeld(z, x, top, 90)) continue;
    const hier = haak && haak.id !== 'klopt' && q.id === 'klopt';                                    // Haak is even weg
    if (!hier) { const n = plaatsen.indexOf(q), knip = (t + n * 1370) % 4300 < 150, s = t - (blij[q.id] ?? -1e9), stand = rust ? 'rust' : s < 1900 ? (Math.floor(t / 190) % 2 ? 'blijA' : 'blijB') : wijst === q.id ? (Math.floor(t / 210) % 2 ? 'wuifA' : 'wuifB') : knip ? 'knipper' : 'rust';
      const praat = haak && haak.id === 'klopt' && q.id === 'klopt' ? 'haak/' + (!rust && t - haak.t < 3200 ? (Math.floor(t / 150) % 2 ? 'praatA' : 'praatB') : 'rust') : '';
      teken(praat || q.id + '/' + stand, x - (q.id === 'bron' ? 0 : 20), q.id === 'bron' ? top + BORD + 57 : top + 1, cx, true); }
    if (q.klaar) teken('vlag#' + (rust ? 1 : Math.floor(t / (wijst === q.id ? 80 : 125)) % 6), x + 24, top, cx, true);
  }
  // vogels
  for (const v of zwerm) { const s = (t - v.t) / 1000; if (s < 0) continue; const x = v.x + v.vx * s, y = v.y + v.vy * s - s * s * 3; v.weg = s > 7; teken((v.wit ? 'meeuw#' : 'vogel#') + Math.floor(t / 90 + v.f * 4) % 4, x, y); }
  zwerm = zwerm.filter((v) => !v.weg);
  for (let i = 0; i < 4; i++) { const m = M.vuurtoren?.[0]; if (!m || !inBeeld(z, m.x, m.y, 120)) break; const a = (rust ? 1 : t / 2600) * (0.8 + i * 0.13) + i * 1.9; teken('meeuw#' + (rust ? 1 : Math.sin(a * 3) > 0.2 ? Math.floor(t / 110 + i) % 4 : 1), m.x + Math.cos(a) * (46 + i * 13), m.y - 18 + Math.sin(a) * (16 + i * 5)); }
  letters(z, t);
  if (reiger && !rust) vlucht(t);
  if (haak) tekenHaak(t);
}
// Over het dorp waaien letters: daar gaat Los over.
const LETTERS = { b: ['#...', '#...', '###.', '#..#', '#..#', '###.'], o: ['....', '....', '.##.', '#..#', '#..#', '.##.'], m: ['.....', '.....', '####.', '#.#.#', '#.#.#', '#.#.#'], t: ['.#..', '.#..', '###.', '.#..', '.#..', '.##.'], k: ['#...', '#...', '#.#.', '##..', '#.#.', '#..#'], s: ['....', '....', '.###', '##..', '..##', '###.'] };
const blaadjes = Object.entries(LETTERS).map(([, rij]) => { const d = document.createElement('canvas'), c = d.getContext('2d'); d.width = 10; d.height = 11; c.fillStyle = '#5f473d'; c.fillRect(0, 0, 10, 11); c.fillStyle = '#fff7ec'; c.fillRect(1, 1, 8, 9); c.fillStyle = '#ecd9bd'; c.fillRect(1, 9, 8, 1); c.fillStyle = '#b8433f'; rij.forEach((r, y) => [...r].forEach((k, x) => k === '#' && c.fillRect(x + 3 - (r.length > 4 ? 1 : 0), y + 2, 1, 1))); return d; });
function letters(z, t) {
  const [mx, my] = M.midden.los; if (!inBeeld(z, mx, my - 70, 190)) return;
  blaadjes.forEach((d, i) => { const f = rust ? 0.16 + i * 0.12 : (t / 21000 + i * 0.167 + hak(i) * 0.06) % 1, x = mx - 170 + f * 350, y = my - 122 + Math.sin(f * 8 + i * 1.3) * 15 + hak(i + 3) * 34 - f * 14, b = rust ? 10 : Math.max(2, Math.round(10 * Math.abs(Math.cos(t / 560 + i * 1.1)))); cx.globalAlpha = Math.min(1, f * 9, (1 - f) * 9); cx.drawImage(d, Math.round(x - b / 2), Math.round(y), b, 11); cx.globalAlpha = 1; });
}
// Eendjes: drie bij Klaverdal, en een hele rij door de sluis als je op Regelrecht tikt.
function eenden(z, t) {
  const eend = (s, heen, k) => { if (s < 0 || s > loop.lang) return; const q = op(s), x = q.x + q.nx * q.r * 0.42, y = q.y + q.ny * q.r * 0.42; if (inBeeld(z, x, y, 20)) vaart('eend#' + (((-Math.round(q.hoek / (Math.PI / 2)) + (heen ? 0 : 2)) % 4 + 4) % 4), x, y + (rust ? 0 : Math.round(Math.sin(t / 300 + k * 2) * 0.7))); };
  const h = bij(...M.midden.leesspel) + 96, a = rust ? 0 : t / 15000; for (let k = 0; k < 3; k++) eend(h + Math.sin(a) * 44 - k * 15 * Math.sign(Math.cos(a) || 1), Math.cos(a) > 0, k);
  if (spektakel?.id === 'tenzij') { const v = bij(...M.midden.tenzij) - 96 + (rust ? 80 : (t - spektakel.t) / 1000 * 32); for (let k = 0; k < 6; k++) eend(v - k * 15, true, k); }
}
// De reiger vliegt als enige tegen de stroom in, met een briefje in zijn snavel.
function vlucht(t) {
  const s = reiger.s0 - (t - reiger.t) / 1000 * 62; if (s < 0) { reiger = null; return; }
  const q = op(s), w = op(Math.max(0, s - 60)), rechts = vorm === 'staand' && w.x > q.x; reiger.x += (q.x - reiger.x) * 0.06; reiger.y += (q.y - reiger.y) * 0.06;
  cx.globalAlpha = 0.16; cx.fillStyle = '#14233f'; for (let i = -2; i <= 2; i++) cx.fillRect(Math.round(reiger.x - 11 + Math.abs(i) * 3), Math.round(reiger.y + 6 + i), 22 - Math.abs(i) * 6, 1); cx.globalAlpha = 1;
  teken('reiger/vlieg' + (Math.floor(t / 230) % 2 ? 'A' : 'B') + (rechts ? 1 : 2), reiger.x, reiger.y - 22 + Math.sin(t / 460) * 2);
}
function vlinders(z, t) { for (let i = 0; i < 9; i++) { const c = M.midden[['hup', 'leesspel', 'los'][i % 3]], a = (rust ? 0 : t / 1000) * (0.35 + hak(i) * 0.3) + i * 2.1, x = c[0] + (hak(i + 2) - 0.5) * 210 + Math.cos(a) * 15, y = c[1] + 30 + hak(i + 5) * 62 + Math.sin(a * 1.7) * 8; if (!inBeeld(z, x, y, 5)) continue; cx.fillStyle = ['#fff3a8', '#ffffff', '#f6b6c8'][i % 3]; const o = rust || Math.floor(t / 110 + i) % 2; cx.fillRect(Math.round(x) - (o ? 2 : 1), Math.round(y), o ? 2 : 1, 2); cx.fillRect(Math.round(x) + 1, Math.round(y), o ? 2 : 1, 2); cx.fillStyle = '#5b4a55'; cx.fillRect(Math.round(x), Math.round(y), 1, 2); } }
function avondlicht(z, t) {
  const m = M.vuurtoren?.[0];
  if (m && inBeeld(z, m.x, m.y, 320)) { const a = rust ? 0.5 : t / 2600; cx.fillStyle = '#ffeBaa'; for (const k of [0, Math.PI]) for (const [w, d] of [[0.16, 0.11], [0.08, 0.15]]) { cx.globalAlpha = d; cx.beginPath(); cx.moveTo(m.x, m.y); for (const e of [-w, w]) cx.lineTo(m.x + Math.cos(a + k + e) * 300, m.y + Math.sin(a + k + e) * 120); cx.fill(); } cx.globalAlpha = 1; }
  for (let i = 0; i < 46; i++) { const c = M.midden[['hup', 'leesspel', 'los'][i % 3]], x = c[0] + (hak(i + 2) - 0.5) * 290 + Math.sin(t / 2600 + i) * 7, y = c[1] - 40 + hak(i + 5) * 150 + Math.cos(t / 2100 + i * 2) * 5, a = rust ? 0.7 : Math.sin(t / 900 + i * 1.7); if (a < 0.1 || !inBeeld(z, x, y, 5)) continue; cx.globalAlpha = a * 0.28; cx.fillStyle = '#ffe98a'; cx.fillRect(Math.round(x) - 1, Math.round(y) - 1, 3, 3); cx.globalAlpha = a; cx.fillStyle = '#fff6b8'; cx.fillRect(Math.round(x), Math.round(y), 1, 1); cx.globalAlpha = 1; }
}

// ------------------------------------------------------------------ Haak roept iets (tussen haakjes)
function tekenHaak(t) {
  const s = t - haak.t; let x = haak.x, y = haak.y, naam;
  if (haak.id === 'klopt') return;
  if (!haak.weg && s < 900 && !rust) { const f = s / 900, u = 1 - (1 - f) * (1 - f); x += (1 - u) * haak.van; y -= (1 - u) * 96 - Math.sin(f * Math.PI) * 10; naam = 'vlieg' + (Math.floor(s / 110) % 2 ? 'A' : 'B') + (haak.van > 0 ? 3 : 0); }
  else if (haak.weg) { const f = (t - haak.weg) / 1000; if (f > 1.1 || rust) { haak = null; if (rust) tekenStil(); return; } x -= f * f * haak.van * 1.2; y -= f * 130; naam = 'vlieg' + (Math.floor(f * 9) % 2 ? 'A' : 'B') + (haak.van > 0 ? 0 : 3); }
  else naam = !rust && s < 3200 ? (Math.floor(s / 150) % 2 ? 'praatA' : 'praatB') : s % 3900 < 150 && !rust ? 'knipper' : 'rust';
  teken('haak/' + naam, x, y, cx, true);
}
const beurt = {};
function roep(q) {
  const t = performance.now(), [mx, my] = M.midden[q.id], [bx, by, paal] = M.bord[q.id], tekst = q.haak[(beurt[q.id] = (beurt[q.id] ?? -1) + 1) % q.haak.length];
  const x = mx + bx + (q.id === 'klopt' ? -20 : 27), y = my + by - paal - BORD + 1, kant = x > B / 2 && vorm === 'staand' ? 1 : -1;
  const er = haak && haak.id === q.id && !haak.weg; if (!er) haak = { id: q.id, x, y, t, van: 190 * kant }; else haak.t = t - 900;
  const zo = zichtbaar(); if (x - 76 < zo.x || x + 76 > zo.x + zo.b || y - 96 < zo.y || y + 60 > zo.y + zo.h) naarPlaats(q.id);          // half buiten beeld: eerst erheen
  clearTimeout(roep.klok); clearTimeout(roep.uit); haakVak.hidden = true; blij[q.id] = t; spektakel = { id: q.id, t };
  roep.klok = setTimeout(() => {
    haakVak.replaceChildren(maak('p', '', tekst)); haakVak.hidden = false; zegt.textContent = '(' + tekst + ')';
    const r = haakVak.getBoundingClientRect(), z = zichtbaar(), b = r.width / p, h = r.height / p, rand = 12;
    haakVak.style.left = Math.max(z.x + rand, Math.min(z.x + z.b - b - rand, x - b / 2)) * p + 'px'; haakVak.style.top = Math.max(z.y + 6, y - 50 - h) * p + 'px';
    if (q.stem) new Audio(q.stem).play().catch(() => {});                       // later: de stem van Haak, in plaatsen.json
    roep.uit = setTimeout(stilHaak, 7000);
  }, er || q.id === 'klopt' || rust ? 60 : 860);
  kunstje[q.id]?.(t); if (rust) tekenStil();
}
function stilHaak() { clearTimeout(roep.klok); clearTimeout(roep.uit); haakVak.hidden = true; spektakel = null; if (haak && !haak.weg) { if (haak.id === 'klopt') haak = null; else haak.weg = performance.now(); } if (rust) { haak = null; tekenStil(); } }
const kreet = (x, y, tekst) => { const k = maak('span', 'kreet', tekst); k.setAttribute('aria-hidden', 'true'); k.style.left = x * p + 'px'; k.style.top = y * p + 'px'; land.append(k); setTimeout(() => k.remove(), 1600); };
const vogels = (x, y, n, wit) => { if (!rust) for (let i = 0; i < n; i++) zwerm.push({ x: x + (hak(i) - 0.5) * 16, y: y + hak(i + 3) * 10, vx: (hak(i + 1) - 0.5) * 96, vy: -14 - hak(i + 2) * 22, t: performance.now() + i * 45, f: hak(i + 6), wit }); };
// Wat er gebeurt op een plaats die nog niet af is.
const kunstje = {
  hup() { const [mx, my] = M.midden.hup, [bx, by] = M.bord.hup; [['s', -36, -19], ['oe', 0, 0], ['p', 36, 19]].forEach(([k, van, naar]) => { const e = maak('span', 'klank', k); e.setAttribute('aria-hidden', 'true'); e.style.cssText = `left:${(mx + bx + 34) * p}px;top:${(my + by + 20) * p}px;--van:${van};--naar:${naar}`; land.append(e); setTimeout(() => e.remove(), 2000); }); },
  klopt() { const k = M.klok?.[0]; if (k) { kreet(k.x + 8, k.y + 4, 'BOINK'); vogels(k.x, k.y - 46, 9); } },
  tenzij() { const [x, y] = M.midden.tenzij; vogels(x + 84, y - 130, 5); },
  bron() { const v = M.vuurtoren?.[0]; if (v) { vogels(v.x, v.y, 8, true); walvis = { x: vorm === 'staand' ? 120 : 2530, y: vorm === 'staand' ? 2112 : 384, t: performance.now() }; } const [x, y] = M.midden.bron; kreet(vorm === 'staand' ? x - 96 : x + 92, vorm === 'staand' ? y + 8 : y - 128, 'TOET'); },
};

// ------------------------------------------------------------------ de plaatsen
const opBord = (q) => { const b = maak('span', 'bord'); b.append(maak('b', '', q.spel), maak('small', '', q.naam)); return b; };
function zetPlaatsen(l) {
  plaatsen = l.filter((q) => M.midden[q.id]).map((q) => ({ ...q, klaar: q.klaar === 'ja' || q.klaar === true }));
  lijst.replaceChildren(...plaatsen.map((q) => {
    const li = maak('li', 'p-' + q.id), k = maak(q.klaar ? 'a' : 'button', 'plaats'); k.append(opBord(q)); k.dataset.id = q.id;
    if (q.klaar) { k.href = q.adres; k.setAttribute('aria-label', 'Speel ' + q.spel + ', in ' + q.naam); } else { k.type = 'button'; k.setAttribute('aria-label', q.spel + ', in ' + q.naam + ': komt nog'); }
    for (const [e, w] of [['pointerenter', q.id], ['focus', q.id], ['pointerleave', null], ['blur', null]]) k.addEventListener(e, () => { wijst = w; if (rust) tekenStil(); });
    k.addEventListener('focus', () => { if (k.matches(':focus-visible')) naarPlaats(q.id); });
    k.addEventListener('click', (ev) => { if (gesleept) { ev.preventDefault(); return; } if (!q.klaar) { roep(q); return; } ga(ev, q); });
    li.append(k); return li;
  }));
  $('#uitleg-plaatsen').replaceChildren(...plaatsen.map((q) => {
    const li = maak('li'), wie = maak('span', 'wie'), naam = q.naam + ': ' + q.spel; li.append(maak('span', 'groep', 'Groep ' + q.groep));
    if (q.klaar) { const a = maak('a', '', naam); a.href = q.adres; wie.append(a); } else wie.append(naam, maak('span', 'stand', ' (komt nog)'));
    li.append(wie, maak('span', 'avi', q.niveau), maak('span', 'leert', q.leert)); return li;
  }));
}
// Naar een spel: de kaart komt dichterbij, en dan gaat de pagina open.
function ga(ev, q) {
  bewaar('laatst', q.id); blij[q.id] = performance.now();
  if (rust || ev.metaKey || ev.ctrlKey || ev.shiftKey || ev.altKey || ev.button) return;
  ev.preventDefault(); const [x, y] = M.midden[q.id], [bx, by] = M.bord[q.id]; land.style.transformOrigin = `${(x + bx * 0.5) * p}px ${(y + by - 60) * p}px`; wortel.classList.add('gaat'); setTimeout(() => { location.href = q.adres; }, 560);
}
addEventListener('pageshow', () => wortel.classList.remove('gaat'));

// ------------------------------------------------------------------ schuiven: vinger, wiel, muis, toetsen, pijlen
let gesleept = false, greep = null;
schuif.addEventListener('wheel', (e) => { if (vorm === 'liggend' && !e.ctrlKey && Math.abs(e.deltaY) > Math.abs(e.deltaX)) { e.preventDefault(); schuif.scrollLeft += e.deltaY * (e.deltaMode ? 30 : 1); } }, { passive: false });
schuif.addEventListener('pointerdown', (e) => {
  gesleept = false; const r = land.getBoundingClientRect(), x = (e.clientX - r.left) / p, y = (e.clientY - r.top) / p, q = loop && op(fles.s);
  if (q && Math.hypot(q.x - x, q.y - y) < 20) { fles.duik = performance.now(); fles.s += 26; }                     // de fles blijft altijd net buiten bereik
  if (haak && !e.target.closest('.plaats')) stilHaak();
  if (e.pointerType === 'mouse' && e.button === 0) greep = { x: e.clientX, y: e.clientY, l: schuif.scrollLeft, t: schuif.scrollTop };
});
addEventListener('pointermove', (e) => { if (!greep) return; const dx = e.clientX - greep.x, dy = e.clientY - greep.y; if (!gesleept && Math.hypot(dx, dy) < 6) return; gesleept = true; schuif.classList.add('sleept'); schuif.scrollLeft = greep.l - dx; schuif.scrollTop = greep.t - dy; });
addEventListener('pointerup', () => { greep = null; schuif.classList.remove('sleept'); setTimeout(() => { gesleept = false; }, 0); });
land.addEventListener('dragstart', (e) => e.preventDefault());
const dichtst = () => { const z = zichtbaar(), c = vorm === 'staand' ? z.y + z.h / 2 : z.x + z.b / 2, k = vorm === 'staand' ? 1 : 0; return plaatsen.reduce((a, q, i) => Math.abs(M.midden[q.id][k] - c) < Math.abs(M.midden[plaatsen[a].id][k] - c) ? i : a, 0); };
const stap = (d) => { const z = zichtbaar(), k = vorm === 'staand' ? 1 : 0, c = k ? z.y + z.h / 2 : z.x + z.b / 2, n = plaatsen.filter((q) => d > 0 ? M.midden[q.id][k] > c + 30 : M.midden[q.id][k] < c - 30); if (n.length) naarPlaats((d > 0 ? n[0] : n[n.length - 1]).id); else schuif.scrollTo({ [k ? 'top' : 'left']: d > 0 ? 1e6 : 0, behavior: rust ? 'auto' : 'smooth' }); };
addEventListener('keydown', (e) => {
  if (uitleg.open || e.metaKey || e.ctrlKey || e.altKey || !plaatsen.length) return;
  const d = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key]; if (e.key === 'Escape') { stilHaak(); return; }
  if (!d && e.key !== 'Home' && e.key !== 'End') return; e.preventDefault();
  const nu = plaatsen.findIndex((q) => q.id === document.activeElement?.dataset?.id), i = e.key === 'Home' ? 0 : e.key === 'End' ? plaatsen.length - 1 : nu < 0 ? dichtst() : Math.max(0, Math.min(plaatsen.length - 1, nu + d));
  lijst.children[i].firstChild.focus();
});
function pijlen() { const k = vorm === 'staand', s = k ? schuif.scrollTop : schuif.scrollLeft, m = (k ? H * p - schuif.clientHeight : B * p - schuif.clientWidth); $('.verder').hidden = s > (k ? 60 : m - 12); $('.terug').hidden = s < 12; }
$('.verder').addEventListener('click', () => stap(1)); $('.terug').addEventListener('click', () => stap(-1));
schuif.addEventListener('scroll', () => { pijlen(); if (rust) tekenStil(); }, { passive: true });

// ------------------------------------------------------------------ dag en avond, en voor grote mensen
const hemel = $('#hemel'), zetHemel = () => { hemel.setAttribute('aria-label', licht === 'avond' ? 'Maak het dag' : 'Maak het avond'); $('meta[name=theme-color]').content = licht === 'avond' ? '#232a58' : '#8CC6EE'; };
land.append(hemel);
hemel.addEventListener('click', () => { licht = licht === 'avond' ? 'dag' : 'avond'; wortel.dataset.licht = licht; zetHemel(); zetBlad(true); if (rust) tekenStil(); });
$('#groot').addEventListener('click', () => { $('#beweegt').checked = !rust; uitleg.showModal(); });
uitleg.addEventListener('click', (e) => { if (e.target === uitleg) uitleg.close(); });
$('#beweegt').addEventListener('change', (e) => { bewaar('beweegt', e.target.checked ? 'ja' : 'nee'); zetRust(); start(); });
wilRust.addEventListener('change', () => { zetRust(); start(); });

// ------------------------------------------------------------------ de klok
let bezig = 0, laatst = 0;
const tekenStil = () => { cancelAnimationFrame(tekenStil.k); tekenStil.k = requestAnimationFrame(() => beeld(performance.now(), 0)); };
function tik(t) {
  bezig = requestAnimationFrame(tik); if (t - laatst < 38) return; const dt = Math.min(120, t - laatst); laatst = t; beeld(t, dt);
  if (!reiger && t > sindsdien) { const z = zichtbaar(), x = vorm === 'staand' ? B / 2 : z.x + z.b + 90, y = vorm === 'staand' ? z.y + z.h + 90 : 300, s0 = Math.min(loop.lang - 10, bij(x, y)), q = op(s0); reiger = { s0, t, x: q.x, y: q.y }; sindsdien = t + 52000; }
  if (!walvis && Math.floor(t / 26000) !== walvisBeurt) { walvisBeurt = Math.floor(t / 26000); walvis = { x: vorm === 'staand' ? 70 + hak(t) * 180 : 2512 + hak(t) * 50, y: vorm === 'staand' ? 2100 + hak(t + 1) * 90 : 372 + hak(t + 1) * 44, t }; }
}
let walvisBeurt = 0;
function start() { cancelAnimationFrame(bezig); if (rust) tekenStil(); else if (!document.hidden) { laatst = performance.now(); bezig = requestAnimationFrame(tik); } }
document.addEventListener('visibilitychange', () => { if (document.hidden) cancelAnimationFrame(bezig); else start(); });

// ------------------------------------------------------------------ beginnen
(async () => {
  zetRust(); zetHemel(); pas();
  const uitHtml = [...lijst.querySelectorAll('li')].map((li) => { const a = $('a', li); return { id: li.className.slice(2), naam: $('.bord small', li).textContent, spel: $('.bord b', li).textContent, groep: '', niveau: '', leert: '', klaar: a ? 'ja' : 'nee', adres: a?.href ?? '', haak: ['Hier wordt nog gebouwd.'] }; });
  const [l] = await Promise.all([fetch('plaatsen.json').then((r) => r.json()).then((j) => j.plaatsen).catch(() => uitHtml), laad('leven').then((i) => { vel = i; if (i) velNacht = nachtvel(i); })]);
  zetPlaatsen(l); begonnen = true; sindsdien = performance.now() + 5000;
  const was = bewaar('laatst'); if (was && M.midden[was]) naarPlaats(was, false);
  addEventListener('resize', pas); breed.addEventListener('change', pas); pijlen(); start(); wortel.classList.add('klaar');
})();
})();
