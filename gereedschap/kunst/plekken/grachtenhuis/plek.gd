# SPDX-License-Identifier: GPL-3.0-or-later
extends "basis.gd"
## Een smal grachtenhuis, opengeklapt als een poppenhuis, recht van voren gezien. De voorgevel staat links open als een deurtje. Vijf kamers boven elkaar, en wat de een doet merkt de ander:
## beneden graaft de mol een gat in zijn huiskamer; de beer slaapt onder een paraplu, want boven hem loopt het bad van het olifantje over; de uil leest, en de piano die bij hem stond hangt buiten
## aan de hijsbalk; en op zolder loopt de hamster in het hijsrad. Het geheim zit in het donker: zet licht4 op `licht4#uit`, en er staan sterren op de muur.
##   maten.gd  waar alles staat      buiten.gd  lucht, overkant, straat, dak en gevel      kamers.gd  de kamers van binnen      los.gd  alles wat los is
## De kamers zijn altijd verlicht getekend, ook in avond.png. `licht1` tot `licht5`: `#aan` is het peertje, `#uit` legt het donker over de kamer en over wie erin woont.
const M := preload("maten.gd")
const Buiten := preload("buiten.gd")
const Kamers := preload("kamers.gd")
const Los := preload("los.gd")
const Weer := preload("res://plekken/gracht/weer.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")

func _nul() -> Vector2i: return Vector2i(135, 291)

func gegevens() -> Dictionary:
	var grapjes := []
	for k in 5:
		var id_ := "licht%d" % (k + 1)
		var y: int = [251, 204, 157, 110, 62][k]
		var vak_ := [48, y, 98, 38] if k < 4 else [72, y, 62, 38]
		if k == 3: vak_ = [48, y, 98, 38]
		grapjes.append({"id": id_, "ding": id_, "vlak": vak_, "geluid": "klik", "doet": [{"beeld": id_ + "#uit", "ms": 1800 if k != 3 else 2600}, {"geluid": "klik"}, {"beeld": id_ + "#aan", "ms": 100}]})
	return {
		"naam": "Het grachtenhuis", "gebied": "later", "geluid": "stad", "grond": "steen", "avond": true,
		"vloer": [_v(8, 308), _v(262, 308), _v(262, 348), _v(8, 348)],
		"staan": {"speler": _sta(66, 334, 1), "maatje": _sta(128, 340, 2), "piano": _sta(208, 336, 2), "trap": _sta(150, 322, 2), "bel": _sta(192, 314, 2), "gevel": _sta(28, 318, 0)},
		"eigen_zit": ["trap", "bel", "gevel"],
		"uitgangen": [
			{"id": "links", "naar": "gracht", "vlak": [0, 308, 36, 50], "loop": _v(16, 334), "richting": "links"},
			{"id": "rechts", "naar": "marktplein", "vlak": [234, 326, 36, 34], "loop": _v(252, 338), "richting": "rechts"}],
		"grapjes": grapjes + [
			{"id": "bel", "ding": "bel", "vlak": [182, 252, 36, 42], "geluid": "bel", "doet": _beeldjes("bel", [["1", 130], ["0", 130], ["1", 130], ["0", 130], ["1", 160], ["0", 100]])},
			{"id": "piano", "ding": "piano", "vlak": [194, 180, 48, 38], "geluid": "touw", "doet": _beeldjes("piano", [["links", 260], ["1", 160], ["rechts", 260], ["1", 160], ["links", 240], ["1", 100]]) + [{"deeltjes": "noot"}],
				"derde": _beeldjes("piano", [["0", 700], ["1", 500], ["2", 1100], ["1", 100]]) + [{"deeltjes": "noot"}]},
			{"id": "kat", "ding": "kat", "vlak": [4, 160, 36, 46], "geluid": "miauw", "doet": _beeldjes("kat", [["3", 700], ["2", 160], ["3", 500], ["1", 300], ["0", 100]])}],
		"verstop": [_verstop("bij_de_gevel", 24, 316), _verstop("naast_de_trap", 104, 312), _verstop("bij_de_lantaarn", 232, 320), _verstop("vooraan", 176, 346)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = Vector3(0.45, 0.50, 0.78)
	na_grond(_schilder)
	var ver := {"ver": true, "licht": true}
	_los("rook", Vector2i(69, 27), Los.rook, {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}}, {"ver": true})
	_lus("rook", range(4), 380)
	var wie := [[Los.mol, Vector2i(84, 290), 620], [Los.beer, Vector2i(84, 242), 1500], [Los.olifant, Vector2i(88, 195), 1100], [Los.uil, Vector2i(93, 148), 1900], [Los.hamster, Vector2i(M.RAD), 170]]
	for k in 5:
		var id_ := "bewoner%d" % (k + 1)
		_los(id_, wie[k][1], wie[k][0], {"0": {"beeld": 0}, "1": {"beeld": 1}}, ver)
		_lus(id_, [0, 1] if k != 3 else [0, 0, 0, 1], wie[k][2])
	_los("druppel", Vector2i(80, 208), Los.druppel, {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}}, ver)
	_lus("druppel", [0, 0, 1, 2, 3], 240)
	for k in 5: _los("licht%d" % (k + 1), M.LAMPEN[k], Los.licht, {"aan": {"kamer": k, "aan": true}, "uit": {"kamer": k}}, ver)
	_los("kat", Vector2i(20, 188), Los.kat, {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}}, ver)
	_lus("kat", [0, 0, 1, 0, 2, 0, 1, 1], 620)
	_los("piano", Vector2i(M.KATROL.x, Los.HOOGTE[1]), Los.piano, {"1": {"beeld": 1}, "0": {"beeld": 0}, "2": {"beeld": 2}, "links": {"beeld": 1, "scheef": 3.0}, "rechts": {"beeld": 1, "scheef": -3.0}}, {"rij": 296})
	for q: Array in [["piano#0", 0], ["piano#2", 2]]:                    # zelfde voetpunt, andere hoogte
		var pl: Art.Plaat = platen[q[0]]
		platen[q[0]] = Art.Plaat.new(pl.img, pl.dx, pl.dy + Los.HOOGTE[q[1]] - Los.HOOGTE[1])
	_los("bel", Vector2i(190, 290), Los.bel, {"0": {}, "1": {"beeld": 1}}, {"rij": 297})
	_los("trapje", Vector2i(146, 311), Los.trapje)
	_bezet(134, 306, 24)
	_los("lantaarn", M.LANTAARN, Los.lantaarn, {"uit": {}, "aan": {"aan": true}})
	_bezet(M.LANTAARN.x - 4, M.LANTAARN.y, 8)
	lichtjes.append([Vector2i(M.LANTAARN.x, M.LANTAARN.y - 82), 52, Palet.LICHT_D])
	lichtjes.append([Vector2i(M.LANTAARN.x - 4, M.LANTAARN.y), 50, Palet.LICHT_D])
	lichtjes.append([Vector2i(112, 296), 74, Palet.LICHT_D])
	platen["lantaarn@avond"] = nachtplaat(platen["lantaarn#aan"], M.LANTAARN)
	platen["lantaarn#aan@avond"] = platen["lantaarn@avond"]
	for d in dingen: if d.id == "lantaarn": d["avond"] = "lantaarn@avond"
	if not avond: Kleur.minder(self)

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in h: for x in b: punt(x, y, Buiten.hemel(x, y - BOVEN, avond))
	if avond: for i in 30: punt(Ruis.heel(i, 1, 23) % b, Ruis.heel(i, 2, 23) % BOVEN, Color("#FFF3D8"), [0.9, 0.5, 0.35][i % 3])
	else: Weer.wolk(self, 150, 92, 90, 17, 0)

func _schilder() -> void:
	for y in range(0, 292): for x in b: punt(x, y, Buiten.hemel(x, y, avond))
	if avond: for i in 40: punt(Ruis.heel(i, 1, 11) % b, Ruis.heel(i, 2, 11) % 180, Color("#FFF3D8"), [0.95, 0.5, 0.35, 0.5][i % 4])
	else:
		Weer.wolk(self, 236, 150, 74, 14, 2)
		Weer.wolk(self, 226, 50, 82, 8, 1)
		Weer.wolk(self, 20, 24, 60, 6, 1)
	_plak(Buiten.teken(avond).klaar(Buiten.licht), 0, 0, GROND)
	_water()
	_plak(Kamers.teken().klaar(Kamers.licht), 0, 0, LUCHT if avond else GROND)      # in de avond brandt binnen het licht: daar wordt niets donkerder

## Het water van de gracht: de huizen aan de overkant, op hun kop en gebroken door de golfjes.
func _water() -> void:
	for y in range(251, 289):
		for x in range(184, 270):
			var diep := y - 250
			var golf: int = [0, 0, 1, 1, 0, 0, -1, -1][(y / 2) % 8]
			var bron := (247 - int(diep * 1.5)) * b + clampi(x + golf, 184, 269)
			var c: int = _kl[bron]
			c = _meng(c, 0x5F87A6 if not avond else 0x3A4C86, 0.40 + diep * 0.008)
			if y % 4 == 0 and Ruis.punt(x / 9, y, 6) < 0.22: c = _meng(c, 0xFCEBD2 if not avond else 0x8D95C8, 0.34)
			_kl[y * b + x] = c
			_laag[y * b + x] = GROND
