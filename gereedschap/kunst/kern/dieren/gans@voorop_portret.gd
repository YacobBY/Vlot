# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Gans, hoort bij gans@voorop.gd: een grijsbruine kop met een padvindershoed, een blauwe halsdoek, haar oranje vlaggetje naast haar, en onder in beeld haar drie gansjes.
## De gansjes voelen mee: ze lachen als zij lacht en schrikken als zij schrikt. Alleen het achterste kijkt de andere kant op, en van het middelste zie je onder zijn hoed bijna niets.
const G := preload("res://kern/dieren/gans@voorop.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 48.5, 4.5, 5.6], "mond": [63.5, 12.5], "hoed": [34.0, 18.0], "hals": [84.0, 13.0], "wang": [18.0, 59.0], "trek": ["blos"]}

func lijf() -> void:
	_vlag()
	d.bol(44, 116, 34, 33, C["b"], {"e": 2.6})
	d.bol(44, 116, 17, 28, C["l"], {"e": 2.4, "plat": 0.3, "op": true})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	d.hoeken([[32, 52], [56, 52], [55.5, 64], [57, 73], [61, 84], [58, 92], [30, 92], [27, 84], [31, 73], [32.5, 64]], C["b"], {"glad": 2, "rond": 5.0})

## Haar vlaggetje: recht, of slap als ze sip is.
func _vlag() -> void:
	var x := 67.0
	var y := 38.0 + float({"schrik": -3.0, "sip": 7.0, "lacht": -2.0}.get(gevoel, 0.0))
	d.hoeken([[x - 1.2, y], [x + 1.6, y], [x + 1.6, 99], [x - 1.2, 99]], G.STOK, {"rond": 1.5, "rand": 0.4})
	if gevoel == "sip":
		d.hoeken([[x + 1, y + 2], [x + 7, y + 6], [x + 9, y + 18], [x + 5, y + 26], [x + 3, y + 18], [x + 1, y + 15]], G.ORANJE, {"glad": 1, "rond": 3.0, "rand": 0.4})
		d.hoeken([[x + 3.5, y + 9], [x + 8, y + 10], [x + 8.5, y + 14], [x + 4, y + 13.5]], G.GEEL, {"op": true})
	else:
		var g: float = {"blij": 1.5, "lacht": -1.5, "schrik": -3.0, "boos": 1.0}.get(gevoel, 0.0)
		d.hoeken([[x + 1, y + 1], [x + 9, y + 3.5 + g], [x + 20, y + 8.5 - g], [x + 9, y + 15.5 + g], [x + 1, y + 17]], G.ORANJE, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 1})
		d.hoeken([[x + 5, y + 2], [x + 9, y + 3.2 + g], [x + 9, y + 15.8 + g], [x + 5, y + 16.5]], G.GEEL, {"op": true})
	d.bol(x + 0.2, y - 1.5, 2.5, 2.5, G.GEEL, {"rand": 0.4})

func kop(m: Dictionary) -> void:
	d.bol(44, 47, 21.5, 19.5, C["b"], {"e": 2.25, "val": 4})
	d.bol(44, 56.5, 21.0, 13.0, C["b"], {"e": 2.2, "plat": 0.5, "val": 2})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12.5, 48.5, 7.2, 8.4, (C["b"] as Color).lerp(C["l"], 0.45), {"op": true, "plat": 0.6})
	_ogen(m)
	_mond(m)
	_hoed()

func _mond(m: Dictionary) -> void: _snavel(m["mond"][0], m["mond"][1])

func _hoed() -> void:
	var y := 33.0 + float({"schrik": -6.0, "sip": 1.5, "lacht": -1.5, "blij": -0.5}.get(gevoel, 0.0))
	d.bol(44, y, 34.5, 6.2, G.HOED, {"e": 2.5, "rand": 0.4, "val": 4})
	d.bol(44, y + 1.2, 28, 3.6, G.HOED_D, {"op": true, "plat": 0.8})
	d.hoeken([[24.5, y], [27, y - 11], [32, y - 20], [39, y - 22.5], [44, y - 19.5], [49, y - 22.5], [56, y - 20], [61, y - 11], [63.5, y], [54, y + 2.6], [34, y + 2.6]], G.HOED, {"glad": 1, "rond": 6.0, "rand": 0.3})
	d.hoeken([[42, y - 19], [46, y - 19], [45, y - 10], [43, y - 10]], G.HOED_D, {"op": true, "glad": 1})                 # de deuk
	d.hoeken([[25, y - 5.5], [44, y - 3.0], [63, y - 5.5], [63.5, y - 0.5], [54, y + 2.4], [34, y + 2.4], [24.5, y - 0.5]], G.RIEM, {"rond": 2.0, "rand": 0.3, "op": true})
	d.hoeken([[52, y - 5.0], [57, y - 5.6], [57.4, y + 0.8], [52.4, y + 1.6]], G.GEEL, {"rond": 1.0, "rand": 0.5, "op": true})

func voor(_m: Dictionary) -> void:
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	d.bol(44, 83.0, 17.5, 5.6, G.DOEK, {"e": 2.5, "val": 2, "rand": 0.3})
	d.lijn(29, 86, 36, 87.5, G.DOEK_L); d.lijn(36, 87.5, 52, 87.5, G.DOEK_L); d.lijn(52, 87.5, 59, 86, G.DOEK_L)
	for s: float in [-1.0, 1.0]: d.hoeken([[44, 86], [44 + s * 5, 87], [44 + s * 10.5, 97], [44 + s * 4, 99]], G.DOEK, {"rond": 2.0, "rand": 0.4})
	d.bol(44, 86.5, 3.8, 3.6, G.RIEM, {"rand": 0.5})
	d.dy = 0.0
	_gansje(8.5, 84.0, 9.5, -1.0, false)
	_gansje(23.0, 90.0, 10.5, 0.35, false)
	_gansje(73.5, 89.5, 10.5, -0.2, true)

## Een donzen kopje. `kijk` = waar het heen kijkt (-1 links, 1 rechts).
func _gansje(x: float, y: float, r: float, kijk: float, hoed: bool) -> void:
	var op: float = {"schrik": -3.0, "lacht": -1.5, "blij": -1.0, "sip": 2.0}.get(gevoel, 0.0)
	y += op
	for q: Array in [[-1.6, -20.0], [1.4, 14.0]]: d.bol(x + q[0], y - r - 0.5, 1.5, 3.2, G.DONS, {"hoek": q[1], "rand": 0.3})
	d.bol(x, y + r * 1.3, r * 1.1, r, G.DONS, {"rand": 0.3})
	d.bol(x, y, r, r * 0.95, G.DONS, {"e": 2.15, "rand": 0.35, "val": 1})
	d.bol(x - 0.5, y - r * 0.62, r * 0.66, r * 0.36, G.DONS_D, {"op": true, "plat": 0.4})
	var mx := x + kijk * r * 0.42
	if not hoed:
		for s: float in [-1.0, 1.0]:
			var ox := mx + s * r * 0.40
			if ox < x - r * 0.86 or ox > x + r * 0.9: continue
			if dicht or gevoel == "lacht": d.boog(ox, y - 0.5, 1.9, 1.4 if gevoel == "lacht" else -1.0, OOG, 1)
			elif gevoel == "schrik": d.stip(ox, y - 0.5, 2.4, 2.6, OOG); d.stip(ox, y - 0.5, 1.5, 1.7, WIT); d.px(int(ox), int(y - 0.5), OOG)
			else: d.stip(ox, y - 0.5, 1.6, 2.0, OOG); d.px(int(ox + 0.5), int(y - 1.5), GLANS)
	if gevoel in ["schrik", "lacht"]:
		d.bol(mx, y + r * 0.56, r * 0.28, r * 0.24, (C["e"] as Color).darkened(0.14), {"rand": 0.4})
		d.stip(mx, y + r * 0.50, r * 0.18, r * 0.12, MOND_D)
	d.bol(mx, y + r * 0.32, r * 0.34, r * 0.20, C["e"], {"rand": 0.4})
	if hoed:
		var k := 0.15 if gevoel != "schrik" else -0.45
		d.bol(x, y - r * k, r * 1.20, r * 0.30, G.HOED, {"e": 2.4, "rand": 0.45, "val": 2})
		d.hoeken([[x - r * 0.72, y - r * k], [x - r * 0.60, y - r * (0.75 + k)], [x - r * 0.15, y - r * (0.98 + k)], [x + r * 0.15, y - r * (0.98 + k)], [x + r * 0.60, y - r * (0.75 + k)], [x + r * 0.72, y - r * k]], G.HOED, {"glad": 1, "rond": 3.0, "rand": 0.35})
		d.hoeken([[x - r * 0.70, y - r * (0.20 + k)], [x + r * 0.70, y - r * (0.20 + k)], [x + r * 0.72, y - r * (k - 0.02)], [x - r * 0.72, y - r * (k - 0.02)]], G.RIEM, {"op": true, "rond": 1.0})
		if gevoel == "schrik": for s: float in [-1.0, 1.0]: d.stip(x + s * 3.0, y - 0.5, 1.5, 1.7, OOG)

## Nadenken: een vleugel tegen haar snavel.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 74], [57, 67], [61, 70], [68, 86], [62, 93], [54, 88]], C["d"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(56 + i * 4, 77 + i * 3, 59 + i * 4, 84 + i * 3, (C["d"] as Color).darkened(0.2))
	_gansje(73.5, 89.5, 10.5, -0.2, true)
