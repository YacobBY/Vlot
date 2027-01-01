# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@archief.gd"
## Schildpad met haar schild tegen de sluisdeur (Tenzij, verhaal 2, hoofdstukje 5: *Vroeger wel.*). Zie wezel@duwt.gd. Ze staat op haar achterpoten, want zo past er het meeste schild tegen het hout.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "duwtA", "duwtB"]

func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"plek": "sluisdeur", "eigen": {"duwtA": {"oog": 1, "duw": 1}, "duwtB": {"oog": 1, "duw": 2}}, "ook": {"duwt": "duwtA"}}, true)
func houding(naam: String) -> Dictionary: return super(naam).merged({"steiger": 3, "poot": 3}, true)

func _stand() -> Dictionary:
	var s := super()
	var duw: int = p.get("duw", 0)
	s["op"] = [34.0, 38.0, 44.0][duw]
	s["y"] = [8.2, 8.0, 7.6][duw]
	s["kop"] = [Vector3(8.8, 22.6, 0.0), Vector3(9.4, 21.6, 0.0), Vector3(7.4, 23.6, 0.0)][duw]
	return s
