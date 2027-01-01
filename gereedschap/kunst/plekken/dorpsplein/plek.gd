# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het plein van het dorp in de winter (verhaal 2). In de hoek de toren waar een staart uit hangt; links en rechts huizen onder een dik pak sneeuw; vooraan twee borden. Het midden is leeg: daar past een beest zo groot als een huis.
const Tex := preload("res://plekken/dorpsplein/texturen.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")
const O := Vector2i(122, 134)
const BEEST := Vector2(135, 264)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "Het plein", "gebied": "dorp", "geluid": "winter", "avond": true,
		"vloer": [v(112, 188), v(128, 182), v(150, 168), v(252, 219), v(264, 236), v(264, 346), v(10, 346), v(10, 314), v(86, 306), v(92, 262), v(38, 230), v(80, 206)],
		"staan": {"speler": v(108, 334) + [1], "maatje": v(168, 330) + [2], "beest": v(BEEST.x, BEEST.y) + [0], "stoep": v(194, 198) + [3], "stoep2": v(160, 181) + [0], "toren": v(108, 200) + [0], "rechts": v(232, 334) + [3]},
		"eigen_zit": ["beest", "stoep2", "toren"],
		"uitgangen": [
			{"id": "toren", "naar": "torenhal", "vlak": [90, 130, 36, 48], "loop": v(110, 190), "richting": "deur"},
			{"id": "tuin", "naar": "dorpstuin", "vlak": [236, 318, 34, 42], "loop": v(250, 336), "richting": "rechts"}],
		"grapjes": [
			{"id": "klok", "ding": "klok", "geluid": "tiktak", "doet": b_("klok", [[1, 130], [2, 130], [3, 130], [0, 130], [1, 130], [2, 130], [3, 130], [0, 100]]) + [{"geluid": "bel"}]},
			{"id": "sneeuwpop", "ding": "sneeuwpop", "geluid": "plop", "doet": b_("sneeuwpop", [[1, 400], [2, 700], [3, 300], [2, 220], [3, 300], [1, 300], [0, 100]])},
			{"id": "slee", "ding": "slee", "geluid": "hee", "doet": b_("slee", [[1, 400], [2, 300], [1, 260], [0, 100]]),
				"derde": b_("slee", [[1, 260], [2, 260], [3, 1300], [0, 100]])},
			{"id": "dak", "ding": "dakplof", "vlak": [22, 96, 52, 40], "geluid": "schuif", "doet": b_("dakplof", [[1, 260], [2, 160]]) + [{"geluid": "plof"}] + b_("dakplof", [[3, 300], [4, 1400], [0, 100]])},
			{"id": "vogel", "ding": "vogel", "vlak": [226, 116, 36, 36], "geluid": "vleugels", "doet": b_("vogel", [[2, 130], [3, 130], [2, 130], [3, 130], [0, 260]]) + [{"geluid": "noot"}] + b_("vogel", [[1, 300], [0, 160], [1, 400], [0, 100]])}],
		"verstop": [
			{"id": "bij_pop", "x": v(64, 216)[0], "z": v(64, 216)[1], "y": 0, "achter": ""},
			{"id": "bij_lantaarn", "x": v(232, 232)[0], "z": v(232, 232)[1], "y": 0, "achter": ""},
			{"id": "midden", "x": v(135, 250)[0], "z": v(135, 250)[1], "y": 0, "achter": ""},
			{"id": "vooraan", "x": v(210, 338)[0], "z": v(210, 338)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var w := v(px, py)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func bouw() -> void:
	maat(270, 360, O)
	tint = Vector3(0.47, 0.53, 0.72)
	lucht("winter", 130, {"zon": Vector2i(222, 26), "maan": Vector2i(222, 26)})
	wolk(48, 24, 44, 3)
	wolk(196, 58, 30, 7)
	verte("heuvels/sneeuw", 128, 46, {"zaad": 6, "nevel": 0.15, "schuif": 30})
	verte("bos/ver", 130, 12, {"zaad": 4, "nevel": 0.45, "schuif": 60})
	# --- de grond
	grond("sneeuw", 124)
	vlak(vak(0, 0, 260, 260), "eigen/plein")
	pad([[11, 24], [22, 34], [48, 46], [67, 60], [96, 92], [118, 128]], 13, "eigen/pad", {"rafel": 0.7})
	pad([[20, 24], [44, 22], [84, 24], [120, 30]], 7, "eigen/pad", {"rafel": 0.8})
	strooi(["glinster"], overal(), 26, {"op": ["sneeuw", "eigen"]})
	# --- de huizen
	var n := avond
	zet("woning", 6, 19, {"los": false, "p": {"om": true, "lang": 25, "hoog": 23, "nok": 15, "muur": Palet.PLEISTER, "dak": Palet.DAKPAN, "deur": 4, "deurrij": Palet.MINT, "luik": Palet.MINT, "ramen": [[20 - 2, 9, 5, 8]], "schoorsteen": 14, "nacht": n, "zaad": 2}})
	zet("woning", 6, 45, {"los": false, "p": {"om": true, "lang": 26, "hoog": 25, "top": "punt", "muur": Palet.BAKSTEEN, "dak": Palet.BLAUW, "deur": 3, "deurrij": Palet.GEEL, "ramen": [[17, 9, 6, 9]], "nacht": n, "zaad": 5}})
	zet("woning", 20, 6, {"los": false, "p": {"lang": 30, "hoog": 24, "nok": 16, "muur": [Palet.GEEL[0], Palet.GEEL[0].lerp(Palet.PLEISTER[1], 0.5), Palet.PLEISTER[2]], "dak": Palet.DAKPAN, "deur": 11, "deurrij": Palet.NAALD.slice(1), "pot": true, "ramen": [[24, 9, 4, 9]], "schoorsteen": 19, "nacht": n, "zaad": 3}})
	zet("woning", 51, 6, {"los": false, "p": {"lang": 32, "hoog": 25, "top": "punt", "muur": Palet.MINT, "dak": Palet.DAKPAN, "deur": 18, "deurrij": Palet.BLAUW, "luik": Palet.BLAUW, "ramen": [[7, 9, 5, 9]], "nacht": n, "zaad": 8}})
	# --- de toren
	zet("toren", 0, 0, {"los": false, "d": 30, "p": {"nacht": n}})
	ding("klok", "klok", 0, 0, 4, {"d": 31, "lus": false, "blok": false, "schaduw": false})
	ding("staart", "staart", 21, 9, 2, {"y": 31, "d": 6, "ms": 700, "blok": false})
	# --- langs de huizen: de stoep, of de soep
	ding("stoep", "stoep", 20, 8, 1, {"d": -40, "blok": false, "schaduw": false})
	ding("soep", "soep", 20, 8, 3, {"d": -40, "ms": 320, "blok": false})
	ding("poten", "poten", v(0, 0)[0], v(0, 0)[1], 1, {"ver": true, "blok": false})
	dingen[-1]["x"] = (196.0 - O.y + (80.0 - O.x) / 2.0) / 2.0
	dingen[-1]["z"] = (196.0 - O.y - (80.0 - O.x) / 2.0) / 2.0
	# --- op het plein
	los("sneeuwpop", "sneeuwpop", 54, 212, 4, {"lus": false, "blok": false})
	blok.append([v(54, 212)[0] - 5, v(54, 212)[1] - 5, v(54, 212)[0] + 5, v(54, 212)[1] + 5])
	los("dakplof", "dakplof", 42, 196, 5, {"lus": false, "blok": false, "d": 10})
	zet("lantaren", v(246, 226)[0], v(246, 226)[1], {"p": {"aan": n}})
	los("vogel", "roodborst", 246, 226, 4, {"y": 43, "d": 3, "lus": false, "blok": false})
	los("slee", "slee", 40, 340, 4, {"lus": false})
	los("bord1", "bord", 41, 302, 1, {"p": {"zaad": 1}})
	los("bord2", "bord", 229, 312, 1, {"p": {"zaad": 4, "dak": Palet.ROOD}})
	for d in [["bord1", 41, 302], ["bord2", 229, 312]]: blok.append([v(float(d[1]) - 30, d[2])[0] - 1, v(float(d[1]) + 30, d[2])[1] - 1, v(float(d[1]) - 30, d[2])[0] + 1, v(float(d[1]) + 30, d[2])[1] + 1])
	# --- wat er hangt, rookt en valt
	ding("slinger", "slinger", v(0, 0)[0], v(0, 0)[1], 1, {"d": 300, "blok": false})
	dingen[-1]["x"] = (88.0 - O.y + (4.0 - O.x) / 2.0) / 2.0
	dingen[-1]["z"] = (88.0 - O.y - (4.0 - O.x) / 2.0) / 2.0
	dingen[-1]["d"] = 110
	platen["slinger#uit"] = platen["slinger#0"]
	beeldje("slinger#aan", "slinger", {"aan": 1})
	beeldje("slinger#aan2", "slinger", {"aan": 2})
	for i in 2: los("rook%d" % i, "rook", [52, 186][i], [88, 96][i], 4, {"als": "rook", "ver": true, "ms": 360 + i * 40})
	ding("vlokken", "vlokken", v(0, 0)[0], v(0, 0)[1], 4, {"ms": 280, "d": 900, "blok": false})
	ding("klokken", "klokken", v(0, 0)[0], v(0, 0)[1], 4, {"ms": 280, "d": 900, "blok": false})
	for d in dingen: if d.id in ["vlokken", "klokken"]:
		d["avond"] = d["beeld"][0]                     # die blijven wit in het donker
		d["x"] = (0.0 - O.y + (0.0 - O.x) / 2.0) / 2.0
		d["z"] = (0.0 - O.y - (0.0 - O.x) / 2.0) / 2.0
	vooraan("sneeuwhoop", 4, 366, {"maat": 1.5, "zaad": 3})
	vooraan("sneeuwhoop", 262, 366, {"maat": 1.5, "zaad": 7})
	# --- licht
	lichtje(v(246, 226)[0], v(246, 226)[1], 36, 60)
	lichtje(v(246, 226)[0], v(246, 226)[1], 0, 66)
	lichtje(32, 12, 12, 50)
	lichtje(12, 30, 12, 46)
	for d in [[41, 250], [229, 260]]: lichtjes.append([Vector2i(d[0], d[1]), 58, Palet.LICHT_D])      # de lampjes aan de borden
	for i in 4: platen["klok#%d@avond" % i] = uitsnede(_plaat("klok", {"beeld": i, "licht": true}), pixel(0, 0))      # 's avonds brandt er een lamp achter de wijzerplaat
	for d in dingen: if d.id == "klok": d["avond"] = "klok#0@avond"
	Kleur.minder(self)

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#86B2DD"), Color("#95BEE4"), Palet.LUCHT["winter"][0]], BOVEN, {"avond": [Color("#3F4480"), Color("#4E5393"), Palet.LUCHT["avond"][0]]})
	wolk(150, 84, 40, 5)
