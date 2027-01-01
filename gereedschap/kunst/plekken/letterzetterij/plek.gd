# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/klokkenmaker/basis.gd"
## Een oude drukkerij, recht van voren (voor later, voor elk spel). Een letterkast met precies honderd vakjes vol loden blokjes, een ijzeren handpers met een gouden reiger erop, en voor de ramen
## een lijn met natte vellen. In het midden hangt een groot leeg vel. Een muis liep door de inkt: zijn pootjes gaan over de vloer, langs de kast omhoog, naar het vakje waar hij slaapt.
## In het vijfde laatje ligt een blokje van goud.
##   maten.gd waar alles staat   kamer.gd ramen, muur, kast, vloer en licht   los.gd wat beweegt of opengaat
## Het doek, de kleuren en basis.gd komen uit plekken/klokkenmaker.
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "De letterzetterij", "gebied": "later", "binnen": true, "geluid": "drukkerij", "grond": "steen",
		"vloer": [_v(12, 346), _v(258, 346), _v(258, 284), _v(134, 284), _v(134, 260), _v(66, 260), _v(66, 306), _v(12, 312)],
		"staan": {"speler": _sta(98, 328, 1), "maatje": _sta(150, 306, 0), "drukker": _sta(206, 332, 3), "bij_de_kast": _sta(94, 276, 2)},
		"eigen_zit": ["bij_de_kast"],
		"uitgangen": [{"id": "straat", "naar": "", "vlak": [228, 298, 42, 60], "loop": _v(246, 330), "richting": "rechts", "binnen": _v(200, 328)}],
		"grapjes": [
			{"id": "pers", "ding": "pers", "vlak": [194, 72, 70, 200], "geluid": "pers", "doet": [{"beeld": "pers#dicht", "ms": 900}, {"schud": 1}, {"geluid": "krak"}, {"beeld": "pers#open", "ms": 200}, {"deeltjes": "druppel", "aantal": 3}]},
			{"id": "inkt", "ding": "inkt", "vlak": [0, 234, 62, 62], "geluid": "plak", "doet": [{"beeld": "inkt#1", "ms": 300}, {"beeld": "inkt#0", "ms": 300}, {"beeld": "inkt#1", "ms": 300}, {"beeld": "inkt#0", "ms": 100}]},
			{"id": "vakje", "ding": "vakje", "vlak": [78, 212, 40, 38], "geluid": "la", "doet": [{"beeld": "vakje#open", "ms": 1500}, {"deeltjes": "ster", "aantal": 3}, {"geluid": "klop"}, {"beeld": "vakje#dicht", "ms": 100}]},
			{"id": "muis", "ding": "muis", "vlak": [74, 140, 40, 40], "geluid": "piep", "doet": [{"beeld": "muis#wakker", "ms": 1100}, {"beeld": "muis#0", "ms": 100}]},
			{"id": "vellen", "ding": "vellen", "vlak": [0, 8, 72, 54], "geluid": "papier", "doet": [{"beeld": "vellen#1", "ms": 90}, {"beeld": "vellen#2", "ms": 90}, {"beeld": "vellen#3", "ms": 90}, {"beeld": "vellen#0", "ms": 90}, {"beeld": "vellen#1", "ms": 90}, {"beeld": "vellen#2", "ms": 90}, {"beeld": "vellen#3", "ms": 90}, {"beeld": "vellen#0", "ms": 100}]},
			{"id": "vel", "ding": "vel", "vlak": [77, 8, 116, 82], "geluid": "papier", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_de_kast", 120, 262), _verstop("bij_de_pers", 190, 290), _verstop("bij_de_inkt", 72, 302), _verstop("vooraan", 50, 344), _verstop("vooraan_rechts", 248, 338)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("vellen", Vector2i(135, 60), Los.vellen, _reeks(4), ver)
	_lus("vellen", range(4), 420)
	_los("vel", Vector2i((M.VEL[0] + M.VEL[2]) / 2, M.VEL[3]), Los.vel, {"": {}}, ver)
	_los("muis", Vector2i(M.HOEK.x + M.NEST[0] * M.CEL + 15, M.HOEK.y + (M.NEST[1] + M.NEST[3]) * M.CEL - 1), Los.muis, {"0": {}, "1": {"beeld": 1}, "wakker": {"wakker": true}}, ver)
	_lus("muis", [0, 1], 900)
	_los("vakje", M.LADE, Los.vakje, {"dicht": {}, "open": {"open": true}}, ver)
	_los("pers", M.PERS, Los.pers, {"open": {}, "dicht": {"dicht": true}})
	_los("inkt", M.INKT, Los.inkt, _reeks(2))
	_los("stof", Vector2i(135, 300), Los.stof, _reeks(8), {"rij": 900})
	_lus("stof", range(8), 360)
	_bezet(140, 270, 120)
	_bezet(4, 298, 54)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	if OS.has_environment("BAK_PRAAT"): print("MELDING vakjes: ", Kamer.vakjes().size())
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR
