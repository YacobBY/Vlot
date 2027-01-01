# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de muis die de bus neemt, hoort bij hup_muis.gd: de muis van portret.gd in zandbruin, met zijn groene sjaal.
const Muis := preload("res://kern/dieren/hup_muis.gd")

func maten() -> Dictionary: return (MATEN["muis"] as Dictionary).merged({"trek": ["blos"]}, true)

func lijf() -> void:
	kind = "muis"                                  # dan krijgt hij de neus en de mond van een muis
	d.bol(44, 115, 21, 34, C["b"], {"e": 2.3})
	d.bol(44, 114, 12, 30, C["l"], {"op": true, "e": 2.3})
	d.bol(44, 88, 20, 6.5, Muis.SJAAL_, {"rand": 0.5, "e": 2.6, "val": 1})
	d.hoeken([[35, 90], [53, 90], [50, 99], [44, 104], [38, 99]], Muis.SJAAL_, {"rand": 0.5, "rond": 2.0})
	d.lijn(40, 92, 48, 92, Muis.SJAAL_.darkened(0.16))

func kop(m: Dictionary) -> void: _muis(m)
