# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de pissebed, hoort bij pissebed.gd: een rond, licht gezicht onder een leigrijs kapje, twee lange sprieten, en achter hem de platen van zijn schild.
const Dier_ := preload("res://kern/dieren/pissebed.gd")
const SPRIET := {"neutraal": [[13, 14], [20, 8]], "blij": [[15, 10], [24, 6]], "lacht": [[16, 9], [26, 7]], "sip": [[20, 34], [32, 46]], "schrik": [[9, 8], [12, 1]], "denkt": [[18, 16], [30, 14]], "boos": [[10, 18], [22, 18]]}

func maten() -> Dictionary: return {"oog": [11.0, 60.0, 5.2, 6.2], "mond": [73.0, 6.0], "hoed": [42.0, 20.0], "hals": [86.0, 18.0], "wang": [18.0, 69.0], "trek": ["blos"]}

func lijf() -> void:
	for i in 4:                                    # zijn schild, plaat achter plaat
		var t := 3 - i
		d.bol(44 + t * 3.0, 92 - t * 9.0, 33 - t * 1.5, 24, Dier_.SCHILD if i % 2 == 0 else Dier_.SCHILD_L, {"e": 2.3, "rand": 0.5, "val": 2})
		d.boog(44 + t * 3.0, 70 - t * 9.0, 22 - t, 5.0, Dier_.ZOOM, 1)
	d.bol(44, 110, 17, 26, C["l"], {"e": 2.3, "rand": 0.4})
	for s: float in [-1.0, 1.0]: for i in 2: d.hoeken([[44 + s * 16, 88 + i * 6], [44 + s * 27, 93 + i * 5], [44 + s * 26, 96 + i * 5], [44 + s * 15, 93 + i * 5]], Dier_.POTEN, {"rand": 0.5, "rond": 1.5})

func kop(m: Dictionary) -> void:
	var st: Array = SPRIET[gevoel]
	for s: float in [-1.0, 1.0]:
		var a := Vector2(44 + s * 9, 46)
		var k := Vector2(44 + s * float(st[0][0]), float(st[0][1]) + 12.0)
		var b := Vector2(44 + s * float(st[1][0]), float(st[1][1]) + 2.0)
		if gevoel == "denkt" and s < 0.0: b.y += 10.0
		for i in 14:
			var t := i / 13.0
			var q := a.lerp(k, t).lerp(k.lerp(b, t), t)
			d.bol(q.x, q.y, 2.3, 2.3, Dier_.SPRIET, {"rand": 0.5} if i == 0 else {"plat": 0.2})
		d.bol(b.x, b.y, 3.8, 3.8, Dier_.SPRIET, {"rand": 0.5})
	d.bol(44, 63, 25, 20, C["b"], {"e": 2.4, "val": 3, "rand": 0.45})
	d.bol(44, 46, 24.5, 10.5, Dier_.SCHILD_L, {"e": 2.5, "rand": 0.45, "val": 1})      # het kapje
	d.boog(44, 53, 20, -3.2, Dier_.ZOOM, 1)
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.stip(44 + s * m["wang"][0], m["wang"][1], 4.0, 2.5, BLOS.lerp(C["b"], 0.12))
	_mond(m)
