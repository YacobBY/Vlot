# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles wat los is in de slaapcoupe: de bedden, het trapje, de lamp en de thee op het tafeltje, de koffer, de hoedendoos, wat er onder het bed zit en de deur.
const Doek := preload("doek.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Coupe := preload("coupe.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

## Een vloeiende hoogte langs punten [[x, y], ...].
static func _lijn(punten: Array, x: float) -> float:
	for i in punten.size() - 1:
		var a: Array = punten[i]
		var b: Array = punten[i + 1]
		if x <= b[0] or i == punten.size() - 2:
			var t := clampf((x - a[0]) / (b[0] - a[0]), 0.0, 1.0)
			return lerpf(a[1], b[1], t * t * (3.0 - 2.0 * t))
	return 0.0

static func _ring(d: Doek, mx: float, my: float, stralen: Array, k: Color) -> Image:
	var img := Image.create_empty(d.b, d.h, false, Image.FORMAT_RGBA8)
	for y in d.h:
		for x in d.b:
			var af := Vector2(x + d.x0 + 0.5 - mx, (y + d.y0 + 0.5 - my) * 1.15).length()
			for q: Array in stralen:
				if af < q[0]:
					img.set_pixel(x, y, Color(k, q[1]))
					break
	return img

# ------------------------------------------------------------------ de bedden

## nr 1 = het onderste, 2 = het bovenste. stand: "leeg", "vol" (er ligt iemand onder de deken), "vol2" (die ademt in).
static func bed(nr: int, stand: String) -> Art.Plaat:
	var vol := stand != "leeg"
	var op := 1.0 if stand == "vol2" else 0.0
	var d := Doek.new(4, 60 if nr == 2 else 150, 106, 80)
	if nr == 2:
		for y in range(108, 113): for x in range(9, 101): d.zet(x, y, R.PAPIER, 2.2 if y < 110 else 3.4)
		d.ov(24, 104, 14, 7.5, R.PAPIER, 1.5, {"bol": true})
		d.st([[13, 106], [18, 108], [26, 108]], 1.0, R.PAPIER, 4.0, {"kant": 0.0, "lijn": 0.0})
		if vol:                                                         # twee ronde oren boven de deken uit
			for q: Array in [[17, 90], [33, 88]]:
				d.ov(q[0], q[1] - op, 4.6, 4.4, R.VACHT, 2.6, {})
				d.ov(q[0] + 0.3, q[1] + 0.6 - op, 2.4, 2.2, R.ROZE, 2.4, {"kant": 0.0, "lijn": 0.0})
			d.ov(25, 98 - op, 11.5, 9.5, R.VACHT, 2.4, {"bol": true})
			for q: Array in [[22, 88], [25, 87], [28, 88]]: d.zet(q[0], q[1] - int(op), R.VACHT, 3.0)
		_deken(d, [[30, 101], [37, 91 - op], [48, 87 - op], [60, 90 - op], [72, 88 - op], [83, 92 - op], [93, 94], [102, 104]] if vol else [[32, 105], [60, 104], [102, 106]], 127, 112, 0, vol)
	else:
		for y in range(190, 205): for x in range(9, 101): d.zet(x, y, R.PAPIER, 2.4 + (0.8 if y > 200 else 0.0))
		d.ov(27, 189, 15, 8, R.PAPIER, 1.4, {"bol": true})
		d.st([[15, 191], [21, 194], [31, 194]], 1.0, R.PAPIER, 4.0, {"kant": 0.0, "lijn": 0.0})
		if vol:                                                         # een kopje met een klein gewei
			for q: Array in [[-1.0, 21.0], [1.0, 31.0]]:
				d.st([[q[1], 184 - op], [q[1] + q[0] * 3, 174 - op], [q[1] + q[0] * 8, 169 - op]], 2.4, R.LEER, 2.0, {})
				d.st([[q[1] + q[0] * 2.6, 175 - op], [q[1] + q[0] * 1, 167 - op]], 2.0, R.LEER, 2.0, {"lijn": 0.0})
			for q: Array in [[14, 184, -24.0], [38, 183, 24.0]]: d.ov(q[0], q[1] - op, 5.5, 3.0, R.VACHT, 2.8, {"hoek": q[2]})
			d.ov(26, 189 - op, 10.5, 8.0, R.VACHT, 2.2, {"bol": true})
		_deken(d, [[31, 194], [38, 181 - op], [49, 172 - op], [62, 175 - op], [75, 171 - op], [86, 176 - op], [95, 178], [102, 189]] if vol else [[36, 189], [60, 188], [102, 189]], 219, 204, 1, vol)
	return d.plaat(func(x: int, y: int) -> float: return Coupe.licht(x, y) - (0.5 if nr == 1 else 0.2))

## Een deken: `top` is de bovenrand, `onder` hoe ver hij over de plank hangt, `rand` waar de matras ophoudt. soort 0: blauw met sterren; 1: lappen.
static func _deken(d: Doek, top: Array, onder: int, rand: int, soort: int, vol: bool) -> void:
	var x0: float = top[0][0]
	var schaal: float = 0.35 if vol else 0.0
	var bin := func(q: Vector2) -> bool: return q.x >= x0 - (q.y - rand) * 0.04 and q.x <= 101.5 and q.y >= _lijn(top, q.x) and q.y <= onder + 1.4 * sin(q.x * 0.42)
	d.vorm(Rect2(x0 - 2, 60, 104 - x0, 170), bin, R.BLAUW if soort == 0 else R.OKER, func(x: int, y: int) -> float: return _dekentoon(x, y, top, onder, rand), {"kant": 0.8})
	for y in range(d.y0, d.y0 + d.h):
		for x in range(int(x0) - 1, 102):
			if not bin.call(Vector2(x + 0.5, y + 0.5)) or not bin.call(Vector2(x + 0.5, y - 0.5)): continue
			var t := _dekentoon(x, y, top, onder, rand)
			var w := y - _lijn(top, x) * schaal
			if y > onder - 3: d.zet(x, y, R.PAPIER if soort == 0 else R.WIJN, t + (-0.4 if soort == 0 else 0.6))
			elif soort == 0:
				var c := Vector2(fposmod(x + (7.0 if posmod(floori(w / 9.0), 2) else 0.0), 14.0) - 7.0, fposmod(w, 9.0) - 4.5)
				if absf(c.x) + absf(c.y) < 1.6: d.zet(x, y, R.GOUD, t - 1.0)
			else:
				var k := floori((x - 3.0) / 10.0)
				var r := floori(w / 9.0)
				var naad := posmod(x - 3, 10) == 0 or floori(w) % 9 == 0
				d.zet(x, y, [R.OKER, R.ROZE, R.PAPIER, R.PETROL, R.WIJN][Ruis.heel(k, r, 17) % 5], t + (1.3 if naad else (0.0 if Ruis.heel(k, r, 17) % 5 != 2 else 0.5)))
	# het omgeslagen laken
	for y in range(d.y0, d.y0 + d.h):
		for x in range(int(x0) - 1, int(x0) + 8):
			if bin.call(Vector2(x + 0.5, y + 0.5)) and y < rand + 7: d.zet(x, y, R.PAPIER, _dekentoon(x, y, top, onder, rand) - 0.7 + (1.3 if x == int(x0) + 7 else 0.0))

static func _dekentoon(x: int, y: int, top: Array, onder: int, rand: int) -> float:
	var hell := _lijn(top, x + 2.0) - _lijn(top, x - 2.0)            # naar rechts omlaag: daar valt het licht op
	var t := 2.9 - clampf(hell * 0.20, -0.9, 0.7)
	t += clampf((y - _lijn(top, x)) / 26.0, 0.0, 1.0) * 1.1
	if y >= rand: t += 1.0 + 0.45 * sin(x * 0.55)
	return t

## Het trapje naar het bovenste bed: twee stijlen met treden, en koperen haken om de rand.
static func trapje(_p := {}) -> Art.Plaat:
	var d := Doek.new(80, 90, 40, 166)
	for i in 8:
		var y := 122.0 + i * 15.0
		d.blok(lerpf(90.0, 85.5, i / 8.0), y, 107.5 + i * 0.2, y + 4, R.LICHTHOUT, 2.0 if i % 2 else 2.3, {})
	for q: Array in [[90.5, 84.5], [107.0, 109.0]]: d.st([[q[0], 106], [q[1], 246]], 3.6, R.LICHTHOUT, 1.9, {})
	for x: float in [90.5, 107.0]: d.slinger([[x, 110], [x, 104], [x - 3, 101], [x - 6, 104], [x - 6, 110]], 2.0, R.GOUD, 2.0, {})
	return d.plaat(Coupe.stil)

# ------------------------------------------------------------------ op het tafeltje

## Een schemerlamp met een geplooide kap. stand: "aan" of "uit".
static func lampje(stand: String) -> Art.Plaat:
	var d := Doek.new(150, 104, 90, 84)
	var m := Vector2(M.LAMP)
	d.ov(m.x, m.y - 1.5, 7.5, 2.6, R.GOUD, 2.6, {})
	d.ov(m.x, m.y - 3.5, 4.6, 2.0, R.GOUD, 1.8, {"lijn": 0.0})
	d.blok(m.x - 1.2, m.y - 20, m.x + 1.2, m.y - 3, R.GOUD, 2.4, {})
	d.ov(m.x, m.y - 9, 2.6, 2.8, R.GOUD, 1.8, {"bol": true})
	var aan := stand == "aan"
	d.vorm(Rect2(m.x - 14, m.y - 36, 28, 20), func(q: Vector2) -> bool: return q.y > m.y - 35.5 and q.y < m.y - 17.0 and absf(q.x - m.x) < 6.0 + (q.y - m.y + 35.5) * 0.40, R.WIJN, func(x: int, y: int) -> float:
		var u := (x + 0.5 - m.x) / (6.0 + (y + 0.5 - m.y + 35.5) * 0.40)
		return 3.4 + (0.9 if posmod(roundi(asin(clampf(u, -1.0, 1.0)) * 7.0), 2) == 0 else 0.0), {})
	if aan:
		for y in range(int(m.y) - 34, int(m.y) - 18):
			for x in range(int(m.x) - 13, int(m.x) + 13):
				var u := (x + 0.5 - m.x) / (6.0 + (y + 0.5 - m.y + 35.5) * 0.40)
				if absf(u) > 0.97: continue
				var plooi := posmod(roundi(asin(clampf(u, -1.0, 1.0)) * 7.0), 2) == 0
				d.kleur(x, y, Color("#FFF0B8") if absf(u) < 0.5 and y > m.y - 31 and not plooi else (Color("#FFDB8C") if not plooi else Color("#F9C26E")))
	for x in range(int(m.x) - 13, int(m.x) + 14): if posmod(x, 2) == 0: d.zet(x, int(m.y) - 17, R.GOUD, 2.0)          # franje
	d.ov(m.x, m.y - 37, 1.8, 1.8, R.GOUD, 1.6, {})
	return d.plaat(func(x: int, y: int) -> float: return Coupe.licht(x, y) + (0.0 if aan else 1.4), true, _ring(d, m.x, m.y - 24, [[17, 0.26], [26, 0.16], [37, 0.09]], Color("#FFDF9A")) if aan else null)

## Twee glazen thee in een zilveren houder, en een koekje. De damp gaat heen en weer.
static func thee(k: int) -> Art.Plaat:
	var d := Doek.new(136, 130, 44, 44)
	var m := Vector2(M.THEE)
	d.ov(m.x, m.y - 0.5, 18, 3.2, R.ZILVER, 2.6, {})
	d.ov(m.x, m.y - 1.0, 16, 2.2, R.ZILVER, 1.6, {"lijn": 0.0, "kant": 0.0})
	for x: float in [m.x - 9.0, m.x + 8.0]:
		d.blok(x - 4, m.y - 14, x + 4, m.y - 1, R.PAPIER, 1.6, {"rond": 1.0})
		d.blok(x - 3, m.y - 12, x + 3, m.y - 2, R.OKER, 2.6, {"kant": 0.6, "lijn": 0.0})
		d.blok(x - 4.5, m.y - 7, x + 4.5, m.y - 1, R.ZILVER, func(xx: int, yy: int) -> float: return 2.6 + (1.4 if (xx + yy) % 3 == 0 else 0.0), {"rond": 1.0, "lijn": 1.0})
		d.slinger([[x + 4, m.y - 6], [x + 7, m.y - 6], [x + 7, m.y - 2], [x + 4, m.y - 2]], 1.3, R.ZILVER, 2.0, {"kant": 0.0})
		for i in 10:
			var y := m.y - 17.0 - i
			var xx := x + 1.8 * sin(i * 0.75 + (PI if k == 1 else 0.0) + x)
			if (i + k) % 4 != 3: d.kleur(int(xx), int(y), Color(1.0, 0.98, 0.92, 0.62 if i < 5 else 0.36))
	d.ov(m.x - 0.5, m.y - 3, 3.2, 1.8, R.LEER, 1.4, {})
	return d.plaat(func(x: int, y: int) -> float: return Coupe.licht(x, y) + 0.3)

# ------------------------------------------------------------------ de koffer

## Een punt van de koffer: (x, y) op de voorkant, en `diep` 0 tot 1 naar achteren.
static func _k(x: float, y: float, diep: float) -> Array: return [lerpf(x, M.VP.x, diep * 0.13), lerpf(y, M.VP.y, diep * 0.13)]

## stand: "dicht" (er lekt licht uit de naad), "open", "open1", "open2": binnenin rijdt een klein treintje rond, met de lampjes aan.
static func koffer(stand: String) -> Art.Plaat:
	var d := Doek.new(0, 200, 130, 110)
	var m := Vector2(M.KOFFER)
	var xa := m.x - 31.0
	var xb := m.x + 31.0
	var yb := m.y
	var open := stand != "dicht"
	var naad := yb - 14.0
	var top := naad if open else yb - 22.0
	d.vh([_k(xb, top, 0), _k(xb, top, 1), _k(xb, yb, 1), _k(xb, yb, 0)], R.LEER, 4.6, {})
	d.blok(xa, top, xb, yb, R.LEER, func(x: int, y: int) -> float: return Coupe.nerf(x, y, 2.9, 51), {"rond": 1.5})
	if open:
		# het deksel staat rechtop: een blauwe voering met bergen en een maan
		var l0 := _k(xa, naad, 1)
		var l1 := _k(xb, naad, 1)
		d.vh([[l0[0], l0[1] + 1], [l1[0], l1[1] + 1], [l1[0] + 3, l1[1] - 35], [l0[0] + 3, l0[1] - 35]], R.LEER, 3.0, {})
		d.vh([[l0[0] + 3, l0[1]], [l1[0] - 2, l1[1]], [l1[0] + 1, l1[1] - 32], [l0[0] + 6, l0[1] - 32]], R.BLAUW, func(x: int, y: int) -> float:
			var berg: float = l0[1] - 9.0 - 7.0 * absf(sin(x * 0.085)) - 3.0 * absf(sin(x * 0.21 + 1.0))
			if y > berg: return 3.4 if y > berg + 3 else 1.6
			return 4.6 + (-3.4 if Ruis.punt(x, y, 6) < 0.035 else 0.0), {"kant": 0.0})
		d.ov(l1[0] - 11, l1[1] - 24, 4.0, 4.0, R.GOUD, 0.0, {"kant": 0.0, "lijn": 0.0})
		d.ov(l1[0] - 9, l1[1] - 25, 3.4, 3.4, R.BLAUW, 4.6, {"kant": 0.0, "lijn": 0.0})
		# de bodem: gras, een rondje rails, een heuvel met een tunnel, boompjes
		d.vh([_k(xa + 2, naad, 0), _k(xb - 2, naad, 0), _k(xb - 2, naad, 1), _k(xa + 2, naad, 1)], R.GROEN, func(x: int, y: int) -> float: return 1.7 + (0.5 if Ruis.punt(x / 2, y, 9) < 0.25 else 0.0), {"kant": 0.0})
		var c := Vector2(m.x + 6, naad - 9.5)
		for y in range(int(c.y) - 9, int(c.y) + 9):
			for x in range(int(c.x) - 26, int(c.x) + 26):
				var r := Vector2((x + 0.5 - c.x) / 22.0, (y + 0.5 - c.y) / 5.8).length()
				if absf(r - 1.0) < 0.13: d.zet(x, y, R.LEER if posmod(roundi(atan2((y - c.y) * 3.6, x - c.x) * 9.0), 2) == 0 else R.ZILVER, 3.0)
		for q: Array in [[c.x - 4, c.y + 1, 2.4], [c.x + 4, c.y - 1, 3.0], [c.x + 9, c.y + 1, 2.2]]:
			d.ov(q[0], q[1] - 2, q[2], q[2] + 1.2, R.GROEN, 4.2, {"lijn": 1.0})
		var fase: int = {"open": 0, "open1": 1, "open2": 2}[stand]
		var wagens := []
		for i in 4:
			var a := TAU * (0.12 + fase / 3.0 - i * 0.105)
			wagens.append([c.x + 22.0 * cos(a), c.y + 5.8 * sin(a), i])
		wagens.sort_custom(func(p: Array, q: Array) -> bool: return p[1] < q[1])
		for w: Array in wagens:
			var x: float = w[0]
			var y: float = w[1]
			d.blok(x - 4, y - 6, x + 4, y, R.WIJN if w[2] == 0 else R.PETROL, 2.6, {"rond": 1.0})
			for i in 2: d.kleur(int(x) - 2 + i * 3, int(y) - 4, Color("#FFF0B8"))
			if w[2] == 0:
				d.blok(x - 1, y - 9, x + 2, y - 5, R.GOUD, 2.0, {"lijn": 0.0})
				for i in 3: d.kleur(int(x) + i, int(y) - 11 - i, Color(1, 1, 1, 0.7))
		var berg := Vector2(xa + 20, naad - 7)                                  # de heuvel met de tunnel staat ervoor
		d.vorm(Rect2(berg.x - 12, berg.y - 16, 24, 20), func(q: Vector2) -> bool: return q.y < berg.y + 3 and Vector2((q.x - berg.x) / 11.0, (q.y - berg.y - 3) / 17.0).length() < 1.0, R.GROEN, func(x: int, y: int) -> float: return 2.2 + (x - berg.x) * -0.07 + (0.6 if Ruis.punt(x / 2, y / 2, 4) < 0.3 else 0.0), {})
		d.vorm(Rect2(berg.x - 1, berg.y - 7, 10, 10), func(q: Vector2) -> bool: return q.y < berg.y + 2 and Vector2((q.x - berg.x - 4) / 4.4, (q.y - berg.y - 2) / 8.0).length() < 1.0, R.HOUT, 8.0, {"kant": 0.0})
		d.blok(xa, naad - 1, xb, naad + 1, R.GOUD, 2.0, {"lijn": 0.0})
	else:
		d.vh([_k(xa, top, 0), _k(xb, top, 0), _k(xb, top, 1), _k(xa, top, 1)], R.LEER, func(x: int, y: int) -> float: return Coupe.nerf(x, y, 1.9, 52), {})
		# plaatjes van waar hij al geweest is
		var p := _k(m.x - 12, top, 0.55)
		d.ov(p[0], p[1], 7, 4.4, R.PAPIER, 1.4, {})
		d.stempel(int(p[0]) - 3, int(p[1]) - 2, ["..r..", ".rrr.", "rrrrr"], {"r": [R.WIJN, 2.4]})
		p = _k(m.x + 10, top, 0.45)
		d.vh([[p[0] - 7, p[1] + 3], [p[0] + 5, p[1] + 4], [p[0] + 7, p[1] - 3], [p[0] - 4, p[1] - 4]], R.PETROL, 2.0, {})
		d.ov(p[0], p[1], 2.4, 1.8, R.GOUD, 1.0, {"kant": 0.0, "lijn": 0.0})
		for x in range(int(xa) + 1, int(xb)):                                 # het licht dat eruit lekt
			d.kleur(x, int(naad), Color("#FFF6CC"))
			d.kleur(x, int(naad) - 1, Color("#FFD27A") if x % 3 else Color("#FFEBAA"))
		for i in 7: d.kleur(int(xb) + i, int(naad) - i * 2 - int(i > 3), Color("#FFE49A"))
	# riemen, sloten, handvat en hoeken
	for x: float in [xa + 12, xb - 16]:
		d.blok(x, top if open else top, x + 4, yb, R.HOUT, 4.0, {"lijn": 1.0})
		if not open: d.vh([_k(x, top, 0), _k(x + 4, top, 0), _k(x + 4, top, 1), _k(x, top, 1)], R.HOUT, 3.0, {"lijn": 1.0})
		d.blok(x - 0.5, naad - 2, x + 4.5, naad + 3, R.GOUD, 2.0, {"rond": 1.0})
	d.slinger([[m.x - 7, naad + 5], [m.x - 5, naad + 9], [m.x + 5, naad + 9], [m.x + 7, naad + 5]], 2.2, R.HOUT, 3.4, {})
	for q: Array in [[xa, yb - 4], [xb - 4, yb - 4]]: d.blok(q[0], q[1], q[0] + 4, q[1] + 4, R.GOUD, 2.6, {"rond": 1.5})
	var gloed := _ring(d, m.x + 4, naad - (14 if open else 0), [[30, 0.20], [44, 0.12], [58, 0.06]] if open else [[40, 0.13], [50, 0.07]], Color("#FFDF9A"))
	return d.plaat(func(x: int, y: int) -> float: return Coupe.stil(x, y) - (0.5 if open else 0.0), true, gloed)

# ------------------------------------------------------------------ in het rek, en onder het bed

## De hoedendoos in het rek: rond, met strepen en een koord. k 0: dicht; 1: het deksel gaat omhoog, en er kijkt iemand; 2: die knippert.
static func hoedendoos(k: int) -> Art.Plaat:
	var d := Doek.new(120, -14, 50, 40)
	var op := 0 if k == 0 else 7
	d.vorm(Rect2(130, 8, 32, 15), func(q: Vector2) -> bool: return q.y < 22.6 - 1.4 * sqrt(maxf(0.0, 1.0 - pow((q.x - 146.0) / 16.0, 2.0))) + 0.6, R.OKER, func(x: int, y: int) -> float:
		var u := asin(clampf((x + 0.5 - 146.0) / 16.0, -1.0, 1.0))
		return 1.7 + absf(u - 0.35) * 1.3 + (2.0 if posmod(floori(u * 5.2 + 20.0), 2) == 0 else 0.0), {"kant": 0.5})
	if k > 0:
		d.blok(131, 2, 161, 10, R.HOUT, 8.4, {"kant": 0.0})
		for x: int in [140, 150]:
			if k == 1:
				d.ov(x + 0.5, 6, 2.7, 2.7, R.GOUD, -1.0, {"kant": 0.0, "lijn": 0.0})
				d.ov(x + 1.0, 6.2, 1.2, 1.5, R.HOUT, 9.0, {"kant": 0.0, "lijn": 0.0})
			else: d.vak(x - 1, 6, x + 3, 7, R.GOUD, 2.0)
	d.slinger([[137, 4 - op], [141, 0 - op], [151, 0 - op], [155, 4 - op]], 1.6, R.GOUD, 2.4, {})
	d.blok(128, 4 - op, 164, 10 - op, R.PETROL, func(x: int, _y: int) -> float: return 2.2 + absf((x - 150.0) / 16.0) * 1.3, {"rond": 2.0})
	return d.plaat(func(x: int, y: int) -> float: return Coupe.licht(x, y) - 0.5)

## Wie onder het bed zit: 0 niemand, 1 twee ogen, 2 die knipperen.
static func ogen(k: int) -> Art.Plaat:
	var g := M.HOL
	var d := Doek.new(g.position.x, g.position.y, g.size.x, g.size.y)
	d.vorm(Rect2(g), func(q: Vector2) -> bool: return Doek.in_blok(q, g.position.x, g.position.y, g.end.x, g.end.y + 20, 8.0) and q.y < g.end.y, R.HOUT, 7.4, {"kant": 0.0})
	for x: int in [g.position.x + 7, g.position.x + 16]:
		if k == 1:
			d.ov(x + 0.5, g.position.y + 9, 3.0, 3.2, R.GOUD, -1.0, {"kant": 0.0, "lijn": 0.0})
			d.ov(x + 1.0, g.position.y + 9.5, 1.4, 1.7, R.HOUT, 9.0, {"kant": 0.0, "lijn": 0.0})
		elif k == 2: d.vak(x - 2, g.position.y + 9, x + 3, g.position.y + 10, R.GOUD, 1.0)
	return d.plaat(func(_x: int, _y: int) -> float: return 1.0, false)

# ------------------------------------------------------------------ de deur

## stand: "dicht", "kier" (een streep licht uit de coupe hiernaast), "oog" (er kijkt iemand om de hoek), "oog2" (die knippert).
static func deur(stand: String) -> Art.Plaat:
	var d := Doek.new(130, 70, 140, 200)
	var q := Coupe.DEUR
	var over := {}
	if stand == "dicht": Coupe.deurblad(d, q[0], q[1])
	else:
		var s2: float = q[0] + 0.105
		for y in range(70, 270):
			for x in range(232, 246):
				var s := (x + 0.5 - M.VP.x) / (M.HOEK - M.VP.x)
				var v := M.VP.y + (y + 0.5 - M.VP.y) / s
				if s >= q[0] and s < s2 and v >= q[2] and v < q[3]: d.kleur(x, y, Color("#FFF3C4") if s < q[0] + 0.07 and v < 190 else Color("#FFE09A"))
		if stand != "kier":                                                   # een kopje met een lang oor
			var c := Coupe.wandpunt(q[0] + 0.075, 172.0)
			d.ov(c[0] + 1, c[1] - 15, 2.8, 10, R.GRIJS, 3.4, {"kant": 0.4, "lijn": 0.0, "hoek": 8.0})
			d.ov(c[0] + 2, c[1], 7.0, 8.5, R.GRIJS, 3.0, {"kant": 0.4, "lijn": 0.0})
			d.ov(c[0] + 1, c[1] + 16, 6.5, 11, R.PETROL, 3.0, {"kant": 0.4, "lijn": 0.0})
			if stand == "oog": d.ov(c[0] - 1.4, c[1] - 1.5, 1.3, 1.8, R.HOUT, 9.0, {"kant": 0.0, "lijn": 0.0})
			else: d.vak(int(c[0]) - 3, int(c[1]) - 1, int(c[0]) + 1, int(c[1]), R.HOUT, 8.0)
			d.ov(c[0] - 4.6, c[1] + 2, 1.2, 1.0, R.ROZE, 3.0, {"kant": 0.0, "lijn": 0.0})
			for y in range(70, 270): for x in range(226, 234): d.wis(x, y)          # wat achter de deurpost zit
			for y in range(70, 270): for x in range(232, 242): if (x + 0.5 - M.VP.x) / (M.HOEK - M.VP.x) < q[0]: d.wis(x, y)
		Coupe.deurblad(d, s2, q[1])
		for y in range(70, 270):                                               # de kant van de deur vangt licht
			var x := int(Coupe.wandpunt(s2, 100.0)[0])
			if d.vol(x, y) and y > 90 and y < 228: d.zet(x, y, R.GOUD, 1.0)
		# de streep licht op de vloer
		var vlak := PackedVector2Array([Vector2(234, 221), Vector2(244, 232), Vector2(206, 270), Vector2(140, 262), Vector2(150, 250)])
		for y in range(214, 270): for x in range(130, 246): if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), vlak) and not d.vol(x, y): over[Vector2i(x, y)] = Color(1.0, 0.87, 0.58, 0.40 if x > 200 else (0.30 if x > 172 else 0.18))
	var gl := Image.create_empty(d.b, d.h, false, Image.FORMAT_RGBA8)
	for p: Vector2i in over: gl.set_pixel(p.x - d.x0, p.y - d.y0, over[p])
	return d.plaat(Coupe.licht, false, gl)
