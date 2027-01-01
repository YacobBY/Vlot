# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het water van de stapbeek: een groot, rustig vlak in brede banen. Langs onze kant is het ondiep en zie je het zand; langs de overkant spiegelt het gras.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/stapbeek/maten.gd")
const SOORTEN := ["beek"]

const W := [Color("#E4F7F6"), Color("#C6ECF0"), Color("#A9DEEB"), Color("#8FD0E6"), Color("#78BEDC"), Color("#64AACF"), Color("#5596BF")]

static func kleur(_p: Vector2i, px: Vector2i, _zaad: int, _soort: String) -> Color:
	px += M.O
	var x := float(px.x)
	var y := float(px.y)
	var af := y - M.achter_y(x)
	var vf := M.voor_y(x) - y
	# het gras van de overkant hangt als een zachte schaduw in het water
	var rand := 6.0 + 5.0 * Ruis.punt(px.x / 4, 2, 5)
	if af < rand: return W[5].lerp(Palet.GRAS[5], 0.40 if af < rand * 0.55 else 0.20)
	# ondiep: het zand schijnt erdoor
	var diep := 16.0 + 3.0 * sin(x * 0.045 + 0.6) + 3.0 * (Ruis.vlek(x, 2.0, 19.0, 6) - 0.5)
	if vf < diep:
		var k: Color = W[1].lerp(Palet.ZAND[1], 0.46) if vf < diep * 0.42 else W[2].lerp(Palet.ZAND[1], 0.20)
		if Ruis.punt(px.x / 5, px.y, 21) > 0.94: k = k.lerp(Color.WHITE, 0.40)
		return k
	# brede, platte banen; het midden is het diepst
	var golf := Ruis.wolk(x * 0.42 + y * 0.25, y * 2.1, 26.0, 4)
	var i := 4 if golf > 0.40 else 5
	if golf > 0.60: i = 3
	if vf < diep + 12.0: i -= 1
	elif af < rand + 7.0: i = mini(5, i + 1)
	return W[clampi(i, 2, 5)]
