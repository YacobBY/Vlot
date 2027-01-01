# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/pelikaan.gd"
## Pelikaan als alles bezorgd is: een platte zak, en geen brief meer te zien. Alle houdingen zijn die van pelikaan.gd. Gapen kan nog steeds, maar er komt niets uit.
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"gaaptA": {"oog": 3}, "gaaptB": {"oog": 3}}
	return g

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	s["post"] = 0
	return s
