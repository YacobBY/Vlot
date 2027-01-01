# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/haan.gd"
## HAAN, ROOD VAN INSPANNING (Hup, verhaal 3, hoofdstukje 1): zijn lied zit vast, en hij probeert het nog eens met meer adem. Alleen zijn kop en zijn kraag verkleuren. Alleen wat hij dan doet.
const HEEFT := ["rust", "knipper", "kijk", "borstA", "borstB", "openA", "openB", "schrikA", "schrikB", "kraaiA", "kraaiM", "kraaiB"]
func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary:
	var g := super()
	var k: Dictionary = (g["kleuren"] as Dictionary).duplicate()
	for n: String in k: if (k[n] as Color).r > 0.75 and (k[n] as Color).g > 0.55 and (k[n] as Color).b < 0.66: k[n] = (k[n] as Color).lerp(Color("#E4584E"), 0.55)
	g["kleuren"] = k
	return g
