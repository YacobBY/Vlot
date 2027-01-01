# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat de plekken in kast/plekken/ noemen en wat er in Leesspel (effecten.py) en extra.py nog niet was. Alles is uitgerekend."""
from bouwsteen import *
import effecten, extra, muziek          # extra: tien geluidjes; muziek: de korte deuntjes (vondst, gelukt) en de instrumenten
from kunstjes import rad, gong, slag, raderwerk

def ook(naam, echt, uitleg):
    """Een andere naam voor een recept dat er al is."""
    soort, _, keer, f = effecten.LIJST[echt]; effecten.LIJST[naam] = (soort, uitleg, keer, f)
ook("haan_kraait", "kukeleku", "de windhaan kraait"); ook("eend_kwak", "kwak", "een eend kwaakt"); ook("wind", "windvlaag", "een windvlaag"); ook("trippel", "hoeven", "getrippel van pootjes"); ook("glinster", "ster", "het glinstert")

@klank("klapper", "grap", "een kunstgebit klappert uit zichzelf")
def _(r): return rij(0.66, *[(dicht(r, 0.06, 800 * h, 8000, 26, 0.03, 0.4, 1.0) + rij(0.06, (hout_(560 * h, 0.05, r), 0, 0.45)), 0.092 * i + r.uniform(0, 0.008), 0.7 + 0.3 * (i % 2)) for i, h in enumerate((1, 0.9, 1.05, 0.92, 1, 0.9))])
@klank("wekker", "ding", "een wekker loopt af, en hopt van het plankje")
def _(r):
    x = np.zeros(n_(1.5)); a, b = gong(1174.7, 0.4), gong(1480, 0.4)
    for i in range(18): leg(x, a if i % 2 else b, 0.044 * i, r.uniform(0.7, 1)); leg(x, rad(880, r), 0.044 * i, 0.25)
    for i, t in enumerate((0.95, 1.08, 1.19)): leg(x, hout_(480, 0.08, r), t, 0.5 * 0.7 ** i)
    return x
@klank("toet", "ding", "de toeter van de pont: kort en vriendelijk")
def _(r): d = 0.42; f = glij(d, (0, 210), (0.12, 233), (0.85, 233), (1, 218)); return galm(koper(f, d, 0.05) + 0.7 * koper(f * 1.335, d, 0.05), 0.14, 0.7)
@klank("misthoorn", "ding", "de misthoorn van de vuurtoren: laag, lang en ver")
def _(r):
    d = 1.9; f = glij(d, (0, 104), (0.08, 116), (0.7, 116), (0.78, 98), (1, 92)); x = filter_(toon(f, [0.9, 1, 0.8, 0.7, 0.5, 0.4, 0.3, 0.22, 0.16, 0.1]), 'low', 950, 1) * lijn(d, (0, 0), (0.1, 1), (0.9, 0.9), (1, 0)) + 0.1 * ruis(d, r, 200, 1200) * bol(d)
    return galm(x, 0.5, 1.8, 1500, 1.2)
@klank("duif", "dier", "een duif koert, en klappert een eindje verder")
def _(r):
    x = np.zeros(n_(1.5)); t = 0.0
    for d, a, b, s in ((0.2, 400, 430, 0.7), (0.34, 455, 400, 1.0), (0.24, 410, 375, 0.75)):
        f = glij(d, a, b) * (1 + 0.035 * np.sin(2 * np.pi * 27 * np.arange(n_(d)) / HZ)); leg(x, toon(f, (1, 0.2, 0.06)) * bol(d, 0.2, 0.35) * (0.75 + 0.25 * np.sin(2 * np.pi * 27 * np.arange(n_(d)) / HZ)), t, s); leg(x, ruisglij(d, r, f * 2, 0.4) * bol(d, 0.3, 0.4), t, 0.12); t += d + 0.03
    for i in range(6): leg(x, ruis(0.06, r, 250, 2600, -2) * bol(0.06, 0.4, 0.5), t + 0.06 + 0.075 * i, 0.55 - 0.06 * i)
    return x
@klank("klap", "ding", "een dik boekje klapt dicht")
def _(r): return kamertje(rij(0.42, (ruisglij(0.13, r, glij(0.13, 900, 2400), 0.7) * bol(0.13, 0.7, 0.15), 0, 0.5), (dicht(r, 0.14, 160, 5200, 44, 0.07, 0.6, 1.6), 0.13, 1.0), (dreun(r, 0.1, 70, 360, 0.035), 0.13, 1.1), (ruis(0.18, r, 300, 2400, -3) * omhul(0.18, 0.01, 0.18), 0.14, 0.35)), 0.25, 0.3)
@klank("pers", "ding", "de drukpers in de redactie draait een paar slagen")
def _(r):
    x = np.zeros(n_(2.5)); t = 0.05; d = 2.1; leg(x, raderwerk(r, d, lijn(d, (0, 0.2), (0.15, 0.8), (0.8, 0.7), (1, 0))), 0, 0.55); leg(x, dicht(r, 0.12, 350, 5500, 30, 0.07), 0, 0.7)
    for w in (0.46, 0.42, 0.46, 0.6): leg(x, slag(r, r.uniform(0.85, 1)), t, 0.75); t += w
    return kamertje(x, 0.2, 0.4)
@klank("zoem", "ding", "een lantaarn hapert: zzt, uit, zzt, aan")
def _(r):
    def z(d): t = np.arange(n_(d)) / HZ; return filter_(toon(np.full(n_(d), 100.0), [1 / k ** 0.55 for k in range(1, 26)]), 'band', [300, 2000], 1) * (0.55 + 0.45 * hak(d, r, 45, 0.7)) * bol(d, 0.06, 0.1)
    return rij(1.35, *[(z(d), t, s) for t, d, s in ((0, 0.11, 0.8), (0.19, 0.16, 1.0), (0.43, 0.06, 0.7), (0.72, 0.52, 0.55))], *[(rad(1900, r), t, 0.3) for t in (0, 0.19, 0.43, 0.72)])
@klank("oehoe", "dier", "de uil op het dak: oe-hoe")
def _(r):
    f = lambda d, *h: toon(glij(d, *h), (1, 0.16, 0.06)) * bol(d, 0.2, 0.45)
    return galm(rij(1.35, (f(0.26, 360, 385, 372), 0, 0.8), (ruisglij(0.1, r, glij(0.1, 800, 600), 0.5) * bol(0.1), 0.36, 0.12), (f(0.7, (0, 350), (0.25, 402), (1, 340)), 0.42, 1.0)), 0.18, 0.8)
ook("blaat", "bee", "een schaap blaat"); ook("blub", "bubbel", "blub: belletjes in het water")
@klank("juich", "dier", "een paar dieren juichen door elkaar")
def _(r):
    x = np.zeros(n_(1.5))
    for i in range(7): d = r.uniform(0.5, 0.95); h = r.uniform(300, 620); leg(x, stem(glij(d, (0, h * 0.85), (0.3, h * 1.25), (1, h * r.uniform(0.9, 1.15))), [(0, (500, 1300, 2600)), (0.3, (820, 1450, 2700)), (1, (600, 1700, 2700))], tril=0.01, schor=0.25, r=r, val=-7) * bol(d, 0.15, 0.4), r.uniform(0, 0.4), r.uniform(0.4, 0.8))
    return galm(x, 0.25, 0.8)
@klank("kist", "ding", "het deksel van een houten kist gaat krakend open")
def _(r):
    from lagen import trage_krak
    return kamertje(rij(1.1, (dicht(r, 0.08, 500, 5000, 26, 0.04), 0, 0.6), (trage_krak(r), 0.08, 1.1), (trage_krak(r), 0.38, 0.9), (dicht(r, 0.3, 150, 3200, 40, 0.18), 0.86, 0.8), (dreun(r, 0.14, 70, 320, 0.05), 0.86, 0.8)), 0.25, 0.35)
@klank("klonk", "ding", "iets van ijzer stoot tegen iets anders: klonk")
def _(r): return kamertje(rij(0.9, (dicht(r, 0.8, 190, 4200, 40, 0.55, 0.45, 0.8), 0, 1.0), (staven(0.8, [(311, 0.5, 0.7), (733, 0.35, 0.45)]), 0, 0.5), (dreun(r, 0.1, 80, 350, 0.035), 0, 0.8)), 0.2, 0.4)
@klank("klots", "natuur", "een golfje klotst tegen hout", keer=2)
def _(r): return rij(0.75, (ruisglij(0.55, r, glij(0.55, 380, r.uniform(800, 1050), 430), 0.6) * bol(0.55, 0.3, 0.6), 0, 1.0), (bellen(0.5, r, 60, 320, 1200, 1.3), 0.08, 1.0), (dreun(r, 0.14, 90, 420, 0.05), 0.05, 0.8))
@klank("stap", "stap", "een voetstap", keer=2)
def _(r): return rij(0.22, (dicht(r, 0.1, 240, 3600, 26, 0.05, 0.6, 0.8), 0, 0.8), (dreun(r, 0.08, 90, 380, 0.03), 0, 0.8), (dicht(r, 0.06, 400, 4200, 18, 0.025), 0.085, 0.35))
@klank("wapper", "ding", "de was wappert aan de lijn: wup, wup")
def _(r):
    x = np.zeros(n_(1.1)); t = 0.0
    for i in range(6): d = r.uniform(0.11, 0.17); leg(x, ruis(d, r, 130, 2600, -2) * bol(d, 0.35, 0.5), t, r.uniform(0.5, 1)); leg(x, papier_(0.04, r, 300, 800, 4000) * omhul(0.04, 0.002), t + d * 0.6, 0.25); t += r.uniform(0.13, 0.21)
    return x
@klank("zand", "natuur", "zand loopt door een zandloper")
def _(r): d = 1.5; x = filter_(knetter(d, r, lijn(d, (0, 900), (0.15, 3200), (0.8, 2600), (1, 300)), 1.2), 'band', [2200, 9000], 1); return (x / np.std(x) * 0.16 + 0.12 * ruis(d, r, 1500, 7000)) * bol(d, 0.12, 0.3)
@klank("trein", "ding", "een trein over de wissels: kedeng, kedeng", keer=1)
def _(r):
    d = 2.3; x = 0.7 * ruis(d, r, 140, 1500, -3) * bol(d, 0.15, 0.3)
    for i in range(4):
        for dt, s in ((0, 0.8), (0.085, 1.0), (0.235, 0.5), (0.32, 0.65)): leg(x, dicht(r, 0.16, 230, 3600, 44, 0.09, 0.6, 0.6), 0.08 + 0.53 * i + dt, 0.75 * s); leg(x, dreun(r, 0.12, 70, 360, 0.045), 0.08 + 0.53 * i + dt, 0.6 * s)
    return galm(x, 0.18, 0.6, 2600)
@klank("fluitje", "ding", "een klein houten fluitje: fuut, fuut")
def _(r):
    def f_(d, a, b): return muziek.adem(a, d, 1.0, r, (1, 0.12, 0.05), 0.004, 0.2, 0.02)[:n_(d)] * bol(d, 0.08, 0.25) if a == b else toon(glij(d, a, b), (1, 0.12, 0.05)) * bol(d, 0.1, 0.3) + 0.12 * ruisglij(d, r, glij(d, a * 2, b * 2), 0.4) * bol(d, 0.1, 0.3)
    return galm(rij(0.6, (f_(0.17, 880, 1046), 0, 0.8), (f_(0.3, 1174.7, 1174.7), 0.2, 1.0)), 0.14, 0.5)
@klank("klodder", "grap", "een klodder verf of lijm valt: flats")
def _(r): return rij(0.45, (ruis(0.07, r, 250, 3200, -2) * omhul(0.07, 0.003), 0, 1.3), (toon(glij(0.13, 260, 120), (1, 0.35)) * omhul(0.13, 0.004), 0, 0.8), (bellen(0.25, r, 130, 420, 1500, 0.6) * bol(0.25, 0.1, 0.7), 0.05, 1.2), (toon(glij(0.07, 300, 480), (1, 0.15)) * omhul(0.07, 0.005), 0.2, 0.3))
@klank("plak", "ding", "iets plakt vast: smak, en aandrukken")
def _(r): return rij(0.5, (reson(knetter(0.12, r, lijn(0.12, 300, 1500, 300)), [(520, 1, 0.02), (1050, 0.8, 0.014), (1800, 0.4, 0.01)]) * 5 * bol(0.12, 0.4, 0.3), 0, 0.5), (dreun(r, 0.12, 90, 420, 0.04), 0.13, 1.0), (papier_(0.1, r, 300) * omhul(0.1, 0.003), 0.13, 0.5), (dreun(r, 0.1, 100, 480, 0.03), 0.3, 0.6))
@klank("bel_dof", "ding", "een bel wiebelt, en de klepel raakt hem maar half: dj, dj")
def _(r): return galm(rij(0.95, *[(staven(0.5, [(622, 1, 0.3), (1244 * 1.02, 0.6, 0.18), (1866, 0.35, 0.1), (2580, 0.2, 0.07)], 0.003) + rij(0.5, (dicht(r, 0.06, 700, 5000, 20, 0.025), 0, 0.4)), t, s) for t, s in ((0, 0.8), (0.27, 1.0), (0.62, 0.45))]), 0.1, 0.5)
@klank("foehn", "ding", "een föhn blaast: klik, woesj, en weer uit")
def _(r): d = 1.5; g = lijn(d, (0, 0), (0.15, 0.8), (0.3, 1), (0.8, 1), (1, 0)); return kamertje(rij(1.7, (dicht(r, 0.05, 900, 6000, 20, 0.02), 0, 0.5), ((ruis(d, r, 350, 5200, -2) + 0.1 * filter_(toon(glij(d, (0, 140), (0.25, 330), (0.8, 335), (1, 170)), [1 / j for j in range(1, 12)]), 'low', 2400, 1)) * g, 0.04, 1.0), (dicht(r, 0.05, 800, 6000, 20, 0.02), 1.3, 0.4)), 0.14, 0.25)
@klank("pomp", "ding", "de kappersstoel wordt omhoog gepompt: pff, pff, pff")
def _(r):
    x = np.zeros(n_(1.3))
    for i in range(3): leg(x, ruisglij(0.26, r, glij(0.26, 700 + 120 * i, 1500 + 160 * i), 0.7) * bol(0.26, 0.2, 0.5), 0.38 * i, 0.9); leg(x, dicht(r, 0.1, 350, 4200, 30, 0.05), 0.38 * i + 0.25, 0.6); leg(x, toon(glij(0.22, 170 + 25 * i, 215 + 30 * i), (1, 0.5, 0.3)) * bol(0.22, 0.3, 0.3), 0.38 * i + 0.01, 0.16)
    return kamertje(x, 0.18, 0.25)
@klank("donder", "natuur", "het dondert, een eind weg, en het rolt na")
def _(r):
    d = 2.8; x = np.zeros(n_(d)); leg(x, ruis(0.5, r, 160, 2400, -3) * omhul(0.5, 0.02, 0.4), 0, 0.7)
    for i in range(9): l = r.uniform(0.5, 1.1); leg(x, ruis(l, r, 70, 900, -3) * bol(l, 0.25, 0.6), 0.05 + 1.7 * r.beta(1.1, 1.8), r.uniform(0.4, 1))
    return galm(x, 0.5, 1.4, 1500) * 1.0
@klank("regen", "natuur", "een buitje: eerst een paar druppels, dan veel, en weer weg")
def _(r):
    d = 2.2; g = lijn(d, (0, 0.05), (0.25, 0.4), (0.5, 1), (0.8, 0.6), (1, 0)); k = filter_(knetter(d, r, 30 + 900 * g, 2.2), 'band', [900, 6500], 1); x = k / np.std(k) * 0.13 * (0.3 + 0.7 * g) + 0.5 * ruis(d, r, 700, 6500, -2) * g
    for i in range(10): leg(x, druppel_(r.uniform(700, 1700), 0.05), r.uniform(0, 1.9), r.uniform(0.05, 0.2))
    return x

# overgenomen uit Leesspel (gereedschap/geluid/spelletjes.py, GPL-3.0)
@klank("hinnik", "dier", "het paard hinnikt van plezier: hoog, trillend, en dan omlaag")
def _(r):
    d = 0.95; t = np.arange(n_(d)) / HZ
    tril = 1 + 0.075 * np.sin(2 * np.pi * np.cumsum(np.interp(t, [0, 0.12, d], [6, 13, 9])) / HZ) * np.interp(t, [0, 0.12, d], [0.2, 1, 0.8])
    f = glij(d, (0, 620), (0.12, 1080), (0.35, 980), (0.75, 660), (1, 430)) * tril
    roep = stem(f, [(0, (650, 1500, 2600)), (0.4, (800, 1700, 2800)), (1, (520, 1200, 2400))], schor=0.35, r=r, val=-6) * (0.62 + 0.38 * np.sin(2 * np.pi * 11.5 * t)) * bol(d, 0.12, 0.35)
    snuif = ruis(0.22, r, 260, 2600, -3) * bol(0.22, 0.2, 0.6) * (0.6 + 0.4 * np.sin(2 * np.pi * 24 * np.arange(n_(0.22)) / HZ))
    return galm(rij(1.3, (roep, 0), (snuif, 0.98, 0.3)), 0.12, 0.5)
ook("orgel", "draaiorgel", "een flard van een draaiorgel")
@klank("la", "ding", "een houten la schuift open, en wat erin ligt rammelt even")
def _(r):
    d = 0.42; x = rij(0.85, (ruis(d, r, 220, 2400, -2) * (0.45 + 0.55 * hak(d, r, 42, 0.8)) * bol(d, 0.2, 0.15), 0, 0.9), (dicht(r, 0.2, 180, 3600, 44, 0.12), d, 0.9), (dreun(r, 0.1, 80, 380, 0.035), d, 0.7))
    for i in range(9): leg(x, dicht(r, 0.06, 1300, 8000, 16, 0.03, 0.4, 0.7), d + 0.02 + 0.25 * r.beta(1, 2), r.uniform(0.08, 0.28))
    return kamertje(x, 0.2, 0.3)
@klank("sst", "zacht", "sst! iemand vraagt om stilte")
def _(r):
    def s_(d): return (ruisglij(d, r, glij(d, 5200, 6100, 5600), 0.4) + 0.25 * ruisglij(d, r, glij(d, 3200, 3400), 0.5)) * bol(d, 0.12, 0.35)
    return kamertje(rij(1.0, (s_(0.16), 0, 0.7), (s_(0.55), 0.24, 1.0), (dicht(r, 0.02, 2500, 9000, 12, 0.008, 0.3, 1.0), 0.76, 0.25)), 0.14, 0.3)
@klank("ruis", "ding", "een antenne zoekt: gekraak, een flard, en weer gekraak")
def _(r):
    d = 1.5; x = ruis(d, r, 500, 5200, -1) * (0.35 + 0.65 * hak(d, r, 9, 1.2)) * bol(d, 0.08, 0.2)
    for t0, h, l in ((0.35, 620, 0.16), (0.75, 480, 0.3)): leg(x, toon(glij(l, h * 1.5, h, h * 1.2), (1, 0.3)) * bol(l, 0.3, 0.3), t0, 0.16)
    return x
@klank("donder_ver", "ver", "onweer, heel ver weg boven zee")
def _(r): return galm(filter_(effecten.LIJST["donder"][3](r), 'low', 700, 1), 0.8, 1.8, 1000)
@klank("trompet", "ding", "een trompetje: ta-taa")
def _(r):
    def t_(d, h): f = glij(d, (0, h * 0.95), (0.12, h), (1, h * 0.995)) * (1 + 0.006 * np.sin(2 * np.pi * 5.5 * np.arange(n_(d)) / HZ) * np.linspace(0, 1, n_(d))); return filter_(toon(f, [0.7, 1, 0.95, 0.8, 0.65, 0.5, 0.4, 0.3, 0.22, 0.16, 0.1]), 'low', 3200, 1) * bol(d, min(0.4, 0.03 / d), 0.25)
    return galm(rij(0.85, (t_(0.13, 392), 0, 0.8), (t_(0.55, 523.25), 0.17, 1.0)), 0.16, 0.7)
@klank("draai", "ding", "iets draait rond op zijn voet, piept even, en komt tot stilstand")
def _(r):
    d = 1.1; n = n_(d); gang = np.cumsum(glij(d, (0, 9), (0.5, 6), (1, 1.6))) / HZ; x = ruisglij(d, r, glij(d, 1500, 900, 500), 0.6) * (0.55 + 0.45 * np.sin(2 * np.pi * gang)) * bol(d, 0.08, 0.5)
    piep_ = reson(np.diff(np.floor(np.cumsum(glij(d, 130, 90, 60)) / HZ), prepend=0) * r.uniform(0.4, 1, n), [(820, 1, 0.025), (1270, 0.8, 0.02), (2100, 0.5, 0.012)]) * (0.5 + 0.5 * np.sin(2 * np.pi * gang + 1)) ** 3 * bol(d, 0.1, 0.4)
    return kamertje(rij(1.2, (x, 0, 0.8), (piep_ / (np.abs(piep_).max() + 1e-9), 0, 0.3), (dicht(r, 0.08, 400, 4500, 24, 0.035), 1.08, 0.4)), 0.16, 0.25)
@klank("krijt", "zacht", "krijt op een bord: een paar streken, en een puntje")
def _(r):
    x = np.zeros(n_(1.0)); t = 0.0
    for d in (0.17, 0.13, 0.22): h = r.uniform(1500, 2100); leg(x, ruisglij(d, r, glij(d, h, h * 1.5, h * 1.1), 0.5) * (0.5 + 0.5 * hak(d, r, 70, 0.7)) * bol(d, 0.15, 0.25), t, 0.9); leg(x, dicht(r, 0.03, 900, 6000, 14, 0.012), t, 0.5); t += d + r.uniform(0.05, 0.1)
    leg(x, dicht(r, 0.05, 700, 6500, 20, 0.02, 0.4, 1.0), t + 0.05, 0.9); return kamertje(x, 0.14, 0.25)
@klank("wiebel", "grap", "iets wiebelt op zijn plek: wub, wub, wub")
def _(r):
    x = np.zeros(n_(1.1)); t = 0.0
    for i in range(5): leg(x, toon(glij(0.14, 190 + 20 * (i % 2), 250 + 20 * (i % 2), 180), (1, 0.4, 0.2, 0.08)) * bol(0.14, 0.3, 0.5), t, 0.8 ** i); leg(x, dicht(r, 0.05, 350, 3500, 18, 0.025), t + 0.02, 0.35 * 0.8 ** i); t += 0.17 + 0.012 * i
    return x
ook("slijm", "slakkenspoor", "een slak glijdt: nat en langzaam")
@klank("praat_koe", "dier", "de koe zegt iets: moe, en nog wat", keer=2)
def _(r):
    h = r.uniform(112, 132); m = lambda d, *f: stem(glij(d, *f), [(0, (300, 700, 2100)), (0.3, (430, 900, 2250)), (1, (330, 720, 2150))], tril=0.008, hz=4.5, schor=0.25, r=r, val=-6) * bol(d, 0.18, 0.4)
    return galm(rij(1.5, (m(0.85, (0, h), (0.35, h * 1.28), (1, h * 0.92)), 0, 1.0), (m(0.3, h * 1.1, h * 1.2, h * 0.95), 0.95, 0.7)), 0.1, 0.5)
