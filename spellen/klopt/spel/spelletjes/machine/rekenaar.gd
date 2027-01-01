# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De machine van Bever, uitgerekend. Er is geen lijst met fouten: wat je ook bouwt, hier staat wat er dan gebeurt.
##   stand  {"plek": {"op", "links", "rechts", "in"}, "wiel": halve slagen (+ is naar rechts), "lamp": bool, "erin": [{"ding", "lamp": brandde hij al?, "in": viel het in de kist?}]}
##   uit    {"komt": [{"vorm", "soort", "kop", "hitte", "kleur", "maat", "doel", "weg", "toon", "ding"}], "blijft": [...], "eraf": [...]}
## De wetten:
##   - zonder trechter (of toeter) bovenop valt er niets in de kist: het blijft op het deksel liggen, en schudt eraf
##   - naalden breien, de pers drukt plat, en zonder die twee komt alles eruit zoals het is
##   - de lamp bakt. Brandde hij al toen het erin ging, dan is het te lang: brood wordt kool, een ei wordt een hele kip
##   - hoe verder je aan het wiel draait, hoe groter. Niet draaien = het blijft erin. Naar links = het komt er van boven weer uit, op Bever
##   - een pijp legt alles netjes neer aan zijn kant, een toeter ook maar met lawaai, een veer schiet alles naar de overkant, een trechter sproeit
const KLEUREN: Array[String] = ["rood", "geel", "groen", "paars", "oranje"]
const TONEN := {"rood": 0, "geel": 2, "groen": 4, "paars": 6, "oranje": 7, "blauw": 9, "deeg": -5, "ei": 12}      ## rood, geel, groen, rood is Vader Jacob; paars is vals
const SLAG := {0: "", 1: "een halve slag", 2: "een hele slag", 3: "anderhalve slag", 4: "twee hele slagen"}
const GETAL: Array[String] = ["nul", "een", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht", "negen"]

static func leeg() -> Dictionary: return {"plek": {"op": "", "links": "", "rechts": "", "in": ""}, "wiel": 0, "lamp": false, "erin": []}

static func soort(ding: String) -> String: return "wol" if ding in KLEUREN else "vogel" if ding == "blauw" else ding

static func vorm(ding: String, kop: String, hitte: int) -> String:
	var i: int = ["", "naalden", "pers"].find(kop)
	match soort(ding):
		"wol": return ["bol", "sok", "mat"][i] + "/" + ding
		"vogel": return "vogel/" + ["bol", "trui", "plat"][i]
		"deeg": return ["deeg", "deegsok", "lap"][i] + "/%d" % hitte
	return ["ei", "eitrui", "struif"][i] + "/%d" % hitte

static func leeft(k: Dictionary) -> bool: return k["soort"] == "vogel" or k["soort"] == "ei" and k["hitte"] > 0 and k["kop"] != "pers"

static func reken(s: Dictionary) -> Dictionary:
	var p: Dictionary = s["plek"]
	var uit := {"komt": [], "blijft": [], "eraf": []}
	var kanten: Array = ["links", "rechts"].filter(func(k: String) -> bool: return p[k] != "")
	var n := 0
	for e: Dictionary in s["erin"]:
		var k := {"ding": e["ding"], "soort": soort(e["ding"]), "kop": "", "hitte": 0, "kleur": e["ding"], "maat": 2, "doel": "vloer", "weg": "val", "toon": 99}
		if not e["in"]:                                          # op het deksel, of op de veer
			k["vorm"] = vorm(k["ding"], "", 0) if k["soort"] != "vogel" else "vogel/bol"
			if p["op"] == "veer":
				k["weg"] = "veer"
				k["doel"] = "rechts" if uit["eraf"].size() % 2 == 0 else "links"
			uit["eraf"].append(k)
			continue
		k["kop"] = p["in"]
		k["hitte"] = 0 if not s["lamp"] else 2 if e["lamp"] else 1
		k["vorm"] = vorm(k["ding"], k["kop"], k["hitte"])
		k["maat"] = clampi(absi(int(s["wiel"])), 1, 4)
		if s["wiel"] == 0:
			uit["blijft"].append(k)
			continue
		if s["wiel"] < 0:
			k["weg"] = "boven"
			k["doel"] = "links"
			if p["op"] == "toeter": k["toon"] = _toon(k)
		elif not kanten.is_empty():
			var kant: String = kanten[n % kanten.size()]
			k["kant"] = kant
			k["weg"] = p[kant]
			k["doel"] = kant
			match str(p[kant]):
				"veer": k["doel"] = "links" if kant == "rechts" else "rechts"
				"toeter": k["toon"] = _toon(k)
				"trechter": k["doel"] = [kant, "vloer", "links" if kant == "rechts" else "rechts"][(n / kanten.size()) % 3]
		n += 1
		uit["komt"].append(k)
	return uit

static func _toon(k: Dictionary) -> int: return int(TONEN[k["ding"]]) + [0, 7, 0, -5, -12][k["maat"]]

## Komt er hetzelfde uit? Bij een toeter telt ook de volgorde: dat is het liedje.
static func gelijk(a: Dictionary, b: Dictionary) -> bool: return merk(a) == merk(b)
static func merk(u: Dictionary) -> Array:
	var r: Array = u["komt"].map(func(k: Dictionary) -> String: return "%s %d %d %s %s" % [k["vorm"], k["hitte"], k["maat"], k["doel"] if k["weg"] != "trechter" else "sproei", k["toon"]])
	if not u["komt"].any(func(k: Dictionary) -> bool: return k["toon"] != 99): r.sort()
	r.append("blijft %d eraf %d" % [u["blijft"].size(), u["eraf"].size()])
	return r

# ------------------------------------------------------------------ en hoe heet dat?

const NAMEN := {"bol": ["bol wol", "bollen wol"], "sok": ["sok", "sokken"], "mat": ["onderzetter", "onderzetters"], "deeg/0": ["bol deeg", "bollen deeg"], "deeg/1": ["broodje", "broodjes"], "deeg/2": ["zwart kooltje", "zwarte kooltjes"],
	"deegsok/0": ["sok van deeg", "sokken van deeg"], "deegsok/1": ["sok van brood", "sokken van brood"], "deegsok/2": ["zwarte sok van brood", "zwarte sokken van brood"],
	"lap/0": ["slappe lap deeg", "slappe lappen deeg"], "lap/1": ["pannenkoek", "pannenkoeken"], "lap/2": ["zwarte pannenkoek", "zwarte pannenkoeken"],
	"ei/0": ["ei", "eieren"], "ei/1": ["kuiken", "kuikens"], "ei/2": ["kip", "kippen"], "eitrui/0": ["ei met een trui aan", "eieren met een trui aan"], "eitrui/1": ["kuiken met een trui aan", "kuikens met een trui aan"], "eitrui/2": ["kip met een trui aan", "kippen met een trui aan"],
	"struif/0": ["geklutst ei", "geklutste eieren"], "struif/1": ["spiegelei", "spiegeleieren"], "struif/2": ["zwart spiegelei", "zwarte spiegeleieren"],
	"vogel/bol": ["boze blauwe vogel", "boze blauwe vogels"], "vogel/trui": ["blauwe vogel met een trui aan", "blauwe vogels met een trui aan"], "vogel/plat": ["blauwe vogel met plat haar", "blauwe vogels met plat haar"]}
const HET: Array[String] = ["deeg/1", "deeg/2", "ei/0", "ei/1", "eitrui/0", "eitrui/1", "struif/0", "struif/1", "struif/2"]      ## het broodje, de sok
const MAAT := {1: ["klein", "kleine"], 2: ["", ""], 3: ["groot", "grote"], 4: ["reuzengroot", "reuzengrote"]}

static func naam_van(k: Dictionary) -> String: return k["vorm"] if NAMEN.has(k["vorm"]) else str(k["vorm"]).get_slice("/", 0)

## "drie kleine sokken", "een groot broodje en twee grote spiegeleieren"
static func samen(rij: Array) -> String:
	var groep := {}
	for k: Dictionary in rij:
		var sleutel := "%s|%d|%d" % [naam_van(k), k["maat"], 1 if k["soort"] in ["wol", "vogel"] and k["hitte"] > 0 else 0]
		groep.get_or_add(sleutel, []).append(k)
	var stukken: Array[String] = []
	for g: Array in groep.values():
		var k: Dictionary = g[0]
		var n := g.size()
		var m: String = MAAT[k["maat"]][0 if n == 1 and naam_van(k) in HET else 1]
		var warm: String = "" if not (k["soort"] in ["wol", "vogel"] and k["hitte"] > 0) else ["", "warme", "gloeiend hete"][k["hitte"]]
		stukken.append(" ".join([GETAL[mini(n, 9)], m, warm, NAMEN[naam_van(k)][0 if n == 1 else 1]].filter(func(w: String) -> bool: return w != "")))
	return en(stukken)

static func en(w: Array) -> String:
	if w.size() < 2: return "" if w.is_empty() else str(w[0])
	return ", ".join(w.slice(0, -1)) + " en " + str(w[-1])

static func wiel_tekst(n: int) -> String: return "het wiel staat stil" if n == 0 else "%s naar %s" % [SLAG[absi(n)], "rechts" if n > 0 else "links"]

## Een naam voor wat je zelf bedacht: "de broodjeswerper", "de sokkentoeter". Uit wat eruit komt, en hoe.
static func machine_naam(u: Dictionary) -> String:
	if u["komt"].is_empty(): return "de bewaarkist" if not u["blijft"].is_empty() else "de schudkist" if not u["eraf"].is_empty() else "de lege kist"
	var k: Dictionary = u["komt"][0]
	var eerst: String = {"bol": "wollen", "sok": "sokken", "mat": "onderzetter", "deeg": "deeg", "deegsok": "broodsokken", "lap": "pannenkoeken", "ei": ["eier", "kuiken", "kippen"][k["hitte"]], "eitrui": ["eiertruien", "kuikentruien", "kippentruien"][k["hitte"]], "struif": "spiegeleier", "vogel": "vogel"}[str(k["vorm"]).get_slice("/", 0)]
	if k["soort"] == "deeg" and k["kop"] == "" and k["hitte"] == 1: eerst = "broodjes"
	return "de %s%s%s" % [["", "mini", "", "maxi", "reuzen"][k["maat"]], eerst, {"val": "dropper", "boven": "spuger", "pijp": "maker", "toeter": "toeter", "veer": "schieter", "trechter": "sproeier"}[k["weg"]]]
