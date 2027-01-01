# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## PAUW, voor alle spellen: lakei bij een hotel. Een lange blauwe hals, een kroontje, een rode livrei met gouden knopen, witte handschoenen en witte kousen. Zijn staart ligt netjes opgevouwen achter hem aan, want een
## lakei valt niet op. Maar als hij schrikt klapt die staart open, heel groot en vol ogen, en dan schaamt hij zich.
##   klapt (A en B)   A: pats, de waaier staat open en hij schrikt er zelf van; B: hij schaamt zich, zijn hand voor zijn gezicht, en de waaier zakt
##   buigt (A en B)   de buiging van een lakei: een hand op zijn buik, de andere arm opzij
## Waar alles is staat in STIL en DOE. De waaier staat altijd plat naar wie kijkt (_waaier), en de ogen erop zijn plaatjes van een paar beeldpunten (_gezicht). Van achteren zie je de gewone achterkant.
## Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.
const Giraf := preload("res://kern/dieren/giraf.gd")

const LIVREI := Color("#B5404F")
const LIVREI_D := Color("#93333F")
const GOUD := Color("#F2C456")
const GOUD_D := Color("#CC9438")
const DRUP := Color("#FFF1CC")
const WIT := Color("#FDF6EC")
const TEEN := Color("#B99A78")
const SNAVEL := Color("#F0DFBE")
const VEER := Color("#4FAE8E")
const VEER_L := Color("#86C98F")
const VEER_D := Color("#35877F")
const RUG := Color("#A98F72")                 ## de achterkant van de waaier
const RUG_L := Color("#C4AC8C")
const TURKOOIS := Color("#5CCBCB")
const NACHT := Color("#2D3E86")

## op: van de vloer; lijf: [vooruit, omhoog] erbij; leun: hoe ver hij voorover staat; kop: erbij; n0 n1: de hendels van zijn hals; knik draai scheef: van zijn kop; kuif: hoe wijd zijn kroontje staat;
## e0 h0 en e1 h1: elleboog en hand vanaf de schouder (0 = ver, 1 = dichtbij; opzij is naar buiten); v0 en v1: zijn voeten; waaier: [hoe ver open, hoe hoog]; 0 = opgevouwen; sleep: hoe hoog de opgevouwen staart ligt.
const STIL := {"op": 0.0, "lijf": [0.0, 0.0], "leun": 0.0, "kop": [0.0, 0.0, 0.0], "n0": [2.6, 5.0, 0.0], "n1": [-2.6, -4.6, 0.0], "knik": -0.04, "draai": 0.0, "scheef": 0.05, "kuif": 1.0,
	"e0": [-1.0, -4.6, 3.4], "h0": [0.6, -8.8, 3.6], "e1": [2.0, -4.4, 3.2], "h1": [6.0, -4.0, -1.6], "v0": [1.8, 0.0, -2.0], "v1": [0.6, 0.0, 2.2], "waaier": [0.0, 0.0], "sleep": 0.0, "stand": "op", "bloos": 0}
const DOE := {
	"kijk": {"kop": [-0.8, 0.8, 0.6], "knik": -0.10, "draai": -0.46, "scheef": -0.10, "kuif": 1.15},
	"praatA": {"kop": [0.5, 0.4, 0.0], "knik": -0.10, "h0": [3.0, -5.6, 7.0], "e0": [0.4, -4.0, 4.0]}, "praatB": {"kop": [0.2, -0.4, 0.0], "knik": 0.08},
	"blijA": {"kop": [0.0, 0.5, 0.6], "knik": -0.08, "scheef": 0.16, "kuif": 1.25, "e0": [0.6, -3.0, 5.0], "h0": [2.0, 1.8, 7.6], "sleep": 1.4}, "blijB": {"op": 2.0, "kop": [0.0, 0.5, -0.4], "knik": -0.08, "scheef": -0.08, "kuif": 1.1, "e0": [0.6, -2.0, 5.4], "h0": [2.4, 3.6, 8.4], "v0": [1.2, 0.0, -2.0], "v1": [-0.4, 0.8, 2.2], "sleep": 2.6},
	"juichA": {"op": 6.0, "lijf": [0.0, 0.6], "kop": [-0.2, 1.2, 0.0], "knik": -0.18, "scheef": 0.0, "kuif": 1.5, "e0": [0.6, 1.6, 5.4], "h0": [1.8, 8.4, 7.0], "e1": [0.6, 1.4, 5.6], "h1": [2.2, 7.8, 8.4], "v0": [3.0, 1.6, -2.4], "v1": [-2.4, 0.4, 2.6], "sleep": 7.0},
	"juichB": {"lijf": [0.0, -1.4], "kop": [0.2, 0.0, 0.0], "knik": -0.10, "scheef": 0.10, "kuif": 1.3, "e0": [0.8, 0.0, 5.8], "h0": [2.4, 4.6, 9.2], "e1": [0.8, -0.2, 6.0], "h1": [3.0, 4.0, 9.4], "v0": [2.2, 0.0, -2.8], "v1": [0.4, 0.0, 3.0], "sleep": 3.4},
	"schrikA": {"op": 4.4, "lijf": [-0.4, 0.4], "kop": [-1.8, 2.2, 0.0], "n0": [1.0, 6.0, 0.0], "n1": [-1.0, -5.0, 0.0], "knik": -0.10, "scheef": -0.05, "kuif": 1.7, "e0": [0.0, -0.6, 5.8], "h0": [2.6, 4.2, 8.6], "e1": [-0.4, -0.8, 6.0], "h1": [0.4, 5.6, 8.8], "v0": [2.8, 0.4, -3.0], "v1": [-1.6, 0.0, 3.0], "waaier": [1.0, 0.06]},
	"schrikB": {"kop": [-1.2, 1.2, 0.0], "n0": [1.4, 6.0, 0.0], "knik": -0.04, "scheef": -0.05, "kuif": 1.5, "e0": [0.2, -2.0, 5.6], "h0": [3.4, 1.8, 7.6], "e1": [0.6, -2.4, 5.6], "h1": [4.6, 0.8, 7.0], "v0": [2.4, 0.0, -2.8], "v1": [-0.4, 0.0, 2.8], "waaier": [0.94, 0.0]},
	"sip": {"lijf": [0.2, -1.2], "leun": 0.10, "kop": [3.0, -7.4, 0.0], "n0": [4.2, 3.2, 0.0], "n1": [-3.0, 2.6, 0.0], "knik": 0.42, "scheef": 0.08, "kuif": 0.45, "e0": [-0.4, -4.8, 2.4], "h0": [1.4, -9.4, 2.2], "e1": [-0.2, -4.8, 2.6], "h1": [1.8, -9.4, 2.2]},
	"wijs": {"kop": [-0.2, 0.5, 0.4], "knik": -0.04, "scheef": 0.10, "e0": [5.0, -0.8, 2.6], "h0": [11.8, 0.8, 2.4], "e1": [-1.6, -4.4, 3.6], "h1": [-3.2, -7.6, 1.0]},
	"wuifA": {"kop": [-0.2, 0.3, 0.6], "scheef": 0.14, "e0": [1.6, 0.0, 5.6], "h0": [2.6, 7.4, 6.6]}, "wuifB": {"kop": [-0.2, 0.3, 0.6], "scheef": 0.02, "e0": [1.6, -0.4, 5.6], "h0": [4.2, 6.0, 9.8]},
	"loopA": {"kop": [1.4, -0.3, 0.0], "n1": [-3.2, -4.0, 0.0], "v0": [4.8, 0.0, -2.0], "v1": [-3.4, 1.0, 2.2], "h0": [-1.4, -8.6, 3.6], "sleep": 0.6}, "loopM": {"op": 0.5, "kop": [-0.2, 0.3, 0.0], "v0": [1.4, 0.0, -2.0], "v1": [1.0, 2.2, 2.2], "sleep": 0.3}, "loopB": {"kop": [1.4, -0.3, 0.0], "n1": [-3.2, -4.0, 0.0], "v0": [-3.4, 1.0, -2.0], "v1": [4.8, 0.0, 2.2], "h0": [2.4, -8.4, 3.6], "sleep": 0.9},
	"hap1": {"lijf": [0.4, -1.4], "leun": 0.30, "kop": [5.6, -15.0, 0.0], "n0": [5.0, 2.0, 0.0], "n1": [-3.0, 5.0, 0.0], "knik": 0.56, "scheef": 0.0, "kuif": 0.8, "e1": [-1.0, -4.0, 4.4], "h1": [-3.0, -7.0, 4.4], "sleep": 1.0}, "hap2": {"lijf": [0.6, -1.8], "leun": 0.36, "kop": [5.8, -17.8, 0.0], "n0": [5.2, 1.4, 0.0], "n1": [-3.0, 5.4, 0.0], "knik": 0.70, "scheef": 0.04, "kuif": 0.7, "e1": [-1.0, -4.0, 4.6], "h1": [-3.4, -6.6, 4.8], "sleep": 1.4},
	"zit": {"stand": "zit", "h0": [6.0, -4.2, -1.0], "e0": [1.6, -4.6, 3.0]}, "slaaptA": {"stand": "zit", "kop": [0.6, -6.4, 2.2], "n0": [4.2, 5.0, 0.0], "n1": [3.6, 4.6, -1.0], "knik": 0.30, "draai": 0.35, "scheef": 0.12, "kuif": 0.5, "h0": [5.8, -4.6, -1.0], "e0": [1.6, -4.6, 3.0]},
	"slaaptB": {"stand": "zit", "adem": 0.5, "kop": [0.6, -6.8, 2.2], "n0": [4.2, 5.2, 0.0], "n1": [3.6, 4.8, -1.0], "knik": 0.34, "draai": 0.35, "scheef": 0.12, "kuif": 0.45, "h0": [5.8, -4.6, -1.0], "e0": [1.6, -4.6, 3.0]},
	"klaptA": {"op": 2.2, "kop": [-2.2, 2.0, 0.0], "n0": [0.8, 6.0, 0.0], "n1": [-0.8, -5.0, 0.0], "knik": -0.04, "scheef": -0.08, "kuif": 1.5, "e0": [0.0, -1.0, 5.8], "h0": [3.0, 5.2, 8.4], "e1": [-0.6, -1.2, 5.8], "h1": [-0.6, 5.4, 8.4], "v0": [2.6, 0.0, -2.8], "v1": [-0.8, 0.0, 2.8], "waaier": [1.0, 0.12]},
	"klaptB": {"lijf": [0.0, -1.0], "leun": 0.04, "kop": [1.2, -4.4, 1.0], "n0": [3.4, 4.0, 0.0], "n1": [-2.6, -1.0, 0.0], "knik": 0.28, "draai": 0.10, "scheef": 0.20, "kuif": 0.7, "e0": [0.4, -4.6, 3.0], "h0": [4.0, -6.6, -0.6], "e1": [4.4, 0.4, 2.6], "h1": [8.8, 7.2, -2.6], "v0": [1.2, 0.0, -1.4], "v1": [1.6, 0.0, 1.8], "waaier": [0.66, -0.30], "bloos": 1},
	"buigtA": {"lijf": [0.0, -0.6], "leun": 0.34, "kop": [4.2, -6.4, 0.0], "n0": [4.6, 3.0, 0.0], "n1": [-3.4, 1.0, 0.0], "knik": 0.34, "scheef": 0.0, "kuif": 0.9, "e0": [-0.6, -2.0, 5.6], "h0": [1.8, -4.0, 10.8], "v0": [3.8, 0.0, -1.8], "v1": [-1.8, 0.0, 2.2], "sleep": 1.6},
	"buigtB": {"lijf": [0.0, -1.4], "leun": 0.52, "kop": [5.0, -10.4, 0.0], "n0": [5.0, 1.6, 0.0], "n1": [-3.4, 3.0, 0.0], "knik": 0.50, "scheef": 0.0, "kuif": 0.8, "e0": [-1.0, -1.0, 5.8], "h0": [1.0, 0.4, 11.4], "v0": [4.4, 0.0, -1.8], "v1": [-2.4, 0.0, 2.2], "sleep": 2.6},
}

var _ogen_op: Array = []                      ## de ogen op de waaier: [naam van het punt, maat]

func _init(_pak := "") -> void:
	groot = 0.97
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#4373C6"), "d": Color("#33589E"), "e": SNAVEL, "l": WIT, "t": TEEN},
		"loop": [1.2, 0.36, 1.8],
		"staat": "twee",
		"plek": "hotelhal",
		"eigen": {"klaptA": {"oog": 4, "mond": 3}, "klaptB": {"oog": 2, "mond": 2}, "buigtA": {"oog": -1}, "buigtB": {"oog": 3}},
		"ook": {"klapt": "klaptA", "buigt": "buigtA"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true).merged({"naam": naam}, true)
static func _v3(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	_ogen_op = []
	var zit: bool = s["stand"] == "zit"
	var adem: float = s.get("adem", 0.0)
	var heup := Vector3(-3.2 + float(s["lijf"][0]), (12.6 if not zit else 5.6) + float(s["lijf"][1]) + float(s["op"]), 0)
	var as_ := Vector3(0.64, 0.77, 0).rotated(Vector3(0, 0, 1), -float(s["leun"]))
	var borst := heup + as_ * (7.8 + adem * 0.6)
	_lijf(heup, borst, as_, adem)
	for i in 2: _been(i, heup, s, zit)
	var hals := borst + as_ * 3.0 + Vector3(0.2, 0.4, 0)
	var kop := borst + Vector3(2.4, 16.0, 0) + _v3(s["kop"])
	if achter: kop += Vector3(-0.6, 0, 0)
	var t := _stelsel(kop, s["knik"], (0.60 if not achter else -0.30) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"])
	_hals(hals, t * Vector3(-0.8, -2.2, 0), _v3(s["n0"]), _v3(s["n1"]), as_)
	for i in 2: _arm(i, borst, s)
	if float(s["waaier"][0]) > 0.0: _waaier(heup + Vector3(-2.4, 2.4, 0), s["waaier"][0], s["waaier"][1])
	else: _sleep(heup, s["sleep"], zit)
	_kop(t, s)
	_T = Transform3D.IDENTITY
	_wijs("rug", heup + Vector3(-3.0, 6.0, 0))
	_ruim.assign([Vector3(-14, 34, 0), Vector3(14, 0, 0)])

func _lijf(heup: Vector3, borst: Vector3, as_: Vector3, adem: float) -> void:
	_T = Transform3D.IDENTITY
	_staf(heup, borst, 4.5 + adem * 0.3, 4.6 + adem * 0.3, LIVREI, "lijf")
	_bol(heup + Vector3(0.2, -0.2, 0), Vector3(4.9, 4.4, 4.8), LIVREI, "lijf", 1.4)
	var voor := Vector3(as_.y, -as_.x, 0)
	var h := atan2(as_.y, as_.x)
	var m := (heup + borst) * 0.5
	# de voorkant: wit hemd, gouden biezen, knopen
	_kleur(m + voor * 4.8, Vector3(8.4, 2.9, 2.9), GOUD_D, "lijf", Vector3(0, 0, h))
	_kleur(m + voor * 4.9, Vector3(8.2, 2.9, 2.2), WIT, "lijf", Vector3(0, 0, h))
	for i in 3: _wijs("knoop%d" % i, m + as_ * (3.6 - i * 3.0) + voor * 4.9)
	_kleur(heup - as_ * 1.9, Vector3(7.0, 0.7, 7.0), GOUD_D, "lijf", Vector3(0, 0, h - PI / 2.0))               # een gouden zoom

## Zijn lange blauwe hals, uit een witte geplooide kraag.
func _hals(a: Vector3, b: Vector3, n0: Vector3, n1: Vector3, as_: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var weg := Giraf._weg(a, b, n0, n1, 9)
	for i in 9: _staf(weg[i], weg[i + 1], lerpf(3.3, 1.95, i / 9.0), lerpf(3.3, 1.95, (i + 1) / 9.0), C["b"], "hals", 0.3)
	_kleur(weg[1] + Vector3(2.4, 0, 0), Vector3(2.0, 3.0, 3.4), TURKOOIS, "hals")
	var r := (weg[1] - weg[0]).normalized()
	var b_ := _vlak(r, Vector3(0, 0, 1))
	for i in 9:
		var h := TAU * i / 9.0
		_bol(weg[0] + r * (0.5 + 0.5 * (i % 2)) + (b_.y * cos(h) + b_.z * sin(h)) * 3.5, Vector3.ONE * 1.45, WIT, "kraag", 0.4)
	_bol(a + Vector3(as_.y, -as_.x, 0) * 3.6 - as_ * 0.8, Vector3(1.5, 2.2, 1.7), WIT, "bef")

func _been(i: int, heup: Vector3, s: Dictionary, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var g := "been%d" % i
	var van := heup + Vector3(0.8, -2.8, kant * 2.1)
	var voet := _v3(s["v%d" % i]) + Vector3(-1.4, float(s["op"]), 0)
	if zit: voet = Vector3(5.2, 0.4, kant * 3.0)
	var enkel := voet + Vector3(-0.6, 1.1, 0)
	var knie := van.lerp(enkel, 0.52) + Vector3(-1.3 if not zit else 0.0, 0.2 if not zit else 1.2, 0)
	_staf(van, knie, 1.9, 1.15, LIVREI_D, g)
	_staf(knie, enkel, 1.05, 0.95, WIT, g + "k")
	for q: Array in [[2.9, 0.0], [2.1, 1.7], [2.1, -1.7], [-1.7, 0.0]]:
		_staf(voet + Vector3(0, 0.7, 0), voet + Vector3(q[0], 0.45, q[1]), 0.72, 0.52, TEEN, g + "v", 0.2)

## Een mouw met een gouden omslag, en een witte handschoen.
func _arm(i: int, borst: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var g := "arm%d" % i
	var sch := borst + Vector3(0.0, 0.8, kant * 4.0)
	var e := _v3(s["e%d" % i])
	var h := _v3(s["h%d" % i])
	var el := sch + Vector3(e.x, e.y, e.z * kant)
	var ha := sch + Vector3(h.x, h.y, h.z * kant)
	_staf(sch, el, 2.1, 1.75, LIVREI, g)
	_staf(el, ha, 1.75, 1.5, LIVREI, g, 0.4)
	_bol(sch + Vector3(0, 1.1, kant * 0.7), Vector3(1.9, 1.1, 1.8), GOUD, "epaulet%d" % i)
	var r := (ha - el).normalized()
	_staf(ha - r * 0.5, ha + r * 0.3, 1.75, 1.75, GOUD, g + "o")
	_bol(ha + r * 1.8, Vector3(1.65, 1.5, 1.65), WIT, g + "h")
	_staf(ha + r * 2.0, ha + r * 3.5, 1.2, 0.85, WIT, g + "h", 0.3)
	_staf(ha + r * 1.4, ha + r * 2.2 + Vector3(0, 1.5, 0) * (1.0 if absf(r.y) < 0.7 else 0.0) + Vector3(1.4, 0, 0) * (1.0 if absf(r.y) >= 0.7 else 0.0), 0.7, 0.55, WIT, g + "h", 0.2)
	if i == 1: _wijs("hand", ha + r * 2.6)

# ------------------------------------------------------------------------------ de staart

## Drie ringen over elkaar: goud, turkoois, nachtblauw.
func _oogje(m: Vector3, r: float, g: String) -> void:
	_kleur(m, Vector3.ONE * r, GOUD_D, g)
	_kleur(m + Vector3(-0.1, 0, 0), Vector3.ONE * r * 0.74, TURKOOIS, g)
	_kleur(m + Vector3(-0.2, 0, 0), Vector3.ONE * r * 0.42, NACHT, g)

## Opgevouwen: een lange sleep van veren die achter hem aan over de grond gaat.
func _sleep(heup: Vector3, hoog: float, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	var a := heup + Vector3(-2.4, 1.8, 0)
	var b := Vector3(a.x - 5.4, lerpf(a.y, 1.6, 0.42) + hoog * 0.7, 0)
	var c := Vector3(a.x - 10.4, lerpf(a.y, 1.6, 0.80) + hoog * 1.0, 1.0)
	var d_ := Vector3(a.x - 15.4, 1.5 + hoog * 1.1 if not zit else 1.3, 3.4)
	_staf(a, b, 2.7, 2.9, VEER_D, "sleep0", 0.4)
	_blad((b + c) * 0.5, c - b, Vector3(0, 0, 1), Vector3(b.distance_to(c) * 0.5 + 2.6, 3.7, 1.9), VEER, "sleep1", 0.0)
	for q: Array in [[-2.1, 0.0, 0.86], [2.1, 0.0, 0.90], [0.0, 0.8, 1.06]]:                  # drie slippen aan het eind
		var naar := c.lerp(d_, q[2]) + Vector3(0, float(q[1]), q[0] * 1.15)
		var van := b.lerp(c, 0.5) + Vector3(0, float(q[1]) + 0.2, q[0] * 0.5)
		_blad((van + naar) * 0.5, naar - van, Vector3(0, 0, 1), Vector3(van.distance_to(naar) * 0.5 + 1.4, 2.15, 1.0), VEER_L if q[0] == 0.0 else VEER, "slip%d" % int(q[0]), 0.0)
		_oogje(naar + Vector3(0.2, 0.9, 0), 1.9, "slip%d" % int(q[0]))
	for q: Array in [[0.10, 0.2, 2.0], [0.42, -1.9, 1.7], [0.46, 2.0, 1.7]]: _oogje(b.lerp(c, q[0]) + Vector3(0, 1.7, q[1]), q[2] * 0.95, "sleep1")
	_oogje(a.lerp(b, 0.55) + Vector3(0, 2.6, 0.6), 1.6, "sleep0")

## Open: drie rijen veren in een halve kring, plat naar wie kijkt. `open_` = hoe ver, `hoog` = hoeveel hij staat of hangt.
func _waaier(m: Vector3, open_: float, hoog: float) -> void:
	_T = Transform3D.IDENTITY
	m += Vector3(-5, -5, -5) if not achter else Vector3(-9, 9, 9)          # langs de kijklijn: op het beeld verandert er niets, maar er steekt geen arm meer doorheen
	var opzij := (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1)).normalized() / (2.121 * groot)      # een beeldpunt opzij
	var op := Vector3.UP / (1.5 * groot)                                                                       # en een omhoog
	var naar := (Vector3(1, 0, 1) if not achter else Vector3(-1, 0, 1)).normalized()
	for laag in 3:
		var n: int = [13, 11, 8][laag]
		var straal: float = [51.0, 38.0, 25.0][laag] * (0.94 + 0.06 * open_ + hoog * 0.3)
		var wijd: float = [1.78, 1.70, 1.60][laag] * open_
		var kl: Color = ([VEER, VEER_D, VEER] if not achter else [RUG, RUG_L, RUG])[laag]
		for i in n:
			var a := ((float(i) / (n - 1)) * 2.0 - 1.0) * wijd
			var r := opzij * sin(a) + op * cos(a)
			var dw := opzij * cos(a) - op * sin(a)
			var diep := naar * (laag * 0.9 - 1.0 + 0.25 * (i % 2)) * (1.0 if not achter else 0.8)
			var van := m + r * 5.0 + diep
			var tot := m + r * (straal - 4.0) + diep
			if tot.y < 1.0: tot.y = 1.0
			var breed := [6.9, 5.8, 4.8][laag] as float * dw.length() * (0.72 + 0.28 * open_)
			_blad((van + tot) * 0.5 + r * 2.0, tot - van, dw, Vector3(van.distance_to(tot) * 0.5 + 2.0 * r.length(), breed, 0.85), kl, "veer%d%d" % [laag, i % 2], 0.0)
			if achter: _kleur((van + tot) * 0.5, Vector3(van.distance_to(tot) * 0.5, 0.42, 3.0), DRUP, "veer%d%d" % [laag, i % 2], _vlak(tot - van, dw).get_euler())
			else:
				var naam := "ring%d_%d" % [laag, i]
				_wijs(naam, tot + naar * 0.9)
				_ogen_op.append([naam, laag])
	_bol(m + naar * 1.4, Vector3(4.6, 5.4, 4.6), VEER_D if not achter else RUG_L, "stuit")

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var k: Color = C["b"]
	var open: float = {1: 1.0, 3: 2.0, 4: 1.4}.get(int(p["mond"]), 0.0)
	_bol(Vector3(0, 0.2, 0), Vector3(3.9, 3.9, 3.9), k, "kop")
	_bol(Vector3(-0.6, -1.6, 0), Vector3(2.9, 2.8, 2.9), k, "kop", 1.0)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(2.3, 0.4, kant * 2.9), Vector3(2.3, 2.9, 1.9), WIT, "kop")      # de witte vlek om zijn oog
	# snavel: de onderkant gaat open
	_staf(Vector3(3.0, -0.4, 0), Vector3(6.9, -1.9, 0), 1.45, 0.45, SNAVEL, "snavel")
	_staf(Vector3(2.8, -1.7 - open * 0.25, 0), Vector3(5.5, -2.5 - open, 0), 1.0, 0.4, TEEN, "snavelonder")
	if open > 0.0: _staf(Vector3(3.0, -1.4, 0), Vector3(4.8, -2.1 - open * 0.5, 0), 0.8, 0.4, MOND, "snavelonder")
	# zijn kroontje: vijf steeltjes met een druppel
	var wijd: float = s["kuif"]
	for i in 5:
		var z := (i - 2) * 0.5
		var hoog := 6.6 - absf(i - 2) * 0.55
		var naar := Vector3(-1.0 - 0.5 * absf(z), 3.2 + hoog, z * 4.8 * wijd).rotated(Vector3(0, 0, 1), 0.06) if wijd > 0.6 else Vector3(-3.6 - 0.6 * i, 5.0 + hoog * 0.3, z * 3.0)
		_staf(Vector3(-0.4, 3.4, z * 0.9), naar, 0.34, 0.34, VEER_D, "steel")
		_bol(naar, Vector3(1.0, 1.2, 1.0), GOUD if i % 2 == 0 else DRUP, "druppel%d" % i)
	_wijs("oog_ver", Vector3(3.0, 0.5, -2.7))
	_wijs("oog", Vector3(2.7, 0.5, 2.9))
	_wijs("bek", Vector3(6.4, -2.0, 0))
	_wijs("wang", Vector3(1.9, -2.0, 3.0))
	_wijs("wang_ver", Vector3(2.4, -2.0, -2.9))

# ------------------------------------------------------------------------------ zijn gezicht en de ogen op de waaier, in pixels

const OOG := {                                 ## [dichtbij, ver]. D = ooglid: een lakei kijkt langs zijn snavel naar beneden
	0: [["DDDDD", "XXXXX", "XXooX", "XXooX", "XXXXX", ".XXX."], ["DDDD", "XXXX", "XXoX", "XXoX", "XXXX", ".XX."]],
	9: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["DDDDD", "DDDDD", "XXXXX", "XXooX", ".XXX."], ["DDDD", "DDDD", "XXXX", "XXoX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["DDDDD", "DDDDD", "XXooX", "XXXXX", ".XXX."], ["DDDD", "DDDD", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const RING := [["..yyy..", ".yttty.", "yttntty", "ytnnnty", "ytnnnty", "yttntty", ".yttty.", "..yyy.."], [".yyy.", "yttty", "ytnty", "ytnty", "yttty", ".yyy."], [".yy.", "ytty", "ynny", "ytty", ".yy."]]

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	if oog == 0 and str(p.get("naam", doet.get("naam", ""))) in ["kijk", "praatA", "wuifA", "wuifB", "wijs"]: oog = 9
	var rood: bool = int(doet.get("bloos", 0)) > 0
	var K := {"X": Color("#2F2A3E"), "o": Color.WHITE, "w": Color("#FFFDF6"), "D": C["d"], "r": Color("#F2A3A0") if not rood else Color("#E8756F"), "y": GOUD, "Y": GOUD_D, "t": TURKOOIS, "n": NACHT, "g": VEER_L}
	for q: Array in _ogen_op: _erop(img, z, q[0], RING[q[1]], K, o, spiegel)
	for i in 3: _erop(img, z, "knoop%d" % i, ["yy", "yY"], K, o, spiegel)
	if oog != 4:
		_erop(img, z, "wang", ["rrr", "rrr"] if not rood else [".rrr.", "rrrrr", ".rrr."], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr", "rr"] if not rood else ["rr", "rr", "rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog in [0, 9, -1, 2, 3]:
		var y: int = {0: -1, 9: -1, -1: 0, 2: 0, 3: 1}[oog]
		_erop(img, z, "oog", ["X.", ".X"], K, o, spiegel, Vector2i(-3, y - 1))

## {bek, rug, hand}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "hand": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
