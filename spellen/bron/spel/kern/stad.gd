# SPDX-License-Identifier: GPL-3.0-or-later
class_name Stad
extends RefCounted
## De stad gelooft wat er in de krant staat. Dit leest een kop, en rekent uit wat de stad er de volgende ochtend van vindt.
##   var u := Stad.lees_tekst("Beest in gracht!")        of, met losse woorden:  Stad.lees([{"w": "beest"}, {"w": "in"}, {"w": "gracht"}, "!"])
##   u["bang"]  u["nieuws"]  u["boos"]      0 tot 3: hoe bang, hoe nieuwsgierig, hoe beledigd
##   u["tafereel"]                          hoe de gracht erbij ligt: bang handel half kijken beledigd eenden fietsen burgemeester luisteren hotel rustig schouders vrij
##   u["over"]  u["wie_boos"]  u["dicht"]  u["op"]  u["verkocht"]  u["roep"]  u["eerlijk"]  u["grap"]
## Hoe: elk woord heeft een soort en doet iets (verhaal/woorden.json). Uit de volgorde komt wie iets doet, met wie, en waar: "beest eet otter" is iets anders dan "otter eet beest".
## Dan gaat er geloof af (een vraagteken, misschien, bijna, tussen aanhalingstekens, "volgens") of komt er kracht bij (een uitroepteken, groot). Nee werkt zoals in het echt: wie met een
## uitroepteken zegt dat er geen gevaar is, maakt iedereen bang.
## Alleen rekenen, geen beeld: tests/stad.gd kijkt het na.

const NOEM: Array[String] = ["wezen", "hout", "wie", "plek", "ding", "eten"]
const HEKKEN := 1.6                     ## zo bang: dan gaan de hekken dicht
const KIJKEN := 1.7                     ## zo nieuwsgierig: dan staat er een rij
const MAX_WOORDEN := 8                  ## meer past er echt niet op de strook
const GOED_KORT := 5                    ## langer mag, maar dan haken er mensen af
## Van wie een woord is: zet je het tussen aanhalingstekens, dan is hij beledigd.
const VAN := {"beest": "meeuw", "monster": "meeuw", "foto": "meeuw", "meeuw": "meeuw", "scherp": "meeuw", "eng": "meeuw", "nieuws": "meeuw", "camera": "meeuw", "hotel": "zeehond", "luifel": "zeehond", "gast": "zeehond", "gasten": "zeehond", "kamer": "zeehond",
	"portier": "zeehond", "zeehond": "zeehond", "mevrouw": "zeehond", "stadhuis": "reiger", "burgemeester": "reiger", "verklaring": "reiger", "reiger": "reiger", "woordvoerder": "reiger", "gevaar": "reiger", "rustig": "reiger", "bereikbaar": "reiger", "hoogte": "reiger",
	"reden": "reiger", "eend": "eend", "otter": "otter", "pont": "otter", "pontbaas": "otter", "ziek": "otter", "enzo": "enzo"}

static var _lijst := {}

static func lijst() -> Dictionary:
	if _lijst.is_empty(): _lijst = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/woorden.json"))["woorden"]
	return _lijst

## Het woord zonder leestekens en hoofdletters, en dan zoals het in de lijst staat: "Beesten," -> "beest".
static func kaal(w: String) -> String: return w.to_lower().replace("’", "'") if w.to_lower().replace("’", "'") in ["'s", "'t", "'n"] else w.to_lower().replace("’", "'").lstrip(".,:;!?\"'„“”()-«»… ").rstrip(".,:;!?\"'„“”()-«»… ")
static func stam(w: String) -> String:
	var k := kaal(w)
	return str(lijst().get(k, {}).get("is", k))
static func kent(w: String) -> bool: return lijst().has(kaal(w))
static func wat_is(w: String) -> Dictionary: return lijst().get(stam(w), {"s": "?"})

## Uit een gewone regel tekst, voor proeven en voor wat er al gedrukt is: „ “ " ” zetten een woord tussen aanhalingstekens.
static func los(tekst: String) -> Array:
	var uit := []
	var open := false
	for stuk in tekst.replace("?", " ? ").replace("!", " ! ").split(" ", false):
		if stuk in ["?", "!"]:
			uit.append(stuk)
			continue
		var begint := stuk[0] in ["„", "“", "\"", "”"]
		var eindigt: bool = stuk[-1] in ["“", "\"", "”"] and stuk.length() > 1
		if begint: open = true
		uit.append({"w": stuk.lstrip("„“\"”").rstrip("“\"”"), "q": open})
		if eindigt: open = false
	return uit

static func lees_tekst(tekst: String, rest := {}) -> Dictionary: return lees(los(tekst), rest)

## Zoals hij op de krant komt: een hoofdletter vooraan, namen ook, leestekens tegen het woord aan.
static func schrijf(kop: Array) -> String:
	var uit := ""
	var q := false
	for i in kop.size():
		var t: Variant = kop[i]
		if t is String:
			uit += t
			continue
		var w := kaal(t["w"]) if kaal(t["w"]) != "" else str(t["w"])
		if wat_is(w).get("eigen", 0) == 1 and wat_is(w)["s"] == "wie" and not wat_is(w).has("beroep"): w = w[0].to_upper() + w.substr(1)
		var nu: bool = t.get("q", false)
		var volgende: bool = i + 1 < kop.size() and kop[i + 1] is Dictionary and kop[i + 1].get("q", false)
		uit += (" " if uit != "" else "") + ("„" if nu and not q else "") + w + ("”" if nu and not volgende else "")
		q = nu and volgende
	var groot := true                                            # een hoofdletter vooraan, en na elk uitroepteken of vraagteken
	for i in uit.length():
		if uit[i] in ["?", "!"]: groot = true
		elif groot and not uit[i] in ["„", " ", "”"]:
			uit = uit.substr(0, i) + uit[i].to_upper() + uit.substr(i + 1)
			groot = false
	return uit

## Koppen die de schrijver bedacht en die iets eigens doen: hoe de plek erbij ligt, en wat er op het kraampje of op een bord staat.
const SPECIAAL := {
	"monster in hotel!": {"t": "hotel"}, "meeuw wil iets verkopen": {"t": "rustig"}, "schoen in gracht": {"t": "rustig"},
	"monding zit vol!": {"t": "kijken", "vlaggen": 1, "bord": "lift vrij|(kamer 12)"}, "beest knipoogde": {"t": "kijken", "vlaggen": 1}, "niets gezien!": {"t": "kijken", "kraam": "Niets|gezien"}, "blijft het beest?": {"t": "kijken", "bord": "Het beest|moet blijven"},
	"beest niet voeren": {"t": "eenden", "bord": "niet voeren"}, "wie durft te kijken?": {"t": "luisteren"}, "eindelijk iets in monding": {"t": "kijken", "vlaggen": 1}, "monsterfriet is mayonaise": {"t": "rustig", "bord": "eerlijke friet"},
	"beest met medeweten van stadhuis": {"t": "burgemeester"}, "boomstam in gracht?": {"t": "kijken", "kraam": "beest of|boomstam"}, "boomstam in gracht!": {"t": "rustig", "kraam": "Ik geloof|in het beest"}, "stadhuis doet geen uitspraken": {"t": "burgemeester"}, "kamer 11 is de bezemkast": {"t": "hotel"},
	"is het waar?": {"t": "kijken"}, "pont ligt er mooi bij": {"t": "rustig", "kade": "kade_mooi"}, "scherp is hij bijna": {"t": "rustig"}, "joris zegt een haai": {"t": "kijken", "bord": "haaienfriet"}, "beest of brood?": {"t": "half", "bord": "Brood."},
	"het is een tak": {"t": "kijken"}, "beest is een uitsnede": {"t": "rustig", "kraam": "halve friet|(uitsnede)"}, "boot lekt op drie plaatsen": {"t": "kijken"}, "tien munten voor een beest": {"t": "kijken", "kraam": "foto's|van water"}, "emmer legen is geen reparatie": {"t": "rustig"}, "toeval": {"t": "rustig"},
	"het is een boomstam": {"t": "rustig", "kraam": "boomstam-|friet"}, "wat ligt onder de stam?": {"t": "kijken", "kraam": "?"}, "\"ik was bang\"": {"t": "rustig", "bord": "Ik ook.|Kamer 9"}, "het is niet weg": {"t": "kijken"}, "pontbaas haalt beest uit gracht": {"t": "kijken", "kade": "kade_otter"},
	"boomstam! brood! boot!": {"t": "kijken", "vlaggen": 1, "bord": "feest"}, "waar kan ook vriendelijk": {"t": "rustig"}, "geen beest! wel feest!": {"t": "kijken", "vlaggen": 1, "bord": "feest"}, "wie wil een ton monstersaus?": {"t": "rustig"}}

## Wat er die dag in de stad gebeurt, in woorden: dat van de schrijver als hij deze kop bedacht (verhaal/gevolgen.json), anders wat er bij dit tafereel hoort.
static var _gevolgen := {}
static func gevolgen() -> Dictionary:
	if _gevolgen.is_empty(): _gevolgen = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/gevolgen.json"))["gevolgen"]
	return _gevolgen
static func sleutel(kop: String) -> String: return kop.replace("„", "\"").replace("“", "\"").replace("”", "\"").replace(",", "").replace(".", "").replace(":", "").to_lower().strip_edges()
static var sjabloon := ""                ## welk bericht het laatst gekozen is, zonder de woorden van het kind erin: daaraan zie je of het er al eens stond
static func gevolg(u: Dictionary, hoofdstuk := 0, eerder: Array = []) -> String:
	sjabloon = ""
	if int(u.get("verhaal", 1)) == 2: return Stad2.gevolg(u, hoofdstuk, eerder)
	if int(u.get("verhaal", 1)) == 3: return Stad3.gevolg(u, hoofdstuk, eerder)
	gevolgen()
	var k := sleutel(str(u["kop"]))
	var eerst := [str(hoofdstuk)] if _gevolgen.has(str(hoofdstuk)) else []
	if k != "": for h: String in eerst + _gevolgen.keys(): if _gevolgen[h].has(k): return _gevolgen[h][k]
	# wat bij deze kop past, van bijzonder naar gewoon; en niet wat er vorige keer al op het bord stond
	var rij: Array = []
	if str(u.get("kade", "")) != "": rij += [GEWOON.get(u["kade"], "")]
	for naam: String in [u["grap"], u["tafereel"]]: rij += EIGEN.get(naam, []) + ([GEWOON[naam]] if GEWOON.has(naam) else [])
	rij = rij.filter(func(t: String) -> bool: return t != "")
	if rij.is_empty(): return ""
	var nieuw := rij.filter(func(t: String) -> bool: return not t in eerder)
	if nieuw.is_empty(): nieuw = rij.filter(func(t: String) -> bool: return rij.size() == 1 or eerder.is_empty() or t != eerder[-1])      # alles stond er al eens: dan in elk geval niet wat er net stond
	var eigen: int = EIGEN.get(u["grap"], []).size() + int(GEWOON.has(u["grap"])) if str(u.get("kade", "")) == "" else 1
	sjabloon = nieuw[0] if eigen > 0 else nieuw[absi(hash(k)) % nieuw.size()]      # een grap die bij deze kop hoort gaat voor
	return _vul(sjabloon, u)

## Met de woorden van het kind erin: {kop} de hele kop, {over} waar hij over gaat met zijn lidwoord, {een} hetzelfde met een, {eerste} en {laatste} woord.
static func _vul(t: String, u: Dictionary) -> String:
	var over := str(u["over"])
	var i := wat_is(over)
	var naam: bool = i.get("eigen", 0) == 1
	var de := over.capitalize() if naam else ("iets" if over == "iets" else ("het " if i.has("het") else "de ") + over) if over != "" else "het"
	var een := over.capitalize() if naam else ("iets" if over == "iets" else "een " + over) if over != "" else "iets"
	var w: Array = u.get("woorden", [])
	if w.is_empty(): w = ["?"]
	var kop := str(u["kop"]).rstrip(".")
	var uit := t.replace("{kop}", kop if kop.contains("„") else "„" + kop + "”").replace("{over}", de).replace("{een}", een).replace("{eerste}", "„" + str(w[0]) + "”").replace("{laatste}", "„" + str(w[-1]) + "”").replace("{n}", str(3 + absi(hash(u["kop"])) % 40)).replace("{zin}", str(u.get("zin", "")).rstrip(".")).replace("{aantal}", str(w.size()))
	for v: String in [". ", "? "]:                            # een zin die met het lidwoord begint krijgt een hoofdletter
		var j := uit.find(v)
		while j >= 0:
			if j + 2 < uit.length(): uit = uit.substr(0, j + 2) + uit[j + 2].to_upper() + uit.substr(j + 3)
			j = uit.find(v, j + 2)
	uit = uit.replace("?”.", "?”").replace("!”.", "!”")
	return uit[0].to_upper() + uit.substr(1)
const EIGEN := {
	"zonder_kop": ["Er staat geen kop boven de krant. Pas bij het tweede kopje koffie leest iemand de kleine letters: „{zin}”. Hij zet zijn kopje neer, en loopt naar de gracht.", "De krant heeft vandaag geen kop. De stad zoekt hem eerst onder de mat, en leest dan toch maar de kleine letters.", "Geen kop. Iemand schrijft er zelf een boven, met potlood. Zijn buurman gumt hem weer uit."],
	"gerucht": ["Het duurde een dag langer, en niemand weet wie ermee begon. Achter elk raam zit iets anders in de gracht. De hekken zijn dicht, voor allemaal."],
	"alleen_foto": ["Er staat alleen een foto in de krant, en geen woord erbij. De bakker ziet deeg. De kapper ziet een baard. Meeuw ziet geld.", "Een foto zonder woorden. De stad draait hem {n} keer om, en weet het dan nog niet."],
	"niets": ["Er is niets, staat in de krant. Drie mensen gaan kijken hoe dat eruitziet.", "Niks. De stad is opgelucht, en ook een beetje teleurgesteld."],
	"niemand": ["Niemand, staat er. De hele stad kijkt om zich heen wie dat is.", "Elf kranten verkocht. De man die er altijd drie koopt, kocht er drie."],
	"mag_wat": ["{over} mag, staat er. Wat {over} mag, staat er niet bij. De stad gaat uit van het ergste.", "De stad wacht op de rest van de zin. Die komt niet. Dan maken ze hem zelf af."],
	"lang": ["Een kop van {aantal} woorden. De meeste mensen haken af bij het vijfde, en vertellen de rest zelf.", "De kop is zo lang dat hij op de markt in twee stukken wordt voorgelezen, door twee verschillende mensen. Zij zijn het niet eens."],
	"toch_niet": ["{kop} De stad leest vooral het vraagteken, en gaat toch maar even kijken."],
	"geen": ["De stad had er niet om gevraagd, maar is blij dat het er niet is."],
	"niet": ["Niet, dus. De stad vraagt zich af wie er dan had gezegd van wel."],
	"eenden": ["Vier eenden staan al vanaf zes uur bij het water. Ze willen weten wie dit geschreven heeft."],
	"beledigd": ["De krant is op, want iedereen wil weten wie er zo boos is. Wie boos is, zegt dat hij niet boos is."],
	"luisteren": ["Tot laat in de avond staat de halve stad stil langs het water. Iemand fluistert dat hij niets hoort. Hij krijgt een por."],
	"fietsen": ["Er liggen al zes fietsen op de kade. De zevende was een kinderwagen."],
	"hotel": ["De gasten slapen vannacht met hun schoenen aan."],
	"bang": ["De hekken zijn dicht en de bootjes zijn weg. De school begint een uur later, want niemand durft langs {over}.", "Wie {een} wil zien, kijkt vandaag door een kier. Er zijn vanochtend {n} deuren op slot gegaan waar nooit een slot op zat.", "Alle ramen zijn dicht. Achter {n} daarvan staat iemand die zegt dat hij niet bang is."],
	"handel": ["De hekken zijn dicht, en ervoor staat een kraampje. Het verkoopt {over} in drie maten. De grootste is het eerst op.", "Hekken dicht, vlaggen uit. Iemand verkoopt een steen waar {over} misschien op gezeten heeft. Hij heeft er nog {n}."],
	"half": ["Achter de hekken staat de halve stad. Iedereen zegt dat hij zo weggaat, en niemand gaat zo weg.", "De hekken zijn dicht. Dat helpt: nu kan iedereen er lekker op leunen terwijl hij naar {over} zoekt."],
	"kijken": ["Iemand wijst. Iedereen kijkt. Het was een meeuw. Iemand wijst weer.", "Vanmorgen vroeg hadden twee mensen {over} gezien. Om twaalf uur zijn het er {n}. De broodjes zijn op.", "Langs de kant staat een rij. Een man met een klapstoel verhuurt de plek naast zijn klapstoel.", "De hele kade praat over {over}. Wie niets gezien heeft, praat het hardst."],
	"rustig": ["Twee mensen lezen {kop} en knikken. Dan praten ze verder over het weer.", "Op de markt wordt vis ingepakt in de krant. {kop}, staat er op een makreel.", "{kop}. Iemand leest het voor aan zijn hond. De hond gaat liggen.", "Het is een gewone ochtend. De lantaarn op de kade doet het nog."],
	"schouders": ["De stad leest {kop} en knikt beleefd, zoals je knikt tegen iemand met een te grote hoed.", "{kop}. De stad leest het hardop, en dan nog eens met de klemtoon ergens anders. Het helpt niet.", "Vier mensen weten zeker wat je met {eerste} bedoelt. Het zijn vier verschillende dingen.", "Iemand heeft {kop} op een muur geschreven. Het staat daar best goed.", "In de rij bij de bakker zegt iemand dat het een raadsel is. De oplossing begint met {laatste}, denkt hij."],
}
const GEWOON := {
	"bang": "De hekken zijn dicht en de bootjes zijn weg. Niemand op de kade, iedereen achter het raam.",
	"handel": "Hekken dicht, en ervoor staat al een kraampje. Aan het hotel hangen vlaggen.",
	"half": "De hekken zijn dicht, en achter de hekken staat de halve stad. Iedereen zegt dat hij zo weggaat.",
	"kijken": "De hekken zijn open. Langs de kant staat een rij mensen met een broodje te kijken. Om de paar tellen wijst er een, en kijken ze allemaal.",
	"beledigd": "Het is rustig, en de krant is toch op, want iedereen wil weten wie er beledigd is.",
	"eenden": "Op de kade staan vier eenden op een rij. Ze hebben de krant gelezen, en ze willen dat je dat weet.",
	"fietsen": "Tien mensen staan met haken te vissen naar de fiets die ze ooit kwijtraakten. Op de kade liggen er al zes, druipend.",
	"burgemeester": "Een rij voor het stadhuis. Reiger zegt tegen iedereen hetzelfde, met andere woorden. Achter het bruggetje steekt een hoed uit.",
	"luisteren": "Die avond staat de halve stad doodstil langs de gracht te luisteren. Er plonst niets.",
	"rustig": "Het is een gewone ochtend. Twee mensen kijken even en lopen door.",
	"schouders": "De stad leest je kop, en leest hem nog eens. Dan gaat iedereen brood kopen.",
	"hotel": "De gasten staan op de kade met hun koffers. Zeehond telt ze, en komt steeds op een ander getal uit.",
	"kade_mooi": "Otter schrobt de pont, van voor tot achter. Varen doet hij niet. Maar hij ligt er mooi bij.",
	"vrij": "De winkels blijven dicht, de pont ligt stil, iedereen zit aan het water met een broodje. De stad neemt een dag vrij. Niemand weet waarom, behalve jij.",
	"ontkend": "Iedereen schrikt. Als de krant met een uitroepteken zegt dat er niets is, dan is er iets. De hekken gaan dicht.",
	"omgekeerd": "De stad draait de krant om, en weer terug. Als de gracht in het beest zit, hoe groot is dat beest dan?",
	"opgegeten": "De hekken zijn dicht. Wie er opgegeten is volgens de krant, loopt de hele dag over de kade te zeggen dat hij er nog is.",
	"ontmaskerd": "De vlaggen gaan naar binnen. Wie gisteren nog een staart had gezien, zegt dat hij het altijd al dacht.",
	"weg": "De stad komt kijken waar het lag. Er is niets te zien, en er staat een rij voor.",
	"kade_brood": "De halve stad staat op de kade met brood. Niemand kan ermee weg.",
	"kade_otter": "Op de steiger heeft iemand een thermoskan en een deken neergezet. Otter weet niet van wie.",
	"kade_otter_boos": "Otter heeft het laten voorlezen, tot en met het leesteken. Nu is hij wel boos.",
	"kade_pont": "Op de steiger staan de mensen die over wilden. Er komen er steeds meer bij, en de pont blijft liggen.",
	"held": "De stad viert feest voor een held. De held weet van niets.",
	"waar_dan_wel": "Niet in de gracht. Dus kijkt iedereen die dag ergens anders onder: het bed, de trap, de pont.",
	"wie_had_het": "Tot vanochtend had niemand het erover. Nu vraagt iedereen: wie zei dan dat er wel een was?",
	"dubbel": "De stad telt op zijn vingers hoe vaak er nee staat. Het is een even getal. Dus ja.",
	"vraagteken": "Er staat alleen een vraagteken. De hele stad denkt dat het over hem gaat.",
	"uitroepteken": "Er staat alleen een uitroepteken. De hele stad loopt die dag een beetje sneller.",
}

# ------------------------------------------------------------------ wie doet wat, en waar

## Uit de volgorde: {"wie", "wat", "waar": [], "doe": [], ...}. Een naamwoord na in, op, bij ... is een plek; het eerste andere is wie het doet, het volgende met wie.
static func ontleed(kop: Array) -> Dictionary:
	var d := {"wie": {}, "wat": {}, "waar": [], "doe": [], "hoe": [], "los": [], "nee": "", "nee_wat": {}, "geloof": 1.0, "nieuw": 0.0, "keer": 1.0, "eng": 0.0, "vraag": 0, "roep": 0, "bron": "", "woorden": [], "q": [], "vz": [], "weet": false, "steek": false, "nieten": 0}
	var vz := ""
	var geen := false
	var bij := []                              # bijvoeglijke woorden die op hun naamwoord wachten
	for t: Variant in kop:
		if t is String:
			if t == "?": d["vraag"] += 1
			elif t == "!": d["roep"] += 1
			continue
		var w := stam(t["w"])
		var i := wat_is(w)
		d["woorden"].append(w)
		if t.get("q", false): d["q"].append(w)
		match str(i["s"]):
			"vz":
				vz = w
				d["vz"].append(w)
			"nee":
				d["nieten"] += 1
				var hoe: String = i["hoe"]
				if hoe == "geen": geen = true
				if d["nee"] == "" or hoe in ["niemand", "niets"]: d["nee"] = hoe
			"twijfel":
				d["geloof"] *= float(i["geloof"])
				d["nieuw"] += float(i.get("nieuw", 0.0))
				d["steek"] = d["steek"] or i.has("steek")
				if not w in d["los"]: d["los"].append(w)
			"bron":
				d["geloof"] *= float(i["geloof"])
				d["bron"] = w
				if i.has("vz"): vz = w
			"hoe":
				bij.append(w)
				d["hoe"].append(w)
				d["keer"] *= float(i.get("keer", 1.0))
				d["eng"] += float(i.get("eng", 0.0))
				d["geloof"] *= float(i.get("geloof", 1.0))
				d["nieuw"] += float(i.get("nieuw", 0.0))
				if i.has("vz"): vz = ""             # "op": brood op. Geen plek
			"doe":
				if i.has("weet"): d["weet"] = true
				if not i.has("hulp"): d["doe"].append(w)
			"lid", "getal", "tijd", "?": pass
			_:
				var n := {"w": w, "s": str(i["s"]), "geen": geen, "hoe": bij, "vz": vz, "q": t.get("q", false), "i": i}
				if geen: d["nee_wat"] = n
				geen = false
				bij = []
				if vz != "": d["waar"].append(n)
				elif d["wie"].is_empty(): d["wie"] = n
				elif d["wat"].is_empty(): d["wat"] = n
				else: d["los"].append(w)
				vz = ""
	return d

static func _namen(d: Dictionary) -> Array: return ([d["wie"], d["wat"]] + d["waar"]).filter(func(n: Dictionary) -> bool: return not n.is_empty())
static func _heeft(d: Dictionary, w: String) -> bool: return w in d["woorden"]

# ------------------------------------------------------------------ wat de stad ervan vindt

## `rest`: {"zin": de zinnen eronder (tekst), "foto": "bult" | "heel" | "", "naam": staat Meeuw erbij}. De kop telt het zwaarst; een foto maakt dat je het eerder gelooft.
static var verhaal := 1                  ## 1 = het beest in de gracht; 2 = de twee broers op de brug (kern/stad2.gd); 3 = de valse krant (kern/stad3.gd), en daar kan een kop overal over gaan; 0 = zomaar een krant, als het kind de broers al kent
static func lees(kop: Array, rest := {}) -> Dictionary: return Stad3.lees(kop, rest) if verhaal == 3 else Stad2.lees(kop, rest) if verhaal == 2 or verhaal == 0 and Stad2.gaat_erover(kop) else lees1(kop, rest)

static func lees1(kop: Array, rest := {}) -> Dictionary:
	var d := ontleed(kop)
	var u := {"kop": schrijf(kop), "over": "", "soort": "", "bang": 0.0, "nieuws": 0.0, "boos": 0.0, "wie_boos": "", "waarom": "", "dicht": [], "op": [], "verkocht": 11, "roep": 1, "eerlijk": false, "grap": "", "tafereel": "rustig", "geloof": 1.0, "stil": false, "recht": str(rest.get("recht", "")), "woorden": d["woorden"]}
	var namen := _namen(d)
	if d["woorden"].is_empty():
		var zin := str(rest.get("zin", ""))
		if kop.is_empty() and zin != "":                       # geen kop, wel kleine letters: de stad komt er wel achter, maar later en zachter
			var v := lees1(los(zin), {"foto": rest.get("foto", "")})
			v["tafereel"] = {"bang": "half", "handel": "half", "half": "kijken", "beledigd": "kijken"}.get(v["tafereel"], v["tafereel"])
			v.merge({"kop": "", "zin": zin, "grap": "zonder_kop", "roep": 1, "verkocht": mini(int(v["verkocht"]), 90), "op": [], "eerlijk": true, "kade": ""}, true)
			v["dicht"] = ["gracht", "bootjes"] if v["tafereel"] == "half" else []
			return v
		if kop.is_empty() and str(rest.get("foto", "")) != "":     # alleen een foto: iedereen ziet er iets anders in
			u.merge({"tafereel": "kijken", "grap": "alleen_foto", "nieuws": 1.8, "verkocht": 70, "eerlijk": true}, true)
			return u
		u["tafereel"] = "vrij" if kop.is_empty() else "schouders"
		u["grap"] = "" if kop.is_empty() else "vraagteken" if d["vraag"] > 0 else "uitroepteken"
		u["verkocht"] = 0 if kop.is_empty() else 140
		u["eerlijk"] = kop.is_empty()
		return u
	# waar gaat het over: het engste wezen, anders wie iets doet, anders wat er genoemd wordt
	var over := {}
	for n: Dictionary in namen: if n["s"] == "wezen" and float(n["i"].get("eng", 0.0)) > float(over.get("i", {}).get("eng", -1.0)): over = n
	var wezen := not over.is_empty()
	if not wezen: for n: Dictionary in namen: if over.is_empty() or over["s"] == "plek" and n["s"] != "plek": over = n
	u["over"] = str(over.get("w", ""))
	u["soort"] = str(over.get("s", ""))
	var g := clampf(float(d["geloof"]) * pow(0.5, minf(d["vraag"], 2)), 0.05, 1.2)
	if over.get("q", false) or d["steek"] or d["q"].size() == d["woorden"].size(): g *= 0.25
	if str(rest.get("foto", "")) == "bult" and wezen: g *= 1.05
	var doet := 0.0
	for w: String in d["doe"]: doet += float(wat_is(w).get("eng", 0.0))
	var pakt: bool = d["doe"].any(func(w: String) -> bool: return wat_is(w).has("pakt"))
	# hoe bang
	var eng := 0.0
	if wezen:
		eng = (float(over["i"]["eng"]) + float(d["eng"]) + (doet if over == d["wie"] or d["wie"].is_empty() else 0.0)) * float(d["keer"])
		if over == d["wie"] and pakt and d["wat"].get("s", "") == "wie":
			eng += 0.8
			u["grap"] = "opgegeten"
			u["wie_boos"] = d["wat"]["w"]
			u["boos"] = 1.2
		if over == d["wat"] and not d["wie"].is_empty() and not over["w"] == d["wie"]["w"] and (pakt or _heeft(d, "redt")):      # otter eet beest: dan is het gevaar geweken
			eng *= 0.3
			u["grap"] = "schiet" if _heeft(d, "schiet") else "held"
			u["wie_boos"] = d["wie"]["w"]
			u["boos"] = 2.0 if u["grap"] == "schiet" else 0.6
		if not d["wie"].is_empty() and d["wie"]["s"] in ["plek", "ding"] and over["vz"] in ["in", "uit", "onder"]:
			eng *= 0.5
			u["grap"] = "omgekeerd"                        # gracht in beest
	elif doet > 0.0 and d["wie"].get("s", "") == "wie": eng = doet * 0.6 * float(d["keer"])
	elif d["eng"] > 0.0: eng = float(d["eng"]) * 0.8 * float(d["keer"])
	# hoe nieuwsgierig
	var nieuw := float(d["nieuw"])
	for n: Dictionary in namen: nieuw = maxf(nieuw, float(n["i"].get("nieuw", 0.0)) + float(d["nieuw"]) * 0.6)
	for w: String in d["doe"]: nieuw += float(wat_is(w).get("nieuw", 0.0)) * 0.7
	nieuw *= lerpf(1.0, sqrt(g), 0.6) if d["vraag"] == 0 else 1.0
	if d["vraag"] > 0: nieuw += 1.5
	if d["roep"] > 0: nieuw *= 1.25
	var bang := eng * g * (1.5 if d["roep"] > 0 else 1.0)
	# nee
	var nee: String = d["nee"]
	if nee == "geen" and wezen and d["nee_wat"].get("w", "") in ["sprake", "reden", "uitspraken"]: d["nee_wat"] = over
	if d["nieten"] >= 2 and not nee in ["niemand", "niets"]:
		u["grap"] = "dubbel"                               # niet geen beest: dus toch
		nieuw += 0.5
	elif nee == "geen" and not d["nee_wat"].is_empty():
		var n: Dictionary = d["nee_wat"]
		var e := float(n["i"].get("eng", 0.0))
		if e >= 1.0 and d["roep"] > 0:                     # GEEN GEVAAR! Dan is er iets
			bang = e
			nieuw = 1.0
			u["grap"] = "ontkend"
		elif e >= 1.0:
			bang = 0.4
			nieuw = 1.2 + (1.0 if d["vraag"] > 0 else 0.0)
			u["grap"] = "wie_had_het" if d["vraag"] == 0 else "toch_niet"
		elif n["w"] == "eend":
			bang = 0.0
			u["grap"] = "geen_eend"
		else:
			bang = 0.0
			nieuw = 0.6 + (1.0 if d["vraag"] > 0 else 0.0)
			u["grap"] = "geen"
	elif nee == "niet" and wezen and not d["waar"].is_empty():      # beest niet in gracht: waar dan wel?
		bang = maxf(bang * 0.6, 1.0)
		nieuw = 2.2
		u["grap"] = "waar_dan_wel"
	elif nee == "niet" and wezen:
		bang *= 0.25
		nieuw = 1.0
		u["grap"] = "niet"
	elif nee in ["niemand", "niets"]:
		if wezen:
			bang *= 0.35
			nieuw = maxf(nieuw * 0.6, 1.2)
		else:
			bang = 0.0
			nieuw = 0.3 + (1.2 if d["vraag"] > 0 else 0.0)
		u["grap"] = "niemand" if nee == "niemand" else "niets"
	var hulp: bool = d["woorden"].any(func(w: String) -> bool: return wat_is(w).has("hulp"))
	if wezen and hulp and d["vraag"] == 0 and namen.any(func(n: Dictionary) -> bool: return n["s"] == "hout"):      # monster was tak: dan is het uit
		bang = 0.0
		nieuw = 1.3
		u["grap"] = "ontmaskerd"
		u["soort"] = "hout"
	elif wezen and d["hoe"].any(func(w: String) -> bool: return wat_is(w).has("weg") or w == "dood") and not nee in ["niet", "geen"] and not pakt:      # beest is weg!
		bang = 0.5
		nieuw = 2.4
		u["grap"] = "weg"
	u["bang"] = clampf(bang, 0.0, 3.0)
	u["nieuws"] = clampf(nieuw, 0.0, 3.0)
	u["geloof"] = g
	u["roep"] = 3 if _stafrijm(d["woorden"]) else 2 if d["roep"] > 0 else 1
	if u["grap"] == "" and d["woorden"][-1] in ["mag", "kan", "kon", "moet", "wil", "durft", "mocht"] and not d["wie"].is_empty(): u["grap"] = "mag_wat"      # monster mag. Wat mag het?
	if u["grap"] == "" and kop.filter(func(t: Variant) -> bool: return t is Dictionary).size() > GOED_KORT + 1: u["grap"] = "lang"
	# wie is er beledigd
	for w: String in d["q"]: if VAN.has(w) and u["wie_boos"] == "":
		u["wie_boos"] = VAN[w]
		u["boos"] = 2.5
		u["waarom"] = "aanhaling"
	if d["steek"] and VAN.has(u["over"]) and u["wie_boos"] == "":
		u["wie_boos"] = VAN[u["over"]]
		u["boos"] = 2.0
		u["waarom"] = "aanhaling"
	if _heeft(d, "liegt") or _heeft(d, "bedrogen"):
		var wie: Dictionary = d["wie"] if d["wie"].get("s", "") == "wie" else d["wat"]
		if not wie.is_empty():
			u["wie_boos"] = str(VAN.get(wie["w"], wie["w"]))
			u["boos"] = 2.5
			u["waarom"] = "liegt"
	if u["grap"] == "geen_eend":
		u["wie_boos"] = "eend"
		u["boos"] = 2.0
	# onzin: losse woorden zonder naamwoord, of twee naamwoorden waar niets tussen staat
	var onzin: bool = namen.is_empty() and d["doe"].is_empty() and d["bron"] == "" and nee == "" and d["eng"] <= 0.0
	if not d["wie"].is_empty() and not d["wat"].is_empty() and d["doe"].is_empty() and d["bron"] == "" and d["wat"]["s"] != "wezen" and d["wie"]["s"] != "wezen" and not "hulp" in d["hoe"]: onzin = true
	if namen.is_empty() and not nee in ["niemand", "niets"] and not "bang" in d["woorden"]: onzin = true      # niemand doet hier iets
	if d["woorden"].size() > 1 and d["woorden"][-1] in ["de", "een", "in", "van", "met", "naar", "voor", "bij", "achter", "onder", "en", "of"] and not "er" in kop.map(func(t: Variant) -> String: return kaal(t["w"]) if t is Dictionary else ""): onzin = true      # de kop is nog niet af
	if onzin: u["grap"] = "onzin"
	_tafereel(u, d, onzin)
	var eigen: Dictionary = SPECIAAL.get(sleutel(str(u["kop"])), {})
	if not eigen.is_empty():
		u["tafereel"] = eigen["t"]
		u["grap"] = "" if u["grap"] == "onzin" else u["grap"]
		for q: String in ["kraam", "vlaggen", "bord", "kade"]: if eigen.has(q): u[q] = eigen[q]
	_gevolg(u, d)
	if u["recht"] != "" and not "krant" in u["op"]: u["op"].append("krant")      # rechtgezet: die krant bewaart iedereen
	return u

## Was dit een kop die niet klopte? Dan kun je hem later rechtzetten.
static func klopte_niet(krant: Dictionary) -> bool:
	var u: Dictionary = krant.get("uitslag", {})
	return str(krant.get("kop", "")) != "" and str(u.get("soort", "")) == "wezen" and float(u.get("bang", 0.0)) >= 1.5 and not u.get("grap", "") in ["niet", "wie_had_het"]

## Drie woorden met dezelfde beginletter: mooi klinkt harder. De krantenjongen roept het heel hard.
static func _stafrijm(woorden: Array) -> bool:
	var per := {}
	for w: String in woorden: if w.length() > 1 and not wat_is(w)["s"] in ["lid", "vz"]: per[w[0]] = int(per.get(w[0], 0)) + 1
	return per.values().any(func(n: int) -> bool: return n >= 3)

## Hoe de gracht erbij ligt. Eerst wat bijzonder is, dan wat het sterkst is.
static func _tafereel(u: Dictionary, d: Dictionary, onzin: bool) -> void:
	var bang: float = u["bang"]
	var nieuw: float = u["nieuws"]
	var t := "rustig"
	if onzin: t = "schouders"
	elif u["over"] == "eend" or _heeft(d, "eend") and bang < HEKKEN: t = "eenden"
	elif _heeft(d, "fiets") and bang < HEKKEN: t = "fietsen"
	elif _heeft(d, "burgemeester") and bang < HEKKEN: t = "burgemeester"
	elif (_heeft(d, "plons") or _heeft(d, "hoorde")) and bang < HEKKEN and u["soort"] != "wezen": t = "luisteren"
	elif u["boos"] >= 2.0 and bang < HEKKEN and d["vraag"] == 0: t = "beledigd"
	elif bang >= 2.2 and (u["over"] in ["monster", "zeemonster"] or _heeft(d, "monster")): t = "handel"
	elif bang >= 2.2: t = "bang"
	elif bang >= HEKKEN: t = "half"
	elif nieuw >= KIJKEN: t = "kijken"
	u["tafereel"] = t
	u["eerlijk"] = bang < HEKKEN and not (u["soort"] == "wezen" and float(wat_is(u["over"]).get("eng", 0.0)) >= 1.6 and u["grap"] == "" and u["geloof"] > 0.4) and t in ["rustig", "luisteren", "schouders", "vrij", "kijken"] and nieuw < 2.3

## Wat er dicht is, wat er op is, en hoeveel kranten er weg zijn.
static func _gevolg(u: Dictionary, d: Dictionary) -> void:
	var t: String = u["tafereel"]
	if t in ["bang", "handel", "half"]: u["dicht"] = ["gracht", "bootjes"]
	if t == "bang": u["dicht"].append("luiken")
	if t == "kijken": u["op"].append("broodjes")
	if t == "handel": u["op"].append("monsterknuffels")
	if t == "fietsen": u["op"].append("haken")
	var n: float = 11.0 + 150.0 * u["bang"] + 110.0 * u["nieuws"] + 90.0 * u["boos"] + (160.0 if u["roep"] == 3 else 60.0 if u["roep"] == 2 else 0.0)
	if u["grap"] == "niemand" and u["bang"] < 0.5: n = 11.0
	elif t == "rustig": n = 14.0 + 40.0 * u["nieuws"] + 60.0 * u["boos"]
	elif t == "schouders": n = 31.0
	u["verkocht"] = int(round(n))
	u["stil"] = t == "luisteren"
	if u["verkocht"] >= 250: u["op"].append("krant")
