# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mier.gd"
## MIER AAN ZEE (Hup, verhaal 2, hoofdstukje 5): de muts is haar zwembroek, tot onder haar oksels, met de boord bovenaan. Haar hoedje houdt ze op. Zonder koffer.
const MINT := Color("#93D1BC")
const LILA := Color("#BBA4E0")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "juichA", "juichB", "wijstA", "wijstB", "stamptA", "stamptB"]
func houdingen() -> Array: return HEEFT
func met_koffer() -> bool: return false
func gegevens() -> Dictionary: return super().merged({"plek": "beekweg"}, true)

func model() -> void:
	super()
	var h: Array = doet["heup"]
	var zit: bool = doet["stand"] != "op"
	var m := Vector3(h[0], float(h[1]) + float(doet["op"]) + (0.0 if not zit else -2.6), 0)
	_T = _stelsel(m, float(doet["schuin"]), 0.0, doet["zij"])
	_bol(Vector3(0.1, 0.9, 0), Vector3(4.3, 3.9, 4.5), MINT, "broek")
	_kleur(Vector3(0, 1.0, 0), Vector3(9, 0.36, 9), Color("#FFFDF6"), "broek")
	_bus(Vector3(0.1, 3.6, 0), 0.95, 4.0, 3.9, LILA, "boord", 0.7)
	_T = Transform3D.IDENTITY
