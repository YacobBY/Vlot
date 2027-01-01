# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Bever, de uitvinder van Praatum: dik en stevig, warm bruin, met twee grote tanden en een platte staart. Ze praat in stappen, en haar staart tikt mee: bij praatA gaat hij omhoog, bij praatB omlaag.
## Achter haar oor zit een potlood, en om haar buik een riem met een hamer, een duimstok en een tasje.
## Haar nicht van de sluis (gele regenjas, zuidwester, laarzen) is bever@sluis.gd: die erft alles van hier, en zet alleen `sluis` aan.
##   tiktA en tiktB     haar grapje: haar staart omhoog, en klap op de grond (zelf komt ze er een stukje van los)
##   stapA stapM stapB  ze telt haar stappen af, op haar vingers: een, twee, drie
##   omkijkt            ze kijkt naar haar eigen staart
##   opstaartA en B     ze staat op haar staart, met twee voeten los van de grond, en hipt. Voor de sluiswachter van Tenzij: een stap is "een voet die de grond raakt"
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const LEER := Color("#B4713F")
const LEER_D := Color("#8A5230")
const GESP := Color("#F4CB58")
const STAAL := Color("#C4CFD8")
const HOUT := Color("#E0B47C")
const POTLOOD := Color("#F2B93C")
const GUM := Color("#EE8F92")
const DUIMSTOK := Color("#F7DE85")
const STAART := Color("#77625A")
const STAART_D := Color("#594842")
const STAART_L := Color("#8D766C")
const TAND := Color("#FFF8E4")
const JAS := Color("#F6C945")
const JAS_D := Color("#D39A2F")
const LAARS := Color("#3F7F7B")
const LAARS_D := Color("#2F6263")

## [elleboog, hand] vanaf haar heupen, voor de arm aan jouw kant; aan de andere kant gespiegeld.
const ARM := {
	"riem": [Vector3(0.4, 4.6, 10.6), Vector3(5.2, 1.0, 8.4)],
	"hangt": [Vector3(0.4, 4.6, 9.8), Vector3(2.8, 0.0, 9.8)],
	"slap": [Vector3(0.8, 4.0, 9.4), Vector3(3.2, -1.2, 9.0)],
	"buik": [Vector3(2.6, 4.2, 10.0), Vector3(7.8, 2.8, 5.0)],
	"praat": [Vector3(3.2, 5.8, 10.0), Vector3(8.2, 8.4, 9.4)],
	"praat_laag": [Vector3(3.4, 4.4, 10.0), Vector3(9.0, 3.4, 8.8)],
	"wijst": [Vector3(4.4, 8.8, 9.6), Vector3(10.0, 10.2, 13.0)],
	"zwaaitA": [Vector3(1.4, 10.0, 11.0), Vector3(2.4, 16.4, 13.2)],
	"zwaaitB": [Vector3(1.4, 9.4, 11.4), Vector3(3.2, 14.6, 16.2)],
	"juichtA": [Vector3(1.2, 11.6, 10.8), Vector3(1.6, 18.8, 12.6)],
	"juichtB": [Vector3(1.2, 10.6, 11.6), Vector3(2.2, 16.8, 15.0)],
	"schrikt": [Vector3(3.8, 8.2, 10.0), Vector3(7.8, 13.0, 9.8)],
	"voor": [Vector3(2.6, 4.8, 9.6), Vector3(5.8, 1.4, 8.8)],
	"achter": [Vector3(-1.8, 4.8, 9.6), Vector3(-3.0, 0.4, 9.8)],
	"hap": [Vector3(4.8, 5.4, 9.4), Vector3(9.4, 8.6, 2.8)],
	"zit": [Vector3(2.6, 3.8, 9.8), Vector3(7.4, 0.4, 7.4)],
	"telt": [Vector3(3.6, 7.2, 9.8), Vector3(8.6, 11.4, 8.2)],
	"evenwicht": [Vector3(0.6, 7.6, 11.6), Vector3(2.0, 8.6, 16.4)],
	"evenwicht_op": [Vector3(0.6, 9.4, 11.4), Vector3(1.6, 13.4, 15.4)],
}
## laag: haar heupen [vooruit, omhoog]; helt: voorover; hoek: opzij; kop [vooruit, omhoog], knik, kijk (opzij), scheef; staart: hoe hoog de punt is (0 = op de grond);
## mond: 0 dicht, 1 lacht, 2 sip, 3 praat, 4 rond;  oog: 0 open, -1 omlaag, 1 blij, 2 sip, 3 dicht, 4 schrik;  telt: zoveel vingers
const STIL := {"stand": "staat", "heup": [-0.6, 8.4], "helt": 0.0, "hoek": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "arm": "riem", "plat": 0.0, "op": 0.0, "loop": 0, "telt": 0}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.34, "kop": [0.1, 0.6], "scheef": 0.06},
	"praatA": {"arm": ["riem", "praat"], "kop": [0.2, 0.5], "knik": -0.06, "plat": 5.0}, "praatB": {"arm": ["riem", "praat_laag"], "kop": [0.1, -0.3], "knik": 0.06},
	"wijs": {"arm": ["riem", "wijst"], "helt": 0.05}, "wuifA": {"arm": ["riem", "zwaaitA"]}, "wuifB": {"arm": ["riem", "zwaaitB"]},
	"blijA": {"scheef": 0.07, "hoek": 0.05, "plat": 5.0, "arm": "buik"}, "blijB": {"scheef": -0.07, "hoek": -0.05, "arm": "buik", "kop": [0.0, 0.5]},
	"juichA": {"arm": "juichtA", "op": 3.2, "knik": -0.10, "plat": 8.0}, "juichB": {"arm": "juichtB", "plat": 2.0},
	"schrikA": {"arm": "schrikt", "op": 2.0, "helt": -0.09, "knik": -0.08, "kop": [-0.3, 1.0], "plat": 9.0}, "schrikB": {"arm": "schrikt", "helt": -0.07, "kop": [-0.3, 0.4], "plat": 4.0},
	"sip": {"arm": "slap", "helt": 0.11, "knik": 0.22, "kop": [0.4, -1.2]},
	"zit": {"stand": "zit", "heup": [-2.6, 6.6], "arm": "zit"},
	"slaaptA": {"stand": "zit", "heup": [-2.6, 6.4], "arm": "buik", "knik": 0.34, "kop": [0.8, -1.6], "scheef": 0.10}, "slaaptB": {"stand": "zit", "heup": [-2.6, 6.6], "arm": "buik", "knik": 0.30, "kop": [0.7, -1.0], "scheef": 0.10, "bol": 0.5},
	"hap1": {"arm": "hap", "knik": 0.06}, "hap2": {"arm": "hap", "knik": 0.16, "kop": [0.5, -0.7]},
	"loopA": {"loop": 1, "arm": ["voor", "achter"], "hoek": 0.07}, "loopM": {"loop": 3, "arm": "hangt", "op": 0.6}, "loopB": {"loop": 2, "arm": ["achter", "voor"], "hoek": -0.07},
	"tiktA": {"plat": 11.0, "kijk": 0.10, "scheef": 0.05}, "tiktB": {"plat": -0.6, "op": 1.6, "kijk": 0.10, "scheef": -0.03, "kop": [0.0, 0.8]},
	"omkijkt": {"kijk": 0.62, "knik": 0.16, "scheef": 0.06, "plat": 6.0, "arm": "hangt"},
	"opstaartA": {"stand": "staart", "heup": [-0.6, 13.0], "arm": "evenwicht", "hoek": 0.05}, "opstaartB": {"stand": "staart", "heup": [0.2, 17.0], "arm": "evenwicht_op", "hoek": -0.04, "kop": [0.0, 0.6]},
	"stapA": {"arm": ["riem", "telt"], "telt": 1, "plat": 5.0}, "stapM": {"arm": ["riem", "telt"], "telt": 2, "kop": [0.1, 0.5]}, "stapB": {"arm": ["riem", "telt"], "telt": 3, "plat": 5.0, "kop": [0.1, 0.8]},
}

var s := {}
var sluis := false                ## de nicht van de sluis
var achter := false               ## zie je haar van achteren?
var _kasten := {}

func _init() -> void: groot = 0.98

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#9C6A45"), "d": Color("#714B36"), "e": Color("#D99A82"), "l": Color("#DDB88F"), "t": Color("#5F4236")},
		"loop": [0.9, 0.44, 1.6], "staat": "twee", "plek": "beverwerk",
		"eigen": {"tiktA": {"oog": 0}, "tiktB": {"oog": 1, "mond": 1}, "stapA": {"mond": 3}, "stapM": {"mond": 0}, "stapB": {"mond": 3}, "omkijkt": {"oog": -1, "oor": "vooruit"}, "opstaartA": {"oog": 0, "mond": 4, "oor": "perk"}, "opstaartB": {"oog": 1, "mond": 1, "oor": "perk"}},
		"ook": {"tikt": "tiktA", "stap": "stapA", "opstaart": "opstaartA"},
	}

func houding(naam: String) -> Dictionary: return super(naam).merged(STIL).merged(DOE.get(naam, {}), true).merged({"naam": naam}, true)

## Van voren en van achteren wordt ze apart gebouwd; wat er al is blijft even bewaard, met waar haar gezicht zit.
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
	var op: float = s["op"]
	var ROND := Transform3D(Basis(Vector3.UP, -0.16 if not achter else 0.0), Vector3.ZERO)      # een beetje naar je toe
	var heup := Vector3(s["heup"][0], s["heup"][1] + op, 0)
	if s["stand"] == "staart": _staartveer(heup)
	else: _staart(heup)
	_benen(ROND, heup)
	var LIJF := ROND * _stelsel(heup, 0.02 + s["helt"], 0.0, s["hoek"])
	_T = LIJF
	var dik: float = s.get("bol", 0.0)
	_bol(Vector3(0, 0.6, 0), Vector3(8.0 + dik, 7.6, 8.8 + dik), C["b"] if not sluis else JAS, "lijf")
	_bol(Vector3(-0.2, 7.6, 0), Vector3(6.0, 5.6, 7.2), C["b"] if not sluis else JAS, "lijf", 4.5)
	_wijs("rug", Vector3(-6.4, 8, 0))
	if sluis: _regenjas()
	else:
		_kleur(Vector3(6.8, 2.6, 0), Vector3(5.0, 8.2, 5.6), C["l"], "lijf")
		_riem()
	var kop: Vector3 = LIJF * Vector3(0.9 + s["kop"][0], 12.6 + s["kop"][1], 0)
	_kop(_stelsel(kop, float(s["knik"]) + float(s["helt"]) * 0.5, (0.50 + s["kijk"]) if not achter else -0.15, float(s["scheef"]) + float(s["hoek"]) * 0.4))
	var arm: Variant = s["arm"]
	if achter and arm is Array and s["naam"] in ["wijs", "praatA", "praatB"]: arm = [arm[1], arm[0]]                 # dan gebaart ze met de arm die je ziet
	for i in 2: _arm(LIJF, ARM[arm if arm is String else arm[i]], 1.0 if i == 0 else -1.0, int(s["telt"]) if i == 1 else 0)
	for r: Vector3 in [Vector3(8, 40, -8), Vector3(-8, 40, 8), Vector3(12, 0, 12)]: _ruim.append(r)

func _arm(t: Transform3D, a: Array, kant: float, vingers: int) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	var k: Color = C["b"] if not sluis else JAS
	_staf(Vector3(0.2, 8.4, 6.0) * sp, e, 2.9, 2.6, k, g)
	_staf(e, h, 2.6, 2.3, k, g, 1.0)
	if sluis: _kleur(h + r * 0.6, Vector3.ONE * 2.9, JAS_D, g)
	_bol(h + r * (0.8 if not sluis else 2.0), Vector3.ONE * 2.4, C["t"], g if not sluis else "hand%d" % kant, 0.5)
	for i in vingers: _staf(h + r * 1.4 + Vector3(0, 0, (i - (vingers - 1) * 0.5) * 2.1), h + r * 1.4 + Vector3(0.9, 3.8, (i - (vingers - 1) * 0.5) * 2.7), 0.95, 0.8, C["t"], g, 0.3)

func _benen(t: Transform3D, heup: Vector3) -> void:
	var loop: int = s["loop"]
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_T = t
		var broek: Color = C["b"] if not sluis else LAARS
		var voet: Color = C["t"] if not sluis else LAARS
		if s["stand"] == "staart":                                                       # haar voeten hangen los in de lucht
			_staf(heup + Vector3(2.4, -3.4, kant * 4.8), heup + Vector3(6.6, -5.2, kant * 6.6), 3.7, 3.0, C["b"] if not sluis else LAARS, g)
			_bol(heup + Vector3(9.0, -5.0, kant * 7.0), Vector3(2.2, 3.8, 3.3), voet, g + "zool", 0.4)
			if not sluis: _kleur(heup + Vector3(10.8, -5.6, kant * 7.0), Vector3(1.6, 2.4, 2.0), C["e"], g + "zool")
			continue
		if s["stand"] == "zit":
			_staf(heup + Vector3(2.6, -3.0, kant * 5.0), Vector3(8.0, 3.2, kant * 7.8), 3.6, 3.0, C["b"] if not sluis else JAS, g)
			_bol(Vector3(10.8, 3.9, kant * 8.4), Vector3(1.9, 3.9, 3.3), voet, g + "zool", 0.4)
			if not sluis: _kleur(Vector3(12.4, 3.4, kant * 8.4), Vector3(1.6, 2.4, 2.0), C["e"], g + "zool")
			continue
		var x := 0.0
		var y: float = s["op"] * 0.8
		if loop in [1, 2]:
			var voor := (loop == 1) == (kant < 0.0)
			x = 2.8 if voor else -2.4
			if voor: y += 1.0
		elif loop == 3 and kant > 0.0: y += 1.4
		_staf(heup + Vector3(0.6, -4.4, kant * 4.2), Vector3(0.6 + x, 3.0 + y, kant * 4.8), 3.9, 3.2, broek, g)
		_bol(Vector3(2.4 + x, 1.7 + y, kant * 5.0), Vector3(4.8, 1.9, 3.5), voet, g + "voet")
		if sluis: _kleur(Vector3(2.4 + x, 0.2 + y, kant * 5.0), Vector3(9, 0.9, 9), LAARS_D, g + "voet")

## De platte staart: een peddel met een ruitje erin. `plat` tilt de punt op; de peddel ligt zo dat je de bovenkant ziet.
func _staart(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var til: float = s["plat"]
	var wortel := heup + Vector3(-5.6, -4.0, 1.6)
	var naar := Vector3(-0.50, 0, 0.87) if not achter else Vector3(-0.97, 0, 0.24)
	var laag := 1.5 + maxf(s["op"] * 0.4, 0.0)
	var punt := Vector3(wortel.x, laag, wortel.z) + naar * (15.0 - til * 0.30) + Vector3(0, til * 1.05, 0)
	var begin := Vector3(wortel.x, laag + 1.6 + til * 0.12, wortel.z) + naar * 2.4
	_staf(wortel, begin, 3.2, 2.4, C["b"], "staart", 1.0)
	var langs := (punt - begin).normalized()
	var opzij := Vector3(0, 1, 0).cross(naar).normalized()                            # de brede kant
	var kijk := Vector3(1, 1, 1).normalized() if not achter else Vector3(-1, 1, 1).normalized()
	var dwars := (opzij + Vector3(0, 0.42 * signf(opzij.dot(kijk)) * -1.0, 0)).normalized()                     # en die kantelt hij naar ons toe
	var m := begin.lerp(punt, 0.52)
	var l := begin.distance_to(punt) * 0.5
	_T = Transform3D(_vlak(langs, dwars), m)
	_blad(Vector3.ZERO, Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(l + 1.0, 4.7, 1.15), STAART, "peddel")
	for i in range(-3, 4): for kant: float in [-1.0, 1.0]:                            # het ruitje
		_kleur(Vector3(i * 4.0, 0, 0), Vector3(0.50, 40, 40), STAART_D, "peddel", Vector3(0, 0, kant * 0.80))
	_T = Transform3D.IDENTITY

## Haar staart als een veer: hij buigt onder haar door, en de peddel ligt plat op de grond.
func _staartveer(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var a := heup + Vector3(-4.6, -4.4, 1.2)
	var b := Vector3(-7.4, maxf(heup.y * 0.38, 4.6), 2.4)
	var c := Vector3(-5.0, 2.2, 3.4)
	_staf(a, b, 3.3, 2.9, C["b"], "staart", 1.0)
	_staf(b, c, 2.9, 2.3, C["b"], "staart", 1.5)
	var langs := Vector3(1.0, -0.02, 0.28).normalized()
	_T = Transform3D(_vlak(langs, Vector3(-0.28, 0, 1)), c + langs * 7.4 + Vector3(0, -0.9, 0))
	_blad(Vector3.ZERO, Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(8.6, 5.4, 1.15), STAART, "peddel")
	for i in range(-3, 4): for kant: float in [-1.0, 1.0]: _kleur(Vector3(i * 4.0, 0, 0), Vector3(0.50, 40, 40), STAART_D, "peddel", Vector3(0, 0, kant * 0.80))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ wat ze draagt

## De riem met een gesp; aan de kant die je ziet een hamer en een tasje, aan de andere een duimstok.
func _riem() -> void:
	_kleur(Vector3(0, -1.0, 0), Vector3(20, 1.5, 20), LEER, "lijf")
	_wijs("gesp", Vector3(8.2, -1.0, 0))
	_doos(Vector3(3.8, -3.6, 7.6), Vector3(1.9, 2.5, 1.5), LEER_D, "tas", 0.7, Vector3(0, 0.55, 0))
	_doos(Vector3(4.0, -2.0, 7.9), Vector3(2.1, 0.9, 1.6), LEER, "tasklep", 0.5, Vector3(0, 0.55, 0))
	_staf(Vector3(-1.8, -6.6, 9.4), Vector3(-1.4, 0.6, 9.2), 0.8, 0.8, HOUT, "steel")
	_staf(Vector3(-3.6, 1.2, 9.2), Vector3(1.0, 1.4, 9.4), 1.25, 1.25, STAAL, "hamer")
	_doos(Vector3(4.6, -2.8, -7.4), Vector3(0.9, 3.4, 1.2), DUIMSTOK, "duimstok", 0.3, Vector3(0, -0.5, 0))
	for i in 3: _kleur(Vector3(4.6, -5.0 + i * 1.9, -7.4), Vector3(4, 0.35, 4), LEER_D, "duimstok")

## De gele regenjas: tot over haar knieen, met een donkere zoom, een kraag en een rij knopen.
func _regenjas() -> void:
	_bus(Vector3(0, -4.0, 0), 2.6, 9.2, 8.6, JAS, "lijf", 1.6)
	_kleur(Vector3(0, -6.9, 0), Vector3(20, 0.9, 20), JAS_D, "lijf")
	_kleur(Vector3(8.0, 2.0, -1.0), Vector3(6, 12, 0.42), JAS_D, "lijf")                   # waar hij dicht gaat
	_staf(Vector3(3.4, 11.2, -3.8), Vector3(3.4, 11.2, 3.8), 2.3, 2.3, JAS, "kraag")
	_bol(Vector3(0.0, 11.0, 0), Vector3(5.4, 2.0, 6.2), JAS, "kraag", 1.0)
	_kleur(Vector3(0.0, 9.6, 0), Vector3(9, 0.55, 9), JAS_D, "kraag")
	for i in 3: _wijs("knoop%d" % i, Vector3([6.6, 8.2, 8.4][i], 7.0 - i * 4.4, 0.9))

# ------------------------------------------------------------------------------ de kop

## Breed, met bolle wangen, een brede lichte snuit en kleine ronde oren.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.2, 4.6, 0), Vector3(6.3, 5.7, 7.3), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.8, 2.3, kant * 4.0), Vector3(4.4, 3.8, 4.3), C["b"], "kop", 1.6)
	_bol(Vector3(5.6, 2.2, 0), Vector3(3.6, 2.9, 4.6), C["l"], "kop", 0.9)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(6.4, 1.6, kant * 1.9), Vector3(2.9, 2.4, 2.6), C["l"], "kop", 0.8)
	if int(p["mond"]) in [3, 4]: _bol(Vector3(5.4, -0.6, 0), Vector3(2.9, 2.0, 2.9), C["l"], "kop", 0.8)
	if not sluis:
		for kant: float in [-1.0, 1.0]:
			var m: Vector3 = {"perk": Vector3(-0.8, 9.8, 5.0), "hang": Vector3(-1.4, 7.4, 6.6), "vooruit": Vector3(0.2, 9.0, 5.2)}.get(p["oor"], Vector3(-1.0, 9.0, 5.4))
			m.z *= kant
			var g := "oor%d" % kant
			_bol(m, Vector3(1.5, 2.3, 2.3), C["d"], g)
			_kleur(m + Vector3(1.4, -0.2, 0), Vector3(1.5, 1.4, 1.4), C["e"], g)
		_potlood(t)
	else: _zuidwester(t)
	_T = t
	_wijs("neus", Vector3(9.5, 4.1, 0))
	_wijs("bek", Vector3(9.2, 0.6, 0))
	_wijs("oog_ver", Vector3(5.6, 6.0, -3.8))
	_wijs("oog", Vector3(5.6, 6.0, 3.8))
	_wijs("blos", Vector3(4.6, 2.8, 6.4))
	_wijs("blos_ver", Vector3(4.6, 2.8, -6.4))

## Een dik geel potlood achter haar oor, met de punt naar voren.
func _potlood(t: Transform3D) -> void:
	_T = t
	var a := Vector3(-4.6, 8.8, 7.2)
	var b := Vector3(6.4, 7.4, 8.6)
	var r := (b - a).normalized()
	_staf(a, b, 1.05, 1.05, POTLOOD, "potlood")
	_kleur(a, Vector3.ONE * 2.2, GUM, "potlood")
	_staf(b, b + r * 2.2, 1.0, 0.35, Color("#F6E3C4"), "potlood", 0.2)
	_kleur(b + r * 2.6, Vector3.ONE * 0.9, Color("#5B4A55"), "potlood")

## De zuidwester: een bol met een brede rand, van achteren langer, zodat de regen niet in haar nek loopt.
func _zuidwester(t: Transform3D) -> void:
	var naam := str(p.get("naam", ""))
	var op: float = {"schrikA": 2.2, "schrikB": 0.8, "tiktB": 1.4, "juichA": 1.0}.get(naam, 0.0)
	_T = t * _stelsel(Vector3(-0.8, 9.7 + op, 0), -0.30)
	_bol(Vector3(0, 0.8, 0), Vector3(6.2, 4.6, 7.0), JAS, "hoed")
	_kleur(Vector3(0, 0.2, 0), Vector3(20, 0.8, 20), JAS_D, "hoed")
	_bus(Vector3(-0.8, -0.4, 0), 0.5, 9.2, 8.4, JAS, "rand", 0.5)
	_blad(Vector3(-7.4, -2.0, 0), Vector3(-1, -0.42, 0), Vector3(0, 0, 1), Vector3(5.0, 6.6, 0.9), JAS, "rand", 1.6)
	_T = t
	for kant: float in [-1.0, 1.0]: _staf(Vector3(1.2, 8.0, kant * 7.0), Vector3(2.0, -0.4, kant * 5.6), 0.55, 0.55, JAS_D, "bandje")

# ------------------------------------------------------------------------------ ogen, neus, tanden en knopen, in pixels

const OGEN := {                       ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["....", ".XX.", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [[".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["....", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}
const MOND_RIJ := {                  ## haar twee tanden zie je altijd
	0: ["m.........m", ".mmWWgWWmm.", "..WWWgWWW..", "..WWWgWWW..", "..WWWgWWW..", "...gg.gg..."],
	1: ["m.........m", "mmWWWgWWWmm", ".mWWWgWWWm.", "..WWWgWWW..", "..WWWgWWW..", "...gg.gg..."],
	2: ["...WWgWW...", ".mmWWgWWmm.", "m.WWWgWWW.m", "..WWWgWWW..", "..WWWgWWW..", "...gg.gg..."],
	3: [".mmmmmmmmm.", "mMWWWgWWWMm", "mMWWWgWWWMm", "mMWWWgWWWMm", "mMWWMMMWWMm", "mMMMMMMMMMm", ".mTTTTTTTm.", "..mmmmmmm.."],
	4: ["..mmmmmmm..", ".mWWWgWWWm.", ".mWWWgWWWm.", ".mWWWgWWWm.", ".mMMMMMMMm.", "..mmmmmmm.."],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#3B2923"), "o": Color.WHITE, "w": Color.WHITE, "d": (C["b"] as Color).darkened(0.16), "N": Color("#4A3530"), "n": Color("#7C625A"), "m": Color("#6F4838"), "M": MOND, "T": TONG, "p": Color("#E39A84"),
		"W": TAND, "g": Color("#CDB896"), "y": GESP, "Y": Color("#B98436"), "k": Color("#5B4A55"), "c": Color("#3B2923")}
	var oog := int(p["oog"])
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".ppp", "pppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if sluis and oog in [0, -1]:                                                         # de nicht heeft wimpers
		_erop(img, z, "oog", ["c..", ".c."], K, o, spiegel, Vector2i(-3, -2 if oog == 0 else -1))
		_erop(img, z, "oog_ver", ["..c", ".c."], K, o, spiegel, Vector2i(3, -2 if oog == 0 else -1))
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, {0: 2, 1: 2, 2: 2, 3: 3}.get(mond, 2)))
	_rij(img, z, "neus", [".NNNN.", "NNnnNN", "NNNNNN", ".NNNN.", "..NN.."], K, o, spiegel)
	if not sluis: _rij(img, z, "gesp", ["yyyy", "yYYy", "yyyy"], K, o, spiegel)
	else: for i in 3: _rij(img, z, "knoop%d" % i, ["kk", "kk"], K, o, spiegel)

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
