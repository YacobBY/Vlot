# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/haas.gd"
## HAAS IN HET WATER (Hup, verhaal 1, hoofdstukje 3): kreeg hij de laatste tik van het aftelversje, dan staat hij tot zijn buik in het meer en trekt hij de boot aan zijn sjaal. (0, 0) = het water.
##   trekt (A, B)   voorover, met twee poten aan de sjaal over zijn schouder. Anker `sjaal`: waar die ophoudt; span van daar een rode lijn (#E05A4A) naar de punt van de boot
const Zet := preload("res://kern/dieren/_zet.gd")
const WATER := Color("#CFEBF6")
const DIEP := 10.6
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "juichA", "juichB", "ratelA", "ratelB", "trektA", "trektB"]

func houdingen() -> Array: return HEEFT

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"]["trektA"] = {"oog": 3, "mond": 2}
	g["eigen"]["trektB"] = {"oog": 0, "mond": 1}
	return g

func _begin(naam: String) -> Dictionary:
	if naam.begins_with("trekt"):
		var a := naam == "trektA"
		return super("loopA" if a else "loopB").merged({"schuin": 0.62 if a else 0.46, "knik": -0.30, "ver": [-1.6, -1.2, 1.6, 2.2, 1.6, -0.6], "dicht": [-1.6, -1.2, 1.8, 2.0, 1.4, -0.4], "trekt": 1}, true)
	return super(naam)

func model() -> void:
	super()
	Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(0, -DIEP, 0)))
	_T = Transform3D.IDENTITY
	for r: float in [7.4, 10.6]:
		for i in 22:
			if (i + int(r)) % 6 == 5: continue
			var a := TAU * i / 22.0
			var b := TAU * (i + 1) / 22.0
			_staf(Vector3(cos(a) * r, 0.0, sin(a) * r), Vector3(cos(b) * r, 0.0, sin(b) * r), 0.40, 0.40, WATER, "water")
	_wijs("sjaal", (_punt["rug"] as Vector3) + Vector3(-3.0, 1.0, 1.4))
	_ruim.append_array([Vector3(11, 0, -11), Vector3(11, 0, 11), Vector3(-11, 0, 11), Vector3(-11, 0, -11)])

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	uit["sjaal"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt["sjaal"], 1 if achter else 0)
		uit["sjaal"].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
