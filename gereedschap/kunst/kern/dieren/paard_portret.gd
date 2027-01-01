# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Paard, hoort bij paard.gd: een lang warmbruin gezicht met een witte bles, blonde manen die over haar schouder vallen, en een kuif tussen haar oren.
## Denkt ze na, dan zie je een van haar vier sokken.
const Paard := preload("res://kern/dieren/paard.gd")

func maten() -> Dictionary:
	return {"oog": [14.5, 49.5, 4.9, 5.9], "mond": [83.0, 7.5], "hoed": [30.0, 18.0], "hals": [90.0, 19.0], "wang": [16.5, 63.0], "trek": ["wimper"]}

func lijf() -> void:
	d.bol(44, 128, 36, 42, C["b"], {"e": 2.4})
	d.bol(44, 104, 19, 32, C["b"], {"e": 2.6})

func kop(m: Dictionary) -> void:
	var zak := open_ if gevoel != "schrik" else 2.0 + mond * 2.4
	_manen()
	_oren()
	d.bol(44, 46, 21, 19, C["b"], {"e": 2.4, "val": 2})
	d.hoeken([[23.5, 47], [64.5, 47], [62, 62], [58.5, 76], [56, 86], [32, 86], [29.5, 76], [26, 62]], C["b"], {"glad": 2, "rond": 6.0, "val": 3})
	d.hoeken([[38, 27], [50, 27], [49, 44], [47.5, 62], [50, 74], [38, 74], [40.5, 62], [39, 44]], C["l"], {"glad": 2, "op": true, "rond": 2.0, "plat": 0.4})
	_ogen(m)
	var neus: Color = (C["b"] as Color).lerp(C["l"], 0.42)
	d.bol(44, 84.0 + zak * 0.9, 11.5, 6.0, (C["b"] as Color).lerp(C["l"], 0.30), {"e": 2.3, "plat": 0.1, "rand": 0.3})
	d.bol(44, 78.0, 15.5, 9.0, neus, {"e": 2.5, "plat": 0.05})
	d.bol(44, 72.0, 4.0, 5.5, C["l"], {"op": true, "plat": 0.4})
	for s: float in [-1.0, 1.0]:                                                     # neusgaten
		d.stip(44 + s * 7.6, 76.0, 2.3, 1.9, Color("#7C4C40"))
		d.boog(44 + s * 7.6, 73.2, 2.8, 1.4, neus.darkened(0.16))
	_mond(m)
	_lokken()

## Haar manen vallen aan een kant over haar schouder; aan de andere kant komt er een lok achter haar kaak vandaan.
func _manen() -> void:
	var k := Paard.MANEN_P
	var s := Paard.MANEN_D
	d.hoeken([[36, 16], [22, 26], [13, 42], [10, 60], [9, 78], [13, 92], [19, 99], [33, 99], [33, 60]], k, {"glad": 2, "rond": 4.0, "rand": 0.35})
	d.hoeken([[52, 18], [64, 28], [70, 44], [71, 60], [66, 76], [60, 80], [56, 60]], k, {"glad": 2, "rond": 4.0, "rand": 0.35})
	for q: Array in [[24, 32, 17, 52, 16, 74], [20, 50, 19, 70, 23, 90], [26, 44, 24, 62, 26, 82]]:
		d.lijn(q[0], q[1], q[2], q[3], s)
		d.lijn(q[2], q[3], q[4], q[5], s)
	d.lijn(64, 38, 66, 56, s)
	d.lijn(66, 56, 63, 72, s)

func _lokken() -> void:
	var k := Paard.MANEN_P
	for q: Array in [[[40, 20], [33, 24], [29, 33], [30, 41], [35, 36], [40, 30]], [[48, 20], [55, 24], [58, 31], [56, 38], [51, 33], [47, 29]], [[40, 19], [50, 19], [51, 29], [47, 41], [42, 47], [42, 38], [38, 29]]]:
		d.hoeken(q, k, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 1})
	d.lijn(45, 24, 46, 32, Paard.MANEN_D)
	d.lijn(46, 32, 44, 40, Paard.MANEN_D)
	d.bol(44, 19.5, 8.5, 5.0, k, {"e": 2.2, "rand": 0.3})

## Kleine spitse oren, met een licht hart.
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [14.0, 17.0, 8.0], "hang": [23.0, 27.0, 78.0], "plat": [20.0, 23.0, 54.0]}.get(st, [15.5, 18.0, 18.0])      # [opzij, rij, hoek]
		var h := deg_to_rad(q[2])
		var as_ := Vector2(s * sin(h), -cos(h))
		var dw := Vector2(-as_.y, as_.x)
		for laag in 2:
			var f := 1.0 if laag == 0 else 0.60
			var pt: Array = []
			for i in 16:
				var a := TAU * i / 16.0
				var t := cos(a)
				var w: Vector2 = Vector2(44 + s * q[0], q[1]) + as_ * (t * 12.5 * f - laag * 0.6) + dw * (sin(a) * 6.6 * f * (1.0 - 0.45 * t))
				pt.append([w.x, w.y])
			if laag == 0: d.hoeken(pt, C["b"], {"rond": 4.0, "rand": 0.4, "val": 1})
			else: d.hoeken(pt, C["e"], {"op": true, "rond": 3.0, "plat": 0.4})

## Nadenken: haar hoef tegen haar kin, met de rode sok eraan.
func _poot() -> void:
	var q: Array = Paard.SOKKEN[3]
	d.dy = 0.0
	d.hoeken([[52, 95], [64, 86], [74, 97], [56, 99]], q[0], {"rand": 0.5, "rond": 3.0})
	d.lijn(58, 90, 66, 99, q[1], 2)
	d.lijn(62, 87, 71, 97, q[1], 2)
	d.bol(57, 88, 6.8, 6.0, Paard.HOEF_P, {"e": 2.6, "rand": 0.5, "val": 1})
