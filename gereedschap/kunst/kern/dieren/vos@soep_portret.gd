# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/vos@hoed_portret.gd"
## Het portret van Vos bij vos@soep.gd.
const Soep := preload("res://kern/dieren/vos@soep.gd")

func kop(m: Dictionary) -> void:
	super(m)
	for q: Array in [[27, 42, 5.0, 12.0], [36, 41, 3.6, 7.0], [52, 41, 4.0, 9.0], [62, 42, 5.0, 14.0]]: d.bol(q[0], q[1] + q[3] * 0.4, q[2], q[3] * 0.8, Soep.SOEP, {"rand": 0.4, "val": 1})
	d.bol(63, 52, 3.4, 3.0, Color("#EE7F3B"), {"rand": 0.4})
	d.stip(28, 49, 1.6, 1.2, Color("#9CCB7C"))
