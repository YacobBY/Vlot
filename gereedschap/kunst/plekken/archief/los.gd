# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in het archief wat los is: de drie laden, de ladder, het bord boven de boog, de koperen schildpad, het bureau met zijn lamp, de stoel, de dozen, het kaartje en het stof in de zon.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _vlak(l: float) -> Callable: return func(_x: int, _y: int) -> float: return l

static func midden(q: Array) -> Vector2i: return Vector2i((q[0] + q[2]) / 2, (q[1] + q[3]) / 2)

## Een lade. nr 1 tot 3; stand "dicht", "open" (rijen kaartjes), "vliegt" (er springen er een paar uit), "muis" (er woont iemand) of "leest" (die nu zit te lezen, met een brilletje op).
static func lade(p := {}) -> Art.Plaat:
	var q: Array = M.lade(int(p.nr) - 1)
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	var x0: int = q[0]
	var y0: int = q[1]
	if stand == "dicht":
		for y in range(y0, q[3]): for x in range(x0, q[2]):
			var g := Zaal.grote_lade(x - x0, y - y0, Ruis.heel(x0, y0, 5))
			v.zet(x, y, g[0], g[1])
		return v.plaat(midden(q), func(x: int, y: int) -> float: return Zaal.licht(x, y))
	for y in range(q[3], q[3] + 13): for x in range(x0 - 4, q[2] - 1): v.zet(x, y, R.NOOT, 8 if y < q[3] + 9 else 7)      # de schaduw eronder
	for y in range(y0, y0 + 11): for x in range(x0, q[2]): v.zet(x, y, R.NOOT, 8)
	for i in 4:                                                                          # de kaartjes: rijtjes achter elkaar, met hier en daar een tabje
		for x in range(x0 + 2, q[2] - 2):
			var hoog := int(Ruis.heel(x / 5, i, int(p.nr)) % 4 == 0) * 2
			for j in 4 + hoog: v.zet(x, y0 + 1 + i * 3 + 3 - j, R.PAPIER if j < 4 + hoog - 1 or hoog == 0 else [R.ROOD, R.PETROL, R.GOUD][Ruis.heel(x / 5, i, 9) % 3], 3 - i / 2 + int(j == 0) * 3)
	if stand in ["muis", "leest"]: _muis(v, Vector2(x0 + 14, y0 + 9))
	if stand == "leest":
		for kant: int in [-1, 1]: for a in 12:                                          # een brilletje
			var q_ := Vector2(x0 + 14 + kant * 3.2, y0 + 6.6) + Vector2.RIGHT.rotated(TAU * a / 12.0) * 2.7
			v.zet(floori(q_.x), floori(q_.y), R.GOUD, 2)
		v.vh([[x0 + 5, y0 + 9], [x0 + 23, y0 + 8], [x0 + 24, y0 + 16], [x0 + 6, y0 + 17]], R.PAPIER, 1)
		for i in 2: for x in range(x0 + 8, x0 + 20 - i * 4): v.zet(x, y0 + 11 + i * 2, R.PAPIER, 5)
	for y in range(y0 + 11, y0 + 30): for x in range(x0 - 2, q[2] + 2):
		var g := Zaal.grote_lade(clampi(roundi((x - x0 + 2) * 27.0 / 31.0), 0, 27), clampi(y - y0 - 11, 0, 17), 1)
		v.zet(x, y, g[0], g[1] - 1)
	v.omlijn(7)
	if stand == "vliegt":
		for k: Array in [[2, -18, -0.5], [14, -27, 0.2], [25, -15, 0.7], [9, -8, 1.2]]: _kaart(v, Vector2(x0 + k[0], y0 + k[1]), k[2], 1.0)
	return v.plaat(midden(q), func(x: int, y: int) -> float: return minf(1.4, Zaal.licht(x, y)))

static func _muis(v: Vel, m: Vector2) -> void:
	for kant: int in [-1, 1]:
		v.ov(m.x + kant * 5.4, m.y - 8, 3.8, 3.8, R.KAFT, 5)
		v.ov(m.x + kant * 5.2, m.y - 7.6, 2.0, 2.2, R.ROZE, 3, {"lijn": false, "kant": false})
	v.ov(m.x, m.y - 2, 7.0, 6.4, R.KAFT, 4, {"bol": true})
	for kant: int in [-1, 1]: v.blok(m.x + kant * 2.6 - 1, m.y - 4, m.x + kant * 2.6 + 1, m.y - 1, R.NOOT, 9, {"kant": false, "lijn": false})
	v.zet(int(m.x), int(m.y), R.ROZE, 4); v.zet(int(m.x) - 1, int(m.y), R.ROZE, 4)

## Een kaartje met streepjes, gedraaid; `plat` onder 1: je ziet het schuin.
static func _kaart(v: Vel, m: Vector2, hoek: float, plat: float) -> void:
	var a := Vector2.RIGHT.rotated(hoek) * 6.5
	var b := Vector2.DOWN.rotated(hoek) * 4.6 * plat
	v.vh([[m.x - a.x - b.x, m.y - a.y - b.y], [m.x + a.x - b.x, m.y + a.y - b.y], [m.x + a.x + b.x, m.y + a.y + b.y], [m.x - a.x + b.x, m.y - a.y + b.y]], R.PAPIER, 1)
	if plat > 0.4: for i in 3: for k in range(-4, 4 - i * 2): 
		var q := m + a * (k / 6.5) + b * ((i - 1) * 0.5)
		v.zet(floori(q.x), floori(q.y), R.ROOD if i == 0 else R.PAPIER, 4 if i == 0 else 5)

## Het kaartje dat naar beneden dwarrelt: drie beeldjes.
static func kaartje(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	_kaart(v, Vector2(M.KAARTJE) + [Vector2(0, 0), Vector2(4, 2), Vector2(-3, 3)][k], [-0.25, 0.5, -0.75][k], [1.0, 0.34, 0.7][k])
	v.omlijn(6)
	return v.plaat(M.KAARTJE, _vlak(0.4))

## De ladder aan de rail, met wieltjes. Hij staat links; rechts is dezelfde plaat, M.LADDER_RECHTS pixels verder.
static func ladder(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.LADDER
	for y in range(M.RAIL + 12, m.y - 10, 11): v.blok(m.x - 9, y, m.x + 9, y + 3, R.HOUT, 2)
	for kant: int in [-1, 1]:
		var x: float = m.x + kant * 10.0
		v.blok(x - 2, M.RAIL + 1, x + 2, m.y - 5, R.HOUT, func(xx: int, y: int) -> int: return 1 + int(xx < x - 1) * 2 + int(Ruis.punt(xx, y / 13, 4) < 0.2))
		v.slinger([[x, M.RAIL + 6], [x - 3, M.RAIL - 1], [x, M.RAIL - 4], [x + 3, M.RAIL - 1]], 2.0, R.GOUD, 3)
		v.ov(x, m.y - 3, 3.6, 3.6, R.IJZER, 4, {"bol": true})
		v.ov(x, m.y - 3, 1.2, 1.2, R.GOUD, 2, {"kant": false, "lijn": false})
	v.omlijn(7)
	return met_schaduw(v.plaat(m, func(x: int, y: int) -> float: return minf(1.6, Zaal.licht(x, y))), -5, 3)

## Dezelfde plaat met zijn eigen schaduw erachter, voor iets dat langs een wand schuift.
static func met_schaduw(pl: Art.Plaat, dx: int, dy: int) -> Art.Plaat:
	var bw := pl.img.get_width()
	var bh := pl.img.get_height()
	var img := Image.create_empty(bw + absi(dx), bh + absi(dy), false, Image.FORMAT_RGBA8)
	for y in bh: for x in bw: if pl.img.get_pixel(x, y).a > 0.5 and y + pl.dy < -4: img.set_pixel(x + maxi(0, dx), y + maxi(0, dy), Color(0.14, 0.09, 0.16, 0.38))
	img.blend_rect(pl.img, Rect2i(0, 0, bw, bh), Vector2i(maxi(0, -dx), maxi(0, -dy)))
	return Art.Plaat.new(img, pl.dx - maxi(0, -dx), pl.dy - maxi(0, -dy))

## Het bord boven de boog: leeg en licht, in een lijst van koper.
static func deurbord(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.BORD
	v.blok(q[0] - 5, q[1] - 5, q[2] + 5, q[3] + 5, R.NOOT, 3, {"rond": 3.0})
	v.blok(q[0] - 2, q[1] - 2, q[2] + 2, q[3] + 2, R.GOUD, 3, {"rond": 1.0})
	v.blok(q[0], q[1], q[2], q[3], R.PAPIER, 1, {"kant": false})
	for x in range(q[0], q[2]): v.tint(x, q[1], 1)
	for s: Array in [[q[0] - 4, q[1] - 4], [q[2] + 3, q[1] - 4], [q[0] - 4, q[3] + 3], [q[2] + 3, q[3] + 3]]: v.zet(s[0], s[1], R.GOUD, 1)
	v.omlijn(7)
	return v.plaat(midden(q), _vlak(0.7))

## De koperen schildpad op zijn schild. Zijn rug is een honingraat. stand "": hij ligt; "kijkt": zijn kop opzij; "in": hij trekt alles in.
static func schildpad(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "")
	var v := Vel.new(270, 360)
	var m := Vector2(M.SCHILD)
	if stand != "in":
		for q: Array in [[-8.5, -7, -38], [8.5, -7, 38], [-8, 8.5, 42], [8, 8.5, -42]]: v.ovs(m.x + q[0], m.y + q[1], 3.2, 5.2, q[2], R.KOPER, 3)
		var k := m + (Vector2(0, -12) if stand == "" else Vector2(3.6, -11.4))
		v.ov(k.x, k.y, 3.4, 4.2, R.KOPER, 2, {"bol": true})
		for kant: int in [-1, 1]: v.zet(floori(k.x + kant * 2.0), floori(k.y) - 1, R.NOOT, 8)
		v.vh([[m.x - 1.6, m.y + 10], [m.x + 1.6, m.y + 10], [m.x, m.y + 14]], R.KOPER, 3)
	v.ov(m.x, m.y, 9.6, 11.0, R.GOUD, 3, {"bol": true})
	for y in range(-11, 12): for x in range(-10, 11):
		var d := Vector2((x + 0.5) / 9.6, (y + 0.5) / 11.0).length()
		if d < 0.97 and (Zaal.zeskant(x + 0.5, y + 0.5, 3.6) < 0.75 or d > 0.80 and d < 0.90): v.zet(int(m.x) + x, int(m.y) + y, R.GOUD, 6)
	v.omlijn(7)
	return v.plaat(M.SCHILD, _vlak(0.7))

# ------------------------------------------------------------------ het bureau

## Een zwaar bureau met een blad van groen leer, een bak kaartjes, een inktpot met een veer, en een stapel die al weken ligt te wachten.
static func bureau(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.BUREAU
	var x0 := m.x - 48
	var x1 := m.x + 50
	for x: int in [x0 + 4, x1 - 12]: v.blok(x, m.y - 4, x + 8, m.y, R.GOUD, 4, {"rond": 1.0})
	v.blok(x0 + 2, M.BLAD + 4, x1 - 2, m.y - 3, R.NOOT, func(x: int, y: int) -> int: return 4 + int(Ruis.punt(floori((x + y * 7) / 15.0), y, 4) < 0.2))
	for q: Array in [[x0 + 6, x0 + 32], [x1 - 32, x1 - 6]]:                              # twee deurtjes met een paneel
		v.blok(q[0], M.BLAD + 9, q[1], m.y - 7, R.NOOT, 5)
		v.blok(q[0] + 2, M.BLAD + 11, q[1] - 2, m.y - 9, R.NOOT, 3, {"lijn": false})
		v.ov((q[0] + q[1]) * 0.5, M.BLAD + 19, 1.6, 1.6, R.GOUD, 2)
	for y in range(M.BLAD + 9, m.y - 7): for x in range(x0 + 36, x1 - 36):               # in het midden een honingraat van schildpad
		var h := Zaal.zeskant(x - m.x + 0.5, y - M.BLAD - 21.0, 5.0)
		var rand := x < x0 + 37 or x > x1 - 38 or y < M.BLAD + 10 or y > m.y - 9
		v.zet(x, y, R.NOOT if rand or h < 0.8 else R.GOUD, 6 if rand else 7 if h < 0.8 else 4 + int(h < 2.0) + int(Ruis.punt(x / 3, y / 2, 5) < 0.3))
	v.vh([[x0 + 3, M.BLAD - 7], [x1 - 3, M.BLAD - 7], [x1, M.BLAD + 1], [x0, M.BLAD + 1]], R.NOOT, 2)
	v.vh([[x0 + 8, M.BLAD - 6], [x1 - 8, M.BLAD - 6], [x1 - 6, M.BLAD], [x0 + 6, M.BLAD]], R.PETROL, 4, {"kant": false, "lijn": false})
	v.blok(x0, M.BLAD + 1, x1, M.BLAD + 5, R.NOOT, 3)
	for x in range(x0 + 1, x1 - 1): v.zet(x, M.BLAD + 1, R.NOOT, 1)
	# links de inktpot met een veer, daarnaast de bak met kaartjes: laag, want Schildpad moet eroverheen kunnen kijken
	v.blad(x0 + 9, M.BLAD - 8, x0 + 5, M.BLAD - 29, 2.6, 1.6, R.PAPIER, 2)
	v.blok(x0 + 6, M.BLAD - 8, x0 + 13, M.BLAD - 1, R.BLAUW, 6, {"rond": 2.0})
	v.blok(x0 + 7, M.BLAD - 10, x0 + 12, M.BLAD - 7, R.GOUD, 3)
	for i in 9: v.blok(x0 + 19 + i * 2, M.BLAD - 15 + Ruis.heel(i, 2, 5) % 3, x0 + 21 + i * 2, M.BLAD - 5, [R.PAPIER, R.PAPIER, R.ROOD, R.PAPIER, R.PETROL][i % 5], 1 + i % 2 + int(i % 5 in [2, 4]) * 2, {"kant": false, "lijn": false})
	v.blok(x0 + 17, M.BLAD - 10, x0 + 39, M.BLAD - 2, R.HOUT, 3)
	v.blok(x0 + 24, M.BLAD - 8, x0 + 32, M.BLAD - 5, R.PAPIER, 2)
	# een stapel papier, scheef
	for i in 6: v.blok(x1 - 16 + [0, 1, -1, 0, 2, 0][i], M.BLAD - 5 - i * 2, x1 - 2 + [0, 1, -1, 0, 2, 0][i], M.BLAD - 2 - i * 2, R.PAPIER, 1 + i % 2 * 2, {"lijn": false})
	v.omlijn(7)
	return v.plaat(M.BUREAU, func(x: int, y: int) -> float: return minf(1.5, Zaal.stil(x, y)))

## De lamp met de groene kap. aan: hij brandt, met een kring licht op het blad.
static func lamp(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var v := Vel.new(270, 360)
	var m := Vector2(M.LAMP)
	v.ov(m.x, m.y - 2, 7.0, 2.6, R.GOUD, 4)
	v.st([[m.x, m.y - 3], [m.x, m.y - 19]], 2.4, R.GOUD, 3)
	v.vh([[m.x - 14, m.y - 16], [m.x - 11, m.y - 24], [m.x - 6, m.y - 27], [m.x + 6, m.y - 27], [m.x + 11, m.y - 24], [m.x + 14, m.y - 16]], R.GROEN, func(x: int, y: int) -> int:
		return (2 if aan else 5) + int(y < m.y - 24) + int(x < m.x - 7) - int(absf(x - m.x - 5) < 2.0))
	v.blok(m.x - 14, m.y - 17, m.x + 14, m.y - 15, R.GOUD, 3)
	v.ov(m.x, m.y - 28, 2.0, 2.0, R.GOUD, 2)
	v.omlijn(7)
	if aan: for x in range(int(m.x) - 12, int(m.x) + 12): v.kleur(x, int(m.y) - 15, Palet.LICHT); if absf(x - m.x) < 9: v.kleur(x, int(m.y) - 14, Palet.LICHT)
	var pl := v.plaat(M.LAMP, _vlak(0.7))
	if not aan: return pl
	var img := Image.create_empty(120, 96, false, Image.FORMAT_RGBA8)                      # de gloed, in drie trapjes, onder de lamp zelf
	for y in 96: for x in 120:
		var d := Vector2((x + 0.5 - 60.0) / 58.0, (y + 0.5 - 50.0) / 44.0).length()
		var t := ceilf((1.0 - d) * 3.0 + (0.3 if (x + y) % 2 else 0.0) - 0.15)
		if t > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, 0.14 * minf(t, 3.0)))
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(60 + pl.dx, 66 + pl.dy))
	return Art.Plaat.new(img, -60, -66)

## Een houten stoel met een groen kussen, schuin gezien.
static func stoel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.STOEL)
	for q: Array in [[-12, -2, -12], [7, -4, -14]]: v.blok(m.x + q[0], m.y + q[2] - 8, m.x + q[0] + 3, m.y + q[1], R.HOUT, 4)      # achterpoten
	v.vh([[m.x - 13, m.y - 50], [m.x - 1, m.y - 53], [m.x + 9, m.y - 51], [m.x + 9, m.y - 19], [m.x - 13, m.y - 18]], R.HOUT, 3)
	for x in range(int(m.x) - 10, int(m.x) + 7): for y in range(int(m.y) - 45, int(m.y) - 22): if posmod(x - int(m.x) + 10, 6) < 3: v.zet(x, y, R.NOOT, 7)
	v.ov(m.x - 2, m.y - 44, 4.4, 4.0, R.HOUT, 2)
	v.vh([[m.x - 14, m.y - 20], [m.x + 9, m.y - 21], [m.x + 15, m.y - 13], [m.x - 11, m.y - 12]], R.HOUT, 2)
	v.blok(m.x - 11, m.y - 13, m.x + 15, m.y - 10, R.HOUT, 4)
	v.vh([[m.x - 11, m.y - 23], [m.x + 7, m.y - 24], [m.x + 12, m.y - 16], [m.x - 9, m.y - 15]], R.PETROL, 3)
	v.st([[m.x - 9, m.y - 15], [m.x + 12, m.y - 16]], 2.0, R.PETROL, 5, {"lijn": false, "kant": false})
	for x: int in [-11, 12]: v.blok(m.x + x, m.y - 11, m.x + x + 3, m.y, R.HOUT, 3)
	v.blok(m.x - 9, m.y - 6, m.x + 13, m.y - 4, R.HOUT, 4, {"lijn": false})
	v.omlijn(7)
	return v.plaat(M.STOEL, func(x: int, y: int) -> float: return minf(1.5, Zaal.licht(x, y)))

## Dozen vol kaartjes die nog in een lade moeten, half buiten beeld.
static func dozen(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.DOZEN)
	_doos(v, m.x - 24, m.y - 31, 42, 31, R.KAFT)
	for i in 8: v.blok(m.x - 20 + i * 4, m.y - 64 + Ruis.heel(i, 1, 4) % 4, m.x - 16 + i * 4, m.y - 50, R.PAPIER, 1 + i % 3, {"kant": false, "lijn": true})
	_doos(v, m.x - 26, m.y - 53, 38, 22, R.POT)
	v.blok(m.x + 20, m.y - 6, m.x + 40, m.y, R.PAPIER, 3)                                 # een bundeltje met een touwtje
	for i in 3: for x in range(int(m.x) + 20, int(m.x) + 40): v.zet(x, int(m.y) - 5 + i * 2, R.PAPIER, 1)
	v.vh([[m.x + 21, m.y - 9], [m.x + 38, m.y - 9], [m.x + 40, m.y - 6], [m.x + 20, m.y - 6]], R.PAPIER, 0)
	v.blok(m.x + 28, m.y - 9, m.x + 31, m.y, R.ROOD, 4, {"kant": false, "lijn": false})
	v.omlijn(7)
	return v.plaat(M.DOZEN, func(x: int, y: int) -> float: return minf(1.8, Zaal.licht(x, y)))

static func _doos(v: Vel, x: float, y: float, b: float, h: float, rij: Array) -> void:
	v.blok(x, y, x + b, y + h, rij, 4)
	v.blok(x - 1, y, x + b + 1, y + 6, rij, 3)
	v.blok(x + b * 0.5 - 8, y + 10, x + b * 0.5 + 8, y + 18, R.PAPIER, 2)
	for i in 2: for k in 9 - i * 3: v.zet(int(x + b * 0.5) - 5 + k, int(y) + 12 + i * 3, R.PAPIER, 5)

## Stofjes in de baan zon: acht beeldjes. Naar plekken/loketten/spul.gd.
static func stof(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 330, false, Image.FORMAT_RGBA8)
	for i in 170:
		var x := Ruis.punt(i, 1, 9) * 250.0
		var y := 4.0 + Ruis.punt(i, 2, 9) * 300.0
		var fase := posmod(k + i * 3, 8)
		if fase > 5: continue
		var f := (k + i * 3) / 8.0 * TAU
		var q := Vector2i(int(x + 2.4 * sin(f)), int(y - fase))
		if q.x >= 0 and q.y >= 0 and Zaal.baan(q.x, q.y) > 0.4: img.set_pixel(q.x, q.y, Color(Color("#FFF8DC"), 0.85 if fase in [2, 3] else 0.5))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)
