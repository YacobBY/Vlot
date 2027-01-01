# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De mand van binnen, met de palen, de ring met de brander en de onderkant van de ballon erboven. De zon staat rechts achter: de rand vangt licht, de wand is in de schaduw, en vooraan is het weer licht.
const Doek := preload("res://plekken/nachttrein/doek.gd")
const R := preload("res://plekken/nachttrein/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const RIET: Array = [Color("#FFEDC2"), Color("#F6D69E"), Color("#E5BA7E"), Color("#CC9C67"), Color("#AD7F57"), Color("#8D654C"), Color("#6F4E44"), Color("#553C3D"), Color("#3F2C34"), Color("#2D212A")]

static func licht(x: int, y: int) -> float:
	var l := 0.5
	if y > M.rand(x) + 9.0 and y < M.voet(x): l = 1.1 + 0.9 * clampf((y - M.rand(x) - 9.0) / 46.0, 0.0, 1.0) + 0.5 * clampf((x - 150.0) / 120.0, 0.0, 1.0)
	elif y >= M.voet(x):
		var af := y - M.voet(x)
		l = 1.9 - 1.5 * clampf((af - 14.0) / 16.0, 0.0, 1.0) + 0.7 * clampf((y - 322.0) / 50.0, 0.0, 1.0)
	return l

static func stil(x: int, y: int) -> float: return minf(1.1, licht(x, y))

static func nerf(langs: int, dwars: int, t: float, zaad: int) -> float:
	var r := Ruis.punt(floori((langs + Ruis.heel(dwars, 1, zaad) % 40) / 10.0), dwars, zaad)
	return t + (0.5 if r < 0.16 else (-0.35 if r > 0.9 else 0.0))

static func teken() -> Doek:
	var d := Doek.new(0, -M.BOVEN, 270, 360 + M.BOVEN)
	_ballon(d)
	_touwen(d)
	_ring(d)
	_brander(d)
	_wand(d)
	_vloer(d)
	return d

# ------------------------------------------------------------------ boven ons

const BANEN := 15                                       ## zoveel banen doek zie je over de hele breedte
static func baan(x: float, y: float) -> float: return 0.5 + atan2(x - 135.0, y + 300.0) / 0.066        # welke baan, met zijn breuk

static func _ballon(d: Doek) -> void:
	for y in range(-M.BOVEN, 36):
		for x in 270:
			var z := M.zoom(x + 0.5) - y
			if z <= 0.0: continue
			var b := baan(x + 0.5, y)
			var nr := floori(b)
			var f := b - nr
			if z < 6.0:                                            # de zoom: een rode band met een gouden lijn
				d.zet(x, y, R.GOUD if z > 1.0 and z < 2.2 else R.WIJN, 2.2 if z < 2.2 else 2.6 + (0.6 if z > 5.0 else 0.0))
				continue
			var rij: Array = [R.OKER, R.PAPIER, R.PETROL, R.PAPIER][posmod(nr, 4)]
			var t := 1.9 + 1.1 * absf(f - 0.42) * 2.0 + 0.6 * clampf(absf(x - 135.0) / 135.0, 0.0, 1.0) + clampf(-y / 120.0, 0.0, 1.0) * 1.3
			if rij == R.PAPIER: t -= 0.9
			if f < 0.05 or f > 0.95: t += 1.3                         # de naden
			if posmod(y + 200, 46) == 0: t += 0.7
			if z < 9.0: t += 1.0
			d.zet(x, y, rij, t)

static func _touwen(d: Doek) -> void:
	for q: Array in [[75, 70], [100, 84], [121, 112], [150, 158], [171, 186], [196, 200]]:
		d.st([[q[0], M.zoom(q[0]) - 1.0], [q[1], M.RING - 2]], 1.5, R.LEER, 2.6, {"kant": 0.6, "lijn": 0.0})
		d.ov(q[0], M.zoom(q[0]) - 2.0, 2.0, 2.0, R.GOUD, 1.8, {"lijn": 0.0})
	# en van de ring naar de rand van de mand, strak
	for q: Array in [[66, 20], [204, 250]]: d.st([[q[0], M.RING + 4], [q[1], M.rand(q[1]) + 2]], 1.5, R.LEER, 2.6, {"kant": 0.6, "lijn": 0.0})

static func _ring(d: Doek) -> void:
	for kant: int in [-1, 1]:
		d.vh([[135 + kant * 72, M.RING - 3], [135 + kant * 72, M.RING + 5], [135 + kant * 146, 20], [135 + kant * 146, 8]], R.LICHTHOUT, func(x: int, y: int) -> float: return nerf(x, y, 2.5 if kant < 0 else 3.3, 5), {})
	for x: int in M.PALEN:
		d.blok(x - 3, M.RING, x + 3, M.rand(x) + 4, R.LICHTHOUT, func(xx: int, y: int) -> float: return nerf(y, xx, 2.0 + absf(xx + 0.5 - x - 1.0) * 0.35, 6), {})
		# onderaan is de paal met leer omwikkeld
		d.blok(x - 4, 166, x + 4, M.rand(x) + 3, R.LEER, func(xx: int, y: int) -> float: return 2.4 + absf(xx + 0.5 - x - 1.0) * 0.3 + (1.3 if posmod(y + xx / 2, 6) == 0 else 0.0), {"rond": 1.0})
		d.blok(x - 4, 165, x + 4, 168, R.GOUD, 2.0, {})
	d.blok(61, M.RING - 3, 209, M.RING + 4, R.LICHTHOUT, func(x: int, y: int) -> float: return nerf(x, y, 1.8, 7), {})
	for x: int in M.PALEN: d.blok(x - 5, M.RING - 5, x + 5, M.RING + 6, R.GOUD, 2.2, {"rond": 2.0})
	# een lantaarn aan de ring; 's avonds brandt hij (plek.gd)
	d.st([[184, M.RING + 4], [184, M.RING + 9]], 1.2, R.GOUD, 2.6, {"lijn": 0.0})
	d.vh([[180, 82], [188, 82], [186, 77], [182, 77]], R.GOUD, 2.2, {})
	d.blok(180, 82, 189, 94, R.PAPIER, 1.2, {})
	for x: int in [180, 184, 188]: d.vak(x, 82, x + 1, 94, R.GOUD, 3.0)
	d.blok(179, 93, 190, 96, R.GOUD, 2.4, {})

static func _brander(d: Doek) -> void:
	var m := Vector2(M.BRANDER)
	d.blok(m.x - 17, m.y - 3, m.x + 17, m.y + 2, R.GOUD, 2.6, {"rond": 2.0})
	for x: float in [m.x - 8.0, m.x + 8.0]:
		d.blok(x - 6.5, m.y - 17, x + 6.5, m.y - 2, R.ZILVER, func(xx: int, y: int) -> float: return 1.6 + absf(xx + 0.5 - x - 2.0) * 0.34 + (1.6 if posmod(y, 3) == 0 else 0.0), {"rond": 2.0})
		d.ov(x, m.y - 17, 5.4, 2.0, R.HOUT, 7.0, {})
	# het koord waar je aan trekt voor een grote vlam
	d.st([[m.x + 15, m.y + 2], [m.x + 16, m.y + 30]], 1.2, R.LEER, 3.0, {"kant": 0.0, "lijn": 0.0})
	d.ov(m.x + 16, m.y + 32.5, 3.2, 3.2, R.WIJN, 2.4, {"bol": true})

# ------------------------------------------------------------------ de mand

static func _wand(d: Doek) -> void:
	for x in 270:
		var r := M.rand(x + 0.5)
		for y in range(floori(r) + 6, ceili(M.voet(x + 0.5)) + 1):
			var v := y - r - 6.0
			var u := 170.0 * asin(clampf((x + 0.5 - 135.0) / 176.0, -1.0, 1.0)) + 400.0
			var rij := floori(v / 4.0)
			var fv := v / 4.0 - rij
			var kol := floori(u / 9.0 + (0.5 if rij & 1 else 0.0))
			var fu := u / 9.0 + (0.5 if rij & 1 else 0.0) - kol
			# een vlecht: elke streng bolt op, en duikt dan achter een staander
			var t := 1.5 + 1.6 * pow(absf(fu - 0.45) * 2.0, 2.0) + (1.5 if fv > 0.74 else (-0.3 if fv < 0.25 else 0.3))
			var k: Array = RIET
			if rij in [3, 4]: k = R.PETROL if posmod(kol + rij, 2) == 0 else RIET      # een band met een andere kleur erdoor gevlochten
			elif rij in [9]: k = R.WIJN if posmod(kol, 2) == 0 else RIET
			if Ruis.punt(kol, rij, 4) < 0.16: t += 0.5
			d.zet(x, y, k, t)
	# de rand: dik, met leer bekleed en met een koord omwonden
	for x in 270:
		var r := M.rand(x + 0.5)
		for y in range(floori(r), floori(r) + 10):
			var v := (y + 0.5 - r) / 10.0
			var t := 1.0 + 3.4 * pow(v, 1.5) + (0.8 if v < 0.06 else 0.0)
			if posmod(x + floori(v * 5.0), 13) == 0: t += 1.7
			elif posmod(x + floori(v * 5.0), 13) == 1: t -= 0.6
			d.zet(x, y, R.LEER, t)
		d.tint(x, floori(r) + 10, 2.4)
		d.tint(x, floori(r) + 11, 1.4)
		d.tint(x, floori(r) + 12, 0.8)
		d.tint(x, floori(r) - 1, 2.0)

static func _vloer(d: Doek) -> void:
	for y in range(260, 360):
		for x in 270:
			var voet := M.voet(x + 0.5)
			if y < voet: continue
			var s := (y + 0.5 - M.VP.y) / 144.0
			var u := (x + 0.5 - M.VP.x) / s + 300.0
			var a := (1.0 - 1.0 / s) * 330.0
			var nr := floori(u / 15.0)
			var fu := (u - nr * 15.0) * s
			var langs := a + Ruis.heel(nr, 2, 5) % 60
			var t := 2.1 + 0.45 * (Ruis.heel(nr, floori(langs / 52.0), 6) % 3 - 1)
			if fu < 1.0: t += 1.9
			elif fu < 2.0: t -= 0.5
			elif fposmod(langs, 52.0) < 1.0: t += 1.6
			elif Ruis.punt(floori(u * 1.2), floori(langs / 6.0), 8) < 0.11: t += 0.5
			if y < voet + 5: t += 1.4 - (y - voet) * 0.28
			d.zet(x, y, R.LICHTHOUT, t)
	# de schaduw van de palen en van de twee touwen, die lang naar links vooraan vallen
	for q: Array in [[86, 290, 20, 360, 4.0], [214, 290, 148, 360, 4.0], [60, 300, 6, 352, 1.4]]:
		var a := Vector2(q[0], q[1])
		var b := Vector2(q[2], q[3])
		for y in range(276, 360):
			for x in 270:
				if y < M.voet(x) + 12.0: continue
				if Vector2(x + 0.5, y + 0.5).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x + 0.5, y + 0.5), a, b)) < q[4]: d.tint(x, y, 1.0)
