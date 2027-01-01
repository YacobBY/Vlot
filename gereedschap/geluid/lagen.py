# SPDX-License-Identifier: GPL-3.0-or-later
"""De lagen van de nieuwe plekken: wat er op een plek doorklinkt. Hoe een laag rondloopt staat in sfeer.py (Leesspel); daar staan ook bos, water, zee, wind, markt, binnen en nacht.

De regels zijn dezelfde: zacht, geen muziek, geen toon die blijft hangen, geen ritme. Alleen de drukkerij en de redactie hebben een tik, want daar werkt iets.
"""
from sfeer import *
from bouwsteen import bellen, knetter, papier_, reson, hak, fluister_, dicht, kamertje
from kunstjes import rad, toets
import plekgeluid
R = lambda naam, r: F.LIJST[naam][3](r)
def ver(x, nat=1.3, lang=1.8, donker=1900): return galm(filter_(x, 'low', 1900, 1), nat, lang, donker, 0)
def gemompel(r, D, stemmen, nat=0.9, lang=1.3, hoog=3400, diep=(105, 235)):
    """Mensen die praten, een eindje weg: elke stem heeft zijn eigen toon, zijn eigen tempo en zijn eigen pauzes, met s en t ertussen. Niemand zegt een woord."""
    uit = np.zeros(n_(D)); mond = [A, E_, O, U_, I, (450, 1700, 2500), (620, 1100, 2500), (480, 1350, 2450)]
    for _ in range(stemmen):
        h = r.uniform(*diep); t = r.uniform(-1.5, 2.0); s = r.uniform(0.3, 1) ** 1.3; tempo = r.uniform(4.4, 6.4)
        while t < D:
            k = int(r.integers(4, 13)); val = np.linspace(1.12, 0.86, k)
            for i in range(k):
                d = r.uniform(0.7, 1.35) / tempo * (1.4 if i == k - 1 else 1); a, b = r.integers(0, 8, 2); v = r.uniform(0.55, 1)
                if t > 0:
                    leg(uit, stem(glij(d, h * val[i] * r.uniform(0.95, 1.12), h * val[i] * r.uniform(0.9, 1.05)), [(0, mond[a]), (0.25, mond[a]), (0.9, mond[b])], schor=0.12, r=r, val=-6) * bol(d, 0.14, 0.3), t, s * v)
                    if r.random() < 0.4: m = r.uniform(0.04, 0.09); leg(uit, ruis(m, r, 2200, 6000) * bol(m, 0.3, 0.4), t - m * 0.6, s * v * r.uniform(0.15, 0.45))
                t += d * 0.97
            t += r.uniform(0.25, 2.2)
    uit = filter_(filter_(uit, 'high', 190), 'low', hoog, 1); uit = galm(uit, nat, lang, 2600, 0); return uit / np.std(uit) * 0.1
def stappen(uit, r, D, rust=(0.8, 3.0), hz=(300, 470), op='hout', sterk=(0.25, 0.7)):
    """Iemand loopt langs, elk in zijn eigen tempo, dichterbij of verder weg."""
    t = r.uniform(0.1, 1.2)
    while t < D:
        w, s, h, k, naar = r.uniform(0.47, 0.72), r.uniform(*sterk), r.uniform(*hz), int(r.integers(4, 9)), r.integers(0, 2)
        for i in range(k):                                             # een hak, en dan de zool; geen toon, want een schoen is geen trommel
            g = (0.35 + 0.65 * ((i + 1) / k if naar else 1 - i / k)) * s * r.uniform(0.75, 1); t0 = t + i * w + r.normal(0, 0.02)
            leg(uit, dicht(r, 0.09, h * 0.8, h * 9, 30, 0.035, 0.6, 1.0), t0, g); leg(uit, ruis(0.07, r, 300, 2600, -2) * bol(0.07, 0.2, 0.6), t0 + 0.07, 0.5 * g)
        t += k * w + r.uniform(*rust)
    return uit

@laag("hal", "een grote hal met loketten: voetstappen, gemompel zonder woorden, en af en toe een stempel", 17.0, 1.0)
def _(r, D):
    x = stappen(np.zeros(n_(D)), r, D); stoel = np.zeros(n_(D))
    for t, s in ((3.3, 0.5), (4.1, 0.38), (9.6, 0.5), (14.3, 0.42)): leg(x, R('stempel', r), t + r.uniform(-0.3, 0.3), s * 1.5)
    strooi(stoel, r, 0.22, lambda: papier_(0.35, r, 120, 700, 2600, 0.4) * bol(0.35, 0.4, 0.5), 0.3, 0.8)
    return 0.62 * gemompel(r, D, 8, 1.0, 1.7) + 0.5 * filter_(ver(x, 1.5, 2.2, 2600), 'high', 220) + 0.2 * ver(stoel, 0.9, 1.5) + 0.22 * kamer(r, D)
@laag("straat", "een stadje overdag: mensen die praten, iemand die langsloopt, mussen in de goot", 17.0, 1.0)
def _(r, D):
    x = stappen(np.zeros(n_(D)), r, D, (1.5, 4.0), (380, 620), sterk=(0.2, 0.5)); mus = np.zeros(n_(D)); strooi(mus, r, 1.1, lambda: R('tjilp', r), 0.1, 0.5); kar = ruis(3.2, r, 130, 700, -3) * bol(3.2, 0.45, 0.45) * (0.6 + 0.4 * hak(3.2, r, 9, 0.8))
    uit = 0.5 * gemompel(r, D, 6, 0.4, 0.8) + 0.2 * ruis(D, r, 200, 1200, -4) * traag(r, D, 0.6, 1, 2) + 0.4 * ver(x, 0.7, 0.9) + 0.13 * ver(mus, 0.8, 0.8, 3000); leg(uit, kar, 6.2, 0.22); return uit
@laag("stad", "de grote stad bij de sluis: veel stemmen ver weg, een tram die langs rommelt, stappen op steen", 17.0)
def _(r, D):
    x = stappen(np.zeros(n_(D)), r, D, (0.3, 1.8), (420, 700), sterk=(0.15, 0.4)); uit = 0.6 * gemompel(r, D, 14, 0.7, 1.2, 2800) + 0.3 * ruis(D, r, 160, 900, -4) * traag(r, D, 0.7, 1, 2.5) + 0.4 * ver(x, 0.9, 1.2)
    for t, d, s in ((1.5, 5.0, 0.3), (10.5, 4.5, 0.22)): leg(uit, ruis(d, r, 110, 620, -3) * bol(d, 0.5, 0.5) * (0.72 + 0.28 * hak(d, r, 7, 1)), t, s)
    vlucht = np.zeros(n_(D)); strooi(vlucht, r, 0.16, lambda: R('vleugels', r), 0.2, 0.6); return uit + 0.2 * ver(vlucht, 0.5, 0.8)
def klots(r): return rij(0.5, (ruisglij(0.4, r, glij(0.4, 380, r.uniform(700, 980), 430), 0.55) * bol(0.4, 0.35, 0.6), 0, 0.8), (bellen(0.35, r, 40, 300, 900, 1.3), 0.06, 0.9), (dicht(r, 0.2, 130, 1500, 30, 0.12, 0.6, 0.2), 0.05, 0.35))
@laag("haven", "de haven: water tegen hout, touwen die rekken, masten die tikken, en een meeuw ver weg", 17.0)
def _(r, D):
    uit = 0.2 * ruis(D, r, 230, 1500, -3) * traag(r, D, 0.55, 1, 1.3) + 0.2 * bellen(D, r, 26, 320, 1300, 1.1); t = -0.3
    while t < D: leg(uit, klots(r), t, r.uniform(0.25, 0.55)); t += r.uniform(0.45, 1.35)          # steeds ongeveer even druk: dan valt er bij de naad geen stilte
    touw, mast, ver_ = np.zeros(n_(D)), np.zeros(n_(D)), np.zeros(n_(D)); strooi(touw, r, 0.4, lambda: R('touw', r), 0.2, 0.7); t = r.uniform(0, 1)
    while t < D:
        h = r.choice([1180, 1340, 1560]) * r.uniform(0.98, 1.02)
        for _ in range(int(r.integers(1, 5))): leg(mast, dicht(r, 0.1, h * 0.7, h * 5, 26, 0.045, 0.5, 0.7) + 0.25 * staven(0.1, [(h, 1, 0.07)], 0.0015), t, r.uniform(0.2, 0.8)); t += r.uniform(0.11, 0.42)
        t += r.uniform(0.7, 2.4)
    for t, s in ((4.8, 0.8), (13.2, 0.5)): leg(ver_, R('meeuw', r), t, s)
    return uit + 0.28 * ver(touw, 0.5, 0.6) + 0.16 * ver(mast, 0.35, 0.6, 2600) + 0.1 * ver(ver_, 1.0, 1.2)
@laag("regenbrug", "regen op een oude brug, in de nacht: boven je tikt het, onder je loopt het water, en er druppelt iets in een holte", 15.0)
def _(r, D):
    bui = traag(r, D, 0.65, 1, 2.0); tik_ = filter_(knetter(D, r, 520 * bui, 3.0), 'band', [700, 3200], 1); drup = np.zeros(n_(D)); strooi(drup, r, 1.1, lambda: F.druppel_(r.uniform(430, 980), 0.09, 1.4), 0.2, 0.8)
    return 0.42 * ruis(D, r, 450, 2600, -3) * bui + tik_ / np.std(tik_) * 0.055 + 0.2 * bellen(D, r, 30, 300, 1100, 1.2) + 0.16 * ruis(D, r, 160, 620, -3) * traag(r, D, 0.7, 1, 2) + 0.3 * galm(drup, 1.3, 1.9, 1900, 0)
def zachte_slag(r):
    """Een slag van de pers achter de muur: tsjik, tsjak, een zuchtje lucht, een vel. Zonder zwaar deel: van ver klinkt dat als onweer."""
    x = np.zeros(n_(0.78)); leg(x, dicht(r, 0.14, 480, 5200, 44, 0.07, 0.5, 0.5), 0, 0.7 * r.uniform(0.85, 1)); leg(x, dicht(r, 0.1, 800, 6500, 36, 0.045, 0.5, 0.6), 0.17, 0.5 * r.uniform(0.85, 1)); leg(x, ruis(0.22, r, 900, 5200, -1) * bol(0.22, 0.35, 0.5), 0.3, 0.5)
    leg(x, papier_(0.16, r, 700, 1200, 6500) * bol(0.16, 0.4, 0.4), 0.5, 0.5); leg(x, dicht(r, 0.1, 600, 5200, 32, 0.05, 0.5, 0.5), 0.62, 0.3); return x
@laag("drukkerij", "de drukkerij: achter de muur werkt de pers, zacht en tevreden, vel na vel", 14.4, 2.0)
def _(r, D):
    los = np.zeros(n_(D))                          # achttien slagen van 0,8 tel, en tien tandjes per tel: de ronde komt precies uit, dus de pers loopt door over de naad
    for i in range(18): leg(los, kamertje(zachte_slag(r), 0.18, 0.25)[:n_(1.0)], 0.2 + 0.8 * i + r.normal(0, 0.006), 0.24)
    for i in range(144): leg(los, dicht(r, 0.03, 1000, 6500, 12, 0.014, 0.4, 0.8), max(0, 0.1 * i + r.normal(0, 0.004)), 0.05 * r.uniform(0.3, 0.7))
    return 0.22 * filter_(kamer(r, D), 'high', 350), los
@laag("toren", "hoog in een toren: wind door de galmgaten, en hout dat kraakt", 16.0, 1.5)
def _(r, D):
    hout = np.zeros(n_(D)); strooi(hout, r, 0.42, lambda: trage_krak(r), 0.25, 0.9)
    return 0.8 * ruisglij(D, r, np.exp(traag(r, D, np.log(260), np.log(560), 2.3)), 0.5) * traag(r, D, 0.45, 1, 2.2) + 0.28 * ruisglij(D, r, np.exp(traag(r, D, np.log(720), np.log(1150), 1.9)), 0.4) * traag(r, D, 0.0, 1, 1.9) ** 2 + 0.34 * ver(hout, 1.5, 2.2)
def trage_krak(r):
    d = r.uniform(0.3, 0.8); n = n_(d); tempo = np.interp(np.linspace(0, 1, n), [0, 0.5, 1], r.uniform(14, 46, 3)); puls = np.diff(np.floor(np.cumsum(tempo) / HZ), prepend=0) * r.uniform(0.3, 1, n); h = r.uniform(0.85, 1.2)
    y = reson(puls, [(270 * h, 1, 0.05), (520 * h, 0.8, 0.035), (930 * h, 0.5, 0.02)]); return y / (np.abs(y).max() + 1e-9) * bol(d, 0.3, 0.4) * 0.6
@laag("beek", "de beek: water dat om stenen heen babbelt", 15.0)
def _(r, D):
    gang = traag(r, D, 0.55, 1, 0.8); groot = np.zeros(n_(D)); strooi(groot, r, 1.4, lambda: F.druppel_(r.uniform(260, 420), r.uniform(0.09, 0.15), 1.45), 0.1, 0.45)
    return 0.62 * bellen(D, r, 105 * gang, 420, 2400, 1.0) + 0.16 * ruis(D, r, 350, 1700, -4) * gang + 0.13 * ruis(D, r, 180, 620, -3) * traag(r, D, 0.6, 1, 1.5) + 0.35 * groot
def orgel_ver(r, tekst, tempo=150, hoger=0):
    """Een draaiorgel aan de overkant; het speelt het riviertje (sol mi la sol mi) en dan nog iets."""
    uit = np.zeros(n_(len(tekst) * 30 / tempo + 0.6))
    for i, m in enumerate(tekst):
        if m: h = 440 * 2 ** ((m + hoger - 69) / 12) * (1 + r.normal(0, 0.006)); d = 30 / tempo * 0.95; leg(uit, toon(np.full(n_(d), h), (1, 0.16, 0.3, 0.06, 0.12)) * bol(d, 0.1, 0.2), i * 30 / tempo)
    return uit
@laag("kermis_ver", "een kermis aan de overkant: de wind brengt flarden mee", 17.0, 2.0)
def _(r, D):
    o = np.zeros(n_(D)); los = np.zeros(n_(D)); wind = traag(r, D, 0.05, 1, 1.7) ** 1.5
    for t, s, h in ((0.8, (67, 64, 69, 67, 64, 0, 60, 62), 0), (5.4, (64, 65, 67, 0, 72, 71, 67), -4), (9.7, (67, 64, 69, 67, 64, 0, 62, 60), 1), (13.9, (65, 69, 67, 64), -6)): leg(o, orgel_ver(r, s, hoger=h), t)
    o = o * (0.5 + 0.5 * hak(D, r, 5, 0.5))
    strooi(los, r, 0.5, lambda: R('giechel', r), 0.1, 0.5); strooi(los, r, 0.6, lambda: F.hout_(r.uniform(250, 600), 0.09, r), 0.2, 0.6)
    return 0.6 * gemompel(r, D, 10, 1.0, 1.5, 2400) * (0.55 + 0.45 * wind) + 0.034 * ver(o, 2.2, 1.6, 1300) * wind + 0.18 * ver(los, 1.6, 1.8, 1500) + 0.3 * ruisglij(D, r, np.exp(traag(r, D, np.log(300), np.log(620), 2.2)), 0.6) * traag(r, D, 0.5, 1, 2)

# wat plekken noemen en wat niet op de lijst van acht stond
@laag("werkplaats", "de werkplaats van Bever: er draait altijd wel ergens een radertje, en er pruttelt iets", 16.0, 3.0)
def _(r, D):
    x = np.zeros(n_(D)); t = r.uniform(0, 1)
    while t < D:
        h = r.uniform(420, 950); w = r.uniform(0.09, 0.21); k = int(r.integers(3, 9)); s = r.uniform(0.2, 0.7)
        for i in range(k): leg(x, rad(h * (1 + 0.04 * (i % 2)), r), t + i * w * (1 + 0.05 * i) + r.normal(0, 0.006), s)
        t += k * w * 1.2 + r.uniform(0.6, 2.4)
    strooi(x, r, 0.25, lambda: trage_krak(r), 0.2, 0.5); return 0.55 * kamer(r, D) + 0.2 * ver(x, 0.6, 0.8) + 0.1 * bellen(D, r, 11 * traag(r, D, 0.1, 1, 2), 260, 620, 1.4)
@laag("klokken", "de winkel van een klokkenmaker: een heleboel klokken, en niet een loopt gelijk", 16.0, 3.0)
def _(r, D):
    los = np.zeros(n_(D))
    for i in range(9):
        n = int(r.integers(13, 42)); w = (D - LAP) / n; h = r.uniform(600, 2000); s = r.uniform(0.15, 0.8); t = r.uniform(0, w)        # elke klok past een heel aantal keer in de ronde: dan loopt hij door over de naad
        for j in range(n): leg(los, dicht(r, 0.05, h * (1.0 if j % 2 else 0.86), h * 6, 14, 0.022, 0.5, 0.6), t + j * w + r.normal(0, 0.003), s)
    return 0.5 * kamer(r, D), 0.1 * ver(los, 0.5, 0.6, 2200)
@laag("magazijn", "een groot stil magazijn vol gevonden spullen: lucht, een plank die zucht, iets dat een stukje zakt", 14.0, 5.0)
def _(r, D):
    x = np.zeros(n_(D)); strooi(x, r, 0.34, lambda: trage_krak(r), 0.2, 0.6); strooi(x, r, 0.16, lambda: ruis(0.5, r, 200, 1200, -3) * bol(0.5, 0.3, 0.6), 0.3, 0.7); strooi(x, r, 0.2, lambda: rad(r.uniform(700, 1300), r), 0.1, 0.35); return 0.9 * kamer(r, D) + 0.3 * ver(x, 1.3, 1.7)
@laag("krekels", "de tuin in de avond: krekels in het gras, en blaadjes", 16.0, 2.0)
def _(r, D):
    x = np.zeros(n_(D))
    for _ in range(6):                                                # elke krekel zijn eigen toon en zijn eigen tempo: kri-kri-kri, en af en toe even niets
        h = r.uniform(3000, 3900); w = r.uniform(0.42, 0.78); s = r.uniform(0.3, 0.8); k = int(r.integers(3, 6)); t = r.uniform(0, 1)
        while t < D:
            hz_ = h * r.uniform(0.94, 1.06); tel = 0.031 * r.uniform(0.84, 1.16)
            for i in range(k): leg(x, toon(glij(0.019, hz_ * 1.05, hz_ * 0.95), (1, 0.05)) * bol(0.019, 0.35, 0.5), t + tel * i + r.normal(0, 0.0012), s * (0.55 + 0.45 * i / (k - 1)))
            t += w * r.uniform(0.93, 1.07) + (r.uniform(0.8, 2.5) if r.random() < 0.08 else 0)
    return 0.6 * ruis(D, r, 260, 1500, -4) * traag(r, D, 0.5, 1, 2) + 0.095 * galm(x, 0.35, 0.7, 4200, 0) / (np.std(x) + 1e-9) * 0.35
@laag("ochtend", "het erf in de vroege ochtend: wat wind, kippen die scharrelen, en vogels die beginnen", 16.0, 2.0)
def _(r, D):
    x = np.zeros(n_(D)); strooi(x, r, 0.9, lambda: R('vogel', r), 0.1, 0.45)
    def tok(lang=False):                                              # tok, tok, tok ... togaaak
        d = r.uniform(0.3, 0.45) if lang else r.uniform(0.055, 0.1); h = r.uniform(430, 560)
        return filter_(stem(glij(d, (0, h * 0.9), (0.4, h * (1.45 if lang else 1.2)), (1, h * 0.85)), [(0, (700, 1500, 2700)), (0.4, (950, 1800, 2900)), (1, (750, 1500, 2600))], schor=0.45, r=r, val=-3), 'high', 400) * bol(d, 0.12, 0.45)
    kip = np.zeros(n_(D)); t = r.uniform(0, 1)
    while t < D:
        for _ in range(int(r.integers(3, 8))): leg(kip, tok(), t, r.uniform(0.35, 1)); t += r.uniform(0.15, 0.36)
        if r.random() < 0.45: leg(kip, tok(True), t, r.uniform(0.5, 0.9)); t += 0.5
        t += r.uniform(0.7, 2.4)
    return 0.34 * ruis(D, r, 300, 1700, -4) * traag(r, D, 0.45, 1, 1.6) + 0.22 * ver(x, 0.5, 0.8, 2800) + 0.5 * galm(filter_(kip / (np.abs(kip).max() + 1e-9) * 0.6, 'low', 3400, 1), 0.25, 0.4, 2800, 0)
@laag("redactie", "de redactie in de avond: iemand typt in de kamer ernaast, en buiten tikt een mast", 16.0, 3.0)
def _(r, D):
    x = np.zeros(n_(D)); t = 0.6
    while t < D - 1.2:
        for _ in range(int(r.integers(4, 12))): leg(x, toets(r, r.uniform(0.4, 1), r.uniform(0.92, 1.08)), t); t += r.choice([0.1, 0.13, 0.17, 0.24, 0.33])
        t += r.uniform(0.9, 2.6)
    buiten = np.zeros(n_(D)); strooi(buiten, r, 0.6, lambda: staven(0.16, [(1290, 1, 0.12), (2210, 0.5, 0.07)], 0.0015), 0.2, 0.7); strooi(buiten, r, 0.4, lambda: klots(r), 0.3, 0.8)
    return 0.6 * kamer(r, D) + 0.3 * ver(x, 0.5, 0.6, 1500) + 0.14 * ver(buiten, 0.7, 0.9, 1500)
@laag("winter", "een dorp onder de sneeuw: bijna niets, een vlaagje, en ver weg iemand die door de sneeuw stapt", 15.0, 5.0)
def _(r, D):
    x = np.zeros(n_(D)); t = 1.0
    while t < D:
        k = int(r.integers(4, 9)); w = r.uniform(0.5, 0.7); s = r.uniform(0.3, 0.8)
        for i in range(k): leg(x, ruis(0.16, r, 900, 3200, -2) * bol(0.16, 0.25, 0.6) * (0.4 + 0.6 * hak(0.16, r, 60, 0.8)), t + i * w + r.normal(0, 0.025), s)
        t += k * w + r.uniform(1.5, 4)
    return 0.8 * ruis(D, r, 260, 1200, -4) * traag(r, D, 0.5, 1, 2) + 0.3 * ruisglij(D, r, np.exp(traag(r, D, np.log(380), np.log(700), 2.2)), 0.5) * traag(r, D, 0.0, 1, 2) + 0.16 * ver(x, 0.3, 0.5)
@laag("zolder", "een zolder onder het dak: lucht, een balk die zucht, een duif buiten op de pannen", 15.0, 5.0)
def _(r, D):
    x, duif = np.zeros(n_(D)), np.zeros(n_(D)); strooi(x, r, 0.4, lambda: trage_krak(r), 0.2, 0.7); [leg(duif, R('duif', r), t, s) for t, s in ((3.4, 0.6), (10.8, 0.4))]
    return 0.8 * kamer(r, D) + 0.25 * ruisglij(D, r, np.exp(traag(r, D, np.log(420), np.log(760), 2.0)), 0.5) * traag(r, D, 0.0, 1, 2) ** 2 + 0.28 * ver(x, 0.6, 0.9) + 0.07 * ver(duif, 0.8, 0.9, 1500)
@laag("onderwater", "onder water: alles dof, en bellen die omhoog gaan", 16.0, 2.0)
def _(r, D):
    x = np.zeros(n_(D)); t = 0.4
    while t < D:
        for i in range(int(r.integers(3, 9))): leg(x, F.druppel_(r.uniform(190, 420) * (1 + 0.05 * i), r.uniform(0.08, 0.15), 1.5), t, r.uniform(0.2, 0.8)); t += r.uniform(0.05, 0.13)
        t += r.uniform(0.8, 2.6)
    return filter_(0.7 * ruis(D, r, 150, 700, -4) * traag(r, D, 0.6, 1, 1.7) + 0.4 * galm(x, 0.9, 1.4, 1100, 0) + 0.2 * ruisglij(D, r, np.exp(traag(r, D, np.log(220), np.log(420), 1.6)), 0.5) * traag(r, D, 0.3, 1, 1.5), 'low', 1300, 1)
from kunstjes import knip_
@laag("kapper", "bij de kapper: een schaar die knipt, twee die praten, en achterin een föhn", 16.0, 3.0)
def _(r, D):
    x = np.zeros(n_(D)); t = 0.7
    while t < D - 0.6:
        for _ in range(int(r.integers(2, 6))): leg(x, knip_(r, r.uniform(0.06, 0.1), 1.05, 0.2), t, r.uniform(0.4, 1)); t += r.uniform(0.2, 0.34)
        t += r.uniform(0.7, 2.2)
    fohn = ruis(5.0, r, 300, 2400, -2) * bol(5.0, 0.12, 0.12); uit = 0.5 * gemompel(r, D, 2, 0.3, 0.5, 2800) * 0.8 + 0.4 * kamer(r, D) + 0.16 * filter_(galm(x, 0.3, 0.4, 2800, 0), 'low', 3000, 1); leg(uit, fohn, 6.0, 0.22); return uit
