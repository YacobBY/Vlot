#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt een vel met kleine spullen voor de spelletjes:  python3 gereedschap/kunst/spelletjes/pak.py
De meeste komen uit Leesspel (beeld/gemeen en beeld/dal_dracht, zelfde eigenaar, GPL-3.0-or-later); wat wij zelf tekenen staat in gereedschap/kunst/spelletjes/uit/*.png + .json (tekenen.gd).
Uitvoer: spel/spelletjes/beeld/spul.png en spul.json, in dezelfde vorm als de andere vellen ({"platen": {naam: {x, y, b, h, dx, dy}}})."""
import json, os, sys
from PIL import Image
HIER = os.path.dirname(os.path.abspath(__file__)); WORTEL = os.path.join(HIER, '..', '..', '..')
LEESSPEL = WORTEL + '/../leesspel/spel/beeld/'
DOEL = os.path.join(WORTEL, 'spel', 'spelletjes', 'beeld')
TAS = '''appel bal ballon belletje blikje bloem bolwol borden brief bril brood doek emmer_leeg emmer_vol fluit gieter glas hamer handlantaarn handlantaarn_aan hengel hoed honingpot
kaars kaars_aan kaas knoop koek kompas kroon kussen kwast laddertje leeg_bord meel muziekblad paraplu parel peper schelp schep sjaal slee sleutel_goud taart taartpunt tandwiel touw tulp veer verfpot
vergrootglas verrekijker visnet vlieger wortel zaklamp zaklamp_aan brieven3 steen_door'''.split()
OP = 'dracht/hoed_hoog dracht/hoed_imker dracht/hoed_kijker dracht/hoed_punt dracht/kap#0 dracht/lint'.split()
DEEL = [f'deeltje/{d}#{i}' for d in 'blad druppel kruimel noot sneeuw ster stof'.split() for i in range(3)]
HOOFD = 'bloempot broek eend kleed kroon mus pet slaapmuts theemuts tulp vergiet wolmuts'.split()

platen = {}
def uit(vel, naam, als):
    d = json.load(open(LEESSPEL + vel + '.json'))['platen'][naam]
    im = Image.open(LEESSPEL + vel + '.png').convert('RGBA')
    platen[als] = (im.crop((d['x'], d['y'], d['x'] + d['b'], d['y'] + d['h'])), d['dx'], d['dy'])
for n in TAS:                                   # een ding ligt met zijn midden onderaan op zijn plek
    uit('gemeen', 'tas/' + n, n)
    im = platen[n][0]; b = im.getbbox(); im = im.crop(b); platen[n] = (im, -im.width // 2, -im.height + 1)
im = platen['emmer_leeg'][0].transpose(Image.FLIP_TOP_BOTTOM); platen['emmer_om'] = (im, -im.width // 2, -im.height + 6)      # op zijn kop, voor op een hoofd
for n in OP: uit('gemeen', n, 'op_' + n.split('/')[1].split('#')[0])
for n in DEEL: uit('gemeen', n, n.split('/')[1])
for n in HOOFD: uit('dal_dracht', n + '/groot/0', 'op_' + n)
eigen = os.path.join(HIER, 'uit')
if os.path.isdir(eigen):
    for f in sorted(os.listdir(eigen)):
        if f.endswith('.json'):
            d = json.load(open(os.path.join(eigen, f)))
            im = Image.open(os.path.join(eigen, f[:-5] + '.png')).convert('RGBA')
            platen[f[:-5]] = (im, d['dx'], d['dy'])
namen = sorted(platen, key=lambda n: (-platen[n][0].height, n)); B = 512; x = y = rij = 0; waar = {}
for n in namen:
    im = platen[n][0]
    if x + im.width + 1 > B: x, y, rij = 0, y + rij, 0
    waar[n] = (x, y); x += im.width + 1; rij = max(rij, im.height + 1)
vel = Image.new('RGBA', (B, y + rij), (0, 0, 0, 0))
for n in namen: vel.paste(platen[n][0], waar[n])
os.makedirs(DOEL, exist_ok=True); vel.save(os.path.join(DOEL, 'spul.png'), optimize=True)
json.dump({'platen': {n: {'x': waar[n][0], 'y': waar[n][1], 'b': platen[n][0].width, 'h': platen[n][0].height, 'dx': platen[n][1], 'dy': platen[n][2]} for n in sorted(platen)}}, open(os.path.join(DOEL, 'spul.json'), 'w'), separators=(',', ':'))
print('spul:', len(platen), 'platen', vel.size)
