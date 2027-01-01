# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## HERT, voor alle spellen: lang en verlegen. Hij staat op vier dunne poten met zijn voorste hoefje naar binnen, en zijn gewei lijkt op takken: er groeien blaadjes aan, en er hangt van alles in wat hij onderweg heeft
## meegenomen en niet durfde terug te geven: een sjaal, een vogelhuisje en een sleutel. Die dingen hangen echt: ze zwaaien mee met wat hij doet, en als hij buigt hangen ze vlak voor je neus.
##   buigt (A en B)     een poot naar voren, door een knie, en zijn kop omlaag: je kunt bij zijn gewei
##   laag               zo blijft hij staan, met zijn gewei vlak voor je: dan kun je er iets uit halen. Ook laag_praatA, laag_praatB en laag_knipper
##   bloost (A en B)    hij kijkt weg, zijn wangen worden rood, en zijn hoefje krabt over de grond
##   kwispel (A en B)   zijn oor en zijn staartje gaan, en alles in zijn gewei zwaait
## Waar zijn sleutel, sjaal en huisje in elke houding hangen staat als `anker` in hert.json ("sleutel", "sjaal", "huisje"). Zonder die spullen: hert@kaal.gd. Is er maar een ding weg, maak dan net zo'n bestandje en zet in
## `hangt` wat er nog hangt.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel. Alles wat een houding anders maakt staat in DOE.

const HOEF := Color("#4E3B3A")
const TAK := Color("#9C8068")
const TAK_L := Color("#DCCBAA")
const BLAD := Color("#7FB069")
const BLAD_D := Color("#5E9455")
const SJAAL := Color("#D9574C")
const SJAAL_L := Color("#F2937A")             ## de strepen: geen wit, dan is het een zuurstok
const HOUT := Color("#EDC78C")
const HOUT_D := Color("#B98A52")
const DAK := Color("#4C8C9C")
const GAT := Color("#4A3632")
const GOUD := Color("#F3C34F")
const GOUD_D := Color("#C78F32")
const TOUW := Color("#8A6E58")

## op: van de vloer; heup en borst: [vooruit, omhoog] erbij; kop: [vooruit, omhoog, opzij] erbij; knik (+ = snuit omlaag), draai (+ = naar je toe) en scheef van de kop; oor: [omhoog, naar voren];
## p0 tot p3: waar zijn hoeven staan [vooruit, omhoog, opzij] (0 en 1 achter, 2 en 3 voor; even = ver weg); k2 en k3: de knie van een poot die iets doet; los: welke poot los van de grond iets doet;
## staart: [achteruit, omhoog]; zwaai: waar alles in zijn gewei heen zwaait [vooruit, opzij], en hoe hoog het opwipt.
const STIL := {"op": 0.0, "heup": [0.0, 0.0], "borst": [0.0, 0.0], "kop": [0.0, 0.0, 0.0], "knik": 0.08, "draai": 0.0, "scheef": 0.07, "oor": [0.05, 0.05],
	"p0": [-8.6, 0.0, -2.6], "p1": [-7.2, 0.0, 2.8], "p2": [4.6, 0.0, -1.5], "p3": [3.0, 0.0, 2.5], "los": [], "k2": [0, 0, 0], "k3": [0, 0, 0], "staart": [-1.9, -2.6], "zwaai": [0.0, 0.0, 0.0], "stand": "op", "bloos": 0, "stijf": false}
const DOE := {
	"kijk": {"kop": [-0.8, 1.0, 0.6], "knik": -0.02, "draai": -0.42, "scheef": -0.08, "oor": [0.35, 0.25], "zwaai": [-0.5, 0.8, 0.0]},
	"kwispelA": {"scheef": 0.16, "oor": [0.40, 0.10], "staart": [-2.2, 1.4], "zwaai": [0.3, 1.8, 0.0]}, "kwispelB": {"scheef": -0.06, "oor": [-0.12, 0.0], "staart": [-2.6, -0.6], "zwaai": [-0.3, -1.8, 0.0]},
	"praatA": {"kop": [0.5, 0.7, 0.0], "knik": -0.04, "oor": [0.20, 0.10], "zwaai": [0.6, 0.0, 0.0]}, "praatB": {"kop": [0.2, -0.5, 0.0], "knik": 0.14, "zwaai": [-0.4, 0.3, 0.0]},
	"blijA": {"kop": [0.0, 0.5, 0.0], "knik": -0.06, "scheef": 0.14, "oor": [0.35, 0.10], "los": [2], "k2": [7.0, 12.2, -1.8], "p2": [5.6, 6.0, -1.8], "staart": [-2.0, 1.6], "zwaai": [0.0, 1.2, 0.0]},
	"blijB": {"op": 1.6, "kop": [0.0, 0.8, 0.0], "knik": -0.08, "scheef": -0.06, "oor": [0.05, 0.10], "los": [2], "k2": [7.0, 13.4, -1.8], "p2": [5.0, 8.0, -1.8], "staart": [-2.4, 2.2], "zwaai": [0.0, -1.2, 0.8]},
	"juichA": {"op": 6.0, "borst": [0.0, 1.2], "kop": [-0.4, 1.0, 0.0], "knik": -0.16, "scheef": 0.0, "oor": [0.45, 0.0], "p0": [-10.4, 0.6, -2.8], "p1": [-9.6, 0.0, 3.2], "p2": [6.4, 0.8, -2.2], "p3": [5.6, 0.0, 3.2], "stijf": true, "staart": [-1.6, 3.0], "zwaai": [0.4, 2.0, 2.6]},
	"juichB": {"heup": [0.2, -1.4], "borst": [0.2, -1.0], "kop": [0.2, 0.4, 0.0], "knik": -0.06, "scheef": 0.08, "oor": [0.15, 0.0], "p0": [-9.8, 0.0, -2.8], "p1": [-8.8, 0.0, 3.2], "p2": [6.0, 0.0, -2.4], "p3": [5.0, 0.0, 3.2], "staart": [-2.0, 2.4], "zwaai": [-0.4, -1.6, 0.0]},
	"schrikA": {"op": 3.0, "borst": [-0.4, 1.4], "kop": [-2.0, 2.2, 0.0], "knik": -0.14, "scheef": -0.04, "oor": [0.70, 0.35], "p0": [-9.8, 0.0, -4.0], "p1": [-8.6, 0.0, 4.2], "p2": [7.2, 0.6, -3.8], "p3": [6.2, 0.0, 4.4], "stijf": true, "staart": [-1.2, 3.2], "zwaai": [1.4, 2.4, 3.4]},
	"schrikB": {"borst": [-0.3, 0.8], "kop": [-1.6, 1.4, 0.0], "knik": -0.08, "scheef": -0.04, "oor": [0.60, 0.35], "p0": [-9.8, 0.0, -4.0], "p1": [-8.6, 0.0, 4.2], "p2": [7.0, 0.0, -3.8], "p3": [6.0, 0.0, 4.4], "stijf": true, "staart": [-1.4, 2.8], "zwaai": [-0.8, -1.8, 0.8]},
	"sip": {"borst": [0.2, -0.8], "kop": [4.0, -13.0, 0.0], "knik": 0.44, "scheef": 0.08, "oor": [-0.62, -0.10], "staart": [-1.4, -3.2], "zwaai": [0.3, 0.0, 0.0]},
	"wijs": {"kop": [0.0, 0.5, 0.4], "knik": 0.0, "scheef": 0.10, "oor": [0.30, 0.25], "los": [2], "k2": [9.4, 16.0, -3.0], "p2": [15.4, 17.0, -3.4], "zwaai": [-0.4, 0.4, 0.0]},
	"wuifA": {"kop": [-0.6, 0.4, 0.6], "scheef": 0.14, "oor": [0.30, 0.1], "los": [2], "k2": [8.4, 17.4, -5.0], "p2": [9.6, 24.2, -7.6], "zwaai": [0.2, 1.4, 0.0]}, "wuifB": {"kop": [-0.6, 0.4, 0.6], "scheef": 0.02, "oor": [0.10, 0.1], "los": [2], "k2": [8.6, 16.8, -5.0], "p2": [13.2, 22.4, -7.8], "zwaai": [0.2, -1.4, 0.0]},
	"loopA": {"kop": [0.8, -0.2, 0.0], "p0": [-4.6, 0.0, -2.6], "p1": [-11.0, 1.4, 2.8], "p2": [0.6, 0.8, -2.2], "p3": [7.8, 0.4, 2.5], "zwaai": [-1.2, 0.4, 0.0], "staart": [-2.4, -1.6]},
	"loopM": {"op": 0.5, "kop": [0.4, 0.5, 0.0], "p0": [-7.8, 0.0, -2.6], "p1": [-7.0, 2.4, 2.8], "p2": [4.8, 2.8, -2.2], "p3": [3.4, 0.0, 2.5], "zwaai": [0.3, 0.0, 0.0], "staart": [-2.2, -2.4]},
	"loopB": {"kop": [0.8, -0.2, 0.0], "p0": [-11.0, 1.4, -2.6], "p1": [-4.6, 0.0, 2.8], "p2": [7.8, 0.4, -2.2], "p3": [0.6, 0.8, 2.5], "zwaai": [1.2, -0.4, 0.0], "staart": [-2.4, -1.2]},
	"hap1": {"borst": [0.4, -2.4], "kop": [6.4, -24.0, 0.0], "knik": 0.50, "scheef": 0.0, "oor": [0.10, -0.2], "p2": [8.2, 0.0, -3.4], "p3": [2.2, 0.0, 3.2], "zwaai": [0.6, 0.0, 0.0]},
	"hap2": {"borst": [0.5, -3.0], "kop": [6.2, -26.6, 0.0], "knik": 0.60, "scheef": 0.06, "oor": [-0.15, -0.2], "p2": [8.2, 0.0, -3.4], "p3": [2.2, 0.0, 3.2], "zwaai": [-0.6, 0.6, 0.0]},
	"zit": {"stand": "lig", "scheef": 0.07}, "slaaptA": {"stand": "slaap"}, "slaaptB": {"stand": "slaap", "adem": 0.6},
	"buigtA": {"heup": [0.0, 0.0], "borst": [0.6, -5.0], "kop": [5.8, -18.0, 0.0], "knik": 0.52, "scheef": 0.0, "oor": [-0.05, -0.1], "p3": [12.4, 0.0, 2.6], "p2": [1.8, 0.4, -2.4], "knie2": [6.4, 5.0, -2.6], "zwaai": [0.9, 0.0, 0.0], "staart": [-2.2, 0.6]},
	"buigtB": {"heup": [0.0, 0.4], "borst": [1.0, -7.2], "kop": [6.4, -21.6, 0.0], "knik": 0.66, "scheef": 0.0, "oor": [-0.20, -0.1], "p3": [13.6, 0.0, 2.6], "p2": [1.4, 0.4, -2.4], "knie2": [6.8, 2.4, -2.6], "zwaai": [-0.5, 0.0, 0.0], "staart": [-2.4, 1.6]},
	"laag": {"borst": [0.8, -6.2], "kop": [6.0, -19.6, 0.0], "knik": 0.50, "scheef": 0.06, "oor": [0.05, 0.05], "p3": [13.0, 0.0, 2.6], "p2": [1.6, 0.4, -2.4], "knie2": [6.6, 3.6, -2.6], "staart": [-2.2, 0.8]},
	"laag_knipper": {"als": "laag"}, "laag_praatA": {"als": "laag", "knik": 0.40, "kop": [6.2, -19.0, 0.0], "zwaai": [0.5, 0.0, 0.0]}, "laag_praatB": {"als": "laag", "knik": 0.52, "zwaai": [-0.3, 0.2, 0.0]},
	"bloostA": {"kop": [0.6, -5.0, 1.6], "knik": 0.34, "draai": -0.30, "scheef": 0.24, "oor": [-0.30, 0.05], "p2": [6.6, 0.0, -0.4], "bloos": 1, "zwaai": [0.2, 0.9, 0.0]},
	"bloostB": {"kop": [0.5, -5.6, 1.8], "knik": 0.38, "draai": -0.20, "scheef": 0.28, "oor": [-0.45, 0.05], "p2": [3.8, 0.0, -0.2], "bloos": 1, "zwaai": [-0.2, -0.9, 0.0]},
}

func _init(_pak := "") -> void:
	groot = 0.97
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#C48A5E"), "d": Color("#936043"), "e": Color("#F3C0AC"), "l": Color("#FFF3DF"), "t": HOEF},
		"loop": [1.5, 0.34, 2.0],
		"staat": "twee",
		"plek": "dorpstuin",
		"eigen": {"buigtA": {"oog": 0}, "buigtB": {"oog": 3}, "laag": {}, "laag_knipper": {"oog": 3}, "laag_praatA": {"mond": 3}, "laag_praatB": {}, "bloostA": {"oog": -1}, "bloostB": {"oog": 3}, "kwispelA": {}, "kwispelB": {}},
		"ook": {"buigt": "buigtA", "bloost": "bloostA"},
	}

func _begin(naam: String) -> Dictionary:
	var d: Dictionary = DOE.get(naam, {})
	return STIL.merged(d if not d.has("als") else (DOE[d["als"]] as Dictionary).merged(d, true), true)

# ------------------------------------------------------------------------------ het hele dier

var hangt := ["huisje", "sleutel", "sjaal"]      ## wat er in zijn gewei hangt; hert@kaal.gd maakt deze lijst leeg
const ACHTER := -2.0                          ## alles zoveel naar achteren: dan staat hij met kop en gewei samen recht boven zijn voetpunt

func _v(s: Dictionary, k: String) -> Vector3: return Vector3(float(s[k][0]) + ACHTER, s[k][1], s[k][2])

func model() -> void:
	var s := doet
	if s["stand"] in ["lig", "slaap"]: return _ligt(s)
	var op: float = s["op"]
	var heup := Vector3(-6.2 + ACHTER + s["heup"][0], 18.0 + s["heup"][1] + op, 0)
	var borst := Vector3(3.4 + ACHTER + s["borst"][0], 18.2 + s["borst"][1] + op, 0)
	var kop := Vector3(7.2 + ACHTER + s["kop"][0], 35.0 + s["kop"][1] + op, s["kop"][2])
	_romp(heup, borst, kop, s)
	for i in 4: _poot(i, heup, borst, s)
	_staart(heup, s)
	if achter: kop += Vector3(-0.8, -0.4, 0)
	_kop(_stelsel(kop, s["knik"], (0.50 if not achter else -0.30) + s["draai"] * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = Transform3D.IDENTITY
	_wijs("rug", (heup + borst) * 0.5 + Vector3(0, 4.2, 0))
	_ruim.assign([Vector3(-14, 46, 0), Vector3(14, 0, 0)])

func _romp(heup: Vector3, borst: Vector3, kop: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var k: Color = C["b"]
	var langs := (borst - heup).normalized()
	var op := Vector3(-langs.y, langs.x, 0)
	_staf(heup, borst, 3.7, 3.9, k, "lijf")
	_bol(heup + Vector3(-0.6, 0.5, 0), Vector3(4.0, 3.9, 3.9), k, "lijf", 1.4)
	_kleur((heup + borst) * 0.5 - op * 3.6, Vector3(8.0, 1.9, 3.4), C["l"], "lijf", Vector3(0, 0, atan2(langs.y, langs.x)))
	# zijn lange hals, met een lichte keel
	var d := (_stelsel(Vector3.ZERO, s["knik"]) * Vector3(-1.6, -2.4, 0))
	var nek := kop + d
	_staf(borst + langs * 0.8 + op * 0.6, nek, 3.3, 2.5, k, "lijf", 2.0)
	var m := (borst + nek) * 0.5
	var h := (nek - borst).normalized()
	var voor := Vector3(h.y, -h.x, 0)
	_kleur(m + voor * 2.6, Vector3(borst.distance_to(nek) * 0.56, 1.9, 2.0), C["l"], "lijf", Vector3(0, 0, atan2(h.y, h.x)))
	# witte vlekjes op zijn rug en zijn flank
	for q: Array in [[-0.20, 2.9, 2.6, 1.0], [0.14, 2.9, 2.7, 0.9], [0.48, 2.9, 2.7, 1.0], [0.82, 3.0, 2.6, 0.85], [-0.02, 1.0, 3.9, 0.95], [0.32, 1.0, 3.9, 1.0], [0.66, 1.1, 3.8, 0.9], [-0.04, 3.9, 0.2, 0.9], [0.30, 3.9, 0.2, 1.0], [0.64, 3.9, 0.2, 0.9]]:
		_kleur(heup.lerp(borst, q[0]) + op * q[1] + Vector3(0, 0, q[2]), Vector3.ONE * q[3] * 1.05, C["l"], "lijf")

func _staart(heup: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var van := heup + Vector3(-3.8, 1.6, 0)
	var naar := van + Vector3(s["staart"][0], s["staart"][1], 0)
	_staf(van, naar, 1.3, 1.5, C["l"], "staart")
	_bol(naar, Vector3(1.6, 1.7, 1.6), C["l"], "staart", 0.4)
	_kleur(van + Vector3(-0.2, 0.9, 0), Vector3(1.8, 1.4, 1.8), C["d"], "staart")

## Een lange dunne poot met een knokige knie en een donker hoefje.
func _poot(i: int, heup: Vector3, borst: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var voor := i > 1
	var kant := -1.0 if i % 2 == 0 else 1.0
	var g := "poot%d" % i
	var k: Color = C["b"]
	var voet := _v(s, "p%d" % i) + Vector3(0, float(s["op"]), 0)
	var van := (borst + Vector3(0.2, -1.4, kant * 2.2)) if voor else (heup + Vector3(-0.4, -1.0, kant * 2.3))
	if i in s["los"]:                             # wijst, zwaait of trappelt
		var kn := _v(s, "k%d" % i) + Vector3(0, float(s["op"]), 0)
		_staf(van, kn, 1.9, 1.15, k, g)
		_bol(kn, Vector3.ONE * 1.35, k, g, 0.3)
		_staf(kn, voet, 1.05, 0.95, k, g, 0.2)
		return _hoef(voet, (voet - kn).normalized(), g)
	var knie: Vector3
	if s.has("knie%d" % i): knie = _v(s, "knie%d" % i)
	else: knie = van.lerp(voet, 0.50) + (Vector3.ZERO if s["stijf"] else Vector3(0.8 if voor else -1.6, 0.3 if voor else 0.9, 0))
	var enkel := voet + Vector3(-0.3, 2.0, 0)
	if not voor: _staf(van + Vector3(0.2, 0.6, 0), van.lerp(knie, 0.62), 2.9, 1.5, k, g)               # een smalle dij
	else: _staf(van, van.lerp(knie, 0.55), 2.1, 1.35, k, g)
	_staf(van.lerp(knie, 0.5), knie, 1.45, 1.05, k, g, 0.4)
	_bol(knie, Vector3.ONE * 1.32, k, g, 0.3)
	_staf(knie, enkel, 0.98, 0.92, k, g, 0.2)
	_hoef(voet + Vector3(0.1, 1.3, 0), Vector3(0.14, -1, 0).normalized(), g)

func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	_staf(m - r * 0.9, m + r * 0.5, 1.0, 1.32, HOEF, g)
	_bol(m + r * 0.7, Vector3(1.5, 0.8, 1.25) if absf(r.y) > 0.8 else Vector3(1.05, 1.3, 1.2), HOEF, g, 0.2)

## Zitten doet een hert met zijn poten onder zich; slapen ook, met zijn kin op de grond.
func _ligt(s: Dictionary) -> void:
	var slaap: bool = s["stand"] == "slaap"
	var adem: float = s.get("adem", 0.0)
	var heup := Vector3(-6.4 + ACHTER, 5.4 + adem * 0.3, 0)
	var borst := Vector3(3.2 + ACHTER, 5.6 + adem * 0.3, 0)
	var kop := Vector3(6.6 + ACHTER, 21.4, 0) if not slaap else Vector3(9.4 + ACHTER, 5.4 + adem * 0.2, 1.0)
	_romp(heup, borst, kop, s)
	_bol((heup + borst) * 0.5, Vector3(6.4, 4.2 + adem, 4.5 + adem * 0.5), C["b"], "lijf", 1.5)
	_bol(heup + Vector3(1.4, -1.2, 3.2), Vector3(4.6, 3.9, 2.4), C["b"], "bil", 0.6)
	_kleur(heup + Vector3(0.6, 1.4, 5.2), Vector3.ONE, C["l"], "bil")
	_kleur(heup + Vector3(3.2, 0.6, 5.2), Vector3.ONE * 0.95, C["l"], "bil")
	_T = Transform3D.IDENTITY
	for q: Array in [[heup + Vector3(3.4, -3.8, 5.0), heup + Vector3(8.6, -4.2, 5.8), "poot1"], [borst + Vector3(1.0, -3.6, -3.0), borst + Vector3(8.0, -4.2, -3.4), "poot2"], [borst + Vector3(0.6, -3.6, 3.4), borst + Vector3(6.6, -4.2, 4.0), "poot3"]]:
		_staf(q[0], q[1], 1.5, 1.05, C["b"], q[2])
		_hoef((q[1] as Vector3) + Vector3(0.8, 0.0, 0), Vector3(1, 0, 0), q[2])
	_staart(heup, s.merged({"staart": [-2.0, -1.4]}, true))
	_kop(_stelsel(kop, 0.08 if not slaap else 0.26, (0.50 if not achter else -0.30), s["scheef"]), s.merged({"oor": [0.05, 0.05] if not slaap else [-0.25, -0.15]}, true))
	_T = Transform3D.IDENTITY
	_wijs("rug", (heup + borst) * 0.5 + Vector3(0, 4.6, 0))
	_ruim.assign([Vector3(-14, 34, 0), Vector3(14, 0, 0)])

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var k: Color = C["b"]
	_bol(Vector3(0, 0.6, 0), Vector3(4.2, 4.3, 4.3), k, "kop")
	_staf(Vector3(1.4, -0.4, 0), Vector3(5.6, -2.0, 0), 3.5, 2.5, k, "kop", 1.6)
	_bol(Vector3(6.2, -2.3, 0), Vector3(2.3, 2.1, 2.5), C["l"], "kop", 0.8)
	_bol(Vector3(4.6, -3.6 - (0.9 if int(p["mond"]) in [1, 3, 4] else 0.0), 0), Vector3(2.5, 1.5, 2.0), C["l"], "kop", 0.8)
	_kleur(Vector3(4.6, -4.2, 0), Vector3(4.4, 2.1, 4.4), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(2.9, 3.4, kant * 2.6), Vector3(1.5, 0.9, 1.2), C["l"], "kop")          # lichte wenkbrauwen
	for kant: float in [-1.0, 1.0]: _oor(kant, s)
	_wijs("oog_ver", Vector3(3.6, 1.2, -2.8 if int(p["oog"]) != 4 else -2.5))
	_wijs("oog", Vector3(3.4, 1.2, 3.0))
	_wijs("neus", Vector3(8.0, -1.5, 0))
	_wijs("bek", Vector3(7.2, -3.5, 0))
	_wijs("wang", Vector3(3.6, -1.6, 3.7))
	_wijs("wang_ver", Vector3(4.1, -1.6, -3.5))
	_gewei(t, s)

## Oren als grote bladeren, opzij. Hij hoort alles.
func _oor(kant: float, s: Dictionary) -> void:
	var g := "oor%d" % kant
	var w := Vector3(float(s["oor"][1]) - 0.15, s["oor"][0], kant).normalized()
	var voet := Vector3(-0.9, 2.0, kant * 3.4)
	var dwars := w.cross(_T.basis.inverse() * (Vector3(-1, 1, 1) if achter else Vector3(1, 1, 1)))       # met de platte kant naar wie kijkt
	_blad(voet + w * 4.0, w, dwars, Vector3(4.9, 2.4, 0.95), C["b"], g, 0.0)
	if achter: return
	var b := _vlak(w, dwars)
	var plat := b.z if (_T.basis * b.z).dot(Vector3.ONE) > 0.0 else -b.z
	_vlek.append([(_T * Transform3D(b, voet + w * 4.2 + plat * 0.9)).affine_inverse(), Vector3(3.4, 1.45, 1.4), C["e"], g])

# ------------------------------------------------------------------------------ het gewei, en wat erin hangt

## Takken: een hoofdtak die naar buiten en omhoog gaat, met zijtakken, lichte punten, en hier en daar een blaadje.
const TAKKEN := [
	[[-0.8, 3.9, 1.7, 1.30], [-2.0, 8.4, 3.9, 1.15], [-2.2, 13.0, 6.6, 1.00], [-0.8, 18.4, 8.2, 0.50]],
	[[-1.2, 5.6, 2.4, 0.95], [1.8, 7.8, 3.0, 0.80], [2.8, 10.8, 3.0, 0.45]],
	[[-2.0, 9.6, 4.6, 0.95], [-1.6, 13.4, 3.9, 0.80], [-0.4, 16.8, 3.0, 0.45]],
	[[-2.2, 12.2, 6.2, 0.95], [-2.8, 14.0, 9.4, 0.80], [-2.2, 16.6, 11.2, 0.50]],
]

func _gewei(t: Transform3D, s: Dictionary) -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "gewei%d" % kant
		_T = t
		for tak: Array in TAKKEN:
			for i in tak.size() - 1:
				var a: Array = tak[i]
				var b: Array = tak[i + 1]
				_staf(Vector3(a[0], a[1], a[2] * kant), Vector3(b[0], b[1], b[2] * kant), a[3], b[3], TAK, g, 0.5)
			var q: Array = tak[-1]
			_kleur(Vector3(q[0], q[1], q[2] * kant), Vector3.ONE * 1.7, TAK_L, g)
	_T = Transform3D.IDENTITY
	for q: Array in [[1.0, -0.8, 18.6, 8.2, Vector3(0.2, 0.9, 0.9)], [1.0, 2.0, 8.4, 3.0, Vector3(0.9, 0.5, 0.5)], [-1.0, -0.5, 17.0, 3.1, Vector3(0.5, 0.9, 0.6)], [-1.0, -2.4, 15.2, 10.2, Vector3(0.2, 0.9, -0.9)]]:
		var m: Vector3 = t * Vector3(q[1], q[2], q[3] * q[0])
		_blad(m + (q[4] as Vector3).normalized() * 1.7, q[4], Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1), Vector3(2.2, 1.15, 0.5), BLAD if q[1] < 0.0 else BLAD_D, "blaadje%d" % int(q[2] * 10), 0.0)
	var z: Array = s["zwaai"]
	var zw := Vector3(z[0], 0, z[1])
	if "huisje" in hangt: _huisje(t * Vector3(-2.6, 14.5, 9.8), zw, z[2])
	if "sleutel" in hangt: _sleutel(t * Vector3(-2.4, 15.2, -10.6), zw * 1.2, z[2])
	if "sjaal" in hangt: _sjaal(t * Vector3(-2.3, 13.0, -7.2), zw * 0.8, z[2])

func _touw(a: Vector3, b: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(a, b, 0.34, 0.34, TOUW, "touw")

## Een vogelhuisje aan een touwtje: geel hout, een blauw dak, een rond gat en een stokje.
func _huisje(haak: Vector3, zw: Vector3, op: float) -> void:
	var m := haak + Vector3(0, -6.8 + op, 0) + zw
	m.y = maxf(m.y, 4.2)
	_touw(haak, m + Vector3(0, 3.4, 0))
	_T = Transform3D(Basis(Vector3.BACK, zw.x * 0.10) * Basis(Vector3.RIGHT, -zw.z * 0.10) * Basis(Vector3.UP, -PI / 4.0), m)
	_doos(Vector3(0, -0.9, 0), Vector3(1.8, 2.9, 2.2), HOUT, "huisje", 0.25)
	_doos(Vector3(0, 1.7, 0), Vector3(1.8, 1.5, 1.5), HOUT, "huisje", 0.2, Vector3(PI / 4.0, 0, 0))
	for kant: float in [-1.0, 1.0]: _doos(Vector3(0.0, 2.7, kant * 1.55), Vector3(2.1, 0.42, 2.3), DAK, "dak", 0.2, Vector3(kant * 0.80, 0, 0))
	_kleur(Vector3(1.8, -0.2, 0), Vector3(0.7, 1.0, 1.0), GAT, "huisje")
	_staf(Vector3(1.8, -2.2, 0), Vector3(3.4, -2.2, 0), 0.42, 0.42, HOUT_D, "stokje")
	_doos(Vector3(0, -3.9, 0), Vector3(2.2, 0.32, 2.5), HOUT_D, "bodem", 0.2)
	_T = Transform3D.IDENTITY
	_wijs("huisje", m)

## Een gouden sleutel aan een touwtje, met zijn platte kant naar wie kijkt.
func _sleutel(haak: Vector3, zw: Vector3, op: float) -> void:
	var m := haak + Vector3(1.0, -5.0 + op, -1.0) + zw * 0.8
	m.y = maxf(m.y, 6.0)
	_touw(haak, m + Vector3(0, 1.7, 0))
	var opzij := (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1)).normalized()
	var neer := (Vector3(0, -1, 0) + zw * 0.16).normalized()
	_T = Transform3D(Basis(opzij, neer, opzij.cross(neer)), m)
	for i in 8:
		var h := TAU * i / 8.0
		var h2 := TAU * (i + 1) / 8.0
		_staf(Vector3(cos(h), sin(h), 0) * 1.55, Vector3(cos(h2), sin(h2), 0) * 1.55, 0.55, 0.55, GOUD, "sleutel", 0.1)
	_staf(Vector3(0, 1.6, 0), Vector3(0, 6.2, 0), 0.55, 0.55, GOUD, "sleutel", 0.1)
	_staf(Vector3(0, 5.8, 0), Vector3(1.7, 5.8, 0), 0.50, 0.50, GOUD_D, "sleutel", 0.1)
	_staf(Vector3(0, 4.2, 0), Vector3(1.3, 4.2, 0), 0.50, 0.50, GOUD_D, "sleutel", 0.1)
	_T = Transform3D.IDENTITY
	_wijs("sleutel", m + neer * 3.0)

## Een gestreepte sjaal die over een tak hangt: een lange slip en een korte.
func _sjaal(haak: Vector3, zw: Vector3, op: float) -> void:
	var opzij := (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1)).normalized()
	var diep := (Vector3(1, 0, 1) if not achter else Vector3(-1, 0, 1)).normalized()
	for i in 2:
		var g := "sjaal%d" % i
		var lang: float = [16.5, 10.5][i]
		var d := diep * (2.6 if i == 0 else -1.0)
		var a := haak + Vector3(0, 0.7, 0)
		var n := 8 if i == 0 else 6
		var was := a
		for j in n:
			var u := (j + 1.0) / n
			var nu := a + d * minf(u * 3.0, 1.0) + opzij * (1.7 if i == 0 else -1.0) * u + Vector3(0, -lang * u + op * u * 0.9, 0) + zw * u * u * 1.2
			nu.y = maxf(nu.y, 0.6)
			_blad((was + nu) * 0.5, nu - was if was.distance_to(nu) > 0.05 else Vector3.DOWN, opzij, Vector3(was.distance_to(nu) * 0.5 + 0.9, 1.65, 0.6), SJAAL_L if j in [n - 1, n - 3] else SJAAL, g, 0.25)
			was = nu
		for f in [-1, 0, 1]: _staf(was, was + Vector3(0, -1.5, 0) + opzij * f * 1.0, 0.45, 0.3, SJAAL, g, 0.2)      # franje
		if i == 0: _wijs("sjaal", was)

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", "hhhhh", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["hhhh", "hhhh", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mmmm", "mttm", ".mm."], 2: [".ll.", "l..l"], 3: [".mm.", "mmmm", "mttm", ".mm."], 4: ["mmmm", "mttm", ".tt."]}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var rood: bool = int(doet.get("bloos", 0)) > 0
	var K := {"X": Color("#3A2825"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": huid, "d": huid.darkened(0.16), "r": Color("#F09A86") if not rood else Color("#E8695F"), "b": huid.darkened(0.45), "N": Color("#4A3532"), "n": Color("#8C6F68"), "l": Color("#8A6355"), "m": MOND, "t": TONG}
	if oog != 4:
		_erop(img, z, "wang", ["rrr", "rrr"] if not rood else [".rrr.", "rrrrr", ".rrr."], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr", "rr"] if not rood else ["rr.", "rrr", "rr."], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog in [0, -1, 2]:                         # lange wimpers, aan de buitenkant
		var y := {0: -1, -1: 0, 2: 1}[oog] as int
		_erop(img, z, "oog", ["X.", ".X"], K, o, spiegel, Vector2i(-3, y - 2))
		_erop(img, z, "oog", ["X"], K, o, spiegel, Vector2i(-4, y))
		_erop(img, z, "oog_ver", ["X"], K, o, spiegel, Vector2i(2, y - 2))
	if oog == 2:                                  # sip: wenkbrauwen die naar buiten afhangen
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [1, 3, 4] else 0))
	_erop(img, z, "neus", ["nNNN", "NNNN", ".NN."], K, o, spiegel)

## {bek, rug, sleutel, sjaal, huisje}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for k: String in hangt: uit[k] = []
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
