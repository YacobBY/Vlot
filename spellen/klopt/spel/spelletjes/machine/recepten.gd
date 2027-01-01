# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bouwvellen van Bever, van makkelijk naar lastig. Een stap is [wat hij zegt, de kleine woordjes waar het om gaat, wat er dan moet staan].
## Wat er moet staan: ["plek", "op", "trechter"]   ["erin", [...]] (in welke volgorde is om het even)   ["volgorde", [...]]   ["wiel", 1]   ["lamp", "na"] = aan, maar pas toen alles erin zat   ["lamp", "uit"]
## Of het lukt hangt niet van die lijst af maar van wat eruit komt: de lijst is er om te wijzen naar de stap die nog anders kan.
const R := preload("res://spelletjes/machine/rekenaar.gd")

const ALLE := [
	{"id": "sokken", "naam": "De sokkenmachine", "plaat": "sok/rood/3", "klant": "reiger@ketting", "wens": "Ik heb een koude voet. Meer zeg ik niet.",
		"delen": ["trechter", "pijp"], "begin": {"in": "naalden"}, "dingen": ["rood", "geel", "blauw", "groen"], "lamp": false,
		"stappen": [
			["Zet de trechter op de kist.", [], [["plek", "op", "trechter"]]],
			["Zet de pijp aan de rechterkant.", ["rechterkant"], [["plek", "rechts", "pijp"]]],
			["Leg er alle bollen in, behalve de blauwe.", ["behalve"], [["erin", ["rood", "geel", "groen"]]]],
			["Draai het wiel een halve slag, maar niet naar links.", ["niet"], [["wiel", 1]]]],
		"dank": "Drie sokken? Ik heb er maar een nodig. Ik bedoel: geen."},
	{"id": "brood", "naam": "De broodjesmachine", "plaat": "deeg/1/3", "klant": "geit@cafe", "wens": "Ik heb trek. In drie broodjes, om precies te zijn.",
		"delen": ["pijp", "trechter"], "begin": {}, "dingen": ["deeg", "deeg", "deeg", "deeg", "deeg"], "lamp": true,
		"stappen": [
			["Zet de trechter op de kist, en de pijp rechts.", [], [["plek", "op", "trechter"], ["plek", "rechts", "pijp"]]],
			["Leg er een bol deeg in. En nog een. En nog een.", ["nog"], [["erin", ["deeg", "deeg", "deeg"]]]],
			["Doe pas daarna de lamp aan.", ["pas", "daarna"], [["lamp", "na"]]],
			["Draai het wiel een hele slag naar rechts.", ["hele"], [["wiel", 2]]]],
		"dank": "Hap. Hap. Hap. Was er ook taart?"},
	{"id": "koek", "naam": "De pannenkoekentoeter", "plaat": "lap/1/3", "klant": "meeuw", "wens": "Van mij! Wat het ook is, het is van mij!",
		"delen": ["toeter", "pers", "trechter"], "begin": {"in": "naalden"}, "dingen": ["deeg", "ei", "deeg", "ei", "deeg"], "lamp": true,
		"stappen": [
			["Haal eerst de breinaalden eruit. Zet daarna de pers erin.", ["eerst", "daarna"], [["plek", "in", "pers"]]],
			["De trechter komt op de kist en de toeter rechts. Niet andersom!", ["Niet", "andersom!"], [["plek", "op", "trechter"], ["plek", "rechts", "toeter"]]],
			["Leg er al het deeg in, maar geen ei.", ["al", "geen"], [["erin", ["deeg", "deeg", "deeg"]]]],
			["Zit het deeg erin? Dan pas mag de lamp aan.", ["Dan", "pas"], [["lamp", "na"]]],
			["Draai het wiel anderhalve slag naar rechts.", ["anderhalve"], [["wiel", 3]]]],
		"dank": "Mijn pannenkoek! En die ook! En die ook!"},
	{"id": "lied", "naam": "De liedjesmachine", "plaat": "noot/rood", "klant": "ekster", "wens": "(Een kist die liedjes kent. Dat geloof ik pas als ik het hoor.)",
		"delen": ["toeter"], "begin": {"op": "trechter"}, "dingen": ["geel", "paars", "rood", "groen", "rood"], "lamp": false,
		"stappen": [
			["Zet de toeter rechts aan de kist.", [], [["plek", "rechts", "toeter"]]],
			["Leg eerst een rode bol in de kist, en dan de gele.", ["eerst", "dan"], [["begin", ["rood", "geel"]]]],
			["Daarna komt de groene. Als laatste leg je er nog een rode in.", ["Daarna", "laatste", "nog"], [["volgorde", ["rood", "geel", "groen", "rood"]]]],
			["De paarse doet niet mee. Die is vals.", ["niet"], [["zonder", "paars"]]],
			["Draai het wiel een hele slag, en niet naar links.", ["niet"], [["wiel", 2]]]],
		"dank": "(Vader Jacob. Hij kent Vader Jacob. En ik stond erbij.)"},
	{"id": "kuiken", "naam": "De kuikenmachine", "plaat": "eitrui/1/3", "klant": "kip", "wens": "Ik heb vandaag vrij. Kan die kist het even doen?",
		"delen": ["pijp", "naalden", "trechter", "pijp"], "begin": {}, "dingen": ["ei", "deeg", "ei", "ei"], "lamp": true,
		"stappen": [
			["Zet de trechter op de kist, en aan elke kant een pijp.", ["elke"], [["plek", "op", "trechter"], ["plek", "links", "pijp"], ["plek", "rechts", "pijp"]]],
			["Zet de naalden erin, want buiten is het koud.", ["want"], [["plek", "in", "naalden"]]],
			["Leg er twee eieren in. Het derde ei slaapt nog.", ["twee"], [["erin", ["ei", "ei"]]]],
			["De lamp mag pas aan als de eieren in de kist liggen.", ["pas", "als"], [["lamp", "na"]]],
			["Draai het wiel een halve slag naar rechts.", ["halve"], [["wiel", 1]]]],
		"dank": "Met een trui aan! Dat kan ik nou nooit."},
	{"id": "regen", "naam": "De regenmachine", "plaat": "raam/regen", "klant": "reiger@ketting", "wens": "Het regent niet. En als het regent, kan ik daar niets aan doen.",
		"delen": ["pijp", "trechter"], "begin": {"op": "trechter", "in": "naalden"}, "dingen": ["paars", "blauw", "oranje", "groen"], "lamp": false, "weer": true,
		"stappen": [
			["Zet een trechter op de kist, tenzij er al een op staat.", ["tenzij", "al"], [["plek", "op", "trechter"]]],
			["Zet de pijp rechts.", [], [["plek", "rechts", "pijp"]]],
			["Leg alle bollen erin, tenzij ze slapen.", ["tenzij"], [["erin", ["paars", "oranje", "groen"]]]],
			["Kijk uit het raam. Draai een hele slag naar rechts, tenzij het regent. Dan draai je naar links.", ["tenzij", "Dan"], [["wiel", "weer"]]]],
		"dank": "Ik ontken deze sokken.", "dank_regen": "Gelukkig. Bij regen heeft Bever zelf koude voeten."},
	{"id": "alles", "naam": "De allesmachine", "plaat": "struif/1/3", "klant": "geit@cafe", "wens": "Doe mij maar alles. Met alles erop.",
		"delen": ["veer", "trechter", "pijp"], "begin": {"op": "toeter", "in": "pers", "lamp": true}, "dingen": ["deeg", "rood", "ei", "geel", "deeg", "ei"], "lamp": true,
		"stappen": [
			["Doe eerst de lamp uit. Hij moet koud beginnen.", ["eerst"], [["lamp", "ooit_uit"]]],
			["Zet de trechter links, zonder de toeter weg te halen.", ["zonder"], [["plek", "op", "toeter"], ["plek", "links", "trechter"]]],
			["Leg er alles in wat je kunt eten, behalve een van de eieren.", ["behalve"], [["erin", ["deeg", "deeg", "ei"]]]],
			["De lamp mag weer aan, maar niet voordat alles erin zit.", ["niet", "voordat"], [["lamp", "na"]]],
			["Draai het wiel twee hele slagen. Niet naar links!", ["twee", "Niet"], [["wiel", 4]]]],
		"dank": "Overal eten. Dit is de mooiste dag van de week."},
]
const WERKBANK := {"id": "leeg", "naam": "De lege werkbank", "plaat": "wiel#3", "klant": "geit@cafe", "wens": "Bouw maar wat. Ik lust alles.",
	"delen": ["trechter", "pijp", "toeter", "veer", "naalden", "pers"], "begin": {}, "dingen": ["rood", "geel", "groen", "paars", "blauw", "deeg", "ei"], "lamp": true, "vrij": true, "stappen": [], "dank": ""}

## De stand die Bever bedoelt: wat daar uitkomt is waar de machine voor is.
static func bedoeld(r: Dictionary, regent: bool) -> Dictionary:
	var s := R.leeg()
	for k: String in r["begin"]:
		if k == "lamp": s["lamp"] = r["begin"][k]
		else: s["plek"][k] = r["begin"][k]
	for st: Array in r["stappen"]:
		for e: Array in st[2]:
			match str(e[0]):
				"plek": s["plek"][e[1]] = e[2]
				"erin", "volgorde": s["erin"] = e[1].map(func(d: String) -> Dictionary: return {"ding": d, "lamp": false, "in": true})
				"lamp": s["lamp"] = e[1] == "na"
				"wiel": s["wiel"] = (-2 if regent else 2) if e[1] is String else e[1]
	return s

static func klopt(e: Array, s: Dictionary, regent: bool) -> bool:
	var in_: Array = s["erin"].map(func(q: Dictionary) -> String: return q["ding"])
	match str(e[0]):
		"plek": return s["plek"][e[1]] == e[2]
		"erin":
			var a := in_.duplicate()
			var b: Array = e[1].duplicate()
			a.sort()
			b.sort()
			return a == b
		"volgorde": return in_ == e[1]
		"begin": return in_.slice(0, e[1].size()) == e[1]
		"zonder": return not e[1] in in_
		"wiel": return s["wiel"] == ((-2 if regent else 2) if e[1] is String else e[1])
		"lamp":
			if e[1] == "ooit_uit": return not s["erin"].any(func(q: Dictionary) -> bool: return q["lamp"]) and (not s["lamp"] or not s["erin"].is_empty())
			return s["lamp"] and not s["erin"].is_empty() and not s["erin"].any(func(q: Dictionary) -> bool: return q["lamp"])
	return true

## De eerste stap die nog anders is dan op het vel; -1 = alles staat er.
static func waar_niet(r: Dictionary, s: Dictionary, regent: bool) -> int:
	for i in r["stappen"].size(): for e: Array in r["stappen"][i][2]: if not klopt(e, s, regent): return i
	return -1
