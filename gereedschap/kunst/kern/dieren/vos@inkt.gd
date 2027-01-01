# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/vos@hoed.gd"
## VOS MET EEN BLAUWE SNUIT (Los, winter): hij dronk de soep door de pen. Hoed op. `drinkt` (A en B): de pen als een rietje in zijn bek, met de punt in de soep voor zijn poten.
const INKT := Color("#4F78C4")
const INKT_L := Color("#7E9EDC")
const GOUD_P := Color("#F2C04E")
const GRIP := Color("#5E586E")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "zit", "schrikA", "schrikB", "loopA", "loopM", "loopB", "drinktA", "drinktB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"drinktA": {}, "drinktB": {}}
	g["ook"] = {"drinkt": "drinktA"}
	return g

func houdingen() -> Array: return HEEFT
func _drinkt() -> bool: return p.get("drinkt", 0) > 0

func houding(naam: String) -> Dictionary:
	if not naam.begins_with("drinkt"): return super(naam)
	var a := naam == "drinktA"
	return super("rust").merged({"drinkt": 1 if a else 2, "hy": -3 if a else -2, "hx": 1, "oog": 0 if a else 1, "oor": "vooruit" if a else "perk", "staart": "l" if a else "r"}, true)

func _snuit_kleur() -> void:
	_kleur(Vector3(9.0, -1.6, 0), Vector3(3.6, 3.4, 4.0), INKT, "kop")
	_kleur(Vector3(6.4, -2.6, 2.6), Vector3(2.0, 1.4, 1.6), INKT_L, "kop")

func _hoofd(t: Transform3D) -> void:
	super(t)
	_T = t
	if not _drinkt(): _snuit_kleur()
	else: _rietje(t * Vector3(9.4, -2.2, 0.4))

func _rietje(bek: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var eind := Vector3(bek.x + 5.0, 0.4, 5.4)
	var op := func(u: float) -> Vector3: return eind.lerp(bek, u)
	_staf(op.call(0.0), op.call(0.16), 0.2, 0.9, GOUD_P, "pen_punt")
	_staf(op.call(0.18), op.call(0.32), 1.0, 1.1, GRIP, "pen_grip")
	_staf(op.call(0.36), op.call(0.96), 1.35, 1.2, INKT, "pen")
	_staf(op.call(0.60), op.call(0.63), 1.5, 1.5, GOUD_P, "pen_ring")
	_ruim.append(eind + Vector3(2, -1, 2))
