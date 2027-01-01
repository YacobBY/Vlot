# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/vosje.gd"
## HET VOSJE MET ZIJN MUTSJE OP (Los, lente, het slot): blauw met wit, met twee knopjes, hetzelfde mutsje dat in de wei lag. Alle houdingen zijn die van vosje.gd.
const MUTS := Color("#6CAFD5")
const MUTS_L := Color("#F1F9FD")

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t * _stelsel(Vector3(-0.2, 5.4, 0), 0.06)
	_bol(Vector3(0, 1.8, 0), Vector3(4.9, 4.2, 4.2), MUTS, "muts")
	_kleur(Vector3(0, 2.6, 0), Vector3(9, 0.85, 9), MUTS_L, "muts")
	_bus(Vector3(0.1, 0.1, 0), 0.9, 5.0, 4.9, MUTS_L, "boord", 0.5)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(0.4, 6.2, kant * 2.1), Vector3(1.5, 1.5, 1.5), MUTS, "knop%d" % kant)
