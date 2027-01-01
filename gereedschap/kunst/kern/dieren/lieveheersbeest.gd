# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_beestje.gd"
## LIEVEHEERSBEEST, chauffeur. Een rode koepel met zwarte stippen, een donkere kop met een blauwe chauffeurspet, lichte handschoenen, en een stuur: dat heeft ze altijd vast, ook als er geen auto is.
##   stuurt (A en B)    haar grapje: een scherpe bocht naar links, een scherpe bocht naar rechts, en zij hangt mee
##   toet (A en B)      ze tilt haar hand op, en drukt op het midden van haar stuur
## Alles wat een houding anders maakt staat in DOE. Maten: 1 maat is hier 0,93 kunstpixel, en recht opzij 1,3.

const ROOD := Color("#EA5148")
const STIP := Color("#43383F")
const PET := Color("#4E8AD0")
const PET_D := Color("#2F4A7C")
const GOUD := Color("#F7CC58")
const STUUR := Color("#E0A45C")
const STUUR_D := Color("#9A6238")
const NAAF := Color("#F4E8D4")
const WANT := Color("#FBEFD9")
const VLEUGEL := Color("#DDF0F6")
const BOTER := Color("#F3CE82")
const KORST := Color("#B9794A")
const SPRIET := Color("#43383F")

const VAST := []                               ## een arm zonder eigen stand houdt het stuur vast
## op: van de vloer; laag: ze zakt; helt: voorover; rol: opzij; draai: erbij; kop: [vooruit, omhoog, opzij] vanaf rust; knik en scheef van haar kop; stuur: [vooruit, omhoog, opzij, gedraaid, achterover];
## ver en dicht: haar armen [elleboog x y z, hand x y z], of leeg als die hand aan het stuur zit; stap: 1 en 2 is een pas, 3 ertussenin; open: hoe ver haar schild open staat; sprie: haar voelsprieten [opzij, omhoog]; brood: ze eet een boterham.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "scheef": 0.0, "stuur": [11.4, 5.5, 0.0, 0.0, 0.0], "ver": VAST, "dicht": VAST, "stap": 0, "open": 0.0, "sprie": [5.0, 5.0], "pet": 0.0, "brood": 0, "toet": 0}
const DOE := {
	"kijk": {"draai": -0.22, "scheef": -0.09, "kop": [0.2, 0.5, -0.6], "stuur": [11.2, 5.6, 0.0, -0.30, 0.0]},
	"praatA": {"kop": [0.3, 0.6, 0.0], "knik": -0.08, "ver": [5.6, 8.0, 9.0, 9.0, 11.0, 11.4]},
	"praatB": {"kop": [0.2, -0.2, 0.0], "knik": 0.03, "ver": [5.8, 7.4, 9.0, 9.6, 9.0, 11.0]},
	"blijA": {"rol": 0.07, "scheef": 0.07, "kop": [0.0, 0.5, 0.4], "stuur": [11.2, 5.9, 0.0, 0.35, 0.0], "sprie": [6.0, 5.4]},
	"blijB": {"op": 0.9, "rol": -0.07, "scheef": -0.07, "kop": [0.0, 0.8, -0.4], "stuur": [11.2, 6.1, 0.0, -0.35, 0.0], "sprie": [4.4, 6.0]},
	"juichA": {"op": 6.0, "kop": [-0.4, 0.4, 0.0], "knik": -0.06, "stuur": [1.6, 27.0, 0.0, 0.20, 0.0], "open": 1.0, "sprie": [7.0, 2.0]},
	"juichB": {"laag": 0.4, "kop": [0.0, 0.2, 0.0], "knik": -0.06, "stuur": [3.0, 25.6, 0.0, -0.20, 0.0], "open": 0.45, "sprie": [7.0, 2.4]},
	"schrikA": {"op": 4.6, "helt": -0.10, "kop": [-0.6, 1.0, 0.0], "stuur": [3.0, 24.0, 13.0, 0.9, 0.3], "ver": [4.6, 9.4, 9.6, 6.6, 13.4, 12.6], "dicht": [4.6, 9.4, 9.6, 6.6, 13.4, 12.6], "open": 0.5, "pet": 2.6, "sprie": [4.0, 7.4]},
	"schrikB": {"laag": 0.4, "helt": -0.08, "kop": [-0.8, 0.0, 0.0], "stuur": [9.6, 8.0, 0.0, 0.0, -0.1], "sprie": [3.4, 7.6]},
	"sip": {"laag": 1.6, "helt": 0.10, "kop": [0.6, -1.2, 0.0], "knik": 0.16, "stuur": [7.0, 7.0, 11.4, 0.5, 0.0], "dicht": [4.0, 7.2, 8.4, 7.4, 8.4, 7.4], "ver": [4.4, 5.6, 7.6, 6.0, 2.6, 7.4], "sprie": [8.0, -1.0]},
	"wijs": {"rol": -0.04, "scheef": -0.05, "stuur": [10.8, 5.5, 1.8, 0.25, 0.0], "ver": [4.0, 8.6, 9.6, 5.6, 9.4, 16.6]},
	"wuifA": {"rol": 0.04, "scheef": 0.05, "stuur": [10.8, 5.5, 1.8, 0.25, 0.0], "ver": [3.6, 10.0, 9.8, 4.6, 16.6, 10.8]},
	"wuifB": {"rol": 0.02, "scheef": 0.02, "stuur": [10.8, 5.5, 1.8, 0.25, 0.0], "ver": [3.6, 10.0, 10.0, 4.6, 15.6, 14.6]},
	"zit": {"laag": 2.0, "helt": -0.10, "stuur": [10.4, 7.6, 0.0, 0.0, 0.0], "stap": 4},
	"loopA": {"stap": 1, "rol": 0.05, "stuur": [11.4, 5.7, 0.0, 0.32, 0.0]},
	"loopM": {"stap": 3, "laag": -0.7, "stuur": [11.4, 5.2, 0.0, 0.0, 0.0]},
	"loopB": {"stap": 2, "rol": -0.05, "stuur": [11.4, 5.7, 0.0, -0.32, 0.0]},
	"hap1": {"stuur": [7.0, 5.7, 11.4, 0.5, 0.0], "dicht": [4.0, 7.0, 8.4, 7.4, 7.4, 7.4], "ver": [7.4, 6.6, 7.4, 11.6, 8.4, 3.0], "brood": 1, "knik": 0.06},
	"hap2": {"stuur": [7.0, 5.7, 11.4, 0.5, 0.0], "dicht": [4.0, 7.0, 8.4, 7.4, 7.4, 7.4], "ver": [7.4, 7.2, 7.4, 11.4, 9.8, 2.6], "brood": 2, "knik": -0.02, "kop": [0.2, 0.4, 0.0]},
	"slaaptA": {"laag": 2.8, "helt": 0.10, "kop": [1.6, -3.2, 0.8], "knik": 0.20, "scheef": 0.18, "stuur": [11.0, 4.0, 0.0, 0.0, 1.45], "sprie": [8.0, 0.0], "pet": -0.2},
	"slaaptB": {"laag": 2.4, "helt": 0.09, "kop": [1.6, -2.9, 0.8], "knik": 0.18, "scheef": 0.18, "stuur": [11.0, 3.6, 0.0, 0.0, 1.45], "sprie": [8.0, 0.4], "pet": -0.2},
	"stuurtA": {"rol": 0.20, "scheef": 0.10, "kop": [0.2, 0.0, 0.8], "stuur": [11.4, 5.8, 0.8, 1.15, 0.0], "sprie": [6.0, 4.0]},
	"stuurtB": {"rol": -0.20, "scheef": -0.10, "kop": [0.2, 0.0, -0.8], "stuur": [11.4, 5.8, -0.8, -1.15, 0.0], "sprie": [6.0, 4.0]},
	"toetA": {"kop": [0.0, 0.5, 0.0], "knik": -0.05, "ver": [5.6, 9.0, 8.6, 9.6, 12.4, 7.6]},
	"toetB": {"kop": [0.5, -0.2, 0.0], "knik": 0.06, "ver": [7.8, 7.6, 6.6, 12.4, 6.0, 0.6], "toet": 1, "sprie": [6.6, 3.0]},
}

func _init(_pak := "") -> void:
	groot = 0.62
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ROOD, "d": STIP, "e": Color("#F59A8E"), "l": Color("#FFF3E4"), "t": STIP},
		"loop": [1.2, 0.26, 1.2],
		"staat": "twee",
		"plek": "dorpsplein",
		"ankers": ["stuur"],
		"eigen": {"stuurtA": {"mond": 1}, "stuurtB": {"mond": 1}, "toetA": {}, "toetB": {"mond": 3, "oog": 1}}.merged(ZITTEND),
		"ook": ZIT_OOK,
	}

func _begin(naam: String) -> Dictionary: return _stand_van(naam, STIL, DOE)

func model() -> void:
	var s := doet
	var draai: float = (0.66 + s["draai"]) if not achter else (-0.52 - s["draai"])
	var kant := 1.0 if not achter else -1.0                                                # van achteren doet ze het gebaar aan dezelfde kant van het beeld
	var t := _stelsel(Vector3(0, s["op"] - s["laag"], 0), s["helt"], draai, s["rol"] * kant)
	var vloer := Transform3D(Basis(Vector3.UP, -draai), Vector3.ZERO)
	_T = t
	_bol(Vector3(1.6, 6.0, 0), Vector3(4.8, 4.8, 6.4), C["d"], "buik")
	_bol(Vector3(2.6, 9.4, 0), Vector3(4.2, 4.6, 5.8), C["d"], "buik", 1.5)
	_schild(t, s, kant)
	for zij: float in [-1.0, 1.0]:
		for i in 2: _voet(t, vloer, i, zij, s)
	_stuur(t, s, kant)
	for zij: float in [-1.0, 1.0]: _arm(t, zij, s["dicht"] if zij * kant > 0.0 else s["ver"], s, kant)
	var k: Array = s["kop"]
	_kop(t * _stelsel(Vector3(4.2 + k[0], 15.2 + k[1], k[2] * kant), s["knik"], 0.0, s["scheef"] * kant), s)
	_T = t
	if int(s["brood"]) > 0:
		var bh := 10.0 if s["brood"] == 1 else 11.2
		_doos(Vector3(11.6, bh, 0.2 * kant), Vector3(0.9, 2.2, 3.0), KORST, "brood", 0.8)
		_kleur(Vector3(12.6, bh + 0.1, 0.2 * kant), Vector3(1.0, 1.5, 2.3), BOTER, "brood")
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 34, 0), Vector3(-14, 0, 14), Vector3(14, 0, -14), Vector3(13, 0, 13)])

## Haar rode schild met stippen. Gaat het open, dan zijn het twee helften, met haar vleugels eronder.
func _schild(t: Transform3D, s: Dictionary, _kant: float) -> void:
	var open_: float = s["open"]
	var stippen := [[3.6, 6.8, 0.0, 2.1], [3.4, 5.2, 6.6, 2.1], [3.0, -0.6, 10.4, 2.0], [-1.8, 6.6, 4.9, 2.1], [-3.0, 3.0, 9.0, 2.0], [-6.4, 3.4, 4.0, 2.1], [-6.4, -2.0, 6.6, 1.9]]
	_wijs("rug", Vector3(-3.4, 18.0, 0))
	if open_ <= 0.0:
		_T = t * Transform3D(Basis(Vector3.BACK, 0.42), Vector3(-2.6, 9.6, 0))
		_bol(Vector3.ZERO, Vector3(8.2, 8.0, 11.0), ROOD, "schild")
		for q: Array in stippen:
			for zij: float in ([1.0] if q[2] == 0.0 else [-1.0, 1.0]): _kleur(Vector3(q[0], q[1], q[2] * zij), Vector3.ONE * q[3], STIP, "schild")
		_patroon("schild", func(l: Vector3, k: Color) -> Color: return STIP if absf(l.z) < 0.42 else k)
		return
	for zij: float in [-1.0, 1.0]:
		_T = t * Transform3D(Basis(Vector3.UP, zij * (0.55 + open_ * 0.35)) * Basis(Vector3.RIGHT, zij * open_ * 0.35) * Basis(Vector3.BACK, -0.25 * open_), Vector3(1.0, 12.0 + open_ * 0.6, zij * (3.4 + open_ * 1.6)))
		_bol(Vector3(-6.8, -0.4, zij * 1.4), Vector3(7.8, 6.0, 5.0), ROOD, "schild%d" % zij)
		for q: Array in [[-3.0, 3.0, 4.2, 2.0], [-7.4, 4.6, 2.6, 2.0], [-10.2, 0.8, 4.6, 1.8], [-6.0, -1.4, 6.0, 1.8], [-11.6, 3.4, 1.0, 1.9], [-13.6, -1.2, 0.0, 1.8], [-11.4, -3.6, 3.4, 1.7], [-12.6, -0.6, -1.7, 2.0], [-9.4, 3.8, -1.8, 2.0], [-8.8, -3.6, -2.4, 1.9], [-5.6, 1.4, -3.4, 1.9]]: _kleur(Vector3(q[0], q[1], q[2] * zij), Vector3.ONE * q[3], STIP, "schild%d" % zij)
		_T = t
		_blad(Vector3(-5.6, 7.4 - open_, zij * (6.0 + open_ * 2.0)), Vector3(-0.75, -0.10, 0.8 * zij), Vector3(0.3, 1.0, 0), Vector3(7.6, 3.4, 0.7), VLEUGEL, "vleugel%d" % zij)

func _voet(t: Transform3D, vloer: Transform3D, i: int, zij: float, s: Dictionary) -> void:
	var stap: int = s["stap"]
	var m := Vector3(3.8 - i * 7.6, 0.0, zij * (4.6 + i * 1.6))
	var mee := ((i == 0) == (zij > 0.0)) == (stap == 1)
	if stap in [1, 2]:
		m.x += 2.0 if mee else -1.8
		if mee: m.y += 1.0
	elif stap == 3 and (i == 0) == (zij > 0.0): m.y += 1.3
	elif stap == 4 and i == 0: m.x += 3.2; m.z += zij * 0.8                                # ze zit: haar voeten steken naar voren
	var g := "voet%d%d" % [i, zij]
	_T = Transform3D.IDENTITY
	var h := t * Vector3(2.4 - i * 5.0, 4.0, zij * 4.0)
	var e := vloer * (m + Vector3(0, 1.1 + s["op"] * 0.8, 0))
	_staf(h, e, 1.3, 1.1, C["t"], g)
	_bol(e + vloer.basis * Vector3(0.9, 0, 0), Vector3(2.2, 1.2, 1.7), C["t"], g, 0.4)

## Waar het stuur is, met `hoek` hoe ver het gedraaid is.
func _om_stuur(s: Dictionary, kant: float) -> Transform3D:
	var q: Array = s["stuur"]
	return Transform3D(Basis(Vector3.BACK, float(q[4])) * Basis(Vector3.RIGHT, -float(q[3]) * kant), Vector3(q[0], q[1], q[2] * kant))

const STRAAL := 4.9
func _stuur(t: Transform3D, s: Dictionary, kant: float) -> void:
	_T = t * _om_stuur(s, kant)
	const N := 18
	for i in N:
		var a := TAU * i / N
		var b := TAU * (i + 1) / N
		_staf(Vector3(0, sin(a), cos(a)) * STRAAL, Vector3(0, sin(b), cos(b)) * STRAAL, 0.95, 0.95, STUUR, "stuur")
	_kleur(Vector3(0, STRAAL, 0), Vector3(2, 1.6, 1.5), STUUR_D, "stuur")                      # een merkje bovenaan: zo zie je dat het draait
	for h: float in [PI * 0.5 + PI, 0.12, PI - 0.12]: _staf(Vector3.ZERO, Vector3(0, sin(h), cos(h)) * (STRAAL - 0.4), 0.75, 0.75, NAAF, "spaak")
	_bol(Vector3(0.3, 0, 0), Vector3(1.0, 1.6, 1.6), NAAF, "spaak", 0.4)
	_wijs("stuur", Vector3.ZERO)
	if int(s["toet"]) > 0 and not achter:                                                    # TOET: boogjes aan weerskanten
		_T = t
		for zij: float in [-1.0, 1.0]:
			var boog := ["g...", ".g.g", ".g.g", "g..g", "...g"] if zij < 0.0 else ["...g", "g.g.", "g.g.", "g..g", "g..."]
			_plakker(Vector3(s["stuur"][0], float(s["stuur"][1]) + 2.0, zij * 10.4), boog, {"g": Color("#E8A93C")}, Vector2i.ZERO, true)
	_T = Transform3D.IDENTITY

func _arm(t: Transform3D, zij: float, a: Array, s: Dictionary, kant: float) -> void:
	var schouder := t * Vector3(3.6, 8.2, zij * 5.0)
	var hand: Vector3
	var elleboog: Vector3
	if a.is_empty():
		var h := 0.15
		hand = t * (_om_stuur(s, kant) * Vector3(0.2, sin(h) * STRAAL, cos(h) * STRAAL * zij))
		elleboog = schouder.lerp(hand, 0.5) + t.basis * Vector3(0.2, -1.4, zij * 2.4)
		if float(s["stuur"][1]) > 15.0: elleboog = schouder.lerp(hand, 0.45) + t.basis * Vector3(0.6, 0.4, zij * 2.8)
	else:
		elleboog = t * _v(a, 0, zij)
		hand = t * _v(a, 3, zij)
	var g := "arm%d" % zij
	_T = Transform3D.IDENTITY
	_staf(schouder, elleboog, 1.2, 1.05, C["t"], g)
	_staf(elleboog, hand, 1.05, 1.0, C["t"], g, 0.3)
	_bol(hand, Vector3.ONE * 1.75, WANT, g, 0.2)

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3.ZERO, Vector3(5.5, 5.3, 6.8), C["d"], "kop")
	_bol(Vector3(0.9, -1.0, 0), Vector3(5.0, 4.4, 6.6), C["d"], "kop", 1.2)
	_wijs("oog", Vector3(4.9, 0.4, 3.0))
	_wijs("oog_ver", Vector3(4.9, 0.4, -3.0))
	_wijs("bek", Vector3(5.9, -3.0, 0))
	_wijs("wang", Vector3(4.4, -2.6, 4.9))
	_wijs("wang_ver", Vector3(4.6, -2.6, -4.7))
	for zij: float in [-1.0, 1.0]: _draad([Vector3(0.4, 4.2, zij * 3.6), Vector3(1.2, 4.2 + float(s["sprie"][1]) * 0.55, zij * (4.0 + float(s["sprie"][0]) * 0.55)), Vector3(1.8, 4.6 + float(s["sprie"][1]), zij * (4.4 + float(s["sprie"][0])))], SPRIET, STIP)
	# haar pet: een platte bol, een donkere klep en een gouden plaatje
	_T = t * _stelsel(Vector3(-0.3, 4.6 + s["pet"], 0), -0.10, 0.0, 0.0)
	_bus(Vector3(0, 0.2, 0), 1.0, 4.9, 5.0, PET_D, "band", 0.5)
	_bol(Vector3(-0.2, 2.1, 0), Vector3(5.6, 2.3, 6.0), PET, "pet")
	_blad(Vector3(5.0, -0.5, 0), Vector3(1, -0.32, 0), Vector3(0, 0, 1), Vector3(2.4, 4.0, 0.7), PET_D, "klep")
	_wijs("plaatje", Vector3(5.0, 1.3, 0))

# ------------------------------------------------------------------------------ haar gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".wwww.", "wwXXww", "wXXoXw", "wXXXXw", "wwXXww", ".wwww."], [".www.", "wXXww", "wXoXw", "wXXXw", "wXXww", ".www."]],
	-1: [["......", ".wwww.", "wwwwww", "wXXoXw", "wXXXXw", ".wXXw."], [".....", ".www.", "wwwww", "wXoXw", "wXXXw", ".XXw."]],
	1: [["......", "..ww..", ".wwww.", "ww..ww", "w....w", "......"], [".....", ".www.", "ww.ww", "w...w", ".....", "....."]],
	2: [["......", "......", "wXXoXw", "wXXXXw", "wwXXww", ".wwww."], [".....", ".....", "wXoXw", "wXXXw", "wXXww", ".www."]],
	3: [["......", "......", "......", "w....w", ".wwww.", "......"], [".....", ".....", ".....", "w...w", ".www.", "....."]],
	4: [[".wwww.", "wwwwww", "wwXXww", "wwXXww", "wwwwww", ".wwww."], [".www.", "wwwww", "wwXww", "wwXww", "wwwww", ".www."]],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["MMMMM", "MtttM", ".MMM."], 2: [".lll.", "l...l"], 3: [".MM.", "MMMM", "MttM", ".MM."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#2A2126"), "o": Color.WHITE, "w": Color("#FFFAF0"), "r": Color("#E8818C"), "l": Color("#F6B8B4"), "M": Color("#D64F5E"), "t": Color("#FFC0BE"), "g": GOUD, "G": GOUD.darkened(0.22)}
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	var oog := int(p["oog"])
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)
	_erop(img, z, "plaatje", ["gg", "gG"], K, o, spiegel)
