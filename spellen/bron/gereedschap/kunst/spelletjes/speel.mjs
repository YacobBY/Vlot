// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt de spelletjes in een browser zonder scherm, met een vinger:  node gereedschap/kunst/spelletjes/speel.mjs [--map tmp/uit] [--browser webkit|firefox] [--maat 360x640] [--foto tmp/sp/web] [--spel schrappen,uitsnede]
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; };
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb)
const { serveer } = require('../../spel/serveer.js');
const [b, h] = opt('maat', '360x640').split('x').map(Number), foto = opt('foto', 'tmp/sp/web'), wil = opt('spel', 'schrappen,uitsnede,gerucht,getuige').split(',');
fs.mkdirSync(foto, { recursive: true });
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit-sp') });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const p = await (await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 2), hasTouch: true })).newPage(), fouten = [];
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 300)); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const wacht = async (f, ms = 15000) => { const t = Date.now(); while (Date.now() - t < ms) { const s = await stand(); if (f(s)) return s; await slaap(120); } return await stand(); };
const plaat = (n) => p.screenshot({ path: `${foto}/${n}.png`, timeout: 20000 }).catch(() => console.log('foto lukt niet', n));
const midden = (v) => [v[0] + v[2] / 2, v[1] + v[3] / 2];
const tik = async (v) => { await p.touchscreen.tap(...midden(v)); await slaap(250); };
const veeg = async (x0, y0, x1, y1) => { await p.mouse.move(x0, y0); await p.mouse.down(); for (let i = 1; i <= 12; i++) { await p.mouse.move(x0 + (x1 - x0) * i / 12, y0 + (y1 - y0) * i / 12); await slaap(16); } await p.mouse.up(); await slaap(300); };
const knop = async (n, ms) => { const s = await wacht((q) => q.knoppen?.[n], ms); if (!s.knoppen?.[n]) { console.log('GEEN KNOP', n, Object.keys(s.knoppen ?? {}).join(' ')); return false; } await tik(s.knoppen[n]); return true; };
await p.goto(`${url}?oor=geen&mic=nee`);
let s = await wacht((q) => q.scherm === 'titel', 30000);
await slaap(500); await plaat('0-titel');
if (s.knoppen?.zonder) await tik(s.knoppen.zonder);
await knop('spelletjes'); s = await wacht((q) => q.scherm === 'spelletjes'); await slaap(700); await plaat('1-menu');
for (const n of wil) {
  if (!(await stand()).knoppen?.[n]) { console.log('niet in het menu:', n); continue; }
  await knop(n); await slaap(1100); await plaat(`${n}-a`);
  s = await stand();
  if (n === 'schrappen') {
    const w = s.knoppen.woord_1; await veeg(w[0] + 2, w[1] + w[3] / 2, w[0] + w[2] - 2, w[1] + w[3] / 2); await slaap(700); await plaat(`${n}-b`);
    console.log(n, JSON.stringify({ kop: (await stand()).kop, past: (await stand()).past })); await knop('druk'); await slaap(2600); await plaat(`${n}-c`); await knop('volgende'); await slaap(900); await plaat(`${n}-d`);
  } else if (n === 'uitsnede') {
    const k = s.knoppen.kader, [x, y] = midden(k); await veeg(x, y, x, y - 34); await slaap(300); console.log(n, (await stand()).kop); await plaat(`${n}-b`);
    await veeg(x, y - 34, x - 130, y + 10); console.log(n, (await stand()).kop); await plaat(`${n}-c`); await knop('druk'); await slaap(5200); await plaat(`${n}-d`);
  } else if (n === 'gerucht') {
    await wacht((q) => q.beurt === true, 15000); await plaat(`${n}-b`); const w = Object.entries((await stand()).knoppen).find(([q]) => q.startsWith('woord_')); if (w) await tik(w[1]); await slaap(300); await plaat(`${n}-c`);
    const o = Object.entries((await stand()).knoppen).find(([q]) => q.startsWith('kies_')); if (o) await tik(o[1]); await knop('door'); await wacht((q) => q.klaar === true, 20000); await slaap(900); console.log(n, JSON.stringify((await stand()).eind)); await plaat(`${n}-d`);
  } else if (n === 'getuige') {
    await knop('start', 4000); await slaap(3000); await plaat(`${n}-b`); await wacht((q) => q.fase === 'vertel', 15000); await slaap(400); await plaat(`${n}-c`); for (let i = 0; i < 9; i++) { const k = (await stand()).knoppen ?? {}; if (k.speel) break; const o = Object.entries(k).find(([q]) => q.startsWith('kies_')); if (o) await tik(o[1]); if (i === 3) await plaat(`${n}-c2`); } await knop('speel'); await slaap(3500); await plaat(`${n}-d`); await wacht((q) => q.fase === 'klaar', 15000); await slaap(600); await plaat(`${n}-e`);
  }
  await knop('terug'); await slaap(500);
}
console.log(fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'geen fouten');
await br.close(); srv.close(); process.exit(0);
