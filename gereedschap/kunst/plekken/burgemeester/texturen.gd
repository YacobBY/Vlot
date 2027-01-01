# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De werkkamer van burgemeester Reiger. "eigen/wand": notenhouten panelen, wijnrood behang met rijtjes visjes, een lijst van stuc en het plafond;
## "eigen/parket": visgraat; "eigen/tapijt": petrol met een gouden rand, op de millimeter recht (maat in plek.gd).
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const SOORTEN := ["wand", "parket", "tapijt"]
const LAT := 42
const STUC := 148
const NOOT := [Color("#C79A76"), Color("#A87A5C"), Color("#8C6250"), Color("#734E45"), Color("#5B3D3A")]
const WIJN := [Color("#D08A86"), Color("#BC6F70"), Color("#A95E63"), Color("#904E58")]
const VISJE := ["a...aaa..", "aa.aaaaa.", "aaaaaaaba", "aa.aaaaa.", "a...aaa.."]
const TAPIJT := [30.0, 30.0, 86.0, 86.0]
const STEMPELS := {}

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"parket": return _parket(p, zaad)
		"tapijt": return _tapijt(p)
	return _wand(px, zaad)

static func _wand(px: Vector2i, zaad: int) -> Color:
	var links := px.x < 600
	var a := px.x if links else px.x - 840
	var y := px.y
	var c: Color
	if y < 6: c = NOOT[4]
	elif y == 6: c = NOOT[1]
	elif y < LAT - 5:
		var i := posmod(a - 2, 30)
		if i == 0: c = NOOT[4]
		elif i >= 5 and i <= 25 and y >= 11 and y <= LAT - 10:
			if y == LAT - 10 or i == 5: c = NOOT[4]
			elif y == 11 or i == 25: c = NOOT[1]
			else: c = NOOT[2] if Ruis.vlek(a * 0.5, y * 0.15, 3.0, zaad) < 0.62 else NOOT[2].lerp(NOOT[3], 0.4)
		else: c = NOOT[3] if i > 1 else NOOT[2]
	elif y < LAT: c = [NOOT[4], NOOT[2], NOOT[1], NOOT[0], NOOT[3]][y - LAT + 5]
	elif y < STUC:
		c = WIJN[2]
		var kol := a / 18
		var j := (y - LAT) + (9 if kol & 1 else 0)
		var x := a % 18 - 5
		var r := posmod(j, 18) - 6
		x = 8 - x                                                              # op allebei de wanden zwemmen ze naar de hoek
		if x >= 0 and x < 9 and r >= 0 and r < 5:
			var t: String = VISJE[4 - r][x]
			if t == "a": c = WIJN[1]
			elif t == "b": c = WIJN[3]
		if y < LAT + 2: c = WIJN[3]
		elif y == STUC - 1: c = WIJN[3]
	elif y < STUC + 16:
		var j := y - STUC
		c = [Color("#C9B59F"), Color("#E8D8BF"), Color("#F8ECD6"), H.MESSING[2], H.MESSING[1], Color("#E8D8BF"), Color("#D8C5AC"), Color("#E8D8BF"), Color("#F1E3CB"), Color("#FBF2E0"), Color("#F8ECD6"), Color("#E8D8BF"), Color("#D8C5AC"), Color("#F1E3CB"), Color("#FBF2E0"), Color("#C9B59F")][j]
		if j in [6, 7, 8] and (a / 4) % 2 == 0: c = Color("#CDB9A0")           # tandlijst
	else: c = Color("#EFE0CA") if (y / 3 + a / 40) % 9 else Color("#E6D5BD")
	var d := (y - 128) / 22.0 + (0.5 if (px.x + y) % 2 else 0.0)
	if d > 0.0: c = H.keer(c, Vector3.ONE.lerp(Vector3(0.60, 0.55, 0.64), clampf(floorf(d) / 6.0, 0.0, 1.0)))
	return c

## Visgraat: blokjes van 4 bij 12, om en om langs x en langs z.
static func _parket(p: Vector2i, zaad: int) -> Color:
	const W := 4
	var i := floori(p.x / float(W))
	var j := floori(p.y / float(W))
	var d := posmod(i - j, 6)
	var langs_x := d < 3
	var nr := Vector2i(i - d, j) if langs_x else Vector2i(i, j - (5 - d))
	var t := Ruis.punt(nr.x, nr.y, zaad + int(langs_x))
	var c: Color = H.HONING[2] if langs_x else H.HONING[2].lerp(H.HONING[3], 0.38)
	c = c.lerp(H.HONING[1], 0.32) if t > 0.70 else (c.lerp(H.HONING[3], 0.28) if t < 0.25 else c)
	var naad := posmod(p.y, W) == 0 or (d == 0 and posmod(p.x, W) == 0) if langs_x else posmod(p.x, W) == 0 or (d == 5 and posmod(p.y, W) == 0)
	return c.lerp(H.HONING[4], 0.36) if naad else c

static func _tapijt(p: Vector2i) -> Color:
	var r := minf(minf(p.x - TAPIJT[0], TAPIJT[2] - 1 - p.x), minf(p.y - TAPIJT[1], TAPIJT[3] - 1 - p.y))
	var P: Array = H.PETROL
	var c: Color = P[3]
	if r < 1.0: c = P[4]
	elif r < 3.0: c = H.MESSING[2]
	elif r < 4.0: c = P[4]
	elif r < 9.0:
		c = Color("#9E5560")
		var om: bool = minf(p.x - TAPIJT[0], TAPIJT[2] - 1 - p.x) > minf(p.y - TAPIJT[1], TAPIJT[3] - 1 - p.y)
		var l := fposmod((p.x if om else p.y) - 49.5, 8.0) - 4.0               # vier gelijke ruitjes aan elke kant, geen halve
		var ver := maxf(minf(p.x - TAPIJT[0], TAPIJT[2] - 1 - p.x), minf(p.y - TAPIJT[1], TAPIJT[3] - 1 - p.y))
		if absf(l) + absf(r - 6.0) <= 2.6 and ver > 11.0: c = H.MESSING[1]
	elif r < 10.0: c = P[4]
	elif r < 11.0: c = H.MESSING[2]
	else:
		var i := posmod(p.x - 34, 8)                                         # een veld vol dezelfde stippen, op gelijke afstand
		var j := posmod(p.y - 34, 8)
		if (i == 0 and j == 0) or (i == 4 and j == 4): c = P[1]
	return c
