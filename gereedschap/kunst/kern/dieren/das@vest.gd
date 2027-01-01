# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@bril.gd"
## DAS MET HET GROTE VEST IN ZIJN ARMEN (Los, winter, hoofdstukje 9 en 10): opgevouwen, en toch steekt het overal uit. `zwaait` (A en B): een mouw zwaait, want er zit nog een beetje vent in.
const WOL := Color("#D2564B")
const WOL_D := Color("#A93C40")
const KNOOP := Color("#F6E3BE")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "loopA", "loopM", "loopB", "zwaaitA", "zwaaitB"]

func gegevens() -> Dictionary: return super().merged({"plek": "dorpsplein", "eigen": {"zwaaitA": {"mouw": 1, "oor": "perk"}, "zwaaitB": {"mouw": 2, "oor": "perk"}}, "ook": {"zwaait": "zwaaitA"}}, true)
func houdingen() -> Array: return HEEFT
func houding(naam: String) -> Dictionary: return super(naam).merged({"arm": [Vector3(7.4, 1.0, 6.4), Vector3(7.4, 1.0, -6.4)]})

func model() -> void:
	super()
	var m: Vector3 = (_punt["hand"] as Vector3).lerp(_punt["hand_ver"], 0.5) + Vector3(1.0, 1.4, 0)
	_T = Transform3D(Basis.IDENTITY, m)
	_doos(Vector3(0, -1.2, 0), Vector3(3.2, 1.3, 6.4), WOL, "vest1", 1.0)
	_doos(Vector3(-0.2, 1.1, 0.1), Vector3(3.0, 1.2, 6.0), WOL, "vest2", 1.0)
	for i in range(-3, 4):
		_kleur(Vector3(0, -1.2, i * 2.0), Vector3(6, 3, 0.5), WOL.darkened(0.12), "vest1")
		_kleur(Vector3(0, 1.3, i * 2.0 + 0.9), Vector3(6, 3, 0.5), WOL.darkened(0.12), "vest2")
	_wijs("knoop_vest", Vector3(3.4, 1.4, 1.4))
	var k := int(p.get("mouw", 0))
	var a := Vector3(0.4, 0.2, 6.2)
	var e: Vector3 = [Vector3(0.6, -2.0, 9.0), Vector3(-0.6, 2.6, 10.6), Vector3(-0.2, 1.6, 11.0)][k]
	var h: Vector3 = [Vector3(0.6, -5.2, 10.0), Vector3(-3.0, 9.6, 13.4), Vector3(0.0, 8.0, 16.0)][k]
	_staf(a, e, 1.9, 1.8, WOL, "mouw", 0.4)
	_staf(e, h, 1.8, 1.6, WOL, "mouw", 0.4)
	_staf(h, h + (h - e).normalized() * 1.5, 1.75, 1.7, WOL_D, "boord")
	_staf(Vector3(0.6, -0.6, -6.2), Vector3(1.8, -6.0, -7.6), 1.8, 1.6, WOL, "mouw_ver", 0.4)
	_staf(Vector3(1.8, -6.4, -7.7), Vector3(2.0, -7.6, -7.9), 1.7, 1.7, WOL_D, "boord_ver")
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	_erop(img, z, "knoop_vest", [".kk.", "kddk", "kddk", ".kk."], {"k": KNOOP, "d": Color("#C79A6A")}, o, spiegel)
