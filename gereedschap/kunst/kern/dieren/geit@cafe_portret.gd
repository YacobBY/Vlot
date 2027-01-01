# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/geit_portret.gd"
## Portret van Geit van het cafe: dezelfde kop, en onderaan haar gestreepte schort (geit@cafe.gd).
const Cafe := preload("res://kern/dieren/geit@cafe.gd")

func lijf() -> void:
	super()
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 11.0, 80], [44 + s * 14.5, 80], [44 + s * 20, 97], [44 + s * 15, 97]], Cafe.ROOD, {"op": true, "rond": 2.0})      # de banden om haar nek
	d.hoeken([[27, 90.5], [61, 90.5], [63, 97], [25, 97]], Cafe.WIT, {"op": true, "rond": 2.0, "plat": 0.2})
	for i in range(-2, 3): d.hoeken([[41.6 + i * 7.6, 90.5], [45.4 + i * 7.6, 90.5], [45.6 + i * 8.0, 97], [41.4 + i * 8.0, 97]], Cafe.ROOD, {"op": true, "rond": 2.0, "plat": 0.2})
	d.hoeken([[26.6, 89], [61.4, 89], [61.6, 91], [26.4, 91]], Cafe.ROOD, {"op": true, "rond": 1.0})
