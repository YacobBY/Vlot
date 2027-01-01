# SPDX-License-Identifier: GPL-3.0-or-later
"""De geluidjes bij de kunstjes, per spel. Alles is uitgerekend: geen opnames, niets van anderen. Hoe een recept werkt staat in effecten.py.

`voor("hup")` zegt bij welk spel de recepten eronder horen; luister.py zet ze zo bij elkaar.
"""
from bouwsteen import *
import effecten

effecten.LUIDHEID["zacht"] = -27.0          # papier, een schaar, gefluister: dat is bijna alleen ruis. Harder zou `tem` er het hoog uit halen, en dan is het geen papier meer
SPEL = {}           # naam -> spel
def voor(spel):
    def k(naam, soort, uitleg, keer=1): SPEL[naam] = spel; return klank(naam, soort, uitleg, keer)
    return k

# ================================================================== Hup: klanken als zachte bollen, en een slak
k = voor("hup")

def bolletje(h, d=0.16, stijg=1.28): return toon(glij(d, (0, h), (0.3, h * 1.06), (1, h * stijg)), (1, 0.16, 0.05)) * omhul(d, 0.011, d * 1.15)
@k("bol_raakt", "grap", "twee bollen komen tegen elkaar: bwop, zacht en rond", keer=3)
def _(r):
    h = 330 * r.uniform(0.94, 1.12); return rij(0.26, (bolletje(h), 0, 0.8), (bolletje(h * 1.335, 0.15, 1.2), 0.045, 0.7), (ruisglij(0.06, r, glij(0.06, 700, 1300), 0.5) * bol(0.06, 0.4, 0.5), 0.0, 0.25))
@k("bol_kleeft", "grap", "de bollen plakken aan elkaar: smak, plop, en het is een woord")
def _(r):
    smak = reson(knetter(0.1, r, lijn(0.1, 200, 1400, 300)), [(620, 1, 0.02), (1150, 0.8, 0.014), (1900, 0.4, 0.01)]) * bol(0.1, 0.5, 0.3)
    return galm(rij(0.5, (smak / (np.abs(smak).max() + 1e-9), 0, 0.35), (toon(glij(0.13, (0, 210), (0.6, 560), (1, 760)), (1, 0.22, 0.05)) * omhul(0.13, 0.004, 0.17), 0.085, 1.0), (toon(np.full(n_(0.3), 523.25), (1, 0.1)) * omhul(0.3, 0.01, 0.34), 0.15, 0.3), (toon(np.full(n_(0.3), 392.0), (1, 0.1)) * omhul(0.3, 0.01, 0.34), 0.15, 0.28)), 0.1, 0.5)
@k("bol_los", "grap", "een klont laat los: hij rekt, rekt, en pok")
def _(r):
    d = 0.24; rek = toon(glij(d, (0, 240), (0.7, 430), (1, 620)) * (1 + 0.018 * np.sin(2 * np.pi * 34 * np.arange(n_(d)) / HZ)), (1, 0.5, 0.28, 0.12)) * lijn(d, (0, 0), (0.15, 0.5), (0.9, 1), (1, 0)) * (0.7 + 0.3 * hak(d, r, 60, 1))
    return rij(0.52, (rek, 0, 0.42), (toon(glij(0.08, 720, 330), (1, 0.25)) * omhul(0.08, 0.0015, 0.1), d - 0.005, 1.1), (bolletje(300, 0.11, 0.86), d + 0.085, 0.42), (bolletje(300, 0.09, 0.9), d + 0.17, 0.2))
@k("harmonica_open", "ding", "de trekharmonica van Haas gaat open: lucht, en een akkoord dat wakker wordt")
def _(r):
    d = 1.05; t = np.arange(n_(d)) / HZ; op = lijn(d, (0, 0), (0.12, 0.25), (0.6, 1), (0.85, 0.9), (1, 0))
    riet = lambda h, s: toon(h * (1 + 0.004 * np.sin(2 * np.pi * 5 * t)) * glij(d, (0, 0.97), (0.3, 1), (1, 1.0)), [1 / j ** 1.25 for j in range(1, 10)]) * s
    x = riet(196.0, 0.6) + riet(246.9 * 1.002, 0.7) + riet(293.7, 0.7) + riet(392.0 * 0.998, 0.5)
    return filter_(x, 'low', 2300, 1) * op * 0.35 + 0.5 * ruisglij(d, r, glij(d, 700, 1700, 1300), 0.8) * bol(d, 0.25, 0.4) + rij(d, (hout_(420, 0.06, r), 0.0, 0.4))
@k("harmonica_dicht", "ding", "de harmonica gaat vlug dicht: alles in een puf")
def _(r):
    d = 0.5; t = np.arange(n_(d)) / HZ; riet = lambda h, s: toon(h * glij(d, 1, 1.0, 1.05), [1 / j ** 1.2 for j in range(1, 10)]) * s
    x = riet(220.0, 0.6) + riet(277.2, 0.6) + riet(329.6 * 1.003, 0.6) + riet(440.0, 0.4)
    return filter_(x, 'low', 2300, 1) * lijn(d, (0, 0), (0.1, 1), (0.75, 0.7), (1, 0)) * 0.35 + 0.55 * ruisglij(d, r, glij(d, 1900, 800), 0.8) * bol(d, 0.1, 0.5) + rij(d, (hout_(330, 0.09, r), 0.41, 0.9))
@k("slakkenspoor", "dier", "Krul kruipt: nat en langzaam, en zijn spoor glimt")
def _(r):
    d = 1.5; t = np.arange(n_(d)) / HZ; zwaai = 0.55 + 0.45 * np.sin(2 * np.pi * 2.1 * t - 1.2)
    x = ruisglij(d, r, glij(d, 520, 900, 640, 1050, 700), 0.55) * zwaai * bol(d, 0.2, 0.3) + 0.35 * bellen(d, r, 55 * zwaai + 4, 700, 2200, 0.5, 0.3) * bol(d, 0.15, 0.25) * 2
    for i, h in enumerate((1568, 1760, 2093, 2349)): leg(x, bel_(h, 0.4), 0.55 + 0.2 * i, 0.07)
    return x
@k("krul_hup", "dier", "een hupje van een slak: hij rekt uit, trekt bij, en landt")
def _(r):
    return rij(0.62, (ruisglij(0.2, r, glij(0.2, 500, 1100), 0.5) * bol(0.2, 0.4, 0.3), 0, 0.5), (toon(glij(0.17, 190, 330), (1, 0.3, 0.1)) * bol(0.17, 0.3, 0.4), 0.05, 0.5), (toon(glij(0.14, 260, 120), (1, 0.4, 0.15)) * omhul(0.14, 0.003, 0.18), 0.29, 1.0), (ruis(0.07, r, 250, 1600) * omhul(0.07, 0.002), 0.29, 0.8), (bolletje(420, 0.1, 1.2), 0.4, 0.22))
@k("klop_huisje", "ding", "een klop op het huisje van Krul: klein, hol en van kalk", keer=3)
def _(r):
    h = r.uniform(0.95, 1.06); tik_ = tikje(r, 0.006, 600, 5000)
    x = rij(0.24, (staven(0.16, [(560 * h, 1.0, 0.10), (905 * h, 0.8, 0.085), (1480 * h, 0.45, 0.06), (2310 * h, 0.25, 0.04)], 0.0008), 0, 1.0), (tik_, 0, 0.9), (toon(glij(0.06, 240, 170)) * omhul(0.06, 0.002), 0, 0.5))
    y = x.copy(); leg(y, x, 0.0042, 0.45); leg(y, x, 0.0095, 0.28); return y            # het is hol: de klop komt twee keer terug
@k("steen_water", "natuur", "een steen in het water: ploemp")
def _(r):
    x = rij(1.15, (ruis(0.05, r, 500, 5000) * omhul(0.05, 0.001), 0, 0.7), (toon(glij(0.05, 300, 180)) * omhul(0.05, 0.001), 0, 0.6), (toon(glij(0.19, (0, 170), (0.35, 260), (1, 560)), (1, 0.15)) * lijn(0.19, (0, 0), (0.12, 1), (0.6, 0.6), (1, 0)), 0.055, 1.5), (ruis(0.42, r, 450, 4200, -4) * omhul(0.42, 0.02, 0.4), 0.05, 0.55))
    for i in range(11): leg(x, druppel_(r.uniform(500, 1500), r.uniform(0.03, 0.07)), 0.2 + 0.7 * r.beta(1.2, 2.2), r.uniform(0.06, 0.28))
    return x
@k("put_plons", "natuur", "diep in de put: plons, en dan komt de plons langzaam en laag terug")
def _(r):
    eerst = effecten.LIJST["plons"][3](r); diep = trager(eerst, 1.75)
    return rij(3.4, (galm(filter_(eerst, 'low', 2200, 1), 1.3, 1.6, 1700, 1.4), 0, 0.75), (galm(filter_(diep, 'low', 1500, 1), 1.9, 2.2, 1300, 1.5), 1.0, 1.0))
@k("steentoon", "ding", "een stapsteen klinkt: een steen met een toon erin; het spel speelt hem hoger of lager (dit is de c)")
def _(r): return rij(0.7, (staven(0.65, [(523.25, 1, 0.55), (523.25 * 2.76, 0.22, 0.16), (523.25 * 5.1, 0.07, 0.06)], 0.0015), 0, 1.0), (tikje(r, 0.008, 700, 5000), 0, 0.45), (hout_(261.6, 0.1, r), 0, 0.25))

# ================================================================== Klopt: rondlopen in wat iemand vertelt
k = voor("klopt")

def vel(d, r, van, naar, hapert=26):
    """Een groot vel papier dat over iets heen schuift."""
    x = ruisglij(d, r, glij(d, van, naar, 0.8 * naar), 0.85) * (0.45 + 0.55 * uniform_filter1d(hak(d, r, hapert, 1.4), 300)) + 0.55 * papier_(d, r, lijn(d, 30, 260, 120), 1000, 6000, 0.3)
    return x * bol(d, 0.25, 0.35)
@k("versie_over", "zacht", "een versie schuift over de plek: een groot vel oud papier")
def _(r): return rij(1.25, (vel(1.0, r, 700, 2300), 0, 1.0), (ruis(0.3, r, 120, 700, -3) * bol(0.3, 0.3, 0.6), 0.72, 0.8), (toon(glij(0.12, 150, 90)) * omhul(0.12, 0.006), 0.96, 0.5), (papier_(0.18, r, 300) * omhul(0.18, 0.004), 0.96, 0.7))
@k("versie_terug", "zacht", "en hij schuift weer weg: dit is de echte plek")
def _(r): return rij(0.95, (papier_(0.1, r, 260) * omhul(0.1, 0.003), 0, 0.6), (vel(0.8, r, 2400, 900), 0.03, 1.0))
@k("scheur", "zacht", "papier dat scheurt", keer=2)
def _(r):
    d = r.uniform(0.75, 1.0); gang = lijn(d, (0, 0.3), (0.15, 0.5), (0.6, 0.85), (1, 1.0)) * (0.3 + 0.7 * hak(d, r, 80, 1.3)) * (0.6 + 0.4 * hak(d, r, 9, 0.8))
    k_ = knetter(d, r, 700 + 3600 * gang, 3.2) + 0.25 * knetter(d, r, 5000 * gang, 1.5); hoog = filter_(k_, 'band', [1900, 12500], 1); vel_ = reson(k_, [(430, 0.6, 0.012), (870, 1, 0.01), (1500, 0.9, 0.006)])
    y = (hoog / np.std(hoog) + 0.4 * vel_ / np.std(vel_)) * gang * bol(d, 0.03, 0.015) * 0.2
    return kamertje(rij(d + 0.28, (dicht(r, 0.03, 1200, 8000, 14, 0.01), 0, 0.5), (y, 0.01, 1.0), (ruisglij(0.22, r, glij(0.22, 3800, 1500), 0.8) * bol(0.22, 0.08, 0.85), d - 0.02, 0.4), (papier_(0.16, r, 160, 1200, 8000) * omhul(0.16, 0.01), d + 0.04, 0.3)), 0.16, 0.25)
def knip_(r, d=0.13, h=1.0, papier=1.0):
    """Een knip: twee bladen die langs elkaar schuiven, door papier heen, en dan dicht: krrsj-snik. Het staal zingt mee, daaraan hoor je dat het een schaar is."""
    druk = lijn(d, (0, 0.04), (0.35, 0.35), (0.93, 1), (1, 0.3)); staal = reson(r.normal(size=n_(d)) * druk, [(2300 * h, 0.5, 0.02), (3200 * h, 1, 0.035), (4700 * h, 0.9, 0.03), (6900 * h, 0.7, 0.02)])
    schuift = ruisglij(d, r, glij(d, 2700 * h, 5600 * h), 0.42) * druk; vezel = filter_(knetter(d, r, 900, 3.0), 'band', [1100, 8000], 1) * lijn(d, 0.35, 1)
    return rij(d + 0.14, (staal / (np.std(staal) + 1e-9) * 0.13, 0, 0.9), (schuift, 0, 0.45), (vezel / (np.std(vezel) + 1e-9) * 0.2, 0, 0.9 * papier), (dicht(r, 0.11, 2200 * h, 9500, 22, 0.085, 0.3, 1.0), d, 0.9), (dicht(r, 0.06, 600, 2400, 12, 0.025, 0.5, 0.3), d, 0.35))
@k("knipsel", "zacht", "een knipsel: vlug knippend langs een rand, en het ligt los")
def _(r):
    x = np.zeros(n_(1.15)); t = 0.0
    for i in range(5): d = r.uniform(0.07, 0.1); leg(x, knip_(r, d, 1.08, 0.8), t, r.uniform(0.75, 1)); t += d + r.uniform(0.045, 0.065)
    leg(x, ruisglij(0.2, r, glij(0.2, 1900, 900), 0.6) * bol(0.2, 0.3, 0.5), t, 0.4); leg(x, papier_(0.1, r, 260) * omhul(0.1, 0.002), t + 0.19, 0.7); return x
@k("knipsel_past", "ding", "het knipsel past in het witte gat: fft, tok")
def _(r): return galm(rij(0.55, (ruisglij(0.16, r, glij(0.16, 1300, 2600), 0.5) * bol(0.16, 0.5, 0.3), 0, 0.6), (hout_(392, 0.14, r), 0.17, 0.9), (papier_(0.06, r, 500) * omhul(0.06, 0.001), 0.17, 0.6), (bel_(784, 0.32), 0.19, 0.25)), 0.1, 0.4)

def klepel(h, d, dof=0.0, r=None):
    """De stadsklok van Praatum: een grote klok met een barst. Zijn boventonen liggen er allemaal een beetje naast en zweven, en zijn toon zakt weg: BOINK."""
    t = np.arange(n_(d)) / HZ; zak = 1 + 0.12 * np.exp(-t / 0.03) - 0.035 * np.minimum(1, t / 0.6); wieg = 1 + 0.01 * np.exp(-2.2 * t) * np.sin(2 * np.pi * 7.5 * t); uit = np.zeros(len(t))
    for i, (v, a, q) in enumerate(((0.5, 0.4, 2.4), (1.0, 0.8, 1.7), (1.17, 0.9, 1.5), (1.47, 0.6, 1.1), (1.98, 1.0, 1.0), (2.49, 0.55, 0.7), (2.66, 0.5, 0.65), (3.05, 0.75, 0.7), (4.1, 0.7, 0.55), (5.35, 0.6, 0.42), (6.7, 0.5, 0.32), (8.2, 0.4, 0.24), (9.9, 0.3, 0.18))):
        for u in (0.9965, 1.0042): uit += 0.5 * a * (1 - dof) ** (v * 1.1) * np.sin(2 * np.pi * np.cumsum(h * v * u * zak * wieg) / HZ + i * u) * 10 ** (-3 * t / (q * d * (1 - 0.8 * dof)))
    return uit * omhul(d, 0.0012 + 0.008 * dof, 1e9)
def oink(h, d=0.3):
    """De veer in het midden van BOINK."""
    return stem(glij(d, (0, h * 1.5), (0.25, h * 2.3), (1, h * 1.7)), [(0, (480, 850, 2400)), (0.45, (420, 1900, 2600)), (1, (350, 2100, 2700))], val=-5) * omhul(d, 0.005, d * 1.1)
@k("boink", "ding", "de stadsklok van Praatum slaat, vals: BOINK")
def _(r):
    b = klepel(233.1, 2.6); rammel = reson(knetter(0.5, r, lijn(0.5, 120, 20)), [(1250, 1, 0.03), (1830, 0.7, 0.025)]) * lijn(0.5, 1, 0)
    return galm(rij(2.7, (b / np.abs(b).max(), 0, 1.0), (oink(233.1), 0.01, 0.26), (dicht(r, 0.2, 500, 8000, 50, 0.1, 0.4, 1.0), 0, 0.55), (rammel / (np.abs(rammel).max() + 1e-9), 0.05, 0.14)), 0.16, 0.9)
@k("boink_sok", "ding", "dezelfde klok met een sok om de klepel: doef")
def _(r):
    b = klepel(233.1, 0.8, 0.62); return rij(0.9, (b / np.abs(b).max(), 0, 0.75), (toon(glij(0.16, 170, 95), (1, 0.35)) * omhul(0.16, 0.007, 0.2), 0, 0.9), (ruis(0.14, r, 200, 1500, -3) * omhul(0.14, 0.008, 0.14), 0, 1.3), (ruisglij(0.2, r, glij(0.2, 1400, 800), 0.6) * bol(0.2, 0.2, 0.6), 0.03, 0.22))

def rad(h, r, toon_=0.35): return dicht(r, 0.09, h * 0.8, min(9000, h * 8), 22, 0.05, 0.6, 0.9) * 0.9 + toon_ * staven(0.09, [(h, 1, 0.05), (h * 2.3, 0.4, 0.03)], 0.0008)
def zucht_(r, d=0.14): return ruis(d, r, 350, 3000, -3) * omhul(d, 0.012, d)
@k("machine_goed", "ding", "de machine van Bever doet het: alles in de maat, en aan het eind ting")
def _(r):
    x = np.zeros(n_(3.3)); s = 0.15
    for i in range(16): leg(x, rad((392, 523, 440, 587)[i % 4], r), i * s, 0.9 if i % 4 == 0 else 0.6)
    for i in range(0, 16, 4): leg(x, zucht_(r), i * s, 0.9); leg(x, toon(glij(0.1, 150, 95), (1, 0.5)) * omhul(0.1, 0.003), i * s, 0.8); leg(x, zucht_(r, 0.1), (i + 2) * s, 0.45)
    leg(x, bel_(1046.5, 0.8), 16 * s, 0.9); leg(x, bel_(1318.5, 0.8), 16 * s + 0.01, 0.5); leg(x, ruis(0.5, r, 500, 3500, -3) * omhul(0.5, 0.03, 0.5), 16 * s + 0.12, 0.35); return x
@k("machine_fout", "grap", "de machine doet ook iets, maar iets anders: hij hapert, draait door, boing, en zucht")
def _(r):
    x = np.zeros(n_(3.5)); t = 0.0; w = 0.17
    for i in range(17):
        h = (392, 523, 440, 587)[i % 4] * (1 + 0.035 * max(0, i - 5)) * r.uniform(0.96, 1.04); leg(x, rad(h, r), t, r.uniform(0.6, 1))
        if i % 4 == 0 or i == 6: leg(x, zucht_(r), t + (0.05 if i > 3 else 0), 0.9); leg(x, toon(glij(0.1, 150 + 6 * i, 95), (1, 0.5)) * omhul(0.1, 0.003), t, 0.8)
        t += w * (2.0 if i == 4 else 0.55 if i in (6, 7) else 1.0); w *= 0.93 if i > 6 else 1.0
    leg(x, veer(0.7, 210, 0.3, 11, 0.9), t, 0.9); leg(x, staven(0.3, [(620, 1, 0.16), (1430, 0.6, 0.1), (2210, 0.3, 0.06)]), t + 0.1, 0.5)
    for i in range(5): leg(x, rad(700 - 70 * i, r), t + 0.38 + 0.11 * i * (1 + 0.14 * i), 0.5 * 0.8 ** i)
    leg(x, ruisglij(0.9, r, glij(0.9, 1700, 420), 0.6) * bol(0.9, 0.06, 0.85), t + 0.42, 0.6); return x
@k("hendel", "ding", "een hendel gaat om: kraak, en klak")
def _(r): return kamertje(rij(0.55, (reson(knetter(0.17, r, 260), [(700, 1, 0.012), (1300, 0.8, 0.01), (2400, 0.5, 0.006)]) * 2.5 * bol(0.17, 0.5, 0.2), 0, 0.8), (dicht(r, 0.3, 190, 5200, 44, 0.24, 0.6, 1.0), 0.17, 1.0), (dreun(r, 0.14, 70, 300), 0.17, 1.1), (dicht(r, 0.1, 900, 6000, 20, 0.05), 0.225, 0.3)), 0.25, 0.35)

def gong(h, d): return staven(d, [(h, 1, d * 1.1), (h * 2.09, 0.5, d * 0.7), (h * 2.94, 0.35, d * 0.45), (h * 4.1, 0.15, d * 0.25)], 0.0008)
@k("telefoon", "ding", "de oude telefoon gaat: twee belletjes met een hamertje ertussen")
def _(r):
    x = np.zeros(n_(1.75)); a, b = gong(1046, 0.55), gong(1318, 0.55)
    for deel in (0.0, 0.62):
        for i in range(10): leg(x, a if i % 2 == 0 else b, deel + i * 0.042, r.uniform(0.75, 1)); leg(x, tikje(r, 0.004, 800, 4500), deel + i * 0.042, 0.35)
        leg(x, reson(knetter(0.42, r, 200), [(260, 1, 0.03), (510, 0.7, 0.02)]) * 2, deel, 0.5)
    return x
@k("kiesschijf", "ding", "een nummer draaien: de schijf gaat rond, en ratelt terug")
def _(r):
    x = np.zeros(n_(1.4)); n = n_(0.36); op = ruisglij(0.36, r, glij(0.36, 1500, 3100), 0.5) * (0.35 + 0.65 * (np.sin(2 * np.pi * np.cumsum(np.linspace(34, 62, n)) / HZ) > 0.2)) * bol(0.36, 0.2, 0.2); leg(x, op, 0, 0.55)
    leg(x, dicht(r, 0.1, 380, 5000, 30, 0.07), 0.37, 0.8); terug = ruisglij(0.74, r, glij(0.74, 2100, 1900), 0.5) * (0.4 + 0.6 * hak(0.74, r, 120, 0.6)) * bol(0.74, 0.04, 0.05); leg(x, terug, 0.44, 0.34)
    for i in range(8): leg(x, dicht(r, 0.06, 600, 6000, 26, 0.03), 0.46 + 0.087 * i + r.normal(0, 0.002), 0.5 + 0.1 * (i % 2)); leg(x, dreun(r, 0.05, 120, 420, 0.02), 0.46 + 0.087 * i, 0.3)
    leg(x, dicht(r, 0.16, 300, 5000, 36, 0.1), 1.17, 0.95); return kamertje(x, 0.2, 0.25)
@k("hoorn_op", "ding", "de hoorn gaat van de haak")
def _(r): return kamertje(rij(0.42, (dicht(r, 0.1, 420, 5200, 30, 0.06), 0, 0.8), (ruisglij(0.14, r, glij(0.14, 900, 1900), 0.6) * bol(0.14), 0.05, 0.25), (dicht(r, 0.08, 900, 6000, 24, 0.035), 0.16, 0.55), (gong(1046, 0.2), 0.165, 0.04)), 0.22, 0.25)
@k("hoorn_neer", "ding", "de hoorn gaat op de haak: klonk, en een heel klein ting")
def _(r): return kamertje(rij(0.75, (dicht(r, 0.16, 260, 4600, 40, 0.11, 0.6, 1.0), 0, 1.0), (dreun(r, 0.08, 90, 350, 0.03), 0, 0.8), (dicht(r, 0.08, 700, 5200, 24, 0.04), 0.075, 0.6), (gong(1046, 0.6), 0.08, 0.09)), 0.2, 0.28)
@k("een_voet", "ding", "iemand komt de trap af met een sok aan: tik, pof, tik, pof", keer=1)
def _(r):
    x = np.zeros(n_(2.9))
    for i in range(3): leg(x, dicht(r, 0.12, 380, 5200, 30, 0.06, 0.6, 1.2), 0.92 * i, 1 - 0.08 * i); leg(x, dreun(r, 0.08, 90, 380, 0.03), 0.92 * i, 0.5); leg(x, ruis(0.14, r, 110, 650, -3) * omhul(0.14, 0.014, 0.15), 0.92 * i + 0.46, 0.45); leg(x, ruisglij(0.1, r, glij(0.1, 1500, 900), 0.6) * bol(0.1, 0.3, 0.6), 0.92 * i + 0.47, 0.08)
    return galm(x, 0.4, 1.2, 2600)

# ================================================================== Tenzij: regels op borden
k = voor("tenzij")
@k("stempel_bonk", "ding", "het grote stempel: even in de inkt, en dan BONK op het formulier")
def _(r): return galm(rij(0.95, (ruis(0.05, r, 300, 1800) * omhul(0.05, 0.004), 0, 0.5), (bellen(0.07, r, 90, 800, 1800, 0.5) * 2, 0.02, 0.4), (ruisglij(0.14, r, glij(0.14, 500, 900), 0.5) * bol(0.14, 0.5, 0.2), 0.16, 0.25), (staven(0.4, [(92, 0.8, 0.34), (178, 1, 0.26), (342, 0.7, 0.15), (655, 0.4, 0.08), (1180, 0.25, 0.04)]), 0.31, 1.3), (ruis(0.06, r, 250, 3600) * omhul(0.06, 0.001), 0.31, 1.3), (rad(420, r), 0.43, 0.3)), 0.16, 0.9)
@k("bord_om", "ding", "een bord klapt om: het zwaait, piept even, en klak")
def _(r):
    d = 0.3; piep_ = reson(np.diff(np.floor(np.cumsum(glij(d, 90, 150, 105)) / HZ), prepend=0) * r.uniform(0.4, 1, n_(d)), [(780, 1, 0.03), (1230, 0.9, 0.025), (2050, 0.6, 0.015)]); piep_ = piep_ / (np.abs(piep_).max() + 1e-9) * bol(d, 0.3, 0.3)
    klap_ = lambda s: dicht(r, 0.32, 210, 4800, 46, 0.2, 0.7, 1.2) * s + rij(0.32, (dreun(r, 0.12, 80, 340, 0.045), 0, s))
    return kamertje(rij(0.9, (piep_, 0, 0.3), (ruisglij(d, r, glij(d, 500, 1700), 0.6) * bol(d, 0.6, 0.15), 0.04, 0.6), (klap_(1), 0.33, 1.0), (klap_(0.3), 0.47, 1.0), (klap_(0.12), 0.56, 1.0)), 0.22, 0.35)
@k("regel_langer", "grap", "een regel wordt langer: er schuift een stuk bij, en het klikt vast")
def _(r):
    x = np.zeros(n_(1.15)); t = 0.0
    for i in range(20): leg(x, staven(0.05, [(520 * 2 ** (i * 0.9 / 12), 1, 0.04), (1240 * 2 ** (i * 0.9 / 12), 0.4, 0.02)]) + rij(0.05, (tikje(r, 0.005, 900, 5000), 0, 0.35)), t, 0.45 + 0.02 * i); t += 0.052 - 0.0013 * i
    leg(x, ruisglij(t, r, glij(t, 700, 2100), 0.4) * bol(t, 0.3, 0.1), 0, 0.45); leg(x, hout_(330, 0.14, r), t + 0.03, 1.2); leg(x, papier_(0.09, r, 300) * omhul(0.09, 0.002), t + 0.03, 0.6); leg(x, bel_(1174.7, 0.25), t + 0.04, 0.2); return x
@k("regel_hangt", "ding", "een regel hangt, en geldt: twee tikken met een hamertje, en een zacht gongetje")
def _(r): return galm(rij(1.3, (hout_(310, 0.1, r), 0, 0.9), (staven(0.06, [(1350, 1, 0.04), (2600, 0.5, 0.02)]), 0, 0.5), (hout_(330, 0.1, r), 0.17, 1.0), (staven(0.06, [(1420, 1, 0.04), (2700, 0.5, 0.02)]), 0.17, 0.5), (staven(0.9, [(392, 1, 0.9), (784, 0.35, 0.6), (1108, 0.15, 0.4)], 0.008), 0.34, 0.5)), 0.14, 0.7)
@k("sluisdeur", "ding", "de sluisdeur gaat open: zwaar hout dat kreunt, en water dat zijn kans ziet")
def _(r):
    d = 3.0; x = np.zeros(n_(3.8)); leg(x, dicht(r, 0.3, 160, 3200, 60, 0.12, 0.6, 0.8), 0, 0.8); leg(x, dreun(r, 0.2, 60, 300, 0.06), 0, 0.8)
    for t0, l, a, b, s in ((0.1, 0.9, 21, 44, 0.8), (1.05, 0.7, 36, 24, 1.0), (1.8, 1.2, 27, 13, 0.7)):
        m = n_(l); puls = np.diff(np.floor(np.cumsum(np.maximum(4, np.linspace(a, b, m) * (1 + 0.35 * uniform_filter1d(r.normal(size=m), 1200) * 34))) / HZ), prepend=0) * r.uniform(0.25, 1, m); h = r.uniform(0.9, 1.1)
        y = reson(puls, [(f * h * r.uniform(0.93, 1.07), 1 / (1 + f / 1400), 0.012 + 4 / f * 0.5) for f in (230, 310, 405, 520, 640, 790, 960, 1180, 1500, 1900, 2500, 3200)]); leg(x, y / (np.abs(y).max() + 1e-9) * bol(l, 0.2, 0.35), t0, 1.5 * s)
    leg(x, ruis(3.3, r, 400, 7000, -2) * lijn(3.3, (0, 0), (0.3, 0.45), (0.7, 1), (1, 0)) * (0.8 + 0.2 * hak(3.3, r, 12, 0.6)), 0.4, 0.95); leg(x, bellen(3.1, r, lijn(3.1, 20, 220, 90), 500, 3000, 0.8), 0.5, 0.5); return galm(x, 0.1, 0.8, 3000)
@k("badkuip", "ding", "een badkuip op het water: bong, en hij dobbert")
def _(r):
    kuip = lambda h, s: staven(0.9, [(h, 1, 0.75), (h * 1.61, 0.7, 0.5), (h * 2.45, 0.5, 0.32), (h * 3.9, 0.25, 0.16), (h * 5.6, 0.12, 0.08)], 0.003) * s; x = np.zeros(n_(1.9))
    leg(x, kuip(176, 1), 0); leg(x, ruis(0.05, r, 250, 2200) * omhul(0.05, 0.002), 0, 0.7); leg(x, kuip(168, 0.35), 0.62); leg(x, kuip(172, 0.16), 1.14)
    for t0, s in ((0.06, 1), (0.66, 0.7), (1.16, 0.45)): leg(x, ruisglij(0.42, r, glij(0.42, 420, 1000, 560), 0.6) * bol(0.42, 0.35, 0.6), t0, 0.6 * s); leg(x, bellen(0.4, r, 45, 380, 1200, 1.2), t0 + 0.05, 0.8 * s)
    return x
@k("vlek", "grap", "een druppel inkt valt op het register: plets")
def _(r): return rij(0.5, (druppel_(520, 0.07, 1.3), 0, 0.5), (ruis(0.05, r, 400, 4500) * omhul(0.05, 0.001), 0.09, 1.1), (toon(glij(0.1, 300, 140), (1, 0.3)) * omhul(0.1, 0.002), 0.09, 1.0), (druppel_(900, 0.04), 0.2, 0.25), (druppel_(1200, 0.04), 0.27, 0.15))

# ================================================================== Bron: een krant van uitgeknipte woorden
k = voor("bron")
@k("schaar", "zacht", "een schaar door krantenpapier: krrsj, krrsj", keer=2)
def _(r):
    d = r.uniform(0.15, 0.19); return rij(1.1, (knip_(r, d, 0.92, 1.2), 0, 0.9), (knip_(r, d * 0.9, 0.95, 1.2), d + 0.15, 1.0), (knip_(r, d * 0.95, 0.93, 1.2), 2 * d + 0.29, 0.9), (ruisglij(0.16, r, glij(0.16, 1800, 900), 0.6) * bol(0.16, 0.3, 0.6), 3 * d + 0.42, 0.25))
@k("plakken", "ding", "een strookje vastplakken: een veeg lijm, en twee keer aandrukken")
def _(r):
    veeg = ruisglij(0.3, r, glij(0.3, 600, 1100, 760), 0.55) * bol(0.3, 0.3, 0.4) + 0.5 * bellen(0.3, r, 120, 700, 1900, 0.4) * bol(0.3, 0.3, 0.3); klop_ = lambda s: toon(glij(0.1, 190, 110), (1, 0.35)) * omhul(0.1, 0.004) + 0.9 * papier_(0.1, r, 420) * omhul(0.1, 0.002) * s
    return rij(0.95, (veeg, 0, 0.8), (papier_(0.13, r, 200) * bol(0.13, 0.5, 0.3), 0.33, 0.45), (klop_(1.0), 0.47, 0.9), (klop_(0.8), 0.68, 0.75))
@k("stift", "zacht", "een dikke stift veegt een woord zwart", keer=3)
def _(r):
    d = r.uniform(0.38, 0.55); h = r.uniform(1150, 1400); baan = glij(d, (0, h * 0.8), (0.3, h * 1.15), (0.8, h * 1.05), (1, h * 0.75))
    piept = toon(baan * (1 + 0.02 * uniform_filter1d(r.normal(size=n_(d)), 500) * 20), (1, 0.45, 0.2, 0.08)) * hak(d, r, 22, 2.2)
    return rij(d + 0.08, (tikje(r, 0.012, 300, 2500), 0, 0.5), (ruisglij(d, r, baan * 1.35, 0.5) * bol(d, 0.12, 0.2) * (0.7 + 0.3 * hak(d, r, 70, 0.6)), 0.005, 1.0), (piept * bol(d, 0.2, 0.25), 0.005, 0.2))
def toets(r, s=1.0, h=1.0):
    """TAK-tk: de stang slaat de letter op het papier, en valt daarna terug terwijl de wagen een plaats verder springt."""
    t = np.arange(n_(0.1)) / HZ; slaat = ruis(0.1, r, 900 * h, 11000, 1.0) * 3.4 * np.exp(-t / r.uniform(0.005, 0.008)) * np.minimum(1, t / 0.0004)
    return rij(0.24, (dicht(r, 0.03, 1500, 8000, 16, 0.01, 0.3), 0, 0.14 * s), (slaat, 0.021, 0.8 * s), (dicht(r, 0.12, 620 * h, 7000, 56, 0.05, 0.45, 0.0), 0.021, 0.95 * s), (dreun(r, 0.05, 140, 520, 0.016), 0.021, 0.4 * s), (dicht(r, 0.06, 700, 6500, 34, 0.022, 0.4, 1.0), 0.1 + r.uniform(0, 0.025), 0.42 * s), (dicht(r, 0.04, 2200, 9500, 20, 0.011, 0.3, 1.2), 0.075 + r.uniform(0, 0.01), 0.22 * s))
@k("typ", "zacht", "een toets van de typemachine: tak", keer=4)
def _(r): return kamertje(toets(r, 1.0, r.uniform(0.9, 1.12)), 0.22, 0.25)
@k("typ_bel", "ding", "het belletje aan het eind van de regel")
def _(r): return rij(0.95, (bel_(1760, 0.95), 0), (bel_(1768, 0.9), 0, 0.45), (tikje(r, 0.005), 0, 0.4))
def wagen(r):
    x = np.zeros(n_(0.8)); t = 0.05; leg(x, dicht(r, 0.08, 500, 6000, 26, 0.04), 0, 0.5)
    for i in range(26): leg(x, dicht(r, 0.03, 1300, 8000, 14, 0.012, 0.4, 1.0), t, r.uniform(0.25, 0.42)); t += (0.0185 - 0.00025 * i) * r.uniform(0.9, 1.1)
    leg(x, ruisglij(0.45, r, glij(0.45, 1500, 3300), 0.6) * bol(0.45, 0.2, 0.1), 0.05, 0.5); leg(x, dicht(r, 0.24, 210, 5600, 44, 0.16, 0.6, 1.1), t + 0.01, 1.0); leg(x, dreun(r, 0.1, 70, 320, 0.04), t + 0.01, 1.0); return x
@k("typ_wagen", "zacht", "de wagen schuift terug naar het begin: rrrt, klonk")
def _(r): return kamertje(wagen(r), 0.22, 0.28)
@k("typemachine", "zacht", "iemand typt een hele regel: tikken, ting, en terug")
def _(r):
    x = np.zeros(n_(3.9)); t = 0.0
    for i in range(19):
        if i in (4, 9, 14): leg(x, dreun(r, 0.08, 90, 420, 0.03), t, 0.7); leg(x, dicht(r, 0.06, 500, 3500, 20, 0.03), t, 0.3); t += r.uniform(0.11, 0.16)
        leg(x, toets(r, r.uniform(0.6, 1), r.uniform(0.88, 1.14)), t); t += r.choice([0.085, 0.1, 0.115, 0.13, 0.16, 0.19]) * r.uniform(0.9, 1.1)
    leg(x, bel_(1760, 0.9), t - 0.03, 0.28); leg(x, wagen(r), t + 0.2, 0.95); return kamertje(x, 0.28, 0.35)
def slag(r, s=1.0):
    """Een slag van de pers: geen klap maar een heel rijtje, want er beweegt van alles: pallen, de plaat, lucht, een vel dat wegschuift, en een arm die teruggaat."""
    x = rij(0.66, (dreun(r, 0.16, 90, 420, 0.05), 0.075, 0.4 * s), (ruis(0.24, r, 1200, 7500, -2) * bol(0.24, 0.3, 0.6), 0.15, 0.85 * s), (papier_(0.15, r, 900, 1300, 8000) * bol(0.15, 0.4, 0.4), 0.27, 0.6 * s))
    for t, laag, hoog, lang, v in ((0, 420, 5200, 0.05, 0.45), (0.045, 700, 7000, 0.035, 0.4), (0.075, 210, 4200, 0.2, 0.8), (0.1, 900, 7500, 0.03, 0.45), (0.19, 520, 6000, 0.05, 0.35), (0.31, 800, 7000, 0.035, 0.4), (0.36, 380, 5200, 0.08, 0.55), (0.42, 1000, 8000, 0.025, 0.3)): leg(x, dicht(r, min(0.3, lang * 2), laag, hoog, 40, lang, 0.5, 0.6), t + r.normal(0, 0.003), v * s * r.uniform(0.85, 1.1))
    return x
def raderwerk(r, d, gang):
    """Tandwielen die doorlopen: tikjes die elkaar op de hielen zitten, en gezoem zonder toon. gang: kromme van 0 tot 1."""
    x = np.zeros(n_(d) + n_(0.1)); t = 0.0
    while t < d: g = gang[min(len(gang) - 1, n_(t))]; leg(x, dicht(r, 0.04, 900, 7500, 14, 0.016, 0.4, 0.9), t, (0.2 + 0.8 * g) * r.uniform(0.5, 1)); t += (0.19 - 0.1 * g) * r.uniform(0.9, 1.1)
    x = x[:n_(d)]; return 0.5 * x + (0.45 * ruis(d, r, 250, 2600, -3) * (0.6 + 0.4 * hak(d, r, 22, 0.7)) + 0.9 * ruis(d, r, 80, 340, -2)) * gang
@k("drukpers", "ding", "de drukpers slaat aan: een schakelaar, een motor die wakker wordt, en dan vel na vel")
def _(r):
    L = 4.4; x = np.zeros(n_(L)); d = 4.1; leg(x, dicht(r, 0.12, 350, 5500, 30, 0.07), 0, 0.9); leg(x, raderwerk(r, d, lijn(d, (0, 0.0), (0.12, 0.35), (0.4, 0.85), (0.85, 0.9), (1, 0.0))), 0.05, 0.6); t = 0.75
    for w in (0.7, 0.6, 0.54, 0.5, 0.5, 0.5): leg(x, slag(r, r.uniform(0.85, 1)), t, 0.85); t += w * r.uniform(0.985, 1.015)
    return galm(x * lijn(L, (0, 1), (0.86, 1), (1, 0.0)), 0.22, 0.6, 3600)
@k("camera", "zacht", "een oude camera: klik, tsjak, en de film draait door")
def _(r):
    x = rij(1.0, (dicht(r, 0.05, 900, 7500, 24, 0.022, 0.4, 1.0), 0, 0.5), (dicht(r, 0.12, 420, 9000, 46, 0.05, 0.6, 1.5), 0.045, 1.0), (dreun(r, 0.05, 120, 480, 0.018), 0.045, 0.7), (dicht(r, 0.1, 700, 9000, 34, 0.035, 0.5, 1.2), 0.125, 0.75), (veer(0.1, 1900, 0.04, 40), 0.05, 0.05)); t = 0.4
    for i in range(15): leg(x, dicht(r, 0.04, 900, 7500, 18, 0.016, 0.4, 1.0), t, r.uniform(0.22, 0.4)); t += r.uniform(0.02, 0.029)
    leg(x, ruisglij(0.38, r, glij(0.38, 1500, 2700), 0.5) * bol(0.38, 0.2, 0.15), 0.4, 0.4); leg(x, dicht(r, 0.09, 500, 6000, 28, 0.045), t + 0.02, 0.5); return kamertje(x, 0.2, 0.25)
@k("flits", "ding", "de flitslamp: poef, en het gloeit na")
def _(r): return rij(0.75, (ruis(0.3, r, 250, 4200, -2) * omhul(0.3, 0.003, 0.24), 0, 1.2), (toon(glij(0.14, 210, 85), (1, 0.3)) * omhul(0.14, 0.003), 0, 0.9), (reson(knetter(0.5, r, lijn(0.5, 140, 5)), [(1900, 1, 0.01), (3100, 0.6, 0.008)]) * 3, 0.14, 0.35))
@k("krant_open", "zacht", "iemand slaat een krant open")
def _(r):
    x = np.zeros(n_(0.95))
    for t0, s in ((0, 0.7), (0.3, 1.0)): d = 0.34; leg(x, papier_(d, r, lijn(d, 60, 700, 160), 800, 5200, 0.5) * bol(d, 0.35, 0.4), t0, s); leg(x, ruis(0.16, r, 150, 1100, -3) * bol(0.16, 0.3, 0.6), t0 + 0.13, 0.9 * s)
    return x
MATEN = (1.3, 0.95, 1.12, 0.82)
ZADEN = ('fluister_0', 'zacht_0', 'zacht_3', 'fluister_3')
def een_fluister(r): m = MATEN[int(r.integers(0, 4))] * r.uniform(0.96, 1.04); return kamertje(fluister_(r, int(r.integers(4, 7)), m, 4.9, bool(r.integers(0, 2))), 0.12, 0.25)
@k("fluister", "zacht", "iemand fluistert, zonder woorden", keer=4)
def _(r):
    """Toevallige lettergrepen kunnen toevallig een woord worden. Daarom luisterde Whisper mee, in het Nederlands en het Engels: bij deze vier zaadjes hoort hij niets, bij twee eerdere hoorde hij een zin."""
    welke = next(j for j in range(4) if toeval('fluister_%d' % j).bit_generator.state == r.bit_generator.state); return een_fluister(toeval(ZADEN[welke]))
@k("gerucht", "zacht", "een gerucht gaat van oor naar oor, steeds een ander en steeds verder weg, tot iemand schrikt")
def _(r):
    x = np.zeros(n_(5.2)); t = 0.0
    for i, (m, n) in enumerate(((1.0, 4), (1.34, 4), (0.84, 3), (1.18, 4), (1.42, 3))): y = fluister_(r, n, m, 5.2 + 0.3 * i, i == 4); leg(x, verweg(y, 0.03 + 0.11 * i, 0.9), t, 1.0); t += len(y) / HZ - 0.04
    d = 0.3; leg(x, verweg(ruisglij(d, r, glij(d, 900, 2100), 0.5) * bol(d, 0.75, 0.15), 0.5), t + 0.12, 0.9); return x
