// SPDX-License-Identifier: GPL-3.0-or-later
// Maakt foto's van het startblad in een browser zonder scherm.   node startblad/maak/foto.mjs <uitmap> [360x640@3 1440x900 ...] [--licht avond|dag] [--naar 0.3,0.6] [--tik hup] [--na 700 = zoveel ms wachten] [--rust]
import { createRequire } from 'module';
import http from 'http'; import fs from 'fs'; import path from 'path'; import { fileURLToPath } from 'url';
const require = createRequire(import.meta.url), { chromium } = require(process.env.HOME + '/.cache/leesspel/playwright');
const hier = path.join(path.dirname(fileURLToPath(import.meta.url)), '..'), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; };
const uit = a[0], maten = a.slice(1).filter((s) => /^\d+x\d+/.test(s)), soort = { html: 'text/html', css: 'text/css', js: 'text/javascript', json: 'application/json', webp: 'image/webp', woff: 'font/woff' };
fs.mkdirSync(uit, { recursive: true });
const srv = http.createServer((q, r) => { const f = path.join(hier, decodeURIComponent(q.url.split('?')[0]).replace(/\/$/, '/index.html')); if (!f.startsWith(hier) || !fs.existsSync(f)) { r.writeHead(404); r.end(); return; } r.writeHead(200, { 'content-type': soort[f.split('.').pop()] || 'text/plain' }); fs.createReadStream(f).pipe(r); });
await new Promise((ok) => srv.listen(0, '127.0.0.1', ok)); const url = `http://127.0.0.1:${srv.address().port}/`;
const br = await chromium.launch();
await Promise.all((maten.length ? maten : ['390x844@3', '1440x900']).map(async (m) => {
  const [, b, h, d] = /^(\d+)x(\d+)(?:@([\d.]+))?$/.exec(m), ctx = await br.newContext({ viewport: { width: +b, height: +h }, deviceScaleFactor: +(d || 1), hasTouch: +b < 1000, reducedMotion: a.includes('--rust') ? 'reduce' : 'no-preference' });
  const p = await ctx.newPage(), fout = []; p.on('console', (x) => { if (x.type() === 'error') fout.push(x.text()); }); p.on('pageerror', (e) => fout.push('PAGINA ' + e.message)); p.on('requestfailed', (r) => fout.push('MIST ' + r.url()));
  const t = Date.now(); await p.goto(url + '?licht=' + opt('licht', 'dag')); await p.waitForSelector('html.klaar', { timeout: 15000 }).catch(() => fout.push('niet klaar')); const na = Date.now() - t;
  const naam = `${b}x${h}${opt('licht', 'dag') === 'avond' ? '-avond' : ''}`;
  for (const f of opt('naar', '0').split(',')) {
    await p.evaluate((f) => { const s = document.querySelector('#schuif'); s.scrollTop = f * (s.scrollHeight - s.clientHeight); s.scrollLeft = f * (s.scrollWidth - s.clientWidth); }, +f); await p.waitForTimeout(+opt('na', 700));
    const tik = opt('tik', ''); if (tik) { await p.evaluate((id) => document.querySelector(`.plaats[data-id=${id}]`).click(), tik); await p.waitForTimeout(+opt('wacht', 1700)); }
    await p.screenshot({ path: `${uit}/${naam}-${f}${tik ? '-' + tik : ''}.png` });
  }
  console.log(naam, 'klaar na', na, 'ms', fout.length ? 'FOUTEN ' + fout.slice(0, 5).join(' | ') : 'geen fouten'); await ctx.close();
}));
await br.close(); srv.close();
