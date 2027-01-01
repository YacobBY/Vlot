# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Kip, hoort bij kip.gd: breed en warm, met een rode kam, twee kleine lellen, een kraagje van lichte veren, en ogen die halfdicht zijn van tevredenheid.
## Haar kam doet mee: hij staat op van schrik, en valt om als ze sip is. Hoe een kraag en een snavel van voren werken komt van de haan (haan_portret.gd).
const Kip := preload("res://kern/dieren/kip.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 56.0, 5.0, 5.6], "mond": [67.0, 9.0], "hoed": [40.0, 21.0], "hals": [85.0, 22.0], "wang": [20.5, 65.0], "trek": ["blos", "slaperig"]}

func lijf() -> void:
	d.bol(44, 124, 43, 46, C["b"], {"e": 2.3})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 37, 110, 11, 20, (C["b"] as Color).lerp(C["d"], 0.3), {"rand": 0.5, "hoek": s * -12.0})
		for q: Array in [[35, 97], [39, 101], [32, 103]]: d.lijn(44 + s * q[0], q[1], 44 + s * (q[0] + 2), q[1] + 1, C["l"])
	d.bol(44, 122, 23, 32, C["l"], {"op": true, "e": 2.3, "plat": 0.3})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	_kraag()

## Twee rijen veren onder haar kin.
func _kraag() -> void:
	var licht: Color = (C["b"] as Color).lerp(C["l"], 0.42)
	for rij in 2:
		var n := 9 - rij
		for i in n:
			var u := (i - (n - 1) / 2.0) / ((n - 1) / 2.0)
			d.bol(44 + u * (26.0 - rij * 4.0), 88.0 - absf(u) * 5.5 - rij * 7.0, 5.2, 9.0, licht, {"hoek": u * -28.0, "rand": 0.42, "e": 1.8})
	d.bol(44, 76, 20, 11, licht, {"e": 2.4, "plat": 0.4})

func kop(m: Dictionary) -> void:
	_kam()
	d.bol(44, 54.5, 24, 21.5, C["b"], {"e": 2.25, "val": 4})
	d.bol(44, 62, 25.5, 13.5, C["b"], {"e": 2.2, "plat": 0.45, "val": 2})                   # bolle wangen
	_ogen(m)
	_mond(m)

## Drie ronde punten. Is ze sip, dan valt hij om; van schrik staat hij recht overeind.
func _kam() -> void:
	var scheef: float = {"hang": 40.0, "plat": -12.0, "scheef": 12.0}.get(oor, 0.0)
	var hoog: float = {"hang": 0.80, "plat": 0.74, "perk": 1.10}.get(oor, 1.0)
	if gevoel == "schrik": hoog = 1.35
	d.bol(44, 36, 15, 7, Kip.KAM, {"e": 2.4})
	for i in [0, 2, 1]:
		var u: float = i - 1.0
		var h := deg_to_rad(u * 20.0 + scheef)
		var l: float = [9.0, 12.5, 9.0][i] * hoog
		d.bol(44 + u * 10.0 + sin(h) * l * 0.6, 34.0 + absf(u) * 1.6 - cos(h) * l * 0.6, 6.4, l * 0.80, Kip.KAM, {"hoek": rad_to_deg(h), "rand": 0.35, "e": 2.2})

## In rust zijn haar ogen halfdicht van tevredenheid. Het ooglid is een boogje: een recht ooglid kijkt verveeld.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht or gevoel != "neutraal": return super(x, y, rx, ry, s)
	d.stip(x, y, rx, ry, OOG)
	var lid: Color = (C["b"] as Color).darkened(0.11)
	for ix in range(floori(x - rx), ceili(x + rx)):
		var t := (ix + 0.5 - x) / rx
		for iy in range(floori(y - ry - 1.0), ceili(y + ry)):
			if iy + 0.5 > y - ry * 0.52 + 3.0 * t * t or t * t + pow((iy + 0.5 - y) / ry, 2) > 1.15: continue
			d.px(ix, iy + int(d.dy), lid)
	d.stip(x + 1.5, y + 1.0, 1.5, 1.5, GLANS)
	d.px(int(x - rx * 0.4), int(y + 3.0 + d.dy), OOG.lightened(0.35))

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = C["e"]
	var zak := open_ * 1.25
	if gevoel == "schrik": zak = 3.5 + mond * 3.0
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 4.6, y + 9.0 + zak * 0.85, 4.0, 5.6, Kip.KAM, {"rand": 0.5, "hoek": s * -7.0, "val": 1, "e": 2.0})
	if zak > 1.0:
		d.hoeken([[36, y], [52, y], [49.5, y + 3 + zak], [44, y + 5.5 + zak], [38.5, y + 3 + zak]], e.darkened(0.14), {"glad": 1, "rond": 2.5, "val": 1})
		d.stip(44, y + 1.0 + zak * 0.5, 5.6, 1.0 + zak * 0.5, MOND_D)
		if zak > 3.0: d.stip(44, y + 1.4 + zak * 0.84, 3.4, 1.0 + zak * 0.14, TONG)
	else: d.hoeken([[38, y + 1], [50, y + 1], [44, y + 6]], e.darkened(0.14), {"glad": 1, "rond": 2.0, "val": 1})
	d.hoeken([[44, y - 9], [49.5, y - 5], [54, y + 0.5], [49, y + 2.5], [44, y + 4], [39, y + 2.5], [34, y + 0.5], [38.5, y - 5]], e, {"glad": 1, "rond": 4.0, "val": 1})
	d.lijn(44, y - 6, 46, y - 4, e.lightened(0.45))
	for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * 2.5), int(y - 3.0 + d.dy), e.darkened(0.42))
	if gevoel in ["neutraal", "blij", "lacht"]:                                              # haar mondhoeken lachen
		for s: float in [-1.0, 1.0]: d.lijn(43.5 + s * 10.5, y + 0.5, 43.5 + s * 13.0, y - 2.0, (C["d"] as Color).darkened(0.15))
	if zak <= 1.0:
		var k := e.darkened(0.42)
		match gevoel:
			"sip": d.boog(44, y + 2.5, 7.5, 2.6, k)
			"boos": d.boog(44, y + 2.0, 7.5, 1.4, k)
			"denkt": d.lijn(37, y + 2.5, 51, y - 0.5, k)
			"blij": d.boog(44, y + 0.5, 8.5, -3.4, k)
			_: d.boog(44, y + 0.5, 9.0, -3.2, k)

## Nadenken: een vleugel tegen haar snavel.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 84], [60, 80], [75, 97], [55, 97]], (C["b"] as Color).lerp(C["d"], 0.3), {"glad": 1, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(58 + i * 4, 87 + i * 3, 62 + i * 4, 92 + i * 3, C["l"])
