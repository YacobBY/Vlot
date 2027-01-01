# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Zegt wat er in een rij woorden zit: godot --headless --path gereedschap/pluis --script res://recept_lijst.gd -- woord ...
const P := preload("res://pluis.gd")

func _initialize() -> void:
	var tel := {"lijf": {}, "kleur": {}, "kop": {}}
	for w in OS.get_cmdline_user_args():
		var r := P.recept(w)
		print("%-8s %-12s %-10s %-15s buik %-10s merk %-9s maat %.2f" % [w, r["lijf"], r["kleur"], r["kop"], r["buik"], r["merk"], r["maat"]])
		for k: String in tel: tel[k][r[k]] = tel[k].get(r[k], 0) + 1
	print("lijf  ", tel["lijf"], "  mist ", P.LIJVEN.values().filter(func(x): return not tel["lijf"].has(x)))
	print("kleur ", tel["kleur"], "  mist ", P.KLEUREN.values().filter(func(x): return not tel["kleur"].has(x)))
	print("kop   ", tel["kop"], "  mist ", P.KOPPEN.values().filter(func(x): return not tel["kop"].has(x)))
	print("KLAAR")
	quit()
