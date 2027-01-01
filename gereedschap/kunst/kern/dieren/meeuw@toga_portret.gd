# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw_portret.gd"
## De advocaat, hoort bij meeuw@toga.gd: een zwarte toga met een boord, en de bef eronder.
const T := preload("res://kern/dieren/meeuw@toga.gd")

func voor(m: Dictionary) -> void:
	super(m)
	d.dy = 0.0
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 9, 84], [44 + s * 30, 86], [44 + s * 46, 99], [44 + s * 4, 99]], T.TOGA, {"rand": 0.5, "rond": 2.0, "glad": 1})
		d.hoeken([[44 + s * 9, 84], [44 + s * 14, 84.5], [44 + s * 12, 99], [44 + s * 5, 99]], T.TOGA_L, {"op": true, "rond": 1.0})
	d.hoeken([[33, 82], [55, 82], [54, 87], [34, 87]], T.BEF, {"rand": 0.5, "rond": 1.5})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 0.6, 87], [44 + s * 6.6, 87], [44 + s * 8.6, 99], [44 + s * 1.4, 99]], T.BEF, {"rand": 0.5, "rond": 1.0})
