# SPDX-License-Identifier: GPL-3.0-or-later
"""Neemt uit de geluidenkast van Vlot (kast/geluid, zelf gemaakt met gereedschap/geluid/) wat dit spel vraagt, en niets meer. Draai het na een nieuw geluid in de code:
   python3 gereedschap/geluid.py      (vanuit spellen/tenzij)
Een naam telt als hij ergens als tekst in de code of de gegevens staat; van een geluid met _1, _2 gaan ze allemaal mee."""
import glob, json, os, re, shutil
hier = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); kast = os.path.join(hier, "..", "..", "kast", "geluid"); doel = os.path.join(hier, "spel", "geluid")
tekst = "".join(open(f).read() for f in glob.glob(hier + "/spel/**/*.gd", recursive=True) + glob.glob(hier + "/spel/regels/*.json") + glob.glob(hier + "/spel/plekken/*/plek.json"))
woorden = set(re.findall(r'"([a-z_0-9]+)"', tekst)) | {"glinster", "poef", "stap_hout", "stap_steen", "stap_gras"}
L, oud = json.load(open(kast + "/lijst.json")), json.load(open(doel + "/lijst.json"))
g, weg, mee = {}, 0, 0
def bestanden(map_, n): return sorted(f for f in glob.glob(f"{map_}/{n}*.ogg") if re.fullmatch(re.escape(n) + r"(_\d+)?\.ogg", os.path.basename(f)))
for n in sorted(set(L["geluiden"]) | set(oud["geluiden"])):
    bron = bestanden(kast, n)
    if not (n in woorden or any(w.startswith(n + "_") and w[len(n) + 1:].isdigit() for w in woorden)): continue
    g[n] = L["geluiden"].get(n, oud["geluiden"].get(n))
    for f in bron: shutil.copy(f, doel); mee += 1
blijft = {os.path.basename(f) for n in g for f in bestanden(doel, n)}
os.makedirs(hier + "/tmp/geluid-over", exist_ok=True)
for f in glob.glob(doel + "/*.ogg"):
    if os.path.basename(f) not in blijft:
        for e in ("", ".import"):
            if os.path.exists(f + e): os.replace(f + e, hier + "/tmp/geluid-over/" + os.path.basename(f) + e)
        weg += 1
s = {n: d for n, d in {**oud["sfeer"], **L["sfeer"]}.items() if n in woorden}
for n in s:
    if os.path.exists(f"{kast}/sfeer/{n}.ogg"): shutil.copy(f"{kast}/sfeer/{n}.ogg", doel + "/sfeer/")
for f in glob.glob(doel + "/sfeer/*.ogg"):
    if os.path.basename(f)[:-4] not in s:
        for e in ("", ".import"):
            if os.path.exists(f + e): os.replace(f + e, hier + "/tmp/geluid-over/sfeer_" + os.path.basename(f) + e)
json.dump({**L, "geluiden": g, "sfeer": s}, open(doel + "/lijst.json", "w"), ensure_ascii=False, indent=0)
print(len(g), "geluiden,", len(s), "lagen;", weg, "over")
