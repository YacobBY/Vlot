# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Enzo, de vleermuis van Bron. Hij hoort alles en maakt nooit een zin af; daarom staan er drie stippen op zijn sjaal. Zacht grijspaars, met oren zo groot als zijn kop.
## Hij hangt het liefst ondersteboven: in bijna elke houding. Zijn voetpunt is dan de vloer recht onder hem, en in de .json staat bij `anker` als `hang` waar zijn voeten zich vasthouden
## (voor elke houding waarin hij hangt). Zet het spel dat punt op een haak, een lamp of een tak, dan hangt hij daar.
##   loopA loopM loopB              vliegen (vleugels omhoog, opzij, omlaag); juichA en juichB ook
##   vlieg_praatA en vlieg_praatB   praten terwijl hij vliegt;  zit  op de grond, met zijn kop naar boven
##   luistertA luistertM luistertB  zijn grapje: een oor groeit, tot het twee keer zo groot is
## Alles is gebouwd in zijn eigen richting: y loopt van zijn voeten (0) naar zijn kop. Hangt hij, dan gaat dat geheel op zijn kop aan het ophangpunt (_hang()).
## Een houding is een regel in DOE (alleen wat anders is dan in STIL).
const Zet := preload("res://kern/dieren/_zet.gd")
const VEL := Color("#776A90")
const VEL_D := Color("#5B5075")
const VEL_L := Color("#8F82A8")
const SJAAL := Color("#4FB0A6")
const SJAAL_D := Color("#37867F")
const STIP := Color("#FFFBEF")
const HOOG := 42.0                  ## zo hoog hangt hij aan zijn voeten boven de vloer

## zwaai: schommelt opzij; draai: zijn lijf naar de kijker, kijkt: zijn kop er nog bij; vl = [de vleugel aan jouw kant, de andere]: dicht om half wijst zwaaitA zwaaitB wijd
## oor: rust perk hang plat; groot_oor: hoeveel keer zo groot het oor aan jouw kant is;  mond: 0 dicht, 1 lacht, 2 sip, 3 praat, 4 rond;  oog: 0 open, -1 omlaag, 1 blij, 2 sip, 3 dicht, 4 schrik, 5 opzij
const STIL := {"hoe": "hangt", "zwaai": 0.0, "draai": 0.50, "kijkt": 0.16, "knik": 0.0, "scheef": 0.0, "vl": ["dicht", "dicht"], "groot_oor": 1.0, "op": 0.0, "los": 0, "adem": 0}
const DOE := {
	"rust": {}, "knipper": {},
	"kijk": {"kijkt": -0.28, "scheef": 0.16, "zwaai": 0.04},
	"praatA": {"knik": -0.10, "vl": ["half", "dicht"]}, "praatB": {"knik": 0.05, "vl": ["dicht", "dicht"], "zwaai": 0.02},
	"wijs": {"vl": ["dicht", "wijst"], "zwaai": -0.06}, "wuifA": {"vl": ["dicht", "zwaaitA"]}, "wuifB": {"vl": ["dicht", "zwaaitB"]},
	"blijA": {"zwaai": 0.20, "scheef": 0.06, "vl": ["half", "half"]}, "blijB": {"zwaai": -0.20, "scheef": -0.06, "vl": ["half", "half"]},
	"sip": {"vl": ["om", "om"], "knik": 0.20, "kijkt": 0.0},
	"schrikA": {"vl": ["wijd", "wijd"], "los": 1, "zwaai": 0.16, "knik": -0.12}, "schrikB": {"vl": ["half", "half"], "los": 1, "zwaai": 0.08, "knik": -0.08},
	"slaaptA": {"vl": ["om", "om"]}, "slaaptB": {"vl": ["om", "om"], "adem": 1},
	"hap1": {"knik": -0.20, "kijkt": 0.0, "scheef": 0.10}, "hap2": {"knik": 0.06},
	"luistertA": {"groot_oor": 1.25, "kijkt": 0.0, "scheef": 0.08}, "luistertM": {"groot_oor": 1.65, "kijkt": 0.0, "scheef": 0.14, "zwaai": 0.04}, "luistertB": {"groot_oor": 2.05, "kijkt": 0.0, "scheef": 0.18, "zwaai": 0.06},
	"zit": {"hoe": "zit", "draai": 0.30, "kijkt": 0.20},
	"loopA": {"hoe": "vliegt", "slag": 0.85, "op": 0.0}, "loopM": {"hoe": "vliegt", "slag": 0.15, "op": 1.6}, "loopB": {"hoe": "vliegt", "slag": -0.62, "op": 3.0},
	"juichA": {"hoe": "vliegt", "slag": 0.95, "op": 4.0, "helt": 0.0}, "juichB": {"hoe": "vliegt", "slag": -0.30, "op": 1.0, "helt": 0.0},
	"vlieg_praatA": {"hoe": "vliegt", "slag": 0.70, "op": 0.0, "helt": 0.12}, "vlieg_praatB": {"hoe": "vliegt", "slag": -0.45, "op": 2.0, "helt": 0.12},
}

var s := {}
var achter := false               ## zie je hem van achteren?
var _kasten := {}
var K := 1.0                      ## de kant die je ziet, in zijn eigen richting: hangt hij, dan is dat z = -
var LIJF := Transform3D.IDENTITY

func _init() -> void: groot = 0.89

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B0A2BF"), "d": Color("#8D7FA3"), "e": Color("#E9B4C3"), "l": Color("#E3D9E8"), "t": Color("#8D7FA3")},
		"loop": [1.5, 0.30, 3.0], "staat": "twee", "plek": "gracht",
		"eigen": {"luistertA": {"oog": 5, "oor": "perk"}, "luistertM": {"oog": 5, "oor": "perk"}, "luistertB": {"oog": 0, "oor": "perk", "mond": 4},
			"vlieg_praatA": {"mond": 3}, "vlieg_praatB": {"mond": 0}},
		"ook": {"vlieg_praat": "vlieg_praatA", "luistert": "luistertA"},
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

## Van achteren tekent dier_rond.gd geen losse pixels: de drie stippen op de slip zetten we er hier zelf op, alleen waar je de sjaal ook ziet.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if zicht == 0: return pl
	for i in 3:
		var q := _naar(_punt["stip%d" % i], 1)
		var m := Vector2i(floori(-q.x if spiegel else q.x) - pl.dx, floori(q.y) - pl.dy)
		for u: Vector2i in [Vector2i(0, 0), Vector2i(1 if spiegel else -1, 0), Vector2i(0, -1), Vector2i(1 if spiegel else -1, -1)]:
			var w := m + u
			if w.x < 1 or w.y < 1 or w.x >= pl.img.get_width() - 1 or w.y >= pl.img.get_height() - 1: continue
			var k := pl.img.get_pixelv(w)
			if k.a > 0.5 and k.s > 0.3 and absf(k.h - SJAAL.h) < 0.06 and k.v > 0.5: pl.img.set_pixelv(w, STIP)
	return pl

# ------------------------------------------------------------------------------ waar hij is

func model() -> void:
	s = p
	var draai: float = s["draai"] if not achter else -0.20
	K = 1.0
	match s["hoe"]:
		"zit":
			LIJF = Transform3D(Basis(Vector3.UP, -draai), Vector3(-0.8, 0.0, 0))
			_lijf()
		"vliegt": _vliegt(draai)
		_: _hang(draai)
	for r: Vector3 in [Vector3(8, 44, -8), Vector3(-8, 44, 8), Vector3(8, 0, 8)]: _ruim.append(r)

## Ondersteboven aan zijn voeten, en hij schommelt daar.
func _hang(draai: float) -> void:
	K = -1.0
	var zwaai := Basis(Vector3(1, 0, 1).normalized(), s["zwaai"])
	LIJF = Transform3D(zwaai * Basis(Vector3.UP, -draai) * Basis(Vector3.RIGHT, PI), Vector3(0, HOOG, 0))
	_lijf()
	_T = Transform3D.IDENTITY
	_wijs("hang", Vector3(0, HOOG, 0))

func _vliegt(draai: float) -> void:
	var helt: float = s.get("helt", 0.42)
	LIJF = Transform3D(Basis(Vector3.UP, -draai) * Basis(Vector3.BACK, -helt), Vector3(-3.0 - helt * 4.0, 12.0 + s["op"], 0))
	_lijf()

# ------------------------------------------------------------------------------ het lijf

func _lijf() -> void:
	var vliegt: bool = s["hoe"] == "vliegt"
	var adem := 0.5 if s.get("adem", 0) else 0.0
	_voeten()
	_T = LIJF
	_bol(Vector3(0, 7.6, 0), Vector3(4.3 + adem, 5.6, 4.8 + adem), C["b"], "lijf")
	_bol(Vector3(0.2, 11.0, 0), Vector3(3.6, 3.4, 4.0), C["b"], "lijf", 2.0)
	_kleur(Vector3(3.6, 8.0, 0), Vector3(3.0, 5.4, 3.2), C["l"], "lijf")
	_wijs("rug", Vector3(-4.0, 8, 0))
	for i in 2:
		var o := K if i == 0 else -K
		var hoe: String = s["vl"][i]
		if vliegt: _vleugel(o, float(s["slag"]), 0.94)
		elif hoe in ["dicht", "om"]: _gevouwen(o, hoe == "om", adem)
		else: _vleugel(o, {"half": -0.25, "wijst": 0.10, "zwaaitA": 0.60, "zwaaitB": -0.10, "wijd": 0.18}[hoe], {"half": 0.60, "wijst": 0.86, "wijd": 0.92}.get(hoe, 0.80))
	_sjaal()
	var knik: float = s["knik"]
	var naar: float = (s["kijkt"] if not achter else -0.15) * (K if s["hoe"] == "hangt" else 1.0)
	var helt: float = s.get("helt", 0.42) if vliegt else 0.0
	if s["hoe"] == "hangt": knik += 0.62 if not achter else 0.10                            # wij kijken van boven: hij buigt zijn kop naar ons toe
	_kop(LIJF * _stelsel(Vector3(0.6, 13.8, 0), knik - helt * 0.9, naar, float(s["scheef"]) * K))

func _voeten() -> void:
	_T = LIJF
	var vliegt: bool = s["hoe"] == "vliegt"
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if vliegt:
			_staf(Vector3(-0.4, 3.0, kant * 1.8), Vector3(-2.2, 0.4, kant * 2.2), 1.5, 1.0, C["d"], g)
			_bol(Vector3(-2.6, -0.4, kant * 2.3), Vector3(1.3, 1.5, 1.2), C["e"], g, 0.3)
			continue
		if s["los"] and kant == -K:                                          # van schrik laat hij met een voet los
			_staf(Vector3(0.0, 3.4, kant * 2.0), Vector3(2.4, 1.0, kant * 4.2), 1.5, 1.1, C["d"], g)
			_bol(Vector3(3.2, 0.2, kant * 4.8), Vector3(1.4, 1.5, 1.3), C["e"], g, 0.3)
			continue
		_staf(Vector3(0.0, 3.6, kant * 1.9), Vector3(0.0, 1.2, kant * 1.7), 1.6, 1.1, C["d"], g)
		_bol(Vector3(0.5, 0.7, kant * 1.7), Vector3(1.9, 1.0, 1.3), C["e"], g, 0.3)

## Een gevouwen vleugel, langs zijn lijf als een jas; `om` = allebei voor zijn buik langs, als een deken.
func _gevouwen(o: float, om: bool, adem: float) -> void:
	var g := "vl%d" % o
	_T = LIJF
	var m := Vector3(0.6 if not om else 2.2, 7.2, o * (4.5 if not om else 2.9 + adem))
	var dwars := Vector3(0.9, 0, -o * 0.35) if not om else Vector3(0.62, 0, -o * 0.80)
	_blad(m, Vector3(0.02, 1, 0), dwars, Vector3(7.4, 3.7 if not om else 4.4, 1.5), VEL, g)
	_staf(m + Vector3(0.2, 6.0, o * 0.1), m + Vector3(0.9, -4.4, 0), 1.6, 1.3, VEL, g, 0.8)
	_staf(m + Vector3(0.0, -5.0, -o * 0.4), Vector3(0.6 if not om else 1.8, -1.6, o * 1.5), 1.5, 0.5, VEL, g, 1.2)
	for i in 2: _staf(m + Vector3(-0.8 + i * 2.2, 5.6, o * 1.0), m + Vector3(-0.2 + i * 1.5, -6.2, o * 0.7), 0.62, 0.5, VEL_D, g)
	_bol(m + Vector3(1.0, 7.0, o * 0.3), Vector3.ONE * 1.3, VEL_L, g, 0.4)

## Een open vleugel: een arm, drie vingers, en daartussen het vel. slag = hoe hoog hij staat (in hoeken), maat = hoe groot hij is.
func _vleugel(o: float, slag: float, maat: float) -> void:
	var g := "vl%d" % o
	var naar_ons := 0.55 if not achter else -0.55                                   # het vel een stuk naar de kijker gedraaid: anders zie je alleen de rand
	if s["hoe"] == "hangt": naar_ons = -naar_ons * 0.5
	_T = LIJF * Transform3D(Basis(Vector3.RIGHT, -o * slag) * Basis(Vector3.BACK, naar_ons), Vector3(-0.2, 11.4, o * 3.0))
	var P := func(y: float, z: float) -> Vector3: return Vector3(0, y, z * o) * maat
	var pols: Vector3 = P.call(2.4, 8.4)
	var tips: Array = [P.call(0.4, 17.0), P.call(-7.0, 14.4), P.call(-9.6, 8.6)]
	for i in 3:
		var t: Vector3 = tips[i]
		_blad((pols + t) * 0.5, t - pols, Vector3(0, 1, 0) if i == 0 else Vector3(0, 0, 1), Vector3(pols.distance_to(t) * 0.5 + 0.9, [2.3, 2.9, 3.0][i] * maat, 0.62), VEL, g, 0.0 if i == 0 else 1.2)
	_blad(P.call(-3.0, 4.0), Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(6.0, 4.2, 0.62) * Vector3(maat, maat, 1.0), VEL, g, 1.2)
	_staf(Vector3.ZERO, pols, 1.5, 1.1, VEL_L, g, 0.3)
	for t: Vector3 in tips: _staf(pols, t, 0.95, 0.5, VEL_D, g)
	_bol(pols + Vector3(0.2, 1.0, 0), Vector3.ONE * 1.2, VEL_L, g, 0.4)

## De sjaal, met op de slip drie stippen op een rij. De slip hangt naar beneden, ook als hij ondersteboven hangt (dan langs zijn wang), en vliegt achter hem aan.
func _sjaal() -> void:
	var hangt: bool = s["hoe"] == "hangt"
	_T = LIJF * _stelsel(Vector3(0.3, 12.0 if hangt else 13.0, 0), -0.06)
	_bus(Vector3(0, 0, 0), 1.7, 4.9 if hangt else 4.5, 4.8 if hangt else 4.4, SJAAL, "sjaal", 1.2)
	var knoop: Vector3 = _T * Vector3(1.8 if s["hoe"] != "vliegt" else 3.4, 0.0, K * (4.5 if s["hoe"] != "vliegt" else 3.0))
	var omlaag := Vector3(0.10, -1, 0.16)
	match s["hoe"]:
		"vliegt":
			omlaag = Vector3(-0.42, -0.50 * float(s["slag"]), 0.90)
			if achter:                                                       # van achteren wappert de slip over zijn rug naar ons toe
				knoop = _T * Vector3(-3.6, 0.4, 1.4)
				omlaag = Vector3(-0.75, 0.10 - 0.35 * float(s["slag"]), -0.34)
		"hangt": omlaag = Basis(Vector3(1, 0, 1).normalized(), -float(s["zwaai"]) * 1.2) * Vector3(-0.30, -1, 0.80)
	omlaag = omlaag.normalized()
	_T = Transform3D.IDENTITY
	var kijk := Vector3(1, 1, 1).normalized() if not achter else Vector3(-1, 1, 1).normalized()
	var dwars := omlaag.cross(kijk).normalized()
	_bol(knoop, Vector3(1.8, 1.8, 1.8), SJAAL_D, "knoop")
	_T = Transform3D(_vlak(omlaag, dwars), knoop + omlaag * 6.2)
	_doos(Vector3.ZERO, Vector3(6.0, 2.05, 0.8), SJAAL, "slip", 0.6)
	_kleur(Vector3(5.8, 0, 0), Vector3(1.1, 9, 9), SJAAL_D, "slip")
	_T = Transform3D.IDENTITY
	for i in 3:
		var m := knoop + omlaag * (3.9 + i * 2.7)
		_wijs("stip%d" % i, m + kijk * 1.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.2, 4.4, 0), Vector3(5.6, 5.0, 6.2), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.6, 2.4, kant * 3.0), Vector3(3.8, 3.0, 3.4), C["b"], "kop", 1.5)
	_bol(Vector3(5.0, 2.2, 0), Vector3(2.6, 2.1, 2.7), C["l"], "kop", 1.0)
	if int(p["mond"]) in [3, 4]: _bol(Vector3(4.6, 0.3, 0), Vector3(2.2, 1.7, 2.1), C["l"], "kop", 0.8)
	_kleur(Vector3(5.2, 3.2, 0), Vector3(4.6, 3.6, 4.4), C["l"], "kop")
	_kleur(Vector3(5.2, 8.0, 0), Vector3(4.4, 3.4, 1.3), C["b"], "kop")
	for q: Array in [[-0.9, 9.0, -0.5], [0.9, 9.4, 0.7]]: _staf(Vector3(2.2, 8.2, q[0]), Vector3(2.6, q[1] + 1.2, q[0] + q[2]), 0.9, 0.35, C["b"], "kop", 0.5)      # een kuifje
	for kant: float in [-1.0, 1.0]: _oor(kant)
	_T = t
	_wijs("neus", Vector3(7.7, 3.2, 0))
	_wijs("bek", Vector3(7.2, 0.9, 0))
	_wijs("oog_ver", Vector3(5.0, 5.4, -3.3 * K))
	_wijs("oog", Vector3(5.0, 5.4, 3.3 * K))
	_wijs("blos", Vector3(4.6, 2.4, 4.8 * K))
	_wijs("blos_ver", Vector3(4.6, 2.4, -4.8 * K))

## Een oor: een groot blad met een punt, met een roze binnenkant naar voren.
func _oor(kant: float) -> void:
	var dicht := kant == K
	var maat: float = s["groot_oor"] if dicht else 1.0
	var uit: float = {"perk": 0.22, "hang": 1.25, "plat": 0.9, "vooruit": 0.34}.get(p["oor"], 0.12 if dicht else 0.58)      # in rust staat er een recht op: hij hoorde iets
	if maat > 1.1: uit = 0.62
	var weg: float = {"hang": -0.35, "vooruit": 0.25}.get(p["oor"], -0.10)
	if s["hoe"] == "vliegt": weg = -0.40 if not achter else -0.15
	var langs := Vector3(weg, cos(uit), sin(uit) * kant).normalized()
	var dwars := Vector3(-0.25 if kant == K else 0.25, -sin(uit) * kant, cos(uit))
	var voet := Vector3(-0.2, 7.2, kant * 3.5)
	var lang := 5.4 * maat
	var breed := 4.0 * (1.0 + (maat - 1.0) * 0.85)
	var g := "oor%d" % kant
	var m := voet + langs * (lang - 0.6)
	_blad(m, langs, dwars, Vector3(lang + 0.6, breed, 1.3), C["b"], g)
	_blad(m + langs * lang * 0.62, langs, dwars, Vector3(lang * 0.72, breed * 0.50, 1.05), C["b"], g, 0.5)
	var naar_voren := langs.cross(dwars)
	if naar_voren.x < 0.0: naar_voren = -naar_voren
	var vl := _vlak(langs, dwars)
	_vlek.append([(_T * Transform3D(vl, m + naar_voren * 2.3 + langs * 0.4)).affine_inverse(), Vector3(lang * 0.92, breed * 0.68, 2.3), C["e"], g])

# ------------------------------------------------------------------------------ ogen, neus, mond en stippen, in pixels

const OGEN := {                       ## [dichtbij, ver], met zijn kop naar boven; de glans zit altijd boven, ook als hij hangt
	0: [[".XXXX.", "XXXooX", "XXXooX", "XXXXXX", "XoXXXX", ".XXXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XXXXX", ".XXX."]],
	-1: [["......", ".XXXX.", "XXXXXX", "XXXooX", "XXXXXX", ".XXXX."], [".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["......", "dddddd", "XXXooX", "XXXXXX", "XoXXXX", ".XXXX."], [".....", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."]],
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	5: [[".XXXX.", "wwXXoX", "wwXXoX", "wwXXXX", "wwXXXX", ".XXXX."], [".XXX.", "wXXoX", "wXXoX", "wXXXX", "wXXXX", ".XXX."]],
}
const MOND_RIJ := {
	0: ["m...m", ".mmm."], 1: ["m....m", "mmmmmm", ".mTTm.", "..mm.."], 2: [".mmm.", "m...m"],
	3: [".mmmm.", "mMWMMm", "mMMMMm", ".mTTm.", "..mm.."], 4: [".mm.", "mMMm", ".mm."],
}

## Hangt hij, dan staan de rijen op hun kop, behalve die van open ogen: hun glans blijft boven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, om := true) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	if K < 0.0:
		schuif.y = -schuif.y - (1 if rijen.size() % 2 == 0 else 0)
		if om: rijen = rijen.duplicate(); rijen.reverse()
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	K = -1.0 if s["hoe"] == "hangt" else 1.0
	var kl := {"X": Color("#3A2F44"), "o": Color.WHITE, "w": Color.WHITE, "W": Color.WHITE, "d": C["d"], "N": Color("#B5607C"), "n": Color("#EFA9BC"), "m": Color("#6E5470"), "M": MOND, "T": TONG, "p": Color("#EBA9BC"), "B": Color("#6F6188"), "s": STIP}
	var oog := int(p["oog"])
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], kl, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], kl, o, spiegel, Vector2i.ZERO, oog in [1, 2, 3])
	if oog in [0, 5]:                                                     # hij hoorde net iets: zijn wenkbrauwen staan hoog
		_rij(img, z, "oog", [".BBB", "B..."], kl, o, spiegel, Vector2i(0, -5))
		_rij(img, z, "oog_ver", ["BBB.", "...B"], kl, o, spiegel, Vector2i(0, -5))
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], kl, o, spiegel, Vector2i(0, 1 if mond in [1, 3] else 0))
	_rij(img, z, "neus", ["NnN", ".N."], kl, o, spiegel)
	for i in 3: _erop(img, z, "stip%d" % i, ["ss", "ss"], kl, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "hang": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			if not _punt.has(k): continue
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	if (uit["hang"] as Array).is_empty(): uit.erase("hang")
	return uit
