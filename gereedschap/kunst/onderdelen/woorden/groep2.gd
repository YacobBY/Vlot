# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 2: raam roos riem ring sok rok blok klok stok slang slot sleutel bel bal bil bril bed boek brug brood.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"raam": raam, "roos": roos, "riem": riem, "ring": ring, "sok": sok, "rok": rok, "blok": blok, "klok": klok, "stok": stok, "slang": slang,
	"slot": slot, "sleutel": sleutel, "bel": bel, "bal": bal, "bil": bil, "bril": bril, "bed": bed, "boek": boek, "brug": brug, "brood": brood}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func raam() -> Object:
	var k := Klei.new()
	k.draai(-16)
	k.doos(V(0, 27, 0), V(18, 23, 2.6), R.WIT, 2, 0.9)
	for x: float in [-7.9, 7.9]: for y: float in [16.0, 37.4]:
		k.doos(V(x, y, 2), V(6.2, 9.0, 3.0), R.WIT, 4, 0.3).weg = true
	k.groep = 1
	k.doos(V(0, 27, -0.6), V(16, 21, 0.6), P.BLAUW, 1, 0.2).verf = func(l: Vector3) -> int:
		var s := fposmod(l.x + l.y * 0.9, 15.0)
		return -1 if s < 2.6 or (s > 4.2 and s < 5.4) else 0
	k.groep = 2
	k.doos(V(0, 3, 2.6), V(21, 2.0, 5.0), P.HOUT, 2, 0.8)
	k.doos(V(0, 51, 0.6), V(20, 2.0, 3.6), R.WIT, 2, 0.8)
	k.groep = 3
	k.bol(V(2.6, 26.5, 3), V(1.2, 1.9, 1.2), R.GOUD)
	return k.plaat()

static func roos() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.slang(Klei.bocht([V(-3, 0, 2), V(1, 12, 0), V(0, 30, 0)], 3), [2.0, 1.8, 1.7, 1.7, 1.6, 1.6, 1.6], R.GROEN, 4)
	k.staf(V(0.5, 21, 0), V(4, 23, 1), 1.0, 0.3, R.GROEN, 4)
	k.groep = 1
	R.blad(k, V(0, 11, 0), V(16, 18, 2), 10.0, R.GROEN, 3, V(-0.2, 0.55, 0.85))
	k.groep = 2
	R.blad(k, V(-1, 7, 0), V(-16, 13, 3), 10.0, R.GROEN, 3, V(0.2, 0.55, 0.85))
	# de bloem: een knop met een krul, en blaadjes eromheen die naar buiten vallen
	var m := V(0, 42, 0)
	k.groep = 3
	for q: Array in [[-10, 2, -3, 20], [10, 2, -3, -20], [0, 8.4, -5, 0]]:
		k.groep += 1
		k.bol(m + V(q[0], q[1], q[2]), V(8.0, 8.4, 5.0), R.ROOD, 3, 0.0, V(-10, 0, q[3]))
	for q: Array in [[-9.4, -5.6, 3, 32], [9.4, -5.6, 3, -32]]:
		k.groep += 1
		k.bol(m + V(q[0], q[1], q[2]), V(7.6, 8.4, 5.2), R.ROOD, 2, 0.0, V(-16, 0, q[3]))
	k.groep += 1
	k.bol(m + V(0, 0.8, 3), V(9.4, 10.4, 7.0), R.ROOD, 2)
	k.groep += 1
	k.bol(m + V(0, -7.8, 7), V(9.0, 5.4, 4.6), R.ROOD, 1, 0.0, V(-20, 0, 0))
	k.op(m, 0.5, 4.5, ["..aaaaa..", ".a.....a.", "a..aaa..a", "a.a...a.a", "a.a.a.a.a", ".a.aa..a.", "..a...a..", "...aaa..."], {"a": R.ROOD[4]})
	return k.plaat()

static func riem() -> Object:
	var k := Klei.new()
	k.draai(-12)
	var leer := R.BRUIN
	var stik := func(l: Vector3) -> int: return -1 if absf(absf(l.y) - 3.6) < 0.5 and posmod(floori(atan2(l.z, l.x) * 15.0), 2) == 0 else 0
	k.bus(V(0, 5.4, 0), 5.0, 21.5, 21.5, leer, 3, 0.7).verf = stik
	k.bus(V(0, 6, 0), 9.0, 19.4, 19.4, leer, 4, 0.2).weg = true
	# het eind dat door de gesp steekt
	k.groep = 1
	k.stel(V(6, 5.4, 21.4), V(0, 14, 0))
	k.doos(V(8.5, 0, 0), V(10, 4.6, 1.1), leer, 2, 1.0).verf = func(l: Vector3) -> int: return 3 if absf(l.y) < 0.9 and fposmod(l.x + 7.0, 4.6) < 1.4 and l.x < 8.0 else 0
	k.groep = 2
	k.stel(V(-2, 5.6, 22.6), V(0, -4, 0))
	k.doos(V(0, 0, 0), V(7.4, 7.2, 1.3), R.GOUD, 2, 1.0).glans = 1.0
	k.doos(V(0, 0, 0), V(5.0, 4.8, 3.0), leer, 3, 0.4).weg = true
	k.groep = 3
	k.staf(V(-6, 0, 1.0), V(6.4, 0, 1.6), 1.1, 1.0, R.GOUD, 1)
	return k.plaat()

static func ring() -> Object:
	var k := Klei.new()
	# een gouden ring met een dikke ster erop, zoals uit een kauwgomballenautomaat
	k.stel(V(0, 15, 0), V(74, 0, 0))
	k.ring(Vector3.ZERO, 12.5, 2.9, R.GOUD, 2).glans = 2.0
	k.stel(V(0, 29, 3.0), V(-8, 0, 0))
	k.groep = 1
	k.bus(V(0, -1.0, 0), 1.8, 4.0, 6.0, R.GOUD, 3, 0.5)
	k.stel(V(0, 39, 4), V(-22, -10, 6))
	k.groep = 2
	var om: Array = []
	for i in 10:
		var d := 11.4 if i % 2 == 0 else 6.0
		om.append([sin(TAU * i / 10.0) * d, cos(TAU * i / 10.0) * d])
	var s := k.plank(om, 3.8, P.BLAUW, 2, 3.0)
	s.glans = 2.0
	s.verf = func(l: Vector3) -> int: return 0 if l.z < 1.4 else (-1 if fposmod(atan2(l.x, l.y) / TAU * 10.0, 2.0) < 1.0 else 0)
	k.T = Transform3D.IDENTITY
	k.pix(V(16, 47, 0), ["..w..", "..w..", "wwwww", "..w..", "..w.."], {}, true)
	k.pix(V(-16, 35, 0), [".w.", "www", ".w."], {}, true)
	return k.plaat()

static func sok() -> Object:
	var k := Klei.new()
	k.draai(-10)
	var om := Klei.rondom([[-10, 46], [-9.5, 24], [-10, 12], [-8, 3], [0, 0.5], [12, 1], [19, 4], [20, 10], [14, 14.5], [6, 17], [4.5, 26], [5, 46]], 3)
	var v := k.plank(om, 5.6, P.MINT, 2, 4.6)
	v.verf = func(l: Vector3) -> Variant:
		if l.y > 39.5: return [R.WIT, 3 if fposmod(l.x, 3.0) < 1.0 else 2]
		if Vector2(l.x - 19.0, (l.y - 7.0) * 0.9).length() < 9.0: return [R.ROOD, 2]
		if Vector2(l.x + 10.0, l.y - 5.0).length() < 9.0: return [R.ROOD, 2]
		if l.y > 17.0 and posmod(floori((l.y - 17.0) / 3.8), 2) == 1: return [R.GOUD, 2]
		return 0
	k.groep = 1
	k.plank(Klei.rondom([[-11, 39.5], [-11, 47], [6, 47], [6, 39.5]], 2), 6.4, R.WIT, 2, 3.0).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x, 3.0) < 1.0 else 0
	return k.plaat()

static func rok() -> Object:
	var k := Klei.new()
	k.draai(-8)
	k.zweeft = 4.0
	var r := P.ROZE
	# de stof waaiert uit, met plooien en een golvende zoom
	k.bus(V(0, 18, 0), 9.0, 15.4, 9.0, r, 3, 1.0).vloei = 3.0
	k.bus(V(0, 7, 0), 6.0, 21.6, 15.0, r, 3, 1.0).vloei = 3.0
	for i in 11: k.staf(V(cos(TAU * i / 11.0) * 13.0, 18, sin(TAU * i / 11.0) * 13.0), V(cos(TAU * i / 11.0) * 20.4, 1.6, sin(TAU * i / 11.0) * 20.4), 1.4, 3.6, r, 3, 2.6)
	for i in range(2, 13): k.vormen[i].verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if l.y > 4.9 and l.y < 7.0 else null
	for i in 2: k.vormen[i].verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if (l.y > -6.1 and l.y < -4.0 and i == 1) else null
	k.bus(V(0, 0, 0), 4.0, 18.6, 16, r, 5, 0.4).weg = true
	k.groep = 1
	k.bus(V(0, 28.4, 0), 2.6, 9.8, 9.2, P.LILA, 3, 0.9)
	k.bus(V(0, 30.4, 0), 3.0, 7.4, 7.4, P.LILA, 5, 0.3).weg = true
	# een strikje aan de band
	k.groep = 2
	for s: float in [-1.0, 1.0]: k.plank([[0, 0], [s * 6.0, 3.4], [s * 6.0, -3.4]], 1.2, P.LILA, 1, 0.8, V(0, 28, 10.4))
	k.groep = 3
	k.bol(V(0, 28, 11.4), V(1.8, 1.8, 1.4), P.LILA, 2)
	return k.plaat()

static func blok() -> Object:
	var k := Klei.new()
	k.draai(-45)
	var ster: Array = []
	for i in 10:
		var r := 7.4 if i % 2 == 0 else 3.3
		ster.append([sin(TAU * i / 10.0) * r, cos(TAU * i / 10.0) * r])
	var hout := P.HOUT
	k.doos(V(0, 15, 0), V(15, 15, 15), hout, 1, 1.6).verf = func(l: Vector3) -> Variant:
		var a := l.abs()
		var kant := 0 if a.x > a.y and a.x > a.z else (1 if a.y > a.z else 2)
		var u := Vector2(l.z, l.y) if kant == 0 else (Vector2(l.x, l.z) if kant == 1 else Vector2(l.x, l.y))
		var rand := maxf(absf(u.x), absf(u.y))
		if rand > 11.6: return [hout, 1]
		var kleur: Array = [P.BLAUW, R.GOUD, R.ROOD][kant]
		if rand > 9.6: return [kleur, 2]
		return [hout, 0 if kant == 1 else 1]
	# een ster, een rondje en een vierkantje
	k.groep = 1
	k.plank(ster, 0.6, P.BLAUW, 2, 0.3, V(15.2, 15, 0), V(0, 90, 0))
	k.groep = 2
	k.bus(V(0, 15, 15.2), 0.6, 6.4, 6.4, R.ROOD, 2, 0.3, V(90, 0, 0))
	k.groep = 3
	k.doos(V(0, 30.2, 0), V(5.6, 0.5, 5.6), R.GOUD, 2, 0.3)
	return k.plaat()

static func klok() -> Object:
	var k := Klei.new()
	k.stel(V(0, 25, 0), V(-6, -14, 0))
	for s: float in [-1.0, 1.0]: k.staf(V(s * 10, -16, 0), V(s * 14, -24, 1), 2.6, 2.2, P.HOUT, 4)
	k.groep = 1
	k.bus(V(0, 0, 0), 6.0, 22, 22, R.ROOD, 2, 2.4, V(90, 0, 0))
	k.bus(V(0, 0, 8), 5.0, 17.6, 17.6, R.ROOD, 3, 0.5, V(90, 0, 0)).weg = true
	k.groep = 2
	k.bus(V(0, 0, 1), 2.4, 18, 18, R.WIT, 1, 0.3, V(90, 0, 0)).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.z).length()
		if d > 12.6 and d < 16.0:
			var h := fposmod(atan2(l.z, l.x) / TAU * 12.0 + 0.5, 1.0) - 0.5
			if absf(h) * d * TAU / 12.0 < (1.2 if posmod(roundi(atan2(l.z, l.x) / TAU * 12.0), 3) == 0 else 0.7): return [R.INKT, 2]
		return null
	k.groep = 3
	k.staf(V(0, 0, 4.4), V(-6.4, 5.4, 4.4), 1.3, 1.1, R.INKT, 3)
	k.staf(V(0, 0, 4.8), V(7.4, 9.2, 4.8), 1.1, 0.9, R.INKT, 3)
	k.bol(V(0, 0, 5), V(2.2, 2.2, 1.2), R.ROOD, 2)
	return k.plaat()

static func stok() -> Object:
	var k := Klei.new()
	var v := [3.0, 2.9, 2.9, 2.8, 2.7, 2.7, 2.6]
	k.slang(Klei.bocht([V(-21, 3, 12), V(-6, 9, 4), V(20, 31, -8)], 3), v, P.HOUT, 4, 0.4)
	for w in k.vormen: w.verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 4.0 + l.y * 0.3), floori(l.y - l.x * 0.5), 4) < 0.22 else 0
	k.staf(V(4, 17, 0), V(5, 25, 2), 2.2, 1.7, P.HOUT, 4)
	k.bol(V(5, 25.6, 2.2), V(1.7, 0.9, 1.7), P.HOUT, 1)
	k.bol(V(20.6, 31.6, -8.2), V(2.6, 1.4, 2.6), P.HOUT, 1, 0.0, V(0, 0, -50))
	k.bol(V(-21.6, 2.9, 12.4), V(1.2, 3.0, 3.0), P.HOUT, 1, 0.0, V(0, 30, 0))
	return k.plaat()

static func slang() -> Object:
	var k := Klei.new()
	# de krul op de vloer, dan het lijf omhoog; om de zoveel een gele band
	var n := 36
	var punten: Array = []
	for i in n:
		var t := float(i) / (n - 1)
		var h := 1.5 + t * 2.35 * TAU
		var r := lerpf(19.0, 7.0, t)
		punten.append(V(cos(h) * r * 1.12, 3.2 + t * t * 9.0, sin(h) * r * 0.86))
	for i in n - 1:
		var t := float(i) / (n - 1)
		k.groep = 1 + int(t * 2.35 + 0.1)
		k.staf(punten[i], punten[i + 1], lerpf(1.2, 4.7, minf(1.0, t * 2.4)), lerpf(1.2, 4.7, minf(1.0, (t + 0.03) * 2.4)), R.GROEN if i % 5 > 1 else R.GOUD, 2, 0.3)
	k.groep = 6
	var op_ := Klei.bocht([punten[-1], V(0, 19, 4), V(-3, 28, 3), V(1, 38, 5)], 4)
	for i in op_.size() - 1: k.staf(op_[i], op_[i + 1], 4.6, 4.6, R.GROEN if i % 5 > 1 else R.GOUD, 2, 0.3)
	# de kop, met een tongetje
	k.groep = 7
	var m := V(2.6, 42, 7)
	k.bol(m, V(9.4, 7.4, 8.2), R.GROEN, 2)
	k.bol(V(4.4, 39.4, 11.6), V(7.0, 4.4, 5.4), R.GROEN, 1, 2.0)
	k.groep = 8
	k.slang([V(8, 38, 16), V(13, 36, 19)], [0.9, 0.9], R.ROOD, 2)
	k.slang([V(13, 36, 19), V(17, 37.4, 20)], [0.8, 0.6], R.ROOD, 2)
	k.slang([V(13, 36, 19), V(16.6, 33.6, 20.6)], [0.8, 0.6], R.ROOD, 2)
	k.kijk(m, -3.6, 2.4, 5)
	k.kijk(m, 5.2, 2.4, 5)
	k.op(m, 0.6, -5.0, ["X......", ".XXXXXX"], {"X": R.GROEN[5]})
	return k.plaat()

static func slot() -> Object:
	var k := Klei.new()
	k.draai(-20)
	k.slang([V(-9, 22, 0), V(-9, 33, 0)], 2.7, R.METAAL, 2)
	k.slang(Klei.bocht([V(-9, 33, 0), V(-6.5, 40, 0), V(0, 43, 0), V(6.5, 40, 0), V(9, 33, 0)], 3), 2.7, R.METAAL, 2)
	k.slang([V(9, 22, 0), V(9, 33, 0)], 2.7, R.METAAL, 2)
	k.groep = 1
	var v := k.doos(V(0, 12.5, 0), V(16.5, 12.5, 7), R.GOUD, 2, 3.6)
	v.glans = 1.0
	v.verf = func(l: Vector3) -> int: return 1 if absf(absf(l.y) - 9.4) < 0.5 else 0
	k.groep = 2
	k.bus(V(0, 14.4, 6.9), 0.7, 3.5, 3.5, R.INKT, 4, 0.2, V(90, 0, 0))
	k.plank([[-1.3, 1], [-2.5, -7], [2.5, -7], [1.3, 1]], 0.7, R.INKT, 4, 0.2, V(0, 13.4, 6.9))
	return k.plaat()

static func sleutel() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-46, 0, 36))
	var g := R.GOUD
	var t := k.bus(V(-15, 0, 0), 2.3, 11, 11, g, 2, 1.6, V(90, 0, 0))
	t.glans = 1.0
	k.bus(V(-15, 0, 0), 6.0, 5.6, 5.6, g, 4, 0.3, V(90, 0, 0)).weg = true
	k.staf(V(-4, 0, 0), V(25, 0, 0), 2.5, 2.3, g, 2)
	k.bol(V(-3.0, 0, 0), V(2.4, 4.4, 3.4), g, 2)
	k.doos(V(22.5, -6, 0), V(2.2, 5.6, 1.7), g, 2, 0.6)
	k.doos(V(16.0, -4.6, 0), V(2.0, 4.2, 1.7), g, 2, 0.6)
	return k.plaat()

static func bel() -> Object:
	var k := Klei.new()
	k.zweeft = 12.0
	k.stel(V(-2, 0, 0), V(0, 0, -18))
	var g := R.GOUD
	k.groep = 1
	k.slang([V(-2, 8, 2), V(-4.4, -6, 5)], [1.2, 1.2], R.METAAL, 4)
	k.bol(V(-4.8, -7.6, 5.4), V(4.4, 4.4, 4.4), R.METAAL, 3).glans = 1.0
	k.groep = 2
	var lijn_ := func(l: Vector3) -> int: return 1 if absf(l.y - 2.6) < 0.5 or absf(l.y - 0.4) < 0.5 else 0
	k.bus(V(0, 4.6, 0), 4.8, 16.4, 12.4, g, 2, 1.0).verf = lijn_
	k.bus(V(0, 15, 0), 7.0, 12.8, 11.0, g, 2, 1.0).vloei = 3.0
	k.bol(V(0, 22.4, 0), V(11.0, 9.0, 11.0), g, 2, 2.0).glans = 2.0
	k.ring(V(0, 0.4, 0), 15.6, 2.1, g, 1)
	k.groep = 3
	k.bus(V(0, 31.6, 0), 1.4, 3.8, 3.2, g, 3, 0.6)
	k.groep = 4
	k.slang([V(0, 32, 0), V(0, 37, 0), V(0, 43, 0)], [2.4, 3.2, 3.6], P.HOUT, 4, 0.8)
	k.T = Transform3D.IDENTITY
	var w := {"w": R.GOUD[3]}
	k.pix(V(-24, 20, 0), ["..w", ".w.", "w..", "w..", "w..", ".w.", "..w"], w, true)
	k.pix(V(24, 14, 0), ["w..", ".w.", "..w", "..w", "..w", ".w.", "w.."], w, true)
	return k.plaat()

static func bal() -> Object:
	var k := Klei.new()
	k.stel(V(0, 20, 0), V(38, 0, -28))
	var kl := [[R.ROOD, 2], [R.WIT, 1], [P.BLAUW, 2], [R.WIT, 1], [R.GOUD, 2], [R.WIT, 1]]
	var v := k.bol(Vector3.ZERO, V(20, 20, 20), R.WIT, 1)
	v.verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if absf(l.y) > 19.2 else kl[posmod(floori(atan2(l.z, l.x) / TAU * 6.0), 6)]
	v.glans = 2.0
	return k.plaat()

static func bil() -> Object:
	var k := Klei.new()
	var v := R.BRUIN
	k.maat = 0.96
	# een beer van achteren: hij zoekt iets, en kijkt om wie daar staat
	k.groep = 1
	k.bol(V(0, 20, -14), V(14, 12, 14), v, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 2 if s < 0 else 3
		k.staf(V(s * 7, 12, 0), V(s * 9.4, 4, 2), 6.0, 5.0, v, 2)
		k.bol(V(s * 10, 3.4, 5), V(5.4, 3.8, 4.8), v, 4, 1.0)
	k.groep = 4
	k.bol(V(0, 20, 0), V(15.4, 13.4, 11.6), v, 2)
	for s: float in [-1.0, 1.0]: k.bol(V(s * 6.8, 18.4, 3), V(9.0, 9.6, 9.4), v, 1, 1.6)
	# een staartje als een pluisbal
	k.groep = 5
	k.bol(V(0, 27.4, 11.4), V(4.8, 4.6, 4.4), v, 1).verf = R.blaadjes(2, 2.0)
	# zijn kop
	var m := V(8.6, 41, -14)
	k.groep = 6
	for q: Array in [[-7.0, 7.4], [8.0, 6.4]]:
		k.groep = 6
		k.bol(m + V(q[0], q[1], -2), V(4.2, 4.2, 2.6), v, 2)
		k.vlek(m + V(q[0], q[1], 0.6), V(2.4, 2.4, 2.0), P.ROZE, 2)
	k.groep = 7
	k.bol(m, V(11.4, 10, 9.4), v, 2)
	k.bol(m + V(1, -3.6, 7), V(5.6, 4.2, 4.0), P.PLEISTER, 1, 1.0)
	k.kijk(m, -5.0, 2.6, 4)
	k.kijk(m, 6.4, 2.6, 4)
	k.op(m, 1.5, -2.6, ["XXXX", "XXXX", ".XX."], {"X": v[5]})
	k.op(m, 1.5, -6.4, ["X..X", ".XX."], {"X": v[5]})
	var b := V(0, 18, 12)
	for s: float in [-1.0, 1.0]: k.blos(b, s * 8.4, -1.0, P.ROZE[2])
	return k.plaat()

static func bril() -> Object:
	var k := Klei.new()
	k.stel(V(0, 11.4, 6), V(-8, -12, 0))
	var m := R.ROOD
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.bus(V(s * 12.6, 0, 0), 0.8, 9.4, 9.4, P.WATER, 0, 0.3, V(90, 0, 0)).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x + l.z + 2.0, 12.0) > 4.6 else 0
		k.groep = 3
		k.ring(V(s * 12.6, 0, 0), 9.8, 1.8, m, 2, V(90, 0, 0)).glans = 1.0
		k.slang([V(s * 22.0, 2, 0), V(s * 23.4, 2.4, -2), V(s * 20, 1.4, -24), V(s * 19, -5, -30)], [1.7, 1.6, 1.4, 1.5], m, 2, 0.3)
	k.slang(Klei.bocht([V(-3.6, 2.4, 0), V(0, 4.4, 0.6), V(3.6, 2.4, 0)], 3), 1.6, m, 2)
	return k.plaat()

static func bed() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.draai(-34)
	var h := P.HOUT
	for x: float in [-23.0, 23.0]: for z: float in [-12.0, 12.0]: k.staf(V(x, 0, z), V(x, 24 if x < 0 else 15, z), 2.0, 2.0, h, 3)
	for z: float in [-12.0, 12.0]: k.bol(V(-23, 26, z), V(2.8, 2.8, 2.8), h, 2)
	k.doos(V(-23, 17, 0), V(1.5, 7.0, 12), h, 2, 0.8).verf = R.planken(2, 6.0, 1)
	k.doos(V(23, 10, 0), V(1.5, 4.4, 12), h, 2, 0.8)
	k.doos(V(0, 6.6, 0), V(23, 2.0, 12.6), h, 3, 0.6)
	k.groep = 1
	k.doos(V(0, 10.6, 0), V(21.4, 3.6, 12), R.WIT, 2, 2.0)
	k.groep = 2
	k.doos(V(6, 12.4, 0), V(15.6, 4.6, 13.4), P.BLAUW, 2, 2.6).verf = func(l: Vector3) -> Variant:
		if l.x < -11.6: return [R.WIT, 1]
		var a := floori((l.x + 1.0) / 6.0)
		var b := floori((l.z + l.y + 30.0) / 6.0)
		var u := Vector2(fposmod(l.x + 1.0, 6.0) - 3.0, fposmod(l.z + l.y + 30.0, 6.0) - 3.0)
		return [R.GOUD, 1] if u.length() < 1.3 and posmod(a + b, 2) == 0 else null
	k.groep = 3
	k.doos(V(-15.4, 16, 0), V(5.2, 3.2, 9.6), R.WIT, 1, 3.0, V(0, 0, -12))
	return k.plaat()

static func boek() -> Object:
	var k := Klei.new()
	k.stel(V(0, 20.5, 0), V(-10, -32, 0))
	var b := P.BLAUW
	k.doos(V(0, 0, 0), V(14.2, 18.2, 4.2), R.WIT, 2, 0.5).verf = func(l: Vector3) -> int: return 1 if posmod(floori(l.z * 1.2), 2) == 0 else 0
	k.groep = 1
	for s: float in [-1.0, 1.0]: k.doos(V(0.6, 0, s * 5.0), V(16, 20, 1.1), b, 3, 0.6).verf = func(l: Vector3) -> Variant:
		if s < 0.0: return null
		if l.x < -10.6: return 1
		var r := maxf(absf(l.x - 2.4) - 10.0, absf(l.y) - 16.6)
		return [R.GOUD, 2] if r > -1.4 and r < 0.0 else null
	k.bus(V(-15.0, 0, 0), 20, 5.8, 5.8, b, 3, 0.8)
	k.groep = 2
	var ster: Array = []
	for i in 10:
		var r := 7.0 if i % 2 == 0 else 3.1
		ster.append([sin(TAU * i / 10.0) * r, cos(TAU * i / 10.0) * r])
	k.plank(ster, 0.5, R.GOUD, 2, 0.3, V(2.4, 2, 6.3))
	k.groep = 3
	k.doos(V(8, -21, 1), V(1.6, 4.0, 0.5), R.ROOD, 2, 0.3)
	return k.plaat()

static func brug() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.bol(V(0, -1.6, 2), V(25, 2.6, 24), P.WATER, 3).verf = func(l: Vector3) -> int: return -2 if posmod(floori(l.z / 3.0), 3) == 0 and Ruis.punt(floori(l.x / 6.0), floori(l.z / 3.0), 2) < 0.42 else 0
	k.draai(-22)
	k.groep = 1
	var boog: Array = []
	for i in 13:
		var t := i / 12.0
		boog.append([lerpf(-29, 29, t), 6.0 + sin(t * PI) * 13.0])
	boog.append([29, -1])
	boog.append([16, -1])
	for i in 9: boog.append([cos(PI * i / 8.0) * 14.0, sin(PI * i / 8.0) * 12.0])
	boog.append([-16, -1])
	boog.append([-29, -1])
	var steen := func(l: Vector3) -> Variant:
		if Vector2(l.x, l.y).length() < 17.6 and l.y > 0.0: return [P.STEEN, 2 if fposmod(atan2(l.y, l.x) * 5.4, 1.0) > 0.18 else 4]
		var r := floori(l.y / 4.0)
		if fposmod(l.y, 4.0) < 0.9 or fposmod(l.x + (3.5 if r % 2 else 0.0), 7.0) < 0.9: return 1
		return 0
	k.plank(boog, 9.0, P.ROTS, 2, 0.6).verf = steen
	# de leuningen
	for s: float in [1.0, -1.0]:
		k.groep = 2 if s > 0 else 3
		var l: Array = []
		for i in 9:
			var t := i / 8.0
			l.append(V(lerpf(-28, 28, t), 13.0 + sin(t * PI) * 13.0, s * 8.4))
		k.slang(l, 1.5, R.ROOD, 2)
		for i in [0, 2, 4, 6, 8]: k.staf(l[i], l[i] - V(0, 7, 0), 1.5, 1.5, R.ROOD, 2)
	return k.plaat()

static func brood() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.draai(-26)
	var korst := R.ORANJE
	var kruim := func(l: Vector3) -> Variant: return 1 if Ruis.punt(floori(l.y / 1.6), floori(l.z / 1.6), 3) < 0.18 else 0
	# van boven sneetjes in de korst
	var schil := func(l: Vector3) -> Variant:
		var u := fposmod(l.x + l.z * 0.55 + 1.0, 11.0)
		if l.y > 3.4 and absf(l.z) < 9.4 and u < 3.0: return [P.ZAND, 1 if u < 2.2 else 3]
		return null
	k.doos(V(-2, 9, 0), V(21, 9, 11), korst, 3, 5.0)
	k.bol(V(-2, 15, 0), V(22.5, 9.5, 13), korst, 3, 4.0).verf = schil
	k.doos(V(28, 12, 0), V(11, 30, 20), R.GOUD, 1, 0.1).weg = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant: return [korst, 3] if Vector2(l.z / 12.6, (l.y - 1.0) / 11.4).length() > 0.84 else [P.ZAND, 1 + kruim.call(l)]
	# en een plakje ervoor
	k.groep = 2
	k.stel(V(25, 2.2, 15), V(-76, 0, 20))
	k.plank(Klei.rondom([[-9, -9], [-9, 2], [-11, 6], [-6, 11], [6, 11], [11, 6], [9, 2], [9, -9]], 3), 1.7, korst, 3, 0.8).verf = func(l: Vector3) -> Variant: return [P.ZAND, 1] if Vector2(l.x / 10.4, (l.y - 1.0) / 10.6).length() < 0.84 and l.z > 0.6 else null
	return k.plaat()
