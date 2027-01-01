# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in de winkel van de klokkenmaker wat het verhaal kan laten bewegen of openmaken.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const K := preload("klokken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const GLOED := [Color("#FFF8D8"), Color("#FFEFB4"), Color("#FFE08E"), Color("#FACB71"), Color("#EEAF5E"), Color("#D99052")]
const KAST := Color("#9A5F45")

static func _trap(rij: Array, t: float, x: int, y: int) -> Color: return rij[clampi(Vel.trap(t, x, y), 0, rij.size() - 1)]

static func _in_ruit(x: float, y: float) -> bool:
	var q: Array = M.RUIT
	var r: float = (q[2] - q[0]) * 0.5
	if x < q[0] or x > q[2] or y > q[3]: return false
	return y >= q[1] + r or Vector2(x - q[0] - r, y - q[1] - r).length() <= r

## De staande klok. stand: "dicht" (met slinger = -1 tot 1) of "open".
static func staandeklok(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var open: bool = p.get("stand", "dicht") == "open"
	var x := 84.0
	# --- de kast
	v.blok(56, 122, 112, 230, R.NOOT, _nerf(4))
	v.blok(47, 230, 121, 254, R.NOOT, _nerf(4))
	v.blok(53, 236, 115, 250, R.NOOT, _nerf(5))
	v.blok(56, 239, 112, 247, R.NOOT, _nerf(3), {"lijn": false})
	v.blok(50, 226, 118, 231, R.NOOT, 3)
	v.blok(44, 252, 124, 258, R.NOOT, 4, {"rond": 1.0})
	# --- de kap
	v.vh([[50, 46], [52, 38], [62, 34], [70, 26], [84, 20], [98, 26], [106, 34], [116, 38], [118, 46]], R.NOOT, _nerf(5))
	for k: float in [-1.0, 1.0]:
		v.slinger([[x + k * 35, 42], [x + k * 27, 35], [x + k * 18, 24], [x + k * 9, 20], [x + k * 6, 26], [x + k * 11, 28]], 4.4, R.NOOT, 3)
		v.ov(x + k * 9, 24.5, 1.6, 1.6, R.GOUD, 2)
		v.ov(x + k * 34, 36, 2.8, 2.8, R.GOUD, 3, {"bol": true})
	v.vh([[x - 2, 22], [x - 4, 13], [x, 4], [x + 4, 13], [x + 2, 22]], R.GOUD, 3)
	v.blok(46, 42, 122, 48, R.NOOT, 3, {"rond": 1.0})
	v.blok(50, 48, 118, 114, R.NOOT, _nerf(4))
	v.blok(47, 112, 121, 118, R.NOOT, 3, {"rond": 1.0})
	v.blok(51, 118, 117, 123, R.NOOT, 5)
	for k: float in [-1.0, 1.0]:                                             # gedraaide zuiltjes
		var zx := x + k * 30.5
		v.blok(zx - 2.5, 53, zx + 2.5, 108, R.GOUD, func(px: int, py: int) -> int: return 3 + int(posmod(py + px * 2, 7) < 2) * 2 + int(px < zx - 1))
		v.blok(zx - 3.5, 50, zx + 3.5, 54, R.GOUD, 3)
		v.blok(zx - 3.5, 107, zx + 3.5, 111, R.GOUD, 3)
	# --- de wijzerplaat, met erboven een boogje waar de maan langskomt
	v._vorm(Rect2(59, 49, 50, 62), func(q: Vector2) -> bool: return q.x > 60 and q.x < 108 and q.y > 66 and q.y < 110 or q.distance_to(Vector2(84, 67)) < 18.0, R.GOUD, 4, {})
	v._vorm(Rect2(61, 51, 46, 58), func(q: Vector2) -> bool: return q.x > 62 and q.x < 106 and q.y > 68 and q.y < 108 or q.distance_to(Vector2(84, 67)) < 16.0, R.BLAUW, func(px: int, py: int) -> int: return 6 if py < 69 else 5, {"kant": false})
	for q: Array in [[75, 58], [93, 56], [79, 54], [97, 63], [71, 64]]: v.zet(q[0], q[1], R.GOUD, 1)
	v.ov(84.5, 62.5, 5.6, 5.6, R.GOUD, 1, {"bol": true})                      # de maan slaapt
	v.zet(82, 62, R.NOOT, 5); v.zet(83, 63, R.NOOT, 5); v.zet(86, 62, R.NOOT, 5); v.zet(87, 62, R.NOOT, 5); v.zet(84, 65, R.NOOT, 5); v.zet(85, 65, R.NOOT, 5)
	for k: Array in [[65.5, 71.5], [102.5, 71.5], [65.5, 104.5], [102.5, 104.5]]: v.ov(k[0], k[1], 2.4, 2.4, R.GOUD, 3, {"bol": true, "lijn": false})
	v.ov(84.5, 89.5, 20, 20, R.GOUD, 3)
	v.ov(84.5, 89.5, 18, 18, R.PAPIER, 1, {"kant": false})
	for i in 12:
		var q := Vector2(84.5, 89.5) + Vector2.from_angle(i * TAU / 12.0) * 15.0
		v.ov(q.x, q.y, 1.5 if i % 3 == 0 else 1.0, 1.5 if i % 3 == 0 else 1.0, R.BLAUW, 5, {"kant": false, "lijn": false})
	v.ov(84.5, 89.5, 9, 9, R.PAPIER, 2, {"kant": false, "lijn": false})
	K.wijzers(v, 84.5, 89.5, 17.5, -2.35, -0.72, R.NOOT, 8)
	v.ov(84.5, 89.5, 2.0, 2.0, R.GOUD, 2)
	# --- de deur
	if open: _gang(v, p.get("iemand", false))
	else:
		v.blok(60, 127, 108, 224, R.NOOT, _nerf(3))
		v._vorm(Rect2(62, 129, 44, 93), func(q: Vector2) -> bool: return _in_ruit(q.x + (1.6 if q.x < x else -1.6), q.y + (1.6 if q.y < 150 else -1.6)), R.GOUD, 3, {})
		_ruit(v, float(p.get("slinger", 0.0)))
		v.ov(105.5, 176.5, 1.7, 2.4, R.GOUD, 1)
	v.omlijn(7)
	return v.plaat(M.KLOK, Kamer.licht)

static func _nerf(t: int) -> Callable:
	return func(x: int, y: int) -> int: return t + int(Ruis.punt(x, floori(y / 9.0), 5) < 0.13)

## Wat je door de ruit ziet: licht, twee gewichten, de slinger, en onderin het begin van een trap.
static func _ruit(v: Vel, slinger: float) -> void:
	var bol := Vector2(84.0 + slinger * 9.0, 190.0 - absf(slinger) * 1.6)
	for y in range(M.RUIT[1], M.RUIT[3] + 1):
		for x in range(M.RUIT[0], M.RUIT[2] + 1):
			if not _in_ruit(x + 0.5, y + 0.5): continue
			var q := Vector2(x + 0.5, y + 0.5)
			var k := _trap(GLOED, 0.1 + 5.2 * Vector2((q.x - 84.0) / 34.0, (q.y - 196.0) / 74.0).length(), x, y)
			if y > 200:                                                       # de trap
				var tree := floori((y - 200) / 6.0)
				if absf(q.x - 84.0) < 8.0 + tree * 4.0: k = GLOED[2] if (y - 200) % 6 > 1 else GLOED[4]
				elif y > 203: k = GLOED[4]
			for g: Array in [[73.0, 158.0], [95.0, 168.0]]:                    # de gewichten aan hun kettingen
				if absf(q.x - g[0]) < 0.6 and q.y < g[1] and y % 3 != 0: k = Color("#A0654A")
				if absf(q.x - g[0]) < 3.4 and q.y > g[1] and q.y < g[1] + 15: k = Color("#B87A4E") if q.x > g[0] + 1 else Color("#8C5544")
			var af := Vel.tot_lijn(q, [[84.0, 128.0], [bol.x, bol.y]])
			if af < 1.0: k = Color("#8C5544")
			var d := q.distance_to(bol)
			if d < 8.6: k = Color("#7C4A3E") if d > 7.5 else (Color("#FFE9A0") if (q - bol - Vector2(2, -2.4)).length() < 2.6 else Color("#E9A94E") if d < 5.2 else Color("#C98443"))
			if (x + y * 2) % 61 < 3 and y < 176: k = k.lerp(Color.WHITE, 0.45)   # glans
			v.kleur(x, y, k)

## De deur staat open: binnen is het veel dieper dan het kan. Een gang van boog achter boog, met lichtjes, en heel achterin nog een deur.
static func _gang(v: Vel, iemand := false) -> void:
	var m := Vector2(84.5, 184.0)
	for y in range(128, 224):
		for x in range(61, 108):
			var q := Vector2(x + 0.5, y + 0.5) - m
			# hoe ver weg is wat je hier ziet? 1 = vooraan, 0 = oneindig ver
			var onder := q.y / 40.0
			var boog := Vector2(q.x / 23.5, minf(0.0, q.y + 32.0 * absf(q.x) * 0.0) / 56.0)
			var wand := maxf(absf(boog.x), 0.0) if q.y > -20.0 * maxf(absf(q.x) / 23.5, 0.2) else pow(pow(absf(q.x) / 23.5, 2.6) + pow(absf(q.y) / 56.0, 2.6), 1.0 / 2.6)
			var diep := maxf(onder, wand)
			if diep > 1.0: diep = 1.0
			var k: Color
			if diep < 0.17:                                                   # de deur achterin, op een kier, met nog meer licht
				k = Color("#FFFBE6") if absf(q.x - 1.0) < 1.6 and q.y > -7 and q.y < 7 else Color("#B87A4E")
			else:
				var ver := log(1.0 / diep) / log(1.34)                        # het hoeveelste stuk gang
				var stuk := floori(ver)
				var t := 4.6 - ver * 0.62
				if onder >= wand: t += -0.7 if fposmod(ver * 3.0, 1.0) > 0.16 else 0.9      # de vloer: planken
				elif ver - stuk < 0.24: t += 1.3                                # een rib
				k = _trap(GLOED + [KAST, Color("#7C4A3E")], t, x, y)
			v.kleur(x, y, k)
	for i in 4:                                                            # kleine lampjes aan de ribben, steeds verder weg
		var s := pow(1.34, -(i + 0.6))
		for k: float in [-1.0, 1.0]:
			var q := m + Vector2(k * 23.5 * s * 0.86, -30.0 * s)
			v.ov(q.x, q.y, 2.3 * s + 0.5, 2.8 * s + 0.5, R.GOUD, 0, {"kant": false, "lijn": false})
			v.kleur(int(q.x), int(q.y), Color("#FFFDF0"))
	if iemand:                                                              # heel ver weg loopt iemand met een lantaarn, en hij steekt zijn hand op
		var d := {"kant": false, "lijn": false}
		v.ov(85.5, 181.5, 2.9, 2.9, R.NOOT, 6, d)
		v.vh([[83.2, 177], [84.2, 173.6], [85.2, 178.6]], R.NOOT, 6, d); v.vh([[85.8, 178.6], [87, 173.6], [88, 177.4]], R.NOOT, 6, d)
		v.vh([[83, 184], [88, 184], [89.4, 193], [81.8, 193]], R.NOOT, 6, d)
		v.st([[83.4, 185.4], [80, 180]], 1.4, R.NOOT, 6, d)
		v.st([[88, 186], [91.4, 187.4]], 1.3, R.NOOT, 6, d)
		v.ov(92, 190, 2.2, 2.6, R.GOUD, 1, d)
		v.kleur(91, 189, Color("#FFFDF0")); v.kleur(91, 190, Color("#FFFDF0"))
	# de deur zelf, naar links opengeklapt
	v.vh([[60, 127], [44, 122], [44, 232], [60, 224]], R.NOOT, _nerf(4))
	v.vh([[57, 136], [48, 134], [48, 223], [57, 218]], R.GOUD, 4)
	v.vh([[56, 139], [49, 137], [49, 220], [56, 215]], R.LOOD, func(x: int, y: int) -> int: return 3 - int((x + y) % 23 < 4) * 2)
	v.ov(46, 178, 1.5, 2.4, R.GOUD, 2)

## De schaduw van de slinger in de plas licht op de vloer.
static func slingerschaduw(p := {}) -> Art.Plaat:
	var s: float = p.get("slinger", 0.0)
	var img := Image.create_empty(200, 110, false, Image.FORMAT_RGBA8)
	for y in 110:
		for x in 200:
			var wx := x + 20.0
			var wy := y + 256.0
			if Kamer.plas(wx, wy) < 0.25: continue
			var d := wy - 256.0
			var mid := 84.0 + d * 0.34 + s * (4.0 + d * 0.36)
			var bol := Vector2((wx - (84.0 + 52 * 0.34 + s * 22.7)) / 17.0, (wy - 308.0) / 6.5).length()
			if bol < 1.0 or (absf(wx - mid) < 1.4 + d * 0.014 and wy < 304.0):
				if bol > 0.86 and (x + y) % 2 == 0: continue
				img.set_pixel(x, y, Color("#5E3F48", 0.42))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x + 20 - M.KLOK.x, r.position.y + 256 - M.KLOK.y)

## De koekoeksklok. stand: "dicht", "uit" (de koekoek), "muis" (die woont daar eigenlijk).
static func koekoek(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.KOEKOEK)
	var stand: String = p.get("stand", "dicht")
	for q: Array in [[-8.0, 30.0], [8.0, 38.0]]:                             # dennenappels aan kettinkjes
		for y in range(int(m.y) + 14, int(m.y + q[1])): if y % 3 != 0: v.zet(int(m.x + q[0]), y, R.GOUD, 4)
		v.ov(m.x + q[0] + 0.5, m.y + q[1] + 4, 2.8, 5.0, R.NOOT, func(px: int, py: int) -> int: return 3 + int((px + py) % 3 == 0) * 2)
	var s: float = p.get("slinger", 0.0)
	v.st([[m.x, m.y + 14], [m.x + s, m.y + 26]], 1.0, R.GOUD, 4)
	v.blad(m.x + s, m.y + 24, m.x + s, m.y + 33, 3.4, 0.0, R.GROEN, 3)
	v.blok(m.x - 15, m.y - 20, m.x + 15, m.y + 14, R.HOUT, func(px: int, _y: int) -> int: return 4 + int(posmod(px, 6) == 0))
	v.blok(m.x - 18, m.y + 12, m.x + 18, m.y + 16, R.NOOT, 4, {"rond": 1.0})
	v.vh([[m.x - 23, m.y - 16], [m.x, m.y - 40], [m.x + 23, m.y - 16], [m.x + 19, m.y - 13], [m.x, m.y - 32], [m.x - 19, m.y - 13]], R.ROOD, func(px: int, py: int) -> int: return 3 + int(posmod(px + py, 5) == 0) + int(px < m.x))
	v.vh([[m.x - 15, m.y - 17], [m.x, m.y - 32], [m.x + 15, m.y - 17]], R.HOUT, 4, {"lijn": false})
	for k: float in [-1.0, 1.0]:
		v.blad(m.x + k * 1, m.y - 38, m.x + k * 9, m.y - 48, 3.0, 1.0 * k, R.GROEN, 3)
		v.blad(m.x + k * 16, m.y + 8, m.x + k * 24, m.y + 17, 3.0, 1.0, R.GROEN, 3)
	v.ov(m.x, m.y - 40, 3.0, 3.0, R.GOUD, 3, {"bol": true})
	# het deurtje
	v.blok(m.x - 6, m.y - 24, m.x + 6, m.y - 11, R.NOOT, 8, {"kant": false, "rond": 2.0})
	if stand == "dicht":
		v.blok(m.x - 5, m.y - 23, m.x + 5, m.y - 12, R.BLAUW, 4, {"rond": 1.6})
		v.zet(int(m.x) + 2, int(m.y) - 17, R.GOUD, 1)
		for y in range(int(m.y) - 23, int(m.y) - 12): v.tint(int(m.x) - 1, y, 2)
	else:
		for k: float in [-1.0, 1.0]: v.vh([[m.x + k * 6, m.y - 23], [m.x + k * 10, m.y - 25], [m.x + k * 10, m.y - 10], [m.x + k * 6, m.y - 12]], R.BLAUW, 4)
	v.ov(m.x + 0.5, m.y + 2.5, 10.0, 10.0, R.NOOT, 4)
	K.plaat(v, m.x + 0.5, m.y + 2.5, 8.2, float(p.get("a", 0.5)), float(p.get("b", -1.57)))
	if stand == "uit":
		v.st([[m.x, m.y - 14], [m.x, m.y - 10]], 1.4, R.GOUD, 3)
		v.vh([[m.x - 9, m.y - 15], [m.x - 14, m.y - 21], [m.x - 5, m.y - 20]], R.GEELV, 4)
		v.ov(m.x, m.y - 16, 7.0, 6.2, R.GEELV, 2, {"bol": true})
		v.ov(m.x + 1, m.y - 23, 5.4, 5.0, R.GEELV, 2, {"bol": true})
		v.vh([[m.x + 1, m.y - 30], [m.x - 1, m.y - 27], [m.x + 4, m.y - 27]], R.KOPER, 3)
		v.vh([[m.x + 2, m.y - 23], [m.x + 9, m.y - 25], [m.x + 4, m.y - 21]], R.KOPER, 3)
		v.vh([[m.x + 2, m.y - 21], [m.x + 8, m.y - 18], [m.x + 3, m.y - 19]], R.KOPER, 4)
		for k: int in [-2, 3]: v.blok(m.x + k - 1, m.y - 25, m.x + k + 1, m.y - 22.5, R.NOOT, 9, {"kant": false, "lijn": false})
		v.ov(m.x - 3, m.y - 15, 3.6, 2.8, R.GEELV, 4, {"lijn": false})
	elif stand == "muis":
		v.ov(m.x, m.y - 15, 5.4, 5.6, R.LOOD, 2, {"bol": true})
		for k: float in [-1.0, 1.0]:
			v.ov(m.x + k * 4.6, m.y - 23.5, 3.2, 3.2, R.LOOD, 2)
			v.ov(m.x + k * 4.6, m.y - 23.2, 1.7, 1.7, R.ROZE, 2, {"kant": false, "lijn": false})
			v.blok(m.x + k * 2.2 - 1, m.y - 18, m.x + k * 2.2 + 1, m.y - 15.5, R.NOOT, 9, {"kant": false, "lijn": false})
		v.ov(m.x, m.y - 13.4, 1.4, 1.0, R.ROZE, 3, {"kant": false, "lijn": false})
		v.blok(m.x - 6, m.y - 11.5, m.x + 6, m.y - 9.5, R.HOUT, 2)
		for k: float in [-3.0, 3.0]: v.ov(m.x + k, m.y - 11.5, 1.6, 1.2, R.ROZE, 2)
	v.omlijn()
	return v.plaat(M.KOEKOEK, Kamer.licht)

## De inktvisklok: zijn ogen gaan heen, zijn armen gaan terug. kant = -1 tot 1.
static func inktvis(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.INKTVIS)
	var s: float = p.get("kant", 0.0)
	for i in 6:                                                              # zes armen, de buitenste slaan het verst uit
		var x := (i - 2.5) * 4.6
		var l: float = 24.0 + [4.0, 9.0, 13.0, 11.0, 8.0, 3.0][i]
		var k := -s * (3.0 + absf(x) * 0.16)
		v.slinger([[m.x + x * 0.8, m.y + 8], [m.x + x * 1.1 + k * 0.3, m.y + 15], [m.x + x * 1.15 + k, m.y + l * 0.72], [m.x + x * 1.2 + k * 1.3 + (2.6 if i % 2 else -2.6), m.y + l]], 3.6, R.PAARS, 3 + int(i % 2 == 0))
	v.ov(m.x, m.y - 7, 14.5, 16, R.PAARS, 3, {"bol": true})
	v.ov(m.x, m.y + 6, 12, 7.5, R.PAARS, 3, {"bol": true, "lijn": false})
	for q: Array in [[-9, -17], [10, -14], [7, -20]]: v.ov(m.x + q[0], m.y + q[1], 1.6, 1.3, R.PAARS, 1, {"kant": false, "lijn": false})
	for k: float in [-1.0, 1.0]:
		v.ov(m.x + k * 6, m.y + 5, 4.0, 4.2, R.PAPIER, 0, {"kant": false})
		v.ov(m.x + k * 6 + s * 1.9, m.y + 5.4, 1.7, 2.4, R.NOOT, 9, {"kant": false, "lijn": false})
		v.ov(m.x + k * 10.4, m.y + 10, 1.8, 1.2, R.ROZE, 2, {"kant": false, "lijn": false})
	v.slinger([[m.x - 2.4, m.y + 10.6], [m.x, m.y + 11.6], [m.x + 2.4, m.y + 10.6]], 1.0, R.NOOT, 7, {"kant": false, "lijn": false})
	v.ov(m.x + 0.5, m.y - 9.5, 9.4, 9.4, R.GOUD, 3)
	K.plaat(v, m.x + 0.5, m.y - 9.5, 7.8, 2.2, -0.9)
	v.omlijn()
	return v.plaat(M.INKTVIS, Kamer.licht)

## De uil heeft twee klokken als ogen, en ze zijn het nooit eens. beeld 0 tot 3: de wijzers draaien.
static func uil(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.UIL)
	var d: float = int(p.get("beeld", 0)) * TAU / 7.0
	v.st([[m.x - 18, m.y + 19], [m.x + 18, m.y + 17]], 3.4, R.NOOT, 4)
	v.blad(m.x + 16, m.y + 17, m.x + 23, m.y + 11, 2.6, 0.6, R.GROEN, 3)
	v.ov(m.x, m.y + 2, 14.5, 17, R.POT, 4, {"bol": true})
	for k: float in [-1.0, 1.0]:
		v.vh([[m.x + k * 5, m.y - 12], [m.x + k * 14, m.y - 21], [m.x + k * 13, m.y - 8]], R.POT, 4)
		v.ovs(m.x + k * 13, m.y + 6, 4.0, 10.0, k * -14, R.POT, 5)
		for i in 3: v.st([[m.x + k * 5 + (i - 1) * 2.2, m.y + 17], [m.x + k * 5 + (i - 1) * 2.2, m.y + 20]], 1.8, R.GOUD, 3)
	v.ov(m.x, m.y + 9, 8.0, 8.4, R.ROOM, 2, {"kant": false, "lijn": false})
	for i in 3: for j in 3: v.st([[m.x - 5 + j * 4 + i % 2, m.y + 5 + i * 3.6], [m.x - 4 + j * 4 + i % 2, m.y + 6 + i * 3.6]], 1.0, R.POT, 4, {"kant": false, "lijn": false})
	for k: float in [-1.0, 1.0]:
		v.ov(m.x + k * 7 + 0.5, m.y - 6.5, 7.6, 7.6, R.GOUD, 3)
		K.plaat(v, m.x + k * 7 + 0.5, m.y - 6.5, 6.0, 1.1 + k * (0.9 + d), -2.0 + k * (0.6 + d * 2.0))
	v.vh([[m.x - 2, m.y - 3], [m.x + 3, m.y - 3], [m.x + 0.5, m.y + 3]], R.KOPER, 2)
	v.omlijn()
	return v.plaat(M.UIL, Kamer.licht)

static func _tand(v: Vel, m: Vector2, r: float, n: int, draai: float, rij: Array, toon: int) -> void:
	v._vorm(Rect2(m.x - r - 3, m.y - r - 3, r * 2 + 6, r * 2 + 6), func(q: Vector2) -> bool:
		var d := (q - m).length()
		if d > r + 2.4: return false
		if d > r: return fposmod((q - m).angle() / TAU * n + draai, 1.0) < 0.55
		if d > r * 0.72 or d < r * 0.26: return true
		var h := fposmod((q - m).angle() / TAU * 5.0 + draai * 5.0 / n, 1.0)
		return minf(h, 1.0 - h) * d * TAU / 5.0 < 1.5, rij, toon, {})
	v.ov(m.x, m.y, 1.5, 1.5, R.NOOT, 7, {"kant": false, "lijn": false})

## Een klok zonder kast: drie tandwielen die in elkaar grijpen. beeld 0 tot 3 = een kwart tand verder.
static func tandwiel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.TANDWIEL)
	var d: float = int(p.get("beeld", 0)) * 0.25
	v.blok(m.x - 20, m.y - 4, m.x + 20, m.y, R.NOOT, 3, {"rond": 1.0})
	for k: float in [-15.0, 13.0]: v.blok(m.x + k, m.y - 40, m.x + k + 2.6, m.y - 3, R.GOUD, 4)
	v.blok(m.x - 17, m.y - 42, m.x + 18, m.y - 39, R.GOUD, 3)
	_tand(v, m + Vector2(-5, -19.5), 12.0, 16, d, R.GOUD, 3)
	_tand(v, m + Vector2(11, -31), 6.0, 8, -d + 0.3, R.KOPER, 3)
	_tand(v, m + Vector2(12, -12.5), 5.0, 7, -d + 0.1, R.IJZER, 2)
	v.omlijn()
	return v.plaat(M.TANDWIEL, Kamer.licht)

## De loep op zijn arm. wat: "tand" (een piepklein tandwieltje, heel groot) of "mier" (die kijkt terug).
static func loep(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LOEP)
	v.ov(m.x + 14, m.y - 1.5, 9, 3.2, R.IJZER, 3)
	v.st([[m.x + 14, m.y - 3], [m.x + 19, m.y - 17], [m.x + 9, m.y - 25]], 2.4, R.GOUD, 4)
	v.ov(m.x + 19, m.y - 17, 2.2, 2.2, R.GOUD, 2, {"bol": true})
	var c := Vector2(m.x - 3, m.y - 20)
	v.ov(c.x, c.y, 15, 15, R.GOUD, 3)
	v.ov(c.x, c.y, 12.6, 12.6, R.BLAUW, 1, {"kant": false})
	var in_ := Vel.new(270, 360)
	if p.get("wat", "tand") == "tand":
		in_.ov(c.x, c.y, 13, 13, R.HOUT, 2, {"kant": false})
		_tand(in_, c + Vector2(-2, 3), 8.6, 9, 0.2, R.GOUD, 2)
		_tand(in_, c + Vector2(10, -8), 6.0, 7, 0.6, R.KOPER, 3)
	else:
		in_.ov(c.x, c.y, 13, 13, R.HOUT, 1, {"kant": false})
		for k: float in [-1.0, 1.0]:
			in_.slinger([[c.x + k * 3, c.y - 4], [c.x + k * 6, c.y - 10], [c.x + k * 11, c.y - 11]], 1.6, R.POT, 6)
			in_.ov(c.x + k * 10.5, c.y - 11, 1.7, 1.7, R.POT, 5)
		in_.ov(c.x, c.y + 3, 10, 9, R.POT, 4, {"bol": true})
		for k: float in [-1.0, 1.0]:
			in_.ov(c.x + k * 4.6, c.y + 1, 3.6, 4.0, R.PAPIER, 0, {"kant": false})
			in_.ov(c.x + k * 4.2, c.y + 1.6, 1.8, 2.4, R.NOOT, 9, {"kant": false, "lijn": false})
			in_.zet(int(c.x + k * 4.2), int(c.y), R.PAPIER, 0)
		in_.st([[c.x - 2, c.y + 8], [c.x, c.y + 9], [c.x + 2.4, c.y + 8]], 1.1, R.POT, 7, {"kant": false, "lijn": false})
	for y in range(int(c.y) - 13, int(c.y) + 14):
		for x in range(int(c.x) - 13, int(c.x) + 14):
			var q := Vector2(x + 0.5, y + 0.5)
			if q.distance_to(c) > 12.4 or not in_.vol(x, y): continue
			var i := y * 270 + x
			v.zet(x, y, in_._rijen[in_._rij[i]], in_._toon[i] - int(q.distance_to(c + Vector2(4, -4)) < 4.0) + int(q.distance_to(c) > 11.2))
	for q: Array in [[-7, -6], [-6, -7], [-5, -8], [-8, -4], [-4, -8]]: v.zet(int(c.x) + q[0], int(c.y) + q[1], R.PAPIER, -2)
	v.omlijn()
	return v.plaat(M.LOEP, Kamer.licht)

## De zandloper. beeld 0: net omgedraaid, 1: halverwege, 2: leeg.
static func zandloper(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.ZANDLOPER)
	var n: int = p.get("beeld", 0)
	var half := func(y: float) -> float:                                     # hoe breed het glas is, op hoogte y boven het voetstuk
		var u := absf(y - 17.0) / 13.0
		return 1.1 + 7.2 * sqrt(clampf(u, 0.0, 1.0)) if u < 0.9 else 8.0
	v.blok(m.x - 11, m.y - 4, m.x + 11, m.y, R.ROOD, 4, {"rond": 1.0})
	v.blok(m.x - 11, m.y - 36, m.x + 11, m.y - 32, R.ROOD, 3, {"rond": 1.0})
	v._vorm(Rect2(m.x - 9, m.y - 31, 18, 27), func(q: Vector2) -> bool:
		var y := m.y - q.y
		return y > 4 and y < 32 and absf(q.x - m.x) <= half.call(y), R.BLAUW, 2, {"kant": false})
	var vol: float = [0.92, 0.5, 0.0][n]
	for y in range(5, 31):
		for x in range(-9, 9):
			if absf(x + 0.5) > half.call(y + 0.5) - 1.0: continue
			var zand := y > 17 and y - 17 < vol * 12.0 - absf(x + 0.5) * 0.12 * (1.0 if n == 1 else 0.0) or y < 17 and y - 4 < (1.0 - vol) * 10.0 - absf(x + 0.5) * 0.5 + 1.5
			if n < 2 and absf(x + 0.5) < 0.6 and y < 18: zand = true
			if zand: v.zet(int(m.x) + x, int(m.y) - y - 1, R.GOUD, 2 + int(x < -3) + int(Ruis.punt(x, y, 4) < 0.2))
	for k: float in [-1.0, 1.0]: v.blok(m.x + k * 9.5 - 1, m.y - 33, m.x + k * 9.5 + 1, m.y - 3, R.ROOD, 4)
	for i in 7: v.zet(int(m.x) + 4, int(m.y) - 29 + i, R.PAPIER, -1)
	v.omlijn()
	return v.plaat(M.ZANDLOPER, Kamer.licht)

## Het gordijn voor de nis. stand: "dicht", "kier" of "open".
static func gordijn(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var stand: String = p.get("stand", "dicht")
	var rechts: float = {"dicht": 43.0, "kier": 32.0, "open": 13.0}[stand]
	var n: int = {"dicht": 5, "kier": 5, "open": 4}[stand]
	for y in range(104, M.GORDIJN.y + 1):
		var t := (y - 104) / float(M.GORDIJN.y - 104)
		var r := rechts + sin(t * 5.0 + 1.0) * 1.0 + (0.0 if stand != "open" else (3.0 * absf(t - 0.55) * 2.0 - 2.0))
		for x in range(0, int(r)):
			var u := x / r * n + sin(t * 3.0 + x * 0.06) * 0.14
			var plooi := 0.5 + 0.5 * cos(u * TAU)
			var toon := 2 + int(plooi < 0.66) + int(plooi < 0.34) + int(plooi < 0.1) - int(plooi > 0.94)
			if y > M.GORDIJN.y - 7:                                           # de zoom: een gouden band met franje
				if y < M.GORDIJN.y - 4: v.zet(x, y, R.GOUD, toon)
				elif (x + y / 3) % 2 == 0 or y < M.GORDIJN.y - 2: v.zet(x, y, R.GOUD, toon)
				continue
			if posmod(y - 104, 17) == 8 and posmod(int(u * 4.0), 4) == 1 and plooi < 0.9: toon -= 2      # kleine geweven sterretjes
			v.zet(x, y, R.FLUWEEL, toon)
	if stand == "open": v.blok(0, 176, 13, 180, R.GOUD, 3)
	# de roede, met ringen
	v.blok(0, 98, 47, 101, R.GOUD, 3)
	v.ov(48, 99.5, 3.2, 3.2, R.GOUD, 2, {"bol": true})
	for i in n + 1:
		var x := 2.0 + i * (rechts - 5.0) / n
		v.ov(x, 101.5, 2.0, 3.2, R.GOUD, 3)
		v.zet(int(x), 102, R.NOOT, 7)
	v.omlijn(8)
	return v.plaat(M.GORDIJN, Kamer.licht)

## De lamp boven de werkbank.
static func lamp(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LAMP)
	v.blok(m.x - 0.5, 0, m.x + 0.5, m.y - 20, R.NOOT, 7, {"kant": false})
	v.blok(m.x - 3, m.y - 23, m.x + 3, m.y - 16, R.GOUD, 3)
	v.vh([[m.x - 4, m.y - 17], [m.x + 4, m.y - 17], [m.x + 11, m.y - 11], [m.x + 18, m.y], [m.x - 18, m.y], [m.x - 11, m.y - 11]], R.KOPER, func(x: int, y: int) -> int: return 4 if x < m.x - 7 - (y - m.y + 17) * 0.3 else 2 if x > m.x + 2 and x < m.x + 7 + (y - m.y + 17) * 0.2 else 3)
	for x in range(int(m.x) - 17, int(m.x) + 17): v.kleur(x, int(m.y), Color("#FFF3C4"))
	for x in range(int(m.x) - 5, int(m.x) + 5): v.kleur(x, int(m.y) + 1, Color("#FFF9E2"))
	for x in range(int(m.x) - 3, int(m.x) + 3): v.kleur(x, int(m.y) + 2, Color("#FFF3C4"))
	v.omlijn()
	return v.plaat(M.LAMP, func(x: int, y: int) -> float: return Kamer.licht(x, y) + 0.6)

## Stofjes die in het licht dwarrelen. beeld 0 tot 7.
static func stof(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var k: int = p.get("beeld", 0)
	for i in 26:
		var x := 50.0 + Ruis.punt(i, 1, 9) * 92.0 + sin((k + i * 3) * TAU / 8.0) * 2.0
		var y := 236.0 + fposmod(Ruis.punt(i, 2, 9) * 84.0 - k * 1.5 * (1 + i % 2), 84.0)
		if Kamer.plas(x, maxf(y, 262.0)) < 0.2 and y > 262 or Ruis.punt(i, k / 2, 4) < 0.35: continue
		img.set_pixel(int(x), int(y), Color("#FFF3C4", 0.8 if i % 3 else 0.5))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 84, r.position.y - 300)

## Een wijzer van `a`, `lang` pixels ver in richting `hoek` (radialen). Bij `a` zit de ring.
static func _wijzer(v: Vel, a: Vector2, hoek: float, lang: float, toon := 4) -> void:
	var d := Vector2.from_angle(hoek)
	var n := d.orthogonal()
	var op := func(l: float, w: float) -> Array: return [a.x + d.x * l + n.x * w, a.y + d.y * l + n.y * w]
	v.vh([op.call(4.0, -2.4), op.call(lang * 0.62, -1.5), op.call(lang * 0.62, 1.5), op.call(4.0, 2.4)], R.BLAUW, toon)
	v.vh([op.call(lang * 0.56, 0.0), op.call(lang * 0.68, -4.8), op.call(lang * 0.80, -3.4), op.call(lang, 0.0), op.call(lang * 0.80, 3.4), op.call(lang * 0.68, 4.8)], R.BLAUW, toon)
	var g: Array = op.call(lang * 0.71, 0.0)
	v.ov(g[0], g[1], 1.9, 1.9, R.NOOT, 8, {"kant": false, "lijn": false})
	v.ov(a.x, a.y, 5.6, 5.6, R.BLAUW, toon)
	v.ov(a.x, a.y, 2.8, 2.8, R.NOOT, 8, {"kant": false})

## De wijzers van de grote klok achter het gordijn. Ze staan en liggen gewoon ergens in de winkel. welke: 0 = de kleine, 1 = de grote.
static func wijzer(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var groot: bool = int(p.get("welke", 0)) == 1
	if groot: _wijzer(v, Vector2(M.WIJZER2) + Vector2(5, 0), -0.05, 66.0)
	else: _wijzer(v, Vector2(M.WIJZER1) + Vector2(0, -6), -1.48, 46.0)
	v.omlijn()
	return v.plaat(M.WIJZER2 if groot else M.WIJZER1, Kamer.licht)

## Zo zitten ze op de grote klok. aantal: 1 (alleen de kleine) of 2. Je ziet ze alleen door de nis.
static func wijzers_op(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.ZONDER
	if int(p.get("aantal", 2)) == 2: _wijzer(v, m, -1.30, 56.0)
	_wijzer(v, m, 1.95, 40.0)
	v.ov(m.x, m.y, 4.0, 4.0, R.GOUD, 2, {"bol": true})
	v.omlijn()
	for y in 360: for x in range(M.NIS[2], 120): v.wis(x, y)
	return v.plaat(Vector2i(20, 240), Kamer.licht)
