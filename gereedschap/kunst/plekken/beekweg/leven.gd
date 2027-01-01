# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het visje dat uit de beek springt. Uit Leesspel (gereedschap/kunst/plekken/vijver/modellen.gd), GPL-3.0-or-later, zelfde eigenaar.
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const OOG := Color("#4A3F47")

## 0 kringen, 1 tot en met 5 de boog, 6 plons.
static func vis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lijf := {"a": Palet.HERFST[2], "b": Palet.HERFST[1], "c": Palet.HERFST[3], "d": Palet.WITHOUT[0], "e": OOG, "n": Palet.HERFST[4]}
	match k:
		0: return Teken.vel(["...cccccc...", "cc........cc", "...cccccc..."], {"c": Palet.WATER[1]})
		1: return Teken.vel(["....nn....", "...nbbn...", "...nbebn..", "...nabbn..", "...naddn..", "....nadn..", "..w.nan.w.", ".w..w.w..w", "wccccccccw"], lijf.merged({"c": Palet.WATER[0], "w": Palet.WITHOUT[0]}, true), -5, -8)
		2: return Teken.vel(["......nnnn..", "....nnbbbbn.", "...nabbbebbn", "n..nabdddbn.", "nnnaaddnnn..", ".nccann.....", "..nnn.......", "............", "............", "............", "............", "............", "............", "....w..w...."], lijf, -5, -19)
		3: return Teken.vel(["nn....nnnnn...", "ncn.nnabbbbnn.", ".nccaabbbbebbn", ".nccaadddddbn.", "ncn.nnddddnn..", "nn....nnnn...."], lijf, -4, -26)
		4: return Teken.vel(["..nnn.......", ".nccann.....", "nnnaabbnnn..", "n..nabbbbbn.", "...nadbbbebn", "....nnddbbn.", "......nnnn.."], lijf, 0, -20)
		5: return Teken.vel(["....nn....", "..nncn....", "...ncan...", "....nabn..", "....nabbn.", "....ndbbn.", "..w..nden.", ".w..w.nn.w", "wccccccccw"], lijf.merged({"c": Palet.WATER[0], "w": Palet.WITHOUT[0]}, true), 5, -8)
	return Teken.vel(["..w....w..", "w...ww...w", "..wc..cw..", "cc......cc", "..cccccc.."], {"c": Palet.WATER[1], "w": Palet.WITHOUT[0]}, 5, -4)
