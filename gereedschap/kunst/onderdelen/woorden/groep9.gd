# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 9, leeswoorden van groep 3 (spel/spelletjes/gemeen/woorden.json van Los): kom kan mes peer ui jam bes kool boon hok kooi wip mand lamp kist bank bad bord bijl tang emmer pak.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"kom": kom, "kan": kan, "mes": mes, "peer": peer, "ui": ui, "jam": jam, "bes": bes, "kool": kool, "boon": boon, "hok": hok, "kooi": kooi, "wip": wip,
	"mand": mand, "lamp": lamp, "kist": kist, "bank": bank, "bad": bad, "bord": bord, "bijl": bijl, "tang": tang, "emmer": emmer, "pak": pak}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func kom() -> Object:
	var k := Klei.new()
	k.bus(V(0, 1.6, 0), 1.6, 8.5, 9, P.LILA, 3, 0.8)
	k.bol(V(0, 18, 0), V(20, 17, 20), P.LILA, 2).verf = func(l: Vector3) -> Variant:
		if l.y > -3.4: return [P.LILA, 1]
		var h := fposmod(atan2(l.z, l.x) / TAU * 12.0, 1.0) - 0.5
		return [R.WIT, 1] if Vector2(h * 9.0, l.y + 8.0).length() < 2.4 else null
	k.vormen[-1].glans = 1.0
	k.doos(V(0, 31, 0), V(40, 12, 40), P.LILA, 1, 0.1).weg = true
	k.bol(V(0, 19.6, 0), V(17.6, 15, 17.6), P.LILA, 3).weg = true
	return k.plaat()

static func kan() -> Object:
	var k := Klei.new()
	k.draai(-14)
	var w := R.WIT
	# oor, buik, hals met een tuit
	k.groep = 1
	k.slang(Klei.bocht([V(10, 34, 0), V(20, 33, 0), V(22, 23, 0), V(13, 12, 0)], 3), 2.2, P.BLAUW, 3, 0.4)
	k.groep = 2
	var band := func(l: Vector3) -> Variant: return [P.BLAUW, 2] if absf(l.y + 3.0) < 2.6 else null
	k.bol(V(0, 14, 0), V(15, 14, 15), w, 1).verf = band
	k.vormen[-1].glans = 1.0
	k.bus(V(0, 29, 0), 9.0, 9.4, 11.0, w, 1, 1.0).vloei = 6.0
	k.slang([V(-8, 34, 0), V(-15, 39, 0)], [5.4, 2.6], w, 1, 3.0)
	k.doos(V(0, -5, 0), V(30, 5.4, 30), w, 3, 0.1).weg = true
	k.bus(V(0, 37, 0), 6.0, 7.6, 9.2, w, 4, 0.5).weg = true
	k.slang([V(-5, 38, 0), V(-15, 41.4, 0)], [4.6, 2.0], w, 4)
	k.vormen[-1].weg = true
	return k.plaat()

static func mes() -> Object:
	var k := Klei.new()
	k.stel(V(-14, 5, 3), V(-34, 0, -42))
	# een tafelmes, met een ronde punt
	k.slang([V(0, 0, 0), V(0, 9, 0), V(0, 18, 0)], [3.0, 3.6, 2.9], R.ROOD, 2, 1.0)
	for y: float in [4.0, 12.0]: k.vlek(V(0, y, 3.4), V(1.0, 1.0, 1.6), R.GOUD, 1)
	k.groep = 1
	k.bus(V(0, 20.6, 0), 1.7, 3.1, 3.1, R.METAAL, 3, 0.5)
	k.groep = 2
	k.plank(Klei.rondom([[-2.6, 22], [-3.0, 36], [-2.6, 49], [1.6, 53], [4.4, 47], [4.6, 34], [2.8, 22]], 3), 0.9, R.METAAL, 2, 0.5).verf = func(l: Vector3) -> int: return -1 if l.x > 2.0 else (1 if absf(l.x + 1.4) < 0.5 else 0)
	return k.plaat()

static func peer() -> Object:
	var k := Klei.new()
	k.stel(V(0, 0, 0), V(0, 0, 7))
	k.bol(V(0, 13, 0), V(14, 13.4, 14), P.WEI, 2).glans = 1.0
	k.slang([V(0, 18, 0), V(0, 32, 0)], [9.4, 6.4], P.WEI, 2, 5.0)
	for w in k.vormen: w.verf = func(l: Vector3) -> Variant: return 1 if Ruis.punt(floori(l.x / 1.5), floori(l.y / 1.5) * 31 + floori(l.z / 2.0), 11) < 0.06 else null
	k.vlek(V(9, 12, 13), V(4.4, 5.4, 6), P.WEI, 0)
	k.groep = 1
	k.slang([V(0, 37, 0), V(-1, 42, 0), V(1.6, 46, 0)], [1.3, 1.2, 1.5], P.HOUT, 5)
	k.groep = 2
	R.blad(k, V(0, 41, 1), V(14, 43, 4), 8.0, R.GROEN, 2, V(0, 0.5, 0.85))
	return k.plaat()

static func ui() -> Object:
	var k := Klei.new()
	var o := R.ORANJE
	var schil := func(l: Vector3) -> int:
		var h := fposmod(atan2(l.z, l.x) / TAU * 15.0, 1.0)
		return 1 if h < 0.16 else (-1 if h > 0.5 and h < 0.72 else 0)
	k.bol(V(0, 15, 0), V(17.6, 14, 17.6), o, 2).verf = schil
	k.slang([V(0, 23, 0), V(0, 32, 0)], [8.4, 2.6], o, 2, 5.0)
	k.vormen[-1].verf = schil
	k.vormen[0].glans = 1.0
	k.groep = 1
	for q: Array in [[-5, 41], [0, 45], [5, 40]]: k.slang([V(0, 30, 0), V(q[0] * 0.5, 36, 0.6), V(q[0], q[1], 0)], [1.9, 1.7, 0.6], R.GROEN, 2, 0.4)
	for q: Array in [[-5, 15], [0, 17], [5, 15], [-9, 12], [9, 12]]: k.lijn(V(q[0] * 0.5, 2.6, 7), V(q[0], 0, q[1]), P.HOUT[3])
	return k.plaat()

static func jam() -> Object:
	var k := Klei.new()
	# een pot jam met een ruitjeslapje erop
	k.bus(V(0, 12, 0), 12, 13.4, 13.4, R.ROOD, 3, 3.0).verf = func(l: Vector3) -> Variant:
		if l.y > 8.6 or l.y < -10.6: return [P.WATER, 1]
		return 1 if Ruis.punt(floori(l.x / 2.0), floori(l.y / 2.0) + floori(l.z / 3.0) * 7, 9) < 0.14 else 0
	k.vormen[-1].glans = 2.0
	k.groep = 1
	k.plank(Klei.rondom([[-6.4, -5.4], [-6.4, 5.4], [6.4, 5.4], [6.4, -5.4]], 2), 0.7, R.WIT, 1, 0.3, V(0, 11.4, 13.4)).verf = func(l: Vector3) -> Variant:
		if Vector2(l.x, (l.y + 0.6) * (1.0 if l.y > 0.0 else 0.8)).length() < 3.2 - maxf(0.0, -l.y) * 0.3: return [R.ROOD, 2]
		return [R.GROEN, 3] if l.y > 2.4 and l.y < 4.2 and absf(l.x) < 2.0 else null
	k.groep = 2
	var ruit := func(l: Vector3) -> Variant: return [R.ROOD, 2] if posmod(floori((l.x + 40.0) / 3.2) + floori((l.z + 40.0) / 3.2), 2) == 0 else null
	k.bus(V(0, 26, 0), 1.8, 13.4, 13.0, R.WIT, 1, 1.2).verf = ruit
	for i in 12:
		var h := TAU * i / 12.0
		k.bol(V(cos(h) * 14.4, 21.4, sin(h) * 14.4), V(4.2, 3.6, 4.2), R.WIT, 1, 1.4).verf = func(l: Vector3) -> Variant: return [R.ROOD, 2] if i % 2 == 0 else null
	k.groep = 3
	k.ring(V(0, 24, 0), 13.6, 1.1, R.GOUD, 2)
	return k.plaat()

static func bes() -> Object:
	var k := Klei.new()
	# drie blauwe bessen aan een takje
	k.slang(Klei.bocht([V(-4, 38, -2), V(0, 31, 0), V(2, 24, 0)], 3), 1.1, P.HOUT, 5)
	k.groep = 1
	R.blad(k, V(-3, 36, 0), V(-18, 40, 3), 9.0, R.GROEN, 2, V(0, 0.5, 0.85))
	k.groep = 2
	R.blad(k, V(-2, 35, 0), V(13, 42, 3), 9.0, R.GROEN, 3, V(0, 0.5, 0.85))
	var n := 3
	for q: Array in [[1, 21, -6, 8.6], [-9.6, 11, 4, 10.0], [10.4, 10.4, 5, 10.0]]:
		k.groep = n
		n += 1
		var m := V(q[0], q[1], q[2])
		k.bol(m, Vector3.ONE * q[3], P.BLAUW, 4).glans = 2.0
		# het kroontje
		for i in 5:
			var h := TAU * i / 5.0
			k.bol(m + V(-2 + cos(h) * 2.4, q[3] * 0.80 + sin(h) * 1.0, q[3] * 0.50 + sin(h) * 1.4), V(1.1, 1.1, 1.1), P.BLAUW, 5)
	return k.plaat()

static func kool() -> Object:
	var k := Klei.new()
	var g := R.GROEN
	var nerf := func(l: Vector3) -> int:
		if absf(l.x) < 0.8 and l.y < 9.0: return -2
		return -1 if absf(fposmod(l.y - absf(l.x) * 0.7, 6.0) - 2.0) < 0.5 else 0
	k.bol(V(0, 15, 0), V(15.4, 14.6, 15.4), g, 1).verf = nerf
	# bladeren die naar buiten vallen
	var n := 1
	for q: Array in [[-14, 12, -6, 40.0, -30.0], [14, 12, -6, -40.0, 30.0], [-15, 9, 7, 30.0, -50.0], [15, 9, 7, -30.0, 50.0], [0, 8, 14, 0.0, 0.0]]:
		k.groep = n
		n += 1
		k.bol(V(q[0], q[1], q[2]), V(11, 11.6, 3.0), g, 2 if n % 2 else 3, 0.0, V(-34, -q[4], q[3] * 0.6)).verf = nerf
	return k.plaat()

static func boon() -> Object:
	var k := Klei.new()
	# een open peul met vijf bonen
	k.stel(V(0, 9, 0), V(38, 0, 15))
	var l: Array = []
	for i in 13:
		var t := i / 12.0
		l.append(V(lerpf(-26, 26, t), -4.0 * sin(t * PI), 0))
	var d: Array = []
	for i in 13: d.append(0.8 + 7.0 * pow(sin(i / 12.0 * PI), 0.6))
	k.slang(l, d, R.GROEN, 4, 0.6)
	k.slang(l, d.map(func(x: float) -> float: return maxf(0.2, x - 1.5)), R.GROEN, 2, 0.6)
	for w in k.vormen.slice(12):
		w.weg = true
		w.a += Vector3(0, 3.4, 4.0)
		w.b += Vector3(0, 3.4, 4.0)
	k.groep = 1
	for i in 5: k.bol(V(-16 + i * 8.0, -4.0 * sin((i * 8.0 + 10) / 52.0 * PI) + 1.6, 3.0), V(3.7, 4.4, 4.4), P.LOOF, 1).glans = 1.0
	k.groep = 2
	k.slang([V(25, 0, 0), V(30, 3, 0)], [1.4, 1.0], R.GROEN, 4)
	return k.plaat()

static func hok() -> Object:
	var k := Klei.new()
	k.draai(-38)
	var h := P.HOUT
	k.plank([[-12, 0], [-12, 16], [0, 27], [12, 16], [12, 0]], 14, h, 2, 0.4).verf = func(l: Vector3) -> int: return 1 if fposmod(l.y, 5.4) < 0.9 else 0
	k.plank(Klei.rondom([[-6.6, -2], [-6.6, 8], [-4.4, 13.6], [0, 15.4], [4.4, 13.6], [6.6, 8], [6.6, -2]], 2), 8, P.GROT, 5, 0.2, V(0, 0, 12)).weg = true
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.doos(V(s * 7.4, 21.6, 0), V(10.4, 1.5, 17), R.ROOD, 2, 0.6, V(0, 0, -s * 42.0)).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x + 20.0, 4.4) < 1.0 else 0
	# een bot boven de deur, en een bakje ervoor
	k.groep = 3
	k.staf(V(-3.4, 19.6, 14.4), V(3.4, 19.6, 14.4), 1.0, 1.0, R.WIT, 1)
	for s: float in [-1.0, 1.0]: for y: float in [-1.0, 1.0]: k.bol(V(s * 3.8, 19.6 + y, 14.4), V(1.4, 1.4, 1.2), R.WIT, 1)
	k.groep = 4
	k.bus(V(9, 2.0, 23), 2.0, 5.4, 4.6, P.BLAUW, 2, 0.6)
	k.bus(V(9, 4.0, 23), 1.2, 3.6, 3.8, R.BRUIN, 3, 0.3).weg = true
	return k.plaat()

static func kooi() -> Object:
	var k := Klei.new()
	var g := R.GOUD
	k.bus(V(0, 2.4, 0), 2.2, 16.4, 16.4, g, 3, 1.0)
	# tralies van voor en van achter, en een koepel
	for i in 11:
		var h := TAU * (i + 0.25) / 11.0
		var achter := sin(h) < 0.0
		k.groep = 1 if achter else 3
		var w := V(cos(h) * 15, 4, sin(h) * 15)
		k.slang([w, w + V(0, 24, 0), V(cos(h) * 12, 37, sin(h) * 12), V(0, 44, 0)], 0.85, g, 4 if achter else 2, 0.0)
	k.groep = 2
	k.staf(V(-9, 16, 0), V(9, 16, 0), 1.2, 1.2, P.HOUT, 3)
	# een geel vogeltje op zijn stokje
	k.bol(V(0, 21.4, 2), V(6.4, 6.0, 5.4), P.BLAUW, 2)
	k.bol(V(2.0, 28.4, 3), V(5.0, 4.8, 4.6), P.BLAUW, 1, 1.0)
	k.staf(V(-3, 19, 2), V(-10, 13, 2), 1.9, 1.0, P.BLAUW, 3)
	k.staf(V(6.4, 28.0, 4), V(9.4, 27.2, 4.6), 1.5, 0.5, R.ORANJE, 2)
	k.groep = 4
	k.ring(V(0, 28, 0), 15.2, 1.1, g, 2)
	k.ring(V(0, 47.6, 0), 3.0, 1.0, g, 2, V(90, 0, 0))
	k.pix(V(3.6, 29.4, 8), ["X", "X"], {"X": Klei.OOG})
	return k.plaat()

static func wip() -> Object:
	var k := Klei.new()
	k.maat = 0.91
	k.draai(-26)
	# de bok eronder, een scheve plank, en twee handvatten
	k.plank([[-8, 0], [0, 13], [8, 0]], 5.4, P.BLAUW, 3, 0.8)
	k.groep = 1
	k.staf(V(0, 12, -7), V(0, 12, 7), 2.2, 2.2, R.METAAL, 3)
	k.stel(V(0, 14, 0), V(0, -26, -13))
	k.groep = 2
	k.doos(V(0, 1, 0), V(31, 1.6, 5.4), R.ROOD, 2, 1.0).verf = func(l: Vector3) -> Variant: return [R.GOUD, 2] if absf(l.x) > 21.0 else null
	for s: float in [-1.0, 1.0]:
		k.groep += 1
		k.slang([V(s * 18, 2, 0), V(s * 18, 11, 0)], 1.5, R.METAAL, 3)
		k.staf(V(s * 18, 11, -4.6), V(s * 18, 11, 4.6), 1.9, 1.9, P.GROT, 3)
	return k.plaat()

static func mand() -> Object:
	var k := Klei.new()
	k.draai(-16)
	var r := P.HOUT
	var vlecht := func(l: Vector3) -> int:
		var h := atan2(l.z, l.x) * 17.0
		var y := floori((l.y + 30.0) / 3.0)
		var u := posmod(floori(h / 3.6) + y, 2)
		if fposmod(l.y + 30.0, 3.0) < 0.7: return 2
		return 1 if u == 0 else -1
	# het hengsel, van achter naar voren eroverheen
	k.groep = 3
	var l: Array = []
	for i in 13: l.append(V(cos(PI * i / 12.0) * 17.0, 17.0 + sin(PI * i / 12.0) * 24.0, 0))
	k.slang(l, 1.9, r, 3, 0.3)
	for i in k.vormen.size(): k.vormen[i].toon = 2 + i % 2
	k.groep = 1
	k.bus(V(0, 9.6, 0), 9.6, 14.6, 19, r, 2, 1.0).verf = vlecht
	k.bus(V(0, 13, 0), 9.4, 13.4, 17.4, r, 4, 0.6).weg = true
	k.vormen[-1].verf = vlecht
	k.groep = 2
	k.ring(V(0, 19, 0), 18.4, 2.1, r, 2).verf = func(q: Vector3) -> int: return 1 if fposmod(atan2(q.z, q.x) * 9.0, 2.0) < 0.9 else 0
	# een lapje erin
	k.groep = 4
	k.bol(V(0, 15, 0), V(15.6, 4.0, 15.6), R.WIT, 2).verf = func(q: Vector3) -> Variant: return [R.ROOD, 1] if posmod(floori((q.x + 40.0) / 4.0), 2) == 0 and posmod(floori((q.z + 40.0) / 4.0), 2) == 0 else null
	return k.plaat()

static func lamp() -> Object:
	var k := Klei.new()
	k.bus(V(0, 1.6, 0), 1.6, 10.4, 9.6, P.HOUT, 4, 0.9)
	k.bol(V(0, 11, 0), V(7.4, 8.4, 7.4), P.BLAUW, 3).glans = 2.0
	k.staf(V(0, 18, 0), V(0, 26, 0), 1.6, 1.4, R.GOUD, 3)
	# de kap geeft zelf licht
	k.groep = 1
	k.bus(V(0, 34, 0), 9.4, 17.4, 9.4, R.GOUD, 1, 0.9).verf = func(l: Vector3) -> Variant:
		if absf(l.y) > 7.8: return [R.ORANJE, 2]
		return 0 if fposmod(atan2(l.z, l.x) / TAU * 16.0, 1.0) > 0.16 else 1
	k.bus(V(0, 44, 0), 1.4, 7.4, 7.2, R.ORANJE, 3, 0.3).weg = true
	k.groep = 2
	k.slang([V(9, 24, 8), V(9, 17, 8)], 0.6, R.GOUD, 3)
	k.bol(V(9, 15.6, 8), V(1.5, 1.5, 1.5), R.GOUD, 2)
	return k.plaat()

static func kist() -> Object:
	var k := Klei.new()
	k.draai(-34)
	var h := P.HOUT
	var beslag := func(l: Vector3) -> Variant:
		if absf(absf(l.x) - 12.0) < 1.9 or absf(l.x) > 18.4: return [R.GOUD, 2]
		return 1 if fposmod(l.y, 5.0) < 0.9 else 0
	k.doos(V(0, 9, 0), V(19.6, 9, 12.6), h, 3, 0.8).verf = beslag
	# het deksel is rond
	k.groep = 1
	k.bus(V(0, 18, 0), 20.2, 12.8, 12.8, h, 2, 0.8, V(0, 0, 90)).verf = func(l: Vector3) -> Variant:
		if absf(absf(l.y) - 12.0) < 1.9 or absf(l.y) > 18.8: return [R.GOUD, 2]
		return 1 if fposmod(atan2(l.z, l.x) * 5.0, 2.2) < 0.4 else 0
	k.doos(V(0, 6.4, 0), V(40, 12, 40), h, 3, 0.1).weg = true
	k.groep = 2
	k.doos(V(0, 17, 13.0), V(3.4, 4.2, 1.2), R.GOUD, 1, 0.7).glans = 1.0
	k.groep = 3
	k.bol(V(0, 17.4, 14.2), V(1.1, 1.4, 0.6), R.INKT, 4)
	k.doos(V(0, 15.6, 14.2), V(0.6, 1.5, 0.5), R.INKT, 4, 0.2)
	return k.plaat()

static func bank() -> Object:
	var k := Klei.new()
	k.draai(-30)
	var b := P.MINT
	for x: float in [-19.0, 19.0]: for z: float in [-8.0, 9.0]: k.staf(V(x, 0.8, z), V(x, 4, z), 1.5, 1.9, P.HOUT, 4)
	k.groep = 1
	k.doos(V(0, 9, 0), V(21, 5.4, 11.6), b, 3, 2.0)
	k.doos(V(0, 20, -9), V(21, 12, 4.6), b, 2, 3.6)
	for s: float in [-1.0, 1.0]:
		k.groep = 2 if s < 0 else 5
		k.doos(V(s * 21, 13, 1), V(3.6, 7.6, 12), b, 2, 3.4)
	k.groep = 3
	k.doos(V(-8.6, 15.8, 2), V(8.4, 2.8, 9.4), b, 1, 2.4)
	k.groep = 4
	k.doos(V(8.6, 15.8, 2), V(8.4, 2.8, 9.4), b, 1, 2.4)
	# twee kussens
	k.groep = 6
	k.doos(V(-10.6, 23.6, -1), V(6.2, 6.0, 2.6), R.GOUD, 1, 2.5, V(-16, 12, 8)).verf = func(l: Vector3) -> Variant: return [R.WIT, 1] if fposmod(l.x + 1.0, 5.0) < 1.4 else null
	k.groep = 7
	k.doos(V(11.6, 23.4, -1), V(6.0, 5.8, 2.6), R.ROOD, 1, 2.5, V(-16, -10, -10))
	return k.plaat()

static func bad() -> Object:
	var k := Klei.new()
	k.draai(-24)
	var w := R.WIT
	for x: float in [-13.0, 13.0]: for z: float in [-6.0, 7.0]: k.slang([V(x, 5, z), V(x * 1.14, 1.4, z * 1.2)], [2.4, 1.9], R.GOUD, 2)
	k.groep = 1
	# een lange kuip: twee halve bollen en een stuk ertussen
	k.bol(V(-8, 21, 0), V(18, 17.4, 13.4), w, 1)
	k.bol(V(8, 21, 0), V(18, 17.4, 13.4), w, 1, 3.0)
	k.doos(V(0, 33, 0), V(60, 12, 60), w, 1, 0.1).weg = true
	k.bol(V(-8, 22.4, 0), V(15.8, 15, 11.4), w, 3).weg = true
	k.bol(V(8, 22.4, 0), V(15.8, 15, 11.4), w, 3).weg = true
	# schuim, met een badeend
	k.groep = 2
	for q: Array in [[-17, 19, 0, 4.6], [-10, 20, 5, 5.0], [-10, 20, -5, 4.6], [-2, 20, 2, 5.0], [6, 19.4, 6, 4.4], [5, 19.6, -5, 5.0], [13, 19.6, 1, 5.0], [18, 19, -2, 4.0]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], P.SNEEUW, 1, 0.6)
	k.groep = 3
	k.bol(V(1, 27, 1), V(6.0, 4.4, 4.6), R.GOUD, 1)
	k.bol(V(5, 33, 1), V(4.0, 3.9, 3.8), R.GOUD, 1, 0.8)
	k.staf(V(8.4, 32.4, 1.6), V(11.4, 32, 2.0), 1.4, 0.8, R.ORANJE, 3)
	k.groep = 4
	k.slang(Klei.bocht([V(-24, 18, -6), V(-24, 33, -6), V(-18, 34, -4), V(-17, 30, -3)], 3), 1.5, R.METAAL, 3, 0.3)
	k.pix(V(6.4, 34, 5), ["X", "X"], {"X": Klei.OOG})
	return k.plaat()

static func bord() -> Object:
	var k := Klei.new()
	k.draai(-14)
	var h := P.HOUT
	# een leeg bord op een paal: daar schrijf jij iets op
	k.staf(V(0, 0, -2), V(0, 48, -2), 2.5, 2.2, h, 4)
	k.groep = 1
	k.plank(Klei.rondom([[-21, 22], [-22, 32], [-21, 43], [0, 44], [21, 43], [22, 32], [21, 22], [0, 21]], 2), 1.7, h, 2, 0.8).verf = func(l: Vector3) -> Variant:
		if maxf(absf(l.x) - 21.0, absf(l.y - 32.4) - 11.0) > -2.6: return 1
		return 0 if Ruis.punt(floori(l.x / 7.0), floori(l.y / 1.5), 4) > 0.10 else 1
	k.groep = 2
	for s: float in [-1.0, 1.0]: k.bol(V(s * 16.6, 32.4, 2.0), V(1.2, 1.2, 0.8), R.METAAL, 3)
	k.groep = 3
	for q: Array in [[-5, 2], [5, 4], [2, -3]]: R.blad(k, V(q[0] * 0.5, 0, q[1]), V(q[0], 7, q[1] + 1), 2.6, R.GROEN, 2, V(0, 0, 1))
	return k.plaat()

static func bijl() -> Object:
	var k := Klei.new()
	k.stel(V(-12, 3, 2), V(-26, 0, -30))
	k.slang(Klei.bocht([V(-1.6, 0, 0), V(0.8, 12, 0), V(-0.6, 26, 0), V(0, 44, 0)], 3), 2.5, P.HOUT, 2, 0.5)
	k.groep = 1
	k.plank(Klei.rondom([[-4.6, 34], [-4.4, 44], [5, 44], [13, 50], [18.4, 40], [14, 28.6], [5, 34.6]], 3), 2.6, R.ROOD, 2, 1.4).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x - 2.0, l.y - 39.4).length()
		return [R.METAAL, 1] if d > 11.0 else null
	k.groep = 2
	k.bus(V(0, 45.4, 0), 0.9, 2.2, 2.0, P.HOUT, 1, 0.3)
	return k.plaat()

static func tang() -> Object:
	var k := Klei.new()
	k.stel(V(-2, 18, 2), V(-36, 0, -28))
	var m := R.METAAL
	# twee benen met een rood handvat, en een bek
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.slang([V(s * 3.0, 6, 0), V(s * 5.4, 15, 0), V(s * 1.4, 22, 0)], [3.6, 3.4, 1.8], m, 2, 1.0)
		k.slang([V(-s * 2.4, 2, 0), V(-s * 4.4, -4, 0)], [3.4, 2.6], m, 3, 1.0)
		k.groep = 3 if s < 0 else 4
		k.slang(Klei.bocht([V(-s * 4.4, -4, 0), V(-s * 8.4, -12, 0), V(-s * 7.0, -23, 0)], 3), [2.9, 3.0, 3.1, 3.1, 3.0, 2.8, 2.6], R.ROOD, 2, 0.5)
	k.groep = 5
	k.bus(V(0, 3.4, 2.4), 1.6, 4.0, 4.0, m, 2, 0.7, V(90, 0, 0))
	k.bus(V(0, 3.4, 4.2), 0.5, 1.6, 1.6, m, 4, 0.3, V(90, 0, 0))
	for y: float in [10.0, 13.0, 16.0]: k.pix(V(0, y, 4), ["X"], {"X": R.METAAL[5]})
	return k.plaat()

static func emmer() -> Object:
	var k := Klei.new()
	k.draai(-14)
	var b := R.GOUD
	k.groep = 1
	k.bus(V(0, 13, 0), 13.0, 11.6, 16.4, b, 2, 1.2).verf = func(l: Vector3) -> int: return 1 if absf(l.y - 6.0) < 0.6 or absf(l.y + 8.0) < 0.6 else 0
	k.ring(V(0, 25.6, 0), 16.6, 1.5, b, 1)
	k.bus(V(0, 22, 0), 7.0, 13.6, 15.4, b, 4, 0.5).weg = true
	k.groep = 2
	k.bus(V(0, 20.4, 0), 1.0, 14.0, 14.4, P.WATER, 3, 0.3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x - 1.0, l.z).length() - 7.0) < 0.6 else (-1 if l.x + l.z > 8.0 else 0)
	k.groep = 3
	var l: Array = []
	for i in 13: l.append(V(cos(PI * i / 12.0) * 17.4, 24.0 + sin(PI * i / 12.0) * 15.0, -sin(PI * i / 12.0) * 8.0))
	k.slang(l, 1.1, R.METAAL, 3, 0.2)
	k.staf(l[5], l[7], 2.2, 2.2, R.ROOD, 2)
	return k.plaat()

static func pak() -> Object:
	var k := Klei.new()
	k.draai(-38)
	var d := P.HOUT
	# een pakje van bruin papier met een touwtje en een postzegel
	k.doos(V(0, 11, 0), V(17, 11, 12.6), d, 1, 1.2).verf = func(l: Vector3) -> Variant:
		if absf(l.x + 2.0) < 1.0 or absf(l.z) < 1.0 and absf(l.x) > 16.0 or absf(l.z) < 1.0 and l.y > 10.0: return [R.ROOD, 2]
		return null
	k.groep = 1
	for s: float in [-1.0, 1.0]:
		k.slang(Klei.bocht([V(-2, 22.6, 0), V(-2 + s * 6.0, 27, s * 1.4), V(-2 + s * 9.0, 23.6, s * 2.0), V(-2, 22.6, 0)], 3), 1.1, R.ROOD, 2, 0.3)
		k.slang([V(-2, 22.6, 0), V(-2 + s * 4.0, 22.8, 6.0)], 1.0, R.ROOD, 2)
	k.bol(V(-2, 23, 0), V(2.0, 1.8, 2.0), R.ROOD, 2)
	k.groep = 2
	k.plank([[7, 13.6], [7, 19.4], [13.4, 19.4], [13.4, 13.6]], 0.4, R.WIT, 1, 0.2, V(0, 0, 12.8)).verf = func(l: Vector3) -> Variant: return [P.BLAUW, 2] if absf(l.x - 10.2) < 2.0 and absf(l.y - 16.5) < 1.8 else null
	k.groep = 3
	for y: float in [9.0, 6.0]: k.lijn(V(5, y, 13.4), V(13 - (9.0 - y), y, 13.4), P.HOUT[5])
	return k.plaat()
