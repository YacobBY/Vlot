# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul_portret.gd"
## Krul met een pan op zijn kop, hoort bij krul@pan.gd. Zijn steeltjes komen er aan allebei de kanten onderuit.
const Pan := preload("res://kern/dieren/krul@pan.gd")
const ONDERUIT := {
	"neutraal": [[28.5, 50.0], [28.5, 50.0], 3.0], "blij": [[30.0, 47.0], [30.0, 47.0], 3.0], "lacht": [[30.5, 47.0], [30.5, 47.0], 3.0], "sip": [[30.0, 62.0], [30.0, 62.0], 0.0],
	"schrik": [[29.5, 46.0], [29.5, 46.0], 2.0], "denkt": [[30.0, 55.0], [29.0, 46.0], 3.0], "boos": [[28.0, 52.0], [28.0, 52.0], 3.0],
}

func _stelen() -> Array: return ONDERUIT[gevoel]
func _voet(s: float) -> Vector2: return Vector2(44 + s * 17.5, 64)

func voor(_m: Dictionary) -> void:
	var op := -5.0 if gevoel == "schrik" else 0.0
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(-5.0))
		return [44.0 + q.x, 51.5 + op + q.y]
	d.hoeken([om.call(-16, -13.5), om.call(-37, -17), om.call(-39, -19.5), om.call(-37, -22), om.call(-16, -18)], Pan.STEEL, {"glad": 1, "rond": 2.4, "rand": 0.4})
	d.bol(om.call(-34.5, -19)[0], om.call(-34.5, -19)[1], 1.6, 1.2, Pan.STEEL.darkened(0.35), {"toon": Doek.VLAK})
	d.hoeken([om.call(-19, 0), om.call(-19, -14), om.call(-15, -21), om.call(15, -21), om.call(19, -14), om.call(19, 0)], Pan.PAN, {"glad": 1, "rond": 5.0, "rand": 0.3})
	d.hoeken([om.call(-21, -2.5), om.call(21, -2.5), om.call(21, 2), om.call(-21, 2)], Pan.PAN_L, {"rond": 2.0, "rand": 0.45, "val": 3})
