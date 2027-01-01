# SPDX-License-Identifier: GPL-3.0-or-later
"""Een klein penseel voor pixelplaatjes die je recht van voren ziet: de machine van Bever, de onderdelen van een dader, pootafdrukken.
Elke vorm weet hoe rond hij is. Het licht komt van linksboven, de schaduw trekt naar paars, en om elke vorm zit een donker lijntje in zijn eigen kleur:
zo past het bij de dieren en de plekken, die uit blokjes komen (gereedschap/kunst van Vlot).

  d = Doek(40, 40, 20, 38)        b, h, en het punt waar hij op staat
  d.ellips(0, -12, 10, 12, '#e7b64c')      alles ten opzichte van dat punt; y omlaag
  d.hoek = 90; d.schaal = 1.5; d.spiegel = -1      draaien, groter, omgekeerd: geldt voor wat je daarna tekent
  v = Vel(); v.erbij('trechter/op', d); v.bewaar(pad)
"""
import json, math
import numpy as np
from PIL import Image

L = np.array([-0.46, -0.62, 0.64]); L = L / np.linalg.norm(L)
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 - 0.47
DONKER = np.array([64, 40, 78.0]); WARM = np.array([255, 248, 220.0])

def kl(k):
    if isinstance(k, str): k = k.lstrip('#'); return np.array([int(k[i:i + 2], 16) for i in (0, 2, 4)], float)
    return np.array(k, float)
def meng(a, b, t): return kl(a) + (kl(b) - kl(a)) * t
def rand_van(k, t=0.62): return kl(k) * (1 - t) + DONKER * 0.72 * t

def spreid(m):
    u = m.copy(); u[1:] |= m[:-1]; u[:-1] |= m[1:]; u[:, 1:] |= m[:, :-1]; u[:, :-1] |= m[:, 1:]
    return u

class Doek:
    def __init__(s, b, h, ox, oy):
        s.b, s.h, s.ox, s.oy = b, h, ox, oy
        s.px = np.zeros((h, b, 3)); s.a = np.zeros((h, b), bool)
        yy, xx = np.mgrid[0:h, 0:b]; s.xx, s.yy = xx + 0.5 - ox, yy + 0.5 - oy
        s.bay = np.tile(BAYER, (h // 4 + 1, b // 4 + 1))[:h, :b]
        s.hoek = 0.0; s.schaal = 1.0; s.spiegel = 1; s.sx = 0.0; s.sy = 0.0; s.rand = True; s.masker = None
    def uv(s):
        r = math.radians(-s.hoek); x = (s.xx - s.sx) / s.schaal; y = (s.yy - s.sy) / s.schaal
        return (math.cos(r) * x - math.sin(r) * y) * s.spiegel, math.sin(r) * x + math.cos(r) * y
    def verf(s, m, n, kleur, rand=None, sterk=1.0, af=0.0, lijn=None):
        """m = waar, n = (nx, ny, nz) in de eigen richting van de vorm"""
        if s.masker is not None: m = m & s.masker
        if not m.any(): return s
        r = math.radians(s.hoek); nx, ny, nz = n; nx = nx * s.spiegel
        sx, sy = math.cos(r) * nx - math.sin(r) * ny, math.sin(r) * nx + math.cos(r) * ny
        t = np.clip(((sx * L[0] + sy * L[1] + nz * L[2]) - 0.62) * 1.5 * sterk + af, -1, 1)
        t = np.clip(np.round(t * 2.5 + s.bay * 0.8) / 2.5, -1, 1)
        k = kl(kleur); uit = np.where((t < 0)[..., None], k + (DONKER - k) * (-t[..., None]) * 0.5, k + (WARM - k) * t[..., None] * 0.55)
        if s.rand if rand is None else rand:
            buiten = spreid(m) & ~m
            if s.masker is not None: buiten &= s.masker
            s.px[buiten] = rand_van(kleur) if lijn is None else kl(lijn); s.a |= buiten
        s.px[m] = uit[m]; s.a |= m
        return s
    # ---------------------------------------------------------------- vormen
    def ellips(s, cx, cy, rx, ry, kleur, hoek=0.0, **k):
        u, v = s.uv(); r = math.radians(-hoek); u, v = u - cx, v - cy
        u, v = math.cos(r) * u - math.sin(r) * v, math.sin(r) * u + math.cos(r) * v
        a, b = u / rx, v / ry; q = a * a + b * b; z = np.sqrt(np.clip(1 - q, 0, 1)); r2 = math.radians(hoek)
        return s.verf(q <= 1, (math.cos(r2) * a - math.sin(r2) * b, math.sin(r2) * a + math.cos(r2) * b, z), kleur, **k)
    def staaf(s, x0, y0, x1, y1, r0, kleur, r1=None, **k):
        """een worstje van (x0, y0) naar (x1, y1)"""
        r1 = r0 if r1 is None else r1; u, v = s.uv(); dx, dy = x1 - x0, y1 - y0; l2 = max(1e-6, dx * dx + dy * dy)
        t = np.clip(((u - x0) * dx + (v - y0) * dy) / l2, 0, 1); ex, ey = u - (x0 + t * dx), v - (y0 + t * dy); r = r0 + (r1 - r0) * t
        d = np.hypot(ex, ey) / r
        return s.verf(d <= 1, (ex / r, ey / r, np.sqrt(np.clip(1 - d * d, 0, 1))), kleur, **k)
    def slang(s, punten, r0, kleur, r1=None, **k):
        """een buis langs punten: eerst overal het lijntje, dan de buis, zodat er geen naden zijn"""
        r1 = r0 if r1 is None else r1; u, v = s.uv(); n = len(punten) - 1; best = np.full(u.shape, 9.0); nx = np.zeros(u.shape); ny = np.zeros(u.shape)
        for i in range(n):
            (x0, y0), (x1, y1) = punten[i], punten[i + 1]; dx, dy = x1 - x0, y1 - y0; l2 = max(1e-6, dx * dx + dy * dy)
            t = np.clip(((u - x0) * dx + (v - y0) * dy) / l2, 0, 1); ex, ey = u - (x0 + t * dx), v - (y0 + t * dy)
            r = r0 + (r1 - r0) * ((i + t) / n); d = np.hypot(ex, ey) / r; w = d < best
            best = np.where(w, d, best); nx = np.where(w, ex / r, nx); ny = np.where(w, ey / r, ny)
        return s.verf(best <= 1, (nx, ny, np.sqrt(np.clip(1 - best * best, 0, 1))), kleur, **k)
    def doos(s, x0, y0, x1, y1, kleur, rond=0.0, bol=0.0, **k):
        u, v = s.uv(); cx, cy, hx, hy = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
        qx, qy = np.abs(u - cx) - (hx - rond), np.abs(v - cy) - (hy - rond)
        d = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - rond
        nx, ny = (u - cx) / hx * bol, (v - cy) / hy * bol
        return s.verf(d <= 0, (nx, ny, np.sqrt(np.clip(1 - nx * nx - ny * ny, 0, 1))), kleur, **k)
    def kegel(s, v0, w0, v1, w1, kleur, cx=0.0, krom=1.0, **k):
        """rond van opzij: halve breedte w0 op hoogte v0, w1 op v1"""
        u, v = s.uv(); t = np.clip((v - v0) / (v1 - v0), 0, 1) ** krom; w = w0 + (w1 - w0) * t; a = (u - cx) / np.maximum(w, 0.01)
        return s.verf((np.abs(a) <= 1) & (v >= min(v0, v1)) & (v <= max(v0, v1)), (a * 0.95, np.zeros(u.shape), np.sqrt(np.clip(1 - a * a * 0.9, 0, 1))), kleur, **k)
    def vlak(s, punten, kleur, n=(0, 0, 1), **k):
        u, v = s.uv(); m = np.zeros(u.shape, bool); j = len(punten) - 1
        for i in range(len(punten)):
            (xi, yi), (xj, yj) = punten[i], punten[j]; c = ((yi > v) != (yj > v)) & (u < (xj - xi) * (v - yi) / ((yj - yi) or 1e-9) + xi); m ^= c; j = i
        o = np.ones(u.shape)
        return s.verf(m, (o * n[0], o * n[1], o * n[2]), kleur, **k)
    def lijn(s, punten, kleur, dik=0.6, **k):
        k.setdefault('rand', False); u, v = s.uv(); m = np.zeros(u.shape, bool)
        for (x0, y0), (x1, y1) in zip(punten, punten[1:]):
            dx, dy = x1 - x0, y1 - y0; l2 = max(1e-6, dx * dx + dy * dy); t = np.clip(((u - x0) * dx + (v - y0) * dy) / l2, 0, 1)
            m |= np.hypot(u - (x0 + t * dx), v - (y0 + t * dy)) <= dik / min(1.0, s.schaal) ** 0.5
        o = np.ones(u.shape); return s.verf(m, (o * 0, o * 0, o * 0.97), kleur, **k)
    def boog(s, cx, cy, r, a0, a1, kleur, dik=0.6, ry=None, n=14, **k):
        p = [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + (ry or r) * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]
        return s.lijn(p, kleur, dik, **k)
    def stip(s, x, y, kleur, b=1, h=1):
        """losse pixels; x, y in de eigen richting, maar de pixel blijft recht"""
        r = math.radians(s.hoek); x *= s.spiegel; X = math.cos(r) * x - math.sin(r) * y; Y = math.sin(r) * x + math.cos(r) * y
        i, j = int(math.floor(X * s.schaal + s.sx + s.ox)), int(math.floor(Y * s.schaal + s.sy + s.oy))
        s.px[max(0, j):j + h, max(0, i):i + b] = kl(kleur); s.a[max(0, j):j + h, max(0, i):i + b] = True; return s
    def alleen_op(s, wat=None):
        """wat je nu tekent blijft binnen wat er al is; alleen_op(None) zet het uit"""
        s.masker = s.a.copy() if wat else None; return s
    def beeld(s):
        u = np.zeros((s.h, s.b, 4), np.uint8); u[..., :3] = np.clip(s.px, 0, 255); u[..., 3] = s.a * 255; return Image.fromarray(u, 'RGBA')

class Vel:
    """Plaatjes bij elkaar op een vel, met een .json erbij zoals de dieren die hebben: x, y, b, h, en dx, dy vanaf het voetpunt."""
    def __init__(s): s.p = []
    def erbij(s, naam, d, im=None):
        im = im or d.beeld(); k = im.getbbox() or (0, 0, 1, 1); s.p.append((naam, im.crop(k), k[0] - d.ox, k[1] - d.oy)); return s
    def bewaar(s, pad, breed=512):
        x = y = rij = 0; uit = {}; plek = []
        for naam, im, dx, dy in sorted(s.p, key=lambda q: -q[1].size[1]):
            b, h = im.size
            if x + b > breed: x, y, rij = 0, y + rij + 1, 0
            uit[naam] = {"x": x, "y": y, "b": b, "h": h, "dx": int(dx), "dy": int(dy)}; plek.append((im, x, y)); x += b + 1; rij = max(rij, h)
        v = Image.new('RGBA', (breed, y + rij), (0, 0, 0, 0))
        for im, x, y in plek: v.paste(im, (x, y))
        v.save(pad + '.png', optimize=True); open(pad + '.json', 'w').write('{"platen":{\n' + ',\n'.join('"%s":%s' % (k, json.dumps(uit[k], separators=(',', ':'))) for k in sorted(uit)) + '\n}}\n')
        print(pad, v.size, len(uit), 'platen')
