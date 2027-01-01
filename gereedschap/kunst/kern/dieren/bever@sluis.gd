# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/bever.gd"
## De sluiswachter van Regelrecht, de nicht van Bever: dezelfde staart en dezelfde tanden, maar met een gele regenjas, een zuidwester en groene laarzen. Ze praten niet over elkaar.
func _init() -> void:
	super()
	sluis = true

func gegevens() -> Dictionary:
	var g := super()
	g["kleuren"] = {"b": Color("#8E6650"), "d": Color("#684839"), "e": Color("#D69A88"), "l": Color("#DCBDA0"), "t": Color("#5C4339")}      # iets grijzer dan haar nicht
	g["plek"] = "sluiskade"
	return g
