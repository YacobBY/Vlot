# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat de vellen van Los delen: platen op elkaar, een schaduw, een plaat uit de kast lenen, en het bakken. Een ding is een functie die een Plaat geeft; (0, 0) = waar het de grond raakt.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Penseel := preload("res://tas/penseel.gd")
const V := preload("res://onderdelen/los/vat.gd")
const RECHTS := V.RECHTS
const VOOR := V.VOOR
const SCHADUW := Color(91 / 255.0, 73 / 255.0, 112 / 255.0, 66 / 255.0)

## Platen op elkaar, van onder naar boven; elk is [Plaat, dx, dy].
static func stapel(l: Array) -> Art.Plaat:
	var r := Rect2i(l[0][0].dx + l[0][1], l[0][0].dy + l[0][2], 1, 1)
	for q: Array in l: r = r.merge(Rect2i(q[0].dx + q[1], q[0].dy + q[2], q[0].img.get_width(), q[0].img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Array in l:
		var bron: Image = (q[0].img as Image).duplicate()
		bron.convert(Image.FORMAT_RGBA8)
		img.blend_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

static func vlek(x: float, y: float, rx: float, ry: float, k := SCHADUW) -> Art.Plaat:
	var x0 := floori(x - rx) - 1
	var y0 := floori(y - ry) - 1
	var img := Image.create_empty(ceili(rx * 2) + 3, ceili(ry * 2) + 3, false, Image.FORMAT_RGBA8)
	for j in img.get_height(): for i in img.get_width():
		if pow((i + x0 + 0.5 - x) / rx, 2) + pow((j + y0 + 0.5 - y) / ry, 2) <= 1.0: img.set_pixel(i, j, k)
	return Art.Plaat.new(img, x0, y0)

static func op_grond(p: Art.Plaat, x: float, y: float, rx: float, ry: float) -> Art.Plaat: return stapel([[vlek(x, y, rx, ry), 0, 0], [p, 0, 0]])
static func schuif(p: Art.Plaat, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(p.img, p.dx + dx, p.dy + dy)
static func van_beeld(img: Image, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(img, dx, dy)

## Alles onder rij `y` (vanaf het nulpunt) valt weg: waar soep, sneeuw of water begint.
static func tot(p: Art.Plaat, y: int) -> Art.Plaat:
	var h := clampi(y - p.dy, 1, p.img.get_height())
	return Art.Plaat.new(p.img.get_region(Rect2i(0, 0, p.img.get_width(), h)), p.dx, p.dy)

## Een kwart slag, spiegelbeeld of schuin gedraaide plaat (dichtstbijzijnde pixel).
static func spiegel(p: Art.Plaat) -> Art.Plaat:
	var img: Image = p.img.duplicate()
	img.flip_x()
	return Art.Plaat.new(img, -p.dx - img.get_width(), p.dy)

static func map_() -> String: return ProjectSettings.globalize_path("res://").path_join("../../kast/")

## Een plaat uit een ander vel in de kast: uit_kast("plekken/dorpsplein/dingen", "soep#0").
static func uit_kast(vel: String, naam: String, wortel := "") -> Art.Plaat:
	var pad := (map_() if wortel == "" else wortel).path_join(vel)
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"][naam]
	var img := Image.load_from_file(pad + ".png")
	img.convert(Image.FORMAT_RGBA8)
	return Art.Plaat.new(img.get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])), q["dx"], q["dy"])

## Damp: twee witte slierten van `hoog` pixels, vier beeldjes. (0, 0) = waar hij vandaan komt.
static func damp(k: int, hoog := 24, breed := 1.0, zaad := 0) -> Art.Plaat:
	var b := int(26 * breed)
	var img := Image.create_empty(b, hoog, false, Image.FORMAT_RGBA8)
	for sliert in 2:
		for y in hoog:
			var u := (hoog - 1 - y) / ((hoog - 2.0) if sliert == 0 else hoog * 0.68)
			if u > 1.0: continue
			var m := b * 0.32 + sliert * b * 0.34 + sin((hoog - y) * 0.30 - k * TAU / 4.0 + zaad * 1.7 + sliert) * (0.8 + 2.2 * u)
			var w := 2.9 * sin(PI * pow(u, 0.75)) + 0.4
			for x in range(floori(m - w), ceili(m + w) + 1):
				if x < 0 or x >= b or absf(x + 0.5 - m) > w: continue
				if u > 0.72 and (x + y) % 2: continue
				img.set_pixel(x, y, Color("#FFFEFA") if x + 0.5 > m - 0.4 else Color("#D9D0DE"))
	return Art.Plaat.new(img, -b / 2, -hoog)

## dingen: {naam: Callable -> Plaat}. LOS=kar,pan bakt er maar een paar (kijk dan met BAK_UIT=<map>).
static func bak(uit: String, vel: String, dingen: Dictionary, erbij := {}) -> void:
	for n: String in V.STOF: V.Stof.haal(n)                     # eerst alle stoffen: daarna lezen de draden ze alleen nog
	var namen: Array = dingen.keys()
	var kies := OS.get_environment("LOS")
	if kies != "": namen = namen.filter(func(n: String) -> bool: return Array(kies.split(",")).any(func(k: String) -> bool: return n == k or n.begins_with(k + "#") or n.begins_with(k + "_")))
	var uitkomst := []
	uitkomst.resize(namen.size())
	var een := func(i: int) -> void: uitkomst[i] = (dingen[namen[i]] as Callable).call()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, uitkomst.size(), 8))
	var platen := {}
	for i in namen.size():
		if uitkomst[i] == null: push_error("los: %s gaf niets" % namen[i])
		else: platen[namen[i]] = uitkomst[i]
	V.Stof.alle.clear()
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/%s.png" % vel)
	load("res://kern/bak.gd")._schrijf(uit + "/%s.json" % vel, erbij.merged({"platen": at[1]}))
