// SPDX-License-Identifier: GPL-3.0-or-later
// geluid.mjs <browser> (firefox: met xvfb-run ervoor): start het geluid na de eerste tik? Houdt elke AudioContext bij die de pagina maakt.
import { createRequire } from 'module'; import path from 'path'; import { fileURLToPath } from 'url'; const VLOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), require = createRequire(import.meta.url), pw = require(process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require(VLOT + '/spellen/hup/gereedschap/spel/serveer.js');
const soort = process.argv[2] || 'webkit', slaap = (ms) => new Promise((ok) => setTimeout(ok, ms));
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
for (const [s, map] of ['los', 'hup', 'klopt', 'tenzij', 'bron'].map((n) => [n, `${VLOT}/spellen/${n}/tmp/uit`])) {
  const { srv, url } = await serveer({ map }), ctx = await br.newContext({ viewport: { width: 768, height: 1024 }, hasTouch: true }), p = await ctx.newPage(), f = [];
  p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /audio|Audio/.test(t) && /fail|error|not allowed|suspend/i.test(t)) && !/glBlit/.test(t)) f.push(t.slice(0, 140)); }); p.on('pageerror', (e) => f.push('PAGINA ' + e.message.slice(0, 140)));
  await p.addInitScript(() => { window.__ac = []; for (const n of ['AudioContext', 'webkitAudioContext']) { const O = window[n]; if (!O) continue; window[n] = class extends O { constructor(...a) { super(...a); window.__ac.push(this); } }; } });
  await p.goto(url + (s === 'los' ? '?oor=geen' : '')); await p.waitForFunction(() => { const w = document.getElementById('wacht'); return w && (w.hidden || getComputedStyle(w).display === 'none' || getComputedStyle(w).opacity === '0'); }, null, { timeout: 90000 }).catch(() => {}); await slaap(1500);
  const voor = await p.evaluate(() => window.__ac.map((c) => c.state).join(',')); await p.mouse.click(384, 300); await slaap(1500); const na = await p.evaluate(() => window.__ac.map((c) => c.state + ' ' + c.currentTime.toFixed(1) + 's').join(','));
  const opslag = await p.evaluate(async () => { try { localStorage.setItem('_proef', '1'); localStorage.removeItem('_proef'); const d = await new Promise((ok) => { const r = indexedDB.open('_proef'); r.onsuccess = () => { r.result.close(); indexedDB.deleteDatabase('_proef'); ok('ja'); }; r.onerror = () => ok('NEE'); }); return 'localStorage ja, IndexedDB ' + d; } catch (e) { return 'NEE ' + e.message; } });
  console.log(soort, s, '| voor de tik:', voor || 'nog geen', '| na de tik:', na || 'GEEN', '| opslag:', opslag, f.length ? '| ' + [...new Set(f)].slice(0, 3).join(' | ') : ''); await ctx.close(); srv.close();
}
await br.close(); process.exit(0);
