# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## De Sluiskade in Regelrecht (Tenzij, groep 7), recht van voren gezien, laat in de middag en in een nacht met volle maan. De zwarte sluisdeur is drie dieren hoog, en het water staat er tot bovenaan
## achter. Links loopt de kade langs het lage water tot vlak bij de deur; een half weggesleten rode streep zegt waar je tien stappen van de deur bent.
##   maten.gd    waar alles staat    sluis.gd   lucht, water, muur en kade    deur.gd   de sluisdeur met zijn barst, en de straal    los.gd   de borden en alles wat verder los is
## Het doek, de kleuren en basis.gd komen uit plekken/loketten, de vormen van de borden uit plekken/rechtstraat.
const M := preload("maten.gd")
const Sluis := preload("sluis.gd")
const Deur := preload("deur.gd")
const Los := preload("los.gd")
const TINT := Vector3(0.36, 0.42, 0.70)

func _nul() -> Vector2i: return Vector2i(135, 284)

func gegevens() -> Dictionary:
	return {
		"naam": "De Sluiskade", "gebied": "regelrecht", "geluid": "water", "grond": "steen", "avond": true,
		"vloer": [_v(12, 345), _v(258, 345), _v(258, 306), _v(86, 306), _v(68, 276), _v(82, 236), _v(36, 236), _v(36, 300), _v(54, 306), _v(54, 334), _v(12, 334)],
		"staan": {
			"speler": _sta(136, 320, 1), "maatje": _sta(86, 332, 0), "raaf": _sta(208, 336, 3),
			# bij de deur, en op de streep: tien stappen ervandaan
			"deur": _sta(62, 246, 1), "streep": _sta(50, 272, 1),
			# in de badkuip
			"badkuip": _op(192, 261, 277, 0)},
		"eigen_zit": ["deur", "streep", "badkuip"],
		"uitgangen": [{"id": "straat", "naar": "rechtstraat", "vlak": [232, 300, 38, 56], "loop": _v(246, 326), "richting": "rechts", "binnen": _v(200, 328)}],
		"grapjes": [
			{"id": "badkuip", "ding": "badkuip", "vlak": [170, 240, 52, 38], "geluid": "plop", "doet": [{"beeld": "badkuip#eend", "ms": 900}, {"geluid": "eend_kwak"}, {"beeld": "badkuip#1", "ms": 200}, {"deeltjes": "druppel", "aantal": 3}, {"beeld": "badkuip#0", "ms": 100}],
				# op de kade draag je een emmer. Ook als je een badeend bent
				"derde": [{"beeld": "badkuip#emmer", "ms": 1500}, {"geluid": "eend_kwak"}, {"beeld": "badkuip#1", "ms": 200}, {"beeld": "badkuip#0", "ms": 100}]},
			{"id": "eenden", "ding": "eenden", "vlak": [92, 244, 62, 36], "geluid": "eend_kwak", "doet": [{"beeld": "eenden#duikt", "ms": 900}, {"geluid": "plonsje"}, {"deeltjes": "druppel", "aantal": 4}, {"beeld": "eenden#1", "ms": 200}, {"beeld": "eenden#0", "ms": 100}]},
			{"id": "emmers", "ding": "emmers", "vlak": [4, 282, 54, 44], "geluid": "klop", "doet": [{"beeld": "emmers#1", "ms": 130}, {"beeld": "emmers#2", "ms": 130}, {"beeld": "emmers#1", "ms": 130}, {"geluid": "klop"}, {"beeld": "emmers#0", "ms": 100}]},
			{"id": "kraan", "ding": "kraan", "vlak": [230, 168, 36, 108], "geluid": "krak", "doet": [{"beeld": "kraan#draai1", "ms": 130}, {"beeld": "kraan#draai2", "ms": 130}, {"beeld": "kraan#draai3", "ms": 130}, {"beeld": "kraan", "ms": 130}, {"geluid": "krak"}, {"beeld": "kraan#draai1", "ms": 130}, {"beeld": "kraan#draai2", "ms": 130}, {"beeld": "kraan#draai3", "ms": 130}, {"beeld": "kraan", "ms": 100}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [52, 124, 36, 38], "geluid": "klik", "doet": [{"beeld": "lantaarn#aan", "ms": 500}, {"beeld": "lantaarn#uit", "ms": 140}, {"beeld": "lantaarn#aan", "ms": 600}, {"beeld": "lantaarn#uit", "ms": 100}]},
			{"id": "deur", "ding": "deur", "vlak": [96, 160, 72, 70], "geluid": "krak", "doet": [{"schud": 1}, {"deeltjes": "druppel", "aantal": 3}]},
			{"id": "bord6", "ding": "bord6", "vlak": [172, 173, 48, 36], "geluid": "touw", "doet": [{"schuif": [2, 0], "ms": 180}, {"schuif": [-4, 0], "ms": 260}, {"terug": true}]},
			{"id": "bord1", "ding": "bord1", "vlak": [146, 114, 66, 38], "geluid": "klop", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_de_emmers", 62, 318, "emmers"), _verstop("bij_de_bolder", 112, 306), _verstop("bij_de_kraan", 226, 314, "kraan"), _verstop("op_de_smalle_kade", 50, 254), _verstop("voor", 168, 342)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = TINT
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("glinster", Vector2i(0, 0), Los.glinster, _reeks(4), ver)
	_lus("glinster", range(4), 420)
	_los("rook", Vector2i(39, 8), Los.rook, _reeks(6), ver)
	_lus("rook", range(6), 320)
	_los("deur", Vector2i(M.NAAD, M.DEUR[3]), Deur.deur, {"heel": {}, "scheur": {"stand": "scheur"}, "straal": {"stand": "straal"}}, ver)
	_los("bord1", Los.midden(M.BORD1), Los.bord, {"": {"nr": 1}}, ver)
	_los("bord4", Los.midden(M.BORD4), Los.bord, {"": {"nr": 4}}, ver)
	_straks("straal", M.GAT, Deur.straal, _reeks(4), {"rij": 266})
	verschoven("straal", "straal#0", Vector2i.ZERO)
	_los("eenden", M.EENDEN, Los.eenden, {"0": {}, "1": {"beeld": 1}, "duikt": {"duikt": true}}, {"rij": 268})
	_lus("eenden", [0, 1], 560)
	_straks("fles", M.FLES, Los.fles, _reeks(2), {"rij": 269})
	verschoven("fles", "fles#0", Vector2i.ZERO)
	_los("badkuip", M.BADKUIP, Los.badkuip, {"0": {}, "1": {"beeld": 1}, "eend": {"eend": true}, "emmer": {"eend": true, "emmer": true}}, {"rij": 276})
	_lus("badkuip", [0, 1], 700)
	_straks("badkuip_voor", M.BADKUIP, Los.badkuip, {"0": {"voor": true}, "1": {"voor": true, "beeld": 1}}, {"rij": 279})      # zet deze erbij als er iemand in bad zit
	_los("paal", M.PAAL, Los.paal)
	for nr: int in [2, 3]: _los("bord%d" % nr, Los.midden(Los.VAKKEN[nr]), Los.bord, {"": {"nr": nr}}, {"rij": M.PAAL.y + 1})
	_los("lantaarn", M.LANTAARN, Los.lantaarn, {"uit": {}, "aan": {"aan": true}})
	_los("bord5", Los.midden(M.BORD5), Los.bord, {"": {"nr": 5}}, {"rij": M.LANTAARN.y + 1})
	_los("kraan", M.KRAAN, Los.kraan, {"": {}, "draai1": {"slinger": 1}, "draai2": {"slinger": 2}, "draai3": {"slinger": 3}, "hijst": {"hijst": true}})
	_los("bord6", Los.midden(M.BORD6), Los.bord, {"": {"nr": 6}}, {"rij": M.KRAAN.y + 1})
	_los("emmers", M.EMMERS, Los.emmers, _reeks(3))
	lichtjes.append([M.LAMP, 96, Palet.LICHT_D])
	lichtjes.append([Vector2i(19, 52), 40, Palet.LICHT_D])
	platen["lantaarn@avond"] = nachtplaat(platen["lantaarn#aan"], M.LANTAARN)
	for d in dingen: if d.id == "lantaarn": d["avond"] = "lantaarn@avond"
	for q: Array in [[M.PAAL.x - 2, M.PAAL.y, 4], [M.LANTAARN.x - 1, M.LANTAARN.y - 2, 2], [M.KRAAN.x - 8, M.KRAAN.y, 16], [M.EMMERS.x - 16, M.EMMERS.y, 30]]: _bezet(q[0], q[1], q[2])

func bouw_boven() -> void:
	maat(270, BOVEN)
	tint = TINT
	for y in BOVEN: for x in b: punt(x, y, Sluis.hemel(x, y - BOVEN, avond))
	if avond: for s: Array in Sluis.sterren(BOVEN, 23): punt(s[0], s[1], Color("#FFF3D8"), s[2])
	else: wolk(64, 70, 50, 6)
	_plak(Sluis.teken(avond).klaar(func(x: int, y: int) -> float: return Sluis.licht(x, y - M.BOVEN, avond)), 0, 0, SPUL)
	if avond: for i in b * h: if _laag[i] == SPUL: _kl[i] = _avondkleur(_kl[i], i % b, i / b)

func _schilder() -> void:
	for y in range(0, 240): for x in b: punt(x, y, Sluis.hemel(x, y, avond))
	if avond:
		for s: Array in Sluis.sterren(56, 11):
			if Vector2(s[0], s[1]).distance_to(Vector2(M.MAAN)) > 22.0: punt(s[0], s[1], Color("#FFF3D8"), s[2])
	else:
		wolk(104, 27, 46, 4)
		wolk(160, 46, 26, 9)
	_plak(Sluis.teken(avond).klaar(func(x: int, y: int) -> float: return Sluis.licht(x, y - M.BOVEN, avond)), 0, -M.BOVEN, GROND)
	if avond: for q: Array in Sluis.maanpad():
		punt(q[0], q[1], q[2], 0.9 if q[1] < 100 else 0.8)
		_laag[q[1] * b + q[0]] = LUCHT                                               # dit licht wordt niet omgekleurd
