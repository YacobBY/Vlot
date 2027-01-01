# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/otter.gd"
## Otter met zijn rug tegen de sluisdeur (Tenzij, verhaal 2, hoofdstukje 5). Zie wezel@duwt.gd. Hij vindt het een spelletje, en hij wint.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "duwtA", "duwtB"]
const SCHRAP := {"heup": [-3.6, 5.4], "helt": -0.24, "hoek": 0.0, "arm": ["achter", "achter"], "staart": "rust", "kop": [0.4, -0.2], "knik": 0.12}
const DUWT := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.30, "scheef": 0.10},
	"praatA": {"kop": [0.5, 0.4], "knik": 0.0}, "praatB": {"knik": 0.14}, "blijA": {"scheef": 0.10}, "blijB": {"scheef": -0.10, "helt": -0.28},
	"duwtA": {"heup": [-4.2, 5.0], "helt": -0.31, "kop": [0.8, -0.8], "knik": 0.28}, "duwtB": {"heup": [-5.0, 4.8], "helt": -0.40, "kop": [0.2, 0.6], "knik": -0.06, "scheef": 0.08},
}
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"plek": "sluiskade", "eigen": {"duwtA": {"oog": 3, "mond": 2}, "duwtB": {"oog": 1, "mond": 1}}, "ook": {"duwt": "duwtA", "blij": "blijA"}}, true)
func houding(naam: String) -> Dictionary: return super(naam).merged(SCHRAP, true).merged(DUWT.get(naam, {}), true)
