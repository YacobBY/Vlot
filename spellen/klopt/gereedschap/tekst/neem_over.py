# SPDX-License-Identifier: GPL-3.0-or-later
"""Neemt alle gesproken zinnen over uit verhalen/uitgeschreven/klopt-1.md, klopt-2.md en klopt-3.md (het JSON-blok onderaan), woord voor woord, en zet er het gezicht bij (GEVOEL hieronder).
   python3 gereedschap/tekst/neem_over.py        (vanuit spellen/klopt; schrijft spel/verhaal/zinnen.json)"""
import json, os, re
HIER = os.path.dirname(os.path.abspath(__file__)); WORTEL = os.path.join(HIER, "../../../..")
alle = {}
for zaak in (1, 2, 3):
    tekst = open(os.path.join(WORTEL, f"verhalen/uitgeschreven/klopt-{zaak}.md")).read()
    for blok in re.findall(r"```json\n(.*?)```", tekst, re.S):
        for k, v in json.loads(blok).items():
            assert k not in alle or alle[k]["tekst"] == v["tekst"], f"{k} staat in twee zaken, met een andere tekst"
            alle.setdefault(k, v)
GEVOEL = json.load(open(os.path.join(HIER, "gevoel.json")))
EXTRA = json.load(open(os.path.join(HIER, "extra.json")))      # een paar zinnen die het verhaal niet heeft en het spel wel nodig heeft
for k, v in EXTRA.items(): alle.setdefault(k, v)
for k, v in alle.items():
    for g, ids in GEVOEL.items():
        if k in ids: v["gevoel"] = g
uit = os.path.join(HIER, "../../spel/verhaal/zinnen.json")
json.dump({"uitleg": "Overgenomen uit verhalen/uitgeschreven/klopt-1.md, klopt-2.md en klopt-3.md met gereedschap/tekst/neem_over.py; verander het daar.", "zinnen": alle}, open(uit, "w"), ensure_ascii=False, indent=1)
print(len(alle), "zinnen;", sum(len(v["tekst"]) for v in alle.values()), "letters")
