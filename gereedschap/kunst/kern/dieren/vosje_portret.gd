# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van het vosje dat de wind is, hoort bij vosje.gd: de kop van Vos, maar van een kind. Ronder, met grote ogen, oren waar hij nog in moet groeien, bolle witte wangen, een klein neusje, en
## een sjaal die hoger komt dan zijn kin.
const Vosje := preload("res://kern/dieren/vosje.gd")

func maten() -> Dictionary:
	return {"oog": [13.5, 55.5, 5.4, 6.4], "mond": [71.5, 5.6], "hoed": [40.0, 21.0], "hals": [84.0, 20.0], "wang": [20.5, 66.0], "lip": 66.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 124, 33, 40, C["b"], {"e": 2.3})
	d.bol(44, 84, 17, 18, C["b"], {"e": 2.3})
	d.bol(44, 122, 15, 32, C["l"], {"e": 2.4, "plat": 0.3})

func kop(m: Dictionary) -> void:
	_puntoren(18, 41, 14.5, 30, C["b"], C["l"], C["e"])
	for s: float in [-1.0, 1.0]:                            # wangen met een puntje
		d.hoeken([[44 + s * 20, 55], [44 + s * 33, 61], [44 + s * 30, 67], [44 + s * 31, 72], [44 + s * 22, 78], [44 + s * 8, 78]], C["l"], {"glad": 1, "val": 3, "rond": 4.0})
	d.bol(44, 56, 27, 21.5, C["b"], {"e": 2.4, "val": 3})
	var bol := 1.0 if gevoel in ["blij", "lacht"] else 0.0
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 17.0, 69, 13.5 + bol, 9.5 + bol, C["l"], {"e": 2.2, "plat": 0.1})
	d.bol(44, 71, 13, 8.0, C["l"], {"plat": 0.2})
	for q: Array in [[-3.0, 0.0, -22.0], [2.0, -1.5, 14.0]]: d.bol(44 + q[0], 35.0 + q[1], 2.6, 5.5, C["b"], {"hoek": q[2], "rand": 0.25})      # een plukje
	_ogen(m)
	if open_ > 2.0: d.bol(44, 74 + open_ * 0.5, 8.5, 5.5, C["l"], {"plat": 0.2})
	_neus(44, 64.0, 3.8, 2.8, NEUS)
	_mond(m)

## De sjaal komt over zijn kin heen, en het ene eind hangt ervoor.
func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	var k: Color = Vosje.SJAAL
	d.hoeken([[53, 86], [65, 84], [69, 99], [56, 99]], k, {"rond": 3.0, "rand": 0.45})
	d.hoeken([[54.4, 92], [67, 90], [68, 94.5], [55.4, 96.5]], Vosje.SJAAL_L, {"op": true, "rond": 1.5})
	d.hoeken([[19, 76], [25, 81], [36, 83], [52, 83], [63, 81], [69, 76], [72, 83], [67, 89], [56, 92.5], [32, 92.5], [21, 89], [16, 83]], k, {"glad": 1, "rond": 4.0, "rand": 0.45, "val": 1})
	for x: float in [24.5, 37.5, 50.5, 63.5]:
		var bui := (x - 44.0) * 0.10
		d.hoeken([[x - 3.2 - bui, 75], [x + 3.2 - bui, 75], [x + 3.0 + bui, 95], [x - 3.0 + bui, 95]], Vosje.SJAAL_L, {"op": true})

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 92], [66, 89], [70, 98], [56, 98]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(58, 84, 7.0, 6.0, C["e"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(56 + i * 4, 79.5, 56 + i * 4, 81.5, (C["e"] as Color).darkened(0.28))
