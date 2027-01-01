# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden, deel 2: nog meer woorden die een kind in Los op het lege bord kan leggen (spel/spelletjes/gemeen/woorden.json). Zie woorden1.gd. Los zoekt vanzelf ook in dit vel.
static func bak(uit: String) -> void: load("res://onderdelen/woorden1.gd").maak(uit, "woorden2", ["groep12", "groep13", "groep14", "groep17"])
