# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De werkkamer van burgemeester Reiger: hoog, deftig en net iets te netjes. Alles staat recht en twee aan twee; alleen in de la van de kast, en voor de haard,
## is iets wat hij liever niet laat zien. Het gordijn begint open (`gordijn#1`); gaat het dicht (`gordijn#0`), verberg dan ook `zon`.
const Mo := preload("res://plekken/burgemeester/modellen.gd")
const T := preload("res://plekken/burgemeester/texturen.gd")
const Hulp := preload("res://plekken/telefooncel/hulp.gd")
const Penseel := preload("res://tas/penseel.gd")
const O := Vector2i(135, 120)
const RAAM := [43.0, 10.0, 15.0, 36.0]
const KAST := 14                             ## hier begint de kast, langs z
const HAARD := 5                             ## en hier de haard, langs x
const BUREAU := Vector2i(30, 34)

static func _v(px: float, py: float) -> Array:
	var s := py - O.y
	var q := (px - O.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 140, 308, 2], ["maatje", 82, 304, 0], ["gast", 218, 308, 3]]: staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	staan["reiger"] = [60, 23, 3]
	staan["kast"] = [24, 33, 2]
	staan["haard"] = [22, 19, 1]
	var om := func(id_: String) -> Array: return [{"beeld": id_ + "#1", "ms": 1100}, {"beeld": id_ + "#0", "ms": 100}]
	return {
		"naam": "De werkkamer van de burgemeester", "gebied": "praatum", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[18, 14], [64, 11], [76, 18], [95, 35], [135, 75], [75, 135], [35, 95], [18, 74]],
		"staan": staan, "eigen_zit": ["reiger", "kast", "haard"],
		"uitgangen": [{"id": "gang", "naar": "praatplein", "vlak": [0, 290, 40, 60], "loop": _v(24, 312), "richting": "links"}],
		"grapjes": [
			{"id": "stempel", "ding": "stempel", "vlak": [146, 164, 44, 36], "geluid": "bonk", "doet": [{"beeld": "stempel#1", "ms": 300}, {"beeld": "stempel#0", "ms": 260}, {"geluid": "bonk"}, {"beeld": "stempel#1", "ms": 260}, {"beeld": "stempel#0", "ms": 200}, {"geluid": "bonk"}, {"beeld": "stempel#1", "ms": 700}, {"beeld": "stempel#0", "ms": 100}]},
			{"id": "viskom", "ding": "viskom", "vlak": [64, 90, 36, 36], "geluid": "plop", "doet": [{"beeld": "viskom#4", "ms": 1600}, {"beeld": "viskom#0", "ms": 100}],
				"derde": [{"beeld": "viskom#4", "ms": 500}, {"beeld": "viskom#2", "ms": 260}, {"beeld": "viskom#4", "ms": 400}, {"beeld": "viskom#2", "ms": 260}, {"geluid": "plop"}, {"deeltjes": "druppel"}, {"beeld": "viskom#4", "ms": 900}, {"beeld": "viskom#0", "ms": 100}]},
			{"id": "portret1", "ding": "portret1", "vlak": [13, 48, 36, 60], "geluid": "krak", "doet": om.call("portret1")},
			{"id": "portret2", "ding": "portret2", "vlak": [53, 28, 36, 58], "geluid": "krak", "doet": om.call("portret2")},
			{"id": "portret3", "ding": "portret3", "vlak": [93, 8, 36, 58], "geluid": "krak", "doet": om.call("portret3")},
			{"id": "sokken", "ding": "sokken", "vlak": [133, 76, 50, 50], "geluid": "doek", "doet": [{"beeld": "sokken#1", "ms": 260}, {"beeld": "sokken#0", "ms": 240}, {"beeld": "sokken#1", "ms": 260}, {"beeld": "sokken#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_de_kast", "x": 22, "z": 54, "y": 0, "achter": ""},
			{"id": "bij_de_haard", "x": 36, "z": 14, "y": 0, "achter": ""},
			{"id": "onder_het_raam", "x": 56, "z": 12, "y": 0, "achter": ""},
			{"id": "op_het_kleed", "x": 72, "z": 72, "y": 0, "achter": ""},
			{"id": "achter_het_bureau", "x": 46, "z": 28, "y": 0, "achter": ""}],
	}

func _huis() -> void:
	kamer("eigen/wand", "eigen/parket", {"hoog": 400})

func bouw_boven() -> void:
	maat(270, BOVEN, O + Vector2i(0, BOVEN))
	lucht("dag", BOVEN)
	_huis()
	maak_af()

func bouw() -> void:
	maat(270, 360, O)
	_buiten()
	_huis()
	gat("z", RAAM[0], RAAM[1], RAAM[2], RAAM[3], {"ruit": [2, 3], "lijst": Mo.MARMER[1]})
	vlak(vak(T.TAPIJT[0], T.TAPIJT[1], T.TAPIJT[2] - 0.5, T.TAPIJT[3] - 0.5), "eigen/tapijt")
	# --- links: de voorouders, en de kast met de la
	for i in 3: ding("portret%d" % (i + 1), "portret", 0, 45 - i * 20, 2, {"y": 35, "ver": true, "lus": false, "als": "portret%d" % (i + 1), "p": {"nr": i}})
	zet("kast", 0, KAST, {"blok": [0, KAST - 1, 15, KAST + 39]})
	ding("la", "la", 12, KAST + 12.5, 2, {"y": 11, "lus": false, "schaduw": false, "blok": false, "d": 12})
	zet("kandelaar", 6, KAST + 4, {"y": 21, "d": 30, "p": {"nacht": avond}})
	zet("kandelaar", 6, KAST + 34, {"y": 21, "d": 30, "p": {"nacht": avond}})
	ding("viskom", "viskom", 7, KAST + 19, 4, {"y": 21, "d": 30, "ms": 620})
	beeldje("viskom#4", "viskom", {"beeld": 4})
	# --- rechts: de haard, en het raam
	zet("haard", HAARD, 0)
	ding("vuur", "vuur", HAARD + 6, 3, 4, {"y": 1, "ver": true, "ms": 150})
	zet("pendule", HAARD + 8, 4, {"y": 30, "d": 30})
	zet("kandelaar", HAARD + 2, 4, {"y": 30, "d": 30, "p": {"nacht": avond}})
	zet("kandelaar", HAARD + 26, 4, {"y": 30, "d": 30, "p": {"nacht": avond}})
	ding("sokken", "sokken", HAARD - 3, 9, 2, {"y": 9, "d": 30, "lus": false})
	ding("zon", "zon", RAAM[0], 0, 1, {"ver": true})
	ding("gordijn", "gordijn", 37, 0, 2, {"y": 1, "ver": true, "lus": false})
	dingen[-1].merge({"plaat": "gordijn#1", "beeld": ["gordijn#1"]}, true)
	for q: Array in [[8, 69], [69, 8]]:
		zet("bolboom", q[0], q[1], {"los": true})
		blok.append([q[0] - 5, q[1] - 5, q[0] + 6, q[1] + 6])
	# --- het bureau
	zet("bureau", BUREAU.x, BUREAU.y, {"los": true})
	zet("potloden", BUREAU.x + 17, BUREAU.y + 2, {"y": 16, "d": 30, "los": true, "schaduw": false, "blok": false})
	zet("inktpot", BUREAU.x + 29, BUREAU.y + 4, {"y": 16, "d": 30, "los": true})
	zet("papier", BUREAU.x + 16, BUREAU.y + 7, {"y": 16, "d": 30, "los": true, "schaduw": false, "blok": false})
	ding("wetboek", "wetboek", BUREAU.x + 3, BUREAU.y + 5, 1, {"als": "wetboek", "y": 16, "d": 32, "schaduw": false, "blok": false})
	ding("stempel", "stempel", BUREAU.x + 29, BUREAU.y + 9, 2, {"y": 16, "d": 34, "lus": false, "schaduw": false, "blok": false})
	vooraan("koord", 250, 356)
	vooraan("koord", 20, 356, {"om": true})
	lichtje(HAARD + 13, 8, 8, 130, Palet.VUUR)
	lichtje(6, KAST + 4, 32, 30)
	lichtje(6, KAST + 34, 32, 30)

## Door het raam: de klokkentoren, waar hij niets van weet.
func _buiten() -> void:
	lucht([Color("#B3C2E6"), Color("#CCCCE6"), Color("#E6D3DC"), Color("#F8DBCB"), Color("#FFE2B6")], 200, {"avond": "avond"})
	var t := Penseel.new(50, 110)                            # linksboven op pixel (214, 70)
	var k := {"toon": 0, "glad": true, "lijn": false}
	var B := [Color("#F0B58F"), Color("#E39F7B"), Color("#D28A6C")]
	t.bk(0, 66, 50, 110, [Color("#F2CF8E")], k)
	t.vh([[0, 66], [8, 52], [22, 52], [30, 66]], [Color("#E08E78")], k)
	t.vh([[30, 72], [38, 58], [50, 58], [50, 74]], [Color("#8AA2B6")], k)
	t.bk(6, 72, 12, 80, [Color("#FFF6DC")], k)
	t.bk(18, 72, 24, 80, [Color("#FFF6DC")], k)
	t.bk(14, 30, 30, 66, [B[1]], k)
	t.bk(14, 30, 19, 66, [B[2]], k)
	t.bk(12, 28, 32, 31, [Hulp.CREME[0]], k)
	t.vh([[10, 28], [34, 28], [22, 10]], [Color("#8AA2B6")], k)
	t.vh([[10, 28], [18, 28], [22, 10]], [Color("#6F879F")], k)
	t.ov(23, 42, 6.6, 6.6, [Hulp.MESSING[3]], k)
	t.ov(23, 42, 5.4, 5.4, [Color("#FFFDF6")], k)
	t.st([[23, 38.4], [23, 42], [26, 43.4]], 1.2, [Hulp.OOG], k)
	var img := t.klaar(false)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5 or 214 + x >= b: continue
			punt(214 + x, 70 + y, c.lerp(Color("#FFE2B6"), 0.14))
			_laag[(70 + y) * b + 214 + x] = VERTE
