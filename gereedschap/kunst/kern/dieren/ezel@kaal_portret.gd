# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ezel_portret.gd"
## Portret van Ezel zonder zijn hoed, hoort bij ezel@kaal.gd: zijn oren staan gewoon op zijn hoofd, met een plukje manen ertussen.

func _init() -> void: oorplek = Vector2(13.0, 40.0)

func kop(m: Dictionary) -> void:
	if oor == "hang": oorplek.x = 18.5                     # hangend vallen ze naast zijn ogen, niet ervoor
	if oor != "hang": _oren(0.0)
	super(m)
	if oor == "hang": _oren(0.0)

func _hoed() -> void:
	d.bol(44, 34.5, 9.0, 4.5, Ezel.MANEN, {"e": 2.2, "rand": 0.3})
	for q: Array in [[-6.0, 33.0, -26.0, 6.0], [6.0, 33.0, 24.0, 6.0], [-2.5, 31.0, -10.0, 7.5], [3.0, 31.5, 12.0, 7.0], [0.0, 36.0, 176.0, 6.5]]:
		d.bol(44 + q[0], q[1], 3.2, q[3], Ezel.MANEN, {"hoek": q[2], "rand": 0.35, "e": 1.8})
