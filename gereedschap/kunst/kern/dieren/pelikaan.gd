# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## PELIKAAN, postbode over zee. Roomwit en dik, met een blauwe pet, en een snavel die groter is dan zijn kop. In de zak eronder zit de post: de brieven steken eruit, met een rood en blauw randje.
##   gaapt (A en B)      zijn grapje: zijn snavel gaat wijd open, en alle post vliegt eruit
##   geeft (en geeft_praatA, geeft_praatB)   hij houdt met zijn vleugel een brief voor je neus
##   vlieg (A, M en B)   over zee: dier.vlieg_weg en vlieg_in. Zijn hals ligt dan opgevouwen, met de zak op zijn borst;  landt   vlak boven de grond, met zijn poten vooruit
## Heeft hij alles bezorgd, dan is hij pelikaan@leeg (pelikaan@leeg.gd): dezelfde vogel met een platte zak. Op het water is hij pelikaan@water (pelikaan@water.gd).
## De poten en de vleugels komen van Eend (eend.gd). Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.
## Alles wat een houding anders maakt staat in DOE.

const PET := Color("#4C86C6")
const PET_D := Color("#2F5A96")
const GOUD := Color("#F6CB58")
const BRIEF := Color("#FFFDF4")
const BRIEF_D := Color("#E2DCCB")
const ROOD := Color("#DD6157")
const BLAUW := Color("#5B92CE")
const ZEGEL := Color("#5FAE96")                ## de postzegel, op zijn portret
const KEEL := Color("#8C3A45")
const ZAK := Color("#FBC877")
const ZAK_D := Color("#EDA757")

## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; kop: [vooruit, omhoog] vanaf rust; knik (voorover), draai (erbij, naar de kijker) en scheef van de kop; bek: hoe ver zijn snavel open is (0 tot 3);
## dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; voetd en voetv: [vooruit, omhoog, tenen omhoog]; staart: [omhoog, opzij]; stand: "zit" op de grond; bol: adem; zwaai: zijn zak slingert [vooruit, opzij];
## post: 0 niets, 1 in zijn zak, 2 vliegt eruit; pet: hoe ver hij losraakt; brief: hij houdt er een vast.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "dicht": [], "ver": [], "til": 0.0,
	"voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "staart": [0.5, 0.0], "stand": "op", "bol": 0.0, "zwaai": [0.0, 0.0], "post": 1, "pet": 0.0, "petknik": 0.0, "brief": 0}
const HOOG := [-0.45, 1.25, 0.50]
const WIJD := [-0.15, 0.25, 1.0]
const DOE := {
	"kijk": {"kop": [-0.6, 1.0], "scheef": -0.16, "draai": -0.10, "knik": -0.10, "zwaai": [0.3, 0.3]},
	"praatA": {"kop": [-0.2, 0.8], "knik": -0.16, "bek": 1.5, "ver": [0.45, 0.20, 1.0], "staart": [0.7, 0.2], "zwaai": [0.4, 0.0]},
	"praatB": {"kop": [0.0, -0.2], "knik": 0.02, "bek": 0.35, "ver": [0.45, -0.20, 1.0]},
	"blijA": {"dicht": [-0.25, -0.15, 1.0], "ver": [0.0, 0.0, 1.0], "bek": 1.0, "scheef": 0.10, "rol": 0.06, "staart": [1.0, -0.5], "zwaai": [0.0, 0.5]},
	"blijB": {"op": 1.3, "dicht": [-0.25, 0.35, 1.0], "ver": [0.0, 0.50, 1.0], "bek": 1.0, "scheef": -0.10, "rol": -0.06, "kop": [0.0, 0.7], "staart": [1.0, 0.5], "zwaai": [0.0, -0.5], "voetd": [0.0, 0.0, -0.3], "voetv": [0.0, 0.0, -0.3]},
	"juichA": {"op": 4.2, "dicht": HOOG, "ver": [0.22, 1.0, 0.85], "bek": 2.0, "kop": [-0.6, 1.0], "knik": -0.34, "voetd": [-0.8, 0.0, -0.5], "voetv": [1.0, 0.4, -0.5], "staart": [0.4, 0.0], "zwaai": [0.6, 0.0], "pet": 1.6},
	"juichB": {"dicht": WIJD, "ver": WIJD, "bek": 1.2, "knik": -0.14, "kop": [0.0, 0.3], "staart": [1.0, 0.0], "zwaai": [-0.4, 0.0]},
	"schrikA": {"op": 3.2, "helt": -0.16, "kop": [-1.8, 2.0], "knik": -0.10, "dicht": [-0.3, 0.75, 1.0], "ver": [0.1, 0.75, 1.0], "bek": 1.8, "voetd": [1.6, 0.0, 0.5], "voetv": [0.2, 0.8, 0.5], "staart": [1.3, 0.0], "pet": 3.0, "zwaai": [0.8, 0.0]},
	"schrikB": {"helt": -0.12, "kop": [-1.6, 1.0], "dicht": [-0.3, -0.05, 1.0], "ver": [0.1, 0.05, 1.0], "bek": 1.1, "staart": [1.2, 0.0], "voetd": [0.6, 0.0, 0.0], "pet": 0.8, "zwaai": [-0.3, 0.0]},
	"sip": {"laag": 0.6, "helt": 0.05, "kop": [1.4, -3.0], "knik": 0.26, "draai": 0.06, "staart": [-0.4, 0.0], "til": -0.3, "petknik": -0.06},
	"wijs": {"helt": 0.03, "kop": [-0.4, 0.5], "ver": [0.62, 0.34, 1.0], "draai": 0.10},
	"wuifA": {"ver": [0.10, 1.0, 0.85], "rol": 0.06, "scheef": 0.08, "bek": 0.8},
	"wuifB": {"ver": [0.55, 0.60, 0.95], "rol": 0.03, "scheef": 0.04, "bek": 0.8},
	"zit": {"stand": "zit", "kop": [-0.4, 0.0], "knik": 0.06},
	"loopA": {"rol": 0.13, "kop": [0.8, -0.3], "scheef": -0.05, "voetv": [2.8, 1.1, 0.4], "voetd": [-1.6, 0.0, -0.15], "staart": [0.5, -0.5], "zwaai": [-0.3, 0.9]},
	"loopM": {"op": 0.5, "kop": [0.1, 0.4], "voetd": [0.5, 1.1, -0.2]},
	"loopB": {"rol": -0.13, "kop": [0.8, -0.3], "scheef": 0.05, "voetd": [2.4, 1.0, 0.4], "voetv": [-1.6, 0.0, -0.15], "staart": [0.5, 0.5], "zwaai": [-0.3, -0.9]},
	"hap1": {"helt": 0.30, "kop": [0.6, -5.4], "knik": 0.16, "bek": 1.9, "staart": [0.9, -0.3], "zwaai": [0.3, 0.0]},
	"hap2": {"helt": 0.10, "kop": [-0.8, 1.2], "knik": -0.50, "bek": 0.5, "staart": [0.6, 0.3], "zwaai": [-0.9, 0.0]},
	"slaaptA": {"stand": "zit", "kop": [0.6, -4.6], "knik": 0.10, "draai": 0.10, "scheef": 0.10, "staart": [0.1, 0.0], "petknik": 0.10, "pet": -0.3},
	"slaaptB": {"stand": "zit", "kop": [0.6, -4.1], "knik": 0.06, "draai": 0.10, "scheef": 0.10, "staart": [0.2, 0.0], "petknik": 0.10, "pet": -0.3, "bol": 0.6},
	"gaaptA": {"kop": [-1.4, 0.8], "knik": -0.40, "bek": 1.7, "helt": -0.06, "dicht": [-0.5, -0.5, 0.9], "ver": [-0.1, -0.4, 1.0], "zwaai": [0.3, 0.0]},
	"gaaptB": {"kop": [-2.2, 1.4], "knik": -0.62, "bek": 3.0, "helt": -0.10, "dicht": [-0.4, 0.30, 1.0], "ver": [0.0, 0.40, 1.0], "zwaai": [0.6, 0.0], "post": 2, "pet": 0.8, "petknik": -0.2},
	"vliegA": {"stand": "lucht", "op": 7.0, "helt": 0.36, "kop": [0.4, -4.4], "knik": -0.02, "dicht": [-0.14, 0.95, 1.0], "ver": [-0.10, 0.95, 1.0], "staart": [-0.10, 0.0], "zwaai": [-0.5, 0.0], "pet": -0.2, "petknik": -0.10},
	"vliegM": {"stand": "lucht", "op": 7.8, "helt": 0.36, "kop": [0.4, -4.2], "knik": -0.02, "dicht": [-0.18, 0.14, 1.0], "ver": [-0.14, 0.14, 1.0], "staart": [-0.06, 0.0], "zwaai": [-0.2, 0.0], "pet": -0.2, "petknik": -0.10},
	"vliegB": {"stand": "lucht", "op": 8.8, "helt": 0.36, "kop": [0.4, -4.0], "knik": -0.04, "dicht": [-0.10, -0.46, 1.0], "ver": [-0.06, -0.46, 1.0], "staart": [-0.02, 0.0], "zwaai": [0.3, 0.0], "pet": -0.2, "petknik": -0.10},
	"landt": {"stand": "lucht", "op": 3.4, "helt": -0.24, "kop": [-0.8, 0.4], "knik": 0.10, "dicht": [-0.45, 0.80, 1.0], "ver": [-0.30, 0.80, 1.0], "staart": [0.9, 0.0], "zwaai": [0.9, 0.0], "voetd": [4.4, 1.0, 0.7], "voetv": [5.0, 1.6, 0.7], "pet": 0.6},
	"geeft": {"ver": [0.95, 0.20, 0.55], "brief": 1, "helt": 0.04, "knik": 0.05},
	"geeft_praatA": {"ver": [0.95, 0.20, 0.55], "brief": 1, "helt": 0.04, "bek": 1.5, "knik": -0.14, "kop": [-0.2, 0.8]},
	"geeft_praatB": {"ver": [0.95, 0.20, 0.55], "brief": 1, "helt": 0.04, "bek": 0.35},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#FFF5EA"), "d": Color("#6F7E9C"), "e": Color("#F2934A"), "l": Color("#FFFDF8"), "t": Color("#F6DCC8")},
		"loop": [1.1, 0.50, 1.8],
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"vliegA": {}, "vliegM": {}, "vliegB": {}, "landt": {}, "gaaptA": {"oog": 3}, "gaaptB": {"oog": 3}, "geeft": {}, "geeft_praatA": {}, "geeft_praatB": {}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB", "geeft", "geeft_praatA", "geeft_praatB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var zit: bool = s["stand"] == "zit"
	var drijft: bool = s["stand"] == "drijft"
	var heup := Vector3(-3.0, (8.6 if not zit else 5.4) - s["laag"] + s["op"] - (5.6 if drijft else 0.0), 0)
	var lijf := _stelsel(heup, float(s["helt"]) - 0.26, 0.16 if not achter else 0.0, s["rol"])
	if drijft: _kring(s)
	else: _poten(lijf, s)
	_romp(lijf, s)
	var kop: Vector3 = lijf * Vector3(3.0, 15.2, 0) + Vector3(2.0 + s["kop"][0], s["kop"][1], 0)
	_hals(lijf, kop)
	_kop(_stelsel(kop, s["knik"], (0.10 if not achter else -0.14) + s["draai"] * (1.0 if not achter else -1.0), s["scheef"]))
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
		if w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_T = lijf
	_wijs("rug", Vector3(-3.6, 6.4, 0))
	if s["post"] == 2: _vliegt(kop)
	_ruim.assign([Vector3(0, 36, 0), Vector3(14, 0, -8), Vector3(-10, 0, 8)])

## Rimpels om hem heen, als hij op het water ligt. Wat eronder zit tekent dier_rond.gd niet.
func _kring(s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var r := 11.0 + absf(float(s["rol"])) * 8.0
	for i in 28:
		if (i + int(absf(float(s["rol"])) * 40.0)) % 7 == 6: continue
		var a := TAU * i / 28.0
		var b := TAU * (i + 1) / 28.0
		_staf(Vector3(cos(a) * r - 2.2, 0.0, sin(a) * r * 0.80), Vector3(cos(b) * r - 2.2, 0.0, sin(b) * r * 0.80), 0.45, 0.45, Color("#D5F3F2"), "kring")

func _romp(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(0, 0, 0), Vector3(7.6, 6.0 + b, 6.4 + b * 0.5), C["b"], "lijf")
	_bol(Vector3(4.2, 1.4, 0), Vector3(4.8, 5.6 + b * 0.4, 5.6 + b * 0.4), C["b"], "lijf", 3.0)
	_bol(Vector3(-5.8, 1.4, 0), Vector3(3.8, 3.0, 3.8), C["b"], "lijf", 3.0)
	_kleur(Vector3(5.6, -3.8, 0), Vector3(6.0, 3.8, 4.8), C["t"], "lijf")
	for i in [-1, 1, 0]:                                                                     # een kort staartje
		var w := Vector3(-1.0, float(s["staart"][0]) - absf(i) * 0.30, float(s["staart"][1]) + i * 0.50).normalized()
		var l: float = 3.4 - absf(i) * 0.8
		_blad(Vector3(-8.0, 2.0, i * 1.0) + w * l * 0.62, w, Vector3(0, 0, 1), Vector3(l, 1.7 - absf(i) * 0.2, 1.0), C["l"], "staart", 0.5)

func _poten(t: Transform3D, s: Dictionary) -> void:
	var zit: bool = s["stand"] == "zit"
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(-0.6 + q[0], 0.9 + q[1] + s["op"] * 0.8, kant * 3.5)
		if zit: m = Vector3(4.4, 0.9, kant * 3.4)
		if s["stand"] == "lucht" and float(q[0]) == 0.0:                                     # zijn poten sleept hij achter zich aan
			_T = t
			_staf(Vector3(-3.6, -3.8, kant * 2.4), Vector3(-9.0, -4.6, kant * 2.6), 1.3, 1.1, C["e"], g)
			_T = t * _stelsel(Vector3(-9.6, -4.8, kant * 2.6), 2.9, 0.0, 0.0)
			_bol(Vector3(1.2, 0, 0), Vector3(2.7, 0.9, 2.0), C["e"], g, 0.5)
			for i in [-1, 0, 1]: _staf(Vector3(1.0, 0, i * 0.6), Vector3(3.4 - absf(i) * 0.5, 0.0, i * 1.7), 0.85, 0.75, C["e"], g, 0.5)
			continue
		_T = Transform3D.IDENTITY
		if not zit: _staf(t * Vector3(0.4, -4.2, kant * 2.8), m, 1.4, 1.2, C["e"], g)
		_T = _stelsel(m, -q[2], -0.16 * kant)
		_bol(Vector3(1.2, 0, 0), Vector3(2.7, 0.9, 2.1), C["e"], g, 0.5)
		for i in [-1, 0, 1]: _staf(Vector3(1.0, 0, i * 0.7), Vector3(3.6 - absf(i) * 0.5, -0.1, i * 2.0), 0.88, 0.8, C["e"], g, 0.5)
	_T = Transform3D.IDENTITY

## Een hals in een bocht: van zijn borst naar achteren, en weer naar voren onder zijn kop.
func _hals(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var a := t * Vector3(4.0, 3.4, 0)
	var e := kop + Vector3(-1.0, -1.6, 0)
	var l: Array = [a, a.lerp(e, 0.36) + Vector3(0.5, 0.4, 0), a.lerp(e, 0.72) + Vector3(-1.5, 0.0, 0), e]
	var vorig: Vector3 = l[0]
	for i in 8:
		var u := (i + 1.0) / 8.0 * 3.0
		var k := mini(int(u), 2)
		var w := (l[k] as Vector3).cubic_interpolate(l[k + 1], l[maxi(k - 1, 0)], l[mini(k + 2, 3)], u - k)
		_staf(vorig, w, lerpf(4.2, 2.7, i / 8.0), lerpf(4.2, 2.7, (i + 1) / 8.0), C["b"], "lijf", 1.6)
		vorig = w

# ------------------------------------------------------------------------------ vleugels (van eend.gd)

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = doet["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.35) * Basis(Vector3.BACK, 0.10), Vector3(1.2, 1.0, kant * (6.0 + til * 0.4)))
	_blad(Vector3(-5.8, -1.2, 0.0), Vector3(-1, 0.10, -kant * 0.08), Vector3(0, 1, 0), Vector3(3.9, 1.7, 0.9), C["d"], g + "b")
	_blad(Vector3(-2.6, 0.0, kant * 0.4), Vector3(-1, 0.06, 0), Vector3(0, 1, kant * 0.12), Vector3(5.2, 3.5, 1.6), C["l"], g)
	_kleur(Vector3(-6.4, -0.4, kant * 1.2), Vector3(2.6, 3.4, 2.4), C["d"], g)
	_kleur(Vector3(-2.0, -3.0, kant * 1.2), Vector3(4.4, 1.1, 2.4), C["t"], g)

## Open: de arm langs `w`, en drie donkere slagpennen in een waaier aan het eind.
func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	if kant > 0.0 and w.y > 0.5: w.y *= 1.9                                                # aan deze kant kijk je erbovenop: pas dan zie je hem omhoog gaan
	if achter and kant > 0.0 and w.y > 0.3: w.x = maxf(w.x, 0.55)                          # van achteren wijst hij anders recht naar ons toe: dan zie je alleen een streepje
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if achter or w.y > 0.7 else 0.30, 0.0)
	if absf(w.x) > 0.6: naar = Vector3(0, -1, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var kijker := (Vector3(1, 1, 1) if not achter else Vector3(-1, 1, 1)).normalized()
	if absf(w.cross(naar).dot(kijker)) < 0.62:                                               # anders zie je hem op zijn smalst
		naar = kijker.cross(w).normalized()
		if naar.y > 0.0: naar = -naar
	var m := Vector3(1.8, 2.8, kant * 4.9)
	var g_ := 1.42 if doet["stand"] == "lucht" else 1.0                                     # in de lucht zie je pas hoe groot zijn vleugels zijn
	for i in [2, 1, 0]:
		var h: float = [0.05, 0.50, 0.98][i]
		var v := w * cos(h) + naar * sin(h)
		var l: float = [3.6, 3.6, 3.2][i] * g_
		_blad(m + w * (7.0 - i * 1.5) * g_ + v * l * 0.75, v, naar * cos(h) - w * sin(h), Vector3(l, 1.75 * sqrt(g_), 0.8), C["d"], g + "veer", 0.3)
	_blad(m + w * 4.2 * g_ + naar * 0.7, w, naar, Vector3(5.6 * g_, 3.2 * sqrt(g_), 1.4), C["l"], g)
	if doet["brief"] and (kant < 0.0) != achter:
		_wijs("brief", m + w * 11.6 + Vector3(0.8, 1.6, 0))
		_envelop(t * (m + w * 11.6 + Vector3(0.8, 1.6, 0)), Vector3(-0.6, PI * 0.25 if not achter else -PI * 0.25, 0.12), 1.45)

# ------------------------------------------------------------------------------ de kop, de snavel en de post

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 0.2, 0), Vector3(4.9, 4.8, 4.9), C["b"], "kop")
	_bol(Vector3(1.0, -1.2, 0), Vector3(4.4, 3.6, 4.5), C["b"], "kop", 1.5)
	_kleur(Vector3(4.6, 0.2, 0.4), Vector3(3.0, 3.2, 5.4), C["t"], "kop")                          # de kale huid om zijn ogen
	_snavel(t)
	_pet(t)
	_T = t
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("oog_ver", Vector3(4.5, 1.0, -2.2))
	_wijs("oog", Vector3(3.5, 1.0, 3.6))
	_wijs("blos", Vector3(2.0, -1.7, 4.5))

func _snavel(t: Transform3D) -> void:
	var s := doet
	var open_: float = s["bek"]
	var vol: float = 1.0 if s["post"] == 1 else (0.72 if s["post"] == 2 else 0.5)
	# de onderkant: twee randen die naar de punt toe lopen, en de zak ertussen
	var onder := t * _stelsel(Vector3(3.0, -2.6, 0), 0.16 + open_ * 0.24)
	_T = onder
	for kant: float in [-1.0, 1.0]: _staf(Vector3(-0.2, 0.3, kant * 3.3), Vector3(6.0, 0.4, kant * 2.9), 0.80, 0.80, ZAK_D, "rand"); _staf(Vector3(6.0, 0.4, kant * 2.9), Vector3(13.0, 0.5, kant * 0.6), 0.80, 0.60, ZAK_D, "rand")
	_T = onder * Transform3D(Basis(Vector3.RIGHT, -float(s["zwaai"][1]) * 0.24) * Basis(Vector3.BACK, float(s["zwaai"][0]) * 0.16), Vector3.ZERO)
	_bol(Vector3(4.6, -3.1 * vol, 0), Vector3(5.4, 4.8 * vol + 0.4, 4.0), ZAK, "zak")
	_bol(Vector3(8.6, -1.7 * vol, 0), Vector3(4.6, 3.0 * vol + 0.4, 2.7), ZAK, "zak", 2.4)
	_bol(Vector3(0.0, -1.2, 0), Vector3(3.0, 2.9, 3.1), ZAK, "zak", 1.5)
	for i in 2: _kleur(Vector3(4.2 + i * 3.0, -2.6 * vol, 3.6 - i * 0.8), Vector3(0.45, 3.4 * vol, 1.8), ZAK_D, "zak", Vector3(0, 0, 0.14 + i * 0.12))      # plooien
	if open_ > 0.6: _kleur(Vector3(5.0, 0.9, 0), Vector3(6.4, 1.3 + open_ * 0.2, 2.0), KEEL, "zak")
	_T = onder
	if s["post"] == 1: _post(onder)
	# de bovenkant: lang en plat, met een haakje aan de punt
	_T = t * _stelsel(Vector3(3.4, -1.0, 0), 0.16 - open_ * 0.11)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(-0.8, 0.0, kant * 2.0), Vector3(12.6, 0.1, kant * 0.35), 1.05, 0.62, C["e"], "boven", 0.8)      # plat, en smaller naar de punt
	_blad(Vector3(3.6, 0.1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(6.0, 1.9, 0.8), C["e"], "boven", 0.8)
	_kleur(Vector3(5.0, 1.0, 0), Vector3(7.0, 0.8, 0.42), (C["e"] as Color).lightened(0.28), "boven")                                       # de richel in het midden
	_staf(Vector3(12.4, 0.2, 0), Vector3(14.0, -1.0, 0), 0.85, 0.6, ROOD, "haak")
	_wijs("bek", Vector3(9.0, -0.6, 0))
	_wijs("gaatje", Vector3(4.2, 1.5, 0.6))

## De post: brieven die plat en dwars in zijn snavel liggen, en er aan beide kanten uitsteken. De kant die naar buiten steekt hangt een beetje.
func _post(t: Transform3D) -> void:
	var n := 0
	for q: Array in [[3.4, 1.0, 3.2, 0.24, 0.34], [8.2, 0.9, 2.0, -0.22, 0.30], [5.6, 1.7, -2.9, -0.16, -0.20]]:
		_T = t * Transform3D(Basis(Vector3.UP, q[3]) * Basis(Vector3.RIGHT, q[4]), Vector3(q[0], q[1], q[2]))
		var uit := signf(q[2])
		var g := "brief%d" % n
		_doos(Vector3.ZERO, Vector3(2.3, 0.36, 3.1), BRIEF, g, 0.2)
		for i in 4: _kleur(Vector3(-1.75 + i * 1.18, 0, uit * 2.85), Vector3(0.62, 1.2, 0.60), ROOD if i % 2 == 0 else BLAUW, g)
		n += 1

## Een envelop: wit, met een rood en blauw randje en een zegel.
func _vel(maat: float, g: String) -> void:
	_doos(Vector3.ZERO, Vector3(2.1, 1.75, 0.36) * maat, BRIEF, g, 0.2)
	for i in 4: _kleur(Vector3((-1.8 + i * 1.2) * maat, 1.65 * maat, 0), Vector3(0.62, 0.42, 1.2) * maat, ROOD if i % 2 == 0 else BLAUW, g)
	_kleur(Vector3(1.9, -0.2, 0) * maat, Vector3(0.35, 1.3, 1.2) * maat, BRIEF_D, g)

func _envelop(m: Vector3, hoek: Vector3, maat: float) -> void:
	_T = Transform3D(Basis.from_euler(hoek), m)
	_vel(maat, "los%d" % int(m.x * 10.0 + m.y))
	_T = Transform3D.IDENTITY

## Alles vliegt eruit.
func _vliegt(kop: Vector3) -> void:
	var y := PI * 0.25 if not achter else -PI * 0.25
	for q: Array in [[10.0, 9.4, 3.4, 0.5], [15.0, 5.4, -1.4, -0.4], [7.0, 13.4, -3.4, 0.2], [14.0, 12.4, 1.0, -0.7], [17.4, -0.6, 3.4, 0.9], [11.0, 11.0, -8.4, 0.9]]:
		_envelop(kop + Vector3(q[0], q[1], q[2]), Vector3(-0.6, y, q[3]), 1.3)

## Een blauwe pet met een klep, een donkere band en een gouden teken.
func _pet(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-1.1, 4.9 + float(doet["pet"]), -0.1), -0.24 + float(doet["petknik"]), 0.0, -0.05)
	_bus(Vector3(0, 0, 0), 1.0, 4.3, 4.5, PET_D, "band", 0.4)
	_bus(Vector3(-0.2, 1.9, 0), 1.1, 4.9, 5.5, PET, "pet", 1.0)
	_blad(Vector3(4.4, -0.7, 0), Vector3(1, -0.16, 0), Vector3(0, 0, 1), Vector3(2.3, 3.6, 0.65), PET_D, "klep")
	_wijs("teken", Vector3(4.6, 1.4, 0))

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["t"]
	var K := {"X": Ogen.OOG, "o": Color.WHITE, "w": Color.WHITE, "h": huid, "d": huid.darkened(0.12), "r": Color("#F7AE94"), "n": (C["e"] as Color).darkened(0.38), "b": huid.darkened(0.45), "y": GOUD, "Y": GOUD.darkened(0.22)}
	if oog != 4: _erop(img, z, "blos", ["rrr", "rrr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog == 2:
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "gaatje", ["nn"], K, o, spiegel)
	_rij(img, z, "teken", [".yy.", "yyyY", ".YY."], K, o, spiegel)

## {bek, rug}, en bij `geeft` ook brief: de brief in zijn vleugel. Per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		if rot == 0: for k: String in ["brief"]: if _punt.has(k): uit[k] = []
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
