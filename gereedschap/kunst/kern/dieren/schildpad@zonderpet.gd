# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@tram.gd"
## Schildpad van de tram zonder haar pet (Klopt, verhaal 3): om zeven uur hangt ze hem aan het haakje, en dan loopt ze door de straat naar huis. Bij elke deur kijkt ze even opzij (`kijk`). Haar portret is dat van
## schildpad@tram.gd.
func zonder_pet() -> bool: return true
func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB", "hap1", "hap2", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "zit_knipper", "slaaptA", "slaaptB", "omlaag", "omlaag_knipper", "raaptA", "raaptB"]
func gegevens() -> Dictionary: return super().merged({"ook": {"raapt": "raaptA"}}, true)
