# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Pelikaan, hoort bij pelikaan.gd: een ronde witte kop onder een blauwe pet, en daaronder zijn snavel recht van voren: de platte bovenkant met een haakje, en de zak die zo breed is als zijn gezicht.
## Links en rechts steekt de post eruit. Praat hij, dan zakt zijn zak, en gaat de bovenkant omhoog.
const Pelikaan := preload("res://kern/dieren/pelikaan.gd")

var post := true                  ## uit: alles is bezorgd (pelikaan@leeg_portret.gd)

func maten() -> Dictionary:
	return {"oog": [14.0, 46.0, 4.9, 5.9], "mond": [66.0, 15.0], "hoed": [31.0, 24.0], "hals": [86.0, 18.0], "wang": [23.5, 56.0], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 120, 33, 40, C["b"], {"e": 2.5})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 31, 108, 9.5, 19, C["l"], {"rand": 0.5, "hoek": s * -8.0})
		d.bol(44 + s * 33, 116, 7.0, 15, C["d"], {"op": true, "hoek": s * -8.0})

func kop(m: Dictionary) -> void:
	d.bol(44, 46, 24.5, 21.5, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 55, 27.0, 13.5, C["b"], {"e": 2.2, "plat": 0.45, "val": 2})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 13.0, 47.0, 9.6, 10.0, C["t"], {"op": true, "e": 2.1, "plat": 0.6})
	_ogen(m)
	_mond(m)

## De pet: een bol, een donkere band met een gouden teken, en een klep.
func voor(_m: Dictionary) -> void:
	var op: float = {"schrik": -4.0, "lacht": -1.0, "sip": 2.0}.get(gevoel, 0.0)
	d.hoeken([[20, 29 + op], [68, 29 + op], [70, 24 + op], [77, 15 + op], [72, 8 + op], [44, 4.5 + op], [16, 8 + op], [11, 15 + op], [18, 24 + op]], Pelikaan.PET, {"glad": 1, "rond": 5.0, "rand": 0.3, "val": 1})
	d.hoeken([[19, 23 + op], [44, 20.5 + op], [69, 23 + op], [68.5, 30 + op], [19.5, 30 + op]], Pelikaan.PET_D, {"rond": 2.0, "plat": 0.3})
	d.hoeken([[18, 30 + op], [30, 27.5 + op], [44, 27 + op], [58, 27.5 + op], [70, 30 + op], [66, 35 + op], [54, 36.5 + op], [44, 37 + op], [34, 36.5 + op], [22, 35 + op]], Pelikaan.PET_D, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 2})
	d.bol(44, 22.5 + op, 4.6, 4.4, Pelikaan.GOUD, {"e": 2.0, "rand": 0.5})
	d.hoeken([[41.6, 21 + op], [46.4, 21 + op], [46.4, 24.4 + op], [41.6, 24.4 + op]], Pelikaan.BRIEF, {"rond": 0.5})
	d.lijn(41.8, 21 + op, 43.8, 22.6 + op, Pelikaan.PET_D)
	d.lijn(46.2, 21 + op, 44.2, 22.6 + op, Pelikaan.PET_D)

## Een brief die uit zijn snavel steekt: wit, met een rood en blauw randje en een postzegel.
func _brief(x: float, y: float, hoek: float, s: float) -> void:
	var h := deg_to_rad(hoek)
	var a := Vector2(cos(h), sin(h))
	var b := Vector2(-a.y, a.x)
	var hoekpunt := func(u: float, v: float) -> Array:
		var q: Vector2 = Vector2(x, y) + a * u * s + b * v
		return [q.x, q.y]
	d.hoeken([hoekpunt.call(0, -6.5), hoekpunt.call(19, -6.5), hoekpunt.call(19, 6.5), hoekpunt.call(0, 6.5)], Pelikaan.BRIEF, {"rond": 1.0, "rand": 0.5, "toon": Doek.LICHT})
	for i in 5:
		var q: Array = hoekpunt.call(17.5, -5.2 + i * 2.6)
		d.stip(q[0], q[1], 1.3, 1.3, Pelikaan.ROOD if i % 2 == 0 else Pelikaan.BLAUW)
	var z: Array = hoekpunt.call(12.5, -3.0)
	d.stip(z[0], z[1], 2.0, 1.9, Pelikaan.ZEGEL)
	for i in 2:
		var p: Array = hoekpunt.call(6.0, 1.0 + i * 2.6)
		var q: Array = hoekpunt.call(13.5 - i * 3.0, 1.0 + i * 2.6)
		d.lijn(p[0], p[1], q[0], q[1], Pelikaan.BRIEF_D.darkened(0.12))

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = C["e"]
	var zak := open_ * 1.1
	if gevoel == "schrik": zak = 3.0 + mond * 3.2
	if post:
		_brief(28, y + 0.5, 22.0 if gevoel != "sip" else 34.0, -1.0)
		_brief(60, y - 1.0, -14.0 if gevoel != "sip" else 24.0, 1.0)
	else: zak *= 0.8
	# de zak
	d.bol(44, y + 12.0 + zak * 0.7, 20.5, 13.5 + zak * 0.45, Pelikaan.ZAK, {"e": 2.3, "val": 2, "rand": 0.3})
	for s: float in [-1.0, 1.0]:
		for i in 2: d.lijn(44 + s * (8.5 + i * 5.5), y + 11.0 + zak * 0.7, 44 + s * (7.0 + i * 4.6), y + 20.0 + zak * 0.9 - i * 2.5, Pelikaan.ZAK_D)
	if zak > 1.0:
		d.stip(44, y + 3.5 + zak * 0.45, 16.0, 3.0 + zak * 0.55, Pelikaan.KEEL)
		if zak > 3.0: d.stip(44, y + 5.5 + zak * 0.85, 8.0, 1.2 + zak * 0.14, TONG)
	# de rand van de zak, en de mondhoeken
	var k := Pelikaan.ZAK_D.darkened(0.22)
	if zak <= 1.0:
		match gevoel:
			"sip": d.boog(44, y + 4.0, 19.0, 4.0, k, 2)
			"boos": d.boog(44, y + 2.0, 19.0, 1.6, k, 2)
			"denkt": d.lijn(26, y + 3.0, 62, y - 0.5, k, 2)
			"blij": d.boog(44, y - 2.5, 20.5, -5.0, k, 2)
			_: d.boog(44, y - 0.5, 19.5, -3.0, k, 2)
	# de bovenkant: breed bij zijn ogen, smal naar de punt, met een richel en een rood haakje
	var l := y + 17.0 - zak * 1.15
	d.hoeken([[36.5, y - 14], [51.5, y - 14], [55.0, y - 6], [53.5, y + 1], [49.0, lerpf(y, l, 0.7)], [46.5, l], [41.5, l], [39.0, lerpf(y, l, 0.7)], [34.5, y + 1], [33.0, y - 6]], e, {"glad": 1, "rond": 4.0, "val": 2, "rand": 0.25})
	d.bol(44, l - 1.0, 3.4, 3.6, Pelikaan.ROOD, {"e": 2.0, "rand": 0.4})
	d.hoeken([[42.6, y - 12], [45.4, y - 12], [45.0, l - 6], [43.0, l - 6]], e.lightened(0.28), {"op": true, "rond": 1.0, "toon": Doek.VLAK})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 4.6, y - 7.0, 0.9, 1.6, e.darkened(0.4))

## Nadenken: een vleugel tegen zijn zak.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[57, 84], [64, 79], [80, 97], [58, 97]], C["l"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(63 + i * 5, 87 + i * 3, 68 + i * 5, 93 + i * 3, C["d"])
