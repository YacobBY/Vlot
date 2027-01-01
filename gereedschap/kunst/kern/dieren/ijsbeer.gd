# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_kou.gd"
## IJSBEER, voor alle spellen: hij heeft het altijd te warm, ook als het vriest. Wit, met een lange hals en een lange snuit, kleine oren, een zwembroek, een strohoed met een parasolletje uit een drankje, en een waaier.
## Hij is duidelijk iemand anders dan de bruine beer (beer.gd): langer, smaller van kop, en nooit moe maar altijd aan het puffen. Er loopt een druppel langs zijn kop.
##   waaitA en waaitB   zijn grapje: hij waait zichzelf koel, met zijn ogen dicht, en zijn hoed wipt op van de wind
##   puftA en puftB     pffff: hij veegt zijn voorhoofd af (A), en zakt in elkaar met zijn tong uit zijn bek (B)
## Zijn waaier gaat met alles mee: dicht als hij wijst (dan is het een stokje) of sip is, en over zijn buik als hij slaapt.
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const BROEK := Color("#55B4B8")
const BROEK_D := Color("#3B8C95")
const STIP := Color("#F4FBF6")
const STRO := Color("#F0D08A")
const STRO_D := Color("#D5A95F")
const KORAAL := Color("#EC7F6C")
const KORAAL_D := Color("#C65B53")
const ROOM := Color("#FFF3DA")
const HOUT := Color("#9A6B4C")
const DRUP := {"b": Color("#6DB6DC"), "l": Color("#C6EAF7"), "w": Color("#FFFFFF")}

## [elleboog, hand], voor de arm aan jouw kant; aan de andere kant gespiegeld. Vast aan zijn schouder.
const SCHOUDER := Vector3(0.8, 21.6, 6.6)
const ARM := {
	"hangt": [Vector3(0.6, 16.0, 11.0), Vector3(3.4, 10.8, 10.8)],
	"heup": [Vector3(-0.2, 15.6, 12.4), Vector3(3.8, 11.6, 10.0)],
	"waaier": [Vector3(3.6, 15.0, 10.8), Vector3(8.0, 19.0, 11.4)],
	"waaierA": [Vector3(3.6, 15.6, 10.8), Vector3(8.4, 21.0, 10.6)],
	"waaierB": [Vector3(3.4, 14.8, 11.0), Vector3(8.0, 17.6, 12.4)],
	"hoog": [Vector3(3.0, 18.4, 11.6), Vector3(7.6, 25.0, 11.0)],
	"praat": [Vector3(3.6, 17.0, 10.8), Vector3(8.6, 20.4, 11.6)],
	"wijst": [Vector3(4.2, 20.0, 10.0), Vector3(9.4, 21.4, 11.8)],
	"zwaaitA": [Vector3(1.6, 22.0, 12.0), Vector3(3.2, 29.0, 12.8)],
	"zwaaitB": [Vector3(1.6, 21.0, 12.4), Vector3(4.2, 26.4, 16.0)],
	"juichtA": [Vector3(0.6, 24.4, 11.0), Vector3(1.0, 32.0, 12.0)],
	"juichtB": [Vector3(0.6, 23.0, 11.8), Vector3(1.4, 29.4, 14.4)],
	"schrikt": [Vector3(3.2, 18.6, 10.8), Vector3(6.4, 24.4, 11.8)],
	"slap": [Vector3(1.2, 15.4, 9.8), Vector3(4.0, 9.8, 9.0)],
	"voor": [Vector3(3.0, 15.8, 10.4), Vector3(7.0, 12.0, 9.8)],
	"achter": [Vector3(-2.4, 15.8, 10.6), Vector3(-3.8, 10.6, 10.8)],
	"buik": [Vector3(3.6, 13.6, 10.0), Vector3(8.6, 12.0, 5.0)],
	"zit": [Vector3(2.0, 12.6, 10.8), Vector3(7.0, 7.4, 9.0)],
	"hap": [Vector3(4.6, 16.6, 9.4), Vector3(9.6, 21.0, 4.2)],
	"veegt": [Vector3(5.0, 24.0, 12.0), Vector3(9.4, 32.6, 7.4)],
}
## kop [vooruit, omhoog], knik, kijk, scheef; helt = voorover; hoek = opzij; waaier [hoek, hoe ver open 0..1]; hoed: hoeveel hij opwipt; drup: hoeveel druppels; wind: streepjes
## arm [die aan jouw kant, de andere]: de waaier zit in de andere, want die komt naast zijn lijf uit
const STIL := {"stand": "staat", "op": 0.0, "helt": 0.0, "hoek": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "arm": ["heup", "waaier"], "waaier": [0.10, 1.0], "pas": 0, "hoed": 0.0, "drup": 1, "wind": 0, "bol": 0.0, "tong": 0}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.34, "kop": [0.3, 0.6], "scheef": 0.06},
	"praatA": {"arm": ["heup", "praat"], "kop": [0.3, 0.6], "knik": -0.08, "waaier": [-0.16, 1.0]}, "praatB": {"arm": ["heup", "waaierB"], "knik": 0.05, "waaier": [0.24, 1.0]},
	"wijs": {"arm": ["heup", "wijst"], "helt": 0.05, "waaier": [-1.25, 0.0]}, "wuifA": {"arm": ["heup", "zwaaitA"], "waaier": [0.16, 1.0], "scheef": 0.06}, "wuifB": {"arm": ["heup", "zwaaitB"], "waaier": [-0.46, 1.0], "scheef": 0.02},
	"blijA": {"arm": ["buik", "waaierA"], "scheef": 0.09, "hoek": 0.04, "waaier": [0.26, 1.0]}, "blijB": {"arm": ["buik", "waaierB"], "scheef": -0.09, "hoek": -0.04, "op": 0.7, "waaier": [-0.10, 1.0]},
	"juichA": {"arm": ["juichtA", "juichtA"], "op": 3.0, "knik": -0.12, "waaier": [0.0, 1.0], "hoed": 2.2, "drup": 3}, "juichB": {"arm": ["juichtB", "juichtB"], "knik": -0.06, "waaier": [-0.34, 1.0], "drup": 2},
	"schrikA": {"arm": ["schrikt", "schrikt"], "op": 2.4, "helt": -0.10, "knik": -0.08, "kop": [-0.8, 1.2], "hoed": 3.0, "drup": 4, "waaier": [-0.5, 1.0]}, "schrikB": {"arm": ["schrikt", "schrikt"], "helt": -0.07, "kop": [-0.6, 0.5], "hoed": 0.8, "drup": 3, "waaier": [-0.4, 1.0]},
	"sip": {"arm": ["slap", "slap"], "helt": 0.14, "knik": 0.24, "kop": [0.9, -2.0], "waaier": [3.0, 0.0], "drup": 2},
	"zit": {"stand": "zit", "arm": ["zit", "waaier"]},
	"slaaptA": {"stand": "zit", "arm": ["zit", "buik"], "helt": -0.06, "knik": 0.30, "kop": [0.8, -1.6], "scheef": 0.10, "waaier": [0.55, 1.0], "hoed": -1.6, "drup": 0}, "slaaptB": {"stand": "zit", "arm": ["zit", "buik"], "helt": -0.07, "knik": 0.26, "kop": [0.7, -1.0], "scheef": 0.10, "waaier": [0.50, 1.0], "hoed": -1.6, "drup": 0, "bol": 0.6},
	"hap1": {"arm": ["hap", "waaierB"], "knik": 0.06, "kop": [0.2, 0.3]}, "hap2": {"arm": ["hap", "waaierB"], "knik": 0.18, "kop": [0.6, -0.5], "waaier": [0.20, 1.0]},
	"loopA": {"pas": 1, "arm": ["voor", "waaierA"], "hoek": 0.05, "helt": 0.05, "waaier": [0.22, 1.0], "tong": 1}, "loopM": {"pas": 3, "arm": ["hangt", "waaier"], "op": 0.6, "tong": 1}, "loopB": {"pas": 2, "arm": ["achter", "waaierB"], "hoek": -0.05, "helt": 0.05, "waaier": [-0.10, 1.0], "tong": 1},
	"puftA": {"arm": ["veegt", "slap"], "helt": 0.04, "knik": -0.04, "kop": [0.2, -0.2], "waaier": [3.0, 0.0], "drup": 4, "tong": 1}, "puftB": {"arm": ["slap", "slap"], "helt": 0.16, "knik": 0.10, "kop": [1.0, -2.2], "waaier": [3.0, 0.0], "drup": 3, "tong": 1, "op": -0.6},
	"waaitA": {"arm": ["heup", "waaierA"], "knik": -0.16, "kop": [-0.3, 0.5], "waaier": [0.62, 1.0], "hoed": 1.0, "drup": 2, "wind": 1, "scheef": -0.04}, "waaitB": {"arm": ["heup", "waaierB"], "knik": -0.20, "kop": [-0.4, 0.8], "waaier": [-0.20, 1.0], "hoed": 2.0, "drup": 0, "wind": 2, "scheef": -0.08},
}

func _init() -> void: groot = 0.94
func stil() -> Dictionary: return STIL
func doe() -> Dictionary: return DOE
func merken() -> Array: return ["waaier"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F6F3EC"), "d": Color("#CBD3DE"), "e": Color("#F2B7AE"), "l": Color("#FFFFFF"), "t": Color("#DCE2E8")},
		"loop": [0.95, 0.44, 1.7], "staat": "twee", "plek": "pontkade",
		"eigen": {"waaitA": {"oog": 1, "mond": 1}, "waaitB": {"oog": 1, "mond": 3}, "puftA": {"oog": 3, "mond": 3}, "puftB": {"oog": 2, "mond": 0}},
		"ook": {"waait": "waaitA", "puft": "puftA"},
	}

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	_los = []
	var zit: bool = s["stand"] == "zit"
	var laag := -5.4 if zit else 0.0
	var op: float = s["op"]
	var ROND := Transform3D(Basis(Vector3.UP, -0.14 if not achter else 0.0), Vector3(-1.6 if not zit else -3.0, 0, 0))
	_benen(ROND, op, zit)
	var heup := Vector3(0, 9.0 + laag + op, 0)
	var LIJF := ROND * Transform3D(Basis(Vector3.BACK, -float(s["helt"])) * Basis(Vector3.RIGHT, s["hoek"]), heup) * Transform3D(Basis.IDENTITY, Vector3(0, -9.0, 0))      # in LIJF is y weer vanaf de vloer, staand
	_T = LIJF
	var b: float = s["bol"]
	_bol(Vector3(0, 11.8 + b * 0.3, 0), Vector3(9.0 + b * 0.6, 8.4 + b, 9.8 + b * 0.4), C["b"], "lijf")
	_bol(Vector3(0.6, 19.8 + b * 0.4, 0), Vector3(6.9, 7.2, 7.8), C["b"], "lijf", 5.0)
	_kleur(Vector3(8.2, 16.6, 0), Vector3(4.6, 7.0, 5.4), C["l"], "lijf")
	_zwembroek()
	_bol(Vector3(-9.2, 9.6, 0), Vector3(1.9, 1.9, 2.1), C["b"], "staart")
	_wijs("rug", Vector3(-6.4, 20, 0))
	var w: Array = s["kop"]
	var kop := Vector3(3.0 + w[0], 29.4 + w[1], 0)
	_staf(Vector3(0.8, 23.0, 0), kop + Vector3(-1.4, 0.4, 0), 5.9, 4.7, C["b"], "lijf", 3.0)                          # zijn lange hals
	_kop(_stelsel(LIJF * kop, float(s["knik"]) + float(s["helt"]) * 0.4, (0.42 + s["kijk"]) if not achter else -0.34, float(s["scheef"]) + float(s["hoek"]) * 0.4))
	var armen: Array = (s["arm"] as Array).duplicate()
	for i in 2: _arm(LIJF, ARM[armen[i]], (1.0 if i == 0 else -1.0) * (-1.0 if achter else 1.0), i == 1)
	for r: Vector3 in [Vector3(8, 42, -8), Vector3(-8, 42, 8), Vector3(12, 0, 12)]: _ruim.append(r)

## Zijn zwembroek: zeegroen met witte stippen, en een koraalrood bandje.
func _zwembroek() -> void:
	_kleur(Vector3(0, 5.2, 0), Vector3(30, 5.4, 30), BROEK, "lijf")
	_kleur(Vector3(0, 10.6, 0), Vector3(30, 0.75, 30), KORAAL, "lijf")
	for q: Array in [[7.6, 7.6, 3.6], [8.4, 7.4, -3.4], [4.0, 7.8, 8.6], [-1.6, 7.6, 9.4], [-6.6, 7.8, 6.8], [-8.8, 7.0, 1.6], [-7.6, 7.6, -4.6], [6.0, 4.6, 6.6], [1.0, 4.8, 8.6]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * 1.15, STIP, "lijf")

func _benen(t: Transform3D, op: float, zit: bool) -> void:
	var pas: int = s["pas"]
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		var voet := "voet%d" % kant
		_T = t
		if zit:
			_staf(Vector3(2.6, 4.2, kant * 5.6), Vector3(7.4, 3.6, kant * 8.0), 4.2, 3.7, BROEK, g)
			_kleur(Vector3(5.2, 6.8, kant * 8.0), Vector3.ONE * 1.15, STIP, g)
			_kleur(Vector3(6.4, 4.6, kant * 11.0), Vector3.ONE * 1.15, STIP, g)
			_staf(Vector3(8.4, 3.6, kant * 8.4), Vector3(11.4, 3.5, kant * 9.2), 3.3, 3.1, C["b"], voet)
			_bol(Vector3(13.4, 4.2, kant * 9.8), Vector3(1.9, 3.7, 3.3), C["b"], voet, 0.5)
			_kleur(Vector3(15.0, 3.5, kant * 9.9), Vector3(1.6, 1.7, 1.8), C["e"], voet)
			for i in 3: _kleur(Vector3(14.9, 6.2 - absf(i - 1) * 0.5, kant * 9.8 + (i - 1) * 1.8), Vector3(1.5, 0.75, 0.75), C["e"], voet)
			continue
		var x := 0.0
		var y := op * 0.8
		if pas in [1, 2]:
			var voor := (pas == 1) == (kant < 0.0)
			x = 3.2 if voor else -2.8
			if voor: y += 1.0
		elif pas == 3 and kant > 0.0: y += 1.5
		_staf(Vector3(0.2 + x * 0.3, 7.6 + op, kant * 4.8), Vector3(0.6 + x * 0.7, 5.6 + y, kant * 5.2), 4.7, 4.3, BROEK, g)
		for q: Array in [[4.4, 6.6, 6.4], [0.6, 6.0, 9.6], [-3.4, 6.4, 7.6]]: _kleur(Vector3(q[0] + x * 0.6, q[1] + y * 0.8, kant * q[2]), Vector3.ONE * 1.1, STIP, g)
		_staf(Vector3(0.6 + x * 0.7, 5.0 + y, kant * 5.2), Vector3(0.8 + x, 2.6 + y, kant * 5.4), 3.5, 3.2, C["b"], voet)
		_bol(Vector3(2.4 + x, 1.9 + y, kant * 5.6), Vector3(4.8, 2.2, 3.7), C["b"], voet, 0.6)

func _arm(t: Transform3D, a: Array, kant: float, met: bool) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var g := "arm%d" % kant
	_staf(SCHOUDER * sp, e, 3.1, 2.7, C["b"], g)
	_staf(e, h, 2.7, 2.4, C["b"], g, 1.0)
	_bol(h + (h - e).normalized() * 0.7, Vector3.ONE * 2.7, C["b"], g, 0.6)
	if not met: return
	var m := t * (h + (h - e).normalized() * 1.2)
	_waaier(m + (Vector3(1.4, 0.4, 1.4) if not achter else Vector3(-1.2, 0.4, 1.2)), float(s["waaier"][0]), float(s["waaier"][1]))

## Een waaier van koraalrode en roomwitte veren op houten stokjes, met de platte kant naar je toe. `open_` 0 = dichtgeklapt.
func _waaier(m: Vector3, hoek: float, open_: float) -> void:
	_T = _scherm(m, hoek)
	_punt["waaier"] = m
	var n := 7
	if open_ < 0.5:
		_staf(Vector3(0, -1.6, 0), Vector3(0, 9.6, 0), 0.9, 1.15, KORAAL, "waaier")
		_kleur(Vector3(0, -1.2, 0), Vector3(3, 2.2, 3), HOUT, "waaier")
		_kleur(Vector3(0, 9.9, 0), Vector3(3, 1.0, 3), ROOM, "waaier")
		_T = Transform3D.IDENTITY
		return
	for i in n:
		var a := (i - (n - 1) * 0.5) * 0.40
		var w := Vector3(-sin(a), cos(a), 0)
		_staf(w * 0.4, w * 4.4, 0.45, 0.6, HOUT, "stok")
		_blad(w * 6.3, w, Vector3(w.y, -w.x, 0), Vector3(3.7, 1.75, 0.5), KORAAL if i % 2 == 0 else ROOM, "waaier", 0.15)
	for i in n:
		var a := (i - (n - 1) * 0.5) * 0.40
		var w := Vector3(-sin(a), cos(a), 0)
		_kleur(w * 9.4, Vector3(1.5, 1.5, 2.0), KORAAL_D if i % 2 == 0 else STRO, "waaier")
	if not achter: _bol(Vector3(0, -0.2, 0.2), Vector3(1.0, 1.0, 0.9), KORAAL_D, "spil")
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var open_: float = {1: 0.7, 3: 1.6, 4: 1.4}.get(int(p["mond"]), 0.0)
	_bol(Vector3(0.0, 2.8, 0), Vector3(5.8, 4.9, 6.1), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.4, 1.2, kant * 3.0), Vector3(3.9, 3.1, 3.5), C["b"], "kop", 1.5)
	if not achter:
		_staf(Vector3(3.6, 1.2, 0), Vector3(8.0, 0.6, 0), 3.6, 2.7, C["b"], "kop", 1.2)                     # een lange snuit
		_staf(Vector3(4.0, -1.0 - open_ * 0.5, 0), Vector3(7.2, -1.2 - open_, 0), 2.2, 1.8, C["l"], "kop", 0.8)
		_kleur(Vector3(8.0, -0.4, 0), Vector3(4.2, 2.6, 3.6), C["l"], "kop")
	for kant: float in [-1.0, 1.0]:
		var m: Vector3 = {"perk": Vector3(-1.4, 6.6, 5.4), "hang": Vector3(-1.6, 3.8, 6.8), "vooruit": Vector3(-0.4, 5.8, 5.9)}.get(p["oor"], Vector3(-1.4, 5.6, 6.1))
		m.z *= kant
		_bol(m, Vector3(1.3, 2.0, 2.0), C["b"], "oor%d" % kant)
		_kleur(m + Vector3(1.2, -0.1, 0), Vector3(1.2, 1.15, 1.15), C["e"], "oor%d" % kant)
	_hoed(t)
	_T = t
	_wijs("neus", Vector3(10.5, 1.9, 0))
	_wijs("bek", Vector3(9.3, -1.3 - open_ * 0.5, 0))
	_wijs("oog_ver", Vector3(5.0, 4.3, -3.1))
	_wijs("oog", Vector3(5.0, 4.3, 3.1))
	_wijs("blos", Vector3(3.4, 1.7, 5.7))
	_wijs("blos_ver", Vector3(3.9, 1.7, -5.6))
	_druppels(t)

## Een strohoed met een brede rand en een koraalrood lint, met een parasolletje erin.
func _hoed(t: Transform3D) -> void:
	var wip: float = s["hoed"]
	var slaapt := wip < -1.0
	_T = t * _stelsel(Vector3(-1.2, 7.6 + maxf(wip, 0.0), 0), -0.26 - maxf(wip, 0.0) * 0.05, 0.0, -0.06) if not slaapt else t * _stelsel(Vector3(0.8, 7.0, 0), 0.20, 0.0, -0.06)
	_bus(Vector3(0, 0, 0), 0.65, 9.2, 8.8, STRO, "rand", 0.5)
	_kleur(Vector3(0, 0, 0), Vector3(30, 0.30, 30), STRO_D, "rand")
	_bus(Vector3(-0.2, 2.5, 0), 2.5, 5.4, 4.5, STRO, "bol", 1.4)
	_kleur(Vector3(0, 1.4, 0), Vector3(30, 0.95, 30), KORAAL, "bol")
	_kleur(Vector3(0, 3.7, 0), Vector3(30, 0.28, 30), STRO_D, "bol")
	# het parasolletje
	var H := _T
	var k := 1.0 if not achter else -1.0                                       # aan de andere kant dan zijn waaier
	var voet := H * Vector3(0.4 if not achter else -1.0, 1.4, 5.0 * k)
	var top := voet + Vector3(-1.4 if not achter else 0.0, 5.0, 2.2 * k)
	_T = Transform3D.IDENTITY
	_staf(voet, top, 0.38, 0.38, HOUT, "prikker")
	_T = Transform3D(_vlak(Vector3(0.12, -1.0, -0.36 * k), Vector3(0, 0, 1)), top)
	for i in 8:
		var a := TAU * i / 8.0
		_staf(Vector3(-0.9, 0, 0), Vector3(1.0, cos(a) * 3.4, sin(a) * 3.4), 0.55, 1.05, Color("#F59DB0") if i % 2 == 0 else Color("#FFF2C4"), "parasol", 0.5)
	_T = t

## Het is hier ook zo warm.
func _druppels(t: Transform3D) -> void:
	const GROOT := [".b.", ".b.", "blb", "bwb", ".b."]
	const KLEIN := ["b", "l", "b"]
	var S := _scherm(t * Vector3(0, 1.8 if not achter else -1.4, 0))                                                # links en rechts van zijn kop, zoals je hem ziet
	match int(s["drup"]):
		1: _plakje(S * Vector3(-6.6, 0.4, 0), GROOT, DRUP)
		2: _plakje(S * Vector3(-6.6, -1.4, 0), GROOT, DRUP); _plakje(S * Vector3(-8.0, 2.4, 0), KLEIN, DRUP)
		3: _plakje(S * Vector3(-10.0, 0.6, 0), GROOT, DRUP); _plakje(S * Vector3(-12.0, 4.4, 0), KLEIN, DRUP); _plakje(S * Vector3(-11.0, -3.4, 0), KLEIN, DRUP)
		4: _plakje(S * Vector3(-10.0, 0.6, 0), GROOT, DRUP); _plakje(S * Vector3(-12.4, 4.8, 0), GROOT, DRUP); _plakje(S * Vector3(-11.0, -3.4, 0), KLEIN, DRUP); _plakje(S * Vector3(-11.0, 8.6, 0), KLEIN, DRUP)
	# wind uit de waaier: streepjes die langs zijn kop waaien
	if int(s["wind"]) > 0:
		var W := {"v": Color("#8FCBE0"), "V": Color("#DDF2F7")}
		var u := float(s["wind"]) - 1.0
		for q: Array in [[11.0 - u * 2.0, 7.6, 1], [13.4 - u * 2.6, 3.4, 0], [-10.6 - u * 1.6, 6.2, 1], [-11.6 - u * 2.0, 2.0, 0]]: _plakje(S * Vector3(q[0], q[1], 0), [["..vvvvv", "vv....."], ["...vvvvvv", ".vv......", "v........"]][q[2]], W)

# ------------------------------------------------------------------------------ ogen, neus en mond, in pixels

const OGEN := {                       ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["....", ".XX.", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [["ddddd", "ddddd", "XXXoX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}
const MOND_RIJ := {0: ["m....m", ".mmmm."], 1: ["m....m", "mMMMMm", ".MTTM.", "..TT.."], 2: [".mmm.", "m...m"], 3: ["mMMMMm", "mMMMMm", ".MTTM.", ".TTTT.", "..TT.."], 4: [".MM.", "MMMM", "MMMM", ".MM."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#34323F"), "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "N": Color("#3A3744"), "n": Color("#8A8798"), "m": Color("#8C8596"), "M": MOND, "T": TONG, "p": Color("#F4ADA4"), "b": Color("#A9AFBC")}
	var oog := int(p["oog"])
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".ppp", "pppp", ".pp."], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if oog == 2:
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, 1 if mond in [1, 3, 4] else 0))
	if int(s["tong"]) and mond == 0: _rij(img, z, "bek", ["TTT", "TTT", ".T."], K, o, spiegel, Vector2i(1, 2), true)
	_rij(img, z, "neus", [".NnnN.", "NNNNNN", "NNNNNN", ".NNNN."], K, o, spiegel)
