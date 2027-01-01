# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad.gd"
## SCHILDPAD van het archief (Tenzij), een zij. Ze begint altijd bij vroeger, en komt niet altijd aan. Haar schild is een ladekast: elk vak is een laatje met een leeg kaartje en een koperen knopje. Ze is haar bril kwijt
## sinds het oude stadhuis; hij ligt boven op haar schild, en iedereen ziet het behalve zij. Een zilveren knotje, een lila omslagdoek, en ogen die ze tot spleetjes knijpt.
## Haar lijf, haar poten en haar houdingen komen van Schildje (schildpad.gd, uit Leesspel): ook doe("schild"), haar kop en poten weg, want dat gaat sneller dan opzij stappen. Erbij:
##   stoft (A en B)     met een plumeau;  bril (A en B)  de bril schuift een stukje, en zij merkt niets
##   la (A en B)        er schiet een laatje open, met een kaartje eruit
##   drijft (A en B)    ze is ingeschreven als boot: haar schild op het water. Ook drijft_praatA, drijft_praatB en drijft_knipper. Haar voetpunt ligt op het water
## Waar de bril ligt staat bij `anker` als `bril`, en het midden boven op haar schild (voor een emmer) als `rug`.
const HAAR := Color("#EEEAF2")
const HAAR_D := Color("#C3BCD0")
const SJAAL_ := Color("#A485BC")
const SJAAL_D := Color("#7D619A")
const KAART := Color("#FFF6DC")
const KNOP := Color("#F4CC62")
const LA_IN := Color("#5E382E")
const GLAS_ := Color("#DDF0F4")
const MONTUUR := Color("#B98A35")
const PLUIM := [Color("#F0A3B0"), Color("#FBDCDD")]
const STEEL := Color("#A9744C")
const WATER := Color("#CFEBF6")

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B9B983"), "d": Color("#8A8C5F"), "e": Color("#E3A99A"), "l": Color("#ECE8BE"), "t": Color("#FBF6E2"),
			"s": Color("#9E6446"), "s1": Color("#BF8459"), "s2": KAART, "s3": Color("#6C4133"), "r": Color("#E0B277"), "r1": Color("#C08A57")},
		"loop": [0.45, 0.22, 0.5],
		"plek": "gevonden",
		"eigen": {"schildA": {"schild": 1}, "schildB": {"schild": 2}, "stoftA": {"poot": 1, "stoft": 1, "oog": 5}, "stoftB": {"poot": 1, "stoft": 2, "oog": 5, "hy": 1}, "brilA": {"schuif": 1, "oog": 0}, "brilB": {"schuif": 2, "oog": 3},
			"laA": {"la": 1, "oog": 0}, "laB": {"la": 2, "oog": 4, "mond": 0}, "drijftA": {"drijft": 1}, "drijftB": {"drijft": 2}, "drijft_knipper": {"drijft": 1, "oog": 3}, "drijft_praatA": {"drijft": 1, "mond": 3, "hy": 1}, "drijft_praatB": {"drijft": 2}},
		"ook": {"schild": "schildA", "stoft": "stoftA", "bril": "brilA", "la": "laA", "drijft": "drijftA"},
	}

# ------------------------------------------------------------------ haar schild: een ladekast

## Elk vak is een laatje van licht hout; het kaartje en het knopje komen er in pixels op (_laatjes), anders worden het vlekken.
func _vakken(q: Vector3) -> Array:
	var n := Vector3(q.x / 8.9, q.y / 8.6, q.z / 8.2).normalized()
	var wie := 0
	var af := 9.0
	var h := _harten()
	for i in h.size():
		var a := n.distance_to(h[i])
		if a < af: af = a; wie = i
	return [C["s1"] if af < 0.36 else C["s"], wie + 1]

func _bouw_schild() -> void:
	super()
	# haar bril, boven op haar schild: het ene glas ligt, het andere staat een beetje op
	_bril_op = _schild * (Vector3(-1.2, 9.1, 0.6) + Vector3(0, -0.2, 1.4) * (1.0 if int(p.get("schuif", 0)) == 1 else 2.0 if int(p.get("schuif", 0)) == 2 else 0.0))

var _bril_op := Vector3.ZERO

# ------------------------------------------------------------------ poten, nek en kop

func model() -> void:
	super()
	if int(p.get("stoft", 0)) > 0: _plumeau()

func _stand() -> Dictionary:
	var s := super()
	if p.has("drijft"):
		s["y"] = 1.0 + (0.35 if int(p["drijft"]) == 2 else 0.0)
		s["op"] = 5.0 if int(p["drijft"]) == 1 else 7.0
		s["kop"] = Vector3(12.6, 12.0 + hy * 0.9 + (0.4 if int(p["drijft"]) == 2 else 0.0), 0.0)
	return s

func _bouw_poten(hop: float) -> void:
	if not p.has("drijft"): return super(hop)
	# op het water zie je alleen twee voorpoten als riemen, en rimpels om haar heen
	var slag := 2.0 if int(p["drijft"]) == 1 else -1.6
	for kant: float in [-1.0, 1.0]:
		var heup: Vector3 = _schild * Vector3(5.0, -0.2, 6.0 * kant)
		buis([heup, heup + Vector3(1.0 + slag * 0.5, 0.4, 3.0 * kant), heup + Vector3(0.6 + slag, -0.6, 5.6 * kant)], [1.8, 1.7, 1.5], C["b"], {"deel": 6 + int(kant)})
	for i in 40:
		if i % 10 == 9: continue
		var a := TAU * i / 40.0
		bol(Vector3(cos(a) * 12.0 - 2.0, 0.05, sin(a) * 11.0), Vector3(1.1, 0.34, 1.1), WATER, {"deel": 30, "vlak": true})

func _rimpels(_q: Vector3) -> Array:
	return [C["d"] if fposmod(_lang, 1.8) < 0.7 else C["b"], 0]

## Een omslagdoek in plaats van een strikje: een ring om haar hals, en twee punten op haar borst.
func _bouw_nek() -> void:
	var a: Vector3 = _schild * Vector3(5.6, 0.2, 0)
	var e: Vector3 = _kop * Vector3(-1.8, -2.4, 0)
	var m := Vector3(maxf(a.x + 3.0, e.x + 0.6), lerpf(a.y, e.y, 0.25), 0.0)
	buis([a, m, e], [3.0, 2.7, 2.5], C["b"], {"deel": 11, "verf": "_rimpels"})
	if p["lig"]: return
	var g := m * 2.0 - (a + e) * 0.5
	var s := a.lerp(g, 0.50).lerp(g.lerp(e, 0.50), 0.50)
	var as_ := (e - a).lerp(g - a, 0.3).normalized()
	var voor := Vector3(as_.y, -as_.x, 0) if as_.y > 0.3 else Vector3(0.9, 0.4, 0)
	var zij := Vector3(0, 0, 1)
	for i in 26:
		var h := TAU * i / 26.0
		bol(s + voor * cos(h) * 3.1 + zij * sin(h) * 3.3 + as_ * (0.5 * cos(h)), Vector3.ONE * 1.25, SJAAL_ if i % 4 else SJAAL_D, {"deel": 12})
	for kant: float in [-1.0, 1.0]:
		for i in 2: bol(s + voor * 3.3 + Vector3(0, -1.0 - i * 1.0, kant * (0.9 + i * 0.5)), Vector3(0.7, 1.0, 1.25 - i * 0.2), SJAAL_ if i < 1 else SJAAL_D, {"deel": 12})
	bol(s + voor * 3.9 + Vector3(0, -0.5, 0), Vector3(0.8, 0.9, 0.9), SJAAL_D, {"deel": 16})

func _bouw_kop() -> void:
	var mo := int(p["mond"]) if int(p["oog"]) != 4 else 4
	bol(Vector3(0, 0, 0), Vector3(4.7, 4.3, 4.9), C["b"], {"t": _kop, "deel": 13})
	if mo in [1, 3]:
		var laag := -4.5 if mo == 3 else -3.8
		bol(Vector3(3.5, -2.9, 0), Vector3(3.0, 1.5, 2.9), MOND, {"t": _kop, "deel": 14, "vlak": true})
		bol(Vector3(3.0, laag, 0), Vector3(3.0, 1.0, 2.8), C["l"], {"t": _kop, "deel": 13})
	bol(Vector3(3.5, -0.8 if mo in [1, 3] else -1.3, 0), Vector3(3.4, 1.9 if mo in [1, 3] else 2.4, 3.6), C["l"], {"t": _kop, "deel": 13, "verf": "_snuit"})
	# zilveren haar, met een knotje hoog op haar hoofd
	bol(Vector3(-1.9, 2.3, 0), Vector3(3.7, 3.1, 4.7), HAAR, {"t": _kop, "deel": 17})
	for kant: float in [-1.0, 1.0]: bol(Vector3(0.1, 3.9, 2.0 * kant), Vector3(1.9, 1.1, 2.1), HAAR, {"t": _kop, "deel": 17})
	bol(Vector3(-2.2, 6.2, 0), Vector3(2.3, 2.1, 2.4), HAAR, {"t": _kop, "deel": 18, "verf": "_knot"})

func _knot(q: Vector3) -> Array: return [HAAR_D if fposmod(atan2(q.z, q.x) * 1.6 + q.y * 0.9, 1.6) < 0.42 else HAAR, 0]

## Een plumeau in haar voorpoot: veren in drie kleuren.
func _plumeau() -> void:
	var heup: Vector3 = _schild * Vector3(5.4, -0.6, 5.0)
	var h := heup + Vector3(12.2, 5.4, 3.4)
	var zwaai := Vector3(1.0, 0.55, 0.5) if int(p["stoft"]) == 1 else Vector3(0.9, 1.1, -0.25)
	var r := zwaai.normalized()
	buis([h - r * 2.6, h, h + r * 3.0], [0.5, 0.5, 0.45], STEEL, {"deel": 19})
	var d := r.cross(Vector3(0.4, 0.2, 0.9)).normalized()
	var e := r.cross(d)
	for laag in 2:
		for i in 8:
			var a := TAU * (i + laag * 0.5) / 8.0
			var uit := d * cos(a) + e * sin(a)
			var v: Vector3 = h + r * (3.0 + laag * 1.6)
			buis([v, v + r * (1.8 + laag) + uit * 1.7, v + r * (2.8 + laag * 1.6) + uit * (3.1 - laag * 0.9)], [1.1, 1.0, 0.45], PLUIM[(i + laag) % 2], {"deel": 20})

# ------------------------------------------------------------------ in pixels: turende ogen, en de bril

const OGEN_A := {                       ## [dichtbij, ver]: 5 = tot spleetjes geknepen
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX.", "d...d"], [".XX.", "XXoX", "XXoX", "XXXX", ".XX.", "d..d"]],
	-1: [[".....", "ddddd", "XXXXX", "XXooX", ".XXX."], ["....", "dddd", "XXXX", "XXoX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["..ddd", "dddXX", "XXooX", "XXXXX", ".XXX."], ["dd..", "XXdd", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [[".XXX.", "XwwwX", "XwXwX", "XwXwX", "XwwwX", ".XXX."], [".XX.", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
	5: [[".....", "ddddd", "XXoXX", "ddddd", "....."], ["....", "dddd", "XoXX", "dddd", "...."]],
}
const BRILLEN := {0: ["B.BBB..BBB.", "BBwggBBwggB", ".BgggBBgggB", "..BBB..BBB."], 1: [".BBB..BBB.B", "BwggBBwggBB", "BgggBBgggB.", ".BBB..BBB.."]}
## Een open la: W hout, s schaduw, i binnenkant, k kaartjes, g knop.
const LA := {1: ["...kk.kkk..", "..kkkkkkkk.", ".ikkkkkkkki", "iiiiiiiiiii", "WWWWWWWWWWs", "WWkkkkkkWWs", "WWkkkkkkWWs", "WWWWggWWWWs", "sssssssssss"],
	2: ["......kkk..", "......kkk..", "..kk...k...", "...........", "...kk.kk...", "..kkkkkkkk.", ".ikkkkkkkki", "iiiiiiiiiii", "WWWWWWWWWWs", "WWkkkkkkWWs", "WWkkkkkkWWs", "WWWWggWWWWs", "sssssssssss"]}

## Op elk laatje dat naar je toe staat: een wit kaartje, en eronder een knopje.
func _laatjes(img: Image, rot: int) -> void:
	var h := _harten()
	for i in h.size():
		var hart: Vector3 = h[i]
		var w := _px(_schild * Vector3(hart.x * 8.9, hart.y * 8.6, hart.z * 8.2), rot).floor()
		var kijk := _heen((_schild.basis * hart).normalized(), rot).dot(Vector3.ONE.normalized())
		if kijk < 0.42: continue
		var b := 5 if kijk > 0.74 else 4 if kijk > 0.58 else 3
		for y in 2: for x in b: _op_hout(img, int(w.x) - b / 2 + x, int(w.y) - 2 + y, KAART)
		for x in 2: _op_hout(img, int(w.x) - 1 + x, int(w.y) + 2, KNOP)
	if p.has("la") and rot in [0, 3]:
		var m: Vector3 = h[6]
		var w := _px(_schild * Vector3(m.x * 8.9, m.y * 8.6, m.z * 8.2), rot).floor()
		var rijen: Array = LA[int(p["la"])]
		var K := {"W": C["s1"].lightened(0.14), "s": C["s3"], "i": LA_IN, "k": KAART, "g": KNOP}
		for y in rijen.size():
			for x in 11:
				var t: String = rijen[y][x if rot == 0 else 10 - x]
				if t != ".": _zet(img, int(w.x) - 5 + x - (1 if rot == 0 else -1), int(w.y) + 5 - rijen.size() + y, K[t], true)

## Alleen op het hout van haar schild: wat ervoor zit (haar kop, haar sjaal) blijft ervoor.
func _op_hout(img: Image, x: int, y: int, c: Color) -> void:
	if x < 1 or y < 1 or x >= B - 1 or y >= H - 1: return
	var k := img.get_pixel(x, y)
	if k.a > 0.0 and k.r > k.g * 1.30 and k.g > k.b * 1.08: img.set_pixel(x, y, c)

func _gezicht(img: Image, ogen_: Array, rot: int) -> void:
	_laatjes(img, rot)
	_bril_op_schild(img, rot)
	if not rot in [0, 3] or p.has("schild"): return
	var K := {"X": Color("#3E2F2C"), "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "p": Color("#E6A995")}
	var oog := int(p["oog"]) if OGEN_A.has(int(p["oog"])) else 0
	for kant in 2:
		var w := _px(ogen_[kant], rot).floor()
		var rijen: Array = OGEN_A[oog][1 - kant]
		var b: int = (rijen[0] as String).length()
		for y in rijen.size():
			for x in b:
				var t: String = rijen[y][x]
				if t != ".": _zet(img, int(w.x) - b / 2 + x, int(w.y) - rijen.size() / 2 + y, K[t])
	var wang := _px(_kop * Vector3(3.0, -1.6, 4.3), rot).floor()
	for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]: _zet(img, int(wang.x) + q.x, int(wang.y) + q.y, K["p"])
	if int(p["oog"]) == 4:
		var m := _px(_kop * Vector3(6.2, -1.4, 1.2), rot).floor()
		for q: Vector2i in [Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2)]: _zet(img, int(m.x) + q.x - 1, int(m.y) + q.y, MOND)

func _bril_op_schild(img: Image, rot: int) -> void:
	var w := _px(_bril_op, rot).floor()
	var rijen: Array = BRILLEN[1 if rot in [0, 1] else 0]
	var K := {"B": MONTUUR, "g": GLAS_, "w": Color.WHITE}
	for y in rijen.size():
		for x in (rijen[y] as String).length():
			if rijen[y][x] != ".": _zet(img, int(w.x) - 5 + x, int(w.y) - 3 + y, K[rijen[y][x]], true)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	uit["bril"] = []
	for rot in 4:
		var w := (_px(_bril_op, rot) - Vector2(V)).round()
		uit["bril"].append([int(w.x), int(w.y)])
	return uit
