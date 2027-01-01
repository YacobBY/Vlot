# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS MET EEN LAMP (Los, zomer): hij doet de deur open, en het is bijna morgen. De lamp hangt aan zijn hand; waar het licht zit staat in de .json bij `anker` als `licht`.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "wijs", "loopA", "loopM", "loopB", "schrikA", "schrikB"]
const KOPER := Color("#D98F55")
const LICHT := Color("#FFE9A0")

func gegevens() -> Dictionary: return super().merged({"plek": "dashal", "eigen": {}}, true)
func houdingen() -> Array: return HEEFT

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	return q if q.get("poot", 0) or naam.begins_with("schrik") else q.merged({"arm": [Vector3(5.6, 8.6, 11.4), Vector3(3.0, 1.8, -6.8)]})

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		var q := _naar(_punt["licht"], 1 if rot in [1, 2] else 0)
		uit.get_or_add("licht", []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func model() -> void:
	super()
	_T = Transform3D(Basis.IDENTITY, _punt["hand"] + Vector3(0.6, 0, 0.8))
	_staf(Vector3(0, 0.4, 0), Vector3(0, -2.2, 0), 0.4, 0.4, KOPER, "haak")
	_bus(Vector3(0, -2.8, 0), 0.7, 2.4, 0.9, KOPER, "kap", 0.3)
	_bus(Vector3(0, -5.2, 0), 1.9, 1.9, 1.9, LICHT, "glas", 0.5)
	_bol(Vector3(0, -5.2, 0), Vector3(1.0, 1.4, 1.0), Color("#FFF8DC"), "glas")
	_bus(Vector3(0, -7.5, 0), 0.6, 2.4, 2.2, KOPER, "voet", 0.3)
	_wijs("licht", Vector3(0, -5.2, 0))
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	_erop(img, z, "licht", [".w.", "www", "www", ".w."], {"w": Color("#FFFBEA")}, o, spiegel, Vector2i.ZERO, true)
