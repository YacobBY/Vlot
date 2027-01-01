# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Elke kop uit de tabellen van de schrijver (verhaal/gevolgen.json): kun je hem knippen uit wat er in dat hoofdstuk op het bureau ligt, en wat rekent de stad uit?
##   godot --headless --path spel --script res://tests/koppen.gd
func _initialize() -> void:
	await process_frame
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/gevolgen.json"))["gevolgen"]
	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/stukken.json"))["stukken"]
	var mis := 0
	for h: String in g:
		var hier := {}
		var ooit := {}
		for id: String in s: if int(s[id]["hoofdstuk"]) <= int(h): for regel: String in s[id]["tekst"] + [str(s[id].get("kop", ""))]: for w in regel.split(" ", false):
			ooit[Stad.kaal(w)] = true
			hier[Stad.kaal(w)] = true      # alles wat je al las ligt op het bureau of in de la
		for k: String in g[h]:
			var u := Stad.lees_tekst(k)
			var weg := []
			var la := []
			for w in k.split(" ", false): if Stad.kaal(w) != "":
				if not ooit.has(Stad.kaal(w)): weg.append(Stad.kaal(w))
				elif not hier.has(Stad.kaal(w)): la.append(Stad.kaal(w))
			if not la.is_empty() or not weg.is_empty(): mis += 1
			print("%s %-42s %-12s bang %.1f nieuws %.1f %s%s%s" % [h, u["kop"], u["tafereel"], u["bang"], u["nieuws"], u["grap"], "   NERGENS: " + " ".join(PackedStringArray(weg)) if not weg.is_empty() else "", "   niet op het bureau: " + " ".join(PackedStringArray(la)) if not la.is_empty() else ""])
	print("KOPPEN klaar, %d niet helemaal te knippen" % mis)
	quit()
