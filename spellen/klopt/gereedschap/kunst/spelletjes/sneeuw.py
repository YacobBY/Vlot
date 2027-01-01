# SPDX-License-Identifier: GPL-3.0-or-later
"""Het praatplein in de sneeuw, voor de valse sporen:  python3 gereedschap/kunst/spelletjes/sneeuw.py   (leest spel/plekken/praatplein/achter.png, schrijft spel/spelletjes/sporen/sneeuw.png)"""
import os
import numpy as np
from PIL import Image, ImageDraw
W0 = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../spel/')
im = np.array(Image.open(W0 + 'plekken/praatplein/achter.png').convert('RGB')).astype(float); H, W, _ = im.shape
l = im.mean(2); r, g, b = im[..., 0], im[..., 1], im[..., 2]; yy, xx = np.mgrid[0:H, 0:W]
m = Image.new('L', (W, H), 0); ImageDraw.Draw(m).polygon([(118, 197), (140, 190), (157, 180), (160, 158), (176, 152), (270, 199), (270, 360), (0, 360), (0, 232), (70, 204)], fill=255); veld = np.array(m) > 0
warm = (r > b + 6) & (l > 150) | (l > 196)
tafel = (((xx - 44) / 14.6) ** 2 + ((yy - 213.6) / 8.6) ** 2 <= 1) | (abs(xx - 44) < 3) & (yy > 213) & (yy < 238) | (((xx - 44) / 9) ** 2 + ((yy - 236.8) / 5) ** 2 <= 1); lantaarn = (abs(xx - 178) < 12) & (yy < 161)
vloer = veld & (warm | (l > 158) & (yy > 168)) & ~tafel & ~lantaarn
bay = np.tile(np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0, (H // 4 + 1, W // 4 + 1))[:H, :W]
sneeuw = np.stack([226 + (l - 205) * 0.34, 236 + (l - 205) * 0.28, 248 + (l - 205) * 0.12], -1).clip(170, 254)
uit = im * 0.74 + np.stack([l * 0.9 + 16, l * 0.95 + 18, l + 24], -1) * 0.26; uit[vloer] = sneeuw[vloer]
def dak(poly, dik):                                            # sneeuw op een dak: bovenaan veel, naar onderen toe steeds dunner
    k = Image.new('L', (W, H), 0); ImageDraw.Draw(k).polygon(poly, fill=255); k = np.array(k) > 0; y0 = min(p[1] for p in poly); y1 = max(p[1] for p in poly)
    t = np.clip(dik - (yy - y0) / (y1 - y0), 0, 1); w = k & (t > bay * 0.9 + 0.05); uit[w] = np.array([240, 246, 253]) * 0.86 + uit[w] * 0.14
dak([(112, 20), (64, 46), (64, 48), (112, 70), (160, 48), (160, 46)], 1.1); dak([(0, 78), (28, 88), (4, 140), (0, 146)], 1.15); dak([(28, 88), (50, 84), (66, 98), (62, 104), (36, 92), (14, 128), (8, 128)], 0.9)
Image.fromarray(uit.clip(0, 255).astype(np.uint8)).save(W0 + 'spelletjes/sporen/sneeuw.png', optimize=True)
