# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 18, leeswoorden van Los die zeggen hoe iets is, en wie er thuis is: de kleuren (een pot verf), dik en dun (dezelfde hamster, voor en na het eten), groot klein nat vies jong vol leeg snel stop, mama papa zus broer,
## en dag water gat bek rij poen vuil.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"rood": _verf.bind(R.ROOD, 2), "blauw": _verf.bind(P.BLAUW, 3), "groen": _verf.bind(R.GROEN, 3), "geel": _verf.bind(R.GOUD, 2), "zwart": _verf.bind(R.INKT, 3),
	"wit": _verf.bind(R.WIT, 1), "roze": _verf.bind(P.ROZE, 2), "paars": _verf.bind(P.LILA, 3), "oranje": _verf.bind(R.ORANJE, 2), "bruin": _verf.bind(R.BRUIN, 3),
	"dik": dik, "dun": dun, "groot": groot, "klein": klein, "nat": nat, "vies": vies, "jong": jong, "vol": vol, "leeg": leeg, "snel": snel, "stop": stop, "mama": mama, "papa": papa, "zus": zus,
	"broer": broer, "dag": dag, "water": water, "gat": gat, "bek": bek, "rij": rij, "poen": poen, "vuil": vuil}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

## Een open blik verf dat over de rand druipt, met een kwast erop en een klodder ernaast.
static func _verf(kl: Array, t: int) -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-16)
	k.groep = 1
	k.bus(V(-4, 12, 0), 12.0, 13.4, 13.4, R.METAAL, 2, 0.8)
	k.bus(V(-4, 24.4, 0), 1.0, 14.2, 14.2, R.METAAL, 1, 0.7)
	k.bus(V(-4, 24, 0), 5.0, 11.8, 11.8, R.METAAL, 4, 0.3).weg = true
	k.groep = 2
	k.bus(V(-4, 22.0, 0), 1.0, 12.2, 12.2, kl, t, 0.3).glans = 1.0
	# verf over de rand
	k.groep = 3
	for q: Array in [[-10, 12, 9.0, 2.7], [-4, 14, 4.4, 3.2], [3, 12.4, 12.0, 2.5]]: k.slang([V(q[0], 24.6, q[1] - 1.4), V(q[0], 22.4, q[1] + 0.4), V(q[0], q[2], q[1] + 0.8)], [q[3], q[3], q[3] * 1.1], kl, t, 0.6)
	k.groep = 4
	k.plank(Klei.rondom([[-9, 0], [-4, 5], [4, 4.4], [10, 1], [6, -4.4], [-4, -4]], 3), 1.1, kl, t, 1.0, V(16, 1.0, 16), V(-90, 0, 0)).glans = 1.0
	# de kwast ligt over het blik
	k.groep = 5
	k.slang([V(-16, 27, 5), V(8, 29, -2), V(20, 31, -6)], [2.0, 1.9, 1.5], P.HOUT, 2, 0.4)
	k.groep = 6
	k.slang([V(-20, 26.6, 6.2), V(-28, 24.4, 8.6)], [3.0, 3.3], kl, t, 0.6)
	k.groep = 5
	k.staf(V(-16, 27, 5), V(-19.4, 26.6, 6), 2.9, 2.9, R.METAAL, 3)
	return k.plaat()

# --------------------------------------------------------------------------------- het mannetje

const M := Vector3(0, 24, 8)

## Alleen zijn kop, in het klein: `m` = het midden, `s` = hoe groot.
static func _kopje(k: Klei, m: Vector3, s: float, g: int, h: Array = R.HUID) -> void:
	k.groep = g
	k.bol(m, V(11, 11.6, 9.4) * s, h, 1)
	for z: float in [-1.0, 1.0]: k.bol(m + V(z * 11.0, 0.4, -1) * s, V(2.3, 3.2, 1.9) * s, h, 2)
	k.groep = g + 1
	k.bol(m + V(0, 0, 9.4) * s, V(2.2, 1.9, 2.0) * s, h, 2)
	for q: Array in [[-2, 4], [0, 5.4], [2.4, 4]]: k.lijn(m + V(q[0] * 0.5, 11, 0) * s, m + V(q[0] * 1.5, 11 + q[1], 0) * s, R.BRUIN[4])

static func dik() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	var v := R.ORANJE
	# een hamster met zijn wangen propvol
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.bol(V(s * 11, 2.4, 11), V(5.4, 2.4, 5.0), P.ROZE, 1)
	k.groep = 2
	k.bol(V(0, 18, 0), V(23, 18, 18), v, 1)
	k.vlek(V(0, 14, 15), V(14, 13, 10), R.WIT, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.bol(V(s * 11, 44.6, -3), V(4.9, 4.9, 2.6), v, 2)
		k.vlek(V(s * 11, 44.6, 0), V(3.0, 3.0, 2.0), P.ROZE, 1)
	k.groep = 4
	k.bol(V(0, 35, 2), V(16, 11.4, 12.4), v, 1)
	# de wangen
	for s: float in [-1.0, 1.0]:
		k.groep = 5 if s < 0 else 6
		k.bol(V(s * 12.4, 29.4, 7), V(10.4, 9.4, 9.0), R.WIT, 1)
	k.groep = 7
	k.bol(V(0, 30.4, 14), V(4.9, 3.9, 3.0), R.WIT, 1)
	var m := V(0, 35, 2)
	k.kijk(m, -5.4, 2.6, 4)
	k.kijk(m, 6.4, 2.6, 4)
	k.op(V(0, 31.4, 16), 0.5, 1.0, ["rrr", ".r."], {"r": P.ROZE[4]})
	k.op(V(0, 31.4, 16), 0.5, -1.6, ["X.X", ".X."], {"X": R.BRUIN[5]})
	# nog een nootje in zijn pootjes
	k.groep = 9
	k.bol(V(0, 16, 21), V(4.9, 5.2, 4.4), R.BRUIN, 3).glans = 1.0
	k.bol(V(0, 20.4, 21), V(5.2, 1.9, 4.6), R.BRUIN, 4)
	for s: float in [-1.0, 1.0]:
		k.groep = 10
		k.slang([V(s * 12, 20, 14), V(s * 5.4, 16, 21)], [3.0, 2.6], v, 2)
	return k.plaat()

static func dun() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	var v := R.ORANJE
	# dezelfde hamster, met een heel lege maag en een heel klein zaadje
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 2.6, 12, 0), V(s * 3.6, 3, 1), 2.0, 1.6, v, 3)
		k.bol(V(s * 4.0, 1.6, 4), V(2.9, 1.7, 4.4), P.ROZE, 1)
	k.groep = 2
	k.slang([V(0, 12, 0), V(0, 28, 0), V(0, 41, 0)], [5.2, 4.2, 4.6], v, 1, 1.0)
	k.vlek(V(0, 24, 6), V(2.9, 15, 5), R.WIT, 1)
	var m := V(0, 51, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.bol(m + V(s * 7.0, 8.4, -2), V(4.2, 4.2, 2.2), v, 2)
		k.vlek(m + V(s * 7.0, 8.4, 0.6), V(2.6, 2.6, 1.8), P.ROZE, 1)
	k.groep = 4
	k.bol(m, V(8.9, 9.4, 8.0), v, 1)
	k.groep = 5
	k.bol(m + V(0, -3.9, 5.4), V(5.0, 3.6, 3.9), R.WIT, 1)
	k.kijk(m, -3.0, 1.8, 4)
	k.kijk(m, 4.0, 1.8, 4)
	k.op(m, 0.5, -2.2, ["rrr", ".r."], {"r": P.ROZE[4]})
	k.op(m, 0.5, -5.0, [".XX.", "X..X"], {"X": R.BRUIN[5]})
	for s: float in [-1.0, 1.0]:
		k.groep = 6
		k.slang([V(s * 4.4, 38, 1), V(s * 9.4, 29, 4), V(s * 2.4, 27, 9)], [1.7, 1.5, 1.5], v, 2, 0.4)
	k.groep = 7
	k.bol(V(0, 29, 10.4), V(1.7, 2.5, 1.5), R.BRUIN, 3)
	return k.plaat()

## Een lijfje met armen en benen voor het mannetje. Geeft het midden van de kop.
static func _lijfje(k: Klei, trui: Array, t: int, kopmaat := 1.0) -> Vector3:
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 4.6, 10, 0), V(s * 5.0, 3.4, 1), 3.4, 3.0, P.BLAUW, 4)
		k.bol(V(s * 5.4, 2.0, 4), V(3.6, 2.2, 4.8), R.BRUIN, 4)
	k.groep = 2
	k.bol(V(0, 17, 0), V(9.0, 9.6, 7.4), trui, t)
	var m := V(0, 36, 1)
	_kopje(k, m, kopmaat, 5)
	return m

static func groot() -> Object:
	var k := Klei.new()
	# een reus: het huisje en de boompjes komen maar tot zijn knie
	k.maat = 0.88
	k.bol(V(0, -1.4, 4), V(29, 3.0, 18), P.GRAS, 2)
	k.T = Transform3D(Basis.IDENTITY * 1.14, V(3, 0, -4))
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 5.0, 16, 0), V(s * 5.6, 4, 1), 3.4, 3.2, P.BLAUW, 4)
		k.bol(V(s * 6.0, 2.4, 4), V(4.2, 2.6, 5.8), R.BRUIN, 4)
	k.groep = 2
	k.bol(V(0, 23, 0), V(10, 10.6, 8.0), R.TRUI, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.slang([V(s * 8.4, 28, 1), V(s * 15, 24, 4), V(s * 10.4, 18, 7)], [3.4, 3.0, 2.8], R.TRUI, 2, 0.6)
		k.bol(V(s * 9.4, 17, 8), V(2.9, 2.7, 2.7), R.HUID, 1)
	var m := V(0, 42, 1)
	_kopje(k, m, 1.0, 5)
	k.kijk(m, -3.5, 1.8, 4)
	k.kijk(m, 5.0, 1.8, 4)
	k.op(m, 0.5, -6.0, ["X......X", ".XXXXXX."], {"X": R.INKT[4]})
	k.T = Transform3D(Basis(Vector3.UP, deg_to_rad(-38)), V(-17, 0, 10))
	k.groep = 10
	k.plank([[-4.4, 0], [-4.4, 6.4], [0, 10.4], [4.4, 6.4], [4.4, 0]], 5.0, P.PLEISTER, 1, 0.2).verf = func(l: Vector3) -> Variant: return [P.HOUT, 4] if l.z > 4.0 and absf(l.x) < 1.3 and l.y < 4.4 else null
	for s: float in [-1.0, 1.0]:
		k.groep = 11
		k.doos(V(s * 2.7, 8.4, 0), V(4.0, 0.7, 6.0), P.DAKPAN, 2, 0.3, V(0, 0, -s * 43.0))
	k.T = Transform3D.IDENTITY
	for q: Array in [[21, 9], [25, 4]]:
		k.groep = 12
		k.staf(V(q[0], 0, q[1]), V(q[0], 4, q[1]), 0.8, 0.8, P.HOUT, 4)
		k.groep = 13
		k.bol(V(q[0], 7.4, q[1]), V(3.4, 3.9, 3.4), P.LOOF, 2)
	return k.plaat()

static func klein() -> Object:
	var k := Klei.new()
	# hetzelfde mannetje als bij groot, maar nu past hij onder een bloem
	k.maat = 0.90
	k.slang(Klei.bocht([V(-10, 0, -6), V(-7, 16, -6), V(-8, 38, -6)], 3), 1.9, R.GROEN, 3)
	k.groep = 1
	R.blad(k, V(-9, 6, -5), V(13, 23, -6), 9.0, R.GROEN, 2, V(-0.2, 0.55, 0.85))
	k.stel(V(-8, 46, -4), V(-22, -8, 0))
	for i in 8:
		k.groep = 2 + i % 2
		var h := TAU * (i + 0.5) / 8.0
		k.bol(V(cos(h) * 11.0, sin(h) * 11.0, 0), V(7.0, 4.7, 2.2), R.WIT, 1, 0.0, V(0, 0, rad_to_deg(h)))
	k.groep = 4
	k.bol(V(0, 0, 1.6), V(6.2, 6.2, 4.0), R.GOUD, 2)
	k.T = Transform3D.IDENTITY
	var q := V(11, 0, 9)
	var s := 0.54
	for z: float in [-1.0, 1.0]:
		k.groep = 20
		k.staf(q + V(z * 4.6, 10, 0) * s, q + V(z * 5.0, 3.4, 1) * s, 3.4 * s, 3.0 * s, P.BLAUW, 4)
		k.bol(q + V(z * 5.4, 2.0, 4) * s, V(3.8, 2.4, 4.8) * s, R.BRUIN, 4)
	k.groep = 21
	k.bol(q + V(0, 17, 0) * s, V(9.0, 9.6, 7.4) * s, R.TRUI, 2)
	k.groep = 22
	k.slang([q + V(8, 21, 0) * s, q + V(15, 26, 1) * s, q + V(17, 35, 1) * s], [3.2 * s, 2.9 * s, 2.7 * s], R.TRUI, 2, 0.4)
	k.bol(q + V(17.4, 38, 1) * s, V(3.2, 3.2, 3.0) * s, R.HUID, 1)
	k.slang([q + V(-8, 21, 0) * s, q + V(-14, 15, 2) * s, q + V(-13, 9, 3) * s], [3.2 * s, 2.9 * s, 2.7 * s], R.TRUI, 2, 0.4)
	var m := q + V(0, 37, 1) * s
	_kopje(k, m, s * 1.06, 25)
	k.op(m, -1.6, 0.6, ["X", "X"], {"X": Klei.OOG})
	k.op(m, 2.6, 0.6, ["X", "X"], {"X": Klei.OOG})
	k.op(m, 0.4, -3.4, ["X.X", ".X."], {"X": R.INKT[4]})
	return k.plaat()

static func nat() -> Object:
	var k := Klei.new()
	# kletsnat: zijn haar plakt op zijn voorhoofd en hij staat in een plas
	k.bol(V(0, -0.6, 3), V(25, 1.8, 15), P.WATER, 3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x / 25.0, l.z / 15.0).length() - 0.7) < 0.05 else 0
	var m := _lijfje(k, P.BLAUW, 3)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.slang([V(s * 8, 22, 0), V(s * 14, 18, 2), V(s * 18, 13, 3)], [3.2, 2.9, 2.6], P.BLAUW, 3, 0.6)
		k.bol(V(s * 19, 11.6, 3.4), V(2.8, 2.6, 2.6), R.HUID, 1)
	k.groep = 8
	k.bol(m + V(0, 5.0, -0.6), V(11.4, 7.6, 9.4), R.BRUIN, 4)
	for x: float in [-7.0, -2.6, 2.0, 6.6]: k.slang([m + V(x, 7, 8), m + V(x * 1.04, 1.6, 9.0)], [2.2, 0.8], R.BRUIN, 4)
	k.kijk(m, -3.5, -0.6, 4)
	k.kijk(m, 5.0, -0.6, 4)
	k.op(m, 0.5, -6.6, [".XXXX.", "X....X"], {"X": R.INKT[4]})
	var d := {"b": P.WATER[4], "c": P.WATER[2]}
	for q: Array in [[-15, 34], [16, 36], [-20, 25], [21, 24], [-22, 8], [23, 6], [-12, 51], [13, 52], [0, 56]]: k.pix(V(q[0], q[1], 5), [".b", "bb", "bc"], d, true)
	return k.plaat()

static func vies() -> Object:
	var k := Klei.new()
	# van top tot teen onder de modder
	var m := _lijfje(k, R.TRUI, 2)
	var mod := R.BRUIN
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.slang([V(s * 8, 22, 0), V(s * 14, 18, 2), V(s * 18, 13, 3)], [3.2, 2.9, 2.6], R.TRUI, 2, 0.6)
		k.bol(V(s * 19, 11.6, 3.4), V(2.9, 2.7, 2.7), mod, 4)
	for q: Array in [[V(-4, 20, 7), 3.6, 2], [V(5, 14, 7), 4.2, 2], [V(-3, 11, 6), 3.0, 2], [V(8, 22, 4), 3.0, 2]]: k.vlek(q[0], Vector3.ONE * q[1], mod, 3, Vector3.ZERO, q[2])
	for q: Array in [[m + V(-7, 5, 6), 4.0], [m + V(7, -4, 7), 3.6], [m + V(5, 8, 6), 3.0], [m + V(-6, -6, 7), 2.8]]: k.vlek(q[0], Vector3.ONE * q[1], mod, 3, Vector3.ZERO, 5)
	k.groep = 9
	k.bol(V(0, 0.4, 4), V(21, 1.8, 12), mod, 4)
	k.kijk(m, -3.5, 1.4, 4)
	k.kijk(m, 5.0, 1.4, 4)
	k.op(m, 0.5, -6.0, ["X......X", ".XwwwwX.", "..XXXX.."], {"X": R.INKT[4], "w": Color.WHITE})
	var vl := {"X": R.INKT[4], "w": P.WATER[3]}
	k.pix(V(-18, 46, 2), ["w.w", "XXX"], vl, true)
	k.pix(V(18, 50, 2), ["w.w", "XXX"], vl, true)
	return k.plaat()

static func jong() -> Object:
	var k := Klei.new()
	# een kuiken dat net uit het ei komt
	var g := R.GOUD
	k.groep = 1
	k.bol(V(0, 13, 0), V(14, 14, 13.4), P.ZAND, 1)
	var om: Array = [[-20, 30]]
	for i in 11: om.append([-20 + i * 4.0, 17.4 if i % 2 == 0 else 12.6])
	om.append([20, 30])
	k.plank(om, 20, P.ZAND, 1, 0.1).weg = true
	k.bol(V(0, 15, 0), V(12.4, 12.6, 11.8), P.ZAND, 3).weg = true
	k.groep = 2
	k.bol(V(0, 18, 0), V(10.6, 10, 10), g, 1)
	var m := V(0, 30, 1)
	k.bol(m, V(11, 10, 10), g, 1, 1.4)
	for q: Array in [[-2, 4], [1, 6], [4, 4]]: k.staf(m + V(q[0] * 0.5, 9, 0), m + V(q[0] * 1.3, 9 + q[1], 0), 1.5, 0.5, g, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.bol(V(s * 11.4, 20, 2), V(3.0, 5.4, 4.0), g, 2, 0.0, V(0, 0, s * 30.0))
	k.groep = 4
	k.bol(m + V(0, -1.4, 10), V(3.2, 2.0, 3.0), R.ORANJE, 2)
	k.kijk(m, -4.4, 1.4, 5)
	k.kijk(m, 5.6, 1.4, 5)
	k.blos(m, -7.0, -3.6, R.ORANJE[1])
	k.blos(m, 8.0, -3.6, R.ORANJE[1])
	# het dopje van het ei ernaast
	k.groep = 5
	k.bol(V(19, 1.0, 9), V(8.0, 7.4, 7.4), P.ZAND, 1)
	k.doos(V(19, -8, 9), V(20, 9, 20), P.ZAND, 3, 0.1).weg = true
	return k.plaat()

static func _glas(vol_: bool) -> Object:
	var k := Klei.new()
	var w := k.bus(V(0, 18, 0), 18.0, 10.0, 13.6, P.WATER, 0, 1.6)
	w.glans = 2.0
	w.verf = func(l: Vector3) -> Variant:
		if l.y < -14.6: return [P.WATER, 1]
		if vol_:                                              # links en rechts blijft er een randje glas te zien
			if absf(l.x) > lerpf(10.0, 13.6, (l.y + 18.0) / 36.0) * 0.86: return [P.WATER, 0]
			return [P.ROZE, 0] if absf(l.x + 6.0 - l.y * 0.1) < 0.9 and l.y < 8.0 else [P.ROZE, 2]
		return [R.WIT, 1] if absf(l.x + 6.0 - l.y * 0.1) < 0.9 else null
	if not vol_:
		k.bus(V(0, 29, 0), 8.0, 10.8, 12.4, P.WATER, 1, 0.4).weg = true
		k.bus(V(0, 14, 0), 9.0, 8.4, 10.0, P.WATER, 1, 0.4).weg = true
		return k.plaat()
	# roze limonade, tot de rand en eroverheen (niet geel of oranje: dat lijkt op bier)
	k.bol(V(0, 36, 0), V(13.0, 2.4, 13.0), P.ROZE, 1, 0.6)
	k.groep = 1
	for q: Array in [[-7, 12.4, 14, 1.7], [6, 12.4, 20, 1.5]]: k.slang([V(q[0], 36, q[1]), V(q[0] * 0.95, 30, q[1] + 0.6), V(q[0] * 0.9, q[2], q[1] - 1.0)], [q[3], q[3], q[3] * 1.3], P.ROZE, 2, 0.5)
	k.groep = 2
	k.bol(V(2, 0.4, 9), V(17, 1.5, 9), P.ROZE, 2)
	return k.plaat()
static func vol() -> Object: return _glas(true)
static func leeg() -> Object: return _glas(false)

static func snel() -> Object:
	var k := Klei.new()
	k.draai(-24)
	var r := R.ROOD
	# een raceauto met strepen wind achter zich
	k.groep = 1
	k.slang([V(-15, 8, 0), V(0, 8, 0), V(24, 5.4, 0)], [6.0, 6.4, 2.6], r, 2, 2.0)
	k.doos(V(-17, 15, 0), V(2.6, 0.9, 10), r, 3, 0.5)
	for z: float in [-7.0, 7.0]: k.staf(V(-17, 8, z), V(-17, 15, z), 0.9, 0.9, r, 4)
	k.doos(V(25, 3.0, 0), V(2.6, 0.8, 9), r, 3, 0.5)
	k.groep = 2
	k.bol(V(-2, 14, 0), V(5.0, 5.0, 4.8), R.GOUD, 2).verf = func(l: Vector3) -> Variant: return [P.WATER, 1] if l.x > 1.4 and absf(l.y) < 2.4 else null
	k.groep = 3
	k.bus(V(10, 9.4, 4.4), 0.6, 3.4, 3.4, R.WIT, 1, 0.2, V(72, 0, 0))
	for x: float in [-13.0, 15.0]:
		k.groep = 4
		k.bus(V(x, 5, -9), 2.6, 5.0, 5.0, R.INKT, 3, 1.0, V(90, 0, 0))
	for x: float in [-13.0, 15.0]:
		k.groep = 5 if x < 0 else 6
		k.bus(V(x, 5, 9), 2.6, 5.4, 5.4, R.INKT, 3, 1.0, V(90, 0, 0))
		k.bus(V(x, 5, 11.4), 0.6, 2.4, 2.4, R.GOUD, 2, 0.3, V(90, 0, 0))
	k.T = Transform3D.IDENTITY
	var w := {"w": R.WIT[4]}
	for q: Array in [[-29, 18, "wwwwwwww"], [-31, 11, "wwwwww"], [-28, 4, "wwwwwwwww"]]: k.pix(V(q[0], q[1], 0), [q[2]], w, true)
	return k.plaat()

static func stop() -> Object:
	var k := Klei.new()
	# een rood bord met acht kanten en een hand erop
	k.staf(V(0, 0, -2), V(0, 30, -2), 1.9, 1.8, R.METAAL, 3)
	k.bus(V(0, 1.2, -2), 1.2, 6.4, 5.4, R.METAAL, 4, 0.6)
	k.groep = 1
	k.stel(V(0, 38, 0), V(-10, -12, 0))
	var om: Array = []
	for i in 8: om.append([cos(TAU * (i + 0.5) / 8.0) * 20.0, sin(TAU * (i + 0.5) / 8.0) * 20.0])
	k.plank(om, 1.6, R.ROOD, 2, 0.6).verf = func(l: Vector3) -> Variant:
		if l.z < 0.5: return null
		var d := 0.0
		for i in 8: d = maxf(d, l.x * cos(TAU * i / 8.0) + l.y * sin(TAU * i / 8.0))
		return [R.WIT, 1] if d > 15.2 and d < 17.2 else null
	k.groep = 2
	var w := R.WIT
	k.doos(V(0, -4.4, 2.0), V(5.4, 5.4, 1.0), w, 1, 2.0)
	for q: Array in [[-4.2, 7.0], [-1.4, 9.4], [1.5, 9.0], [4.3, 6.4]]: k.staf(V(q[0], -1, 2.0), V(q[0] * 1.15, q[1], 2.0), 1.3, 1.25, w, 1)
	k.staf(V(5, -6, 2.0), V(9.4, -0.6, 2.0), 1.6, 1.4, w, 1)
	return k.plaat()

# ------------------------------------------------------------------------------------ de familie

## Een beer die staat. `s` = hoe groot; geeft het midden van zijn kop.
static func _beer(k: Klei, q: Vector3, s: float, vacht: Array, t: int, trui: Array, tt: int, g: int) -> Vector3:
	var b := func(m: Vector3, r: Vector3, rij_: Array, toon: int, v := 0.0) -> void: k.bol(q + m * s, r * s, rij_, toon, v * s)
	for z: float in [-1.0, 1.0]:
		k.groep = g
		k.staf(q + V(z * 5.4, 9, 0) * s, q + V(z * 6, 3.4, 2) * s, 4.6 * s, 4.0 * s, vacht, t + 1)
		b.call(V(z * 6.4, 2.6, 4), V(4.6, 2.8, 5.2), vacht, t + 2)
	k.groep = g + 1
	b.call(V(0, 15, 0), V(10.8, 11, 9.0), trui, tt)
	var m := V(0, 34, 2)
	for z: float in [-1.0, 1.0]:
		k.groep = g + 2
		b.call(m + V(z * 9.6, 8.6, -1), V(4.4, 4.4, 2.4), vacht, t)
		k.vlek(q + (m + V(z * 9.6, 8.6, 1.6)) * s, V(2.6, 2.6, 2.0) * s, P.ROZE, 1)
	k.groep = g + 3
	b.call(m, V(12.0, 10.6, 10.0), vacht, t)
	b.call(m + V(0, -3.8, 7.4), V(5.6, 4.0, 4.2), P.PLEISTER, 1, 1.0)
	return q + m * s

static func _snoet(k: Klei, m: Vector3, s: float) -> void:
	if s > 0.7:
		k.kijk(m, -4.6 * s, 1.4, 4)
		k.kijk(m, 5.4 * s, 1.4, 4)
		k.op(m, 0.5, -2.6 * s, ["XXXX", ".XX."], {"X": R.BRUIN[5]})
		k.op(m, 0.5, -6.0 * s, ["X..X", ".XX."], {"X": R.BRUIN[5]})
	else:
		k.op(m, -2.4, 1.0, ["X", "X"], {"X": Klei.OOG})
		k.op(m, 2.6, 1.0, ["X", "X"], {"X": Klei.OOG})
		k.op(m, 0.5, -1.4, ["XX"], {"X": R.BRUIN[5]})

static func _arm(k: Klei, punten: Array, rij_: Array, t: int, vacht: Array, vt: int, s := 1.0) -> void:
	k.slang(punten, [3.8 * s, 3.4 * s, 3.0 * s], rij_, t, 0.6)
	k.bol(punten[-1] + (punten[-1] - punten[-2] as Vector3).normalized() * 1.2, V(3.2, 3.0, 3.0) * s, vacht, vt)

static func mama() -> Object:
	var k := Klei.new()
	var v := R.BRUIN
	# met haar kleintje op de arm
	var m := _beer(k, V(0, 0, 0), 1.0, v, 2, P.LILA, 3, 1)
	k.groep = 6
	_arm(k, [V(-9, 20, 2), V(-15, 14, 6), V(-9, 11, 11)], P.LILA, 3, v, 2)
	var q := V(6, 9.4, 11)
	k.groep = 12
	k.bol(q + V(0, 5, 0), V(5.4, 5.8, 4.6), R.GOUD, 1)
	var kl := q + V(0, 13.4, 1)
	for s: float in [-1.0, 1.0]: k.bol(kl + V(s * 4.9, 4.0, -1), V(2.2, 2.2, 1.5), v, 1)
	k.groep = 13
	k.bol(kl, V(6.2, 5.6, 5.4), v, 1)
	k.bol(kl + V(0, -2.0, 4.0), V(2.9, 2.1, 2.2), P.PLEISTER, 1, 0.6)
	_snoet(k, kl, 0.5)
	k.groep = 14
	_arm(k, [V(9, 20, 2), V(17, 13, 9), V(7, 9.4, 16)], P.LILA, 3, v, 2)
	# een bloem achter haar oor
	k.groep = 15
	for i in 5: k.bol(m + V(-10 + cos(TAU * i / 5.0) * 2.7, 9.0 + sin(TAU * i / 5.0) * 2.7, 3), V(1.9, 1.9, 1.2), P.ROZE, 1)
	k.bol(m + V(-10, 9.0, 4.0), V(1.5, 1.5, 1.2), R.GOUD, 2)
	_snoet(k, m, 1.0)
	return k.plaat()

static func papa() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	var v := R.BRUIN
	# met zijn kleintje op zijn nek
	var m := _beer(k, V(0, 0, 0), 1.0, v, 3, P.MOS, 4, 1)
	var q := V(0, 46, -3)
	k.groep = 12
	k.bol(q + V(0, 2.4, -2), V(6.0, 6.4, 5.0), R.GOUD, 1)
	var kl := q + V(0, 11.6, 0)
	for s: float in [-1.0, 1.0]: k.bol(kl + V(s * 5.2, 4.4, -1), V(2.4, 2.4, 1.6), v, 1)
	k.groep = 13
	k.bol(kl, V(6.8, 6.0, 5.8), v, 1)
	k.bol(kl + V(0, -2.2, 4.4), V(3.1, 2.2, 2.3), P.PLEISTER, 1, 0.6)
	_snoet(k, kl, 0.5)
	for s: float in [-1.0, 1.0]:
		k.groep = 14
		k.slang([V(s * 5.0, 45, 1), V(s * 12.4, 39, 6), V(s * 13.4, 31, 8)], [2.9, 2.7, 2.6], P.BLAUW, 4, 0.5)
		k.bol(V(s * 13.4, 28.6, 9), V(2.7, 2.5, 3.0), v, 1)
		k.groep = 15
		_arm(k, [V(s * 9.4, 20, 2), V(s * 18, 19, 6), V(s * 15.4, 25, 11)], P.MOS, 4, v, 3)
	_snoet(k, m, 1.0)
	return k.plaat()

static func zus() -> Object:
	var k := Klei.new()
	var v := R.BRUIN
	# een klein beertje met een strik en een springtouw
	var m := _beer(k, V(0, 0, 0), 0.92, v, 1, P.ROZE, 2, 1)
	k.groep = 6
	var l: Array = []
	for i in 13: l.append(V(cos(PI * i / 12.0) * -22.0, 15.0 + sin(PI * i / 12.0) * 40.0, 0 - sin(PI * i / 12.0) * 6.0))
	k.slang(l, 0.75, R.ROOD, 2, 0.2)
	for s: float in [-1.0, 1.0]:
		k.groep = 7
		_arm(k, [V(s * 8.4, 18, 2), V(s * 15, 15, 4), V(s * 20, 15, 4)], P.ROZE, 2, v, 1, 0.86)
	k.groep = 9
	for s: float in [-1.0, 1.0]: k.plank([[0, 0], [s * 7.0, 4.0], [s * 7.0, -4.0]], 1.6, R.ROOD, 2, 1.0, m + V(0, 11, 2))
	k.bol(m + V(0, 11, 3), V(2.1, 2.1, 1.9), R.ROOD, 1)
	_snoet(k, m, 0.92)
	return k.plaat()

static func broer() -> Object:
	var k := Klei.new()
	var v := R.BRUIN
	# een klein beertje met een pet achterstevoren en een bal
	var m := _beer(k, V(-2, 0, 0), 0.92, v, 1, P.MINT, 2, 1)
	k.groep = 6
	k.bol(m + V(0, 6.4, -2), V(11.4, 6.4, 9.0), P.BLAUW, 3)
	k.doos(m + V(0, -3.0, 0), V(20, 7.0, 20), P.BLAUW, 3, 0.1).weg = true
	k.bol(m + V(0, 12.4, -2), V(1.5, 1.2, 1.5), R.GOUD, 2)
	k.groep = 7
	_arm(k, [V(-10, 18, 2), V(-16, 13, 4), V(-15, 8, 7)], P.MINT, 2, v, 1, 0.86)
	k.groep = 8
	k.bol(V(16, 9, 9), V(7.4, 7.4, 7.4), R.ROOD, 2).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if absf(l.y - l.x * 0.3) < 2.0 else null
	k.vormen[-1].glans = 2.0
	k.groep = 9
	_arm(k, [V(6, 18, 2), V(14, 18, 6), V(15, 15, 12)], P.MINT, 2, v, 1, 0.86)
	_snoet(k, m, 0.92)
	return k.plaat()

# --------------------------------------------------------------------------------------- en verder

static func dag() -> Object:
	var k := Klei.new()
	# de zon komt op achter een heuvel
	k.maat = 0.92
	k.groep = 1
	for i in 9:
		var h := PI * (i + 0.5) / 9.0
		k.staf(V(cos(h) * 19.0, 17 + sin(h) * 19.0, -8), V(cos(h) * 25.4, 17 + sin(h) * 25.4, -8), 1.9, 0.9, R.ORANJE, 1)
	k.bol(V(0, 17, -8), V(15, 15, 6), R.GOUD, 2).glans = 2.0
	k.groep = 2
	k.bol(V(-9, 1, 4), V(20, 14, 12), P.GRAS, 2).verf = R.blaadjes(4, 2.4)
	k.bol(V(13, 0, 6), V(17, 10, 11), P.GRAS, 1, 2.0).verf = R.blaadjes(9, 2.4)
	k.doos(V(0, -20, 0), V(60, 20, 60), P.GRAS, 4, 0.1).weg = true
	k.groep = 3
	k.staf(V(15, 9, 8), V(15, 15, 8), 1.0, 0.9, P.HOUT, 4)
	k.bol(V(15, 18, 8), V(4.4, 4.6, 4.4), P.LOOF, 2)
	k.groep = 4
	for q: Array in [[-14, 9, 15], [-4, 10, 16], [4, 5, 17]]: k.bol(V(q[0], q[1], q[2]), V(1.6, 1.5, 1.6), [P.ROZE, R.ROOD, P.LILA][int(absf(q[0])) % 3], 1)
	return k.plaat()

static func water() -> Object:
	var k := Klei.new()
	var w := P.WATER
	# een dikke druppel, met een kring eronder
	k.bol(V(0, -0.4, 2), V(23, 1.6, 14), w, 3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x / 23.0, l.z / 14.0).length() - 0.74) < 0.06 else 0
	k.groep = 1
	k.bol(V(0, 22, 0), V(14.4, 14, 13.4), w, 3)
	k.slang([V(0, 30, 0), V(0, 41, 0), V(1, 51, 0)], [9.6, 4.4, 0.8], w, 3, 4.0)
	k.vormen[1].glans = 2.0
	k.op(V(0, 22, 0), -7.0, -2.0, ["w.", "w.", "w.", ".w", ".w"], {"w": w[0]})
	return k.plaat()

static func gat() -> Object:
	var k := Klei.new()
	k.draai(-30)
	# een schutting met een gat erin, en iemand die erdoor kijkt
	for i in 6:
		k.groep = 1
		k.plank([[-3.9, 0], [-3.9, 33 + 1.6 * (i % 2)], [3.9, 34 - 1.6 * (i % 2)], [3.9, 0]], 1.5, P.HOUT, 2 + i % 2, 0.5, V(-20 + i * 8.0, 0, 0)).verf = R.planken(0, 9.0, 1, i)
	k.bus(V(0, 18, 0), 6.0, 9.4, 9.4, P.HOUT, 4, 0.3, V(90, 0, 0)).weg = true
	k.groep = 2
	k.bus(V(0, 18, -2.4), 0.6, 10.4, 10.4, P.GROT, 5, 0.2, V(90, 0, 0))
	k.groep = 3
	for s: float in [-1.0, 1.0]: k.op(V(0, 18, 0), s * 4.0 + 0.5, 0.6, [".www.", "wwXXw", "wXXoX", "wXXXX", ".www."] if s < 0 else [".www.", "wXXww", "XXoXw", "XXXXw", ".www."], {"X": Klei.OOG, "o": Color.WHITE, "w": R.GOUD[0]})
	for y: float in [6.0, 29.0]: k.doos(V(0, y, -2.4), V(24, 1.7, 0.9), P.HOUT, 4, 0.3)
	return k.plaat()

static func bek() -> Object:
	var k := Klei.new()
	var g := P.LILA
	# een nijlpaard met zijn bek wijd open
	k.groep = 1
	k.bol(V(0, 11, -7), V(18, 12, 14), g, 3)
	k.groep = 2
	k.bol(V(0, 9, 7), V(16, 6.4, 13), g, 3)
	k.bol(V(0, 14.4, 8), V(13.4, 7.0, 11.4), P.ROZE, 4).weg = true
	k.groep = 3
	k.bol(V(0, 10.6, 8), V(8.0, 2.6, 8.4), P.ROZE, 2)
	# de bovenkaak omhoog
	k.groep = 4
	k.bol(V(0, 33, -5), V(16, 13, 10), g, 2)
	k.bol(V(0, 41, 0), V(15, 8.4, 9.0), g, 2, 2.4)
	k.bol(V(0, 29.4, 6), V(12.4, 12.4, 8.0), P.ROZE, 4).weg = true
	k.groep = 5
	for s: float in [-1.0, 1.0]:
		k.bus(V(s * 9.0, 16.4, 14.4), 3.2, 2.1, 1.6, R.WIT, 1, 0.9)
		k.bus(V(s * 8.4, 33.6, 7.4), 2.6, 1.5, 2.0, R.WIT, 1, 0.9)
		k.groep = 6
		k.bol(V(s * 12, 51, -6), V(3.9, 3.9, 3.0), g, 2)
		k.vlek(V(s * 12, 51, -3), V(2.2, 2.2, 2.0), P.ROZE, 1)
		k.groep = 5
		k.op(V(s * 6.4, 47, 4), 0.5, 1.0, [".ww.", "wXXw", "wXXw", ".ww."], {"X": Klei.OOG, "w": R.WIT[0]})
		k.op(V(s * 4.6, 41.4, 9), 0.5, 0.0, ["XX"], {"X": g[5]})
	return k.plaat()

static func rij() -> Object:
	var k := Klei.new()
	# vier kuikens achter elkaar
	k.draai(-24)
	for i in 4:
		var x := 21.0 - i * 13.4
		var s := 1.16 if i == 0 else 0.86
		k.groep = 1 + i * 3
		for z: float in [-1.0, 1.0]: k.staf(V(x - 0.4, 3.4 * s, z * 2.4), V(x + 1.0, 0.8, z * 2.6), 0.9, 1.3, R.ORANJE, 3)
		k.groep = 2 + i * 3
		k.bol(V(x - 1.0, 8 * s, 0), V(6.4, 5.4, 5.2) * s, R.GOUD, 1)
		k.staf(V(x - 6.0 * s, 9 * s, 0), V(x - 8.6 * s, 11 * s, 0), 1.9 * s, 0.6, R.GOUD, 2, 0.8)
		var m := V(x + 2.4 * s, 15.4 * s, 0)
		k.bol(m, V(4.6, 4.5, 4.4) * s, R.GOUD, 1, 1.0)
		k.groep = 3 + i * 3
		k.staf(m + V(4.0, -0.4, 0.6) * s, m + V(6.8, -0.8, 1.0) * s, 1.5 * s, 0.5, R.ORANJE, 3)
		k.op(m, 1.6, 0.8, ["X", "X"], {"X": Klei.OOG})
	return k.plaat()

static func poen() -> Object:
	var k := Klei.new()
	var g := R.GOUD
	var ster := func(l: Vector3) -> Variant:
		var h := atan2(l.x, l.z)
		var d := Vector2(l.x, l.z).length()
		if l.y > 0.4 and d < 3.4 + 1.9 * cos(h * 5.0): return [g, 1]
		return 1 if l.y < 0.4 or (d > 6.4 and d < 7.4) else 0
	# stapeltjes munten, en een zakje
	var n := 1
	for q: Array in [[-15, 0, 5], [-1, -6, 8], [13, 2, 3]]: for i in q[2]:
		k.groep = n
		n = n % 12 + 1
		k.bus(V(q[0] + 0.7 * sin(i * 2.1 + q[0]), 1.7 + i * 3.3, q[1] + 0.7 * cos(i * 1.7)), 1.6, 8.4, 8.4, g, 2, 0.8).verf = ster
	k.groep = 20
	k.stel(V(2, 7.6, 13), V(58, 0, 0))
	k.bus(V(0, 0, 0), 1.6, 8.4, 8.4, g, 2, 0.8).verf = ster
	k.T = Transform3D.IDENTITY
	k.pix(V(20, 30, 0), ["..w..", "..w..", "wwwww", "..w..", "..w.."], {}, true)
	return k.plaat()

static func vuil() -> Object:
	var k := Klei.new()
	var m := P.STEEN
	# een volle vuilnisbak
	k.groep = 1
	for q: Array in [[-8, 33, 2, 6.4, R.INKT, 3], [3, 35, -2, 7.4, R.INKT, 2], [9, 32, 4, 5.4, R.INKT, 3]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], q[4], q[5], 0.8).glans = 1.0
	k.groep = 2
	k.slang(Klei.bocht([V(-3, 36, 9), V(-5, 43, 10), V(-10, 44, 11), V(-13, 38, 13)], 3), [2.2, 2.2, 2.1, 1.9, 1.7, 1.5, 1.2, 1.0, 0.7, 0.4], R.GOUD, 2, 0.4)
	k.groep = 3
	k.staf(V(8, 36, 8), V(14, 45, 9), 0.9, 0.9, R.WIT, 1)
	for i in 3: k.staf(V(9.4 + i * 1.7 - 2.0, 38 + i * 2.5 + 1.4, 8.4), V(9.4 + i * 1.7 + 2.0, 38 + i * 2.5 - 1.0, 8.4), 0.6, 0.6, R.WIT, 1)
	k.plank([[12, 46], [17, 50], [19, 44], [15, 43]], 0.8, R.WIT, 1, 0.4, V(0, 0, 9))
	k.groep = 4
	k.bus(V(0, 15, 0), 15.0, 12.0, 14.4, m, 3, 0.8).verf = func(l: Vector3) -> int: return 1 if fposmod(atan2(l.z, l.x) / TAU * 18.0, 1.0) < 0.3 else 0
	k.ring(V(0, 29.6, 0), 14.6, 1.5, m, 2)
	for s: float in [-1.0, 1.0]: k.slang(Klei.bocht([V(s * 13.4, 23, 2), V(s * 18, 22, 3), V(s * 17.4, 17, 3), V(s * 13, 17, 2)], 3), 1.2, m, 4, 0.2)
	var vl := {"X": R.INKT[4], "w": P.WATER[3], "r": R.ROOD[2]}
	k.pix(V(-17, 48, 2), ["ww.ww", "wwXww", ".XXXr", ".XXX."], vl, true)
	return k.plaat()
