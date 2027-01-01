# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/grachtenhuis/basis.gd"
## De pannenkoekenboot: van opzij, op een goudgele zomeravond, varend naar rechts. Er is niemand aan boord, en toch wordt er gebakken en draait het roer. De stapel is zo hoog dat hij door het zeil steekt,
## het scheprad is gemaakt van koekenpannen, en onder het tafelkleed zit een verstekeling.
##   maten.gd  waar alles staat      oever.gd  de overkant, in vier stukken die rondlopen      boot.gd  de boot      los.gd  alles wat los is
## De volgorde van achter naar voren: achter.png (lucht en water), `oevers`, `boot`, en dan de rest. De oever schuift dus achter de boot langs: zet `oevers#0` en `oevers#1` naast elkaar
## (270 pixels uit elkaar) en schuif ze naar links; na `oevers#3` komt `oevers#0` weer.
const M := preload("maten.gd")
const Oever := preload("oever.gd")
const Boot := preload("boot.gd")
const Los := preload("los.gd")
const Vel2 := preload("res://plekken/loketten/vel.gd")
const Weer := preload("res://plekken/gracht/weer.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")
const HEMEL := [Color("#6DB3C8"), Color("#87C3CD"), Color("#A6D3CE"), Color("#C8E0C6"), Color("#E6E8B8"), Color("#F8E3A2"), Color("#FFD58C"), Color("#FFC67E")]
const NACHT := [Color("#1B2450"), Color("#232E5E"), Color("#2E3B6D"), Color("#3E4B7C"), Color("#535C8A"), Color("#706F97"), Color("#9584A0"), Color("#BE9EA2")]
const ZON := Vector2i(249, 104)

func _nul() -> Vector2i: return Vector2i(135, 264)

func gegevens() -> Dictionary:
	return {
		"naam": "De pannenkoekenboot", "gebied": "later", "geluid": "water", "grond": "hout", "avond": true,
		"vloer": [_v(66, 274), _v(246, 274), _v(252, 293), _v(66, 293)],
		"staan": {"speler": _sta(146, 290, 1), "maatje": _sta(90, 292, 0), "roer": _sta(226, 290, 2), "fornuis": _sta(78, 280, 2), "tafel": _sta(128, 280, 2), "boeg": _sta(238, 286, 0)},
		"eigen_zit": ["fornuis", "tafel", "boeg"],
		"uitgangen": [
			{"id": "stuurhut", "naar": "", "vlak": [214, 194, 40, 34], "loop": _v(230, 280), "richting": "deur"},
			{"id": "aanwal", "naar": "pontkade", "vlak": [0, 262, 36, 34], "loop": _v(72, 284), "richting": "links"}],
		"grapjes": [
			{"id": "toeter", "ding": "toeter", "vlak": [186, 156, 48, 34], "geluid": "toeter", "doet": _beeldjes("toeter", [["1", 420], ["0", 160], ["1", 800], ["0", 100]])},
			{"id": "roer", "ding": "roer", "vlak": [196, 232, 46, 38], "geluid": "kraak", "doet": _beeldjes("roer", [["1", 200], ["0", 200], ["1", 200], ["0", 300], ["1", 500], ["0", 100]])},
			{"id": "stapel", "ding": "stapel", "vlak": [146, 60, 46, 66], "geluid": "wiebel", "doet": _beeldjes("stapel", [["links", 280], ["2", 200], ["rechts", 280], ["2", 200], ["links", 220], ["2", 100]])},
			{"id": "meeuw", "ding": "meeuw", "vlak": [194, 120, 36, 34], "geluid": "krijs", "doet": _beeldjes("meeuw", [["1", 900], ["0", 300], ["1", 500], ["0", 100]]),
				"derde": _beeldjes("meeuw", [["1", 500], ["2", 1500], ["0", 100]])},
			{"id": "stroop", "ding": "stroop", "vlak": [118, 200, 28, 34], "geluid": "plof", "doet": _beeldjes("stroop", [["1", 260], ["0", 200], ["1", 320], ["2", 1800], ["0", 100]])},
			{"id": "tafel", "ding": "verstekeling", "vlak": [84, 236, 52, 30], "geluid": "giechel", "doet": _beeldjes("verstekeling", [["1", 700], ["0", 400], ["2", 1200], ["0", 100]]),
				"derde": _beeldjes("verstekeling", [["1", 500], ["3", 900], ["0", 500], ["2", 900], ["0", 100]])},
			{"id": "vlag", "ding": "vlag", "vlak": [54, 52, 44, 42], "geluid": "wind", "doet": _beeldjes("vlag", [["1", 90], ["2", 90], ["3", 90], ["0", 90], ["1", 90], ["2", 90], ["3", 90], ["0", 100]])}],
		"verstop": [_verstop("bij_het_fornuis", 82, 278), _verstop("onder_de_kar", 168, 276), _verstop("bij_de_boeg", 244, 286), _verstop("vooraan", 124, 290)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = Vector3(0.44, 0.50, 0.78)
	na_grond(_schilder)
	var ver := {"ver": true}
	var vier := {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}}
	_los("oevers", Vector2i(0, 0), func(p: Dictionary) -> Art.Plaat: return Oever.stuk(p["beeld"], false), vier, ver)
	_los("rook", Vector2i(234, 142), Los.rook, vier, ver)
	_lus("rook", range(4), 360)
	_los("vlag", M.MAST, Los.vlag, vier, ver)
	_lus("vlag", range(4), 220)
	_los("boot", Vector2i(135, M.WATER), func(p: Dictionary) -> Art.Plaat: return Boot.plaat(p.get("nacht", false)), {"": {}}, ver)
	_los("golven", Vector2i(0, 0), Los.golven, vier, ver)
	_lus("golven", range(4), 260)
	_los("scheprad", M.RAD, Los.scheprad, vier, ver)
	_lus("scheprad", range(4), 190)
	_los("damp", Vector2i(54, 226), Los.damp, vier, ver)
	_lus("damp", range(4), 320)
	_los("pan", Vector2i(54, 226), Los.pan, vier, ver)
	_lus("pan", [0, 0, 0, 0, 1, 2, 2, 3], 200)
	_los("toeter", Vector2i(218, 186), Los.toeter, {"0": {}, "1": {"beeld": 1}}, ver)
	_los("stapel", M.STAPEL, Los.stapel, {"2": {"hoogte": 2}, "1": {"hoogte": 1}, "0": {"hoogte": 0}, "links": {"hoogte": 2, "scheef": -1.0}, "rechts": {"hoogte": 2, "scheef": 1.0}}, ver)
	_los("meeuw", Vector2i(207, 152), Los.meeuw, {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}}, ver)
	_lus("meeuw", [0, 0, 0, 1, 1, 0], 640)
	_los("verstekeling", Vector2i(114, 264), Los.verstekeling, vier, ver)
	_los("stroop", Vector2i(127, 231), Los.stroop, {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}}, ver)
	_los("roer", Vector2i(M.ROER.x, 270), Los.roer, {"0": {}, "1": {"beeld": 1}}, ver)
	_lus("roer", [0, 0, 1, 1, 0, 1], 700)
	# --- licht
	for q: Array in M.LAMPIONNEN: lichtjes.append([Vector2i(q[0], q[1]), 46, Palet.LICHT_D])
	lichtjes.append([Vector2i(48, 246), 44, Palet.LICHT_D])
	lichtjes.append([Vector2i(228, 214), 44, Palet.LICHT_D])
	lichtjes.append([Vector2i(112, 286), 70, Palet.LICHT_D])
	# --- wat zelf licht geeft heeft een eigen avondplaat. De oever staat te ver weg voor onze lampionnen: die wordt alleen donker
	if not _al.has("nacht"):
		var n := {"boot": Oever.rond(nachtplaat(Boot.plaat(true), Vector2i(135, M.WATER)).img, 10)}
		var bewaar := lichtjes
		lichtjes = []
		for k in 4: n["oevers#%d" % k] = nachtplaat(Oever.stuk(k, true), Vector2i.ZERO).img
		lichtjes = bewaar
		_al["nacht"] = n
	for naam: String in _al["nacht"]: platen[naam + "@avond"] = Art.Plaat.new(_al["nacht"][naam], platen[naam].dx, platen[naam].dy)
	for d in dingen: if d.id in ["boot", "oevers"]: d["avond"] = d.beeld[0] + "@avond"
	if not avond: Kleur.minder(self)

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in h: for x in b: punt(x, y, _hemel(x, y - BOVEN))
	if avond: for i in 30: punt(Ruis.heel(i, 1, 23) % b, Ruis.heel(i, 2, 23) % BOVEN, Color("#FFF3D8"), [0.9, 0.5, 0.35][i % 3])
	else: Weer.wolk(self, 70, 88, 86, 5, 0)

func _hemel(x: int, y: int) -> Color:
	var t := 0.4 + 7.4 * clampf((y + 4.0) / 184.0, 0.0, 1.0) + minf(0.0, y + 4.0) / 120.0
	return (NACHT if avond else HEMEL)[clampi(Vel2.trap(t, x, y), 0, 7)]

func _schilder() -> void:
	for y in range(0, M.WAL + 2): for x in b: punt(x, y, _hemel(x, y))
	if avond:
		for i in 46: punt(Ruis.heel(i, 1, 11) % b, Ruis.heel(i, 2, 11) % 150, Color("#FFF3D8"), [0.95, 0.5, 0.35, 0.5][i % 4])
		_zon(Vector2i(222, 46), true, NACHT)
	else:
		_zon(ZON, false, HEMEL)
		for q: Array in [[54, 128, 96, 3, 2], [246, 142, 70, 8, 2], [128, 54, 88, 12, 1], [4, 46, 60, 6, 1]]: Weer.wolk(self, q[0], q[1], q[2], q[3], q[4])
	# het water: ver weg goud van de lucht, dichtbij diep blauwgroen
	var rij := [Color("#F3E3B0"), Color("#CFE0BE"), Color("#A3D0C4"), Color("#7BBCBD"), Color("#5CA5B0"), Color("#478CA1"), Color("#3A7690")]
	for y in range(M.WAL, h):
		for x in b:
			var t := (y - M.WAL) / 162.0
			var v := Ruis.vlek(x + y * 0.6, y * 3.2, 40.0, 3) * 0.6 + Ruis.vlek(x, y * 4.6, 15.0, 4) * 0.4
			var i := clampi(int(0.8 + t * 4.6 + (v - 0.5) * 2.6 + (0.5 if (x + y) % 2 else 0.0) * 0.4), 0, 6)
			var k: Color = rij[i]
			var af := absf(x - ZON.x) / (9.0 + (y - M.WAL) * 0.3)
			if not avond and af < 1.0 and y % 3 == 0 and Ruis.punt(x / 5, y, 3) < 0.8 - af * 0.6: k = Color("#FFF0C0")
			if avond and absf(x - 222.0) < 8.0 + (y - M.WAL) * 0.2 and y % 3 == 0 and Ruis.punt(x / 5, y, 3) < 0.4: k = Color("#F6E6C8")
			punt(x, y, k)
			_laag[y * b + x] = WATER
