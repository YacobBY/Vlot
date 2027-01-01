#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""De eigen geluidjes van de vier spelletjes, uitgerekend met de bouwstenen van gereedschap/geluid. -> spel/spelletjes/geluid/"""
import os, sys
HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.abspath(HIER + '/../../../../../gereedschap/geluid'))
from klank import *
UIT = os.path.abspath(HIER + '/../../../spel/spelletjes/geluid')

def bewaar(naam, x, hard):
    x = filter_(x, 'high', 45)
    m = min(len(x), n_(0.01)); x[-m:] *= np.linspace(1, 0, m)
    schrijf(f'{UIT}/{naam}.ogg', op_sterkte(x, hard, top=0.5))

r = toeval('krijt')
x = np.zeros(n_(0.24))
for i in range(30): leg(x, ruis(0.016, r, 1500, 6500) * omhul(0.016, 0.001), i * 0.0072, 0.4 + 0.6 * r.random())
bewaar('krijt', x + 0.5 * ruisglij(0.24, r, glij(0.24, 1800, 3000), 0.6) * bol(0.24, 0.1, 0.4), -25)
r = toeval('gum')
bewaar('gum', ruisglij(0.16, r, glij(0.16, 2600, 1200), 0.6) * bol(0.16, 0.3, 0.5), -27)
r = toeval('pers')
x = np.zeros(n_(0.95))
leg(x, staven(0.16, [(310, 1, 0.1), (742, 0.5, 0.07)]) , 0.0, 0.5)
leg(x, staven(0.5, [(62, 1, 0.34), (118, 0.7, 0.2), (236, 0.3, 0.1)]), 0.20, 1.2)
leg(x, ruis(0.1, r, 200, 2500) * omhul(0.1, 0.001), 0.20, 0.8)
leg(x, staven(0.2, [(420, 0.6, 0.12), (960, 0.3, 0.08)]), 0.46, 0.4)
leg(x, ruisglij(0.34, r, glij(0.34, 1500, 3800), 0.6) * bol(0.34, 0.4, 0.5), 0.56, 0.5)
bewaar('pers', x, -21)
r = toeval('sluiter')
x = np.zeros(n_(0.2))
for t, s in ((0.0, 0.7), (0.07, 1.0)): leg(x, ruis(0.02, r, 900, 7000) * omhul(0.02, 0.0005) + staven(0.02, [(1900, 0.4, 0.02)]), t, s)
bewaar('sluiter', x, -25)
r = toeval('fluister')
x = np.zeros(n_(0.75)); t = 0.0
for i in range(7):
    d = 0.06 + 0.05 * r.random(); f0 = r.uniform(1400, 2600)
    leg(x, ruisglij(d, r, glij(d, f0, r.uniform(1200, 3200)), 0.35) * bol(d, 0.25, 0.5), t, 0.6 + 0.4 * r.random()); t += d + 0.015 + 0.02 * r.random()
bewaar('fluister', x, -27)
r = toeval('tikmachine')
x = np.zeros(n_(0.07)); leg(x, ruis(0.012, r, 700, 6000) * omhul(0.012, 0.0004) + staven(0.05, [(520, 0.6, 0.04), (1240, 0.3, 0.02)])[:n_(0.012)], 0)
bewaar('tikmachine', x, -31)
r = toeval('mompel')
x = np.zeros(n_(1.0))
for i in range(16):
    d = r.uniform(0.09, 0.2); f = r.uniform(95, 210)
    leg(x, filter_(toon(glij(d, f, f * r.uniform(0.85, 1.2)), [1 / k for k in range(1, 9)]), 'low', r.uniform(500, 1100)) * bol(d, 0.3, 0.4), r.uniform(0, 0.8), 0.6)
bewaar('mompel', x, -27)
r = toeval('film')
x = np.zeros(n_(0.5))
for i in range(9): leg(x, ruis(0.01, r, 600, 4000) * omhul(0.01, 0.0005), i * 0.05, 0.6)
bewaar('film', x, -30)
print(sorted(os.listdir(UIT)))
