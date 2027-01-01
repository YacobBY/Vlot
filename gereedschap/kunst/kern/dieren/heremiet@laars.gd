# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/heremiet.gd"
## Heremiet in een groene regenlaars met een plakkertje. De deur zit in de neus, en gluren doet hij uit de schacht. Alle houdingen zijn die van heremiet.gd.
const RUBBER := Color("#4E9A78")
const RUBBER_D := Color("#37775F")
const ZOOL := Color("#F0E0BC")
const PLAK := Color("#F3CF74")

func _huis(_los: float) -> void:
	_bol(Vector3(1.0, 1.3, 0), Vector3(8.6, 1.4, 5.3), ZOOL, "zool")
	_bol(Vector3(2.4, 4.4, 0), Vector3(7.2, 4.1, 4.9), RUBBER, "pot")
	_bus(Vector3(-2.0, 10.2, 0), 6.2, 4.6, 5.0, RUBBER, "pot", 0.6)
	_bol(Vector3(-2.0, 4.6, 0), Vector3(5.0, 3.6, 4.9), RUBBER, "pot", 2.0)
	_bus(Vector3(-2.0, 16.2, 0), 0.8, 5.5, 5.5, RUBBER_D, "rand", 0.5)
	_kleur(Vector3(-2.0, 17.0, 0), Vector3(4.3, 0.7, 4.3), DIEP, "rand")
	for kant: float in [-1.0, 1.0]:                                                          # lusjes om hem aan te trekken
		_staf(Vector3(-3.2, 16.4, kant * 5.0), Vector3(-2.0, 19.0, kant * 5.4), 0.6, 0.6, RUBBER_D, "lus%d" % int(kant))
		_staf(Vector3(-2.0, 19.0, kant * 5.4), Vector3(-0.8, 16.4, kant * 5.0), 0.6, 0.6, RUBBER_D, "lus%d" % int(kant), 0.3)
	_kleur(Vector3(-1.0, 10.6, 5.0), Vector3(2.0, 1.7, 1.6), PLAK, "pot", Vector3(0, 0, 0.2))                         # een plakkertje op een gat
	_kleur(Vector3(-6.8, 9.6, 1.4), Vector3(1.4, 1.7, 2.0), PLAK, "pot")
	_deur(Vector3(8.6, 4.4, 0), Vector3(2.8, 2.9, 3.3), "pot", RUBBER_D)

func _boven() -> Vector3: return Vector3(-2.0, 17.4 if not doet["gluurt"] else 22.6, 0)
