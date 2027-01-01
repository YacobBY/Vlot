# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/klokkenmaker/basis.gd"
## Een kapsalon bij het water, recht van voren (voor later, voor elk spel). Twee rode stoelen voor twee grote lege spiegels, een plank met pruiken (een ervan slaapt), een droogkap,
## en buiten draait de paal. In de hoge spiegel rechts staat een groene deur. In de kamer staat die nergens.
##   maten.gd waar alles staat, en het lege glas van de spiegels   kamer.gd muur, raam, vloer, toonbank en licht   los.gd wat beweegt of verandert
## Het doek, de kleuren en basis.gd komen uit plekken/klokkenmaker.
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "De kapper", "gebied": "later", "binnen": true, "geluid": "kapper", "grond": "steen",
		"vloer": [_v(12, 346), _v(258, 346), _v(258, 256), _v(220, 256), _v(220, 274), _v(64, 274), _v(64, 290), _v(12, 290)],
		"staan": {"speler": _sta(96, 330, 1), "maatje": _sta(146, 302, 0), "kapper": _sta(206, 334, 3),
			"in_stoel1": _op(113, 214, 264, 2), "in_stoel2": _op(189, 214, 264, 2), "onder_droogkap": _op(34, 246, 272, 0)},
		"eigen_zit": ["in_stoel1", "in_stoel2", "onder_droogkap"],
		"uitgangen": [{"id": "kade", "naar": "", "vlak": [0, 300, 42, 58], "loop": _v(22, 332), "richting": "links", "binnen": _v(70, 326)}],
		"grapjes": [
			{"id": "paal", "ding": "paal", "vlak": [42, 48, 36, 104], "geluid": "zoem", "doet": [{"beeld": "paal#0", "ms": 50}, {"beeld": "paal#1", "ms": 50}, {"beeld": "paal#2", "ms": 50}, {"beeld": "paal#3", "ms": 50}, {"beeld": "paal#0", "ms": 50}, {"beeld": "paal#1", "ms": 50}, {"beeld": "paal#2", "ms": 50}, {"beeld": "paal#3", "ms": 50}, {"beeld": "paal#0", "ms": 50}, {"beeld": "paal#1", "ms": 50}, {"beeld": "paal#2", "ms": 50}, {"beeld": "paal#3", "ms": 100}]},
			{"id": "droogkap", "ding": "droogkap", "vlak": [4, 156, 52, 64], "geluid": "foehn", "doet": [{"beeld": "droogkap#1", "ms": 90}, {"beeld": "droogkap#2", "ms": 90}, {"beeld": "droogkap#1", "ms": 90}, {"beeld": "droogkap#2", "ms": 90}, {"beeld": "droogkap#1", "ms": 90}, {"beeld": "droogkap#2", "ms": 90}, {"beeld": "droogkap#1", "ms": 500}, {"geluid": "klik"}, {"beeld": "droogkap#0", "ms": 100}]},
			{"id": "pruik1", "ding": "pruik1", "vlak": [88, 4, 36, 46], "geluid": "golf", "doet": [{"beeld": "pruik1#1", "ms": 260}, {"beeld": "pruik1#0", "ms": 160}, {"beeld": "pruik1#2", "ms": 260}, {"beeld": "pruik1#0", "ms": 160}, {"beeld": "pruik1#1", "ms": 260}, {"beeld": "pruik1#0", "ms": 100}]},
			# dit is helemaal geen pruik
			{"id": "pruik2", "ding": "pruik2", "vlak": [130, 10, 38, 40], "geluid": "gaap", "doet": [{"schud": 1}, {"beeld": "pruik2#wakker", "ms": 1500}, {"beeld": "pruik2#0", "ms": 100}],
				"derde": [{"beeld": "pruik2#wakker", "ms": 400}, {"hop": 6}, {"schuif": [6, -6], "ms": 300}, {"hop": 5}, {"schuif": [-6, 6], "ms": 300}, {"terug": true}, {"beeld": "pruik2#0", "ms": 100}]},
			{"id": "schaar", "ding": "schaar", "vlak": [132, 134, 38, 36], "geluid": "knip", "doet": [{"beeld": "schaar#1", "ms": 90}, {"beeld": "schaar#2", "ms": 160}, {"beeld": "schaar#1", "ms": 70}, {"beeld": "schaar#0", "ms": 130}, {"beeld": "schaar#1", "ms": 70}, {"beeld": "schaar#2", "ms": 160}, {"geluid": "knip"}, {"beeld": "schaar#0", "ms": 100}]},
			{"id": "haren", "ding": "haren", "vlak": [184, 284, 62, 36], "geluid": "veeg", "doet": [{"schud": 1}, {"deeltjes": "kruimel", "aantal": 6}, {"hop": 3}]},
			{"id": "deurspiegel", "ding": "deurspiegel", "vlak": [224, 62, 44, 176], "geluid": "deur", "doet": [{"beeld": "deurspiegel#kier", "ms": 600}, {"beeld": "deurspiegel#open", "ms": 1500}, {"geluid": "deur"}, {"beeld": "deurspiegel#kier", "ms": 200}, {"beeld": "deurspiegel#dicht", "ms": 100}]},
			{"id": "stoel1", "ding": "stoel1", "vlak": [92, 178, 44, 90], "geluid": "pomp", "doet": [{"beeld": "stoel1#1", "ms": 180}, {"beeld": "stoel1#2", "ms": 180}, {"beeld": "stoel1#3", "ms": 500}, {"geluid": "sis"}, {"beeld": "stoel1#2", "ms": 120}, {"beeld": "stoel1#1", "ms": 120}, {"beeld": "stoel1#0", "ms": 100}]},
			{"id": "stoel2", "ding": "stoel2", "vlak": [168, 178, 44, 90], "geluid": "pomp", "doet": [{"beeld": "stoel2#1", "ms": 180}, {"beeld": "stoel2#2", "ms": 180}, {"beeld": "stoel2#3", "ms": 500}, {"geluid": "sis"}, {"beeld": "stoel2#2", "ms": 120}, {"beeld": "stoel2#1", "ms": 120}, {"beeld": "stoel2#0", "ms": 100}]}],
		"verstop": [_verstop("tussen_de_stoelen", 151, 268), _verstop("bij_de_droogkap", 72, 286), _verstop("bij_de_spiegel", 238, 262), _verstop("vooraan", 52, 344), _verstop("vooraan_rechts", 250, 342)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("waterlicht", Vector2i(135, 100), Los.waterlicht, _reeks(6), ver)
	_lus("waterlicht", range(6), 360)
	_los("paal", M.PAAL, Los.paal, _reeks(4), ver)
	_lus("paal", range(4), 160)
	_los("spiegel1", M.SPIEGEL1, Los.spiegel, {"0": {"welke": 1}, "glans1": {"welke": 1, "glans": 1}, "glans2": {"welke": 1, "glans": 2}}, ver)
	_los("spiegel2", M.SPIEGEL2, Los.spiegel, {"0": {"welke": 2}, "glans1": {"welke": 2, "glans": 1}, "glans2": {"welke": 2, "glans": 2}}, ver)
	_los("pruik1", Vector2i(M.PRUIKEN[0], M.PLANK), Los.pruik, {"0": {"nr": 1}, "1": {"nr": 1, "schommel": 1.6}, "2": {"nr": 1, "schommel": -1.6}}, ver)
	_los("pruik2", Vector2i(M.PRUIKEN[1], M.PLANK), Los.pruik, {"0": {"nr": 2}, "wakker": {"nr": 2, "wakker": true}}, ver)
	_los("pruik3", Vector2i(M.PRUIKEN[2], M.PLANK), Los.pruik, {"": {"nr": 3}}, ver)
	_los("pruik4", Vector2i(M.PRUIKEN[3], M.PLANK), Los.pruik, {"": {"nr": 4}}, ver)
	_los("schaar", M.SCHAAR, Los.schaar, {"0": {}, "1": {"open": 1}, "2": {"open": 2}}, ver)
	_los("deurspiegel", M.DEURSPIEGEL, Los.deurspiegel, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}})
	_los("droogkap", M.DROOGKAP, Los.droogkap, {"0": {}, "1": {"aan": true}, "2": {"aan": true, "tril": 1}}, {"rij": 276})
	for n in [1, 2]: _los("stoel%d" % n, [M.STOEL1, M.STOEL2][n - 1], Los.stoel, {"0": {"welke": n}, "1": {"welke": n, "hoog": 4}, "2": {"welke": n, "hoog": 8}, "3": {"welke": n, "hoog": 12}})
	_los("haren", M.HAREN, Los.haren, {"weinig": {}, "berg": {"stand": "berg"}, "ogen": {"stand": "ogen"}}, {"rij": 292})
	_bezet(92, 262, 44)
	_bezet(168, 262, 44)
	_bezet(6, 268, 54)
	_bezet(224, 240, 46)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR
