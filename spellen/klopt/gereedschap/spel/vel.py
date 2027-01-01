# SPDX-License-Identifier: GPL-3.0-or-later
"""Zet foto's naast elkaar op een vel, om ze in een keer te bekijken:  python3 gereedschap/spel/vel.py uit.png a.png b.png ...  (breedte per foto: 360)"""
import sys
from PIL import Image
ims = [Image.open(p).convert("RGB") for p in sys.argv[2:]]
B = 400; ims = [i.resize((B, round(i.size[1] * B / i.size[0])), Image.LANCZOS) for i in ims]; per = 4
rijen = [ims[i:i + per] for i in range(0, len(ims), per)]
uit = Image.new("RGB", (per * (B + 8), sum(max(i.size[1] for i in r) + 8 for r in rijen)), (30, 30, 30)); y = 0
for r in rijen:
    for n, i in enumerate(r): uit.paste(i, (n * (B + 8), y))
    y += max(i.size[1] for i in r) + 8
uit.save(sys.argv[1])
