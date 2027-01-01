# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 17: een mannetje dat laat zien wat er staat: blij boos bang sip moe ziek gil huil gek koud warm haar kuif. Hij is dezelfde als bij neus, mond, lip en tong.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"blij": blij, "boos": boos, "bang": bang, "sip": sip, "moe": moe, "ziek": ziek, "gil": gil, "huil": huil, "gek": gek, "koud": koud, "warm": warm,
	"haar": haar, "kuif": kuif}

const ROOD_HUID := [Color("#FFD9CE"), Color("#F9BBAF"), Color("#EE9A90"), Color("#D67C78"), Color("#B46068"), Color("#8E4C58")]
const M := Vector3(0, 24, 8)                    ## het midden van zijn gezicht: daarvandaan tellen ogen, neus en mond in pixels

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

## De kop, met oren, een neus en drie haartjes. `h` is zijn huid.
static func _man(k: Klei, h: Array = R.HUID, haartjes := true) -> void:
	k.groep = 1
	k.bol(V(0, 23, -4), V(19, 21, 14), h, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		k.bol(V(s * 18.0, 24, -5), V(3.6, 5.4, 3.0), h, 2)
	k.groep = 3
	k.bol(V(0, 26.0, 10), V(3.2, 2.8, 3.0), h, 2)
	if haartjes: for q: Array in [[-3, 5], [0, 7], [3.4, 5]]: k.lijn(V(q[0] * 0.5, 43, -4), V(q[0] * 1.6, 43 + q[1], -4), R.BRUIN[4])

## Ogen: open, blij, dicht, wijd, moe, knijp. En wenkbrauwen: boos of sip.
static func _ogen(k: Klei, soort: String, wenk := "") -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 7.4 + 0.5
		match soort:
			"open": k.op(M, x, 7.0, [".XX.", "XXoX", "XXXX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
			"blij": k.op(M, x, 7.4, ["..XX..", ".X..X.", "X....X"], {"X": Klei.OOG})
			"dicht": k.op(M, x, 6.0, ["X....X", ".XXXX."], {"X": Klei.OOG})
			"wijd": k.op(M, x, 8.0, ["..www..", ".wwwww.", "wwwwwww", "wwwXwww", "wwwXwww", "wwwwwww", ".wwwww.", "..www.."], {"X": Klei.OOG, "w": Color.WHITE})
			"moe": k.op(M, x, 6.6, ["hhhhhh", "XXXXXX", ".XXXX.", ".XXXX.", "......", ".dddd."], {"X": Klei.OOG, "h": R.HUID[2], "d": R.HUID[3]})
			"knijp": k.op(M, x, 7.0, ["XX...", "..XX.", "....X", "..XX.", "XX..."] if s < 0 else ["...XX", ".XX..", "X....", ".XX..", "...XX"], {"X": Klei.OOG})
		if wenk == "boos": k.op(M, x, 13.0, ["XX....", "XXXX..", "..XXXX", "....XX"] if s < 0 else ["....XX", "..XXXX", "XXXX..", "XX...."], {"X": R.BRUIN[4]})
		elif wenk == "sip": k.op(M, x, 14.0, ["....XX", "..XXX.", "XXX..."] if s < 0 else ["XX....", ".XXX..", "...XXX"], {"X": R.BRUIN[4]})

static func _blos(k: Klei) -> void: for s: float in [-1.0, 1.0]: k.op(M, s * 13.0 + 0.5, -1.0, ["rrrr", "rrrr"], {"r": P.ROZE[1]})

static func _druppel(k: Klei, q: Vector3, s := 1.0) -> void:
	k.groep = 7
	k.bol(q, V(2.0, 2.2, 1.6) * s, P.WATER, 3, 0.8)
	k.staf(q + V(0, 1.4, 0) * s, q + V(-0.4, 5.0, 0) * s, 1.3 * s, 0.3, P.WATER, 3, 0.8)

static func blij() -> Object:
	var k := Klei.new()
	_man(k)
	_ogen(k, "blij")
	_blos(k)
	k.op(M, 0.5, -7.4, ["XXXXXXXXXXXXXX", "XwwwwwwwwwwwwX", ".XwwwwwwwwwwX.", "..XXrrrrrrXX..", "....XXXXXX...."], {"X": R.INKT[4], "w": Color.WHITE, "r": P.ROZE[3]})
	for q: Array in [[-24, 40], [24, 42], [-27, 27], [27, 28]]: k.pix(V(q[0], q[1], 0), ["..y..", "..y..", "yyyyy", "..y..", "..y.."] if absf(q[0]) < 26 else [".y.", "yyy", ".y."], {"y": R.GOUD[2]}, true)
	return k.plaat()

static func boos() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	_man(k, ROOD_HUID)
	_ogen(k, "open", "boos")
	k.op(M, 0.5, -8.0, ["..XXXXXXXX..", ".XwwXwwXwwX.", "XwwwXwwXwwwX", "XXXXXXXXXXXX", "XwwwXwwXwwwX", ".XXXXXXXXXX."], {"X": R.INKT[4], "w": Color.WHITE})
	# er komt stoom uit zijn oren
	for s: float in [-1.0, 1.0]:
		k.groep = 8
		for q: Array in [[24, 27, 2.6], [27.4, 31, 3.2], [25.6, 36, 2.6]]: k.bol(V(s * q[0], q[1], -5), Vector3.ONE * q[2], R.WIT, 1, 1.0).los = true
	return k.plaat()

static func bang() -> Object:
	var k := Klei.new()
	_man(k, R.HUID, false)
	for i in 7: k.lijn(V(-7.5 + i * 2.5, 42.4, -4), V(-9.0 + i * 3.0, 51 - absf(i - 3) * 1.0, -4), R.BRUIN[4])
	_ogen(k, "wijd", "sip")
	k.op(M, 0.5, -8.6, ["..XX...XX...", ".X..X.X..X.X", "X....X....X."], {"X": R.INKT[4]})
	_druppel(k, V(15, 33, 5))
	# twee handen bij zijn mond
	for s: float in [-1.0, 1.0]:
		k.groep = 8
		for i in 3: k.staf(V(s * (8.0 + i * 3.0), 6.4, 13 - i * 0.6), V(s * (7.4 + i * 3.2), 12.4, 12 - i * 0.6), 1.7, 1.6, R.HUID, 1)
		k.bol(V(s * 11.4, 5.0, 12), V(5.0, 3.6, 3.6), R.HUID, 1, 0.8)
	return k.plaat()

static func sip() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	_man(k)
	_ogen(k, "open", "sip")
	k.op(M, 0.5, -8.0, ["..XXXXXX..", ".X......X.", "X........X"], {"X": R.INKT[4]})
	# een eigen regenwolkje boven zijn hoofd
	k.groep = 8
	for q: Array in [[-9, 58, 5.4], [-1, 61, 6.4], [8, 58.6, 5.8], [0, 57, 5.4]]: k.bol(V(q[0], q[1], 0), V(q[2], q[2] * 0.84, q[2]), P.STEEN, 3, 1.2).los = true
	for q: Array in [[-9, 50], [0, 51.4], [9, 50]]: k.pix(V(q[0], q[1], 0), ["b", "b", "b"], {"b": P.WATER[4]}, true)
	return k.plaat()

static func moe() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	_man(k)
	_ogen(k, "moe")
	# hij gaapt, met een hand ervoor, en de maan is al op
	k.op(M, -0.5, -7.6, [".XXXXXX.", "XXXXXXXX", "XXXXXXXX", "XXrrrrXX", ".XrrrrX.", "..XXXX.."], {"X": R.INKT[4], "r": P.ROZE[3]})
	k.groep = 8
	k.bol(V(13, 11, 12), V(5.0, 5.0, 3.6), R.HUID, 1)
	for i in 3: k.staf(V(10 + i * 2.6, 14, 13), V(7.4 + i * 2.8, 18, 13), 1.6, 1.5, R.HUID, 1)
	k.groep = 9
	var o: Array = []
	for i in 13: o.append([cos(deg_to_rad(60.0 + i * 20.0)) * 7.6, sin(deg_to_rad(60.0 + i * 20.0)) * 7.6])
	for i in 9: o.append([2.6 + cos(deg_to_rad(286.0 - i * 26.5)) * 6.0, sin(deg_to_rad(286.0 - i * 26.5)) * 6.0])
	k.plank(o, 1.8, R.GOUD, 1, 1.0, V(19, 50, -4), V(0, 0, -14))
	k.vormen[-1].los = true
	for q: Array in [[-15, 52], [3, 57]]: k.pix(V(q[0], q[1], -4), ["..y..", "yyyyy", ".yyy.", ".y.y."], {"y": R.GOUD[2]}, true)
	return k.plaat()

static func ziek() -> Object:
	var k := Klei.new()
	var bleek := [Color("#F4F3D2"), Color("#E3E6BC"), Color("#CCD4A2"), Color("#AEBB88"), Color("#8E9B74"), Color("#6F7C64")]
	_man(k, bleek)
	_ogen(k, "moe", "sip")
	k.op(M, -1.5, -8.4, ["XXX..XXX..", "...XX...XX"], {"X": R.INKT[4]})
	# een thermometer, een ijszak op zijn hoofd en een das om
	k.groep = 8
	k.staf(V(4, 15.4, 12), V(18, 20, 15), 1.3, 1.5, R.WIT, 1)
	k.vormen[-1].verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if l.x < 12.0 and l.y > 15.4 else null
	k.groep = 9
	k.bol(V(0, 46, -4), V(11, 6.0, 9.0), P.BLAUW, 1).glans = 1.0
	k.bus(V(0, 52, -4), 1.6, 3.9, 4.6, P.BLAUW, 3, 0.6)
	k.groep = 10
	k.ring(V(0, 4.0, 0), 11.6, 4.0, R.ROOD, 2).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(atan2(l.z, l.x) * 3.2, 1.6) < 0.5 else null
	return k.plaat()

static func gil() -> Object:
	var k := Klei.new()
	_man(k, ROOD_HUID)
	_ogen(k, "knijp", "boos")
	k.op(M, 0.5, -9.0, ["....XXXXXX....", "..XXwwwwwwXX..", ".XXwwwwwwwwXX.", ".XXXXXXXXXXXX.", "XXXXXXXXXXXXXX", "XXXXXXXXXXXXXX", "XXXXrrrrrrXXXX", ".XXrrrrrrrrXX.", "..XrrrrrrrrX..", "....XXXXXX...."], {"X": R.INKT[4], "w": Color.WHITE, "r": P.ROZE[3]})
	for s: float in [-1.0, 1.0]:
		var v := {"X": R.ROOD[2]}
		k.pix(V(s * 27, 20, 6), ["X...", ".XX.", "...X"] if s > 0 else ["...X", ".XX.", "X..."], v, true)
		k.pix(V(s * 29, 12, 6), ["XXXX"], v, true)
		k.pix(V(s * 27, 4, 6), ["...X", ".XX.", "X..."] if s > 0 else ["X...", ".XX.", "...X"], v, true)
	return k.plaat()

static func huil() -> Object:
	var k := Klei.new()
	_man(k)
	_ogen(k, "dicht", "sip")
	k.op(M, 0.5, -8.6, ["...XXXXXX...", ".XXXXXXXXXX.", "XXXrrrrrrXXX", "XXrrrrrrrrXX", ".X........X."], {"X": R.INKT[4], "r": P.ROZE[3]})
	# twee stralen tranen, en een plasje
	for s: float in [-1.0, 1.0]:
		k.groep = 7
		k.slang(Klei.bocht([V(s * 9, 28, 9), V(s * 15, 25, 10), V(s * 21, 15, 10), V(s * 23, 3, 9)], 4), [1.3, 1.6, 1.8, 2.0, 2.0, 2.0, 2.0, 1.9, 1.8, 1.7, 1.6, 1.5, 1.4], P.WATER, 2, 0.5)
		k.groep = 8
		k.bol(V(s * 22, 0.4, 9), V(7.4, 1.4, 4.6), P.WATER, 3)
	return k.plaat()

static func gek() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	_man(k, R.HUID, false)
	# een groot oog, een klein oog, zijn tong opzij, en een vergiet op
	k.op(M, -7.5, 7.6, ["..www..", ".wwwww.", "wwwwwww", "wwwwXXw", "wwwwXXw", "wwwwwww", ".wwwww.", "..www.."], {"X": Klei.OOG, "w": Color.WHITE})
	k.op(M, 8.5, 6.6, [".ww.", "wXXw", "wXXw", ".ww."], {"X": Klei.OOG, "w": Color.WHITE})
	k.op(M, 8.5, 12.4, ["..XXX", "XXX.."], {"X": R.BRUIN[4]})
	_blos(k)
	k.op(M, 0.5, -6.6, ["X............X", ".X..........X.", "..XXXXXXXXXX.."], {"X": R.INKT[4]})
	k.groep = 6
	k.slang([V(5.6, 12.4, 11), V(8, 7.0, 13)], [3.2, 3.9], P.ROZE, 2)
	k.groep = 9
	k.bol(V(0, 40, -4), V(17.4, 15, 15), R.METAAL, 2).verf = func(_l: Vector3, q: Vector2i) -> int: return 2 if posmod(q.x, 5) < 2 and posmod(q.y, 5) < 2 else 0
	k.doos(V(0, 20, 0), V(40, 19.4, 40), R.METAAL, 3, 0.1).weg = true
	k.ring(V(0, 40, -4), 17.0, 1.7, R.METAAL, 2)
	for s: float in [-1.0, 1.0]: k.slang(Klei.bocht([V(s * 17, 41, -4), V(s * 23, 42, -3), V(s * 22, 37, -3), V(s * 17, 38, -4)], 3), 1.2, R.METAAL, 3, 0.2)
	return k.plaat()

static func koud() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	var blauw := [Color("#F2F4FA"), Color("#DDE3F2"), Color("#C3CCE4"), Color("#A3AECD"), Color("#828DB0"), Color("#646E92")]
	_man(k, blauw, false)
	_ogen(k, "open", "sip")
	k.op(M, 0.5, -8.0, ["XXXXXXXXXXXX", "XwwXwXwwXwwX", "XXXXXXXXXXXX", "XwXwwXwwXwwX", "XXXXXXXXXXXX"], {"X": R.INKT[4], "w": Color.WHITE})
	k.op(M, 0.5, 1.0, ["rr"], {"r": R.ROOD[1]})
	# muts en das, en sneeuwvlokken
	k.groep = 9
	k.bol(V(0, 40, -4), V(17, 15, 14.6), P.LILA, 3).verf = func(l: Vector3) -> Variant: return [R.GOUD, 2] if l.y > 6.0 and l.y < 9.0 else null
	k.doos(V(0, 20, 0), V(40, 19.4, 40), P.LILA, 3, 0.1).weg = true
	k.bus(V(0, 41, -4), 2.9, 18.0, 17.4, R.GOUD, 2, 2.0).verf = func(l: Vector3) -> int: return 1 if fposmod(atan2(l.z, l.x) / TAU * 26.0, 1.0) < 0.4 else 0
	k.groep = 10
	k.bol(V(0, 57, -4), V(4.6, 4.4, 4.6), R.GOUD, 1)
	k.groep = 11
	k.ring(V(0, 4.0, 0), 11.6, 4.0, P.LILA, 3)
	for q: Array in [[-26, 46], [25, 50], [-28, 22], [28, 26]]: k.pix(V(q[0], q[1], 0), ["..w..", "w.w.w", ".www.", "w.w.w", "..w.."], {"w": P.WATER[1]}, true)
	return k.plaat()

static func warm() -> Object:
	var k := Klei.new()
	k.maat = 0.87
	_man(k, ROOD_HUID)
	_ogen(k, "dicht")
	k.op(M, 0.5, -7.4, [".XXXXXX.", "XXXXXXXX", "XXrrrrXX", ".XrrrrX.", "..rrrr..", "..rrrr.."], {"X": R.INKT[4], "r": P.ROZE[2]})
	_druppel(k, V(-13, 34, 6))
	_druppel(k, V(14, 31, 6))
	_druppel(k, V(-16, 21, 7), 0.8)
	# een zon vlak boven hem
	k.groep = 8
	for i in 9:
		var h := TAU * i / 9.0
		k.staf(V(19 + cos(h) * 8.0, 56 + sin(h) * 8.0, -6), V(19 + cos(h) * 11.6, 56 + sin(h) * 11.6, -6), 1.6, 0.9, R.ORANJE, 1).los = true
	k.bol(V(19, 56, -6), V(7.4, 7.4, 4.4), R.GOUD, 2).los = true
	return k.plaat()

static func haar() -> Object:
	var k := Klei.new()
	k.maat = 0.81
	_man(k, R.HUID, false)
	_ogen(k, "blij")
	_blos(k)
	k.op(M, 0.5, -6.6, ["X........X", ".X......X.", "..XXXXXX.."], {"X": R.INKT[4]})
	# een enorme bos krullen
	k.groep = 9
	var n := 0
	for q: Array in [[0, 52, -4, 11], [-12, 49, -5, 10], [12, 49, -5, 10], [-20, 39, -7, 9.4], [20, 39, -7, 9.4], [-22, 27, -9, 8.4], [22, 27, -9, 8.4], [-7, 46, 5, 6.6], [6, 46, 5, 6.6], [-14, 42, 4, 6.0], [14, 42, 4, 6.0], [-20, 17, -10, 6.6], [20, 17, -10, 6.6]]:
		k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], R.ORANJE, 3, 0.6).verf = func(l: Vector3) -> int: return 1 if fposmod(Vector2(l.x, l.y).length() + atan2(l.y, l.x) * 0.7, 4.4) < 1.3 else 0
		n += 1
	return k.plaat()

static func kuif() -> Object:
	var k := Klei.new()
	k.maat = 0.9
	_man(k, R.HUID, false)
	_ogen(k, "open")
	_blos(k)
	k.op(M, 1.5, -6.6, [".........X", "........X.", "XXXXXXXX.."], {"X": R.INKT[4]})
	# een hoge kuif die naar voren rolt
	k.groep = 9
	k.bol(V(0, 40, -8), V(17.6, 9.0, 12), R.BRUIN, 4)
	k.doos(V(0, 22, 4), V(40, 15, 40), R.BRUIN, 4, 0.1).weg = true
	k.slang(Klei.bocht([V(-10, 41, 2), V(-9, 52, 2), V(2, 58, 4), V(12, 52, 7), V(8, 45, 9)], 3), [6.4, 7.0, 7.6, 8.0, 8.2, 8.2, 8.0, 7.4, 6.6, 5.6, 4.6, 3.6, 2.4], R.BRUIN, 4, 1.4)
	for w in k.vormen.slice(-12): w.verf = func(l: Vector3) -> int: return -1 if fposmod(l.x * 0.5 + l.y * 0.9 + l.z * 0.3, 5.0) < 1.3 else 0
	return k.plaat()
