# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger@brief_portret.gd"
## Reiger met zijn petje en jouw briefje, hoort bij reiger@sokbrief.gd. Het petje is dat van reiger@sok_portret.gd.
const S := preload("res://kern/dieren/reiger@sok.gd")
const PETJE := preload("res://kern/dieren/reiger@sok_portret.gd")

func voor(_m: Dictionary) -> void: PETJE.petje(d)
