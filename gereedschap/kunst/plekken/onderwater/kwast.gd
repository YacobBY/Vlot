# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Penselen die de vier wilde plekken (onderwater, hunebed, wolkenveld, vuurtorenrots) delen: kleurrijen van tien, een net van licht, bellen, linten die buigen, en plaatsen in pixels.
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")

## Een rij van tien tinten uit een paar kleuren (licht naar donker), voor vel.gd en voor toon().
static func rij(k: Array) -> Array:
	var uit: Array = []
	for i in 10:
		var t := i / 9.0 * (k.size() - 1)
		var a := mini(int(t), k.size() - 2)
		uit.append(Color(k[a]).lerp(Color(k[a + 1]), t - a))
	return uit

## De kleur op trap `t` van een rij, met een smalle overgang van stippen.
static func toon(r: Array, t: float, x: int, y: int) -> Color:
	var heel := floori(t)
	var rest := t - heel
	if (rest > 0.62 and (x + y) % 2 == 0) or (rest > 0.36 and y % 2 == 0 and posmod(x, 4) == posmod(y / 2, 2) * 2): heel += 1
	return r[clampi(heel, 0, r.size() - 1)]

## Een net van lichte draden, zoals licht op de bodem van een zwembad: hoe ver (in cellen van 1) deze plek van de dichtstbijzijnde draad is. `fase` laat het net deinen; na een heel rondje (0..1) is het weer gelijk.
static func net(x: float, y: float, zaad: int, fase := 0.0) -> float:
	var ix := floori(x)
	var iy := floori(y)
	var a := 9.0
	var b := 9.0
	for i in range(-1, 2):
		for j in range(-1, 2):
			var h := Ruis.heel(ix + i, iy + j, zaad)
			var w := TAU * (fase + (h & 255) / 255.0)
			var d := Vector2(x - ix - i - 0.5 - 0.34 * ((h >> 8 & 255) / 127.5 - 1.0) - 0.15 * cos(w), y - iy - j - 0.5 - 0.34 * ((h >> 16 & 255) / 127.5 - 1.0) - 0.15 * sin(w)).length()
			if d < a:
				b = a
				a = d
			elif d < b: b = d
	return b - a

static func meng(img: Image, x: int, y: int, k: Color, t := 1.0) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height() or t <= 0.0: return
	var oud := img.get_pixel(x, y)
	if oud.a <= 0.0: img.set_pixel(x, y, Color(k, t))
	else: img.set_pixel(x, y, Color(oud.lerp(Color(k, oud.a), t), maxf(oud.a, t)))

## Een luchtbel: een dun randje, een glans rechtsboven en een zweem van licht onderin.
static func bel(img: Image, mx: float, my: float, r: float) -> void:
	if r < 1.3:
		for q: Vector2i in ([Vector2i.ZERO] if r < 0.8 else [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]): meng(img, int(mx) + q.x, int(my) + q.y, Color("#EFFDFA"), 0.85)
		return
	for y in range(floori(my - r) - 1, ceili(my + r) + 2):
		for x in range(floori(mx - r) - 1, ceili(mx + r) + 2):
			var d := Vector2(x + 0.5 - mx, y + 0.5 - my)
			var l := d.length()
			if l > r: continue
			if l > r - 1.0: meng(img, x, y, Color("#F4FFFB") if d.x - d.y > -r * 0.2 else Color("#BFE9EA"), 0.90)
			elif (d - Vector2(r * 0.34, -r * 0.34)).length() < maxf(0.75, r * 0.24): meng(img, x, y, Color("#FFFFFF"), 1.0)
			elif d.y > r * 0.25: meng(img, x, y, Color("#DFF7F4"), 0.34)
			else: meng(img, x, y, Color("#DFF7F4"), 0.14)

## Een lang blad dat onder water heen en weer wiegt, van de voet (x, y) omhoog. `fase` 0..1.
static func lint(v: Vel, x: float, y: float, lang: float, breed: float, zwaai: float, fase: float, r: Array, toon_: int, buig := 0.0) -> void:
	for j in int(lang):
		var t := j / lang
		var m := x + buig * t * t + zwaai * pow(t, 1.25) * sin(TAU * (fase - t * 0.62)) 
		var half := breed * 0.5 * (1.0 if t < 0.55 else sqrt(maxf(0.0, 1.0 - pow((t - 0.55) / 0.47, 2.0)))) * (0.72 + 0.28 * minf(1.0, t * 5.0))
		for px in range(floori(m - half), ceili(m + half) + 1):
			var u := px + 0.5 - m
			if absf(u) > half + 0.25: continue
			var k := toon_ + (2 if t < 0.12 else 1 if t < 0.34 else 0 if t < 0.72 else -1)
			if u > half - 1.1: k -= 1
			elif u < -half + 0.9: k += 1
			if breed > 3.6 and absf(u) < 0.55: k -= 1
			v.zet(px, int(y) - j, r, k)

## Het gebruikte stuk van een beeld als plaat; (x, y) is het voetpunt in dat beeld.
static func plaat(img: Image, x: int, y: int) -> Art.Plaat:
	var r := img.get_used_rect()
	if r.size.x < 1: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	return Art.Plaat.new(img.get_region(r), r.position.x - x, r.position.y - y)

static func stapel(platen: Array) -> Art.Plaat:
	var k := Rect2i()
	for i in platen.size():
		var q: Art.Plaat = platen[i]
		var r := Rect2i(q.dx, q.dy, q.img.get_width(), q.img.get_height())
		k = r if i == 0 else k.merge(r)
	var img := Image.create_empty(k.size.x, k.size.y, false, Image.FORMAT_RGBA8)
	for q: Art.Plaat in platen: img.blend_rect(q.img, Rect2i(Vector2i.ZERO, q.img.get_size()), Vector2i(q.dx, q.dy) - k.position)
	return Art.Plaat.new(img, k.position.x, k.position.y)

## Een plek op de vloer, geschreven in pixels.
static func v(px: float, py: float, o: Vector2i) -> Array: return [(py - o.y + (px - o.x) / 2.0) / 2.0, (py - o.y - (px - o.x) / 2.0) / 2.0]

## Een dikke stapelwolk met een platte onderkant, op (x, y) = het midden van de onderkant; `k` = vier kleuren: schaduw, midden, licht, rand in de zon. Naar plekken/gracht/weer.gd.
static func wolk(plek, x: int, y: int, breed: int, z: int, k: Array, zon := 330) -> void:
	var bol: Array = []
	var n := 4 + breed / 12
	for i in n:
		var t := (i + 0.5) / n
		var r := breed * (0.06 + 0.12 * sin(t * PI)) + breed * 0.07 * Ruis.punt(i, 1, z)
		bol.append(Vector3(x - breed / 2.0 + breed * t, y - r * 0.45 - breed * 0.09 * sin(t * PI) * (0.6 + 0.8 * Ruis.punt(i, 2, z)), r))
	var kant := 0.5 if x < zon else -0.5
	for py in range(maxi(0, y - breed), y + 1):
		for px in range(maxi(0, x - breed * 3 / 4), mini(plek.b, x + breed * 3 / 4)):
			var beste := -9.0
			var licht := 0.0
			for q: Vector3 in bol:
				var d := Vector2(px - q.x, py - q.y)
				var a := 1.0 - d.length() / q.z
				if a > 0.0 and a * q.z > beste:
					beste = a * q.z
					licht = (d.x * kant - d.y) / q.z
			if beste < 0.0: continue
			var t2 := licht * 0.75 + (y - py) / (breed * 0.22) * 0.5 - 0.1 + ((px + py) % 2) * 0.05
			plek.punt(px, py, Color(k[3 if t2 > 0.92 else (2 if t2 > 0.55 else (1 if t2 > 0.12 else 0))]))

## Een dun veegje wolk, hoog in de lucht. Naar plekken/gracht/weer.gd.
static func veeg(plek, x: int, y: int, breed: int, z: int, kleur: Color, sterk := 0.5) -> void:
	for py in range(y - 3, y + 4):
		for px in range(x - breed / 2, x + breed / 2):
			var u := absf(px - x) / (breed / 2.0)
			var m := y + (Ruis.vlek(px, 3.0, 19.0, z) - 0.5) * 5.0
			var half := (1.0 - u) * (1.0 + 1.6 * Ruis.vlek(px, 9.0, 11.0, z + 2))
			if absf(py - m) < half: plek.punt(px, py, kleur, sterk if absf(py - m) < half * 0.5 else sterk * 0.5)
