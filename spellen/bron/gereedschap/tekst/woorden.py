# SPDX-License-Identifier: GPL-3.0-or-later
# Maakt verhaal/woorden.json: wat elk woord in een kop doet.
import json, sys
W = {}
def zet(s, rij, **vast):
    for w in rij:
        if isinstance(w, tuple): W[w[0]] = {"s": s, **vast, **w[1]}
        else: W[w] = {"s": s, **vast}
def zelfde(lemma, *woorden):
    for w in woorden: W[w] = {"is": lemma}
# ---- iets dat leeft, of misschien leeft: eng = hoe bang, nieuw = hoe nieuwsgierig
zet("wezen", [("beest", dict(eng=2.0, nieuw=2.0, het=1)), ("monster", dict(eng=2.6, nieuw=2.3, het=1)), ("zeemonster", dict(eng=2.8, nieuw=2.5, het=1)), ("dier", dict(eng=1.0, nieuw=1.5, het=1)),
    ("bult", dict(eng=1.1, nieuw=1.8)), ("schaduw", dict(eng=1.5, nieuw=1.8)), ("iets", dict(eng=1.5, nieuw=2.1, los=1)), ("staart", dict(eng=1.5, nieuw=1.9)), ("oog", dict(eng=1.7, nieuw=1.9, het=1)),
    ("bek", dict(eng=2.1, nieuw=1.8)), ("tand", dict(eng=2.0, nieuw=1.7)), ("slang", dict(eng=2.2, nieuw=2.0)), ("haai", dict(eng=2.4, nieuw=2.0)), ("walvis", dict(eng=1.0, nieuw=2.2)), ("spook", dict(eng=2.0, nieuw=2.0, het=1)), ("gevaar", dict(eng=2.3, nieuw=1.6, het=1))])
zelfde("beest", "beesten", "beestje"); zelfde("monster", "monsters", "monsterbeest", "monstertje"); zelfde("dier", "dieren"); zelfde("oog", "ogen"); zelfde("tand", "tanden"); zelfde("bult", "bulten"); zelfde("schaduw", "schaduwen")
# ---- wat het echt is
zet("hout", [("tak", {}), ("boomstam", {}), ("boom", {}), ("stam", {}), ("hout", dict(het=1)), ("stronk", {})], nieuw=0.3)
zelfde("tak", "takken", "takje"); zelfde("boomstam", "boomstammen"); zelfde("boom", "bomen")
# ---- wie
zet("wie", ["meeuw", "reiger", "otter", "zeehond", "bakker", "burgemeester", "kapitein", "havenmeester", "schildpad", "das", "haas", "geit", "eend", "bever", "vos", "aanhaal", "kok", "visser", "schipper"], nieuw=0.5, eigen=1)
zet("wie", ["enzo"], nieuw=0.5, eigen=1, los=1)
zet("wie", [("iedereen", dict(los=1)), ("stad", dict(groep=1)), ("gast", {}), ("gasten", dict(veel=1)), ("mensen", dict(veel=1)), ("buurman", {}), ("kind", dict(het=1)), ("fotograaf", dict(is2="meeuw")), ("woordvoerder", dict(is2="reiger")), ("pontbaas", dict(is2="otter")), ("monding", dict(groep=1, los=1, eigen=1))], nieuw=0.5)
zelfde("fotograaf", "fotografen")
# ---- plekken en dingen
zet("plek", ["gracht", "haven", "brug", "kade", "pont", "overkant", "snackbar", "zee", "woonboot", "boot", "steiger", "kelder", "zolder", "straat", "redactie"], nieuw=0.3)
zet("plek", [("hotel", dict(het=1)), ("water", dict(het=1)), ("luik", dict(het=1)), ("dek", dict(het=1))], nieuw=0.3)
zelfde("boot", "boten", "bootje", "bootjes"); zelfde("hotel", "hotels"); zelfde("brug", "bruggen")
zet("ding", ["foto", "krant", "emmer", "camera", "voorpagina", "kamer", "sleutel", "koffer", "vlag", "hoed", "lamp", "storm", "saus", "kruimel", "munt", "trui", "sok", "fles", "jas", "deur", "verrekijker", "kop"], nieuw=0.4)
zet("ding", [("touw", dict(het=1)), ("bed", dict(het=1)), ("geld", dict(het=1)), ("weer", dict(het=1)), ("bord", dict(het=1)), ("nieuws", dict(het=1, nieuw=1.0)), ("geheim", dict(het=1, nieuw=1.8)), ("ding", dict(het=1, eng=0.8, nieuw=1.6))], nieuw=0.4)
zelfde("foto", "foto's"); zelfde("krant", "kranten"); zelfde("kamer", "kamers"); zelfde("sleutel", "sleutels"); zelfde("koffer", "koffers"); zelfde("munt", "munten"); zelfde("kruimel", "kruimels"); zelfde("vlag", "vlaggen"); zelfde("hoed", "hoeden"); zelfde("verrekijker", "verrekijkers")
zet("eten", [("brood", dict(het=1)), "friet", ("broodje", dict(het=1)), "koffie", ("koekje", dict(het=1)), "vis", "soep", "monsterfriet", "taart", "kaas"], nieuw=0.5)
zelfde("broodje", "broodjes"); zelfde("koekje", "koekjes"); zelfde("vis", "vissen")
# ---- wat er gebeurt (eng telt op bij wie het doet)
zet("doe", [("eet", dict(eng=1.2, pakt=1)), ("bijt", dict(eng=1.3, pakt=1)), ("slikt", dict(eng=1.3, pakt=1)), ("grijpt", dict(eng=1.2, pakt=1)), ("pakt", dict(eng=0.8, pakt=1)), ("jaagt", dict(eng=1.0)), ("gromt", dict(eng=0.7)), ("loert", dict(eng=0.8)), ("schiet", dict(pakt=1)),
    ("redt", dict(eng=-1.0, nieuw=0.8)), ("slaapt", dict(eng=-0.9, lief=1)), ("zwemt", dict(eng=0.2)), ("drijft", dict(eng=-0.2)), ("ligt", dict(eng=-0.1)), ("zit", dict(eng=0.0)), ("woont", dict(eng=0.3, nieuw=0.4)), ("zoekt", dict(nieuw=0.4)), ("vindt", dict(nieuw=0.4)), ("maakt", {}), ("staat", {}), ("komt", dict(eng=0.6, nieuw=0.4)), ("gaat", {}),
    ("vaart", {}), ("kijkt", dict(eng=0.3)), ("keek", dict(eng=0.3)), ("bewoog", dict(eng=0.6, nieuw=0.4)), ("beweegt", dict(eng=0.6, nieuw=0.4)), ("rent", dict(eng=0.4)), ("verkoopt", {}), ("koopt", {}), ("heeft", {}), ("is", dict(hulp=1)), ("was", dict(hulp=1, oud=1)), ("zijn", dict(hulp=1)), ("wordt", dict(hulp=1)), ("blijft", {}), ("bleef", dict(oud=1)),
    ("klaagt", {}), ("huilt", {}), ("lacht", dict(eng=-0.4)), ("zingt", dict(eng=-0.6)), ("danst", dict(eng=-0.6)), ("trekt", {}), ("haalt", {}), ("bijgesneden", dict(nieuw=0.6)), ("losgeraakt", dict(nieuw=0.3)), ("gevonden", dict(nieuw=0.6)), ("gevangen", dict(eng=-1.0, nieuw=1.2)), ("verdwenen", dict(eng=0.8, nieuw=1.0)), ("gestolen", dict(eng=0.6, nieuw=1.0)), ("ontsnapt", dict(eng=1.0, nieuw=1.0)), ("opgegeten", dict(eng=1.3, nieuw=0.8)), ("gevallen", dict(nieuw=0.8)), ("weet", dict(weet=1)), ("zwijgt", {}), ("liegt", dict(liegt=1, nieuw=0.8)), ("bedrogen", dict(liegt=1, nieuw=0.8))])
zelfde("eet", "eten", "at", "vreet"); zelfde("schiet", "schieten", "schoot"); zelfde("slaapt", "slapen", "sliep"); zelfde("vaart", "varen", "voer"); zelfde("zwemt", "zwemmen", "zwom"); zelfde("bijt", "bijten", "beet"); zelfde("komt", "komen", "kwam"); zelfde("staat", "staan", "stond"); zelfde("maakt", "maken", "maakte", "gemaakt"); zelfde("rent", "rennen"); zelfde("drijft", "drijven", "dreef"); zelfde("ligt", "liggen", "lag"); zelfde("zoekt", "zoeken"); zelfde("vindt", "vinden", "vond"); zelfde("heeft", "hebben", "had"); zelfde("haalt", "halen", "haalde"); zelfde("weet", "weten", "wist"); zelfde("trekt", "trekken"); zelfde("verkoopt", "verkopen"); zelfde("klaagt", "klagen", "klaagde"); zelfde("pakt", "pakken"); zelfde("liegt", "liegen", "loog"); zelfde("gaat", "gaan", "ging"); zelfde("woont", "wonen")
# wie het zag of zei: dan staat er bij waar het vandaan komt
zet("bron", [("zegt", dict(geloof=0.72)), ("zei", dict(geloof=0.72)), ("zag", dict(geloof=0.85)), ("ziet", dict(geloof=0.85)), ("gezien", dict(geloof=0.9)), ("hoorde", dict(geloof=0.7)), ("gezegd", dict(geloof=0.75)), ("volgens", dict(geloof=0.7, vz=1)), ("denkt", dict(geloof=0.5)), ("dacht", dict(geloof=0.3)), ("gelooft", dict(geloof=0.5)), ("lijkt", dict(geloof=0.45)), ("leek", dict(geloof=0.3)), ("roept", dict(geloof=0.75)), ("beweert", dict(geloof=0.5))])
zelfde("zegt", "zeggen"); zelfde("ziet", "zien"); zelfde("hoorde", "hoort", "gehoord"); zelfde("lijkt", "lijken")
# ---- twijfel en nee
zet("twijfel", [("misschien", dict(geloof=0.55, nieuw=0.7)), ("bijna", dict(geloof=0.38, nieuw=0.6)), ("soms", dict(geloof=0.7)), ("zogenaamd", dict(geloof=0.25, steek=1)), ("echt", dict(geloof=1.15)), ("zeker", dict(geloof=1.15)), ("vast", dict(geloof=0.9)), ("waarschijnlijk", dict(geloof=0.75)), ("wel", dict(geloof=1.05)), ("toch", dict(geloof=1.05, nieuw=0.3))])
zelfde("zogenaamd", "zogenaamde"); zelfde("echt", "echte")
zet("nee", [("geen", dict(hoe="geen")), ("niet", dict(hoe="niet")), ("nooit", dict(hoe="niet")), ("zonder", dict(hoe="geen")), ("niemand", dict(hoe="niemand")), ("niets", dict(hoe="niets")), ("niks", dict(hoe="niets"))])
# ---- hoe het is
zet("hoe", [("groot", dict(keer=1.25)), ("reusachtig", dict(keer=1.45)), ("enorm", dict(keer=1.45)), ("klein", dict(keer=0.65)), ("donker", dict(eng=0.4)), ("zwart", dict(eng=0.3)), ("eng", dict(eng=0.7)), ("gevaarlijk", dict(eng=1.0)), ("lief", dict(eng=-1.2, lief=1)), ("boos", dict(eng=0.7)), ("bang", dict(bang=1)), ("vaag", dict(geloof=0.7)), ("scherp", dict(geloof=1.1)), ("nat", {}), ("oud", {}), ("nieuw", dict(nieuw=0.4)), ("vrolijk", dict(eng=-0.6)), ("stil", dict(eng=0.2)), ("lek", {}), ("ziek", {}), ("rustig", dict(eng=-0.8)), ("los", dict(eng=0.3)), ("dood", dict(eng=0.4, nieuw=0.5)), ("vrij", {}), ("gratis", dict(nieuw=0.8)), ("lekker", {}), ("mal", {}), ("gek", dict(nieuw=0.4)), ("warm", {}), ("koud", {}), ("lang", {}), ("rood", {}), ("groen", {}), ("gouden", {}), ("mooi", {}), ("honger", dict(eng=0.9)), ("weg", dict(nieuw=0.7, weg=1)), ("dicht", dict(dicht=1)), ("open", dict(open=1)), ("vol", dict(nieuw=0.5)), ("leeg", {}), ("op", dict(op=1, vz=1)), ("waar", {}), ("gelukkig", dict(eng=-0.5)), ("moedig", dict(eng=-0.3))])
zelfde("groot", "grote", "groots", "groter"); zelfde("reusachtig", "reusachtige"); zelfde("enorm", "enorme"); zelfde("klein", "kleine", "kleiner"); zelfde("donker", "donkere"); zelfde("zwart", "zwarte"); zelfde("eng", "enge"); zelfde("gevaarlijk", "gevaarlijke"); zelfde("lief", "lieve"); zelfde("boos", "boze"); zelfde("vaag", "vage"); zelfde("oud", "oude"); zelfde("nieuw", "nieuwe"); zelfde("nat", "natte"); zelfde("ziek", "zieke"); zelfde("lek", "lekke"); zelfde("dood", "dode"); zelfde("vrolijk", "vrolijks", "vrolijke"); zelfde("mal", "malle"); zelfde("gek", "gekke"); zelfde("lang", "lange"); zelfde("rood", "rode"); zelfde("groen", "groene"); zelfde("leeg", "lege"); zelfde("bang", "bange"); zelfde("mooi", "mooie"); zelfde("scherp", "scherpe"); zelfde("rustig", "rustige")
# ---- waar, wanneer, en het kleine grut
zet("vz", ["in", "onder", "bij", "achter", "naast", "voor", "naar", "uit", "over", "van", "met", "door", "aan", "tot", "langs", "boven", "tegen", "om", "tussen"])
zet("tijd", ["vannacht", "morgen", "gisteren", "gisteravond", "vandaag", "vanochtend", "dinsdag", "woensdag", "donderdag", "vrijdag", "zaterdag", "zondag", "maandag", "nacht", "dag", "dagen", "avond", "ochtend", "altijd", "nu", "straks", "weer", "nog", "al", "uur", "week"])
zet("getal", ["een", "één", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht", "negen", "tien", "elf", "twaalf", "honderd", "duizend", "alle", "veel", "elke", "allemaal", "zeventien"])
W["een"] = {"s": "lid"}
zet("lid", ["de", "het", "die", "dit", "dat", "deze"])

# ---- woorden uit de stukken van de schrijver (verhalen/uitgeschreven/bron-1.md)
W["bult"] = {"s": "wezen", "eng": 0.8, "nieuw": 1.2}
W["iets"] = {"s": "wezen", "eng": 1.1, "nieuw": 1.8, "los": 1}
zet("wezen", [("krokodil", dict(eng=2.3, nieuw=2.0)), ("onderzeeër", dict(eng=1.4, nieuw=2.2))])
zet("wie", ["portier", "woordvoerder", "pontbaas"], nieuw=0.5)
zet("wie", ["mevrouw", ("bewoners", dict(veel=1)), ("naam", {})], nieuw=0.5)
W["eend"] = {"s": "wie", "nieuw": 0.5}
zelfde("eend", "eenden"); zelfde("gast", "gasten")
W["burgemeester"] = {"s": "wie", "nieuw": 0.6}
zet("plek", [("stadhuis", dict(het=1)), "luifel", "buurt", "krat", "viskrat", "mat"], nieuw=0.3)
zet("ding", ["fiets", "schoen", "plons", "verklaring", "raam", "rand", "post", "pers", "schaar", "reden", "sprake", "hoogte", "moment", "etiket", "stempel"], nieuw=0.5)
W["plons"]["nieuw"] = 1.1
W["raam"]["het"] = 1
W["licht"] = {"s": "ding", "het": 1, "nieuw": 0.4}
zelfde("fiets", "fietsen"); zelfde("schoen", "schoenen"); zelfde("raam", "ramen")
zet("hoe", ["bereikbaar", "spoedig", "gewoon", "uitstekend", "graag", "snel", "nieuws", "juist", "zelf", ("gevaarlijk", dict(eng=1.0))])
W["nieuws"] = {"s": "ding", "het": 1, "nieuw": 1.0}
W["stoer"] = {"s": "hoe"}
zet("doe", ["drukte", "drukt", "stoor", "schrijf", "schrijven", "blijven", "mag", "moet", "mocht", "mogelijk", "kan", "kon", "kun", "wil", "deelt", "mee", "gevraagd", "doorgaan", "vis", "zet", "ken", "aannemen", "weghalen", "doen", "doet", "verkoopt", "hoor"])
W["hoor"] = {"is": "hoorde"}; W["hoorden"] = {"is": "hoorde"}
W["hoorde"] = {"s": "bron", "geloof": 0.85}
W["vis"] = {"s": "eten", "nieuw": 0.5}
zelfde("donker", "donkers"); W["eén"] = {"s": "lid"}; W["u"] = {"s": "lid"}
W["weg"] = {"s": "hoe", "nieuw": 0.7, "weg": 1}

# ---- woorden uit hoofdstukje 2 tot en met 5
zet("doe", [("knipoogde", dict(eng=0.1, nieuw=0.7)), ("gekeken", dict(nieuw=0.4)), "vastleggen", "voeren", "verzocht", "weggestuurd", "nagekeken", "gevaren", "brengt", "brengen", "gezwaaid", "opgeschreven", "betalen", ("lekt", {}), "steunt", "geboekt", "ophalen", ("gehaald", {}), "vragen", "drukken", "houden", "bied", "koop", "lazen", "durft", "kennisgenomen", "houdt"])
zelfde("lekt", "lekken"); zelfde("kijkt", "kijken", "kijk"); zelfde("brengt", "brengen"); W["zette"] = {"is": "zet"}; W["zeg"] = {"is": "zegt"}
zet("wie", ["zoon", "weduwe", "wulp", "joris", "meester", ("kinderen", dict(veel=1)), ("publiek", dict(het=1)), ("bezoekers", dict(veel=1))], nieuw=0.5)
for n in ("wulp", "joris"): W[n]["eigen"] = 1
zet("plek", ["bezemkast", "school", "houtkade", "lift", ("huis", dict(het=1)), ("kraampje", dict(het=1)), "trommel", "paal", "scheepswerf"], nieuw=0.3)
zet("ding", ["monstersaus", "mayonaise", "belangstelling", "vraag", "korting", "golf", "uitslag", "uitsnede", "achterkant", "advertentie", ("toeval", dict(het=1)), "kaars", "spijker", "reparatie", "wind", "herfst", ("letters", {}), ("touwen", {}), ("vlaggetjes", {}), ("plaatsen", {}), ("knoesten", {}), "stukje"], nieuw=0.4)
W["golf"].update(eng=0.5); W["uitsnede"]["nieuw"] = 0.9
zet("eten", ["kapje", "krenten", "krentenbrood"], nieuw=0.4)
zelfde("brood", "broden"); zelfde("kraampje", "kraam"); zelfde("haai", "haaien"); zelfde("lek", "lekken"); zelfde("meeuw", "meeuwen")
zet("hoe", ["bijzonder", "welkom", "prachtig", "griezelig", "eindelijk", "vriendelijk", "bekend", "aanwezig", "goed", "wit", "bruin", "grotere", "samen"])
W["griezelig"]["eng"] = 0.5; W["eindelijk"]["nieuw"] = 0.5
# ---- verhaal 2: de broers (kern/stad2.gd rekent zelf; hier staat alleen wat voor soort woord het is)
zet("wie", ["huib", "siem"], nieuw=0.8, eigen=1)
zet("wie", ["men", "broer", ("broers", dict(veel=1)), ("zonen", dict(veel=1)), ("eigenaars", dict(veel=1)), ("handen", dict(veel=1))], nieuw=0.5)
zet("plek", ["kachel", "muur", "tafel", ("licht", dict(het=1))], nieuw=0.2)
W["licht"] = {"s": "ding", "het": 1, "nieuw": 0.4}
zet("ding", ["roeiboot", "knoop", "ruzie", "schuld", "dagboek", "bladzijde", "lint", "briefje", "briefjes", "brieven", "regel", "kwestie", "schild", "lampolie", "melk", "ontbijt", "kolen", "gesprekken", "tram", "rit", "reis", "terugreis", "kaartje", "sterren", "regen", "poging", "boeken", "drift", "tellen", "schrikkeldagen", "verhalen"], nieuw=0.5)
zelfde("knoop", "knopen"); zelfde("roeiboot", "roeiboten")
zet("tijd", ["dinsdagnacht", "zondagavond", "maandagavond", "nachten", "jaar", "keer", "vroeger", "ooit"])
zet("getal", ["21", "600", "50", "18", "262", "41", "23.50", "vijftig", "eerste", "tweede", "derde", "vierde", "laatste", "één", "nul"])
zet("hoe", ["kletsnat", "helder", "klam", "koppig", "kort", "trots", "droog", "stevig", "heel", "genoeg", "zeldzaam", "allebei"])
zelfde("stevig", "stevige"); zelfde("kort", "korte")
zet("doe", ["gewacht", "gestaan", "vastgelegd", "geschreven", "gedrukt", "gebeurd", "wijzen", "kijken", "begint", "ruikt", "druipt", "gekomen", "bewaar", "losgeslagen", "gedreven", "teruggevonden", "gelegd", "stoort", "goedmaken", "losgemaakt", "gezegd", "legt", "uitgestapt", "gewed"])
json.dump({"uitleg": "Wat elk woord doet in een kop (kern/stad.gd rekent ermee). s = soort; eng en nieuw = hoe bang en hoe nieuwsgierig de stad ervan wordt; het = het lidwoord is het; is = zelfde als. Een woord dat hier niet staat telt niet mee, en staat in de proef (tests/stad.gd).", "woorden": W}, open(sys.argv[1], "w"), ensure_ascii=False, indent=0)
print(len(W), "woorden")
