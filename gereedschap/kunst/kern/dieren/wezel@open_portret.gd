# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/wezel_portret.gd"
## Puntkomma met zijn jasje open, hoort bij wezel@open.gd: naast zijn hals zie je de wijnrode voering, met aan elke kant een strookje.
const O := preload("res://kern/dieren/wezel@open.gd")

func lijf() -> void:
	super()
	d.dy = 0.0
	d.hoeken([[31, 86], [57, 86], [60, 99], [28, 99]], C["b"], {"rond": 3.0, "op": true})
	d.hoeken([[37, 82], [51, 82], [54, 99], [34, 99]], C["l"], {"rond": 3.0, "op": true})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 15, 84], [44 + s * 37, 77], [44 + s * 45, 99], [44 + s * 16, 99]], Wezel.JAS, {"rand": 0.5, "rond": 3.0, "val": 1})
		d.hoeken([[44 + s * 16, 86], [44 + s * 35, 80], [44 + s * 42, 99], [44 + s * 17, 99]], O.BIES, {"rond": 2.0, "op": true})
		d.hoeken([[44 + s * 16, 87.5], [44 + s * 33.6, 82], [44 + s * 40, 99], [44 + s * 17, 99]], O.ZIJDE, {"rond": 2.0, "op": true})
		d.hoeken([[44 + s * 19, 89.5], [44 + s * 34, 86], [44 + s * 36, 92], [44 + s * 20, 95]], O.STROOK, {"rand": 0.4, "rond": 0.6})

func voor(_m: Dictionary) -> void: pass                    # de knoop is los
