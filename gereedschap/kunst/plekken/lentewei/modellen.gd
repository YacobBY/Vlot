# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bloemenwei: de grote bloem en de boem die ervoor in de plaats stond, de knal van blaadjes, het mutsje, het witte hek en wie er rondspringt.
const Vorm := preload("res://kern/vorm.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Lente := preload("res://plekken/kippenhof/lente.gd")

const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const OOG := Color("#4A3F47")
const STEEL := [Color("#A9D686"), Color("#8ABF74"), Color("#6FA76B"), Color("#578C63"), Color("#45735A")]
const LEVEND := ["hommel", "lam", "vogeltje", "vlinder", "vis"]

static func tabel() -> Dictionary:
	return {"bloem_": bloem, "vouwt": vouwt, "boem_": boem, "knal": knal, "mutsje": mutsje, "vliegt": vliegt, "schutting": schutting, "poortje": poortje, "hommel": hommel, "lam": lam,
		"vogeltje": vogeltje, "vlinder": vlinder, "sjaaltje_": sjaaltje, "vis": vis, "zwemt": zwemt, "waterlelie": waterlelie, "bloesem": Lente.bloesem, "verre_molen": Lente.molen, "waait": waait, "bui": Lente.bui, "niets": niets, "zuil": zuil, "bosje": Lente.bosje}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Lente.leeg(1, 1), 0, 0)
static func waait(p := {}) -> Art.Plaat: return Lente.waait(int(p.get("beeld", 0)), 4, p["sporen"], p.get("lang", 40), Vector2(7.0, 2.6), p.get("zaad", 1))

## Alleen voor de slagschaduw van iets dat plat getekend is: een steel met een bol erop.
static func zuil(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 1.0, int(p.get("hoog", 24)), WIT[0])
	Vorm.ell(v, 0, p.get("hoog", 24), 0, p.get("r", 8.0), p.get("r", 8.0), p.get("r", 8.0), WIT[0])
	return v

# ------------------------------------------------------------------ de bloem, en de boem

const B := 110
const H := 128
const KOP := Vector2(3, -78)        ## het midden van de bloem, vanaf de voet van de steel

static func _steel(t: Penseel) -> void:
	# twee grote bladeren onderaan, met een nerf
	t.vh([[-2, -2], [-14, -10], [-27, -25], [-35, -42], [-24, -37], [-12, -26], [-3, -12]], STEEL, {"toon": 2})
	t.st([[-3, -5], [-14, -18], [-24, -31], [-31, -39]], 1.2, STEEL, {"toon": 1, "lijn": false})
	t.vh([[2, -2], [13, -7], [27, -19], [38, -34], [25, -33], [13, -26], [3, -14]], STEEL, {"toon": 1})
	t.st([[3, -6], [14, -16], [26, -27], [34, -33]], 1.2, STEEL, {"toon": 0, "lijn": false})
	t.slinger([[0, 1], [-2, -18], [1, -38], [KOP.x, KOP.y + 10]], 5.0, STEEL, {"toon": 2})
	t.slinger([[1.4, 0], [-0.6, -18], [2.4, -38], [KOP.x + 1.4, KOP.y + 12]], 1.4, STEEL, {"toon": 1, "lijn": false})
	t.ov(-3, -1, 5, 2.4, STEEL, {"toon": 3})
	t.ov(4, 0, 5, 2.2, STEEL, {"toon": 2})

static func _doek() -> Penseel:
	var t := Penseel.new(B, H)
	t.schuif = Vector2(B / 2, H - 6)
	return t

## Een prachtige grote bloem: drie kransen blaadjes en een geel hart. 1 en 2: hij wiegt.
static func bloem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _doek()
	_steel(t)
	var c: Vector2 = KOP + Vector2([0, 2, -2][k], [0, 1, 1][k])
	_kransen(t, c, [1.0, 1.0, 1.0], [0.0, 4.0, -4.0][k])
	_hart(t, c, 1.0)
	return Art.Plaat.new(t.klaar(), -B / 2, -H + 6)

## Geel, want zo staat het in het verhaal: wie eraan ruikt heeft geel stof op zijn bril.
const KRANS := [
	[Color("#FFD564"), Color("#F9C044"), Color("#EEA832"), Color("#D78A2A"), Color("#AF6A27")],
	[Color("#FFE995"), Color("#FFDB70"), Color("#FAC850"), Color("#EDAE3E"), Color("#CF8C32")],
	[Color("#FFFBE2"), Color("#FFF3BE"), Color("#FFE897"), Color("#FAD36E"), Color("#E9B350")]]
const HART := [Color("#F7B96A"), Color("#EC9A4C"), Color("#D67D3C"), Color("#B66433"), Color("#8E4C2C")]

## De drie kransen, van buiten naar binnen; `open` zegt van elk hoe ver hij open is (0 = niet te zien, 1 = helemaal).
static func _kransen(t: Penseel, c: Vector2, open: Array, draai := 0.0) -> void:
	for laag in 3:
		var o_: float = open[laag]
		if o_ <= 0.0: continue
		var n: int = [11, 10, 8][laag]
		var lang: float = [34.0, 26.5, 18.5][laag] * o_
		var breed: float = [8.2, 7.4, 6.4][laag] * lerpf(0.72, 1.0, o_)
		var rij: Array = KRANS[laag]
		for j in n:
			var i: int = (j / 2 + 1) * (1 if j % 2 else -1) if j > 0 else 0            # eerst boven, dan naar beneden: wat onder zit ligt bovenop
			var g := deg_to_rad(-90.0 + i * 360.0 / n + laag * 17.0 + draai)
			var d := Vector2(cos(g), sin(g))
			var o := Vector2(-d.y, d.x)
			var pt := func(u: float, w: float) -> Array:
				var q: Vector2 = d * u + o * w
				return [c.x + q.x, c.y + q.y * 0.90]
			# een blaadje: smal bij het hart, rond in het midden, met een klein puntje
			var rand: Array = []
			for q in [[4, 2.4], [0.45 * lang, 0.86 * breed], [0.68 * lang, breed], [0.86 * lang, 0.72 * breed], [lang, 0.0], [0.86 * lang, -0.72 * breed], [0.68 * lang, -breed], [0.45 * lang, -0.86 * breed], [4, -2.4]]: rand.append(pt.call(q[0], q[1]))
			var licht := d.dot(Vector2(0.62, -0.78))
			t.vh(rand, rij, {"toon": 1 if licht > 0.25 else (2 if licht > -0.55 else 3)})
			# het licht langs een kant, en een nerf naar het hart
			t.st([pt.call(0.52 * lang, 0.45 * breed), pt.call(0.84 * lang, 0.34 * breed)], 2.4, rij, {"toon": 0 if licht > -0.3 else 1, "lijn": false, "glad": true, "op": true})
			t.st([pt.call(5, 0), pt.call(0.66 * lang, 0)], 1.1, rij, {"toon": 4, "lijn": false, "glad": true, "op": true})

static func _hart(t: Penseel, c: Vector2, s: float) -> void:
	t.ov(c.x, c.y, 10.6 * s, 9.6 * s, HART, {"toon": 4})
	t.ov(c.x + 0.4, c.y - 0.8, 9.2 * s, 8.2 * s, HART, {"bol": true, "lijn": false})
	for i in int(34 * s * s):
		var a := i * 2.4
		var q: Vector2 = c + Vector2(0.4, -0.8) + Vector2(cos(a), sin(a) * 0.90) * 1.48 * sqrt(float(i))
		t.stip([[roundi(q.x), roundi(q.y)]], HART[3] if i % 3 else Palet.GEEL[0])

const PAARS := [Color("#C9AEEA"), Color("#A98AD6"), Color("#8B6DC0"), Color("#70559F"), Color("#58437F")]

## De bloemblaadjes piepen boven uit de knop: ronde puntjes, van buiten naar binnen. Ze zitten erachter, anders lijkt het een kroontje.
static func _kuifje(t: Penseel, c: Vector2, hoog: float, lang: float, wijd: float) -> void:
	for q in [[-10.0, 1], [10.5, 0], [-5.0, 1], [6.0, 0], [0.5, 1]]:
		var x: float = q[0] * wijd
		t.ov(c.x + x, c.y - hoog + absf(x) * 0.34, 4.9, lang, KRANS[1], {"toon": q[1], "hoek": x * 2.3})
		t.st([[c.x + x * 1.08, c.y - hoog - lang * 0.66 + absf(x) * 0.5], [c.x + x, c.y - hoog + 2]], 1.1, KRANS[1], {"toon": 3, "lijn": false, "glad": true, "op": true})

## De boem wordt een bloem. 0 het vonkje is uit en het lontje krult om, hij kijkt verbaasd, 1 de blaadjes komen uit de knop, hij lacht met zijn ogen dicht, 2 half open. Daarna komt bloem#0.
static func vouwt(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _doek()
	_steel(t)
	var c := KOP + Vector2(0, 2)
	if k == 2:
		_kransen(t, c - Vector2(0, 1), [0.78, 0.70, 0.62], -12.0)
		_hart(t, c - Vector2(0, 1), 0.72)
		return Art.Plaat.new(t.klaar(), -B / 2, -H + 6)
	if k == 0: t.slinger([[c.x + 1, c.y - 20], [c.x + 2, c.y - 29], [c.x + 10, c.y - 31], [c.x + 13, c.y - 24], [c.x + 8, c.y - 21]], 2.6, HOUT, {"toon": 1})
	else: _kransen(t, c - Vector2(0, 3), [0.86, 0.0, 0.0], -20.0)
	var r: float = [24.5, 19.5][k]
	_kuifje(t, c, r * 0.80, [11.5, 11.0][k], [1.25, 1.15][k])
	t.ov(c.x, c.y, r, r * 0.915, PAARS, {"bol": true})
	for s in [-1.0, 1.0]: t.slinger([[c.x + 1, c.y - r * 0.84], [c.x + s * r * 0.46, c.y - r * 0.62], [c.x + s * r * 0.72, c.y - r * 0.12], [c.x + s * r * 0.62, c.y + r * 0.46]], 1.2, PAARS, {"toon": 3, "lijn": false, "glad": true, "op": true})
	# de kelkblaadjes buigen opzij
	var u: float = [1.0, 1.25][k]
	for q in [[-19, 5, -9, 19], [19, 5, 9, 19], [-8, 9, -2, 22], [8, 9, 3, 22]]: t.vh([[c.x + q[0] * u, c.y + q[1]], [c.x + (q[2] + signf(q[0]) * 6) * u, c.y + q[3] - 4], [c.x + q[2] - signf(q[0]) * 3, c.y + q[3]], [c.x + q[0] * 0.3, c.y + 15]], STEEL, {"toon": 2 if q[0] < 0 else 1})
	t.ov(c.x, c.y + 20, 9, 4, STEEL, {"toon": 2})
	# het gezicht
	var f: float = r / 24.0
	for s in [-1.0, 1.0]:
		t.ov(c.x + s * 13 * f, c.y + 5 * f, 5.4 * f, 4.0 * f, [Color("#F0B6DC"), Color("#E59CCB"), Color("#D583B8")], {"toon": 1, "lijn": false, "glad": true})
		if k == 0:
			t.ov(c.x + s * 7.5, c.y - 4, 5.2, 6.6, WIT, {"toon": 0})
			t.ov(c.x + s * 7.5, c.y - 3.4, 2.4, 2.8, [OOG, OOG, OOG], {"lijn": false, "glad": true, "toon": 0})
			t.stip([[roundi(c.x + s * 7.5 + 1), roundi(c.y - 5)]], WIT[0])
		else: t.slinger([[c.x + s * 7 - 4, c.y - 2], [c.x + s * 7, c.y - 6.5], [c.x + s * 7 + 4, c.y - 2]], 1.9, [OOG, OOG], {"toon": 0, "lijn": false, "glad": true})
	if k == 0: t.ov(c.x, c.y + 7.5, 2.4, 2.8, [Color("#7E3F63"), Color("#6A3455")], {"toon": 0, "lijn": false, "glad": true})
	else: t.slinger([[c.x - 4.5, c.y + 5], [c.x, c.y + 8.6], [c.x + 4.5, c.y + 5]], 1.9, [Color("#6A3455"), Color("#6A3455")], {"toon": 0, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -B / 2, -H + 6)

## Een dikke ronde knop met een lontje. Hij kijkt scheel omhoog naar het vonkje. 0 tot 3: het vonkje spettert, de knop zwelt op en weer af.
static func boem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := _doek()
	_steel(t)
	var dik: float = [0.0, 0.7, 1.4, 0.7][k]
	var c := KOP + Vector2(0, 2)
	var paars := [Color("#C9AEEA"), Color("#A98AD6"), Color("#8B6DC0"), Color("#70559F"), Color("#58437F")]
	# het lontje: een touwtje dat omkrult
	t.slinger([[c.x + 1, c.y - 20], [c.x, c.y - 31], [c.x + 7, c.y - 38], [c.x + 15, c.y - 35], [c.x + 18, c.y - 29]], 2.6, HOUT, {"toon": 1})
	_kuifje(t, c, 18.5 + dik, 9.5, 1.0)
	t.ov(c.x, c.y, 23.5 + dik, 21.5 + dik, paars, {"bol": true})
	# de naden tussen de dichte bloemblaadjes
	for s in [-1.0, 1.0]:
		t.slinger([[c.x + 1, c.y - 20 - dik], [c.x + s * 11, c.y - 15], [c.x + s * (17 + dik), c.y - 3], [c.x + s * 15, c.y + 11]], 1.2, paars, {"toon": 3, "lijn": false, "glad": true, "op": true})
	# de kelkblaadjes onderaan
	for q in [[-19, 5, -9, 19], [19, 5, 9, 19], [-8, 9, -2, 22], [8, 9, 3, 22]]: t.vh([[c.x + q[0], c.y + q[1]], [c.x + q[2] + signf(q[0]) * 6, c.y + q[3] - 4], [c.x + q[2] - signf(q[0]) * 3, c.y + q[3]], [c.x + q[0] * 0.3, c.y + 15]], STEEL, {"toon": 2 if q[0] < 0 else 1})
	t.ov(c.x, c.y + 20, 9, 4, STEEL, {"toon": 2})
	# het gezicht: bolle wangen, en twee ogen die scheel naar het vonkje kijken
	for s in [-1.0, 1.0]:
		t.ov(c.x + s * 13, c.y + 5, 5.2 + dik * 0.4, 4.0 + dik * 0.4, [Color("#F0B6DC"), Color("#E59CCB"), Color("#D583B8")], {"toon": 1, "lijn": false, "glad": true})
		t.ov(c.x + s * 7.5, c.y - 4, 5.2, 6.6, WIT, {"toon": 0})
		t.ov(c.x + s * 7.5 - s * 1.6 + 0.6, c.y - 7, 2.2, 2.6, [OOG, OOG, OOG], {"lijn": false, "glad": true, "toon": 0})
		t.stip([[roundi(c.x + s * 7.5 - s * 1.6), roundi(c.y - 9)]], WIT[0])
		t.st([[c.x + s * 4, c.y - 13 - dik], [c.x + s * 11, c.y - 14.5 - dik + (1 if s > 0 else 0)]], 1.5, paars, {"toon": 4, "lijn": false, "glad": true})
	t.ov(c.x, c.y + 6.5, 2.6, 2.0 + dik * 0.5, [Color("#7E3F63"), Color("#6A3455")], {"toon": 0, "lijn": false, "glad": true})
	var img := t.klaar()
	# het vonkje: een sterretje dat flakkert
	var m := Vector2(roundi(c.x + 18) + B / 2, roundi(c.y - 28) + H - 6)
	var punten: int = [4, 4, 6, 4][k]
	var r: float = [5.2, 6.6, 7.4, 5.8][k]
	var om: float = [0.0, 0.5, 0.2, 0.9][k]
	for y in range(-9, 10):
		for x in range(-9, 10):
			var a := atan2(y, x) + om
			var l := Vector2(x, y).length() / (r * (0.34 + 0.66 * pow(absf(cos(a * punten / 2.0)), 3.0)))
			if l <= 1.0: Lente.stip(img, int(m.x) + x, int(m.y) + y, Color("#FFFDF0") if l < 0.45 else (Palet.GEEL[2] if l < 0.78 else Palet.HERFST[2]))
	for q in [[[7, -6], [-8, -4], [5, 7]], [[9, 0], [-5, -9], [-7, 5]], [[-9, 1], [6, -9], [9, 5]], [[3, -10], [-9, -3], [8, 7]]][k]:
		for w in [[0, 0], [1, 0], [0, 1]]: Lente.stip(img, int(m.x) + q[0] + w[0], int(m.y) + q[1] + w[1], Palet.GEEL[2] if w == [0, 0] else Palet.HERFST[2])
	return Art.Plaat.new(img, -B / 2, -H + 6)

## BOEM: een wolk bloemblaadjes. 0 een plofje, 1 en 2 ze vliegen alle kanten op, 3 ze dwarrelen omlaag. Voetpunt: dat van de bloem.
static func knal(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const BB := 190
	const HH := 176
	var img := Lente.leeg(BB, HH)
	var c := Vector2(BB / 2.0 + KOP.x, HH - 24 + KOP.y + 8)
	var groot: float = [27.0, 52.0, 72.0, 78.0][k]
	# een zacht wolkje erachter, dat meteen weer oplost
	if k < 2:
		for i in 9:
			var g := TAU * i / 9.0
			var m: Vector2 = c + Vector2(cos(g), sin(g) * 0.88) * groot * float([0.55, 0.62][k])
			var r: float = [13.0, 9.0][k] * (0.8 + 0.4 * Ruis.punt(i, 2, 4))
			for y in range(floori(m.y - r), ceili(m.y + r) + 1):
				for x in range(floori(m.x - r), ceili(m.x + r) + 1):
					var l := Vector2(x - m.x, y - m.y).length() / r
					if l < 1.0 and (k == 0 or l < 0.75 or (x + y) % 2): Lente.stip(img, x, y, Color("#FFFFFF") if (y - m.y) < r * 0.2 else Color("#FFF3D2"))
	# het licht van de plof
	if k < 2:
		var st: float = [21.0, 15.0][k]
		for y in range(-24, 25):
			for x in range(-24, 25):
				var a := atan2(y, x)
				var r: float = st * (0.55 + 0.45 * pow(absf(cos(a * 4.0)), 2.0))
				var l := Vector2(x, y).length() / r
				if l < 1.0: Lente.stip(img, roundi(c.x) + x, roundi(c.y) + y, Color("#FFFDF0") if l < 0.55 else (Color("#FFF0B8") if l < 0.8 else Palet.GEEL[2]))
	# de blaadjes zelf: eerst wat ver weg is
	var kl := [
		[Color("#FFE995"), Color("#FACB52"), Color("#D2942F")], [Color("#FFF6CC"), Color("#FFE58A"), Color("#DDA843")],
		[Color("#FFFFFF"), Color("#FFF8DA"), Color("#EBC468")], [Color("#FFEFAE"), Color("#FFD765"), Color("#D2942F")],
		[Color("#FFFFFF"), Color("#FFEFF4"), Color("#EFB9CB")]]
	var n: int = [34, 52, 50, 34][k]
	for i in n:
		var g := i * 2.399963 + k * 0.16
		var snel := 0.30 + 0.70 * sqrt(Ruis.punt(i, 5, 9))
		var val: float = [0.0, 2.0, 10.0, 34.0][k] * (0.6 + 0.8 * Ruis.punt(i, 6, 9))
		var m: Vector2 = c + Vector2(cos(g), sin(g) * 0.88) * groot * snel + Vector2(0, val)
		var draai := g + k * (1.1 if i % 2 else -0.9) + Ruis.punt(i, 7, 9) * 1.4
		var lang := 6.4 + 1.8 * Ruis.punt(i, 8, 9)
		var breed: float = lang * ([0.50, 0.62, 0.36, 0.56][(i + k) % 4])
		Lente.blaadje(img, m, draai, lang, breed, kl[i % 5 if i % 10 != 4 else 1])
	return Art.Plaat.new(img, -BB / 2, -HH + 24)

## Een mutsje zo klein als een ei, met twee puntjes waar oren in passen, in de strepen van de sjaal van het vosje. 1: er waait iets onder.
static func mutsje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl := {"r": Color("#3F657C"), "g": Color("#6CAFD5"), "G": Color("#5B90C2"), "y": Color("#F1F9FD"), "Y": Color("#D7DDE9"), "w": Color("#F1F9FD"), "W": Color("#C4C6DF"), "s": Color(0, 0, 0, 0) if p.get("los", false) else Color(0.15, 0.09, 0.36, 0.25)}
	var l := ["..rr...........rr..", ".rggr.........rggr.", ".rgGgrrrrrrrrrgGgr.", ".rgGggggggggggGGgr.", "..rggggggggggggGr..", "..ryyyyyyyyyyyyYr..", ".ryyyyyyyyyyyyyYYr.", ".rggggggggggggggGr.", ".rggggggggggggggGr.", ".ryyyyyyyyyyyyyYYr.", "rwwWwwWwwWwwWwwWwwr", "rwwWwwWwwWwwWwwWwWr", ".rWWWWWWWWWWWWWWWr.", "ssrrrrrrrrrrrrrrr..", ".sssssssssssss....."]
	if k == 1: l = ["...rr...........rr.", "..rggr.........rggr", "..rgGgrrrrrrrrrgGgr", "..rgGggggggggggGGgr", "...rggggggggggggGr.", "...ryyyyyyyyyyyyYr.", "..ryyyyyyyyyyyyyYYr", "..rggggggggggggggGr", ".rwwWgggggggggggggr", ".rwwWwwWyyyyyyyyyYr", "..rWWwwWwwWwwyyyyYr", "...rrWWwwWwwWwwWwwr", ".sss.rrrWWwwWwwWwwr", "sssssss.rrrrWWWWWr.", ".sssssssssss.rrrr.."]
	return Teken.vel(l, kl, -9, -13)

## Het mutsje wipt op en waait weg: in acht beeldjes buitelt het over het hek, steeds kleiner, naar de molen in de verte. Voetpunt: waar het mutsje lag.
static func vliegt(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img: Image = mutsje({"los": true}).img.duplicate()
	for i in k % 4: img.rotate_90(CLOCKWISE)
	var maat: float = [1.0, 1.0, 1.0, 0.9, 0.76, 0.6, 0.46, 0.32][k]
	if maat < 1.0: img.resize(roundi(img.get_width() * maat), roundi(img.get_height() * maat), Image.INTERPOLATE_NEAREST)
	var q: Vector2i = [Vector2i(2, -22), Vector2i(12, -52), Vector2i(15, -88), Vector2i(2, -124), Vector2i(-24, -154), Vector2i(-56, -180), Vector2i(-90, -204), Vector2i(-118, -226)][k]
	return Art.Plaat.new(img, q.x - img.get_width() / 2, q.y - img.get_height() / 2)

## Het eind van een heel lange sjaal, dat achter de boom vandaan steekt: daar zit iemand. 0 en 1: het wappert. 2 tot 4: het glipt weg achter de stam. Voetpunt: de rand van de stam.
static func sjaaltje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lang: int = [25, 25, 16, 7, 0][k]
	var img := Lente.leeg(32, 26)
	if lang == 0: return Art.Plaat.new(img, 0, -12)
	var kl := {"b": [Color("#8CC6E4"), Color("#6CAFD5"), Color("#5B90C2")], "w": [Color("#FFFFFF"), Color("#F1F9FD"), Color("#D0D5E8")]}
	var rand := Color("#3F657C")
	for x in lang + 1:
		var u := x + 25 - lang                                         # de strepen schuiven mee
		var m := 8.0 + sin(u * 0.30 + (1.3 if k == 1 else 0.0)) * (1.0 + u * 0.06) + u * 0.22
		for y in range(floori(m - 4.0), ceili(m + 4.0) + 1):
			var d := absf(y - m)
			if d > 3.9 or (x > lang - 3 and posmod(y, 2) == 1): continue
			var s: Array = kl["b" if posmod((25 - u) / 5, 2) == 1 else "w"]
			Lente.stip(img, x, y, rand if d > 3.0 else (s[0] if y < m - 1.2 else (s[2] if y > m + 1.4 else s[1])))
	return Art.Plaat.new(img, 0, -12)

static func waterlelie(_p := {}) -> Art.Plaat:
	return Teken.vel([
		".....r.....",
		"..r.rwr.r..",
		".rwrwwwrwr.",
		"rwwwwgwwwwr",
		".rpwgggwpr.",
		"..rpwgwpr..",
		"...rpppr...",
		"....rrr...."], {"w": Color("#FFFFFF"), "p": Color("#F3D3E0"), "r": Color("#B98FAF"), "g": Palet.GEEL[2]}, -5, -7)

## Het visje uit de vijver. 0 kringen, 1 tot en met 5 de boog, 6 de plons. Voetpunt: het water, midden onder de boog.
static func vis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var nul := Vector2(26, 42)
	var licht: Color = WIT[0]
	var kring := Palet.WATER[0] as Color
	var ring := func(img: Image, cx: float, rx: float, ry: float, kl: Color, gat: int) -> void:
		for i in 64:
			var h := i * TAU / 64.0
			if gat > 0 and (i / gat) % 3 == 2: continue
			Lente.stip(img, roundi(nul.x + cx + cos(h) * rx), roundi(nul.y + sin(h) * ry), kl)
	if k == 0 or k == 6:
		var img := Lente.leeg(54, 48)
		if k == 0:
			ring.call(img, -11.0, 7.0, 2.6, kring, 0)
			ring.call(img, -11.0, 2.6, 1.0, licht, 0)
			return Art.Plaat.new(img, -26, -42)
		ring.call(img, 11.0, 9.0, 3.4, kring, 0)
		ring.call(img, 11.0, 4.6, 1.6, licht, 0)
		for q: Array in [[4, -5], [4, -4], [8, -9], [8, -8], [13, -10], [13, -9], [18, -6], [18, -5], [11, -4], [15, -3], [1, -2], [21, -2]]: Lente.stip(img, int(nul.x) + int(q[0]), int(nul.y) + int(q[1]), licht)
		return Art.Plaat.new(img, -26, -42)
	var goud := [Color("#FFD793"), Color("#FBB765"), Color("#F0924A"), Color("#D3713F"), Color("#A9543A")]
	var room := [Color("#FFFAEE"), Color("#FFEFD2"), Color("#F8D9B0"), Color("#E7BC90"), Color("#C79A74")]
	var hoek: float = [0.0, -76.0, -40.0, 0.0, 40.0, 76.0][k]
	var c: Vector2 = [Vector2.ZERO, Vector2(-11, -7), Vector2(-7, -21), Vector2(0, -28), Vector2(7, -21), Vector2(11, -7)][k]
	var t := Penseel.new(54, 48)
	t.schuif = nul
	var f := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(hoek)) + c
		return [q.x, q.y]
	var zwaai: float = [0.0, 1.5, 0.8, -1.2, 0.8, 1.5][k]
	t.vh([f.call(-5, 0), f.call(-13, -6 + zwaai), f.call(-11, zwaai * 0.5), f.call(-13, 6 + zwaai)], goud, {"toon": 2})
	t.vh([f.call(-4, -4), f.call(-1, -8.6), f.call(4, -4)], goud, {"toon": 2})
	t.ov(c.x, c.y, 8.2, 5.6, goud, {"toon": 1, "hoek": hoek, "bol": true})
	var buik: Array = f.call(1.0, 3.2)
	t.ov(buik[0], buik[1], 5.8, 2.2, room, {"toon": 1, "hoek": hoek, "lijn": false, "op": true, "glad": true})
	var vin: Array = f.call(-1.6, 1.6)
	t.ov(vin[0], vin[1], 2.8, 1.5, goud, {"toon": 3, "hoek": hoek + 28.0, "lijn": false, "op": true, "glad": true})
	var oog: Array = f.call(4.4, -1.2)
	t.zet(roundi(oog[0]) - 1, roundi(oog[1]) - 1, ["kw", "kk"], {"k": Color("#2E2630"), "w": licht})
	var img := t.klaar()
	if k == 1 or k == 5:
		for y in range(int(nul.y), img.get_height()): for x in img.get_width(): img.set_pixel(x, y, Color(0, 0, 0, 0))       # wat nog onder water zit
		ring.call(img, c.x, 8.0, 2.4, licht, 0)
		for q: Array in [[-9, -4], [-7, -7], [8, -5], [10, -2], [6, -9]]: Lente.stip(img, int(nul.x + c.x) + int(q[0]), int(nul.y) + int(q[1]), licht)
	elif k == 2 or k == 4:
		for q: Array in [[-4, -9], [1, -6], [4, -11], [-8, -4]]: Lente.stip(img, int(nul.x + c.x) + int(q[0]), int(nul.y) + int(q[1]), licht)
	return Art.Plaat.new(img, -26, -42)

## Hetzelfde visje onder water: 8 beeldjes, heen en weer. Zo zie je dat er iets in de vijver zit.
static func zwemt(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var rijen: Array = [["t....bbbb...", "tt.bbbbbbbb.", ".ttbbbbbbbbb", ".ttbbbbbbbbb", "tt.dddddddd.", "t....dddd..."], [".....bbbb...", "t..bbbbbbbb.", "tttbbbbbbbbb", "tttbbbbbbbbb", "...dddddddd.", ".....dddd..."]][k % 2]
	if k > 3: rijen = rijen.map(func(q: String) -> String: return q.reverse())
	return Teken.vel(rijen, {"b": Color("#F4B077"), "d": Color("#DE9566"), "t": Color("#E8A06C")}, [-17, -12, -6, 0, 3, 0, -6, -12][k] as int, [-7, -8, -8, -7, -6, -5, -5, -6][k] as int)

# ------------------------------------------------------------------ het hek

const HH_ := 13

## Een wit hek langs z (de zonkant is naar ons toe). lang.
static func schutting(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 40)
	for z in range(0, lang, 13):
		Vorm.bx(v, 0, 0, z, 2, HH_, 2, WIT[1])
		Vorm.bx(v, 0, HH_, z, 2, 1, 2, WIT[0])
	for y in [4, 9]: Vorm.bx(v, 1, y, 0, 1, 2, lang, WIT[0] if y > 4 else WIT[1])
	return v

## Het poortje, 20 breed. Voetpunt: de kant van het scharnier (de paal linksonder). 0 dicht, 1 half, 2 open (naar achteren).
static func poortje(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	const L := 19
	var vl: Array = []                                    # plat: (a = langs, y)
	for a in range(0, L):
		for y in range(1, HH_ + 2):
			var schuin := absf(y - 2.0 - (a / (L - 1.0)) * (HH_ - 2.0)) < 0.9
			if a in [0, 1, L - 2, L - 1] or y in [2, 3, HH_, HH_ - 1] or schuin: vl.append([a, y, WIT[0] if y >= HH_ - 1 or a < 2 else WIT[1]])
	for y in [6, 7]: vl.append([L - 2, y, Palet.GEEL[2]])
	var v: Array = []
	for q in vl:
		match k:
			0: v.append({"x": 0, "y": q[1], "z": -q[0], "k": q[2]})
			1: v.append({"x": -roundi(q[0] * 0.42), "y": q[1], "z": -roundi(q[0] * 0.90), "k": q[2]})
			2: v.append({"x": -q[0], "y": q[1], "z": 0, "k": q[2]})
	return v

# ------------------------------------------------------------------ wie er rondspringt

## Een dikke hommel. 0 en 1: vleugels op en neer; zijn strepen blijven altijd te zien.
static func hommel(p := {}) -> Art.Plaat:
	var kl := {"y": Color("#FBD673"), "Y": Color("#E9B650"), "k": Color("#5B4A55"), "K": Color("#473A48"), "w": WIT[0], "W": Color("#DCEAF6"), "r": Color("#4A3B45"), "o": WIT[0]}
	if int(p.get("beeld", 0)) == 2:                             # hij zit: de vleugels liggen plat op zijn rug
		return Teken.vel(["..................", "..................", "..................", "..................", "....WWWWWrrrrr....", "..WWwwwwwWyykkrr..", ".WwwwwwwWyyykkkyr.", ".rWWWWWWyyyykkyyyr", ".rwwWkkkyyyykkyykr", ".rWWWkkkyyYkkkyoKr", "..rWWKKKYYYKKKYKr.", "...rrKKYYYYKKYrr..", ".....rrrrrrrrr....", "......r..r..r....."], kl, -9, -8)
	if int(p.get("beeld", 0)) % 2 == 0:
		return Teken.vel([
			"....WWW..WWW......", "...WwwwWWwwwW.....", "...WwwwwWwwwwW....", "....WwwwWWwwwW....", ".....rrrrrrrrr....", "...rrwwkkyyykkrr..", "..rwwwkkkyyykkkyr.", ".rwwwWkkyyyykkyyyr", ".rwwWkkkyyyykkyykr", ".rWWWkkkyyYkkkyoKr", "..rWWKKKYYYKKKYKr.", "...rrKKYYYYKKYrr..", ".....rrrrrrrrr....", "......r..r..r....."], kl, -9, -8)
	return Teken.vel([
		"..................", "..................", "..................", ".WWWW.......WWWW..", "WwwwwWrrrrrWwwwwW.", ".WWrrwwkkyyykkWW..", "..rwwwkkkyyykkkyr.", ".rwwwWkkyyyykkyyyr", ".rwwWkkkyyyykkyykr", ".rWWWkkkyyYkkkyoKr", "..rWWKKKYYYKKKYKr.", "...rrKKYYYYKKYrr..", ".....rrrrrrrrr....", "......r..r..r....."], kl, -9, -8)

## Een wit lammetje met een donker kopje. 0 staat, 1 graast, 2 springt met alle pootjes, 3 roept.
static func lam(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(52, 50)
	t.schuif = Vector2(24, 44)
	var wol := [Color("#FFFFFF"), Color("#FBF7F2"), Color("#EDE6E8"), Color("#D5CCD6"), Color("#B9AEBE")]
	var bruin := [Color("#A08C8C"), Color("#85727A"), Color("#6E5D68"), Color("#5A4B57"), Color("#483C48")]
	var op: float = -9.0 if k == 2 else 0.0
	# de pootjes
	var poten: Array = [[-9, 0], [-4, 1], [5, 1], [9, -1]] if k != 2 else [[-15, 2], [-9, 4], [8, 4], [14, 1]]
	for i in 4:
		var x: float = [-8.0, -4.0, 5.0, 8.0][i]
		t.st([[x, -9 + op], [poten[i][0], poten[i][1] - 1 + op * 0.55]], 3.0, bruin, {"toon": 3 if i in [0, 3] else 2})
	# een lijf van wol: allemaal bolletjes
	t.ov(-14, -15 + op, 3.4, 3.0, wol, {"toon": 2})
	for q in [[-7, -13, 7.0, 6.2], [1, -12, 7.6, 6.0], [7, -14, 6.2, 6.0], [-4, -18, 7.0, 5.4], [4, -18, 6.4, 5.0]]: t.ov(q[0], q[1] + op, q[2], q[3], wol, {"bol": true, "lijn": false, "toon": 1})
	for q in [[-9, -9], [-2, -7], [5, -8], [-11, -15], [0, -14]]: t.st([[q[0] - 2, q[1] + op], [q[0], q[1] + 1 + op], [q[0] + 2, q[1] + op]], 1.1, wol, {"toon": 3, "lijn": false, "glad": true, "op": true})
	# het kopje
	var kx: float = [14.0, 16.0, 15.0, 14.0][k]
	var ky: float = [-21.0, -6.0, -23.0, -23.0][k] + op
	t.ov(kx - 6.5, ky + 0.5, 4.2, 2.2, bruin, {"toon": 2, "hoek": 24.0})
	t.ov(kx, ky, 5.6, 5.2, bruin, {"toon": 1, "bol": true})
	t.ov(kx + 2.6, ky + 2.8, 3.8, 3.0, bruin, {"toon": 1, "lijn": false})
	t.ov(kx + 4.6, ky - 3.0, 3.6, 1.9, bruin, {"toon": 2, "hoek": -28.0})
	for q in [[-2.0, -5.0, 3.2], [1.4, -5.6, 3.0], [-0.4, -7.2, 2.6]]: t.ov(kx + q[0], ky + q[1], q[2], q[2] * 0.85, wol, {"toon": 1, "lijn": false})
	for q in [[-2, 0], [3, 0]]:
		if k != 1: t.zet(roundi(kx) + q[0], roundi(ky) + q[1] - 2, ["ww", "wk", "wk"], {"k": Color("#2E2630")})
		else: t.zet(roundi(kx) + q[0], roundi(ky) + q[1], ["ww", "kk"], {"k": Color("#2E2630")})
	t.zet(roundi(kx) + 3, roundi(ky) + 3, ["kk"], {"k": bruin[4]})
	if k == 3: t.ov(kx + 3.2, ky + 5.4, 1.8, 1.6, [Palet.ROOD[1], Palet.ROOD[2], Palet.ROOD[3]], {"toon": 1, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -24, -44)

## Een pimpelmeesje op het hek. 0 zit, 1 zingt, 2 en 3 fladdert even op. Naar het roodborstje van plekken/weg (Los).
static func vogeltje(p := {}) -> Art.Plaat:
	var kl := {"n": Color("#44658F"), "b": Palet.BLAUW[2], "d": Palet.BLAUW[3], "o": Palet.GEEL[1], "O": Palet.GEEL[2], "w": WIT[0], "W": WIT[2], "k": OOG, "y": HOUT[6]}
	return [Teken.vel([
			"......nnnn...", ".....nbbbbn..", ".....nwkwwny.", "....nbwwoon..", "...nbbooooon.", "..nbddbooOn..", ".nbdddbwwWn..", "nbdnnbwwWn...", "nn...nnnn....", "......y.y...."], kl, -7, -9),
		Teken.vel([
			".......nnn.y.", "......nbbbny.", ".....nbwkww..", "....nbbwwoony", "...nbbooooon.", "..nbddboooOn.", ".nbdddbwwwWn.", "nbdnnbwwwWn..", "nn...nnnnn...", "......y.y...."], kl, -7, -9),
		Teken.vel([
			"..nn....nn....", ".nbdn..ndbn...", ".nbddnnddbnn..", "..nbbbbbbwkwn.", "...nbbbbwooony", "..nbbboooooon.", ".nbdnwwwwWnn..", "nbdn.nnnnn....", "nn............"], kl, -7, -21),
		Teken.vel([
			"..............", "......nnnn....", "..nnnnbbwkwn..", "nnbbbbbbwooony", "nbdnnbbooooon.", "nn.nbdwwwwWn..", "..nbddnnnnn...", "..nbdn........", "...nn........."], kl, -7, -21)][int(p.get("beeld", 0)) % 4]

static func vlinder(p := {}) -> Art.Plaat:
	var kl := {"v": Color("#FFF0B8"), "V": Palet.GEEL[2], "k": Palet.AARDE[4]}
	return Teken.vel([["VV...VV", "VvVkVvV", ".VvkvV.", "..VkV..", ".VvkvV.", "..V.V.."], [".V...V.", ".VVkVV.", "..vkv..", "..VkV..", "..vkv..", "......."], ["...V...", "..VkV..", "...k...", "...k...", "...v...", "......."], [".V...V.", ".VVkVV.", "..vkv..", "..VkV..", "..vkv..", "......."]][int(p.get("beeld", 0)) % 4], kl, -3, -5)
