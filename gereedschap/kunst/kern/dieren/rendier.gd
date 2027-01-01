# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_kou.gd"
## RENDIER, voor alle spellen: zij verkoopt ijs in de winter, en snapt niet dat er niemand komt. Ze staat rechtop, stevig en grijsbruin met een lichte bontkraag, in een gestreept schort, met een hoorntje in haar ene hoef en een ijsschep in de andere.
## Op haar kop een ijsmuts die eruitziet als een bol aardbeienijs, met een gebreide wafelrand en twee gaten voor haar gewei. Geen kerst: geen rood met wit, geen bellen, en haar neus is donkerbruin.
## Anders dan hert.gd: dat staat op vier dunne poten en is verlegen; zij is breed, staat op twee, en is trots op haar ijs.
##   scheptA en scheptB   haar grapje: ze schept diep (A), en zet er nog een bol bovenop (B): de toren wiebelt
##   geeftA en geeftB     ze houdt je een ijsje voor (dan zit het hoorntje in haar andere hoef, en de schep aan jouw kant)
## Hoeveel bollen er op haar hoorntje zitten staat per houding in DOE (`bollen`): van schrik vliegt er een af, en na een hap is er een weg.
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const HOEF := Color("#4A3B3E")
const LICHT := Color("#D9C3B1")
const GEWEI := Color("#CDB08A")
const GEWEI_D := Color("#A88A68")
const KRAAG := Color("#F4EADB")
const ROZE := Color("#F49CB2")
const ROZE_D := Color("#DB7C97")
const WAFEL := Color("#E5B36C")
const WAFEL_D := Color("#C48D4B")
const SCHORT := Color("#FFF8EC")
const STREEP := Color("#8FD3CA")
const STREEP_D := Color("#5FB0A9")
const METAAL := Color("#B9C6D4")
const METAAL_D := Color("#8796AA")
const IJS := [Color("#F8AFC0"), Color("#B9E2B4"), Color("#FFF0BF"), Color("#B58BD0")]      ## aardbei, pistache, vanille, bosbes

const SCHOUDER := Vector3(0.6, 20.6, 5.6)
## [elleboog, hand] voor de arm aan jouw kant; aan de andere kant gespiegeld.
const ARM := {
	"hoorn": [Vector3(2.6, 14.6, 9.0), Vector3(7.0, 16.6, 8.4)], "hoorn_laag": [Vector3(2.0, 13.8, 9.2), Vector3(6.4, 13.0, 9.4)], "hoorn_hoog": [Vector3(3.0, 17.4, 9.6), Vector3(7.4, 21.6, 9.6)],
	"schep": [Vector3(2.0, 14.0, 9.4), Vector3(6.6, 13.2, 10.6)], "schep_op": [Vector3(3.2, 17.0, 10.0), Vector3(7.6, 21.4, 11.2)], "schep_laag": [Vector3(3.2, 13.4, 9.4), Vector3(8.0, 9.0, 9.8)],
	"wijst": [Vector3(4.0, 18.6, 8.6), Vector3(9.4, 20.0, 10.6)], "zwaaitA": [Vector3(1.6, 21.4, 11.0), Vector3(3.0, 27.8, 12.4)], "zwaaitB": [Vector3(1.6, 20.4, 11.4), Vector3(4.0, 25.2, 15.2)],
	"juichtA": [Vector3(0.6, 23.2, 10.0), Vector3(1.2, 30.2, 11.6)], "juichtB": [Vector3(0.6, 21.8, 10.8), Vector3(1.8, 27.8, 13.8)], "schrikt": [Vector3(3.0, 17.4, 10.0), Vector3(6.0, 22.6, 11.6)],
	"slap": [Vector3(1.0, 14.0, 8.4), Vector3(3.4, 8.8, 8.0)], "voor": [Vector3(3.0, 14.8, 9.0), Vector3(7.4, 14.4, 9.2)], "achter": [Vector3(-1.6, 14.8, 9.2), Vector3(0.0, 10.4, 10.6)],
	"mond": [Vector3(4.6, 16.6, 8.6), Vector3(9.6, 21.0, 5.0)], "schoot": [Vector3(2.6, 11.4, 9.0), Vector3(7.0, 8.6, 7.4)], "boven": [Vector3(4.0, 20.0, 9.0), Vector3(8.4, 27.6, 4.4)],
	"geeft": [Vector3(4.6, 17.0, 9.0), Vector3(11.0, 17.6, 11.4)], "geeftB": [Vector3(5.2, 17.8, 9.2), Vector3(12.4, 19.4, 12.0)], "schep_rust": [Vector3(0.6, 13.6, 9.8), Vector3(4.2, 9.6, 11.0)],
}
## kop [vooruit, omhoog], knik, kijk, scheef; arm [hoorntje (jouw kant), schep (de andere)]; bollen: wat er op het hoorntje zit; hang: hoe scheef de toren staat; schep: "" leeg, of een bol erin; weg: een bol die vliegt
const STIL := {"stand": "staat", "op": 0.0, "helt": 0.0, "hoek": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "arm": ["hoorn", "schep"], "pas": 0, "bollen": 2, "hang": 0.0, "bol_in": -1, "schepdraai": 0.0, "weg": [], "wip": 0.0, "bol": 0.0, "oren": [0.10, 0.0]}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.36, "scheef": 0.08, "kop": [0.1, 0.6], "oren": [0.35, 0.3]},
	"praatA": {"arm": ["hoorn", "schep_op"], "kop": [0.3, 0.6], "knik": -0.08, "oren": [0.25, 0.1]}, "praatB": {"arm": ["hoorn", "schep"], "knik": 0.06, "hang": 0.06},
	"wijs": {"arm": ["hoorn", "wijst"], "helt": 0.05, "schepdraai": 1.2, "oren": [0.3, 0.3]}, "wuifA": {"arm": ["hoorn", "zwaaitA"], "scheef": 0.07}, "wuifB": {"arm": ["hoorn", "zwaaitB"], "scheef": 0.02, "schepdraai": -0.35, "hang": 0.05},
	"blijA": {"scheef": 0.10, "hoek": 0.04, "arm": ["hoorn_hoog", "schep"], "hang": 0.10, "oren": [0.4, 0.1]}, "blijB": {"scheef": -0.08, "hoek": -0.04, "op": 0.8, "arm": ["hoorn_hoog", "schep_op"], "hang": -0.10, "oren": [0.15, 0.1]},
	"juichA": {"op": 3.4, "arm": ["juichtA", "juichtA"], "knik": -0.10, "wip": 1.0, "hang": 0.10, "oren": [0.5, 0.0]}, "juichB": {"arm": ["juichtB", "juichtB"], "knik": -0.06, "hang": -0.14, "schepdraai": -0.3, "oren": [0.2, 0.0]},
	"schrikA": {"op": 2.4, "helt": -0.09, "arm": ["schrikt", "schrikt"], "kop": [-0.6, 1.0], "wip": 1.6, "bollen": 1, "weg": [1, -2.0, 9.5], "oren": [0.7, 0.3]}, "schrikB": {"helt": -0.07, "arm": ["schrikt", "schrikt"], "kop": [-0.4, 0.4], "wip": 0.5, "bollen": 1, "weg": [1, -4.0, 5.0], "oren": [0.6, 0.3]},
	"sip": {"arm": ["hoorn_laag", "slap"], "helt": 0.12, "knik": 0.22, "kop": [0.7, -1.6], "bollen": 1, "hang": 0.35, "schepdraai": 3.0, "oren": [-0.6, -0.1]},
	"zit": {"stand": "zit", "arm": ["hoorn", "schoot"]},
	"slaaptA": {"stand": "zit", "arm": ["schoot", "schoot"], "helt": 0.05, "knik": 0.34, "kop": [0.7, -1.6], "scheef": 0.10, "hang": 0.1, "oren": [-0.3, -0.1]}, "slaaptB": {"stand": "zit", "arm": ["schoot", "schoot"], "helt": 0.04, "knik": 0.30, "kop": [0.6, -1.1], "scheef": 0.10, "bol": 0.5, "hang": 0.1, "oren": [-0.25, -0.1]},
	"hap1": {"arm": ["mond", "schep"], "knik": 0.10, "kop": [0.2, 0.2]}, "hap2": {"arm": ["mond", "schep"], "knik": 0.20, "kop": [0.6, -0.6], "bollen": 1},
	"loopA": {"pas": 1, "arm": ["voor", "achter"], "hoek": 0.05, "helt": 0.05, "hang": 0.12}, "loopM": {"pas": 3, "arm": ["hoorn", "schep"], "op": 0.6}, "loopB": {"pas": 2, "arm": ["hoorn", "schep"], "hoek": -0.05, "helt": 0.05, "hang": -0.12},
	"geeftA": {"arm": ["schep_rust", "geeft"], "wissel": true, "helt": 0.06, "kop": [0.3, 0.2], "scheef": 0.06, "schepdraai": -0.5, "bollen": 3, "hang": 0.05, "oren": [0.30, 0.2]}, "geeftB": {"arm": ["schep_rust", "geeftB"], "wissel": true, "helt": 0.11, "kop": [0.6, 0.0], "knik": 0.06, "scheef": 0.12, "schepdraai": -0.5, "bollen": 3, "hang": -0.06, "oren": [0.45, 0.1]},
	"scheptA": {"arm": ["hoorn", "schep_laag"], "helt": 0.14, "knik": 0.16, "kop": [0.5, -0.8], "bol_in": 2, "schepdraai": 2.5, "bollen": 2, "hang": -0.05, "oren": [0.1, 0.3]}, "scheptB": {"arm": ["hoorn", "boven"], "helt": -0.03, "knik": -0.06, "kop": [0.0, 0.5], "bollen": 4, "hang": -0.12, "schepdraai": 0.9, "oren": [0.45, 0.1]},
}

func _init() -> void: groot = 0.97
func stil() -> Dictionary: return STIL
func doe() -> Dictionary: return DOE
func merken() -> Array: return ["hoorntje", "schep"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A78C7C"), "d": Color("#7A645D"), "e": Color("#E8B9A8"), "l": Color("#F1E6D8"), "t": HOEF},
		"loop": [1.1, 0.42, 1.8], "staat": "twee", "plek": "marktplein",
		"eigen": {"scheptA": {"oog": -1, "mond": 0}, "scheptB": {"oog": 1, "mond": 1}, "geeftA": {"mond": 1}, "geeftB": {"oog": 1, "mond": 3}},
		"ook": {"schept": "scheptA", "geeft": "geeftA"},
	}

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	_los = []
	var zit: bool = s["stand"] == "zit"
	var laag := -5.6 if zit else 0.0
	var op: float = s["op"]
	var ROND := Transform3D(Basis(Vector3.UP, -0.14 if not achter else 0.0), Vector3(-1.2 if not zit else -3.0, 0, 0))
	_benen(ROND, op, zit)
	var LIJF := ROND * Transform3D(Basis(Vector3.BACK, -float(s["helt"])) * Basis(Vector3.RIGHT, s["hoek"]), Vector3(0, 9.0 + laag + op, 0)) * Transform3D(Basis.IDENTITY, Vector3(0, -9.0, 0))
	_T = LIJF
	var b: float = s["bol"]
	_bol(Vector3(0, 11.6, 0), Vector3(7.0 + b * 0.4, 6.8 + b, 7.6 + b * 0.4), C["b"], "lijf")
	_bol(Vector3(0.4, 18.2 + b * 0.4, 0), Vector3(5.8, 6.4, 6.6), C["b"], "lijf", 4.0)
	_bol(Vector3(-7.2, 11.4, 0), Vector3(1.9, 2.6, 2.0), C["l"], "staart", 0.0, Vector3(0, 0, 0.5))
	_schort()
	_wijs("rug", Vector3(-5.0, 18, 0))
	var w: Array = s["kop"]
	var kop := Vector3(1.8 + w[0], 27.4 + w[1], 0)
	_staf(Vector3(0.6, 20.0, 0), kop + Vector3(-0.8, 0.0, 0), 4.9, 3.8, C["b"], "lijf", 2.0)
	_kraag(kop)
	_kop(_stelsel(LIJF * kop, float(s["knik"]) + float(s["helt"]) * 0.4, (0.44 + s["kijk"]) if not achter else -0.32, float(s["scheef"]) + float(s["hoek"]) * 0.4))
	var armen: Array = s["arm"]
	for i in 2: _arm(LIJF, ARM[armen[i]], (1.0 if i == 0 else -1.0) * (-1.0 if achter else 1.0), (i == 1) != s.has("wissel"), armen[i])
	for r: Vector3 in [Vector3(8, 46, -8), Vector3(-8, 46, 8), Vector3(12, 0, 12)]: _ruim.append(r)

## Een ijsschort: wit met mintgroene strepen, een band om haar middel, en een strik op haar rug.
func _schort() -> void:
	if achter:
		_kleur(Vector3(0, 13.4, 0), Vector3(30, 0.75, 30), STREEP_D, "lijf")
		for k: float in [-1.0, 1.0]:
			_blad(Vector3(-6.6, 13.8, 2.6 + k * 2.1), Vector3(k * 0.5, 0.35, k), Vector3(0, 1, 0), Vector3(2.3, 1.4, 0.7), STREEP, "strik%d" % k)
			_blad(Vector3(-6.9, 11.2, 2.8 + k * 0.9), Vector3(k * 0.2, -1, k * 0.35), Vector3(0, 0, 1), Vector3(2.4, 0.8, 0.5), STREEP, "slip%d" % k)
		return
	_kleur(Vector3(8.0, 11.6, 0), Vector3(8.4, 9.4, 6.6), SCHORT, "lijf")
	for i in [-1, 0, 1]: _kleur(Vector3(8.0, 11.6, i * 3.7), Vector3(8.4, 9.2 - absf(i) * 2.0, 0.95), STREEP, "lijf")
	_kleur(Vector3(0, 13.4, 0), Vector3(30, 0.75, 30), STREEP_D, "lijf")

func _kraag(kop: Vector3) -> void:
	for i in 9:
		var a := TAU * i / 9.0
		_bol(Vector3(1.0 + cos(a) * 4.2, 21.6 + sin(i * 2.4) * 0.5 - cos(a) * 0.9, sin(a) * 4.6), Vector3(2.4, 2.9, 2.4), KRAAG, "kraag", 0.5)
	_staf(Vector3(3.6, 20.6, 0), Vector3(5.8, 17.4, 0), 2.6, 1.0, KRAAG, "kraag", 0.8)

func _benen(t: Transform3D, op: float, zit: bool) -> void:
	var pas: int = s["pas"]
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_T = t
		if zit:
			_staf(Vector3(2.0, 4.0, kant * 4.4), Vector3(8.0, 3.0, kant * 6.4), 3.3, 2.5, C["b"], g)
			_staf(Vector3(8.0, 3.0, kant * 6.4), Vector3(11.4, 2.5, kant * 7.2), 2.3, 2.1, C["l"], g, 0.4)
			_hoef(Vector3(12.8, 2.6, kant * 7.6), Vector3(1, 0.1, 0), g)
			continue
		var x := 0.0
		var y := op * 0.8
		if pas in [1, 2]:
			var voor := (pas == 1) == (kant < 0.0)
			x = 3.2 if voor else -2.8
			if voor: y += 1.2
		elif pas == 3 and kant > 0.0: y += 1.6
		_staf(Vector3(0.0 + x * 0.3, 8.0 + op, kant * 3.5), Vector3(0.2 + x * 0.7, 4.8 + y, kant * 3.8), 3.6, 2.5, C["b"], g)
		_staf(Vector3(0.2 + x * 0.7, 4.8 + y, kant * 3.8), Vector3(0.2 + x, 2.8 + y, kant * 3.9), 2.4, 2.1, C["l"], g, 0.4)
		_hoef(Vector3(0.9 + x, 1.3 + y, kant * 4.0), Vector3(0.25, -1, 0), g)

## Brede hoeven, om niet in de sneeuw weg te zakken.
func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	r = r.normalized()
	for k: float in [-0.9, 0.9]: _bol(m + Vector3(0.3, 0, k), Vector3(2.8, 1.5, 1.7) if absf(r.y) > 0.5 else Vector3(1.6, 2.4, 1.7), HOEF, g + "h", 0.3)

func _arm(t: Transform3D, a: Array, kant: float, schep: bool, _naam: String) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var g := "arm%d" % kant
	var r := (h - e).normalized()
	_staf(SCHOUDER * sp, e, 2.5, 2.1, C["b"], g)
	_staf(e, h, 2.1, 1.8, C["b"], g, 0.8)
	_staf(h - r * 1.6, h, 2.0, 1.9, C["l"], g, 0.3)
	_bol(h + r * 1.0, Vector3.ONE * 1.95, HOEF, g + "h", 0.2)
	var m := t * (h + r * 1.4)
	if schep: _schep(m, float(s["schepdraai"]))
	else: _hoorntje(m)

# ------------------------------------------------------------------------------ ijs

func _bolletje(m: Vector3, i: int, g: String, maat := 1.0) -> void:
	_bol(m, Vector3(2.55, 2.35, 2.55) * maat, IJS[i], g, 0.0)
	for j in 5:
		var a := TAU * j / 5.0 + i
		_bol(m + Vector3(cos(a) * 1.9, -1.5, sin(a) * 1.9) * maat, Vector3.ONE * 0.95 * maat, IJS[i], g, 0.5)      # het rafelige randje

## Een hoorntje met bollen die elk wat schever staan dan de vorige.
func _hoorntje(m: Vector3) -> void:
	var z := 1.0 if not achter else -1.0
	_T = Transform3D(Basis(Vector3(1, 0, -1).normalized() if not achter else Vector3(1, 0, 1).normalized(), 0.0), m + Vector3(0.9 * z, 0.8, 0.6))
	_staf(Vector3(0, -3.4, 0), Vector3(0, 1.4, 0), 0.45, 2.1, WAFEL, "wafel")
	for i in 3: _kleur(Vector3(0, -2.0 + i * 1.5, 0), Vector3(9, 0.28, 9), WAFEL_D, "wafel", Vector3(0.5, 0, 0.4))
	for i in 3: _kleur(Vector3(0, -2.0 + i * 1.5, 0), Vector3(9, 0.28, 9), WAFEL_D, "wafel", Vector3(-0.5, 0, -0.4))
	var q := Vector3(0, 3.0, 0)
	var opzij := Vector3(1, 0, -1).normalized() if not achter else Vector3(1, 0, 1).normalized()
	for i in int(s["bollen"]):
		_bolletje(q, [0, 1, 2, 3][i], "ijs%d" % i, 1.0 - i * 0.05)
		q += Vector3(0, 3.5 - i * 0.2, 0) + opzij * float(s["hang"]) * 5.0 * (i + 1.0) * (0.6 if i % 2 == 0 else -0.25 if float(s["bollen"]) > 3.0 else 0.6)
	if not (s["weg"] as Array).is_empty(): _bolletje(Vector3(0, 3.0 + s["weg"][2], 0) + opzij * float(s["weg"][1]), s["weg"][0], "ijsweg")
	_T = Transform3D.IDENTITY
	_punt["hoorntje"] = m + Vector3(0.9, 4.0, 0.6)

## Een ijsschep: een steel, en een halve bol die naar boven open is.
func _schep(m: Vector3, draai: float) -> void:
	_T = _scherm(m, -draai)
	_staf(Vector3(0, -1.8, 0), Vector3(0, 3.0, 0), 0.75, 0.6, ROZE_D, "steel")
	_staf(Vector3(0, 3.0, 0), Vector3(0, 4.6, 0), 0.5, 0.5, METAAL_D, "steel")
	_bol(Vector3(0, 6.6, 0), Vector3(2.7, 2.5, 2.3), METAAL, "lepel")
	_kleur(Vector3(0, 7.8, 1.6), Vector3(2.0, 1.5, 1.7), METAAL_D, "lepel")
	if int(s["bol_in"]) >= 0: _bolletje(Vector3(0, 8.0, 0.6), s["bol_in"], "ijsschep", 0.95)
	_punt["schep"] = _T * Vector3(0, 7.0, 0)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var open_: float = {1: 0.7, 3: 1.5, 4: 1.3}.get(int(p["mond"]), 0.0)
	_bol(Vector3(0, 2.6, 0), Vector3(4.9, 4.9, 5.0), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.0, 1.2, kant * 2.2), Vector3(3.8, 3.2, 3.2), C["b"], "kop", 1.4)
	if not achter:
		_staf(Vector3(2.6, 1.4, 0), Vector3(7.0, -0.2, 0), 3.7, 3.3, C["b"], "kop", 1.6)                     # een brede, zachte snuit
		_bol(Vector3(7.4, -0.6, 0), Vector3(2.7, 2.7, 3.4), C["l"], "kop", 0.8)
		_bol(Vector3(5.4, -2.3 - open_, 0), Vector3(2.9, 1.9, 2.6), C["l"], "kop", 0.8)
		_kleur(Vector3(6.4, -2.0, 0), Vector3(4.4, 2.4, 4.8), C["l"], "kop")
		for kant: float in [-1.0, 1.0]: _kleur(Vector3(4.0, 3.7, kant * 3.1), Vector3(2.4, 2.9, 2.5), LICHT, "kop")             # lichte kringen om haar ogen
	for kant: float in [-1.0, 1.0]: _oor(kant)
	_gewei(t)
	_muts(t)
	_T = t
	_wijs("neus", Vector3(9.9, 0.4, 0))
	_wijs("bek", Vector3(8.6, -2.2 - open_ * 0.3, 0))
	_wijs("oog_ver", Vector3(4.6, 3.7, -2.9))
	_wijs("oog", Vector3(4.5, 3.7, 3.1))
	_wijs("blos", Vector3(3.6, 0.8, 4.9))
	_wijs("blos_ver", Vector3(4.2, 0.8, -4.7))

func _oor(kant: float) -> void:
	var g := "oor%d" % kant
	var w := Vector3(float(s["oren"][1]) - 0.15, s["oren"][0], kant).normalized()
	var voet := Vector3(-0.8, 3.2, kant * 4.2)
	var dwars := w.cross(_T.basis.inverse() * (Vector3(-1, 1, 1) if achter else Vector3(1, 1, 1)))
	_blad(voet + w * 2.9, w, dwars, Vector3(3.7, 2.0, 0.95), C["b"], g)
	if achter: return
	var b := _vlak(w, dwars)
	var plat := b.z if (_T.basis * b.z).dot(Vector3.ONE) > 0.0 else -b.z
	_vlek.append([(_T * Transform3D(b, voet + w * 3.1 + plat * 0.9)).affine_inverse(), Vector3(2.4, 1.15, 1.4), C["e"], g])

## Een rendiergewei: een grote boog naar achteren en weer naar voren, met platte schoppen aan het eind, en een tak boven haar neus.
const TAKKEN := [
	[[-0.8, 6.4, 2.6, 1.30], [-3.4, 10.4, 5.4, 1.10], [-3.8, 14.2, 8.0, 1.05], [-1.4, 17.2, 9.2, 1.00], [2.0, 19.4, 8.6, 0.50]],
	[[-3.8, 13.2, 7.4, 0.95], [-6.0, 15.4, 8.2, 0.75], [-6.6, 18.0, 8.0, 0.45]],
	[[-2.6, 16.2, 8.8, 1.00], [-4.0, 19.0, 9.4, 0.80], [-3.8, 21.0, 9.6, 0.45]],
	[[-3.5, 11.0, 5.9, 0.95], [-1.8, 12.2, 9.0, 0.75], [-0.6, 14.2, 10.8, 0.45]],
	[[-1.6, 8.6, 3.8, 1.0], [0.4, 11.4, 5.4, 0.85], [1.4, 13.6, 5.4, 0.75], [1.8, 15.2, 4.4, 0.45]],
]
func _gewei(t: Transform3D) -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "gewei%d" % kant
		_T = t
		for tak: Array in TAKKEN:
			for i in tak.size() - 1:
				var a: Array = tak[i]
				var b: Array = tak[i + 1]
				_staf(Vector3(a[0], a[1], a[2] * kant), Vector3(b[0], b[1], b[2] * kant), a[3], b[3], GEWEI, g, 0.6)
		for i in 5:
			var q: Array = TAKKEN[i][-1]
			_kleur(Vector3(q[0], q[1], q[2] * kant), Vector3.ONE * 1.5, KRAAG, g)
		_kleur(Vector3(-0.8, 6.6, 2.6 * kant), Vector3.ONE * 2.6, GEWEI_D, g)

## De ijsmuts: een bol aardbeienijs die over een wafelrand zakt, met hagelslag van wol en een toefje slagroom.
func _muts(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-1.0, 6.6 + float(s["wip"]), 0), -0.17)
	_bol(Vector3(0, 1.7, 0), Vector3(5.2, 3.9, 5.3), ROZE, "muts")
	for i in 11:
		var a := TAU * i / 11.0
		var l := 1.2 if i % 3 == 0 else 0.1 if i % 3 == 1 else 0.6
		_staf(Vector3(cos(a) * 4.6, 1.6, sin(a) * 4.7), Vector3(cos(a) * 4.9, 0.9 - l, sin(a) * 5.0), 1.15, 1.0, ROZE, "muts", 0.5)
	_bus(Vector3(0, -0.9, 0), 1.35, 5.2, 5.2, WAFEL, "wafelrand", 0.6)
	for i in 14:
		var a := TAU * i / 14.0
		_kleur(Vector3(cos(a) * 5.2, -0.9, sin(a) * 5.2), Vector3(0.5, 1.8, 0.5), WAFEL_D, "wafelrand")
	for q: Array in [[2.6, 4.9, 2.2], [3.6, 3.4, -1.6], [0.4, 5.9, -2.2], [-2.0, 5.2, 2.4], [1.6, 3.6, 4.6], [-3.6, 3.8, -2.0], [-1.6, 3.4, 4.9]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * 0.75, [STREEP, KRAAG, IJS[3]][int(absf(q[0] * 3.0)) % 3], "muts")
	_bol(Vector3(0, 6.0, 0), Vector3(2.0, 1.5, 2.0), SCHORT, "toef")
	_bol(Vector3(0.1, 7.4, 0), Vector3(1.2, 1.2, 1.2), SCHORT, "toef", 0.5)
	_T = t

# ------------------------------------------------------------------------------ ogen, neus en mond, in pixels

const OGEN := {                       ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", "hhhhh", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["hhhh", "hhhh", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [["hhhhh", "hhhhh", "XXXoX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", "hhhh", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}
const MOND_RIJ := {0: ["l.....l", ".ll.ll."], 1: ["l.....l", ".mmmmm.", ".mtttm.", "..ttt.."], 2: [".lll.", "l...l"], 3: [".mmmm.", "mmmmmm", "mttttm", ".tttt."], 4: [".mm.", "mmmm", "mmmm", ".mm."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#2E2324"), "o": Color.WHITE, "w": Color.WHITE, "h": C["b"], "N": Color("#4A3836"), "n": Color("#8C7570"), "l": Color("#8D7469"), "m": MOND, "t": TONG, "p": Color("#E8A594"), "b": Color("#55433F"), "W": Color("#F1E6D8")}
	var oog := int(p["oog"])
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if oog in [0, -1]:                                                     # een lichte wimper
		_erop(img, z, "oog", ["X.", ".X"], K, o, spiegel, Vector2i(-3, -2 if oog == 0 else 0))
		_erop(img, z, "oog_ver", ["X"], K, o, spiegel, Vector2i(2, -2 if oog == 0 else 0))
	if oog == 2:
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, 1 if mond in [1, 3, 4] else 0))
	_rij(img, z, "neus", [".NnnNN.", "NNNNNNN", "NNNNNNN", ".NN.NN."], K, o, spiegel)
