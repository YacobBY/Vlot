# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## DRIE DWERGMUIZEN (voor alle spellen) op elkaars schouders in een lange jas. Ze doen alsof ze samen een deftige heer zijn: bolhoed, wandelstok, witte das, en een snor die niet van hem is.
## Je ziet het aan kleine dingen: er steekt een neusje tussen twee knopen door, er komt een staart onder zijn jas vandaan, en zijn mouwen zijn te lang.
##   wankelt (A en B)     de jas valt open en de hele toren zwaait: even zie je ze alle drie
##   fluistert (A en B)   de middelste steekt zijn kop tussen de knopen door en zegt voor; de bovenste houdt zijn hoofd schuin
##   kijk, praatA         twee oogjes in het donker tussen de knopen. wuifA en wuifB: hij licht zijn hoed
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
##   _as(h)       waar de toren is op hoogte h: zo leunt en buigt alles samen
##   _jas()       dicht, of open met de muizen ervoor;  _mouw()  een arm;  _kop()  de bovenste;  _muisje()  de andere twee

const JAS := Color("#96546B")
const JAS_D := Color("#6E3B50")
const VOER := Color("#55303F")
const GOUD := Color("#F2C255")
const DAS := Color("#FFFAF0")
const HOED := Color("#5D5470")
const HOED_D := Color("#463F58")
const SNOR := Color("#5E4238")
const POOT := Color("#F0B0A0")
const STOK := Color("#86593F")
const KAAS := Color("#F6CF5E")

const H0 := 9.4                    ## zo hoog zitten hun koppen
const H1 := 18.4
const H2 := 29.0

## [elleboog, hand, waar zijn stok heen wijst], vanaf zijn schouders, voor de arm aan jouw kant; aan de andere kant gespiegeld. Geen derde: de stok staat op de grond.
const ARM := {
	"hangt": [Vector3(0.6, -4.6, 7.0), Vector3(2.6, -9.2, 7.2)],
	"slap": [Vector3(0.8, -4.8, 6.4), Vector3(2.4, -10.0, 5.8)],
	"stok": [Vector3(1.4, -4.2, 7.4), Vector3(5.4, -6.2, 8.2)],
	"borst": [Vector3(2.8, -4.4, 6.8), Vector3(6.8, -4.4, 3.0)],
	"heup": [Vector3(-0.4, -4.0, 8.8), Vector3(3.2, -7.8, 6.2)],
	"wijst": [Vector3(3.4, -2.0, 7.2), Vector3(9.0, -1.0, 8.4), Vector3(1.0, 0.12, 0.10)],
	"hoed": [Vector3(1.0, 2.6, 9.4), Vector3(2.0, 9.6, 8.4)],
	"hoed2": [Vector3(1.0, 1.8, 9.6), Vector3(2.0, 8.0, 8.6)],
	"omhoog": [Vector3(0.6, 2.6, 8.8), Vector3(1.6, 9.0, 10.6), Vector3(0.1, 1.0, 0.5)],
	"opzijA": [Vector3(0.6, 0.6, 9.4), Vector3(1.4, 2.8, 14.6), Vector3(0.1, 0.6, 1.0)],
	"opzijB": [Vector3(0.6, -2.0, 9.2), Vector3(1.4, -3.6, 14.2), Vector3(0.1, -0.5, 1.0)],
	"mond": [Vector3(3.8, -1.8, 7.0), Vector3(7.2, 3.6, 4.0)],
	"schrikt": [Vector3(2.4, 0.4, 8.4), Vector3(5.0, 5.0, 9.0), Vector3(0.2, 0.9, 0.5)],
	"praat": [Vector3(3.0, -2.2, 7.4), Vector3(7.2, 0.8, 8.0)],
}
## rek: hoe hoog de toren is (1 = gewoon, 0.6 = in elkaar gezakt); leun: [vooruit, opzij] bovenaan; op: van de vloer; kop [vooruit, omhoog], knik, kijk, scheef; hoed: zoveel opgetild, hoeds: zo scheef;
## snor: 0 goed, 1 afgezakt; arm [dichtbij, ver]; stok: -1 in zijn verre hand, 1 in de andere, 0 nergens; gluur: 0 een neusje, 1 twee oogjes, 2 een hele kop tussen de knopen; open: de jas is open; voetd, voetv
const STIL := {"rek": 1.0, "leun": [0.0, 0.0], "op": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "hoed": 0.0, "hoeds": -0.10, "snor": 0.0, "arm": ["heup", "stok"], "stok": -1, "gluur": 0, "open": 0, "kaas": 0,
	"voetd": [0.0, 0.0], "voetv": [0.0, 0.0], "wijd": 0.0, "krul": 0.0}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.24, "scheef": 0.10, "kop": [0.0, 0.4], "gluur": 1, "krul": 1.0},
	"praatA": {"arm": ["praat", "stok"], "kop": [0.2, 0.5], "knik": -0.08, "gluur": 1}, "praatB": {"arm": ["borst", "stok"], "kop": [0.1, -0.2], "knik": 0.05, "krul": 0.6},
	"wijs": {"arm": ["heup", "wijst"], "leun": [0.8, -0.6]}, "wuifA": {"arm": ["stok", "hoed"], "stok": 1, "hoed": 5.6, "hoeds": 0.16, "scheef": 0.06, "knik": 0.06}, "wuifB": {"arm": ["stok", "hoed2"], "stok": 1, "hoed": 3.2, "hoeds": 0.06, "knik": 0.12},
	"blijA": {"arm": ["borst", "omhoog"], "leun": [0.0, 1.0], "scheef": 0.08, "krul": 1.0}, "blijB": {"arm": ["borst", "opzijA"], "leun": [0.0, -1.0], "scheef": -0.08, "op": 1.0, "hoed": 0.8, "gluur": 1},
	"juichA": {"arm": ["omhoog", "omhoog"], "op": 3.4, "rek": 1.06, "hoed": 3.6, "knik": -0.10, "voetd": [-1.0, 0.0], "voetv": [1.2, 0.4], "gluur": 1, "krul": 1.4}, "juichB": {"arm": ["opzijA", "omhoog"], "rek": 0.93, "wijd": 0.6, "hoed": 0.6, "gluur": 1},
	"schrikA": {"arm": ["schrikt", "schrikt"], "op": 2.4, "rek": 1.05, "hoed": 7.0, "hoeds": 0.20, "snor": 0.6, "gluur": 2, "krul": 1.6}, "schrikB": {"arm": ["schrikt", "schrikt"], "rek": 0.97, "hoed": 2.0, "snor": 0.9, "gluur": 1, "krul": 1.0},
	"sip": {"arm": ["slap", "stok"], "rek": 0.90, "leun": [1.4, 0.0], "kop": [0.8, -0.8], "knik": 0.24, "hoed": -0.5, "hoeds": 0.0, "snor": 0.35, "krul": -0.4},
	"zit": {"rek": 0.68, "wijd": 1.8, "arm": ["hangt", "stok"], "voetd": [4.0, 0.6], "voetv": [4.0, 0.6]},
	"slaaptA": {"rek": 0.62, "wijd": 2.2, "arm": ["borst", "slap"], "stok": 0, "kop": [0.8, -0.8], "knik": 0.30, "scheef": 0.12, "hoed": -0.7, "hoeds": 0.16, "snor": 0.4, "voetd": [4.0, 0.6], "voetv": [4.0, 0.6]},
	"slaaptB": {"rek": 0.645, "wijd": 2.4, "arm": ["borst", "slap"], "stok": 0, "kop": [0.7, -0.5], "knik": 0.26, "scheef": 0.12, "hoed": -0.7, "hoeds": 0.16, "snor": 0.4, "voetd": [4.0, 0.6], "voetv": [4.0, 0.6]},
	"hap1": {"arm": ["mond", "stok"], "kaas": 1, "knik": 0.05}, "hap2": {"arm": ["mond", "stok"], "kaas": 1, "knik": 0.16, "kop": [0.3, -0.4], "gluur": 1},
	"loopA": {"leun": [0.6, 1.2], "scheef": 0.06, "arm": ["hangt", "stok"], "voetv": [2.6, 0.8], "voetd": [-1.8, 0.0], "krul": 1.0}, "loopM": {"op": 0.5, "arm": ["hangt", "stok"], "leun": [0.5, 0.0], "voetd": [0.5, 0.9], "krul": 0.4}, "loopB": {"leun": [0.6, -1.2], "scheef": -0.06, "arm": ["hangt", "stok"], "voetd": [2.6, 0.8], "voetv": [-1.8, 0.0], "krul": -0.6, "gluur": 1},
	"wankeltA": {"open": 1, "rek": 1.13, "kop": [0.0, 1.8], "leun": [-0.4, 5.4], "scheef": 0.20, "arm": ["opzijB", "opzijA"], "hoed": 2.6, "hoeds": 0.34, "snor": 0.8, "voetd": [0.6, 0.0], "voetv": [-0.6, 1.2], "krul": 1.6},
	"wankeltB": {"open": 1, "rek": 1.13, "kop": [0.0, 1.8], "leun": [0.2, -5.4], "scheef": -0.20, "arm": ["opzijA", "opzijB"], "hoed": 2.0, "hoeds": -0.40, "snor": 1.0, "voetd": [-0.4, 1.2], "voetv": [0.6, 0.0], "krul": -0.8},
	"kwispelA": {"gluur": 1, "krul": 1.6}, "kwispelB": {"gluur": 0, "krul": -0.5},
	"fluistertA": {"gluur": 2, "knik": 0.14, "scheef": 0.16, "kop": [0.2, -0.4], "kijk": 0.20, "arm": ["heup", "stok"]}, "fluistertB": {"gluur": 2, "knik": 0.10, "scheef": 0.18, "kop": [0.2, -0.2], "kijk": 0.20, "arm": ["heup", "stok"], "krul": 0.8},
}

var s := {}
var achter := false
var _kasten := {}
var _rond := Transform3D.IDENTITY

func _init() -> void: groot = 0.98

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#DB9254"), "d": Color("#B5713F"), "e": Color("#F2A99B"), "l": Color("#FFF3E0"), "t": POOT},
		"loop": [0.8, 0.34, 1.6], "staat": "twee", "plek": "praatplein",
		"eigen": {"kwispelA": {}, "kwispelB": {}, "wankeltA": {"oog": 4, "mond": 4}, "wankeltB": {"oog": 4, "mond": 4}, "fluistertA": {"oog": -1}, "fluistertB": {"oog": -1}},
		"ook": {"wankelt": "wankeltA", "fluistert": "fluistertA"},
	}

func houding(naam: String) -> Dictionary: return super(naam).merged(STIL).merged(DOE.get(naam, {}), true).merged({"naam": naam}, true)

## Van voren en van achteren worden ze apart gebouwd; wat er al is blijft even bewaard, met waar de gezichten zitten.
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

## Waar het midden van de toren is op hoogte h: onderaan staat hij, bovenaan zwaait hij.
func _as(h: float) -> Vector3:
	var f := pow(clampf(h / H2, 0.0, 1.2), 1.5)
	return Vector3(s["leun"][0] * f, h * float(s["rek"]) + float(s["op"]) * (0.85 + 0.15 * f), s["leun"][1] * f)

func model() -> void:
	s = p
	_rond = Transform3D(Basis(Vector3.UP, -0.40 if not achter else 0.06), Vector3.ZERO)
	_T = _rond
	_voeten()
	if s["open"]: _open()
	else: _dicht()
	_T = _rond
	for i in 2: _mouw(ARM[s["arm"][i]], 1.0 if i == 0 else -1.0)
	_boord()
	var t := _rond * Transform3D(Basis.IDENTITY, _as(H2)) * _stelsel(Vector3(0.6 + s["kop"][0], s["kop"][1], 0), float(s["knik"]), (0.14 + s["kijk"]) if not achter else -0.26, float(s["scheef"]))
	_kop(t)
	_T = _rond
	_wijs("rug", _as(16.0) + Vector3(-5.6, 0, 0))
	for r: Vector3 in [Vector3(9, 46, -9), Vector3(-9, 46, 9), Vector3(12, 0, 14)]: _ruim.append(r)

# ------------------------------------------------------------------------------ de jas

func _dicht() -> void:
	var w: float = s["wijd"]
	var onder := _as(6.6)
	var half_ := 4.8 * float(s["rek"])
	_bus(Vector3(onder.x, onder.y + 0.4, onder.z), half_, 7.2 + w, 6.2 + w * 0.7, JAS, "jas", 0.9)
	_staf(_as(9.0), _as(15.0), 5.9 + w * 0.6, 5.3 + w * 0.2, JAS, "jas", 2.0)
	_staf(_as(15.0), _as(20.4), 5.2 + w * 0.2, 4.4, JAS, "jas", 2.0)
	_schouders()
	# de zoom, de sluiting en een paar plooien
	_kleur(Vector3(0, onder.y + 0.4 - half_ + 0.5, 0), Vector3(30, 0.75, 30), JAS_D, "jas")
	_kleur(_as(9.0) + Vector3(7, 0, 1.3), Vector3(7, 12.0 * float(s["rek"]), 0.36), JAS_D, "jas")
	for z: float in [-4.2, 4.6]: _kleur(_as(5.0) + Vector3(5, 0, z), Vector3(5, 4.6, 0.32), JAS_D, "jas")
	if achter: _kleur(_as(6.0) + Vector3(-7, 0, 0), Vector3(7, 8.0 * float(s["rek"]), 0.36), JAS_D, "jas")              # een split van achteren
	for i in 4:
		var h: float = [19.6, 15.8, 10.4, 6.4][i]
		var r: float = [4.9, 5.5, 6.4 + w * 0.6, 7.0 + w * 0.8][i]
		_wijs("knoop%d" % i, _as(h) + Vector3(r, 0, 0))
	_wijs("gat", _as(13.1) + Vector3(5.9 + w * 0.3, 0, 0))
	if int(s["gluur"]) == 2:
		_kleur(_as(12.6) + Vector3(5.6, 0, 0), Vector3(4.0, 5.0, 5.0), VOER, "jas")
		_muisje(Transform3D(Basis.IDENTITY, _as(12.8) + Vector3(4.6, 0.0, 0.0)) * _stelsel(Vector3.ZERO, 0.0, 0.10), "1", 0.98, false)

func _schouders() -> void:
	_bol(_as(20.6), Vector3(4.3, 3.0, 5.9), JAS, "jas", 2.0)

## Open: de jas hangt alleen nog aan de schouders, en waait uit als een cape: van buiten paars, van binnen donker. Ervoor staan ze alle drie.
func _open() -> void:
	var zw: float = signf(s["leun"][1])
	for laag in 2:
		for i in range(-2, 3):
			var boven := _as(20.6) + Vector3(-2.2 + laag * 1.3, 0, i * 1.7)
			var onder := _as(2.0) + Vector3(-3.4 + laag * 1.5, 1.2 + absf(i) * 0.9 + laag * 1.0, i * 4.3 - zw * 1.6)
			if achter: onder.x += laag * 1.0
			var langs := (boven - onder).normalized()
			_blad(boven.lerp(onder, 0.52), langs, Vector3(-0.15, 0, 1), Vector3(boven.distance_to(onder) * 0.56, 3.5 - laag * 0.5, 1.5 - laag * 0.5), JAS if laag == 0 else VOER, ("jas" if laag == 0 else "voer%d" % (absi(i) % 2)), 0.6)
	_bol(_as(20.6) + Vector3(-1.8, 1.0, 0), Vector3(2.8, 2.4, 5.8), JAS, "jas", 2.0)                # smalle schouders, achter de oren van de middelste langs
	_kleur(_as(20.6) + Vector3(2.4, -0.6, 0), Vector3(3.2, 3.4, 3.4), VOER, "jas")
	# de onderste en de middelste, met hun buikjes
	_muizenlijf(_as(3.6) + Vector3(1.2, 0, 0), "0", 4.4)
	_muisje(Transform3D(Basis.IDENTITY, _as(H0) + Vector3(2.0, 0, 0)) * _stelsel(Vector3.ZERO, 0.02, 0.10, -0.12 * zw), "0", 1.06, true)
	_muizenlijf(_as(13.9) + Vector3(0.8, 0, 0), "1", 3.5)
	_muisje(Transform3D(Basis.IDENTITY, _as(H1) + Vector3(2.4, -0.7, 0)) * _stelsel(Vector3.ZERO, -0.04, 0.10, 0.10 * zw), "1", 1.0, true)
	_muizenlijf(_as(22.8) + Vector3(0.6, 0, 0), "2", 3.1)

func _muizenlijf(m: Vector3, nr: String, r: float) -> void:
	var g := "lijf" + nr
	_bol(m, Vector3(r, r * 0.98, r * 1.06), C["b"], g)
	_kleur(m + Vector3(r * 0.8, -r * 0.1, 0), Vector3(r * 0.9, r * 0.86, r * 0.66), C["l"], g)
	for kant: float in [-1.0, 1.0]:                                                       # de onderste houdt de middelste bij zijn enkels vast; de middelste heeft zijn armen in de mouwen
		if nr != "0": continue
		var a := m + Vector3(r * 0.3, r * 0.5, kant * r * 0.95)
		_staf(a, a + Vector3(1.0, 2.6, kant * 0.9), 1.0, 0.85, C["b"], "pootje%s%d" % [nr, kant])
		_bol(a + Vector3(1.3, 3.3, kant * 0.9), Vector3.ONE * 1.05, POOT, "pootje%s%d" % [nr, kant], 0.2)
	if nr != "0": for kant: float in [-1.0, 1.0]: _bol(m + Vector3(r * 0.7, -r * 0.9, kant * r * 0.62), Vector3(1.8, 0.9, 1.1), POOT, "voetje%s%d" % [nr, kant])

## De boord, en de witte das.
func _boord() -> void:
	_T = _rond * Transform3D(Basis.IDENTITY, _as(23.3))
	_bol(Vector3(-0.2, -0.3, 0), Vector3(4.0, 1.7, 4.8), JAS_D, "boord")
	for kant: float in [-1.0, 1.0]: _blad(Vector3(3.2, -2.0, kant * 2.5), Vector3(0.25, -1, kant * 0.30), Vector3(0.3, 0.1, kant * -1.0), Vector3(3.0, 1.5, 0.7), JAS_D, "boord", 0.4)
	if s["open"]: return
	_bol(Vector3(3.3, -0.3, 0), Vector3(1.9, 1.9, 2.2), DAS, "das")
	_blad(Vector3(4.5, -2.5, 0.2), Vector3(0.15, -1, 0), Vector3(0, 0, 1), Vector3(2.0, 1.3, 0.7), DAS, "das", 0.5)

## Een mouw die te lang is, met een klein pootje eruit. Een van de twee heeft de wandelstok.
func _mouw(a: Array, kant: float) -> void:
	_T = _rond * Transform3D(Basis.IDENTITY, _as(20.6))
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "mouw%d" % kant
	_staf(Vector3(0.0, 0.0, 4.6) * sp, e, 2.5, 2.3, JAS, g)
	_staf(e, h, 2.3, 2.5, JAS, g, 0.8)
	_kleur(h + r * 1.3, Vector3.ONE * 2.9, JAS_D, g)
	var hand := h + r * 2.5
	_bol(hand, Vector3.ONE * 1.35, POOT, "hand%d" % kant)
	if s["kaas"] and kant > 0.0: _doos(hand + Vector3(1.0, 1.3, -0.4), Vector3(1.5, 1.1, 1.3), KAAS, "kaas", 0.4, Vector3(0, 0.4, 0.2))
	if int(s["stok"]) != int(kant): return
	var boven := hand + Vector3(0.3, 1.5, 0)
	var onder := Vector3(hand.x + 1.2, -(_T.origin.y) + 0.5, hand.z + kant * 0.6)
	if a.size() > 2:
		var w := ((a[2] as Vector3) * sp).normalized()
		boven = hand - w * 1.6
		onder = hand + w * 10.5
	_staf(boven, onder, 0.62, 0.50, STOK, "stok")
	_bol(boven, Vector3.ONE * 1.30, GOUD, "knop")
	_ruim.append(_T * onder)

## De voeten van de onderste, en zijn staart: die vergeten ze altijd.
func _voeten() -> void:
	for kant: float in [-1.0, 1.0]:
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var g := "voet%d" % kant
		var m := Vector3(4.2 + q[0], 1.1 + q[1] + s["op"] * 0.7, kant * 2.7)
		_bol(m, Vector3(3.0, 1.2, 1.9), POOT, g)
		for i in [-1, 0, 1]: _bol(m + Vector3(2.5, -0.1, i * 1.1), Vector3(1.0, 0.8, 0.7), POOT, g, 0.2)
	var w: float = s["krul"]
	var y: float = 1.1 + float(s["op"]) * 0.6
	var l: Array[Vector3] = [Vector3(-5.0, y + 0.6, 2.0), Vector3(-9.0, y, 4.6), Vector3(-11.6, y + 1.0 + w, 7.4 + w), Vector3(-12.0, y + 4.4 + w * 1.6, 9.0 + w * 0.6), Vector3(-10.4, y + 6.2 + w * 1.6, 9.0)]
	if achter: l = [Vector3(-5.0, y + 0.6, 1.0), Vector3(-9.4, y, 2.2), Vector3(-12.4, y + 1.0 + w, 1.0), Vector3(-13.0, y + 4.0 + w * 1.6, -1.6), Vector3(-11.6, y + 5.8 + w * 1.6, -3.0)]
	for i in 4: _staf(l[i], l[i + 1], lerpf(0.95, 0.5, i / 4.0), lerpf(0.95, 0.5, (i + 1) / 4.0), POOT.darkened(0.10), "staart", 0.3)

# ------------------------------------------------------------------------------ de koppen

## De bovenste: hij is het gezicht. Ronde oren onder een hoed die te groot is, en de snor.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 0.6, 0), Vector3(5.1, 4.7, 5.2), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.6, -1.0, kant * 2.4), Vector3(3.4, 2.9, 2.9), C["b"], "kop", 1.0)
	_bol(Vector3(4.4, -0.2, 0), Vector3(2.6, 2.1, 2.9), C["l"], "kop", 0.9)
	_bol(Vector3(4.2, -2.9, 0), Vector3(2.9, 2.1, 2.7), C["l"], "kop", 0.8)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(3.0, -2.6, kant * 3.0), Vector3(3.0, 1.7, 2.4), C["l"], "kop")
	for kant: float in [-1.0, 1.0]:
		var m: Vector3 = {"perk": Vector3(-0.9, 3.4, 6.0), "hang": Vector3(-1.2, 1.0, 6.8), "vooruit": Vector3(0.0, 2.8, 6.2)}.get(p["oor"], Vector3(-0.9, 2.7, 6.3))
		m.z *= kant
		var g := "oor%d" % kant
		_bol(m, Vector3(1.1, 3.1, 3.0), C["b"], g)
		if not achter: _kleur(m + Vector3(1.1, -0.1, 0), Vector3(1.2, 2.1, 2.0), C["e"], g)
	# de bolhoed
	_T = t * _stelsel(Vector3(-0.5, 4.9 + float(s["hoed"]), 0), -0.10, 0.0, float(s["hoeds"]))
	_bus(Vector3(0, 0, 0), 0.5, 6.1, 6.4, HOED, "rand", 0.5)
	_bol(Vector3(0, 1.9, 0), Vector3(4.5, 4.0, 4.5), HOED, "hoed")
	_bus(Vector3(0, 1.1, 0), 0.9, 4.62, 4.55, JAS, "band", 0.2)
	_T = t
	_wijs("neus", Vector3(7.1, 1.3, 0))
	_wijs("snor", Vector3(7.2, -0.7, 0))
	_wijs("bek", Vector3(6.9, -3.6, 0))
	_wijs("blos", Vector3(3.2, -1.4, 4.4))
	_wijs("blos_ver", Vector3(3.2, -1.4, -4.4))
	_wijs("oog_ver", Vector3(4.3, 2.1, -3.0))
	_wijs("oog", Vector3(4.2, 2.1, 3.2))

## Een van de andere twee: een rond kopje met oren. `mp` = de punten voor zijn gezicht.
func _muisje(t: Transform3D, nr: String, maat: float, oren: bool) -> void:
	var was := _T
	_T = was * t
	var g := "muis" + nr
	_bol(Vector3(0, 0, 0), Vector3(3.9, 3.6, 4.2) * maat, C["b"], g)
	_bol(Vector3(2.9, -1.2, 0) * maat, Vector3(2.0, 1.6, 2.1) * maat, C["l"], g, 0.8)
	if oren:
		for kant: float in [-1.0, 1.0]:
			var m := Vector3(-0.6, 2.4, kant * 4.3) * maat if nr == "0" else Vector3(2.2, 1.9, kant * 4.3) * maat      # de middelste steekt zijn oren voor de mouwen langs
			_bol(m, Vector3(0.9, 2.1, 2.1) * maat, C["b"], "%soor%d" % [g, kant])
			if not achter: _kleur(m + Vector3(0.9, 0, 0), Vector3(1.0, 1.4, 1.4) * maat, C["e"], "%soor%d" % [g, kant])
	_wijs("neus" + nr, Vector3(4.8, -0.8, 0) * maat)
	_wijs("bek" + nr, Vector3(4.4, -2.5, 0) * maat)
	_wijs("oogv" + nr, Vector3(3.3, 0.9, -2.2) * maat)
	_wijs("oogd" + nr, Vector3(3.2, 0.9, 2.3) * maat)
	_T = was

# ------------------------------------------------------------------------------ gezichten en knopen, in pixels

const OGEN := {                       ## [dichtbij, ver]: deftig, dus nooit helemaal open. Alleen als het misgaat
	0: [[".DDD.", "XXXXX", "XXooX", "XXooX", "XXXXX", ".XXX."], [".DD.", "XXXX", "XooX", "XooX", "XXXX", ".XX."]],
	9: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XooX", "XooX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", ".DDD.", "DDDDD", "XXooX", "XXXXX", ".XXX."], ["....", ".DD.", "DDDD", "XooX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "X..X", "X..X", "....", "...."]],
	2: [["..DDD", "DDDDD", "DDXXX", "XXooX", "XXXXX", ".XXX."], ["DD..", "DDDD", "XXDD", "XooX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

## De snor, met lijm: gewoon, hangend (sip), en half losgelaten.
const SNORREN := [
	[".s...........s.", "ss....s.s....ss", "sSs.ssSsSss.sSs", ".sSSSSSsSSSSSs.", "..sssss.sssss.."],
	["......s.s......", "...sssSsSsss...", "..sSSSSsSSSSs..", ".sSSss...ssSSs.", ".ss.........ss."],
	["............ss.", ".........sssSs.", "......ssSSSSs..", "....sSSSSsss...", "..sSSSSs.......", ".sSSSs.........", ".sSs...........", "..s............"],
]

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#45322C"), "o": Color.WHITE, "w": Color.WHITE, "D": (C["b"] as Color).darkened(0.18), "N": Color("#E08A84"), "M": MOND, "T": TONG, "p": Color("#F4A994"), "y": GOUD, "Y": GOUD.darkened(0.18), "k": VOER, "K": VOER.darkened(0.2), "b": (C["d"] as Color).darkened(0.24)}
	var naam: String = p["naam"]
	var oog := int(p["oog"])
	if oog == 0 and naam in ["kijk", "praatA", "blijB", "wijs", "wuifA", "wuifB"]: oog = 9
	if oog == 1: for w: String in ["blos", "blos_ver"]: _erop(img, z, w, ["pp", "pp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]:
		if oog == 2: _erop(img, z, q[0], OGEN[2][q[1]], K, o, spiegel)
		else: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if oog in [0, 9]: _erop(img, z, "oog", ["bbb"], K, o, spiegel, Vector2i(0, -5))                 # een wenkbrauw die vindt dat hij deftig is
	_rij(img, z, "neus", ["NN", "NN"], K, o, spiegel)
	_erop(img, z, "snor", SNORREN[0 if float(s["snor"]) < 0.3 else (1 if float(s["snor"]) < 0.5 else 2)], {"s": SNOR.darkened(0.18), "S": SNOR.lightened(0.10)}, o, spiegel)
	var mond: Array = {1: ["m..m", "MMMM", ".TT."], 2: [".mm.", "m..m"], 3: [".MMM.", "MMMMM", ".TTT."], 4: [".MM.", "MMMM", "MMMM", ".MM."]}.get(int(p["mond"]), ["mmm"])
	K["m"] = Color("#A0685C")
	if not mond.is_empty(): _rij(img, z, "bek", mond, K, o, spiegel)
	if s["open"]:
		for nr: String in ["0", "1"]: _snoetje(img, z, o, spiegel, nr, "schrik" if nr == "1" else "pers", K)
		return
	for i in 4:
		if i in [1, 2] and int(s["gluur"]) == 2: continue
		_rij(img, z, "knoop%d" % i, ["yy", "yY"], K, o, spiegel)
	match int(s["gluur"]):
		0: _rij(img, z, "gat", [".kkk.", "kNNkk", ".kkk."], K, o, spiegel)                                  # alleen zijn neusje
		1: _rij(img, z, "gat", [".kkkkkk.", "kwwkkwwk", "kwXkkwXk", ".kkNNkk."], K, o, spiegel, Vector2i(0, 0))
		2: _snoetje(img, z, o, spiegel, "1", "praat" if naam in ["fluistertA"] else ("schrik" if naam == "schrikA" else "gewoon"), K)

## Het gezicht van een kleine: kraaloogjes, een neus en een mondje.
func _snoetje(img: Image, z: Dictionary, o: Vector2i, spiegel: bool, nr: String, hoe: String, K: Dictionary) -> void:
	var dicht: Array = {"gewoon": [".XX.", "XXoX", "XXXX", ".XX."], "praat": [".XX.", "XXoX", "XXXX", ".XX."], "schrik": [".XXX.", "XwwwX", "XwXwX", "XwwwX", ".XXX."], "pers": ["X...", ".XX.", "..XX", ".XX.", "X..."]}[hoe]
	var ver: Array = {"gewoon": [".X.", "XoX", "XXX", ".X."], "praat": [".X.", "XoX", "XXX", ".X."], "schrik": [".XX.", "XwwX", "XwXX", "XwwX", ".XX."], "pers": ["...X", ".XX.", "XX..", ".XX.", "...X"]}[hoe]
	if hoe == "pers":                                              # > <
		_erop(img, z, "oogd" + nr, dicht, K, o, spiegel)
		_erop(img, z, "oogv" + nr, ver, K, o, spiegel)
	else:
		_rij(img, z, "oogd" + nr, dicht, K, o, spiegel)
		_rij(img, z, "oogv" + nr, ver, K, o, spiegel)
	_rij(img, z, "neus" + nr, ["NN"], K, o, spiegel)
	_rij(img, z, "bek" + nr, {"schrik": [".MM.", "MMMM", ".MM."], "praat": ["MMM", "MTM"], "pers": ["MwMwM", "MMMMM"]}.get(hoe, ["M..M", ".MM."]), K, o, spiegel)
