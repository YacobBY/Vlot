# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/beest.gd"
## Het beest met het vest van de waslijn aan (Los, winter, aan het eind): rood, gebreid en veel te klein. De mouwen houden halverwege op, overal puilt haar uit, en de ene knoop staat op knappen.
## Nu hoeft hij zich niet meer achter zijn staart te verstoppen: die staat trots omhoog, met de strik erin. Alleen als hij schrikt of slaapt pakt hij hem weer. Houdingen: die van beest.gd.
const ROOD := Color("#CB4B42")
const ROOD_L := Color("#DC6557")
const BOORD := Color("#A83A3A")
const KNOOP := Color("#FFE7A8")

func _init() -> void:
	super()
	kransen = [[21, 0.0, 0.56, 1.0, 4.4, 1.2], [13, 0.0, 0.06, 0.50, 4.9, 3.4]]      # zijn middelste haar zit onder het vest

func _stand() -> Dictionary:
	var s := super()
	var naam: String = p["naam"]
	if naam in ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "zit", "wuifA", "wuifB"]:
		s["staart"] = _zwiep(0.0)
		s["strik"] = 0.72
		var zit := naam == "zit"
		s["hand"] = [Vector3(28.4, 7.6 if not zit else 10.4, -11.0), Vector3(28.4, 7.4 if not zit else 10.2, 11.0)] if not naam.begins_with("wuif") else [s["hand"][0], Vector3(28.4, 7.4, 11.0)]
		if naam == "sip": s["staart"] = [Vector3(-12, 6, -20), Vector3(6, 3.4, -31), Vector3(22, 3.4, -28), Vector3(32, 3.4, -17), Vector3(35, 3.4, -4.0), Vector3(33.5, 3.4, 8)]      # dan ligt hij slap voor zijn voeten
	return s

func _armkleur(_i: int) -> Color: return ROOD

func _kleed() -> void:
	# een band van rechte banen om hem heen; voor blijft hij open
	for i in 24:
		var a := wrapf(TAU * (i + 0.5) / 24.0, -PI, PI)
		if not p["achter"] and absf(a) < 0.60 + (float(S["draai"]) * 1.3 if a < 0.0 else 0.0): continue
		_baan(a, 0.36, 0.72, 3.3, ROOD if i % 2 == 0 else ROOD_L)
	if p["achter"]: return
	_T = _L
	var h: float = S["hoog"]
	if p["naam"] in ["slaaptA", "slaaptB", "schrikA", "schrikB"]: return      # daar zit zijn kop ervoor
	# twee panden onder zijn kin, en de knoop die ze bij elkaar houdt
	for kant: float in [-1.0, 1.0]:
		for j in 3: _staf(Vector3(23.6, 19.0 * h - j * 1.0, kant * (14.6 - j * 3.2)), Vector3(26.0 + j * 0.5, 10.2 * h, kant * (12.0 - j * 3.3)), 2.5, 2.4, ROOD if j % 2 == 0 else ROOD_L, "vest", 0.5)
		_staf(Vector3(26.4, 8.8 * h, kant * 13.0), Vector3(27.6, 8.8 * h, kant * 4.6), 2.0, 1.9, BOORD, "vest", 0.5)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(29.0, 12.6 * h, 0), Vector3(28.4, 12.4 * h, kant * 4.4), 0.8, 1.0, BOORD, "lus")      # strak gespannen
	_bol(Vector3(30.2, 12.6 * h, 0), Vector3(1.4, 2.3, 2.3), KNOOP, "knoopje")
	_kleur(Vector3(31.4, 12.6 * h, 0), Vector3(1.0, 1.0, 1.0), KNOOP.darkened(0.24), "knoopje")

func _baan(a: float, t0: float, t1: float, dik: float, k: Color) -> void:
	_T = _L
	const N := 4
	var was := _berg(t0, a, 2.6)
	for i in N:
		var nu := _berg(lerpf(t0, t1, (i + 1.0) / N), a, [2.8, 3.2, 4.0, 4.9][i])
		_staf(was, nu, dik, dik, k if i < N - 1 else BOORD, "vest", 0.7)
		was = nu
