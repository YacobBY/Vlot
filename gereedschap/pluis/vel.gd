# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bewaart het hele vel van een woord, zoals een spel het ook zou maken: <map>/<woord>.png en .json. Zie LEESMIJ.md.
##   godot --headless --path gereedschap/pluis --script res://vel.gd -- <map> <kijkt> <woord> ...
const P := preload("res://pluis.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	for w in a.slice(2):
		var t := Time.get_ticks_usec()
		var v := P.vel(w, int(a[1]))
		t = Time.get_ticks_usec() - t
		(v["img"] as Image).save_png("%s/%s.png" % [a[0], w])
		var f := FileAccess.open("%s/%s.json" % [a[0], w], FileAccess.WRITE)
		f.store_string(JSON.stringify({"platen": v["platen"], "anker": {"kruin": [v["anker"]["kruin"].x, v["anker"]["kruin"].y], "bek": [v["anker"]["bek"].x, v["anker"]["bek"].y]}, "recept": v["recept"]}, "\t"))
		f.close()
		print("%s: %d ms, %s" % [w, t / 1000, v["anker"]])
	print("KLAAR")
	quit()
