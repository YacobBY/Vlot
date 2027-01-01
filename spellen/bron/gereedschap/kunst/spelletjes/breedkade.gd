# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De pontkade van Monding, twee keer zo breed. Naar plekken/pontkade: dezelfde zee, snackbar en pont. De bovenste 40 rijen gaan eraf (vel.py).
const MAP := "res://plekken/pontkade"
const Weer := preload("res://plekken/gracht/weer.gd")
const Ver := preload("res://plekken/pontkade/ver.gd")
const DIEP := 22
const ZX := 270                 ## zoveel schuift de verte op

func bouw() -> void:
	maat(540, 400, Vector2i(262, 112))
	lucht(Weer.DAG, Ver.EINDER + 2, {"zon": Ver.ZON + Vector2i(ZX, 0)})
	for q: Array in [[60, 108, 96, 3, 2], [150, 116, 64, 9, 2], [532, 98, 76, 14, 2], [92, 84, 104, 22, 1], [226, 74, 90, 5, 1], [330, 96, 72, 8, 2], [420, 52, 108, 31, 1], [500, 74, 82, 12, 1], [30, 60, 110, 17, 0], [300, 52, 96, 19, 0]]:
		Weer.wolk(self, q[0], q[1], q[2], q[3], q[4], "", Ver.ZON.x + ZX)
	_plak(Ver.overkant([]), ZX, Ver.EINDER - 64, VERTE)
	grond("eigen/steen", Ver.EINDER + 1 - DIEP, {"zij": "eigen/muur"})
	var kade := vak(38.5, 46.5, 400, 400)
	var steiger := vak(92.5, 6.5, 106.5, 46.5)
	var plat := vak(13.5, 76.5, 38.5, 108.5)
	water(zonder(overal(), samen(kade, samen(steiger, plat))), {"soort": "water/zee", "diep": DIEP, "oever": ""})
	_rand(kade, 4.2)
	for g: Gebied in [steiger, plat]: _planken(g)
	vlak(ovaal(104, 92, 10, 6).ruw(2.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 2.0})
	vlak(ovaal(66, 104, 5, 8).ruw(2.0), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.5})
	strooi(["grasje", "schelpje", "wiertje", "steentje", "veertje"], vak(42, 50, 190, 190), 60, {"zaad": 5})
	na_grond(_schilder_zee)
	na_grond(_zonlicht)
	zet("snackbar", 31, 92, {"los": false, "p": {}, "blok": false})
	zet("luik", 31, 92, {"y": 10, "d": 20, "p": {"stand": "open"}, "blok": false, "schaduw": false})
	zet("lampjes", 36, 92, {"y": 24, "d": 21, "p": {"zonder_rand": true}, "blok": false, "schaduw": false})
	zet("pont", 72, 18, {"d": -14, "p": {}, "blok": false, "schaduw": false, "spiegel": false})
	for z: int in [12, 36]: zet("bolder", 94, z, {"blok": false})
	for q: Array in [[41, 60], [41, 126], [62, 48], [132, 48], [156, 48]]: zet("bolder", q[0], q[1], {"blok": false})
	zet("touwrol", 46, 140)
	zet("kreeftenkorf", 148, 54, {"p": {"draai": 1}})
	zet("zeepaal", 118, 50, {"blok": false, "p": {"hoog": 16}})
	zet("boei", 26, 30, {"y": -DIEP / 2.0, "d": -60, "blok": false})

func _rand(g: Gebied, breed: float) -> void:
	var m := _stof("eigen/rand")
	_elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void: if a > -breed: _mt[i] = m)

func _planken(g: Gebied) -> void:
	var dek := _stof("eigen/dek")
	var zij := _stof("eigen/palen")
	_elke(g, 0.0, func(i: int, _a: float, _x: int, _z: int) -> void:
		_mt[i] = dek
		_zy[i] = zij)

func _schilder_zee() -> void:
	for y in range(Ver.EINDER + 1, h):
		for x in b:
			var q := y * b + x
			if y < Ver.EINDER + 4 and _laag[q] != WATER:
				_laag[q] = WATER
				if _cel[q] < 0: _cel[q] = _cel[(y + 3) * b + x]
			if _laag[q] != WATER: continue
			var d := _oev[_cel[q]]
			var c := Ver.zee(x, y)
			if d < 5 and (x * 3 + y) % 5 > 1: c = c.lerp(Color("#F6F8EC"), 0.62)
			elif d < 15: c = c.lerp(Color("#BFDCD8"), 0.34)
			elif d < 26: c = c.lerp(Color("#BFDCD8"), 0.14)
			if _sch[_cel[q]] == 1: c = c.lerp(Color("#33505F"), 0.20)
			punt(x, y, c)
			if Ver.pad(x - ZX, y) > 0.0: punt(x, y, Color("#FFF0C8"), 0.85 if y < Ver.EINDER + 50 else 0.55)

func _zonlicht() -> void:
	for y in range(240, 390):
		for x in b:
			if _laag[y * b + x] != GROND or _stoffen[_mt[_cel[y * b + x]]].soort in ["plas", "nat"]: continue
			var d := Vector2((x - 290.0) / 220.0, (y - 310.0 - (x - 290.0) * 0.08) / 56.0).length()
			if d < 1.0: punt(x, y, Color("#FFE2A8"), 0.24 if d < 0.70 else (0.15 if (x + y) % 2 else 0.07))
