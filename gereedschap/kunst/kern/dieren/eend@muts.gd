# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/eend.gd"
## EEND MET DE MUTS VAN MIER (Hup, verhaal 2, hoofdstukje 2): hij is te groot, en zakt over haar ogen. Ze ziet niets, en vindt dat niet erg.
##   tilt (A, B)   ze tilt hem op en ziet jou: haar ogen komen onder de boord uit ("Donker!")
const Hoed := preload("res://kern/dieren/_hup_hoed.gd")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "juichA", "juichB", "tiltA", "tiltB", "luisterA", "luisterB", "hap1", "hap2", "slaaptA", "slaaptB"]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"]["tiltA"] = {"oog": 0, "mond": 1}
	g["eigen"]["tiltB"] = {"oog": 0}
	return g

func houdingen() -> Array: return HEEFT
func _begin(naam: String) -> Dictionary: return super("kijk" if naam.begins_with("tilt") else naam).merged({"op_": naam.begins_with("tilt")}, true)
func _veertje(_t: Transform3D) -> void: pass                     ## dat zit onder de muts

func _kop(t: Transform3D) -> void:
	super(t)
	if doet["op_"]: Hoed.muts(self, t * _stelsel(Vector3(-1.2, 4.0, 0), -0.34, 0.0, 0.10), 5.2, 1.05)
	else:
		Hoed.muts(self, t * _stelsel(Vector3(0.2, 1.5, 0), 0.12, 0.0, 0.06), 5.7, 1.05)
		for n: String in ["oog", "oog_ver"]: _punt[n] = Vector3(0, -60, 0)
	_T = t
