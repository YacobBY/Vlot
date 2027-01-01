# SPDX-License-Identifier: GPL-3.0-or-later
"""Alles wat verhaal 2 (Twaalf uur op de brug) aan beeld nodig heeft, uit de kast gehaald:  python3 gereedschap/kunst/brug.py
   spel/plekken/brug/        het uitzicht uit het raam van de redactie (kast/beeld/bron_brug), als plek: dag en nacht, met de ramen, de lantaarn, de boot en de lijst als losse dingen
   spel/beeld/klein.*        de mensen op de brug: gewone dieren, verkleind (klein/<wie>/<houding>/<kijkt>); en de vlag op de snackbar in drie kleuren
   spel/beeld/krant/foto_*   de foto's van verhaal 2, grijs en met een raster, zoals die van verhaal 1
   en de vellen bron_broers, bron_tekening, bron_papier en de dieren die erbij horen"""
import json, os, shutil, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
HIER = os.path.dirname(os.path.abspath(__file__)); SPEL = HIER + '/../../spel'; KAST = HIER + '/../../../../kast'; FOTO = SPEL + '/beeld/krant/'
sys.argv = [sys.argv[0], SPEL, 'niets']; niets = lambda: None
bron = open(HIER + '/krant.py', encoding='utf-8').read().replace("for w in WAT: globals()[w]()", ""); exec(compile(bron, 'krant.py', 'exec'))      # grijs() en plek() van verhaal 1

def vel(pad): return json.load(open(pad + '.json'))['platen'], Image.open(pad + '.png').convert('RGBA')
V = {n: vel(f'{KAST}/beeld/{n}') for n in ('bron_brug', 'bron_tekening', 'bron_broers', 'bron_spul', 'bron_papier', 'bron_kleur')}
def plaat(v, n): P, I = V[v]; q = P[n]; return I.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])), q['dx'], q['dy']
def op(doek, v, n, x=0, y=0, keer=1):
    im, dx, dy = plaat(v, n); im = im.resize((im.width * keer, im.height * keer), 0) if keer > 1 else im; X, Y = int(x + dx * keer), int(y + dy * keer)
    doek.alpha_composite(im, (max(0, X), max(0, Y)), (max(0, -X), max(0, -Y)))
def pak_in(platen, pad, breed=512):
    """losse plaatjes -> een vel met een json erbij, zoals de bak van de kunst het doet"""
    x = y = h = 0; uit = {}; plek_ = []
    for n, (im, dx, dy) in sorted(platen.items(), key=lambda q: -q[1][0].height):
        if x + im.width > breed: x, y, h = 0, y + h + 1, 0
        uit[n] = dict(x=x, y=y, b=im.width, h=im.height, dx=int(dx), dy=int(dy)); plek_.append((im, x, y)); x += im.width + 1; h = max(h, im.height)
    d = Image.new('RGBA', (breed, y + h))
    for im, a, b in plek_: d.paste(im, (a, b))
    d.save(pad + '.png', optimize=True); json.dump({'platen': dict(sorted(uit.items()))}, open(pad + '.json', 'w'), indent=0); print(os.path.relpath(pad, HIER + '/../..'), d.size, len(uit))

def brug():
    m = SPEL + '/plekken/brug'; os.makedirs(m, exist_ok=True); ox, oy = 135, 110; platen = {}
    plaat('bron_brug', 'achter_dag')[0].convert('RGB').save(m + '/achter.png', optimize=True); plaat('bron_brug', 'achter_nacht')[0].convert('RGB').save(m + '/avond.png', optimize=True)
    for n in V['bron_brug'][0]:
        if '/' not in n: continue
        deel, rest = n.split('/', 1); im, dx, dy = plaat('bron_brug', n)
        if rest.split('/')[0] in ('huib', 'siem'): platen[rest + ('@avond' if deel == 'nacht' else '')] = (im, dx, dy); continue
        platen[rest + ('@avond' if deel == 'nacht' else '')] = (im, dx - ox, dy - oy)
    platen['map'] = platen['map@avond']
    for a in ('links', 'rechts'):                                   # overdag staan de ramen ook wel eens open of is er licht: dan is het gewoon het lege raam
        for s in ('licht', 'open'): platen.setdefault(f'{a}#{s}', platen[f'{a}#donker'])
    for a in ('aan', 'zwak'): platen.setdefault(f'lantaarn#{a}', platen['lantaarn#uit'])
    platen['niets'] = (Image.new('RGBA', (1, 1)), 0, 0); pak_in(platen, m + '/dingen', 1100)
    for naam, lijst in (('boven', 'dag/lijst'), ('boven_avond', 'nacht/lijst')):      # op een lange telefoon: nog meer muur boven het raam
        im = plaat('bron_brug', lijst)[0]; hoek = im.crop((0, 0, 24, 16)).convert('RGB'); d = Image.new('RGB', (270, 120))
        for y in range(0, 120, 16):
            for x in range(0, 270, 24): d.paste(hoek, (x, y + 8 - 8))
        d.save(f'{m}/{naam}.png', optimize=True)
    ding = lambda i, p, d, ver, beeld=None, ms=0: dict(id=i, plaat=p, x=0, z=0, y=0, d=d, ver=ver, beeld=beeld or [p], ms=ms, lus=bool(ms), avond=p + '@avond')
    P = {'id': 'brug', 'naam': 'De brug', 'gebied': 'monding', 'binnen': False, 'maat': [270, 360], 'oorsprong': [ox, oy], 'geluid': 'water', 'vloer': [[115, 115], [245, 115], [245, 135], [115, 135]], 'staan': {'bezoek': [150, 110, 3]}, 'uitgangen': [], 'blok': [],
        'dingen': [ding('raam_links', 'links#donker', 0, True), ding('raam_rechts', 'rechts#donker', 0, True), ding('lantaarn', 'lantaarn#uit', 0, True), ding('boot', 'boot#0', 1, True, ['boot#0', 'boot#1'], 620), ding('map', 'map', 40, False), ding('lijst', 'lijst', 200, False)],
        'grapjes': [], 'verstop': [], 'avond': {'tint': [0.62, 0.64, 0.86], 'lichtjes': [[135, 148, 40]]}}
    json.dump(P, open(m + '/plek.json', 'w'), ensure_ascii=False, indent=1)
    i = json.load(open(SPEL + '/plekken/index.json')); i['plekken']['brug'] = {'naam': 'De brug', 'gebied': 'monding', 'binnen': False, 'maat': [270, 360], 'uitgangen': [], 'avond': True, 'voor': False, 'dingen': True}
    open(SPEL + '/plekken/index.json', 'w').write('{"plekken":{\n' + ',\n'.join(f' "{k}":' + json.dumps(v, ensure_ascii=False, separators=(',', ':')) for k, v in sorted(i['plekken'].items())) + '\n}}\n')

def verklein(im, s):
    a = np.asarray(im).astype(float) / 255; a[..., :3] *= a[..., 3:]; b = Image.fromarray((a * 255).round().astype('uint8'), 'RGBA').resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
    c = np.asarray(b).astype(float) / 255; al = c[..., 3:]; rgb = np.where(al > .02, c[..., :3] / np.maximum(al, .02), 0).clip(0, 1); return Image.fromarray((np.concatenate([rgb, (al > .45).astype(float)], -1) * 255).round().astype('uint8'), 'RGBA')
WIE = ['geit', 'haas', 'das', 'hamster', 'ezel', 'bever', 'eend', 'zeehond', 'reiger', 'krantenmuis', 'otter@pont', 'meeuw@foto']; S = .62
def klein():
    platen = {}
    for wie in WIE:
        P, I = vel(f'{KAST}/beeld/dieren/{wie}')
        for h in ('rust', 'loopA', 'loopM', 'loopB', 'kijk', 'wijs', 'schrik', 'knipper', 'blij', 'praatA', 'sip'):
            for k in (0, 1, 2, 3):
                q = P.get(f'{wie}/{h}/{k}')
                if q: platen[f"{wie.split('@')[0]}/{h}/{k}"] = (verklein(I.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])), S), round(q['dx'] * S), round(q['dy'] * S))
    for n in ('rood', 'blauw', 'geel', 'groen'): im, dx, dy = plaat('bron_kleur', 'paraplu_' + n); platen['paraplu/' + n] = (verklein(im, .66), round(dx * .66), round(dy * .66))
    for n in ('rood', 'blauw', 'geel'): platen['koffer/' + n] = plaat('bron_kleur', 'koffer_' + n)
    for i in range(4):                                              # de vlag op de snackbar: groen is echt, geel en rood is wat iemand zich herinnert
        im, dx, dy = plaat('bron_spul', f'vlag_groen#{i}'); a = np.asarray(im).astype(int); r, g, b = a[..., 0], a[..., 1], a[..., 2]; doek = (g > r + 8) & (a[..., 3] > 0); platen[f'vlag/groen#{i}'] = (im, dx, dy)
        for n, kl in (('geel', (250, 206, 92)), ('rood', (226, 92, 78))):
            c = a.copy(); l = (g / 190.0).clip(.45, 1.15)
            for k in range(3): c[..., k] = np.where(doek, (kl[k] * l).clip(0, 255), c[..., k])
            platen[f'vlag/{n}#{i}'] = (Image.fromarray(c.astype('uint8'), 'RGBA'), dx, dy)
    pak_in(platen, SPEL + '/beeld/klein', 1024)

def letter(maat, naam='Leesletter-Bold'): return ImageFont.truetype(f'{SPEL}/letters/{naam}.ttf', maat)
def schuin(im, s=.2): w, h = im.size; return im.transform((w, h), Image.AFFINE, (1, s, -s * h * .5, 0, 1, 0), Image.BICUBIC)
def brief(regels, b=160, h=112, maat=12, kleur=(56, 62, 96), schuin_=True, rand=True):
    d = Image.new('RGB', (b, h), (126, 112, 108)); t = Image.new('RGBA', (b - 16, h - 14), (250, 244, 228, 255)); q = Image.new('RGBA', t.size); p = ImageDraw.Draw(q); f = letter(maat)
    y = (t.height - len(regels) * maat * 1.35) / 2
    for r in regels: p.text((10, y), r, font=f, fill=kleur); y += maat * 1.35
    t.alpha_composite(schuin(q) if schuin_ else q); d.paste(t, (8, 7)); return d
def fotos():
    F = lambda im, naam, **k: bewaar(grijs(im.convert('RGB'), **({'licht': 1.05, 'korrel': .05, 'rand': False} | k)), 'foto_' + naam)
    def zicht(tijd, *erop):
        d = plaat('bron_brug', 'achter_' + tijd)[0].copy()
        for n in erop: op(d, 'bron_brug', f'{tijd}/{n}')
        return d
    dag = zicht('dag', 'links#donker', 'rechts#donker', 'lantaarn#uit'); F(dag.crop((0, 86, 270, 275)).resize((160, 112), Image.LANCZOS), 'brug')
    w = Image.new('RGBA', (160, 112)); g = zicht('dag', 'links#gordijn', 'rechts#gordijn'); w.paste(g.crop((2, 92, 82, 204)), (0, 0)); w.paste(g.crop((188, 92, 268, 204)), (80, 0)); ImageDraw.Draw(w).rectangle([79, 0, 80, 112], fill=(250, 246, 232, 255)); F(w, 'ramen')
    h = Image.open(FOTO + 'bureau.png').convert('RGBA').crop((60, 120, 220, 232)); op(h, 'bron_broers', 'pakje_rood', 42, 84, 2); op(h, 'bron_broers', 'pakje_blauw', 118, 76, 2); F(h, 'pakjes')
    r = Image.new('RGBA', (160, 112), (214, 206, 190, 255)); ImageDraw.Draw(r).rectangle([0, 84, 160, 112], fill=(170, 158, 148, 255))
    for wie, k, x in (('rood', 3, 50), ('blauw', 0, 112)):
        P, I = vel(f'{KAST}/beeld/dieren/schildpad@{wie}'); q = P[f'schildpad@{wie}/mokt/{k}' if f'schildpad@{wie}/mokt/{k}' in P else f'schildpad@{wie}/moktA/{k}']; r.alpha_composite(I.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])), (x + q['dx'], 98 + q['dy']))
    F(r, 'ruggen')
    j = Image.new('RGBA', (160, 112), (196, 184, 170, 255)); op(j, 'bron_broers', 'jas_schaduw#0', 98, 62); op(j, 'bron_broers', 'jas_lamp', 80, 10, 1); j = j.crop((32, 2, 128, 69)).resize((160, 112), 0); F(j, 'jas')
    t = Image.new('RGBA', (160, 112), (126, 112, 108, 255)); im = plaat('bron_broers', 'tramkaart#voor')[0]; t.alpha_composite(im.resize((im.width * 5, im.height * 5), 0), (10, 24)); F(t, 'tram')
    def tekening(n, *erop):
        d = plaat('bron_tekening', n)[0].copy()
        for e in erop: op(d, 'bron_tekening', e)
        return d
    nat, helder = tekening('regen', 'huib', 'regen_valt#0'), tekening('helder', 'tram#1', 'siem')
    d = Image.new('RGBA', (240, 168), (246, 240, 224, 255)); d.paste(nat.crop((5, 0, 124, 168)), (0, 0)); d.paste(helder.crop((6, 0, 125, 168)), (121, 0)); F(d, 'nachten', korrel=0.0, licht=1.12)
    for n, im in (('regen', nat), ('helder', helder)): d = Image.new('RGBA', (240, 168), (246, 240, 224, 255)); d.paste(im, (55, 0)); F(d, n, korrel=0.0, licht=1.12)
    for n, im in (('spul_tekening', tekening('leeg')), ('spul_tekening2', nat)): q = verklein(im, .3); q.save(f'{FOTO}{n}.png', optimize=True)      # dezelfde tekening, klein op het bureau
    F(brief(["Dinsdag, twaalf uur", "'s nachts, op de brug.", "S."], maat=12), 'briefje', korrel=.02)
    F(brief(["GEVRAAGD:", "Stevige roeiboot.", "Voor twee.", "Brieven naar de brug."], maat=12, schuin_=False), 'gevraagd', korrel=.02)
    n = zicht('nacht', 'links#open', 'rechts#open', 'lantaarn#aan'); op(n, 'bron_brug', 'nacht/huib/leest', 121, 191); op(n, 'bron_brug', 'nacht/siem/leest', 149, 191); op(n, 'bron_brug', 'nacht/map'); F(n.crop((55, 132, 215, 244)), 'samen', korrel=.06)
    F(zicht('dag', 'boot#0').crop((100, 196, 260, 308)), 'boot')

def halen():
    for v in ('bron_broers', 'bron_tekening', 'bron_papier'):
        for e in ('png', 'json'): shutil.copy(f'{KAST}/beeld/{v}.{e}', f'{SPEL}/beeld/')
    for w in ('schildpad@jas', 'schildpad@trommel', 'krantenmuis'):
        for m in ('dieren', 'portretten'):
            for e in ('png', 'json'):
                if os.path.exists(f'{KAST}/beeld/{m}/{w}.{e}'): shutil.copy(f'{KAST}/beeld/{m}/{w}.{e}', f'{SPEL}/beeld/{m}/')
halen(); brug(); klein(); fotos()
