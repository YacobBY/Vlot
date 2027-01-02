// SPDX-License-Identifier: GPL-3.0-or-later
// geheel.mjs <wat> [browser]: het startblad en de vijf spellen zoals ze online staan (tmp/speel), in een van de drie browsers.
//   blad     het startblad op telefoon, iPad en laptop; werkt elke link; van elk spel terug
//   bezoek   (chromium) eerste bezoek: hoeveel MB, hoe lang op een trage lijn, staat er iets dat zegt dat het laadt; en een tweede bezoek zonder internet
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path'; import { fileURLToPath } from 'url';
const VLOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), require = createRequire(import.meta.url), pw = require(process.env.HOME + '/.cache/leesspel/playwright'), { serveer } = require(VLOT + '/spellen/hup/gereedschap/spel/serveer.js');
const [wat, soort = 'chromium'] = process.argv.slice(2), UIT = VLOT + '/tmp/browsers/foto'; fs.mkdirSync(UIT, { recursive: true });
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }
const { srv, url } = await serveer({ map: VLOT + '/tmp/speel' });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), SPEL = ['los', 'hup', 'klopt', 'tenzij', 'bron'];
const staat = (p, s = 60) => p.waitForFunction(() => { const w = document.getElementById('wacht'); return w && (w.hidden || getComputedStyle(w).display === 'none' || getComputedStyle(w).opacity === '0'); }, null, { timeout: s * 1000 }).then(() => true, () => false);
if (wat === 'blad') {
  for (const [b, h, naam] of [[390, 844, 'telefoon'], [768, 1024, 'ipad'], [1366, 768, 'laptop']]) {
    const ctx = await br.newContext({ viewport: { width: b, height: h }, hasTouch: naam !== 'laptop' }), p = await ctx.newPage(), f = [];
    p.on('console', (m) => { if (m.type() === 'error') f.push(m.text().slice(0, 160)); }); p.on('pageerror', (e) => f.push('PAGINA ' + e.message.slice(0, 160)));
    await p.goto(url); await slaap(1500); await p.screenshot({ path: `${UIT}/blad-${soort}-${naam}.png`, fullPage: true });
    const L = await p.evaluate(() => [...document.querySelectorAll('a[href]')].map((a) => [a.getAttribute('href'), a.textContent.trim().slice(0, 30), a.getBoundingClientRect().width | 0, a.getBoundingClientRect().height | 0]));
    const breed = await p.evaluate(() => document.documentElement.scrollWidth > innerWidth + 1);
    console.log(soort, naam, 'links:', L.map((q) => q[0]).join(' '), breed ? 'LOOPT BREDER DAN HET SCHERM' : '', f.length ? 'FOUTEN ' + [...new Set(f)].join(' | ') : 'geen fouten', 'kleinste knop', Math.min(...L.map((q) => Math.min(q[2], q[3]))));
    if (naam === 'ipad') for (const s of SPEL) {            // naar het spel via de link, en terug
      await p.goto(url); await slaap(600); const a = p.locator(`a[href="${s}/"]`).first(); await a.click(); const ok = await staat(p, 90); await slaap(1200); await p.screenshot({ path: `${UIT}/spel-${soort}-${s}.png` });
      const terug = await p.evaluate(() => [...document.querySelectorAll('a[href]')].map((a) => a.getAttribute('href')).filter((h) => /\.\.\/?$|^\/$/.test(h)));
      await p.goBack().catch(() => {}); await slaap(800); console.log('  ', s, ok ? 'staat' : 'STAAT NIET na 90 s', 'terug-link in de pagina:', terug.join(',') || 'geen', '| na de terugknop:', new URL(p.url()).pathname, f.length ? 'FOUTEN ' + [...new Set(f)].slice(0, 4).join(' | ') : ''); f.length = 0;
    }
    await ctx.close();
  }
} else {
  for (const s of SPEL) {
    const ctx = await br.newContext({ viewport: { width: 390, height: 844 }, hasTouch: true }), p = await ctx.newPage(), cdp = await ctx.newCDPSession(p); let n = 0, bytes = 0; const f = [];
    await cdp.send('Network.enable'); cdp.on('Network.loadingFinished', (e) => { n++; bytes += e.encodedDataLength; }); p.on('console', (m) => { if (m.type() === 'error') f.push(m.text().slice(0, 160)); });
    await cdp.send('Network.emulateNetworkConditions', { offline: false, latency: 60, downloadThroughput: 8e6 / 8, uploadThroughput: 2e6 / 8 });      // 8 Mbit: gewone wifi thuis of een drukke schoollijn
    const t0 = Date.now(); await p.goto(url + s + '/', { waitUntil: 'commit' }); await slaap(1500); await p.screenshot({ path: `${UIT}/laadt-${s}-2s.png` }); const tekst = await p.evaluate(() => document.getElementById('wacht')?.innerText?.trim().slice(0, 80) ?? 'geen wacht');
    await slaap(6000); await p.screenshot({ path: `${UIT}/laadt-${s}-8s.png` }); const ok = await staat(p, 180), t = (Date.now() - t0) / 1000, mb1 = bytes / 1e6;
    await cdp.send('Network.emulateNetworkConditions', { offline: false, latency: 0, downloadThroughput: -1, uploadThroughput: -1 });
    const sw = await p.evaluate(() => navigator.serviceWorker ? navigator.serviceWorker.ready.then((r) => !!r.active) : false).catch(() => false); await slaap(25000);      // de service worker haalt de rest op de achtergrond
    const mb2 = bytes / 1e6; await ctx.setOffline(true); const p2 = await ctx.newPage(), f2 = []; p2.on('console', (m) => { if (m.type() === 'error') f2.push(m.text().slice(0, 120)); });
    const laad = await p2.goto(url + s + '/').then(() => true, (e) => e.message.slice(0, 80)); const ok2 = laad === true && await staat(p2, 60); await slaap(1000); await p2.screenshot({ path: `${UIT}/zonder-${s}.png` }).catch(() => {});
    console.log(s, `eerste bezoek ${mb1.toFixed(1)} MB tot het spel staat (${ok ? t.toFixed(0) + ' s op 8 Mbit' : 'STAAT NIET'}), ${n} bestanden; daarna op de achtergrond tot ${mb2.toFixed(1)} MB; wachtscherm zegt: "${tekst}"; service worker ${sw ? 'aan' : 'UIT'}; zonder internet: ${ok2 ? 'speelt' : 'SPEELT NIET ' + laad}`, f.length ? 'FOUTEN ' + [...new Set(f)].slice(0, 3).join(' | ') : '', f2.length ? 'ZONDER: ' + [...new Set(f2)].slice(0, 3).join(' | ') : '');
    await ctx.close();
  }
}
await br.close(); srv.close(); process.exit(0);
