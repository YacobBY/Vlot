# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De hal van het hotel, recht van voren. In het midden de grote trap met zijn rode loper, en erboven het hoge raam met de haven; links de lift en de bagage, rechts de balie met de bel en het sleutelbord erboven.
##   hal.gd  wand, raam, trap, vloer en het licht      spul.gd  alles wat los is      vel.gd  het doek      rijen.gd  de kleuren
## Standen (zet_beeld): `sleutels` is "sleutels#weinig", "sleutels#weg" of "sleutels#alle"; `koffers` is er eerst niet ("niets"), en dan "koffers#berg"; `lift` is "lift#dicht" of "lift#open".
const Hal := preload("hal.gd")
const Spul := preload("spul.gd")
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const NUL := Vector2i(135, Hal.VLOER)        ## de pixel van voxel (0, 0, 0)

## Een plek op de vloer in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - NUL.y
	var q := (px - NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
## Wie ergens achter of bovenop staat: hij hangt in beeld op rij `py`, en telt mee alsof hij op rij `rij` staat.
static func _op(px: float, py: float, rij: float, kijkt := 0) -> Array: return _v(px, rij) + [kijkt, (rij - py) / 2.0]
static func _verstop(id_: String, px: float, py: float) -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	return {
		"naam": "De hal van het hotel", "gebied": "monding", "binnen": true, "geluid": "hal", "grond": "steen",
		"vloer": [[112, 246], [180, 246], [188, 264], [262, 264], [262, 334], [18, 334], [18, 310], [112, 310]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		# het maatje is Enzo: hij hangt aan de vrije haak van de kapstok (zijn poten zitten 56 pixels boven zijn voetpunt)
		"staan": {"speler": _sta(152, 308, 2), "maatje": _op(102, 302, 316, 0), "gast": _sta(152, 260, 0), "balie": _sta(212, 276, 2), "naast": _sta(104, 326, 0),
			"zeehond": _op(232, 208, 240, 3), "trap": _op(126, 188, 206, 0), "lift": _op(34, 206, 207, 0)},
		"eigen_zit": ["maatje", "zeehond", "trap", "lift", "balie", "naast"],
		"uitgangen": [{"id": "gracht", "naar": "gracht", "vlak": [104, 318, 62, 40], "loop": _v(135, 326), "richting": "voor"}],
		"grapjes": [
			{"id": "bel", "ding": "bel", "vlak": [192, 176, 36, 36], "geluid": "belletje", "doet": [{"beeld": "bel#1", "ms": 160}, {"beeld": "bel#0", "ms": 120}, {"beeld": "bel#1", "ms": 420}, {"deeltjes": "noot"}, {"beeld": "bel#0", "ms": 100}]},
			{"id": "lift", "ding": "lift", "geluid": "belletje", "doet": [{"beeld": "lift#kier", "ms": 260}, {"beeld": "lift#open", "ms": 1500}, {"beeld": "lift#kier", "ms": 260}, {"geluid": "klap"}, {"beeld": "lift#dicht", "ms": 100}]},
			{"id": "klokken", "ding": "klokken", "vlak": [196, 48, 72, 36], "geluid": "tik", "doet": [{"beeld": "klokken#1", "ms": 120}, {"beeld": "klokken#2", "ms": 120}, {"beeld": "klokken#3", "ms": 120}, {"beeld": "klokken#1", "ms": 120}, {"beeld": "klokken#2", "ms": 120}, {"beeld": "klokken#3", "ms": 160}, {"beeld": "klokken#0", "ms": 100}]},
			{"id": "schilderij", "ding": "schilderij", "geluid": "plons", "doet": [{"beeld": "schilderij#1", "ms": 500}, {"beeld": "schilderij#2", "ms": 1100}, {"beeld": "schilderij#1", "ms": 400}, {"beeld": "schilderij#0", "ms": 100}]},
			{"id": "koffertje", "ding": "koffertje", "vlak": [10, 214, 46, 40], "geluid": "klik", "doet": [{"beeld": "koffertje#1", "ms": 1000}, {"geluid": "klap"}, {"beeld": "koffertje#0", "ms": 400}, {"beeld": "koffertje#2", "ms": 900}, {"beeld": "koffertje#0", "ms": 100}]},
			{"id": "bureaulamp", "ding": "bureaulamp", "vlak": [234, 168, 36, 38], "geluid": "klik", "doet": [{"beeld": "bureaulamp#1", "ms": 500}, {"geluid": "klik"}, {"beeld": "bureaulamp#0", "ms": 200}]}],
		"verstop": [_verstop("onder_aan_de_trap", 130, 252), _verstop("bij_de_balie", 200, 272), _verstop("bij_de_koffers", 112, 312), _verstop("op_de_loper", 126, 330), _verstop("rechts_vooraan", 226, 318)],
	}

static var _doek: Image = null

static func _beeld() -> Image:
	if _doek == null:
		var v := Hal.teken()
		_sleutelbord(v)
		_schaduwen(v)
		_doek = v.beeld(Hal.licht)
	return _doek

func bouw_boven() -> void:
	maat(270, BOVEN)
	_laag.fill(MUUR)
	_plak(_beeld().get_region(Rect2i(0, 0, 270, Hal.UP)), 0, 0, MUUR)

func bouw() -> void:
	maat(270, 360, NUL)
	_plak(_beeld().get_region(Rect2i(0, Hal.UP, 270, 360)), 0, 0, GROND)
	platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	# --- aan de wand
	for s: String in ["dicht", "kier", "open"]: _maak("lift#" + s, "lift", {"stand": s})
	_los("lift", ["lift#dicht"], 205, {"ver": true})
	for k in 4: _maak("klokken#%d" % k, "klokken", {"beeld": k})
	_los("klokken", ["klokken#0"], 205, {"ver": true})
	for k in 3: _maak("schilderij#%d" % k, "schilderij", {"beeld": k})
	_los("schilderij", ["schilderij#0"], 205, {"ver": true})
	for s: String in ["weinig", "weg", "alle"]: _maak("sleutels#" + s, "sleutels", {"stand": s})
	_los("sleutels", ["sleutels#weinig"], 205, {"ver": true})
	for k in 4: _maak("stof#%d" % k, "stof", {"beeld": k})
	_los("stof", ["stof#0", "stof#1", "stof#2", "stof#3"], 236, {"ms": 520})
	# --- de balie, met wat erop staat
	_maak("balie", "balie")
	_los("balie", ["balie"], 254)
	for k in 2: _maak("bel#%d" % k, "bel", {"beeld": k})
	_los("bel", ["bel#0"], 255)
	for k in 2: _maak("bureaulamp#%d" % k, "bureaulamp", {"beeld": k})
	_los("bureaulamp", ["bureaulamp#0"], 255)
	_maak("bord", "bord")
	_los("bord", ["bord"], 256)
	# --- de bagage
	_maak("kar", "kar")
	_los("kar", ["kar"], 294)
	for k in 3: _maak("koffertje#%d" % k, "koffertje", {"beeld": k})
	_los("koffertje", ["koffertje#0"], 295)
	_maak("koffers#berg", "koffers")
	_los("koffers", ["niets"], 303)
	_maak("kapstok", "kapstok")
	_los("kapstok", ["kapstok"], 314)
	vooraan("palm", 262, 366)

func _maak(als: String, naam: String, p := {}) -> void: platen[als] = _plaat(naam, p)

## Een los ding. Zijn platen zijn al op hun plek getekend, met pixel (0, 0) van de plek als voetpunt; `rij` zegt hoe ver naar voren het staat.
func _los(id_: String, beelden: Array, rij: float, op := {}) -> void:
	var w := _v(NUL.x, rij)
	for naam: String in platen.keys():
		if naam == id_ or naam.begins_with(id_ + "#"):
			var q: Art.Plaat = platen[naam]
			platen[naam] = Art.Plaat.new(q.img, q.dx - NUL.x, q.dy - int(rij))
	dingen.append({"id": id_, "plaat": beelden[0], "x": w[0], "z": w[1], "y": 0, "d": 0, "ver": op.get("ver", false), "beeld": beelden, "ms": op.get("ms", 0), "lus": beelden.size() > 1})

# ------------------------------------------------------------------ wat vast aan de wand zit

## Het sleutelbord: een bak van hout met achttien haakjes, elk met een leeg koperen plaatje.
static func _sleutelbord(v: Vel) -> void:
	var q := Spul.SLEUTELBORD
	for y in range(q.position.y - 4, q.end.y + 3):
		for x in range(q.position.x - 3, mini(270, q.end.x + 3)):
			var rand := mini(mini(x - q.position.x + 3, q.end.x + 2 - x), mini(y - q.position.y + 4, q.end.y + 2 - y))
			if rand < 3: v.zet(x, y, R.HOUT, [2.0, 2.6, 4.6][rand] + (0.8 if x < q.get_center().x and rand < 2 else 0.0))
			else: v.zet(x, y, R.HOUT, 5.6 + (0.6 if posmod(x - q.position.x - 4, 10) == 0 else 0.0) + (1.0 if y < q.position.y + 2 else 0.0))
	for i in 18:
		var x := q.position.x + 9 + i % 6 * 10
		var y := q.position.y + 5 + i / 6 * 14
		for a in range(-2, 3): v.zet(x + a, y, R.GOUD, 2.4)
		for a in range(-2, 3): v.zet(x + a, y + 1, R.GOUD, 3.4)
		v.zet(x, y + 3, R.GOUD, 1.6)
		v.zet(x + 1, y + 4, R.GOUD, 2.6)

## Onder en links van wat er staat is het donkerder.
static func _schaduwen(v: Vel) -> void:
	for x in 270:
		for y in range(Hal.VLOER, Hal.VLOER + 6): v.tint(x, y, 1.9 - (y - Hal.VLOER) * 0.3)
	for q: Array in [[228, 256, 60, 9], [30, 295, 36, 6], [126, 238, 74, 5]]:
		for y in range(q[1] - q[3], q[1] + q[3] + 1):
			for x in range(q[0] - q[2], mini(270, q[0] + q[2] + 1)):
				var af := Vector2((x + 0.5 - q[0]) / float(q[2]), (y + 0.5 - q[1]) / float(q[3])).length()
				if af < 1.0 and y > 232: v.tint(x, y, 0.9 if af > 0.74 else 1.7)
	for q: Array in [[8, 36, 54, 76], [194, 52, 262, 82], [193, 88, 262, 146]]:        # de slagschaduw van wat aan de wand hangt
		for y in range(q[1], q[3]): for x in range(q[0], q[2]): v.tint(x, y, 0.8)
