# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## LAMA, voor alle spellen: een reiziger met wollige roomwitte vacht, banaanoren, een plukje op haar kop, kwastjes aan haar halster en een geweven kleed. Op haar rug staat een mandje met een raampje, en daar woont iemand.
## Wie, dat zie je nooit: alleen twee oren. Die oren doen met alles mee (`bew`): ze schieten omhoog van schrik, hangen over de rand als het nacht is, en wijzen naar wie er praat.
##   blaast (A en B)   A: ze haalt diep adem, haar wangen bol en haar oren plat; B: pfff, een wolkje lucht, en de oren in het mandje waaien mee
##   woont (A en B)    het mandje gaat open: er komen twee ogen boven de rand, ze kijken rond; en weg zijn ze. Lama doet of ze niets merkt
## Waar alles is staat in STIL en DOE, zoals bij de giraf (giraf.gd); van hem is ook de kromme lijn van haar hals (_weg).
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.
const Giraf := preload("res://kern/dieren/giraf.gd")

const WOL := Color("#FBF0DF")
const HOEF := Color("#6B5148")
const ROOD := Color("#D9576B")
const GEEL := Color("#F2C14E")
const BLAUW := Color("#4FA6B5")
const MAND := Color("#D9A766")
const MAND_D := Color("#B5834A")
const WIE := Color("#9A8FA8")                 ## de oren van wie er woont
const WIE_D := Color("#6F6580")
const DEKJE := Color("#FBE9BE")
const ADEM := Color("#E6F1F7")

## op: van de vloer; heup, borst, kop: erbij; n0 n1: de hendels van haar hals; knik draai scheef: van haar kop; oor: [omhoog, naar achteren, opzij]; p0 tot p3: haar hoeven; los, k2, k3: een poot die iets doet;
## staart: hoe hoog; bew: [hoe ver de oren uit het mandje steken, hoe scheef het ene, hoe scheef het andere, naar achteren, ogen].
const STIL := {"op": 0.0, "heup": [0.0, 0.0], "borst": [0.0, 0.0], "kop": [0.0, 0.0, 0.0], "n0": [2.2, 6.0, 0.0], "n1": [-1.8, -6.0, 0.0], "knik": 0.04, "draai": 0.0, "scheef": 0.06, "oor": [1.0, 0.0, 0.10],
	"p0": [-8.4, 0.0, -2.9], "p1": [-6.8, 0.0, 3.1], "p2": [4.6, 0.0, -2.3], "p3": [3.0, 0.0, 3.0], "los": [], "k2": [0, 0, 0], "k3": [0, 0, 0], "staart": 0.0, "stand": "op", "stijf": false, "bew": [1.0, 0.25, 0.45, 0.0, 0]}
const DOE := {
	"knipper": {"bew": [1.0, 0.25, 0.95, 0.0, 0]},
	"kijk": {"kop": [-0.8, 0.8, 1.0], "knik": -0.06, "draai": -0.44, "scheef": -0.10, "oor": [1.0, -0.25, 0.0], "bew": [1.15, 0.0, 0.10, -0.2, 0]},
	"praatA": {"kop": [0.5, 0.5, 0.0], "knik": -0.08, "oor": [1.0, -0.1, 0.05], "bew": [1.1, 0.10, 0.15, 0.25, 0]}, "praatB": {"kop": [0.2, -0.5, 0.0], "knik": 0.12, "bew": [1.0, 0.2, 0.30, 0.25, 0]},
	"blijA": {"kop": [0.2, 0.4, 1.0], "knik": -0.06, "scheef": 0.18, "oor": [1.0, 0.0, -0.05], "los": [2], "k2": [7.2, 9.0, -2.2], "p2": [5.8, 3.8, -2.2], "staart": 0.6, "bew": [1.2, 0.0, 0.1, 0.0, 0]}, "blijB": {"op": 1.6, "kop": [0.0, 0.6, -0.8], "knik": -0.08, "scheef": -0.08, "oor": [1.0, 0.1, 0.2], "los": [2], "k2": [7.2, 10.2, -2.2], "p2": [5.2, 5.6, -2.2], "staart": 1.0, "bew": [0.9, 0.5, 0.6, 0.0, 0]},
	"juichA": {"op": 5.6, "borst": [0.0, 1.2], "kop": [-0.6, 1.4, 0.0], "knik": -0.16, "scheef": 0.0, "oor": [1.0, 0.0, 0.0], "p0": [-10.8, 0.6, -3.1], "p1": [-9.6, 0.0, 3.6], "p2": [8.0, 1.4, -2.8], "p3": [6.8, 0.2, 3.6], "stijf": true, "staart": 1.4, "bew": [1.5, -0.1, 0.0, 0.0, 0]},
	"juichB": {"heup": [0.0, -1.6], "borst": [0.2, -1.6], "kop": [0.4, -1.4, 0.0], "knik": -0.04, "scheef": 0.10, "oor": [1.0, 0.2, 0.3], "p0": [-9.6, 0.0, -3.1], "p1": [-8.6, 0.0, 3.6], "p2": [6.2, 0.0, -2.8], "p3": [5.0, 0.0, 3.6], "staart": 0.8, "bew": [0.75, 0.7, 0.8, 0.0, 0]},
	"schrikA": {"op": 3.0, "borst": [-0.4, 1.2], "kop": [-2.6, 2.0, 0.0], "n0": [0.6, 7.0, 0.0], "n1": [0.2, -6.0, 0.0], "knik": -0.08, "scheef": -0.05, "oor": [1.0, 0.0, -0.05], "p0": [-10.2, 0.0, -4.2], "p1": [-8.8, 0.0, 4.6], "p2": [7.6, 0.6, -4.0], "p3": [6.4, 0.0, 4.6], "stijf": true, "staart": 1.6, "bew": [1.6, -0.1, -0.1, 0.0, 0]},
	"schrikB": {"borst": [-0.3, 0.6], "kop": [-1.8, 1.0, 0.0], "n0": [0.8, 7.0, 0.0], "knik": -0.02, "scheef": -0.05, "oor": [1.0, 0.5, 0.1], "p0": [-10.0, 0.0, -4.2], "p1": [-8.6, 0.0, 4.6], "p2": [7.4, 0.0, -4.0], "p3": [6.2, 0.0, 4.6], "stijf": true, "staart": 1.0, "bew": [0.35, 0.5, 0.6, 0.0, 0]},
	"sip": {"borst": [0.2, -0.6], "kop": [4.8, -12.0, 0.0], "n0": [3.4, 4.6, 0.0], "n1": [-4.6, 3.0, 0.0], "knik": 0.44, "scheef": 0.08, "oor": [0.25, 0.5, 1.0], "staart": -0.6, "bew": [0.8, 1.0, 1.1, 0.2, 0]},
	"wijs": {"kop": [-0.4, 0.5, 0.4], "knik": 0.0, "scheef": 0.10, "oor": [1.0, -0.25, 0.05], "los": [2], "k2": [9.4, 13.4, -3.2], "p2": [15.2, 14.6, -3.6], "bew": [1.1, 0.0, 0.2, 0.45, 0]},
	"wuifA": {"kop": [-0.6, 0.3, 0.8], "scheef": 0.16, "oor": [1.0, 0.0, 0.0], "los": [2], "k2": [8.6, 14.0, -5.0], "p2": [10.2, 20.4, -7.6], "bew": [1.2, -0.3, 0.3, 0.0, 0]}, "wuifB": {"kop": [-0.6, 0.3, 0.8], "scheef": 0.04, "oor": [1.0, 0.1, 0.15], "los": [2], "k2": [8.8, 13.6, -5.0], "p2": [13.4, 18.4, -7.8], "bew": [1.2, 0.5, -0.4, 0.0, 0]},
	"loopA": {"kop": [1.0, -0.4, 0.0], "p0": [-4.6, 0.0, -2.9], "p1": [-10.8, 1.3, 3.1], "p2": [0.4, 0.8, -2.5], "p3": [7.8, 0.4, 3.0], "staart": 0.3, "bew": [1.0, 0.5, 0.7, -0.3, 0]},
	"loopM": {"op": 0.5, "kop": [0.6, 0.4, 0.0], "p0": [-7.6, 0.0, -2.9], "p1": [-6.6, 2.4, 3.1], "p2": [4.8, 2.8, -2.5], "p3": [3.2, 0.0, 3.0], "staart": 0.5, "bew": [1.15, 0.1, 0.2, 0.0, 0]},
	"loopB": {"kop": [1.0, -0.4, 0.0], "p0": [-10.8, 1.3, -2.9], "p1": [-4.6, 0.0, 3.1], "p2": [7.8, 0.4, -2.5], "p3": [0.4, 0.8, 3.0], "staart": 0.3, "bew": [1.0, 0.3, 0.5, 0.3, 0]},
	"hap1": {"borst": [0.5, -2.4], "kop": [8.0, -24.6, 0.0], "n0": [5.4, 1.4, 0.0], "n1": [-3.0, 7.0, 0.0], "knik": 0.48, "scheef": 0.0, "oor": [0.7, 0.6, 0.4], "p2": [8.0, 0.0, -4.0], "p3": [2.4, 0.0, 3.6], "bew": [1.0, 0.3, 0.3, 0.6, 0]}, "hap2": {"borst": [0.6, -3.0], "kop": [7.8, -27.2, 0.0], "n0": [5.4, 0.8, 0.0], "n1": [-3.0, 7.0, 0.0], "knik": 0.60, "scheef": 0.05, "oor": [0.6, 0.7, 0.5], "p2": [8.0, 0.0, -4.0], "p3": [2.4, 0.0, 3.6], "bew": [1.15, 0.2, 0.2, 0.8, 0]},
	"zit": {"stand": "lig"}, "slaaptA": {"stand": "slaap", "oor": [0.5, 0.6, 0.8], "bew": [0.9, 1.5, 1.4, 0.0, 0]}, "slaaptB": {"stand": "slaap", "adem": 0.5, "oor": [0.5, 0.6, 0.8], "bew": [0.9, 1.55, 1.45, 0.0, 0]},
	"blaastA": {"borst": [-0.3, 0.3], "kop": [-2.2, 1.0, 0.0], "n0": [0.6, 7.0, 0.0], "n1": [-0.6, -6.0, 0.0], "knik": -0.18, "scheef": 0.0, "oor": [0.35, 1.0, 0.5], "bol": 1, "bew": [1.2, 0.0, 0.1, 0.35, 0]},
	"blaastB": {"borst": [0.5, -0.4], "kop": [3.4, -1.6, -0.6], "n0": [2.6, 6.0, 0.0], "n1": [-4.4, -3.6, 0.0], "knik": -0.06, "draai": -0.50, "scheef": 0.0, "oor": [0.25, 1.0, 0.5], "blaas": 1, "p2": [6.2, 0.0, -3.0], "p3": [4.2, 0.0, 3.4], "staart": 0.8, "bew": [1.1, 0.2, 0.3, -1.1, 0]},
	"woontA": {"kop": [0.0, 0.3, -0.4], "draai": -0.20, "knik": -0.06, "scheef": -0.06, "bew": [1.5, 0.15, 0.25, 0.0, 1]}, "woontB": {"kop": [-0.6, 0.6, 0.8], "draai": 0.30, "knik": -0.02, "scheef": 0.14, "oor": [1.0, 0.5, 0.2], "bew": [0.3, 0.3, 0.5, 0.0, 0]},
}

func _init(_pak := "") -> void:
	groot = 0.97
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#DDB08A"), "d": Color("#B98A68"), "e": Color("#F0B3A2"), "l": WOL, "t": HOEF},
		"loop": [1.5, 0.36, 2.2],
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"blaastA": {"oog": 3, "mond": 0}, "blaastB": {"oog": 1, "mond": 4}, "woontA": {"oog": 0}, "woontB": {"oog": 0}},
		"ook": {"blaast": "blaastA", "woont": "woontA"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het hele dier

const ACHTER := -1.0
const HEUP := Vector3(-5.6, 16.4, 0)
const BORST := Vector3(3.0, 16.8, 0)
const KOP := Vector3(7.8, 36.4, 0)
static func _v3(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])
func _v(s: Dictionary, k: String) -> Vector3: return Vector3(float(s[k][0]) + ACHTER, float(s[k][1]) + float(s["op"]), s[k][2])

func model() -> void:
	var s := doet
	if s["stand"] in ["lig", "slaap"]: return _ligt(s)
	var op := Vector3(ACHTER, s["op"], 0)
	var heup := HEUP + op + Vector3(s["heup"][0], s["heup"][1], 0)
	var borst := BORST + op + Vector3(s["borst"][0], s["borst"][1], 0)
	var kop := KOP + op + _v3(s["kop"])
	_romp(heup, borst, 0.0)
	for i in 4: _poot(i, heup, borst, s)
	_staart(heup, s["staart"])
	_kleed(heup, borst)
	_mand((heup + borst) * 0.5 + Vector3(-3.4, 5.4, 0.6), (borst - heup).normalized(), s["bew"])
	_boven(borst, kop, s)
	_T = Transform3D.IDENTITY
	_wijs("rug", (heup + borst) * 0.5 + Vector3(0, 12.0, 0))
	_ruim.assign([Vector3(-15, 38, 0), Vector3(15, 0, 0)])

func _boven(borst: Vector3, kop: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	if achter and s["stand"] == "op": kop += Vector3(-0.6, -0.3, 0)
	var t := _stelsel(kop, s["knik"], (0.54 if not achter else -0.30) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"])
	var weg := Giraf._weg(borst + Vector3(1.4, 2.4, 0), t * Vector3(-1.4, -2.4, 0), _v3(s["n0"]), _v3(s["n1"]), 7)
	for i in 7:
		var r := lerpf(4.1, 3.0, i / 7.0)
		_staf(weg[i], weg[i + 1], r, lerpf(4.1, 3.0, (i + 1) / 7.0), WOL, "lijf", 0.8)
	# vlokken wol langs haar hals
	var kant := Vector3(0, 0, 1)
	for i in 6:
		var as_ := (weg[i + 1] - weg[i]).normalized()
		kant = (kant - as_ * kant.dot(as_)).normalized()
		var voor := as_.cross(kant)
		var r := lerpf(4.1, 3.0, i / 7.0)
		for q: float in [0.5, 2.2, 3.8, 5.4]:
			var h := q + (0.8 if i % 2 == 1 else 0.0)
			_bol(weg[i] + as_ * 0.8 + (voor * cos(h) + kant * sin(h)) * (r - 0.5), Vector3.ONE * 1.55, WOL, "lijf", 0.35)
	_kop(t, s)
	_T = Transform3D.IDENTITY

func _romp(heup: Vector3, borst: Vector3, adem: float) -> void:
	_T = Transform3D.IDENTITY
	_staf(heup, borst, 5.0 + adem, 5.1 + adem, WOL, "lijf")
	var langs := (borst - heup).normalized()
	var op := Vector3(-langs.y, langs.x, 0)
	for i in 4:                                   # vlokken over haar hele lijf
		var m := heup.lerp(borst, -0.18 + i * 0.44)
		for k in 7:
			var h := TAU * (k + 0.5 * (i % 2)) / 7.0
			_bol(m + (op * cos(h) + Vector3(0, 0, 1) * sin(h)) * (4.3 + adem) + langs * 0.4, Vector3(2.5, 2.1, 2.1), WOL, "lijf", 0.35)
	_bol(heup - langs * 3.6, Vector3(3.0, 3.4, 3.6), WOL, "lijf", 0.6)
	_bol(borst + langs * 3.2 - op * 0.4, Vector3(2.8, 3.4, 3.4), WOL, "lijf", 0.6)

func _staart(heup: Vector3, hoog: float) -> void:
	_T = Transform3D.IDENTITY
	var van := heup + Vector3(-5.6, 2.6, 0)
	_bol(van + Vector3(-1.0, hoog, 0), Vector3(2.3, 2.1, 2.1), WOL, "staart")
	_bol(van + Vector3(-2.2, hoog * 2.0 - 1.6, 0), Vector3(1.8, 2.2, 1.9), WOL, "staart", 0.5)

## Wollig van boven, dun en lichtbruin van onderen, met een donker hoefje.
func _poot(i: int, heup: Vector3, borst: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var voor := i > 1
	var kant := -1.0 if i % 2 == 0 else 1.0
	var g := "poot%d" % i
	var k: Color = C["b"]
	var voet := _v(s, "p%d" % i)
	var van := (borst + Vector3(0.4, -2.4, kant * 2.7)) if voor else (heup + Vector3(-0.4, -2.2, kant * 2.8))
	if i in s["los"]:
		var kn := _v(s, "k%d" % i)
		_staf(van, kn, 2.9, 2.1, WOL, g)
		_staf(kn, voet, 1.45, 1.25, k, g, 0.2)
		_bol(kn, Vector3.ONE * 2.1, WOL, g, 0.3)
		return _hoef(voet, (voet - kn).normalized(), g)
	var knie := van.lerp(voet, 0.50) + (Vector3.ZERO if s["stijf"] else Vector3(0.5 if voor else -1.1, 0.2 if voor else 0.5, 0))
	_staf(van, knie, 3.0, 2.2, WOL, g)
	_bol(knie + Vector3(0, 0.2, 0), Vector3(2.35, 2.0, 2.3), WOL, g, 0.4)
	_staf(knie, voet + Vector3(-0.2, 2.0, 0), 1.45, 1.3, k, g)
	_hoef(voet + Vector3(0.1, 1.3, 0), Vector3(0.14, -1, 0).normalized(), g)

func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	_staf(m - r * 0.9, m + r * 0.5, 1.3, 1.55, HOEF, g)
	_bol(m + r * 0.7, Vector3(1.75, 0.85, 1.5) if absf(r.y) > 0.8 else Vector3(1.15, 1.5, 1.4), HOEF, g, 0.2)

## Zitten en slapen doet een lama met al haar poten onder zich. Het mandje staat dan lekker laag.
func _ligt(s: Dictionary) -> void:
	var slaap: bool = s["stand"] == "slaap"
	var adem: float = float(s.get("adem", 0.0)) * 0.6
	var heup := Vector3(HEUP.x + ACHTER, 6.2, 0)
	var borst := Vector3(BORST.x + ACHTER, 6.6, 0)
	_romp(heup, borst, adem)
	_T = Transform3D.IDENTITY
	for q: Array in [[heup + Vector3(0.4, -3.6, 4.6), heup + Vector3(5.6, -4.8, 6.4), "poot1"], [borst + Vector3(1.6, -4.0, -3.0), borst + Vector3(6.6, -5.0, -3.4), "poot2"], [borst + Vector3(1.0, -4.0, 3.6), borst + Vector3(5.6, -5.0, 4.6), "poot3"]]:
		_staf(q[0], q[1], 2.2, 1.35, C["b"], q[2])
		_bol(q[0], Vector3.ONE * 2.5, WOL, q[2], 0.4)
		_hoef((q[1] as Vector3) + Vector3(0.9, 0.0, 0), Vector3(1, 0, 0), q[2])
	_staart(heup, 0.0)
	_kleed(heup, borst)
	_mand((heup + borst) * 0.5 + Vector3(-3.4, 5.4 + adem, 0.6), Vector3(1, 0, 0), s["bew"])
	if not slaap: _boven(borst, Vector3(7.6 + ACHTER, 25.6, 0), s)
	else: _boven(borst, Vector3(11.0 + ACHTER, 6.2 + adem, 0.8), s.merged({"n0": [3.6, 6.4, 0.0], "n1": [-1.6, 6.4, 0.0], "knik": 0.22, "scheef": 0.08}, true))
	_T = Transform3D.IDENTITY
	_wijs("rug", (heup + borst) * 0.5 + Vector3(0, 12.0, 0))
	_ruim.assign([Vector3(-15, 30, 0), Vector3(15, 0, 0)])

# ------------------------------------------------------------------------------ het kleed en het mandje

## Een geweven kleed dat aan allebei de kanten naar beneden hangt, met strepen en kwastjes.
func _kleed(heup: Vector3, borst: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var m := (heup + borst) * 0.5 + Vector3(-2.0, 0, 0)
	_bus(m + Vector3(0, 5.5, 0), 0.5, 6.2, 5.4, ROOD, "kleed", 0.5)
	for kant: float in [-1.0, 1.0]:
		var g := "kleed%d" % kant
		_T = Transform3D(Basis(Vector3.RIGHT, kant * 0.10), m + Vector3(0, 0.8, kant * 6.2))
		_doos(Vector3(0, 0.4, 0), Vector3(4.5, 4.4, 0.75), ROOD, g, 0.6)
		for q: Array in [[3.4, 0.50, GEEL], [1.8, 0.80, BLAUW], [-1.9, 0.50, GEEL]]: _kleur(Vector3(0, q[0], 0), Vector3(20, q[1], 9), q[2], g)
		for i in 4: _kleur(Vector3(-3.3 + i * 2.2, 0.0, 0), Vector3(0.8, 0.75, 3), WOL, g)                 # ruitjes
		for i in 4: _staf(Vector3(-3.3 + i * 2.2, -3.8, 0), Vector3(-3.3 + i * 2.2, -5.6, 0), 0.62, 0.85, GEEL if i % 2 == 0 else BLAUW, g + "k")
	_T = Transform3D.IDENTITY

## Het mandje, met een raampje, en twee oren die eruit steken.
func _mand(m: Vector3, _langs: Vector3, bew: Array) -> void:
	_T = Transform3D.IDENTITY
	var b := m + Vector3(0, 3.3, 0)
	_bus(b, 3.1, 4.3, 5.1, MAND, "mand", 0.7)
	for y: float in [-2.0, -0.4, 1.2]: _kleur(b + Vector3(0, y, 0), Vector3(20, 0.36, 20), MAND_D, "mand")
	_bus(b + Vector3(0, 3.0, 0), 0.75, 5.5, 5.5, MAND_D.lerp(MAND, 0.35), "rand", 0.6)
	_bol(b + Vector3(0, 3.4, 0), Vector3(4.6, 1.3, 4.6), DEKJE, "dekje")
	for q: Array in [[1.8, 2.2], [-1.6, 3.0], [3.0, -1.4], [0.2, 0.0], [-3.0, -0.6]]: _kleur(b + Vector3(q[0], 4.4, q[1]), Vector3(0.8, 1.6, 0.8), ROOD, "dekje")
	var naar := (Vector3(1, 0, 1) if not achter else Vector3(-1, 0, 1)).normalized()
	_wijs("raam", b + naar * 5.1 + Vector3(0, -0.4, 0))
	# wie er woont
	var opzij := (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1)).normalized()
	var hoog: float = bew[0]
	var achteruit := Vector3(-float(bew[3]), 0, 0)
	var voet := b + Vector3(0, 3.0, 0)
	if int(bew[4]) > 0:                           # twee ogen boven de rand
		_bol(voet + Vector3(0, 1.5, 0) + naar * 0.4, Vector3(3.3, 2.7, 3.3), WIE, "wie")
		_wijs("kijk", voet + Vector3(0, 2.3, 0) + naar * 3.5)
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		var hang: float = bew[1 + i]
		var g := "bew%d" % i
		var a := voet + opzij * kant * 1.9 + Vector3(0, -1.0 if int(bew[4]) == 0 else 1.0, 0)
		var w := (Vector3.UP + opzij * kant * 0.22 + achteruit * 0.5).normalized()
		var mid := a + w * 4.6 * hoog
		var w2 := (Vector3.UP * cos(hang * 1.5) + opzij * kant * sin(hang * 1.5) + achteruit * 1.1).normalized()
		var top := mid + w2 * 4.4 * minf(hoog, 1.15)
		if hang > 1.2: top.y = maxf(top.y, voet.y - 3.4)
		_staf(a, mid, 1.45, 1.85, WIE, g)
		_staf(mid, top, 1.85, 1.25, WIE, g, 0.4)
		_kleur(top + w2 * 0.6, Vector3.ONE * 1.7, WIE_D, g)
		_kleur(mid + naar * 1.6, Vector3(1.1, 2.9, 1.1), C["e"], g)
		_kleur(mid.lerp(top, 0.45) + naar * 1.6, Vector3(1.0, 1.7, 1.0), C["e"], g)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var k: Color = C["b"]
	var open := 0.9 if int(p["mond"]) in [1, 3] else 0.0
	_bol(Vector3(0, 0.4, 0), Vector3(4.3, 4.3, 4.4), k, "kop")
	_staf(Vector3(1.6, -0.6, 0), Vector3(6.2, -2.4, 0), 3.4, 2.5, k, "kop", 1.6)
	_bol(Vector3(6.6, -2.8, 0), Vector3(2.5, 2.3, 2.9), C["l"].lerp(k, 0.25), "kop", 0.8)
	_bol(Vector3(5.2, -4.4 - open, 0), Vector3(2.6, 1.5, 2.3), C["l"].lerp(k, 0.25), "kop", 0.8)
	if s.has("bol"): for kant: float in [-1.0, 1.0]: _bol(Vector3(4.4, -2.8, kant * 3.2), Vector3(2.9, 2.8, 2.7), k, "kop", 0.6)
	# wollige wangen en een plukje op haar kop
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(-1.2, -1.6, kant * 3.4), Vector3(2.4, 2.8, 1.9), WOL, "wol")
	for q: Array in [[-2.6, 1.6, 0.0, 2.9], [-0.6, 4.4, 1.2, 2.2], [-0.6, 4.4, -1.2, 2.2], [1.4, 4.7, 0.2, 2.0], [-2.4, 4.2, 0.0, 2.3], [2.6, 3.9, 0.6, 1.3]]: _bol(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], WOL, "wol", 0.4)
	for kant: float in [-1.0, 1.0]: _oor(kant, s)
	# halster met kwastjes
	_kleur(Vector3(4.2, -2.0, 0), Vector3(0.75, 9, 9), ROOD, "kop", Vector3(0, 0, -0.30))
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(3.5, -3.1, kant * 3.5), Vector3.ONE * 1.1, GEEL, "kwast%d" % kant)
		_staf(Vector3(3.5, -3.8, kant * 3.6), Vector3(3.3, -6.2, kant * 3.8), 0.7, 0.95, ROOD if kant > 0.0 else BLAUW, "kwast%d" % kant)
	if s.has("blaas"):
		for q: Array in [[10.6, -3.4, 0.0, 0.9, 0], [13.2, -2.8, 0.3, 1.4, 1], [17.0, -2.0, -0.2, 2.1, 2], [18.2, -0.4, 0.8, 1.5, 2], [19.0, -2.8, 0.6, 1.4, 2]]: _bol(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], ADEM, "adem%d" % q[4], 0.5)
	_wijs("oog_ver", Vector3(3.5, 0.9, -2.9 if int(p["oog"]) != 4 else -2.6))
	_wijs("oog", Vector3(3.3, 0.9, 3.1))
	_wijs("neus", Vector3(8.8, -2.0, 0))
	_wijs("bek", Vector3(8.0, -3.9, 0))
	_wijs("wang", Vector3(2.8, -1.4, 4.0))
	_wijs("wang_ver", Vector3(3.5, -1.4, -3.7))

## Banaanoren: krom, met de punten naar elkaar toe.
func _oor(kant: float, s: Dictionary) -> void:
	var g := "oor%d" % kant
	var q: Array = s["oor"]
	var w := Vector3(-float(q[1]), q[0], kant * (0.22 + float(q[2]))).normalized()
	var w2 := Vector3(-float(q[1]) * 1.1, q[0], kant * (float(q[2]) * 0.8 - 0.30)).normalized()
	var voet := Vector3(-1.0, 3.6, kant * 2.9)
	var mid := voet + w * 3.6
	_staf(voet, mid, 1.35, 1.6, C["b"], g)
	_staf(mid, mid + w2 * 3.6, 1.6, 0.75, C["b"], g, 0.5)
	if achter: return
	var naar := (_T.basis.inverse() * Vector3(1, 0.5, 1)).normalized()
	_kleur(mid + naar * 1.5 + w2 * 0.3, Vector3(1.0, 2.6, 1.0), C["e"], g)

# ------------------------------------------------------------------------------ haar gezicht, in pixels

const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["lmmml", ".mtm."], 2: [".lll.", "l...l"], 3: [".mmm.", "mmmmm", "mtttm", ".mmm."], 4: [".mm.", "mmmm", ".mm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#40302B"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": huid, "d": huid.darkened(0.14), "r": Color("#F0A08C"), "N": Color("#8A5E50"), "l": Color("#A5705A"), "m": MOND, "t": TONG, "k": MAND_D.darkened(0.25), "y": Color("#FFE7A3"), "g": WIE_D.darkened(0.35)}
	_erop(img, z, "raam", ["kkkkk", "kykyk", "kkkkk", "kykyk", "kkkkk"], K, o, spiegel)
	if int(doet["bew"][4]) > 0: _rij(img, z, "kijk", ["XX...XX", "Xo...Xo", "XX...XX"], K, o, spiegel)
	if oog != 4:
		_erop(img, z, "wang", ["rrr", "rrr"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr", "rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", Giraf.OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", Giraf.OOG[oog][0], K, o, spiegel)
	if oog in [0, -1, 2, 3]:                      # lange wimpers
		var y: int = {0: -1, -1: 0, 2: 1, 3: 1}[oog]
		_erop(img, z, "oog", ["X.", ".X"], K, o, spiegel, Vector2i(-3, y - 2 if oog != 3 else y))
		_erop(img, z, "oog", ["X"], K, o, spiegel, Vector2i(-4, y if oog != 3 else y - 1))
		if oog != 3: _erop(img, z, "oog_ver", ["X"], K, o, spiegel, Vector2i(2, y - 2))
	_erop(img, z, "neus", ["NN.NN", ".N.N."], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [1, 3, 4] else 0))

## {bek, rug, raam}: per richting [x, y] in kunstpixels vanaf het voetpunt. `rug` is de bovenkant van het mandje.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "raam": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
