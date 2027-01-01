# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden, deel 2, tweede vel: nog meer dieren die er al waren, in klein formaat (onderdelen/woorden/dieren2.gd). Zie woorden1.gd.
static func bak(uit: String) -> void:
	load("res://onderdelen/woorden1.gd").maak(uit, "woorden2b", ["dieren2"], 1)
	load("res://onderdelen/woorden/dieren2.gd").ruim_op()
