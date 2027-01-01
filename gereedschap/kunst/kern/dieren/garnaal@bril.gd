# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/garnaal.gd"
## Garnaal heeft zijn bril gevonden: die staat nu op zijn neus. Alle houdingen zijn die van garnaal.gd (zoeken doet hij nu naar iets anders).
func _init(pak_ := "") -> void:
	super(pak_)
	gevonden = true
