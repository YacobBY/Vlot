# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 5: vuur vlag vlieg vlok vork wal wiel worm wolk zaag zon zee zeep zwaan ijs ei huis hek hoed hand.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"vuur": vuur, "vlag": vlag, "vlieg": vlieg, "vlok": vlok, "vork": vork, "wal": wal, "wiel": wiel, "worm": worm, "wolk": wolk, "zaag": zaag,
	"zon": zon, "zee": zee, "zeep": zeep, "zwaan": zwaan, "ijs": ijs, "ei": ei, "huis": huis, "hek": hek, "hoed": hoed, "hand": hand}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func vuur() -> Object:
	var k := Klei.new()
	# houtblokken, kriskras
	for q: Array in [[V(-19, 3, 6), V(15, 7, -7)], [V(19, 3, 7), V(-14, 7, -6)], [V(-3, 3, 15), V(3, 9, -9)]]:
		k.groep += 1
		k.staf(q[0], q[1], 3.3, 3.1, P.HOUT, 4)
		var w := (q[0] - q[1] as Vector3).normalized()
		k.bol(q[0] + w * 2.4, V(1.6, 3.0, 3.0), P.HOUT, 1, 0.0, V(0, -rad_to_deg(atan2(w.z, w.x)), 0))
	# de vlam: drie lagen, van buiten naar binnen lichter; licht geeft zelf geen schaduw
	var vlam := [[0, -1], [-11, 2], [-14, 10], [-11, 19], [-8.6, 14], [-6.4, 25], [-1, 39], [1.6, 29], [6, 33], [8.4, 23], [10.6, 26], [14, 12], [11, 2]]
	for i in 3:
		var s: float = [1.0, 0.70, 0.42][i]
		k.groep = 5 + i
		var om: Array = []
		for q in vlam: om.append([q[0] * s * 1.05, q[1] * s * 1.06 + 7.0])
		k.plank(Klei.rondom(om, 4), 1.4, [R.ROOD, R.ORANJE, R.GOUD][i], [1, 1, 1][i], 0.8, V(0, 0, 1.0 + i * 2.6)).vlak = true
	k.pix(V(-15, 37, 0), ["X", "X"], {"X": R.ORANJE[2]}, true)
	k.pix(V(12, 42, 0), ["X"], {"X": R.ORANJE[2]}, true)
	k.pix(V(-7, 47, 0), ["X"], {"X": R.GOUD[2]}, true)
	k.lijnen = false
	return k.plaat()

static func vlag() -> Object:
	var k := Klei.new()
	k.draai(-8)
	k.groep = 1
	k.staf(V(-17, 0, 0), V(-17, 54, 0), 1.7, 1.5, P.HOUT, 2)
	k.bol(V(-17, 56, 0), V(2.8, 2.8, 2.8), R.GOUD, 2)
	k.bus(V(-17, 1.6, 0), 1.8, 5.4, 4.0, P.HOUT, 4, 0.8)
	var om: Array = []
	for i in 13: om.append([-15.6 + i * 2.95, 52.0 + sin(i * 0.72) * 2.3])
	for i in 13: om.append([-15.6 + (12 - i) * 2.95, 27.0 + sin((12 - i) * 0.72 + 0.35) * 2.3])
	k.groep = 2
	k.plank(om, 1.4, R.WIT, 2, 0.6).verf = func(l: Vector3) -> Variant:
		var t := (l.x + 15.6) / 2.95
		var y := l.y - sin(t * 0.72) * 2.3
		var golf := cos(t * 0.72)
		var d := 1 if golf < -0.35 else (-1 if golf > 0.62 else 0)
		if y > 43.6: return [R.ROOD, 2 + d]
		if y > 35.4: return [R.WIT, 2 + d]
		return [P.BLAUW, 3 + d]
	return k.plaat()

static func vlieg() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-30)
	var b := P.GROT
	for q: Array in [[6, 13], [0, 2], [-6, -11]]: for s: float in [1.0, -1.0]:
		k.groep = 12 if s > 0 else 1
		k.slang([V(q[0], 9, s * 5), V((q[0] + q[1]) * 0.5, 12, s * 13), V(q[1], 0.7, s * 17)], [1.3, 1.1, 0.9], b, 5, 0.3)
	k.groep = 2
	k.bol(V(-9, 12, 0), V(13, 10, 10.6), b, 3).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x, 5.0) < 1.5 else 0
	k.groep = 3
	k.bol(V(3, 13.4, 0), V(9, 9, 9.4), b, 4)
	for s: float in [-1.0, 1.0]:
		k.groep = 4 if s < 0 else 5
		k.bol(V(-11, 23, s * 8.4), V(14.6, 0.9, 6.4), P.WATER, 0, 0.0, V(s * 18, s * -22.0, -12)).verf = func(l: Vector3) -> int: return 1 if absf(l.z) < 0.6 or absf(l.z - 2.8) < 0.5 or absf(l.z + 2.8) < 0.5 else 0
	k.T = Transform3D.IDENTITY
	var m := V(13, 14.6, 8)
	k.groep = 6
	k.bol(m, V(8.6, 7.8, 7.4), b, 3)
	for s: float in [-1.0, 1.0]:
		k.groep = 7 if s < 0 else 8
		k.bol(m + V(s * 5.2, 3.0, 3.4), V(5.2, 6.0, 4.8), R.ROOD, 2)
		k.op(m, s * 5.2 + 0.5, 2.4, ["ww.", "ww.", "..w"], {"w": Color("#FFFDF6")})
		k.lijn(m + V(s * 2.0, 8, 0), m + V(s * 5.0, 14, 1), b[5])
	k.lach(m, 0.5, -5.0, b[0], 5)
	return k.plaat()

static func vlok() -> Object:
	var k := Klei.new()
	k.zweeft = 4.0
	k.stel(V(0, 24, 0), V(-20, -6, 0))
	var b := P.WATER
	for i in 6:
		var h := TAU * i / 6.0 + PI / 2.0
		var w := V(cos(h), sin(h), 0)
		var d := V(-sin(h), cos(h), 0)
		k.staf(Vector3.ZERO, w * 22.0, 1.9, 1.7, b, 1)
		for q: Array in [[9.4, 6.4], [15.4, 5.0]]: for s: float in [-1.0, 1.0]: k.staf(w * q[0], w * (q[0] + q[1] * 0.72) + d * s * q[1], 1.5, 1.3, b, 1)
	k.bus(Vector3.ZERO, 1.8, 5.0, 5.0, b, 0, 0.8, V(90, 0, 0))
	return k.plaat()

static func vork() -> Object:
	var k := Klei.new()
	k.stel(V(-15, 5, 2), V(-34, 0, -38))
	var m := R.METAAL
	k.slang([V(0, 0, 0), V(0, 16, 0), V(0, 27, 0)], [3.2, 2.5, 1.9], m, 2, 1.0)
	k.plank(Klei.rondom([[-1.8, 24], [-6.6, 32], [-6.8, 38], [6.8, 38], [6.6, 32], [1.8, 24]], 3), 1.7, m, 2, 1.2)
	for i in 4: k.staf(V(-5.5 + i * 3.66, 37, 0), V(-5.5 + i * 3.66, 52, 0.6), 1.35, 0.9, m, 2)
	for w in k.vormen: w.glans = 1.0
	return k.plaat()

static func wal() -> Object:
	var k := Klei.new()
	k.draai(-22)
	# het water ervoor
	k.doos(V(0, 1.4, 13), V(25, 1.4, 11), P.WATER, 3, 0.8).verf = func(l: Vector3) -> int: return -2 if posmod(floori(l.z / 2.6), 3) == 0 and Ruis.punt(floori(l.x / 7.0), floori(l.z / 2.6), 7) < 0.5 and l.y > 0.5 else 0
	# de kade: steen van voren, gras erop, en een rand van blokken
	k.groep = 1
	var steen := func(l: Vector3) -> Variant:
		var r := floori((l.y + 20.0) / 5.0)
		if fposmod(l.y + 20.0, 5.0) < 0.9 or fposmod(l.x + l.z + (4.5 if r % 2 else 0.0), 9.0) < 0.9: return 2
		return [0, -1, 1][int(Ruis.punt(floori((l.x + l.z + (4.5 if r % 2 else 0.0)) / 9.0), r, 2) * 3.0)]
	k.doos(V(0, 9, -6), V(25, 9, 9), P.ROTS, 2, 0.8).verf = steen
	k.groep = 2
	k.doos(V(0, 18.6, 0), V(25.6, 1.8, 3.6), P.STEEN, 1, 0.8).verf = func(l: Vector3) -> int: return 2 if fposmod(l.x + 3.0, 10.0) < 0.9 else 0
	k.groep = 3
	k.doos(V(0, 18.4, -9.4), V(25.4, 1.8, 6.4), P.GRAS, 2, 0.9).verf = R.blaadjes(4, 2.6)
	# een paal met een touw: hier leg je je boot vast
	k.groep = 4
	k.bus(V(9, 25, -1), 6.0, 3.9, 3.7, P.HOUT, 4, 0.8)
	k.bus(V(9, 31, -1), 1.2, 4.9, 4.9, P.HOUT, 2, 0.8)
	k.groep = 5
	k.ring(V(9, 24, -1), 4.3, 1.2, P.ZAND, 1, V(8, 0, 6))
	k.ring(V(9, 26.2, -1), 4.3, 1.2, P.ZAND, 1, V(-6, 0, 4))
	k.slang(Klei.bocht([V(7, 23.6, 3.2), V(4, 19, 5.6), V(2, 10, 6.4), V(-6, 3.2, 14), V(-16, 3, 18)], 3), 1.2, P.ZAND, 1, 0.3)
	return k.plaat()

static func wiel() -> Object:
	var k := Klei.new()
	k.stel(V(0, 23, 0), V(-6, -30, 0))
	var h := P.HOUT
	k.groep = 1
	k.bus(Vector3.ZERO, 3.0, 23, 23, R.METAAL, 4, 0.9, V(90, 0, 0))
	k.bus(Vector3.ZERO, 3.4, 21.4, 21.4, h, 3, 0.9, V(90, 0, 0))
	k.bus(Vector3.ZERO, 9.0, 16.4, 16.4, h, 4, 0.3, V(90, 0, 0)).weg = true
	k.groep = 2
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		k.staf(Vector3.ZERO, V(cos(a) * 17.6, sin(a) * 17.6, 0), 1.9, 1.7, h, 2)
	k.groep = 3
	k.bus(V(0, 0, 0.6), 4.0, 5.4, 5.4, h, 3, 1.0, V(90, 0, 0))
	k.bus(V(0, 0, 4.4), 0.9, 2.6, 2.6, R.METAAL, 3, 0.5, V(90, 0, 0))
	return k.plaat()

static func worm() -> Object:
	var k := Klei.new()
	var r := P.ROZE
	var l := Klei.bocht([V(-25, 2.6, 6), V(-17, 3.6, 8), V(-9, 12, 4), V(-1, 15, 1), V(6, 7, 3), V(12, 5, 6), V(15, 14, 5), V(15, 24, 5)], 5)
	for i in l.size() - 1:
		var t := float(i) / l.size()
		var d := 2.2 + minf(1.0, t * 3.4) * 3.2
		k.staf(l[i], l[i + 1], d, d, r, 2 if (i % 5) != 0 else 3, 0.5)
	# de ring om zijn lijf
	k.groep = 1
	for i in range(14, 19): k.staf(l[i], l[i + 1], 6.2, 6.2, r, 1)
	k.groep = 2
	var m := V(15.6, 27.4, 6)
	k.bol(m, V(9.0, 8.4, 8.2), r, 2)
	k.kijk(m, -3.6, 1.4, 5)
	k.kijk(m, 4.8, 1.4, 5)
	k.lach(m, 0.6, -4.4, r[5], 6)
	k.blos(m, -6.0, -2.8, R.ROOD[1])
	k.blos(m, 6.4, -2.8, R.ROOD[1])
	return k.plaat()

static func wolk() -> Object:
	var k := Klei.new()
	k.zweeft = 12.0
	for q: Array in [[-15, 9, 1, 9.4], [-5, 15, 0, 12.4], [8, 12.6, 1, 11], [18, 8, 1, 7.6], [0, 8, 5, 9.0], [11, 7, 5, 7.0], [-9, 7, 5, 7.6], [2, 21, -2, 8.4]]:
		k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.92, q[3]), P.SNEEUW, 2, 1.4)
	k.doos(V(0, -18, 0), V(50, 20, 40), P.SNEEUW, 4, 0.1).weg = true
	return k.plaat()

static func zaag() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.stel(V(0, 17, 0), V(-36, 0, 14))
	var om: Array = [[-8, 9.6], [28, 4.4], [29, -2.4]]
	for i in 9:
		om.append([27.4 - i * 3.9, -6.4])
		om.append([25.6 - i * 3.9, -3.0 if i < 8 else -4.0])
	om.append([-9, -6])
	k.plank(om, 1.0, R.METAAL, 2, 0.3).verf = func(l: Vector3) -> int: return -1 if absf(l.y - 1.0 - l.x * 0.14) < 1.1 else (1 if l.y < -3.4 else 0)
	k.groep = 1
	var h := P.HOUT
	k.plank(Klei.rondom([[-7, 11], [-17, 11.6], [-25, 8], [-27, -2], [-23, -10.4], [-13, -11], [-6, -8]], 4), 2.6, h, 3, 1.8)
	k.plank(Klei.rondom([[-12.6, 5.6], [-18.6, 6], [-21.4, 1], [-19, -5], [-12.6, -4.8]], 4), 8.0, h, 4, 0.2).weg = true
	k.groep = 2
	for y: float in [-4.0, 7.0]: k.bus(V(-8.4, y, 2.6), 0.5, 1.4, 1.4, R.GOUD, 1, 0.2, V(90, 0, 0))
	return k.plaat()

static func zon() -> Object:
	var k := Klei.new()
	k.zweeft = 3.0
	k.stel(V(0, 25, 0), V(-22, -8, 0))
	for i in 12:
		var h := TAU * i / 12.0
		var l := 25.0 if i % 2 == 0 else 21.0
		var w := Vector2(cos(h), sin(h))
		var d := Vector2(-w.y, w.x)
		k.groep = 1
		k.plank([w * 12.0 + d * 4.4, w * l, w * 12.0 - d * 4.4], 1.8, R.ORANJE, 1, 0.9)
	k.groep = 2
	k.bol(Vector3.ZERO, V(15.4, 15.4, 9), R.GOUD, 2).glans = 2.0
	return k.plaat()

static func zee() -> Object:
	var k := Klei.new()
	k.draai(-45)
	var w := P.WATER
	# een stukje zee, met een randje strand vooraan
	k.doos(V(0, 6, 0), V(17.6, 6, 17.6), w, 4, 1.0).verf = func(l: Vector3) -> Variant:
		var g := l.z + sin(l.x * 0.42) * 1.5
		if g > 12.6 and l.y > -4.6: return [P.ZAND, 2] if g > 14.2 or l.y < 4.0 else [R.WIT, 1]
		if l.y < 4.0: return 1 if l.y < -2.0 else 0
		var h := fposmod(g, 9.0)
		if h < 1.3 and Ruis.punt(floori(l.x / 5.0), floori(g / 9.0), 3) < 0.7: return [R.WIT, 1]
		return -2 if h < 3.2 else (-1 if h < 6.0 else 0)
	# twee golven die omkrullen, met schuim
	k.groep = 1
	for q: Array in [[-10.0, 7.6, 15.0], [1.4, 5.4, 13.6]]:
		k.groep += 1
		for i in 7:
			var x := lerpf(-q[2], q[2], i / 6.0)
			var t := sin((i + 0.6) / 7.2 * PI)
			k.bol(V(x, 11.4 + q[1] * t * 0.5, q[0]), V(4.4, 1.8 + q[1] * t, 3.8), w, 3, 2.4)
		k.groep += 1
		for i in 9:
			var x := lerpf(-q[2] + 2.6, q[2] - 2.6, i / 8.0)
			var t := sin((i + 0.8) / 9.6 * PI)
			k.bol(V(x, 12.6 + q[1] * t * 1.4, q[0] + 2.6), Vector3.ONE * (1.5 + t * 1.5), R.WIT, 1)
	# een zeester op het zand
	k.groep = 9
	var om: Array = []
	for i in 10:
		var r := 4.4 if i % 2 == 0 else 2.0
		om.append([sin(TAU * i / 10.0) * r, cos(TAU * i / 10.0) * r])
	k.plank(om, 0.8, R.ROOD, 1, 0.5, V(11, 12.8, 14.0), V(-90, 30, 0))
	return k.plaat()

static func zeep() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var r := P.MINT
	k.doos(V(0, 8, 0), V(19, 8, 12), r, 1, 6.0).glans = 1.0
	k.groep = 1
	k.doos(V(0, 15.9, 0), V(12.6, 0.8, 6.6), r, 2, 0.7)
	k.groep = 2
	k.doos(V(0, 16.3, 0), V(10.8, 0.9, 5.0), r, 0, 0.7)
	# schuim en bellen
	k.T = Transform3D.IDENTITY
	k.groep = 3
	for q: Array in [[-15, 4, 13, 4.8], [-9, 3, 17, 3.8], [-20, 3, 8, 3.6], [-3, 2.4, 18, 3.0]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], R.WIT, 1)
	for q: Array in [[-10, 30, 0, 6.4], [5, 36, -2, 4.6], [15, 28, 0, 3.4]]:
		k.groep += 1
		var v := k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], P.WATER, 1)
		v.glans = 2.0
		v.verf = func(l: Vector3) -> Variant: return [P.ROZE, 1] if l.x + l.y * 0.6 < -q[3] * 0.62 else null
	return k.plaat()

static func zwaan() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.bol(V(-1, -2.0, 2), V(27, 2.8, 17), P.WATER, 3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x / 27.0, l.z / 17.0).length() - 0.80) < 0.05 or absf(Vector2(l.x / 27.0, l.z / 17.0).length() - 0.58) < 0.04 else 0
	k.draai(-16)
	var w := R.WIT
	k.groep = 1
	k.bol(V(-3, 9, 0), V(19, 10.4, 11), w, 2)
	k.slang([V(-15, 11, 0), V(-25, 19, 0)], [7.0, 1.6], w, 2, 3.0)
	# de hals in een s
	k.groep = 2
	k.slang(Klei.bocht([V(10, 11, 0), V(17, 18, 0), V(13.6, 28, 0), V(11.6, 36, 0), V(16, 42, 0.5)], 4), [6.4, 6.0, 5.4, 4.9, 4.5, 4.2, 4.0, 3.9, 3.8, 3.7, 3.7, 3.8, 3.9, 4.0, 4.2, 4.4, 4.6], w, 2, 1.0)
	k.bol(V(18.4, 42.6, 0.8), V(6.4, 5.4, 5.4), w, 2, 1.0)
	# snavel: oranje, met een zwarte knobbel
	k.groep = 3
	k.slang([V(22.6, 41.4, 1.4), V(31, 38.4, 2.2)], [2.9, 1.5], R.ORANJE, 2)
	k.groep = 4
	k.bol(V(23.4, 43.4, 1.6), V(2.3, 1.9, 2.2), R.INKT, 3)
	k.oog(V(19.4, 44.0, 6.0), 4)
	# de vleugel, met veren
	k.groep = 5
	k.bol(V(-6, 14.6, 8.4), V(15, 9.0, 4.2), w, 1, 0.0, V(0, 6, -20)).verf = func(l: Vector3) -> int: return 2 if l.x < 4.0 and absf(fposmod(l.y + l.x * 0.30, 5.2) - 1.0) < 0.6 else 0
	return k.plaat()

static func ijs() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.zweeft = 2.0
	k.stel(V(-1, 0, 0), V(-10, 0, -6))
	k.bus(V(0, 13.6, 0), 13.6, 1.2, 10.6, R.ORANJE, 2, 1.0).verf = func(l: Vector3) -> int:
		var h := atan2(l.z, l.x) * 10.0
		return 1 if fposmod(h + l.y * 1.1, 6.0) < 1.2 or fposmod(h - l.y * 1.1, 6.0) < 1.2 else 0
	k.groep = 1
	k.ring(V(0, 27.4, 0), 9.6, 2.0, R.ORANJE, 2)
	var n := 2
	for q: Array in [[V(-5.6, 33, 1), 8.6, P.ROZE, 2], [V(6, 33, 0), 8.6, P.MINT, 2], [V(0.4, 43.4, 0.6), 8.8, P.ZAND, 0]]:
		k.groep = n
		n += 1
		k.bol(q[0], Vector3.ONE * q[1], q[2], q[3]).glans = 1.0
		for i in 7:
			var h := TAU * i / 7.0 + n
			k.bol(q[0] + V(cos(h) * q[1] * 0.78, -q[1] * 0.56, sin(h) * q[1] * 0.78), Vector3.ONE * 2.7, q[2], q[3], 1.0)
	k.groep = n
	k.bol(V(0.6, 53.6, 0.6), V(3.2, 3.2, 3.2), R.ROOD, 2).glans = 2.0
	k.lijn(V(1, 56, 1), V(4, 60.4, 0), R.GROEN[5])
	return k.plaat()

static func ei() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17.4, 0), V(-6, 0, -9))
	var verf_ := func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 1.6), floori(l.y / 1.6) * 31 + floori(l.z / 2.0), 11) < 0.055 else 0
	k.bol(V(0, -2.4, 0), V(15.0, 15.4, 15.0), P.ZAND, 1, 0.0).verf = verf_
	k.bol(V(0, 4.0, 0), V(12.6, 16.6, 12.6), P.ZAND, 1, 7.0).verf = verf_
	k.vormen[0].glans = 1.0
	k.vormen[1].glans = 2.0
	return k.plaat()

static func huis() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-38)
	var muur := P.PLEISTER
	# de puntgevel met de deur kijkt naar links, de lange kant met een raam naar rechts
	k.plank([[-13, 0], [-13, 21], [0, 34], [13, 21], [13, 0]], 15, muur, 1, 0.4, Vector3.ZERO).verf = func(l: Vector3) -> Variant:
		if l.y < 2.6: return [P.STEEN, 3]
		if l.z > 14.0:                                          # voorkant: deur en een rond raampje
			if absf(l.x) < 4.8 and l.y < 15.4: return [P.MINT, 4 if absf(l.x) > 3.8 or l.y > 14.2 else 3]
			var d := Vector2(l.x, l.y - 22.4).length()
			if d < 2.8: return [P.BLAUW, 1]
			if d < 4.2: return [R.WIT, 2]
		elif l.x > 12.0:                                        # zijkant: een raam met een kruis
			if absf(l.z) < 7.4 and l.y > 5.0 and l.y < 15.0:
				if absf(l.z) > 6.2 or l.y < 6.2 or l.y > 13.8 or absf(l.z) < 0.7 or absf(l.y - 10.0) < 0.6: return [R.WIT, 2]
				return [P.BLAUW, 1 if l.z + l.y < 12.0 else 2]
		return null
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.doos(V(s * 7.8, 27.4, 0), V(11.0, 1.5, 17.6), P.DAKPAN, 2, 0.6, V(0, 0, -s * 45.0)).verf = func(l: Vector3) -> int:
			var r := floori((l.x + 20.0) / 3.6)
			return 1 if fposmod(l.x + 20.0, 3.6) < 1.0 or fposmod(l.z + (2.5 if r % 2 else 0.0), 5.0) < 0.8 else 0
	k.groep = 3
	k.doos(V(8, 35, -7), V(3.0, 7.0, 3.0), P.BAKSTEEN, 2, 0.4)
	k.doos(V(8, 42, -7), V(3.8, 1.2, 3.8), P.BAKSTEEN, 1, 0.4)
	k.groep = 4
	k.bol(V(3.4, 7.4, 15.4), V(0.9, 0.9, 0.9), R.GOUD, 1)
	k.groep = 5
	for q: Array in [[9, 47, -7, 2.8], [11, 51.6, -7, 3.6], [14.6, 55.6, -7, 2.8]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], R.WIT, 2, 1.0)
	return k.plaat()

static func hek() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var w := R.WIT
	k.groep = 1
	for y: float in [11.0, 24.0]: k.doos(V(0, y, -1.8), V(27, 2.0, 1.1), w, 3, 0.5)
	for i in 5:
		k.groep = 2 + i
		k.plank([[-3.4, 0], [-3.4, 29], [0, 34], [3.4, 29], [3.4, 0]], 1.4, w, 1, 0.6, V(-22 + i * 11.0, 0, 0.8))
		for y: float in [11.0, 24.0]: k.pix(V(-22 + i * 11.0, y, 2.8), ["X"], {"X": R.METAAL[4]})
	for q: Array in [[-17, 2], [-4, 4], [9, 2], [19, 3]]: k.pix(V(q[0], 2, q[1] + 3), ["g...G", "G.g.g", "GgGgG"], {}, true)
	return k.plaat()

static func hoed() -> Object:
	var k := Klei.new()
	k.stel(V(0, 0, 0), V(0, -20, -3))
	var l := P.LILA
	k.groep = 1
	k.bol(V(0, 4.0, 0), V(25, 3.0, 18), l, 4)
	for s: float in [-1.0, 1.0]: k.staf(V(s * 20.0, 6.4, -6), V(s * 20.0, 6.4, 6), 2.6, 2.6, l, 4, 3.0)
	k.groep = 2
	k.bus(V(0, 15, 0), 11.0, 12.6, 11.0, l, 3, 3.0)
	k.bol(V(0, 25.4, 0), V(10.8, 3.8, 10.8), l, 3, 1.0)
	k.bol(V(0, 30.0, 0), V(5.2, 3.4, 9.0), l, 4).weg = true
	k.groep = 3
	k.bus(V(0, 9.4, 0), 2.9, 13.0, 12.6, R.GOUD, 2, 0.8)
	# een veer achter het lint
	k.groep = 4
	k.stel(V(9, 9, 9.5), V(-6, -10, -24))
	k.plank(Klei.rondom([[-1, 0], [-4, 9], [-3.6, 18], [0.6, 25], [4, 17], [3.6, 8], [1, 0]], 3), 0.9, R.ROOD, 2, 0.6).verf = func(q: Vector3) -> Variant: return [R.WIT, 2] if absf(q.x) < 0.6 else (1 if fposmod(q.y - absf(q.x), 3.0) < 0.9 else 0)
	return k.plaat()

static func hand() -> Object:
	var k := Klei.new()
	var h := R.HUID
	k.stel(V(0, 3, 0), V(-20, -6, 5))
	k.slang([V(0, 2, 0), V(0, 12, 0)], [6.4, 6.6], h, 2)
	k.doos(V(0, 20, 0), V(11.4, 10.4, 4.4), h, 2, 4.2)
	# vier vingers en een duim
	for q: Array in [[-8.6, 28, -12.6, 41, 2.7], [-3.0, 29, -4.0, 46, 2.9], [3.0, 29, 4.2, 45, 2.9], [8.4, 28, 11.6, 39.6, 2.6]]: k.staf(V(q[0], q[1], 0), V(q[2], q[3], 0.6), q[4] + 0.3, q[4], h, 2, 0.6)
	k.slang([V(9, 15, 1), V(16, 20, 2), V(19.4, 27, 2.4)], [4.2, 3.4, 2.9], h, 2, 2.0)
	# de lijnen in zijn hand
	for q: Array in [[V(-7, 23, 5), V(-1, 20.6, 5.4)], [V(-1, 20.6, 5.4), V(6.6, 22.4, 5)], [V(-5, 17.6, 5), V(2, 15, 5.4)], [V(7, 19, 5), V(4.6, 12.4, 5)]]: k.lijn(q[0], q[1], h[3])
	# een mouw
	k.groep = 1
	k.bus(V(0, 1.6, 0), 5.0, 9.6, 9.0, P.BLAUW, 3, 1.6)
	k.bus(V(0, 6.6, 0), 1.7, 9.8, 9.8, P.BLAUW, 1, 1.2)
	return k.plaat()
