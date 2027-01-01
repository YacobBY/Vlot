# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS MET EEN BIL OP ZIJN NEUS (Los, verhaal 2): er stond bil op het bordje van zijn bril. Rond, roze en zacht, aan een touwtje om zijn oren. Hij ziet er niets door, en merkt er weinig van.
## Alle houdingen zijn die van das.gd. In `schud` (A en B) wiebelt de bil even (pfft), in `groet` tikt hij tegen zijn pet, in `voelt` voelt hij eraan. Waar de bil zit staat in de .json bij `anker` als `bril`.
const BIL := Color("#F5B3AC")
const BIL_D := Color("#D98A86")
const TOUW := Color("#E9DCC4")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"schudA": {"hx": 0, "hy": 1, "oor": "perk", "wip": 1}, "schudB": {"hx": 0, "hy": 0, "oor": "hang", "wip": -1, "oog": 1},
		"groetA": {"hx": 0, "hy": 0, "oor": "perk", "arm": [Vector3(1.6, 17.4, 9.2), Vector3(3.4, 2.4, -7.0)]}, "groetB": {"hx": 0, "hy": -1, "oor": "rust", "wip": 1, "arm": [Vector3(2.0, 16.2, 9.0), Vector3(3.4, 2.4, -7.0)]}}
	g["eigen"]["voeltA"] = {"hx": 0, "hy": 0, "oor": "vooruit", "arm": [Vector3(8.8, 11.6, 6.4), Vector3(3.4, 2.4, -7.0)]}
	g["eigen"]["voeltB"] = {"hx": 0, "hy": 0, "oor": "perk", "wip": 1, "arm": [Vector3(9.6, 12.6, 5.8), Vector3(3.4, 2.4, -7.0)]}
	g["ook"] = {"groet": "groetA", "schud": "schudA", "voelt": "voeltA"}
	return g

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		if not _punt.has("bril"): break
		var q := _naar(_punt["bril"], 1 if rot in [1, 2] else 0)
		uit.get_or_add("bril", []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	_wat_op_zijn_neus()

## Twee billen naast elkaar, recht naar de kijker gedraaid, met de spleet ertussen.
func _wat_op_zijn_neus() -> void:
	var t := _T
	var wip := float(p.get("wip", 0))
	var m := Vector3(8.2, 2.6 + wip * 0.4, 0.2)
	_T = t * _stelsel(m, 0.0, 0.42)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(0, wip * kant * 0.5, kant * 2.5), Vector3(2.9, 3.3, 2.9), BIL, "bil%d" % kant)
	_wijs("bril", Vector3(2.6, 0, 0))
	_wijs("spleet", Vector3(2.4, 0.2, 0))
	_T = t
	for kant: float in [-1.0, 1.0]: _staf(m + Vector3(-2.2, 1.0, kant * 4.4), Vector3(-0.4, 6.4, kant * 6.3), 0.5, 0.5, TOUW, "touw%d" % kant)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"s": BIL_D, "l": Color("#FDD9D2"), "b": Color("#EE9A98")}
	_erop(img, z, "spleet", ["s", "s", "s", "s", "s", "s"], K, o, spiegel, Vector2i(0, 1), true)
