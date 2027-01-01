# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/specht.gd"
## Specht met een blad papier (Klopt, hoofdstukje 2): hij loopt ermee, steekt het uit, en tikt er twee keer op met zijn snavel. Op het blad staan streepjes: wat erop staat zet het spel groot in beeld.
##   geeft (A en B)   hij steekt het blad naar voren: dit is het, kijk maar
##   tikt (A en B)    A snavel omhoog, B snavel op het papier
## Waar het blad is staat als `anker` in specht@blad.json ("blad").
const PAPIER := Color("#FFF9EA")
const INKT := Color("#8E8AA0")

func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "loopA", "loopM", "loopB", "geeftA", "geeftB", "tiktA", "tiktB"]

func gegevens() -> Dictionary:
	return super().merged({"eigen": {"geeftA": {}, "geeftB": {"mond": 1}, "tiktA": {"oog": -1}, "tiktB": {"oog": 3}}, "ook": {"geeft": "geeftA", "tikt": "tiktA"}}, true)

const VAST := {"ver": [0.95, 0.10, 0.50], "ding": "blad"}
const MET := {
	"praatA": {"ver": [0.95, 0.24, 0.55]}, "praatB": {"ver": [0.95, 0.02, 0.55]}, "sip": {"ver": [0.80, -0.50, 0.40]},
	"loopA": {"ver": [0.95, 0.16, 0.50]}, "loopB": {"ver": [0.95, 0.04, 0.50]},
	"geeftA": {"helt": 0.14, "kop": [0.2, 0.2, 0.0], "ver": [1.0, 0.16, 0.16], "kuif": 1.2}, "geeftB": {"helt": 0.20, "kop": [0.2, 0.4, 0.0], "knik": -0.08, "ver": [1.0, 0.26, 0.10], "kuif": 1.5},
	"tiktA": {"ding": "blad_plat", "kop": [-0.4, 0.8, 0.0], "knik": -0.04, "draai": -0.10, "ver": [0.95, -0.30, 0.34], "kuif": 1.5},
	"tiktB": {"ding": "blad_plat", "helt": 0.18, "kop": [1.0, -1.6, 0.0], "knik": 0.74, "draai": -0.14, "ver": [0.95, -0.30, 0.34], "kuif": 0.7},
}

func _begin(naam: String) -> Dictionary: return STIL.merged(super.doe().get(naam, {}), true).merged(VAST, true).merged(MET.get(naam, {}), true)

func _dingen(t: Transform3D, _kop_: Transform3D) -> void:
	var plat: bool = s["ding"] == "blad_plat"
	_T = Transform3D.IDENTITY
	var hand: Vector3 = _punt["hand-1"]
	var opzij := (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1)).normalized()
	var kijk := (Vector3(0.9, 0.35, 0.9) if not achter else Vector3(-0.9, 0.35, 0.9)).normalized()
	var m := hand + Vector3(0.6, 2.4, 0.0)
	if plat:
		opzij = Vector3(0.35, 0, -1).normalized()
		kijk = Vector3(-0.10, 0.95, 0.62).normalized()
		m = Vector3(11.6, 13.0, 0.0)
	var op := kijk.cross(opzij).normalized()
	if op.y < 0.0 and not plat: op = -op
	_T = Transform3D(Basis(opzij, op, opzij.cross(op)), m)
	_doos(Vector3.ZERO, Vector3(3.0, 3.9, 0.28), PAPIER, "blad", 0.15)
	for i in 5:
		_wijs("regel%d" % i, Vector3(-0.2, 2.5 - i * 1.25, 0.3))
		if plat: _kleur(Vector3(-0.2 - (0.5 if i % 2 else 0.0), 2.7 - i * 1.35, 0.3), Vector3(2.2 - (0.5 if i % 2 else 0.0), 0.26, 0.5), INKT, "blad")
	_T = Transform3D.IDENTITY
	_wijs("blad", m)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if s["ding"] == "blad_plat": return
	for i in 5: _erop(img, z, "regel%d" % i, [["rrrrrrrr"], ["rrrrrr.."], ["rrrrrrrr"], ["rrrrrrr."], ["rrrr...."]][i], {"r": INKT}, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	uit["blad"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt["blad"], 1 if achter else 0)
		uit["blad"].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
