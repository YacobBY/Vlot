# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@vest.gd"
## DAS MET DE PAN VOL INKT (Los, zomer, hoofdstukje 20): de rode pan uit zijn eigen huis, met de pen erin. Hij loopt voorzichtig.
const ROOD := Color("#D9665C")
const WIT := Color("#FBF7EF")
const INKT := Color("#3E63B4")
const PENB := Color("#4F78C4")
const GOUD_P := Color("#F2C04E")

func gegevens() -> Dictionary: return super().merged({"plek": "lentewei", "eigen": {}, "ook": {}}, true)
func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB"]

func model() -> void:
	super()
	_vorm = _vorm.filter(func(w: Dictionary) -> bool: return not str(w["g"]) in ["vest1", "vest2", "mouw", "boord", "mouw_ver", "boord_ver"])
	_punt.erase("knoop_vest")
	var m: Vector3 = (_punt["hand"] as Vector3).lerp(_punt["hand_ver"], 0.5) + Vector3(1.8, -0.6, 0)
	_T = Transform3D(Basis.IDENTITY, m)
	_bus(Vector3(0, 0.0, 0), 2.6, 4.6, 5.2, ROOD, "pan", 0.7)
	_bus(Vector3(0, 2.9, 0), 0.6, 5.7, 5.7, WIT, "panrand", 0.4)
	_bus(Vector3(0, 3.35, 0), 0.25, 4.5, 4.5, INKT, "inkt", 0.1)
	_kleur(Vector3(0, 1.3, 0), Vector3(7, 0.4, 7), WIT, "pan")
	_staf(Vector3(1.4, 3.2, 1.8), Vector3(1.0, 8.6, 7.4), 0.95, 1.05, PENB, "pen")
	_staf(Vector3(1.0, 9.0, 7.8), Vector3(0.9, 9.7, 8.5), 0.9, 0.5, GOUD_P, "pendop")
	_staf(Vector3(1.2, 5.6, 4.3), Vector3(1.2, 5.9, 4.6), 1.15, 1.15, GOUD_P, "penring")
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_punt["knoop_vest"] = Vector3(0, -80, 0)
	super(img, z, o, spiegel)
