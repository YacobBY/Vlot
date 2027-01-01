# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul.gd"
## KRUL IN ZIJN PAN (Hup, verhaal 1, hoofdstukje 3): kreeg hij de laatste tik van het aftelversje, dan glijdt hij over de rand, en de pan drijft. "Ik heb een... eigen boot."
## Hij staat in het water tot de rand van (0, 0), met kringen eromheen. Het spel laat hem deinen; dobber (A, B) = hij helt een beetje.
const PAN := Color("#A3B2C1")
const PAN_D := Color("#76879E")
const PAN_L := Color("#E6EDF2")
const STEEL := Color("#5A4A4E")
const WATER := Color("#CFEBF6")
const R := 11.4
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "slaaptA", "slaaptB", "dobberA", "dobberB"]

func houdingen() -> Array: return HEEFT

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"dobberA": {"oog": 0}, "dobberB": {"oog": 0}}
	g["ook"] = {}
	return g

func _begin(naam: String) -> Dictionary:
	match naam:
		"loopA", "loopM", "loopB", "dobberA", "dobberB": return super("rust").merged({"hel": {"loopA": 0.07, "loopB": -0.07, "dobberA": 0.05, "dobberB": -0.05}.get(naam, 0.0)}, true)
		"slaaptA", "slaaptB": return super(naam).merged({"kop": [6.2, 6.4]}, true)
	return super(naam)

func model() -> void:
	super()
	var til := Transform3D(Basis(Vector3.BACK, float(doet.get("hel", 0.0))), Vector3(-0.6, 2.2, 0))
	Zet.om(self, til)
	_huis = _huis * til.affine_inverse()                         # de spiraal gaat mee
	_T = til
	var m := Vector3(-1.8, 0, 0)
	_bus(m + Vector3(0, 0.9, 0), 3.9, R * 0.95, R, PAN, "pan", 0.7)
	_bus(m + Vector3(0, 4.9, 0), 0.55, R + 0.7, R + 0.7, PAN_L, "panrand", 0.4)
	_kleur(m + Vector3(0, 5.5, 0), Vector3(R - 0.4, 0.5, R - 0.4), PAN_D, "panrand")
	var w := (Vector3(0.45, 0.10, -1.0) if not achter else Vector3(-0.8, 0.10, -0.8)).normalized()
	var s := m + Vector3(0, 3.0, 0)
	_staf(s + w * (R - 0.4), s + w * (R + 1.8), 1.0, 0.9, PAN_D, "hals")
	_staf(s + w * (R + 1.6), s + w * (R + 9.0), 1.1, 1.5, STEEL, "pansteel")
	_ruim.append(s + w * (R + 12.0))
	_T = Transform3D.IDENTITY
	for i in 26:                                                 # kringen op het water
		if i % 6 == 5: continue
		var a := TAU * i / 26.0
		var b := TAU * (i + 1) / 26.0
		_staf(Vector3(cos(a) * 14.0 - 2.4, 0.0, sin(a) * 14.0), Vector3(cos(b) * 14.0 - 2.4, 0.0, sin(b) * 14.0), 0.42, 0.42, WATER, "water")
	_ruim.append_array([Vector3(13, 0, -14), Vector3(13, 0, 14), Vector3(-18, 0, 14), Vector3(-18, 0, -14)])
