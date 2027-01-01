# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het atelier: lichtblauwe planken, een groot raam met een ochtend erachter, een plank vol speelgoed, een werkbank, en overal houtkrullen. De zon komt laag door het raam.
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

const PLANKEN: Array = [Color("#F6FAF4"), Color("#E1EDEC"), Color("#C8DCE2"), Color("#AECADA"), Color("#94B3CB"), Color("#7C9ABA"), Color("#6882A4"), Color("#566B8B"), Color("#465670"), Color("#384459")]      ## de geverfde wand

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## De zon op de vloer, met de schaduw van de roeden. 0 tot 1.
static func zon(x: float, y: float) -> float:
	var s := y - M.VLOER
	if s < 44.0 or s > 134.0: return 0.0
	var links := 150.0 - s * 0.86
	var u := (x - links) / (74.0 + s * 0.24)
	if u < 0.0 or u > 1.0: return 0.0
	var w := (s - 44.0) / 90.0
	if minf(absf(u - 0.333), absf(u - 0.667)) < 0.022 or absf(w - 0.36) < 0.026 or absf(w - 0.72) < 0.024: return 0.15
	return clampf(minf(u, 1.0 - u) * 16.0, 0.0, 1.0) * clampf((134.0 - s) / 34.0, 0.3, 1.0)

static func licht(x: int, y: int) -> float:
	var l := 1.7
	l += 1.8 * clampf((26.0 - y) / 130.0, 0.0, 1.0)
	l += 0.9 * clampf((70.0 - x) / 90.0, 0.0, 1.0) * clampf((230.0 - y) / 120.0, 0.0, 1.0)
	l += 0.9 * clampf((y - 300.0) / 60.0, 0.0, 1.0)
	l -= 1.0 * _om(x, y, Vector2(214, 84), Vector2(110, 110))
	l -= 0.7 * _om(x, y, Vector2(146, 220), Vector2(120, 70))
	if y >= M.VLOER: l -= 1.7 * zon(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_muur(v, M.BOVEN)
	_raam(v, M.BOVEN)
	_plank(v, M.BOVEN)
	_bank(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	return v

static func _muur(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in 270:
			var k := floori((x + 7) / 15.0)
			var u := posmod(x + 7, 15)
			var t := 2 + int(Ruis.punt(k, 5, 4) < 0.3)
			if u == 0: t = 5
			elif u == 1: t -= 1
			elif Ruis.punt(x, floori((y + 200) / 11.0), 14) < 0.035: t += 1
			if y > M.VLOER - 11:                                              # de plint
				t = [1, 2, 2, 2, 2, 3, 2, 2, 2, 3, 5][y - M.VLOER + 11]
			v.zet(x, y + o, PLANKEN, t)
	# het dak: twee balken en schuine planken, waar van alles aan hangt
	for y in range(-o, -74):
		for x in 270:
			var t := 4 + int(posmod(y + x / 3, 12) == 0) * 2
			v.zet(x, y + o, R.HOUT, t)
	for y in range(-74, -60): for x in 270: v.zet(x, y + o, R.HOUT, [2, 3, 3, 4, 4, 4, 4, 4, 4, 5, 5, 5, 6, 7][y + 74] + int(Ruis.punt(floori((x + y * 7) / 13.0), y, 3) < 0.15))
	for x in 270: for d in 4: v.tint(x, -60 + d + o, 1)
	# houten vogels aan draadjes
	for q: Array in [[38, -60, 30, R.ROOD, 1.0], [96, -60, 44, R.GEELV, -1.0], [214, -60, 26, R.GROEN, 1.0], [160, -60, 20, R.BLAUW, -1.0]]: _vogel(v, q[0], q[1] + o, q[2], q[3], q[4])
	# de lat waar de poppen aan hangen
	v.blok(-2, M.LAT + o, 164, M.LAT + 5 + o, R.HOUT, 3)
	for x: int in [8, 58, 108, 156]: v.blok(x - 2, M.LAT - 6 + o, x + 2, M.LAT + 1 + o, R.IJZER, 3)

static func _vogel(v: Vel, x: float, y: float, lang: float, rij: Array, kant: float) -> void:
	v.st([[x, y], [x, y + lang]], 1.0, R.NOOT, 5, {"kant": false, "lijn": false})
	var b := y + lang + 4
	v.vh([[x - kant * 7, b], [x - kant * 15, b - 4], [x - kant * 14, b + 2]], rij, 4)
	v.ov(x, b + 1, 9, 5, rij, 3, {"bol": true})
	v.ov(x + kant * 8, b - 3, 4, 4, rij, 3, {"bol": true})
	v.vh([[x + kant * 11, b - 4], [x + kant * 16, b - 2], [x + kant * 11, b - 1]], R.GOUD, 3)
	v.zet(int(x + kant * 9), int(b - 4), R.NOOT, 8)
	v.vh([[x - 5, b], [x - kant * 3, b - 13], [x + 4, b]], R.PAPIER, 2)

## Buiten: een ochtend met heuvels en de rivier.
static func _buiten(x: int, y: int) -> Color:
	var e := 96.0 + 5.0 * sin(x * 0.045 + 1.0)
	if y < e:
		var t := (y - 24.0) / 74.0
		var rij := [Color("#A9D4F0"), Color("#BFE0F3"), Color("#D6EBF2"), Color("#EAF1E8"), Color("#FBF1D6"), Color("#FFEBC0")]
		for q: Array in [[196, 62, 13, 5], [207, 59, 11, 6], [217, 62, 12, 4], [246, 46, 10, 4], [254, 44, 9, 5]]:
			if Vector2((x - q[0]) / float(q[2]), (y - q[1]) / float(q[3])).length() < 1.0 and y < q[1] + 3: return Color("#FFFEF8") if y < q[1] + 1 else Color("#E6EEF4")
		return rij[clampi(Vel.trap(t * 6.0, x, y), 0, 5)]
	var h2 := 110.0 + 6.0 * sin(x * 0.06 + 3.4)
	if y < h2:
		if Vector2(x - 190, (y - 101) * 1.1).length() < 6.0 or Vector2(x - 197, (y - 103) * 1.1).length() < 4.6: return Color("#6FA678") if (x + y) % 5 else Color("#84B974")
		return Color("#B4D69A") if (x / 3 + y) % 7 else Color("#A3C98E")
	# de rivier
	var m := 214.0 + 16.0 * sin((y - 108) * 0.16) + (y - 110) * 0.5
	if absf(x - m) < 2.0 + (y - 108) * 0.55: return Color("#E6F6F4") if (x + y * 3) % 11 < 2 else Color("#8CCBE2") if absf(x - m) < 1.0 + (y - 108) * 0.45 else Color("#6FB2D4")
	return Color("#9ACB84") if Ruis.punt(x / 2, y, 5) < 0.8 else Color("#83BA78")

static func _raam(v: Vel, o: int) -> void:
	var q: Array = M.RAAM
	v.blok(q[0] - 7, q[1] - 7 + o, q[2] + 7, q[3] + 5 + o, R.PAPIER, 2)
	v.blok(q[0] - 2, q[1] - 2 + o, q[2] + 2, q[3] + 2 + o, R.PAPIER, 4, {"lijn": false})
	for y in range(q[1], q[3]):
		for x in range(q[0], q[2]):
			var k := _buiten(x, y)
			if posmod(x + y, 46) < 5 and y < 92: k = k.lerp(Color("#FFFEF8"), 0.35)
			v.kleur(x, y + o, k)
	for i in [1, 2]:
		var x: int = q[0] + i * (q[2] - q[0]) / 3
		for y in range(q[1], q[3]): for d in 3: v.zet(x - 1 + d, y + o, R.PAPIER, [5, 3, 1][d])
	for i in [1, 2]:
		var y: int = q[1] + i * (q[3] - q[1]) / 3
		for x in range(q[0], q[2]): for d in 3: v.zet(x, y - 1 + d + o, R.PAPIER, [1, 2, 5][d])
	v.blok(q[0] - 10, q[3] + 4 + o, q[2] + 10, q[3] + 9 + o, R.PAPIER, 2)

# ------------------------------------------------------------------ speelgoed dat al af is

static func _plank(v: Vel, o: int) -> void:
	var y := M.PLANK + o
	_tol(v, 14, y, R.ROOD, R.GEELV)
	_trommel(v, 38, y)
	_blokken(v, 62, y)
	_bootje(v, 92, y)
	_ring(v, 122, y)
	_tol(v, 146, y, R.BLAUW, R.PAPIER)
	v.blok(-2, y, 160, y + 5, R.HOUT, 3)
	for x: int in [6, 78, 148]: v.vh([[x - 2, y + 5], [x + 3, y + 5], [x + 3, y + 8], [x - 2, y + 15]], R.HOUT, 4)
	for x in 160: v.tint(x, y + 6, 2); v.tint(x, y + 7, 1)
	# eronder: planken die nog van alles kunnen worden
	for q: Array in [[4, 150, 10, R.HOUT, 3], [14, 166, 7, R.HOUT, 4], [22, 158, 8, R.KAFT, 3], [34, 172, 9, R.HOUT, 3]]:
		v.blok(q[0], q[1] + 20 + o, q[0] + q[2], M.VLOER + 10 + o, q[3], func(x: int, yy: int) -> int: return q[4] + int(Ruis.punt(x, floori(yy / 13.0), 7) < 0.14))

static func _tol(v: Vel, x: float, y: float, rij: Array, ander: Array) -> void:
	v.blok(x - 1.5, y - 22, x + 1.5, y - 14, R.HOUT, 3)
	v.ov(x, y - 22, 2.4, 2.0, rij, 2)
	v.vh([[x - 10, y - 11], [x - 6, y - 15], [x + 6, y - 15], [x + 10, y - 11], [x + 2, y - 1], [x - 2, y - 1]], rij, func(px: int, _y: int) -> int: return 3 + int(px < x - 3) - int(px > x + 3 and px < x + 7))
	v.blok(x - 9, y - 11.5, x + 9, y - 8.5, ander, 2, {"lijn": false})

static func _trommel(v: Vel, x: float, y: float) -> void:
	v.blok(x - 10, y - 15, x + 10, y, R.ROOD, func(px: int, _y: int) -> int: return 3 + int(px < x - 5) - int(px > x + 3 and px < x + 7))
	for i in 5: v.st([[x - 10 + i * 4, y - 13], [x - 8 + i * 4, y - 2]], 1.0, R.PAPIER, 2, {"kant": false, "lijn": false}); v.st([[x - 8 + i * 4, y - 2], [x - 6 + i * 4, y - 13]], 1.0, R.PAPIER, 2, {"kant": false, "lijn": false})
	v.blok(x - 11, y - 17, x + 11, y - 13, R.GOUD, 3, {"rond": 1.0})
	v.blok(x - 11, y - 3, x + 11, y, R.GOUD, 3, {"rond": 1.0})
	v.st([[x - 8, y - 19], [x + 9, y - 21]], 1.6, R.HOUT, 2)
	v.ov(x + 10, y - 21, 2.0, 2.0, R.HOUT, 1)

static func _blokken(v: Vel, x: float, y: float) -> void:
	v.blok(x - 9, y - 9, x, y, R.GROEN, 3)
	v.blok(x, y - 9, x + 9, y, R.BLAUW, 3)
	v.blok(x - 5, y - 18, x + 4, y - 9, R.GEELV, 3)
	v.vh([[x - 6, y - 18], [x + 5, y - 18], [x - 0.5, y - 27]], R.ROOD, 3)
	v.ov(x - 4.5, y - 4.5, 2.0, 2.0, R.PAPIER, 2, {"lijn": false, "kant": false})
	v.vh([[x + 2, y - 2], [x + 4.5, y - 7], [x + 7, y - 2]], R.PAPIER, 2, {"lijn": false, "kant": false})

static func _bootje(v: Vel, x: float, y: float) -> void:
	v.st([[x, y - 7], [x, y - 28]], 1.4, R.HOUT, 3)
	v.vh([[x + 1, y - 27], [x + 12, y - 10], [x + 1, y - 10]], R.PAPIER, 1)
	v.vh([[x - 1, y - 24], [x - 9, y - 10], [x - 1, y - 10]], R.ROOD, 3)
	v.vh([[x - 13, y - 8], [x + 14, y - 8], [x + 9, y], [x - 9, y]], R.BLAUW, func(_x: int, py: int) -> int: return 2 if py < y - 5 else 4)

static func _ring(v: Vel, x: float, y: float) -> void:
	for i in 4:
		var b := 10.0 - i * 2.0
		v.blok(x - b, y - 5 - i * 5, x + b, y - i * 5, [R.BLAUW, R.GROEN, R.GEELV, R.ROOD][i], 3, {"rond": 2.0})
	v.ov(x, y - 22, 3, 3, R.HOUT, 2, {"bol": true})

# ------------------------------------------------------------------ de werkbank en de vloer

static func _bank(v: Vel, o: int) -> void:
	var y := M.BANK + o
	# gereedschap aan de muur, tussen het raam en de bank is geen plaats: het staat in een blok
	v.blok(166, y + 8, 280, M.VLOER + 8 + o, R.HOUT, 5)
	for i in 4: v.blok(168 + i * 27, y + 10, 193 + i * 27, y + 22, R.HOUT, 4); v.ov(180.5 + i * 27, y + 16, 1.8, 1.8, R.NOOT, 5)
	for i in 3:                                                              # kastjes eronder
		v.blok(169 + i * 34, y + 27, 200 + i * 34, M.VLOER + 4 + o, R.HOUT, 4)
		v.blok(173 + i * 34, y + 31, 196 + i * 34, M.VLOER + o, R.HOUT, 5, {"lijn": false})
		v.ov(196 + i * 34, y + 46, 1.6, 2.2, R.NOOT, 5)
	v.blok(162, y + 2, 280, y + 8, R.HOUT, 3)
	for yy in range(y - 3, y + 2): for x in range(164, 270): v.zet(x, yy, R.HOUT, 1 + int(Ruis.punt(floori((x + yy * 5) / 15.0), yy, 9) < 0.25))
	for x in range(164, 270): v.tint(x, y + 9, 2)
	# potten verf, half leeg, met een druip eraan
	for q: Array in [[182, R.GROEN], [222, R.LILA]]:
		v.blok(q[0] - 7, y - 13, q[0] + 7, y + 1, R.LOOD, func(x: int, _y: int) -> int: return 2 + int(x < q[0] - 3) - int(x > q[0] + 2 and x < q[0] + 5))
		v.ov(q[0], y - 13, 7, 2.2, R.LOOD, 1)
		v.ov(q[0], y - 12.7, 5.6, 1.5, q[1], 3, {"kant": false, "lijn": false})
		v.blok(q[0] - 4, y - 12, q[0] - 1, y - 6, q[1], 3, {"rond": 1.2, "lijn": false})
	for q: Array in [[258, -14, R.ROOD], [262, -18, R.HOUT], [266, -12, R.BLAUW]]: v.st([[262, y - 2], [q[0], y + q[1]]], 2.2, q[2], 3)
	v.blok(256, y - 9, 269, y + 1, R.HOUT, 4, {"rond": 1.0})

static func _krul(v: Vel, x: float, y: float, r: float, zaad: int) -> void:
	var a := Ruis.punt(zaad, 1, 3) * TAU
	var p := []
	for i in 9: p.append([x + cos(a + i * 0.8) * r * (1.0 - i * 0.07), y + sin(a + i * 0.8) * r * 0.55 * (1.0 - i * 0.07)])
	v.st(p, 1.6, R.HOUT, func(px: int, py: int) -> int: return 0 + int((px + py) % 3 == 0) * 2, {"kant": false, "lijn": true})

static func _vloer(v: Vel, o: int) -> void:
	const NAAD := [214, 222, 231, 242, 255, 270, 288, 309, 333, 361]
	for i in NAAD.size() - 1:
		for y in range(NAAD[i], mini(NAAD[i + 1], 360)):
			for x in 270:
				var lang := 66 + i * 12
				var p := x + int(Ruis.punt(i, 3, 41) * 130.0)
				var nr := p / lang
				var t := 2 + int(Ruis.punt(nr, i, 5) < 0.4)
				if y == NAAD[i]: t += 2
				elif y == NAAD[i] + 1: t -= 1
				elif p % lang == 0: t += 2
				elif p % lang in [3, lang - 4] and y == (NAAD[i] + NAAD[i + 1]) / 2: t += 3
				elif Ruis.punt(floori((x + nr * 13) / (11.0 + i)), y, 31) < 0.10: t += 1
				v.zet(x, y + o, R.HOUT, t)
	for y in range(M.VLOER, M.VLOER + 6): for x in 270: v.tint(x, y + o, 2 if y < M.VLOER + 3 else 1)
	# zaagsel, en krullen die van de schaaf kwamen
	for i in 190:
		var x := int(Ruis.punt(i, 1, 51) * 270)
		var y := 226 + int(Ruis.punt(i, 2, 51) * 130)
		v.zet(x, y + o, R.HOUT, int(Ruis.punt(i, 3, 51) * 2))
	for i in 15: _krul(v, 12 + Ruis.punt(i, 4, 51) * 246, 250 + Ruis.punt(i, 5, 51) * 104 + o, 3.0 + Ruis.punt(i, 6, 51) * 2.6, i)
	# verfspetters, van jaren
	for q: Array in [[74, 268, R.ROOD], [82, 272, R.ROOD], [190, 344, R.BLAUW], [198, 340, R.BLAUW], [126, 352, R.GEELV], [20, 318, R.GROEN]]:
		v.ov(q[0], q[1] + o, 3.4, 1.6, q[2], 3, {"kant": false, "lijn": false})
		v.zet(q[0] + 6, q[1] + 1 + o, q[2], 3)
	v.veeg(146, 264 + o, 84, 9, 2)
