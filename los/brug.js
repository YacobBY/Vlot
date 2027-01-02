// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van de brug (de Godot-kant is kern/brug.gd). Zet window.LosBrug neer voor Godot start.  (Naar Leesspel.)
// Een JSON-tekst per bericht, in beide richtingen. De verstane tekst (`gehoord`) gaat er NIET overheen, en geluid al helemaal niet.
//   ?oor=nep   het nep-oor (nep-oor.js), voor de proefspeler        ?oor=geen   doen alsof er geen oor is
window.addEventListener('beforeunload', (e) => e.stopImmediatePropagation(), true);      // Firefox zegt dit ook als de pagina blijft staan, en dan stopt Godot
const STIL_MS = 450;                           // zo lang na de vraag is het spel stil: pas daarna telt wat de microfoon hoort
const kies = new URLSearchParams(location.search).get('oor');
let Oor = null, haalt = null, keer = 0;
async function haalOor() {
  if (kies === 'geen') throw new Error('geen oor');
  haalt ??= import((kies === 'nep' ? './nep-oor.js' : './oor/oor.js') + (keer ? `?keer=${keer + 1}` : '')).then((m) => { Oor = m.Oor; return Oor; }, (e) => { keer++; haalt = null; throw e; });
  return haalt;
}
let naarGodot = null, geefStand = null, standTekst = '{}', beurt = 0, ooitOpen = false, gaatOpen = 0, staatEr;
const wachtrij = [];
function meld(soort, gegevens = {}) {
  const tekst = JSON.stringify({ soort, ...gegevens });
  if (soort === 'mic') dispatchEvent(new CustomEvent('oor.mic', { detail: gegevens }));      // voor toestel.js
  if (naarGodot) naarGodot(tekst); else wachtrij.push(tekst);
}
const tekstVan = (e) => (e?.message ? `${e.name}: ${e.message}` : String(e));
const magMic = async () => navigator.permissions?.query({ name: 'microphone' }).then((m) => m.state).catch(() => '') ?? '';
function alsHijVraagt(vraagt) { magMic().then((m) => { if (m === 'prompt') vraagt(); else if (!m) setTimeout(vraagt, 500); }); }
if (!['nep', 'geen'].includes(kies)) navigator.permissions?.query({ name: 'microphone' }).then((m) => {
  const kijk = () => { if (m.state === 'granted') meld('mic', { stand: 'mag' }); };
  m.onchange = kijk; kijk();
}).catch(() => {});
const net = (s, nr) => { const { gehoord, meting, ...rest } = s; return { ...rest, nr }; };

const doe = {
  staat() { staatEr(); },
  async laad() {
    try { meld('geladen', await (await haalOor()).laad({ voortgang: (binnen, totaal) => meld('voortgang', { binnen, totaal }) })); }
    catch (e) { console.warn('oor laadt niet:', e); meld('oorfout', { fout: tekstVan(e) }); }
  },
  async luister(b) {
    const mijn = ++beurt;
    if (!Oor) { meld('oorfout', { nr: b.nr, fout: 'niet geladen' }); return; }
    Oor.stop();
    const stil = new Promise((ok) => { setTimeout(ok, kies === 'nep' ? 0 : STIL_MS); });
    let open = false;
    gaatOpen = mijn;
    if (kies !== 'nep') alsHijVraagt(() => { if (mijn === beurt && !open) meld('microfoon', { nr: b.nr, stand: 'vraagt' }); });
    try { await Oor.open(); open = ooitOpen = true; }
    catch (e) {
      open = true;
      const vast = kies !== 'nep' && await magMic() === 'denied';
      if (mijn === beurt) meld('oorfout', { nr: b.nr, fout: 'microfoon', waarom: tekstVan(e), vast });
      return;
    } finally { if (gaatOpen === mijn) gaatOpen = 0; }
    await stil;
    if (mijn !== beurt) { if (document.visibilityState === 'hidden') Oor.sluit(); return; }
    meld('microfoon', { nr: b.nr, stand: 'open' });
    try {
      Oor.luister(b.zinnen, { ...(b.stilteS && { stilteS: b.stilteS }), ...(b.maxS && { maxS: b.maxS }), ...(b.vanaf && { vanaf: b.vanaf }),
        opTussen: (s) => { if (mijn === beurt) meld('tussen', net(s, b.nr)); },
        opKlaar: (u) => {
          if (mijn !== beurt) return;
          if (u.reden !== 'fout') meld('uitslag', net(u, b.nr));
          else meld('oorfout', u.gedempt ? { nr: b.nr, fout: 'microfoon', waarom: 'stil' } : { nr: b.nr, fout: 'gestopt' });
        } });
    } catch (e) { console.warn('luisteren lukt niet:', e); meld('oorfout', { nr: b.nr, fout: tekstVan(e) }); }
  },
  async mic({ zacht } = {}) {
    if (zacht && await magMic() !== 'granted') return;
    let open = false;
    if (!zacht) alsHijVraagt(() => { if (!open) meld('mic', { stand: 'vraagt' }); });
    try { const o = await haalOor(); await o.open(); open = ooitOpen = true; o.sluit(); meld('mic', { stand: 'mag' }); }
    catch (e) { open = true; if (!zacht) meld('mic', { stand: 'nee', waarom: e?.soort || 'kan niet' }); }
  },
  klaar() { Oor?.klaar(); },
  stop() { beurt++; Oor?.stop(); if (gaatOpen) { gaatOpen = 0; Oor?.sluit(); } },
  sluit() { Oor?.sluit(); },
  scherm(b) { document.documentElement.dataset.scherm = b.naam; },
};
window.LosBrug = {
  staat: new Promise((ok) => { staatEr = ok; }),
  verbind(bericht, stand) { naarGodot = bericht; geefStand = stand; for (const t of wachtrij.splice(0)) naarGodot(t); },
  stuur(tekst) { const b = JSON.parse(tekst); Promise.resolve().then(() => doe[b.soort]?.(b)).catch((e) => console.warn('brug:', b.soort, e)); },
  zetStand(tekst) { standTekst = tekst; },
  /** Voor de proefspeler: wat is er NU te zien en te tikken? `knoppen` in css-pixels van het venster. */
  stand() {
    geefStand?.();
    const s = JSON.parse(standTekst), c = document.getElementById('canvas'), r = c.getBoundingClientRect(), fx = r.width / c.width, fy = r.height / c.height;
    for (const [id, [x, y, b, h]] of Object.entries(s.knoppen ?? {})) s.knoppen[id] = [r.x + x * fx, r.y + y * fy, b * fx, h * fy];
    return s;
  },
  meld,
};
document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'hidden' && Oor) { beurt++; Oor.stop(); Oor.sluit(); meld('afgebroken'); } });
// Cameragat en veegbalk
const maat = document.createElement('div');
maat.style.cssText = 'position:fixed;visibility:hidden;padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)';
document.body.append(maat);
const randen = () => { const s = getComputedStyle(maat), c = document.getElementById('canvas').getBoundingClientRect(); meld('randen', { links: parseFloat(s.paddingLeft), boven: parseFloat(s.paddingTop), rechts: parseFloat(s.paddingRight), onder: parseFloat(s.paddingBottom), breed: c.width }); };
addEventListener('resize', randen); randen();
