# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 4: put pijl raket schip schoen ster steen stoel soep sap taart tent trein teen tol ton touw trap vaas veer.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"put": put, "pijl": pijl, "raket": raket, "schip": schip, "schoen": schoen, "ster": ster, "steen": steen, "stoel": stoel, "soep": soep, "sap": sap,
	"taart": taart, "tent": tent, "trein": trein, "teen": teen, "tol": tol, "ton": ton, "touw": touw, "trap": trap, "vaas": vaas, "veer": veer}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func put() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	var steen_ := func(l: Vector3) -> Variant:
		var r := floori((l.y + 20.0) / 5.0)
		var h := fposmod(atan2(l.z, l.x) / TAU * 11.0 + 0.5 * posmod(r, 2), 1.0)
		if fposmod(l.y + 20.0, 5.0) < 0.9 or h < 0.10: return 2
		return [0, -1, 1][int(Ruis.punt(floori(atan2(l.z, l.x) / TAU * 11.0 + 0.5 * posmod(r, 2)), r, 5) * 3.0)]
	k.bus(V(0, 8, 0), 8.0, 17, 16.4, P.STEEN, 2, 1.0).verf = steen_
	k.bus(V(0, 17, 0), 2.0, 17.8, 17.8, P.STEEN, 1, 1.0)
	k.bus(V(0, 16, 0), 8.0, 12.8, 12.8, P.GROT, 3, 0.4).weg = true
	k.bus(V(0, 10, 0), 1.0, 12.9, 12.9, P.WATER, 4, 0.3)
	# twee palen, een rol met een emmer, en een dakje
	k.draai(-30)
	for x: float in [-13.6, 13.6]:
		k.groep += 1
		k.doos(V(x, 27, 0), V(1.7, 14, 1.9), P.HOUT, 3, 0.5)
	k.groep = 3
	k.staf(V(-13, 31, 0), V(13, 31, 0), 1.7, 1.7, P.HOUT, 2)
	k.lijn(V(0, 31, 2.0), V(0, 23, 1.0), P.HOUT[6])
	k.groep = 4
	k.bus(V(0, 19.6, 0.4), 3.6, 3.6, 4.6, R.METAAL, 3, 0.6)
	for s: float in [-1.0, 1.0]:
		k.groep = 5 if s < 0 else 6
		k.doos(V(0, 44.0, s * 6.6), V(20, 1.3, 9.0), P.LILA, 3, 0.7, V(s * 40.0, 0, 0)).verf = func(l: Vector3) -> int: return 1 if fposmod(l.z, 4.0) < 1.0 else 0
	k.groep = 7
	k.staf(V(-20, 50.4, 0), V(20, 50.4, 0), 1.5, 1.5, P.LILA, 4)
	return k.plaat()

static func pijl() -> Object:
	var k := Klei.new()
	k.stel(V(0, 20, 0), V(-34, 0, 36))
	k.staf(V(-22, 0, 0), V(20, 0, 0), 1.8, 1.8, P.HOUT, 2)
	k.groep = 1
	k.plank([[30, 0], [17, 7.4], [19.6, 0], [17, -7.4]], 1.8, R.METAAL, 2, 0.8).glans = 1.0
	k.groep = 2
	var streep := func(l: Vector3) -> Variant: return [R.WIT, 2] if l.x > -18.4 and l.x < -15.0 else (1 if fposmod(l.x - absf(l.y) * 0.8, 3.0) < 1.0 else 0)
	for s: float in [1.0, -1.0]: k.plank([[-10, s * 1.2], [-16, s * 7.6], [-27, s * 8.2], [-22, s * 1.2]], 1.0, R.ROOD, 2, 0.6).verf = streep
	return k.plaat()

static func raket() -> Object:
	var k := Klei.new()
	k.zweeft = 15.0
	k.maat = 0.92
	k.stel(V(2, 0, 0), V(0, 0, -10))
	# de vlam
	for i in 2:
		var s: float = [1.0, 0.58][i]
		k.groep = 1 + i
		var om: Array = []
		for q in [[-6, 8], [-7.4, 2], [-4.6, -3], [-4.0, -8], [-1.4, -6], [0, -13], [1.8, -6], [4.0, -9], [4.8, -3], [7.4, 2], [6, 8]]: om.append([q[0] * s, q[1] * s + 1.0])
		k.plank(Klei.rondom(om, 3), 1.2, [R.ORANJE, R.GOUD][i], 1 + i - i * 1, 0.6, V(0, 0, 1.0 + i * 2.4)).vlak = true
	# twee vinnen opzij
	k.groep = 3
	for h: float in [180.0, 0.0]:
		k.groep += 1
		k.plank(Klei.rondom([[6, 23], [15, 14], [17, 2], [7, 8]], 2), 1.7, R.ROOD, 2, 1.0, Vector3.ZERO, V(0, h - 14.0, 0))
	k.groep = 6
	var v := k.bol(V(0, 27, 0), V(11.4, 24, 11.4), R.WIT, 2)
	v.verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if l.y > 11.0 or (l.y < -11.6 and l.y > -14.8) else null
	v.glans = 1.0
	k.doos(V(0, -2, 0), V(30, 9.4, 30), R.WIT, 4, 0.1).weg = true
	k.bus(V(0, 7.0, 0), 1.9, 6.8, 7.8, R.METAAL, 3, 0.6)
	# de vin die naar je toe staat
	k.groep = 7
	k.plank(Klei.rondom([[6, 20], [14, 12], [15, 2.6], [7, 7]], 2), 1.5, R.ROOD, 2, 1.0, V(0, 0, 0), V(0, -82, 0))
	# het raampje
	k.groep = 8
	k.bus(V(0.6, 30, 10.6), 1.6, 5.6, 5.6, R.METAAL, 2, 0.6, V(84, 0, 0))
	k.groep = 9
	k.bus(V(0.6, 30, 11.8), 1.0, 3.9, 3.9, P.BLAUW, 2, 0.5, V(84, 0, 0)).glans = 2.0
	return k.plaat()

static func schip() -> Object:
	var k := Klei.new()
	k.bol(V(0, -2.4, 2), V(29, 3.4, 20), P.WATER, 3).verf = func(l: Vector3) -> int: return -2 if posmod(floori(l.z / 3.0), 3) == 1 and Ruis.punt(floori(l.x / 7.0), floori(l.z / 3.0), 4) < 0.5 else 0
	k.draai(-20)
	k.groep = 1
	var romp := Klei.rondom([[-23, 20], [-19, 6], [-14, -1], [12, -1], [20, 7], [26, 17.6], [16, 13], [-8, 12.4], [-15, 14]], 3)
	k.plank(romp, 8.4, P.HOUT, 4, 4.4).verf = func(l: Vector3) -> Variant:
		if l.y < 2.2: return [R.ROOD, 3]
		if fposmod(l.y, 3.8) < 0.9: return 1
		return 0
	for x: float in [-10.0, -2.0, 6.0]:
		k.groep = 2
		k.bus(V(x, 7.8, 8.2), 0.7, 2.0, 2.0, R.GOUD, 1, 0.3, V(90, 0, 0))
	# mast, twee zeilen die bol staan, en een wimpel
	k.groep = 3
	k.staf(V(0, 10, 0), V(0, 53, 0), 1.5, 1.1, P.HOUT, 4)
	k.groep = 4
	var zeil := func(l: Vector3) -> Variant: return [R.ROOD, 1] if fposmod(l.x + 2.4, 8.6) < 4.0 else [R.WIT, 1]
	k.bol(V(2, 24.6, 3), V(17, 9.6, 6.0), R.WIT, 1).verf = zeil
	k.bol(V(2, 24.6, -2.4), V(17, 12, 6.4), R.WIT, 3).weg = true
	k.groep = 5
	k.bol(V(1.4, 40.6, 2.6), V(12, 7.0, 5.0), R.WIT, 1).verf = zeil
	k.bol(V(1.4, 40.6, -2.4), V(12, 9, 5.4), R.WIT, 3).weg = true
	k.groep = 6
	k.plank([[0, 53], [-12, 50.4], [0, 47.8]], 0.8, R.GOUD, 2, 0.3)
	return k.plaat()

static func schoen() -> Object:
	var k := Klei.new()
	k.draai(-24)
	var r := R.ROOD
	# de zool
	k.groep = 1
	k.plank(Klei.rondom([[-21, 0], [-22, 7], [-8, 9], [10, 7.4], [24, 4], [26, -2], [20, -9], [4, -9.4], [-12, -7.6], [-20, -6]], 3), 3.2, R.WIT, 2, 1.4, V(0, 3.2, 0), V(-90, 0, 0)).verf = func(l: Vector3) -> Variant: return [r, 3] if absf(l.z + 0.4) < 0.7 else null
	# het leer
	k.groep = 2
	k.bol(V(13, 7.6, 1.4), V(12.4, 9.0, 8.6), r, 2)
	k.bol(V(-10, 11, 0), V(11.4, 13, 8.0), r, 2, 3.0)
	k.bol(V(2, 11, 0.6), V(12, 9.4, 7.8), r, 2, 6.0)
	k.bus(V(-10.4, 23, 0), 5.0, 9.0, 9.2, r, 2, 1.4, V(0, 0, 8))
	k.doos(V(0, -6.4, 0), V(50, 10, 40), r, 2, 0.1).weg = true
	k.bus(V(-10.8, 27, 0), 7.0, 6.8, 7.2, R.INKT, 3, 0.8, V(0, 0, 8)).weg = true
	k.vlek(V(23, 6, 2), V(7.6, 6.0, 9), R.WIT, 2)
	# de veters
	k.groep = 3
	for i in 3: k.staf(V(0.2 + i * 4.3, 21.0 - i * 2.5, -3.6), V(-1.0 + i * 4.3, 20.4 - i * 2.6, 5.4), 1.2, 1.2, R.WIT, 1)
	k.slang(Klei.bocht([V(-3.4, 23.6, 4), V(-1, 27, 8), V(4, 25, 9), V(0, 21.6, 7)], 3), 1.1, R.WIT, 1, 0.3)
	k.groep = 4
	k.plank([[-7, 6], [-2, 6], [-6, 14], [-10, 14]], 0.7, R.WIT, 1, 0.4, V(0, 0.6, 7.8), V(-6, 0, 0))
	return k.plaat()

static func ster() -> Object:
	var k := Klei.new()
	k.zweeft = 3.0
	k.stel(V(0, 23, 0), V(-16, -10, 6))
	var om: Array = []
	for i in 10:
		var r := 24.0 if i % 2 == 0 else 11.6
		om.append([sin(TAU * i / 10.0) * r, cos(TAU * i / 10.0) * r])
	k.plank(om, 5.0, R.GOUD, 2, 4.0).verf = func(l: Vector3) -> int:
		if l.z < 2.0: return 0
		# vijf ribben: elk been heeft een lichte en een donkere kant
		var h := fposmod(atan2(l.x, l.y) / TAU * 10.0, 2.0)
		return -1 if h < 1.0 else 0
	return k.plaat()

static func steen() -> Object:
	var k := Klei.new()
	var s := P.STEEN
	var vlek_ := func(l: Vector3) -> int: return 1 if Ruis.vlek(l.x, l.y + l.z * 0.7, 5.0, 3) > 0.70 else 0
	k.doos(V(-2, 12, -1), V(17, 12.6, 12), s, 3, 5.0, V(6, 24, 9)).verf = vlek_
	k.doos(V(5, 9, 3), V(14, 9.6, 12), s, 3, 4.0, V(-8, -22, -12)).verf = vlek_
	k.groep = 1
	k.doos(V(19, 5, 12), V(7.4, 5.4, 6.0), s, 3, 2.6, V(8, 30, 10)).verf = vlek_
	# een beetje mos bovenop
	k.vlek(V(-8, 24.5, -3), V(7.0, 4.2, 9), P.MOS, 4, Vector3.ZERO, 0)
	k.vlek(V(-2, 24.5, 1), V(4.6, 3.0, 6), P.MOS, 3, Vector3.ZERO, 0)
	return k.plaat()

static func stoel() -> Object:
	var k := Klei.new()
	k.draai(-34)
	var h := P.HOUT
	for x: float in [-10.5, 10.5]: for z: float in [-9.5, 9.5]:
		k.groep = 1 + int(x > 0) * 2 + int(z > 0)
		k.staf(V(x, 1.4, z), V(x, 18, z), 1.8, 2.0, h, 3)
	k.groep = 5
	for z: float in [-9.5, 9.5]: k.staf(V(-10.5, 18, z), V(-13.0, 48, z), 2.0, 1.9, h, 3)
	k.doos(V(-12.4, 43.6, 0), V(1.5, 4.4, 10), h, 2, 1.2, V(0, 0, 5))
	k.doos(V(-11.6, 33.0, 0), V(1.2, 2.2, 10), h, 2, 0.9, V(0, 0, 5))
	k.groep = 6
	k.doos(V(0, 19, 0), V(13, 1.9, 12), h, 2, 1.2)
	k.groep = 7
	k.doos(V(1, 22.4, 0), V(10.8, 2.4, 10.2), R.ROOD, 2, 2.2).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.z + 2.1, 8.2) < 1.8 and l.y > -0.6 else null
	return k.plaat()

static func soep() -> Object:
	var k := Klei.new()
	# een diep bord, met een rand
	k.groep = 1
	k.bus(V(0, 2.0, 0), 2.0, 11, 12, R.WIT, 3, 0.8)
	k.bol(V(0, 15.4, 0), V(21, 14, 21), R.WIT, 2)
	k.doos(V(0, 27, 0), V(40, 12, 40), R.WIT, 2, 0.1).weg = true
	k.bus(V(0, 14.6, 0), 1.3, 23.0, 25.0, R.WIT, 1, 0.9).verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if absf(Vector2(l.x, l.z).length() - 23.0) < 1.3 else null
	k.bus(V(0, 16, 0), 4.6, 17.0, 19.4, R.WIT, 3, 0.6).weg = true
	k.groep = 2
	k.bus(V(0, 12.4, 0), 2.0, 17.6, 18.4, R.ORANJE, 3, 0.4).verf = func(l: Vector3) -> Variant: return -1 if Vector2(l.x - 4.0, l.z + 4.0).length() < 8.0 or Vector2(l.x + 9.0, l.z - 5.0).length() < 3.4 else 0
	# balletjes, worteltjes, erwtjes en een blaadje
	k.groep = 3
	for q: Array in [[-7.6, -4.6, 3.8], [5.6, 5.4, 4.0], [9.4, -5.0, 3.2]]: k.bol(V(q[0], 14.6, q[1]), V(q[2], 2.8, q[2]), R.BRUIN, 2)
	for q: Array in [[0.5, -8.6], [-10.6, 4.6], [-2.4, 9.8]]: k.bus(V(q[0], 14.6, q[1]), 0.9, 2.9, 2.9, R.GOUD, 1, 0.4)
	for q: Array in [[-1.6, 0.6], [1.8, 11.6], [12.6, 1.4], [-5.4, 4.4], [3.6, -3.6]]: k.bol(V(q[0], 14.8, q[1]), V(1.8, 1.5, 1.8), R.GROEN, 2)
	R.damp(k, V(-5, 34, 0))
	R.damp(k, V(6, 37, 0))
	return k.plaat()

static func sap() -> Object:
	var k := Klei.new()
	k.draai(-16)
	# het rietje
	k.groep = 1
	k.slang([V(-1, 22, 0), V(6, 48, -2), V(15, 53, -2)], 1.9, R.ROOD, 2)
	for w: Klei.Vorm in k.vormen: w.verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.y + l.x * 0.6, 5.0) < 2.0 else null
	k.groep = 2
	var glas := k.bus(V(0, 18, 0), 18.0, 10.4, 13.6, P.WATER, 0, 1.6)
	glas.verf = func(l: Vector3) -> Variant:
		if l.y < -14.4 or l.y > 11.0: return [P.WATER, 0 if l.y > 16.0 else 1]
		return [R.ORANJE, 2]
	glas.glans = 2.0
	k.bus(V(0, 33, 0), 4.0, 11.6, 12.4, P.WATER, 2, 0.4).weg = true
	k.bus(V(0, 28.6, 0), 1.0, 11.8, 12.0, R.ORANJE, 1, 0.3)
	# een schijfje sinaasappel op de rand
	k.groep = 3
	k.bus(V(-12.5, 37.5, 4), 1.3, 8.4, 8.4, R.ORANJE, 2, 0.6, V(78, 14, 0)).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.z).length()
		if d > 7.0: return null
		if d > 5.9: return [R.WIT, 1]
		return [R.WIT, 1] if fposmod(atan2(l.z, l.x) / TAU * 8.0, 1.0) < 0.16 else [R.GOUD, 2]
	k.pix(V(-7.6, 15, 9.6), ["w", "w", "w", "w", "w", "w", "w"], {"w": R.ORANJE[0]})
	return k.plaat()

static func taart() -> Object:
	var k := Klei.new()
	k.bus(V(0, 1.2, 0), 1.2, 25, 25.6, R.WIT, 2, 0.8)
	k.groep = 1
	var hap := func(rij: Array, toon: int) -> void:
		k.plank([[0, 0], [16, -40], [44, -40], [44, -6]], 14, rij, toon, 0.1, V(1.5, 10, 2.5), V(-90, 0, 0))
		k.vormen[-1].weg = true
		k.vormen[-1].verf = func(l: Vector3) -> Variant:
			var y := l.z + 10.0
			if y > 17.6: return [R.WIT, 1]
			if absf(y - 10.6) < 1.5: return [P.ROZE, 3]
			return [R.GOUD, 1 if Ruis.punt(floori(l.x), floori(l.z), 3) > 0.25 else 2]
	k.bus(V(0, 11, 0), 8.8, 20.6, 20.6, P.ROZE, 1, 2.4).verf = func(l: Vector3) -> Variant:
		var h := atan2(l.z, l.x) * 20.6
		if l.y > 2.6 + 2.4 * sin(h * 0.62): return [R.WIT, 1]
		return null
	hap.call(R.GOUD, 1)
	# toefjes, met een kers erop
	var n := 2
	for i in 9:
		var h := TAU * i / 9.0 + 0.1
		var q := V(cos(h) * 15.4, 21.0, sin(h) * 15.4)
		if h > 0.25 and h < 1.3: continue
		k.groep = n
		n += 1
		k.bol(q, V(3.6, 2.6, 3.6), R.WIT, 1)
		k.groep = n
		n += 1
		k.bol(q + V(0, 3.4, 0), V(2.3, 2.3, 2.3), R.ROOD, 2).glans = 2.0
	return k.plaat()

static func tent() -> Object:
	var k := Klei.new()
	k.draai(-32)
	var doek := R.ORANJE
	var banen := func(l: Vector3) -> Variant: return [R.GOUD, 1] if posmod(floori((l.z + 24.0) / 7.0), 2) == 0 else null
	k.plank([[-19, 0], [0, 33], [19, 0]], 20, doek, 2, 1.0).verf = func(l: Vector3) -> Variant:
		if l.z > 19.0: return [R.GOUD, 1] if absf(l.x) > 15.0 - l.y * 0.44 else null
		return banen.call(l)
	# de opening: twee flappen opzij
	k.plank([[-8.4, -2], [0, 25], [8.4, -2]], 8, P.GROT, 4, 0.2, V(0, 0, 20)).weg = true
	k.groep = 1
	k.plank([[-13.0, 0], [-8.6, 0], [0, 26]], 0.9, doek, 1, 0.4, V(0, 0, 20.8))
	k.plank([[13.0, 0], [8.6, 0], [0, 26]], 0.9, doek, 1, 0.4, V(0, 0, 20.8))
	k.groep = 2
	k.staf(V(0, 31, 20), V(0, 37, 20), 1.1, 1.0, P.HOUT, 4)
	k.plank([[0, 37], [8, 34.6], [0, 32.4]], 0.7, R.ROOD, 2, 0.3, V(0, 0, 20))
	for s: float in [-1.0, 1.0]:
		k.lijn(V(s * 2.0, 30, 20), V(s * 23, 0, 25), P.HOUT[5])
		k.groep = 3
		k.staf(V(s * 23, 2.4, 25), V(s * 24, 0, 25.4), 1.0, 0.8, P.HOUT, 4)
	return k.plaat()

static func trein() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	k.draai(-32)
	var g := P.BLAUW
	# de rails
	k.groep = 0
	for i in 6: k.doos(V(-22 + i * 9.0, 0.5, 0), V(1.8, 0.7, 10), P.HOUT, 5, 0.3)
	for z: float in [-6.4, 6.4]: k.doos(V(0, 1.6, z), V(27, 0.7, 0.9), R.METAAL, 3, 0.3)
	# onderstel, ketel, hut
	k.groep = 1
	k.doos(V(0, 9, 0), V(23, 2.6, 7.4), R.ROOD, 3, 0.8)
	k.groep = 2
	k.bus(V(7, 18.4, 0), 14.0, 8.2, 8.2, g, 3, 1.4, V(0, 0, 90)).verf = func(l: Vector3) -> Variant: return [R.GOUD, 2] if absf(l.y - 4.0) < 1.0 or absf(l.y + 6.0) < 1.0 else null
	k.groep = 3
	k.bus(V(21.4, 18.4, 0), 1.0, 6.4, 6.4, R.INKT, 2, 0.6, V(0, 0, 90))
	k.bol(V(23.0, 18.4, 0), V(1.6, 3.0, 3.0), R.GOUD, 1)
	k.groep = 4
	k.doos(V(-14, 20.5, 0), V(8.0, 11, 8.6), R.ROOD, 2, 1.0).verf = func(l: Vector3) -> Variant:
		if l.y > 0.5 and l.y < 7.6 and (absf(l.x) < 5.0 if absf(l.z) > 8.0 else absf(l.z) < 5.6): return [P.WATER, 1 if fposmod(l.x + l.z + l.y, 7.0) > 2.0 else 0]
		return null
	k.groep = 5
	k.doos(V(-14, 32.6, 0), V(10.6, 1.5, 10.6), g, 3, 1.0)
	# schoorsteen en stoomdom
	k.groep = 6
	k.bus(V(15, 29, 0), 5.0, 2.6, 3.0, R.INKT, 3, 0.5)
	k.bus(V(15, 34, 0), 1.8, 3.6, 4.8, R.INKT, 2, 0.6)
	k.groep = 7
	k.bol(V(3.6, 26.4, 0), V(3.8, 4.4, 3.8), R.GOUD, 2).glans = 1.0
	# wielen
	var n := 8
	for q: Array in [[-15, 5.4], [-2, 4.4], [9, 4.4], [19, 4.4]]:
		k.groep = n
		n += 1
		k.bus(V(q[0], q[1] + 1.8, 7.8), 1.3, q[1], q[1], R.INKT, 3, 0.6, V(90, 0, 0)).verf = func(l: Vector3) -> Variant:
			var d := Vector2(l.x, l.z).length()
			return [R.GOUD, 2] if d < 1.6 or (d > q[1] - 2.2 and d < q[1] - 1.0) else null
	k.groep = n
	k.staf(V(-15, 6.0, 9.6), V(10, 6.0, 9.6), 0.9, 0.9, R.METAAL, 2)
	# een wolk stoom
	k.groep = 20
	for q: Array in [[16, 41, 0, 3.4], [13, 46, 0, 4.4], [6.6, 49, 0, 5.2], [-1, 50, 0, 3.6]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], R.WIT, 2, 1.0)
	return k.plaat()

static func teen() -> Object:
	var k := Klei.new()
	var h := R.HUID
	# van dichtbij: vijf tenen op een rij, de grote voorop, en daarachter de voet
	k.draai(-14)
	k.bol(V(4, 8, -14), V(18, 9.6, 15), h, 2)
	k.slang([V(4, 12, -22), V(4, 22, -28)], [11.0, 9.6], h, 2, 4.0)
	var n := 1
	for q: Array in [[23.4, 4.0, -4.6], [17.4, 4.6, -0.4], [10.6, 5.2, 2.6], [3.2, 5.8, 4.6]]:
		k.groep = n
		n += 1
		k.slang([V(q[0] - 2.0, q[1] + 1.0, q[2] - 9), V(q[0], q[1], q[2])], [q[1] * 0.92, q[1]], h, 2, 1.0)
		k.vlek(V(q[0] + 0.4, q[1] * 1.72, q[2] + q[1] * 0.5), V(q[1] * 0.62, q[1] * 0.5, q[1] * 0.62), P.ROZE, 0)
	k.groep = n
	var rood := [Color("#FFD9CE"), Color("#F9BBAF"), Color("#EE9A90"), Color("#D67C78"), Color("#B46068"), Color("#8E4C58")]          # hij heeft hem gestoten
	k.slang([V(-8, 9, -8), V(-9, 9, 2), V(-10, 10.8, 7)], [8.0, 8.6, 9.4], rood, 1, 1.0)
	k.vlek(V(-9.6, 18.4, 12), V(5.4, 4.2, 5.0), P.ROZE, 0)
	# een broekspijp
	k.groep = n + 1
	k.stel(V(9, 24, -27), V(-16, -14, 0))
	k.bus(V(0, 6.4, 0), 8.0, 14.4, 11.0, P.BLAUW, 3, 7.4).verf = func(l: Vector3) -> int: return 1 if absf(l.x + 2.0 - l.y * 0.3) < 0.6 and l.y > -4.0 else 0
	k.bus(V(0, -1.4, 0), 1.8, 14.8, 14.6, P.BLAUW, 2, 1.0)
	k.T = Transform3D.IDENTITY
	k.pix(V(-26, 24, 6), ["X..", ".X.", "..X"], {"X": R.ROOD[2]}, true)
	k.pix(V(-17, 30, 6), ["X", "X", "X"], {"X": R.ROOD[2]}, true)
	k.pix(V(-29, 14, 6), ["XXX"], {"X": R.ROOD[2]}, true)
	return k.plaat()

static func tol() -> Object:
	var k := Klei.new()
	k.stel(V(-3, 0, 0), V(0, 0, -13))
	k.bus(V(0, 3.4, 0), 3.4, 0.6, 2.6, R.METAAL, 3, 0.4)
	k.groep = 1
	k.bus(V(0, 12.6, 0), 7.4, 2.6, 18.6, R.ROOD, 2, 1.0).verf = func(l: Vector3) -> Variant: return [R.GOUD, 2] if l.y > -1.6 and l.y < 2.0 else ([P.BLAUW, 2] if l.y >= 2.0 and l.y < 5.2 else null)
	k.bol(V(0, 20.6, 0), V(18.8, 5.6, 18.8), R.ROOD, 2).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.z).length()
		return [R.GOUD, 1] if d > 9.4 and d < 13.4 else ([R.WIT, 1] if d < 6.0 else null)
	k.vormen[-1].glans = 2.0
	k.groep = 2
	k.slang([V(0, 25, 0), V(0, 34, 0)], [2.0, 1.8], P.HOUT, 3)
	k.bol(V(0, 36.4, 0), V(3.4, 3.4, 3.4), P.HOUT, 2)
	k.T = Transform3D.IDENTITY
	# hij draait
	var w := {"w": Color(R.WIT[4], 1.0)}
	k.pix(V(-23, 18, 6), ["..w", ".w.", "w..", "w..", "w..", ".w."], w, true)
	k.pix(V(24.5, 15, 8), [".w.", "..w", "..w", "..w", ".w.", "w.."], w, true)
	return k.plaat()

static func ton() -> Object:
	var k := Klei.new()
	var duig := func(l: Vector3) -> int:
		var h := atan2(l.z, l.x) / TAU * 16.0
		if h - floorf(h) < 0.14: return 2
		return [0, 1, 0, -1][posmod(floori(h) * 7, 4)]
	var v := k.bol(V(0, 20, 0), V(18, 32, 18), P.HOUT, 3)
	v.verf = func(l: Vector3) -> Variant:
		for y: float in [-15.0, -7.6, 7.6, 15.0]: if absf(l.y - y) < 1.5: return [R.METAAL, 4]
		return duig.call(l)
	k.doos(V(0, 70, 0), V(40, 30, 40), P.HOUT, 1, 0.1).weg = true
	k.vormen[-1].verf = func(l: Vector3) -> int: return 1 if fposmod(l.x + l.z * 0.4, 5.6) < 1.0 else 0
	k.doos(V(0, -40, 0), V(40, 40, 40), P.HOUT, 1, 0.1).weg = true
	k.bus(V(0, 40, 0), 1.6, 12.4, 12.4, P.HOUT, 1, 0.2).weg = true
	k.vormen[-1].verf = func(l: Vector3) -> int: return 1 if fposmod(l.x + l.z * 0.4, 5.6) < 1.0 else 0
	return k.plaat()

static func touw() -> Object:
	var k := Klei.new()
	var t := P.ZAND
	var streng := func(as_: Vector3) -> Callable: return func(l: Vector3) -> int: return 1 if fposmod(atan2(l.z - as_.z, l.x - as_.x) * 7.0 + l.y * 0.8, 1.6) < 0.5 else 0
	for i in 4:
		k.groep = i
		k.ring(V(0.6 * (i % 2), 3.6 + i * 5.2, 0.5 * (i % 2)), 15.4 - 0.7 * (i % 2), 3.6, t, 3).verf = streng.call(Vector3.ZERO)
	# een eind over de rand heen, en op de vloer
	k.groep = 5
	var eind := Klei.bocht([V(-8, 23, 9), V(2, 24.6, 15.5), V(10, 18, 20), V(13, 7, 22), V(20, 3, 22), V(29, 3, 17)], 4)
	k.slang(eind, 3.2, t, 2, 0.4)
	for w: Klei.Vorm in k.vormen: if w.g == 5: w.verf = func(l: Vector3) -> int: return 1 if fposmod(l.x + l.y * 0.9, 3.4) < 1.1 else 0
	k.groep = 6
	k.staf(V(27.0, 3, 18), V(30.0, 3, 16.4), 3.5, 3.5, R.ROOD, 2)
	return k.plaat()

static func trap() -> Object:
	var k := Klei.new()
	k.draai(-45)
	var h := P.HOUT
	for i in 5:
		k.groep = i
		var hoog := 4.6 * (i + 1)
		k.doos(V(0, hoog - 2.3, 16 - i * 7.2), V(13, 2.3, 3.8), h, 2, 0.5)
		k.doos(V(0, (hoog - 4.6) * 0.5, 15 - i * 7.2), V(12.4, maxf(0.2, (hoog - 4.6) * 0.5), 3.6), h, 3, 0.2)
		k.vlek(V(0, hoog, 16 - i * 7.2), V(7.4, 40, 40), R.ROOD, 2)
	return k.plaat()

static func vaas() -> Object:
	var k := Klei.new()
	var b := P.BLAUW
	# twee tulpen
	for q: Array in [[V(-1, 28, 0), V(-3, 40, 0), V(-8, 48, 1), R.ROOD], [V(1, 28, 0), V(4, 37, 1), V(9, 42, 2), R.GOUD]]:
		k.groep += 1
		k.slang(Klei.bocht([q[0], q[1], q[2]], 3), 1.1, R.GROEN, 3)
		k.groep += 1
		var w: Vector3 = q[2]
		k.bol(w + V(0, 3.4, 0), V(5.2, 6.0, 5.0), q[3], 2)
		for s: float in [-1.0, 1.0]: k.bol(w + V(s * 3.0, 5.0, 2.0), V(2.8, 5.6, 2.6), q[3], 1, 0.6, V(0, 0, -s * 14.0))
	k.groep += 1
	R.blad(k, V(0, 28, 1), V(-15, 38, 5), 5.0, R.GROEN, 2, V(0, 0.5, 0.85))
	k.groep += 1
	R.blad(k, V(2, 28, 1), V(14, 32, 6), 5.0, R.GROEN, 2, V(0, 0.5, 0.85))
	# de vaas: wit met blauw
	k.groep += 1
	var verf_ := func(l: Vector3) -> Variant:
		var y := l.y
		if y > 5.4 and y < 7.0: return [b, 3]
		if y < -8.4 and y > -10.0: return [b, 3]
		if absf(y + 1.4) < 5.0:
			var h := fposmod(atan2(l.z, l.x) / TAU * 7.0 + 0.25, 1.0) - 0.5
			if Vector2(h * 12.0, y + 1.4).length() < 2.6 or (absf(h) < 0.08 and absf(y + 1.4) < 4.4) or (absf(y + 1.4) < 0.6 and absf(h) < 0.38): return [b, 3]
		return null
	k.bol(V(0, 12, 0), V(13.6, 12.6, 13.6), R.WIT, 1).verf = verf_
	k.vormen[-1].glans = 1.0
	k.doos(V(0, -5, 0), V(20, 5, 20), R.WIT, 3, 0.1).weg = true
	k.bus(V(0, 24, 0), 5.0, 6.8, 7.0, R.WIT, 1, 0.6)
	k.bus(V(0, 28.4, 0), 1.6, 7.0, 9.2, R.WIT, 1, 0.8).verf = func(l: Vector3) -> Variant: return [b, 3] if l.y > -0.2 and Vector2(l.x, l.z).length() > 8.0 else null
	k.bus(V(0, 29, 0), 4.0, 5.2, 6.4, b, 5, 0.3).weg = true
	return k.plaat()

static func veer() -> Object:
	var k := Klei.new()
	k.stel(V(-15, 3, 2), V(-30, -6, -34))
	var om := Klei.rondom([[-1, 11], [-7.4, 17], [-9, 28], [-7.6, 41], [-1, 54], [5.4, 46], [8, 32], [6.6, 19], [1.2, 12]], 4)
	k.groep = 1
	k.plank(om, 1.2, P.BLAUW, 1, 0.8).verf = func(l: Vector3) -> Variant:
		if absf(l.x + sin(l.y * 0.06) * 0.6) < 0.9: return [R.WIT, 1]
		var s := l.y - absf(l.x) * 0.9
		if (absf(s - 20.0) < 0.9 and l.x < 0.0) or (absf(s - 32.0) < 0.9 and l.x > 0.0) or (absf(s - 9.0) < 0.8 and l.x > 0.0): return [P.BLAUW, 4]
		if l.y > 42.0: return [P.BLAUW, 3 if fposmod(s, 3.2) < 1.0 else 2]
		return 1 if fposmod(s, 3.2) < 1.0 else 0
	k.groep = 2
	k.staf(V(0, -1, 0), V(0, 15, 0.6), 0.9, 1.2, R.WIT, 2)
	return k.plaat()
