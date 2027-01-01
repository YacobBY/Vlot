# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sneeuw op het plein: schoon en rustig, met een platgelopen pad naar de toren.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plein", "pad"]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var s: Array = Palet.SNEEUW
	var w := Ruis.wolk(p.x, p.y, 24.0, zaad)
	if soort == "pad":
		var t := Ruis.wolk(p.x, p.y, 6.0, zaad + 2)
		return s[3] if t > 0.60 else (s[2] if t > 0.38 else s[1])
	if Ruis.heel(px.x, px.y, zaad + 3) % 190 == 0: return s[3] if w > 0.5 else s[0]
	return s[0] if w > 0.52 else (s[1] if w > 0.30 else s[2])
