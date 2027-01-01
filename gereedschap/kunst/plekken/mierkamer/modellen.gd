# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in het middelste kamertje staat: de koffer van Mier (die uit het slakkenhuis), drie streepjes in de wand, haar tweede papieren maan op een stok, het lampje dat een raampje wordt, en een plankje.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Huisje := preload("res://plekken/slakkenhuis/modellen.gd")
const Hup := preload("res://onderdelen/hup/spul2.gd")
const WIT := Palet.WITHOUT

static func tabel() -> Dictionary:
	return {"koffer_": Huisje.koffer_, "lampje_": Huisje.lampje_, "glinster_": Huisje.glinster_, "streepjes_": streepjes_, "stokmaan_": stokmaan_, "raampje_": raampje_, "plankje_": plankje_, "voetstapjes_": voetstapjes_, "kleedje_": kleedje_, "stofje_": stofje_}

static func _plaat(t: Penseel, x: int, y: int, r := true) -> Art.Plaat:
	return Art.Plaat.new(t.klaar(r), -x, -y)

## Drie streepjes: zoveel dagen zit ze hier al. 1: er komt een vierde bij. 2: en die is half uitgeveegd. Voetpunt: het midden.
static func streepjes_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(40, 26, false, Image.FORMAT_RGBA8)
	for i in (3 if k == 0 else 4):
		for j in 18:
			if i == 3 and k == 2 and (j + i) % 3 != 0: continue
			var x: int = 5 + i * 8 + int([0, 1, 0, 1][i]) * int(j > 9) - int(j < 4)
			var y: int = 4 + j + int([0, -1, 1, 0][i])
			img.set_pixel(x, y, Color("#A35F72"))
			img.set_pixel(x + 1, y, Color("#C98396"))
			img.set_pixel(x + 2, y, Color("#FFF6F0"))
	return Art.Plaat.new(img, -19, -13)

## Haar tweede maan: 0 en 1 hij wiebelt, 2 half gedraaid, 3 de achterkant is een zon. Voetpunt: de stok op de vloer, hij leunt tegen de wand.
static func stokmaan_(p := {}) -> Art.Plaat:
	Hup.stoffen()
	var pl := _stokmaan(int(p.get("beeld", 0)))
	Hup.T7.Stof.alle.clear()                              # anders struikelt Godot bij het afsluiten
	return pl

static func _stokmaan(k: int) -> Art.Plaat:
	match k:
		0: return Hup.papiermaan(0, false, true)
		1: return Hup.papiermaan(1, false, true)
		2:
			var q := Hup.papiermaan(0, true, true)
			var i := (q.img as Image).duplicate() as Image                # van opzij: alleen een smal streepje papier
			for y in mini(44, i.get_height()): for x in i.get_width(): if absi(x + q.dx - 1) > 3: i.set_pixel(x, y, Color(0, 0, 0, 0))
			return Art.Plaat.new(i, q.dx, q.dy)
	return Hup.papiermaan(1, true, true)

## Het lampje wordt een raampje: 0 het gordijntje dicht, 1 open. Voetpunt: dat van het lampje.
static func raampje_(p := {}) -> Art.Plaat:
	var q := Hup.raam_binnen(int(p.get("beeld", 0)))
	return Art.Plaat.new(q.img, q.dx, q.dy)

## Een plankje met een kopje, twee boekjes en een potje. 1: het kopje rammelt, 2: er komt een sliertje damp uit. Voetpunt: het midden van de plank.
static func plankje_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(60, 44)
	t.schuif = Vector2(30, 30)
	t.bk(-22, 0, 22, 4, Palet.HOUT, {"toon": 2, "rond": 1})
	for x: int in [-15, 15]: t.vh([[x - 1, 4], [x + 2, 4], [x + 2, 8], [x, 10]], Palet.HOUT, {"toon": 4})
	t.bk(-19, -11, -15, 0, Palet.BLAUW, {"toon": 2})
	t.bk(-14, -9, -10, 0, Palet.GEEL, {"toon": 2})
	t.bk(-9, -10, -6, 0, Palet.MINT, {"toon": 2, "hoek": -8})
	t.schuif += [Vector2.ZERO, Vector2(1, -2), Vector2.ZERO][k]
	t.ov(4, -3.4, 5.0, 4.4, WIT, {"toon": 1})
	t.bk(-2, -9, 10, -4, WIT, {"toon": 0, "glad": true, "lijn": false})
	t.ring(10.4, -4.6, 2.8, 2.6, 1.2, WIT, {"toon": 2})
	t.ov(4, -8, 4.2, 1.3, Palet.HOUT, {"toon": 3, "lijn": false})
	t.bk(-1, -4, 9, -3, Palet.ROOD, {"toon": 2, "lijn": false, "glad": true})
	t.schuif = Vector2(30, 30)
	t.bk(14, -8, 20, 0, Palet.ROZE, {"toon": 3, "rond": 2})
	t.bk(13, -10, 21, -7, Palet.HOUT, {"toon": 2, "rond": 1})
	var pl := _plaat(t, 30, 30)
	if k == 2: for j in 9: pl.img.set_pixel(clampi(-pl.dx + 4 + int(sin(j * 0.9) * 1.8), 0, pl.img.get_width() - 1), maxi(0, -pl.dy - 11 - j), Color(1, 1, 1, 0.85))
	return Huisje._met_schim(pl, Vector2i(-2, 3))

## Natte pootjes, van de gang naar de koffer: steeds zes bij elkaar. Voetpunt: de pixel van voxel nul.
static func voetstapjes_(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for i in 7:
		var t := i / 6.0
		var m := Vector2(lerpf(38.0, 112.0, t), 258.0 + sin(t * 3.0) * 20.0 + t * 8.0)
		for j in 6:
			var q := m + Vector2((j % 3) * 3.6 - 3.6, (j / 3) * 5.0 - 2.5 + (j % 3) * 0.8)
			for y in range(-1, 2): for x in range(-1, 2):
				if absi(x) + absi(y) < 2: img.set_pixel(int(q.x) + x, int(q.y) + y, Color(Color("#62A6CB"), 0.72))
			img.set_pixel(int(q.x), int(q.y) - 1, Color("#EAF8FC"))
	var k := img.get_used_rect()
	return Art.Plaat.new(img.get_region(k), k.position.x - 135, k.position.y - 96)

## Een rond gebreid kleedje. Voetpunt: het midden.
static func kleedje_(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(128, 62, false, Image.FORMAT_RGBA8)
	for y in 62: for x in 128:
		var d := Vector2((x + 0.5 - 64.0) / 62.0, (y + 0.5 - 30.0) / 29.0)
		var r := d.length()
		if r > 1.0: continue
		var a := d.angle()
		var rij: Array = Palet.LILA if r > 0.80 or (r > 0.36 and r < 0.52) else (Palet.MINT if r < 0.20 else WIT)
		var steek := posmod(int(a * 46.0 * maxf(r, 0.25)) + int(r * 12.0), 3)
		var nr := 1 + int(steek == 0) + int(d.x - d.y < -0.8)
		if r > 0.965: nr = 3
		img.set_pixel(x, y, rij[mini(nr, rij.size() - 1)])
	for y in 60: for x in 128:
		if img.get_pixel(x, y).a > 0.0 and img.get_pixel(x, y + 1).a == 0.0: img.set_pixel(x, y + 1, Color(0.36, 0.16, 0.34, 0.30))
	return Art.Plaat.new(img, -64, -30)

## Een stofje dat in het licht van het lampje zweeft.
static func stofje_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(30, 40, false, Image.FORMAT_RGBA8)
	for i in 5:
		var q := Vector2(4 + i * 5.4 + sin(k * 1.6 + i) * 2.0, 34.0 - fposmod(i * 11.0 + k * 3.0, 32.0))
		img.set_pixel(int(q.x), int(q.y), Color(1.0, 0.98, 0.90, [0.9, 0.6, 0.8, 0.5, 0.7][i]))
	return Art.Plaat.new(img, -15, -20)
