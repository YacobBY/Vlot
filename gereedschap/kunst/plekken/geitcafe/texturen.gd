# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het cafe van Geit van binnen. "eigen/wand": groen beschot met een richel, okergeel pleisterwerk, en daarboven een balk en de planken van het plafond.
## "eigen/tegel": grote tegels in crème en saliegroen, in het midden wat lichter gelopen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const SOORTEN := ["wand", "tegel"]
const LAT := 34
const BALK := 132
const STEMPELS := {"kruim": ["eE"], "kruim2": ["e"], "blaadje": [".y", "yY"]}

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	return _tegel(p, zaad) if soort == "tegel" else _wand(px, zaad)

static func _wand(px: Vector2i, zaad: int) -> Color:
	var links := px.x < 600
	var a := px.x if links else px.x - 840
	var y := px.y
	var G: Array = H.GROEN
	var c: Color
	if y < 5: c = G[4]
	elif y == 5: c = G[2]
	elif y < LAT - 4:
		var i := posmod(a, 10)
		c = G[2] if i > 1 else (G[4] if i == 0 else G[1].lerp(G[2], 0.4))
		if Ruis.punt(a / 10, 2, zaad) > 0.7 and i > 1: c = G[2].lerp(G[3], 0.35)
	elif y < LAT: c = [G[4], G[2], G[1], G[0]][y - LAT + 4]
	elif y < BALK:
		c = Color("#FBE9C4")
		var w := Ruis.wolk(a, y * 1.3, 40.0, zaad + (2 if links else 8))
		if w > 0.60: c = Color("#F8E3BA")
		elif w < 0.30: c = Color("#FDF0D4")
		if y < LAT + 2: c = Color("#E6CB9C")
	elif y < BALK + 12:
		var j := y - BALK
		c = H.HONING[3] if j > 1 and j < 10 else (H.HONING[5] if j < 2 else H.HONING[2])
		if j > 2 and j < 9 and Ruis.vlek(a, j * 5.0, 9.0, zaad) > 0.66: c = H.HONING[4].lerp(H.HONING[3], 0.4)
	else:
		var j := (y - BALK - 12) % 15
		var rij := (y - BALK - 12) / 15
		c = H.HONING[2].lerp(H.HONING[3], 0.35 + 0.4 * Ruis.punt(rij, (a + rij * 37) / 90, zaad))
		if j == 0: c = H.HONING[5]
		elif j == 14: c = H.HONING[2]
	var d := (y - 122) / 24.0 + (0.5 if (px.x + y) % 2 else 0.0)
	if d > 0.0: c = H.keer(c, Vector3.ONE.lerp(Vector3(0.58, 0.54, 0.62), clampf(floorf(d) / 6.0, 0.0, 1.0)))
	return c

static func _tegel(p: Vector2i, zaad: int) -> Color:
	const M := 11
	var i := floori(p.x / float(M))
	var j := floori(p.y / float(M))
	var licht := (i + j) % 2 == 0
	var t := Ruis.punt(i, j, zaad)
	var c: Color = Color("#F9EACD") if licht else Color("#B9C9A4")
	if t > 0.75: c = c.lerp(Color("#FFF8E8"), 0.4)
	elif t < 0.2: c = c.lerp(Color("#D9BF94"), 0.16)
	if posmod(p.x, M) == 0 or posmod(p.y, M) == 0: return c.lerp(Color("#98907A"), 0.30)
	if Ruis.wolk(p.x, p.y, 26.0, zaad + 3) > 0.60: c = c.lerp(Color("#E9D2A8"), 0.16)
	return c
