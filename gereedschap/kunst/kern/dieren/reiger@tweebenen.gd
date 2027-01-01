# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger.gd"
## Reiger aan het eind van Tenzij (verhaal 3, hoofdstukje 5): zonder petje, en voor het eerst op twee benen. Het ene is bloot, het andere heeft een sok aan. Alle houdingen van reiger.gd, op twee poten, en:
##   stapt (A, M en B)  hij stapt het water in. A: op een been, zoals altijd; M: heel langzaam komt het andere omlaag, met sok; B: het staat
##   geniet (A en B)    ogen dicht, zijn nek lang, de maan op zijn gezicht
## Hij staat tot zijn knieen in het water: laat het spel hem 14 pixels boven zijn voeten afknippen, en leg waterkring#0 en #1 (beeld/tenzij_spul) eroverheen. Lopen doet hij nu ook op twee poten.
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): stapt 900, geniet 1200.
const EIGEN := {
	"staptA": {"stand": "een", "hals": [[3.9, 2.0], [4.2, 6.4], [-0.6, 9.4], [-0.8, 13.0]], "kop": [2.8, 15.8, 0.0], "knik": 0.24, "pluim": 0.1},
	"staptM": {"stand": "twee", "voetd": [1.6, 7.0], "hals": [[3.9, 2.0], [4.6, 6.2], [0.0, 9.2], [0.0, 12.6]], "kop": [3.6, 15.0, 0.6], "knik": 0.36, "draai": 0.40, "pluim": 0.5, "til": 0.5},
	"staptB": {"stand": "twee", "til": 0.4, "pluim": 0.4},
	"genietA": {"stand": "twee", "hals": [[3.4, 2.8], [2.2, 8.2], [-1.0, 12.4], [-1.0, 17.0]], "kop": [1.0, 20.4, 0.0], "knik": -0.30, "pluim": 0.3, "til": 0.3}, "genietB": {"stand": "twee", "hals": [[3.4, 2.8], [2.2, 8.4], [-1.0, 12.8], [-1.0, 17.6]], "kop": [1.0, 21.2, 0.0], "knik": -0.36, "pluim": 0.5, "til": 0.6},
}

func sok() -> String: return "weg"                         # de sok zit aan de poot die hij altijd wegstopte

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"staptA": {"oog": -1}, "staptM": {"oog": -1}, "staptB": {}, "genietA": {"oog": 3}, "genietB": {"oog": 3}})
	g["ook"] = (g["ook"] as Dictionary).merged({"stapt": "staptB", "geniet": "genietA"})
	return g.merged({"plek": "sluiskade"}, true)

func _stand_van(naam: String) -> Dictionary:
	if EIGEN.has(naam): return STIL.merged(EIGEN[naam], true)
	if naam in ["loopA", "loopM", "loopB"]: return stand(naam.replace("loop", "sluip"))
	var q := stand(naam)
	if q["stand"] == "een": q["stand"] = "twee"
	return q
