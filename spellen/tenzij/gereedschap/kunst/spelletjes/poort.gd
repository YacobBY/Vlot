# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Mits: het plein voor de stadspoort van Regelrecht, recht van voren. Twee lagen: de lucht, en de muur met het plein (daartussen drijven de wolken).
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const B := 270
const H := 430
const MUUR := 236          ## bovenkant van de muur
const VOET := 336          ## hier begint het plein
const TOREN := [178, 262]
const POORT := [196, 242, 266]      ## links, rechts, top van de boog

static func lucht() -> Image:
	var img := Image.create_empty(B, VOET, false, Image.FORMAT_RGBA8)
	var rij: Array = Palet.LUCHT["dag"]
	for y in VOET:
		for x in B:
			var t := clampf(float(y) / 250.0, 0.0, 0.999) * (rij.size() - 1)
			img.set_pixel(x, y, rij[mini(Vel.trap(t, x, y), rij.size() - 1)])
	return img

static func licht(x: int, y: int) -> float:
	var l := 1.5
	l += 1.2 * clampf((150.0 - x) / 200.0, 0.0, 1.0)
	l -= 0.9 * clampf(1.0 - Vector2((x - 190.0) / 130.0, (y - 380.0) / 60.0).length(), 0.0, 1.0)
	l += 1.0 * clampf((y - 395.0) / 50.0, 0.0, 1.0)
	return l

static func _stenen(x: int, y: int, hoog: int, breed: int, zaad: int) -> int:
	var rij := floori(float(y) / hoog)
	var q := x + (rij % 2) * (breed / 2) + int(Ruis.heel(rij, 3, zaad) % 5)
	var nr := floori(float(q) / breed)
	if posmod(y, hoog) == 0: return 4
	if posmod(q, breed) == 0: return 4
	var t := 1 + int(Ruis.punt(nr, rij, zaad) < 0.24) + int(Ruis.punt(nr, rij, zaad + 9) < 0.10)
	if posmod(y, hoog) == 1: t -= 1
	return t

static func muur() -> Image:
	var v := Vel.new(B, H)
	# de stad achter de muur
	for h: Array in [[2, 206, 30, R.ROZE, R.ROOD], [33, 196, 26, R.ZANDSTEEN, R.LILA], [62, 210, 34, R.MARMER, R.PETROL], [100, 200, 24, R.BAKSTEEN, R.BLAUW], [126, 212, 40, R.ZANDSTEEN, R.ROOD]]:
		v.blok(h[0], h[1], h[0] + h[2], MUUR + 4, h[3], 2)
		v.vh([[h[0] - 2, h[1]], [h[0] + h[2] * 0.5, h[1] - h[2] * 0.55], [h[0] + h[2] + 2, h[1]]], h[4], func(x: int, y: int) -> int: return 2 + int(posmod(y, 4) == 0))
		for i in 2: v.blok(h[0] + 5 + i * (h[2] - 15), h[1] + 7, h[0] + 10 + i * (h[2] - 15), h[1] + 14, R.BLAUW, 5)
	for q: Array in [[20, 222, 15], [172, 214, 17], [92, 224, 10]]: v.ov(q[0], q[1], q[2], q[2] * 0.9, R.GROEN, func(x: int, y: int) -> int: return 3 + int(Ruis.vlek(x, y, 5.0, 4) < 0.4) - int(Ruis.vlek(x, y, 4.0, 8) > 0.66), {"bol": true})
	# de muur, met kantelen
	v.blok(0, MUUR, B, VOET, R.ZANDSTEEN, func(x: int, y: int) -> int: return _stenen(x, y - MUUR, 11, 21, 3), {"kant": false})
	for i in 15: if i * 20 + 4 < TOREN[0] - 6: v.blok(i * 20 + 2, MUUR - 10, i * 20 + 14, MUUR + 1, R.ZANDSTEEN, func(x: int, y: int) -> int: return 1 + int(posmod(x + y, 7) == 0))
	v.blok(0, MUUR, TOREN[0], MUUR + 4, R.MARMER, 2)
	for x in TOREN[0]: for j in 3: v.tint(x, MUUR + 4 + j, 2 - j)
	# de toren
	v.blok(TOREN[0], 198, TOREN[1], VOET, R.BAKSTEEN, func(x: int, y: int) -> int: return _stenen(x, y, 6, 13, 21) + 0, {"kant": true})
	v.vh([[TOREN[0] - 5, 199], [220, 150], [TOREN[1] + 5, 199]], R.PETROL, func(x: int, y: int) -> int: return 3 + int(posmod(y, 5) == 0) + int(posmod(x + (y / 5) * 4, 8) == 0))
	v.blok(TOREN[0] - 5, 197, TOREN[1] + 5, 202, R.MARMER, 2)
	v.st([[220, 152], [220, 136]], 2.0, R.IJZER, 3)
	v.ov(220, 153, 3, 3, R.GOUD, 2, {"bol": true})
	# het klokkenraam
	v._vorm(Rect2(205, 208, 28, 34), func(q: Vector2) -> bool: return absf(q.x - 219.0) < 13.0 and (q.y > 221.0 and q.y < 241.0 or (q - Vector2(219, 221)).length() < 13.0), R.MARMER, 2, {})
	v._vorm(Rect2(208, 211, 22, 30), func(q: Vector2) -> bool: return absf(q.x - 219.0) < 10.0 and (q.y > 221.0 and q.y < 238.0 or (q - Vector2(219, 221)).length() < 10.0), R.NOOT, 7, {"kant": false})
	# de poort: een boog van lichte steen, en erachter een straatje in de zon
	var m := Vector2((POORT[0] + POORT[1]) * 0.5, POORT[2] + 23.0)
	v._vorm(Rect2(POORT[0] - 8, POORT[2] - 9, 62, 90), func(q: Vector2) -> bool: return q.y < VOET and (absf(q.x - m.x) < 31.0 and q.y > m.y or (q - m).length() < 31.0), R.MARMER, func(x: int, y: int) -> int:
		var a := (Vector2(x, y) - m).angle() if y < m.y else 0.0
		return 1 + int(y < m.y and posmod(int((a + PI) * 9.0), 4) == 0) + int(y >= m.y and posmod(y, 12) == 0) * 2, {})
	v._vorm(Rect2(POORT[0], POORT[2], 46, 72), func(q: Vector2) -> bool: return q.y < VOET + 1 and (absf(q.x - m.x) < 23.0 and q.y > m.y or (q - m).length() < 23.0), R.STOEP, func(x: int, y: int) -> int:
		if y > 318: return 1 + int(posmod(y, 5) == 0)
		return 2, {"kant": false})
	for y in range(POORT[2], 319):                # het straatje
		for x in range(POORT[0], POORT[1]):
			if Vector2(x + 0.5, y + 0.5).distance_to(m) > 23.0 and y < m.y: continue
			var k := x - POORT[0]
			if k < 13: v.zet(x, y, R.ROZE, 3 + int(posmod(y - k / 3, 13) in [4, 5, 6, 7, 8] and posmod(k, 13) in [4, 5, 6, 7]) * 3)
			elif k > 31: v.zet(x, y, R.ZANDSTEEN, 3 + int(posmod(y + k / 3, 14) in [4, 5, 6, 7, 8, 9] and k in [36, 37, 38, 39]) * 3)
			elif y < 296: v.kleur(x, y, Palet.LUCHT["dag"][clampi((y - 268) / 7 + 2, 0, 6)])
			else: v.zet(x, y, R.GROEN, 3 + int(Ruis.punt(x, y, 4) < 0.3))
	for x in range(POORT[0], POORT[1]): for j in 4: v.tint(x, POORT[2] + 1 + j, 2)
	for y in range(290, VOET): v.tint(POORT[0], y, 3); v.tint(POORT[0] + 1, y, 2); v.tint(POORT[0] + 2, y, 1)
	# het raam van Reiger: een donker gat met een kozijn; de luiken zijn los
	v.blok(88, 258, 128, 306, R.MARMER, 2)
	v.blok(92, 262, 124, 302, R.NOOT, 7, {"kant": false})
	v.blok(85, 303, 131, 308, R.MARMER, 1)
	# een lantaarn en bloembakken
	v.st([[158, 262], [166, 262]], 2.0, R.IJZER, 4)
	v.blok(162, 264, 171, 278, R.GOUD, 2, {"rond": 2.0})
	v.blok(161, 262, 172, 265, R.IJZER, 4)
	v.blok(161, 277, 172, 279, R.IJZER, 4)
	for q: Array in [[12, 306], [44, 306]]:
		v.blok(q[0], q[1], q[0] + 26, q[1] + 9, R.NOOT, 3)
		for i in 9: v.ov(q[0] + 2 + i * 2.8, q[1] - 2 - (i * 7 % 4), 2.6, 2.6, [R.ROOD, R.GROEN, R.GOUD][i % 3], 3, {"kant": false, "lijn": false})
	for q: Array in [[14, 262], [46, 262]]:
		v.blok(q[0], q[1], q[0] + 22, q[1] + 34, R.MARMER, 2)
		v.blok(q[0] + 3, q[1] + 3, q[0] + 19, q[1] + 31, R.BLAUW, func(x: int, y: int) -> int: return 4 - int(posmod(x + y, 17) < 4) * 2, {"kant": false})
		v.blok(q[0] + 10, q[1] + 3, q[0] + 12, q[1] + 31, R.MARMER, 3, {"kant": false})
		v.blok(q[0] + 3, q[1] + 14, q[0] + 19, q[1] + 16, R.MARMER, 3, {"kant": false})
	# de plint, en het plein: grote tegels die naar voren groter worden
	v.blok(0, VOET - 7, POORT[0] - 8, VOET, R.MARMER, func(x: int, y: int) -> int: return 3 + int(posmod(x, 24) == 0) * 2)
	v.blok(POORT[1] + 8, VOET - 7, B, VOET, R.MARMER, 3)
	var vp := Vector2(150, 236)
	for y in range(VOET, H):
		var s := y + 0.5 - vp.y
		for x in B:
			var w := 3400.0 / s
			var u := (x + 0.5 - vp.x) * 5.0 / s + 0.5 * (floori(w) % 2)
			var du := u - floorf(u)
			var dw := w - floorf(w)
			var t := 1 + int(Ruis.punt(floori(u), floori(w), 5) < 0.28) + int(Ruis.punt(floori(u), floori(w), 15) < 0.1)
			if du < 5.0 / s or dw < 3400.0 / (s * s): t = 4
			elif Ruis.punt(x, y, 6) < 0.018: t += 1
			v.zet(x, y, R.STOEP, t)
	for x in range(0, B): for j in 9: if not (x > POORT[0] and x < POORT[1]): v.tint(x, VOET + j, 2 if j < 4 else 1)
	return v.klaar(licht)

# ------------------------------------------------------------------ wat los is

static func luik(open: bool) -> Vel:
	var v := Vel.new(80, 60)
	for k in 2:
		var x := (24 + k * 16) if not open else (7 + k * 50)
		v.blok(x, 8, x + 16 if not open else x + 13, 48, R.PETROL, func(px: int, py: int) -> int: return 3 + int(posmod(py, 5) == 0))
		v.blok(x + 2, 26, x + 14 if not open else x + 11, 29, R.PETROL, 2)
	v.omlijn(7)
	return v

static func bel(stand: int) -> Vel:
	var v := Vel.new(30, 30)
	var d: float = [0.0, -4.0, 4.0][stand]
	v.vh([[13 + d * 0.2, 5], [17 + d * 0.2, 5], [20 + d * 0.7, 14], [22 + d, 19], [8 + d, 19], [10 + d * 0.7, 14]], R.GOUD, 2)
	v.ov(15 + d * 1.5, 21, 2.2, 2.2, R.KOPER, 4)
	v.blok(7 + d, 18, 23 + d, 20, R.GOUD, 4, {"kant": false})
	v.omlijn(6)
	return v

## Het draaiorgel: een kast met pijpen, een slinger en een wiel. Twee beeldjes: de slinger om, en de klepjes open.
static func orgel(stand: int) -> Vel:
	var v := Vel.new(80, 80)
	v.ov(20, 66, 9, 9, R.NOOT, 4); v.ov(20, 66, 5.5, 5.5, R.GOUD, 3); v.ov(20, 66, 2, 2, R.NOOT, 5)
	v.ov(54, 66, 9, 9, R.NOOT, 4); v.ov(54, 66, 5.5, 5.5, R.GOUD, 3); v.ov(54, 66, 2, 2, R.NOOT, 5)
	v.blok(8, 28, 66, 62, R.ROOD, 3, {"rond": 2.0})
	v.vh([[6, 29], [12, 17], [37, 9], [62, 17], [68, 29]], R.PETROL, 3)
	v.ov(37, 20, 5, 5, R.GOUD, 2, {"bol": true})
	v.blok(12, 32, 62, 50, R.PAPIER, 2)
	for i in 8:
		var h := 11.0 - absf(i - 3.5) * 1.6
		v.blok(14.5 + i * 5.8, 47 - h, 18.5 + i * 5.8, 49, R.GOUD, 2)
		v.blok(15.5 + i * 5.8, 44 - (1 if (i + stand) % 2 == 0 else 0), 17.5 + i * 5.8, 46, R.NOOT, 6, {"kant": false, "lijn": false})
	v.blok(10, 52, 64, 58, R.GOUD, func(x: int, _y: int) -> int: return 3 if posmod(x + stand * 4, 8) < 4 else 5)
	var s := Vector2(70, 44) + (Vector2(5, -5) if stand == 0 else Vector2(5, 5))
	v.st([[66, 44], [s.x, s.y]], 2.0, R.IJZER, 3); v.ov(s.x, s.y, 2.5, 2.5, R.NOOT, 3)
	v.omlijn(7)
	return v

static func ijskar() -> Vel:
	var v := Vel.new(80, 90)
	v.st([[38, 30], [38, 62]], 3.0, R.MARMER, 3)
	v._vorm(Rect2(6, 8, 64, 26), func(q: Vector2) -> bool: return q.y < 30 and ((q - Vector2(38, 32)) / Vector2(32, 23)).length() < 1.0, R.ROOD, func(x: int, _y: int) -> int: return 2 if posmod(x - 6, 16) < 8 else 3, {})
	for x in range(6, 70): if posmod(x - 6, 16) >= 8: for y in range(8, 30): if v.vol(x, y): v.zet(x, y, R.PAPIER, 1 + int(x < 20) * 2)
	v.ov(24, 78, 8, 8, R.NOOT, 4); v.ov(24, 78, 4.5, 4.5, R.PAPIER, 3)
	v.ov(54, 78, 8, 8, R.NOOT, 4); v.ov(54, 78, 4.5, 4.5, R.PAPIER, 3)
	v.blok(12, 54, 66, 74, R.BLAUW, 2, {"rond": 2.0})
	v.blok(10, 51, 68, 56, R.PAPIER, 1)
	v.vh([[34, 60], [44, 60], [39, 71]], R.KAFT, 3); v.ov(39, 59, 5.5, 4.5, R.ROZE, 1, {"bol": true})
	v.omlijn(7)
	return v

static func ijsje(k := 0) -> Vel:
	var v := Vel.new(20, 24)
	v.vh([[5, 11], [14, 11], [9.5, 21]], R.KAFT, func(x: int, y: int) -> int: return 2 + int(posmod(x + y, 3) == 0))
	v.ov(9.5, 8, 5.2, 5.2, [R.ROZE, R.GROEN, R.PAPIER][k], 2, {"bol": true})
	v.ov(10.5, 4.5, 2.0, 1.6, [R.ROOD, R.PAPIER, R.NOOT][k], 2)
	v.omlijn(6)
	return v

static func wolk(k: int) -> Vel:
	var v := Vel.new(100, 44)
	var bol: Array = [[[24, 28, 16, 11], [44, 20, 18, 14], [66, 26, 17, 12], [46, 32, 34, 7]], [[20, 26, 13, 9], [38, 20, 15, 12], [54, 28, 13, 8], [36, 31, 26, 6]], [[30, 24, 20, 14], [56, 22, 20, 15], [78, 29, 14, 9], [52, 33, 40, 7]]][k]
	for q: Array in bol: v.ov(q[0], q[1], q[2], q[3], R.MARMER, 1, {"kant": false, "lijn": false})
	for y in range(0, 44): for x in range(0, 100): if v.vol(x, y): v.tint(x, y, clampi(int((y - 20) / 6.0), -1, 3))
	return v

## Een bordje aan een paal, voor in de verte.
static func maan() -> Vel:
	var v := Vel.new(40, 40)
	v.ov(20, 20, 14, 14, R.PAPIER, 1, {"kant": false})
	for q: Array in [[15, 16, 3.5], [25, 24, 2.5], [23, 13, 2.0], [14, 26, 2.0]]: v.ov(q[0], q[1], q[2], q[2], R.PAPIER, 3, {"kant": false, "lijn": false})
	return v
static func zon() -> Vel:
	var v := Vel.new(40, 40)
	v.ov(20, 20, 13, 13, R.GOUD, 1, {"kant": false}); v.ov(20, 20, 10, 10, R.GOUD, 0, {"kant": false, "lijn": false})
	return v
