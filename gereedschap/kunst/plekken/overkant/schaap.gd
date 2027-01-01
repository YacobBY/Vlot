# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## Een schaap van de dijk, in dezelfde gladde vormen als de andere kleine beesten. Houdingen: rust  graast  kauwt  kijk  blaat. Voetpunt: tussen de poten.
const WOL := Color("#FBF4E6")
const KOP := Color("#6B6070")
const POOT := Color("#5C5363")

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func vorm() -> void:
	C = {"l": WOL}
	_lijf(0.15)
	for q: Array in [[4.4, 2.4], [4.4, -2.4], [-4.6, 2.4], [-4.6, -2.4]]: _staf(Vector3(q[0], 5.0, q[1]), Vector3(q[0], 0.5, q[1]), 1.0, 0.85, POOT, "poot")
	_bol(Vector3(-0.4, 7.4, 0), Vector3(7.4, 4.4, 4.5), WOL, "wol", 1.6)
	for q: Array in [[4.2, 9.6, 1.6], [0.6, 10.6, 0.8], [-3.6, 10.0, 1.4], [-6.4, 7.8, 0.6], [2.4, 6.0, 3.0], [-2.6, 5.9, 3.1], [5.8, 7.2, 1.8]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(2.7, 2.2, 2.2), WOL, "wol", 0.9)
	_bol(Vector3(-8.0, 7.2, 0), Vector3(1.5, 1.6, 1.3), WOL, "staart", 0.8)
	var laag := doet in ["graast", "kauwt"]
	if laag: _staf(Vector3(5.6, 8.0, 0), Vector3(9.0, 4.0, 0), 2.6, 1.9, WOL, "wol", 1.2)
	else: _staf(Vector3(5.2, 8.6, 0), Vector3(7.8, 11.4, 0), 2.6, 2.1, WOL, "wol", 1.2)
	_deel(Vector3(10.0, 3.0, 0) if laag else Vector3(8.6, 12.6, 0), -0.75 if laag else (0.1 if doet != "blaat" else 0.35), 0.5 if doet == "kijk" else 0.1)
	_bol(Vector3(0.9, 0, 0), Vector3(3.0, 1.9, 1.8), KOP, "kop", 1.0)
	_bol(Vector3(-0.9, 1.5, 0), Vector3(1.9, 1.5, 1.8), WOL, "kuif", 0.8)
	for s: float in [-1.0, 1.0]: _bol(Vector3(-0.8, 0.2, s * 2.6), Vector3(0.8, 0.7, 1.5), KOP, "oor", 0.5)
	if doet in ["blaat", "kauwt"]: _bol(Vector3(3.0, -1.2, 0), Vector3(1.0, 0.7, 0.8), Color("#C98A90"), "bek")
	_kijkers(Vector3(1.0, 0.6, 1.2), "kraal", {"X": Color("#FFF6E0")})
	_terug()
