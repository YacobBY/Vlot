# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/muis_rond.gd"
## De muis voor het plaatje bij het woord: zonder sjaaltje en knapzak (die zijn van Komma).

func _init() -> void: super("")
func model() -> void:
	super()
	_vorm = _vorm.filter(func(q: Dictionary) -> bool: return not q["g"] in ["sjaal", "knapzak"])
