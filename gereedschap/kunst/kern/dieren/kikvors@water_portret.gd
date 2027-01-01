# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/kikvors_portret.gd"
## Het portret van Kikvors in het water, hoort bij kikvors@water.gd: hetzelfde gezicht, met het water tot aan zijn kin.
const WATER := Color("#BCE7EC")
const SCHUIM := Color("#F7FEFD")

func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	for x in Doek.B:
		var g := 80.0 + sin(x * 0.24 + float(gevoel.length())) * 1.1 - (2.0 if gevoel == "sip" else 0.0)
		for y in range(floori(g), Doek.H):
			var i := y * Doek.B + x
			var w := WATER if y > g + 1.5 else SCHUIM
			if d.kl[i] >= 0: w = Color.hex((d.kl[i] << 8) | 255).lerp(w, 0.55 if y > g + 1.5 else 0.85)
			d.kl[i] = Art.rgb(w)
			d.toon[i] = Doek.VLAK
	for q: Array in [[12, 88], [30, 92], [58, 87], [76, 91]]: d.boog(q[0], q[1], 5.0, 1.2, SCHUIM)

func _poot() -> void: pass
