# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Een rechte vaart tussen twee kades, voor Schrappen: hier gaat de klapbrug overheen (die is een los ding).
const MAP := "res://plekken/gracht"
const Weer := preload("res://plekken/gracht/weer.gd")
const Gev := preload("res://plekken/gracht/gevels.gd")
const DIEP := 16

func bouw() -> void:
	maat(252, 168, Vector2i(96, 34))
	lucht(Weer.DAG, 44, {})
	for q: Array in [[40, 36, 84, 3, 1], [200, 30, 70, 14, 1]]: Weer.wolk(self, q[0], q[1], q[2], q[3], q[4])
	grond("eigen/klinker", 15, {"zij": "eigen/muur"})
	var achter := vak(-200, -200, 400, 9)
	var voor := vak(-200, 43, 400, 400)
	water(zonder(overal(), samen(achter, voor)), {"soort": "eigen/water", "diep": DIEP, "oever": ""})
	vlak(achter, "eigen/stoep")
	var m := _stof("eigen/rand")
	for g: Gebied in [achter, voor]: _elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void: if a > -2.6: _mt[i] = m)
	strooi(["grasje", "blaadje"], vak(0, 46, 130, 100), 14, {"zaad": 5})
	var o := -62
	for i in 7:
		var br: int = [24, 25, 23, 26, 24, 25, 24][i]
		zet("huis", o, 0, {"los": false, "p": {"breed": br, "hoog": [34, 30, 36, 31, 35, 30, 34][i], "top": ["trap", "klok", "hals", "tuit"][i % 4], "muur": [Gev.ROOD_STEEN, Gev.OKER_STEEN, Gev.BRUIN_STEEN, Gev.GRIJS_STEEN][i % 4], "dak": Gev.LEI, "luik": [Gev.GROEN, Gev.BORDEAUX][i % 2], "zaad": 3 + i}})
		o += br
