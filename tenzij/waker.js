// SPDX-License-Identifier: GPL-3.0-or-later
// De pagina-kant van sw.js: de koppen, een nieuwe versie, en de twee grote bestanden van Godot.  (Naar Leesspel.)
import { GROOT } from './bestanden.js';
const KAS = 'tenzij-bestanden', na = (ms) => new Promise((ok) => setTimeout(ok, ms)), eens = (doel, wat) => new Promise((ok) => doel.addEventListener(wat, ok, { once: true }));

/** Herlaadt hooguit een keer per minuut per reden; anders zou een browser die niet wil eeuwig rondgaan. */
async function herlaad(reden) {
  if (Date.now() - (+sessionStorage.getItem('tenzij-herladen-' + reden) || 0) < 60000) return;
  sessionStorage.setItem('tenzij-herladen-' + reden, Date.now());
  console.log(`[proef] herlaad reden=${reden}`);
  location.reload();
  await new Promise(() => {});
}
/** Voor het spel begint: de service worker is de baas (dan mag het oor met meer draden rekenen), en een nieuwe versie gaat nu in. Lukt het niet, dan gaat alles gewoon door. */
export async function waker() {
  const sw = navigator.serviceWorker;
  if (!sw || !Object.keys(GROOT).length) return;
  try {
    const had = !!sw.controller, reg = await sw.register('sw.js', { updateViaCache: 'none' });
    if (!had) {
      const baas = eens(sw, 'controllerchange');
      reg.active?.postMessage('claim');
      if (!sw.controller) await Promise.race([baas, na(8000)]);
      if (!self.crossOriginIsolated && sw.controller) await herlaad('koppen');
      return;
    }
    await Promise.race([reg.update().catch(() => {}), na(2500)]);
    const nieuw = reg.installing;
    if (nieuw) for (const t0 = performance.now(); nieuw.state === 'installing' && performance.now() - t0 < 6000;) await na(60);
    if (reg.waiting) {
      const wissel = eens(sw, 'controllerchange');
      reg.waiting.postMessage('wissel');
      await Promise.race([wissel, na(4000)]);
      await herlaad('versie');
    }
    if (!self.crossOriginIsolated) await herlaad('koppen');
  } catch (e) { console.warn('zonder service worker:', e); }
}
/** Godot haalt index.wasm en index.pck met fetch(). Die komen uit de kas, of van het net onder een naam met hun vingerafdruk erin. */
export function grootUitKas() {
  const echt = window.fetch.bind(window);
  window.fetch = async (bron, opties) => {
    const naam = String(bron?.url || bron).split(/[?#]/)[0].split('/').pop();
    if (!(naam in GROOT)) return echt(bron, opties);
    const url = `${naam}?h=${GROOT[naam]}`, kas = await caches.open(KAS).catch(() => null), ligt = await kas?.match(url);
    if (ligt) return ligt;
    const a = await echt(url, { ...opties, cache: kas ? 'no-store' : 'default' });
    if (a.ok) (async (b) => {
      try {
        const som = new Uint8Array(await crypto.subtle.digest('SHA-256', await b.clone().arrayBuffer()));
        if ([...som].map((x) => x.toString(16).padStart(2, '0')).join('').startsWith(GROOT[naam])) await kas?.put(url, b);
      } catch { /* vol, of geen opslag: dan de volgende keer weer van het net */ }
    })(a.clone());
    return a;
  };
}
