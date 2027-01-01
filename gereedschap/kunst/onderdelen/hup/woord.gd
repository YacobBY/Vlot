# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/basis.gd"
## De spullen van Hup op de maat van een ballon (hoogstens 60 breed en 48 hoog) en van een bol. Een kind ziet in de ballon dan hetzelfde ding als in het verhaal: de grijze pan van Krul, de rode pet, de sok van Geit.

static func _vat(maat := 1.0) -> T7.Vat:
	var v := T7.Vat.new()
	v.maat = maat
	return v

const PAN := [[0, 0], [7.2, 0], [7.9, 0.7], [8.6, 8.2], [9.4, 8.6], [9.3, 9.4], [8.0, 9.2], [7.2, 1.4], [0, 1.2]]

## De pan van Krul (die van krul@pan en krul@onder). om: op zijn kop, zoals hij hem draagt.
static func pan(om: bool) -> Art.Plaat:
	var v := _vat(0.68)
	if om:
		v.bus(Vector3(0, 0.6, 0), 0.6, 9.4, 9.3, "pan", "rand", {"rond": 0.2, "toon": 1})
		v.bus(Vector3(0, 4.9, 0), 4.2, 8.7, 7.7, "pan", "pan", {"rond": 0.7})
		v.bus(Vector3(0, 9.0, 0), 0.3, 6.4, 6.2, "pan", "bodem", {"rond": 0.1, "toon": 1})
	else: v.draai(Vector3.ZERO, PAN, "pan", "pan", {"rond": 0.16, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if Vector2(q.x, q.z).length() < 7.7 and q.y < 8.6 and q.y > 1.0 else (1 if q.y > 8.5 else 0)})
	var y := 2.6 if om else 8.0
	v.staf(Vector3(6.2, y, -6.2), Vector3(8.6, y + 0.8, -8.6), 0.8, 0.8, "pan", "hals")
	v.staf(Vector3(8.4, y + 0.7, -8.4), Vector3(13.4, y + 2.4, -13.4), 1.1, 1.4, "pansteel", "steel")
	return v.klaar()

## Zo rond als een pannenkoek: de maan zoals ze in de nacht van het weggetje staat, met een randje zodat je haar ook op papier ziet.
static func maan() -> Art.Plaat:
	var img := Image.create_empty(42, 42, false, Image.FORMAT_RGBA8)
	var vlekken: Array = [[-6.0, 5.0, 4.4], [6.5, -7.0, 3.2], [5.5, 8.0, 2.6], [-9.0, -6.0, 2.4], [-1.0, -2.0, 1.6]]
	for y in 42: for x in 42:
		var d := Vector2(x + 0.5 - 21.0, y + 0.5 - 21.0)
		var r := d.length()
		if r > 20.0: continue
		var k := Color("#FFF3CF")
		if Vector2(d.x + 3.0, d.y - 3.0).length() > 18.4: k = Color("#FFFBEA")
		if Vector2(d.x - 4.0, d.y + 4.0).length() > 18.6: k = Color("#F0DFB4")
		for v: Array in vlekken: if d.distance_to(Vector2(v[0], v[1])) < float(v[2]): k = Color("#EBD6A2") if d.distance_to(Vector2(v[0] + 0.8, v[1] - 0.8)) < float(v[2]) else Color("#FFFBEA")
		if r > 18.9: k = Color("#C7A566") if d.x - d.y < 8.0 else Color("#DDBE7C")
		img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -21, -40)

## De mat uit het huisje van Krul: blauw met wit, en franje aan twee kanten.
static func mat() -> Art.Plaat:
	var v := _vat(0.92)
	v.doos(Vector3(0, 0.5, 0), Vector3(8.6, 0.5, 5.4), "mat_b", "mat", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["room_w", 3] if posmod(floori((q.x + 8.6) / 2.46), 2) == 1 else 0})
	for kant: float in [-1.0, 1.0]: for i in 6: v.staf(Vector3(8.6 * kant, 0.4, -4.6 + i * 1.84), Vector3(9.9 * kant, 0.2, -4.6 + i * 1.84), 0.5, 0.4, "room_w", "franje")
	return v.klaar()

## Een ding uit een ander vel, zonder de rijen in `weg`: dan past het.
static func stuk(vel: String, naam: String, weg := []) -> Art.Plaat:
	var p := uit_kast(vel, naam)
	var b := p.img.get_width()
	var img := Image.create_empty(b, p.img.get_height() - weg.size(), false, Image.FORMAT_RGBA8)
	var j := 0
	for y in p.img.get_height():
		if y in weg: continue
		img.blit_rect(p.img, Rect2i(0, y, b, 1), Vector2i(0, j))
		j += 1
	return Art.Plaat.new(img, p.dx, p.dy + weg.size())
