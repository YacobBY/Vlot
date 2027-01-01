# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/poortgans.gd"
## De poortwachtster in het wit, zoals ze in het verhaal beschreven staat ("groot, wit, luid"): dezelfde gans (poortgans.gd) met oranje snavel en poten. De keuze is aan wie het verhaal bouwt.
func gegevens() -> Dictionary:
	var g := super()
	g["kleuren"] = {"b": Color("#FBF6EA"), "d": Color("#D9D0C0"), "e": Color("#F29B45"), "l": WIT_, "h": Color("#FBF6EA"), "hd": Color("#DDD5C6"), "g": Color("#F2ECDF"), "gd": Color("#CFC7B8"), "gl": Color("#FFFDF6"), "s": Color("#F29B45"), "sd": Color("#CF7C33"), "po": Color("#EE9642")}
	g["ook"] = (g["ook"] as Dictionary).duplicate()
	for h: String in g["ook"].keys():                                     # poortgans@om hoort bij de andere; hier heten ze om, om_loopA ...
		if h.contains("@"): g["ook"].erase(h)
	return g
