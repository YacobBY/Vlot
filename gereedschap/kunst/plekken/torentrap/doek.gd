# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een doek voor een plek die je recht van voren ziet. Van Baab (beeld1/doek.gd, zelfde licentie), met een paar vormen erbij.
## Een pixel onthoudt geen kleur maar een rij kleuren, van vol licht naar diepe schaduw, en een toon daarin; het licht komt er pas bij het
## afmaken bij. Zo loopt het licht over hout en steen tegelijk, en blijft het palet klein.
const LEEG := -1
var b: int
var h: int
var _rijen: Array = []
var _nr := {}
var _rij := PackedInt32Array()
var _toon := PackedFloat32Array()
var _vast := PackedInt32Array()
var merk := 0                              ## staat dit op 1, dan hoort wat je nu tekent bij iets dat rechtop staat: licht op de vloer valt er niet op
var _merk := PackedByteArray()

func _init(breed := 270, hoog := 360) -> void:
	b = breed
	h = hoog
	_rij.resize(b * h)
	_toon.resize(b * h)
	_vast.resize(b * h)
	_merk.resize(b * h)
	_rij.fill(LEEG)
	_vast.fill(LEEG)

func zet(x: int, y: int, rij: Array, toon: float) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	if not _nr.has(rij):
		_nr[rij] = _rijen.size()
		_rijen.append(rij)
	var i := y * b + x
	_rij[i] = _nr[rij]
	_toon[i] = toon
	_vast[i] = LEEG
	_merk[i] = merk

func tint(x: int, y: int, erbij: float) -> void:
	if x >= 0 and y >= 0 and x < b and y < h: _toon[y * b + x] += erbij

func kleur(x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < b and y < h: _vast[y * b + x] = k.to_rgba32()

func staat(x: int, y: int) -> bool: return _merk[y * b + x] == 1

func vol(x: int, y: int) -> bool:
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

func streep(a: Vector2, c: Vector2, dik: float, rij: Array, toon: float, rand := 2.5) -> void:
	var r := Rect2(a, Vector2.ZERO).expand(c).grow(dik + 1.0)
	vorm(Rect2i(r), rij, func(x: int, y: int) -> bool: return Vector2(x + 0.5, y + 0.5).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x + 0.5, y + 0.5), a, c)) <= dik / 2.0, toon, rand)

static func trap(t: float, x: int, y: int) -> int:
	var heel := floori(t)
	var rest := t - heel
	if rest > 0.86 and (x + y) % 2 == 0 or rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2: heel += 1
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
				img.set_pixel(x, y, rij[clampi(trap(_toon[i] + float(licht.call(x, y)), x, y), 0, rij.size() - 1)])
	return img
