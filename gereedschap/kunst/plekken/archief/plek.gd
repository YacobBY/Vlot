# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## Het archief van Schildpad (Tenzij, groep 7), recht van voren gezien: elfduizend regels op kaartjes. Een wand van laden tot in het donker, een ladder aan een rail, een bureau met een groene lamp,
## en in het midden een boog met daarachter een gang die maar doorgaat. Het licht is hier altijd hetzelfde: een baan zon uit een hoog raam, en de lampen in de gang.
##   maten.gd   waar alles staat     zaal.gd   de wand, de gang, de vloer, het licht     los.gd   de laden, de ladder, het bureau en alles wat verder los is
## Het doek, de kleuren en basis.gd komen uit plekken/loketten.
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "Het archief", "gebied": "regelrecht", "binnen": true, "geluid": "hal", "grond": "hout",
		"vloer": [_v(24, 346), _v(258, 346), _v(258, 312), _v(156, 312), _v(156, 250), _v(66, 250), _v(66, 306), _v(24, 320)],
		"staan": {
			"speler": _sta(140, 328, 1), "maatje": _sta(84, 330, 0), "gast": _sta(216, 332, 3),
			"schildpad": _op(214, 250, 290, 3), "schildpad_voor": _sta(134, 272, 3),
			"op_de_ladder": _op(M.LADDER.x, 150, 246, 1), "op_de_stoel": _op(M.STOEL.x + 1, 274, M.STOEL.y + 1, 0), "in_de_gang": _op(135, 234, 237, 3)},
		"eigen_zit": ["schildpad", "schildpad_voor", "op_de_ladder", "op_de_stoel", "in_de_gang", "gast"],
		"uitgangen": [
			{"id": "gang", "naar": "", "vlak": [100, 130, 70, 106], "loop": _v(135, 256), "richting": "achter", "binnen": _v(135, 276)},
			{"id": "loketten", "naar": "loketten", "vlak": [232, 306, 38, 50], "loop": _v(246, 332), "richting": "rechts", "binnen": _v(196, 332)}],
		"grapjes": [
			{"id": "lade1", "ding": "lade1", "vlak": [24, 184, 36, 36], "geluid": "luikje_open", "doet": [{"beeld": "lade1#open", "ms": 300}, {"geluid": "papier"}, {"beeld": "lade1#vliegt", "ms": 700}, {"beeld": "lade1#open", "ms": 300}, {"geluid": "luikje_dicht"}, {"beeld": "lade1#dicht", "ms": 100}]},
			{"id": "lade2", "ding": "lade2", "vlak": [203, 196, 36, 36], "geluid": "luikje_open", "doet": [{"beeld": "lade2#open", "ms": 700}, {"deeltjes": "stof", "aantal": 4}, {"geluid": "luikje_dicht"}, {"beeld": "lade2#dicht", "ms": 100}]},
			# in deze lade woont iemand
			{"id": "lade3", "ding": "lade3", "vlak": [238, 166, 32, 36], "geluid": "luikje_open", "doet": [{"beeld": "lade3#muis", "ms": 1200}, {"geluid": "luikje_dicht"}, {"beeld": "lade3#dicht", "ms": 100}],
				"derde": [{"beeld": "lade3#leest", "ms": 1600}, {"deeltjes": "noot", "aantal": 1}, {"geluid": "luikje_dicht"}, {"beeld": "lade3#dicht", "ms": 100}]},
			{"id": "ladder", "ding": "ladder", "vlak": [64, 78, 36, 90], "geluid": "knars", "doet": [{"schuif": [5, -5], "ms": 420}, {"schuif": [-5, 5], "ms": 420}, {"terug": true}]},
			{"id": "lamp", "ding": "lamp", "vlak": [225, 230, 36, 36], "geluid": "klik", "doet": [{"beeld": "lamp#uit", "ms": 600}, {"geluid": "klik"}, {"beeld": "lamp#aan", "ms": 100}]},
			# de koperen schildpad trekt zijn kop in
			{"id": "schild", "ding": "schild", "vlak": [115, 0, 40, 36], "geluid": "klop", "doet": [{"beeld": "schild#kijkt", "ms": 500}, {"beeld": "schild#in", "ms": 900}, {"beeld": "schild#kijkt", "ms": 400}, {"beeld": "schild", "ms": 100}]},
			{"id": "stoel", "ding": "stoel", "geluid": "knars", "doet": [{"hop": 4}, {"schud": 1}]},
			{"id": "dozen", "ding": "dozen", "vlak": [0, 270, 34, 66], "geluid": "papier", "doet": [{"schud": 2}, {"deeltjes": "stof", "aantal": 4}]}],
		"verstop": [_verstop("bij_de_stoel", 62, 300, "stoel"), _verstop("bij_het_bureau", 158, 306, "bureau"), _verstop("bij_de_boog", 110, 256), _verstop("voor_rechts", 190, 340), _verstop("op_de_loper", 120, 300)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("schild", M.SCHILD, Los.schildpad, {"": {}, "kijkt": {"stand": "kijkt"}, "in": {"stand": "in"}}, ver)
	_los("deurbord", Los.midden(M.BORD), Los.deurbord, {"": {}}, ver)
	for nr in range(1, 4):
		var standen := {"dicht": {"nr": nr}, "open": {"nr": nr, "stand": "open"}}
		if nr == 1: standen["vliegt"] = {"nr": nr, "stand": "vliegt"}
		if nr == 3: standen.merge({"muis": {"nr": nr, "stand": "muis"}, "leest": {"nr": nr, "stand": "leest"}})
		_los("lade%d" % nr, Los.midden(M.lade(nr - 1)), Los.lade, standen, ver)
	_los("ladder", M.LADDER, Los.ladder, {"links": {}})
	verschoven("ladder#rechts", "ladder#links", Vector2i(M.LADDER_RECHTS, 0))
	_los("stoel", M.STOEL, Los.stoel)
	_los("bureau", M.BUREAU, Los.bureau)
	_los("lamp", M.LAMP, Los.lamp, {"aan": {"aan": true}, "uit": {}}, {"rij": M.BUREAU.y + 1})
	_los("kaartje", M.KAARTJE, Los.kaartje, _reeks(3), {"rij": M.VLOER + 2})
	_lus("kaartje", range(3), 300)
	_los("dozen", M.DOZEN, Los.dozen)
	_los("stof", Vector2i(0, 0), Los.stof, _reeks(8), {"rij": 900})
	_lus("stof", range(8), 380)
	_schrijf("deurbord", M.BORD)
	for q: Array in [[M.BUREAU.x - 44, M.BUREAU.y, 90], [M.STOEL.x - 10, M.STOEL.y - 2, 22], [0, M.DOZEN.y - 4, 30]]: _bezet(q[0], q[1], q[2])

## Waar op een bord letters passen, in pixels van het beeld: [links, boven, breed, hoog]. Komt als `schrijfvak` bij het ding in plek.json; in het spel: Opschrift.hang_in(wereld, Rect2(...), tekst).
func _schrijf(id_: String, q: Array) -> void:
	for d in dingen: if d.id == id_: d["schrijfvak"] = [q[0], q[1], q[2] - q[0], q[3] - q[1]]

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img := _beeld()
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

static var _klaar: Image                       ## hetzelfde beeld is ook nodig voor wat erboven zit
func _beeld() -> Image:
	if _klaar == null: _klaar = Zaal.teken().klaar(func(x: int, y: int) -> float: return Zaal.licht(x, y - M.BOVEN))
	return _klaar

func _schilder() -> void:
	var img := _beeld()
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR
