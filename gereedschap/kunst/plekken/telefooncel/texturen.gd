# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De telefooncel van binnen. "eigen/cel": ijzeren platen in petrol en crème, met klinknagels, en daarboven laatjes, rij op rij, het donker in.
## "eigen/vloer": lange planken, honingkleurig. Het kleed (een draaischijf) tekent plek.gd zelf.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const SOORTEN := ["cel", "vloer"]
const LAT := 30                  ## hoogte van de lambrisering, in pixels
const LADES := 116               ## vanaf deze hoogte (pixels) zijn het laatjes
const STEMPELS := {"prop": [".ww.", "wwWw", "WwwW", ".WW."], "snipper": ["ww", ".W"], "knipsel": [".wwww", "wWWWw", "wwwww", ".www."]}

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	return _vloer(p, px, zaad) if soort == "vloer" else _cel(px, zaad)

static func _cel(px: Vector2i, zaad: int) -> Color:
	var links := px.x < 600
	var a := px.x if links else px.x - 840
	var y := px.y
	var P: Array = H.PETROL
	var c: Color
	if a < 5 and y >= LADES: c = P[2] if a > 1 else P[3]
	elif y < 5: c = P[4]
	elif y == 5: c = P[2]
	elif y < LAT - 4:
		var i := posmod(a - 4, 26)
		if i in [0] : c = P[3]
		elif i == 25: c = P[1]
		elif i >= 4 and i <= 21 and y >= 9 and y <= LAT - 8:
			if y == LAT - 8 or i == 4: c = P[3].lerp(P[4], 0.4)
			elif y == 9 or i == 21: c = P[1]
			else: c = P[2].lerp(P[3], 0.55)
		else: c = P[2]
	elif y < LAT: c = P[3] if y == LAT - 4 else (P[0] if y == LAT - 1 else P[1])
	elif y < LADES - 8:
		# crème ijzer: brede platen met een naad en een rij klinknagels
		var i := posmod(a + 20, 62)
		c = H.CREME[1]
		if Ruis.wolk(a, y, 34.0, zaad + (3 if links else 9)) > 0.60: c = H.CREME[1].lerp(H.CREME[2], 0.45)
		if i == 0: c = H.CREME[3]
		elif i == 1: c = H.CREME[0]
		elif i in [4, 5] and posmod(y - LAT, 14) in [6, 7]: c = H.CREME[3] if i == 4 or posmod(y - LAT, 14) == 6 else H.CREME[0]
		if y < LAT + 2: c = H.CREME[3].lerp(H.CREME[2], 0.3)
		elif y > LADES - 11: c = H.CREME[3]
	elif y < LADES:
		c = [P[4], P[3], P[2], P[2], P[2], P[1], P[0], P[3]][y - LADES + 8]
	else:
		var rij := (y - LADES) / 13
		var j := (y - LADES) % 13
		var b := posmod(a - 5, 22)
		var nr := (a - 5) / 22
		var t := Ruis.punt(nr, rij + (40 if links else 0), zaad + 2)
		c = P[2].lerp(P[1], 0.35 if t > 0.72 else 0.0).lerp(P[3], 0.30 if t < 0.25 else 0.0)
		if j == 0 or b == 0: c = P[4]
		elif j == 12: c = P[1]
		elif j == 1 or b == 1: c = c.lerp(P[4], 0.35)
		elif b >= 8 and b <= 14 and j >= 6 and j <= 8: c = H.CREME[2].lerp(P[1], 0.25) if t > 0.16 else c
		elif b in [10, 11, 12] and j in [3, 4]: c = H.MESSING[2] if j == 3 else H.MESSING[1]
	# hoe hoger, hoe donkerder, in trapjes
	var d := (y - 128) / 26.0 + (0.5 if (px.x + y) % 2 else 0.0)
	if d > 0.0: c = H.keer(c, Vector3.ONE.lerp(Vector3(0.50, 0.50, 0.62), clampf(floorf(d) / 6.0, 0.0, 1.0)))
	return c

static func _vloer(p: Vector2i, _px: Vector2i, zaad: int) -> Color:
	var rij := floori(p.y / 7.0)
	var j := posmod(p.y, 7)
	var x := p.x + Ruis.heel(rij, 1, zaad) % 40
	var nr := floori(x / 40.0)
	var c: Color = H.HONING[1]
	var t := Ruis.punt(nr, rij, zaad + 4)
	c = c.lerp(H.HONING[0], 0.45) if t > 0.66 else (c.lerp(H.HONING[2], 0.35) if t < 0.3 else c)
	if j == 6: return H.HONING[3].lerp(H.HONING[2], 0.45)
	if posmod(x, 40) == 0: return H.HONING[3].lerp(H.HONING[2], 0.3)
	if j in [2, 4] and Ruis.vlek(x, rij * 9 + j, 7.0, zaad) > 0.66: return c.lerp(H.HONING[2], 0.35)
	if posmod(x, 40) in [2, 38] and j == 3: return H.HONING[3].lerp(H.HONING[2], 0.3)
	return c
