# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/haan.gd"
## De haan van het dorp, twee keer zo groot: zo hangt hij boven het dak waar de maan hoort. Zijn lijf is dat van kern/dieren/haan.gd; alleen de ogen en de snavel zijn op deze maat opnieuw getekend.

const MAAL := 1.86

func _init() -> void:
	groot = MAAL

func model() -> void:
	super()
	for w: Dictionary in _vorm: w["straal"] *= MAAL          # elke vorm krijgt zo een groter vak op het beeld

const GROOT_OOG := {
	"open": ["...XXXXX...", "..XXXXXXX..", ".XXXXXwwXX.", ".XXXXXwwXX.", "XXXXXXwwXXX", "XXXXXXXXXXX", "XXwXXXXXXXX", ".XXXXXXXXX.", ".XXXXXXXXX.", "..XXXXXXX..", "...XXXXX..."],
	"knijp": ["...........", "...XXXXX...", "..XXXXXXX..", ".XXX...XXX.", "XXX.....XXX", "XX.......XX", "X.........X"],
	"schrik": ["....XXXXX....", "..XXwwwwwXX..", ".XwwwwwwwwwX.", ".XwwwwwwwwwX.", "XwwwwwwwwwwwX", "XwwwwXXXwwwwX", "XwwwwXXXwwwwX", "XwwwwXXXwwwwX", "XwwwwwwwwwwwX", ".XwwwwwwwwwX.", ".XwwwwwwwwwX.", "..XXwwwwwXX..", "....XXXXX...."],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var huid: Color = C["g"]
	var kl := {"X": INKT, "w": Color.WHITE, "r": BLOS, "n": (C["e"] as Color).darkened(0.40), "h": huid}
	var stand_: String = {"schrikA": "schrik", "schrikB": "schrik", "kraaiA": "knijp", "kraaitA": "knijp", "kraaitB": "knijp", "kraaiB": "knijp"}.get(str(p["naam"]), "open")
	for naam: String in ["oog_ver", "oog"]:
		_erop(img, z, naam, GROOT_OOG[stand_], kl, o, spiegel, Vector2i(0, -1))
	for naam: String in ["blos_ver", "blos"]: _erop(img, z, naam, ["..rrr..", ".rrrrr.", "rrrrrrr", ".rrrrr."], kl, o, spiegel)
	_erop(img, z, "gaatjes", ["nn", "nn"], kl, o, spiegel)
