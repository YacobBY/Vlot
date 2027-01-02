# SPDX-License-Identifier: GPL-3.0-or-later
"""tempo.py <log van speel.mjs --echt --luister --praat --stappen>: welke zinnen werden afgekapt door de volgende, en waar viel een lange stilte. Draaien vanuit de map van Bron."""
import sys, re, subprocess, os
L = [l.rstrip('\n') for l in open(sys.argv[1], errors='replace')]
def duur(i):
    p = f'spel/stem/{i}.ogg'
    if not os.path.exists(p): return None
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout or 0)
S = []; stap = ''; gebeurd = []
for l in L:
    m = re.match(r'^([\d.]+) \[geluid\] stem/(\S+) ', l)
    if m: S.append([float(m[1]), m[2], duur(m[2]), stap]); gebeurd.append((float(m[1]), 'stem ' + m[2])); continue
    m = re.match(r'^([\d.]+) \[proef\] stap (\S+)', l)
    if m: stap = m[2]; gebeurd.append((float(m[1]), 'stap ' + stap)); continue
    m = re.match(r'^([\d.]+) \[geluid\] (\S+) ', l)
    if m: gebeurd.append((float(m[1]), m[2]))
print(len(S), 'zinnen')
for a, b in zip(S, S[1:]):
    if a[2] and b[0] < a[0] + a[2] - 0.35: print(f'AFGEKAPT  {a[1]:34} na {b[0] - a[0]:4.1f} van {a[2]:4.1f} s, door {b[1]} (stap {b[3]})')
for a in S:
    if a[2] is None: print('GEEN OPNAME', a[1])
einde = {}
for a in S: einde[a[0]] = a[0] + (a[2] or 0)
T = sorted(gebeurd); laatste = 0.0
for (t, w), (t2, w2) in zip(T, T[1:]):
    e = einde.get(t, t)
    laatste = max(laatste, e)
    if t2 - laatste > 7.0: print(f'STIL  {t2 - laatste:4.1f} s na {w} (tot {w2})')
