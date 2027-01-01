# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## Het magazijn van gevonden voorwerpen in Regelrecht (Tenzij, groep 7), recht van voren gezien: een wand van planken tot aan het plafond. Jij zit er zelf op een plank, op ooghoogte,
## tussen de paraplu's, met links van je nummer 13: je eigen sleutel. Je loopt er langs de ladder (plek 2) weer af.
##   maten.gd     waar alles staat     spullen.gd   hoe elk ding eruitziet     magazijn.gd   wand, planken, vloer, licht en alles wat vast ligt     los.gd   wat het verhaal kan laten bewegen
## Het doek, de kleuren en basis.gd komen uit plekken/loketten.
const M := preload("maten.gd")
const Magazijn := preload("magazijn.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "Gevonden voorwerpen", "gebied": "regelrecht", "binnen": true, "geluid": "magazijn", "grond": "hout",
		# van de vloer, langs de ladder (plek 2) omhoog, naar de plank waar jij zit
		"vloer": [_v(12, 345), _v(258, 345), _v(258, 312), _v(204, 312), _v(204, 238), _v(80, 238), _v(80, 250), _v(182, 250), _v(182, 312), _v(12, 312)],
		"staan": {
			"speler": _sta(M.ZIT.x, M.ZIT.y, 0), "maatje": _sta(104, 334, 0),
			"schildpad": _sta(48, 334, 0), "otter": _sta(216, 332, 3),
			"op_ladder": _op(192, 262, 318, 2)},
		"eigen_zit": ["op_ladder"],
		"uitgangen": [{"id": "hal", "naar": "loketten", "vlak": [234, 304, 36, 52], "loop": _v(246, 328), "richting": "rechts", "binnen": _v(200, 330)}],
		"grapjes": [
			{"id": "paraplu", "ding": "paraplu", "vlak": [154, 176, 36, 68], "geluid": "plop", "doet": [{"beeld": "paraplu#half", "ms": 110}, {"geluid": "plop"}, {"beeld": "paraplu#open", "ms": 1200}, {"beeld": "paraplu#half", "ms": 110}, {"beeld": "paraplu#dicht", "ms": 100}]},
			{"id": "handschoen", "ding": "handschoen", "vlak": [194, 212, 36, 42], "geluid": "doek", "doet": [{"beeld": "handschoen#1", "ms": 170}, {"beeld": "handschoen#2", "ms": 170}, {"beeld": "handschoen#1", "ms": 170}, {"beeld": "handschoen#2", "ms": 170}, {"beeld": "handschoen#0", "ms": 100}]},
			{"id": "gebit", "ding": "gebit", "vlak": [234, 214, 36, 40], "geluid": "klapper", "doet": [{"beeld": "gebit#1", "ms": 90}, {"beeld": "gebit#0", "ms": 90}, {"beeld": "gebit#1", "ms": 90}, {"beeld": "gebit#0", "ms": 90}, {"beeld": "gebit#1", "ms": 90}, {"deeltjes": "druppel", "aantal": 3}, {"beeld": "gebit#0", "ms": 100}]},
			# hij niest. Zonder neus
			{"id": "buste", "ding": "buste", "vlak": [27, 192, 38, 56], "geluid": "nies", "doet": [{"beeld": "buste#niest", "ms": 500}, {"schud": 2}, {"deeltjes": "stof", "aantal": 6}, {"beeld": "buste#0", "ms": 100}],
				# er komt een neus tevoorschijn. Niet de zijne
				"derde": [{"beeld": "buste#niest", "ms": 500}, {"schud": 2}, {"geluid": "plop"}, {"beeld": "buste#neus", "ms": 1500}, {"geluid": "plop"}, {"beeld": "buste#0", "ms": 100}]},
			{"id": "tuba", "ding": "tuba", "vlak": [76, 40, 52, 54], "geluid": "toeter", "doet": [{"beeld": "tuba#1", "ms": 130}, {"deeltjes": "stof", "aantal": 5}, {"beeld": "tuba#0", "ms": 130}, {"geluid": "toeter"}, {"beeld": "tuba#1", "ms": 420}, {"deeltjes": "noot", "aantal": 2}, {"beeld": "tuba#0", "ms": 100}]},
			{"id": "wekker", "ding": "wekker", "vlak": [196, 28, 36, 38], "geluid": "wekker", "doet": [{"beeld": "wekker#1", "ms": 60}, {"beeld": "wekker#2", "ms": 60}, {"beeld": "wekker#1", "ms": 60}, {"beeld": "wekker#2", "ms": 60}, {"hop": 4}, {"beeld": "wekker#1", "ms": 60}, {"beeld": "wekker#0", "ms": 100}]},
			{"id": "koffer", "ding": "koffer", "vlak": [22, 84, 42, 42], "geluid": "krak", "doet": [{"beeld": "koffer#1", "ms": 900}, {"beeld": "koffer#2", "ms": 130}, {"beeld": "koffer#1", "ms": 500}, {"geluid": "klik"}, {"beeld": "koffer#0", "ms": 100}],
				"derde": [{"beeld": "koffer#3", "ms": 700}, {"beeld": "koffer#4", "ms": 260}, {"beeld": "koffer#3", "ms": 260}, {"beeld": "koffer#4", "ms": 260}, {"beeld": "koffer#3", "ms": 400}, {"geluid": "klik"}, {"beeld": "koffer#0", "ms": 100}]},
			{"id": "lamp", "ding": "lamp", "vlak": [114, 106, 40, 36], "geluid": "klik", "doet": [{"beeld": "lamp#aan", "ms": 1400}, {"geluid": "klik"}, {"beeld": "lamp#uit", "ms": 100}]},
			{"id": "luikje", "ding": "luikje", "vlak": [204, 124, 58, 62], "geluid": "luikje_open", "doet": [{"beeld": "luikje#kier", "ms": 900}, {"geluid": "luikje_dicht"}, {"beeld": "luikje#dicht", "ms": 100}]},
			{"id": "kaartje", "ding": "kaartje", "vlak": [118, 250, 36, 36], "geluid": "papier", "doet": [{"beeld": "kaartje#wieg0", "ms": 150}, {"beeld": "kaartje#wieg1", "ms": 150}, {"beeld": "kaartje#wieg0", "ms": 150}, {"beeld": "kaartje", "ms": 100}]}],
		"verstop": [_verstop("bij_de_sleutel", 112, 244, "sleutel"), _verstop("voor_de_kratten", 140, 318), _verstop("bij_de_koffer", 236, 320), _verstop("voor_links", 76, 336), _verstop("bij_de_ladder", 30, 326, "ladder")],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("regel", Vector2i((M.REGEL[0] + M.REGEL[2]) / 2, M.REGEL[3]), Los.regel, {"": {}, "stof": {"stand": "stof"}}, ver)
	_los("tuba", M.TUBA, Los.tuba, _reeks(2), ver)
	_los("wekker", M.WEKKER, Los.wekker, _reeks(3), ver)
	_los("koffer", M.KOFFER, Los.koffer, _reeks(5), ver)
	_los("buste", M.BUSTE, Los.buste, {"0": {}, "niest": {"niest": true}, "neus": {"neus": true}}, ver)
	_los("gebit", M.GEBIT, Los.gebit, _reeks(2), ver)
	_los("handschoen", M.HANDSCHOEN, Los.handschoen, _reeks(3), ver)
	_lus("handschoen", [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 1, 2, 0, 0, 0, 0], 210)          # zo nu en dan zwaait hij naar je
	_los("luikje", Vector2i((M.LUIKJE[0] + M.LUIKJE[2]) / 2, M.LUIKJE[3]), Los.luikje, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, ver)
	_los("paraplu", M.PARAPLU, Los.paraplu, {"dicht": {}, "half": {"stand": "half"}, "open": {"stand": "open"}}, ver)
	_los("sleutel", M.SLEUTEL, Los.sleutel, {"": {}}, ver)
	_los("mot", M.LAMP + Vector2i(0, 4), Los.mot, _reeks(8), ver)
	_lus("mot", range(8), 170)
	_los("lamp", M.LAMP, Los.lamp, {"uit": {}, "aan": {"aan": true}}, ver)
	_los("straal", Vector2i(0, 0), Los.straal, {"": {}}, ver)
	_los("stof", Vector2i(0, 0), Los.stof, _reeks(8), ver)
	_lus("stof", range(8), 420)
	_los("kaartje", M.KAARTJE, Los.kaartje, {"": {}, "wieg0": {"stand": "wieg0"}, "wieg1": {"stand": "wieg1"}}, {"rij": M.VLOER})
	# de ladder: een plaat op twee plekken
	_los("ladder", M.LADDER, Los.ladder)
	verschoven("ladder#1", "ladder", Vector2i.ZERO)
	verschoven("ladder#2", "ladder", M.LADDER2 - M.LADDER)
	_bezet(M.LADDER.x - 6, M.LADDER.y, 12)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Magazijn.teken().klaar(func(x: int, y: int) -> float: return Magazijn.licht(x, y - M.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Magazijn.teken().klaar(func(x: int, y: int) -> float: return Magazijn.licht(x, y - M.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR
