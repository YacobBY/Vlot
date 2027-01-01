# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/koe_portret.gd"
## Koe als kok, hoort bij koe@kok.gd: haar koksmuts tussen haar horens, en onderaan de rand van haar bordje.
const Kok := preload("res://kern/dieren/koe@kok.gd")

func voor(_m: Dictionary) -> void:
	for q: Array in [[31, 9.5, 9.0, 8.0], [57, 9.5, 9.0, 8.0], [38, 6.5, 9.5, 7.0], [50, 6.5, 9.5, 7.0]]: d.bol(q[0], q[1], q[2], q[3], Kok.MUTS, {"e": 2.2, "val": 1})
	d.bol(44, 10.0, 16.0, 9.0, Kok.MUTS, {"e": 2.4})
	for q: Array in [[35, 11, 37, 17], [44, 9, 44, 17], [53, 11, 51, 17]]: d.lijn(q[0], q[1], q[2], q[3], Kok.MUTS.darkened(0.14))
	d.hoeken([[30, 17], [58, 17], [59.5, 27.5], [44, 29.5], [28.5, 27.5]], Kok.MUTS, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 2})

func _belletje() -> void:
	d.dy = 0.0
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 15, 87, 44 + s * 17, 93, Kok.TOUW, 2)
	d.hoeken([[20, 92], [68, 92], [68, 97], [20, 97]], Kok.PLANK, {"rond": 1.5, "rand": 0.5, "val": 1})
