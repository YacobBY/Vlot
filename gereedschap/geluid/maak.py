#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Maakt het geluid van de kast: kast/geluid/*.ogg, sfeer/, muziek/ en lijst.json. Zie LEESMIJ.md.

    maak.py                  alles wat er nog niet is
    maak.py boink hal        alleen deze, opnieuw        maak.py mist    wat noemen de plekken, en wat is er nog niet
"""
import json, os, sys, traceback
os.environ.setdefault('OMP_NUM_THREADS', '1'); os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')          # de computer is gedeeld
from multiprocessing import Pool
import effecten, sfeer, plekgeluid, kunstjes, lagen, extra, titels, luister
from klank import *

HIER = os.path.dirname(os.path.abspath(__file__)); KAST = os.path.normpath(os.path.join(HIER, '../../kast')); UIT = os.path.join(KAST, 'geluid')
# Zo noemt een plek een geluid soms; de motor van Leesspel kent deze namen ook (OOK in zijn geluid.gd).
OOK = {"kwek": "kwak", "kikker": "kwaak", "eend": "kwak", "hond": "woef", "poes": "miauw", "gans": "gak", "konijn": "snuif", "vos": "kef", "deurbel": "winkelbel", "kraak": "krak", "water": "plonsje", "hout": "klop", "sleutel": "slot", "brief": "papier",
    "stof": "poef", "bliep": "piep", "veer": "boing", "bal": "stuiter", "fluit": "schuiffluit_op", "vuur": "knisper", "blaf": "woef", "glans": "tover", "boem": "bonk", "bons": "bonk", "tok": "specht", "haan": "kukeleku", "schaap": "bee", "ezel": "ia", "schep": "graaf",
    "muziek": "draaiorgel", "motor": "pruttel", "snurkt": "snurk", "gong": "klok", "sis": "stoom", "schrik": "oei", "hoi": "hee", "snurk_1": "snurk", "geit": "bee", "kip": "kukeleku"}

# Wat er op een plek af en toe klinkt, bij de laag die hij heeft: iets kleins, met veel rust ertussen (zoals plekken.py van Leesspel). Alleen dingen die je daar echt kunt zien of verwachten.
LOS_BIJ = {'water': ['vogel', 'plonsje'], 'beek': ['vogel', 'plonsje'], 'wind': ['vogel', 'blaadjes'], 'ochtend': ['vogel', 'tjilp'], 'krekels': ['blaadjes', 'ritsel'], 'nacht': ['uil'], 'binnen': ['krak'], 'hal': ['papier'], 'magazijn': ['krak'], 'straat': ['vogel', 'vleugels'], 'stad': ['vleugels'], 'markt': ['vogel', 'vleugels'],
    'haven': ['touw', 'plonsje'], 'zee': ['meeuw'], 'regen': ['druppel'], 'regenbrug': ['druppel'], 'toren': ['krak', 'vleugels'], 'zolder': ['krak'], 'werkplaats': ['krak'], 'drukkerij': ['papier'], 'redactie': ['papier'], 'winter': ['vogel'], 'sneeuw': ['vogel'], 'onderwater': ['bubbel']}

def plekken():
    """{id: (gebied, laag, {geluidjes})} zoals ze nu in de kast staan."""
    uit = {}
    for id_ in sorted(os.listdir(os.path.join(KAST, 'plekken'))):
        pad = os.path.join(KAST, 'plekken', id_, 'plek.json')
        if not os.path.exists(pad): continue
        try: d = json.load(open(pad))
        except ValueError: continue                  # wordt op dit moment geschreven
        namen = set()
        def loop(x):
            if isinstance(x, dict):
                for k, v in x.items():
                    if k == 'geluid' and isinstance(v, str) and v and x is not d: namen.add(v)
                    loop(v)
            elif isinstance(x, list): [loop(v) for v in x]
        loop(d); uit[id_] = (d.get('gebied', ''), d.get('geluid', ''), namen, d.get('naam', id_), d.get('grond', ''))
    return uit

def kaal(naam):
    """druppel_1 is de eerste van druppel."""
    k = naam.rsplit('_', 1); return k[0] if len(k) == 2 and k[1].isdigit() and k[0] in effecten.LIJST and naam not in effecten.LIJST else naam

def wie():
    """Wat er in de kast hoort: {naam van een geluidje: [plekken]}, {laag: [plekken]}, en wat niemand kan maken."""
    G, S, mist = {n: [] for n in [*kunstjes.SPEL, *extra.NIEUW]}, {n: [] for n in EIGEN_LAGEN}, {}
    for id_, (_, laag, namen, _, grond) in plekken().items():
        if laag in sfeer.LIJST: S.setdefault(laag, []).append(id_)
        elif laag: mist.setdefault('laag ' + laag, []).append(id_)
        for n in [*LOS_BIJ.get(laag, []), 'stap_' + (grond or 'steen')]:
            if n in effecten.LIJST: G.setdefault(n, [])
            else: mist.setdefault(n, []).append(id_)
        for n in namen:
            n = kaal(n)
            if n not in effecten.LIJST and n not in OOK and n.split('_')[0] in effecten.LIJST: plekgeluid.ook(n, n.split('_')[0], effecten.LIJST[n.split('_')[0]][1])          # deur_kraakt: dan de deur
            if n not in effecten.LIJST and n in OOK and OOK[n] in effecten.LIJST: plekgeluid.ook(n, OOK[n], effecten.LIJST[OOK[n]][1])
            if n in effecten.LIJST: G.setdefault(n, []).append(id_)
            else: mist.setdefault(n, []).append(id_)
    for f in os.listdir(UIT) if os.path.isdir(UIT) else []:                 # wat er al ligt blijft in de lijst, ook als een plek van gedachten verandert: een spel kan het al gebruiken
        if f.endswith('.ogg') and kaal(f[:-4]) in effecten.LIJST: G.setdefault(kaal(f[:-4]), [])
    for f in os.listdir(os.path.join(UIT, 'sfeer')) if os.path.isdir(os.path.join(UIT, 'sfeer')) else []:
        if f.endswith('.ogg') and f[:-4] in sfeer.LIJST: S.setdefault(f[:-4], [])
    return G, S, mist
EIGEN_LAGEN = ['hal', 'straat', 'stad', 'haven', 'regenbrug', 'drukkerij', 'toren', 'beek', 'kermis_ver']          # ook als nog geen plek ze noemt

def bak(w):
    """Hoe doffer het geluid, hoe lager de bemonstering: dat scheelt bytes en is niet te horen."""
    pad, soort, naam, i = w
    x = titels.maak(naam) if soort == 'muziek' else sfeer.maak(naam) if soort == 'sfeer' else effecten.maak(naam, i)
    boven = lambda f: 10 * np.log10(np.mean(filter_(x, 'high', f, 4) ** 2) / np.mean(x * x) + 1e-12)
    if soort == 'muziek': hz, q = 24000, 1
    elif soort == 'sfeer': hz, q = 12000 if boven(4500) < -35 else 16000, 0
    else: hz, q = 32000 if boven(10500) > -40 else 24000, 1
    if soort != 'sfeer': x = np.pad(x, n_(0.005))
    schrijf(os.path.join(UIT, pad + '.ogg'), x, hz, q); return pad, len(x) / HZ

def probeer(w):
    try: bak(w)
    except Exception: return w[0] + ': ' + traceback.format_exc().strip().splitlines()[-1] + ' | ' + traceback.format_exc().strip().splitlines()[-3].strip()

def werk(G, S):
    for n in sorted(G):
        keer = effecten.LIJST[n][2]
        for i in range(keer): yield (n if keer == 1 else '%s_%d' % (n, i + 1), 'geluid', n, i)
    for n in sorted(S): yield ('sfeer/' + n, 'sfeer', n, 0)
    for n in titels.LIJST: yield ('muziek/%s_a' % n, 'muziek', n, 0)

def leg_neer(pad, inhoud):
    with open(pad + '.half', 'w') as f: f.write(inhoud)
    os.replace(pad + '.half', pad)

if __name__ == '__main__':
    os.makedirs(UIT, exist_ok=True); namen = sys.argv[1:]; G, S, mist = wie()
    if namen == ['mist']:
        for n, p in sorted(mist.items()): print('er is nog geen', n, '(' + ', '.join(p) + ')')
        print('%d plekken noemen %d geluidjes en %d lagen; %d zijn er niet' % (len(plekken()), sum(1 for p in G.values() if p), sum(1 for p in S.values() if p), len(mist))); sys.exit(bool(mist))
    alles = list(werk(G, S))
    doen = [w for w in alles if w[2] in namen or not os.path.exists(os.path.join(UIT, w[0] + '.ogg'))]; vreemd = set(namen) - {w[2] for w in alles}
    if vreemd: sys.exit('ken ik niet: ' + ' '.join(sorted(vreemd)))
    with Pool(2) as p: stuk = [f for f in p.imap_unordered(probeer, doen, 1) if f]
    for f in stuk: print('STUK', f)
    lijst = {'geluiden': {n: [effecten.LIJST[n][0], effecten.LIJST[n][2]] for n in sorted(G)}, 'luidheid': effecten.LUIDHEID, 'in_spel': {'sfeer': -13.0, 'muziek': -10.0}, 'sfeer_db': -13.0, 'los': [-39.0, -34.0], 'eigen': -33.0,
        'sfeer': {n: sfeer.LIJST[n][1] for n in sorted(S)}, 'sfeer_lufs': {n: sfeer.LIJST[n][3] for n in sorted(S)}, 'muziek': {n: {'duur': titels.duur(n), 'delen': ['a']} for n in titels.LIJST},
        'plekken': {i: {**({'grond': g} if g else {}), 'sfeer': l, 'los': LOS_BIJ.get(l, [])} for i, (_, l, _, _, g) in plekken().items()}}
    leg_neer(os.path.join(UIT, 'lijst.json'), json.dumps(lijst, indent=1, ensure_ascii=False))
    n, groot = luister.schrijf(UIT, G, S, plekken()); print('luister.html: %d geluiden, %.1f MB' % (n, groot / 1e6))
    maat = sum(os.path.getsize(os.path.join(UIT, w[0] + '.ogg')) for w in alles)
    print('%d gemaakt, %d bestanden in de kast, samen %.2f MB' % (len(doen), len(alles), maat / 1e6)); [print('NOG GEEN', n, p) for n, p in sorted(mist.items())]
