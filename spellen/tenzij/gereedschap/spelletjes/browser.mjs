// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt de spelletjes in een echte browser zonder scherm, met foto's:   node gereedschap/spelletjes/browser.mjs [--map tmp/uit-spelletjes] [--browser webkit|firefox] [--maat 360x640] [--spel mits] [--foto tmp/foto/browser] stap stap ...
// Een stap is een aantal tellen, de naam van iets om aan te tikken (zie stand().knoppen), sleep:van:naar (met een echte vinger), wild:30 (dertig keer iets aantikken), of foto:naam. Eindigt met GOED, of met de fouten uit de console.
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); if (i < 0) return d; const v = a[i + 1]; a.splice(i, 2); return v; };
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb)
const { serveer } = require('../spel/serveer.js');
const map = opt('map', 'tmp/uit-spelletjes'), [b, h] = opt('maat', '360x640').split('x').map(Number), spel = opt('spel', ''), foto = opt('foto', 'tmp/foto/browser');
fs.mkdirSync(foto, { recursive: true });
const { srv, url } = await serveer({ map });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: 1, hasTouch: true }), p = await ctx.newPage(), fouten = [];
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 300)); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
await p.goto(`${url}?oor=geen`);
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const tot = async (f, ms = 30000) => { const t = Date.now(); while (Date.now() - t < ms) { const s = await stand(); if (f(s)) return s; await slaap(150); } return null; };
const tik = async (n) => { const s = await tot((q) => q.knoppen?.[n], 6000); if (!s) { fouten.push('geen knop ' + n); return; } const v = s.knoppen[n]; await p.touchscreen.tap(v[0] + v[2] / 2, v[1] + v[3] / 2); };
const eerst = await tot((s) => ['titel', 'spelletjes'].includes(s.scherm) && !s.wisselt);      // in het hele spel begint het bij de titel
if (eerst?.scherm === 'titel') { await slaap(600); await p.screenshot({ path: `${foto}/titel.png` }); await tik('spelletjes'); }
if (!await tot((s) => s.scherm === 'spelletjes' && !s.wisselt)) fouten.push('de wegwijzer komt niet');
if (spel) { await tik('spel_' + spel); if (!await tot((s) => s.spel === spel, 8000)) fouten.push('spelletje gaat niet open: ' + spel); }
const cdp = soort === 'chromium' ? await ctx.newCDPSession(p) : null;      // een echte vinger kan alleen Chromium nadoen; de andere slepen met de muis
const sleep = async (van, naar) => { const k = (await stand()).knoppen ?? {}, m = (n) => [k[n][0] + k[n][2] / 2, k[n][1] + k[n][3] / 2]; if (!k[van] || !k[naar]) { fouten.push(`kan niet slepen: ${van} ${naar}`); return; }
  const [x, y] = m(van), [u, w] = m(naar); if (!cdp) { await p.mouse.move(x, y); await p.mouse.down(); for (let i = 1; i <= 10; i++) { await p.mouse.move(x + (u - x) * i / 10, y + (w - y) * i / 10); await slaap(40); } await p.mouse.up(); return; }
  const d = (type, q) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: q ? [{ x: q[0], y: q[1] }] : [] });
  await d('touchStart', [x, y]); for (let i = 1; i <= 10; i++) { await d('touchMove', [x + (u - x) * i / 10, y + (w - y) * i / 10]); await slaap(40); } await d('touchEnd'); };
for (const s of a) { if (s.startsWith('sleep:')) await sleep(...s.split(':').slice(1)); else if (/^[0-9.]+$/.test(s)) await slaap(+s * 1000); else if (s.startsWith('wild:')) { for (let i = 0; i < +s.slice(5); i++) { const k = Object.entries((await stand()).knoppen ?? {}).filter(([n]) => !/^(terug|huis|thuis|weg)$/.test(n)); if (!k.length) { await slaap(400); continue; } const v = k[(i * 7 + 3) % k.length][1]; await p.touchscreen.tap(v[0] + v[2] / 2, v[1] + v[3] / 2); await slaap(450); } }      // wild:30 = dertig keer iets aantikken wat er te tikken valt
  else if (s.startsWith('foto:')) await p.screenshot({ path: `${foto}/${s.slice(5)}.png` }); else await tik(s); }
console.log(fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'GOED', JSON.stringify(await stand()).slice(0, 200));
await ctx.close(); await br.close(); srv.close(); process.exit(fouten.length ? 1 : 0);
