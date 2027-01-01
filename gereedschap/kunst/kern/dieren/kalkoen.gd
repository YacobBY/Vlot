# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## KALKOEN (voor alle spellen): dirigent van een orkest dat er niet is. Hij hoort het wel. Een kaal blauw hoofd met wilde witte haren opzij, rode lellen, een rokjas met een wit hemd en een gele strik,
## en achter hem zijn staart: een grote waaier, die zegt hoe het met hem gaat. Wijd open als hij trots is, half dicht als hij sip is, en dicht als hij slaapt.
##   dirigeert (A en B)    zijn armen omhoog, ogen dicht, en dan een grote zwaai naar beneden; zo lang als de muziek duurt
##   slot (A, M, B)        het laatste akkoord: omhoog, een wijde zwaai, en dan staat hij stil met zijn vuist dicht. Hij blijft op B
##   buigt (A en B)        voor het publiek dat er ook niet is
##   tikt (A en B)         hij tikt met zijn stokje in zijn hand: opletten allemaal
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
## De poten zijn die van de haan (haan.gd, uit Baab).

const JAS := Color("#565080")
const JAS_D := Color("#454069")
const HEMD := Color("#FFFAF0")
const STRIK := Color("#F2BE4E")
const LEL := Color("#DC5B54")
const HAAR := Color("#FBF7F0")
const VEER := Color("#9A6549")
const VEER_D := Color("#70483B")
const VEER_R := Color("#C9694A")
const PUNT := Color("#FBEBCB")
const HAND := Color("#E6BE8E")                                ## lichter dan zijn waaier: anders zie je zijn zwaaiende hand niet
const STOK := Color("#FFF3DA")
const KURK := Color("#D39A5E")

## [elleboog, hand, waar het stokje heen wijst], vanaf het midden van zijn lijf, voor de arm aan jouw kant; aan de andere kant gespiegeld. Het stokje zit altijd in zijn verre vleugel.
const ARM := {
	"rust": [Vector3(0.6, 1.2, 8.4), Vector3(4.8, -1.4, 7.8), Vector3(0.75, 0.75, 0.55)],
	"zij": [Vector3(0.0, 2.0, 9.0), Vector3(4.2, 1.2, 9.2)],
	"slap": [Vector3(0.2, 0.6, 7.6), Vector3(1.6, -4.0, 7.8), Vector3(0.35, -1.0, 0.25)],
	"op": [Vector3(1.4, 6.8, 10.2), Vector3(2.8, 13.4, 12.2), Vector3(0.30, 1.0, 0.10)],
	"half": [Vector3(2.6, 4.6, 10.4), Vector3(7.4, 8.4, 11.4), Vector3(0.9, 0.9, 0.1)],
	"breed": [Vector3(0.4, 3.8, 10.8), Vector3(3.2, 4.4, 15.8), Vector3(0.45, 0.30, 1.0)],
	"neer": [Vector3(3.2, 1.0, 9.6), Vector3(8.4, -2.0, 11.0), Vector3(0.9, -0.55, 0.6)],
	"wijs": [Vector3(4.0, 3.2, 8.6), Vector3(9.8, 4.6, 9.4), Vector3(1.0, 0.16, 0.20)],
	"zwaaiA": [Vector3(1.2, 6.4, 10.4), Vector3(3.0, 12.2, 13.2), Vector3(-0.3, 1.0, 0.7)],
	"zwaaiB": [Vector3(1.2, 5.8, 10.8), Vector3(4.6, 10.0, 15.0), Vector3(0.5, 0.7, 1.0)],
	"borst": [Vector3(3.0, 0.2, 8.6), Vector3(7.8, 2.4, 3.6), Vector3(0.1, 1.0, -0.3)],
	"rug": [Vector3(-2.8, 0.6, 8.2), Vector3(-5.0, -1.4, 5.2), Vector3(-0.6, -0.8, 0.2)],
	"schrikt": [Vector3(2.6, 4.2, 9.8), Vector3(6.2, 8.8, 9.4), Vector3(0.5, 1.0, -0.3)],
	"hand": [Vector3(3.2, 0.2, 8.8), Vector3(8.2, 0.6, 5.6), Vector3(0.3, 0.3, 1.0)],
	"tik_op": [Vector3(3.4, 2.4, 9.0), Vector3(8.0, 4.6, 6.8), Vector3(0.35, 0.55, -1.0)],
	"tik_neer": [Vector3(3.4, 1.8, 9.0), Vector3(8.2, 2.6, 6.0), Vector3(0.20, -0.10, -1.0)],
	"zit": [Vector3(1.6, 0.0, 8.4), Vector3(5.4, -3.4, 7.2), Vector3(0.9, 0.55, 0.4)],
}
## op: van de vloer; laag: hij zakt door zijn poten; helt: voorover; rol: opzij; kop [vooruit, omhoog], knik, kijk (opzij) en scheef; arm: [dichtbij, ver] uit ARM;
## wijd, straal, til: zijn waaier (1 = open; hoe groot; hoe ver naar achteren); bek: hoe ver open; lel: hoe ver zijn lel opzij zwaait
const STIL := {"stand": "staat", "op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "arm": ["zij", "rust"], "wijd": 1.0, "straal": 1.0, "til": 0.10, "bek": 0.0, "lel": 0.0,
	"voetd": [0.0, 0.0], "voetv": [0.0, 0.0], "bol": 0.0}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": 0.30, "kop": [-0.3, 1.0], "scheef": -0.12, "lel": 0.3},
	"praatA": {"arm": ["zij", "half"], "kop": [0.3, 0.7], "knik": -0.10, "bek": 2.4}, "praatB": {"arm": ["zij", "rust"], "kop": [0.1, -0.3], "knik": 0.05, "bek": 0.7, "lel": 0.3},
	"wijs": {"arm": ["zij", "wijs"], "helt": 0.05}, "wuifA": {"arm": ["zij", "zwaaiA"], "bek": 0.8, "scheef": 0.06}, "wuifB": {"arm": ["zij", "zwaaiB"], "bek": 0.8},
	"blijA": {"arm": ["borst", "half"], "scheef": 0.10, "rol": 0.04, "bek": 0.9, "straal": 1.05, "lel": 0.4}, "blijB": {"arm": ["borst", "zwaaiB"], "scheef": -0.08, "rol": -0.04, "bek": 0.9, "kop": [0.0, 0.7], "straal": 1.08, "lel": -0.4},
	"juichA": {"op": 3.6, "arm": ["op", "op"], "bek": 2.4, "knik": -0.20, "kop": [0.0, 1.0], "straal": 1.12, "voetd": [-0.8, 0.0], "voetv": [1.0, 0.4]}, "juichB": {"arm": ["breed", "zwaaiB"], "bek": 1.4, "knik": -0.10, "straal": 1.06},
	"schrikA": {"op": 2.8, "arm": ["schrikt", "schrikt"], "helt": -0.12, "kop": [-0.8, 2.2], "bek": 1.8, "straal": 1.18, "til": 0.26, "voetd": [1.2, 0.0], "voetv": [0.4, 0.8]},
	"schrikB": {"arm": ["schrikt", "schrikt"], "helt": -0.08, "kop": [-0.8, 1.2], "bek": 1.1, "straal": 1.12, "til": 0.18},
	"sip": {"arm": ["slap", "slap"], "laag": 0.6, "helt": 0.10, "kop": [1.8, -3.0], "knik": 0.34, "wijd": 0.52, "straal": 0.94, "til": 0.72},
	"zit": {"stand": "zit", "arm": ["zit", "zit"]},
	"slaaptA": {"stand": "zit", "arm": ["borst", "slap"], "kop": [1.4, -3.4], "knik": 0.40, "scheef": 0.10, "wijd": 0.24, "til": 1.00}, "slaaptB": {"stand": "zit", "arm": ["borst", "slap"], "kop": [1.3, -2.8], "knik": 0.36, "scheef": 0.10, "wijd": 0.26, "til": 0.96, "bol": 0.5},
	"hap1": {"helt": 0.42, "kop": [3.4, -7.0], "knik": 0.40, "arm": ["rug", "rug"], "til": -0.10, "lel": 0.5}, "hap2": {"helt": 0.60, "kop": [4.6, -12.0], "knik": 0.66, "arm": ["rug", "rug"], "til": -0.24, "lel": -0.3, "bek": 0.8},
	"loopA": {"rol": 0.07, "kop": [1.2, -0.2], "voetv": [3.0, 0.9], "voetd": [-1.8, 0.0], "arm": ["zij", "rust"], "lel": 0.5}, "loopM": {"op": 0.5, "kop": [-0.3, 0.4], "voetd": [0.8, 1.5]},
	"loopB": {"rol": -0.07, "kop": [1.2, -0.2], "voetd": [3.0, 0.9], "voetv": [-1.8, 0.0], "arm": ["zij", "rust"], "lel": -0.5},
	"dirigeertA": {"arm": ["op", "op"], "knik": -0.16, "kop": [-0.2, 1.0], "straal": 1.06, "scheef": 0.06},
	"slotA": {"arm": ["op", "op"], "knik": -0.16, "kop": [-0.2, 1.0], "straal": 1.06, "scheef": 0.06},
	"slotM": {"arm": ["breed", "zwaaiB"], "knik": 0.0, "scheef": -0.10, "rol": 0.04, "straal": 1.03, "lel": 0.6},
	"slotB": {"arm": ["borst", "half"], "knik": -0.14, "kop": [-0.1, 1.2], "helt": -0.05, "straal": 1.14, "bol": 0.4},
	"dirigeertB": {"arm": ["neer", "neer"], "knik": 0.20, "kop": [0.6, -1.0], "helt": 0.12, "scheef": -0.10, "rol": -0.05, "straal": 1.0, "lel": -0.7},
	"buigtA": {"arm": ["borst", "rug"], "helt": 0.20, "kop": [1.2, -1.2], "knik": 0.16, "straal": 1.04}, "buigtB": {"arm": ["borst", "rug"], "helt": 0.56, "kop": [3.0, -6.6], "knik": 0.46, "til": -0.06, "straal": 1.10},
	"tiktA": {"arm": ["hand", "tik_op"], "kop": [0.1, 0.4]}, "tiktB": {"arm": ["hand", "tik_neer"], "kop": [0.2, -0.2], "knik": 0.08, "lel": 0.4},
}

var s := {}
var achter := false
var _kasten := {}

func _init() -> void: groot = 0.97

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B4CCDD"), "d": VEER_D, "e": Color("#F3AE45"), "l": HEMD},
		"loop": [0.9, 0.40, 1.5], "staat": "twee", "plek": "erf",
		"eigen": {"dirigeertA": {"oog": 3, "mond": 1}, "dirigeertB": {"oog": 3}, "slotA": {"oog": 3, "mond": 1}, "slotM": {"oog": 3}, "slotB": {"oog": 1}, "buigtA": {"oog": 0}, "buigtB": {"oog": 3}, "tiktA": {}, "tiktB": {}},
		"ook": {"dirigeert": "dirigeertA", "slot": "slotA", "buigt": "buigtA", "tikt": "tiktA", "kwispelA": "tiktA", "kwispelB": "tiktB"},
	}

func houding(naam: String) -> Dictionary: return super(naam).merged(STIL).merged(DOE.get(naam, {}), true).merged({"naam": naam}, true)

## Van voren en van achteren wordt hij apart gebouwd; wat er al is blijft even bewaard, met waar zijn gezicht zit.
func plaat(naam: String, rot: int) -> Art.Plaat:
	achter = rot in [1, 2]
	var sleutel := naam + str(achter)
	_kas = ["", {}]
	if _kasten.has(sleutel):
		_kas = _kasten[sleutel][0]
		_punt = _kasten[sleutel][1]
		p = _kasten[sleutel][2]
		s = p
	var uit := super(naam, rot)
	if _kasten.size() > 4: _kasten.clear()
	_kasten[sleutel] = [_kas, _punt, p]
	return uit

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	var zit: bool = s["stand"] == "zit"
	var ROND := Transform3D(Basis(Vector3.UP, -0.18 if not achter else 0.0), Vector3.ZERO)        # een beetje naar je toe
	var lijf := ROND * _stelsel(Vector3(0.2, (7.6 if zit else 11.2 - s["laag"]) + s["op"], 0), s["helt"], 0.0, s["rol"])
	_waaier(lijf)
	_poten(ROND, lijf, zit)
	_romp(lijf)
	var kop: Vector3 = lijf * Vector3(3.0, 8.2, 0) + ROND * Vector3(0.9 + s["kop"][0], 6.6 + s["kop"][1], 0)
	_hals(lijf, kop)
	_kop(_stelsel(kop, float(s["knik"]) + float(s["helt"]) * 0.3, (0.52 + s["kijk"]) if not achter else -0.20, float(s["scheef"]) + float(s["rol"]) * 0.4))
	for i in 2: _arm(lijf, ARM[s["arm"][i]], 1.0 if i == 0 else -1.0)
	_T = lijf
	_wijs("rug", Vector3(-3.0, 7.0, 0))

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.4, 0.0, 0), Vector3(6.6 + b, 6.8, 6.5 + b), JAS, "lijf")
	_bol(Vector3(1.8, 2.8, 0), Vector3(5.3 + b, 5.4, 5.9 + b), JAS, "lijf", 3.0)
	_bol(Vector3(-2.0, 5.2, 0), Vector3(4.0, 3.6, 5.0), JAS, "lijf", 2.0)
	for kant: float in [-1.0, 1.0]:                                                              # de revers van zijn rokjas
		_kleur(Vector3(6.4, 2.4, kant * 2.9), Vector3(4.0, 7.2, 1.5), JAS_D, "lijf", Vector3(-kant * 0.16, 0, 0))
	_kleur(Vector3(7.0, 2.2, 0), Vector3(4.6, 7.6, 2.5), HEMD, "lijf")
	_wijs("knoop0", Vector3(7.5 + b * 0.6, 1.6, 0))
	_wijs("knoop1", Vector3(6.9 + b * 0.6, -1.8, 0))
	_wijs("strik", Vector3(7.0, 6.4, 0))
	# de panden van zijn jas, onder zijn staart
	for kant: float in [-1.0, 1.0]: _staf(Vector3(-4.6, -2.4, kant * 2.6), Vector3(-7.4, -7.6, kant * 3.0), 2.5, 1.0, JAS, "pand%d" % kant)

func _poten(rond: Transform3D, t: Transform3D, zit: bool) -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(0.6 + q[0], 0.6 + q[1] + s["op"] * 0.75, kant * 2.9)
		if zit: m = Vector3(5.6, 0.7, kant * 3.2)
		_T = t
		_bol(Vector3(0.2, -5.0, kant * 2.8), Vector3(2.9, 2.8, 2.6), VEER, "broek%d" % kant)
		_T = rond
		if not zit: _staf(rond.affine_inverse() * (t * Vector3(0.2, -6.4, kant * 2.8)), m, 0.95, 0.85, C["e"].darkened(0.08), g)
		_T = rond * _stelsel(m, 0.0, -0.12 * kant)
		for i in [-1, 0, 1]: _staf(Vector3(0.0, 0.05, i * 0.5), Vector3(3.5 - absf(i) * 0.6, -0.1, i * 2.1), 0.85, 0.62, C["e"].darkened(0.08), g, 0.3)
		_staf(Vector3(0.0, 0.05, 0), Vector3(-1.9, -0.1, 0), 0.75, 0.55, C["e"].darkened(0.08), g, 0.3)

## De waaier: elf veren in een halve cirkel achter zijn rug, naar ons toe gedraaid. Ringen van bruin en rood, met lichte punten.
const VEREN := 11
func _waaier(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var wijd: float = s["wijd"]
	var st: float = s["straal"]
	var f := 0.50 if not achter else -0.56
	var opzij := Vector3(-sin(f), 0, cos(f))
	var recht := Vector3(cos(f), 0, sin(f))                                                       # van hem af, naar de kijker
	var til: float = s["til"]
	if achter: til *= 0.45
	var omhoog := (Vector3.UP * cos(til) - recht * sin(til)).normalized()
	opzij = (opzij + Vector3.UP * sin(float(s["rol"])) * 1.4).normalized()
	var plat := opzij.cross(omhoog).normalized()
	var c := t * Vector3(-4.8, 1.4, 0)
	for i in VEREN:
		var u := (i - (VEREN - 1) * 0.5) / ((VEREN - 1) * 0.5)
		var a := u * 1.86 * wijd
		var lang := 15.0 * st * (1.0 + 0.17 * maxf(cos(a), 0.0))
		var langs := omhoog * cos(a) + opzij * sin(a)
		var dwars := opzij * cos(a) - omhoog * sin(a)
		var diep := plat * ((0.55 if i % 2 == 0 else -0.55) + (u * 1.6 if wijd < 0.6 else 0.0))
		var g := "veer%d" % i
		var m := c + langs * (lang * 0.5 + 1.0) + diep
		_blad(m + langs * lang * 0.18, langs, dwars, Vector3(lang * 0.36, 2.75 * st, 0.9), PUNT, g)
		_blad(m - langs * lang * 0.10, langs, dwars, Vector3(lang * 0.44, 2.0 * st, 0.9), PUNT, g, 0.8)
		for q: Array in [[lang - 1.5, VEER_R], [lang - 3.2, VEER], [lang - 6.2, VEER_D], [lang - 7.5, VEER]]: _kleur(c + diep, Vector3.ONE * (q[0] + 0.4), q[1], g)
	_bol(c + Vector3(-0.6, -1.0, 0), Vector3(3.6, 5.6, 6.0), VEER, "stuit")
	_bol(c + Vector3(-2.2, -0.6, 0), Vector3(3.0, 3.6, 3.8), VEER_D, "stuit", 1.0)

## Een open vleugel als arm: een mouw, een witte manchet en drie veren als vingers. In de verre houdt hij zijn stokje.
func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(0.6, 5.2, 5.2) * sp, e, 2.8, 2.5, JAS, g)
	_staf(e, h - r * 0.6, 2.5, 2.3, JAS, g, 0.8)
	_bol(h, Vector3.ONE * 2.35, HEMD, g + "m")
	var v := h + r * 1.6
	var neer := (Vector3(0.2, -1, 0) - r * r.dot(Vector3(0.2, -1, 0))).normalized()
	if absf(r.y) > 0.75: neer = (Vector3(-0.3, 0, kant) - r * r.dot(Vector3(-0.3, 0, kant))).normalized()
	for i in 3:
		var w: Vector3 = (r + neer * float([-0.34, 0.16, 0.66][i])).normalized()
		_blad(v + w * 1.5, w, w.cross(r.cross(neer)), Vector3([2.9, 3.2, 2.8][i], 1.25, 0.95), HAND, g + "v%d" % i, 0.2)
	if kant > 0.0 or p["lig"]: return
	var w := ((a[2] as Vector3) * sp).normalized()
	_staf(v - w * 1.6, v + w * 0.9, 1.0, 0.75, KURK, "stok")
	_staf(v + w * 0.9, v + w * 11.0, 0.50, 0.36, STOK, "stok")
	_ruim.append(t * (v + w * 12.0))

# ------------------------------------------------------------------------------ hals en kop

## Een blauwe hals met rode bobbels onderaan, als een das.
func _hals(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var voet := t * Vector3(2.4, 6.8, 0)
	_staf(voet, kop + Vector3(0, 0.6, 0), 3.5, 3.0, C["b"], "hals")
	_T = t
	for i in 7:
		var h := TAU * i / 7.0 + 0.3
		_bol(Vector3(2.8 + cos(h) * 3.2, 7.6 + cos(h) * -0.5, sin(h) * 3.6), Vector3.ONE * 1.75, LEL if i % 2 == 0 else LEL.lerp(Color("#F09A8A"), 0.35), "das", 0.2)

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 3.0, 0), Vector3(4.9, 4.9, 4.9), C["b"], "kop")
	_bol(Vector3(1.0, 1.6, 0), Vector3(4.4, 3.5, 4.5), C["b"], "kop", 1.5)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(2.8, 1.0, kant * 3.8), Vector3(2.2, 1.9, 2.0), Color("#E9B4B6"), "kop")       # roze wangen
	_haren()
	_T = t
	var open_: float = maxf(s["bek"], {1: 0.8, 3: 2.0}.get(int(p["mond"]), 0.0))
	_T = t * _stelsel(Vector3(3.9, 2.4 + open_ * 0.14, 0), 0.04 - open_ * 0.11)
	_staf(Vector3(-0.4, 0.2, 0), Vector3(3.6, -0.9, 0), 2.0, 0.75, C["e"], "snavel", 0.4)
	_wijs("gaatjes", Vector3(1.9, 1.2, 0))
	_wijs("bek", Vector3(3.0, -1.2, 0))
	_T = t * _stelsel(Vector3(3.5, 1.1 - open_ * 0.30, 0), 0.08 + open_ * 0.20)
	_staf(Vector3(-0.2, -0.1, 0), Vector3(2.7, -0.3, 0), 1.5, 0.70, (C["e"] as Color).darkened(0.16), "onder", 0.4)
	_T = t
	if open_ > 0.5: _bol(Vector3(4.1, 1.7 - open_ * 0.10, 0), Vector3(1.6 + open_ * 0.15, 0.5 + open_ * 0.48, 1.8), Color("#7A3340"), "keel")
	# zijn lel: een rode sliert die van boven zijn snavel naar opzij valt, en een lap onder zijn kin
	var neer := t.basis.inverse() * Vector3(0, -1, 0)
	var zw: float = s["lel"]
	var van_ := Vector3(4.6, 4.3, 0.0)
	var bocht := van_ + Vector3(0.5, 0.0, 2.3 + zw * 0.4)
	_staf(van_, bocht, 1.0, 0.95, LEL, "lel", 0.3)
	_staf(bocht, bocht + neer * 3.6 + Vector3(0, 0, 0.5 + zw * 1.6), 0.95, 1.2, LEL, "lel", 0.4)
	_bol(Vector3(3.0, -2.4 - open_ * 0.4, 0) + neer * 0.6, Vector3(1.6, 2.9, 1.9), LEL, "kin")
	_wijs("oog_ver", Vector3(3.6, 4.0, -2.9))
	_wijs("oog", Vector3(3.1, 4.0, 3.5))

## Kaal van boven, en opzij wild: de haren van iemand die dirigeert.
func _haren() -> void:
	var wild: float = 1.25 if str(p["naam"]) in ["schrikA", "dirigeertA", "juichA"] else 1.0
	for kant: float in [-1.0, 1.0]:
		for q: Array in [[Vector3(-1.6, 4.4, 3.9), Vector3(-2.2, 2.6, 2.4)], [Vector3(-2.2, 2.6, 4.2), Vector3(-2.4, 0.7, 3.2)], [Vector3(-2.2, 0.9, 3.9), Vector3(-2.2, -1.4, 2.4)], [Vector3(-3.6, 3.2, 2.4), Vector3(-3.0, 1.4, 1.4)]]:
			var a: Vector3 = q[0] * Vector3(1, 1, kant)
			var r: Vector3 = q[1] * Vector3(1, 1, kant) * wild
			_staf(a, a + r * 0.55, 1.5, 1.25, HAAR, "haar%d" % kant)
			_staf(a + r * 0.55, a + r * 1.05, 1.25, 0.4, HAAR, "haar%d" % kant, 0.3)

# ------------------------------------------------------------------------------ gezicht, strik en knopen, in pixels

const OGEN := {                       ## [dichtbij, ver]: hij kijkt altijd een beetje van boven op je neer
	0: [[".DDDD.", "XXXXXX", "XXXooX", "XXXooX", "XXXXXX", ".XXXX."], [".DDD.", "XXXXX", "XXooX", "XXooX", "XXXXX", ".XXX."]],
	-1: [["......", ".DDDD.", "DDDDDD", "XXXooX", "XXXXXX", ".XXXX."], [".....", ".DDD.", "DDDDD", "XXooX", "XXXXX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["..DDDD", "DDDDDD", "DDDXXX", "DXXooX", "XXXXXX", ".XXXX."], ["DDD..", "DDDDD", "XXDDD", "XooXD", "XXXXX", ".XXX."]],      # verdrietig: de buitenkant hangt
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Ogen.OOG, "o": Color.WHITE, "w": Color.WHITE, "D": (C["b"] as Color).darkened(0.20), "n": (C["e"] as Color).darkened(0.40), "y": STRIK, "Y": STRIK.darkened(0.16), "k": STRIK.darkened(0.36), "j": JAS_D, "h": HAAR, "H": Color("#D8D2DC")}
	var oog := int(p["oog"])
	for q: Array in [["oog_ver", 1], ["oog", 0]]:
		if oog == 2: _erop(img, z, q[0], OGEN[2][q[1]], K, o, spiegel)                             # een verdrietig oog is niet symmetrisch: dat gaat wel mee in spiegelbeeld
		else: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	var hoog: int = {4: -6, 3: -3, 1: -4, 2: -5}.get(oog, -5)                                    # borstelige wenkbrauwen
	_erop(img, z, "oog", ["hhh..", "HhhhH"] if oog != 2 else ["...hh", "hhhhh", "hh..."], K, o, spiegel, Vector2i(0, hoog))
	_erop(img, z, "oog_ver", [".hhh", "hhhH"] if oog != 2 else ["hh..", "hhhh", "..hh"], K, o, spiegel, Vector2i(0, hoog))
	_erop(img, z, "gaatjes", ["n.n"], K, o, spiegel)
	_erop(img, z, "strik", ["yy...yy", "yyykyyy", "yYykyYy", "yyykyyy", "YY...YY"], K, o, spiegel)
	for i in 2: _erop(img, z, "knoop%d" % i, ["jj", "jj"], K, o, spiegel)
