# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat verhaal 3 (De race met driehonderd regels) uit de kast van Vlot gebruikt: de plekken letterpad en startsteiger, een paar dieren, en losse plaatjes, samen in een vel: spel/beeld/spul3
   (Platen.plaat("spul", "r_pet") vindt het zelf; "r_pet#boven" is hoe het boven je hoofd zit).
   python3 gereedschap/kunst/race.py      (vanuit spellen/tenzij; nodig: Pillow)"""
import json, os, shutil
from PIL import Image
hier = os.path.dirname(os.path.abspath(__file__)); spel = os.path.join(hier, "..", "..", "spel"); kast = os.path.join(hier, "..", "..", "..", "..", "kast")
for p in ("letterpad", "startsteiger"):
    os.makedirs(f"{spel}/plekken/{p}", exist_ok=True)
    for f in os.listdir(f"{kast}/plekken/{p}"): shutil.copy(f"{kast}/plekken/{p}/{f}", f"{spel}/plekken/{p}/{f}")
    d = json.load(open(f"{spel}/plekken/{p}/plek.json")); I = json.load(open(f"{spel}/plekken/index.json"))
    I["plekken"][p] = {"naam": d["naam"], "gebied": d["gebied"], "binnen": d["binnen"], "maat": d["maat"], "uitgangen": [u["naar"] for u in d.get("uitgangen", [])], "avond": True, "voor": False, "dingen": True}
    open(f"{spel}/plekken/index.json", "w").write('{"plekken":{\n' + ",\n".join(f' "{k}":{json.dumps(v, ensure_ascii=False, separators=(",", ":"))}' for k, v in sorted(I["plekken"].items())) + "\n}}\n")
for d in ("oudeuil", "raaf@zonderbril", "reiger@tweebenen", "meeuw@toga"):
    for soort in ("dieren", "portretten"):
        for e in (".png", ".json"):
            if os.path.exists(f"{kast}/beeld/{soort}/{d}{e}"): shutil.copy(f"{kast}/beeld/{soort}/{d}{e}", f"{spel}/beeld/{soort}/{d}{e}")
def vel(pad): return json.load(open(pad + ".json"))["platen"], Image.open(pad + ".png").convert("RGBA")
V = {n: vel(f"{kast}/beeld/{n}") for n in ("tenzij_spul", "tas7", "tas7b", "tas7c")} | {"start": vel(f"{kast}/plekken/startsteiger/dingen")}
def knip(v, n): q = V[v][0][n]; return V[v][1].crop((q["x"], q["y"], q["x"] + q["b"], q["y"] + q["h"])), q["dx"], q["dy"]
P = {}
for v, l in {"tas7": ["trompet", "raket", "krijt", "tomaat", "touw"], "tas7b": ["pet", "badkuip", "veer"], "tas7c": ["geitenbel", "soldaatje", "vlag", "vlag_nat", "pakje", "zakdoek", "sok", "trui", "meetlint", "regel_een", "brilletje", "boekje", "petje"]}.items():
    for n in l:
        P["r_" + n] = knip(v, n); P[f"r_{n}#boven"] = knip(v, n + "#boven")
for n in ("petje", "brilletje", "boekje"): P[f"r_{n}_klein"] = knip("tas7c", n + "#tas")
for n in ["startnummer", "startvlag#0", "startvlag#1", "waterkring#0", "waterkring#1", "waterkring_breed#0", "waterkring_breed#1"] + [f"klapbord{i}{w}#{h}" for i in (1, 2, 3) for w in ("", "_midden", "_ver") for h in ("voor", "half", "achter", "scheef")]: P["r_" + n] = knip("tenzij_spul", n)
for n in ["badkuip#kar", "badkuip#kareend", "schilderij#klein", "schilderij#groot"]: P["r_" + n.replace("#", "_")] = knip("start", n)
# een hand vol e's: wat er in de Laan vol a, i, o, u uit je zinnen valt
e = ["01110", "10001", "11111", "10000", "01111"]
def letter(k, om=False):
    w = Image.new("RGBA", (12, 12)); r = Image.new("RGBA", (12, 12))
    for y, l in enumerate(e):
        for x, c in enumerate(l):
            if c == "1": w.paste(k, (1 + x * 2, 1 + y * 2, 3 + x * 2, 3 + y * 2))
    a = w.getchannel("A")
    for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        q = Image.new("L", (12, 12)); q.paste(a, (dx, dy)); r.paste((75, 63, 82, 255), (0, 0), q)
    r.alpha_composite(w); return r.transpose(Image.ROTATE_90) if om else r
w = Image.new("RGBA", (30, 22)); [w.alpha_composite(letter(k, o), (x, y)) for k, o, x, y in (((246, 212, 120, 255), False, 1, 9), ((240, 150, 120, 255), True, 16, 10), ((140, 196, 190, 255), False, 9, 0))]; P["r_ees"] = (w, -15, -11)
P["r_e"] = (letter((246, 212, 120, 255)), -6, -11)
B = 512; x = y = rij = 0; J = {}; L = sorted(P.items(), key=lambda q: -q[1][0].height)
for n, (im, dx, dy) in L:
    if x + im.width + 2 > B: x, y, rij = 0, y + rij + 2, 0
    J[n] = dict(x=x, y=y, b=im.width, h=im.height, dx=dx, dy=dy); x += im.width + 2; rij = max(rij, im.height)
W = Image.new("RGBA", (B, y + rij)); [W.paste(im, (J[n]["x"], J[n]["y"])) for n, (im, _, _) in L]; W.save(f"{spel}/beeld/spul3.png", optimize=True)
json.dump({"platen": J}, open(f"{spel}/beeld/spul3.json", "w"), ensure_ascii=False, indent=0); print(len(P), "plaatjes,", W.size)
