# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger_portret.gd"
## De reiger met een briefje in zijn snavel, hoort bij reiger@brief.gd. Praten gaat niet: dan wipt het briefje op en neer.
const B := preload("res://kern/dieren/reiger@brief.gd")

func _mond(m: Dictionary) -> void:
	var was := [open_, gevoel]
	open_ = 0.0
	if gevoel == "schrik": gevoel = "neutraal"
	super(m)
	open_ = was[0]
	gevoel = was[1]
	var w := mond * 2.0
	d.hoeken([[31, 79 + w], [55, 75 - w], [57, 90 - w], [33, 94 + w]], B.PAPIER, {"rand": 0.5, "rond": 1.5, "val": 2})
	for i in 3: d.lijn(36 + (i % 2) * 2, 82.6 + i * 3.4 + w * 0.6, 52 - (i % 2) * 5, 79.8 + i * 3.4 - w * 0.6 + (i % 2), Color("#A9A2B4"))
	d.hoeken([[41.6, 70], [46.4, 70], [44.7, 81], [43.3, 81]], C["e"], {"rond": 2.0})
