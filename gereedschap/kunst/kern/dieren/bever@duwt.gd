# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/bever@sluis.gd"
## Bever met haar rug tegen haar eigen sluisdeur (Tenzij, verhaal 2, hoofdstukje 5: *Een. Ik duw ook.*). Zie wezel@duwt.gd.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "duwtA", "duwtB"]
const SCHRAP := {"heup": [-3.6, 7.2], "helt": -0.20, "hoek": 0.0, "arm": "achter", "kop": [0.4, -0.2], "knik": 0.10}
const DUWT := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.30, "scheef": 0.06},
	"praatA": {"kop": [0.5, 0.4], "knik": 0.0}, "praatB": {"knik": 0.12},
	"duwtA": {"heup": [-4.2, 6.8], "helt": -0.26, "kop": [0.8, -0.8], "knik": 0.24}, "duwtB": {"heup": [-5.0, 6.5], "helt": -0.34, "kop": [0.2, 0.5], "knik": -0.06, "scheef": 0.05},
}
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"plek": "sluiskade", "eigen": {"duwtA": {"oog": 3, "mond": 2}, "duwtB": {"oog": 3, "mond": 2}}, "ook": {"duwt": "duwtA"}}, true)
func houding(naam: String) -> Dictionary: return super(naam).merged(SCHRAP, true).merged(DUWT.get(naam, {}), true)
