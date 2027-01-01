# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw.gd"
## De derde van de drie meeuwen van Praatum: een kokmeeuw, met een chocoladebruine kap, een witte rand om zijn ogen, en een donkerrode snavel en poten. Alle houdingen van meeuw.gd.
const KAP := Color("#6E4C42")

func _init() -> void:
	super()
	groot = 0.93

func gegevens() -> Dictionary:
	return super().merged({"plek": "praatplein", "huid": KAP, "kleuren": {"b": WIT_M, "d": Color("#B9C5D5"), "e": Color("#C4483F"), "l": WIT_M, "k": WIT_M, "g": Color("#99A9C0"), "t": TOP, "o": Color("#963634"), "s": Color("#963634"), "p": Color("#CF5245"), "w": Color("#4E342E")}}, true)

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	_kleur(Vector3(2.2, 2.4, 0), Vector3(5.4, 4.9, 5.6), KAP, "kop", Vector3(0, 0, -0.25))
	_T = Transform3D.IDENTITY

func ogen_kaart() -> Dictionary:
	return {
		0: [["GGGG..", "wwGGGG", "wwXXow", "wwXXXw", ".wwww."], [".GGGG", "GGGww", "wXXow", "wXXXw", ".www."]],
		1: [["......", ".wwww.", "ww..ww", "w....w", "......"], [".....", ".www.", "ww.ww", "w...w", "....."]],
		2: [["...www", "GGwwww", "GGGXXw", "wwwXXw", ".wwww."], ["ww...", "wwwGG", "wXXGG", "wXXww", ".www."]],
		3: [["......", "......", "w....w", "wwwwww", "......"], [".....", ".....", "w...w", "wwwww", "....."]],
		4: [["..www..", ".wwwww.", "wwwwwww", "wwwXXww", "wwwXXww", ".wwwww.", "..www.."], ["..ww..", ".wwww.", "wwXXww", "wwXXww", ".wwww.", "..ww.."]],
		5: [["GGGG..", "wwGGGG", "wwwwXX", "wwwwXX", ".wwww."], [".GGGG", "GGGww", "wwwXX", "wwwXX", ".www."]],
		-1: [["GGGG..", "wwGGGG", "wwwwww", "wwXXow", ".wXXw."], [".GGGG", "GGGww", "wwwww", "wXXow", ".XXw."]],
	}
func oog_kleuren() -> Dictionary: return super().merged({"w": Color("#FFFDF6")}, true)
