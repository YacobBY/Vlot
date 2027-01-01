// SPDX-License-Identifier: GPL-3.0-or-later
// Sleept met echte aanraakgebeurtenissen (geen muis) een emmer naar boven je hoofd, in de vrije straat, en kijkt of hij daar blijft:   node gereedschap/spel/vinger.mjs [foto.png]
import { createRequire } from 'module';
const require = createRequire(import.meta.url), { chromium } = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require('./serveer.js');
const { srv, url } = await serveer({ map: 'tmp/uit' });
const br = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--mute-audio'] });
const ctx = await br.newContext({ viewport: { width: 360, height: 640 }, deviceScaleFactor: 1, hasTouch: true, isMobile: true });
const p = await ctx.newPage(), cdp = await ctx.newCDPSession(p), fouten = [];
p.on('console', (m) => { if (m.type() === 'error' || /SCRIPT ERROR/.test(m.text())) fouten.push(m.text().slice(0, 200)); });
await p.goto(`${url}?vlug=1&bord=bord3`);
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({})), mid = (v) => ({ x: v[0] + v[2] / 2, y: v[1] + v[3] / 2 });
const raak = (type, q) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: q ? [{ ...q, id: 1 }] : [] });
const wacht = async (f, s = 25) => { const t = Date.now(); while (Date.now() - t < s * 1000) { const k = await stand(); if (f(k)) return k; await slaap(200); } return stand(); };
const tik = async (v) => { await raak('touchStart', mid(v)); await slaap(70); await raak('touchEnd'); };
let s = await wacht((k) => k.scherm === 'titel' && k.knoppen?.straat);
await slaap(600); await tik(s.knoppen.straat);
s = await wacht((k) => k.regie?.wacht?.soort === 'regel');
await tik(s.knoppen['woord:hoed']); await slaap(500);
const open = (await stand()).knoppen;
const a = mid(open['tas:emmer']), b = mid(open['kring:boven']);
await raak('touchStart', a);
for (let i = 1; i <= 12; i++) { await raak('touchMove', { x: a.x + (b.x - a.x) * i / 12, y: a.y + (b.y - a.y) * i / 12 }); await slaap(40); }
await slaap(200); await raak('touchEnd');
s = await wacht((k) => k.regie?.t?.boven === 'emmer', 6);
const goed = s.regie?.t?.boven === 'emmer';
if (process.argv[2]) { await slaap(1500); await p.screenshot({ path: process.argv[2] }); }
console.log(goed ? 'VINGER GOED: de emmer staat op zijn hoofd' : 'VINGER MIS: ' + JSON.stringify(s.regie?.t), fouten.length ? fouten : 'geen fouten');
await br.close(); srv.close(); process.exit(goed ? 0 : 1);
