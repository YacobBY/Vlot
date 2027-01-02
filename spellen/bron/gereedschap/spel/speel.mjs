// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt het spel in een browser zonder scherm, met een nagedaan kind dat echt veegt, sleept en tikt, en maakt foto's.
//   --kies blauw,pers       wat het kiest als het twee dingen kan doen (anders het eerste)
//   --luister               zolang er iemand praat doet het kind niets (met --echt --praat: dan zie je welke zinnen het spel zelf afkapt, gereedschap/spel/tempo.py)
//   --luier <stap> --luiertijd 5,9        bij deze stap doet het kind niets, en er komt een foto na 5 en na 9 tellen
//   --hervat <stap> [--hervathoe sluit]   bij deze stap houdt het kind op (de pijl terug, of het tabblad herladen) en drukt dan op verder
//   node gereedschap/spel/speel.mjs [--browser webkit|firefox = de browser van een iPad, of Firefox (in een nagedaan scherm)] [--maat 360x640] [--hoofdstuk 1] [--vanaf 2] [--kop "Beest in gracht!"] [--knip "foto:beest,foto:in,foto:gracht"] [--teken "!"] [--zin foto:hij] [--foto tmp/foto/a] [--stop ochtend] [--max 60] [--echt]
// Elke nieuwe stap geeft een foto. Eindigt met UIT, of met waar het bleef hangen.
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; }, vlag = (n) => a.includes('--' + n);
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb), nooit het echte
const { serveer } = require('./serveer.js');
const [b, h] = opt('maat', '360x780').split('x').map(Number), max = +opt('max', 60) * 1000, foto = opt('foto', '');
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit') });
const br = await pw[soort].launch(soort === 'chromium' ? { args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 2), hasTouch: true });
const p = await ctx.newPage(), fouten = [], t0 = Date.now();
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 300)); if (vlag('praat')) console.log(((Date.now() - t0) / 1000).toFixed(2), t); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
if (opt('staat', '')) await ctx.addInitScript(() => {});
await p.goto(`${url}?vanaf=${opt('vanaf', '')}&kop=${encodeURIComponent(opt('kop', ''))}${vlag('echt') ? '' : '&vlug=1'}`);
const begin = Date.now(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
const midden = (v) => [v[0] + v[2] / 2, v[1] + v[3] / 2], tik = async (v) => { await p.mouse.click(...midden(v)); };
const sleep = async (van, naar, foto_ = '') => { await p.mouse.move(...van); await p.mouse.down(); for (let i = 1; i <= 8; i++) { await p.mouse.move(van[0] + (naar[0] - van[0]) * i / 8, van[1] + (naar[1] - van[1]) * i / 8); await slaap(22); } if (foto_) { await slaap(160); await maakFoto(foto_); } await p.mouse.up(); await slaap(320); };
if (foto) fs.mkdirSync(foto, { recursive: true });
const buiten = new Set(); let hervat = false, luier = false, nachtNr = 0, nr = 0, was = '', uit = false, speelt = false, geknipt = false, geplakt = false;
const maakFoto = async (naam) => { if (foto) await p.screenshot({ timeout: 8000, path: `${foto}/${String(nr++).padStart(2, '0')}-${naam.replace(/[^a-z0-9]+/gi, '_')}.png` }).catch(() => console.log('foto lukt niet:', naam)); };
const hoofdstuk = opt('hoofdstuk', '1'), gewoon = { 6: ['huib_blad:hij,huib_blad:is,huib_blad:niet,huib_blad:gekomen', ''], 7: ['huishoudboek:kletsnat', '!'], 8: ['havenboek32:twee,havenboek32:nachten,havenboek32:op,havenboek32:de,havenboek32:brug', ''], 9: ['pogingen:kom,pogingen:je,pogingen:naar,pogingen:de,pogingen:brug', '?'], 10: ['gevraagd:gevraagd,gevraagd:roeiboot,gevraagd:voor,gevraagd:twee', ''],
  11: ['school3:wie,school3:heeft,school3:dit,school3:geschreven', '?'], 12: ['huib3:de,huib3:helft,huib3:is,huib3:waar', ''], 13: ['stempels:wie,stempels:zag,stempels:het', '?'], 14: ['buiten:papegaai,school3:heeft,huib3:krant,school3:geschreven', ''], 15: ['eerste_zin:het,eerste_zin:houdt,eerste_zin:niet,eerste_zin:op', ''] }[hoofdstuk] ?? ['foto:beest,foto:in,foto:gracht', '!'];
let knip = opt('knip', gewoon[0]).split(',').filter(Boolean).map((q) => q.split(':')), bureau = '';
const zoek = (k, w) => Object.entries(k).find(([n]) => n.startsWith('woord:') && n.endsWith(':' + w))?.[1];
async function knippen() {
  for (const [stuk, w] of knip) {
    let s = await stand();
    for (let i = 0; i < 6 && !s.knoppen['map:' + stuk] && s.knoppen['map:la']; i++) { await tik(s.knoppen['map:la']); await slaap(300); s = await stand(); }
    if (s.krant?.nu !== stuk && s.knoppen['map:' + stuk]) { await tik(s.knoppen['map:' + stuk]); await slaap(450); s = await stand(); }
    for (let i = 0; i < 3 && !zoek(s.knoppen, w); i++) { const o = s.knoppen.voorkant ?? s.knoppen.hoek; if (o) { await tik(o); await slaap(450); } s = await stand(); }
    const v = zoek(s.knoppen, w);
    if (!v) { console.log('woord niet gevonden', stuk, w); continue; }
    if (w === knip[0][1]) { await p.mouse.move(v[0] + 4, v[1] + v[3] / 2); await p.mouse.down(); await p.mouse.move(v[0] + v[2] - 2, v[1] + v[3] / 2, { steps: 4 }); await slaap(60); await maakFoto('knipt'); await p.mouse.up(); } else await tik(v);
    await slaap(420);
  }
  await maakFoto('geknipt');
}
async function plakken() {
  let s = await stand(); await tik(s.knoppen['map:krant']); await slaap(500); await maakFoto('leeg_blad');
  for (let i = 0; i < 12; i++) {
    s = await stand(); const hand = s.krant?.hand ?? []; if (!hand.length) break;
    const j = hand.findIndex((t) => t !== '[foto]'), n = j < 0 ? 0 : j;
    if (i === 0) await sleep(midden(s.knoppen['strook:' + n]), midden(s.knoppen['vak:kop']), 'sleept'); else { await tik(s.knoppen['strook:' + n]); await slaap(330); }
  }
  s = await stand();
  for (const t of opt('teken', gewoon[1]).split('').filter(Boolean)) { if (t === '"') await sleep(midden(s.knoppen['lood:„”']), [midden(s.knoppen['kop:0'])[0], midden(s.knoppen['kop:0'])[1] + 30], 'aanhalen'); else { await tik(s.knoppen['lood:' + t]); await slaap(350); } }
  await maakFoto('geplakt'); s = await stand(); console.log('KOP', s.krant?.kop, '->', s.krant?.tafereel);
  await sleep(midden(s.knoppen.hendel), [midden(s.knoppen.hendel)[0], Math.min(midden(s.knoppen.hendel)[1] + 60, h - 4)]); await slaap(520);      // niet onder de rand van het scherm door: Firefox geeft dat loslaten niet door
  { const na = await stand(); if (!na.krant?.bezig && na.regie?.wacht?.wat === 'gedrukt' && na.knoppen?.hendel) { await tik(na.knoppen.hendel); await slaap(520); } }      // niet ver genoeg getrokken (de hendel staat onderaan): een tik op de hendel drukt ook
  await maakFoto('pers'); await slaap(900); await maakFoto('stapel');
}
while (Date.now() - begin < max) {
  const s = await stand(), r = s.regie, w = r?.wacht ?? {}, k = s.knoppen ?? {};
  const hier = `${s.scherm}-${s.lees ?? ''}-${r?.stap ?? ''}-${w.soort ?? ''}-${w.wat ?? ''}`;
  if (hier !== was && s.scherm) { was = hier; await slaap(600); await maakFoto(hier); for (const [n, v] of Object.entries((await stand()).knoppen ?? {})) { const [x, y] = midden(v); if ((x < 0 || x > b || y < 0 || y > h) && !buiten.has(n + hier)) { buiten.add(n + hier); console.log('BUITEN BEELD', n, Math.round(x), Math.round(y), 'bij', hier); } } if (vlag('stappen')) console.log(((Date.now() - begin) / 1000).toFixed(1), hier); continue; }
  if (r?.stap === opt('stop', '-')) break;
  if (vlag('luister') && (r?.zin || s.krant?.praat)) { await slaap(150); continue; }      // een kind dat luistert: zolang er iemand praat doet het niets (met --echt: zo hoor je welke zinnen het spel zelf afkapt)
  if (r?.stap?.startsWith(opt('luier', '-')) && !luier) {   // bij deze stap doet het kind niets: foto's na zoveel tellen (--luiertijd 5,9), om te zien welke hulp er komt
    luier = true; const t0 = Date.now(); for (const t of opt('luiertijd', '5,10').split(',').map(Number)) { await slaap(Math.max(0, t * 1000 - (Date.now() - t0))); await maakFoto('luier_' + t); }
    was = ''; continue;
  }
  if (r?.stap?.startsWith(opt('hervat', '-')) && !hervat) {   // ophouden (de pijl terug, of met --hervathoe sluit: het tabblad herladen) en terugkomen met de knop verder: het moet verdergaan bij het deel waar het was
    hervat = true; await slaap(+opt('hervatna', 1500)); await maakFoto('hervat_voor');
    if (opt('hervathoe', 'terug') === 'sluit') { await p.reload(); await slaap(1500); } else { const q = (await stand()).knoppen?.terug; if (!q) { console.log('HERVAT: hier is geen pijl terug'); break; } await tik(q); await slaap(900); const q2 = await stand(); if (q2.scherm === 'krant' && q2.knoppen?.terug) await tik(q2.knoppen.terug); }      // aan het bureau vraagt de pijl het na: twee keer tikken
    let t = {}; for (let i = 0; i < 80 && t.scherm !== 'titel'; i++) { await slaap(400); t = await stand(); }
    await slaap(1200); await maakFoto('hervat_titel'); if (t.scherm !== 'titel') { console.log('HERVAT: niet op het beginscherm, maar', t.scherm); break; }
    await tik((await stand()).knoppen.speel); let n = {}; for (let i = 0; i < 40 && !n.regie; i++) { await slaap(300); n = await stand(); }
    await slaap(2200); n = await stand(); await maakFoto('hervat_na'); geknipt = geplakt = false; console.log('HERVAT bij stap', opt('hervat'), 'deel', r.deel, '-> verder in hoofdstuk', n.regie?.hoofdstuk, 'deel', n.regie?.deel, 'stap', n.regie?.stap); was = ''; continue;
  }
  if (s.scherm === 'titel') { if (speelt) { uit = true; break; } const n = opt('hoofdstuk', '1') === '0' ? k.los : k['hoofdstuk' + opt('hoofdstuk', '1')]; if (n) { await tik(n); await slaap(500); } await slaap(150); continue; }      // hoofdstuk 0 = zomaar een krant
  if (r) speelt = true;
  if (s.draad !== undefined) {                       // een draad van het ene knipsel naar het andere, tot er een blijft hangen
    const q = Object.entries(k).filter(([n]) => n.startsWith('knipsel:')); let n = s.draad;
    for (let i = 0; i < q.length && !n; i++) for (let j = i + 1; j < q.length && !n; j++) { await sleep(midden(q[i][1]), midden(q[j][1]), i + j === 1 ? 'draad' : ''); n = (await stand()).draad; }
    await slaap(500); await maakFoto('vraag'); const v = (await stand()).knoppen?.verder; if (v) await tik(v); await slaap(700); continue;
  }
  if (s.mussen !== undefined) {                      // het gerucht: een woord veranderen en doorfluisteren
    if (s.mussen === 'jij' && !k.fluister) { await tik(k['keus:zag']); await slaap(300); await maakFoto('mussen'); } else if (k.fluister) { if (s.mussen === 'einde') await maakFoto('mussen_einde'); await tik(k.fluister); await slaap(600); } else await slaap(300);
    continue;
  }
  if (s.kantlijn !== undefined) {                    // langs de kantlijn naar beneden vegen
    if (!s.af) { const x = (k.vel?.[0] ?? 0) + 28; await p.mouse.move(x, 26); await p.mouse.down(); for (let y = 26; y < h - 150; y += 7) { await p.mouse.move(x, y); await slaap(16); } await p.mouse.up(); await slaap(1200); await maakFoto('kantlijn'); }
    const v = (await stand()).knoppen?.weg; if (v) await tik(v); await slaap(700); continue;
  }
  if (s.uitsnede !== undefined) {                    // het kader naar de tak slepen
    const f = k.foto; await sleep([f[0] + f[2] * 0.37, f[1] + f[3] * 0.54], [f[0] + f[2] * 0.57, f[1] + f[3] * 0.48], 'uitsnede'); await tik(k.weg); await slaap(700); continue;
  }
  if (s.stift !== undefined) {                       // een paar woorden zwart vegen, en ophangen
    if (k.opnieuw && !s.stift) { for (const y of [110, 145, 215]) await sleep([30, y], [b - 60, y]); await maakFoto('stift'); }
    await tik(k.klaar); await slaap(900); await maakFoto('gedicht'); await tik((await stand()).knoppen?.klaar ?? k.klaar); await slaap(800); continue;
  }
  if (s.naast !== undefined) {                       // verhaal 2: dezelfde zin, in twee dagboeken
    if (s.naast < 2) { for (const i of [0, 1]) { await tik(k['zin:' + i]); await slaap(350); } await maakFoto('naast'); } else if (k.weg) { await tik(k.weg); await slaap(500); } else await slaap(300);
    continue;
  }
  if (s.tegenlicht !== undefined) {                  // het kaartje tegen de lantaarn houden
    if (!s.af) { const a1 = midden(k.kaartje), b1 = midden(k.lamp); await p.mouse.move(...a1); await p.mouse.down(); for (let i = 1; i <= 10; i++) { await p.mouse.move(a1[0] + (b1[0] - a1[0]) * i / 10, a1[1] + (b1[1] + 20 - a1[1]) * i / 10); await slaap(40); if (i === 5) await maakFoto('halverwege'); } await slaap(900); await p.mouse.up(); await maakFoto('tegenlicht'); } else { await slaap(600); await maakFoto('gelezen'); if (k.weg) await tik(k.weg); await slaap(600); }
    continue;
  }
  if (s.erbij !== undefined) {                       // acht tellen kijken, zeven gaten vullen, en dan twee films
    const kaart = Object.keys(k).filter((n) => n.startsWith('kaart_'));
    if (s.erbij === 'vel' && kaart.length) { await tik(k[kaart[s.nu % kaart.length]]); await slaap(330); if (s.nu === 1 || s.nu === 5) await maakFoto('vel'); } else if (k.klaar) { await maakFoto('erbij_' + s.erbij); await tik(k.klaar); await slaap(700); } else { if (['film', 'twee'].includes(s.erbij) && Math.random() < 0.3) await maakFoto('film'); await slaap(250); }
    continue;
  }
  if (s.nachten !== undefined) {                     // de poppetjes in hun nacht (eerst verkeerd), of de speld op allebei de randen van dinsdag
    if (k.weg) { await maakFoto('nachten_af'); await tik(k.weg); await slaap(900); continue; }
    if (s.bezig) { await slaap(300); continue; }
    if (s.nachten === 'speld') { const kant = s.spelden.length ? (s.spelden.includes('links') ? 'rechts' : 'links') : 'links'; await sleep(midden(k.speld), midden(k['dinsdag:' + kant]), 'speld_' + kant); await slaap(500); await maakFoto('speld_zit'); continue; }
    const plan = [['huib', 2], ['siem', 1], ['huib', 1], ['siem', 2]][nachtNr++ % 4]; await sleep(midden(k['pop:' + plan[0]]), midden(k['nacht:' + plan[1]]), 'pop'); await slaap(900); await maakFoto('nacht_' + plan.join('_')); await slaap(300); continue;
  }
  if (s.nagaan !== undefined) {                      // verhaal 3: een zin aantikken, kijken, en in een bakje leggen
    if (k.weg) { await maakFoto('nagegaan'); await tik(k.weg); await slaap(700); continue; } if (s.af) { await slaap(300); continue; }
    if (!s.gezien) { await tik(k.zin); await slaap(650); if ([0, 3, 6].includes(s.nagaan)) await maakFoto('kijkt_' + s.nagaan); } else { await sleep(midden(k.zin), midden(k['bak' + [0, 0, 1, 2, 2, 0, 0, 2, 2][s.nagaan]]), s.nagaan === 2 ? 'sleept_zin' : ''); await slaap(250); } continue;
  }
  if (s.herkomst !== undefined) {                    // elke regel naar waar hij vandaan komt
    if (k.weg) { await maakFoto('herkomst_af'); await tik(k.weg); await slaap(700); continue; } if (s.af) { await slaap(300); continue; }
    const i = [1, 2, 0, 3, 5, 6, 4].find((q) => k['vals:' + q]); if (s.herkomst === 1) await sleep(midden(k['vals:' + i]), midden(k['toen:' + ((i + 1) % 7)])); await sleep(midden(k['vals:' + i]), [midden(k['toen:' + i])[0], midden(k['toen:' + i])[1] + 12], s.herkomst === 1 ? 'vergelijkt' : ''); await slaap(600); if (s.herkomst === 3) await maakFoto('herkomst'); continue;
  }
  if (s.stempels !== undefined) {                    // drie stempels op elk stuk
    if (k.weg) { await maakFoto('gestempeld_' + s.stempels); await tik(k.weg); await slaap(600); continue; }
    const i = [0, 1, 2].find((q) => k['stempel' + q]); if (i === undefined) { await slaap(300); continue; } if (i === 0) await sleep(midden(k.stempel0), midden(k.blad), 'stempelt'); else await tik(k['stempel' + i]); await slaap(500); continue;
  }
  if (s.stofraam !== undefined) {                    // het stof van het raam vegen
    if (k.weg) { await maakFoto('schoon'); await tik(k.weg); await slaap(900); continue; } const g = k.glas; if (!g) { await slaap(200); continue; }
    await p.mouse.move(g[0] + 30, g[1] + 50); await p.mouse.down(); for (let y = 50; y < g[3] - 30; y += 26) { await p.mouse.move(g[0] + g[2] - 30, g[1] + y, { steps: 6 }); await p.mouse.move(g[0] + 30, g[1] + y + 13, { steps: 6 }); if (y > 130 && y < 160) await maakFoto('veegt'); } await p.mouse.up(); await slaap(300); continue;
  }
  if (s.fles !== undefined) {                        // een zin terug, door de hals
    if (s.rol > 0) { if (!s.rolde) await slaap(400); continue; } const w = s.fles === '' ? ['w_hoi', 'w_ik'] : null;
    if (s.fles === '' && k.w_burgemeester) { await tik(k.w_burgemeester); await slaap(500); await maakFoto('te_lang'); await slaap(1100); }
    for (const q of ['w_hoi', 'w_punt', 'w_ik', 'w_was', 'w_erbij']) { const n = (await stand()).knoppen; if (n[q]) { await tik(n[q]); await slaap(260); } }
    await maakFoto('zin_terug'); const n = (await stand()).knoppen; if (n.klaar) await tik(n.klaar); await slaap(900); await maakFoto('rolt'); await slaap(1500); continue;
  }
  if (s.lees) { await slaap(300); if (k.weg) await tik(k.weg); await slaap(400); continue; }
  if (s.krant) {
    if (s.krant.bezig) { await slaap(200); continue; }
    if (r?.stap?.startsWith('bureau') && r.stap !== bureau) { bureau = r.stap; geknipt = geplakt = false; if (hoofdstuk === '10' && bureau === 'bureau' && !opt('knip', '')) knip = [['moeder2', 'twee'], ['moeder2', 'verhalen']]; else if (hoofdstuk === '10') knip = opt('knip', gewoon[0]).split(',').map((q) => q.split(':')); }
    if (s.krant.dicht?.length) { await tik(k['map:' + s.krant.dicht[0]] ?? k['map:la']); await slaap(600); await maakFoto('open_' + s.krant.dicht[0]); continue; }
    if (k.voorkant) { await tik(k.voorkant); await slaap(600); await maakFoto('achterkant'); continue; }
    if (!geknipt && (['knip', 'plak', 'druk'].includes(r?.stap) || r?.hoofdstuk !== 1)) { await knippen(); geknipt = true; continue; }
    if (geknipt && !geplakt && (['plak', 'druk'].includes(r?.stap) || r?.hoofdstuk !== 1)) { await plakken(); geplakt = true; continue; }
    if (s.krant.praat && k.ballon) await tik(k.ballon);
  } else if (w.soort === 'tik' && Object.keys(k).some((n) => n.startsWith('keus:'))) { const wil = opt('kies', '').split(',').map((q) => k['keus:' + q]).find(Boolean) ?? Object.entries(k).find(([n]) => n.startsWith('keus:'))[1]; await tik(wil); await slaap(500); }
  else if (w.soort === 'tik' && k.doel) { await tik(k.doel); await slaap(300); }
  else if (w.soort === 'tik' && k['raak_' + w.wat]) { await tik(k['raak_' + w.wat]); await slaap(300); }
  else if (w.soort === 'kijk') { const e = Object.entries(k).filter(([n]) => n.startsWith('kijk:')); if (k.verder) { await tik(k.verder); await slaap(300); } else if (e.length) { await tik(e[Math.floor(Math.random() * e.length)][1]); await slaap(700); await maakFoto('kijkt'); } }
  await slaap(140);
}
await maakFoto('eind'); if (!uit && vlag('stappen')) console.log('stand:', JSON.stringify(await stand()).slice(0, 2500));
console.log(uit ? `UIT na ${((Date.now() - begin) / 1000).toFixed(0)} s` : `gestopt bij ${was}`, fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'geen fouten');
await ctx.close(); await br.close(); srv.close();
process.exit(0);
