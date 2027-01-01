# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@rood.gd"
## De andere broer van de brug (Bron, verhaal 2): in een blauwe regenjas, met een tramkaartje in zijn borstzak, en zijn drie haren de andere kant op gekamd. Verder is alles van zijn broer (schildpad@rood.gd).

func _init() -> void:
	super()
	jas = Color("#4C84C4")
	jas_d = Color("#335E98")
	jas_l = Color("#7FAEDF")
	briefje = ["qqqq", "qQQq", "qqqq"]
	haarkant = -1.0
