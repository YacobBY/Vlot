# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat zaak 3 (Gisteren is er niets gebeurd) uit de kast van Vlot gebruikt: de plekken schuur, remise, fonteinhof en beverwerk, en het vel met de trambaan
   (kast/beeld/klopt_tram, getekend in gereedschap/kunst/onderdelen/klopt_tram.gd).
   python3 gereedschap/kunst/klopt/tram.py      (vanuit spellen/klopt)"""
import json, os, shutil
hier = os.path.dirname(os.path.abspath(__file__)); spel = os.path.join(hier, "..", "..", "..", "spel"); kast = os.path.join(hier, "..", "..", "..", "..", "..", "kast")
I = json.load(open(f"{spel}/plekken/index.json")); som = 0
for p in ("schuur", "remise", "fonteinhof", "beverwerk"):
    os.makedirs(f"{spel}/plekken/{p}", exist_ok=True); F = os.listdir(f"{kast}/plekken/{p}")
    for f in F: shutil.copy(f"{kast}/plekken/{p}/{f}", f"{spel}/plekken/{p}/{f}"); som += os.path.getsize(f"{spel}/plekken/{p}/{f}")
    d = json.load(open(f"{spel}/plekken/{p}/plek.json"))
    I["plekken"][p] = {"naam": d["naam"], "gebied": d["gebied"], "binnen": d["binnen"], "maat": d["maat"], "uitgangen": [u["naar"] for u in d.get("uitgangen", [])], "avond": "avond.png" in F, "voor": "voor.png" in F, "dingen": "dingen.png" in F}
open(f"{spel}/plekken/index.json", "w").write('{"plekken":{\n' + ",\n".join(f' "{k}":{json.dumps(v, ensure_ascii=False, separators=(",", ":"))}' for k, v in sorted(I["plekken"].items())) + "\n}}\n")
for e in (".png", ".json"): shutil.copy(f"{kast}/beeld/klopt_tram{e}", f"{spel}/beeld/klopt_tram{e}"); som += os.path.getsize(f"{spel}/beeld/klopt_tram{e}")
for e in (".png", ".json"): shutil.copy(f"{kast}/beeld/dieren/schildpad@zonderpet{e}", f"{spel}/beeld/dieren/schildpad@zonderpet{e}"); som += os.path.getsize(f"{spel}/beeld/dieren/schildpad@zonderpet{e}")
print("zaak 3:", som // 1024, "KB")
