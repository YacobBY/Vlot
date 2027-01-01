# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw_portret.gd"
## De kokmeeuw, hoort bij meeuw@kap.gd: een bruine kap tot over zijn kin, witte randen om zijn ogen, een donkerrode snavel.
const P := preload("res://kern/dieren/meeuw@kap.gd")

func maten() -> Dictionary: return super().merged({"oog": [12.5, 50.0, 5.6, 6.2]}, true)

func _ogen(m: Dictionary) -> void:
	var q := _r(44, 47)
	d.bol(q.x, q.y, 24.0, 20.0, P.KAP, {"op": true, "e": 2.3, "hoek": scheef})
	q = _r(44, 60)
	d.bol(q.x, q.y, 17.0, 11.0, P.KAP, {"op": true, "e": 2.1, "hoek": scheef})
	super(m)

func _blossen(m: Dictionary, _kleur: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var w := _r(44 + s * float(m["wang"][0]), m["wang"][1])
		d.stip(w.x, w.y, 3.6, 2.0, Color("#B56A62"))

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if not (dicht or gevoel in ["lacht", "schrik"]): d.stip(x, y, rx + 2.6, ry + 2.6, WIT)
	if (dicht and gevoel != "lacht"): return d.boog(x, y + 1.5, rx, -2.4, Color("#F3E7DC"), 2)
	if gevoel == "lacht": return d.boog(x, y + 2, rx * 1.1, 5.0, Color("#F3E7DC"), 2)
	super(x, y, rx, ry, s)

func mondlijn() -> Color: return Color("#F0B8A8")
