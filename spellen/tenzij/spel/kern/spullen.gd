# SPDX-License-Identifier: GPL-3.0-or-later
class_name Spullen
extends RefCounted
## Het plaatje van een ding uit regels/regels.json: uit het vel beeld/spul, of, als het leeft, uit het vel van dat dier.
static func plaat(id: String, houding := "rust", kijkt := 0) -> Platen.Plaat:
	var d := Regels.ding(id)
	if d.has("dier"): return Platen.dier(d["dier"], houding, kijkt)
	if d.has("uit"): return Platen.ding(str(d["uit"]).get_slice("/", 0), str(d["uit"]).get_slice("/", 1))      # geplukt van de plek zelf
	var n := str(d.get("plaat", id))
	return Platen.plaat("spul", n) if Platen.heeft("spul", n) else Platen.plaat("spul", "krijt")
