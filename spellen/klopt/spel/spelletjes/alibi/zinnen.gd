# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zinnen van het alibi, en of ze bij elkaar passen. Elke zin zegt een paar feiten; twee zinnen botsen als ze over hetzelfde iets anders zeggen.
## Ook wat er niet letterlijk staat telt: wie slaapt hoort geen klok, en bij sterren schijnt er geen zon.
##   [soort, wat jij zegt, wat Geit zegt ([...] = daar nam ze een hap uit), feiten]
##   Een vijfde stuk = wat er nog bij komt als jij het zegt ("We keken naar de sterren": dan was jij ook wakker; Geit zegt alleen dat zij ze telde).
const ALLE := {
	"fontein_samen": ["waar", "We zaten samen op de rand van de fontein.", "We zaten samen op de rand [van de fontein].", {"kat.plek": "fontein", "geit.plek": "fontein", "kat.doet": "zit", "geit.doet": "zit"}],
	"cafe_samen": ["waar", "We zaten voor het café, ieder op een stoel.", "We zaten [voor het café], ieder op een stoel.", {"kat.plek": "cafe", "geit.plek": "cafe", "kat.doet": "zit", "geit.doet": "zit"}],
	"toren_geit": ["waar", "Geit stond onder de grote klok.", "Ik stond [bij de toren], precies onder de klok.", {"geit.plek": "toren", "geit.doet": "staat"}],
	"toren_kat": ["waar", "Ik stond bij de toren en keek omhoog.", "De kat [stond bij de toren en] keek hoe laat het was.", {"kat.plek": "toren", "kat.doet": "staat", "kat.wakker": "ja"}],
	"cel_kat": ["waar", "Ik stond bij de telefooncel.", "De kat wachtte [bij de telefooncel] tot er iemand belde.", {"kat.plek": "cel", "kat.doet": "staat", "kat.wakker": "ja"}],
	"cel_geit": ["waar", "Geit stond te bellen.", "Ik stond [in de telefooncel]. Mijn moeder nam niet op.", {"geit.plek": "cel", "geit.doet": "staat", "geit.wakker": "ja"}],
	"fontein_geit": ["waar", "Geit dronk uit de fontein.", "Ik [dronk uit de fontein]. Het smaakte naar munten.", {"geit.plek": "fontein", "geit.doet": "staat", "geit.wakker": "ja"}],
	"cafe_kat": ["waar", "Ik zat bij het café, met een glas water.", "De kat [zat bij het café en] dronk een glas water.", {"kat.plek": "cafe", "kat.doet": "zit", "kat.wakker": "ja"}],
	"slaap_geit": ["wat", "Geit sliep. Ze snurkte zelfs.", "Ik [sliep]. Ik snurkte zelfs.", {"geit.doet": "slaapt", "geit.wakker": "nee"}],
	"slaap_kat": ["wat", "Ik lag te slapen.", "De kat [lag te slapen], en kwijlde een beetje.", {"kat.doet": "slaapt", "kat.wakker": "nee"}],
	"dans_geit": ["wat", "Geit danste op een poot.", "Ik danste [de hele tijd] op een poot.", {"geit.doet": "danst", "geit.wakker": "ja"}],
	"dans_kat": ["wat", "Ik danste, want ik had het koud.", "De kat danste [om warm te blijven].", {"kat.doet": "danst", "kat.wakker": "ja"}],
	"zon": ["weer", "De zon scheen zo fel dat ik moest knijpen.", "[De zon scheen.] Er was geen wolk te zien.", {"weer": "droog", "licht": "dag"}],
	"schaduw": ["weer", "Onze schaduwen waren heel kort.", "Mijn schaduw was kort, [want de zon stond hoog].", {"weer": "droog", "licht": "dag"}],
	"regen": ["weer", "Het regende de hele tijd.", "Het [regende] zo hard dat mijn oren drupten.", {"weer": "regen"}],
	"nat": ["weer", "We werden kletsnat.", "[We werden kletsnat.] Ik heb mijn schort uitgewrongen.", {"weer": "regen"}],
	"sterren": ["weer", "We keken naar de sterren.", "[Het was al donker.] Ik telde de sterren.", {"licht": "nacht", "weer": "droog", "geit.wakker": "ja"}, {"kat.wakker": "ja"}],
	"maan": ["weer", "De maan hing boven de toren.", "De maan [hing] boven de toren, als een plak kaas.", {"licht": "nacht", "weer": "droog"}],
	"klok": ["hoor", "We hoorden de klok slaan. Vals, zoals altijd.", "We hoorden allebei [de klok]. Vals, zoals altijd.", {"geluid": "klok", "kat.wakker": "ja", "geit.wakker": "ja"}],
	"stil": ["hoor", "Het was doodstil.", "[Het was doodstil.] Je kon een mier horen lopen.", {"geluid": "stil"}],
	"meeuw": ["hoor", "Er krijste een meeuw.", "Er krijste [een meeuw]. Hij wilde friet.", {"geluid": "meeuw"}],
	"toeter": ["hoor", "Iemand blies op een toeter.", "Iemand blies [op een toeter]. Heel lang. Heel hard.", {"geluid": "toeter"}]}
## Wat er op was, en wat Reiger daarvan vindt.
const ETEN := [["de taart", "Hij was voor mij. Ik bedoel: voor de stad."], ["de stapel pannenkoeken", "Er lag nog een kruimel. Nu niet meer."], ["de hele kaas", "Zelfs de gaten zijn weg."], ["de pot aardbeienjam", "De pot is zo schoon dat ik mezelf erin zie."],
	["het brood van de bakker", "Ook de korst. Wie eet er nou korst?"], ["de pan soep", "De lepel is ook op."], ["de tros bananen", "Met schil. Dat is verdacht."], ["mijn boterham", "Er zat een briefje op: NIET OPETEN. Dat is ook weg."]]
## Wat Reiger zegt als het botst. De volgorde is die van de film.
const KEYS: Array[String] = ["geit.plek", "kat.plek", "geit.doet", "kat.doet", "licht", "weer", "geluid", "geit.wakker", "kat.wakker"]
const PLEKNAAM := {"fontein": "bij de fontein", "cafe": "voor het café", "toren": "bij de toren", "cel": "bij de telefooncel"}
const DOETNAAM := {"zit": "zat", "staat": "stond", "slaapt": "sliep", "danst": "danste"}

static func feiten(ids: Array, van_jou := false) -> Dictionary:
	var f := {}
	for id: String in ids:
		var wat: Dictionary = ALLE[id][3].duplicate()
		if van_jou and ALLE[id].size() > 4: wat.merge(ALLE[id][4])
		for k: String in wat: f.get_or_add(k, {}).get_or_add(wat[k], []).append(id)
	return f

## Alles wat botst: [{"wat": "geit.plek", "een": ["fontein", "fontein_samen", "jij"], "ander": ["toren", "toren_geit", "geit"]}]
static func botst(jij: Array, geit: Array) -> Array:
	var fj := feiten(jij, true)
	var fg := feiten(geit)
	var uit: Array = []
	for k in KEYS:
		var w: Array = []
		for v: String in fj.get(k, {}): w.append([v, fj[k][v][0], "jij"])
		for v: String in fg.get(k, {}): if not w.any(func(q: Array) -> bool: return q[0] == v): w.append([v, fg[k][v][0], "geit"])
		if k == "geluid":                                       # de klok en een meeuw kun je allebei horen: dat past. Alleen "doodstil" botst met een geluid
			if not w.any(func(q: Array) -> bool: return q[0] == "stil"): continue
			w.sort_custom(func(x: Array, y: Array) -> bool: return x[0] == "stil" and y[0] != "stil")
		if w.size() > 1:
			# dezelfde twee zinnen zeggen maar een keer dat ze botsen (wie ergens anders zit, doet ook iets anders)
			if uit.any(func(q: Dictionary) -> bool: return q["een"][1] == w[0][1] and q["ander"][1] == w[1][1]): continue
			uit.append({"wat": k, "een": w[0], "ander": w[1]})
	return uit

static func drietallen(rij: Array) -> Array:
	var uit: Array = []
	for a in rij.size(): for b in range(a + 1, rij.size()): for c in range(b + 1, rij.size()): uit.append([rij[a], rij[b], rij[c]])
	return uit

## Een ronde: wat Geit koos, en de vijf zinnen waar jij uit kiest. Er past altijd een drietal, en nooit meer dan drie.
static func ronde(vorige: Array = []) -> Dictionary:
	var bij := {"waar": [], "wat": [], "weer": [], "hoor": []}
	for id: String in ALLE: bij[ALLE[id][0]].append(id)
	for poging in 400:
		var geit: Array = [bij["waar"][randi() % bij["waar"].size()], (bij["wat"] + bij["weer"])[randi() % 10], bij["hoor"][randi() % 4]]
		if not botst(geit, []).is_empty() or geit.any(func(id: String) -> bool: return id in vorige): continue
		var rest: Array = ALLE.keys().filter(func(id: String) -> bool: return not id in geit)
		rest.shuffle()
		var jij: Array = []
		var n := {"waar": 0, "wat": 0, "weer": 0, "hoor": 0}
		for id: String in rest:
			var s: String = ALLE[id][0]
			if jij.size() < 5 and n[s] < (2 if s != "wat" else 1):
				jij.append(id)
				n[s] += 1
		if randi() % 2 == 0:                                            # soms mag je letterlijk hetzelfde zeggen als zij
			jij[randi() % 5] = geit[randi() % 3]
		var goed := drietallen(jij).filter(func(d: Array) -> bool: return botst(d, geit).is_empty())
		if goed.size() >= 1 and goed.size() <= 3 and jij.filter(func(id: String) -> bool: return ALLE[id][0] == "waar").size() >= 1: return {"geit": geit, "jij": jij, "goed": goed}
	return {"geit": ["toren_geit", "sterren", "stil"], "jij": ["cafe_kat", "zon", "maan", "klok", "slaap_geit"], "goed": []}

static func zegt_reiger(b: Dictionary) -> String:
	var a: String = b["een"][0]
	var c: String = b["ander"][0]
	var wie := "Geit" if str(b["wat"]).begins_with("geit") else "De kat"
	match str(b["wat"]).get_slice(".", 1) if str(b["wat"]).contains(".") else str(b["wat"]):
		"plek": return "%s was %s en %s. Tegelijk. Dat is veel %s." % [wie, PLEKNAAM[a], PLEKNAAM[c], "Geit" if wie == "Geit" else "kat"]
		"doet": return "%s %s en %s. Tegelijk. Dat wil ik zien." % [wie, DOETNAAM[a], DOETNAAM[c]]
		"licht": return "De zon scheen, en je zag de sterren. Wie had het licht aan?"
		"weer": return "Het regende, en het was droog. Dan had je een halve paraplu nodig."
		"geluid": return "Het was doodstil, en je hoorde %s. Wat is het nou?" % {"klok": "de klok", "meeuw": "een meeuw", "toeter": "een toeter"}[a if a != "stil" else c] if "stil" in [a, c] else "De een hoorde %s, de ander %s. Wie heeft er sokken in zijn oren?" % [{"klok": "de klok", "meeuw": "een meeuw", "toeter": "een toeter"}[a], {"klok": "de klok", "meeuw": "een meeuw", "toeter": "een toeter"}[c]]
		"wakker": return "%s sliep, en hoorde of zag toch van alles. Knap." % wie
	return "Dat botst."
