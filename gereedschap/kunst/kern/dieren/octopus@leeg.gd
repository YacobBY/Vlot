# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/octopus.gd"
## Octopus zonder dingen: hij heeft alles weggegeven, of hij moet nog beginnen. Alle houdingen zijn die van octopus.gd.
##   zwaait (A en B)    met vier armen tegelijk
##   jongleert (A en B) ook zonder dingen: hij doet alsof, en mist er geen een
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"jongleertA": {"oog": 0, "mond": 1}, "jongleertB": {"oog": 0, "mond": 3}, "zoektA": {"oog": 0, "mond": 2}, "zoektB": {"oog": 0, "mond": 3}, "zwaaitA": {"mond": 1}, "zwaaitB": {"mond": 1}}
	return g

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	s["kwijt"] = "alles"
	if naam == "zwaaitA": s.merge({"boek": [0.4, 22.6, 13.6], "pen": [0.4, 23.4, 9.0], "kopje": [3.0, 15.4, 15.4], "touw": [3.0, 16.4, 12.4], "rol": 0.05, "kop": [0.0, 0.4, 0.6]}, true)
	if naam == "zwaaitB": s.merge({"boek": [0.4, 23.4, 9.0], "pen": [0.4, 22.6, 13.6], "kopje": [3.0, 16.4, 12.4], "touw": [3.0, 15.4, 15.4], "rol": -0.05, "kop": [0.0, 0.4, -0.6]}, true)
	return s
