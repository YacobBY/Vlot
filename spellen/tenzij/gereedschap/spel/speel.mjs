// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt Tenzij in een browser zonder scherm, met een nagedaan kind dat leest, sleept en tikt, en maakt foto's.
//   node gereedschap/spel/speel.mjs [--browser webkit|firefox = de browser van een iPad, of Firefox (in een nagedaan scherm)] [--map tmp/uit] [--maat 360x640] [--hoofdstuk 1 | straat] [--vanaf 1] [--stop formulier] [--met hond,emmer = hiermee probeert het eerst] [--foto tmp/foto/a] [--echt = op het eigen tempo] [--max 50]
//   --tot 10            stop zodra dit hoofdstukje begint (6 = verhaal 2, 90 = de straat): --hoofdstuk 1 --tot 90 is het hele verhaal achter elkaar
//   --kies 2            begint bij de derde zin als het mag kiezen wat het zegt; --typ Aa,e,n,d,klaar = dit typt het
//   --doet              zegt erbij wat het nagedane kind probeert;  --zegt = elke zin die er gezegd wordt
//   --een               stop als dit hoofdstukje uit is (anders gaat het verhaal vanzelf door met het volgende)
//   --alleen titel      alleen een foto van het beginscherm
//   --hoofdstuk straat  speelt de vrije straat uit: bij elk bord --gaten 2 uitwegen (het spel zegt met ?weet=1 wat er zou werken), dan met het lipje naar het volgende bord, en naar huis
//   --echt --weet       op het eigen tempo, en het spel zegt wanneer elke zin begint en ophoudt (STEM begin/eind; AFGEKAPT = er praatte nog iemand, INGEHAALD = een andere zin kwam ertussen)
//   --hervat sleutel    bij deze stap houdt het kind op (de pijl terug), en drukt dan op Verder: het moet verdergaan waar het was
// Elke nieuwe stap en elk nieuw soort wachten geeft een foto. Eindigt met UIT, of met waar het bleef hangen.
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; }, vlag = (n) => a.includes('--' + n);
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb), nooit het echte
const { serveer } = require('./serveer.js');
const [b, h] = opt('maat', '360x640').split('x').map(Number), max = +opt('max', 50) * 1000, foto = opt('foto', ''), met = opt('met', '').split(',').filter(Boolean);
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit') });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required', '--mute-audio'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 2), hasTouch: true });
const p = await ctx.newPage(), fouten = [], t0 = Date.now();
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 400)); if (vlag('praat') || vlag('weet') && t.startsWith('STEM ')) console.log(((Date.now() - t0) / 1000).toFixed(1), t); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
await p.goto(`${url}?vanaf=${opt('vanaf', '')}&bord=${opt('bord', '')}${vlag('echt') ? '' : '&vlug=1'}${opt('hoofdstuk', '1') === 'straat' || vlag('weet') ? '&weet=1' : ''}`);
const begin = Date.now(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const mid = (v) => [v[0] + v[2] / 2, v[1] + v[3] / 2];
const tik = async (v) => { await p.mouse.click(...mid(v)); };
const sleep = async (van, naar, tussen) => { await p.mouse.move(...mid(van)); await p.mouse.down(); await p.mouse.move(mid(van)[0], mid(van)[1] - 20, { steps: 2 }); await p.mouse.move(...mid(naar), { steps: 7 }); await slaap(160); if (tussen) await tussen(); await p.mouse.up(); };
if (foto) fs.mkdirSync(foto, { recursive: true });
const straat = opt('hoofdstuk', '1') === 'straat', BORDEN = ['bord1', 'bord2', 'bord3', 'bord4', 'bord6', 'bord7', 'bord8', 'boom'];
let rondje = 0, perBord = 0, uitNr = 0;
let hervat = false, zei = '', typNr = 0, kiesNr = +opt('kies', 0), kindNr = 0, bordNr = 0, nr = 0, was = '', uit = false, speelt = false, keer = 0;
const maakFoto = async (naam) => { if (foto) await p.screenshot({ timeout: 8000, path: `${foto}/${String(nr++).padStart(2, '0')}-${naam.replace(/[^a-z0-9]+/gi, '_')}.png` }).catch(() => console.log('foto lukt niet:', naam)); };
const klaar = async () => { console.log(uit ? `UIT na ${((Date.now() - begin) / 1000).toFixed(0)} s` : `gestopt bij ${was}`, fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'geen fouten'); await ctx.close(); await br.close(); srv.close(); process.exit(0); };
while (Date.now() - begin < max) {
  const s = await stand(), r = s.regie, w = r?.wacht ?? {}, k = s.knoppen ?? {};
  const hier = `${s.scherm}-${r?.stap ?? ''}-${w.soort ?? ''}-${w.wat ?? ''}`;
  if (hier !== was && s.scherm) { was = hier; keer = 0; await slaap(s.scherm === 'titel' ? 900 : 650); await maakFoto(hier); if (vlag('stappen')) console.log(((Date.now() - begin) / 1000).toFixed(1), hier); continue; }
  if (s.scherm === 'titel') {
    if (speelt) { uit = true; break; }
    if (opt('alleen', '') === 'titel') break;
    const wil = opt('hoofdstuk', '1');
    if (wil === 'straat') await tik(k.straat);
    else { const v = 'verhaal' + Math.ceil(+wil / 5); if (k['hoofdstuk' + wil]) await tik(k['hoofdstuk' + wil]); else if (k[v]) await tik(k[v]); }
    await slaap(500); continue;
  }
  if (r) speelt = true;
  if (vlag('zegt') && r?.zegt && r.zegt !== zei) { zei = r.zegt; console.log('   »', zei); }
  if (r?.stap === opt('stop', '-')) break;
  if (r?.stap === opt('hervat', '-') && !hervat && k.terug && !r.zegt) {   // ophouden, en terugkomen met Verder
    hervat = true; await slaap(+opt('hervatna', 1200)); await maakFoto('hervat-voor'); await tik((await stand()).knoppen.terug); await slaap(1500);
    const t = await stand(); await maakFoto('hervat-titel'); if (t.scherm !== 'titel') { console.log('HERVAT: de pijl terug bracht ons niet naar het begin, maar naar', t.scherm); break; }
    await tik(t.knoppen.verder); await slaap(2600); const n = await stand(); await maakFoto('hervat-na'); console.log('HERVAT bij', opt('hervat'), '-> verder bij stap', n.regie?.stap, 'hoofdstuk', n.regie?.hoofdstuk); was = ''; continue;
  }
  if (r && String(r.hoofdstuk) === opt('tot', '-')) { uit = true; break; }
  if (r && vlag('een') && String(r.hoofdstuk) !== opt('hoofdstuk', '1')) { uit = true; break; }
  keer++;
  if (r?.kind?.length && !r.zegt) {                       // het hoofdstukje zegt zelf wat een kind hier kan doen: ["tik", "dier:bever"], ["sleep", "hand", "kring:boven"], ["veeg", "steen"]
    const d = r.kind[kindNr++ % r.kind.length], van = k[d[1]], naar = k[d[2]];
    if (vlag('doet')) console.log(((Date.now() - begin) / 1000).toFixed(1), d.join(' '), van ? 'kan' : 'IS ER NIET', JSON.stringify(r.t));
    if (d[0] === 'veeg' && van) { await p.mouse.move(van[0] + 6, van[1] + 6); await p.mouse.down(); for (let i = 0; i < 9; i++) await p.mouse.move(van[0] + (i % 2 ? 6 : van[2] - 6), van[1] + 6 + i * 3, { steps: 4 }); await p.mouse.up(); }
    else if (d[0] === 'sleep' && van && naar) await sleep(van, naar, keer === 1 ? () => maakFoto('sleept-' + d[1]) : null);
    else if (van) await tik(van);
    await slaap(420 + (keer % 7) * 110);                  // niet steeds in dezelfde maat: anders valt elke poging net in de tel dat het spel bezig is
  }
  else if (w.soort === 'tik' && k.doel) { await tik(k.doel); await slaap(300); }
  else if (w.soort === 'weg') { const u = k['uitgang:' + w.wat] ? 'uitgang:' + w.wat : Object.keys(k).find((n) => n.startsWith('uitgang')); if (k['weg']) await tik(k['weg']); else if (u) await tik(k[u]); await slaap(700); }
  else if (w.soort === 'lees' && k.blad) { await tik(k.blad); await slaap(300); }
  else if (w.soort === 'leg') {
    const id = w.mag.find((i) => k['tas:' + i] || k['los:' + i]), van = k['tas:' + id] ?? k['los:' + id], doel = k['doel:' + w.wat] ?? k['kring:' + w.wat];
    if (id && doel) await sleep(van, doel, keer === 1 ? () => maakFoto('sleept-' + id) : null);
    else if (k.blad && !w.wat.startsWith('blad:')) await tik(k.blad);
    await slaap(400);
  }
  else if (straat && w.soort === 'borden') { const b2 = k['ding:' + BORDEN[rondje % BORDEN.length]]; if (vlag('doet')) console.log('   naar', BORDEN[rondje % BORDEN.length], b2 ? '' : 'IS ER NIET'); if (b2) await tik(b2); await slaap(700); }
  else if (straat && w.soort === 'regel' && !r.zegt && r.uit?.length) {      // de vrije straat: bij elk bord een paar gaten, dan het volgende (met het lipje het regelbord omhoog), en aan het eind naar huis
    if (perBord >= +opt('gaten', 2)) {
      perBord = 0; rondje++;
      if (rondje >= BORDEN.length) { const u = Object.keys(k).find((n) => n.startsWith('uitgang')); await maakFoto('naar-huis'); await tik(u ? k[u] : k.terug); await slaap(1500); continue; }
      if (k.lip) { await maakFoto('lip-voor'); await tik(k.lip); await slaap(900); await maakFoto('lip-omhoog'); }
      const k2 = (await stand()).knoppen, b2 = k2['ding:' + BORDEN[rondje]]; if (vlag('doet')) console.log('   naar', BORDEN[rondje], b2 ? '' : 'IS ER NIET');
      if (b2) await tik(b2); await slaap(900); continue;
    }
    const t = r.uit[(uitNr++ + rondje) % r.uit.length]; if (vlag('doet')) console.log('   probeert', JSON.stringify(t), 'bij', w.wat);
    for (let i = 0; i < 3 && (await stand()).regie?.t?.benen !== t.benen; i++) { await tik(k.figuur); await slaap(300); }
    for (const pl of ['boven', 'hand', 'voet']) {
      const s2 = await stand(), k2 = s2.knoppen, nu = s2.regie?.t?.[pl] ?? '';
      if (s2.regie?.wacht?.soort !== 'regel' || nu === t[pl]) continue;
      if (t[pl]) { const van = k2['tas:' + t[pl]] ?? k2['los:' + t[pl]] ?? k2['ding:' + t[pl]]; if (van) await sleep(van, k2['kring:' + pl], perBord === 0 ? () => maakFoto('sleept-' + t[pl]) : null); else if (vlag('doet')) console.log('   ', t[pl], 'IS ER NIET'); }
      else if (k2[pl]) await sleep(k2[pl], [k2.terug[0] - 160, k2.terug[1], 40, 20]);
      await slaap(450);
    }
    perBord++; await slaap(900); await maakFoto('gat-' + w.wat + '-' + perBord);
  }
  else if (w.soort === 'borden') { const l = ['bord2', 'bord1', 'bord3', 'bord6'], b2 = k['ding:' + l[bordNr++ % l.length]]; if (b2) await tik(b2); await slaap(600); }
  else if (w.soort === 'otter') { if (k['tas:friet'] && k['doel:otter']) await sleep(k['tas:friet'], k['doel:otter']); else if (k['dier:otter']) await tik(k['dier:otter']); await slaap(500); }
  else if (w.soort === 'woord' && k['woord:' + w.wat]) { await tik(k['woord:' + w.wat]); await slaap(400); }
  else if (w.soort === 'kies' && !r.zegt) { const v = k['keus:' + (kiesNr++ % w.n)]; if (v) { if (keer < 3) await maakFoto('kiest'); await tik(v); } await slaap(450); }
  else if (w.soort === 'plat') { await tik(k.figuur); await slaap(350); }
  else if (w.soort === 'worden') { if (r.t.benen !== 1) await tik(k.figuur); else if (k['los:dier:maatje']) await sleep(k['los:dier:maatje'], k['kring:voet'], () => maakFoto('sleept-puntkomma')); await slaap(450); }
  else if (w.soort === 'zetgoed') {
    if (w.wat === 'ladder' && k['ding:ladder']) await tik(k['ding:ladder']);
    else if (w.wat === 'bus' && k['ding:luikje']) await tik(k['ding:luikje']);
    else if (w.wat === 'zwaai' && k['los:handschoen']) await sleep(k['los:handschoen'], k['kring:hand']);
    await slaap(700);
  }
  else if (w.soort === 'schrijf' && k.toets_b) { for (const t of opt('typ', k.toets_Aa && typNr++ > 0 ? 'Aa,b,e,n,klaar' : 'b,o,klaar').split(',')) { await tik(k['toets_' + t]); await slaap(220); } }
  else if (w.soort === 'regel' && !r.zegt) {
    const woord = Object.keys(k).find((n) => n.startsWith('woord:'));
    if (keer === 1 && woord) { await tik(k[woord]); await slaap(500); await maakFoto('woord-open'); }
    else {
      const wil = met[(keer - 2) % Math.max(1, met.length)] ?? Object.keys(k).filter((n) => n.startsWith('tas:'))[(keer - 2) % 10]?.slice(4);
      const [id, slot, benen] = (wil ?? '').split('@');
      if (benen !== undefined) for (let i = 0; i < 3 && (await stand()).regie?.t?.benen !== +benen; i++) { await tik(k.figuur); await slaap(250); }
      if (id && k['tas:' + id]) { await sleep(k['tas:' + id], (await stand()).knoppen['kring:' + (slot || 'boven')], keer === 2 ? () => maakFoto('sleept-' + id) : null); await slaap(500); await maakFoto('met-' + id); }
    }
  }
  await slaap(140);
}
await maakFoto('eind');
await klaar();
