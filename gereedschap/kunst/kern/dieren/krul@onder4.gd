# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul@onder.gd"
## KRUL EN DE POES ONDER DE PAN (Hup, verhaal 1, hoofdstukje 2): de poes schoof erbij. Nu kijken er vier ogen onder de rand uit, twee op steeltjes en twee groene; en haar staart paste er niet onder.
const VACHT := Color("#F0B070")           ## die van hup_poes
const VACHT_D := Color("#D98F4E")
const POOT := Color("#FFEBD0")

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	if not (s["ogen"] as Array).is_empty(): s["til"] = float(s["til"]) + 1.9
	return s

func _erbij(s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var weg: bool = (s["ogen"] as Array).is_empty() and not s["kop_"]
	# haar staart, aan de achterkant
	var zw := 1.0 if s["scheef"] > 0.0 else 0.0
	var st: Array = [Vector3(-9.0, 1.4, 5.0), Vector3(-13.6, 1.3, 7.4), Vector3(-16.0, 2.4 + zw, 10.0), Vector3(-15.0, 5.0 + zw * 2.0, 12.0)]
	if om: st = [Vector3(4.0, 1.4, -11.0), Vector3(7.4, 1.3, -14.6), Vector3(10.0, 2.4 + zw, -16.6), Vector3(11.0, 5.0 + zw * 2.0, -15.6)]      # daar zit nu de steel
	_staf(st[0], st[1], 1.35, 1.3, VACHT, "staart", 0.4)
	_staf(st[1], st[2], 1.3, 1.15, VACHT, "staart", 0.4)
	_staf(st[2], st[3], 1.15, 1.0, VACHT_D, "staart", 0.4)
	_wijs("poesoog", Vector3(0, -60, 0))
	_wijs("poesoog_ver", Vector3(0, -60, 0))
	if weg: return
	_bol(Vector3(5.8, 2.6, 8.6), Vector3(4.2, 3.0, 4.2), VACHT, "poes", 0.0)
	_bol(Vector3(8.8, 1.0, 9.4), Vector3(1.9, 1.1, 1.5), POOT, "poot1")
	_bol(Vector3(4.6, 1.0, 12.2), Vector3(1.5, 1.1, 1.9), POOT, "poot2")
	_wijs("poesoog_ver", Vector3(9.0, 3.3, 8.2))
	_wijs("poesoog", Vector3(6.0, 3.3, 11.4))
	_wijs("poesneus", Vector3(8.0, 2.0, 10.4))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"g": Color("#8ED08A"), "G": Color("#5DAA6C"), "X": Ogen.OOG, "w": Color.WHITE, "n": Color("#F0A0A8")}
	var oog: Array = {1: [".XX.", "X..X"], 3: ["X..X", ".XX."]}.get(int(p["oog"]), ["gXXg", "gXXw", "GXXG"])
	for n: String in ["poesoog", "poesoog_ver"]: _rij(img, z, n, oog, K, o, spiegel)
	if _punt.has("poesneus") and _punt["poesoog"].y > -20: _erop(img, z, "poesneus", ["nn"], K, o, spiegel)
