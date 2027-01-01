# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das_portret.gd"
## Das met zijn bril op, hoort bij das@bril.gd: twee grote ronde glazen in een rood montuur.
const Bril := preload("res://kern/dieren/das@bril.gd")

func voor(m: Dictionary) -> void:
	var y: float = m["oog"][1] + d.dy
	for s: float in [-1.0, 1.0]:
		for iy in range(-14, 15):
			for ix in range(-14, 15):
				var r := Vector2(ix + 0.5, iy + 0.5).length()
				var x := int(44 + s * 12.0) + ix
				if r < 9.0 and (ix - iy) in [5, 6, 9] and ix > -2: d.px(x, int(y) + iy, Color("#EAF6FB"))
				if r >= 9.0 and r <= 11.2: d.px(x, int(y) + iy, Bril.MONTUUR if iy - ix < 7 else Bril.MONTUUR_D)
		for i in 7: for j in 2: d.px(int(44 + s * (23 + i)), int(y) - 2 - i / 2 + j, Bril.MONTUUR)
	for x in range(42, 47): for j in 2: d.px(x - 1, int(y) - 2 + j, Bril.MONTUUR)
	super(m)
