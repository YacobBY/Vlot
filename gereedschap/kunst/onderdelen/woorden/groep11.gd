# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 11, leeswoorden van groep 3: boog boor glas goud heg hout knoop koets loep lijm pup reep rits rob snoep soes spel thee troon wol zand friet paraplu vlieger schep strik.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"boog": boog, "boor": boor, "glas": glas, "goud": goud, "heg": heg, "hout": hout, "knoop": knoop, "koets": koets, "loep": loep, "lijm": lijm, "pup": pup,
	"reep": reep, "rits": rits, "zeehond": rob, "snoep": snoep, "soes": soes, "spel": spel, "thee": thee, "troon": troon, "wol": wol, "zand": zand, "friet": friet, "paraplu": paraplu,
	"vlieger": vlieger, "schep": schep, "strik": strik}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func boog() -> Object:
	var k := Klei.new()
	k.stel(V(0, 24, 0), V(-24, 0, -32))
	# een boog van hout met een pees, en een pijl erop
	k.groep = 1
	k.slang(Klei.bocht([V(-3, 27, 0), V(-5, 23, 0), V(3, 15, 0), V(8, 0, 0), V(3, -15, 0), V(-5, -23, 0), V(-3, -27, 0)], 3), [1.1, 1.3, 1.5, 1.6, 1.8, 2.0, 2.1, 2.2, 2.3, 2.3, 2.2, 2.1, 2.0, 1.8, 1.6, 1.5, 1.3, 1.2, 1.1], P.HOUT, 4, 0.4)
	k.groep = 2
	k.staf(V(8, 4, 0), V(8, -4, 0), 3.0, 3.0, R.ROOD, 2)
	k.groep = 3
	for s: float in [-1.0, 1.0]: k.staf(V(-4.6, s * 24, 0.6), V(-13, 0, 0.6), 0.55, 0.55, R.WIT, 2)
	k.groep = 4
	k.staf(V(-13, 0, 2.6), V(19, 0, 2.6), 1.1, 1.1, P.HOUT, 1)
	k.plank([[27, 0], [18, 4.4], [19.6, 0], [18, -4.4]], 1.3, R.METAAL, 2, 0.6, V(0, 0, 2.6))
	for s: float in [-1.0, 1.0]: k.plank([[-6, s * 0.8], [-10, s * 4.6], [-16, s * 4.8], [-13, s * 0.8]], 0.8, P.BLAUW, 2, 0.4, V(0, 0, 2.6))
	return k.plaat()

static func boor() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.stel(V(-2, 0, 0), V(0, -20, 0))
	var g := R.GOUD
	# een boormachine: lijf, handvat, accu, en een draaiende boor
	k.groep = 1
	k.slang([V(-9, 24, 0), V(-12, 9, 0)], [5.6, 4.8], R.INKT, 3, 1.0)
	k.groep = 2
	k.doos(V(-11, 4.4, 0), V(8.4, 4.2, 5.8), g, 3, 1.6)
	k.groep = 3
	k.bus(V(-3, 31, 0), 14.0, 8.6, 7.4, g, 2, 3.0, V(0, 0, -90)).verf = func(l: Vector3) -> Variant:
		if l.y > 9.6: return [R.INKT, 2]
		return [R.INKT, 2] if absf(fposmod(l.y + 14.0, 3.0) - 1.4) < 0.6 and l.y < -6.0 and absf(l.x) < 4.0 else null
	k.vormen[-1].glans = 1.0
	k.groep = 4
	k.bus(V(14.6, 31, 0), 4.6, 5.0, 3.0, R.METAAL, 3, 0.8, V(0, 0, -90))
	k.groep = 5
	k.staf(V(19, 31, 0), V(33, 31, 0), 1.6, 1.0, R.METAAL, 2)
	for i in 4: k.staf(V(21 + i * 3.2, 32.6, 0.8), V(22.4 + i * 3.2, 29.4, 0.8), 0.9, 0.9, R.METAAL, 4)
	k.groep = 6
	k.doos(V(-3.0, 21.6, 0), V(1.7, 2.8, 2.0), R.ROOD, 2, 0.9)
	return k.plaat()

static func glas() -> Object:
	var k := Klei.new()
	var w := k.bus(V(0, 18, 0), 18.0, 10.0, 13.6, P.WATER, 0, 1.6)
	w.glans = 2.0
	w.verf = func(l: Vector3) -> Variant:
		if l.y < -14.6: return [P.WATER, 1]
		if l.y < 3.0: return [P.WATER, 2 if l.y < 2.0 else 1]
		return [R.WIT, 1] if absf(l.x + 6.0 - l.y * 0.1) < 0.9 else null
	k.bus(V(0, 29, 0), 8.0, 10.8, 12.4, P.WATER, 1, 0.4).weg = true
	k.bus(V(0, 20.4, 0), 0.9, 10.9, 11.2, P.WATER, 2, 0.3).verf = func(l: Vector3) -> int: return -1 if absf(Vector2(l.x, l.z).length() - 6.0) < 0.7 else 0
	k.pix(V(-7.4, 12, 9), ["w", "w", "w", "w", "w"], {"w": R.WIT[1]})
	return k.plaat()

static func goud() -> Object:
	var k := Klei.new()
	k.draai(-34)
	var g := R.GOUD
	var n := 0
	# drie staven goud op elkaar
	for q: Array in [[0, 0, -8.4], [0, 0, 8.4], [0, 11, 0]]:
		k.groep = n
		n += 1
		k.T = Transform3D(Basis(Vector3.UP, deg_to_rad(-34)), Vector3.ZERO) * Transform3D(Basis(Vector3.UP, PI / 2.0), V(q[0], q[1], q[2]))
		k.plank([[-7.8, 0], [-5.4, 10], [5.4, 10], [7.8, 0]], 17, g, 2, 0.9)
		k.vormen[-1].glans = 2.0
		k.vormen[-1].verf = func(l: Vector3) -> int: return 1 if absf(maxf(absf(l.x) - 3.0, absf(l.z) - 12.4) + 0.4) < 0.5 and l.y > 9.4 else 0
	k.T = Transform3D.IDENTITY
	k.pix(V(17, 32, 0), ["..w..", "..w..", "wwwww", "..w..", "..w.."], {}, true)
	k.pix(V(-19, 28, 0), [".w.", "www", ".w."], {}, true)
	return k.plaat()

static func heg() -> Object:
	var k := Klei.new()
	k.draai(-28)
	k.doos(V(0, 15, 0), V(24, 14, 8), P.LOOF, 3, 4.0).verf = R.blaadjes(5, 2.2)
	for i in 9: k.bol(V(-21 + i * 5.2, 27.4 + 1.2 * sin(i * 2.3), 1.0 * cos(i * 1.7)), V(5.0, 3.6, 7.6), P.LOOF, 2, 1.0).verf = R.blaadjes(20 + i, 2.2)
	for i in 6: k.bol(V(-19 + i * 7.6, 12 + 7.0 * (i % 2), 7.4), V(5.4, 5.0, 2.6), P.LOOF, 2, 1.0).verf = R.blaadjes(40 + i, 2.2)
	k.groep = 1
	for q: Array in [[-13, 18, 10.4], [3, 10, 10.6], [14, 20, 10.0], [-4, 23, 9.6]]: k.bol(V(q[0], q[1], q[2]), V(1.5, 1.5, 1.2), P.ROZE, 1)
	return k.plaat()

static func hout() -> Object:
	var k := Klei.new()
	k.draai(-30)
	var n := 0
	for q: Array in [[-8.6, 7.4, 7.6], [7.6, 7.0, 7.0], [-0.4, 20.0, 7.4]]:
		k.groep = n
		n += 1
		k.bus(V(0, q[1], q[0]), 20.0, q[2], q[2] * 0.96, P.HOUT, 4, 0.7, V(0, 0, 90)).verf = func(l: Vector3) -> Variant:
			if absf(l.y) > 19.0:
				var d := Vector2(l.x, l.z).length()
				if d > q[2] - 1.2: return [P.HOUT, 4]
				return [P.HOUT, 2 if fposmod(d + 0.4, 2.6) < 0.9 else 1]
			return 1 if Ruis.punt(floori(l.y / 6.0), floori(atan2(l.z, l.x) * 5.0), 4) < 0.26 else 0
	# een stompje van een tak
	k.groep = n
	k.staf(V(6, 25, 2), V(9, 31, 4), 2.4, 2.0, P.HOUT, 4)
	k.bol(V(9.2, 31.6, 4.2), V(2.0, 1.0, 2.0), P.HOUT, 1)
	return k.plaat()

static func knoop() -> Object:
	var k := Klei.new()
	k.stel(V(0, 18, 0), V(52, -10, 0))
	var b := P.BLAUW
	k.bus(V(0, 0, 0), 3.0, 20, 20, b, 2, 2.4).glans = 1.0
	k.bus(V(0, 4.6, 0), 3.0, 14.4, 15.0, b, 3, 1.0).weg = true
	for q: Array in [[-5, -5], [5, -5], [-5, 5], [5, 5]]: k.bus(V(q[0], 0, q[1]), 9.0, 2.5, 2.5, b, 5, 0.3).weg = true
	# een draadje door de gaatjes
	k.groep = 1
	k.slang(Klei.bocht([V(-5, 2, -5), V(0, 4.4, 0), V(5, 2, 5)], 3), 1.2, R.ROOD, 2, 0.2)
	k.slang(Klei.bocht([V(5, 2, -5), V(0, 5.4, 0), V(-5, 2, 5)], 3), 1.2, R.ROOD, 2, 0.2)
	return k.plaat()

static func koets() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-26)
	var l := P.LILA
	var wiel := func(x: float, z: float, r: float, g: int) -> void:
		k.groep = g
		k.ring(V(x, r + 1.0, z), r, 1.5, R.GOUD, 2, V(90, 0, 0))
		for i in 3: k.staf(V(x + cos(PI * i / 3.0) * r, r + 1 + sin(PI * i / 3.0) * r, z), V(x - cos(PI * i / 3.0) * r, r + 1 - sin(PI * i / 3.0) * r, z), 0.8, 0.8, R.GOUD, 3)
		k.bus(V(x, r + 1, z), 1.4, 2.0, 2.0, R.GOUD, 2, 0.5, V(90, 0, 0))
	wiel.call(-14.0, -11.0, 9.4, 1)
	wiel.call(15.0, -11.0, 7.0, 1)
	k.groep = 2
	k.slang([V(-20, 12, 0), V(0, 10, 0), V(20, 12, 0)], 1.7, R.GOUD, 3)
	# een ronde kast met een raam, een deur en een dakje
	k.groep = 3
	k.bol(V(-1, 24, 0), V(17, 14.4, 11.4), l, 2).verf = func(q: Vector3) -> Variant:
		if absf(q.z) > 5.0:
			if absf(q.x) < 5.4 and q.y > -0.6 and q.y < 7.4: return [P.WATER, 1] if absf(q.x) < 4.2 and q.y > 0.6 and q.y < 6.2 else [R.GOUD, 2]
			if absf(absf(q.x) - 6.6) < 0.6 and q.y < 8.6: return [R.GOUD, 3]
		return [R.GOUD, 2] if absf(q.y + 9.0) < 0.9 or absf(q.y - 9.4) < 0.8 else null
	k.groep = 4
	k.bol(V(-1, 37.6, 0), V(8.0, 2.6, 6.0), R.GOUD, 2)
	k.bol(V(-1, 41.6, 0), V(2.4, 2.4, 2.4), R.GOUD, 1)
	# de bok voorop
	k.groep = 5
	k.doos(V(19, 21, 0), V(4.0, 1.6, 7.0), R.ROOD, 2, 1.2)
	k.doos(V(15.6, 25, 0), V(1.2, 4.0, 7.0), R.ROOD, 2, 1.0)
	wiel.call(-14.0, 11.0, 9.4, 6)
	wiel.call(15.0, 11.0, 7.0, 7)
	return k.plaat()

static func loep() -> Object:
	var k := Klei.new()
	k.stel(V(6, 26, 0), V(-32, 0, -44))
	k.groep = 1
	k.bus(V(0, 4, 0), 1.0, 14.4, 14.4, P.WATER, 0, 0.5, V(90, 0, 0)).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x - l.z + 3.0, 15.0) > 5.4 else 0
	k.groep = 2
	k.ring(V(0, 4, 0), 15.0, 2.6, R.GOUD, 2, V(90, 0, 0)).glans = 2.0
	k.groep = 3
	k.bus(V(0, -14.4, 0), 2.6, 2.6, 3.0, R.GOUD, 3, 0.6)
	k.staf(V(0, -17, 0), V(0, -32, 0), 3.0, 3.8, R.BRUIN, 3)
	return k.plaat()

static func lijm() -> Object:
	var k := Klei.new()
	k.draai(-16)
	var w := R.WIT
	# een flesje witte lijm met een oranje dop, en een klodder
	k.bus(V(0, 15, 0), 15.0, 10.6, 10.4, w, 1, 2.4).verf = func(l: Vector3) -> Variant:
		if absf(l.y + 1.0) < 7.4 and l.y > -9.0:
			if absf(absf(l.y + 1.0) - 6.6) < 0.8: return [P.BLAUW, 4]
			if Vector2(l.x - 0.0, l.y + 1.0).length() < 4.4 and l.z > 0.0: return [R.WIT, 0]
			return [P.BLAUW, 2]
		return null
	k.bus(V(0, 31.6, 0), 3.4, 9.4, 5.0, w, 1, 1.0).vloei = 2.0
	k.groep = 1
	k.bus(V(0, 37.6, 0), 2.6, 5.4, 4.8, R.ORANJE, 3, 0.7)
	k.bus(V(0, 44, 0), 5.0, 3.6, 1.4, R.ORANJE, 2, 0.6)
	k.T = Transform3D.IDENTITY
	k.groep = 2
	for q: Array in [[14, 1.6, 13, 6.0, 2.0], [21, 1.0, 16, 3.4, 1.3], [7, 1.0, 17, 4.0, 1.3]]: k.bol(V(q[0], q[1] - 0.6, q[2]), V(q[3], q[4], q[3] * 0.8), w, 1, 2.0)
	k.vormen[-3].glans = 1.0
	return k.plaat()

static func pup() -> Object:
	var k := Klei.new()
	var b := P.HOUT
	# een jong hondje dat zit, met een te grote kop
	k.groep = 1
	k.slang([V(13, 5, -5), V(19, 8, -5), V(22, 14, -4)], [2.8, 2.6, 1.6], b, 2, 0.5)
	k.groep = 2
	k.bol(V(0, 12, -2), V(12, 12, 10), b, 1)
	k.vlek(V(0, 11, 8), V(6.4, 9, 7), R.WIT, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 3 if s < 0 else 4
		k.bol(V(s * 10, 5, 3), V(6.0, 5.4, 7.4), b, 2)
		k.bol(V(s * 11, 2.2, 10), V(4.0, 2.4, 4.4), R.WIT, 1, 0.6)
		k.groep = 5 if s < 0 else 6
		k.slang([V(s * 4.6, 13, 7), V(s * 4.8, 3.0, 10)], [3.6, 3.2], b, 1)
		k.bol(V(s * 4.8, 2.2, 12), V(3.6, 2.4, 3.8), R.WIT, 1, 0.6)
	var m := V(0, 28, 3)
	k.groep = 8
	k.ring(V(0, 19.6, 2), 7.4, 1.8, R.ROOD, 2)
	k.groep = 7
	k.bol(m, V(13.4, 11.6, 11), b, 1)
	k.vlek(m + V(6.0, 4, 8), V(6.4, 7, 7), R.BRUIN, 2)
	k.bol(m + V(0, -3.6, 8), V(6.4, 4.8, 4.6), R.WIT, 1, 1.0)
	for s: float in [-1.0, 1.0]:
		k.groep = 9 if s < 0 else 10
		k.slang([m + V(s * 10, 7, 0), m + V(s * 15, 2, 1), m + V(s * 15, -6, 3)], [3.6, 4.6, 3.8], R.BRUIN, 3, 1.0)
	k.kijk(m, -5.0, 1.6, 5)
	k.kijk(m, 6.0, 1.6, 5)
	k.op(m, 0.5, -2.2, ["XXXX", "XXXX", ".XX."], {"X": R.INKT[4]})
	k.op(m, 0.5, -6.4, ["X....X", ".XXXX.", "..rr.."], {"X": R.BRUIN[5], "r": P.ROZE[3]})
	return k.plaat()

static func reep() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-42, -10, 24))
	var c := R.BRUIN
	# een reep chocola, half uit zijn papier
	k.doos(V(0, 4, 0), V(11, 21, 2.6), c, 4, 1.0)
	k.groep = 1
	for i in 2: for j in 2: k.doos(V(-5.2 + i * 10.4, 19.6 - j * 9.4, 2.6), V(4.2, 3.7, 1.9), c, 3, 1.2)
	k.groep = 2
	k.doos(V(0, -9.6, 0), V(12.4, 12.4, 4.0), R.ROOD, 2, 1.2).verf = func(l: Vector3) -> Variant:
		if l.y > 9.6: return [R.METAAL, 1 if posmod(floori(l.x / 2.0), 2) == 0 else 2]
		return [R.GOUD, 2] if absf(l.y - 5.0) < 0.9 or absf(l.y + 8.6) < 0.9 else null
	k.plank([[-12, 2], [-9, 6.4], [-5, 2.8], [-1, 7.0], [4, 3.0], [8, 6.8], [12, 2]], 3.6, R.METAAL, 1, 0.4)
	return k.plaat()

static func rits() -> Object:
	var k := Klei.new()
	k.stel(V(0, 23, 0), V(-22, -10, 0))
	var b := P.BLAUW
	# twee lappen stof, met een rits die half open is
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		var om: Array = [[s * 1.0, -22], [s * 1.0, 0], [s * 4.0, 9], [s * 9.4, 22], [s * 19, 22], [s * 18, -22]]
		k.plank(om, 1.8, b, 2 if s < 0 else 3, 1.0).verf = func(l: Vector3) -> int: return 1 if absf(absf(l.x) - 15.0) < 0.5 and posmod(floori(l.y / 2.0), 2) == 0 else 0
		k.groep = 3
		for i in 15:
			var y := -20.6 + i * 2.9
			var x := 1.3 if y < 0.0 else (1.0 + y * 0.34 if y < 9.0 else 4.0 + (y - 9.0) * 0.42)
			k.doos(V(s * x, y + (0.7 if s > 0 else 0.0), 2.2), V(1.7, 0.75, 0.9), R.GOUD, 2, 0.3)
	# het schuifje
	k.groep = 4
	k.doos(V(0, 0.6, 3.4), V(3.6, 3.4, 1.2), R.METAAL, 2, 1.0)
	k.slang([V(0, -1, 4.6), V(0, -6, 5.2)], 1.2, R.METAAL, 3)
	k.ring(V(0, -9.4, 5.4), 3.4, 1.3, R.METAAL, 2, V(90, 0, 0))
	return k.plaat()

static func rob() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var g := P.STEEN
	# een rob op zijn buik, kop omhoog
	k.groep = 1
	for s: float in [-1.0, 1.0]: k.bol(V(-27, 6, s * 4.4), V(6.0, 1.8, 3.6), g, 4, 0.0, V(0, s * 26.0, 24))
	k.groep = 2
	k.slang([V(-22, 5.4, 0), V(-8, 9, 0), V(6, 11, 0)], [3.4, 9.0, 9.8], g, 2, 2.0)
	k.slang([V(6, 12, 0), V(13, 22, 0)], [9.8, 8.0], g, 2, 4.0)
	for q: Array in [[-10, 17, 3, 2.6], [-3, 18.6, -2, 2.0], [-15, 13, 4, 1.8], [-5, 15, 8, 1.8], [2, 20, 4, 1.7]]: k.vlek(V(q[0], q[1], q[2]), Vector3.ONE * q[3], g, 4)
	k.vlek(V(6, 6, 6), V(13, 7, 9), R.WIT, 2)
	k.groep = 3
	k.bol(V(7, 4.4, 11), V(4.0, 2.0, 7.4), g, 3, 0.0, V(16, -20, 0))
	var m := V(15, 27, 1)
	k.groep = 4
	k.bol(m, V(9.8, 8.8, 9.0), g, 2)
	k.bol(m + V(6, -2.6, 2), V(5.0, 3.8, 5.0), R.WIT, 2, 1.0)
	k.kijk(m, -2.0, 1.2, 5)
	k.kijk(m, 6.4, 1.2, 5)
	k.op(m, 3.0, -2.6, ["XXX", ".X."], {"X": R.INKT[4]})
	k.op(m, 3.0, -5.0, ["X.X", ".X."], {"X": g[5]})
	for s: float in [-1.0, 1.0]: for h: float in [0.0, 2.4]: k.lijn(m + V(9, -3.0 - h * 0.4, 3 + s * 2.0), m + V(9 - s * 1.0, -2.6 - h, 3 + s * 9.0), g[4])
	return k.plaat()

static func snoep() -> Object:
	var k := Klei.new()
	k.stel(V(0, 13, 0), V(-24, -10, 20))
	var r := P.ROZE
	# een snoepje met een wikkel, met twee gedraaide punten
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.plank([[s * 9, 2.4], [s * 24, 10.4], [s * 21.4, 4.0], [s * 25, 0], [s * 21.4, -4.0], [s * 24, -10.4], [s * 9, -2.4]], 2.2, r, 2, 1.0).verf = func(l: Vector3) -> int: return 1 if fposmod(atan2(l.y, absf(l.x) - 6.0) * 9.0, 2.0) < 0.9 else 0
	k.groep = 3
	k.bol(V(0, 0, 0), V(13, 11.4, 10.4), r, 2).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.x * 0.9 + l.y * 0.6 + 2.0, 7.4) < 3.0 else null
	k.vormen[-1].glans = 2.0
	return k.plaat()

static func soes() -> Object:
	var k := Klei.new()
	# een soes: twee helften met slagroom ertussen, en een kapje chocola
	k.bus(V(0, 1.2, 0), 1.2, 21, 21.6, R.WIT, 2, 0.8)
	k.groep = 1
	var deeg := func(l: Vector3) -> int: return 1 if Ruis.vlek(l.x, l.y * 1.4 + l.z, 4.0, 5) > 0.66 else 0
	k.bol(V(0, 8, 0), V(16.4, 6.4, 16.4), R.ORANJE, 2).verf = deeg
	k.groep = 2
	for i in 10:
		var h := TAU * i / 10.0
		k.bol(V(cos(h) * 11.6, 14.4, sin(h) * 11.6), V(5.0, 4.4, 5.0), R.WIT, 1, 0.8)
	k.groep = 3
	k.bol(V(0, 21, 0), V(16.0, 8.4, 16.0), R.ORANJE, 2).verf = deeg
	k.groep = 4
	k.bol(V(0, 23.6, 0), V(13.0, 7.4, 13.0), R.BRUIN, 3).glans = 2.0
	for i in 7:
		var h := TAU * (i + 0.3) / 7.0
		k.bol(V(cos(h) * 12.4, 22.0 - 1.4 * (i % 2), sin(h) * 12.4), V(3.4, 3.6, 3.4), R.BRUIN, 3, 2.0)
	return k.plaat()

static func spel() -> Object:
	var k := Klei.new()
	k.draai(-40)
	# een speelbord met een slinger van vakjes, twee pionnen en een dobbelsteen
	k.doos(V(0, 1.6, 0), V(20, 1.6, 20), P.HOUT, 1, 0.8).verf = func(l: Vector3) -> Variant:
		if maxf(absf(l.x), absf(l.z)) > 18.4: return [P.HOUT, 4]
		if l.y < 1.0: return null
		var q := Vector2(l.x, l.z)
		var d := q.length()
		var h := atan2(q.y, q.x)
		var spiraal := fposmod((d - h / TAU * 7.4) / 7.4, 1.0)
		if d < 3.4: return [R.GOUD, 2]
		if d < 17.6 and spiraal > 0.18 and spiraal < 0.86:
			var vak := floori(h / TAU * (4.0 + d * 0.62) + 50.0)
			return [[R.ROOD, 1], [P.BLAUW, 1], [R.GOUD, 1], [P.MINT, 1]][posmod(vak + floori((d - h / TAU * 7.4) / 7.4) * 2, 4)]
		return [R.WIT, 1]
	k.groep = 1
	for q: Array in [[-9, 5, R.ROOD, 1], [3, -11, P.BLAUW, 2]]:
		k.groep = q[3]
		k.bus(V(q[0], 8, q[1]), 5.0, 4.6, 1.6, q[2], 2, 0.8)
		k.bol(V(q[0], 14.6, q[1]), V(3.6, 3.6, 3.6), q[2], 2).glans = 2.0
	k.groep = 3
	k.doos(V(9, 7.8, 9), V(4.6, 4.6, 4.6), R.WIT, 1, 1.4, V(0, 24, 0)).verf = func(l: Vector3) -> Variant:
		var a := l.abs()
		var u := Vector2(l.x, l.z) if a.y > a.x and a.y > a.z else (Vector2(l.x, l.y) if a.z > a.x else Vector2(l.z, l.y))
		if a.y > a.x and a.y > a.z: return [R.INKT, 3] if u.length() < 1.3 else null
		if a.z > a.x: return [R.INKT, 3] if (absf(u.x) - 2.0) * (absf(u.x) - 2.0) + (absf(u.y) - 2.0) * (absf(u.y) - 2.0) < 1.2 else null
		return [R.INKT, 3] if Vector2(u.x - 1.8, u.y - 1.8).length() < 1.1 or Vector2(u.x + 1.8, u.y + 1.8).length() < 1.1 else null
	return k.plaat()

static func thee() -> Object:
	var k := Klei.new()
	k.draai(-16)
	# een kopje thee op een schotel, met een labeltje
	k.bol(V(0, 3.4, 0), V(22, 3.6, 22), P.MINT, 2)
	k.bol(V(0, 6.6, 0), V(19.4, 3.4, 19.4), P.MINT, 1).weg = true
	k.groep = 1
	k.ring(V(17, 14, 0), 5.4, 1.9, P.MINT, 2, V(90, 0, 0))
	k.groep = 2
	k.bol(V(0, 18, 0), V(16, 14.4, 16), P.MINT, 1).verf = func(l: Vector3) -> Variant: return [P.MINT, 3] if absf(l.y + 4.4 - 1.4 * sin(atan2(l.z, l.x) * 7.0)) < 0.9 else null
	k.doos(V(0, 32, 0), V(40, 12, 40), P.MINT, 0, 0.1).weg = true
	k.bol(V(0, 19, 0), V(14, 12.4, 14), P.MINT, 3).weg = true
	k.groep = 3
	k.bus(V(0, 17, 0), 1.0, 13.0, 13.6, R.ORANJE, 4, 0.3).verf = func(l: Vector3) -> int: return -1 if Vector2(l.x - 4.0, l.z + 3.0).length() < 4.4 else 0
	k.groep = 4
	k.slang([V(-7, 20, 11), V(-9, 19, 15.4), V(-10, 11, 16)], 0.6, R.WIT, 2)
	k.plank([[-3, -3.4], [-3, 3], [3, 3], [3, -3.4]], 0.6, R.GOUD, 1, 0.2, V(-10.4, 8, 16.6), V(0, -10, 6)).verf = func(l: Vector3) -> Variant: return [R.GROEN, 3] if Vector2(l.x * 1.5, l.y).length() < 1.7 else null
	R.damp(k, V(-3, 34, 0))
	return k.plaat()

static func troon() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.draai(-30)
	var g := R.GOUD
	for q: Array in [[11, -10], [11, 10], [-11, 10]]: k.staf(V(q[0], 1, q[1]), V(q[0], 14, q[1]), 2.2, 2.4, g, 3)
	k.groep = 1
	k.doos(V(0, 15, 0), V(13, 2.8, 12), g, 2, 1.0)
	# de rug, met een punt en een bol
	k.groep = 2
	k.plank([[-12, 14], [-12, 44], [-6, 46], [0, 55], [6, 46], [12, 44], [12, 14]], 2.0, g, 2, 0.8, V(-12, 0, 0), V(0, 90, 0))
	k.groep = 3
	k.plank([[-8.6, 18], [-8.6, 40], [0, 47], [8.6, 40], [8.6, 18]], 1.4, R.ROOD, 2, 1.0, V(-10.0, 0, 0), V(0, 90, 0)).verf = func(l: Vector3) -> int: return 1 if Vector2(fposmod(l.x + 3.0, 6.0) - 3.0, fposmod(l.y, 7.0) - 3.5).length() < 1.1 else 0
	k.groep = 4
	k.doos(V(1, 20, 0), V(11, 2.6, 9.6), R.ROOD, 2, 2.2)
	for s: float in [-1.0, 1.0]:
		k.groep = 5 if s < 0 else 6
		k.staf(V(9, 17, s * 11.6), V(9, 26, s * 11.6), 1.7, 1.7, g, 3)
		k.staf(V(-11, 28, s * 11.6), V(10, 27.6, s * 11.6), 2.2, 2.2, g, 2)
		k.bol(V(11.4, 27.6, s * 11.6), V(3.2, 3.2, 3.2), g, 1).glans = 2.0
	k.groep = 7
	k.bol(V(-12, 57, 0), V(3.0, 3.2, 3.0), P.BLAUW, 2).glans = 2.0
	for s: float in [-1.0, 1.0]: k.bol(V(-12, 46, s * 11.4), V(2.3, 2.3, 2.3), R.ROOD, 2).glans = 2.0
	return k.plaat()

static func wol() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	var r := P.LILA
	k.groep = 1
	for q: Array in [[V(-15, 47, -6), V(6, 12, -2)], [V(15, 48, -8), V(-4, 12, -4)]]:
		k.staf(q[0], q[1], 1.3, 1.1, P.HOUT, 2)
		k.bol(q[0], V(2.7, 2.7, 2.7), R.ROOD, 2)
	# een bol van draden die alle kanten op lopen
	k.groep = 2
	k.bol(V(0, 17, 0), V(18, 17, 18), r, 2).verf = func(l: Vector3) -> int:
		var n := l / Vector3(18, 17, 18)
		var a := n.dot(Vector3(0.5, 0.7, 0.5))
		if a > 0.30: return 1 if fposmod(n.x * 5.4 - n.z * 5.4, 1.0) < 0.34 else 0
		if n.x < -0.1: return 1 if fposmod(n.y * 7.0 + n.z * 3.4, 1.0) < 0.34 else 0
		return 1 if fposmod(n.x * 6.0 + n.y * 5.0, 1.0) < 0.34 else 0
	k.groep = 3
	k.slang(Klei.bocht([V(10, 4, 14), V(18, 1.4, 16), V(25, 1.4, 10), V(21, 1.4, 4), V(29, 1.4, 1)], 4), 1.3, r, 2, 0.3)
	return k.plaat()

static func zand() -> Object:
	var k := Klei.new()
	var z := P.ZAND
	var korrel := func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 1.4), floori(l.y / 1.4) * 31 + floori(l.z / 1.8), 6) < 0.15 else 0
	# een hoop zand met een torentje uit een emmertje, en een schepje
	k.bol(V(0, -1, 2), V(25, 9, 17), z, 2).verf = korrel
	k.groep = 1
	k.bus(V(-4, 14, 0), 9.0, 11.4, 8.4, z, 1, 1.0).verf = korrel
	for i in 6:
		var h := TAU * (i + 0.3) / 6.0
		k.doos(V(-4 + cos(h) * 7.0, 24, sin(h) * 7.0), V(2.2, 2.0, 2.2), z, 1, 0.6, V(0, -rad_to_deg(h), 0))
	k.groep = 2
	k.staf(V(-4, 22, 0), V(-4, 36, 0), 0.8, 0.8, P.HOUT, 4)
	k.plank([[-4, 36], [5, 33.4], [-4, 30.6]], 0.6, R.ROOD, 2, 0.3)
	k.groep = 3
	k.slang([V(14, 8, 8), V(21, 27, 4)], 1.5, P.BLAUW, 3)
	k.staf(V(18.4, 28.4, 4), V(24, 26.6, 4), 1.9, 1.9, P.BLAUW, 3)
	k.groep = 4
	k.bol(V(-17, 4.6, 12), V(3.4, 2.4, 3.0), R.WIT, 1).verf = func(l: Vector3) -> int: return 2 if fposmod(atan2(l.y + 2.0, l.x) * 4.0, 1.0) < 0.24 else 0
	return k.plaat()

static func friet() -> Object:
	var k := Klei.new()
	var g := R.GOUD
	var n := 1
	# frietjes in een puntzak, met een klodder mayonaise
	for q: Array in [[-9, 47, -4, -12.0], [-3, 51, -5, -4.0], [4, 50, -5, 5.0], [10, 46, -4, 13.0], [-12, 42, 1, -17.0], [-5, 46, 1, -7.0], [2, 48, 1, 2.0], [8, 45, 1, 9.0], [13, 41, 2, 17.0], [-7, 40, 5, -9.0], [0, 42, 5, 0.0], [7, 40, 5, 8.0]]:
		k.groep = n
		n += 1
		k.doos(V(q[0], q[1] - 11, q[2]), V(1.9, 11.0, 1.9), g, 1 if n % 3 else 2, 0.6, V(0, 20, -q[3]))
	k.groep = n
	k.plank([[-15, 32], [-3, 3], [3, 3], [15, 32], [8, 30], [0, 33], [-8, 30]], 6.4, R.ROOD, 2, 3.0, V(0, 0, 3)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.x + 50.0 - l.y * 0.0, 8.0) < 3.6 else null
	k.groep = n + 1
	for q: Array in [[-2, 34.4, 8, 5.0], [4, 33.4, 9, 4.2], [-6.4, 33.0, 9, 3.6]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.7, q[3] * 0.8), P.ZAND, 0, 1.4)
	return k.plaat()

static func paraplu() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.stel(V(0, 0, 0), V(6, 0, 12))
	# het stokje met een haak, en een doek in banen
	k.groep = 1
	k.slang([V(0, 44, 0), V(0, 7, 0)], 1.3, R.METAAL, 3)
	k.slang(Klei.bocht([V(0, 9, 0), V(0, 3, 0), V(4.4, 0.6, 0), V(8.4, 4.0, 0)], 3), 1.9, P.HOUT, 4, 0.3)
	k.groep = 2
	var banen := func(l: Vector3) -> Variant:
		var h := atan2(l.z, l.x) / TAU * 8.0 + 0.3
		if absf(h - roundf(h)) < 0.05: return 1
		return [R.WIT, 1] if posmod(floori(h), 2) == 0 else null
	k.bol(V(0, 26, 0), V(26, 24, 26), R.ROOD, 2).verf = banen
	k.doos(V(0, 10, 0), V(60, 20, 60), R.ROOD, 4, 0.1).weg = true
	k.bol(V(0, 24.6, 0), V(24.4, 22.6, 24.4), R.ROOD, 4).weg = true
	# schulpjes langs de rand
	for i in 8:
		var h := TAU * (i + 0.2) / 8.0
		k.bol(V(cos(h) * 25.4, 25.4, sin(h) * 25.4), V(9.0, 3.6, 9.0), R.ROOD, 4).weg = true
	k.groep = 3
	k.staf(V(0, 49, 0), V(0, 55, 0), 1.3, 0.8, R.METAAL, 2)
	return k.plaat()

static func vlieger() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.zweeft = 9.0
	k.stel(V(7, 32, 0), V(-20, -8, -24))
	# een ruit in vier kleuren, met een staart van strikjes aan de onderste punt
	k.plank([[0, 24], [16, 5], [0, -24], [-16, 5]], 1.0, R.ROOD, 2, 0.4).verf = func(l: Vector3) -> Variant:
		if absf(l.x) < 0.8 or absf(l.y - 5.0) < 0.8: return [P.HOUT, 4]
		if l.y > 5.0: return [R.ROOD, 2] if l.x < 0.0 else [R.GOUD, 2]
		return [P.BLAUW, 2] if l.x < 0.0 else [P.MINT, 2]
	var punt := k.T * V(0, -24, 0)
	k.T = Transform3D.IDENTITY
	k.groep = 1
	var s := Klei.bocht([punt, punt + V(-7, -6, 2), punt + V(-15, -4, 3), punt + V(-21, -9, 3), punt + V(-29, -5, 3)], 4)
	k.slang(s, 0.8, P.HOUT, 4, 0.2)
	var kl := [R.ROOD, R.GOUD, P.BLAUW]
	for i in 3:
		k.groep = 2 + i
		var q: Vector3 = s[4 + i * 5]
		for z: float in [-1.0, 1.0]: k.plank([[0, 0], [z * 4.4, 3.2], [z * 4.4, -3.2]], 0.8, kl[i], 2, 0.4, q + V(0, 0, 1))
	return k.plaat()

static func schep() -> Object:
	var k := Klei.new()
	k.stel(V(-12, 4, 3), V(-24, 0, -34))
	# het blad, de steel en een handvat
	k.plank(Klei.rondom([[-7.4, 17], [-8.4, 8], [-5.4, -1], [0, -5.4], [5.4, -1], [8.4, 8], [7.4, 17], [0, 18]], 3), 1.5, R.METAAL, 2, 1.0).verf = func(l: Vector3) -> int: return 1 if absf(l.x) < 1.4 and l.y > 5.0 else (-1 if l.x > 4.0 else 0)
	k.groep = 1
	k.bus(V(0, 19, 0), 3.0, 2.4, 2.6, R.METAAL, 3, 0.6)
	k.staf(V(0, 20, 0), V(0, 44, 0), 1.8, 1.8, P.HOUT, 2)
	k.groep = 2
	k.slang([V(0, 42, 0), V(-4.4, 46, 0), V(-4.4, 50, 0)], 1.6, R.ROOD, 3)
	k.slang([V(0, 42, 0), V(4.4, 46, 0), V(4.4, 50, 0)], 1.6, R.ROOD, 3)
	k.staf(V(-5.0, 51, 0), V(5.0, 51, 0), 2.1, 2.1, R.ROOD, 2)
	return k.plaat()

static func strik() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-18, -6, 0))
	var b := R.ROOD
	var stip := func(l: Vector3) -> Variant: return [R.WIT, 1] if Vector2(fposmod(l.x + 2.6, 7.0) - 3.5, fposmod(l.y + (3.5 if posmod(floori((l.x + 2.6) / 7.0), 2) == 0 else 0.0), 7.0) - 3.5).length() < 1.4 else null
	# twee linten naar beneden, twee lussen, en een knoop
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.plank([[s * 1.0, -1], [s * 11, -18], [s * 13.4, -12.6], [s * 18, -12], [s * 7, 2]], 1.7, b, 3, 0.8, V(0, 0, -1)).verf = stip
	for s: float in [-1.0, 1.0]:
		k.groep = 2 if s < 0 else 3
		k.plank(Klei.rondom([[s * 1.0, 3.4], [s * 12, 12], [s * 22, 11], [s * 24, 2], [s * 21.4, -7], [s * 11, -7], [s * 1.0, -2.6]], 3), 4.8, b, 2, 4.0).verf = stip
		k.groep += 2
		k.bol(V(s * 9.6, 2, 5.0), V(5.0, 1.5, 1.4), b, 4, 0.0, V(0, 0, s * 12.0))
	k.groep = 6
	k.doos(V(0, 0.4, 2.4), V(4.6, 5.4, 4.6), b, 1, 2.8)
	return k.plaat()
