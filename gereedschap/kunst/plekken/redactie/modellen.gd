# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Naam -> tekening. Alles staat op het doek waar het in de kamer hoort (maten.gd); het voetpunt geeft plek.gd mee.
const Art := preload("res://kern/art.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Bord := preload("bord.gd")
const Raam := preload("raam.gd")
const Pers := preload("pers.gd")
const Spul := preload("spul.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary:
	return {"niets": func(_p := {}): return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0),
		"prikbord": func(p := {}): return Bord.teken(p.get("vol", false)).plaat(Vector2i(108, 168), Kamer.licht),
		"raam": func(p := {}): return Raam.teken(p.get("nacht", false)).plaat(Vector2i(237, 168), Kamer.licht),
		"pers": func(p := {}): return Pers.teken(p.get("beeld", 0)).plaat(M.PERS, Kamer.licht),
		"lamp": func(p := {}): return Spul.lamp(p.get("aan", false)),
		"stapel": func(p := {}): return Spul.stapel(p.get("hoog", false)).plaat(M.STAPEL, Kamer.licht),
		"schaar": func(p := {}): return (Spul.slinger() if p.get("slinger", false) else Spul.schaar(p.get("open", 0))).plaat(M.SCHAAR, Kamer.licht),
		"camera": func(p := {}): return Spul.camera(p.get("beeld", 0)),
		"mand": func(p := {}): return Spul.mand(p.get("beeld", 0)).plaat(M.MAND, Kamer.licht),
		"rol": func(_p := {}): return Spul.rol(Vector2i(30, 374)).plaat(Vector2i(30, 374), func(_x: int, _y: int) -> float: return 2.6),
		"pakket": func(_p := {}): return Spul.pakket(Vector2i(236, 372)).plaat(Vector2i(236, 372), func(_x: int, _y: int) -> float: return 2.4),
		"glinster": glinster, "stof": stof}

## Het water achter het raam glinstert, 3 beeldjes.
static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var g: Array = M.GLAS
	var img := Image.create_empty(44, 34, false, Image.FORMAT_RGBA8)
	for i in 9:
		if (i + k) % 3: continue
		var x: int = 3 + Ruis.heel(i, 1, 6) % 36
		var y: int = 2 + Ruis.heel(i, 2, 6) % 30
		for d in 3 + i % 3:
			var px: int = g[0] + x + d
			if px in [236, 237] or x + d > 42: continue
			img.set_pixel(x + d, y, Color("#FFF3CC"))
	return Art.Plaat.new(img, -22, -17)

## Stofjes in het zonlicht, 8 beeldjes. (Uit plekken/zolder/modellen.gd van Leesspel.)
static func stof(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(90, 90, false, Image.FORMAT_RGBA8)
	for i in 16:
		var fase := (k + Ruis.heel(i, 3, 2)) % 8
		if fase > 5: continue
		var y: int = 4 + Ruis.heel(i, 2, 2) % 80
		var x: int = 76 - y * 7 / 10 + Ruis.heel(i, 1, 2) % 16 - 8 + fase / 2 * (1 if i % 2 else -1)
		if x < 1 or x > 88: continue
		img.set_pixel(x, y + fase / 2, Color(1.0, 0.95, 0.78, [0.3, 0.6, 0.9, 0.9, 0.6, 0.3][fase]))
	return Art.Plaat.new(img, -45, -45)
