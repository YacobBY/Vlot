# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/eend.gd"
## KIP, van het weggetje (Hup en Los). Breed en warm bruin, met een rode kam en ogen die halfdicht zijn van tevredenheid. Ze broedt overal op, en zit meer dan ze staat: in rust zakt ze tot op haar tenen.
##   broed (A, M, B)     doe("broed"): ze schudt haar veren op, zakt, en wordt twee keer zo breed (van 40 naar 74 beeldpunten). Zo blijft ze zitten
##   kip@nest            voor het spel een eigen dier, in hetzelfde vel: ze zit te broeden, en praat, knippert, kijkt, lacht, schrikt en slaapt daar. Er past iets onder haar: (0, 0) is het midden van haar nest
##   tok (A en B)        een rukje met haar kop, zoals kippen doen
## Hoe haar vleugels in elkaar zitten komt van Eend (eend.gd). Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const KAM := Color("#DE4F48")
const KAM_D := Color("#B83B3C")
const POOT := Color("#EFA24A")

const KIP := {"kop": [0.0, 0.0], "staart": [0.95, 0.0], "lang": 1.0, "breed": 1.0, "zak": 0.0, "pluis": 0.0, "kam": 0.0}
const DOET := {
	"kijk": {"kop": [-0.4, 1.0], "scheef": -0.20, "draai": -0.22},
	"praatA": {"kop": [0.5, 0.7], "knik": -0.14, "bek": 2.2, "pluis": 0.2},
	"praatB": {"kop": [0.9, -0.3], "knik": 0.08, "bek": 0.6},
	"blijA": {"dicht": [-0.30, -0.25, 1.0], "ver": [0.0, -0.10, 1.0], "bek": 1.0, "scheef": 0.10, "pluis": 0.3, "staart": [1.1, -0.3]},
	"blijB": {"op": 1.0, "dicht": [-0.30, 0.20, 1.0], "ver": [0.0, 0.35, 1.0], "bek": 1.0, "scheef": -0.10, "kop": [0.0, 0.6], "pluis": 0.3, "staart": [1.1, 0.3]},
	"juichA": {"op": 3.6, "dicht": HOOG, "ver": [0.22, 1.0, 0.85], "bek": 2.4, "kop": [0.0, 0.8], "knik": -0.22, "voetd": [-0.8, 0.0, -0.5], "voetv": [1.0, 0.4, -0.5], "staart": [0.8, 0.0], "kam": -0.3},
	"juichB": {"dicht": WIJD, "ver": WIJD, "bek": 1.4, "knik": -0.10, "kop": [0.0, 0.3], "staart": [1.1, 0.0]},
	"schrikA": {"op": 3.4, "helt": -0.18, "kop": [-1.2, 2.2], "dicht": [-0.3, 0.75, 1.0], "ver": [0.1, 0.75, 1.0], "bek": 2.0, "voetd": [1.6, 0.0, 0.5], "voetv": [0.2, 0.8, 0.5], "staart": [1.5, 0.0], "pluis": 0.9, "kam": -0.6},
	"schrikB": {"helt": -0.13, "kop": [-1.2, 1.4], "dicht": [-0.3, -0.05, 1.0], "ver": [0.1, 0.05, 1.0], "bek": 1.4, "staart": [1.4, 0.0], "pluis": 0.7, "kam": -0.4, "voetd": [0.6, 0.0, 0.0]},
	"sip": {"zak": 0.6, "helt": 0.06, "kop": [1.0, -2.0], "knik": 0.24, "staart": [0.1, 0.0], "til": -0.3, "kam": 1.1},
	"wijs": {"helt": 0.05, "kop": [0.1, 0.5], "ver": [1.0, 0.28, 0.45]},
	"wuifA": {"ver": [0.10, 1.0, 0.85], "rol": 0.05, "scheef": 0.08},
	"wuifB": {"ver": [0.55, 0.60, 0.95], "rol": 0.03, "scheef": 0.05},
	"zit": {"stand": "zit", "lang": 1.05, "breed": 1.10, "kop": [-0.3, 0.0]},
	"loopA": {"zak": -3.2, "rol": 0.10, "kop": [1.9, -0.4], "voetv": [3.0, 1.1, 0.4], "voetd": [-1.8, 0.0, -0.15], "staart": [1.0, -0.3]},
	"loopM": {"zak": -3.4, "op": 0.3, "kop": [-0.6, 0.5], "voetd": [0.5, 1.3, -0.2]},
	"loopB": {"zak": -3.2, "rol": -0.10, "kop": [1.9, -0.4], "voetd": [2.6, 1.0, 0.4], "voetv": [-1.8, 0.0, -0.15], "staart": [1.0, 0.3]},
	"hap1": {"zak": -1.6, "helt": 0.42, "kop": [2.6, -6.4], "knik": 0.34, "bek": 1.0, "staart": [1.0, -0.2]},
	"hap2": {"zak": -1.6, "helt": 0.58, "kop": [3.4, -10.4], "knik": 0.62, "bek": 0.2, "staart": [1.0, 0.2]},
	"slaaptA": {"stand": "zit", "lang": 1.08, "breed": 1.18, "kop": [-0.6, -3.0], "knik": 0.16, "draai": 0.28, "staart": [0.7, 0.0], "pluis": 0.3, "kam": 0.5},
	"slaaptB": {"stand": "zit", "lang": 1.08, "breed": 1.18, "kop": [-0.6, -2.4], "knik": 0.12, "draai": 0.28, "staart": [0.8, 0.0], "pluis": 0.4, "kam": 0.5, "bol": 0.6},
	"broedA": {"zak": -1.0, "kop": [0.0, 1.0], "knik": -0.08, "pluis": 1.0, "til": 1.2, "breed": 1.12, "rol": 0.05, "staart": [1.3, 0.3]},
	"broedM": {"stand": "zit", "lang": 1.66, "breed": 1.84, "pluis": 1.0, "kop": [0.2, -0.6], "til": 1.0, "staart": [1.1, 0.0]},
	"broedB": {"stand": "nest", "lang": 2.37, "breed": 2.63, "pluis": 0.8, "kop": [-0.4, -1.4], "til": 0.6, "staart": [0.8, 0.0]},
	"broed_praatA": {"stand": "nest", "lang": 2.37, "breed": 2.63, "pluis": 0.9, "kop": [0.1, -0.8], "knik": -0.12, "bek": 2.0, "til": 0.6, "staart": [0.9, 0.0]},
	"broed_praatB": {"stand": "nest", "lang": 2.37, "breed": 2.63, "pluis": 0.8, "kop": [0.1, -1.6], "knik": 0.06, "bek": 0.5, "til": 0.6, "staart": [0.8, 0.0]},
	"broed_kijk": {"stand": "nest", "lang": 2.37, "breed": 2.63, "pluis": 0.8, "kop": [-0.6, -0.6], "scheef": -0.18, "draai": -0.24, "til": 0.6, "staart": [0.8, 0.0]},
	"broed_blijA": {"stand": "nest", "lang": 2.37, "breed": 2.63, "pluis": 1.0, "kop": [-0.2, -0.8], "scheef": 0.10, "rol": 0.03, "bek": 0.8, "til": 1.0, "staart": [1.0, -0.3]},
	"broed_blijB": {"stand": "nest", "lang": 2.45, "breed": 2.71, "pluis": 1.1, "kop": [-0.2, -0.3], "scheef": -0.10, "rol": -0.03, "bek": 0.8, "til": 1.4, "staart": [1.0, 0.3]},
	"broed_schrikA": {"stand": "nest", "lang": 2.18, "breed": 2.41, "pluis": 1.3, "kop": [-0.8, 2.2], "bek": 2.0, "til": 1.6, "staart": [1.4, 0.0], "kam": -0.5},
	"broed_schrikB": {"stand": "nest", "lang": 2.26, "breed": 2.49, "pluis": 1.2, "kop": [-0.8, 1.2], "bek": 1.2, "til": 1.3, "staart": [1.3, 0.0], "kam": -0.3},
	"broed_slaaptA": {"stand": "nest", "lang": 2.37, "breed": 2.63, "pluis": 0.8, "kop": [0.2, -1.5], "knik": 0.14, "draai": 0.10, "til": 0.5, "staart": [0.6, 0.0], "kam": 0.4},
	"broed_slaaptB": {"stand": "nest", "lang": 2.42, "breed": 2.68, "pluis": 0.9, "kop": [0.2, -1.0], "knik": 0.10, "draai": 0.10, "til": 0.6, "staart": [0.7, 0.0], "kam": 0.4, "bol": 0.5},
	"tokA": {"kop": [2.0, 0.2], "knik": 0.04, "bek": 0.9},
	"tokB": {"kop": [-1.0, 0.6], "knik": -0.06},
}

func _init(_pak := "") -> void:
	super()
	groot = 0.95

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#C47B47"), "d": Color("#96552F"), "e": Color("#F4BC55"), "l": Color("#E9B47C")},
		"loop": [0.85, 0.42, 1.2],
		"staat": "twee",
		"plek": "kippenhof",
		"eigen": {"broedA": {"oog": 1}, "broedM": {"oog": 3}, "broedB": {}, "broed_praatA": {}, "broed_praatB": {}, "broed_knipper": {"oog": 3}, "broed_kijk": {}, "broed_blijA": {"oog": 1}, "broed_blijB": {"oog": 1}, "broed_schrikA": {"oog": 4}, "broed_schrikB": {"oog": 4}, "broed_slaaptA": {"oog": 3}, "broed_slaaptB": {"oog": 3}, "tokA": {}, "tokB": {}},
		"ook": {
			"kip@nest/rust": "broedB", "kip@nest/zit": "broedB", "kip@nest/knipper": "broed_knipper", "kip@nest/kijk": "broed_kijk", "kip@nest/praatA": "broed_praatA", "kip@nest/praatB": "broed_praatB", "kip@nest/blijA": "broed_blijA", "kip@nest/blijB": "broed_blijB",
			"kip@nest/juichA": "broed_blijA", "kip@nest/juichB": "broed_blijB", "kip@nest/schrikA": "broed_schrikA", "kip@nest/schrikB": "broed_schrikB", "kip@nest/slaaptA": "broed_slaaptA", "kip@nest/slaaptB": "broed_slaaptB",
		},
	}

func _begin(naam: String) -> Dictionary:
	if naam == "broed_knipper": naam = "broedB"
	var s: Dictionary = STIL.merged(KIP, true).merged(DOET.get(naam, {}), true)
	if achter and naam in ["wijs", "wuifA", "wuifB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het lijf

## In rust hangt haar lijf laag: je ziet alleen haar tenen.
func _heup(s: Dictionary) -> Vector3:
	match s["stand"]:
		"zit": return Vector3(-0.8, 4.6, 0)
		"nest": return Vector3(-0.8, 4.0, 0)
	return Vector3(-0.8, 6.6 - s["zak"] + s["op"], 0)

func _romp(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: float = s["bol"]
	var w: float = s["breed"]
	var l: float = s["lang"]
	var laag := 1.0 if s["stand"] in ["zit", "nest"] else 0.0
	_bol(Vector3(-0.6, 0.2 - laag * 0.6, 0), Vector3(7.4 * l, 5.8 + b - minf(maxf(l - 1.3, 0.0) * 1.6, 0.9), 6.8 * w + b * 0.5), C["b"], "lijf")
	_bol(Vector3(3.6 * minf(l, 1.25), 1.6, 0), Vector3(4.8 * minf(l, 1.25), 5.4 + b * 0.4, 5.6 * minf(w, 1.45) + b * 0.4), C["b"], "lijf", 3.0)
	_bol(Vector3(-5.4 * minf(l, 1.25), 3.0, 0), Vector3(3.8, 3.6, 3.8 * minf(w, 1.3)), C["b"], "lijf", 3.0)
	# een lichte borst, en lichte veertjes op haar rug
	_kleur(Vector3(5.4 + 7.4 * (l - 1.0), -2.0, 0), Vector3(5.4, 4.6, 5.0 * minf(w, 1.5)), C["l"], "lijf")
	for q: Array in [[-3.6, 0.0], [-5.8, 2.1], [-5.8, -2.1], [-1.6, 2.6], [-1.6, -2.6], [-7.6, 0.0]]: _kleur(Vector3(q[0] * minf(l, 1.4), 6.0, q[1] * w), Vector3(0.95, 3.2, 0.62), C["l"], "lijf")
	if l > 1.3:                                                                               # zit ze breed, dan zie je overal veertjes
		for i in 33:
			var h: float = TAU * (i % 11) / 11.0 + [0.0, 0.28, 0.14][i / 11]
			var hoog_: float = [0.30, 0.62, 0.95][i / 11]
			_kleur(Vector3(-0.6 + cos(h) * 7.4 * l * cos(hoog_), 0.2 - laag * 0.6 + sin(hoog_) * 5.2, sin(h) * 6.8 * w * cos(hoog_)), Vector3(1.0, 0.50, 1.0), C["l"], "lijf")
	_pluizen(s)
	_staart(t, s)

## Opgeschudde veren: een krans van plukjes onder langs haar lijf. Hoe wijder ze zit, hoe meer.
func _pluizen(s: Dictionary) -> void:
	var w: float = s["breed"]
	var l: float = s["lang"]
	var n := 11 if l < 1.3 else roundi(7.0 * l + 2.0)
	var diep := -3.4 if s["stand"] in ["zit", "nest"] else -4.4
	for i in n:
		var h := TAU * (i + 0.5) / n
		var uit := Vector3(cos(h) * 6.8 * l, 0, sin(h) * 6.2 * w)
		var q := Vector3(-0.4, diep, 0) + uit * (0.82 + float(s["pluis"]) * 0.08)
		_blad(q, Vector3(uit.x * 0.5, -3.4 + float(s["pluis"]) * 1.4, uit.z * 0.5), Vector3(-uit.z, 0, uit.x), Vector3(2.5, 2.4, 1.3), C["b"] if i % 2 == 0 else C["b"].lerp(C["d"], 0.35), "lijf", 1.2)

## Een korte waaier die rechtop staat.
func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	for i in [-2, 2, -1, 1, 0]:
		var w := Vector3(-0.85, float(s["staart"][0]) + 0.25 - absf(i) * 0.10, float(s["staart"][1]) + i * 0.34).normalized()
		_blad(Vector3(-7.0 - 6.2 * (float(s["lang"]) - 1.0), 4.0 - maxf(float(s["lang"]) - 1.3, 0.0) * 3.0, i * 0.8) + w * 2.4, w, Vector3(0, 0, 1), Vector3(3.7 - absf(i) * 0.3, 1.5, 0.95), C["d"] if i % 2 == 0 else C["d"].lerp(C["b"], 0.45), "staart%d" % i, 0.2)

func _poten(t: Transform3D, s: Dictionary) -> void:
	if s["stand"] == "nest": return                                                         # onder haar veren
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(1.4 + q[0], 0.7 + q[1] + s["op"] * 0.8, kant * 2.8)
		if achter and kant < 0.0: m.x -= 6.2
		if s["stand"] == "zit": m = Vector3(5.6, 0.7, kant * 2.4)
		_T = Transform3D.IDENTITY
		if s["stand"] != "zit": _staf(t * Vector3(0.0, -3.6, kant * 2.6), m, 0.95, 0.85, POOT, g)
		_T = _stelsel(m, -q[2], -0.16 * kant)
		for i in [-1, 0, 1]: _staf(Vector3(0.0, 0.05, i * 0.4), Vector3(3.3 - absf(i) * 0.6, -0.1, i * 1.9), 0.85, 0.65, POOT, g, 0.3)
		_staf(Vector3(0.0, 0.05, 0), Vector3(-1.6, -0.1, 0), 0.75, 0.55, POOT, g, 0.3)
	_T = Transform3D.IDENTITY

## Geen zakdoek, wel een dikke hals, met een kraagje van lichtere veren.
func _hals(t: Transform3D, kop: Vector3, _s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var a := t * Vector3(2.8, 3.0, 0)
	var top := kop + Vector3(-0.8, -1.6, 0)
	_staf(a, top, 4.9, 3.6, C["b"], "lijf", 3.0)
	var as_ := (top - a).normalized()
	var voor := (Vector3(1, 0, 0) - as_ * as_.x).normalized()
	var licht: Color = (C["b"] as Color).lerp(C["l"], 0.42)
	_staf(a.lerp(top, 0.50), top, 4.9, 4.1, licht, "kraag", 1.0)
	for i in 11:
		var h := TAU * i / 11.0
		var uit := voor * cos(h) + Vector3(0, 0, 1) * sin(h)
		var w := (-as_ + uit * 0.55).normalized()
		_blad(a.lerp(top, 0.40) + uit * 4.9 + w * 1.0, w, as_.cross(uit), Vector3(2.9, 1.75, 0.95), licht, "kraag", 0.5)

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = doet["til"]
	var w: float = doet["breed"]
	var plat := maxf(w - 1.2, 0.0)                                                             # zit ze breed, dan liggen haar vleugels op de flanken
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * (til * 0.30 + plat * 0.42)) * Basis(Vector3.BACK, -0.12), Vector3(0.8 + plat * 1.2, 0.9 + plat * 0.5, kant * (5.9 * w + til * 0.3 + plat * 0.9)))
	for i in 3: _blad(Vector3(-5.4 + i * 1.6, -1.9 - i * 0.5 + 0.6, -kant * 0.1), Vector3(-1, -0.10 - i * 0.22, -kant * 0.08), Vector3(0, 1, 0), Vector3(2.9, 1.25, 0.8), C["d"], g + "p%d" % i)
	_blad(Vector3(-2.2, 0.3, kant * 0.4), Vector3(-1, 0.04, 0), Vector3(0, 1, kant * 0.12), Vector3(4.9, 3.2, 1.5), C["b"].lerp(C["d"], 0.30), g)
	for q: Array in [[-0.4, 1.0], [-2.6, 1.3], [-1.4, -0.9], [-3.8, -0.6]]: _kleur(Vector3(q[0], q[1], kant * 1.9), Vector3(1.0, 0.55, 1.5), C["l"], g, Vector3(0, 0, 0.2))      # een paar lichte veertjes

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.1, 0, 0), Vector3(4.6, 4.5, 4.6), C["b"], "kop")
	_bol(Vector3(0.7, -1.5, 0), Vector3(4.0, 3.1, 4.3), C["b"], "kop", 1.5)
	# haar kam: drie ronde punten, een beetje van je weg gedraaid, want recht van voren is het een streepje
	var om := maxf(doet["kam"], 0.0)
	var hoog := 1.0 + maxf(-float(doet["kam"]), 0.0) * 0.9                                    # van schrik staat hij recht overeind; is ze sip of slaapt ze, dan valt hij om
	_T = t * _stelsel(Vector3(0.4, 4.0, 0), 0.0, -0.52 if not achter else 0.30, om)
	for i in 3: _staf(Vector3([2.3, 0.0, -2.4][i], -0.6, 0), Vector3([2.9, 0.1, -3.2][i] * hoog, [1.9, 3.1, 2.0][i] * hoog, 0), 1.25, 1.30, KAM, "kam", 0.45)
	# een kort snaveltje, en twee lellen
	var open_: float = doet["bek"]
	_T = t * _stelsel(Vector3(3.9, -0.9 + open_ * 0.12, 0), 0.04 - open_ * 0.12)
	_staf(Vector3(-0.4, 0.2, 0), Vector3(3.0, -0.6, 0), 1.9, 0.65, C["e"], "snavel", 0.4)
	_wijs("gaatjes", Vector3(1.6, 1.2, 0))
	_wijs("bek", Vector3(2.8, -1.2, 0))
	_T = t * _stelsel(Vector3(3.6, -2.0 - open_ * 0.30, 0), 0.06 + open_ * 0.20)
	_staf(Vector3(-0.2, 0.0, 0), Vector3(2.3, -0.2, 0), 1.3, 0.6, (C["e"] as Color).darkened(0.16), "onder", 0.4)
	_T = t
	if open_ > 0.5: _bol(Vector3(4.2, -1.6 - open_ * 0.12, 0), Vector3(1.5 + open_ * 0.1, 0.4 + open_ * 0.45, 1.6), KEEL, "keel")
	var neer := t.basis.inverse() * Vector3(0, -1, 0)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(3.9, -3.0 - open_ * 0.35, kant * 1.1), Vector3(3.9, -3.0 - open_ * 0.35, kant * 1.2) + neer * 1.9, 0.85, 1.20, KAM, "lel", 0.4)
	_wijs("oog_ver", Vector3(3.8, 0.8, -2.5))
	_wijs("oog", Vector3(3.6, 0.8, 2.8))
	_wijs("hoek", Vector3(4.6, -1.5, 1.9))
	_wijs("blos", Vector3(2.9, -1.7, 3.9))
	_wijs("blos_ver", Vector3(3.4, -1.7, -3.7))

# ------------------------------------------------------------------------------ haar gezicht, in pixels

const KIPOOG := {                              ## [dichtbij, ver]. Gewoon kijken is bij haar halfdicht: zo tevreden is ze
	0: [[".ddd.", "ddddd", "XXooX", "XXXXX", ".XXX."], [".dd.", "dddd", "XXoX", "XXXX", ".XX."]],
	2: [["ddd..", "ddddd", "XXXdd", "XXooX", ".XXX."], [".ddd", "dddd", "ddXX", "XXoX", ".XX."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#46302B"), "o": Color.WHITE, "w": Color.WHITE, "h": huid, "d": huid.darkened(0.15), "r": Color("#F0987A"), "n": (C["e"] as Color).darkened(0.38), "b": huid.darkened(0.45)}
	if oog != 4:
		_erop(img, z, "blos", ["rrr", "rrr"], K, o, spiegel)
		_erop(img, z, "blos_ver", ["rr", "rr"], K, o, spiegel)
	var wat: Array = KIPOOG.get(oog, OOG[oog])
	_rij(img, z, "oog_ver", wat[1], K, o, spiegel)
	_rij(img, z, "oog", wat[0], K, o, spiegel)
	if oog == 2:
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "gaatjes", ["n"], K, o, spiegel)
	if oog in [0, 1, 3] and float(doet["bek"]) < 0.5:                                         # haar mondhoek krult omhoog
		_erop(img, z, "hoek", ["n.", ".n"], K, o, spiegel, Vector2i(-1, 0))
