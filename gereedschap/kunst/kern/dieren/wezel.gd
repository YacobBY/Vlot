# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Puntkomma, de wezel van Tenzij; iedereen noemt hem Peekaa. Klein, lang en dun, kastanjebruin met een wit befje, in een ambtenarenjasje dat net iets te groot is: zijn handen komen niet uit
## de mouwen. Staat hij stil, dan is hij zijn eigen leesteken: zijn ronde kop is de punt, zijn lijf en zijn krullende staart zijn de komma. Lopen doet hij laag en lang, met een zwiep naar
## links en een zwiep naar rechts (een zigzag).
##   buigt (A en B)     zijn grapje: een hand op zijn knoop, de andere op zijn rug, en dan heel diep
##   friemelt (A en B)  zenuwachtig: hij draait aan zijn mouwen
##   schrijft (A en B)  met de pen uit zijn borstzak, op een vel in zijn andere hand: de brief van Tenzij
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const JAS := Color("#4F8A87")
const JAS_D := Color("#386A6B")
const JAS_L := Color("#7FB3AC")
const GOUD := Color("#F4CB58")
const GOUD_D := Color("#B98436")
const PEN := Color("#37436F")

## [elleboog, hand] vanaf zijn middel, voor de arm aan jouw kant; aan de andere kant gespiegeld.
const ARM := {
	"recht": [Vector3(-0.2, 2.6, 4.9), Vector3(0.6, -2.8, 5.0)],
	"slap": [Vector3(0.4, 2.0, 4.6), Vector3(2.4, -3.6, 4.0)],
	"netjes": [Vector3(1.6, 2.2, 5.2), Vector3(4.9, 0.6, 1.5)],
	"friemelt": [Vector3(1.8, 2.8, 5.4), Vector3(5.2, 3.4, 1.2)],
	"praat": [Vector3(1.8, 2.8, 5.6), Vector3(5.2, 4.6, 5.4)],
	"praat_laag": [Vector3(1.8, 2.4, 5.6), Vector3(5.4, 2.6, 4.6)],
	"wijst": [Vector3(3.4, 5.4, 4.8), Vector3(8.8, 7.0, 6.4)],
	"zwaaitA": [Vector3(1.0, 8.2, 6.8), Vector3(2.0, 13.8, 8.8)],
	"zwaaitB": [Vector3(1.0, 7.6, 7.0), Vector3(2.8, 11.8, 11.6)],
	"juichtA": [Vector3(0.4, 10.6, 6.6), Vector3(0.6, 17.6, 7.6)],
	"juichtB": [Vector3(0.4, 9.4, 7.4), Vector3(0.8, 15.2, 10.2)],
	"schrikt": [Vector3(2.8, 4.2, 5.4), Vector3(5.6, 8.8, 4.4)],
	"buik": [Vector3(2.4, 1.6, 5.2), Vector3(4.9, 1.4, 0.4)],
	"rug": [Vector3(-2.0, 2.4, 5.2), Vector3(-4.8, 0.6, 2.4)],
	"zit": [Vector3(1.6, 1.8, 5.0), Vector3(4.6, -1.6, 3.4)],
	"hap": [Vector3(2.4, 3.0, 5.2), Vector3(6.4, 6.6, 1.6)],
	"vel": [Vector3(1.6, 1.4, 5.8), Vector3(5.6, -0.6, 4.8)],
	"penA": [Vector3(2.6, 4.6, 6.0), Vector3(6.6, 7.2, 4.4)],
	"penB": [Vector3(2.6, 4.2, 6.2), Vector3(6.6, 6.2, 5.8)],
}
## laag en hoog: hoe ver zijn onderlijf en zijn bovenlijf voorover gaan; zij: opzij; kop [vooruit, omhoog], knik, draai (naar de kijker), scheef.
## mond: 0 dicht, 1 lacht, 2 sip, 3 praat, 4 rond;  oog: 0 open, -1 omlaag, 1 blij, 2 sip, 3 dicht, 4 schrik, 5 opzij;  brauw: 1 = bezorgd
const STIL := {"stand": "recht", "heup": [-0.8, 6.8], "laag": 0.0, "hoog": 0.0, "zij": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.46, "scheef": 0.0, "arm": "recht", "staart": "komma", "op": 0.0, "brauw": 1}
const DOE := {
	"rust": {}, "knipper": {},
	"kijk": {"draai": 0.16, "scheef": 0.10, "kop": [0.2, 0.8], "arm": "netjes", "staart": "krul"},
	"praatA": {"arm": "praat", "kop": [0.2, 0.5], "knik": -0.08}, "praatB": {"arm": "praat_laag", "knik": 0.05},
	"wijs": {"arm": ["recht", "wijst"], "hoog": 0.08, "kop": [0.4, 0.2], "brauw": 0},
	"wuifA": {"arm": ["recht", "zwaaitA"], "scheef": -0.06}, "wuifB": {"arm": ["recht", "zwaaitB"], "scheef": 0.06},
	"blijA": {"arm": "netjes", "zij": 0.07, "scheef": 0.08, "brauw": 0, "staart": "krul"}, "blijB": {"arm": "netjes", "zij": -0.07, "scheef": -0.08, "op": 0.8, "brauw": 0},
	"juichA": {"arm": "juichtA", "op": 4.0, "knik": -0.12, "brauw": 0, "staart": "op"}, "juichB": {"arm": "juichtB", "knik": -0.06, "brauw": 0, "staart": "krul"},
	"schrikA": {"arm": "schrikt", "op": 2.6, "laag": -0.05, "hoog": -0.12, "kop": [-0.4, 1.6], "staart": "op"}, "schrikB": {"arm": "schrikt", "laag": -0.03, "hoog": -0.10, "kop": [-0.4, 0.4], "staart": "op"},
	"sip": {"arm": "slap", "laag": 0.05, "hoog": 0.26, "kop": [0.8, -1.4], "knik": 0.26, "staart": "plat"},
	"zit": {"stand": "zit", "heup": [-2.4, 3.6], "arm": "zit"},
	"hap1": {"arm": "hap", "hoog": 0.10, "knik": 0.12, "kop": [0.4, -0.4]}, "hap2": {"arm": "hap", "hoog": 0.14, "knik": 0.22, "kop": [0.8, -1.0]},
	"slaaptA": {"stand": "ligt"}, "slaaptB": {"stand": "ligt"},
	"loopA": {"stand": "rent", "zwiep": 1.0}, "loopM": {"stand": "rent", "zwiep": 0.0}, "loopB": {"stand": "rent", "zwiep": -1.0},
	"buigtA": {"arm": ["buik", "rug"], "laag": 0.16, "hoog": 0.42, "kop": [0.8, -0.8], "knik": 0.30, "staart": "krul", "brauw": 0},
	"buigtB": {"arm": ["buik", "rug"], "heup": [-3.0, 6.8], "laag": 0.52, "hoog": 1.46, "kop": [0.6, -1.2], "knik": -0.10, "draai": 0.60, "staart": "op", "brauw": 0},
	"schrijftA": {"arm": ["vel", "penA"], "hoog": 0.10, "knik": 0.22, "kop": [0.5, -0.6], "scheef": -0.08, "brauw": 0}, "schrijftB": {"arm": ["vel", "penB"], "hoog": 0.10, "knik": 0.24, "kop": [0.5, -0.8], "scheef": -0.04, "brauw": 0},
	"friemeltA": {"arm": "friemelt", "hoog": 0.08, "scheef": 0.07}, "friemeltB": {"arm": "netjes", "hoog": 0.08, "scheef": -0.05},
}

const ACHTEROM := -0.50           ## van achteren draait zijn kop een beetje van je weg: dan zie je allebei zijn oren

var s := {}
var achter := false               ## zie je hem van achteren?
var _kasten := {}

func _init() -> void: groot = 0.87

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

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A9623C"), "d": Color("#7F4631"), "e": Color("#EFA993"), "l": Color("#FFF7EA"), "t": Color("#7F4631")},
		"loop": [2.0, 0.40, 2.2], "staat": "twee", "plek": "loketten",
		"eigen": {"buigtA": {"oog": 0, "mond": 1}, "buigtB": {"oog": 3, "mond": 1}, "friemeltA": {"oog": 5}, "friemeltB": {"oog": 0}, "schrijftA": {"oog": -1, "mond": 0}, "schrijftB": {"oog": -1, "mond": 0}},
		"ook": {"friemelt": "friemeltA", "buigt": "buigtA", "schrijft": "schrijftA"},
	}

func houding(naam: String) -> Dictionary: return super(naam).merged(STIL).merged(DOE.get(naam, {}), true).merged({"naam": naam}, true)

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	match s["stand"]:
		"rent": _rent(float(s["zwiep"]))
		"ligt": _ligt()
		_: _staat()
	for r: Vector3 in [Vector3(6, 38, -6), Vector3(-6, 38, 6), Vector3(8, 0, 8)]: _ruim.append(r)

func _staat() -> void:
	var op: float = s["op"]
	var heup := Vector3(s["heup"][0], s["heup"][1] + op, 0)
	_staart(heup)
	_benen(heup)
	var ONDER := _stelsel(heup, s["laag"], 0.0, s["zij"])
	_T = ONDER
	_bol(Vector3(0, -0.6, 0), Vector3(3.6, 2.6, 3.8), C["b"], "lijf")
	var BOVEN := _stelsel(ONDER * Vector3(0, 6.4, 0), s["hoog"], 0.0, float(s["zij"]) * 1.4)
	_jas(ONDER, BOVEN)
	_wijs("rug", ONDER.inverse() * (BOVEN * Vector3(-3.6, 4.0, 0)))
	# de lange hals, en het witte befje
	_T = BOVEN
	if achter: _staf(Vector3(0.0, 6.0, 0), Vector3(0.6 + s["kop"][0] * 0.6, 15.6 + s["kop"][1], 0), 2.9, 3.9, C["b"], "kop", 3.0)      # van achteren loopt zijn hals in zijn kop over
	else: _staf(Vector3(0.0, 5.0, 0), Vector3(0.6 + s["kop"][0] * 0.6, 14.4 + s["kop"][1], 0), 2.7, 2.9, C["b"], "hals")
	if not achter: _kleur(Vector3(3.4, 9.6, 0), Vector3(3.2, 7.6, 2.5), C["l"], "hals")
	var arm: Variant = s["arm"]
	if achter and s["naam"] == "wijs": arm = [arm[1], arm[0]]                             # dan wijst hij met de arm die je ziet
	for i in 2: _arm(BOVEN, ARM[arm if arm is String else arm[i]], 1.0 if i == 0 else -1.0)
	if (s["naam"] as String).begins_with("schrijft"): _brief(BOVEN, ARM[arm[1]][1] * Vector3(1, 1, -1))
	var kop: Vector3 = BOVEN * Vector3(0.8 + s["kop"][0], 14.6 + s["kop"][1], 0)
	_kop(_stelsel(kop, float(s["knik"]) + float(s["hoog"]) * 0.45, s["draai"] if not achter else ACHTEROM, float(s["scheef"]) + float(s["zij"]) * 0.5))

## Het jasje: recht, met een zoom die wijd uitstaat, brede schouders, en revers. Er zit een knoop aan.
func _jas(onder: Transform3D, boven: Transform3D) -> void:
	_T = onder
	_bus(Vector3(0, 0.9, 0), 4.0, 5.7, 4.0, JAS, "jas", 1.0)                                # een wijde zoom, tot over zijn knieen
	_kleur(Vector3(0, -2.7, 0), Vector3(9, 0.75, 9), JAS_D, "jas")
	_T = boven
	_staf(Vector3(0, -2.4, 0), Vector3(0, 4.6, 0), 3.8, 3.4, JAS, "jas", 2.4)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(-0.1, 5.6, kant * 3.2), Vector3(2.6, 1.7, 2.7), JAS, "jas", 1.4)
	_kleur(Vector3(4.6, 6.6, 0), Vector3(3.4, 4.6, 1.9), C["l"], "jas")                                      # het befje komt eruit
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(4.0, 5.2, kant * 2.0), Vector3(3.0, 3.6, 0.85), JAS_D, "jas", Vector3(kant * 0.36, 0, 0))
	_wijs("knoop", Vector3(4.2, -0.4, 0.0))
	_wijs("zak", Vector3(3.4, 3.4, -2.6))

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(-0.1, 5.4, 4.2) * sp, e, 1.9, 1.9, JAS, g)
	_staf(e, h + r * 0.5, 1.9, 2.6, JAS, g, 0.8)                                              # de mouwen zijn te lang en te wijd
	_kleur(h + r * 2.4, Vector3.ONE * 1.7, JAS_D, g)
	_bol(h + r * 2.3, Vector3.ONE * 1.2, C["b"], "hand%d" % kant)

## Een vel met regels (geen letters), schuin naar ons toe, en zijn pen erop.
func _brief(t: Transform3D, hand: Vector3) -> void:
	_T = t * Transform3D(Basis(Vector3.UP, -0.50) * Basis(Vector3.BACK, 0.72), Vector3(9.4, 2.6, 0.4))
	_doos(Vector3.ZERO, Vector3(0.5, 4.0, 3.5), Color("#FFFBEF"), "brief", 0.2)
	for i in 3: _kleur(Vector3(0.6, 2.2 - i * 1.7, 0.2 if i < 2 else 0.9), Vector3(0.8, 0.30, 2.3 if i < 2 else 1.5), Color("#9AA7B8"), "brief")
	_T = t
	_staf(hand + Vector3(3.0, -3.2, 2.4), hand + Vector3(2.0, 2.8, -1.2), 0.7, 0.8, PEN, "pen")
	_kleur(hand + Vector3(1.9, 3.2, -1.4), Vector3.ONE * 1.4, GOUD, "pen")
	_T = Transform3D.IDENTITY

func _benen(heup: Vector3) -> void:
	var zit: bool = s["stand"] == "zit"
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_T = Transform3D.IDENTITY
		var til: float = s["op"]
		var spreid := 0.5 if til > 1.0 else 0.0
		if zit:
			_staf(heup + Vector3(1.4, -0.8, kant * 2.4), Vector3(6.4, 1.9, kant * 3.4), 2.1, 1.6, C["b"], g)
			_bol(Vector3(8.0, 2.4, kant * 3.6), Vector3(1.3, 2.2, 1.7), C["t"], g, 0.5)
			continue
		_staf(heup + Vector3(0.2, -1.4, kant * 2.0), Vector3(-0.2, 2.0 + til * 0.9, kant * (2.3 + spreid)), 2.2, 1.7, C["b"], g)
		_bol(Vector3(0.9, 1.2 + til * 0.8, kant * (2.4 + spreid)), Vector3(2.9, 1.35, 1.8), C["t"], g, 0.5)

## De staart van de komma: laag naar achteren, en dan met een krul naar voren, aan de kant die je ziet.
func _staart(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var op: float = s["op"] * 0.7
	var l: Array = [heup + Vector3(-1.6, -1.0, 0.6), Vector3(-6.4, 3.0 + op, 2.6), Vector3(-7.0, 1.9 + op, 7.0), Vector3(-3.6, 1.6 + op, 10.4), Vector3(0.6, 1.5 + op, 10.8)]
	match s["staart"]:
		"krul": l = [heup + Vector3(-1.6, -1.0, 0.6), Vector3(-6.4, 3.0 + op, 2.6), Vector3(-7.2, 2.2 + op, 7.0), Vector3(-4.8, 3.2 + op, 10.6), Vector3(-2.0, 6.0 + op, 11.6)]
		"op": l = [heup + Vector3(-1.6, -1.0, 0.6), Vector3(-6.6, 4.4 + op, 3.0), Vector3(-8.6, 8.4 + op, 6.4), Vector3(-7.6, 13.0 + op, 9.0), Vector3(-5.0, 16.4 + op, 9.6)]
		"plat": l = [heup + Vector3(-1.6, -1.0, 0.6), Vector3(-6.2, 2.4, 2.4), Vector3(-8.0, 1.6, 6.0), Vector3(-7.6, 1.5, 10.0), Vector3(-6.0, 1.4, 13.4)]
	_slang(l, "staart", 1.7, 1.9, 0.8)

## Een ronde lijn door de punten, als een staart.
func _slang(l: Array, g: String, ra: float, midden: float, rb: float) -> void:
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	const N := 14
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		var dik := func(t: float) -> float: return lerpf(ra, midden, t / 0.45) if t < 0.45 else lerpf(midden, rb, (t - 0.45) / 0.55)
		_staf(vorig, w, dik.call(float(i) / N), dik.call((i + 1.0) / N), C["b"] if i < N - 4 else C["d"], g, 0.3)
		vorig = w

# ------------------------------------------------------------------------------ rennen en slapen

## Laag en lang: hij schiet weg. zwiep: 1 en -1 = gestrekt, met zijn lijf in een bocht naar de ene of de andere kant; 0 = bij elkaar, met een bolle rug.
func _rent(zwiep: float) -> void:
	_T = Transform3D.IDENTITY
	var strek := absf(zwiep)
	var z := zwiep * 2.6
	var rug := 7.4 if strek > 0.5 else 9.6
	var heup := Vector3(-9.0 - strek * 1.8, 5.6 + strek * 0.2, -z * 0.9)
	var mid := Vector3(-3.0, rug - strek * 0.6, z * 0.9)
	var borst := Vector3(2.8 + strek * 2.0, 6.4 + strek * 0.4, -z * 0.35)
	_bol(heup, Vector3(4.0, 3.8, 3.8), C["b"], "jas")
	_staf(heup, mid, 3.5, 3.6, C["b"], "jas", 2.0)
	_staf(heup.lerp(mid, 0.45), mid, 4.2, 4.0, JAS, "jas", 1.0)
	_staf(mid, borst, 4.0, 3.7, JAS, "jas", 1.5)
	_kleur(heup.lerp(mid, 0.22), Vector3(0.9, 9, 9), JAS_D, "jas")
	_wijs("rug", mid + Vector3(0, 4, 0))
	# de slip van zijn jasje wappert op
	_blad(heup.lerp(mid, 0.05) + Vector3(-1.6, 3.8, 0), Vector3(-1, 0.45, 0), Vector3(0, 0, 1), Vector3(3.4, 3.2, 0.8), JAS, "slip")
	# poten: gestrekt gaan de voorste vooruit en de achterste achteruit; bij elkaar kruisen ze onder zijn lijf
	for kant: float in [-1.0, 1.0]:
		var v := kant * 1.0 * signf(zwiep if zwiep != 0.0 else 1.0)
		var voor := borst + (Vector3(5.6 + v * 1.4, -4.6, kant * 2.8) if strek > 0.5 else Vector3(-1.4 + kant, -5.0, kant * 2.6))
		_staf(borst + Vector3(0.4, -0.8, kant * 2.4), voor + Vector3(0, 0.6, 0), 2.1, 2.3, JAS, "arm%d" % kant)
		_bol(voor + Vector3(1.6, -0.2, 0), Vector3(1.7, 1.3, 1.4), C["b"], "hand%d" % kant)
		var achter_ := heup + (Vector3(-5.2 + v * 1.4, -4.2, kant * 2.9) if strek > 0.5 else Vector3(3.8 + kant, -4.4, kant * 3.2))
		_staf(heup + Vector3(0.4, -1.0, kant * 2.4), achter_, 2.5, 1.7, C["b"], "been%d" % kant)
		_bol(achter_ + Vector3(0.6, -0.2, 0), Vector3(2.6, 1.3, 1.7), C["t"], "been%d" % kant, 0.5)
	# staart: een golf achter hem aan, de andere kant op
	_slang([heup + Vector3(-2.4, 0.6, 0), heup + Vector3(-6.4, 2.2, z * 0.8), heup + Vector3(-10.0, 3.0 + (1.6 if strek < 0.5 else 0.0), z * 0.4), heup + Vector3(-13.4, 3.4 + (2.6 if strek < 0.5 else 0.0), -z * 0.9)], "staart", 1.7, 1.8, 0.8)
	_staf(borst + Vector3(0.4, 0.6, 0), borst + Vector3(3.8, 3.6, 0), 3.1, 2.7, C["b"], "hals")
	_kleur(borst + Vector3(3.8, -0.4, 0), Vector3(4.0, 2.6, 2.6), C["l"], "hals")
	_wijs("knoop", Vector3(0, -40, 0))
	_wijs("zak", Vector3(0, -40, 0))
	_kop(_stelsel(borst + Vector3(4.2, 3.0, 0), 0.04, 0.42 + zwiep * 0.10 if not achter else 0.34, 0.0))

## Opgerold tot een kommaatje, met zijn neus op zijn staart en zijn jasje als deken.
func _ligt() -> void:
	var adem := 0.7 if p.get("adem", 0) else 0.0
	_T = Transform3D.IDENTITY
	_bol(Vector3(-3.4, 4.2 + adem * 0.4, -1.0), Vector3(6.8, 4.4 + adem, 6.0), JAS, "jas")
	_bol(Vector3(-6.6, 3.8, 2.8), Vector3(4.6, 3.9, 4.6), C["b"], "jas", 2.0)
	_kleur(Vector3(-6.0, 4.0, 1.4), Vector3(1.0, 9, 9), JAS_D, "jas", Vector3(0, 0.5, 0))
	_wijs("rug", Vector3(-3, 8.6, 0))
	_slang([Vector3(-8.4, 2.8, 5.0), Vector3(-6.4, 2.0, 8.8), Vector3(-1.0, 1.9, 10.0), Vector3(4.0, 1.9, 8.6), Vector3(8.0, 1.7, 5.0)], "staart", 2.0, 2.0, 0.9)
	_staf(Vector3(1.0, 3.4, -2.0), Vector3(5.6, 2.2, 1.0), 2.4, 2.4, JAS, "arm1")
	_bol(Vector3(7.2, 1.6, 2.4), Vector3(1.6, 1.4, 1.6), C["b"], "hand1")
	_staf(Vector3(1.0, 4.4, 0), Vector3(3.6, 4.0, 1.4), 2.8, 2.6, C["b"], "hals")
	_wijs("knoop", Vector3(0, -40, 0))
	_wijs("zak", Vector3(0, -40, 0))
	_kop(_stelsel(Vector3(3.8, 3.4 + adem * 0.3, 2.2), 0.22, 0.60, 0.16))

# ------------------------------------------------------------------------------ de kop

## Klein en rond, met een kort snuitje, een witte kin, en ronde oortjes opzij.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 4.0, 0), Vector3(5.2, 4.4, 5.4), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.8, 2.0, kant * 2.6), Vector3(3.4, 2.6, 2.9), C["b"], "kop", 1.4)
	var snuit: bool = not (achter and s["stand"] in ["recht", "zit"])                          # van achteren zou hij alleen als een paar losse witte puntjes te zien zijn
	_staf(Vector3(3.0, 2.2, 0), Vector3(7.4 if snuit else 4.0, 1.5, 0), 2.7, 1.6, C["l"] if snuit else C["b"], "kop", 1.6)
	if int(p["mond"]) in [3, 4]: _bol(Vector3(4.6, -0.1, 0), Vector3(2.4, 1.6, 2.0), C["l"], "kop", 0.8)
	if snuit:
		_kleur(Vector3(4.4, 0.2, 0), Vector3(5.6, 2.7, 6.4), C["l"], "kop")
		_kleur(Vector3(7.2, 2.0, 0), Vector3(3.0, 1.7, 2.2), C["l"], "kop")
	for kant: float in [-1.0, 1.0]:
		var m: Vector3 = {"perk": Vector3(-0.8, 7.9, 4.2), "hang": Vector3(-1.4, 4.6, 5.7), "vooruit": Vector3(0.2, 7.2, 4.6)}.get(p["oor"], Vector3(-1.0, 7.1, 4.6))
		m.z *= kant
		var g := "oor%d" % kant
		_bol(m, Vector3(1.2, 1.9, 1.9), C["b"], g)
		_kleur(m + Vector3(1.2, -0.2, 0), Vector3(1.4, 1.2, 1.2), C["e"], g)
	_wijs("neus", Vector3(8.9, 2.3, 0))
	_wijs("bek", Vector3(7.8, 0.1, 0))
	_wijs("oog_ver", Vector3(4.4, 4.6, -2.9))
	_wijs("oog", Vector3(4.4, 4.6, 2.9))
	_wijs("blos", Vector3(4.0, 1.9, 4.6))
	_wijs("blos_ver", Vector3(4.0, 1.9, -4.6))

# ------------------------------------------------------------------------------ ogen, neus, mond en knoop, in pixels

const OGEN := {                       ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["....", ".XX.", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [[".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["....", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	5: [[".XXX.", "wXXoX", "wXXoX", "wXXXX", "wXXXX", ".XXX."], [".XX.", "wXoX", "wXoX", "wXXX", "wXXX", ".XX."]],
}
const MOND_RIJ := {
	0: ["m...m", ".mmm."], 1: ["m....m", "mmmmmm", ".mTTm.", "..mm.."], 2: [".mmm.", "m...m"],
	3: [".mmmm.", "mMMMMm", ".mTTm.", "..mm.."], 4: [".mm.", "mMMm", "mMMm", ".mm."],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#3E2A26"), "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "N": Color("#4F3632"), "n": Color("#A88378"), "m": Color("#7A4A42"), "M": MOND, "T": TONG, "p": Color("#F0A9A0"),
		"g": GOUD, "G": GOUD_D, "y": Color("#FFF0B8"), "P": PEN, "B": Color("#6B3A2A")}
	var oog := int(p["oog"])
	for naam: String in ["blos", "blos_ver"]:
		if oog != 4: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if int(s["brauw"]) == 1 and oog in [0, 2, 3, 5]:                                  # altijd een beetje bezorgd: de binnenkant omhoog
		_rij(img, z, "oog", ["..BB", "BB.."], K, o, spiegel, Vector2i(0, -5))
		_rij(img, z, "oog_ver", ["BB..", "..BB"], K, o, spiegel, Vector2i(0, -5))
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, 2 if mond in [1, 3] else 1))
	_rij(img, z, "neus", ["NnN", "NNN"], K, o, spiegel)
	_rij(img, z, "knoop", [".gg.", "gygG", "ggGG", ".GG."], K, o, spiegel)
	_rij(img, z, "zak", ["g", "P", "P"], K, o, spiegel)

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
