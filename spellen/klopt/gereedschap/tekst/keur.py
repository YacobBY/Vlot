# SPDX-License-Identifier: GPL-3.0-or-later
"""Bestaat elke zin die een hoofdstukje laat zeggen, en elk vel dat het laat lezen? En praat Haak altijd tussen haakjes?   python3 gereedschap/tekst/keur.py"""
import glob, json, os, re, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
z = json.load(open("spel/verhaal/zinnen.json"))["zinnen"]; fout = []
vellen = {os.path.basename(f)[:-5]: json.load(open(f)) for f in glob.glob("spel/verhaal/vellen/*.json")}
dingen = {d["id"] for q in glob.glob("spel/plekken/*/plek.json") for d in json.load(open(q))["dingen"]}
for f in sorted(glob.glob("spel/verhaal/*.gd")):
    s = open(f).read()
    for deel in re.findall(r'\.zeg\((\[[^\]]*\]|"[^"]+")\)', s) + re.findall(r'"(?:stroken_)?hints": \[(.*?)\]', s, re.S):
        for i in re.findall(r'"([a-z_0-9]+)"', deel):
            if i not in z and "_" in i and i not in dingen: fout.append(f"{f}: zin {i}")
    for i in re.findall(r'(?:lees_vel|in_versie|leg_versie|losse_strook|zoek|probeer)\("([a-z_0-9]+)"', s):
        if i not in vellen and not i.endswith("_"): fout.append(f"{f}: vel {i}")
for n, v in vellen.items():
    for q in v.get("zinnen", []):
        for i in ([q["haak"]] if "haak" in q else []) + q.get("letterlijk", []):
            if i not in z: fout.append(f"vel {n}: zin {i}")
for k, v in z.items():
    if v["wie"] == "haak" and k != "klopt" and not re.fullmatch(r"\(.*\)", v["tekst"]): fout.append(f"Haak zonder haakjes: {k}")
print("\n".join("FOUT  " + f for f in fout) or f"goed  zinnen ({len(z)} zinnen, {len(vellen)} vellen)"); sys.exit(bool(fout))
