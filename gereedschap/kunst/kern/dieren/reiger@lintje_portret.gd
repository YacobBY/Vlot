# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger_portret.gd"
## Portret van Reiger met zijn lintje, hoort bij reiger@lintje.gd.
func lijf() -> void:
	super()
	d.hoeken([[56, 79], [65, 78], [64.5, 87], [57, 87.5]], Color("#4F7FBA"), {"rand": 0.5, "rond": 0.4})
	d.hoeken([[59, 79], [62.4, 78.6], [62, 87], [59.4, 87.2]], Color("#FBF6EC"), {"op": true, "rond": 0.2})
	d.bol(61, 91.5, 4.9, 4.7, Color("#F3BE48"), {"rand": 0.6, "val": 1, "e": 2.0})
	d.stip(61, 91.5, 2.5, 2.4, Color("#E8824A"))
	d.stip(61.9, 90.6, 0.9, 0.9, Color("#FFF6DC"))
