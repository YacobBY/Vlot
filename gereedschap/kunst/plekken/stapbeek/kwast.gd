# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tas/penseel.gd"
## Het penseel van de tas, met een voetpunt erbij en met ronde vormen waar het licht echt overheen loopt (van rechtsboven, in platte trappen).
## stapbeek, moestuin, put en dashal gebruiken het alle vier. Alles in pixels vanaf het voetpunt.
##   var t := Kwast.nieuw(-24, -20, 24, 12)
##   t.bol(0, 0, 18, 9, Palet.ROOD)            # een bol; "hoek" draait hem, "bij" maakt hem donkerder, "plat" maakt hem vlakker
##   t.koker([[0, 0], [10, -4]], 5, Palet.HOUT) # een ronde staaf langs een lijn
##   return t.plaat()
const Ruis := preload("res://kern/ruis.gd")
const LICHT := Vector3(0.50, -0.62, 0.60)

static func nieuw(x0: int, y0: int, x1: int, y1: int) -> RefCounted:
	var t = load("res://plekken/stapbeek/kwast.gd").new(x1 - x0, y1 - y0)
	t.schuif = Vector2(-x0, -y0)
	return t

## Een vorm waarvan elk punt zelf zijn toon kiest: toon(Vector2) -> getal in `rij`.
func schets(waar: Rect2, binnen: Callable, toon: Callable, rij: Array, o := {}) -> void:
	var x0 := clampi(floori(waar.position.x + schuif.x) - 1, 0, _b)
	var x1 := clampi(ceili(waar.end.x + schuif.x) + 1, 0, _b)
	var y0 := clampi(floori(waar.position.y + schuif.y) - 1, 0, _h)
	var y1 := clampi(ceili(waar.end.y + schuif.y) + 1, 0, _h)
	var op: bool = o.get("op", false)
	var m := {}
	for y in range(y0, y1):
		for x in range(x0, x1):
			if op and _kl[y * _b + x] == null: continue
			if binnen.call(Vector2(x + 0.5, y + 0.5) - schuif): m[y * _b + x] = true
	var lijn: float = o.get("lijn", 0.28)
	if lijn > 0.0 and not op:
		var uit := {}
		for i: int in m:
			for q: int in [i - 1, i + 1, i - _b, i + _b]:
				if q < 0 or q >= _kl.size() or m.has(q) or _kl[q] == null: continue
				if absi(q % _b - i % _b) > 1: continue
				uit[q] = (_kl[q] as Color).darkened(lijn)
		for q: int in uit: _kl[q] = uit[q]
	for i: int in m:
		_kl[i] = rij[clampi(floori(toon.call(Vector2(i % _b + 0.5, i / _b + 0.5) - schuif)), 0, rij.size() - 1)]

## Een bol (of ei). `rij` loopt van licht naar donker; "bij" schuift de tonen op, "sterk" = hoeveel trappen het licht maakt.
func bol(cx: float, cy: float, rx: float, ry: float, rij: Array, o := {}) -> void:
	var h := deg_to_rad(o.get("hoek", 0.0))
	var bij: float = o.get("bij", 0.0)
	var sterk: float = o.get("sterk", 1.0) * rij.size()
	var plat: float = o.get("plat", 1.0)
	var c := Vector2(cx, cy)
	var r := maxf(rx, ry) + 1.0
	schets(Rect2(cx - r, cy - r, r * 2, r * 2),
		func(q: Vector2) -> bool:
			var d := (q - c).rotated(-h)
			return d.x * d.x / (rx * rx) + d.y * d.y / (ry * ry) <= 1.0,
		func(q: Vector2) -> float:
			var d := (q - c).rotated(-h)
			var n := Vector2(d.x / rx, d.y / ry)
			var z := sqrt(maxf(0.0, 1.0 - n.length_squared()))
			n = n.rotated(h) * plat
			var l := n.x * LICHT.x + n.y * LICHT.y + z * LICHT.z
			return (0.80 - l) * 0.52 * sterk + bij, rij, o)

## Een ronde staaf langs een lijn van punten; "punt" = de dikte aan het eind.
func koker(punten: Array, dik: float, rij: Array, o := {}) -> void:
	var l := PackedVector2Array()
	for q in punten: l.append(Vector2(q[0], q[1]))
	var eind: float = o.get("punt", dik)
	var bij: float = o.get("bij", 0.0)
	var k := Rect2(l[0], Vector2.ZERO)
	for q in l: k = k.expand(q)
	var n := l.size() - 1
	var zoek := func(q: Vector2) -> Vector3:                                  # [afstand in stralen, kant x, kant y]
		var beste := Vector3(9, 0, 0)
		for i in n:
			var p := Geometry2D.get_closest_point_to_segment(q, l[i], l[i + 1])
			var t := (i + p.distance_to(l[i]) / maxf(0.01, l[i].distance_to(l[i + 1]))) / n
			var r := lerpf(dik, eind, t) / 2.0
			var d := q.distance_to(p) / r
			if d < beste.x: beste = Vector3(d, (q.x - p.x) / r, (q.y - p.y) / r)
		return beste
	schets(k.grow(maxf(dik, eind) / 2.0 + 1.0), func(q: Vector2) -> bool: return zoek.call(q).x <= 1.0,
		func(q: Vector2) -> float:
			var d: Vector3 = zoek.call(q)
			var l2 := d.y * LICHT.x + d.z * LICHT.y + sqrt(maxf(0.0, 1.0 - d.x * d.x)) * LICHT.z
			return (0.80 - l2) * 0.52 * rij.size() + bij, rij, o)

## Een veelhoek in een toon, of met een toon per punt (Callable).
func vlak(punten: Array, rij: Array, toon = 2, o := {}) -> void:
	var p := PackedVector2Array()
	var k := Rect2(punten[0][0], punten[0][1], 0, 0)
	for q in punten:
		p.append(Vector2(q[0], q[1]))
		k = k.expand(Vector2(q[0], q[1]))
	schets(k, func(q: Vector2) -> bool: return Geometry2D.is_point_in_polygon(q, p), toon if toon is Callable else func(_q: Vector2) -> float: return float(toon), rij, o)

## Een ovaal in een toon.
func schijf(cx: float, cy: float, rx: float, ry: float, rij: Array, toon = 2, o := {}) -> void:
	var h := deg_to_rad(o.get("hoek", 0.0))
	var r := maxf(rx, ry) + 1.0
	schets(Rect2(cx - r, cy - r, r * 2, r * 2), func(q: Vector2) -> bool:
		var d := (q - Vector2(cx, cy)).rotated(-h)
		return d.x * d.x / (rx * rx) + d.y * d.y / (ry * ry) <= 1.0, toon if toon is Callable else func(_q: Vector2) -> float: return float(toon), rij, o)

## Vloeiende lijn door de punten, als lijst van [x, y].
static func bocht(punten: Array, stap := 2.0) -> Array:
	var c := Curve2D.new()
	for i in punten.size():
		var p := Vector2(punten[i][0], punten[i][1])
		var a := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var e := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(p, (a - e) / 6.0, (e - a) / 6.0)
	var uit: Array = []
	var lang := c.get_baked_length()
	var n := maxi(1, int(lang / stap))
	for i in n + 1:
		var q := c.sample_baked(lang * i / n)
		uit.append([q.x, q.y])
	return uit

## Losse stipjes [x, y] in een kleur, vanaf het voetpunt.
func stippen(plekken: Array, k: Color) -> void:
	for q in plekken: _stip(floori(q[0]), floori(q[1]), k)

## Klaar: bijgesneden, met het voetpunt op zijn plaats.
func plaat(omlijn := true) -> Art.Plaat:
	return snij(klaar(omlijn), -int(schuif.x), -int(schuif.y))

static func snij(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x <= 0: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## Platen op elkaar, van onder naar boven; elk is [Plaat, dx, dy].
static func stapel(l: Array) -> Art.Plaat:
	var r := Rect2i(l[0][0].dx + l[0][1], l[0][0].dy + l[0][2], 1, 1)
	for q in l: r = r.merge(Rect2i(q[0].dx + q[1], q[0].dy + q[2], q[0].img.get_width(), q[0].img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q in l:
		var bron: Image = q[0].img.duplicate()
		bron.convert(Image.FORMAT_RGBA8)
		img.blend_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)
