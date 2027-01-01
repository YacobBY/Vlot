# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/bibliotheek/basis.gd"
## Een klein klaslokaal, recht van voren gezien (voor later, voor alle spellen). Wie zitten hier in de klas? Een vis, in zijn aquarium op een tafeltje, met een eigen lei. Iemand die zijn
## lange sjaal aan een haakje vlak onder het plafond hangt. En in de plint is een deurtje, en daarachter krijgen de muizen ook les.
##   maten.gd  waar alles staat      lokaal.gd  muur, vloer, licht      spul.gd  wat los is      rijen2.gd  eigen kleuren
##   het doek, de andere kleuren en de helpers komen uit plekken/bibliotheek
const M := preload("maten.gd")
const Lokaal := preload("lokaal.gd")
const Spul := preload("spul.gd")
const R := preload("res://plekken/bibliotheek/rijen.gd")

func _nul() -> Vector2i: return M.NUL

func gegevens() -> Dictionary:
	return {
		"naam": "Het klaslokaal", "gebied": "school", "binnen": true, "geluid": "binnen", "grond": "hout",
		"vloer": [_v(60, 212), _v(168, 212), _v(172, 266), _v(246, 266), _v(246, 292), _v(212, 300), _v(212, 346), _v(66, 346), _v(66, 290), _v(58, 250)],
		"staan": {"speler": _sta(142, 318, 1), "maatje": _sta(86, 328, 0), "meester": _sta(116, 232, 3), "leerling": _sta(186, 286, 2), "bij_de_kachel": _sta(70, 248, 1)},
		"eigen_zit": ["bij_de_kachel"],
		"uitgangen": [{"id": "plein", "naar": "schoolplein", "vlak": [96, 324, 78, 36], "loop": _v(136, 342), "richting": "voor"}],
		"grapjes": [
			{"id": "aquarium", "ding": "aquarium", "vlak": [202, 184, 44, 38], "geluid": "plons", "doet": [{"beeld": "aquarium#wuift", "ms": 420}, {"beeld": "aquarium#0", "ms": 180}, {"beeld": "aquarium#wuift", "ms": 420}, {"deeltjes": "druppel", "aantal": 3}, {"beeld": "aquarium#0", "ms": 200}]},
			{"id": "wereldbol", "ding": "wereldbol", "vlak": [186, 120, 38, 36], "geluid": "zwiep", "doet": [{"beeld": "wereldbol#0", "ms": 50}, {"beeld": "wereldbol#1", "ms": 50}, {"beeld": "wereldbol#2", "ms": 50}, {"beeld": "wereldbol#3", "ms": 50}, {"beeld": "wereldbol#0", "ms": 60}, {"beeld": "wereldbol#1", "ms": 70}, {"beeld": "wereldbol#2", "ms": 90}, {"beeld": "wereldbol#3", "ms": 130}, {"beeld": "wereldbol#0", "ms": 200}]},
			{"id": "kachel", "ding": "kachel", "vlak": [4, 146, 46, 66], "geluid": "klik", "doet": [{"beeld": "kachel#open", "ms": 1300}, {"deeltjes": "ster", "aantal": 2}, {"geluid": "klik"}, {"beeld": "kachel#0", "ms": 100}]},
			{"id": "tas1", "ding": "tas1", "vlak": [64, 131, 36, 39], "geluid": "klik", "doet": [{"schud": 1}, {"beeld": "tas1#open", "ms": 1200}, {"geluid": "kwaak"}, {"beeld": "tas1#dicht", "ms": 100}]},
			{"id": "tas3", "ding": "tas3", "vlak": [126, 131, 36, 39], "geluid": "zwiep", "doet": [{"beeld": "tas3#open", "ms": 260}, {"beeld": "tas3#dicht", "ms": 200}, {"beeld": "tas3#open", "ms": 260}, {"deeltjes": "blad", "aantal": 1}, {"beeld": "tas3#dicht", "ms": 100}]},
			{"id": "raam", "ding": "raam", "vlak": [228, 16, 42, 128], "geluid": "wind", "doet": [{"beeld": "raam#open", "ms": 1600}, {"deeltjes": "blad", "aantal": 3}, {"beeld": "raam#dicht", "ms": 100}]},
			{"id": "sjaal", "ding": "sjaal", "vlak": [22, 4, 36, 126], "geluid": "zwiep", "doet": [{"beeld": "sjaal#1", "ms": 300}, {"beeld": "sjaal#0", "ms": 150}, {"beeld": "sjaal#2", "ms": 300}, {"beeld": "sjaal#0", "ms": 150}, {"beeld": "sjaal#1", "ms": 260}, {"beeld": "sjaal#0", "ms": 100}]},
			{"id": "krijt", "ding": "krijt", "vlak": [62, 91, 48, 36], "geluid": "tik", "doet": [{"hop": 4}, {"deeltjes": "stof", "aantal": 4}]},
			{"id": "muizenklas", "ding": "muizenklas", "vlak": [156, 174, 36, 36], "geluid": "luikje_open", "doet": [{"beeld": "muizenklas#open", "ms": 1100}, {"geluid": "piep"}, {"beeld": "muizenklas#om", "ms": 900}, {"geluid": "luikje_dicht"}, {"beeld": "muizenklas#dicht", "ms": 100}]},
			{"id": "schoolbord", "ding": "schoolbord", "vlak": [62, 39, 122, 48], "geluid": "klop", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_de_kachel", 62, 226, "kachel"), _verstop("onder_de_vis", 190, 268, "vistafel"), _verstop("bij_de_tafel", 72, 300, "tafel1"), _verstop("voor_rechts", 206, 340), _verstop("onder_het_bord", 140, 212)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("schoolbord", Vector2i(123, 120), Spul.schoolbord, {"": {}}, ver)
	_los("krijt", Vector2i(86, 115), Spul.krijt, {"": {}}, ver)
	_los("wijzer", Vector2i(150, 114), Spul.wijzer, {"": {}}, ver)
	_los("sjaal", M.SJAAL, Spul.sjaal, _reeks(3), ver)
	for i in 3: _los("tas%d" % (i + 1), M.TASSEN[i], Spul.tas, {"dicht": {"nr": i}, "open": {"nr": i, "open": true}}, ver)
	_los("muizenklas", Vector2i(174, 198), Spul.muizenklas, {"dicht": {}, "open": {"stand": "open"}, "om": {"stand": "om"}}, ver)
	_los("raam", Vector2i(246, 140), Spul.raam, {"dicht": {}, "open": {"stand": "open"}}, ver)
	_los("wereldbol", M.BOL, Spul.wereldbol, _reeks(4), ver)
	_lus("wereldbol", range(4), 700)
	_los("kachel", M.KACHEL, Spul.kachel, _reeks(4).merged({"open": {"stand": "open"}}))
	_lus("kachel", range(4), 190)
	_los("vistafel", Vector2i(214, M.VISTAFEL[1]), Spul.vistafel)
	_los("aquarium", Vector2i(214, M.VISTAFEL[1]), Spul.aquarium, _reeks(4).merged({"wuift": {"stand": "wuift"}}), {"rij": M.VISTAFEL[1] + 1})
	_lus("aquarium", range(4), 320)
	_los("tafel1", Vector2i(20, M.TAFEL[1]), Spul.tafel1)
	_los("tafel2", Vector2i(250, M.TAFEL2[1]), Spul.tafel2)
	_los("kruk1", Vector2i(26, 346), Spul.kruk, {"": {"x": 26.0, "y": 346.0, "rij": R.ROOD}})
	_los("kruk2", Vector2i(238, 354), Spul.kruk, {"": {"x": 238.0, "y": 354.0, "rij": R.BLAUW}})
	for q: Array in [[M.KACHEL.x - 20, M.KACHEL.y - 2, 40], [M.VISTAFEL[0] + 4, M.VISTAFEL[1] - 6, 54], [2, M.TAFEL[1] - 6, 50], [M.TAFEL2[0] + 4, M.TAFEL2[1] - 6, 40]]: _bezet(q[0], q[1], q[2])

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Lokaal.beeld()
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Lokaal.beeld()
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.vloerrij(x) else MUUR
