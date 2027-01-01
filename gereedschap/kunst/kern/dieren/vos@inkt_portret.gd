# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/vos@hoed_portret.gd"
## Het portret van Vos bij vos@inkt.gd.
const Inkt := preload("res://kern/dieren/vos@inkt.gd")

func kop(m: Dictionary) -> void:
	super(m)
	d.hoeken([[33, 66], [38, 62], [50, 62], [55, 66], [56, 73], [50, 78], [38, 78], [32, 73]], Inkt.INKT, {"op": true, "glad": 1})
	d.bol(38, 73, 3.4, 2.4, Inkt.INKT_L, {"op": true})
	_neus(44, 63.5, 4.6, 3.3, Color("#3A4F8C"))
	_mond(m)
