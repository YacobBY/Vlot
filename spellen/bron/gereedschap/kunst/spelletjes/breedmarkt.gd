# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De markt van Monding: een plein tussen hoge huizen, voor een grote foto. Met de gevels van plekken/gracht.
const MAP := "res://plekken/gracht"
const Weer := preload("res://plekken/gracht/weer.gd")
const Gev := preload("res://plekken/gracht/gevels.gd")

func bouw() -> void:
	maat(540, 360, Vector2i(270, 118))
	lucht(Weer.DAG, 124, {})
	for q: Array in [[70, 46, 110, 17, 0], [250, 70, 78, 4, 1], [460, 38, 120, 14, 0], [330, 30, 76, 6, 1]]: Weer.wolk(self, q[0], q[1], q[2], q[3], q[4])
	grond("eigen/klinker", 99, {})
	water(zonder(overal(), vak(-15, -15, 400, 400)), {"soort": "eigen/water", "diep": 6, "oever": ""})
	vlak(samen(vak(-60, -60, 10, 400), vak(-60, -60, 400, 10)), "eigen/stoep")
	vlak(ovaal(70, 66, 26, 26), "eigen/stoep", {"rand": "eigen/rand", "randbreed": 2.0})
	vlak(ovaal(70, 66, 20, 20), "eigen/klinker")
	vlak(ovaal(112, 64, 9, 6).ruw(2.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 2.0})
	vlak(ovaal(52, 118, 7, 4).ruw(1.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.5})
	strooi(["grasje", "blaadje", "blaadje", "blaadje2", "snipper"], vak(12, 12, 170, 170), 70, {"zaad": 3})
	na_grond(_zon2)
	var o := 0
	var steen := [Gev.ROOD_STEEN, Gev.OKER_STEEN, Gev.BRUIN_STEEN, Gev.GRIJS_STEEN]
	var luik := [Gev.GROEN, Gev.BORDEAUX]
	var tops := ["trap", "klok", "hals", "tuit"]
	for i in 6:
		var br: int = [25, 23, 27, 24, 26, 24][i]
		zet("huis", 2 + o, 0, {"los": false, "p": {"breed": br, "hoog": [42, 37, 45, 40, 36, 43][i], "top": tops[i % 4], "muur": steen[i % 4], "dak": Gev.LEI, "luik": luik[i % 2], "zaad": 3 + i, "schoorsteen": i % 3 == 1}})
		o += br
	o = 0
	for i in 6:
		var br: int = [24, 26, 23, 25, 24, 26][i]
		zet("huis", 0, 2 + o, {"los": false, "p": {"om": true, "breed": br, "hoog": [38, 44, 36, 41, 45, 38][i], "top": tops[(i + 1) % 4], "muur": steen[(i + 2) % 4], "dak": Gev.LEI, "luik": luik[(i + 1) % 2], "zaad": 13 + i, "schoorsteen": i % 3 == 2}})
		o += br
	for q: Array in [[16, 40], [16, 104], [44, 14], [110, 14]]: zet("kuipboom", q[0], q[1], {"p": {"zaad": q[0]}})
	zet("straatlamp", 40, 92, {"p": {}})
	zet("straatlamp", 100, 34, {"p": {}})

func _zon2() -> void:
	for y in range(190, 340):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var d := Vector2((x - 280.0) / 210.0, (y - 262.0 - (x - 280.0) * 0.06) / 60.0).length()
			if d < 1.0: punt(x, y, Color("#FFE2A8"), 0.24 if d < 0.70 else (0.15 if (x + y) % 2 else 0.07))
