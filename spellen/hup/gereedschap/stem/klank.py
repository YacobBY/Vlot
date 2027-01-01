#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""klank.py: de losse klanken en woorden van Hup, uit de opnamen van Los (door de eigenaar gekozen).
   python3 gereedschap/stem/klank.py [map van Los]
 - klank/   elke klank, strak bijgeknipt: hij begint meteen (anders lopen klank en bol uit elkaar) en heeft geen stilte erachter
 - woord/   de hele woorden van Los; en wat daar niet is, geplakt uit klanken (PLAK), tot er een echte opname is
 - klanken.json   hoe lang elke klank is, en welke woorden geplakt zijn
Geen internet, geen videokaart. Nodig: numpy en ffmpeg."""
import json, os, re, subprocess, sys
import numpy as np
SR = 44100
HIER = os.path.dirname(os.path.abspath(__file__)); SPEL = os.path.join(HIER, '..', '..', 'spel')
LOS = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HIER, '..', '..', '..', 'los', 'spel', 'stem')
def lees(pad):
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', pad, '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-'], capture_output=True, check=True).stdout
    return np.frombuffer(r, 'f4').astype('f8').copy()
def schrijf(x, pad, db=None):
    if db is not None: x = x * (10 ** (db / 20) / max(1e-6, np.abs(x).max()))
    os.makedirs(os.path.dirname(pad), exist_ok=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-i', '-', '-c:a', 'libvorbis', '-q:a', '5', pad], input=np.clip(x, -1, 1).astype('f4').tobytes(), check=True)
def even_hard(x, db=-16.5):
    """zo hard als de opnamen van Los: die zijn op het gehoor gelijk gemaakt (het hardste stukje van 50 ms op ongeveer -16 dB), niet op hun piek. Dan is de mmm niet harder dan de s"""
    y = x * 10 ** (db / 20) / max(1e-6, om(x, 50).max()); return y * min(1.0, .89 / max(1e-6, np.abs(y).max()))
def om(x, ms=4):
    n = max(1, int(SR * ms / 1000)); k = np.ones(n) / n
    return np.sqrt(np.convolve(x * x, k, 'same'))
def knip(x, db=-38, voor=4, na=12):
    e = om(x); w = np.where(e > e.max() * 10 ** (db / 20))[0]
    a, b = max(0, w[0] - int(SR * voor / 1000)), min(len(x), w[-1] + int(SR * na / 1000))
    return rand(x[a:b], 2, 12)
def rand(x, op=3, neer=12):
    x = x.copy(); a, b = min(len(x), int(SR * op / 1000)), min(len(x), int(SR * neer / 1000))
    if a: x[:a] *= np.linspace(0, 1, a)
    if b: x[-b:] *= np.cos(np.linspace(0, np.pi / 2, b))
    return x
ms = lambda t: int(SR * t / 1000)

ERBIJ = ['tak', 'kat', 'boom', 'pop', 'riem', 'zee', 'mier', 'mat', 'tam', 'maan', 'zwaar', 'lamp', 'palm', 'bus', 'toet', 'tuis', 'eez']      # ook te maken of aan te tikken: achterstevoren, of in het gras
KLANKEN = {k[:-4]: knip(lees(f'{LOS}/klank/{k}')) for k in sorted(os.listdir(f'{LOS}/klank')) if k.endswith('.ogg')}
PLOF = {'p', 't', 'k', 'b', 'd'}
LANG = {'s': 150, 'z': 110, 'f': 130, 'm': 110, 'n': 120, 'l': 90, 'r': 90, 'v': 100, 'w': 80, 'h': 70, 'j': 80,
        'oe': 150, 'oo': 190, 'ee': 190, 'aa': 210, 'ie': 150, 'ij': 200, 'e': 125, 'a': 130, 'o': 120, 'i': 110, 'u': 120}
LUID = {'s': .42, 'p': .75, 't': .62, 'k': .7, 'b': .8, 'd': .75, 'm': .75, 'n': .75, 'z': .5, 'v': .5, 'h': .45, 'f': .4}
def stuk(k, duur, eerste, laatste):
    """een klank zoals hij midden in een woord klinkt: korter, zonder zijn eigen uitloop"""
    x = KLANKEN[k]; x = x / np.abs(x).max() * LUID.get(k, 1.0)
    if k in PLOF: return rand(x[:ms(90 if not laatste else 130)], 1, 25)
    n = ms(duur * (1.35 if laatste else 1.0))
    if k in ('s', 'z') and laatste: n = ms(230)
    if len(x) > n:                                       # begin en vol midden; het eind vloeit uit in de volgende
        v = min(ms(25), n // 3); x = np.concatenate([x[:n - v], x[n - v:n] * np.cos(np.linspace(0, np.pi / 2, v))])
    return rand(x, 6, 30 if laatste else 14)
def staart(woord):
    """wat er van een opgenomen woord over is als je de eerste klank weghaalt: 'an' uit van, 'en' uit ben. Dat klinkt echter dan losse klanken"""
    x = knip(lees(f'{LOS}/woord/{woord}.ogg'), -42); e = om(x, 12); w = np.where(e > e.max() * .55)[0][0]
    return rand(x[max(0, w - ms(8)):], 10, 12)
def voor(k, woord, duur=None):
    y = staart(woord); y = y / np.abs(y).max(); x = stuk(k, duur or LANG.get(k, 110), True, False)
    if k in PLOF: x = rand(x[:ms(70)], 1, 18) * 1.1; return np.concatenate([x, np.zeros(ms(6)), y])
    o = ms(30); uit = np.zeros(len(x) + len(y) - o); uit[:len(x)] += x; uit[len(x) - o:] += y; return uit
ECHTER = {'pan': ('p', 'van'), 'pen': ('p', 'ben'), 'pet': ('p', 'het'), 'maan': ('m', 'haan')}
def ge(duur=.2):
    """de g van weg is er nog niet: ruis achter in de keel, tot er een opname is"""
    n = int(SR * duur); X = np.fft.rfft(np.random.default_rng(3).normal(size=n)); f = np.fft.rfftfreq(n, 1 / SR); b = np.exp(-((f - 1350) / 420) ** 2) + .5 * np.exp(-((f - 3300) / 700) ** 2) + .12 * np.exp(-((f - 500) / 250) ** 2)
    x = np.fft.irfft(X * b, n); return rand(x / np.abs(x).max() * (1 + .25 * np.sin(2 * np.pi * 27 * np.arange(n) / SR)), 25, 60)
def plak(klanken, duren={}):
    uit = np.zeros(0)
    for i, k in enumerate(klanken):
        x = stuk(k, duren.get(k, LANG.get(k, 110)), i == 0, i == len(klanken) - 1)
        if k in PLOF and i > 0: uit = np.concatenate([uit, np.zeros(ms(52))])      # voor een plof gaan de lippen even dicht
        over = 0 if k in PLOF or i == 0 or klanken[i - 1] in PLOF else min(ms(28), len(uit), len(x))
        y = np.zeros(len(uit) + len(x) - over); y[:len(uit)] += uit; y[len(uit) - over:] += x; uit = y
    return uit
if 'g' not in KLANKEN: KLANKEN['g'] = ge() * .8
if 'f' not in KLANKEN: KLANKEN['f'] = KLANKEN['s'][:ms(260)] * .6
KLANKEN['uh'] = KLANKEN['u'][:ms(140)]
PLAK = {'soep': ['s', 'oe', 'p'], 'poes': ['p', 'oe', 's'], 'pet': ['p', 'e', 't'], 'pen': ['p', 'e', 'n'], 'pan': ['p', 'a', 'n'], 'sok': ['s', 'o', 'k'],
        'maan': ['m', 'aa', 'n'], 'naam': ['n', 'aa', 'm'], 'pot': ['p', 'o', 't'], 'top': ['t', 'o', 'p'], 'lip': ['l', 'i', 'p'], 'pil': ['p', 'i', 'l'],
        'nep': ['n', 'e', 'p'], 'nap': ['n', 'a', 'p'], 'oeps': ['oe', 'p', 's'], 'mier': ['m', 'i', 'r'], 'zee': ['z', 'ee'], 'weg': ['w', 'e', 'g'], 'sad': ['s', 'a', 't'], 'pe': ['p', 'e'], 'tep': ['t', 'e', 'p'], 'toob': ['t', 'oo', 'p'], 'oep': ['oe', 'p']}
if __name__ == '__main__':
    echt = {p[11:] for p in json.load(open(f'{SPEL}/stem/echt.json')) if p.startswith('stem/woord/')}      # ingesproken (stemmen/neem.sh hup): daar blijft dit af
    nodig = sorted({''.join(k) for k in re.findall(r'\["([a-z]+)", "([a-z]+)", "([a-z]+)"\]', open(f'{SPEL}/verhaal/hoofdstuk0.gd').read())} | set(PLAK) | set(ERBIJ))
    woorden = [w for w in nodig if w not in echt and os.path.exists(f'{LOS}/woord/{w}.ogg')]
    for w in woorden: schrijf(knip(lees(f'{LOS}/woord/{w}.ogg'), -42), f'{SPEL}/stem/woord/{w}.ogg')
    for w, k in PLAK.items():
        if w not in woorden and w not in echt: schrijf(even_hard(voor(*ECHTER[w]) if w in ECHTER else plak(k)), f'{SPEL}/stem/woord/{w}.ogg')
    maten = {}
    KLANKEN.pop('uh')
    for k, x in KLANKEN.items():
        schrijf(x if k != 'g' else even_hard(x, -18), f'{SPEL}/stem/klank/{k}.ogg'); maten[k] = round(len(x) / SR * 1000)
    json.dump({'ms': maten, 'geplakt': sorted(w for w in PLAK if w not in woorden and w not in echt)}, open(f'{SPEL}/stem/klanken.json', 'w'), indent=1)
    print(maten); print('geplakt:', sorted(w for w in PLAK if w not in woorden and w not in echt))
    for f in sorted(os.listdir(f'{SPEL}/stem/woord')):                # wat niemand meer zegt gaat weg
        if f.endswith('.ogg') and f[:-4] not in echt | set(nodig): print('weg:', f); [os.remove(p) for p in (f'{SPEL}/stem/woord/{f}', f'{SPEL}/stem/woord/{f}.import') if os.path.exists(p)]
