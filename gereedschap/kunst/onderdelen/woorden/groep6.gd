# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 6: hut haak hooi.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"hut": hut, "haak": haak, "hooi": hooi}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func hut() -> Object:
	var k := Klei.new()
	# een ronde hut van palen, met een dak van stro
	k.draai(-14)
	k.bus(V(0, 9, 0), 9.0, 16.4, 16.0, P.HOUT, 3, 0.8).verf = func(l: Vector3) -> int:
		var h := atan2(l.z, l.x) / TAU * 24.0
		return 2 if h - floorf(h) < 0.22 else [0, 1, 0, -1][posmod(floori(h) * 5, 4)]
	k.plank(Klei.rondom([[-5.4, -2], [-5.4, 9], [-3.4, 13.4], [0, 14.6], [3.4, 13.4], [5.4, 9], [5.4, -2]], 3), 6, P.GROT, 5, 0.2, V(0, 0, 15)).weg = true
	k.groep = 1
	var stro := func(l: Vector3) -> int:
		var h := atan2(l.z, l.x)
		var r := Vector2(l.x, l.z).length()
		var s := Ruis.punt(floori(h * 14.0), floori(r / 5.0), 3)
		return 2 if s < 0.14 else (1 if s < 0.36 else (-1 if s > 0.84 else 0))
	k.bus(V(0, 24, 0), 9.6, 23.0, 9.0, R.GOUD, 2, 2.0).verf = stro
	k.groep = 2
	k.bus(V(0, 36, 0), 6.6, 11.4, 2.4, R.GOUD, 2, 2.0).verf = stro
	k.groep = 3
	k.ring(V(0, 41.0, 0), 3.0, 1.5, P.HOUT, 4)
	k.groep = 4
	for h: float in [-0.5, 0.0, 0.5]: k.staf(V(0, 41, 0), V(h * 8.0, 47.0 - absf(h) * 2.0, 0), 1.2, 0.9, R.GOUD, 2)
	return k.plaat()

static func haak() -> Object:
	var k := Klei.new()
	k.zweeft = 4.0
	k.stel(V(-1, 0, 0), V(-6, -16, 0))
	var m := R.METAAL
	# de haak, als een grote j
	var l: Array = [V(0, 34, 0), V(0, 26, 0)]
	for i in 12:
		var h := deg_to_rad(78.0 - i * 24.5)
		l.append(V(cos(h) * 12.0 - 1.0, 12.6 + sin(h) * 12.0, 0))
	k.slang(l, [3.0, 3.0, 3.4, 3.8, 4.2, 4.4, 4.5, 4.4, 4.2, 3.9, 3.5, 3.0, 2.3, 1.2], m, 2, 0.8)
	for w in k.vormen: w.glans = 1.0
	k.groep = 1
	k.bus(V(0, 33, 0), 2.6, 4.6, 4.6, R.ROOD, 2, 0.9)
	k.groep = 2
	k.ring(V(0, 40.6, 0), 5.0, 2.0, m, 3, V(90, 0, 0))
	# een touw erdoor
	k.groep = 3
	var t := Klei.bocht([V(-1, 41, -3), V(0, 44.4, 0.6), V(0.5, 48, 1), V(0.5, 56, 0)], 3)
	k.slang(t, 1.9, P.ZAND, 3, 0.3)
	for w: Klei.Vorm in k.vormen: if w.g == 3: w.verf = func(q: Vector3) -> int: return 1 if fposmod(q.y + q.x * 0.9, 3.0) < 1.0 else 0
	return k.plaat()

static func hooi() -> Object:
	var k := Klei.new()
	var stro := func(l: Vector3) -> int:
		var s := Ruis.punt(floori((l.x + l.y * 0.5) / 4.2), floori((l.y - l.x * 0.34) / 1.3) + floori(l.z / 3.0) * 17, 5)
		return 2 if s < 0.10 else (1 if s < 0.30 else (-1 if s > 0.80 else 0))
	for q: Array in [[-3, 9, 0, 20, 14, 15], [-14, 6, 4, 11, 9, 11], [9, 6, 4, 11, 9, 11], [-2, 19, -1, 12.4, 11, 11]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[4], q[5]), R.GOUD, 2, 4.0).verf = stro
	# losse sprieten
	for q: Array in [[V(-21, 7, 9), V(-28, 9, 11)], [V(-7, 29, 1), V(-12, 35, 1)], [V(2, 29, 2), V(3, 35, 3)], [V(-11, 4, 16), V(-16, 1, 21)], [V(7, 4, 15), V(8, 1, 21)], [V(-18, 15, 5), V(-25, 19, 6)]]: k.lijn(q[0], q[1], R.GOUD[3])
	# een hooivork die ertegenaan staat
	k.groep = 1
	k.staf(V(21, 1, 15), V(13.4, 38, 4), 1.5, 1.4, P.HOUT, 4)
	k.groep = 2
	k.slang(Klei.bocht([V(7.6, 46, 2), V(7.8, 40.6, 3.4), V(13.4, 38.4, 4), V(18.6, 41.6, 3.4), V(18.0, 47, 2)], 3), 1.2, R.METAAL, 3)
	k.staf(V(7.6, 46, 2), V(6.6, 53, 1), 1.2, 0.7, R.METAAL, 3)
	k.staf(V(13.2, 38.4, 4), V(12.0, 53.6, 1), 1.2, 0.7, R.METAAL, 3)
	k.staf(V(18.0, 47, 2), V(17.0, 54, 1), 1.2, 0.7, R.METAAL, 3)
	return k.plaat()
