# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mier.gd"
## MIER OP REIS (Hup, verhaal 2, hoofdstukje 4 en 5): zonder koffer, die staat naast haar of in de bus. Voor het spel een dier als elk ander, met twee houdingen erbij:
##   pols          ze kijkt op haar pols hoe laat het is. Daar zit niets
##   hoed (A, B)   ze houdt met twee handen haar hoed vast, want ze gaan rijden
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB", "schrikA", "schrikB", "sip", "wijs", "wijstA", "wijstB", "wuifA", "wuifB", "stamptA", "stamptB", "loopA", "loopM", "loopB", "pols", "hoedA", "hoedB"]
const EXTRA := {
	"pols": {"kop": [0.5, -0.5], "knik": 0.16, "ver": [2.0, -0.6, 3.0, 5.2, 1.6, 1.6], "spriet": [6, 6, 11, 5]},
	"hoedA": {"schuin": -0.04, "ver": [0.6, 0.8, 4.8, 1.2, 5.6, 4.6], "dicht": [0.4, 0.8, 5.0, 1.0, 5.6, 5.0], "hoed": -0.4, "voetv": [1.4, 0.0], "voetd": [-1.0, 0.0], "spriet": [5, 7, 9, 7]},
	"hoedB": {"schuin": -0.16, "knik": -0.06, "ver": [0.6, 0.8, 4.8, 1.0, 5.8, 4.6], "dicht": [0.4, 0.8, 5.0, 0.8, 5.8, 5.0], "hoed": -0.4, "voetv": [1.8, 0.0], "voetd": [-1.2, 0.0], "spriet": [3, 8, 5, 10], "bips": 0.3},
}

func houdingen() -> Array: return HEEFT
func met_koffer() -> bool: return false

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"wijstA": {"mond": 0}, "wijstB": {"mond": 3}, "stamptA": {}, "stamptB": {"mond": 2}, "pols": {"oog": 0}, "hoedA": {"oog": 0}, "hoedB": {"oog": 1, "mond": 1}}
	g["ook"] = {}
	return g

func _begin(naam: String) -> Dictionary:
	if EXTRA.has(naam): return super("rust").merged(EXTRA[naam], true)
	return super(naam)
