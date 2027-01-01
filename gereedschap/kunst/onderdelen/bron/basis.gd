# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat de vellen van Bron delen (bron_spul, bron_mussen ...): de stoffen, platen op elkaar, snijden, en het bakken zelf. Het tekenen doet het `Vat` van onderdelen/tas7.gd.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const RECHTS := T7.RECHTS
const VOOR := T7.VOOR

## naam: [kleur, soort], boven op die van tas7.
const STOF := {
	"hoed": ["#4E4A68", 1], "hoed_d": ["#3E3A56", 0], "band": ["#E6B04A", 1], "kokarde": ["#E8824A", 1],
	"mouw": ["#4B5377", 0], "handschoen": ["#F7F1E8", 1],
	"doek": ["#EFE6D2", 0], "doek_r": ["#CF6A60", 0], "riet": ["#C99F68", 0], "riet_d": ["#A67B4F", 0], "brood": ["#DDA05A", 1], "brood_d": ["#B9783F", 1], "krent": ["#7A5148", 0],
	"touw": ["#D9BE8E", 0], "touw_d": ["#B59766", 0], "vel": ["#F6EEDC", 0], "creme": ["#F8EBCB", 0], "kraft": ["#CFA878", 0], "etiket": ["#D8C7A0", 0],
	"kaft": ["#4F7183", 0], "kaft_r": ["#A4505A", 0], "kaft_b": ["#8A6A50", 0], "blad": ["#F5ECD8", 0], "inkt": ["#56506A", 0],
	"draad": ["#D2524E", 1], "klos": ["#C39A6B", 0], "monster": ["#7FBF8A", 1], "monster_d": ["#4F9070", 0],
	"jas_wol": ["#7C6A58", 0], "jas_d": ["#5F5148", 0], "touw_r": ["#CC5450", 0], "touw_b": ["#4F86BF", 0], "stam": ["#7E5F4B", 0], "stam_l": ["#A07F65", 0], "mos": ["#86B877", 0],
	"kaars": ["#F4E7CC", 0], "vlam": ["#FFD26A", 3], "blik": ["#9FB6C4", 2], "blikgoud": ["#DDB765", 1], "blik_r": ["#C4615C", 1], "karton": ["#C9A06E", 0], "elastiek": ["#B8504E", 1],
	"kroon": ["#E3B24E", 2], "kristal": ["#D8EAF0", 1], "stift": ["#3B3848", 1], "foto": ["#8C8A96", 0],
}

static func stoffen() -> void:
	for n: String in T7.STOF: T7.Stof.haal(n)
	for n: String in STOF: T7.Stof.alle[n] = T7.Stof.new(Color(STOF[n][0]), STOF[n][1])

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

## Een zachte vlek op de grond, in pixels vanaf het nulpunt.
static func vlek(x: float, y: float, rx: float, ry: float, k := SCHADUW) -> Art.Plaat:
	var x0 := floori(x - rx) - 1
	var y0 := floori(y - ry) - 1
	var img := Image.create_empty(ceili(rx * 2) + 3, ceili(ry * 2) + 3, false, Image.FORMAT_RGBA8)
	for j in img.get_height(): for i in img.get_width():
		if pow((i + x0 + 0.5 - x) / rx, 2) + pow((j + y0 + 0.5 - y) / ry, 2) <= 1.0: img.set_pixel(i, j, k)
	return Art.Plaat.new(img, x0, y0)

static func op_grond(p: Art.Plaat, x: float, y: float, rx: float, ry: float) -> Art.Plaat: return stapel([[vlek(x, y, rx, ry), 0, 0], [p, 0, 0]])
static func schuif(p: Art.Plaat, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(p.img, p.dx + dx, p.dy + dy)

## Alles onder rij `y` (vanaf het nulpunt) valt weg.
static func tot(p: Art.Plaat, y: int) -> Art.Plaat:
	var h := clampi(y - p.dy, 1, p.img.get_height())
	return Art.Plaat.new(p.img.get_region(Rect2i(0, 0, p.img.get_width(), h)), p.dx, p.dy)

## Haalt weg wat f(x, y) waar maakt, in pixels vanaf het nulpunt.
static func snij(p: Art.Plaat, f: Callable) -> Art.Plaat:
	var img: Image = p.img.duplicate()
	for j in img.get_height(): for i in img.get_width():
		if f.call(i + p.dx, j + p.dy): img.set_pixel(i, j, Color(0, 0, 0, 0))
	return Art.Plaat.new(img, p.dx, p.dy)

## Kringen in het water om iets heen: voor en achter, in pixels vanaf het nulpunt; `n` is het beeldje.
static func kringen(rx: float, ry: float, n: int, voor: bool, y := 0.0) -> Art.Plaat:
	var b := ceili(rx * 1.5) * 2 + 4
	var h := ceili(ry * 1.5) * 2 + 4
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for i in 2:
		var f := 1.0 + 0.22 * i + 0.05 * (n % 2)
		for k in roundi(rx * 14):
			var a := TAU * k / roundi(rx * 14)
			if (sin(a) > 0.0) != voor: continue
			if i == 1 and fposmod(a * 3.0 / TAU + n * 0.11, 1.0) < 0.45: continue
			img.set_pixel(clampi(roundi(b * 0.5 + cos(a) * rx * f), 0, b - 1), clampi(roundi(h * 0.5 + sin(a) * ry * f), 0, h - 1), Color("#F4FBF8") if i == 0 else Color("#CFE6E4"))
	return Art.Plaat.new(img, -b / 2, roundi(-h / 2.0 + y))

static func uit_kast(vel: String, naam: String) -> Art.Plaat:
	var pad := ProjectSettings.globalize_path("res://").path_join("../../kast/" + vel)
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"][naam]
	var img := Image.load_from_file(pad + ".png")
	img.convert(Image.FORMAT_RGBA8)
	return Art.Plaat.new(img.get_region(Rect2i(q["x"], q["y"], q["b"], q["h"])), q["dx"], q["dy"])

static func beeld(pad: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://").path_join("../../kast/" + pad))
	img.convert(Image.FORMAT_RGBA8)
	return img

## dingen: {naam: Callable -> Plaat}. BRON=hoed,mus1 bakt er maar een paar (kijk dan met BAK_UIT=<map>).
static func bak(uit: String, vel: String, dingen: Dictionary, erbij := {}) -> void:
	stoffen()
	var namen: Array = dingen.keys()
	var kies := OS.get_environment("BRON")
	if kies != "": namen = namen.filter(func(n: String) -> bool: return Array(kies.split(",")).any(func(k: String) -> bool: return n == k or n.begins_with(k + "#") or n.begins_with(k + "_") or n.begins_with(k + "/") or n.ends_with("/" + k)))
	var uitkomst := []
	uitkomst.resize(namen.size())
	var een := func(i: int) -> void: uitkomst[i] = (dingen[namen[i]] as Callable).call()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, uitkomst.size(), 6))
	var platen := {}
	for i in namen.size():
		if uitkomst[i] == null: push_error("bron: %s gaf niets" % namen[i])
		else: platen[namen[i]] = uitkomst[i]
	T7.Stof.alle.clear()
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/%s.png" % vel)
	load("res://kern/bak.gd")._schrijf(uit + "/%s.json" % vel, erbij.merged({"platen": at[1]}))
