# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/raaf.gd"
## Raaf zonder zijn brilletje (Tenzij, verhaal 3, hoofdstukje 5): hij legt het op zijn boekje, en springt het water in. Alle houdingen van raaf.gd. Zijn ogen zijn zonder glas ineens een stuk kleiner, en liever.
## w wit van zijn oog, L ooglid, X oog, o glans.
const OOG_Z := {                               ## [dichtbij, ver]
	0: [[".LLL.", "LLLLL", "wXXow", "wXXXw", ".www."], [".LL.", "LLLL", "wXow", "wXXw", ".ww."]],
	1: [[".....", ".www.", "ww.ww", "w...w", "....."], ["....", ".ww.", "wwww", "w..w", "...."]],
	2: [[".LLL.", "LLLLL", "LLLLL", "wXXXw", ".www."], [".LL.", "LLLL", "LLLL", "wXXw", ".ww."]],
	3: [[".LLL.", "LLLLL", "LLLLL", "wwwww", "....."], [".LL.", "LLLL", "LLLL", "wwww", "...."]],
	4: [[".www.", "wwwww", "wwXww", "wwwww", ".www."], [".ww.", "wwww", "wXww", "wwww", ".ww."]],
	-1: [[".LLL.", "LLLLL", "LLLLL", "wXXXw", ".XXX."], [".LL.", "LLLL", "LLLL", "wXXw", ".XX."]],
}

func gegevens() -> Dictionary: return super().merged({"plek": "sluiskade"}, true)

func _kop(t: Transform3D) -> void:
	super(t)
	for i in range(_vorm.size() - 1, -1, -1): if _vorm[i]["g"] == "brilpoot": _vorm.remove_at(i)

func ogen_kaart() -> Dictionary: return OOG_Z
func oog_kleuren() -> Dictionary: return super().merged({"w": Color("#DDE5F0")}, true)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)

func _erop(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if naam != "brug": super(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)      # de brug van zijn bril is ook weg
