# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger_portret.gd"
## De reiger met het platte petje van het loket, hoort bij reiger@sok.gd.
const S := preload("res://kern/dieren/reiger@sok.gd")

func voor(_m: Dictionary) -> void: petje(d)

static func petje(d: Doek) -> void:
	d.bol(44, 23, 23.5, 9.5, S.PET, {"e": 2.5, "val": 2})
	d.bol(44, 20, 19, 5.0, S.PET.lightened(0.10), {"e": 2.3, "op": true, "toon": 0})
	d.bol(44, 31.0, 20.0, 4.6, S.BIES, {"e": 3.0, "rand": 0.4})
	d.bol(44, 35.5, 17.5, 4.2, S.PET_D, {"e": 2.4, "val": 3, "rand": 0.3})
	d.lijn(32, 34, 50, 33, S.PET.lightened(0.18))
	d.bol(44, 27.5, 3.6, 3.8, Color("#FFE9A6"), {"rand": 0.7, "e": 2.0})
