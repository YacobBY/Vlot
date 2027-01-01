# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 15, woorden van twee en drie stukken (eind groep 3, en de stapstenen van Hup): lepel beker schommel stempel tijger vinger kikker ridder anker deken spijker kachel oven
## trompet gitaar krokodil vlinder schildpad telefoon robot lantaarn ketel tractor aardbei citroen.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"lepel": lepel, "beker": beker, "schommel": schommel, "stempel": stempel, "tijger": tijger, "vinger": vinger, "kikker": kikker, "ridder": ridder,
	"anker": anker, "deken": deken, "spijker": spijker, "kachel": kachel, "oven": oven, "trompet": trompet, "gitaar": gitaar, "krokodil": krokodil, "vlinder": vlinder, "schildpad": schildpad,
	"telefoon": telefoon, "robot": robot, "lantaarn": lantaarn, "ketel": ketel, "tractor": tractor, "aardbei": aardbei, "citroen": citroen}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

static func lepel() -> Object:
	var k := Klei.new()
	k.stel(V(-15, 5, 2), V(-34, 0, -40))
	var m := R.METAAL
	k.slang([V(0, 0, 0), V(0, 16, 0), V(0, 34, 0)], [3.0, 2.3, 1.7], m, 2, 1.0)
	k.bol(V(0, 43, 0.4), V(7.6, 10.6, 2.8), m, 2, 1.0)
	k.bol(V(0, 43.4, 4.0), V(6.0, 8.8, 3.6), m, 3).weg = true
	for w in k.vormen: w.glans = 1.0
	return k.plaat()

static func beker() -> Object:
	var k := Klei.new()
	k.maat = 0.97
	var g := R.GOUD
	# een grote gouden beker met twee oren
	k.doos(V(0, 3, 0), V(10, 3, 10), P.HOUT, 4, 0.8, V(0, 30, 0))
	k.groep = 1
	k.bus(V(0, 8, 0), 2.2, 7.4, 5.4, g, 3, 0.9)
	k.staf(V(0, 9, 0), V(0, 19, 0), 2.6, 2.8, g, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		k.slang(Klei.bocht([V(s * 11, 42, 0), V(s * 21, 41, 0), V(s * 20, 31, 0), V(s * 9, 24, 0)], 3), 1.9, g, 3, 0.3)
	k.groep = 3
	k.bol(V(0, 40, 0), V(14.4, 23, 14.4), g, 2).glans = 2.0
	k.doos(V(0, 65, 0), V(40, 20, 40), g, 1, 0.1).weg = true
	k.bol(V(0, 42, 0), V(12.4, 20, 12.4), g, 4).weg = true
	k.groep = 4
	var ster: Array = []
	for i in 10:
		var d := 6.4 if i % 2 == 0 else 2.9
		ster.append([sin(TAU * i / 10.0) * d, cos(TAU * i / 10.0) * d])
	k.plank(ster, 0.9, R.ROOD, 2, 0.4, V(0, 33, 13.6), V(18, 0, 0))
	return k.plaat()

static func schommel() -> Object:
	var k := Klei.new()
	k.maat = 0.88
	k.draai(-24)
	var r := R.ROOD
	# twee bokken, een balk, en een plankje aan touwen
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 4
		k.staf(V(s * 21, 50, 0), V(s * 23, 0, -12), 1.7, 1.9, r, 2)
		k.staf(V(s * 21, 50, 0), V(s * 23, 0, 12), 1.7, 1.9, r, 2)
		k.staf(V(s * 22.4, 18, -7.6), V(s * 22.4, 18, 7.6), 1.1, 1.1, r, 3)
	k.groep = 2
	k.staf(V(-23, 50, 0), V(23, 50, 0), 2.0, 2.0, R.GOUD, 2)
	k.groep = 3
	for s: float in [-1.0, 1.0]: k.staf(V(s * 8, 49, 0), V(s * 8, 14, 9), 0.75, 0.75, P.ZAND, 3)
	k.groep = 5
	k.doos(V(0, 13, 9.4), V(10.4, 1.3, 4.0), P.HOUT, 2, 0.7)
	return k.plaat()

static func stempel() -> Object:
	var k := Klei.new()
	k.draai(-24)
	# een stempel met een houten greep, en de afdruk van een ster
	k.groep = 1
	k.plank([[-13, -11], [-13, 11], [13, 11], [13, -11]], 0.5, R.WIT, 1, 0.2, V(15, 0.6, 12), V(-90, 14, 0)).verf = func(l: Vector3) -> Variant:
		var h := atan2(l.x, l.y)
		var d := Vector2(l.x, l.y).length()
		return [R.ROOD, 2] if d < 5.0 + 2.6 * cos(h * 5.0) else null
	k.groep = 2
	k.bus(V(-7, 5, -2), 3.4, 12, 12, P.HOUT, 3, 1.0)
	k.bus(V(-7, 1.4, -2), 1.4, 12.4, 12.4, R.ROOD, 3, 0.4)
	k.groep = 3
	k.slang([V(-7, 8, -2), V(-7, 17, -2), V(-7, 27, -2)], [5.4, 3.4, 5.4], P.HOUT, 2, 1.6)
	k.bol(V(-7, 31, -2), V(7.4, 6.6, 7.4), P.HOUT, 2, 1.0)
	k.vormen[-1].glans = 2.0
	return k.plaat()

static func tijger() -> Object:
	var k := Klei.new()
	var o := R.ORANJE
	# een tijger die zit, met strepen
	var streep := func(l: Vector3) -> Variant: return [R.INKT, 3] if absf(fposmod(l.y + absf(l.x) * 0.35, 7.0) - 3.0) < 1.1 and absf(l.x) > 4.0 else null
	k.groep = 1
	k.slang(Klei.bocht([V(12, 5, -6), V(23, 6, -5), V(27, 14, -5), V(23, 22, -5)], 3), [3.0, 3.1, 3.2, 3.2, 3.2, 3.2, 3.1, 3.0, 2.9, 2.6], o, 2, 0.4)
	for i in k.vormen.size(): if i % 3 == 2 or i == k.vormen.size() - 1:
		k.vormen[i].rij = R.INKT
		k.vormen[i].toon = 3
	k.groep = 2
	k.bol(V(0, 15, -2), V(13, 14, 11), o, 2).verf = streep
	k.vlek(V(0, 14, 9), V(6.4, 10, 7), R.WIT, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 3 if s < 0 else 4
		k.bol(V(s * 11, 6, 3), V(6.6, 6.0, 8.0), o, 2).verf = streep
		k.bol(V(s * 12, 2.4, 11), V(4.2, 2.6, 4.4), R.WIT, 1, 0.6)
		k.groep = 5 if s < 0 else 6
		k.slang([V(s * 5, 15, 7), V(s * 5.2, 3.2, 11)], [3.9, 3.5], o, 2)
		k.bol(V(s * 5.2, 2.4, 13), V(3.9, 2.6, 4.0), R.WIT, 1, 0.6)
	var m := V(0, 33, 3)
	for s: float in [-1.0, 1.0]:
		k.groep = 7
		k.bol(m + V(s * 10.4, 8.6, -2), V(4.8, 4.8, 2.6), o, 2)
		k.vlek(m + V(s * 10.4, 8.6, 0.8), V(2.9, 2.9, 2.0), R.WIT, 1)
	k.groep = 8
	k.bol(m, V(14, 11.6, 11), o, 2).verf = func(l: Vector3) -> Variant:
		if l.y > 5.0 and absf(l.x) < 6.6 and (absf(l.x) < 0.8 or absf(absf(l.x) - 4.0) < 0.9): return [R.INKT, 3]
		if absf(l.x) > 9.4 and (absf(l.y - 1.0) < 0.9 or absf(l.y + 3.4) < 0.9): return [R.INKT, 3]
		return null
	k.bol(m + V(0, -4.0, 8.4), V(6.6, 4.4, 4.2), R.WIT, 1, 1.0)
	k.kijk(m, -5.0, 1.6, 5)
	k.kijk(m, 6.0, 1.6, 5)
	k.op(m, 0.5, -2.4, ["XXXX", ".XX."], {"X": P.ROZE[4]})
	k.op(m, 0.5, -5.8, ["X..X..X", ".XX.XX."], {"X": R.INKT[3]})
	return k.plaat()

static func vinger() -> Object:
	var k := Klei.new()
	var h := R.HUID
	k.stel(V(0, 3, 0), V(-16, -14, 0))
	# een hand die omhoog wijst
	k.groep = 1
	k.bus(V(0, 2.4, 0), 5.0, 9.6, 9.0, R.GOUD, 3, 1.6)
	k.bus(V(0, 7.2, 0), 1.7, 9.8, 9.8, R.GOUD, 1, 1.2)
	k.groep = 2
	k.doos(V(0, 20, 0), V(12, 10.6, 7.6), h, 2, 5.0)
	k.slang([V(-7.4, 26, 1), V(-7.8, 38, 1), V(-7.4, 49, 1)], [4.4, 4.0, 3.7], h, 1, 1.0)
	k.vlek(V(-7.4, 50.4, 4.4), V(2.6, 3.0, 2.6), P.ROZE, 0)
	for i in 3:
		k.groep = 3 + i
		k.slang([V(-0.6 + i * 6.0, 28, 4.6), V(-0.6 + i * 6.0, 19.6, 7.6)], [3.5, 3.2], h, 2, 0.6)
	k.groep = 8
	k.slang([V(-11, 15, 4), V(-5, 15, 9.4), V(3, 17, 10.4)], [4.0, 3.9, 3.5], h, 1, 1.0)
	return k.plaat()

static func kikker() -> Object:
	var k := Klei.new()
	var g := R.GROEN
	# een kikker die klaarzit om te springen
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.bol(V(s * 15, 9, -2), V(7.4, 8.6, 9.4), g, 3, 0.0, V(0, 0, s * 14.0))
		k.bol(V(s * 17, 1.6, 8), V(6.4, 1.7, 5.4), g, 2)
	k.groep = 3
	k.bol(V(0, 14, -2), V(15, 13, 13), g, 2)
	k.vlek(V(0, 11, 9), V(10, 9, 8), P.WEI, 0)
	for s: float in [-1.0, 1.0]:
		k.groep = 4 if s < 0 else 5
		k.slang([V(s * 8, 12, 8), V(s * 8.6, 3, 12)], [3.4, 2.6], g, 2)
		for i in 3: k.staf(V(s * 8.6, 1.4, 12), V(s * 8.6 - 4.4 + i * 4.4, 1.0, 16.4), 1.5, 1.7, g, 1)
	var m := V(0, 27, 3)
	k.groep = 6
	k.bol(m, V(15.4, 10, 11), g, 1)
	for s: float in [-1.0, 1.0]:
		k.bol(m + V(s * 8.4, 8.4, 2), V(6.0, 6.0, 5.4), g, 1, 1.0)
		k.op(m + V(s * 8.4, 9, 6), 0.5, 0.0, [".wwww.", "wwXXww", "wXXoXw", "wXXXXw", ".wXXw."], {"X": Klei.OOG, "o": Color.WHITE, "w": R.WIT[0]})
	k.op(m, 0.5, -3.4, ["X............X", ".X..........X.", "..XXXXXXXXXX.."], {"X": g[5]})
	k.blos(m, -11.0, -1.0, P.ROZE[2])
	k.blos(m, 12.0, -1.0, P.ROZE[2])
	return k.plaat()

static func ridder() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	var m := R.METAAL
	# een ridder in een blinkend harnas, met een schild en een veer op zijn helm
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 5.4, 10, 0), V(s * 6, 3.6, 2), 4.8, 4.4, m, 3)
		k.bol(V(s * 6.4, 2.8, 4), V(4.8, 3.0, 5.6), m, 4)
	k.groep = 2
	k.bus(V(0, 17, 0), 8.6, 11.6, 9.6, m, 2, 3.4).glans = 2.0
	k.bus(V(0, 9.0, 0), 1.6, 11.8, 11.8, R.BRUIN, 3, 0.6)
	# zwaard omhoog
	k.groep = 3
	k.slang([V(9, 21, 2), V(17, 17, 6), V(19, 24, 9)], [4.2, 3.7, 3.2], m, 3, 0.6)
	k.groep = 4
	k.plank([[-1.7, 0], [-1.7, 24], [0, 28], [1.7, 24], [1.7, 0]], 0.8, m, 1, 0.4, V(20, 28, 10), V(0, 0, -8))
	k.staf(V(15, 28, 10), V(25, 27, 10), 1.3, 1.3, R.GOUD, 2)
	k.bol(V(19, 23.6, 10), V(3.3, 3.1, 3.1), m, 4)
	# schild met een ster
	k.groep = 5
	k.plank(Klei.rondom([[-8.4, 9], [0, 10.4], [8.4, 9], [8, -2], [0, -11.4], [-8, -2]], 3), 1.5, P.BLAUW, 3, 0.8, V(-12, 16, 11), V(-6, -12, 0)).verf = func(l: Vector3) -> Variant:
		var h := atan2(l.x, l.y)
		if Vector2(l.x, l.y).length() < 3.4 + 1.9 * cos(h * 5.0): return [R.GOUD, 2]
		return [R.WIT, 1] if maxf(absf(l.x) - 8.0, l.y - 9.0) > -1.4 else null
	# de helm: open klep, en twee oogjes
	var q := V(0, 35, 1)
	k.groep = 6
	k.bol(q, V(11.6, 12, 11), m, 2).glans = 2.0
	k.groep = 7
	k.doos(q + V(0, -0.6, 9.4), V(8.0, 3.4, 2.4), R.INKT, 4, 1.4)
	for s: float in [-1.0, 1.0]: k.op(q + V(0, -0.6, 12), s * 3.6 + 0.5, 0.0, ["ww", "wX", "wX"] if s < 0 else ["ww", "Xw", "Xw"], {"w": R.WIT[0], "X": Klei.OOG})
	for x: float in [-4.0, 0.0, 4.0]: k.op(q + V(0, -7.4, 9), x + 0.5, 0.0, ["X", "X"], {"X": m[5]})
	k.groep = 8
	k.slang(Klei.bocht([V(0, 47, -1), V(-2, 54, -2), V(-10, 55, -3), V(-14, 48, -4)], 3), [2.2, 3.0, 3.6, 3.9, 3.8, 3.5, 3.0, 2.3, 1.5, 0.7], R.ROOD, 2, 0.8)
	return k.plaat()

static func anker() -> Object:
	var k := Klei.new()
	k.stel(V(0, 3, 0), V(-12, -14, 6))
	var m := P.GROT
	# een anker, met een touw door de ring
	k.slang([V(0, 2, 0), V(0, 38, 0)], [3.0, 2.5], m, 4)
	k.staf(V(-11, 33, 0), V(11, 33, 0), 2.3, 2.3, m, 3)
	for s: float in [-1.0, 1.0]:
		k.bol(V(s * 11.6, 33, 0), V(3.0, 3.0, 3.0), m, 3)
		k.slang(Klei.bocht([V(0, 2, 0), V(s * 11, 5, 0), V(s * 19, 15, 0)], 3), [3.0, 3.0, 2.9, 2.8, 2.7, 2.5, 2.3], m, 3, 0.6)
		k.plank([[s * 14.6, 13], [s * 20, 23], [s * 24, 11]], 1.5, m, 3, 0.8)
	k.groep = 1
	k.ring(V(0, 44, 0), 5.0, 1.7, m, 3, V(90, 0, 0))
	k.groep = 2
	k.slang(Klei.bocht([V(1, 46, 3), V(8, 42, 4), V(5, 30, 4), V(-6, 24, 4), V(-5, 14, 4), V(6, 10, 4)], 3), 1.5, P.ZAND, 2, 0.3)
	for w: Klei.Vorm in k.vormen: if w.g == 2: w.verf = func(l: Vector3) -> int: return 1 if fposmod(l.y + l.x * 0.9, 3.0) < 1.0 else 0
	return k.plaat()

static func deken() -> Object:
	var k := Klei.new()
	k.draai(-32)
	# een opgevouwen deken met ruiten en franjes
	var ruiten := func(l: Vector3) -> Variant:
		var a := fposmod(l.x + 2.0, 9.0) < 2.6
		var b := fposmod(l.z + 2.0, 9.0) < 2.6
		if a and b: return [R.GOUD, 2]
		if a or b: return [P.BLAUW, 4]
		return null
	for i in 3:
		k.groep = i
		k.doos(V(0, 4.2 + i * 7.4, 0), V(20 - i * 0.4, 4.0, 14.4 - i * 0.3), P.BLAUW, 2, 3.6).verf = ruiten
	k.groep = 3
	for i in 9: k.staf(V(-17 + i * 4.3, 17, 14.4), V(-17 + i * 4.3, 12.4, 15.4), 1.0, 0.8, R.WIT, 1)
	return k.plaat()

static func spijker() -> Object:
	var k := Klei.new()
	var m := R.METAAL
	# twee spijkers, een staat in een plankje
	k.draai(-28)
	k.doos(V(0, 3, 2), V(22, 3, 10), P.HOUT, 2, 0.6).verf = R.planken(2, 9.0, 0)
	k.groep = 1
	k.stel(V(-4, 5, 2), V(4, 0, -12))
	k.staf(V(0, 0, 0), V(0, 25, 0), 1.7, 1.9, m, 2)
	k.bus(V(0, 26, 0), 1.3, 5.0, 5.4, m, 2, 0.7)
	k.groep = 2
	k.stel(V(-15, 3.6, 21), V(0, 16, -90))
	k.staf(V(0, -2, 0), V(0, 22, 0), 1.7, 0.4, m, 2)
	k.bus(V(0, -3, 0), 1.2, 4.0, 4.0, m, 2, 0.6)
	return k.plaat()

static func kachel() -> Object:
	var k := Klei.new()
	k.maat = 0.90
	k.draai(-28)
	var z := R.INKT
	# een ronde kachel op pootjes met vuur achter het ruitje
	for q: Array in [[-10, 8], [10, 8], [10, -8]]: k.slang([V(q[0], 7, q[1]), V(q[0] * 1.2, 1.4, q[1] * 1.2)], [2.4, 1.9], z, 3)
	k.groep = 1
	k.doos(V(0, 21, 0), V(14, 14, 11), z, 2, 2.4)
	k.doos(V(0, 36.4, 0), V(15.6, 1.8, 12.6), z, 1, 1.0)
	k.groep = 2
	k.doos(V(0, 20, 11.2), V(9.6, 9.0, 0.9), R.GOUD, 2, 1.4)
	k.groep = 3
	k.doos(V(0, 20, 12.0), V(7.6, 7.0, 0.7), R.ORANJE, 1, 0.8).vlak = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant:
		var v := -2.0 + 3.4 * absf(sin(l.x * 0.9 + 0.6)) + 1.4 * sin(l.x * 1.7)
		if l.y < v - 2.6: return [R.GOUD, 1]
		return [R.ORANJE, 2] if l.y < v else [R.BRUIN, 5]
	k.groep = 4
	k.bol(V(11.6, 20, 11.6), V(1.5, 1.5, 1.3), R.METAAL, 2)
	# de pijp omhoog
	k.groep = 5
	k.slang([V(0, 38, -4), V(0, 58, -4)], 4.4, z, 2)
	k.bus(V(0, 47, -4), 1.2, 5.4, 5.4, z, 1, 0.6)
	return k.plaat()

static func oven() -> Object:
	var k := Klei.new()
	k.draai(-30)
	var w := R.WIT
	# een oven met een ruit, knoppen, en een taartje erin
	k.doos(V(0, 20, 0), V(17, 20, 13), w, 1, 1.8)
	k.groep = 1
	k.doos(V(0, 40.4, 0), V(17.6, 1.3, 13.6), R.METAAL, 2, 0.8)
	for q: Array in [[-7, -5], [7, -5], [-7, 5], [7, 5]]:
		k.groep = 2
		k.bus(V(q[0], 42, q[1]), 0.7, 4.0, 4.0, R.INKT, 3, 0.4)
	k.groep = 3
	for i in 4: k.bus(V(-11 + i * 7.3, 34.4, 13.2), 0.9, 2.1, 2.1, [R.ROOD, P.BLAUW, P.BLAUW, P.BLAUW][i], 2, 0.5, V(90, 0, 0))
	k.groep = 4
	k.doos(V(0, 16, 13.0), V(13.6, 12, 1.2), R.METAAL, 2, 1.0)
	k.groep = 5
	k.doos(V(0, 15, 14.0), V(10.6, 8.6, 0.7), R.ORANJE, 2, 0.8).vlak = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant:
		if l.y < -2.6 and l.y > -6.0 and absf(l.x) < 6.4: return [R.BRUIN, 2]
		if l.y < 0.6 and l.y > -2.6 and absf(l.x) < 7.0 - absf(l.y + 1.0) * 0.8: return [R.GOUD, 1]
		if absf(l.y + 6.6) < 0.6: return [R.INKT, 2]
		return [R.ORANJE, 1] if l.y > 3.0 else null
	k.groep = 6
	k.staf(V(-10, 26, 15.6), V(10, 26, 15.6), 1.3, 1.3, R.METAAL, 3)
	return k.plaat()

static func trompet() -> Object:
	var k := Klei.new()
	k.maat = 0.92
	k.stel(V(0, 19, 0), V(-26, -14, 10))
	var g := R.GOUD
	k.groep = 1
	k.slang([V(-27, 5, 0), V(14, 5, 0)], [1.5, 2.0], g, 2)
	k.slang(Klei.bocht([V(4, 5, 0), V(10, 5, 0), V(13, 0, 0), V(9, -5, 0), V(-8, -5, 0), V(-13, 0, 0), V(-9, 5, 0)], 3), 1.7, g, 3, 0.3)
	k.bus(V(-27.6, 5, 0), 2.0, 1.4, 3.2, R.METAAL, 2, 0.5, V(0, 0, 90))
	k.groep = 2
	k.bus(V(20, 5, 0), 6.6, 2.2, 10.4, g, 2, 0.8, V(0, 0, -90)).glans = 1.0
	k.bus(V(24.4, 5, 0), 3.4, 3.4, 9.0, g, 4, 0.4, V(0, 0, -90)).weg = true
	# drie ventielen
	for i in 3:
		k.groep = 3 + i
		k.slang([V(-5.4 + i * 4.8, -7, 2.4), V(-5.4 + i * 4.8, 9, 2.4)], 2.2, g, 2)
		k.staf(V(-5.4 + i * 4.8, 9, 2.4), V(-5.4 + i * 4.8, 13, 2.4), 0.9, 0.9, R.METAAL, 2)
		k.bus(V(-5.4 + i * 4.8, 13.4, 2.4), 0.8, 2.0, 2.0, R.WIT, 1, 0.4)
	return k.plaat()

static func gitaar() -> Object:
	var k := Klei.new()
	k.stel(V(-7, 14, 0), V(-22, -12, -32))
	var o := R.ORANJE
	k.groep = 1
	k.plank(Klei.rondom([[-10, -6], [-8, 3], [-5.4, 7], [-7.4, 14], [0, 18.6], [7.4, 14], [5.4, 7], [8, 3], [10, -6], [6, -13], [0, -14.6], [-6, -13]], 3), 3.4, o, 2, 1.4).verf = func(l: Vector3) -> Variant:
		if l.z < 2.4: return [R.BRUIN, 3]
		var d := Vector2(l.x, l.y - 6.0).length()
		if d < 3.9: return [R.INKT, 4]
		return [R.WIT, 1] if d < 5.0 else null
	k.groep = 2
	k.doos(V(0, 30, 2.4), V(2.1, 17, 1.4), R.BRUIN, 4, 0.5).verf = func(l: Vector3) -> Variant: return [R.METAAL, 2] if fposmod(l.y, 4.4) < 0.8 else null
	k.groep = 3
	k.plank([[-3.0, 46], [-3.6, 54], [3.6, 54], [3.0, 46]], 1.4, R.BRUIN, 3, 0.6, V(0, 0, 1.6))
	for s: float in [-1.0, 1.0]: for y: float in [48.0, 51.6]: k.bol(V(s * 4.6, y, 1.6), V(1.4, 1.1, 1.1), R.WIT, 1)
	k.groep = 4
	k.doos(V(0, -6, 4.0), V(4.6, 1.3, 0.9), R.BRUIN, 4, 0.4)
	for x: float in [-1.2, 0.2, 1.6]: k.lijn(V(x, -6, 5.2), V(x, 46, 4.4), R.WIT[1])
	return k.plaat()

static func krokodil() -> Object:
	var k := Klei.new()
	k.draai(-24)
	var g := R.GROEN
	# laag en lang, met tanden die uitsteken, en een grote glimlach
	k.groep = 1
	k.slang([V(-10, 8, 0), V(-21, 6, -2), V(-29, 4, -7)], [7.4, 4.4, 0.8], g, 3, 2.0)
	for q: Array in [[-8, -7], [7, -7]]: k.slang([V(q[0], 7, q[1]), V(q[0] + 2.0, 1.6, q[1] - 3)], [3.0, 2.4], g, 4)
	k.groep = 2
	k.bol(V(-1, 9, 0), V(15, 7.6, 9.4), g, 3)
	k.vlek(V(0, 4, 5), V(15, 4.6, 8), P.WEI, 1)
	for i in 6: k.staf(V(-20 + i * 5.0, 10.4 + 5.0 * minf(1.0, i * 0.4), -0.6), V(-20.6 + i * 5.0, 14.0 + 5.0 * minf(1.0, i * 0.4), -0.6), 2.2, 0.6, g, 4, 0.8)
	for q: Array in [[-7, 8], [7, 8]]:
		k.groep = 3
		k.slang([V(q[0], 7, q[1]), V(q[0] + 2.4, 1.8, q[1] + 3.0)], [3.4, 2.8], g, 2)
		for z: float in [-1.6, 1.0, 3.4]: k.bol(V(q[0] + 4.4, 1.2, q[1] + 2.0 + z), V(1.7, 1.2, 1.1), R.WIT, 1)
	# kop en lange bek
	k.groep = 4
	k.bol(V(15, 13, 1), V(8.6, 7.4, 8.6), g, 2)
	k.doos(V(25, 12.4, 3), V(10, 3.0, 5.6), g, 2, 2.6).vloei = 3.0
	k.groep = 5
	k.doos(V(23.4, 7.4, 3), V(10.4, 2.0, 5.0), g, 3, 1.9)
	k.groep = 6
	for i in 4: k.staf(V(17.6 + i * 4.6, 9.8, 8.4), V(17.6 + i * 4.6, 7.0, 8.8), 1.3, 0.4, R.WIT, 1)
	k.groep = 4
	for z: float in [-3.0, 5.6]:
		k.bol(V(14, 19.6, z), V(3.8, 3.9, 3.6), g, 1, 1.0)
		k.op(V(15.4, 20.0, z + 2), 0.5, 0.0, [".ww.", "wXXw", "wXXw", ".ww."], {"X": Klei.OOG, "w": R.WIT[0]})
	k.bol(V(33, 15.4, 5.4), V(1.6, 1.3, 1.5), g, 1, 0.8)
	k.bol(V(33, 15.4, 0.6), V(1.6, 1.3, 1.5), g, 1, 0.8)
	return k.plaat()

static func vlinder() -> Object:
	var k := Klei.new()
	k.zweeft = 11.0
	k.stel(V(0, 17, 0), V(-34, -8, 12))
	var o := P.LILA
	var vleugel := func(l: Vector3) -> Variant:
		var d := Vector2(absf(l.x) - 14.0, l.y - 8.0).length()
		if d < 3.2: return [R.GOUD, 1]
		var e := Vector2(absf(l.x) - 11.0, l.y + 9.0).length()
		if e < 2.4: return [P.ROZE, 1]
		if Vector2(l.x / 23.0, (l.y - 1.0) / 17.5).length() > 0.86: return [o, 4]
		return 1 if absf(l.y - absf(l.x) * 0.55) < 0.6 else 0
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.plank(Klei.rondom([[s * 2, 0], [s * 8, -3], [s * 16, -6], [s * 15, -14], [s * 8, -16], [s * 3, -9]], 3), 0.9, o, 3, 0.5, V(0, 0, -1)).verf = vleugel
		k.groep = 2
		k.plank(Klei.rondom([[s * 2, 0], [s * 11, -2], [s * 21, 3], [s * 22, 13], [s * 14, 16], [s * 5, 10]], 3), 0.9, o, 2, 0.5).verf = vleugel
	k.groep = 3
	k.slang([V(0, -11, 2), V(0, 4, 3)], [1.6, 2.9], R.INKT, 2, 0.8)
	var m := V(0, 9.4, 4)
	k.groep = 4
	k.bol(m, V(5.4, 5.2, 4.8), P.PLEISTER, 1)
	for s: float in [-1.0, 1.0]:
		k.lijn(V(s * 1.6, 14, 4), V(s * 6.0, 21, 5), R.INKT[3])
		k.groep = 5
		k.bol(V(s * 6.2, 21.6, 5), V(1.5, 1.5, 1.5), R.INKT, 2)
	k.kijk(m, -1.8, 0.8, 3)
	k.kijk(m, 3.0, 0.8, 3)
	k.lach(m, 0.5, -2.6, R.BRUIN[4])
	return k.plaat()

static func schildpad() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var g := P.WEI
	# een schild met vakjes, vier pootjes en een lief kopje
	for q: Array in [[-10, -9], [9, -9]]: k.bol(V(q[0], 3, q[1]), V(5.0, 3.0, 4.0), g, 3)
	k.groep = 1
	k.staf(V(-16, 5, 0), V(-21, 3, 0), 2.0, 0.6, g, 2)
	k.groep = 2
	k.bol(V(-2, 8, 0), V(18, 15.4, 14.4), R.GROEN, 3).verf = func(l: Vector3) -> Variant:
		if l.y < 1.4: return [P.WEI, 1]
		var a := Vector2(l.x / 18.0, l.z / 14.4)
		var h := fposmod(atan2(a.y, a.x) / TAU * 6.0 + 0.5, 1.0)
		if absf(a.length() - 0.46) < 0.06 or (a.length() > 0.46 and (h < 0.10 or h > 0.90)): return [R.GROEN, 5]
		return -1 if a.length() < 0.40 else 0
	k.doos(V(0, -12, 0), V(50, 16, 50), g, 3, 0.1).weg = true
	k.groep = 3
	for q: Array in [[-10, 11], [8, 11]]: k.bol(V(q[0], 3, q[1]), V(5.0, 3.2, 4.4), g, 1)
	var m := V(20, 15, 4)
	k.groep = 4
	k.slang([V(13, 8, 2), V(19, 13, 4)], [4.6, 5.0], g, 2)
	k.bol(m, V(8.6, 8.0, 8.0), g, 1, 1.0)
	k.kijk(m, -2.6, 1.4, 5)
	k.kijk(m, 4.8, 1.4, 5)
	k.lach(m, 1.4, -3.8, g[5], 5)
	k.blos(m, -5.0, -2.6, P.ROZE[2])
	return k.plaat()

static func telefoon() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var r := R.ROOD
	# een ouderwetse telefoon met een draaischijf
	k.plank([[-17, 0], [-17, 5], [-11, 18], [11, 18], [17, 5], [17, 0]], 11, r, 2, 3.0)
	k.groep = 1
	k.bus(V(0, 11, 9.6), 1.6, 8.6, 8.6, R.WIT, 1, 0.8, V(66, 0, 0)).verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.z).length()
		var h := fposmod(atan2(l.z, l.x) / TAU * 10.0, 1.0) - 0.5
		if absf(d - 5.9) < 1.3 and absf(h) * d * TAU / 10.0 < 1.2: return [R.INKT, 2]
		return [r, 3] if d < 2.6 else null
	k.groep = 2
	for x: float in [-7.0, 7.0]: k.doos(V(x, 19, 0), V(1.6, 2.6, 5.0), r, 3, 0.8)
	k.groep = 3
	k.slang(Klei.bocht([V(-17, 21, 0), V(-9, 24.6, 0), V(9, 24.6, 0), V(17, 21, 0)], 3), 3.2, r, 1, 0.6)
	for s: float in [-1.0, 1.0]: k.bus(V(s * 17, 20, 0), 2.8, 5.4, 4.8, r, 2, 1.4)
	k.groep = 4
	k.slang(Klei.bocht([V(-17, 17, 4), V(-22, 9, 9), V(-20, 2, 13), V(-12, 1.4, 14)], 4), 1.1, R.INKT, 3, 0.2)
	return k.plaat()

static func robot() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.stel(V(0, 0, 0), V(0, -18, 0))
	var b := P.MINT
	# een blikken robot die zwaait
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 5.6, 11, 0), V(s * 5.6, 5, 0), 2.3, 2.3, R.METAAL, 4)
		k.doos(V(s * 6, 2.6, 2), V(4.4, 2.6, 6.0), b, 4, 1.4)
	k.groep = 2
	k.doos(V(0, 20, 0), V(11, 9.4, 7.6), b, 2, 2.0).glans = 1.0
	k.groep = 3
	k.doos(V(0, 20, 7.4), V(7.4, 6.0, 0.9), P.GROT, 4, 1.0)
	for q: Array in [[-3.6, 22.6, R.ROOD], [0.4, 22.6, R.GOUD], [4.2, 22.6, P.BLAUW]]: k.bol(V(q[0], q[1], 8.6), V(1.5, 1.5, 0.9), q[2], 1)
	k.doos(V(0, 17, 8.4), V(5.4, 1.1, 0.5), R.GROEN, 1, 0.3)
	# armen van slang
	for s: float in [-1.0, 1.0]:
		k.groep = 4 if s < 0 else 5
		var l := [V(s * 11, 24, 0), V(s * 17, 20, 3), V(s * 18, 12, 5)] if s < 0 else [V(s * 11, 24, 0), V(s * 18, 26, 3), V(s * 21, 35, 4)]
		k.slang(Klei.bocht(l, 4), 2.0, R.METAAL, 3, 0.0)
		for i in k.vormen.size(): if k.vormen[i].g == k.groep: k.vormen[i].toon = 2 + i % 2
		k.bol(l[2], V(3.5, 3.5, 3.3), R.GOUD, 2)
	# de kop met een antenne
	k.groep = 6
	k.staf(V(0, 29, 0), V(0, 33, 0), 2.6, 2.6, R.METAAL, 4)
	k.groep = 7
	k.doos(V(0, 40, 0), V(12, 8.4, 8.6), b, 1, 2.4).glans = 1.0
	for s: float in [-1.0, 1.0]: k.bus(V(s * 12.6, 40, 0), 1.3, 3.2, 3.2, R.ROOD, 2, 0.6, V(0, 0, 90))
	k.groep = 8
	for s: float in [-1.0, 1.0]:
		k.bus(V(s * 5.0, 41.6, 8.6), 0.9, 3.7, 3.7, R.GOUD, 1, 0.5, V(90, 0, 0))
		k.op(V(s * 5.0, 41.6, 9.6), 0.5, 0.0, ["XX", "XX"], {"X": R.INKT[4]})
	k.op(V(0, 35.4, 9), 0.5, 0.0, ["X.X.X.X", "XXXXXXX", "X.X.X.X"], {"X": P.GROT[5]})
	k.groep = 9
	k.staf(V(0, 48, 0), V(0, 55, 0), 0.8, 0.8, R.METAAL, 3)
	k.bol(V(0, 57, 0), V(2.5, 2.5, 2.5), R.ROOD, 2).glans = 2.0
	return k.plaat()

static func lantaarn() -> Object:
	var k := Klei.new()
	k.draai(-26)
	var m := P.GROT
	# een lantaarn met een kaars erin, en een ring om hem vast te houden
	k.doos(V(0, 2, 0), V(11.4, 2.0, 11.4), m, 4, 0.8)
	k.groep = 1
	k.doos(V(0, 18, 0), V(8.6, 14, 8.6), R.GOUD, 0, 0.5).vlak = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant:
		var u := l.x if absf(l.z) > 8.0 else l.z
		if absf(u) < 2.0 and l.y < -4.0: return [R.WIT, 1]
		if Vector2(u * 1.5, (l.y - 0.4) * 0.8).length() < 3.4: return [R.ORANJE, 2] if Vector2(u * 1.5, (l.y + 0.8) * 1.2).length() > 1.9 else [R.GOUD, 1]
		return 1 if Vector2(u, l.y).length() > 8.4 else 0
	k.groep = 2
	for x: float in [-8.8, 8.8]: for z: float in [-8.8, 8.8]: k.doos(V(x, 18, z), V(1.1, 15, 1.1), m, 4, 0.4)
	k.groep = 3
	k.doos(V(0, 33, 0), V(11, 1.6, 11), m, 3, 0.8)
	k.bus(V(0, 38, 0), 3.9, 9.6, 3.4, m, 3, 0.8)
	k.bol(V(0, 43, 0), V(3.0, 2.0, 3.0), m, 2)
	k.groep = 4
	k.T = Transform3D.IDENTITY
	k.ring(V(0, 49, 0), 5.4, 1.2, R.METAAL, 3, V(90, 0, 0))
	return k.plaat()

static func ketel() -> Object:
	var k := Klei.new()
	k.maat = 0.95
	k.draai(-16)
	var b := P.BLAUW
	# een fluitketel die kookt
	k.groep = 1
	k.slang(Klei.bocht([V(-11, 24, 0), V(-13, 37, 0), V(0, 43, 0), V(13, 37, 0), V(11, 24, 0)], 3), 2.2, P.HOUT, 4, 0.3)
	k.groep = 2
	k.slang([V(13, 13, 0), V(21, 20, 0), V(26, 29, 0)], [4.8, 3.4, 2.6], b, 2, 1.0)
	k.bus(V(26.8, 30.4, 0), 1.4, 3.0, 3.0, R.METAAL, 2, 0.5, V(0, 0, -28))
	k.groep = 3
	k.bol(V(0, 13, 0), V(18, 14.4, 17), b, 2).glans = 2.0
	k.doos(V(0, -9.6, 0), V(40, 10, 40), b, 4, 0.1).weg = true
	k.groep = 4
	k.bol(V(0, 25, 0), V(10.4, 3.4, 9.8), b, 1)
	k.bol(V(0, 29.4, 0), V(2.9, 2.5, 2.9), P.HOUT, 4)
	k.T = Transform3D.IDENTITY
	k.pix(V(32, 38, 0), ["...w..", "..ww.w", ".ww.ww", ".w.ww.", "ww.w..", "w....."], {"w": Color(1, 1, 1, 0.9)}, true)
	return k.plaat()

static func tractor() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.draai(-28)
	var r := R.ROOD
	# een trekker: klein wiel voor, groot wiel achter
	var wiel := func(x: float, z: float, s: float, g: int) -> void:
		k.groep = g
		k.bus(V(x, s, z), 3.0, s, s, R.INKT, 3, 1.3, V(90, 0, 0)).verf = func(l: Vector3) -> int: return 1 if fposmod(atan2(l.z, l.x) * s * 0.34, 1.4) < 0.5 and Vector2(l.x, l.z).length() > s * 0.76 else 0
		k.bus(V(x, s, z + 2.6), 1.0, s * 0.52, s * 0.52, R.GOUD, 2, 0.6, V(90, 0, 0))
	wiel.call(-12.0, -10.0, 12.0, 1)
	wiel.call(17.0, -8.0, 7.0, 1)
	k.groep = 2
	k.doos(V(10, 19, 0), V(14, 6.4, 6.0), r, 2, 2.0).glans = 1.0
	k.doos(V(-10, 17, 0), V(8, 5.4, 7.0), r, 3, 1.4)
	k.groep = 3
	for i in 3: k.doos(V(24.0, 16.4 + i * 2.6, 0), V(0.5, 0.7, 4.4), R.INKT, 3, 0.2)
	for z: float in [-4.6, 4.6]: k.bol(V(24, 23, z), V(1.3, 1.6, 1.6), R.GOUD, 1)
	# cabine en uitlaat
	k.groep = 4
	k.doos(V(-10, 31, 0), V(8.0, 9.6, 7.6), P.WATER, 1, 0.8).verf = func(l: Vector3) -> Variant:
		var u := l.x if absf(l.z) > 7.0 else l.z
		if absf(u) > 6.2 or absf(l.y) > 8.4: return [r, 2]
		return -1 if fposmod(u + l.y, 9.0) < 2.4 else 0
	k.groep = 5
	k.doos(V(-10, 41.4, 0), V(9.8, 1.4, 9.4), r, 1, 0.9)
	k.groep = 6
	k.slang([V(11, 25, 2), V(11, 36, 2)], 1.3, R.METAAL, 4)
	wiel.call(-12.0, 10.4, 12.0, 7)
	wiel.call(17.0, 8.4, 7.0, 8)
	return k.plaat()

static func aardbei() -> Object:
	var k := Klei.new()
	k.stel(V(0, 0, 0), V(0, 0, 8))
	var r := R.ROOD
	k.slang([V(0, 5, 0), V(0, 14, 0), V(0, 25, 0)], [3.4, 10.4, 14.0], r, 2, 4.0)
	for w in k.vormen: w.verf = func(l: Vector3) -> Variant:
		var h := atan2(l.z, l.x) / TAU * 11.0
		var rij := floori(l.y / 5.0)
		var u := fposmod(h + 0.5 * posmod(rij, 2), 1.0) - 0.5
		return [R.GOUD, 1] if Vector2(u * 6.0, fposmod(l.y, 5.0) - 2.5).length() < 1.0 else null
	k.vormen[-1].glans = 2.0
	k.groep = 1
	for i in 7:
		var h := TAU * i / 7.0 + 0.4
		R.blad(k, V(0, 37.4, 0), V(cos(h) * 14.0, 34.0, sin(h) * 14.0), 6.4, R.GROEN, 2 + i % 2, Vector3.UP)
	k.staf(V(0, 37, 0), V(1, 44, 0), 1.4, 1.2, R.GROEN, 4)
	return k.plaat()

static func citroen() -> Object:
	var k := Klei.new()
	var g := R.GOUD
	# een hele citroen, met een halve ervoor
	k.stel(V(-6, 14, -4), V(0, -20, 18))
	var korrel := func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 1.5), floori(l.y / 1.5) * 31 + floori(l.z / 1.8), 5) < 0.09 else 0
	k.bol(V(0, 0, 0), V(16.4, 12.6, 12.6), g, 1).verf = korrel
	for s: float in [-1.0, 1.0]: k.bol(V(s * 15.6, 0, 0), V(4.4, 3.9, 3.9), g, 1, 3.0)
	k.vormen[0].glans = 2.0
	k.groep = 1
	k.stel(V(13, 9.6, 12), V(-20, 24, 0))
	k.bol(V(0, 0, 0), V(10.4, 10.0, 10), g, 1).verf = korrel
	k.doos(V(0, 0, 12), V(30, 30, 11), g, 0, 0.1).weg = true
	k.vormen[-1].verf = func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.y).length()
		if d > 8.6: return [g, 1]
		if d > 7.4: return [R.WIT, 1]
		return [R.WIT, 1] if fposmod(atan2(l.y, l.x) / TAU * 8.0, 1.0) < 0.17 or d < 1.2 else [g, 0]
	k.groep = 2
	k.stel()
	R.blad(k, V(-20, 20, -6), V(-10, 32, -6), 7.4, R.GROEN, 2, V(0, 0.4, 0.9))
	return k.plaat()
