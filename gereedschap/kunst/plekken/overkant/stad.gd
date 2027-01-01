# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De stad aan de andere kant van het water: Monding zoals je haar van de overkant ziet. Alles wat je op de andere plekken van dichtbij kent staat erin: het hotel met
## zijn koepel, de gracht met het bruggetje, het schip aan het marktplein, het havenkantoor, de drukkerij met haar ronde raam, en de pontkade met de snackbar en de vuurtoren.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const G := preload("res://plekken/gracht/gevels.gd")
const Ver := preload("res://plekken/pontkade/ver.gd")

const B := 270
const VOET := 74                          ## de waterlijn, op het vel van 270 x 76
const NEVEL := Color("#DED9CC")

## Gewone huizen, van links naar rechts: [x, breed, hoog, muur, dak, top].
const HUIZEN := [[0, 13, 23, 1, 0, "trap"], [13, 11, 26, 0, 1, "klok"], [24, 12, 21, 2, 0, "tuit"], [36, 11, 25, 3, 1, "trap"], [47, 9, 19, 0, 0, "tuit"],
	[108, 13, 27, 1, 1, "tuit"], [121, 11, 23, 0, 1, "klok"], [132, 13, 25, 2, 0, "trap"], [194, 10, 20, 3, 0, "tuit"], [204, 11, 23, 0, 1, "klok"]]
const ACHTER := [[6, 16, 31], [30, 18, 34], [52, 14, 29], [104, 20, 33], [126, 16, 36], [146, 18, 27], [178, 22, 30], [200, 14, 28]]

static var _lampen: Array = []            ## waar een raam brandt: daar hoort een streep licht op het water bij

static func lampen() -> Array: return _lampen

static func teken(nacht: bool) -> Image:
	var img := Image.create_empty(B, VOET + 2, false, Image.FORMAT_RGBA8)
	_lampen = []
	var zet := func(x: int, y: int, k: Color, mist := 0.16) -> void:
		if x >= 0 and x < B and VOET - y >= 0 and VOET - y < VOET + 2: img.set_pixel(x, VOET - y, k.lerp(NEVEL, mist))
	var licht := func(x: int, y: int, k: Color) -> void:
		if x >= 0 and x < B: img.set_pixel(x, VOET - y, k)
	var raam := func(x: int, y: int, z: int) -> void:
		for j in 2:
			if nacht and Ruis.punt(x, y, z) < 0.55:
				licht.call(x, y + j, Palet.LICHT if j else Palet.LICHT_D)
				if j == 0: _lampen.append([x, y])
			else: zet.call(x, y + j, Color("#7F93A8") if j else Color("#9DB2C2"))
	# achteraan: daken in de nevel, een kerktoren, en masten
	for q: Array in ACHTER:
		for x in q[1]:
			var top: int = q[2] - absi(x - q[1] / 2) * 2 / 3
			for y in top: zet.call(q[0] + x, y, (Palet.DAKPAN[2] if x > q[1] / 2 else Palet.DAKPAN[3]) if q[0] % 4 else (G.LEI[1] if x > q[1] / 2 else G.LEI[2]), 0.52)
	for y in 64:                                                              # de kerk
		var half := 4 if y < 42 else maxi(0, 4 - (y - 42) / 5)
		for x in range(-half, half + 1): zet.call(88 + x, y, (G.OKER_STEEN[1] if x > -1 else G.OKER_STEEN[2]) if y < 42 else (G.LEI[1] if x > 0 else G.LEI[3]), 0.42)
	for y in range(30, 34): for x in range(-1, 2): zet.call(88 + x, y, Color("#8D97AE"), 0.3)
	for q: Array in [[63, 46, 4], [150, 58, 6], [164, 50, 5], [222, 40, 4]]:
		for y in range(0, q[1]): zet.call(q[0], y, Palet.HOUT[4], 0.25)
		for i in range(-q[2], q[2] + 1):
			zet.call(q[0] + i, q[1] - 8, Palet.HOUT[4], 0.35)
			if absi(i) < q[2] - 1: zet.call(q[0] + i, q[1] - 17, Palet.HOUT[4], 0.35)
		for y in range(0, 26, 2): for s: int in [-1, 1]: zet.call(q[0] + s * y / 3, q[1] - y, Palet.HOUT[4], 0.55)
	# de gevels aan het water
	for i in HUIZEN.size():
		var q: Array = HUIZEN[i]
		var m: Array = [G.ROOD_STEEN, G.BRUIN_STEEN, G.OKER_STEEN, G.IVOOR][q[3]]
		var d: Array = [Palet.DAKPAN, G.LEI][q[4]]
		for x in q[1]:
			var r := mini(x, q[1] - 1 - x)
			var bij: int = {"trap": mini(r / 2, 2) * 3, "klok": 0 if r < 1 else mini(8, 3 + r * 2), "tuit": r + 1}[q[5]]
			for y in range(q[2] - 2, q[2] + 9):                                # het dak achter de gevel
				if y < q[2] + 6 - absi(x - q[1] / 2) / 2: zet.call(q[0] + x + 2, y, d[2] if x > q[1] / 2 else d[3])
			for y in q[2] + bij: zet.call(q[0] + x, y, m[1] if x > 1 else m[2])
			zet.call(q[0] + x, q[2] + bij, Palet.WITHOUT[0], 0.1)
			zet.call(q[0] + x, q[2] + bij - 1, Palet.WITHOUT[1], 0.1)
		for y: int in [3, 9, 15]: if y < q[2] - 3: for x in range(2, q[1] - 2, 3): raam.call(q[0] + x, y, i)
		raam.call(q[0] + q[1] / 2, q[2] + 1, 40)
	# het hotel, met zijn leien dak, de koepel op de hoek en de vlaggen
	for x in 45:
		for y in 25: zet.call(58 + x, y, G.IVOOR[1] if x > 2 and y not in [7, 16] else G.IVOOR[2], 0.10)
		for y in range(25, 35): if x > (y - 25) / 2 and x < 44 - (y - 25) / 2: zet.call(58 + x, y, G.LEI[1] if x % 9 and y % 3 else G.LEI[2])
		zet.call(58 + x, 25, Palet.WITHOUT[0], 0.05)
	for x in range(3, 43, 4): for y: int in [2, 10, 19]: raam.call(58 + x, y, 9)
	for x in range(8, 38, 8): raam.call(58 + x, 28, 11)
	for y in 14:
		var half := 4 if y < 5 else int(4.4 * sqrt(maxf(0.0, 1.0 - pow((y - 5) / 8.0, 2.0))))
		for x in range(-half, half + 1): zet.call(97 + x, 31 + y, G.IVOOR[1] if y < 5 else (G.KOPER[1] if x > 0 else G.KOPER[2]), 0.08)
	for y in 4: zet.call(97, 45 + y, Palet.GEEL[3], 0.0)
	for x in range(20, 27): for y in range(5, 8): zet.call(58 + x, y, G.BORDEAUX[2], 0.06)        # de luifel
	# de mond van de gracht, met het bruggetje
	for x in range(103, 109):
		for y in range(0, 7): zet.call(x, y, Color("#6E8C9A") if y < 4 else G.OKER_STEEN[2])
		zet.call(x, 8, G.IJZER[1])
	# het schip aan het marktplein: een donkere romp en bruine zeilen
	for x in 31:
		var op := 2 if x < 3 or x > 27 else 0
		for y in range(0, 4 + op): zet.call(146 + x, y, Color("#3C5378") if y else Color("#6A4A52"), 0.10)
		zet.call(146 + x, 4 + op, Palet.WITHOUT[1], 0.05)
	for m: int in [154, 166]:
		for y in range(5, 40): zet.call(m, y, Palet.HOUT[4], 0.10)
		for x in range(1, 9): for y in range(8, 10): zet.call(m + x, y + x / 5, Color("#A3655A"), 0.08)
		for x in 5: zet.call(m - 1 - x, 39 - x / 3, G.BORDEAUX[2] if m == 154 else Palet.GEEL[3], 0.0)
	# het havenkantoor
	for y in 50:
		var half := 5 if y < 32 else (7 if y < 34 else (4 if y < 42 else 6 - (y - 42)))
		for x in range(-half, half + 1):
			var k: Color = G.ROOD_STEEN[1] if x > -3 else G.ROOD_STEEN[2]
			if y % 7 == 3: k = Palet.WITHOUT[1]
			if y >= 32: k = Palet.WITHOUT[1] if y < 34 else (Color("#A9C4D2") if y < 42 else (G.KOPER[1] if x > 0 else G.KOPER[2]))
			zet.call(183 + x, y, k, 0.10)
			if y in range(35, 41) and absi(x) in [1, 2, 3]: if nacht: licht.call(183 + x, y, Palet.LICHT)
	for y in range(49, 55): zet.call(183, y, G.IJZER[2], 0.05)
	for x in range(-3, 4): zet.call(183 + x, 54, Palet.GEEL[3], 0.0)
	for y: int in [5, 12, 19, 26]: for x: int in [-2, 2]: raam.call(183 + x, y, 21)
	if nacht: _lampen.append([183, 37]); _lampen.append([182, 37]); _lampen.append([184, 37])
	# de drukkerij: een groot schuin dak met een rond raam, en een schoorsteen
	for x in 20:
		for y in range(0, 12): zet.call(214 + x, y, G.ROOD_STEEN[2] if x > 1 else G.ROOD_STEEN[3], 0.10)
		for y in range(12, 24): if x >= (y - 12) / 2 and x < 20 - (y - 12) / 2: zet.call(214 + x, y, G.LEI[2] if y % 3 else G.LEI[3], 0.12)
	for y in range(-2, 3): for x in range(-2, 3):
		var ver := Vector2(x, y).length()
		if ver < 1.9 and nacht: licht.call(224 + x, 17 + y, Palet.LICHT)
		elif ver < 2.6: zet.call(224 + x, 17 + y, Palet.WITHOUT[0] if ver > 1.9 else Color("#9DB2C2"), 0.0)
	if nacht: _lampen.append([224, 17])
	for y in range(12, 34): for x in 3: zet.call(229 + x, y, G.ROOD_STEEN[2] if x else G.ROOD_STEEN[3], 0.10)
	for x in range(2, 18, 4): raam.call(214 + x, 4, 31)
	# de pontkade: de snackbar met zijn puntzak, en de ronde pont
	for x in 11:
		for y in range(3, 9): zet.call(238 + x, y, Color("#E7A892") if x % 4 < 2 else Color("#F5D5C4"), 0.06)
		zet.call(238 + x, 9, Color("#4E6A92") if x % 2 else Palet.WITHOUT[0], 0.05)
	for y in range(10, 16): for x in range(-1, 2): zet.call(243 + x, y, Palet.WITHOUT[0] if y < 13 else Palet.GEEL[2], 0.0)
	if nacht:
		for x in range(240, 247): licht.call(x, 5, Palet.LICHT_D)
		_lampen.append([243, 5])
	for x in range(-7, 8): for y in range(0, 4): if absi(x) < 7 - (2 if y == 0 else 0): zet.call(258 + x, y, Palet.HOUT[1] if y > 2 else (Color("#DFA951") if y else Color("#873E4C")), 0.05)
	for x in range(-3, 4): for y in range(4, 10): zet.call(258 + x, y, Palet.WITHOUT[0] if y < 8 else Color("#F2C873"), 0.05)
	# de kademuur
	for x in B:
		if x in range(103, 109): continue
		for y in range(0, 2): zet.call(x, y, Palet.STEEN[2] if y else Palet.STEEN[4], 0.12)
	return img

## Het water van de rivier: lange platte strepen. Dichtbij breder en donkerder.
static func rivier(x: int, y: int, einder: int) -> Color:
	var diep := y - einder
	var t := 2.0 + 3.4 * pow(clampf(diep / 130.0, 0.0, 1.0), 0.7)
	var schaal := 1.0 + diep * 0.032
	t += (Ruis.vlek(x / schaal + 20.0, diep * 5.0 / schaal, 19.0, 7) - 0.5) * 1.6
	t += (Ruis.vlek(x / schaal + 50.0, diep * 9.0 / schaal, 9.0, 5) - 0.5) * 0.9
	var breed := 4 + diep / 8
	var s := floori((x + Ruis.heel(y, 1, 3) % 97) / float(breed))
	var golf := Ruis.punt(s, y, 8)
	if golf > 0.965: t -= 1.8
	elif golf > 0.90: t -= 0.8
	elif golf < 0.07: t += 0.9
	return Ver.ZEE[clampi(int(t), 1, 7)]
