#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""klinkt.py <log> ... [-v]: wat klonk er wanneer, op echt tempo? Leest wat `speel.mjs --echt --praat --stappen` schrijft (het spel meldt in de browser elk geluid dat
begint: "12.61 [geluid] stem/woord/ku_koe 0.0", een bol als bol/s, een spelletje als spel/banaan) en zegt:
  AFGEBROKEN   een stem die begon voor de vorige uit was (er klinkt er in het verhaal hoogstens een: de nieuwe breekt de oude af)
  DOOR ELKAAR  twee stemmen van een spelletje tegelijk, of een bol onder een zin (die klinkt dan zacht mee)
  STIL         langer dan zes tellen geen stem: meestal wacht het spel daar op het kind
Een stukje van een woord dat het vorige afbreekt (ba-naan) en woorden die samen zingen (de waslijn) staan er ook bij: dat hoort zo. Nodig: ffprobe."""
import sys, re, os, glob, subprocess, functools
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "spel")
@functools.lru_cache(None)
def duur(naam):
    k = naam.split("/", 1)[-1]
    for p in (f"{S}/{naam}.ogg", f"{S}/stem/nl/{k}.ogg", *glob.glob(f"{S}/spelletjes/stem/*/{k}.ogg"), f"{S}/stem/klank/{k}.ogg", f"{S}/stem/woord/{k.lstrip('#')}.ogg"):
        if os.path.exists(p):
            try: return float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p], capture_output=True, text=True).stdout)
            except ValueError: pass
    return 0.0
for f in [a for a in sys.argv[1:] if a != "-v"]:
    G = []; stap = ""
    for r in open(f, errors="replace"):
        m = re.match(r"([\d.]+) \[geluid\] (\S+) (-?[\d.]+)", r)
        if m: G.append((float(m[1]), m[2], stap)); continue
        m = re.match(r"([\d.]+) (\w+-\S*)$", r.strip())
        if m: stap = m[2]
    V = [g for g in G if g[1].startswith(("stem/", "spel/", "bol/")) and duur(g[1]) > 0 and "/geluid/" not in g[1]]
    print(f"== {f}: {len(G)} geluiden, {len(V)} stemmen")
    laatst = None
    for a, b in zip(V, V[1:]):
        over = a[0] + duur(a[1]) - b[0]
        if over > .2:
            samen = a[1].startswith(("spel/", "bol/")) or b[1].startswith(("spel/", "bol/"))
            print(f"  {'DOOR ELKAAR' if samen else 'AFGEBROKEN '} {a[0]:7.2f} {a[1]} ({duur(a[1]):.2f} s) en {b[1]} op {b[0]:.2f}: {over:.2f} s   [{a[2]}]")
        elif over < -6: print(f"  STIL        {-over:5.1f} s na {a[1]} tot {b[1]}   [{a[2]} -> {b[2]}]")
    if "-v" in sys.argv: [print(f"   {g[0]:7.2f} {g[1]:44} {duur(g[1]):.2f}") for g in G]
