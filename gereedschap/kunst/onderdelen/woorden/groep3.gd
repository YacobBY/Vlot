# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 3: been bij rat mug (ook in een mok) mok maan mier mus muts nest neus net noot oor oog aap.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"been": been, "bij": bij, "rat": rat, "mug": mug, "mug in een mok": mug_in_mok, "mok": mok, "maan": maan, "mier": mier, "mus": mus,
	"muts": muts, "nest": nest, "neus": neus, "net": net, "noot": noot, "oor": oor, "oog": oog, "aap": aap}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func been() -> Object:
	var k := Klei.new()
	var h := R.HUID
	k.draai(-10)
	k.maat = 0.96
	# dij, knie, kuit en voet
	k.slang([V(-9, 50, -1), V(3, 32, 3)], [7.4, 5.8], h, 2, 1.0)
	k.bol(V(4.0, 31, 4), V(5.8, 5.8, 5.4), h, 2, 2.0)
	k.slang([V(3.4, 30, 3), V(-1.6, 9, 0)], [5.2, 3.5], h, 2, 2.0)
	k.bol(V(-1.8, 23, -0.6), V(5.0, 8.4, 5.0), h, 2, 3.0, V(0, 0, -10))
	k.bol(V(-3.2, 4.4, 0), V(4.8, 4.4, 4.4), h, 2, 2.0)
	k.slang([V(-1, 5.0, 0), V(12, 3.0, 1)], [3.9, 3.5], h, 2, 2.0)
	for i in 4: k.bol(V(16.0 - i * 0.7, 2.4, -2.4 + i * 2.3), V(2.5, 2.0, 1.5), h, 1)
	k.bol(V(16.4, 2.8, -3.2), V(3.0, 2.6, 2.2), h, 1)
	k.vlek(V(6.4, 32, 8.6), V(2.6, 2.4, 2.6), P.ROZE, 1)
	# de pijp van een korte broek
	k.groep = 1
	k.stel(V(-10, 50, -1), V(0, -10, 32))
	k.bus(V(0, 1.4, 0), 6.4, 9.6, 7.8, P.BLAUW, 3, 4.6).verf = func(l: Vector3) -> int: return 1 if absf(l.x + 1.0 - l.y * 0.2) < 0.6 and l.y > -3.0 else 0
	k.bus(V(0, -5.0, 0), 1.5, 10.0, 9.8, P.BLAUW, 2, 0.9)
	return k.plaat()

static func _vleugel(k: Klei, m: Vector3, lang: float, breed: float, hoek: Vector3, rij: Array = P.WATER) -> void:
	var v := k.bol(m, V(lang, 0.9, breed), rij, 0, 0.0, hoek)
	v.los = true
	v.verf = func(l: Vector3) -> int: return 1 if absf(l.z) < 0.6 or (absf(absf(l.z) - absf(l.x) * 0.3 - 1.0) < 0.5 and l.x > -lang * 0.5) else 0

static func bij() -> Object:
	var k := Klei.new()
	k.zweeft = 12.0
	k.draai(-32)
	k.groep = 1
	_vleugel(k, V(-4, 24, -7), 10.5, 6.0, V(-46, 30, -52))
	k.groep = 2
	var lijf := k.bol(V(-3, 11, 0), V(16, 11.4, 11.4), R.GOUD, 2)
	lijf.verf = func(l: Vector3) -> Variant: return [R.INKT, 3] if posmod(floori((l.x + 15.0) / 4.8), 2) == 0 and l.x < 7.0 else null
	k.staf(V(-17, 10, 0), V(-22, 9, 0), 1.9, 0.5, R.INKT, 3)
	k.groep = 3
	_vleugel(k, V(-4.5, 24.5, 6), 11.5, 6.6, V(40, -16, -62))
	k.groep = 4
	var m := V(11.4, 12.6, 1)
	k.bol(m, V(10, 9.8, 10.4), R.GOUD, 1)
	for s: float in [-1.0, 1.0]:
		var hoog := 3.4 if s > 0 else 0.0
		k.lijn(V(11, 21.4, s * 3.0), V(12, 28.6 + hoog, s * 6.4), R.INKT[4])
		k.groep = 6
		k.bol(V(12.2, 29.4 + hoog, s * 6.8), V(1.8, 1.8, 1.8), R.INKT, 3)
	k.kijk(m, -2.0, 1.4, 5)
	k.kijk(m, 6.0, 1.4, 4)
	k.lach(m, 2.6, -3.6, R.GOUD[5])
	k.op(m, -4.8, -2.8, ["rr", "rr"], {"r": R.ORANJE[2]})
	for x: float in [-7.0, -1.0, 5.0]: k.lijn(V(x, 1.6, 5), V(x + 1.0, -3.4, 6.4), R.INKT[4])
	return k.plaat()

static func rat() -> Object:
	var k := Klei.new()
	k.draai(-20)
	var v := P.ROTS
	# de lange roze staart
	k.groep = 1
	k.slang(Klei.bocht([V(-15, 7, 0), V(-25, 3, 5), V(-20, 2, 14), V(-6, 2, 17), V(0, 2, 15)], 4), 1.5, P.ROZE, 2, 0.4)
	k.groep = 2
	k.bol(V(-7, 11, 0), V(13, 11, 10), v, 3)
	k.bol(V(5, 11, 0), V(11, 9, 8.6), v, 3, 5.0)
	k.vlek(V(2, 3.5, 4), V(13, 5, 9), v, 1)
	for q: Array in [[-10, -5], [-9, 6], [7, -4], [8, 5]]:
		k.groep += 1
		k.bol(V(q[0] + 1.5, 1.8, q[1]), V(4.2, 1.9, 2.4), P.ROZE, 1)
	# de kop: een spitse snuit
	k.groep = 8
	k.bol(V(15, 15, 1), V(8.6, 8.0, 7.6), v, 3)
	k.slang([V(17, 13.6, 1), V(27, 10, 2)], [6.2, 2.5], v, 2, 2.0)
	for s: float in [-1.0, 1.0]:
		k.groep = 7 if s < 0 else 9
		k.bol(V(10.4, 22.4, 1 + s * 6.0), V(1.9, 5.0, 5.0), v, 3, 0.0, V(0, -24, 0))
		k.vlek(V(12.4, 22.4, 1 + s * 6.0), V(1.9, 3.4, 3.4), P.ROZE, 2)
	k.groep = 10
	k.bol(V(28.4, 10.6, 2.2), V(2.1, 1.9, 2.1), P.ROZE, 3)
	k.oog(V(20.5, 17.6, -3.4), 3)
	k.oog(V(19.0, 17.2, 6.6), 4)
	for h: float in [-1.0, 1.0]: k.lijn(V(25, 9.8 + h * 0.6, 4.6), V(20, 9.0 + h * 2.4, 13), v[5])
	return k.plaat()

## De mug zelf: dun, met lange poten en een steeksnuit; `k.T` zegt waar.
static func _mug(k: Klei, poten := true) -> void:
	var b := P.GROT
	k.groep = 21
	_vleugel(k, V(-7, 22, -5), 11.5, 4.2, V(-34, 18, -26))
	k.groep = 22
	k.slang(Klei.bocht([V(3, 15, 0), V(-5, 13, 0), V(-13, 8, 0), V(-19, 1, 0)], 3), [3.4, 3.6, 3.7, 3.7, 3.5, 3.3, 3.0, 2.6, 2.1, 1.4], b, 2, 0.5)
	for i in range(k.vormen.size() - 9, k.vormen.size()): if (i % 2) == 0: k.vormen[i].toon = 0
	k.groep = 23
	k.bol(V(4, 16.6, 0), V(6.0, 6.2, 5.8), b, 3)
	k.groep = 24
	_vleugel(k, V(-8, 22.5, 6), 12.5, 4.8, V(30, -12, -26))
	# de kop met twee grote ogen, en de lange snuit
	k.groep = 25
	k.bol(V(12, 17.5, 0.6), V(6.6, 6.6, 6.8), b, 2)
	k.slang([V(16.6, 15, 1.4), V(29, 5, 4)], [1.6, 0.6], b, 4)
	k.kijk(V(12, 17.5, 0.6), -1.0, 1.6, 5)
	k.kijk(V(12, 17.5, 0.6), 5.4, 1.6, 4)
	for s: float in [-1.0, 1.0]: k.lijn(V(13, 23, s * 2.0), V(18.5, 29, s * 5.0), b[5])
	if not poten: return
	for q: Array in [[6, 12, 20, 4.5], [1, -1, 10, 7], [-3, -12, -20, 8]]:
		for s: float in [1.0, -1.0]:
			var knie := V(q[1] + (1.0 if s > 0 else 3.0), 16.0 if s > 0 else 15.0, s * (q[3] + 4.0))
			k.lijn(V(q[0], 12.6, s * 3.0), knie, b[5], s < 0.0)
			k.lijn(knie, V(q[2] * 0.9 + 1.0, -9.6, s * (q[3] + 6.0)), b[5], s < 0.0)

static func mug() -> Object:
	var k := Klei.new()
	k.stel(V(0, 10, 0), V(0, -24, 0))
	_mug(k)
	return k.plaat()

static func _mok(k: Klei, rij: Array, toon: int) -> void:
	k.groep = 1
	k.ring(V(16.5, 15, 0), 7.6, 2.7, rij, toon, V(90, 0, 0))
	k.groep = 2
	var v := k.bus(V(0, 14, 0), 14.0, 14.4, 15.4, rij, toon, 2.4)
	v.glans = 1.0
	v.verf = func(l: Vector3) -> Variant:
		var h := atan2(l.z, l.x) / TAU * 10.0
		var y := l.y / 9.0 + 0.1
		var i := floori(y)
		var u := Vector2(fposmod(h + 0.5 * posmod(i, 2), 1.0) - 0.5, y - i - 0.5)
		return [R.WIT, 1] if Vector2(u.x * 9.4, u.y * 9.0).length() < 2.5 else null
	k.bus(V(0, 27.4, 0), 1.0, 15.8, 15.8, R.WIT, 1, 0.8)
	k.bus(V(0, 18, 0), 12.0, 12.6, 13.6, rij, 4, 1.0).weg = true

static func mok() -> Object:
	var k := Klei.new()
	k.draai(-20)
	_mok(k, P.MINT, 2)
	return k.plaat()

static func mug_in_mok() -> Object:
	var k := Klei.new()
	k.draai(-20)
	_mok(k, P.MINT, 2)
	# hij zit er tot zijn middel in, en steekt zijn vleugels uit
	k.T = Transform3D.IDENTITY
	var b := P.GROT
	for s: float in [-1.0, 1.0]:
		k.groep = 20
		k.bol(V(s * 13.0 - 1.0, 41, -4), V(12.5, 0.9, 5.0), P.WATER, 0, 0.0, V(58, s * 8.0, s * 30.0)).los = true
		k.vormen[-1].verf = func(l: Vector3) -> int: return 1 if absf(l.z) < 0.6 or absf(absf(l.z) - 2.4) < 0.5 else 0
	k.groep = 21
	k.bol(V(0, 28, 1), V(6.4, 9.0, 6.0), b, 3)
	k.groep = 22
	var m := V(0.6, 39.6, 3)
	k.bol(m, V(8.0, 7.6, 7.4), b, 2)
	k.slang([V(1.6, 36, 9), V(3.6, 24, 21)], [1.6, 0.6], b, 4)
	for s: float in [-1.0, 1.0]: k.lijn(V(0.6 + s * 2.4, 46, 3), V(0.6 + s * 6.4, 52, 4), b[5])
	k.kijk(m, -3.6, 1.4, 5)
	k.kijk(m, 4.8, 1.4, 5)
	k.blos(m, -6.0, -2.6, P.ROZE[3])
	k.blos(m, 6.0, -2.6, P.ROZE[3])
	# zijn voorpootjes over de rand
	for x: float in [-9.0, 10.4]:
		k.lijn(V(x * 0.5, 30, 6), V(x * 0.8, 33.4, 12), b[5])
		k.lijn(V(x * 0.8, 33.4, 12), V(x * 1.05, 24, 15.4), b[5])
	return k.plaat()

static func maan() -> Object:
	var k := Klei.new()
	k.zweeft = 5.0
	k.stel(V(-2, 24, 0), V(-14, -10, -18))
	var om: Array = []
	for i in 21: om.append([cos(deg_to_rad(52 + i * 12.8)) * 21.0, sin(deg_to_rad(52 + i * 12.8)) * 21.0])
	for i in 17: om.append([10.4 + cos(deg_to_rad(282 - i * 12.8)) * 16.4, 1.2 + sin(deg_to_rad(282 - i * 12.8)) * 16.4])
	var v := k.plank(om, 5.0, R.GOUD, 1, 4.4)
	v.verf = func(l: Vector3) -> int:
		for q: Array in [[-13, 7, 2.6], [-14, -4, 3.3], [-7, -14, 2.4], [-7.6, 14, 1.8], [2, -17.4, 1.5]]: if Vector2(l.x - q[0], l.y - q[1]).length() < q[2]: return 1
		return 0
	k.T = Transform3D.IDENTITY
	k.pix(V(12, 32, 0), ["..w..", "..w..", "wwwww", "..w..", "..w.."], {"w": R.GOUD[1]}, true)
	k.pix(V(20, 19, 0), [".w.", "www", ".w."], {"w": R.GOUD[1]}, true)
	return k.plaat()

static func mier() -> Object:
	var k := Klei.new()
	k.draai(-24)
	var b := P.BAKSTEEN
	for q: Array in [[7, 14, 17], [2, 3, 3], [-2, -8, -13]]:
		for s: float in [1.0, -1.0]:
			k.groep = 10 if s > 0 else 1
			var knie := V(q[1], 14.0, s * 10.0)
			k.slang([V(q[0], 9.6, s * 3.4), knie, V(q[2], 0.8, s * 14.0)], [1.3, 1.2, 1.0], b, 4, 0.3)
	k.groep = 2
	k.bol(V(-15, 13.4, 0), V(12.6, 9.6, 9.8), b, 3).glans = 1.0
	k.vormen[-1].verf = func(l: Vector3) -> int: return 1 if absf(fposmod(l.x, 6.0) - 3.0) < 0.6 else 0
	k.groep = 3
	k.bol(V(1.4, 11, 0), V(6.6, 5.6, 5.4), b, 3)
	k.groep = 4
	var m := V(14, 17, 1)
	k.bol(m, V(10, 9.6, 9.8), b, 2).glans = 1.0
	k.groep = 5
	for s: float in [-1.0, 1.0]:
		var hoog := 3.0 if s > 0 else 0.0
		k.slang([V(13, 25, s * 4.0), V(13, 31 + hoog, s * 6.4), V(16 - s * 2.0, 36 + hoog, s * 9.0)], [0.9, 0.8, 0.8], b, 4)
		k.bol(V(16 - s * 2.0, 36.2 + hoog, s * 9.4), V(1.8, 1.8, 1.8), b, 3)
	k.kijk(m, -1.6, 1.4, 5)
	k.kijk(m, 6.4, 1.4, 4)
	k.lach(m, 3.0, -4.0, b[4].darkened(0.3))
	k.blos(m, -4.6, -3.0, P.ROZE[3])
	return k.plaat()

static func mus() -> Object:
	var k := Klei.new()
	k.draai(-28)
	var bruin := R.BRUIN
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(1, 8, s * 3.6), V(2, 1, s * 4.0), 0.9, 0.9, R.ORANJE, 3)
		for h: float in [-0.5, 0.0, 0.5]: k.staf(V(2, 1, s * 4.0), V(2 + cos(h) * 5.0, 0.6, s * 4.0 + sin(h) * 5.0), 0.8, 0.6, R.ORANJE, 3)
	# staart en lijf
	k.groep = 2
	k.plank([[-26, -3], [-27, 3], [-10, 4], [-10, -4]], 1.6, bruin, 4, 0.8, V(0, 17, 0), V(-90, 0, 12))
	k.groep = 3
	var lijf := k.bol(V(-2, 15.4, 0), V(14, 11.6, 11.2), P.PLEISTER, 1, 0.0, V(0, 0, 14))
	lijf.verf = func(l: Vector3) -> Variant: return [bruin, 2] if l.y > 2.6 else null
	k.groep = 4
	k.bol(V(-5, 17, 10.4), V(10.5, 6.6, 2.4), bruin, 2, 0.0, V(0, 4, 18)).verf = func(l: Vector3) -> Variant:
		if l.x < -2.0: return 2 if fposmod(l.y, 2.8) < 1.3 else 1
		return [R.WIT, 2] if absf(l.x - 1.0) < 1.0 else (1 if Ruis.punt(floori(l.x), floori(l.y), 3) < 0.3 else 0)
	k.groep = 5
	var kop := k.bol(V(9, 27.4, 0.6), V(10, 9.4, 9.6), P.PLEISTER, 1)
	kop.verf = func(l: Vector3) -> Variant:
		if l.y > 3.6 - l.x * 0.06: return [P.STEEN, 3]
		if l.y > 0.6 and l.x < 6.0: return [bruin, 3]
		if l.x > 5.0 and l.y < -1.6 and absf(l.z) < 4.8: return [R.INKT, 2]
		return null
	k.groep = 6
	k.bus(V(20.4, 26.6, 1.2), 3.4, 3.3, 0.5, R.INKT, 2, 0.3, V(0, 0, -96))
	k.oog(V(15.8, 29.2, -4.4), 3)
	k.oog(V(13.8, 29.0, 7.8), 4)
	k.pix(V(11, 24.8, 9.8), ["rr", "rr"], {"r": P.ROZE[1]})
	return k.plaat()

static func muts() -> Object:
	var k := Klei.new()
	k.draai(-10)
	var b := P.BLAUW
	k.groep = 1
	var v := k.bol(V(0, 9, 0), V(17, 24, 16), b, 3)
	v.verf = func(l: Vector3) -> Variant:
		var h := 1 if fposmod(atan2(l.z, l.x) / TAU * 26.0, 1.0) < 0.3 else 0
		if l.y > 6.6 and l.y < 10.4: return [R.GOUD, 2 + h]
		if l.y > 12.6 and l.y < 15.0: return [R.WIT, 2 + h]
		return h
	k.doos(V(0, -10, 0), V(40, 16, 40), b, 3, 0.1).weg = true
	k.groep = 2
	k.bus(V(0, 6, 0), 5.6, 18.6, 17.8, R.GOUD, 2, 2.6).verf = func(l: Vector3) -> int: return 1 if fposmod(atan2(l.z, l.x) / TAU * 26.0, 1.0) < 0.4 else 0
	k.groep = 3
	k.bol(V(0, 36.6, 0), V(7.2, 6.8, 7.2), R.WIT, 2).verf = R.blaadjes(3, 2.0)
	return k.plaat()

static func nest() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	var t := P.HOUT
	var v := k.bol(V(0, 12, 0), V(24, 13, 20), t, 3)
	var rommel := func(l: Vector3) -> int:
		var h := atan2(l.z, l.x) * 9.0
		var s := sin(h * 1.1 + l.y * 1.6) + sin(h * 0.7 - l.y * 2.1 + 1.0)
		return 2 if s < -1.1 else (1 if s < -0.2 else (-1 if s > 1.2 else 0))
	v.verf = rommel
	k.doos(V(0, 30, 0), V(40, 14, 40), t, 3, 0.1).weg = true
	k.ring(V(0, 14.6, 0), 19.5, 3.9, t, 2).verf = rommel
	k.bol(V(0, 17, 0), V(17, 11, 14), t, 4).weg = true
	k.vormen[-1].verf = rommel
	# wat takjes die uitsteken
	for q: Array in [[V(-18, 15, 8), V(-28, 20, 9)], [V(17, 15, 9), V(27, 18, 12)], [V(8, 15, -16), V(16, 23, -17)], [V(-10, 15, -15), V(-15, 23, -16)], [V(2, 12, 19), V(10, 9, 23)]]: k.staf(q[0], q[1], 1.2, 0.8, t, 3)
	var spikkel := func(l: Vector3) -> Variant: return [P.WATER, 5] if Ruis.punt(floori(l.x / 1.4), floori(l.y / 1.4) * 5 + floori(l.z / 2.0), 8) < 0.13 else null
	for q: Array in [[V(-7.6, 16, 0.5), 20.0, 1], [V(7.8, 16, -0.5), -24.0, 2], [V(0.5, 15.6, 7.4), 8.0, 3]]:
		k.groep = q[2]
		k.bol(q[0], V(5.8, 7.6, 5.8), P.WATER, 1, 0.0, V(-14, 0, q[1])).verf = spikkel
	return k.plaat()

static func neus() -> Object:
	var k := Klei.new()
	var h := R.HUID
	# een gezichtje dat scheel naar zijn eigen reuzeneus kijkt
	k.groep = 1
	k.bol(V(0, 21, -4), V(19, 21, 14), h, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		k.bol(V(s * 18.0, 21, -5), V(3.6, 5.4, 3.0), h, 2)
		k.groep = 3
		k.bol(V(s * 6.6, 34.0, 4.6), V(5.0, 5.8, 3.4), R.WIT, 1)
		k.op(V(s * 6.6, 34.0, 4.6), -s * 1.8 + 0.5, -1.4, [".XX.", "XXoX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
	# de neus: groot, rond en een beetje rood
	var r := [Color("#FFD9CE"), Color("#F9BBAF"), Color("#EE9A90"), Color("#D67C78"), Color("#B46068"), Color("#8E4C58")]
	k.groep = 4
	k.slang([V(0, 31, 8), V(0, 23, 15.4)], [3.2, 8.6], r, 2, 2.0)
	for s: float in [-1.0, 1.0]: k.bol(V(s * 8.4, 20.6, 12), V(5.4, 4.9, 5.2), r, 2, 2.0)
	var m := V(0, 21.5, 15.4)
	for s: float in [-1.0, 1.0]: k.op(m, s * 4.2 + 0.5, -4.4, [".XX.", "XXXX"], {"X": r[5]})
	k.op(m, 3.4, 5.0, [".ww", "www", "ww."], {"w": Color("#FFF8EE")})
	k.op(V(0, 7.6, 8), 0.5, 0.0, ["X......X", ".X....X.", "..XXXX.."], {"X": h[5]})
	# drie haartjes
	for q: Array in [[-3, 5], [0, 7], [3.4, 5]]: k.lijn(V(q[0] * 0.5, 41, -4), V(q[0] * 1.6, 41 + q[1], -4), R.BRUIN[4])
	return k.plaat()

static func net() -> Object:
	var k := Klei.new()
	# een schepnet: een hoepel aan een steel, en daaronder een zak van touw waar je doorheen kijkt
	var maas := func(_l: Vector3, q: Vector2i) -> Variant:
		return null if posmod(q.x + q.y, 5) == 0 or posmod(q.x - q.y, 5) == 0 else false
	k.maat = 0.87
	k.stel(V(-7, 33, 0), V(14, 0, -8))
	k.groep = 1
	k.bol(V(0, 0, 0), V(15.0, 32, 13.0), R.WIT, 3).verf = maas
	k.doos(V(0, 30, 0), V(40, 30, 40), R.WIT, 1, 0.1).weg = true
	k.bol(V(0, 1, 0), V(14.0, 30.6, 12.0), R.WIT, 4).weg = true
	k.vormen[-1].verf = maas
	k.groep = 2
	var hoep: Array = []
	for i in 25: hoep.append(V(cos(TAU * i / 24.0) * 16.0, 0, sin(TAU * i / 24.0) * 14.0))
	k.slang(hoep, 1.9, R.ROOD, 2)
	k.groep = 3
	k.staf(V(18, 0.6, 0), V(36, 8, -2), 1.9, 2.2, P.HOUT, 3)
	k.staf(V(15, -0.3, 0), V(20, 1.4, 0), 2.5, 2.5, R.METAAL, 3)
	return k.plaat()

static func noot() -> Object:
	var k := Klei.new()
	var d := P.HOUT
	k.stel(V(-5, 15.6, 0), V(0, 0, 14))
	var bobbel := func(l: Vector3) -> int:
		if absf(l.x) < 1.0: return 2
		var s := sin(l.y * 0.62 + sin(l.x * 0.75 + l.z * 0.3) * 2.0) + 0.7 * sin(l.x * 1.1 - l.y * 0.35)
		return 1 if s < -0.55 else (-1 if s > 1.2 else 0)
	k.bol(V(0, 0, 0), V(15.6, 16.4, 14.4), d, 2).verf = bobbel
	k.bol(V(0, 0, 0), V(2.0, 17.6, 15.6), d, 2, 1.0).verf = bobbel
	k.bol(V(0, 16.4, 0), V(3.2, 3.0, 3.0), d, 3, 2.0)
	# een hazelnoot ernaast
	k.T = Transform3D.IDENTITY
	k.groep = 1
	k.stel(V(15, 7.4, 11), V(0, 0, -24))
	k.bol(V(0, 0, 0), V(8.0, 8.4, 8.0), R.ORANJE, 4).verf = func(l: Vector3) -> Variant: return [P.ZAND, 3 if Ruis.punt(floori(l.x), floori(l.z), 2) < 0.3 else 2] if l.y < -3.0 else (1 if fposmod(atan2(l.z, l.x) * 3.0, 1.0) < 0.2 else 0)
	k.vormen[-1].glans = 1.0
	k.bus(V(0, 8.2, 0), 1.6, 2.2, 0.3, R.ORANJE, 5, 0.2)
	return k.plaat()

static func oor() -> Object:
	var k := Klei.new()
	var h := R.HUID
	k.stel(V(-1, 23, 0), V(-14, -14, 4))
	var om := Klei.rondom([[-8, 2], [-7, 14], [0, 21.5], [9, 20], [14, 11], [13, 0], [8, -9], [4, -18], [-2, -21.5], [-8, -17], [-8.6, -7]], 4)
	k.plank(om, 3.4, h, 2, 2.4)
	# de rand, die naar binnen omkrult
	var boog := Klei.bocht([V(-5, 1, 4), V(-6, 12, 4.4), V(0.4, 18.6, 4.8), V(8, 17, 4.8), V(11.4, 10, 4.6), V(10.4, 0.6, 4.2), V(6, -8, 3.6)], 4)
	k.slang(boog, 3.0, h, 1, 0.6)
	k.slang(Klei.bocht([V(2, 11, 3.6), V(6, 6, 4.2), V(4.6, -2, 4.0), V(-0.6, -7.4, 3.8), V(-5, -6.6, 4)], 4), 2.2, h, 1, 0.8)
	k.bol(V(-1.8, -14.6, 2.6), V(5.8, 5.8, 3.0), h, 1, 2.0)
	k.groep = 1
	k.bol(V(-0.6, 2.4, 2.5), V(4.4, 6.0, 1.9), h, 5, 0.0, V(0, 0, -12))
	k.groep = 0
	k.bol(V(-5.6, -0.6, 4.2), V(2.6, 3.4, 2.4), h, 2, 1.0)
	return k.plaat()

static func oog() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-26, -6, 0))
	k.groep = 1
	k.bol(Vector3.ZERO, V(20, 15.6, 15), R.WIT, 1).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x - 0.6, l.y).length()
		if l.z < 0.0: return null
		if d < 4.6: return [R.INKT, 5]
		if d < 10.0: return [P.BLAUW, 5 if d > 9.0 else (2 if fposmod(atan2(l.y, l.x - 0.6) * 3.2, 1.0) < 0.3 else 3)]
		return null
	# de oogleden
	for s: float in [1.0, -1.0]:
		k.groep = 2 if s > 0 else 3
		k.bol(Vector3.ZERO, V(22.6, 18.0, 16.6), R.HUID, 2)
		k.bol(V(0, -2.4 if s > 0 else 11.0, 12), V(25, 13.6 if s > 0 else 20.0, 30), R.HUID, 3).weg = true
		k.doos(V(0, -s * 21.0, 0), V(40, 20, 40), R.HUID, 3, 0.1).weg = true
	# de rand van het bovenste lid, en vijf dunne wimpers
	var rand := func(x: float) -> Vector3: return V(x, -2.4 + 13.6 * sqrt(1.0 - pow(x / 25.0, 2)), 17.4 * sqrt(maxf(0.0, 1.0 - pow(x / 23.4, 2) - 0.2)))
	for i in 24: k.lijn(rand.call(lerpf(-20.0, 20.0, i / 24.0)), rand.call(lerpf(-20.0, 20.0, (i + 1) / 24.0)), R.INKT[3])
	for x: float in [-17.0, -10.0, -2.6, 5.0, 12.4, 18.4]:
		var w: Vector3 = rand.call(x)
		k.lijn(w, w + V(x * 0.34 + 0.4, 9.0, 5.0), R.INKT[3])
		k.lijn(w + V(1.0, 0, 0), w + V(x * 0.2 + 1.0, 4.6, 2.6), R.INKT[3])
	k.op(V(0, 0, 0), 4.0, 4.4, ["www", "www", "ww."], {"w": Color.WHITE})
	return k.plaat()

static func aap() -> Object:
	var k := Klei.new()
	var b := R.BRUIN
	var l := P.PLEISTER
	# de staart, met een krul
	k.groep = 1
	k.slang(Klei.bocht([V(-6, 5, -8), V(-17, 6, -9), V(-23, 15, -9), V(-20, 24, -9), V(-14, 22, -9), V(-16, 17, -9)], 4), 2.1, b, 3, 0.3)
	# benen, lijf
	for s: float in [-1.0, 1.0]:
		k.groep = 2 if s < 0 else 3
		k.slang([V(s * 6, 7, 1), V(s * 13, 8, 8), V(s * 9, 2.4, 13)], [5.0, 4.4, 3.2], b, 3, 1.0)
		k.bol(V(s * 9.6, 2.6, 15.6), V(4.2, 2.6, 4.8), l, 2)
	k.groep = 4
	k.bol(V(0, 14, 0), V(11, 12.4, 9.6), b, 3)
	k.vlek(V(0, 12.6, 8), V(7.0, 9.0, 6), l, 1)
	# armen: een op zijn been, een met een banaan
	k.groep = 5
	k.slang([V(-9, 20, 2), V(-15.6, 13, 6), V(-11, 8, 12)], [3.5, 3.0, 2.7], b, 3, 0.8)
	k.bol(V(-10.4, 7.6, 13), V(3.0, 2.8, 2.8), l, 2)
	k.groep = 6
	k.slang([V(9, 20, 2), V(17, 17, 6), V(17.4, 25, 9)], [3.5, 3.0, 2.7], b, 3, 0.8)
	k.groep = 8
	k.slang(Klei.bocht([V(13.6, 23, 12), V(18.4, 27, 12.6), V(21, 34, 12), V(20, 41, 11)], 3), [1.2, 2.2, 2.8, 3.0, 3.1, 3.1, 2.9, 2.4, 1.6, 1.0], R.GOUD, 2, 0.5)
	k.groep = 7
	k.bol(V(17.6, 26, 11), V(3.2, 3.0, 3.0), l, 2)
	# de kop
	for s: float in [-1.0, 1.0]:
		k.groep = 9
		k.bol(V(s * 13.4, 34, 1), V(5.2, 5.6, 2.6), b, 3)
		k.vlek(V(s * 13.6, 34, 3.6), V(3.2, 3.6, 2.2), P.ROZE, 1)
	k.groep = 10
	k.bol(V(0, 34.6, 2), V(12.6, 11.8, 11), b, 3)
	for s: float in [-1.0, 1.0]: k.vlek(V(s * 4.4, 36.4, 11.4), V(5.6, 5.8, 5.4), l, 1)
	k.bol(V(0, 29.4, 9.4), V(8.6, 5.8, 5.6), l, 1, 1.0)
	for s: float in [-1.0, 1.0]: k.oog(V(s * 4.8, 36.6, 13), 4 if s < 0 else 4)
	k.pix(V(0, 32.4, 15), ["XX"], {"X": b[5]})
	k.pix(V(0, 28.2, 15.4), ["X.....X", ".X...X.", "..XXX.."], {"X": b[5]})
	return k.plaat()
