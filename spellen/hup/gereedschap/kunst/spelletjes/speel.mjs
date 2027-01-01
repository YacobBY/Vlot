// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt de spelletjes in een browser zonder scherm en zonder videokaart:  node gereedschap/kunst/spelletjes/speel.mjs <map> <breed>x<hoog> <uitmap> <opdrachten...>    de opdrachten w f t V W S van foto.gd; WAV=<geluid.wav> is de microfoon
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path';
const require = createRequire(import.meta.url), { chromium } = require(process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require('../../spel/serveer.js');
const [map, maat, uit, ...doen] = process.argv.slice(2), [b, h] = maat.split('x').map(Number), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms));
const wav = process.env.WAV; fs.mkdirSync(uit, { recursive: true }); for (const f of fs.readdirSync(uit)) if (/^\d.*png$/.test(f)) fs.unlinkSync(path.join(uit, f));
const { srv, url } = await serveer({ map });
const br = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required', ...(wav ? ['--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream', '--use-file-for-fake-audio-capture=' + path.resolve(wav)] : [])] });
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +(process.env.DPR || 1.5), hasTouch: true, ...(wav && { permissions: ['microphone'] }) }), p = await ctx.newPage(), fouten = [];
p.on('console', (m) => { const t = m.text(); if (m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) fouten.push(t.slice(0, 300)); if (process.env.PRAAT) console.log(t); }); p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
const stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({})), mid = (v) => [v[0] + v[2] / 2, v[1] + v[3] / 2], t0 = Date.now(); let nr = 0;
await p.goto(`${url}?oor=geen&rust=1${process.env.ADRES || ''}`);
const cdp = await ctx.newCDPSession(p), raak = (soort, x, y) => cdp.send('Input.dispatchTouchEvent', { type: soort, touchPoints: soort === 'touchEnd' ? [] : [{ x, y, id: 1 }] });
const tik = async (x, y) => { await raak('touchStart', x, y); await slaap(50); await raak('touchEnd'); await slaap(120); };
const veeg = async (v, n) => { await raak('touchStart', ...v); for (let i = 1; i <= 20; i++) { await raak('touchMove', v[0] + (n[0] - v[0]) * i / 20, v[1] + (n[1] - v[1]) * i / 20); await slaap(25); } await slaap(80); await raak('touchEnd'); };
while (!(await stand()).scherm && Date.now() - t0 < 30000) await slaap(200);
for (const d of doen) {
  const w = d.slice(1);
  if (d[0] === 'w') await slaap(+w * 1000);
  else if (d[0] === 'f') await p.screenshot({ path: `${uit}/${String(nr++).padStart(2, '0')}-${w}.png` });
  else if (d[0] === 't') { const k = (await stand()).knoppen ?? {}; if (k[w]) await tik(...mid(k[w])); else console.log('GEEN KNOP', w, Object.keys(k).join(' ')); }
  else if (d[0] === 'V') { const k = (await stand()).knoppen ?? {}, [v, n] = w.split('>'); if (k[v] && k[n]) await veeg(mid(k[v]), mid(k[n])); else console.log('GEEN KNOP', w, Object.keys(k).join(' ')); }
  else if (d[0] === 'W') { const [s, v] = w.split('='), t1 = Date.now(); while (String((await stand())[s]) !== v && Date.now() - t1 < 15000) await slaap(80); if (Date.now() - t1 >= 15000) console.log('TE LANG', w, JSON.stringify(await stand()).slice(0, 300)); }
  else if (d[0] === 'J') console.log(w, '->', JSON.stringify(await p.evaluate(w)));
  else if (d[0] === 'S') console.log(((Date.now() - t0) / 1000).toFixed(1), JSON.stringify({ ...(await stand()), knoppen: undefined }).slice(0, 400));
}
console.log('FOUTEN', fouten.length, [...new Set(fouten)].slice(0, 6).join('\n')); await br.close(); srv.close(); process.exit(0);
