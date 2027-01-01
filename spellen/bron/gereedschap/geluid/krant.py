#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De geluiden van de krant: schaar, papier, lood, de pers. Alles is uitgerekend: geen opnames, niets van anderen.
     python3 gereedschap/geluid/krant.py spel/geluid [naam ...]          zonder namen: allemaal; zet ze ook in lijst.json
klank.py en effecten.py staan in de map van Vlot (uit Leesspel)."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../../gereedschap/geluid'))
from effecten import *

def snee(r, d=0.07, hoog=5200):                          # twee bladen staal langs elkaar, en papier dat meegeeft
    return ruisglij(d, r, glij(d, hoog * 0.55, hoog, hoog * 0.8), 0.55) * lijn(d, (0, 0.2), (0.25, 1), (0.7, 0.5), (1, 0))

@klank("schaar", "ding", "een knip van de schaar", keer=3)
def _(r):
    h = r.uniform(0.92, 1.1)
    return rij(0.15, (snee(r, 0.075, 5400 * h), 0, 0.8), (staven(0.05, [(3100 * h, 1, 0.03), (4700 * h, 0.5, 0.02)]), 0.062, 0.34), (tikje(r, 0.01, 1500, 8000), 0.066, 0.7))

@klank("knip_af", "ding", "de laatste knip, en het strookje laat los")
def _(r):
    return rij(0.34, (snee(r, 0.09, 6000), 0, 0.9), (staven(0.06, [(2700, 1, 0.04), (4300, 0.5, 0.025)]), 0.08, 0.5), (tikje(r, 0.012, 1200, 8000), 0.084, 0.9), (ruis(0.16, r, 1800, 9000) * bol(0.16, 0.15, 0.7), 0.13, 0.22))

@klank("plak", "ding", "papier dat je met je hand aandrukt", keer=2)
def _(r): return rij(0.2, (ruis(0.05, r, 90, 700) * omhul(0.05, 0.003), 0, 1.3), (ruis(0.11, r, 900, 5200) * bol(0.11, 0.1, 0.7), 0.012, 0.4), (hout_(190, 0.07, r), 0.002, 0.5))

@klank("los", "ding", "een strookje trek je los", keer=2)
def _(r):
    d = 0.16; n = n_(d); x = ruisglij(d, r, glij(d, 2600, 5200), 0.7) * lijn(d, (0, 0.4), (0.8, 1), (1, 0))
    return rij(0.22, (x * (0.45 + 0.55 * (r.random(n // 180 + 1).repeat(180)[:n] > 0.35)), 0, 1.0), (ruis(0.05, r, 300, 2200) * omhul(0.05, 0.002), 0.14, 0.6))

@klank("lood", "ding", "een loden letter uit het bakje")
def _(r): return rij(0.16, (staven(0.1, [(1250, 1, 0.05), (2130, 0.5, 0.04), (3400, 0.25, 0.02)]), 0, 0.6), (hout_(420, 0.06, r), 0.004, 0.6), (tikje(r, 0.01, 800, 6000), 0, 0.6))

@klank("glijdt", "ding", "een strookje glijdt van het blad")
def _(r): d = 0.34; return ruisglij(d, r, glij(d, 3600, 1500), 0.6) * lijn(d, (0, 0), (0.2, 1), (0.75, 0.6), (1, 0)) + rij(d, (hout_(240, 0.06, r), 0.27, 0.5))

@klank("envelop", "ding", "een envelop gaat open")
def _(r):
    d = 0.3; n = n_(d); x = ruisglij(d, r, glij(d, 1800, 4800), 0.8) * bol(d, 0.2, 0.3)
    return rij(0.52, (x * (0.35 + 0.65 * (r.random(n // 260 + 1).repeat(260)[:n] > 0.4)), 0, 0.9), (ruis(0.2, r, 700, 6000) * bol(0.2, 0.2, 0.6), 0.3, 0.45))

@klank("hendel", "ding", "de zware hendel van de pers")
def _(r): return rij(0.5, (ruis(0.14, r, 200, 1500) * bol(0.14, 0.3, 0.3), 0, 0.4), (hout_(120, 0.2, r), 0.13, 1.4), (staven(0.3, [(310, 1, 0.22), (523, 0.6, 0.16), (1190, 0.3, 0.08)]), 0.13, 0.7), (tikje(r, 0.02, 500, 5000), 0.13, 0.9))

@klank("pers", "ding", "de pers: een zware rol over papier, met raderen")
def _(r):
    d = 1.5; uit = ruis(d, r, 50, 380) * bol(d, 0.12, 0.2) * 0.8 + ruisglij(d, r, glij(d, 700, 1300, 800), 0.7) * bol(d, 0.2, 0.3) * 0.35
    for i in range(11):
        t = 0.06 + i * 0.118
        leg(uit, hout_(150 + 30 * (i % 2), 0.09, r), t, 0.75); leg(uit, staven(0.06, [(900 + 240 * (i % 3), 1, 0.035), (2300, 0.4, 0.02)]), t + 0.03, 0.3)
    return uit

@klank("stapel", "ding", "een krant valt op de stapel", keer=2)
def _(r): return rij(0.24, (ruis(0.08, r, 60, 420) * omhul(0.08, 0.002), 0, 1.5), (ruis(0.13, r, 700, 4200) * omhul(0.13, 0.004), 0.004, 0.5), (hout_(140, 0.1, r), 0, 0.8))

@klank("stift", "ding", "een dikke stift over papier", keer=2)
def _(r):
    d = 0.2; h = r.uniform(0.9, 1.15); n = n_(d)
    return (toon(glij(d, 1500 * h, 1900 * h, 1650 * h), (0.5, 0.2, 0.1)) * 0.25 + ruis(d, r, 1400, 6500) * 0.8) * bol(d, 0.15, 0.3)

@klank("draad", "ding", "een draad die strak trekt")
def _(r): return rij(0.5, (snaar(196, 0.48, r, dof=0.4), 0, 0.9), (ruis(0.1, r, 1200, 5000) * bol(0.1, 0.3, 0.5), 0, 0.3))

@klank("draad_slap", "ding", "een draad die weer loslaat")
def _(r): return rij(0.4, (snaar(110, 0.35, r, dof=0.7, lang=0.985), 0, 0.7), (ruis(0.12, r, 500, 2500) * bol(0.12, 0.3, 0.5), 0.05, 0.3))

@klank("flits", "ding", "de camera van Meeuw")
def _(r): return rij(0.5, (tikje(r, 0.012, 1500, 9000), 0, 1.0), (hout_(700, 0.04, r), 0.0, 0.8), (toon(glij(0.4, 2200, 5200), (1, 0.2)) * bol(0.4, 0.1, 0.8), 0.08, 0.16), (tikje(r, 0.01, 1200, 8000), 0.05, 0.6))

NIEUW = ('schaar', 'knip_af', 'plak', 'los', 'lood', 'glijdt', 'envelop', 'hendel', 'pers', 'stapel', 'stift', 'draad', 'draad_slap', 'flits')
if __name__ == '__main__':
    uit = sys.argv[1]; lijst = json.load(open(uit + '/lijst.json'))
    for naam in sys.argv[2:] or NIEUW:
        keer = LIJST[naam][2]
        for i in range(keer):
            n = naam if keer == 1 else f'{naam}_{i + 1}'; x = maak(naam, i); schrijf(f'{uit}/{n}.ogg', x)
            print('%-12s %.2f s %6.1f LUFS %5d bytes' % (n, len(x) / HZ, luid_kort(x), os.path.getsize(f'{uit}/{n}.ogg')))
        lijst['geluiden'][naam] = [LIJST[naam][0], keer]
    json.dump(lijst, open(uit + '/lijst.json', 'w'), ensure_ascii=False, indent=1)
