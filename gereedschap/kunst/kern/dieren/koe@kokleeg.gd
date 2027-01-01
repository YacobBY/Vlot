# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/koe@kok.gd"
## Koe de kok zonder haar lepel (die heeft Kat). Loopt ze, dan duwt ze haar kar voor zich uit; `duwt` = ze staat erachter, met haar hoeven op de duwstang.
const HEEFT_2 := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "loopA", "loopM", "loopB", "duwt", "buigt"]

func _init() -> void:
	super()
	met_lepel = false

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"duwt": {}, "buigt": {"oor": "vooruit"}}
	g["ook"] = {}
	return g

func houdingen() -> Array: return HEEFT_2

func _stand() -> Dictionary:
	var s := super()
	var naam: String = p["naam"]
	s["poot"][3] = Vector3(4.8, 10.4, 10.0)
	s["knie"][3] = Vector3(1.0, 12.4, 9.4)
	if naam in ["loopA", "loopM", "loopB", "duwt"]:
		for i: int in [2, 3]:
			var kant := -1.0 if i == 2 else 1.0
			s["poot"][i] = Vector3(12.6, 12.2, kant * 6.2)
			s["knie"][i] = Vector3(6.0, 11.8, kant * 8.2)
		s["borst"].x += 0.8
		s["kop"].x += 0.6
	match naam:
		"blijA", "blijB":
			s["poot"][3] = Vector3(5.6, 15.8 if naam == "blijA" else 13.6, 12.6)
			s["knie"][3] = Vector3(2.2, 12.6, 10.4)
		"wijs":
			s["poot"][3] = Vector3(4.8, 10.4, 10.0)
			s["knie"][3] = Vector3(1.0, 12.4, 9.4)
			_zwaai(s, Vector3(13.6, 16.4, -7.4))
	return s
