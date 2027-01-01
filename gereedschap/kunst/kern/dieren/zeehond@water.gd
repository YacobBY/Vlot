# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/zeehond.gd"
## Zeehond in de gracht, zonder zijn petje: dat hangt aan de bel (Bron, het gerucht: *De portier is een beest in het water*). Het voetpunt ligt op het water.
const Water := preload("res://onderdelen/bron/water.gd")
func _pet(_t: Transform3D) -> void: pass
func plaat(naam: String, rot: int) -> Art.Plaat:
	return Water.in_water(super(naam, rot), -10, 18.0, 1 if naam.ends_with("B") else 0, 3.0 if rot in [0, 1] else -3.0)
