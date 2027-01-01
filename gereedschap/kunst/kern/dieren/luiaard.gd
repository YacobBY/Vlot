# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## LUIAARD (Klopt): een eerlijke getuige die altijd bij vorige week begint. Heel lange armen, drie klauwen aan elke poot, een slaperige glimlach, bruingrijs met een groene zweem van mos. Hij is zo
## traag dat er een plantje op zijn hoofd groeit. Op zijn rug een klein rugzakje. Alles gaat traag: laat zijn beeldjes twee keer zo lang staan als bij een ander (TRAAG in schermen/wereld/dier.gd).
##   hangt (A en B)   dwars over iets heen (een traptree, een leuning), armen en benen naar beneden. Zijn voetpunt is dan het midden onder zijn buik: waar hij op ligt. Hij kan zo ook
##                    knipperen en praten: voor het spel is dat `luiaard@hangt`, een dier als elk ander (rust knipper kijk praat slaapt)
##   ligt (A en B)    languit op zijn buik, over een snoer gevallen: armen vooruit, en hij lacht nog steeds. Ook dit is een dier apart: `luiaard@ligt` (rust knipper praat)
## Een houding is een regel in DOE: alleen wat er anders is dan in STIL. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).

const Zet := preload("res://kern/dieren/_zet.gd")
const Geit := preload("res://kern/dieren/geit.gd")

const GEZICHT := Color("#EFE1CA")
const BAND := Color("#7A6252")                ## de donkere streep langs zijn ogen
const MOS := Color("#9FB06A")
const KLAUW := Color("#F4EAD2")
const TAS := Color("#D9735A")
const TAS_D := Color("#B65646")
const GESP := Color("#F2CB62")
const BLAD := Color("#86BE6C")
const LUCHT := 27.0                            ## als hij hangt is hij zoveel hoger gebouwd (onder de vloer tekent dier_rond.gd niets), en dan weer omlaag gezet

## heup, borst en kop; knik = voorover, draai = naar de kijker, scheef = opzij; ver en dicht: [elleboog, hand] van de arm die verder weg is en die aan jouw kant; voet: ver en dicht; oog: hoe ver zijn ogen
## open zijn komt uit de houding zelf (p.oog)
const STIL := {"soort": "op", "heup": Vector3(-1.4, 6.4, 0), "borst": Vector3(0.4, 13.4, 0), "kop": Vector3(3.2, 21.6, 0), "knik": -0.14, "draai": 0.16, "scheef": 0.07,
	"ver": [Vector3(1.6, 8.6, -9.4), Vector3(3.6, 2.8, -10.0)], "dicht": [Vector3(0.6, 8.6, 9.8), Vector3(1.6, 2.6, 10.8)], "voet": [Vector3(2.6, 0, -3.6), Vector3(2.6, 0, 3.6)]}
const DOE := {
	"kijk": {"draai": 0.46, "scheef": 0.17, "kop": Vector3(3.0, 22.0, 0.4), "knik": -0.20},
	"praatA": {"kop": Vector3(3.3, 22.1, 0), "knik": -0.20, "ver": [Vector3(3.4, 9.6, -8.6), Vector3(8.6, 9.0, -7.6)]}, "praatB": {"kop": Vector3(3.2, 21.4, 0), "knik": -0.12, "ver": [Vector3(3.2, 9.0, -8.6), Vector3(8.0, 7.2, -8.0)]},
	"blijA": {"scheef": 0.13, "knik": -0.22, "kop": Vector3(3.0, 21.9, 0.2), "ver": [Vector3(3.0, 9.6, -9.2), Vector3(5.6, 9.8, -13.4)], "dicht": [Vector3(1.0, 9.4, 9.6), Vector3(2.4, 9.4, 14.4)]},
	"blijB": {"scheef": -0.03, "knik": -0.22, "kop": Vector3(3.0, 22.3, -0.2), "ver": [Vector3(3.0, 10.4, -9.4), Vector3(5.6, 12.6, -13.6)], "dicht": [Vector3(1.0, 10.2, 9.8), Vector3(2.4, 12.2, 14.6)]},
	"sip": {"kop": Vector3(4.8, 18.8, 0), "knik": 0.12, "scheef": 0.0, "borst": Vector3(1.2, 12.8, 0), "ver": [Vector3(2.6, 7.4, -8.2), Vector3(5.0, 1.6, -7.6)], "dicht": [Vector3(1.6, 7.4, 8.2), Vector3(3.8, 1.5, 8.2)]},
	"schrikA": {"kop": Vector3(1.8, 23.4, 0), "knik": -0.24, "scheef": 0.0, "borst": Vector3(-0.4, 14.6, 0), "heup": Vector3(-1.4, 7.2, 0), "ver": [Vector3(3.0, 14.0, -10.0), Vector3(6.4, 20.6, -11.0)], "dicht": [Vector3(1.0, 13.6, 10.4), Vector3(3.0, 20.0, 12.6)]},
	"schrikB": {"kop": Vector3(2.2, 22.8, 0), "knik": -0.20, "scheef": 0.0, "borst": Vector3(-0.2, 14.0, 0), "ver": [Vector3(3.2, 12.8, -10.0), Vector3(7.2, 18.4, -11.0)], "dicht": [Vector3(1.2, 12.4, 10.4), Vector3(3.6, 17.8, 12.8)]},
	"juichA": {"kop": Vector3(3.0, 21.8, 0), "knik": -0.26, "scheef": 0.06, "ver": [Vector3(2.6, 21.6, -10.6), Vector3(3.6, 30.6, -11.6)], "dicht": [Vector3(0.6, 21.0, 11.0), Vector3(0.8, 30.0, 12.6)]},
	"juichB": {"kop": Vector3(3.0, 21.6, 0), "knik": -0.22, "scheef": -0.04, "ver": [Vector3(3.0, 19.6, -11.2), Vector3(5.4, 27.4, -14.4)], "dicht": [Vector3(0.8, 19.0, 11.6), Vector3(1.6, 26.6, 15.4)]},
	"wijs": {"ver": [Vector3(6.4, 12.8, -8.0), Vector3(15.6, 15.0, -8.8)], "draai": 0.06, "scheef": 0.04},
	"wuifA": {"ver": [Vector3(3.4, 17.0, -10.8), Vector3(5.0, 26.4, -11.6)], "scheef": 0.12}, "wuifB": {"ver": [Vector3(3.4, 16.4, -11.0), Vector3(7.4, 24.6, -15.4)], "scheef": 0.03},
	"loopA": {"voet": [Vector3(5.6, 0.8, -3.8), Vector3(-1.2, 0, 3.8)], "ver": [Vector3(0.0, 8.4, -8.8), Vector3(0.2, 2.6, -8.6)], "dicht": [Vector3(3.2, 8.6, 9.0), Vector3(8.2, 3.6, 8.4)], "scheef": 0.13, "kop": Vector3(4.2, 20.8, 0.5), "borst": Vector3(1.2, 13.2, 0.3)},
	"loopM": {"voet": [Vector3(2.4, 1.6, -3.8), Vector3(1.8, 0, 3.8)], "kop": Vector3(3.6, 21.8, 0), "heup": Vector3(-1.4, 6.9, 0), "borst": Vector3(0.6, 13.9, 0)},
	"loopB": {"voet": [Vector3(-0.8, 0, -3.8), Vector3(5.4, 0.8, 3.8)], "ver": [Vector3(4.0, 8.6, -8.8), Vector3(9.4, 3.6, -7.6)], "dicht": [Vector3(-0.6, 8.2, 9.0), Vector3(-0.4, 2.4, 8.8)], "scheef": 0.0, "kop": Vector3(4.2, 20.8, -0.5), "borst": Vector3(1.2, 13.2, -0.3)},
	"hap1": {"ver": [Vector3(4.6, 10.6, -8.6), Vector3(10.0, 14.0, -5.0)], "blad": 1, "knik": -0.06}, "hap2": {"ver": [Vector3(5.0, 11.4, -8.4), Vector3(10.4, 17.0, -3.4)], "blad": 2, "knik": -0.10, "kop": Vector3(3.6, 21.6, 0)},
	"zit": {"soort": "zit", "heup": Vector3(-3.4, 5.2, 0), "borst": Vector3(-1.4, 12.2, 0), "kop": Vector3(1.6, 20.2, 0), "voet": [Vector3(8.0, 0, -7.0), Vector3(8.0, 0, 7.0)], "ver": [Vector3(1.0, 7.6, -9.6), Vector3(5.6, 8.4, -4.4)], "dicht": [Vector3(0.6, 7.4, 9.8), Vector3(5.8, 7.4, 4.4)]},
	"slaaptA": {"soort": "zit", "heup": Vector3(-3.0, 5.2, 0), "borst": Vector3(-0.2, 11.6, 0), "kop": Vector3(5.4, 15.4, 0.4), "knik": 0.24, "scheef": 0.14, "voet": [Vector3(6.4, 0, -5.4), Vector3(6.0, 0, 5.6)], "ver": [Vector3(5.0, 7.0, -8.2), Vector3(10.0, 6.4, -2.4)], "dicht": [Vector3(4.0, 6.8, 8.8), Vector3(10.0, 6.0, 3.6)]},
	"slaaptB": {"soort": "zit", "heup": Vector3(-3.0, 5.3, 0), "borst": Vector3(-0.3, 12.2, 0), "kop": Vector3(5.2, 16.1, 0.4), "knik": 0.21, "scheef": 0.14, "voet": [Vector3(6.4, 0, -5.4), Vector3(6.0, 0, 5.6)], "ver": [Vector3(5.0, 7.2, -8.3), Vector3(10.0, 6.6, -2.4)], "dicht": [Vector3(4.0, 7.0, 8.9), Vector3(10.0, 6.2, 3.6)]},
}
const HANGT := ["hangtA", "hangtB", "hangt_knipper", "hangt_kijk", "hangt_praatA", "hangt_praatB", "hangt_slaaptA", "hangt_slaaptB"]

const LIGT := ["ligtA", "ligtB", "ligt_knipper", "ligt_praatA", "ligt_praatB"]

var S := {}
var _kassen := {}
var _gezien := {}

func _init() -> void: groot = 0.98

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#AE9F8F"), "d": Color("#8A7A6A"), "e": Color("#D9A893"), "l": Color("#D8CBB6"), "t": KLAUW},
		"loop": [0.42, 0.22, 0.5],
		"staat": "twee",
		"huid": BAND,
		"plek": "praatplein",
		"eigen": {"hangtA": {}, "hangtB": {}, "hangt_knipper": {"oog": 3}, "hangt_kijk": {"oog": 0}, "hangt_praatA": {"mond": 3}, "hangt_praatB": {}, "hangt_slaaptA": {"oog": 3}, "hangt_slaaptB": {"oog": 3},
			"ligtA": {}, "ligtB": {}, "ligt_knipper": {"oog": 3}, "ligt_praatA": {"mond": 3}, "ligt_praatB": {}},
		"ook": {"ligt": "ligtA", "luiaard@ligt/rust": "ligtA", "luiaard@ligt/knipper": "ligt_knipper", "luiaard@ligt/praatA": "ligt_praatA", "luiaard@ligt/praatB": "ligt_praatB", "luiaard@ligt/praat": "ligt_praatA",
			"hangt": "hangtA", "luiaard@hangt/rust": "hangtA", "luiaard@hangt/knipper": "hangt_knipper", "luiaard@hangt/kijk": "hangt_kijk", "luiaard@hangt/praatA": "hangt_praatA", "luiaard@hangt/praatB": "hangt_praatB",
			"luiaard@hangt/praat": "hangt_praatA", "luiaard@hangt/slaaptA": "hangt_slaaptA", "luiaard@hangt/slaaptB": "hangt_slaaptB", "luiaard@hangt/slaapt": "hangt_slaaptA", "luiaard@hangt/kwispelA": "hangtA", "luiaard@hangt/kwispelB": "hangtB"},
	}

# ------------------------------------------------------------------------------ de motor

func plaat(naam: String, rot: int) -> Art.Plaat:
	if naam in HANGT:
		var pl := super(naam, [0, 0, 3, 3][rot])            # waar hij op hangt draait ook niet mee
		return Art.Plaat.new(pl.img, pl.dx, pl.dy + _laag())
	return super(naam + ("~" if rot in [1, 2] else ""), rot)

func _laag() -> int: return roundi(LUCHT * 2.0 * SY)

func houding(naam: String) -> Dictionary:
	var kort := naam.trim_suffix("~")
	return super(kort).merged({"naam": kort, "achter": naam.ends_with("~")}, true)

func _bouw(naam: String) -> Dictionary:
	if not _kassen.has(naam):
		if _kassen.size() > 3: _kassen.clear()
		_kas = ["", {}]
		super(naam)
		_kassen[naam] = [_kas, p, _punt, S]
	_kas = _kassen[naam][0]
	p = _kassen[naam][1]
	_punt = _kassen[naam][2]
	S = _kassen[naam][3]
	return _kas[1]

func kanten(naam: String) -> Array: return [0] if naam in HANGT else [0, 1]

func _kijk(zicht: int) -> Dictionary:
	if _gezien.is_empty(): _gezien = Geit.vooruit(self)      # vooraf, op een paar kernen tegelijk
	var k := Geit.sleutel(self, zicht)
	if not _gezien.has(k): _gezien[k] = super(zicht)
	return _gezien[k]

func ankerpunten(naam: String) -> Dictionary:
	var uit := {}
	for rot in 4:
		var zicht := 1 if rot in [1, 2] and not naam in HANGT else 0
		_bouw(naam + ("~" if zicht == 1 else ""))
		for w: String in ["bek", "rug"]:
			var q := _naar(_punt[w], zicht)
			uit.get_or_add(w, []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y) + (_laag() if naam in HANGT else 0)])
	return uit

func model() -> void:
	var naam: String = p["naam"]
	if naam in HANGT:
		_hangend(naam)
		return
	if naam in LIGT:
		_languit(naam)
		return
	S = STIL.merged(DOE.get(naam, {}), true)
	if p["achter"]: S["draai"] = -0.10
	_lijf(S["heup"], S["borst"])
	_rugzak(_stelsel(S["borst"], -(PI * 0.5 - atan2((S["borst"] as Vector3).y - (S["heup"] as Vector3).y, (S["borst"] as Vector3).x - (S["heup"] as Vector3).x))))
	for i in 2:
		_been(i)
		var a: Array = S["ver"] if i == 0 else S["dicht"]
		_arm(i, (S["borst"] as Vector3) + Vector3(0.6, 2.0, -4.4 if i == 0 else 4.4), a[0], a[1])
	_kop(_stelsel(S["kop"], S["knik"], S["draai"], S["scheef"]))
	_T = Transform3D.IDENTITY
	if S.has("blad") and not p["achter"]: _blaadje((S["ver"][1] as Vector3) + Vector3(1.6, 1.6, 1.2), 1.0 if S["blad"] == 1 else 0.6)
	Zet.om(self, Transform3D(Basis(Vector3.UP, 0.10 if p["achter"] else -0.32), Vector3.ZERO))      # een beetje naar je toe: dan zie je zijn buik, en de banden van zijn rugzak

# ------------------------------------------------------------------------------ het lijf

func _lijf(h: Vector3, b: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var k: Color = C["b"]
	_bol(h + Vector3(0, 0.4, 0), Vector3(5.6, 5.6, 6.2), k, "lijf")
	_bol(b, Vector3(4.4, 5.4, 5.2), k, "lijf", 4.0)
	_staf(b + Vector3(0.4, 2.0, 0), (S["kop"] as Vector3) + Vector3(-1.6, -2.6, 0), 3.8, 3.6, k, "lijf", 2.0)
	_kleur(h.lerp(b, 0.45) + Vector3(5.2, 0, 0), Vector3(3.6, 7.0, 4.0), C["l"], "lijf")                 # lichte buik
	_mos("lijf", b + Vector3(-2.6, 3.4, 2.6), Vector3(3.4, 2.8, 3.4))
	_mos("lijf", b + Vector3(-3.0, 3.0, -2.8), Vector3(3.2, 2.6, 3.2))
	_mos("lijf", h + Vector3(-3.6, 3.0, 3.4), Vector3(3.2, 2.4, 3.0))
	_wijs("rug", b + Vector3(-4.4, 2.0, 0))

## Een zweem van mos: half groen, half vacht.
func _mos(g: String, m: Vector3, r: Vector3, hoek := Vector3.ZERO) -> void: _kleur(m, r, (C["b"] as Color).lerp(MOS, 0.55), g, hoek)

func _been(i: int) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var voet: Vector3 = S["voet"][i]
	var g := "been%d" % i
	var h: Vector3 = S["heup"] + Vector3(0.4, -1.2, kant * 3.2)
	if S["soort"] == "zit":
		_staf(h, voet + Vector3(-2.0, 2.4, 0), 3.2, 2.4, C["b"], g)
		_bol(voet + Vector3(-0.4, 2.4, 0), Vector3(1.9, 2.4, 2.2), C["d"], g, 0.5)
		_klauwen(voet + Vector3(0.2, 3.6, 0), Vector3(0.35, 1, 0), "klauwb%d" % i, 2.2)
		return
	_staf(h, voet + Vector3(-0.6, 2.2, 0), 3.0, 2.2, C["b"], g)
	_bol(voet + Vector3(0.4, 1.5, 0), Vector3(2.5, 1.7, 2.3), C["d"], g, 0.5)
	_klauwen(voet + Vector3(2.0, 1.0, 0), Vector3(1, -0.10, 0), "klauwb%d" % i, 2.0)

## Een lange arm, met slierten haar eraan.
func _arm(i: int, s: Vector3, e: Vector3, h: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var g := "arm%d" % i
	var r := (h - e).normalized()
	_staf(s, e, 2.7, 2.2, C["b"], g)
	_staf(e, h - r * 1.0, 2.2, 1.9, C["b"], g, 0.6)
	_bol(h - r * 0.4, Vector3(2.0, 2.0, 2.0), C["d"], g, 0.6)
	for f: float in [0.10, 0.50]:                          # slierten: recht naar beneden, hoe zijn arm ook staat
		var q := e.lerp(h, f)
		if absf(r.y) < 0.93 or r.y > 0.0: _staf(q + Vector3(0, -1.0, 0), q + Vector3(-0.4, -3.4, 0), 1.2, 0.25, C["b"], g, 0.6)
	_mos(g, s.lerp(e, 0.34) + Vector3(-0.6, 1.4, 0.6 if i == 1 else -0.6), Vector3(2.0, 3.0, 2.4))
	_klauwen(h + r * 1.0, r, "klauw%d" % i, 3.0)

## Drie klauwen naast elkaar.
func _klauwen(m: Vector3, r: Vector3, g: String, lang: float) -> void:
	r = r.normalized()
	var dwars := r.cross(Vector3(1, 1, 1)).normalized()       # naast elkaar, zoals je ze ziet
	for k in 3:
		var q := m + dwars * (k - 1) * 1.35
		_staf(q, q + r * lang + dwars * (k - 1) * 0.25, 0.78, 0.34, KLAUW, g)

func _rugzak(t: Transform3D) -> void:
	_T = t
	_doos(Vector3(-6.4, 0.2, 0), Vector3(2.5, 3.7, 3.5), TAS, "tas", 1.3)
	_kleur(Vector3(-6.4, 3.4, 0), Vector3(6, 2.2, 6), TAS_D, "tas")
	_bol(Vector3(-8.8, -1.4, 0), Vector3(0.9, 1.5, 2.1), TAS_D, "zakje")
	_wijs("gesp", Vector3(-9.0, 1.2, 0))
	# de banden over zijn schouders
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(2.0, 1.6, kant * 3.6), Vector3(5.0, 5.4, 0.72), TAS, "lijf", Vector3(kant * 0.10, 0, 0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var k: Color = C["b"]
	var mond := int(p["mond"])
	var open: float = {1: 0.4, 3: 1.2}.get(mond, 0.0)
	_bol(Vector3(-0.8, 1.2, 0), Vector3(5.8, 6.6, 7.0), k, "kop")
	_bol(Vector3(2.0, -0.6, 0), Vector3(4.5, 6.2, 6.4), GEZICHT, "kop", 0.8)                       # zijn platte gezicht
	_bol(Vector3(4.4, -2.6 - open * 0.5, 0), Vector3(2.8, 3.4 + open * 0.5, 4.6), GEZICHT, "kop", 1.2)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(4.6, 1.7, kant * 4.7), Vector3(3.8, 2.2, 3.4), BAND, "kop", Vector3(kant * 0.36, 0, 0))      # de donkere streep: van zijn oog schuin naar beneden
	# zijn haar: een pony als een bloempot
	if not p["achter"]: for q: Array in [[-4.7, 4.7, 2.3], [-1.6, 5.9, 2.3], [1.7, 5.7, 2.3], [4.8, 4.5, 2.3]]:
		_staf(Vector3(-1.2, 6.8, q[0] * 0.7), Vector3(3.0, 6.5, q[0]), q[2], 1.8, k, "pony", 0.9)
		_staf(Vector3(3.0, 6.5, q[0]), Vector3(4.3, q[1], q[0] * 1.10), 1.8, 0.5, k, "pony", 0.5)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(-1.2, 1.4, kant * 6.2), Vector3(0.2, -4.6, kant * 7.0), 2.1, 0.4, k, "wang%d" % kant)      # slierten langs zijn wangen
	_mos("kop", Vector3(-3.0, 5.6, 0), Vector3(3.8, 3.2, 5.4))
	_mos("pony", Vector3(-0.6, 8.4, 0.8), Vector3(3.4, 2.0, 4.8))
	_plantje()
	_wijs("neus", Vector3(7.2, 0.5, 0))
	_wijs("bek", Vector3(7.2, -2.3 - open * 0.3, 0))
	_wijs("wang", Vector3(5.2, -1.7, 5.0))
	_wijs("wang_ver", Vector3(5.2, -1.7, -5.0))
	_wijs("oog_ver", Vector3(5.7, 2.2, -3.8))
	_wijs("oog", Vector3(5.7, 2.2, 3.8))

## Zo stil zit hij, dat er iets op zijn hoofd groeit: twee blaadjes.
func _plantje() -> void:
	var m := Vector3(-1.0, 8.2, -0.6)
	_staf(m, m + Vector3(0, 2.6, 0.1), 0.45, 0.4, BLAD.darkened(0.14), "steel")
	for kant: float in [-1.0, 1.0]: _blad(m + Vector3(0.2, 3.5, kant * 1.7), Vector3(0.1, 0.55, kant), Vector3(1, 0.3, 0), Vector3(2.0, 1.1, 0.5), BLAD if kant > 0.0 else BLAD.lightened(0.12), "blad%d" % kant)

func _blaadje(m: Vector3, f: float) -> void:
	_staf(m + Vector3(-1.0, -1.4, 0), m, 0.5, 0.5, BLAD.darkened(0.2), "hapsteel")
	_blad(m + Vector3(0.4, 1.8 * f, 0), Vector3(0.15, 1, -0.1), Vector3(0.7, 0, -0.7), Vector3(2.9 * f, 1.9, 0.6), BLAD, "hapblad")

# ------------------------------------------------------------------------------ hangt

## Dwars over iets heen, van opzij: links zijn benen, rechts zijn kop en zijn armen. Hij kijkt je aan.
func _hangend(naam: String) -> void:
	var b := 1.0 if naam in ["hangtB", "hangt_praatB", "hangt_slaaptB"] else 0.0
	var slaapt := naam.begins_with("hangt_slaapt")
	S = {"soort": "hangt"}
	var L := Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0, LUCHT, 0))      # x is nu naar rechts op het beeld
	var P := func(x: float, y: float, z: float) -> Vector3: return L * Vector3(x, y, z)
	_T = Transform3D.IDENTITY
	var k: Color = C["b"]
	# zijn rug is een boog over de rand
	var l := [P.call(-9.0, 1.2, 0), P.call(-5.0, 4.6, 0), P.call(1.0, 5.4 + b * 0.3, 0), P.call(7.0, 3.6, 0)]
	for i in 3: _staf(l[i], l[i + 1], [4.8, 5.0, 4.8][i], [5.0, 4.8, 4.2][i], k, "lijf", 1.5)
	_wijs("rug", P.call(0, 10, 0))
	for q: Array in [[-6.0, 8.4, 2.0], [0.0, 9.6, 2.4], [5.0, 8.0, 2.0]]: _mos("lijf", P.call(q[0], q[1], 1.6), Vector3(4.0, q[2], 4.4))
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		var zwaai := (0.9 if i == 0 else -0.7) * (b * 2.0 - 1.0)
		# benen links, armen rechts: die hangen twee keer zo laag
		var g := "been%d" % i
		var knie: Vector3 = P.call(-12.0 - i * 0.6, -3.6, kant * 3.0)
		var voet: Vector3 = P.call(-12.6 - i * 1.2 + zwaai * 0.5, -9.6 - i * 0.8, kant * 3.2)
		_staf(l[0] + (P.call(0, 0, kant * 2.4) - L.origin), knie, 3.2, 2.5, k, g)
		_staf(knie, voet, 2.5, 2.1, k, g, 0.6)
		_bol(voet, Vector3(2.1, 2.1, 2.1), C["d"], g, 0.5)
		_klauwen(voet + Vector3(0, -1.2, 0), Vector3(0.1, -1, 0), "klauwb%d" % i, 2.4)
		var s: Vector3 = P.call(4.4, 2.6, kant * 3.8)
		var e: Vector3 = P.call(2.4 + i * 3.4 + zwaai * 0.4, -7.4, kant * 4.2)
		var h: Vector3 = P.call(1.6 + i * 4.8 + zwaai * 1.3, -18.0 - i * 0.8, kant * 4.2)
		_arm(i, s, e, h)
	# het rugzakje is opzij gezakt
	_T = L * Transform3D(Basis(Vector3.BACK, 1.25) * Basis(Vector3.RIGHT, 0.5), Vector3(-1.4, 4.2, 1.6))
	_doos(Vector3(6.2, 0.2, 0), Vector3(2.4, 3.7, 3.5), TAS, "tas", 1.3)
	_kleur(Vector3(6.2, 3.4, 0), Vector3(6, 2.2, 6), TAS_D, "tas")
	_bol(Vector3(8.4, -1.4, 0), Vector3(0.9, 1.5, 2.1), TAS_D, "zakje")
	_wijs("gesp", Vector3(8.8, 1.2, 0))
	_T = Transform3D.IDENTITY
	var praat := 0.5 if naam == "hangt_praatA" else 0.0
	var kop: Vector3 = P.call(15.0, 4.0 + praat + (0.3 * b if slaapt else 0.0), 4.4)
	_kop(_stelsel(kop, -0.10 if not slaapt else 0.06, 0.70 if naam != "hangt_kijk" else 0.40, 0.26 if naam != "hangt_kijk" else 0.10))
	for q: Vector3 in [P.call(0, -24, 0), P.call(0, 16, 0)]: _ruim.append(q)

## Languit op zijn buik. Zijn armen liggen voor hem, zijn kin rust op de grond, en zijn rugzakje zit nog waar het zat.
func _languit(naam: String) -> void:
	var b := 0.5 if naam in ["ligtB", "ligt_praatA"] else 0.0
	S = {"soort": "ligt", "kop": Vector3(8.0, 7.2, 0)}
	_T = Transform3D.IDENTITY
	var k: Color = C["b"]
	_staf(Vector3(-9.0, 4.0, 0), Vector3(-1.0, 4.4 + b * 0.4, 0), 4.6, 4.4, k, "lijf")
	_staf(Vector3(-1.0, 4.4 + b * 0.4, 0), Vector3(5.0, 4.6, 0), 4.4, 3.8, k, "lijf", 1.5)
	_wijs("rug", Vector3(-2.0, 9, 0))
	_mos("lijf", Vector3(-7.0, 7.6, 1.4), Vector3(4.0, 2.4, 4.0))
	_mos("lijf", Vector3(3.0, 7.4, 2.0), Vector3(3.0, 2.2, 3.4))
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		var g := "been%d" % i
		_staf(Vector3(-10.0, 3.4, kant * 2.8), Vector3(-15.6, 2.4, kant * 4.6), 3.0, 2.3, k, g)
		_bol(Vector3(-16.8, 2.2, kant * 5.0), Vector3(2.0, 2.0, 2.0), C["d"], g, 0.5)
		_klauwen(Vector3(-17.8, 2.0, kant * 5.4), Vector3(-1, -0.1, kant * 0.3), "klauwb%d" % i, 2.2)
		_arm(i, Vector3(4.0, 4.0, kant * 4.2), Vector3(9.0, 2.6, kant * 9.0), Vector3(17.0, 2.1, kant * 8.0))
	_T = _stelsel(Vector3(-2.4, 9.6 + b * 0.4, 0), 0.0, 0.0, 0.0) * Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO)
	_doos(Vector3(-1.2, 0.2, 0), Vector3(2.4, 3.7, 3.5), TAS, "tas", 1.3)
	_kleur(Vector3(-1.2, 3.4, 0), Vector3(6, 2.2, 6), TAS_D, "tas")
	_bol(Vector3(-3.6, -1.4, 0), Vector3(0.9, 1.5, 2.1), TAS_D, "zakje")
	_wijs("gesp", Vector3(-3.8, 1.2, 0))
	_T = Transform3D.IDENTITY
	_kop(_stelsel(Vector3(9.6 if not p["achter"] else 8.4, 7.0 + b, 0), -0.20, 0.42 if not p["achter"] else -0.30, 0.10))

# ------------------------------------------------------------------------------ gezicht, in pixels

const X := Color("#3E302A")
## Zijn ogen gaan zelden verder open dan de helft.
const OGEN := {                       ## [dichtbij, ver]
	0: [[".......", "ddddddd", "ddddddd", "XXXXooX", "XXXXooX", "XXXXXXX", ".XXXXX."], ["......", "dddddd", "dddddd", "XXXooX", "XXXooX", "XXXXXX", ".XXXX."]],
	1: [[".......", ".XXXXX.", "XX...XX", "X.....X", "......."], ["......", ".XXXX.", "XX..XX", "X....X", "......"]],
	2: [[".......", "dddd...", "dddddd.", "XXXdddd", "XXXXooX", "XXXXXXX", ".XXXXX."], ["......", "..dddd", ".ddddd", "dddXXX", "XXooXX", "XXXXXX", ".XXXX."]],
	3: [[".......", ".......", ".......", "X.....X", "XX...XX", ".XXXXX."], ["......", "......", "......", "X....X", "XX..XX", ".XXXX."]],
	4: [[".wwwww.", "wwwwwww", "wwwXXww", "wwwXXww", "wwwwwww", "wwwwwww", ".wwwww."], [".wwww.", "wwwwww", "wwXXww", "wwXXww", "wwwwww", "wwwwww", ".wwww."]],
	-1: [[".......", "ddddddd", "ddddddd", "ddddddd", "XXXXooX", "XXXXXXX", ".XXXXX."], ["......", "dddddd", "dddddd", "dddddd", "XXXooX", "XXXXXX", ".XXXX."]],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": X, "o": Color.WHITE, "w": Color("#FFFDF4"), "d": BAND.lightened(0.10), "N": Color("#4E3B34"), "n": Color("#8B7265"), "m": Color("#8A6A58"), "M": MOND, "t": TONG, "p": Color("#EBB3A0"), "g": GESP}
	var oog := int(p["oog"])
	_rij(img, z, "oog_ver", OGEN.get(oog, OGEN[0])[1], K, o, spiegel)
	_rij(img, z, "oog", OGEN.get(oog, OGEN[0])[0], K, o, spiegel)
	for naam: String in ["wang_ver", "wang"]: _rij(img, z, naam, [".ppp.", "ppppp"], K, o, spiegel)
	var mond := int(p["mond"])
	# zijn mond lacht altijd een beetje, ook als hij slaapt
	var bek: Array = {1: ["m..........m", ".mmmmmmmmmm.", "..mMMMMMMm..", "...mttttm..."], 2: ["............", "...mmmmmm...", "..m......m.."], 3: ["m..........m", ".mmmmmmmmmm.", "..MMMMMMMM..", "..MMMMMMMM..", "...MttttM..."]}.get(mond, ["m..........m", ".mm......mm.", "...mmmmmm..."])
	if oog == 4: bek = ["..mm..", ".MMMM.", ".MMMM.", "..mm.."]
	_rij(img, z, "bek", bek, K, o, spiegel, Vector2i(0, 1))
	_rij(img, z, "neus", ["..NNN..", ".NnnNN.", "NNnNNNN", "NNNNNNN", ".NNNNN."], K, o, spiegel)
