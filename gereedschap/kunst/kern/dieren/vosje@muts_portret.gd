# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/vosje_portret.gd"
## Het vosje met zijn mutsje op, hoort bij vosje@muts.gd.
const Muts := preload("res://kern/dieren/vosje@muts.gd")

func voor(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11, 21, 4.6, 4.6, Muts.MUTS, {"rand": 0.4})
	d.hoeken([[22, 44], [23, 32], [31, 23], [44, 20.5], [57, 23], [65, 32], [66, 44], [44, 47]], Muts.MUTS, {"glad": 1, "rond": 5.0, "val": 2, "rand": 0.3})
	d.hoeken([[24, 30], [64, 30], [66, 35], [22, 35]], Muts.MUTS_L, {"op": true})
	d.hoeken([[20, 40], [32, 42], [44, 42.5], [56, 42], [68, 40], [68, 46], [56, 48.5], [44, 49], [32, 48.5], [20, 46]], Muts.MUTS_L, {"glad": 1, "rond": 2.5, "rand": 0.4, "val": 2})
	super(m)
