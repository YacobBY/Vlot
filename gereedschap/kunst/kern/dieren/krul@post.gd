# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul@brief.gd"
## Krul met de brief, nog zonder zegel: hij zoekt er een.
func _init(pak_ := "") -> void:
	super(pak_)
	met_zegel = false

func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB"]
