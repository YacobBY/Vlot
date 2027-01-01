# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/heremiet_portret.gd"
## Het portret van Heremiet in zijn vogelhuisje, hoort bij heremiet@huisje.gd: achter hem een gevel van lichtgroene planken onder een rood dak. Van schrik springt het dak een stukje op.
const Huisje := preload("res://kern/dieren/heremiet@huisje.gd")

func _huis() -> void:
	var op: float = {"schrik": -3.0, "lacht": -1.0}.get(gevoel, 0.0)
	d.hoeken([[64, 4 + op], [72, 4 + op], [72, 26 + op], [64, 20 + op]], Huisje.HOUT, {"rond": 2.0, "rand": 0.4})
	d.hoeken([[10, 44], [44, 12], [78, 44], [78, 92], [10, 92]], Huisje.MUUR, {"rond": 4.0, "rand": 0.3})
	for i in 6: d.lijn(maxf(11.0, 44.0 - (i * 11.0 + 9.0)), 26 + i * 11, minf(77.0, 44.0 + (i * 11.0 + 9.0)), 26 + i * 11, Huisje.MUUR_D)
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44, 4 + op], [44 + s * 46, 46 + op], [44 + s * 38, 53 + op], [44, 17 + op]], Huisje.DAK, {"rond": 3.0, "rand": 0.45, "val": 2})
		for i in 4: d.lijn(44 + s * (8 + i * 9.5), 12 + i * 8.6 + op, 44 + s * (4 + i * 9.5), 19 + i * 8.6 + op, Huisje.DAK_D)
	d.bol(44, 8 + op, 4.0, 4.0, Huisje.DAK_D, {"rand": 0.4})
