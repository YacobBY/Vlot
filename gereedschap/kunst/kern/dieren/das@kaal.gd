# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS ZONDER PET (Los, zomer: zijn pet ligt op tafel, en hij wil hem ophangen). Een plukje op zijn kruin. Ook de basis van das@kamer en das@hamer.
func gegevens() -> Dictionary: return super().merged({"plek": "dashuis"}, true)

func _kop(t: Transform3D) -> void:
	super(t)
	_vorm = _vorm.filter(func(w: Dictionary) -> bool: return not str(w["g"]) in ["pet", "klep"])
	_T = t
	_bol(Vector3(-0.4, 6.4, 0), Vector3(5.0, 4.6, 5.6), C["l"], "kop", 1.0)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(0.6, 8.0, kant * 3.5), Vector3(5.6, 4.4, 1.7), C["d"], "kop", Vector3(kant * 0.10, 0, 0))
	for q: Array in [[0.6, -0.5, 2.0, -1.4], [0.0, 0.5, 1.2, 1.6]]: _staf(Vector3(q[0], 10.6, q[1]), Vector3(q[2], 13.0, q[3]), 0.9, 0.3, C["l"], "kop", 0.6)
