# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Laat duizend geruchten rondgaan en kijkt of alles wat eruit komt te zeggen en te tekenen is.
const Roddel := preload("res://spelletjes/gerucht/roddel.gd")
const Vel := preload("res://spelletjes/gemeen/vel.gd")
func _initialize() -> void:
	var fout := 0
	for w: String in Roddel.WAT:
		var p: String = Roddel.WAT[w][3]
		if (Vel.dier(p.substr(1)) if p.begins_with("@") else Vel.ding(p)).is_empty():
			print("GEEN PLAATJE ", w, " ", p); fout += 1
	for w: String in Roddel.WIE: if Vel.dier(w).is_empty(): print("GEEN DIER ", w); fout += 1
	for w: String in ["boot", "hoed", "bed", "kast", "vis", "fiets", "ring", "taart"]: print(w, ": klinkt als ", Roddel.lijkt_op(w, Roddel.WAT.keys()).slice(0, 4), "  eten: ", Roddel.lijkt_op(w, Roddel.soort("eten")).slice(0, 2))
	var r := RandomNumberGenerator.new()
	for ronde in 1000:
		r.seed = ronde
		var z := Roddel.begin(r)
		var v := ["eend", "meeuw", "gans", "haan", "raaf", "ekster", "papegaai", "kip", "uil"]
		var s := Roddel.tekst(z)
		for i in 5:
			z = Roddel.verdraai(v.pop_at(r.randi() % v.size()), z, r)[0]
			for vak: String in Roddel.VAKKEN: if Roddel.keuzes(vak, z, r).size() < 5: print("TE WEINIG KEUS ", vak); fout += 1
		z = Roddel.verdraai("reiger", z, r)[0]
		var u := Roddel.stad(z)
		if u["delen"].is_empty() or u["tekst"] == "": fout += 1
		if ronde < 8: print(s, "  ->  ", Roddel.tekst(z), "  //  ", u["tekst"])
	print("FOUTEN %d" % fout)
	quit(1 if fout else 0)
