# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het pad van de moestuin: heel licht, rustig zand, zodat je het spoor van Krul en alles wat er ligt goed ziet.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["pad"]
const Z := [Color("#FDF2D8"), Color("#F9E8C6"), Color("#F4DFB6"), Color("#EAD0A2")]

static func kleur(_p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var w := Ruis.wolk(px.x, px.y * 2.0, 34.0, zaad + 3)
	var i := 1 if w > 0.44 else 2
	if w > 0.66: i = 0
	var s := Ruis.heel(px.x, px.y, zaad + 9) % 1000
	if s < 7: return Z[3]
	if s < 10: return Palet.ZAND[4]
	if s > 993: return Z[0]
	return Z[i]
