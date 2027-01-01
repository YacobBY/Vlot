# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het rekenwerk van Het gerucht: een zin uit losse vakjes, en zes snavels die er elk op hun eigen manier iets aan veranderen. Alleen rekenen, geen beeld.
##   zin = {"wie": "otter", "doet": "vond", "tal": 3, "hoe": "kleine", "wat": "vis", "waar": "op de pont"}
##   Roddel.tekst(zin) -> "Otter vond drie kleine vissen op de pont."      Roddel.stuk(zin) -> [["wie", "Otter"], ["doet", "vond"], ...]
##   Roddel.verdraai("gans", zin, toeval) -> [nieuwe zin, welk vakje er veranderd is]

const WIE := {"otter": "Otter", "zeehond": "Zeehond", "bever": "Bever", "geit": "Geit", "wezel": "Wezel", "das": "Das", "olifant": "De burgemeester", "ezel": "Ezel", "vos": "Vos", "beer": "Beer", "haan": "Haan", "muis": "Muis", "mier": "Mier", "leeuw": "Leeuw"}
const DOET: Array[String] = ["vond", "verloor", "zoekt", "verstopt", "verkoopt", "at", "wast", "droomt van", "ruilt", "bewaakt", "schildert", "redde"]
const MAAT: Array[String] = ["piepkleine", "kleine", "gewone", "grote", "reusachtige"]
const HOE: Array[String] = ["piepkleine", "kleine", "gewone", "grote", "reusachtige", "natte", "gouden", "geheime", "boze", "kapotte", "gevaarlijke", "onzichtbare"]
const WAAR: Array[String] = ["op de pont", "in het hotel", "onder de brug", "op de markt", "in de gracht", "op het dak", "achter de snackbar", "in bed", "in zee", "op het stadhuis"]
## naam -> [meervoud, "de" of "het", soort, plaatje]
const WAT := {
	"kast": ["kasten", "de", "ding", "kast"], "piano": ["piano's", "de", "ding", "band_piano"], "koelkast": ["koelkasten", "de", "ding", "koelkast"], "bed": ["bedden", "het", "ding", "bed"], "stoel": ["stoelen", "de", "ding", "stoel"], "tafel": ["tafels", "de", "ding", "tafel"],
	"klok": ["klokken", "de", "ding", "staande_klok"], "spiegel": ["spiegels", "de", "ding", "staande_spiegel"], "schat": ["schatten", "de", "ding", "schatkist"], "bezem": ["bezems", "de", "ding", "bezem"], "boot": ["boten", "de", "ding", "roeiboot"], "ton": ["tonnen", "de", "ding", "ton"],
	"krat": ["kratten", "het", "ding", "krat"], "emmer": ["emmers", "de", "ding", "emmer"], "fiets": ["fietsen", "de", "ding", "fiets"], "bord": ["borden", "het", "ding", "leeg_bord"], "brief": ["brieven", "de", "ding", "brief"], "bril": ["brillen", "de", "ding", "bril"], "ballon": ["ballonnen", "de", "ding", "ballon_rood"],
	"bal": ["ballen", "de", "ding", "bal_blauw"], "hoed": ["hoeden", "de", "ding", "hoed"], "sjaal": ["sjaals", "de", "ding", "sjaal"], "trommel": ["trommels", "de", "ding", "band_trommel"], "bank": ["banken", "de", "ding", "tuinbank"], "vlag": ["vlaggen", "de", "ding", "vlag_rood"], "lamp": ["lampen", "de", "ding", "staande_lamp"],
	"kist": ["kisten", "de", "ding", "kist"], "kwast": ["kwasten", "de", "ding", "kwast"], "tent": ["tenten", "de", "ding", "tent"], "kussen": ["kussens", "het", "ding", "kussen"], "trap": ["trappen", "de", "ding", "trap"], "ladder": ["ladders", "de", "ding", "ladder"], "koffer": ["koffers", "de", "ding", "koffer_blauw"],
	"paraplu": ["paraplu's", "de", "ding", "paraplu_rood"], "broek": ["broeken", "de", "ding", "onderbroek"], "ring": ["ringen", "de", "ding", "ring"], "krant": ["kranten", "de", "ding", "krant"], "trompet": ["trompetten", "de", "ding", "trompet"], "sok": ["sokken", "de", "ding", "sok"], "bot": ["botten", "het", "ding", "bot"], "muur": ["muren", "de", "ding", "muur"],
	"zwemband": ["zwembanden", "de", "ding", "zwemband"], "boek": ["boeken", "het", "ding", "boekenstapel"], "stam": ["stammen", "de", "ding", "boomstam"], "kraam": ["kramen", "de", "ding", "sjaalkraam"],
	"vis": ["vissen", "de", "eten", "vis"], "taart": ["taarten", "de", "eten", "taart"], "brood": ["broden", "het", "eten", "brood"], "kaas": ["kazen", "de", "eten", "kaas"], "appel": ["appels", "de", "eten", "appel"], "wortel": ["wortels", "de", "eten", "wortel"], "koek": ["koeken", "de", "eten", "koek"], "ijsje": ["ijsjes", "het", "eten", "ijs"],
	"friet": ["frieten", "de", "eten", "friet"], "worst": ["worsten", "de", "eten", "worst"], "soep": ["soepen", "de", "eten", "soep"], "pan": ["pannen", "de", "eten", "pan"], "ui": ["uien", "de", "eten", "ui"], "honing": ["potten honing", "de", "eten", "honingpot"],
	"krokodil": ["krokodillen", "de", "eng", "krokodil_echt"], "krab": ["krabben", "de", "eng", "@krab"], "kikker": ["kikkers", "de", "dier", "@kikker"], "muis": ["muizen", "de", "dier", "@muis"], "haas": ["hazen", "de", "dier", "@haas"], "kat": ["katten", "de", "dier", "@poes"], "kip": ["kippen", "de", "dier", "@kip"], "monster": ["monsters", "het", "eng", "schaduwbeest"],
	"mier": ["mieren", "de", "dier", "@mier"], "kuiken": ["kuikens", "het", "dier", "@kuiken"], "schildpad": ["schildpadden", "de", "dier", "@schildpad"],
}
const TAL := {1: "een", 2: "twee", 3: "drie", 4: "vier", 5: "vijf", 6: "zes", 7: "zeven", 8: "acht", 9: "negen", 10: "tien", 12: "twaalf", 14: "veertien", 16: "zestien", 20: "twintig", 24: "vierentwintig", 30: "dertig", 40: "veertig", 50: "vijftig", 60: "zestig", 70: "zeventig", 80: "tachtig", 90: "negentig", 100: "honderd", 120: "honderdtwintig", 200: "tweehonderd", 300: "driehonderd", 400: "vierhonderd", 500: "vijfhonderd", 1000: "duizend", 2000: "tweeduizend"}
## Wie er op de lijn zit, en wat die altijd doet.
const SNAVELS := {
	"eend": ["Eend", "verstaat het verkeerd"], "meeuw": ["Meeuw", "maakt alles groter"], "gans": ["Gans", "maakt er eten van"], "haan": ["Haan", "het gaat altijd over hem"], "raaf": ["Raaf", "maakt het geheimzinnig"],
	"ekster": ["Ekster", "bij haar glimt alles"], "papegaai": ["Papegaai", "zegt alles dubbel"], "kip": ["Kip", "vindt alles gevaarlijk"], "uil": ["Uil", "weet altijd een andere plek"], "reiger": ["Reiger", "zegt het deftig"]}
const DEFTIG := {"vond": "stuitte op", "verloor": "is niet langer in het bezit van", "zoekt": "is op zoek naar", "verstopt": "houdt uit het zicht:", "verkoopt": "biedt te koop aan:", "at": "nuttigde", "wast": "reinigt", "droomt van": "denkt na over", "ruilt": "sluit een ruil met", "bewaakt": "houdt toezicht op", "schildert": "legt op doek vast:", "redde": "bracht in veiligheid:"}
const VAKKEN: Array[String] = ["wie", "doet", "tal", "hoe", "wat", "waar"]

static func getal(n: int) -> String: return TAL.get(n, str(n))

## Het dichtstbijzijnde getal waar een woord voor is.
static func rond(n: int) -> int:
	var beste := 1
	for k: int in TAL: if absi(k - n) < absi(beste - n): beste = k
	return beste

static func stuk(z: Dictionary) -> Array:
	var w: Array = WAT[z["wat"]]
	var een: bool = z["tal"] == 1
	var hoe: String = z["hoe"]
	if een and w[1] == "het" and hoe != "": hoe = kaal(hoe)
	var uit: Array = [["wie", WIE.get(z["wie"], "Iemand")], ["doet", DEFTIG.get(z["doet"], z["doet"]) if z.get("deftig", false) else z["doet"]], ["tal", getal(z["tal"])]]
	if hoe != "": uit.append(["hoe", hoe])
	uit.append(["wat", ("pot honing" if z["wat"] == "honing" else z["wat"]) if een else w[0]])
	uit.append(["waar", z["waar"]])
	return uit

static func tekst(z: Dictionary) -> String:
	var p := PackedStringArray()
	for q: Array in stuk(z): p.append(q[1])
	return " ".join(p) + "."

## "een grote kast", maar "een groot bed".
static func kaal(h: String) -> String: return {"grote": "groot", "boze": "boos", "natte": "nat", "gewone": "gewoon", "geheime": "geheim", "kapotte": "kapot", "gouden": "gouden", "kleine": "klein", "piepkleine": "piepklein", "reusachtige": "reusachtig", "gevaarlijke": "gevaarlijk", "onzichtbare": "onzichtbaar"}.get(h, h)

# ------------------------------------------------------------------ klinkt als

## Zoals je het hoort: "kaart" en "taart" schelen dan maar een klank.
static func klank(w: String) -> Array:
	var s := w.to_lower()
	for q: Array in [["sch", "S"], ["ng", "N"], ["ch", "g"], ["ij", "E"], ["ei", "E"], ["ui", "U"], ["ou", "O"], ["au", "O"], ["oe", "W"], ["eu", "Q"], ["ie", "I"], ["aa", "A"], ["ee", "3"], ["oo", "0"], ["uu", "Y"], ["ck", "k"], ["c", "k"], ["'", ""]]: s = s.replace(q[0], q[1])
	var uit: Array = []
	for i in s.length(): if i == 0 or s[i] != s[i - 1]: uit.append(s[i])
	if not uit.is_empty(): uit[-1] = {"d": "t", "b": "p"}.get(uit[-1], uit[-1])      # brood klinkt als broot
	return uit

const KLINKERS := "aeiouyEUOWQIA30Y"

static func afstand(a: Array, b: Array) -> float:
	var rij: Array = range(b.size() + 1).map(func(i: int) -> float: return float(i))
	for i in a.size():
		var nieuw: Array = [float(i + 1)]
		for j in b.size():
			var k := 0.0 if a[i] == b[j] else 1.5 if KLINKERS.contains(a[i]) != KLINKERS.contains(b[j]) else 1.15 if KLINKERS.contains(a[i]) else 0.85
			nieuw.append(minf(minf(float(rij[j + 1]) + 1.0, float(nieuw[j]) + 1.0), float(rij[j]) + k))
		rij = nieuw
	return rij[-1]

## Woorden die het meest op `woord` lijken, het meest gelijkende voorop. Rijmt het, dan telt dat extra.
static func lijkt_op(woord: String, uit: Array) -> Array:
	var a := klank(woord)
	var rij: Array = []
	for w: String in uit:
		if w == woord: continue
		var b := klank(w)
		var d := afstand(a, b) / maxf(a.size(), b.size())
		if a.size() > 1 and b.size() > 1 and a[-1] == b[-1]: d -= 0.10
		if a.size() > 2 and b.size() > 2 and a[-1] == b[-1] and a[-2] == b[-2]: d -= 0.22
		rij.append([d, w])
	rij.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0] if p[0] != q[0] else p[1] < q[1])
	return rij.map(func(q: Array) -> String: return q[1])

static func soort(s: String) -> Array: return WAT.keys().filter(func(w: String) -> bool: return WAT[w][2] == s)

# ------------------------------------------------------------------ wat elke snavel ermee doet

static func verdraai(wie: String, zin: Dictionary, r: RandomNumberGenerator) -> Array:
	var z := zin.duplicate()
	match wie:
		"eend":
			z["wat"] = lijkt_op(z["wat"], WAT.keys())[r.randi_range(0, 1)]
			return [z, "wat"]
		"meeuw":
			var i := MAAT.find(z["hoe"])
			if i >= 0 and i < MAAT.size() - 1 and r.randf() < 0.55:
				z["hoe"] = MAAT[mini(MAAT.size() - 1, i + 2)]
				return [z, "hoe"]
			z["tal"] = rond(int(z["tal"]) * 10) if int(z["tal"]) < 200 else 2000
			return [z, "tal"]
		"gans":
			var eten := lijkt_op(z["wat"], soort("eten"))
			z["wat"] = eten[0]
			return [z, "wat"]
		"haan":
			if z["wie"] == "haan":
				z["hoe"] = "gouden" if z["hoe"] != "gouden" else "reusachtige"
				return [z, "hoe"]
			z["wie"] = "haan"
			return [z, "wie"]
		"raaf":
			if z["hoe"] != "geheime" and r.randf() < 0.6:
				z["hoe"] = "geheime"
				return [z, "hoe"]
			z["doet"] = "verstopt" if z["doet"] != "verstopt" else "bewaakt"
			return [z, "doet"]
		"ekster":
			z["hoe"] = "gouden" if z["hoe"] != "gouden" else "reusachtige"
			return [z, "hoe"]
		"papegaai":
			z["tal"] = rond(int(z["tal"]) * 2)
			return [z, "tal"]
		"kip":
			z["hoe"] = "gevaarlijke" if z["hoe"] != "gevaarlijke" else "boze"
			return [z, "hoe"]
		"uil":
			var w := WAAR.filter(func(q: String) -> bool: return q != z["waar"])
			z["waar"] = w[r.randi() % w.size()]
			return [z, "waar"]
		"reiger":
			z["deftig"] = true
			return [z, "doet"]
	return [z, ""]

## Waar je uit kunt kiezen als je een woord verandert: iets wat erop lijkt, en iets wat er niets mee te maken heeft.
static func keuzes(vak: String, zin: Dictionary, r: RandomNumberGenerator) -> Array:
	var uit: Array = []
	match vak:
		"wat":
			uit = lijkt_op(zin["wat"], WAT.keys()).slice(0, 3)
			while uit.size() < 6:
				var w: String = WAT.keys()[r.randi() % WAT.size()]
				if not w in uit and w != zin["wat"]: uit.append(w)
		"wie", "doet", "hoe", "waar":
			var alles: Array = {"wie": WIE.keys(), "doet": Array(DOET), "hoe": Array(HOE), "waar": Array(WAAR)}[vak].duplicate()
			alles.erase(zin[vak])
			while uit.size() < 6: uit.append(alles.pop_at(r.randi() % alles.size()))
		"tal":
			uit = [1, 2, 7, 12, 100, 1000].filter(func(n: int) -> bool: return n != zin["tal"])
	return uit

## Hoe een keuze eruitziet in de zin.
static func woord(vak: String, wat: Variant, zin: Dictionary) -> String:
	var z := zin.duplicate()
	z[vak] = wat
	for q: Array in stuk(z): if q[0] == vak: return q[1]
	return str(wat)

static func begin(r: RandomNumberGenerator) -> Dictionary:
	var dingen := ["boot", "hoed", "bed", "kast", "bal", "vis", "krant", "fiets", "koffer", "ring", "taart", "emmer", "muis", "sok", "brief", "pan", "stoel", "broek", "kist", "bril"]
	return {"wie": ["otter", "zeehond", "bever", "geit", "wezel", "das", "olifant", "ezel", "vos", "beer", "muis"][r.randi() % 11], "doet": DOET[r.randi() % DOET.size()], "tal": r.randi_range(1, 3), "hoe": ["kleine", "gewone", "natte", "kapotte", "grote"][r.randi() % 5], "wat": dingen[r.randi() % dingen.size()], "waar": WAAR[r.randi() % WAAR.size()]}

# ------------------------------------------------------------------ wat de stad ermee doet

const DECOR := {"op de pont": {"plaat": "zeekant"}, "in zee": {"plaat": "zeekant"}, "in het hotel": {"plaat": "binnen"}, "in bed": {"plaat": "binnen"}, "onder de brug": {"plaat": "vaart"}, "in de gracht": {"plaat": "vaart"}, "op de markt": {"plaat": "breedmarkt", "x": 142, "y": 118}, "op het stadhuis": {"plaat": "breedmarkt", "x": 142, "y": 118},
	"op het dak": {"plaat": "breedmarkt", "x": 30, "y": 130}, "achter de snackbar": {"plaat": "breedkade", "x": 60, "y": 120}}
const GROOT := {"piepkleine": 0.5, "kleine": 0.75, "grote": 1.5, "reusachtige": 2.1}

## {"decor", "delen", "tekst"}: hoe de stad er morgen bij ligt.
static func stad(z: Dictionary) -> Dictionary:
	var w: Array = WAT[z["wat"]]
	var s: float = GROOT.get(z["hoe"], 1.0)
	var n := mini(int(z["tal"]), 5 if s > 1.6 else 9 if s > 1.2 else 15)
	var d: Array = []
	var r := RandomNumberGenerator.new()
	r.seed = hash(tekst(z))
	var nat: bool = z["waar"] in ["in zee", "in de gracht", "onder de brug"]
	var eten: bool = w[2] == "eten"
	var eng: bool = w[2] == "eng" or z["hoe"] in ["gevaarlijke", "boze"]
	var weg: bool = z["hoe"] == "onzichtbare"
	for i in n:
		var u := (i + 0.5) / n
		var p := Vector2(168 + (i * 37 % 80) - 40 if n > 1 else 168, 92 + (i * 23 % 60)) if n > 2 else Vector2(150 + i * 44, 118 + i * 14)
		if nat: p = Vector2(132 + (i * 41 % 104), 82 + (i * 17 % 34)) if z["waar"] == "in zee" else Vector2(96 + (i * 47 % 130), 74 + (i * 47 % 130) * 0.42 + (i * 11 % 16))
		var q := {"id": "ding%d" % i, "x": p.x, "y": p.y, "s": s * (0.9 + 0.2 * u)}
		if (w[3] as String).begins_with("@"): q.merge({"dier": (w[3] as String).substr(1), "h": "rust", "k": 3 if i % 2 else 0})
		else: q["ding"] = w[3]
		if nat: q.merge({"diep": 4.0 * s, "wieg": 1.5})
		elif z["waar"] == "op het dak": q.merge({"y": 20 + (i * 13 % 34), "plat": true, "z": 300 + i}, true)
		if z["hoe"] == "gouden": q["kleur"] = Color(1.0, 0.86, 0.35)
		elif z["hoe"] == "geheime": q["kleur"] = Color(0.42, 0.44, 0.62)
		elif z["hoe"] == "natte": q["uit"] = "zweet"
		elif z["hoe"] == "boze": q["tril"] = 0.9
		elif z["hoe"] == "kapotte": q["draai"] = [-24.0, 30.0, 18.0][i % 3]
		if weg: q["a"] = 0.16
		d.append(q)
	d.append({"id": "held", "dier": z["wie"], "h": "schrik" if eng else "juich", "x": 58, "y": 126, "k": 0, "z": 320})
	var volk := ["poes", "konijn", "schildpad", "hond", "uil"]
	for i in 3:
		var x := 92.0 + i * 52.0
		if eng: d.append({"id": "v%d" % i, "dier": volk[i], "h": "loop", "x": x, "y": 156 - (i % 2) * 6, "k": 3, "z": 330 + i, "ga": [-46, 12, 1.5 + i * 0.2, "heen"]})
		elif eten:
			d.append({"id": "v%d" % i, "dier": volk[i], "h": "blij", "x": x + 12, "y": 158 - i * 3, "k": 0, "z": 330 + i})
			d.append({"id": "b%d" % i, "ding": "leeg_bord", "x": x + 28, "y": 160 - i * 3, "s": 0.7, "z": 340 + i, "plat": true})
		else: d.append({"id": "v%d" % i, "dier": volk[i], "h": ["kijk", "wuif", "kijk"][i], "x": x + 12, "y": 160 - i * 4, "k": [0, 3, 3][i], "z": 330 + i})
	var naam: String = WIE.get(z["wie"], "Iemand")
	var t := ""
	if weg: t = "De stad zag niets. Dus het klopt: onzichtbaar. Iedereen loopt nu heel voorzichtig."
	elif eng: t = "Ramen dicht, deuren op slot. Alleen %s durft nog naar buiten." % (naam if not naam.begins_with("De ") else "de" + naam.substr(2))
	elif eten: t = ["De halve stad staat in de rij. Met een bord.", "Niemand kookt vandaag. Waarom zou je?", "De bakker en de snackbar zijn dicht. Het heeft geen zin meer."][int(z["tal"]) % 3]
	elif int(z["tal"]) >= 100: t = "Er kan niemand meer door. De post blijft vandaag liggen."
	elif z["hoe"] == "gouden": t = "Iedereen graaft nu in zijn tuin. De straten liggen open."
	elif z["hoe"] == "geheime": t = "Het is geheim, dus iedereen heeft het erover."
	elif z["hoe"] in ["reusachtige", "grote"]: t = "Er komen mensen kijken uit drie andere steden. De pont vaart dubbel."
	elif z["doet"] in ["verloor", "zoekt"]: t = "De hele stad helpt zoeken. Er zijn al vier verkeerde gevonden."
	else: t = "Nu wil iedereen er ook een. De winkels zijn leeg."
	return {"decor": DECOR.get(z["waar"], {"plaat": "zeekant"}), "delen": d, "tekst": t}
