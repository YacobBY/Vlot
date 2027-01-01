# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## EEKHOORN, voor alle spellen: heeft altijd iets verstopt en weet nooit waar. Rossig en klein, met een staart die groter is dan hijzelf, pluimpjes aan zijn oren, en een blauwe tuinbroek waarvan de zakken uitpuilen
## (eikels, een draadje, en iets waarvan hij niet meer weet wat het is).
##   graaft (A en B)   kop omlaag, staart omhoog: de aarde vliegt achter hem langs
##   zoekt (A en B)    krabt achter zijn oor en voelt in zijn zak: waar had ik het ook weer? Ook met zoekt_praatA, zoekt_praatB en zoekt_knipper
##   vindt (A en B)    hij houdt een eikel omhoog
##   kwispel (A en B)  zijn staart wipt
## Het geraamte (_been, _arm en hoe een houding in een tabel staat) is naar dat van haas.gd.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel. Alles wat een houding anders maakt staat in DOE.

const LICHT := Color("#DE8A50")                ## de pluis langs de rand van zijn staart
const PLUIM := Color("#7C3527")                ## de pluimpjes aan zijn oren
const BROEK := Color("#5C86B4")
const BROEK_D := Color("#426792")
const ZAK := Color("#7CA4CC")
const STIK := Color("#F2CE73")
const EIKEL := Color("#E4B25C")
const DOP := Color("#7A5038")
const AARDE := Color("#8E6748")
const AARDE_D := Color("#6E4E3A")

## op: van de vloer; heup: [vooruit, omhoog]; schuin: het lijf voorover; zij: opzij; kop: [vooruit, omhoog] erbij; knik (voorover), draai (erbij, naar de kijker) en scheef van de kop;
## oor: [hoe ver naar buiten, hoe ver naar achteren]; ver en dicht: de armen, elk [elleboog x y z, hand x y z] vanaf de schouder, z = naar buiten; voetv en voetd: [vooruit, omhoog, tenen omhoog, knie naar voren];
## staart: een naam uit STAARTEN; bol: hoe dik zijn staart staat.
const STIL := {"op": 0.0, "heup": [-0.6, 5.6], "schuin": 0.08, "zij": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "oor": [0.22, 0.0],
	"ver": [0.9, -2.2, 1.7, 3.3, -1.2, -0.7], "dicht": [0.3, -2.0, 2.4, 3.0, -0.6, -0.3], "voetv": [1.5, 0.0, 0.0, 1.0], "voetd": [-0.6, 0.0, 0.0, 1.0], "staart": "rust", "bol": 1.0, "stand": "op", "eikel": "", "aarde": 0}
const DOE := {
	"kijk": {"kop": [-0.2, 0.7], "draai": -0.34, "scheef": -0.12, "oor": [0.16, -0.10], "staart": "wip"},
	"kwispelA": {"staart": "wip", "kop": [0.0, 0.2]}, "kwispelB": {"staart": "wap", "oor": [0.34, 0.1]},
	"praatA": {"kop": [0.4, 0.5], "knik": -0.10, "ver": [1.4, -0.8, 1.8, 4.2, 1.2, 1.6], "dicht": [0.8, -1.6, 2.4, 3.4, -0.6, 2.0]},
	"praatB": {"kop": [0.2, -0.2], "knik": 0.04, "ver": [1.4, -1.6, 1.8, 4.2, -1.2, 1.8], "dicht": [0.8, -1.0, 2.4, 3.2, 0.8, 2.2]},
	"blijA": {"knik": -0.08, "kop": [0.1, 0.3], "scheef": 0.09, "ver": [1.0, -0.4, 2.4, 2.4, 2.0, 2.4], "dicht": [0.6, -0.4, 2.6, 1.8, 2.0, 2.8], "oor": [0.12, -0.1], "staart": "wip"},
	"blijB": {"op": 1.5, "knik": -0.10, "kop": [0.1, 0.6], "scheef": -0.09, "ver": [0.8, 0.4, 2.6, 1.8, 3.2, 3.0], "dicht": [0.4, 0.4, 2.8, 1.2, 3.2, 3.4], "oor": [0.30, 0.0], "voetv": [1.5, 0.0, -0.3, 1.0], "voetd": [-0.6, 0.0, -0.3, 1.0], "staart": "wap"},
	"juichA": {"op": 4.6, "knik": -0.20, "kop": [0.1, 0.5], "ver": [0.4, 1.8, 2.4, 0.8, 5.6, 3.4], "dicht": [0.0, 1.8, 2.6, 0.4, 5.6, 3.8], "voetv": [2.6, 1.2, 0.3, 1.6], "voetd": [-2.2, 1.0, -0.7, 0.8], "schuin": 0.0, "staart": "hoog", "oor": [0.10, -0.1]},
	"juichB": {"knik": -0.12, "kop": [0.1, 0.2], "ver": [0.6, 1.0, 2.8, 1.2, 4.0, 5.0], "dicht": [0.2, 1.0, 3.0, 0.6, 4.0, 5.4], "schuin": 0.02, "staart": "wip", "oor": [0.34, 0.0]},
	"schrikA": {"op": 3.4, "schuin": -0.12, "kop": [-0.4, 1.0], "knik": -0.06, "ver": [1.4, 0.4, 2.6, 3.0, 3.2, 3.2], "dicht": [0.8, 0.4, 2.8, 2.2, 3.2, 3.6], "voetv": [2.6, 0.8, 0.5, 1.4], "voetd": [0.2, 0.2, 0.4, 1.4], "staart": "hoog", "bol": 1.18, "oor": [0.02, -0.15]},
	"schrikB": {"schuin": -0.10, "kop": [-0.3, 0.6], "ver": [1.8, -1.0, 1.4, 3.2, 1.6, 0.4], "dicht": [1.4, -1.0, 1.6, 2.8, 1.6, 0.6], "voetv": [1.9, 0.0, 0.0, 1.0], "staart": "hoog", "bol": 1.10, "oor": [0.06, -0.1]},
	"sip": {"schuin": 0.20, "heup": [-0.6, 5.2], "kop": [0.8, -1.4], "knik": 0.26, "ver": [0.5, -2.8, 0.7, 1.4, -5.2, 0.0], "dicht": [0.1, -2.8, 0.9, 1.0, -5.2, 0.4], "oor": [0.95, 0.35], "staart": "sleept", "bol": 0.86},
	"wijs": {"schuin": 0.16, "kop": [0.2, 0.2], "draai": -0.08, "ver": [3.0, 0.2, 0.8, 7.4, 1.4, 0.4], "dicht": [-1.0, -1.8, 2.4, 0.4, -3.6, 2.4], "oor": [0.14, -0.05]},
	"wuifA": {"ver": [0.7, 0.8, 2.8, 1.0, 5.4, 4.8], "scheef": 0.08, "kop": [0.0, 0.3], "staart": "wip"},
	"wuifB": {"ver": [0.9, 0.4, 3.0, 2.8, 4.0, 6.2], "scheef": 0.02, "kop": [0.0, 0.3]},
	"zit": {"heup": [-1.6, 4.4], "schuin": 0.02, "stand": "zit", "ver": [1.4, -2.2, 1.6, 3.8, -3.0, 0.6], "dicht": [1.0, -2.2, 2.0, 3.4, -3.2, 1.0]},
	"loopA": {"schuin": 0.40, "heup": [-0.6, 5.4], "kop": [0.6, -0.4], "knik": -0.22, "voetv": [4.2, 1.2, 0.5, 1.6], "voetd": [-4.2, 1.6, -0.9, 0.4], "ver": [-1.6, -1.6, 1.6, -2.4, -3.6, 1.8], "dicht": [1.8, -1.6, 1.6, 4.0, -0.8, 0.8], "staart": "ren", "oor": [0.30, 0.45]},
	"loopM": {"schuin": 0.34, "heup": [-0.6, 6.0], "op": 0.9, "kop": [0.5, 0.1], "knik": -0.18, "voetv": [0.6, 1.5, -0.2, 2.0], "voetd": [-0.6, 0.0, 0.0, 1.2], "staart": "ren2", "oor": [0.30, 0.25]},
	"loopB": {"schuin": 0.40, "heup": [-0.6, 5.4], "kop": [0.6, -0.4], "knik": -0.22, "voetv": [-4.2, 1.6, -0.9, 0.4], "voetd": [4.0, 1.2, 0.5, 1.6], "ver": [1.8, -1.6, 1.4, 4.0, -0.8, 0.6], "dicht": [-1.6, -1.6, 1.8, -2.4, -3.6, 2.0], "staart": "ren", "oor": [0.30, 0.45]},
	"hap1": {"heup": [-1.0, 5.2], "schuin": 0.18, "kop": [0.5, -0.6], "knik": 0.16, "ver": [2.2, -1.4, 0.8, 5.0, 0.2, -1.5], "dicht": [2.0, -1.4, 1.0, 4.8, 0.2, -1.1], "eikel": "mond", "staart": "wip"},
	"hap2": {"heup": [-1.0, 5.0], "schuin": 0.20, "kop": [0.6, -1.1], "knik": 0.24, "ver": [2.2, -1.2, 0.8, 5.0, 0.0, -1.5], "dicht": [2.0, -1.2, 1.0, 4.8, 0.0, -1.1], "eikel": "mond", "staart": "wap", "oor": [0.32, 0.0]},
	"slaaptA": {"stand": "lig"}, "slaaptB": {"stand": "lig", "adem": 0.6},
	"graaftA": {"heup": [-3.4, 8.4], "schuin": 1.30, "kop": [1.2, -1.0], "knik": -0.62, "ver": [1.6, -3.4, 0.6, 5.0, -4.6, 0.2], "dicht": [-0.8, -3.6, 1.2, -0.6, -6.4, 1.6], "voetv": [-1.6, 0.0, 0.0, 2.0], "voetd": [-3.8, 0.0, 0.0, 2.0], "staart": "graaf", "aarde": 1, "oor": [0.45, 0.55]},
	"graaftB": {"heup": [-3.4, 9.0], "schuin": 1.38, "kop": [1.2, -1.4], "knik": -0.56, "ver": [-0.8, -3.6, 1.0, -0.6, -6.4, 1.2], "dicht": [1.6, -3.4, 0.8, 5.0, -4.6, 0.6], "voetv": [-1.6, 0.0, 0.0, 2.0], "voetd": [-3.8, 0.0, 0.0, 2.0], "staart": "graaf2", "aarde": 2, "oor": [0.30, 0.40]},
	"zoektA": {"kop": [0.1, 0.1], "scheef": 0.16, "draai": 0.12, "knik": 0.10, "ver": [0.8, 1.6, 3.8, 2.0, 6.4, 4.2], "dicht": [-0.4, -2.4, 2.6, 1.6, -4.4, 1.9], "oor": [0.30, 0.1], "staart": "wap"},
	"zoektB": {"kop": [0.0, 0.4], "scheef": -0.12, "draai": -0.40, "ver": [0.8, 1.8, 4.0, 1.6, 7.6, 3.8], "dicht": [-0.4, -2.2, 2.8, 1.8, -3.8, 2.3], "oor": [0.16, -0.1], "staart": "wip"},
	"zoekt_knipper": {"als": "zoektA"}, "zoekt_praatA": {"als": "zoektA", "kop": [0.3, 0.6], "knik": -0.08, "scheef": 0.10}, "zoekt_praatB": {"als": "zoektA", "knik": 0.06},
	"vindtA": {"kop": [0.1, 0.2], "knik": -0.10, "scheef": 0.10, "draai": -0.14, "ver": [1.6, 0.4, 2.8, 4.2, 3.6, 6.0], "dicht": [0.6, -0.8, 2.6, 2.0, 1.0, 3.0], "eikel": "hand", "staart": "wip", "oor": [0.12, -0.1]},
	"vindtB": {"op": 1.6, "kop": [0.1, 0.6], "knik": -0.16, "scheef": 0.04, "draai": -0.14, "ver": [1.4, 1.4, 3.0, 3.4, 5.8, 6.4], "dicht": [0.4, 0.0, 2.8, 1.4, 2.2, 3.4], "voetv": [1.5, 0.0, -0.3, 1.0], "voetd": [-0.6, 0.0, -0.3, 1.0], "eikel": "hand", "staart": "wap", "oor": [0.28, 0.0]},
}

## Waar zijn staart langs gaat, vanaf zijn heup; het vierde getal is hoe dik hij daar is.
const STAARTEN := {
	"rust": [[-2.4, -0.8, 0.0, 1.6], [-7.0, -1.0, 0.4, 2.7], [-10.4, 3.4, 0.6, 4.1], [-10.4, 10.4, 0.4, 4.7], [-8.6, 17.0, 0.2, 4.7], [-9.0, 23.0, 0.0, 4.1], [-13.0, 26.8, 0.0, 3.5], [-18.0, 25.6, 0.0, 2.7], [-20.0, 21.4, 0.0, 1.2]],
	"wip": [[-2.4, -0.8, 0.0, 1.6], [-6.8, -0.8, 0.2, 2.7], [-9.8, 3.8, 0.2, 4.1], [-9.8, 11.0, 0.0, 4.7], [-8.6, 17.8, -0.4, 4.7], [-10.4, 23.6, -0.6, 4.1], [-15.0, 26.0, -0.6, 3.4], [-19.4, 23.4, -0.4, 2.5], [-19.8, 19.0, -0.2, 1.1]],
	"wap": [[-2.4, -0.8, 0.0, 1.6], [-7.2, -1.2, 0.6, 2.7], [-11.2, 2.8, 1.0, 4.1], [-11.6, 9.8, 1.0, 4.7], [-9.4, 16.6, 0.8, 4.7], [-8.0, 22.8, 0.4, 4.1], [-10.8, 27.4, 0.2, 3.5], [-15.6, 28.0, 0.0, 2.6], [-18.8, 24.8, 0.0, 1.2]],
	"hoog": [[-2.4, -0.4, 0.0, 1.8], [-6.0, 1.0, 0.2, 3.0], [-8.2, 6.0, 0.2, 4.4], [-8.8, 13.0, 0.0, 5.2], [-8.8, 20.0, 0.0, 5.2], [-9.0, 26.4, 0.0, 4.2], [-10.4, 32.0, 0.0, 1.2]],
	"sleept": [[-2.4, -0.8, 0.0, 1.6], [-6.4, -2.0, 0.6, 2.8], [-10.2, -1.6, 1.4, 3.6], [-14.2, -1.6, 2.6, 3.7], [-17.8, -2.2, 4.0, 3.0], [-20.2, -3.4, 5.0, 1.4]],
	"ren": [[-2.4, 0.4, 0.0, 1.6], [-6.6, 1.6, 0.2, 2.8], [-11.0, 5.0, 0.2, 3.9], [-14.2, 10.2, 0.2, 4.5], [-15.8, 16.0, 0.0, 4.2], [-19.0, 20.4, 0.0, 3.2], [-23.6, 20.2, 0.0, 1.2]],
	"ren2": [[-2.4, 0.2, 0.0, 1.6], [-6.8, 0.4, 0.2, 2.8], [-11.2, 3.0, 0.2, 3.9], [-14.0, 8.4, 0.2, 4.5], [-14.0, 14.8, 0.0, 4.4], [-16.0, 20.4, 0.0, 3.4], [-20.6, 22.8, 0.0, 2.4], [-24.0, 20.4, 0.0, 1.1]],
	"graaf": [[-2.0, 1.6, 0.0, 1.6], [-4.4, 5.4, 0.0, 2.9], [-4.4, 10.6, 0.0, 4.1], [-3.2, 16.4, 0.0, 4.7], [-3.8, 21.8, 0.0, 4.1], [-7.4, 25.6, 0.0, 3.3], [-12.2, 24.8, 0.0, 2.4], [-14.0, 21.0, 0.0, 1.1]],
	"graaf2": [[-2.0, 1.6, 0.0, 1.6], [-5.0, 5.0, 0.4, 2.9], [-5.6, 10.2, 0.6, 4.1], [-4.0, 16.0, 0.6, 4.7], [-2.8, 21.6, 0.4, 4.1], [-5.4, 26.4, 0.2, 3.3], [-10.2, 27.0, 0.0, 2.4], [-13.2, 24.0, 0.0, 1.1]],
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#BE5B31"), "d": Color("#93402A"), "e": Color("#F2B49A"), "l": Color("#FFF0D8"), "t": Color("#93402A")},
		"loop": [1.9, 0.60, 3.6],
		"staat": "twee",
		"plek": "dorpstuin",
		"eigen": {"graaftA": {"oog": 0}, "graaftB": {"oog": 1}, "zoektA": {"oog": 0, "mond": 2}, "zoektB": {"oog": 0}, "zoekt_knipper": {"oog": 3}, "zoekt_praatA": {"mond": 3}, "zoekt_praatB": {}, "vindtA": {"oog": 1, "mond": 3}, "vindtB": {"oog": 1, "mond": 3}, "kwispelA": {}, "kwispelB": {}},
		"ook": {"graaft": "graaftA", "zoekt": "zoektA", "vindt": "vindtA"},
	}

func _begin(naam: String) -> Dictionary:
	var d: Dictionary = DOE.get(naam, {})
	var s: Dictionary = STIL.merged(d if not d.has("als") else (DOE[d["als"]] as Dictionary).merged(d, true), true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB", "vindtA", "vindtB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

static func _v(l: Array, van: int, kant: float) -> Vector3: return Vector3(l[van], l[van + 1], l[van + 2] * kant)

func model() -> void:
	var s := doet
	if s["stand"] == "lig": return _ligt(s)
	var heup := Vector3(s["heup"][0], s["heup"][1] + s["op"], 0)
	var lijf := _stelsel(heup, s["schuin"], 0.18 if not achter else 0.0, s["zij"])
	_staart(heup, STAARTEN[s["staart"]], s["bol"])
	for kant: float in [-1.0, 1.0]: _been(heup, kant, s)
	_romp(lijf)
	_zakken(lijf)
	var hand := Vector3.ZERO
	for kant: float in [-1.0, 1.0]:
		var a: Array = s["ver"] if kant < 0.0 else s["dicht"]
		_arm(lijf * Vector3(0.5, 5.9, kant * 2.9), _v(a, 0, kant), _v(a, 3, kant), "arm%d" % kant)
		if kant == (1.0 if achter else -1.0): hand = lijf * Vector3(0.5, 5.9, kant * 2.9) + _v(a, 3, kant)
	var nek: Vector3 = lijf * Vector3(0.6, 7.2, 0)
	var kop: Vector3 = nek + Vector3(1.0, 4.6, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop += Vector3(-0.8, -0.6, 0)
	kop.y = maxf(kop.y, 5.2)
	_T = Transform3D.IDENTITY
	_staf(lijf * Vector3(0.3, 6.0, 0), kop + Vector3(-0.8, -1.8, 0), 2.7, 2.8, C["b"], "lijf", 1.5)
	var knik: float = s["knik"] if not (achter and int(s["aarde"]) > 0) else 0.0
	var t := _stelsel(kop, knik + float(s["schuin"]) * 0.22, (0.46 if not achter else -0.34) + s["draai"] * (1.0 if not achter else -1.0), s["scheef"])
	_kop(t, s)
	_T = Transform3D.IDENTITY
	if s["eikel"] == "hand":                       # recht omhoog, en het puntje naar boven
		_eikel(hand + Vector3(0.4, 3.0, -0.4 if not achter else 0.4), 2.7, Vector3(0.5, 1.2, -0.3) if not achter else Vector3(-0.3, 1.2, 0.5))
		_wijs("fonkel", hand + Vector3(2.0, 7.4, -2.4))
	elif s["eikel"] == "mond": _eikel(t * Vector3(6.8, -4.2, 0), 2.0, Vector3(0.9, 0.5, 0.5))
	if int(s["aarde"]) > 0: _aarde(int(s["aarde"]))
	_T = lijf
	_wijs("rug", Vector3(-3.2, 5.0, 0))
	_ruim.assign([Vector3(-16, 30, 0), Vector3(12, 0, 0)])

func _romp(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 4.6, 0), Vector3(3.5, 4.0, 3.5), C["b"], "lijf")
	_kleur(Vector3(3.5, 4.8, 0), Vector3(3.0, 4.4, 2.7), C["l"], "lijf")
	# zijn tuinbroek: een bol om zijn billen, en een lap op zijn buik
	_bol(Vector3(-0.1, 0.0, 0), Vector3(4.3, 3.9, 4.3), BROEK, "broek")
	_bol(Vector3(0.3, 2.4, 0), Vector3(4.1, 2.6, 4.0), BROEK, "broek", 1.6)
	_doos(Vector3(3.2, 4.5, 0), Vector3(0.9, 2.1, 2.1), BROEK, "broek", 0.7, Vector3(0, 0, 0.16))
	_kleur(Vector3(4.2, 4.3, 0), Vector3(1.6, 0.9, 1.2), ZAK, "broek")
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(3.5, 6.2, kant * 1.7), Vector3(1.0, 8.3, kant * 2.2), 0.55, 0.55, BROEK_D, "band", 0.2)
		_staf(Vector3(1.0, 8.3, kant * 2.2), Vector3(-2.6, 7.0, kant * 0.9), 0.55, 0.55, BROEK_D, "band", 0.2)
		_staf(Vector3(-2.6, 7.0, kant * 0.9), Vector3(-3.7, 3.4, -kant * 1.4), 0.55, 0.55, BROEK_D, "band", 0.2)      # op zijn rug gaan ze over elkaar
		_wijs("knoop%d" % kant, Vector3(4.3, 6.2, kant * 1.6))

## Zijn zakken puilen uit: twee eikels aan de ene kant, en aan de andere een draadje waar iets aan zit.
func _zakken(t: Transform3D) -> void:
	for kant: float in [-1.0, 1.0]:
		_T = t * Transform3D(Basis(Vector3.UP, -kant * 0.35), Vector3(0.8, 0.1, kant * 4.7))
		_bol(Vector3(0, -0.3, 0), Vector3(3.0, 2.9, 2.3), ZAK, "zak%d" % kant)
		_kleur(Vector3(0, 2.3, 0), Vector3(3.6, 0.72, 3.0), BROEK_D, "zak%d" % kant)
		if kant > 0.0:
			_noot(Vector3(0.7, 4.2, 0.9), 2.1, "noot1", true)
			_noot(Vector3(-2.2, 3.1, 0.1), 1.6, "noot2")
		else:
			_noot(Vector3(0.7, 4.0, -0.6), 2.0, "noot3", true)
			_staf(Vector3(-1.4, 2.4, -0.4), Vector3(-1.8, 1.0, -2.0), 0.40, 0.36, STIK, "draad", 0.2)
			_staf(Vector3(-1.8, 1.0, -2.0), Vector3(-1.2, -1.8, -2.1), 0.36, 0.36, STIK, "draad", 0.2)

func _noot(m: Vector3, r: float, g: String, dop := false) -> void:
	_bol(m, Vector3(r, r * 1.1, r), EIKEL, g)
	if not dop: return _staf(m, m + Vector3(0.1, r * 1.5, 0), r * 0.5, r * 0.18, EIKEL, g, 0.4)        # deze zit met zijn puntje naar boven
	_bol(m + Vector3(0, r * 0.80, 0), Vector3(r * 1.06, r * 0.44, r * 1.06), DOP, g + "dop")
	_staf(m + Vector3(0, r * 1.0, 0), m + Vector3(0.3, r * 1.75, 0), 0.45, 0.36, DOP, g + "dop", 0.2)

## Een eikel in zijn poten. `punt` = de kant waar het puntje heen wijst; het hoedje zit aan de andere kant.
func _eikel(m: Vector3, r: float, punt: Vector3) -> void:
	punt = punt.normalized()
	_T = Transform3D.IDENTITY
	_staf(m - punt * r * 0.25, m + punt * r * 0.35, r * 0.95, r * 0.86, EIKEL, "eikel")
	_staf(m + punt * r * 0.8, m + punt * r * 1.5, r * 0.45, r * 0.16, EIKEL, "eikel", 0.4)
	_staf(m - punt * r * 0.62, m - punt * r * 0.74, r * 1.10, r * 0.95, DOP, "dop")
	_staf(m - punt * r * 1.4, m - punt * r * 2.1, 0.45, 0.38, DOP, "dop", 0.2)

func _been(heup: Vector3, kant: float, s: Dictionary) -> void:
	var g := "been%d" % kant
	var q: Array = s["voetv"] if kant < 0.0 else s["voetd"]
	_T = Transform3D.IDENTITY
	var h := heup + Vector3(0.2, -1.2, kant * 2.0)
	if s["stand"] == "zit":
		_staf(h, Vector3(3.2, 2.6, kant * 3.4), 2.5, 2.1, BROEK, "broek", 1.0)
		_voet(_stelsel(Vector3(5.2, 1.7, kant * 3.7), -0.95, -0.20 * kant), g)
		return
	var enkel := Vector3(q[0], 1.2 + q[1] + s["op"], kant * 2.3)
	var knie := (h + enkel) * 0.5 + Vector3(q[3], 0.4, kant * 0.4)
	_staf(h, knie, 2.6, 2.1, BROEK, "broek", 1.0)
	_staf(knie, enkel + Vector3(0, 0.6, 0), 1.7, 1.2, C["b"], g, 0.6)
	_voet(_stelsel(enkel, -q[2], -0.16 * kant), g)

func _voet(t: Transform3D, g: String) -> void:
	_T = t
	_staf(Vector3(-0.8, 0.0, 0), Vector3(3.0, -0.05, 0), 1.2, 1.5, C["d"], g, 0.5)
	_T = Transform3D.IDENTITY

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	_T = Transform3D.IDENTITY
	e = s + e
	h = s + h
	h.y = maxf(h.y, 1.0)
	_staf(s, e, 1.45, 1.2, C["b"], g)
	_staf(e, h, 1.2, 1.0, C["b"], g, 0.5)
	_bol(h + (h - e).normalized() * 0.4, Vector3.ONE * 1.45, C["d"], g, 0.3)

# ------------------------------------------------------------------------------ zijn staart

## Groter dan hijzelf: donker rossig in het midden, lichte pluis langs de randen, met plukjes die uitsteken.
func _staart(van: Vector3, weg: Array, bol: float) -> void:
	_T = Transform3D.IDENTITY
	var n := weg.size() - 1
	var kijk := (Vector3(-1, 1, 1) if achter else Vector3(1, 1, 1)).normalized()
	var was := van + Vector3(weg[0][0], weg[0][1], weg[0][2])
	var wasr: float = weg[0][3]
	const STAP := 13
	for i in STAP:
		var t := (i + 1.0) / STAP * n
		var a := mini(int(t), n - 1)
		var f := t - a
		var p0: Array = weg[maxi(a - 1, 0)]
		var p1: Array = weg[a]
		var p2: Array = weg[a + 1]
		var p3: Array = weg[mini(a + 2, n)]
		var nu := van + Vector3(p1[0], p1[1], p1[2]).cubic_interpolate(Vector3(p2[0], p2[1], p2[2]), Vector3(p0[0], p0[1], p0[2]), Vector3(p3[0], p3[1], p3[2]), f)
		var r := lerpf(p1[3], p2[3], f) * bol
		nu.y = maxf(nu.y, r * 0.86)
		_staf(was, nu, wasr, r, LICHT, "staart", 1.2)
		var langs := (nu - was).normalized()
		var dwars := langs.cross(kijk).normalized()
		if i < STAP - 3: _kleur(nu + kijk * r * 0.95, Vector3.ONE * r * (0.80 if i < 3 else 0.66 - maxf(i - STAP + 6, 0.0) * 0.10), C["b"], "staart")
		if i > 1 and i < STAP - 2:
			for kant: float in [-1.0, 1.0]:                                                          # plukjes die met de haren mee naar de punt wijzen
				if (i + (0 if kant > 0.0 else 1)) % 2 == 0: continue
				var voet := nu + dwars * kant * r * 0.56
				_staf(voet, voet + dwars * kant * (r * 0.44 + 0.9) + langs * (2.6 + r * 0.35), 2.1, 0.45, LICHT, "staart", 1.0)
		was = nu
		wasr = r

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 0.4, 0), Vector3(4.9, 4.7, 5.0), C["b"], "kop")
	var bolwang := 0.9 if s["eikel"] == "mond" else 0.0
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.7, -1.9, kant * 2.6), Vector3(3.4 + bolwang * 0.4, 2.8 + bolwang * 0.4, 3.0 + bolwang), C["b"], "kop", 2.0)
	_bol(Vector3(4.5, -1.5, 0), Vector3(2.4, 2.0, 2.3), C["l"], "kop", 1.0)
	if int(p["mond"]) in [3, 4]: _bol(Vector3(4.0, -3.2, 0), Vector3(1.9, 1.4, 1.8), C["l"], "kop", 0.8)
	_kleur(Vector3(3.8, -3.4, 0), Vector3(4.6, 2.9, 5.2), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _oor(kant, s)
	_staf(Vector3(1.4, 4.5, 0.2), Vector3(0.2, 6.6, 0.9), 0.95, 0.30, C["d"], "kop", 0.5)          # een plukje tussen zijn oren
	_staf(Vector3(1.2, 4.5, -0.5), Vector3(-0.8, 6.0, -0.9), 0.85, 0.30, C["d"], "kop", 0.5)
	_wijs("oog_ver", Vector3(4.1, 1.5, -2.8 if int(p["oog"]) != 4 else -2.4))
	_wijs("oog", Vector3(4.0, 1.5, 3.0))
	_wijs("neus", Vector3(6.6, -0.5, 0))
	_wijs("bek", Vector3(6.3, -2.2, 0))
	_wijs("wang", Vector3(3.7, -1.3, 4.4))
	_wijs("wang_ver", Vector3(4.1, -1.3, -4.1))

## Een spits oor met een roze hart, en bovenop een pluimpje dat langer is dan het oor zelf.
func _oor(kant: float, s: Dictionary) -> void:
	var g := "oor%d" % kant
	var b := float(s["oor"][0])
	var w := Vector3(-0.12 - float(s["oor"][1]), 1.0, kant * (b + 0.12)).normalized()
	if b > 0.8: w = Vector3(-0.25, 0.10, kant).normalized()                                       # sip: plat opzij
	var voet := Vector3(-0.3, 3.5, kant * 3.0)
	var dwars := Vector3(0.45, 0, 1.0) if not achter else Vector3(-0.45, 0, 1.0)
	_blad(voet + w * 2.2, w, dwars, Vector3(3.4, 2.0, 1.1), C["b"], g, 0.0)
	if not achter: _kleur(voet + w * 2.0 + Vector3(1.1, 0, 0.5), Vector3(1.5, 2.2, 1.2), C["e"], g)
	if s.has("slaapt") and kant > 0.0 and not achter: return                                       # dit oor ligt onder zijn staart
	var top := voet + w * 4.6
	_staf(top, top + w * 3.2 + Vector3(-0.6, 0, 0), 1.0, 0.30, PLUIM, g, 0.5)
	_staf(top, top + w * 2.2 + Vector3(0.9, 0, kant * 0.5), 0.8, 0.26, PLUIM, g, 0.4)

# ------------------------------------------------------------------------------ graven en slapen

## Wat hij uit de grond haalt: een kuil voor hem, kluiten door de lucht, en een hoopje achter hem.
func _aarde(beeld: int) -> void:
	_T = Transform3D.IDENTITY
	_bol(Vector3(7.2, 0.0, 0.2), Vector3(5.2, 0.9, 4.8), AARDE, "kuil")
	_kleur(Vector3(7.2, 0.9, 0.2), Vector3(3.8, 1.0, 3.4), AARDE_D, "kuil")
	_bol(Vector3(-14.0, 0.2, 2.0), Vector3(4.4, 2.6, 3.8), AARDE, "hoop")
	_bol(Vector3(-11.6, 0.2, 4.2), Vector3(2.4, 1.5, 2.2), AARDE, "hoop", 1.0)
	_kleur(Vector3(-13.4, 2.2, 3.0), Vector3(1.8, 1.2, 1.4), AARDE_D, "hoop")
	var kluiten: Array = [[-6.6, 3.6, 5.2, 1.5], [-10.4, 7.4, 4.8, 1.2], [-14.8, 9.6, 3.4, 1.35], [-18.2, 6.6, 3.2, 0.95], [-9.2, 4.2, 2.6, 0.9]] if beeld == 1 else [[-8.2, 5.6, 5.0, 1.3], [-12.4, 9.4, 4.4, 1.45], [-17.0, 8.6, 3.6, 1.0], [-6.0, 2.2, 5.4, 1.0], [-19.0, 4.2, 2.6, 1.1]]
	for i in kluiten.size():
		var q: Array = kluiten[i]
		_bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.85, q[3]), AARDE if i % 2 else AARDE_D, "kluit%d" % i)

## Hij slaapt opgerold, met zijn staart als deken.
func _ligt(s: Dictionary) -> void:
	var adem: float = s.get("adem", 0.0)
	_T = Transform3D.IDENTITY
	_bol(Vector3(-2.2, 3.8 + adem * 0.4, 0), Vector3(5.6, 4.0 + adem, 4.6), C["b"], "lijf")
	_bol(Vector3(-4.0, 3.4 + adem * 0.3, 0), Vector3(4.4, 3.8 + adem * 0.7, 4.9), BROEK, "broek")
	_wijs("rug", Vector3(-3, 7.6, 0))
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(1.6, 2.0, kant * 2.6), Vector3(6.6, 1.1, kant * 2.8), 1.4, 1.1, C["b"], "arm%d" % kant)
		_bol(Vector3(7.4, 1.1, kant * 2.9), Vector3(1.6, 1.1, 1.4), C["d"], "arm%d" % kant, 0.3)
		_voet(_stelsel(Vector3(-1.6, 1.3, kant * 5.2), 0.0, -0.10 * kant), "been%d" % kant)
	_kop(_stelsel(Vector3(5.0, 5.0 + adem * 0.25, 0), 0.10, 0.5 if not achter else -0.34, 0.06), {"oor": [0.62, 0.45], "eikel": "", "slaapt": true})
	# de staart: van achteren omhoog, over zijn rug, en het puntje voor zijn neus
	_staart(Vector3.ZERO, [[-7.4, 3.0, 0.0, 1.8], [-11.2, 4.4, 1.2, 3.0], [-11.0, 9.4 + adem, 1.8, 3.9], [-5.6, 11.4 + adem, 1.8, 4.1], [-0.4, 9.6 + adem, 3.6, 3.7], [1.0, 5.6 + adem * 0.5, 6.8, 2.9], [4.2, 2.2, 8.4, 1.5]] if not achter else
		[[-7.4, 3.0, 0.0, 1.8], [-11.4, 4.4, 1.0, 3.0], [-11.4, 9.4 + adem, 1.0, 3.9], [-6.4, 12.2 + adem, 0.6, 4.1], [-1.2, 11.2 + adem, 1.4, 3.6], [1.6, 9.0 + adem * 0.5, 3.6, 2.6], [3.6, 6.4, 5.6, 1.3]], 1.0)
	_ruim.assign([Vector3(-16, 20, 0)])

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mwwm", "mttm", ".mm."], 2: [".ll.", "l..l"], 3: ["mwwm", "mwwm", "mttm", ".mm."], 4: ["mwwm", "mttm", ".tt.", ".tt."]}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#3C2724"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": huid, "d": huid.darkened(0.16), "r": Color("#F0936F"), "b": huid.darkened(0.45), "N": Color("#6E3A36"), "n": Color("#A8645A"), "l": Color("#8A5548"), "m": MOND, "t": TONG, "g": STIK}
	for kant in [-1, 1]:
		if _punt.has("knoop%d" % kant): _erop(img, z, "knoop%d" % kant, ["gg", "gg"] if kant > 0 else ["g", "g"], K, o, spiegel)
	if oog != 4:
		_erop(img, z, "wang", ["rrr", "rrr"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog == 2:                                  # sip: wenkbrauwen die naar buiten afhangen
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	if doet.get("eikel", "") != "mond": _rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [3, 4] else 0))
	_erop(img, z, "neus", ["nNN", ".N."], K, o, spiegel)
	if _punt.has("fonkel"): _erop(img, z, "fonkel", ["..w..", "..w..", "wwwww", "..w..", "..w.."], K, o, spiegel, Vector2i.ZERO, true)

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
