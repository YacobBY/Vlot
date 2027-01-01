# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mier.gd"
## MIER MET EEN MAAN VAN PAPIER OP EEN STOK (Hup, verhaal 2): "Ik zwaai al de hele dag. Met alles!" Zonder koffer; die staat naast haar.
##   zwaai (A, B)   doe("zwaai"): de stok gaat van links naar rechts boven haar hoofd
##   zon (A, B)     hetzelfde, maar met de achterkant voor: een zon
const Hoed_ := preload("res://kern/dieren/_hup_hoed.gd")
const STOK := Color("#8F664A")
const MAAN := Color("#FFE48E")
const ZON := Color("#FFDC74")
const STRAAL := Color("#FFA65C")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "schrikA", "schrikB", "wijs", "loopA", "loopM", "loopB", "stamptA", "stamptB", "zwaaiA", "zwaaiB", "zonA", "zonB"]
const HOUDT := [0.6, -1.2, 4.2, 1.6, -0.6, 6.6]          ## haar verre arm: dan staat de stok naast haar, en niet voor haar gezicht
var _hand := Vector3.ZERO
var _top := Vector3.ZERO
var _schuin := 0.0

func houdingen() -> Array: return HEEFT
func met_koffer() -> bool: return false

func gegevens() -> Dictionary:
	var g := super()
	for n: String in ["zwaaiA", "zwaaiB", "zonA", "zonB"]: g["eigen"][n] = {"mond": 1}
	g["ook"] = {}
	return g

func _begin(naam: String) -> Dictionary:
	var zwaait := naam.begins_with("zwaai") or naam.begins_with("zon")
	var s: Dictionary = super("blijA" if zwaait and naam.ends_with("A") else ("blijB" if zwaait else naam)).duplicate()
	s["ver"] = HOUDT if not zwaait else [0.4, 0.8, 4.4, 0.8, 3.8, 7.0]
	if zwaait: s["dicht"] = ZIJ
	s["stok"] = (0.50 if naam.ends_with("A") else -0.62) if zwaait else 0.08
	s["zon"] = naam.begins_with("zon")
	return s

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	super(s, e, h, g)
	if g == "arm-1": _hand = s + h

func model() -> void:
	super()
	_schuin = doet["stok"]
	# de stok staat rechtop in beeld, en helt opzij: u is naar rechts op het scherm
	var u := (Vector3(1, 0, -1) if not achter else Vector3(-1, 0, 1)).normalized()
	var w := (Vector3.UP * cos(_schuin) + u * sin(_schuin) * 0.9).normalized()
	_T = Transform3D.IDENTITY
	_top = _hand + w * (13.0 if not doet["zon"] and absf(_schuin) < 0.2 else 15.0)
	_staf(_hand - w * 4.0, _top, 0.62, 0.55, STOK, "stok")
	_ruim.append_array([_top + Vector3(8, 12, -8), _top + Vector3(-8, 10, 8), _top + Vector3(6, 0, 6)])

## De maan zelf: plat papier, recht naar de kijker.
func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var m := _top if zicht == 0 else Vector3(_top.z, _top.y, -_top.x)
	var u := Vector3(0.7071, 0, -0.7071)
	var v := Vector3(0.7071, 0, 0.7071)
	var om := _schuin * (1.0 if zicht == 0 else 1.0)
	var q := func(x: float, y: float, d := 1.0) -> Vector3: return m + u * (x * cos(om) + y * sin(om)) + Vector3.UP * (-x * sin(om) + y * cos(om)) * 1.30 + v * d
	if doet["zon"]:
		for i in 10:
			var a := TAU * i / 10.0
			var b := 0.20
			Hoed_.vlak(z, SX, SY, [q.call(cos(a - b) * 4.0, 4.0 + sin(a - b) * 4.0, 0.6), q.call(cos(a) * 7.0, 4.0 + sin(a) * 7.0, 0.6), q.call(cos(a + b) * 4.0, 4.0 + sin(a + b) * 4.0, 0.6)], STRAAL, 92)
		var rond: Array = []
		for i in 16: rond.append(q.call(cos(TAU * i / 16.0) * 4.6, 4.0 + sin(TAU * i / 16.0) * 4.6))
		Hoed_.vlak(z, SX, SY, rond, ZON, 93)
		return z
	for i in 14:                                                  # een sikkel, in reepjes
		var p := func(t: float) -> Array:
			var a := PI * 0.52 + t * PI * 1.32
			var dik := 3.4 * sin(PI * clampf(t, 0.02, 0.98))
			return [q.call(cos(a) * 6.4 + 0.6, 5.0 + sin(a) * 6.4), q.call(cos(a) * (6.4 - dik) + 0.6, 5.0 + sin(a) * (6.4 - dik))]
		var a0: Array = p.call(i / 14.0)
		var a1: Array = p.call((i + 1) / 14.0)
		Hoed_.vlak(z, SX, SY, [a0[0], a1[0], a1[1], a0[1]], MAAN, 92)
	return z
