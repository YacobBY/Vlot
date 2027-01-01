# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het tulpenveld achter het hek: brede banen in een kleur, langs z, met een groen voortje ertussen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["tulpen"]
const STEMPELS := {}
const BANEN := [Palet.ROZE, Palet.GEEL, Palet.ROOD, Palet.WITHOUT, Palet.LILA, Palet.GEEL, Palet.ROZE, Palet.ROOD]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var baan := floori(p.x / 7.0)
	var x := posmod(p.x, 7)
	var rij: Array = BANEN[posmod(baan, BANEN.size())]
	var r := Ruis.punt(px.x >> 1, px.y, zaad)
	if x == 0: return Palet.GRAS[4] if r < 0.6 else Palet.GRAS[3]
	if x == 6: return Palet.GRAS[3] if r < 0.5 else (rij[3] if rij != Palet.WITHOUT else rij[2])
	if r < 0.20: return Palet.GRAS[3]
	if r < 0.46: return rij[1]
	return rij[2] if rij != Palet.WITHOUT else rij[1 if r < 0.8 else 0]
