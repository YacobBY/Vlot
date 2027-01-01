# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/kwal.gd"
## Kwal zonder ankertje: het touwtje hangt los, met een lusje eraan. Zo kan iemand haar vasthouden als een ballon (zet het ankerpunt `touw` op zijn hand), of ze is ervandoor.
func _init(pak_ := "") -> void:
	super(pak_)
	los = true
