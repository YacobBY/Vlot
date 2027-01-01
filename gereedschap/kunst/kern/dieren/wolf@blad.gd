# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/wolf.gd"
## Wolf met een blad papier (Klopt, hoofdstukje 2): in de ene hand het blad, in de andere zijn breiwerk. Op het blad staan streepjes: wat erop staat zet het spel groot in beeld.
##   geeft (A en B)   hij steekt het blad uit, heel voorzichtig
## Waar het blad is staat als `anker` in wolf@blad.json ("blad").
const PAPIER := Color("#FFF9EA")
const INKT := Color("#8E8AA0")

func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "loopA", "loopM", "loopB", "geeftA", "geeftB"]

func gegevens() -> Dictionary: return super().merged({"eigen": {"geeftA": {}, "geeftB": {"mond": 1}}, "ook": {"geeft": "geeftA"}}, true)

const VAST := {"brei": "een", "dicht": [1.0, -4.6, 2.2, 5.6, -4.0, 0.2], "ver": [3.0, -3.0, 2.0, 8.2, -0.6, 2.4], "blad": "ja"}
const MET := {
	"praatA": {"ver": [3.0, -2.6, 2.0, 8.2, 0.4, 2.6]}, "praatB": {"ver": [3.0, -3.2, 2.0, 8.0, -1.2, 2.4]}, "sip": {"ver": [1.6, -4.8, 1.6, 5.4, -6.6, 2.2], "dicht": [0.6, -5.2, 1.4, 2.0, -9.4, 1.0]},
	"blijA": {"ver": [2.4, -0.4, 3.0, 6.4, 3.0, 3.8]}, "blijB": {"ver": [2.4, 0.2, 3.0, 6.0, 4.0, 4.0]},
	"geeftA": {"schuin": 0.18, "kop": [0.2, 0.0], "knik": 0.14, "ver": [4.6, -2.4, 1.2, 11.0, -0.6, 0.8]}, "geeftB": {"schuin": 0.22, "kop": [0.2, 0.3], "knik": 0.06, "scheef": 0.10, "ver": [4.8, -2.0, 1.2, 11.6, 0.4, 0.8]},
}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true).merged(VAST, true).merged(MET.get(naam, {}), true)

func _erbij(ver: Vector3, _dicht: Vector3, _s: Dictionary) -> void:
	var opzij := (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1)).normalized()
	var kijk := (Vector3(0.9, 0.35, 0.9) if not achter else Vector3(-0.9, 0.35, 0.9)).normalized()
	var op := kijk.cross(opzij).normalized()
	if op.y < 0.0: op = -op
	var m := ver + Vector3(0.9, 3.6, -0.6)
	_T = Transform3D(Basis(opzij, op, opzij.cross(op)), m)
	_doos(Vector3.ZERO, Vector3(3.1, 4.1, 0.28), PAPIER, "blad", 0.15)
	for i in 5: _wijs("regel%d" % i, Vector3(-0.2, 2.7 - i * 1.25, 0.3))
	_T = Transform3D.IDENTITY
	_wijs("blad", m)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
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
