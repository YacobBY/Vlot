# SPDX-License-Identifier: GPL-3.0-or-later
"""Bouwstenen die klank.py (Leesspel) nog niet had: iets dat resoneert, papier, water met bellen, gefluister, en iemand die ver weg staat."""
from klank import *
from effecten import klank, rij, leg, bel_, hout_, tikje, druppel_, koper

def reson(x, delen):
    """Iets hards dat meetrilt met wat je erin stopt (schuren, tikken, schrapen): delen = [(Hz, sterkte, naklank in s), ...]"""
    uit = np.zeros(len(x))
    for f, a, q in delen:
        R = 10 ** (-3 / (q * HZ)); w = 2 * np.pi * f / HZ
        uit += a * signal.lfilter([(1 - R) * np.sqrt(1 - 2 * R * np.cos(2 * w) + R * R)], [1, -2 * R * np.cos(w), R * R], x)
    return uit

def knetter(d, r, per_s, macht=2.5):
    """Losse tikjes, per_s: getal of kromme. De meeste zijn klein, een enkele is groot: zo klinkt papier."""
    n = n_(d); return (r.random(n) < np.broadcast_to(per_s, n) / HZ) * r.choice([-1.0, 1.0], n) * (0.04 + r.random(n) ** macht)

def papier_(d, r, per_s, laag=900, hoog=6500, diep=0.25):
    """Papier dat beweegt: knetters met een kort staartje, en een beetje lijf van het vel zelf."""
    k = knetter(d, r, per_s)
    fijn = filter_(signal.lfilter([1], [1, -0.72], k), 'band', [laag, hoog], 1); vel = reson(k, [(310, 1, 0.02), (560, 0.8, 0.015), (980, 0.6, 0.01)])
    return fijn / (np.std(fijn) + 1e-9) * 0.2 + diep * vel / (np.std(vel) + 1e-9) * 0.2

def hak(d, r, hz, scherp=2.0):
    """Een sterkte die onregelmatig hapert, rond `hz` keer per seconde: schuren, scheuren, stroef draaien."""
    k = int(d * hz) + 3; t = np.cumsum(r.uniform(0.4, 1.6, k)); t = (t - t[0]) / (t[-1] - t[0]); return np.interp(np.linspace(0, 1, n_(d)), t, r.random(k) ** scherp)

def bellen(d, r, per_s, laag=450, hoog=2600, lang=1.0, stijg=0.12):
    """Water dat kabbelt: elk belletje is een toontje dat vlug uitsterft en een beetje klimt; kleine bellen zijn hoog en kort."""
    uit = np.zeros(n_(d) + n_(0.4)); t = r.exponential(1 / np.max(per_s)); top = np.max(per_s); kr = np.broadcast_to(per_s, n_(d))
    while t < d:
        if r.random() < kr[min(n_(d) - 1, int(t * HZ))] / top:
            f = laag * (hoog / laag) ** (r.random() ** 1.35); q = lang * 26.0 / f + 0.008; e = min(0.35, q * 2.2); m = n_(e); u = np.arange(m) / HZ
            g = f * (1 + stijg * u / q * r.random()); s = np.sin(2 * np.pi * np.cumsum(g) / HZ) * np.exp(-3.2 * u / q) * np.minimum(1, u / 0.0012)
            leg(uit, s, t, (0.12 + r.random() ** 3) * (laag / f) ** 0.45)
        t += r.exponential(1 / top)
    return uit[:n_(d)]

def dicht(r, d, laag, hoog, aantal=30, lang=0.05, doffer=0.5, klik=0.7, kleur=0.0):
    """Een tik op iets echts: tientallen trillingen door elkaar, dus zonder toonhoogte. Drie zuivere tonen klinken als muziek, dit klinkt als een ding.
    lang: naklank van het laagste (s tot -60 dB); doffer: hoeveel vlugger het hoog uitsterft; kleur: dB per octaaf."""
    t = np.arange(n_(d)) / HZ; uit = np.zeros(len(t))
    for i in range(aantal):
        h = laag * (hoog / laag) ** ((i + r.random()) / aantal); q = lang * (laag / h) ** doffer * r.uniform(0.55, 1.5); uit += r.normal() * 2 ** (kleur * np.log2(h / laag) / 6.02) * np.sin(2 * np.pi * h * t + r.uniform(0, 6.28)) * 10 ** (-3 * t / q)
    uit = uit / np.sqrt(aantal) + klik * 2.2 * ruis(d, r, laag * 1.5, min(15000, hoog * 1.4)) * np.exp(-t / 0.0022)
    return uit * omhul(d, 0.0003, 1e9)

def dreun(r, d=0.12, laag=60, hoog=320, lang=0.06):
    """Het zware deel van een bons: geen toon, wel een klap in je buik."""
    t = np.arange(n_(d)) / HZ; return ruis(d, r, laag, hoog, -2) * 3 * np.exp(-t / lang * 2.2) * np.minimum(1, t / 0.0025)

def kamertje(x, nat=0.3, lang=0.32):
    """De eerste kaatsingen van een gewone kamer: dan staat een ding ergens, in plaats van in je hoofd."""
    y = np.concatenate([x, np.zeros(n_(lang * 0.7))]); z = filter_(x, 'low', 4200, 1)
    for t0, s in ((0.0061, 0.34), (0.0107, 0.27), (0.0169, 0.22), (0.0243, 0.15), (0.0331, 0.11)): leg(y, z, t0, s)
    return galm(y, nat, lang, 3200, 0)

KLINKERS = [(820, 1250, 2700), (560, 1850, 2600), (330, 2200, 2950), (480, 880, 2500), (350, 760, 2400), (440, 1500, 2450), (640, 1150, 2550)]
def fluister_(r, lettergrepen, maat=1.0, tempo=4.4, op=False):
    """Gefluister: geen stem, alleen lucht langs een mond die van vorm verandert, met veel s, t, k en f ertussen. Alles is toevallig: er staat geen woord in.
    maat: hoe klein het dier is (1,3 = klein, 0,85 = groot). op: het eindigt als een vraag."""
    stuk = []; zacht = np.linspace(1, 0.78, lettergrepen)
    for i in range(lettergrepen):
        c = r.choice(['s', 'sj', 'f', 'h', 't', 'k', 'p', 'l'], p=[0.2, 0.09, 0.1, 0.1, 0.17, 0.14, 0.08, 0.12]); kl = KLINKERS[int(r.integers(0, 7))]; lang = r.uniform(0.75, 1.3) * (1.4 if i == lettergrepen - 1 else 1)
        if c in ('s', 'sj', 'f', 'h'): stuk.append((r.uniform(0.07, 0.12), c, {'s': 1.0, 'sj': 0.95, 'f': 0.5, 'h': 0.4}[c] * zacht[i], kl))
        elif c == 'l': stuk.append((r.uniform(0.04, 0.07), 'klinker', 0.28 * zacht[i], kl))
        else: stuk += [(r.uniform(0.035, 0.055), 'stil', 0, kl), (0.024, c, {'t': 1.1, 'k': 0.95, 'p': 0.6}[c] * zacht[i], kl)]
        stuk.append((r.uniform(0.5, 0.72) / tempo * lang, 'klinker', r.uniform(0.5, 0.78) * zacht[i] * (1.15 if op and i == lettergrepen - 1 else 1), kl))
        if r.random() < 0.28: stuk.append((r.uniform(0.06, 0.11), 's', 0.75 * zacht[i], kl))
    d = sum(q[0] for q in stuk) + 0.06; N, H = 512, 128; n = n_(d); S = {k: np.zeros(n) for k in ('klinker', 's', 'sj', 'f', 'h', 't', 'k', 'p')}; F = np.zeros((3, n)); t = 0.02
    for l, k, v, kl in stuk:
        a, b = n_(t), min(n, n_(t + l)); F[:, a:] = np.array(kl)[:, None]
        if k in S: S[k][a:b] = v
        t += l
    F[:, :n_(0.02)] = np.array(stuk[0][3])[:, None]; F = uniform_filter1d(F, n_(0.05), axis=1) * maat * (1 + (0.12 * np.linspace(0, 1, n) ** 3 if op else 0)); S = {k: uniform_filter1d(v, n_(0.006 if k in 'tkp' else 0.016)) for k, v in S.items()}
    f = np.maximum(np.fft.rfftfreq(N, 1 / HZ), 1); lf = np.log2(f); w = np.hanning(N); x = r.normal(size=n + 2 * N); uit = np.zeros(n + 2 * N); bult = lambda h, b: np.exp(-0.5 * ((lf - np.log2(h)) / b) ** 2)
    VORM = {'s': bult(6400 * maat ** 0.3, 0.38), 'sj': bult(3400 * maat ** 0.3, 0.45), 'f': 0.55 * bult(4200, 1.3), 'h': 0.5 * bult(1900, 1.1), 't': bult(4600, 0.7), 'k': bult(2100 * maat, 0.5), 'p': 0.8 * bult(1100, 0.9)}
    for i in range(0, n + N, H):
        c = min(n - 1, max(0, i - N // 2)); s = S['klinker'][c] * (0.32 / (1 + ((f - F[0, c]) / 260) ** 2) + 1.0 / (1 + ((f - F[1, c]) / 230) ** 2) + 0.85 / (1 + ((f - F[2, c]) / 320) ** 2) + 0.5 / (1 + ((f - 3850 * maat ** 0.5) / 520) ** 2) + 0.06)
        for k, v in VORM.items(): s = s + S[k][c] * v
        uit[i:i + N] += w * np.fft.irfft(np.fft.rfft(x[i:i + N] * w) * s, N)
    y = uit[N:N + n]; return filter_(y / (np.std(y) + 1e-9) * 0.15, 'high', 350) * bol(d, 0.02, 0.06)

def verweg(x, hoever, lang=1.2):
    """Iemand die verder weg staat: zachter, doffer, en met meer kamer eromheen. hoever: 0 = aan je oor, 1 = achter in een hal."""
    return galm(filter_(x, 'low', 9000 * 0.16 ** hoever + 300, 1), 0.08 + 1.1 * hoever, lang, 3200 - 1400 * hoever) * (1 - 0.55 * hoever)

def veer(d, hz, zwaai, hoevaak, lang=1.0):
    """Een veer die natrilt."""
    t = np.arange(n_(d)) / HZ; return toon(hz * (1 + zwaai * np.exp(-3.5 * t / d) * np.sin(2 * np.pi * hoevaak * t)), (1, 0.55, 0.3, 0.18, 0.1)) * omhul(d, 0.003, d * lang)

def trager(x, keer):
    """Hetzelfde geluid, zo vaak langzamer en dus lager."""
    m = int(len(x) * keer); return np.interp(np.arange(m) / keer, np.arange(len(x)), x)
