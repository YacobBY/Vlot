# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Vos met zijn groene hoed op, hoort bij vos@hoed.gd: de vos van portret.gd.
const Hoed := preload("res://kern/dieren/vos@hoed.gd")

func maten() -> Dictionary: return MATEN["vos"].merged({"lip": 66.5, "trek": []})

func lijf() -> void:
	kind = "vos"
	_lijf()

func kop(m: Dictionary) -> void: _vos(m)

func voor(_m: Dictionary) -> void:
	d.hoeken([[61, 33], [66, 22], [74, 10], [77, 11], [75, 22], [67, 33]], Hoed.LINT, {"glad": 1, "rond": 2.0, "rand": 0.4})
	d.lijn(65, 31, 74, 14, Hoed.LINT.lightened(0.3))
	d.bol(44, 38, 28, 5.6, Hoed.VILT_D, {"e": 2.3, "val": 3, "rand": 0.4})
	d.hoeken([[26, 37], [27, 24], [32, 14], [41, 15.5], [47, 15.5], [56, 14], [61, 24], [62, 37], [44, 39]], Hoed.VILT, {"glad": 1, "rond": 5.0, "rand": 0.3})
	d.hoeken([[26, 31], [62, 31], [62.5, 37], [44, 39], [25.5, 37]], Hoed.LINT, {"op": true, "rond": 2.0})
