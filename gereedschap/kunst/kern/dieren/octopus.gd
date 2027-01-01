# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## OCTOPUS doet acht dingen tegelijk, en is er nooit een kwijt. Paars-roze, met een grote bolle kop en lichte zuignapjes. Op vier armen staat hij, en in de andere vier heeft hij een kopje thee, een boek, een rol touw en een ganzenveer.
## Hij verkleurt met hoe hij zich voelt: roder als hij blij is, bijna wit van schrik, en blauwig als hij sip is (STEMMING).
##   jongleert (A en B)   zijn grapje: alles vliegt in een boog over zijn kop, en hij vangt alles weer op
##   schrijft (A en B)    hij schrijft in zijn boek, en neemt intussen een slok
##   geeft_kopje, geeft_boek, geeft_touw, geeft_pen   hij steekt je dat ding toe;  het ankerpunt met die naam zegt waar het is
##   zoekt (A en B)       en dan is hij er toch een kwijt: zijn veer. Hij kijkt links en rechts, met een lege arm
## Zonder dingen is hij octopus@leeg (octopus@leeg.gd).
## Alles wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel (recht opzij 2,1).

const WIT := Color("#FFFDF6")
const BLAUW := Color("#5E93C9")
const THEE := Color("#B9743F")
const KAFT := Color("#D9604F")
const KAFT_D := Color("#B24842")
const BLAD := Color("#FFF6DF")
const TOUW := Color("#DDB376")
const TOUW_D := Color("#B5854E")
const VEER := Color("#F4F8FB")
const VEER_D := Color("#9CC3DF")
const PUNT := Color("#5B4A55")

const STEMMING := {
	"schrik": {"b": Color("#E9DCEB"), "d": Color("#BBA3C4"), "e": Color("#D6C2DC"), "l": Color("#FFF4F6")},
	"sip": {"b": Color("#9C93CB"), "d": Color("#7468A8"), "e": Color("#857BB9"), "l": Color("#DAD3F0")},
	"blij": {"b": Color("#DB87BE"), "d": Color("#AE5C98"), "e": Color("#C870AC"), "l": Color("#FFD6E4")},
}

## Waar elke arm zijn ding heen houdt: [vooruit, omhoog, naar buiten]. kopje en boek zitten aan de kant die je ziet (links in beeld), touw en pen aan de andere.
const KOPJE := [5.0, 8.6, 12.0]
const BOEK := [0.6, 19.4, 11.6]
const ROL := [3.0, 10.6, 12.2]
const PEN := [0.4, 19.6, 11.2]
## op: van de vloer; laag: zijn kop zakt; helt: voorover; rol: opzij; draai: erbij; kop: [vooruit, omhoog, opzij] van zijn bolle kop vanaf rust; stap: 1 en 2 is een pas, 3 ertussenin;
## vlieg: waar de dingen zijn als hij ze losliet; schuin: hoe het kopje kantelt; penrichting: waar de punt van zijn veer heen wijst.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0, 0.0], "stap": 0, "kopje": KOPJE, "boek": BOEK, "touw": ROL, "pen": PEN, "vlieg": {}, "schuin": 0.0, "stemming": "", "wijd": 0.0, "pennaar": [0.3, -1.0, 0.72], "kwijt": ""}
const DOE := {
	"kijk": {"draai": -0.20, "rol": 0.07, "kop": [0.0, 0.5, -0.6], "pen": [1.0, 20.6, 10.4]},
	"praatA": {"laag": -0.5, "touw": [5.4, 11.4, 13.2], "kop": [0.0, 0.6, 0.0], "rol": 0.03},
	"praatB": {"touw": [5.4, 9.2, 13.6], "kop": [0.2, -0.3, 0.0]},
	"blijA": {"rol": 0.10, "stemming": "blij", "kopje": [4.6, 10.4, 12.4], "touw": [3.8, 9.6, 12.8], "boek": [0.6, 20.6, 11.0], "pen": [0.4, 20.4, 11.6], "kop": [0.0, 0.3, 0.8]},
	"blijB": {"rol": -0.10, "op": 0.8, "stemming": "blij", "kopje": [4.6, 10.0, 12.4], "touw": [3.8, 10.6, 12.8], "boek": [0.6, 20.0, 11.8], "pen": [0.4, 21.4, 11.0], "kop": [0.0, 0.6, -0.8]},
	"juichA": {"op": 4.4, "stemming": "blij", "kopje": [3.0, 15.0, 13.0], "touw": [3.0, 15.0, 13.4], "boek": [0.0, 24.4, 10.0], "pen": [0.0, 24.6, 9.6], "kop": [0.0, 1.0, 0.0], "wijd": 1.0},
	"juichB": {"laag": 0.8, "stemming": "blij", "kopje": [3.4, 12.0, 14.2], "touw": [3.4, 12.0, 14.4], "boek": [0.2, 21.4, 12.0], "pen": [0.2, 21.6, 11.6], "wijd": 0.8},
	"schrikA": {"op": 3.6, "helt": -0.06, "stemming": "schrik", "kopje": [2.8, 12.6, 12.6], "touw": [2.8, 12.6, 12.8], "boek": [-0.6, 21.8, 11.0], "pen": [-0.6, 22.0, 10.6], "kop": [-0.4, 2.0, 0.0], "wijd": 1.4, "schuin": 0.5},
	"schrikB": {"helt": -0.04, "laag": 0.6, "stemming": "schrik", "kopje": [4.6, 9.4, 9.8], "touw": [4.6, 9.0, 10.2], "boek": [0.4, 18.4, 10.6], "pen": [0.4, 18.6, 10.2], "kop": [-0.3, 0.6, 0.0]},
	"sip": {"laag": 2.6, "helt": 0.08, "stemming": "sip", "kopje": [6.4, 3.8, 11.0], "touw": [4.0, 9.6, 12.0], "boek": [2.4, 8.4, 14.0], "pen": [2.0, 10.6, 13.0], "kop": [1.0, -2.0, 0.0], "pennaar": [0.4, -1.0, 0.2]},
	"wijs": {"rol": -0.04, "draai": -0.06, "pen": [4.6, 12.4, 15.2], "touw": [3.4, 5.2, 11.6], "pennaar": [0.5, 0.05, 1.0], "kop": [0.2, 0.3, -0.4]},
	"wuifA": {"pen": [0.6, 21.8, 12.6], "pennaar": [0.1, -1.0, -0.5], "rol": 0.05},
	"wuifB": {"pen": [0.6, 22.4, 8.6], "pennaar": [0.1, -1.0, 0.9], "rol": 0.02},
	"zit": {"laag": 3.2, "wijd": 1.4, "kopje": [6.6, 6.2, 10.0], "touw": [4.0, 10.4, 12.4], "boek": [1.0, 15.4, 12.0], "pen": [0.6, 15.8, 11.6]},
	"loopA": {"stap": 1, "rol": -0.06, "helt": 0.06, "kop": [0.8, 0.0, 0.0], "kopje": [5.0, 9.2, 12.2], "touw": [2.2, 11.4, 12.0], "boek": [0.6, 20.0, 11.2]},
	"loopM": {"stap": 3, "laag": -0.8, "helt": 0.05, "kop": [0.4, 0.5, 0.0], "kopje": [5.0, 9.2, 12.0], "touw": [4.2, 8.2, 12.6]},
	"loopB": {"stap": 2, "rol": 0.06, "helt": 0.06, "kop": [0.8, 0.0, 0.0], "kopje": [5.0, 8.0, 11.8], "touw": [4.2, 10.0, 12.6], "pen": [0.4, 20.4, 10.8]},
	"hap1": {"kopje": [9.6, 4.6, 3.4], "schuin": 0.1, "kop": [0.2, 0.2, 0.3]},
	"hap2": {"kopje": [9.0, 6.4, 1.6], "schuin": 0.85, "kop": [-0.5, 1.2, 0.2], "helt": -0.05},
	"slaaptA": {"laag": 4.0, "wijd": 1.8, "kop": [0.6, -2.4, 2.0], "rol": 0.12, "kopje": [7.6, 5.0, 10.6], "touw": [3.6, 11.0, 13.2], "boek": [-1.0, 8.2, 14.6], "pen": [-0.6, 11.4, 12.0], "pennaar": [0.4, -1.0, 0.2]},
	"slaaptB": {"laag": 3.6, "wijd": 1.8, "kop": [0.6, -2.0, 2.0], "rol": 0.12, "kopje": [7.6, 5.0, 10.6], "touw": [3.6, 11.0, 13.2], "boek": [-1.0, 8.2, 14.6], "pen": [-0.6, 11.4, 12.0], "pennaar": [0.4, -1.0, 0.2]},
	"jongleertA": {"stemming": "blij", "kop": [0.0, 0.2, 0.0], "kopje": [3.4, 13.6, 13.2], "touw": [3.4, 9.6, 13.8], "boek": [0.4, 15.6, 12.4], "pen": [0.4, 19.0, 12.6],
		"vlieg": {"kopje": [1.4, 24.6, 13.4], "boek": [0.0, 32.0, 5.4], "pen": [0.0, 33.4, -4.6], "touw": [1.0, 26.6, -13.0]}},
	"jongleertB": {"stemming": "blij", "kop": [0.0, -0.2, 0.0], "rol": 0.04, "kopje": [3.4, 9.6, 13.8], "touw": [3.4, 13.6, 13.2], "boek": [0.4, 19.0, 12.6], "pen": [0.4, 15.6, 12.4],
		"vlieg": {"kopje": [0.4, 29.6, 10.0], "boek": [0.0, 34.0, 0.4], "pen": [0.0, 30.6, -9.4], "touw": [1.4, 19.6, -14.6]}},
	"geeft_kopje": {"kopje": [12.6, 8.0, 5.4], "kop": [0.5, 0.2, 0.5], "helt": 0.03}, "geeft_boek": {"boek": [12.4, 7.6, 6.4], "kop": [0.5, 0.2, 0.5], "helt": 0.03},
	"geeft_touw": {"touw": [10.4, 11.4, 8.0], "kop": [0.5, 0.2, -0.5], "helt": 0.03}, "geeft_pen": {"pen": [12.2, 7.4, 10.2], "kop": [0.5, 0.2, -0.5], "helt": 0.03},
	"zoektA": {"kwijt": "pen", "pen": [7.0, 18.0, 3.4], "draai": -0.24, "rol": 0.05, "kop": [0.2, 0.5, -0.9], "stemming": "sip"},
	"zoektB": {"kwijt": "pen", "pen": [5.4, 17.0, 11.0], "draai": 0.34, "rol": -0.05, "kop": [0.2, 0.2, 0.9], "stemming": "sip"},
	"schrijftA": {"boek": [7.4, 2.6, 5.0], "pen": [10.2, 5.8, -0.6], "pennaar": [0.1, -1.0, -0.75], "kop": [0.2, 0.4, 0.4], "touw": [2.6, 9.4, 13.4]},
	"schrijftB": {"boek": [7.4, 2.6, 5.0], "pen": [10.2, 5.0, -2.6], "pennaar": [0.1, -1.0, -0.65], "kop": [0.2, 0.1, 0.4], "touw": [2.6, 9.0, 13.4], "kopje": [5.0, 9.4, 12.0]},
}

func _init(_pak := "") -> void:
	groot = 0.95
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#CA84C6"), "d": Color("#9F5CA2"), "e": Color("#B46DB4"), "l": Color("#FDD6E6")},
		"loop": [1.0, 0.34, 1.2],                    # hij glijdt
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"geeft_kopje": {"mond": 1}, "geeft_boek": {"mond": 1}, "geeft_touw": {"mond": 1}, "geeft_pen": {"mond": 1}, "jongleertA": {"oog": 0, "mond": 1}, "jongleertB": {"oog": 0, "mond": 3}, "zoektA": {"oog": 0, "mond": 2}, "zoektB": {"oog": 0, "mond": 3}, "schrijftA": {"oog": -1}, "schrijftB": {"oog": -1}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	C = (geg["kleuren"] as Dictionary).merged(STEMMING.get(s["stemming"], {}), true)
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var draai: float = (0.58 + s["draai"]) if not achter else (-0.56 - s["draai"])
	var kant := 1.0 if not achter else -1.0                                                # van achteren houdt hij alles aan dezelfde kant van het beeld
	var t := _stelsel(Vector3(0, s["op"] - s["laag"], 0), s["helt"], draai, s["rol"] * kant)
	var vloer := Transform3D(Basis(Vector3.UP, -draai), Vector3.ZERO)
	_grondarmen(vloer, t, s)
	_T = t
	var k := Vector3(s["kop"][0], s["kop"][1], s["kop"][2] * kant)
	var b: Color = C["b"]
	_bol(Vector3(0.2, 6.6, 0), Vector3(5.4, 3.6, 5.8), b, "kop")
	_bol(Vector3(0.6, 11.0, 0) + k * 0.6, Vector3(5.9, 4.9, 6.6), b, "kop", 3.0)
	_bol(Vector3(-1.6, 18.0, 0) + k, Vector3(7.2, 7.6, 7.9), b, "kop", 4.0)
	for q: Array in [[1.2, 23.4, 3.0, 1.5], [3.4, 20.8, -3.6, 1.2], [0.4, 24.6, -1.4, 1.1], [-5.6, 22.0, 3.0, 1.7], [-7.0, 18.0, -2.6, 1.5], [-5.6, 23.4, -2.4, 1.2]]:
		_kleur(Vector3(q[0], q[1], q[2]) + k, Vector3.ONE * q[3], C["e"], "kop")
	_kleur(Vector3(3.0, 23.0, -1.0) + k, Vector3(1.0, 1.4, 1.8), C["l"], "kop")                     # hij glimt
	_wijs("oog", Vector3(5.7, 12.4, 3.5) + k * 0.6)
	_wijs("oog_ver", Vector3(5.7, 12.4, -3.5) + k * 0.6)
	_wijs("bek", Vector3(6.6, 9.4, 0) + k * 0.5)
	_wijs("wang", Vector3(5.0, 9.8, 5.2) + k * 0.5)
	_wijs("wang_ver", Vector3(5.0, 9.8, -5.2) + k * 0.5)
	_wijs("rug", Vector3(-2.0, 25.4, 0) + k)
	# de vier armen die iets vasthouden
	for q: Array in [["boek", 1.0, -1.4, 7.4], ["pen", -1.0, -1.4, 7.4], ["kopje", 1.0, 1.6, 6.4], ["touw", -1.0, 1.6, 6.4]]:
		var zij: float = q[1] * kant
		var eind := Vector3(s[q[0]][0], s[q[0]][1], float(s[q[0]][2]) * zij)
		var van := Vector3(q[2], q[3], zij * 4.0)
		var k1 := van + Vector3(0.6, -2.0, zij * 3.8)
		var k2 := k1.lerp(eind, 0.55) + Vector3(0.4, -0.6, zij * (2.0 if absf(eind.z) < 13.0 else 0.8))
		_T = t
		_slurf([van, k1, k2, eind], "arm_" + q[0], 2.2, 1.05, eind)
		if s["kwijt"] in [q[0], "alles"]: continue
		var los: Dictionary = s["vlieg"]
		var m := eind if not los.has(q[0]) else Vector3(los[q[0]][0], los[q[0]][1], float(los[q[0]][2]) * kant)
		_wijs(q[0], m)
		match q[0]:
			"kopje": _kopje(t, m + (Vector3(0.6, 1.6, 0) if not los.has("kopje") else Vector3.ZERO), float(s["schuin"]) if not los.has("kopje") else 0.5, zij)
			"boek": _boek(t, m + (Vector3(2.2, 2.0, zij * 1.0) if not los.has("boek") else Vector3.ZERO), zij, 0.16 if not los.has("boek") else 0.7)
			"touw": _touw(t, m + (Vector3(1.0, -3.6, zij * 0.8) if not los.has("touw") else Vector3.ZERO), zij)
			"pen": _pen(t, m + (Vector3(2.4, 0.8, zij * 0.5) if not los.has("pen") else Vector3.ZERO), Vector3(s["pennaar"][0], s["pennaar"][1], float(s["pennaar"][2]) * zij) if not los.has("pen") else Vector3(0, -0.6, zij))
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 46, 0), Vector3(-15, 0, 15), Vector3(15, 0, -15), Vector3(13, 0, 13)])

## De vier armen waar hij op staat: twee voor, twee achter. Ze krullen om aan het eind. Bij een pas schuiven ze om de beurt.
func _grondarmen(vloer: Transform3D, t: Transform3D, s: Dictionary) -> void:
	var stap: int = s["stap"]
	var w: float = s["wijd"]
	var op: float = s["op"]
	var i := 0
	for voor: float in [-1.0, 1.0]:
		for zij: float in [-1.0, 1.0]:
			var schuif := 0.0
			var til := 0.0
			if stap in [1, 2]:
				var mee := (i in [0, 3]) == (stap == 1)
				schuif = 2.5 if mee else -2.1
				til = 1.9 if mee else 0.0
			elif stap == 3: til = 0.9 if i in [1, 2] else 0.0
			var van := vloer.affine_inverse() * (t * Vector3(voor * 2.6, 5.4, zij * 3.2))
			var y := 1.25 + op * 0.62
			var q := Vector3(voor * (5.6 + w * 0.5) + schuif, y + 1.7 + til, zij * (6.0 + w))
			var r := Vector3(voor * (6.8 + w * 0.5) + schuif, y + til * 0.6, zij * (10.0 + w))
			var e := Vector3(voor * (4.8 + w * 0.5) + schuif, y + 0.1 + til * 0.5, zij * (12.6 + w))
			var c := Vector3(voor * (3.0 + w * 0.5) + schuif, y + 0.7, zij * (11.2 + w))
			_T = vloer
			_slurf([van, q, r, e, c], "grond%d" % i, 2.7, 0.85, null)
			i += 1

## Een arm: een vloeiende lijn door een paar punten, die dunner wordt, met zuignapjes aan de onderkant. Is er een `hand`, dan krult het topje daaromheen.
func _slurf(l: Array, g: String, ra: float, rb: float, hand: Variant) -> void:
	if hand != null:
		var h: Vector3 = hand
		var z := signf((l[1] as Vector3).z) if absf((l[1] as Vector3).z) > 0.1 else 1.0
		l = l + [h + Vector3(0.9, 1.3, z * -1.5)]
	var n := l.size() - 1
	const N := 11
	var vorig: Vector3 = l[0]
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		var r0 := lerpf(ra, rb, pow(float(i) / N, 0.8))
		var r1 := lerpf(ra, rb, pow((i + 1.0) / N, 0.8))
		_staf(vorig, w, r0, r1, C["b"], g, 0.4)
		if i >= 3 and i % 2 == 1:
			var mid := vorig.lerp(w, 0.5)
			_kleur(mid + Vector3(r0 * 0.75, -r0 * 0.50, 0), Vector3.ONE * (r0 * 0.52), C["l"], g)
		vorig = w

# ------------------------------------------------------------------------------ wat hij vasthoudt

func _kopje(t: Transform3D, m: Vector3, schuin: float, zij: float) -> void:
	_T = t * Transform3D(Basis(Vector3.BACK, schuin) * Basis(Vector3.RIGHT, -schuin * 0.5 * zij), m)
	_bus(Vector3(0, 0, 0), 1.9, 1.7, 2.5, WIT, "kopje", 0.5)
	_kleur(Vector3(0, 0.3, 0), Vector3(9, 0.62, 9), BLAUW, "kopje")
	_kleur(Vector3(0, 2.1, 0), Vector3(1.9, 0.7, 1.9), THEE, "kopje")
	_staf(Vector3(0, 0.9, zij * 2.4), Vector3(0, 0.5, zij * 3.7), 0.55, 0.55, WIT, "oor")
	_staf(Vector3(0, 0.5, zij * 3.7), Vector3(0, -0.7, zij * 2.2), 0.55, 0.55, WIT, "oor")
	_wijs("damp", Vector3(0, 4.6, 0))

## Een open boek, met twee bladzijden die naar ons toe staan.
func _boek(t: Transform3D, m: Vector3, zij: float, schuin: float) -> void:
	for kant: float in [-1.0, 1.0]:
		_T = t * Transform3D(Basis(Vector3.RIGHT, schuin * zij) * Basis(Vector3.UP, kant * 0.34), m + Vector3(0.0, 0, kant * 1.9))
		_doos(Vector3(-0.4, 0, kant * 0.2), Vector3(0.45, 3.2, 2.35), KAFT, "kaft", 0.3)
		_doos(Vector3(0.35, 0.1, kant * 0.1), Vector3(0.45, 2.7, 2.0), BLAD, "blad", 0.3)
		for i in 3: _kleur(Vector3(1.0, 1.4 - i * 1.25, kant * 0.1), Vector3(0.8, 0.30, 1.25), Color("#C9B79A"), "blad")

## Touw dat in twee losse lussen over zijn arm hangt, gedraaid in twee kleuren, met een eindje en een knoop.
func _touw(t: Transform3D, m: Vector3, zij: float) -> void:
	_T = t * Transform3D(Basis(Vector3.RIGHT, zij * 0.14), m)
	const N := 22
	for lus in 2:
		var q: Array = [[5.3, 3.9, 0.0, 0.0], [4.7, 2.7, 1.0, 0.5]][lus]
		for i in N:
			var a := TAU * i / N
			var b := TAU * (i + 1) / N
			_staf(Vector3(q[2], cos(a) * q[0] + q[3], sin(a) * q[1]), Vector3(q[2], cos(b) * q[0] + q[3], sin(b) * q[1]), 0.70, 0.70, TOUW if i % 2 == 0 else TOUW_D, "touw%d" % lus)
	var l: Array = [Vector3(1.4, 5.0, zij * 0.8), Vector3(2.0, 3.4, zij * 4.2), Vector3(2.0, 0.6, zij * 5.4), Vector3(2.0, -2.8, zij * 5.4)]
	for i in 3: for k in 3: _staf((l[i] as Vector3).lerp(l[i + 1], k / 3.0), (l[i] as Vector3).lerp(l[i + 1], (k + 1) / 3.0), 0.70, 0.70, TOUW if k % 2 == 0 else TOUW_D, "touweind")
	_bol(l[3], Vector3.ONE * 1.25, TOUW, "touwknoop")

## Een ganzenveer: `w` = waar de punt heen wijst.
func _pen(t: Transform3D, m: Vector3, w: Vector3) -> void:
	_T = t
	w = w.normalized()
	var op := -w
	var dw := Vector3(1, 0, 0).cross(op).normalized()
	_staf(m + w * 4.2, m + op * 2.6, 0.50, 0.62, PUNT, "pen")
	_blad(m + op * 5.6 + dw * 0.3, op, dw, Vector3(5.0, 2.0, 0.7), VEER, "veer")
	_kleur(m + op * 9.8 + dw * 0.3, Vector3.ONE * 2.7, VEER_D, "veer")
	for i in 3: _kleur(m + op * (3.0 + i * 1.7) + dw * 1.9, Vector3(3, 0.35, 0.9), VEER_D, "veer", Vector3(0.5, 0, 0))

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

## Vier stemmingen en vier dingen zijn meer dan de 256 kleuren van een vel: bijna gelijke tinten worden hier een.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	for y in pl.img.get_height():
		for x in pl.img.get_width():
			var c := pl.img.get_pixel(x, y)
			if c.a > 0.0: pl.img.set_pixel(x, y, Color(roundf(c.r * 28.0) / 28.0, roundf(c.g * 28.0) / 28.0, roundf(c.b * 28.0) / 28.0))
	return pl

const OOG := {
	0: [".XXX.", "XXooX", "XXooX", "XXXXX", "XXXXX", "XoXXX", ".XXX."],
	-1: [".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", "XXXXX", ".XXX."],
	1: [".....", ".XXX.", "XXXXX", "XX.XX", "X...X", ".....", "....."],
	2: [".....", "ddddd", "XXooX", "XXXXX", "XXXXX", "XoXXX", ".XXX."],
	3: [".....", ".....", ".....", "X...X", "XX.XX", ".XXX.", "....."],
	4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."],
}
const MOND_RIJ := {0: ["l....l", ".llll."], 1: ["mmmmmm", "mMMMMm", ".mttm.", "..mm.."], 2: [".lll.", "l...l"], 3: [".mmm.", "mMMMm", "mtttm", ".mmm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var naam: String = _kas[0]
	var b: Color = C["b"]
	var K := {"X": Color("#3B2744"), "o": Color.WHITE, "w": Color.WHITE, "r": Color("#F2A2B8"), "d": b.darkened(0.14), "l": b.darkened(0.46), "m": Color("#70294F"), "M": Color("#571E40"), "t": TONG, "s": Color(1, 1, 1, 0.8)}
	var oog := int(p["oog"])
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rrr", "rrr"], K, o, spiegel)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, {1: 1, 3: 1}.get(mond, 0)))
	if _punt.has("damp") and not naam.begins_with("jongleert") and not naam.begins_with("schrik") and not naam.begins_with("juich") and naam != "hap2":      # damp uit zijn kopje
		_erop(img, z, "damp", [".s..", "s...", ".s.s", "..s.", ".s.."] if not naam in ["knipper", "praatB", "loopB", "slaaptB", "blijB"] else ["s...", ".s..", "s.s.", ".s..", "s..."], K, o, spiegel, Vector2i.ZERO, true)

## {bek, rug, kopje, boek, touw, pen}: waar elk ding zit, of waar het vliegt (is het er niet, dan staat het er niet in). Per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		if rot == 0: for k: String in ["kopje", "boek", "touw", "pen"]: if _punt.has(k): uit[k] = []
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
