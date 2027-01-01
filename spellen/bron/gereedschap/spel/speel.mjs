// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt het spel in een browser zonder scherm, met een nagedaan kind dat echt veegt, sleept en tikt, en maakt foto's.
//   node gereedschap/spel/speel.mjs [--maat 360x640] [--hoofdstuk 1] [--vanaf 2] [--kop "Beest in gracht!"] [--knip "foto:beest,foto:in,foto:gracht"] [--teken "!"] [--zin foto:hij] [--foto tmp/foto/a] [--stop ochtend] [--max 60] [--echt]
// Elke nieuwe stap geeft een foto. Eindigt met UIT, of met waar het bleef hangen.
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; }, vlag = (n) => a.includes('--' + n);
const { chromium } = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright');
const { serveer } = require('./serveer.js');
const [b, h] = opt('maat', '360x780').split('x').map(Number), max = +opt('max', 60) * 1000, foto = opt('foto', '');
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit') });
const br = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 2), hasTouch: true });
const p = await ctx.newPage(), fouten = [];
p.on('console', (m) => { const t = m.text(); if (m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) fouten.push(t.slice(0, 300)); if (vlag('praat')) console.log(t); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
if (opt('staat', '')) await ctx.addInitScript(() => {});
await p.goto(`${url}?vanaf=${opt('vanaf', '')}&kop=${encodeURIComponent(opt('kop', ''))}${vlag('echt') ? '' : '&vlug=1'}`);
const begin = Date.now(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const midden = (v) => [v[0] + v[2] / 2, v[1] + v[3] / 2], tik = async (v) => { await p.mouse.click(...midden(v)); };
const sleep = async (van, naar, foto_ = '') => { await p.mouse.move(...van); await p.mouse.down(); for (let i = 1; i <= 8; i++) { await p.mouse.move(van[0] + (naar[0] - van[0]) * i / 8, van[1] + (naar[1] - van[1]) * i / 8); await slaap(22); } if (foto_) { await slaap(160); await maakFoto(foto_); } await p.mouse.up(); await slaap(320); };
if (foto) fs.mkdirSync(foto, { recursive: true });
let nr = 0, was = '', uit = false, speelt = false, geknipt = false, geplakt = false;
const maakFoto = async (naam) => { if (foto) await p.screenshot({ timeout: 8000, path: `${foto}/${String(nr++).padStart(2, '0')}-${naam.replace(/[^a-z0-9]+/gi, '_')}.png` }).catch(() => console.log('foto lukt niet:', naam)); };
const knip = opt('knip', 'foto:beest,foto:in,foto:gracht').split(',').filter(Boolean).map((q) => q.split(':'));
const zoek = (k, w) => Object.entries(k).find(([n]) => n.startsWith('woord:') && n.endsWith(':' + w))?.[1];
async function knippen() {
  for (const [stuk, w] of knip) {
    let s = await stand();
    for (let i = 0; i < 6 && !s.knoppen['map:' + stuk] && s.knoppen['map:la']; i++) { await tik(s.knoppen['map:la']); await slaap(300); s = await stand(); }
    if (s.krant?.nu !== stuk && s.knoppen['map:' + stuk]) { await tik(s.knoppen['map:' + stuk]); await slaap(450); s = await stand(); }
    for (let i = 0; i < 3 && !zoek(s.knoppen, w); i++) { const o = s.knoppen.voorkant ?? s.knoppen.hoek; if (o) { await tik(o); await slaap(450); } s = await stand(); }
    const v = zoek(s.knoppen, w);
    if (!v) { console.log('woord niet gevonden', stuk, w); continue; }
    if (w === knip[0][1]) { await p.mouse.move(v[0] + 4, v[1] + v[3] / 2); await p.mouse.down(); await p.mouse.move(v[0] + v[2] - 2, v[1] + v[3] / 2, { steps: 4 }); await slaap(60); await maakFoto('knipt'); await p.mouse.up(); } else await tik(v);
    await slaap(420);
  }
  await maakFoto('geknipt');
}
async function plakken() {
  let s = await stand(); await tik(s.knoppen['map:krant']); await slaap(500); await maakFoto('leeg_blad');
  for (let i = 0; i < 12; i++) {
    s = await stand(); const hand = s.krant?.hand ?? []; if (!hand.length) break;
    const j = hand.findIndex((t) => t !== '[foto]'), n = j < 0 ? 0 : j;
    if (i === 0) await sleep(midden(s.knoppen['strook:' + n]), midden(s.knoppen['vak:kop']), 'sleept'); else { await tik(s.knoppen['strook:' + n]); await slaap(330); }
  }
  s = await stand();
  for (const t of opt('teken', '!').split('').filter(Boolean)) { if (t === '"') await sleep(midden(s.knoppen['lood:„”']), [midden(s.knoppen['kop:0'])[0], midden(s.knoppen['kop:0'])[1] + 30], 'aanhalen'); else { await tik(s.knoppen['lood:' + t]); await slaap(350); } }
  await maakFoto('geplakt'); s = await stand(); console.log('KOP', s.krant?.kop, '->', s.krant?.tafereel);
  await sleep(midden(s.knoppen.hendel), [midden(s.knoppen.hendel)[0], midden(s.knoppen.hendel)[1] + 60]); await slaap(520); await maakFoto('pers'); await slaap(900); await maakFoto('stapel');
}
while (Date.now() - begin < max) {
  const s = await stand(), r = s.regie, w = r?.wacht ?? {}, k = s.knoppen ?? {};
  const hier = `${s.scherm}-${s.lees ?? ''}-${r?.stap ?? ''}-${w.soort ?? ''}-${w.wat ?? ''}`;
  if (hier !== was && s.scherm) { was = hier; await slaap(600); await maakFoto(hier); if (vlag('stappen')) console.log(((Date.now() - begin) / 1000).toFixed(1), hier); continue; }
  if (r?.stap === opt('stop', '-')) break;
  if (s.scherm === 'titel') { if (speelt) { uit = true; break; } const n = k['hoofdstuk' + opt('hoofdstuk', '1')]; if (n) { await tik(opt('hoofdstuk', '1') === '0' ? k.los : n); await slaap(500); } await slaap(150); continue; }
  if (r) speelt = true;
  if (s.draad !== undefined) {                       // een draad van het ene knipsel naar het andere, tot er een blijft hangen
    const q = Object.entries(k).filter(([n]) => n.startsWith('knipsel:')); let n = s.draad;
    for (let i = 0; i < q.length && !n; i++) for (let j = i + 1; j < q.length && !n; j++) { await sleep(midden(q[i][1]), midden(q[j][1]), i + j === 1 ? 'draad' : ''); n = (await stand()).draad; }
    await slaap(500); await maakFoto('vraag'); const v = (await stand()).knoppen?.verder; if (v) await tik(v); await slaap(700); continue;
  }
  if (s.mussen !== undefined) {                      // het gerucht: een woord veranderen en doorfluisteren
    if (s.mussen === 'jij' && !k.fluister) { await tik(k['keus:zag']); await slaap(300); await maakFoto('mussen'); } else if (k.fluister) { if (s.mussen === 'einde') await maakFoto('mussen_einde'); await tik(k.fluister); await slaap(600); } else await slaap(300);
    continue;
  }
  if (s.kantlijn !== undefined) {                    // langs de kantlijn naar beneden vegen
    if (!s.af) { await p.mouse.move(28, 26); await p.mouse.down(); for (let y = 26; y < h - 150; y += 7) { await p.mouse.move(28, y); await slaap(16); } await p.mouse.up(); await slaap(1200); await maakFoto('kantlijn'); }
    const v = (await stand()).knoppen?.weg; if (v) await tik(v); await slaap(700); continue;
  }
  if (s.uitsnede !== undefined) {                    // het kader naar de tak slepen
    const f = k.foto; await sleep([f[0] + f[2] * 0.37, f[1] + f[3] * 0.54], [f[0] + f[2] * 0.57, f[1] + f[3] * 0.48], 'uitsnede'); await tik(k.weg); await slaap(700); continue;
  }
  if (s.stift !== undefined) {                       // een paar woorden zwart vegen, en ophangen
    if (k.opnieuw && !s.stift) { for (const y of [110, 145, 215]) await sleep([30, y], [b - 60, y]); await maakFoto('stift'); }
    await tik(k.klaar); await slaap(900); await maakFoto('gedicht'); await tik((await stand()).knoppen?.klaar ?? k.klaar); await slaap(800); continue;
  }
  if (s.lees) { await slaap(300); if (k.weg) await tik(k.weg); await slaap(400); continue; }
  if (s.krant) {
    if (s.krant.bezig) { await slaap(200); continue; }
    if (s.krant.dicht?.length) { await tik(k['map:' + s.krant.dicht[0]] ?? k['map:la']); await slaap(600); await maakFoto('open_' + s.krant.dicht[0]); continue; }
    if (k.voorkant) { await tik(k.voorkant); await slaap(600); await maakFoto('achterkant'); continue; }
    if (!geknipt && (['knip', 'plak', 'druk'].includes(r?.stap) || r?.hoofdstuk !== 1)) { await knippen(); geknipt = true; continue; }
    if (geknipt && !geplakt && (['plak', 'druk'].includes(r?.stap) || r?.hoofdstuk !== 1)) { await plakken(); geplakt = true; continue; }
    if (s.krant.praat && k.ballon) await tik(k.ballon);
  } else if (w.soort === 'tik' && k.doel) { await tik(k.doel); await slaap(300); }
  else if (w.soort === 'tik' && k['raak_' + w.wat]) { await tik(k['raak_' + w.wat]); await slaap(300); }
  else if (w.soort === 'kijk') { const e = Object.entries(k).filter(([n]) => n.startsWith('kijk:')); if (k.verder) { await tik(k.verder); await slaap(300); } else if (e.length) { await tik(e[Math.floor(Math.random() * e.length)][1]); await slaap(700); await maakFoto('kijkt'); } }
  await slaap(140);
}
await maakFoto('eind');
console.log(uit ? `UIT na ${((Date.now() - begin) / 1000).toFixed(0)} s` : `gestopt bij ${was}`, fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'geen fouten');
await ctx.close(); await br.close(); srv.close();
process.exit(0);
