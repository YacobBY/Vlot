# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul.gd"
## KRUL MET DE MUTS VAN MIER (Hup, eind van verhaal 2 en heel verhaal 3). Dezelfde slak; zijn steeltjes komen onder de boord uit, aan allebei de kanten.
##   slaapt (A, B)   de muts is over zijn ogen getrokken
##   gluurt          en dan gaat er onder de muts een oog open
const Hoed := preload("res://kern/dieren/_hup_hoed.gd")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "juichA", "juichB", "loopA", "loopM", "loopB", "hupjeA", "hupjeM", "hupjeB", "zit", "slaaptA", "slaaptB", "klopA", "klopB", "gluurt", "hap1", "hap2"]

func _init(pak_ := "") -> void:
	super(pak_)
	steelvoet = Vector3(1.6, 0.9, 2.5)
	steelmaat = Vector2(2.2, 0.74)

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"]["gluurt"] = {}
	g["ook"] = {}
	return g

func houdingen() -> Array: return HEEFT

func _begin(naam: String) -> Dictionary:
	if naam == "gluurt": return super("slaaptA").merged({"gluur": 1, "ver": [0, -60, 0, 0], "dicht": [3.4, 2.4, 2.6, 0.8]}, true)
	return super(naam)

func _op_kop(t: Transform3D) -> void:
	var diep: bool = p["lig"] or doet.has("gluur") or (doet["kop"] as Array)[1] < 4.9 and int(p["oog"]) == 3
	if diep:
		Hoed.muts(self, t * _stelsel(Vector3(0.7, 0.9, 0), 0.30, 0.0, 0.06), 5.0, 1.0)
		for n: String in ["wang", "wang_ver"]: _punt[n] = Vector3(0, -60, 0)      # die zitten eronder
	else: Hoed.muts(self, t * _stelsel(Vector3(-0.5, 3.3, 0), -0.14, 0.0, 0.08), 4.3, 1.0)
