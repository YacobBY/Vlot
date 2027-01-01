# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_kou.gd"
## WALRUS, een oude kapitein, voor alle spellen. Zwaar en warm bruin, met een blauwe jas met gouden knopen, een witte pet, een reusachtige witte snor, twee slagtanden, en een pijp zonder rook: er komen zeepbellen uit.
## Hij loopt niet, hij schuift, net als de zeehond (zeehond.gd): daar komt zijn houding vandaan, hij is alleen twee keer zo zwaar.
##   verteltA en verteltB   zijn grapje: hij vertelt van vroeger, en in de bel uit zijn pijp zie je wat hij vertelt (een bootje, en dan een vis die veel te groot is)
##   groetA en groetB       een vin aan zijn pet (A), en dan gaat die pet omhoog (B): er zit nog een haar onder
## Slapen doet hij met zijn pijp in zijn mond: de bel groeit en krimpt met zijn adem mee.
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const JAS := Color("#44598F")
const JAS_D := Color("#33446F")
const GOUD := Color("#F4CB58")
const WIT := Color("#FFFAEF")
const SNOR := Color("#F8F4EE")
const SNOR_D := Color("#DDD5D0")
const TAND := Color("#FFEDBE")
const PIJP := Color("#A3553F")
const PIJP_D := Color("#743A30")
const SOP := Color("#E4F5FA")

const SCHOUDER := Vector3(2.4, 11.0, 7.0)
const VIN := {
	"staat": Vector3(6.2, 1.0, 12.2), "voor": Vector3(10.4, 1.0, 11.0), "achter": Vector3(-1.8, 1.0, 12.4), "slap": Vector3(4.4, 1.0, 10.4),
	"buik": Vector3(10.6, 10.0, 3.0), "praat": Vector3(8.6, 13.4, 13.0), "praat_laag": Vector3(9.4, 8.4, 13.0), "wijst": Vector3(10.8, 15.4, 14.0),
	"hoogA": Vector3(-1.0, 23.0, 13.6), "hoogB": Vector3(0.2, 19.0, 17.0), "schrikt": Vector3(0.0, 17.4, 16.4),
	"wijdA": Vector3(3.4, 17.0, 17.6), "wijdB": Vector3(5.0, 20.4, 16.6), "heup": Vector3(4.4, 6.0, 12.0), "mond": Vector3(11.4, 14.2, 5.0), "pet": Vector3(8.4, 27.4, 11.4), "petop": Vector3(3.4, 28.6, 15.4),
}
const STIL := {"stand": "gewoon", "rek": 0.0, "rijst": 0.0, "voor": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "zij": 0.0, "vin": ["staat", "staat"], "zwiep": 0.0, "op": 0.0, "bellen": 1, "wip": 0.0, "verhaal": ""}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.34, "scheef": 0.08, "rijst": 0.8, "bellen": 2},
	"praatA": {"vin": ["praat", "staat"], "knik": -0.08, "rijst": 0.5, "bellen": 2}, "praatB": {"vin": ["praat_laag", "staat"], "knik": 0.06},
	"wijs": {"vin": ["staat", "wijst"], "voor": 0.5, "bellen": 2}, "wuifA": {"vin": ["hoogA", "staat"], "zij": -0.04, "bellen": 2, "scheef": -0.04}, "wuifB": {"vin": ["hoogB", "staat"], "zij": -0.04, "scheef": -0.04},
	"blijA": {"zij": 0.06, "scheef": 0.07, "zwiep": 2.0, "rijst": 0.6, "bellen": 3, "vin": ["staat", "buik"]}, "blijB": {"zij": -0.06, "scheef": -0.07, "rijst": 1.0, "zwiep": 0.4, "bellen": 2, "vin": ["staat", "buik"]},
	"juichA": {"vin": ["hoogA", "hoogA"], "rijst": 3.0, "knik": -0.12, "zwiep": 4.0, "op": 1.6, "bellen": 3, "wip": 1.2}, "juichB": {"vin": ["hoogB", "hoogB"], "rijst": 1.4, "zwiep": 1.0, "bellen": 2},
	"schrikA": {"vin": ["schrikt", "schrikt"], "rijst": 2.4, "voor": -1.6, "knik": -0.08, "zwiep": 4.0, "op": 1.0, "bellen": 3, "wip": 2.6}, "schrikB": {"vin": ["schrikt", "schrikt"], "rijst": 1.2, "voor": -1.0, "zwiep": 2.0, "bellen": 2, "wip": 0.8},
	"sip": {"rijst": -2.4, "voor": 1.0, "knik": 0.08, "kop": [0.2, -0.4], "vin": ["slap", "slap"], "bellen": 0},
	"zit": {"stand": "op", "vin": ["buik", "buik"]},
	"slaaptA": {"stand": "ligt", "bellen": 10}, "slaaptB": {"stand": "ligt", "bol": 0.6, "bellen": 11},
	"hap1": {"vin": ["mond", "staat"], "knik": -0.16, "rijst": 1.0, "bellen": 0}, "hap2": {"vin": ["mond", "staat"], "knik": 0.06, "rijst": 0.2, "bellen": 1},
	"loopA": {"rek": 1.0, "rijst": -2.0, "voor": 2.2, "knik": -0.04, "vin": ["voor", "voor"], "bellen": 2}, "loopM": {"rek": 0.1, "rijst": -0.6, "voor": 0.8, "op": 0.3}, "loopB": {"rek": -1.0, "rijst": 0.8, "voor": -0.6, "vin": ["achter", "achter"], "zwiep": 1.6, "bellen": 2},
	"groetA": {"vin": ["pet", "staat"], "kop": [0.8, -2.4], "knik": 0.06, "scheef": 0.20, "bellen": 2}, "groetB": {"vin": ["petop", "staat"], "kop": [0.8, -1.4], "knik": 0.10, "scheef": 0.06, "wip": 2.6, "petzij": 9.0, "bellen": 1, "haar": true},
	"verteltA": {"vin": ["staat", "wijdB"], "rijst": 1.6, "knik": -0.10, "scheef": 0.06, "verhaal": "boot", "bellen": 0}, "verteltB": {"vin": ["wijdA", "wijdA"], "rijst": 2.4, "voor": 0.6, "knik": -0.16, "zwiep": 2.0, "verhaal": "vis", "bellen": 0},
}

func _init() -> void: groot = 1.0
func stil() -> Dictionary: return STIL
func doe() -> Dictionary: return DOE
func merken() -> Array: return ["pijp"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#BE8C74"), "d": Color("#97675A"), "e": Color("#E3A592"), "l": Color("#E2BCA0"), "t": Color("#A3705F")},
		"loop": [0.9, 0.34, 1.3], "staat": "twee", "plek": "pontkade",
		"eigen": {"verteltA": {"oog": 0, "mond": 3}, "verteltB": {"oog": 1, "mond": 3}, "groetA": {"mond": 1}, "groetB": {"oog": 1, "mond": 1}},
		"ook": {"vertelt": "verteltA", "groet": "groetA"},
	}

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	_los = []
	match s["stand"]:
		"ligt": _ligt()
		"op": _overeind()
		_: _gewoon()
	for r: Vector3 in [Vector3(8, 40, -8), Vector3(-8, 40, 8), Vector3(12, 0, 12)]: _ruim.append(r)

func _gewoon() -> void:
	var rek: float = s["rek"]
	var bult := maxf(-rek, 0.0)
	var ROND := Transform3D(Basis(Vector3.UP, -0.12 if not achter else 0.0) * Basis(Vector3.RIGHT, s["zij"]), Vector3(0.6, s["op"], 0))
	_T = ROND
	var staart := Vector3(-13.6 - rek * 2.2, 2.8 + float(s["zwiep"]) * 0.5, 0)
	_staf(Vector3(-8.0 - rek * 1.2, 5.0 + bult * 1.6, 0), staart, 5.0, 2.5, C["b"], "lijf")
	_bol(Vector3(-4.6 - rek, 6.4 + bult * 1.6, 0), Vector3(8.0 + rek * 0.8, 6.4 + bult * 0.8, 8.2), C["b"], "lijf", 3.0)
	_bol(Vector3(1.4, 8.2, 0), Vector3(7.9, 8.2, 9.0), C["b"], "lijf", 4.0)
	var borst := Vector3(2.6 + s["voor"], 14.6 + s["rijst"], 0)
	_bol(borst, Vector3(6.4, 8.0, 7.6), C["b"], "lijf", 4.0)
	_rimpels([[-9.0, 9.4, 3.6], [-11.4, 7.0, 2.6]])
	_jas(Vector3(2.4 + s["voor"] * 0.5, 17.0 + s["rijst"] * 0.5, 0), Vector3(9.6, 13.0, 13.0))
	for i in 3:
		_wijs("knoop%d" % i, Vector3(10.6 + s["voor"] * (0.8 - i * 0.3), 13.0 - i * 3.1 + s["rijst"] * 0.55, 0.4))
	_wijs("rug", Vector3(-6.0, 13.0, 0))
	_staartvin(staart, s["zwiep"])
	_vinnen(borst - Vector3(2.6, 14.6, 0))
	_epaulet(borst)
	var kop: Vector3 = ROND * (borst + Vector3(1.3 + s["kop"][0], 6.9 + s["kop"][1], 0))
	_kop(_stelsel(kop, s["knik"], (0.46 + s["kijk"]) if not achter else -0.45, float(s["scheef"]) + float(s["zij"]) * 0.5))

## Rechtop, als een zoutzak, met zijn vinnen op zijn buik.
func _overeind() -> void:
	var ROND := Transform3D(Basis(Vector3.UP, -0.16 if not achter else 0.0), Vector3(-1.4, 0, 0))
	_T = ROND
	_staf(Vector3(-3.0, 3.4, 0), Vector3(-9.6, 2.5, 0), 4.6, 2.5, C["b"], "lijf")
	_bol(Vector3(0.4, 7.4, 0), Vector3(8.0, 7.6, 9.0), C["b"], "lijf", 3.0)
	_bol(Vector3(0.8, 15.2, 0), Vector3(6.4, 7.8, 7.4), C["b"], "lijf", 4.0)
	_jas(Vector3(0.8, 17.6, 0), Vector3(10.0, 12.4, 13.0))
	for i in 3: _wijs("knoop%d" % i, Vector3(9.4, 15.0 - i * 3.0, 0.4))
	_wijs("rug", Vector3(-5.0, 13, 0))
	_staartvin(Vector3(-9.6, 2.7, 0), 0.6)
	_vinnen(Vector3(-2.0, 1.0, 0))
	_epaulet(Vector3(0.8, 15.4, 0))
	_kop(_stelsel(ROND * Vector3(2.0, 22.0, 0), 0.0, 0.46 if not achter else -0.45, 0.0))

## Op zijn buik, met zijn kin op de grond en zijn pet over zijn ogen.
func _ligt() -> void:
	var adem: float = s.get("bol", 0.0)
	_T = Transform3D(Basis(Vector3.UP, -0.14 if not achter else 0.0), Vector3(-1.6, 0, 0))
	_staf(Vector3(-8.0, 4.6, 0), Vector3(-14.6, 2.6, 0), 4.8, 2.4, C["b"], "lijf")
	_bol(Vector3(-4.0, 5.9 + adem * 0.4, 0), Vector3(8.4, 6.0 + adem, 8.6), C["b"], "lijf", 3.0)
	_bol(Vector3(3.2, 5.9 + adem * 0.3, 0), Vector3(6.8, 5.9 + adem * 0.7, 7.6), C["b"], "lijf", 3.0)
	_rimpels([[-9.6, 8.0, 3.2], [-11.6, 6.2, 2.4]])
	_jas(Vector3(2.6, 7.4 + adem * 0.4, 0), Vector3(9.4, 7.6, 12.0))
	_wijs("rug", Vector3(-3, 11, 0))
	_staartvin(Vector3(-14.6, 2.7, 0), 0.0)
	for kant: float in [-1.0, 1.0]: _vin(Vector3(3.0, 5.4, kant * 6.4), Vector3(5.2, 1.0, kant * 13.0), kant)
	_epaulet(Vector3(3.0, 7.0, 0), 0.8)
	_kop(_T * _stelsel(Vector3(9.0, 4.2 + adem * 0.3, 0), 0.02, 0.42 if not achter else 0.20, 0.08))

## Zijn jas: blauw, met een gouden bies onderaan. Alles van zijn lijf wat in deze bol valt.
func _jas(m: Vector3, r: Vector3) -> void:
	_kleur(m, r + Vector3(0.9, 0.9, 0.9), GOUD, "lijf")
	_kleur(m, r, JAS, "lijf")

func _rimpels(l: Array) -> void:
	for q: Array in l: _kleur(Vector3(q[0], q[1] - 1.5, q[2]), Vector3(0.45, 2.6, 2.4), C["d"], "lijf")

## Twee gouden schouderstukken.
func _epaulet(borst: Vector3, maat := 1.0) -> void:
	for kant: float in [-1.0, 1.0]: _bol(borst + Vector3(-0.4, 4.2 * maat, kant * 6.5), Vector3(2.0, 1.0, 1.7) * maat, GOUD, "schouder%d" % kant, 0.0, Vector3(kant * 0.55, 0, 0))

func _vinnen(om: Vector3) -> void:
	var v: Array = (s["vin"] as Array).duplicate()
	if achter and s["naam"] in ["wijs", "verteltA", "blijA", "blijB"]: v.reverse()      # dan gebaart hij met de vin die je ziet
	for i in 2:
		var kant := 1.0 if i == 0 else -1.0
		var sp := Vector3(1, 1, kant)
		var t: Vector3 = (VIN[v[i]] as Vector3) * sp
		if t.y > 2.0: t += om
		if t.y > 15.0 and (kant < 0.0) != achter and not str(v[i]).begins_with("pet"): t.x += 4.0                                   # de vin achter zijn kop steekt verder uit
		_vin(SCHOUDER * sp + om * Vector3(1, 0.7, 1), t, kant, v[i] != "buik")

## Een vin in een mouw: blauw tot over de helft, een gouden streep, en dan een breed bruin blad.
func _vin(van_: Vector3, punt: Vector3, kant: float, strepen := true) -> void:
	var langs := punt - van_
	var l := langs.length()
	var dwars := Vector3(1, 0.25, 0) if punt.y < 2.0 else Vector3(-0.5, 0.9, 0.5) if absf(langs.normalized().y) < 0.6 else Vector3(1, 0, -1)
	var g := "vin%d" % kant
	_blad(van_.lerp(punt, 0.72), langs, dwars, Vector3(l * 0.36 + 0.8, 3.1, 1.3), C["b"], g + "punt")
	_staf(van_, van_.lerp(punt, 0.58), 3.1, 2.8, JAS, g)
	for u: float in ([0.50, 0.66] if strepen else [0.66]): _vlek.append([(_T * Transform3D(_vlak(langs, dwars), van_.lerp(punt, u))).affine_inverse(), Vector3(0.62, 9, 9), GOUD, g])

func _staartvin(m: Vector3, op: float) -> void:
	for kant: float in [-1.0, 1.0]:
		_blad(m + Vector3(-2.6, 0.2 + op * 0.25, kant * 2.4), Vector3(-1.0, 0.10 + op * 0.16, kant * 0.60), Vector3(0.3, 0.1, 1), Vector3(4.4, 2.7, 1.1), C["d"], "staart")

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var open_: float = {1: 0.6, 3: 1.5, 4: 1.3}.get(int(p["mond"]), 0.0)
	_bol(Vector3(0.0, 4.8, 0), Vector3(6.2, 5.8, 6.8), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.8, 2.4, kant * 3.4), Vector3(4.3, 3.9, 4.2), C["b"], "kop", 1.6)
	_bol(Vector3(4.2, -0.6 - open_, 0), Vector3(3.2, 2.4, 3.4), C["l"], "kop", 1.0)           # zijn kin
	if not (achter and s["stand"] != "ligt"):
		for kant: float in [-1.0, 1.0]:
			var g := "tand%d" % kant
			_staf(Vector3(6.4, -0.4, kant * 2.9), Vector3(8.0, -4.6, kant * 3.1), 1.15, 0.95, TAND, g)
			_staf(Vector3(8.0, -4.6, kant * 3.1), Vector3(8.2, -8.0, kant * 2.9), 0.95, 0.45, TAND, g)
		_snor()
	if not (achter and s["stand"] != "ligt"): for kant: float in [-1.0, 1.0]: _wenkbrauw(kant)
	_pijp(t)
	_pet(t)
	_T = t
	_wijs("neus", Vector3(9.1, 4.3, 0))
	_wijs("bek", Vector3(7.5, -0.7 - open_ * 0.4, 0))
	_wijs("oog_ver", Vector3(5.5, 6.7, -3.4))
	_wijs("oog", Vector3(5.5, 6.7, 3.5))
	_wijs("blos", Vector3(4.4, 4.0, 6.2))
	_wijs("blos_ver", Vector3(4.4, 4.0, -6.2))

## Een walrussnor: twee dikke lokken die van onder zijn neus naar buiten en omlaag hangen.
func _snor() -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "snor%d" % kant
		_bol(Vector3(6.4, 2.5, kant * 2.2), Vector3(2.9, 2.2, 2.7), SNOR, g)
		for i in 5:
			var u := i / 4.0
			_staf(Vector3(6.8 - u * 0.6, 2.4, kant * (1.2 + u * 2.8)), Vector3(7.5 - u * 2.0, -1.6 - sin(u * 2.4) * 1.3, kant * (1.5 + u * 5.2)), 1.5, 0.75, SNOR if i % 2 == 0 else SNOR_D, g, 0.5)

func _wenkbrauw(kant: float) -> void:
	var oog := int(p["oog"])
	var m := Vector3(5.4, 10.2, kant * 3.9)
	var rol := -0.26
	match oog:
		2: rol = -0.55
		4: m.y += 1.2
		1: m.y += 0.5
		3: m.y -= 0.9
		-1: m.y -= 0.4
	_bol(m, Vector3(1.1, 0.95, 2.1), SNOR, "wenk%d" % kant, 0.0, Vector3(-kant * rol, 0, 0))

## Zijn pijp steekt opzij uit zijn mond, aan de kant die vrij is. Er zit sop in.
func _pijp(t: Transform3D) -> void:
	_T = t
	var k := -1.0 if not achter else 1.0
	var a := Vector3(6.4, 0.2, 2.6 * k)
	var b := Vector3(10.2, -1.9, 7.2 * k)
	var kom := Vector3(10.9, -0.1, 8.4 * k)
	if achter: a = Vector3(5.0, 0.2, 4.0); b = Vector3(7.2, -1.9, 9.4); kom = Vector3(7.4, -0.1, 10.8)
	_staf(a, b, 0.62, 0.72, PIJP_D, "steel")
	_staf(b, kom + Vector3(0, -1.2, 0), 0.9, 1.3, PIJP, "kom", 0.4)
	_bus(kom, 1.8, 1.6, 2.0, PIJP, "kom", 0.5)
	_kleur(kom + Vector3(0, 2.0, 0), Vector3(1.35, 0.7, 1.35), SOP, "kom")
	_T = Transform3D.IDENTITY
	var m := t * (kom + Vector3(0, 2.0, 0))
	_punt["pijp"] = m
	match int(s["bellen"]):
		1: _bel(m, 2.5, Vector2i(0, -2)); _bel(m, 3.5, Vector2i(3, -11)); _bel(m, 2.0, Vector2i(-2, -18))
		2: _bel(m, 2.0, Vector2i(1, -4)); _bel(m, 3.0, Vector2i(-2, -10)); _bel(m, 3.5, Vector2i(4, -19))
		3: _bel(m, 3.5, Vector2i(0, -3)); _bel(m, 2.5, Vector2i(6, -9)); _bel(m, 4.0, Vector2i(-1, -15)); _bel(m, 2.5, Vector2i(5, -23))
		10: _bel(m, 3.0, Vector2i(0, -3))
		11: _bel(m, 5.5, Vector2i(0, -6))
	if s["verhaal"] != "": _verhaal(m, s["verhaal"])

func _bel(m: Vector3, r: float, schuif: Vector2i) -> void: _plakje(m, bel(r), BEL, schuif)

const BOOT := ["......m.....", ".....em.....", "....eem.....", "...eeemo....", "..eeeemoo...", ".eeeeemooo..", "......m.....", "hhhhhhhhhhh.", ".hhhhhhhhh..", "..HHHHHHH..."]
const VIS := [".........OOOOOO...........", "......OOOooooooOO.......OO", "....OOooooooooooOOO....OoO", "..OOooooooooooooooOO..OooO", ".OowwoooooOoooooooooOOoooO", "OoowXooooooOooooooooooooOO", "OooooooooooOoooooooooooOO.", "OMMMMoooooOooooooooooooooO", ".OooooooooOoooooooOOOOoooO", "..OOooooooooooooOOO..OoooO", "....OOOooooooOOOO.....OooO", "......OOOOOOOO.........OOO"]
const BOOTJE := ["..m..", ".em..", "eem..", "hhhhh", ".HHH."]
const GOLF := ["..vv...vv...vv..", "vv..vvv..vvv..vv"]
## De grote bel met wat hij vertelt erin.
func _verhaal(m: Vector3, wat: String) -> void:
	_bel(m, 2.5, Vector2i(0, -2))
	var groot_ := 12.5 if wat == "boot" else 16.5                              # elke keer als hij het vertelt is de vis weer groter
	var om := Vector2i(7, -17) if wat == "boot" else Vector2i(9, -21)
	_plakje(m, bel(groot_), BEL, om)
	var kl := {"m": Color("#8A5A45"), "e": Color("#FFF3D6"), "o": Color("#F0AA69"), "h": Color("#C7654F"), "H": Color("#984650"), "O": Color("#D9773F"), "X": Color("#3A2A28"), "w": Color.WHITE, "M": Color("#984650"), "v": Color("#66B4CB")}
	if wat == "boot": _plakje(m, BOOT, kl, om + Vector2i(0, -1)); _plakje(m, GOLF, kl, om + Vector2i(0, 6))
	else: _plakje(m, VIS, kl, om + Vector2i(0, 4)); _plakje(m, BOOTJE, kl, om + Vector2i(1, -9)); _plakje(m, ["vv..vvv"], kl, om + Vector2i(-7, -5)); _plakje(m, ["vvv"], kl, om + Vector2i(8, -5))

## Zijn pet: wit, met een blauwe band, een gouden bies en een donkere klep.
func _pet(t: Transform3D) -> void:
	var laag := -1.8 if s["stand"] == "ligt" else 0.0
	if s.has("haar"): _slang([[t * Vector3(-0.4, 10.0, 0), 0.5], [t * Vector3(-1.2, 12.4, 0.4), 0.42], [t * Vector3(0.6, 13.6, 0.8), 0.36], [t * Vector3(1.4, 12.4, 0.6), 0.3]], SNOR_D.darkened(0.25), "haar", 8, 0.1)
	_T = t * _stelsel(Vector3(-1.3 - laag * 1.2, 11.2 + s["wip"] + laag * 0.9, -0.2 + float(s.get("petzij", 0.0))), -0.34 - laag * 0.24, 0.0, -0.08 + float(s.get("petzij", 0.0)) * 0.05)
	_bus(Vector3(0, 0, 0), 1.4, 5.7, 5.7, JAS, "band", 0.4)
	_kleur(Vector3(0, -0.9, 0), Vector3(20, 0.5, 20), GOUD, "band")
	_bus(Vector3(-0.2, 2.6, 0), 1.5, 6.1, 6.9, WIT, "pet", 1.3)
	_blad(Vector3(5.6, -1.2, 0), Vector3(1, -0.16, 0), Vector3(0, 0, 1), Vector3(2.7, 4.6, 0.7), JAS_D, "klep")
	_wijs("anker", Vector3(5.9, 0.9, 0))

# ------------------------------------------------------------------------------ ogen, neus en mond, in pixels

const OGEN := {                       ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["....", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXXoX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#3B2A28"), "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "N": Color("#6B4340"), "n": Color("#A87C74"), "M": MOND, "T": TONG, "p": Color("#E59C8B"), "q": C["d"], "y": GOUD, "Y": Color("#B98436")}
	var oog := int(p["oog"])
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if oog in [0, -1, 2, 3]: _erop(img, z, "oog", ["q...q", ".qqq."], K, o, spiegel, Vector2i(0, 4))               # een oude man heeft wallen
	var mond := int(p["mond"])
	if mond in [1, 3, 4]: _rij(img, z, "bek", {1: ["MMMMM", ".TTT."], 3: ["MMMMM", "MMMMM", "MTTTM", ".TTT."], 4: [".MMM.", "MMMMM", "MMMMM", ".MMM."]}[mond], K, o, spiegel, Vector2i(0, 1))
	for i in 3: if _punt.has("knoop%d" % i): _rij(img, z, "knoop%d" % i, ["yy", "yY"], K, o, spiegel)
	_rij(img, z, "neus", [".NnnNN.", "NNNNNNN", ".NNNNN.", "..NNN.."], K, o, spiegel)
	_rij(img, z, "anker", ["..y..", "y.y.y", ".yyy.", "..Y.."], K, o, spiegel)
