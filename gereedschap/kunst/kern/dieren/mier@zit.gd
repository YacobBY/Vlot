# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mier.gd"
## MIER DIE ERGENS OP ZIT, zonder haar koffertje: op haar grote koffer in slakkenhuis (Hup, verhaal 2), of op iets anders. (0, 0) = waar haar billen zijn; haar benen steken naar voren.
## Voor het spel is het een gewoon dier: rust, knipperen, kijken, praten, blij ... De houdingen zelf komen uit mier.gd (zit, zit_praatA ...).
const HIER := {"rust": "zit", "knipper": "zit_knipper", "kijk": "zit_kijk", "praatA": "zit_praatA", "praatB": "zit_praatB", "blijA": "zit_blijA", "blijB": "zit_blijB", "sip": "zit_boos", "schrikA": "zit_schrik", "wijs": "zit_wijs"}

func met_koffer() -> bool: return false
func houdingen() -> Array: return HIER.keys()
func houding(naam: String) -> Dictionary: return super(HIER.get(naam, naam))
func _begin(naam: String) -> Dictionary: return super(HIER.get(naam, naam))
func gegevens() -> Dictionary:
	var g := super()
	g["ook"] = {"mier@zit/zit": "rust", "mier@zit/schrikB": "schrikA", "mier@zit/juichA": "blijB", "mier@zit/juichB": "blijA", "mier@zit/wuifA": "blijA", "mier@zit/wuifB": "blijB", "mier@zit/boos": "sip"}
	return g

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var was: String = _kas[0]
	_kas[0] = HIER.get(was, was)                                     # haar wenkbrauwen kijken naar de naam van de houding
	super(img, z, o, spiegel)
	_kas[0] = was
