# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet de gebakken bladen als webp in startblad/beeld/, en schrijft beeld/rivier.js met alle punten. Wordt aangeroepen door bak.sh."""
import json, os, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image

klad, doel, delen = sys.argv[1], sys.argv[2], sys.argv[3:]
beeld = os.path.join(doel, "beeld")
os.makedirs(beeld, exist_ok=True)
METHODE = int(os.environ.get("WEBP", "4"))          # 6 is iets kleiner en veel langzamer


def bewaar(naam, uit, alfa):
    im = Image.open(os.path.join(klad, naam + ".png")).convert("RGBA" if alfa else "RGB")
    pad = os.path.join(beeld, uit + ".webp")
    beste = None
    for m in {METHODE, 6 if METHODE > 4 else METHODE}:
        im.save(pad + ".nieuw", "WEBP", lossless=True, quality=100, method=m, exact=False)
        with open(pad + ".nieuw", "rb") as f:
            d = f.read()
        if beste is None or len(d) < len(beste):
            beste = d
    with open(pad + ".nieuw", "wb") as f:
        f.write(beste)
    os.replace(pad + ".nieuw", pad)
    return f"{uit} {len(beste) // 1024} kB"


werk = []
for d in delen:
    if d == "leven":
        werk.append(("leven", "leven", True))
    else:
        werk += [(f"{d}_dag", f"{d}-dag", False), (f"{d}_nacht", f"{d}-nacht", False), (f"{d}_water", f"{d}-water", True), (f"{d}_voor", f"{d}-voor", True)]
with ThreadPoolExecutor(4) as ex:
    print("  ".join(ex.map(lambda w: bewaar(*w), werk)))

# de zon en de maan los: dat is een knop
if "leven" in delen:
    vel = Image.open(os.path.join(klad, "leven.png")).convert("RGBA")
    pl = json.load(open(os.path.join(klad, "leven.json")))
    for n in ("zon", "maan"):
        q = pl[n + "#0"]
        vel.crop((q["x"], q["y"], q["x"] + q["b"], q["y"] + q["h"])).save(os.path.join(beeld, n + ".webp"), "WEBP", lossless=True, quality=100, method=6)

uit = {}
for d in ("staand", "liggend"):
    uit[d] = json.load(open(os.path.join(klad, d + ".json")))
uit["platen"] = {k: {a: int(b) for a, b in v.items()} for k, v in json.load(open(os.path.join(klad, "leven.json"))).items()}
for d in ("staand", "liggend"):
    uit[d]["rivier"] = [[int(round(a)), int(round(b)), round(c, 1)] for a, b, c in uit[d]["rivier"]]
with open(os.path.join(beeld, "rivier.js"), "w") as f:
    f.write("// Gemaakt door startblad/maak/bak.sh: waar alles staat op de kaart, in kunstpixels. Niet met de hand veranderen.\nwindow.RIVIER = ")
    f.write(json.dumps(uit, separators=(",", ":")))
    f.write(";\n")
print("samen", sum(os.path.getsize(os.path.join(beeld, f)) for f in os.listdir(beeld)) // 1024, "kB in beeld/")
