# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een doek om recht van voren op te tekenen, in pixels van de plek. Een pixel onthoudt geen kleur maar een rij van tien tinten (licht naar donker) en een toon daarin; het licht komt er
## pas bij het afmaken bij. Zo loopt het licht over alles heen en blijft het palet klein. Het idee en de overgang in stippen komen uit Baab (beeld1/doek.gd en plekken/werkplaats/vel.gd, zelfde eigenaar, GPL-3.0).
##   var v := Vel.new(0, -120, 270, 480)                       links, boven, breed, hoog
##   v.vak(10, 20, 40, 60, R.HOUT, 3.0)                         van (10, 20) tot en met (39, 59)
##   v.veelhoek([[0, 0], [9, 4], [3, 8]], R.LOPER, 2.0)          een toon, of een functie (x, y) -> toon
##   v.klaar(func(x, y): return 1.5)                            een plaat met een donkere rand; zijn voetpunt is pixel (0, 0) van de plek
const Art := preload("res://kern/art.gd")

var x0: int
var y0: int
var b: int
var h: int
var _rijen: Array = []
var _nr := {}
var _rij := PackedInt32Array()
var _toon := PackedFloat32Array()
var _vast := PackedInt32Array()

func _init(links: int, boven: int, breed: int, hoog: int) -> void:
	x0 = links
	y0 = boven
	b = breed
	h = hoog
	_rij.resize(b * h)
	_rij.fill(-1)
	_toon.resize(b * h)
	_vast.resize(b * h)
	_vast.fill(-1)

func _i(x: int, y: int) -> int: return (y - y0) * b + x - x0 if x >= x0 and y >= y0 and x < x0 + b and y < y0 + h else -1

func zet(x: int, y: int, rij: Array, toon: float) -> void:
	var i := _i(x, y)
	if i < 0: return
	if not _nr.has(rij):
		_nr[rij] = _rijen.size()
		_rijen.append(rij)
	_rij[i] = _nr[rij]
	_toon[i] = toon
	_vast[i] = -1

## Een vaste kleur, waar het licht niets aan verandert.
func kleur(x: int, y: int, k: Color) -> void:
	var i := _i(x, y)
	if i >= 0: _vast[i] = k.to_rgba32()

func vol(x: int, y: int) -> bool:
	var i := _i(x, y)
	return i >= 0 and (_rij[i] >= 0 or _vast[i] != -1)

func wis(x: int, y: int) -> void:
	var i := _i(x, y)
	if i < 0: return
	_rij[i] = -1
	_vast[i] = -1

## Maakt wat er al staat donkerder (of lichter, onder nul).
func tint(x: int, y: int, erbij: float) -> void:
	var i := _i(x, y)
	if i >= 0: _toon[i] += erbij

func vak(xa: int, ya: int, xb: int, yb: int, rij: Array, toon: Variant) -> void:
	for y in range(ya, yb):
		for x in range(xa, xb):
			var t: Variant = toon.call(x, y) if toon is Callable else toon
			if t != null: zet(x, y, rij, t)

func veelhoek(punten: Array, rij: Array, toon: Variant) -> void:
	var p := PackedVector2Array(punten.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	var k := Rect2(p[0], Vector2.ZERO)
	for q in p: k = k.expand(q)
	for y in range(floori(k.position.y), ceili(k.end.y) + 1):
		for x in range(floori(k.position.x), ceili(k.end.x) + 1):
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), p): continue
			var t: Variant = toon.call(x, y) if toon is Callable else toon
			if t != null: zet(x, y, rij, t)

## Een ronde staaf langs punten, met het licht van rechtsboven.
func lijn(punten: Array, dik: float, rij: Array, toon: float, rond := 1.1) -> void:
	var p := PackedVector2Array(punten.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	var k := Rect2(p[0], Vector2.ZERO)
	for q in p: k = k.expand(q)
	k = k.grow(dik)
	for y in range(floori(k.position.y), ceili(k.end.y) + 1):
		for x in range(floori(k.position.x), ceili(k.end.x) + 1):
			var m := Vector2(x + 0.5, y + 0.5)
			var af := 1e9
			var bij := Vector2.ZERO
			for i in p.size() - 1:
				var c := Geometry2D.get_closest_point_to_segment(m, p[i], p[i + 1])
				if c.distance_to(m) < af:
					af = c.distance_to(m)
					bij = m - c
			if af <= dik / 2.0: zet(x, y, rij, toon - bij.dot(Vector2(0.55, -0.84)) * rond)

func bol(mx: float, my: float, rx: float, ry: float, rij: Array, toon: float, kracht := 1.6) -> void:
	for y in range(floori(my - ry), ceili(my + ry) + 1):
		for x in range(floori(mx - rx), ceili(mx + rx) + 1):
			var q := Vector2((x + 0.5 - mx) / rx, (y + 0.5 - my) / ry)
			if q.length() <= 1.0: zet(x, y, rij, toon - q.dot(Vector2(0.5, -0.8)) * kracht)

static func _trap(t: float, x: int, y: int) -> int:
	var heel := floori(t)
	var rest := t - heel
	if rest > 0.88 and posmod(x + y, 2) == 0 or rest > 0.74 and posmod(y, 2) == 0 and posmod(x, 4) == posmod(y / 2, 2) * 2: heel += 1
	return heel

func beeld(licht: Callable) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var i := y * b + x
			if _vast[i] != -1: img.set_pixel(x, y, Color.hex(_vast[i] & 0xFFFFFFFF))
			elif _rij[i] >= 0:
				var rij: Array = _rijen[_rij[i]]
				img.set_pixel(x, y, rij[clampi(_trap(_toon[i] + licht.call(x + x0, y + y0), x + x0, y + y0), 0, rij.size() - 1)])
	return img

## Een plaat, met de donkere rand die om alles in het spel zit.
func klaar(licht: Callable, omlijn := true) -> Art.Plaat:
	var bron := beeld(licht)
	if not omlijn: return Art.Plaat.new(bron, x0, y0)
	var uit := Image.create_empty(b + 2, h + 2, false, Image.FORMAT_RGBA8)
	uit.blit_rect(bron, Rect2i(0, 0, b, h), Vector2i(1, 1))
	for y in h + 2:
		for x in b + 2:
			if uit.get_pixel(x, y).a > 0.0: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d - Vector2i(1, 1)
				if q.x < 0 or q.y < 0 or q.x >= b or q.y >= h: continue
				var c := bron.get_pixelv(q)
				if c.a < 1.0: continue
				uit.set_pixel(x, y, Color(c.r * 0.52, c.g * 0.50, c.b * 0.56, 1.0))
				break
	var vak_ := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(vak_), x0 - 1 + vak_.position.x, y0 - 1 + vak_.position.y)
