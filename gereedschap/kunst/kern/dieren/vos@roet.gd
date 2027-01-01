# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/vos_glad.gd"
## VOS NA DE BOEM (Los, lente): zijn snuit is zwart van het roet, zijn oren staan naar achteren, en zijn hoed is weg. Alleen wat hij er in het verhaal mee doet.
const ROET := Color("#4D4650")
const ROET_L := Color("#6B6068")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "schrikA", "schrikB", "zit", "loopA", "loopM", "loopB", "blijA", "blijB", "orenA", "orenB"]

func gegevens() -> Dictionary:
	return {"kleuren": {"b": Color("#EC8752"), "d": Color("#CF6D3E"), "e": Color("#7E4D3C"), "l": Color("#FFF4E8")}, "loop": [1.4, 0.54, 1.6], "staat": "twee", "plek": "lentewei", "eigen": {"orenA": {}, "orenB": {}}, "ook": {"oren": "orenA"}}

func houdingen() -> Array: return HEEFT
func houding(naam: String) -> Dictionary:
	if naam.begins_with("oren"): return super("zit").merged({"oor": "hang", "oren": 1, "oog": 3 if naam == "orenA" else 2, "mond": 2}, true)
	return super(naam).merged({"oor": "hang"}, true)

## oren (A en B): hij zit, met zijn voorpoten over zijn oren. Er komt er nog een.
func _zittend() -> void:
	super()
	if not p.has("oren"): return
	_vorm = _vorm.filter(func(w: Dictionary) -> bool: return not str(w["g"]) in ["poot2", "poot3"])
	var s: Vector3 = _lijf * Vector3(8.0, -0.6, 0)
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "armen%d" % kant
		var e := s + (Vector3(-1.4, 1.8, 8.4) if kant > 0.0 else Vector3(1.6, 1.6, -7.6))
		var h := s + (Vector3(-3.4, 8.8, 8.8) if kant > 0.0 else Vector3(1.4, 9.8, -8.6))
		_staf(s + Vector3(0.6, -0.4, kant * 2.6), e, 1.9, 1.7, C["b"], g)
		_staf(e, e.lerp(h, 0.4), 1.7, 1.6, C["b"], g)
		_staf(e.lerp(h, 0.4), h, 1.65, 1.7, C["e"], g)
		_bol(h, Vector3(2.1, 2.1, 2.1), C["e"], g, 0.4)

func _hoofd(_t: Transform3D) -> void:
	_kleur(Vector3(8.4, -1.4, 0), Vector3(5.6, 4.0, 4.6), ROET, "kop")
	_kleur(Vector3(2.0, 5.6, 1.6), Vector3(2.6, 2.0, 2.4), ROET_L, "kop")
	_kleur(Vector3(1.2, -1.6, 6.0), Vector3(2.2, 1.6, 2.2), ROET_L, "kop")
	for q: Array in [[-0.6, 6.4, 0.6, -1.6, 9.0, 1.8], [0.4, 6.2, -1.2, 1.0, 8.6, -2.4]]: _staf(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), 0.7, 0.2, ROET_L, "kop", 0.4)      # haar dat overeind staat
