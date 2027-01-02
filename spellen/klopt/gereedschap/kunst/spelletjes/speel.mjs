// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt de spelletjes na in een browser zonder scherm en zonder videokaart, vanaf het beginscherm, en maakt foto's.
//   node gereedschap/kunst/spelletjes/speel.mjs [--map tmp/uit-spelletjes] [--browser webkit|firefox] [--maat 360x640] [--foto tmp/foto/web] [--spel machine|dader|alibi|sporen]
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; };
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb)
const { serveer } = require('../../spel/serveer.js');
const [b, h] = opt('maat', '360x640').split('x').map(Number), foto = opt('foto', 'tmp/foto/web'), welk = opt('spel', 'machine');
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit-spelletjes') });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt("dpr", 1), hasTouch: true });
const p = await ctx.newPage(), fouten = [];
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR|ERROR:/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 300)); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
await p.goto(`${url}?oor=geen&mic=nee`); fs.mkdirSync(foto, { recursive: true });
const begin = Date.now(); let nr = 0;
const maak = async (n) => p.screenshot({ path: `${foto}/${welk}-${nr++}-${n}.png` }).catch(() => {});
const wacht = async (f, ms = 15000) => { const t = Date.now(); while (Date.now() - t < ms) { const s = await stand(); if (f(s)) return s; await slaap(120); } console.log('KWAM NIET:', f.toString().slice(0, 90), JSON.stringify(await stand()).slice(0, 400)); return stand(); };
const vak = async (naam) => { const k = (await stand()).knoppen ?? {}; const n = Object.keys(k).find((q) => q === naam || q.endsWith('_' + naam) || q.startsWith(naam + '_')); if (!n) { console.log('GEEN VAK', naam, Object.keys(k).join(' ').slice(0, 300)); return [0, 0]; } const v = k[n], r = await p.evaluate(() => { const c = document.querySelector('canvas'), q = c.getBoundingClientRect(); return [q.x, q.y, q.width / c.width, q.height / c.height]; }); return v[0] > b * 1.01 || r[2] < 0.99 ? [v[0] + v[2] / 2, v[1] + v[3] / 2] : [v[0] + v[2] / 2, v[1] + v[3] / 2]; };
const tik = async (n) => { const q = await vak(n); await p.touchscreen.tap(...q); await slaap(220); };
const sleep = async (n, m) => { const q = await vak(n), w = await vak(m); await p.mouse.move(...q); await p.mouse.down(); await p.mouse.move((q[0] + w[0]) / 2, (q[1] + w[1]) / 2, { steps: 3 }); await p.mouse.move(...w, { steps: 3 }); await p.mouse.up(); await slaap(380); };
await wacht((s) => s.scherm === 'titel' && !s.wisselt, 40000); await slaap(900); await maak('titel');
await tik('spelletjes'); await wacht((s) => s.scherm === 'spelletjes'); await slaap(900); await maak('prikbord');
await tik('spel_' + welk); await wacht((s) => s.spel === welk); await slaap(700); await maak('begin');
if (welk === 'machine') {
  await tik('machine_sokken'); await slaap(900); await maak('sokken');
  await sleep('slot0', 'spot_op'); await sleep('slot1', 'spot_rechts'); for (const q of ['slot2', 'slot3', 'slot5']) await sleep(q, 'spot_op'); await maak('gebouwd');
  const w = await vak('wiel'); await p.touchscreen.tap(w[0] + 14, w[1]); await slaap(500); await maak('wiel'); await tik('hendel');
  const s = await wacht((q) => q.fase === 'na', 25000); await slaap(5200); await maak('na'); console.log('machine goed:', s.goed, JSON.stringify((await stand()).zegt));
}
if (welk === 'dader') {
  await tik('tekenen'); await slaap(500); const s = await stand(); await maak('teken');
  for (const d of ['lijf', 'kleur', 'oren', 'neus', 'hoed', 'staart', 'loop']) { await tik('tab_' + d); await tik('kies_' + s.doel[d]); }
  await maak('getekend'); await tik('lopen'); await slaap(3500); await maak('straat'); const e = await wacht((q) => q.fase === 'af', 45000); await maak('af'); console.log('dader:', e.fase, JSON.stringify(s.doel));
}
if (welk === 'alibi') { const s = await stand(); for (const i of s.past ?? []) await tik('zin' + i); await slaap(300); await maak('gekozen'); await tik('vertel'); await slaap(3500); await maak('film'); const e = await wacht((q) => q.fase === 'af', 45000); await maak('af'); console.log('alibi:', e.fase, 'botst', e.botst); }
if (welk === 'sporen') {
  await tik('poot_beer'); await sleep('veld_a', 'veld_b'); await sleep('veld_b', 'veld_c'); await maak('spoor'); await tik('klaar'); await tik('wie_eend'); await tik('hoe_tas'); await maak('briefje'); await tik('zet_neer');
  await wacht((q) => q.fase === 'tekening', 40000); await slaap(2500); await maak('tekening'); const e = await wacht((q) => q.fase === 'loopt', 20000); await slaap(3000); await maak('loopt'); console.log('sporen:', e.fase, JSON.stringify(e.gemeten));
}
console.log(`klaar na ${((Date.now() - begin) / 1000).toFixed(0)} s`, fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 6).join('\n') : 'geen fouten');
await br.close(); srv.close(); process.exit(0);
