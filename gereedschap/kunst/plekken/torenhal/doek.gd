# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een doek voor een plek die je recht van voren ziet. Van Baab (beeld1/doek.gd) en de torentrap (plekken/torentrap/doek.gd), zelfde licentie; erbij: veelhoeken, en `oy`.
## Een pixel onthoudt geen kleur maar een rij kleuren, van vol licht naar diepe schaduw, en een toon daarin; het licht komt er pas bij het afmaken bij.
## `oy`: zoveel rijen boven rij 0 van het beeld. Je geeft overal gewoon de rij in het beeld; die mag dus ook onder nul zijn.
const LEEG := -1
static var glad := false                    ## true: waar de buren precies dezelfde toon hebben komt geen stippeltjespatroon (voor plekken zonder verlopend licht)
var b: int
var h: int
var oy := 0
var _rijen: Array = []
var _nr := {}
var _rij := PackedInt32Array()
var _toon := PackedFloat32Array()
var _vast := PackedInt32Array()

func _init(breed := 270, hoog := 360, boven := 0) -> void:
	b = breed
	h = hoog
	oy = boven
	_rij.resize(b * h)
	_toon.resize(b * h)
	_vast.resize(b * h)
	_rij.fill(LEEG)
	_vast.fill(LEEG)

func zet(x: int, y: int, rij: Array, toon: float) -> void:
	y += oy
	if x < 0 or y < 0 or x >= b or y >= h: return
	if not _nr.has(rij):
		_nr[rij] = _rijen.size()
		_rijen.append(rij)
	var i := y * b + x
	_rij[i] = _nr[rij]
	_toon[i] = toon
	_vast[i] = LEEG

func tint(x: int, y: int, erbij: float) -> void:
	y += oy
	if x >= 0 and y >= 0 and x < b and y < h: _toon[y * b + x] += erbij

func kleur(x: int, y: int, k: Color) -> void:
	y += oy
	if x >= 0 and y >= 0 and x < b and y < h: _vast[y * b + x] = k.to_rgba32()

func vol(x: int, y: int) -> bool:
	y += oy
	return x >= 0 and y >= 0 and x < b and y < h and (_rij[y * b + x] != LEEG or _vast[y * b + x] != LEEG)

func blok(x0: int, y0: int, x1: int, y1: int, rij: Array, toon) -> void:
	for y in range(y0, y1): for x in range(x0, x1): zet(x, y, rij, toon.call(x, y) if toon is Callable else float(toon))

## Een vorm met een donkere rand links en onder, en een lichte rechts en boven. `binnen(x, y)`, `toon(x, y)` of een getal.
func vorm(waar: Rect2i, rij: Array, binnen: Callable, toon, rand := 3.0) -> void:
	for y in range(waar.position.y, waar.end.y):
		for x in range(waar.position.x, waar.end.x):
			if not binnen.call(x, y): continue
			var t: float = toon.call(x, y) if toon is Callable else float(toon)
			if not binnen.call(x, y + 1) or not binnen.call(x - 1, y): t += rand
			elif not binnen.call(x + 1, y) or not binnen.call(x, y - 1): t -= 0.9
			zet(x, y, rij, t)

func ovaal(cx: float, cy: float, rx: float, ry: float, rij: Array, toon, rand := 2.5) -> void:
	vorm(Rect2i(floori(cx - rx) - 1, floori(cy - ry) - 1, ceili(rx * 2.0) + 3, ceili(ry * 2.0) + 3), rij,
		func(x: int, y: int) -> bool: return Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length() <= 1.0, toon, rand)

func streep(a: Vector2, c: Vector2, dik: float, rij: Array, toon, rand := 2.5) -> void:
	var r := Rect2(a, Vector2.ZERO).expand(c).grow(dik + 1.0)
	vorm(Rect2i(r), rij, func(x: int, y: int) -> bool: return Vector2(x + 0.5, y + 0.5).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x + 0.5, y + 0.5), a, c)) <= dik / 2.0, toon, rand)

## Een veelhoek zonder rand, regel voor regel gevuld.
func veel(p: Array, rij: Array, toon) -> void:
	var y0 := 1e9
	var y1 := -1e9
	for q: Vector2 in p:
		y0 = minf(y0, q.y)
		y1 = maxf(y1, q.y)
	for y in range(maxi(-oy, floori(y0)), mini(h - oy, ceili(y1) + 1)):
		var yy := y + 0.5
		var xs: Array = []
		for i in p.size():
			var a: Vector2 = p[i]
			var c: Vector2 = p[(i + 1) % p.size()]
			if (a.y <= yy) != (c.y <= yy): xs.append(a.x + (yy - a.y) / (c.y - a.y) * (c.x - a.x))
		xs.sort()
		for k in range(0, xs.size() - 1, 2):
			for x in range(maxi(0, ceili(xs[k] - 0.5)), mini(b, ceili(xs[k + 1] - 0.5))):
				zet(x, y, rij, toon.call(x, y) if toon is Callable else float(toon))

static func trap(t: float, x: int, y: int) -> int:
	var heel := floori(t)
	var rest := t - heel
	if rest > 0.86 and (x + y) % 2 == 0 or rest > 0.72 and y % 2 == 0 and posmod(x, 4) == posmod(y / 2, 2) * 2: heel += 1
	return heel

## `licht(x, y)`: zoveel trappen onder vol licht. Wat leeg is blijft doorzichtig.
func klaar(licht: Callable) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var i := y * b + x
			if _vast[i] != LEEG: img.set_pixel(x, y, Color.hex(_vast[i]))
			elif _rij[i] != LEEG:
				var rij: Array = _rijen[_rij[i]]
				var t := _toon[i] + float(licht.call(x, y - oy))
				var vlak: bool = glad and x > 0 and x < b - 1 and absf(_toon[i - 1] - _toon[i]) < 0.005 and absf(_toon[i + 1] - _toon[i]) < 0.005
				img.set_pixel(x, y, rij[clampi(roundi(t - 0.12) if vlak else trap(t, x, y), 0, rij.size() - 1)])
	return img
