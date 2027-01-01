# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Maakt vijfhonderd rondes van het alibi en kijkt of er altijd een drietal past:  godot --headless --path spel --script res://spelletjes/tests/alibiproef.gd
const Z := preload("res://spelletjes/alibi/zinnen.gd")
func _initialize() -> void:
	var mis := 0
	var tel := {}
	var langs := 0
	for i in 500:
		var r := Z.ronde()
		if r["goed"].is_empty(): mis += 1
		tel[r["goed"].size()] = tel.get(r["goed"].size(), 0) + 1
		for d: Array in Z.drietallen(r["jij"]): for b: Dictionary in Z.botst(d, r["geit"]):
			if Z.zegt_reiger(b) == "Dat botst.": mis += 1
		langs = maxi(langs, r["jij"].map(func(q: String) -> int: return Z.ALLE[q][1].length()).max())
	for i in 3:
		var r := Z.ronde()
		print("Geit: ", r["geit"], "  jij: ", r["jij"], "  past: ", r["goed"])
		for b: Dictionary in Z.botst(r["jij"].slice(0, 3), r["geit"]): print("    ", b["wat"], ": ", Z.zegt_reiger(b))
	print("ALIBIPROEF %s   zoveel drietallen passen er: %s   langste zin %d" % ["GOED" if mis == 0 else "MIS %d" % mis, tel, langs])
	quit(0 if mis == 0 else 1)
