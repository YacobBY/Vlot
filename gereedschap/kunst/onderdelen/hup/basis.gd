# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat de drie vellen van Hup delen (hup_spul, hup_spul2, hup_spul3): de eigen stoffen, een schaduw op de grond, platen op elkaar, en het bakken zelf.
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Vouw := preload("res://onderdelen/hup/vouw.gd")
const RECHTS := T7.RECHTS
const VOOR := T7.VOOR

## naam: [kleur, soort] boven op die van tas7. De pan is die van krul@pan, de muts en de mat zijn die van het slakkenhuis, de sok is die van Geit.
const STOF := {
	"papier_w": ["#F3EEE4", 0], "papier_nat": ["#CBD3DD", 0], "vel": ["#FFFDF6", 0],
	"pan": ["#A3B2C1", 2], "pansteel": ["#5A4A4E", 1], "panrood": ["#D9645C", 1], "email": ["#F6F1EA", 1],
	"soep": ["#F2A24C", 1], "wortel": ["#E8703C", 1], "kruid": ["#7DB85E", 0],
	"gras": ["#A3CE7E", 0], "gras_d": ["#80B477", 0], "zand": ["#EFD5A6", 0], "aarde": ["#BA8F6C", 0],
	"muts": ["#93D1BC", 0], "lila": ["#BBA4E0", 0], "bol": ["#FBCB5E", 0], "mat_b": ["#8DBCE4", 0], "room_w": ["#F7F1E6", 0], "riet": ["#CDA06A", 0], "riet_d": ["#9A7450", 0],
	"sok_o": ["#EDB54A", 0], "sok_b": ["#5D93CC", 0], "maangeel": ["#FBD673", 0], "zongeel": ["#FFC94F", 0],
	"hoedrood": ["#DE6058", 1], "steel_w": ["#F3E7D2", 0], "lamel": ["#E4CBA6", 0], "stip_w": ["#FFF9EE", 1],
	"wolk": ["#CBD6EA", 0], "lip": ["#E36C86", 1], "rots": ["#9C9BB4", 0],
	"oog_wit": ["#FFFDF6", 1], "schubgrijs": ["#8F93AB", 1], "stronk": ["#9A7450", 0], "hooi": ["#E9C46E", 0],
	"rups": ["#B2D255", 0], "mier": ["#C8553D", 0],
	"b_koe": ["#C79A78", 0], "b_eend": ["#F4D062", 0], "b_schaap": ["#EFE6DA", 0], "b_geit": ["#B9B4C6", 0], "b_haan": ["#E4584E", 1],
}

## Wit papier en wit email worden in de schaduw anders te paars: die hebben hun eigen rij (licht naar donker), en een zachter randje [aan de lichte kant, aan de donkere].
const RIJEN := {
	"papier_w": [["#FFFFFF", "#FFFEFA", "#FBF7EE", "#F3EFE8", "#E1DFE6", "#CBCBDA", "#B3B4CB", "#9496B4"], ["#8F8BA3", "#716F8E"]],
	"papier_nat": [["#F1F5F8", "#E3EAF0", "#D5DEE8", "#C6D1DF", "#B1BED2", "#9AA8C2", "#8391B0", "#6C7A9C"], ["#747F9C", "#59627F"]],
	"email": [["#FFFFFF", "#FFFEFA", "#FBF8F0", "#F4F0E8", "#E2DEE2", "#CDC9D6", "#B6B2C6", "#9A96B0"], ["#8F889C", "#736C84"]],
}

static func stoffen() -> void:
	for n: String in T7.STOF: T7.Stof.haal(n)
	for n: String in STOF:
		var s := T7.Stof.new(Color(STOF[n][0]), STOF[n][1])
		if RIJEN.has(n):
			for i in 8: s.rij[i] = Art.rgb(Color(RIJEN[n][0][i]))
			for i in 2: s.rand[i] = Art.rgb(Color(RIJEN[n][1][i]))
		T7.Stof.alle[n] = s

const SCHADUW := Color(91 / 255.0, 73 / 255.0, 112 / 255.0, 66 / 255.0)      ## dezelfde als onder de dingen van de moestuin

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

## Een zachte vlek op de grond, in pixels vanaf het nulpunt. Het licht komt van rechtsboven: schuif hem dus een beetje naar links.
static func vlek(x: float, y: float, rx: float, ry: float, k := SCHADUW) -> Art.Plaat:
	var x0 := floori(x - rx) - 1
	var y0 := floori(y - ry) - 1
	var img := Image.create_empty(ceili(rx * 2) + 3, ceili(ry * 2) + 3, false, Image.FORMAT_RGBA8)
	for j in img.get_height(): for i in img.get_width():
		if pow((i + x0 + 0.5 - x) / rx, 2) + pow((j + y0 + 0.5 - y) / ry, 2) <= 1.0: img.set_pixel(i, j, k)
	return Art.Plaat.new(img, x0, y0)

static func op_grond(p: Art.Plaat, x: float, y: float, rx: float, ry: float) -> Art.Plaat: return stapel([[vlek(x, y, rx, ry), 0, 0], [p, 0, 0]])

static func schuif(p: Art.Plaat, dx: int, dy: int) -> Art.Plaat: return Art.Plaat.new(p.img, p.dx + dx, p.dy + dy)

## Alles onder rij `y` (vanaf het nulpunt) valt weg: waar het water begint.
static func tot(p: Art.Plaat, y: int) -> Art.Plaat:
	var h := clampi(y - p.dy, 1, p.img.get_height())
	return Art.Plaat.new(p.img.get_region(Rect2i(0, 0, p.img.get_width(), h)), p.dx, p.dy)

## Een plaat uit een ander vel in de kast: uit_kast("plekken/beekweg/dingen", "busje#1").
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

## dingen: {naam: Callable -> Plaat}. HUP=pen,pan bakt er maar een paar (kijk dan met BAK_UIT=<map>).
static func bak(uit: String, vel: String, dingen: Dictionary, erbij := {}) -> void:
	stoffen()
	var namen: Array = dingen.keys()
	var kies := OS.get_environment("HUP")
	if kies != "": namen = namen.filter(func(n: String) -> bool: return Array(kies.split(",")).any(func(k: String) -> bool: return n == k or n.begins_with(k + "#") or n.begins_with(k + "_")))
	var uitkomst := []
	uitkomst.resize(namen.size())
	var een := func(i: int) -> void: uitkomst[i] = (dingen[namen[i]] as Callable).call()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, uitkomst.size(), 8))
	var platen := {}
	for i in namen.size():
		if uitkomst[i] == null: push_error("hup: %s gaf niets" % namen[i])
		else: platen[namen[i]] = uitkomst[i]
	T7.Stof.alle.clear()
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/%s.png" % vel)
	load("res://kern/bak.gd")._schrijf(uit + "/%s.json" % vel, erbij.merged({"platen": at[1]}))
