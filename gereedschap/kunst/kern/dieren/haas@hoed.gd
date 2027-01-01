# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/haas.gd"
## HAAS MET DE BOOT ALS HOED (Hup, verhaal 1): hij vouwt hem in een tel om, en in de nacht bij Das komt hij er zo aan, een beetje scheef.
const Hoed := preload("res://kern/dieren/_hup_hoed.gd")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "juichA", "juichB", "ratelA", "ratelB", "hijgA", "hijgB", "hap1", "hap2", "slaaptA", "slaaptB", "renA", "renB"]
var _top := Vector3.ZERO

func houdingen() -> Array: return HEEFT

func _kop(t: Transform3D, s: Dictionary) -> void:
	super(t, s)
	_top = t * Vector3(0.4, 3.5, 0)
	_ruim.append(_top + Vector3(7, 13, -7))
	_ruim.append(_top + Vector3(-7, 12, 7))

func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var m := _top if zicht == 0 else Vector3(_top.z, _top.y, -_top.x)
	Hoed.papierhoed(z, SX, SY, m, 0.20, 9.0, 10.0)
	return z
