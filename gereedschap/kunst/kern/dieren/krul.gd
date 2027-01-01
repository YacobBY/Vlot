# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
const Zet := preload("res://kern/dieren/_zet.gd")
## KRUL DE SLAK, het maatje van Hup. Klein en roomkleurig, met een groot oranje huisje met een spiraal, en zijn ogen op steeltjes. Hij heeft alle tijd.
## Hij heeft geen poten: wijzen en zwaaien doet hij met een oogsteeltje. Lopen is uitrekken (loopA, lang) en zijn huisje bijtrekken (loopB, kort, met een bult); loopM zit ertussenin.
##   binnen (A, M, B)   doe("binnen"): hij trekt zich terug, dan is er alleen een huisje, en dan kijkt er een oog uit. Zo blijft hij zitten
##   binnen_praat (A, B), binnen_knipper   in zijn huisje, met een oog eruit: hij praat, en hij knippert
##   hupje (A, M, B)    voor de stapstenen: inveren, de lucht in, en landen. Zo groot als een duim. (Niet `hup` noemen: aan een hupA ziet het spel dat een dier hippend loopt, zoals Stip.)
##   krul@binnen        voor het spel een eigen dier, in hetzelfde vel: hij zit in zijn huisje en praat, knippert en kijkt met een oog naar buiten; slaapt = alleen een huisje
##   klop (A, B)        er klopt iemand op zijn huisje: het wiebelt, en met een oog kijkt hij om
##   krul@pan           Krul met een pan op zijn kop, tegen de regen (krul@pan.gd)
## Ankers in de .json: bek (daar komen zijn klanken uit), rug (bovenop zijn huisje) en huis (midden op zijn huisje, waar je klopt).
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel. Alles wat een houding anders maakt staat in DOE.

const ORANJE := Color("#F2A052")
const ORANJE_L := Color("#FBC383")
const NAAD := Color("#B4603C")
const RAND := Color("#FFE3B4")                 ## de lip van zijn huisje
const DIEP := Color("#7A4236")                 ## het donker binnenin
const OOGWIT := Color("#FFFDF6")

const HUIS_R := Vector3(6.5, 7.3, 4.8)         ## halve lengte, hoogte en dikte
const WINDING := 0.365                         ## hoe breed een winding is (van de straal); 0,365 geeft er ruim twee en een half

## kop: waar het midden van zijn kop is; knik (voorover), draai (naar de kijker) en scheef; voor en staart: waar zijn voet begint en eindigt; huis: het midden van zijn huisje [vooruit, omhoog, voorover];
## bult: hoe hoog zijn rug voor het huisje opbolt; gluurt en oogje: er steekt een oog uit, en waar het heen schuift; ver en dicht: zijn oogsteeltjes [vooruit, omhoog, naar buiten, hoe ver hij doorbuigt]; in: 0 buiten, 1 helemaal binnen; op: van de vloer; plet: hoe hoog zijn huisje is (inveren); om: zijn ene oog kijkt om.
const STIL := {"kop": [7.8, 8.8], "knik": 0.0, "draai": 0.52, "scheef": 0.0, "voor": 7.4, "staart": -12.6, "huis": [-3.6, 8.9, 0.0], "bult": 0.0, "ver": [0.8, 7.0, 1.5, 0.3], "dicht": [0.2, 7.0, 1.7, 0.3], "in": 0.0, "adem": 0.0, "op": 0.0, "plet": 1.0}
const DOE := {
	"kijk": {"kop": [8.0, 9.4], "draai": 0.30, "scheef": -0.12, "ver": [2.6, 7.6, 1.2, 0.6], "dicht": [-0.6, 5.4, 3.0, -0.3]},
	"praatA": {"kop": [8.2, 9.4], "knik": -0.08, "ver": [0.8, 7.3, 1.8, 0.4], "dicht": [0.2, 7.3, 2.0, 0.4]},
	"praatB": {"kop": [7.9, 8.6], "knik": 0.03},
	"blijA": {"kop": [7.6, 9.8], "knik": -0.08, "scheef": 0.10, "ver": [0.4, 6.8, 2.8, 0.9], "dicht": [0.0, 6.8, 2.8, 0.9]},
	"blijB": {"kop": [7.8, 10.6], "knik": -0.08, "scheef": -0.10, "ver": [0.4, 7.2, 2.2, 0.9], "dicht": [0.0, 7.2, 2.2, 0.9], "huis": [-3.6, 9.1, 0.05]},
	"juichA": {"kop": [6.4, 13.2], "knik": -0.22, "voor": 6.0, "ver": [0.4, 8.0, 3.0, 0.8], "dicht": [0.0, 8.0, 3.0, 0.8], "huis": [-3.8, 8.7, -0.14]},
	"juichB": {"kop": [7.0, 11.6], "knik": -0.14, "voor": 6.4, "ver": [0.4, 6.6, 4.0, 0.6], "dicht": [0.0, 6.6, 4.0, 0.6], "huis": [-3.6, 8.7, -0.08]},
	"schrikA": {"kop": [4.8, 11.2], "knik": -0.20, "voor": 5.4, "staart": -10.6, "ver": [0.0, 8.0, 2.6, 0.0], "dicht": [-0.4, 8.0, 2.6, 0.0], "huis": [-3.6, 9.5, -0.16]},
	"schrikB": {"kop": [4.4, 9.0], "knik": -0.10, "voor": 5.6, "staart": -10.2, "ver": [0.2, 4.8, 2.0, 0.0], "dicht": [-0.2, 4.8, 2.0, 0.0], "huis": [-3.2, 8.6, -0.06]},
	"sip": {"kop": [8.2, 6.4], "knik": 0.22, "ver": [4.4, 2.6, 2.2, 1.5], "dicht": [2.8, 2.6, 3.2, 1.5], "huis": [-3.2, 8.5, 0.06]},
	"wijs": {"kop": [10.4, 8.6], "knik": 0.02, "draai": 0.40, "voor": 9.0, "ver": [9.0, 3.2, 0.0, 0.0], "dicht": [0.0, 6.6, 1.9, 0.3]},
	"wuifA": {"kop": [7.8, 9.2], "scheef": -0.10, "dicht": [-0.2, 5.8, 6.0, 0.5], "ver": [0.8, 7.0, 1.4, 0.3]},
	"wuifB": {"kop": [7.8, 9.2], "scheef": -0.06, "dicht": [0.4, 8.0, 1.2, 0.3], "ver": [0.8, 7.0, 1.8, 0.3]},
	"zit": {"kop": [6.0, 7.4], "voor": 5.8, "staart": -9.8, "huis": [-3.2, 7.8, 0.0], "ver": [0.8, 6.2, 1.5, 0.3], "dicht": [0.2, 6.2, 1.7, 0.3]},
	"loopA": {"kop": [12.8, 7.2], "knik": 0.06, "voor": 11.8, "staart": -14.6, "huis": [-4.0, 8.1, -0.12], "ver": [3.0, 6.0, 1.5, 0.6], "dicht": [2.4, 6.0, 1.7, 0.6]},
	"loopM": {"kop": [10.2, 8.2], "voor": 9.4, "staart": -12.4, "huis": [-3.4, 8.7, 0.0], "ver": [1.6, 6.6, 1.5, 0.4], "dicht": [1.0, 6.6, 1.7, 0.4]},
	"loopB": {"kop": [7.0, 9.6], "knik": -0.04, "voor": 6.0, "staart": -8.6, "huis": [-2.8, 10.4, 0.14], "bult": 2.6, "ver": [-0.6, 7.2, 1.6, -0.2], "dicht": [-1.2, 7.2, 1.8, -0.2]},
	"hap1": {"kop": [9.4, 5.4], "knik": 0.36, "voor": 8.0, "ver": [-0.8, 6.4, 1.8, -0.4], "dicht": [-1.4, 6.4, 2.0, -0.4]},
	"hap2": {"kop": [9.8, 4.6], "knik": 0.50, "voor": 8.0, "ver": [-1.6, 6.4, 1.8, -0.4], "dicht": [-2.2, 6.4, 2.0, -0.4]},
	"slaaptA": {"kop": [7.0, 4.4], "knik": 0.14, "voor": 5.8, "staart": -10.0, "huis": [-3.2, 7.6, 0.06], "ver": [3.0, 1.0, 3.4, 1.0], "dicht": [1.0, 0.8, 4.6, 1.0]},
	"slaaptB": {"kop": [7.0, 4.7], "knik": 0.10, "voor": 5.8, "staart": -10.0, "huis": [-3.2, 7.9, 0.06], "ver": [3.0, 1.3, 3.4, 1.0], "dicht": [1.0, 1.1, 4.6, 1.0], "adem": 1.0},
	"binnenA": {"kop": [5.0, 5.4], "knik": 0.10, "voor": 5.0, "staart": -8.2, "huis": [-2.4, 7.6, 0.0], "ver": [0.6, 3.8, 1.4, 0.0], "dicht": [0.0, 3.8, 1.6, 0.0], "in": 0.5},
	"binnenM": {"in": 1.0, "huis": [-1.0, 7.0, 0.12]},
	"binnenB": {"in": 1.0, "huis": [-1.0, 7.0, 0.0], "gluurt": 1.0},
	"binnen_praatA": {"in": 1.0, "huis": [-1.0, 7.0, -0.05], "gluurt": 1.0, "oogje": [0.8, 1.6]},
	"binnen_praatB": {"in": 1.0, "huis": [-1.0, 7.0, 0.0], "gluurt": 1.0, "oogje": [-0.2, -0.6]},
	"klopA": {"kop": [7.8, 9.0], "draai": 0.70, "scheef": 0.06, "ver": [0.6, 7.4, 1.2, 0.3], "dicht": [-6.0, 7.6, 2.6, -1.2], "huis": [-3.6, 8.9, -0.14], "om": 1},
	"klopB": {"kop": [7.8, 9.0], "draai": 0.70, "scheef": 0.06, "ver": [0.6, 7.4, 1.2, 0.3], "dicht": [-6.4, 7.0, 2.6, -1.2], "huis": [-3.6, 8.9, 0.12], "om": 1},
	"hupjeA": {"kop": [5.6, 6.2], "knik": 0.10, "voor": 5.4, "staart": -8.8, "huis": [-3.0, 7.3, -0.06], "plet": 0.92, "ver": [0.6, 4.6, 1.9, 0.2], "dicht": [0.0, 4.6, 2.1, 0.2]},
	"hupjeM": {"kop": [8.6, 10.6], "knik": -0.16, "voor": 7.2, "staart": -11.0, "huis": [-3.2, 9.4, 0.10], "plet": 1.05, "ver": [-1.8, 7.2, 1.7, -0.6], "dicht": [-2.4, 7.2, 1.9, -0.6], "op": 4.6},
	"hupjeB": {"kop": [7.8, 5.8], "knik": 0.06, "voor": 8.2, "staart": -12.8, "huis": [-3.2, 7.4, 0.05], "plet": 0.90, "ver": [2.0, 5.0, 3.6, 0.9], "dicht": [1.2, 5.0, 3.8, 0.9]},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F9E8C8"), "d": Color("#DDBF92"), "e": ORANJE, "l": Color("#FFF7E6")},
		"loop": [0.34, 0.30, 0.0],                    # traag, en zonder wip: hij schuift
		"staat": "twee",
		"plek": "beekweg",
		"eigen": {
			"binnenA": {"oog": 3}, "binnenM": {}, "binnenB": {}, "binnen_praatA": {}, "binnen_praatB": {}, "binnen_knipper": {"oog": 3},
			"klopA": {}, "klopB": {}, "hupjeA": {"oog": 0}, "hupjeM": {"oog": 1, "mond": 1}, "hupjeB": {"oog": 3, "mond": 0},
		},
		"ook": {
			"krul@binnen/rust": "binnenB", "krul@binnen/knipper": "binnen_knipper", "krul@binnen/kijk": "binnen_praatA", "krul@binnen/praatA": "binnen_praatA", "krul@binnen/praatB": "binnen_praatB", "krul@binnen/zit": "binnenB",
			"krul@binnen/blijA": "binnen_praatA", "krul@binnen/blijB": "binnenB", "krul@binnen/schrikA": "binnenM", "krul@binnen/schrikB": "binnenM", "krul@binnen/slaaptA": "binnenM", "krul@binnen/slaaptB": "binnenM", "krul@binnen/stil": "binnenM",
		},
	}

func _begin(naam: String) -> Dictionary:
	if naam == "binnen_knipper": naam = "binnenB"
	return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	var s := doet
	var binnen: bool = float(s["in"]) >= 1.0
	_huisje(s)
	if binnen: _gluurt(s)
	else: _slak(s)
	if float(s["op"]) > 0.0: Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(0, s["op"], 0)))
	_ruim.assign([Vector3(16, 26, 0), Vector3(-12, 26, 0), Vector3(12, 0, 6)])

func _slak(s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var a: float = s["staart"]
	var v: float = s["voor"]
	var kop := Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop += Vector3(-1.4, -0.6, 0)
	var b: Color = C["b"]
	var bult: float = s["bult"]
	# een platte voet, breed van voren en met een punt achteraan
	_bol(Vector3(v - 4.6, 1.5, 0), Vector3(5.0, 1.9, 3.5), b, "lijf")
	_staf(Vector3(v - 4.6, 1.7 + bult * 0.4, 0), Vector3(lerpf(v, a, 0.62), 1.7, 0), 2.2, 2.0, b, "lijf", 1.5)
	_staf(Vector3(lerpf(v, a, 0.62), 1.6, 0), Vector3(lerpf(v, a, 0.82), 1.2, 1.4), 2.0, 1.5, b, "lijf", 1.5)
	_staf(Vector3(lerpf(v, a, 0.82), 1.2, 1.4), Vector3(a + 0.8, 0.8, 3.4), 1.5, 0.6, b, "lijf", 1.5)
	if bult > 0.0: _bol(Vector3(v - 4.2, 3.0 + bult, 0), Vector3(3.6, 3.4, 3.3), b, "lijf", 3.0)
	# zijn hals
	_staf(Vector3(v - 4.2, 3.0, 0), kop + Vector3(-1.4, -1.8, 0), 3.0, 2.9, b, "lijf", 3.0)
	_kleur(Vector3(0, 0, 0), Vector3(40, 0.85, 40), C["l"], "lijf")
	_kop(_stelsel(kop, s["knik"], (float(s["draai"]) if not achter else -0.40), s["scheef"]))

## Zijn kop: een ronde bol met een gezichtje, en daarboven twee steeltjes met een oog.
func _kop(t: Transform3D) -> void:
	_T = t
	var b: Color = C["b"]
	_bol(Vector3(0, 0, 0), Vector3(4.2, 3.9, 4.3), b, "kop")
	_bol(Vector3(1.0, -0.9, 0), Vector3(3.6, 2.9, 3.9), b, "kop", 1.5)
	_wijs("bek", Vector3(4.6, -1.0, 0))
	_wijs("wang", Vector3(3.5, -0.3, 3.0))
	_wijs("wang_ver", Vector3(3.8, -0.3, -2.8))
	var oog := int(p["oog"])
	for kant: float in [-1.0, 1.0]:
		var w: Array = doet["ver"] if kant < 0.0 else doet["dicht"]
		var g := "steel%d" % kant
		var van := Vector3(steelvoet.x, steelvoet.y, kant * steelvoet.z)
		var naar := van + Vector3(w[0], w[1] * steelmaat.y, (w[2] + steelmaat.x) * kant)
		var knie := van.lerp(naar, 0.5) + Vector3(0, float(w[3]) * 1.6, float(w[3]) * -1.0 * kant)
		_staf(van, knie, 1.15, 0.85, b, "kop", 1.0)
		_staf(knie, naar, 0.85, 0.80, b, g, 0.5)
		_oogbol(naar, kant, oog)
	_op_kop(t)

var steelvoet := Vector3(0.6, 2.4, 1.6)         ## waar zijn steeltjes uit zijn kop komen
var steelmaat := Vector2(0.0, 1.0)              ## hoeveel verder ze uit elkaar staan, en hoe lang ze zijn

## Iets op zijn kop (krul@pan.gd).
func _op_kop(_t: Transform3D) -> void: pass

func _oogbol(m: Vector3, kant: float, oog: int) -> void:
	var g := "bol%d" % kant
	var r := 2.05 if oog != 4 else 2.45
	var dicht := oog in [1, 3] or achter                                                   # van achteren is het een gewoon bolletje
	_bol(m, Vector3.ONE * r, OOGWIT if not dicht else C["b"], g)
	if oog == 2 and not achter: _kleur(m + Vector3(0, 1.9, 0), Vector3(4, 1.9, 4), (C["b"] as Color).darkened(0.10), g)               # zware oogleden
	var blik := Vector3(r * 0.8, 0.25, 0) if not (doet.has("om") and kant > 0.0) else _T.basis.inverse() * Vector3.ONE.normalized() * r * 0.95      # omkijken: midden op de bol, en in _gezicht een eindje opzij
	_wijs("oog_ver" if kant < 0.0 else "oog", m + blik)

# ------------------------------------------------------------------------------ zijn huisje

var _huis := Transform3D.IDENTITY               ## van een punt in de wereld naar een punt op zijn huisje

func _huisje(s: Dictionary) -> void:
	var h: Array = s["huis"]
	var r := HUIS_R * (1.0 + float(s["adem"]) * 0.03) * Vector3(2.0 - float(s["plet"]), s["plet"], 2.0 - float(s["plet"]))
	# een beetje naar de kijker gedraaid, dan zie je de spiraal goed
	var t := Transform3D(Basis(Vector3.UP, 0.36 if not achter else -0.40) * Basis(Vector3.RIGHT, -0.16) * Basis(Vector3.BACK, -float(h[2])), Vector3(h[0], h[1], 0))
	_T = t
	_bol(Vector3.ZERO, r, ORANJE, "huis")
	_huis = (Transform3D(Basis.IDENTITY, Vector3(0, s["op"], 0)) * t).affine_inverse()
	# de laatste winding komt naar voren, en daar zit de opening
	_bol(Vector3(3.4, -3.4, 0.2), Vector3(4.2, 3.6, 4.3), ORANJE, "huis", 2.0)
	_wijs("rug", Vector3(-0.6, r.y + 0.4, 0))
	_wijs("huis", Vector3(0, 0, r.z))
	if float(s["in"]) >= 1.0:
		_bol(Vector3(5.4, -3.3, 0.4), Vector3(2.0, 3.6, 4.4), RAND, "rand", 0.0, Vector3(0, 0, 0.25))
		_kleur(Vector3(7.6, -3.4, 0.5), Vector3(2.2, 2.6, 3.2), DIEP, "rand", Vector3(0, 0, 0.25))
	else: _bol(Vector3(5.0, -3.6, 0.2), Vector3(1.7, 3.3, 4.2), RAND, "rand")

## Helemaal binnen. Bij binnenB steekt er een oog uit.
func _gluurt(s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var g: float = s.get("gluurt", 0.0)
	_wijs("bek", Vector3(8.0, 3.6, 0.4))
	if g <= 0.0:
		_bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, C["b"], "kop")
		for n: String in ["oog", "oog_ver", "wang", "wang_ver"]: _wijs(n, Vector3(0, -60, 0))
		return
	var van := Vector3(5.2, 3.4, -0.2)
	var naar := Vector3(9.4, 10.2, -0.8)
	var knie := Vector3(8.8, 4.8, -0.2)
	if achter: naar = Vector3(9.4, 9.0, 0.0)
	naar += Vector3(s.get("oogje", [0.0, 0.0])[0], s.get("oogje", [0.0, 0.0])[1], 0)
	_staf(van, knie, 1.25, 1.0, C["b"], "kop", 0.4)
	_staf(knie, naar, 1.0, 0.85, C["b"], "kop", 0.6)
	_T = _stelsel(naar, 0.0, 0.5 if not achter else -0.4)
	_oogbol(Vector3.ZERO, 1.0, int(p["oog"]))
	_T = Transform3D.IDENTITY
	for n: String in ["oog_ver", "wang", "wang_ver"]: _wijs(n, Vector3(0, -60, 0))

## De spiraal: elke winding is een bolle buis, met een donkere naad ertussen. Per beeldpunt kijken we waar op het huisje het ligt, en draaien we de vorm een beetje mee.
func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var delen: Array = []
	for v_: Dictionary in _vorm: if not v_["g"] in delen: delen.append(v_["g"])
	var gn := delen.find("huis")
	var om := _huis.basis.inverse()
	for y: int in z["h"]:
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] != gn: continue
			var u: float = (x + z["x0"] + 0.5) / SX
			var i: float = (y + z["y0"] + 0.5) / SY
			var som: float = z["t"][j] * 3.0
			var qy := (som - i) / 3.0
			var q := Vector3((som - qy + u) * 0.5, qy, (som - qy - u) * 0.5)
			if zicht == 1: q = Vector3(-q.z, q.y, q.x)
			var l := _huis * q
			var r := Vector2(l.x / HUIS_R.x, l.y / HUIS_R.y)
			var straal := r.length()
			var f := fposmod(pow(straal, 0.82) / WINDING + r.angle() / TAU + 0.62, 1.0)
			var n: Vector3 = z["n"][j]
			if zicht == 1: n = Vector3(-n.z, n.y, n.x)
			if l.z > -0.6 and straal < 1.06:
				if straal > 0.12:
					var uit := (om * Vector3(r.x, r.y, 0)).normalized()
					n = (n + uit * (f * 2.0 - 1.0) * 0.95).normalized()
					z["kl"][j] = NAAD if f < 0.17 else (ORANJE_L if f > 0.42 and f < 0.72 else ORANJE)
				else: z["kl"][j] = NAAD
			z["n"][j] = n if zicht == 0 else Vector3(n.z, n.y, -n.x)
	return z

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["....", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [[".....", ".....", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["....", "....", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [[".XX.", "XXoX", "XXXX", ".XX."], [".XX.", "XXoX", "XXXX", ".XX."]],
}

const MOND_RIJ := {"0": ["l...l", ".lll."], "1": ["m....m", "mmmmmm", ".mttm.", "..mm.."], "2": [".ll.", "l..l"], "3": [".mm.", "mMMm", "mttm", ".mm."], "juich": ["mmmmmm", "mMMMMm", "mttttm", ".mttm.", "..mm.."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Ogen.OOG, "o": Color.WHITE, "p": Color("#F6B4A2"), "l": Color("#A9785A"), "m": MOND, "M": MOND.darkened(0.2), "t": TONG}
	var oog := int(p["oog"])
	var binnen: bool = float(doet["in"]) >= 1.0
	if not binnen:
		_erop(img, z, "wang", ["ppp", "ppp"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["pp", "pp"], K, o, spiegel)
		_rij(img, z, "bek", MOND_RIJ["juich" if oog == 1 and int(p["mond"]) == 3 else str(int(p["mond"]))], K, o, spiegel)
		_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	if not binnen or doet.has("gluurt"): _rij(img, z, "oog", OOG[oog][0], K, o, spiegel, Vector2i(-2, 0) if doet.has("om") else Vector2i.ZERO)

## {bek, rug, huis}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "huis": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
