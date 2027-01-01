# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 14, leeswoorden van Los: kop lip rol deeg meel mees meer boer doel roer dijk buik luis ruit tien beuk held park knie knop straat opa oma regen zomer lezen eten bol.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"kop": kop, "lip": lip, "rol": rol, "deeg": deeg, "meel": meel, "koolmees": mees, "meer": meer, "boer": boer, "doel": doel, "roer": roer, "dijk": dijk,
	"buik": buik, "luis": luis, "ruit": ruit, "tien": tien, "beuk": beuk, "held": held, "park": park, "knie": knie, "knop": knop, "straat": straat, "opa": opa, "oma": oma, "regen": regen,
	"zomer": zomer, "lezen": lezen, "eten": eten, "bol": bol}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func _grond(k: Klei, verf := Callable(), b := 18.0, d := 18.0) -> void:
	k.doos(V(0, 3.4, 0), V(b, 3.4, d), P.GRAS, 2, 0.9).verf = func(l: Vector3) -> Variant:
		if l.y < 1.4: return [P.AARDE, 2 if Ruis.punt(floori((l.x + l.z) / 3.0), floori(l.y / 2.0), 2) > 0.3 else 3]
		if verf.is_valid():
			var u: Variant = verf.call(l)
			if u != null: return u
		var r := Ruis.punt(floori(l.x / 1.8), floori(l.z / 1.8), 7)
		return -1 if r < 0.16 else (1 if r > 0.86 else 0)

## Een diertje dat rechtop staat: voeten, lijf en kop; geeft het midden van de kop. `oren`: rond, punt, lang of hang. Armen en kleren doe je zelf; groepen tot 9 zijn bezet.
static func _wie(k: Klei, vacht: Array, toon: int, oren: String, lijf: Array, lijftoon: int, snuit: Array = P.PLEISTER) -> Vector3:
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 5.4, 9, 0), V(s * 6, 3.4, 2), 4.6, 4.0, vacht, toon + 1)
		k.bol(V(s * 6.4, 2.6, 4), V(4.6, 2.8, 5.2), vacht, toon + 1)
	k.groep = 2
	k.bol(V(0, 15, 0), V(10.6, 11, 9.0), lijf, lijftoon)
	var m := V(0, 34, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		match oren:
			"rond":
				k.bol(m + V(s * 9.6, 9.0, -1), V(4.6, 4.6, 2.4), vacht, toon)
				k.vlek(m + V(s * 9.6, 9.0, 1.6), V(2.8, 2.8, 2.0), P.ROZE, 1)
			"groot":
				k.bol(m + V(s * 12.4, 8.0, -2), V(8.0, 8.4, 2.4), vacht, toon)
				k.vlek(m + V(s * 12.4, 8.0, 0.6), V(5.4, 5.8, 2.0), P.ROZE, 1)
			"punt":
				k.staf(m + V(s * 7.4, 7, -1), m + V(s * 10.4, 16, -1), 4.4, 1.0, vacht, toon)
				k.vlek(m + V(s * 8.8, 11, 3), V(1.7, 3.6, 2.6), P.ROZE, 2)
			"lang":
				k.slang([m + V(s * 4.6, 8, -1), m + V(s * 6.4, 17, -2), m + V(s * 7.4, 24, -2)], [3.0, 3.6, 2.4], vacht, toon)
				k.vlek(m + V(s * 6.4, 18, 1.4), V(1.6, 6.4, 2.0), P.ROZE, 2)
			"hang": k.slang([m + V(s * 9.6, 6, 0), m + V(s * 14, 1, 1), m + V(s * 14, -6, 3)], [3.2, 4.2, 3.4], vacht, toon + 1, 1.0)
	k.groep = 4
	k.bol(m, V(12.4, 10.8, 10.2), vacht, toon)
	k.bol(m + V(0, -3.8, 7.6), V(5.8, 4.2, 4.2), snuit, 1, 1.0)
	return m

static func _gezicht(k: Klei, m: Vector3, neus: Color, mond := 0) -> void:
	k.kijk(m, -4.8, 1.4, 4)
	k.kijk(m, 5.6, 1.4, 4)
	k.op(m, 0.5, -2.6, ["XXXX", ".XX."], {"X": neus})
	k.op(m, 0.5, -5.9, [["X..X", ".XX."], ["X....X", ".XXXX."]][mond], {"X": neus})
	k.blos(m, -8.2, -3.0, P.ROZE[2])
	k.blos(m, 9.0, -3.0, P.ROZE[2])

static func _arm(k: Klei, punten: Array, rij: Array, toon: int, hand_: Array, handtoon: int) -> void:
	k.slang(punten, [3.7, 3.3, 2.9], rij, toon, 0.6)
	k.bol(punten[-1] + (punten[-1] - punten[-2] as Vector3).normalized() * 1.4, V(3.1, 2.9, 2.9), hand_, handtoon)

static func kop() -> Object:
	var k := Klei.new()
	k.draai(-18)
	# een kopje op een schotel, met dampende chocola
	k.bol(V(0, 3.2, 0), V(22, 3.4, 22), P.ROZE, 1)
	k.bol(V(0, 6.4, 0), V(19.4, 3.4, 19.4), P.ROZE, 0).weg = true
	k.groep = 1
	k.ring(V(16, 16, 0), 6.0, 2.2, P.ROZE, 2, V(90, 0, 0))
	k.groep = 2
	k.bus(V(0, 16, 0), 12.0, 10.6, 14.6, P.ROZE, 2, 2.4).verf = func(l: Vector3) -> Variant:
		var h := fposmod(atan2(l.z, l.x) / TAU * 8.0, 1.0) - 0.5
		return [R.WIT, 1] if Vector2(h * 11.0, l.y).length() < 3.2 and Vector2(h * 11.0, l.y).length() > 1.2 else null
	k.vormen[-1].glans = 1.0
	k.bus(V(0, 24, 0), 9.0, 11.4, 13.0, P.ROZE, 1, 0.8).weg = true
	k.groep = 3
	k.bus(V(0, 24.4, 0), 1.0, 12.6, 12.8, R.BRUIN, 4, 0.3)
	k.bol(V(1, 25.6, 0), V(6.4, 2.6, 6.0), R.WIT, 1)
	R.damp(k, V(-4, 37, 0))
	return k.plaat()

static func lip() -> Object:
	var k := Klei.new()
	var h := R.HUID
	# een gezichtje dat pruilt, met een dikke onderlip
	k.groep = 1
	k.bol(V(0, 21, -4), V(19, 21, 14), h, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		k.bol(V(s * 18.0, 22, -5), V(3.6, 5.4, 3.0), h, 2)
		k.groep = 3
		k.bol(V(s * 6.8, 33.4, 6.0), V(4.8, 5.4, 3.2), R.WIT, 1)
		k.op(V(s * 6.8, 33.4, 6.0), 0.5, 1.6, [".XX.", "XXoX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
		k.op(V(s * 6.8, 33.4, 6.0), 0.5, 7.4, ["....XX", "..XXX.", "XXX..."] if s < 0 else ["XX....", ".XXX..", "...XXX"], {"X": R.BRUIN[4]})
	k.groep = 4
	k.bol(V(0, 27.0, 10), V(3.2, 2.8, 3.0), h, 2)
	# de lippen
	k.groep = 5
	k.slang(Klei.bocht([V(-7.6, 15.0, 8.0), V(0, 19.0, 10.6), V(7.6, 15.0, 8.0)], 4), 1.6, P.ROZE, 3, 0.4)
	k.groep = 6
	k.bol(V(0, 13.6, 9.6), V(7.8, 3.9, 5.6), P.ROZE, 2).glans = 1.0
	# een traan
	k.groep = 7
	k.bol(V(12.8, 24.4, 9), V(2.0, 2.2, 1.6), P.WATER, 3, 0.8)
	k.staf(V(12.6, 25.6, 9), V(12.0, 29, 9), 1.3, 0.3, P.WATER, 3, 0.8)
	for q: Array in [[-3, 5], [0, 7], [3.4, 5]]: k.lijn(V(q[0] * 0.5, 41, -4), V(q[0] * 1.6, 41 + q[1], -4), R.BRUIN[4])
	return k.plaat()

static func rol() -> Object:
	var k := Klei.new()
	k.stel(V(-4, 15, 0), V(0, -30, 0))
	# een rol papier, met een los stuk
	k.groep = 1
	k.bus(V(0, 0, 0), 11.0, 15, 15, R.WIT, 1, 0.8, V(90, 0, 0)).verf = func(l: Vector3) -> Variant:
		if absf(l.y) > 10.4:
			var d := Vector2(l.x, l.z).length()
			return 1 if fposmod(d, 2.6) < 0.8 else 0
		return null
	k.bus(V(0, 0, 0), 20.0, 5.4, 5.4, P.HOUT, 3, 0.4, V(90, 0, 0)).weg = true
	k.ring(V(0, 0, 10.6), 5.8, 0.9, P.HOUT, 2, V(90, 0, 0))
	k.groep = 2
	k.doos(V(15, -4.0, 0), V(0.8, 9.0, 10.8), R.WIT, 1, 0.4)
	k.doos(V(22, -13.8, 0), V(8.0, 0.8, 10.8), R.WIT, 1, 0.4).verf = func(l: Vector3) -> int: return 1 if absf(l.x - 1.0) < 0.5 and posmod(floori(l.z), 2) == 0 else 0
	return k.plaat()

static func deeg() -> Object:
	var k := Klei.new()
	# een plak deeg met een deegroller erop
	k.plank(Klei.rondom([[-23, 1], [-17, 10], [-5, 13], [8, 11.4], [21, 8], [24, -3], [16, -12], [2, -14], [-13, -11]], 4), 2.2, P.ZAND, 1, 2.0, V(0, 2.2, 3), V(-90, 0, 0)).verf = func(l: Vector3) -> int: return 1 if Ruis.vlek(l.x, l.y, 5.0, 3) > 0.70 else 0
	k.draai(-24, V(0, 0, 0))
	k.groep = 1
	k.bus(V(0, 11, 0), 15.0, 7.0, 7.0, P.HOUT, 2, 1.2, V(0, 0, 90)).verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.y / 7.0), floori(atan2(l.z, l.x) * 5.0), 4) < 0.2 else 0
	k.groep = 2
	for s: float in [-1.0, 1.0]:
		k.staf(V(s * 15, 11, 0), V(s * 20, 11, 0), 2.0, 2.0, P.HOUT, 4)
		k.staf(V(s * 20, 11, 0), V(s * 26, 11, 0), 3.0, 2.6, R.ROOD, 2)
	k.T = Transform3D.IDENTITY
	for q: Array in [[-22, 14, 0], [24, 8, 8], [-8, 30, 0], [14, 28, 0]]: k.pix(V(q[0], q[1], q[2]), [".w.", "www", ".w."], {"w": R.WIT[1]}, true)
	return k.plaat()

static func meel() -> Object:
	var k := Klei.new()
	k.draai(-26)
	# een zak meel, met een korenaar erop, en wat gemorst
	k.doos(V(0, 16, 0), V(13, 16, 9), P.PLEISTER, 1, 3.4).verf = func(l: Vector3) -> Variant:
		return 1 if Ruis.vlek(l.x, l.y + l.z, 5.0, 6) > 0.72 else 0
	k.pix(V(0, 15, 9.4), ["....y....", "...yYy...", ".y.yYy.y.", ".yy.Y.yy.", "..yyYyy..", ".y..Y..y.", ".yy.Y.yy.", "..yyYyy..", "....Y....", "....Y....", "....Y...."], {"y": R.GOUD[2], "Y": R.GOUD[4]})
	k.groep = 1
	k.doos(V(0, 32.4, 0), V(12.4, 2.6, 7.4), P.PLEISTER, 1, 1.6)
	k.doos(V(0, 29.4, 0), V(13, 1.3, 9), R.ROOD, 2, 1.0)
	k.T = Transform3D.IDENTITY
	k.groep = 2
	k.bol(V(17, 1, 11), V(9, 3.0, 5.4), R.WIT, 1)
	k.bol(V(10, 0.6, 15), V(4.4, 1.6, 3.0), R.WIT, 1, 1.0)
	return k.plaat()

static func mees() -> Object:
	var k := Klei.new()
	k.draai(-28)
	var g := R.GOUD
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(1, 8, s * 3.6), V(2, 1, s * 4.0), 0.9, 0.9, P.GROT, 3)
		for h: float in [-0.5, 0.0, 0.5]: k.staf(V(2, 1, s * 4.0), V(2 + cos(h) * 5.0, 0.6, s * 4.0 + sin(h) * 5.0), 0.8, 0.6, P.GROT, 3)
	k.groep = 2
	k.plank([[-27, -3], [-28, 3], [-10, 4], [-10, -4]], 1.6, P.BLAUW, 4, 0.8, V(0, 17, 0), V(-90, 0, 14))
	# geel, met een zwarte das
	k.groep = 3
	k.bol(V(-1, 15.4, 0), V(13.4, 11.8, 11.2), g, 1, 0.0, V(0, 0, 14)).verf = func(l: Vector3) -> Variant:
		if l.y > 4.4: return [P.MOS, 3]
		return [R.INKT, 3] if absf(l.z + l.x * 0.1) < 1.9 and l.x > -6.0 else null
	k.groep = 4
	k.bol(V(-5, 17.4, 10.2), V(10.4, 6.4, 2.4), P.BLAUW, 3, 0.0, V(0, 4, 18)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if absf(l.x - 1.0) < 0.9 else (1 if l.x < 0.0 and fposmod(l.y, 2.8) < 1.3 else 0)
	# zwarte kop met witte wangen
	k.groep = 5
	var m := V(9, 28, 0.6)
	k.bol(m, V(10, 9.6, 9.8), R.INKT, 3)
	k.vlek(V(11.4, 26.4, 9), V(6.4, 4.8, 6.0), R.WIT, 1)
	k.vlek(V(15, 26.4, -6), V(5.4, 4.8, 5.0), R.WIT, 1)
	k.groep = 6
	k.bus(V(19.8, 26.6, 1.6), 3.0, 2.4, 0.4, P.GROT, 4, 0.3, V(0, -6, -96))
	k.op(m, 0.0, 2.4, [".ww.", "wXXw", "wXXw", ".ww."], {"X": Klei.OOG, "w": R.WIT[1]})
	k.op(m, 7.4, 2.4, [".w.", "wXw", "wXw", ".w."], {"X": Klei.OOG, "w": R.WIT[1]})
	return k.plaat()

static func meer() -> Object:
	var k := Klei.new()
	k.draai(-45)
	_grond(k, func(l: Vector3) -> Variant:
		var d := Vector2(l.x - 1.0, l.z * 0.92).length() + 1.6 * sin(atan2(l.z, l.x) * 3.0)
		if d < 14.0: return [P.WATER, 1 if fposmod(l.z + sin(l.x * 0.6) * 1.4, 5.4) < 0.9 and fposmod(l.x + l.z * 0.6, 9.0) < 5.0 else 3]
		return [P.ZAND, 2] if d < 15.6 else null, 21.0, 21.0)
	# een zeilbootje, en dennen aan de kant
	for q: Array in [[-16, -17, 1.0], [-8, -19, 0.8], [17, -16, 0.9]]:
		k.groep += 1
		k.staf(V(q[0], 6, q[1]), V(q[0], 10, q[1]), 1.2, 1.2, P.HOUT, 4)
		for i in 2: k.bus(V(q[0], 13 + i * 6.0, q[1]), 5.0 * q[2], (6.0 - i * 1.8) * q[2], 0.3, P.NAALD, 2, 0.6)
	k.T = Transform3D.IDENTITY
	k.groep = 9
	k.plank(Klei.rondom([[-8, 4.4], [-5, 0], [5, 0], [9, 4.4]], 2), 2.4, R.ROOD, 2, 1.0, V(1, 7, 2))
	k.groep = 10
	k.staf(V(1, 10, 2), V(1, 27, 2), 0.7, 0.6, P.HOUT, 4)
	k.plank([[2.0, 12.6], [2.0, 26.6], [10, 12.6]], 0.6, R.WIT, 1, 0.2, V(0, 0, 2))
	k.plank([[0.2, 13.4], [0.2, 24], [-5.4, 13.4]], 0.6, R.GOUD, 1, 0.2, V(0, 0, 2))
	return k.plaat()

static func boer() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	# een hond met een strohoed, een overall en een hooivork
	var m := _wie(k, P.HOUT, 1, "hang", R.ROOD, 2)
	k.groep = 5
	k.bol(V(0, 11, 0), V(11, 9.4, 9.6), P.BLAUW, 3)
	for s: float in [-1.0, 1.0]:
		k.staf(V(s * 5, 18, 8), V(s * 5, 24, 4), 1.5, 1.5, P.BLAUW, 3)
		k.bol(V(s * 5, 17.6, 9.2), V(1.4, 1.4, 1.0), R.GOUD, 2)
	k.groep = 6
	k.staf(V(18, 0, 9), V(18, 44, 6), 1.3, 1.3, P.HOUT, 4)
	k.slang([V(13.4, 50, 6), V(13.4, 45, 6), V(22.6, 45, 6), V(22.6, 50, 6)], 1.0, R.METAAL, 3)
	for x: float in [13.4, 18.0, 22.6]: k.staf(V(x, 45, 6), V(x, 54, 6), 1.0, 0.6, R.METAAL, 3)
	k.groep = 7
	_arm(k, [V(-9, 20, 2), V(-15, 14, 5), V(-12, 9, 9)], R.ROOD, 2, P.HOUT, 1)
	k.groep = 8
	_arm(k, [V(9, 20, 2), V(16, 16, 6), V(17.4, 21, 9)], R.ROOD, 2, P.HOUT, 1)
	k.groep = 9
	k.bol(m + V(0, 8.4, 0), V(18, 2.2, 15), R.GOUD, 2).verf = func(l: Vector3) -> int: return 1 if fposmod(Vector2(l.x, l.z).length(), 3.0) < 1.0 else 0
	k.groep = 10
	k.bol(m + V(0, 10.4, 0), V(9.4, 8.4, 8.8), R.GOUD, 2).verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if l.y < 2.6 else (1 if fposmod(l.y, 3.0) < 1.0 else 0)
	_gezicht(k, m, R.BRUIN[5], 1)
	return k.plaat()

static func doel() -> Object:
	var k := Klei.new()
	k.draai(-26)
	# een doel met een net, en de bal ligt erin
	var w := R.WIT
	k.groep = 1
	k.plank([[-22, 0], [-22, 27], [22, 27], [22, 0]], 0.5, P.STEEN, 2, 0.1, V(0, 0, -11), V(14, 0, 0)).verf = func(_l: Vector3, q: Vector2i) -> Variant: return null if posmod(q.x, 4) == 0 or posmod(q.y, 4) == 0 else false
	for s: float in [-1.0, 1.0]: k.plank([[-12, 0], [0, 27], [0, 0]], 0.5, P.STEEN, 2, 0.1, V(s * 22, 0, 0), V(0, 90 if s < 0 else 90, 0)).verf = func(_l: Vector3, q: Vector2i) -> Variant: return null if posmod(q.x, 4) == 0 or posmod(q.y, 4) == 0 else false
	k.groep = 2
	for s: float in [-1.0, 1.0]:
		k.staf(V(s * 22, 0.6, 0), V(s * 22, 28, 0), 1.7, 1.7, w, 1)
		k.staf(V(s * 22, 0.8, 0), V(s * 22, 0.8, -12), 1.2, 1.2, w, 2)
	k.staf(V(-22, 28, 0), V(22, 28, 0), 1.7, 1.7, w, 1)
	k.groep = 3
	k.bol(V(5, 6.4, 7), V(6.4, 6.4, 6.4), w, 1).verf = func(l: Vector3) -> Variant:
		for q: Vector3 in [Vector3(0.2, 0.5, 0.85), Vector3(0.9, 0.1, 0.3), Vector3(-0.6, -0.1, 0.8), Vector3(0.4, -0.7, 0.6), Vector3(-0.5, 0.8, 0.2)]: if l.normalized().dot(q.normalized()) > 0.90: return [R.INKT, 3]
		return null
	return k.plaat()

static func roer() -> Object:
	var k := Klei.new()
	k.stel(V(0, 25, 0), V(-10, -24, 0))
	var h := P.HOUT
	# het stuurwiel van een schip
	k.groep = 1
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		k.slang([V(cos(a) * 4, sin(a) * 4, 0), V(cos(a) * 18, sin(a) * 18, 0), V(cos(a) * 24.4, sin(a) * 24.4, 0)], [1.4, 1.5, 2.3], h, 2)
	k.groep = 2
	k.bus(Vector3.ZERO, 2.0, 17.6, 17.6, h, 3, 1.0, V(90, 0, 0))
	k.bus(Vector3.ZERO, 8.0, 13.0, 13.0, h, 4, 0.3, V(90, 0, 0)).weg = true
	k.groep = 3
	k.ring(V(0, 0, 2.0), 15.4, 0.8, R.GOUD, 2, V(90, 0, 0))
	k.groep = 4
	k.bus(Vector3.ZERO, 3.4, 5.4, 5.4, h, 3, 1.0, V(90, 0, 0))
	k.bol(V(0, 0, 3.6), V(2.8, 2.8, 1.6), R.GOUD, 2).glans = 2.0
	# de voet eronder
	k.T = Transform3D.IDENTITY
	k.groep = 0
	k.draai(-24)
	k.doos(V(0, 11, -6), V(3.4, 12, 3.0), h, 4, 0.8)
	k.doos(V(0, 1.6, -6), V(8.4, 1.6, 7.0), h, 4, 0.8)
	return k.plaat()

static func dijk() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-32)
	# een groene dijk met water erachter, en een schaapje erop
	k.groep = 1
	k.doos(V(0, 2.0, -12), V(24, 2.0, 9), P.WATER, 3, 0.6).verf = func(l: Vector3) -> int: return -2 if fposmod(l.z, 4.6) < 1.0 and Ruis.punt(floori(l.x / 6.0), floori(l.z / 4.6), 7) < 0.6 and l.y > 1.0 else 0
	k.groep = 2
	k.plank([[-14, 0], [-5, 14], [3, 14], [15, 0]], 24, P.GRAS, 2, 1.0, V(0, 0, 4), V(0, -90, 0)).verf = func(l: Vector3) -> Variant:
		if l.y > 13.0 and absf(l.x + 1.0) < 2.4: return [P.ZAND, 2]
		var r := Ruis.punt(floori(l.z / 2.0), floori((l.x + l.y) / 2.0), 7)
		return -1 if r < 0.14 else (1 if r > 0.84 else 0)
	k.groep = 3
	for q: Array in [[-5, 8, 15], [6, 7.4, 16]]:
		k.groep = 3
		for s: float in [-2.4, 2.4]: k.staf(V(q[0] + s, q[1] - 1, q[2]), V(q[0] + s, q[1] - 4, q[2] + 1), 1.0, 0.9, R.INKT, 3)
		k.bol(V(q[0], q[1] + 2, q[2]), V(5.0, 3.9, 3.9), R.WIT, 1).verf = R.blaadjes(3, 1.8)
		k.groep = 4
		k.bol(V(q[0] + 5.0, q[1] + 3.0, q[2] + 1), V(2.4, 2.3, 2.3), R.INKT, 2)
	# een molentje in de verte
	k.groep = 5
	k.bus(V(-15, 19, 2), 5.0, 3.4, 2.2, P.BAKSTEEN, 2, 0.5)
	k.bol(V(-15, 24, 2), V(2.6, 2.3, 2.6), P.HOUT, 4)
	k.groep = 6
	for i in 4: k.staf(V(-15, 24, 5), V(-15 + cos(i * PI / 2.0 + 0.6) * 7.0, 24 + sin(i * PI / 2.0 + 0.6) * 7.0, 5), 0.8, 1.1, R.WIT, 1)
	return k.plaat()

static func buik() -> Object:
	var k := Klei.new()
	var v := R.BRUIN
	# een beertje met een dikke volle buik
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.bol(V(s * 12, 5.4, 8), V(6.0, 5.6, 7.0), v, 3)
		k.bol(V(s * 13, 6, 15), V(4.2, 4.6, 2.6), P.PLEISTER, 1)
	k.groep = 2
	k.bol(V(0, 18, 0), V(18, 17, 15), v, 2)
	k.groep = 3
	k.bol(V(0, 17, 4), V(14.4, 14, 13), P.PLEISTER, 1)
	k.pix(V(0.6, 16, 18), [".X.", "X..", ".X."], {"X": P.PLEISTER[4]})
	k.groep = 4
	for s: float in [-1.0, 1.0]:
		k.slang([V(s * 15, 27, 1), V(s * 20, 20, 7), V(s * 12, 20, 15)], [4.4, 4.0, 3.6], v, 2, 0.8)
		k.bol(V(s * 10.6, 20, 16), V(3.8, 3.4, 2.8), v, 3)
	var m := V(0, 42, 0)
	for s: float in [-1.0, 1.0]:
		k.groep = 5
		k.bol(m + V(s * 9.0, 8.0, -1), V(4.2, 4.2, 2.4), v, 2)
		k.vlek(m + V(s * 9.0, 8.0, 1.6), V(2.5, 2.5, 2.0), P.ROZE, 1)
	k.groep = 6
	k.bol(m, V(11.6, 10, 9.6), v, 2)
	k.bol(m + V(0, -3.6, 7.2), V(5.6, 4.0, 4.0), P.PLEISTER, 1, 1.0)
	for s: float in [-1.0, 1.0]: k.op(m, s * 4.8 + 0.5, 1.6, [".XX.", "X..X"], {"X": Klei.OOG})
	k.op(m, 0.5, -2.4, ["XXXX", ".XX."], {"X": v[5]})
	k.op(m, 0.5, -5.6, ["X....X", ".XXXX."], {"X": v[5]})
	return k.plaat()

static func luis() -> Object:
	var k := Klei.new()
	k.maat = 0.91
	var g := P.MOS
	# een groen luisje op een blad
	k.groep = 1
	R.blad(k, V(-27, 3, 4), V(27, 5, -3), 26.0, R.GROEN, 2)
	for s: float in [-1.0, 1.0]: for i in 3:
		k.groep = 2
		k.slang([V(s * 5, 11, -3 + i * 5.0), V(s * 14, 13, -4 + i * 6.0), V(s * 17, 5, -4 + i * 7.0)], [1.2, 1.0, 0.8], g, 4)
	k.groep = 3
	k.bol(V(0, 15, -5), V(12.4, 11, 12), g, 1).glans = 1.0
	var m := V(0, 17, 8)
	k.groep = 4
	k.bol(m, V(8.4, 7.8, 7.0), g, 1)
	for s: float in [-1.0, 1.0]:
		k.lijn(m + V(s * 3.0, 7, 0), m + V(s * 7.0, 15, 0), g[5])
		k.groep = 5
		k.bol(m + V(s * 7.2, 15.6, 0), V(1.5, 1.5, 1.5), g, 3)
	k.kijk(m, -3.2, 1.2, 5)
	k.kijk(m, 4.4, 1.2, 5)
	k.lach(m, 0.5, -3.8, g[5], 5)
	return k.plaat()

static func ruit() -> Object:
	var k := Klei.new()
	k.stel(V(0, 24, 0), V(-14, -18, 0))
	var g := R.GOUD
	# een ruit van gekleurd glas in lood
	k.plank([[0, 24], [17, 0], [0, -24], [-17, 0]], 1.8, R.INKT, 3, 0.6)
	k.groep = 1
	k.plank([[0, 21], [14.6, 0], [0, -21], [-14.6, 0]], 2.4, P.BLAUW, 1, 0.4).verf = func(l: Vector3) -> Variant:
		if absf(absf(l.x) * 1.43 + absf(l.y) - 11.0) < 1.0 or (absf(l.x) * 1.43 + absf(l.y) > 11.0 and (absf(l.x) < 0.7 or absf(l.y) < 0.7)): return [R.INKT, 3]
		var licht := -1 if fposmod(l.x + l.y * 0.7, 9.0) < 1.8 else 0
		if absf(l.x) * 1.43 + absf(l.y) < 11.0: return [R.GOUD, 2 + licht]
		return [[P.BLAUW, R.ROOD, P.MINT, P.LILA][int(l.x > 0.0) + 2 * int(l.y > 0.0)], 2 + licht]
	return k.plaat()

static func tien() -> Object:
	var k := Klei.new()
	var a := 5.0
	# twee dobbelstenen met allebei vijf
	for q: Array in [[V(-12, 0, -5), R.ORANJE, -45.0, 1], [V(13, 0, 6), P.MINT, -28.0, 2]]:
		k.groep = q[3]
		k.draai(q[2], q[0])
		k.doos(V(0, 10.4, 0), V(10.4, 10.4, 10.4), q[1], 2, 3.0).verf = func(l: Vector3) -> Variant:
			var p := l.abs()
			var u := Vector2(l.x, l.z) if p.y > p.x and p.y > p.z else (Vector2(l.x, l.y) if p.z > p.x else Vector2(l.z, l.y))
			for s: Array in [[-a, -a], [a, a], [-a, a], [a, -a], [0, 0]]: if (u - Vector2(s[0], s[1])).length() < 2.0: return [R.WIT, 0]
			return null
	return k.plaat()

static func beuk() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	# een grote boom met bruinrood blad en beukennootjes eronder
	k.slang([V(0, -1, 0), V(0, 10, 0), V(0, 24, 0)], [5.6, 4.0, 3.4], P.STEEN, 3, 1.0)
	for h: float in [200.0, 330.0, 80.0]: k.staf(V(0, 2), V(cos(deg_to_rad(h)) * 8, 0, sin(deg_to_rad(h)) * 6), 2.6, 1.0, P.STEEN, 3, 1.5)
	k.groep = 1
	for q: Array in [[0, 39, 0, 16], [-13, 32, 2, 10.5], [13, 33, 1, 10.5], [-5, 30, 9, 9.5], [6, 29, 8, 9.5], [0, 50, 0, 9.0]]:
		k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.92, q[3]), P.HERFST, 3).verf = R.blaadjes(int(q[0]) + 24)
	k.groep = 2
	for q: Array in [[-13, 12], [11, 14], [2, 17]]: k.bol(V(q[0], 1.6, q[1]), V(2.2, 1.9, 1.9), R.BRUIN, 3)
	for q: Array in [[17, 9], [-18, 6]]: k.bol(V(q[0], 0.8, q[1]), V(3.0, 0.8, 1.9), P.HERFST, 2)
	return k.plaat()

static func held() -> Object:
	var k := Klei.new()
	k.maat = 0.86
	# een konijn met een cape en een masker, de handen in de zij
	k.groep = 11
	k.plank(Klei.rondom([[-8, 25], [-21, 12], [-27, -1], [-13, 1.4], [0, -1], [13, 1.4], [28, 3], [22, 14], [8, 25]], 3), 1.3, P.LILA, 3, 0.8, V(0, 0, -8)).verf = func(l: Vector3) -> int: return 1 if sin(l.x * 0.6) < -0.5 else 0
	var m := _wie(k, P.HOUT, 1, "lang", R.GROEN, 2, R.WIT)
	k.groep = 5
	var ster: Array = []
	for i in 10:
		var d := 5.0 if i % 2 == 0 else 2.3
		ster.append([sin(TAU * i / 10.0) * d, cos(TAU * i / 10.0) * d])
	k.plank(ster, 0.8, R.GOUD, 2, 0.4, V(0, 16, 9.2), V(-6, 0, 0))
	k.groep = 6
	k.ring(V(0, 23, 1), 6.0, 1.9, P.LILA, 3)
	for s: float in [-1.0, 1.0]:
		k.groep = 7 if s < 0 else 8
		_arm(k, [V(s * 8.4, 20, 2), V(s * 17, 15, 4), V(s * 9.6, 10, 8)], R.GROEN, 2, R.GOUD, 2)
	k.groep = 4
	k.vlek(m + V(0, 6.6, 8), V(13.4, 4.2, 8), P.LILA, 4)
	for s: float in [-1.0, 1.0]: k.op(m, s * 5.0 + 0.5, 1.6, [".ww.", "wXXw", "wXXw", ".ww."], {"X": Klei.OOG, "w": R.WIT[0]})
	k.op(m, 0.5, -2.8, ["rrr", ".r."], {"r": P.ROZE[4]})
	k.op(m, 0.5, -6.0, ["X....X", ".XXXX."], {"X": R.BRUIN[4]})
	return k.plaat()

static func park() -> Object:
	var k := Klei.new()
	k.draai(-45)
	_grond(k, func(l: Vector3) -> Variant:
		if Vector2(l.x - 8.0, l.z + 7.0).length() < 7.4: return [P.WATER, 2]
		if Vector2(l.x - 8.0, l.z + 7.0).length() < 8.6: return [P.STEEN, 2]
		if absf(l.z - 6.0 - sin(l.x * 0.18) * 2.4) < 3.0: return [P.ZAND, 2]
		return null, 20.0, 20.0)
	# twee bomen, een bankje en een eendje in de vijver
	for q: Array in [[-13, -13, 1.0], [-15, -1, 0.8]]:
		k.groep += 1
		k.staf(V(q[0], 6, q[1]), V(q[0], 15, q[1]), 1.9, 1.6, P.HOUT, 4)
		k.groep += 1
		k.bol(V(q[0], 15 + 7.0 * q[2], q[1]), V(8.0, 8.4, 8.0) * q[2], P.LOOF, 2).verf = R.blaadjes(int(q[0]) + 30, 2.0)
	k.groep = 9
	k.doos(V(-2, 10, 14), V(7.0, 0.9, 2.4), P.HOUT, 2, 0.4)
	k.doos(V(-2, 13.6, 11.8), V(7.0, 2.0, 0.7), P.HOUT, 2, 0.4)
	for x: float in [-7.4, 3.4]: k.doos(V(x, 8, 14), V(0.8, 2.0, 2.0), R.INKT, 3, 0.3)
	k.groep = 10
	k.bol(V(7, 9, -6), V(3.6, 2.4, 2.6), R.GOUD, 1)
	k.bol(V(10, 12, -6), V(2.4, 2.3, 2.3), R.GOUD, 1, 0.6)
	k.staf(V(12, 11.8, -5.6), V(14, 11.6, -5.2), 0.9, 0.4, R.ORANJE, 3)
	k.groep = 11
	k.staf(V(15, 6, 14), V(15, 22, 14), 0.9, 0.8, R.INKT, 3)
	k.bol(V(15, 24, 14), V(2.8, 3.0, 2.8), R.GOUD, 1).vlak = true
	return k.plaat()

static func knie() -> Object:
	var k := Klei.new()
	var h := R.HUID
	k.stel(V(0, 0, 0), V(0, -14, 0))
	# van dichtbij: een gebogen knie met een pleister
	k.slang([V(-22, 23, -8), V(3, 32, 4)], [11.4, 10.6], h, 2, 3.0)
	k.bol(V(5, 30, 6), V(12, 11.4, 10.4), h, 1, 4.0)
	k.slang([V(6, 26, 4), V(5, 8, 2), V(4.6, 2, 2)], [9.6, 8.0, 7.4], h, 2, 3.0)
	k.groep = 1
	k.stel(V(-20, 22.4, -7), V(0, -40, 70))
	k.bus(V(0, 2, 0), 7.0, 14.0, 13.0, P.BLAUW, 3, 4.0)
	k.bus(V(0, -5.4, 0), 1.8, 14.4, 14.4, P.BLAUW, 2, 1.0)
	# de pleister, kruiselings
	k.groep = 2
	k.stel(V(2.6, 32.6, 17.4), V(-24, -10, 24))
	for z: float in [0.0, 90.0]: k.doos(V(0, 0, -0.4 - z * 0.01), V(9.4, 3.2, 1.6), P.ZAND, 4, 1.4, V(0, 0, z)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if absf(l.x) < 2.6 else (1 if posmod(floori(l.x), 2) == 0 and posmod(floori(l.y), 2) == 0 else 0)
	var p: Object = k.plaat()
	p.dx += 11                                               # zijn midden boven het voetpunt
	return p

static func knop() -> Object:
	var k := Klei.new()
	k.draai(-32)
	# een grote rode knop waar je op wilt drukken
	k.doos(V(0, 6, 0), V(19, 6, 19), P.STEEN, 2, 1.8).verf = func(l: Vector3) -> Variant:
		if l.y > 4.6 and maxf(absf(l.x), absf(l.z)) > 14.4: return [R.GOUD, 2] if posmod(floori((l.x + l.z + 60.0) / 4.4), 2) == 0 else [R.INKT, 3]
		return null
	k.groep = 1
	k.bus(V(0, 13.4, 0), 2.0, 13.4, 13.0, R.METAAL, 3, 0.9)
	k.groep = 2
	k.bol(V(0, 15, 0), V(12, 10.4, 12), R.ROOD, 2).glans = 2.0
	return k.plaat()

static func straat() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-45)
	k.doos(V(0, 2.4, 0), V(20, 2.4, 20), P.STEEN, 3, 0.6).verf = func(l: Vector3) -> Variant:
		if l.y < 1.2: return 1
		if l.x > 1.0:
			if l.x > 9.6 and l.x < 11.0 and fposmod(l.z, 8.0) < 4.6: return [R.WIT, 1]
			return [P.GROT, 1]
		return [P.BAKSTEEN, 1] if fposmod(l.x, 4.0) > 0.8 and fposmod(l.z, 4.0) > 0.8 else [P.BAKSTEEN, 3]
	# een rijtje huizen
	var kl := [[P.ROZE, P.DAKPAN], [P.PLEISTER, P.BLAUW], [P.MINT, P.DAKPAN]]
	for i in 3:
		var z := -13.0 + i * 13.0
		var hoog := 13.0 + 2.6 * (i % 2)
		k.groep = 1 + i * 3
		k.plank([[-6.4, 4], [-6.4, hoog + 4], [0, hoog + 11], [6.4, hoog + 4], [6.4, 4]], 6.6, kl[i][0], 1, 0.3, V(-11.6, 0, z), V(0, 90, 0)).verf = func(l: Vector3) -> Variant:
			if l.z < 6.0: return null
			if absf(l.x + 2.6) < 1.9 and l.y < 11.4: return [P.HOUT, 4]
			if absf(l.x - 3.0) < 1.9 and absf(l.y - 9.0) < 2.2: return [P.WATER, 1]
			if absf(absf(l.x) - 2.6) < 1.6 and absf(l.y - hoog - 1.0) < 1.9: return [P.WATER, 1]
			return null
		for s: float in [-1.0, 1.0]:
			k.groep = 2 + i * 3 + int(s > 0)
			k.doos(V(-11.8, hoog + 8.4, z + s * 3.6), V(7.4, 0.9, 5.4), kl[i][1], 2, 0.4, V(s * 47.0, 0, 0))
	# een lantaarn
	k.groep = 12
	k.staf(V(2.0, 4, 16), V(2.0, 21, 16), 0.9, 0.8, R.INKT, 3)
	k.bol(V(2.0, 23, 16), V(2.6, 2.9, 2.6), R.GOUD, 1).vlak = true
	return k.plaat()

static func opa() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	# een oude beer met een wit baardje, een pet en een wandelstok
	var m := _wie(k, P.ROTS, 2, "rond", P.MOS, 4)
	k.groep = 5
	for y: float in [11.0, 17.0]: k.bol(V(0, y, 9.0), V(1.4, 1.4, 1.0), P.HOUT, 1)
	k.groep = 6
	k.slang(Klei.bocht([V(18, 0, 10), V(18, 20, 9), V(17, 25, 9), V(12.6, 25, 9), V(12.4, 21, 9)], 3), 1.4, P.HOUT, 4, 0.2)
	k.groep = 7
	_arm(k, [V(-9, 20, 2), V(-14, 13, 5), V(-10, 9, 10)], P.MOS, 4, P.ROTS, 2)
	k.groep = 8
	_arm(k, [V(9, 20, 2), V(15, 15, 5), V(16, 21, 9)], P.MOS, 4, P.ROTS, 2)
	# baard en wenkbrauwen
	k.groep = 9
	for s: float in [-1.0, 0.0, 1.0]: k.bol(m + V(s * 5.0, -8.6 - 2.0 * (1.0 - absf(s)), 7.4), V(4.0, 4.6, 3.2), R.WIT, 1, 1.4)
	for s: float in [-1.0, 1.0]: k.bol(m + V(s * 3.2, -4.8, 11.6), V(3.4, 1.9, 1.6), R.WIT, 1, 0.6)
	k.groep = 10
	k.bol(m + V(0, 11.0, -2), V(11.4, 4.6, 9.6), P.BLAUW, 4)
	k.bol(m + V(0, 8.6, 7.4), V(7.4, 1.5, 4.4), P.BLAUW, 5)
	k.bol(m + V(0, 15.4, -2), V(1.6, 1.3, 1.6), P.BLAUW, 3)
	k.kijk(m, -4.8, 0.6, 4)
	k.kijk(m, 5.6, 0.6, 4)
	for s: float in [-1.0, 1.0]: k.op(m, s * 5.2 + 0.5, 4.8, ["www."] if s < 0 else [".www"], {"w": R.WIT[1]})
	k.op(m, 0.5, -2.8, ["XXXX", ".XX."], {"X": P.ROTS[5]})
	return k.plaat()

static func oma() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	# een oude poes met een knotje, een bril en een sjaal; ze breit
	var m := _wie(k, P.PLEISTER, 2, "punt", P.LILA, 3, R.WIT)
	k.groep = 5
	k.bol(V(0, 21, 1), V(12, 4.4, 9.6), P.ROZE, 2).verf = func(l: Vector3) -> int: return 1 if posmod(floori(l.x / 2.0) + floori(l.z / 2.0), 2) == 0 else 0
	k.groep = 6
	k.doos(V(0, 9.4, 15), V(5.0, 5.4, 1.2), R.GOUD, 2, 0.8, V(-16, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if fposmod(l.y, 4.4) < 2.0 else null
	for s: float in [-1.0, 1.0]: k.staf(V(s * 2.0, 15, 15), V(s * 15, 20, 15), 0.9, 0.9, P.HOUT, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 7 if s < 0 else 8
		_arm(k, [V(s * 9.4, 19, 2), V(s * 15, 13, 7), V(s * 9.4, 15, 13)], P.LILA, 3, P.PLEISTER, 2)
	k.groep = 9
	k.bol(m + V(0, 9.0, -1), V(11, 4.8, 9.6), R.WIT, 2, 0.0)
	k.bol(m + V(0, 15, -2), V(5.0, 4.6, 5.0), R.WIT, 2, 0.8)
	_gezicht(k, m, P.ROZE[4])
	# de bril
	var b := {"g": R.GOUD[3]}
	for s: float in [-1.0, 1.0]: k.op(m, s * 5.2 + 0.5, 1.4, [".gggg.", "g....g", "g....g", "g....g", "g....g", ".gggg."], b)
	k.op(m, 0.5, 2.0, ["ggg"], b)
	return k.plaat()

static func regen() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	# een eend onder een paraplu, en het regent
	k.groep = 1
	k.staf(V(5, 16, 4), V(5, 46, 4), 0.9, 0.9, R.METAAL, 3)
	k.groep = 2
	k.bol(V(5, 38, 4), V(21, 17, 19), P.BLAUW, 2).verf = func(l: Vector3) -> Variant: return [R.GOUD, 1] if posmod(floori(atan2(l.z, l.x) / TAU * 8.0 + 0.3), 2) == 0 else null
	k.doos(V(5, 21, 4), V(50, 20, 50), P.BLAUW, 4, 0.1).weg = true
	k.bol(V(5, 36.4, 4), V(19.6, 15.6, 17.6), P.BLAUW, 4).weg = true
	k.bol(V(5, 55.6, 4), V(1.4, 1.9, 1.4), R.GOUD, 2)
	k.groep = 3
	for s: float in [-1.0, 1.0]: k.bol(V(-3 + s * 4.0, 1.4, 6), V(3.6, 1.5, 4.0), R.ORANJE, 2)
	k.groep = 4
	k.bol(V(-3, 9.4, 1), V(10.4, 8.4, 8.4), R.GOUD, 1)
	k.staf(V(-11, 12, -2), V(-16, 16, -3), 3.0, 1.0, R.GOUD, 1, 1.0)
	k.groep = 5
	k.slang([V(4, 12, 5), V(6, 16, 7)], [3.0, 2.4], R.GOUD, 2)
	var m := V(-2, 22, 2)
	k.groep = 6
	k.bol(m, V(8.0, 7.4, 7.4), R.GOUD, 1)
	k.groep = 7
	k.bol(m + V(1, -2.0, 8), V(4.2, 1.8, 3.2), R.ORANJE, 2)
	k.kijk(m, -3.0, 2.0, 4)
	k.kijk(m, 4.4, 2.0, 4)
	var d := {"b": P.WATER[4], "c": P.WATER[2]}
	for q: Array in [[-22, 48], [-18, 30], [-25, 18], [-20, 6], [29, 44], [27, 26], [30, 10], [24, 1], [-10, 58], [20, 58]]: k.pix(V(q[0], q[1], 4), [".b", ".b", "bb", "bc"], d, true)
	return k.plaat()

static func zomer() -> Object:
	var k := Klei.new()
	k.maat = 0.88
	# een parasol op het strand, een emmertje, en de zon
	k.bol(V(0, -1, 3), V(28, 4.0, 18), P.ZAND, 2).verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 1.6), floori(l.z / 1.6), 6) < 0.14 else 0
	k.groep = 1
	k.staf(V(-6, 2, 0), V(-3, 38, 0), 1.2, 1.1, R.WIT, 2)
	k.groep = 2
	k.stel(V(-3, 29, 0), V(6, 0, -5))
	k.bol(V(0, 0, 0), V(20, 15, 18), R.ROOD, 2).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if posmod(floori(atan2(l.z, l.x) / TAU * 10.0 + 0.3), 2) == 0 else null
	k.doos(V(0, -16, 0), V(50, 20, 50), R.ROOD, 4, 0.1).weg = true
	k.bol(V(0, -1.6, 0), V(18.6, 13.6, 16.6), R.ROOD, 4).weg = true
	k.T = Transform3D.IDENTITY
	k.groep = 3
	k.bus(V(13, 6, 10), 4.0, 3.6, 5.0, P.BLAUW, 2, 0.6)
	k.bus(V(13, 10, 10), 1.6, 4.0, 4.2, P.ZAND, 3, 0.3).weg = true
	k.slang(Klei.bocht([V(8.4, 9.6, 10), V(13, 15, 9), V(17.6, 9.6, 10)], 3), 0.8, R.GOUD, 2)
	k.groep = 4
	k.bol(V(-13, 5.4, 12), V(5.0, 4.9, 5.0), R.GOUD, 1).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 2] if posmod(floori(atan2(l.z, l.x) / TAU * 6.0), 2) == 0 else null
	# de zon
	k.groep = 5
	for i in 8:
		var h := TAU * i / 8.0
		k.staf(V(22 + cos(h) * 7.0, 50 + sin(h) * 7.0, -4), V(22 + cos(h) * 10.4, 50 + sin(h) * 10.4, -4), 1.4, 0.8, R.ORANJE, 1)
	k.bol(V(22, 50, -4), V(6.4, 6.4, 4.0), R.GOUD, 2)
	for w: Klei.Vorm in k.vormen.slice(-9): w.los = true
	return k.plaat()

static func lezen() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	# een konijn dat zit te lezen
	var m := _wie(k, R.WIT, 2, "lang", P.MINT, 3, R.WIT)
	k.groep = 6
	for s: float in [-1.0, 1.0]:
		k.stel(V(0, 11, 14), V(-34, s * 16.0, 0))
		k.plank([[s * 0.4, -6], [s * 0.4, 6.4], [s * 12, 6.4], [s * 12, -6]], 1.3, R.WIT, 1, 0.4).verf = func(l: Vector3) -> Variant: return [P.STEEN, 2] if fposmod(l.y, 3.0) < 1.0 and absf(l.x) > 2.4 and absf(l.x) < 10.4 and l.z > 0.6 and absf(l.y) < 5.0 else null
		k.groep = 5
		k.plank([[0, -7], [0, 7.4], [s * 13, 7.4], [s * 13, -7]], 0.8, R.ROOD, 2, 0.4, V(0, 0, -1.6))
		k.groep = 6
	k.T = Transform3D.IDENTITY
	for s: float in [-1.0, 1.0]:
		k.groep = 7 if s < 0 else 8
		_arm(k, [V(s * 9, 20, 2), V(s * 15, 14, 7), V(s * 12, 11, 14)], P.MINT, 3, R.WIT, 2)
	_gezicht(k, m, P.ROZE[4])
	return k.plaat()

static func eten() -> Object:
	var k := Klei.new()
	# een bord met aardappels, erwten en een visje, met een vork en een mes
	k.bus(V(0, 1.4, 0), 1.3, 21, 22, R.WIT, 2, 0.9).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 2] if absf(Vector2(l.x, l.z).length() - 19.4) < 0.8 else null
	k.groep = 1
	for q: Array in [[-9, -6, 4.4], [-3, -9, 4.0], [-11, 0, 3.6]]: k.bol(V(q[0], 5, q[1]), V(q[2], q[2] * 0.8, q[2] * 0.86), R.GOUD, 1)
	k.groep = 2
	for i in 12: k.bol(V(8.0 + 4.4 * cos(i * 2.4) * (0.4 + 0.05 * i), 4.0 + 0.9 * (i % 2), -4.0 + 4.0 * sin(i * 2.4) * (0.4 + 0.05 * i)), V(1.9, 1.8, 1.9), R.GROEN, 2)
	k.groep = 3
	k.bol(V(1, 5, 8), V(9.4, 3.0, 4.4), R.ORANJE, 2).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x, 3.4) < 1.0 and l.x < 4.0 else 0
	k.plank([[-8, 0], [-14, 4.4], [-13, 0], [-14, -4.4]], 1.0, R.ORANJE, 3, 0.5, V(1, 5, 8), V(-80, 0, 0))
	k.pix(V(7.4, 7.0, 9), ["X"], {"X": Klei.OOG})
	# bestek ernaast
	k.groep = 4
	k.slang([V(-27, 1.2, 12), V(-27, 1.2, 1)], [1.5, 1.1], R.METAAL, 2)
	k.plank([[-2.6, 0], [-2.6, 3], [2.6, 3], [2.6, 0]], 0.7, R.METAAL, 2, 0.4, V(-27, 1.2, 0), V(-90, 0, 0))
	for x: float in [-2.1, 0.0, 2.1]: k.staf(V(-27 + x, 1.2, -3), V(-27 + x, 1.2, -9.4), 0.65, 0.5, R.METAAL, 2)
	k.groep = 5
	k.staf(V(27, 1.2, 12), V(27, 1.2, 2), 1.7, 1.5, R.ROOD, 2)
	k.plank([[-1.6, 0], [-1.6, 13], [1.9, 9], [1.9, 0]], 0.6, R.METAAL, 1, 0.4, V(27, 1.2, 2), V(-90, 0, 0))
	return k.plaat()

static func bol() -> Object:
	var k := Klei.new()
	k.stel(V(0, 0, 0), V(0, 0, 3))
	# een bloembol met een rode tulp eruit
	var b := R.BRUIN
	var schil := func(l: Vector3) -> int:
		var h := fposmod(atan2(l.z, l.x) / TAU * 11.0, 1.0)
		return 1 if h < 0.18 else (-1 if h > 0.5 and h < 0.7 else 0)
	k.groep = 1
	k.bol(V(0, 13, 0), V(14, 12, 14), b, 2).verf = schil
	k.slang([V(0, 19, 0), V(0, 27, 0)], [7.6, 2.4], b, 2, 5.0)
	k.vormen[-1].verf = schil
	for q: Array in [[-5, 15], [0, 17], [5, 15], [-9, 12], [9, 12]]: k.lijn(V(q[0] * 0.5, 2.6, 7), V(q[0], 0, q[1]), P.ZAND[4])
	k.groep = 2
	R.blad(k, V(-1, 25, 1), V(-13, 42, 4), 6.0, R.GROEN, 2, V(0, 0.4, 0.9))
	k.groep = 3
	R.blad(k, V(1, 25, 1), V(13, 40, 4), 6.0, R.GROEN, 2, V(0, 0.4, 0.9))
	k.groep = 4
	k.staf(V(0, 26, 0), V(0, 46, 0), 1.5, 1.4, R.GROEN, 3)
	k.groep = 5
	k.bol(V(0, 51, 0), V(6.0, 7.0, 5.8), R.ROOD, 2)
	for s: float in [-1.0, 1.0]: k.bol(V(s * 3.6, 53, 2.4), V(3.2, 6.6, 3.0), R.ROOD, 1, 0.6, V(0, 0, -s * 14.0))
	return k.plaat()
