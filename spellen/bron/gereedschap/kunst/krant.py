# SPDX-License-Identifier: GPL-3.0-or-later
"""De plaatjes van de krant: het bureau, de schaar, de foto's (echt uit de plek gemaakt), en kleine dingen voor de stad.
     python3 gereedschap/kunst/krant.py <map van het spel> [bureau schaar foto spul]
Alles op 1 kunstpixel, in dezelfde stijl als de plekken: weinig kleuren, rasters in plaats van verlopen, een donkere rand."""
import sys, json, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
SPEL = sys.argv[1]; UIT = SPEL + '/beeld/krant'; os.makedirs(UIT, exist_ok=True)
WAT = sys.argv[2:] or ['bureau', 'schaar', 'foto', 'spul']
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
def hx(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
def raster(w, h): return np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
def bewaar(im, naam): im.save(f'{UIT}/{naam}.png', optimize=True); print(naam, im.size, os.path.getsize(f'{UIT}/{naam}.png'))

def bureau():
    """Donker hout van bovenaf, met het licht van de lamp erop: vier tinten per plank, het licht in trappen met een raster."""
    r = np.random.default_rng(8); W, H = 270, 600
    licht = [hx(c) for c in ('2c2130', '3a2a33', '4b3436', '5e4239', '74543f', '8b6848')]
    y, x = np.mgrid[0:H, 0:W]
    d = np.sqrt(((x - 150) / 170.0) ** 2 + ((y - 170) / 250.0) ** 2)
    l = np.clip(1.15 - d, 0, 1) * 2.9 + 1.5
    plank = np.zeros((H, W)); ys = 0
    while ys < H:
        h = int(r.integers(30, 42)); tint = r.uniform(-0.35, 0.35)
        nerf = np.cumsum(r.normal(0, 0.5, W)) ; nerf = (nerf - nerf.mean()) / (abs(nerf).max() + 1e-6) * 3
        for k in range(h):
            if ys + k >= H: break
            plank[ys + k] = tint + 0.16 * np.sin((k + nerf) * 0.9 + r.uniform(0, 0.3)) + (0.12 if k == 1 else 0) - (1.1 if k == 0 else 0)
        for _ in range(int(r.integers(1, 3))):                       # een kwast
            kx, ky = int(r.integers(10, W - 10)), ys + int(r.integers(8, max(9, h - 8)))
            q = np.sqrt(((x - kx) / 9.0) ** 2 + ((y - ky) / 3.5) ** 2); plank += np.where((q < 1) & (y > ys) & (y < ys + h), -0.35 * (1 - q) - 0.1 * (np.sin(q * 12) > 0.3), 0)
        nx = int(r.integers(40, W - 40)); plank[ys:ys + h, nx:nx + 1] -= 0.9   # een naad
        ys += h
    # een koffiekring, en inktspatten
    for cx, cy, rr in ((236, 214, 17), (30, 470, 15)):
        q = np.sqrt((x - cx) ** 2 + (y - cy) ** 2); plank -= np.where(abs(q - rr) < 1.3, 0.55, 0) * (r.random((H, W)) > 0.12)
    for _ in range(26):
        cx, cy, rr = r.integers(0, W), r.integers(0, H), r.uniform(0.6, 2.2); plank -= np.where((x - cx) ** 2 + (y - cy) ** 2 < rr ** 2, 1.2, 0)
    v = np.clip(np.floor(l + plank + raster(W, H) * 0.95), 0, 5).astype(int)
    bewaar(Image.fromarray(np.array(licht, np.uint8)[v]), 'bureau')

def omlijn(im, kleur=(38, 30, 44, 255)):
    a = np.array(im); op = a[..., 3] > 128; rand = np.zeros_like(op)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): rand |= np.roll(np.roll(op, dx, 1), dy, 0)
    a[~op] = 0; a[rand & ~op] = kleur
    return Image.fromarray(a)

def schaar():
    """Twee standen naast elkaar: open en dicht. De punt wijst naar rechts; het draaipunt zit in het midden."""
    K = 8; B, H = 34, 26; uit = Image.new('RGBA', (B * 2, H))
    for i, hoek in enumerate((17, 3)):
        im = Image.new('RGBA', (B * K, H * K)); cx, cy = 17 * K, 13 * K
        for kant in (1, -1):
            a = np.radians(hoek * kant); c, s = np.cos(a), np.sin(a)
            def p(x, y): return (cx + (x * c - y * s) * K, cy + (x * s + y * c) * K)
            d = ImageDraw.Draw(im)
            d.polygon([p(-3, -1.3 * kant), p(3, -1.9 * kant), p(15, -0.1 * kant), p(3, 1.1 * kant), p(-3, 1.2 * kant)], fill=(208, 216, 226, 255) if kant > 0 else (166, 178, 196, 255))
            d.line([p(-2, 0), p(-7, 1.6 * kant)], fill=(190, 62, 54, 255), width=int(2.6 * K))
            ox, oy = p(-11, 3.4 * kant); rr = 4.3 * K
            d.ellipse([ox - rr, oy - rr * 0.86, ox + rr, oy + rr * 0.86], outline=(203, 68, 56, 255), width=int(2.1 * K))
        ImageDraw.Draw(im).ellipse([cx - K, cy - K, cx + K, cy + K], fill=(70, 62, 84, 255))
        uit.paste(omlijn(im.resize((B, H), Image.BOX).point(lambda v: v)), (i * B, 0))
    bewaar(uit, 'schaar')

def plek(id_, dingen, avond=True):
    """Een plek als plaatje: de achtergrond met deze dingen erop, zoals het spel ze neerzet (kern/platen.gd: naar_pixel)."""
    m = f'{SPEL}/plekken/{id_}'
    p = json.load(open(m + '/plek.json')); pl = json.load(open(m + '/dingen.json'))['platen']; vel = Image.open(m + '/dingen.png').convert('RGBA')
    im = Image.open(m + ('/avond.png' if avond else '/achter.png')).convert('RGBA'); o = p['oorsprong']
    for d in sorted(p['dingen'], key=lambda d: (not d.get('ver', False), d['x'] + d['z'] + d.get('d', 0))):
        if d['id'] not in dingen and not d['id'].startswith('vast_'): continue
        n = dingen.get(d['id']) or d['plaat']; n = n + '@avond' if avond and n + '@avond' in pl else n
        if n not in pl: continue
        q = pl[n]; x = round((d['x'] - d['z']) * 2) + o[0] + q['dx']; y = round(d['x'] + d['z'] - 2 * d['y']) + o[1] + q['dy']
        im.alpha_composite(vel.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])), (max(0, x), max(0, y)), (max(0, -x), max(0, -y)))
    return im

def grijs(im, licht=1.0, vaag=0.0, korrel=0.10, zaad=3, tinten=6, rand=True):
    """Een foto: grijs, een beetje bewogen, met korrel, in zes tinten met een raster."""
    r = np.random.default_rng(zaad); g = np.array(im.convert('RGB')).astype(float) @ np.array([0.33, 0.5, 0.17]) / 255.0
    if vaag: g = np.array(Image.fromarray((g * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(vaag))).astype(float) / 255.0
    lo, hi = np.percentile(g, 2), np.percentile(g, 98.5); g = np.clip((g - lo) / max(0.05, hi - lo), 0, 1) ** 1.05 * licht
    h, w = g.shape; y, x = np.mgrid[0:h, 0:w]
    if rand: g *= np.clip(1.25 - 0.62 * (((x - w / 2) / (w / 2)) ** 2 + ((y - h / 2) / (h / 2)) ** 2), 0.3, 1.0)
    g = np.clip(g + r.normal(0, korrel * 0.45, g.shape), 0, 1)
    kl = np.array([hx(c) for c in ('1d1b24', '37343f', '5a5661', '837e84', 'b1aba8', 'dcd5c9', 'f1ead9')], np.uint8)
    return Image.fromarray(kl[np.clip(np.floor(g * (len(kl) - 1) + raster(w, h) * 0.98), 0, len(kl) - 1).astype(int)])

def foto():
    alles = {k: None for k in ('woonboot', 'rook', 'bult', 'lantaarn', 'bootjes', 'emmer')}
    heel = plek('gracht', alles); bewaar(heel.convert('RGB'), 'proef_heel')
    # wat Meeuw liet zien: alleen de bult, dichtbij, vaag en donker
    stuk = heel.crop((104, 176, 184, 232)).resize((160, 112), Image.NEAREST)
    bewaar(grijs(stuk, 0.92, 1.6, 0.14), 'foto_bult')
    alles['boomstam'] = alles.pop('bult')
    bewaar(grijs(plek('gracht', alles).crop((74, 128, 234, 240)), 1.0, 0.5, 0.08), 'foto_heel')

def kurk():
    """Het prikbord van dichtbij: kurk met korrels, en lichtere vlakken waar ooit iets hing."""
    r = np.random.default_rng(12); W, H = 270, 600; kl = [hx(c) for c in ('7a5236', '8f6541', 'a5784e', 'b98a5c', 'c99c6c')]; y, x = np.mgrid[0:H, 0:W]
    v = np.full((H, W), 2.3) + 0.9 * np.clip(1 - np.sqrt(((x - 130) / 190) ** 2 + ((y - 210) / 320) ** 2), -0.6, 1)
    for _ in range(9):
        a, b, c, d = r.integers(0, W - 50), r.integers(0, H - 60), r.integers(40, 80), r.integers(36, 70); v[b:b + d, a:a + c] += 0.45
    for _ in range(3400): v[r.integers(0, H), r.integers(0, W)] -= r.uniform(0.6, 1.8)
    for _ in range(900): a, b = r.integers(0, W - 1), r.integers(0, H); v[b, a:a + 2] += 0.9
    bewaar(Image.fromarray(np.array(kl, np.uint8)[np.clip(np.floor(v + raster(W, H) * 0.9 - 0.45), 0, 4).astype(int)]), 'kurk')

def foto2():
    d = {k: None for k in ('woonboot', 'rook', 'bult', 'lantaarn', 'hekken', 'kraam', 'vlaggen', 'luifel')}
    heel = plek('gracht', d, avond=False)
    bewaar(grijs(heel.crop((0, 70, 160, 182)), 1.05, 0.0, 0.05, rand=False), 'foto_hotel'); bewaar(grijs(heel.crop((110, 196, 270, 308)), 1.05, 0.0, 0.05, rand=False), 'foto_kraam')
    if os.path.exists(SPEL + '/plekken/pontkade/plek.json'):
        p = plek('pontkade', {k: None for k in ('pont', 'bank', 'luik', 'boei', 'rook')}, avond=False); bewaar(grijs(p.crop((110, 110, 270, 222)), 1.05, 0.0, 0.05, rand=False), 'foto_pont')
        bewaar(grijs(plek('pontkade', {'boei': None}, avond=True).crop((110, 60, 270, 172)), 0.9, 0.0, 0.08), 'foto_overkant')

PLAATSEN = {'bult': (0.37, 0.54), 'tak': (0.57, 0.48), 'raam': (0.19, 0.16), 'hoed': (0.66, 0.19), 'eend': (0.30, 0.84)}      # zoals in schermen/uitsnede/uitsnede.gd
def groot():
    """De hele foto van Meeuw: dinsdagavond in de gracht, alles erop. En de vijf uitsneden die je eruit kunt halen."""
    im = plek('gracht', {k: None for k in ('woonboot', 'rook', 'boomstam', 'lantaarn', 'bootjes', 'emmer', 'luifel')}); d = ImageDraw.Draw(im)
    a = np.array(im).astype(float); y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]                                  # links ligt de stam in het donker: daar is het alleen een bult
    donker = np.clip((132 - x) / 16.0, 0, 1) * np.clip(1.6 - np.sqrt(((x - 104) / 27.0) ** 2 + ((y - 207) / 17.0) ** 2), 0, 1); a[..., :3] *= (1 - 0.9 * donker)[..., None]; licht = np.clip(1.25 - np.sqrt(((x - 152) / 34.0) ** 2 + ((y - 196) / 36.0) ** 2), 0, 1); a[..., :3] = np.clip(a[..., :3] * (1 + 0.5 * licht)[..., None], 0, 255); im = Image.fromarray(a.astype(np.uint8)); d = ImageDraw.Draw(im)
    d.rectangle([47, 97, 58, 110], fill=(255, 214, 120, 255)); d.ellipse([49, 99, 56, 106], fill=(60, 50, 70, 255)); d.rectangle([48, 106, 57, 110], fill=(60, 50, 70, 255)); d.rectangle([49, 102, 52, 104], fill=(20, 18, 26, 255)); d.rectangle([54, 102, 57, 104], fill=(20, 18, 26, 255))
    h = Image.open(UIT + '/spul_hoed.png').convert('RGBA').crop((0, 0, 22, 12)); im.alpha_composite(h, (167, 121))
    m = SPEL + '/beeld/dieren/eend'; pl = json.load(open(m + '.json'))['platen']; q = pl.get('eend/slaaptA/1') or pl.get('eend/slaapt/1') or pl['eend/zit/1']; e = Image.open(m + '.png').convert('RGBA').crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])); im.alpha_composite(e, (82 + q['dx'], 284 + q['dy']))
    im = im.crop((0, 90, 270, 306)); g = grijs(im, 1.05, 0.35, 0.07, zaad=5); bewaar(g, 'foto_groot'); W, H = g.size; b, hh = W * 0.36, W * 0.36 * 0.7
    for n, (fx, fy) in PLAATSEN.items():
        cx, cy = min(max(fx * W, b / 2), W - b / 2), min(max(fy * H, hh / 2), H - hh / 2)
        if n != 'bult': bewaar(g.crop((int(cx - b / 2), int(cy - hh / 2), int(cx + b / 2), int(cy + hh / 2))).resize((160, 112), Image.NEAREST), 'foto_' + n)

def laatste():
    """De laatste foto: scherp dit keer. De stam, de tak, en eronder twee lichte vlekken en een lange lijn die geen tak is."""
    im = plek('gracht', {k: None for k in ('woonboot', 'boomstam', 'emmer')}, avond=False); d = ImageDraw.Draw(im, 'RGBA')
    d.ellipse([120, 226, 128, 231], fill=(250, 250, 236, 235)); d.ellipse([134, 228, 142, 233], fill=(250, 250, 236, 235)); d.ellipse([123, 227, 126, 230], fill=(40, 40, 52, 255)); d.ellipse([137, 229, 140, 232], fill=(40, 40, 52, 255))
    d.line([(146, 234), (160, 237), (176, 235), (190, 239)], fill=(222, 232, 226, 190), width=2)
    bewaar(grijs(im.crop((74, 148, 234, 260)), 1.1, 0.0, 0.03, rand=False), 'foto_laatste')

def klein(naam, b, h, teken, K=8):
    """Een klein ding: groot getekend, verkleind tot kunstpixels, met een donkere rand eromheen."""
    im = Image.new('RGBA', ((b) * K, (h) * K)); d = ImageDraw.Draw(im); teken(d, K)
    a = np.array(im.resize((b, h), Image.BOX)); a[..., 3] = np.where(a[..., 3] > 110, 255, 0)
    bewaar(omlijn(Image.fromarray(a), (44, 32, 44, 255)), 'spul_' + naam)

def spul():
    def fiets(d, K):
        k = lambda *p: [(x * K, y * K) for x, y in p]
        for cx in (10, 33):
            d.ellipse([(cx - 8) * K, 11 * K, (cx + 8) * K, 27 * K], outline=(74, 70, 84, 255), width=int(1.9 * K)); d.ellipse([(cx - 1.4) * K, 17.6 * K, (cx + 1.4) * K, 20.4 * K], fill=(150, 156, 166, 255))
        r = (150, 74, 52, 255)
        for p in (((10, 19), (17, 8)), ((17, 8), (30, 8)), ((30, 8), (21, 19)), ((21, 19), (10, 19)), ((17, 8), (21, 19)), ((30, 6), (33, 19))): d.line(k(*p), fill=r, width=int(1.9 * K))
        d.line(k((29, 5), (34, 4)), fill=(120, 126, 138, 255), width=int(1.8 * K)); d.line(k((13, 7), (20, 7)), fill=(58, 44, 52, 255), width=int(2.4 * K))
        for p in (((24, 9), (23, 17)), ((15, 12), (14, 20)), ((34, 20), (36, 27))): d.line(k(*p), fill=(92, 140, 92, 255), width=int(1.5 * K))        # wier
    def hoed(d, K):
        d.rectangle([5 * K, 2 * K, 17 * K, 13 * K], fill=(52, 46, 64, 255)); d.rectangle([5 * K, 10 * K, 17 * K, 12.4 * K], fill=(201, 158, 62, 255)); d.rectangle([2 * K, 12.6 * K, 20 * K, 15 * K], fill=(40, 36, 52, 255)); d.rectangle([6.4 * K, 3 * K, 7.8 * K, 9 * K], fill=(92, 86, 112, 255))
    def klapstoel(d, K):
        k = lambda *p: [(x * K, y * K) for x, y in p]; h = (150, 104, 62, 255)
        d.line(k((3, 24), (18, 10)), fill=h, width=int(1.9 * K)); d.line(k((6, 11), (19, 24)), fill=h, width=int(1.9 * K)); d.line(k((3, 2), (7, 13)), fill=h, width=int(1.9 * K))
        d.polygon(k((3, 2), (6, 2), (9, 13), (6, 13)), fill=(206, 82, 66, 255)); d.polygon(k((6, 11), (19, 9), (20, 12), (8, 14)), fill=(206, 82, 66, 255)); d.polygon(k((10, 10.4), (13, 10), (14, 13), (11, 13.4)), fill=(242, 228, 200, 255))
    def roeispaan(d, K):
        k = lambda *p: [(x * K, y * K) for x, y in p]
        d.line(k((2, 5), (36, 17)), fill=(176, 128, 78, 255), width=int(2.2 * K)); d.polygon(k((32, 12), (44, 15), (46, 21), (36, 20)), fill=(206, 160, 102, 255))
    def broodje(d, K):
        d.ellipse([1 * K, 1 * K, 13 * K, 7 * K], fill=(214, 156, 88, 255)); d.rectangle([1 * K, 4.4 * K, 13 * K, 5.8 * K], fill=(122, 170, 92, 255)); d.rectangle([1.4 * K, 5.6 * K, 12.6 * K, 7.6 * K], fill=(228, 180, 118, 255))
    def haak(d, K):
        k = lambda *p: [(x * K, y * K) for x, y in p]
        d.line(k((3, 44), (22, 4)), fill=(150, 104, 62, 255), width=int(1.9 * K)); d.arc([19 * K, 1 * K, 28 * K, 11 * K], 180, 60, fill=(140, 148, 160, 255), width=int(1.8 * K))
    def krantje(d, K):
        d.polygon([(2 * K, 3 * K), (11 * K, 1 * K), (11 * K, 17 * K), (2 * K, 18 * K)], fill=(240, 232, 212, 255)); d.polygon([(11 * K, 1 * K), (20 * K, 3 * K), (20 * K, 18 * K), (11 * K, 17 * K)], fill=(222, 212, 190, 255))
        for y in (5, 8.4, 11.6): d.line([(3.6 * K, y * K), (9.6 * K, (y - 1) * K)], fill=(70, 64, 76, 255), width=int((2.0 if y == 5 else 1.0) * K)); d.line([(12.6 * K, (y - 1) * K), (18.6 * K, y * K)], fill=(70, 64, 76, 255), width=int(1.0 * K))
    def briefje(d, K): d.polygon([(2 * K, 2 * K), (16 * K, 1 * K), (17 * K, 14 * K), (3 * K, 15 * K)], fill=(246, 238, 214, 255)); d.line([(5 * K, 6 * K), (14 * K, 5.4 * K)], fill=(70, 64, 76, 255), width=K); d.line([(5 * K, 9 * K), (12 * K, 8.6 * K)], fill=(70, 64, 76, 255), width=K)
    def handdoek(d, K): d.polygon([(2 * K, 2 * K), (16 * K, 2 * K), (17 * K, 20 * K), (3 * K, 21 * K)], fill=(94, 150, 176, 255)); d.rectangle([2.5 * K, 15 * K, 16.6 * K, 17 * K], fill=(240, 232, 212, 255))
    def boek(d, K):
        d.polygon([(2 * K, 6 * K), (15 * K, 3 * K), (15 * K, 15 * K), (2 * K, 17 * K)], fill=(244, 236, 212, 255)); d.polygon([(15 * K, 3 * K), (28 * K, 6 * K), (28 * K, 17 * K), (15 * K, 15 * K)], fill=(230, 220, 192, 255)); d.line([(15 * K, 3 * K), (15 * K, 15 * K)], fill=(150, 62, 54, 255), width=int(1.4 * K))
        for y in (8, 10.6, 13.2): d.line([(4 * K, (y + 0.6) * K), (13 * K, (y - 1) * K)], fill=(110, 100, 112, 255), width=K); d.line([(17 * K, (y - 1) * K), (26 * K, (y + 0.6) * K)], fill=(110, 100, 112, 255), width=K)
    def folder(d, K): d.polygon([(2 * K, 3 * K), (17 * K, 2 * K), (18 * K, 15 * K), (3 * K, 16 * K)], fill=(56, 74, 72, 255)); d.line([(5 * K, 6 * K), (15 * K, 5.4 * K)], fill=(242, 193, 78, 255), width=int(1.8 * K)); d.line([(5 * K, 10 * K), (14 * K, 9.6 * K)], fill=(240, 232, 212, 255), width=K); d.line([(5 * K, 13 * K), (12 * K, 12.6 * K)], fill=(240, 232, 212, 255), width=K)
    def mand(d, K):
        d.ellipse([2 * K, 2 * K, 15 * K, 12 * K], fill=(222, 170, 102, 255)); d.ellipse([12 * K, 1 * K, 27 * K, 12 * K], fill=(206, 148, 84, 255)); d.polygon([(1 * K, 9 * K), (29 * K, 9 * K), (26 * K, 20 * K), (4 * K, 20 * K)], fill=(160, 112, 66, 255)); d.line([(2 * K, 13 * K), (28 * K, 13 * K)], fill=(120, 82, 50, 255), width=int(1.2 * K)); d.line([(3 * K, 17 * K), (27 * K, 17 * K)], fill=(120, 82, 50, 255), width=int(1.2 * K))
    def deken(d, K):
        d.polygon([(2 * K, 8 * K), (18 * K, 3 * K), (30 * K, 8 * K), (15 * K, 15 * K)], fill=(178, 74, 62, 255)); d.polygon([(2 * K, 8 * K), (15 * K, 15 * K), (15 * K, 18 * K), (2 * K, 11 * K)], fill=(140, 54, 50, 255)); d.polygon([(15 * K, 15 * K), (30 * K, 8 * K), (30 * K, 11 * K), (15 * K, 18 * K)], fill=(120, 44, 44, 255))
        for a in (0.3, 0.6): d.line([((2 + 16 * a) * K, (8 - 5 * a) * K), ((15 + 15 * a) * K, (15 - 7 * a) * K)], fill=(236, 214, 170, 255), width=int(1.4 * K))
    def thermos(d, K): d.rectangle([3 * K, 6 * K, 10 * K, 20 * K], fill=(72, 120, 124, 255)); d.rectangle([3 * K, 11 * K, 10 * K, 13 * K], fill=(236, 226, 200, 255)); d.rectangle([4 * K, 2 * K, 9 * K, 6 * K], fill=(200, 206, 212, 255)); d.rectangle([4 * K, 7 * K, 5.2 * K, 19 * K], fill=(122, 168, 170, 255))
    klein('deken', 32, 20, deken); klein('thermos', 13, 22, thermos)
    def koffer(d, K):
        d.rectangle([2 * K, 5 * K, 22 * K, 19 * K], fill=(150, 96, 62, 255)); d.rectangle([2 * K, 5 * K, 22 * K, 7 * K], fill=(186, 128, 84, 255)); d.rectangle([6 * K, 5 * K, 8 * K, 19 * K], fill=(96, 60, 46, 255)); d.rectangle([16 * K, 5 * K, 18 * K, 19 * K], fill=(96, 60, 46, 255)); d.arc([8 * K, 1 * K, 16 * K, 9 * K], 180, 360, fill=(70, 46, 40, 255), width=int(1.6 * K)); d.rectangle([11 * K, 11 * K, 13 * K, 13 * K], fill=(226, 190, 92, 255))
    def hand(d, K):                                                     # een wijzende hand: doet voor wat Enzo niet zegt
        w = (250, 244, 228, 255); g = (222, 208, 186, 255)
        d.rounded_rectangle([6 * K, 1.4 * K, 10.4 * K, 15 * K], 2.2 * K, fill=w); d.rounded_rectangle([6 * K, 10 * K, 22 * K, 24 * K], 4 * K, fill=w)
        for x in (10.6, 14.6, 18.4): d.rounded_rectangle([x * K, 9 * K, (x + 3.6) * K, 16 * K], 1.8 * K, fill=w); d.line([(x * K, 11 * K), (x * K, 16 * K)], fill=g, width=int(0.9 * K))
        d.polygon([(1.4 * K, 13 * K), (4 * K, 11.6 * K), (8 * K, 17 * K), (8 * K, 22 * K)], fill=w); d.rectangle([8 * K, 23 * K, 21 * K, 28 * K], fill=(47, 138, 125, 255)); d.rectangle([8 * K, 23 * K, 21 * K, 24.4 * K], fill=(96, 180, 164, 255))
    klein('hand', 24, 30, hand)
    klein('koffer', 25, 21, koffer)
    klein('boek', 30, 20, boek); klein('folder', 20, 18, folder); klein('mand', 30, 22, mand)
    klein('fiets', 44, 30, fiets); klein('hoed', 22, 17, hoed); klein('klapstoel', 23, 26, klapstoel); klein('roeispaan', 48, 24, roeispaan); klein('broodje', 15, 9, broodje); klein('haak', 30, 46, haak); klein('krantje', 22, 20, krantje); klein('briefje', 19, 17, briefje); klein('handdoek', 19, 23, handdoek)
for w in WAT: globals()[w]()
