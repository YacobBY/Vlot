# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Kijkt alle lijven met alle koppen na, in elke houding: loopt er iets uit beeld, zit er iets voor zijn ogen, en staat zijn hele mond op zijn kop? Zie LEESMIJ.md.
##   godot --headless --path gereedschap/pluis --script res://keur.gd -- <deel> <van>       (deel 0 van 6 is een zesde van het werk)
const P := preload("res://pluis.gd")
const KL := ["a", "ee", "ie", "oo", "uu", "oe"]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var deel := int(a[0]) if a.size() > 0 else 0
	var van := int(a[1]) if a.size() > 1 else 1
	var mis := {}
	var n := 0
	var i := 0
	for l: String in P.LIJVEN:
		for k: String in P.KOPPEN:
			i += 1
			if i % van != deel: continue
			var woord: String = l + KL[i % 6] + k
			var r := P.recept(woord)
			r["lijf"] = P.LIJVEN[l]
			r["kop"] = P.KOPPEN[k]
			r["maat"] = 1.10                                    # zo groot als hij kan worden
			for h: String in ["staan#0", "lopen#0", "lopen#1", "blij#0", "blij#1", "slapen#0", "verlegen#0", "aaien#0", "weg#0", "weg#1"]:
				for kijkt: int in ([0, 1] if h == "blij#1" else [0]):
					var q = P.new()
					q.r = r
					q._rug = kijkt == 1
					var img: Image = q._teken(h)
					n += 1
					var g := img.get_used_rect()
					if g.position.x <= 0: _meld(mis, "links uit beeld", r, h)
					if g.position.y <= 0: _meld(mis, "boven uit beeld", r, h)
					if g.end.x >= P.VAK.x: _meld(mis, "rechts uit beeld", r, h)
					if g.end.y >= P.VAK.y: _meld(mis, "onder uit beeld", r, h)
					if h == "staan#0" and kijkt == 0:
						var donker := 0                                 # hoeveel donkere oogpixels zie je?
						for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).is_equal_approx(P.OOG): donker += 1
						if donker < 16: _meld(mis, "ogen bedekt (%d)" % donker, r, h)
						if not q.mond_past: _meld(mis, "mond valt van zijn kop", r, h)
	for m: String in mis: print("MIS %s: %s" % [m, ", ".join(mis[m])])
	print("KLAAR %d beeldjes, %d soorten fout" % [n, mis.size()])
	quit()

func _meld(mis: Dictionary, wat: String, r: Dictionary, h: String) -> void:
	var s := "%s+%s %s" % [r["lijf"], r["kop"], h]
	mis.get_or_add(wat, [])
	if mis[wat].size() < 400: mis[wat].append(s)
