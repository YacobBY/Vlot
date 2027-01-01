# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De keuken van Das (verhaal 1, hoofdstukje 3). Links de haard van veldkeien: op het vuur staat wat er op het bordje staat, een pan of een pen.
## Rechts het raam op de heuvel, de lepels, en de deur naar de tuin met de mat ervoor. Vooraan links de lange tafel.
const Licht := preload("res://texturen/licht.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")
const Tex := preload("res://plekken/dashuis/texturen.gd")
const O := Vector2i(96, 148)

const HAARD := [0, 23]
const TAFEL := [53, 76]
const DEUR := 67                 ## waar het gat van de deur begint, langs de rechter muur

func gegevens() -> Dictionary:
	return {
		"naam": "Het huis van Das", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": [[30, 20], [52, 20], [62, 10], [84, 10], [108, 34], [126, 56], [120, 72], [104, 94], [84, 108], [70, 104], [68, 48], [30, 50]],
		"staan": {"speler": [100, 84, 2], "maatje": [106, 62, 3], "das": [46, 36, 0], "mat": [75, 15, 3], "vos": [98, 32, 3]},
		"uitgangen": [{"id": "deur", "naar": "dorpstuin", "vlak": [226, 145, 36, 86], "loop": [75, 15], "richting": "deur"}],
		"grapjes": [
			{"id": "lepels", "ding": "lepels", "vlak": [180, 96, 38, 60], "geluid": "belletje", "doet": b_("lepels", [[1, 150], [2, 150], [1, 170], [2, 200], [1, 240], [0, 100]]) + [{"deeltjes": "noot"}]},
			{"id": "klok", "ding": "klok", "vlak": [223, 70, 42, 70], "geluid": "koekoek", "doet": b_("klok", [[2, 700], [3, 900], [2, 300], [0, 100]]),
				"derde": [{"geluid": "koekoek"}] + b_("klok", [[2, 500], [3, 900], [4, 1100], [5, 1600], [4, 700], [3, 500], [2, 300], [0, 100]])},
			{"id": "laarzen", "ding": "laarzen", "geluid": "kwaak", "doet": b_("laarzen", [[1, 420], [2, 400], [3, 360], [2, 200], [3, 420], [2, 260], [1, 240], [0, 100]]),
				"derde": b_("laarzen", [[1, 260], [2, 260]]) + [{"geluid": "boing"}] + b_("laarzen", [[4, 420], [2, 300], [3, 600], [1, 260], [0, 100]])},
			{"id": "gordijn", "ding": "gordijn", "vlak": [132, 160, 38, 46], "geluid": "piep", "doet": b_("gordijn", [[1, 500], [2, 420], [3, 260], [2, 200], [3, 260], [2, 380], [1, 260], [0, 100]])},
			{"id": "ketel", "ding": "ketel", "geluid": "fluitketel", "doet": b_("ketel", [[1, 140], [2, 140], [1, 140], [2, 140], [1, 140], [2, 180], [0, 100]])},
			{"id": "mand", "ding": "mand", "geluid": "ritsel", "doet": b_("mand", [[1, 500], [2, 800], [1, 260], [0, 100]]),
				"derde": b_("mand", [[1, 400], [2, 500], [3, 1300], [2, 400], [1, 240], [0, 100]])},
			{"id": "ton", "ding": "ton", "vlak": [175, 162, 42, 60], "geluid": "boing", "doet": b_("ton", [[1, 140], [2, 700], [1, 160], [0, 100]])}],
		"verstop": [
			{"id": "bij_haard", "x": 30, "z": 44, "y": 0, "achter": ""},
			{"id": "onder_tafel", "x": 68, "z": 82, "y": 0, "achter": ""},
			{"id": "bij_deur", "x": 86, "z": 12, "y": 0, "achter": ""},
			{"id": "bij_mand", "x": 118, "z": 66, "y": 0, "achter": ""},
			{"id": "bij_ton", "x": 62, "z": 14, "y": 0, "achter": "ton"}],
	}

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func _kamer() -> void:
	kamer("eigen/wand", "planken", {"hoog": 400})

func bouw() -> void:
	maat(270, 360, O)
	lucht("dag", 150)
	wolk(150, 92, 20, 4)
	verte("eigen/uitzicht", Tex.ONDER, Tex.ONDER)
	_kamer()
	gat("z", 23, 22, 24, 27, {"ruit": [2, 2], "lijst": Palet.WITHOUT[1]})
	gat("z", DEUR, 0, 15, 34, {"vorm": "boog", "lijst": Palet.HOUT[4]})
	vlak(vak(18, 3, 32, 45), "eigen/haardsteen")
	vlak(ovaal(Tex.KLEED.x, Tex.KLEED.y, Tex.KLEED_R, Tex.KLEED_R), "eigen/kleed", {})
	# --- de haard, en wat erop staat
	zet("haard", HAARD[0], HAARD[1], {"los": false})
	ding("vuur", "vuur", HAARD[0], HAARD[1], 4, {"p": {"zonder_rand": true}, "ms": 150, "d": 14, "blok": false, "schaduw": false})
	ding("pan", "pan", HAARD[0] + 11, HAARD[1], 4, {"y": 22, "d": 6, "ms": 240, "blok": false, "schaduw": false})
	beeldje("pan#dicht", "pan", {"dicht": true})
	ding("pen", "pen", HAARD[0] + 11, HAARD[1], 1, {"y": 22, "d": 6, "blok": false})
	ding("damp", "damp", HAARD[0] + 11, HAARD[1], 4, {"y": 35, "d": 9, "ms": 260, "blok": false})
	ding("ketel", "ketel", HAARD[0] + 18, HAARD[1] - 16, 3, {"y": 22, "d": 8, "lus": false, "blok": false, "schaduw": false})
	ding("laarzen", "laarzen", 25, 43, 5, {"lus": false, "blok": false})
	# --- de rechter muur
	zet("toog", 21, 1, {"los": false})
	ding("gordijn", "gordijntje", 37, 10, 4, {"als": "gordijn", "y": 1, "d": 12, "lus": false, "blok": false, "schaduw": false})
	ding("lepels", "lepels", 51, 1, 3, {"y": 25, "ver": true, "lus": false})
	zet("bosjes", 23, 1, {"y": 64, "ver": true})
	ding("klok", "klok", DEUR + 10, 1, 2, {"y": 52, "ver": true, "ms": 620})
	for i in [2, 3, 4, 5]: beeldje("klok#%d" % i, "klok", {"beeld": i})
	ding("deur", "deur", DEUR, 0, 1, {"d": 1, "als": "deur", "blok": false, "schaduw": false})
	platen["deur#dicht"] = platen["deur#0"]
	beeldje("deur#open", "deur", {"open": true})
	ding("ton", "ton", 56, 7, 4, {"lus": false})
	# --- links
	zet("bordenkast", 0, 45, {"los": false})
	# --- op de vloer
	ding("mat", "deurmatje", 75, 12, 1, {"d": -30, "schaduw": false, "blok": false})
	ding("tafel", "tafel", TAFEL[0], TAFEL[1], 1)
	ding("wafel", "wafel", TAFEL[0], TAFEL[1], 1, {"blok": false})
	ding("mand", "mand", 138, 58, 4, {"lus": false})
	na_grond(_zonvlek)
	# --- licht
	lichtje(20, 23, 10, 96, Palet.VUUR)
	lichtje(34, 24, 0, 84, Palet.VUUR)
	Kleur.minder(self)

## De zon valt door het raam op de vloer: vier lichte vakken, met de schaduw van de spijlen ertussen.
func _zonvlek() -> void:
	if avond: return
	for y in h:
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var v := voxel(x, y)
			var hoog := v.y / 0.80                                  # hoe hoog ging de straal door het raam, en waar
			var fa := (v.x - 24.0 + (hoog - 22.0) * 0.10) / 22.0
			var fy := (hoog - 23.0) / 25.0
			if fa < 0.0 or fa > 1.0 or fy < 0.0 or fy > 1.0 or absf(fa - 0.5) < 0.035 or absf(fy - 0.5) < 0.04: continue
			punt(x, y, Palet.GEEL[0], 0.55)

## Een lange telefoon ziet nog een stuk dak, en de schoorsteen loopt door.
func bouw_boven() -> void:
	maat(270, BOVEN, O + Vector2i(0, BOVEN))
	_kamer()
	_teken_muren()
	var q := _plaat("haard", {})
	var p := pixel(HAARD[0], HAARD[1])
	_plak(q.img, p.x + q.dx, p.y + q.dy, SPUL)
	if avond: _maak_avond()
