# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/heremiet_portret.gd"
## Het portret van Heremiet in zijn laars, hoort bij heremiet@laars.gd: achter hem de schacht van een groene regenlaars, met twee lussen en een plakkertje.
const Laars := preload("res://kern/dieren/heremiet@laars.gd")

func _huis() -> void:
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 27, 9, 5.5, 9.0, Laars.RUBBER_D, {"rand": 0.45})
		d.bol(44 + s * 27, 9, 2.4, 5.6, Color("#FBEAD4").lerp(Laars.RUBBER_D, 0.55), {"rand": 0.0})
	d.hoeken([[12, 14], [76, 14], [80, 92], [8, 92]], Laars.RUBBER, {"rond": 7.0, "rand": 0.3})
	d.bol(44, 16, 34, 7.0, Laars.RUBBER_D, {"e": 2.4, "rand": 0.3})
	d.bol(44, 14.5, 29, 4.0, Heremiet.DIEP, {"e": 2.2})
	d.hoeken([[38, 25], [49, 23], [51, 33], [40, 35]], Laars.PLAK, {"glad": 1, "rond": 1.5, "rand": 0.45})
	for q: Array in [[14, 30, 14, 44], [18, 27, 18, 38]]: d.lijn(q[0], q[1], q[2], q[3], Laars.RUBBER.lightened(0.28))
