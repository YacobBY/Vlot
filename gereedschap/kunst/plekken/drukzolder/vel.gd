# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een doek om recht van voren te tekenen. Een pixel onthoudt geen kleur maar een rij van tien kleuren (van vol licht naar diepe schaduw) en een toon daarin; het licht komt er
## pas bij het afmaken bij. Overgenomen uit Baab (beeld1/doek.gd en plekken/werkplaats/vel.gd, zelfde licentie), hier samen in een bestand.
##   v.blok(x0, y0, x1, y1, RIJ, 1)   v.vh([[x, y], ...], RIJ, 2)   v.ov(x, y, rx, ry, RIJ, 1, {"bol": true})   v.st([[x, y], ...], dik, RIJ, 1)   v.omlijn()   v.plaat(voet, licht)
const Art := preload("res://kern/art.gd")
const LEEG := -1

var b: int
var h: int
var _rijen: Array = []                      ## elke rij is een Array[Color]
var _nr := {}                               ## de rij -> haar nummer
var _rij := PackedInt32Array()
var _toon := PackedInt32Array()
var _vast := PackedInt32Array()

func _init(breed := 270, hoog := 360) -> void:
	b = breed
	h = hoog
	for a: PackedInt32Array in [_rij, _toon, _vast]: a.resize(b * h)
	_rij.fill(LEEG)
	_vast.fill(LEEG)

func _rijnr(rij: Array) -> int:
	if not _nr.has(rij):
		_nr[rij] = _rijen.size()
		_rijen.append(rij)
	return _nr[rij]

func zet(x: int, y: int, rij: Array, toon: int) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_merk(x, y)
	var i := y * b + x
	_rij[i] = _rijnr(rij)
	_toon[i] = toon
	_vast[i] = LEEG

## Maakt wat er al staat lichter (onder nul) of donkerder.
func tint(x: int, y: int, erbij: int) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_toon[y * b + x] += erbij

func kleur(x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_merk(x, y)
	_vast[y * b + x] = (k if k != Color.WHITE else Color("#FFFFFE")).to_rgba32()      # zuiver wit is in 32 bits -1, en dat betekent hier "leeg"

func vul(waar: Rect2i, rij: Array, f: Callable) -> void:
	for y in range(maxi(0, waar.position.y), mini(h, waar.end.y)):
		for x in range(maxi(0, waar.position.x), mini(b, waar.end.x)):
			var t = f.call(x, y)
			if t != null: zet(x, y, rij, t)

## Een vorm met een donkere rand, rechts en boven iets lichter; `toon` = f(x, y) voor wat erbinnen ligt.
func vorm(waar: Rect2i, rij: Array, binnen: Callable, toon: Callable) -> void:
	for y in range(waar.position.y, waar.end.y):
		for x in range(waar.position.x, waar.end.x):
			if not binnen.call(x, y): continue
			var t: int = toon.call(x, y)
			if not binnen.call(x - 1, y) or not binnen.call(x, y + 1): t += 3
			elif not binnen.call(x + 1, y) or not binnen.call(x, y - 1): t += 2
			zet(x, y, rij, t)

func stempel(x: int, y: int, rijen: Array, letters: Dictionary) -> void:
	for j in rijen.size():
		for i in rijen[j].length():
			var q = letters.get(rijen[j][i])
			if q is Color: kleur(x + i, y + j, q)
			elif q != null: zet(x + i, y + j, q[0], q[1])

## Een breuk wordt een smalle overgang van stippen, zoals in de luchten van plekbouw.gd.
static func trap(t: float, x: int, y: int) -> int:
	var heel := floori(t)
	var rest := t - heel
	if rest > 0.90 and (x + y) % 2 == 0 or rest > 0.80 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2: heel += 1
	return heel

func klaar(licht: Callable) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var i := y * b + x
			if _vast[i] != LEEG: img.set_pixel(x, y, Color.hex(_vast[i]))
			elif _rij[i] != LEEG:
				var rij: Array = _rijen[_rij[i]]
				img.set_pixel(x, y, rij[clampi(_toon[i] + trap(licht.call(x, y), x, y), 0, rij.size() - 1)])
	return img


var _x0 := 9999                     ## tussen deze kolommen en rijen staat er iets
var _y0 := 9999
var _x1 := -1
var _y1 := -1

func _merk(x: int, y: int) -> void:
	if x < _x0: _x0 = maxi(0, x)
	if y < _y0: _y0 = maxi(0, y)
	if x > _x1: _x1 = mini(b - 1, x)
	if y > _y1: _y1 = mini(h - 1, y)

func vol(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < b and y < h and (_rij[y * b + x] != LEEG or _vast[y * b + x] != LEEG)

func wis(x: int, y: int) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_rij[y * b + x] = LEEG
	_vast[y * b + x] = LEEG

## Elke pixel van `waar` waar `binnen` klopt. Opties: kant (true: de rand rechts en boven een trap lichter, links en onder een trap donkerder), lijn (true: een donker lijntje op
## wat er al stond, net buiten de vorm), op (true: alleen op wat er al staat), bol (true: banden rond een lichtpunt rechtsboven).
func _vorm(waar: Rect2, binnen: Callable, rij: Array, toon: Variant, o: Dictionary) -> void:
	var r := Rect2i(Rect2i(waar.grow(1.0)).intersection(Rect2i(0, 0, b, h)))
	var m := {}
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if o.get("op", false) and not vol(x, y): continue
			if binnen.call(Vector2(x + 0.5, y + 0.5)): m[Vector2i(x, y)] = true
	if o.get("lijn", true) and not o.get("op", false):
		var om := {}
		for q: Vector2i in m: for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: if not m.has(q + d) and vol(q.x + d.x, q.y + d.y): om[q + d] = true
		for q: Vector2i in om: tint(q.x, q.y, 3)
	for q: Vector2i in m:
		var t: Variant = toon.call(q.x, q.y) if toon is Callable else toon
		if t == null: continue
		if o.get("bol", false):
			var u := (Vector2(q) + Vector2(0.5, 0.5) - waar.get_center()) / (waar.size * 0.5)
			var af := (u - Vector2(0.34, -0.40)).length()
			t += -1 if af < 0.42 else 0 if af < 1.0 else 1 if af < 1.34 else 2
		elif o.get("kant", true):
			if not m.has(q + Vector2i.UP) or not m.has(q + Vector2i.RIGHT): t -= 1
			elif not m.has(q + Vector2i.DOWN) or not m.has(q + Vector2i.LEFT): t += 1
		zet(q.x, q.y, rij, t)

func blok(x0: float, y0: float, x1: float, y1: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	var rond: float = o.get("rond", 0.0)
	var m := Vector2(x0 + x1, y0 + y1) * 0.5
	var half := Vector2(x1 - x0, y1 - y0) * 0.5
	_vorm(Rect2(x0, y0, x1 - x0, y1 - y0), func(q: Vector2) -> bool:
		var d := (q - m).abs() - half
		if d.x > 0.0 or d.y > 0.0: return false
		d += Vector2(rond, rond)
		return rond <= 0.0 or minf(d.x, d.y) < 0.0 or d.length() <= rond, rij, toon, o)

func vh(punten: Array, rij: Array, toon: Variant = 1, o := {}) -> void:
	var p := PackedVector2Array()
	for q: Array in punten: p.append(Vector2(q[0], q[1]))
	_vorm(_kader(punten), func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, p), rij, toon, o)

func ov(cx: float, cy: float, rx: float, ry: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	_vorm(Rect2(cx - rx, cy - ry, 2.0 * rx, 2.0 * ry), func(q: Vector2) -> bool: return ((q - Vector2(cx, cy)) / Vector2(rx, ry)).length_squared() <= 1.0, rij, toon, o)

func st(punten: Array, dik: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	_vorm(_kader(punten).grow(dik * 0.5 + 1.0), func(q: Vector2) -> bool: return tot_lijn(q, punten) <= dik * 0.5, rij, toon, o)

## Een vloeiende lijn door de punten.
func slinger(punten: Array, dik: float, rij: Array, toon: Variant = 1, o := {}) -> void: st(vloeiend(punten), dik, rij, toon, o)

static func vloeiend(punten: Array) -> Array:
	var c := Curve2D.new()
	for i in punten.size():
		var a := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var z := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(Vector2(punten[i][0], punten[i][1]), (a - z) / 6.0, (z - a) / 6.0)
	return Array(c.tessellate(4, 5.0)).map(func(q: Vector2) -> Array: return [q.x, q.y])

static func tot_lijn(q: Vector2, punten: Array) -> float:
	var d := INF
	for i in punten.size() - 1: d = minf(d, q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, Vector2(punten[i][0], punten[i][1]), Vector2(punten[i + 1][0], punten[i + 1][1]))))
	return sqrt(d)

static func _kader(punten: Array) -> Rect2:
	var k := Rect2(punten[0][0], punten[0][1], 0, 0)
	for q: Array in punten: k = k.expand(Vector2(q[0], q[1]))
	return k

## Een donkere lijn van een pixel om alles wat er staat; `toon` erbij.
func omlijn(toon := 5) -> void:
	var bij := []
	for y in range(maxi(0, _y0 - 1), mini(h, _y1 + 2)):
		for x in range(maxi(0, _x0 - 1), mini(b, _x1 + 2)):
			if vol(x, y): continue
			for d: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT]:
				var i := (y + d.y) * b + x + d.x
				if not vol(x + d.x, y + d.y) or _rij[i] == LEEG: continue
				bij.append([x, y, _rijen[_rij[i]], maxi(_toon[i] + 2, toon)])
				break
	for q: Array in bij: zet(q[0], q[1], q[2], q[3])

## Uitgesneden, met het licht `licht` (f(x, y) -> trappen), als plaat met dit voetpunt.
func plaat(voet: Vector2i, licht: Callable) -> Art.Plaat:
	var vak := Rect2i(_x0, _y0, _x1 - _x0 + 1, _y1 - _y0 + 1)
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	for y in vak.size.y:
		for x in vak.size.x:
			var i := (y + _y0) * b + x + _x0
			if _vast[i] != LEEG: img.set_pixel(x, y, Color.hex(_vast[i]))
			elif _rij[i] != LEEG:
				var rij: Array = _rijen[_rij[i]]
				img.set_pixel(x, y, rij[clampi(_toon[i] + trap(licht.call(x + _x0, y + _y0), x + _x0, y + _y0), 0, rij.size() - 1)])
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), _x0 + r.position.x - voet.x, _y0 + r.position.y - voet.y)
