# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hulpjes voor de vier plekken van Praatum binnen (telefooncel, geitcafe, fonteinhof, burgemeester): tekenen per beeldpunt op een wand,
## plaatjes over elkaar leggen, en de kleuren die ze delen met het praatplein. `wand` bouwt voort op `_wand` van plekken/beverwerk.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const PETROL: Array = [Color("#8FC7C4"), Color("#5FA6A8"), Color("#3F8790"), Color("#326D7A"), Color("#2B5766")]
const GROEN: Array = [Color("#A9C79B"), Color("#7FA884"), Color("#5B8A71"), Color("#467262"), Color("#385C54")]
const MESSING: Array = [Color("#FFEFB4"), Color("#F8D684"), Color("#E3B55C"), Color("#C08F47"), Color("#956B3F")]
const PRUIM: Array = [Color("#8E7FA0"), Color("#6F6084"), Color("#5A4D6C"), Color("#4B4059"), Color("#3E354B")]
const CREME: Array = [Color("#FFF8E8"), Color("#F9ECD0"), Color("#F0DDB8"), Color("#DFC59B"), Color("#C4A67E")]
const HONING: Array = [Color("#F4D7A4"), Color("#E6BF88"), Color("#D2A26C"), Color("#B58458"), Color("#8F664A"), Color("#6C4D40")]
const KORAAL: Array = [Color("#F7BFA6"), Color("#EB9C84"), Color("#D97C6B"), Color("#B85F5B")]
const OOG := Color("#4A3F47")
const LICHT := {"x": Vector3(0.985, 0.98, 0.985), "z": Vector3(0.90, 0.88, 0.94)}       ## hoe licht een vlak op de linker en de rechter wand is

static func doek(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func px(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Een pixel met doorzichtigheid over wat er al staat; op niets blijft hij doorzichtig.
static func meng(img: Image, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height() or k.a <= 0.0: return
	var c := img.get_pixel(x, y)
	if c.a <= 0.0 or k.a >= 1.0: img.set_pixel(x, y, k)
	elif c.a >= 1.0: img.set_pixel(x, y, Color(c.lerp(Color(k.r, k.g, k.b), k.a), 1.0))
	elif k.a > c.a: img.set_pixel(x, y, k)

static func keer(k: Color, f: Vector3) -> Color: return Color(k.r * f.x, k.g * f.y, k.b * f.z, k.a)

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(doek(1, 1), 0, 0)

static func omlijn(img: Image, f := 0.56) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.99: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := img.get_pixelv(q)
				if c.a > 0.99:
					uit.set_pixel(x, y, Color(c.r * f, c.g * f * 0.97, c.b * (f + 0.05)))
					break
	return uit

## Tekent per beeldpunt op een wand, in voxels: u langs de wand (van de hoek af), v omhoog. `f(u, v)` geeft een kleur of null.
## Het voetpunt is (u, v) = (0, 0) op de wand; `dik` voxels steekt het naar voren, met een lichte bovenkant.
static func wand(kant: String, vak: Rect2, f: Callable, dik := 0.0, rand := true) -> Art.Plaat:
	var s := 1.0 if kant == "z" else -1.0
	var u0 := vak.position.x
	var u1 := vak.end.x
	var v0 := vak.position.y
	var v1 := vak.end.y
	var lagen := roundi(dik * 2.0)
	var x0 := floori(minf(u0 * 2.0 * s, u1 * 2.0 * s)) - lagen * (1 if s > 0.0 else 0) - 2
	var x1 := ceili(maxf(u0 * 2.0 * s, u1 * 2.0 * s)) + lagen * (0 if s > 0.0 else 1) + 2
	var y0 := floori(u0 - 2.0 * v1) - 2
	var y1 := ceili(u1 - 2.0 * v0) + ceili(lagen / 2.0) + 2
	var img := doek(x1 - x0 + 1, y1 - y0 + 1)
	for laag in lagen + 1:
		var voor := laag == lagen
		var ox := -laag * s
		var oy := roundi(laag / 2.0)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var u := (x - ox + 0.5) * s / 2.0
				if u < u0 or u >= u1: continue
				var v := (u - (y - oy + 0.5)) / 2.0
				if v < v0 or v >= v1: continue
				var k = f.call(u, v)
				if k == null: continue
				var c: Color = k
				if voor: c = keer(c, LICHT[kant])
				elif f.call(u, v + 0.7) == null: c = c.lightened(0.16)
				else: c = keer(c, Vector3(0.80, 0.76, 0.84) if kant == "x" else Vector3(0.93, 0.90, 0.93))
				if c.a >= 1.0: px(img, x - x0, y - y0, c)
				else: meng(img, x - x0, y - y0, c)
	return Art.Plaat.new(omlijn(img) if rand else img, x0, y0)

## Platen over elkaar: [[Plaat, dx, dy], ...], van achter naar voren.
static func samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	var leeg := true
	for q: Array in lijst:
		var p: Art.Plaat = q[0]
		var s := Rect2i(Vector2i(p.dx + int(q[1]), p.dy + int(q[2])), p.img.get_size())
		r = s if leeg else r.merge(s)
		leeg = false
	var img := doek(r.size.x, r.size.y)
	for q: Array in lijst:
		var p: Art.Plaat = q[0]
		for y in p.img.get_height():
			for x in p.img.get_width():
				var k := p.img.get_pixel(x, y)
				if k.a > 0.0: meng(img, x + p.dx + int(q[1]) - r.position.x, y + p.dy + int(q[2]) - r.position.y, k)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een zachte gloed in trapjes, om een lamp: een plaat met alleen doorzichtig licht. `f` kleiner dan 1 maakt hem platter.
static func gloed(r: float, k: Color, sterk := 0.42, plat := 1.0) -> Art.Plaat:
	var n := ceili(r)
	var img := doek(n * 2 + 1, ceili(n * plat) * 2 + 1)
	var m := ceili(n * plat)
	for y in range(-m, m + 1):
		for x in range(-n, n + 1):
			var d := Vector2(x, y / plat).length() / r
			if d >= 1.0: continue
			var t := ceilf((1.0 - d) * 4.0 + (0.34 if (x + y) % 2 else 0.0)) / 4.0
			img.set_pixel(x + n, y + m, Color(k, minf(1.0, t) * sterk))
	return Art.Plaat.new(img, -n, -m)

static func bol(p: Vector2, r: float) -> bool: return p.length() <= r

static func lijnstuk(p: Vector2, a: Vector2, b: Vector2) -> float: return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))

## Afstand tot een rechthoek met ronde hoeken (onder nul = binnen).
static func rondvak(p: Vector2, m: Vector2, half: Vector2, r: float) -> float:
	var d := (p - m).abs() - half + Vector2(r, r)
	return Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length() + minf(maxf(d.x, d.y), 0.0) - r

## Een plat getekend plaatje (rechtop, een beeldpunt per pixel) scheef op een wand gezet. Het voetpunt is de hoek linksonder in voxels: u = 0, v = 0.
static func op_wand(kant: String, img: Image, dik := 0.0, rand := true) -> Art.Plaat:
	var b := img.get_width()
	var h := img.get_height()
	return wand(kant, Rect2(0, 0, b / 2.0, h / 2.0), func(u: float, v: float):
		var x := int(u * 2.0) if kant == "z" else b - 1 - int(u * 2.0)
		var y := h - 1 - int(v * 2.0)
		if x < 0 or y < 0 or x >= b or y >= h: return null
		var k := img.get_pixel(x, y)
		return k if k.a > 0.0 else null, dik, rand)

## Een los ding dat zijn eigen schaduw op de vloer meeneemt: haalt het spel het weg, dan blijft er niets liggen. `v` zijn de voxels van het ding, `plaat` hoe het
## eruitziet (weglaten = gewoon gebakken). `lang`: hoeveel langer de schaduw is (buiten staat de zon laag). Cellen voor (x, z) = `van` liggen in een muur.
static func met_schaduw(v: Array, plaat = null, lang := [1.0], van := Vector2i(-999, -999)) -> Art.Plaat:
	var cel := {}
	for q in v:
		var y: int = q["y"]
		if y < 0: continue
		for f: float in lang:
			var c := Vector2i(roundi(q["x"] - 0.14 * f * (y + 1.0)), roundi(q["z"] + 0.36 * f * (y + 1.0)))
			if c.x >= van.x and c.y >= van.y: cel[c] = true
	var r := Rect2i()
	var eerst := true
	for c: Vector2i in cel:
		var s := Rect2i((c.x - c.y) * 2 - 2, c.x + c.y, 4, 2)
		r = s if eerst else r.merge(s)
		eerst = false
	var img := doek(r.size.x, r.size.y)
	for c: Vector2i in cel:
		var m := Vector2i((c.x - c.y) * 2, c.x + c.y) - r.position
		for j in 2: for i in range(-2 if j else -1, 2 if j else 1): img.set_pixel(m.x + i, m.y + j, Color(0.0, 0.0, 0.45, 0.2))
	return samen([[Art.Plaat.new(img, r.position.x, r.position.y), 0, 0], [plaat if plaat != null else Art.bak(v), 0, 0]])
