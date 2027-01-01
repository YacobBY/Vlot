#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De woorden en geluidjes van de spelletjes van Hup, zonder internet en zonder videokaart (numpy en ffmpeg):
  python3 gereedschap/kunst/spelletjes/geluid.py
Een woord met een opname in Los is die opname. De rest is geplakt uit de losse klanken van Los (door de eigenaar gekozen), tot er een echte opname is: zet hem in spel/stem/brokken.json
en draai `stemmen/neem.sh hup ""`; wat ingesproken is staat in spel/stem/echt.json, en daar blijft dit programma af.
Uit: spel/spelletjes/stem/woord, stem/stuk, geluid/, en woorden.json (stukken, en wat geplakt is).
Het plakken is naar gereedschap/stem/klank.py; erbij kwam dat elke klinkende klank op dezelfde toonhoogte gezet wordt."""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
os.environ.setdefault("OMP_NUM_THREADS", "1"); os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np
POT, BEZIG = ThreadPoolExecutor(6), []
SR = 44100
HIER = os.path.dirname(os.path.abspath(__file__)); HUP = os.path.abspath(HIER + "/../../.."); DOEL = HUP + "/spel/spelletjes"
LOS = os.path.realpath(HUP + "/../los") + "/spel/stem"
INGESPROKEN = set(json.load(open(HUP + "/spel/stem/echt.json")))      # door stemmen/neem.sh hup: daar blijft dit programma af
ECHT = {p.split("/")[-1] for p in INGESPROKEN if p.startswith("spelletjes/stem/woord/")}
# Het aftelversje, een stukje per klop (spelletjes/aftellen): "Een voor Krul en een voor Haas, / een voor Geit, die lust wel kaas. / Een voor Eend, en wat een pech: / hup, hup, hup, en jij bent weg!"
VERS = ["ee n v oo r", "k r u l e n", "ee n v oo r", "h aa s", "ee n v oo r", "h ij t d j", "l u s t w e l", "k aa s", "ee n v oo r", "ee n t e n", "w a t u n", "p e h", "h u p", "h u p", "h u p", "e n j ij b e n t", "w e h"]
# Wat er (nog) niet als losse klank is, neemt een buur: f = v, ie = j, ui = u + j, g = h, een stomme e = u.
WOORDEN = {
    "kat": ["k a t"], "koek": ["k oe k"], "kaas": ["k aa s"], "banaan": ["b a", "n aa n"], "tomaat": ["t oo", "m aa t"], "wortel": ["w o r", "t u l"], "pannenkoek": ["p a", "n u", "k oe k"],
    "olifant": ["oo", "l j", "v a n t"], "ananas": ["a", "n a", "n a s"], "limonade": ["l i", "m oo", "n aa", "d u"],
    "sok": ["s o k"], "rok": ["r o k"], "klok": ["k l o k"], "blok": ["b l o k"], "stok": ["s t o k"],
    "boot": ["b oo t"], "noot": ["n oo t"], "brood": ["b r oo t"], "poot": ["p oo t"],
    "maan": ["m aa n"], "haan": ["h aa n"], "kraan": ["k r aa n"],
    "boek": ["b oe k"], "broek": ["b r oe k"], "doek": ["d oe k"],
    "tak": ["t a k"], "zak": ["z a k"], "bak": ["b a k"], "slak": ["s l a k"],
    "jas": ["j a s"], "tas": ["t a s"], "das": ["d a s"],
    "want": ["w a n t"], "tand": ["t a n t"], "krant": ["k r a n t"],
    "taart": ["t aa r t"], "kaart": ["k aa r t"], "staart": ["s t aa r t"], "baard": ["b aa r t"],
    "muts": ["m u t s"], "mat": ["m a t"], "muis": ["m u j s"], "melk": ["m e l k"],
    "soep": ["s oe p"], "ster": ["s t e r"], "slee": ["s l ee"],
    "zon": ["z o n"], "zeep": ["z ee p"], "zaag": ["z aa h"], "zeef": ["z ee v"],
    "roos": ["r oo s"], "raket": ["r a", "k e t"], "raam": ["r aa m"],
    "vis": ["v i s"], "vos": ["v o s"], "veer": ["v ee r"], "vork": ["v o r k"],
    "bal": ["b a l"], "appel": ["a", "p u l"], "hoed": ["h oe t"], "bloem": ["b l oe m"], "kroon": ["k r oo n"],
    "hup": ["h u p"], "krul": ["k r u l"], "eend": ["ee n t"], "geit": ["h ij t"], "haas": ["h aa s"],
}

def lees(pad):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", pad, "-f", "f32le", "-ac", "1", "-ar", str(SR), "-"], capture_output=True, check=True).stdout
    return np.frombuffer(r, "f4").astype("f8").copy()
def schrijf(x, pad, db=-3.0, even=False):
    """even: net zo hard als de andere woorden (gemeten waar er echt geluid is), met de toppen zacht afgerond; anders telt alleen de hoogste top."""
    x = x / max(1e-6, np.abs(x).max()); os.makedirs(os.path.dirname(pad), exist_ok=True)
    if even:
        e = om(x, 20); x = x * 0.19 / max(1e-4, np.sqrt(np.mean(x[e > 0.12 * e.max()] ** 2))); x = np.where(np.abs(x) > 0.6, np.sign(x) * (0.6 + 0.32 * np.tanh((np.abs(x) - 0.6) / 0.32)), x)
    else: x = x * 10 ** (db / 20)
    BEZIG.append(POT.submit(_naar_ogg, x, pad))
def _naar_ogg(x, pad):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ac", "1", "-ar", str(SR), "-i", "-", "-c:a", "libvorbis", "-q:a", "4", pad], input=np.clip(x, -1, 1).astype("f4").tobytes(), check=True)
ms = lambda t: int(SR * t / 1000)
def om(x, m=4):
    n = max(1, ms(m)); c = np.cumsum(np.concatenate([np.zeros(n // 2 + 1), x * x, np.zeros(n - n // 2)])); return np.sqrt(np.maximum(0, (c[n:] - c[:-n])[:len(x)]) / n)
def rand(x, op=3, neer=12):
    x = x.copy(); a, b = min(len(x), ms(op)), min(len(x), ms(neer))
    if a: x[:a] *= np.linspace(0, 1, a)
    if b: x[-b:] *= np.cos(np.linspace(0, np.pi / 2, b))
    return x
def knip(x, db=-38, voor=4, na=12, staart=None):
    """staart: een lagere drempel voor het eind, zodat een zachte laatste klank (de t van kat) er niet af valt."""
    e = om(x); w = np.where(e > e.max() * 10 ** (db / 20))[0]; z = np.where(e > e.max() * 10 ** ((staart if staart is not None else db) / 20))[0]
    return rand(x[max(0, w[0] - ms(voor)):min(len(x), z[-1] + ms(na))], 2, 12)
def toon(x):
    """De toonhoogte in het luidste stuk, in Hz (0 = geen)."""
    m = int(np.argmax(om(x, 30))); y = x[max(0, m - ms(25)):m + ms(25)]; y = y - y.mean()
    if len(y) < ms(20): return 0.0
    z = np.fft.rfft(y, 2 * len(y)); c = np.fft.irfft(z * np.conj(z))[:len(y)]; a, b = int(SR / 420), min(len(c) - 1, int(SR / 110)); i = a + int(np.argmax(c[a:b]))
    return SR / i if c[i] > 0.45 * c[0] else 0.0
def rek(x, f):
    """f keer zo hoog (en zo kort)."""
    n = max(8, int(len(x) / f)); return np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x)

KLANK = {k[:-4]: knip(lees(f"{LOS}/klank/{k}")) for k in sorted(os.listdir(LOS + "/klank")) if k.endswith(".ogg")}
PLOF, KLINKER = {"p", "t", "k", "b", "d"}, {"a", "e", "i", "o", "u", "aa", "ee", "oo", "oe", "ij"}
TOON = {k: toon(x) for k, x in KLANK.items()}
MIDDEN = float(np.median([TOON[k] for k in KLINKER if TOON[k] > 0]))
LANG = {"s": 140, "z": 115, "m": 105, "n": 105, "l": 85, "r": 80, "v": 100, "w": 75, "h": 70, "j": 95, "oe": 165, "oo": 200, "ee": 200, "aa": 220, "ij": 205, "e": 130, "a": 135, "o": 130, "i": 120, "u": 115}
LUID = {"s": .30, "p": .62, "t": .5, "k": .55, "b": .8, "d": .75, "m": .7, "n": .7, "z": .42, "v": .42, "h": .4, "l": .8, "r": .7, "w": .7, "j": .7}

def stuk(k, laatste, na_klinker, zweef):
    x = KLANK[k]; x = x / np.abs(x).max() * LUID.get(k, 1.0)
    if TOON[k] > 0 and k not in ("p", "t", "k", "s"): x = rek(x, np.clip(MIDDEN * zweef / TOON[k], 0.72, 1.4))
    if k in PLOF: return rand(x[:ms(135 if laatste else 85)], 1, 25)
    n = ms(LANG.get(k, 110) * (1.4 if laatste and k in KLINKER else 1.25 if laatste else 1.0))
    if k == "s" and laatste: n = ms(210)
    van = ms(18) if k in KLINKER and len(x) > n + ms(60) else 0      # midden in een woord heeft een klinker geen eigen begin
    return rand(x[van:van + n], 8, 34 if laatste else 22)
def plak(klanken, begin=0, totaal=None):
    """De klanken over elkaar geschoven; de toon zakt een beetje naar het eind, zoals bij praten."""
    uit, totaal = np.zeros(0), totaal or len(klanken)
    for i, k in enumerate(klanken):
        x = stuk(k, i == len(klanken) - 1, i > 0 and klanken[i - 1] in KLINKER, 1.05 - 0.14 * (begin + i) / max(1, totaal - 1))
        if k in PLOF and i > 0: uit = np.concatenate([uit, np.zeros(ms(44))])
        over = 0 if k in PLOF or i == 0 or klanken[i - 1] in PLOF else min(ms(30), len(uit), len(x))
        y = np.zeros(len(uit) + len(x) - over); y[:len(uit)] += uit; y[len(uit) - over:] += x; uit = y
    return uit

# ------------------------------------------------------------------ geluidjes
def t_(d): return np.arange(int(SR * d)) / SR
def klop():
    """Een klop op een slakkenhuis: een houten, holle tik met een toon erin, om hoger en lager te spelen."""
    t = t_(0.42); f = 392.0
    x = np.sin(2 * np.pi * f * t) * np.exp(-t * 13) + 0.45 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 38) + 0.22 * np.sin(2 * np.pi * f * 9.2 * t) * np.exp(-t * 90)
    r = np.random.default_rng(3).normal(size=len(t)) * np.exp(-t * 260) * 0.5
    return rand(x + r, 1, 40)
def klinker(f0, formant, n, ruw=0.0, zaad=1):
    """Een stemmetje: een zaagtand door een paar bandfilters."""
    from scipy import signal
    p = np.cumsum(f0) / SR; g = 2 * (p % 1) - 1 + ruw * np.random.default_rng(zaad).normal(size=n); uit = np.zeros(n)
    for f, b, a in formant:
        sos = signal.butter(2, [max(40, f - b), f + b], "band", fs=SR, output="sos"); uit += a * signal.sosfilt(sos, g)
    return uit
def mee():
    n = int(SR * 0.95); t = np.arange(n) / SR
    f0 = np.interp(t, [0, 0.12, 0.6, 0.95], [250, 345, 325, 260]) * (1 + 0.035 * np.sin(2 * np.pi * 11.5 * t) * np.clip(t / 0.2, 0, 1))
    x = klinker(f0, [(720, 130, 1.0), (1750, 210, 0.8), (2700, 260, 0.35)], n, 0.12)
    trilt = 0.66 + 0.34 * np.sin(2 * np.pi * 11.5 * t)
    return rand(x * np.where(t < 0.16, 1, trilt) * np.interp(t, [0, 0.05, 0.7, 0.95], [0, 1, 0.85, 0]), 6, 60)
def boertje():
    n = int(SR * 0.42); t = np.arange(n) / SR; r = np.random.default_rng(5)
    f0 = np.interp(t, [0, 0.1, 0.42], [88, 112, 74]) * (1 + 0.12 * np.interp(t, np.linspace(0, 0.42, 40), r.normal(size=40)))
    x = klinker(f0, [(420, 110, 1.0), (980, 190, 0.5)], n, 0.35, 7)
    return rand(x * np.interp(t, [0, 0.03, 0.3, 0.42], [0, 1, 0.8, 0]), 4, 40)
def ratel():
    """Haas praat te vlug: 'kheb een sok voor je', anderhalf keer zo vlug en hoger."""
    x = np.concatenate([plak("i k h e b u n s o k".split()), plak("v oo r j u".split())]); return rand(rek(x, 1.75), 2, 15)
def moe():
    n = int(SR * 1.15); t = np.arange(n) / SR
    f0 = np.interp(t, [0, 0.25, 0.8, 1.15], [118, 150, 138, 104]); x = klinker(f0, [(330, 90, 1.0), (760, 140, 0.45)], n, 0.06, 9)
    return rand(x * np.interp(t, [0, 0.12, 0.85, 1.15], [0, 1, 0.9, 0]), 10, 90)
def zucht_put():
    """Iets valt in de put: een lage, natte klok."""
    t = t_(0.9); x = np.sin(2 * np.pi * np.cumsum(np.interp(t, [0, 0.9], [150, 92])) / SR) * np.exp(-t * 4.4); return rand(x, 4, 120)

def vers():
    for i, k in enumerate(VERS):
        if i >= 12 and f"spelletjes/stem/vers/aftel_{i + 1}" not in INGESPROKEN: schrijf(plak(k.split(), i % 4 * 2, 12), f"{DOEL}/stem/vers/aftel_{i + 1}.ogg", even=True)      # een ronde is alleen het eind van het versje
    print("aftelversje:", len(VERS), "kloppen")

if __name__ == "__main__":
    vers()
    if "vers" in sys.argv: [b.result() for b in BEZIG]; sys.exit()
    wat = {}
    for w, stukken in WOORDEN.items():
        k = [s.split() for s in stukken]; alles = [q for s in k for q in s]; los = f"{LOS}/woord/{w}.ogg"; echt = os.path.exists(los)
        wat[w] = {"stukken": len(k), "klanken": alles} | ({} if echt or w in ECHT else {"geplakt": True})
        if w in ECHT:
            if len(k) == 1: schrijf(knip(lees(f"{DOEL}/stem/woord/{w}.ogg"), -42, staart=-58, na=25), f"{DOEL}/stem/stuk/{w}_1.ogg", even=True)
            continue
        x = knip(lees(los), -42, staart=-58, na=25) if echt else plak(alles); schrijf(x, f"{DOEL}/stem/woord/{w}.ogg", even=True)
        i = 0
        for nr, s in enumerate(k):
            if f"spelletjes/stem/stuk/{w}_{nr + 1}" in INGESPROKEN: i += len(s); continue
            schrijf(x if len(k) == 1 else plak(s, i, len(alles)), f"{DOEL}/stem/stuk/{w}_{nr + 1}.ogg", even=True); i += len(s)
    for m in ("m", "s", "z", "r", "v"):                                 # de klank waar Krul op kruipt: lang, en als lus aan elkaar te plakken
        x = KLANK[m]; a, b = int(len(x) * 0.12), int(len(x) * 0.82); y = x[a:b]; v = min(len(y) // 3, ms(110))
        y[:v] = y[:v] * np.linspace(0, 1, v) + y[-v:] * np.linspace(1, 0, v); y = y[:-v]
        doel = 1.4; keer = int(np.ceil(doel * SR / len(y))); schrijf(np.tile(y, max(1, keer)), f"{DOEL}/geluid/lang_{m}.ogg", -5)
        schrijf(x, f"{DOEL}/stem/klank/{m}.ogg")
    for naam, f in {"klop": klop, "mee": mee, "boertje": boertje, "ratel": ratel, "moe": moe, "put": zucht_put}.items(): schrijf(f(), f"{DOEL}/geluid/{naam}.ogg", -4)
    json.dump({"woorden": wat}, open(DOEL + "/woorden.json", "w"), ensure_ascii=False, indent=0)
    [b.result() for b in BEZIG]
    print("toonhoogte van de klanken:", {k: round(v) for k, v in TOON.items()}, "midden", round(MIDDEN)); print(len(wat), "woorden,", sum("geplakt" in w for w in wat.values()), "geplakt")
