# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden 19, doe-woorden uit de leeswoorden van Los, met het mannetje: hap lik ruik hoor kijk zoek roep zing til zit loop ren duik juich wijs val dansen spelen slaap, en kook was sop.
const Klei := preload("res://onderdelen/woorden/klei.gd")
const R := preload("res://onderdelen/woorden/rij.gd")
const P := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

static func tabel() -> Dictionary: return {"hap": hap, "lik": lik, "ruik": ruik, "hoor": hoor, "kijk": kijk, "zoek": zoek, "roep": roep, "zing": zing, "til": til, "zit": zit, "loop": loop, "ren": ren,
	"duik": duik, "juich": juich, "wijs": wijs, "val": val, "dansen": dansen, "spelen": spelen, "slaap": slaap, "kook": kook, "was": was, "sop": sop}

static func V(x: float, y: float, z := 0.0) -> Vector3: return Vector3(x, y, z)

const M := Vector3(0, 24, 8)

# ------------------------------------------------------------------------------- alleen zijn kop

static func _man(k: Klei) -> void:
	var h := R.HUID
	k.groep = 1
	k.bol(V(0, 23, -4), V(19, 21, 14), h, 1)
	for s: float in [-1.0, 1.0]:
		k.groep = 2
		k.bol(V(s * 18.0, 24, -5), V(3.6, 5.4, 3.0), h, 2)
	k.groep = 3
	k.bol(V(0, 26.0, 10), V(3.2, 2.8, 3.0), h, 2)
	for q: Array in [[-3, 5], [0, 7], [3.4, 5]]: k.lijn(V(q[0] * 0.5, 43, -4), V(q[0] * 1.6, 43 + q[1], -4), R.BRUIN[4])

static func _ogen(k: Klei, soort: String, dy := 7.0) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 7.4 + 0.5
		match soort:
			"open": k.op(M, x, dy, [".XX.", "XXoX", "XXXX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
			"blij": k.op(M, x, dy, ["..XX..", ".X..X.", "X....X"], {"X": Klei.OOG})
			"dicht": k.op(M, x, dy, ["X....X", ".XXXX."], {"X": Klei.OOG})
			"neer": k.op(M, x, dy, [".wwww.", "wwwwww", "wwXXww", ".wXXw."], {"X": Klei.OOG, "w": Color.WHITE})
		k.op(M, s * 13.0 + 0.5, -1.0, ["rrrr", "rrrr"], {"r": P.ROZE[1]})

static func _hand(k: Klei, q: Vector3, g: int) -> void:
	k.groep = g
	k.bol(q, V(4.4, 4.0, 3.6), R.HUID, 1)
	for i in 3: k.staf(q + V(-2.6 + i * 2.6, 2.0, 1.4), q + V(-2.8 + i * 2.8, 5.4, 1.0), 1.5, 1.4, R.HUID, 1)

static func hap() -> Object:
	var k := Klei.new()
	_man(k)
	_ogen(k, "neer")
	k.op(M, 4.5, -8.0, ["..XXXXXXX..", ".XwwwwwwwX.", "XwwwwwwwwwX", "XXXXXXXXXXX", "XXXXXXXXXXX", "XXXXXXXXXXX", ".XwwwwwwwX.", "..XXXXXXX.."], {"X": R.INKT[4], "w": Color.WHITE})
	# een appel, met een hap eruit
	k.groep = 6
	for s: float in [-1.0, 1.0]: k.bol(V(18 + s * 3.0, 14, 13), V(7.0, 8.0, 7.0), R.ROOD, 2, 2.0)
	k.vormen[-1].glans = 2.0
	for q: Array in [[11, 18, 3.9], [9.6, 13, 3.4]]: k.bol(V(q[0], q[1], 15), Vector3.ONE * q[2], P.ZAND, 0).weg = true
	k.groep = 7
	k.staf(V(18, 21, 13), V(19, 26, 13), 1.0, 0.9, P.HOUT, 5)
	_hand(k, V(22, 6, 15), 8)
	return k.plaat()

static func lik() -> Object:
	var k := Klei.new()
	_man(k)
	_ogen(k, "blij")
	k.op(M, 1.5, -6.6, ["X........X", ".X......X.", "..XXXXXX.."], {"X": R.INKT[4]})
	k.groep = 5
	k.staf(V(4, 13.4, 11), V(13, 13.0, 16), 3.1, 2.7, P.ROZE, 2)
	k.op(V(9, 13.2, 14), 0.5, 0.5, ["XXXXX"], {"X": P.ROZE[3]})
	# een ijsje
	k.groep = 6
	k.bus(V(20, 5, 14), 7.0, 0.8, 4.6, R.ORANJE, 2, 0.6).verf = func(l: Vector3) -> int: return 1 if fposmod(l.x + l.y, 3.4) < 0.9 or fposmod(l.x - l.y, 3.4) < 0.9 else 0
	k.groep = 7
	k.bol(V(20, 15.4, 14), V(6.6, 6.4, 6.4), P.MINT, 1).glans = 1.0
	k.bol(V(20, 22.6, 14), V(5.2, 5.0, 5.0), R.WIT, 1)
	_hand(k, V(21, 0.8, 17), 8)
	return k.plaat()

static func ruik() -> Object:
	var k := Klei.new()
	_man(k)
	_ogen(k, "dicht")
	k.op(M, -1.5, -8.0, ["X......X", ".XXXXXX."], {"X": R.INKT[4]})
	# een bloem vlak onder zijn neus
	k.groep = 6
	k.slang([V(20, 0, 14), V(16, 12, 15), V(11, 20, 15)], 1.2, R.GROEN, 3)
	k.groep = 7
	for i in 6: k.bol(V(9.4 + cos(TAU * i / 6.0) * 4.9, 21.0 + sin(TAU * i / 6.0) * 4.9, 15.4), V(3.4, 3.4, 1.9), P.ROZE, 2)
	k.groep = 8
	k.bol(V(9.4, 21.0, 17), V(3.0, 3.0, 2.0), R.GOUD, 2)
	_hand(k, V(20, 3.4, 16), 9)
	k.pix(V(20, 30, 14), [".g..g.", "g..g..", ".g..g.", "..g..g", ".g..g."], {"g": P.ROZE[3]}, true)
	return k.plaat()

static func hoor() -> Object:
	var k := Klei.new()
	k.maat = 0.87
	_man(k)
	k.op(M, -7.0, 7.0, [".XX.", "XXoX", "XXXX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
	k.op(M, 8.0, 7.0, [".XX.", "XXoX", "XXXX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
	k.op(M, 0.5, -7.4, ["XX", "XX"], {"X": R.INKT[4]})
	# een hand achter zijn grote oor, en geluid dat eraan komt
	k.groep = 6
	k.bol(V(21, 25, -2), V(6.4, 9.0, 3.4), R.HUID, 1)
	k.vlek(V(21, 25, 1), V(3.4, 5.6, 3.0), R.HUID, 4)
	k.groep = 7
	k.bol(V(25, 16, -3), V(4.4, 4.9, 3.0), R.HUID, 2)
	for i in 4: k.staf(V(25.4 + i * 0.8, 17 + i * 1.5, -3.4), V(28.6, 22.0 + i * 3.4, -3.4), 1.5, 1.4, R.HUID, 2)
	var n := {"X": P.BLAUW[4]}
	k.pix(V(37, 27, 0), ["X..", ".X.", ".X.", "..X", "..X", "..X", ".X.", ".X.", "X.."], n, true)
	k.pix(V(32.6, 41, 0), ["..XX", "..X.", "..X.", "XXX.", "XX.."], n, true)
	return k.plaat()

static func kijk() -> Object:
	var k := Klei.new()
	_man(k)
	k.op(M, 0.5, -8.0, [".XX.", "XXXX", "XXXX", ".XX."], {"X": R.INKT[4]})
	# door een verrekijker
	for s: float in [-1.0, 1.0]:
		k.groep = 6 if s < 0 else 7
		k.bus(V(s * 7.4, 33, 14), 6.4, 4.4, 6.4, R.INKT, 2, 0.8, V(74, 0, 0))
		k.groep += 2
		k.bus(V(s * 7.4, 31.4, 20.4), 1.0, 6.9, 6.9, R.GOUD, 2, 0.6, V(74, 0, 0))
		k.groep += 2
		k.bus(V(s * 7.4, 31.2, 21.4), 0.6, 5.0, 5.0, P.WATER, 1, 0.3, V(74, 0, 0)).verf = func(l: Vector3) -> int: return -1 if l.x - l.z > 2.0 else 0
		_hand(k, V(s * 18, 27, 14), 12)
	return k.plaat()

static func zoek() -> Object:
	var k := Klei.new()
	_man(k)
	k.op(M, -7.0, 7.0, [".XX.", "XXoX", "XXXX", "XXXX", ".XX."], {"X": Klei.OOG, "o": Color.WHITE})
	k.op(M, -1.5, -8.0, ["X......", ".XXXXXX"], {"X": R.INKT[4]})
	# een oog zo groot als een bord, achter een vergrootglas
	k.groep = 6
	k.bus(V(10, 31, 16), 0.9, 10.4, 10.4, P.WATER, 0, 0.4, V(64, 0, 0))
	k.groep = 7
	k.ring(V(10, 31, 16), 10.8, 1.9, R.GOUD, 2, V(64, 0, 0)).glans = 1.0
	k.groep = 8
	k.staf(V(16, 19, 21), V(23, 7, 24), 2.0, 2.6, R.BRUIN, 3)
	k.op(V(10, 31, 16), 0.5, 0.0, ["...XXXX...", ".XXXXXXXX.", ".XXXXooXX.", "XXXXXooXXX", "XXXXXXXXXX", "XXXXXXXXXX", ".XXXXXXXX.", ".XXXXXXXX.", "...XXXX..."], {"X": Klei.OOG, "o": Color.WHITE})
	_hand(k, V(24, 5, 25), 9)
	# pootafdrukken op de vloer
	for q: Array in [[-25, 10], [-16, 17], [-27, 21]]: k.pix(V(q[0], 0, q[1]), ["X.X.X", ".....", ".XXX.", ".XXX."], {"X": R.BRUIN[4]}, true)
	return k.plaat()

static func roep() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	_man(k)
	_ogen(k, "dicht", 8.0)
	k.op(M, 0.5, -7.4, ["...XXXX...", ".XXXXXXXX.", "XXXXXXXXXX", "XXXXXXXXXX", "XXXrrrrXXX", ".XrrrrrrX.", "...XXXX..."], {"X": R.INKT[4], "r": P.ROZE[3]})
	# twee handen als een toeter
	for s: float in [-1.0, 1.0]:
		k.groep = 7 if s < 0 else 8
		k.bol(V(s * 12.4, 11, 13), V(3.4, 6.0, 4.4), R.HUID, 1, 0.0, V(0, 0, s * 16.0))
		for i in 3: k.staf(V(s * 12.0, 13 + i * 2.0, 14), V(s * (9.4 - i * 0.4), 16 + i * 1.5, 16), 1.5, 1.4, R.HUID, 1)
	for s: float in [-1.0, 1.0]:
		var v := {"X": P.BLAUW[4]}
		k.pix(V(s * 26, 16, 8), [".X", ".X", "X.", "X.", "X.", ".X", ".X"] if s < 0 else ["X.", "X.", ".X", ".X", ".X", "X.", "X."], v, true)
		k.pix(V(s * 31, 16, 8), ["..X", "..X", ".X.", ".X.", "X..", "X..", "X..", "X..", "X..", ".X.", ".X.", "..X", "..X"] if s < 0 else ["X..", "X..", ".X.", ".X.", "..X", "..X", "..X", "..X", "..X", ".X.", ".X.", "X..", "X.."], v, true)
	return k.plaat()

static func zing() -> Object:
	var k := Klei.new()
	k.maat = 0.82
	_man(k)
	_ogen(k, "blij", 7.4)
	k.op(M, 0.5, -7.0, [".XXXXXX.", "XXXXXXXX", "XXXXXXXX", "XXrrrrXX", ".XrrrrX.", "..XXXX.."], {"X": R.INKT[4], "r": P.ROZE[3]})
	# noten om hem heen
	var n := 6
	for q: Array in [[26, 30, 0, P.BLAUW, 0.62], [-26, 38, 0, R.ROOD, 0.62], [24, 48, -4, R.GOUD, 0.5]]:
		k.groep = n
		n += 1
		var p := V(q[0], q[1], q[2])
		var s: float = q[4]
		k.bol(p, V(5.0, 3.9, 3.0) * s, q[3], 3, 0.0, V(0, 0, 22))
		k.staf(p + V(4.0, 1, 0) * s, p + V(4.6, 19, 0) * s, 1.3 * s, 1.3 * s, q[3], 3)
		k.slang([p + V(4.6, 19, 0) * s, p + V(9.4, 14, 0) * s, p + V(10.4, 9, 0) * s], [2.0 * s, 1.8 * s, 0.8 * s], q[3], 3, 0.3)
	for w in k.vormen: if w.g >= 6: w.los = true
	return k.plaat()

static func slaap() -> Object:
	var k := Klei.new()
	# hij ligt op een kussen onder een deken, en blaast een bel
	k.maat = 0.94
	k.draai(-24)
	k.groep = 1
	k.doos(V(-13, 5.4, 0), V(12, 5.0, 17), R.WIT, 1, 4.8)
	k.groep = 2
	var m := V(-9, 15, 1)
	k.bol(m, V(13, 10.6, 12.4), R.HUID, 1)
	k.bol(m + V(-1, 1, 12.4), V(3.4, 2.6, 1.8), R.HUID, 2)
	k.groep = 3
	k.bol(m + V(9.4, 7.6, 2.0), V(2.6, 2.6, 2.4), R.HUID, 2)
	k.groep = 4
	k.doos(V(15, 9.4, 0), V(17, 9.0, 18), P.BLAUW, 2, 7.0).verf = func(l: Vector3) -> Variant:
		if l.x < -11.0: return [R.WIT, 1]
		return [R.GOUD, 1] if Vector2(fposmod(l.x + 4.0, 8.0) - 4.0, fposmod(l.z + l.y * 0.8 + 40.0, 8.0) - 4.0).length() < 1.5 else null
	k.op(m, 1.0, 3.6, ["X....X", ".XXXX."], {"X": Klei.OOG})
	k.op(m, 11.0, 2.0, ["X...X", ".XXX."], {"X": Klei.OOG})
	k.op(m, 6.0, -3.6, [".XX.", "XXXX", ".XX."], {"X": R.INKT[4]})
	k.T = Transform3D.IDENTITY
	k.groep = 6
	k.bol(V(9, 30, 8), V(6.0, 6.0, 6.0), P.WATER, 1).glans = 2.0
	k.pix(V(26, 44, 0), ["..XXX", ".XX..", "XX...", "XX...", "XX..X", ".XXXX", "..XX."], {"X": R.GOUD[2]}, true)
	k.pix(V(14, 50, 0), [".w.", "www", ".w."], {"w": R.GOUD[2]}, true)
	return k.plaat()

# --------------------------------------------------------------------------------- helemaal

## Het hele mannetje. heup, borst, kop: waar die zitten; benen: twee keer [knie, voet]; armen: twee keer [elleboog, hand]; `kant`: waar zijn voeten heen wijzen.
static func _fig(k: Klei, heup: Vector3, borst: Vector3, kop: Vector3, benen: Array, armen: Array, kant := Vector3(0, 0, 1), trui: Array = R.TRUI) -> void:
	for i in 2:
		k.groep = 1 if i == 0 else 2
		var s := -1.0 if i == 0 else 1.0
		k.slang([heup + V(s * 3.0, -1, 0), benen[i][0], benen[i][1]], [3.6, 3.1, 2.7], P.BLAUW, 4, 0.5)
		k.bol(benen[i][1] + kant * 2.2, V(3.2, 2.5, 3.2) + kant.abs() * 2.0, R.BRUIN, 4)
	k.groep = 3
	k.slang([heup, borst], [6.6, 7.0], trui, 2)
	for i in 2:
		k.groep = 4 if i == 0 else 5
		var s := -1.0 if i == 0 else 1.0
		k.slang([borst + V(s * 5.4, 2, 0), armen[i][0], armen[i][1]], [2.9, 2.6, 2.3], trui, 2, 0.5)
		k.bol(armen[i][1] + (armen[i][1] - armen[i][0] as Vector3).normalized() * 1.6, V(2.9, 2.8, 2.8), R.HUID, 1)
	k.groep = 6
	k.bol(kop, V(10.4, 10.8, 9.0), R.HUID, 1)
	for s: float in [-1.0, 1.0]: k.bol(kop + V(s * 10.4, 0.4, -1), V(2.2, 3.0, 1.8), R.HUID, 2)
	k.groep = 7
	k.bol(kop + V(0, 0, 9.0), V(2.0, 1.8, 1.9), R.HUID, 2)
	for q: Array in [[-2, 4], [0, 5.4], [2.4, 4]]: k.lijn(kop + V(q[0] * 0.5, 10, 0), kop + V(q[0] * 1.5, 10 + q[1], 0), R.BRUIN[4])

static func _snoet(k: Klei, m: Vector3, mond: Array, dx := 0.0, oog := "open") -> void:
	for s: float in [-1.0, 1.0]:
		match oog:
			"open": k.op(m, s * 4.2 + 0.5 + dx, 1.8, [".X.", "XoX", "XXX", ".X."], {"X": Klei.OOG, "o": Color.WHITE})
			"blij": k.op(m, s * 4.4 + 0.5 + dx, 2.0, [".XX.", "X..X"], {"X": Klei.OOG})
			"knijp": k.op(m, s * 4.4 + 0.5 + dx, 2.0, ["X..", ".X.", "X.."] if s < 0 else ["..X", ".X.", "..X"], {"X": Klei.OOG})
	k.op(m, 0.5 + dx, -5.4, mond, {"X": R.INKT[4], "w": Color.WHITE, "r": P.ROZE[3]})

static func til() -> Object:
	var k := Klei.new()
	k.maat = 0.78
	var m := V(0, 34, 2)
	_fig(k, V(0, 14, 0), V(0, 20, 0), m, [[V(-7, 9, 3), V(-8, 2.6, 1)], [V(7, 9, 3), V(8, 2.6, 1)]], [[V(-15, 27, 2), V(-15, 42, 2)], [V(15, 27, 2), V(15, 42, 2)]])
	_snoet(k, m, ["XXXXXX", "XwwwwX", "XXXXXX"], 0.0, "knijp")
	k.groep = 8
	k.staf(V(-27, 47.4, 3), V(27, 47.4, 3), 1.3, 1.3, R.METAAL, 2)
	for s: float in [-1.0, 1.0]:
		k.groep = 9
		k.bus(V(s * 24, 47.4, 3), 2.4, 9.0, 9.0, R.INKT, 2, 1.0, V(0, 0, 90))
		k.bus(V(s * 28, 47.4, 3), 1.6, 6.0, 6.0, R.INKT, 3, 0.8, V(0, 0, 90))
	k.groep = 10
	k.bol(m + V(13, 7, 4), V(1.5, 2.0, 1.3), P.WATER, 3)
	return k.plaat()

static func zit() -> Object:
	var k := Klei.new()
	# op een krukje, met zijn handen op zijn knieen
	k.groep = 20
	for q: Array in [[-7, -6], [7, -6], [-7, 5], [7, 5]]: k.staf(V(q[0] * 1.15, 1, q[1]), V(q[0], 12, q[1]), 1.5, 1.6, P.HOUT, 4)
	k.groep = 21
	k.bus(V(0, 13.4, 0), 1.9, 11, 11, P.HOUT, 2, 1.0)
	var m := V(0, 40, 1)
	_fig(k, V(0, 20, -1), V(0, 26, -1), m, [[V(-6, 18, 11), V(-6.4, 4, 13)], [V(6, 18, 11), V(6.4, 4, 13)]], [[V(-14, 21, 3), V(-7, 20, 10)], [V(14, 21, 3), V(7, 20, 10)]])
	_snoet(k, m, ["X....X", ".XXXX."])
	return k.plaat()

static func loop() -> Object:
	var k := Klei.new()
	var m := V(2, 38, 1)
	_fig(k, V(0, 17, 0), V(1, 24, 0), m, [[V(-6, 11, -1), V(-13, 5, -2)], [V(8, 11, 2), V(11, 2.8, 3)]], [[V(-8, 17, 3), V(-14, 12, 4)], [V(13, 21, -1), V(17, 17, 0)]], V(1, 0, 0.2))
	_snoet(k, m, ["X....X", ".XXXX."], 2.0)
	# voetstappen achter hem
	for q: Array in [[-20, 4], [-27, 1], [-34, 4]]: k.pix(V(q[0], 0, q[1]), [".XX", "XXX"], {"X": P.AARDE[2]}, true)
	return k.plaat()

static func ren() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	var m := V(9, 37, 2)
	_fig(k, V(-1, 18, 0), V(4, 24, 0), m, [[V(-9, 13, -2), V(-17, 17, -3)], [V(8, 15, 3), V(13, 5, 4)]], [[V(-5, 18, 5), V(1, 14, 8)], [V(12, 20, -2), V(19, 25, -1)]], V(1, 0, 0.1))
	_snoet(k, m, ["XXXXXX", "XwwwwX", ".XXXX."], 2.4)
	var w := {"w": R.WIT[4]}
	for q: Array in [[-27, 30, "wwwwwww"], [-31, 23, "wwwwww"], [-28, 7, "wwwwwwww"]]: k.pix(V(q[0], q[1], 0), [q[2]], w, true)
	k.groep = 10
	for q: Array in [[-20, 2, 3, 3.4], [-26, 3, 3, 2.6], [-15, 1.4, 5, 2.4]]: k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], P.ZAND, 1, 0.8)
	return k.plaat()

static func duik() -> Object:
	var k := Klei.new()
	var w := P.WATER
	# je ziet alleen nog zijn benen, en een grote plons
	k.bol(V(0, -0.8, 2), V(27, 2.6, 17), w, 3).verf = func(l: Vector3) -> int: return -2 if absf(Vector2(l.x / 27.0, l.z / 17.0).length() - 0.74) < 0.05 else 0
	for s: float in [-1.0, 1.0]:
		k.groep = 1 if s < 0 else 2
		k.slang([V(s * 3.0, 0, 0), V(s * 4.4, 14, 0), V(s * (7.0 if s > 0 else 9.0), 28, 1)], [4.2, 3.5, 2.9], P.BLAUW, 4, 0.5)
		k.bol(V(s * (7.4 if s > 0 else 9.6), 32, 2), V(3.2, 4.9, 3.0), R.BRUIN, 4, 0.0, V(20, 0, s * -14.0))
	k.groep = 3
	for i in 9:
		var h := TAU * i / 9.0
		var hoog := 9.0 + 5.0 * (i % 2)
		k.slang([V(cos(h) * 7.4, 0.6, 2 + sin(h) * 6.0), V(cos(h) * 11.4, hoog * 0.7, 2 + sin(h) * 9.0), V(cos(h) * 15.4, hoog, 2 + sin(h) * 11.0)], [2.8, 2.0, 1.0], w, 1, 0.6)
		k.bol(V(cos(h) * 18.4, hoog + 4.0, 2 + sin(h) * 13.0), V(1.7, 1.8, 1.7), w, 1)
	return k.plaat()

static func juich() -> Object:
	var k := Klei.new()
	k.maat = 0.96
	k.zweeft = 6.0
	var m := V(0, 34, 2)
	_fig(k, V(0, 13, 0), V(0, 20, 0), m, [[V(-9, 9, 3), V(-14, 4, 0)], [V(9, 9, 3), V(14, 4, 0)]], [[V(-14, 27, 1), V(-17, 39, 1)], [V(14, 27, 1), V(17, 39, 1)]])
	_snoet(k, m, ["XXXXXXXX", "XwwwwwwX", "XrrrrrrX", ".XXXXXX."], 0.0, "blij")
	var kl := [R.ROOD[2], R.GOUD[2], P.BLAUW[2], P.MINT[3], P.LILA[3]]
	for q: Array in [[-24, 50], [-12, 55], [3, 56], [14, 53], [25, 48], [-27, 34], [27, 32], [-22, 22], [23, 18], [-8, 49], [9, 48]]: k.pix(V(q[0], q[1], 2), ["XX"] if int(q[0]) % 2 == 0 else ["X", "X"], {"X": kl[posmod(int(q[0] + q[1]), 5)]}, true)
	return k.plaat()

static func wijs() -> Object:
	var k := Klei.new()
	k.maat = 0.91
	var m := V(-5, 38, 1)
	_fig(k, V(-5, 15, 0), V(-5, 23, 0), m, [[V(-9, 9, 1), V(-10, 2.8, 1)], [V(-1, 9, 1), V(0, 2.8, 1)]], [[V(-16, 19, 3), V(-12, 12, 6)], [V(7, 26, 4), V(16, 28, 7)]])
	_snoet(k, m, ["X....X", ".XXXX."], 1.6)
	# een wijzende vinger, en een ster om naar te kijken
	k.groep = 9
	k.staf(V(18, 28.4, 8), V(23.4, 29.6, 9), 1.4, 1.2, R.HUID, 1)
	k.groep = 10
	var om: Array = []
	for i in 10:
		var d := 7.4 if i % 2 == 0 else 3.5
		om.append([27 + sin(TAU * i / 10.0) * d, 46 + cos(TAU * i / 10.0) * d])
	k.plank(om, 1.9, R.GOUD, 2, 1.4, V(0, 0, 2)).los = true
	return k.plaat()

static func val() -> Object:
	var k := Klei.new()
	# uitgegleden over een bananenschil
	k.maat = 0.90
	var m := V(-17, 14, 4)
	_fig(k, V(2, 12, 0), V(-6, 13, 0), m, [[V(10, 20, -1), V(14, 30, -1)], [V(12, 14, 4), V(20, 22, 5)]], [[V(-9, 23, 3), V(-8, 32, 5)], [V(-3, 7, 10), V(3, 3, 15)]], V(0, 0.9, 0.3))
	_snoet(k, m, [".XXX.", "XXXXX", "XXrXX", ".XXX."], 0.0, "knijp")
	k.groep = 10
	var b := R.GOUD
	for h: float in [0.3, 1.9, 3.5, 5.0]: k.slang([V(24, 7, 10), V(24 + cos(h) * 4.0, 5.4, 10 + sin(h) * 4.0), V(24 + cos(h) * 8.4, 1.0, 10 + sin(h) * 7.0)], [1.7, 2.0, 1.0], b, 2, 0.5)
	k.staf(V(24, 7, 10), V(25, 11, 10), 1.3, 1.0, b, 4)
	for q: Array in [[-28, 29], [-19, 33], [-32, 20]]: k.pix(V(q[0], q[1], 4), [".y.", "yyy", ".y."], {"y": R.GOUD[2]}, true)
	return k.plaat()

static func dansen() -> Object:
	var k := Klei.new()
	k.maat = 0.94
	var m := V(-3, 40, 1)
	_fig(k, V(0, 17, 0), V(-2, 25, 0), m, [[V(-3, 10, 1), V(-4, 2.8, 1)], [V(9, 18, 4), V(15, 10, 5)]], [[V(-13, 32, 1), V(-10, 43, 0)], [V(10, 27, 3), V(19, 30, 5)]], V(0.5, -0.2, 0.7), P.ROZE)
	_snoet(k, m, ["X....X", ".XXXX."], 0.0, "blij")
	for q: Array in [[24, 46, P.BLAUW[4]], [-25, 48, R.ROOD[2]], [-26, 22, R.GOUD[3]]]: k.pix(V(q[0], q[1], 0), ["..XXX", "..X.X", "..X.X", "XXX.X", "XX.XX"] if q[0] > 0 else ["..XX", "..X.", "..X.", "XXX.", "XX.."], {"X": q[2]}, true)
	return k.plaat()

static func spelen() -> Object:
	var k := Klei.new()
	# op de vloer met een toren van blokken
	k.maat = 0.93
	var m := V(-8, 28, 1)
	_fig(k, V(-8, 6, 0), V(-8, 13, 0), m, [[V(-18, 6, 8), V(-12, 3, 14)], [V(0, 6, 9), V(-5, 3, 15)]], [[V(-18, 11, 4), V(-16, 6, 10)], [V(1, 18, 7), V(9, 23, 9)]], V(0, 0, 0.6))
	_snoet(k, m, ["X....X", ".XXXX."], 1.6)
	var kl := [[R.ROOD, 2], [P.BLAUW, 2], [P.MINT, 2], [P.LILA, 3]]
	for q: Array in [[14, 5, 7, 20.0, 0], [14, 15, 7, 50.0, 1], [14, 25, 7, 34.0, 2], [27, 5, 13, 10.0, 3]]:
		k.groep = 10 + q[4]
		k.doos(V(q[0], q[1], q[2]), V(4.9, 4.9, 4.9), kl[q[4]][0], kl[q[4]][1], 0.9, V(0, q[3], 0))
	return k.plaat()

# --------------------------------------------------------------------------------- zonder hem

static func kook() -> Object:
	var k := Klei.new()
	# een pan die overkookt op een vuurtje
	for q: Array in [[V(-15, 2.4, 6), V(14, 4.4, -5)], [V(15, 2.4, 7), V(-13, 4.4, -5)]]:
		k.groep += 1
		k.staf(q[0], q[1], 2.6, 2.4, P.HOUT, 4)
	var vlam := [[0, 0], [-14, 1], [-16, 9], [-11, 6], [-8, 13], [-3, 7], [1, 14], [5, 7], [9, 12], [12, 6], [16, 9], [14, 1]]
	for i in 2:
		k.groep = 4 + i
		var om: Array = []
		for q in vlam: om.append([q[0] * (1.0 - i * 0.26), q[1] * (1.0 - i * 0.3) + 4.0])
		k.plank(Klei.rondom(om, 3), 1.2, [R.ROOD, R.GOUD][i], 1, 0.6, V(0, 0, 7.0 + i * 2.4)).vlak = true
	k.groep = 7
	k.bus(V(0, 26, 0), 9.0, 15, 16.4, P.BLAUW, 3, 2.4).glans = 1.0
	for s: float in [-1.0, 1.0]: k.slang(Klei.bocht([V(s * 15, 31, 0), V(s * 21, 31, 1), V(s * 21, 26, 1), V(s * 15, 26, 0)], 3), 1.7, P.BLAUW, 4, 0.3)
	# schuim eroverheen, en een deksel dat omhoog wipt
	k.groep = 8
	for i in 9: k.bol(V(cos(TAU * i / 9.0) * 14.0, 35, sin(TAU * i / 9.0) * 14.0), V(4.2, 3.4, 4.2), R.WIT, 1, 0.8)
	for q: Array in [[-7, 15, 27], [5, 16, 23]]: k.slang([V(q[0], 34, q[1]), V(q[0], q[2], q[1] + 0.6)], [2.6, 2.2], R.WIT, 1, 0.8)
	k.groep = 9
	k.bus(V(1, 43, 0), 1.9, 16.4, 13, P.BLAUW, 2, 1.2, V(0, 0, 10))
	k.bol(V(0.4, 47, 0), V(3.0, 2.6, 3.0), R.GOUD, 2)
	R.damp(k, V(-16, 52, 0))
	R.damp(k, V(17, 54, 0))
	return k.plaat()

static func was() -> Object:
	var k := Klei.new()
	k.maat = 0.82
	k.draai(-10)
	for s: float in [-1.0, 1.0]:
		k.groep = 1
		k.staf(V(s * 27, 0, 0), V(s * 27, 46, 0), 1.6, 1.5, P.HOUT, 3)
	# een hemdje, een sok en een broekje aan de lijn
	k.groep = 2
	var l := Klei.bocht([V(-27, 43, 0), V(0, 39, 0), V(27, 43, 0)], 6)
	k.slang(l, 0.7, R.WIT, 3)
	k.groep = 3
	k.plank([[-22, 40], [-25, 33], [-20, 31], [-20, 18], [-8, 18], [-8, 31], [-3, 33], [-6, 40]], 1.5, P.BLAUW, 2, 0.8).verf = func(q: Vector3) -> Variant: return [R.WIT, 1] if fposmod(q.y, 5.0) < 2.2 else null
	k.groep = 4
	k.plank(Klei.rondom([[0, 39], [0, 28], [1, 21], [6, 20], [10, 22], [9, 26], [5.4, 28], [5.4, 39]], 3), 1.7, R.ROOD, 2, 1.2).verf = func(q: Vector3) -> Variant: return [R.GOUD, 2] if fposmod(q.y, 6.0) < 2.4 else null
	k.groep = 5
	k.plank([[12, 40], [11, 24], [16.4, 24], [18, 32], [19.6, 24], [25, 24], [24, 41]], 1.6, P.MINT, 3, 0.8)
	k.groep = 6
	for x: float in [-20.0, -8.0, 1.4, 4.4, 13.4, 22.6]: k.doos(V(x, 40.6, 1.6), V(0.8, 2.2, 0.9), R.GOUD, 2, 0.3)
	return k.plaat()

static func sop() -> Object:
	var k := Klei.new()
	# een teil met schuim en een spons
	k.groep = 1
	k.bus(V(0, 9, 0), 9.0, 18.4, 22, R.METAAL, 2, 0.8).verf = func(l: Vector3) -> int: return 1 if absf(l.y) < 0.6 or absf(l.y + 5.0) < 0.6 else 0
	k.ring(V(0, 18, 0), 22, 1.4, R.METAAL, 1)
	for s: float in [-1.0, 1.0]: k.slang(Klei.bocht([V(s * 20.6, 14, 2), V(s * 26, 14, 3), V(s * 25, 9, 3), V(s * 20, 9, 2)], 3), 1.3, R.METAAL, 3, 0.2)
	k.groep = 2
	for q: Array in [[0, 20, 0, 9.0], [-10, 19, 4, 7.6], [10, 19, 4, 7.6], [-14, 18, -6, 6.4], [13, 18, -7, 6.4], [0, 19, 11, 7.0], [-5, 25, -3, 7.0], [6, 24, -2, 6.4], [-16, 17, 3, 5.0], [17, 17, 1, 5.0]]: k.bol(V(q[0], q[1], q[2]), V(q[3], q[3] * 0.86, q[3]), P.SNEEUW, 1, 1.0)
	k.groep = 3
	k.doos(V(16, 5, 17), V(7.4, 4.0, 5.0), R.GOUD, 2, 1.6, V(0, 18, 0)).verf = func(l: Vector3) -> Variant: return [P.MINT, 3] if l.y > 1.8 else (2 if Ruis.punt(floori(l.x / 1.8), floori(l.y / 1.8) + floori(l.z / 2.0) * 7, 3) < 0.14 else 0)
	var n := 4
	for q: Array in [[-14, 37, 0, 4.6], [3, 43, 0, 3.6], [15, 36, 0, 3.0]]:
		k.groep = n
		n += 1
		k.bol(V(q[0], q[1], q[2]), Vector3.ONE * q[3], P.WATER, 1).glans = 2.0
	return k.plaat()
