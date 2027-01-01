# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/snoek.gd"
## Snoek zonder zijn bak: hij zwemt in de haven, met zijn kop en zijn staart boven water. Zijn voetpunt ligt op het water, en wat eronder zit zie je niet. Zijn monocle houdt hij op, en zijn strik ook.
func _init(pak_ := "") -> void:
	super(pak_)
	bak = false

func gegevens() -> Dictionary:
	var g := super()
	g["loop"] = [1.3, 0.36, 0.6]
	return g

func _begin(naam: String) -> Dictionary:
	var dut := naam.begins_with("slaapt")
	var s := super(naam if not dut else "rust")
	s["spat"] = 0                                 # de druppels horen bij zijn bak
	s["bellen"] = 0
	if dut: s.merge({"kop": [0.6, -3.4 if naam.ends_with("A") else -2.9, 0.0], "knik": 0.10, "scheef": 0.10}, true)          # slapen doet hij drijvend, met zijn kin op het water
	return s
