#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""erbij.py [spel ...]: welke geluiden vraagt een spel (in de code, en in plekken/*/plek.json) die het niet heeft? Wat in kast/geluid ligt komt erbij, met de regel in geluid/lijst.json. Zonder namen: Hup, Klopt, Tenzij en Bron.
Los heeft zijn eigen map en staat op zichzelf: `erbij.py los` doet hem ook."""
import glob, json, os, re, shutil, sys
W = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."); os.chdir(W)
KAST = json.load(open("kast/geluid/lijst.json"))
def zonder(n): return re.sub(r"_\d+$", "", n)
def gevraagd(g):
    uit = {}
    for f in glob.glob(f"spellen/{g}/spel/**/*.gd", recursive=True) + glob.glob(f"spellen/{g}/spel/plekken/**/*.json", recursive=True):
        t = re.sub(r"(?m)^\s*#.*$", "", open(f, encoding="utf-8").read()); n = re.findall(r'"(?:geluid|sfeer)":\s*"([a-z_0-9]+)"', t)
        if f.endswith(".gd"): n += re.findall(r'(?:Geluid\.(?:speel|toon|lus|sfeer|een)|\bhoor|\bspeelt)\("([a-z_0-9]+)"', t) + re.findall(r'\["([a-z_]+)", "[a-z]+", (?:true|false)\]', t)
        for q in n: uit.setdefault(q, set()).add(os.path.basename(os.path.dirname(f)) + "/" + os.path.basename(f))
    return uit
for g in sys.argv[1:] or ["hup", "klopt", "tenzij", "bron"]:
    M = f"spellen/{g}/spel/geluid"; tekst = open(M + "/lijst.json").read(); L = json.loads(tekst); heb = set()
    for f in glob.glob(M + "/**/*.ogg", recursive=True): b = os.path.basename(f)[:-4]; heb |= {b, zonder(b)}
    m = re.search(r"const OOK := \{(.*?)\}", open(f"spellen/{g}/spel/kern/geluid.gd").read(), re.S); ook = dict(re.findall(r'"([a-z_]+)": "([a-z_]+)"', m.group(1))) if m else {}
    erbij, niet = [], []
    for q, waar in sorted(gevraagd(g).items()):
        n = ook.get(q, q)
        if n in heb: continue
        sfeer = f"kast/geluid/sfeer/{n}.ogg"; los = [f for f in sorted(glob.glob(f"kast/geluid/{zonder(n)}*.ogg")) if zonder(os.path.basename(f)[:-4]) == zonder(n)]
        if os.path.exists(sfeer) and zonder(n) in KAST.get("sfeer", {}): os.makedirs(M + "/sfeer", exist_ok=True); shutil.copy(sfeer, M + "/sfeer/"); L.setdefault("sfeer", {})[n] = KAST["sfeer"][n]; erbij.append("sfeer/" + n)
        elif los:
            for f in los: shutil.copy(f, M)
            L["geluiden"][zonder(n)] = KAST["geluiden"].get(zonder(n), ["ding", len(los)]); erbij.append(zonder(n))
        elif n != q and os.path.exists(f"kast/geluid/{q}.ogg"): shutil.copy(f"kast/geluid/{q}.ogg", f"{M}/{n}.ogg"); L["geluiden"][n] = KAST["geluiden"].get(q, ["ding", 1]); erbij.append(f"{n} (= {q})")      # het spel noemt hem anders (OOK)
        else: niet.append(f"{q} ({', '.join(sorted(waar)[:2])})")
    if erbij:
        ind = 1 if tekst.startswith('{\n "') else 0 if tekst.startswith('{\n"') else None
        json.dump(L, open(M + "/lijst.json", "w"), ensure_ascii=False, indent=ind)
    print(f"{g}: erbij {len(erbij)}: {' '.join(erbij) or '-'} | nergens: {'; '.join(niet) or '-'}")
