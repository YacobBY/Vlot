# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Zeehond van het hotel in Monding: rond en glimmend grijs met stippen, een vlinderdasje, en een klein rond portierspetje. Heel voorkomend.
## Hij loopt niet, hij schuift: bij loopA rekt hij zich uit, bij loopB trekt hij zijn achterlijf bij en staat er een bult in zijn rug.
##   klaptA en klaptB   zijn grapje: hij klapt met zijn vinnen
##   buigtA en buigtB   een vin op zijn borst, en een knikje: "Goedenavond."
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const STIP := Color("#7E8896")
const GLIM := Color("#D3DAE0")
const ROOD := Color("#C4505A")
const ROOD_D := Color("#9B3B49")
const GOUD := Color("#F4CB58")
const GOUD_D := Color("#B98436")

## De punt van een vin, voor de kant die je ziet; aan de andere kant gespiegeld. Hij zit vast bij SCHOUDER.
const SCHOUDER := Vector3(2.6, 9.4, 5.6)
const VIN := {
	"staat": Vector3(5.4, 0.9, 10.6),
	"voor": Vector3(9.4, 0.9, 9.6),
	"achter": Vector3(-1.4, 0.9, 10.8),
	"slap": Vector3(3.4, 0.9, 9.0),
	"borst": Vector3(8.8, 10.4, 1.6),
	"praat": Vector3(8.4, 12.4, 10.6),
	"praat_laag": Vector3(9.2, 8.0, 10.6),
	"wijst": Vector3(10.4, 14.0, 11.0),
	"hoogA": Vector3(-1.4, 20.4, 10.6),
	"hoogB": Vector3(-0.8, 17.0, 14.0),
	"schrikt": Vector3(-0.6, 15.0, 13.4),
	"klapA": Vector3(9.8, 12.0, 7.4),
	"klapB": Vector3(10.4, 12.4, 1.2),
}
## rek: 1 = uitgerekt, -1 = ingetrokken; rijst: hoe hoog hij zich opricht; kop [vooruit, omhoog], knik, kijk, scheef; zij: schommelt opzij
## mond: 0 dicht, 1 lacht, 2 sip, 3 praat, 4 rond;  oog: 0 open, -1 omlaag, 1 blij, 2 sip, 3 dicht, 4 schrik
const STIL := {"stand": "gewoon", "rek": 0.0, "rijst": 0.0, "voor": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "zij": 0.0, "vin": ["staat", "staat"], "zwiep": 0.0, "op": 0.0}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.36, "scheef": 0.10, "rijst": 0.8},
	"praatA": {"vin": ["staat", "praat"], "knik": -0.08, "rijst": 0.5}, "praatB": {"vin": ["staat", "praat_laag"], "knik": 0.06},
	"wijs": {"vin": ["staat", "wijst"], "voor": 0.5}, "wuifA": {"vin": ["staat", "hoogA"], "zij": 0.04}, "wuifB": {"vin": ["staat", "hoogB"], "zij": 0.04},
	"blijA": {"zij": 0.07, "scheef": 0.08, "zwiep": 2.0, "rijst": 0.6}, "blijB": {"zij": -0.07, "scheef": -0.08, "rijst": 1.0, "zwiep": 0.4},
	"juichA": {"vin": ["hoogA", "hoogA"], "rijst": 3.0, "knik": -0.12, "zwiep": 4.0, "op": 1.6}, "juichB": {"vin": ["hoogB", "hoogB"], "rijst": 1.4, "zwiep": 1.0},
	"schrikA": {"vin": ["schrikt", "schrikt"], "rijst": 2.4, "voor": -1.6, "knik": -0.08, "zwiep": 4.0, "op": 1.0}, "schrikB": {"vin": ["schrikt", "schrikt"], "rijst": 1.2, "voor": -1.0, "zwiep": 2.0},
	"sip": {"rijst": -2.6, "voor": 1.2, "knik": 0.24, "vin": ["slap", "slap"]},
	"zit": {"stand": "op", "vin": ["borst", "borst"]},
	"slaaptA": {"stand": "ligt"}, "slaaptB": {"stand": "ligt", "bol": 0.6},
	"hap1": {"knik": -0.34, "rijst": 1.6}, "hap2": {"knik": -0.06, "rijst": 0.4},
	"loopA": {"rek": 1.0, "rijst": -2.4, "voor": 2.4, "knik": -0.04, "vin": ["voor", "voor"]}, "loopM": {"rek": 0.1, "rijst": -0.6, "voor": 0.8, "vin": ["staat", "staat"], "op": 0.3}, "loopB": {"rek": -1.0, "rijst": 0.8, "voor": -0.6, "vin": ["achter", "achter"], "zwiep": 1.6},
	"klaptA": {"vin": ["klapA", "klapA"], "rijst": 1.8, "knik": -0.14, "zwiep": 2.6}, "klaptB": {"vin": ["klapB", "klapB"], "rijst": 1.8, "knik": -0.10, "zwiep": 0.6, "scheef": 0.06},
	"buigtA": {"vin": ["staat", "borst"], "rijst": 0.6}, "buigtB": {"vin": ["staat", "borst"], "rijst": -1.6, "voor": 1.0, "knik": 0.34},
}

var s := {}
var achter := false               ## zie je hem van achteren?
var _kasten := {}

func _init() -> void: groot = 1.0

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A6AEB9"), "d": Color("#838D9B"), "e": Color("#E6A9A4"), "l": Color("#E9EBEA"), "t": Color("#8C95A3")},
		"loop": [1.1, 0.30, 1.4], "staat": "twee", "plek": "gracht",
		"eigen": {"klaptA": {"oog": 1, "mond": 1}, "klaptB": {"oog": 1, "mond": 3}, "buigtA": {"mond": 1}, "buigtB": {"oog": 3}},
		"ook": {"klapt": "klaptA", "buigt": "buigtA"},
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

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	match s["stand"]:
		"ligt": _ligt()
		"op": _overeind()
		_: _gewoon()
	for r: Vector3 in [Vector3(8, 36, -8), Vector3(-8, 36, 8), Vector3(12, 0, 12)]: _ruim.append(r)

func _gewoon() -> void:
	var rek: float = s["rek"]
	var bult := maxf(-rek, 0.0)
	var ROND := Transform3D(Basis(Vector3.UP, -0.12 if not achter else 0.0) * Basis(Vector3.RIGHT, s["zij"]), Vector3(1.6, s["op"], 0))
	_T = ROND
	var staart := Vector3(-14.0 - rek * 2.2, 2.4 + float(s["zwiep"]) * 0.5, 0)
	_staf(Vector3(-8.6 - rek * 1.2, 4.2 + bult * 1.6, 0), staart, 4.2, 2.1, C["b"], "lijf")
	_bol(Vector3(-5.6 - rek * 1.0, 5.0 + bult * 1.8, 0), Vector3(7.0 + rek * 0.8, 5.0 + bult * 0.8, 6.6), C["b"], "lijf", 3.0)
	_bol(Vector3(0.4, 6.4, 0), Vector3(6.8, 6.4, 7.5), C["b"], "lijf", 4.0)
	var borst := Vector3(2.0 + s["voor"], 11.4 + s["rijst"], 0)
	_bol(borst, Vector3(5.4, 6.8, 6.0), C["b"], "lijf", 4.0)
	_kleur(Vector3(7.0, 7.6, 0), Vector3(4.6, 10.4, 5.0), C["l"], "lijf")
	_stippen([[-3.0, 11.0, 2.2, 1.5], [-7.0, 9.6, 0.4, 1.7], [-9.6, 7.2, 3.6, 1.3], [-5.0, 7.0, 6.4, 1.4], [-10.4, 6.6, -2.8, 1.3], [-4.4, 9.4, -4.2, 1.5], [-1.0, 8.0, 7.2, 1.2], [-2.8, 15.0, 2.6, 1.2], [-1.6, 13.0, 5.0, 1.0], [-3.4, 13.4, -2.2, 1.2], [-12.6, 5.0, 1.0, 1.0]])
	_kleur(Vector3(-0.6, 12.4, -5.6), Vector3(1.6, 3.4, 1.2), GLIM, "lijf")
	_kleur(Vector3(-7.6, 10.6, -1.8), Vector3(2.8, 0.9, 1.3), GLIM, "lijf")
	_wijs("rug", Vector3(-6.0, 10.4, 0))
	_staartvin(staart, s["zwiep"])
	_vinnen(borst - Vector3(2.0, 11.4, 0))
	_strik(borst + Vector3(5.1, 0.5, 0))
	var kop: Vector3 = ROND * (borst + Vector3(0.9 + s["kop"][0], 6.3 + s["kop"][1], 0))
	_kop(_stelsel(kop, s["knik"], (0.46 + s["kijk"]) if not achter else -0.45, float(s["scheef"]) + float(s["zij"]) * 0.5))

## Rechtop, als een kegel, met zijn vinnen netjes op zijn borst.
func _overeind() -> void:
	var ROND := Transform3D(Basis(Vector3.UP, -0.16 if not achter else 0.0), Vector3(-1.0, 0, 0))
	_T = ROND
	_staf(Vector3(-3.0, 3.0, 0), Vector3(-9.0, 2.2, 0), 3.8, 2.0, C["b"], "lijf")
	_bol(Vector3(0, 6.4, 0), Vector3(7.0, 6.6, 7.4), C["b"], "lijf", 3.0)
	_bol(Vector3(0.6, 14.0, 0), Vector3(5.4, 7.4, 6.0), C["b"], "lijf", 4.0)
	if not achter: _kleur(Vector3(6.4, 9.0, 0), Vector3(4.8, 11.0, 5.0), C["l"], "lijf")
	_stippen([[-4.4, 12.0, 2.2, 1.5], [-6.0, 8.0, -1.0, 1.6], [-5.0, 7.0, 4.6, 1.4], [-3.0, 16.0, 3.0, 1.2], [-4.0, 15.0, -2.6, 1.2], [0.0, 8.0, 7.2, 1.3], [-1.0, 13.0, 5.6, 1.1]])
	_kleur(Vector3(-0.6, 14.4, -5.6), Vector3(1.6, 3.4, 1.2), GLIM, "lijf")
	_wijs("rug", Vector3(-5.0, 11, 0))
	_staartvin(Vector3(-9.0, 2.4, 0), 0.6)
	_vinnen(Vector3(-1.0, 2.0, 0))
	_strik(Vector3(5.9, 15.2, 0))
	_kop(_stelsel(ROND * Vector3(1.4, 19.6, 0), 0.0, 0.46 if not achter else -0.45, 0.0))

## Plat op zijn buik, met zijn kop op de grond.
func _ligt() -> void:
	var adem: float = s.get("bol", 0.0)
	_T = Transform3D(Basis(Vector3.UP, -0.14 if not achter else 0.0), Vector3(-1.0, 0, 0))
	_staf(Vector3(-8.0, 4.0, 0), Vector3(-15.0, 2.2, 0), 4.0, 2.0, C["b"], "lijf")
	_bol(Vector3(-4.0, 4.8 + adem * 0.4, 0), Vector3(8.0, 4.9 + adem, 7.2), C["b"], "lijf", 3.0)
	_bol(Vector3(3.0, 4.8 + adem * 0.2, 0), Vector3(6.4, 4.8 + adem * 0.5, 6.4), C["b"], "lijf", 3.0)
	_kleur(Vector3(5.0, 1.6, 0), Vector3(8.0, 2.8, 9), C["l"], "lijf")
	_stippen([[-3.0, 9.2, 2.2, 1.6], [-7.0, 8.0, -1.0, 1.6], [-9.6, 6.0, 3.0, 1.3], [-4.0, 7.0, 6.0, 1.4], [0.6, 9.0, -1.6, 1.3], [1.0, 7.6, 4.6, 1.2], [-11.6, 5.0, 0.4, 1.0]])
	_kleur(Vector3(-5.0, 9.4, -2.6), Vector3(2.8, 1.0, 1.3), GLIM, "lijf")
	_wijs("rug", Vector3(-4, 9, 0))
	_staartvin(Vector3(-15.0, 2.4, 0), 0.0)
	for kant: float in [-1.0, 1.0]: _vin(Vector3(3.0, 4.6, kant * 5.4), Vector3(5.6, 0.9, kant * 11.6), kant)
	_strik(Vector3(8.0, 5.0, 0))
	_kop(_T * _stelsel(Vector3(7.8, 2.4 + adem * 0.3, 0), 0.10, 0.44 if not achter else 0.20, 0.10))

func _stippen(lijst: Array) -> void: for q: Array in lijst: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * float(q[3]), STIP, "lijf")

func _vinnen(om: Vector3) -> void:
	var v: Array = (s["vin"] as Array).duplicate()
	if achter and s["naam"] in ["wijs", "praatA", "praatB", "wuifA", "wuifB"]: v.reverse()                 # dan gebaart hij met de vin die je ziet
	for i in 2:
		var kant := 1.0 if i == 0 else -1.0
		var sp := Vector3(1, 1, kant)
		var t: Vector3 = (VIN[v[i]] as Vector3) * sp
		if t.y > 2.0: t += om
		if t.y > 13.0 and (kant < 0.0) != achter: t.x += 4.0                                   # de vin achter zijn kop steekt verder uit
		_vin(SCHOUDER * sp + om * Vector3(1, 0.7, 1), t, kant)

## Een vin: een plat blad, met de brede kant naar de kijker als hij omhoog gaat.
func _vin(van_: Vector3, punt: Vector3, kant: float) -> void:
	var langs := punt - van_
	var l := langs.length() * 0.5
	var dwars := Vector3(1, 0.25, 0) if punt.y < 2.0 else Vector3(-0.5, 0.9, 0.5) if absf(langs.normalized().y) < 0.6 else Vector3(1, 0, -1)
	var g := "vin%d" % kant
	_blad((van_ + punt) * 0.5, langs, dwars, Vector3(l + 1.2, 2.7, 1.25), C["b"], g)
	_blad(van_.lerp(punt, 0.76), langs, dwars, Vector3(l * 0.5 + 0.8, 2.9, 0.95), C["d"], g, 0.8)

## De staart: twee korte vinnen die als een waaier uit elkaar staan.
func _staartvin(m: Vector3, op: float) -> void:
	for kant: float in [-1.0, 1.0]:
		var langs := Vector3(-1.0, 0.10 + op * 0.16, kant * 0.55)
		_blad(m + Vector3(-2.6, 0.2 + op * 0.25, kant * 2.0), langs, Vector3(0.3, 0.1, 1), Vector3(4.2, 2.3, 1.0), C["d"], "staart")

func _strik(m: Vector3) -> void:
	for kant: float in [-1.0, 1.0]: _bol(m + Vector3(-0.3, 0.0, kant * 2.4), Vector3(1.1, 1.9, 2.1), ROOD, "strik%d" % kant, 0.0, Vector3(kant * 0.25, 0, 0))
	_bol(m + Vector3(0.6, 0, 0), Vector3(1.1, 1.2, 1.1), ROOD_D, "strikknoop")

# ------------------------------------------------------------------------------ de kop

## Een ronde gladde kop zonder oren, met een korte snuit van twee lichte kussentjes.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 4.4, 0), Vector3(6.0, 5.5, 6.7), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.8, 2.6, kant * 3.2), Vector3(4.0, 3.6, 3.9), C["b"], "kop", 1.6)
	if not (achter and s["stand"] != "ligt"):                                              # van achteren zou zijn snuit alleen een licht randje zijn
		for kant: float in [-1.0, 1.0]: _bol(Vector3(5.4, 2.3, kant * 1.9), Vector3(2.8, 2.3, 2.7), C["l"], "kop", 0.8)
		_bol(Vector3(4.8, 0.6, 0), Vector3(2.6, 1.9 + (0.8 if int(p["mond"]) in [3, 4] else 0.0), 2.8), C["l"], "kop", 0.8)
		_kleur(Vector3(5.6, 1.8, 0), Vector3(4.2, 3.0, 5.4), C["l"], "kop")
	for q: Array in [[-2.6, 8.4, 3.6, 1.2], [-4.6, 6.4, 1.0, 1.3], [-4.4, 6.0, -3.4, 1.2], [-1.0, 6.0, 6.4, 1.0], [-3.6, 3.4, 5.0, 1.1]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * float(q[3]), STIP, "kop")
	_kleur(Vector3(3.2, 8.4, 2.0), Vector3(1.4, 1.0, 1.9), GLIM, "kop")
	_pet(t)
	_T = t
	_wijs("neus", Vector3(8.3, 3.6, 0))
	_wijs("bek", Vector3(7.9, 1.2, 0))
	_wijs("snor", Vector3(7.0, 2.0, 3.6))
	_wijs("snor_ver", Vector3(7.0, 2.0, -3.6))
	_wijs("oog_ver", Vector3(5.0, 5.6, -3.7))
	_wijs("oog", Vector3(5.0, 5.6, 3.7))
	_wijs("blos", Vector3(4.2, 2.6, 6.0))
	_wijs("blos_ver", Vector3(4.2, 2.6, -6.0))

## Het portierspetje: klein en rond, rood met een gouden rand, een beetje scheef.
func _pet(t: Transform3D) -> void:
	var wip: float = {"schrikA": 2.4, "schrikB": 0.8, "juichA": 1.4, "klaptB": 0.4}.get(str(p.get("naam", "")), 0.0)
	_T = t * _stelsel(Vector3(-0.8, 10.4 + wip, -0.8), -0.20, 0.0, -0.16)
	_bus(Vector3(0, 0, 0), 1.9, 3.9, 3.7, ROOD, "pet", 0.6)
	_kleur(Vector3(0, -1.5, 0), Vector3(20, 0.85, 20), GOUD, "pet")
	_kleur(Vector3(0, 2.0, 0), Vector3(2.9, 0.8, 2.9), ROOD_D, "pet")
	_bol(Vector3(0, 2.2, 0), Vector3(0.9, 0.7, 0.9), GOUD, "petknop")

# ------------------------------------------------------------------------------ ogen, neus, snorharen en mond, in pixels

const OGEN := {                       ## [dichtbij, ver]: groot en donker, zoals bij een echte zeehond
	0: [[".XXXX.", "XXXooX", "XXXooX", "XXXXXX", "XoXXXX", ".XXXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	-1: [["......", ".XXXX.", "XXXXXX", "XXXooX", "XXXXXX", ".XXXX."], [".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["......", "dddddd", "XXXooX", "XXXXXX", "XoXXXX", ".XXXX."], [".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}
const MOND_RIJ := {
	0: ["m..m..m", ".mm.mm."], 1: ["m.....m", "mmmmmmm", ".mMMMm.", ".mTTTm.", "..mmm.."], 2: [".mmmm.", "m....m"],
	3: [".mmmmm.", "mMMMMMm", "mMMMMMm", ".mTTTm.", "..mmm.."], 4: [".mmm.", "mMMMm", "mMMMm", ".mmm."],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#2B2A35"), "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "N": Color("#3A3B48"), "n": Color("#8E93A3"), "m": Color("#6E6470"), "M": MOND, "T": TONG, "p": Color("#EDB3AE"), "s": Color("#8A8E9A"), "q": Color("#6E7787")}
	var oog := int(p["oog"])
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if oog in [0, 1, 2, 3]:                                                              # twee stipjes als wenkbrauwen
		_erop(img, z, "oog", ["qq"], K, o, spiegel, Vector2i(1, -5))
		_erop(img, z, "oog_ver", ["qq"], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "snor", ["ss.....", "..sss..", ".......", ".ssss..", "s......"], K, o, spiegel, Vector2i(-3, 0), true)
	_erop(img, z, "snor_ver", [".....ss", "..sss..", ".......", "..ssss.", "......s"], K, o, spiegel, Vector2i(3, 0), true)
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, {1: 1, 3: 1, 4: 1}.get(mond, 0)))
	_rij(img, z, "neus", [".NnN.", "NNNNN", ".NNN."], K, o, spiegel)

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
