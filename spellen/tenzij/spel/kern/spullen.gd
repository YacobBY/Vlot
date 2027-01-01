# SPDX-License-Identifier: GPL-3.0-or-later
class_name Spullen
extends RefCounted
## Het plaatje van een ding uit regels/regels.json: uit het vel beeld/spul, of, als het leeft, uit het vel van dat dier.
## `boven`: hoe het boven op iemands hoofd zit, als daar een eigen tekening van is (een trui, een badkuip op zijn kop).
static func plaat(id: String, houding := "rust", kijkt := 0, boven := false) -> Platen.Plaat:
	var d := Regels.ding(id)
	if d.has("dier"): return Platen.dier(d["dier"], houding, kijkt)
	if d.has("uit"): return Platen.ding(str(d["uit"]).get_slice("/", 0), str(d["uit"]).get_slice("/", 1))      # geplukt van de plek zelf
	var n := str(d.get("plaat", id))
	if boven and Platen.heeft("spul", n + "#boven"): return Platen.plaat("spul", n + "#boven")
	return Platen.plaat("spul", n) if Platen.heeft("spul", n) else Platen.plaat("spul", "krijt")
