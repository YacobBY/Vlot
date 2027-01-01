# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## GANS, de poortwachtster van Regelrecht (Tenzij, het winterverhaal *Enz.*). Ze heet `poortgans`, want `gans` is al van Leesspel. Een brandgans: zwarte hals, wit gezicht, grijze vleugels met strepen. Zulke ganzen komen elke
## winter van buiten, en zij houdt iedereen tegen die van buiten is. Rode oorwarmers, een bos kaartjes aan een touwtje om haar nek, en een blik als een stempel.
##   halt (A en B)      een vleugel naar voren: tot hier
##   hangt (A en B)     ze hangt iets een kaartje om, met haar lange nek;  zoekt (A en B)  in haar bos kaartjes
##   lezen              haar snavel wijst omhoog, naar het bord;  omlaag  ze kijkt naar haar eigen poten. Allebei ook met _knipper, _praatA en _praatB
##   likt (A en B)      aan een ijspegel: B haar snavel blijft niet zitten
##   poot (A en B)      eerst de ene poot omhoog, dan de andere (op de rand van de vuurkorf)
## De kaartjes zijn leeg: het spel zet er zelf letters op.
## In het wit, zoals de schrijver haar eerst zag: poortgans@wit.gd.
##   poortgans@om       met een kaartje om haar eigen nek: van buiten. Voor het spel een dier als elk ander (rust, knipper, praat, loop, omlaag)
## Hoe een vleugel opengaat komt van de eend (eend.gd). Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const ZWART := Color("#3E4358")
const ZWART_D := Color("#2E3247")
const WIT_ := Color("#FFFBF1")
const GRIJS := Color("#A9B4C4")
const GRIJS_D := Color("#6F7B92")
const GRIJS_L := Color("#D6DEE8")
const SNAVEL_ := Color("#5A6079")
const SNAVEL_D := Color("#434860")
const POOT_ := Color("#565C74")
const KEEL := Color("#9C4450")
const ROOD := Color("#C9544C")
const ROOD_D := Color("#9C3A42")
const TOUW := Color("#B98A55")
const KAART := Color("#FFF3D2")
const INKT := Color("#2F2A33")

## Zie nachtegaal.gd. kop: [vooruit, omhoog, opzij] vanaf rust; kaart: 1 een kaartje in haar snavel; tong: 1 eruit; om: een kaartje om haar eigen nek.
const STIL := {"op": 0.0, "laag": 0.0, "bol": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "dicht": [], "ver": [], "til": 0.0,
	"voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "staart": [0.20, 0.0], "stand": "op"}
const DOE := {
	"kijk": {"kop": [-0.3, 0.8, 0.0], "draai": -0.34, "scheef": -0.08},
	"praatA": {"kop": [0.2, 0.5, 0.0], "knik": -0.08, "bek": 2.0}, "praatB": {"knik": 0.03, "bek": 0.4},
	"wijs": {"ver": [1.0, 0.30, 0.45], "kop": [-0.2, 0.3, 0.0]},
	"wuifA": {"ver": [0.15, 1.0, 0.85], "scheef": 0.06}, "wuifB": {"ver": [0.60, 0.55, 0.95], "scheef": 0.02},
	"blijA": {"til": 1.0, "kop": [0.0, 0.6, 0.0], "scheef": 0.10, "staart": [0.55, -0.35]}, "blijB": {"til": 1.8, "op": 0.5, "kop": [0.0, 1.0, 0.0], "scheef": -0.08, "staart": [0.55, 0.35]},
	"juichA": {"op": 3.0, "dicht": [-0.40, 1.10, 0.55], "ver": [0.22, 1.0, 0.80], "bek": 2.4, "kop": [0.0, 0.8, 0.0], "knik": -0.16, "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5]}, "juichB": {"dicht": [-0.10, 0.35, 1.0], "ver": [0.05, 0.45, 1.0], "bek": 1.0, "kop": [0.0, 0.3, 0.0]},
	"schrikA": {"op": 2.4, "helt": -0.12, "kop": [-1.4, 1.8, 0.0], "dicht": [-0.35, 0.70, 1.0], "ver": [0.10, 0.70, 1.0], "bek": 1.8, "voetd": [1.4, 0.0, 0.5], "voetv": [0.2, 0.8, 0.5], "staart": [0.80, 0.0]}, "schrikB": {"helt": -0.08, "kop": [-1.2, 0.9, 0.0], "dicht": [-0.30, -0.05, 1.0], "ver": [0.10, 0.05, 1.0], "bek": 1.2, "staart": [0.60, 0.0]},
	"sip": {"helt": 0.06, "kop": [1.8, -6.0, 0.0], "knik": 0.34, "staart": [-0.20, 0.0]},
	"zit": {"stand": "zit"},
	"loopA": {"rol": 0.09, "kop": [0.9, -0.2, 0.0], "voetv": [3.0, 0.9, 0.35], "voetd": [-1.6, 0.0, -0.15], "staart": [0.24, -0.25]}, "loopM": {"op": 0.5, "kop": [0.1, 0.3, 0.0], "voetd": [0.6, 1.0, -0.2]}, "loopB": {"rol": -0.09, "kop": [0.9, -0.2, 0.0], "voetd": [2.0, 0.9, 0.35], "voetv": [-1.6, 0.0, -0.15], "staart": [0.24, 0.25]},
	"hap1": {"helt": 0.30, "kop": [5.0, -14.0, 0.0], "knik": 0.50}, "hap2": {"helt": 0.36, "kop": [5.4, -16.8, 0.0], "knik": 0.70, "bek": 0.8},
	"slaaptA": {"stand": "zit", "kop": [-2.6, -9.6, 0.6], "knik": 0.16, "draai": 0.10, "bol": 0.3}, "slaaptB": {"stand": "zit", "kop": [-2.6, -9.1, 0.6], "knik": 0.12, "draai": 0.10, "bol": 0.8},
	"haltA": {"ver": [1.0, 0.10, 0.50], "kop": [-0.6, 0.6, 0.0], "knik": -0.04}, "haltB": {"ver": [1.0, 0.42, 0.42], "kop": [-0.8, 1.0, 0.0], "knik": -0.10, "bek": 1.8},
	"hangtA": {"helt": 0.14, "kop": [4.8, -4.0, 0.0], "knik": 0.16, "kaart": 1}, "hangtB": {"helt": 0.22, "kop": [7.2, -7.4, 0.0], "knik": 0.34, "kaart": 2, "bek": 0.8},
	"zoektA": {"kop": [1.6, -9.0, 0.3], "knik": 0.94, "draai": 0.12}, "zoektB": {"kop": [1.8, -9.6, 1.0], "knik": 1.00, "draai": 0.26, "scheef": 0.12},
	"lezen": {"kop": [-0.6, 0.8, 0.0], "knik": -0.74, "draai": -0.30}, "lezen_knipper": {"als": "lezen"}, "lezen_praatA": {"als": "lezen", "bek": 1.8}, "lezen_praatB": {"als": "lezen", "bek": 0.4},
	"omlaag": {"kop": [2.8, -6.4, 0.0], "knik": 0.80}, "omlaag_knipper": {"als": "omlaag"}, "omlaag_praatA": {"als": "omlaag", "bek": 1.8, "knik": 0.62, "kop": [2.6, -5.6, 0.0]}, "omlaag_praatB": {"als": "omlaag", "bek": 0.4},
	"liktA": {"helt": 0.16, "kop": [5.2, -3.4, 0.0], "knik": 0.06, "bek": 1.0, "tong": 1}, "liktB": {"helt": 0.02, "kop": [1.0, 0.4, 0.0], "knik": -0.06, "bek": 1.6, "tong": 1, "scheef": 0.10},
	"pootA": {"rol": -0.05, "voetd": [3.0, 3.8, 0.7], "kop": [0.4, -0.2, 0.0], "til": 0.8}, "pootB": {"rol": 0.05, "voetv": [3.4, 3.8, 0.7], "kop": [0.4, -0.2, 0.0], "til": 0.8},
	"om": {"om": 1}, "om_knipper": {"als": "om"}, "om_praatA": {"als": "om", "kop": [0.2, 0.5, 0.0], "knik": -0.08, "bek": 2.0}, "om_praatB": {"als": "om", "knik": 0.03, "bek": 0.4}, "om_omlaag": {"als": "om", "kop": [2.8, -6.4, 0.0], "knik": 0.80},
	"om_loopA": {"als": "loopA", "om": 1}, "om_loopM": {"als": "loopM", "om": 1}, "om_loopB": {"als": "loopB", "om": 1},
}
const NET := {"oog": 0}

func _init(_pak := "") -> void:
	groot = 0.98
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ZWART, "d": ZWART_D, "e": SNAVEL_, "l": WIT_, "h": ZWART, "hd": ZWART_D, "g": GRIJS, "gd": GRIJS_D, "gl": GRIJS_L, "s": SNAVEL_, "sd": SNAVEL_D, "po": POOT_},
		"loop": [0.95, 0.50, 1.0], "staat": "twee", "plek": "stadspoort",
		"alleen_voor": ["hangtA", "hangtB", "zoektA", "zoektB", "liktA", "liktB", "pootA", "pootB", "lezen_knipper", "lezen_praatA", "lezen_praatB", "omlaag", "omlaag_knipper", "omlaag_praatA", "omlaag_praatB", "om_knipper", "om_omlaag"],
		"eigen": {"haltA": NET, "haltB": NET, "hangtA": {"oog": -1}, "hangtB": {"oog": -1}, "zoektA": {"oog": -1}, "zoektB": {"oog": -1}, "lezen": NET, "lezen_knipper": {"oog": 3}, "lezen_praatA": NET, "lezen_praatB": NET,
			"omlaag": {"oog": -1}, "omlaag_knipper": {"oog": 3}, "omlaag_praatA": {"oog": -1}, "omlaag_praatB": {"oog": -1}, "liktA": {"oog": -1}, "liktB": {"oog": 3}, "pootA": NET, "pootB": NET,
			"om": NET, "om_knipper": {"oog": 3}, "om_praatA": NET, "om_praatB": NET, "om_omlaag": {"oog": -1}, "om_loopA": NET, "om_loopM": NET, "om_loopB": NET},
		"ook": {"halt": "haltA", "hangt": "hangtA", "zoekt": "zoektA", "likt": "liktA", "poot": "pootA", "poortgans@om/rust": "om", "poortgans@om/knipper": "om_knipper", "poortgans@om/praatA": "om_praatA", "poortgans@om/praatB": "om_praatB", "poortgans@om/praat": "om_praatA",
			"poortgans@om/omlaag": "om_omlaag", "poortgans@om/loopA": "om_loopA", "poortgans@om/loopM": "om_loopM", "poortgans@om/loopB": "om_loopB"},
	}

func _begin(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): q = (DOE[q["als"]] as Dictionary).merged(q, true)
	var s: Dictionary = STIL.merged(q, true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "haltA", "haltB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var zit: bool = s["stand"] == "zit"
	var heup := Vector3(-1.2, (5.0 if zit else 9.0 - float(s["laag"])) + float(s["op"]), 0)
	var lijf := _stelsel(heup, float(s["helt"]) - 0.26, 0.10 if not achter else 0.0, s["rol"])
	_poten(lijf, s, zit)
	_romp(lijf, s)
	var kop: Vector3 = lijf * Vector3(7.6, 15.8, 0) + Vector3(s["kop"][0], s["kop"][1], s["kop"][2])
	kop.y = maxf(kop.y, 2.6)
	_hals(lijf, kop)
	_kop(_stelsel(kop, s["knik"], (0.48 if not achter else -0.30) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	_kaartjes(lijf, kop, s)
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
		if w.is_empty(): _vleugel_dicht(lijf, kant, s)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_T = lijf
	_wijs("rug", Vector3(-3.0, 5.2, 0))
	_T = Transform3D.IDENTITY

func _romp(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.6, 0, 0), Vector3(7.4, 5.0 + b * 0.5, 5.2 + b * 0.5), C["g"], "lijf")
	_bol(Vector3(3.8, 0.9, 0), Vector3(4.6, 4.7 + b * 0.4, 4.9 + b * 0.5), C["g"], "lijf", 2.6)
	_kleur(Vector3(1.0, -3.6, 0.6), Vector3(8.0, 3.4, 6.0), WIT_, "lijf")
	_kleur(Vector3(-6.6, -0.6, 0), Vector3(3.0, 3.4, 5.0), WIT_, "lijf")
	_kleur(Vector3(6.6, 3.2, 0), Vector3(4.2, 4.6, 6.4), C["h"], "lijf")                                     # zijn zwarte borst
	for i in [-1, 1, 0]: _blad(Vector3(-7.6, 1.0, i * 1.1), Vector3(-1.0, float(s["staart"][0]) - absf(i) * 0.08, float(s["staart"][1]) + i * 0.20), Vector3(0, 0, 1), Vector3(3.4 - absf(i) * 0.5, 1.4, 0.8), C["h"] if i == 0 else C["hd"], "staart%d" % i, 0.2)

func _poten(t: Transform3D, s: Dictionary, zit: bool) -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(0.6 + q[0], 0.75 + q[1] + float(s["op"]) * 0.8, kant * 2.7)
		if zit: m = Vector3(5.2, 0.75, kant * 2.6)
		_T = Transform3D.IDENTITY
		if not zit:
			_staf(t * Vector3(0.2, -3.8, kant * 2.3), t * Vector3(0.2, -3.8, kant * 2.3) + Vector3(0.2, -1.4, 0), 1.7, 1.2, WIT_, "lijf", 1.0)
			_staf(t * Vector3(0.2, -4.0, kant * 2.3), m, 0.86, 0.76, C["po"], g)
		_T = _stelsel(m, -float(q[2]), -0.16 * kant)
		_bol(Vector3(1.0, 0, 0), Vector3(2.1, 0.66, 1.6), C["po"], g, 0.5)
		for i in [-1, 0, 1]: _staf(Vector3(0.9, 0, i * 0.6), Vector3(3.0 - absf(i) * 0.5, -0.1, i * 1.65), 0.66, 0.56, C["po"], g, 0.5)
	_T = Transform3D.IDENTITY

## Een lange zwarte hals: recht omhoog als ze de wacht houdt, en in een boog als ze ergens bij wil.
func _hals(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var a := t * Vector3(5.0, 2.2, 0)
	var b := kop + Vector3(-0.9, -0.8, 0)
	var v1 := a + Vector3(1.6, 4.2, 0)
	var v2 := b + Vector3(-1.8, -3.6 if kop.y > a.y else 3.6, 0)
	if kop.y < a.y + 4.0: v1 = a + Vector3(4.4, 3.4, 0); v2 = b + Vector3(-2.4, 3.8, 0)
	var was := a
	for i in 9:
		var u := (i + 1) / 9.0
		var nu := a.bezier_interpolate(v1, v2, b, u)
		_staf(was, nu, lerpf(3.9, 2.15, clampf(u * 1.5 - 0.16, 0.0, 1.0)), lerpf(3.9, 2.15, clampf(u * 1.5, 0.0, 1.0)), C["h"], "lijf", 1.2)
		was = nu

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float, s: Dictionary) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.24) * Basis(Vector3.BACK, 0.06), Vector3(0.6, 1.0, kant * (4.8 + float(s["bol"]) * 0.5 + til * 0.3)))
	for i in 2: _blad(Vector3(-7.2, -0.6 + i * 1.3, 0.0), Vector3(-1, 0.02, -kant * 0.16), Vector3(0, 1, 0), Vector3(3.6 - i * 0.4, 1.2, 0.8), C["h"] if i == 0 else C["gd"], g + "p%d" % i)
	_blad(Vector3(-2.2, 0.1, kant * 0.5), Vector3(-1, 0.0, -kant * 0.04), Vector3(0, 1, kant * 0.12), Vector3(6.0, 3.3, 1.4), C["g"], g)
	for i in 4:                                                                                     # de strepen: donker met een lichte rand
		_kleur(Vector3(1.6 - i * 2.2, 0.1, kant * 1.0), Vector3(0.50, 3.6, 2.4), C["gd"], g, Vector3(0, 0, 0.34))
		_kleur(Vector3(0.9 - i * 2.2, 0.1, kant * 1.0), Vector3(0.34, 3.6, 2.4), C["gl"], g, Vector3(0, 0, 0.34))
	_T = Transform3D.IDENTITY

func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if achter or w.y > 0.7 else 0.10, 0.0)
	if absf(w.x) > 0.6: naar = Vector3(0, 1, 0) if str(doet.get("stand")) == "op" and w.y < 0.5 and w.x > 0.8 else Vector3(0, -1, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(2.0, 2.4, kant * 4.2)
	for i in [3, 2, 1, 0]:
		var h: float = [0.02, 0.36, 0.72, 1.10][i]
		var v := w * cos(h) + naar * sin(h)
		var l: float = [3.6, 3.7, 3.4, 3.0][i]
		_blad(m + w * (6.6 - i * 1.3) + v * l * 0.75, v, naar * cos(h) - w * sin(h), Vector3(l, 1.35, 0.8), C["h"] if i % 2 == 0 else C["gd"], g + "v%d" % i, 0.2)
	_blad(m + w * 4.0 + naar * 0.6, w, naar, Vector3(5.2, 2.7, 1.3), C["g"], g)
	_kleur(m + w * 5.4 + naar * 0.6, Vector3(0.7, 4.0, 4.0), C["gd"], g, Vector3(0, -atan2(w.z, w.x), 0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 0.3, 0), Vector3(4.3, 3.9, 4.0), C["h"], "kop")
	_bol(Vector3(1.2, -0.6, 0), Vector3(3.9, 3.0, 3.7), C["h"], "kop", 1.4)
	_kleur(Vector3(3.4, -0.1, 0), Vector3(4.3, 3.7, 6.0), WIT_, "kop")                                      # haar witte gezicht
	_kleur(Vector3(4.2, -0.2, 0), Vector3(2.4, 0.8, 1.9), C["h"], "kop")                                     # zwart om haar snavel
	var o: float = maxf(s["bek"], {1: 0.5, 3: 1.6}.get(int(p["mond"]), 0.0))
	_T = t * _stelsel(Vector3(4.2, -0.7 + o * 0.06, 0), -o * 0.08)
	_bol(Vector3(1.6, 0.0, 0), Vector3(2.9, 1.15, 2.0), C["s"], "snavel")
	_bol(Vector3(0.6, 0.6, 0), Vector3(1.9, 1.2, 1.5), C["s"], "snavel", 1.0)
	_wijs("gaatjes", Vector3(2.0, 1.0, 0.0))
	_wijs("bek", Vector3(3.6, -0.4, 0))
	_T = t * _stelsel(Vector3(4.0, -1.5 - o * 0.10, 0), o * 0.20)
	_bol(Vector3(1.4, -0.1, 0), Vector3(2.6, 0.75, 1.7), C["sd"], "onder")
	_T = t
	if o > 0.5: _bol(Vector3(4.9, -1.3 - o * 0.12, 0), Vector3(1.9, 0.4 + o * 0.30, 1.5), KEEL, "keel")
	if s.has("tong"): _bol(Vector3(7.4, -1.7 - o * 0.14, 0), Vector3(2.0, 0.42, 0.9), TONG, "tong")
	if s.has("kaart"):                                                                                      # een kaartje aan een touwtje in haar snavel
		var k := t * Vector3(7.0, -1.4, 0)
		_T = Transform3D.IDENTITY
		var z := 2.2 if int(s["kaart"]) == 1 else 3.4
		_wijs("kaartje", k + Vector3(0.3, -z - 1.6, 0.3))
		_ruim.append(k + Vector3(4, -z - 6.0, -2))
		_ruim.append(k + Vector3(2, -z - 6.0, 4))
		_T = t
	# rode oorwarmers, met een beugel over haar hoofd
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(-0.7, 0.9, kant * 4.3), Vector3(1.9, 2.0, 1.2), ROOD, "oorwarmer%d" % kant)
		_staf(Vector3(-0.7, 2.6, kant * 4.0), Vector3(-0.7, 4.5, kant * 1.9), 0.50, 0.50, ROOD_D, "beugel")
	_staf(Vector3(-0.7, 4.5, -1.9), Vector3(-0.7, 4.5, 1.9), 0.50, 0.50, ROOD_D, "beugel")
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("oog_ver", Vector3(4.0, 1.2, -2.3))
	_wijs("oog", Vector3(3.7, 1.2, 2.6))
	_T = Transform3D.IDENTITY

## Een touwtje om haar nek, met een bos kaartjes op haar borst. En als ze het zelf ook is: een kaartje apart, om haar eigen nek.
func _kaartjes(t: Transform3D, kop: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var m := t * Vector3(5.8, 5.0, 0)
	var as_ := (kop - m).normalized()
	if as_.y < 0.35: as_ = Vector3(0.94, 0.35, 0).normalized()
	var voor := Vector3(as_.y, -as_.x, 0).normalized()
	for i in 20:
		var h0 := TAU * i / 20.0
		var h1 := TAU * (i + 1) / 20.0
		_staf(m + voor * cos(h0) * 3.9 + Vector3(0, 0, sin(h0) * 3.9) - as_ * cos(h0) * 0.9, m + voor * cos(h1) * 3.9 + Vector3(0, 0, sin(h1) * 3.9) - as_ * cos(h1) * 0.9, 0.40, 0.40, TOUW, "touw")
	if achter: return
	var k := m + voor * 4.0 - as_ * 0.9
	_wijs("bos", k + Vector3(0.7, -2.8, 2.6))
	if s.has("om"):
		var hoog := m.lerp(kop, 0.52)
		for i in 16:
			var h0 := TAU * i / 16.0
			var h1 := TAU * (i + 1) / 16.0
			_staf(hoog + voor * cos(h0) * 2.7 + Vector3(0, -0.6 * cos(h0), sin(h0) * 2.7), hoog + voor * cos(h1) * 2.7 + Vector3(0, -0.6 * cos(h1), sin(h1) * 2.7), 0.34, 0.34, ROOD, "touw2")
		_wijs("om", hoog + voor * 3.0 + Vector3(0.8, -2.6, 0.8))

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]: L = haar ooglid. Ze kijkt je aan zonder iets te vinden
	0: [["LLLLL", "LXXXL", "XXooX", "XXooX", "XXXXX", ".XXX."], ["LLLL", "LXXL", "XXoX", "XXoX", "XXXX", ".XX."]],
	-1: [["LLLLL", "LLLLL", "XXXXX", "XXooX", ".XXX."], ["LLLL", "LLLL", "XXXX", "XXoX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["..LLL", "LLLXX", "XXooX", "XXXXX", ".XXX."], ["LL..", "XXLL", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [[".XXX.", "XwwwX", "XwXwX", "XwXwX", "XwwwX", ".XXX."], [".XX.", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": INKT, "o": Color.WHITE, "w": Color("#FFFDF4"), "L": Color("#D8CDBB"), "k": Color("#A89A86"), "g": (C["sd"] as Color).darkened(0.2)}
	var oog := int(p["oog"]) if OGEN.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	_rij(img, z, "gaatjes", ["g.g"], K, o, spiegel)
	var KK := {"o": Color("#9C7B4E"), "K": KAART, "D": Color("#C9A468"), "t": TOUW, "r": ROOD}
	_rij(img, z, "bos", ["....ooooo....", "oooooKDKooooo", "oKDKoKKKoKDKo", "oKKKoKKKoKKKo", "oKKKoKKKoKKKo", "oKKKoKKKoKKKo", "oKKKoKKKoKKKo", "ooooooooooooo"], KK, o, spiegel)
	if doet.has("om"): _rij(img, z, "om", ["..r..", "ooooo", "oKDKo", "oKKKo", "oKKKo", "oKKKo", "oKKKo", "ooooo"], KK, o, spiegel)
	if doet.has("kaart"): _rij_vrij(img, z, "kaartje", ["..t..", "..t..", "..t..", "ooooo", "oKDKo", "oKKKo", "oKKKo", "oKKKo", "oKKKo", "ooooo"], KK, o, spiegel)

func _rij_vrij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, Vector2i.ZERO, true)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)
