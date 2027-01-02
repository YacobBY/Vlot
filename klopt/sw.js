// SPDX-License-Identifier: GPL-3.0-or-later
// De service worker van Los.  (Naar Leesspel, zonder losse pakketten.)  Drie dingen:
//  1. twee koppen (COOP/COEP) op de pagina en de werkers: GitHub Pages kan ze niet zetten, en zonder rekent het oor met een draad in plaats van vier;
//  2. de kleine bestanden bewaren, zodat het spel zonder internet start;
//  3. een nieuwe versie klaarzetten, helemaal. Pas bij het openen van het spel gaat hij in (waker.js), nooit midden in een verhaal.
// gereedschap/spel/pagina.sh vult de lijsten in. Het model van het oor bewaart het oor zelf.
const KLEIN = {"Knopletter.ttf": "8019a6e3198a", "Leesletter.ttf": "e554147252aa", "bestanden.js": "92e94f9c1a74", "brug.js": "8f2056d0cb98", "icoon-192.png": "c56029e99389", "icoon-512.png": "38c578771255", "index.audio.position.worklet.js": "be33985bc716", "index.audio.worklet.js": "5b476a9c9ce6", "index.html": "4b18dcb570c3", "index.js": "9a877f4a2f7f", "manifest.json": "d0cbfd1ea133", "nep-oor.js": "7963a15ad2aa", "oor/BRON.txt": "42f0c89b913c", "oor/bestanden.js": "85d44474f830", "oor/beurt.js": "0ef670dd59f9", "oor/microfoon.js": "02c429a3c638", "oor/omreken.js": "b9c954ca08ec", "oor/oor.js": "5afc2b6711f6", "oor/opname-worklet.js": "f7accc5ae498", "oor/tinyasr-werker.js": "4f1886612d66", "oor/volg.js": "885c45085ce8", "toestel.js": "454d674087b9", "waker.js": "8b7bc57d2ab9"};
const GROOT = {"index.wasm": "8aaa40f5e568", "index.pck": "86f247528661"};
const KAS = 'klopt-bestanden';                                         // eigen naam: Leesspel en Baab staan op hetzelfde adres
const MAP = new URL(self.registration.scope).pathname;
const url = (naam, hash) => `${MAP}${naam}?h=${hash}`;

/** Alleen met de goede inhoud: vlak na een uitgave geeft een server soms nog even het oude bestand. */
async function haal(kas, naam, hash) {
  if (await kas.match(url(naam, hash))) return;
  const a = await fetch(url(naam, hash), { cache: 'no-store' });
  if (!a.ok) throw new Error(`${naam}: ${a.status}`);
  const som = new Uint8Array(await crypto.subtle.digest('SHA-256', await a.clone().arrayBuffer()));
  if (![...som].map((b) => b.toString(16).padStart(2, '0')).join('').startsWith(hash)) throw new Error(`${naam}: andere inhoud`);
  await kas.put(url(naam, hash), a);
}
self.addEventListener('install', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS), eerste = !self.registration.active;
  await Promise.all(Object.entries(KLEIN).map(([n, h]) => haal(kas, n, h)));
  if (eerste) await self.skipWaiting();
  else for (const [n, h] of Object.entries(GROOT)) await haal(kas, n, h);
})()));
self.addEventListener('activate', (e) => e.waitUntil((async () => {
  const kas = await caches.open(KAS), houden = new Set(Object.entries({ ...KLEIN, ...GROOT }).map(([n, h]) => new URL(url(n, h), location.href).href));
  await Promise.all((await kas.keys()).filter((k) => !houden.has(k.url)).map((k) => kas.delete(k)));
  await self.clients.claim();
})()));
self.addEventListener('message', (e) => {
  if (e.data === 'wissel') self.skipWaiting();
  if (e.data === 'claim') e.waitUntil(self.clients.claim());
});
function metKoppen(a) {
  const koppen = new Headers(a.headers);
  koppen.set('Cross-Origin-Opener-Policy', 'same-origin');
  koppen.set('Cross-Origin-Embedder-Policy', 'require-corp');
  return new Response(a.body, { status: a.status, statusText: a.statusText, headers: koppen });
}
self.addEventListener('fetch', (e) => {
  const v = e.request, u = new URL(v.url);
  if (v.method !== 'GET' || u.origin !== location.origin || !u.pathname.startsWith(MAP)) return;
  const naam = u.pathname.slice(MAP.length) || 'index.html';
  if (!(naam in KLEIN)) return;                                      // groot of onbekend: rechtstreeks van het net
  e.respondWith((async () => metKoppen(await (await caches.open(KAS)).match(url(naam, KLEIN[naam])) || await fetch(v)))());
});
