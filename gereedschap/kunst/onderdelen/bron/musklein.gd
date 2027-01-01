# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zes mussen klein, zoals ze op de luifel van de gracht zitten (elf pixels breed), met dezelfde gezichten als mus.gd. (0, 0) = tussen de poten.
const Art := preload("res://kern/art.gd")
const Mus := preload("res://onderdelen/bron/mus.gd")
## c kruin, z zij van de kop, w wang, X oog, s snavel, r keel, d bef, b buik, B buik in het licht, v vleugel, V vleugel donker, f poot
const RUST := ["....ccc....", "...zcccz...", "..zXwwwXz..", "..wwwswww..", ".vbbddbBBv.", "vvbbbbbBBvv", "vVbbbbbBBVv", ".VbbbbbBBV.", "..bbbbbBB..", "....f.f...."]
const DICHT := ["....ccc....", "...zcccz...", "..zewwwez..", "..wwwswww..", ".vbbddbBBv.", "vvbbbbbBBvv", "vVbbbbbBBVv", ".VbbbbbBBV.", "..bbbbbBB..", "....f.f...."]
const LINKS := ["...ccc.....", "..zcccz....", ".zXwXzzz...", ".wswwwzz...", ".vddbbbBBv.", "vvbbbbbBBvv", "vVbbbbbBBVv", ".VbbbbbBBV.", "..bbbbbBB..", "....f.f...."]
const RECHTS := [".....ccc...", "....zcccz..", "...zzzXwXz.", "...zzwwwsw.", ".vbbbbbddv.", "vvbbbbbBBvv", "vVbbbbbBBVv", ".VbbbbbBBV.", "..bbbbbBB..", "....f.f...."]
const ROEPT := ["....ccc....", "...zcccz...", "..zXwwwXz..", "..wwsssww..", "..bbrrrBB..", "vvbbdsdBBvv", "vvbbbbbBBvv", ".VbbbbbBBV.", "..bbbbbBB..", "....f.f...."]
const VLIEGT := ["....ccc....", "v..zcccz..v", "vvzXwwwXzvv", ".vwwwswwwv.", "..vbddbBv..", "..bbbbbBB..", "..bbbbbBB..", "...bbbbB...", "....f.f....", "..........."]
const STANDEN := {"rust": RUST, "knipper": DICHT, "kijkL": LINKS, "kijkR": RECHTS, "roept": ROEPT, "vliegt": VLIEGT}

static func plaat(n: int, stand: String) -> Art.Plaat:
	var W: Dictionary = Mus.WIE[n]
	var K := {"c": W["kruin"], "z": W["zij"], "w": W["wang"], "X": Color("#3E3238"), "e": Color("#8A7076"), "s": (W["snavel"] as Color).darkened(0.1), "r": Mus.KEEL, "d": W["bef"],
		"b": (W["buik"] as Color).darkened(0.10), "B": (W["buik"] as Color).lightened(0.25), "v": W["vleugel"], "V": (W["vleugel"] as Color).darkened(0.24), "f": Mus.POOT}
	const M := 5
	var img := Image.create_empty(11 + M * 2, 10 + M * 2, false, Image.FORMAT_RGBA8)
	var rijen: Array = STANDEN[stand]
	for y in 10: for x in 11:
		var c: String = rijen[y][x]
		if c != ".": img.set_pixel(x + M, y + M, K[c])
	var z := func(x: int, y: int, k: String) -> void: img.set_pixel(x + M, y + M, Color(k))
	var kop := {"kijkL": -1, "kijkR": 1}.get(stand, 0) as int
	match n:
		1: for x in [2, 3, 7, 8]: z.call(x + kop, 1, "#FFFDF8")
		2: for x in ([2, 8] if kop == 0 else ([1, 5] if kop < 0 else [5, 9])): z.call(x, 2, "#FFFFFF"); z.call(x, 3, "#FFFFFF")
		3:
			for x in range(1, 10): z.call(x + kop, 0, "#F4ECDB" if x > 3 else "#DCD2C8")
			for x in range(3, 8): z.call(x + kop, -1, "#8C8792" if x % 2 == 0 else "#F4ECDB")
			for x in range(4, 7): z.call(x + kop, -2, "#FBF5E6" if x > 4 else "#DCD2C8")
			z.call(5 + kop, -3, "#FBF5E6")
		4:
			for x in range(3, 8): z.call(x + kop, -1, "#C98B5A")
			for s in [1, 9]: for y in [1, 2, 3]: z.call(s + kop, y, "#78B2BD" if y != 3 else "#5E96A4")
			z.call(2 + kop, 0, "#C98B5A"); z.call(8 + kop, 0, "#C98B5A")
		5:
			for q: Array in [[4, 4], [5, 4], [6, 4], [4, 5], [5, 5], [6, 5], [5, 6]]: z.call(q[0], q[1], "#FFFBF2" if (q[0] + q[1]) % 2 == 0 else "#D9786E")
			if stand in ["rust", "knipper", "kijkL", "kijkR"]: for x in range(3, 8): z.call(x + kop * 2, 3, "#F6CE62")
		6: for q: Array in [[4, -1], [5, -1], [6, -1], [4, -2], [6, -2], [5, -3]]: z.call(q[0] + kop, q[1], "#7E7A8C" if q[0] != 6 else "#67637A")
	var uit := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.0:
			uit.set_pixel(x, y, k)
			continue
		for o: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT]:
			var w := Vector2i(x, y) + o
			if w.x < 0 or w.y < 0 or w.x >= img.get_width() or w.y >= img.get_height() or img.get_pixelv(w).a == 0.0: continue
			var b := img.get_pixelv(w)
			uit.set_pixel(x, y, Color(b.r * 0.50, b.g * 0.44, b.b * 0.50))
			break
	return Art.Plaat.new(uit, -M - 5, -M - 9)

static func dingen() -> Dictionary:
	var d := {}
	for n in range(1, 7): for h: String in STANDEN: d["mus%d_klein/%s" % [n, h]] = plaat.bind(n, h)
	return d
