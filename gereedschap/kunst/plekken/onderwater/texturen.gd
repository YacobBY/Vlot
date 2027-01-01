# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bodem van het meer: zand met ribbels, licht in het midden en opgelost in het water in de verte.
const Diep := preload("res://plekken/onderwater/diep.gd")
const SOORTEN := ["bodem"]
const O := Vector2i(135, 104)
const STEMPELS := {
	"mossel": [".VV..", "VvWV.", "VWvWV", ".VVV."],
	"slakje": [".eE.", "eEaE", "AaaA"],
	"steen_a": [".ts.", "tssS", ".SS."],
	"steen_b": [".ts", "sSS"],
	"sprietje": ["m..m", ".mM.", ".M.."],
}

static func kleur(_p: Vector2i, px: Vector2i, _zaad: int, _soort: String) -> Color: return Diep.bodem(px.x + O.x, px.y + O.y)
