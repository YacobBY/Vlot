# SPDX-License-Identifier: GPL-3.0-or-later
"""Het beeld van de machine van Bever:  python3 gereedschap/kunst/spelletjes/machine.py   (schrijft spel/spelletjes/machine/beeld.png en .json, en muur.png)"""
import math, os, sys
import numpy as np
from PIL import Image
from penseel import Doek, Vel, kl, meng, L
UIT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../spel/spelletjes/machine')
v = Vel()
KOPER, MESSING, HOUT, STAAL, ROOD, TIN = '#dd8f66', '#edba4e', '#cf9a64', '#98a2b8', '#d9625c', '#8fb3c6'
WOL = {'rood': '#dd6058', 'geel': '#f0c348', 'groen': '#77b56a', 'paars': '#a883cf', 'oranje': '#ea9148'}
MATEN = {1: 0.66, 2: 1.0, 3: 1.5, 4: 2.25}

# ---------------------------------------------------------------- de kist, het wiel, de lamp
def kist():
    d = Doek(130, 100, 65, 90)
    for x in (-44, 44): d.doos(x - 7, -4, x + 7, 3, '#8a5f43', rond=2)
    d.doos(-55, -70, 55, -1, HOUT, rond=4)
    d.alleen_op(1)
    for i, y in enumerate((-70, -53, -36, -19)):
        d.doos(-56, y, 56, y + 16.4, meng(HOUT, '#e5b57c', [0.55, 0.15, 0.4, 0.0][i]), rand=False)
        d.lijn([(-56, y + 16.6), (56, y + 16.6)], meng(HOUT, '#7c5138', 0.7), 0.5); d.lijn([(-56, y + 0.5), (56, y + 0.5)], '#f3cf9b', 0.45)
    for x, y, b in ((-50, -62, 9), (8, -45, 14), (38, -64, 10), (-52, -27, 6), (44, -10, 9), (-20, -6, 16), (12, -12, 8)): d.lijn([(x, y), (x + b, y)], meng(HOUT, '#7c5138', 0.35), 0.5)
    d.alleen_op()
    for sx in (-1, 1):
        for y0, y1 in ((-70, -61), (-10, -1)):
            d.doos(sx * 55 - (0 if sx < 0 else 10), y0, sx * 55 + (10 if sx < 0 else 0), y1, MESSING, rond=2)
            d.ellips(sx * 50, (y0 + y1) / 2, 1.5, 1.5, '#b8813a', rand=False)
    d.doos(-48, -62, -2, -8, '#8a5f43', rond=3)                          # het raampje
    d.doos(-45, -59, -5, -11, '#54405f', rond=2, sterk=0)
    d.doos(-45, -59, -5, -52, '#3f2f4b', rond=1, rand=False, sterk=0)
    d.ellips(27, -35, 15, 15, '#8a5f43'); d.ellips(27, -35, 12, 12, '#6f4b39', rand=False)
    return d
v.erbij('kist', kist())
g = Doek(60, 60, 30, 30); g.doos(-20, -24, 20, 24, '#ffb04a', rond=2, rand=False, sterk=0); v.erbij('gloed', g)
g = Doek(60, 60, 30, 30)
for p in (((-17, 6), (-3, -20)), ((-9, 14), (9, -20))): g.lijn(p, '#ffffff', 1.0)
v.erbij('glas', g)

for i in range(24):
    d = Doek(64, 64, 32, 32); d.hoek = i * 15
    for k in range(10):
        a = math.radians(k * 36 + 18); d.hoek = i * 15 + k * 36 + 18; d.doos(-4.2, -25.5, 4.2, -18, ROOD, rond=1.2)
    d.hoek = i * 15
    d.ellips(0, 0, 21.5, 21.5, ROOD); d.ellips(0, 0, 18, 18, '#efd09a'); d.ellips(0, 0, 13.5, 13.5, '#6f4b39')
    for k in range(3): d.hoek = i * 15 + k * 60; d.doos(-2.2, -14.5, 2.2, 14.5, '#e9c68c', rond=0.5)
    d.hoek = i * 15
    d.ellips(0, 0, 5.2, 5.2, MESSING); d.ellips(0, 0, 1.8, 1.8, '#a8722f', rand=False)
    d.ellips(0, -15.5, 5.4, 5.4, '#57a5b8'); d.ellips(-1.2, -17, 1.5, 1.3, '#d8f2f4', rand=False, sterk=0)      # de knop waar je hem aan vasthoudt
    v.erbij('wiel#%d' % i, d)

for aan in (0, 1):
    d = Doek(50, 50, 25, 40)
    d.doos(-6, -5, 6, 0, '#8a5f43', rond=1); d.doos(-4, -9, 4, -4, MESSING, rond=1)
    d.ellips(0, -16, 8, 9, '#ffdf6e' if aan else '#b9c6cf')
    d.boog(0, -14, 3, 200, 340, '#d9742f' if aan else '#7c8896', 0.6); d.lijn([(-2.6, -14), (-1, -9)], '#d9742f' if aan else '#7c8896', 0.5); d.lijn([(2.6, -14), (1, -9)], '#d9742f' if aan else '#7c8896', 0.5)
    d.ellips(-3, -19, 1.8, 2.2, '#fff7d8' if aan else '#e6eef0', rand=False, sterk=0)
    if aan:
        for a in range(200, 341, 28): d.lijn([(12 * math.cos(math.radians(a)), -16 + 12 * math.sin(math.radians(a))), (15 * math.cos(math.radians(a)), -16 + 15 * math.sin(math.radians(a)))], '#ffcf52', 0.8)
    v.erbij('lamp#%d' % aan, d)

# ---------------------------------------------------------------- onderdelen: op de kist, links eraan en rechts eraan
def trechter(d):
    d.doos(-8, -5, 8, 1, MESSING, rond=1.5); d.kegel(-14, 6.5, -3, 6, TIN); d.kegel(-32, 23, -13, 7, TIN, krom=0.9)
    d.ellips(0, -32, 23.5, 5.5, TIN); d.ellips(0, -32, 20.5, 3.8, '#47566e', rand=False, sterk=0.3); d.ellips(0, -30.4, 15, 2.2, '#6c8298', rand=False, sterk=0)
def toeter(d):
    d.doos(-7, -5, 7, 1, '#b5524c', rond=1.5); d.kegel(-15, 5, -3, 4.5, MESSING); d.kegel(-37, 22, -14, 5, MESSING, krom=0.45)
    d.ellips(0, -37, 22.5, 5.4, MESSING); d.ellips(0, -37, 18.5, 3.7, '#6a4530', rand=False, sterk=0.4); d.doos(-6.5, -17, 6.5, -14, '#c98b33', rond=1)
def veer(d):
    d.doos(-9, -5, 9, 1, '#8a5f43', rond=1.5); p = []
    for i in range(11): p.append((-8 if i % 2 else 8, -6 - i * 2.1))
    d.slang(p, 1.5, STAAL); d.doos(-14, -33, 14, -28, ROOD, rond=2)
def pijp(d, plek):
    if plek in ('op', 'los'): p = [(0, 0), (0, -17), (2.5, -24), (9, -28), (15, -28)]
    else: p = [(0, 0), (17, 0), (24, 2.5), (28, 9), (28, 17)]
    d.slang(p, 7, KOPER)
    if plek in ('op', 'los'): d.doos(-9, -4, 9, 1, MESSING, rond=1); d.doos(-8.5, -18, 8.5, -14.5, MESSING, rond=1); d.ellips(16.5, -28, 3.4, 8.5, MESSING); d.ellips(17.2, -28, 2, 6, '#5a3a35', rand=False, sterk=0.3)
    else: d.doos(-1, -9, 4, 9, MESSING, rond=1); d.doos(13, -8.5, 16.5, 8.5, MESSING, rond=1); d.ellips(28, 18, 8.5, 3.4, MESSING); d.ellips(28, 18.8, 6, 2, '#5a3a35', rand=False, sterk=0.3)
for naam, f in (('trechter', trechter), ('toeter', toeter), ('veer', veer)):
    for plek, hoek in (('op', 0), ('rechts', 90), ('links', -90), ('los', 0)):
        d = Doek(100, 100, 50, 50); d.hoek = hoek; f(d); v.erbij('%s/%s' % (naam, plek), d)
for plek in ('op', 'rechts', 'links', 'los'):
    d = Doek(100, 100, 50, 50); d.spiegel = -1 if plek == 'links' else 1; pijp(d, plek); v.erbij('pijp/' + plek, d)

def naalden(d):
    for i in range(6): d.boog(-3 + i * 0.4, -2 + i * 2.6, 9, 20, 160, meng('#e88f9b', '#c45f72', (i % 2)), 1.4, ry=3)
    d.doos(-11, -4, 9, 13, '#e58a98', rond=2)
    d.alleen_op(1)
    for y in range(-3, 13, 3):
        for x in range(-11, 10, 4): d.lijn([(x, y), (x + 2, y + 1.6), (x + 4, y)], '#f6c0c6', 0.5)
    d.alleen_op()
    d.staaf(-15, 12, 12, -14, 1.7, '#e9dcc4'); d.staaf(15, 10, -12, -16, 1.7, '#cfe0e4')
    d.ellips(-16, 13, 3.2, 3.2, ROOD); d.ellips(16, 11, 3.2, 3.2, '#57a5b8')
def pers(d):
    for x in (-16, 16): d.doos(x - 2.5, -17, x + 2.5, 18, '#8a5f43', rond=1)
    d.doos(-17, -20, 17, -16, MESSING, rond=1)
    for y in (-8, 5):
        d.doos(-13, y - 5.6, 13, y + 5.6, STAAL, rond=2, rand=True); u, w = d.uv(); a = (w - y) / 5.6; m = (abs(a) <= 1) & (abs(u) <= 12.6)
        d.verf(m, (np.zeros(u.shape), a * 0.95, np.sqrt(np.clip(1 - a * a * 0.9, 0, 1))), STAAL, rand=False); d.lijn([(-11, y - 2.5), (9, y - 2.5)], '#dfe8f2', 0.5)
    d.staaf(16, -18, 20, -24, 1.4, '#8a5f43'); d.ellips(20.5, -25, 3, 3, ROOD)
for naam, f in (('naalden', naalden), ('pers', pers)):
    d = Doek(60, 64, 30, 34); f(d); v.erbij(naam + '/in', d); v.erbij(naam + '/los', d)

for i, (y, lang) in enumerate(((-50, 10.5), (-24, 11.5), (4, 12.0))):                 # de grote hendel: je trekt hem naar je toe, van boven naar beneden
    d = Doek(70, 110, 35, 84)
    d.doos(-19, -18, 19, 12, '#8a5f43', rond=3); d.doos(-15, -22, 15, 6, '#b8794f', rond=3); d.doos(-5, -21, 5, 5, '#4f3a4a', rond=2, rand=False, sterk=0)
    for x in (-11, 11): d.ellips(x, -17, 1.6, 1.6, MESSING, rand=False); d.ellips(x, 2, 1.6, 1.6, MESSING, rand=False)
    d.staaf(0, -9, 0, y, 3.2, STAAL); d.ellips(0, y, lang, lang, ROOD); d.ellips(-3.5, y - 4, 2.6, 2.2, '#ffd9d2', rand=False, sterk=0)
    v.erbij('hendel#%d' % i, d)

# ---------------------------------------------------------------- wat erin gaat, en wat eruit komt: elk in vier maten, met het midden als punt
def ding(naam, f, maten=MATEN):
    for m, s in maten.items():
        d = Doek(90, 90, 45, 45); d.schaal = s; f(d); v.erbij('%s/%d' % (naam, m), d)
def bol(k):
    def f(d):
        d.ellips(0, 0, 9, 9, k); d.alleen_op(1); do, li = meng(k, '#5d3350', 0.34), meng(k, '#fff3d6', 0.42)
        for i, c in ((-5, do), (-1.5, li), (2, do), (5.5, do)): d.boog(i - 2, -12, 15, 40, 120, c, 0.55)
        for i, c in ((-3, do), (1, li), (5, do)): d.boog(-13, i, 14, -45, 30, c, 0.5)
        d.alleen_op(); d.lijn([(6, 6.5), (9, 9), (12, 8.2), (14, 9.4)], do, 0.75)
    return f
def sok(k, streep=None, hak=None):
    def f(d):
        d.slang([(-1, -8), (-1, 3), (1, 5.5), (8, 6)], 5.2, k); d.alleen_op(1); s = streep or meng(k, '#fff6e2', 0.6)
        for y in (-4, 0.2): d.lijn([(-7, y), (5, y)], s, 1.0)
        d.ellips(-4.5, 7.5, 4.2, 4, hak or meng(k, '#5d3350', 0.28), rand=False); d.ellips(12.5, 6.5, 3.4, 6, hak or meng(k, '#5d3350', 0.28), rand=False)
        d.alleen_op(); d.doos(-7.4, -14, 5.4, -8.6, s, rond=1.5)
    return f
def mat(k):
    def f(d):
        d.ellips(0, 1, 12.5, 6, k); d.alleen_op(1)
        for r in (9.6, 6.6, 3.4): d.boog(0, 0.6, r, 0, 360, meng(k, '#5d3350', 0.34), 0.5, ry=r * 0.46, n=24)
        d.alleen_op()
    return f
for naam, k in WOL.items(): ding('bol/' + naam, bol(k)); ding('sok/' + naam, sok(k)); ding('mat/' + naam, mat(k))
DEEG, BROOD, KOOL = '#f4e4c1', '#dc9a4e', '#564a55'
def deeg(k, brood=False):
    def f(d):
        if not brood: d.ellips(0, 1, 9.5, 8, k); d.boog(-1, 0, 5, 190, 290, '#d9c193', 0.5); d.boog(3, 4, 3, 20, 120, '#d9c193', 0.5); return
        d.ellips(0, 1, 11.5, 7.8, k); d.alleen_op(1)
        for x in (-5.5, 0, 5.5): d.staaf(x - 1.4, -2, x + 1.4, 1.5, 1.2, meng(k, '#ffe9bd', 0.66), rand=False)
        d.alleen_op()
    return f
ding('deeg/0', deeg(DEEG)); ding('deeg/1', deeg(BROOD, True)); ding('deeg/2', deeg(KOOL, True))
ding('deegsok/0', sok(DEEG, '#fff6dd', '#e3cb9c')); ding('deegsok/1', sok(BROOD, '#f5d49a', '#b9743a')); ding('deegsok/2', sok(KOOL, '#857786', '#3c323f'))
def koek(k, boter):
    def f(d):
        d.ellips(0, 2, 13, 5.5, meng(k, '#5d3350', 0.2)); d.ellips(0, 0.5, 13, 5.2, k); d.ellips(0, 0, 9.5, 3.4, meng(k, '#ffe9bd', 0.3), rand=False)
        if boter: d.doos(-2.6, -3.4, 2.6, 0.4, '#ffe887', rond=0.6)
    return f
ding('lap/0', koek('#f1e0b8', False)); ding('lap/1', koek('#e0a04c', True)); ding('lap/2', koek('#574b56', False))
def trui(d, y0, rx, ry, cy, k='#d9625c'):
    u, w = d.uv(); m = ((u / rx) ** 2 + ((w - cy) / ry) ** 2 <= 1) & (w >= y0); z = np.sqrt(np.clip(1 - (u / rx) ** 2, 0, 1)); d.verf(m, (u / rx * 0.9, np.zeros(u.shape), z), k); d.alleen_op(1)
    yy = y0 + 2
    while yy < cy + ry: d.boog(0, yy - 1, rx, 12, 168, '#fff1d8', 0.75, ry=1.8); yy += 4
    d.alleen_op(); d.staaf(-rx * 0.62, y0, rx * 0.62, y0, 1.5, '#fff1d8')
def ei(t):
    def f(d):
        d.ellips(0, 1.5, 7.6, 8.5, '#fbf3e4'); d.ellips(0, -2, 6.3, 7.6, '#fbf3e4', rand=False)
        for x, y in ((-3, -4), (2, -1), (4, 4), (-4, 3), (0, -6)): d.ellips(x, y, 0.8, 0.8, '#dcb98e', rand=False, sterk=0)
        if t: trui(d, 0, 8.2, 9.2, 1.6)
    return f
def kuiken(t):
    def f(d):
        for x in (-3, 3): d.lijn([(x, 7), (x, 10.5)], '#e0843a', 0.8); d.lijn([(x - 1.5, 10.8), (x + 1.8, 10.8)], '#e0843a', 0.7)
        d.ellips(0, 3, 8, 6.6, '#f8d75c'); d.ellips(0, -5, 6.4, 6, '#f8d75c'); d.ellips(0, -1.5, 5.4, 3, '#f8d75c', rand=False)
        d.lijn([(-1, -11), (0, -13)], '#dcae38', 0.7); d.lijn([(0.5, -11), (2, -12.6)], '#dcae38', 0.7)
        if t: trui(d, 0.5, 8.6, 7.6, 3)
        else: d.ellips(-6.8, 3, 2.6, 4, '#eec242'); d.ellips(6.8, 3, 2.6, 4, '#eec242')
        d.vlak([(-2, -5), (2, -5), (0, -2.4)], '#e88a3c'); d.ellips(-3.2, -6, 1.15, 1.35, '#3a2b3f', rand=False, sterk=0); d.ellips(3.2, -6, 1.15, 1.35, '#3a2b3f', rand=False, sterk=0)
        d.ellips(-4.8, -3.6, 1.1, 0.8, '#f5a987', rand=False, sterk=0); d.ellips(4.8, -3.6, 1.1, 0.8, '#f5a987', rand=False, sterk=0)
    return f
def kip(t):
    def f(d):
        for x in (-3, 3.5): d.lijn([(x, 9), (x, 13)], '#e0843a', 0.9); d.lijn([(x - 2, 13.2), (x + 2, 13.2)], '#e0843a', 0.8)
        d.ellips(-9, -1, 4, 6, '#f2ece4', hoek=-30); d.ellips(-1, 3, 10, 8, '#fdf8f0'); d.staaf(5, 1, 6, -9, 4.6, '#fdf8f0', r1=4.2); d.ellips(3, 2, 5, 5, '#fdf8f0', rand=False)
        for x in (3, 6, 9): d.ellips(x, -14.5, 1.9, 2.4, ROOD)
        if t: trui(d, 0, 10.6, 9, 3, '#57a5b8')
        else: d.ellips(-3, 3, 5, 3.6, '#ece2d6', hoek=-15)
        d.vlak([(9.5, -10.5), (14.5, -8.5), (9.5, -7)], '#eda13f'); d.ellips(9.4, -5, 1.4, 2, ROOD, rand=False); d.ellips(7.4, -10, 1.15, 1.35, '#3a2b3f', rand=False, sterk=0)
    return f
ding('ei/0', ei(0)); ding('ei/1', kuiken(0)); ding('ei/2', kip(0)); ding('eitrui/0', ei(1)); ding('eitrui/1', kuiken(1)); ding('eitrui/2', kip(1))
def struif(rand, dooier, wit='#fffaf0'):
    def f(d):
        for r, k, lijn in ((1, rand, True), (0, wit, False)):
            for x, y, a, b in ((0, 1, 9, 5), (-6, 2, 5, 3), (6, 0, 6, 3.4), (1, 4, 6, 2.8)): d.ellips(x, y, a + r, b + r * 0.8, k, rand=lijn)
            for x, y, a, b in ((0, 1, 9, 5), (-6, 2, 5, 3), (6, 0, 6, 3.4), (1, 4, 6, 2.8)): d.ellips(x, y, a + r, b + r * 0.8, k, rand=False)
        d.ellips(-0.5, 0, 4, 3, dooier); d.ellips(-1.6, -1, 1, 0.7, '#fff3c0', rand=False, sterk=0)
    return f
ding('struif/0', struif('#dfe3dc', '#f4b93f', '#f4f4ec')); ding('struif/1', struif('#cf9250', '#f6a93a')); ding('struif/2', struif('#3f3440', '#8a5a33', '#5d505c'))
def vogel(hoe, slaapt=False):
    def f(d):
        BL = '#6a9fd8'
        if not slaapt:
            for x in (-3, 3): d.lijn([(x, 8), (x, 11.5)], '#e0843a', 0.8); d.lijn([(x - 1.6, 11.6), (x + 1.6, 11.6)], '#e0843a', 0.7)
        d.ellips(0, 0, 9.2, 9.2, BL); d.alleen_op(1); d.ellips(0.5, 5, 6, 5.4, '#dbeaf6', rand=False); d.alleen_op()
        if hoe == 'trui': trui(d, 1.4, 9.8, 8.8, 0.8, '#f0c348')
        else:
            for s in (-1, 1): d.ellips(s * 7.4, 2.4, 2.8, 5, '#5588c4', hoek=s * -12)
        if hoe == 'plat': d.doos(-7.5, -10.4, 7.5, -8, '#4674ae', rond=1)
        elif not slaapt: d.lijn([(-1, -9), (-2, -12)], '#4674ae', 0.8); d.lijn([(1, -9), (1.6, -12.4)], '#4674ae', 0.8)
        d.vlak([(-2, -2.6), (2, -2.6), (0, 0.4)], '#f0a840')
        for s in (-1, 1):
            if slaapt: d.boog(s * 3.9, -4.2, 1.8, 15, 165, '#2f3550', 0.55)
            else:
                d.ellips(s * 3.7, -3.6, 2.1, 2.3, '#ffffff', rand=False, sterk=0); d.ellips(s * 3.4, -3.2, 1.1, 1.3, '#2f2b40', rand=False, sterk=0); d.lijn([(s * 6, -7.2), (s * 1.8, -5.6)], '#2f3f66', 0.7)
    return f
def slaper(d):                                 # op het oog een bol wol, net als de andere. Wie beter kijkt ziet dat hij slaapt
    bol('#6a9fd8')(d)
    for z in (-1, 1): d.boog(z * 3.7 - 0.6, -2.4, 2.1, 10, 170, '#2f3550', 0.75)
    d.vlak([(-2.4, 1.0), (1.2, 1.0), (-0.6, 3.8)], '#f0a840')
ding('vogel/slaapt', slaper); ding('vogel/bol', vogel('')); ding('vogel/trui', vogel('trui')); ding('vogel/plat', vogel('plat'))

# ---------------------------------------------------------------- wolkjes, noten, sterren
for i, (r, k) in enumerate(((4, '#ffffff'), (6, '#f4f6fa'), (8, '#e9edf4'))):
    d = Doek(40, 40, 20, 20)
    for x, y, q in ((0, 0, 1), (-0.8, 0.3, 0.7), (0.8, 0.2, 0.75), (0.1, -0.7, 0.7)): d.ellips(x * r, y * r, r * q, r * q, k, rand=False, sterk=0.5)
    v.erbij('stoom#%d' % i, d)
    d = Doek(40, 40, 20, 20)
    for x, y, q in ((0, 0, 1), (-0.8, 0.3, 0.7), (0.8, 0.2, 0.75), (0.1, -0.7, 0.7)): d.ellips(x * r, y * r, r * q, r * q, '#6d6270', rand=False, sterk=0.5)
    v.erbij('rook#%d' % i, d)
for naam, k in dict(WOL, grijs='#8b7f94').items():
    d = Doek(30, 34, 15, 26); d.staaf(4, -2, 4, -17, 1.1, k); d.vlak([(4, -18), (11, -14), (11, -9), (4, -13)], k); d.ellips(0.5, -1, 4.6, 3.6, k, hoek=-20); v.erbij('noot/' + naam, d)
d = Doek(30, 30, 15, 15)
d.vlak([(0, -10), (2.6, -3), (10, -2.4), (4, 2), (6, 9.5), (0, 5), (-6, 9.5), (-4, 2), (-10, -2.4), (-2.6, -3)], '#ffe07a'); v.erbij('ster', d)
for naam, lucht in (('zon', '#aed6ee'), ('regen', '#8f9fb8')):                      # het raam: kijk uit het raam!
    d = Doek(80, 70, 40, 35); d.doos(-30, -25, 30, 25, '#e9d3a9', rond=2); d.doos(-26, -21, 26, 20, lucht, rond=0, sterk=0); d.alleen_op(1)
    u, w = d.uv(); glas = (abs(u) <= 26) & (w >= -21) & (w <= 20); d.masker = glas
    if naam == 'zon': d.ellips(15, -11, 9, 9, '#fff0b0', rand=False, sterk=0); d.ellips(15, -11, 6, 6, '#ffd957', rand=False, sterk=0); d.ellips(-12, -8, 9, 4, '#ffffff', rand=False, sterk=0.3); d.ellips(-6, -10, 6, 4, '#ffffff', rand=False, sterk=0.3)
    else:
        for x, y, r in ((-16, -14, 11), (0, -17, 12), (16, -13, 11)): d.ellips(x, y, r, 8, '#6f7f9c', rand=False, sterk=0.6)
    for i, (x, h, k) in enumerate(((-22, 15, '#d9877a'), (-10, 20, '#8aa9d0'), (3, 13, '#e0a578'), (16, 18, '#9a86b8'), (27, 12, '#d9877a'))):
        d.doos(x - 6, 20 - h + 6, x + 6, 22, '#f2dfc4' if naam == 'zon' else '#b9b0b4'); d.vlak([(x - 8, 20 - h + 7), (x, 20 - h - 2), (x + 8, 20 - h + 7)], k if naam == 'zon' else meng(k, '#6f7f9c', 0.5))
    d.masker = None; d.doos(-1.4, -21, 1.4, 20, '#e9d3a9', rand=False); d.doos(-26, -2, 26, 0.6, '#e9d3a9', rand=False); d.doos(-33, 23, 33, 28, '#f3e2bd', rond=1.5)
    v.erbij('raam/' + naam, d)
if 'muur' not in sys.argv: v.bewaar(os.path.join(UIT, 'beeld'), 640)
if 'platen' in sys.argv: sys.exit()

# ---------------------------------------------------------------- de muur, de werkbank en de vloer: 480 x 440, het midden is x = 240
B, H, HOGER, VLOER, BANK = 480, 400, 220, 322, 262                          # HOGER: zoveel muur zit er boven y = 0, voor een lange telefoon
d = Doek(B, H + HOGER, 0, HOGER); r = np.random.default_rng(4); x = 0
while x < B:
    b = int(r.integers(17, 25)); k = meng('#a9bab0', ['#b7c6ba', '#9aaea6', '#aebfb0'][int(r.integers(0, 3))], 0.6); d.doos(x, -HOGER, x + b, VLOER, k, rand=False, sterk=0.3, af=0.0)
    d.lijn([(x, -HOGER), (x, VLOER)], '#82978f', 0.6); d.lijn([(x + 1, -HOGER), (x + 1, VLOER)], '#c3d0c5', 0.5)
    for _ in range(3): y = int(r.integers(20, VLOER - 20)); d.lijn([(x + b * 0.4, y), (x + b * 0.4, y + int(r.integers(4, 16)))], '#94a89f', 0.5)
    if r.random() < 0.3: d.ellips(x + b * 0.5, int(r.integers(30, 300)), 2.6, 4.2, '#b98e6c', rand=False, sterk=0.2)
    x += b
u, w = d.uv(); donker = np.clip((150 - w) / 190, 0, 0.55)[..., None] * (0.75 + 0.25 * (d.bay[..., None] > 0)); d.px = d.px * (1 - donker) + np.array([82, 84, 112.0]) * donker
d.doos(0, VLOER - 9, B, VLOER, '#8f7361', rand=False, sterk=0); d.lijn([(0, VLOER - 9), (B, VLOER - 9)], '#b2937c', 0.6)
d.doos(0, VLOER, B, H, '#e0b680', rand=False, sterk=0); y = VLOER; h = 7
while y < H:                                                                # planken die naar je toe komen
    d.lijn([(0, y), (B, y)], '#bb8b5c', 0.6); d.lijn([(0, y + 1), (B, y + 1)], '#efcd9c', 0.5)
    for q in range(int(r.integers(0, 60)), B, int(r.integers(70, 120))): d.lijn([(q, y), (q, y + h)], '#bb8b5c', 0.6)
    for _ in range(9): q = int(r.integers(0, B)); d.lijn([(q, y + h * 0.55), (q + int(r.integers(6, 26)), y + h * 0.55)], '#d3a56e', 0.5)
    y += h; h += 3
u, w = d.uv(); m = np.clip(1 - np.hypot((u - 240) / 150, (w - 372) / 44), 0, 1)[..., None]; d.px = d.px + (np.array([255, 236, 190.0]) - d.px) * np.where((w >= VLOER)[..., None], (m * 0.8 > d.bay[..., None] + 0.5) * 0.35, 0)
for x0, pts in ((240 - 128, ((0, 0), (22, -4))), (240 - 92, ((0, 0), (22, 4)))):                                       # bouwtekeningen aan de muur
    k = '#5f8fc4' if pts[1][1] < 0 else '#ecd6ab'; d.sx, d.sy = x0 + 14, 190; d.hoek = pts[1][1]; d.doos(-14, -17, 14, 17, k, rond=1)
    c = '#dcebf7' if pts[1][1] < 0 else '#9a7350'
    if pts[1][1] < 0: d.boog(0, -2, 8, 0, 360, c, 0.6); d.lijn([(-8, -2), (8, -2)], c, 0.5); d.lijn([(0, -10), (0, 6)], c, 0.5); d.lijn([(-9, 11), (7, 11)], c, 0.5)
    else: d.lijn([(-8, -6), (0, -12), (8, -6), (8, 6), (-8, 6), (-8, -6)], c, 0.6); d.lijn([(-8, 11), (4, 11)], c, 0.5)
    d.ellips(0, -14, 1.6, 1.6, ROOD, rand=False); d.hoek = 0; d.sx = d.sy = 0
d.slang([(-10, 96), (150, 96), (158, 99), (162, 106), (162, 128)], 7, KOPER)                                # koperen buizen
d.slang([(490, 96), (196, 96)], 5, KOPER)
for x in (40, 130, 228, 330, 430): d.doos(x - 3, 86, x + 3, 106, MESSING, rond=1)
d.ellips(162, 138, 12, 12, MESSING); d.ellips(162, 138, 9, 9, '#fbf4e2', rand=False, sterk=0.2); d.lijn([(162, 138), (167, 132)], ROOD, 0.9); d.ellips(162, 138, 1.5, 1.5, '#5b4560', rand=False)
for x in (240 - 74, 240 + 74):                                                                                  # de werkbank
    d.doos(x - 6, BANK + 6, x + 6, VLOER + 16, '#a97550', rond=1); d.lijn([(x - 3, BANK + 12), (x - 3, VLOER + 14)], '#c99468', 0.6)
d.doos(240 - 72, BANK + 26, 240 + 72, BANK + 32, '#9a6a49', rond=1)
d.doos(240 - 88, BANK - 1, 240 + 88, BANK + 9, '#d9a86e', rond=2); d.lijn([(240 - 86, BANK), (240 + 86, BANK)], '#f6d9a5', 0.7); d.lijn([(240 - 86, BANK + 5), (240 + 86, BANK + 5)], '#b98556', 0.5)
d.beeld().save(os.path.join(UIT, 'muur.png'), optimize=True); print('muur', d.b, d.h)
