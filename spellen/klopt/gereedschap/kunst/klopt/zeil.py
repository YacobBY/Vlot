# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat zaak 2 (Zet hem nooit uit) uit de kast van Vlot gebruikt: Hamster, Wolf en Specht (met en zonder hun blad), Luiaard met zijn liggende houdingen, de portretten, en het vel met het ding
   onder het zeil (kast/beeld/klopt_ding, getekend in gereedschap/kunst/onderdelen/klopt_ding.gd). Van elk dier alleen de houdingen die Klopt laat zien: dat scheelt de helft.
   python3 gereedschap/kunst/klopt/zeil.py      (vanuit spellen/klopt; nodig: Pillow)"""
import json, os, shutil
from collections import Counter
from PIL import Image
hier = os.path.dirname(os.path.abspath(__file__)); spel = os.path.join(hier, "..", "..", "..", "spel", "beeld"); kast = os.path.join(hier, "..", "..", "..", "..", "..", "kast", "beeld")
GEWOON = {"rust", "knipper", "kijk", "sip", "loopA", "loopB", "loopM"} | {h + k for h in ("praat", "blij", "schrik", "wuif", "juich") for k in ("", "A", "B")}
ERBIJ = {"hamster": ["slikt", "kauwt", "slaapt"], "hamster@blad": ["slikt", "kauwt", "omhoog", "omhoog_praat"], "wolf": ["breit", "breit_praat", "breit_knipper", "wijs"], "wolf@blad": ["geeft"],
         "specht": ["hamert", "roffel", "wijs"], "specht@blad": ["geeft", "tikt"], "luiaard": ["hangt", "hangt_praat", "hangt_slaapt", "hangt_kijk", "hangt_knipper", "ligt", "ligt_praat", "ligt_knipper", "lig", "zit", "slaapt", "wijs"]}
def klein(im, pad):
    """Met een palet van 256 kleuren: een kleur die bijna niet voorkomt wordt de kleur die er het dichtst bij ligt."""
    T = Counter(im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata()); K = [k for k, _ in T.most_common(256)]; nr = {k: i for i, k in enumerate(K)}
    for k in T:
        if k not in nr: nr[k] = min(range(len(K)), key=lambda i: sum((a - b) ** 2 for a, b in zip(K[i], k)))
    p = Image.new("P", im.size); p.putdata([nr[q] for q in (im.get_flattened_data() if hasattr(im, "get_flattened_data") else im.getdata())])
    p.putpalette([c for k in K for c in k[:3]]); p.save(pad, optimize=True, transparency=bytes(k[3] for k in K))
def pak(naam, houd):
    J = json.load(open(f"{kast}/dieren/{naam}.json")); W = Image.open(f"{kast}/dieren/{naam}.png").convert("RGBA")
    P = {k: q for k, q in J["platen"].items() if k.split("/")[1] in houd}; L = {}                     # twee houdingen met hetzelfde beeld staan er een keer op
    for k, q in P.items(): L.setdefault((q["x"], q["y"], q["b"], q["h"]), []).append(k)
    B = 1024; x = y = rij = 0; waar = {}
    for v in sorted(L, key=lambda v: -v[3]):
        if x + v[2] + 1 > B: x, y, rij = 0, y + rij + 1, 0
        waar[v] = (x, y); x += v[2] + 1; rij = max(rij, v[3])
    uit = Image.new("RGBA", (B, y + rij))
    for v, p in waar.items():
        uit.paste(W.crop((v[0], v[1], v[0] + v[2], v[1] + v[3])), p)
        for k in L[v]: P[k] = P[k] | {"x": p[0], "y": p[1]}
    J["platen"] = P; J["anker"] = {k: a for k, a in J.get("anker", {}).items() if k in P or "/" not in k}
    klein(uit.crop((0, 0, max(p[0] + v[2] for v, p in waar.items()), uit.height)), f"{spel}/dieren/{naam}.png")
    json.dump(J, open(f"{spel}/dieren/{naam}.json", "w"), ensure_ascii=False, separators=(",", ":"))
    return os.path.getsize(f"{spel}/dieren/{naam}.png")
som = sum(pak(n, GEWOON | {h + k for h in e for k in ("", "A", "B", "M")}) for n, e in ERBIJ.items())
for v in ["klopt_ding"] + [f"portretten/{d}" for d in ("hamster", "wolf", "specht")]:
    for e in (".png", ".json"): shutil.copy(f"{kast}/{v}{e}", f"{spel}/{v}{e}")
    som += os.path.getsize(f"{spel}/{v}.png")
print("zaak 2:", som // 1024, "KB")
