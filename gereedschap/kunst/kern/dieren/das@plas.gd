# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@jas.gd"
## Das als een plas; bevroren is hij in de houding ijs. Alles staat in das@jas.gd.
func _init(pak_ := "") -> void:
	ding = "plas"
	super(pak_)

func gegevens() -> Dictionary:
	var g := super()
	(g["eigen"] as Dictionary).merge({"ijs": {}, "ijs_knipper": {"oog": 3}})
	return g
