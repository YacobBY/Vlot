# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/klokkenmaker/basis.gd"
## De winkel van de klokkenmaker, recht van voren (voor later, voor elk spel). Zo'n honderd klokken, en geen twee wijzen hetzelfde aan. In het midden een staande klok waar licht brandt;
## gaat hij open, dan is daar een gang die veel te lang is. Achter het gordijn een reusachtige klok zonder wijzers, met een sleutelgat in het midden.
##   maten.gd waar alles staat   klokken.gd de klokken aan de muur   kamer.gd muur, vloer, werkbank en licht   los.gd wat beweegt of opengaat   vel.gd, rijen.gd, basis.gd het doek en de kleuren
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "De klokkenmaker", "gebied": "later", "binnen": true, "geluid": "klokken", "grond": "hout",
		"vloer": [_v(12, 346), _v(258, 346), _v(258, 276), _v(128, 272), _v(128, 262), _v(12, 262)],
		"staan": {"speler": _sta(96, 328, 1), "maatje": _sta(146, 304, 0), "klokkenmaker": _sta(208, 318, 3), "bij_de_klok": _sta(84, 276, 2), "bij_het_gordijn": _sta(30, 284, 2)},
		"eigen_zit": ["bij_de_klok", "bij_het_gordijn"],
		"uitgangen": [{"id": "straat", "naar": "", "vlak": [228, 296, 42, 62], "loop": _v(246, 330), "richting": "rechts", "binnen": _v(206, 322)},
			{"id": "gang", "naar": "", "vlak": [62, 200, 44, 58], "loop": _v(84, 268), "richting": "deur"}],
		"grapjes": [
			{"id": "staandeklok", "ding": "staandeklok", "vlak": [48, 8, 72, 188], "geluid": "gong", "doet": [{"beeld": "staandeklok#dicht", "ms": 300}, {"geluid": "gong"}, {"schud": 1}, {"beeld": "staandeklok#open", "ms": 1600}, {"geluid": "klik"}, {"beeld": "staandeklok#dicht", "ms": 200}],
				# heel ver in de gang loopt iemand met een lantaarn
				"derde": [{"beeld": "staandeklok#dicht", "ms": 300}, {"geluid": "gong"}, {"schud": 1}, {"beeld": "staandeklok#open", "ms": 500}, {"beeld": "staandeklok#iemand", "ms": 1700}, {"geluid": "klik"}, {"beeld": "staandeklok#dicht", "ms": 200}]},
			{"id": "koekoek", "ding": "koekoek", "vlak": [176, 52, 46, 66], "geluid": "koekoek", "doet": [{"beeld": "koekoek#uit", "ms": 420}, {"beeld": "koekoek#dicht", "ms": 220}, {"geluid": "koekoek"}, {"beeld": "koekoek#uit", "ms": 420}, {"beeld": "koekoek#dicht", "ms": 100}],
				# het is helemaal geen koekoek
				"derde": [{"wacht": 300}, {"beeld": "koekoek#muis", "ms": 1500}, {"geluid": "klik"}, {"beeld": "koekoek#dicht", "ms": 100}]},
			{"id": "inktvis", "ding": "inktvis", "vlak": [232, 38, 38, 62], "geluid": "tik", "doet": [{"beeld": "inktvis#0", "ms": 120}, {"beeld": "inktvis#3", "ms": 120}, {"beeld": "inktvis#0", "ms": 120}, {"beeld": "inktvis#3", "ms": 120}, {"beeld": "inktvis#1", "ms": 500}]},
			{"id": "uil", "ding": "uil", "vlak": [128, 74, 40, 46], "geluid": "uil", "doet": [{"beeld": "uil#1", "ms": 90}, {"beeld": "uil#2", "ms": 90}, {"beeld": "uil#3", "ms": 90}, {"beeld": "uil#1", "ms": 90}, {"beeld": "uil#2", "ms": 90}, {"beeld": "uil#3", "ms": 90}, {"schud": 1}, {"beeld": "uil#0", "ms": 100}]},
			{"id": "zandloper", "ding": "zandloper", "vlak": [138, 162, 36, 42], "geluid": "zand", "doet": [{"beeld": "zandloper#1", "ms": 700}, {"beeld": "zandloper#2", "ms": 900}, {"hop": 8}, {"beeld": "zandloper#0", "ms": 100}]},
			{"id": "tandwiel", "ding": "tandwiel", "vlak": [178, 156, 32, 46], "geluid": "ratel", "doet": [{"beeld": "tandwiel#0", "ms": 50}, {"beeld": "tandwiel#1", "ms": 50}, {"beeld": "tandwiel#2", "ms": 50}, {"beeld": "tandwiel#3", "ms": 50}, {"beeld": "tandwiel#0", "ms": 50}, {"beeld": "tandwiel#1", "ms": 50}, {"beeld": "tandwiel#2", "ms": 50}, {"beeld": "tandwiel#3", "ms": 50}, {"deeltjes": "ster", "aantal": 3}, {"beeld": "tandwiel#0", "ms": 100}]},
			{"id": "loep", "ding": "loep", "vlak": [214, 162, 46, 42], "geluid": "plop", "doet": [{"schud": 1}, {"beeld": "loep#mier", "ms": 1500}, {"geluid": "plop"}, {"beeld": "loep#0", "ms": 100}]},
			{"id": "gordijn", "ding": "gordijn", "vlak": [0, 100, 46, 148], "geluid": "doek", "doet": [{"beeld": "gordijn#kier", "ms": 260}, {"beeld": "gordijn#open", "ms": 1900}, {"geluid": "doek"}, {"beeld": "gordijn#kier", "ms": 200}, {"beeld": "gordijn#dicht", "ms": 100}]}],
		"verstop": [_verstop("bij_de_klok", 128, 268), _verstop("onder_de_bank", 196, 272), _verstop("bij_het_gordijn", 40, 262), _verstop("vooraan", 44, 340), _verstop("rechts", 236, 300)],
	}

const SLINGER := [-1.0, -0.42, 0.42, 1.0]
const GANG := [0, 0, 1, 2, 3, 3, 2, 1]

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_straks("wijzers", Vector2i(20, 240), Los.wijzers_op, {"een": {"aantal": 1}, "twee": {"aantal": 2}}, ver)      # als het kind ze terugvindt
	_los("gordijn", M.GORDIJN, Los.gordijn, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"rij": M.VLOER + 8})
	_los("koekoek", M.KOEKOEK, Los.koekoek, {"dicht": {}, "uit": {"stand": "uit"}, "muis": {"stand": "muis"}}, ver)
	_los("inktvis", M.INKTVIS, Los.inktvis, {"0": {"kant": -1.0}, "1": {"kant": -0.4}, "2": {"kant": 0.4}, "3": {"kant": 1.0}}, ver)
	_lus("inktvis", GANG, 180)
	_los("uil", M.UIL, Los.uil, _reeks(4), ver)
	_los("slingerschaduw", M.KLOK, Los.slingerschaduw, {"0": {"slinger": -1.0}, "1": {"slinger": -0.42}, "2": {"slinger": 0.42}, "3": {"slinger": 1.0}}, ver)
	_lus("slingerschaduw", GANG, 170)
	_los("staandeklok", M.KLOK, Los.staandeklok, {"0": {"slinger": -1.0}, "1": {"slinger": -0.42}, "2": {"slinger": 0.42}, "3": {"slinger": 1.0}, "dicht": {}, "open": {"stand": "open"}, "iemand": {"stand": "open", "iemand": true}})
	_lus("staandeklok", GANG, 170)
	_los("zandloper", M.ZANDLOPER, Los.zandloper, _reeks(3), {"rij": 262})
	_los("tandwiel", M.TANDWIEL, Los.tandwiel, _reeks(4), {"rij": 262})
	_lus("tandwiel", range(4), 200)
	_los("loep", M.LOEP, Los.loep, {"0": {}, "mier": {"wat": "mier"}}, {"rij": 262})
	_los("wijzer1", M.WIJZER1, Los.wijzer, {"": {}})
	_los("wijzer2", M.WIJZER2, Los.wijzer, {"": {"welke": 1}}, {"rij": 250})
	_los("lamp", M.LAMP, Los.lamp, {"": {}}, {"rij": 263})
	_los("stof", Vector2i(84, 300), Los.stof, _reeks(8), {"rij": 900})
	_lus("stof", range(8), 340)
	_bezet(46, 250, 76)
	_bezet(140, 260, 128)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	if OS.has_environment("BAK_PRAAT"): print("MELDING klokken: ", Kamer.aantal)
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR
