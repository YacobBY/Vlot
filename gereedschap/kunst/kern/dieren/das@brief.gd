# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS MET DE BRIEF VAN VOS (Los, zomer, hoofdstukje 17): hij heeft zijn bril niet op.
##   leest (A en B)   hij houdt hem voor zich, en draait hem om: zo of zo?
##   neus (A en B)    vlak voor zijn neus, om de zegel te bekijken. Je ziet de achterkant, met de zegel (Punt) en het adres
## In de andere houdingen heeft hij hem in zijn hand. Waar de zegel zit staat in de .json bij `anker` als `zegel`.
const PAPIER := Color("#FFF8E8")
const PAPIER_D := Color("#E6D8C6")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "leestA", "leestB", "neusA", "neusB"]

func gegevens() -> Dictionary:
	return super().merged({"plek": "dashal", "eigen": {"leestA": {"brief": 1, "oor": "vooruit", "hy": -1}, "leestB": {"brief": 2, "oor": "perk", "oog": 2}, "neusA": {"brief": 3, "oor": "vooruit"}, "neusB": {"brief": 3, "oor": "perk", "mond": 1}}, "ook": {"leest": "leestA", "neus": "neusA"}}, true)

func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	match int(q.get("brief", 0)):
		1, 2: return q.merged({"arm": [Vector3(8.6, 6.4, 5.4), Vector3(8.6, 6.4, -4.4)]})
		3: return q.merged({"arm": [Vector3(8.8, 10.2, 7.4), Vector3(10.4, 10.2, -3.4)]})
	return q.merged({"arm": [Vector3(5.4, 4.2, 9.8), Vector3(3.0, 1.8, -6.8)]})

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		var q := _naar(_punt["brief"], 1 if rot in [1, 2] else 0)
		uit.get_or_add("zegel", []).append([roundi(-q.x if rot >= 2 else q.x) + 6, roundi(q.y) - 2])
	return uit

func model() -> void:
	super()
	var k := int(p.get("brief", 0))
	var h: Vector3 = _punt["hand"]
	var m: Vector3 = h + Vector3(1.0, 0.4, 1.6) if k == 0 else (h as Vector3).lerp(_punt["hand_ver"], 0.5) + Vector3(1.4, 1.4 if k < 3 else 4.2, 1.0)
	var rechts := Vector3(1, 0, -1).normalized()
	var omhoog := Vector3(-1, 2, -1).normalized()
	_T = Transform3D(Basis(rechts, omhoog, Vector3(1, 1, 1).normalized()), m + Vector3(2.6, 2.6, 2.6)) * Transform3D(Basis(Vector3.BACK, -0.10 if k != 2 else 0.14), Vector3.ZERO)
	_doos(Vector3.ZERO, Vector3(5.2, 3.5, 0.4) if k > 0 else Vector3(3.9, 2.6, 0.4), PAPIER, "brief", 0.12)
	_T = Transform3D.IDENTITY
	_wijs("brief", m + Vector3(3.2, 3.2, 3.2))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"g": Color("#B3A8BE"), "r": Color("#DE6B60"), "b": Color("#6F9FD8"), "W": Color("#FFFFFF"), "k": Color("#C9BFC9"), "m": Color("#BFE3D0"), "s": Color("#8A6A58"), "f": Color("#F8E4CF"), "z": Color("#4A3B3F"), "o": Color("#DD7B4E")}
	var k := int(p.get("brief", 0))
	var rijen: Array = {0: ["ggggg...", "........", "ggggggg."], 1: ["..............", "ggggggggggg...", "..............", "gggggggggggggg", "..............", "ggggggg......."], 2: [".......ggggggg", "..............", "gggggggggggggg", "..............", "...ggggggggggg", ".............."],
		3: ["..........kWkWkW", "..........WmssmW", "gggggg....WssssW", "..........WszfzW", "gggggggg..WsffsW", "..........WoaooW", "..........kWkWkW"]}[k]
	rijen = rijen.map(func(r: String) -> String: return r.replace("a", "W"))
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, "brief", rijen, K, o, spiegel)
