# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Punt als ding praat gewoon door (Los, zomer, hoofdstukje 16 tot en met 18): zijn portret als tegel, als zegel en als kegel, met alle gevoelens en monden. `bak.sh los_punt_ding` -> beeld/portretten/egel@tegel, egel@zegel en egel@kegel.
## Zijn gezicht komt uit zijn gewone portret (egel@punt), de tegel uit plekken/zomerstoep. Verandert daar iets, bak dit dan opnieuw.
const Basis_ := preload("res://onderdelen/los/basis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const B := 88
const H := 97
const VEL := Color("#FBE8D0")

static func _leeg() -> Image: return Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
static func _anders(a: Color, b: Color) -> float: return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)

## Een tegel met zijn stekels langs de rand. Ogen, neus, mond en wangen komen van het portret; die van de tegel zelf gaan er eerst af.
static func _tegel(punt: Image, basis: Art.Plaat) -> Image:
	const MEER := 9                                         # zoveel rijen hoger dan de tegel op straat: dan past zijn mond boven zijn sjaal
	var uit := _leeg()
	var t: Image = basis.img
	var ox := (B - t.get_width()) / 2
	var oy := H - t.get_height() - MEER - 4
	for y in t.get_height() + MEER: for x in t.get_width():
		var c := t.get_pixel(x, y if y < 33 else maxi(33, y - MEER))
		if c.a == 0.0: continue
		if y > 18 and y < 35 + MEER and x > 13 and x < 63 and _anders(c, VEL) > 0.10 and not (c.r > c.b + 0.14 and c.v < 0.68 and y < 21): c = VEL
		uit.set_pixel(x + ox, y + oy, c)
	for y in range(50, 84): for x in range(22, 66):
		if y < 63 and (x < 27 or x > 60): continue                                           # zijn oren niet
		if y > 71 and (x < 33 or x > 54): continue                                           # en de rand van zijn kin ook niet
		var c := punt.get_pixel(x, y)
		if c.a == 0.0 or (c.s < 0.24 and c.v > 0.78 and c.v < 0.995 and c.h < 0.14): continue
		if c.s > 0.28 and c.v > 0.40 and c.v < 0.80 and c.h < 0.13 and y < 58: continue      # zijn pony blijft achter
		if y > 76 and (c.h < 0.07 and c.s > 0.46 and c.r > 0.60 or c.g > c.r): continue      # en zijn sjaal ook
		var q := Vector2i(x, y - 35 + oy)
		if q.y < oy + 15 or q.y > oy + 34 + MEER: continue
		uit.set_pixelv(q, c)
	return uit

## Een postzegel: een wit randje met tandjes, een zachtgroen vlak, en Punt erop.
static func _zegel(punt: Image) -> Image:
	var uit := _leeg()
	for y in range(4, 96): for x in range(9, 79):
		var rand := mini(mini(x - 9, 78 - x), mini(y - 4, 95 - y))
		var langs := (y - 4) if mini(x - 9, 78 - x) < mini(y - 4, 95 - y) else (x - 9)
		if rand < 2 and posmod(langs, 6) < 3: continue
		var c := Color("#FFFDF8")
		if rand == 0 or (rand < 3 and posmod(langs, 6) < 3): c = Color("#CFC7D2")
		if rand > 6:
			c = Color("#C9E7D7") if (x + y) % 9 else Color("#BDDFCE")
			if rand == 7: c = Color("#A9CDBD")
			var p := punt.get_pixel(x, mini(H - 1, y + 4))
			if p.a > 0.0: c = p
		uit.set_pixel(x, y, c)
	var om := uit.duplicate() as Image
	for y in H: for x in B:
		if uit.get_pixel(x, y).a > 0.0: continue
		for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var w := Vector2i(x, y) + q
			if w.x >= 0 and w.y >= 0 and w.x < B and w.y < H and uit.get_pixelv(w).a > 0.0: om.set_pixel(x, y, Color("#8F8790")); break
	return om

## Een kegel: zijn kop en zijn sjaal, en eronder het gladde witte lijf met een rode streep.
static func _kegel(punt: Image) -> Image:
	var t := Penseel.new(B, H)
	var wit := [Color("#FFFDF6"), Color("#F8EFE0"), Color("#E6D9D2"), Color("#CDBFC4")]
	t.vh([[29, 78], [59, 78], [62, 86], [68, 97], [20, 97], [26, 86]], wit, {"toon": 1, "bol": true})
	t.vh([[22.6, 91], [65.4, 91], [68, 97], [20, 97]], [Color("#F0877E"), Color("#DC6A62"), Color("#B94D4E")], {"toon": 1, "op": true})
	var uit := t.klaar()
	for y in H: for x in B:
		var c := punt.get_pixel(x, y)
		if c.a == 0.0: continue
		var sjaal := (c.s > 0.46 and c.h < 0.07 and c.r > 0.40) or (c.g >= c.r - 0.005 and c.v > 0.55)
		if y >= 83 and not sjaal: continue
		if y >= 88 and x < 50: continue
		uit.set_pixel(x, y, c)
	return uit

static func bak(uit: String) -> void:
	DirAccess.make_dir_recursive_absolute(uit + "/portretten")
	var pad := Basis_.map_() + "beeld/portretten/egel@punt"
	var js: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"]
	var bron := Image.load_from_file(pad + ".png")
	bron.convert(Image.FORMAT_RGBA8)
	var tegel := Basis_.uit_kast("plekken/zomerstoep/dingen", "tegelpunt#0")
	for wat: String in ["tegel", "zegel", "kegel"]:
		var id := "egel@" + wat
		var platen := {}
		for n: String in js:
			var q: Dictionary = js[n]
			var doek := _leeg()
			doek.blit_rect(bron, Rect2i(q["x"], q["y"], q["b"], q["h"]), Vector2i(int(q["dx"]) + 44, int(q["dy"]) + 96))
			var img: Image
			match wat:
				"tegel": img = _tegel(doek, tegel)
				"zegel": img = _zegel(doek)
				"kegel": img = _kegel(doek)
			platen["%s/%s/%s" % [id, n.get_slice("/", 1), n.get_slice("/", 2)]] = Art.Plaat.new(img, -44, -96)
		var at := Teken.atlas(platen)
		Teken.bewaar(at[0], "%s/portretten/%s.png" % [uit, id])
		load("res://kern/bak.gd")._schrijf("%s/portretten/%s.json" % [uit, id], {"platen": at[1]})
