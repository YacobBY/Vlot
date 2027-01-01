# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Schuift het kader over elke grote foto en telt welke kop er verschijnt. Meldt verhalen die nergens te vinden zijn, en lezers zonder hoofd.
const Fotos := preload("res://spelletjes/uitsnede/fotos.gd")
const Vel := preload("res://spelletjes/gemeen/vel.gd")
func _initialize() -> void:
	var T: GDScript = load("res://spelletjes/gemeen/toneel.gd")
	var fout := 0
	for f: Dictionary in Fotos.lijst():
		var tel := {}
		var n := 0
		for b: int in [84, 100, 126, 160, 210, 280, 380]:
			var stap := 10 if b < 200 else 20
			for x in range(0, 541 - b, stap): for y in range(0, 361 - b * 2 / 3, stap):
				var u := Fotos.lees(f, Rect2(x, y, b, roundf(b * 2.0 / 3.0)), T)
				tel[u["kop"]] = int(tel.get(u["kop"], 0)) + 1
				n += 1
				for l: Array in u["lezers"]: if Vel.hoofd(l[0]).is_empty(): print("GEEN HOOFD ", l[0]); fout += 1
		var eigen := 0
		for r: Dictionary in f["regels"]:
			if tel.has(r["kop"]): eigen += int(tel[r["kop"]])
			else: print("NERGENS: ", f["id"], " - ", r["kop"]); fout += 1
		print("%s: %d kaders, %d verschillende koppen, %d procent is een eigen verhaal" % [f["id"], n, tel.size(), 100 * eigen / n])
		var rij: Array = tel.keys()
		rij.sort_custom(func(a: String, c: String) -> bool: return tel[a] > tel[c])
		print("   ", rij.slice(0, 7).map(func(k: String) -> String: return "%s (%d)" % [k, tel[k]]))
	print("FOUTEN %d" % fout)
	quit()
