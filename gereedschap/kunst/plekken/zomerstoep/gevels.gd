# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De drie huizen van het straatje, recht van voren, met de ramen wijd open. Links een mintgroen huis met blauwe pannen, in het midden een geel huis met een trapgevel, rechts een van
## baksteen met een klokgevel. En de stoep: grote tegels die naar je toe komen (stoep()).
const Doek := preload("res://plekken/torenhal/doek.gd")
const Spul := preload("res://plekken/torenhal/spul.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")

# ------------------------------------------------------------------ bouwstenen

static func pleister(x: int, y: int, zaad: int) -> float:
	var w := Ruis.wolk(x * 1.0, y * 1.0, 22.0, zaad)
	return 1.7 + (0.5 if w > 0.62 else (-0.45 if w < 0.34 else 0.0)) + (0.5 if Ruis.punt(x / 2, y, zaad) > 0.985 else 0.0)

static func steen(x: int, y: int, zaad: int) -> float:
	var rij := floori(y / 4.0)
	var k := floori((x + (4 if rij & 1 else 0)) / 9.0)
	if posmod(y, 4) == 3 or posmod(x + (4 if rij & 1 else 0), 9) == 8: return 1.0
	return 2.0 + [0.0, 0.5, -0.5, 0.2, 0.9, 0.0, -0.3][Ruis.heel(k, rij, zaad) % 7]

## Een kozijn met een donkere kamer erachter, en twee ramen die naar buiten openstaan.
static func raam_open(d: Doek, x: int, y: int, b: int, h: int, kozijn: Array, kamer := 0) -> void:
	d.blok(x - 3, y - 3, x + b + 3, y + h + 1, kozijn, func(px: int, py: int) -> float: return 0.6 if px >= x + b or py < y - 1 else 1.4)
	var wand: Array = [R.MINT, R.ROZE, R.BLAUW][kamer]                       # elke kamer zijn eigen behang, in de schaduw
	for py in range(y, y + h):
		for px in range(x, x + b):
			var t := 5.0 - floorf((py - y) * 1.6 / h) + (1.0 if px < x + 3 else 0.0) + (1.0 if py < y + 4 else 0.0)
			if kamer == 0 and posmod(px - x, 6) < 2: t -= 1.0                    # strepen
			elif kamer == 1 and posmod(px - x, 7) == 3 and posmod(py - y, 6) == (3 if posmod((px - x) / 7, 2) else 0): t -= 2.0      # stippen
			elif kamer == 2 and py - y == h / 2: t -= 1.0                        # een lambrizering
			d.zet(px, py, wand, t)
	match kamer:
		0:                                                                     # een hanglamp
			for j in 7: d.zet(x + b * 2 / 3, y + j, R.IJZER, 5.0)
			_lijst(d, x + b * 2 / 3 - 5, y + 7, 11, 5, R.GOUD)
			for i in 5: d.zet(x + b * 2 / 3 - 2 + i, y + 12, R.GOUD, 0.0)
		1:                                                                     # een schilderij van de plas
			_lijst(d, x + b / 2 - 2, y + 4, 17, 13, R.GOUD)
			for py in range(y + 6, y + 15): for px in range(x + b / 2, x + b / 2 + 13): d.zet(px, py, R.BLAUW if py < y + 9 or py > y + 11 else R.GROEN, 2.0 if py < y + 9 else 3.0)
		2:                                                                     # een plank met boeken
			for px in range(x + 4, x + b - 4): d.zet(px, y + 15, R.HOUT, 3.0)
			for i in 9: for j in 7 + i % 3: d.zet(x + 6 + i * 3, y + 14 - j, [R.ROOD, R.GOUD, R.MINT, R.WIT][i % 4], 3.0)
			for i in 9: for j in 7 + i % 3: d.zet(x + 7 + i * 3, y + 14 - j, [R.ROOD, R.GOUD, R.MINT, R.WIT][i % 4], 4.0)
	for s: int in [-1, 1]:                                                   # de ramen zelf, schuin naar je toe
		var x0 := float(x if s < 0 else x + b)
		var x1 := x0 + s * 13.0
		Spul._vlak(d, [Vector2(x0, y - 1), Vector2(x1, y - 5), Vector2(x1, y + h + 5), Vector2(x0, y + h)], kozijn, 0.8 if s > 0 else 2.2, 1.6)
		for px in range(roundi(minf(x0, x1)) + 2, roundi(maxf(x0, x1)) - 2):
			var f := absf(px + 0.5 - x0) / 13.0
			for py in range(roundi(y + 2 - f * 4.0), roundi(y + h - 2 + f * 4.0)):
				var mid := absf(py - (y + h * 0.42)) < 1.0
				d.zet(px, py, kozijn if mid else R.GLAS, 1.2 if mid else (0.0 if posmod(px * 2 + py, 15) < 4 else 1.4) + (1.0 if s < 0 else 0.0))
	dorpel(d, x - 5, y + h, b + 10)

static func _lijst(d: Doek, x: int, y: int, b: int, h: int, rij: Array) -> void:
	for py in range(y, y + h): for px in range(x, x + b): d.zet(px, py, rij, 4.0 if px < x + 2 or py >= y + h - 2 else 3.0)

static func dorpel(d: Doek, x: int, y: int, b: int) -> void:
	for px in range(x, x + b):
		for j in 4: d.zet(px, y + j, R.WIT, [0.0, 1.2, 2.0, 3.6][j])
		for j in 4: d.tint(px - 1, y + 4 + j, 1.3 if j < 2 else 0.7)

static func raam_dicht(d: Doek, x: int, y: int, b: int, h: int, kozijn: Array, luiken = null) -> void:
	if luiken != null:
		for s: int in [-1, 1]:
			var x0 := x - 15 if s < 0 else x + b + 4
			d.vorm(Rect2i(x0, y - 2, 11, h + 4), luiken, func(px: int, py: int) -> bool: return px >= x0 and px < x0 + 11 and py >= y - 2 and py < y + h + 2, func(px: int, py: int) -> float: return 2.0 + (1.0 if posmod(py - y, 4) == 3 and px > x0 + 1 and px < x0 + 9 else 0.0) + (0.5 if s < 0 else 0.0), 1.6)
	d.blok(x - 3, y - 3, x + b + 3, y + h + 1, kozijn, func(px: int, py: int) -> float: return 0.4 if px >= x + b or py < y - 1 else 1.4)
	for py in range(y, y + h):
		for px in range(x, x + b):
			if px == x + b / 2 or px == x + b / 2 - 1 or py == y + h * 2 / 5: d.zet(px, py, kozijn, 1.0)
			elif py > y + h - h / 3 and py > y + h * 2 / 5: d.zet(px, py, R.WIT, 1.6 + (1.0 if posmod(px, 5) == 0 else 0.0))                    # een vitrage
			else:
				var g := posmod((px - x) + (py - y), 21)
				d.zet(px, py, R.GLAS, (0.3 if g < 5 or g == 8 else 2.1) + (1.4 if py < y + 2 else 0.0))
	dorpel(d, x - 5, y + h, b + 10)

static func bloembak(d: Doek, x: int, y: int, b: int, bloem: Array, zaad: int) -> void:
	for px in range(x, x + b): for j in 8: d.zet(px, y + j, R.PANROOD, 1.6 + (1.0 if j > 5 else 0.0) - (1.0 if j == 0 else 0.0) + (0.9 if px < x + 2 else 0.0) + (0.7 if j == 2 else 0.0))
	for i in b * 2:
		var px := x - 1 + Ruis.heel(i, 1, zaad) % (b + 2)
		var py := y - Ruis.heel(i, 2, zaad) % 9 + 1
		for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]: d.zet(px + q.x, py + q.y, R.GROEN, 2.2 + (Ruis.heel(i, 3, zaad) % 4) * 0.8)
	for i in b / 2:
		var px := x + Ruis.heel(i, 5, zaad) % (b - 2)
		var py := y - Ruis.heel(i, 6, zaad) % 9 - 1
		for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: d.zet(px + q.x, py + q.y, bloem, 1.0 if q.y == 0 else 3.0)
	for i in b / 5:                                                            # en een paar ranken naar beneden
		var px := x + 2 + Ruis.heel(i, 8, zaad) % (b - 4)
		for j in 3 + Ruis.heel(i, 9, zaad) % 7: d.zet(px + int(sin(j * 0.9) * 1.2), y + 2 + j, R.GROEN, 3.0 if j % 3 else 2.0)

static func deur(d: Doek, x: int, b: int, h: int, rij: Array) -> void:
	var y := int(M.VOET) - h
	d.blok(x - 4, y - 16, x + b + 4, int(M.VOET), R.WIT, func(px: int, py: int) -> float: return (0.4 if px >= x + b else (2.4 if px < x - 2 else 1.2)) + (0.9 if py == y - 2 else 0.0))
	for py in range(y - 13, y - 3): for px in range(x, x + b): d.zet(px, py, R.GLAS, 1.0 + (1.2 if posmod(px + py, 9) < 4 else 0.0) if posmod(px - x, b / 3 + 1) else 4.0)      # een bovenlicht
	for py in range(y, int(M.VOET)):
		for px in range(x, x + b):
			var t := 2.4
			var u := px - x
			var v := py - y
			if px == x + b - 1: t = 1.4
			elif u < 2: t = 3.8
			if v < 2: t += 1.0
			for paneel: Array in [[5, 5, b - 5, 26], [5, 32, b - 5, h - 9]]:
				if u >= paneel[0] and u < paneel[2] and v >= paneel[1] and v < paneel[3]:
					if v == paneel[1] or u == paneel[0]: t = 4.0
					elif v == paneel[3] - 1 or u == paneel[2] - 1: t = 1.2
					else: t = 2.9
			d.zet(px, py, rij, t)
	for q: Array in [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]]: d.zet(x + b - 6 + q[0], y + 29 + q[1], R.GOUD, 0.6 if q[1] == 0 else 2.6)
	for px in range(x + 7, x + b - 7): for j in 3: d.zet(px, y + 16 + j, R.GOUD, [0.6, 2.0, 3.6][j])      # de brievengleuf
	for j in 7:                                                                       # een stoepje
		for px in range(x - 7 - j / 4, x + b + 7 + j / 4): d.zet(px, int(M.VOET) - 1 + j, R.WIT, [0.2, 0.8, 1.0, 1.2, 3.4, 3.8, 4.4][j])

# ------------------------------------------------------------------ de huizen

static func pannen(d: Doek, x0: int, x1: int, y0: int, y1: int, rij: Array, schuin: Callable, zaad: int) -> void:
	for y in range(y0, y1):
		var k := floori((y - y0) / 5.0)
		for x in range(x0, x1):
			if not schuin.call(x, y): continue
			var i := posmod(x + k * 3, 7)
			var t: float = 2.0 + [0.9, 0.0, -0.6, -0.7, -0.3, 0.2, 0.7][i] + (1.2 if posmod(y - y0, 5) == 4 else (-0.3 if posmod(y - y0, 5) == 0 else 0.0))
			if Ruis.heel(floori((x + k * 3) / 7.0), k, zaad) % 9 == 0: t += 0.7
			d.zet(x, y, rij, t)

## Het mintgroene huis, links.
static func links(d: Doek) -> void:
	pannen(d, 0, 84, 24, 70, R.PANBLAUW, func(x: int, y: int) -> bool: return x < 76 + (y - 24) * 8 / 46, 3)
	for x in range(0, 77): for j in 3: d.zet(x, 22 + j, R.PANBLAUW, [0.4, 1.8, 3.4][j])
	for y in range(6, 26): for x in range(20, 36): d.zet(x, y, R.BAKSTEEN, steen(x, y, 5) + (1.0 if x < 24 else 0.0))                        # de schoorsteen
	for y in range(3, 7): for x in range(18, 38): d.zet(x, y, R.WIT, 1.0 if y < 5 else 2.6)
	for y in range(70, int(M.VOET)): for x in range(0, 86): d.zet(x, y, R.MINT, pleister(x, y, 4) + clampf((80.0 - y) / 6.0, 0.0, 1.5))
	for x in range(0, 88): for j in 5: d.zet(x, 69 + j, R.WIT, [0.4, 1.0, 1.4, 2.4, 4.0][j])                                            # de goot
	for y in range(74, int(M.VOET)): for j in 3: d.zet(83 + j, y, R.IJZER, [3.6, 1.6, 0.8][j] + (1.0 if posmod(y, 34) in [0, 1] else 0.0))       # de regenpijp
	plint(d, 0, 83, R.WIT)
	raam_open(d, 22, 88, 34, 30, R.WIT)
	raam_dicht(d, 8, 140, 28, 34, R.WIT)
	deur(d, 47, 28, 56, R.GOUD)

static func plint(d: Doek, x0: int, x1: int, rij: Array) -> void:
	for x in range(x0, x1): for j in 9: d.zet(x, int(M.VOET) - 9 + j, rij, [1.6, 2.8, 3.0, 3.0, 3.1, 3.2, 3.3, 3.5, 4.4][j] + (0.6 if posmod(x, 17) == 0 else 0.0))

## De trapgevel van het gele huis: hoe breed hij op elke hoogte is.
const TREDE := [[72, 51], [58, 41], [44, 31], [30, 21], [18, 12]]
static func _in_trap(x: int, y: int, erbij := 0) -> bool:
	if y >= 72 - erbij: return absi(x - 137) <= 51 + erbij
	for q: Array in TREDE: if y >= q[0] - erbij and absi(x - 137) <= q[1] + erbij: return true
	return false

static func midden(d: Doek) -> void:
	for y in range(12, int(M.VOET)):
		for x in range(82, 192):
			if not _in_trap(x, y): continue
			d.zet(x, y, R.GEEL, pleister(x, y, 9) - 0.2 + (0.8 if x < 90 else 0.0))
			if not _in_trap(x, y - 5) or not _in_trap(x - 4, y) and y < 72 or not _in_trap(x + 4, y) and y < 72: d.zet(x, y, R.WIT, 0.4 if not _in_trap(x, y - 2) else (1.0 if x > 137 else 2.0))
			elif not _in_trap(x, y - 7): d.tint(x, y, 1.2)
	d.blok(133, 11, 142, 19, R.WIT, func(x: int, y: int) -> float: return (0.4 if y == 11 else 0.8) if x > 137 else 1.8)
	for y in range(74, 77): for x in range(87, 188): d.zet(x, y, R.WIT, [0.6, 1.6, 3.0][y - 74])
	for y in range(36, 57): for x in range(126, 149):                                      # een rond zolderraam
		var r := Vector2(x + 0.5 - 137.0, y + 0.5 - 46.0).length()
		if r < 9.8: d.zet(x, y, R.WIT if r > 7.2 or x in [136, 137] or y in [45, 46] else R.GLAS, (0.6 if x > 137 else 1.8) if r > 7.2 else (1.0 if x in [136, 137] or y in [45, 46] else (0.4 if posmod(x + y, 13) < 4 else 2.0)))
	plint(d, 87, 189, R.WIT)
	raam_open(d, 116, 86, 42, 31, R.WIT, 1)
	deur(d, 103, 32, 60, R.BLAUW)
	raam_dicht(d, 152, 140, 26, 34, R.WIT)
	bloembak(d, 149, 176, 32, R.ROZE, 7)

## De klokgevel, rechts.
static func _in_klok(x: int, y: int, erbij := 0.0) -> bool:
	var half := 42.0
	if y < 92:
		var t := clampf((y - 34.0) / 58.0, 0.0, 1.0)
		half = lerpf(13.0, 42.0, t * t * t * (t * (t * 6.0 - 15.0) + 10.0))
		if y < 46: half = minf(half, 15.0 * sqrt(maxf(0.0, 1.0 - pow((46.0 - y) / 14.0, 2.0))))
		if y < 32: half = -9.0
	return absf(x + 0.5 - 234.0) <= half + erbij

static func rechts(d: Doek) -> void:
	for y in range(26, int(M.VOET)):
		for x in range(190, 270):
			if not _in_klok(x, y): continue
			d.zet(x, y, R.BAKSTEEN, steen(x, y, 8) + (0.7 if x < 196 else 0.0))
			var rand := y < 94 and (not _in_klok(x - 5, y) or not _in_klok(x + 5, y) or not _in_klok(x, y - 5))
			if rand: d.zet(x, y, R.WIT, 0.5 if x > 234 else 1.8)
			elif y < 97 and (not _in_klok(x - 7, y) or not _in_klok(x + 7, y) or not _in_klok(x, y - 7)): d.tint(x, y, 0.9)
	for y in range(93, 97): for x in range(192, 270): d.zet(x, y, R.WIT, [0.5, 1.2, 1.6, 3.2][y - 93])
	for q: Array in [[234, 62, 5.0]]:                                                      # een ovaal raampje in de top
		for y in range(50, 76): for x in range(224, 245):
			var r := Vector2((x + 0.5 - q[0]) / 7.0, (y + 0.5 - q[1]) / 9.6).length()
			if r < 1.0: d.zet(x, y, R.WIT if r > 0.68 else R.GLAS, (0.6 if x > 234 else 1.8) if r > 0.68 else (0.4 if posmod(x + y, 11) < 4 else 2.0))
	plint(d, 191, 270, R.WIT)
	raam_open(d, 216, 104, 36, 28, R.WIT, 2)
	deur(d, 199, 28, 56, R.MINT)
	raam_dicht(d, 240, 146, 24, 30, R.WIT)
	bloembak(d, 237, 178, 30, R.ROOD, 12)

## Stokrozen tegen de muur, zoals in elk dorp in de zomer.
static func stokroos(d: Doek, x: int, hoog: int, rij: Array, zaad: int) -> void:
	for j in hoog: d.zet(x + roundi(sin(j * 0.05 + zaad) * 1.6), int(M.VOET) + 2 - j, R.GROEN, 4.0)
	for i in 9:
		var y := int(M.VOET) + 1 - i * 3
		var s := -1 if i % 2 else 1
		d.ovaal(x + s * (5.0 - i * 0.3), y - 2.0, 5.0 - i * 0.25, 3.2, R.GROEN, 2.6 + (i % 3) * 0.7, 1.4)
	var n := (hoog - 20) / 7
	for i in n:
		var f := float(i) / n
		var y := int(M.VOET) - 22 - i * 7
		var r := 4.2 - 2.0 * f
		for s: float in [-1.0, 1.0]:
			if Ruis.heel(i, int(s) + 2, zaad) % 5 == 0: continue
			var c := Vector2(x + roundi(sin((204 - y) * 0.05 + zaad) * 1.6) + s * r * 0.8, y + (2.0 if s > 0 else -1.0))
			d.ovaal(c.x, c.y, r, r * 0.92, rij, 1.6 if s > 0 else 2.6, 1.6)
			if r > 2.6: d.ovaal(c.x, c.y, 1.2, 1.2, R.GOUD, 1.0, 0.0)

# ------------------------------------------------------------------ de stoep

static func stoep(d: Doek, met_punt := true) -> void:
	for y in range(int(M.VOET), int(M.BAND)):
		for x in 270:
			var s := M.maat(y + 0.5)
			var k := floori(M.diep(y + 0.5) / M.T)
			var in_w := M.diep(y + 0.5) / M.T - k
			var breed := (x + 0.5 - M.OOG.x) / s + M.T / 2.0 + M.opzij(k)
			var j := floori(breed / M.T)
			var in_u := breed / M.T - j
			var t: float = 1.3 + [0.0, 0.45, -0.35, 0.25, 0.7, 0.0, -0.2, 0.3, 0.1][Ruis.heel(j + 9, k, 23) % 9]
			var naad := in_u * M.T * s < 1.4 or (1.0 - in_u) * M.T * s < 0.9
			var boven := (y + 0.5) - M.rij_y(k)
			var onder := M.rij_y(k + 1) - (y + 0.5)
			if naad or onder < 1.1: t = 4.3
			elif boven < 1.6: t -= 0.9
			elif (1.0 - in_u) * M.T * s < 2.2: t -= 0.5
			elif onder < 2.4 or in_u * M.T * s < 2.6: t += 0.5
			elif Ruis.wolk(x / s + 50.0, M.diep(y + 0.5), 17.0, 6) > 0.66: t += 0.4
			elif Ruis.punt(x, y, 7) > 0.988: t += 0.9
			if y < M.VOET + 9.0: t += (M.VOET + 9.0 - y) / 9.0 * 1.3
			if met_punt and k == M.PUNT.x and j == M.PUNT.y: t = maxf(t, 1.6)
			d.zet(x, y, R.TEGEL, t)
	# mos en een sprietje in de naden
	for i in 46:
		var k := Ruis.heel(i, 1, 31) % 5
		var j := Ruis.heel(i, 2, 31) % 9 - 4
		if Vector2i(k, j) == M.PUNT: continue
		var p := M.op(k, j, [0.0, Ruis.punt(i, 3, 31)][i % 2], [Ruis.punt(i, 4, 31), 1.0][i % 2])
		var m := M.maat(p.y)
		for q in int(3 * m): d.zet(int(p.x) - int(m) + q, int(p.y), R.GROEN, 3.4)
		if i % 3 == 0: for q: Array in [[0, 1], [0, 2], [0, 3], [-1, 3], [1, 2], [2, 3], [-2, 4]]: d.zet(int(p.x) + q[0], int(p.y) - q[1], R.GROEN, 2.0 + (q[1] % 2))
	# de stoeprand, en een randje straat
	for y in range(int(M.BAND), 360):
		for x in 270:
			var s := M.maat(y + 0.5)
			if y < 353: d.zet(x, y, R.WIT, 0.5 if y == 350 else (1.4 if posmod(floori((x - 135.0) / s + 300.0), 30) else 3.4))
			elif y < 356: d.zet(x, y, R.WIT, 4.0 if y < 355 else 5.0)
			else:
				var kx := posmod(floori((x - 135.0) / s + 300.0 + (4.0 if y > 357 else 0.0)), 9)
				d.zet(x, y, R.KLINKER, 4.0 if kx == 0 or y == 358 else 2.4 + (Ruis.heel(floori((x - 135.0) / s / 9.0), y / 2, 3) % 3) * 0.4)

## Een zachte schaduw op de stoep: een plat ovaal, naar links.
static func schaduw(d: Doek, cx: float, cy: float, rx: float, ry: float, hoeveel := 1.5) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			var r := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length()
			if r < 0.90 or r < 1.0 and (x + y) % 2: d.tint(x, y, hoeveel)
