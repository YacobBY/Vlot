# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het cafe van Geit van binnen. Links een lange bar met de kassa waar de kat op slaapt, rechts het grote raam met het plein en de telefooncel.
## Dwars door de zaak, van muur tot muur, hangt een touw met alles eraan wat Geit niet kwijt wil. Midden vooraan is ruimte.
const Mo := preload("res://plekken/geitcafe/modellen.gd")
const Hulp := preload("res://plekken/telefooncel/hulp.gd")
const Penseel := preload("res://tas/penseel.gd")
const O := Vector2i(126, 118)
const RAAM := [16.0, 12.0, 28.0, 24.0]
const DEUR := [50.0, 12.0, 15.0, 21.0]
const BAR := Vector2i(14, 8)
const RECHTS := Vector2i(82, 34)            ## de tafel rechts, en links
const LINKS := Vector2i(44, 84)
const TOUW := Vector2i(4, 26)               ## linksboven van de plaat van het touw, in beeldpunten

static func _v(px: float, py: float) -> Array:
	var s := py - O.y
	var q := (px - O.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 140, 300, 2], ["maatje", 80, 298, 0], ["gast", 218, 302, 3], ["bar", 128, 224, 2], ["deur", 222, 198, 3]]:
		staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	staan["geit"] = [3, 17, 0]
	return {
		"naam": "Het café van Geit", "gebied": "praatum", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[176, 162], [246, 196], [238, 206], [196, 206], [168, 214], [160, 240], [170, 262], [214, 282], [248, 300], [248, 328], [30, 328], [30, 298], [84, 284], [104, 262], [100, 214], [150, 206]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["geit", "bar", "deur"],
		"uitgangen": [{"id": "deur", "naar": "praatplein", "vlak": [224, 100, 38, 84], "loop": _v(236, 198), "richting": "deur"}],
		"grapjes": [
			{"id": "touw", "ding": "touw", "vlak": [60, 44, 100, 36], "geluid": "belletje", "doet": [{"beeld": "touw#2", "ms": 260}, {"beeld": "touw#0", "ms": 90}, {"beeld": "touw#3", "ms": 260}, {"beeld": "touw#0", "ms": 90}, {"geluid": "belletje"}, {"beeld": "touw#2", "ms": 220}, {"beeld": "touw#0", "ms": 100}]},
			{"id": "kat", "ding": "kat", "vlak": [28, 116, 56, 60], "geluid": "ting", "doet": [{"beeld": "kat#2", "ms": 1300}, {"geluid": "klik"}, {"beeld": "kat#0", "ms": 100}],
				"derde": [{"beeld": "kat#2", "ms": 260}, {"beeld": "kat#0", "ms": 160}, {"geluid": "ting"}, {"beeld": "kat#2", "ms": 260}, {"beeld": "kat#0", "ms": 160}, {"geluid": "miauw"}, {"beeld": "kat#2", "ms": 1400}, {"beeld": "kat#0", "ms": 100}]},
			{"id": "tanden", "ding": "mond_vol_tanden", "vlak": [126, 84, 38, 46], "geluid": "klapper", "doet": [{"beeld": "mond_vol_tanden#1", "ms": 130}, {"beeld": "mond_vol_tanden#2", "ms": 130}, {"beeld": "mond_vol_tanden#1", "ms": 130}, {"beeld": "mond_vol_tanden#2", "ms": 130}, {"beeld": "mond_vol_tanden#1", "ms": 130}, {"beeld": "mond_vol_tanden#2", "ms": 260}, {"beeld": "mond_vol_tanden#0", "ms": 100}]},
			{"id": "raam", "ding": "voorbij", "vlak": [168, 68, 48, 56], "geluid": "stap", "doet": [{"beeld": "voorbij#1", "ms": 320}, {"beeld": "voorbij#2", "ms": 320}, {"beeld": "voorbij#3", "ms": 420}, {"beeld": "voorbij#4", "ms": 320}, {"beeld": "voorbij#0", "ms": 100}]},
			{"id": "muis", "ding": "muis", "vlak": [174, 128, 36, 36], "geluid": "piep", "doet": [{"beeld": "muis#1", "ms": 500}, {"beeld": "muis#2", "ms": 1200}, {"deeltjes": "kruimel"}, {"beeld": "muis#1", "ms": 260}, {"beeld": "muis#0", "ms": 100}]},
			{"id": "kopje", "ding": "kopje", "vlak": [206, 188, 40, 36], "geluid": "ting", "doet": [{"hop": 3}, {"deeltjes": "druppel"}]}],
		"verstop": [
			{"id": "bij_tafel_rechts", "x": 72, "z": 56, "y": 0, "achter": ""},
			{"id": "bij_de_krukken", "x": 31, "z": 25, "y": 0, "achter": ""},
			{"id": "bij_de_deur", "x": 46, "z": 8, "y": 0, "achter": ""},
			{"id": "bij_tafel_links", "x": 54, "z": 76, "y": 0, "achter": ""},
			{"id": "midden", "x": 60, "z": 60, "y": 0, "achter": ""}],
	}

func _huis() -> void:
	kamer("eigen/wand", "eigen/tegel", {"hoog": 400})

func bouw_boven() -> void:
	maat(270, BOVEN, O + Vector2i(0, BOVEN))
	lucht("dag", BOVEN)
	_huis()
	maak_af()

func bouw() -> void:
	maat(270, 360, O)
	_buiten()
	_huis()
	gat("z", RAAM[0], RAAM[1], RAAM[2], RAAM[3], {"ruit": [3, 2], "lijst": Hulp.GROEN[2]})
	gat("z", DEUR[0], DEUR[1], DEUR[2], DEUR[3], {"ruit": [1, 1], "lijst": Hulp.GROEN[1], "dik": 2.0})
	na_grond(_zonlicht)
	strooi(["kruim", "kruim2"], ovaal(56, 74, 16, 12), 12, {"zaad": 4, "op": ["eigen"]})
	strooi(["kruim", "kruim2", "blaadje"], ovaal(34, 24, 10, 20), 8, {"zaad": 9, "op": ["eigen"]})
	# --- links: de wand en de bar
	ding("menubord", "menubord", 0, 22, 1, {"y": 20, "ver": true})
	zet("bar", BAR.x, BAR.y, {"d": 10, "los": true, "blok": [0, 0, 26, 62]})
	ding("mond_vol_tanden", "mond_vol_tanden", BAR.x + 6, BAR.y + 2, 3, {"y": Mo.BLAD, "lus": false, "blok": false, "d": 4})
	ding("kat", "kat", BAR.x + 3, BAR.y + 44, 2, {"y": Mo.BLAD, "ms": 1100, "schaduw": false, "blok": false, "d": 4})
	beeldje("kat#2", "kat", {"beeld": 2})
	ding("krukken", "krukken", BAR.x + 18, BAR.y + 10, 1, {"als": "krukken"})
	_schaduw_en_blok("krukkenvorm", BAR.x + 18, BAR.y + 10, {"schaduw": false}, {})
	# --- rechts: raam en deur
	zet("raambank", 14, 0, {"y": 11, "ver": true})
	ding("voorbij", "voorbij", RAAM[0], 0, 5, {"y": RAAM[1], "ver": true, "lus": false})
	zet("deurpaneel", DEUR[0], 0, {"y": 0, "ver": true})
	ding("muis", "muis", 33, 0, 3, {"y": 0, "ver": true, "lus": false})
	# --- de tafels
	for q: Array in [["stoelen", RECHTS, "rechts"], ["stoelen2", LINKS, "links"]]:
		zet("tafel", q[1].x, q[1].y, {"los": true})
		_schaduw_en_blok("tafelvorm", q[1].x, q[1].y, {}, {})
		ding(q[0], "stoelen", q[1].x, q[1].y, 2, {"als": q[0], "lus": false, "p": {"wie": q[2]}, "d": 3})
		dingen[-1].merge({"plaat": q[0] + "#1", "beeld": [q[0] + "#1"]}, true)      # ze beginnen gewoon op de vloer
		_schaduw_en_blok("stoelenvorm", q[1].x, q[1].y, {"schaduw": false}, {"wie": q[2], "beeld": 1})
	ding("taart", "taart", LINKS.x, LINKS.y, 3, {"y": 14, "lus": false, "schaduw": false, "blok": false, "d": 6})
	ding("kopje", "kopje", RECHTS.x + 2, RECHTS.y + 1, 4, {"y": 14, "d": 6, "ms": 300, "schaduw": false, "blok": false})
	# --- het touw hangt voor alles langs
	var q := voxel(TOUW.x, TOUW.y)
	ding("touw", "touw", q.x, q.y, 2, {"lus": false, "d": 150, "schaduw": false, "blok": false})
	for k in [2, 3]: beeldje("touw#%d" % k, "touw", {"beeld": k})
	vooraan("voorplant", 250, 372)
	var l := voxel(208, 84)
	lichtje(l.x, l.y, 0, 120)
	lichtje(RECHTS.x, RECHTS.y, 14, 60)
	if not avond:
		for k in 4: platen["touw#%d@avond" % k] = nachtplaat(platen["touw#%d" % k], TOUW)
		for d in dingen: if d.id == "touw": d["avond"] = "touw#0@avond"

## Buiten: het plein van Praatum laat in de middag, met de rivier erachter en de telefooncel midden voor het raam.
func _buiten() -> void:
	lucht([Color("#B3C2E6"), Color("#CCCCE6"), Color("#E6D3DC"), Color("#F8DBCB"), Color("#FFE2B6")], 190, {"avond": "avond"})
	verte("huizen", 101, 16, {"nevel": 0.25, "zaad": 5, "schuif": 30, "nevelkleur": Color("#FBDDBE") if not avond else Color("#B493BC")})
	var t := Penseel.new(110, 110)                           # linksboven op pixel (156, 60)
	var los := {"toon": 0, "glad": true, "lijn": false}
	t.bk(0, 41, 110, 47, [Color("#9CCBD3")], los)
	t.bk(0, 46, 110, 49, [Color("#E4CBA6")], los)
	t.bk(0, 49, 110, 110, [Color("#F0D9B4")], los)
	for i in 9: t.st([[i * 16 - 20, 50 + i % 3 * 6], [i * 16 + 2, 61 + i % 3 * 6]], 1.0, [Color("#E2C69C")], los)
	# de telefooncel met zijn gouden hoorn
	var P: Array = Hulp.PETROL
	t.bk(24, 65, 42, 68, [Color("#C9BBA6")], los)
	t.bk(26, 30, 40, 66, P, {"toon": 2, "glad": true, "lijn": false})
	t.bk(25, 27, 41, 31, [Hulp.CREME[0]], los)
	t.bk(25, 24, 41, 27, P, {"toon": 3, "glad": true, "lijn": false})
	t.bk(28, 21, 38, 24, P, {"toon": 2, "glad": true, "lijn": false})
	for i in 2:
		for j in 3: t.bk(28 + i * 6, 34 + j * 7, 32 + i * 6, 39 + j * 7, [Color("#FFE9B8")], los)
	t.st([[27, 21], [30, 18.6], [36, 18.6], [39, 21]], 2.2, [Hulp.MESSING[2]], los)
	# door de deur: de fontein
	t.ov(85, 78, 15, 7.5, [Color("#E0D3C6")], los)
	t.ov(85, 75, 15, 7.0, [Color("#FBF1E0")], los)
	t.ov(85, 75, 11, 4.8, [Color("#86C3CF")], los)
	t.bk(82, 65, 88, 75, [Color("#D3C5B8")], los)
	var R := [Color("#8D93A8")]                                 # een stenen reiger op een been
	t.st([[85.5, 65], [85.5, 58]], 1.6, R, los)
	t.ov(86, 55, 4.6, 3.4, R, los)
	t.st([[83.4, 54], [84.4, 49], [82, 46]], 2.2, R, los)
	t.ov(81.6, 45, 2.2, 1.9, R, los)
	t.st([[80, 45.4], [75.6, 46.4]], 1.5, R, los)
	t.st([[75.4, 48], [74.6, 54], [74.6, 72]], 1.4, [Color("#F4FBFA")], los)
	var img := t.klaar(false)
	for y in img.get_height():
		for x in img.get_width():
			var k := img.get_pixel(x, y)
			if k.a < 0.5: continue
			punt(156 + x, 60 + y, k.lerp(Color("#FFE2B6"), 0.16))
			if 156 + x < b: _laag[(60 + y) * b + 156 + x] = VERTE

## De zon valt door het raam en de deur over de tegels.
func _zonlicht() -> void:
	if avond: return
	for py in range(o.y, h):
		for px in b:
			var i := py * b + px
			if _laag[i] != GROND or _sch[_cel[i]] == 1: continue
			var v := voxel(px, py)
			for w: Array in [DEUR, RAAM]:
				var q := Vector2(v.x + 0.10 * v.y, v.y / 1.45) - Vector2(w[0], w[1])
				if q.x < 0.0 or q.y < 0.0 or q.x > w[2] or q.y > w[3]: continue
				var roede: bool = w == RAAM and (fposmod(q.x, 9.33) < 0.9 or absf(q.y - 12.0) < 0.5)
				if not roede: punt(px, py, Color("#FFF3C4"), 0.62)
				elif (px + py) % 2: punt(px, py, Color("#FFF6D2"), 0.22)
