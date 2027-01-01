# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw_portret.gd"
## Meeuw de fotograaf, hoort bij meeuw@foto.gd: de riem om zijn nek, en boven aan de rand van het beeld zijn camera.
const F := preload("res://kern/dieren/meeuw@foto.gd")

func lijf() -> void:
	super()
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 20, 76], [44 + s * 23.5, 76], [44 + s * 17, 99], [44 + s * 13, 99]], F.RIEM, {"rand": 0.5, "rond": 1.5})

## De camera hangt voor zijn borst, en beweegt niet met zijn kop mee.
func voor(_m: Dictionary) -> void:
	var was := d.dy
	d.dy = 0.0
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 20.5, 84], [44 + s * 23.0, 85], [44 + s * 16, 92], [44 + s * 13, 91]], F.RIEM, {"rand": 0.5, "rond": 1.5})
	d.hoeken([[38, 84], [50, 84], [51, 88], [37, 88]], F.ZWARTJE, {"rand": 0.4, "rond": 1.5})
	d.hoeken([[28, 88], [60, 88], [61, 102], [27, 102]], F.ZWARTJE, {"rand": 0.4, "rond": 2.0, "val": 1})
	d.hoeken([[28, 87], [60, 87], [60.5, 90], [27.5, 90]], F.ZILVER, {"rand": 0.4, "rond": 1.2})
	d.bol(44, 95, 7.6, 7.0, F.RING, {"rand": 0.5, "e": 2.0})
	d.stip(44, 95, 5.2, 4.8, F.GLAS)
	d.stip(46, 93, 1.6, 1.4, Color("#CFE8F8"))
	d.stip(55.5, 92.5, 1.5, 1.3, M.STIP_)
	d.dy = was
