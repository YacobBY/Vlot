# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het lokaal zelf: de muur met het groene hout, de zijwand, de planken vloer, de balken boven het beeld, en het licht door het raam.
const Vel := preload("res://plekken/bibliotheek/vel.gd")
const R := preload("res://plekken/bibliotheek/rijen.gd")
const K := preload("rijen2.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

static var _beeld: Image = null

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## De zon door het raam op de vloer: twee keer twee ruiten, schuin naar linksvoor. 0 tot 1.
static func zon(x: float, y: float) -> float:
	var d := Vector2(x, y) - Vector2(232, 212)
	var U := Vector2(26, 27)
	var V := Vector2(-140, 62)
	var n := U.x * V.y - U.y * V.x
	var u := (d.x * V.y - d.y * V.x) / n
	var w := (U.x * d.y - U.y * d.x) / n
	if u < 0.0 or u > 1.0 or w < 0.10 or w > 1.0: return 0.0
	if absf(u - 0.5) < 0.035 or absf(w - 0.55) < 0.028: return 0.0
	return 1.0 - 0.35 * w

static func licht(x: int, y: int) -> float:
	var l := 1.75
	l -= 1.0 * _om(x, y, Vector2(262, 150), Vector2(110, 130))
	l -= 0.9 * _om(x, y, Vector2(M.KACHEL.x, 196), Vector2(66, 54))
	l -= 0.9 * _om(x, y, Vector2(140, 280), Vector2(150, 70))
	l += 0.9 * clampf((34.0 - y) / 90.0, 0.0, 1.6)
	l += 0.7 * clampf((46.0 - x) / 60.0, 0.0, 1.0) * (0.4 if y > 150 and y < 230 else 1.0)
	l += 1.1 * clampf((y - 326.0) / 48.0, 0.0, 1.0)
	if y >= M.vloerrij(x): l -= 2.0 * zon(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

static func beeld() -> Image:
	if _beeld == null: _beeld = teken().klaar(func(x: int, y: int) -> float: return licht(x, y - M.BOVEN))
	return _beeld

static func teken() -> Vel:
	var o := M.BOVEN
	var v := Vel.new(270, 360 + o)
	_muur(v, o)
	_balken(v, o)
	_zijwand(v, o)
	_vloer(v, o)
	_tekeningen(v, o)
	_kaart(v, o)
	_kastje(v, o)
	_pijp(v, o)
	_mat(v, o)
	for q: Array in [[M.KACHEL.x - 3, M.KACHEL.y - 1, 32, 6], [(M.VISTAFEL[0] + M.VISTAFEL[2]) / 2.0 - 7, M.VISTAFEL[1] - 7, 38, 9], [20, M.TAFEL[1] - 9, 46, 13], [250, M.TAFEL2[1] - 10, 42, 13]]: schaduw(v, o, q[0], q[1], q[2], q[3])
	return v

static func schaduw(v: Vel, o: int, x: float, y: float, rx: float, ry: float, toon := 2) -> void:
	for yy in range(int(y - ry), int(y + ry) + 1): for xx in range(int(x - rx), int(x + rx) + 1):
		var af := Vector2((xx + 0.5 - x) / rx, (yy + 0.5 - y) / ry).length()
		if af < 1.0 and yy >= M.vloerrij(xx): v.tint(xx, yy + o, toon if af < 0.72 else toon - 1)

# ------------------------------------------------------------------ muren

## De rij op de achterwand, en hoe ver langs de muur: zo krijgt de zijwand dezelfde tekening.
static func _muurkleur(langs: float, rij: float, zijkant: bool) -> Array:
	var d := 1 if zijkant else 0
	if rij < M.LAMBRI:
		var t := 1 + d
		if Ruis.punt(floori(langs / 4.0), floori(rij), 11) < 0.018: t += 1
		if rij > M.LAMBRI - 3: t += 1
		return [K.CREME, t]
	if rij < M.LAMBRI + 5: return [K.SALIE, [0, 1, 2, 4, 6][int(rij - M.LAMBRI)] + d]
	if rij > M.VLOER - 8: return [K.SALIE, (2 if rij < M.VLOER - 7 else 5 if rij > M.VLOER - 1.5 else 3) + d]
	var p := posmod(floori(langs), 11)
	var t := 6 if p == 0 else 2 if p == 1 else 3
	if Ruis.punt(floori(langs / 11.0), 3, 7) < 0.3: t += 1 if p > 1 else 0
	if Ruis.punt(floori(langs), floori(rij / 9.0), 8) < 0.07: t += 1
	if rij < M.LAMBRI + 8: t += 1
	return [K.SALIE, t + d]

static func _muur(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER): for x in M.HOEK:
		var q := _muurkleur(x, y + 0.5, false)
		v.zet(x, y + o, q[0], q[1])

static func _zijwand(v: Vel, o: int) -> void:
	for x in range(M.HOEK, 270):
		var s := (x + 0.5 - M.VP.x) / (M.HOEK - M.VP.x)
		for y in range(-o, int(M.vloerrij(x))):
			var rij := M.VP.y + (y + 0.5 - M.VP.y) / s
			var q := _muurkleur(M.HOEK + 190.0 * log(s), rij, true)
			v.zet(x, y + o, q[0], q[1])
	for y in range(-o, M.VLOER): v.tint(M.HOEK, y + o, 1); v.tint(M.HOEK - 1, y + o, 1)

## Boven het beeld: de zoldering met balken, en een lamp aan een koord.
static func _balken(v: Vel, o: int) -> void:
	for y in range(-o, -46): for x in 270:
		var s := (M.VP.y - y) / (M.VP.y + 46.0)
		var w := (x - M.VP.x) / s
		var t := 4 + int(posmod(floori(w / 9.0), 2) == 0) * 0 + int(absf(fposmod(w / 9.0, 1.0)) < 0.12 / s)
		v.zet(x, y + o, R.HOUT, t + 1)
	for y0: float in [-46.0, -76.0, -118.0]:
		v.blok(-4, y0 - 9 + o, 274, y0 + o, R.HOUT, func(x: int, y: int) -> int: return 4 + int(Ruis.punt(floori((x + y * 9) / 15.0), y, 4) < 0.2))
		for x in 270: for j in 4: v.tint(x, int(y0) + j + o, 2 if j < 2 else 1)

# ------------------------------------------------------------------ vloer

static func _vloer(v: Vel, o: int) -> void:
	for y in range(M.VLOER, 360):
		var s := y + 0.5 - M.VP.y
		for x in 270:
			if y < floori(M.vloerrij(x)): continue
			var u := (x + 0.5 - M.VP.x) * 7.6 / s + 40.0
			var w := 2400.0 / s
			var iu := floori(u)
			var iw := floori(w / 5.4 + Ruis.punt(iu, 1, 5) * 7.0)
			var du := (u - iu) * s / 7.6                       # in pixels
			var t := 2 + int(Ruis.punt(iu, iw, 9) < 0.34) - int(Ruis.punt(iu, iw, 9) > 0.86)
			if du < 1.0: t += 2
			elif du < 2.0: t -= 1
			if floori((2400.0 / (s + 1.0)) / 5.4 + Ruis.punt(iu, 1, 5) * 7.0) != iw: t += 2
			elif Ruis.vlek((u - iu) * 9.0 + iu * 31.0, w * 1.1 + iw * 17.0, 1.7, 6) > 0.80: t += 1
			if y < M.VLOER + 4 and x < M.HOEK: t += 2 if y < M.VLOER + 2 else 1
			elif x >= M.HOEK and y < M.vloerrij(x) + 4: t += 1
			v.zet(x, y + o, R.HOUT, t)

# ------------------------------------------------------------------ aan de muur

## Aan een touwtje boven het bord hangen tekeningen: van elk kind een.
static func _tekeningen(v: Vel, o: int) -> void:
	var lijn := []
	for i in 13: lijn.append([62.0 + i * 13.2, 11.0 + 5.0 * sin(PI * i / 12.0) + o])
	v.st(lijn, 1.0, R.KAFT, 4, {"kant": false, "lijn": false})
	for i in 7:
		var x := 76.0 + i * 20.6
		var y := 11.0 + 5.0 * sin(PI * (x - 62.0) / 158.0) + o
		var k := 0.9 * sin(i * 2.4)
		v.vh([[x - 8, y + 1 - k], [x + 8, y + 1 + k], [x + 8 - k, y + 20 + k], [x - 8 - k, y + 20 - k]], R.PAPIER, 1)
		v.blok(x - 1, y - 2, x + 1, y + 3, R.HOUT, 3, {"lijn": false})
		_prent(v, i, int(x), int(y) + 11)

static func _prent(v: Vel, i: int, x: int, y: int) -> void:
	var s := {"kant": false, "lijn": false}
	match i:
		0:                                                   # een vis
			v.ov(x, y, 4.5, 3.0, R.POT, 2, s)
			v.vh([[x + 3, y], [x + 7, y - 3], [x + 7, y + 3]], R.POT, 3, s)
			v.zet(x - 3, y - 1, R.NOOT, 7)
			v.st([[x - 6, y + 6], [x + 6, y + 6]], 1.0, R.BLAUW, 3, s)
		1:                                                   # een huis met rook
			v.blok(x - 4, y, x + 4, y + 6, R.ROOD, 3, s)
			v.vh([[x - 6, y], [x + 6, y], [x, y - 5]], R.BLAUW, 4, s)
			v.blok(x - 1, y + 2, x + 1, y + 6, R.NOOT, 5, s)
			for q: Array in [[3, -6], [4, -7], [3, -8]]: v.zet(x + q[0], y + q[1], R.LILA, 4)
		2:                                                   # de zon boven gras
			v.ov(x, y - 1, 3.4, 3.4, R.GOUD, 2, s)
			for a in 8: v.zet(roundi(x - 0.5 + 6.0 * cos(a * PI / 4)), roundi(y - 1.5 + 6.0 * sin(a * PI / 4)), R.GOUD, 3)
			v.blok(x - 7, y + 6, x + 7, y + 8, R.GROEN, 3, s)
		3:                                                   # een slak
			v.st([[x - 6, y + 5], [x + 5, y + 5]], 2.6, R.KAFT, 3, s)
			v.ov(x + 1, y + 1, 4.0, 4.0, R.LILA, 3, s)
			v.ov(x + 1, y + 1, 1.8, 1.8, R.LILA, 5, s)
			for q: Array in [[-6, 2], [-7, 1], [-4, 2], [-4, 1]]: v.zet(x + q[0], y + q[1], R.KAFT, 5)
		4:                                                   # een boot
			v.vh([[x - 6, y + 3], [x + 6, y + 3], [x + 4, y + 7], [x - 4, y + 7]], R.ROOD, 4, s)
			v.vh([[x, y - 6], [x, y + 2], [x + 5, y + 2]], R.BLAUW, 3, s)
			v.st([[x - 0.5, y - 6], [x - 0.5, y + 3]], 1.0, R.NOOT, 5, s)
		5:                                                   # een heel lange nek: daarom hangt die sjaal daar
			v.st([[x + 2, y + 5], [x - 1, y - 5]], 2.6, R.GOUD, 3, s)
			v.blok(x, y + 3, x + 7, y + 6, R.GOUD, 3, s)
			v.blok(x - 4, y - 7, x, y - 4, R.GOUD, 3, s)
			for q: Array in [[1, 7], [1, 8], [5, 7], [5, 8]]: v.zet(x + q[0], y + q[1], R.GOUD, 5)
			for q: Array in [[0, -3], [1, 1], [3, 4], [5, 4]]: v.zet(x + q[0], y + q[1], R.NOOT, 4)
		6:                                                   # een boom met een deur
			v.blok(x - 2, y, x + 2, y + 8, R.NOOT, 4, s)
			v.ov(x, y - 2, 6.0, 5.0, R.GROEN, 3, s)
			v.blok(x - 1, y + 4, x + 1, y + 8, R.GOUD, 2, s)

## De landkaart, zonder letters: de rivier van boven naar beneden, van de bergen naar de zee, met overal een huisje.
static func _kaart(v: Vel, o: int) -> void:
	var x0 := 192
	var x1 := 219
	var y0 := 46 + o
	var y1 := 106 + o
	v.blok(x0 - 2, y0 - 4, x1 + 2, y0, R.NOOT, 3, {"rond": 1.5})
	v.blok(x0, y0, x1, y1, R.KAFT, 1)
	for y in range(y0 + 2, y1 - 2): for x in range(x0 + 2, x1 - 2):
		var f := float(y - y0) / (y1 - y0)
		var rivier := (x0 + x1) / 2.0 + 6.0 * sin(f * 7.0) + 2.0 * sin(f * 17.0)
		var rij: Array = R.GROEN
		var t := 2 + int(Ruis.vlek(x, y, 5.0, 3) > 0.6)
		if f > 0.84 + 0.03 * sin(x * 0.6): rij = R.BLAUW; t = 2 + int(posmod(x + y * 2, 7) == 0)
		elif f < 0.16 + 0.05 * sin(x * 0.9): rij = R.PAPIER; t = 2 + int(posmod(x * 2 + y, 5) < 2)
		elif absf(x + 0.5 - rivier) < 0.9 + f * 1.8: rij = R.BLAUW; t = 2
		elif absf(x + 0.5 - rivier) < 2.0 + f * 1.8: rij = R.KAFT; t = 1
		v.zet(x, y, rij, t)
	for q: Array in [[6, 14], [18, 20], [7, 29], [19, 36], [8, 44], [18, 48]]:
		v.blok(x0 + q[0], y0 + q[1], x0 + q[0] + 3, y0 + q[1] + 2, R.PAPIER, 1, {"kant": false, "lijn": false})
		v.blok(x0 + q[0], y0 + q[1] - 1, x0 + q[0] + 3, y0 + q[1], R.ROOD, 3, {"kant": false, "lijn": false})
	v.blok(x0 - 2, y1 - 1, x1 + 2, y1 + 3, R.NOOT, 4, {"rond": 1.5})
	for y in range(y0, y1 + 4): v.tint(x0 - 3, y, 1)
	v.st([[x0 + 3, y0 - 4], [(x0 + x1) / 2.0, y0 - 9], [x1 - 3, y0 - 4]], 1.0, R.KAFT, 5, {"kant": false, "lijn": false})

## Een laag kastje met laden, tegen de muur: daar staat de wereldbol op.
static func _kastje(v: Vel, o: int) -> void:
	var q: Array = M.KASTJE
	v.blok(q[0] + 2, q[3] + o - 3, q[0] + 5, q[3] + 2 + o, R.NOOT, 6)
	v.blok(q[2] - 5, q[3] + o - 3, q[2] - 2, q[3] + 2 + o, R.NOOT, 6)
	v.blok(q[0], q[1] + o, q[2], q[3] + o - 2, R.HOUT, 4)
	for i in 3:
		var y: int = q[1] + 6 + i * 12 + o
		v.blok(q[0] + 3, y, q[2] - 3, y + 10, R.HOUT, 3, {"rond": 1.0})
		v.ov((q[0] + q[2]) / 2.0, y + 5, 1.7, 1.5, R.GOUD, 2, {})
	v.blok(q[0] - 2, q[1] - 2 + o, q[2] + 2, q[1] + 2 + o, R.HOUT, 2, {"rond": 1.0})
	for y in range(q[1] + o, q[3] + o): v.tint(q[0] - 1, y, 1); v.tint(q[0] - 2, y, 1)

## De pijp van de kachel gaat recht omhoog, tot door het dak.
static func _pijp(v: Vel, o: int) -> void:
	v.blok(M.KACHEL.x - 5, -2, M.KACHEL.x + 5, 156 + o, R.IJZER, func(x: int, _y: int) -> int:
		var u := x - M.KACHEL.x
		return 6 if u < -3 else 5 if u < 1 else 3 if u < 3 else 4, {"kant": false})
	for y: int in [-62, 14, 88]: v.blok(M.KACHEL.x - 6, y + o, M.KACHEL.x + 6, y + 5 + o, R.IJZER, 3)
	for y in range(0, M.LAMBRI + o): for j in 3: v.tint(M.KACHEL.x - 7 - j, y, 1)

## De mat bij de deur, onderaan in beeld: daar ben je binnengekomen.
static func _mat(v: Vel, o: int) -> void:
	v.vh([[104, 349 + o], [164, 349 + o], [170, 364 + o], [98, 364 + o]], R.PETROL, func(x: int, y: int) -> int: return 4 + int(posmod(x + y, 3) == 0))
	v.vh([[109, 352 + o], [159, 352 + o], [163, 364 + o], [105, 364 + o]], R.KAFT, func(x: int, y: int) -> int: return 3 + int(posmod(x - y, 3) == 0), {"kant": false})
