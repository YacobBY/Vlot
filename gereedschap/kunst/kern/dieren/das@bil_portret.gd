# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das_portret.gd"
## Das met een bil op zijn neus, hoort bij das@bil.gd. Zijn ogen kijken er net overheen, en zijn mond zit eronder.
const Bil := preload("res://kern/dieren/das@bil.gd")

func voor(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 17, 65, 44 + s * 26, 47, Bil.TOUW, 2)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 8.6, 67.0, 9.4, 8.2, Bil.BIL, {"e": 2.1, "rand": 0.5, "val": 2})
	for y in range(61, 75): d.px(43 if y % 5 else 44, y + int(d.dy), Bil.BIL_D)
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 11.0, 63.6, 2.6, 1.5, Color("#FCD2CB"))
	super(m)
