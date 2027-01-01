# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles van krantenpapier: de torens, de lijntjes waar ze aan drogen, het nest in de hoek, en de losse vellen die naar binnen waaien. Nergens staat tekst op, alleen streepjes.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruimte := preload("ruimte.gd")
const Ruis := preload("res://kern/ruis.gd")

## Een toren van `n` kranten, `b` breed, met de voet op rij `voet` en het midden op `x`. leun = zoveel hangt de top opzij; zaad; oud = vergeeld.
static func toren(v: Vel, x: int, voet: int, b: int, n: int, leun := 0.0, zaad := 1, oud := 0.3) -> void:
	var xx := 0
	for i in n:
		var y := voet - i * 2
		var t := float(i) / maxi(1, n)
		xx = x - b / 2 + roundi(leun * t * t) + Ruis.heel(i, 1, zaad) % 4 - 2
		var bb := b - Ruis.heel(i, 2, zaad) % 3
		var rij: Array = R.OUD if Ruis.punt(i / 5, 3, zaad) < oud else R.KRANT
		for d in bb:
			var kant := 1 if d < 3 else (-1 if d > bb - 4 else 0)            # links in de schaduw, rechts in het licht
			v.zet(xx + d, y - 2, rij, 1 + kant + int(i % 3 == 0))
			v.zet(xx + d, y - 1, rij, 3 + kant + int(Ruis.punt(d / 7, i, zaad) < 0.25))
		if i % 15 == 11:                                                    # om de zoveel een touwtje
			for d in bb: v.zet(xx + d, y - 1, R.TOUW, 4)
	# de bovenste krant zie je van schuin boven
	var y1 := voet - n * 2
	var hoog := clampi(roundi((y1 - Ruimte.OOG.y) * 0.05) + 2, -4, 9)
	if hoog > 1:
		v.vh([[xx + 3, y1 - hoog], [xx + b - 3, y1 - hoog], [xx + b, y1 + 1], [xx, y1 + 1]], R.KRANT, 0, {"lijn": false})
		for d in range(5, b - 6): v.zet(xx + d, y1 - hoog + 2, R.KRANT, 6)
		if hoog > 4: for d in range(4, b - 5): if d % 11 < 8: v.zet(xx + d, y1 - hoog + 4, R.KRANT, 4)

static func torens(wiebel := 0) -> Vel:
	var v := Vel.new()
	var w := float(wiebel)
	toren(v, 74, 205, 22, 20, 2.0, 11, 0.5)
	toren(v, 50, 207, 24, 41, -3.0 + w, 12, 0.4)
	toren(v, 200, 205, 22, 31, 3.0 - w, 13, 0.5)
	toren(v, 224, 208, 25, 46, -4.0 - w, 14, 0.3)
	v.omlijn()
	toren(v, 6, 226, 32, 56, 4.0 + w, 15, 0.4)
	toren(v, 36, 236, 34, 47, -5.0 + w * 2.0, 16, 0.2)
	toren(v, 66, 234, 30, 13, 0.0, 17, 0.3)
	toren(v, 264, 226, 32, 62, -3.0, 18, 0.4)
	toren(v, 242, 236, 34, 38, 5.0 - w * 2.0, 19, 0.2)
	toren(v, 208, 232, 28, 11, 0.0, 20, 0.5)
	v.omlijn()
	return v

## Vooraan in de hoeken: nog twee torens, dichterbij en dus groter. Die vallen over de dieren heen.
static func voor() -> Vel:
	var v := Vel.new(270, 420)
	toren(v, 0, 372, 46, 37, -4.0, 21, 0.3)
	toren(v, 264, 376, 52, 26, 4.0, 22, 0.25)
	v.omlijn()
	return v

# ------------------------------------------------------------------ de lijntjes

## Een lijn van (x0, y0) naar (x1, y1) met een bocht, en `n` vellen eraan; beeld 0 tot 3: ze wiegen.
const LIJNEN := [[124.0, 20.0, 2.0, 108.0, 9.0, 4, 20, 25, 1], [146.0, 20.0, 268.0, 104.0, 9.0, 4, 20, 25, 2], [66.0, -34.0, -16.0, 34.0, 6.0, 2, 29, 36, 3], [206.0, -38.0, 288.0, 30.0, 6.0, 2, 29, 36, 4]]

static func lijntjes(beeld: int) -> Vel:
	var o := 120                                                            # er hangt ook iets boven het beeld
	var v := Vel.new(270, 360 + o)
	for l: Array in LIJNEN:
		var a := Vector2(l[0], l[1])
		var b := Vector2(l[2], l[3])
		var pt := func(t: float) -> Vector2: return a.lerp(b, t) + Vector2(0, sin(PI * t) * l[4])
		var punten := []
		for i in 21:
			var q: Vector2 = pt.call(i / 20.0)
			punten.append([q.x, q.y + o])
		v.st(punten, 1.6, R.TOUW, 3, {"kant": false, "lijn": false})
		for i: int in l[5]:
			var t: float = (i + 0.62) / l[5] * 0.94 + (Ruis.punt(i, 1, l[8]) - 0.5) * 0.05
			var q: Vector2 = pt.call(t)
			var wieg := sin(beeld * TAU / 4.0 + i * 1.3 + l[8]) * 1.6
			_vel_aan_lijn(v, q + Vector2(0, o), l[6] - Ruis.heel(i, 5, l[8]) % 4, l[7] - Ruis.heel(i, 6, l[8]) % 5, wieg, i + l[8] * 7, signf(b.x - a.x) * (b.y - a.y) / absf(b.x - a.x) * 0.30)
	return v

static func _vel_aan_lijn(v: Vel, q: Vector2, b: int, h: int, wieg: float, zaad: int, helling: float) -> void:
	var l := q.x - b / 2.0
	var soort := zaad % 3
	for laag in 2:                                                          # eerst een rand, dan het papier
		for y in range(-1, h + 2):
			for x in range(-1, b + 2):
				var binnen := x >= 0 and x < b and y >= 0 and y < h
				if binnen != (laag == 1): continue
				if laag == 0 and (x in [-1, b + 1] and y in [-1, h + 1]): continue
				var px := roundi(l + x + wieg * y / h)
				var py := roundi(q.y + y + (x - b / 2.0) * helling)
				if laag == 0:
					if y > 0 and not v.vol(px, py): v.zet(px, py, R.KRANT, 7)
					continue
				var toon := 1
				if x < 2: toon = 3
				elif x > b - 3: toon = 0
				if y < 2: toon = 2
				if y in [4, 5] and x > 2 and x < b - 3: toon = 6
				elif y == 7 and x > 2 and x < b - 3: toon = 4
				elif soort == 0 and y > 9 and y < 17 and x > 2 and x < b / 2: toon = 5 if Vector2(x - 6, (y - 16) * 1.2).length() > 4.0 else 7
				elif y > 9 and y % 3 == 0 and x > 2 and x < b - 3 and x != b / 2: toon = 4
				v.zet(px, py, R.KRANT, toon)
	for s: int in [3, b - 4]:                                               # knijpers
		var px := roundi(l + s)
		var py := roundi(q.y + (s - b / 2.0) * helling)
		for d in 5: for e in 2: v.zet(px + e, py - 2 + d, R.ROOD if zaad % 4 == 0 else R.TOUW, 2 if d < 2 else 3 + e)

# ------------------------------------------------------------------ het nest

## Een nest van repen krant, met een kuil erin. 0 rust, 1 er beweegt iets, 2 een veertje vliegt op.
static func nest(beeld: int) -> Vel:
	var v := Vel.new()
	var m := Vector2(214, 262)
	v.ov(m.x, m.y + 8, 41.0, 15.0, R.KRANT, 5)
	v._vorm(Rect2(m.x - 35, m.y - 14, 70, 26), func(q: Vector2) -> bool: return Vector2((q.x - m.x) / 34.0, (q.y - m.y + 2.0) / 11.5).length() < 1.0, R.KRANT, func(x: int, y: int) -> int:
		var d := Vector2((x - m.x) / 34.0, (y - m.y + 2.0) / 11.5)          # de kuil: achterin en opzij in de schaduw, met een bed van snippers
		var t := 3 - int(d.y > -0.25) - int(d.y > 0.35 and d.length() < 0.85) + int(d.length() > 0.86) + int(d.y < -0.6) * 2
		return t + [0, 0, -1, 1, 0][Ruis.heel((x + y * 2) / 5, (y * 2 - x / 3) / 3, 4) % 5], {"kant": false, "lijn": false})
	for i in 16:                                                            # en een paar losse repen erin
		var q := m + Vector2((Ruis.punt(i, 1, 9) - 0.5) * 50.0, (Ruis.punt(i, 2, 9) - 0.5) * 13.0)
		var d := Vector2.from_angle(Ruis.punt(i, 3, 9) * 3.0) * (3.0 + Ruis.punt(i, 4, 9) * 3.0)
		v.st([[q.x - d.x, q.y - d.y * 0.45], [q.x + d.x, q.y + d.y * 0.45]], 2.2, R.OUD if i % 4 == 0 else R.KRANT, i % 2, {"lijn": false})
	for ring in 3:                                                          # repen: achter, opzij en voor langs de rand
		var n: int = [26, 44, 52][ring]
		for i in n:
			var a := TAU * (i + Ruis.punt(i, ring, 5)) / n
			if ring == 0 and sin(a) > -0.1: continue
			var r := Vector2(36.0 + Ruis.punt(i, 7, ring) * 6.0, 12.0 + Ruis.punt(i, 8, ring) * 4.0)
			var q := m + Vector2(cos(a) * r.x, sin(a) * r.y + (6.0 if sin(a) > 0.0 else 0.0) + (Ruis.punt(i, 9, ring) - 0.5) * (14.0 if sin(a) > 0.1 else 5.0))
			var richt := a + PI / 2.0 + (Ruis.punt(i, 10, ring) - 0.5) * 1.5
			var lang := 6.0 + Ruis.punt(i, 11, ring) * 8.0
			var d := Vector2(cos(richt), sin(richt) * 0.6) * lang * 0.5
			var rij: Array = R.OUD if Ruis.punt(i, 12, ring) < 0.30 else R.KRANT
			v.st([[q.x - d.x, q.y - d.y], [q.x, q.y + 1.5], [q.x + d.x, q.y + d.y]], 3.2, rij, 1 + Ruis.heel(i, 13, ring) % 3 + int(sin(a) < 0.0))
			if i % 4 == 0: v.st([[q.x - d.x * 0.5, q.y - d.y * 0.5 + 0.5], [q.x + d.x * 0.5, q.y + d.y * 0.5 + 0.5]], 1.0, R.KRANT, 6, {"kant": false, "lijn": false})
	if beeld: 
		v.ov(m.x - 4, m.y - 4, 13.0, 6.0, R.KRANT, 3)
		v.st([[m.x - 14, m.y - 5], [m.x - 4, m.y - 9], [m.x + 7, m.y - 5]], 2.6, R.KRANT, 1)
	# een veertje, en zijn leesbril op de rand
	var vx: float = m.x + [18.0, 18.0, 24.0][beeld]
	var vy: float = m.y + [-9.0, -11.0, -34.0][beeld]
	v.vh([[vx, vy + 4], [vx + 3, vy - 5], [vx + 10, vy - 11], [vx + 9, vy - 3], [vx + 4, vy + 4]], R.ROOD, 2)
	v.st([[vx, vy + 5], [vx + 8, vy - 8]], 1.0, R.MESSING, 1, {"kant": false, "lijn": false})
	for dx: float in [-22.0, -12.0]:
		v._vorm(Rect2(m.x + dx - 5, m.y + 8, 10, 10), func(q: Vector2) -> bool:
			var d := (q - Vector2(m.x + dx, m.y + 13)).length()
			return d < 4.6 and d > 3.0, R.MESSING, 2, {})
	v.st([[m.x - 17.6, m.y + 12], [m.x - 16.4, m.y + 12]], 1.4, R.MESSING, 2, {"lijn": false})
	v.omlijn()
	return v

## Een hoedje van krant op een toren. 0 gewoon, 1 het tilt op, 2 een muis eronder, 3 ze knippert, 4 op haar kop zit een muisje met een eigen hoedje, 5 die knippert.
static func hoedje(beeld: int) -> Vel:
	var v := Vel.new()
	var x := 207.0
	if beeld: _muis(v, x, 204.0, 1.0, beeld > 1, beeld == 3)
	if beeld >= 4:
		_muis(v, x + 1, 191.0, 0.66, true, beeld == 5)
		_hoed(v, x + 1, 186.0, 0.58)
	else: _hoed(v, x, 206.0 - [0.0, 4.0, 10.0, 10.0][beeld], 1.0)
	v.omlijn()
	return v

static func _muis(v: Vel, x: float, y: float, m: float, oren: bool, dicht: bool) -> void:
	var g: Array = R.WIT
	if oren:
		for s: int in [-1, 1]:
			v.ov(x + s * 8 * m, y - 5 * m, 3.6 * m + 0.3, 3.6 * m + 0.3, g, 4)
			v.ov(x + s * 8 * m, y - 4.5 * m, 2.0 * m, 2.0 * m, R.ROOD, 1, {"lijn": false})
	v.ov(x, y, 8.0 * m, 6.5 * m, g, 3, {"bol": true})
	for s: int in [-1, 1]:
		var ox := int(x + s * 3 * m) - int(m > 0.8)
		if dicht: for d in (3 if m > 0.8 else 2): v.zet(ox + d, int(y) - 1, R.INKT, 8)
		else: for d in (2 if m > 0.8 else 1): for e in (3 if m > 0.8 else 2): v.zet(ox + d, int(y) - 2 + e, R.INKT, 9)
	if oren: v.ov(x, y + 3 * m, 1.4 * m + 0.2, 1.1 * m + 0.2, R.ROOD, 3, {"lijn": false})

static func _hoed(v: Vel, x: float, y: float, m: float) -> void:
	v.vh([[x - 15 * m, y], [x + 15 * m, y], [x + 11 * m, y - 5 * m], [x, y - 17 * m], [x - 11 * m, y - 5 * m]], R.KRANT, func(px: int, py: int) -> int: return 1 + int(px < x) + int(py % 3 == 0 and (px + py) % 9 < 6) * 2)
	v.vh([[x - 16 * m, y + 1], [x + 16 * m, y + 1], [x + 14 * m, y - 5 * m], [x - 14 * m, y - 5 * m]], R.KRANT, func(px: int, py: int) -> int: return 1 + int(py == int(y) - 2 and px % 8 < 6) * 3)

# ------------------------------------------------------------------ wat naar binnen waait

## Vellen die van het raam naar ons toe waaien; `k` 0 tot 3 is een rondje. Ze worden groter en draaien.
static func bladen(v: Vel, k: int, o: int) -> void:
	for i in 11:
		var t := fposmod(k / 4.0 + i * 0.283, 1.0)
		var doel := Vector2([-20, 292, 40, 236, 96, 196, 8, 262, 140, 70, 176][i], [150, 130, 250, 244, 300, 196, 210, 70, 262, 60, 318][i])
		var q := Ruimte.RAAM.lerp(doel, t * t * 0.45 + t * 0.55) + Vector2(sin(t * 7.0 + i) * 9.0, -sin(t * PI) * 24.0 + cos(t * 9.0 + i * 2.0) * 5.0)
		var maat := 3.0 + t * 15.0
		var hoek := i * 1.1 + t * 5.0
		var plat := 0.45 + 0.5 * absf(sin(t * 6.0 + i))
		var u := Vector2(cos(hoek), sin(hoek)) * maat * 0.62
		var w := Vector2(-sin(hoek), cos(hoek)) * maat * plat
		var p := []
		for s: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: p.append([q.x + u.x * s[0] + w.x * s[1], q.y + o + u.y * s[0] + w.y * s[1]])
		v.vh(p, R.KRANT, 0 if i % 3 else 1)
		if maat > 7.0:
			for r in 4:
				var b := q + w * (-0.6 + r * 0.38)
				v.st([[b.x - u.x * 0.66, b.y + o - u.y * 0.66], [b.x + u.x * (0.66 - 0.2 * (r % 2)), b.y + o + u.y * (0.66 - 0.2 * (r % 2))]], 1.3 if r else 2.2, R.KRANT, 4 if r else 5, {"kant": false, "lijn": false, "op": true})
