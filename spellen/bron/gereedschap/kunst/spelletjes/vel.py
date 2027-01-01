#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Voegt het beeld van de vier spelletjes samen in spel/spelletjes/beeld/:
  spul.png/.json        de losse spullen (spul.gd), met wat deeltjes uit het vel `gemeen` van Leesspel (GPL-3.0, zelfde eigenaar)
  dieren/<id>.png/.json alleen de houdingen die de spelletjes gebruiken, uit kast/beeld/dieren en uit Leesspel
  hoofden.png/.json     de portretten van wie er iets zegt
  breed*.png            de brede plekken
"""
import json, os, sys
from PIL import Image
HIER = os.path.dirname(os.path.abspath(__file__))
BRON = os.path.abspath(HIER + '/../../..')
REEKS = os.path.abspath(BRON + '/../..')
LEES = REEKS + '/spellen/leesspel/spel/beeld'
KAST = REEKS + '/kast/beeld'
UIT = BRON + '/spel/spelletjes/beeld'
KLAD = BRON + '/tmp/kunst'
os.makedirs(UIT + '/dieren', exist_ok=True)

def lees(pad):
    return Image.open(pad + '.png').convert('RGBA'), json.load(open(pad + '.json'))

def knip(img, q):
    return img.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h']))

def pak(platen, pad, breed=760, extra=None):
    """platen: naam -> (img, dx, dy). Gelijke plaatjes delen hun plek."""
    namen = sorted(platen, key=lambda n: (-platen[n][0].size[1], n))
    zelfde, plek, x, y, rij = {}, {}, 0, 0, 0
    for n in namen:
        im = platen[n][0]
        s = (im.size, im.tobytes())
        if s in zelfde:
            plek[n] = plek[zelfde[s]]
            continue
        zelfde[s] = n
        if x + im.size[0] + 1 > breed:
            x, y, rij = 0, y + rij, 0
        plek[n] = (x, y)
        x += im.size[0] + 1
        rij = max(rij, im.size[1] + 1)
    vel = Image.new('RGBA', (breed, y + rij), (0, 0, 0, 0))
    gedaan = set()
    for n in namen:
        if plek[n] in gedaan: continue
        gedaan.add(plek[n])
        vel.paste(platen[n][0], plek[n])
    bewaar(vel, pad + '.png')
    j = {'platen': {n: {'x': plek[n][0], 'y': plek[n][1], 'b': platen[n][0].size[0], 'h': platen[n][0].size[1], 'dx': platen[n][1], 'dy': platen[n][2]} for n in sorted(platen)}}
    if extra: j.update(extra)
    json.dump(j, open(pad + '.json', 'w'), separators=(',', ':'))

def bewaar(vel, pad):
    """Kleurenvel met een doorzichtige kleur als het kan: dat is een kwart van de grootte."""
    kleuren = vel.getcolors(300000)
    if kleuren and len(kleuren) <= 256:
        vaste = [k for _, k in sorted(kleuren, key=lambda q: -q[0])]
        vaste.sort(key=lambda k: k[3] != 0)
        nr = {k: i for i, k in enumerate(vaste)}
        p = Image.new('P', vel.size)
        p.putdata([nr[k] for k in vel.getdata()])
        p.putpalette([c for k in vaste for c in k[:3]])
        p.save(pad, optimize=True, transparency=bytes(k[3] for k in vaste))
    else:
        vel.save(pad, optimize=True)

VOL = ['rust', 'knipper', 'kijk', 'loopA', 'loopM', 'loopB', 'zit']                       # van alle kanten
VOOR = ['praatA', 'praatB', 'blijA', 'blijB', 'juichA', 'juichB', 'schrik', 'schrikA', 'schrikB', 'sip', 'slaaptA', 'slaaptB', 'wijs', 'wuifA', 'wuifB', 'lig', 'hapA', 'hapB',
        'draagtA', 'draagtM', 'draagtB', 'draagt', 'fotoA', 'fotoB', 'vliegA', 'vliegB', 'krijstA', 'krijstB', 'beledigd', 'beledigd_praatA', 'beledigd_praatB', 'duikA', 'duikB', 'drijftA', 'drijftB', 'luistertA', 'luistertB', 'vlieg_praatA', 'vlieg_praatB', 'sjouw', 'sjouwA', 'sjouwB', 'steeltA', 'roddeltA', 'roddeltB']
DIEREN = ['meeuw', 'meeuw@foto', 'haan', 'geit', 'vos', 'das', 'eend', 'ekster', 'bever', 'wezel', 'reiger', 'vleermuis', 'otter', 'otter@pont', 'zeehond', 'poes@speler', 'haas',
          'olifant', 'kangoeroe@bakker', 'hond@postbode', 'gans', 'gans@opa', 'uil', 'pinguin', 'schildpad', 'muis', 'konijn', 'beer', 'wasbeer', 'leeuw', 'poes', 'hond', 'papegaai', 'raaf', 'kip', 'ezel', 'mier', 'vogel']

def dieren():
    som = 0
    for n in DIEREN:
        bron = next((d + '/dieren/' + n for d in (KAST, LEES) if os.path.exists(d + '/dieren/' + n + '.png')), None)
        if not bron:
            print('ONTBREEKT', n); continue
        img, j = lees(bron)
        p = {}
        for naam, q in j['platen'].items():
            wie, houding, kant = naam.rsplit('/', 2)
            if wie != n or not (houding in VOL or houding in VOOR and (kant in '03' or houding in ('vliegA', 'vliegB'))): continue
            p[houding + '/' + kant] = (knip(img, q), q['dx'], q['dy'])
        pak(p, f'{UIT}/dieren/{n}', 620)
        som += os.path.getsize(f'{UIT}/dieren/{n}.png')
    print('dieren', len(DIEREN), som // 1024, 'kB')

def beestjes():
    """Krab, kikker, eekhoorn en kuiken: kleine beesten uit het vel `dieren` van Leesspel."""
    img, j = lees(LEES + '/dieren')
    for n in ['krab', 'kikker', 'eekhoorn', 'kuiken']:
        p = {}
        for naam, q in j['platen'].items():
            d = naam.split('/')
            if d[0] == n: p[d[1] + '/' + d[2]] = (knip(img, q), q['dx'], q['dy'])
        pak(p, f'{UIT}/dieren/{n}', 400)

def spul():
    img, j = lees(KLAD + '/spul')
    p = {n: (knip(img, q), q['dx'], q['dy']) for n, q in j['platen'].items()}
    img, j = lees(LEES + '/gemeen')
    for n, q in j['platen'].items():
        if n.split('/')[0] == 'deeltje' and not 'hart' in n or n in ('klein/hand', 'klein/oor'): p[n] = (knip(img, q), q['dx'], q['dy'])
    pak(p, UIT + '/spul', 900)

def hoofden():
    p = {}
    for n in ['vleermuis', 'meeuw@foto', 'meeuw', 'reiger', 'otter', 'zeehond', 'geit', 'vos', 'das', 'eend', 'bever', 'wezel', 'ekster', 'haas', 'haan', 'olifant', 'gans', 'uil', 'pinguin', 'muis', 'kangoeroe', 'schildpad', 'wasbeer', 'papegaai', 'raaf', 'kip', 'ezel', 'hond', 'poes', 'konijn', 'beer', 'mier', 'leeuw']:
        bron = next((d + '/portretten/' + n for d in (KAST, LEES) if os.path.exists(d + '/portretten/' + n + '.png')), None)
        if not bron:
            print('geen hoofd', n); continue
        img, j = lees(bron)
        for naam, q in j['platen'].items():
            d = naam.split('/')
            if d[0] == n and d[1] in ('neutraal', 'blij', 'schrik', 'boos', 'sip') and d[2] in ('0', '1', '2', 'dicht') and (d[1] == 'neutraal' or d[2] == '0' or n == 'vleermuis'): p[naam] = (knip(img, q), q.get('dx', 0), q.get('dy', 0))
    pak(p, UIT + '/hoofden', 900)
    print('hoofden', len(p), os.path.getsize(UIT + '/hoofden.png') // 1024, 'kB')

def breed():
    for n, snij in [('breedgracht', 0), ('breedkade', 40), ('breedmarkt', 0), ('zeekant', 0), ('binnen', 0), ('keuken', 0), ('vaart', 0)]:
        im = Image.open(f'{KLAD}/{n}.png').convert('RGBA')
        bewaar(im.crop((0, snij, im.size[0], im.size[1])), f'{UIT}/{n}.png')

if __name__ == '__main__':
    wat = sys.argv[1:] or ['dieren', 'beestjes', 'spul', 'hoofden', 'breed']
    for w in wat: globals()[w]()
    print(sum(os.path.getsize(os.path.join(a, f)) for a, _, fs in os.walk(UIT) for f in fs if f.endswith('.png')) // 1024, 'kB samen')
