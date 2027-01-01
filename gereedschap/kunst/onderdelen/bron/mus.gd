# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## De zes mussen op de luifel (Bron, het gerucht), recht van voren en elk met een eigen gezicht. (0, 0) = tussen de poten, op de rand.
##   1 Opoe: grijs, witte wenkbrauwen, een leesbrilletje. Zij begint.          4 Wablief: dove oren onder twee wollen oorwarmers.
##   2 Bolle: overdrijft; twee keer zo rond, ogen als schoteltjes.              5 Hapje: maakt er altijd eten van; een slab om en kruimels.
##   3 Jij: een hoedje van krantenpapier.                                       6 Toeter: klein, een kuif, een snavel die te groot is. Die roept het.
## En vijf voor de andere karakters van het spelletje (spelletjes/gerucht/roddel.gd):
##   7 Ikke: borst vooruit, een strik, een kuif als een golf; het gaat altijd over hem.      8 Ssst: een hoed diep over zijn ogen; maakt alles geheim.
##   9 Glimmer: een kroonkurk als kroon en een gouden ketting; bij haar glimt alles.         10 Bibber: een vingerhoed als helm; vindt alles gevaarlijk.      11 Meneer: een monocle en een boord; zegt het deftig.
## Houdingen staan in DOE. In een rij praat iedereen van links naar rechts: `luistert` buigt naar links, `fluistert` naar rechts, met een vleugel naast de snavel.

const WIT := Color("#FBF6EC")
const INK := Color("#4A4048")
const GRIJS := Color("#A39FAC")
const BRUIN := Color("#A9704C")
const DONKER := Color("#7C5443")
const BUIK := Color("#DCD3C8")
const SNAVEL := Color("#6C6470")
const GEEL := Color("#E9B060")
const POOT := Color("#D98E74")
const KEEL := Color("#B4545C")

const WIE := {
	1: {"lijf": Vector3(6.2, 6.5, 6.7), "kop": 5.5, "kruin": Color("#BDB9C4"), "zij": Color("#A99488"), "wang": Color("#F3EEE8"), "bef": Color("#8A828E"), "buik": Color("#DAD5D3"), "vleugel": Color("#9A8376"), "snavel": Color("#837A84"), "oog": "oud", "draai": 0.95},
	2: {"lijf": Vector3(8.0, 7.6, 8.5), "kop": 5.9, "kruin": GRIJS, "zij": BRUIN, "wang": WIT, "bef": INK, "buik": BUIK, "vleugel": Color("#B4764C"), "snavel": SNAVEL, "oog": "groot", "draai": 0.62},
	3: {"lijf": Vector3(6.4, 6.7, 6.9), "kop": 5.7, "kruin": Color("#C08A5E"), "zij": Color("#C98E5C"), "wang": WIT, "bef": Color("#6A5148"), "buik": Color("#EADFCF"), "vleugel": Color("#BE8152"), "snavel": Color("#7A6A66"), "oog": "open", "draai": 0.80},
	4: {"lijf": Vector3(6.5, 7.0, 6.9), "kop": 5.6, "kruin": Color("#9B7A66"), "zij": Color("#8A6552"), "wang": Color("#EDE3D6"), "bef": Color("#D9CDBE"), "buik": Color("#D8CBBB"), "vleugel": DONKER, "snavel": Color("#C99A62"), "oog": "vraag", "draai": 0.98},
	5: {"lijf": Vector3(7.4, 6.8, 7.7), "kop": 6.0, "kruin": Color("#B58255"), "zij": Color("#A2683F"), "wang": Color("#FBEFD9"), "bef": Color("#FBEFD9"), "buik": Color("#EBD9BE"), "vleugel": Color("#AE7344"), "snavel": GEEL, "oog": "open", "draai": 0.66},
	6: {"lijf": Vector3(5.2, 5.6, 5.5), "kop": 5.2, "kruin": Color("#7E7A8C"), "zij": Color("#94583C"), "wang": WIT, "bef": Color("#3F3843"), "buik": Color("#D5CCC6"), "vleugel": Color("#8E5A42"), "snavel": Color("#4F4854"), "oog": "fel", "draai": 0.82},
	7: {"lijf": Vector3(6.8, 7.3, 7.1), "kop": 5.6, "kruin": Color("#8E8A98"), "zij": Color("#B4673C"), "wang": WIT, "bef": Color("#3B343E"), "buik": Color("#E3D8CB"), "vleugel": Color("#B06A3E"), "snavel": Color("#5A525E"), "oog": "open", "draai": 0.80},
	8: {"lijf": Vector3(6.1, 6.7, 6.6), "kop": 5.5, "kruin": Color("#6E6470"), "zij": Color("#6B5148"), "wang": Color("#D9CFC8"), "bef": Color("#4A414C"), "buik": Color("#BFB4AC"), "vleugel": Color("#6A5046"), "snavel": Color("#6A606A"), "oog": "smal", "draai": 0.96},
	9: {"lijf": Vector3(6.3, 6.6, 6.8), "kop": 5.6, "kruin": Color("#D0A274"), "zij": Color("#C99565"), "wang": Color("#FFF6E6"), "bef": Color("#FFF6E6"), "buik": Color("#F2E4CB"), "vleugel": Color("#C48E5C"), "snavel": Color("#E2A65E"), "oog": "open", "draai": 0.66},
	10: {"lijf": Vector3(5.7, 6.1, 6.1), "kop": 5.5, "kruin": Color("#A9A3AE"), "zij": Color("#A28E82"), "wang": Color("#F6F1EA"), "bef": Color("#CFC6C2"), "buik": Color("#E0DAD6"), "vleugel": Color("#9C8678"), "snavel": Color("#A08E82"), "oog": "wijd", "draai": 0.86},
	11: {"lijf": Vector3(6.6, 7.0, 6.9), "kop": 5.6, "kruin": Color("#7B7688"), "zij": Color("#8C6A58"), "wang": Color("#F2ECE6"), "bef": Color("#F2ECE6"), "buik": Color("#CFC7C4"), "vleugel": Color("#7E6152"), "snavel": Color("#5E5662"), "oog": "open", "draai": 0.74},
}

## hel = het hele lijf opzij (+ = naar rechts), kop = [knik, draai (+ = naar links), scheef (+ = naar links)], bek 0 tot 3, v = vleugels [links, rechts] (0 dicht, 1 half, 2 hoog, 3 gespreid omhoog, 4 gespreid omlaag), y = hoe hoog, bol = opgezet, poot = een tenen omhoog
const STIL := {"hel": 0.0, "kop": [0.0, 0.0, 0.0], "bek": 0, "oog": "", "v": [0, 0], "y": 0.0, "bol": 1.0, "poot": 0.0, "rek": 0.0}
const DOE := {
	"knipper": {"oog": "dicht"},
	"kijkL": {"kop": [0.0, 0.62, 0.05]}, "kijkR": {"kop": [0.0, -0.62, -0.05]},
	"luistert": {"hel": -0.13, "kop": [0.04, 0.30, 0.34], "oog": "wijd"},
	"fluistertA": {"hel": 0.15, "kop": [0.0, -0.62, -0.16], "bek": 1, "v": [0, 2], "oog": "zij"},
	"fluistertB": {"hel": 0.13, "kop": [0.06, -0.62, -0.16], "bek": 0, "v": [0, 2], "oog": "zij"},
	"scheefA": {"kop": [0.0, -0.12, 0.42]}, "scheefB": {"kop": [0.0, 0.12, -0.42]},
	"praatA": {"bek": 1, "kop": [-0.06, 0.0, 0.0]}, "praatB": {"bek": 2, "kop": [-0.10, 0.0, 0.06]},
	"roeptA": {"bek": 3, "kop": [-0.20, 0.0, 0.0], "v": [1, 1], "rek": 1.2, "oog": "dicht"}, "roeptB": {"bek": 2, "kop": [-0.12, 0.0, 0.0], "v": [1, 1], "rek": 0.7, "oog": ""},
	"gaapt": {"bek": 3, "kop": [-0.22, 0.0, 0.16], "oog": "dicht", "rek": 0.6},
	"tiktA": {"poot": 1.0, "kop": [0.0, -0.20, 0.30]}, "tiktB": {"poot": 0.0, "kop": [0.02, -0.20, 0.34]},
	"schrik": {"bol": 1.12, "bek": 1, "oog": "wijd", "y": 1.6, "v": [1, 1], "kop": [-0.08, 0.0, 0.0]},
	"lachtA": {"oog": "blij", "bek": 2, "kop": [-0.10, 0.0, 0.10]}, "lachtB": {"oog": "blij", "bek": 1, "kop": [0.03, 0.0, -0.10], "y": 0.7},
	"vliegA": {"v": [3, 3], "y": 5.0, "kop": [0.0, 0.0, 0.0], "poot": 2.0}, "vliegB": {"v": [4, 4], "y": 6.6, "poot": 2.0},
	"slaapt": {"oog": "dicht", "kop": [0.20, 0.0, 0.14], "y": -1.4, "bol": 1.05, "rek": -1.6},
}
const NAMEN := ["rust", "knipper", "kijkL", "kijkR", "luistert", "fluistertA", "fluistertB", "scheefA", "scheefB", "praatA", "praatB", "roeptA", "roeptB", "gaapt", "tiktA", "tiktB", "schrik", "lachtA", "lachtB", "vliegA", "vliegB", "slaapt"]

const OOG := {
	"open": [".XXX.", "XXXoX", "XXXXX", "XoXXX", ".XXX."],
	"wijd": [".wwwww.", "wwXXXww", "wXXXoXw", "wXXXXXw", "wXXXXXw", "wwXXXww", ".wwwww."],
	"groot": ["..ggggg..", ".gwwwwwg.", "gwwwwwwwg", "gwwXXXwwg", "gwXXXoXwg", "gwXXXXXwg", "gwwXXXwwg", ".gwwwwwg.", "..ggggg.."],
	"dicht": [".....", ".....", "X...X", ".XXX.", "....."],
	"smal": [".....", "XXXXX", "XoXXX", ".XXX.", "....."],
	"blij": [".....", ".XXX.", "X...X", ".....", "....."],
}

var wie := 1
var W := {}

func _init(n := 1) -> void:
	wie = n
	W = WIE[n]

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func vorm() -> void:
	C = {"l": W["buik"]}
	var q: Dictionary = STIL.merged(DOE.get(doet, {}), true)
	var f: float = q["bol"]
	var L: Vector3 = W["lijf"] * f
	var y: float = q["y"]
	_T = Transform3D.IDENTITY
	_basis = Transform3D(Basis(Vector3.UP, -W["draai"]), Vector3.ZERO)
	_T = _basis
	_poten(q)
	# het lijf buigt om de rand heen waar hij op zit
	_basis = Transform3D(Basis(Vector3.UP, -W["draai"]) * Basis(Vector3.RIGHT, -q["hel"]), Vector3(0, y, 0))
	_T = _basis
	var m := Vector3(-0.4, L.y * 0.98 + 1.3, 0)
	_bol(m, L, W["buik"], "lijf")
	_kleur(m + Vector3(-L.x * 0.95, 1.5, 0), Vector3(L.x * 0.9, L.y * 1.1, L.z * 1.1), W["vleugel"], "lijf")
	_blad(m + Vector3(-L.x - 1.8, -1.6, 0), Vector3(-1, -0.42, 0), Vector3(0, 0, 1), Vector3(4.6, 2.0, 0.8), W["vleugel"].darkened(0.14), "staart")
	# de kop
	var r: float = W["kop"]
	var k := m + Vector3(1.1, L.y * 0.62 + r * 0.72 + q["rek"], 0)
	_staf(m + Vector3(0.2, L.y * 0.35, 0), k, minf(L.x, L.z) * 0.74, r * 0.84, W["buik"], "lijf", 1.0)
	var kop: Array = q["kop"]
	_deel(k, kop[0], 0.785 - W["draai"] + kop[1] * 1.0, kop[2])
	_bol(Vector3.ZERO, Vector3(r, r * 0.93, r * 1.02), W["wang"], "kop")
	_kleur(Vector3(-0.9, r * 0.84, 0), Vector3(r * 1.06, r * 0.58, r * 0.66), W["kruin"], "kop")
	for s: float in [-1.0, 1.0]: _kleur(Vector3(-0.4, r * 0.52, s * r * 0.86), Vector3(r * 0.95, r * 0.50, r * 0.52), W["zij"], "kop")
	_kleur(Vector3(-r * 0.9, 0, 0), Vector3(r * 0.72, r, r * 1.1), W["zij"], "kop")
	_bek(q["bek"], r)
	_kijk_uit(q, r)
	_eigen(q, r)
	_T = _basis
	# de bef, onder de snavel door tot op de borst
	if not wie in [4, 5, 9, 11]: _kleur(m + Vector3(L.x * 0.92, L.y * 0.74, 0), Vector3(2.9, 2.9, 2.7), W["bef"], "lijf")
	_vleugels(q, m, L)

func _poten(q: Dictionary) -> void:
	var op: float = q["poot"]
	for s: float in [-1.0, 1.0]:
		var y: float = q["y"]
		if op == 2.0:
			_staf(Vector3(0.6, y + 2.4, s * 1.9), Vector3(-1.0, y + 0.2, s * 2.1), 0.55, 0.5, POOT, "poot")
			_bol(Vector3(-1.3, y - 0.3, s * 2.1), Vector3(1.0, 0.7, 0.9), POOT, "poot")
			continue
		var t := op if s < 0.0 else 0.0
		_staf(Vector3(0.6, 2.8 + maxf(y, 0.0), s * 2.3), Vector3(1.9, 0.9, s * 2.4), 0.62, 0.55, POOT, "poot")
		for h: float in [-0.55, 0.0, 0.55]: _staf(Vector3(1.9, 0.75, s * 2.4), Vector3(1.9 + cos(h) * 2.5, 0.35 + t * 1.5, s * 2.4 + sin(h) * 2.5), 0.55, 0.42, POOT, "poot")

func _bek(open: int, r: float) -> void:
	var k: Color = W["snavel"]
	var g := (1.62 if open == 3 else 1.30) if wie == 6 else 1.0
	var a := Vector3(r * 0.80, -r * 0.10, 0)
	if open == 0:
		_staf(a, a + Vector3(3.1 * g, -0.75, 0), 1.75 * g, 0.55, k, "snavel")
		if wie == 5 and doet != "slaapt": _staf(a + Vector3(2.5, 0.35, -5.4), a + Vector3(2.5, -1.1, 3.4), 0.95, 0.95, Color("#F6CE62"), "friet")
		return
	var w: float = [0.0, 0.34, 0.62, 0.95][open]
	_staf(a + Vector3(0, 0.5, 0), a + Vector3(3.0 * g * cos(w * 0.5), 0.3 + 3.0 * g * sin(w * 0.55), 0), 1.6 * g, 0.5, k, "snavel")
	_staf(a + Vector3(-0.2, -0.9 - w * 0.6, 0), a + Vector3(2.5 * g * cos(w), -1.0 - 3.0 * g * sin(w), 0), 1.35 * g, 0.5, k.darkened(0.08), "snavel")
	_bol(a + Vector3(0.7, -0.4 - w * 0.9, 0), Vector3(1.0 + w * 0.6, 0.5 + w * 1.9, 1.25 * g), KEEL, "keel")

func _kijk_uit(q: Dictionary, r: float) -> void:
	var s: String = q["oog"]
	var e := Vector3(r * 0.62, r * 0.20, r * 0.60)
	var soort: String = s if s in ["dicht", "blij", "wijd"] else ("groot" if W["oog"] == "groot" else "open")
	if W["oog"] == "groot" and soort == "wijd": soort = "groot"
	if W["oog"] in ["smal", "wijd"] and soort == "open": soort = W["oog"]
	for z: float in [-1.0, 1.0]: _stip(Vector3(e.x, e.y, e.z * z), OOG[soort], {"g": Color("#8D7F88")}, Vector2i.ZERO, false)

func _vleugels(q: Dictionary, m: Vector3, L: Vector3) -> void:
	var v: Array = q["v"]
	var k: Color = W["vleugel"]
	for i in 2:
		var s := 1.0 if i == 0 else -1.0                # 0 = links in beeld
		var st: int = v[i]
		var g := "vleugel%d" % i
		var schouder := m + Vector3(-0.6, L.y * 0.30, s * L.z * 0.86)
		match st:
			0, 1:
				var uit := 0.0 if st == 0 else 0.5
				_bol(schouder + Vector3(-0.4, -L.y * 0.34, s * (0.5 + uit * 1.6)), Vector3(L.x * 0.74, L.y * 0.66, 1.7), k, g, 0.0, Vector3(s * (0.12 + uit * 0.5), 0, 0.1))
				_kleur(schouder + Vector3(-0.4, L.y * 0.10, s * 1.2), Vector3(L.x * 0.9, 0.62, 4.0), WIT, g)
				_kleur(schouder + Vector3(-0.4, -L.y * 0.95, s * 1.0), Vector3(L.x * 0.9, L.y * 0.42, 4.0), k.darkened(0.24), g)
			2:                                          # als een hand naast de snavel
				_blad(schouder + Vector3(2.6, 3.6, s * 0.4), Vector3(0.45, 1.0, s * 0.10), Vector3(0.9, -0.4, s * 0.5), Vector3(5.0, 2.7, 1.1), k, g)
				_kleur(schouder + Vector3(4.6, 8.0, s * 0.6), Vector3(3.4, 2.6, 3.4), k.darkened(0.24), g)
			3, 4:
				var hoog := st == 3
				var uit := Vector3(0.05, 0.85 if hoog else -0.42, s).normalized()
				_blad(schouder + uit * 5.6, uit, Vector3(1, 0.3, 0), Vector3(7.0, 3.7, 1.0), k, g)
				_kleur(schouder + uit * 11.5, Vector3(4.4, 4.4, 4.4), k.darkened(0.24), g)
				_kleur(schouder + uit * 4.6, Vector3(6.0, 0.8, 6.0), WIT, g)

## Wat alleen deze mus heeft.
func _eigen(q: Dictionary, r: float) -> void:
	match wie:
		1:
			for z: float in [-1.0, 1.0]: _stip(Vector3(r * 0.62, r * 0.20, r * 0.60 * z), [".ggggg.", "g.....g", "g.....g", "g.....g", "g.....g", "g.....g", ".ggggg."], {"g": Color("#C99A4A")})
			for z: float in [-1.0, 1.0]: _bol(Vector3(r * 0.60, r * 0.74, r * 0.58 * z), Vector3(0.9, 0.75, 2.2), Color("#FFFDF8"), "brauw", 0.0, Vector3(-0.30 * z, 0, 0))
		3:
			_wijs("hoed0", Vector3(r * 0.35, r * 0.66, 0))
			_wijs("hoed1", Vector3(r * 0.35, r * 1.66, 0))
		4:
			var wol := Color("#78B2BD")
			for z: float in [-1.0, 1.0]:
				for i in 6: _bol(Vector3(-0.2 + cos(i * TAU / 6) * 1.7, r * 0.02 + sin(i * TAU / 6) * 1.7, r * 1.10 * z), Vector3(1.55, 1.55, 1.5), wol, "warm%d" % int(z), 0.25)
				_bol(Vector3(-0.2, r * 0.02, r * 1.16 * z), Vector3(2.0, 2.0, 1.9), wol, "warm%d" % int(z), 0.25)
			for i in 8:
				var h0 := lerpf(-1.25, 1.25, i / 8.0)
				var h1 := lerpf(-1.25, 1.25, (i + 1) / 8.0)
				_staf(Vector3(-0.2, cos(h0) * r * 1.07, sin(h0) * r * 1.12), Vector3(-0.2, cos(h1) * r * 1.07, sin(h1) * r * 1.12), 0.62, 0.62, Color("#C98B5A"), "beugel", 0.2)
		5:
			_wijs("slab", Vector3(r * 0.5, -r * 1.02, 0))
			if q["bek"] > 0:
				for u: Array in [[3.6, -1.6], [-3.2, -2.6], [1.4, -4.4]]: _stip(Vector3(r * 0.95, -r * 0.2 + u[1] * 0.5, u[0]), ["X"], {"X": Color("#F0BE62")}, Vector2i.ZERO, true)
		6:
			for t: Array in [[-1.5, 1.55, -0.6], [0.0, 1.95, 1.4], [1.3, 1.42, 3.6]]: _staf(Vector3(-0.8, r * 0.80, t[0]), Vector3(-2.2, r * t[1], t[2]), 1.15, 0.25, W["kruin"].darkened(0.08), "kuif", 0.5)

		7:
			for z: float in [-1.7, 0.0, 1.7]:                                   # een golf: van achteren omhoog, en van voren omgekruld
				var l := [Vector3(-3.4, r * 0.80, z * 1.1), Vector3(-0.6, r * 1.28, z), Vector3(2.4, r * 1.46 - absf(z) * 0.2, z * 0.9 + 0.5), Vector3(4.4, r * 1.20, z * 0.8 + 1.1), Vector3(4.0, r * 0.94, z * 0.7 + 1.9)]
				for i in 4: _staf(l[i], l[i + 1], [1.3, 1.6, 1.5, 1.0][i], [1.6, 1.5, 1.0, 0.45][i], W["kruin"].darkened(0.06 if z == 0.0 else 0.16), "golf%d" % int(z), 0.5)
			for z: float in [-1.0, 1.0]: _stip(Vector3(r * 0.66, r * 0.60, r * 0.56 * z), ["XXXX."] if z < 0 else [".XXXX"], {"X": Color("#5A4642")})
			_wijs("strik", Vector3(r * 0.86, -r * 0.98, 0))
		8:
			var vilt := Color("#4A4560")
			_bus(Vector3(0.9, r * 0.66, 0), 0.5, r * 1.34, r * 1.30, vilt, "rand", 0.4)
			_bus(Vector3(-0.3, r * 1.12, 0), 1.9, r * 0.80, r * 0.66, vilt, "bol", 0.9)
			_bus(Vector3(-0.3, r * 0.84, 0), 0.6, r * 0.84, r * 0.82, Color("#8C4A58"), "lint", 0.2)
			_kleur(Vector3(-0.3, r * 1.48, 0), Vector3(r * 0.62, 0.5, 0.9), vilt.darkened(0.25), "bol")
		9:
			_bus(Vector3(-0.4, r * 1.10, 0), 1.25, r * 0.60, r * 0.72, Color("#E8B44D"), "kurk", 0.3)
			for i in 12: _bol(Vector3(-0.4 + cos(i * TAU / 12) * r * 0.66, r * 0.92, sin(i * TAU / 12) * r * 0.66), Vector3(0.75, 0.6, 0.75), Color("#F6CF6A") if i % 2 else Color("#CF9640"), "tand%d" % (i % 2))
			_kleur(Vector3(-0.4, r * 1.36, 0), Vector3(r * 0.44, 0.8, r * 0.44), Color("#D25F58"), "kurk")
			_wijs("ketting", Vector3(r * 0.5, -r * 1.02, 0))
		10:
			var tin := Color("#B9C4D2")
			_bus(Vector3(-0.5, r * 0.98, 0), 2.6, r * 0.90, r * 0.66, tin, "helm", 0.9)
			_bus(Vector3(-0.5, r * 0.60, 0), 0.55, r * 1.02, r * 0.98, tin.darkened(0.14), "helmrand", 0.3)
			for i in 9: for j in 2: _kleur(Vector3(-0.5 + cos(i * TAU / 9 + j * 0.35) * r * (0.84 - j * 0.07), r * (0.94 + j * 0.26), sin(i * TAU / 9 + j * 0.35) * r * (0.84 - j * 0.07)), Vector3(0.62, 0.55, 0.62), tin.darkened(0.22), "helm")
			for z: float in [-1.0, 1.0]: _stip(Vector3(r * 0.66, r * 0.34, r * 0.62 * z), [".XX", "X.."] if z > 0 else ["XX.", "..X"], {"X": Color("#7C6B66")}, Vector2i(0, -3))
		11:
			_stip(Vector3(r * 0.62, r * 0.20, -r * 0.60), [".ggggg.", "gw....g", "gw....g", "g.....g", "g.....g", "g.....g", ".ggggg.", "......g", "......g", ".....g."], {"g": Color("#C99A4A"), "w": Color("#FFFFFF")}, Vector2i(0, 1))
			for z: float in [-1.0, 1.0]: _stip(Vector3(r * 0.66, r * 0.62, r * 0.56 * z), ["XXXX"], {"X": Color("#5E5460")}, Vector2i(0, -1 if z < 0 else 0))
			_wijs("boord", Vector3(r * 0.80, -r * 0.96, 0))

const HOEDJE := {"rand": Color("#77707C"), "l": Color("#FBF5E6"), "m": Color("#E9E0D0"), "d": Color("#CFC6C4"), "k": Color("#8C8792"), "K": Color("#5E5968")}

## Het hoedje en de slab zijn plat papier en doek: die komen als tekening over de mus heen, gedraaid zoals de kop.
func plaat(h: String, rot: int) -> Art.Plaat:
	var pl := super(h, rot)
	if wie == 3: return _plak(pl, _punt["hoed0"], _punt["hoed1"], _hoedje)
	if wie == 5: return _plak(pl, _punt["slab"], _punt["slab"] + Vector3.UP, _slab)
	if wie == 7: return _plak(pl, _punt["strik"], _punt["strik"] + Vector3.UP, _strik)
	if wie == 9: return _plak(pl, _punt["ketting"], _punt["ketting"] + Vector3.UP, _ketting)
	if wie == 11: return _plak(pl, _punt["boord"], _punt["boord"] + Vector3.UP, _boord)
	return pl

func _plak(pl: Art.Plaat, van: Vector3, naar: Vector3, f: Callable) -> Art.Plaat:
	var a := Vector2(_naar(van, 0).x, _naar(van, 0).y)
	var c := Vector2(_naar(naar, 0).x, _naar(naar, 0).y)
	var hoek := (c - a).angle() + PI / 2.0
	var r := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height()).merge(Rect2i(Vector2i(a) - Vector2i(20, 20), Vector2i(40, 40)))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	var bron: Image = pl.img.duplicate()
	bron.convert(Image.FORMAT_RGBA8)
	img.blit_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), Vector2i(pl.dx, pl.dy) - r.position)
	var vol := {}
	for y in r.size.y: for x in r.size.x:
		var l := (Vector2(x, y) + Vector2(0.5, 0.5) + Vector2(r.position) - a).rotated(-hoek)
		var k: Variant = f.call(Vector2(l.x, -l.y))
		if k != null: vol[Vector2i(x, y)] = k
	for q: Vector2i in vol:
		for o: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var w := q + o
			if not vol.has(w) and w.x >= 0 and w.y >= 0 and w.x < r.size.x and w.y < r.size.y: img.set_pixelv(w, HOEDJE["rand"])
	for q: Vector2i in vol: img.set_pixelv(q, vol[q])
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), r.position.x + uit.position.x, r.position.y + uit.position.y)

static func _in(l: Vector2, p: Array) -> bool:
	var v := PackedVector2Array()
	for q: Array in p: v.append(Vector2(q[0], q[1]))
	return Geometry2D.is_point_in_polygon(l, v)

## Een hoedje van krant: een punt met een omgeslagen rand, met regels en een kop erop. l = pixels vanaf het midden onder, y omhoog.
static func _hoedje(l: Vector2) -> Variant:
	if _in(l, [[-13.6, -2.4], [13.6, -2.4], [11.0, 3.4], [-11.0, 3.4]]):
		if l.y > 2.2: return HOEDJE["d"]
		if absf(l.y - 0.6) < 0.9 and absf(l.x + 0.5) < 6.5 and fposmod(l.x + 9.0, 4.0) > 0.9: return HOEDJE["K"]
		return HOEDJE["l"] if l.x > -7.0 else HOEDJE["m"]
	if _in(l, [[-9.6, 3.2], [9.6, 3.2], [0.9, 13.4], [-0.9, 13.4]]):
		if absf(l.x + 0.4) < 0.55: return HOEDJE["d"]
		var in_rand := absf(l.x) < 7.6 - (l.y - 3.2) * 0.86
		if in_rand and fposmod(l.y - 4.4, 2.2) < 1.0 and l.y < 10.6 and absf(l.x + 0.4) > 1.4: return HOEDJE["k"] if l.x > 0.0 else HOEDJE["k"].lerp(HOEDJE["d"], 0.3)
		return HOEDJE["l"] if l.x > 0.0 else HOEDJE["d"]
	return null

## Een slab met rode ruitjes, in een punt.
static func _slab(l: Vector2) -> Variant:
	if not _in(l, [[-7.4, 0.6], [-3.4, -0.9], [3.4, -0.9], [7.4, 0.6], [6.6, -5.0], [0.9, -11.6], [-0.9, -11.6], [-6.6, -5.0]]): return null
	var a := fposmod(l.x + 0.5, 4.0) < 1.3
	var c := fposmod(l.y, 4.0) < 1.3
	if a and c: return Color("#C95F58")
	if a or c: return Color("#E9A79A") if l.x > -3.0 else Color("#D9978F")
	return Color("#FFFBF2") if l.x > -3.0 else Color("#E6DEDF")

## Een rode strik, groter dan goed voor hem is.
static func _strik(l: Vector2) -> Variant:
	var x := absf(l.x)
	if l.distance_to(Vector2(0, -1.0)) < 1.9: return Color("#E88A7C") if l.x > 0.0 else Color("#C9575A")
	if x < 7.6 and absf(l.y + 1.0) < 1.0 + x * 0.46: return Color("#D9605C") if l.x > 0.0 else Color("#B34A54")
	return null

## Een ketting van gouden kralen met een glimmer.
static func _ketting(l: Vector2) -> Variant:
	for i in 9:
		var a := PI * (i + 0.5) / 9.0
		var m := Vector2(cos(a) * 8.4, -sin(a) * 4.6 + 1.4)
		if l.distance_to(m) < (1.5 if i != 4 else 2.4): return Color("#FFF3BE") if l.distance_to(m + Vector2(0.5, 0.6)) < 0.8 else (Color("#F3BE48") if i % 2 == 0 else Color("#D69C3C"))
	return null

## Een wit boordje met een gestreepte stropdas.
static func _boord(l: Vector2) -> Variant:
	var x := absf(l.x)
	if x < 1.9 and l.y < 1.0 and l.y > -1.8: return Color("#3F5C86") if l.x < 0.4 else Color("#587AA8")
	var half := 1.3 + (-l.y - 1.8) * 0.17 if l.y > -10.4 else (-l.y - 13.4) * -0.95
	if l.y <= -1.8 and l.y > -13.4 and x < half: return Color("#E3B14E") if fposmod(l.y - l.x * 0.8 + 40.0, 4.0) < 1.2 else (Color("#3F5C86") if l.x < 0.2 else Color("#587AA8"))
	if x < 7.0 and l.y < 2.0 and l.y > 2.0 - (7.4 - x) * 0.95 and l.y > -3.2: return Color("#FFFDF6") if l.x > -3.0 else Color("#DFDAE0")
	return null
