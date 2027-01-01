# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger_portret.gd"
## Burgemeester Reiger, hoort bij reiger@ketting.gd: zijn gouden ambtsketting, met een blauwe penning.
const K := preload("res://kern/dieren/reiger@ketting.gd")

func lijf() -> void:
	super()
	for i in 15:
		var t := i / 14.0
		var x := lerpf(18.0, 70.0, t)
		var y := 79.0 + 13.0 * (1.0 - pow(absf(t - 0.5) * 2.0, 1.9))
		d.bol(x, y, 2.9, 2.5, K.GOUD if i % 2 else K.GOUD_D, {"rand": 0.5, "val": 1})
	d.bol(44, 92.5, 6.4, 6.0, K.GOUD, {"rand": 0.7, "val": 1, "e": 2.0})
	d.stip(44, 92.5, 3.9, 3.6, Color("#3F7CC0"))
	d.stip(45.3, 91.2, 1.2, 1.2, Color("#CFE6F8"))
