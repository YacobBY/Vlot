#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt de plekken van de spelletjes opnieuw uit de kast, en kijkt of elk ding dat een spelletje erin zoekt er nog is:   python3 gereedschap/spelletjes/platen.py [haal]
Een tekenaar kan een plaat een andere naam geven; dan zegt dit script het, voor een kind een gat in de straat ziet."""
import json, os, re, shutil, sys
W = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); KAST = os.path.join(W, '..', '..', 'kast', 'plekken'); DOEL = os.path.join(W, 'spel', 'spelletjes', 'plekken'); fout = 0
bron = ''.join(open(os.path.join(m, f)).read() for m, _, fs in os.walk(os.path.join(W, 'spel', 'spelletjes')) for f in fs if f.endswith('.gd'))
for plek in sorted(os.listdir(DOEL)):
    if 'haal' in sys.argv[1:]:
        for f in ('achter.png', 'boven.png', 'dingen.png', 'dingen.json', 'plek.json'): shutil.copyfile(os.path.join(KAST, plek, f), os.path.join(DOEL, plek, f))
    platen = json.load(open(os.path.join(DOEL, plek, 'dingen.json')))['platen']; p = json.load(open(os.path.join(DOEL, plek, 'plek.json'))); dingen = {d['id'] for d in p['dingen']}
    from PIL import Image
    b, h = Image.open(os.path.join(DOEL, plek, 'dingen.png')).size
    for n, q in platen.items():
        if q['x'] + q['b'] > b or q['y'] + q['h'] > h: print(f'FOUT  {plek}: {n} valt buiten het vel'); fout = 1
    if plek not in bron: print(f'let op: niemand gebruikt {plek}')
    print(plek, len(platen), 'platen,', len(dingen), 'dingen')
# wat de code bij naam noemt: "bel#0", "poort#open" ... moet in een van de plekken of in spul.json staan
alles = set(json.load(open(os.path.join(W, 'spel', 'spelletjes', 'beeld', 'spul.json')))['platen'])
for plek in os.listdir(DOEL): alles |= set(json.load(open(os.path.join(DOEL, plek, 'dingen.json')))['platen'])
for n in sorted(set(re.findall(r'"([a-z_0-9]+#(?:[a-z_0-9]+|%d))"', bron))):
    if n.replace('%d', '0') not in alles: print(f'FOUT  de code vraagt {n}, en die is er niet'); fout = 1
print('GOED' if not fout else 'ER MIST IETS'); sys.exit(fout)
