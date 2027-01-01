# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@bril_portret.gd"
## Das met geel stof op zijn bril, hoort bij das@stof.gd.
const Stof := preload("res://kern/dieren/das@stof.gd")

func voor(m: Dictionary) -> void:
	super(m)
	var y: float = m["oog"][1] + d.dy
	for s: float in [-1.0, 1.0]:
		for iy in range(-10, 11):
			for ix in range(-10, 11):
				if Vector2(ix + 0.5, iy + 0.5).length() >= 9.0: continue
				var n := posmod(ix * 7 + iy * 13 + ix * iy * 3, 11)
				d.px(int(44 + s * 12.0) + ix, int(y) + iy, Stof.STOF_L if n < 3 else (Stof.STOF.darkened(0.10) if n == 7 else Stof.STOF))
	for q: Array in [[41, 64], [47, 66], [36, 71], [53, 70]]: d.px(q[0], q[1] + int(d.dy), Stof.STOF)
