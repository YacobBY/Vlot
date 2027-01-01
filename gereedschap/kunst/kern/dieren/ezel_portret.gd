# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Ezel, hoort bij ezel.gd: een lang grijs gezicht met een lichte snuit en lichte kringen om zijn ogen, een strohoed met een gat voor elk oor, en een distel achter het lint.
## Zijn oogleden hangen half: hij heeft er geen zin in. Alleen als hij blij is of schrikt gaan ze helemaal open.
const Ezel := preload("res://kern/dieren/ezel.gd")
var oorplek := Vector2(24.5, 35.0)           ## waar zijn oren vastzitten: [opzij, rij]. Zonder hoed staan ze dichter bij elkaar (ezel@kaal_portret.gd)

func maten() -> Dictionary:
	return {"oog": [13.5, 54.0, 5.0, 5.8], "mond": [80.5, 8.0], "hoed": [36.0, 20.0], "hals": [90.0, 18.0], "wang": [18.0, 66.0], "trek": []}

func lijf() -> void:
	d.bol(44, 126, 34, 42, C["b"], {"e": 2.4})
	d.bol(44, 106, 17, 28, C["b"], {"e": 2.6})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 25, 97], [44 + s * 22, 90], [44 + s * 19, 89], [44 + s * 21, 97]], Ezel.MANEN, {"op": true})      # het kruis over zijn schouders

func kop(m: Dictionary) -> void:
	var zak := open_ if gevoel != "schrik" else 2.0 + mond * 2.4
	d.bol(44, 51, 22, 19, C["b"], {"e": 2.4, "val": 2})
	d.hoeken([[22.5, 52], [65.5, 52], [63, 66], [60, 80], [54, 86], [34, 86], [28, 80], [25, 66]], C["b"], {"glad": 2, "rond": 6.0, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 13.5, 54, 8.6, 9.6, C["l"], {"op": true, "plat": 0.3})
	_ogen(m)
	d.bol(44, 80.5 + zak * 0.9, 13.0, 7.0, C["l"], {"e": 2.3, "plat": 0.1, "rand": 0.3})
	d.bol(44, 74.0, 17.5, 10.0, C["l"], {"e": 2.5, "plat": 0.05})
	for s: float in [-1.0, 1.0]:                                                     # neusgaten
		d.stip(44 + s * 7.0, 70.5, 1.9, 2.5, Color("#8A6C76"))
		d.boog(44 + s * 7.0, 67.6, 2.6, 1.4, (C["l"] as Color).darkened(0.16))
	_mond(m)
	_hoed()

## De hoed: eerst de rand met de gaten, dan de oren die eruit komen, dan de bol met het lint en de distel.
func _hoed() -> void:
	var op := -3.0 if gevoel == "schrik" else 0.0
	d.bol(44, 37.0 + op, 36.5, 7.2, Ezel.STRO, {"e": 2.1, "rand": 0.45, "val": 3})
	d.boog(44, 40.6 + op, 33.0, -2.4, Ezel.STRO.lerp(Ezel.STRO_D, 0.55))
	d.boog(44, 38.4 + op, 29.0, -2.4, Ezel.STRO.lerp(Ezel.STRO_D, 0.4))
	for q: Array in [[9.0, 39.5, -4, 3], [20.0, 43.0, -2, 4], [70.0, 42.6, 3, 4], [79.5, 38.5, 5, 1]]: d.lijn(q[0], q[1] + op, q[0] + q[2], q[1] + op + q[3], Ezel.STRO_D, 2, false)      # rafels
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 24.5, 34.6 + op, 7.0, 3.2, Ezel.STRO_D.darkened(0.3), {"toon": Doek.VLAK})
	_oren(op)
	d.bol(44, 27.0 + op, 17.0, 12.5, Ezel.STRO, {"e": 2.6, "rand": 0.4, "ytot": 36.0 + op})
	for y: float in [18.5, 22.5]: d.boog(44, y + op + 1.0, 14.0, -1.4, Ezel.STRO.lerp(Ezel.STRO_D, 0.4))
	d.hoeken([[27, 29.0 + op], [61, 29.0 + op], [61.5, 34.5 + op], [26.5, 34.5 + op]], Ezel.LINT, {"op": true, "rond": 2.0})
	d.boog(44, 35.0 + op, 17.0, -1.4, Ezel.LINT.darkened(0.25))
	# de distel
	d.lijn(51, 33 + op, 54, 21 + op, Ezel.DISTEL_G.darkened(0.1), 1, false)
	d.lijn(52, 33 + op, 55, 21 + op, Ezel.DISTEL_G.darkened(0.1), 1, false)
	d.hoeken([[50, 27 + op], [45.5, 23.5 + op], [51, 24.5 + op]], Ezel.DISTEL_G, {"rand": 0.4})
	d.bol(55.0, 19.5 + op, 4.4, 4.0, Ezel.DISTEL_G, {"rand": 0.4})
	d.hoeken([[50, 17.5 + op], [48.5, 10.5 + op], [51.5, 13 + op], [53, 8.5 + op], [55, 12 + op], [58, 8 + op], [58.5, 12.5 + op], [62, 10.5 + op], [60, 17.5 + op]], Ezel.DISTEL, {"rond": 2.0, "rand": 0.3, "val": 1})

## [hoek van rechtop naar opzij, lengte]; een hangend oor gaat eerst omhoog het gat uit, en valt dan over de rand.
func _oren(op: float) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor
		if st == "scheef": st = "perk" if s > 0 else "plat"
		var gat := Vector2(44 + s * oorplek.x, oorplek.y + op)
		if st == "hang":
			d.bol(gat.x + s * 2.5, gat.y - 3.5, 6.0, 6.0, C["b"], {"rand": 0.4})
			d.bol(gat.x + s * 10.5, gat.y + 12.0, 6.6, 17.0, C["b"], {"hoek": s * -12.0, "rand": 0.45, "val": 1})
			d.bol(gat.x + s * 10.9, gat.y + 12.0, 3.4, 12.0, C["e"], {"hoek": s * -12.0, "op": true, "plat": 0.4})
			d.bol(gat.x + s * 14.1, gat.y + 27.0, 4.6, 4.4, Ezel.MANEN, {"hoek": s * -12.0, "op": true})
			continue
		var w: Array = {"perk": [12.0, 17.5 + op], "plat": [56.0, 11.8]}.get(st, [20.0, 17.0] if s > 0 else [33.0, 16.0])      # in rust staat er een scheef
		var h := deg_to_rad(w[0])
		var as_ := Vector2(s * sin(h), -cos(h))
		var m: Vector2 = gat + as_ * (float(w[1]) - 2.0)
		d.bol(m.x, m.y, 7.0, w[1], C["b"], {"hoek": s * w[0], "rand": 0.4, "ytot": gat.y + 0.5})
		d.bol(m.x - as_.x * 0.5, m.y - as_.y * 0.5, 3.8, float(w[1]) * 0.74, C["e"], {"hoek": s * w[0], "op": true, "plat": 0.4, "ytot": gat.y - 2.0})
		var t := gat + as_ * (float(w[1]) * 2.0 - 5.5)
		d.bol(t.x, t.y, 5.6, 5.2, Ezel.MANEN, {"hoek": s * w[0], "op": true})

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel in ["neutraal", "denkt"] and not dicht: _ooglid(x, y, rx, ry, s, -ry * 0.24, 0.4, (C["b"] as Color).darkened(0.12))

## Een rechte streep: nee.
func _mond_zelf(m: Dictionary, laag: float) -> void:
	if gevoel == "neutraal" and mond == 0 and not slaapt: d.lijn(37.5, m["mond"][0], 50.5, m["mond"][0], _mondkleur(), 2)
	else: super(m, laag)

## Nadenken: een hoef tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[29, 92], [18, 90], [12, 97], [26, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(25, 88, 7.6, 7.0, Ezel.HOEF, {"e": 2.6, "rand": 0.5, "val": 1})
	d.lijn(25, 82, 25, 90, Ezel.HOEF.darkened(0.3))
