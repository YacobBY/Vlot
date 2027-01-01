# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/maatjes.gd"
## De uil voor het plaatje bij het woord: zonder zijn sjaal.

func vorm() -> void:
	super()
	_vorm = _vorm.filter(func(q: Dictionary) -> bool: return q["g"] != "das")
