# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 7, de woorden uit de spelletjes van Hup: koek kaas banaan tomaat wortel pannenkoek olifant ananas limonade poot kraan broek doek bak want tand krant kaart staart
## baard melk slee zeef appel bloem kroon.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"koek": koek, "kaas": kaas, "banaan": banaan, "tomaat": tomaat, "wortel": wortel, "pannenkoek": pannenkoek, "olifant": olifant, "ananas": ananas,
	"limonade": limonade, "poot": poot, "kraan": kraan, "broek": broek, "doek": doek, "bak": bak, "want": want, "tand": tand, "krant": krant, "kaart": kaart, "staart": staart, "baard": baard,
	"melk": melk, "slee": slee, "zeef": zeef, "appel": appel, "bloem": bloem, "kroon": kroon}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func koek() -> Object:
	var k := Klei.new()
	k.stel(V(0, 15, 0), V(42, -8, 0))
	var d := R.ORANJE
	k.bus(V(0, 0, 0), 3.4, 20, 20, d, 2, 2.8).verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 2.0), floori(l.z / 2.0), 3) < 0.16 else 0
	# een hap eruit
	for q: Array in [[17, -12, 6.4], [21, -4, 5.0], [10, -19, 5.4]]: k.bus(V(q[0], 0, q[1]), 6, q[2], q[2], R.GOUD, 1, 0.3).weg = true
	k.groep = 1
	for q: Array in [[-8, -7, 3.2], [3, -8, 2.6], [-12, 4, 2.8], [-1, 3, 3.3], [9, 5, 3.0], [-5, 12.6, 2.7], [6, 13.4, 2.4], [-3.4, -15, 2.3]]: k.bol(V(q[0], 3.2, q[1]), V(q[2], 1.8, q[2]), R.BRUIN, 4)
	k.T = Transform3D.IDENTITY
	k.groep = 2
	for q: Array in [[20, 1.2, 14, 1.7], [26, 1, 9, 1.3]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], d, 2)
	return k.plaat()

static func kaas() -> Object:
	var k := Klei.new()
	k.draai(-20)
	var g := R.GOUD
	k.plank([[-22, 10], [22, 13], [-14, -15]], 8.6, g, 2, 1.0, V(0, 9, 0), V(-90, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.ORANJE, 2] if l.y > 9.4 + l.x * 0.07 else null
	for q: Array in [[-5, 17.6, 1, 4.0], [5, 17.6, -6, 2.8], [-12, 17.6, -3, 2.4], [-5, 8, 11.4, 3.4], [6, 11.4, 3.2, 3.0], [14, 6, -3.4, 2.6], [1, 3.6, 7.4, 2.2], [-11, 12.4, 15, 2.4]]:
		k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], g, 4).weg = true
	return k.plaat()

static func banaan() -> Object:
	var k := Klei.new()
	var d := [1.5, 2.2, 3.4, 4.4, 5.0, 5.3, 5.3, 5.0, 4.4, 3.4, 2.4, 1.6, 1.5]
	for q: Array in [[V(-3, 2, -7), 12.0, 1], [V(0, 0, 0), 0.0, 2]]:
		k.groep = q[2]
		k.stel(q[0], V(0, q[1], 0))
		var l := Klei.bocht([V(20, 33, -4), V(21, 22, 0), V(13, 10, 3), V(-4, 6, 4), V(-22, 13, 3)], 3)
		k.slang(l, d, R.GOUD, 2, 0.4)
		k.staf(l[0], l[0] + V(0.4, 3.4, -0.6), 1.5, 1.7, P.MOS, 4)
		k.bol(l[-1] + V(-0.6, 0.4, 0), V(1.6, 1.6, 1.6), R.BRUIN, 5)
		k.slang([V(20, 20, 4.0), V(12.4, 9.6, 8.0), V(-3.6, 6.2, 9.4), V(-18, 11.4, 6.6)], 0.7, R.GOUD, 3)
	return k.plaat()

static func tomaat() -> Object:
	var k := Klei.new()
	var r := R.ROOD
	for i in 5:
		var h := TAU * i / 5.0
		k.bol(V(cos(h) * 7.0, 14, sin(h) * 7.0), V(12.6, 13.4, 12.6), r, 2, 2.0)
	k.vormen[4].glans = 2.0
	k.vormen[0].glans = 2.0
	k.groep = 1
	for i in 5:
		var h := TAU * i / 5.0 + 0.5
		R.blad(k, V(0, 27.4, 0), V(cos(h) * 11.0, 26.0, sin(h) * 11.0), 5.0, R.GROEN, 3, Vector3.UP)
	k.staf(V(0, 27, 0), V(1.4, 33, 0), 1.5, 1.3, R.GROEN, 4)
	return k.plaat()

static func wortel() -> Object:
	var k := Klei.new()
	k.stel(V(-15, 5, 5), V(-10, 0, -52))
	var o := R.ORANJE
	k.slang([V(0, 0, 0), V(0, 14, 0), V(0, 32, 0)], [1.0, 4.6, 7.2], o, 2, 1.0)
	for w in k.vormen: w.verf = func(l: Vector3) -> int: return 1 if fposmod(l.x * 0.78 + l.y * 0.62 + 3.0, 7.4) < 1.0 and Ruis.punt(floori(l.z / 4.0), floori((l.x * 0.78 + l.y * 0.62 + 3.0) / 7.4), 2) < 0.7 else 0
	k.bol(V(0, 32, 0), V(7.2, 4.4, 7.2), o, 2, 1.0)
	k.groep = 1
	for q: Array in [[-10, 50, 4, 6.6], [0, 55, 0, 7.0], [10, 50, 3, 6.6]]:
		k.groep += 1
		k.staf(V(0, 34, 0), V(q[0] * 0.6, 42, q[2] * 0.6), 1.4, 1.2, R.GROEN, 3)
		R.blad(k, V(q[0] * 0.5, 40, q[2] * 0.5), V(q[0], q[1], q[2]), q[3], R.GROEN, 2, V(0.3, 0.3, 0.9))
	return k.plaat()

static func pannenkoek() -> Object:
	var k := Klei.new()
	k.bus(V(0, 1.4, 0), 1.3, 24, 25, R.WIT, 2, 0.9).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 2] if absf(Vector2(l.x, l.z).length() - 22.4) < 0.9 else null
	var n := 1
	for i in 4:
		k.groep = n
		n += 1
		k.bus(V(0.8 * sin(i * 2.1), 5.0 + i * 4.0, 0.8 * cos(i * 1.7)), 2.0, 18.4 - i * 0.3, 18.4 - i * 0.3, R.GOUD, 2, 1.8).verf = func(l: Vector3) -> Variant: return [R.ORANJE, 3 if Ruis.vlek(l.x, l.z, 6.0, 4) > 0.66 else 2] if Vector2(l.x, l.z).length() < 16.0 and l.y > 0.0 else null
	# stroop die eraf druipt, en een klontje boter
	k.groep = n
	k.bus(V(0, 19.4, 0), 0.7, 12.6, 12.6, R.BRUIN, 3, 0.6).glans = 1.0
	for q: Array in [[14, 9, 12], [-4, 17.4, 9], [-15, 7.6, 13], [6, 16.6, 13.4]]:
		k.slang([V(q[0] * 0.7, 19.4, q[1] * 0.7), V(q[0] * 1.02, 18.4, q[1] * 1.02), V(q[0] * 1.06, q[2], q[1] * 1.06)], [1.9, 1.8, 2.0], R.BRUIN, 3, 0.6)
	k.groep = n + 1
	k.doos(V(0, 22, 0), V(4.4, 2.6, 4.0), R.GOUD, 1, 1.0, V(0, 28, 0))
	return k.plaat()

static func olifant() -> Object:
	var k := Klei.new()
	var g := P.STEEN
	k.maat = 0.96
	k.draai(-24)
	k.groep = 1
	k.slang([V(-20, 20, 0), V(-25, 14, 1), V(-25.4, 8, 2)], [1.2, 1.0, 1.0], g, 3)
	for q: Array in [[-12, -6], [7, -6]]:
		k.groep += 1
		k.staf(V(q[0], 12, q[1]), V(q[0], 3.4, q[1]), 5.0, 4.8, g, 4)
	k.groep = 4
	k.bol(V(-4, 20, 0), V(19, 14.4, 13), g, 2)
	for q: Array in [[-12, 7], [7, 7]]:
		k.groep += 1
		k.staf(V(q[0], 12, q[1]), V(q[0], 3.4, q[1]), 5.2, 5.0, g, 2)
		for i in 3: k.vlek(V(q[0] + 3.4 - i * 2.6, 1.6, q[1] + 4.4), V(1.3, 1.5, 2.0), R.WIT, 1)
	# de kop, recht naar je toe, met een oor aan elke kant en de slurf opzij
	k.T = Transform3D.IDENTITY
	var m := V(13, 27, 11)
	k.groep = 8
	k.bol(V(25, 33, 4), V(8.4, 10.4, 2.6), g, 3, 0.0, V(0, 20, -20))
	k.vlek(V(25.6, 33, 6), V(5.4, 7.0, 2.6), P.ROZE, 2)
	k.groep = 9
	k.bol(m, V(11.4, 11, 10), g, 2)
	k.slang(Klei.bocht([V(16, 21, 19), V(18, 13, 23), V(25, 11, 24), V(29, 18, 23)], 3), [4.8, 4.3, 3.9, 3.5, 3.3, 3.1, 2.9, 2.7, 2.6, 2.6], g, 2, 1.0)
	k.groep = 10
	k.bol(V(-1.6, 27, 12), V(10.4, 12.4, 3.0), g, 2, 0.0, V(0, -24, 12))
	k.vlek(V(-2.0, 26, 15), V(6.6, 8.6, 3.0), P.ROZE, 1)
	k.kijk(m, -1.6, 2.6, 5)
	k.kijk(m, 7.4, 2.6, 5)
	k.blos(m, -3.0, -3.0, P.ROZE[2])
	k.blos(m, 9.0, -3.0, P.ROZE[2])
	return k.plaat()

static func ananas() -> Object:
	var k := Klei.new()
	k.stel(V(0, 0, 0), V(0, 0, -7))
	k.bol(V(0, 17, 0), V(14, 17.4, 14), R.GOUD, 2).verf = func(l: Vector3) -> Variant:
		var h := atan2(l.z, l.x) * 9.0
		var a := fposmod(h + l.y * 0.9, 7.0)
		var b := fposmod(h - l.y * 0.9, 7.0)
		if a < 1.2 or b < 1.2: return [R.ORANJE, 4]
		return [R.BRUIN, 3] if absf(a - 4.1) < 0.7 and absf(b - 4.1) < 0.7 else null
	var n := 1
	for q: Array in [[-12, 48, -3, 6.0], [12, 47, -3, 6.0], [-7, 54, -2, 6.0], [7, 54, -2, 6.0], [0, 58, 0, 6.4], [-9, 44, 5, 5.4], [9, 44, 5, 5.4], [0, 47, 7, 5.6]]:
		k.groep = n
		n += 1
		R.blad(k, V(q[0] * 0.2, 32, q[2] * 0.3), V(q[0], q[1], q[2]), q[3], R.GROEN, 3 if n < 6 else 2, V(0, 0.2, 1.0))
	return k.plaat()

static func limonade() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-14)
	# een rietje, een kan vol roze limonade met ijsklontjes, en een schijfje citroen
	k.groep = 1
	k.slang([V(-3, 24, 0), V(-10, 50, -2), V(-18, 54, -2)], 1.8, P.BLAUW, 2)
	for w: Klei.Vorm in k.vormen: w.verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.y - l.x * 0.6, 5.0) < 2.0 else null
	k.groep = 2
	var glas := k.bus(V(0, 19, 0), 19.0, 11.6, 12.6, P.WATER, 0, 2.0)
	glas.glans = 2.0
	glas.verf = func(l: Vector3) -> Variant:
		if l.y < -15.0 or l.y > 9.0: return [P.WATER, 0 if l.y > 16.4 else 1]
		return [P.ROZE, 3 if Ruis.punt(floori(l.x / 2.0), floori(l.y / 2.0) + floori(l.z / 3.0) * 7, 9) > 0.07 else 1]
	k.bus(V(0, 34, 0), 5.0, 10.6, 11.2, P.WATER, 2, 0.4).weg = true
	k.bus(V(0, 28.0, 0), 1.0, 11.0, 11.0, P.ROZE, 2, 0.3)
	k.ring(V(14.0, 21, 0), 8.0, 1.9, P.WATER, 1, V(90, 0, 0))
	k.groep = 3
	for q: Array in [[-4, 31, 3, 20.0], [5, 30.4, -2, 50.0]]: k.doos(V(q[0], q[1], q[2]), V(3.2, 3.0, 3.2), P.WATER, 0, 0.7, V(12, q[3], 8))
	k.groep = 4
	k.bus(V(11.4, 39, 4), 1.3, 7.6, 7.6, R.GOUD, 2, 0.6, V(78, -14, 0)).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.z).length()
		if d > 6.3: return null
		if d > 5.2: return [R.WIT, 1]
		return [R.WIT, 1] if fposmod(atan2(l.z, l.x) / TAU * 8.0, 1.0) < 0.16 else [R.GOUD, 1]
	return k.plaat()

static func poot() -> Object:
	var k := Klei.new()
	var v := R.ORANJE
	k.stel(V(0, 2, 0), V(-22, -8, 4))
	# een poot die zwaait: je ziet de kussentjes
	k.slang([V(3, 2, 0), V(0, 16, 0), V(0, 28, 0)], [8.4, 8.0, 10.0], v, 2, 2.0)
	k.bol(V(0, 30, 0), V(14.4, 12.6, 7.6), v, 2, 3.0)
	for q: Array in [[-11, 39, 5.0], [-4, 43.6, 5.2], [4.4, 43.4, 5.2], [11.4, 38.6, 5.0]]: k.bol(V(q[0], q[1], 0), V(q[2], q[2] * 1.2, 6.2), v, 2, 1.0)
	k.groep = 1
	k.bol(V(0, 28, 6.4), V(7.6, 6.2, 2.8), P.ROZE, 3)
	for q: Array in [[-10.4, 37.4], [-3.8, 41.6], [4.4, 41.4], [10.8, 37.0]]: k.bol(V(q[0], q[1], 5.6), V(2.8, 3.3, 2.0), P.ROZE, 3)
	k.groep = 0
	k.vlek(V(2, 2, 0), V(16, 8, 16), R.WIT, 2)
	return k.plaat()

static func kraan() -> Object:
	var k := Klei.new()
	var m := R.METAAL
	k.draai(-12)
	# uit de muur, met een draaiknop erop
	k.bus(V(-21, 25, 0), 1.6, 8.6, 8.6, m, 3, 0.8, V(0, 0, 90))
	k.slang(Klei.bocht([V(-20, 25, 0), V(-6, 25, 0), V(6, 25.4, 0), V(14, 22, 0), V(16, 13, 0)], 3), 4.2, m, 2, 0.6)
	k.bol(V(-5, 25, 0), V(6.6, 6.6, 6.6), m, 2, 1.0)
	for w in k.vormen: w.glans = 1.0
	k.groep = 1
	k.bus(V(16.1, 11.6, 0), 1.8, 5.2, 5.2, m, 3, 0.8)
	k.groep = 2
	k.staf(V(-5, 29, 0), V(-5, 38, 0), 2.6, 2.2, m, 3)
	k.groep = 3
	for h: float in [20.0, 110.0]:
		var w := V(cos(deg_to_rad(h)), 0, sin(deg_to_rad(h))) * 10.0
		k.staf(V(-5, 40, 0) - w, V(-5, 40, 0) + w, 2.4, 2.4, R.ROOD, 2, 0.6)
		k.bol(V(-5, 40, 0) - w, V(3.2, 3.2, 3.2), R.ROOD, 2)
		k.bol(V(-5, 40, 0) + w, V(3.2, 3.2, 3.2), R.ROOD, 2)
	k.groep = 4
	k.bol(V(-5, 42, 0), V(3.4, 2.2, 3.4), P.BLAUW, 2)
	# een druppel
	k.groep = 5
	k.bol(V(16, 2.8, 0), V(3.2, 3.2, 3.2), P.WATER, 3, 1.0).glans = 2.0
	k.staf(V(16, 4.4, 0), V(16, 8.6, 0), 2.1, 0.3, P.WATER, 3, 1.0)
	return k.plaat()

static func broek() -> Object:
	var k := Klei.new()
	k.stel(V(0, 1, 0), V(0, -10, 0))
	var b := P.BLAUW
	var naad := func(l: Vector3) -> Variant:
		if l.y > 36.6: return [b, 4]
		if absf(l.x) < 0.5 and l.y > 20.0: return [b, 5]
		for s: float in [-1.0, 1.0]:
			var d := Vector2(l.x - s * 14.0, l.y - 37.0).length()
			if absf(d - 8.4) < 0.6: return [R.GOUD, 2] if posmod(floori(l.x * 1.4 + l.y), 2) == 0 else 1
		return 1 if absf(absf(l.x) - 13.0 + (36.0 - l.y) * 0.02) < 0.5 and l.y < 30.0 else 0
	k.plank(Klei.rondom([[-12, 41], [-13, 30], [-15, 14], [-16, 0], [-5, 0], [-2.4, 14], [0, 23], [2.4, 14], [5, 0], [16, 0], [15, 14], [13, 30], [12, 41]], 2), 5.6, b, 3, 4.2).verf = naad
	k.groep = 1
	k.plank([[-12.6, 37], [-12.4, 41.6], [12.4, 41.6], [12.6, 37]], 6.4, b, 2, 3.4)
	k.groep = 2
	for s: float in [-1.0, 1.0]: k.plank([[s * 4.4, 0], [s * 4.8, 4.4], [s * 15.9, 4.4], [s * 16.6, 0]], 6.3, b, 1, 3.4)
	k.groep = 3
	k.bol(V(0, 39.4, 6.4), V(1.8, 1.8, 1.0), R.GOUD, 2)
	return k.plaat()

static func doek() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-12)
	# een theedoek aan een stokje
	k.groep = 1
	k.staf(V(-21, 42, 0), V(21, 42, 0), 1.8, 1.8, P.HOUT, 3)
	for s: float in [-1.0, 1.0]: k.bol(V(s * 21.6, 42, 0), V(2.8, 2.8, 2.8), P.HOUT, 2)
	k.groep = 2
	var om: Array = [[-16, 43.6], [16, 43.6]]
	for i in 11: om.append([16.4 - i * 3.28, 4.4 + sin(i * 1.2) * 1.7])
	k.plank(om, 2.9, R.WIT, 1, 2.4).verf = func(l: Vector3) -> Variant:
		var vouw := sin(l.x * 0.52 + 0.6)
		var d := 1 if vouw < -0.45 else 0
		var a := fposmod(l.x + 2.0, 9.0) < 2.2
		var b := fposmod(l.y + 4.0, 9.0) < 2.2
		if a and b: return [R.ROOD, 3 + d]
		if a or b: return [R.ROOD, 1 + d]
		return [R.WIT, 1 + d]
	k.groep = 1
	for s: float in [-1.0, 1.0]: k.slang([V(s * 19, 43, 0), V(s * 19, 50, -1)], 0.8, P.ZAND, 3)
	return k.plaat()

static func bak() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-34)
	var b := P.MINT
	k.doos(V(0, 11, 0), V(21, 11, 14), b, 3, 3.0).glans = 1.0
	k.doos(V(0, 20.6, 0), V(23, 1.8, 16), b, 1, 1.4)
	k.doos(V(0, 16, 0), V(19.4, 13, 12.4), b, 4, 2.0).weg = true
	for x: float in [-22.0, 22.0]: k.doos(V(x, 15, 0), V(6, 1.8, 5), P.GROT, 4, 1.4).weg = true
	k.groep = 1
	for x: float in [-10.0, 0.0, 10.0]: k.doos(V(x, 10, 14.2), V(1.2, 6.4, 0.6), b, 2, 0.5)
	return k.plaat()

static func want() -> Object:
	var k := Klei.new()
	k.stel(V(0, 1, 0), V(-14, -12, 6))
	var r := P.BLAUW
	k.plank(Klei.rondom([[-10, 10], [-12, 24], [-10, 38], [-2, 45.6], [7, 42], [11, 30], [10, 18], [9, 10]], 4), 5.6, r, 3, 5.0).verf = func(l: Vector3) -> Variant:
		if l.z < 2.0: return null
		var q := Vector2(l.x + 0.4, l.y - 29.0)                    # een sneeuwster
		if q.length() < 9.6:
			for i in 3:
				var w := Vector2.from_angle(PI * i / 3.0 + 0.5)
				if absf(q.dot(Vector2(-w.y, w.x))) < 0.9: return [R.WIT, 1]
				if absf(absf(q.dot(w)) - 6.0) < 0.8 and absf(q.dot(Vector2(-w.y, w.x))) < 3.0: return [R.WIT, 1]
		if absf(l.y - 14.0) < 1.1: return [R.WIT, 1] if posmod(floori(l.x / 2.0), 2) == 0 else null
		return null
	k.slang([V(8, 18, 0), V(15, 25, 0.6), V(18, 32, 1)], [5.4, 4.9, 4.6], r, 3, 1.6)
	k.groep = 1
	k.plank(Klei.rondom([[-11, 0], [-11.6, 11], [10.6, 11], [10, 0]], 2), 6.6, R.GOUD, 2, 3.0).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x, 3.2) < 1.1 else 0
	return k.plaat()

static func tand() -> Object:
	var k := Klei.new()
	k.stel(V(0, 1, 0), V(-14, -10, 0))
	var w := R.WIT
	for s: float in [-1.0, 1.0]: k.slang([V(s * 7, 22, 0), V(s * 8.4, 10, 0), V(s * 6.4, 2.4, 0)], [7.4, 5.4, 2.4], w, 1, 2.0)
	k.bol(V(0, 29, 0), V(16.4, 12, 11), w, 1, 3.0).glans = 2.0
	for s: float in [-1.0, 1.0]: k.bol(V(s * 8.4, 37, 0), V(8.4, 7.6, 8.6), w, 1, 4.0)
	k.T = Transform3D.IDENTITY
	k.pix(V(19, 46, 0), ["..w..", "..w..", "wwwww", "..w..", "..w.."], {}, true)
	k.pix(V(-20, 32, 0), [".w.", "www", ".w."], {}, true)
	return k.plaat()

static func krant() -> Object:
	var k := Klei.new()
	k.stel(V(0, 22, 0), V(-20, -18, 3))
	var w := R.WIT
	# twee bladen, en streepjes waar letters zouden staan
	k.plank([[-15, -20], [-15, 20], [17, 20], [17, -20]], 0.9, w, 3, 0.4, V(2.4, -0.6, -2.6), V(0, 0, -5))
	k.groep = 1
	k.plank([[-16.4, -20], [-16.4, 21], [15, 21], [15, -20]], 1.3, w, 1, 0.5).verf = func(l: Vector3) -> Variant:
		if l.z < 0.5: return null
		if l.y > 13.4 and l.y < 17.4 and l.x > -13.4 and l.x < 12.0: return [R.INKT, 2]
		if absf(l.y - 10.4) < 0.5 and l.x > -13.4 and l.x < 12.0: return [R.INKT, 1]
		if l.x > -13.4 and l.x < -1.0 and l.y > -5.4 and l.y < 7.4:                      # een foto: een heuvel met een zon
			if l.x < -12.4 or l.x > -2.0 or l.y > 6.4 or l.y < -4.4: return [P.STEEN, 4]
			if Vector2(l.x + 4.6, l.y - 3.6).length() < 1.8: return [R.WIT, 0]
			return [P.STEEN, 4] if l.y < -1.0 + sin(l.x * 0.6) * 2.0 else [P.STEEN, 2]
		if fposmod(l.y, 3.0) < 1.0 and l.y > -17.6 and ((l.x > 0.8 and l.x < 12.0 - fposmod(floorf(l.y / 3.0) * 3.7, 4.0) and l.y < 7.6) or (l.x > -13.4 and l.x < -1.4 and l.y < -7.4)): return [P.STEEN, 3]
		return null
	return k.plaat()

static func kaart() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-40, -14, 4))
	# een kaart in drie vouwen, met een weggetje en een kruis
	for i in 3:
		k.groep = i
		var s := 1.0 if i % 2 == 0 else -1.0
		k.plank([[-8.2, -16], [-8.2, 16], [8.2, 16], [8.2, -16]], 0.8, P.ZAND, 1, 0.3, V((i - 1) * 15.2, 0, 0), V(0, s * 20.0, 0)).verf = func(l: Vector3) -> Variant:
			var x := l.x + (i - 1) * 16.0
			var y := l.y
			if y > 9.0 + sin(x * 0.3) * 2.6 and x < 6.0: return [P.WATER, 2]
			if Vector2(x + 14.0, y + 7.0).length() < 5.6: return [R.GROEN, 1]
			if Vector2(x - 6.0, y - 5.0).length() < 4.4: return [R.GROEN, 1]
			var q := Vector2(x - 16.0, y + 6.0)
			if (absf(q.x - q.y) < 1.5 or absf(q.x + q.y) < 1.5) and maxf(absf(q.x), absf(q.y)) < 3.8: return [R.ROOD, 2]
			if absf(y - (-3.0 + sin(x * 0.24) * 5.0)) < 0.9 and x < 11.0 and x > -19.0 and fposmod(x, 5.0) < 3.0: return [R.BRUIN, 3]
			if maxf(absf(y) - 15.0, 0.0) > 0.0: return 1
			return null
	return k.plaat()

static func staart() -> Object:
	var k := Klei.new()
	# de staart van een vos: dun begin, dik in het midden, en een witte punt
	var l := Klei.bocht([V(15, 2.6, 0), V(5, 6, 0), V(-6, 14, 0), V(-9, 27, 0), V(-3, 39, 0), V(8, 48, 0), V(17, 52, 0)], 4)
	var d := [2.0, 2.4, 3.0, 3.8, 4.8, 5.8, 6.8, 7.7, 8.6, 9.3, 9.8, 10.1, 10.2, 10.1, 9.8, 9.3, 8.6, 7.6, 6.5, 5.3, 4.1, 3.0, 2.0, 1.1, 0.4]
	for i in l.size() - 1:
		k.staf(l[i], l[i + 1], d[i], d[i + 1], R.ORANJE if i < 15 else R.WIT, 3 if i < 15 else 1, 1.4).verf = func(q: Vector3) -> int: return 1 if Ruis.punt(floori((q.x + q.y * 0.7) / 1.6), floori((q.y - q.x * 0.7) / 5.0), 3) < 0.16 else 0
	return k.plaat()

static func baard() -> Object:
	var k := Klei.new()
	var b := P.STEEN
	k.stel(V(0, 1, 0), V(-10, -6, 0))
	var haar := func(l: Vector3) -> int: return 1 if sin(l.x * 1.1 + sin(l.y * 0.3) * 2.0) > 0.45 else 0
	# lange lokken naar beneden
	for q: Array in [[-14, 30, -11, 14, 7.0], [14, 30, 11, 14, 7.0], [-8, 26, -5.4, 7, 7.4], [8, 26, 5.4, 7, 7.4], [0, 25, 0, 3.4, 7.6]]:
		k.slang([V(q[0], q[1], 0), V((q[0] + q[2]) * 0.5, (q[1] + q[3]) * 0.55, 1.6), V(q[2], q[3], 1)], [q[4], q[4] * 0.9, 2.6], b, 1, 1.4)
	for s: float in [-1.0, 1.0]: k.slang([V(s * 15, 30, -1), V(s * 18, 42, -4)], [5.4, 3.0], b, 1, 2.0)
	for w in k.vormen: w.verf = haar
	# een mond, en een snor
	k.groep = 1
	k.bol(V(0, 27.4, 7.6), V(4.6, 2.6, 2.4), R.ROOD, 3)
	k.groep = 2
	for s: float in [-1.0, 1.0]: k.slang(Klei.bocht([V(0, 33.4, 9), V(s * 7, 34, 9), V(s * 14, 31, 7), V(s * 18.4, 35.4, 5)], 3), [3.6, 4.0, 4.2, 4.0, 3.7, 3.3, 2.8, 2.2, 1.4, 0.6], b, 0, 0.5)
	return k.plaat()

static func melk() -> Object:
	var k := Klei.new()
	k.draai(-30)
	# een pak melk, met een vlek van een koe
	k.doos(V(0, 16, 0), V(10.6, 16, 10.6), R.WIT, 1, 0.9).verf = func(l: Vector3) -> Variant:
		if l.y < -8.4: return [P.BLAUW, 2]
		if l.y < -6.8 and l.y > -8.4: return [P.BLAUW, 1]
		var a := l.x if l.z > 10.0 else -l.z
		var s := 0.0 if l.z > 10.0 else 9.0
		if Ruis.vlek(a + s, l.y * 1.1, 6.4, 12) > 0.60: return [R.INKT, 2]
		return null
	k.groep = 1
	k.plank([[-10.6, 0], [10.6, 0], [0, 10.6]], 10.6, R.WIT, 1, 0.4, V(0, 31.6, 0)).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 2] if l.y < 2.4 else null
	k.groep = 2
	k.doos(V(0, 43.6, 0), V(1.3, 3.0, 10.6), R.WIT, 2, 0.6)
	k.groep = 3
	k.bus(V(6.2, 37.4, 1), 1.6, 3.9, 3.9, R.ROOD, 2, 0.6, V(0, 0, -45))
	return k.plaat()

static func slee() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-26)
	var h := P.HOUT
	for z: float in [-9.0, 9.0]:
		k.groep += 1
		k.slang(Klei.bocht([V(-23, 2, z), V(0, 1.8, z), V(17, 2, z), V(25, 7, z), V(25, 15, z), V(20, 17.4, z)], 3), 1.7, R.ROOD, 2, 0.3)
		for x: float in [-14.0, 4.0]: k.staf(V(x, 2, z), V(x, 11.6, z), 1.6, 1.6, h, 3)
	k.groep += 1
	for z: float in [-8.4, -2.8, 2.8, 8.4]:
		k.groep += 1
		k.doos(V(-4, 13, z), V(20, 1.3, 2.3), h, 2, 0.7)
	# een touw om aan te trekken
	k.groep += 1
	k.slang(Klei.bocht([V(21, 17, -9), V(31, 12, -5), V(35, 7, 3), V(31, 10, 8), V(21, 17, 9)], 3), 1.0, P.ZAND, 2, 0.2)
	return k.plaat()

static func zeef() -> Object:
	var k := Klei.new()
	k.maat = 0.84
	var m := R.METAAL
	k.draai(-14)
	var gaas := func(_l: Vector3, q: Vector2i) -> int: return 1 if posmod(q.x, 3) == 0 or posmod(q.y, 3) == 0 else -1
	k.groep = 1
	k.bol(V(-7, 21, 0), V(18, 17, 18), m, 2).verf = gaas
	k.doos(V(0, 41, 0), V(60, 20, 60), m, 1, 0.1).weg = true
	k.bol(V(-7, 21.4, 0), V(16.8, 15.6, 16.8), m, 3).weg = true
	k.vormen[-1].verf = gaas
	k.groep = 2
	k.ring(V(-7, 21, 0), 18.0, 1.7, m, 2).glans = 1.0
	k.groep = 3
	k.slang([V(10, 21, 0), V(18, 22, 0)], 1.6, m, 3)
	k.staf(V(18, 22, 0), V(33, 25, 0), 2.6, 3.0, R.ROOD, 2)
	k.groep = 4
	k.staf(V(-24, 21, 0), V(-29, 20.4, 0), 1.7, 1.5, m, 3)
	return k.plaat()

static func appel() -> Object:
	var k := Klei.new()
	var r := R.ROOD
	for s: float in [-1.0, 1.0]: k.bol(V(s * 5.4, 17, 0), V(13.6, 16.4, 15.4), r, 2, 3.0)
	k.vormen[1].glans = 2.0
	k.bol(V(0, 7, 0), V(11, 7.4, 11), r, 2, 4.0)
	k.bol(V(0, 35.6, 0), V(6.0, 5.4, 6.0), r, 4).weg = true
	k.vlek(V(-12, 20, 8), V(5.0, 9.0, 8), R.GOUD, 2)
	k.groep = 1
	k.slang([V(0, 29, 0), V(1, 36, 0), V(4, 40.6, 0)], [1.3, 1.2, 1.6], P.HOUT, 5)
	k.groep = 2
	R.blad(k, V(1.4, 35, 1), V(15, 41, 3), 8.4, R.GROEN, 2, V(0, 0.5, 0.85))
	return k.plaat()

static func bloem() -> Object:
	var k := Klei.new()
	k.slang(Klei.bocht([V(-2, 0, 0), V(1, 12, 0), V(0, 30, 0)], 3), 1.5, R.GROEN, 3)
	k.groep = 1
	R.blad(k, V(0, 6, 1), V(15, 14, 4), 7.4, R.GROEN, 2, V(-0.2, 0.55, 0.85))
	k.groep = 2
	R.blad(k, V(-1, 4, 1), V(-15, 10, 5), 7.4, R.GROEN, 2, V(0.2, 0.55, 0.85))
	# acht blaadjes om een geel hart
	k.stel(V(0, 38, 2), V(-24, -10, 0))
	for i in 8:
		k.groep = 3 + i % 2
		var h := TAU * (i + 0.5) / 8.0
		k.bol(V(cos(h) * 11.4, sin(h) * 11.4, -0.6 * (i % 2)), V(7.4, 4.9, 2.2), P.ROZE, 1 if i % 2 == 0 else 2, 0.0, V(0, 0, rad_to_deg(h)))
	k.groep = 6
	k.bol(V(0, 0, 1.6), V(6.4, 6.4, 4.0), R.GOUD, 2).verf = func(l: Vector3) -> int: return 1 if posmod(floori(l.x / 1.6) + floori(l.y / 1.6), 2) == 0 else 0
	return k.plaat()

static func kroon() -> Object:
	var k := Klei.new()
	k.draai(-10)
	var g := R.GOUD
	k.bus(V(0, 7, 0), 7.0, 17, 18, g, 2, 0.8).glans = 1.0
	k.bus(V(0, 9, 0), 10.0, 15.2, 16.2, g, 4, 0.3).weg = true
	k.groep = 1
	for i in 9:
		var h := TAU * (i + 0.5) / 9.0
		k.groep = 1 if sin(h) < 0.0 else 2
		var v := V(cos(h) * 17.4, 12, sin(h) * 17.4)
		k.staf(v, v + V(cos(h) * 2.4, 12, sin(h) * 2.4), 4.6, 1.0, g, 2, 1.0)
		k.bol(v + V(cos(h) * 2.8, 14.6, sin(h) * 2.8), V(2.4, 2.4, 2.4), [R.ROOD, P.BLAUW, P.MINT][i % 3], 2).glans = 2.0
	k.groep = 3
	for i in 7:
		var h := PI * (i + 0.5) / 7.0
		k.bol(V(cos(h) * 17.6, 6.4, sin(h) * 17.6), V(2.5, 2.5, 2.0), [P.BLAUW, R.ROOD, P.MINT][i % 3], 2).glans = 2.0
	k.groep = 4
	k.ring(V(0, 1.6, 0), 17.2, 1.5, g, 1)
	return k.plaat()
