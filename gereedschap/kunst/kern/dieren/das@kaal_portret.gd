# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das_portret.gd"
## Das zonder pet, hoort bij das@kaal.gd: de strepen lopen door tot op zijn kruin, met een plukje ertussen.
func _pet(_y0: float, _w: float) -> void:
	d.hoeken([[22, 48], [25, 37], [34, 31], [54, 31], [63, 37], [66, 48], [58, 44], [30, 44]], C["l"], {"glad": 1, "rond": 6.0})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 7, 46], [44 + s * 8, 38], [44 + s * 11, 32], [44 + s * 18, 35], [44 + s * 20.5, 42], [44 + s * 20, 50]], C["d"], {"op": true, "glad": 1})
	for q: Array in [[41.0, 29.0, -20.0], [46.5, 27.5, 12.0]]: d.bol(q[0], q[1], 2.8, 6.0, C["l"], {"hoek": q[2], "rand": 0.3})
