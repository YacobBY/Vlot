# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een dier tot zijn borst in het water: wat onder rij `rij` zit valt weg (met een bolle rand), de plaat zakt zo dat het voetpunt op het water ligt, en er komen rimpels omheen.
const Art := preload("res://kern/art.gd")

static func in_water(pl: Art.Plaat, rij: int, rx: float, n: int, midden := 0.0) -> Art.Plaat:
	var bron: Image = pl.img.duplicate()
	bron.convert(Image.FORMAT_RGBA8)
	var ry := rx * 0.40
	var b := ceili(rx * 1.34) * 2 + 4
	var x0 := mini(pl.dx, roundi(midden) - b / 2)
	var x1 := maxi(pl.dx + bron.get_width(), roundi(midden) + b / 2)
	var y0 := pl.dy
	var y1 := rij + ceili(ry * 1.3) + 3
	var img := Image.create_empty(x1 - x0, maxi(y1 - y0, 1), false, Image.FORMAT_RGBA8)
	_kruimels(bron, pl.dx, pl.dy, rij, rx, ry, midden)
	_ring(img, x0, y0, rij, rx, ry, n, midden, false)
	for y in bron.get_height(): for x in bron.get_width():
		var k := bron.get_pixel(x, y)
		if k.a == 0.0: continue
		var px := x + pl.dx
		var py := y + pl.dy
		var t := (px + 0.5 - midden) / rx
		if py > rij + (ry * 0.72 * sqrt(1.0 - t * t) if absf(t) < 1.0 else 0.0): continue
		img.set_pixel(px - x0, py - y0, k)
	_ring(img, x0, y0, rij, rx, ry, n, midden, true)
	return Art.Plaat.new(img, x0, y0 - rij)

## Wat na het afsnijden los boven het water zweeft (een puntje staart) gaat weg.
static func _kruimels(img: Image, dx: int, dy: int, rij: int, rx: float, ry: float, midden: float) -> void:
	var b := img.get_width()
	var h := img.get_height()
	for y in h: for x in b:
		var t := (x + dx + 0.5 - midden) / rx
		if y + dy > rij + (ry * 0.72 * sqrt(1.0 - t * t) if absf(t) < 1.0 else 0.0): img.set_pixel(x, y, Color(0, 0, 0, 0))
	var gezien := {}
	for y in h: for x in b:
		var o := Vector2i(x, y)
		if gezien.has(o) or img.get_pixelv(o).a == 0.0: continue
		var stuk: Array[Vector2i] = [o]
		gezien[o] = true
		var i := 0
		while i < stuk.size():
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
				var q := stuk[i] + d
				if q.x < 0 or q.y < 0 or q.x >= b or q.y >= h or gezien.has(q) or img.get_pixelv(q).a == 0.0: continue
				gezien[q] = true
				stuk.append(q)
			i += 1
		if stuk.size() < 24: for q in stuk: img.set_pixelv(q, Color(0, 0, 0, 0))

static func _ring(img: Image, x0: int, y0: int, rij: int, rx: float, ry: float, n: int, midden: float, voor: bool) -> void:
	for i in 2:
		var f: float = [1.0, 1.24][i] + 0.04 * (n % 2)
		var m := roundi(rx * 16)
		for k in m:
			var a := TAU * k / m
			if (sin(a) > 0.0) != voor: continue
			if i == 1 and fposmod(a * 3.0 / TAU + n * 0.17, 1.0) < 0.5: continue
			var q := Vector2i(roundi(midden + cos(a) * rx * f) - x0, roundi(rij + sin(a) * ry * f) - y0)
			if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height(): img.set_pixelv(q, Color("#F4FBF8") if i == 0 else Color("#CFE6E4"))
