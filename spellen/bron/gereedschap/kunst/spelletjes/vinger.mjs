// SPDX-License-Identifier: GPL-3.0-or-later
// Slepen met een echte vinger en knijpen met twee, in de browser:  node gereedschap/kunst/spelletjes/vinger.mjs [--map tmp/uit-sp]
import { createRequire } from 'module';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; };
const { chromium } = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright');
const { serveer } = require('../../spel/serveer.js');
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit-sp') });
const br = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const ctx = await br.newContext({ viewport: { width: 360, height: 640 }, deviceScaleFactor: 1, hasTouch: true, isMobile: true }), p = await ctx.newPage(), cdp = await ctx.newCDPSession(p);
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const wacht = async (f) => { const t = Date.now(); let s = {}; while (Date.now() - t < 20000) { s = await stand(); if (f(s)) return s; await slaap(150); } return s; };
const raak = (type, punten) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: punten.map(([x, y], id) => ({ x, y, id })) });
const sleep = async (van, naar) => { await raak('touchStart', van); for (let i = 1; i <= 8; i++) { await raak('touchMove', van.map((q, n) => [q[0] + (naar[n][0] - q[0]) * i / 8, q[1] + (naar[n][1] - q[1]) * i / 8])); await slaap(30); } await raak('touchEnd', []); await slaap(400); };
const tik = async (n) => { const k = (await wacht((s) => s.knoppen?.[n])).knoppen[n]; await p.touchscreen.tap(k[0] + k[2] / 2, k[1] + k[3] / 2); await slaap(900); };
await p.goto(`${url}?oor=geen&mic=nee`); await wacht((s) => s.scherm === 'titel'); await slaap(500); await tik('spelletjes'); await tik('schrappen');
let w = (await wacht((s) => s.knoppen?.woord_1)).knoppen.woord_1;
await sleep([[w[0] + 3, w[1] + w[3] / 2]], [[w[0] + w[2] - 3, w[1] + w[3] / 2]]);
console.log('een vinger door "bijna":', (await stand()).kop);
await tik('terug'); await tik('uitsnede');
let s = await wacht((q) => q.knoppen?.kader), k = s.knoppen.kader, m = [k[0] + k[2] / 2, k[1] + k[3] / 2];
console.log('voor:', JSON.stringify(s.kader), s.kop);
await sleep([m], [[m[0], m[1] - 30]]); s = await stand(); console.log('een vinger omhoog:', JSON.stringify(s.kader), s.kop);
k = s.knoppen.kader; m = [k[0] + k[2] / 2, k[1] + k[3] / 2];
await sleep([[m[0] - 15, m[1]], [m[0] + 15, m[1]]], [[m[0] - 40, m[1]], [m[0] + 40, m[1]]]); s = await stand(); console.log('twee vingers uit elkaar:', JSON.stringify(s.kader), s.kop);
await br.close(); srv.close(); process.exit(0);
