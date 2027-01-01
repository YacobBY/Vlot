# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De moestuin (Hup, het spelletje Het plakspoor), van wat hoger gezien. Een breed, licht pad slingert om vijf ronde bedden heen; daar kruipt Krul, en alles wat ernaast ligt
## kan aan zijn spoor blijven plakken. Achteraan de warme muur met een deurtje, en een oud raam ertegenaan.
## Waar alles staat is `maten.gd`, in kunstpixels; de losse dingen staan in `spullen.gd`.
const M := preload("res://plekken/moestuin/maten.gd")

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De moestuin", "gebied": "dorp", "geluid": "wind",
		"vloer": M.vv([[6, 102], [264, 102], [264, 350], [6, 350]]),
		"staan": {"speler": M.v(146, 330) + [1], "maatje": M.v(102, 322) + [0], "krul": M.v(60, 342) + [1], "deur": M.v(198, 104) + [3], "midden": M.v(132, 176) + [0], "links": M.v(108, 120) + [0], "rechts": M.v(206, 212) + [3]},
		"eigen_zit": ["krul", "deur", "midden", "links", "rechts", "maatje"],
		"uitgangen": [{"id": "deur", "naar": "beekweg", "vlak": [180, 28, 38, 54], "loop": M.v(198, 106), "richting": "achter"}],
		"grapjes": [
			{"id": "muis", "ding": "muis", "geluid": "piep", "doet": [{"beeld": "muis#1", "ms": 300}, {"hop": 4}, {"hop": 4}, {"beeld": "muis#1", "ms": 400}, {"beeld": "muis#0", "ms": 100}]},
			{"id": "kool", "ding": "kool", "vlak": [116, 112, 42, 36], "geluid": "plop", "doet": b_("kool", [[1, 260], [2, 1100], [1, 220], [0, 100]]), "derde": b_("kool", [[1, 260], [2, 600]]) + [{"geluid": "glinster"}, {"deeltjes": "ster"}] + b_("kool", [[3, 150], [4, 150], [3, 150], [4, 150], [3, 150], [4, 150], [3, 150], [4, 150], [0, 100]])},
			{"id": "gieter", "ding": "gieter", "vlak": [86, 72, 46, 36], "geluid": "druppel", "doet": b_("gieter", [[1, 200], [2, 200], [1, 200], [2, 200], [0, 100]])},
			{"id": "klimop", "ding": "klimop", "vlak": [70, 12, 86, 44], "geluid": "blaadjes", "doet": [{"schud": 1}, {"deeltjes": "blad"}]},
			{"id": "pompoen", "ding": "bed2", "vlak": [164, 128, 84, 46], "geluid": "blaadjes", "doet": b_("bed2", [[1, 320], [2, 1200], [1, 240], [0, 100]])},
			{"id": "bij", "ding": "bij", "vlak": [0, 228, 38, 36], "geluid": "vleugels", "doet": [{"schuif": [26, -20], "ms": 360}, {"wacht": 160}, {"schuif": [20, 16], "ms": 320}, {"wacht": 160}, {"schuif": [-46, 4], "ms": 520}, {"terug": true}]}],
		"verstop": [
			_schuil("bij_de_muur", 150, 106), _schuil("tussen_de_bedden", 134, 176), _schuil("bij_de_bloemen", 74, 262), _schuil("rechtsonder", 236, 340)],
	}

static func _schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := M.v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := M.v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "y": 0, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

## Iets plats tegen de achtergrond, met het voetpunt op een pixel.
func plat(naam: String, px: float, py: float, p := {}) -> void:
	var w := voxel(px, py)
	zet(naam, w.x, w.y, {"ver": true, "blok": false, "schaduw": false, "spiegel": false, "p": p})

func _lucht_boven() -> Array: return [Color("#8CC6EE"), Color("#7FBDEA"), Color("#74B3E5"), Color("#6AA9DF")]

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij := _lucht_boven()
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 36.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	wolk(84, BOVEN - 26, 52, 5)
	wolk(214, BOVEN - 70, 38, 4)

func _ov(x: float, y: float, rx: float, ry: float) -> Gebied:
	# een ovaal dat in beeld rx breed en ry hoog is: een veelhoek in voxels
	var l: Array = []
	for i in 28:
		var h := TAU * i / 28.0
		l.append([(y + sin(h) * ry - M.O.y + (x + cos(h) * rx - M.O.x) / 2.0) / 2.0, (y + sin(h) * ry - M.O.y - (x + cos(h) * rx - M.O.x) / 2.0) / 2.0])
	return veelhoek(l)

func bouw() -> void:
	maat(270, 360, M.O)
	lucht("dag", 74, {})
	wolk(150, 15, 44, 3)
	# --- de grond: het lichte pad is overal, het gras ligt erin
	grond("eigen/pad", M.MUUR - 6)
	var gras := {"rafel": 0.5, "rand": "gras/wei", "randbreed": 1.2}
	vlak(samen(_ov(70, M.MUUR, 104, 22), samen(_ov(254, M.MUUR + 4, 40, 20), _ov(146, M.MUUR, 34, 12))).ruw(2.0), "gras", gras)
	for q in M.BED: vlak(_ov(q[0].x, q[0].y + 1, q[1] + 15, q[2] + 11).ruw(1.6, 9.0, int(q[4])), "gras", gras)
	vlak(_ov(-6, 356, 62, 26).ruw(2.0), "gras", gras)
	vlak(_ov(276, 356, 84, 24).ruw(2.0), "gras", gras)
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 120, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein"], overal(), 16, {"op": ["gras"], "groep": 3})
	strooi(["kiezel"], overal(), 10, {"op": ["eigen"]})
	na_grond(_schaduw_muur)
	# --- achter de muur: kruinen
	plat("loofboom", 26, 70, {"zaad": 3, "maat": 0.62})
	plat("loofboom", 250, 62, {"zaad": 6, "maat": 0.52, "kleur": "geel"})
	plat("struik", 92, 34, {"zaad": 4, "maat": 0.8})
	plat("muur", 0, M.MUUR)
	# --- tegen de muur
	los("deur", "deur", M.DEUR, 3, {"lus": false, "ver": true})
	los("klimop", "klimop", Vector2(112, 26), 4, {"ms": 520, "ver": true, "p": {"ranken": [[[[-34, -2], [-10, -5], [14, -5], [38, 0]], 5.6], [[[-27, 1], [-30, 10], [-26, 19]], 4.4], [[[-12, 0], [-9, 15], [-13, 31]], 4.8], [[[6, 0], [8, 7], [6, 12]], 4.0], [[[25, 1], [29, 13], [25, 25]], 4.4]]}})
	# --- de bedden
	for i in M.BED.size():
		var q: Array = M.BED[i]
		los("bed%d" % (i + 1), "bed", q[0], {"wortel": 4, "bloem": 4, "pompoen": 3}.get(q[3], 1), {"ms": 480, "lus": q[3] != "pompoen", "p": {"rx": q[1], "ry": q[2], "soort": q[3], "zaad": q[4]}, "d": -4})
		var w := M.v(q[0].x, q[0].y)
		blok.append([w[0] - 9, w[1] - 9, w[0] + 9, w[1] + 9])
	# --- de dingen om te plakken
	for n: String in M.DINGEN:
		los(n, n, M.DINGEN[n], {"kool": 5, "gieter": 3, "muis": 2, "soep": 4, "vlag": 4}.get(n, 1), {"ms": 260 if n == "vlag" else 340, "lus": n in ["soep", "vlag"]})
	los("bij", "bij", Vector2(16, 246), 2, {"ms": 80, "d": 30, "y": 2})
	vooraan("pol", 256, 364, {"breed": 34, "hoog": 26, "zaad": 8, "bloem": Palet.GEEL, "bloemen": 3})
	vooraan("pol", 6, 364, {"breed": 30, "hoog": 24, "zaad": 3, "bloem": Palet.ROZE, "bloemen": 3})

## De muur legt een smalle, zachte schaduw op het gras.
func _schaduw_muur() -> void:
	for y in range(M.MUUR - 6, M.MUUR + 9):
		for x in b:
			if y > M.MUUR + 5 + int(2.0 * Ruis.vlek(x, 3.0, 9.0, 4)): continue
			if _laag[y * b + x] == GROND: punt(x, y, Color("#5B6E8C"), 0.26)
