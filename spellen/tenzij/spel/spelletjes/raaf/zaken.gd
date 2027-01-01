# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Raaf zoekt echt: elke poging heeft eigenschappen, elk stukje van de regel raakt er een. Wat mag van de letter en niet van de bedoeling, dat doet hij.
##   Zaken.verbiedt(zaak, stroken, poging) -> "metaal"       welk stukje van de regel dit tegenhoudt; "" = het mag
##   Zaken.zoek(zaak, stroken, gehad, nu) -> {"poging": {...}, "weg": [pogingen die nu niet meer mogen]}       geen poging = de regel is dicht
##   Zaken.aanbod(...)  drie stroken om uit te kiezen        Zaken.zin(zaak, stroken)  de hele regel
## Een strook: soort "ook" verbiedt meer, "behalve" maakt een gat ("laat"), "maar" maakt zo'n gat weer dicht.
const ZAKEN := [
	{"id": "hoed", "basis": "Geen hoeden op de kade", "raakt": "hoed", "begin": ["Ik ben Bever, de sluiswachter. Al die hoeden waaien in mijn sluis!", "Ik hang er een bord bij. Helpt u mij met de woorden?"],
		"stroken": [
			{"id": "metaal", "t": "en ook niets van metaal"}, {"id": "eten", "t": "en ook niets wat je kunt eten"}, {"id": "dier", "t": "en ook geen dieren"},
			{"id": "stof", "t": "en ook niets van stof"}, {"id": "groeit", "t": "en ook niets wat groeit"}, {"id": "papier", "t": "en ook niets van papier"},
			{"id": "alshoed", "t": "en ook niets wat om een hoofd past"}, {"id": "boven", "t": "ook niet als het erboven zweeft"}, {"id": "op", "t": "en verder ook niets op een hoofd", "laat_pas": 4},
			{"id": "regen", "t": "behalve als het regent", "soort": "behalve"}, {"id": "wachter", "t": "behalve voor de sluiswachter", "soort": "behalve"},
			{"id": "gieter", "t": "en een gieter telt niet als regen", "soort": "maar", "bij": "regen"}, {"id": "briefje", "t": "en dat is Bever, en niemand anders", "soort": "maar", "bij": "wachter"}],
		"pogingen": [
			{"id": "emmer", "naam": "een emmer", "kop": "emmer", "eig": ["metaal", "alshoed", "op"], "z": "Een hoed? Welnee. Dit is een emmer die even uitrust."},
			{"id": "taart", "naam": "een taart", "kop": "taart", "eig": ["eten", "op"], "z": "Dit is geen hoed. Dit is taart, voor als ik honger krijg."},
			{"id": "vergiet", "naam": "een vergiet", "kop": "op_vergiet", "eig": ["metaal", "alshoed", "op"], "z": "Een vergiet. Mijn gedachten moeten even uitlekken."},
			{"id": "eend", "naam": "een eend", "kop": "op_eend", "eig": ["dier", "op"], "z": "Dit is geen hoed. Dit is een eend. Hij was moe."},
			{"id": "theemuts", "naam": "een theemuts", "kop": "op_theemuts", "eig": ["stof", "alshoed", "op"], "z": "Een muts is geen hoed. Vraagt u dat maar aan een theepot."},
			{"id": "kaas", "naam": "een stuk kaas", "kop": "kaas", "eig": ["eten", "op"], "z": "Kaas met gaten. Net als uw regel."},
			{"id": "bloempot", "naam": "een bloempot", "kop": "op_bloempot", "eig": ["groeit", "op"], "z": "Dit is een tuin. Hij is alleen nogal klein."},
			{"id": "kussen", "naam": "een kussen", "kop": "kussen", "eig": ["stof", "op"], "z": "Ik word zo moe van al die regels. Vandaar dit kussen."},
			{"id": "kroon", "naam": "een kroon", "kop": "op_kroon", "eig": ["metaal", "alshoed", "op"], "z": "Een kroon. U mag voortaan majesteit zeggen."},
			{"id": "brieven", "naam": "een stapel brieven", "kop": "brieven3", "eig": ["papier", "op"], "z": "Dit is post. Ik breng hem rond met mijn hoofd."},
			{"id": "kap", "naam": "een lampenkap", "kop": "op_kap", "eig": ["stof", "alshoed", "op"], "z": "Ik kreeg zojuist een idee. Daar hoort een lamp bij."},
			{"id": "schelp", "naam": "een schelp", "kop": "schelp", "eig": ["op"], "z": "Zo hoor ik de zee. En de zee is geen hoed."},
			{"id": "paraplu", "naam": "een paraplu", "boven": "paraplu", "eig": ["stof", "boven"], "z": "Hij staat niet op mijn hoofd. Hij hangt erboven."},
			{"id": "ballon", "naam": "een ballon", "boven": "ballon", "eig": ["boven"], "z": "Wat daar zweeft, zweeft helemaal uit zichzelf."},
			{"id": "regenhoed", "naam": "een hoge hoed", "kop": "op_hoed_hoog", "boven": "gieter", "eig": ["hoed", "op", "alshoed", "regen", "gieter"], "z": "Behalve als het regent, staat er. En het regent. Hier wel."},
			{"id": "wachthoed", "naam": "een hoge hoed", "kop": "op_hoed_kijker", "hand": "brief", "eig": ["hoed", "op", "alshoed", "wachter", "briefje"], "z": "Ik ben vandaag de sluiswachter. Het staat op dit briefje."}],
		"au": ["Ho! Die waait net zo goed in mijn sluis! Plakt u er een stukje regel bij?", "Hij heeft gelijk. Het staat er niet.", "Alweer iets in het water. Plakt u er iets bij?", "Zo raakt mijn sluis vol. Er zit nog een gat in het bord.", "Die vogel leest te goed. Wat nu?"]},
	{"id": "zwem", "basis": "Zwemmen in de sluis is verboden", "raakt": "zwemt", "soort": "water", "begin": ["Er ligt steeds iemand in mijn sluis. Dat is gevaarlijk.", "Helpt u mij met een bord? Dan is het afgelopen."],
		"stroken": [
			{"id": "drijft", "t": "en drijven ook"}, {"id": "bodem", "t": "en over de bodem lopen ook"}, {"id": "vaart", "t": "en erin varen ook"},
			{"id": "wast", "t": "en uzelf wassen ook"}, {"id": "ongeluk", "t": "ook als het per ongeluk gaat"}, {"id": "touw", "t": "ook als u aan een touw hangt"},
			{"id": "vist", "t": "en midden in het water vissen ook"}, {"id": "nat", "t": "en nat worden ook", "laat_pas": 3},
			{"id": "diploma", "t": "behalve met een diploma", "soort": "behalve"}, {"id": "warm", "t": "behalve als het erg warm is", "soort": "behalve"},
			{"id": "ander", "t": "en dat diploma moet van uzelf zijn", "soort": "maar", "bij": "diploma"}, {"id": "sjaal", "t": "en een sjaal maakt het niet warm", "soort": "maar", "bij": "warm"}],
		"pogingen": [
			{"id": "drijft", "naam": "drijven", "eig": ["drijft", "nat"], "z": "Ik zwem niet. Ik lig stil, en het water doet de rest."},
			{"id": "slee", "naam": "varen", "voet": "slee", "eig": ["vaart"], "z": "Dit is een slee. Kan ik er iets aan doen dat er geen sneeuw ligt?"},
			{"id": "bodem", "naam": "wandelen", "diep": 15, "eig": ["bodem", "nat"], "z": "Ik loop. Toevallig ligt de grond hier wat lager."},
			{"id": "wast", "naam": "wassen", "hand": "kwast", "eig": ["wast", "nat"], "z": "Ik zwem niet. Ik ga in bad. Dat is juist netjes."},
			{"id": "valt", "naam": "vallen", "eig": ["ongeluk", "nat"], "z": "Ik ben erin gevallen. Dat doe je niet, dat overkomt je."},
			{"id": "touw", "naam": "gered worden", "hand": "touw", "eig": ["touw", "nat"], "z": "Ik word gered. Kijk maar, hier is het touw."},
			{"id": "vist", "naam": "vissen", "hand": "hengel", "eig": ["vist", "nat"], "z": "Ik vis. Ik ga alleen graag dicht bij de vis staan."},
			{"id": "diploma", "naam": "zwemmen", "hand": "brief", "eig": ["zwemt", "nat", "diploma", "ander"], "z": "Behalve met een diploma. Dit is het diploma van Otter."},
			{"id": "warm", "naam": "zwemmen", "kop": "op_wolmuts", "hand": "sjaal", "eig": ["zwemt", "nat", "warm", "sjaal"], "z": "Ik heb het erg warm. Dat komt door deze muts en deze sjaal."}],
		"au": ["Kom daaruit! Straks gaat de sluis open! Plakt u er een stukje regel bij?", "Hij heeft gelijk. Het staat er niet.", "Er zit nog een gat in het bord. Plakt u er iets bij?", "Wat is hij nat. En wat is hij slim.", "Die vogel leest te goed. Wat nu?"]},
	{"id": "voer", "basis": "Het is verboden de eenden te voeren", "raakt": "voert", "soort": "eenden", "begin": ["De eenden worden te dik. Straks passen ze niet meer door de sluis.", "Zet u het even op een bord? Dan krijgen ze niets meer."],
		"stroken": [
			{"id": "valt", "t": "of iets te laten vallen"}, {"id": "gebak", "t": "of ze gebak te geven"}, {"id": "een", "t": "ook als het er maar één is"},
			{"id": "ruilt", "t": "of iets met ze te ruilen"}, {"id": "leent", "t": "of iets aan ze uit te lenen"}, {"id": "ander", "t": "ook als u op iemand anders mikt"},
			{"id": "legt", "t": "of iets voor uzelf neer te leggen"}, {"id": "brood", "t": "of brood bij u te hebben", "laat_pas": 3},
			{"id": "zielig", "t": "behalve als ze erg zielig kijken", "soort": "behalve"}, {"id": "dinsdag", "t": "behalve op dinsdag", "soort": "behalve"},
			{"id": "kijken", "t": "en zo kijken kunnen ze allemaal", "soort": "maar", "bij": "zielig"}, {"id": "kalender", "t": "en Raaf bepaalt niet welke dag het is", "soort": "maar", "bij": "dinsdag"}],
		"pogingen": [
			{"id": "valt", "naam": "iets laten vallen", "hand": "brood", "eig": ["valt", "brood"], "z": "Ik voer niemand. Ik ben alleen erg onhandig."},
			{"id": "gebak", "naam": "gebak", "hand": "taartpunt", "eig": ["gebak"], "z": "Dit is geen voer. Dit is gebak. Daar hoort een vorkje bij."},
			{"id": "een", "naam": "maar één eend", "hand": "brood", "eig": ["een", "brood"], "z": "Er staat: de eenden. Dit is er maar één."},
			{"id": "ruilt", "naam": "ruilen", "hand": "brood", "eig": ["ruilt", "brood"], "z": "Ik voer niet. Ik ruil. Een broodje voor een veer."},
			{"id": "leent", "naam": "uitlenen", "hand": "kaas", "eig": ["leent"], "z": "Ik leen het uit. Ze brengen het morgen terug."},
			{"id": "ander", "naam": "mikken", "hand": "koek", "eig": ["ander"], "z": "Ik gooi het naar u, Bever. U vangt alleen zo slecht."},
			{"id": "legt", "naam": "iets neerleggen", "hand": "appel", "eig": ["legt"], "z": "Die is voor mijzelf. Ik leg hem hier even neer."},
			{"id": "zielig", "naam": "voeren", "hand": "brood", "eig": ["voert", "brood", "zielig", "kijken"], "z": "Behalve als ze zielig kijken. Kijkt u die ogen eens."},
			{"id": "dinsdag", "naam": "voeren", "hand": "brood", "eig": ["voert", "brood", "dinsdag", "kalender"], "z": "Behalve op dinsdag. Dan is het nu dinsdag."}],
		"au": ["Kijk nou! Ze zijn alweer dikker! Plakt u er een stukje regel bij?", "Hij heeft gelijk. Het staat er niet.", "Er zit nog een gat in het bord. Plakt u er iets bij?", "Straks zinken ze nog.", "Die vogel leest te goed. Wat nu?"]},
]

static func _eig(p: Dictionary, e: String) -> bool: return e in p["eig"]
static func strook(zaak: Dictionary, id: String) -> Dictionary:
	for s: Dictionary in zaak["stroken"]: if s["id"] == id: return s
	return {}

static func verbiedt(zaak: Dictionary, stroken: Array, p: Dictionary) -> String:
	var gat := false
	for id: String in stroken:
		var s := strook(zaak, id)
		if s.get("soort", "ook") == "maar" and _eig(p, id): return id
		if s.get("soort", "ook") == "behalve" and _eig(p, id): gat = true
	if gat: return ""
	if _eig(p, zaak["raakt"]): return "basis"
	for id: String in stroken: if strook(zaak, id).get("soort", "ook") == "ook" and _eig(p, id): return id
	return ""

## Wat hij nu op heeft houdt hij op zolang het mag. Anders iets nieuws, en het liefst iets wat precies in het nieuwste gat past.
static func zoek(zaak: Dictionary, stroken: Array, gehad: Array, nu := "") -> Dictionary:
	var mag: Array = []
	var weg: Array = []
	for p: Dictionary in zaak["pogingen"]: if verbiedt(zaak, stroken, p) == "": mag.append(p)
	elif not p["id"] in gehad and not _eig(p, zaak["raakt"]): weg.append(p)
	for p: Dictionary in mag: if p["id"] == nu: return {"poging": p, "weg": [], "zelfde": true}
	var beste := {}
	var punten := -99.0
	for i in mag.size():
		var p: Dictionary = mag[i]
		var n := -i * 0.1 - (20.0 if p["id"] in gehad else 0.0)
		if not stroken.is_empty() and strook(zaak, stroken[-1]).get("soort", "ook") == "behalve" and _eig(p, stroken[-1]): n += 50.0
		if n > punten:
			punten = n
			beste = p
	return {"poging": beste, "weg": weg, "zelfde": false}

## Drie stroken: een die dit tegenhoudt, een die iets anders tegenhoudt, en een die er een gat bij maakt (of nog een die helpt).
static func aanbod(zaak: Dictionary, stroken: Array, p: Dictionary, toeval: RandomNumberGenerator) -> Array:
	var helpt: Array = []
	var niet: Array = []
	var gat: Array = []
	for s: Dictionary in zaak["stroken"]:
		if s["id"] in stroken or stroken.size() < int(s.get("laat_pas", 0)): continue
		match s.get("soort", "ook"):
			"maar": if s["bij"] in stroken: (helpt if _eig(p, s["id"]) else niet).append(s["id"])
			"behalve": gat.append(s["id"])
			_:
				if verbiedt(zaak, stroken + [s["id"]], p) != "": helpt.append(s["id"])
				elif zaak["pogingen"].any(func(q: Dictionary) -> bool: return _eig(q, s["id"]) and verbiedt(zaak, stroken, q) == ""): niet.append(s["id"])
	for l: Array in [helpt, niet, gat]:
		for i in l.size():
			var j := toeval.randi_range(i, l.size() - 1)
			var q: Variant = l[i]
			l[i] = l[j]
			l[j] = q
	var uit: Array = helpt.slice(0, 1) + niet.slice(0, 1)
	uit += gat.slice(0, 1) if stroken.size() >= 1 and stroken.size() < 6 else []
	for id: String in helpt.slice(1) + niet.slice(1): if uit.size() < 3: uit.append(id)
	for i in uit.size():
		var j := toeval.randi_range(i, uit.size() - 1)
		var q: Variant = uit[i]
		uit[i] = uit[j]
		uit[j] = q
	return uit

static func zin(zaak: Dictionary, stroken: Array) -> String:
	var s: String = zaak["basis"]
	for id: String in stroken: s += ", " + str(strook(zaak, id)["t"])
	return s + "."
