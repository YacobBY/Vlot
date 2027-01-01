// SPDX-License-Identifier: GPL-3.0-or-later
// Opent kast/geluid/luister.html in een browser zonder scherm: kan hij elk geluid uitpakken, loopt een laag rond, gaat alles weer stil?   node proefpagina.cjs [map voor foto's]
const { chromium } = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), path = require('path');
(async () => {
  const br = await chromium.launch({ args: ['--autoplay-policy=no-user-gesture-required', '--disable-gpu'] }), fout = [], uit = process.argv[2] || path.join(__dirname, '../../tmp/geluid'); let p;
  for (const [naam, width, height] of [['telefoon', 390, 844], ['breed', 1280, 800]]) {
    p = await br.newPage({ viewport: { width, height } }); p.on('pageerror', (e) => fout.push(e.message)); p.on('console', (m) => { if (m.type() === 'error') fout.push(m.text()); });
    await p.goto('file://' + path.join(__dirname, '../../kast/geluid/luister.html')); await p.screenshot({ path: uit + '/pagina_' + naam + '.png' });
    const over = await p.evaluate(() => document.documentElement.scrollWidth - innerWidth); if (over > 0) fout.push(naam + ': de pagina is ' + over + ' te breed');
  }
  const r = await p.evaluate(async () => {
    const wacht = (ms) => new Promise((j) => setTimeout(j, ms)), k = [...document.querySelectorAll('.k')]; k[0].click(); await wacht(700); const aan = knop === k[0] && bezig.length; k[0].click(); await wacht(50); const uit = knop === null;
    let stuk = []; for (const n of Object.keys(D)) try { const b = await klaar(n); if (!(b.duration > 0.03)) stuk.push(n); } catch (e) { stuk.push(n + ' ' + e.message); }
    const laag = k.find((b) => b.dataset.p.startsWith('sfeer/')), kort = k.find((b) => b.dataset.r === '0'); laag.dataset.r = '1.2'; laag.click(); await wacht(3200); const rondes = bezig.length; laag.click(); kort.click(); await wacht(6000); return { knoppen: k.length, geluiden: Object.keys(D).length, aan, uit, stuk, rondes, stilna: knop === null };
  });
  console.log(JSON.stringify(r)); if (!r.aan || !r.uit || r.stuk.length || r.rondes < 2 || !r.stilna) fout.push('werkt niet goed'); console.log(fout.length ? 'PAGINA FOUT ' + fout.join(' | ') : 'PAGINA GOED'); await br.close(); process.exit(fout.length ? 1 : 0);
})();
