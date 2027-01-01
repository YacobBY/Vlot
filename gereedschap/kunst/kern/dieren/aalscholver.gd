# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## AALSCHOLVER, de lichtwachter van Monding (Bron, het latere verhaal *Het licht is uit*). Zwart en mager, met een groene glans, een witte wang, een haak aan zijn snavel en ogen als flessenglas. Hij zit een nacht en een dag
## op de buitenste ton met zijn vleugels wijd, en is vooral beledigd dat het zo lang duurde. Zijn handlamp heeft hij altijd bij zich.
##   droogt (A en B)    zijn vleugels wijd, zoals aalscholvers zitten; ook met _knipper, _praatA en _praatB. De lamp staat tussen zijn poten
##   seint (A en B)     de lamp omhoog: A aan, B met het klepje dicht (dan zie je alleen een randje licht). Waar de vlam zit staat bij `anker` als `lamp`
##   vlieg (A en B)     laag over het water, met zijn nek recht vooruit
## Hoe een vleugel opengaat komt van de eend en de nachtegaal. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const ZWART := Color("#3B4549")
const ZWART_D := Color("#2B3338")
const GLANS := Color("#4C6F66")
const GLANS_L := Color("#6E9585")
const WIT_ := Color("#F8F3E6")
const GEEL := Color("#EDB14A")
const SNAVEL_ := Color("#A9AC9E")
const SNAVEL_D := Color("#777B70")
const POOT_ := Color("#4B5156")
const KEEL := Color("#9C4A4C")
const KOPER := Color("#C98A4B")
const KOPER_D := Color("#8F5C34")
const LICHT_ := Color("#FFE9A6")
const INKT := Color("#1F2A2C")

const STIL := {"op": 0.0, "laag": 0.0, "bol": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "dicht": [], "ver": [], "til": 0.0, "wijd": -1.0,
	"voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "staart": 0.0, "stand": "op", "lamp": "hand"}
const DOE := {
	"kijk": {"kop": [0.2, 0.6, 0.0], "draai": -0.80, "knik": -0.10},
	"praatA": {"kop": [0.3, 0.4, 0.0], "knik": -0.10, "bek": 2.2}, "praatB": {"knik": 0.04, "bek": 0.4},
	"wijs": {"ver": [1.0, 0.24, 0.45], "kop": [0.1, 0.2, 0.0]},
	"wuifA": {"ver": [0.15, 1.0, 0.85], "scheef": 0.06}, "wuifB": {"ver": [0.60, 0.55, 0.95], "scheef": 0.02},
	"blijA": {"til": 1.0, "kop": [0.0, 0.6, 0.0], "scheef": 0.12}, "blijB": {"til": 1.8, "op": 0.4, "kop": [0.0, 1.0, 0.0], "scheef": -0.10},
	"juichA": {"op": 2.8, "dicht": [-0.30, 1.10, 0.65], "ver": [0.10, 1.0, 0.85], "bek": 2.6, "kop": [0.0, 0.8, 0.0], "knik": -0.30, "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5], "lamp": "grond"}, "juichB": {"wijd": 0.5, "bek": 1.0, "knik": -0.16, "lamp": "grond"},
	"schrikA": {"op": 2.2, "helt": -0.12, "kop": [-1.0, 1.4, 0.0], "dicht": [-0.35, 0.60, 1.0], "ver": [0.10, 0.60, 1.0], "bek": 2.0, "voetd": [1.2, 0.0, 0.5], "voetv": [0.2, 0.7, 0.5], "lamp": "grond"}, "schrikB": {"helt": -0.08, "kop": [-0.8, 0.7, 0.0], "til": 1.6, "bek": 1.2},
	"sip": {"helt": 0.10, "kop": [1.6, -4.0, 0.0], "knik": 0.36},
	"zit": {"stand": "zit", "lamp": "grond"},
	"loopA": {"rol": 0.10, "kop": [0.8, -0.2, 0.0], "voetv": [2.4, 0.8, 0.35], "voetd": [-1.4, 0.0, -0.15]}, "loopM": {"op": 0.4, "kop": [0.0, 0.3, 0.0], "voetd": [0.5, 0.9, -0.2]}, "loopB": {"rol": -0.10, "kop": [0.8, -0.2, 0.0], "voetd": [2.0, 0.8, 0.35], "voetv": [-1.4, 0.0, -0.15]},
	"hap1": {"helt": 0.34, "kop": [4.0, -9.0, 0.0], "knik": 0.60, "lamp": "grond"}, "hap2": {"helt": 0.42, "kop": [4.6, -12.0, 0.0], "knik": 0.86, "bek": 1.0, "lamp": "grond"},
	"slaaptA": {"stand": "zit", "kop": [-3.4, -7.4, 2.0], "knik": 0.10, "draai": 0.9, "lamp": "grond", "bol": 0.2}, "slaaptB": {"stand": "zit", "kop": [-3.4, -6.9, 2.0], "knik": 0.06, "draai": 0.9, "lamp": "grond", "bol": 0.7},
	"droogtA": {"wijd": 0.0, "lamp": "grond", "kop": [0.0, 0.3, 0.0], "draai": -0.30}, "droogtB": {"wijd": 0.28, "lamp": "grond", "kop": [0.1, 0.6, 0.0], "draai": -0.30, "knik": -0.06}, "droogt_knipper": {"als": "droogtA"}, "droogt_praatA": {"als": "droogtA", "bek": 2.2, "knik": -0.12, "draai": 0.0}, "droogt_praatB": {"als": "droogtA", "bek": 0.4, "draai": 0.0},
	"seintA": {"ver": [0.35, 1.0, 0.95], "lamp": "hoog", "kop": [-0.2, 0.6, 0.0], "draai": -0.20}, "seintB": {"ver": [0.35, 1.0, 0.95], "lamp": "hoog", "uit": 1, "kop": [-0.2, 0.4, 0.0], "draai": -0.20},
	"vliegA": {"stand": "lucht", "op": 5.0, "helt": 1.05, "kop": [3.0, -8.6, 0.0], "knik": 0.02, "draai": -0.30, "dicht": [-0.10, 0.90, 1.0], "ver": [0.0, 0.90, 1.0], "lamp": ""}, "vliegB": {"stand": "lucht", "op": 6.4, "helt": 1.05, "kop": [3.0, -8.6, 0.0], "knik": 0.02, "draai": -0.30, "dicht": [-0.06, -0.34, 1.0], "ver": [0.02, -0.34, 1.0], "lamp": ""},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ZWART, "d": ZWART_D, "e": SNAVEL_, "l": WIT_},
		"loop": [0.8, 0.40, 1.2], "staat": "twee", "plek": "pontkade",
		"alleen_voor": ["droogt_knipper", "droogt_praatA", "droogt_praatB", "seintA", "seintB"],
		"eigen": {"droogtA": {}, "droogtB": {}, "droogt_knipper": {"oog": 3}, "droogt_praatA": {}, "droogt_praatB": {}, "seintA": {}, "seintB": {}, "vliegA": {}, "vliegB": {}},
		"ook": {"droogt": "droogtA", "seint": "seintA"},
	}

func _begin(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): q = (DOE[q["als"]] as Dictionary).merged(q, true)
	var s: Dictionary = STIL.merged(q, true)
	if achter and naam in ["wijs", "wuifA", "wuifB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var st: String = s["stand"]
	var zit := st == "zit"
	var heup := Vector3(-1.4, (5.6 if zit else 8.8 - float(s["laag"])) + float(s["op"]), 0)
	var lijf := _stelsel(heup, float(s["helt"]) + 0.05, 0.10 if not achter else 0.0, s["rol"])
	_staart(lijf, s)
	_poten(lijf, s, st)
	_romp(lijf, s)
	var kop: Vector3 = lijf * Vector3(4.4, 18.2, 0) + Vector3(s["kop"][0], s["kop"][1], s["kop"][2])
	kop.y = maxf(kop.y, 2.4)
	_hals(lijf, kop, st)
	_kop(_stelsel(kop, s["knik"], (0.50 if not achter else -0.30) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
		if float(s["wijd"]) >= 0.0: _vleugel_wijd(lijf, kant, s["wijd"])
		elif w.is_empty(): _vleugel_dicht(lijf, kant, s)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_de_lamp(lijf, s)
	_T = lijf
	_wijs("rug", Vector3(-3.6, 6.0, 0))
	_T = Transform3D.IDENTITY

func _romp(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(0, 0.4, 0), Vector3(3.8 + b * 0.4, 5.7 + b * 0.3, 3.8 + b * 0.5), ZWART, "lijf")
	_bol(Vector3(0.9, 4.2, 0), Vector3(3.1 + b * 0.4, 3.9, 3.3 + b * 0.4), ZWART, "lijf", 2.2)
	_bol(Vector3(-0.8, -3.4, 0), Vector3(3.2, 3.2, 3.4), ZWART, "lijf", 2.0)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(0.8, -3.6, kant * 3.4), Vector3(1.9, 1.7, 1.4), WIT_, "lijf")      # een witte vlek op zijn dij

func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	for i in [-1, 1, 0]: _blad(Vector3(-4.0, -5.0, i * 0.9), Vector3(-0.85, -0.75 + float(s["staart"]), i * 0.16), Vector3(0, 0, 1), Vector3(4.0 - absf(i) * 0.6, 1.25, 0.8), ZWART_D if i else ZWART, "staart%d" % i, 0.2)

func _poten(t: Transform3D, s: Dictionary, st: String) -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		if st == "lucht":
			var h := t * Vector3(-1.4, -5.4, kant * 1.8)
			_T = Transform3D.IDENTITY
			_staf(h, h + Vector3(-3.4, 0.2, 0), 0.9, 0.7, POOT_, g)
			_bol(h + Vector3(-4.4, 0.2, 0), Vector3(1.8, 0.6, 1.3), POOT_, g, 0.5)
			continue
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(0.6 + q[0], 0.75 + q[1] + float(s["op"]) * 0.8, kant * 2.5)
		if st == "zit": m = Vector3(3.4, 0.75, kant * 2.5)
		_T = Transform3D.IDENTITY
		_staf(t * Vector3(0.0, -4.4, kant * 2.2), m, 1.05, 0.85, POOT_, g)
		_T = _stelsel(m, -float(q[2]), -0.18 * kant)
		_bol(Vector3(1.0, 0, 0), Vector3(2.2, 0.66, 1.8), POOT_, g, 0.5)
		for i in [-1, 0, 1]: _staf(Vector3(0.9, 0, i * 0.7), Vector3(3.2 - absf(i) * 0.5, -0.1, i * 1.9), 0.64, 0.54, POOT_, g, 0.5)
	_T = Transform3D.IDENTITY

## Een lange dunne nek met een knik erin.
func _hals(t: Transform3D, kop: Vector3, st: String) -> void:
	_T = Transform3D.IDENTITY
	var a := t * Vector3(1.6, 6.8, 0)
	var b := kop + Vector3(-1.2, -0.6, 0)
	var recht := st == "lucht" or kop.y < a.y + 4.0
	var v1 := a + (Vector3(-1.6, 5.0, 0) if not recht else Vector3(3.0, 1.4, 0))
	var v2 := b + (Vector3(-2.6, -3.4, 0) if not recht else Vector3(-2.6, 1.0, 0))
	var was := a
	for i in 9:
		var u := (i + 1) / 9.0
		var nu := a.bezier_interpolate(v1, v2, b, u)
		_staf(was, nu, lerpf(2.3, 1.35, clampf(u * 2.0 - 0.22, 0.0, 1.0)), lerpf(2.3, 1.35, clampf(u * 2.0, 0.0, 1.0)), ZWART, "lijf", 0.7)
		was = nu

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float, s: Dictionary) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * (til * 0.20 + 0.06)), Vector3(-0.8, 2.4, kant * (3.9 + til * 0.4)))
	for i in 2: _blad(Vector3(-2.2 + i * 0.8, -5.4, 0), Vector3(-0.32, -1, -kant * 0.10), Vector3(1, 0, 0), Vector3(3.6, 1.2, 0.7), ZWART_D, g + "p%d" % i)
	_blad(Vector3(-0.4, -0.6, kant * 0.4), Vector3(-0.22, -1, 0), Vector3(1, 0, kant * 0.10), Vector3(5.6, 2.9, 1.2), GLANS, g)
	for i in 4: _kleur(Vector3(0.1 - i * 0.45, 2.4 - i * 1.9, kant * 1.0), Vector3(2.5, 0.30, 2.0), ZWART_D, g, Vector3(0, 0, -0.16))      # geschubd: elke veer een donkere rand
	_T = Transform3D.IDENTITY

## Wijd om te drogen: de arm opzij en iets omhoog, en de slagpennen hangen eraan.
func _vleugel_wijd(t: Transform3D, kant: float, til: float) -> void:
	var g := "vleugel%d" % kant
	_T = t
	var a := Vector3(-0.2, 5.0, kant * 3.0)
	var e := Vector3(-1.0, 7.0 + til * 3.0, kant * 8.0)
	var h := Vector3(-0.6, 8.6 + til * 6.0, kant * 13.4)
	for i in 8:                                                                                             # van binnen naar buiten
		var u := i / 7.0
		var p_ := (a.lerp(e, u * 2.0) if u < 0.5 else e.lerp(h, u * 2.0 - 1.0))
		var w := Vector3(-0.10, -1.0 + u * 0.50 + til * 0.3, kant * (0.06 + u * 0.80)).normalized()
		var l := 3.3 + sin(u * PI) * 0.9 + u * 0.7
		_blad(p_ + w * l * 0.95, w, Vector3(0.1, 0, 1), Vector3(l, 1.25, 0.6), ZWART_D if i % 2 else ZWART, g + "v%d" % i, 0.2)
	_staf(a, e, 1.9, 1.7, GLANS, g, 0.5)
	_staf(e, h, 1.7, 1.0, GLANS, g, 0.5)
	for i in 3: _blad(a.lerp(h, 0.22 + i * 0.26) + Vector3(0.2, -1.0 + i * 0.4, 0), Vector3(0, -1, kant * 0.25), Vector3(0.1, 0, 1), Vector3(2.0, 1.9, 0.7), GLANS_L if i == 1 else GLANS, g, 0.5)
	_T = Transform3D.IDENTITY

func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if achter or w.y > 0.7 else 0.10, 0.0)
	if absf(w.x) > 0.6: naar = Vector3(0, -1, 0)
	if str(doet["stand"]) == "lucht": naar = Vector3(0.0, -1.0, 0.0)
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(0.8, 5.4, kant * 3.2)
	if w.z * kant < 0.0: m = Vector3(3.4, 5.6, kant * 4.2)
	var gr := 1.0 if str(doet["stand"]) != "lucht" else 1.3
	for i in [3, 2, 1, 0]:
		var h: float = [0.02, 0.36, 0.72, 1.10][i]
		var v := w * cos(h) + naar * sin(h)
		var l: float = [3.5, 3.6, 3.3, 2.9][i] * gr
		_blad(m + w * (6.0 - i * 1.2) * gr + v * l * 0.75, v, naar * cos(h) - w * sin(h), Vector3(l, 1.25 * gr, 0.7), ZWART_D if i % 2 else ZWART, g + "v%d" % i, 0.2)
	_blad(m + w * 3.6 * gr + naar * 0.6, w, naar, Vector3(4.8 * gr, 2.3, 1.1), GLANS, g)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 0.3, 0), Vector3(4.2, 3.6, 3.7), ZWART, "kop")
	_bol(Vector3(2.1, -0.6, 0), Vector3(3.2, 2.7, 3.0), ZWART, "kop", 1.2)
	for i in 3: _staf(Vector3(-2.4, 2.2 - i * 0.8, (i - 1) * 0.6), Vector3(-5.2 - (1 - i) * 0.3, 3.9 - i * 1.7, (i - 1) * 1.1), 0.74, 0.28, ZWART, "kop", 0.3)      # een kuifje in zijn nek
	_kleur(Vector3(1.5, -2.6, 0), Vector3(3.6, 2.2, 4.8), WIT_, "kop")                                       # zijn witte wang
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(0.9, -1.5, kant * 3.2), Vector3(3.0, 1.9, 1.9), WIT_, "kop")
	_kleur(Vector3(4.8, -0.6, 0), Vector3(1.6, 1.5, 2.6), GEEL, "kop")                                       # en het gele vel bij zijn snavel
	var o: float = maxf(s["bek"], {1: 0.5, 3: 1.6}.get(int(p["mond"]), 0.0))
	_T = t * _stelsel(Vector3(4.8, -0.5 + o * 0.08, 0), -o * 0.08)
	_staf(Vector3(-0.4, 0, 0), Vector3(3.0, 0.0, 0), 1.35, 0.90, SNAVEL_, "snavel", 0.3)
	_staf(Vector3(3.0, 0.0, 0), Vector3(6.0, -0.1, 0), 0.90, 0.66, SNAVEL_, "snavel", 0.3)
	_staf(Vector3(6.0, -0.1, 0), Vector3(6.5, -1.3, 0), 0.62, 0.34, SNAVEL_D, "snavel", 0.2)                  # de haak
	_wijs("bek", Vector3(4.6, -0.6, 0))
	_T = t * _stelsel(Vector3(4.6, -1.5 - o * 0.12, 0), o * 0.17)
	_staf(Vector3(-0.3, 0, 0), Vector3(5.2, 0.0, 0), 0.95, 0.42, SNAVEL_D, "onder", 0.3)
	_T = t
	if o > 0.5: _bol(Vector3(5.4, -1.2 - o * 0.12, 0), Vector3(1.7, 0.4 + o * 0.32, 1.1), KEEL, "keel")
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("oog_ver", Vector3(3.7, 1.5, -2.2))
	_wijs("oog", Vector3(3.0, 1.5, 2.8))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de handlamp

## Koper, met een glas waar licht in zit. In zijn vleugel, tussen zijn poten, of hoog om te seinen.
func _de_lamp(t: Transform3D, s: Dictionary) -> void:
	var waar: String = s["lamp"]
	if waar == "" or achter and waar != "grond": return
	_T = Transform3D.IDENTITY
	var m := Vector3(6.4, 0.9, 0.4)
	if waar == "hand":
		m = t * Vector3(3.2, -3.6, 5.0)
		m.y = maxf(m.y, 1.0)
		_staf(t * Vector3(0.4, 1.6, 4.4), m + Vector3(0, 6.0, 0), 1.1, 0.7, GLANS, "greepveer", 0.3)
	elif waar == "hoog": m = t * (Vector3(0.8, 5.4, -3.2) + Vector3(s["ver"][0], s["ver"][1], -float(s["ver"][2])).normalized() * 11.0) + Vector3(1.6, -4.6, -1.2)
	_T = Transform3D(Basis.IDENTITY, m)
	var aan := not s.has("uit")
	_bus(Vector3(0, 0.3, 0), 0.45, 2.3, 2.5, KOPER, "lamp", 0.3)
	_bus(Vector3(0, 2.9, 0), 2.0, 1.85, 2.0, LICHT_ if aan else KOPER_D, "glas", 0.2)
	_bus(Vector3(0, 5.5, 0), 0.5, 2.3, 1.5, KOPER, "kap", 0.3)
	_bus(Vector3(0, 6.3, 0), 0.4, 1.0, 0.7, KOPER_D, "kap", 0.3)
	for i in 6:
		var a := PI * i / 6.0
		var b := PI * (i + 1) / 6.0
		_staf(Vector3(cos(a) * 1.1, 6.6 + sin(a) * 2.1, -cos(a) * 1.1), Vector3(cos(b) * 1.1, 6.6 + sin(b) * 2.1, -cos(b) * 1.1), 0.30, 0.30, KOPER_D, "hengsel")
	_wijs("lamp", Vector3(0, 2.6, 0))
	_wijs("vlam", Vector3(1.35, 2.9, 1.35))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]: groen als flessenglas, met een ooglid dat vindt dat het lang duurde
	0: [["LLLLL", "gXXXg", "gXXog", "gXXXg", ".GGG."], ["LLLL", "gXXg", "gXog", "gXXg", ".GG."]],
	-1: [["LLLLL", "LLLLL", "ggXXg", "gGXXg", ".GGG."], ["LLLL", "LLLL", "gXXg", "gXXg", ".GG."]],
	1: [[".....", ".LLL.", "LL.LL", "L...L", "....."], ["....", ".LL.", "LLLL", "L..L", "...."]],
	2: [["..LLL", "LLLgg", "gXXog", "gXXGg", ".GGG."], ["LL..", "ggLL", "gXog", "gXXg", ".GG."]],
	3: [[".....", ".....", "L...L", "LL.LL", ".LLL."], ["....", "....", "L..L", "LLLL", ".LL."]],
	4: [[".ggg.", "ggggg", "gXXgg", "gXXgg", "ggggg", ".ggg."], [".gg.", "gggg", "gXXg", "gXXg", "gggg", ".gg."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": INKT, "o": Color("#E9FFF4"), "g": Color("#5FC7A4"), "G": Color("#3F9C83"), "L": GLANS_L, "v": Color("#FFF8DC"), "V": Color("#F7B94C")}
	var oog := int(p["oog"]) if OGEN.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if _punt.has("vlam") and str(doet["lamp"]) != "":
		K.merge({"s": KOPER_D, "w": Color("#FFFBEA"), "r": Color("#FFD977")}, true)
		_rij(img, z, "vlam", ["sVvvvVs", "svvwvvs", "svwVwvs", "svwVwvs", "sVvVvVs"] if not doet.has("uit") else ["vvvvvvv", "sssssss", ".......", "sssssss", "......."], K, o, spiegel)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	achter = false
	_kas = ["", {}]
	_bouw(naam)
	if _punt.has("lamp"): uit["lamp"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt.get(k, _punt["rug"]), 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
