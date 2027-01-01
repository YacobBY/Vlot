# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stad2
extends RefCounted
## De stad in verhaal 2, Twaalf uur op de brug. Ook hier gelooft iedereen wat er in de krant staat, alleen gaat het nu over twee broers, en die lezen hem zelf ook: Huib links in het rode huis,
## Siem rechts in het blauwe. Stad.lees() geeft hier vanzelf door als Stad.verhaal 2 is; de uitslag heeft dezelfde velden als die van verhaal 1, en daarbij:
##   u["verhaal"] = 2
##   u["voor"]  u["tegen"]      wie er blij mee is, en wie niet: lijstjes van "huib" en "siem"
##   u["onderwerp"]             boot weer sterren tram wachten ruzie moeder briefje jas brug men gezien, of ""
##   u["soort2"]                vraag aanhaling lang onaf onzin leeg zonder_kop foto woord, of "" (een gewone kop)
## toneel(u, hoofdstuk) zegt wat er de volgende ochtend op de brug te zien is (kern/brugochtend.gd); gevolg(u, hoofdstuk) wat er op het stukje krant in de vensterbank staat.

const OVER := {
	"jas": ["jas", "wollen", "ruikt", "schild"],
	"boot": ["boot", "roeiboot", "knoop", "knopen", "vastgelegd", "losgeslagen", "losgemaakt", "drift", "gedreven", "teruggevonden", "gelegd", "vast", "touw"],
	"briefje": ["briefje", "briefjes", "brief", "brieven", "poging", "regel", "goedmaken", "kort", "kwestie"],
	"tram": ["tram", "mondingse", "rit", "reis", "terugreis", "kaartje", "lijn", "uitgestapt", "23.50", "halte"],
	"sterren": ["sterren", "helder"],
	"weer": ["kletsnat", "nat", "droog", "klam", "regen", "wind", "oost", "druipt", "natte"],
	"moeder": ["zonen", "gesprekken", "melk", "lampolie", "kachel", "kolen", "ontbijt", "muur", "tafel", "brood", "aten", "eten"],
	"ruzie": ["ruzie", "schuld", "koppig", "wijzen", "trots", "erger"],
	"wachten": ["gewacht", "wacht", "gestaan", "stond", "tellen", "nacht", "nachten", "dinsdagnacht", "gekomen", "kom", "uur", "begint", "seconden"],
	"gezien": ["koffers", "koffer", "vlag", "vuurtoren", "hoed", "mast", "kinderen", "landde", "gooide", "stapte", "zeker", "gezien"],
	"brug": ["brug"],
	"men": ["men"]}
const TROEF := ["boot", "jas", "sterren", "tram", "briefje", "ruzie", "moeder", "weer", "gezien", "wachten", "brug", "men"]      ## staat er meer dan een ding in, dan telt het eerste uit deze rij
const SLECHT := ["koppig", "schuld", "liegt", "fout", "stoort", "erger"]
const NIEUWS := {"ruzie": 1.7, "briefje": 1.5, "boot": 1.3, "wachten": 1.1, "moeder": 1.0, "jas": 1.0, "brug": 1.0, "tram": 1.0, "gezien": 0.9, "sterren": 0.8, "men": 0.8, "weer": 0.7, "": 0.4}
const AF := ["de", "het", "een", "in", "van", "met", "naar", "voor", "bij", "achter", "onder", "en", "of", "om", "op", "tot", "die", "dat", "als", "wie", "zijn", "hun"]

static func _kaal(kop: Array) -> Array: return kop.filter(func(t: Variant) -> bool: return t is Dictionary).map(func(t: Dictionary) -> String: return Stad.kaal(t["w"])).filter(func(w: String) -> bool: return w != "")

## Zomaar een krant: gaat deze kop over de broers, of over het beest?
static func gaat_erover(kop: Array) -> bool:
	var w := _kaal(kop)
	if w.any(func(q: String) -> bool: return Stad.wat_is(q)["s"] in ["wezen", "hout"]): return false
	return w.any(func(q: String) -> bool: return q in ["huib", "siem", "broers", "broer", "men"]) or _onderwerp(w) in ["boot", "jas", "tram", "briefje", "ruzie", "moeder", "brug", "sterren"]

static func _onderwerp(w: Array) -> String:
	for o: String in TROEF: if w.any(func(q: String) -> bool: return q in OVER[o]): return o
	return ""

static func lees(kop: Array, rest := {}) -> Dictionary:
	var u := Stad.lees1(kop, rest)
	var d := Stad.ontleed(kop)
	var w := _kaal(kop)
	var zin := str(rest.get("zin", ""))
	u.merge({"verhaal": 2, "voor": [], "tegen": [], "onderwerp": _onderwerp(w), "soort2": "", "foto": str(rest.get("foto", "")), "bang": 0.0, "boos": 0.0, "wie_boos": "", "waarom": "", "dicht": [], "op": [], "grap": "", "kade": "", "zin": zin, "tafereel": "rustig", "woorden": w if not w.is_empty() else u["woorden"]}, true)
	if w.is_empty():
		u["soort2"] = "zonder_kop" if zin != "" else "foto" if u["foto"] != "" else "leeg" if kop.is_empty() else "onzin"
		if u["soort2"] == "zonder_kop": u["onderwerp"] = _onderwerp(_kaal(Stad.los(zin)))
		u["nieuws"] = 0.6 if u["soort2"] != "leeg" else 0.0
		u["verkocht"] = {"leeg": 0, "foto": 70, "zonder_kop": 44, "onzin": 31}[u["soort2"]]
		u["eerlijk"] = true
		return u
	var huib := "huib" in w
	var siem := "siem" in w
	var allebei := huib and siem or ["broers", "allebei", "zonen"].any(func(q: String) -> bool: return q in w)
	var nee: bool = str(d["nee"]) != "" or w.any(func(q: String) -> bool: return q in SLECHT)
	if allebei: u["tegen" if nee else "voor"] = ["huib", "siem"]
	elif huib: u.merge({"voor": [] if nee else ["huib"], "tegen": ["huib"] if nee else ["siem"]}, true)
	elif siem: u.merge({"voor": [] if nee else ["siem"], "tegen": ["siem"] if nee else ["huib"]}, true)
	elif u["onderwerp"] in ["boot", "ruzie"] and nee: u["tegen"] = ["huib", "siem"]
	if d["q"].size() > 0: u.merge({"soort2": "aanhaling", "tegen": ["huib", "siem"], "voor": []}, true)
	elif d["vraag"] > 0: u.merge({"soort2": "vraag", "voor": [], "tegen": []}, true)
	elif w.size() > 1 and w[-1] in AF: u["soort2"] = "onaf"
	elif w.size() == 1: u["soort2"] = "woord"
	elif u["onderwerp"] == "" and not (huib or siem or allebei): u["soort2"] = "onzin"
	elif w.size() > Stad.GOED_KORT + 2: u["soort2"] = "lang"
	var nieuw: float = NIEUWS[u["onderwerp"]] + (0.5 if huib or siem or allebei else 0.0) + (0.8 if d["vraag"] > 0 else 0.0)
	u["nieuws"] = clampf(nieuw * (1.25 if d["roep"] > 0 else 1.0) * (0.3 if u["soort2"] == "onzin" else 1.0), 0.0, 3.0)
	u["boos"] = 2.4 if u["soort2"] == "aanhaling" else 1.8 if u["tegen"].size() == 1 else 1.0 if not (u["tegen"] as Array).is_empty() else 0.0
	u["tafereel"] = "schouders" if u["soort2"] in ["onzin", "onaf"] else "beledigd" if u["boos"] >= 1.8 else "kijken" if u["nieuws"] >= Stad.KIJKEN else "rustig"      # hieraan zie je wat Enzo ervan vindt
	u["verkocht"] = int(round(19.0 + 95.0 * u["nieuws"] + 55.0 * u["boos"] + (150.0 if u["roep"] == 3 else 50.0 if u["roep"] == 2 else 0.0)))
	u["eerlijk"] = true
	if u["verkocht"] >= 250: u["op"] = ["krant"]
	return u

# ------------------------------------------------------------------ wat er op de brug te zien is

## r = de ramen, links en rechts: k krant, g gordijn dicht, d gewoon, l licht aan, o open.  v = wie er op de brug is.  b = wie er op de vensterbank zit, en wat hij zegt.  n = de briefjes, rood van Huib en
## blauw van Siem.  a = het is avond, u = de lantaarn is uit, boot = de roeiboot met de strik.
const TONEEL := {
	6: {"hij is niet gekomen": {"r": "kk", "v": "kijken", "b": ["meeuw", "meeuw_twee_ramen"]},
		"\"hij is niet gekomen\"": {"r": "gg", "v": "kijken", "b": ["meeuw", "meeuw_gordijnen"], "n": {"rood": "U schrijft op wat HIJ zegt. Ik zei het. H.", "blauw": "Men leest dat u hém gelooft. Men had op meer gehoopt. S."}},
		"vijftig jaar ruzie om boot": {"r": "dd", "v": "wijzen", "boot": 1, "b": ["eend", "eend_strik"]},
		"huib was er": {"r": "kg", "v": "lopen", "b": ["meeuw", "meeuw_een_raam"], "n": {"blauw": "Men zegt de krant op. S."}},
		"siem was er": {"r": "gk", "v": "lopen", "b": ["meeuw", "meeuw_een_raam"], "n": {"rood": "1 fout. De kop. H."}},
		"wie was op de brug?": {"r": "dd", "v": "dringen", "b": ["meeuw", "meeuw_brug_vol"]}, "ging het om een boot?": {"r": "dd", "v": "wachten"}, "men heeft ruzie gehad": {"r": "dg", "v": "uitleggen", "b": ["reiger", "reiger_broer"]},
		"21 600 tellen gewacht": {"r": "kd", "v": "tellen"}, "hij begint maar": {"r": "kk", "v": "wachten", "b": ["eend", "eend_brug"]}, "twee knopen": {"r": "dd", "v": "haven"}, "dan is het afgelopen": {"r": "dd", "v": "rij"},
		"huib heeft hem niet vastgelegd": {"r": "gd", "v": "lopen", "n": {"rood": "1 fout. Het woord niet. H."}, "touw": 1}, "wie was er niet?": {"r": "dd", "v": "wijzen", "b": ["reiger", "reiger_brug"]}, "ik kom": {"r": "ll", "v": "geen", "a": 1}},
	7: {"ze waren er allebei": {"r": "gg", "v": "wijzen", "b": ["meeuw", "meeuw_gordijnen"], "n": {"rood": "Dan had ik hem gezien. H.", "blauw": "Dan had men hem gezien. S."}},
		"twee zonen en nul gesprekken": {"r": "dd", "v": "uitleggen"}, "jas ruikt naar gracht": {"r": "kd", "v": "rij"}, "hij ruikt naar gracht": {"r": "dd", "v": "wijzen", "b": ["reiger", "reiger_ruikt"]}, "kletsnat!": {"r": "dd", "v": "paraplu"},
		"men kon de sterren tellen": {"r": "dl", "v": "omhoog", "a": 1, "u": 1, "b": ["meeuw", "meeuw_avond"]}, "laatste tram naar de brug": {"r": "dd", "v": "wachten"}, "er is geen terugreis": {"r": "dd", "v": "haven"}, "bewaar dit kaartje": {"r": "dd", "v": "lopen"},
		"koppig zijn ze allebei": {"r": "gg", "v": "kijken", "n": {"rood": "Ik ben niet koppig. Ik heb gelijk. H.", "blauw": "Men is niet koppig. Men heeft gelijk. S."}},
		"nat of droog?": {"r": "dd", "v": "uitleggen"}, "ik weet het zeker": {"r": "dd", "v": "wijzen"}, "siem was tenminste droog": {"r": "gk", "v": "lopen", "n": {"rood": "Uw krant was ook droog. Nu niet meer. H."}},
		"meeuw landde op het dak": {"r": "dd", "v": "wijzen", "b": ["meeuw", "meeuw_dak"]}, "zeehond had drie koffers": {"r": "dd", "v": "lopen"}},
	8: {"de een! dan de ander!": {"r": "gg", "v": "geen", "b": ["eend", "eend_brug"]}, "twee nachten op de brug": {"r": "kk", "v": "kijken", "b": ["meeuw", "meeuw_twee_ramen"]}, "regen tot zes uur": {"r": "dd", "v": "paraplu", "b": ["reiger", "reiger_brug"]},
		"roeiboot op drift": {"r": "dd", "v": "haven"}, "wie heeft de knoop gelegd?": {"r": "dd", "v": "wijzen"}, "twee broers wijzen naar elkaar": {"r": "dd", "v": "wijzen"}, "gaat mij niet aan": {"r": "dd", "v": "lopen"}, "huib nat! siem droog!": {"r": "gk", "v": "dringen", "b": ["meeuw", "meeuw_brug_vol"]},
		"sterren": {"r": "dd", "v": "een", "a": 1, "b": ["meeuw", "meeuw_avond"]}, "laatste tram dinsdag 2350 uur": {"r": "ll", "v": "wachten", "a": 1}, "afblijven met natte handen": {"r": "dd", "v": "lopen"}, "hij is nog heel": {"r": "dd", "v": "kijken"},
		"laatste tram naar de sterren": {"r": "dd", "v": "een", "a": 1}, "pontbaas heeft de knoop gelegd": {"r": "dd", "v": "otter"}, "walvis? zal wel": {"r": "dd", "v": "zeehond"}},
	9: {"ik wil het goedmaken": {"r": "kg", "v": "geen", "b": ["eend", "eend_brug"]}, "twaalf uur 's nachts": {"r": "gg", "v": "dringen", "a": 1}, "van dinsdag op woensdag": {"r": "dd", "v": "uitleggen"}, "zo is het mooi": {"r": "dg", "v": "lopen"},
		"te lang": {"r": "dd", "v": "lopen", "b": ["reiger", "reiger_korter"]}, "hij leest niet graag": {"r": "gd", "v": "lopen", "n": {"rood": "1 204 woorden. Alles gelezen. 4 kloppen niet. H."}}, "stoort niemand ons?": {"r": "gg", "v": "geen", "a": 1}, "de laatste tram is weg": {"r": "dd", "v": "een", "a": 1},
		"kom je naar de brug?": {"r": "gg", "v": "dringen", "b": ["meeuw", "meeuw_brug_vol"]}, "s": {"r": "dd", "v": "kijken", "b": ["reiger", "reiger_s"]}, "dinsdag! dinsdag!": {"r": "dd", "v": "uitleggen"}, "\"dan stoort niemand ons\"": {"r": "gg", "v": "wijzen"},
		"huib stoort ons": {"r": "gd", "v": "kijken", "n": {"rood": "WIE IS ONS? H."}}, "eerste poging": {"r": "dk", "v": "lopen"}},
	10: {"twee nachten en een briefje": {"r": "kk", "v": "uitleggen"}, "vijftig jaar om een briefje": {"r": "kg", "v": "geen", "n": {"blauw": "Men zegt de krant op. S."}}, "hij is gekomen": {"r": "kk", "v": "geen", "b": ["meeuw", "meeuw_twee_ramen"]}, "wat is er gebeurd?": {"r": "dd", "v": "kind"},
		"ik vraag het morgen": {"r": "dd", "v": "wachten"}, "twee verhalen": {"r": "kk", "v": "uitleggen"}, "ik heb het nooit gezegd": {"r": "dd", "v": "uitleggen"}, "hij lag goed vast": {"r": "kk", "v": "lopen"}, "gevraagd een roeiboot voor twee": {"r": "oo", "v": "haven", "boot": 1, "b": ["eend", "eend_strik"]},
		"maakt niet uit welk huis": {"r": "dd", "v": "een"}, "men legt hem zelf vast": {"r": "dk", "v": "haven", "boot": 1}, "welk huis? dinsdag of woensdag?": {"r": "dd", "v": "uitleggen"}, "ik was twaalf": {"r": "dd", "v": "kijken"},
		"roeiboot voor één": {"r": "gg", "v": "kijken", "n": {"rood": "Om de beurt, stond er. H.", "blauw": "Men deelt. S."}}}}

const ROOD := ["{aantal} woorden. 1 fout. H.", "Gelezen. Geteld. Niet goed. H.", "Ik was er. Zes uur. Zet dat erin. H.", "Uw krant heeft 4 hoeken. De rest klopt niet. H."]
const BLAUW := ["Men heeft het gelezen. Men had het liever niet gelezen. S.", "Men zegt de krant op. Men wil wel weten wat er morgen in staat. S.", "Men vraagt zich af of u het andere dagboek ook las. S.", "Men is niet boos. Men schrijft dit alleen even op. S."]

## De kop van de schrijver die hierbij hoort, of "". Een lidwoord meer of minder is dezelfde kop: "De jas ruikt naar de gracht".
static func zelfde(k: String, lijst: Dictionary) -> String:
	if k == "" or lijst.has(k): return k
	var los := _los(k)
	for q: String in lijst: if _los(q) == los: return q
	return ""
static func _los(k: String) -> String: return " ".join(PackedStringArray(Array(k.split(" ", false)).filter(func(w: String) -> bool: return not w in ["de", "het", "een", "die", "dat"])))

static func toneel(u: Dictionary, hoofdstuk: int) -> Dictionary:
	var k := Stad.sleutel(str(u["kop"]))
	var t: Dictionary = {}
	var i := absi(hash(k))
	for h: int in [hoofdstuk] + TONEEL.keys(): if t.is_empty():
		var z := zelfde(k, TONEEL.get(h, {}))
		if z != "": t = TONEEL[h][z].duplicate(true)
	if not t.is_empty():
		if not t.has("b"): t["b"] = _bezoek(t, i)
		return t
	var raam := func(wie: String) -> String: return "g" if wie in u["tegen"] else "k" if wie in u["voor"] else "d"
	t = {"r": raam.call("huib") + raam.call("siem"), "v": {"boot": "haven", "weer": "paraplu", "sterren": "omhoog", "tram": "wachten", "wachten": "tellen" if i % 2 == 0 else "wachten", "ruzie": "wijzen", "moeder": "uitleggen", "briefje": "kijken", "jas": "rij", "brug": "dringen", "gezien": "wijzen", "men": "uitleggen"}.get(u["onderwerp"], "lopen")}
	if u["onderwerp"] == "sterren": t.merge({"a": 1, "u": 1, "b": ["meeuw", "meeuw_avond"]})
	if u["onderwerp"] == "boot": t.merge({"boot": 1, "b": ["eend", "eend_strik"]})      # aan de brug ligt 's middags een roeiboot, met een strik
	match str(u["soort2"]):
		"vraag": t["v"] = "kijken" if i % 3 > 0 else "uitleggen"
		"leeg", "zonder_kop", "foto": t["v"] = "een" if u["soort2"] == "leeg" else "kijken"
		"onzin", "onaf", "woord": t["v"] = "lopen"
	if str(u["foto"]) == "nachten": t["r"] = "gg"                 # de dubbele tekening: dan gaan de gordijnen dicht
	if t["r"] == "kk": t["b"] = ["meeuw", "meeuw_twee_ramen"]
	elif t["r"] == "gg": t["b"] = ["meeuw", "meeuw_gordijnen"]
	elif t["r"] in ["kg", "gk"]: t["b"] = ["meeuw", "meeuw_een_raam"]
	elif not t.has("b"): t["b"] = _bezoek(t, i)
	var n := {}
	if "huib" in u["tegen"] and u["soort2"] != "vraag": n["rood"] = ROOD[i % ROOD.size()].replace("{aantal}", str((u["woorden"] as Array).size()))
	if "siem" in u["tegen"] and u["soort2"] != "vraag": n["blauw"] = BLAUW[i / 5 % BLAUW.size()]
	if not n.is_empty(): t["n"] = n
	return t

## Wie er op de vensterbank zit als er niets bijzonders te zeggen is.
static func _bezoek(t: Dictionary, i: int) -> Array:
	if t.has("a"): return ["meeuw", "meeuw_avond"]
	if t["v"] == "dringen": return ["meeuw", "meeuw_brug_vol"]
	return [["meeuw", "meeuw_mooi_niets"] if t["v"] in ["geen", "een", "lopen"] else ["reiger", "reiger_broer"], ["reiger", "reiger_brug"], ["eend", "eend_brug"], ["reiger", "reiger_broer"]][i % 4]

# ------------------------------------------------------------------ wat er die dag in de stad gebeurt, in woorden

const TEKST := {
	"voor_huib": ["Huib koopt er tien, en geeft er negen terug. Eén is genoeg, zegt hij. Aan de overkant van de brug gaat een gordijn dicht.", "Huib leest {kop}, en knikt. Siem leest hetzelfde, en vouwt de krant heel klein op.", "Achter het rode huis hangt je krant voor het raam. In het blauwe huis wordt niets opgehangen. Dat zie je ook van ver."],
	"voor_siem": ["Men is tevreden, laat men weten. Aan de andere kant van de brug blijft het de hele dag stil.", "Siem leest {kop} hardop, met het raam open. Het raam van Huib gaat dicht. Het past precies in de maat.", "Siem wil de krant ophangen, en doet het eerst niet: men wil niet opscheppen. Om tien uur hangt hij er toch."],
	"voor_beide": ["Allebei de broers lezen {kop}. Allebei vinden ze dat het over de ander gaat.", "Achter twee ramen hangt dezelfde krant. Ze hangen hem op dezelfde hoogte. Ze weten het niet van elkaar.", "Op de brug kijken mensen van het ene raam naar het andere, zoals bij tennis. Er gebeurt niets. Ze blijven staan."],
	"tegen_huib": ["Huib leest het twee keer, met een potlood erbij. De tweede keer is het nog steeds fout. Hij stuurt je krant terug.", "Het rode huis doet zijn gordijn dicht. Je kunt zien dat iemand erachter staat te tellen."],
	"tegen_siem": ["Siem leest het, en zegt een tijdje niets. Dan zegt hij dat men daar niets over zegt.", "Het blauwe huis doet zijn gordijn dicht. Heel langzaam, want men wil niet dat het boos lijkt."],
	"tegen_beide": ["Twee briefjes op de mat, een rood en een blauw. Er staat ongeveer hetzelfde in. Ze weten het niet van elkaar.", "Voor het eerst in jaren zijn de broers het eens: dit klopt niet. Ze horen het van de krantenjongen, allebei apart."],
	"vraag": ["De stad geeft antwoord voordat de broers het kunnen. Om tien uur zijn er {n} antwoorden. Aan de brug gaan twee gordijnen een klein stukje open.", "Het is een vraag, dus iedereen heeft een antwoord. Twee mensen weten het echt, en die zeggen niets.", "Op de markt vraagt iemand het aan de visboer. De visboer vraagt het aan de vis.", "Iedereen vraagt hem door. Tegen de avond komt hij terug, en dan is het een andere vraag.", "Huib leest de vraag, en schrijft het antwoord op. Siem leest hem, en schrijft het antwoord ook op. Ze doen het allebei in een la."],
	"aanhaling": ["Het staat tussen aanhalingstekens. Nu wil de stad weten wie het zei. Achter twee ramen denkt iemand: hij natuurlijk.", "Iemand heeft dit gezegd, staat er. Huib telt de tekens: twee. Siem vraagt zich af of men echt zo praat.", "De krant zegt het niet zelf, zegt de krant. Op de markt doet iedereen nu tekens in de lucht met zijn vingers. Reiger doet het met zijn poot, en valt bijna om.", "Tussen die tekens zit iemand, vindt de stad. Wie, dat staat er niet bij. Er zijn twee namen die het vaakst vallen."],
	"boot": ["Op de kade kijkt iedereen zijn touw na. Er worden {n} knopen gelegd waar er al een zat.", "Een man legt zijn roeiboot vast met twee knopen. Zijn buurman doet er drie. Tegen de avond kan niemand meer weg.", "Bij de haven wijzen drie mensen naar drie verschillende boten. Die was het, zeggen ze."],
	"weer": ["De stad leest het als het weerbericht. De was gaat naar binnen. Het blijft de hele dag droog.", "Iedereen houdt een hand uit het raam. Het is vijftig jaar te laat om het te voelen.", "Op de markt verkoopt iemand paraplu's, en ernaast verkoopt iemand zonnebrillen. Ze hebben allebei jouw krant gelezen."],
	"sterren": ["Die avond kijkt de halve stad omhoog. Eén lantaarn gaat uit, en dan nog een. Het is de eerste avond in jaren dat niemand naar de brug kijkt.", "Er worden {n} sterren geteld op de kade, en dan is er ruzie over één die beweegt. Het was de pont."],
	"tram": ["Bij de oude halte staat iemand met een koffer. Hij weet dat er geen tram komt. Hij wilde het alleen zeker weten.", "De stad zoekt in al zijn jaszakken naar oude kaartjes. Er worden er {n} gevonden, en een snoepje."],
	"wachten": ["Op de brug gaat iemand staan om te voelen hoe lang dat is. Na tien minuten gaat hij zitten.", "Langs de gracht zitten mensen te wachten, zonder te weten waarop. Ze hebben wel brood bij zich.", "De stad telt op zijn vingers mee. Dan zijn de vingers op."],
	"ruzie": ["Iedereen in Monding denkt vandaag aan iemand. Er beginnen {n} mensen aan een brief. Eén maakt hem af.", "Bij de bakker praten twee mensen ineens weer met elkaar. Ze weten niet meer waarom ze ermee gestopt waren."],
	"moeder": ["Aan de ontbijttafels van Monding is het even stil. Dan vraagt iemand: en hoe gaat het met jou?", "Iedereen leest het, en belt zijn moeder. Alle moeders zijn in gesprek."],
	"briefje": ["Iedereen leest vandaag zijn eigen briefjes na. De bakker schrijft er een dag bij. De kapper een uur.", "Op de deur van de kapper hangt een briefje: zo terug. Vandaag schrijft iemand eronder: welke zo?"],
	"jas": ["Voor de redactie vraagt iemand of hij even mag ruiken. Het mag. Hij knikt, en gaat weer.", "Een oude jas in de krant, dat wil de stad zien. In het hotel hangt Zeehond zijn eigen jas in de hal. Het is niet dezelfde."],
	"brug": ["De brug is vandaag vol. Iedereen loopt van de ene kant naar de andere, en weer terug. Zo ver is het dus, zegt iemand.", "Er staan zoveel mensen op de brug dat de broers hun eigen deur niet uit kunnen. Het komt ze goed uit."],
	"men": ["De halve stad zegt vandaag men. Men neemt een broodje. Men wil er mosterd op.", "Men praat erover, op de markt. Men weet niet precies wie men is."],
	"gezien": ["De stad was er ook bij, zegt de stad. Er zijn nu {n} verhalen over dezelfde pont.", "Op de kade speelt iemand het na, met een emmer als pont. Iemand anders speelt het ook na. Het is een ander stuk."],
	"onzin": ["{kop}. De stad leest het hardop, en dan nog eens met de klemtoon ergens anders. Achter twee ramen aan de brug wordt het ook geprobeerd.", "Vier mensen weten zeker wat je bedoelt. Huib heeft de woorden geteld. Siem heeft ze opgeborgen.", "Niemand snapt de kop, en toch is de krant op. Iemand vouwt er een hoed van. Die staat hem.", "Siem leest de kop twee keer. Men begrijpt hem niet, zegt hij, maar men voelt wel iets.", "{kop}. Op de markt wordt er een liedje van gemaakt. Het rijmt niet, en iedereen kent het.", "Huib vraagt aan de krantenjongen of hij de kop ook in cijfers heeft. Dat heeft hij niet."],
	"onaf": ["De kop is nog niet af, vindt de stad. Iedereen maakt hem zelf af. Er zijn nu {n} koppen.", "{kop}, staat er. Wat er daarna komt, staat er niet. Op de brug blijft iemand staan, voor als het nog komt.", "De zin houdt midden in de lucht op. De stad houdt zijn adem in. Dat duurt tot de lunch.", "Siem maakt de kop in stilte af. Huib ook. Ze kiezen hetzelfde woord, en ze weten het niet."],
	"woord": ["{kop}, staat er. Meer niet. De stad wacht tot de rest van de krant gebracht wordt.", "Eén woord. Huib heeft het nageteld.", "Eén woord, en de stad is er langer mee bezig dan met een heel verhaal.", "{kop}. Op de brug zegt iemand het tegen iemand anders. Die zegt het terug."],
	"lang": ["Een kop van {aantal} woorden. Huib heeft hem helemaal gelezen. De rest van de stad is bij het vijfde gestopt.", "Een kop van {aantal} woorden. Op de markt lezen twee mensen hem om en om voor. Halverwege krijgen ze ruzie over wie de komma doet."],
	"leeg": ["Er staat niets in de krant. Aan de brug gaat een gordijn open, en dan het andere. Ze kijken allebei of er iets staat. Er staat niets."],
	"zonder_kop": ["Er staat geen kop boven de krant. Huib leest ook de kleine letters: „{zin}”. Hij leest ze twee keer.", "De krant heeft geen kop. Siem bewaart hem toch. Men bewaart alles."],
	"foto": ["Er staat alleen een foto in de krant. De stad houdt hem dicht bij zijn neus, en dan ver weg. Het blijft dezelfde foto.", "Een foto zonder woorden. Aan de brug wordt hij twee keer uitgeknipt, aan elke kant een keer."]}
const TEKENING := "Onder de kop staat de dubbele tekening. De stad kijkt links, dan rechts, en dan weer links. Het wordt er stil van."

static func gevolg(u: Dictionary, hoofdstuk := 0, eerder: Array = []) -> String:
	var k := Stad.sleutel(str(u["kop"]))
	var G := Stad.gevolgen()
	if k != "": for h: String in [str(hoofdstuk), "6", "7", "8", "9", "10"]:
		var z := zelfde(k, G.get(h, {}))
		if z != "": return G[h][z]
	var rij: Array = []
	if str(u["soort2"]) in ["leeg", "zonder_kop", "foto", "aanhaling", "onaf", "onzin", "woord", "lang"]: rij += TEKST[u["soort2"]]
	if str(u["soort2"]) in ["", "vraag", "lang"]:
		var kant := ""
		for zijde: String in ["tegen", "voor"]:
			var wie: Array = u[zijde]
			if wie.size() == 2: kant = zijde + "_beide"
			elif wie.size() == 1 and (zijde == "voor" or (u["voor"] as Array).is_empty()): kant = zijde + "_" + str(wie[0])
		if u["soort2"] == "vraag": rij += TEKST["vraag"]
		if kant != "": rij += TEKST[kant]
	if str(u["onderwerp"]) != "" and not u["soort2"] in ["leeg", "foto"]: rij += TEKST[u["onderwerp"]]
	if rij.is_empty(): rij = TEKST["onzin"]
	var nieuw := rij.filter(func(t: String) -> bool: return not t in eerder)
	if nieuw.is_empty(): nieuw = rij.filter(func(t: String) -> bool: return eerder.is_empty() or t != eerder[-1])      # alles stond er al eens: dan in elk geval niet wat er gisteren stond
	if nieuw.is_empty(): nieuw = rij
	Stad.sjabloon = nieuw[0] if nieuw.size() < 3 else nieuw[absi(hash(k)) % mini(3, nieuw.size())]
	return (TEKENING + " " if str(u["foto"]) == "nachten" else "") + Stad._vul(Stad.sjabloon, u)
