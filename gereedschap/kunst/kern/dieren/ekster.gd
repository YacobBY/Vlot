# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Haak, de ekster: het maatje van Klopt. Klein en scherp, zwart-wit met een blauwgroene glans, een staart die langer is dan hijzelf, en zijn kop altijd scheef. Hij gelooft nergens iets van:
## zijn ene ooglid hangt, het andere niet. Hij is van hier (hoe een vleugel opengaat is afgekeken van haan.gd uit Baab).
##   haakjes (A en B)   zijn vleugels als twee haakjes om zijn kop: ( ). Ook met _praatA, _praatB en _knipper, want zo zegt hij alles. Alleen van voren
##   loop (A, M, B)     hij hipt zijwaarts: zijn lijf kijkt ergens anders heen dan hij gaat
##   kwispel (A en B)   zijn staart wipt op en neer
##   schudt (A en B)    hij schudt van nee;  luistert (A en B)  een vleugel achter zijn oor, kop heel scheef. Met _knipper
##   klopt              het allerlaatste woord van Klopt: voor het eerst in zijn leven staat zijn kop recht, en zijn allebei zijn ogen open. Ook met _praatA, _praatB en _knipper. Het portret erbij: ekster@klopt
##   vlieg (A en B)     voor dier.vlieg_weg en vlieg_in
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): haakjes 600, luistert 800, schudt 160.
##
## DIT IS OOK DE GRONDVORM van raaf.gd, meeuw.gd en papegaai.gd: een vogel op twee poten, met vleugels als armen. Wie ervan erft verandert `BOUW` (waar alles zit), `doe()` (de houdingen) en tekent zijn eigen
## _romp, _staart, _kop en veren. Verander je hier iets aan de houdingen, bak die drie dan ook opnieuw.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is anderhalve kunstpixel.
const Zet := preload("res://kern/dieren/_zet.gd")

const INKT := Color("#33303F")
const ZWART := Color("#373D56")
const ZWART_D := Color("#2B3046")
const WIT_ := Color("#F8F7F3")
const WIT_D := Color("#D8DCE8")
const GLANS_G := Color("#2C7F86")
const GLANS_B := Color("#3A78B4")
const GLANS_P := Color("#5B5AA0")
const GLANS_Z := Color("#35606F")
const SNAVEL_ := Color("#9097AE")
const SNAVEL_D := Color("#686F88")
const POOT_ := Color("#666C84")
const KEEL := Color("#9C3E4C")
const TONG_ := Color("#EE93A0")

## hoog: waar het midden van het lijf is; helling: hoe ver zijn borst omhoog staat; kop: waar zijn kop zit vanaf het midden van zijn lijf; schouder, heup, voet: [x, y of 0, z]; zit: hoe hoog het lijf is als hij zit.
var BOUW := {"groot": 1.0, "hoog": 9.4, "zit": 4.6, "helling": 0.42, "kop": Vector3(4.4, 6.2, 0), "schouder": Vector3(2.2, 2.0, 3.7), "heup": Vector3(-0.2, -3.0, 1.8), "voet": Vector3(0.4, 0.55, 2.0), "draai": 0.26, "scheef": 0.28, "knik": -0.02}

func _init() -> void: groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ZWART, "d": ZWART_D, "e": SNAVEL_, "l": WIT_},
		"loop": [1.2, 0.20, 2.6], "staat": "twee", "huid": ZWART, "plek": "praatstraat",
		"eigen": _eigen().merged({"haakjesA": {}, "haakjesB": {"oog": 2}, "haakjes_praatA": {}, "haakjes_praatB": {}, "haakjes_knipper": {"oog": 3}, "schudtA": {"oog": 3}, "schudtB": {"oog": 3}, "luistertA": {}, "luistertB": {}, "luistert_knipper": {"oog": 3}, "klopt": {"oog": 7}, "klopt_knipper": {"oog": 3}, "klopt_praatA": {"oog": 7}, "klopt_praatB": {"oog": 7}}),
		"ook": {"haakjes": "haakjesA", "schudt": "schudtA", "luistert": "luistertA", "snuif": "hap1"},
		"alleen_voor": ["haakjesA", "haakjesB", "haakjes_praatA", "haakjes_praatB", "haakjes_knipper"],
	}

## Wat elke vogel van deze vier kan, naast de gewone houdingen.
func _eigen() -> Dictionary: return {"kwispelA": {}, "kwispelB": {}, "wijs_praatA": {}, "wijs_praatB": {}, "zit_knipper": {"oog": 3}, "zit_praatA": {}, "zit_praatB": {}, "vliegA": {}, "vliegB": {}}

func houding(naam: String) -> Dictionary: return super(naam).merged({"naam": naam}, true)

# ------------------------------------------------------------------------------ houdingen

## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; koers: het hele dier gedraaid; kop: [vooruit, omhoog, opzij] erbij; knik (+ = snavel omlaag), draai (+ = naar je toe) en scheef van de kop, erbij op wat
## hij altijd al heeft; bek: hoe ver zijn snavel open is; bol: hoe dik zijn veren staan; dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; til: een dichte vleugel iets los;
## staart: [omhoog, opzij, hoe wijd]; voetd en voetv: [vooruit, omhoog, tenen omhoog]; stand: op, zit, lucht, slaapt.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "koers": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "bol": 0.0, "dicht": [], "ver": [], "til": 0.0,
	"staart": [0.0, 0.0, 1.0], "voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "stand": "op"}
const DOE := {
	"kijk": {"kop": [0.4, 0.8, 0.4], "draai": 0.30, "scheef": -0.52, "knik": 0.06},
	"kwispelA": {"staart": [0.34, 0.0, 1.0], "helt": 0.05}, "kwispelB": {"staart": [-0.18, 0.0, 1.1], "helt": -0.03},
	"praatA": {"bek": 2.4, "kop": [0.3, 0.6, 0.0], "knik": -0.12, "ver": [0.85, 0.10, 0.75]}, "praatB": {"bek": 0.8, "knik": 0.04, "ver": [0.75, -0.40, 0.85]},
	"wijs": {"helt": 0.08, "kop": [0.0, 0.4, 0.0], "ver": [1.0, 0.30, 0.40], "staart": [0.14, 0.0, 1.0]},
	"wijs_praatA": {"als": "wijs", "bek": 2.4, "knik": -0.10, "kop": [0.2, 0.8, 0.0]}, "wijs_praatB": {"als": "wijs", "bek": 0.8},
	"wuifA": {"ver": [0.30, 0.95, 1.0], "rol": 0.04}, "wuifB": {"ver": [0.75, 0.45, 1.0], "rol": 0.02},
	"blijA": {"dicht": [-0.25, -0.20, 1.0], "ver": [0.10, -0.10, 1.0], "bek": 0.8, "staart": [0.20, 0.0, 1.2], "kop": [0.0, 0.5, 0.0]}, "blijB": {"op": 1.4, "dicht": [-0.25, 0.25, 1.0], "ver": [0.10, 0.45, 1.0], "bek": 0.8, "staart": [0.32, 0.0, 1.3], "kop": [0.0, 0.8, 0.0], "scheef": -0.16},
	"juichA": {"op": 4.2, "dicht": [-0.30, 1.0, 0.80], "ver": [0.12, 1.0, 0.85], "bek": 2.2, "knik": -0.26, "kop": [0.2, 0.9, 0.0], "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5], "staart": [0.10, 0.0, 1.4]}, "juichB": {"dicht": [-0.20, 0.35, 1.0], "ver": [0.05, 0.50, 1.0], "bek": 1.2, "knik": -0.14, "kop": [0.0, 0.5, 0.0], "staart": [0.26, 0.0, 1.2]},
	"schrikA": {"op": 3.2, "helt": -0.16, "kop": [-0.8, 1.6, 0.0], "dicht": [-0.45, 0.80, 0.85], "ver": [0.15, 0.75, 1.0], "bek": 1.8, "draai": 0.08, "scheef": -0.20, "voetd": [1.4, 0.0, 0.5], "voetv": [0.3, 0.8, 0.5], "staart": [0.66, 0.0, 1.5], "bol": 0.5}, "schrikB": {"helt": -0.12, "kop": [-0.8, 1.0, 0.0], "dicht": [-0.45, 0.10, 1.0], "ver": [0.15, 0.15, 1.0], "bek": 1.0, "draai": 0.08, "scheef": -0.20, "staart": [0.50, 0.0, 1.3], "bol": 0.4},
	"sip": {"laag": 0.6, "helt": 0.12, "kop": [0.9, -2.0, 0.0], "knik": 0.36, "staart": [-0.62, 0.0, 0.8]},
	"zit": {"stand": "zit", "staart": [-0.10, 0.0, 1.0]}, "zit_knipper": {"als": "zit"}, "zit_praatA": {"als": "zit", "bek": 2.4, "kop": [0.3, 0.6, 0.0], "knik": -0.12}, "zit_praatB": {"als": "zit", "bek": 0.8},
	"hap1": {"helt": 0.46, "kop": [1.8, -2.6, 0.0], "knik": 0.50, "staart": [0.22, 0.0, 1.0]}, "hap2": {"helt": 0.74, "kop": [2.4, -4.8, 0.0], "knik": 0.84, "bek": 0.8, "staart": [0.26, 0.0, 1.0]},
	"loopA": {"koers": -0.62, "laag": 1.6, "helt": 0.14, "rol": 0.08, "voetd": [0.4, 0.0, 0.0], "voetv": [-0.4, 0.0, 0.0], "staart": [0.16, 0.0, 0.9], "til": 0.5}, "loopM": {"koers": -0.62, "op": 3.0, "rol": -0.10, "voetd": [0.9, 0.3, -0.5], "voetv": [-0.5, 0.0, -0.5], "staart": [-0.10, 0.0, 1.0], "til": 1.7}, "loopB": {"koers": -0.62, "laag": 0.6, "helt": 0.04, "rol": -0.10, "voetd": [1.4, 0.0, 0.2], "voetv": [-1.0, 0.0, 0.0], "staart": [0.26, 0.0, 1.0], "til": 1.0},
	"slaaptA": {"stand": "slaapt", "bol": 0.7, "kop": [-0.6, -2.6, 0.0], "knik": 0.44, "staart": [-0.42, 0.0, 0.8]}, "slaaptB": {"stand": "slaapt", "bol": 1.2, "kop": [-0.6, -2.1, 0.0], "knik": 0.40, "staart": [-0.38, 0.0, 0.8]},
	"vliegA": {"stand": "lucht", "op": 6.0, "helt": 0.36, "kop": [0.8, -1.4, 0.0], "knik": -0.04, "dicht": [-0.18, 0.85, 1.0], "ver": [-0.10, 0.85, 1.0], "staart": [-0.40, 0.0, 1.0]}, "vliegB": {"stand": "lucht", "op": 7.6, "helt": 0.36, "kop": [0.8, -1.4, 0.0], "knik": -0.04, "dicht": [-0.10, -0.42, 1.0], "ver": [-0.06, -0.42, 1.0], "staart": [-0.34, 0.0, 1.0]},
	"luistertA": {"helt": 0.14, "kop": [1.0, -0.4, 0.8], "draai": 0.34, "scheef": -0.60, "ver": [0.50, 0.95, 0.70]}, "luistertB": {"helt": 0.16, "kop": [1.0, -0.8, 0.8], "draai": 0.34, "scheef": -0.66, "ver": [0.60, 0.88, 0.66]}, "luistert_knipper": {"als": "luistertA"},
	"klopt": {"kop": [0.0, 0.8, 0.0], "scheef": -0.28, "draai": 0.32, "knik": -0.04, "staart": [0.10, 0.0, 1.0]}, "klopt_knipper": {"als": "klopt"}, "klopt_praatA": {"als": "klopt", "bek": 2.0, "knik": -0.10}, "klopt_praatB": {"als": "klopt", "bek": 0.7},
	"schudtA": {"kop": [0.0, 0.3, 0.0], "draai": 0.40, "scheef": -0.10}, "schudtB": {"kop": [0.0, 0.3, 0.0], "draai": -0.60, "scheef": -0.10},
	"haakjesA": {"haak": 1.0, "draai": 0.30, "scheef": -0.06}, "haakjesB": {"haak": 1.16, "draai": 0.30, "scheef": -0.34}, "haakjes_knipper": {"als": "haakjesA"}, "haakjes_praatA": {"als": "haakjesA", "bek": 2.4, "knik": -0.10}, "haakjes_praatB": {"als": "haakjesA", "bek": 0.8},
}

## De houdingen van deze vogel; wie ervan erft: `return super().merged({...}, true)`.
func doe() -> Dictionary: return DOE

func stand(naam: String) -> Dictionary:
	var tabel := doe()
	var q: Dictionary = tabel.get(naam, {})
	if q.has("als"): return STIL.merged(tabel[q["als"]], true).merged(q, true)
	return STIL.merged(q, true)

var s := {}

func model() -> void:
	s = stand(str(p["naam"]))
	var st: String = s["stand"]
	var hoog: float = (float(BOUW["zit"]) if st in ["zit", "slaapt"] else float(BOUW["hoog"]) - float(s["laag"])) + float(s["op"])
	var lijf := _stelsel(Vector3(-0.8, hoog, 0), float(s["helt"]) - float(BOUW["helling"]), 0.0, s["rol"])
	_staart(lijf)
	_poten(lijf, hoog)
	_romp(lijf)
	var kop: Vector3 = lijf * (BOUW["kop"] as Vector3) + Vector3(s["kop"][0], s["kop"][1], s["kop"][2])
	_nek(lijf, kop)
	_kop(_stelsel(kop, float(s["knik"]) + float(BOUW["knik"]), float(s["draai"]) + float(BOUW["draai"]), float(s["scheef"]) + float(BOUW["scheef"])))
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["dicht"] if kant > 0.0 else s["ver"]
		if s.has("haak"): _vleugel_haak(lijf, kop, kant, s["haak"])
		elif w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_erbij_aan(lijf, kop)
	_T = lijf
	_wijs("rug", Vector3(-2.0, float((BOUW["romp"] as Vector3).y) if BOUW.has("romp") else 4.4, 0))
	_T = Transform3D.IDENTITY
	if float(s["koers"]) != 0.0: Zet.om(self, Transform3D(Basis(Vector3.UP, s["koers"]), Vector3.ZERO))

## Wat hij nog om of bij zich heeft (een tas, een camera).
func _erbij_aan(_lijf: Transform3D, _kop_: Vector3) -> void: pass

# ------------------------------------------------------------------------------ lijf, nek en poten

## Zwart van boven en van voren, wit van onderen.
func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.2, 0, 0), Vector3(5.6 + b * 0.2, 4.5 + b * 0.5, 4.3 + b * 0.6), WIT_, "lijf")
	_bol(Vector3(2.6, 1.4, 0), Vector3(3.9 + b * 0.3, 4.1 + b * 0.4, 4.0 + b * 0.5), WIT_, "lijf", 2.4)
	_kleur(Vector3(4.2, 3.4, 0), Vector3(4.6, 3.9, 6.0), ZWART, "lijf")
	_kleur(Vector3(-2.6, 3.9, 0), Vector3(6.0, 2.9, 4.2), ZWART, "lijf")
	_kleur(Vector3(-5.6, -0.6, 0), Vector3(2.4, 2.6, 4.0), ZWART, "lijf")

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(2.8, 2.8, 0), kop + Vector3(-0.4, 0.6, 0), 3.7, 3.5, ZWART, "lijf", 1.6)

func pootkleur() -> Color: return POOT_
## dik van een poot, en hoe lang zijn tenen zijn
func pootmaat() -> Vector2: return Vector2(0.42, 2.7)
func teenwijd() -> float: return 0.74

func _poten(t: Transform3D, hoog: float) -> void:
	var st: String = s["stand"]
	var h: Vector3 = BOUW["heup"]
	var v: Vector3 = BOUW["voet"]
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var heup := Vector3(h.x, hoog + h.y, kant * h.z)
		var voet := Vector3(v.x + q[0], v.y + q[1] + float(s["op"]) * 0.8, kant * v.z)
		var tenen: float = q[2]
		if st in ["zit", "slaapt"]: voet = Vector3(3.2, v.y, kant * v.z)
		if st == "lucht":
			heup = t * Vector3(-2.4, h.y, kant * h.z)
			voet = t * Vector3(-5.6, h.y - 2.0, kant * h.z * 0.9)
			tenen = -1.1
		_bovenpoot(t, heup, kant)
		_T = Transform3D.IDENTITY
		if not st in ["zit", "slaapt"]: _staf(heup, voet, pootmaat().x * 1.15, pootmaat().x, pootkleur(), g)
		_T = _stelsel(voet, -tenen, -0.14 * kant)
		_voet(g)
	_T = Transform3D.IDENTITY

func _bovenpoot(_t: Transform3D, heup: Vector3, _kant: float) -> void:
	_T = Transform3D.IDENTITY
	_bol(heup + Vector3(0, 0.7, 0), Vector3(1.9, 2.0, 1.6), WIT_, "lijf", 1.4)

## Drie tenen naar voren, een naar achteren. _T staat op de voet.
func _voet(g: String) -> void:
	var l := pootmaat().y
	var d := pootmaat().x
	for i in [-1, 0, 1]: _staf(Vector3(0, 0.05, i * 0.2), Vector3(l - absf(i) * 0.9, -0.1, i * l * teenwijd()), d * 0.96, d * 0.66, pootkleur(), g, 0.15)
	_staf(Vector3(0, 0.05, 0), Vector3(-l * 0.56, -0.1, 0), d * 0.9, d * 0.66, pootkleur(), g, 0.15)

# ------------------------------------------------------------------------------ staart

## Heel lang, in treden: de middelste veren zijn het langst. Van groen naar blauw naar paars.
func _staart(t: Transform3D) -> void:
	var w: Array = s["staart"]
	_T = t * Transform3D(Basis(Vector3.BACK, 0.0), Vector3(-4.6, 0.9, 0)) * _stelsel(Vector3.ZERO, float(w[0]) + 0.72, 0.0, 0.0)
	var wijd: float = w[2]
	for i: int in [-2, 2, -1, 1, 0]:
		var l: float = [11.2, 9.4, 7.0][absi(i)]
		var hoek: float = i * 0.075 * wijd + float(w[1])
		var langs := Vector3(-cos(hoek), 0.0, sin(hoek))
		var g := "staart%d" % i
		_blad(langs * (l + 0.5) + Vector3(0, -absf(i) * 0.28, 0), langs, Vector3(0, 0, 1), Vector3(l, 1.45, 0.62), GLANS_B if i % 2 == 0 else ZWART, g, 0.0)
		_kleur(langs * 2.6, Vector3(5.0, 3.0, 4.0), GLANS_G, g)
		_kleur(langs * (l * 2.0 + 0.4), Vector3(3.2, 3.0, 4.0), GLANS_P, g)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.3, 1.4, 0), Vector3(4.5, 4.0, 4.2), ZWART, "kop")
	_bol(Vector3(1.9, 0.6, 0), Vector3(3.5, 2.8, 3.4), ZWART, "kop", 1.6)
	_kleur(Vector3(-1.6, 4.9, 0.0), Vector3(3.2, 1.5, 1.9), GLANS_Z, "kop", Vector3(0, 0, 0.3))
	var o := _bek()
	_T = t * _stelsel(Vector3(4.8, 0.9 + o * 0.10, 0), 0.08 - o * 0.11)
	_staf(Vector3(-0.8, 0.1, 0), Vector3(2.4, 0.0, 0), 1.60, 1.10, SNAVEL_, "snavel", 0.4)
	_staf(Vector3(2.4, 0.0, 0), Vector3(6.0 + o * 0.4, -0.7, 0), 1.10, 0.40, SNAVEL_, "snavel", 0.4)
	_wijs("bek", Vector3(4.2, -0.8, 0))
	_T = t * _stelsel(Vector3(4.6, -0.1 - o * 0.14, 0), 0.08 + o * 0.19)
	_staf(Vector3(-0.6, 0.0, 0), Vector3(2.2, 0.0, 0), 1.2, 0.85, SNAVEL_D, "onder", 0.4)
	_staf(Vector3(2.2, 0.0, 0), Vector3(5.0 + o * 0.4, 0.0, 0), 0.85, 0.34, SNAVEL_D, "onder", 0.4)
	_T = t
	_keelgat(o, Vector3(5.2, 0.5, 0), 1.2)
	_wijs("kop", Vector3(0, 1.5, 0))
	_wijs("oog_ver", Vector3(3.7, 2.3, -2.3))
	_wijs("oog", Vector3(2.6, 2.3, 3.1))
	_T = Transform3D.IDENTITY

## Hoe ver zijn snavel open is.
func _bek() -> float: return maxf(s["bek"], {1: 0.8, 3: 2.0}.get(int(p["mond"]), 0.0))

func _keelgat(o: float, m: Vector3, breed: float) -> void:
	if o > 0.5: _bol(m - Vector3(0, o * 0.10, 0), Vector3(1.5 + o * 0.15, 0.4 + o * 0.42, breed), KEEL, "keel")
	if o > 1.6: _bol(m + Vector3(0.9 + o * 0.15, -0.3 - o * 0.24, 0), Vector3(1.5, 0.5, breed * 0.62), TONG_, "tong")

# ------------------------------------------------------------------------------ vleugels

## Dicht: een witte schouder, blauwe slagpennen, en zwarte punten tot over zijn staart.
func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	var m: Vector3 = BOUW["schouder"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.24), Vector3(m.x - 2.2, m.y - 1.0, kant * (m.z + til * 0.5 + float(s["bol"]) * 0.4)))
	_blad(Vector3(-5.6, -1.5, kant * 0.0), Vector3(-1, -0.20, -kant * 0.20), Vector3(0, 1, 0), Vector3(4.2, 1.35, 0.8), ZWART, g + "p")
	_blad(Vector3(-0.9, 0.2, kant * 0.5), Vector3(-1, -0.22, 0), Vector3(0, 1, kant * 0.12), Vector3(5.4, 3.0, 1.3), GLANS_B, g)
	_kleur(Vector3(1.6, 1.9, kant * 1.0), Vector3(4.0, 1.9, 2.4), WIT_, g, Vector3(0, 0, 0.16))
	_kleur(Vector3(4.2, 0.6, kant * 1.0), Vector3(1.6, 3.0, 2.4), ZWART, g)
	_kleur(Vector3(-4.4, -1.2, kant * 1.0), Vector3(2.4, 2.4, 2.4), GLANS_G, g)

## De kleuren van een open vleugel: [[veer, punt], [veer, punt]] om en om, dan het dek, en de schouder.
func veren() -> Array: return [[[WIT_, ZWART], [WIT_, ZWART]], GLANS_B, WIT_]
## Hoe lang zijn arm is, hoe lang zijn slagpennen, hoe breed die zijn, en hoeveel het er zijn.
func spanwijdte() -> Array: return [5.0, 3.5, 1.30, 5]

## Open: de arm langs `w`, en een waaier van slagpennen aan het eind.
func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if w.y > 0.7 else 0.10, 0.0)                               # de kant waar de veren heen hangen
	if w.x > 0.6 or w.y < -0.3: naar = Vector3(-0.5, -1, 0)
	if str(s["stand"]) == "lucht": naar = Vector3(-1, -0.1, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var sm: Vector3 = BOUW["schouder"]
	var m := Vector3(sm.x, sm.y, kant * (sm.z - 0.2))
	var q := spanwijdte()
	var arm: float = q[0] * (1.25 if str(s["stand"]) == "lucht" else 1.0)
	var lang: float = q[1] * (1.25 if str(s["stand"]) == "lucht" else 1.0)
	var n: int = q[3]
	for i in range(n - 1, -1, -1):
		var h: float = 0.02 + i * 1.44 / (n - 1)
		var v := w * cos(h) + naar * sin(h)
		var l: float = lang * (1.0 - absf(i - 1.2) * 0.06)
		var kl: Array = veren()[0][i % 2]
		var midden := m + w * (arm * 1.32 - i * arm * 1.0 / n) + v * l * 0.82
		_blad(midden, v, naar * cos(h) - w * sin(h), Vector3(l, q[2], 0.75), kl[0], g + "v%d" % i, 0.3)
		if kl[1] != kl[0]: _kleur(midden + v * l * 0.86, Vector3.ONE * l * 0.52, kl[1], g + "v%d" % i)
	_blad(m + w * arm * 0.74 + naar * 0.7, w, naar, Vector3(arm, 2.5, 1.25), veren()[1], g)
	_kleur(m + w * arm * 0.25, Vector3.ONE * arm * 0.52, veren()[2], g)
	_T = Transform3D.IDENTITY

## Als een haakje naast zijn kop: in het midden dik, aan de punten dun, en recht naar jou toe.
func _vleugel_haak(t: Transform3D, kop: Vector3, kant: float, wijd: float) -> void:
	_T = Transform3D.IDENTITY
	var r := Vector3(1, 0, -1).normalized() * -kant
	var g := "vleugel%d" % kant
	var hart := kop + Vector3(0.6, 1.0, 0.6) - r * 1.4
	var sm: Vector3 = BOUW["schouder"]
	var was := Vector3.ZERO
	var n := 14
	for i in n + 1:
		var h := lerpf(-0.98, 0.98, float(i) / n)
		var nu := hart + r * cos(h) * 10.0 * wijd + Vector3(0, sin(h) * 10.6, 0)
		if i > 0:
			var d0 := 0.55 + 1.15 * cos(lerpf(-0.98, 0.98, (i - 1.0) / n) * 1.5)
			var d1 := 0.55 + 1.15 * cos(h * 1.5)
			var kl: Color = ZWART if i <= 2 or i >= n - 1 else (GLANS_B if i <= 5 or i >= n - 4 else WIT_)
			_staf(was, nu, d0, d1, kl, g, 0.2)
		else: _staf(t * Vector3(sm.x, sm.y, kant * (sm.z - 0.4)), nu, 1.2, 0.8, ZWART, g + "arm", 0.3)
		was = nu

# ------------------------------------------------------------------------------ ogen, in pixels

## Zijn ogen zijn wit, anders zie je ze niet in zijn zwarte kop. Het ooglid dichtbij hangt, het verre staat open: daar trekt hij zijn wenkbrauw op.
const OOG := {                               ## [dichtbij, ver]
	0: [["LLLLLL", "LLLLLL", "wwXoXw", "wwXXXw", ".wwww."], [".www.", "wXoXw", "wXXXw", "wwwww", ".www."]],
	1: [["......", ".LLLL.", "LL..LL", "L....L", "......"], [".....", ".LLL.", "LL.LL", "L...L", "....."]],
	2: [["......", "LLLLLL", "LLLLLL", "wXXXww", ".wwww."], [".....", "LLLLL", "LLLLL", "wXXXw", ".www."]],
	3: [["......", "......", "LLLLLL", "LLLLLL", ".LLLL."], [".....", ".....", "LLLLL", "LLLLL", ".LLL."]],
	4: [["..www..", ".wwwww.", "wwwwwww", "wwwXXww", "wwwXXww", ".wwwww.", "..www.."], ["..ww..", ".wwww.", "wwXXww", "wwXXww", ".wwww.", "..ww.."]],
	7: [[".wwww.", "wwXoXw", "wwXXXw", "wwXXXw", ".wwww."], [".www.", "wXoXw", "wXXXw", "wXXXw", ".www."]],
	-1: [["LLLLLL", "wwwwww", "wwXXXw", "wwXXXw", ".wwww."], [".www.", "wwwww", "wXXXw", "wXXXw", ".www."]],
}

func ogen_kaart() -> Dictionary: return OOG
func oog_kleuren() -> Dictionary: return {"X": INKT, "w": Color("#FFFDF4"), "o": Color.WHITE, "L": Color("#7F92B6")}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_zelf(img, z, o, spiegel)

func _ogen_zelf(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var kaart := ogen_kaart()
	var oog: int = int(p["oog"]) if kaart.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]:                                           # een oog aan de achterkant van zijn kop zie je niet
		var w := Basis(Vector3.UP, 0.0) * ((_punt[q[0]] as Vector3) - (_punt["kop"] as Vector3))
		if w.normalized().dot(Vector3.ONE.normalized()) <= 0.16: continue
		var rijen: Array = kaart[oog][q[1]]
		if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
		_erop(img, z, q[0], rijen, oog_kleuren(), o, spiegel)
