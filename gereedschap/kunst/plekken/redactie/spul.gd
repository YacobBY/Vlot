# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het bureau, de letterkast, en alles wat erop staat: de lamp, de stapel kranten, de schaar, de camera van Meeuw, de prullenmand.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

# ------------------------------------------------------------------ vast: het bureau en de kast (in de achtergrond; `o` = zoveel rijen lager op het doek)

static func bureau(v: Vel, o: int) -> void:
	var q: Array = M.BUREAU
	var y0: int = q[1] + o
	var bl: int = M.BLAD + o
	# de kast eronder: twee blokken laden en een donker gat voor je knieën
	v.blok(q[0] + 4, bl, q[2] - 4, q[3] + o, R.NOOT, 3)
	v.blok(q[0] + 46, bl + 4, q[2] - 46, q[3] + o, R.NOOT, 7, {"lijn": false, "kant": false})
	v.blok(q[0] + 46, bl + 4, q[2] - 46, bl + 12, R.NOOT, 3)
	_greep(v, (q[0] + q[2]) / 2, bl + 8)
	for x0: int in [q[0] + 8, q[2] - 42]:
		for i in 3:
			var ya := bl + 5 + i * 15
			v.blok(x0, ya, x0 + 34, ya + 13, R.NOOT, 2)
			v.blok(x0 + 3, ya + 3, x0 + 31, ya + 10, R.NOOT, 3, {"lijn": false})
			_greep(v, x0 + 17, ya + 7)
	v.blok(q[0] + 2, q[3] + o - 4, q[0] + 46, q[3] + o, R.NOOT, 5)
	v.blok(q[2] - 46, q[3] + o - 4, q[2] - 2, q[3] + o, R.NOOT, 5)
	# het blad, met groen leer erin en een dikke voorrand
	v.vh([[q[0] + 8, y0], [q[2] - 8, y0], [q[2] + 1, bl], [q[0] - 1, bl]], R.NOOT, 1)
	v.vh([[q[0] + 16, y0 + 3], [q[2] - 16, y0 + 3], [q[2] - 10, bl - 4], [q[0] + 10, bl - 4]], R.GROEN, 4, {"lijn": false})
	v.blok(q[0] - 2, bl, q[2] + 2, bl + 5, R.NOOT, 2)
	# midden op het bureau: een leeg vel, zo groot als een voorpagina
	v.vh([[133, y0 + 3], [165, y0 + 3], [168, bl - 3], [129, bl - 3]], R.PAPIER, 0)
	# een potje lijm met een kwast, een inktpot, en een mok potloden
	v.blok(176, y0 - 5, 184, y0 + 5, R.PAPIER, 2, {"rond": 2.0})
	v.blok(176, y0 - 1, 184, y0 + 2, R.ROOD, 3, {"lijn": false})
	v.st([[180, y0 - 5], [183, y0 - 14]], 1.6, R.HOUT, 1)
	v.blok(121, y0 - 8, 130, y0 + 3, R.GROEN, 3, {"rond": 1.5})
	for p: Array in [[123, -17, R.MESSING], [125, -14, R.ROOD], [128, -18, R.INKT]]: v.st([[125.5, y0 - 8], [p[0], y0 + p[1]]], 1.8, p[2], 2)

static func _greep(v: Vel, x: float, y: float) -> void:
	v.blok(x - 4, y - 1, x + 4, y + 1.5, R.MESSING, 2)

## De letterkast onder het raam: platte laden met een leeg kaartje.
static func kast(v: Vel, o: int) -> void:
	var q: Array = M.KAST
	v.blok(q[0], q[1] + 8 + o, q[2] + 4, q[3] + o, R.HOUT, 4)
	for i in 6:
		var ya: int = q[1] + 12 + i * 11 + o
		v.blok(q[0] + 4, ya, q[2] + 4, ya + 9, R.HOUT, 3)
		v.blok(q[0] + 20, ya + 2, q[0] + 38, ya + 7, R.PAPIER, 2)
		for x: int in [q[0] + 11, q[0] + 48]: v.ov(x, ya + 4.5, 1.8, 1.8, R.MESSING, 2)
	v.vh([[q[0] + 4, q[1] + o], [q[2] + 4, q[1] + o], [q[2] + 4, q[1] + 8 + o], [q[0] - 3, q[1] + 8 + o]], R.HOUT, 1)
	v.blok(q[0] - 3, q[1] + 8 + o, q[2] + 4, q[1] + 11 + o, R.HOUT, 2)

# ------------------------------------------------------------------ los

## De bureaulamp: een koperen arm met twee knikken en een groene kap, die op het lege vel schijnt.
static func lamp(aan: bool) -> Art.Plaat:
	var v := Vel.new()
	var p: Vector2i = M.LAMP
	v.ov(p.x, p.y - 1, 9.5, 3.4, R.MESSING, 3)
	v.blok(p.x - 8, p.y - 5, p.x + 8, p.y - 1, R.MESSING, 2, {"rond": 2.0})
	v.st([[p.x, p.y - 5], [p.x + 7, p.y - 34]], 2.6, R.MESSING, 2)
	v.st([[p.x + 7, p.y - 34], [p.x - 26, p.y - 62]], 2.6, R.MESSING, 2)
	v.ov(p.x + 7, p.y - 34, 3.2, 3.2, R.MESSING, 1, {"bol": true})
	var kop := Vector2(p.x - 28, p.y - 62)
	var as_ := Vector2(-0.42, 0.91)
	var op := as_.orthogonal()
	var hoek := func(a: float, l: float) -> Array:
		var q := kop + as_ * l + op * a
		return [q.x, q.y]
	if aan: v.vh([hoek.call(-11.0, 17.0), hoek.call(11.0, 17.0), hoek.call(8.0, 21.0), hoek.call(-8.0, 21.0)], R.MESSING, -3, {"kant": false})
	else: v.vh([hoek.call(-10.0, 17.0), hoek.call(10.0, 17.0), hoek.call(6.0, 20.0), hoek.call(-6.0, 20.0)], R.PAPIER, 4, {"kant": false})
	v.vh([hoek.call(-4.0, -3.0), hoek.call(4.0, -3.0), hoek.call(6.0, 5.0), hoek.call(13.0, 18.0), hoek.call(-13.0, 18.0), hoek.call(-6.0, 5.0)], R.GROEN, func(x: int, y: int) -> int:
		var q := Vector2(x + 0.5, y + 0.5) - kop
		var a := q.dot(op) / 12.0
		return (1 if aan else 2) + (0 if a < -0.35 else (1 if a < 0.30 else 2)))
	v.ov(kop.x, kop.y, 3.4, 3.4, R.MESSING, 1, {"bol": true})
	v.omlijn()
	var pl := v.plaat(p, Kamer.licht)
	if not aan: return pl
	# een kegel licht naar het vel, en een plas op het bureau
	var img := Image.create_empty(190, 150, false, Image.FORMAT_RGBA8)
	var hk := Vector2i(p.x - 130, p.y - 118)
	var mond := kop + as_ * 20.0
	for y in 150:
		for x in 190:
			var w := Vector2(x + hk.x + 0.5, y + hk.y + 0.5)
			var d := (w - mond)
			var l := d.dot(as_)
			var a := absf(d.dot(op))
			var s := 0.0
			if l > 0.0 and w.y < 207.0 and a < 10.0 + l * 0.62: s = 0.26 if a < 7.0 + l * 0.45 or (x + y) % 2 else 0.10
			var plas := Vector2((w.x - 148.0) / 40.0, (w.y - 205.0) / 9.0).length()
			if w.y >= 197.0 and w.y < 213.0 and plas < 1.0: s = maxf(s, 0.34 if plas < 0.8 or (x + y) % 2 else 0.16)
			if s > 0.0: img.set_pixel(x, y, Color(Color("#FFEFB8"), s))
	var uit := Image.create_empty(190, 150, false, Image.FORMAT_RGBA8)
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(p.x + pl.dx, p.y + pl.dy) - hk)
	img.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(p.x + pl.dx, p.y + pl.dy) - hk)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), hk.x + r.position.x - p.x, hk.y + r.position.y - p.y)

## Een stapel kranten op het bureau: laag (een handvol), of zo hoog dat hij scheef hangt.
static func stapel(hoog: bool) -> Vel:
	var v := Vel.new()
	var p: Vector2i = M.STAPEL
	var n := 34 if hoog else 5
	for i in n:
		var y := p.y - i * 2
		var x := p.x - 15 + Ruis.heel(i, 1, 4) % 4 - 2 + roundi(sin(i * 0.16) * i * 0.10)
		v.blok(x, y - 2, x + 31, y, R.PAPIER, 2 if i % 3 else 3, {"kant": false, "lijn": false})
		v.zet(x, y - 1, R.PAPIER, 5)
		if i % 4 == 2: for d in 9: v.zet(x + 30 - d, y - 1, R.PAPIER, 4)
		if hoog and i in [10, 22]: for d in 31: v.zet(x + d, y - 1, R.LEER, 3)
	var x1 := p.x - 15 + roundi(sin((n - 1) * 0.16) * (n - 1) * 0.10)
	var y1 := p.y - n * 2
	v.vh([[x1 + 4, y1 - 5], [x1 + 30, y1 - 5], [x1 + 32, y1 + 1], [x1, y1 + 1]], R.PAPIER, 0)      # de bovenste krant
	for d in 20: v.zet(x1 + 7 + d, y1 - 3, R.PAPIER, 6)
	for d in 9: v.zet(x1 + 5 + d, y1 - 1, R.PAPIER, 4)
	for d in 10: v.zet(x1 + 18 + d, y1 - 1, R.PAPIER, 4)
	v.omlijn()
	return v

## De schaar, plat op het bureau. open: 0 dicht, 1 half, 2 wijd.
static func schaar(open: int) -> Vel:
	var v := Vel.new()
	var p := Vector2(M.SCHAAR) + Vector2(10, -2)
	for kant: int in [-1, 1]:
		var a: float = [0.06, 0.24, 0.44][open] * kant
		var r := Vector2(-cos(a), sin(a) * 0.62)
		v.vh([[p.x - r.x * 2, p.y - r.y * 2 - 1.0], [p.x + r.x * 17, p.y + r.y * 17 - 0.3], [p.x + r.x * 17, p.y + r.y * 17 + 0.5], [p.x - r.x * 2, p.y - r.y * 2 + 1.4]], R.STAAL, 1 if kant < 0 else 2)
		var g := p - r * 8.0 + Vector2(0, -kant * 0.6)
		v._vorm(Rect2(g.x - 6, g.y - 4, 12, 8), func(q: Vector2) -> bool:
			var d := Vector2((q.x - g.x) / 5.2, (q.y - g.y) / 3.0).length()
			return d < 1.0 and d > 0.48, R.ROOD, 2, {})
	v.ov(p.x, p.y, 1.4, 1.2, R.MESSING, 1, {"lijn": false})
	v.omlijn()
	return v

## De schaar met wat hij knipte: een slinger van papieren meeuwen, die over de rand van het bureau hangt.
static func slinger() -> Vel:
	var v := schaar(0)
	for i in 6:
		var x := 104.0 + i * 15.0
		var y := 219.0 + sin(PI * (i + 0.5) / 6.0) * 6.0
		for s: int in [-1, 1]: v.vh([[x, y + 2], [x + s * 4, y - 3], [x + s * 8, y - 1 + (1 if i % 2 else 0)], [x + s * 4, y], [x, y + 6]], R.PAPIER, 0 if s > 0 else 1, {"lijn": false})
		v.ov(x, y + 1, 2.2, 3.4, R.PAPIER, 0, {"lijn": false})
		v.zet(int(x), int(y) + 1, R.INKT, 6)
	v.omlijn()
	return v

## De camera van Meeuw op de letterkast. 0 rust, 1 flits, 2 er komt een foto uit.
static func camera(beeld: int) -> Art.Plaat:
	var v := Vel.new()
	var p: Vector2i = M.CAMERA
	v.blok(p.x - 11, p.y - 19, p.x + 11, p.y, R.LEER, 4, {"rond": 2.0})
	v.blok(p.x - 11, p.y - 19, p.x + 11, p.y - 14, R.STAAL, 3, {"rond": 2.0})
	v.blok(p.x - 6, p.y - 22, p.x + 2, p.y - 18, R.STAAL, 3)
	v.ov(p.x - 1, p.y - 8, 7.4, 7.4, R.STAAL, 3)
	v.ov(p.x - 1, p.y - 8, 5.4, 5.4, R.INKT, 6, {"bol": true})
	v.ov(p.x + 1, p.y - 10, 1.4, 1.4, R.PAPIER, 0, {"lijn": false})
	v.blok(p.x + 5, p.y - 17, p.x + 9, p.y - 15, R.ROOD, 2, {"lijn": false})
	v.st([[p.x + 8, p.y - 19], [p.x + 10, p.y - 26]], 1.8, R.STAAL, 2)      # de flitser: een ronde schotel
	v.ov(p.x + 10, p.y - 31, 6.5, 6.5, R.STAAL, 2, {"bol": true})
	v.ov(p.x + 10, p.y - 31, 2.4, 2.4, R.MESSING, 0, {"lijn": false})
	if beeld == 2: v.blok(p.x - 8, p.y - 1, p.x + 5, p.y + 8, R.PAPIER, 0)
	if beeld == 2: v.blok(p.x - 6, p.y + 1, p.x + 3, p.y + 6, R.STAAL, 5, {"kant": false, "lijn": false})
	v.omlijn()
	var pl := v.plaat(p, Kamer.licht)
	if beeld != 1: return pl
	var img := Image.create_empty(90, 90, false, Image.FORMAT_RGBA8)
	for y in 90:
		for x in 90:
			var q := Vector2(x - 45 + 0.5, y - 45 + 0.5)
			var ster := absf(q.x) * 0.16 + absf(q.y) < 5.0 or absf(q.y) * 0.16 + absf(q.x) < 5.0
			if q.length() < 13.0 or (ster and q.length() < 32.0): img.set_pixel(x, y, Color("#FFFDEE"))
			elif q.length() < 40.0 - float((x + y) % 2) * 6.0: img.set_pixel(x, y, Color(1.0, 0.98, 0.88, 0.42 if q.length() < 26.0 else 0.22))
	var r := Rect2i(-35, -76, 90, 90).merge(Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()))
	var uit := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - r.position)
	uit.blend_rect(img, Rect2i(0, 0, 90, 90), Vector2i(-35, -76) - r.position)
	return Art.Plaat.new(uit, r.position.x, r.position.y)

## De prullenmand vol mislukte koppen. 0 rust, 1 en 2 er springt een prop uit, 3 hij ligt ernaast.
static func mand(beeld: int) -> Vel:
	var v := Vel.new()
	var p: Vector2i = M.MAND
	for q: Array in [[-7, -25, 5.5], [6, -26, 6.0], [0, -29, 5.0]]: _prop(v, p.x + q[0], p.y + q[1], q[2])
	v.vh([[p.x - 14, p.y - 23], [p.x + 14, p.y - 23], [p.x + 10, p.y], [p.x - 10, p.y]], R.HOUT, func(x: int, y: int) -> int: return 3 if (x / 3 + y / 3) % 2 else 5)
	v.blok(p.x - 15, p.y - 25, p.x + 15, p.y - 21, R.HOUT, 2, {"rond": 1.5})
	v.blok(p.x - 10, p.y - 3, p.x + 10, p.y, R.HOUT, 4)
	if beeld: _prop(v, p.x + [-5, -17, -24][beeld - 1], p.y + [-42, -40, -3][beeld - 1], 5.0)
	v.omlijn()
	return v

static func _prop(v: Vel, x: float, y: float, r: float) -> void:
	v.ov(x, y, r, r * 0.9, R.PAPIER, func(px: int, py: int) -> int: return 1 + int((px * 2 + py * 3) % 7 < 2) * 2 - int((px + py * 2) % 5 == 0))

## Vooraan links: een grote rol krantenpapier. En rechts: een bundel kranten met een touw erom.
static func rol(voor: Vector2i) -> Vel:
	var v := Vel.new(270, 420)
	v.blok(voor.x - 60, voor.y - 44, voor.x + 18, voor.y, R.PAPIER, func(_x: int, y: int) -> int: return [2, 1, 1, 2, 3, 4, 5][clampi((y - voor.y + 44) * 7 / 44, 0, 6)], {"kant": false})
	v.ov(voor.x + 18, voor.y - 22, 9.0, 22.0, R.PAPIER, 2)
	for i in 4: v.ov(voor.x + 18, voor.y - 22, 9.0 - i * 2.0, 22.0 - i * 4.6, R.PAPIER, 2 + (i % 2) * 2, {"kant": false, "lijn": false})
	v.ov(voor.x + 18, voor.y - 22, 2.6, 5.0, R.NOOT, 5, {"lijn": false})
	v.omlijn()
	return v

static func pakket(voor: Vector2i) -> Vel:
	var v := Vel.new(270, 420)
	for i in 13:
		var y := voor.y - i * 3
		var x := voor.x - 24 + Ruis.heel(i, 1, 8) % 3
		v.blok(x, y - 3, x + 60, y, R.PAPIER, 3 if i % 3 == 0 else 2, {"kant": false, "lijn": false})
		for d in 60: if d % 23 < 15 and i % 2: v.zet(x + d, y - 1, R.PAPIER, 5)
	var y1 := voor.y - 39
	v.vh([[voor.x - 18, y1 - 12], [voor.x + 40, y1 - 12], [voor.x + 40, y1 + 1], [voor.x - 25, y1 + 1]], R.PAPIER, 0)
	for d in 34: for h in 2: v.zet(voor.x - 14 + d, y1 - 9 + h, R.PAPIER, 6)
	for i in 3: for d in 30: if d % 13 < 10: v.zet(voor.x - 18 + d - i, y1 - 5 + i * 2, R.PAPIER, 4)
	v.st([[voor.x + 4, y1 - 12], [voor.x + 1, y1], [voor.x + 1, voor.y]], 2.4, R.LEER, 2)
	v.omlijn()
	return v
