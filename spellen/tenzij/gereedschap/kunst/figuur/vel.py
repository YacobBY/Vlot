# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt van de losse plaatjes van bak_jij.gd een vel:  python3 vel.py <map> <uit/jij>   Gelijke plaatjes staan er een keer in. `anker`: waar de dingen horen, per kant (0 en 1 naar rechts, 2 en 3 gespiegeld)."""
import glob, json, os, sys
from PIL import Image
m, uit = sys.argv[1], sys.argv[2]
beeld, naam, anker = {}, {}, {}
for f in sorted(glob.glob(m + "/*.json")):
    n = os.path.basename(f)[:-5]; j = json.load(open(f))
    for r in "03":
        i = Image.open(f"{m}/{n}.{r}.png").convert("RGBA"); k = (i.size, i.tobytes())
        beeld.setdefault(k, i); naam[f"jij/{n}/{r}"] = (k, j[r])
    naam[f"jij/{n}/1"] = naam[f"jij/{n}/0"]; naam[f"jij/{n}/2"] = naam[f"jij/{n}/3"]
    anker["jij/" + n] = {p: [q, q, [-q[0], q[1]], [-q[0], q[1]]] for p, q in j["anker"].items()}
B, x, y, rij, plek = 720, 1, 1, 0, {}
for k, i in sorted(beeld.items(), key=lambda q: -q[1].height):
    if x + i.width + 1 > B: x = 1; y += rij + 1; rij = 0
    plek[k] = (x, y); x += i.width + 1; rij = max(rij, i.height)
g = Image.new("RGBA", (B, y + rij + 1), (0, 0, 0, 0))
for k, i in beeld.items(): g.paste(i, plek[k])
g.save(uit + ".png", optimize=True)
p = {n: {"x": plek[k][0], "y": plek[k][1], "b": k[0][0], "h": k[0][1], "dx": d[0], "dy": d[1]} for n, (k, d) in sorted(naam.items())}
json.dump({"rollen": {"jij": {"dier": "jij", "pak": "", "loop": [1.5, 0.3, 1.8]}}, "anker": anker, "platen": p}, open(uit + ".json", "w"))
print(len(beeld), "plaatjes", g.size, os.path.getsize(uit + ".png") // 1024, "kB")
