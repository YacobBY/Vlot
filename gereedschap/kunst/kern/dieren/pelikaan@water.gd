# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/pelikaan.gd"
## Pelikaan op het water: hij dobbert, met zijn pet op en de post droog in zijn zak. Zijn voetpunt ligt op het water.
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"gaaptA": {"oog": 3}, "gaaptB": {"oog": 3}, "geeft": {}, "geeft_praatA": {}, "geeft_praatB": {}}
	g["loop"] = [0.9, 0.36, 0.6]
	return g

## Springen gaat op het water niet hoog, en lopen is peddelen.
func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	s["stand"] = "drijft"
	s["op"] = float(s["op"]) * 0.4
	if naam in ["loopA", "loopM", "loopB"]: s["rol"] = {"loopA": 0.06, "loopM": 0.0, "loopB": -0.06}[naam]
	if naam == "hap1": s["kop"] = [1.6, -3.0]
	if naam.begins_with("slaapt"): s["kop"] = [0.6, -4.6 if naam == "slaaptA" else -4.1]
	return s
