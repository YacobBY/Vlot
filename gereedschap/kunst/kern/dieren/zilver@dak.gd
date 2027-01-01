# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/zilver.gd"
## Meneer Zilver met het dak van de schuur op zijn rug: een slak met een huis. Alles staat in zilver.gd.
func _init(pak_ := "") -> void:
	super(pak_)
	rug = "dak"
