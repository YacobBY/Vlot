# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul@bus.gd"
## DE BUS IN DE NACHT (Hup, verhaal 2, het eind): Krul past niet meer in zijn huisje en slaapt ervoor. Uit het raampje kwam een pootje, en dat trok de muts van Mier over zijn ogen.
##   rust            de muts zit gewoon op zijn kop, zijn ogen staan eronder uit
##   slaapt (A, B)   over zijn ogen; gluurt = er gaat een oog open ("Dat... was ik ook niet.")
## Het raampje is hier met Mier erin; leg er raam_slaap of raam_donker (beeld/hup_bus) overheen op anker `raam`.
const Hoed := preload("res://kern/dieren/_hup_hoed.gd")

func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "schrikA", "schrikB", "zit", "slaaptA", "slaaptB", "gluurt", "blijA", "blijB"]

func _init(pak_ := "") -> void:
	super(pak_)
	steelvoet = Vector3(1.6, 0.9, 2.5)
	steelmaat = Vector2(2.2, 0.74)

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"gluurt": {}}
	return g

func _begin(naam: String) -> Dictionary:
	if naam == "gluurt": return super("slaaptA").merged({"gluur": 1, "ver": [0, -60, 0, 0], "dicht": [3.4, 2.4, 2.6, 0.8]}, true)
	return super(naam)

func _op_kop(t: Transform3D) -> void:
	if p["lig"] or doet.has("gluur"):
		Hoed.muts(self, t * _stelsel(Vector3(0.7, 0.9, 0), 0.30, 0.0, 0.06), 5.0, 1.0)
		for n: String in ["wang", "wang_ver"]: _punt[n] = Vector3(0, -60, 0)      # die zitten eronder
	else: Hoed.muts(self, t * _stelsel(Vector3(-0.5, 3.3, 0), -0.14, 0.0, 0.08), 4.3, 1.0)
