# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Naam -> tekening. Alles staat op het doek waar het op de zolder hoort; het voetpunt geeft plek.gd mee.
const Art := preload("res://kern/art.gd")
const Ruimte := preload("ruimte.gd")
const Kranten := preload("kranten.gd")
const Spul := preload("spul.gd")
const Ruis := preload("res://kern/ruis.gd")

static func _licht(o: int) -> Callable: return func(x: int, y: int) -> float: return Ruimte.licht(x, y - o)

static func tabel() -> Dictionary:
	return {"niets": func(_p := {}): return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0),
		"raam": func(p := {}): return Spul.raam(p.get("open", false), p.get("beeld", 0)).plaat(Vector2i(135, 92 + 60), _licht(60)),
		"stok": func(p := {}): return Spul.stok(p.get("beeld", 0)).plaat(Vector2i(135, 126 + 120), func(_x: int, y: int) -> float: return 1.5 + clampf((130.0 - y) / 90.0, 0.0, 1.0)),
		"torens": func(p := {}): return Kranten.torens(p.get("wiebel", 0)).plaat(Vector2i(135, 236), func(x: int, y: int) -> float: return 0.6 + Ruimte.licht(x, y) * 0.62),
		"lijntjes": func(p := {}): return Kranten.lijntjes(p.get("beeld", 0)).plaat(Vector2i(135, 60 + 120), func(x: int, y: int) -> float: return 0.7 + Ruimte.licht(x, y - 120) * 0.45),
		"nest": func(p := {}): return Kranten.nest(p.get("beeld", 0)).plaat(Vector2i(214, 282), func(x: int, y: int) -> float: return 0.9 + Ruimte.licht(x, mini(y, 270)) * 0.3),
		"hoedje": func(p := {}): return Kranten.hoedje(p.get("beeld", 0)).plaat(Vector2i(207, 207), func(_x: int, _y: int) -> float: return 1.2),
		"luik": func(p := {}): return Spul.luik(p.get("open", false)).plaat(Vector2i(64, 318), _licht(0)),
		"wurm": func(p := {}): return Spul.wurm(p.get("beeld", 0)).plaat(Vector2i(49, 186), func(_x: int, _y: int) -> float: return 1.0),
		"voor": func(_p := {}): return Kranten.voor().plaat(Vector2i(135, 360), func(_x: int, _y: int) -> float: return 2.5),
		"stof": stof, "zeeglans": zeeglans}

## De zee glinstert achter het raam, 3 beeldjes.
static func zeeglans(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(70, 26, false, Image.FORMAT_RGBA8)
	for i in 12:
		if (i + k) % 3: continue
		var x := 8 + Ruis.heel(i, 1, 6) % 52
		var y := 2 + Ruis.heel(i, 2, 6) % 20
		for d in 3 + i % 3:
			var q := Vector2(100 + x + d, 105 + y)
			if q.distance_to(Ruimte.RAAM) > 34.0 or absf(q.x + 0.5 - 135.0) < 2.0: continue
			img.set_pixel(x + d, y, Color("#FFFFF2"))
	return Art.Plaat.new(img, -35, -13)

## Stofjes in het licht, 8 beeldjes. (Uit plekken/zolder/modellen.gd van Leesspel.)
static func stof(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(120, 130, false, Image.FORMAT_RGBA8)
	for i in 20:
		var fase := (k + Ruis.heel(i, 3, 2)) % 8
		if fase > 5: continue
		var x: int = 6 + Ruis.heel(i, 1, 2) % 106 + fase / 2 * (1 if i % 2 else -1)
		var y: int = 4 + Ruis.heel(i, 2, 2) % 118 + fase / 2
		img.set_pixel(x, y, Color(1.0, 0.98, 0.86, [0.3, 0.6, 0.9, 0.9, 0.6, 0.3][fase]))
		if i % 4 == 0 and fase in [2, 3]: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: img.set_pixel(x + d.x, y + d.y, Color(1.0, 0.98, 0.86, 0.35))
	return Art.Plaat.new(img, -60, -65)
