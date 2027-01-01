# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 1: vis bus bos boom boot tak zak tas jas das mat pen pan pet pot pit pop pap.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"vis": vis, "bus": bus, "bos": bos, "boom": boom, "boot": boot, "tak": tak, "zak": zak, "tas": tas, "jas": jas, "das": das,
	"mat": mat, "pen": pen, "pan": pan, "pet": pet, "pot": pot, "pit": pit, "pop": pop, "pap": pap}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func vis() -> Object:
	var k := Klei.new()
	k.zweeft = 7.0
	k.draai(-14)
	var vin := [R.GOUD, 2]
	k.groep = 1
	k.plank(Klei.rondom([[-12, 1], [-20, 11], [-26, 12], [-22, 1], [-26, -11], [-19, -9]], 3), 1.3, R.GOUD, 2, 1.2, V(0, 11)).verf = func(l: Vector3) -> int: return 1 if absf(fposmod(l.y, 4.0) - 2.0) < 0.6 and l.x < -15.0 else 0
	k.groep = 2
	k.plank(Klei.rondom([[-7, 7], [-5, 14], [3, 15], [8, 7]], 3), 1.2, R.GOUD, 2, 1.0, V(0, 11)).verf = func(l: Vector3) -> int: return 1 if absf(fposmod(l.x + l.y * 0.3, 4.0) - 2.0) < 0.6 else 0
	k.groep = 3
	var l := k.bol(V(2, 11), V(17, 10.5, 7), P.BLAUW)
	l.glans = 1.0
	l.verf = func(q: Vector3) -> Variant:
		if q.x > 8.4 - q.y * q.y * 0.05: return [P.BLAUW, 1]
		if q.y < -5.2: return [R.WIT, 2]
		var rij := floori((q.y + 20.0) / 3.4)                       # schubben: kleine boogjes
		var u := fposmod(q.x + (1.9 if rij % 2 else 0.0), 3.8) - 1.9
		return 1 if absf(fposmod(q.y + 20.0, 3.4) - 0.4 - u * u * 0.35) < 0.5 else 0
	k.groep = 4
	k.plank(Klei.rondom([[0, 0], [-8, 3], [-10, -3], [-5, -6]], 3), 0.9, vin[0], vin[1], 0.8, V(2, 9, 7.2), V(0, 20, 0))
	k.groep = 3
	k.bol(V(11.6, 14, 5.0), V(3.4, 3.4, 2.2), R.WIT, 1)
	k.pix(V(12.2, 14, 7.5), [".XX.", "XXoX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
	k.pix(V(17.0, 8.4, 3.5), ["X..", ".XX"], {"X": P.BLAUW[5]})
	return k.plaat()

static func boom() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.slang([V(0, -1), V(0, 8), V(0.5, 22)], [5.0, 3.6, 3.0], P.HOUT, 4, 1.0)
	for h: float in [200.0, 330.0, 80.0]: k.staf(V(0, 2), V(cos(deg_to_rad(h)) * 7, 0, sin(deg_to_rad(h)) * 5), 2.4, 1.0, P.HOUT, 4, 1.5)
	k.groep = 1
	for q: Array in [[0, 40, 0, 15], [-12, 32, 2, 10.5], [12, 33, 1, 10.5], [-5, 30, 9, 9.5], [6, 29, 8, 9.5], [-7, 46, 0, 9], [7, 47, 0, 9.5], [0, 51, 0, 8.5]]:
		k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.92, q[3]), P.LOOF, 2).verf = R.blaadjes(int(q[0]) + 20)
	return k.plaat()

static func _den(k: Klei, x: float, z: float, s: float, hoog: float) -> void:
	k.groep += 1
	k.staf(V(x, 0, z), V(x, 8, z), 2.0, 1.8, P.HOUT, 4)
	for i in 3:
		var t := i / 2.0
		k.bus(V(x, 9 + t * hoog, z), 6.0 * s, (11.0 - t * 4.5) * s, 0.4, P.NAALD, 2, 1.2).verf = R.blaadjes(i + int(x) + 50, 2.0)

static func _loofje(k: Klei, x: float, z: float, s: float, hoog: float, rij: Array) -> void:
	k.groep += 1
	k.staf(V(x, 0, z), V(x, hoog, z), 2.2 * s, 1.8 * s, P.HOUT, 4)
	k.groep += 1
	for q: Array in [[0, 4, 0, 8.5], [-5, 1, 2, 6], [5, 1, 2, 6]]: k.bol(V(x + q[0] * s, hoog + q[1] * s, z + q[2] * s), Vector3.ONE * q[3] * s, rij, 2).verf = R.blaadjes(int(x) + 30, 2.0)

static func bos() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	k.bol(V(0, -1.5, 0), V(30, 3.4, 17), P.GRAS, 2).verf = R.blaadjes(7, 3.0)
	_den(k, -8, -9, 1.05, 19)
	_den(k, 9, -7, 1.0, 15)
	_loofje(k, -19, 0, 1.0, 13, P.LOOF)
	_loofje(k, 20, 1, 1.0, 14, P.LOOF)
	_den(k, 2, 5, 0.8, 11)
	_loofje(k, -9, 8, 0.8, 9, P.WILG)
	return k.plaat()

static func bus() -> Object:
	var k := Klei.new()
	k.draai(-38)
	var rood := R.ROOD
	# de bak: onder rood, boven wit, daartussen ramen
	var b := k.doos(V(0, 15.5), V(21, 11.5, 9), rood, 2, 3.0)
	b.verf = func(l: Vector3) -> Variant:
		if l.y > 7.4: return [R.WIT, 2]
		if l.y > 0.0 and l.y < 6.8:
			if absf(l.z) > 8.4:
				if l.x > 17.5 or l.x < -18.5: return [R.WIT, 2]
				var s := fposmod(l.x + 18.5, 9.0)
				if s < 1.3: return [R.WIT, 3]
				return [P.BLAUW, 1 if fposmod(s + l.y, 7.0) < 1.8 else 2]
			if l.x > 20.0 and absf(l.z) < 7.2: return [P.BLAUW, 0 if fposmod(l.z + l.y, 8.0) < 2.0 else 1]
			return [R.WIT, 2]
		if absf(l.y + 1.2) < 1.0: return [R.WIT, 2]
		if l.x > 20.0 and l.y < -3.0 and l.y > -7.0 and absf(l.z) > 4.2: return [R.GOUD, 1]
		if l.y < -9.4: return [R.INKT, 2]
		return null
	k.groep = 1
	for x: float in [-12.0, 12.0]:
		k.bus(V(x, 5, 8.6), 1.6, 5, 5, R.INKT, 3, 0.8, V(90, 0, 0))
		k.bus(V(x, 5, 10.0), 0.8, 2.2, 2.2, R.METAAL, 2, 0.4, V(90, 0, 0))
	return k.plaat()

static func boot() -> Object:
	var k := Klei.new()
	k.draai(-30)
	# de romp: van boven een boot, naar onderen smaller
	var romp := k.bol(V(0, 17, 0), V(27, 17, 14.5), R.ROOD)
	romp.verf = func(l: Vector3) -> Variant: return [R.WIT, 2] if l.y > -4.4 else ([R.ROOD, 3] if absf(fposmod(l.y, 4.4) - 1.0) < 0.5 else null)
	k.doos(V(0, 29, 0), V(40, 12.2, 20), R.WIT, 1, 0.1).weg = true
	k.doos(V(-31, 10, 0), V(9, 30, 20), R.ROOD, 3, 0.1).weg = true
	k.bol(V(0.5, 18, 0), V(24, 13.5, 11.8), P.HOUT, 3).weg = true
	k.vormen[-1].verf = R.planken(1, 3.4, 0)
	k.doos(V(-21.4, 13, 0), V(1.3, 5.2, 10.2), R.WIT, 2, 0.8)
	# twee bankjes, van boord tot boord
	k.groep = 1
	k.doos(V(-10, 12.0, 0), V(2.8, 1.0, 12.4), P.HOUT, 1, 0.5)
	k.groep = 2
	k.doos(V(7, 12.0, 0), V(2.8, 1.0, 12.2), P.HOUT, 1, 0.5)
	# en een roeispaan over het boord
	k.groep = 3
	k.staf(V(-3, 20, 2), V(4.6, 12.6, 25), 1.3, 1.2, P.HOUT, 2)
	k.bol(V(6.0, 11.2, 29), V(2.9, 1.3, 5.4), P.HOUT, 1, 0.0, V(16, 18, 0))
	return k.plaat()

static func tak() -> Object:
	var k := Klei.new()
	k.slang(Klei.bocht([V(-24, 3, 8), V(-10, 4, 3), V(4, 4, 0), V(22, 9, -7)], 3), [3.4, 3.3, 3.2, 3.1, 3.0, 2.8, 2.6, 2.3, 2.0, 1.6], P.HOUT, 4, 0.5)
	k.slang([V(-8, 4, 3), V(-2, 12, -4), V(-4, 20, -7)], [2.2, 1.7, 1.2], P.HOUT, 4, 1.5)
	k.slang([V(6, 4, 0), V(13, 2, 8)], [2.0, 1.2], P.HOUT, 4, 1.5)
	k.bol(V(-25, 3, 8.5), V(1.4, 3.3, 3.3), P.HOUT, 1, 0.0, V(0, 25, 0))
	k.groep = 1
	for q: Array in [[V(-4, 20, -7), V(-13, 24, -7), 8], [V(-4, 20, -7), V(4, 27, -8), 8], [V(-2, 13, -4), V(8, 17, -4), 7.5], [V(13, 2, 8), V(22, 3, 13), 8], [V(22, 9, -7), V(30, 16, -8), 8], [V(18, 8, -5), V(19, 18, -8), 7.5]]:
		k.groep += 1
		R.blad(k, q[0], q[1], q[2], R.GROEN, 2, V(0.1, 0.55, 0.85))
	return k.plaat()

static func zak() -> Object:
	var k := Klei.new()
	var jute := P.HOUT
	var v := k.bol(V(0, 13, 0), V(17, 14, 14), jute, 2)
	v.verf = func(l: Vector3) -> int: return 1 if posmod(floori(l.y / 3.0) + floori(l.x / 3.0), 2) == 0 and Ruis.punt(floori(l.x / 3.0), floori(l.y / 3.0), 3) < 0.4 else 0
	k.bol(V(0, 5, 0), V(18, 7, 15), jute, 2, 6.0).verf = v.verf
	k.bus(V(0, 28, 0), 3.0, 5.5, 8.0, jute, 2, 1.0)
	k.bus(V(0, 24, 0), 5.0, 8.0, 4.8, jute, 2, 1.0)
	k.bus(V(0, 31, 0), 2.0, 5.0, 6.4, P.AARDE, 4, 0.5).weg = true
	k.groep = 1
	k.ring(V(0, 26.4, 0), 6.2, 1.9, R.ROOD)
	k.bol(V(3, 26, 7), V(2.4, 2.4, 2.0), R.ROOD)
	k.slang([V(4, 25, 8), V(8, 21, 12), V(8, 16, 14.5)], [1.5, 1.5, 1.3], R.ROOD, 2)
	k.slang([V(2, 25, 8), V(-1, 21, 12.4), V(-4, 18, 14.6)], [1.5, 1.5, 1.3], R.ROOD, 2)
	k.groep = 2
	k.doos(V(8, 9, 12.6), V(4.4, 4.0, 1.4), P.LILA, 2, 0.8, V(-14, 32, 0)).verf = func(l: Vector3) -> int: return 2 if absf(absf(l.x) - 3.6) < 0.5 and posmod(floori(l.y), 2) == 0 else 0
	return k.plaat()

static func tas() -> Object:
	var k := Klei.new()
	k.draai(-32)
	k.doos(V(0, 13, 0), V(18, 13, 8), P.LILA, 3, 3.0)
	k.groep = 1
	k.doos(V(0, 20, 1.2), V(18.6, 7.6, 8.6), P.LILA, 2, 3.0)
	k.groep = 2
	for x: float in [-9.0, 9.0]:
		k.doos(V(x, 14, 9.2), V(2.2, 5.0, 1.4), P.HOUT, 4, 0.8)
		k.doos(V(x, 11.5, 10.6), V(2.8, 2.6, 0.9), R.GOUD, 2, 0.6).glans = 1.0
	k.groep = 3
	k.slang(Klei.bocht([V(-7, 27, 0), V(-6, 33, 0), V(6, 33, 0), V(7, 27, 0)], 3), 1.9, P.HOUT, 4)
	return k.plaat()

static func jas() -> Object:
	var k := Klei.new()
	k.draai(-10)
	var stof := P.MINT
	# de panden
	k.plank(Klei.rondom([[-12, 0], [-11, 18], [-12, 33], [-6, 38], [6, 38], [12, 33], [11, 18], [12, 0], [0, -1.5]], 3), 6.0, stof, 3, 3.6, V(0, 1))
	k.groep = 1
	for s: float in [-1.0, 1.0]:
		k.groep += 1
		k.slang([V(s * 11, 34, 0), V(s * 17, 22, 2), V(s * 20, 11, 4)], [5.0, 4.6, 4.4], stof, 3, 1.0)
		k.staf(V(s * 20, 11, 4), V(s * 20.8, 8, 4.6), 4.9, 4.9, R.WIT, 2)
	# de kraag en de sluiting
	k.groep = 4
	for s: float in [-1.0, 1.0]: k.plank([[0, 0], [s * 9, 7], [s * 10.5, 0], [s * 4, -7]], 1.4, R.WIT, 2, 1.0, V(0, 32, 5.6), V(-12, 0, 0))
	k.groep = 5
	k.doos(V(0, 14, 6.1), V(0.7, 14, 0.5), stof, 5, 0.3)
	k.groep = 6
	for y: float in [6.0, 14.0, 22.0]: k.bol(V(3.4, y, 6.4), V(1.9, 1.9, 1.2), R.GOUD, 2).glans = 1.0
	k.groep = 7
	for s: float in [-1.0, 1.0]: k.doos(V(s * 7.6, 9, 6.0), V(2.8, 0.9, 0.9), stof, 4, 0.5)
	return k.plaat()

static func das() -> Object:
	var k := Klei.new()
	var rood := R.ROOD
	var brei := func(l: Vector3) -> int: return 1 if posmod(floori(l.x) + floori(l.y / 2.0), 3) == 0 else 0
	# de slip achter de lus, en de slip ervoor; allebei met banen en franje
	var n := 1
	for q: Array in [[V(-8, 28, 6), -9.0, 25.0], [V(7, 29, 9), 7.0, 30.0]]:
		n += 1
		k.groep = n
		k.stel(q[0], V(-6, 0, q[1]))
		var lang: float = q[2]
		k.doos(V(0, -lang * 0.5, 0), V(6.4, lang * 0.5, 2.0), rood, 2, 1.8).verf = func(l: Vector3) -> Variant:
			var y := l.y + lang * 0.5
			if (y > 3.0 and y < 5.6) or (y > 8.6 and y < 11.2): return [R.WIT, 2]
			if y > 5.6 and y < 8.6: return [R.GOUD, 2]
			return brei.call(l)
		for i in 5: k.staf(V(-5.0 + i * 2.5, -lang + 0.6, 0), V(-5.4 + i * 2.7, -lang - 4.0, 0.3), 1.0, 0.8, R.WIT, 2)
	# de lus om een nek die er niet is
	k.stel(V(0, 33, 0), V(8, 0, 0))
	k.groep = 4
	k.ring(V(0, 0, 0), 11.0, 4.8, rood).verf = func(l: Vector3) -> int: return 1 if posmod(floori(atan2(l.z, l.x) * 11.0) + floori(l.y / 2.0), 3) == 0 else 0
	k.groep = 5
	k.ring(V(0, -5.0, 1.0), 12.0, 4.4, rood).verf = func(l: Vector3) -> int: return 1 if posmod(floori(atan2(l.z, l.x) * 11.0) + floori(l.y / 2.0), 3) == 0 else 0
	return k.plaat()

static func mat() -> Object:
	var k := Klei.new()
	k.draai(-45)
	k.doos(V(0, 1.2, 0), V(24, 1.3, 15), P.HOUT, 1, 0.9).verf = func(l: Vector3) -> Variant:
		var r := maxf(absf(l.x) - 24.0, absf(l.z) - 15.0)
		if r > -2.2: return [P.HOUT, 4]
		if r > -5.0: return [R.ROOD, 1]
		if r > -6.2: return [P.HOUT, 0]
		for q: Array in [[4.4, 0, 4.0, 5.0], [-2.6, -7.0, 2.3, 2.2], [-5.8, -2.6, 2.4, 2.1], [-5.8, 2.6, 2.4, 2.1], [-2.6, 7.0, 2.3, 2.2]]: if Vector2((l.x - q[0]) / q[2], (l.z - q[1]) / q[3]).length() < 1.0: return [P.HOUT, 4]
		return 1 if Ruis.punt(floori(l.x), floori(l.z), 5) < 0.3 else 0
	k.groep = 1
	for s: float in [-1.0, 1.0]: for i in 10: k.staf(V(s * 24, 0.7, -13.5 + i * 3.0), V(s * 27.6, 0.5, -13.5 + i * 3.0), 0.8, 0.6, P.HOUT, 1)
	return k.plaat()

static func pen() -> Object:
	var k := Klei.new()
	k.stel(V(-13, 2, 4), V(0, 0, -36))
	var b := P.BLAUW
	k.bus(V(0, 5, 0), 5.0, 0.3, 3.6, R.GOUD, 2, 0.2).glans = 1.0
	k.groep = 1
	k.bus(V(0, 12, 0), 3.2, 3.9, 4.4, R.INKT, 2, 0.6)
	k.groep = 2
	k.bus(V(0, 26, 0), 11.5, 4.7, 5.2, b, 3, 1.0).glans = 2.0
	k.groep = 3
	k.bus(V(0, 16, 0), 1.2, 5.3, 5.3, R.GOUD, 2, 0.5)
	k.bus(V(0, 31, 0), 1.2, 5.9, 5.9, R.GOUD, 2, 0.5)
	k.groep = 2
	k.bol(V(0, 42, 0), V(5.0, 6.0, 5.0), b, 3)
	k.groep = 4
	k.slang([V(6.2, 41, 2.5), V(6.8, 36, 3), V(6.4, 27, 3)], [1.0, 1.1, 1.4], R.GOUD, 1)
	k.T = Transform3D.IDENTITY
	k.groep = 5
	k.slang(Klei.bocht([V(-13, 0.3, 4), V(-18, 0.3, 7), V(-22, 0.3, 3), V(-26, 0.3, 7)], 3), 0.9, b, 4)
	k.pix(V(-10.6, 4.2, 6.5), ["X", "X", "X"], {"X": R.GOUD[5]})
	return k.plaat()

static func pan() -> Object:
	var k := Klei.new()
	k.draai(-24)
	k.bus(V(0, 9, 0), 9.0, 15, 17, R.ROOD, 2, 3.0).glans = 1.0
	k.bus(V(0, 17.4, 0), 1.4, 17.8, 18.2, R.WIT, 1, 1.0)
	k.bus(V(0, 13, 0), 11.0, 13.6, 15.4, R.METAAL, 3, 2.0).weg = true
	k.groep = 1
	k.slang([V(15.5, 15, 0), V(22, 17.5, 0), V(35, 20, 0)], [2.0, 2.2, 2.7], P.HOUT, 4, 0.6)
	k.staf(V(15, 14.6, 0), V(20, 16.8, 0), 2.5, 2.4, R.METAAL, 3)
	return k.plaat()

static func pet() -> Object:
	var k := Klei.new()
	k.draai(-38)
	var b := P.BLAUW
	# de klep
	k.groep = 1
	k.plank(Klei.rondom([[8, -13], [20, -12], [27, 0], [20, 12], [8, 13]], 4), 1.3, R.GOUD, 2, 1.0, V(0, 4, 0), V(-90, 0, 0))
	k.groep = 2
	var v := k.bol(V(-2, 3, 0), V(17, 17, 15.5), b, 3)
	v.verf = func(l: Vector3) -> Variant:
		if l.y < 2.6: return [b, 4]
		if l.x > 4.0 and absf(l.z) < 9.0 and l.y < 15.0: return [R.WIT, 2] if l.x > 5.2 and absf(l.z) < 8.0 else 1
		var h := atan2(l.z, l.x)
		return 1 if absf(sin(h * 2.0)) < 0.09 and l.y > 3.0 else null
	k.doos(V(0, -10, 0), V(40, 10, 40), b, 3, 0.1).weg = true
	k.groep = 3
	k.bol(V(-2, 20.4, 0), V(2.2, 1.4, 2.2), R.GOUD)
	return k.plaat()

static func pot() -> Object:
	var k := Klei.new()
	var klei := P.DAKPAN
	k.bus(V(0, 12, 0), 12.0, 10.5, 15.5, klei, 2, 1.4)
	k.groep = 1
	k.bus(V(0, 26, 0), 4.0, 17.6, 18.4, klei, 1, 1.2)
	k.bus(V(0, 29, 0), 5.5, 15.0, 15.4, klei, 3, 0.4).weg = true
	k.bus(V(0, 24, 0), 1.0, 15.2, 15.2, P.AARDE, 4, 0.4).verf = R.blaadjes(3, 2.0)
	k.groep = 2
	k.slang([V(1, 24.5, 1), V(0.5, 29, 1)], 0.9, R.GROEN, 2)
	R.blad(k, V(0.5, 29, 1), V(7, 33, 2), 5.0, R.GROEN, 1, V(0, 0.6, 0.8))
	R.blad(k, V(0.5, 29, 1), V(-6, 33.5, 2), 5.0, R.GROEN, 1, V(0, 0.6, 0.8))
	return k.plaat()

static func pit() -> Object:
	var k := Klei.new()
	# een halve perzik, met het snijvlak naar je toe
	k.stel(V(-4, 17, 0), V(-22, 0, 0))
	k.bol(Vector3.ZERO, V(18.5, 17.5, 16), R.ROOD, 1)
	k.doos(V(0, 0, 20), V(40, 40, 20), R.GOUD, 1, 0.1).weg = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x / 18.5, l.y / 17.5).length()
		if d > 0.90: return [R.ROOD, 1]
		return [R.GOUD, 1] if d > 0.55 else [R.ORANJE, 2]
	k.groep = 1
	var nerf := func(l: Vector3) -> int: return 1 if sin(l.x * 1.3 + sin(l.y * 0.7) * 1.6) > 0.35 else 0
	k.bol(V(0, -0.5, 0.5), V(7.6, 9.2, 5.5), P.HOUT, 4).verf = nerf
	k.T = Transform3D.IDENTITY
	# en een losse pit ernaast
	k.groep = 2
	k.bol(V(18, 5.0, 11), V(7.4, 5.2, 5.4), P.HOUT, 4, 0.0, V(0, 20, 14)).verf = nerf
	k.groep = 3
	R.blad(k, V(-4, 32, -6), V(8, 39, -6), 7.0, R.GROEN, 2, V(0, 0.5, 0.85))
	k.staf(V(-4, 31, -6), V(-5, 37, -6), 1.3, 1.0, P.HOUT, 4)
	return k.plaat()

static func pop() -> Object:
	var k := Klei.new()
	var vel := R.HUID
	# ze zit, met haar benen naar voren
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.slang([V(s * 5, 5, 2), V(s * 8.5, 3.4, 12)], [3.0, 2.8], R.WIT, 2)
		k.vormen[-1].verf = R.banen(2, 2.6, [R.ROOD, 1], [R.WIT, 2])
		k.bol(V(s * 9.2, 3.6, 15), V(3.4, 3.8, 3.4), R.ROOD, 3)
	k.groep = 3
	k.bus(V(0, 11, 1), 8.0, 13, 5.2, P.ROZE, 2, 2.0).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if l.y < -5.6 or (posmod(floori(l.x / 3.0) + floori(l.y / 3.0), 3) == 0 and posmod(floori(l.y / 3.0), 2) == 0) else null
	for s: float in [-1.0, 1.0]:
		k.groep = 4 if s < 0 else 5
		k.slang([V(s * 5, 16, 2), V(s * 11, 12, 5)], [3.0, 2.5], P.ROZE, 2)
		k.staf(V(s * 11, 12, 5), V(s * 14, 9.5, 7), 2.3, 2.5, vel, 1)
	# het hoofd, met haar van wol
	k.groep = 6
	k.bol(V(0, 28, 2), V(10.5, 10, 9.5), vel, 1)
	k.groep = 7
	var haar := func(l: Vector3) -> int: return 1 if sin(l.x * 1.5) > 0.3 else 0
	k.bol(V(0, 31.5, -0.5), V(12, 10, 10.5), R.ORANJE, 2).verf = haar
	k.bol(V(0, 24.5, 9), V(9, 9.2, 10), R.ORANJE, 2).weg = true
	for s: float in [-1.0, 1.0]:
		k.groep = 8 if s < 0 else 9
		k.slang([V(s * 11, 28, 2), V(s * 15, 24, 4), V(s * 15.5, 17, 6)], [3.0, 3.4, 2.4], R.ORANJE, 2, 0.5)
		k.groep += 2
		k.bol(V(s * 12.6, 28.5, 4.4), V(2.6, 2.4, 2.0), P.ROZE, 3)
	for s: float in [-1.0, 1.0]:
		k.pix(V(s * 4.2, 27.5, 11), [".XX.", "XoXX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
		k.pix(V(s * 7.4, 24, 10), ["rr", "rr"], {"r": P.ROZE[2]})
	k.pix(V(0, 23.2, 11), ["X...X", ".XXX."], {"X": R.ROOD[3]})
	return k.plaat()

static func pap() -> Object:
	var k := Klei.new()
	k.bol(V(0, 15, 0), V(20, 14.5, 20), P.BLAUW, 2).glans = 1.0
	k.vormen[-1].verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if l.y > -3.6 or (l.y < -5.4 and l.y > -7.0) else null
	k.bus(V(0, 1.6, 0), 1.6, 8.5, 9, R.WIT, 2, 0.8)
	k.doos(V(0, 28, 0), V(40, 12, 40), R.WIT, 2, 0.1).weg = true
	k.bol(V(0, 16.5, 0), V(17.6, 11, 17.6), R.WIT, 3).weg = true
	k.groep = 1
	k.bol(V(0, 12.6, 0), V(17.4, 3.6, 17.4), P.ZAND, 1).verf = func(l: Vector3) -> Variant:
		if Vector2(l.x - 1.0, l.z + 1.0).length() < 4.6: return [R.GOUD, 1]
		return 1 if Ruis.punt(floori(l.x / 2.0), floori(l.z / 2.5), 9) < 0.16 else 0
	k.groep = 2
	k.slang([V(8, 15, 2), V(17, 24, -4), V(23, 31, -7)], [1.5, 1.4, 1.7], R.METAAL, 2, 0.5)
	k.bol(V(7.4, 14.8, 2.5), V(4.6, 1.4, 3.4), R.METAAL, 2, 0.0, V(0, 20, 20))
	R.damp(k, V(-5, 30, 0))
	return k.plaat()
