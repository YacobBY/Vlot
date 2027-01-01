#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Het grasveld van het plakspoor, van boven gezien: 450 x 600 kunstpixels met een heg erboven. python3 gereedschap/kunst/spelletjes/tuin.py -> spel/spelletjes/beeld/tuin.png
De kleuren zijn die van de plekken (kern/palet.gd)."""
import os, random, math
from PIL import Image
HIER = os.path.dirname(os.path.abspath(__file__)); UIT = os.path.abspath(HIER + "/../../../spel/spelletjes/beeld/tuin.png")
h = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
GRAS = [h(x) for x in ("D3EBAC", "BDE09A", "ABD48C", "97C680", "80B477", "679C6C", "508264")]; LOOF = [h(x) for x in ("DDEEA0", "C2E08E", "A3CE7E", "84B974", "68A06C", "4F8566", "3E6B5E")]
ZAND = [h(x) for x in ("FDF0D2", "F8E4BD", "EFD5A6", "E2C290", "CDA87B")]; STEEN = [h(x) for x in ("F4EFEA", "E2DBDA", "CBC4CA", "B0A9B6", "938CA0")]
B, H = 450, 600; r = random.Random(7); im = Image.new("RGB", (B, H), GRAS[2]); px = im.load()
def ruis(maat, zaad):
    q = random.Random(zaad); g = [[q.random() for _ in range(B // maat + 3)] for _ in range(H // maat + 3)]
    def f(x, y):
        a, b = (x % B) / maat, (y % (H - 1)) / maat; i, j = int(a), int(b); u, v = a - i, b - j; u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        return (g[j][i] * (1 - u) + g[j][i + 1] * u) * (1 - v) + (g[j + 1][i] * (1 - u) + g[j + 1][i + 1] * u) * v
    return f
n1, n2, n3 = ruis(64, 1), ruis(23, 2), ruis(9, 3)
for y in range(H):
    for x in range(B):
        w = n1(x, y) * .6 + n2(x, y) * .4; d = ((x + y) % 2) * .035; px[x, y] = GRAS[1] if w + d > .62 else GRAS[3] if w - d < .36 else GRAS[2]
# een paadje van zand dat slingert
for y in range(H):
    m = B / 2 + math.sin(max(y, 30) / 74) * 58 + math.sin(max(y, 30) / 31) * 12; b = 25 + n3(0, y) * 6
    for x in range(int(m - b - 4), int(m + b + 5)):
        a = abs(x - m) + (n3(x, y) - .5) * 9
        if a < b: px[x, y] = ZAND[1] if a < b * .45 and n2(x, y) > .5 else ZAND[2] if a < b - 3 else ZAND[3] if (x + y) % 2 else GRAS[2]
def pol(x, y):
    for dx, dy, k in ((0, 0, 4), (-1, -1, 4), (2, -1, 4), (0, -1, 3), (1, 0, 4), (-2, -2, 1), (3, -2, 1), (0, -2, 1)):
        if 0 <= x + dx < B and 0 <= y + dy < H: px[x + dx, y + dy] = GRAS[k]
def bloem(x, y, k, m):
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): px[x + dx, y + dy] = k
    px[x, y] = m; px[x, y + 2] = GRAS[4]
op_pad = lambda x, y: px[x, y] in ZAND
for _ in range(900):
    x, y = r.randrange(4, B - 5), r.randrange(44, H - 4)
    if not op_pad(x, y): pol(x, y)
for _ in range(150):
    x, y = r.randrange(4, B - 5), r.randrange(46, H - 6)
    if not op_pad(x, y): bloem(x, y, *r.choice([((255, 253, 246), h("FBD673")), (h("FBD673"), h("D0964A")), (h("F8C2D1"), h("FFFDF6")), (h("B5D8F2"), h("FFFDF6")), ((255, 253, 246), h("FBD673"))]))
for _ in range(46):                                                  # kiezels op en langs het pad
    x, y = r.randrange(40, B - 40), r.randrange(60, H - 6)
    if op_pad(x, y): px[x, y] = STEEN[1]; px[x + 1, y] = STEEN[2]; px[x, y + 1] = STEEN[3]; px[x + 1, y + 1] = STEEN[3]
# de heg aan de bovenkant: bollen blad met licht van rechtsboven, en een gat waar het pad naar buiten gaat
gat = B / 2 + math.sin(36 / 74) * 58 + 10
bollen = [(x + r.randint(-4, 4), r.randint(10, 24), r.randint(13, 19)) for x in range(-6, B + 12, 11) for _ in range(2)]
bollen.sort(key=lambda q: q[1])
for cx, cy, s in bollen:
    if abs(cx - gat) < 46: continue
    for y in range(max(0, cy - s), min(H, cy + s + 1)):
        for x in range(max(0, cx - s), min(B, cx + s + 1)):
            dx, dy = (x - cx) / s, (y - cy) / (s * .86); d = dx * dx + dy * dy + (n3(x * 2 % B, y * 3 % H) - .5) * .34
            if d > 1: continue
            l = -dx * .35 + dy * .8 + .18 + (n3(x * 3 % B, y * 3 % H) - .5) * .7; px[x, y] = LOOF[max(1, min(6, int(2.9 + l * 2.6)))] if d < .84 else LOOF[5 if dy > 0 else 3]
for x in range(B):                                                  # schaduw onder de heg
    if abs(x - gat) < 40: continue
    for y in range(40, 47):
        if px[x, y] in GRAS: px[x, y] = GRAS[4] if y < 44 or (x + y) % 2 else px[x, y]
im.quantize(64, dither=Image.Dither.NONE).save(UIT, optimize=True); print(UIT, im.size, os.path.getsize(UIT) // 1024, "KB; het gat zit op", round(gat))
