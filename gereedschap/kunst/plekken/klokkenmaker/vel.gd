# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het doek van de winkels en werkplaatsen (klokkenmaker, poppenmaker, kapper, letterzetterij): alles is recht van voren gezien.
## Overgenomen uit plekken/loketten/vel.gd (zelfde eigenaar, GPL-3.0-or-later), met plak(), veeg() en een snellere _rijnr() erbij.
## Komt uit Baab: beeld1/doek.gd en plekken/werkplaats/vel.gd, samengevoegd (zelfde eigenaar, GPL-3.0-or-later), met een snellere _vorm().
## Een pixel onthoudt geen kleur maar een rij van tien kleuren (rijen.gd), van vol licht naar diepe schaduw, en een toon daarin; het licht komt er pas bij het afmaken bij.
## `toon` is een getal, of f(x, y) -> int, null = hier niets.
##   var v := Vel.new()
##   v.blok(136, 119, 180, 176, R.NOOT, 1)                  van (x0, y0) tot (x1, y1), met een lichte en een donkere kant; "rond": afgeronde hoeken
##   v.vh([[4, 4], [20, 6], [12, 28]], R.HOUT, 2)           veelhoek       v.ov(16, 16, 9, 7, R.GOUD, 1)       ovaal, bol geschaduwd met "bol"
##   v.st([[4, 28], [28, 4]], 3.0, R.HOUT, 1)               streep met een dikte       v.slinger(...) vloeiend door de punten
##   v.omlijn()                                             een donkere lijn om alles heen
##   v.plaat(Vector2i(158, 176), licht)                     uitgesneden, als plaat met dat voetpunt
const Art := preload("res://kern/art.gd")
const LEEG := -1

var b: int
var h: int
var _rijen: Array = []
var _nr := {}
var _rij := PackedInt32Array()
var _toon := PackedInt32Array()
var _vast := PackedInt32Array()
var _x0 := 99999
var _y0 := 99999
var _x1 := -1
var _y1 := -1

func _init(breed := 270, hoog := 360) -> void:
	b = breed
	h = hoog
	for a: PackedInt32Array in [_rij, _toon, _vast]: a.resize(b * h)
	_rij.fill(LEEG)
	_vast.fill(LEEG)

var _vorige: Array = []
var _vorig_nr := -1

func _rijnr(rij: Array) -> int:
	if _vorig_nr >= 0 and is_same(rij, _vorige): return _vorig_nr
	if not _nr.has(rij):
		_nr[rij] = _rijen.size()
		_rijen.append(rij)
	_vorige = rij
	_vorig_nr = _nr[rij]
	return _vorig_nr

func _merk(x: int, y: int) -> void:
	if x < _x0: _x0 = x
	if y < _y0: _y0 = y
	if x > _x1: _x1 = x
	if y > _y1: _y1 = y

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

## Een vaste kleur, waar het licht niets aan verandert.
func kleur(x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_merk(x, y)
	_vast[y * b + x] = k.to_rgba32()

func vol(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < b and y < h and (_rij[y * b + x] != LEEG or _vast[y * b + x] != LEEG)

func wis(x: int, y: int) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	_rij[y * b + x] = LEEG
	_vast[y * b + x] = LEEG

func vul(waar: Rect2i, rij: Array, f: Callable) -> void:
	for y in range(maxi(0, waar.position.y), mini(h, waar.end.y)):
		for x in range(maxi(0, waar.position.x), mini(b, waar.end.x)):
			var t = f.call(x, y)
			if t != null: zet(x, y, rij, t)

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
	if rest > 0.93 and (x + y) % 2 == 0 or rest > 0.86 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2: heel += 1
	return heel

## Elke pixel van `waar` waar `binnen` klopt. Opties: kant (true: de rand rechts en boven een trap lichter, links en onder een trap donkerder), lijn (true: een donker lijntje op
## wat er al stond, net buiten de vorm), op (true: alleen op wat er al staat), bol (true: banden rond een lichtpunt rechtsboven).
func _vorm(waar: Rect2, binnen: Callable, rij: Array, toon: Variant, o: Dictionary) -> void:
	var r := Rect2i(Rect2i(waar.grow(1.0)).grow(1).intersection(Rect2i(0, 0, b, h)))
	if r.size.x <= 0 or r.size.y <= 0: return
	var op: bool = o.get("op", false)
	var bw := r.size.x + 2                        # een rand van een pixel eromheen, dan hoeft er niets te worden nagekeken
	var bh := r.size.y + 2
	var m := PackedByteArray()
	m.resize(bw * bh)
	for y in r.size.y:
		for x in r.size.x:
			if op and not vol(x + r.position.x, y + r.position.y): continue
			if binnen.call(Vector2(x + r.position.x + 0.5, y + r.position.y + 0.5)): m[(y + 1) * bw + x + 1] = 1
	if o.get("lijn", true) and not op:
		for y in r.size.y:
			for x in r.size.x:
				var i := (y + 1) * bw + x + 1
				if m[i] == 0 and (m[i - 1] | m[i + 1] | m[i - bw] | m[i + bw]) == 1 and vol(x + r.position.x, y + r.position.y): tint(x + r.position.x, y + r.position.y, 3)
	var bol: bool = o.get("bol", false)
	var kant: bool = o.get("kant", true)
	var midden := waar.get_center()
	for y in r.size.y:
		for x in r.size.x:
			var i := (y + 1) * bw + x + 1
			if m[i] == 0: continue
			var px := x + r.position.x
			var py := y + r.position.y
			var t: Variant = toon.call(px, py) if toon is Callable else toon
			if t == null: continue
			if bol:
				var u := (Vector2(px + 0.5, py + 0.5) - midden) / (waar.size * 0.5)
				var af := (u - Vector2(0.34, -0.40)).length()
				t += -1 if af < 0.42 else 0 if af < 1.0 else 1 if af < 1.34 else 2
			elif kant:
				if m[i - bw] == 0 or m[i + 1] == 0: t -= 1
				elif m[i + bw] == 0 or m[i - 1] == 0: t += 1
			zet(px, py, rij, t)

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

## Een ovaal die gedraaid is (graden, met de klok mee).
func ovs(cx: float, cy: float, rx: float, ry: float, graden: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	var a := deg_to_rad(-graden)
	var r := maxf(rx, ry)
	_vorm(Rect2(cx - r, cy - r, 2.0 * r, 2.0 * r), func(q: Vector2) -> bool: return ((q - Vector2(cx, cy)).rotated(a) / Vector2(rx, ry)).length_squared() <= 1.0, rij, toon, o)

func st(punten: Array, dik: float, rij: Array, toon: Variant = 1, o := {}) -> void:
	_vorm(_kader(punten).grow(dik * 0.5 + 1.0), func(q: Vector2) -> bool: return tot_lijn(q, punten) <= dik * 0.5, rij, toon, o)

## Een vloeiende lijn door de punten.
func slinger(punten: Array, dik: float, rij: Array, toon: Variant = 1, o := {}) -> void: st(vloeiend(punten), dik, rij, toon, o)

## Een langwerpig blad van (x0, y0) naar de punt (x1, y1), dat `buig` pixels opzij doorbuigt; `breed` is de halve breedte. De helft naar het licht is een trap lichter, met een nerf.
func blad(x0: float, y0: float, x1: float, y1: float, breed: float, buig: float, rij: Array, toon := 3, o := {}) -> void:
	var a := Vector2(x0, y0)
	var z := Vector2(x1, y1)
	var d := (z - a).orthogonal().normalized()
	var midden := (a + z) * 0.5 + d * buig * 2.0
	var hart := PackedVector2Array()
	for i in 17: hart.append(a.lerp(midden, i / 16.0).lerp(midden.lerp(z, i / 16.0), i / 16.0))
	var dicht := func(q: Vector2) -> Array:                       # [afstand tot het hart met teken, halve breedte daar]
		var beste := INF
		var uit := [0.0, 0.0]
		for i in 16:
			var c := Geometry2D.get_closest_point_to_segment(q, hart[i], hart[i + 1])
			var af := q.distance_to(c)
			if af < beste:
				beste = af
				var t := (i + c.distance_to(hart[i]) / maxf(0.01, hart[i].distance_to(hart[i + 1]))) / 16.0
				uit = [af * signf((q - c).dot((hart[i + 1] - hart[i]).orthogonal())), breed * pow(sin(PI * clampf(t * 0.94 + 0.05, 0.0, 1.0)), 0.75)]
		return uit
	var kader := Rect2(a, Vector2.ZERO)
	for q in hart: kader = kader.expand(q)
	_vorm(kader.grow(breed + 1.0), func(q: Vector2) -> bool:
		var u: Array = dicht.call(q)
		return absf(u[0]) <= u[1], rij, func(x: int, y: int) -> int:
			var u: Array = dicht.call(Vector2(x + 0.5, y + 0.5))
			return toon - 1 if absf(u[0]) < 0.55 else toon + int((u[0] > 0.0) == (x1 < x0)), {"kant": false}.merged(o, true))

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
func omlijn(toon := 6) -> void:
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

func _pixel(i: int, x: int, y: int, licht: Callable) -> Color:
	if _vast[i] != LEEG: return Color.hex(_vast[i])
	var rij: Array = _rijen[_rij[i]]
	return rij[clampi(_toon[i] + trap(licht.call(x, y), x, y), 0, rij.size() - 1)]

func klaar(licht: Callable) -> Image:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var i := y * b + x
			if _vast[i] != LEEG or _rij[i] != LEEG: img.set_pixel(x, y, _pixel(i, x, y, licht))
	return img

## Uitgesneden, met het licht `licht` (f(x, y) -> zoveel trappen onder vol licht), als plaat met dit voetpunt.
func plaat(voet: Vector2i, licht: Callable) -> Art.Plaat:
	if _x1 < 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	var vak := Rect2i(_x0, _y0, _x1 - _x0 + 1, _y1 - _y0 + 1)
	var img := Image.create_empty(vak.size.x, vak.size.y, false, Image.FORMAT_RGBA8)
	for y in vak.size.y:
		for x in vak.size.x:
			var i := (y + _y0) * b + x + _x0
			if _vast[i] != LEEG or _rij[i] != LEEG: img.set_pixel(x, y, _pixel(i, x + _x0, y + _y0, licht))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), _x0 + r.position.x - voet.x, _y0 + r.position.y - voet.y)

## Zet een ander (kleiner) doek hierop, met (dx, dy) als linkerbovenhoek. Het werpt een schaduw van `diep` trappen, (sx, sy) pixels verderop, op wat er al stond.
func plak(ander, dx: int, dy: int, diep := 2, sx := -2, sy := 3) -> void:
	if ander._x1 < 0: return
	if diep > 0:
		for y in range(ander._y0, ander._y1 + 1):
			for x in range(ander._x0, ander._x1 + 1):
				if ander.vol(x, y) and not ander.vol(x + sx, y + sy): tint(x + sx + dx, y + sy + dy, diep)
	for y in range(ander._y0, ander._y1 + 1):
		for x in range(ander._x0, ander._x1 + 1):
			var i: int = y * ander.b + x
			if ander._vast[i] != LEEG: kleur(x + dx, y + dy, Color.hex(ander._vast[i]))
			elif ander._rij[i] != LEEG: zet(x + dx, y + dy, ander._rijen[ander._rij[i]], ander._toon[i])

## Een zachte schaduw op wat er al staat: een ovaal, met een rand van stippen.
func veeg(cx: float, cy: float, rx: float, ry: float, diep := 2) -> void:
	for y in range(maxi(0, int(cy - ry)), mini(h, int(cy + ry) + 1)):
		for x in range(maxi(0, int(cx - rx)), mini(b, int(cx + rx) + 1)):
			var d := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length()
			if d < 0.72: tint(x, y, diep)
			elif d < 1.0 and (x + y) % 2 == 0: tint(x, y, diep)
