# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden, deel 1, tweede vel: de dieren die er al waren (onderdelen/woorden/dieren.gd). Zie woorden1.gd.
static func bak(uit: String) -> void:
	load("res://onderdelen/woorden1.gd").maak(uit, "woorden1b", ["dieren"], 1)
	load("res://onderdelen/woorden/dieren.gd").ruim_op()
