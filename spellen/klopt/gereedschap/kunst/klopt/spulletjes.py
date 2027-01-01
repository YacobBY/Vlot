# SPDX-License-Identifier: GPL-3.0-or-later
"""De kleine plaatjes die alleen Klopt gebruikt: de envelop, een vel in een poot, de taart onder zijn stolp, het koperen bord, de grote wijzer.
   python3 gereedschap/kunst/klopt/spulletjes.py      (vanuit spellen/klopt; schrijft spel/beeld/klopt.png en .json, en tmp/kijk/spulletjes.png om te kijken)"""
import json, math, os
from PIL import Image, ImageDraw
HIER = os.path.dirname(os.path.abspath(__file__)); SPEL = os.path.join(HIER, "../../../spel"); KIJK = os.path.join(HIER, "../../../tmp/kijk")
def k(h, a=255): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
RAND, INKT, PAPIER, ROOM, SCHADUW = k("5a4250"), k("4b4568"), k("fff8e6"), k("f3e2bd"), k("d9c195")
platen = {}
def nieuw(b, h): return Image.new("RGBA", (b, h), (0, 0, 0, 0))
def zet(naam, im, dx, dy): platen[naam] = (im, dx, dy)
def omlijn(im, kleur=RAND):
    """Een rand van een pixel om alles wat dekt."""
    b, h = im.size; uit = nieuw(b + 2, h + 2); p = im.load(); q = uit.load()
    for y in range(h):
        for x in range(b):
            if p[x, y][3] > 100:
                for dx, dy in ((0, 1), (2, 1), (1, 0), (1, 2)):
                    if q[x + dx, y + dy][3] == 0: q[x + dx, y + dy] = kleur
    uit.paste(im, (1, 1), im)
    return uit

# de envelop, met stof en een spinnenweb
e = nieuw(28, 18); d = ImageDraw.Draw(e)
d.polygon([(2, 2), (25, 2), (25, 15), (2, 15)], fill=PAPIER); d.line([(2, 15), (25, 15)], fill=SCHADUW)
d.line([(2, 2), (13, 9), (14, 9), (25, 2)], fill=SCHADUW); d.line([(2, 14), (9, 8)], fill=ROOM); d.line([(25, 14), (18, 8)], fill=ROOM)
d.rectangle([12, 8, 15, 11], fill=k("b9503f")); d.point([(13, 9)], fill=k("e08a6e"))
e = omlijn(e)
d = ImageDraw.Draw(e)
W = k("ffffff", 235)
for q in ([(0, 1), (12, 12)], [(0, 1), (5, 14)], [(0, 1), (15, 5)]): d.line(q, fill=W)
for r in (5, 9, 13): d.arc([0 - r, 1 - r, r, 1 + r], 5, 85, fill=W)
zet("envelop", e, -14, -16)

# een vel in iemands bek of poot
def vel(hap=False, kleuren=None):
    e = nieuw(15, 19); d = ImageDraw.Draw(e); d.rectangle([0, 0, 14, 18], fill=PAPIER)
    for i, y in enumerate(range(3, 17, 2)):
        c = (kleuren or [INKT] * 7)[i % 7]; d.line([(2, y), (12 - (i * 5) % 4, y)], fill=c[:3] + (200,))
    d.line([(0, 18), (14, 18)], fill=ROOM)
    if hap:
        for x, y, r in ((14, 0, 4), (9, 0, 2), (14, 6, 2)): d.ellipse([x - r, y - r, x + r, y + r], fill=(0, 0, 0, 0))
    return omlijn(e)
zet("vel", vel(), -8, -10); zet("vel_hap", vel(True), -8, -10)
zet("vel_meeuwen", vel(False, [INKT, INKT, INKT, k("2f6fb0"), k("3d8a55"), k("b9503f"), INKT]), -8, -10)

# de taart onder een glazen stolp
g = json.load(open(os.path.join(SPEL, "beeld/gemeen.json")))["platen"]["tas/taart"]; v = Image.open(os.path.join(SPEL, "beeld/gemeen.png")).convert("RGBA")
t = v.crop((g["x"], g["y"], g["x"] + g["b"], g["y"] + g["h"]))
def stolp(hap=False):
    e = nieuw(38, 42); e.paste(t, (3, 8), t); glas = nieuw(38, 42); d = ImageDraw.Draw(glas)
    d.pieslice([1, 3, 36, 60], 180, 360, fill=k("dff3ff", 46)); d.arc([1, 3, 36, 60], 180, 360, fill=k("ffffff", 230)); d.line([(1, 31), (1, 36)], fill=k("ffffff", 230)); d.line([(36, 31), (36, 36)], fill=k("ffffff", 230))
    d.arc([1, 30, 36, 41], 0, 180, fill=k("cfe6f2", 255)); d.line([(8, 12), (6, 20)], fill=k("ffffff", 240)); d.line([(9, 11), (8, 14)], fill=k("ffffff", 240))
    d.ellipse([17, 0, 20, 3], fill=k("e9b84f"), outline=RAND)
    e.alpha_composite(glas); d = ImageDraw.Draw(e)
    d.rectangle([17, 37, 20, 40], fill=k("e9b84f"), outline=RAND)       # het slotje
    d.polygon([(24, 32), (34, 30), (34, 37), (24, 39)], fill=PAPIER, outline=RAND); d.line([(26, 35), (32, 34)], fill=INKT); d.line([(26, 37), (30, 36)], fill=INKT)
    return e
zet("taart", stolp(), -19, -38)

# het koperen bord naast de deur, scheef zoals de muur
b = nieuw(15, 24); d = ImageDraw.Draw(b)
for x in range(13):
    y = 6 - x // 2; d.line([(x + 1, y + 1), (x + 1, y + 15)], fill=k("d99a5b") if x < 12 else k("b87443"))
    d.point([(x + 1, y + 1)], fill=k("ffd9a0"))
    if 2 <= x <= 10:
        for i, yy in enumerate((4, 7, 9, 11, 13)):
            if not (i == 0 and (x < 4 or x > 8)): d.point([(x + 1, y + yy)], fill=k("6e3f28"))
zet("wetbord", omlijn(b), -8, -20)

# een eind touw in de bek van Geit
b = nieuw(18, 14); d = ImageDraw.Draw(b)
pts = [(1, 2), (5, 3), (8, 6), (11, 9), (15, 9)]
for a, z in zip(pts, pts[1:]): d.line([a, z], fill=k("d8b074"), width=3)
for i, (x, y) in enumerate(pts): d.point([(x, y), (x + 1, y + 1)], fill=k("a87c45"))
for y in (7, 9, 11): d.line([(15, 9), (17, y)], fill=k("f0d29a"))
zet("touw_eind", omlijn(b), -2, -4)

# de grote wijzer van de klok, los: een lange punt met een blad eraan
def wijzer(hoek, lang=36):
    S = 8; m = 52; e = Image.new("L", (m * S, m * S), 0); d = ImageDraw.Draw(e); c = m * S / 2; h = math.radians(hoek)
    def p(u, w): return (c + (math.sin(h) * u + math.cos(h) * w) * S, c - (math.cos(h) * u - math.sin(h) * w) * S)
    l = lang / 2
    d.polygon([p(-l, -1.1), p(l - 10, -1.3), p(l - 7, -4.2), p(l, 0), p(l - 7, 4.2), p(l - 10, 1.3), p(-l, 1.1)], fill=255)
    q = p(-l + 2, 0); d.ellipse([q[0] - 4 * S, q[1] - 4 * S, q[0] + 4 * S, q[1] + 4 * S], fill=255); d.ellipse([q[0] - 1.6 * S, q[1] - 1.6 * S, q[0] + 1.6 * S, q[1] + 1.6 * S], fill=0)
    e = e.resize((m, m), Image.BOX); uit = nieuw(m, m); a = e.load(); u = uit.load()
    for y in range(m):
        for x in range(m):
            if a[x, y] > 110: u[x, y] = INKT if (x + y) % 9 else k("5d5780")
    uit = omlijn(uit, k("fff1c9")); bb = uit.getbbox()
    return uit.crop(bb), bb[0] - 27, bb[1] - 27
for naam, hoek in (("wijzer_fontein", 24), ("wijzer_lucht", 78), ("wijzer_dak", 62), ("wijzer_op", 0)): zet(naam, *wijzer(hoek))

# het mapje met alles wat je gelezen hebt
b = nieuw(26, 22); d = ImageDraw.Draw(b)
d.rectangle([4, 1, 21, 16], fill=PAPIER); d.line([(7, 4), (18, 4)], fill=SCHADUW); d.line([(7, 6), (16, 6)], fill=SCHADUW)
d.polygon([(1, 5), (9, 5), (11, 7), (24, 7), (24, 20), (1, 20)], fill=k("e6b566")); d.line([(1, 8), (24, 8)], fill=k("f6d08c")); d.line([(1, 20), (24, 20)], fill=k("b98643"))
zet("dossier", omlijn(b), -14, -12)
# de schaar
b = nieuw(24, 20); d = ImageDraw.Draw(b)
d.line([(8, 7), (22, 13)], fill=k("c9d2de"), width=2); d.line([(8, 13), (22, 7)], fill=k("eef3f8"), width=2); d.point([(14, 10)], fill=RAND)
for y in (5, 15): d.ellipse([1, y - 4, 8, y + 3], outline=k("c4544a"), width=2)
zet("schaar", omlijn(b), -13, -11)

# een bek vol tanden: rijen en rijen, veel te veel
b = nieuw(34, 30); d = ImageDraw.Draw(b)
d.ellipse([0, 0, 33, 29], fill=k("5b2438")); d.ellipse([9, 15, 25, 27], fill=k("d9737f")); d.ellipse([12, 18, 22, 25], fill=k("e88f97"))
import random
random.seed(4)
for ring, (rx, ry, n) in enumerate(((15.2, 13.2, 22), (11.4, 9.8, 17), (7.6, 6.4, 11))):
    for i in range(n):
        a = 2 * math.pi * i / n + ring * 0.2; x = 16.5 + math.cos(a) * rx; y = 14.5 + math.sin(a) * ry; h = 2 if ring == 2 else 3
        ix, iy = int(round(x - math.cos(a) * 1.4)), int(round(y - math.sin(a) * 1.4))
        d.rectangle([ix - 1, iy - 1, ix + (1 if ring < 2 else 0), iy + h - 2], fill=k("fffdf2")); d.point([(ix + (1 if ring < 2 else 0), iy + h - 2)], fill=k("d9cfae"))
zet("tanden", omlijn(b, k("4a2430")), -17, -15)

# het zonnescherm van het cafe, gevallen: een gestreepte lap over de stoelen
b = nieuw(112, 64); d = ImageDraw.Draw(b)
for i in range(108):
    boven = 20 - i // 4 + int(3 * math.sin(i * 0.13)); onder = boven + 30 + int(4 * math.sin(i * 0.21 + 1)); streep = (i // 11) % 2
    kl = k("3f8a66") if streep else k("fff4de"); d.line([(i + 1, boven + 4), (i + 1, onder)], fill=kl); d.point([(i + 1, boven + 4)], fill=k("6fb38e") if streep else k("ffffff"))
    d.line([(i + 1, onder - 5), (i + 1, onder)], fill=k("2d6a4e") if streep else k("e3cfae"))
    if (i // 5) % 2: d.point([(i + 1, onder + 1)], fill=k("2d6a4e") if streep else k("e3cfae"))
    if i % 37 in (8, 9): d.line([(i + 1, boven + 8), (i + 1, onder - 3)], fill=k("2d6a4e") if streep else k("e9d9bc"))
zet("scherm", omlijn(b), -56, -40)
# het koord dat er nog aan bungelt
b = nieuw(7, 20); d = ImageDraw.Draw(b)
d.line([(3, 0), (3, 12)], fill=k("d8b074"), width=2)
for q in ((1, 17), (3, 19), (5, 16)): d.line([(3, 12), q], fill=k("f0d29a"))
for y in range(1, 12, 3): d.point([(3, y)], fill=k("a87c45"))
zet("koord", omlijn(b), -4, 0)

# de tekening van Bever, opgerold en uitgerold
b = nieuw(26, 9); d = ImageDraw.Draw(b); d.rectangle([0, 1, 25, 7], fill=k("dbe9f5")); d.rectangle([0, 1, 3, 7], fill=k("b7cfe4")); d.line([(4, 3), (25, 3)], fill=k("ffffff")); d.rectangle([12, 0, 14, 8], fill=k("c4544a"))
zet("rol", omlijn(b), -14, -6)
def tekening():
    b = nieuw(58, 74); d = ImageDraw.Draw(b); d.rectangle([0, 0, 57, 73], fill=k("dbe9f5"))
    for x in range(4, 58, 6): d.line([(x, 0), (x, 73)], fill=k("c7dbeb"))
    for y in range(4, 74, 6): d.line([(0, y), (57, y)], fill=k("c7dbeb"))
    L = k("35618f"); d.polygon([(10, 20), (23, 8), (36, 20)], outline=L); d.rectangle([12, 20, 34, 66], outline=L)
    for i in range(4): d.line([(14, 60 - i * 9), (32, 52 - i * 9)] if i % 2 == 0 else [(32, 60 - i * 9), (14, 52 - i * 9)], fill=L)
    for i in range(0, 40, 3): d.point([(23, 26 + i)], fill=k("c4544a"))
    d.arc([40, 14, 54, 28], 0, 360, fill=L); d.rectangle([45, 28, 49, 36], outline=L); d.line([(42, 32), (52, 32)], fill=L); d.ellipse([40, 38, 54, 46], outline=L); d.line([(40, 52), (55, 52)], fill=L); d.line([(40, 55), (52, 55)], fill=L); d.line([(40, 58), (54, 58)], fill=L)
    return b
zet("tekening", omlijn(tekening()), -30, -70)

# wat er om de klepel kan hangen: een theedoek, een sok, en alles wat rijmt op klok
def lap(b, h, ruit, rand=RAND, golf=2):
    e = nieuw(b, h); d = ImageDraw.Draw(e)
    for x in range(b):
        o = h - 1 - int((1 + math.sin(x * 0.55)) * golf)
        for y in range(0, o + 1): d.point([(x, y)], fill=ruit(x, y))
    return omlijn(e, rand)
ROOD, WIT = k("c4493f"), k("fff6ea")
zet("theedoek", lap(22, 26, lambda x, y: ROOD if (x // 3) % 2 and (y // 3) % 2 else k("e59a90") if (x // 3) % 2 or (y // 3) % 2 else WIT), -12, -4)
OKER, BLAUW = k("e2a63c"), k("3f6fb5")
b = nieuw(18, 34); d = ImageDraw.Draw(b)
for y in range(0, 25): d.line([(3, y), (10, y)], fill=OKER if (y // 3) % 2 else BLAUW)
for y in range(22, 32): d.line([(3, y), (min(16, 9 + (y - 21)), y)], fill=OKER if (y // 3) % 2 and y < 28 else BLAUW)
d.line([(4, 1), (4, 22)], fill=k("f3cf82"))
zet("sok", omlijn(b), -8, -4)
b = nieuw(24, 22); d = ImageDraw.Draw(b); d.polygon([(8, 0), (16, 0), (23, 19), (0, 19)], fill=k("b36bb0"))
for x in range(2, 23, 4): d.line([(12, 2), (x, 19)], fill=k("8f4f8f"))
d.rectangle([8, 0, 16, 2], fill=k("e9b84f")); zet("rok", omlijn(b), -13, -2)
b = nieuw(8, 34); d = ImageDraw.Draw(b); d.line([(5, 0), (4, 12), (3, 33)], fill=k("8a5f3c"), width=3); d.line([(4, 12), (7, 8)], fill=k("8a5f3c"), width=2); zet("stok", omlijn(b), -5, -2)
b = nieuw(20, 16); d = ImageDraw.Draw(b); d.rectangle([0, 0, 13, 15], fill=k("5fa3c9")); d.arc([10, 3, 19, 12], 270, 90, fill=k("5fa3c9"), width=3); d.line([(2, 2), (2, 13)], fill=k("a9d3e8")); zet("mok", omlijn(b), -9, -2)
b = nieuw(18, 18); d = ImageDraw.Draw(b); d.rectangle([0, 0, 17, 17], fill=k("d9a55f")); d.rectangle([0, 0, 17, 3], fill=k("f0c788")); d.line([(0, 9), (17, 9)], fill=k("b98443")); d.line([(4, 13), (13, 13)], fill=k("b98443")); zet("blok", omlijn(b), -10, -2)
b = nieuw(30, 14); d = ImageDraw.Draw(b); d.pieslice([0, -12, 22, 12], 0, 180, fill=k("4d5566")); d.line([(0, 0), (22, 0)], fill=k("8b94a8")); d.line([(21, 1), (29, 1)], fill=k("8a5f3c"), width=2); zet("wok", omlijn(b), -12, -2)
b = nieuw(26, 34); d = ImageDraw.Draw(b)
for q in ([2, 0, 11, 9], [8, -2, 18, 8], [14, 0, 23, 9]): d.ellipse(q, fill=k("ffffff"))
d.rectangle([5, 6, 20, 12], fill=k("ffffff")); d.line([(5, 12), (20, 12)], fill=k("cfd6e2")); d.ellipse([6, 11, 19, 23], fill=k("f0c39a")); d.point([(10, 16), (15, 16)], fill=INKT); d.line([(10, 20), (15, 20)], fill=k("8a4a3a")); d.rectangle([5, 23, 20, 33], fill=k("fdfdfd")); d.line([(22, 14), (22, 31)], fill=k("8a5f3c"), width=2); d.ellipse([19, 9, 25, 16], fill=k("8a5f3c"))
zet("kok", omlijn(b), -14, -2)
# een briefje van de tik: wat je hoort als je niets hoort
# alles op een vel
x = y = rij = 0; B = 256; plek = {}
for n, (im, dx, dy) in platen.items():
    if x + im.size[0] > B: x, y, rij = 0, y + rij + 1, 0
    plek[n] = {"x": x, "y": y, "b": im.size[0], "h": im.size[1], "dx": dx, "dy": dy}; x += im.size[0] + 1; rij = max(rij, im.size[1])
vel_ = nieuw(B, y + rij)
for n, (im, dx, dy) in platen.items(): vel_.paste(im, (plek[n]["x"], plek[n]["y"]))
vel_.save(os.path.join(SPEL, "beeld/klopt.png")); json.dump({"platen": plek}, open(os.path.join(SPEL, "beeld/klopt.json"), "w"), indent=0)
o = Image.new("RGBA", vel_.size, k("c8b48c")); o.alpha_composite(vel_); o.resize((vel_.size[0] * 4, vel_.size[1] * 4), 0).save(os.path.join(KIJK, "spulletjes.png"))
print(len(platen), "plaatjes,", vel_.size)
