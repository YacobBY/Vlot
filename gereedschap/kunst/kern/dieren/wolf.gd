# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## WOLF, voor alle spellen (Klopt, hoofdstukje 2): kleermaker. Groot en grijs, en de zachtste van allemaal. Hij breit, altijd, ook onder het praten en onder het lopen: een sok die veel te lang is, oker met blauw, voor de
## burgemeester. Een vest dat hij zelf maakte, een centimeter om zijn nek, geruite sloffen, en zijn bril op het puntje van zijn neus.
##   breit (A en B)    nu echt vlug: de naalden gaan om en om, en de sok groeit. Ook met breit_praatA, breit_praatB en breit_knipper
##   past (A en B)     hij houdt de sok omhoog en kijkt of hij al lang genoeg is
##   kwispel (A en B)  hij breit een steek, en zijn staart gaat
## Lopend rolt de bol wol achter hem aan. Waar zijn breiwerk hangt staat als `anker` in wolf.json ("breiwerk"). Met een blad papier: wolf@blad.gd.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel. Alles wat een houding anders maakt staat in DOE.

const GRIJS_D := Color("#6C7287")              ## zijn rug, zijn oren en de punt van zijn staart
const VEST := Color("#B85F58")
const VEST_D := Color("#94484A")
const VEST_L := Color("#F3DCC0")
const KNOOP := Color("#E7C07C")
const SLOF := Color("#4F7F8E")
const SLOF_D := Color("#3B6170")
const LINT := Color("#F2CE5A")
const OKER := Color("#F0B955")                 ## de sok: dezelfde kleuren als die van Reiger
const BLAUW := Color("#5F8FD0")
const DRAAD := Color("#C88D33")
const NAALD := Color("#F0D9AE")
const KNOP := Color("#D9574C")
const GOUD := Color("#E6B54A")
const NEUSZ := Color("#3A343C")

## op: van de vloer; heup: [vooruit, omhoog] erbij; schuin: het lijf voorover; zij: opzij; kop: [vooruit, omhoog] erbij; knik (+ = snuit omlaag), draai en scheef van de kop; oor: [naar buiten, naar achteren];
## ver en dicht: de armen, elk [elleboog x y z, hand x y z] vanaf de schouder, z = naar buiten; voetv en voetd: [vooruit, omhoog, tenen omhoog]; brei: hoe hij zijn breiwerk vasthoudt ("twee" handen, "een" hand, "los" in de
## lucht, "hoog" om te passen, "" niet); steek: welke naald boven is; sok: hoe lang hij is; bol: waar de bol wol ligt [x, z]; bril: hoe ver die omhoog wipt; staart: een naam uit STAARTEN.
const STIL := {"op": 0.0, "heup": [0.0, 0.0], "schuin": 0.07, "zij": 0.0, "kop": [0.0, 0.0], "knik": 0.10, "draai": 0.0, "scheef": 0.0, "oor": [0.30, 0.10],
	"ver": [1.6, -5.6, 1.4, 6.8, -6.2, -2.4], "dicht": [1.0, -5.6, 1.8, 6.2, -6.6, -2.0], "voetv": [1.6, 0.0, 0.0], "voetd": [-0.4, 0.0, 0.0], "brei": "twee", "steek": 0, "sok": 9.6, "bol": [4.6, 11.0], "bril": 0.0, "staart": "rust", "stand": "op", "blad": ""}
const DOE := {
	"kijk": {"kop": [-0.2, 0.9], "draai": -0.30, "scheef": -0.10, "knik": -0.02, "oor": [0.16, -0.05]},
	"kwispelA": {"steek": 1, "staart": "wip", "scheef": 0.06}, "kwispelB": {"steek": 0, "staart": "wap", "scheef": -0.04, "oor": [0.42, 0.1]},
	"praatA": {"kop": [0.5, 1.5], "knik": -0.20, "steek": 1}, "praatB": {"kop": [0.3, 0.3], "knik": 0.06, "steek": 0},
	"blijA": {"kop": [0.1, 0.4], "knik": 0.06, "bril": -0.3, "scheef": 0.10, "staart": "wip", "steek": 1, "oor": [0.20, 0.0]}, "blijB": {"op": 1.2, "kop": [0.1, 0.7], "knik": 0.04, "bril": -0.3, "scheef": -0.08, "staart": "wap", "oor": [0.40, 0.0], "voetv": [1.6, 0.0, -0.25], "voetd": [-0.4, 0.0, -0.25]},
	"juichA": {"op": 3.4, "schuin": 0.0, "kop": [0.0, 0.5], "knik": -0.02, "bril": -0.3, "ver": [0.6, 2.4, 3.8, 1.2, 8.2, 5.4], "dicht": [0.4, 2.0, 4.0, 1.0, 7.4, 5.0], "brei": "een", "voetv": [2.4, 1.0, 0.2], "voetd": [-1.8, 0.6, -0.5], "staart": "wip", "oor": [0.12, -0.1]},
	"juichB": {"kop": [0.0, 0.3], "knik": 0.0, "bril": -0.3, "ver": [0.8, 1.2, 4.2, 1.8, 6.0, 7.4], "dicht": [0.6, 0.8, 4.2, 1.6, 5.4, 6.4], "brei": "een", "staart": "wap", "oor": [0.34, 0.0]},
	"schrikA": {"op": 2.8, "schuin": -0.10, "kop": [-0.4, 0.9], "knik": -0.06, "ver": [2.2, -0.6, 3.6, 5.0, 3.6, 4.0], "dicht": [1.8, -0.6, 3.8, 4.4, 3.6, 4.2], "brei": "los", "voetv": [2.4, 0.5, 0.4], "voetd": [0.4, 0.2, 0.3], "staart": "recht", "bril": 5.6, "oor": [0.04, -0.1]},
	"schrikB": {"schuin": -0.08, "kop": [-0.4, 0.5], "ver": [2.8, -3.0, 1.4, 5.6, 0.8, -1.8], "dicht": [2.4, -3.0, 1.6, 5.2, 0.6, -1.6], "brei": "twee", "steek": 1, "staart": "recht", "bril": 0.2, "oor": [0.08, -0.1]},
	"sip": {"schuin": 0.20, "heup": [0.0, -0.6], "kop": [1.0, -1.6], "knik": 0.34, "ver": [0.8, -5.2, 1.0, 1.8, -9.6, 0.6], "dicht": [0.6, -5.2, 1.4, 2.0, -9.4, 1.0], "brei": "een", "sok": 7.0, "staart": "laag", "oor": [1.0, 0.35]},
	"wijs": {"schuin": 0.10, "kop": [0.1, 0.3], "ver": [5.0, -0.6, 1.0, 11.4, 1.6, 0.6], "brei": "een", "dicht": [1.0, -4.6, 2.2, 5.6, -4.0, 0.2], "oor": [0.20, 0.0]},
	"wuifA": {"ver": [1.2, 1.0, 4.4, 1.6, 7.2, 6.8], "scheef": 0.07, "brei": "een", "dicht": [1.0, -4.6, 2.2, 5.6, -4.0, 0.2], "kop": [0.0, 0.3], "staart": "wip"}, "wuifB": {"ver": [1.4, 0.6, 4.6, 4.0, 5.8, 8.2], "scheef": 0.02, "brei": "een", "dicht": [1.0, -4.6, 2.2, 5.6, -4.0, 0.2], "kop": [0.0, 0.3]},
	"zit": {"stand": "zit", "ver": [2.2, -4.4, 1.4, 6.8, -3.4, -2.6], "dicht": [1.6, -4.4, 1.8, 6.2, -3.8, -2.2], "sok": 11.0, "staart": "zit", "bol": [2.0, 12.0]},
	"loopA": {"schuin": 0.14, "zij": 0.04, "voetv": [4.6, 0.7, 0.35], "voetd": [-4.0, 0.3, -0.3], "steek": 1, "bol": [-15.0, 7.0], "sok": 8.5, "staart": "wip"}, "loopM": {"op": 0.5, "schuin": 0.12, "voetv": [0.8, 0.9, 0.0], "voetd": [0.0, 0.0, 0.0], "steek": 0, "bol": [-15.8, 7.4], "sok": 8.5}, "loopB": {"schuin": 0.14, "zij": -0.04, "voetv": [-4.0, 0.3, -0.3], "voetd": [4.4, 0.7, 0.35], "steek": 1, "bol": [-15.2, 7.8], "sok": 8.5, "staart": "wap"},
	"hap1": {"schuin": 0.62, "heup": [-2.0, -0.4], "kop": [0.8, -1.2], "knik": 0.12, "ver": [3.6, -3.4, 1.0, 8.6, -3.8, -0.8], "brei": "een", "dicht": [0.2, -5.0, 2.4, 2.6, -8.0, 2.0], "sok": 5.0, "oor": [0.30, 0.2]},
	"hap2": {"schuin": 0.76, "heup": [-2.2, -0.6], "kop": [1.0, -2.2], "knik": 0.20, "ver": [3.6, -3.2, 1.0, 8.8, -3.0, -0.8], "brei": "een", "dicht": [0.2, -5.0, 2.4, 2.6, -8.0, 2.0], "sok": 5.0, "oor": [0.42, 0.2]},
	"slaaptA": {"stand": "zit", "schuin": 0.16, "kop": [1.0, -3.0], "knik": 0.52, "scheef": 0.16, "ver": [1.8, -4.8, 1.4, 6.0, -6.4, -1.6], "dicht": [1.4, -4.8, 1.8, 5.6, -6.6, -1.2], "sok": 9.0, "staart": "zit", "bol": [2.0, 12.0], "oor": [0.85, 0.3], "bril": -0.4}, "slaaptB": {"stand": "zit", "schuin": 0.12, "kop": [0.8, -2.3], "knik": 0.46, "scheef": 0.14, "ver": [1.8, -4.6, 1.4, 6.0, -6.0, -1.6], "dicht": [1.4, -4.6, 1.8, 5.6, -6.2, -1.2], "sok": 9.0, "staart": "zit", "bol": [2.0, 12.0], "oor": [0.80, 0.3], "bril": -0.4, "adem": 0.5},
	"breitA": {"kop": [0.5, -0.5], "knik": 0.22, "ver": [1.8, -4.8, 2.2, 6.8, -4.2, -1.8], "dicht": [1.2, -5.8, 2.4, 6.4, -6.8, -1.4], "steek": 2, "sok": 11.4, "zij": 0.02, "staart": "wip"}, "breitB": {"kop": [0.5, -0.2], "knik": 0.20, "scheef": 0.06, "ver": [1.8, -5.8, 2.2, 6.8, -6.8, -1.8], "dicht": [1.2, -4.8, 2.4, 6.4, -4.2, -1.4], "steek": 3, "sok": 12.2, "zij": -0.02, "staart": "wap"},
	"breit_praatA": {"kop": [0.5, 1.5], "knik": -0.18, "ver": [1.8, -5.0, 2.2, 6.8, -5.0, -1.8], "dicht": [1.2, -5.8, 2.4, 6.4, -7.0, -1.4], "steek": 2, "sok": 11.0}, "breit_praatB": {"kop": [0.4, 0.3], "knik": 0.06, "ver": [1.8, -5.8, 2.2, 6.8, -7.0, -1.8], "dicht": [1.2, -5.0, 2.4, 6.4, -5.0, -1.4], "steek": 3, "sok": 11.0},
	"breit_knipper": {"kop": [0.5, -0.5], "knik": 0.22, "ver": [1.8, -4.8, 2.2, 6.8, -4.2, -1.8], "dicht": [1.2, -5.8, 2.4, 6.4, -6.8, -1.4], "steek": 2, "sok": 11.4},
	"pastA": {"kop": [-0.2, 0.8], "knik": -0.10, "draai": -0.24, "ver": [2.4, 1.6, 2.6, 6.0, 8.4, 2.4], "dicht": [1.0, -4.0, 2.4, 5.0, -3.0, 1.2], "brei": "hoog", "sok": 15.5, "oor": [0.20, 0.0]}, "pastB": {"kop": [-0.2, 0.6], "knik": -0.06, "draai": -0.20, "scheef": 0.16, "ver": [2.4, 2.0, 2.6, 6.0, 9.2, 2.4], "dicht": [1.0, -4.0, 2.4, 5.0, -3.0, 1.2], "brei": "hoog", "sok": 16.5, "oor": [0.36, 0.0], "staart": "wip"},
}
## Waar zijn staart langs gaat, vanaf zijn heup; het vierde getal is hoe dik hij daar is.
const STAARTEN := {
	"rust": [[-4.6, -1.0, 0.0, 1.8], [-8.6, -3.0, 0.4, 2.8], [-12.4, -5.8, 0.8, 3.5], [-16.4, -6.4, 1.2, 3.2], [-20.0, -4.2, 1.4, 1.2]],
	"wip": [[-4.6, -1.0, 0.0, 1.8], [-8.8, -1.8, 0.0, 2.8], [-13.0, -3.0, -0.6, 3.5], [-16.8, -1.8, -1.2, 3.2], [-19.4, 1.6, -1.6, 1.2]],
	"wap": [[-4.6, -1.0, 0.0, 1.8], [-8.6, -2.4, 0.8, 2.8], [-12.6, -4.4, 2.0, 3.5], [-16.6, -4.0, 3.2, 3.2], [-19.8, -1.0, 4.0, 1.2]],
	"recht": [[-4.6, -0.6, 0.0, 2.0], [-9.0, 1.0, 0.0, 3.2], [-12.8, 4.2, 0.0, 4.1], [-15.6, 8.4, 0.0, 3.8], [-17.6, 13.2, 0.0, 1.2]],
	"laag": [[-4.4, -1.4, 0.0, 1.8], [-7.4, -4.8, 0.2, 2.7], [-9.8, -7.4, 0.6, 3.2], [-13.6, -7.8, 1.0, 2.9], [-17.4, -8.2, 1.4, 1.1]],
	"zit": [[-4.6, -2.0, 0.6, 2.0], [-8.4, -3.0, 2.6, 2.9], [-9.6, -3.0, 7.0, 3.4], [-6.6, -3.2, 11.0, 3.0], [-2.6, -3.8, 12.4, 1.2]],
}

func _init(_pak := "") -> void:
	groot = 1.02
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#9BA1B3"), "d": GRIJS_D, "e": Color("#E6B8B4"), "l": Color("#F7F0E8"), "t": Color("#9BA1B3")},
		"loop": [0.95, 0.40, 1.2],                    # hij sloft
		"staat": "twee",
		"plek": "dorpstuin",
		"eigen": {"breitA": {"oog": -1}, "breitB": {"oog": -1}, "breit_praatA": {"mond": 3}, "breit_praatB": {}, "breit_knipper": {"oog": 3}, "pastA": {}, "pastB": {"oog": 1, "mond": 1}, "kwispelA": {}, "kwispelB": {}},
		"ook": {"breit": "breitA", "past": "pastA"},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter and s["brei"] == "een" and naam in ["wijs", "wuifA", "wuifB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"], "andersom": true}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

static func _v(l: Array, van: int, kant: float) -> Vector3: return Vector3(l[van], l[van + 1], l[van + 2] * kant)

func model() -> void:
	var s := doet
	var zit: bool = s["stand"] == "zit"
	var heup := Vector3(-1.0 + s["heup"][0], (11.0 if not zit else 6.2) + s["heup"][1] + s["op"], 0)
	if zit: heup.x -= 2.0
	var lijf := _stelsel(heup, s["schuin"], 0.16 if not achter else 0.0, s["zij"])
	_staart(heup, STAARTEN[s["staart"]])
	for kant: float in [-1.0, 1.0]: _been(heup, kant, s)
	_romp(lijf, s)
	var hand := {}
	for kant: float in [-1.0, 1.0]:
		var a: Array = s["ver"] if kant < 0.0 else s["dicht"]
		var sch: Vector3 = lijf * Vector3(0.8, 11.0, kant * 5.0)
		_arm(sch, _v(a, 0, kant), _v(a, 3, kant), "arm%d" % kant)
		hand[kant] = sch + _v(a, 3, kant)
	var nek: Vector3 = lijf * Vector3(1.2, 13.4, 0)
	var kop: Vector3 = nek + Vector3(1.8, 5.6, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop += Vector3(-0.8, -0.6, 0)
	_kraag(lijf, kop)
	_kop(_stelsel(kop, s["knik"] + float(s["schuin"]) * 0.2, (0.38 if not achter else -0.32) + s["draai"] * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = Transform3D.IDENTITY
	_breiwerk(hand[-1.0], hand[1.0], s)
	_erbij(hand[-1.0], hand[1.0], s)
	_T = lijf
	_wijs("rug", Vector3(-4.6, 9.0, 0))
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(-18, 40, 0), Vector3(14, 0, 0)])

## Wat hij nog meer vasthoudt (wolf@blad.gd).
func _erbij(_ver: Vector3, _dicht: Vector3, _s: Dictionary) -> void: pass

func _romp(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var adem: float = s.get("adem", 0.0)
	_bol(Vector3(-0.2, -0.6, 0), Vector3(5.2, 4.8, 5.4), C["b"], "lijf")
	# zijn vest: een wijde peer, open van boven, met een boord en een rand met een patroon
	_bol(Vector3(0.0, 1.8, 0), Vector3(5.9, 5.4, 6.1), VEST, "vest")
	_bol(Vector3(0.5, 8.6, 0), Vector3(5.6 + adem, 5.4, 6.2 + adem * 0.6), VEST, "vest", 4.0)
	_kleur(Vector3(0.0, -2.6, 0), Vector3(9.0, 1.5, 9.0), VEST_D, "vest")
	_kleur(Vector3(0.0, 1.2, 0), Vector3(9.0, 0.60, 9.0), VEST_L, "vest")
	_kleur(Vector3(0.0, 2.9, 0), Vector3(9.0, 0.45, 9.0), VEST_D, "vest")
	_kleur(Vector3(6.2, 11.0, 0), Vector3(3.6, 4.2, 2.3), C["l"], "vest")                          # de hals: daar zie je zijn witte borst
	_kleur(Vector3(6.4, 2.6, 0), Vector3(2.4, 7.4, 0.45), VEST_D, "vest")                          # de rand waar de knopen zitten
	for i in 3: _wijs("knoop%d" % i, Vector3(6.3 - absf(i - 1.0) * 0.3, 0.6 + i * 2.9, 0.0))

## Een dikke kraag van haar, met de centimeter eroverheen.
func _kraag(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(0.4, 11.0, 0), kop + Vector3(-1.2, -1.8, 0), 4.4, 4.0, C["b"], "kraag")
	_T = t
	_bol(Vector3(0.6, 12.6, 0), Vector3(5.0, 2.7, 5.5), C["b"], "kraag", 1.6)
	_kleur(Vector3(5.6, 11.6, 0), Vector3(3.4, 4.6, 3.4), C["l"], "kraag")
	for i in 9:
		var h := lerpf(-PI, PI, (i + 0.5) / 9.0)
		var v := Vector3(0.6 + cos(h) * 4.2, 12.0, sin(h) * 4.7)
		_staf(v, v + Vector3(cos(h) * 1.9, -2.9 - (0.8 if absf(h) < 0.5 else 0.0), sin(h) * 1.9), 1.7, 0.35, C["l"] if absf(h) < 0.6 else C["b"], "kraag", 0.9)
	# de centimeter: twee gele slippen over zijn borst
	for kant: float in [-1.0, 1.0]:
		var a := Vector3(2.6, 13.4, kant * 4.6)
		var b := Vector3(6.4, 8.6, kant * 3.7)
		var c := Vector3(6.9, 4.4 + (1.6 if kant > 0.0 else 0.0), kant * 3.3)
		_blad((a + b) * 0.5, b - a, Vector3(0.2, 0, 1), Vector3(a.distance_to(b) * 0.5 + 0.6, 0.85, 0.5), LINT, "lint%d" % kant)
		_blad((b + c) * 0.5, c - b, Vector3(0.2, 0, 1), Vector3(b.distance_to(c) * 0.5 + 0.6, 0.85, 0.5), LINT, "lint%d" % kant, 0.3)
		_wijs("streep%d" % kant, (b + c) * 0.5 + Vector3(0.6, 0, 0))

func _been(heup: Vector3, kant: float, s: Dictionary) -> void:
	var g := "been%d" % kant
	var q: Array = s["voetv"] if kant < 0.0 else s["voetd"]
	_T = Transform3D.IDENTITY
	var h := heup + Vector3(0.2, -2.0, kant * 2.7)
	if s["stand"] == "zit":
		var knie := Vector3(heup.x + 6.0, 4.0, kant * 4.2)
		_staf(h, knie, 3.1, 2.3, C["b"], g, 0.6)
		_staf(knie, Vector3(heup.x + 10.6, 2.4, kant * 4.4), 2.1, 1.8, C["b"], g, 0.6)
		_slof(_stelsel(Vector3(heup.x + 11.6, 2.6, kant * 4.5), -1.05, -0.16 * kant), g)
		return
	var enkel := Vector3(q[0] - 0.4, 2.0 + q[1] + s["op"], kant * 3.2)
	var knie := (h + enkel) * 0.5 + Vector3(1.0, 0.2, kant * 0.3)
	_staf(h, knie, 2.9, 2.2, C["b"], g, 0.6)
	_staf(knie, enkel, 2.0, 1.7, C["b"], g, 0.6)
	_slof(_stelsel(enkel + Vector3(0, -0.4, 0), -q[2], -0.18 * kant), g)

## Een geruite slof met een zachte rand.
func _slof(t: Transform3D, g: String) -> void:
	_T = t
	_staf(Vector3(-0.8, 0.0, 0), Vector3(3.4, -0.2, 0), 1.9, 2.05, SLOF, g + "slof", 0.5)
	for x: float in [0.6, 3.2]: _kleur(Vector3(x, 0, 0), Vector3(0.34, 4.0, 4.0), SLOF_D, g + "slof")
	_kleur(Vector3(1.6, 0.9, 0), Vector3(6.0, 0.34, 4.0), SLOF_D, g + "slof")
	_bol(Vector3(-0.3, 1.5, 0), Vector3(2.3, 0.95, 2.1), VEST_L, g + "rand")
	_T = Transform3D.IDENTITY

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	_T = Transform3D.IDENTITY
	e = s + e
	h = s + h
	h.y = maxf(h.y, 1.6)
	var r := (h - e).normalized()
	_staf(s, e, 2.5, 2.2, VEST, g)
	_staf(e, h - r * 0.9, 2.2, 1.9, VEST, g, 0.6)
	_staf(h - r * 1.5, h - r * 0.7, 2.05, 2.05, VEST_D, g + "boord", 0.1)
	_bol(h + r * 0.7, Vector3.ONE * 2.1, C["b"], g + "hand")

func _staart(van: Vector3, weg: Array) -> void:
	_T = Transform3D.IDENTITY
	var n := weg.size() - 1
	var was := van + Vector3(weg[0][0], weg[0][1], weg[0][2])
	var wasr: float = weg[0][3]
	const STAP := 9
	for i in STAP:
		var t := (i + 1.0) / STAP * n
		var a := mini(int(t), n - 1)
		var f := t - a
		var p0: Array = weg[maxi(a - 1, 0)]
		var p1: Array = weg[a]
		var p2: Array = weg[a + 1]
		var p3: Array = weg[mini(a + 2, n)]
		var nu := van + Vector3(p1[0], p1[1], p1[2]).cubic_interpolate(Vector3(p2[0], p2[1], p2[2]), Vector3(p0[0], p0[1], p0[2]), Vector3(p3[0], p3[1], p3[2]), f)
		var r := lerpf(p1[3], p2[3], f)
		nu.y = maxf(nu.y, r * 0.9)
		_staf(was, nu, wasr, r, C["b"] if i < STAP - 3 else GRIJS_D, "staart", 1.0)
		if i in [2, 4, 6]:                          # plukjes
			var langs := (nu - was).normalized()
			for kant: float in [-1.0, 1.0]:
				var dw := langs.cross(Vector3(-1, 1, 1) if achter else Vector3(1, 1, 1)).normalized() * kant
				_staf(nu + dw * r * 0.5, nu + dw * (r + 0.9) + langs * 2.8, 1.7, 0.4, C["b"] if i < 6 else GRIJS_D, "staart", 0.8)
		was = nu
		wasr = r

# ------------------------------------------------------------------------------ zijn breiwerk

## Twee naalden, een sok die veel te lang is, en een bol wol op de grond met een draad ernaartoe.
func _breiwerk(ver: Vector3, dicht: Vector3, s: Dictionary) -> void:
	if s["brei"] == "": return
	var opzij := (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1)).normalized()
	var m: Vector3
	var steek := int(s["steek"])
	match str(s["brei"]):
		"twee":
			m = (ver + dicht) * 0.5 + Vector3(1.5, 0.9, 0)
			var hoog: float = [0.0, 0.7, 1.6, -1.6][steek]
			_naald(dicht + Vector3(0.4, -0.4, 0.8), ver + Vector3(1.0, 4.2 + hoog, -3.2))
			_naald(ver + Vector3(0.6, -0.4, -0.8), dicht + Vector3(1.6, 4.4 - hoog, 3.0))
		"een":                                     # allebei de naalden in een hand
			var hand: Vector3 = dicht if not s.has("andersom") else ver
			var kant := 1.0 if not s.has("andersom") else -1.0
			m = hand + Vector3(1.0, 0.4, 0.0)
			if float(s["dicht"][4]) < -6.0:           # zijn arm hangt: de naalden wijzen naar voren, en niet door zijn mouw
				_naald(hand + Vector3(-1.4, 0.6, 0.9 * kant), hand + Vector3(5.6, 1.6, -1.2 * kant))
				_naald(hand + Vector3(-1.4, -0.4, -0.5 * kant), hand + Vector3(5.2, -0.6, 1.9 * kant))
			else:
				_naald(hand + Vector3(-0.6, -2.0, 0.6 * kant), hand + Vector3(2.0, 5.2, -1.8 * kant))
				_naald(hand + Vector3(-0.2, -2.2, -0.6 * kant), hand + Vector3(1.2, 5.4, 1.8 * kant))
		"los":                                     # van schrik vliegt alles omhoog
			m = Vector3(5.0, 36.0, -11.0) if not achter else Vector3(-4.0, 36.0, -11.0)
			_naald(m + Vector3(-2.0, 1.0, 5.4), m + Vector3(2.4, 5.0, 0.4))
			_naald(m + Vector3(1.6, -3.0, -4.0), m + Vector3(0.6, 4.4, -4.6))
		"hoog":                                    # hij houdt hem op, en kijkt
			m = ver + Vector3(0.8, 0.4, 0.4)
			_naald(ver + Vector3(0.0, 0.6, -2.6), ver + Vector3(1.4, 1.6, 4.6))
			_naald(dicht + Vector3(-0.4, -1.8, 0.6), dicht + Vector3(1.0, 5.0, -1.0))
	_sok(m, float(s["sok"]), opzij, s["brei"] == "los", 1 if steek == 3 else 0)
	var b := Vector3(s["bol"][0], 2.3, s["bol"][1])
	if achter and float(s["bol"][0]) > 0.0: b = Vector3(-3.0, 2.3, 10.5)
	_wol(b, steek)
	# de draad: van de bol over de grond, en omhoog naar de naalden. Zo dun dat hij in pixels getekend wordt, zie _teken()
	_T = Transform3D.IDENTITY
	var naar: Vector3 = m + (Vector3(0.2, 0.6, 1.4) if s["brei"] == "twee" else Vector3.ZERO)
	for i in 13:
		var u := i / 12.0
		var nu := (b + Vector3(0.8, 1.2, -1.2)).lerp(naar, u) + Vector3(0, -sin(u * PI) * b.distance_to(naar) * 0.20 - (1.0 - u) * u * 5.0, 0)
		_wijs("draad%d" % i, Vector3(nu.x, maxf(nu.y, 0.2), nu.z))

## Ook van achteren zie je de draad lopen. Waar iets voor zit, zie je hem niet.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if not _punt.has("draad0"): return pl
	for i in 12:
		var v: Vector3 = _punt["draad%d" % i]
		var w: Vector3 = _punt["draad%d" % (i + 1)]
		for j in 12:
			var q := _naar(v.lerp(w, j / 12.0), zicht)
			var x := floori(q.x)
			var y := floori(q.y)
			var zx: int = x - int(z["x0"])
			var zy: int = y - int(z["y0"])
			if zx >= 0 and zy >= 0 and zx < int(z["b"]) and zy < int(z["h"]):
				var k: int = zy * int(z["b"]) + zx
				if z["gr"][k] >= 0 and z["t"][k] > q.z + 0.5: continue
			var op := Vector2i((-x - 1 if spiegel else x) - pl.dx, y - pl.dy)
			if Rect2i(Vector2i.ZERO, pl.img.get_size()).has_point(op): pl.img.set_pixelv(op, DRAAD)
	return pl

func _naald(a: Vector3, b: Vector3) -> void:
	_staf(a, b, 0.42, 0.30, NAALD, "naald")
	_bol(a, Vector3.ONE * 0.85, KNOP, "knop")

## Om en om oker en blauw; onderaan zit de voet. Met `schuif` zijn de strepen een plek verder: dan lijkt hij te groeien (breitA, breitB).
func _sok(m: Vector3, lang: float, opzij: Vector3, los: bool, schuif := 0) -> void:
	var n := int(ceilf(lang / 1.55))
	var was := m + Vector3(0, 0.4, 0)
	var diep := opzij.cross(Vector3.UP).normalized()
	if diep.dot(Vector3(1, 0, 1)) < 0.0: diep = -diep
	var langs := Vector3.DOWN
	for i in n + 3:
		if i >= n: langs = Vector3(0.9, -0.05, 0.25).normalized()                                    # de voet: een hoek naar voren
		elif los: langs = Vector3(0.25 * sin(i * 0.9), -1, 0.35 * cos(i * 0.8)).normalized()
		var nu := was + langs * 1.55
		if nu.y < 1.1: nu = Vector3(was.x + 1.3, 1.1, was.z + 0.5)                                    # wat te lang is ligt op de grond
		var br := 1.85 if i < n else 1.7 - (i - n) * 0.15
		_blad((was + nu) * 0.5, nu - was, opzij if i < n else Vector3.UP, Vector3(was.distance_to(nu) * 0.5 + 0.85, br, 1.0), OKER if (i + schuif) % 2 == 0 else BLAUW, "sok%d" % (i % 2), 0.0)
		if i == n / 2: _wijs("breiwerk", nu)
		was = nu
	if not _punt.has("breiwerk"): _wijs("breiwerk", m)

func _wol(m: Vector3, draai: int) -> void:
	_bol(m, Vector3.ONE * 2.4, OKER, "wol")
	for i in 3:
		var h := i * 0.8 + draai * 0.5
		_kleur(m + Vector3(cos(h) * 0.5, 0, sin(h) * 0.5), Vector3(0.42, 3.4, 3.4), BLAUW if i == 1 else OKER.darkened(0.16), "wol", Vector3(h * 0.6, h, 0.5))

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var k: Color = C["b"]
	_bol(Vector3(0, 0.6, 0), Vector3(5.0, 4.8, 5.3), k, "kop")
	for kant: float in [-1.0, 1.0]:                                                                # lichte wangen, met plukken
		_bol(Vector3(0.9, -1.8, kant * 3.0), Vector3(3.4, 3.0, 2.9), k, "kop", 1.6)
		_kleur(Vector3(1.6, -2.9, kant * 4.2), Vector3(3.6, 2.1, 2.6), C["l"], "kop")
		_staf(Vector3(0.2, -1.6, kant * 4.4), Vector3(-1.2, -3.8, kant * 6.8), 1.8, 0.4, C["l"], "kop", 0.8)
		_staf(Vector3(-0.4, 0.2, kant * 4.4), Vector3(-2.0, -1.0, kant * 6.9), 1.6, 0.4, k, "kop", 0.8)
		_kleur(Vector3(3.9, 3.5, kant * 2.5), Vector3(1.6, 0.9, 1.3), C["l"], "kop")
	_kleur(Vector3(-0.4, 5.6, 0), Vector3(5.0, 2.2, 2.4), GRIJS_D, "kop")
	_staf(Vector3(2.0, -0.9, 0), Vector3(7.4, -1.9, 0), 3.1, 2.3, k, "kop", 1.6)                     # de snuit
	_bol(Vector3(7.4, -2.5, 0), Vector3(2.3, 1.9, 2.4), C["l"], "kop", 0.8)
	var open_: float = {1: 0.7, 3: 1.0, 4: 1.0}.get(int(p["mond"]), 0.0)
	_bol(Vector3(5.4 + open_ * 1.5, -3.9 - open_ * 0.8, 0), Vector3(2.9, 1.5 + open_ * 0.3, 2.1 + open_ * 0.2), C["l"], "kop", 0.8)      # de onderkaak gaat mee naar voren: anders valt zijn mond buiten zijn gezicht
	_kleur(Vector3(5.2, -4.4, 0), Vector3(5.0, 2.5, 4.6), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _oor(kant, s)
	_wijs("oog_ver", Vector3(4.2, 1.5, -3.0 if int(p["oog"]) != 4 else -2.6))
	_wijs("oog", Vector3(4.0, 1.5, 3.3))
	_wijs("neus", Vector3(9.5, -1.6, 0))
	_wijs("bek", Vector3(8.4 + open_ * 0.3, -3.9 - open_ * 0.1, 0))
	_wijs("wang", Vector3(3.2, -1.8, 4.9))
	_wijs("wang_ver", Vector3(4.2, -1.8, -4.4))
	_bril(float(s["bril"]))

## Grote, zachte oren: ze staan een beetje opzij.
func _oor(kant: float, s: Dictionary) -> void:
	var g := "oor%d" % kant
	var b := float(s["oor"][0])
	var w := Vector3(-0.15 - float(s["oor"][1]), 1.0, kant * (b + 0.10)).normalized()
	if b > 0.7: w = Vector3(-0.3, 0.25, kant).normalized()
	var voet := Vector3(-0.8, 3.6, kant * 3.5)
	var dwars := Vector3(0.45, 0, 1.0) if not achter else Vector3(-0.45, 0, 1.0)
	_staf(voet, voet + w * 3.0, 2.6, 2.1, C["b"], g, 0.8)
	_staf(voet + w * 3.0, voet + w * 7.0, 2.1, 0.55, GRIJS_D if achter else C["b"], g, 0.8)
	_kleur(voet + w * 7.2, Vector3.ONE * 2.0, GRIJS_D, g)
	if not achter: _blad(voet + w * 2.6 + Vector3(1.5, 0, 0.7), w, dwars, Vector3(2.9, 1.35, 0.9), C["e"], g, 0.0)

## Zijn bril, op het puntje van zijn neus: twee ronde randjes, een bruggetje en twee pootjes naar zijn oren.
func _bril(op: float) -> void:
	if achter: return
	var m := Vector3(7.9, 0.9 + op, 0)
	for kant: float in [-1.0, 1.0]:
		var c := m + Vector3(0, 0.1, kant * 2.1)
		for i in 9:
			var h := TAU * i / 9.0
			var h2 := TAU * (i + 1) / 9.0
			_staf(c + Vector3(sin(h) * -0.35, sin(h), cos(h)) * 1.75, c + Vector3(sin(h2) * -0.35, sin(h2), cos(h2)) * 1.75, 0.31, 0.31, GOUD, "bril", 0.1)
		if op < 4.0: _staf(c + Vector3(-0.2, 0.3, kant * 1.75), Vector3(-0.6, 2.2 + op * 0.3, kant * 5.4), 0.28, 0.26, GOUD, "brilpoot", 0.1)
		_wijs("glas%d" % kant, c)
	_staf(m + Vector3(0, 0.5, -0.4), m + Vector3(0, 0.5, 0.4), 0.36, 0.36, GOUD, "bril", 0.1)

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]; zijn oogleden hangen altijd een beetje: hij is nergens boos om
	0: [["ddddd", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["dddd", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["ddddd", "ddddd", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["mmmmm", ".mtm.", "..m.."], 2: [".lll.", "l...l"], 3: [".mmm.", "mmmmm", "mtttm", ".mmm."], 4: ["mmmm", "mttm", ".tt."]}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#35303C"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": huid, "d": huid.darkened(0.20), "r": Color("#E9A9A4"), "b": huid.darkened(0.45), "N": NEUSZ, "n": Color("#7C7480"), "l": Color("#7D6F76"), "m": MOND, "t": TONG,
		"k": KNOOP, "s": Color("#8A6A3A")}
	for i in 3: if _ziet(z, "knoop%d" % i, [VEST, VEST_D, VEST_L]): _erop(img, z, "knoop%d" % i, ["kk", "kk"], K, o, spiegel)
	for kant in [-1, 1]: if _ziet(z, "streep%d" % kant, [LINT]): _erop(img, z, "streep%d" % kant, ["s.", "..", "s.", "..", "s."], K, o, spiegel)
	if oog != 4:
		_erop(img, z, "wang", ["rrr", "rrr"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr"], K, o, spiegel)
	var hoger := Vector2i(0, -2 if oog in [1, 3] else 0)                                           # dicht zitten ze anders achter zijn bril
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel, hoger)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel, hoger)
	if oog == 2:
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [1, 3, 4] else 0))
	_erop(img, z, "neus", ["nNNN", "NNNN", ".NN."], K, o, spiegel)
	for kant in [1, -1]: _glas(img, _pix("glas%d" % kant, z, o, spiegel), spiegel)

## Zie je op dat punt echt wat eronder hoort? Zo komt er geen knoop op een mouw die ervoor hangt.
func _ziet(z: Dictionary, naam: String, kleuren: Array) -> bool:
	var q := _naar(_punt[naam], 0)
	var x: int = floori(q.x) - int(z["x0"])
	var y: int = floori(q.y) - int(z["y0"])
	if x < 0 or y < 0 or x >= int(z["b"]) or y >= int(z["h"]): return false
	var i: int = y * int(z["b"]) + x
	return z["gr"][i] >= 0 and z["kl"][i] in kleuren and absf(z["t"][i] - q.z) < 0.8

## Een vleugje licht in zijn brillenglas.
func _glas(img: Image, m: Vector2i, _spiegel: bool) -> void:
	for y in range(-2, 3):
		for x in range(-2, 3):
			var q := m + Vector2i(x, y)
			if x * x + y * y > 5 or q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
			var c := img.get_pixelv(q)
			if c.a > 0.0 and not c.is_equal_approx(GOUD): img.set_pixelv(q, c.lerp(Color("#DDF0F6"), 0.42))
	if Rect2i(Vector2i.ZERO, img.get_size()).has_point(m + Vector2i(1, -1)): img.set_pixelv(m + Vector2i(1, -1), Color.WHITE)

## {bek, rug, breiwerk}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "breiwerk": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			if not _punt.has(k): continue
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
