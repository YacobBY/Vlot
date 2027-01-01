# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 8, de dingen die in de verhalen van Los van letter wisselen: stoep vest feest mest boem kast kwast spook spoor tegel zegel kegel tafel wafel hamer ladder adder doos kok
## deur vogel kam.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"stoep": stoep, "vest": vest, "feest": feest, "mest": mest, "boem": boem, "kast": kast, "kwast": kwast, "spook": spook, "spoor": spoor, "tegel": tegel,
	"zegel": zegel, "kegel": kegel, "tafel": tafel, "wafel": wafel, "hamer": hamer, "ladder": ladder, "adder": adder, "doos": doos, "kok": kok, "deur": deur, "vogel": vogel, "kam": kam}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func stoep() -> Object:
	var k := Klei.new()
	k.draai(-45)
	# tegels met een stoeprand, en een randje straat
	k.doos(V(-2, 4, 0), V(15, 4, 19), P.STEEN, 2, 0.5).verf = func(l: Vector3) -> Variant:
		if l.y < 2.6: return 1
		var a := floori((l.x + 30.0) / 9.6)
		var b := floori((l.z + 30.0 + (4.8 if a % 2 else 0.0)) / 9.6)
		if fposmod(l.x + 30.0, 9.6) < 0.9 or fposmod(l.z + 30.0 + (4.8 if a % 2 else 0.0), 9.6) < 0.9: return [P.STEEN, 4]
		return [0, -1, 1][int(Ruis.punt(a, b, 3) * 3.0)]
	k.groep = 1
	k.doos(V(15, 4.2, 0), V(2.4, 4.4, 19.2), R.WIT, 3, 0.8).verf = func(l: Vector3) -> int: return 1 if fposmod(l.z + 2.0, 12.8) < 0.9 else 0
	k.groep = 2
	k.doos(V(21.6, 1.0, 0), V(4.6, 1.0, 19), P.GROT, 2, 0.4)
	# een paardenbloem tussen de tegels
	k.groep = 3
	k.staf(V(-6.6, 8, 6), V(-6.4, 15, 6), 0.9, 0.8, R.GROEN, 3)
	R.blad(k, V(-6.6, 8.4, 6), V(-11, 11, 10), 3.0, R.GROEN, 2)
	R.blad(k, V(-6.6, 8.4, 6), V(-1, 11, 8), 3.0, R.GROEN, 2)
	k.groep = 4
	k.bol(V(-6.4, 16.4, 6), V(3.8, 2.8, 3.8), R.GOUD, 2).verf = R.blaadjes(2, 1.6)
	return k.plaat()

static func vest() -> Object:
	var k := Klei.new()
	k.stel(V(0, 1, 0), V(0, -8, 0))
	var b := P.MOS
	var brei := func(l: Vector3) -> Variant:
		if l.y < 4.4: return [b, 3 + (1 if fposmod(l.x, 2.4) < 1.0 else 0)]
		var u := fposmod(l.x + 50.0, 9.0) - 4.5                    # ruiten op de borst
		var w := fposmod(l.y + 3.0, 12.0) - 6.0
		if absf(l.x) > 2.4 and absf(u) / 4.5 + absf(w) / 6.0 < 0.72 and l.y > 7.0 and l.y < 30.0: return [R.GOUD, 2]
		return 1 if fposmod(l.x + fposmod(floorf(l.y / 2.0), 2.0), 3.0) < 1.0 else 0
	# de rug, die je door de hals ziet
	k.groep = 1
	k.plank(Klei.rondom([[-13, 2], [-13, 20], [-9.6, 28], [-13, 42], [-6, 43], [0, 40.6], [6, 43], [13, 42], [9.6, 28], [13, 20], [13, 2]], 2), 3.0, b, 4, 2.0, V(0, 0, -5))
	# twee panden zonder mouwen, met een v-hals
	k.groep = 2
	k.plank([[-15, 0], [-15, 19], [-12.6, 24], [-11, 30], [-13.4, 40], [-12, 42.6], [-5.4, 43], [0, 24], [5.4, 43], [12, 42.6], [13.4, 40], [11, 30], [12.6, 24], [15, 19], [15, 0]], 4.6, b, 2, 3.6, V(0, 0, 2)).verf = brei
	k.groep = 3
	for s: float in [-1.0, 1.0]: k.staf(V(s * 5.0, 42.6, 4.4), V(0, 24, 7.0), 1.5, 1.5, b, 4)
	k.staf(V(0, 24, 7.0), V(0, 1, 7.0), 1.5, 1.5, b, 4)
	k.groep = 4
	for y: float in [5.0, 12.0, 19.0]: k.bol(V(0, y, 8.6), V(1.9, 1.9, 1.1), P.HOUT, 0)
	return k.plaat()

static func feest() -> Object:
	var k := Klei.new()
	k.maat = 0.85
	k.draai(-8)
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 25, 0, 0), V(s * 25, 46, 0), 1.5, 1.4, P.HOUT, 3)
		k.bol(V(s * 25, 47.4, 0), V(2.4, 2.4, 2.4), R.GOUD, 2)
	# een slinger met vlaggetjes
	var kl := [[R.ROOD, 2], [R.GOUD, 2], [P.BLAUW, 2], [P.MINT, 2], [P.ROZE, 3], [R.GOUD, 2], [P.LILA, 3]]
	var was := V(-25, 44, 0)
	for i in 7:
		var x := lerpf(-25.0, 25.0, (i + 1) / 7.0)
		var nu := V(x, 44.0 - sin(PI * (i + 1) / 7.0) * 9.0, 0)
		k.groep = 2
		k.staf(was, nu, 0.8, 0.8, P.HOUT, 5)
		k.groep = 3 + i
		var m := (was + nu) * 0.5
		k.plank([[-3.1, 0], [3.1, 0], [0, -8.4]], 0.7, kl[i][0], kl[i][1], 0.3, m, V(0, 0, rad_to_deg(atan2(nu.y - was.y, nu.x - was.x))))
		was = nu
	# twee lampionnen
	for q: Array in [[-11, 14, 6, R.ORANJE], [10, 12, 8, P.ROZE]]:
		k.groep += 1
		k.bol(V(q[0], q[1], q[2]), V(7.4, 8.0, 7.4), q[3], 2).verf = func(l: Vector3) -> int: return 1 if fposmod(atan2(l.z, l.x) * 2.6, 1.0) < 0.2 else 0
		k.groep += 1
		k.bus(V(q[0], q[1] + 8.0, q[2]), 1.0, 3.4, 3.0, P.HOUT, 4, 0.5)
		k.bus(V(q[0], q[1] - 7.8, q[2]), 1.0, 3.0, 3.4, P.HOUT, 4, 0.5)
		k.lijn(V(q[0], q[1] + 9, q[2]), V(q[0], 36.0, 0.6), P.HOUT[5])
	# confetti
	for q: Array in [[-18, 3, 12, 0], [-3, 2, 16, 2], [18, 3, 14, 1], [1, 9, 8, 4], [22, 8, 9, 3], [-21, 12, 6, 2], [-1, 22, 6, 6]]: k.pix(V(q[0], q[1], q[2]), ["XX"], {"X": kl[q[3]][0][2]}, true)
	return k.plaat()

static func mest() -> Object:
	var k := Klei.new()
	var b := R.BRUIN
	var stro := func(l: Vector3) -> Variant:
		var s := Ruis.punt(floori((l.x + l.y * 0.5) / 3.6), floori((l.y - l.x * 0.34) / 1.3) + floori(l.z / 3.0) * 17, 7)
		return [R.GOUD, 3] if s < 0.13 else (1 if s < 0.34 else (-1 if s > 0.84 else 0))
	for q: Array in [[0, 7, 0, 22, 11, 17], [-12, 5, 5, 12, 8, 11], [12, 5, 5, 12, 8, 11], [-1, 15, -1, 13, 9, 11]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[4], q[5]), b, 3, 4.0).verf = stro
	for q: Array in [[V(-18, 7, 10), V(-26, 9, 12)], [V(-7, 22, 2), V(-13, 27, 2)], [V(5, 22, 2), V(9, 27, 3)], [V(-10, 4, 16), V(-15, 1, 21)], [V(9, 4, 15), V(12, 1, 21)], [V(18, 9, 6), V(25, 12, 7)]]: k.lijn(q[0], q[1], R.GOUD[3])
	var vl := {"X": R.INKT[4], "w": P.WATER[3], "r": R.ROOD[2]}
	k.pix(V(-13, 34, 2), ["ww.ww", "wwXww", ".XXXr", ".XXX."], vl, true)
	k.pix(V(15, 30, 2), ["ww.ww", "wwXww", "rXXX.", ".XXX."], vl, true)
	for x: float in [-1.0, 7.0]: k.pix(V(x, 35 - x * 0.3, 0), [".g..", "gg..", "g...", "gg..", ".gg.", "..g.", ".gg."], {"g": P.MOS[3]}, true)
	return k.plaat()

static func boem() -> Object:
	var k := Klei.new()
	k.zweeft = 2.0
	k.stel(V(0, 25, 0), V(-28, 0, 8))
	# een ster van vuur, met een wolk erachter
	k.groep = 1
	for i in 11:
		var h := TAU * i / 11.0
		k.bol(V(cos(h) * 15.0, sin(h) * 14.4, -5), Vector3.ONE * (6.6 + 1.2 * (i % 3)), R.WIT, 2, 3.0)
	for i in 3:
		k.groep = 2 + i
		var s: float = [1.0, 0.72, 0.42][i]
		var om: Array = []
		for j in 18:
			var r: float = ([26.0, 22.0, 25.0, 21.0, 23.6][(j / 2) % 5] if j % 2 == 0 else 13.0) * s
			om.append([sin(TAU * j / 18.0) * r, cos(TAU * j / 18.0) * r])
		k.plank(om, 1.3, [R.ROOD, R.ORANJE, R.GOUD][i], [2, 1, 1][i], 0.7, V(0, 0, 2.0 + i * 2.4)).vlak = true
	return k.plaat()

static func kast() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	k.draai(-30)
	var h := P.HOUT
	k.doos(V(0, 27, 0), V(16, 24, 9), h, 3, 0.8).verf = R.planken(2, 6.0, 1)
	k.doos(V(0, 51.6, 0), V(18, 1.9, 11), h, 2, 0.9)
	k.doos(V(0, 4.4, 0), V(17, 1.8, 10), h, 2, 0.8)
	for q: Array in [[-14, 7], [14, 7], [14, -7]]: k.staf(V(q[0], 0.8, q[1]), V(q[0], 4, q[1]), 2.0, 2.2, h, 4)
	# twee deuren met een vlak erin, en knoppen
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.doos(V(s * 7.8, 27.6, 9.0), V(7.0, 21, 1.0), h, 2, 0.5).verf = func(l: Vector3) -> int:
			var r := maxf(absf(l.x) - 7.0, absf(absf(l.y) - 10.0) - 9.6)
			return 1 if absf(r + 2.6) < 0.5 or absf(l.y) < 0.6 else 0
		k.groep = 3
		k.bol(V(s * 2.6, 27, 11.0), V(1.5, 1.5, 1.5), R.GOUD, 2)
	return k.plaat()

static func kwast() -> Object:
	var k := Klei.new()
	k.stel(V(-13, 5, 4), V(-22, 0, -40))
	# haar met verf, een blikken bandje en een steel
	k.slang([V(0, 0, 0), V(0, 6, 0), V(0, 14, 0)], [1.4, 4.4, 5.2], P.BLAUW, 3, 1.0)
	k.vormen[-1].verf = func(l: Vector3) -> Variant: return 1 if fposmod(l.x * 0.77 - l.y * 0.64, 2.6) < 0.9 else 0
	k.groep = 1
	k.bus(V(0, 18, 0), 4.4, 5.8, 4.6, R.METAAL, 2, 0.6).verf = func(l: Vector3) -> int: return 1 if absf(absf(l.y) - 2.0) < 0.5 else 0
	k.groep = 2
	k.slang([V(0, 23, 0), V(0, 32, 0), V(0, 50, 0)], [3.2, 4.0, 2.2], P.HOUT, 2, 1.0)
	k.vormen[-1].glans = 1.0
	# een veeg verf op de vloer
	k.T = Transform3D.IDENTITY
	k.groep = 3
	k.slang(Klei.bocht([V(-24, 0.7, 14), V(-16, 0.7, 10), V(-9, 0.7, 13), V(0, 0.7, 10)], 3), [1.6, 2.4, 2.8, 3.0, 3.0, 3.0, 2.8, 2.6, 2.2, 1.4], P.BLAUW, 3, 0.5)
	return k.plaat()

static func spook() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.zweeft = 7.0
	k.stel(V(0, 0, 0), V(0, -12, 0))
	var w := R.WIT
	k.bol(V(0, 31, 0), V(14, 14, 13), w, 1)
	k.bus(V(0, 18, 0), 12, 17, 13, w, 1, 1.0).vloei = 4.0
	for i in 9:
		var h := TAU * i / 9.0 + 0.2
		k.staf(V(cos(h) * 13.4, 12, sin(h) * 12.4), V(cos(h) * 15.4, 3.4 + 1.6 * (i % 2), sin(h) * 14.4), 4.4, 3.2, w, 1, 2.4)
	k.bus(V(0, 2, 0), 5, 12, 10, w, 4, 1.0).weg = true
	# armpjes omhoog
	for s: float in [-1.0, 1.0]: k.slang([V(s * 11, 24, 2), V(s * 19, 28, 4), V(s * 21, 33, 5)], [5.2, 4.4, 3.4], w, 1, 2.0)
	var m := V(0, 31, 0)
	k.kijk(m, -4.6, 0.6, 5)
	k.kijk(m, 5.4, 0.6, 5)
	k.op(m, 0.6, -6.2, [".XX.", "XXXX", "XrrX", ".XX."], {"X": R.INKT[4], "r": P.ROZE[3]})
	k.blos(m, -8.4, -3.6, P.ROZE[1])
	k.blos(m, 9.0, -3.6, P.ROZE[1])
	return k.plaat()

static func spoor() -> Object:
	var k := Klei.new()
	k.draai(-32)
	# grind, bielzen en twee rails
	k.doos(V(0, 1.2, 0), V(26, 1.4, 15), P.ROTS, 2, 1.4).verf = func(l: Vector3) -> int: return [0, 1, -1, 0, 1][int(Ruis.punt(floori(l.x / 1.8), floori(l.z / 1.8), 5) * 5.0)]
	for i in 5:
		k.groep = 1
		k.doos(V(-20.6 + i * 10.3, 3.4, 0), V(3.2, 1.4, 13.4), P.HOUT, 4, 0.5).verf = R.planken(0, 3.2, 2, i)
	for z: float in [-7.4, 7.4]:
		k.groep = 2 if z < 0 else 3
		k.doos(V(0, 5.6, z), V(26.6, 1.0, 1.0), R.METAAL, 3, 0.3)
		k.doos(V(0, 7.0, z), V(26.6, 0.9, 1.7), R.METAAL, 1, 0.5)
	return k.plaat()

static func tegel() -> Object:
	var k := Klei.new()
	# een tegeltje van Delfts blauw, schuin tegen niets
	k.stel(V(0, 20, 0), V(-20, -22, 0))
	var b := P.BLAUW
	k.doos(V(0, 0, 0), V(18, 20, 2.4), R.WIT, 1, 0.9).verf = func(l: Vector3) -> Variant:
		if l.z < 1.6: return 1
		var q := Vector2(l.x / 18.0, l.y / 20.0)
		var r := maxf(absf(q.x), absf(q.y))
		if r > 0.80 and r < 0.88: return [b, 2]
		var hoek := Vector2(absf(q.x) - 0.78, absf(q.y) - 0.78).length()
		if hoek < 0.30 and r < 0.80: return [b, 3] if hoek > 0.19 or hoek < 0.09 else null
		# een molentje in het midden
		var p := Vector2(l.x, l.y + 2.0)
		if p.y < 2.0 and p.y > -7.4 and absf(p.x) < 2.2 + (2.0 - p.y) * 0.24: return [b, 3]
		var w := p - Vector2(0, 3.4)
		if (absf(w.x - w.y) < 1.2 or absf(w.x + w.y) < 1.2) and w.length() < 7.4: return [b, 4]
		if absf(p.y + 8.0) < 0.7 and absf(p.x) < 9.0: return [b, 2]
		return null
	return k.plaat()

static func zegel() -> Object:
	var k := Klei.new()
	k.stel(V(0, 21, 0), V(-22, -16, 4))
	# een postzegel met tandjes, en een boot erop
	var om: Array = []
	var nx := 7
	var ny := 8
	for i in nx * 2: om.append([-15.4 + i * 30.8 / (nx * 2 - 1), 19.0 if i % 2 == 0 else 17.2])
	for i in ny * 2: om.append([15.4 if i % 2 == 0 else 13.6, 17.4 - i * 34.8 / (ny * 2 - 1)])
	for i in nx * 2: om.append([15.4 - i * 30.8 / (nx * 2 - 1), -19.0 if i % 2 == 0 else -17.2])
	for i in ny * 2: om.append([-15.4 if i % 2 == 0 else -13.6, -17.4 + i * 34.8 / (ny * 2 - 1)])
	k.plank(om, 0.9, R.WIT, 1, 0.3).verf = func(l: Vector3) -> Variant:
		if l.z < 0.2 or absf(l.x) > 11.4 or absf(l.y) > 14.6: return null
		if l.y < -7.0 + sin(l.x * 0.9) * 0.8: return [P.BLAUW, 3]
		if l.y < -3.0 and absf(l.x) < 7.4 + l.y * 0.7 + 3.0: return [R.ROOD, 3]
		if absf(l.x) < 0.7 and l.y < 9.0: return [P.HOUT, 5]
		if l.x > 0.7 and l.x < 7.4 - (l.y + 2.0) * 0.62 and l.y > -2.0: return [R.WIT, 0]
		if l.x < -0.7 and l.x > -5.6 + (l.y + 2.0) * 0.56 and l.y > -2.0: return [R.GOUD, 1]
		if Vector2(l.x - 7.4, l.y - 10.4).length() < 2.6: return [R.GOUD, 2]
		return [P.BLAUW, 1]
	return k.plaat()

static func kegel() -> Object:
	var k := Klei.new()
	var w := R.WIT
	k.stel(V(0, 0, 0), V(0, 0, -4))
	k.bol(V(0, 17, 0), V(11, 18, 11), w, 1)
	k.slang([V(0, 26, 0), V(0, 38, 0)], [7.6, 4.6], w, 1, 3.0)
	k.bol(V(0, 45, 0), V(7.0, 8.0, 7.0), w, 1, 3.0)
	k.doos(V(0, -5, 0), V(20, 5.6, 20), w, 3, 0.1).weg = true
	k.vormen[0].glans = 2.0
	k.vlek(V(0, 36.0, 0), V(20, 1.7, 20), R.ROOD, 2)
	k.vlek(V(0, 40.6, 0), V(20, 1.5, 20), R.ROOD, 2)
	return k.plaat()

static func tafel() -> Object:
	var k := Klei.new()
	k.draai(-34)
	var h := P.HOUT
	for x: float in [-17.0, 17.0]: for z: float in [-10.0, 10.0]:
		k.groep += 1
		k.slang([V(x, 1.6, z), V(x, 20, z)], [2.0, 2.6], h, 3)
	k.groep = 6
	k.doos(V(0, 19.6, 0), V(18, 2.4, 11), h, 4, 0.5)
	k.groep = 7
	k.doos(V(0, 23.4, 0), V(22, 1.7, 14.4), h, 2, 1.2).verf = R.planken(2, 7.2, 0)
	# een loper en een appel
	k.groep = 8
	k.doos(V(0, 25.3, 0), V(7.4, 0.5, 14.8), R.WIT, 2, 0.3).verf = func(l: Vector3) -> Variant: return [R.ROOD, 1] if absf(absf(l.x) - 5.4) < 0.8 else null
	k.doos(V(0, 22.4, 14.9), V(7.4, 3.4, 0.5), R.WIT, 2, 0.3).verf = func(l: Vector3) -> Variant: return [R.ROOD, 1] if absf(absf(l.x) - 5.4) < 0.8 else null
	k.groep = 9
	k.bol(V(0, 30, 1), V(5.0, 4.9, 5.0), R.ROOD, 2).glans = 2.0
	k.staf(V(0, 34, 1), V(1, 37.4, 1), 0.9, 0.8, P.HOUT, 5)
	return k.plaat()

static func wafel() -> Object:
	var k := Klei.new()
	k.stel(V(0, 13, 0), V(-46, -12, 20))
	var w := R.ORANJE
	k.doos(V(0, 0, 0), V(19, 19, 3.4), w, 2, 2.4)
	for i in 4: for j in 4: k.doos(V(-13.2 + i * 8.8, -13.2 + j * 8.8, 4.2), V(3.0, 3.0, 2.6), w, 4, 0.8).weg = true
	# een toef slagroom met een aardbei
	k.groep = 1
	for q: Array in [[-5.4, 3, 4.6], [4.6, 5, 4.6], [0, -4, 4.4]]: k.bol(V(q[0], q[1], 5.4), V(q[2] + 1.2, q[2] + 1.2, q[2]), R.WIT, 1, 1.0)
	k.groep = 2
	k.slang([V(0, 2, 9), V(0.4, 7, 13)], [5.0, 2.0], R.ROOD, 2, 1.0)
	for w2 in k.vormen.slice(-1): w2.verf = func(l: Vector3) -> Variant: return [R.GOUD, 1] if Ruis.punt(floori(l.x / 1.6), floori(l.y / 1.6), 3) < 0.13 else null
	k.groep = 3
	for h: float in [0.0, 120.0, 240.0]: k.staf(V(0, 1.0, 9), V(cos(deg_to_rad(h)) * 4.4, 0.4 + sin(deg_to_rad(h)) * 3.0, 12.4), 1.3, 0.6, R.GROEN, 2)
	return k.plaat()

static func hamer() -> Object:
	var k := Klei.new()
	k.stel(V(-11, 4, 2), V(-26, 0, -34))
	k.slang([V(0, 0, 0), V(0, 14, 0), V(0, 38, 0)], [2.9, 2.7, 2.1], P.HOUT, 2, 0.5)
	k.vlek(V(0, 5, 0), V(8, 8.6, 8), R.ROOD, 2)
	k.groep = 1
	var m := R.METAAL
	k.doos(V(0, 41, 0), V(5.0, 4.6, 4.2), m, 3, 1.2)
	k.bus(V(10.4, 41, 0), 5.0, 4.0, 4.6, m, 3, 0.8, V(0, 0, -90))
	k.bus(V(15.6, 41, 0), 1.7, 5.8, 5.8, m, 2, 0.8, V(0, 0, -90))
	# de klauw
	for z: float in [-1.9, 1.9]: k.slang(Klei.bocht([V(-3, 42.4, z), V(-10, 43.4, z), V(-17, 38.4, z * 1.5)], 4), [3.0, 2.9, 2.7, 2.5, 2.2, 1.8, 1.5, 1.2, 0.7], m, 3, 0.5)
	return k.plaat()

static func ladder() -> Object:
	var k := Klei.new()
	k.stel(V(0, 0, 4), V(-14, -24, 9))
	var h := P.HOUT
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.slang([V(s * 9.4, 1, 0), V(s * 7.4, 60, 0)], [2.2, 2.0], h, 2)
	k.groep = 0
	for i in 6: k.staf(V(-9 + i * 0.2, 8 + i * 9.2, 0), V(9 - i * 0.2, 8 + i * 9.2, 0), 1.7, 1.7, h, 3)
	return k.plaat()

static func adder() -> Object:
	var k := Klei.new()
	# lang en slank, met een zigzag op zijn rug
	var l := Klei.bocht([V(-27, 1.6, -2), V(-19, 2.6, 8), V(-8, 3.0, 2), V(2, 3.0, 13), V(13, 3.2, 6), V(16, 9, 2), V(18, 18, 3)], 6)
	var som := 0.0
	for i in l.size() - 1:
		var t := float(i) / l.size()
		var d := lerpf(0.8, 4.3, minf(1.0, t * 2.6))
		k.staf(l[i], l[i + 1], d, lerpf(0.8, 4.3, minf(1.0, (t + 0.03) * 2.6)), P.ROTS, 1, 0.3)
		som += (l[i + 1] as Vector3).distance_to(l[i])
	# de zigzag ligt erbovenop
	k.groep = 1
	for i in range(3, l.size() - 1):
		var a: Vector3 = l[i]
		var langs := ((l[i] as Vector3) - (l[i - 1] as Vector3)).normalized()
		var op_ := V(0, 1, 0.5) if i < 30 else V(0, 0.2, 1)
		var dwars := langs.cross(op_).normalized()
		var s := 1.0 if i % 2 else -1.0
		var d := lerpf(0.8, 4.3, minf(1.0, float(i) / l.size() * 2.6))
		var b: Vector3 = l[i + 1]
		k.staf(a + op_.normalized() * d * 0.82 + dwars * s * d * 0.42, b + op_.normalized() * d * 0.82 - dwars * s * d * 0.42, 1.25, 1.25, R.INKT, 2, 0.2)
	k.groep = 2
	var m := V(20, 22, 7)
	k.bol(m, V(8.0, 5.8, 7.0), P.ROTS, 1)
	k.kijk(m, -2.0, 1.8, 4)
	k.kijk(m, 5.0, 1.8, 4)
	k.op(m, 1.4, -2.8, ["X...X", ".XXX."], {"X": P.ROTS[5]})
	k.groep = 3
	k.slang([V(25, 19, 12), V(30, 17, 14)], 0.8, R.ROOD, 2)
	k.slang([V(30, 17, 14), V(33, 18.4, 14)], 0.6, R.ROOD, 2)
	k.slang([V(30, 17, 14), V(32.6, 15, 14.6)], 0.6, R.ROOD, 2)
	return k.plaat()

static func doos() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-38)
	var d := P.HOUT
	k.doos(V(0, 11, 0), V(17, 11, 14), d, 1, 0.5).verf = func(l: Vector3) -> Variant: return [P.ZAND, 1] if absf(l.x) < 2.6 and l.z > 13.0 else null
	k.doos(V(0, 15, 0), V(15.4, 10, 12.4), d, 4, 0.3).weg = true
	# vier flappen open
	for q: Array in [[V(0, 22, 14), V(62, 0, 0), V(16.6, 0.7, 5.6), V(0, 0, 5.4)], [V(0, 22, -14), V(-62, 0, 0), V(16.6, 0.7, 5.6), V(0, 0, -5.4)], [V(17, 22, 0), V(0, 0, -62), V(5.6, 0.7, 13.6), V(5.4, 0, 0)], [V(-17, 22, 0), V(0, 0, 62), V(5.6, 0.7, 13.6), V(-5.4, 0, 0)]]:
		k.groep += 1
		var was := k.T
		k.T = was * Transform3D(Klei.graden(q[1] * 0.5), q[0])
		k.doos(q[3], q[2], d, 1, 0.4)
		k.T = was
	return k.plaat()

static func kok() -> Object:
	var k := Klei.new()
	var v := R.BRUIN
	k.maat = 0.94
	# een beertje met een koksmuts en een pollepel
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 5.4, 8, 0), V(s * 6, 3.4, 2), 4.6, 4.0, v, 3)
		k.bol(V(s * 6.4, 2.6, 4), V(4.6, 2.8, 5.0), v, 4)
	k.groep = 2
	k.bol(V(0, 14, 0), V(11.4, 11, 9.4), R.WIT, 1)
	k.bol(V(0, 9, 0), V(12, 7, 10), R.WIT, 1, 3.0)
	for y: float in [9.0, 15.0]: for s: float in [-1.0, 1.0]: k.vlek(V(s * 2.8, y, 9.4), V(1.1, 1.1, 2.0), R.INKT, 2)
	k.groep = 3
	k.ring(V(0, 22.4, 1), 6.4, 2.2, R.ROOD, 2)
	# armen: een lepel in de ene poot
	k.groep = 4
	k.slang([V(-9, 18, 2), V(-15, 13, 6), V(-10, 10, 10)], [3.8, 3.4, 3.0], R.WIT, 2, 0.6)
	k.bol(V(-9.6, 9.6, 10.8), V(3.0, 2.8, 2.8), v, 3)
	k.groep = 5
	k.slang([V(17, 14, 9), V(19, 36, 7)], 1.3, P.HOUT, 2)
	k.bol(V(19.4, 40, 7), V(4.0, 5.2, 1.9), P.HOUT, 2)
	k.groep = 6
	k.slang([V(9, 18, 2), V(16, 15, 6), V(17, 21, 9)], [3.8, 3.4, 3.0], R.WIT, 2, 0.6)
	k.bol(V(17.4, 23, 9.4), V(3.2, 3.0, 3.0), v, 3)
	# de kop
	var m := V(0, 33, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 7
		k.bol(m + V(s * 9.4, 8.0, -1), V(4.0, 4.0, 2.4), v, 2)
		k.vlek(m + V(s * 9.4, 8.0, 1.4), V(2.3, 2.3, 1.8), P.ROZE, 1)
	k.groep = 8
	k.bol(m, V(12, 10.4, 10), v, 2)
	k.bol(m + V(0, -3.6, 7.4), V(5.8, 4.2, 4.2), P.PLEISTER, 1, 1.0)
	k.groep = 9
	k.bus(m + V(0, 11.4, 0), 2.6, 8.0, 7.6, R.WIT, 2, 0.8)
	for q: Array in [[-5.6, 0], [5.6, 0], [0, 4.4], [0, -4]]: k.bol(m + V(q[0], 17.4, q[1]), V(6.4, 5.8, 6.0), R.WIT, 1, 1.0)
	k.kijk(m, -4.8, 1.6, 4)
	k.kijk(m, 5.6, 1.6, 4)
	k.op(m, 0.5, -2.4, ["XXXX", ".XX."], {"X": v[5]})
	k.op(m, 0.5, -5.6, ["X..X", ".XX."], {"X": v[5]})
	return k.plaat()

static func deur() -> Object:
	var k := Klei.new()
	k.draai(-20)
	var b := P.BLAUW
	# een kozijn met een ronde bovenkant, en de deur erin
	var boog := func(r: float, h: float) -> Array:
		var om: Array = [[r, 0]]
		for i in 9: om.append([cos(PI * i / 8.0) * r, h + sin(PI * i / 8.0) * r * 0.8])
		om.append([-r, 0])
		return om
	k.plank(boog.call(16.0, 36.0), 3.0, R.WIT, 2, 0.8)
	k.groep = 1
	k.plank(boog.call(12.4, 35.0), 1.6, b, 3, 0.5, V(0, 0, 2.6)).verf = func(l: Vector3) -> Variant:
		if Vector2(l.x, l.y - 35.0).length() < 5.6 and l.z > 1.0: return [R.GOUD, 2] if Vector2(l.x, l.y - 35.0).length() > 4.2 else [P.WATER, 0 if l.x + l.y > 35.0 else 1]
		return 1 if fposmod(l.x + 12.4, 6.2) < 0.9 else 0
	k.groep = 2
	for y: float in [9.0, 24.0]: k.doos(V(-5.0, y, 4.6), V(7.4, 1.1, 0.6), R.INKT, 2, 0.4)
	k.groep = 3
	k.bol(V(8.4, 18, 5.4), V(2.0, 2.0, 1.8), R.GOUD, 2).glans = 2.0
	k.groep = 4
	k.doos(V(0, 1.0, 5), V(18, 1.1, 5), P.STEEN, 2, 0.6)
	return k.plaat()

static func vogel() -> Object:
	var k := Klei.new()
	k.draai(-30)
	var b := P.BLAUW
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(1, 8, s * 3.6), V(2, 1, s * 4.0), 0.9, 0.9, R.ORANJE, 3)
		for h: float in [-0.5, 0.0, 0.5]: k.staf(V(2, 1, s * 4.0), V(2 + cos(h) * 5.0, 0.6, s * 4.0 + sin(h) * 5.0), 0.8, 0.6, R.ORANJE, 3)
	k.groep = 2
	k.plank([[-26, -4], [-28, 0], [-26, 4], [-10, 4], [-10, -4]], 1.6, b, 4, 0.8, V(0, 18, 0), V(-90, 0, 20))
	k.groep = 3
	k.bol(V(-1, 16, 0), V(14, 12.4, 11.6), b, 2, 0.0, V(0, 0, 14)).verf = func(l: Vector3) -> Variant: return [R.GOUD, 1] if l.y < 1.0 - absf(l.z) * 0.1 and l.x > -8.0 else null
	k.groep = 4
	k.bol(V(-5, 17.6, 10.8), V(10.5, 6.8, 2.4), b, 3, 0.0, V(0, 4, 18)).verf = func(l: Vector3) -> int: return 1 if l.x < -1.0 and fposmod(l.y, 2.8) < 1.3 else 0
	k.groep = 5
	var m := V(9, 29, 1)
	k.bol(m, V(10.6, 10, 10.2), b, 2)
	k.vlek(V(14, 27, 4), V(6.0, 5.4, 8), R.WIT, 1)
	k.groep = 6
	k.bus(V(20.6, 27.6, 2.6), 3.4, 3.0, 0.5, R.ORANJE, 2, 0.3, V(0, -14, -96))
	k.groep = 7
	for h: float in [-0.5, 0.1, 0.7]: k.staf(V(6, 38, 0), V(4 - h * 7.0, 44 - absf(h) * 2.0, 0), 1.5, 0.6, b, 3)
	k.kijk(m, 0.4, 1.8, 5)
	k.kijk(m, 7.0, 1.8, 4)
	return k.plaat()

static func kam() -> Object:
	var k := Klei.new()
	k.stel(V(0, 15, 0), V(-36, 0, 16))
	var b := P.LILA
	var om: Array = [[-23, 9], [-20, 12.4], [20, 12.4], [23, 9]]
	for i in 11:
		om.append([22.6 - i * 4.3, -9.0])
		om.append([20.4 - i * 4.3, -9.0])
		if i < 10:
			om.append([20.2 - i * 4.3, 3.4])
			om.append([18.5 - i * 4.3, 3.4])
	k.plank(om, 1.9, b, 2, 0.8).glans = 1.0
	return k.plaat()
