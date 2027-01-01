# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/wezel.gd"
## Puntkomma met zijn rug tegen de sluisdeur (Tenzij, verhaal 2, hoofdstukje 5: *Iedereen duwt*). Zet hem vlak voor de deur, met zijn gezicht naar ons toe. Zo zijn er zes: wezel, otter, raaf, reiger, schildpad en bever, allemaal @duwt.
## `rust` is rustig blijven duwen, `duwt` (A en B) is echt zijn best doen, en praten kan hij er ook bij. Tempo van duwt: 420 ms per beeldje.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "duwtA", "duwtB"]
const SCHRAP := {"heup": [-3.4, 5.7], "laag": -0.26, "hoog": -0.05, "arm": "rug", "staart": "plat", "kop": [0.4, -0.2], "knik": 0.14}
const DUWT := {
	"rust": {}, "knipper": {}, "kijk": {"draai": 0.10, "scheef": 0.10},
	"praatA": {"kop": [0.5, 0.4], "knik": 0.0}, "praatB": {"kop": [0.4, -0.2], "knik": 0.14},
	"duwtA": {"heup": [-4.0, 5.3], "laag": -0.33, "kop": [0.8, -0.8], "knik": 0.30}, "duwtB": {"heup": [-4.8, 5.0], "laag": -0.42, "hoog": -0.10, "kop": [0.2, 0.6], "knik": -0.06, "scheef": 0.08},
}
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"plek": "sluiskade", "eigen": {"duwtA": {"oog": 3, "mond": 2}, "duwtB": {"oog": 3, "mond": 2}}, "ook": {"duwt": "duwtA"}}, true)
func houding(naam: String) -> Dictionary: return super(naam).merged(SCHRAP, true).merged(DUWT.get(naam, {}), true)
