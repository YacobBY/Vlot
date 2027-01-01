# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster_portret.gd"
## Haak als het klopt: zijn kop recht, geen hangend ooglid, geen opgetrokken wenkbrauw.
func kop(m: Dictionary) -> void:
	super(m)

func _ogen(m: Dictionary) -> void: super(m)

func _r(x: float, y: float) -> Vector2:
	scheef = 0.0
	return Vector2(x, y)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel in ["neutraal", "blij"]: _kijker(x, y, rx, ry, s, -ry * 1.3, 0.0)
	else: super(x, y, rx, ry, s)

func _wenkbrauwen(q: Array) -> void: if gevoel != "neutraal": super(q)
