# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster.gd"
## Haak op de laatste bladzij van Klopt, als hij "Klopt." zegt, zonder haakjes. Zijn kop staat recht, en hij kijkt met allebei zijn ogen. Het is vooral voor het portret; het lijf staat ook in ekster.gd, als `klopt`.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB"]

func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"rust": {"oog": 7}, "kijk": {"oog": 7}, "praatA": {"oog": 7}, "praatB": {"oog": 7}}
	g["ook"] = {}
	g["alleen_voor"] = []
	return g

func stand(naam: String) -> Dictionary: return super({"rust": "klopt", "knipper": "klopt", "praatA": "klopt_praatA", "praatB": "klopt_praatB"}.get(naam, naam)).merged({"scheef": -0.28}, true)
