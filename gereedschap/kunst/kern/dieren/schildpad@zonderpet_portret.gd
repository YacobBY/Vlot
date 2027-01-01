# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@tram_portret.gd"
## Portret van Schildpad van de tram zonder haar pet, hoort bij schildpad@zonderpet.gd: zilveren haar met een scheiding, en het knotje achter haar hoofd. De rest komt van schildpad@tram_portret.gd.
func _pet() -> void:
	var op: float = {"blij": -0.5, "sip": 1.0}.get(gevoel, 0.0)
	d.hoeken([[21, 51 + op], [21, 42 + op], [26, 34 + op], [34, 28.0 + op], [44, 26.0 + op], [54, 28.0 + op], [62, 34 + op], [67, 42 + op], [67, 51 + op], [63, 46 + op], [56, 41 + op], [47, 37.5 + op], [41, 36 + op], [34, 39.5 + op], [26, 45 + op]], T.ZILVER, {"glad": 2, "rond": 4.0, "rand": 0.5, "val": 2})
	for q: Array in [[41, 30, 30, 37], [37, 31, 25, 42], [44, 30.5, 56, 37], [50, 31, 63, 42]]: d.lijn(q[0], float(q[1]) + op, q[2], float(q[3]) + op, T.ZILVER_D)
