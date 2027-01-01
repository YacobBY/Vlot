# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Tekent pluisjes naar een vel, om te bekijken. Zie LEESMIJ.md.
##   godot --headless --path gereedschap/pluis --script res://proef.gd -- <uit.png> <houding#nr/kijkt,...> <per rij> <woord> ...
const P := preload("res://pluis.gd")

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var houdingen := a[1].split(",")
	var per := int(a[2])
	var woorden := a.slice(3)
	var n := woorden.size() * houdingen.size()
	var img := Image.create_empty(per * P.VAK.x, ceili(float(n) / per) * P.VAK.y, false, Image.FORMAT_RGBA8)
	if not "leeg" in a[0]: img.fill(Color("#ABD48C"))
	var t := Time.get_ticks_usec()
	var i := 0
	for w in woorden:
		var r := P.recept(w.get_slice("@", 0))
		if "@" in w: for z in w.get_slice("@", 1).split("+"): r[z.get_slice("=", 0)] = z.get_slice("=", 1)          # om iets uit te proberen: miep@lijf=ton+kop=geen
		for h in houdingen:
			img.blend_rect(P.maak(r, h.get_slice("/", 0), int(h.get_slice("/", 1)) if "/" in h else 0), Rect2i(Vector2i.ZERO, P.VAK), Vector2i(i % per, i / per) * P.VAK)
			i += 1
	print("KLAAR %d beeldjes, %.1f ms per beeldje" % [n, (Time.get_ticks_usec() - t) / 1000.0 / n])
	img.save_png(a[0])
	quit()
