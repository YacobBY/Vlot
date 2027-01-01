# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/kikvors.gd"
## Kikvors met een draaiorgel op zijn buik: een kastje met koperen pijpen aan een riem om zijn nek, en een slinger aan de zijkant. Met zijn ene hand houdt hij het vast, met zijn andere draait hij.
##   draait (A en B)    de slinger gaat rond, en er komen noten uit;  draait_praat (A en B)   hij zingt erbij
## Bij wijzen, zwaaien en juichen laat hij de slinger even los.
const KAST := Color("#4A958E")
const KAST_D := Color("#35726F")
const PANEEL := Color("#FBEFCB")
const KOPER := Color("#E5B04E")
const KOPER_D := Color("#B98240")
const BLOEM := Color("#D9665A")
const RIEM := Color("#7A4F3A")

var _naam := "rust"

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"zweltA": {"oog": 0}, "zweltB": {"oog": 4}, "draaitA": {"oog": 3}, "draaitB": {"oog": 3}, "draait_praatA": {"oog": 3, "mond": 3}, "draait_praatB": {"oog": 1}}
	return g

func _begin(naam: String) -> Dictionary:
	_naam = naam
	var s := super({"draaitA": "speeltA", "draaitB": "speeltB", "draait_praatA": "speeltA", "draait_praatB": "speeltB"}.get(naam, naam))
	if naam == "draait_praatA": s["bek"] = 1.9
	var h := _hoek()
	var slinger := [8.6, 10.2 - float(s["plof"]) * 0.4, 16.4, 14.6 + cos(h) * 3.8, 11.0 + sin(h) * 3.8, 13.0, 0.10, -0.15, -1.0]
	var draagt := [7.8, 7.6, 15.6, 13.2, 4.6, 8.8, 0.35, -0.1, -1.0]
	if achter: s["ver"] = draagt
	else: s["dicht"] = draagt
	if not naam in ["wijs", "wuifA", "wuifB", "juichA", "juichB"]: s["dicht" if achter else "ver"] = slinger
	return s

func _hoek() -> float: return {"draaitA": 0.9, "draaitB": 3.9, "draait_praatA": 2.4, "draait_praatB": 5.5, "loopA": 5.0, "loopB": 5.0, "loopM": 5.0}.get(_naam, 5.0)

func _erbij(t: Transform3D) -> void:
	var kant := -1.0 if not achter else 1.0                                                  # de slinger zit aan de kant waar hij zijn hand heeft
	var o := Vector3(14.0 + float(doet["dik"]) * 1.6, 8.6 - float(doet["plof"]) * 0.7, 0)
	_T = t
	for z: float in [-1.0, 1.0]: _staf(o + Vector3(-2.0, 3.6, z * 6.0), Vector3(5.4, 17.0 - float(doet["plof"]) * 0.9, z * 9.4), 0.8, 0.8, RIEM, "riem")
	_T = t * Transform3D(Basis(Vector3.BACK, 0.10), o)
	_doos(Vector3.ZERO, Vector3(2.7, 3.7, 6.8), KAST, "orgel", 0.5)
	_kleur(Vector3(3.0, 0.0, 0), Vector3(1.0, 2.9, 6.2), PANEEL, "orgel")
	for z: float in [-4.0, 0.0, 4.0]:                                                         # drie ronde rozetten; met losse blaadjes leek het een rij letters
		_kleur(Vector3(3.0, 0.0, z), Vector3(1.2, 1.55, 1.55), BLOEM, "orgel")
		_kleur(Vector3(3.0, 0.0, z), Vector3(1.4, 0.72, 0.72), KOPER, "orgel")
	_doos(Vector3(0.1, 3.9, 0), Vector3(3.1, 0.6, 7.3), KOPER_D, "lijst", 0.4)
	_doos(Vector3(0.1, -3.9, 0), Vector3(3.1, 0.6, 7.3), KOPER_D, "lijst2", 0.4)
	for i in 7:
		var hoog: float = [1.8, 2.8, 3.7, 4.3, 3.7, 2.8, 1.8][i]
		var z := -5.4 + i * 1.8
		_staf(Vector3(-0.4, 4.2, z), Vector3(-0.4, 4.6 + hoog, z), 0.84, 0.84, KOPER, "pijp%d" % i)
		_kleur(Vector3(0.4, 4.0 + hoog * 0.55, z), Vector3(0.9, 0.42, 0.5), KOPER_D.darkened(0.3), "pijp%d" % i)
	# de slinger
	var h := _hoek()
	var knop := Vector3(0.6 + cos(h) * 3.8, 2.0 + sin(h) * 3.8, kant * 9.2)
	_staf(Vector3(0.6, 2.0, kant * 6.6), Vector3(0.6, 2.0, kant * 9.2), 0.85, 0.85, KOPER, "as")
	_staf(Vector3(0.6, 2.0, kant * 9.2), knop, 0.85, 0.85, KOPER, "slinger")
	_staf(knop, knop + Vector3(0, 0, kant * 2.6), 0.95, 0.95, BLOEM, "knop")
