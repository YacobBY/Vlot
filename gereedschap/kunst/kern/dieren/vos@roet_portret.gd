# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Vos na de boem, hoort bij vos@roet.gd: een zwarte snuit, en zijn oren naar achteren.
const Roet := preload("res://kern/dieren/vos@roet.gd")

func maten() -> Dictionary: return MATEN["vos"].merged({"lip": 66.5, "trek": []})

func lijf() -> void:
	kind = "vos"
	oor = "hang"
	_lijf()

func kop(m: Dictionary) -> void:
	_vos(m)
	d.hoeken([[28, 66], [34, 60], [44, 58], [54, 60], [60, 66], [62, 74], [54, 81], [44, 83], [34, 81], [26, 74]], Roet.ROET, {"op": true, "glad": 1})
	for q: Array in [[21, 58, 5, 3.4], [66, 50, 4, 3], [40, 41, 7, 4]]: d.bol(q[0], q[1], q[2], q[3], Roet.ROET_L, {"op": true})
	_neus(44, 63.5, 4.6, 3.3, Color("#2F2A33"))
	d.stip(45.5, 62.4, 1.2, 0.8, Color("#8D838C"))
	_mond(m)
	if open_ <= 1.0: d.boog(44, 72 + (3.0 if gevoel in ["sip", "boos"] else 0.0), 6.0, 2.2 if gevoel in ["sip", "boos"] else -2.2, Color("#A89CA6"), 1)
	for q: Array in [[38, 36, 34, 29], [44, 35, 45, 27], [49, 36, 54, 30]]: d.lijn(q[0], q[1], q[2], q[3], Roet.ROET_L, 2, false)
