// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt Hup in een browser zonder scherm, met een nagedaan vingertje op de bollen, en maakt foto's.
//   node gereedschap/spel/speel.mjs [--browser webkit|firefox = de browser van een iPad, of Firefox (in een nagedaan scherm)] [--map tmp/uit] [--maat 360x640] [--hoofdstuk 1 | 0 = los spelen met de bollen] [--vanaf 3] [--foto tmp/foto/a] [--max 50] [--dpr 2] [--titel = alleen het beginscherm] [--stappen] [--midden = tikt en veegt over het midden van de harmonica, niet aan de einden] [--echt = op het tempo van een kind; anders vlugger] [--praat = wat het spel zegt, ook elk geluid dat begint, met de tel erbij]
// Elke nieuwe stap en elke nieuwe zin geeft een foto. Eindigt met UIT, of met waar het bleef hangen.
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; }, vlag = (n) => a.includes('--' + n);
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb), nooit het echte
const { serveer } = require('./serveer.js');
const [b, h] = opt('maat', '360x640').split('x').map(Number), max = +opt('max', 50) * 1000, foto = opt('foto', ''), nr_h = opt('hoofdstuk', '1');
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit') });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});      // zonder videokaart: die is bezet
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 1), hasTouch: true });
const p = await ctx.newPage(), fouten = [], begin = Date.now();
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 300)); if (vlag('praat')) console.log(((Date.now() - begin) / 1000).toFixed(2), t); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
if (opt('traag', '') && soort === 'chromium') await (await ctx.newCDPSession(p)).send('Emulation.setCPUThrottlingRate', { rate: +opt('traag', 1) });      // --traag 6: een zes keer zo trage computer
await p.goto(`${url}?vanaf=${opt('vanaf', '')}${vlag('echt') ? '' : '&vlug=1'}`);
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const mid = (v) => [v[0] + v[2] / 2, v[1] + v[3] / 2], tik = async (v) => { await p.mouse.click(...mid(v)); };
if (foto) fs.mkdirSync(foto, { recursive: true });
let nr = 0, was = '', uit = false, speelt = false;
const maakFoto = async (naam) => { if (foto) await p.screenshot({ timeout: 8000, path: `${foto}/${String(nr++).padStart(2, '0')}-${naam.replace(/[^a-z0-9]+/gi, '_')}.png` }).catch(() => console.log('foto lukt niet:', naam)); };
async function sleep(punten, ms, halverwege) { await p.mouse.move(...punten[0]); await p.mouse.down(); for (let i = 1; i < punten.length; i++) { await p.mouse.move(...punten[i]); await slaap(ms / punten.length); if (halverwege && i === Math.floor(punten.length / 2)) await maakFoto(halverwege); } await p.mouse.up(); }
const recht = (v, n, k = 14) => Array.from({ length: k + 1 }, (_, i) => [v[0] + (n[0] - v[0]) * i / k, v[1] + (n[1] - v[1]) * i / k]);
while (Date.now() - begin < max) {
  const s = await stand(), r = s.regie, w = r?.wacht ?? {}, k = s.knoppen ?? {}, hier = `${s.scherm}-${r?.stap ?? ''}-${w.soort ?? ''}-${r?.zin ?? ''}-${r?.geplakt?.length ?? ''}`;
  if (s.scherm && hier !== was) { was = hier; await slaap(350); await maakFoto(hier); if (vlag('stappen')) console.log(((Date.now() - begin) / 1000).toFixed(1), hier); if (vlag('titel')) break; continue; }
  if (s.scherm === 'titel') { if (r === undefined && speelt) { uit = true; break; } const v = nr_h === '0' ? k.bollen : nr_h === '1' ? k.speel : k['hoofdstuk' + nr_h]; if (v) await tik(v); else if (k.verder) await tik(k.verder); await slaap(900); continue; }
  if (r) speelt = true;
  if (w.soort === 'tik' && k.doel) { await tik(k.doel); await slaap(350); }
  if ((w.soort === 'hou' || w.soort === 'houvast') && k.doel) { await p.mouse.move(...mid(k.doel)); await p.mouse.down(); await slaap(900); await maakFoto('houdt'); await p.mouse.up(); await slaap(400); }
  if (w.soort === 'breng' && k.doel && k.naar) { await sleep(recht(mid(k.doel), mid(k.naar)), 900, 'brengt'); await slaap(500); }
  if (w.soort === 'sleep' && k.doel && k.naar) { await sleep(recht(mid(k.doel), mid(k.naar)), 900); await slaap(400); }
  const l = Object.entries(k).filter(([n]) => n.startsWith('bol:')).sort(([x], [y]) => +x.split(':')[1] - +y.split(':')[1]).map(([n, v]) => [n.split(':')[2], mid(v), v[2]]);
  if (w.soort === 'los' && l.length && !r.bezig && !r.zin) { const q = l[0][1]; await sleep(recht(q, [q[0] - 10, q[1] - 60 * b / 270]), 500, 'trekt-eraf'); await slaap(400); continue; }
  if (w.soort === 'plak' && w.wat.startsWith('#') && l.length && !r.bezig) {            // de brokken van een lied: trek het eerste dat verkeerd hangt eraf, en zet het waar het hoort; hangen ze goed, dan schuift hij ze een voor een aan
    const kaal = (b) => b.replace('#', '').split('_')[0], goed = w.wat.split('#').filter(Boolean).map(kaal), nu = l.map((q) => kaal(q[0])), i = goed.findIndex((g, n) => g !== nu[n]), f = b / 270;
    if (vlag('anders') && (r.geplakt.length < +opt('anders', 2)) && r.vast) { await slaap(2500); continue; }
    if (i >= 0 && !(vlag('anders') && r.geplakt.length < +opt('anders', 2))) {
      const j = nu.indexOf(goed[i], i + 1), q = l[j][1]; await sleep([...recht(q, [q[0], q[1] - 62 * f]), ...recht([q[0], q[1] - 62 * f], [l[i][1][0] - 26 * f, q[1] - 62 * f])], 1100, 'tilt-' + j + '-' + i); await slaap(250);
      const n2 = Object.entries((await stand()).knoppen ?? {}).filter(([n]) => n.startsWith('bol:')).length; if (n2 < 4) await slaap(400);
    } else if (!r.vast) for (let n = 1; n < l.length; n++) {
      const q = Object.entries((await stand()).knoppen ?? {}).filter(([x]) => x.startsWith('bol:')).sort(([x], [y]) => +x.split(':')[1] - +y.split(':')[1]).map(([, v]) => mid(v)); if (q.length < l.length) break;
      await sleep(recht(q[n], [q[n - 1][0] + 42 * f, q[n - 1][1]]), 500, n === 2 ? 'schuift' : ''); await slaap(200);
    }
    await slaap(400); continue;
  }
  if (w.soort === 'plak' && l.length && !r.bezig && !r.zin) {
    if (r.vast && r.bollen.join('') !== w.wat) {                                  // omdraaien: aan het linkereind pakken en over de top naar rechts
      const m = l[Math.floor(l.length / 2)][1], R = Math.abs(l[0][1][0] - m[0]); await sleep(Array.from({ length: 26 }, (_, i) => [m[0] + Math.cos(Math.PI + i / 25 * Math.PI) * R, m[1] + Math.sin(Math.PI + i / 25 * Math.PI) * R]), 900, 'draait');
    // De eindbol schuift tot tegen zijn buurbol: bij vier bollen trok een veeg naar de tweede bol de rij weer los (op 390 breed bleef lamp zo hangen).
    } else if (!r.vast) { const m = l[Math.floor(l.length / 2)][1]; for (const [i, kant] of [[0, -1], [l.length - 1, 1]]) { const nu = (await stand()).knoppen ?? {}, q = Object.entries(nu).filter(([n]) => n.startsWith('bol:')).sort(([x], [y]) => +x.split(':')[1] - +y.split(':')[1]).map(([, v]) => mid(v)); if (q.length !== l.length) break; const buur = q[i === 0 ? 1 : q.length - 2]; await sleep(recht(q[i], [buur[0] + kant * l[0][2] * 0.7, buur[1]]), 800, i === 0 ? 'schuift' : ''); await slaap(300); } }
    await slaap(500);
  }
  if (w.soort === 'veeg') { const P = [[50, 293], [94, 304], [123, 284], [110, 249], [152, 212], [203, 190], [214, 178], [166, 158], [142, 145], [190, 120]].map(([x, y]) => [x * b / 270, h - (360 - y) * b / 270]); await sleep(P, 1600, 'zingt'); }
  if (w.soort === 'trek' && vlag('midden') && l.length > 1 && !r.bezig && !r.zin) {      // zoals de proefspeler: een tik, en een veeg ergens over het midden, niet aan de einden
    const m = l[Math.floor(l.length / 2)][1]; await tik([m[0] - 2, m[1] - 2, 4, 4]); await slaap(400); await maakFoto('na-tik'); await sleep(recht([m[0] - 30, m[1]], [m[0] + 50, m[1] + 4]), 400); await slaap(300); await maakFoto('na-veeg');
  } else if (w.soort === 'trek' && l.length > 1 && !r.bezig && !r.zin) { const y = l[0][1][1]; await sleep(recht(l.at(-1)[1], [b - 24, y]), 700, 'trekt'); await slaap(150); const nu = (await stand()).knoppen ?? {}, q = Object.entries(nu).find(([n]) => n.startsWith('bol:0:')); if (q && (await stand()).regie?.wacht?.soort === 'trek') await sleep(recht(mid(q[1]), [24, y]), 700); await slaap(500); await maakFoto('open'); }
  await slaap(120);
}
await maakFoto('eind');
console.log(uit ? `UIT na ${((Date.now() - begin) / 1000).toFixed(0)} s` : `gestopt bij ${was}`, fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'geen fouten');
await ctx.close(); await br.close(); srv.close(); process.exit(0);
