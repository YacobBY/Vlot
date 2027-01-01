# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De keuken van het hotel, voor Schrappen.
const MAP := "res://plekken/gracht"

func bouw() -> void:
	maat(252, 168, Vector2i(120, 52))
	kamer("tegel/wand", "tegel", {"vloerkleur": Color("#C9A58F"), "plint": Palet.BLAUW[3], "hoog": 200})
	zet("fornuis", 8, 24, {"los": false, "p": {}})
	zet("aanrecht", 34, 8, {"los": false, "p": {}})
	zet("pannenrek", 32, 1, {"y": 26, "los": false, "blok": false, "schaduw": false})
	zet("koelkast", 58, 8, {"los": false})
	zet("pottenplank", 2, 52, {"y": 22, "los": false, "blok": false, "schaduw": false})
