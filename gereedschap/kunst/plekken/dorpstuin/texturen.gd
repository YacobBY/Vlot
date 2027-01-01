# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de tuin: de vijver waar de avondlucht in spiegelt, en een pad van platgetrapt zand met stapstenen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["vijver", "pad"]

## De lucht in de vijver: achteraan het licht van de einder, vooraan het paars van boven.
const SPIEGEL := [Color("#FBD9C2"), Color("#EFC6CC"), Color("#D5B8D6"), Color("#B4ABD8"), Color("#949CD2"), Color("#7C8BC6")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	if soort == "pad": return _pad(p, px, zaad)
	var t := clampf((px.y - 74.0) / 56.0, 0.0, 0.999)
	var golf := (Ruis.vlek(px.x + px.y * 0.6, px.y * 3.4, 30.0, zaad) - 0.5) * 0.44 + (Ruis.vlek(px.x, px.y * 4.0, 11.0, zaad + 3) - 0.5) * 0.16
	var i := clampi(int((t + golf) * 6.0), 0, 5)
	var r := Ruis.heel(floori((px.x + Ruis.heel(0, px.y, zaad) % 40) / 9.0), px.y, zaad + 8) % 100
	if r < 7 and px.y % 3 == 0 and posmod(px.x + Ruis.heel(0, px.y, zaad) % 40, 9) < 2 + r % 5: i = maxi(0, i - 2)
	return SPIEGEL[i]

static func _pad(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var w := Ruis.wolk(p.x, p.y, 11.0, zaad)
	var c: Color = Palet.ZAND[2] if w > 0.42 else Palet.ZAND[2].lerp(Palet.ZAND[3], 0.5)
	if w > 0.66: c = Palet.ZAND[1].lerp(Palet.ZAND[2], 0.5)
	var r := Ruis.punt(px.x, px.y, zaad + 2)
	return Palet.ZAND[4] if r < 0.025 else (Palet.ZAND[1] if r > 0.985 else c)
