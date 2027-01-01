# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/raaf.gd"
## Raaf met zijn rug tegen de sluisdeur (Tenzij, verhaal 2, hoofdstukje 5). Zie wezel@duwt.gd. Hij duwt, en intussen zoekt hij het gat in de regel: `lachje` heeft hij dus ook.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "lachjeA", "lachjeB", "duwtA", "duwtB"]
const SCHRAP := {"helt": -0.34, "laag": 1.8, "voetd": [4.6, 0.0, 0.5], "voetv": [3.8, 0.0, 0.5], "dicht": [-0.62, -0.10, 0.90], "ver": [-0.50, -0.10, 1.0], "staart": [0.30, 0.0, 1.3], "knik": 0.10}
const DUWT := {
	"rust": {}, "knipper": {}, "kijk": {"draai": 0.30, "scheef": -0.12}, "praatA": {"bek": 2.6, "knik": -0.02}, "praatB": {"bek": 0.9, "knik": 0.06}, "lachjeA": {"knik": 0.0}, "lachjeB": {"knik": -0.08, "bek": 0.6},
	"duwtA": {"helt": -0.42, "laag": 2.4, "knik": 0.28, "voetd": [5.2, 0.0, 0.6]}, "duwtB": {"helt": -0.54, "laag": 3.0, "knik": 0.02, "voetd": [5.8, 0.0, 0.6], "voetv": [4.8, 0.0, 0.6], "scheef": 0.08},
}
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"plek": "sluiskade", "eigen": {"lachjeA": {"oog": 2}, "lachjeB": {"oog": 1}, "duwtA": {"oog": 3}, "duwtB": {"oog": 3}}, "ook": {"duwt": "duwtA", "lachje": "lachjeA"}}, true)
func stand(naam: String) -> Dictionary: return super(naam).merged(SCHRAP, true).merged(DUWT.get(naam, {}), true)
