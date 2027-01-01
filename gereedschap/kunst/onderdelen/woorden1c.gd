# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden, deel 1, derde vel: woorden die niet op de eerste lijst stonden maar die Hup en Los wel gebruiken, of die een kind in groep 3 op het lege bord kan leggen
## (spel/spelletjes/gemeen/woorden.json van Los). Zie woorden1.gd. Hup en Los zoeken vanzelf ook in dit vel.
static func bak(uit: String) -> void: load("res://onderdelen/woorden1.gd").maak(uit, "woorden1c", ["groep7", "groep8", "groep9", "groep10", "groep11"])
