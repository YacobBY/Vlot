# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/beest_portret.gd"
## Portret van het beest met zijn veel te kleine vest aan (beest@vest.gd): onder zijn kin twee rode panden en een knoop die op knappen staat.
const Vest := preload("res://kern/dieren/beest@vest.gd")

func _zijkant() -> void:
	super()
	d.dy = 0.0
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 5, 91], [44 + s * 24, 82], [44 + s * 42, 78], [44 + s * 46, 99], [44 + s * 7, 99]], Vest.ROOD, {"rond": 3.0, "rand": 0.45, "val": 1})
		for i in 3: d.lijn(44 + s * (17 + i * 9), 88 - i * 3.0, 44 + s * (18 + i * 9), 97, Vest.BOORD)
	d.lijn(38, 94, 50, 94, Vest.BOORD, 2)
	d.bol(44, 94, 4.6, 4.4, Vest.KNOOP, {"rand": 0.5})
	for q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]: d.px(43 + q[0], 93 + q[1], Vest.KNOOP.darkened(0.35))
