# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 20, de laatste leeswoorden van Los die je kunt tekenen: man uk heer koor buil jeuk pijn kin lol mol ram rog poort paar peen raap bas kiem kier pad rijst wok lap hoop kuip puin pier.
## `vader` is papa, en `boef` is de dief.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doen := preload("res://onderdelen/woorden/groep19.gd")
const Hoe := preload("res://onderdelen/woorden/groep18.gd")
const Dief := preload("res://onderdelen/woorden/groep13.gd")

static func tabel() -> Dictionary: return {"man": man, "uk": uk, "heer": heer, "koor": koor, "buil": buil, "jeuk": jeuk, "pijn": pijn, "kin": kin, "lol": lol, "mol": mol, "ram": ram, "rog": rog,
	"poort": poort, "paar": paar, "peen": peen, "raap": raap, "contrabas": bas, "kiem": kiem, "kier": kier, "pad": pad, "rijst": rijst, "wok": wok, "lap": lap, "hoop": hoop, "kuip": kuip, "puin": puin,
	"pier": pier, "vader": Hoe.papa, "boef": Dief.dief}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

const M := Vector3(0, 24, 8)
const ROOD_HUID := [Color("#FFD9CE"), Color("#F9BBAF"), Color("#EE9A90"), Color("#D67C78"), Color("#B46068"), Color("#8E4C58")]

static func man() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	var m := V(0, 41, 1)
	Doen._fig(k, V(0, 18, 0), V(0, 25, 0), m, [[V(-5, 10, 1), V(-5.6, 3, 1)], [V(5, 10, 1), V(5.6, 3, 1)]], [[V(-13, 19, 2), V(-12, 12, 4)], [V(14, 26, 2), V(18, 36, 3)]])
	Doen._snoet(k, m, ["X....X", ".XXXX."])
	return k.plaat()

static func uk() -> Object:
	var k := Klei.new()
	# een heel klein mannetje met een luier en een speen
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.slang([V(s * 6, 6, 1), V(s * 13, 5, 9)], [4.2, 3.6], R.HUID, 1)
		k.bol(V(s * 14.4, 5, 13), V(3.9, 4.4, 2.9), R.HUID, 1, 0.8)
	k.groep = 3
	k.bol(V(0, 8, 0), V(11, 8.4, 9.4), R.WIT, 1)
	k.groep = 4
	k.bol(V(0, 17, 0), V(9.4, 8.0, 8.0), R.HUID, 1)
	k.doos(V(0, 2, 0), V(20, 9.4, 20), R.HUID, 2, 0.1).weg = true
	for s: float in [-1.0, 1.0]:
		k.groep = 5
		k.slang([V(s * 8, 20, 1), V(s * 15, 22, 4), V(s * 18, 27, 5)], [3.2, 2.9, 2.6], R.HUID, 1, 0.5)
		k.bol(V(s * 18.8, 29, 5), V(3.0, 2.9, 2.8), R.HUID, 1)
	var m := V(0, 35, 2)
	k.groep = 6
	k.bol(m, V(14, 13, 12), R.HUID, 1)
	for s: float in [-1.0, 1.0]: k.bol(m + V(s * 14, -0.6, -1), V(2.6, 3.4, 2.1), R.HUID, 2)
	k.lijn(m + V(0, 12, 0), m + V(1.4, 17, 0), R.BRUIN[4])
	k.lijn(m + V(1.4, 17, 0), m + V(-1.4, 18, 0), R.BRUIN[4])
	k.kijk(m, -5.0, 1.4, 5)
	k.kijk(m, 6.0, 1.4, 5)
	k.blos(m, -8.4, -3.4, P.ROZE[1])
	k.blos(m, 9.4, -3.4, P.ROZE[1])
	k.groep = 7
	k.bus(m + V(0, -6.0, 11.6), 1.0, 4.6, 4.6, P.BLAUW, 2, 0.6, V(80, 0, 0))
	k.ring(m + V(0, -7.6, 14.0), 2.6, 0.9, R.GOUD, 2, V(80, 0, 0))
	return k.plaat()

static func heer() -> Object:
	var k := Klei.new()
	Doen._man(k)
	# een hoge hoed, een oogglas, een krulsnor en een strik
	k.op(M, -7.0, 7.0, [".XX.", "XXoX", "XXXX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
	k.op(M, 8.0, 7.0, ["..gggg..", ".g....g.", "g..XX..g", "g.XXoX.g", "g.XXXX.g", "g..XX..g", ".g....g.", "..gggg.."], {"X": Klei.OOG, "o": Color.WHITE, "g": R.GOUD[3]})
	k.lijn(V(12, 27, 10), V(17, 12, 8), R.GOUD[3])
	for s: float in [-1.0, 1.0]:
		k.groep = 5
		k.slang(Klei.bocht([V(0, 20, 11), V(s * 6, 19, 11), V(s * 11, 20.4, 9), V(s * 13, 24.4, 8)], 3), [2.2, 2.4, 2.4, 2.3, 2.0, 1.7, 1.4, 1.0, 0.7, 0.4], R.BRUIN, 4, 0.4)
	k.op(M, 0.5, -10.4, ["X..X", ".XX."], {"X": R.INKT[4]})
	k.groep = 6
	k.bol(V(0, 41, -4), V(21, 2.2, 17), R.INKT, 3)
	k.groep = 7
	k.bus(V(0, 49, -4), 7.6, 12.4, 13.4, R.INKT, 3, 1.4)
	k.bus(V(0, 44.6, -4), 2.2, 12.9, 13.0, R.ROOD, 3, 0.5)
	k.groep = 8
	for s: float in [-1.0, 1.0]: k.plank([[0, 0], [s * 9.0, 4.6], [s * 9.0, -4.6]], 1.6, R.ROOD, 2, 1.0, V(0, 3.6, 11))
	k.bol(V(0, 3.6, 12), V(2.4, 2.4, 2.0), R.ROOD, 1)
	k.maat = 0.88
	return k.plaat()

static func koor() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	# drie hoofdjes die samen zingen
	var n := 1
	for q: Array in [[-17, 15, -4, 0.94, P.LILA], [17, 15, -4, 0.94, P.MINT], [0, 17, 6, 1.0, R.GOUD]]:
		var s: float = q[3]
		k.groep = n
		k.bol(V(q[0], 4, q[2] - 2), V(10.4, 7.0, 7.4), q[4], 2)
		var m := V(q[0], q[1] + 4, q[2])
		k.groep = n + 1
		k.bol(m, V(10.4, 11, 9.0) * s, R.HUID, 1)
		for z: float in [-1.0, 1.0]: k.bol(m + V(z * 10.4, 0.4, -1) * s, V(2.2, 3.0, 1.8) * s, R.HUID, 2)
		k.groep = n + 2
		k.bol(m + V(0, 0.4, 9.0) * s, V(1.9, 1.7, 1.8), R.HUID, 2)
		for h: Array in [[-2, 4], [0, 5.4], [2.4, 4]]: k.lijn(m + V(h[0] * 0.5, 10, 0), m + V(h[0] * 1.5, 10 + h[1], 0), R.BRUIN[4])
		for z: float in [-1.0, 1.0]: k.op(m, z * 4.4 + 0.5, 2.4, [".XX.", "X..X"], {"X": Klei.OOG})
		k.op(m, 0.5, -5.0, [".XXXX.", "XXXXXX", "XXrrXX", ".XXXX."], {"X": R.INKT[4], "r": P.ROZE[3]})
		n += 4
	# een blad muziek voor de middelste
	k.groep = 20
	k.plank([[-10, 0], [-10, 7], [0, 6.0], [10, 7], [10, 0], [0, -1]], 0.7, R.WIT, 1, 0.3, V(0, 2.4, 17), V(-24, 0, 0)).verf = func(l: Vector3) -> Variant: return [P.STEEN, 3] if fposmod(l.y, 2.4) < 0.8 and absf(l.x) > 1.4 and absf(l.x) < 8.6 and l.y > 1.0 else null
	for q: Array in [[-26, 40, P.BLAUW[4]], [25, 42, R.ROOD[2]], [-1, 47, R.GOUD[3]]]: k.pix(V(q[0], q[1], 0), ["..XX", "..X.", "..X.", "XXX.", "XX.."], {"X": q[2]}, true)
	return k.plaat()

static func buil() -> Object:
	var k := Klei.new()
	Doen._man(k)
	k.op(M, -7.0, 7.0, ["X...X", ".X.X.", "..X..", ".X.X.", "X...X"], {"X": Klei.OOG})
	k.op(M, 8.0, 7.0, ["X...X", ".X.X.", "..X..", ".X.X.", "X...X"], {"X": Klei.OOG})
	k.op(M, 0.5, -8.0, ["..XX...XX...", "XX..XXX..XXX"], {"X": R.INKT[4]})
	# een dikke rode bult met een pleister, en sterretjes
	k.groep = 6
	k.bol(V(5, 45, -2), V(9.4, 8.4, 8.0), ROOD_HUID, 2, 0.0, V(0, 0, -10)).glans = 1.0
	k.op(V(5, 45, 6), 0.5, 5.0, ["ZZ....ZZ", "ZZZ..ZZZ", ".ZZwwZZ.", "..wwww..", ".ZZwwZZ.", "ZZZ..ZZZ", "ZZ....ZZ"], {"Z": P.ZAND[2], "w": R.WIT[1]})
	for q: Array in [[-17, 51], [20, 54], [-4, 59], [24, 42]]: k.pix(V(q[0], q[1], 0), ["..y..", "yyyyy", ".yyy.", ".y.y."], {"y": R.GOUD[2]}, true)
	return k.plaat()

static func jeuk() -> Object:
	var k := Klei.new()
	Doen._man(k)
	Doen._ogen(k, "neer")
	k.op(M, 0.5, -8.0, ["XXXXXXXXXX", "XwwXwwXwwX", "XXXXXXXXXX"], {"X": R.INKT[4], "w": Color.WHITE})
	for q: Array in [[-13, 2], [-10, -5], [12, -6], [14, 4], [-3, 13], [-8, 16], [-15, 9]]: k.op(M, q[0], q[1], [".r.", "rRr", ".r."], {"r": R.ROOD[1], "R": R.ROOD[2]})
	# een hand die krabt, en een vlooitje dat wegspringt
	k.groep = 7
	k.slang([V(25, 12, 4), V(25, 30, 2)], [4.0, 3.6], R.TRUI, 2)
	k.groep = 8
	k.bol(V(23, 36, 2), V(4.4, 4.6, 3.6), R.HUID, 1)
	for i in 4: k.staf(V(21.4 - i * 0.4, 38.4 - i * 2.2, 4 - i * 0.6), V(13.6 - i * 0.4, 41 - i * 2.2, 5 - i * 0.6), 1.5, 1.3, R.HUID, 1)
	k.pix(V(-20, 50, 0), ["X...X", ".XXX.", "XXXXX", "X.X.X"], {"X": R.INKT[4]}, true)
	for q: Array in [[-13, 47], [-14, 51], [-16, 54]]: k.pix(V(q[0], q[1], 0), ["X"], {"X": R.INKT[1]}, true)
	return k.plaat()

static func pijn() -> Object:
	var k := Klei.new()
	Doen._man(k)
	for s: float in [-1.0, 1.0]:
		k.op(M, s * 7.4 + 0.5, 6.0, ["X....X", ".XXXX."], {"X": Klei.OOG})
		k.op(M, s * 7.4 + 0.5, 12.0, ["....XX", "..XXX.", "XXX..."] if s < 0 else ["XX....", ".XXX..", "...XXX"], {"X": R.BRUIN[4]})
	k.op(M, -2.5, -8.0, ["..XXXX", "XX...."], {"X": R.INKT[4]})
	# kiespijn: een dikke wang, en een doek met stippen om zijn hoofd met een strik
	k.groep = 5
	k.bol(V(13, 15, 5), V(8.6, 8.0, 7.4), ROOD_HUID, 1)
	k.groep = 6
	var stip := func(_q: Vector3, pixel: Vector2i) -> Variant:
		var r := floori(pixel.y / 4.0)
		return [P.BLAUW, 3] if posmod(pixel.y, 4) < 2 and posmod(pixel.x + r * 3, 6) < 2 else null
	var l: Array = []
	for i in 25: l.append(V(cos(TAU * i / 24.0) * 19.0, 23 + sin(TAU * i / 24.0) * 22.0, -1.0 + 5.4 * absf(sin(TAU * i / 24.0)) * float(i > 12)))
	k.slang(l, 2.9, R.WIT, 1, 0.4)
	for w in k.vormen: if w.g == 6: w.verf = stip
	k.groep = 7
	for s: float in [-1.0, 1.0]: k.plank([[0, 0], [s * 9.0, 9.0], [s * 10.4, 1.0]], 1.6, R.WIT, 1, 1.0, V(0, 46, -1)).verf = stip
	k.groep = 8
	k.bol(V(0, 46, 0), V(2.9, 2.6, 2.4), R.WIT, 1)
	return k.plaat()

static func kin() -> Object:
	var k := Klei.new()
	Doen._man(k)
	Doen._ogen(k, "neer", 9.0)
	k.op(M, 0.5, -3.4, ["X......X", ".XXXXXX."], {"X": R.INKT[4]})
	# een kin om trots op te zijn, en een vinger die hem aanwijst
	k.groep = 1
	k.bol(V(0, 6.4, 3), V(10.4, 8.0, 9.0), R.HUID, 1, 6.0)
	k.groep = 8
	k.bol(V(20, 3, 14), V(5.2, 4.9, 4.2), R.HUID, 1)
	k.staf(V(17, 4.4, 15), V(9.4, 7.0, 15), 2.0, 1.8, R.HUID, 1)
	k.bol(V(17, 7.4, 15), V(2.2, 2.0, 2.0), R.HUID, 1)
	k.groep = 9
	k.slang([V(26, -1, 12), V(24.4, 0.4, 13)], [4.2, 4.2], R.TRUI, 2)
	return k.plaat()

static func lol() -> Object:
	var k := Klei.new()
	Doen._man(k)
	for s: float in [-1.0, 1.0]: k.op(M, s * 7.4 + 0.5, 8.0, ["XX...", "..XX.", "....X", "..XX.", "XX..."] if s < 0 else ["...XX", ".XX..", "X....", ".XX..", "...XX"], {"X": Klei.OOG})
	k.op(M, 0.5, -7.0, ["XXXXXXXXXXXXXXXX", "XwwwwwwwwwwwwwwX", "XXwwwwwwwwwwwwXX", ".XXXXXXXXXXXXXX.", ".XXXXrrrrrrXXXX.", "..XXrrrrrrrrXX..", "...XXrrrrrrXX...", ".....XXXXXX....."], {"X": R.INKT[4], "w": Color.WHITE, "r": P.ROZE[3]})
	for s: float in [-1.0, 1.0]:
		k.groep = 7
		k.bol(V(s * 17, 33, 4), V(2.4, 2.6, 2.0), P.WATER, 3, 0.8)
		k.staf(V(s * 16, 34, 4), V(s * 13, 36, 5), 1.6, 0.4, P.WATER, 3, 0.8)
		k.bol(V(s * 21, 41, 2), V(1.9, 2.1, 1.6), P.WATER, 3)
		k.op(M, s * 13.0 + 0.5, -0.4, ["rrrr", "rrrr"], {"r": P.ROZE[2]})
	return k.plaat()

static func mol() -> Object:
	var k := Klei.new()
	var v := P.GROT
	# een mol die uit zijn hoop komt
	k.groep = 1
	k.bol(V(0, 0, 0), V(25, 13, 17), R.BRUIN, 4).verf = R.blaadjes(6, 2.2)
	k.doos(V(0, -20, 0), V(60, 20, 60), R.BRUIN, 5, 0.1).weg = true
	k.groep = 2
	k.bol(V(0, 20, 1), V(13, 15, 11), v, 3)
	k.groep = 3
	var m := V(0, 29, 4)
	k.bol(m, V(12, 10, 10), v, 3)
	k.slang([m + V(0, -2, 8), m + V(0, -1, 15)], [4.9, 2.6], v, 2, 1.6)
	k.groep = 4
	k.bol(m + V(0, -0.4, 17.4), V(3.0, 2.6, 2.4), P.ROZE, 2).glans = 1.0
	for s: float in [-1.0, 1.0]:
		k.op(m, s * 6.0 + 0.5, 3.4, ["X..X", ".XX."], {"X": R.INKT[5]})
		# grote graafpoten over de rand
		k.groep = 5 if s < 0 else 6
		k.bol(V(s * 14, 12, 12), V(6.4, 4.0, 5.0), P.ROZE, 2)
		for i in 4: k.staf(V(s * 14 - 4.5 + i * 3.0, 11, 15), V(s * 14 - 5.4 + i * 3.6, 8.0, 18.4), 1.5, 0.7, P.ROZE, 1)
	k.groep = 7
	for q: Array in [[-23, 1.6, 9, 2.9], [22, 1.4, 11, 2.6], [-15, 1.2, 16, 2.2]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], R.BRUIN, 3)
	return k.plaat()

static func ram() -> Object:
	var k := Klei.new()
	var w := P.PLEISTER
	# recht van voren, met twee grote krulhorens
	for q: Array in [[-10, -14], [11, -14]]: k.staf(V(q[0], 11, q[1]), V(q[0], 1.6, q[1]), 2.7, 2.5, R.INKT, 3)
	k.groep = 1
	for q: Array in [[0, 22, -10, 15.0], [-11, 20, -9, 9.0], [11, 20, -9, 9.0], [-8, 31, -9, 8.0], [8, 31, -9, 8.0], [0, 34, -9, 8.0], [-8, 13, -5, 7.4], [8, 13, -5, 7.4], [0, 12, -3, 7.4]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], w, 1, 0.8)
	k.groep = 2
	for q: Array in [[-7, 1], [7, 1]]: k.staf(V(q[0], 9, q[1]), V(q[0], 1.6, q[1]), 2.8, 2.6, R.INKT, 2)
	var m := V(0, 24, 6)
	k.maat = 0.95
	k.groep = 4
	k.bol(m, V(8.4, 9.4, 7.0), R.INKT, 1)
	k.bol(m + V(0, -5.4, 3.0), V(5.6, 4.6, 5.0), R.INKT, 1, 2.0)
	k.groep = 7
	for q: Array in [[-4, 9, 3.6], [4, 9, 3.6], [0, 10.4, 4.2]]: k.bol(m + V(q[0], q[1], -1), Vector3.ONE * q[2], w, 1, 0.8)
	for s: float in [-1.0, 1.0]:
		k.groep = 5 if s < 0 else 6
		var l: Array = []
		for i in 15:
			var t := i / 14.0
			var h := deg_to_rad(lerpf(128.0, -196.0, t))
			var r := lerpf(9.6, 6.0, t)
			l.append(m + V(s * (14.4 + cos(h) * r), 1.0 + sin(h) * r, -2.0 + t * 5.0))
		k.slang(l, [3.9, 3.9, 3.9, 3.8, 3.7, 3.5, 3.3, 3.1, 2.9, 2.6, 2.3, 2.0, 1.7, 1.3, 0.8], R.BRUIN, 2, 0.2)
		var nr := 0
		for v in k.vormen:
			if v.g != k.groep: continue
			v.toon = 1 + nr % 2
			v.los = true                              # de schaduw van kop en lijf is genoeg
			nr += 1
		k.kijk(m, s * 4.0 + 0.5, 1.4, 4)
	k.op(m, 0.5, -5.4, ["X....X", ".XXXX."], {"X": R.INKT[5]})
	return k.plaat()

static func rog() -> Object:
	var k := Klei.new()
	k.zweeft = 9.0
	k.maat = 0.94
	k.stel(V(0, 6, 0), V(0, -14, 0))
	var b := P.BLAUW
	# een platte vis met vleugels, een dunne staart en een lach
	k.groep = 1
	k.slang(Klei.bocht([V(0, 4, -12), V(6, 6, -24), V(0, 10, -34), V(8, 12, -42)], 4), [2.9, 2.6, 2.3, 2.0, 1.8, 1.6, 1.4, 1.2, 1.1, 1.0, 0.9, 0.8, 0.6], b, 4, 0.3)
	k.groep = 2
	k.plank(Klei.rondom([[0, -17], [-10, -10], [-29, 1], [-17, 9], [-6, 15], [0, 16], [6, 15], [17, 9], [29, 1], [10, -10]], 4), 2.4, b, 3, 2.0, V(0, 4, 0), V(90, 0, 0))
	k.bol(V(0, 4, 2), V(13, 6.4, 15), b, 3, 3.0)
	for q: Array in [[-13, 5.4, -1, 2.2], [12, 5.4, -3, 2.6], [-7, 9, -6, 2.4], [7, 9.4, -5, 1.9], [-19, 5, 1, 1.7], [19, 5, 2, 1.7]]: k.vlek(V(q[0], q[1], q[2]), V(q[3], 4, q[3]), P.WATER, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 3
		k.bol(V(s * 5.6, 9.4, 9), V(3.4, 3.4, 3.2), b, 2)
		k.op(V(s * 5.6, 9.8, 12), 0.5, 0.0, [".ww.", "wXXw", "wXXw", ".ww."], {"X": Klei.OOG, "w": R.WIT[0]})
	k.op(V(0, 4.4, 16), 0.5, 4.0, ["X......X", ".XXXXXX."], {"X": b[5]})
	return k.plaat()

static func poort() -> Object:
	var k := Klei.new()
	k.maat = 0.93
	k.draai(-24)
	var steen := func(l: Vector3) -> Variant:
		var d := Vector2(l.x, l.y - 24.0).length() if l.y > 24.0 else absf(l.x)
		if d < 17.4 and d > 12.0: return [P.STEEN, 1 if fposmod((atan2(l.y - 24.0, l.x) * 4.4 if l.y > 24.0 else l.y / 5.0), 1.0) > 0.16 else 3]
		var r := floori(l.y / 5.0)
		return 1 if fposmod(l.y, 5.0) < 0.9 or fposmod(l.x + l.z + 40.0 + (4.0 if r % 2 else 0.0), 8.0) < 0.9 else 0
	var om: Array = [[-23, 0], [-23, 46], [23, 46], [23, 0], [12.4, 0]]
	for i in 9: om.append([cos(PI * i / 8.0) * 12.4, 24 + sin(PI * i / 8.0) * 12.4])
	om.append([-12.4, 0])
	k.plank(om, 5.0, P.ROTS, 1, 0.5).verf = steen
	for i in 5: k.doos(V(-20 + i * 10.0, 48.4, 0), V(3.0, 3.0, 5.2), P.ROTS, 1, 0.5)
	# twee houten deuren, een op een kier
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		var oud := k.T
		k.T = oud * Transform3D(Basis(Vector3.UP, deg_to_rad(-6.0 if s < 0 else 38.0)), V(s * 12.0, 0, 1))
		var d: Array = [[0, 0], [-s * 11.6, 0], [-s * 11.6, 35.6]]
		for i in 5: d.append([-s * 11.6 + s * 11.6 * sin(PI * 0.5 * (i + 1) / 5.0), 24 + 11.6 * cos(PI * 0.5 * (i + 1) / 5.0)])
		k.plank(d, 1.2, R.BRUIN, 3, 0.4).verf = func(l: Vector3) -> Variant:
			if absf(l.y - 9.0) < 1.3 or absf(l.y - 25.0) < 1.3: return [R.INKT, 2]
			return 1 if fposmod(l.x + 20.0, 3.9) < 0.8 else 0
		k.T = oud
	return k.plaat()

static func paar() -> Object:
	var k := Klei.new()
	# een paar klompen, naast elkaar
	for q: Array in [[V(11.0, 0, -7.0), 1], [V(-11.0, 0, 7.0), 5]]:
		k.draai(-52, q[0])
		var g := R.GOUD
		k.groep = q[1]
		k.bol(V(0, 7.4, 0), V(18, 7.4, 7.4), g, 2)
		k.bol(V(10, 9.4, 0), V(9.0, 7.4, 7.2), g, 2, 3.0)
		k.slang([V(15, 9, 0), V(21, 14, 0)], [4.6, 1.9], g, 2, 2.4)
		k.bol(V(-10, 10, 0), V(8.0, 8.4, 7.0), g, 2, 3.0)
		k.doos(V(0, -5, 0), V(40, 5.6, 20), g, 3, 0.1).weg = true
		k.bol(V(-7.0, 17, 0), V(9.4, 9.0, 5.2), R.BRUIN, 4).weg = true
		k.vlek(V(9, 17, 0), V(3.0, 3.0, 3.0), R.ROOD, 2)
		k.vlek(V(14, 15, -4), V(2.0, 2.4, 2.0), P.BLAUW, 3)
		k.vlek(V(14, 15, 4), V(2.0, 2.4, 2.0), P.BLAUW, 3)
	return k.plaat()

static func peen() -> Object:
	var k := Klei.new()
	# een bosje peentjes met loof en een touwtje
	var n := 1
	for q: Array in [[-10, -4, 14.0], [10, -4, -14.0], [-4, 2, 5.0], [5, 4, -5.0]]:
		k.groep = n
		n += 1
		k.stel(V(0, 30, 0), V(-8, 0, q[2] * -1.5))
		k.slang([V(q[0] * 0.3, 0, q[1]), V(q[0] * 0.3, -14, q[1]), V(q[0] * 0.3, -28, q[1])], [5.0, 3.9, 0.8], R.ORANJE, 2, 1.0)
		for w in k.vormen.slice(-2): w.verf = func(l: Vector3) -> int: return 1 if fposmod(l.y + l.x * 0.2, 5.4) < 0.9 else 0
	k.T = Transform3D.IDENTITY
	for q: Array in [[-14, 52, 0, 5.0], [14, 52, 0, 5.0], [-6, 57, -2, 5.4], [6, 57, -2, 5.4], [0, 50, 5, 5.0], [-18, 43, 3, 4.6], [18, 43, 3, 4.6]]:
		k.groep = n
		n += 1
		k.slang([V(0, 31, 1), V(q[0] * 0.5, 40, q[2] * 0.5)], 1.1, R.GROEN, 3)
		R.blad(k, V(q[0] * 0.45, 38, q[2] * 0.5), V(q[0], q[1], q[2]), q[3], R.GROEN, 2 if n % 2 else 3, V(0, 0.3, 0.9))
	k.groep = n
	k.ring(V(0, 33, 1), 5.4, 1.6, P.ZAND, 3)
	return k.plaat()

static func raap() -> Object:
	var k := Klei.new()
	k.bol(V(0, 17, 0), V(16.4, 14, 16), R.WIT, 1).verf = func(l: Vector3) -> Variant:
		var h := l.y + 2.0 * sin(atan2(l.z, l.x) * 5.0)
		return [P.LILA, 2] if h > 5.0 else ([P.LILA, 1] if h > 2.0 else null)
	k.vormen[-1].glans = 1.0
	k.slang([V(0, 6, 0), V(0, 1, 1), V(3, -1, 2)], [5.4, 1.9, 0.6], R.WIT, 1, 3.0)
	var n := 1
	for q: Array in [[-14, 46, -2, 9.0], [14, 45, -2, 9.0], [0, 52, -3, 9.4], [-7, 43, 7, 8.0], [8, 42, 7, 8.0]]:
		k.groep = n
		n += 1
		k.slang([V(0, 29, 0), V(q[0] * 0.45, 35, q[2] * 0.5)], 1.5, P.LILA, 1)
		R.blad(k, V(q[0] * 0.35, 33, q[2] * 0.5), V(q[0], q[1], q[2]), q[3], R.GROEN, 2 if n % 2 else 3, V(0, 0.4, 0.9))
	return k.plaat()

static func bas() -> Object:
	var k := Klei.new()
	k.maat = 0.86
	k.stel(V(-3, 4, 0), V(-10, -14, -9))
	var o := R.ORANJE
	# een grote bas op zijn pin, met een strijkstok
	k.groep = 1
	k.staf(V(0, -4, 0), V(0, 3, 0), 1.0, 1.2, R.METAAL, 3)
	k.groep = 2
	k.plank(Klei.rondom([[0, 1], [-12, 3], [-16, 11], [-12, 19], [-8.4, 23], [-11.4, 30], [-9, 37], [0, 41], [9, 37], [11.4, 30], [8.4, 23], [12, 19], [16, 11], [12, 3]], 3), 4.4, R.BRUIN, 2, 1.6).verf = func(l: Vector3) -> Variant:
		if l.z < 3.2: return 2
		for s: float in [-1.0, 1.0]: if absf(l.x - s * 7.4) < 1.0 and absf(l.y - 19.0) < 4.0: return [R.INKT, 4]
		return null
	k.vormen[-1].glans = 1.0
	k.groep = 3
	k.doos(V(0, 43, 4.0), V(2.4, 18, 1.5), R.INKT, 3, 0.6)
	k.groep = 4
	k.doos(V(0, 14, 5.4), V(5.0, 1.5, 1.3), P.ZAND, 2, 0.5)
	k.groep = 5
	k.bol(V(0, 64, 4), V(3.4, 3.9, 3.0), R.BRUIN, 3)
	k.groep = 6
	for s: float in [-1.0, 1.0]: k.bol(V(s * 5.4, 61.4, 4), V(2.2, 1.6, 1.6), P.ZAND, 2)
	for x: float in [-1.4, 1.4]: k.lijn(V(x, 8, 6.6), V(x, 60, 5.6), R.WIT[1])
	# de strijkstok staat ernaast
	k.T = Transform3D.IDENTITY
	k.groep = 7
	k.staf(V(22, 1, 6), V(27, 45, 0), 0.9, 1.1, o, 3)
	k.groep = 8
	k.staf(V(24, 4, 7), V(28.6, 43, 1), 0.7, 0.7, R.WIT, 1)
	return k.plaat()

static func kiem() -> Object:
	var k := Klei.new()
	# een bergje aarde met het eerste groen
	k.bol(V(0, 0, 0), V(23, 11, 15), P.AARDE, 3).verf = R.blaadjes(7, 2.0)
	k.doos(V(0, -20, 0), V(60, 20, 60), P.AARDE, 4, 0.1).weg = true
	k.groep = 1
	k.slang(Klei.bocht([V(0, 9, 2), V(-2, 18, 2), V(1, 27, 2)], 3), 1.9, R.GROEN, 1, 0.3)
	k.groep = 2
	R.blad(k, V(1, 27, 2), V(17, 36, 4), 10.0, R.GROEN, 1, V(0, 0.55, 0.85))
	k.groep = 3
	R.blad(k, V(1, 27, 2), V(-14, 38, 4), 10.0, R.GROEN, 2, V(0, 0.55, 0.85))
	# een half zaadje, en een druppel
	k.groep = 4
	k.bol(V(3, 11, 9), V(3.4, 2.4, 2.4), R.BRUIN, 2)
	k.groep = 5
	k.bol(V(15, 24, 6), V(2.2, 2.4, 2.0), P.WATER, 3, 0.8).glans = 1.0
	k.staf(V(15, 25.4, 6), V(15, 29, 6), 1.5, 0.3, P.WATER, 3, 0.8)
	return k.plaat()

static func kier() -> Object:
	var k := Klei.new()
	k.draai(-18)
	# een deur die op een kier staat: er komt licht uit, en er kijkt iemand
	k.doos(V(0, 24, 0), V(15.4, 24, 2.4), R.WIT, 2, 0.8)
	k.doos(V(0, 22, 2), V(12, 23, 4), R.WIT, 3, 0.2).weg = true
	k.groep = 1
	k.doos(V(0, 22.6, -1.4), V(12.4, 22.4, 0.6), R.GOUD, 0, 0.1).vlak = true
	k.groep = 2
	var oud := k.T
	k.T = oud * Transform3D(Basis(Vector3.UP, deg_to_rad(-34)), V(-12, 0, 0.6))
	k.doos(V(11.4, 22.4, 0), V(11.4, 22.0, 1.3), R.ROOD, 3, 0.5).verf = func(l: Vector3) -> int: return 1 if absf(maxf(absf(l.x) - 7.4, absf(absf(l.y) - 10.0) - 7.4)) < 0.6 else 0
	k.groep = 3
	k.bol(V(19.6, 21, 2.4), V(1.7, 1.7, 1.7), R.GOUD, 2)
	k.T = oud
	# een straal licht over de vloer
	k.groep = 4
	k.plank([[3, 0], [12, 0], [26, -19], [8, -22]], 0.3, R.GOUD, 1, 0.1, V(0, 0.3, 1), V(-90, 0, 0)).vlak = true
	k.vormen[-1].los = true
	for s: float in [-1.0, 1.0]: k.op(V(8.4, 15, 1), s * 2.0 + 0.5, 0.0, ["X", "X"], {"X": R.INKT[5]})
	return k.plaat()

static func pad() -> Object:
	var k := Klei.new()
	k.draai(-45)
	k.doos(V(0, 3.4, 0), V(20, 3.4, 20), P.GRAS, 2, 0.9).verf = func(l: Vector3) -> Variant:
		if l.y < 1.4: return [P.AARDE, 2 if Ruis.punt(floori((l.x + l.z) / 3.0), floori(l.y / 2.0), 2) > 0.3 else 3]
		if absf(l.x - sin(l.z * 0.17) * 8.0) < 4.4:
			var t := Ruis.punt(floori(l.x / 2.0), floori(l.z / 2.0), 5)
			return [P.ZAND, 3 if t < 0.16 else 2]
		if absf(l.x - sin(l.z * 0.17) * 8.0) < 5.4: return [P.ZAND, 3]
		var r := Ruis.punt(floori(l.x / 1.8), floori(l.z / 1.8), 7)
		return -1 if r < 0.16 else (1 if r > 0.86 else 0)
	# een wegwijzer, een paar boompjes en keitjes
	k.groep = 1
	for q: Array in [[-14, -13, 1.0], [15, -2, 0.8]]:
		k.groep += 1
		k.staf(V(q[0], 6, q[1]), V(q[0], 13, q[1]), 1.7, 1.4, P.HOUT, 4)
		k.groep += 1
		k.bol(V(q[0], 13 + 6.4 * q[2], q[1]), V(7.0, 7.4, 7.0) * q[2], P.LOOF, 2).verf = R.blaadjes(int(q[0]) + 30, 2.0)
	k.groep = 8
	k.staf(V(-8, 6, 14), V(-8, 20, 14), 1.1, 1.0, P.HOUT, 4)
	k.T = Transform3D(Basis(Vector3.UP, 0.0), k.T * V(-8, 17, 14))
	k.groep = 9
	k.plank([[-7, -2.4], [-7, 2.4], [5, 2.4], [9, 0], [5, -2.4]], 0.9, P.HOUT, 1, 0.3, V(0, 0, 1.6))
	return k.plaat()

static func rijst() -> Object:
	var k := Klei.new()
	# een kom rijst met twee stokjes
	k.groep = 1
	k.bus(V(0, 1.6, 0), 1.6, 8.5, 9, R.ROOD, 3, 0.8)
	k.bol(V(0, 17, 0), V(19, 16, 19), R.ROOD, 2).verf = func(l: Vector3) -> Variant: return [R.GOUD, 2] if absf(l.y + 3.4 - 1.2 * sin(atan2(l.z, l.x) * 8.0)) < 0.8 else null
	k.vormen[-1].glans = 1.0
	k.doos(V(0, 30, 0), V(40, 12, 40), R.ROOD, 1, 0.1).weg = true
	k.groep = 2
	k.bol(V(0, 18, 0), V(16.4, 10.4, 16.4), R.WIT, 1).verf = func(l: Vector3) -> int: return 1 if Ruis.punt(floori(l.x / 1.4), floori(l.y / 1.6) * 31 + floori(l.z / 2.0), 4) < 0.26 else 0
	k.groep = 3
	for q: Array in [[V(4, 24, 4), V(26, 42, -6)], [V(8, 23, 6), V(30, 38, -2)]]: k.staf(q[0], q[1], 1.0, 1.4, R.BRUIN, 3)
	k.groep = 4
	for q: Array in [[-6, 27, 5], [-2, 28.4, 0], [-9, 25, -2]]: k.bol(V(q[0], q[1], q[2]), V(1.8, 1.4, 1.8), R.GROEN, 2)
	R.damp(k, V(-7, 42, 0))
	return k.plaat()

static func wok() -> Object:
	var k := Klei.new()
	k.maat = 0.89
	k.draai(-20)
	var z := R.INKT
	# een ronde zwarte pan waar groente uit springt
	k.groep = 1
	k.bol(V(-5, 20, 0), V(22, 18, 22), z, 2).glans = 1.0
	k.doos(V(0, 40, 0), V(60, 20, 60), z, 1, 0.1).weg = true
	k.doos(V(0, -6, 0), V(60, 9, 60), z, 3, 0.1).weg = true
	k.bol(V(-5, 20.6, 0), V(20, 15, 20), z, 4).weg = true
	k.groep = 2
	k.staf(V(15, 19, 0), V(34, 25, 0), 2.1, 2.7, P.HOUT, 4)
	k.groep = 3
	k.bol(V(-5, 15, 0), V(17, 4.0, 17), R.GROEN, 3).verf = func(l: Vector3) -> Variant:
		var r := Ruis.punt(floori(l.x / 3.4), floori(l.z / 3.4), 6)
		return [R.ORANJE, 2] if r < 0.2 else ([R.ROOD, 2] if r < 0.36 else ([R.GOUD, 1] if r < 0.56 else null))
	var n := 4
	for q: Array in [[-14, 33, 2, R.ORANJE, 2], [-4, 39, 0, R.GROEN, 2], [7, 33, 3, R.ROOD, 2], [-9, 28, 6, R.GOUD, 1], [2, 27, -3, R.GROEN, 1]]:
		k.groep = n
		n += 1
		k.bus(V(q[0], q[1], q[2]), 1.3, 3.2, 3.2, q[3], q[4], 0.6, V(q[0] * 5.0, 0, q[2] * 14.0 + 20.0))
	return k.plaat()

static func lap() -> Object:
	var k := Klei.new()
	k.stel(V(0, 17, 0), V(-46, -8, 12))
	# een lapje stof met steken eromheen, en een naald met draad
	k.plank(Klei.rondom([[-18, -15], [0, -14], [18, -16], [17, 0], [19, 15], [0, 14], [-18, 16], [-17, 0]], 2), 1.3, R.ROOD, 2, 0.9).verf = func(l: Vector3) -> Variant:
		var r := maxf(absf(l.x) - 17.4, absf(l.y) - 14.6)
		if absf(r + 3.0) < 0.6: return [R.WIT, 1] if fposmod(l.x + l.y, 4.4) < 2.4 else null
		if r > -3.0: return 1
		return [R.GOUD, 1] if Vector2(fposmod(l.x + 4.0, 8.0) - 4.0, fposmod(l.y + 4.0, 8.0) - 4.0).length() < 1.7 else null
	k.groep = 1
	k.staf(V(10, -4, 3.4), V(25, 11, 4.4), 0.6, 1.2, R.METAAL, 1)
	k.groep = 2
	k.slang(Klei.bocht([V(25, 11, 4), V(28, 2, 3), V(20, -8, 3), V(25, -17, 2)], 4), 0.75, P.BLAUW, 3, 0.2)
	return k.plaat()

static func hoop() -> Object:
	var k := Klei.new()
	k.maat = 0.97
	# een hoop herfstblad, met een hark erin
	var kl := [P.HERFST, R.ROOD, R.GOUD, R.ORANJE]
	for q: Array in [[0, 3, -1, 21, 11, 14], [0, 11, -2, 12, 9, 9]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[4], q[5]), P.HERFST, 4, 4.0)
	k.doos(V(0, -20, 0), V(60, 20, 60), P.HERFST, 4, 0.1).weg = true
	k.groep = 1
	k.staf(V(7, 12, -4), V(17, 46, -6), 1.3, 1.2, P.HOUT, 4)
	k.groep = 2
	k.stel(V(17.4, 47, -6), V(0, 0, -16))
	k.doos(V(0, 0, 0), V(8.4, 1.3, 1.3), R.METAAL, 4, 0.5)
	for i in 5: k.staf(V(-7.4 + i * 3.7, 0.6, 0), V(-7.4 + i * 3.7, 6.0, 0.6), 0.95, 0.8, R.METAAL, 3)
	k.T = Transform3D.IDENTITY
	var n := 3
	for rij in 4:
		var aantal: int = [11, 9, 7, 4][rij]
		for i in aantal:
			var h: float = PI * (i + 0.5 + 0.3 * sin(rij * 5.0 + i * 3.0)) / aantal
			var rr: float = [23.0, 18.4, 12.4, 6.0][rij]
			var y: float = [3.0, 9.4, 15.4, 20.0][rij]
			var q := V(-cos(h) * rr, y, sin(h) * rr * 0.68 - 1.0)
			var s := Ruis.punt(i, rij, 3)
			var ri := Vector3(sin(s * 20.0), 0.45, cos(s * 20.0) * 0.4).normalized() * 4.6
			k.groep = n
			n += 1
			R.blad(k, q - ri, q + ri, 6.4, kl[int(Ruis.punt(i, rij, 8) * 3.99)], 1 + int(Ruis.punt(rij, i, 6) * 2.4), V(q.x * 0.04, 0.6, 0.8))
	# een paar blaadjes die nog vallen of ernaast liggen
	for q: Array in [[-25, 1, 15, 2], [26, 1, 12, 1], [-17, 33, 0, 3], [-4, 41, 0, 1]]:
		k.groep = n
		n += 1
		R.blad(k, V(q[0] - 3.4, q[1], q[2]), V(q[0] + 3.4, q[1] + 2.0, q[2]), 5.0, kl[q[3]], 2, V(0, 0.8, 0.6))
	return k.plaat()

static func kuip() -> Object:
	var k := Klei.new()
	var h := P.HOUT
	# een houten kuip met water en een bootje
	k.groep = 1
	k.bus(V(0, 10, 0), 10.0, 18.4, 21.4, h, 3, 0.6).verf = func(l: Vector3) -> Variant:
		if absf(l.y - 4.4) < 1.3 or absf(l.y + 5.4) < 1.3: return [R.METAAL, 4]
		var d := atan2(l.z, l.x) / TAU * 18.0
		return 2 if d - floorf(d) < 0.13 else [0, 1, 0, -1][posmod(floori(d) * 7, 4)]
	k.bus(V(0, 17, 0), 7.0, 18.4, 19.4, h, 4, 0.4).weg = true
	k.groep = 2
	k.bus(V(0, 15.0, 0), 1.0, 18.8, 19.0, P.WATER, 3, 0.3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x - 1.0, l.z).length() - 11.4) < 0.7 else (-1 if l.x > 8.0 else 0)
	k.groep = 3
	k.plank([[-8.4, 21.4], [-5.0, 16], [5.0, 16], [8.4, 21.4], [3.0, 19.6], [0, 27.4], [-3.0, 19.6]], 2.0, R.WIT, 1, 0.6, V(1, 0, 1), V(0, -14, 0))
	return k.plaat()

static func puin() -> Object:
	var k := Klei.new()
	# een berg stenen en brokken
	var n := 1
	for q: Array in [[0, 6, -4, 11, 30.0, 0], [-13, 5, 2, 8, 70.0, 1], [13, 5, 1, 8, 10.0, 0], [-4, 4, 11, 7, 45.0, 1], [8, 4, 12, 6, 80.0, 0], [-1, 15, -3, 8, 15.0, 1], [-8, 12, 2, 6, 55.0, 0], [8, 12, 0, 6, 35.0, 1], [1, 22, -2, 5, 65.0, 0], [-21, 3, 9, 5, 20.0, 0], [21, 3, 9, 4.6, 50.0, 1]]:
		k.groep = n
		n += 1
		k.doos(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.52, q[3] * 0.6), P.BAKSTEEN if q[5] == 1 else P.STEEN, 2, 1.0, V(q[4] * 0.3 - 10.0, q[4], q[4] * 0.4 - 14.0))
	k.groep = n
	k.staf(V(6, 18, 4), V(18, 33, 2), 1.5, 1.4, P.HOUT, 3)
	k.groep = n + 1
	for q: Array in [[-26, 1, 14], [15, 1, 19], [-14, 1, 19]]: k.bol(V(q[0], q[1], q[2]), V(2.0, 1.5, 1.8), P.STEEN, 2)
	return k.plaat()

static func pier() -> Object:
	var k := Klei.new()
	k.draai(-34)
	# een houten pier in zee, met een lantaarn aan het eind
	k.doos(V(0, 1.6, 0), V(24, 1.6, 16), P.WATER, 3, 1.0).verf = func(l: Vector3) -> int: return -2 if posmod(floori(l.z / 2.6), 3) == 0 and Ruis.punt(floori(l.x / 7.0), floori(l.z / 2.6), 7) < 0.5 and l.y > 0.6 else 0
	for x: float in [-16.0, 0.0, 16.0]: for z: float in [-6.0, 6.0]:
		k.groep = 1 if z < 0 else 3
		k.staf(V(x, 0, z), V(x, 17 if z > 0 or x > 10 else 12, z), 1.9, 1.9, P.HOUT, 4)
	k.groep = 2
	k.doos(V(-2, 11.4, 0), V(22, 1.3, 7.4), P.HOUT, 2, 0.5).verf = R.planken(0, 4.4, 2)
	k.groep = 4
	k.staf(V(16, 12, -6), V(16, 32, -6), 1.1, 1.0, R.INKT, 3)
	k.bol(V(16, 34.4, -6), V(3.2, 3.6, 3.2), R.GOUD, 1).vlak = true
	k.bus(V(16, 38.0, -6), 0.9, 3.6, 1.6, R.INKT, 3, 0.4)
	# een meeuw op een paal
	k.groep = 5
	k.bol(V(0, 21, 6), V(4.9, 3.6, 3.4), R.WIT, 1)
	k.bol(V(4.4, 25, 6), V(2.9, 2.8, 2.7), R.WIT, 1, 0.8)
	k.bol(V(-1.4, 21.4, 8.6), V(4.0, 2.4, 1.3), P.STEEN, 3)
	k.staf(V(7.0, 24.6, 6.4), V(9.8, 24.0, 6.8), 1.1, 0.4, R.GOUD, 3)
	k.op(V(5, 25.4, 8), 0.5, 0.0, ["X"], {"X": Klei.OOG})
	return k.plaat()
