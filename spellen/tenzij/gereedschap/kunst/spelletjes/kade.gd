# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Raaf dicht: de kade bij de sluis, recht van voren. Achteraan huizen, dan de kade waar Raaf overheen wandelt, en vooraan het water waar alles in belandt.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Rivier := preload("rivier.gd")
const B := 270
const H := 450
const MUUR := 306
const VLOER := 328
const RAND := 394
const WATER := 404

static func licht(x: int, y: int) -> float:
	var l := 1.3 + 1.1 * clampf((120.0 - x) / 200.0, 0.0, 1.0)
	return l - 0.8 * clampf(1.0 - Vector2((x - 150.0) / 120.0, (y - 360.0) / 40.0).length(), 0.0, 1.0)

static func _pand(v: Vel, x: int, b: int, top: int, muur: Array, dak: Array, soort: int) -> void:
	v.blok(x, top, x + b, MUUR, muur, func(px: int, py: int) -> int: return 2 + int(posmod(py, 4) == 0) + int(Ruis.punt(px / 5, py / 4, x) < 0.10))
	match soort:
		0: for i in 4: v.blok(x + 2 + i * b * 0.11, top - 6 - i * 6, x + b - 2 - i * b * 0.11, top - i * 6 + 1, muur, 2)
		1: v.vh([[x - 2, top + 1], [x + b * 0.5, top - b * 0.62], [x + b + 2, top + 1]], dak, func(_px: int, py: int) -> int: return 2 + int(posmod(py, 4) == 0))
		2: v._vorm(Rect2(x, top - 22, b, 24), func(q: Vector2) -> bool: return ((q - Vector2(x + b * 0.5, top + 1)) / Vector2(b * 0.42, 21)).length() < 1.0 and q.y < top + 1, muur, 2, {})
	v.blok(x - 1, top - 1, x + b + 1, top + 2, R.MARMER, 2)
	var n := 2 if b < 42 else 3
	var y := top + 9
	while y < MUUR - 24:
		for i in n:
			var wx := x + (i + 0.5) * b / n
			v.blok(wx - 4.5, y, wx + 4.5, y + 13, R.MARMER, 1)
			v.blok(wx - 3, y + 1.5, wx + 3, y + 12, R.BLAUW, func(px: int, py: int) -> int: return 5 - int(posmod(px + py, 9) < 2) * 2, {"kant": false})
			v.blok(wx - 3, y + 6, wx + 3, y + 7, R.MARMER, 2, {"kant": false, "lijn": false})
		y += 22

static func teken() -> Image:
	var v := Vel.new(B, H)
	_pand(v, -6, 40, 236, R.BAKSTEEN, R.PETROL, 0)
	_pand(v, 36, 36, 220, R.ZANDSTEEN, R.ROOD, 1)
	_pand(v, 74, 44, 242, R.ROZE, R.LILA, 2)
	_pand(v, 120, 38, 228, R.PETROL, R.ROOD, 0)
	_pand(v, 160, 42, 240, R.BAKSTEEN, R.BLAUW, 1)
	# een muurtje, en de kade met grote stenen
	v.blok(0, MUUR, B, VLOER, R.MARMER, func(x: int, y: int) -> int:
		var rij := (y - MUUR) / 8
		return 2 + int(posmod(y - MUUR, 8) == 0 or posmod(x + rij * 9, 19) == 0) * 2 + int(Ruis.punt((x + rij * 9) / 19, rij, 3) < 0.25))
	v.blok(0, MUUR - 3, B, MUUR + 1, R.MARMER, 1)
	for y in range(VLOER, RAND):
		var s := y - 262.0
		for x in B:
			var w := 2600.0 / s
			var u := (x - 135.0) * 4.6 / s + 0.5 * (floori(w) % 2)
			var t := 2 + int(Ruis.punt(floori(u), floori(w), 5) < 0.3) + int(Ruis.punt(floori(u), floori(w), 15) < 0.1)
			if u - floorf(u) < 4.6 / s or w - floorf(w) < 2600.0 / (s * s): t = 5
			elif Ruis.punt(x, y, 6) < 0.02: t += 1
			v.zet(x, y, R.STOEP, t)
	for x in B: for j in 6: v.tint(x, VLOER + j, 2 if j < 3 else 1)
	v.blok(0, RAND - 2, B, RAND + 4, R.MARMER, func(x: int, _y: int) -> int: return 1 + int(posmod(x, 27) == 0) * 3)
	v.blok(0, RAND + 4, B, WATER + 2, R.KLINKER, func(x: int, y: int) -> int: return 4 + int(posmod(x + (y / 4) * 9, 18) == 0) + int(y > WATER - 3))
	# het water
	for y in range(WATER, H): for x in B:
		var d := y - WATER
		var t := 6 if d < 3 else 5 if d < 8 else 4
		if Ruis.wolk(x * 0.7, y * 2.4, 15.0, 9) > 0.56 and d > 5: t -= 1
		if Ruis.vlek(x * 0.6, y * 4.0, 9.0, 4) > 0.82 and d > 4: t = 2
		v.zet(x, y, Rivier.WATER, t)
	# de sluisdeur, rechts: zwart hout en ijzer, met een looppad erop
	v.blok(216, 250, 276, WATER + 6, R.NOOT, func(x: int, y: int) -> int: return 5 + int(posmod(x, 9) == 0) * 2 + int(Ruis.punt(x / 3, y / 14, 7) < 0.2))
	for y: int in [266, 312, 372]:
		v.blok(214, y, 276, y + 7, R.IJZER, 3)
		for x in range(219, 270, 11): v.ov(x, y + 3.5, 1.6, 1.6, R.IJZER, 1, {"lijn": false})
	v.blok(208, 240, 276, 251, R.HOUT, func(x: int, _y: int) -> int: return 2 + int(posmod(x, 12) == 0) * 2)
	for x in range(212, 270, 18): v.blok(x, 222, x + 2, 241, R.IJZER, 3)
	v.blok(208, 220, 276, 223, R.IJZER, 2)
	v.blok(210, 250, 217, WATER + 4, R.MARMER, func(_x: int, y: int) -> int: return 2 + int(posmod(y, 13) == 0) * 2)
	for y in range(252, RAND): for j in 5: v.tint(209 - j, y, 2 if j < 2 else 1)
	# een lantaarn, palen om een boot aan vast te maken, een rol touw
	v.st([[22, 330], [22, 268]], 3.0, R.IJZER, 4); v.blok(16, 256, 28, 270, R.GOUD, 2, {"rond": 2.0}); v.vh([[14, 257], [22, 249], [30, 257]], R.IJZER, 3); v.blok(17, 328, 27, 333, R.IJZER, 3)
	for x: int in [64, 176]:
		v.blok(x - 5, 378, x + 5, 394, R.IJZER, 4, {"rond": 1.0}); v.ov(x, 378, 7, 3.5, R.IJZER, 2)
	return v.klaar(licht)

## Het bord aan twee palen, dat de speler ophangt; leeg, met streepjes.
static func bord() -> Vel:
	var v := Vel.new(90, 80)
	for x: float in [18.0, 72.0]: v.st([[x, 20], [x, 76]], 3.0, R.NOOT, 4)
	v.blok(6, 6, 84, 46, R.PETROL, 3, {"rond": 3.0})
	v.blok(10, 10, 80, 42, R.PAPIER, 1, {"rond": 2.0})
	for i in 4: v.blok(16, 16 + i * 6, 72 - (i * 11) % 26, 18 + i * 6, R.PAPIER, 6, {"lijn": false, "kant": false})
	v.omlijn(6)
	return v

## Een badkuip op pootjes, met schuim. Hij komt voor wie erin zit.
static func badkuip() -> Vel:
	var v := Vel.new(80, 50)
	v._vorm(Rect2(6, 12, 68, 28), func(q: Vector2) -> bool: return ((q - Vector2(40, 14)) / Vector2(33, 25)).length() < 1.0 and q.y > 14.0, R.PAPIER, func(_x: int, y: int) -> int: return 1 + int(y > 26) + int(y > 33), {})
	v.blok(4, 11, 76, 16, R.PAPIER, 1, {"rond": 2.0})
	for x: float in [20.0, 58.0]: v.ov(x, 41, 4, 4, R.GOUD, 3)
	for q: Array in [[14, 9, 6], [25, 6, 7], [37, 9, 6], [50, 7, 7], [63, 9, 6]]: v.ov(q[0], q[1], q[2], q[2] * 0.8, R.BLAUW, 0, {"bol": true})
	v.omlijn(6)
	return v
