# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@kaal.gd"
## DAS MET EEN KAMER AAN EEN STEEL (Los, zomer): hij wil er een spijker mee inslaan. Zo groot als een schoenendoos, met een raampje, gordijnen, en een lampje dat brandt. `slaat` (A en B): omhoog, en bonk: dan is het licht even uit. `muur` (A en B): hetzelfde, omhoog tegen de muur (van achteren bekijken: richting 1 of 2).
## anker.slag = waar hij raakt (in B: de kop van de spijker).
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "blijA", "blijB", "slaatA", "slaatB", "muurA", "muurB", "schrikA", "schrikB"]
const STAND := [Vector3(-0.42, 1.0, 0.70), Vector3(-0.50, 1.0, 0.50), Vector3(0.95, 0.42, 0.10), Vector3(-0.10, 1.0, 0.60), Vector3(0.30, 1.0, 0.05)]      ## hoe de steel staat: gewoon, slaatA, slaatB, muurA, muurB
const STEEL := Color("#B9794F")
const BEHANG := Color("#F3DFB6")
const BEHANG_S := Color("#EBB9A8")
const PLINT := Color("#B9794F")
const HOUTVLOER := Color("#C98F5F")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"slaatA": {"hx": 0, "hy": 1, "oor": "perk", "streek": 1, "arm": [Vector3(1.6, 14.0, 10.4), Vector3(3.4, 2.4, -7.0)]}, "slaatB": {"hx": 0, "hy": -1, "oor": "hang", "oog": 1, "streek": 2, "arm": [Vector3(6.4, 8.6, 9.6), Vector3(3.4, 2.4, -7.0)]}}
	g["eigen"]["muurA"] = {"hx": 0, "hy": 1, "oor": "perk", "streek": 3, "arm": [Vector3(4.0, 13.0, 12.5), Vector3(3.4, 2.4, -7.0)]}
	g["eigen"]["muurB"] = {"hx": 0, "hy": 1, "oor": "hang", "oog": 1, "streek": 4, "arm": [Vector3(5.4, 16.2, 7.4), Vector3(3.4, 2.4, -7.0)]}
	g["ook"] = {"slaat": "slaatA", "muur": "muurA"}
	return g

func houdingen() -> Array: return HEEFT

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		var q := _naar(_punt["slag"], 1 if rot in [1, 2] else 0)
		uit.get_or_add("slag", []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func model() -> void:
	super()
	if p["lig"]: return
	_vast(_punt["hand"], (STAND[int(p.get("streek", 0))] as Vector3).normalized())

func _vast(h: Vector3, w: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(h - w * 3.0, h + w * 5.4, 0.8, 0.8, STEEL, "steel")
	var m := h + w * 9.0
	# de kamer staat recht op de steel: y langs de steel, x naar voren
	var op := w
	var opzij := Vector3(1, 0, 0) if absf(w.x) < 0.8 else Vector3(0, -1, 0)
	opzij = (opzij - op * op.dot(opzij)).normalized()
	_T = Transform3D(Basis(opzij, op, opzij.cross(op)), m)
	_doos(Vector3.ZERO, Vector3(4.3, 3.3, 3.5), BEHANG, "kamer", 0.35)
	for i in range(-2, 3): _kleur(Vector3(i * 1.9, 0, 0), Vector3(0.42, 9, 9), BEHANG_S, "kamer")
	for i in range(-1, 2): _kleur(Vector3(0, 0, i * 2.2), Vector3(4.9, 9, 0.42), BEHANG_S, "kamer")
	_doos(Vector3(0, -3.3, 0), Vector3(4.7, 0.6, 3.9), PLINT, "vloer", 0.3)
	_doos(Vector3(0, 3.25, 0), Vector3(3.7, 0.45, 2.9), HOUTVLOER, "binnen", 0.1)          # van boven kijk je erin: er zit geen dak op
	_wijs("raam", Vector3(0.0, 0.0, 3.6))
	_wijs("raam2", Vector3(4.4, 0.0, 0.0))
	_wijs("erin", Vector3(0.0, 3.8, 0.0))
	_wijs("slag", Vector3(0, 3.8, 0) if int(p.get("streek", 0)) == 2 else Vector3(4.6, 0, 0))
	_T = Transform3D.IDENTITY
	_ruim.append(m + w * 7.0)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if not _punt.has("raam"): return
	var uit: bool = int(p.get("streek", 0)) in [2, 4]
	var K := {"k": Color("#8A5A48"), "g": Color("#FFE48C") if not uit else Color("#6A6480"), "G": Color("#FFF6CF") if not uit else Color("#7C7692"), "r": Color("#DE6560"), "R": Color("#B94D4E")}
	_erop(img, z, "raam", ["kkkkkkkk", "krrGgrRk", "krggggRk", "krgGggRk", "kggggggk", "kkkkkkkk"], K, o, spiegel, Vector2i.ZERO)
	var B := {"r": Color("#DE6560"), "w": Color("#FFFBF0"), "h": Color("#8A5A48"), "l": Color("#FFE48C") if not uit else Color("#8C86A0"), "L": Color("#FFFBE0") if not uit else Color("#A8A2BA"), "s": Color("#7FAFCB")}
	_erop(img, z, "erin", ["..lL......", ".lLLl.hwwr", "..hh..hwrr", "..h...hrrr", "....ss..h.", "....ss...."], B, o, spiegel, Vector2i.ZERO)
	_erop(img, z, "raam2", ["kkkkk", "krgRk", "kgggk", "kgggk", "kkkkk"], K, o, spiegel, Vector2i.ZERO)
