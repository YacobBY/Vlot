# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mier.gd"
## MIER ZONDER KOFFERTJE: haar koffer staat ergens anders (in slakkenhuis is hij een ding van de plek). Dezelfde mier; ze staat en loopt, met allebei haar handen vrij.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "juichA", "juichB", "schrikA", "schrikB", "sip", "wijs", "wijstA", "wijstB", "wuifA", "wuifB", "stamptA", "stamptB", "loopA", "loopM", "loopB", "slaaptA", "slaaptB"]

func met_koffer() -> bool: return false
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"ook": {"mier@los/zit": "rust"}}, true)
