// SPDX-License-Identifier: GPL-3.0-or-later
// Een browser die open blijft staan, om stap voor stap in te spelen: eerst kijken, dan pas beslissen wat je doet, net als een kind.
//   node gereedschap/spelletjes/kind.mjs --map tmp/uit-spelletjes --maat 360x640 --poort 7711 --foto tmp/foto/kind &
//   curl -s localhost:7711 -d 'tik:spel_mits 2 foto:a stand'          stappen met een spatie ertussen; `stop` sluit hem af
// Stappen:  1.5 = tellen wachten   tik:naam   dubbel:naam (twee keer vlug)   punt:x:y   sleep:van:naar (namen, of x,y)   half:van:x,y (vast blijven houden)   los   terug (terugknop)   maat:1024x768
//           lees (bij een sluis: doen wat er op het bord staat)   foto:naam   film:naam:tellen:aantal (een rijtje foto's)   stand   knoppen   wild:aantal:zaad (overal tikken)   tot:veld:waarde[:tellen]   herlaad
import { createRequire } from 'module';
import fs from 'fs';
import http from 'http';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; };
const { chromium } = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright');
const { serveer } = require('../spel/serveer.js');
const foto = opt('foto', 'tmp/foto/kind'), [b, h] = opt('maat', '360x640').split('x').map(Number);
fs.mkdirSync(foto, { recursive: true });
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit-spelletjes') });
const br = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required', '--mute-audio'] });
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 1), hasTouch: true }), p = await ctx.newPage();
let fouten = [];
p.on('console', (m) => { const t = m.text(); if (m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) fouten.push(t.slice(0, 400)); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
await p.goto(`${url}?oor=geen`);
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const tot = async (f, ms) => { const t = Date.now(); while (Date.now() - t < ms) { const s = await stand(); if (f(s)) return s; await slaap(80); } return null; };
const cdp = await ctx.newCDPSession(p), raak = (type, q) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: q ? [{ x: q[0], y: q[1] }] : [] });
const plek = async (n) => { if (/^-?[\d.]+,-?[\d.]+$/.test(n)) return n.split(',').map(Number); const s = await tot((q) => q.knoppen?.[n], 4000); if (!s) { const k = (await stand()).knoppen ?? {}; throw new Error(`geen "${n}" in ${Object.keys(k).join(' ')}`); } const v = s.knoppen[n]; return [v[0] + v[2] / 2, v[1] + v[3] / 2]; };
const schoon = async () => { const { knoppen, ...r } = await stand(); return JSON.stringify(r); };
// Wat een kind doet dat het bord bij de sluis leest: omzetten wat er om moet, en dan toeteren.
const geldt = (v, b) => v[0] === 'en' ? geldt(v[1], b) && geldt(v[2], b) : v[0] === 'of' ? geldt(v[1], b) || geldt(v[2], b) : v[0] === 'niet' ? !geldt(v[1], b) : b[v[0]] === v[1];
const lees = async () => {
  const s = await tot((q) => q.fase === 'wacht', 20000); if (!s) return 'geen sluis';
  const { regel: r, boot, liever: wil } = s, ander = (k) => k === 'links' ? 'rechts' : 'links', kant = (b) => geldt(r.als, b) ? r.kant : ander(r.kant);
  const keus = []; for (const vlag of ['nat', 'droog']) for (const lamp of ['aan', 'uit']) for (const mast of ['omhoog', 'omlaag']) keus.push({ vlag, lamp, mast });
  const om = (b) => Object.keys(b).filter((k) => b[k] !== boot[k]), best = keus.filter((b) => !wil || kant(b) === wil).sort((x, y) => om(x).length - om(y).length)[0];
  for (const k of om(best)) { await p.touchscreen.tap(...await plek('zet_' + k)); await slaap(250); }
  await p.touchscreen.tap(...await plek('toeter')); return `${r.tekst} -> ${wil || 'maakt niet uit'}: ${om(best).join(' ') || 'niets'} om`;
};
const doe = async (stap) => {
  const d = stap.split(':'), [wat, x, y, z] = d;
  if (/^[0-9.]+$/.test(wat)) return slaap(+wat * 1000);
  if (wat === 'tik') { const q = await plek(x); return p.touchscreen.tap(...q); }
  if (wat === 'dubbel') { const q = await plek(x); await p.touchscreen.tap(...q); await slaap(70); return p.touchscreen.tap(...q); }
  if (wat === 'punt') return p.touchscreen.tap(+x, +y);
  if (wat === 'sleep' || wat === 'half') { const q = await plek(x), r = await plek(y); await raak('touchStart', q); for (let i = 1; i <= 10; i++) { await raak('touchMove', [q[0] + (r[0] - q[0]) * i / 10, q[1] + (r[1] - q[1]) * i / 10]); await slaap(35); } if (wat === 'sleep') await raak('touchEnd'); return; }
  if (wat === 'los') return raak('touchEnd');
  if (wat === 'terug') return p.goBack({ timeout: 2000 }).catch(() => {});
  if (wat === 'maat') { const [q, r] = x.split('x').map(Number); return p.setViewportSize({ width: q, height: r }); }
  if (wat === 'foto') return p.screenshot({ path: `${foto}/${x}.png` });
  if (wat === 'film') { for (let i = 0; i < +z; i++) { await p.screenshot({ path: `${foto}/${x}-${i}.png` }); await slaap(+y * 1000); } return; }
  if (wat === 'stand') return schoon();
  if (wat === 'knoppen') return JSON.stringify((await stand()).knoppen);
  if (wat === 'tot') return (await tot((s) => String(s[x]) === y, (+z || 25) * 1000)) ? undefined : `NIET OP TIJD ${x}=${y}: ${await schoon()}`;
  if (wat === 'wild') { let s = +y || 1; const r = () => (s = (s * 16807) % 2147483647) / 2147483647, m = p.viewportSize(); for (let i = 0; i < +x; i++) { await p.touchscreen.tap(r() * m.width, r() * m.height); await slaap(60 + r() * 200); } return schoon(); }
  if (wat === 'lees') return lees();
  if (wat === 'herlaad') { await p.reload(); return; }
  throw new Error('ken ik niet: ' + stap);
};
http.createServer(async (v, a_) => {
  let t = ''; for await (const c of v) t += c;
  const uit = [];
  for (const s of t.trim().split(/\s+/)) {
    if (s === 'stop') { a_.end('dag\n'); await ctx.close(); await br.close(); srv.close(); process.exit(0); }
    try { const r = await doe(s); if (typeof r === 'string') uit.push(r); } catch (e) { uit.push(`${s}: ${e.message.split('\n')[0]}`); }
  }
  if (fouten.length) { uit.push(`FOUTEN ${fouten.length}: ` + [...new Set(fouten)].slice(0, 6).join('\n')); fouten = []; }
  a_.end(uit.join('\n') + '\n');
}).listen(+opt('poort', 7711), '127.0.0.1');
await tot((s) => ['titel', 'spelletjes'].includes(s.scherm) && !s.wisselt, 60000);
console.log('KLAAR', opt('poort', 7711), await schoon());
