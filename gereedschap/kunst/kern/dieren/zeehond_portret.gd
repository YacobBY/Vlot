# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Zeehond, hoort bij zeehond.gd: een ronde glimmende kop met stippen en heel grote donkere ogen, snorharen, een rood portierspetje met een gouden rand, en een vlinderdas.
const Zee := preload("res://kern/dieren/zeehond.gd")

func maten() -> Dictionary:
	return {"oog": [13.0, 56.0, 5.9, 6.7], "mond": [72.5, 7.5], "hoed": [38.0, 20.0], "hals": [85.0, 24.0], "wang": [22.5, 66.5], "lip": 68.5, "trek": ["blos"]}

func lijf() -> void:
	var uit: float = {"blij": 4.0, "lacht": 6.0, "schrik": 8.0, "sip": -2.0}.get(gevoel, 0.0)
	d.bol(44, 121, 35, 42, C["b"], {"e": 2.4})
	d.bol(44, 121, 20, 36, C["l"], {"e": 2.4, "plat": 0.3})
	for q: Array in [[17, 95, 3.0], [72, 93, 2.6], [22, 87, 2.0]]: d.bol(q[0], q[1], q[2], q[2] * 0.9, Zee.STIP, {"op": true})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * (34 + uit * 0.3), 103 - uit * 0.7, 6.5, 15, C["d"], {"rand": 0.5, "hoek": s * (-14.0 - uit * 3.0)})

func kop(m: Dictionary) -> void:
	d.bol(44, 54.5, 27.5, 23.5, C["b"], {"e": 2.15, "val": 4})
	d.bol(44, 64, 29, 16, C["b"], {"e": 2.2, "plat": 1.0, "val": 3})
	for q: Array in [[21.5, 46, 2.9], [28.5, 40.5, 2.2], [18.8, 55.5, 2.0], [67.5, 47.5, 2.6], [70.8, 55.5, 2.0], [36.5, 42.5, 1.7], [54, 43.5, 1.9], [20.5, 75, 2.0], [68.5, 75, 1.8]]: d.bol(q[0], q[1], q[2], q[2], Zee.STIP, {"op": true})
	d.hoeken([[55, 37.5], [61, 39.5], [66, 43.5], [64.5, 45], [60, 42], [54.5, 39.8]], Zee.GLIM, {"op": true, "glad": 1})
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 7.5, 69.0, 10.5, 7.6, C["l"], {"e": 2.2, "plat": 0.15})
	d.bol(44, 74.0 + open_ * 0.35, 9.0, 5.6, C["l"], {"e": 2.3, "plat": 0.15})
	_neus(44, 63.4, 5.0, 3.5, Color("#3A3B48"))
	_mond(m)
	var k := Color("#8A8E9A")
	for s: float in [-1.0, 1.0]:
		var x0 := 44 + s * 15 - (1 if s < 0 else 0)
		d.lijn(x0, 67.5, x0 + s * 13, 65.0, k)
		d.lijn(x0, 70.0, x0 + s * 13, 70.5, k)
		d.lijn(x0 - s, 72.5, x0 + s * 10, 75.5, k)
	_petje()

## Klein en rond, een beetje scheef, met een gouden rand en een knopje.
func _petje() -> void:
	var y := 33.5 + float({"schrik": -6.0, "sip": 1.5, "lacht": -1.5}.get(gevoel, 0.0))
	d.hoeken([[32, y - 14], [60, y - 12], [62.5, y + 1], [31.5, y - 1]], Zee.ROOD, {"rond": 5.0, "rand": 0.3, "val": 2})
	d.hoeken([[31.5, y - 3.5], [62, y - 1.5], [63, y + 2.6], [31, y + 0.8]], Zee.GOUD, {"rond": 1.5, "rand": 0.5, "val": 2})
	d.bol(46, y - 13.5, 14.4, 3.6, Zee.ROOD.lightened(0.12), {"e": 2.2, "hoek": 4.0, "rand": 0.3})
	d.bol(46, y - 16.0, 2.8, 2.4, Zee.GOUD, {"rand": 0.5})

## Zijn ogen zijn bijna zwart.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#2B2A35"))

## Altijd twee stipjes boven elk oog, als wenkbrauwen; bij een sterk gevoel gewone.
func _wenkbrauwen(q: Array) -> void:
	if not gevoel in ["neutraal", "blij", "lacht"]: return super(q)
	for s: float in [-1.0, 1.0]:
		for i in 2: d.stip(44 + s * (q[0] - 1.5 + i * 3.6), q[1] - q[3] - 4.0 + (0.8 if i == 1 else 0.0) - (1.0 if gevoel != "neutraal" else 0.0), 1.1, 1.0, Color("#6E7787"))

## De vlinderdas zit voor alles langs.
func voor(_m: Dictionary) -> void:
	d.dy = roundf(d.dy * 0.35)
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 2, 86], [44 + s * 14, 79.5], [44 + s * 16.5, 86], [44 + s * 14, 93.5]], Zee.ROOD, {"glad": 1, "rand": 0.5, "rond": 3.0, "val": 1})
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 5, 86, 44 + s * 10, 84.5, Zee.ROOD_D)
	d.bol(44, 86.5, 4.0, 4.2, Zee.ROOD_D, {"e": 2.6, "rand": 0.5})

## Nadenken: een vin tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.bol(64, 89, 6.6, 15, C["d"], {"hoek": -36.0, "rand": 0.8, "val": 1})
