# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat verhaal 2 (Artikel 9) uit de kast van Vlot gebruikt: de plekken sluiskade en sluisdeur, de dieren die duwen, en losse plaatjes, samen in een vel: spel/beeld/spul2 (Platen.plaat("spul", "k_kaart") vindt het zelf).
   python3 gereedschap/kunst/kade.py      (vanuit spellen/tenzij; nodig: Pillow)"""
import json, os, shutil
from PIL import Image
hier = os.path.dirname(os.path.abspath(__file__)); spel = os.path.join(hier, "..", "..", "spel"); kast = os.path.join(hier, "..", "..", "..", "..", "kast")
for p in ("sluiskade", "sluisdeur"):
    os.makedirs(f"{spel}/plekken/{p}", exist_ok=True)
    for f in os.listdir(f"{kast}/plekken/{p}"): shutil.copy(f"{kast}/plekken/{p}/{f}", f"{spel}/plekken/{p}/{f}")
    d = json.load(open(f"{spel}/plekken/{p}/plek.json")); I = json.load(open(f"{spel}/plekken/index.json"))
    I["plekken"][p] = {"naam": d["naam"], "gebied": d["gebied"], "binnen": d["binnen"], "maat": d["maat"], "uitgangen": [u["naar"] for u in d.get("uitgangen", [])], "avond": True, "voor": False, "dingen": True}
    open(f"{spel}/plekken/index.json", "w").write('{"plekken":{\n' + ",\n".join(f' "{k}":{json.dumps(v, ensure_ascii=False, separators=(",", ":"))}' for k, v in sorted(I["plekken"].items())) + "\n}}\n")
for d in ("bever@sluis", "bever@duwt", "wezel@open", "wezel@duwt", "otter@duwt", "raaf@duwt", "raaf@emmer", "reiger@duwt", "schildpad@duwt"):
    for soort in ("dieren", "portretten"):
        for e in (".png", ".json"):
            if os.path.exists(f"{kast}/beeld/{soort}/{d}{e}"): shutil.copy(f"{kast}/beeld/{soort}/{d}{e}", f"{spel}/beeld/{soort}/{d}{e}")
def vel(naam, map_=kast + "/beeld"): return json.load(open(f"{map_}/{naam}.json"))["platen"], Image.open(f"{map_}/{naam}.png").convert("RGBA")
V = {n: vel(n) for n in ("tenzij_spul", "tas7", "tas7c")} | {"spul": vel("spul", spel + "/beeld")}
def knip(v, n): q = V[v][0][n]; return V[v][1].crop((q["x"], q["y"], q["x"] + q["b"], q["y"] + q["h"])), q["dx"], q["dy"]
P = {}
for n in ["steenplaat#mos", "steenplaat#half", "steenplaat#schoon", "kaart", "punaise#rood", "punaise#geel", "punaise#blauw", "punaise#groen", "roestgat", "putjes", "voering#leeg", "planken#1", "planken#2", "planken#3",
          "briefje_veer#voor", "briefje_veer#wieg", "briefje_veer#draai", "briefje_veer#achter", "biljet#groot", "biljet#klein"]: P["k_" + n] = knip("tenzij_spul", n)
for n in ["bundel", "bordje_oud", "bordje", "zuidwester", "zuidwester#boven", "emmertje", "emmertje#boven", "punaises", "kaartrol"]: P["k_" + n] = knip("tas7c", n)
P["k_emmer#boven"] = knip("tas7", "emmer#boven")
im, dx, dy = knip("spul", "emmer"); w = Image.new("RGBA", (im.width * 2 + 3, im.height)); w.paste(im, (0, 0)); w.paste(im, (im.width + 3, 0)); P["k_emmers"] = (w, -w.width // 2, dy)      # twee emmers naast elkaar, om in te staan
im, dx, dy = knip("tenzij_spul", "steenplaat#mos"); k = im.resize((round(im.width * .3), round(im.height * .3)), Image.BOX); a = k.getchannel("A").point(lambda x: 255 if x > 127 else 0); k.putalpha(a); P["k_steenplaat#klein"] = (k, -k.width // 2, -k.height // 2)
B = 512; x = y = rij = 0; J = {}; L = sorted(P.items(), key=lambda q: -q[1][0].height)
for n, (im, dx, dy) in L:
    if x + im.width + 2 > B: x, y, rij = 0, y + rij + 2, 0
    J[n] = dict(x=x, y=y, b=im.width, h=im.height, dx=dx, dy=dy); x += im.width + 2; rij = max(rij, im.height)
W = Image.new("RGBA", (B, y + rij)); [W.paste(im, (J[n]["x"], J[n]["y"])) for n, (im, _, _) in L]; W.save(f"{spel}/beeld/spul2.png", optimize=True)
json.dump({"platen": J}, open(f"{spel}/beeld/spul2.json", "w"), ensure_ascii=False, indent=0); print(len(P), "plaatjes,", W.size)
