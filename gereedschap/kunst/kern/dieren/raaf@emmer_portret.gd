# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/raaf_portret.gd"
## Raaf met een emmer op zijn kop, hoort bij raaf@emmer.gd. Hij kijkt alsof dat heel gewoon is.
const Z := preload("res://kern/dieren/raaf@emmer.gd")

func voor(_m: Dictionary) -> void:
	var w := 1.0 if gevoel != "schrik" else 0.0
	var h := 4.0 if gevoel == "schrik" else 0.0
	d.hoeken(_rs([[20, 36 - h], [25, 6 - h], [63, 6 - h], [68, 36 - h]]), Z.ZINK, {"rond": 5.0, "val": 2})
	d.hoeken(_rs([[22.4, 20 - h], [65.6, 20 - h], [66.0, 23 - h], [22.0, 23 - h]]), Z.ZINK_D, {"op": true, "rond": 1.0})
	d.hoeken(_rs([[24, 4 - h], [64, 4 - h], [64.5, 8 - h], [23.5, 8 - h]]), Z.ZINK_D, {"rond": 2.0, "rand": 0.3})
	d.hoeken(_rs([[17.5, 33.5 - h], [70.5, 33.5 - h], [70.5, 38.5 - h], [17.5, 38.5 - h]]), Z.ZINK_L, {"rond": 2.5, "rand": 0.4, "val": int(w) + 1})
	d.lijn(55, 11 - h, 57, 30 - h, Z.ZINK_L, 1)
