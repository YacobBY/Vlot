# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/vos@inkt.gd"
## VOS MET SOEP OVER ZIJN OREN (Los, winter): hij schepte met de hele pan. `drinkt` (A en B): hij houdt de pan voor zijn snuit, en de soep loopt over zijn kop.
const SOEP := Color("#FFDC8E")
const PANROOD := Color("#D9665C")
const PANWIT := Color("#FBF7EF")

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	return q.merged({"oor": "hang"}, true) if naam != "schrikA" else q

func _snuit_kleur() -> void: pass

## Zijn hoed staat scheef, en er loopt soep onderuit: over zijn voorhoofd en langs zijn oren.
func _hoofd(t: Transform3D) -> void:
	super(t)
	_T = t
	_kleur(Vector3(1.6, 5.2, 0), Vector3(3.6, 2.2, 4.4), SOEP, "kop")
	for q: Array in [[3.9, 3.8, 0.6, 3.0], [3.4, 3.8, -2.2, 1.8], [1.4, 3.6, 5.4, 4.6], [3.0, 3.8, 3.4, 1.6]]: _staf(Vector3(q[0], q[1], q[2]), Vector3(q[0] + 0.9, q[1] - q[3], q[2] + signf(q[2]) * 0.4), 1.15, 0.95, SOEP, "soep")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(-0.6, 4.8, kant * 5.0), Vector3(-1.2, 2.6, kant * 8.6), 1.7, 1.3, SOEP, "soep")
	_bol(Vector3(-1.4, 3.4, 7.4), Vector3(1.4, 1.2, 1.4), Color("#E8692E"), "wortel")

func _rietje(bek: Vector3) -> void:
	_T = Transform3D(Basis(Vector3.UP, -0.5) * Basis(Vector3.BACK, 0.95), bek + Vector3(1.6, 0.4, 0.4))
	_bus(Vector3(0, -3.6, 0), 2.9, 3.6, 4.2, PANROOD, "pan", 0.6)
	_bus(Vector3(0, -0.5, 0), 0.6, 4.7, 4.7, PANWIT, "panrand", 0.4)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(0, -2.2, kant * 4.0), Vector3(0, -2.2, kant * 5.8), 0.8, 0.8, GRIP, "greep%d" % kant)
	_T = Transform3D.IDENTITY
