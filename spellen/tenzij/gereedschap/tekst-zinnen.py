# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt de gesproken zinnen uit het uitgeschreven verhaal (het JSON-blok onderaan) en zet ze, met die van de vrije straat (spel/verhaal/eigen.json), in spel/verhaal/zinnen.json.
   python3 gereedschap/tekst-zinnen.py      (vanuit spellen/tenzij)"""
import json, os, re
hier = os.path.dirname(os.path.abspath(__file__)); wortel = os.path.join(hier, "..", "..", ".."); uit = os.path.join(hier, "..", "spel", "verhaal")
zinnen = {}
for nr in (1, 2, 3):
    md = open(os.path.join(wortel, "verhalen", "uitgeschreven", f"tenzij-{nr}.md")).read()
    for blok in re.findall(r"```json\n(.*?)```", md, re.S): zinnen.update(json.loads(blok))
zinnen.update(json.load(open(os.path.join(uit, "eigen.json"))))
json.dump({"zinnen": zinnen}, open(os.path.join(uit, "zinnen.json"), "w"), ensure_ascii=False, indent=1)
print(len(zinnen), "zinnen")
