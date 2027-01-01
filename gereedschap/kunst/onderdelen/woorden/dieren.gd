# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden: de dieren die er al waren, zoals ze overal zijn, met een schaduw eronder en zonder kleren of spullen.
## Kat, hond, vos, muis en uil komen uit Leesspel (kern/gast/, kern/klein/maatjes.gd), Krul uit Hup, de haan uit Baab, de beer en het schaap uit Leesspel.
const Art := preload("res://kern/art.gd")
const Klei := preload("res://onderdelen/woorden/klei.gd")
const Dier := preload("res://kern/dier.gd")

static func tabel() -> Dictionary: return {"kat": kat, "poes": poes, "vos": vos, "hond": hond, "muis": muis, "uil": uil, "slak": slak, "haan": haan, "beer": beer, "schaap": schaap}

## Een schaduw op de vloer: een plat ei onder het dier, naar links. `p` staat met zijn voetpunt op (0, 0).
static func grond(p: Art.Plaat, breed: float, diep: float, x := -3.0, y := 0.0) -> Art.Plaat:
	var om := Rect2i(p.dx, p.dy, p.img.get_width(), p.img.get_height()).merge(Rect2i(floori(x - breed) - 1, floori(y - diep) - 1, ceili(breed * 2.0) + 3, ceili(diep * 2.0) + 3))
	var img := Image.create_empty(om.size.x, om.size.y, false, Image.FORMAT_RGBA8)
	for j in om.size.y: for i in om.size.x:
		var d := Vector2((i + om.position.x + 0.5 - x) / breed, (j + om.position.y + 0.5 - y) / diep).length()
		if d < 0.84: img.set_pixel(i, j, Klei.SCHADUW)
		elif d < 1.0: img.set_pixel(i, j, Klei.SCHADUW_ZACHT)
	img.blit_rect_mask(p.img, p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx, p.dy) - om.position)
	return Art.Plaat.new(img, om.position.x, om.position.y)

static func _klaar(d: Object, id: String) -> Object:
	d.id = id
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	return d

static func kat() -> Art.Plaat: return grond(Art.dier("poes", "rust", 0), 23, 9, -3, 1)
static func vos() -> Art.Plaat: return grond(Art.dier("vos", "rust", 0), 24, 9, -3, 1)
static func hond() -> Art.Plaat: return grond(Art.dier("hond", "rust", 0), 24, 9, -3, 1)

## Aan het eind: de dieren van Leesspel houden hun laatste plaat vast in een static var, en daar struikelt Godot over bij het afsluiten.
static func ruim_op() -> void:
	for wie in ["poes", "vos"]: load("res://kern/gast/%s.gd" % wie)._laatst = ["", null]
	load("res://kern/gast/hond_rond.gd")._alle.clear()
	var g = load("res://kern/gasten.gd")
	g._gast.clear()
	g._laatst = ["", {}]
static func slak() -> Art.Plaat: return grond(Dier.laad("krul").plaat("rust", 0), 25, 8, -3, 1)

## De poes is een andere dan de kat: rood, en ze zit.
static func poes() -> Art.Plaat:
	var d = load("res://kern/gast/poes_rond.gd").new()
	d.C = {"b": Color("#F3B47C"), "d": Color("#D98D57"), "e": Color("#F6B9B4"), "l": Color("#FFF4E4")}
	return grond(d.plaat("zit", 3), 17, 8, -2, 1)

static func muis() -> Art.Plaat: return grond(load("res://onderdelen/woorden/dier_muis.gd").new().plaat("rust", 0), 15, 7, -2, 1)

static func uil() -> Art.Plaat:
	var d = load("res://onderdelen/woorden/dier_uil.gd").new()
	d.naam = "uil"
	d.groot = 1.16
	return grond(d.plaat("rust", 0), 16, 7, -2, 1)

static func haan() -> Art.Plaat: return grond(_klaar(load("res://onderdelen/woorden/dier_haan.gd").new(), "haan").plaat("rust", 0), 17, 7, -3, 1)

static func beer() -> Art.Plaat: return grond(_klaar(load("res://onderdelen/woorden/dier_beer.gd").new(), "brom").plaat("wuifA", 0), 19, 8, -3, 1)

static func schaap() -> Art.Plaat: return grond(_klaar(load("res://onderdelen/woorden/dier_schaap.gd").new(), "schaap").plaat("rust", 0), 23, 9, -2, 1)
