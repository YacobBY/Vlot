#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""maak.py: de geluidjes die Hup er zelf bij heeft, helemaal uitgerekend (geen opnamen, geen internet), naar spel/geluid/ en lijst.json.
   python3 gereedschap/geluid/maak.py
Het gemompel (praat_<dier>_1 tot 5) klinkt alleen zolang een zin nog geen opname heeft: een toontje per lettergreep, geen klanken, zodat het nooit op lezen lijkt."""
import json, os, subprocess
import numpy as np
SR = 44100; HIER = os.path.dirname(os.path.abspath(__file__)); UIT = os.path.join(HIER, '..', '..', 'spel', 'geluid'); rs = np.random.default_rng(7)
def schrijf(naam, x, db=-6.0, stereo=None):
    x = np.asarray(x, 'f8'); x = x / max(1e-9, np.abs(x).max()) * 10 ** (db / 20); k = 1 if x.ndim == 1 else 2
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ac', str(k), '-ar', str(SR), '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', f'{UIT}/{naam}.ogg'], input=x.astype('f4').tobytes(), check=True)
t_ = lambda s: np.arange(int(SR * s)) / SR
def galmpje(x, f, bw):                                       # een resonator, voor een mond of een pan
    r = np.exp(-np.pi * bw / SR); a1, a2 = 2 * r * np.cos(2 * np.pi * f / SR), -r * r; y = np.zeros(len(x)); p = q = 0.0
    for i, v in enumerate(x * (1 - r)): y[i] = s = v + a1 * p + a2 * q; q, p = p, s
    return y
def band(x, lo, hi):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(X / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4), len(x))
def env(n, op, neer, macht=1.6): e = np.ones(n); a, b = int(SR * op), int(SR * neer); e[:a] = np.linspace(0, 1, a); e[-b:] *= np.linspace(1, 0, b) ** macht; return e
MOND = [(700, 1150), (480, 900), (520, 1700), (340, 800), (420, 1500)]
def mompel(f0, s, i, buig=0.0, tril=0.0, hees=0.0):
    t = t_(s); g = np.linspace(0, 1, len(t)); f = f0 * (1 + buig * np.sin(g * np.pi * .9)) * (1 + tril * np.sin(2 * np.pi * 9 * t)); fase = 2 * np.pi * np.cumsum(f) / SR
    x = sum(np.sin(k * fase) / k ** 1.25 for k in range(1, 14)) + hees * rs.normal(size=len(t)); a, b = MOND[i % 5]
    return (galmpje(x, a, 110) + .55 * galmpje(x, b, 150) + .12 * x) * env(len(t), .014, s * .62)
if __name__ == '__main__':
    for wie, q in {'krul': (128, .30, -.07, .004, .02), 'eend': (350, .12, .16, .0, .10), 'haas': (300, .062, .05, 0, .05), 'das': (104, .16, -.05, 0, .05), 'geit': (190, .26, -.03, .05, .06)}.items():
        for i in range(5): schrijf(f'praat_{wie}_{i + 1}', mompel(q[0] * [1, 1.09, .94, 1.15, 1.03][i], q[1], i, q[2] * (1 if i % 2 else -1), q[3], q[4]), -13)
    t = t_(.34); n = rs.normal(size=len(t)); g = np.linspace(0, 1, len(t))                 # Krul trekt zich bij
    for i in (1, 2): schrijf(f'slijm_{i}', (band(n, 250, 900 + 300 * i) * .7 + .5 * np.sin(2 * np.pi * np.cumsum(140 + 120 * i * g ** 2) / SR)) * env(len(t), .07, .2) * (1 + .35 * np.sin(2 * np.pi * (23 + 4 * i) * t)), -15)
    t = t_(.42); g = np.linspace(0, 1, len(t))                                               # een bol wordt geblazen
    schrijf('blaas', np.sin(2 * np.pi * np.cumsum(190 + 330 * g ** 1.4 + 14 * np.sin(2 * np.pi * 15 * t)) / SR) * env(len(t), .09, .16), -17)
    t = t_(.62); g = np.linspace(0, 1, len(t)); n = rs.normal(size=len(t)); x = np.zeros(len(t))      # zoef: Haas
    for k, m in enumerate(np.linspace(0, 1, 9)): x += band(n, 300 + 1500 * np.sin(m * np.pi), 900 + 2600 * np.sin(m * np.pi)) * np.exp(-((g - m) / .085) ** 2)
    schrijf('zoef', x * np.sin(g * np.pi) ** .8, -9)
    s = 9.0; t = t_(s + .6); n = rs.normal(size=len(t)); x = band(n, 900, 6500) * .16 + band(rs.normal(size=len(t)), 200, 900) * .05      # regen: ruis, en dikke druppels ertussen
    for _ in range(150):
        k = int(rs.uniform(0, len(t) - 3000)); d = t_(.05); f = rs.uniform(900, 2600); x[k:k + len(d)] += np.sin(2 * np.pi * (f * d + 9000 * d * d)) * np.exp(-d * 90) * rs.uniform(.1, .55)
    v = int(SR * .6); x[:v] *= np.linspace(0, 1, v); x[-v:] *= np.linspace(1, 0, v); schrijf('sfeer/regen', x, -9)
    t = t_(1.5); schrijf('ting', sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in [(880, 1, 3.4), (2390, .5, 5), (3740, .28, 7), (5310, .16, 11), (1310, .2, 6)]) * env(len(t), .001, .3), -8)
    t = t_(.5); schrijf('lepel', sum(np.concatenate([np.zeros(int(SR * q)), (np.sin(2 * np.pi * 1900 * t) + .5 * np.sin(2 * np.pi * 3100 * t)) * np.exp(-t * 26)])[:int(SR * .7)] if len(t) + int(SR * q) >= int(SR * .7) else 0 for q in (.0, .2, .2)) if False else np.concatenate([(np.sin(2 * np.pi * 1900 * t[:9000]) + .5 * np.sin(2 * np.pi * 3100 * t[:9000])) * np.exp(-t[:9000] * 30) * k for k in (1, .6, .8)]), -20)
    t = t_(1.1)                                                                            # het spoor zingt: een natte vinger over een glas
    schrijf('glas', (np.sin(2 * np.pi * 523.25 * t + .5 * np.sin(2 * np.pi * 5.2 * t)) + .22 * np.sin(2 * np.pi * 1046.5 * t) + .06 * np.sin(2 * np.pi * 1569 * t)) * env(len(t), .12, .75), -15)
    t = t_(.085); g = np.linspace(0, 1, len(t))                                              # iets kleverigs dat rekt
    schrijf('rek', (np.sin(2 * np.pi * np.cumsum(360 + 260 * g) / SR) + .35 * np.sign(np.sin(2 * np.pi * np.cumsum(180 + 130 * g) / SR))) * env(len(t), .012, .05), -17)
    t = t_(.34); zaag = lambda f: 2 * ((f * t) % 1) - 1                                        # een ruk aan een trekharmonica
    schrijf('trek', band(sum(zaag(294 * (1 + d)) for d in (-.005, .0, .006)) + .6 * zaag(588.8) + .35 * zaag(441.2), 180, 2100) * env(len(t), .035, .22) * (1 + .12 * np.sin(2 * np.pi * 6.5 * t)), -16)
    l = json.load(open(f'{UIT}/lijst.json'))
    for w in ('krul', 'eend', 'haas', 'das', 'geit'): l['geluiden'][f'praat_{w}'] = ['grap', 5]
    for n, k in {'slijm': 2, 'blaas': 1, 'zoef': 1, 'ting': 1, 'lepel': 1, 'glas': 1, 'rek': 1, 'trek': 1}.items(): l['geluiden'][n] = ['licht' if n in ('ting', 'glas', 'trek') else 'grap', k]
    l['sfeer']['regen'] = 9.0
    json.dump(l, open(f'{UIT}/lijst.json', 'w'), indent=1, ensure_ascii=False); print('klaar')
