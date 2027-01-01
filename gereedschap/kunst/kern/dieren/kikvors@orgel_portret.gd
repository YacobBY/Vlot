# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/kikvors_portret.gd"
## Het portret van Kikvors met zijn draaiorgel, hoort bij kikvors@orgel.gd: onder zijn kin steken de koperen pijpen omhoog.
const Orgel := preload("res://kern/dieren/kikvors@orgel.gd")

func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 30, 78], [44 + s * 35, 80], [44 + s * 30, 99], [44 + s * 24, 99]], Orgel.RIEM, {"rand": 0.5, "rond": 1.5})
	for i in 9:
		var u := (i - 4) / 4.0
		var x := 44.0 + u * 25.0
		var y := 84.0 + u * u * 6.0
		d.hoeken([[x - 2.7, y], [x + 2.7, y], [x + 2.7, 99], [x - 2.7, 99]], Orgel.KOPER, {"rond": 2.0, "rand": 0.5})
		d.bol(x, y, 2.7, 1.3, Orgel.KOPER_D, {"rand": 0.4})
		d.lijn(floorf(x) - 1.0, floorf(y) + 6.0, floorf(x) + 1.0, floorf(y) + 6.0, Orgel.KOPER_D.darkened(0.3), 1)          # een recht spleetje: alles met een hoek lijkt op een letter
