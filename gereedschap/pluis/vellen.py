#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt de foto's van de pluisjes in productie/foto/, met het woord eronder. Zie LEESMIJ.md.
   python3 gereedschap/pluis/vellen.py                 alles
   python3 gereedschap/pluis/vellen.py zestig namen    alleen deze
   python3 gereedschap/pluis/vellen.py woorden uit.png kool mies teun      een eigen rijtje
Nodig: Godot 4.7 en Pillow. De plaatjes zelf tekent pluis.gd; dit script zet ze alleen bij elkaar."""
import json, os, subprocess, sys, tempfile
from PIL import Image, ImageDraw, ImageFont

HIER = os.path.dirname(os.path.abspath(__file__))
WORTEL = os.path.dirname(os.path.dirname(HIER))
FOTO = os.path.join(WORTEL, "productie", "foto")
LETTER = os.path.join(WORTEL, "spellen", "los", "spel", "letters", "Leesletter-Bold.ttf")
VAK, VOETX, VOETY = 64, 34, 52
BLAD, VAKJES, INKT, GRIJS = (250, 246, 234), ((216, 233, 190), (227, 240, 206)), (91, 74, 85), (140, 126, 130)

ZESTIG = """miep zoot duun teech loem baam   raup fing wam heuk vela vuik   keeb gous siep toek mool aag   guul peis krus joof laal eul
  doub hix zaar wijch foeng kuir   uup seb lauk vop neeg xiem   pijd yoet wuus riew hoc glau   jody koef faak haug stoo doela
  buich oeli quup cies suuk kooj   ief leev smoe knaz woeh zzz""".split()
NAMEN = "Sem Noor Daan Mila Yusuf Lina Finn Zoë Bram Saar Adam Julia".split()
STANDEN = ["staan#0", "staan#1", "knipper#0", "lopen#0", "lopen#1", "lopen#2", "lopen#3", "blij#0", "blij#1", "slapen#0", "slapen#1", "verlegen#0", "verlegen#1", "weg#0", "weg#1", "aaien#0"]


def teken(woorden, standen=("staan#0",)):
    """Een lijst beeldjes van 64 x 64, per woord en dan per stand."""
    with tempfile.TemporaryDirectory() as d:
        uit = os.path.join(d, "leeg.png")
        q = subprocess.run(["godot", "--headless", "--path", HIER, "--script", "res://proef.gd", "--", uit, ",".join(standen), "16"] + list(woorden), capture_output=True, text=True, timeout=110)
        if "KLAAR" not in q.stdout:
            sys.exit(q.stdout + q.stderr)
        v = Image.open(uit).convert("RGBA")
        n = len(woorden) * len(standen)
        return [v.crop(((i % 16) * VAK, (i // 16) * VAK, (i % 16) * VAK + VAK, (i // 16) * VAK + VAK)) for i in range(n)]


def lettertype(maat):
    return ImageFont.truetype(LETTER, maat)


def zet(blad, beeld, x, y, s, onder=True):
    """Een beeldje met zijn voeten op (x, y) van het blad, s keer zo groot, met een zacht schaduwtje."""
    if onder:
        k = beeld.getbbox() or (0, 0, 1, 1)
        half = min(17, max(9, (k[2] - k[0]) * 0.36))
        m = (k[0] + k[2]) / 2 - VOETX
        c = Image.new("RGBA", blad.size)
        t = ImageDraw.Draw(c)
        for yy in range(-5, 6):
            b = half * (1 - (yy / 5.5) ** 2) ** 0.5
            t.rectangle([x + round(m * 0.35 - 2 - b) * s, y + (yy + 1) * s, x + round(m * 0.35 - 2 + b) * s - 1, y + (yy + 2) * s - 1], fill=(74, 66, 104, 62))
        blad.alpha_composite(c)
    g = beeld.resize((VAK * s, VAK * s), Image.NEAREST)
    laag = Image.new("RGBA", blad.size)
    laag.paste(g, (x - VOETX * s, y - VOETY * s))
    blad.alpha_composite(laag)


def rooster(woorden, per, s, uit, breed=60, hoog=55, tekst=30, beelden=None):
    beelden = beelden or teken(woorden)
    b, h, r = breed * s, hoog * s + int(tekst * 1.55), 10
    blad = Image.new("RGBA", (per * (b + r) + r, -(-len(woorden) // per) * (h + r) + r), BLAD + (255,))
    t = ImageDraw.Draw(blad)
    f = lettertype(tekst)
    for i, w in enumerate(woorden):
        x, y = r + (i % per) * (b + r), r + (i // per) * (h + r)
        t.rounded_rectangle([x, y, x + b - 1, y + h - 1], 14, fill=VAKJES[(i % per + i // per) % 2])
    for i, w in enumerate(woorden):
        x, y = r + (i % per) * (b + r), r + (i // per) * (h + r)
        zet(blad, beelden[i], x + (breed // 2 + 2) * s, y + (hoog - 9) * s, s)
        ImageDraw.Draw(blad).text((x + b // 2, y + hoog * s + int(tekst * 0.55)), w, INKT, f, "mm")
    bewaar(blad, uit)


FAMILIE = [
    ("een andere eerste letter: een ander lijf", "miep niep wiep giep siep tiep".split()),
    ("een andere klinker: een andere kleur, andere ogen en een andere mond", "baap beep boop biep boep buup".split()),
    ("een andere laatste letter: iets anders op zijn kop of aan zijn staart", "duut duuk duus duum duuf duul".split()),
    ("steeds een letter erbij: steeds groter", "u uu suu suup snuup snuupt".split())]


def familie():
    """Woorden die op elkaar lijken geven beestjes die op elkaar lijken."""
    s, r, breed, hoog = 4, 10, 60, 55
    b, h, kop = breed * s, hoog * s + 46, 52
    blad = Image.new("RGBA", (6 * (b + r) + r, len(FAMILIE) * (h + r + kop) + r), BLAD + (255,))
    t = ImageDraw.Draw(blad)
    alles = teken([w for _, ws in FAMILIE for w in ws])
    for j, (zin, ws) in enumerate(FAMILIE):
        y = r + j * (h + r + kop)
        t = ImageDraw.Draw(blad)
        t.text((r + 6, y + kop // 2), zin, INKT, lettertype(26), "lm")
        for i, w in enumerate(ws):
            x = r + i * (b + r)
            ImageDraw.Draw(blad).rounded_rectangle([x, y + kop, x + b - 1, y + kop + h - 1], 14, fill=VAKJES[i % 2])
            zet(blad, alles[j * 6 + i], x + (breed // 2 + 2) * s, y + kop + (hoog - 8) * s, s)
            ImageDraw.Draw(blad).text((x + b // 2, y + kop + hoog * s + 16), w, INKT, lettertype(30), "mm")
    bewaar(blad, "pluis-familie.png")


def houdingen():
    """Alle houdingen van een paar beestjes."""
    ws, s, r = "miep zoot daan boek seng teech".split(), 3, 8
    breed, hoog, links = 56, 58, 0
    b, h, kop = breed * s, hoog * s, 34
    blad = Image.new("RGBA", (len(STANDEN) * (b + 2) + r * 2, len(ws) * (h + r) + kop + r), BLAD + (255,))
    alles = teken(ws, STANDEN)
    t = ImageDraw.Draw(blad)
    for i, n in enumerate(STANDEN):
        if n.endswith("#0"):
            t.text((r + i * (b + 2) + 6, kop // 2 + 2), n[:-2], INKT, lettertype(22), "lm")
    for j, w in enumerate(ws):
        for i, n in enumerate(STANDEN):
            x, y = r + i * (b + 2), kop + j * (h + r)
            ImageDraw.Draw(blad).rectangle([x, y, x + b - 1, y + h - 1], fill=VAKJES[sum(1 for q in STANDEN[:i + 1] if q.endswith("#0")) % 2])
    for j, w in enumerate(ws):
        for i, n in enumerate(STANDEN):
            zet(blad, alles[j * len(STANDEN) + i], r + i * (b + 2) + (breed // 2 + 3) * s, kop + j * (h + r) + (hoog - 8) * s, s)
    bewaar(blad, "pluis-houdingen.png")


LOS = os.path.join(WORTEL, "spellen", "los", "spel")


def dier(vel, naam):
    """Een beeldje van een dier uit Los: [beeld, dx, dy]."""
    j = json.load(open(os.path.join(LOS, "beeld", "dieren", vel + ".json")))["platen"][naam]
    i = Image.open(os.path.join(LOS, "beeld", "dieren", vel + ".png")).convert("RGBA")
    return i.crop((j["x"], j["y"], j["x"] + j["b"], j["y"] + j["h"])), j["dx"], j["dy"]


def toneel(wie, vak=(0, 168, 270, 360)):
    """Zet [x, y, beeld, dx, dy] op volgorde van diepte bij de plas van Los."""
    b = Image.open(os.path.join(LOS, "plekken", "plas", "achter.png")).convert("RGBA")
    laag = Image.new("RGBA", b.size)
    t = ImageDraw.Draw(laag)
    for x, y, i, dx, dy in wie:
        t.ellipse([x - 16, y - 4, x + 11, y + 5], fill=(74, 66, 104, 66))
    b.alpha_composite(laag)
    for x, y, i, dx, dy in sorted(wie, key=lambda q: q[1]):
        l = Image.new("RGBA", b.size)
        l.paste(i, (round(x) + dx, round(y) + dy))
        b.alpha_composite(l)
    return b.crop(vak)


def plas():
    """Een stel pluisjes naast Punt en Vos: horen ze in deze wereld?"""
    ws = "miep zoot daan boek seng teech duum peis".split()
    b = teken(ws)
    wie = [(48, 262), (124, 262), (226, 306), (196, 338), (44, 318), (112, 346), (244, 348), (86, 292)]
    wie = [(x, y, b[i], -VOETX, -VOETY) for i, (x, y) in enumerate(wie)]
    wie += [(150, 302) + dier("egel@punt", "egel@punt/rust/3"), (192, 252) + dier("vos", "vos/rust/3")]
    i = toneel(wie)
    bewaar(i.resize((i.width * 5, i.height * 5), Image.NEAREST), "pluis-plas.png")


def beweegt():
    """Een bewegend plaatje van zes tellen: lopen, springen, slapen, en blozend wegrennen en weer terugkomen."""
    ws = "miep zoot daan boek seng teech".split()
    st = [s + "/%d" % k for s in STANDEN for k in range(4)]
    b = teken(ws, st)
    def i(w, stand, kijkt=0): return b[ws.index(w) * len(st) + st.index("%s/%d" % (stand, kijkt))]
    punt, vos = dier("egel@punt", "egel@punt/rust/3"), dier("vos", "vos/rust/3")
    beelden = []
    for n in range(72):                                         # 12 per tel
        adem = "staan#%d" % (n // 6 % 2)
        wie = [(176, 298) + punt, (192, 250) + vos]
        def erbij(w, x, y, stand, kijkt=0): wie.append((x, y, i(w, stand, kijkt), -VOETX, -VOETY))
        # miep staat, knippert, en springt twee keer van plezier
        erbij("miep", 48, 262, ["blij#0", "blij#0", "blij#1", "blij#1", "blij#1", "blij#0"][n % 6] if 30 <= n < 48 else ("knipper#0" if n in (10, 11, 60) else adem))
        # zoot loopt naar rechtsonder en weer terug: op de terugweg zie je zijn rug
        u = n if n < 36 else 71 - n
        erbij("zoot", 78 + u * 1.5, 292 + u * 0.75, "lopen#%d" % (n // 2 % 4), 0 if n < 36 else 2)
        erbij("daan", 226, 306, "slapen#%d" % (n // 12 % 2))
        erbij("boek", 196, 344, "knipper#0" if n in (22, 23, 51) else ("staan#%d" % ((n + 3) // 6 % 2)), 3)
        erbij("teech", 246, 346, ["blij#0", "blij#1", "blij#1", "blij#0"][n % 4] if 6 <= n < 18 else ("staan#%d" % ((n + 4) // 6 % 2)), 3)
        # seng wordt verlegen, rent weg, en komt weer terug
        if n < 14: erbij("seng", 44, 322, adem)
        elif n < 24: erbij("seng", 44, 322, "verlegen#0")
        elif n < 34: erbij("seng", 44, 322, "verlegen#1")
        elif n < 48: erbij("seng", 44 - (n - 34) * 6, 322 + (n - 34) * 1.5, "weg#%d" % (n // 2 % 2), 3)
        elif n >= 54: erbij("seng", -12 + (n - 54) * 3.3, 322, "lopen#%d" % (n // 2 % 4), 0)
        t = toneel(wie)
        beelden.append(t.resize((t.width * 3, t.height * 3), Image.NEAREST).convert("RGB"))
    pal = beelden[0].quantize(255, dither=Image.Dither.NONE)
    beelden = [q.quantize(palette=pal, dither=Image.Dither.NONE) for q in beelden]
    pad = os.path.join(FOTO, "pluis-beweegt.gif")
    beelden[0].save(pad, save_all=True, append_images=beelden[1:], duration=83, loop=0, optimize=True, disposal=1)
    print("klaar:", os.path.relpath(pad, WORTEL), beelden[0].size, os.path.getsize(pad) // 1024, "kB")


def bewaar(blad, uit):
    pad = uit if os.sep in uit else os.path.join(FOTO, uit)
    blad.convert("RGB").save(pad, optimize=True)
    print("klaar:", os.path.relpath(pad, WORTEL), blad.size)


if __name__ == "__main__":
    a = sys.argv[1:] or ["zestig", "namen", "familie", "houdingen", "plas", "beweegt"]
    if a[0] == "woorden":
        rooster(a[2:], 6, 4, os.path.abspath(a[1]))
        sys.exit()
    if "zestig" in a: rooster(ZESTIG, 6, 4, "pluis.png")
    if "namen" in a: rooster(NAMEN, 4, 6, "pluis-namen.png", tekst=42)
    if "familie" in a: familie()
    if "houdingen" in a: houdingen()
    if "plas" in a: plas()
    if "beweegt" in a: beweegt()
