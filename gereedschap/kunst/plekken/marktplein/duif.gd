# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## Een stadsduif, in dezelfde gladde vormen als de meeuw van de gracht (plekken/gracht/meeuw.gd), wat kleiner en ronder. Voetpunt: tussen haar poten.
## Houdingen: rust  kijk  pik  vliegA (vleugels hoog)  vliegB (laag)
const GRIJS := Color("#AEB6CB")
const DONKER := Color("#7C84A0")
const HALS := Color("#7FA9A0")
const PAARS := Color("#A58FBF")
const SNAVEL := Color("#8A7A86")
const POOT := Color("#E58A82")

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func _paar(f: Callable) -> void:
	for s: float in [-1.0, 1.0]: f.call(s)

func vorm() -> void:
	C = {"l": GRIJS}
	var vliegt := doet.begins_with("vlieg")
	var pikt := doet == "pik"
	_lijf(0.22, 1.6 if vliegt else 0.0, -0.42 if pikt else 0.0)
	_paar(func(s: float):
		if vliegt: _staf(Vector3(-1.0, 2.8, s * 0.9), Vector3(-3.4, 2.0, s * 0.9), 0.38, 0.38, POOT, "poot")
		else:
			_staf(Vector3(0.0, 2.2, s * 1.0), Vector3(0.2, 0.4, s * 1.0), 0.42, 0.42, POOT, "poot")
			_bol(Vector3(0.7, 0.3, s * 1.1), Vector3(1.0, 0.4, 0.7), POOT, "poot"))
	_bol(Vector3(-0.5, 4.2, 0), Vector3(3.9, 2.5, 2.5), GRIJS, "kop", 1.4, Vector3(0, 0, 0.12))
	_blad(Vector3(-4.7, 3.7, 0), Vector3(-1, -0.10, 0), Vector3(0, 0, 1), Vector3(2.3, 1.3, 0.6), DONKER, "staart", 1.0)
	var nek := 0.6 if doet == "kijk" else 0.0
	_staf(Vector3(1.6, 4.9, 0), Vector3(2.5, 7.2 + nek, 0), 1.9, 1.5, HALS, "kop", 1.2)
	_kleur(Vector3(2.4, 5.6, 1.0), Vector3(1.5, 0.8, 1.6), PAARS, "kop")
	_deel(Vector3(2.7, 8.1 + nek, 0), {"pik": -0.5}.get(doet, 0.0), {"kijk": 0.7}.get(doet, -0.2), 0.0)
	_bol(Vector3.ZERO, Vector3(2.1, 2.0, 1.9), GRIJS, "kop", 0.8)
	_staf(Vector3(1.7, -0.2, 0), Vector3(3.6, -0.6, 0), 0.7, 0.45, SNAVEL, "snavel")
	_stip(Vector3(0.9, 0.5, 1.5), ["XX", "XX"])
	_terug()
	_paar(func(s: float):
		if vliegt:
			var hoog := doet == "vliegA"
			var uit := Vector3(-0.30, 0.95 if hoog else -0.30, s * (0.7 if hoog else 1.0)).normalized()
			var m := Vector3(-0.3, 5.4, s * 1.8) + uit * 3.6
			_blad(m, uit, Vector3(1, 0.1, 0), Vector3(4.2, 2.0, 0.6), GRIJS, "vleugel")
			_kleur(Vector3(-0.3, 5.4, s * 1.8) + uit * 7.4, Vector3(2.2, 2.2, 2.2), DONKER, "vleugel")
		else:
			_bol(Vector3(-1.2, 4.6, s * 2.1), Vector3(3.3, 1.7, 0.8), Color("#9EA7BF"), "vleugel", 0.8, Vector3(0, s * 0.10, 0.10))
			_kleur(Vector3(-2.3, 4.3, s * 2.6), Vector3(0.5, 1.6, 1.0), DONKER, "vleugel")
			_kleur(Vector3(-0.9, 4.2, s * 2.7), Vector3(0.4, 1.4, 1.0), DONKER, "vleugel"))
