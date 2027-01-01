# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De rand van de kade met open water ernaast, voor Schrappen: links kun je staan, rechts kun je erin vallen.
const MAP := "res://plekken/pontkade"
const Weer := preload("res://plekken/gracht/weer.gd")
const Ver := preload("res://plekken/pontkade/ver.gd")
const EIND := 46
const DIEP := 18

func bouw() -> void:
	maat(252, 168, Vector2i(40, 28))
	lucht(Weer.DAG, EIND + 2, {})
	for q: Array in [[40, 40, 74, 3, 2], [150, 44, 60, 9, 2], [214, 34, 70, 14, 1], [90, 22, 70, 22, 1]]: Weer.wolk(self, q[0], q[1], q[2], q[3], q[4])
	_plak(Ver.overkant([]), 40, EIND - 64, VERTE)
	grond("eigen/steen", EIND + 1 - DIEP, {"zij": "eigen/muur"})
	var kade := vak(-400, 21.5, 400, 400)
	water(zonder(overal(), kade), {"soort": "water/zee", "diep": DIEP, "oever": ""})
	var m := _stof("eigen/rand")
	_elke(kade, 0.0, func(i: int, a: float, _x: int, _z: int) -> void: if a > -4.2: _mt[i] = m)
	vlak(ovaal(50, 62, 6, 9).ruw(2.0), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.5})
	strooi(["grasje", "schelpje", "steentje", "veertje"], vak(0, 26, 130, 100), 18, {"zaad": 5})
	na_grond(_zee)
	zet("bolder", 6, 25, {"blok": false})
	zet("bolder", 76, 25, {"blok": false})

func _zee() -> void:
	for y in range(EIND + 1, h):
		for x in b:
			var q := y * b + x
			if y < EIND + 4 and _laag[q] != WATER:
				_laag[q] = WATER
				if _cel[q] < 0: _cel[q] = _cel[(y + 3) * b + x]
			if _laag[q] != WATER: continue
			var d := _oev[_cel[q]]
			var c := Ver.zee(x, y + Ver.EINDER - EIND)
			if d < 5 and (x * 3 + y) % 5 > 1: c = c.lerp(Color("#F6F8EC"), 0.62)
			elif d < 15: c = c.lerp(Color("#BFDCD8"), 0.34)
			punt(x, y, c)
