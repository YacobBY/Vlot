// SPDX-License-Identifier: GPL-3.0-or-later
// De service worker van Tenzij.  (Naar Leesspel, zonder losse pakketten.)  Drie dingen:
//  1. twee koppen (COOP/COEP) op de pagina en de werkers: GitHub Pages kan ze niet zetten, en zonder rekent het oor met een draad in plaats van vier;
//  2. de kleine bestanden bewaren, zodat het spel zonder internet start;
//  3. een nieuwe versie klaarzetten, helemaal. Pas bij het openen van het spel gaat hij in (waker.js), nooit midden in een verhaal.
// gereedschap/spel/pagina.sh vult de lijsten in. Het model van het oor bewaart het oor zelf.
const KLEIN = {"Knopletter.ttf": "8019a6e3198a", "Leesletter.ttf": "e554147252aa", "bestanden.js": "bd8be6283638", "brug.js": "8f2056d0cb98", "icoon-192.png": "17246ebc7920", "icoon-512.png": "949966fbbef1", "index.audio.position.worklet.js": "be33985bc716", "index.audio.worklet.js": "5b476a9c9ce6", "index.html": "fc32ab6e4aaa", "index.js": "9a877f4a2f7f", "manifest.json": "2f1208ed30c3", "toestel.js": "454d674087b9", "waker.js": "8a4d3cf1fe8b"};
const GROOT = {"index.wasm": "8aaa40f5e568", "index.pck": "260e656fea7c"};
const KAS = 'tenzij-bestanden';                                         // eigen naam: de andere spellen van Vlot staan op hetzelfde adres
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
