# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/hert.gd"
## Hert met een leeg gewei: alleen zijn blaadjes nog. Voor als iemand zijn spullen terugkrijgt. (Alleen de sleutel weg? Zet dan ["huisje", "sjaal"] in `hangt`, in een eigen bestandje.)
func _init(pak_ := "") -> void:
	super(pak_)
	hangt = []
