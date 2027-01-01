# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Een deftige slaapkamer, voor Schrappen.
const MAP := "res://plekken/gracht"

func bouw() -> void:
	maat(252, 168, Vector2i(120, 52))
	lucht("dag", 60, {})
	kamer("behang/streep", "planken", {"kleur": Color("#9FB9B4"), "kleur_z": Color("#B4CAC2"), "plint": Palet.WITHOUT[1], "hoog": 200})
	gat("x", 24, 13, 15, 17, {"lijst": Palet.WITHOUT[1], "ruit": [2, 2]})
	vlak(vak(16, 16, 54, 46), "tapijt", {"kleur": Color("#A84F57")})
	vlak(vak(19, 19, 51, 43), "tapijt", {"kleur": Color("#C27A6C")})
	zet("lijst", 30, 1, {"y": 15, "los": false, "blok": false, "schaduw": false})
	zet("staande_lamp", 62, 7, {"los": false})
	zet("nachtkastje", 7, 8, {"los": false})
