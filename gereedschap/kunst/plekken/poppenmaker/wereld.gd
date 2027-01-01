# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tafel met de hele rivier in het klein: links de berg en het dorp, in het midden de stad met de klok, rechts de haven en de zee. Daaromheen rijdt het treintje.
## Op de tafel reken je in tafelmaten: (X, Y) vanaf het midden, X naar rechts en Y naar voren; _op() maakt er een pixel van.
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const BEELDEN := 48
const RIVIER := [[-54.0, -30.0], [-40.0, -6.0], [-56.0, 14.0], [-34.0, 32.0], [-8.0, 24.0], [6.0, 2.0], [26.0, 10.0], [38.0, 30.0], [62.0, 22.0]]

static func _op(p: Vector2, z := 0.0) -> Array: return [M.TAFEL.x + p.x, M.TAFEL.y + p.y * M.PLAT - z]

# ------------------------------------------------------------------ vast

static func tafel(v: Vel, o: int) -> void:
	var m := M.TAFEL + Vector2(0, o)
	for q: Array in [[-66, 44], [66, 44], [0, 50]]:                            # poten
		v.vh([[m.x + q[0] - 5, m.y + 16], [m.x + q[0] + 5, m.y + 16], [m.x + q[0] * 1.06 + 3.6, m.y + q[1] + 6], [m.x + q[0] * 1.06 - 3.6, m.y + q[1] + 6]], R.HOUT, 4)
	v.st([[m.x - 68, m.y + 40], [m.x + 68, m.y + 40]], 4.0, R.HOUT, 5)
	v.ov(m.x, m.y + 9, M.TAFELR.x, M.TAFELR.y, R.ROOD, func(x: int, _y: int) -> int: return 4 + int(x < m.x - 40) - int(posmod(x, 14) < 7))
	v.ov(m.x, m.y, M.TAFELR.x, M.TAFELR.y, R.HOUT, 2)
	for y in range(int(m.y - 33), int(m.y + 34)):
		for x in range(int(m.x - 94), int(m.x + 95)):
			var q := Vector2((x + 0.5 - m.x) / 93.0, (y + 0.5 - m.y) / 32.6)
			if q.length() > 1.0: continue
			var p := Vector2(x + 0.5 - m.x, (y + 0.5 - m.y) / M.PLAT)
			var zee := 50.0 + 7.0 * sin(p.y * 0.07 + 0.6)
			var af := Vel.tot_lijn(p, RIVIER)
			if p.x > zee + 5.0: v.zet(x, y, R.BLAUW, 3 - int((x + y * 5) % 17 < 3) * 2)
			elif p.x > zee: v.zet(x, y, R.KAFT, 1)
			elif af < 5.4: v.zet(x, y, R.BLAUW, 2 if af < 4.2 and (x * 2 + y) % 13 > 2 else 1 if af < 4.2 else 3)
			else: v.zet(x, y, R.GRAS, 2 + int(Ruis.vlek(x * 1.0, y * 2.2, 9.0, 4) > 0.6) - int(Ruis.punt(x, y, 8) < 0.05))
	for i in 420:                                                            # de baan van het spoor, en de rails
		var a := i * TAU / 420.0
		for d in range(-3, 4): v.zet(int(m.x + cos(a) * (M.SPOOR.x + d * 1.0)), int(m.y + sin(a) * (M.SPOOR.y + d * 0.62)), R.KAFT, 3 if i % 7 < 3 else 1)
	for d: float in [-1.9, 1.9]:
		for i in 560:
			var a := i * TAU / 560.0
			v.zet(int(m.x + cos(a) * (M.SPOOR.x + d)), int(m.y + sin(a) * (M.SPOOR.y + d * 0.55)), R.IJZER, 3)
	spullen(v, o)

## Alles wat op de tafel omhoog steekt, van achter naar voren. Hetzelfde tekenen we nog eens om te weten waar het treintje achter verdwijnt.
static func spullen(v: Vel, o: int) -> void:
	var y := float(o)
	# de berg met de tunnel
	v.vh([[57, 201 + y], [60, 188 + y], [67, 176 + y], [72, 163 + y], [79, 154 + y], [86, 158 + y], [92, 166 + y], [101, 165 + y], [111, 166 + y], [119, 172 + y], [121, 183 + y], [113, 190 + y], [101, 199 + y], [82, 204 + y], [66, 205 + y]], R.KAFT, func(px: int, py: int) -> int:
		var t := 3 + int(px < 76) + int(Ruis.vlek(px * 1.0, py * 1.0, 7.0, 6) > 0.62)
		return t - int(px > 84 and px < 94))
	v.vh([[67, 176 + y], [72, 163 + y], [79, 154 + y], [86, 158 + y], [90, 167 + y], [85, 165 + y], [81, 171 + y], [76, 167 + y], [72, 175 + y]], R.PAPIER, 1, {"lijn": false})
	for q: Array in [[64, 199, 6.0], [113, 183, 5.2]]:                          # de twee gaten
		v.ov(q[0], q[1] - 5 + y, q[2] + 1.4, q[2] + 2.4, R.MUUR, 3)
		v.blok(q[0] - q[2] - 1.4, q[1] - 5 + y, q[0] + q[2] + 1.4, q[1] + 2 + y, R.MUUR, 3, {"lijn": false})
		v.ov(q[0], q[1] - 5 + y, q[2] - 0.6, q[2] + 0.4, R.NOOT, 8, {"kant": false, "lijn": false})
		v.blok(q[0] - q[2] + 0.6, q[1] - 5 + y, q[0] + q[2] - 0.6, q[1] + 2 + y, R.NOOT, 8, {"kant": false, "lijn": false})
	_huisje(v, 128, 190 + y, 10, 8, R.PAPIER, R.DAKROOD)
	_klok(v, 151, 194 + y)
	_huisje(v, 173, 191 + y, 11, 16, R.BAKSTEEN, R.BLAUW)
	_huisje(v, 186, 194 + y, 10, 12, R.LILA, R.PETROL)
	_boom(v, 139, 193 + y)
	_huisje(v, 118, 205 + y, 10, 8, R.ROOM, R.DAKROOD)
	_huisje(v, 131, 203 + y, 9, 7, R.GEELV, R.DAKROOD)
	_huisje(v, 175, 205 + y, 12, 11, R.ROOM, R.GROEN)
	# de vuurtoren op zijn rots
	v.ov(215, 207 + y, 9, 3.6, R.MUUR, 4)
	v.vh([[211, 206 + y], [212.6, 184 + y], [218.4, 184 + y], [220, 206 + y]], R.PAPIER, func(px: int, py: int) -> int: return 2 + int(px < 214))
	for yy: float in [187.0, 197.0]: v.blok(212, yy + y, 219, yy + 5 + y, R.ROOD, 3, {"lijn": false})
	v.blok(211, 181 + y, 220, 184 + y, R.ROOD, 4)
	v.blok(213, 175 + y, 218, 181 + y, R.GOUD, 1)
	v.vh([[211, 175 + y], [220, 175 + y], [215.5, 169 + y]], R.ROOD, 3)
	for q: Array in [[104, 218], [110, 221], [97, 222], [160, 222], [166, 226], [146, 212], [88, 211]]: _boom(v, q[0], q[1] + y)
	# een bootje, en drie heel kleine poppetjes: een rode met een staart, een met stekels, en een met een huis op zijn rug
	v.vh([[204, 219 + y], [216, 219 + y], [213, 223 + y], [207, 223 + y]], R.ROOD, 3)
	v.vh([[210, 218 + y], [210, 208 + y], [216, 217 + y]], R.PAPIER, 1)
	for q: Array in [[134, 223, R.KOPER], [141, 225, R.KAFT], [149, 224, R.LILA]]:
		v.blok(q[0] - 2, q[1] - 6 + y, q[0] + 2, q[1] + y, q[2], 3, {"rond": 1.0})
		v.ov(q[0], q[1] - 7.5 + y, 2.4, 2.4, q[2], 2, {"bol": true})
		v.zet(q[0] + 1, int(q[1] - 8 + y), R.NOOT, 8)

static func _huisje(v: Vel, x: float, y: float, b: float, h: float, rij: Array, dak: Array) -> void:
	v.blok(x - b * 0.5, y - h, x + b * 0.5, y, rij, func(px: int, _y: int) -> int: return 2 + int(px < x - b * 0.5 + 3))
	v.vh([[x - b * 0.5 - 1.5, y - h + 0.5], [x, y - h - b * 0.62], [x + b * 0.5 + 1.5, y - h + 0.5]], dak, 3)
	v.blok(x - 1.5, y - 4, x + 1.5, y, R.NOOT, 6, {"kant": false, "lijn": false})
	for yy in range(int(y - h + 2), int(y - 5), 4): for k: float in [-3.0, 2.0]: v.zet(int(x + k), yy, R.BLAUW, 6); v.zet(int(x + k), yy + 1, R.BLAUW, 6)

static func _klok(v: Vel, x: float, y: float) -> void:
	v.blok(x - 5, y - 24, x + 5, y, R.BAKSTEEN, func(px: int, py: int) -> int: return 3 + int(px < x - 2) + int(posmod(py, 4) == 0 and (px + py / 4) % 3 == 0))
	v.blok(x - 6, y - 25, x + 6, y - 23, R.PAPIER, 2)
	v.vh([[x - 6.5, y - 25], [x, y - 37], [x + 6.5, y - 25]], R.PETROL, 3)
	v.ov(x + 0.5, y - 17.5, 3.6, 3.6, R.PAPIER, 1, {"kant": false})
	v.zet(int(x), int(y) - 18, R.NOOT, 8); v.zet(int(x), int(y) - 19, R.NOOT, 8); v.zet(int(x) + 1, int(y) - 18, R.NOOT, 8)
	v.blok(x - 2, y - 6, x + 2, y, R.NOOT, 6, {"kant": false})

static func _boom(v: Vel, x: float, y: float) -> void:
	v.blok(x - 1, y - 3, x + 1, y, R.NOOT, 4, {"kant": false})
	v.vh([[x - 4, y - 2], [x, y - 12], [x + 4, y - 2]], R.GROEN, func(px: int, _y: int) -> int: return 3 + int(px < x))

# ------------------------------------------------------------------ het treintje

static var _masker: Vel = null

## Waar je bent op het rondje, t van 0 tot 1, met steeds dezelfde snelheid. Vooraan rijdt het naar rechts.
static func _baan(t: float) -> Vector2:
	if _lengte.is_empty():
		var som := 0.0
		_lengte.append(0.0)
		for i in 720:
			som += (_rond((i + 1) / 720.0) - _rond(i / 720.0)).length()
			_lengte.append(som)
	var doel := fposmod(t, 1.0) * _lengte[720]
	var i := _lengte.bsearch(doel)
	return _rond(i / 720.0)
static var _lengte := PackedFloat32Array()
static func _rond(u: float) -> Vector2: return Vector2(cos(-u * TAU) * M.SPOOR.x, sin(-u * TAU) * M.SPOOR.y / M.PLAT)

static func _doos(v: Vel, c: Vector2, h: float, l: float, w: float, z0: float, z1: float, rij: Array, toon: int) -> void:
	var u := Vector2.from_angle(h)
	var n := u.orthogonal()
	var k := [c + u * l * 0.5 + n * w * 0.5, c + u * l * 0.5 - n * w * 0.5, c - u * l * 0.5 - n * w * 0.5, c - u * l * 0.5 + n * w * 0.5]
	for i in 4:
		var a: Vector2 = k[i]
		var b: Vector2 = k[(i + 1) % 4]
		var kant := ((a + b) * 0.5 - c).normalized()
		if kant.y < 0.04: continue
		v.vh([_op(a, z0), _op(b, z0), _op(b, z1), _op(a, z1)], rij, toon + (0 if kant.x > 0.35 else 1 if kant.x > -0.45 else 2), {"kant": false, "lijn": false})
	v.vh(k.map(func(q: Vector2) -> Array: return _op(q, z1)), rij, toon - 1, {"kant": false, "lijn": false})

static func _wielen(v: Vel, c: Vector2, h: float, l: float, w: float) -> void:
	var u := Vector2.from_angle(h)
	var n := u.orthogonal() * (1.0 if u.orthogonal().y > 0.0 else -1.0)
	for k: float in [-1.0, 1.0]:
		var q := _op(c + u * k * l * 0.30 + n * (w * 0.5 + 0.3), 1.6)
		v.ov(q[0], q[1], 2.0 * maxf(0.55, absf(u.x)), 2.0, R.NOOT, 6, {"kant": false, "lijn": false})

## Een wagon (nr 1 tot 3) of de locomotief (nr 0).
static func _wagen(v: Vel, nr: int, c: Vector2, h: float) -> void:
	var u := Vector2.from_angle(h)
	if nr == 0:
		_doos(v, c, h, 15.0, 8.0, 1.0, 3.6, R.ROOD, 4)
		_wielen(v, c, h, 15.0, 8.0)
		var voor := func() -> void:
			_doos(v, c + u * 2.6, h, 9.0, 6.0, 3.6, 9.0, R.GROEN, 3)
			var s := _op(c + u * 5.0, 9.0)
			v.blok(s[0] - 1.5, s[1] - 5.0, s[0] + 1.5, s[1] + 1.0, R.NOOT, 5, {"lijn": false})
			v.blok(s[0] - 2.5, s[1] - 6.0, s[0] + 2.5, s[1] - 4.0, R.GOUD, 3, {"lijn": false})
		var hut := func() -> void:
			_doos(v, c - u * 4.6, h, 6.0, 8.0, 3.6, 12.0, R.ROOD, 3)
			_doos(v, c - u * 4.6, h, 7.6, 9.6, 12.0, 13.4, R.GEELV, 2)
		if u.y > 0.0: hut.call(); voor.call()
		else: voor.call(); hut.call()
		return
	_doos(v, c, h, 12.0, 8.0, 1.0, 3.0, R.NOOT, 5)
	_wielen(v, c, h, 12.0, 8.0)
	_doos(v, c, h, 12.0, 8.0, 3.0, 8.0, [R.GEELV, R.BLAUW, R.ROOD][nr - 1], 3)
	var b := _op(c, 8.0)
	match nr:
		1: for k: float in [-2.6, 0.0, 2.6]: v.ov(b[0] + k, b[1] - 1.4, 2.2, 2.0, R.HOUT, 3, {"lijn": false})
		2: v.ov(b[0], b[1] - 2.0, 4.0, 3.6, R.PAPIER, 1, {"bol": true, "lijn": false})
		3: v.vh([[b[0] - 4, b[1]], [b[0], b[1] - 7], [b[0] + 4, b[1]]], R.GROEN, 3, {"lijn": false})

static func trein(p := {}) -> Art.Plaat:
	if _masker == null:
		_masker = Vel.new(270, 360)
		spullen(_masker, 0)
	var t: float = int(p.get("beeld", 0)) / float(BEELDEN)
	var lang := 330.0
	var achter := Vel.new(270, 360)
	var voor := Vel.new(270, 360)
	var wie := []
	for i in 4:
		var s := t - i * 16.5 / lang - (0.006 if i else 0.0)
		wie.append([i, _baan(s), (_baan(s + 0.012) - _baan(s - 0.012)).angle()])
	wie.sort_custom(func(a: Array, b: Array) -> bool: return a[1].y < b[1].y)
	for q: Array in wie: _wagen(achter if q[1].y < 0.0 else voor, q[0], q[1], q[2])
	for i in 3:                                                              # rookwolkjes
		var r := _baan(t + 0.014 - (i + 0.4 + fposmod(t * BEELDEN * 0.5, 1.0)) * 0.014)
		var b := _op(r, 19.0 + i * 3.4)
		(achter if r.y < 0.0 else voor).ov(b[0], b[1], 1.6 + i * 0.7, 1.4 + i * 0.6, R.PAPIER, 1, {"kant": false, "lijn": false})
	achter.omlijn()
	voor.omlijn()
	for y in range(140, 260): for x in range(40, 250): if _masker.vol(x, y): achter.wis(x, y)
	achter.plak(voor, 0, 0, 0)
	return achter.plaat(M.TREIN, Kamer.licht)
