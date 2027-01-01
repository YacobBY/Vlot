# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat verhaal 3 (Dit heb ik niet geschreven) aan beeld nodig heeft, uit de kast gehaald:  python3 gereedschap/kunst/verhaal3.py
   spel/plekken/drukzolder en stadhuis, het vel bron_fles, en de dieren met een mand, een lintje, een sok of de wind tegen
   spel/beeld/kijk/*.png     de negen plekken die je ziet als je nagaat wat er van de krant klopt (schermen/nagaan)
   spel/beeld/krant/foto_*   de foto's van verhaal 3"""
import json, os, shutil, sys
from PIL import Image, ImageDraw
HIER = os.path.dirname(os.path.abspath(__file__)); SPEL = HIER + '/../../spel'; KAST = HIER + '/../../../../kast'; KIJK = SPEL + '/beeld/kijk/'
sys.argv = [sys.argv[0], SPEL, 'niets']
exec(compile(open(HIER + '/krant.py', encoding='utf-8').read().replace("for w in WAT: globals()[w]()", ""), 'krant.py', 'exec'))      # plek() en grijs() van verhaal 1
def vel(pad): return json.load(open(pad + '.json'))['platen'], Image.open(pad + '.png').convert('RGBA')
V = {n: vel(f'{KAST}/beeld/{n}') for n in ('bron_brug', 'bron_spul', 'bron_straat', 'bron_papier', 'bron_fles')}
def op(doek, P, I, n, x, y, keer=1.0):
    q = P[n]; im = I.crop((q['x'], q['y'], q['x'] + q['b'], q['y'] + q['h'])); im = im.resize((round(im.width * keer), round(im.height * keer)), Image.LANCZOS if keer < 1 else 0) if keer != 1 else im
    X, Y = round(x + q['dx'] * keer), round(y + q['dy'] * keer); doek.alpha_composite(im, (max(0, X), max(0, Y)), (max(0, -X), max(0, -Y)))
def dier(doek, wie, h, k, x, y): op(doek, *vel(f'{KAST}/beeld/dieren/{wie}'), f'{wie}/{h}/{k}', x, y)
def spul(doek, v, n, x, y, keer=1.0): op(doek, *V[v], n, x, y, keer)

def halen():
    for p in ('drukzolder', 'stadhuis'):
        os.makedirs(f'{SPEL}/plekken/{p}', exist_ok=True)
        for f in os.listdir(f'{KAST}/plekken/{p}'):
            if f.endswith(('.png', '.json')): shutil.copy(f'{KAST}/plekken/{p}/{f}', f'{SPEL}/plekken/{p}/')
    for e in ('png', 'json'): shutil.copy(f'{KAST}/beeld/bron_fles.{e}', f'{SPEL}/beeld/')
    for w in ('papegaai@stok', 'papegaai@wind', 'papegaai', 'zeehond@mand', 'reiger@lintje', 'reiger@sok'):
        for m in ('dieren', 'portretten'):
            for e in ('png', 'json'):
                if os.path.exists(f'{KAST}/beeld/{m}/{w}.{e}'): shutil.copy(f'{KAST}/beeld/{m}/{w}.{e}', f'{SPEL}/beeld/{m}/')
    i = json.load(open(SPEL + '/plekken/index.json'))
    for p, n, b in (('drukzolder', 'De zolder van de drukkerij', True), ('stadhuis', 'Het stadhuis', False)): i['plekken'][p] = {'naam': n, 'gebied': 'monding', 'binnen': b, 'maat': [270, 360], 'uitgangen': [], 'avond': not b, 'voor': b, 'dingen': True}
    open(SPEL + '/plekken/index.json', 'w').write('{"plekken":{\n' + ',\n'.join(f' "{k}":' + json.dumps(v, ensure_ascii=False, separators=(',', ':')) for k, v in sorted(i['plekken'].items())) + '\n}}\n')
    for p in ('drukzolder', 'stadhuis'):                          # de uitgangen wijzen naar plekken die dit spel niet heeft
        m = f'{SPEL}/plekken/{p}/plek.json'; j = json.load(open(m)); j['uitgangen'] = []; json.dump(j, open(m, 'w'), ensure_ascii=False, indent=1)

def regen(im, zaad=3):
    import random
    r = random.Random(zaad); d = Image.new('RGBA', im.size, (52, 66, 104, 96)); p = ImageDraw.Draw(d)
    for _ in range(90): x, y = r.randrange(-10, im.width), r.randrange(im.height); p.line([(x, y), (x + 3, y + 9)], fill=(214, 228, 244, 190))
    return Image.alpha_composite(im, d)
def kijkjes():
    os.makedirs(KIJK, exist_ok=True); K = {}
    alles = {k: None for k in ('pont', 'bank', 'luik', 'boei', 'rook', 'vuurlicht')}
    def kade(avond=False): return plek('pontkade', alles, avond=avond)
    b = kade(); dier(b, 'otter@pont', 'wuifA', 0, 212, 198); dier(b, 'geit', 'rust', 3, 186, 204); K['pont'] = b.crop((106, 104, 266, 216))
    b = kade(); dier(b, 'reiger@lintje', 'rust', 3, 128, 298); K['reiger'] = b.crop((40, 204, 200, 316))
    b = plek('gracht', {k: None for k in ('woonboot', 'luifel', 'lantaarn')}, avond=False); spul(b, 'bron_spul', 'hoed_brug#0', 152, 139); dier(b, 'eend', 'rust', 0, 142, 224); K['gracht'] = b.crop((72, 104, 232, 216))
    b = plek('stadhuis', {k: None for k in ('deur', 'vlag', 'brievenbus', 'lantaarn')}, avond=False); dier(b, 'reiger@lintje', 'praatA', 0, 136, 252)
    for w, x, y in (('haas', 88, 286), ('das', 122, 296), ('hamster', 162, 292), ('geit', 196, 288)): dier(b, w, 'rust', 1 if x < 140 else 2, x, y)
    K['bang'] = b.crop((56, 172, 216, 284))
    b = kade(); dier(b, 'zeehond@mand', 'bol5', 3, 122, 300); dier(b, 'meeuw@foto', 'rust', 0, 74, 316); K['brood'] = b.crop((40, 222, 200, 334))
    b = kade()
    for w, x, y, k in (('geit', 180, 196, 0), ('haas', 200, 190, 3), ('das', 226, 200, 3), ('hamster', 206, 208, 0), ('ezel', 186, 212, 0)): dier(b, w, 'rust', k, x, y)
    K['vol'] = b.crop((106, 104, 266, 216))
    b = kade(); z = b.crop((110, 10, 270, 122)); K['weer0'] = z; K['weer1'] = regen(z)
    b = plek('stadhuis', {'zaal': 'zaal#vol', 'vlag': None}, avond=False); hoofd = Image.new('RGBA', b.size)      # stampvol: achter de spreker zie je hoofden
    for w, x in (('haas', 120), ('das', 134), ('geit', 148), ('hamster', 127), ('ezel', 142)): P, I = vel(f'{KAST}/beeld/dieren/{w}'); op(hoofd, P, I, f'{w}/rust/0', x, 108 - (x % 3) * 3, .42)
    b.alpha_composite(hoofd.crop((115, 76, 156, 98)), (115, 76)); z = b.crop((75, 32, 195, 116)); K['zaal'] = z.resize((160, 112), 0)
    P, I = V['bron_brug']; b = I.crop((P['achter_nacht']['x'], P['achter_nacht']['y'], P['achter_nacht']['x'] + 270, P['achter_nacht']['y'] + 360)).copy(); op(b, P, I, 'nacht/lantaarn#aan', 0, 0); spul(b, 'bron_papier', 'ladder#0', 152, 207, .62); K['lantaarn'] = b.crop((55, 112, 215, 224))
    for n, im in K.items(): im.convert('RGB').save(f'{KIJK}{n}.png', optimize=True)
    print('kijk:', len(K)); return K

def fotos(K):
    F = lambda im, naam, **k: bewaar(grijs(im.convert('RGB'), **({'licht': 1.05, 'korrel': .05, 'rand': False} | k)), 'foto_' + naam)
    F(K['brood'], 'brood'); F(K['bang'], 'lintje'); F(K['lantaarn'], 'lantaarn', korrel=.06); F(K['zaal'], 'zaal')
    z = plek('drukzolder', {k: None for k in ('raam', 'lijntjes', 'torens', 'stok', 'nest')}, avond=False); spul(z, 'bron_straat', 'handpers#0', 118, 242); dier(z, 'papegaai@stok', 'rust', 3, 135, 123); F(z.crop((55, 60, 215, 172)), 'papegaai'); F(z.crop((0, 40, 270, 229)).resize((160, 112), Image.LANCZOS), 'zolder')
    b = plek('pontkade', {k: None for k in ('boei', 'vuurlicht', 'bank')}, avond=False); F(b.crop((90, 40, 250, 152)), 'zee')
    f = Image.new('RGBA', (160, 112), (206, 198, 180, 255)); ImageDraw.Draw(f).rectangle([0, 78, 160, 112], fill=(150, 142, 134, 255))
    for n, x, y in (('fles_achter', 80, 62), ('rolletje', 64, 64), ('fles_voor', 80, 62)): spul(f, 'bron_fles', n, x, y, .86)
    F(f, 'fles')
    h = Image.new('RGBA', (160, 112), (126, 112, 108, 255)); spul(h, 'bron_fles', 'briefje', 80, 56, .88); d = ImageDraw.Draw(h); ft = ImageFont.truetype(f'{SPEL}/letters/Leesletter-Bold.ttf', 44)
    for i, (c, hoek) in enumerate((('H', 7), ('O', -6), ('I', 9))): t = Image.new('RGBA', (52, 60)); ImageDraw.Draw(t).text((10, 2), c, font=ft, fill=(60, 78, 130, 255)); h.alpha_composite(t.rotate(hoek, Image.BICUBIC), (30 + i * 34, 28 + [0, 5, -3][i]))
    F(h, 'hoi', korrel=.02)
from PIL import ImageFont
halen(); fotos(kijkjes())
