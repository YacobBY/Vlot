# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw.gd"
## De jongste van de drie meeuwen van Praatum: kleiner, lichtbruin gespikkeld, met een donkere snavel en roze poten, zoals een jonge zilvermeeuw. Hij is nog niet brutaal, alleen heel enthousiast: geen schuine wenkbrauwen,
## en grote ogen. Alle houdingen van meeuw.gd.
const SPIKKEL := Color("#A88C6E")

func _init() -> void:
	super()
	groot = 0.86

func gegevens() -> Dictionary:
	return super().merged({"plek": "praatplein", "huid": Color("#EFE5D6"), "kleuren": {"b": Color("#F0E5D5"), "d": Color("#9F876E"), "e": Color("#857A82"), "l": Color("#F1E8DB"), "k": Color("#EADDCA"), "g": Color("#836C55"), "t": Color("#4A3D3C"), "o": Color("#655B66"),
		"s": Color("#655B66"), "p": Color("#E6A79C"), "w": Color("#8C745C")}}, true)

const SPIKKELS := [[3.2, 3.6, 3.4], [5.4, 1.6, 3.2], [6.8, 0.4, 1.0], [5.0, -1.6, 3.4], [7.0, 2.6, -0.8], [3.0, -2.4, 3.8], [6.6, -2.0, 0.4], [1.6, 1.4, 4.4], [5.2, 3.0, -3.2], [0.6, 4.6, 2.0], [1.4, 4.8, -2.4], [7.4, -0.6, 2.4]]
func _romp(t: Transform3D) -> void:
	super(t)
	for q: Array in SPIKKELS: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.95, 0.55, 0.75), SPIKKEL, "lijf")

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	for q: Array in [[-1.0, 5.4, 2.0], [1.4, 5.2, 0.4], [-2.4, 4.2, 3.0], [0.4, 4.9, -2.4], [-3.4, 2.6, 3.0], [-1.2, 0.2, 4.4], [-3.0, 4.6, -1.0], [2.4, 4.8, 2.2], [-4.4, 1.6, 0.6]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.8, 0.7, 0.7), SPIKKEL, "kop")
	_T = Transform3D.IDENTITY

func ogen_kaart() -> Dictionary:
	return OOG_M.merged({
		0: [["GGGG..", "......", ".XXXX.", "XXXooX", "XXXooX", "XoXXXX", ".XXXX."], [".GGG.", ".....", ".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."]],
		-1: [["GGGG..", "......", ".XXXX.", "XXXXXX", "XXXooX", "XXXXXX", ".XXXX."], [".GGG.", ".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."]],
		5: [["GGGG..", "......", ".wXXX.", "wwXooX", "wwXXXX", "wwXXXX", ".wXXX."], [".GGG.", ".....", "wXXX.", "wXooX", "wXXXX", "wXXXX", "wXXX."]],
		3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	}, true)
