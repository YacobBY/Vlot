# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bakt houdingen van de speler als losse plaatjes:  godot --headless --path . --script res://bak_jij.gd -- <uitmap> <deel> <van hoeveel>   (of: -- <uitmap> rust been_b ...)
## Daarna maakt vel.py er een vel van. Alleen van voren (0) en in spiegelbeeld (3): van achteren zie je de speler nooit.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var D: GDScript = load("res://jij.gd")
	var namen: Array = D.alle()
	if a.size() == 3 and a[1].is_valid_int():
		var i := int(a[1])
		namen = namen.filter(func(n: String) -> bool: return namen.find(n) % int(a[2]) == i)
	elif a.size() > 1: namen = Array(a.slice(1))
	var d: RefCounted = D.new()
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	for n: String in namen:
		var uit := {}
		for r: int in [0, 3]:
			var q = d.plaat(n, r)
			q.img.save_png("%s/%s.%d.png" % [a[0], n, r])
			uit[str(r)] = [q.dx, q.dy]
		uit["anker"] = d.punten()
		var f := FileAccess.open("%s/%s.json" % [a[0], n], FileAccess.WRITE)
		f.store_string(JSON.stringify(uit))
		f.close()
	print("KLAAR ", namen.size())
	quit(0)
func _process(_d: float) -> bool: return true
