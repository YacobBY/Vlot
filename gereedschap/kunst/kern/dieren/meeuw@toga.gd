# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw.gd"
## De advocaat (Tenzij, verhaal 3: als het kind aan het loket "advocaat" rijmde): een meeuw in een wijde zwarte toga met een lange witte bef. `krijst` is zijn "Bezwaar!". Alle houdingen van meeuw.gd; uit de wijde mouwen
## komen zijn gewone grijze vleugels (met een zwarte vleugel leek hij op een zeearend).
const TOGA := Color("#4A4766")
const TOGA_D := Color("#35324E")
const TOGA_L := Color("#6A6789")
const BEF := Color("#FFFDF6")

func gegevens() -> Dictionary: return super().merged({"plek": "sluiskade"}, true)

func veren() -> Array: return [[[GRIJS, TOP], [GRIJS_D, TOP]], GRIJS, TOGA]

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	super(t, kant)                                         # `_T` is hierna nog die van zijn vleugel
	_kleur(Vector3(3.0, 0.4, kant * 0.6), Vector3(4.3, 5.0, 3.4), TOGA, "vleugel%d" % kant)
	_kleur(Vector3(-0.9, 0.2, kant * 0.9), Vector3(0.75, 4.2, 3.0), TOGA_L, "vleugel%d" % kant, Vector3(0, 0, -0.16))

func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	super(t, kant, w)
	_T = t
	var m: Vector3 = BOUW["schouder"]
	var r := w.normalized()
	_staf(Vector3(m.x, m.y, kant * (m.z - 0.6)), Vector3(m.x, m.y, kant * (m.z - 0.6)) + r * 5.2, 2.3, 3.2, TOGA, "mouw%d" % kant)
	_kleur(Vector3(m.x, m.y, kant * (m.z - 0.6)) + r * 8.0, Vector3.ONE * 2.6, TOGA_L, "mouw%d" % kant)
	_T = Transform3D.IDENTITY

func _romp(t: Transform3D) -> void:
	super(t)
	_kleur(Vector3(-3.4, 4.8, 0), Vector3(6.4, 3.0, 4.2), C["b"], "lijf")                   # geen grijze vlek in zijn nek
	_kleur(Vector3(-0.2, -0.9, 0), Vector3(11.0, 6.2, 8.0), TOGA, "lijf")                    # alles onder zijn hals is toga
	_kleur(Vector3(-7.4, 0.4, 0), Vector3(2.0, 5.0, 6.0), C["b"], "lijf")                   # en zijn staart komt eronderuit

func _bovenpoot(t: Transform3D, heup: Vector3, kant: float) -> void:
	super(t, heup, kant)
	_kleur(heup + Vector3(0, 1.0, 0), Vector3(3.4, 2.6, 3.0), TOGA, "lijf")

func _erbij_aan(t: Transform3D, _kop_: Vector3) -> void:
	var m := t * Vector3(0.6, 0, 0)
	if str(s["stand"]) == "lucht":                         # in de lucht wappert hij achter hem aan
		_T = t
		_blad(Vector3(-5.6, -2.8, 0), Vector3(-1, -0.10, 0), Vector3(0, 0, 1), Vector3(5.0, 4.8, 0.9), TOGA, "zoom", 0.4)
	else:                                                  # wijd en recht, tot boven zijn poten
		var onder := 2.9 + maxf(0.0, m.y - float(BOUW["hoog"]))
		var hoog := maxf(2.0, m.y - 0.4 - onder)
		_T = Transform3D(Basis.IDENTITY, Vector3(m.x - 0.7, onder + hoog * 0.5, 0))
		_bus(Vector3.ZERO, hoog * 0.5, 6.3, 4.9, TOGA, "zoom", 0.9)
		for a: float in [1.0, 1.9, -0.75, -1.6]: _kleur(Vector3(cos(a) * 6.2, 0, sin(a) * 6.2), Vector3(1.0, hoog, 0.42), TOGA_D, "zoom")      # plooien
		for a: float in [-0.24, 0.24]: _kleur(Vector3(cos(a) * 6.2, 0, sin(a) * 6.2), Vector3(1.0, hoog, 0.55), TOGA_L, "zoom")      # de sluiting, van voren
	# de bef: een boord, en twee geplooide slippen, vast aan zijn borst
	_T = t * Transform3D(Basis(Vector3.BACK, 0.38), Vector3(7.9, 1.4, 0))
	_staf(Vector3(-1.0, 1.3, -1.7), Vector3(-1.0, 1.3, 1.7), 1.0, 1.0, BEF, "boord", 0.0)
	for kant: float in [-1.0, 1.0]: _doos(Vector3(0.5, -2.2, kant * 1.5), Vector3(0.5, 3.2, 1.0), BEF, "bef%d" % kant, 0.2, Vector3(kant * 0.13, 0, 0.04))
	_T = Transform3D.IDENTITY
