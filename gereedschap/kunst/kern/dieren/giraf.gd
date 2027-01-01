# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## GIRAF, voor alle spellen: een reiziger van ver die nergens onder past, en daar steeds sorry voor zegt. De hoogste van allemaal (bijna 100 hoog). Lichtgeel met bruine vlakken, twee hoorntjes
## waar hij zich altijd aan stoot, wenkbrauwen die vanzelf sorry zeggen, en een blauwe sjaal die zo lang is dat hij drie keer om zijn hals gaat en dan nog bijna op de grond hangt.
##   bukt (A en B)    hij zakt door zijn poten en steekt zijn hals naar voren: zo kan hij onder een deur door. Bij B is hij nog maar half zo hoog, en kijkt hij omhoog of het past
##   sorry (A en B)   een hoef op zijn borst, kop scheef: sorry, sorry
## Hoe het werkt: waar alles is staat in STIL en DOE. Zijn hals is een kromme lijn van zijn borst naar zijn kop (_weg), met aan elk eind een hendel (n0 en n1). De vlakken volgen zijn botten: `_bot` zegt waar
## die lopen, en _kijk() kleurt elk beeldpunt (een vlak is een cel van een grillig raster om het bot heen). Zo buigen ze mee, en flikkert er niets. De lama (lama.gd) bouwt hierop voort.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.
const Ruis := preload("res://kern/ruis.gd")

const HOEF := Color("#6A4A3E")
const VLAK := Color("#CC8746")
const VLAK_D := Color("#BC7740")
const BUIK := Color("#FBE6B4")
const KUIF := Color("#A65F3C")
const KNOP := Color("#6B4636")
const SJAAL := Color("#4F8FC6")
const SJAAL_D := Color("#3F78AE")
const STREEP := Color("#F58F6C")

## op: van de vloer; heup, borst: [vooruit, omhoog] erbij; kop: [vooruit, omhoog, opzij] erbij; n0, n1: de hendels van zijn hals, bij zijn borst en bij zijn kop; knik (+ = snuit omlaag), draai (+ = naar je toe) en
## scheef van de kop; oor: [omhoog, naar voren]; p0 tot p3: waar zijn hoeven staan (0 en 1 achter, 2 en 3 voor; even = ver weg); los: welke poot los van de grond iets doet, met zijn knie in k2;
## staart: [achteruit, omhoog, opzij]; zwaai: waar de sjaal heen zwaait [vooruit, omhoog, opzij].
const STIL := {"op": 0.0, "heup": [0.0, 0.0], "borst": [0.0, 0.0], "kop": [0.0, 0.0, 0.0], "n0": [1.4, 12.0, 0.0], "n1": [-1.2, -12.0, 0.0], "knik": 0.16, "draai": 0.0, "scheef": 0.07, "oor": [0.10, 0.05],
	"p0": [-8.8, 0.0, -2.6], "p1": [-7.0, 0.0, 2.9], "p2": [5.2, 0.0, -1.7], "p3": [3.4, 0.0, 2.7], "los": [], "k2": [0, 0, 0], "k3": [0, 0, 0], "staart": [-2.2, -7.0, 1.0], "zwaai": [0.0, 0.0, 0.0], "slip": [3.9, 0.2, -2.0], "stand": "op", "stijf": false}
const DOE := {
	"kijk": {"kop": [-1.4, 1.2, 1.2], "knik": 0.02, "draai": -0.46, "scheef": -0.12, "oor": [0.35, 0.25], "zwaai": [-0.4, 0.0, 0.8]},
	"praatA": {"kop": [0.6, 0.6, 0.0], "knik": 0.02, "oor": [0.25, 0.10], "zwaai": [0.4, 0.0, 0.0]}, "praatB": {"kop": [0.3, -0.6, 0.0], "knik": 0.22, "zwaai": [-0.2, 0.0, 0.2]},
	"blijA": {"slip": [0.4, 0.4, 3.9], "kop": [0.4, 0.4, 1.4], "knik": 0.02, "scheef": 0.18, "oor": [0.35, 0.10], "los": [2], "k2": [8.4, 14.4, -2.0], "p2": [6.2, 6.8, -2.0], "staart": [-3.6, 0.6, 1.4], "zwaai": [0.0, 0.0, 1.0]},
	"blijB": {"slip": [0.4, 0.4, 3.9], "op": 1.8, "kop": [-0.2, 0.6, -1.0], "knik": 0.0, "scheef": -0.08, "oor": [0.05, 0.10], "los": [2], "k2": [8.6, 15.8, -2.0], "p2": [5.4, 9.2, -2.0], "staart": [-4.0, 1.8, -1.4], "zwaai": [0.0, 1.0, -0.8]},
	"juichA": {"op": 6.0, "borst": [0.0, 1.4], "kop": [-1.8, 1.0, 0.0], "knik": -0.14, "scheef": 0.0, "oor": [0.50, 0.0], "p0": [-11.4, 0.6, -2.8], "p1": [-10.2, 0.0, 3.4], "p2": [9.0, 1.6, -2.6], "p3": [7.6, 0.4, 3.4], "stijf": true, "staart": [-3.6, 3.6, 0.6], "zwaai": [-1.0, 5.0, 2.4]},
	"juichB": {"heup": [0.2, -2.4], "borst": [0.4, -2.2], "kop": [1.0, -2.6, 0.0], "knik": 0.0, "scheef": 0.10, "oor": [0.15, 0.0], "p0": [-10.2, 0.0, -2.8], "p1": [-9.2, 0.0, 3.4], "p2": [6.8, 0.0, -2.6], "p3": [5.6, 0.0, 3.4], "staart": [-3.8, 1.6, 0.8], "zwaai": [0.4, 0.0, 1.2]},
	"schrikA": {"op": 3.4, "borst": [-0.4, 1.4], "kop": [-3.4, 2.6, 0.0], "n0": [0.4, 12.0, 0.0], "n1": [0.4, -11.0, 0.0], "knik": -0.06, "scheef": -0.05, "oor": [0.80, 0.30], "p0": [-10.6, 0.0, -4.6], "p1": [-9.0, 0.0, 5.0], "p2": [8.4, 0.6, -4.4], "p3": [7.0, 0.0, 5.0], "stijf": true, "staart": [-2.4, 4.4, 0.0], "zwaai": [1.0, 8.0, 3.4]},
	"schrikB": {"borst": [-0.3, 0.6], "kop": [-2.4, 1.6, 0.0], "n0": [0.6, 12.0, 0.0], "knik": 0.0, "scheef": -0.04, "oor": [0.66, 0.35], "p0": [-10.6, 0.0, -4.6], "p1": [-9.0, 0.0, 5.0], "p2": [8.2, 0.0, -4.4], "p3": [6.8, 0.0, 5.0], "stijf": true, "staart": [-3.0, 3.0, 0.4], "zwaai": [0.4, 1.0, 1.4]},
	"sip": {"slip": [0.4, 0.4, 3.9], "borst": [0.2, -0.8], "kop": [6.6, -19.0, 0.0], "n0": [2.6, 9.0, 0.0], "n1": [-7.0, 4.6, 0.0], "knik": 0.50, "scheef": 0.10, "oor": [-0.60, -0.10], "staart": [-1.4, -7.6, 0.0]},
	"wijs": {"slip": [0.4, 0.4, 3.9], "kop": [-0.6, 0.6, 0.6], "knik": 0.08, "scheef": 0.12, "oor": [0.30, 0.25], "los": [2], "k2": [10.6, 20.6, -3.0], "p2": [18.0, 22.4, -3.4], "zwaai": [-0.4, 0.0, 0.4]},
	"wuifA": {"slip": [0.4, 0.4, 3.9], "kop": [-0.8, 0.4, 0.8], "scheef": 0.16, "knik": 0.06, "oor": [0.30, 0.1], "los": [2], "k2": [9.6, 21.6, -5.0], "p2": [11.2, 30.0, -7.8], "zwaai": [0.0, 0.0, 0.8]}, "wuifB": {"slip": [0.4, 0.4, 3.9], "kop": [-0.8, 0.4, 0.8], "scheef": 0.03, "knik": 0.06, "oor": [0.10, 0.1], "los": [2], "k2": [9.8, 21.0, -5.0], "p2": [15.6, 27.4, -8.0], "zwaai": [0.0, 0.0, -0.4]},
	"loopA": {"kop": [1.6, -0.6, 0.0], "n0": [0.6, 11.0, 0.0], "p0": [-4.0, 0.0, -2.6], "p1": [-12.0, 1.6, 2.9], "p2": [-0.4, 0.8, -2.2], "p3": [9.2, 0.4, 2.7], "zwaai": [-2.2, 0.4, 0.4], "staart": [-3.2, -6.0, 1.4]},
	"loopM": {"op": 0.6, "kop": [0.8, 0.5, 0.0], "p0": [-7.6, 0.0, -2.6], "p1": [-6.8, 3.0, 2.9], "p2": [5.4, 3.4, -2.2], "p3": [3.6, 0.0, 2.7], "zwaai": [0.2, 0.0, 0.0], "staart": [-2.6, -6.6, 0.4]},
	"loopB": {"kop": [1.6, -0.6, 0.0], "n0": [0.6, 11.0, 0.0], "p0": [-12.0, 1.6, -2.6], "p1": [-4.0, 0.0, 2.9], "p2": [9.2, 0.4, -2.2], "p3": [-0.4, 0.8, 2.7], "zwaai": [1.8, 0.0, 0.2], "staart": [-3.2, -6.0, -0.8]},
	"hap1": {"slip": [0.4, 0.4, 3.9], "borst": [0.6, -4.6], "kop": [9.0, -42.0, 0.0], "n0": [7.4, 4.0, 0.0], "n1": [-3.0, 9.0, 0.0], "knik": 0.50, "scheef": 0.0, "oor": [0.10, -0.2], "p2": [9.6, 0.0, -6.0], "p3": [6.8, 0.0, 6.4], "stijf": true, "zwaai": [0.4, 0.0, 0.0]},
	"hap2": {"slip": [0.4, 0.4, 3.9], "borst": [0.7, -5.2], "kop": [8.8, -45.0, 0.0], "n0": [7.4, 3.4, 0.0], "n1": [-3.0, 9.0, 0.0], "knik": 0.62, "scheef": 0.06, "oor": [-0.15, -0.2], "p2": [9.6, 0.0, -6.0], "p3": [6.8, 0.0, 6.4], "stijf": true, "zwaai": [-0.4, 0.0, 0.3]},
	"zit": {"stand": "lig", "slip": [1.8, 0.2, -3.9]}, "slaaptA": {"stand": "slaap", "slip": [1.8, 0.2, -3.9]}, "slaaptB": {"stand": "slaap", "adem": 0.6, "slip": [1.8, 0.2, -3.9]},
	"buktA": {"slip": [0.4, 0.4, 3.9], "heup": [0.0, -1.4], "borst": [0.4, -6.0], "kop": [10.6, -28.6, 0.6], "n0": [5.0, 7.0, 0.0], "n1": [-9.0, 3.0, 0.0], "knik": 0.10, "draai": 0.10, "scheef": 0.14, "oor": [-0.20, -0.1], "p2": [8.8, 0.0, -5.4], "p3": [6.6, 0.0, 6.2], "staart": [-3.0, -4.0, 0.8], "zwaai": [0.6, 0.0, 0.4]},
	"buktB": {"slip": [-0.6, 0.4, 3.9], "heup": [-0.6, -9.4], "borst": [0.6, -13.4], "kop": [12.4, -42.6, 0.8], "n0": [7.0, 1.0, 0.0], "n1": [-8.0, -1.0, 0.0], "knik": -0.10, "draai": 0.14, "scheef": 0.20, "oor": [-0.42, -0.3], "p0": [-9.8, 0.0, -4.0], "p1": [-8.0, 0.0, 4.4], "p2": [8.2, 0.0, -6.0], "p3": [6.0, 0.0, 6.8], "knie0": [-13.6, 7.0, -4.6], "knie1": [-12.4, 7.0, 5.0], "knie2": [3.0, 6.6, -7.2], "knie3": [1.0, 6.4, 8.0], "staart": [-3.4, 1.0, 0.6], "zwaai": [0.0, 0.0, 0.0]},
	"sorryA": {"slip": [0.4, 0.4, 3.9], "kop": [1.6, -4.6, 2.2], "n0": [0.6, 11.0, 0.0], "n1": [-3.4, -8.0, -1.0], "knik": 0.26, "draai": 0.06, "scheef": 0.26, "oor": [-0.34, 0.05], "los": [2], "k2": [12.8, 16.8, -4.6], "p2": [10.6, 24.6, -0.4], "zwaai": [0.2, 0.0, 0.5]},
	"sorryB": {"slip": [0.4, 0.4, 3.9], "kop": [1.8, -6.0, -0.6], "n0": [0.8, 11.0, 0.0], "n1": [-3.8, -7.0, 0.4], "knik": 0.34, "draai": 0.0, "scheef": 0.02, "oor": [-0.50, 0.05], "los": [2], "k2": [12.6, 16.2, -4.6], "p2": [10.4, 23.6, -0.4], "zwaai": [0.2, 0.0, -0.3]},
}

var _bot: Array = []                          ## waar de vlakken langs lopen: {g = groep, p = punten, zij = per stuk de kant van z, r = dikte, n = cellen rondom, cel = lengte van een cel, naad, zaad, tot = waar ze ophouden, buik}

func _init(_pak := "") -> void:
	groot = 0.97
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F6D68C"), "d": Color("#D9A65E"), "e": Color("#F2B3A0"), "l": Color("#FFF4DC"), "t": HOEF},
		"loop": [1.9, 0.30, 2.4],
		"staat": "twee",
		"plek": "dorpsplein",
		"eigen": {"buktA": {"oog": -1}, "buktB": {"oog": 9}, "sorryA": {"slip": [0.4, 0.4, 3.9], "oog": 2, "mond": 1}, "sorryB": {"slip": [0.4, 0.4, 3.9], "oog": 3, "mond": 0}},
		"ook": {"bukt": "buktA", "sorry": "sorryA"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het hele dier

const ACHTER := -1.6                          ## alles zoveel naar achteren: dan staat hij recht boven zijn voetpunt
const HEUP := Vector3(-6.0, 22.6, 0)
const BORST := Vector3(3.6, 25.0, 0)
const KOP := Vector3(8.2, 58.4, 0)

static func _v3(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])
func _v(s: Dictionary, k: String) -> Vector3: return Vector3(float(s[k][0]) + ACHTER, float(s[k][1]) + float(s["op"]), s[k][2])

func model() -> void:
	_bot = []
	var s := doet
	if s["stand"] in ["lig", "slaap"]: return _ligt(s)
	var op := Vector3(ACHTER, s["op"], 0)
	var heup := HEUP + op + Vector3(s["heup"][0], s["heup"][1], 0)
	var borst := BORST + op + Vector3(s["borst"][0], s["borst"][1], 0)
	var kop := KOP + op + _v3(s["kop"])
	_romp(heup, borst)
	for i in 4: _poot(i, heup, borst, s)
	_staart(heup, s)
	_boven(borst, kop, _v3(s["n0"]), _v3(s["n1"]), s)
	_wijs("rug", (heup + borst) * 0.5 + Vector3(0, 4.6, 0))
	_ruim.assign([Vector3(-16, 40, 0), Vector3(16, 0, 0)])

## Alles boven zijn schouders: hals, kuif, sjaal en kop.
func _boven(borst: Vector3, kop: Vector3, n0: Vector3, n1: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	if achter and s["stand"] == "op": kop += Vector3(-0.6, -0.3, 0)
	var t := _stelsel(kop, s["knik"], (0.52 if not achter else -0.30) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"])
	var eind := t * Vector3(-1.4, -2.0, 0)
	var weg := _weg(borst + Vector3(0.8, 1.6, 0), eind, n0, n1)
	_hals(weg)
	_sjaal(weg, s)
	_kop(t, s)
	_T = Transform3D.IDENTITY

## Een kromme lijn van a naar b, met bij elk eind een hendel.
static func _weg(a: Vector3, b: Vector3, n0: Vector3, n1: Vector3, n := 10) -> PackedVector3Array:
	var uit := PackedVector3Array()
	for i in n + 1: uit.append(a.bezier_interpolate(a + n0, b + n1, b, float(i) / n))
	return uit

const DIK := [3.5, 2.35]                      ## zijn hals, onder en boven

func _hals(weg: PackedVector3Array) -> void:
	_T = Transform3D.IDENTITY
	var n := weg.size() - 1
	for i in n: _staf(weg[i], weg[i + 1], lerpf(DIK[0], DIK[1], float(i) / n), lerpf(DIK[0], DIK[1], float(i + 1) / n), C["b"], "lijf", 1.2 if i == 0 else 0.3)
	_bot_erbij("lijf", weg, 2.8, 4, 3.9, 0.52, 3)
	# zijn kuif: een borstel langs de achterkant van zijn hals
	var kant := Vector3(0, 0, 1)
	for i in range(3, n):
		var as_ := (weg[i + 1] - weg[i]).normalized()
		kant = (kant - as_ * kant.dot(as_)).normalized()
		var uit := kant.cross(as_)
		var r := lerpf(DIK[0], DIK[1], float(i) / n)
		_staf(weg[i] + uit * (r - 0.2), weg[i] + uit * (r + 1.05) + as_ * 0.6, 1.05, 0.7, KUIF, "kuif", 0.5)

## Zegt waar de vlakken langs lopen.
func _bot_erbij(g: String, p: PackedVector3Array, r: float, n: int, cel: float, naad: float, zaad: int, tot := 999.0, buik := -2.0) -> void:
	var zij := PackedVector3Array()
	var k := Vector3(0, 0, 1)
	for i in p.size() - 1:
		var as_ := (p[i + 1] - p[i]).normalized()
		k = (k - as_ * k.dot(as_)).normalized()
		zij.append(k)
	_bot.append({"g": g, "p": p, "zij": zij, "r": r, "n": n, "cel": cel, "naad": naad, "zaad": zaad, "tot": tot, "buik": buik})

func _romp(heup: Vector3, borst: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var k: Color = C["b"]
	var langs := (borst - heup).normalized()
	var op := Vector3(-langs.y, langs.x, 0)
	var h := atan2(langs.y, langs.x)
	_staf(heup, borst, 4.2, 4.7, k, "lijf")
	_bol(heup + Vector3(-0.6, 0.2, 0), Vector3(4.6, 4.5, 4.5), k, "lijf", 1.4)
	_bol(borst + op * 1.2, Vector3(4.4, 4.4, 4.2), k, "lijf", 1.6, Vector3(0, 0, h))
	_kleur((heup + borst) * 0.5 - op * 4.6, Vector3(10.0, 2.6, 5.0), BUIK, "lijf", Vector3(0, 0, h))
	_bot_erbij("lijf", PackedVector3Array([heup - langs * 5.0, borst + langs * 3.0]), 4.4, 6, 4.8, 0.56, 11, 999.0, -0.45)

func _staart(heup: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var van := heup + Vector3(-4.6, 1.8, 0)
	var q := _v3(s["staart"])
	var mid := van + Vector3(q.x * 0.55 - 0.7, q.y * 0.30 + 0.5, q.z * 0.35)
	var naar := van + q + Vector3(-0.8, 0, 0)
	_staf(van, mid, 0.95, 0.75, C["b"], "staart")
	_staf(mid, naar, 0.75, 0.65, C["b"], "staart", 0.3)
	var r := (naar - mid).normalized()
	_staf(naar, naar + r * 3.0, 1.15, 1.4, KUIF, "kwast")
	_staf(naar + r * 2.6, naar + r * 4.6, 1.3, 0.5, KUIF, "kwast", 0.3)

## Een heel lange, dunne poot met een knokige knie en een donkere hoef.
func _poot(i: int, heup: Vector3, borst: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var voor := i > 1
	var kant := -1.0 if i % 2 == 0 else 1.0
	var g := "poot%d" % i
	var k: Color = C["b"]
	var voet := _v(s, "p%d" % i)
	var van := (borst + Vector3(0.2, -1.6, kant * 2.5)) if voor else (heup + Vector3(-0.6, -1.0, kant * 2.5))
	if i in s["los"]:                             # wijst, zwaait of ligt op zijn borst
		var kn := _v(s, "k%d" % i)
		_staf(van, kn, 2.2, 1.35, k, g)
		_bol(kn, Vector3.ONE * 1.6, k, g, 0.3)
		_staf(kn, voet, 1.25, 1.1, k, g, 0.2)
		_bot_erbij(g, PackedVector3Array([van, kn, voet]), 2.3, 3, 4.5, 0.62, 20 + i, van.distance_to(kn) * 0.94)
		return _hoef(voet, (voet - kn).normalized(), g)
	var knie: Vector3
	if s.has("knie%d" % i): knie = _v(s, "knie%d" % i)
	else: knie = van.lerp(voet, 0.50) + (Vector3.ZERO if s["stijf"] else Vector3(0.9 if voor else -1.7, 0.4 if voor else 1.0, 0))
	var enkel := voet + Vector3(-0.3, 2.3, 0)
	if not voor: _staf(van + Vector3(0.2, 0.8, 0), van.lerp(knie, 0.62), 3.2, 1.8, k, g)
	else: _staf(van, van.lerp(knie, 0.55), 2.5, 1.6, k, g)
	_staf(van.lerp(knie, 0.5), knie, 1.7, 1.25, k, g, 0.4)
	_bol(knie, Vector3.ONE * 1.62, k, g, 0.3)
	_staf(knie, enkel, 1.2, 1.08, k, g, 0.2)
	_bot_erbij(g, PackedVector3Array([van, knie, enkel]), 2.3, 3, 4.5, 0.62, 20 + i, van.distance_to(knie) * 0.96)
	_hoef(voet + Vector3(0.1, 1.5, 0), Vector3(0.14, -1, 0).normalized(), g)

func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	_staf(m - r * 1.0, m + r * 0.6, 1.2, 1.55, HOEF, g)
	_bol(m + r * 0.8, Vector3(1.75, 0.9, 1.5) if absf(r.y) > 0.8 else Vector3(1.2, 1.5, 1.4), HOEF, g, 0.2)

## Zitten doet een giraf met zijn poten onder zich en zijn hals recht omhoog. Slapen ook zoals een echte: zijn hals in een boog terug, en zijn kop op zijn eigen rug.
func _ligt(s: Dictionary) -> void:
	var slaap: bool = s["stand"] == "slaap"
	var adem: float = s.get("adem", 0.0)
	var heup := Vector3(-6.4 + ACHTER, 6.2 + adem * 0.3, 0)
	var borst := Vector3(3.6 + ACHTER, 7.2 + adem * 0.3, 0)
	_romp(heup, borst)
	_bol((heup + borst) * 0.5, Vector3(6.8, 4.8 + adem, 5.0 + adem * 0.5), C["b"], "lijf", 1.5)
	_bol(heup + Vector3(1.6, -1.6, 3.6), Vector3(4.8, 4.2, 2.5), C["b"], "bil", 0.6)
	_bot_erbij("bil", PackedVector3Array([heup + Vector3(-3.0, -1.6, 2.4), heup + Vector3(7.0, -1.6, 2.4)]), 3.6, 5, 4.2, 0.52, 31)
	_T = Transform3D.IDENTITY
	for q: Array in [[heup + Vector3(4.0, -4.4, 5.4), heup + Vector3(10.0, -5.0, 6.4), "poot1"], [borst + Vector3(1.4, -4.8, -3.2), borst + Vector3(9.6, -5.9, -3.8), "poot2"], [borst + Vector3(0.8, -4.8, 3.8), borst + Vector3(8.0, -5.9, 4.6), "poot3"]]:
		_staf(q[0], q[1], 1.75, 1.25, C["b"], q[2])
		_hoef((q[1] as Vector3) + Vector3(0.9, 0.0, 0), Vector3(1, 0, 0), q[2])
	_staart(heup, s.merged({"staart": [-2.6, -6.0, 3.4]}, true))
	if not slaap:
		_boven(borst, Vector3(7.8 + ACHTER, 40.2, 0), _v3(s["n0"]), _v3(s["n1"]), s)
	else:
		var kz := 1.0 if not achter else -1.0              # van achteren ligt zijn kop aan de andere kant: dan zie je zijn achterhoofd
		var kop := Vector3(-5.4 + ACHTER, 13.4 + adem * 0.5, 5.6 * kz)
		_T = Transform3D.IDENTITY
		var t := _stelsel(kop, 0.20, 1.95 * kz, 0.10 * kz)
		var weg := _weg(borst + Vector3(0.8, 1.6, 0), t * Vector3(-1.6, -1.0, 0), Vector3(7.0, 15.0, -1.0 * kz), Vector3(6.0, 13.0, -4.0 * kz), 12)
		_hals(weg)
		_sjaal(weg, s)
		_kop(t, s.merged({"oor": [-0.15, -0.15]}, true))
		_T = Transform3D.IDENTITY
	_wijs("rug", (heup + borst) * 0.5 + Vector3(0, 5.2, 0))
	_ruim.assign([Vector3(-16, 30, 0), Vector3(16, 0, 0)])

# ------------------------------------------------------------------------------ de sjaal

## Drie keer om zijn hals, en dan nog twee slippen: een voor zijn borst langs tot bijna op de grond, en een over zijn rug naar achteren.
func _sjaal(weg: PackedVector3Array, s: Dictionary) -> void:
	var n := weg.size() - 1
	var zw := _v3(s["zwaai"])
	for i in 3:
		var f := [0.10, 0.215, 0.33][i] as float
		var a := f * n
		var j := int(a)
		var m := weg[j].lerp(weg[j + 1], a - j)
		var as_ := ((weg[j + 1] - weg[j]).normalized() + Vector3([-0.16, 0.14, -0.10][i], 0, [0.10, -0.14, 0.12][i])).normalized()
		_ring(m, as_, lerpf(DIK[0], DIK[1], f) + 0.55, 1.55, [SJAAL, SJAAL_D, SJAAL][i], "sjaal%d" % i)
	_staf(weg[0].lerp(weg[1], 0.8), weg[int(0.33 * n)], DIK[0] + 0.7, lerpf(DIK[0], DIK[1], 0.33) + 0.7, SJAAL_D, "sjaal1")
	var knoop := weg[1]
	var laag := 1.0
	# de slip aan de voorkant
	var plek := _v3(s["slip"])
	var v := knoop + plek
	var uit := Vector3(plek.x, 0, plek.z).normalized() * 1.7
	var golf := Vector3(-uit.z, 0, uit.x).normalized()
	var lang := clampf(v.y - float(s["op"]) - 4.2, 4.0, 23.0)
	var rest := clampf(15.0 - lang, 0.0, 12.0)
	var hangt: Array = [v, v + Vector3(0, -0.14 * lang, 0) + uit * 0.9 + zw * 0.1, v + Vector3(0, -0.45 * lang, 0) + uit * 1.2 + golf * 0.9 + zw * 0.35, v + Vector3(0, -0.75 * lang, 0) + uit - golf * 0.7 + zw * 0.7, v + Vector3(0, -lang, 0) + uit * 1.1 + golf * 0.5 + zw]
	if rest > 2.0:                                # wat te lang is ligt op de grond
		var langs := uit.normalized()
		var dw := Vector3(-langs.z, 0, langs.x)
		hangt[4] = Vector3(v.x, laag, v.z) + uit * 1.6
		hangt.append(Vector3(v.x, laag, v.z) + uit * 1.6 + langs * rest * 0.5 + dw * 1.0)
		hangt.append(Vector3(v.x, laag, v.z) + uit * 1.6 + langs * rest * 0.8 + dw * (rest * 0.42))
	_slip(hangt, 1.75, "slip0", laag)
	# en een over zijn rug
	var h := knoop + Vector3(-2.8, 1.2, 1.0)
	if s["stand"] == "slaap": return
	var rug := _punt_rug()
	_slip([h, h + Vector3(-3.0, 0.2, 0.9), rug + Vector3(-1.0, 1.6, 2.6), rug + Vector3(-3.6, -1.8, 5.0) + zw * 0.1, rug + Vector3(-4.4, -6.4, 5.7) + zw * 0.35, rug + Vector3(-4.6, -11.0, 5.6) + zw * 0.7], 1.6, "slip1", laag)

var _rugpunt := Vector3.ZERO
func _punt_rug() -> Vector3:
	var s := doet
	if s["stand"] != "op": return Vector3(-2.0 + ACHTER, 11.6, 0)
	return (HEUP + BORST) * 0.5 + Vector3(ACHTER - 0.6, s["op"], 0) + Vector3((float(s["heup"][0]) + float(s["borst"][0])) * 0.5, (float(s["heup"][1]) + float(s["borst"][1])) * 0.5 + 4.2, 0)

## Een dikke wikkel om zijn hals.
func _ring(m: Vector3, as_: Vector3, r: float, dik: float, kl: Color, g: String) -> void:
	_T = Transform3D.IDENTITY
	var a := as_.cross(Vector3(0, 0, 1) if absf(as_.z) < 0.9 else Vector3(1, 0, 0)).normalized()
	var b := as_.cross(a)
	var was := m + a * r
	for i in 9:
		var h := TAU * (i + 1) / 9.0
		var nu := m + (a * cos(h) + b * sin(h)) * r
		_staf(was, nu, dik, dik, kl, g, 0.2)
		was = nu

## Een slip van de sjaal langs een paar punten, met twee strepen en franje aan het eind.
func _slip(q: Array, breed: float, g: String, laag: float) -> void:
	_T = Transform3D.IDENTITY
	var l: Array[Vector3] = []
	for i in q.size() - 1:
		for k in 2: l.append((q[i] as Vector3).cubic_interpolate(q[i + 1], q[maxi(i - 1, 0)], q[mini(i + 2, q.size() - 1)], k / 2.0))
	l.append(q[-1])
	var n := l.size() - 1
	var heel := 0.0
	for i in n: heel += l[i].distance_to(l[i + 1])
	var strepen: Array = [3.0, 7.0] if heel > 13.0 and absf(l[n].y - l[n - 1].y) > 0.1 else [3.0]
	var af := 0.0
	var zicht := (Vector3(1, 0.7, 1) if not achter else Vector3(-1, 0.7, 1)).normalized()
	for i in n:
		var a := l[i]
		var b := l[i + 1]
		var voor := af
		af += a.distance_to(b)
		a.y = maxf(a.y, laag)
		b.y = maxf(b.y, laag)
		var langs := b - a
		if langs.length() < 0.05: langs = Vector3(0, -0.05, 0)
		var dwars := langs.cross(zicht)
		if dwars.length() < 0.02: dwars = Vector3(1, 0, -1)
		_blad((a + b) * 0.5, langs, dwars, Vector3(langs.length() * 0.5 + 0.9, breed, 0.75), SJAAL, g, 0.3)
		for st: float in strepen:                 # zoveel maten van het eind een streep
			var w := heel - st
			if w > voor and w <= af: _vlek.append([Transform3D(_vlak(langs, dwars), a.lerp(b, (w - voor) / maxf(af - voor, 0.01))).affine_inverse(), Vector3(0.95, 5, 5), STREEP, g])
	var e := l[n]
	e.y = maxf(e.y, laag)
	var r := (e - l[n - 1]).normalized()
	var d := r.cross(zicht).normalized()
	for f in [-1, 0, 1]: _staf(e, e + r * 1.9 + d * f * 1.05, 0.5, 0.35, SJAAL_D, g, 0.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var k: Color = C["b"]
	var open := 1.0 if int(p["mond"]) in [1, 3, 4] else 0.0
	_bol(Vector3(0, 0.6, 0), Vector3(4.5, 4.5, 4.5), k, "kop")
	_staf(Vector3(1.6, -0.6, 0), Vector3(6.8, -3.0, 0), 3.7, 2.9, k, "kop", 1.6)
	_bol(Vector3(7.7, -3.3, 0), Vector3(3.0, 2.9, 3.5), C["l"], "kop", 0.8)
	_bol(Vector3(6.6, -5.5 - open, 0), Vector3(3.1, 1.8, 2.9), C["l"], "kop", 0.8)
	_kleur(Vector3(6.0, -5.4, 0), Vector3(5.0, 2.2, 4.6), C["l"], "kop")
	_staf(Vector3(-3.6, -0.6, 0), Vector3(-3.4, 2.8, 0), 1.5, 1.4, KUIF, "kuif", 0.4)
	_staf(Vector3(-3.4, 2.8, 0), Vector3(-1.4, 5.0, 0), 1.4, 0.9, KUIF, "kuif", 0.4)
	for kant: float in [-1.0, 1.0]:
		var g := "hoorn%d" % kant
		_staf(Vector3(-0.5, 4.2, kant * 1.9), Vector3(-1.1, 8.0, kant * 2.5), 1.15, 0.95, k, g)
		_bol(Vector3(-1.2, 8.9, kant * 2.6), Vector3(1.6, 1.5, 1.6), KNOP, g, 0.2)
		_oor(kant, s)
	_wijs("oog_ver", Vector3(3.9, 1.3, -3.0 if int(p["oog"]) != 4 else -2.7))
	_wijs("oog", Vector3(3.7, 1.3, 3.2))
	_wijs("neus", Vector3(10.2, -2.0, 0))
	_wijs("bek", Vector3(9.9, -4.9, 0))
	_wijs("wang", Vector3(3.8, -1.9, 3.9))
	_wijs("wang_ver", Vector3(4.3, -1.9, -3.7))
	_wijs("hoorn", Vector3(-1.2, 10.4, 0))

## Oren als spitse bladeren, opzij.
func _oor(kant: float, s: Dictionary) -> void:
	var g := "oor%d" % kant
	var w := Vector3(float(s["oor"][1]) - 0.15, s["oor"][0], kant).normalized()
	var voet := Vector3(-1.0, 2.4, kant * 3.6)
	var dwars := w.cross(_T.basis.inverse() * (Vector3(-1, 1, 1) if achter else Vector3(1, 1, 1)))
	_blad(voet + w * 3.7, w, dwars, Vector3(4.6, 2.0, 0.95), C["b"], g, 0.0)
	if achter: return
	var b := _vlak(w, dwars)
	var plat := b.z if (_T.basis * b.z).dot(Vector3.ONE) > 0.0 else -b.z
	_vlek.append([(_T * Transform3D(b, voet + w * 3.9 + plat * 0.9)).affine_inverse(), Vector3(3.2, 1.15, 1.4), C["e"], g])

# ------------------------------------------------------------------------------ de vlakken

func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var nr := {}
	for q: Dictionary in _vorm: if not nr.has(q["g"]): nr[q["g"]] = nr.size()
	var per := {}
	for b: Dictionary in _bot: per.get_or_add(nr[b["g"]], []).append(b)
	if per.is_empty(): return z
	var gr: PackedInt32Array = z["gr"]
	var t: PackedFloat32Array = z["t"]
	for y in z["h"]:
		for x in z["b"]:
			var j: int = y * int(z["b"]) + x
			if not per.has(gr[j]) or z["kl"][j] != C["b"]: continue
			var i: float = (y + int(z["y0"]) + 0.5) / SY
			var u: float = (x + int(z["x0"]) + 0.5) / SX
			var diep := t[j] - i / 3.0
			var q := Vector3((i + u) * 0.5 + diep, diep, (i - u) * 0.5 + diep)
			if zicht == 1: q = Vector3(-q.z, q.y, q.x)
			z["kl"][j] = _vlakkleur(q, per[gr[j]])
	return z

## Welke kleur heeft dit punt van zijn vel? Een vlak, of de lichte naad ertussen.
func _vlakkleur(q: Vector3, botten: Array) -> Color:
	var beste := 1e9
	var b: Dictionary
	var s := 0.0
	var m := Vector3.ZERO
	var stuk := 0
	for w: Dictionary in botten:
		var p_: PackedVector3Array = w["p"]
		var l := 0.0
		for k in p_.size() - 1:
			var ab := p_[k + 1] - p_[k]
			var f := clampf((q - p_[k]).dot(ab) / maxf(ab.length_squared(), 1e-5), 0.0, 1.0)
			var af: float = q.distance_to(p_[k] + ab * f) - float(w["r"])
			if af < beste: beste = af; b = w; s = l + f * ab.length(); m = p_[k] + ab * f; stuk = k
			l += ab.length()
	if s > float(b["tot"]): return C["b"]
	var as_: Vector3 = (b["p"][stuk + 1] - b["p"][stuk]).normalized()
	var zij: Vector3 = b["zij"][stuk]
	var d := q - m
	var hoek := atan2(d.dot(zij), d.dot(zij.cross(as_)))
	if cos(hoek) < float(b["buik"]): return C["b"]
	var n: int = b["n"]
	var cel: float = b["cel"]
	var breed: float = TAU * float(b["r"]) / n
	var u := s / cel
	var v := fposmod(hoek / TAU * n, n)
	var d1 := 99.0
	var d2 := 99.0
	var wie := 0
	for iu in range(floori(u) - 1, floori(u) + 2):
		for iv in range(floori(v) - 2, floori(v) + 2):
			var rv := posmod(iv, n)
			var pu := iu + 0.5 + (Ruis.punt(iu, rv, b["zaad"]) - 0.5) * 0.62
			var pv := iv + 0.5 + (Ruis.punt(iu, rv, int(b["zaad"]) + 7) - 0.5) * 0.62 + (0.5 if posmod(iu, 2) == 1 else 0.0)
			var af := Vector2((u - pu) * cel, (v - pv) * breed).length()
			if af < d1: d2 = d1; d1 = af; wie = Ruis.heel(iu, rv, int(b["zaad"]) + 13)
			elif af < d2: d2 = af
	if (d2 - d1) * 0.5 < float(b["naad"]): return C["b"]
	return VLAK if wie % 3 != 0 else VLAK_D

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	9: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XXXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", "hhhhh", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["hhhh", "hhhh", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["lmmml", ".mttm", "..mm."], 2: [".lll.", "l...l"], 3: [".mmm.", "mmmmm", "mtttm", ".mmm."], 4: [".mmm.", "mtttm", ".ttt."]}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _kl() -> Dictionary:
	var huid: Color = C["b"]
	return {"X": Color("#40302A"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": huid, "d": huid.darkened(0.14), "r": Color("#F3A48C"), "b": Color("#A66A42"), "N": Color("#8C6250"), "l": Color("#A9745A"), "m": MOND, "t": TONG}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var K := _kl()
	if oog != 4:
		_erop(img, z, "wang", ["rrr", "rrr"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr", "rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog in [0, 9, -1, 2]:                      # lange wimpers, aan de buitenkant
		var y: int = {0: -1, 9: -1, -1: 0, 2: 1}[oog]
		_erop(img, z, "oog", ["X.", ".X"], K, o, spiegel, Vector2i(-3, y - 2))
		_erop(img, z, "oog", ["X"], K, o, spiegel, Vector2i(-4, y))
		_erop(img, z, "oog_ver", ["X"], K, o, spiegel, Vector2i(2, y - 2))
	if oog in [0, 9, 2, 3]:                       # wenkbrauwen die vanzelf sorry zeggen: aan de binnenkant hoog
		var hoog := -6 if oog != 3 else -4
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, hoog + (0 if oog != 2 else 1)))
		_erop(img, z, "oog_ver", ["bb..", "..b.", "...b"], K, o, spiegel, Vector2i(0, hoog + (0 if oog != 2 else 1)))
	_erop(img, z, "neus", ["N....N", "N....N"], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [1, 3, 4] else 0))

## {bek, rug, hoorn}: per richting [x, y] in kunstpixels vanaf het voetpunt. `hoorn` is het hoogste punt: daar stoot hij zich.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "hoorn": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
