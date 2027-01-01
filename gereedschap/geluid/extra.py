#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De geluidjes die Leesspel nog niet had en die de nieuwe plekken wel noemen. Alles is uitgerekend, zoals daar: geen opnames, niets van anderen.

    extra.py <map> [naam …]        zonder namen: allemaal
klank.py en effecten.py komen uit Leesspel (gereedschap/geluid).
"""
import os, sys
from effecten import *

@klank("belletje", "ding", "lepels die tegen elkaar tikken, als een klein belletje")
def _(r): return rij(0.75, *[(bel_(h, 0.34, s), t, 1.0) for t, h, s in ((0, 1760, 0.9), (0.11, 2093, 0.7), (0.2, 1568, 0.8), (0.33, 1976, 0.6), (0.42, 1760, 0.4))])

@klank("fluitketel", "ding", "een ketel die begint te fluiten")
def _(r):
    d = 1.25; f = glij(d, (0, 620), (0.35, 1180), (0.6, 1330), (0.85, 1320), (1, 900)) * (1 + 0.012 * np.sin(2 * np.pi * 9 * np.arange(n_(d)) / HZ))
    return toon(f, (1, 0.25, 0.1)) * lijn(d, (0, 0), (0.2, 0.15), (0.5, 0.9), (0.85, 1), (1, 0)) + 0.5 * ruis(d, r, 900, 5200) * lijn(d, (0, 0.5), (0.4, 0.8), (0.9, 0.5), (1, 0))

@klank("krijs", "dier", "een meeuw vlakbij")
def _(r):
    uit, t, h = np.zeros(n_(0.95)), 0.0, 760 * r.uniform(0.96, 1.05)
    for i in range(3): d = 0.3 - 0.05 * i; leg(uit, stem(glij(d, (0, h * 0.8), (0.2, h * 1.3), (1, h * 0.85)), [(0, (1000, 2000, 3200)), (1, (1250, 2300, 3300))], schor=0.25, r=r, val=-5, breed=2.0) * bol(d, 0.1, 0.5), t, 1 - 0.15 * i); t += d + 0.05
    return uit

@klank("luikje_open", "ding", "een houten luikje gaat open")
def _(r): return rij(0.4, (hout_(520, 0.06, r), 0, 0.6), (ruisglij(0.2, r, glij(0.2, 700, 1500), 0.5) * bol(0.2, 0.3, 0.4), 0.05, 0.6), (hout_(300, 0.12, r), 0.26, 1.0))

@klank("luikje_dicht", "ding", "een houten luikje klapt dicht")
def _(r): return rij(0.36, (ruisglij(0.15, r, glij(0.15, 1400, 700), 0.5) * bol(0.15, 0.3, 0.3), 0, 0.5), (hout_(230, 0.16, r), 0.15, 1.2), (tikje(r, 0.02, 500, 4000), 0.15, 1.0))

@klank("muis", "dier", "een muisje piept", keer=2)
def _(r): return rij(0.34, *[(toon(glij(0.08, h, h * 1.25, h * 0.95), (1, 0.3, 0.1)) * bol(0.08, 0.2, 0.5), t, s) for t, h, s in ((0, 1500 * r.uniform(0.95, 1.08), 0.8), (0.13, 1720 * r.uniform(0.95, 1.08), 1.0))])

@klank("ting", "ding", "het belletje op een balie")
def _(r): return bel_(1480, 0.9) + 0.4 * bel_(1488, 0.9) + rij(0.9, (tikje(r), 0, 0.5))

@klank("doek", "ding", "een doek die opzij schuift")
def _(r): return rij(0.55, (ruisglij(0.34, r, glij(0.34, 900, 2300, 1400), 0.8) * bol(0.34, 0.25, 0.5), 0, 1.0), (ruis(0.14, r, 200, 1600) * omhul(0.14, 0.01), 0.34, 0.6))

@klank("brom", "dier", "iemand bromt tevreden")
def _(r): d = 0.7; return stem(glij(d, (0, 105), (0.35, 128), (1, 96)), [(0, (300, 750, 2200)), (1, (330, 700, 2200))], schor=0.3, r=r, val=-10) * bol(d, 0.2, 0.4)

@klank("knip", "ding", "een tang knipt een kaartje")
def _(r): return rij(0.16, (staven(0.05, [(2300, 1, 0.03), (3900, 0.5, 0.02)]), 0, 0.5), (tikje(r, 0.014, 900, 7000), 0.005, 0.9), (hout_(980, 0.06, r), 0.055, 0.9), (tikje(r, 0.012, 900, 6000), 0.055, 0.8))

NIEUW = ("belletje", "fluitketel", "krijs", "luikje_open", "luikje_dicht", "muis", "ting", "doek", "brom", "knip")
if __name__ == "__main__":
    for naam in sys.argv[2:] or NIEUW:
        keer = LIJST[naam][2]
        for i in range(keer):
            pad = os.path.join(sys.argv[1], (naam if keer == 1 else "%s_%d" % (naam, i + 1)) + ".ogg")
            x = maak(naam, i); schrijf(pad, x); print("%-14s %.2f s  %.1f LUFS" % (os.path.basename(pad), len(x) / HZ, luid_kort(x)))
