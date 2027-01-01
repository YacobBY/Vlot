# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het doek van de plekken onderweg (nachttrein, luchtballon, woonwagen, wegrestaurant). Samengevoegd uit plekken/loketten/vel.gd en plekken/hotelhal/vel.gd (zelfde eigenaar, GPL-3.0-or-later).
## Een pixel onthoudt geen kleur maar een rij van tien kleuren (rijen.gd), van vol licht naar diepe schaduw, en een toon daarin; het licht komt er pas bij het afmaken bij.
## Alles is in pixels van de plek. `toon` is een getal, of f(x, y) -> getal, met null = hier niets.
##   var d := Doek.new(0, 0, 270, 360)                      links, boven, breed, hoog
##   d.vak(10, 20, 40, 60, R.HOUT, 3)                       gewoon gevuld
##   d.blok(10, 20, 40, 60, R.HOUT, 3, {"rond": 4})         met een lichte en een donkere kant
##   d.vh([[0, 0], [9, 4], [3, 8]], R.GOUD, 2)              veelhoek       d.ov(16, 16, 9, 7, R.GOUD, 2, {"bol": true})    ovaal
##   d.st([[4, 28], [28, 4]], 3.0, R.HOUT, 2)               streep         d.slinger(...)  vloeiend door de punten
##   d.plaat(licht)                                         uitgesneden met een donkere rand; het voetpunt is pixel (0, 0) van de plek
const Art := preload("res://kern/art.gd")
const LEEG := -1

var x0: int
var y0: int
var b: int
var h: int
var _rijen: Array = []
var _nr := {}
var _vorige: Array = []
var _vorignr := -1
var _rij := PackedInt32Array()
var _toon := PackedFloat32Array()
var _vast := PackedInt64Array()

func _init(links := 0, boven := 0, breed := 270, hoog := 360) -> void:
	x0 = links
	y0 = boven
	b = breed
	h = hoog
	_rij.resize(b * h)
	_rij.fill(LEEG)
	_toon.resize(b * h)
	_vast.resize(b * h)
	_vast.fill(LEEG)

func _i(x: int, y: int) -> int: return (y - y0) * b + x - x0 if x >= x0 and y >= y0 and x < x0 + b and y < y0 + h else -1

func zet(x: int, y: int, rij: Array, toon: float) -> void:
	var i := _i(x, y)
	if i < 0: return
	if not is_same(rij, _vorige):
		_vorige = rij
		if not _nr.has(rij):
			_nr[rij] = _rijen.size()
			_rijen.append(rij)
		_vorignr = _nr[rij]
	_rij[i] = _vorignr
	_toon[i] = toon
	_vast[i] = LEEG

## Een vaste kleur, waar het licht niets aan verandert.
func kleur(x: int, y: int, k: Color) -> void:
	var i := _i(x, y)
	if i >= 0: _vast[i] = k.to_rgba32()

func vol(x: int, y: int) -> bool:
	var i := _i(x, y)
	return i >= 0 and (_rij[i] != LEEG or _vast[i] != LEEG)

func wis(x: int, y: int) -> void:
	var i := _i(x, y)
	if i < 0: return
	_rij[i] = LEEG
	_vast[i] = LEEG

func tint(x: int, y: int, erbij: float) -> void:
	var i := _i(x, y)
	if i >= 0: _toon[i] += erbij

func vak(xa: int, ya: int, xb: int, yb: int, rij: Array, toon: Variant) -> void:
	for y in range(maxi(ya, y0), mini(yb, y0 + h)):
		for x in range(maxi(xa, x0), mini(xb, x0 + b)):
			var t: Variant = toon.call(x, y) if toon is Callable else toon
			if t != null: zet(x, y, rij, t)

## Opties: kant (1.0: hoeveel lichter rechts en boven, en donkerder links en onder; 0 = vlak), lijn (2.4: zoveel donkerder wordt wat eronder ligt, net buiten de vorm; 0 = geen),
## op (true: alleen op wat er al staat), bol (true: rond geschaduwd, met `kracht`).
func vorm(waar: Rect2, binnen: Callable, rij: Array, toon: Variant, o := {}) -> void:
	var r := Rect2i(Rect2i(waar.grow(1.0)).grow(1).intersection(Rect2i(x0, y0, b, h)))
	if r.size.x <= 0 or r.size.y <= 0: return
	var op: bool = o.get("op", false)
	var bw := r.size.x + 2
	var bh := r.size.y + 2
	var m := PackedByteArray()
	m.resize(bw * bh)
	for y in r.size.y:
		for x in r.size.x:
			if op and not vol(x + r.position.x, y + r.position.y): continue
			if binnen.call(Vector2(x + r.position.x + 0.5, y + r.position.y + 0.5)): m[(y + 1) * bw + x + 1] = 1
	var lijn: float = o.get("lijn", 2.4)
	if lijn > 0.0 and not op:
		for y in r.size.y:
			for x in r.size.x:
				var i := (y + 1) * bw + x + 1
				if m[i] == 0 and (m[i - 1] | m[i + 1] | m[i - bw] | m[i + bw]) == 1: tint(x + r.position.x, y + r.position.y, lijn)
	var bol: bool = o.get("bol", false)
	var kracht: float = o.get("kracht", 1.7)
	var kant: float = o.get("kant", 1.0)
	var midden := waar.get_center()
	for y in r.size.y:
		for x in r.size.x:
			var i := (y + 1) * bw + x + 1
			if m[i] == 0: continue
			var px := x + r.position.x
			var py := y + r.position.y
			var t: Variant = toon.call(px, py) if toon is Callable else toon
			if t == null: continue
			if bol: t += -((Vector2(px + 0.5, py + 0.5) - midden) / (waar.size * 0.5)).dot(Vector2(0.5, -0.8)) * kracht
			elif kant > 0.0:
				if m[i - bw] == 0 or m[i + 1] == 0: t -= kant
				elif m[i + bw] == 0 or m[i - 1] == 0: t += kant
			zet(px, py, rij, t)

func blok(xa: float, ya: float, xb: float, yb: float, rij: Array, toon: Variant, o := {}) -> void:
	var rond: float = o.get("rond", 0.0)
	vorm(Rect2(xa, ya, xb - xa, yb - ya), func(q: Vector2) -> bool: return in_blok(q, xa, ya, xb, yb, rond), rij, toon, o)

static func in_blok(q: Vector2, xa: float, ya: float, xb: float, yb: float, rond := 0.0) -> bool:
	var d := (q - Vector2(xa + xb, ya + yb) * 0.5).abs() - Vector2(xb - xa, yb - ya) * 0.5
	if d.x > 0.0 or d.y > 0.0: return false
	d += Vector2(rond, rond)
	return rond <= 0.0 or minf(d.x, d.y) < 0.0 or d.length() <= rond

func vh(punten: Array, rij: Array, toon: Variant, o := {}) -> void:
	var p := PackedVector2Array()
	for q: Array in punten: p.append(Vector2(q[0], q[1]))
	vorm(kader(punten), func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, p), rij, toon, o)

## Een ovaal; `hoek` in graden, met de klok mee.
func ov(cx: float, cy: float, rx: float, ry: float, rij: Array, toon: Variant, o := {}) -> void:
	var a := deg_to_rad(-float(o.get("hoek", 0.0)))
	var rr := Vector2(rx, ry) if a == 0.0 else Vector2(maxf(rx, ry), maxf(rx, ry))
	vorm(Rect2(Vector2(cx, cy) - rr, rr * 2.0), func(q: Vector2) -> bool: return ((q - Vector2(cx, cy)).rotated(a) / Vector2(rx, ry)).length_squared() <= 1.0, rij, toon, o)

func st(punten: Array, dik: float, rij: Array, toon: Variant, o := {}) -> void:
	vorm(kader(punten).grow(dik * 0.5 + 1.0), func(q: Vector2) -> bool: return tot_lijn(q, punten) <= dik * 0.5, rij, toon, o)

func slinger(punten: Array, dik: float, rij: Array, toon: Variant, o := {}) -> void: st(vloeiend(punten), dik, rij, toon, o)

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

static func kader(punten: Array) -> Rect2:
	var k := Rect2(punten[0][0], punten[0][1], 0, 0)
	for q: Array in punten: k = k.expand(Vector2(q[0], q[1]))
	return k

## Letters: een Color, of [rij, toon].
func stempel(x: int, y: int, regels: Array, letters: Dictionary) -> void:
	for j in regels.size():
		for i in regels[j].length():
			var q = letters.get(regels[j][i])
			if q is Color: kleur(x + i, y + j, q)
			elif q != null: zet(x + i, y + j, q[0], q[1])

## Een breuk wordt een smalle overgang van stippen, zoals in de luchten van plekbouw.gd.
static func trap(t: float, x: int, y: int) -> int:
	var heel := floori(t)
	var rest := t - heel
	if rest > 0.92 and posmod(x + y, 2) == 0 or rest > 0.84 and posmod(y, 2) == 0 and posmod(x, 4) == posmod(y / 2, 2) * 2: heel += 1
	return heel

## `licht(x, y)`: zoveel trappen onder vol licht.
func beeld(licht: Callable) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var i := y * b + x
			if _vast[i] != LEEG: img.set_pixel(x, y, Color.hex(_vast[i]))
			elif _rij[i] != LEEG:
				var rij: Array = _rijen[_rij[i]]
				img.set_pixel(x, y, rij[clampi(trap(_toon[i] + float(licht.call(x + x0, y + y0)), x + x0, y + y0), 0, rij.size() - 1)])
	return img

## Een plaat met een donkere rand erom; `gloed` is een Image van dezelfde maat die er (half doorzichtig) onder komt.
func plaat(licht: Callable, omlijn := true, gloed: Image = null) -> Art.Plaat:
	var bron := beeld(licht)
	var uit := Image.create_empty(b + 2, h + 2, false, Image.FORMAT_RGBA8)
	uit.blit_rect(bron, Rect2i(0, 0, b, h), Vector2i(1, 1))
	if omlijn:
		for y in h + 2:
			for x in b + 2:
				if uit.get_pixel(x, y).a > 0.0: continue
				for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
					var q := Vector2i(x, y) + d - Vector2i(1, 1)
					if q.x < 0 or q.y < 0 or q.x >= b or q.y >= h: continue
					var c := bron.get_pixelv(q)
					if c.a < 1.0: continue
					uit.set_pixel(x, y, Color(c.r * 0.50, c.g * 0.48, c.b * 0.56, 1.0))
					break
	if gloed != null:
		for y in h: for x in b: if uit.get_pixel(x + 1, y + 1).a == 0.0 and gloed.get_pixel(x, y).a > 0.0: uit.set_pixel(x + 1, y + 1, gloed.get_pixel(x, y))
	var vak_ := uit.get_used_rect()
	if vak_.size.x <= 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(uit.get_region(vak_), x0 - 1 + vak_.position.x, y0 - 1 + vak_.position.y)
