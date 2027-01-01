#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Zoekt de dieren bij elkaar die in de spelletjes van Hup meedoen, alleen de houdingen die daar gebruikt worden, en zet ze in een eigen vel:
  python3 gereedschap/kunst/spelletjes/dieren.py        -> spel/spelletjes/beeld/dieren.png en .json
De tekeningen zijn van de kast van Vlot en van Leesspel (zelfde licentie)."""
import json, os
from PIL import Image
HIER = os.path.dirname(os.path.abspath(__file__)); HUP = os.path.abspath(HIER + "/../../.."); REEKS = os.path.abspath(HUP + "/../..")
KAST, LEES = REEKS + "/kast/beeld/dieren/", os.path.realpath(REEKS + "/spellen/leesspel") + "/spel/beeld/"
GEWOON = "rust knipper kijk blijA blijB juichA juichB praatA praatB"
WIE = {   # naam: (vel, naam daarin, houdingen, kanten)
    "krul": (KAST + "krul", "krul", GEWOON + " loopA loopB loopM schrikA schrikB klopA klopB hap1 hap2 wijs sip zit binnenA binnenB binnenM slaaptA slaaptB wuifA wuifB", "0123"),
    "eend": (KAST + "eend", "eend", GEWOON + " drijftA drijftB drijft_praatA drijft_praatB duikA duikB luisterA luisterB schrikA loopA loopB loopM", "03"),
    "geit": (KAST + "geit", "geit", GEWOON + " kauwtA kauwtB hapA hapB hap1 hap2 loopA loopB loopM schrikA wijs zit", "03"),
    "haas": (KAST + "haas", "haas", GEWOON + " ratelA ratelB renA renB hijgA hijgB", "03"),
    "kat": (LEES + "dieren/poes", "poes", GEWOON + " zit loopA loopB", "03"),
    "muis": (LEES + "dieren/muis", "muis", GEWOON + " loopA loopB", "03"),
    "olifant": (LEES + "dieren/olifant", "olifant", GEWOON, "03"),
    "haan": (KAST + "haan", "haan", GEWOON + " kraaitA kraaitB", "03"),
    "vos": (KAST + "vos", "vos", GEWOON, "03"),
    "vogel": (LEES + "dieren/vogel", "vogel", GEWOON, "03"),
    "kikker": (LEES + "dieren", "kikker", "rust knipper kwaak hurkt sprong", "03"),
}
if os.path.exists(KAST + "koe.json"): WIE["koe"] = (KAST + "koe", "koe", GEWOON + " kraaitA kraaitB", "03")
stuk, anker = {}, {}
for naam, (vel, daar, houdingen, kanten) in WIE.items():
    j = json.load(open(vel + ".json")); im = Image.open(vel + ".png").convert("RGBA")
    for h in houdingen.split():
        if h == "blij" and False: continue
        for k in kanten:
            q = j["platen"].get(f"{daar}/{h}/{k}")
            if q: stuk[f"{naam}/{h}/{k}"] = (im.crop((q["x"], q["y"], q["x"] + q["b"], q["y"] + q["h"])), q["dx"], q["dy"])
    for h in ("rust",):
        a = j.get("anker", {}).get(f"{daar}/{h}")
        if a: anker[naam] = a
# dezelfde tekening maar een keer
B, x, y, rij, platen, al = 1024, 1, 1, 0, {}, {}
plaats = []
for n in sorted(stuk, key=lambda n: -stuk[n][0].height):
    im, dx, dy = stuk[n]; sleutel = (im.size, im.tobytes())
    if sleutel not in al:
        if x + im.width + 1 > B: x, y, rij = 1, y + rij + 1, 0
        al[sleutel] = (x, y); plaats.append((im, x, y)); x += im.width + 1; rij = max(rij, im.height)
    px, py = al[sleutel]; platen[n] = {"x": px, "y": py, "b": im.width, "h": im.height, "dx": dx, "dy": dy}
uit = Image.new("RGBA", (B, y + rij + 1))
for im, px, py in plaats: uit.paste(im, (px, py))
pad = HUP + "/spel/spelletjes/beeld/dieren"
uit.quantize(256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(pad + ".png", optimize=True) if len(uit.getcolors(1 << 22) or []) <= 256 else uit.save(pad + ".png", optimize=True)
json.dump({"anker": anker, "platen": platen}, open(pad + ".json", "w"), indent=0)
print(len(platen), "platen,", len(plaats), "tekeningen,", uit.size, os.path.getsize(pad + ".png") // 1024, "KB")
