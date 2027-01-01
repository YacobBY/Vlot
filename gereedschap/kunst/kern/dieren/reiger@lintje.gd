# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger.gd"
## Reiger met een lintje op zijn borst (Bron, verhaal 3): voor iets dat in de krant stond, en dat hij niet deed. Alle houdingen van reiger.gd. Van dichtbij, en omgedraaid: `bron_straat` `lintje#0` tot `#3`.
func _erbij_aan(_lijf: Transform3D, _kop_: Transform3D, keel: Vector3, _as: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_wijs("lintje", keel + Vector3(2.6, -4.2, 4.6))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var rijen := ["bbwwBB", "bbwwBB", ".bwwB.", ".bwwB.", ".gGgg.", "gGoogd", "goOood", "ggoodd", ".dddd."]
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, "lintje", rijen, {"b": Color("#426B9E"), "B": Color("#6F9FD6"), "w": Color("#FBF6EC"), "g": Color("#F3BE48"), "G": Color("#FFE9A6"), "d": Color("#B87F38"), "o": Color("#E8824A"), "O": Color("#FFF6DC")}, o, spiegel, Vector2i.ZERO, true)
