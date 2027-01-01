# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger@sok.gd"
## Reiger met zijn rug tegen de sluisdeur (Tenzij, verhaal 2, hoofdstukje 5), op een been. Zie wezel@duwt.gd. De emmer over zijn kop legt het spel erop (`emmer#boven` in beeld/tas7).
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "duwtA", "duwtB"]
const SCHRAP := {"stand": "een", "helt": -0.20, "laag": 3.0, "hals": [[3.0, 3.0], [1.6, 8.0], [-1.8, 11.4], [-1.6, 15.0]], "kop": [1.4, 18.0, 0.0], "knik": 0.04}
const DUWT := {
	"rust": {}, "knipper": {}, "kijk": {"draai": 0.60, "scheef": -0.10}, "praatA": {"bek": 2.0, "knik": -0.08, "pluim": 0.15}, "praatB": {"bek": 0.7, "knik": 0.0},
	"duwtA": {"helt": -0.26, "laag": 3.8, "knik": 0.22, "til": 0.5, "pluim": 0.4, "kop": [1.8, 17.0, 0.0]}, "duwtB": {"helt": -0.34, "laag": 4.6, "knik": -0.06, "til": 0.9, "pluim": 0.8, "kop": [0.8, 18.0, 0.0]},
}
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"plek": "sluiskade", "eigen": {"duwtA": {"oog": 3}, "duwtB": {"oog": 3}}, "ook": {"duwt": "duwtA"}}, true)
func _stand_van(naam: String) -> Dictionary: return STIL.merged(SCHRAP, true).merged(DUWT.get(naam, {}), true)
func _been(heup: Vector3, knie: Vector3, voet: Vector3, tenen: float, g: String, sok_: bool, kant := 0.0) -> void: super(heup, knie + Vector3(4.2, 0, 0), voet + Vector3(5.6, 0, 0), tenen, g, sok_, kant)      # zijn voet staat schrap, ver voor hem
