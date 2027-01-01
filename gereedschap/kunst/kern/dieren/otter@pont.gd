# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/otter.gd"
## Otter, de pontbaas van Monding (Bron): dezelfde otter, met een witte kapiteinspet en een gestreepte trui. Hij heeft geen tas, en staat met zijn poten in zijn zij.
##   bangA en bangB     (alleen hier) hij houdt zijn pet vast, bibbert, en kijkt opzij: er zit een beest in de gracht, en hij vaart niet meer;  bang_praatA en bang_praatB
func _init() -> void:
	super()
	pont = true

func gegevens() -> Dictionary: return super().merged({"plek": "pontkade"}, true)
