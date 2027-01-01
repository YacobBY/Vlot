# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/zeehond.gd"
## Zeehond met een mand brood in zijn vinnen, om zes uur 's ochtends op de kade: dat stond in de krant (Bron, verhaal 3). Alle houdingen van zeehond.gd met een volle mand.
##   bol5 tot bol0   zoveel bollen nog, als de meeuwen er steeds een pakken
const RIET := Color("#C99F68")
const RIET_D := Color("#A67B4F")
const BROOD := Color("#DDA05A")
const DOEK := Color("#F3ECDC")

func gegevens() -> Dictionary:
	var g := super()
	var eigen: Dictionary = (g["eigen"] as Dictionary).duplicate()
	for n in 6: eigen["bol%d" % n] = {"oog": -1} if n == 0 else {}
	g["eigen"] = eigen
	return g

func houding(naam: String) -> Dictionary:
	var h := super(naam)
	var vin: Array = (h["vin"] as Array).duplicate()
	for i in 2: if vin[i] in ["staat", "slap", "voor", "achter", "borst", "klapA", "klapB"] or i == 0: vin[i] = "mand"
	h["vin"] = vin
	h["bollen"] = int(naam.right(1)) if naam.begins_with("bol") else 5
	return h

func _vinnen(om: Vector3) -> void:
	var vin: Array = s["vin"]
	var gewoon: Array = vin.map(func(v: String) -> String: return "borst" if v == "mand" else v)
	s = s.merged({"vin": gewoon}, true)
	super(om)
	s = s.merged({"vin": vin}, true)
	var t := _T
	_T = t * Transform3D(Basis.IDENTITY, om + Vector3(11.4, 7.4, 0))
	_bus(Vector3.ZERO, 2.3, 4.4, 5.9, RIET, "mand", 0.7)
	for i in 3: _kleur(Vector3(0, -1.5 + i * 1.5, 0), Vector3(20, 0.34, 20), RIET_D, "mand")
	_bus(Vector3(0, 2.5, 0), 0.6, 6.3, 6.3, RIET_D, "rand", 0.5)
	_bus(Vector3(0, 2.9, 0), 0.5, 5.4, 5.2, DOEK, "doek", 0.4)
	for i in int(s["bollen"]):
		var q: Vector3 = [Vector3(-2.6, 4.2, 2.2), Vector3(2.4, 4.2, 2.6), Vector3(2.6, 4.2, -2.4), Vector3(-2.4, 4.2, -2.6), Vector3(0.2, 6.6, 0.2)][i]
		_bol(q, Vector3(2.7, 2.1, 2.7), BROOD if i % 2 == 0 else BROOD.lightened(0.08), "bol%d" % i)
		_kleur(q + Vector3(0, 2.0, 0), Vector3(1.6, 0.5, 0.45), Color("#F3CB92"), "bol%d" % i)
	for z: float in [-1.0, 1.0]: _bol(Vector3(-0.4, 1.0, z * 6.0), Vector3(2.6, 1.3, 1.5), C["t"], "greep%d" % int(z))
	_T = t
