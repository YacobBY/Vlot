# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## HAAS, van het weggetje (Hup en Los). Mager en lang, op twee lange benen, bruin met een witte buik. Hij praat en rent te vlug: zijn oren waaien altijd achterover, en zijn rode sjaal wappert altijd achter hem aan, ook als hij stilstaat.
##   ren (A en B)     doe("ren"): een wolk van poten, en stofwolkjes achter hem. Hij komt zelf niet vooruit: laat het spel hem schuiven
##   ratel (A en B)   hij praat zo vlug dat zijn hele kop ervan schudt ("Kheb een sokvoorje!")
##   hijg (A en B)    uitgerend: voorover, handen op zijn knieen, zijn tong uit zijn mond
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel. Alles wat een houding anders maakt staat in DOE.

const SJAAL := Color("#E05A4A")
const SJAAL_L := Color("#B53E3A")             ## de streep en de franje. Geen geel (op ware grootte lijken het vlammetjes) en geen wit (dan is het een zuurstok)
const PUNT := Color("#5C3E34")                 ## de punten van zijn oren
const STOF := Color("#F4EAD8")

## op: van de vloer; heup: [vooruit, omhoog]; schuin: het lijf voorover; zij: opzij; kop: [vooruit, omhoog] vanaf rust; knik (voorover), draai (erbij, naar de kijker) en scheef van de kop;
## oor: waar zijn oren heen waaien [vooruit, omhoog, naar buiten]; ver en dicht: de armen, elk [elleboog x y z, hand x y z] vanaf de schouder, z = naar buiten; voetv en voetd: [vooruit, omhoog, tenen omhoog, knie naar voren];
## wind: waar zijn sjaal heen waait [vooruit, omhoog]; golf: hoe hij slingert; hangt: geen wind, hij hangt recht naar beneden.
const STIL := {"op": 0.0, "heup": [-0.6, 11.0], "schuin": 0.14, "zij": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "oor": [-1.0, 0.45, 0.10],
	"ver": [0.9, -3.0, 1.4, 3.2, -5.0, 0.6], "dicht": [-1.0, -3.0, 1.9, 1.4, -5.4, 1.5], "voetv": [1.6, 0.0, 0.0, 2.0], "voetd": [-1.4, 0.0, 0.0, 2.0], "wind": [-1.0, 0.0], "golf": 1.0, "ren": 0}
const DOE := {
	"kijk": {"kop": [-0.2, 0.8], "draai": -0.30, "scheef": -0.10, "oor": [-0.55, 1.0, 0.24], "golf": -1.0, "schuin": 0.08},
	"praatA": {"kop": [0.5, 0.5], "knik": -0.10, "ver": [1.8, -1.8, 2.0, 5.2, -0.2, 2.2], "dicht": [1.0, -2.2, 2.6, 4.2, -2.0, 2.4], "golf": -1.0},
	"praatB": {"kop": [0.3, -0.2], "knik": 0.04, "ver": [1.8, -2.6, 2.0, 5.2, -3.0, 2.4], "dicht": [1.0, -1.8, 2.6, 4.4, 0.0, 2.6]},
	"ratelA": {"kop": [0.9, 0.5], "knik": -0.10, "scheef": 0.10, "ver": [1.8, -1.0, 2.4, 4.6, 2.0, 3.4], "dicht": [1.0, -2.4, 2.8, 4.2, -2.6, 3.0], "golf": -1.0, "zij": 0.03},
	"ratelB": {"kop": [0.9, 0.0], "knik": -0.02, "scheef": -0.10, "ver": [1.8, -2.4, 2.4, 5.0, -2.6, 2.8], "dicht": [1.0, -1.0, 2.8, 3.8, 1.8, 3.6], "zij": -0.03},
	"blijA": {"knik": -0.08, "kop": [0.2, 0.3], "oor": [-0.9, 0.95, 0.35], "ver": [0.8, -1.0, 3.0, 2.4, 1.8, 4.6], "dicht": [0.4, -1.0, 3.2, 1.8, 1.8, 4.8], "scheef": 0.08},
	"blijB": {"op": 1.6, "knik": -0.10, "kop": [0.2, 0.7], "oor": [-0.8, 1.05, 0.45], "ver": [0.8, -0.6, 3.2, 2.0, 2.6, 5.2], "dicht": [0.4, -0.6, 3.4, 1.4, 2.6, 5.4], "scheef": -0.08, "golf": -1.0, "voetv": [1.6, 0.0, -0.3, 2.0], "voetd": [-1.4, 0.0, -0.3, 2.0]},
	"juichA": {"op": 5.0, "knik": -0.20, "kop": [0.2, 0.6], "oor": [-0.55, 1.05, 0.55], "ver": [0.4, 1.8, 3.0, 1.0, 6.8, 5.0], "dicht": [0.0, 1.8, 3.2, 0.4, 6.8, 5.4], "voetv": [2.6, 1.4, 0.3, 2.4], "voetd": [-3.0, 1.2, -0.7, 1.4], "schuin": 0.02, "wind": [-1.0, -0.25]},
	"juichB": {"knik": -0.12, "kop": [0.2, 0.3], "oor": [-0.7, 0.95, 0.50], "ver": [0.6, 0.8, 3.4, 1.4, 4.8, 6.4], "dicht": [0.2, 0.8, 3.6, 0.8, 4.8, 6.8], "schuin": 0.04, "golf": -1.0},
	"schrikA": {"op": 3.6, "schuin": -0.14, "kop": [-0.6, 1.2], "knik": -0.06, "oor": [-0.20, 1.0, 0.42], "ver": [1.6, 0.2, 3.2, 3.6, 3.6, 4.4], "dicht": [1.0, 0.2, 3.4, 2.8, 3.6, 4.8], "voetv": [3.2, 0.8, 0.5, 2.0], "voetd": [0.4, 0.2, 0.4, 2.0], "wind": [-0.6, 0.9]},
	"schrikB": {"schuin": -0.12, "kop": [-0.5, 0.8], "oor": [-0.32, 1.0, 0.34], "ver": [2.2, -1.6, 1.6, 4.0, 1.4, 0.8], "dicht": [1.8, -1.6, 1.8, 3.6, 1.4, 1.0], "voetv": [2.2, 0.0, 0.0, 2.0], "wind": [-0.8, 0.6], "golf": -1.0},
	"sip": {"schuin": 0.24, "heup": [-0.8, 10.4], "kop": [0.9, -1.6], "knik": 0.28, "oor": [-0.85, -0.75, 0.55], "ver": [0.6, -3.4, 0.8, 1.8, -7.0, 0.2], "dicht": [0.2, -3.4, 1.0, 1.4, -7.0, 0.6], "wind": [-0.05, -1.0], "golf": 0.3, "hangt": true},
	"wijs": {"schuin": 0.22, "kop": [0.3, 0.3], "draai": -0.10, "ver": [3.6, -0.2, 1.0, 9.2, 1.0, 0.6], "dicht": [-1.6, -2.4, 2.2, 0.8, -4.6, 2.6]},
	"wuifA": {"ver": [0.8, 0.8, 3.6, 1.2, 6.8, 6.6], "scheef": 0.08, "kop": [0.0, 0.3]},
	"wuifB": {"ver": [1.0, 0.4, 3.8, 3.4, 5.0, 8.0], "scheef": 0.03, "kop": [0.0, 0.3], "golf": -1.0},
	"zit": {"heup": [-2.0, 4.8], "schuin": 0.04, "stand": "zit", "ver": [1.6, -2.8, 1.8, 4.6, -4.2, 1.2], "dicht": [1.2, -2.8, 2.2, 4.0, -4.4, 1.6]},
	"loopA": {"schuin": 0.42, "heup": [-0.6, 10.4], "kop": [0.8, -0.2], "knik": -0.24, "oor": [-1.0, 0.42, 0.18], "voetv": [5.8, 1.6, 0.5, 2.6], "voetd": [-6.4, 2.4, -0.9, 1.0], "ver": [-2.2, -2.0, 1.6, -3.4, -4.6, 2.0], "dicht": [2.0, -2.0, 1.8, 5.2, -0.8, 1.0], "wind": [-1.0, 0.0], "golf": -1.0},
	"loopM": {"schuin": 0.36, "heup": [-0.6, 11.2], "op": 0.8, "kop": [0.6, 0.2], "knik": -0.20, "oor": [-1.0, 0.52, 0.20], "voetv": [0.8, 1.8, -0.2, 3.0], "voetd": [-0.6, 0.0, 0.0, 2.2], "wind": [-1.0, 0.12], "golf": 0.3},
	"loopB": {"schuin": 0.42, "heup": [-0.6, 10.4], "kop": [0.8, -0.2], "knik": -0.24, "oor": [-1.0, 0.42, 0.18], "voetv": [-9.6, 4.0, -1.2, -1.0], "voetd": [5.0, 1.2, 0.4, 2.4], "ver": [2.0, -2.0, 1.6, 5.2, -0.8, 0.8], "dicht": [-2.2, -2.0, 1.8, -3.4, -4.6, 2.2], "wind": [-1.0, 0.16]},
	"hap1": {"schuin": 0.86, "heup": [-3.2, 9.4], "kop": [0.8, -1.6], "knik": -0.10, "oor": [-1.0, 0.50, 0.26], "ver": [1.8, -2.4, 1.0, 3.8, -4.6, 0.6], "dicht": [1.8, -2.4, 1.2, 3.8, -4.6, 0.8]},
	"hap2": {"schuin": 1.02, "heup": [-3.4, 9.0], "kop": [0.8, -2.6], "knik": 0.06, "oor": [-1.0, 0.60, 0.26], "ver": [1.8, -2.4, 1.0, 4.2, -4.0, 0.6], "dicht": [1.8, -2.4, 1.2, 4.2, -4.0, 0.8], "golf": -1.0},
	"slaaptA": {"stand": "lig"},
	"slaaptB": {"stand": "lig", "adem": 0.6},
	"renA": {"schuin": 0.80, "heup": [-0.2, 13.4], "kop": [1.2, 0.0], "knik": -0.52, "oor": [-1.0, 0.16, 0.14], "ver": [-2.4, -1.6, 1.8, -4.6, -3.0, 2.4], "dicht": [-2.4, -1.6, 2.0, -4.6, -3.0, 2.8], "wind": [-1.0, -0.05], "golf": -1.2, "ren": 1},
	"renB": {"schuin": 0.84, "heup": [-0.2, 13.9], "kop": [1.2, 0.2], "knik": -0.56, "oor": [-1.0, 0.24, 0.16], "ver": [-2.4, -1.2, 1.8, -4.8, -2.0, 2.4], "dicht": [-2.4, -1.2, 2.0, -4.8, -2.0, 2.8], "wind": [-1.0, 0.10], "golf": 1.2, "ren": 2},
	"hijgA": {"schuin": 0.72, "heup": [-2.4, 9.4], "kop": [0.6, -0.6], "knik": -0.30, "oor": [-0.9, -0.35, 0.50], "ver": [0.6, -2.6, 1.6, 2.6, -5.2, 0.6], "dicht": [0.6, -2.6, 1.8, 2.6, -5.2, 0.8], "voetv": [0.8, 0.0, 0.0, 2.6], "wind": [0.0, -1.0], "golf": 0.3, "hangt": true},
	"hijgB": {"schuin": 0.64, "heup": [-2.4, 9.7], "kop": [0.6, 0.2], "knik": -0.26, "oor": [-0.9, -0.34, 0.50], "ver": [0.6, -2.8, 1.6, 2.2, -5.6, 0.6], "dicht": [0.6, -2.8, 1.8, 2.2, -5.6, 0.8], "voetv": [0.8, 0.0, 0.0, 2.6], "wind": [0.0, -1.0], "golf": -0.3, "hangt": true},
}

func _init(_pak := "") -> void:
	groot = 0.98
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#C08A5B"), "d": Color("#8F6042"), "e": Color("#EFB7A0"), "l": Color("#FFF5E4"), "t": Color("#8F6042")},
		"loop": [2.1, 0.66, 3.4],                     # veruit de vlugste
		"staat": "twee",
		"plek": "geitwei",
		"eigen": {"renA": {"mond": 1}, "renB": {"mond": 3}, "ratelA": {"mond": 3}, "ratelB": {"mond": 1}, "hijgA": {"mond": 4, "oog": 3}, "hijgB": {"mond": 4, "oog": 2}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB", "ratelA", "ratelB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

static func _v(l: Array, van: int, kant: float) -> Vector3: return Vector3(l[van], l[van + 1], l[van + 2] * kant)

func model() -> void:
	var s := doet
	if s.get("stand", "") == "lig": return _ligt(s)
	var heup := Vector3(s["heup"][0], s["heup"][1] + s["op"], 0)
	var lijf := _stelsel(heup, s["schuin"], 0.20 if not achter else 0.0, s["zij"])
	if int(s["ren"]) > 0: _wolk(heup, int(s["ren"]))
	else: for kant: float in [-1.0, 1.0]: _been(heup, kant, s)
	_romp(lijf)
	for kant: float in [-1.0, 1.0]:
		var a: Array = s["ver"] if kant < 0.0 else s["dicht"]
		_arm(lijf * Vector3(0.6, 7.6, kant * 2.7), lijf.basis, _v(a, 0, kant), _v(a, 3, kant), "arm%d" % kant)
	var nek: Vector3 = lijf * Vector3(0.4, 9.6, 0)
	var kop: Vector3 = nek + Vector3(1.4, 4.4, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop += Vector3(-1.0, -0.8, 0)
	kop.y = maxf(kop.y, 5.0)
	_T = Transform3D.IDENTITY
	_staf(lijf * Vector3(0.3, 8.0, 0), kop + Vector3(-1.0, -1.8, 0), 2.5, 2.4, C["b"], "lijf", 1.5)
	_sjaal(nek, kop, s)
	_kop(_stelsel(kop, s["knik"] + float(s["schuin"]) * 0.25, (0.48 if not achter else -0.34) + s["draai"] * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = lijf
	_wijs("rug", Vector3(-3.0, 6.0, 0))
	_ruim.assign([Vector3(-16, 30, 0), Vector3(14, 0, 0)])

func _romp(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.3, 0.2, 0), Vector3(3.9, 4.2, 3.9), C["b"], "lijf")
	_bol(Vector3(0.2, 6.4, 0), Vector3(3.2, 4.0, 3.3), C["b"], "lijf", 4.0)
	_kleur(Vector3(3.5, 3.2, 0), Vector3(3.2, 6.6, 2.6), C["l"], "lijf")
	_bol(Vector3(-4.2, -0.6, 0), Vector3(1.9, 1.9, 1.8), C["l"], "staart")
	_kleur(Vector3(-4.6, 0.9, 0), Vector3(2.4, 1.2, 2.4), PUNT, "staart")

## Een lang been: een stevige dij, een knie die naar voren knikt, en een lange voet.
func _been(heup: Vector3, kant: float, s: Dictionary) -> void:
	var g := "been%d" % kant
	var q: Array = s["voetv"] if kant < 0.0 else s["voetd"]
	_T = Transform3D.IDENTITY
	var h := heup + Vector3(0.2, -1.0, kant * 2.1)
	if s.get("stand", "") == "zit":
		var knie := Vector3(4.0, 7.4, kant * 3.4)
		_staf(h, knie, 2.5, 1.7, C["b"], g, 1.0)
		_staf(knie, Vector3(3.6, 1.6, kant * 3.2), 1.5, 1.1, C["b"], g, 0.6)
		_voet(_stelsel(Vector3(4.0, 1.3, kant * 3.2), 0.0, -0.14 * kant), g)
		return
	var x: float = q[0] if not achter or absf(q[0]) > 3.5 else -float(q[0]) - 0.4               # van achteren de andere voet voor: dan zie je ze allebei
	var enkel := Vector3(x, 1.3 + q[1] + s["op"], kant * 2.5)
	var knie := (h + enkel) * 0.5 + Vector3(q[3], 0.7, kant * 0.4)
	_staf(h, knie, 2.7, 1.7, C["b"], g, 1.0)
	_staf(knie, enkel, 1.5, 1.05, C["b"], g, 0.6)
	_voet(_stelsel(enkel, -q[2], -0.14 * kant), g)

func _voet(t: Transform3D, g: String) -> void:
	_T = t
	_staf(Vector3(-0.9, 0.0, 0), Vector3(3.9, -0.1, 0), 1.15, 1.35, C["d"], g, 0.5)
	_T = Transform3D.IDENTITY

func _arm(s: Vector3, b: Basis, e: Vector3, h: Vector3, g: String) -> void:
	_T = Transform3D.IDENTITY
	e = s + e
	h = s + h
	_staf(s, e, 1.35, 1.1, C["b"], g)
	_staf(e, h, 1.1, 0.95, C["b"], g, 0.5)
	_bol(h + (h - e).normalized() * 0.5, Vector3.ONE * 1.45, C["d"], g, 0.3)

# ------------------------------------------------------------------------------ de sjaal

## Een band om zijn hals, en twee slippen die achter hem aan wapperen: rood, met een donkerrode streep en franje.
func _sjaal(nek: Vector3, kop: Vector3, s: Dictionary) -> void:
	var as_ := (kop + Vector3(-1.0, 0, 0) - nek).normalized()
	_T = Transform3D(Basis(Vector3.BACK, -atan2(as_.x, as_.y) * 0.7), nek + Vector3(0.5, -0.3, 0))
	_bol(Vector3(0.2, 0.0, 0), Vector3(3.9, 1.8, 4.0), SJAAL, "sjaal")
	_T = Transform3D.IDENTITY
	var w := Vector3(s["wind"][0], s["wind"][1], 0).normalized()
	var op := Vector3(-w.y, w.x, 0) * (1.0 if w.x > 0.0 else -1.0)
	for i in 2:
		if s.has("onder") or s.has("hangt") and i == 1: break                                                              # als hij slaapt liggen ze onder hem; hangt hij, dan zie je er een
		var l: float = [13.0, 9.0][i] if not s.has("hangt") else 8.2
		var g := "slip%d" % i
		var golf: float = float(s["golf"]) * [1.0, -0.9][i]
		var van := nek + Vector3(-2.2, 0.9 - i * 0.9, 1.0 - i * 1.4)
		if s.has("hangt"): van = nek + Vector3(0.2, 0.6, 4.7)                # geen wind: recht naar beneden, naast zijn schouder
		var was := van
		for k in 8:
			var u := (k + 1) / 8.0
			var nu := van + w * l * u + op * (sin(u * 6.6) * 2.1 * golf * minf(u * 1.8, 1.0) + (1.8 - i * 5.0) * u) + Vector3(0, 0, sin(u * 4.0) * 0.8 * golf)
			nu.y = maxf(nu.y, 0.9)
			_blad((was + nu) * 0.5, nu - was, Vector3(0, 1, 0), Vector3(was.distance_to(nu) * 0.5 + 1.0, 0.95 + u * 0.75, 0.55), SJAAL_L if k == 6 else SJAAL, g, 0.3)
			was = nu
			if k == 7: for f in [-1, 0, 1]: _staf(nu, nu + w * 1.9 + op * f * 0.9, 0.5, 0.35, SJAAL_L, g, 0.2)      # franje

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 0.3, 0), Vector3(4.5, 4.5, 4.5), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.4, -1.7, kant * 2.2), Vector3(3.4, 2.7, 2.9), C["b"], "kop", 2.0)
	_bol(Vector3(4.6, -1.6, 0), Vector3(2.8, 2.0, 2.3), C["l"], "kop", 1.0)                # een langere snuit dan het konijn
	if int(p["mond"]) in [3, 4]: _bol(Vector3(4.0, -3.2, 0), Vector3(2.0, 1.4, 1.8), C["l"], "kop", 0.8)
	_kleur(Vector3(3.8, -3.2, 0), Vector3(4.8, 2.5, 4.4), C["l"], "kop")
	for kant: float in [-1.0, 1.0]: _oor(kant, s)
	# een plukje haar tussen zijn oren
	_staf(Vector3(0.8, 4.4, 0), Vector3(-0.6, 6.0, 0.4), 0.9, 0.35, C["d"], "kop", 0.5)
	_wijs("oog_ver", Vector3(4.0, 1.4, -2.6 if int(p["oog"]) != 4 else -2.3))
	_wijs("oog", Vector3(3.9, 1.4, 2.8))
	_wijs("neus", Vector3(7.1, -0.7, 0))
	_wijs("bek", Vector3(6.9, -2.3, 0))
	_wijs("wang", Vector3(3.6, -1.3, 4.0))
	_wijs("wang_ver", Vector3(4.0, -1.3, -3.8))

## Een heel lang oor, met een roze hart en een donkere punt. Het waait de kant op van `oor`: dat is een richting in de wereld, want de wind draait niet mee met zijn kop.
func _oor(kant: float, s: Dictionary) -> void:
	var g := "oor%d" % kant
	var m := _T * Vector3(-1.0, 3.6, kant * 2.0)
	var w := Vector3(s["oor"][0], s["oor"][1], s["oor"][2] * kant).normalized()
	if achter and w.y > 0.0: w = (w + Vector3(0.25, 0.62, 0.0)).normalized()                 # van achteren wat hoger: plat op zijn kop lijkt het een pet
	var eerst := (_T.basis * Vector3(-0.2, 1.0, kant * 0.25) + w * 0.6).normalized() if float(s["oor"][1]) > 0.0 else (w + Vector3(0, 1.0, kant * 0.4)).normalized()      # eerst een stukje omhoog, en dan met de wind mee
	if float(s["oor"][1]) < -0.3 and kant < 0.0 and not achter: w = Vector3(0.45, s["oor"][1], -float(s["oor"][2])).normalized()      # hangen: dit oor valt aan de andere kant van zijn kop
	var was := _T
	_T = Transform3D.IDENTITY
	var a := m + eerst * 2.6
	_staf(m, a, 1.3, 1.6, C["b"], g, 0.4)
	var dwars := Vector3(0.25, 0, 1) if not achter else Vector3(-0.25, 0, 1)
	_blad(a + w * 4.9, w, dwars, Vector3(6.5, 2.15, 1.05), C["b"], g, 1.2)
	var b := _vlak(w, dwars)
	var n := b.z * signf(b.z.dot(Vector3(0.4, 1, 0)))                                       # het hart ligt boven: daar kijken we op
	_vlek.append([Transform3D(b, a + w * 4.2 + n * 1.0).affine_inverse(), Vector3(5.0, 1.35, 0.95), C["e"], g])
	_kleur(a + w * 10.4, Vector3.ONE * 3.0, PUNT, g)
	_T = was

# ------------------------------------------------------------------------------ rennen en slapen

## Een wolk van poten: acht benen in een wiel, die elkaar achternazitten, en stof achter hem.
func _wolk(heup: Vector3, beeld: int) -> void:
	_T = Transform3D.IDENTITY
	var m := Vector3(heup.x - 1.2, 7.6, 0)
	for i in 8:
		var h := TAU * (i + (0.5 if beeld == 2 else 0.0)) / 8.0 + 0.2
		if sin(h) > 0.80: continue                                                            # daar zit zijn lijf
		var r := Vector3(cos(h) * 1.12, sin(h), 0)
		var z := 2.6 if i % 2 == 0 else -1.6
		var eind := m + r * 5.9 + Vector3(0, 0, z)
		var g := "ren%d" % i
		_staf(m + r * 1.5 + Vector3(0, 0, z * 0.7), eind, 1.0, 0.85, C["b"], g, 0.3)
		var langs := Vector3(sin(h), -cos(h), 0)                                               # onderaan naar achteren, bovenaan naar voren
		_staf(eind - langs * 0.9, eind + langs * 2.6, 1.0, 1.25, C["d"], g, 0.4)
	for q: Array in ([[-9.6, 1.7, 3.0, 2.2], [-12.6, 3.2, 0.8, 1.8], [-15.4, 1.5, 2.4, 1.2], [-10.8, 1.2, -1.6, 1.5]] if beeld == 1 else [[-10.4, 2.7, 1.8, 2.0], [-13.6, 1.7, 3.0, 1.7], [-16.4, 3.4, 1.2, 1.1], [-9.0, 1.2, 3.6, 1.5]]):
		_bol(Vector3(q[0], q[1], q[2]), Vector3.ONE * float(q[3]), STOF, "stof", 0.8)

func _ligt(s: Dictionary) -> void:
	var adem: float = s.get("adem", 0.0)
	_T = Transform3D.IDENTITY
	_bol(Vector3(-5.0, 3.6 + adem * 0.5, 0), Vector3(4.8, 3.9 + adem, 4.3), C["b"], "lijf")
	_bol(Vector3(0.6, 3.0 + adem * 0.3, 0), Vector3(4.6, 3.2 + adem * 0.6, 3.5), C["b"], "lijf", 4.0)
	_bol(Vector3(-9.6, 2.4, 0), Vector3(1.9, 1.9, 1.8), C["l"], "staart")
	_wijs("rug", Vector3(-3, 7.4, 0))
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(-5.4, 2.4, kant * 3.4), Vector3(-2.4, 2.6, kant * 4.6), 2.5, 1.7, C["b"], "been%d" % kant, 1.0)
		_voet(_stelsel(Vector3(-4.0, 1.2, kant * 5.0), 0.0, -0.10 * kant), "been%d" % kant)
		_staf(Vector3(3.4, 2.2, kant * 2.6), Vector3(8.6, 1.2, kant * 3.4), 1.3, 1.1, C["b"], "arm%d" % kant)
		_bol(Vector3(9.2, 1.2, kant * 3.5), Vector3(1.7, 1.2, 1.4), C["d"], "arm%d" % kant, 0.3)
	var nek := Vector3(3.6, 4.0, 0)
	var kop := Vector3(6.6, 5.0 + adem * 0.3, 0)
	_sjaal(nek, kop + Vector3(0, 2, 0), {"wind": [-1.0, 0.0], "golf": 0.0, "onder": true})
	_kop(_stelsel(kop, 0.10, 0.5 if not achter else -0.34, 0.06), {"oor": [-1.0, 0.10, 0.28]})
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
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mwwm", "mttm", ".mm."], 2: [".ll.", "l..l"], 3: ["mwwm", "mmmm", "mttm", ".mm."], 4: ["mwwm", "mttm", ".tt.", ".tt."]}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#46302B"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": huid, "d": huid.darkened(0.16), "r": Color("#F2A58C"), "b": huid.darkened(0.42), "N": Color("#B5665F"), "n": Color("#E0A096"), "l": Color("#8A5F50"), "m": MOND, "t": TONG}
	if oog != 4:
		_erop(img, z, "wang", ["rr", "rr"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog == 2:                                  # sip: wenkbrauwen die naar buiten afhangen
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [3, 4] else 0))
	_erop(img, z, "neus", ["nNN", ".N."], K, o, spiegel)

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
