# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das@kwast.gd"
## Das met de kwast, met gele verf voor de deur van de molen. Alleen wat hij er dan mee doet.
func _init() -> void:
	super()
	verfkleur = Color("#F4C94C")

func houdingen() -> Array: return ["rust", "knipper", "kijk", "praatA", "praatB", "verftA", "verftB", "blijA", "blijB", "kwastsipA", "kwastsipB"]
