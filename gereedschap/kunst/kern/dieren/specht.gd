# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## SPECHT, voor alle spellen: timmerman. Zwart met wit, een grote rode kuif, een leren schort met een duimstok in de zak, en een potlood achter zijn oor. Hij staat rechtop, en zet zijn stijve staart als derde been op de grond.
##   hamert (A en B)   hij slaat met zijn snavel een spijker in een plank (die heeft hij zelf bij zich): A hoog, B raak
##   roffel (A en B)   hetzelfde zonder plank, recht vooruit: zet hem voor een boom, een deur of een muur
##   meet (A en B)     een oog dicht, en zijn duimstok voor zich uit
##   kwispel (A en B)  hij schudt zijn veren op
## Met een blad papier (Klopt, hoofdstukje 2): specht@blad.gd. Hoe een vleugel opengaat en een snavel opendraait is naar ekster.gd. DIT IS OOK DE GRONDVORM van kraai.gd: wie ervan erft verandert BOUW, doe(), en tekent zijn eigen _romp, _kop, _staart, _kleed en veren.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const ZWART := Color("#3B3A4A")
const ZWART_L := Color("#565569")
const WIT_ := Color("#FBF6EA")
const BUIK := Color("#F0DDBE")
const ROOD := Color("#DF4438")
const ROOD_D := Color("#B5302F")
const SNAVEL := Color("#A9AAB8")
const SNAVEL_D := Color("#7C7D8E")
const POOT := Color("#7D7F92")
const LEER := Color("#B4713F")
const LEER_D := Color("#8C5330")
const LEER_L := Color("#CD8E58")
const GEEL := Color("#F4C548")
const GUM := Color("#F09AA0")
const HOUT := Color("#E3BC84")
const HOUT_D := Color("#BF9058")
const SPIJKER := Color("#9CA3B4")
const KEEL := Color("#9C3E4C")

## hoog: waar het midden van zijn lijf is, en zit: als hij zit; kop: waar zijn kop zit vanaf het midden van zijn lijf; schouder; heup [x, y, z] en voet [x, z]; draai en knik: hoe zijn kop altijd al staat.
var BOUW := {"hoog": 10.4, "zit": 6.0, "helling": 0.14, "kop": Vector3(1.5, 10.7, 0), "schouder": Vector3(0.2, 4.4, 4.2), "heup": Vector3(-0.2, -4.4, 2.1), "voet": Vector3(0.6, 0.6, 2.4), "draai": 0.14, "knik": -0.20, "scheef": 0.0}

## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; kop: [vooruit, omhoog, opzij] erbij; knik (+ = snavel omlaag), draai (+ = naar je toe) en scheef; bek: hoe ver zijn snavel open is; bol: hoe dik zijn
## veren staan; kuif: 1 gewoon, 0 plat, 2 recht overeind; dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; til: een dichte vleugel iets los; staart: [omhoog, hoe wijd];
## voetd en voetv: [vooruit, omhoog, tenen omhoog]; stand: op, zit of slaapt; ding: wat hij erbij heeft.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "bol": 0.0, "kuif": 1.0, "dicht": [], "ver": [], "til": 0.0,
	"staart": [0.0, 1.0], "voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "stand": "op", "ding": ""}
const DOE := {
	"kijk": {"kop": [-0.2, 0.8, 0.3], "draai": 0.26, "scheef": -0.22, "kuif": 1.3},
	"kwispelA": {"til": 1.2, "bol": 0.7, "kuif": 1.5, "rol": 0.03, "kop": [0.0, 0.3, 0.0]}, "kwispelB": {"til": 0.3, "bol": 0.2, "kuif": 0.8, "rol": -0.03, "scheef": 0.08},
	"praatA": {"bek": 2.4, "kop": [0.3, 0.6, 0.0], "knik": -0.12, "ver": [0.85, 0.05, 0.75], "kuif": 1.25}, "praatB": {"bek": 0.8, "knik": 0.04, "ver": [0.75, -0.45, 0.85]},
	"wijs": {"helt": 0.06, "kop": [0.0, 0.4, 0.0], "ver": [1.0, 0.24, 0.42]},
	"wuifA": {"ver": [0.20, 1.0, 0.95], "rol": 0.04, "scheef": 0.06, "kuif": 1.2}, "wuifB": {"ver": [0.70, 0.60, 1.0], "rol": 0.02},
	"blijA": {"dicht": [-0.15, -0.25, 1.0], "ver": [0.20, -0.15, 1.0], "bek": 0.8, "kop": [0.0, 0.5, 0.0], "kuif": 1.4, "scheef": 0.08}, "blijB": {"op": 1.6, "dicht": [-0.15, 0.25, 1.0], "ver": [0.20, 0.45, 1.0], "bek": 0.8, "kop": [0.0, 0.8, 0.0], "kuif": 1.6, "scheef": -0.08},
	"juichA": {"op": 4.4, "dicht": [-0.20, 1.0, 0.80], "ver": [0.20, 1.0, 0.85], "bek": 2.4, "knik": -0.26, "kop": [0.2, 0.9, 0.0], "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5], "kuif": 1.8, "staart": [0.2, 1.3]}, "juichB": {"dicht": [-0.10, 0.40, 1.0], "ver": [0.15, 0.55, 1.0], "bek": 1.3, "knik": -0.14, "kop": [0.0, 0.5, 0.0], "kuif": 1.4},
	"schrikA": {"op": 3.2, "helt": -0.14, "kop": [-0.6, 1.4, 0.0], "dicht": [-0.30, 0.80, 0.90], "ver": [0.25, 0.75, 1.0], "bek": 1.8, "draai": 0.08, "voetd": [1.4, 0.0, 0.5], "voetv": [0.3, 0.8, 0.5], "kuif": 2.2, "bol": 0.5}, "schrikB": {"helt": -0.10, "kop": [-0.5, 0.9, 0.0], "dicht": [-0.25, 0.05, 1.0], "ver": [0.25, 0.10, 1.0], "bek": 1.0, "draai": 0.08, "kuif": 2.0, "bol": 0.4},
	"sip": {"laag": 0.8, "helt": 0.14, "kop": [1.0, -2.2, 0.0], "knik": 0.40, "kuif": 0.15, "bol": -0.2},
	"zit": {"stand": "zit"},
	"hap1": {"helt": 0.66, "kop": [0.8, -2.4, 0.0], "knik": 0.44, "staart": [0.3, 1.0]}, "hap2": {"helt": 0.92, "laag": 0.6, "kop": [0.8, -4.2, 0.0], "knik": 0.66, "bek": 0.8, "staart": [0.4, 1.0]},
	"loopA": {"rol": 0.08, "helt": 0.06, "voetv": [3.0, 0.9, 0.35], "voetd": [-1.8, 0.0, -0.1], "kop": [0.8, -0.2, 0.0], "til": 0.4}, "loopM": {"op": 0.5, "voetd": [0.6, 1.5, -0.3], "kop": [-0.2, 0.3, 0.0]}, "loopB": {"rol": -0.08, "helt": 0.06, "voetd": [3.0, 0.9, 0.35], "voetv": [-1.8, 0.0, -0.1], "kop": [0.8, -0.2, 0.0], "til": 0.4},
	"slaaptA": {"stand": "slaapt", "bol": 0.6, "kop": [0.6, -3.4, 0.0], "knik": 0.46, "kuif": 0.3}, "slaaptB": {"stand": "slaapt", "bol": 1.1, "kop": [0.6, -2.9, 0.0], "knik": 0.42, "kuif": 0.3},
	"hamertA": {"ding": "plank", "helt": -0.06, "kop": [-0.6, 1.0, 0.0], "knik": -0.30, "draai": -0.10, "kuif": 1.7, "dicht": [0.45, -0.60, 0.9], "ver": [0.65, -0.55, 0.9]},
	"hamertB": {"ding": "plank_raak", "helt": 0.62, "laag": 0.4, "kop": [0.6, -3.4, 0.0], "knik": 1.20, "draai": -0.10, "kuif": 0.9, "dicht": [-0.35, 0.10, 1.0], "ver": [-0.10, 0.20, 1.0], "staart": [0.3, 1.0]},
	"roffelA": {"helt": -0.02, "kop": [-1.6, 0.8, 0.0], "knik": -0.06, "draai": -0.14, "kuif": 1.5, "til": 0.5}, "roffelB": {"helt": 0.26, "kop": [2.6, -0.8, 0.0], "knik": 0.20, "draai": -0.14, "kuif": 0.6, "til": 0.2, "ding": "raak"},
	"meetA": {"ding": "duimstok", "kop": [0.2, 0.0, 0.0], "knik": 0.10, "scheef": 0.16, "ver": [1.0, 0.16, 0.20], "dicht": [0.95, -0.20, 0.20]}, "meetB": {"ding": "duimstok", "kop": [0.4, -0.5, 0.0], "knik": 0.18, "scheef": 0.24, "ver": [1.0, 0.20, 0.34], "dicht": [0.95, -0.26, 0.26]},
}

var s := {}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ZWART, "d": ZWART_L, "e": SNAVEL, "l": WIT_},
		"loop": [1.2, 0.44, 1.8],
		"staat": "twee",
		"huid": WIT_,
		"plek": "dorpstuin",
		"eigen": {"hamertA": {"oog": 0}, "hamertB": {"oog": 3}, "roffelA": {"oog": 0}, "roffelB": {"oog": 3}, "meetA": {"oog": 5}, "meetB": {"oog": 5}, "kwispelA": {"oog": 1}, "kwispelB": {}},
		"ook": {"hamert": "hamertA", "roffel": "roffelA", "meet": "meetA"},
	}

func doe() -> Dictionary: return DOE

func _begin(naam: String) -> Dictionary:
	var d: Dictionary = doe().get(naam, {})
	var q: Dictionary = STIL.merged(d if not d.has("als") else (doe()[d["als"]] as Dictionary).merged(d, true), true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB"]: q.merge({"ver": q["dicht"], "dicht": q["ver"]}, true)      # het gebaar aan de kant die je ziet
	return q

func model() -> void:
	s = doet
	var st: String = s["stand"]
	var hoog: float = (float(BOUW["zit"]) if st != "op" else float(BOUW["hoog"]) - float(s["laag"])) + float(s["op"])
	var lijf := _stelsel(Vector3(-0.8, hoog, 0), float(s["helt"]) - float(BOUW["helling"]), 0.14 if not achter else 0.0, s["rol"])
	_staart(lijf)
	_poten(lijf, hoog)
	_romp(lijf)
	var kop: Vector3 = lijf * (BOUW["kop"] as Vector3) + Vector3(s["kop"][0], s["kop"][1], s["kop"][2])
	_nek(lijf, kop)
	var knik := float(s["knik"]) + float(BOUW["knik"]) + (0.16 if achter else 0.0)
	var t := _stelsel(kop, knik, (float(BOUW["draai"]) + float(s["draai"])) if not achter else (0.34 + float(s["draai"]) * 0.5), float(s["scheef"]) + float(BOUW["scheef"]))      # van achteren zie je zijn snavel van opzij
	_kop(t)
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["dicht"] if kant > 0.0 else s["ver"]
		if w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_kleed(lijf, kop)
	_dingen(lijf, t)
	_T = lijf
	_wijs("rug", Vector3(-3.6, 4.4, 0))
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(-10, 30, 0), Vector3(12, 0, 0)])

# ------------------------------------------------------------------------------ lijf en poten

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.3, -1.0, 0), Vector3(4.9 + b * 0.3, 5.5 + b * 0.3, 4.9 + b * 0.5), ZWART, "lijf")
	_bol(Vector3(0.6, 4.2, 0), Vector3(4.1 + b * 0.3, 4.7, 4.2 + b * 0.4), ZWART, "lijf", 2.6)
	_kleur(Vector3(4.2, 1.6, 0), Vector3(4.6, 8.0, 3.9), BUIK, "lijf")
	_kleur(Vector3(-3.0, -5.0, 0), Vector3(3.2, 2.6, 3.2), ROOD, "lijf")                            # rood onder zijn staart
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(-2.4, 4.6, kant * 2.9), Vector3(1.9, 3.0, 1.7), WIT_, "lijf")      # witte schouders

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(0.6, 6.0, 0), kop + Vector3(-0.3, -0.8, 0), 3.5, 3.3, BUIK if not achter else ZWART, "lijf", 1.6)

func pootkleur() -> Color: return POOT
func pootmaat() -> Vector2: return Vector2(0.56, 2.7)

func _poten(t: Transform3D, hoog: float) -> void:
	var h: Vector3 = BOUW["heup"]
	var v: Vector3 = BOUW["voet"]
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var heup := Vector3(h.x - 0.8, hoog + h.y, kant * h.z)
		var voet := Vector3(v.x + q[0], v.y + q[1] + float(s["op"]) * 0.8, kant * v.z)
		if s["stand"] != "op": voet = Vector3(4.6, v.y, kant * v.z)
		_bovenpoot(heup)
		_T = Transform3D.IDENTITY
		if s["stand"] == "op": _staf(heup, voet, pootmaat().x * 1.2, pootmaat().x, pootkleur(), g)
		_T = _stelsel(voet, -float(q[2]), -0.16 * kant)
		_voet(g)
	_T = Transform3D.IDENTITY

func _bovenpoot(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_bol(heup + Vector3(0, 0.6, 0), Vector3(2.0, 2.0, 1.9), ZWART, "lijf", 1.4)

func _voet(g: String) -> void:
	var l := pootmaat().y
	var d := pootmaat().x
	for i in [-1, 0, 1]: _staf(Vector3(0, 0.05, i * 0.3), Vector3(l - absf(i) * 0.5, -0.1, i * l * 0.56), d * 1.1, d * 0.85, pootkleur(), g, 0.3)
	_staf(Vector3(0, 0.05, 0), Vector3(-l * 0.56, -0.1, 0), d, d * 0.8, pootkleur(), g, 0.3)

## Kort en stijf: hij leunt erop.
func _staart(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var van := t * Vector3(-3.6, -3.4, 0)
	var naar := Vector3(van.x - 4.6, maxf(van.y - 6.2, 0.9) + float(s["op"]) * 0.2, 0) + Vector3(0, float(s["staart"][0]) * 14.0, 0)
	var langs := (naar - van).normalized()
	for i: int in [-2, 2, -1, 1, 0]:
		var w := (langs + Vector3(0, 0, i * 0.15 * float(s["staart"][1]))).normalized()
		var l: float = van.distance_to(naar) * [0.58, 0.52, 0.44][absi(i)]
		_blad(van + w * l, w, Vector3(0, 0, 1), Vector3(l, 1.25, 0.7), ZWART if absi(i) < 2 else WIT_, "staart%d" % i, 0.0)

# ------------------------------------------------------------------------------ zijn schort

func _kleed(t: Transform3D, kop: Vector3) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(0.7, -1.4, 0), Vector3(4.7 + b * 0.3, 5.0, 4.5 + b * 0.4), LEER, "schort")
	_bol(Vector3(1.5, 3.4, 0), Vector3(3.9 + b * 0.3, 3.6, 3.1), LEER, "schort", 1.6)
	_bus(Vector3(1.6, -4.9, 0), 2.1, 4.5, 4.4, LEER, "schort", 0.5)                                  # een rechte zoom
	_kleur(Vector3(2.6, -6.7, 0), Vector3(6.0, 0.55, 6.0), LEER_D, "schort")
	# de zak, met zijn duimstok erin
	_doos(Vector3(5.0, -2.6, 0.2), Vector3(0.9, 1.7, 2.6), LEER_L, "zak", 0.6, Vector3(0, 0, -0.10))
	if s["ding"] != "duimstok":
		_doos(Vector3(5.6, 0.5, 1.2), Vector3(0.5, 2.9, 0.95), GEEL, "stok", 0.15, Vector3(0, 0, 0.06))
		for i in 3: _kleur(Vector3(6.0, 2.6 - i * 1.3, 1.7), Vector3(1.0, 0.26, 0.55), ZWART_L, "stok")
	_staf(Vector3(5.2, -1.4, -1.3), Vector3(5.5, 1.1, -1.5), 0.42, 0.42, SPIJKER, "beitel")
	_staf(Vector3(5.5, 1.1, -1.5), Vector3(5.6, 2.2, -1.6), 0.62, 0.62, ROOD, "greep")
	# de band om zijn nek, en het strikje op zijn rug
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(3.6, 5.6, kant * 2.5), Vector3(1.0, 8.2, kant * 3.3), 0.55, 0.55, LEER_D, "band", 0.2)
		_staf(Vector3(1.0, 8.2, kant * 3.3), Vector3(-2.2, 8.0, kant * 1.6), 0.55, 0.55, LEER_D, "band", 0.2)
		_staf(Vector3(0.6, -0.4, kant * 5.0), Vector3(-3.6, -0.6, kant * 3.6), 0.50, 0.50, LEER_D, "band", 0.2)
		_staf(Vector3(-3.6, -0.6, kant * 3.6), Vector3(-5.3, -0.8, 0), 0.50, 0.50, LEER_D, "band", 0.2)
		_blad(Vector3(-5.9, -0.3, kant * 1.5), Vector3(-0.2, 0.5, kant), Vector3(0, 1, 0), Vector3(1.6, 0.95, 0.6), LEER_L, "strik", 0.3)
		_staf(Vector3(-5.7, -0.9, kant * 0.4), Vector3(-6.3, -3.6, kant * 1.5), 0.45, 0.40, LEER_L, "strik", 0.2)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.2, 1.0, 0), Vector3(4.9, 4.7, 4.9), WIT_, "kop")
	_bol(Vector3(1.9, 0.1, 0), Vector3(3.6, 3.2, 3.9), WIT_, "kop", 1.6)
	_kleur(Vector3(-0.8, 5.7, 0), Vector3(5.8, 2.7, 5.4), ROOD, "kop")
	_kleur(Vector3(-4.4, 0.4, 0), Vector3(3.0, 5.0, 4.2), ZWART, "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(0.2, -1.5, kant * 4.6), Vector3(5.8, 1.0, 3.0), ZWART, "kop", Vector3(0, 0, -0.26))      # zijn snor: een zwarte streep langs zijn wang
	_kuif()
	_bekdelen(t, SNAVEL, SNAVEL_D, Vector3(4.4, 0.2, 0), 6.9, 1.55, 0.50)
	_wijs("kop", Vector3(0, 0.9, 0))
	_wijs("oog_ver", Vector3(4.3, 2.1, -2.3))
	_wijs("oog", Vector3(3.3, 2.0, 3.4))
	_wijs("wang", Vector3(3.6, -0.5, 3.9))
	_wijs("wang_ver", Vector3(3.9, -0.6, -3.7))
	_potlood()
	_T = Transform3D.IDENTITY

## Vijf rode pieken naar achteren; `kuif` zegt hoe ver ze omhoog staan.
func _kuif() -> void:
	var k: float = s["kuif"]
	for i in 5:
		var h := (lerpf(-0.50, 0.58, k) if k < 1.0 else lerpf(0.58, 1.24, clampf((k - 1.0) / 1.2, 0.0, 1.0))) + (2 - i) * 0.20 - 0.06
		var w := Vector3(-cos(h), sin(h), [0.05, -0.16, 0.14, -0.10, 0.04][i])
		var v := Vector3(1.4 - i * 1.2, 5.0 - absf(i - 1.0) * 0.45, 0)
		var l: float = [5.4, 7.4, 8.2, 7.0, 5.0][i]
		_staf(v, v + w * l * 0.5, 2.0, 1.5, ROOD if i % 2 == 0 else ROOD_D, "kuif%d" % (i % 2), 0.6)
		_staf(v + w * l * 0.5, v + w * l + Vector3(-0.2, 0.3, 0), 1.5, 0.30, ROOD if i % 2 == 0 else ROOD_D, "kuif%d" % (i % 2), 0.4)

func _potlood() -> void:
	var a := Vector3(-4.4, 4.6, 4.6)
	var b := Vector3(2.4, 6.0, 4.0)
	var w := (b - a).normalized()
	_staf(a, b, 0.72, 0.72, GEEL, "potlood")
	_kleur(a, Vector3.ONE * 1.35, GUM, "potlood")
	_staf(b, b + w * 1.5, 0.66, 0.26, HOUT, "punt", 0.1)
	_kleur(b + w * 1.6, Vector3.ONE * 0.65, ZWART, "punt")

func _bek() -> float: return maxf(s["bek"], {1: 0.8, 3: 2.0}.get(int(p["mond"]), 0.0))

## Een rechte snavel: m = waar hij begint, l = hoe lang, ra en rb = hoe dik; hij draait open met _bek().
func _bekdelen(t: Transform3D, boven: Color, onder: Color, m: Vector3, l: float, ra: float, rb: float, haak := 0.0) -> void:
	var o := _bek()
	_T = t * _stelsel(m + Vector3(0, 0.5 + o * 0.10, 0), 0.05 - o * 0.10)
	_staf(Vector3(-0.8, 0.0, 0), Vector3(l * 0.42, 0.0, 0), ra, ra * 0.78, boven, "snavel", 0.4)
	_staf(Vector3(l * 0.42, 0.0, 0), Vector3(l + o * 0.3, -haak, 0), ra * 0.78, rb, boven, "snavel", 0.4)
	_wijs("bek", Vector3(l * 0.7, -0.6, 0))
	_T = t * _stelsel(m + Vector3(-0.2, -0.9 - o * 0.16, 0), 0.05 + o * 0.18)
	_staf(Vector3(-0.6, 0.0, 0), Vector3(l * 0.40, 0.0, 0), ra * 0.78, ra * 0.60, onder, "onder", 0.4)
	_staf(Vector3(l * 0.40, 0.0, 0), Vector3(l * 0.88 + o * 0.3, 0.0, 0), ra * 0.60, rb * 0.8, onder, "onder", 0.4)
	_T = t
	if o > 0.5: _bol(m + Vector3(0.6, -0.2 - o * 0.10, 0), Vector3(1.5 + o * 0.15, 0.4 + o * 0.42, ra * 0.72), KEEL, "keel")
	if o > 1.6: _bol(m + Vector3(1.6 + o * 0.15, -0.5 - o * 0.24, 0), Vector3(1.6, 0.5, ra * 0.45), TONG, "tong")

# ------------------------------------------------------------------------------ vleugels

## De kleuren van een vleugel: [[veer, punt], [veer, punt]] om en om, dan het dek, en de schouder.
func veren() -> Array: return [[[ZWART, WIT_], [ZWART, ZWART_L]], ZWART, WIT_]
## Hoe lang zijn arm is, hoe lang zijn slagpennen, hoe breed die zijn, en hoeveel het er zijn.
func spanwijdte() -> Array: return [5.6, 3.6, 1.30, 4]

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	var m: Vector3 = BOUW["schouder"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * (0.05 + til * 0.20)), Vector3(m.x - 1.0, m.y, kant * (m.z + 0.2 + til * 0.3 + float(s["bol"]) * 0.4)))
	_blad(Vector3(-1.5, -5.8, kant * 0.1), Vector3(-0.28, -1, 0), Vector3(1, 0, 0), Vector3(3.6, 1.7, 0.8), ZWART, g + "p")
	_blad(Vector3(0.0, -1.9, kant * 0.3), Vector3(-0.16, -1, 0), Vector3(1, 0, 0), Vector3(5.0, 3.0, 1.25), ZWART, g)
	_kleur(Vector3(0.6, 1.0, kant * 1.0), Vector3(2.0, 1.7, 2.0), WIT_, g)
	for q: Array in [[1.5, -2.2], [-0.8, -2.0], [0.9, -4.3], [-1.3, -4.1]]: _kleur(Vector3(q[0], q[1], kant * 1.2), Vector3(0.85, 0.62, 1.4), WIT_, g)
	_kleur(Vector3(-1.9, -7.2, kant * 0.8), Vector3(1.4, 0.6, 1.4), WIT_, g + "p")
	_T = Transform3D.IDENTITY

## Open: de arm langs `w`, en een waaier van slagpennen aan het eind: zo is het ook een hand.
func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	w = w.normalized()
	var kijk := t.basis.inverse() * (Vector3(-1, 1, 1) if achter else Vector3(1, 1, 1)).normalized()
	var naar := w.cross(kijk).normalized()                                                       # de kant waar de veren heen hangen: met de platte kant naar wie kijkt, en omlaag
	if naar.y > 0.0 or (absf(naar.y) < 0.25 and naar.x > 0.0): naar = -naar
	naar = (naar + kijk * 0.18).normalized()
	var sm: Vector3 = BOUW["schouder"]
	var m := Vector3(sm.x, sm.y, kant * (sm.z - 0.6))
	var q := spanwijdte()
	var arm: float = q[0]
	var lang: float = q[1]
	var n: int = q[3]
	for i in range(n - 1, -1, -1):
		var h: float = 0.02 + i * 1.36 / (n - 1)
		var v := w * cos(h) + naar * sin(h)
		var l: float = lang * (1.0 - absf(i - 1.2) * 0.07)
		var kl: Array = veren()[0][i % 2]
		var midden := m + w * (arm * 1.32 - i * arm * 1.0 / n) + v * l * 0.82
		_blad(midden, v, naar * cos(h) - w * sin(h), Vector3(l, q[2], 0.75), kl[0], g + "v%d" % i, 0.3)
		if kl[1] != kl[0]: _kleur(midden + v * l * 0.80, Vector3.ONE * l * 0.46, kl[1], g + "v%d" % i)
	_blad(m + w * arm * 0.74 + naar * 0.7, w, naar, Vector3(arm, 2.4, 1.25), veren()[1], g)
	_kleur(m + w * arm * 0.25, Vector3.ONE * arm * 0.46, veren()[2], g)
	if veren()[2] == WIT_: for i in 2: _kleur(m + w * arm * (0.85 + i * 0.42) + naar * 1.2, Vector3.ONE * 0.85, WIT_, g)
	_T = Transform3D.IDENTITY
	_wijs("hand%d" % kant, t * (m + w * (arm + lang * 1.5)))

# ------------------------------------------------------------------------------ wat hij erbij heeft

func _dingen(t: Transform3D, _kop_: Transform3D) -> void:
	match str(s["ding"]):
		"plank", "plank_raak":                     # een plank op twee klosjes, met een spijker erin
			var raak: bool = s["ding"] == "plank_raak"
			_T = Transform3D.IDENTITY
			for z: float in [-4.0, 4.0]: _doos(Vector3(10.2, 1.0, z), Vector3(1.9, 1.0, 1.1), HOUT_D, "klos%d" % z, 0.2)
			_doos(Vector3(10.2, 2.7, 0), Vector3(2.5, 0.85, 6.4), HOUT, "plank", 0.25)
			for q: Array in [[9.4, -3.4], [11.2, 3.2], [9.6, 4.4]]: _kleur(Vector3(q[0], 3.5, q[1]), Vector3(0.45, 0.6, 1.7), HOUT_D, "plank")
			var top := 4.9 if raak else 7.4
			_staf(Vector3(10.2, 3.2, 0), Vector3(10.2, top, 0), 0.45, 0.45, SPIJKER, "spijker")
			_bus(Vector3(10.2, top, 0), 0.36, 1.15, 1.15, SPIJKER.lightened(0.25), "spijkerkop", 0.2)
			if raak: _vonk(Vector3(10.4, top + 0.6, 0.4))
		"raak":
			_T = Transform3D.IDENTITY
			_wijs("raak", _kop_ * Vector3(13.4, 0.3, 0))
			_ruim.append(_kop_ * Vector3(17, 4, -4))
		"duimstok":                                # een duimstok recht vooruit, met streepjes
			_T = Transform3D(Basis(Vector3.BACK, -0.04) * Basis(Vector3.UP, 0.30), t * Vector3(9.4, 5.0, -0.6))
			_doos(Vector3(1.2, 0, 0), Vector3(5.6, 0.95, 0.4), GEEL, "duimstok", 0.15)
			for i in 6: _kleur(Vector3(-3.4 + i * 1.9, 0.8, 0), Vector3(0.28, 0.75, 1.2), ZWART_L, "duimstok")
			_T = Transform3D.IDENTITY

## Houtkrullen die opspringen.
func _vonk(m: Vector3) -> void:
	_T = Transform3D.IDENTITY
	for q: Array in [[-2.6, 2.2, 3.4, 0.62], [2.8, 2.8, 1.8, 0.70], [3.6, 0.9, -2.4, 0.55], [0.6, 4.4, 3.2, 0.5], [1.2, 1.2, 4.6, 0.6]]:
		var w := m + Vector3(q[0], q[1], q[2])
		_staf(w, w + Vector3(0.9, 0.7, -0.5), q[3], q[3] * 0.7, HOUT.lightened(0.15), "krul%d" % int(q[0] * 10))

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]; 5 = het ene oog dicht om te meten
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
	5: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["....", "....", "X...", ".XXX", "X...", "...."]],
}
func ogen_kaart() -> Dictionary: return OOG
func oog_kleuren() -> Dictionary: return {"X": Color("#2F2A33"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": WIT_, "d": Color("#D9CFC6"), "r": Color("#F2A79A"), "b": Color("#6B6470"), "s": Color("#F0A63C")}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_zelf(img, z, o, spiegel)
	if _punt.has("raak"): _erop(img, z, "raak", ["..s....", "..s..s.", "....s..", "sss....", "....s..", "..s..s.", "..s...."], oog_kleuren(), o, spiegel, Vector2i.ZERO, true)

func _ogen_zelf(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var K := oog_kleuren()
	if oog != 4:
		_erop(img, z, "wang", ["rr", "rr"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr"], K, o, spiegel)
	var kaart: Dictionary = ogen_kaart()
	for q: Array in [["oog_ver", 1], ["oog", 0]]:                                           # een oog aan de achterkant van zijn kop zie je niet
		if ((_punt[q[0]] as Vector3) - (_punt["kop"] as Vector3)).normalized().dot(Vector3.ONE.normalized()) <= 0.12: continue
		_rij(img, z, q[0], kaart[oog][q[1]], K, o, spiegel)
	if oog == 2:
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))

## {bek, rug}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
