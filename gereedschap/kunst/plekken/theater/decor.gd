# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De drie decors: geschilderd doek en uitgezaagde planken, aan touwtjes. Je mag zien dat het toneel is.
const Vel := preload("res://plekken/bibliotheek/vel.gd")
const R := preload("res://plekken/bibliotheek/rijen.gd")
const M := preload("maten.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Zaal := preload("zaal.gd")
const VLAK := {"kant": false, "lijn": false}

static func _in(x: int, y: int) -> bool:
	var q: Array = M.OPEN
	if x < q[0] or x >= q[2] or y < q[1]: return false
	var d := Vector2(maxf(0.0, maxf(q[0] + 20.0 - x - 0.5, x + 0.5 - q[2] + 20.0)), maxf(0.0, q[1] + 20.0 - y - 0.5))
	return d.x <= 0.0 or d.y <= 0.0 or d.length() <= 20.0

static func _klaar(v: Vel) -> Art.Plaat:
	var q: Array = M.OPEN
	for y in range(q[1] - 6, 225): for x in range(0, 270): if not _in(x, y): v.wis(x, y)
	for y in range(0, q[1]): for x in 270: v.wis(x, y)
	return v.plaat(Vector2i(135, 198), func(x: int, y: int) -> float: return 0.1 + 0.55 * Zaal.toneellicht(x, y))

static func _touw(v: Vel, x: float, tot: float) -> void: v.st([[x, 40], [x, tot]], 1.0, R.KAFT, 4, VLAK)

## Achter een uitgezaagd stuk staat een schuin latje met een zandzak: zo blijft het staan.
static func _latje(v: Vel, x: float, y: float, kant: float) -> void:
	v.st([[x, y - 24], [x + kant * 9, y]], 2.0, R.HOUT, 4)
	v.ov(x + kant * 9, y - 2, 4.6, 3.4, R.KAFT, 3)

# ------------------------------------------------------------------ het bos

static func _boom(v: Vel, x: float, voet: float, hoog: float, breed: float, rij: Array, toon: int) -> void:
	v.vh([[x - 3.6, voet], [x - 2.4, voet - hoog * 0.55], [x + 2.4, voet - hoog * 0.55], [x + 4.0, voet]], R.NOOT, toon)
	for i in 3:                                                      # drie lagen kruin met een schulprand, met de kwast geschilderd
		var y := voet - hoog * (0.42 + 0.20 * i)
		var b := breed * (1.0 - 0.24 * i)
		v._vorm(Rect2(x - b, y - hoog * 0.30, 2.0 * b, hoog * 0.32), func(q: Vector2) -> bool:
			var u := (q.x - x) / b
			return absf(u) < 1.0 and q.y > y - hoog * 0.28 * sqrt(1.0 - u * u) and q.y < y + 1.8 * absf(sin(q.x * 0.52)), rij, func(px: int, py: int) -> int:
			return toon - 1 + int(px < x - b * 0.25) + int(py > y - 3) + int(Ruis.vlek(px * 0.7, py * 2.0, 4.0, 8) > 0.68), {})

static func bos(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	# het doek: een lichte avondlucht tussen de stammen
	v.vul(Rect2i(36, 40, 198, 159), R.GOUD, func(x: int, y: int) -> int: return 0 if Vector2(x - 128, (y - 128) * 1.1).length() < 40.0 else 1)
	for y in range(40, 199): for x in range(36, 234):
		var af := Vector2(x - 128.0, (y - 128.0) * 1.1).length() + 7.0 * sin(x * 0.10) + 5.0 * sin(y * 0.13 + x * 0.04)
		if af > 46.0: v.zet(x, y, R.BLAD, clampi(int((af - 46.0) / 20.0) + 1, 1, 4) + int(posmod(x + y * 2, 9) == 0))
	for q: Array in [[58, 92, 15, 2], [86, 78, 11, 2], [170, 78, 11, 2], [206, 92, 15, 2], [112, 64, 8, 1], [148, 66, 8, 1]]:
		v.vh([[q[0] - q[1] * 0.045, 50], [q[0] + q[1] * 0.045, 50], [q[0] + q[1] * 0.07, 190], [q[0] - q[1] * 0.07, 190]], R.BLAD, 3 + q[3], {"kant": false})
	# de bosvloer en het pad, geschilderd
	v.vh([[36, 176], [80, 170], [135, 167], [190, 170], [234, 176], [234, 199], [36, 199]], R.BLAD, func(x: int, y: int) -> int: return 3 + int(Ruis.vlek(x, y * 2.4, 6.0, 2) > 0.62))
	v.vh([[122, 168], [134, 168], [146, 180], [166, 199], [104, 199], [116, 180]], R.ZANDSTEEN, 2)
	# struiken van karton
	for q: Array in [[92, 198, 17, 13], [178, 198, 19, 15]]: v._vorm(Rect2(q[0] - q[2], q[1] - q[3], q[2] * 2, q[3]), func(p: Vector2) -> bool:
		var u: float = (p.x - q[0]) / q[2]
		return absf(u) < 1.0 and p.y > q[1] - q[3] * sqrt(1.0 - u * u) * (0.82 + 0.18 * absf(sin(p.x * 0.45))) and p.y < q[1], R.GROEN, func(x: int, y: int) -> int: return 4 + int(x < q[0]) - int(Ruis.vlek(x, y, 3.0, 5) > 0.7), {})
	# twee uitgezaagde bomen vooraan, en twee half in beeld
	_boom(v, 48, 199, 128, 24, R.GROEN, 5)
	_boom(v, 222, 199, 134, 26, R.GROEN, 5)
	_latje(v, 72, 199, -1.0)
	_boom(v, 76, 199, 84, 17, R.BLAD, 4)
	_latje(v, 196, 199, 1.0)
	_boom(v, 190, 199, 92, 18, R.BLAD, 4)
	# de maan aan een touwtje, van karton, met een gezicht dat slaapt
	_touw(v, 98, 84)
	v.ov(98, 99, 14.0, 14.0, R.GOUD, 1, {})
	v.ov(99, 98, 11.5, 11.5, R.PAPIER, 1, VLAK)
	for q: Array in [[92, 105, 2.0], [105, 92, 1.6], [106, 104, 1.3]]: v.ov(q[0], q[1], q[2], q[2], R.PAPIER, 3, VLAK)
	for d: Array in [[-7, -2], [-6, -1], [-5, -1], [-4, -2], [2, -2], [3, -1], [4, -1], [5, -2], [-2, 4], [-1, 5], [0, 5], [1, 4]]: v.zet(98 + d[0], 99 + d[1], R.PAPIER, 7)
	return _klaar(v)

# ------------------------------------------------------------------ de zee

static func _golf(v: Vel, y: float, hoog: float, lengte: float, schuif: float, rij: Array, toon: int) -> void:
	v._vorm(Rect2(34, y - hoog, 202, 200 - y + hoog), func(q: Vector2) -> bool:
		var f := fposmod(q.x + schuif, lengte) / lengte
		var top := y - hoog * (pow(f, 1.7) if f < 0.82 else (1.0 - f) / 0.18 * 0.9)            # een omkrullende golf, uit een plank gezaagd
		return q.y > top and q.y < 199.0, rij, func(x: int, py: int) -> int:
		var f := fposmod(x + 0.5 + schuif, lengte) / lengte
		var top := y - hoog * (pow(f, 1.7) if f < 0.82 else (1.0 - f) / 0.18 * 0.9)
		return 0 if py < top + 3.0 else toon + int(py > top + 11.0) + int(posmod(int(py - top), 7) == 5 and posmod(x + py * 3, 11) < 5), {})

static func zee(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	# de lucht: banen van een ondergaande zon, met de kwast
	for y in range(40, 199): for x in range(36, 234):
		var j := y + 2.0 * sin(x * 0.05) + (Ruis.vlek(x * 0.3, y * 2.0, 5.0, 3) - 0.5) * 5.0
		if j < 74: v.zet(x, y, R.BLAUW, 3)
		elif j < 92: v.zet(x, y, R.BLAUW, 2)
		elif j < 108: v.zet(x, y, R.LILA, 2)
		elif j < 122: v.zet(x, y, R.ROZE, 1)
		elif j < 134: v.zet(x, y, R.KOPER, 1)
		else: v.zet(x, y, R.GOUD, 1)
	v.ov(104, 140, 19.0, 19.0, R.GOUD, 2, {})                        # de zon, half in zee
	v.ov(104, 140, 14.0, 14.0, R.GOUD, 0, VLAK)
	for i in 9: v.st([[104 + 23 * cos(PI + PI * i / 8.0), 140 + 23 * sin(PI + PI * i / 8.0)], [104 + 31 * cos(PI + PI * i / 8.0), 140 + 31 * sin(PI + PI * i / 8.0)]], 2.6, R.GOUD, 2)
	# golven van hout, drie rijen achter elkaar; ertussen een bootje
	_golf(v, 156, 9, 34, 4, R.KANAAL, 3)
	var b := Vector2(168, 166)
	v.st([[b.x, b.y - 4], [b.x, b.y - 58]], 2.4, R.NOOT, 4)
	v.vh([[b.x + 3, b.y - 56], [b.x + 27, b.y - 16], [b.x + 3, b.y - 14]], R.PAPIER, func(_x: int, y: int) -> int: return 1 if posmod(y, 12) < 8 else 3)
	v.vh([[b.x - 3, b.y - 50], [b.x - 3, b.y - 15], [b.x - 19, b.y - 15]], R.ROOD, 3)
	v.vh([[b.x - 26, b.y - 11], [b.x + 30, b.y - 11], [b.x + 20, b.y + 6], [b.x - 17, b.y + 6]], R.ROOD, func(_x: int, y: int) -> int: return 3 if y > b.y - 7 else 1)
	v.vh([[b.x + 1, b.y - 64], [b.x + 12, b.y - 61], [b.x + 1, b.y - 58]], R.GOUD, 2)
	_golf(v, 176, 12, 42, 20, R.KANAAL, 4)
	# een walvisstaart van karton
	v.vh([[74, 192], [78, 174], [68, 166], [60, 164], [66, 160], [76, 163], [82, 168], [88, 163], [98, 160], [104, 164], [96, 166], [86, 174], [90, 192]], R.LILA, 5)
	_golf(v, 194, 13, 50, 6, R.KANAAL, 5)
	# wolken en een meeuw aan touwtjes
	for q: Array in [[70, 84, 1.0], [204, 92, 0.8]]:
		_touw(v, q[0] - 8 * q[2], q[1] - 6); _touw(v, q[0] + 9 * q[2], q[1] - 6)
		for d: Array in [[-13, 2, 8, 6], [13, 2, 9, 6], [0, -3, 11, 9]]: v.ov(q[0] + d[0] * q[2], q[1] + d[1] * q[2], d[2] * q[2], d[3] * q[2], R.PAPIER, 1, {"lijn": false})
		v.blok(q[0] - 19 * q[2], q[1] + 2, q[0] + 20 * q[2], q[1] + 8 * q[2], R.PAPIER, 2, {"rond": 3.0, "lijn": false})
	_touw(v, 140, 100)
	v.vh([[126, 98], [134, 97], [140, 103], [147, 97], [155, 99], [147, 101], [141, 108], [134, 101]], R.PAPIER, 1)
	return _klaar(v)

# ------------------------------------------------------------------ de kamer

static func kamer(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	# behang met strepen, een lambrisering, een plint
	for y in range(40, 199): for x in range(36, 234):
		if y < 158:
			var u := posmod(x, 16)
			var t := 2 if u < 8 else 3
			var d := absi(u - 4) + absi(posmod(y, 16) - 8)
			if u < 8 and d < 3: v.zet(x, y, R.GOUD, 2)
			else: v.zet(x, y, R.ROZE, t)
		elif y < 161: v.zet(x, y, R.PAPIER, [0, 2, 4][y - 158])
		else: v.zet(x, y, R.PETROL, (4 if posmod(x - 36, 22) else 6) + int(y > 193))
	# een raam met de nacht erin, geschilderd
	v.blok(58, 88, 98, 140, R.PAPIER, 2, {"rond": 2.0})
	v.blok(62, 92, 94, 136, R.BLAUW, func(x: int, y: int) -> int: return 6 if y < 112 else 5 if y < 126 else 4, VLAK)
	v.ov(84, 104, 6.0, 6.0, R.GOUD, 1, VLAK)
	for q: Array in [[67, 98], [72, 110], [66, 118], [90, 118], [76, 97]]: v.zet(q[0], q[1], R.PAPIER, 0)
	v.vh([[62, 136], [62, 128], [70, 122], [80, 130], [88, 125], [94, 129], [94, 136]], R.PETROL, 6, VLAK)
	v.blok(77, 92, 79, 136, R.PAPIER, 2, VLAK); v.blok(62, 113, 94, 115, R.PAPIER, 2, VLAK)
	for s: float in [-1.0, 1.0]: v.vh([[78 + s * 26, 84], [78 + s * 13, 84], [78 + s * 15, 112], [78 + s * 22, 128], [78 + s * 26, 142]], R.GOUD, func(x: int, _y: int) -> int: return 2 + int(posmod(x, 4) == 0) * 2)
	v.blok(50, 81, 106, 85, R.NOOT, 3, {"rond": 2.0})
	# een haard met een vuur van papier
	v.blok(114, 126, 158, 199, R.PAPIER, 2)
	v.blok(110, 120, 162, 127, R.PAPIER, 1, {"rond": 1.5})
	v.blok(121, 148, 151, 199, R.NOOT, 8, {"rond": 8.0})
	for q: Array in [[136, 20, 9, R.KOPER, 3], [130, 14, 6, R.GOUD, 3], [142, 13, 6, R.GOUD, 2], [136, 9, 4, R.GOUD, 0]]: v.vh([[q[0] - q[2], 196], [q[0] - q[2] * 0.7, 196 - q[1] * 0.6], [q[0] - q[2] * 0.2, 196 - q[1] * 0.45], [q[0], 196 - q[1]], [q[0] + q[2] * 0.4, 196 - q[1] * 0.5], [q[0] + q[2] * 0.8, 196 - q[1] * 0.7], [q[0] + q[2], 196]], q[3], q[4], {"lijn": false})
	v.blok(121, 194, 151, 199, R.NOOT, 5)
	# op de haard: een klok zonder wijzers, een vaas; erboven een groot leeg portret in goud
	v.blok(116, 108, 127, 121, R.NOOT, 3, {"rond": 4.0}); v.ov(121.5, 114, 3.6, 3.6, R.PAPIER, 0, VLAK)
	v.vh([[147, 121], [144, 113], [148, 108], [153, 108], [157, 113], [154, 121]], R.PETROL, 3)
	for q: Array in [[-5, -10, R.ROOD], [1, -13, R.GOUD], [6, -9, R.LILA]]: v.st([[150.5, 108], [150.5 + q[0], 108 + q[1]]], 1.2, R.GROEN, 4, VLAK); v.ov(150.5 + q[0], 108 + q[1], 2.8, 2.8, q[2], 2)
	v.blok(114, 74, 158, 104, R.GOUD, 3, {"rond": 2.0}); v.blok(118, 78, 154, 100, R.PAPIER, 2, VLAK)
	# een deur die alleen geverfd is
	v.blok(178, 104, 214, 199, R.NOOT, 3)
	v.blok(182, 108, 210, 199, R.PETROL, 3, {})
	for q: Array in [[186, 114, 206, 142], [186, 150, 206, 190]]: v.blok(q[0], q[1], q[2], q[3], R.PETROL, 4, {})
	v.ov(206, 148, 2.2, 2.2, R.GOUD, 1)
	# en een lamp aan een touw
	_touw(v, 168, 78)
	v.vh([[160, 92], [176, 92], [172, 78], [164, 78]], R.GOUD, 1)
	return _klaar(v)
