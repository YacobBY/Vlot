# SPDX-License-Identifier: GPL-3.0-or-later
"""De geluiden die alleen Klopt heeft: papier dat schuift, scheurt en valt, de oude telefoon, de klok. Uitgerekend, met de bouwstenen van Vlot.
   python3 spellen/klopt/gereedschap/geluid/klopt.py        (vanuit leesreeks; schrijft in spellen/klopt/spel/geluid en vult lijst.json aan)"""
import json, os, sys
import numpy as np
HIER = os.path.dirname(os.path.abspath(__file__))
WORTEL = os.path.abspath(os.path.join(HIER, "../../../.."))
sys.path.insert(0, os.path.join(WORTEL, "gereedschap/geluid"))
from klank import *

UIT = os.path.join(HIER, "../../spel/geluid")
LIJST = {}
def klank(naam, soort, keer=1, sterkte=-20.0):
    def zet(f): LIJST[naam] = (f, soort, keer, sterkte); return f
    return zet

def knisper(d, r, dicht, hoog=9000, laag=900):
    """Papier: veel korte tikjes, hoe dichter hoe harder het beweegt (dicht: kromme, tikjes per seconde)."""
    n = n_(d); x = np.zeros(n + 4000); t = 0.0
    while t < d:
        f = dicht[min(n - 1, int(t * HZ))]
        t += r.exponential(1.0 / max(f, 1.0))
        if t >= d: break
        m = int(r.uniform(0.0012, 0.006) * HZ); b = r.uniform(laag, hoog)
        y = r.normal(size=m) * np.exp(-np.linspace(0, 6, m)) * np.sin(2 * np.pi * b * np.arange(m) / HZ + r.uniform(0, 6))
        i = int(t * HZ); x[i:i + m] += y * r.uniform(0.2, 1.0) ** 2
    return x[:n]

@klank("schuif", "ding", keer=3, sterkte=-27.0)
def _(r):
    d = 0.17
    return ruisglij(d, r, glij(d, 2200, 3600 * r.uniform(0.85, 1.15), 2500), 0.7) * bol(d, 0.35, 0.5) * 0.8 + knisper(d, r, lijn(d, 120, 260, 60)) * bol(d, 0.2, 0.4) * 0.7

@klank("vel_over", "ding", sterkte=-20.0)
def _(r):
    d = 1.15
    return ruisglij(d, r, glij(d, 900, 2600, 3800, 1700), 0.8) * bol(d, 0.35, 0.35) + knisper(d, r, lijn(d, 60, 420, 520, 180)) * bol(d, 0.2, 0.25) * 1.1 + leg_(ruis(0.12, r, 120, 900) * omhul(0.12, 0.004), d, 1.0) * 0.9

def leg_(x, d, t):
    u = np.zeros(n_(d)); i = int(t * HZ); m = min(len(x), len(u) - i); u[i:i + m] = x[:m]; return u

@klank("scheur", "ding", sterkte=-16.0)
def _(r):
    d = 0.78
    dicht = lijn(d, (0, 150), (0.1, 900), (0.55, 1900), (0.8, 2600), (1, 300))
    gr = ruisglij(d, r, glij(d, (0, 1500), (0.5, 2600), (1, 4200)), 1.1) * lijn(d, (0, 0.1), (0.08, 0.7), (0.75, 1.0), (0.9, 0.7), (1, 0))
    korrel = 0.55 + 0.45 * np.sign(np.sin(2 * np.pi * np.cumsum(lijn(d, 38, 75, 120)) / HZ))      # vezels die een voor een knappen
    return gr * korrel * 0.9 + knisper(d, r, dicht, 8000, 700) * lijn(d, (0, 0.4), (0.9, 1.0), (1, 0)) * 1.6

@klank("scheurtje", "ding", keer=2, sterkte=-20.0)
def _(r):
    d = 0.24
    return ruisglij(d, r, glij(d, 1800, 3600 * r.uniform(0.9, 1.1)), 1.0) * bol(d, 0.1, 0.3) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * np.cumsum(lijn(d, 60, 110)) / HZ))) + knisper(d, r, lijn(d, 400, 1600)) * 1.2

@klank("vel_valt", "ding", sterkte=-22.0)
def _(r):
    d = 0.95
    w = (0.5 + 0.5 * np.sin(2 * np.pi * np.cumsum(lijn(d, 7, 4)) / HZ)) ** 1.5
    return ruisglij(d, r, glij(d, 1500, 1000, 600), 0.9) * w * bol(d, 0.1, 0.4) + knisper(d, r, lijn(d, 220, 90, 20)) * 0.6 + leg_(ruis(0.16, r, 90, 700) * omhul(0.16, 0.004), d, 0.78) * 1.2

@klank("rekt", "ding", sterkte=-20.0)      # het papier rekt uit als kauwgom en veert terug
def _(r):
    d = 0.5
    return toon(glij(d, (0, 130), (0.45, 300), (0.5, 320), (0.62, 150), (0.75, 210), (0.88, 160), (1, 175)), (1, 0.4, 0.3, 0.1)) * lijn(d, (0, 0), (0.1, 0.5), (0.45, 0.8), (0.55, 1), (1, 0)) + knisper(d, r, lijn(d, 200, 60)) * 0.3

def _bel(d, hz, r):
    t = np.arange(n_(d)) / HZ
    slag = np.zeros(n_(d)); p = 1.0 / 21.0
    for i in range(int(d / p)):
        h = hz if i % 2 else hz * 1.19
        y = staven(0.35, [(h, 1, 0.5), (h * 2.76, 0.45, 0.25), (h * 5.4, 0.2, 0.1)]); k = int(i * p * HZ); m = min(len(y), len(slag) - k); slag[k:k + m] += y[:m]
    return slag

@klank("telefoon", "ding", sterkte=-20.0)
def _(r):
    u = np.zeros(n_(1.9)); a = _bel(0.62, 1180, r); u[:len(a)] += a; b = _bel(0.62, 1180, r); i = n_(0.95); u[i:i + len(b)] += b
    return galm(u, 0.12, 0.4)

@klank("hoorn", "ding", sterkte=-22.0)
def _(r): return rij(0.3, (staven(0.1, [(720, 1, 0.05), (1900, 0.4, 0.02)]), 0, 0.8), (ruis(0.02, r, 900, 6000) * omhul(0.02, 0.001), 0.0, 0.8), (staven(0.1, [(510, 1, 0.06)]), 0.14, 0.9))

@klank("boink", "ding", sterkte=-15.0)     # veertig jaar vals
def _(r):
    d = 2.6
    x = staven(d, [(196, 1, 2.6), (211, 0.8, 2.2), (392 * 1.07, 0.7, 1.5), (523, 0.5, 1.1), (811, 0.5, 0.7), (1270, 0.3, 0.35), (98, 0.6, 2.8)]) * (1 + 0.25 * np.sin(2 * np.pi * 5.2 * np.arange(n_(d)) / HZ))
    return galm(x + leg_(ruis(0.03, r, 300, 4000) * omhul(0.03, 0.001), d, 0) * 1.2, 0.2, 0.8)

@klank("klok_tik", "ding", sterkte=-20.0)
def _(r): return rij(0.3, (staven(0.16, [(640, 1, 0.09), (1480, 0.6, 0.05), (2900, 0.3, 0.02)]), 0, 1.0), (ruis(0.012, r, 700, 7000) * omhul(0.012, 0.001), 0, 0.8), (staven(0.1, [(300, 1, 0.12)]), 0.03, 0.8))

@klank("krak", "ding", keer=2, sterkte=-21.0)
def _(r):
    d = 0.5; u = np.zeros(n_(d)); t = 0.02
    while t < 0.4:
        h = r.uniform(180, 420); y = staven(0.06, [(h, 1, 0.05), (h * 2.3, 0.5, 0.03)]) + ruis(0.06, r, 300, 3000) * omhul(0.06, 0.001) * 0.4; i = int(t * HZ); u[i:i + len(y)] += y * r.uniform(0.4, 1); t += r.uniform(0.02, 0.07)
    return u

@klank("piept", "ding", sterkte=-23.0)     # een deur
def _(r):
    d = 0.9; f = glij(d, (0, 420), (0.3, 620), (0.6, 540), (1, 780))
    return toon(f * (1 + 0.02 * np.sign(np.sin(2 * np.pi * 47 * np.arange(n_(d)) / HZ))), (1, 0.7, 0.5, 0.4, 0.2)) * bol(d, 0.2, 0.3) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * np.cumsum(lijn(d, 28, 44, 30)) / HZ)))

@klank("past", "ding", sterkte=-17.0)      # het knipsel klikt op zijn plek
def _(r): return galm(rij(0.7, (staven(0.1, [(900, 1, 0.05), (2100, 0.5, 0.03)]), 0, 0.9), (ruis(0.015, r, 800, 7000) * omhul(0.015, 0.001), 0, 0.7), (snaar(523, 0.5, r), 0.06, 0.7), (snaar(784, 0.5, r), 0.13, 0.7), (snaar(1046, 0.5, r), 0.2, 0.8)), 0.15, 0.5)

@klank("stempel", "ding", sterkte=-17.0)
def _(r): return rij(0.3, (staven(0.16, [(110, 1, 0.16), (190, 0.6, 0.08)]), 0, 1.3), (ruis(0.05, r, 120, 2500) * omhul(0.05, 0.001), 0, 0.9))

if __name__ == "__main__":
    lp = os.path.join(UIT, "lijst.json"); lijst = json.load(open(lp))
    for naam in sys.argv[1:] or LIJST:
        f, soort, keer, sterkte = LIJST[naam]
        for i in range(keer):
            r = toeval("klopt/%s/%d" % (naam, i)); x = op_sterkte(f(r), sterkte)
            schrijf(os.path.join(UIT, naam + ("" if keer == 1 else "_%d" % (i + 1)) + ".ogg"), x)
        lijst["geluiden"][naam] = [soort, keer]
        print(naam, "%.2f s" % (len(x) / HZ))
    for naam in ("knip", "krijs", "luikje_open", "luikje_dicht", "ting", "doek", "brom", "muis"):
        if naam not in lijst["geluiden"]: lijst["geluiden"][naam] = ["ding", 2 if naam == "muis" else 1]
    json.dump(lijst, open(lp, "w"), indent=1)
