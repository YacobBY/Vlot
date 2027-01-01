# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de poes van Hup, hoort bij hup_poes.gd: de poes van portret.gd met een rode vacht en groene ogen. Ze kijkt. Meer hoef je niet te weten.
const Poes := preload("res://kern/dieren/hup_poes.gd")

func maten() -> Dictionary: return MATEN["poes"]

func lijf() -> void:
	kind = "poes"
	d.bol(44, 113, 23, 34, C["b"], {"e": 2.3})
	d.bol(44, 112, 12.5, 30, C["l"], {"e": 2.3, "plat": 0.3})

func kop(m: Dictionary) -> void: _poes(m)

## Groen, met een smalle pupil.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if dicht or gevoel in ["lacht", "schrik"]: return
	var bruin := Art.rgb(OOG)
	var groen := Art.rgb(Poes.GROEN)
	var diep := Art.rgb(Poes.GROEN_D)
	for iy in range(floori(y + d.dy - ry), ceili(y + d.dy + ry) + 1):
		for ix in range(floori(x - rx), ceili(x + rx) + 1):
			var q := Vector2((ix + 0.5 - x) / rx, (iy + 0.5 - d.dy - y) / ry)
			if d.kl[iy * Doek.B + ix] != bruin or q.length() > 0.84 or absf(ix + 0.5 - x) < rx * 0.30: continue
			d.kl[iy * Doek.B + ix] = groen if q.y < 0.25 else diep
