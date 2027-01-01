# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het vel met losse platen heeft hoogstens 256 kleuren. Voegt bak.gd ze zelf samen, dan kan een geel precies de kleur van een lamp worden, en die brandt dan 's nachts.
## Dit voegt van tevoren samen wat op elkaar lijkt, en blijft bij de lampen vandaan. Roep het aan het eind van bouw() aan: Kleur.minder(self).
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")

## De kleuren die licht geven, ook zoals ze op een blokje vallen.
static func gloei() -> Dictionary:
	var uit := {}
	for k in Palet.GLOEI: for f in [Art._licht(Art.rgb(k), Art.P_TOP), Art._donker(Art.rgb(k), Art.P_RECHTS), Art._donker(Art.rgb(k), Art.P_LINKS), Art.rgb(k)]: uit[f] = true
	return uit

static func minder(plek, hoeveel := 250) -> void:
	if plek.avond: return                                            # de tweede keer bakken is alleen voor avond.png: de losse platen komen uit de eerste
	var gloei := gloei()
	var tel := {}
	var namen: Array = plek.platen.keys()
	namen.sort()
	for n: String in namen:
		var img: Image = plek.platen[n].img
		img.convert(Image.FORMAT_RGBA8)
		for c in img.get_data().to_int32_array(): if (c >> 24 & 255) > 0: tel[c] = tel.get(c, 0) + 1
	var kleuren: Array = tel.keys()
	kleuren.sort_custom(func(a, b): return tel[a] > tel[b] if tel[a] != tel[b] else a < b)
	var naar := {}
	var grens := 0
	while true:
		naar = {}
		var over: Array = []
		for c: int in kleuren:
			var wie := c
			if grens > 0 and not gloei.has(_rgb(c)):
				var beste := grens + 1
				for k: int in over:
					if gloei.has(_rgb(k)): continue
					var af := _af(c, k)
					if af < beste:
						beste = af
						wie = k
			if wie == c: over.append(c)
			naar[c] = wie
		if over.size() <= hoeveel: break
		grens = 12 if grens == 0 else int(grens * 1.4)
	if OS.has_environment("BAK_PRAAT"): print("kleuren ", kleuren.size(), " grens ", grens)
	if grens == 0: return
	for n: String in namen:
		var img: Image = plek.platen[n].img
		var d := img.get_data().to_int32_array()
		for i in d.size(): if (d[i] >> 24 & 255) > 0: d[i] = naar[d[i]]
		img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d.to_byte_array())

static func _rgb(c: int) -> int: return (c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255)

static func _af(a: int, b: int) -> int:
	var dr := (a & 255) - (b & 255)
	var dg := (a >> 8 & 255) - (b >> 8 & 255)
	var db := (a >> 16 & 255) - (b >> 16 & 255)
	var da := (a >> 24 & 255) - (b >> 24 & 255)
	return 2 * dr * dr + 3 * dg * dg + db * db + 4 * da * da
