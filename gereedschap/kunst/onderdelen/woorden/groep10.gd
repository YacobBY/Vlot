# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 10, leeswoorden van groep 3: auto fiets toren molen wieg tor spin rups lam paard hemd trui laars duim mond hoorn trom duif fluit sla muur plant kar kaars.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"auto": auto, "fiets": fiets, "toren": toren, "molen": molen, "wieg": wieg, "tor": tor, "spin": spin, "rups": rups, "lam": lam, "paard": paard,
	"hemd": hemd, "trui": trui, "laars": laars, "duim": duim, "mond": mond, "hoorn": hoorn, "trom": trom, "duif": duif, "fluit": fluit, "sla": sla, "muur": muur, "plant": plant, "kar": kar, "kaars": kaars}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func auto() -> Object:
	var k := Klei.new()
	k.draai(-34)
	var g := R.GOUD
	# een klein rond autootje
	k.bol(V(0, 12, 0), V(23.4, 9.4, 11.6), g, 2).glans = 1.0
	k.doos(V(0, 8.4, 0), V(21, 4.6, 10.8), g, 2, 3.4).vloei = 3.0
	k.groep = 1
	k.bol(V(-2.4, 19, 0), V(14, 11.4, 9.8), g, 1).verf = func(l: Vector3) -> Variant:
		if l.y > 7.6 or l.y < 0.6: return null
		if absf(l.z) > 6.4 - l.y * 0.1 and absf(l.x) < 10.0 - l.y * 0.5 and absf(l.x + 0.6) > 1.0: return [P.WATER, 1 if fposmod(l.x + l.y, 7.0) > 2.0 else 0]
		if absf(l.z) < 6.0 and absf(l.x) > 9.4 - l.y * 0.6: return [P.WATER, 1 if fposmod(l.z + l.y, 7.0) > 2.0 else 0]
		return null
	k.groep = 2
	for z: float in [-6.4, 6.4]: k.bol(V(21, 12.4, z), V(2.2, 2.8, 2.8), R.WIT, 0)
	k.doos(V(22, 6.4, 0), V(1.8, 1.6, 9.0), R.METAAL, 2, 1.0)
	var n := 3
	for x: float in [-13.0, 13.0]:
		k.groep = n
		n += 1
		k.bus(V(x, 5.6, 9.4), 2.2, 5.6, 5.6, R.INKT, 3, 1.0, V(90, 0, 0))
		k.bus(V(x, 5.6, 11.4), 0.6, 2.8, 2.8, R.METAAL, 1, 0.4, V(90, 0, 0))
		k.groep = n
		n += 1
		k.bus(V(x, 5.6, -9.4), 2.2, 5.6, 5.6, R.INKT, 3, 1.0, V(90, 0, 0))
	return k.plaat()

static func fiets() -> Object:
	var k := Klei.new()
	k.draai(-18)
	var r := R.ROOD
	for x: float in [-16.0, 16.0]:
		k.groep = 1 if x < 0 else 2
		k.ring(V(x, 12, 0), 10.6, 1.4, R.INKT, 3, V(90, 0, 0))
		for i in 4: k.staf(V(x + cos(PI * i / 4.0) * 10, 12 + sin(PI * i / 4.0) * 10, 0), V(x - cos(PI * i / 4.0) * 10, 12 - sin(PI * i / 4.0) * 10, 0), 0.4, 0.4, R.METAAL, 2)
		k.bus(V(x, 12, 0), 1.6, 2.0, 2.0, R.METAAL, 3, 0.5, V(90, 0, 0))
	# het frame
	k.groep = 3
	for q: Array in [[V(-16, 12, 1), V(-1, 11, 1)], [V(-16, 12, 1), V(-6, 27, 1)], [V(-6, 27, 1), V(-1, 11, 1)], [V(-6, 26, 1), V(10, 27.4, 1)], [V(-1, 11, 1), V(10, 27, 1)], [V(16, 12, 1), V(9.6, 33, 1)]]: k.staf(q[0], q[1], 1.5, 1.5, r, 2)
	k.groep = 4
	k.staf(V(-6, 27, 1), V(-7, 32, 1), 1.1, 1.1, R.METAAL, 3)
	k.slang([V(-11.4, 33.4, 1), V(-3, 33, 1)], [2.9, 1.7], P.HOUT, 5)
	# stuur, met een bel
	k.groep = 5
	k.slang([V(9.6, 33, 1), V(9.0, 37, 1)], 1.2, R.METAAL, 3)
	k.slang([V(6.0, 38, -5), V(9.6, 38, -2), V(9.6, 38, 4), V(6.0, 38, 7)], 1.2, R.METAAL, 2)
	k.staf(V(6.4, 38, 6.8), V(3.0, 37.6, 7.4), 1.7, 1.7, P.HOUT, 5)
	k.groep = 6
	k.bus(V(-1, 11, 2.6), 0.9, 3.6, 3.6, R.METAAL, 3, 0.4, V(90, 0, 0))
	k.staf(V(-1, 11, 3.6), V(2.6, 6.4, 4), 1.0, 1.0, R.METAAL, 2)
	k.staf(V(0.4, 5.8, 4.6), V(5.4, 5.8, 4.6), 1.3, 1.3, R.INKT, 3)
	# een mandje voorop
	k.groep = 7
	k.doos(V(16, 32, 1), V(4.8, 3.8, 5.2), P.HOUT, 2, 0.8).verf = func(l: Vector3) -> int: return 1 if posmod(floori((l.x + l.z + 20.0) / 2.0) + floori((l.y + 20.0) / 2.0), 2) == 0 else 0
	return k.plaat()

static func toren() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	var steen := func(l: Vector3) -> Variant:
		var r := floori((l.y + 40.0) / 4.6)
		var h := fposmod(atan2(l.z, l.x) / TAU * 11.0 + 0.5 * posmod(r, 2), 1.0)
		if fposmod(l.y + 40.0, 4.6) < 0.8 or h < 0.09: return 1
		return [0, 0, -1, 1][int(Ruis.punt(floori(atan2(l.z, l.x) / TAU * 11.0 + 0.5 * posmod(r, 2)), r, 4) * 4.0)]
	k.bus(V(0, 20, 0), 20.0, 13.6, 11.6, P.ROTS, 1, 0.6).verf = steen
	k.groep = 1
	k.bus(V(0, 41, 0), 3.0, 12.6, 14.4, P.ROTS, 1, 0.6).verf = steen
	for i in 8:
		var h := TAU * (i + 0.25) / 8.0
		k.groep = 2 if sin(h) < 0.0 else 3
		k.doos(V(cos(h) * 12.4, 46, sin(h) * 12.4), V(3.0, 3.0, 2.2), P.ROTS, 1, 0.5, V(0, 90.0 - rad_to_deg(h), 0))
	k.bus(V(0, 45.6, 0), 3.4, 10.4, 10.4, P.ROTS, 4, 0.3).weg = true
	# een deur en twee raampjes
	k.groep = 4
	k.plank(Klei.rondom([[-4.2, 0], [-4.2, 8], [0, 12.4], [4.2, 8], [4.2, 0]], 2), 1.0, P.HOUT, 4, 0.4, V(0, 0.4, 13.2), V(-3, 0, 0)).verf = R.planken(0, 2.6, 1)
	k.groep = 5
	for q: Array in [[3, 27], [-5, 20]]: k.plank([[-1.6, -3], [-1.6, 2], [0, 3.8], [1.6, 2], [1.6, -3]], 0.8, P.GROT, 5, 0.3, V(q[0], q[1], 12.0))
	k.groep = 6
	k.staf(V(0, 42, 0), V(0, 62, 0), 1.0, 0.9, P.HOUT, 4)
	k.plank([[0, 61.6], [11, 58], [0, 54]], 0.7, R.ROOD, 2, 0.3)
	return k.plaat()

static func molen() -> Object:
	var k := Klei.new()
	k.maat = 0.98
	k.draai(-16)
	var b := P.BAKSTEEN
	k.bus(V(0, 18, 0), 18.0, 13.6, 8.0, b, 1, 0.6).verf = func(l: Vector3) -> Variant:
		if l.y > 9.0: return [R.WIT, 2]
		var r := floori((l.y + 40.0) / 3.4)
		return 1 if fposmod(l.y + 40.0, 3.4) < 0.7 or fposmod(atan2(l.z, l.x) * 11.0 + (2.4 if r % 2 else 0.0), 4.8) < 0.7 else 0
	# de kap
	k.groep = 1
	k.bol(V(0, 36, -1), V(9.6, 8.4, 9.6), P.HOUT, 4)
	k.groep = 2
	k.plank(Klei.rondom([[-3.6, 0], [-3.6, 7.4], [0, 10.4], [3.6, 7.4], [3.6, 0]], 2), 1.0, P.MINT, 4, 0.4, V(0, 0.4, 13.0), V(-8, 0, 0))
	k.groep = 3
	k.doos(V(0, 18, 11.0), V(2.6, 2.8, 0.9), P.WATER, 1, 0.3, V(-8, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if absf(l.x) > 1.9 or absf(l.y) > 2.1 else null
	# vier wieken, recht naar je toe
	k.groep = 4
	k.staf(V(0, 37, 6), V(0, 37.6, 12.6), 2.0, 2.4, P.HOUT, 5)
	for i in 4:
		k.groep = 5 + i
		var h := TAU * i / 4.0 + 0.50
		k.T = Transform3D(Basis(Vector3.UP, deg_to_rad(-16)), Vector3.ZERO) * Transform3D(Basis(Vector3.BACK, h), V(0, 37.6, 13))
		k.staf(V(0, 0, 0), V(24, 0, 0), 1.2, 0.9, P.HOUT, 5)
		k.plank([[6, 0.8], [6, 6.0], [24, 6.0], [24, 0.8]], 0.6, R.WIT, 0, 0.2).verf = func(l: Vector3) -> Variant: return [P.HOUT, 3] if absf(l.x - 12.0) < 0.6 or absf(l.x - 18.0) < 0.6 or l.y > 5.2 or l.x > 23.2 or l.x < 6.8 else null
	return k.plaat()

static func wieg() -> Object:
	var k := Klei.new()
	k.draai(-30)
	var h := P.HOUT
	# twee gebogen schommelhouten
	for x: float in [-15.0, 15.0]:
		k.groep += 1
		k.slang(Klei.bocht([V(x, 6.4, -14), V(x, 2, -7), V(x, 1.4, 0), V(x, 2, 7), V(x, 6.4, 14)], 3), 1.7, h, 3, 0.4)
	k.groep = 3
	k.doos(V(0, 13, 0), V(20, 7.4, 11), h, 2, 2.4).verf = R.planken(1, 5.0, 0)
	k.doos(V(0, 18, 0), V(18.4, 7.4, 9.4), h, 4, 2.0).weg = true
	# een kapje aan het hoofdeind
	k.groep = 4
	k.bus(V(-14, 19, 0), 6.4, 11.6, 11.6, h, 2, 0.8, V(0, 0, 90)).verf = func(l: Vector3) -> int: return 1 if fposmod(atan2(l.z, l.x) * 11.6, 5.0) < 0.9 else 0
	k.bus(V(-12, 19, 0), 7.0, 9.6, 9.6, h, 4, 0.4, V(0, 0, 90)).weg = true
	k.doos(V(-14, 9, 0), V(9, 10, 20), h, 4, 0.1).weg = true
	# kussen, deken, en wie er slaapt
	k.groep = 5
	k.bol(V(-11, 19, 0), V(6.0, 3.6, 7.4), R.WIT, 1)
	k.groep = 6
	k.doos(V(6, 18.4, 0), V(13, 3.0, 10.0), P.ROZE, 2, 2.6).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if l.x < -10.0 or Vector2(fposmod(l.x, 6.0) - 3.0, fposmod(l.z, 6.0) - 3.0).length() < 1.3 else null
	k.groep = 7
	var m := V(-8.6, 24, 1)
	k.bol(m, V(5.4, 5.0, 5.2), R.BRUIN, 1)
	for z: float in [-4.4, 4.4]: k.bol(m + V(-2.0, 4.2, z), V(1.6, 2.2, 2.2), R.BRUIN, 1)
	k.op(m, 1.0, 0.6, ["XX.XX"], {"X": R.BRUIN[5]})
	k.op(m, 1.0, -1.8, ["X"], {"X": R.BRUIN[5]})
	return k.plaat()

static func tor() -> Object:
	var k := Klei.new()
	k.draai(-28)
	var g := R.GROEN
	for q: Array in [[9, 17], [0, 1], [-9, -15]]: for s: float in [1.0, -1.0]:
		k.groep = 9 if s > 0 else 1
		k.slang([V(q[0], 6, s * 9), V((q[0] + q[1]) * 0.5, 9.4, s * 15), V(q[1], 0.8, s * 19)], [1.5, 1.4, 1.0], R.INKT, 3, 0.3)
	k.groep = 2
	var v := k.bol(V(-4, 10, 0), V(18, 12, 14), g, 3)
	v.glans = 2.0
	v.verf = func(l: Vector3) -> Variant: return 2 if absf(l.z) < 0.7 else ([R.GOUD, 2] if Vector2(fposmod(l.x + 2.0, 11.0) - 5.5, absf(l.z) - 6.0).length() < 2.2 and l.y > 0.0 else null)
	k.doos(V(0, -10, 0), V(50, 12.4, 50), g, 4, 0.1).weg = true
	k.groep = 3
	var m := V(14, 10, 1)
	k.bol(m, V(8.4, 7.6, 9.4), g, 4)
	k.groep = 4
	for s: float in [-1.0, 1.0]: k.slang([V(18, 14, s * 3.4), V(22, 20, s * 7.0), V(27, 22, s * 8.4)], [0.9, 0.8, 1.1], R.INKT, 3)
	k.kijk(m, -3.4, 1.4, 5)
	k.kijk(m, 5.0, 1.4, 5)
	k.lach(m, 1.4, -4.0, g[1], 5)
	return k.plaat()

static func spin() -> Object:
	var k := Klei.new()
	k.maat = 0.86
	k.zweeft = 9.0
	var b := P.LILA
	# acht poten, vier aan elke kant, als de stralen van een ster
	for s: float in [-1.0, 1.0]: for i in 4:
		k.groep = 1 + i
		var q: Array = [[17, 36, 24, 22], [22, 27, 31, 12], [20, 17, 28, 2], [14, 10, 18, -4]][i]
		k.slang([V(s * 7, 18, 2), V(s * q[0], q[1], 1), V(s * q[2], q[3], 4)], [1.9, 1.5, 1.1], b, 5, 0.3)
	k.groep = 6
	k.bol(V(0, 23, -7), V(13, 12.4, 12), b, 3).verf = func(l: Vector3) -> Variant: return [b, 1] if absf(l.y - 3.0 - absf(l.x) * 0.5) < 1.1 or absf(l.y + 2.4 - absf(l.x) * 0.5) < 1.1 else null
	k.groep = 7
	var m := V(0, 17, 6)
	k.bol(m, V(10, 8.8, 8.8), b, 3)
	k.kijk(m, -3.6, 1.8, 5)
	k.kijk(m, 4.8, 1.8, 5)
	k.op(m, -6.6, 5.4, ["oo", "oo"], {"o": R.INKT[4]})
	k.op(m, 7.4, 5.4, ["oo", "oo"], {"o": R.INKT[4]})
	k.op(m, 0.5, -3.8, ["X....X", ".XXXX.", ".w..w."], {"X": b[5], "w": Color.WHITE})
	k.groep = 8
	k.staf(V(0, 34, -8), V(0, 56, -10), 0.55, 0.5, R.WIT, 2)
	return k.plaat()

static func rups() -> Object:
	var k := Klei.new()
	var g := R.GROEN
	var l := [[-24, 5.4, 4], [-17, 8, 3], [-10, 13, 2], [-2, 14, 2], [5, 9.4, 3], [12, 6.4, 5]]
	for i in l.size():
		k.groep = i
		var q: Array = l[i]
		k.bol(V(q[0], q[1], q[2]), V(6.2, 6.0, 6.2) * (0.86 if i == 0 else 1.0), g if i % 2 == 0 else P.WEI, 2 if i % 2 == 0 else 1)
		if i in [0, 1, 4, 5]: for s: float in [-2.0, 2.0]: k.bol(V(q[0] + s, 1.4, q[2] + 4.6), V(1.5, 1.6, 1.6), R.ORANJE, 3)
	k.groep = 8
	var m := V(19.4, 14.6, 7)
	k.bol(m, V(9.6, 9.2, 8.8), g, 1)
	for s: float in [-1.0, 1.0]:
		k.lijn(m + V(s * 3.0, 8, 0), m + V(s * 5.4, 15, 0), g[5])
		k.groep = 9
		k.bol(m + V(s * 5.6, 16, 0), V(1.9, 1.9, 1.9), R.ROOD, 2)
	k.kijk(m, -3.4, 1.6, 5)
	k.kijk(m, 5.0, 1.6, 5)
	k.lach(m, 0.8, -4.2, g[5], 5)
	k.blos(m, -6.0, -2.8, P.ROZE[2])
	k.blos(m, 7.0, -2.8, P.ROZE[2])
	return k.plaat()

static func lam() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var w := R.WIT
	for q: Array in [[-10, -4], [7, -4]]: k.staf(V(q[0], 10, q[1]), V(q[0], 1.6, q[1]), 2.2, 2.0, P.PLEISTER, 3)
	k.groep = 1
	for q: Array in [[-9, 17, 0, 9.4], [0, 18, 0, 10.0], [7, 17, 0, 8.4], [-6, 14, 7, 6.6], [3, 14, 7.4, 6.6], [-13, 16, 3, 6.0], [-3, 23.4, 3, 6.4], [5, 22, 3, 5.6], [-17, 19, 0, 3.4]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], w, 1, 0.8)
	k.groep = 2
	for q: Array in [[-8, 7], [8, 7]]: k.staf(V(q[0], 9, q[1]), V(q[0], 1.6, q[1]), 2.3, 2.1, P.PLEISTER, 2)
	# de kop, met hangende oortjes en een kuif
	var m := V(14, 26, 5)
	k.groep = 3
	for s: float in [-1.0, 1.0]: k.bol(m + V(-2.0 + s * 1.0, 1.0, s * 10.0), V(2.0, 2.9, 5.0), P.PLEISTER, 2, 0.0, V(s * 24.0, 0, 0))
	k.groep = 4
	k.bol(m, V(8.4, 8.6, 8.0), P.PLEISTER, 1)
	k.bol(m + V(4.6, -3.4, 1.6), V(5.0, 4.2, 4.6), P.PLEISTER, 1, 1.4)
	k.groep = 5
	for q: Array in [[-3, 8, -2.4, 4.4], [-1, 9, 2.4, 4.6], [-5, 6.4, 1, 4.4]]: k.bol(m + V(q[0], q[1], q[2]), Vector3.ONE * q[3], w, 1, 0.8)
	k.kijk(m, -1.6, 0.6, 4)
	k.kijk(m, 5.4, 0.6, 4)
	k.op(m, 3.6, -4.4, ["rrr", ".r."], {"r": P.ROZE[3]})
	k.blos(m, -3.4, -3.8, P.ROZE[1])
	return k.plaat()

static func paard() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-24)
	var b := R.BRUIN
	var m := R.ORANJE
	# staart, achterste benen
	k.groep = 1
	k.slang(Klei.bocht([V(-19, 25, 0), V(-25, 22, 0), V(-27, 12, 1), V(-25, 5, 1)], 3), [2.6, 3.0, 3.4, 3.6, 3.6, 3.4, 3.0, 2.4, 1.6, 0.8], R.INKT, 2, 0.6)
	for q: Array in [[-13, -5], [9, -5]]:
		k.groep += 1
		k.slang([V(q[0], 16, q[1]), V(q[0], 8, q[1]), V(q[0], 2, q[1])], [4.0, 2.7, 2.9], b, 4, 1.0)
		k.vlek(V(q[0], 1, q[1]), V(5, 3.4, 5), R.INKT, 3)
	k.groep = 4
	k.bol(V(-10, 22, 0), V(11.4, 9.6, 9.0), b, 2)
	k.bol(V(6, 22, 0), V(11, 9.4, 8.6), b, 2, 6.0)
	for q: Array in [[-12, 5], [9, 5]]:
		k.groep += 1
		k.slang([V(q[0], 16, q[1]), V(q[0], 8, q[1]), V(q[0], 2, q[1])], [4.2, 2.8, 3.0], b, 2, 1.0)
		k.vlek(V(q[0], 1, q[1]), V(5, 3.4, 5), R.INKT, 2)
	# hals, kop, manen
	k.groep = 7
	k.slang([V(10, 25, 0), V(17, 39, 1)], [7.4, 5.2], b, 2, 2.0)
	var kop := V(19, 42, 2)
	k.bol(kop, V(7.4, 7.0, 6.2), b, 2, 2.0)
	k.slang([V(21, 41, 3), V(28.4, 34.4, 5)], [5.4, 4.6], b, 2, 2.0)
	k.vlek(V(30, 33, 6), V(6.4, 5.4, 7), R.HUID, 1)
	k.groep = 8
	k.slang([V(14, 50, 0), V(9, 46, -1), V(4, 38, -1), V(0, 30, -1)], [3.0, 4.0, 4.2, 2.6], R.INKT, 2, 1.0)
	k.slang([V(18, 50, 2), V(22, 47.6, 4)], [3.0, 1.6], R.INKT, 2, 1.0)
	k.groep = 9
	for z: float in [-3.4, 3.4]: k.staf(V(15.6, 47, z + 1), V(15.0, 54.0, z * 1.5 + 1), 2.3, 0.9, b, 2)
	k.kijk(kop, 2.0, 0.4, 4)
	k.pix(V(29.6, 34, 9.6), ["X"], {"X": R.HUID[5]})
	k.pix(V(27, 31.0, 9.6), ["XXX"], {"X": R.HUID[5]})
	return k.plaat()

static func hemd() -> Object:
	var k := Klei.new()
	k.stel(V(0, 2, 0), V(0, -10, 0))
	var w := R.WIT
	# een hemdje zonder mouwen, met een blauw randje
	k.groep = 1
	k.plank(Klei.rondom([[-12, 2], [-12, 22], [-8.4, 30], [-10, 40], [-5.6, 40.6], [0, 33], [5.6, 40.6], [10, 40], [8.4, 30], [12, 22], [12, 2]], 2), 2.6, w, 4, 2.0, V(0, 0, -4))
	k.groep = 2
	k.plank([[-14, 0], [-14, 20], [-10.6, 25], [-9.4, 31], [-11, 41], [-6.4, 41.6], [-5.0, 34], [-2.6, 30], [0, 29], [2.6, 30], [5.0, 34], [6.4, 41.6], [11, 41], [9.4, 31], [10.6, 25], [14, 20], [14, 0]], 3.8, w, 1, 3.0, V(0, 0, 1)).verf = func(l: Vector3) -> Variant:
		if l.y < 2.6: return [P.BLAUW, 2]
		return 1 if fposmod(l.x + 20.0, 4.0) < 0.9 else 0
	k.groep = 3
	k.slang(Klei.bocht([V(-5.8, 41.4, 2.4), V(-4.6, 33.6, 4.8), V(0, 29.4, 5.4), V(4.6, 33.6, 4.8), V(5.8, 41.4, 2.4)], 3), 1.1, P.BLAUW, 2)
	return k.plaat()

static func trui() -> Object:
	var k := Klei.new()
	k.stel(V(0, 1, 0), V(0, -10, 0))
	var o := R.ORANJE
	var brei := func(l: Vector3) -> Variant:
		if l.y > 17.0 and l.y < 27.0:                                # een band met een zigzag
			var z := absf(fposmod(l.x + 50.0, 7.0) - 3.5)
			if absf(l.y - 19.4 - z * 1.4) < 1.5: return [R.WIT, 1]
			return [P.BLAUW, 3]
		if l.y < 4.0: return 1 if fposmod(l.x + 20.0, 2.6) < 1.1 else 0
		return 1 if fposmod(l.x + fposmod(floorf(l.y / 2.0), 2.0) * 1.5 + 30.0, 3.0) < 0.9 else 0
	k.plank(Klei.rondom([[-13, 0], [-13, 18], [-13, 33], [-7, 38], [7, 38], [13, 33], [13, 18], [13, 0], [0, -0.6]], 3), 6.0, o, 2, 4.4).verf = brei
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.slang([V(s * 11, 33, 0), V(s * 18, 20, 2), V(s * 20, 10, 4)], [5.4, 5.0, 4.6], o, 2, 1.0)
		k.groep += 2
		k.staf(V(s * 20, 10, 4), V(s * 20.8, 6.4, 4.6), 4.7, 4.5, P.BLAUW, 3)
	k.groep = 5
	k.ring(V(0, 38, 0), 6.0, 2.6, P.BLAUW, 3)
	return k.plaat()

static func laars() -> Object:
	var k := Klei.new()
	k.draai(-20)
	var g := R.GOUD
	k.groep = 1
	k.plank(Klei.rondom([[-16, 7], [-14, -7], [0, -7], [14, -8.4], [21, -2], [20, 5], [10, 9], [-4, 7.4], [-12, 9]], 3), 2.6, R.ROOD, 3, 1.0, V(0, 2.6, 0), V(-90, 0, 0))
	k.groep = 2
	k.bus(V(-7, 26, 0), 17.0, 8.6, 10.0, g, 2, 1.0).glans = 1.0
	k.bol(V(-6.4, 11, 0), V(9.6, 8.6, 8.4), g, 2, 3.0)
	k.bol(V(8, 9.4, 0), V(12.4, 7.6, 8.4), g, 2, 5.0)
	k.doos(V(0, -5, 0), V(50, 10, 50), g, 3, 0.1).weg = true
	k.groep = 3
	k.bus(V(-7, 41.6, 0), 2.0, 10.6, 10.8, R.ROOD, 2, 0.9)
	k.bus(V(-7, 43, 0), 4.0, 8.4, 8.6, R.INKT, 3, 0.3).weg = true
	k.groep = 2
	k.bus(V(-7, 42, 0), 6.0, 8.4, 8.6, R.INKT, 3, 0.3).weg = true
	k.vlek(V(18, 8, 0), V(5, 9, 12), R.ROOD, 2)
	return k.plaat()

static func duim() -> Object:
	var k := Klei.new()
	var h := R.HUID
	k.stel(V(-1, 3, 0), V(-14, -18, 0))
	# een vuist met de duim omhoog
	k.doos(V(0, 15, 0), V(10.6, 11.4, 7.6), h, 2, 5.4)
	k.slang([V(-5, 22, 2), V(-6, 31, 3), V(-3.4, 42, 2)], [5.8, 5.0, 4.9], h, 1, 1.6)
	k.vlek(V(-2.6, 45, 6), V(3.2, 3.4, 3.4), P.ROZE, 0)
	for i in 4:
		k.groep = 1 + i
		k.slang([V(-2, 22.6 - i * 5.2, 7.4), V(9.6, 22.6 - i * 5.2, 6.4)], [3.1, 3.4], h, 2)
	k.groep = 6
	k.stel(V(-17, 15, -4), V(0, -18, 84))
	k.bus(V(0, 0, 0), 5.0, 9.6, 9.0, P.MINT, 3, 1.4)
	k.bus(V(0, -5.0, 0), 1.7, 9.8, 9.8, P.MINT, 1, 1.0)
	return k.plaat()

static func mond() -> Object:
	var k := Klei.new()
	var h := R.HUID
	# hetzelfde mannetje als bij neus, lip en tong: hij lacht met zijn mond wijd open
	k.groep = 1
	k.bol(V(0, 23, -4), V(19, 21, 14), h, 1)
	k.plank(Klei.rondom([[-12.4, 22], [0, 23.6], [12.4, 22], [10.6, 13.6], [5, 9.0], [0, 8.0], [-5, 9.0], [-10.6, 13.6]], 3), 9, R.INKT, 4, 0.3, V(0, 0, 11)).weg = true
	k.bol(V(0, 16, -4), V(14.6, 9.4, 8.4), R.INKT, 4)
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		k.bol(V(s * 18.0, 25, -5), V(3.6, 5.4, 3.0), h, 2)
		k.op(V(s * 7.0, 36.6, 7), 0.5, 0.0, ["..XX..", ".X..X.", "X....X"], {"X": Klei.OOG})
		k.blos(V(s * 13.0, 28, 8), 0.5, 0.0, P.ROZE[1])
	k.groep = 3
	k.bol(V(0, 30.0, 9), V(3.0, 2.6, 3.0), h, 2)
	# tanden en een tong
	k.groep = 4
	k.plank(Klei.rondom([[-11.0, 21.6], [0, 23.0], [11.0, 21.6], [9.4, 17.6], [0, 16.6], [-9.4, 17.6]], 3), 1.4, R.WIT, 1, 0.7, V(0, 0, 4.4)).verf = func(l: Vector3) -> int: return 2 if fposmod(l.x + 2.2, 4.4) < 0.8 else 0
	k.groep = 5
	k.bol(V(0, 11.0, 4.0), V(6.8, 3.9, 3.4), P.ROZE, 2)
	for q: Array in [[-3, 5], [0, 7], [3.4, 5]]: k.lijn(V(q[0] * 0.5, 43, -4), V(q[0] * 1.6, 43 + q[1], -4), R.BRUIN[4])
	return k.plaat()

static func hoorn() -> Object:
	var k := Klei.new()
	k.maat = 0.88
	k.stel(V(0, 20, 0), V(-22, -10, -6))
	var g := R.GOUD
	# een posthoorn: een rondje, een wijde beker en een mondstuk
	k.groep = 1
	k.slang([V(-27, 8, -2), V(-10, 9.6, -2), V(6, 10, -2)], [1.7, 1.9, 2.0], g, 2, 0.3)
	k.bus(V(-27.6, 8, -2), 1.9, 1.7, 3.2, R.METAAL, 2, 0.6, V(0, 0, 90))
	k.groep = 2
	k.ring(V(-2, 0, 0), 11.0, 2.3, g, 2, V(90, 0, 0)).glans = 1.0
	k.groep = 3
	k.slang([V(-4, -10.6, 3), V(8, -10, 3), V(16, -6, 3)], [2.4, 3.0, 4.4], g, 2, 0.8)
	k.bus(V(21, -2.6, 3), 6.0, 4.2, 12.4, g, 2, 0.8, V(0, 0, -56))
	k.bus(V(25.4, 0.6, 3), 5.0, 3.0, 11.0, g, 4, 0.4, V(0, 0, -56)).weg = true
	# een kwastje
	k.groep = 4
	k.slang([V(-8, -10, 3), V(-9, -17, 4)], 0.8, R.ROOD, 2)
	k.slang([V(-9, -17, 4), V(-9.4, -22, 4)], [2.0, 2.8], R.ROOD, 2)
	return k.plaat()

static func trom() -> Object:
	var k := Klei.new()
	k.maat = 0.89
	var r := R.ROOD
	k.bus(V(0, 13, 0), 11.0, 18, 18, r, 2, 0.6).verf = func(l: Vector3) -> Variant:
		var h := fposmod(atan2(l.z, l.x) / TAU * 10.0, 1.0)
		var z := absf(h - 0.5) * 2.0
		return [R.GOUD, 1] if absf((l.y + 9.0) / 18.0 - z) < 0.15 else null
	k.groep = 1
	k.bus(V(0, 2.6, 0), 2.4, 19.2, 19.2, R.GOUD, 2, 0.9)
	k.bus(V(0, 24, 0), 2.4, 19.2, 19.2, R.GOUD, 2, 0.9)
	k.groep = 2
	k.bus(V(0, 26.2, 0), 0.9, 17.0, 17.0, R.WIT, 1, 0.5)
	# twee stokken
	for q: Array in [[V(-4, 29.4, 6), V(-24, 44, 8)], [V(6, 29.4, 4), V(25, 46, 2)]]:
		k.groep += 1
		k.staf(q[0], q[1], 1.5, 1.3, P.HOUT, 2)
		k.bol(q[0], V(3.1, 3.0, 3.1), P.HOUT, 1)
	return k.plaat()

static func duif() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var g := P.STEEN
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(2, 8, s * 3.6), V(3, 1, s * 4.0), 1.1, 1.1, P.ROZE, 4)
		for h: float in [-0.5, 0.0, 0.5]: k.staf(V(3, 1, s * 4.0), V(3 + cos(h) * 5.4, 0.6, s * 4.0 + sin(h) * 5.4), 0.9, 0.7, P.ROZE, 4)
	k.groep = 2
	k.plank([[-29, -4.4], [-30, 0], [-29, 4.4], [-10, 5], [-10, -5]], 1.8, g, 4, 0.8, V(0, 16, 0), V(-90, 0, 8)).verf = func(l: Vector3) -> Variant: return [R.INKT, 2] if l.x < -26.0 else null
	k.groep = 3
	k.bol(V(-2, 16, 0), V(16, 11.6, 11.4), g, 2, 0.0, V(0, 0, 16))
	k.groep = 4
	k.bol(V(-7, 17, 10.4), V(13, 7.2, 2.6), g, 1, 0.0, V(0, 4, 14)).verf = func(l: Vector3) -> Variant: return [R.INKT, 1] if (absf(l.x + 2.0) < 1.1 or absf(l.x + 7.0) < 1.1) and l.y < 4.0 else null
	# een glanzende hals, en een klein kopje
	k.groep = 5
	k.slang([V(9, 20, 0), V(12, 30, 0.6)], [8.4, 6.0], g, 3, 2.0)
	k.vlek(V(11.4, 22, 2), V(12, 3.4, 12), P.LILA, 2)
	k.vlek(V(11.4, 26.4, 2), V(12, 2.4, 12), P.MINT, 3)
	var m := V(13.4, 34.6, 1)
	k.bol(m, V(7.6, 7.2, 7.2), g, 3, 1.0)
	k.groep = 6
	k.slang([V(20, 33.6, 2.4), V(25, 31.6, 3)], [2.0, 0.8], R.ORANJE, 2)
	k.bol(V(20.4, 35.0, 2.4), V(1.8, 1.3, 1.8), R.WIT, 1)
	k.op(m, 1.6, 1.2, [".XX.", "XzoX", "XzzX", ".XX."], {"X": R.ORANJE[2], "z": Klei.OOG, "o": Color.WHITE})
	return k.plaat()

static func fluit() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-34, 0, 32))
	var h := P.HOUT
	k.slang([V(-27, 0, 0), V(-22, 0, 0), V(18, 0, 0)], [2.2, 3.7, 3.5], h, 2)
	k.vormen[-1].glans = 1.0
	k.groep = 1
	k.bus(V(-14.4, 0, 0), 1.9, 4.5, 4.5, R.WIT, 2, 0.7, V(0, 0, 90))
	k.bus(V(13.4, 0, 0), 1.7, 4.5, 4.5, R.WIT, 2, 0.7, V(0, 0, 90))
	k.bus(V(21, 0, 0), 4.0, 3.6, 5.2, h, 3, 0.8, V(0, 0, -90))
	k.T = k.T * Transform3D(Basis.IDENTITY, V(0, 0, 3.4))
	for x: float in [-8.0, -3.0, 2.0, 7.0]: k.pix(V(x, 0.6, 1), ["XX", "XX"], {"X": R.INKT[3]})
	k.pix(V(-20, 0.6, 1), ["XXX", "XXX"], {"X": R.INKT[3]})
	# er komt een noot uit
	k.T = Transform3D.IDENTITY
	var n := {"X": P.BLAUW[4]}
	k.pix(V(-21, 34, 0), ["..XXX", "..X.X", "..X.X", "XXX.X", "XX.XX"], n, true)
	k.pix(V(-9, 42, 0), ["..XX", "..X.", "..X.", "XXX.", "XX.."], n, true)
	return k.plaat()

static func sla() -> Object:
	var k := Klei.new()
	# een krop sla: gekrulde bladeren om een licht hart
	k.bol(V(0, 15, 0), V(11, 11, 11), P.WILG, 0).verf = func(l: Vector3) -> int: return 1 if absf(sin(l.x * 0.5 + l.y * 0.2)) < 0.16 else 0
	var n := 1
	for q: Array in [[6, 9.0, 14.0, 30.0, 1, 0.5], [7, 13.0, 9.0, 52.0, 2, 0.0]]:
		for i in q[0]:
			var h: float = TAU * (i + q[5]) / q[0]
			k.groep = n
			n += 1
			var om: Array = []
			for j in 20:
				var a := TAU * j / 20.0
				var r := 9.6 + (1.5 if j % 2 == 0 else -0.6) * (0.3 + 0.7 * maxf(0.0, sin(a)))
				om.append([cos(a) * r * 1.02, sin(a) * r])
			var oud := k.T
			k.T = Transform3D(Basis(Vector3.UP, PI / 2.0 - h) * Basis(Vector3.RIGHT, deg_to_rad(q[3])), V(cos(h) * q[1], q[2], sin(h) * q[1]))
			k.plank(om, 1.3, P.LOOF, q[4], 1.0).verf = func(l: Vector3) -> int:
				if absf(l.x) < 0.8 and l.y < 6.0: return -1
				return -1 if absf(absf(l.x) - (l.y + 8.0) * 0.45) < 0.6 else 0
			k.T = oud
	return k.plaat()

static func muur() -> Object:
	var k := Klei.new()
	k.draai(-30)
	# een stuk muur, met stenen die een beetje uitsteken
	k.doos(V(0, 16, 0), V(23, 16, 5), P.STEEN, 3, 0.4)
	for r in 6:
		var y := 2.9 + r * 5.4
		for i in 4:
			var x := -17.2 + i * 11.6 + (5.8 if r % 2 else 0.0)
			var b := 5.3
			if x > 19.0: continue
			if r % 2 == 1 and i == 3: continue
			k.doos(V(x, y, 0), V(b, 2.3, 5.8), P.BAKSTEEN, 1 + int(Ruis.punt(r, i, 3) * 2.6), 0.5)
		if r % 2 == 1:
			k.doos(V(-20.4, y, 0), V(2.4, 2.3, 5.8), P.BAKSTEEN, 2, 0.5)
			k.doos(V(20.4 - 1.0, y, 0), V(3.4, 2.3, 5.8), P.BAKSTEEN, 1, 0.5)
	k.groep = 1
	k.doos(V(0, 33.4, 0), V(24.4, 1.5, 6.8), P.STEEN, 1, 0.8)
	return k.plaat()

static func plant() -> Object:
	var k := Klei.new()
	var n := 1
	for q: Array in [[-13, 42, -5, 9.0], [13, 42, -5, 9.0], [0, 53, -3, 10.0], [-18, 31, 4, 9.0], [18, 31, 4, 9.0], [-8, 45, 4, 8.6], [8, 46, 4, 8.6], [0, 37, 11, 8.0]]:
		k.groep = n
		n += 1
		k.slang([V(0, 18, 0), V(q[0] * 0.4, 28, q[2] * 0.4)], 1.1, R.GROEN, 4)
		R.blad(k, V(q[0] * 0.3, 26, q[2] * 0.3), V(q[0], q[1], q[2]), q[3], R.GROEN, 3 if n < 5 else 2, V(0, 0.4, 0.9))
	k.groep = n
	k.bus(V(0, 8.6, 0), 8.6, 8.6, 12.0, P.BLAUW, 2, 1.0).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if absf(l.y - 0.4 - absf(fposmod(atan2(l.z, l.x) * 5.0, 2.0) - 1.0) * 3.6) < 1.0 else null
	k.bus(V(0, 18.4, 0), 1.9, 13.4, 13.4, P.BLAUW, 1, 0.9)
	k.bus(V(0, 20, 0), 2.4, 11.0, 11.0, P.AARDE, 4, 0.3).weg = true
	return k.plaat()

static func kar() -> Object:
	var k := Klei.new()
	k.maat = 0.91
	k.draai(-28)
	var h := P.HOUT
	# twee bomen om aan te trekken, een bak met hooi, en grote wielen
	for z: float in [-8.0, 8.0]: k.slang([V(10, 13, z), V(32, 9, z)], 1.5, h, 3)
	k.groep = 1
	k.bus(V(-4, 10, -13), 1.5, 10, 10, h, 4, 0.5, V(90, 0, 0))
	k.groep = 2
	k.doos(V(-4, 18, 0), V(18, 5.4, 11.4), h, 2, 0.8).verf = R.planken(1, 5.0, 0)
	k.doos(V(-4, 23, 0), V(16, 6, 9.4), h, 4, 0.4).weg = true
	k.groep = 3
	for q: Array in [[-12, 23, 0, 9.0], [-3, 26, 0, 10.0], [6, 23.4, 0, 8.4]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.8, 9.0), R.GOUD, 2, 3.0).verf = func(l: Vector3) -> int:
		var s := Ruis.punt(floori((l.x + l.y * 0.5) / 3.6), floori((l.y - l.x * 0.34) / 1.3) + floori(l.z / 3.0) * 17, 5)
		return 2 if s < 0.10 else (1 if s < 0.30 else (-1 if s > 0.80 else 0))
	k.groep = 4
	k.ring(V(-4, 10.6, 13.6), 9.4, 1.7, h, 3, V(90, 0, 0))
	for i in 4: k.staf(V(-4 + cos(PI * i / 4.0) * 9, 10.6 + sin(PI * i / 4.0) * 9, 13.6), V(-4 - cos(PI * i / 4.0) * 9, 10.6 - sin(PI * i / 4.0) * 9, 13.6), 0.9, 0.9, h, 2)
	k.bus(V(-4, 10.6, 14.4), 1.6, 2.6, 2.6, R.METAAL, 3, 0.5, V(90, 0, 0))
	return k.plaat()

static func kaars() -> Object:
	var k := Klei.new()
	# een kandelaar met een oor
	k.groep = 1
	k.ring(V(17, 5.6, 2), 4.4, 1.6, R.GOUD, 3, V(90, 0, 0))
	k.groep = 2
	k.bol(V(0, 4, 0), V(17, 4.4, 17), R.GOUD, 2).glans = 1.0
	k.bol(V(0, 7.4, 0), V(14, 3.6, 14), R.GOUD, 3).weg = true
	k.bus(V(0, 7, 0), 3.4, 7.0, 6.4, R.GOUD, 2, 0.8)
	k.groep = 3
	k.bus(V(0, 22, 0), 14.0, 5.2, 5.0, R.WIT, 1, 1.0)
	for q: Array in [[-3.4, 3.6, 26.0], [3.6, 3.0, 30.0], [4.6, -1.0, 24.0]]: k.slang([V(q[0], 35, q[1]), V(q[0] * 1.1, q[2], q[1] * 1.1)], [1.3, 1.6], R.WIT, 1, 0.8)
	k.groep = 4
	k.staf(V(0, 35, 0), V(0.4, 39, 0), 0.7, 0.7, R.INKT, 3)
	# de vlam geeft licht
	for i in 2:
		k.groep = 5 + i
		var s: float = [1.0, 0.55][i]
		k.plank(Klei.rondom([[0, -3.6 * s], [-4.2 * s, 0.6 * s], [-3.0 * s, 5.4 * s], [0.4, 12.4 * s], [3.2 * s, 5.4 * s], [4.0 * s, 0.6 * s]], 4), 1.2, [R.ORANJE, R.GOUD][i], [1, 0][i], 0.6, V(0.4, 42 - i * 1.0, 0.6 + i * 2.0)).vlak = true
	return k.plaat()
