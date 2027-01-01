# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/goudvis.gd"
## Oor in een emmer: zo brengt Luiaard hem terug naar het plein. Van zink, tot de rand vol, en net breed genoeg. Het voetpunt is de bodem van de emmer. De emmer komt van zeester.gd. Geen portret: dat is goudvis.
##   kiept (A en B)     de emmer staat al scheef, en hij kijkt over de rand; ook kiept_knipper
const ZINK := Color("#AAB6C4")
const ZINK_D := Color("#7F8DA0")
const ZINK_L := Color("#D3DCE5")
const SCHEEF := {"kieptA": 0.42, "kieptB": 0.50, "kiept_knipper": 0.42, "loopA": 0.08, "loopB": -0.08, "schrikA": -0.06, "juichA": 0.05, "juichB": -0.05}

func _init(pak_ := "") -> void:
	super(pak_)
	emmer = true

func gegevens() -> Dictionary:
	var g := super()
	g["loop"] = [0.7, 0.20, 2.0]
	(g["eigen"] as Dictionary).merge({"kieptA": {"oog": 0}, "kieptB": {"oog": 4, "mond": 4}, "kiept_knipper": {"oog": 3}})
	(g["ook"] as Dictionary).merge({"kiept": "kieptA"})
	g["alleen_voor"] = (g["alleen_voor"] as Array) + ["kieptA", "kieptB", "kiept_knipper"]
	return g

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	if naam.begins_with("kiept"): s.merge({"op": 0.6, "knik": 0.10, "scheef": 0.0, "dicht": [0.2, 0.3, 1.0]}, true)
	if naam == "juichA": s["op"] = 6.0
	if naam.begins_with("loop"): s.merge({"op": 0.0, "knik": 0.0}, true)
	s["emmer"] = SCHEEF.get(naam, 0.0)
	return s

func model() -> void:
	super()
	var t := Transform3D(Basis(Vector3(0, 0, 1), -float(doet["emmer"])), Vector3(5.0, 0, 0)) * Transform3D(Basis.IDENTITY, Vector3(-5.0, 0, 0))
	if float(doet["emmer"]) > 0.2:                                      # alles wat erin zit kiept mee
		for v: Dictionary in _vorm: _mee(v, t)
		for v: Array in _vlek: v[0] = (v[0] as Transform3D) * t.affine_inverse()
		for n: String in _punt: _punt[n] = t * (_punt[n] as Vector3)
	_T = t
	_bus(Vector3(0, 5.3, 0), 5.2, 5.0, 7.0, ZINK, "emmer", 0.35)
	_kleur(Vector3(0, 10.6, 0), Vector3(6.1, 0.9, 6.1), WATER, "emmer")
	for y: float in [3.0, 7.6]:
		_kleur(Vector3(0, y, 0), Vector3(12, 0.34, 12), ZINK_D, "emmer")
		_kleur(Vector3(0, y + 0.6, 0), Vector3(12, 0.22, 12), ZINK_L, "emmer")
	for i in 20:
		var a := TAU * i / 20.0
		var b := TAU * (i + 1) / 20.0
		_staf(Vector3(cos(a) * 7.0, 10.4, sin(a) * 7.0), Vector3(cos(b) * 7.0, 10.4, sin(b) * 7.0), 0.62, 0.62, ZINK_L, "emmerrand")
	_T = Transform3D.IDENTITY

func _mee(v: Dictionary, t: Transform3D) -> void:
	for k: String in ["a", "b", "m"]: if v.has(k): v[k] = t * (v[k] as Vector3)
	for k: String in ["inv", "bus", "doos"]: if v.has(k): v[k] = (v[k] as Transform3D) * t.affine_inverse()
