# SPDX-License-Identifier: GPL-3.0-or-later
extends "basis.gd"
## De hal met de loketten in Regelrecht (Tenzij, groep 7), recht van voren gezien. Vijf loketten op een rij met houten luiken, daarboven een enorm leeg bord met een klok erop, koperen paaltjes met
## een rood koord voor de rij, en rechts de deur naar de straat, waar de zon door naar binnen valt.
##   vel.gd     het doek          rijen.gd   de kleuren          basis.gd   dingen neerzetten: deze drie gebruiken alle vier de plekken van Regelrecht
##   maten.gd   waar alles staat  zaal.gd    wand, vloer, licht  loket.gd   de luiken en de balie       spul.gd    alles wat los is
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Loket := preload("loket.gd")
const Spul := preload("spul.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	var staan := {
		# jij en Puntkomma vooraan, in de rij
		"speler": _sta(138, 322, 1), "maatje": _sta(80, 326, 0),
		"straat": _sta(214, 326, 3), "bezoeker": _sta(176, 292, 2), "wachter": _sta(56, 296, 0),
		# tussen het koord en de balie: aan de beurt
		"loket": _sta(121, 247, 2),
		# achter een loket: het voetpunt is het marmeren blad, en de balie zit ervoor
		"reiger": _op(118, 190, M.VLOER - 6, 3)}
	for i in 5: staan["achter%d" % (i + 1)] = _op(Loket.voet(i).x, 190, M.VLOER - 6, 3)
	var plof := [{"schud": 1}, {"deeltjes": "stof", "aantal": 3}]
	return {
		"naam": "De loketten", "gebied": "regelrecht", "binnen": true, "geluid": "hal", "grond": "steen",
		"vloer": [_v(12, 288), _v(110, 288), _v(110, 240), _v(134, 240), _v(134, 288), _v(200, 288), _v(200, 292), _v(258, 312), _v(258, 340), _v(12, 340)],
		"staan": staan,
		"eigen_zit": ["bezoeker", "wachter", "reiger", "achter1", "achter2", "achter3", "achter4", "achter5", "loket"],
		"uitgangen": [{"id": "straat", "naar": "rechtstraat", "vlak": [234, 118, 36, 152], "loop": _v(244, 316), "richting": "rechts", "binnen": _v(180, 316)}],
		"grapjes": [
			{"id": "klok", "ding": "klok", "vlak": [96, 8, 44, 36], "geluid": "tik", "doet": [{"beeld": "klok#3", "ms": 260}, {"geluid": "tik"}, {"beeld": "klok#0", "ms": 260}, {"geluid": "tik"}, {"beeld": "klok#7", "ms": 700}, {"beeld": "klok#0", "ms": 100}]},
			{"id": "bel", "ding": "bel", "vlak": [62, 152, 36, 36], "geluid": "ting", "doet": [{"beeld": "bel#tik", "ms": 160}, {"beeld": "bel", "ms": 160}, {"geluid": "ting"}, {"beeld": "bel#tik", "ms": 160}, {"deeltjes": "noot", "aantal": 2}, {"beeld": "bel", "ms": 100}]},
			{"id": "stempel", "ding": "stempel", "vlak": [102, 150, 36, 38], "geluid": "klop", "doet": [{"beeld": "stempel#1", "ms": 260}, {"beeld": "stempel#0", "ms": 260}, {"geluid": "klop"}, {"beeld": "stempel#1", "ms": 260}, {"deeltjes": "stof", "aantal": 2}, {"beeld": "stempel#0", "ms": 100}]},
			# een luik gaat een stukje omhoog, er kijkt iemand, en dan is het weer dicht: pauze
			{"id": "luik4", "ding": "luik4", "vlak": [146, 132, 36, 45], "geluid": "luikje_open", "doet": [{"beeld": "luik4#kier", "ms": 800}, {"beeld": "luik4#knipper", "ms": 140}, {"beeld": "luik4#kier", "ms": 600}, {"geluid": "luikje_dicht"}, {"beeld": "luik4#dicht", "ms": 100}],
				"derde": [{"beeld": "luik4#kier", "ms": 300}, {"geluid": "klop"}, {"beeld": "luik4#snavel", "ms": 1300}, {"geluid": "luikje_dicht"}, {"beeld": "luik4#dicht", "ms": 100}]},
			# achter dit luik zit nog een luik. En daarachter nog een
			{"id": "luik5", "ding": "luik5", "vlak": [192, 132, 36, 45], "geluid": "luikje_open", "doet": [{"beeld": "luik5#nog", "ms": 700}, {"geluid": "luikje_open"}, {"beeld": "luik5#nogeen", "ms": 1100}, {"geluid": "luikje_dicht"}, {"beeld": "luik5#nog", "ms": 260}, {"beeld": "luik5#dicht", "ms": 100}]},
			{"id": "plant", "ding": "plant", "vlak": [4, 212, 48, 62], "geluid": "blaadjes", "doet": [{"beeld": "plant#recht", "ms": 900}, {"beeld": "plant#zakt", "ms": 320}, {"beeld": "plant#scheef", "ms": 160}, {"deeltjes": "blad", "aantal": 2}]},
			{"id": "koord", "ding": "koord", "vlak": [111, 230, 38, 36], "geluid": "touw", "doet": [{"beeld": "koord#wieg0", "ms": 150}, {"beeld": "koord#wieg1", "ms": 150}, {"beeld": "koord#wieg0", "ms": 150}, {"beeld": "koord#dicht", "ms": 100}]},
			{"id": "nummertje", "ding": "nummertje", "vlak": [194, 208, 36, 66], "geluid": "klik", "doet": [{"beeld": "nummertje#draait", "ms": 130}, {"beeld": "nummertje", "ms": 130}, {"geluid": "klik"}, {"beeld": "nummertje#draait", "ms": 130}, {"beeld": "nummertje", "ms": 100}]},
			{"id": "prullenbak", "ding": "prullenbak", "vlak": [234, 278, 36, 36], "geluid": "papier", "doet": [{"beeld": "prullenbak#1", "ms": 160}, {"beeld": "prullenbak#2", "ms": 220}, {"beeld": "prullenbak#1", "ms": 160}, {"geluid": "plof"}, {"beeld": "prullenbak#0", "ms": 100}]},
			# het loketje van de muizen
			{"id": "muisloket", "ding": "muisloket", "vlak": [146, 188, 36, 36], "geluid": "muis", "doet": [{"beeld": "muisloket#open", "ms": 700}, {"beeld": "muisloket#knipper", "ms": 130}, {"beeld": "muisloket#open", "ms": 900}, {"geluid": "klik"}, {"beeld": "muisloket#dicht", "ms": 100}]},
			{"id": "bord", "ding": "bord", "vlak": [18, 48, 200, 66], "geluid": "klop", "doet": plof.slice(0, 1)}],
		"verstop": [_verstop("bij_de_plant", 52, 296, "plant"), _verstop("bij_het_nummer", 206, 300, "nummertje"), _verstop("voor_links", 30, 332), _verstop("voor_rechts", 214, 336), _verstop("bij_het_koord", 122, 292)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("bord", Vector2i(118, 116), Spul.bord, {"": {}}, ver)
	_los("klok", M.KLOK, Spul.klok, _reeks(8), ver)
	_lus("klok", range(8), 900)
	for i in 5:
		var b_ := {"dicht": {"nr": i}, "open": {"nr": i, "stand": "open"}}
		if i in [0, 3]: b_.merge({"kier": {"nr": i, "stand": "kier"}, "knipper": {"nr": i, "stand": "knipper"}})
		if i == 3: b_["snavel"] = {"nr": i, "stand": "snavel"}
		if i == 4: b_.merge({"nog": {"nr": i, "stand": "nog"}, "nogeen": {"nr": i, "stand": "nogeen"}})
		_los("luik%d" % (i + 1), Loket.voet(i), Loket.luik, b_, ver)
	_los("balie", Vector2i(118, M.VLOER), Loket.balie)
	_los("muisloket", M.MUISGAT, Loket.muisloket, {"dicht": {}, "open": {"stand": "open"}, "knipper": {"stand": "knipper"}}, {"rij": M.VLOER + 1})
	_los("register", M.REGISTER, Spul.register, {"open": {}, "vlek": {"stand": "vlek"}, "dicht": {"stand": "dicht"}}, {"rij": M.VLOER + 1})
	_los("bel", M.BEL, Spul.bel, {"": {}, "tik": {"stand": "tik"}}, {"rij": M.VLOER + 1})
	_los("stempel", M.STEMPEL, Spul.stempel, _reeks(2), {"rij": M.VLOER + 1})
	_los("paaltjes_links", Vector2i(M.PAALTJES[0], M.PAALRIJ), Spul.paaltjes, {"": {"van": 0}})
	_los("paaltjes_rechts", Vector2i(M.PAALTJES[2], M.PAALRIJ), Spul.paaltjes, {"": {"van": 2}})
	_los("koord", Vector2i(M.PAALTJES[1], M.PAALRIJ), Spul.koord, {"dicht": {}, "los": {"stand": "los"}, "wieg0": {"stand": "wieg0"}, "wieg1": {"stand": "wieg1"}}, {"rij": M.PAALRIJ + 1})
	_los("plant", M.PLANT, Spul.plant, {"scheef": {}, "zakt": {"stand": "zakt"}, "recht": {"stand": "recht"}})
	_los("nummertje", M.NUMMER, Spul.nummertje, {"": {}, "draait": {"stand": "draait"}})
	_los("prullenbak", M.PRULLEN, Spul.prullenbak, _reeks(3))
	_los("stof", Vector2i(0, 0), Spul.stof, _reeks(8), {"rij": 900})
	_lus("stof", range(8), 380)
	for q: Array in [[M.PAALTJES[0], M.PAALRIJ, 45], [M.PAALTJES[2], M.PAALRIJ, 45], [M.PLANT.x - 6, M.PLANT.y, 14], [M.NUMMER.x - 4, M.NUMMER.y, 8], [M.PRULLEN.x - 6, M.PRULLEN.y, 12]]: _bezet(q[0], q[1], q[2])

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Zaal.teken().klaar(func(x: int, y: int) -> float: return Zaal.licht(x, y - M.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Zaal.teken().klaar(func(x: int, y: int) -> float: return Zaal.licht(x, y - M.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR
