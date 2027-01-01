// SPDX-License-Identifier: GPL-3.0-or-later
// Meet wat de put met een stem doet: hoe lang het terugroepen duurt, of er geluid uitkomt, of de microfoon dichtgaat, en of er niets naar buiten gaat.   node gereedschap/kunst/spelletjes/putproef.mjs <geluid.wav>
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path'; import http from 'http';
const require = createRequire(import.meta.url), { chromium } = require(process.env.HOME + '/.cache/leesspel/playwright'), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms));
const js = fs.readFileSync(new URL('../../../spel/spelletjes/put/put.gd', import.meta.url), 'utf8').split('const JS := """')[1].split('"""')[0];
const srv = http.createServer((q, a) => { a.writeHead(200, { 'Content-Type': 'text/html' }).end('<body>put'); }); await new Promise((ok) => srv.listen(0, '127.0.0.1', ok));
const br = await chromium.launch({ args: ['--autoplay-policy=no-user-gesture-required', '--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream', '--use-file-for-fake-audio-capture=' + path.resolve(process.argv[2])] });
const p = await (await br.newContext({ permissions: ['microphone'] })).newPage(); let net = 0; p.on('request', () => net++); p.on('pageerror', (e) => console.log('FOUT', e.message));
await p.goto(`http://localhost:${srv.address().port}/`); net = 0;
await p.evaluate(() => {                            // alles wat naar de luidspreker gaat, ook langs een meter
  const echt = AudioNode.prototype.connect; window.meter = null;
  AudioNode.prototype.connect = function (n, ...r) { if (n === this.context.destination && !(this instanceof GainNode && this.gain.value === 0)) { window.meter ??= (() => { const a = this.context.createAnalyser(); a.fftSize = 8192; return a; })(); echt.call(this, window.meter); } return echt.call(this, n, ...r); };
  window.meet = () => { if (!window.meter) return [0, 0]; const t = new Float32Array(8192), f = new Float32Array(4096); meter.getFloatTimeDomainData(t); meter.getFloatFrequencyData(f); let s = 0; for (const x of t) s += x * x; const r = Math.sqrt(s / 8192); let w = 0, g = 0; for (let i = 20; i < 800; i++) { const m = 10 ** (f[i] / 10); w += m * i; g += m; } return [r, g ? w / g * meter.context.sampleRate / 8192 : 0]; };
});
await p.evaluate(js); await p.evaluate(() => HupPut.open()); const t0 = Date.now(); let was = '', duurt = 0, top = 0, toon = [];
while (Date.now() - t0 < 14000) {
  const s = await p.evaluate(() => [HupPut.stand(), ...meet()]), staat = s[0].split('|')[2];
  if (staat !== was) { console.log(((Date.now() - t0) / 1000).toFixed(2), s[0]); was = staat; }
  if (staat === 'klaar') { duurt = await p.evaluate(() => HupPut.roep(0.6)); console.log('roept terug,', duurt.toFixed(2), 'tellen'); }
  if (staat === 'speelt') { top = Math.max(top, s[1]); if (s[1] > 0.02) toon.push(s[2]); }
  if (duurt && staat === 'luistert') break;
  await slaap(40);
}
console.log('hardst wat eruit kwam:', top.toFixed(3), ' gemiddelde toon:', Math.round(toon.reduce((a, b) => a + b, 0) / (toon.length || 1)), 'Hz');
await p.evaluate(() => HupPut.dicht()); console.log('na dicht():', await p.evaluate(() => HupPut.stand()), '; verzoeken naar buiten sinds het openen:', net);
await br.close(); srv.close(); process.exit(0);
