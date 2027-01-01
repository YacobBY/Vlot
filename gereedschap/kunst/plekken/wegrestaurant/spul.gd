# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is in het wegrestaurant: de toog en de krukken, de taart onder de stolp, de koffie, de jukebox waar iemand in zit te spelen, de ventilator, het lege bord, de hoed en de bel.
const Doek := preload("res://plekken/nachttrein/doek.gd")
const R := preload("res://plekken/nachttrein/rijen.gd")
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _op(a: float) -> Callable: return func(_x: int, _y: int) -> float: return a
const VLAK := {"kant": 0.0, "lijn": 0.0}

# ------------------------------------------------------------------ de toog

static func toog() -> Art.Plaat:
	var d := Doek.new(30, 130, 180, 110)
	var a := float(M.TOOG[0])
	var b := float(M.TOOG[1])
	# het blad, van roomwit steen, met een rand van chroom
	d.vh([[a + 5, 161], [b - 5, 161], [b + 2, M.BLAD], [a - 2, M.BLAD]], R.PAPIER, func(x: int, y: int) -> float: return 1.0 + (0.9 if Ruis.punt(x / 2, y, 6) < 0.10 else 0.0), {})
	d.blok(a - 2, M.BLAD, b + 2, M.BLAD + 7, R.CHROOM, func(_x: int, y: int) -> float: return [0.4, 1.4, 3.2, 1.0, 1.8, 3.4, 4.4][clampi(y - M.BLAD, 0, 6)], {"kant": 0.0})
	# de voorkant: gewatteerd, met stroken chroom
	d.blok(a, M.BLAD + 7, b, 226, R.PETROL, func(x: int, y: int) -> float:
		var p := posmod(x + y, 10)
		var q := posmod(x - y, 10)
		return 2.9 + (1.3 if p == 0 or q == 0 else 0.0) - (0.8 if p in [1, 2] and q in [8, 9] else 0.0) + (1.2 if y < M.BLAD + 10 else 0.0) + (y - 200) * 0.012, {})
	for i in 5:
		var x := int(a) + i * 39 + 1
		d.blok(x, M.BLAD + 7, x + 4, 226, R.CHROOM, func(xx: int, _y: int) -> float: return [3.0, 0.6, 1.6, 3.8][clampi(xx - x, 0, 3)], {"kant": 0.0, "lijn": 1.2})
	d.blok(a + 2, 226, b - 2, M.TOOGVOET, R.PETROL, 6.4, {"kant": 0.4})
	d.st([[a - 1, 223], [b + 1, 223]], 3.0, R.GOUD, 2.4, {})
	# wat er altijd op staat: twee flesjes, een suikerpot, een krant, en de kassa
	for q: Array in [[50, R.WIJN], [58, R.OKER]]:
		d.blok(q[0] - 3, 152, q[0] + 3, 167, q[1], 2.4, {"rond": 2.0})
		d.vh([[q[0] - 2, 152], [q[0] + 2, 152], [q[0] + 0.8, 146], [q[0] - 0.8, 146]], q[1], 1.8, {})
		d.blok(q[0] - 2, 157, q[0] + 2, 162, R.PAPIER, 1.2, VLAK)
	d.blok(108, 153, 115, 167, R.PAPIER, func(_x: int, y: int) -> float: return 0.4 if y > 157 else 2.0, {"rond": 2.0})
	d.blok(108, 150, 115, 155, R.CHROOM, 1.8, {"rond": 2.0})
	d.vh([[143, 162], [163, 162], [167, 168], [141, 168]], R.PAPIER, 1.2, {})
	for i in 3: for x in range(145 - i, 153 - i / 2): d.zet(x, 163 + i * 2, R.PAPIER, 4.6)
	d.vak(156, 163, 163, 167, R.PAPIER, 3.6)
	d.blok(178, 156, 199, 168, R.WIJN, 2.8, {"rond": 1.0})
	d.vh([[179, 156], [198, 156], [196, 147], [181, 147]], R.WIJN, 2.2, {})
	d.blok(183, 139, 195, 147, R.CHROOM, 2.0, {"rond": 2.0})
	d.blok(185, 141, 193, 145, R.PETROL, 5.0, VLAK)
	for j in 2: for i in 4: d.blok(182 + i * 4, 149 + j * 3, 184 + i * 4, 151 + j * 3, R.PAPIER, 0.8, VLAK)
	d.vak(180, 161, 197, 162, R.WIJN, 5.0)
	d.blok(186, 163, 191, 165, R.CHROOM, 1.4, VLAK)
	return d.plaat(Zaal.stil)

## Een kruk. k 0 tot 2: de zitting draait rond.
static func kruk(nr: int, k := 0) -> Art.Plaat:
	var x := float(M.KRUKKEN[nr])
	var d := Doek.new(int(x) - 18, 192, 36, 62)
	d.ov(x, 245, 10.5, 3.6, R.CHROOM, 3.0, {})
	d.ov(x, 243.4, 7.0, 2.2, R.CHROOM, 1.4, {"lijn": 0.0})
	d.blok(x - 2, 211, x + 2, 244, R.CHROOM, func(xx: int, _y: int) -> float: return [3.4, 0.8, 1.8, 4.0][clampi(xx - int(x) + 2, 0, 3)], {"kant": 0.0})
	d.blok(x - 5, 211, x + 5, 214, R.CHROOM, 2.6, {"rond": 1.0})
	# de zitting: een dikke schijf
	d.vorm(Rect2(x - 14, 202, 28, 12), func(q: Vector2) -> bool: return q.y > 205.0 and Vector2((q.x - x) / 13.5, (q.y - 207.0) / 4.8).length() < 1.0 or absf(q.x - x) < 13.5 and q.y > 204 and q.y < 208, R.WIJN, func(xx: int, _y: int) -> float: return 3.0 + absf(xx + 0.5 - x - 4.0) * 0.07, {})
	for xx in range(int(x) - 13, int(x) + 13):
		var onder := 207.0 + 4.6 * sqrt(maxf(0.0, 1.0 - pow((xx + 0.5 - x) / 13.5, 2.0)))
		d.zet(xx, int(onder), R.CHROOM, 1.4 + absf(xx - x - 4.0) * 0.12)
	d.ov(x, 204, 13.0, 4.4, R.WIJN, func(xx: int, y: int) -> float:
		var a := fposmod(atan2((y + 0.5 - 204.0) * 3.0, xx + 0.5 - x) / TAU * 8.0 + k * 0.67, 1.0)
		return 1.5 + (0.9 if a < 0.16 else 0.0), {})
	d.ov(x, 204, 2.0, 0.9, R.WIJN, 3.4, VLAK)
	return d.plaat(Zaal.stil)

# ------------------------------------------------------------------ op de toog

## De taart onder zijn stolp. stand "heel", "half", "kruimels"; op = zoveel pixels is de stolp opgetild.
static func stolp(stand: String, op := 0) -> Art.Plaat:
	var m := Vector2(M.STOLP)
	var d := Doek.new(int(m.x) - 30, 104, 60, 68)
	d.ov(m.x, m.y - 1, 8.5, 2.2, R.CHROOM, 2.6, {})
	d.blok(m.x - 2, m.y - 8, m.x + 2, m.y - 2, R.CHROOM, 2.0, {})
	d.ov(m.x, m.y - 9, 20.0, 3.8, R.PAPIER, 2.0, {})
	d.ov(m.x, m.y - 9.8, 18.0, 2.6, R.PAPIER, 0.8, {"lijn": 0.0})
	var y0 := m.y - 10.0
	if stand == "kruimels":
		for q: Array in [[-9, 0], [-5, 1], [-2, -1], [3, 1], [6, 0], [10, -1], [0, 1], [8, 1]]: d.blok(m.x + q[0], y0 + q[1] - 1, m.x + q[0] + 2, y0 + q[1] + 1, R.LEER, 2.6 + (q[0] + 20) % 3 * 0.7, {"kant": 0.0, "lijn": 0.6})
		d.ov(m.x - 11, y0 - 1.5, 2.2, 2.0, R.WIJN, 2.4, {})
	else:
		var links := m.x - 13.0 if stand == "heel" else m.x - 1.0
		var vorm := func(q: Vector2) -> bool: return q.x > links and absf(q.x - m.x) < 13.0 and q.y > y0 - 17 and q.y < y0 + 1.4 * sqrt(maxf(0.0, 1.0 - pow((q.x - m.x) / 13.0, 2.0)))
		d.vorm(Rect2(m.x - 14, y0 - 18, 28, 21), vorm, R.LEER, func(x: int, y: int) -> float: return (3.4 if int(y0 - y) not in [5, 6] else 3.4) + absf(x - m.x - 4) * 0.06, {})
		for y in range(int(y0) - 7, int(y0) - 4): for x in range(int(links), int(m.x) + 13): if vorm.call(Vector2(x + 0.5, y + 0.5)): d.zet(x, y, R.PAPIER, 0.8)
		# roze glazuur dat eraf druipt
		for x in range(int(links), int(m.x) + 13):
			if not vorm.call(Vector2(x + 0.5, y0 - 10)): continue
			var tot := y0 - 11.0 + 2.6 * sin(x * 0.95) + 1.4 * sin(x * 0.43)
			for y in range(int(y0) - 17, int(tot)): d.zet(x, y, R.ROZE, 1.2 + (0.9 if y > tot - 2.0 else 0.0) + absf(x - m.x - 5) * 0.05)
		if stand == "half": for y in range(int(y0) - 16, int(y0)): d.zet(int(m.x) - 1, y, R.PAPIER if (int(y0) - y) in [5, 6, 7] else R.LEER, 1.6)
		for q: Array in ([[-8, -18], [0, -19], [8, -18]] if stand == "heel" else [[3, -18.5], [9, -18]]):
			d.ov(m.x + q[0], y0 + q[1], 2.4, 2.4, R.WIJN, 2.2, {"bol": true})
			d.zet(int(m.x + q[0]) + 1, int(y0 + q[1]) - 4, R.GROEN, 3.0)
	# de stolp van glas: bijna niets, met een rand en een glans
	var c := Vector2(m.x, y0 - op)
	for y in range(104, int(c.y) + 2):
		for x in range(int(m.x) - 21, int(m.x) + 21):
			var q := Vector2((x + 0.5 - c.x) / 18.0, (y + 0.5 - c.y) / 31.0)
			var l := q.length()
			if y > c.y or l > 1.0: continue
			var rand := (1.0 - l) * 18.0
			if rand < 1.3: d.zet(x, y, R.CHROOM, 1.2 if q.x > -0.2 else 2.6)
			elif q.x > 0.42 and q.x < 0.62 and q.y > -0.72 and q.y < -0.10 or q.x < -0.62 and q.x > -0.72 and q.y > -0.5:
				if d.vol(x, y): d.tint(x, y, -1.3)
				else: d.kleur(x, y, Color(1, 1, 1, 0.72))
			elif not d.vol(x, y): d.kleur(x, y, Color(0.93, 0.98, 1.0, 0.20))
	d.ov(c.x, c.y - 33, 3.0, 2.8, R.CHROOM, 1.4, {"bol": true})
	return d.plaat(_op(0.5))

## Een kop koffie die nog dampt, al is er niemand.
static func koffie(k: int) -> Art.Plaat:
	var m := Vector2(M.KOFFIE)
	var d := Doek.new(int(m.x) - 16, 124, 34, 48)
	d.ov(m.x, m.y - 2, 11, 2.8, R.PAPIER, 1.8, {})
	d.slinger([[m.x + 6, m.y - 11], [m.x + 11, m.y - 11], [m.x + 11, m.y - 6], [m.x + 5, m.y - 5]], 2.2, R.PAPIER, 1.6, {})
	d.vorm(Rect2(m.x - 8, m.y - 14, 16, 13), func(q: Vector2) -> bool: return q.y > m.y - 13 and q.y < m.y - 2 and absf(q.x - m.x) < 7.4 - maxf(0.0, q.y - m.y + 7.0) * 0.55, R.PAPIER, func(x: int, _y: int) -> float: return 1.2 - (x - m.x) * 0.09, {})
	d.vak(int(m.x) - 7, int(m.y) - 9, int(m.x) + 7, int(m.y) - 8, R.WIJN, 2.4)
	d.ov(m.x, m.y - 13, 7.2, 1.9, R.PAPIER, 1.0, {})
	d.ov(m.x, m.y - 12.8, 5.6, 1.2, R.LEER, 5.6, VLAK)
	for s: float in [-2.6, 2.6]:
		for i in 17:
			var y := m.y - 17.0 - i
			var xx := m.x + s + (1.2 + i * 0.10) * sin(i * 0.55 + (PI if k == 1 else 0.0) + s)
			if (i + k * 2 + int(s)) % 6 == 5: continue
			for j in (2 if i > 3 and i < 11 else 1): d.kleur(int(xx) + j, int(y), Color(1.0, 0.99, 0.96, 0.78 if i < 7 else (0.52 if i < 12 else 0.28)))
	return d.plaat(_op(0.3))

## De hoed die iemand op de laatste kruk heeft laten liggen.
static func hoed() -> Art.Plaat:
	var x := float(M.KRUKKEN[3])
	var d := Doek.new(int(x) - 18, 182, 36, 28)
	d.ov(x, 202, 14.5, 3.6, R.LEER, 3.4, {})
	d.ov(x, 200.8, 12.5, 2.4, R.LEER, 2.2, {"lijn": 0.0})
	d.vorm(Rect2(x - 9, 189, 18, 14), func(q: Vector2) -> bool: return absf(q.x - x) < 8.4 - maxf(0.0, 195.0 - q.y) * 0.35 and q.y > 190.0 + 1.6 * cos((q.x - x) * 0.5) and q.y < 201.0, R.LEER, func(xx: int, _y: int) -> float: return 2.4 - (xx - x) * 0.08, {})
	d.vak(int(x) - 8, 197, int(x) + 8, 200, R.PETROL, 3.0)
	d.st([[x + 6, 197], [x + 9, 189]], 1.6, R.WIJN, 2.2, {})
	return d.plaat(_op(0.5))

# ------------------------------------------------------------------ de jukebox

const KRAAL := [Color("#FFF0B0"), Color("#FFC46A"), Color("#FF9D8F"), Color("#F6A8D0"), Color("#9FDCD2"), Color("#C9F0B4")]

## De jukebox. Er ligt geen plaat in: achter het ruitje staat een kikker op een klein toneel, en die speelt alles zelf op zijn trompet. k 0 tot 3: hij wiegt, en de gekleurde buizen lopen rond.
static func jukebox(k: int) -> Art.Plaat:
	var m := Vector2(M.JUKEBOX)
	var d := Doek.new(184, 96, 86, 144)
	var top := m.y - 108.0
	var om := func(krimp: float) -> Callable: return func(q: Vector2) -> bool: return Doek.in_blok(q, m.x - 27 + krimp, top + krimp, m.x + 27 - krimp, m.y + 60, 27.0 - krimp) and q.y < m.y
	d.vorm(Rect2(m.x - 27, top, 54, 108), om.call(0.0), R.HOUT, func(x: int, y: int) -> float: return 2.5 + (0.5 if Ruis.punt(x, y / 7, 5) < 0.2 else 0.0), {})
	# de buizen met licht, in een boog
	d.vorm(Rect2(m.x - 24, top + 3, 48, 90), func(q: Vector2) -> bool: return om.call(3.0).call(q) and not om.call(9.0).call(q) and q.y < m.y - 18, R.CHROOM, 4.0, {"kant": 0.0})
	for y in range(int(top), int(m.y) - 20):
		for x in range(int(m.x) - 27, int(m.x) + 28):
			var q := Vector2(x + 0.5, y + 0.5)
			if not om.call(4.2).call(q) or om.call(7.8).call(q): continue
			var langs := (q.y - top) * (1.0 if q.x < m.x else -1.0) + (q.x - m.x) * 0.9 + 200.0
			var nr := posmod(floori(langs / 13.0) + k, 6)
			var dik: bool = om.call(5.0).call(q) and not om.call(6.8).call(q)
			if posmod(floori(langs), 13) == 0: d.zet(x, y, R.CHROOM, 2.0)
			else: d.kleur(x, y, KRAAL[nr] if not dik else KRAAL[nr].lerp(Color.WHITE, 0.45))
	# het ruitje: een toneeltje met een rood gordijn
	d.vorm(Rect2(m.x - 17, top + 10, 34, 46), func(q: Vector2) -> bool: return om.call(10.5).call(q) and q.y < top + 55, R.CHROOM, 2.0, {})
	var ruit := func(q: Vector2) -> bool: return om.call(12.0).call(q) and q.y < top + 53
	for y in range(int(top) + 10, int(top) + 54):
		for x in range(int(m.x) - 17, int(m.x) + 18):
			if not ruit.call(Vector2(x + 0.5, y + 0.5)): continue
			var af := Vector2((x - m.x) / 15.0, (y - top - 36.0) / 20.0).length()
			d.zet(x, y, R.OKER, 0.4 + af * 1.9)
			if absf(x + 0.5 - m.x) > 11.0 - (y - top - 34.0) * 0.02 - (3.0 if y < top + 22 else 0.0): d.zet(x, y, R.WIJN, 2.2 + 0.9 * sin(x * 1.9))
			if y > top + 48: d.zet(x, y, R.HOUT, 1.6 if y == int(top) + 49 else 3.0)
	var w: float = [0.0, -1.0, 0.0, -1.0][k]
	var zij: float = [-1.0, 0.0, 1.0, 0.0][k]
	var f := Vector2(m.x - 2.0 + zij, top + 49.0)
	for s: int in [-1, 1]: d.blok(f.x + s * 3.4 - 2.4, f.y - 2, f.x + s * 3.4 + 2.4, f.y, R.KIKKER, 3.0, {"rond": 1.0, "lijn": 1.0})
	d.ov(f.x, f.y - 6 + w * 0.5, 5.4, 5.4, R.KIKKER, 2.4, {"bol": true})
	d.ov(f.x + 0.4, f.y - 5 + w * 0.5, 3.0, 3.6, R.KIKKER, 0.6, VLAK)
	d.ov(f.x, f.y - 13.5 + w, 6.4, 4.6, R.KIKKER, 2.2, {"bol": true})
	for s: float in [-3.4, 3.4]:
		d.ov(f.x + s, f.y - 17.4 + w, 2.3, 2.3, R.KIKKER, 2.0, {})
		d.ov(f.x + s + 0.3, f.y - 17.4 + w, 1.3, 1.3, R.PAPIER, 0.0, VLAK)
		if k != 3: d.zet(int(f.x + s + 0.6), int(f.y - 17.2 + w), R.HOUT, 9.0)
	# de trompet, met de beker omhoog
	var t0 := Vector2(f.x + 5.0, f.y - 12.0 + w)
	var t1 := t0 + Vector2(8.5, -3.5 if k % 2 == 1 else -0.5)
	d.st([[t0.x, t0.y], [t1.x, t1.y]], 1.8, R.GOUD, 1.2, {})
	d.vh([[t1.x - 2, t1.y - 0.6], [t1.x + 2.4, t1.y - 3.6], [t1.x + 2.4, t1.y + 3.2], [t1.x - 2, t1.y + 1.2]], R.GOUD, 1.6, {})
	d.st([[f.x + 3, f.y - 7 + w], [t0.x + 2, t0.y + 1.5]], 2.0, R.KIKKER, 2.8, {"lijn": 1.0})
	for q: Array in ([[8, -23], [-11, -20]] if k == 1 else ([[11, -26], [-9, -24]] if k == 2 else ([[-12, -27]] if k == 3 else [[5, -25]]))):          # nootjes
		var p := Vector2i(int(m.x) + q[0], int(top) + 49 + q[1])
		if ruit.call(Vector2(p)) and ruit.call(Vector2(p.x + 3, p.y - 4)): for s: Array in [[0, 0], [1, 0], [1, -1], [1, -2], [1, -3], [2, -3]]: d.zet(p.x + s[0], p.y + s[1], R.WIJN, 4.0)
	# de knoppen: een rij kleuren
	d.blok(m.x - 18, top + 58, m.x + 18, top + 69, R.CHROOM, 2.0, {"rond": 2.0})
	for i in 6:
		for j in 2: d.blok(m.x - 15 + i * 5, top + 60 + j * 4, m.x - 12 + i * 5, top + 63 + j * 4, [R.PAPIER, R.WIJN, R.PAPIER, R.PETROL, R.PAPIER, R.OKER][(i + j * 3) % 6], 1.2, VLAK)
	# de luidspreker: stof met stralen van koper
	d.vorm(Rect2(m.x - 18, top + 72, 36, 30), func(q: Vector2) -> bool: return Doek.in_blok(q, m.x - 18, top + 72, m.x + 18, top + 101, 5.0), R.PETROL, func(x: int, y: int) -> float: return 3.4 + (0.8 if (x + y) % 3 == 0 else 0.0), {})
	for i in 7:
		var a := PI + PI * (i + 0.5) / 7.0
		d.st([[m.x + cos(a) * 6.0, top + 101 + sin(a) * 6.0], [m.x + cos(a) * 24.0, top + 101 + sin(a) * 26.0]], 1.5, R.GOUD, 2.0, {"kant": 0.0, "lijn": 0.8, "op": true})
	d.vorm(Rect2(m.x - 7, top + 93, 14, 9), func(q: Vector2) -> bool: return q.y < top + 101 and Vector2(q.x - m.x, q.y - top - 101).length() < 6.5, R.GOUD, 2.0, {})
	d.blok(m.x - 28, m.y - 6, m.x + 28, m.y, R.CHROOM, 3.0, {"rond": 1.0})
	var gl := Image.create_empty(d.b, d.h, false, Image.FORMAT_RGBA8)
	for y in d.h: for x in d.b:
		var q := Vector2(x + d.x0 + 0.5, y + d.y0 + 0.5)
		if om.call(-7.0).call(q): gl.set_pixel(x, y, Color(1.0, 0.86, 0.56, 0.26))
		elif om.call(-14.0).call(q): gl.set_pixel(x, y, Color(1.0, 0.86, 0.56, 0.13))
	return d.plaat(_op(0.5), true, gl)

# ------------------------------------------------------------------ aan het plafond en aan de wand

## De ventilator. k 0 tot 3: een kwartslag; daarna begint hij opnieuw.
static func ventilator(k: int) -> Art.Plaat:
	var m := Vector2(M.WAAIER)
	var d := Doek.new(176, 0, 94, 48)
	var bladen := []
	for i in 4: bladen.append(TAU * (i / 4.0 + k / 16.0) + 0.2)
	bladen.sort_custom(func(a: float, b: float) -> bool: return sin(a) < sin(b))
	var p := func(r: float, a: float) -> Array: return [m.x + 44.0 * r * cos(a), m.y + 11.0 * r * sin(a)]
	d.blok(m.x - 1.5, 0, m.x + 1.5, m.y - 3, R.CHROOM, 2.6, {})
	for a: float in bladen:
		d.vh([p.call(0.16, a - 0.5), p.call(0.55, a - 0.20), p.call(1.0, a - 0.15), p.call(1.04, a), p.call(1.0, a + 0.15), p.call(0.55, a + 0.20), p.call(0.16, a + 0.5)], R.LICHTHOUT, 2.6 - cos(a) * 0.5, {})
		d.st([p.call(0.72, a - 0.18), p.call(0.72, a + 0.18)], 1.6, R.WIJN, 2.4, {"kant": 0.0, "lijn": 0.0, "op": true})
	d.ov(m.x, m.y - 1, 7.5, 4.4, R.CHROOM, 1.8, {"bol": true})
	d.ov(m.x, m.y + 5, 6.4, 4.4, R.PAPIER, 0.2, {})
	d.ov(m.x + 1, m.y + 4, 3.0, 2.0, R.PAPIER, -1.0, VLAK)
	return d.plaat(_op(0.6))

## Het bord boven het raam: groot, leeg en licht, met een rand van lampjes. Hier zet het spel zijn zin op.
static func bord() -> Art.Plaat:
	var q: Array = M.BORD
	var d := Doek.new(40, 0, 152, 56)
	d.blok(q[0] - 8, q[1] - 8, q[2] + 8, q[3] + 8, R.WIJN, 3.0, {"rond": 5.0})
	d.blok(q[0] - 2, q[1] - 2, q[2] + 2, q[3] + 2, R.CHROOM, 2.4, {"rond": 2.0, "lijn": 1.0})
	d.blok(q[0], q[1], q[2], q[3], R.PAPIER, 0.9, {"kant": 0.0, "lijn": 0.8})
	for x in range(q[0], q[2]): d.tint(x, q[1], 1.2)
	for x in range(q[0] - 4, q[2] + 5, 8):
		for y: int in [q[1] - 5, q[3] + 5]: d.ov(x, y, 1.7, 1.7, R.GOUD, 0.0, {"kant": 0.0, "lijn": 1.0})
	for y in range(q[1] + 4, q[3], 8):
		for x: int in [q[0] - 5, q[2] + 5]: d.ov(x, y, 1.7, 1.7, R.GOUD, 0.0, {"kant": 0.0, "lijn": 1.0})
	return d.plaat(_op(0.4))

## De bel boven de deur. k 0 hangt stil, 1 en 2 zwaaien.
static func bel(k: int) -> Art.Plaat:
	var d := Doek.new(4, 46, 34, 38)
	d.slinger([[33, 60], [28, 54], [21, 54], [19, 59]], 1.8, R.CHROOM, 2.4, {})
	d.ov(33, 61, 2.2, 3.0, R.CHROOM, 2.0, {})
	var h: float = [0.0, 0.42, -0.42][k]
	var m := Vector2(19, 59)
	var as_ := Vector2.DOWN.rotated(h)
	var dw := as_.orthogonal()
	var p := func(l: float, b: float) -> Array: return [m.x + as_.x * l + dw.x * b, m.y + as_.y * l + dw.y * b]
	d.vh([p.call(1, -2), p.call(1, 2), p.call(7, 4), p.call(9, 6), p.call(9, -6), p.call(7, -4)], R.GOUD, 1.8, {})
	d.ov(p.call(10.6, 0)[0], p.call(10.6, 0)[1], 1.8, 1.8, R.GOUD, 3.4, {})
	return d.plaat(_op(0.5))

## Een spoor van kruimels, van de taart naar de jukebox. Hoort bij stolp#kruimels.
static func spoor() -> Art.Plaat:
	var d := Doek.new(70, 228, 150, 44)
	var weg := Doek.vloeiend([[88, 236], [108, 250], [140, 262], [172, 262], [196, 250], [212, 238]])
	for i in weg.size():
		var x := int(weg[i][0]) + Ruis.heel(i, 1, 3) % 5 - 2
		var y := int(weg[i][1]) + Ruis.heel(i, 2, 3) % 5 - 2
		d.blok(x, y, x + 1 + i % 3, y + 1 + i % 2, [R.LEER, R.ROZE, R.LEER, R.PAPIER][i % 4], [3.0, 1.6, 2.2, 1.0][i % 4], {"kant": 0.0, "lijn": 0.0})
		if i % 2 == 0: d.blok(x + 4, y + 2, x + 5, y + 3, R.LEER, 3.4, VLAK)
	return d.plaat(_op(0.6))
