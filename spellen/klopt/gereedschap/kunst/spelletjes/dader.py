# SPDX-License-Identifier: GPL-3.0-or-later
"""De losse onderdelen van een dader, en de poten van de valse sporen:  python3 gereedschap/kunst/spelletjes/dader.py   (schrijft spel/spelletjes/figuur/beeld.png en .json)
Lijf, oren, staart en poten zijn bijna wit: het spel kleurt ze. Hoeden en neuzen hebben hun eigen kleur. Hij kijkt naar rechts."""
import math, os
from penseel import Doek, Vel, meng
UIT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../spel/spelletjes/figuur')
v = Vel(); W = '#f3eef2'; ROZE = '#eda3ab'; INKT = '#3a2b3f'
def nieuw(b=90, h=110, x=45, y=95): return Doek(b, h, x, y)
# ---------------------------------------------------------------- lijf: voeten op y = 0, poten van 11 hoog eronder
d = nieuw(); d.ellips(0, -28, 20, 18, W); v.erbij('lijf/bol', d)
d = nieuw(); d.staaf(0, -19, 0, -60, 10.5, W); v.erbij('lijf/lang', d)
d = nieuw(); d.doos(-19, -46, 19, -9, W, rond=6, bol=0.5); v.erbij('lijf/blok', d)
d = nieuw(); d.staaf(0, -25, 0, -50, 17.5, W, r1=10); v.erbij('lijf/peer', d)
for naam, (x, y, a, b) in {'bol': (3, -21, 12, 9), 'lang': (2, -24, 6.5, 12), 'blok': (3, -18, 12, 7), 'peer': (3, -22, 11, 11)}.items():
    d = nieuw(); d.ellips(x, y, a, b, W, rand=False, sterk=0.4); v.erbij('buik/' + naam, d)
# ---------------------------------------------------------------- oren: het punt is waar ze vastzitten; deze is de rechter, de linker is gespiegeld
def oor(naam, f):
    d = nieuw(60, 60, 30, 40); f(d, W, ROZE); v.erbij('oor/' + naam, d)
    d = nieuw(60, 60, 30, 40); f(d, None, ROZE); v.erbij('oorin/' + naam, d)
def lepel(d, k, r):
    if k: d.ellips(2, -12, 4.8, 14, k, hoek=8)
    else: d.ellips(2.2, -13, 2.4, 9.5, r, hoek=8, rand=False, sterk=0.5)
def knoop(d, k, r):
    if k: d.ellips(1, -2.5, 5, 5, k)
    else: d.ellips(1.2, -2, 2.4, 2.4, r, rand=False, sterk=0.5)
def punt(d, k, r):
    if k: d.vlak([(-6, 2), (6, 4), (4.5, -13)], k)
    else: d.vlak([(-2, 0), (3.6, 1.6), (3.2, -7)], r, rand=False)
def hang(d, k, r):
    if k: d.slang([(-1, -1), (5, 0), (8, 6), (8.5, 15)], 3.6, k, r1=5.2)
    else: d.slang([(7.2, 8), (8.6, 15)], 1.8, r, r1=2.8, rand=False, sterk=0.5)
def schotel(d, k, r):
    if k: d.ellips(7, -6, 11.5, 11.5, k)
    else: d.ellips(7.4, -5.4, 7.4, 7.4, r, rand=False, sterk=0.5)
for n, f in (('lepel', lepel), ('knoop', knoop), ('punt', punt), ('hang', hang), ('schotel', schotel)): oor(n, f)
# ---------------------------------------------------------------- neuzen: naar rechts
d = nieuw(60, 60, 15, 20); d.slang([(0, 0), (8, 0), (14, 4), (16, 12), (13, 19), (17, 23)], 3.6, '#8fb06a', r1=2.6)
for x, y in ((6, 0), (12.6, 3.4), (16, 9.5), (14.6, 15.6)): d.ellips(x, y, 1.2, 3.0, '#6f9050', rand=False)
v.erbij('neus/slang', d)
d = nieuw(60, 60, 15, 20); d.vlak([(-3, -4.4), (11, -2), (11, 2), (-3, 4.4)], '#f0c348'); d.lijn([(-2, -1), (11, -0.4)], '#d79f2c', 0.6); d.vlak([(11, -2), (18, 0), (11, 2)], '#f3ddb8'); d.vlak([(15.4, -0.8), (19, 0), (15.4, 0.8)], INKT, rand=False); v.erbij('neus/potlood', d)
d = nieuw(60, 60, 15, 20); d.ellips(1, 1, 5.4, 5.2, '#dc5b55'); d.ellips(-0.8, -1, 1.4, 1.2, '#ffd9d2', rand=False, sterk=0); v.erbij('neus/kers', d)
d = nieuw(60, 60, 15, 20); d.vlak([(-4, -2), (4, -4.4), (13, -2), (17, 1), (13, 4), (3, 5), (-4, 3)], '#eda13f'); d.lijn([(-3, 1), (15, 1.2)], '#b86f28', 0.6); d.stip(2, -2, '#b86f28', 2, 1); v.erbij('neus/schep', d)
d = nieuw(60, 60, 15, 20); d.ellips(0.5, 0, 2.6, 2.0, '#4b3550'); d.stip(-1, -1, '#a68fb0'); v.erbij('neus/rozijn', d)
# ---------------------------------------------------------------- hoeden: het punt is het midden van de onderkant
d = nieuw(70, 70, 35, 55); d.doos(-8.5, -26, 8.5, -2, '#4c4560', rond=1.5); d.doos(-8.5, -9, 8.5, -4, '#c75a62', rand=False); d.ellips(0, -1, 14.5, 3.2, '#4c4560'); d.lijn([(-6, -24), (-6, -10)], '#8d84a6', 0.7); v.erbij('hoed/hoog', d)
d = nieuw(70, 70, 35, 55); d.ellips(0, -2, 11.5, 9.5, '#4f86c0'); d.masker = None
d.doos(-14, 0.5, 14, 9, '#000000') if False else None
d2 = nieuw(70, 70, 35, 55); d2.vlak([(-9, -1), (-20, 1), (-19, 4), (-8, 3)], '#3d6ea6'); u, w = d2.uv(); m = ((u / 11.5) ** 2 + ((w + 1) / 9.5) ** 2 <= 1) & (w <= 1.5)
import numpy as np
z = np.sqrt(np.clip(1 - (u / 11.5) ** 2 - ((w + 1) / 9.5) ** 2, 0, 1)); d2.verf(m, (u / 11.5, (w + 1) / 9.5, z), '#4f86c0'); d2.lijn([(0, -10), (1.5, 0)], '#3d6ea6', 0.6); d2.ellips(0, -10.4, 1.6, 1.3, '#f0c348'); v.erbij('hoed/pet', d2)
d = nieuw(70, 70, 35, 55); u, w = d.uv(); m = ((u / 12) ** 2 + ((w + 1) / 14) ** 2 <= 1) & (w <= 0); z = np.sqrt(np.clip(1 - (u / 12) ** 2 - ((w + 1) / 14) ** 2, 0, 1)); d.verf(m, (u / 12, (w + 1) / 14, z), '#5aa7a0'); d.alleen_op(1); d.boog(0, -9, 12, 10, 170, '#f0c348', 1.3, ry=3); d.alleen_op(); d.staaf(-10.5, -0.5, 10.5, -0.5, 2.8, '#f0c348'); d.ellips(0, -17, 5, 5, '#fff6e4'); v.erbij('hoed/muts', d)
d = nieuw(70, 70, 35, 55); d.staaf(11, -7, 27, -10, 1.8, '#8a5f43'); d.doos(-11.5, -12, 11.5, 0, '#a9b4c4', rond=3, bol=0.7); d.ellips(0, -12, 12, 2.6, '#c6d0dc'); d.lijn([(-8, -8), (-8, -3)], '#e6edf4', 0.8); v.erbij('hoed/pan', d)
d = nieuw(70, 70, 35, 55); d.slang([(-7, -7), (-11, -15), (-10, -23), (-5, -29)], 2.8, '#e58a98', r1=1.4); d.lijn([(-7, -8), (-10, -15), (-9, -22), (-5, -28)], '#b95a70', 0.5); u, w = d.uv(); m = ((u / 9.5) ** 2 + ((w + 1) / 9) ** 2 <= 1) & (w <= 0); z = np.sqrt(np.clip(1 - (u / 9.5) ** 2 - ((w + 1) / 9) ** 2, 0, 1)); d.verf(m, (u / 9.5, (w + 1) / 9, z), '#9a7352'); d.doos(-9.5, -4, 9.5, -1, '#5f8a5a', rand=False); d.ellips(0, 0, 16, 3, '#9a7352'); v.erbij('hoed/veer', d)
# ---------------------------------------------------------------- staarten: vast op (0, 0), naar links
d = nieuw(70, 70, 55, 45); d.staaf(1, 0, -7, -5, 2, W); [d.ellips(x, y, a, b, W, hoek=h) for x, y, a, b, h in ((-15, -14, 7, 11, -38), (-10, -14, 6, 10, -10), (-18, -9, 6, 9, -70))]; d.ellips(-14, -13, 7, 9, W, hoek=-40, rand=False); v.erbij('staart/pluim', d)
d = nieuw(70, 70, 55, 45); d.slang([(1, 0), (-8, 2), (-16, -2), (-21, -10), (-28, -12)], 1.5, W, r1=1.0); d.ellips(-30, -13, 3.2, 2.6, W, hoek=-30); v.erbij('staart/veter', d)
d = nieuw(70, 70, 55, 45); d.staaf(1, 0, -7, 2, 3, W); d.ellips(-18, 3, 13, 7, W, hoek=-8)
d.alleen_op(1); [d.lijn([(x, -8), (x + 6, 14)], meng(W, '#6b5876', 0.3), 0.5) for x in range(-36, 0, 5)]; [d.lijn([(x + 6, -8), (x, 14)], meng(W, '#6b5876', 0.3), 0.5) for x in range(-36, 0, 5)]; d.alleen_op(); v.erbij('staart/pan', d)
d = nieuw(70, 70, 55, 45); d.ellips(-4, -2, 5.5, 5, W); d.ellips(-6, -3, 2, 1.6, '#ffffff', rand=False, sterk=0); v.erbij('staart/kurk', d)
d = nieuw(70, 70, 55, 45); p = [(1, 0), (-8, 3), (-17, -1), (-21, -10), (-18, -20)]; d.slang(p, 4, W, r1=5); d.alleen_op(1)
for x, y, h in ((-5, 2, 78), (-12, 2, 60), (-19, -4, 22), (-20, -12, 0), (-18, -19, -12)): d.ellips(x, y, 1.9, 7, '#6b5876', hoek=90 - h, rand=False, sterk=0.4)
d.alleen_op(); v.erbij('staart/streep', d)
# ---------------------------------------------------------------- ogen, mond, poten
for naam, f in {'open': lambda d: (d.ellips(0, 0, 2.2, 2.9, INKT, rand=False, sterk=0), d.stip(-1, -2, '#ffffff', 1, 2)), 'dicht': lambda d: d.boog(0, -0.5, 2.3, 10, 170, INKT, 0.6), 'wijd': lambda d: (d.ellips(0, 0, 3.4, 3.8, '#ffffff'), d.ellips(0.5, 0.2, 1.4, 1.7, INKT, rand=False, sterk=0))}.items():
    d = nieuw(20, 20, 10, 10); f(d); v.erbij('oog/' + naam, d)
d = nieuw(20, 20, 10, 10); d.ellips(0, 0, 2.2, 1.5, '#f3a0a6', rand=False, sterk=0); v.erbij('wang', d)
d = nieuw(20, 20, 10, 10); d.boog(0, -1, 2.6, 20, 160, INKT, 0.55); v.erbij('mond/blij', d)
d = nieuw(20, 20, 10, 10); d.ellips(0, 0, 1.8, 2.2, '#7c3f52'); v.erbij('mond/open', d)
d = nieuw(30, 30, 15, 8); d.staaf(0, 0, 0, 7, 3.2, W); d.ellips(1.5, 9, 5, 2.8, W); v.erbij('been', d)
# ---------------------------------------------------------------- poten voor de valse sporen: been en voet, het punt is de heup. En de afdruk, met de teen naar boven
BR, OR, GR = '#8f6647', '#ee9a3c', '#a9a1ae'
def poot(naam, f, hoog):
    for lang in (0, 1, 2):
        d = nieuw(60, 90, 24, 8); h = [3, 9, 22][lang]; f(d, h); v.erbij('poot/%s/%d' % (naam, lang), d)
def beer(d, h): d.staaf(0, 0, 0, h + 1, 5, BR); d.ellips(3, h + 5, 9.5, 5.2, BR); [d.ellips(x, h + 7.6, 2.1, 1.7, '#5d3f33', rand=False) for x in (6.5, 10)]; [d.lijn([(x, h + 7.4), (x + 2, h + 9)], '#f4ead8', 0.6) for x in (8.5, 11.5)]
def eend(d, h): d.staaf(0, 0, 0, h + 4, 1.5, OR); d.vlak([(-3, h + 8.4), (1, h + 3), (12, h + 6.6), (13, h + 9), (-2, h + 10)], OR); d.lijn([(2, h + 5), (10, h + 8.6)], '#b86f28', 0.5)
def hoef(d, h): d.staaf(0, 0, 0, h + 2, 2.8, '#e9e2e6'); d.vlak([(-4, h + 3), (4, h + 3), (6, h + 10), (-5, h + 10)], '#4f4358'); d.lijn([(0.6, h + 4), (1, h + 10)], '#2f2638', 0.5)
def kat(d, h): d.staaf(0, 0, 0, h + 3, 3, GR); d.ellips(2, h + 6.4, 5.4, 3.6, GR); [d.lijn([(x, h + 5), (x, h + 9)], '#6f6678', 0.45) for x in (3, 5.4)]
def vogel(d, h): d.lijn([(0, 0), (0, h + 7)], '#8a6a4a', 1.1, rand=True); [d.lijn([(0, h + 7), (x, h + y)], '#8a6a4a', 0.8, rand=True) for x, y in ((9, 9.5), (6, 7), (-5, 9.5))]
def laars(d, h): d.doos(-4, -1, 4, h + 7, '#d9625c', rond=1.5); d.doos(-4, h + 2, 10, h + 9, '#d9625c', rond=3); d.doos(-5, h + 8, 11, h + 10.4, '#6b3a45', rond=1); d.doos(-5, -2, 5, 1.5, '#f3c9a6', rond=1)
for n, f in (('beer', beer), ('eend', eend), ('hoef', hoef), ('kat', kat), ('vogel', vogel), ('laars', laars)): poot(n, f, 10)
S, S2 = '#8ea6c8', '#a9bcd8'
def afdruk(naam, f):
    for i in range(16):
        d = Doek(40, 40, 20, 20); d.hoek = i * 22.5; d.rand = False; f(d); v.erbij('spoor/%s#%d' % (naam, i), d)
def t_(d, x, y, a, b, h=0): d.ellips(x, y, a, b, S, hoek=h, rand=False, sterk=0.35)
afdruk('beer', lambda d: (t_(d, 0, 3, 6.5, 5), [t_(d, x, y, 1.9, 2.5) for x, y in ((-6, -3.4), (-2.3, -5.8), (2.3, -5.8), (6, -3.4))], [d.lijn([(x, y), (x, y - 2)], S, 0.5) for x, y in ((-6.4, -6.5), (-2.4, -9), (2.4, -9), (6.4, -6.5))]))
afdruk('eend', lambda d: (d.vlak([(0, 6), (-7, -5), (-3, -4), (0, -8), (3, -4), (7, -5)], S, rand=False, sterk=0.35), d.lijn([(0, 5), (0, -6)], '#7690b6', 0.5)))
afdruk('hoef', lambda d: (d.vlak([(-4.6, 5), (-1, 5), (-1, -6), (-3.4, -5), (-4.8, 0)], S, rand=False), d.vlak([(4.6, 5), (1, 5), (1, -6), (3.4, -5), (4.8, 0)], S, rand=False)))
afdruk('kat', lambda d: (t_(d, 0, 2.5, 3.5, 2.8), [t_(d, x, y, 1.4, 1.7) for x, y in ((-3.8, -1), (-1.4, -3.4), (1.4, -3.4), (3.8, -1))]))
afdruk('vogel', lambda d: [d.lijn(p, S, 0.9) for p in (((0, 2), (0, -7)), ((0, 2), (-5, -4)), ((0, 2), (5, -4)), ((0, 2), (0, 7)))])
afdruk('laars', lambda d: (d.doos(-3.6, -8, 3.6, 2, S, rond=3.2, rand=False), d.doos(-3, 4, 3, 8.4, S, rond=1.6, rand=False), [d.lijn([(-3, y), (3, y)], S2, 0.5) for y in (-5, -2.4, 0)]))
v.bewaar(os.path.join(UIT, 'beeld'), 512)
