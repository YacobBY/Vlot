# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/koe.gd"
## KOE OP DE PAAL (Hup, verhaal 3, hoofdstukje 4 en 5): met vier poten op een plek waar er een past. Zet haar op de top van de paal (beeld/hup_spul3: paal_krom, daar staat ook waar die top is).
##   kraait (A, B)   ze steekt haar borst vooruit, en denkt dat ze een haan is
##   gaapt           midden in het lied: lang en laag
##   slaapt (A, B)   staand, met haar kop omlaag; haar staart hangt van de paal en zwaait als een klok. slaapt_oor: alleen een oor gaat omhoog
## Ankers: bek, rug, en kop (boven op haar kop: daar staat straks Haan).
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB", "kraaitA", "kraaitB", "gaapt", "slaaptA", "slaaptB", "slaapt_oor", "sip"]

func houdingen() -> Array: return HEEFT

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"]["gaapt"] = {"mond": 5, "oog": 3, "oor": "hang", "staart": "r"}
	g["eigen"]["slaapt_oor"] = {"oog": 3, "oor": "perk", "staart": "mid"}
	g["ook"] = {}
	return g

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	if naam.begins_with("slaapt"): q = q.merged({"lig": 0, "oog": 3, "mond": 0, "staart": "l" if naam == "slaaptA" else ("r" if naam == "slaaptB" else "mid"), "oor": "perk" if naam == "slaapt_oor" else "hang"}, true)
	return q

func _stand() -> Dictionary:
	var naam: String = p["naam"]
	var s := super()
	s["poot"] = {0: Vector3(-2.6, 0, -2.3), 1: Vector3(-2.2, 0, 2.3), 2: Vector3(2.6, 0, -2.1), 3: Vector3(2.8, 0, 2.3)}
	s["knie"] = {}
	s["heup"] = Vector3(-6.0, 14.8, 0)
	s["borst"] = Vector3(4.6, 15.2 if not naam.begins_with("kraait") else 17.4, 0)
	s["staart"] = [Vector3(-3.4, -1.0, 0.6), Vector3(-4.0, -9.4, {"l": -4.0, "r": 4.4}.get(p["staart"], 0.4))]
	if naam.begins_with("slaapt"):                          # haar staart hangt van de paal, en zwaait opzij als een klok
		s["staart"] = {"l": [Vector3(-4.6, 0.4, 1.0), Vector3(-9.6, -8.6, 2.6)], "r": [Vector3(-3.0, -0.6, 2.6), Vector3(-2.6, -10.6, 7.4)]}.get(p["staart"], [Vector3(-3.8, -0.2, 1.8), Vector3(-6.2, -10.2, 5.0)])
	if naam == "schrikA": for i: int in s["poot"]: s["poot"][i].y += 2.0
	if naam.begins_with("slaapt"):
		s["kop"] = Vector3(12.0, 17.4 if naam != "slaaptB" else 16.6, 0)
		s["knik"] = 0.34
		s["scheef"] = 0.06
		s["borst"].y = 14.4
	elif naam == "gaapt":
		s["kop"] = Vector3(9.4, 26.4, 0)
		s["knik"] = -0.40
	return s

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	_wijs("kop", Vector3(-0.6, 6.2, 0))

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	uit["kop"] = []
	for rot in 4:
		plaat(naam, rot)
		var q := _naar(_punt["kop"], 1 if rot in [1, 2] else 0)
		uit["kop"].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	return uit
