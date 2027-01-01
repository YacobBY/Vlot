# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/vos_glad.gd"
## VOS MET ZIJN HOED OP (Los): dezelfde vos, met de groene hoed met een rood lint en een veer die de vis in hoofdstukje 4 op had. In de lente vliegt hij eraf (los_spul3 `hoed`).
const VILT := Color("#8E9A62")
const VILT_D := Color("#6F7C4C")
const LINT := Color("#D8615C")

func gegevens() -> Dictionary:
	return {"kleuren": {"b": Color("#EC8752"), "d": Color("#CF6D3E"), "e": Color("#7E4D3C"), "l": Color("#FFF4E8")}, "loop": [1.4, 0.54, 1.6], "staat": "twee", "plek": "dorpsplein",
		"eigen": {"kwispelA": {}, "kwispelB": {}, "snuif": {}, "zitsip": {}, "strek": {}}}

func _hoofd(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-0.9, 5.5, 0), -0.10, 0.0, 0.05)
	_bus(Vector3(0, 0, 0), 0.55, 6.3, 6.5, VILT_D, "rand", 0.5)
	_bus(Vector3(0, 2.7, 0), 2.6, 4.2, 3.4, VILT, "hoed", 1.1)
	_kleur(Vector3(0, 0.9, 0), Vector3(9, 0.9, 9), LINT, "hoed")
	_staf(Vector3(-0.6, 1.4, 4.0), Vector3(-2.6, 5.6, 5.6), 0.85, 0.75, LINT, "veer")
	_staf(Vector3(-2.6, 5.6, 5.6), Vector3(-4.0, 7.6, 7.2), 0.75, 0.35, LINT.lightened(0.18), "veer")
