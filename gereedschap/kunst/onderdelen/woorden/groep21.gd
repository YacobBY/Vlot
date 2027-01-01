# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 21, nog meer leeswoorden van Los: voet kies biet bok dam hak kaal kamer laan mos nek vrouw rug sik vel vijl voer wak zaad zuur zoet heet lui aan uit lijn lat vaar pas bon weer stuur den.
## Onderaan in `tabel`: woorden die hetzelfde te zien geven als een ander woord.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doen := preload("res://onderdelen/woorden/groep19.gd")
const Hoe := preload("res://onderdelen/woorden/groep18.gd")
const Voel := preload("res://onderdelen/woorden/groep17.gd")
const Wie := preload("res://onderdelen/woorden/groep14.gd")
const Man := preload("res://onderdelen/woorden/groep20.gd")

static func tabel() -> Dictionary: return {"voet": voet, "kies": kies, "biet": biet, "bok": bok, "dam": dam, "hak": hak, "kaal": kaal, "kamer": kamer, "laan": laan, "mos": mos, "nek": nek, "vrouw": vrouw,
	"rug": rug, "sik": sik, "vel": vel, "vijl": vijl, "voer": voer, "wak": wak, "zaad": zaad, "zuur": zuur, "zoet": zoet, "heet": heet, "lui": lui, "aan": _peer.bind(true), "uit": _peer.bind(false),
	"lijn": lijn, "lat": lat, "vaar": vaar, "pas": pas, "bon": bon, "weer": weer, "stuur": stuur, "den": den,
	"reus": Hoe.groot, "zie": Doen.kijk, "eet": Doen.hap, "geur": Doen.ruik, "dut": Doen.slaap, "speel": Doen.spelen, "lopen": Doen.loop, "zeer": Man.pijn, "lees": Wie.lezen, "oud": Wie.opa}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

const M := Vector3(0, 24, 8)
const BIET := [Color("#E9A6BC"), Color("#CB6A92"), Color("#A9446F"), Color("#863259"), Color("#66294A"), Color("#4C2340")]

static func voet() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-60)
	var h := R.HUID
	# een blote voet, de tenen naar ons toe, met een broekspijp
	k.bol(V(-13, 6.6, 0), V(8.4, 7.4, 8.0), h, 1)
	k.slang([V(-12, 8, 0), V(0, 8, 0), V(12, 5.4, 0.6)], [8.0, 9.0, 9.4], h, 1, 3.0)
	k.slang([V(-10, 10, 0), V(-11, 22, 0), V(-11, 33, 0)], [8.0, 6.8, 7.4], h, 1, 4.0)
	k.doos(V(0, -5, 0), V(60, 5, 40), h, 3, 0.1).weg = true
	var n := 1
	for q: Array in [[14.0, 11.0, 2.9], [18.0, 6.6, 3.2], [20.6, 1.6, 3.5], [22.0, -4.0, 3.8], [21.4, -11.0, 5.4]]:
		k.groep = n
		n += 1
		k.slang([V(q[0] - 8.0, q[2] + 1.0, q[1] * 0.85), V(q[0], q[2], q[1])], [q[2] * 0.95, q[2]], h, 1, 1.0)
		k.vlek(V(q[0] + q[2] * 0.45, q[2] * 1.75, q[1]), V(q[2] * 0.66, q[2] * 0.6, q[2] * 0.6), P.ROZE, 0)
	k.groep = n
	k.bus(V(-11, 38, 0), 7.0, 10.0, 9.4, P.BLAUW, 3, 2.0)
	k.groep = n + 1
	k.bus(V(-11, 32.4, 0), 2.0, 10.8, 10.6, P.BLAUW, 2, 1.0)
	return k.plaat()

static func kies() -> Object:
	var k := Klei.new()
	k.stel(V(0, 1, 0), V(-16, -14, 0))
	var w := R.WIT
	# breed, met drie wortels en vier knobbels, en een gaatje
	for q: Array in [[-9.4, 4.0], [9.4, 4.0], [1.0, -6.0]]: k.slang([V(q[0] * 0.8, 20, q[1]), V(q[0], 10, q[1]), V(q[0] * 0.92, 2.6, q[1])], [7.4, 5.0, 2.2], w, 1, 2.0)
	k.bol(V(0, 27, 0), V(18, 11.4, 13), w, 1, 3.0).glans = 2.0
	for x: float in [-9.4, 9.4]: for z: float in [-6.0, 6.0]: k.bol(V(x, 34, z), V(8.4, 6.6, 7.0), w, 1, 3.0)
	k.vlek(V(1, 35, 9), V(6.4, 5.4, 6.0), R.BRUIN, 1)
	k.vlek(V(1, 35, 9), V(4.6, 3.8, 6.0), R.BRUIN, 4)
	return k.plaat()

static func biet() -> Object:
	var k := Klei.new()
	k.bol(V(0, 17, 0), V(15.4, 14, 15), BIET, 2).verf = func(l: Vector3) -> Variant: return 1 if l.y > 5.0 and fposmod(l.y, 3.4) < 0.9 else null
	k.vormen[-1].glans = 1.0
	k.slang([V(0, 6, 0), V(0, 1, 1), V(4, -1, 3)], [5.4, 1.9, 0.6], BIET, 3, 3.0)
	var n := 1
	for q: Array in [[-15, 46, -2, 9.0], [15, 45, -2, 9.0], [0, 53, -3, 10.0], [-7, 43, 7, 8.0], [8, 42, 7, 8.0]]:
		k.groep = n
		k.slang([V(0, 28, 0), V(q[0] * 0.5, 36, q[2] * 0.6)], 1.7, BIET, 1)
		k.groep = n + 1
		n += 2
		R.blad(k, V(q[0] * 0.4, 34, q[2] * 0.5), V(q[0], q[1], q[2]), q[3], R.GROEN, 2 if n % 4 == 1 else 3, V(0, 0.4, 0.9))
		k.vormen[-1].verf = func(l: Vector3) -> Variant: return [BIET, 1] if absf(l.z) < 0.6 or absf(absf(l.z) - fposmod(l.x, 4.0) * 1.2) < 0.4 and absf(l.z) < 2.6 else null
	return k.plaat()

static func bok() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-24)
	var v := R.BRUIN
	for q: Array in [[-13, -5], [8, -5]]:
		k.staf(V(q[0], 13, q[1]), V(q[0], 3, q[1]), 3.0, 2.4, v, 4)
		k.bus(V(q[0], 1.6, q[1]), 1.6, 2.6, 2.9, R.INKT, 3, 0.4)
	k.groep = 1
	k.slang([V(-13, 19, 0), V(0, 18.6, 0), V(9, 20, 0)], [8.6, 9.0, 8.6], v, 2, 2.0)
	k.vlek(V(-1, 10, 5), V(17, 5, 9), P.PLEISTER, 2)
	k.slang([V(-19, 23, 0), V(-24, 30, 0)], [3.0, 1.6], v, 3, 1.0)
	k.slang([V(9, 22, 0), V(15, 32, 1)], [7.6, 6.0], v, 2, 3.0)
	for q: Array in [[-13, 6], [8, 6]]:
		k.groep = 2
		k.staf(V(q[0], 12, q[1]), V(q[0], 3, q[1]), 3.2, 2.5, v, 3, 0.6)
		k.groep = 3
		k.bus(V(q[0], 1.6, q[1]), 1.6, 2.7, 3.0, R.INKT, 3, 0.4)
	var m := V(17, 36, 3)
	for s: float in [-1.0, 1.0]:
		# horens, achterover gebogen
		k.groep = 4 if s < 0 else 9
		k.slang(Klei.bocht([m + V(-1, 5, s * 3.4), m + V(-2, 14, s * 4.4), m + V(-8, 21, s * 6.0), m + V(-17, 21, s * 7.4)], 3), [3.0, 3.0, 2.9, 2.8, 2.6, 2.4, 2.1, 1.8, 1.4, 0.8], P.ZAND, 3, 0.2)
		var nr := 0
		for w in k.vormen: if w.g == k.groep:
			w.toon = 3 + nr % 2
			w.los = true
			nr += 1
		k.groep = 5 if s < 0 else 8
		k.slang([m + V(-4, 2.4, s * 6.0), m + V(-8, 0.4, s * 11.0)], [2.6, 1.6], v, 3)
	k.groep = 6
	k.bol(m, V(8.0, 7.6, 7.2), v, 1)
	k.bol(m + V(6.0, -3.4, 2.0), V(5.8, 4.6, 5.0), P.PLEISTER, 1, 1.6)
	k.groep = 7
	k.slang([m + V(6.0, -7.4, 3.6), m + V(6.4, -12, 4.0), m + V(5.4, -17, 4.0)], [3.2, 2.5, 0.7], P.PLEISTER, 3, 1.0)
	k.kijk(m, -0.6, 1.6, 4)
	k.kijk(m, 7.0, 1.6, 4)
	k.op(m, 5.0, -4.4, ["X.X"], {"X": v[5]})
	k.op(m, 5.0, -6.6, ["X..X", ".XX."], {"X": v[5]})
	return k.plaat()

static func dam() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-45)
	# een dam van takken: erachter een meertje, ervoor nog maar een straaltje
	Wie._grond(k, func(l: Vector3) -> Variant:
		if l.x < 2.0 and Vector2((l.x + 8.0) * 1.0, l.z * 0.74).length() < 12.0: return [P.WATER, 2 if fposmod(l.x + l.z * 0.3, 7.0) > 1.0 else 0]
		if l.x >= 2.0 and absf(l.z - 2.0 * sin(l.x * 0.4)) < 1.8: return [P.WATER, 1]
		return null, 21.0, 19.0)
	var n := 1
	for q: Array in [[4.4, 8.6, -15, 16, 2.7, 3], [-0.4, 9.0, -14, 16, 2.5, 4], [3.0, 13.0, -14, 14, 2.6, 2], [-0.4, 13.6, -13, 13, 2.3, 3], [1.6, 17.0, -12, 11, 2.4, 4]]:
		k.groep = n
		n += 1
		k.staf(V(q[0], q[1], q[2]), V(q[0] + 0.8, q[1] + 0.6, q[3]), q[4], q[4] * 0.9, P.HOUT, q[5])
	for q: Array in [[6.4, -5, 4.0], [6.8, 4, -3.0], [6.4, 11, 2.0]]:
		k.groep = n
		n += 1
		k.staf(V(q[0] + 2.4, 6.6, q[1]), V(q[0] - 3.0, 20, q[1] + q[2]), 1.2, 1.0, R.BRUIN, 3)
	# en wie hem maakte
	var b := V(1.4, 17.4, -9.5)
	k.T = Transform3D(Basis.IDENTITY * 0.78, k.T * b - V(0, 16 * 0.78, 0))
	k.groep = n
	k.bol(V(0, 22, 0), V(6.6, 6.4, 6.0), R.BRUIN, 2)
	var m := V(0, 32, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = n + 1
		k.bol(m + V(s * 6.0, 7.0, -1), V(2.9, 2.9, 1.6), R.BRUIN, 3)
	k.groep = n + 2
	k.bol(m, V(7.4, 6.8, 6.4), R.BRUIN, 1)
	k.bol(m + V(0, -2.2, 4.6), V(4.2, 3.0, 3.0), R.BRUIN, 0, 1.0)
	k.op(m, -3.0, 1.4, ["XX", "XX"], {"X": Klei.OOG})
	k.op(m, 4.0, 1.4, ["XX", "XX"], {"X": Klei.OOG})
	k.op(m, 0.5, -1.0, ["XXX"], {"X": R.INKT[5]})
	k.op(m, 0.5, -3.6, ["wXw", "wXw"], {"X": R.BRUIN[3], "w": Color.WHITE})
	return k.plaat()

static func hak() -> Object:
	var k := Klei.new()
	k.stel(V(-1, 1, 0), V(0, -26, 0))
	var r := R.ROOD
	# een schoen met een hoge hak; de hak is goud
	k.plank(Klei.rondom([[-18, 15], [-12, 12], [-2, 6.4], [8, 1.4], [18, 0.4], [24, 1.4], [23.4, 5.4], [15, 8.4], [7, 11.0], [-2, 17.0], [-10, 24], [-18.6, 26.4], [-20, 21]], 3), 6.0, r, 2, 3.4).glans = 1.0
	k.bol(V(-5, 24, 0), V(12.4, 7.4, 4.2), R.BRUIN, 4, 0.0, V(0, 0, -36)).weg = true
	k.groep = 1
	k.slang([V(-15.4, 14, 0), V(-15.0, 7, 0), V(-15.4, 1.4, 0)], [4.4, 2.6, 2.0], R.GOUD, 2, 1.0)
	k.doos(V(-15, -2, 0), V(8, 2, 8), R.GOUD, 3, 0.1).weg = true
	k.groep = 2
	for s: float in [-1.0, 1.0]: k.bol(V(18, 8.4, s * 2.6), V(2.6, 2.0, 2.6), R.GOUD, 1)
	return k.plaat()

static func kaal() -> Object:
	var k := Klei.new()
	Voel._man(k, R.HUID, false)
	Doen._ogen(k, "neer")
	k.op(M, 0.5, -8.0, ["XX......XX", "..XXXXXX.."], {"X": R.INKT[4]})
	# geen haar te zien: zijn hoofd glimt, en de kam heeft niets te doen
	k.op(M, -7.0, 17.0, ["....w....", "....w....", "...www...", ".wwwwwww.", "...www...", "....w....", "....w...."], {"w": Color.WHITE})
	k.groep = 7
	k.stel(V(15, 49, 2), V(-10, 0, -24))
	k.doos(V(0, 2.4, 0), V(10.4, 2.2, 1.3), P.LILA, 3, 0.8)
	for i in 7: k.doos(V(-9.0 + i * 3.0, -2.4, 0), V(0.85, 3.4, 0.9), P.LILA, 3, 0.3)
	k.maat = 0.92
	return k.plaat()

static func kamer() -> Object:
	var k := Klei.new()
	k.maat = 0.84
	k.draai(-45)
	# een open kamertje: twee muren, een raam, een bed, een kastje en een kleed
	k.doos(V(0, 1.6, 0), V(21, 1.6, 21), P.HOUT, 2, 0.4).verf = R.planken(0, 5.2, 2)
	k.groep = 1
	k.doos(V(0, 20, -20), V(21, 18, 1.2), P.MINT, 1, 0.3).verf = func(l: Vector3) -> Variant:
		if l.y < -15.4: return [R.WIT, 2]
		var q := Vector2(l.x - 5.0, l.y - 3.0)
		if maxf(absf(q.x) - 7.4, absf(q.y) - 7.4) < 0.0:
			if maxf(absf(q.x) - 6.0, absf(q.y) - 6.0) > 0.0 or absf(q.x) < 0.7 or absf(q.y) < 0.7: return [R.WIT, 1]
			return [P.BLAUW, 1]
		return 1 if fposmod(l.x, 6.0) < 2.6 else null
	k.groep = 2
	k.doos(V(-20, 20, 0), V(1.2, 18, 21), P.MINT, 2, 0.3).verf = func(l: Vector3) -> Variant:
		if l.y < -15.4: return [R.WIT, 3]
		var q := Vector2(l.z - 6.0, l.y - 4.0)
		if maxf(absf(q.x) - 5.4, absf(q.y) - 4.4) < 0.0: return [R.GOUD, 3] if maxf(absf(q.x) - 4.2, absf(q.y) - 3.2) > 0.0 else [R.ORANJE, 1]
		return 1 if fposmod(l.z, 6.0) < 2.6 else null
	k.groep = 3
	k.doos(V(-9.4, 6, 5), V(8.4, 2.6, 13), P.HOUT, 3, 0.5)
	k.groep = 4
	k.doos(V(-9.4, 9.0, 8), V(8.8, 2.4, 10.4), P.BLAUW, 2, 1.2).verf = func(l: Vector3) -> Variant: return [R.GOUD, 1] if Vector2(fposmod(l.x + 4.0, 6.0) - 3.0, fposmod(l.z + 4.0, 6.0) - 3.0).length() < 1.3 else null
	k.groep = 5
	k.bol(V(-9.4, 10.4, -5.4), V(6.4, 2.6, 3.6), R.WIT, 1)
	k.groep = 6
	k.doos(V(-9.4, 9.4, -9.4), V(8.8, 6.4, 1.3), P.HOUT, 3, 0.6)
	k.groep = 7
	k.bus(V(9, 3.5, 6), 0.5, 8.4, 8.4, P.ROZE, 2, 0.3).verf = func(l: Vector3) -> int: return -1 if fposmod(Vector2(l.x, l.z).length(), 4.4) < 2.0 else 0
	k.groep = 8
	k.doos(V(13, 8, -14), V(5.4, 5.4, 4.0), P.HOUT, 2, 0.5).verf = func(l: Vector3) -> int: return 1 if absf(l.y) < 0.7 else 0
	k.groep = 9
	k.staf(V(13, 13, -14), V(13, 18, -14), 1.2, 1.0, R.METAAL, 3)
	k.groep = 10
	k.bus(V(13, 20.4, -14), 3.0, 5.0, 3.0, R.GOUD, 1, 0.6).vlak = true
	return k.plaat()

static func laan() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	k.draai(-45)
	# een weg met aan twee kanten een rij bomen
	Wie._grond(k, func(l: Vector3) -> Variant:
		if absf(l.x) < 7.0: return [P.ZAND, 3 if Ruis.punt(floori(l.x / 2.0), floori(l.z / 2.0), 5) < 0.18 or absf(l.x) > 6.2 else 2]
		return null, 20.0, 23.0)
	var n := 1
	for z: float in [-17.0, -1.0, 15.0]: for s: float in [-1.0, 1.0]:
		k.groep = n
		k.staf(V(s * 14.0, 6, z), V(s * 14.0, 16, z), 1.7, 1.4, P.HOUT, 4)
		k.groep = n + 1
		n += 2
		k.bol(V(s * 14.0, 21, z), V(5.0, 7.4, 5.0), P.LOOF, 2).verf = R.blaadjes(int(z + s * 4.0) + 40, 2.0)
	return k.plaat()

static func mos() -> Object:
	var k := Klei.new()
	# een dikke steen met een groene deken van mos
	var dek := func(l: Vector3) -> Variant:
		var rand := 1.0 + 3.0 * Ruis.vlek(l.x + 50.0, l.z + 30.0, 4.0, 3) + 2.0 * sin(l.x * 0.5)
		if l.y > rand: return [R.GROEN, 2 + (1 if Ruis.punt(floori(l.x / 1.6), floori(l.y / 1.4) * 31 + floori(l.z / 1.6), 4) > 0.62 else (0 if Ruis.punt(floori(l.x / 1.6), floori(l.y / 1.4) * 31 + floori(l.z / 1.6), 4) > 0.2 else -1))]
		return null
	k.bol(V(-3, 9, 0), V(20, 14, 14), P.STEEN, 3, 0.0, V(0, 0, 6)).verf = dek
	k.bol(V(12, 6, 4), V(11, 9, 10), P.STEEN, 3, 2.0).verf = dek
	k.doos(V(0, -20, 0), V(60, 20, 60), P.STEEN, 4, 0.1).weg = true
	# kussentjes bovenop, en twee kleine paddenstoeltjes
	for q: Array in [[-12, 20, 2, 5.0], [-3, 23, 0, 6.0], [6, 19, 1, 5.0]]: k.bol(V(q[0], q[1], q[2]), V(q[3] * 1.3, q[3] * 0.7, q[3]), R.GROEN, 2, 3.0).verf = R.blaadjes(int(q[0]) + 30, 1.6)
	for q: Array in [[-5, 26, 3, 1.0], [2, 25, 4, 0.7]]:
		k.groep = 2 if q[3] == 1.0 else 4
		k.staf(V(q[0], q[1], q[2]), V(q[0], q[1] + 7.0 * q[3], q[2]), 1.4, 1.2, R.WIT, 1)
		k.groep += 1
		k.bol(V(q[0], q[1] + 7.6 * q[3], q[2]), V(4.6, 3.4, 4.6) * q[3], R.ORANJE, 2)
	return k.plaat()

static func nek() -> Object:
	var k := Klei.new()
	k.maat = 0.84
	var g := R.GOUD
	var vlekken := func(l: Vector3) -> Variant:
		var r := floori(l.y / 6.4)
		var q := Vector2(fposmod(atan2(l.z, l.x) * 5.4 + (r % 2) * 4.0, 8.4) - 4.2, fposmod(l.y, 6.4) - 3.2)
		return [R.ORANJE, 4] if maxf(absf(q.x), absf(q.y) * 1.1) < 2.5 else null
	# een giraf: vooral heel veel nek
	k.groep = 1
	k.bol(V(-9, 4, 0), V(15, 10, 9.4), g, 2).verf = vlekken
	k.doos(V(0, -10, 0), V(50, 10, 40), g, 3, 0.1).weg = true
	k.slang([V(-5, 6, 0), V(0, 28, 0), V(3, 54, 0)], [8.4, 6.4, 5.0], g, 1, 3.0)
	for w in k.vormen.slice(-2): w.verf = vlekken
	k.groep = 2
	k.slang([V(-9, 14, -1), V(-6.4, 30, -1), V(-2.4, 56, -1)], [2.4, 2.2, 2.0], R.ORANJE, 4)
	var m := V(5, 60, 3)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.staf(m + V(-2 + s * 3.0, 5, -1), m + V(-2 + s * 3.6, 11, -1), 1.3, 1.3, R.ORANJE, 3)
		k.bol(m + V(-2 + s * 3.6, 12.4, -1), V(2.1, 2.0, 2.0), R.BRUIN, 4)
		k.groep = 4
		k.slang([m + V(s * 6.0 - 1.0, 2, -1), m + V(s * 11.0 - 1.0, 4.4, -1)], [2.5, 1.3], g, 2)
	k.groep = 5
	k.bol(m, V(7.0, 6.8, 6.4), g, 1)
	k.bol(m + V(3.4, -3.8, 4.0), V(5.6, 4.2, 4.6), P.PLEISTER, 1, 1.4)
	k.kijk(m, -2.0, 1.6, 4)
	k.kijk(m, 5.0, 1.6, 4)
	k.op(m, 3.4, -3.0, ["X..X"], {"X": R.BRUIN[4]})
	k.op(m, 3.4, -5.6, ["X..X", ".XX."], {"X": R.BRUIN[4]})
	return k.plaat()

static func vrouw() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	var m := V(0, 41, 1)
	# het mannetje heeft een vrouw: lang haar en een jurk
	k.groep = 9
	for s: float in [-1.0, 1.0]: k.slang([m + V(s * 8.0, 6, -3), m + V(s * 12.4, -4, -2), m + V(s * 12.0, -14, -1)], [6.0, 5.4, 3.6], R.BRUIN, 3, 1.0)
	Doen._fig(k, V(0, 18, 0), V(0, 25, 0), m, [[V(-4, 9, 1), V(-4.4, 3, 1)], [V(4, 9, 1), V(4.4, 3, 1)]], [[V(-14, 26, 2), V(-18, 36, 3)], [V(13, 19, 2), V(12, 12, 4)]], V(0, 0, 1), P.LILA)
	for w in k.vormen: if w.g in [1, 2] and w.rij == P.BLAUW: w.rij = R.HUID
	for w in k.vormen: if w.g in [1, 2] and w.rij == R.HUID: w.toon = 1
	k._op = k._op.filter(func(o: Dictionary) -> bool: return o["wat"] != "lijn")
	k.groep = 3
	k.bus(V(0, 14.6, 0), 6.4, 7.0, 12.4, P.LILA, 2, 1.6, V(180, 0, 0)).verf = func(l: Vector3) -> Variant: return [R.GOUD, 1] if absf(absf(l.y) - 4.4) < 0.8 and l.y < 0.0 else null
	k.groep = 10
	k.bol(m + V(0, 5.4, -1.4), V(12.0, 8.6, 9.6), R.BRUIN, 3)
	k.bol(m + V(0, -3.4, 8), V(9.6, 10.6, 9.0), R.BRUIN, 3).weg = true
	Doen._snoet(k, m, ["X....X", ".XXXX."])
	return k.plaat()

static func rug() -> Object:
	var k := Klei.new()
	var h := R.HUID
	# van achteren: een blote rug met een streep in het midden
	k.groep = 1
	k.bus(V(0, 5, 0), 5.4, 13.0, 13.4, P.BLAUW, 4, 2.4)
	k.groep = 2
	k.bus(V(0, 9.6, 0), 1.6, 13.4, 13.6, R.BRUIN, 4, 0.6)
	k.groep = 3
	k.bol(V(0, 21, 0), V(14.6, 15, 9.4), h, 1)
	for s: float in [-1.0, 1.0]: k.bol(V(s * 11.4, 30, 0), V(7.0, 6.0, 6.4), h, 1, 3.0)
	for s: float in [-1.0, 1.0]:
		k.groep = 4 if s < 0 else 5
		k.slang([V(s * 17.4, 29, 0), V(s * 21.4, 18, 2), V(s * 19, 8, 4)], [5.0, 4.2, 3.4], h, 1, 1.0)
		k.bol(V(s * 18.6, 5.4, 4.6), V(3.8, 3.8, 3.4), h, 1)
	k.groep = 6
	k.bol(V(0, 45, 0), V(10.6, 11, 9.4), h, 1)
	for s: float in [-1.0, 1.0]: k.bol(V(s * 10.8, 45, -1), V(2.3, 3.2, 1.9), h, 2)
	for q: Array in [[-2, 4], [0, 5.4], [2.4, 4]]: k.lijn(V(q[0] * 0.5, 56, 0), V(q[0] * 1.5, 56 + q[1], 0), R.BRUIN[4])
	var q0 := V(0, 24, 8)
	k.op(q0, 0.5, -2.0, ["X", "X", "X", "X", "X", "X", "X", "X", "X", "X", "X", "X"], {"X": h[3]})
	k.op(q0, -6.0, 3.0, ["X...", "X...", ".X..", "..XX"], {"X": h[3]})
	k.op(q0, 7.0, 3.0, ["...X", "...X", "..X.", "XX.."], {"X": h[3]})
	return k.plaat()

static func sik() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	Doen._man(k)
	Doen._ogen(k, "open", 8.0)
	k.op(M, 0.5, -5.4, ["X....X", ".XXXX."], {"X": R.INKT[4]})
	# een puntbaardje
	k.groep = 6
	k.plank(Klei.rondom([[-7.0, 11.0], [-6.4, 4.0], [-3.0, -3.0], [1.4, -9.4], [3.4, -2.0], [6.0, 4.0], [7.0, 11.0], [0, 8.4]], 3), 2.4, R.BRUIN, 3, 2.0, V(0, 5.6, 11)).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x * (1.0 - l.y * 0.03) + 20.0, 3.2) < 1.0 else 0
	return k.plaat()

static func vel() -> Object:
	var k := Klei.new()
	k.stel(V(0, 23, 0), V(-20, -18, 5))
	# een leeg vel papier, een hoekje krult om
	k.plank([[-16, -21], [-16, 21], [16, 21], [16, -12], [7, -21]], 0.7, R.WIT, 1, 0.3)
	k.groep = 1
	k.plank([[7, -21], [6.0, -11.4], [16, -12]], 0.9, P.PLEISTER, 2, 0.4, V(0, 0, 1.4))
	return k.plaat()

static func vijl() -> Object:
	var k := Klei.new()
	k.stel(V(0, 14, 0), V(-24, 8, 36))
	# een vijl: ruw ijzer en een houten handvat
	k.plank([[-8, -3.6], [-8, 3.6], [26, 3.2], [30, 1.0], [30, -1.0], [26, -3.2]], 1.6, R.METAAL, 2, 0.5).verf = func(l: Vector3) -> int: return 2 if fposmod(l.x + l.y, 3.0) < 1.0 or fposmod(l.x - l.y, 3.0) < 1.0 else 0
	k.groep = 1
	k.bus(V(-9, 0, 0), 1.6, 3.4, 3.4, R.GOUD, 3, 0.5, V(0, 0, 90))
	k.groep = 2
	k.slang([V(-11, 0, 0), V(-19, 0, 0), V(-27, 0, 0)], [3.2, 4.6, 3.9], R.ORANJE, 3, 1.0)
	return k.plaat()

static func voer() -> Object:
	var k := Klei.new()
	var b := P.BLAUW
	# een bak brokjes, met een botje op de bak
	k.groep = 1
	k.bus(V(0, 6.4, 0), 6.4, 17.0, 21.4, b, 3, 1.4)
	k.bus(V(0, 12.4, 0), 4.0, 16.4, 16.4, b, 4, 0.4).weg = true
	k.op(V(0, 6, 19), 0.5, -1.0, [".ww....ww.", "wwwwwwwwww", "wwwwwwwwww", ".ww....ww."], {"w": R.WIT[0]})
	var n := 2
	for q: Array in [[0, 13, -2, 7.0], [-9, 11, 2, 5.0], [8, 11, 3, 5.0], [0, 12, 8, 5.0]]: k.bol(V(q[0], q[1], q[2]), V(q[3] * 1.3, q[3] * 0.6, q[3]), R.BRUIN, 4, 2.0)
	for i in 15:
		var h := TAU * i * 0.382
		var r := sqrt(i / 15.0) * 13.4
		k.groep = n
		n += 1
		k.bus(V(cos(h) * r, 18.4 - r * 0.26, sin(h) * r), 1.4, 2.9, 2.9, R.BRUIN, 2 + i % 2, 0.9, V(sin(h) * 40.0, i * 50.0, cos(h) * 40.0))
	for q: Array in [[-25, 9], [25, 7], [20, 15]]:
		k.groep = n
		n += 1
		k.bol(V(q[0], 1.5, q[1]), V(2.8, 1.6, 2.6), R.BRUIN, 2)
	return k.plaat()

static func wak() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	k.draai(-45)
	# een stuk ijs met een gat erin, barsten, en een rob die even kijkt
	k.doos(V(0, 3.4, 0), V(21, 3.4, 21), P.WATER, 1, 0.9).verf = func(l: Vector3) -> Variant:
		if l.y < 2.2: return [P.WATER, 2 if l.y > -0.6 else 4]
		var q := Vector2(l.x - 1.0, l.z - 1.0)
		var h := q.angle()
		var r := q.length()
		var g := 13.4 + 1.2 * sin(h * 5.0) + 0.9 * sin(h * 8.0 + 1.0)
		if r < g - 1.6: return [P.BLAUW, 4]
		if r < g: return [P.BLAUW, 5]
		if r < g + 1.5: return [R.WIT, 0]
		for i in 5:                                          # barsten, met een knik
			var w := TAU * i / 5.0 + 0.45 + (0.10 if r > 19.0 else 0.0) * (1.0 if i % 2 == 0 else -1.0)
			if absf(wrapf(h - w, -PI, PI)) * r < 0.95: return [P.BLAUW, 3]
		if Ruis.vlek(l.x + 40.0, l.z + 40.0, 5.0, 4) > 0.60: return [R.WIT, 1]
		return [P.WATER, 0] if Ruis.punt(floori((l.x + l.z) / 5.0), floori((l.x - l.z) / 1.4), 3) < 0.2 else null
	k.T = Transform3D(Basis.IDENTITY * 0.86, V(0, 1.0, 0))
	k.groep = 1
	k.bol(V(0, 9, 1), V(8.2, 7.0, 7.0), P.STEEN, 3)
	var m := V(0, 18, 2)
	k.bol(m, V(8.4, 7.8, 7.6), P.STEEN, 3, 2.0)
	k.bol(m + V(0, -2.4, 5.4), V(4.9, 3.5, 3.6), R.WIT, 2, 1.0)
	k.doos(V(0, -3.4, 0), V(20, 10, 20), P.STEEN, 2, 0.1).weg = true
	k.kijk(m, -4.0, 1.6, 4)
	k.kijk(m, 5.0, 1.6, 4)
	k.op(m, 0.5, -2.0, ["XXX", ".X."], {"X": R.INKT[4]})
	k.op(m, 0.5, -4.6, ["X.X", ".X."], {"X": P.STEEN[5]})
	return k.plaat()

static func zaad() -> Object:
	var k := Klei.new()
	k.stel(V(-6, 21, -3), V(-14, -16, 7))
	# een zakje met een zonnebloem erop, en zaadjes ernaast
	k.plank([[-12, -18], [-12.6, 17], [12.6, 17], [12, -18]], 2.6, P.PLEISTER, 1, 1.2).verf = func(l: Vector3) -> Variant:
		if l.y > 12.0: return [R.GROEN, 3]
		if l.z < 1.4: return null
		var q := Vector2(l.x, l.y - 1.4)
		if q.length() < 3.4: return [R.BRUIN, 3]
		if q.length() < 7.0 + 1.0 * sin(q.angle() * 9.0): return [R.GOUD, 2]
		if absf(l.x) < 0.9 and l.y < 0.0 and l.y > -14.0: return [R.GROEN, 3]
		if l.y < -8.0 and l.y > -12.0 and absf(l.x) < 6.0 and absf(absf(l.x) - 3.4) < 2.4 - absf(l.y + 10.0): return [R.GROEN, 2]
		return null
	k.T = Transform3D.IDENTITY
	var n := 1
	for q: Array in [[11, 20, 30], [21, 14, -40], [13, 6, 70], [23, 3, 20], [1, 24, -30], [21, 25, 60]]:
		k.groep = n
		n += 1
		var w := Vector2.from_angle(deg_to_rad(q[2]))
		k.slang([V(q[0] - w.x * 2.0, 1.9, q[1] - w.y * 2.0), V(q[0] + w.x * 2.6, 1.5, q[1] + w.y * 2.6)], [2.4, 0.9], R.BRUIN, 4, 1.0)
		k.vlek(V(q[0] - w.x * 1.0, 4.2, q[1] - w.y * 1.0), V(1.5, 1.4, 1.2), R.BRUIN, 1)
	return k.plaat()

static func zuur() -> Object:
	var k := Klei.new()
	Doen._man(k)
	# een hap citroen: alles trekt samen
	for s: float in [-1.0, 1.0]:
		k.op(M, s * 7.0 + 0.5, 6.4, ["XX...", "..XX.", "....X", "..XX.", "XX..."] if s < 0 else ["...XX", ".XX..", "X....", ".XX..", "...XX"], {"X": Klei.OOG})
		k.op(M, s * 7.4 + 0.5, 12.4, ["X....", ".XX..", "...XX"] if s < 0 else ["....X", "..XX.", "XX..."], {"X": R.BRUIN[4]})
	k.op(M, 0.5, -7.4, [".X.XX.X.", "..XXXX..", ".XXrrXX.", "..XXXX..", ".X.XX.X."], {"X": R.INKT[4], "r": P.ROZE[3]})
	k.groep = 7
	k.bol(V(20, 9, 12), V(9.0, 9.4, 7.0), R.GOUD, 2)
	k.doos(V(20, 9, 24), V(20, 20, 10.4), R.GOUD, 1, 0.1).weg = true
	k.groep = 8
	k.bus(V(20, 9, 13.4), 0.7, 8.4, 8.4, P.GEEL, 0, 0.3, V(90, 0, 0)).verf = func(l: Vector3) -> Variant:
		var q := Vector2(l.x, l.z)
		if q.length() > 7.0 or q.length() < 1.2: return [R.WIT, 1]
		return [R.WIT, 1] if absf(fposmod(q.angle() / TAU * 8.0, 1.0) - 0.5) * q.length() * 0.78 > q.length() * 0.39 - 0.7 else [P.GEEL, 2]
	k.maat = 0.95
	return k.plaat()

static func zoet() -> Object:
	var k := Klei.new()
	Doen._man(k)
	Doen._ogen(k, "blij")
	k.op(M, -2.5, -8.0, ["X......X", "XXXXXXXX", ".XrrrrX.", "..XXXX.."], {"X": R.INKT[4], "r": P.ROZE[3]})
	# een grote lolly
	k.groep = 7
	k.staf(V(21, -1, 12), V(20, 12, 12), 1.3, 1.3, R.WIT, 2)
	k.groep = 8
	k.bus(V(19, 20, 12), 1.9, 10.4, 10.4, P.ROZE, 2, 1.4, V(84, 0, 0)).verf = func(l: Vector3) -> Variant:
		var q := Vector2(l.x, l.z)
		return [R.WIT, 1] if fposmod(q.length() / 5.2 - q.angle() / TAU, 1.0) < 0.42 else null
	k.groep = 9
	k.bol(V(21, 1.4, 13), V(4.6, 4.4, 3.8), R.HUID, 1)
	k.maat = 0.95
	return k.plaat()

static func heet() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	Voel._man(k, Voel.ROOD_HUID)
	for s: float in [-1.0, 1.0]: k.op(M, s * 7.4 + 0.5, 8.0, [".wwww.", "wwwwww", "wwXXww", "wwXXww", ".wwww."], {"X": Klei.OOG, "w": Color.WHITE})
	# een hete peper: er komt vuur uit zijn mond
	k.op(M, 0.5, -6.6, [".XXXXXXXX.", "XXXXXXXXXX", "XXXXXXXXXX", "XXXXXXXXXX", ".XXXXXXXX."], {"X": R.INKT[4]})
	var n := 7
	for q: Array in [[R.ROOD, 2, 7.0, 1.0], [R.ORANJE, 2, 5.0, 0.84], [R.GOUD, 1, 3.0, 0.66]]:
		k.groep = n
		var z := 13.0 + (n - 7) * 3.4
		n += 1
		k.slang([V(0, 16, z - 2), V(0, 9, z + 2), V(-1, 3, z + 3)], [q[2] * 0.55, q[2], q[2] * 0.9], q[0], q[1], 2.0)
		for s: float in [-1.0, 0.0, 1.0]: k.slang([V(s * q[2] * 0.7, 5, z + 3), V(s * q[2] * 1.3, 5 - 11.0 * q[3] + absf(s) * 3.0, z + 4)], [q[2] * 0.55, 0.5], q[0], q[1], 1.4)
	for w in k.vormen: if w.g >= 7:
		w.vlak = true
		w.los = true
	for s: float in [-1.0, 1.0]: k.pix(V(s * 23, 42, 0), ["..w", ".w.", "w..", ".w.", "..w"], {"w": R.ROOD[1]}, true)
	k.groep = 12
	k.slang([V(20, 20, 12), V(22, 12, 12), V(19, 5, 12)], [4.0, 3.2, 0.8], R.ROOD, 2, 1.0)
	k.groep = 13
	k.slang([V(20, 23, 12), V(22, 28, 12)], [1.9, 1.2], R.GROEN, 3)
	return k.plaat()

static func lui() -> Object:
	var k := Klei.new()
	k.maat = 0.85
	# in een hangmat, met een hoed over zijn ogen
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 27, 0, -3), V(s * 27, 36, -3), 2.4, 2.1, P.HOUT, 4)
	k.groep = 2
	k.plank(Klei.rondom([[-27, 31], [-17, 20.4], [0, 15], [17, 20.4], [27, 31], [18, 14], [0, 6.4], [-18, 14]], 3), 6.4, P.MINT, 3, 1.4).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.x + 1.5, 7.0) < 2.6 else null
	k.groep = 3
	k.slang([V(-5, 20, 1), V(6, 18.4, 1), V(15, 21, 1)], [6.0, 5.4, 3.9], P.BLAUW, 4, 1.0)
	k.groep = 4
	k.slang([V(-8, 21, 1), V(0, 20, 1)], [6.4, 6.6], R.TRUI, 2, 1.0)
	k.groep = 5
	k.bol(V(19, 25.4, 3), V(3.0, 4.9, 3.0), R.BRUIN, 4)
	k.bol(V(16, 26.4, -2), V(3.0, 4.9, 3.0), R.BRUIN, 4)
	var m := V(-14, 28, 3)
	k.groep = 6
	k.bol(m, V(8.6, 8.0, 7.6), R.HUID, 1)
	k.op(m, 3.0, -4.6, ["X...X", ".XXX."], {"X": R.INKT[4]})
	k.groep = 7
	k.stel(m + V(-1.4, 4.0, 5.0), V(46, 0, 14))
	k.bus(V(0, 0, 0), 0.8, 10.4, 10.4, R.GOUD, 2, 0.5)
	k.groep = 8
	k.bus(V(0, 3.0, 0), 2.6, 5.8, 6.4, R.GOUD, 2, 1.2)
	k.T = Transform3D.IDENTITY
	k.groep = 9
	k.slang([V(-3, 20, 7), V(0, 11, 9), V(-1, 5, 9)], [2.9, 2.6, 2.3], R.TRUI, 2, 0.5)
	k.bol(V(-1, 2.9, 9), V(2.7, 2.9, 2.6), R.HUID, 1)
	return k.plaat()

static func _peer(aan_: bool) -> Object:
	var k := Klei.new()
	# dezelfde lamp: hij brandt, of hij is uit
	var g: Array = R.GOUD if aan_ else P.STEEN
	k.groep = 1
	for i in 3: k.bus(V(0, 5.4 + i * 3.2, 0), 1.9, 6.4, 6.4, R.METAAL, 2 + i % 2, 1.2)
	k.bol(V(0, 2.6, 0), V(3.4, 2.4, 3.4), R.INKT, 3)
	k.groep = 2
	k.bus(V(0, 17, 0), 4.4, 11.0, 6.8, g, 1 if aan_ else 1, 1.0)
	k.bol(V(0, 30, 0), V(14, 14, 14), g, 1 if aan_ else 1, 4.0).glans = 2.0
	if aan_: for w in k.vormen: if w.g == 2: w.vlak = true
	k.op(V(0, 27, 14), 0.5, -2.0, ["X.X.X.X", "X.X.X.X", "XXX.XXX", ".X...X.", ".X...X.", ".X...X."], {"X": R.ORANJE[2] if aan_ else P.STEEN[4]})
	k.op(V(0, 30, 14), -6.0, 9.0, [".ww", "ww.", "w.."], {"w": Color.WHITE})
	if aan_:
		for i in 7:
			var h := deg_to_rad(-30.0 + i * 40.0)
			for r in 6: k.pix(V(cos(h) * (19.0 + r), 30 + sin(h) * (19.0 + r), 0), ["XX", "XX"], {"X": R.GOUD[2]}, true)
	return k.plaat()

static func lijn() -> Object:
	var k := Klei.new()
	# een potlood trekt een kronkelende lijn
	k.groep = 1
	k.slang(Klei.bocht([V(-27, 0.8, 14), V(-20, 0.8, 0), V(-12, 0.8, 16), V(-4, 0.8, 2), V(3, 0.8, 16), V(8, 0.8, 8)], 6), 1.2, P.BLAUW, 4, 0.2)
	for w in k.vormen: w.los = true
	var a := V(8, 1, 8)
	var d := V(0.40, 0.90, -0.16).normalized()
	k.groep = 2
	k.staf(a, a + d * 8.0, 0.5, 3.6, P.ZAND, 2).verf = func(_l: Vector3) -> Variant: return null
	k.groep = 3
	k.staf(a, a + d * 2.4, 0.9, 1.5, P.BLAUW, 4)
	k.groep = 4
	k.staf(a + d * 9.0, a + d * 36.0, 3.7, 3.7, P.BLAUW, 3)
	k.groep = 5
	k.staf(a + d * 37.0, a + d * 39.0, 3.8, 3.8, R.METAAL, 2)
	k.groep = 6
	k.staf(a + d * 41.0, a + d * 43.0, 3.6, 3.4, P.ROZE, 2)
	return k.plaat()

static func lat() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.stel(V(0, 15, 0), V(-34, 6, 27))
	# een houten lat met streepjes
	k.doos(V(0, 0, 0), V(30, 5.4, 1.3), P.HOUT, 1, 0.5).verf = func(l: Vector3) -> Variant:
		if l.z < 0.6: return 1
		var i := floori((l.x + 29.0) / 3.0)
		if fposmod(l.x + 29.0, 3.0) < 0.95 and l.y > (0.0 if i % 5 == 0 else 2.6): return [R.BRUIN, 4]
		if Vector2(l.x - 25.0, l.y + 1.0).length() < 1.5: return [R.BRUIN, 5]
		return null
	return k.plaat()

static func vaar() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	# een zeilbootje op het water, met het mannetje erin
	k.bus(V(0, 1, 2), 1.0, 28, 28, P.WATER, 3, 0.6).verf = func(l: Vector3) -> int:
		var r := Vector2((l.x + 1.0) * 0.8, l.z * 1.2).length()
		return -2 if absf(r - 20.0) < 0.7 or absf(r - 16.0) < 0.5 and l.x < 0.0 else 0
	k.draai(-14)
	k.groep = 1
	k.plank(Klei.rondom([[-19, 12], [-15, 3], [-9, 0], [10, 0], [17, 4], [23, 13], [4, 10.6]], 3), 7.0, R.ROOD, 2, 3.0).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if l.y > 8.0 and l.y < 10.0 and l.z > 2.0 else null
	k.groep = 2
	k.staf(V(3, 9, 0), V(3, 56, 0), 1.2, 1.0, P.HOUT, 4)
	k.groep = 3
	k.plank([[5, 15], [5, 53], [24, 17]], 0.9, R.WIT, 1, 0.5, V(0, 0, 0)).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 2] if l.y > 24.0 and l.y < 30.0 else null
	k.groep = 4
	k.plank([[1, 17], [1, 50], [-10, 18]], 0.9, R.WIT, 2, 0.5)
	k.groep = 5
	k.plank([[3, 60], [3, 55], [-6, 57.4]], 0.7, R.GOUD, 2, 0.3)
	k.groep = 6
	k.bol(V(-9, 13, 5), V(5.0, 6.0, 4.4), P.LILA, 2)
	var m := V(-9, 24, 6)
	Hoe._kopje(k, m, 0.62, 7)
	k.op(m, -2.6, 0.6, ["X", "X"], {"X": Klei.OOG})
	k.op(m, 3.6, 0.6, ["X", "X"], {"X": Klei.OOG})
	k.op(m, 0.5, -3.4, ["X..X", ".XX."], {"X": R.INKT[4]})
	return k.plaat()

static func pas() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-22, -16, 7))
	# een kaartje met een foto en streepjes
	k.doos(V(0, 0, 0), V(25, 15.4, 1.2), P.BLAUW, 1, 1.0).verf = func(l: Vector3) -> Variant:
		if l.z < 0.5: return 2
		if l.y > 9.4: return [P.BLAUW, 4]
		var q := Vector2(l.x + 13.0, l.y + 3.0)
		if absf(q.x) < 8.4 and absf(q.y) < 9.4:
			if absf(q.x) > 7.4 or absf(q.y) > 8.4: return [R.WIT, 0]
			if Vector2(q.x, q.y - 1.0).length() < 5.0:
				if Vector2(absf(q.x) - 2.0, q.y - 1.6).length() < 0.9: return [R.INKT, 4]
				return [R.INKT, 3] if absf(q.y + 1.4) < 0.5 and absf(q.x) < 1.6 else [R.HUID, 1]
			if q.y < -4.0 and absf(q.x) < 5.6: return [R.ROOD, 2]
			return [R.GOUD, 1]
		if l.x > -1.0 and l.x < (21.0 if l.y > -4.0 else 13.0):
			for y: float in [5.0, 0.0, -5.0, -10.0]: if absf(l.y - y) < 0.9: return [P.BLAUW, 4]
		return null
	return k.plaat()

static func bon() -> Object:
	var k := Klei.new()
	k.stel(V(0, 27, 0), V(-12, -18, 4))
	# een lange kassabon met streepjes
	var om: Array = [[-12, 26], [12, 26]]
	for i in 7: om.append([12.0 - i * 4.0, -24.0 if i % 2 == 0 else -27.0])
	k.plank(om, 0.8, R.WIT, 1, 0.3).verf = func(l: Vector3) -> Variant:
		if l.z < 0.3: return null
		if l.y > 17.0 and l.y < 21.0 and absf(l.x) < 7.0: return [R.INKT, 2]
		if l.y < 13.0 and l.y > -14.0 and fposmod(l.y, 4.6) < 1.1:
			if l.x > -9.4 and l.x < 1.0 + 3.0 * sin(floorf(l.y / 4.6) * 2.0): return [P.STEEN, 3]
			if l.x > 6.0 and l.x < 9.6: return [P.STEEN, 4]
		if l.y < -16.6 and l.y > -19.4 and absf(l.x) < 9.4: return [R.INKT, 2]
		return null
	k.groep = 1
	k.slang([V(-12, 27, -2), V(12, 27, -2)], 3.0, R.WIT, 2)
	return k.plaat()

static func weer() -> Object:
	var k := Klei.new()
	k.zweeft = 7.0
	k.maat = 0.90
	# zon, wolk en regen tegelijk
	var s0 := V(11, 37, -9)
	k.groep = 1
	for i in 10:
		var h := TAU * i / 10.0 + 0.2
		k.staf(s0 + V(cos(h) * 11.0, sin(h) * 11.0, 0), s0 + V(cos(h) * 16.4, sin(h) * 16.4, 0), 2.4, 0.7, R.ORANJE, 2)
	k.groep = 2
	k.bol(s0, V(11, 11, 7), R.GOUD, 2).glans = 1.0
	k.groep = 3
	for q: Array in [[-14, 20, 2, 8.4], [-5, 26, 1, 11.0], [7, 23, 2, 9.4], [16, 19.4, 2, 7.0], [0, 19, 5, 8.4], [9, 18, 5, 6.6], [-9, 18, 5, 7.0]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.9, q[3]), P.SNEEUW, 2, 1.4)
	k.doos(V(0, -7, 0), V(50, 20, 40), P.SNEEUW, 4, 0.1).weg = true
	for q: Array in [[-15, 8], [-6, 4], [3, 8], [12, 4], [-11, -2], [8, -3], [-1, -4]]: k.pix(V(q[0], q[1], 4), ["..X", ".XX", ".X.", "XX."], {"X": P.BLAUW[3]}, true)
	return k.plaat()

static func stuur() -> Object:
	var k := Klei.new()
	k.stel(V(0, 25, 0), V(-10, -16, 0))
	# het stuur van een auto
	k.groep = 1
	k.ring(V(0, 0, 0), 20.0, 3.4, R.INKT, 2, V(90, 0, 0)).glans = 1.0
	k.groep = 2
	for h: float in [0.0, 180.0, 270.0]: k.staf(V(cos(deg_to_rad(h)) * 5.0, sin(deg_to_rad(h)) * 5.0, -0.6), V(cos(deg_to_rad(h)) * 18.4, sin(deg_to_rad(h)) * 18.4, 0), 3.2, 2.4, R.METAAL, 3)
	k.groep = 3
	k.bol(V(0, 0, 0.6), V(8.4, 7.4, 3.6), R.INKT, 1)
	k.groep = 4
	k.bol(V(0, 0, 4.0), V(3.4, 3.2, 1.3), R.ROOD, 2)
	return k.plaat()

static func den() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	# een den: een kale rode stam en bovenin groene plukken, met een dennenappel
	k.slang([V(0, 0, 0), V(1, 20, 0), V(-1, 44, 0)], [3.6, 2.9, 2.0], R.ORANJE, 4)
	for w in k.vormen: w.verf = func(l: Vector3) -> int: return 1 if fposmod(l.y + l.x, 4.0) < 1.0 else 0
	k.slang([V(0, 26, 0), V(-12, 33, 2)], [1.9, 1.3], R.ORANJE, 4)
	k.slang([V(0, 30, 0), V(12, 38, 1)], [1.9, 1.3], R.ORANJE, 4)
	var n := 1
	for q: Array in [[-14, 36, 1, 10.0], [14, 41, 0, 10.0], [-6, 47, -3, 10.0], [5, 54, -2, 11.0], [-2, 41, 6, 8.4]]:
		k.groep = n
		n += 1
		k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.58, q[3] * 0.8), P.NAALD, 2).verf = R.blaadjes(n * 7, 1.9)
	k.groep = n
	k.slang([V(13, 3.4, 9), V(21, 3.0, 10)], [3.9, 2.2], R.BRUIN, 2)
	k.vormen[-1].verf = func(l: Vector3) -> int: return 2 if fposmod(l.x + l.y, 3.0) < 1.0 or fposmod(l.x - l.y, 3.0) < 1.0 else 0
	return k.plaat()
