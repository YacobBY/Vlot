# SPDX-License-Identifier: GPL-3.0-or-later
"""Een titeldeuntje per spel. Eigen melodietjes, hier uitgeschreven en met eigen instrumenten uitgerekend: niets van anderen.

De rivier is een wijsje van vijf noten: sol mi la sol mi (in C: g e a g e). Ieder kind kent het: zo zing je "wie niet weg is is gezien". Het zit in elk deuntje,
steeds ergens anders verstopt. En in het titelwijsje van Leesspel zat het al (maat 1 en 2 van muziek.py: g5 e5 | a5 g5 e5), dus de rivier loopt door alle zes.

    titel_hup      F, 4/4    de slak zingt het heel langzaam, een noot per halve maat; in de rust ploppen de bollen het nog een keer, heel vlug
    titel_los      G, 6/8    de marimba speelt het in elke maat, onder een ander wijsje door; pas aan het eind blaast de wind het zelf
    titel_klopt    Dm, 4/4   dezelfde vijf noten, maar nu in mineur: dan sluipen ze. De laatste wordt steeds door de valse klok opgegeten; de laatste keer heeft hij een sok om
    titel_tenzij   Bes, 4/4  het begin van de mars. Hij speelt het, maakt een fout, krijgt een stempel, begint opnieuw en komt verder. Heeft hij alles goed, dan komt er toch weer iets bij
    titel_bron     Dm, 3/4   een wals; aan het eind komt het wijsje van Hup voorbijdrijven, het langzaamst van allemaal. De rivier is bij de zee

Schrift: noot.lengte in achtsten, r = rust, | = maatstreep. Rondlopen: een bestand duurt de ronde plus UITLOOP; daarin klinken de laatste noten na, onder het begin van de volgende ronde.
"""
from muziek import *
from bouwsteen import dicht, dreun, hak, bellen
from kunstjes import klepel, oink

UITLOOP = 1.8
LIJST = {}          # naam -> (uitleg, duur, functie, Stuk)
ZUIVER = []         # (stuk, maat, tel, noot, akkoord) die niet bij het akkoord past: zie controleer()

class Stuk:
    def __init__(s, naam, tempo, achtsten, maten, swing=0.0):
        s.r = toeval('muziek_' + naam); s.naam = naam; s.maat = achtsten; s.maten = maten; s.swing = swing; s.D = round(maten * achtsten * 30.0 / tempo, 2); s.a = s.D / (maten * achtsten)
        s.sporen = {}; s.ak = ['C'] * maten; s.noten = []; s.alle = []
    def t(s, maat, achtste):
        if s.swing and achtste % 2 == 1: achtste += s.swing
        return (maat * s.maat + achtste) * s.a
    def leg(s, spoor, x, maat, achtste=0.0, v=1.0, los=0.004):
        if spoor not in s.sporen: s.sporen[spoor] = np.zeros(n_(s.D + UITLOOP))
        leg(s.sporen[spoor], x, max(0.0, s.t(maat, achtste) + s.r.normal(0, los) + 0.006), v)
    def regel(s, spoor, instrument, maat, tekst, v=1.0, octaaf=0, kort=0.96, kijk=True):
        """Een wijsje vanaf een maat. De eerste tel krijgt een klein accent."""
        for m, t, noot, l in wijsje(tekst, s.maat):
            zin = 0.86 + 0.2 * np.sin(np.pi * (((maat + m) % 4) * s.maat + t) / (4 * s.maat))                # een zin van vier maten zwelt aan en neemt weer af, zoals adem
            s.leg(spoor, instrument(hz(noot + 12 * octaaf), l * s.a * kort, v * zin * (1.0 if t == 0 else 0.86) * s.r.uniform(0.92, 1.04), s.r), maat + m, t)
            if kijk: s.noten.append((maat + m, t, noot, l))
            s.alle.append(((maat + m) * s.maat + t, l, noot + 12 * octaaf, spoor))
    def legato(s, spoor, maat, tekst, zingt, v=1.0, octaaf=0):
        """Een stem die van noot naar noot glijdt, in plaats van elke noot opnieuw te beginnen. Bij een rust haalt hij adem."""
        zin = []
        for m, t, noot, l in wijsje(tekst, s.maat) + [(10 ** 6, 0, 0, 0)]:
            if m < 10 ** 6: s.noten.append((maat + m, t, noot, l)); s.alle.append(((maat + m) * s.maat + t, l, noot + 12 * octaaf, spoor))
            b = (maat + m) * s.maat + t
            if zin and abs(b - zin[-1][0] - zin[-1][2]) > 0.01: s.leg(spoor, zingt([(q[0] * s.a - zin[0][0] * s.a, hz(q[1] + 12 * octaaf), q[2] * s.a) for q in zin], s.r), 0, zin[0][0], v); zin = []
            zin.append((b, noot, l))
    def mix(s, dB, nat=0.2, lang=1.0, donker=3600, doel=-21.0):
        """Elk spoor krijgt zijn eigen luidheid, gemeten; dB is ten opzichte van het wijsje."""
        uit = np.zeros(n_(s.D + UITLOOP)); droog = np.zeros(len(uit))
        for naam, x in s.sporen.items():
            d, *nat_ = dB[naam] if isinstance(dB[naam], tuple) else (dB[naam],); y = x * 10 ** ((-23 + d - luid(x)) / 20)
            if nat_: droog += y * (1 - nat_[0]); y = y * nat_[0]
            uit += y
        x = galm(uit, nat, lang, donker, 0) + droog; x = filter_(x, 'high', 62); x = filter_(x, 'low', 9500, 1)
        m = n_(0.7); x[-m:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, m)); x[:n_(0.002)] *= np.linspace(0, 1, n_(0.002)); return op_sterkte(x, doel, luid, 0.62)
    def akkoorden(s, tekst): s.ak = [q.strip() for q in tekst.split('|')]; assert len(s.ak) == s.maten, (s.naam, len(s.ak))
    def delen(s, m): return s.ak[m].split('/')
    def grond(s, m, i=0):
        g = akkoord(s.delen(m)[min(i, len(s.delen(m)) - 1)])[0]; return g + 36 if g > 4 else g + 48             # f2 tot e3
    def klas(s, m, i=0, rond=62): return ligging(akkoord(s.delen(m)[min(i, len(s.delen(m)) - 1)])[1][:4], rond)

def titel(naam, uitleg, tempo, achtsten, maten, swing=0.0):
    def zet(f): LIJST[naam] = (uitleg, Stuk(naam, tempo, achtsten, maten, swing).D, f, lambda: Stuk(naam, tempo, achtsten, maten, swing)); return f
    return zet
def duur(naam): return LIJST[naam][1]
def maak(naam): s = LIJST[naam][3](); return LIJST[naam][2](s)

# ------------------------------------------------------------------ instrumenten die muziek.py nog niet had: f(Hz, s, sterkte, toeval) -> rij

def contrabas(h, d, v, r):
    """Geplukt: een dikke snaar met hout eronder; de boventonen zorgen dat een telefoon hem ook laat horen."""
    e = min(1.5, d + 0.35); x = filter_(snaar(h, e, r, 0.82, 0.9935, 0.22), 'low', 1300, 1); return (x * 1.3 + 0.5 * toon(np.full(n_(e), h), (1, 0.6, 0.35, 0.15)) * omhul(e, 0.006, 1.1) + 0.14 * rij(e, (F.tikje(r, 0.02, 180, 1400), 0))) * v
def hoorn(h, d, v, r, hel=0.5):
    """Zacht koper: hoe harder het gaat, hoe helderder het wordt."""
    e = d + 0.1; t = np.arange(n_(e)) / HZ; o = bol(e, min(0.4, 0.06 / e), min(0.5, 0.12 / e)) * (0.9 + 0.1 * np.exp(-t / 0.12)); f = h * (1 - 0.012 * np.exp(-t / 0.03)) * (1 + 0.003 * np.sin(2 * np.pi * 5 * t) * np.clip((t - 0.3) / 0.3, 0, 1)); p = 2 * np.pi * np.cumsum(f) / HZ
    return sum(np.sin(k * p + 0.4 * k) / k ** 0.75 * np.exp(-(k - 1) * (0.62 - hel * 0.5 * o)) * np.clip((7000 - k * h) / 1500, 0, 1) for k in range(1, 15)) * o * 0.6 * v
def tuba(h, d, v, r): return hoorn(h, d, v * 1.2, r, 0.35) + 0.25 * toon(np.full(n_(d + 0.1), h * 2), (1, 0.4)) * bol(d + 0.1, 0.15, 0.4) * v
def fagot(h, d, v, r):
    """Een lang houten ding met een neus: boventonen rond 480 en 1150 Hz."""
    e = d + 0.07; t = np.arange(n_(e)) / HZ; f = h * (1 + 0.004 * np.sin(2 * np.pi * 5.4 * t) * np.clip((t - 0.2) / 0.3, 0, 1)) * (1 - 0.01 * np.exp(-t / 0.02)); p = 2 * np.pi * np.cumsum(f) / HZ
    x = sum(np.sin(k * p + 0.9 * k) * (1.0 / (1 + ((k * h - 480) / 210) ** 2) + 0.4 / (1 + ((k * h - 1150) / 300) ** 2) + 0.1) * k ** -0.35 for k in range(1, int(min(26, 4200 / h))))
    return (x * 0.6 + 0.04 * ruis(e, r, 400, 2500)) * bol(e, min(0.4, 0.035 / e), min(0.5, 0.07 / e)) * v
def fluitje(h, d, v, r):
    """Drie houten fluitjes die samen spelen: net niet gelijk, net niet zuiver, en met veel lucht. Zo is het een rijtje mensen dat langsloopt."""
    n = n_(d + 0.16); z = np.zeros(n)
    for cent, later, hard, lucht in ((3, 0.0, 1.0, 0.5), (-7, r.uniform(0.008, 0.024), 0.75, 0.6), (6, r.uniform(0.004, 0.03), 0.55, 0.7)): leg(z, adem(h * 2 ** (cent / 1200), d * r.uniform(0.9, 1.0), hard * v, r, (1, 0.55, 0.3, 0.14, 0.07, 0.03), 0.009, lucht, r.uniform(0.014, 0.03)), later, 0.55)
    return z
def trom(r, v, lang=0.11):
    x = ruis(0.18, r, 1100, 7500) * omhul(0.18, 0.0008, lang) * 1.2; leg(x, toon(glij(0.1, 240, 185), (1, 0.5)) * omhul(0.1, 0.001, 0.09), 0, 0.55); return x * v
def grote_trom(r, v): return (toon(glij(0.34, (0, 105), (0.2, 72), (1, 58)), (1, 0.45, 0.2)) * omhul(0.34, 0.003, 0.34) + np.pad(dreun(r, 0.14, 60, 420, 0.05) * 0.6, (0, n_(0.34) - n_(0.14)))) * v
def bekken(r, v): return ruis(0.5, r, 3200, 10500) * omhul(0.5, 0.004, 0.45) * v
def plopnoot(h, d, v, r): return toon(glij(0.17, (0, h * 0.72), (0.28, h), (1, h)), (1, 0.14, 0.04)) * omhul(0.17, 0.007, 0.2) * v              # een bol van Hup, op toon
def slak(zin, r):
    """Krul zingt: rond en traag, en hij kruipt van noot naar noot."""
    e = zin[-1][0] + zin[-1][2] + 0.28; n = n_(e); t = np.arange(n) / HZ; lf = np.full(n, np.log(zin[0][1])); o = np.ones(n)
    for (t0, h, l), (_, h0, _) in zip(zin[1:], zin):
        g = 0.15; u = np.clip((t - t0 + 0.06) / g, 0, 1); lf += (np.log(h) - np.log(h0)) * (0.5 - 0.5 * np.cos(np.pi * u)); o *= 1 - 0.42 * np.exp(-((t - t0) / 0.05) ** 2)
    los = np.min([np.where(t >= q[0], t - q[0], 9) for q in zin], axis=0); f = np.exp(lf) * (1 + 0.003 * np.sin(2 * np.pi * 4.3 * t + 0.6) * np.clip((los - 0.5) / 0.6, 0, 1)) * (1 + 0.0025 * uniform_filter1d(r.normal(size=n), 4000) * 60)
    o = o * np.clip(t / 0.13, 0, 1) ** 0.8 * np.clip((e - t) / 0.3, 0, 1) * (0.84 + 0.16 * np.sin(np.pi * np.clip(los / 1.6, 0, 1))); return (toon(f, (1, 0.34, 0.2, 0.1, 0.06, 0.035, 0.02)) + 0.16 * ruisglij(e, r, f * 2, 0.5)) * o

# ------------------------------------------------------------------ Hup: traag en rond

@titel('titel_hup', 'traag en rond: een slak die zingt, een harp, een vibrafoon, en bollen die ploppen', 72, 8, 12)
def _(s):
    s.akkoorden('F | Dm | Gm | C7 | F | Bb | C7 | F | Bb | F | Gm/C7 | F')
    s.legato('slak', 0, 'c5.4 a4.4 | d5.4 c5.2 a4.2 | bb4.4 g4.4 | c5.6 r.2', slak); s.legato('slak', 4, 'c5.4 a4.4 | d5.4 f5.4 | e5.3 d5.1 c5.2 bb4.2 | a4.6 r.2', slak)
    s.legato('slak', 8, 'f5.4 d5.4 | c5.4 a4.4 | bb4.2 a4.2 g4.4 | f4.6 r.2', slak)
    s.regel('samen', ocarina, 0, 'c5.4 a4.4 | d5.4 c5.2 a4.2 | bb4.4 g4.4 | c5.6 r.2 | c5.4 a4.4 | d5.4 f5.4 | e5.3 d5.1 c5.2 bb4.2 | a4.6 r.2 | f5.4 d5.4 | c5.4 a4.4 | bb4.2 a4.2 g4.4 | f4.6 r.2', kort=0.9, kijk=False)
    s.regel('tweede', klarinet, 4, 'a3.8 | bb3.4 d4.4 | g3.8 | f3.4 c4.2 r.2 | d4.8 | c4.4 f4.4 | d4.4 e4.4 | a3.6 r.2', kijk=False)
    for m in range(12):
        for i in (0, 1):
            g = s.grond(m, i); s.leg('bas', contrabas(hz(g if i == 0 or len(s.delen(m)) > 1 else g + (7 if g < 45 else -5)), 3.4 * s.a, 1.0 if i == 0 else 0.72, s.r), m, 4 * i)
            n = s.klas(m, i, 60); n = (n + [n[0] + 12])[:4]
            for j, (t, w) in enumerate(((1, 0), (2, 1), (3, 2))): s.leg('harp', harp(hz(n[w]), 1, 0.8 - 0.08 * j, s.r), m, 4 * i + t, los=0.008)
        for k in s.klas(m, 0, 69)[:3]: s.leg('vib', vibrafoon(hz(k), 2, 0.5, s.r), m, 0.06 * (k % 3))
        s.leg('tred', dreun(s.r, 0.1, 90, 420, 0.03), m, 0, 0.9); s.leg('tred', dreun(s.r, 0.08, 120, 520, 0.025), m, 4, 0.5)
    for m, hoog_ in ((3, 1), (7, 1), (11, 2)):                         # de bollen doen het riviertje na, vlug
        for j, noot in enumerate((72, 69, 74, 72, 69)[:5 if m < 11 else 0]): s.leg('bol', plopnoot(hz(noot + 12), 0.1, 0.9 - 0.08 * j, s.r), m, 5.5 + 0.5 * j, los=0.006)
    s.leg('bol', plopnoot(hz(77), 0.1, 0.8, s.r), 11, 6.0); s.leg('bol', plopnoot(hz(84), 0.1, 1.0, s.r), 11, 6.5)              # hup
    for m in range(12):
        for t, w in ((2, 1), (6, 2)):
            if m not in (3, 7, 11) or t == 2: n = s.klas(m, t // 4, 72); s.leg('bol', plopnoot(hz(n[min(w, len(n) - 1)]), 0.1, 0.45, s.r), m, t + 0.5, los=0.01)
    return s.mix({'slak': -1, 'samen': -5, 'tweede': -11, 'bas': -7, 'harp': -8, 'vib': -13, 'bol': -10, 'tred': -19}, 0.28, 1.3, 3000)

# ------------------------------------------------------------------ Los: wind en hout

@titel('titel_los', 'wind en hout: een panfluit en een klarinet, met een marimba, houtblokken en een vlaag die door de bomen gaat', 126, 6, 24)
def _(s):
    s.akkoorden('G | G | C | D | G | Em | C | D | G | Em | C/D | G | Em | Bm | C | G | Am | Em | C | D | G | Em | C/D | G')
    for m in range(24):                                                # het riviertje: in elke maat, in hout
        rij_ = (74, 71, 76, 74, 71) if m % 4 != 3 else (74, 71, 76, 74, 69) if s.ak[m].startswith('D') else (74, 71, 76, 74, 79)
        zacht = 1.0 if m < 4 else 0.72 if m < 12 else 0.66 if m < 20 else 0.85
        for j, noot in enumerate(rij_): s.leg('marimba', marimba(hz(noot - 12), 0.2, (1.0, 0.62, 0.78, 0.86, 0.58)[j] * zacht, s.r), m, j, los=0.006)
        if 12 <= m < 20 and m % 2 == 1:                                # in het middenstuk antwoordt een tweede, een kwint hoger
            for j, k in ((3.5, 2), (4, 1), (4.5, 0), (5, 1)): n = s.klas(m, len(s.delen(m)) - 1, 74); s.leg('marimba', marimba(hz(n[min(k, len(n) - 1)]), 0.2, 0.4, s.r), m, j, los=0.006)
        for i in (0, 1):
            g = s.grond(m, i); s.leg('bas', contrabas(hz(g if i == 0 or len(s.delen(m)) > 1 else g + (7 if g < 45 else -5)), 2.6 * s.a, 1.0 if i == 0 else 0.7, s.r), m, 3 * i)
            if m >= 4:
                for k in s.klas(m, i, 58)[:3]: s.leg('pluk', gitaar(hz(k), 0.3, 0.6, s.r), m, 3 * i + 2, los=0.006)
        for t, h, v in ((0, 620, 0.5), (2, 930, 0.7), (3, 620, 0.35), (5, 930, 0.9)): s.leg('hout', dicht(s.r, 0.07, h * 0.9, h * 6, 20, 0.035, 0.5, 0.5) + F.hout_(h, 0.07, s.r) * 0.6, m, t, v)
        if m >= 12: s.leg('schud', schud(s.r, 0.6), m, 1); s.leg('schud', schud(s.r, 0.8), m, 4)
    s.regel('fluit', panfluit, 4, 'd5.3 g5.3 | b5.4 a5.1 g5.1 | e5.3 g5.2 e5.1 | a5.3 f#5.3 | d5.3 g5.3 | b5.3 g5.2 b5.1 | c6.3 a5.2 f#5.1 | g5.5 r.1')
    s.regel('klar', klarinet, 12, 'e5.2 b4.1 g4.3 | f#5.2 d5.1 b4.3 | e5.2 c5.1 g4.3 | d5.4 b4.2 | c5.2 a4.1 e5.3 | b4.2 e5.1 g5.3 | e5.2 g5.1 c5.3 | d5.3 a4.3')
    s.regel('fluit', panfluit, 12, 'r.6 | r.3 f#5.1 g5.1 f#5.1 | e5.6 | r.3 b5.1 a5.1 g5.1 | a5.6 | r.3 b5.1 g5.1 e5.1 | g5.6 | d5.1 e5.1 f#5.1 g5.1 a5.1 b5.1', 0.62, kijk=False)
    s.regel('fluit', panfluit, 20, 'd6.2 b5.1 e6.2 d6.1 | b5.6 | c6.2 a5.1 a5.2 f#5.1 | g5.5 r.1', 1.0); s.regel('klar', klarinet, 20, 'b4.3 g4.3 | g4.6 | e4.3 f#4.3 | g4.5 r.1', 0.7)
    s.regel('fluit', panfluit, 0, 'r.6 | r.6 | r.3 e5.1 g5.1 e5.1 | d5.5 r.1', 0.55, kijk=False)
    for m, d, h in ((0, 4.6, 900), (11, 3.6, 1150), (18.5, 3.4, 1400)): s.leg('vlaag', ruisglij(d, s.r, glij(d, h * 0.45, h, h * 0.7, h * 1.1, h * 0.5), 0.5) * bol(d, 0.45, 0.5), m)
    return s.mix({'fluit': 0, 'klar': -2.5, 'marimba': -4.5, 'bas': -7, 'pluk': -12, 'hout': -13, 'schud': -21, 'vlaag': -17}, 0.24, 1.0, 3800)

# ------------------------------------------------------------------ Klopt: pizzicato en een valse klok

def pizz2(h, d, v, r): return filter_(snaar(h, 0.5, r, 0.72, 0.975, 0.3), 'low', 3000, 1) * v * 1.4 + np.pad(filter_(F.tikje(r, 0.012, 300, 2500), 'low', 2500, 1) * 0.16 * v, (0, n_(0.5) - n_(0.012)))
@titel('titel_klopt', 'sluipen op pizzicato, een fagot die iets weet, opmerkingen tussen haakjes, en een klok die vals slaat', 108, 8, 16, 0.3)
def _(s):
    s.akkoorden('Dm | Dm | Gm | A7 | Dm | Bb | Gm/A7 | Dm | F | C | Bb | A7 | Dm | Gm | A7 | Dm')
    M1 = 'r.2 c5.1 a4.1 d5.2 c5.1 a4.1'
    s.regel('pizz', pizz2, 0, M1 + ' | f4.1 r.1 d4.1 r.1 f4.2 r.2 | r.2 bb4.1 g4.1 d5.2 bb4.1 g4.1 | c#5.1 r.1 a4.1 r.1 r.4'); s.regel('pizz', pizz2, 4, M1 + ' | f5.2 d5.1 r.1 bb4.2 r.2 | g4.1 bb4.1 d5.1 bb4.1 a4.1 c#5.1 e5.1 c#5.1 | d5.2 r.6')
    s.regel('pizz', pizz2, 12, M1 + ' | bb4.1 r.1 g4.1 r.1 d5.2 bb4.2 | c#5.1 r.1 e5.1 r.1 a4.2 g4.1 e4.1 | d4.2 r.6'); s.regel('pizz', pizz2, 12, M1 + ' | bb4.1 r.1 g4.1 r.1 d5.2 bb4.2 | c#5.1 r.1 e5.1 r.1 a4.2 g4.1 e4.1 | d4.2 r.6', 0.45, 1, kijk=False)
    s.regel('fagot', fagot, 8, 'c4.3 a3.1 f3.4 | e3.3 g3.1 c4.4 | d4.3 bb3.1 f3.4 | e4.2 c#4.2 a3.2 r.2'); s.regel('fagot', fagot, 0, 'r.8 | r.4 d3.1 e3.1 f3.1 r.1 | r.8 | r.8 | r.8 | r.4 bb3.1 a3.1 f3.1 r.1 | r.8 | r.8', 0.75, kijk=False); s.regel('fagot', fagot, 12, 'd3.3 f3.1 a3.4 | g3.3 bb3.1 d4.4 | a3.2 g3.2 e3.2 c#3.2 | d3.2 r.6', 0.7, kijk=False)
    def haakjes(m, t, noten, v=0.5):                                   # ( een tikje, iets zachts en hoogs, en weer een tikje )
        s.leg('haak', F.hout_(1480, 0.05, s.r), m, t - 0.5, 0.35); s.leg('haak', F.hout_(1180, 0.05, s.r), m, t + len(noten) * 0.5 + 0.5, 0.35)
        for j, n in enumerate(noten): s.leg('haak', pizz2(hz(n), 0.2, v, s.r), m, t + 0.5 * j, los=0.004)
    haakjes(1, 6, (81, 77)); haakjes(7, 6, (81, 77, 74)); haakjes(5, 6, (82, 77)); [haakjes(m, 5, n) for m, n in ((8, (84, 81, 77)), (9, (84, 79, 76)), (10, (82, 77, 74)))]; haakjes(15, 6.5, (81, 74))
    for m in range(16):
        loop = (0, 7, 12, 10) if m % 2 == 0 else (0, 3 if 'm' in s.delen(m)[0] else 4, 7, 2)
        for i, stap_ in enumerate(loop):
            g = s.grond(m, i // 2); g = g + stap_ if len(s.delen(m)) == 1 else g + (0, 7)[i % 2]; g -= 12 if g > 52 else 0
            if not (m in (3, 7, 15) and i == 2): s.leg('bas', contrabas(hz(g), 1.5 * s.a, 1.0 if i % 2 == 0 else 0.75, s.r), m, 2 * i)
        for t in (2, 6):
            if m not in (3, 7, 15) or t == 2:
                for k in s.klas(m, t // 4, 62)[:3]: s.leg('akk', pizz2(hz(k), 0.2, 0.5, s.r), m, t, los=0.005)
        for t in range(0, 8, 2): s.leg('tik', dicht(s.r, 0.05, (900, 700)[t // 2 % 2], 6000, 16, 0.025, 0.5, 0.5), m, t, 0.8 if t % 4 else 1.0)
    b = klepel(233.1, 2.2); b = b / np.abs(b).max() + 0.5 * np.pad(oink(233.1), (0, len(b) - n_(0.3)))
    for m, t in ((3, 4), (7, 4), (11, 6)): s.leg('boink', b, m, t, 1.0 if m < 11 else 0.8)
    z = klepel(233.1, 0.9, 0.62); s.leg('doef', z / np.abs(z).max() + 0.8 * np.pad(dreun(s.r, 0.2, 60, 380, 0.07), (0, len(z) - n_(0.2))), 15, 4)
    return s.mix({'pizz': 0, 'haak': -8, 'fagot': -3.5, 'bas': -5, 'akk': -11, 'tik': -19, 'boink': -4, 'doef': -8}, 0.2, 0.8, 3600)

# ------------------------------------------------------------------ Tenzij: een mars die zichzelf steeds verbetert

@titel('titel_tenzij', 'een mars die zichzelf steeds verbetert: een fout, een stempel, opnieuw, en elke keer komt er iets bij', 112, 8, 18)
def _(s):
    s.akkoorden('Bb | F7/Bb | Bb | F7/Bb | F | Bb | F7/Bb | F | Bb | Bb | F7/Bb | F | Bb | Eb | Bb | Cm/F7 | Bb | Bb')
    m1, m2, m3 = 'f5.2 d5.2 g5.2 f5.1 d5.1', 'eb5.2 c5.2 bb4.2 d5.2', 'c5.2 a4.2 f4.2 a4.2'
    def fout(m, noot):                                                 # net ernaast, stilte, en een stempel
        s.regel('fluit', fluitje, m, noot, 1.0, kijk=False); s.leg('stempel', dicht(s.r, 0.3, 90, 2600, 46, 0.24, 0.7, 1.0) + np.pad(dreun(s.r, 0.2, 50, 320, 0.07) * 1.5, (0, n_(0.3) - n_(0.2))), m, 6)
    s.regel('fluit', fluitje, 0, m1); fout(1, 'eb5.2 c5.2 b4.1.6 r.2.4')
    s.regel('fluit', fluitje, 2, m1 + ' | ' + m2); fout(4, 'c5.2 a4.2 f#4.1.6 r.2.4')
    s.regel('fluit', fluitje, 5, m1 + ' | ' + m2 + ' | ' + m3); fout(8, 'bb4.2 d5.2 e5.1.6 r.2.4')
    heel = m1 + ' | ' + m2 + ' | ' + m3 + ' | bb4.2 d5.2 f5.4 | g5.2 eb5.2 bb5.2 g5.2 | f5.2 d5.2 bb5.3 f5.1 | g5.1 f5.1 eb5.1 d5.1 c5.2 a4.2 | bb4.2 f5.2 bb5.1 r.3'
    s.regel('fluit', fluitje, 9, heel); s.regel('klokspel', klokspel, 9, heel, 0.8, 1, kijk=False); s.regel('klokspel', klokspel, 5, m1 + ' | ' + m2 + ' | ' + m3, 0.7, 1, kijk=False)
    onder = 'd5.2 bb4.2 eb5.2 d5.1 bb4.1 | c5.2 a4.2 f4.2 bb4.2 | a4.2 f4.2 c4.2 f4.2'; s.regel('klar', klarinet, 2, ' | '.join(onder.split(' | ')[:2]), 0.9, kijk=False); s.regel('klar', klarinet, 5, onder, 0.9, kijk=False)
    s.regel('hoorn', hoorn, 9, 'd4.4 eb4.2 d4.2 | c4.4 d4.4 | c4.4 a3.4 | d4.4 f4.4 | eb4.4 g4.4 | d4.4 f4.4 | eb4.4 c4.2 eb4.2 | d4.2 f4.2 d4.1 r.3', 1.0, kijk=False); s.leg('stempel', dicht(s.r, 0.3, 90, 2600, 46, 0.24, 0.7, 1.0) + np.pad(dreun(s.r, 0.2, 50, 320, 0.07) * 1.5, (0, n_(0.3) - n_(0.2))), 16, 6, 0.9)
    s.regel('fluit', fluitje, 17, 'r.4 f5.1 d5.1 ab5.1 r.1', 0.8, kijk=False)                       # tenzij ...
    FOUTE = {1, 4, 8}
    for m in range(18):
        deel = 0 if m < 2 else 1 if m < 5 else 2 if m < 9 else 3 if m < 17 else 0
        for i in range(4):
            if (m in FOUTE and i >= 2) or (m == 16 and i == 3) or (m == 17 and i > 1): continue
            g = s.grond(m, i // 2)
            if deel >= 1 and i % 2 == 0: s.leg('tuba', tuba(hz((g if i == 0 or len(s.delen(m)) > 1 else g + (7 if g < 45 else -5))), 1.3 * s.a, 1.0, s.r), m, 2 * i)
            if deel >= 2 and i % 2 == 1:
                for k in s.klas(m, i // 2, 60)[:3]: s.leg('pah', hoorn(hz(k), 0.8 * s.a, 0.6, s.r, 0.6), m, 2 * i)
            if deel >= 2 and i % 2 == 0: s.leg('dreun', grote_trom(s.r, 1.0 if i == 0 else 0.7), m, 2 * i)
            if deel == 3 and i % 2 == 1: s.leg('bekken', bekken(s.r, 0.6), m, 2 * i)
        for t, v in ((0, 0.9), (1.5, 0.35), (2, 0.6), (3, 0.5), (4, 0.9), (5, 0.4), (5.5, 0.4), (6, 0.7), (7, 0.55)):
            if not ((m in FOUTE and t >= 4) or (m == 16 and t >= 5) or m == 17): s.leg('trom', trom(s.r, v), m, t, los=0.003)
    for i in range(16): s.leg('trom', trom(s.r, 0.25 + 0.035 * i, 0.07), 17, 0.25 * i, los=0.003)                                # een roffel, en dan weer van voren af aan
    return s.mix({'fluit': 0, 'klokspel': -16, 'klar': -6, 'hoorn': -5, 'tuba': -6, 'pah': -11, 'trom': -6.5, 'dreun': -8, 'bekken': -19, 'stempel': -6}, 0.18, 0.9, 3800)

# ------------------------------------------------------------------ Bron: een trage wals aan zee

TONG = [0.75, 1.0, 0.95, 0.8, 0.66, 0.56, 0.47, 0.39, 0.32, 0.26, 0.21, 0.17, 0.13, 0.1, 0.08, 0.06]
def trekzak(h, d, v, r):
    """Een trekzak met twee tongen die net niet gelijk zijn: daarom zweeft hij. De balg zwelt aan en neemt af."""
    e = d + 0.1; n = n_(e); t = np.arange(n) / HZ; adem_ = 0.78 + 0.22 * np.sin(np.pi * np.clip(t / e, 0, 1)); w = 1 - 0.006 * np.exp(-t / 0.03)
    x = toon(h * 1.0036 * w, TONG, 0.3) + toon(h * 0.9964 * w, TONG, 0.9) + 0.3 * toon(h * 0.5 * w, TONG[:10], 0.2)
    return (filter_(x, 'low', 4200, 1) * adem_ + 0.07 * ruis(e, r, 600, 4200)) * bol(e, min(0.4, 0.05 / e), min(0.5, 0.08 / e)) * 0.3 * v + np.pad(dicht(r, 0.03, 500, 3000, 10, 0.012, 0.4, 0.4) * 0.05 * v, (0, max(0, n - n_(0.03))))[:n]
@titel('titel_bron', 'een trage wals aan zee: trekzak, contrabas en gitaar, golven eronder, een boei, en een schip in de verte', 88, 6, 20)
def _(s):
    s.akkoorden('Dm | Dm | Gm | Gm | C | C7 | F | A7 | Dm | Gm | C | F | Bb | Gm | A7 | Dm | F | Dm | Bb | A7')
    s.regel('trekzak', trekzak, 0, 'a4.4 d5.2 | f5.4 e5.2 | d5.4 bb4.2 | g4.5 r.1 | g4.4 c5.2 | e5.4 d5.2 | c5.4 a4.2 | a4.2 c#5.2 e5.2 | f5.4 d5.2 | bb5.4 g5.2 | g5.3 f5.1 e5.2 | f5.4 c5.2 | d5.4 f5.2 | d5.3 c5.1 bb4.2 | a4.2 c#5.2 e5.2 | d5.5 r.1', kort=1.0)
    s.legato('slak', 16, 'c5.4 a4.2 | d5.3 c5.1 a4.2 | bb4.4 d5.2 | c#5.5 r.1', slak); s.regel('samen', ocarina, 16, 'c5.4 a4.2 | d5.3 c5.1 a4.2 | bb4.4 d5.2 | c#5.5 r.1', kort=0.9, kijk=False); s.regel('trekzak', trekzak, 16, 'f4.6 | f4.6 | f4.6 | e4.3 g4.3', 0.45, kijk=False)      # hier drijft Hup voorbij
    s.regel('vib', vibrafoon, 8, 'r.2 a5.2 f5.2 | r.2 d6.2 bb5.2 | r.2 e6.2 c6.2 | r.2 a5.2 c6.2 | r.2 f5.2 bb5.2 | r.2 g5.2 d5.2 | r.2 e5.2 g5.2 | r.2 f5.2 a5.2', 0.8, kijk=False); s.regel('vib', vibrafoon, 16, 'a5.6 | f5.6 | d5.3 f5.3 | e5.3 g5.3', 0.7, kijk=False)
    for m in range(20):
        g = s.grond(m); s.leg('bas', contrabas(hz(g if m % 2 == 0 or s.ak[m] != s.ak[m - 1] else g + (7 if g < 45 else -5)), 3.6 * s.a, 1.0, s.r), m, 0)
        for t, v in ((1.94, 0.62), (4.0, 0.5)):                                # de tweede tel een fractie te vroeg: dan walst hij
            for j, k in enumerate(s.klas(m, 0, 59)[:3]): s.leg('gitaar', gitaar(hz(k), 0.5, v, s.r), m, t + 0.05 * j, los=0.004)
        if m < 16: [s.leg('zacht', deken(hz(k), 5.5 * s.a, 0.3, s.r), m, 0.1) for k in s.klas(m, 0, 55)[:3]]
        else: [s.leg('zacht', deken(hz(k), 5.8 * s.a, 0.5, s.r), m, 0) for k in s.klas(m, 0, 57)[:3]]
    for m in range(0, 20, 4): d = 4.05 * s.maat * s.a; s.leg('zee', ruisglij(d, s.r, glij(d, (0, 420), (0.42, 1000), (0.55, 1500), (1, 500)), 0.9) * lijn(d, (0, 0.05), (0.3, 0.4), (0.5, 1), (0.66, 0.6), (1, 0.05)), m, 0, 1.0 if m % 8 == 0 else 0.8)
    for m, t, v in ((3, 1.3, 1.0), (3, 4.2, 0.5), (11, 2.6, 0.9), (15, 3.4, 0.6), (15, 5.9, 0.35)): s.leg('boei', staven(1.4, [(880, 1, 1.3), (880 * 2.4, 0.35, 0.6), (880 * 3.9, 0.12, 0.3)], 0.004), m, t, v)
    d = 2.6; f = glij(d, (0, 139), (0.1, 146.8), (1, 146.0)); s.leg('schip', filter_(toon(f, [0.8, 1, 0.7, 0.5, 0.35, 0.2, 0.12]), 'low', 700, 1) * bol(d, 0.2, 0.4), 15, 0)
    return s.mix({'trekzak': 0, 'slak': -2.5, 'samen': -7, 'vib': -15, 'bas': -7, 'gitaar': -12, 'zacht': -15, 'zee': -15, 'boei': -19, 'schip': -17}, 0.26, 1.4, 3200)

def past_niet(naam):
    """Muziekleer als toets: elke noot op een zware tel hoort bij het akkoord, of is er de none, de sext of de septiem van. De fouten van de mars tellen niet mee."""
    s = LIJST[naam][3](); LIJST[naam][2](s); klacht = []
    for m, t, noot, l in s.noten:
        d = s.delen(m); g, k = akkoord(d[min(len(d) - 1, int(t * len(d) / s.maat))]); zwaar = t == 0 or (l >= 2 and t % (3 if naam == 'titel_los' else 2) == 0)
        if zwaar and noot % 12 not in k + [(g + 2) % 12, (g + 9) % 12, (g + 10) % 12]: klacht.append('%s maat %d tel %s: noot %d hoort niet bij %s' % (naam, m + 1, t, noot % 12, s.ak[m]))
    for i, (b, l, n, sp) in enumerate(s.alle):                            # twee stemmen die tegelijk een halve toon van elkaar liggen: dat schuurt
        for b2, l2, n2, sp2 in s.alle[i + 1:]:
            samen = min(b + l, b2 + l2) - max(b, b2)
            if sp != sp2 and samen >= 1 and abs(n - n2) % 12 in (1, 11): klacht.append('%s maat %d tel %.1f: %s (%d) schuurt met %s (%d), %.1f achtsten lang' % (naam, max(b, b2) // s.maat + 1, max(b, b2) % s.maat, sp, n, sp2, n2, samen))
    return klacht
if __name__ == '__main__':
    from multiprocessing import Pool
    with Pool(2) as p: print('\n'.join(q for k in p.map(past_niet, LIJST) for q in k) or 'elke noot past')
