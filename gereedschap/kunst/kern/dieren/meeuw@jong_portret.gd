# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw_portret.gd"
## De jongste meeuw, hoort bij meeuw@jong.gd: gespikkeld, een grotere pluk, grote ogen en lichte wenkbrauwen die hoog staan.
const J := preload("res://kern/dieren/meeuw@jong.gd")

func kop(m: Dictionary) -> void:
	super(m)

func _ogen(m: Dictionary) -> void:
	for q: Array in [[30, 36], [38, 33], [52, 34], [60, 38], [24, 46], [65, 48], [45, 37], [27, 66], [62, 67], [56, 31], [34, 41], [22, 57], [67, 58]]:
		var w := _r(q[0], q[1])
		d.stip(w.x, w.y, 1.7, 1.2, J.SPIKKEL)
	super(m)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var was := gevoel
	if gevoel == "neutraal" and not dicht: gevoel = "blij"          # hij kijkt niet brutaal: zijn ogen staan helemaal open
	super(x, y, rx + 0.6, ry + 0.6, s)
	gevoel = was

func _wenkbrauwen(q: Array) -> void:
	if gevoel in ["neutraal", "blij"]:
		for s: float in [-1.0, 1.0]:
			var w := _r(44 + s * float(q[0]), float(q[1]) - float(q[3]))
			d.lijn(w.x - s * 4.0, w.y - 6.0, w.x + s * 4.0, w.y - 5.2, C["w"], 2)
	else: super(q)
