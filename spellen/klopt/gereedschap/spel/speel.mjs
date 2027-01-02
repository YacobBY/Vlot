// SPDX-License-Identifier: GPL-3.0-or-later
// Speelt het spel in een browser zonder scherm, met een nagedaan kind, en maakt foto's.
//   node gereedschap/spel/speel.mjs [--browser webkit|firefox = de browser van een iPad, of Firefox (in een nagedaan scherm)] [--map tmp/uit] [--maat 360x780] [--hoofdstuk 2] [--vanaf 1] [--lees 2 = bij een keuze de tweede zin] [--stop vos] [--foto tmp/foto/a] [--oor nep|geen] [--rust] [--echt = met de stemmen op hun eigen tempo] [--max 50] [--video map] [--zegt [alles] = bijhouden welke stem klinkt: afgekapte zinnen en lange stiltes, met alles ook elke zin] [--terug stap = daar ophouden met het kruisje en weer beginnen] [--dom = bij elke stap eerst ernaast tikken en twintig tellen niets doen, met foto's van de hulp]
// Het nagedane kind sleept echt: het schuift het vel, pakt eerst een strook die niet klopt en dan de goede, en sleept het knipsel uit het bakje.
// Elke nieuwe stap en elk nieuw soort wachten geeft een foto. Eindigt met UIT, of met waar het bleef hangen.
import { createRequire } from 'module';
import fs from 'fs';
const require = createRequire(import.meta.url), a = process.argv.slice(2), opt = (n, d) => { const i = a.indexOf('--' + n); return i < 0 ? d : a[i + 1]; }, vlag = (n) => a.includes('--' + n);
const pw = require(process.env.PLAYWRIGHT_PAD || process.env.HOME + '/.cache/leesspel/playwright'), soort = opt('browser', 'chromium');      // --browser webkit|firefox: de browser van een iPad, of Firefox
if (soort === 'firefox' && !process.env.SPEEL_XVFB) { const r = require('child_process').spawnSync('xvfb-run', ['-a', '-s', '-screen 0 1600x1200x24', process.execPath, ...process.argv.slice(1)], { stdio: 'inherit', env: { ...process.env, SPEEL_XVFB: '1' } }); process.exit(r.status ?? 1); }      // Firefox zonder scherm heeft geen WebGL: hij krijgt een nagedaan scherm (Xvfb), nooit het echte
const { serveer } = require('./serveer.js');
const [b, h] = opt('maat', '360x780').split('x').map(Number), max = +opt('max', 50) * 1000, foto = opt('foto', ''), oor = opt('oor', 'nep'), video = opt('video', '');
const { srv, url } = await serveer({ map: opt('map', 'tmp/uit') });
const br = await pw[soort].launch(soort === 'chromium' ? { args: [...(vlag('zacht') ? ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] : ['--use-gl=angle', '--use-angle=gl-egl', '--ignore-gpu-blocklist']), '--autoplay-policy=no-user-gesture-required'] } : soort === 'firefox' ? { headless: false, firefoxUserPrefs: { 'webgl.force-enabled': true } } : {});
const ctx = await br.newContext({ viewport: { width: b, height: h }, deviceScaleFactor: +opt('dpr', 2), hasTouch: true, ...(video && { recordVideo: { dir: video, size: { width: b, height: h } } }) });
const p = await ctx.newPage(), fouten = [];
p.on('console', (m) => { const t = m.text(); if ((m.type() === 'error' || /SCRIPT ERROR|USER ERROR/.test(t)) && !/glBlitFramebuffer: Read and write color/.test(t)) fouten.push(t.slice(0, 300)); if (vlag('praat')) console.log(t); });
p.on('pageerror', (e) => fouten.push('PAGINA ' + e.message));
await p.goto(`${url}?oor=${oor}&mic=ja&vanaf=${opt('vanaf', '')}${vlag('rust') ? '&rust=1' : ''}${vlag('echt') ? '' : '&vlug=1'}`);
for (let i = 0; i < 90; i++) { await new Promise((ok) => setTimeout(ok, 500)); if (await p.evaluate(() => !!window.LosBrug?.stand?.()?.scherm).catch(() => false)) break; }      // de pagina herlaadt zichzelf soms een keer
const begin = Date.now(), slaap = (ms) => new Promise((ok) => setTimeout(ok, ms)), stand = () => p.evaluate(() => window.LosBrug?.stand?.() ?? {}).catch(() => ({}));
// Een echte vinger, geen muis: zo doet een telefoon het ook.
const cdp = soort === 'chromium' ? await ctx.newCDPSession(p) : null;      // een echte vinger kan alleen Chromium nadoen; de andere browsers krijgen de muis
const raak = cdp ? (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y, id: 1 }] }) : async (type, x, y) => { if (type === 'touchEnd') return p.mouse.up(); await p.mouse.move(x, y); if (type === 'touchStart') await p.mouse.down(); };
const sleep = async (van, naar, ms = 420) => { await raak('touchStart', ...van); for (let i = 1; i <= 14; i++) { await raak('touchMove', van[0] + (naar[0] - van[0]) * i / 14, van[1] + (naar[1] - van[1]) * i / 14); await slaap(ms / 14); } await raak('touchEnd'); };
const tik = async (v) => { const x = v[0] + v[2] / 2, y = v[1] + v[3] / 2; await raak('touchStart', x, y); await slaap(70); await raak('touchEnd'); };
if (foto) fs.mkdirSync(foto, { recursive: true });
// --zegt: houdt bij welke stem er klinkt (tien keer per tel). Aan het eind: elke zin die werd afgekapt (een andere stem begon terwijl deze nog bezig was) en elke stilte van meer dan vier tellen, met de stap erbij.
if (vlag('zegt')) await p.evaluate(() => { window._zegt = []; let was = '', nog = 0; setInterval(() => { const s = window.LosBrug?.stand?.(); if (!s) return; const id = s.stem?.id ?? ''; if (id !== was) { window._zegt.push({ t: Date.now(), id, lang: s.stem?.nog ?? 0, kapt: was !== '' && nog > 0.4 ? was : '', rest: nog, stap: (s.regie?.stap ?? '') + '/' + (s.regie?.wacht?.soort ?? ''), scherm: s.scherm }); was = id; } nog = s.stem?.nog ?? 0; }, 100); });
if (vlag('stappen')) console.log('kaart:', await p.evaluate(() => { const g = document.createElement('canvas').getContext('webgl2'), e = g?.getExtension('WEBGL_debug_renderer_info'); return e ? g.getParameter(e.UNMASKED_RENDERER_WEBGL) : 'geen'; }));
await p.evaluate((n) => { window._lees = n; }, +opt('lees', 1)).catch(() => {});
const gezocht = new Set();
let nr = 0, was = '', uit = false, bezigMet = '', speelt = false;
const maakFoto = async (naam) => { if (foto) await p.screenshot({ timeout: 6000, path: `${foto}/${String(nr++).padStart(2, '0')}-${naam.replace(/[^a-z0-9]+/gi, '_')}.png` }).catch(() => console.log('foto lukt niet:', naam)); };
async function schrijf(vak, streken) {            // de streken van de letter, waar het spel zegt dat ze liggen
  for (const s of streken) {
    const l = s.map(([x, y]) => [vak[0] + x * vak[2], vak[1] + y * vak[3]]);
    await p.mouse.move(...l[0]); await p.mouse.down(); for (const q of l) { await p.mouse.move(...q); await slaap(14); } await p.mouse.up(); await slaap(60);
    if (foto && s === streken[0]) await maakFoto('schrijft');
  }
}
while (Date.now() - begin < max) {
  const s = await stand(), r = s.regie, w = r?.wacht ?? {}, k = s.knoppen ?? {};
  const hier = `${s.scherm}-${r?.stap ?? ''}-${w.soort ?? ''}-${w.wat ?? ''}`;
  for (const [naam, v] of Object.entries(k)) { const cx = v[0] + v[2] / 2, cy = v[1] + v[3] / 2; if ((cx < 0 || cy < 0 || cx > b || cy > h) && !gezocht.has('buiten' + naam + hier)) { gezocht.add('buiten' + naam + hier); console.log(`BUITEN BEELD ${naam} [${v.map(Math.round)}] bij ${hier}`); } }      /* iets om op te tikken waarvan het midden buiten het scherm ligt */
  if (hier !== was && s.scherm) { was = hier; await slaap(vlag('rust') ? 60 : 550); await maakFoto(hier); if (vlag('stappen')) console.log(((Date.now() - begin) / 1000).toFixed(1), hier); continue; }
  if (s.scherm === 'titel') { if (r === undefined && speelt) { uit = true; break; } if (s.oor === 'luistert' || s.oor === 'opent') await p.evaluate(() => window.nepOor?.lees(1).catch(() => {})); else if (k.mag) await tik(k.mag); else if (k["hoofdstuk" + opt("hoofdstuk", "1")]) { await tik(k["hoofdstuk" + opt("hoofdstuk", "1")]); } else { const o = k["oor" + Math.ceil(+opt("hoofdstuk", "1") / 5)]; if (o) { await tik(o); await slaap(500); await maakFoto("titel_zaak"); } } await slaap(400); continue; }
  if (r) speelt = true;
  if (r?.stap === opt('terug', '-') && !gezocht.has('terug') && k.terug) { gezocht.add('terug'); await maakFoto('voor_stoppen'); await tik(k.terug); await slaap(2500); await maakFoto('gestopt_titel'); const t = await stand(); console.log('gestopt bij', r.stap, '-> scherm', t.scherm, 'voorop:', t.waar); speelt = false; const kn = t.knoppen?.['hoofdstuk' + (t.waar ?? opt('hoofdstuk', '1'))]; if (kn) await tik(kn); await slaap(3500); const n = await stand(); console.log('terug in', n.regie?.stap); await maakFoto('terug'); continue; }      // --terug <stap>: daar stoppen met het kruisje, en meteen weer verder
  if (r?.stap === opt('stop', '-')) break;
  if (vlag('dom') && w.soort && !['vel', 'kaart'].includes(w.soort) && !gezocht.has('dom' + hier)) { gezocht.add('dom' + hier); await tik([b * 0.06, h * 0.22, 4, 4]); await slaap(6000); await maakFoto("dom_hint1"); await slaap(9500); await maakFoto("dom_hint2"); continue; }      // --dom: eerst ernaast tikken en niets doen: komt er hulp?
  const mid = (v) => [v[0] + v[2] / 2, v[1] + v[3] / 2];
  if (w.soort === 'tik' && k.doel) { const vel = (w.wat.includes('vel_meeuwen') && k.vel_meeuwen) || k.doel; await tik(vel); await slaap(300); }
  else if (w.soort === 'vel' && k.verder) { await slaap(500); await tik(k.verder); await slaap(600); }
  else if (w.soort === 'veeg' && k.greep) { const m = mid(k.greep); await sleep(m, [b * 0.25, m[1]], 700); await maakFoto('veeg_links'); await slaap(300); await sleep([b * 0.25, m[1]], [b * 0.8, m[1]], 600); await maakFoto('veeg_rechts'); }
  else if (w.soort === 'zoek' && k.doel && k.greep) { if (!gezocht.has(w.wat)) { gezocht.add(w.wat); const m = mid(k.greep); await sleep([Math.min(m[0], b - 20), m[1]], [b * 0.35, m[1]], 700); await maakFoto('zoek_geveegd'); await slaap(400); } const s2 = (await stand()).knoppen; if (s2?.doel) await tik(s2.doel); await slaap(900); }
  else if (w.soort === 'stroken') {
    if (k.hand) { await slaap(700); await maakFoto('strook_in_de_hand'); const m = mid(k.hand); await sleep(m, [m[0], m[1] - 110], 380); await slaap(200); await maakFoto('strook_omhoog'); await slaap(1500); }
    else { const n = Object.keys(k).filter((q) => q.startsWith('strook_')), goed = n.find((q) => q.endsWith('_goed')), eerst = gezocht.has('fout' + w.wat); gezocht.add('fout' + w.wat); const kies = eerst ? goed : n.filter((q) => q !== goed)[2]; if (kies) await tik(k[kies]); await slaap(500); }
  }
  else if (w.soort === 'rijm') { for (const l of ['s', 'o', 'k', 'klaar']) { const q = (await stand()).knoppen?.['toets_' + l]; if (q) await tik(q); await slaap(250); } await slaap(1200); }
  else if (w.soort === 'kaart' && (k.stop || k.verder)) { await slaap(900); await maakFoto('kaart'); await tik(k.stop || k.verder); await slaap(1500); }
  else if (w.soort === 'film') {
    const volgorde = ['twaalf', 'geit', 'boven', 'wacht', 'sok', 'tik'], goed = ['twaalf', 'boven', 'wacht', 'boink', 'sok', 'tik'];
    const over = Object.keys(k).filter((q) => q.startsWith('film_')).map((q) => q.slice(5));
    if (over.length === 3) { gezocht.add('film'); if (k.vak1) for (let i = 0; i < 6; i++) { await tik((await stand()).knoppen.vak1); await slaap(250); } }
    else if (over.length) { const lijst = gezocht.has('film') ? goed : volgorde, n = lijst.find((q) => over.includes(q)); let v = k['film_' + n]; for (let i = 0; i < 6 && v && v[1] + v[3] > h - 4; i++) { await sleep([b / 2, h - 60], [b / 2, h - 190], 350); await slaap(500); v = (await stand()).knoppen?.['film_' + n]; } if (v) { await tik(v); await maakFoto('film_' + n); } await slaap(700); }
  }
  else if (w.soort === 'stapel') { const n = Object.keys(k).filter((q) => /^stapel_\d/.test(q))[0]; if (n) { if (!gezocht.has('stapel')) { gezocht.add('stapel'); await sleep(mid(k[n]), mid(k.stapel_doel), 500); await maakFoto('gestapeld'); } else await tik(k[n]); await slaap(450); } }
  else if (w.soort === 'haakjes') { const n = Object.keys(k).filter((q) => q.startsWith('haak_'))[0]; if (n) { await tik(k[n]); await slaap(700); await maakFoto('haakjes_dicht'); } }
  else if (w.soort === 'baan') { const goed = ['geit', 'reiger', 'hamster', 'meeuw', 'wolf'], nu = w.wat.split(','), i = goed.findIndex((g, n) => nu[n] !== g); if (i >= 0 && k['stuk_' + goed[i]]) { await sleep(mid(k['stuk_' + goed[i]]), [mid(k['stuk_' + nu[i]])[0] - 4, mid(k['stuk_' + nu[i]])[1]], 500); await slaap(400); await maakFoto('stuk'); } }
  else if (w.soort === 'mos') { if (k.mosregel) { const v = k.mosregel; for (const y of [0.15, 0.5, 0.85]) await sleep([v[0] + 2, v[1] + v[3] * y], [v[0] + v[2] - 2, v[1] + v[3] * y], 380); await maakFoto('geveegd'); } else if (k.verder) { await slaap(900); await tik(k.verder); await slaap(600); } }
  else if (w.soort === 'wis' && k.ding) { const v = k.ding, n = Math.ceil(v[3] / 30); for (let i = 0; i <= n; i++) { const y = v[1] + v[3] * i / n, l = [Math.max(4, v[0]), y], q = [Math.min(b - 4, v[0] + v[2]), y]; if (y < 4 || y > h - 4) continue; await sleep(i % 2 ? q : l, i % 2 ? l : q, 330); const nog = (await stand()).regie?.wacht?.soort; if (nog !== 'wis') break; if (i === (n >> 1)) await maakFoto('half_geveegd'); } await maakFoto('schoon'); }
  else if (w.soort === 'briefje') { const wil = k.brief_goed ? ['links', 'goed'] : vlag('andersom') ? ['niets', 'tram', 'uur'] : ['tram', 'uur', 'niets'], los = (w.wat || '').split('|'), n = wil.find((q) => k['brief_' + q] && los.includes(q) && (q === 'uur' || !gezocht.has('brief' + q))); if (n) { gezocht.add('brief' + n); const v = k['brief_' + n]; await sleep(mid(v), [b / 2, h * 0.2], 600); await slaap(700); await maakFoto('strook_' + n); await slaap(1500); } else if (k.klaar) { await tik(k.klaar); await slaap(900); } }
  else if (w.soort === 'sleep' && k.ding && k.doel) { await slaap(500); await maakFoto('slepen'); await sleep(mid(k.ding), mid(k.doel), 700); await slaap(500); }
  else if (w.soort === 'typ' && k.typ_klaar) { for (const l of ['h', 'o', 'i', 'spatie', 'j', 'i', 'j']) { const q = (await stand()).knoppen?.['typ_' + l]; if (q) await tik(q); await slaap(120); } await maakFoto('getypt'); const q = (await stand()).knoppen?.typ_klaar; if (q) await tik(q); await slaap(900); }
  else if (w.soort === 'bladen' && k.slinger && k.blad_bakker) {      // een blad lezen, een paar letters laten vallen, en dan op volgorde slepen: telkens een
    const goed = ['bakker', 'wolf', 'specht', 'meeuwen', 'schildpad'], nu = w.wat.split(',');
    if (!gezocht.has('blad')) { gezocht.add('blad'); const v = k.blad_meeuwen; await tik([v[0], v[1], v[2], v[3] * 0.3]); await slaap(900); continue; }
    if (!gezocht.has('uit')) { gezocht.add('uit'); for (let i = 0; i < 3; i++) { const v = (await stand()).knoppen?.blad_meeuwen; if (v) await tik([v[0], v[1] + v[3] * 0.6, v[2], v[3] * 0.3]); await slaap(500); } await maakFoto('letters'); await slaap(3500); continue; }
    const i = goed.findIndex((g, n) => nu[n] !== g);
    if (i >= 0) { const a = k['blad_' + goed[i]], z = k['blad_' + nu[i]]; await sleep([a[0] + a[2] * 0.6, a[1] + a[3] * 0.3], [a[0] + a[2] * 0.6, z[1] + a[3] * 0.3], 600); await slaap(400); if (i !== 1) await maakFoto('gesleept'); if (i === 1 && !gezocht.has('tussen')) { gezocht.add('tussen'); await tik((await stand()).knoppen.slinger); await slaap(3500); await maakFoto('tussendoor'); } }
    else { await tik(k.slinger); await slaap(3500); }
  }
  else if (w.soort === 'leg' && k.bakje && k.doel) { await slaap(300); const v = mid(k.bakje), n = mid(k.doel); await sleep(v, [n[0], n[1] + 26 * (b / 360)], 700); await maakFoto('gelegd'); await slaap(500); }
  else if (w.soort === 'pas' && k.bakje && k.doel) { if (k.greep) await sleep(mid(k.greep), [10, mid(k.greep)[1]], 500); await slaap(300); const v = mid(k.bakje), n = mid(k.doel); await sleep(v, [n[0], n[1] + 26 * (b / 360)], 900); await maakFoto('gepast'); }
  await slaap(vlag('rust') ? 30 : 120);
}
await maakFoto('eind');
if (vlag('zegt')) { const Z = await p.evaluate(() => window._zegt ?? []).catch(() => []), t = (q) => ((q.t - begin) / 1000).toFixed(1); let n = 0; for (let i = 0; i < Z.length; i++) { const q = Z[i]; if (q.id) n++; if (q.id && opt('zegt', '') === 'alles') console.log(`ZEGT ${t(q)} ${q.id} ${q.lang.toFixed(1)} s bij ${q.stap}`); if (q.kapt) console.log(`AFGEKAPT ${t(q)} ${q.kapt} (nog ${q.rest.toFixed(1)} s) door ${q.id || 'stilte'} bij ${q.stap}`); if (!q.id && Z[i + 1] && Z[i + 1].t - q.t > 4000) console.log(`STIL ${t(q)} ${((Z[i + 1].t - q.t) / 1000).toFixed(1)} s bij ${q.stap} -> ${Z[i + 1].stap}, daarna ${Z[i + 1].id}`); } console.log(n, 'zinnen gehoord'); }
console.log(uit ? `UIT na ${((Date.now() - begin) / 1000).toFixed(0)} s` : `gestopt bij ${was}`, fouten.length ? `FOUTEN ${fouten.length}\n` + [...new Set(fouten)].slice(0, 8).join('\n') : 'geen fouten');
await ctx.close(); await br.close(); srv.close();
process.exit(0);
