# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_beestje.gd"
## SPIN, breister van webben. Een donker, rond, zacht bolletje met acht gebreide kousen in acht kleuren, een leesbril, een gebreid truitje om haar achterlijf, en op haar kop een knot wol waar haar breinaalden in steken.
##   breit (A en B)     haar grapje: de naalden gaan uit haar knot, en ze breit een web, steek voor steek
##   bungelt (A en B)   ze hangt aan een draad (het anker `draad` zegt waar die vastzit; de draad zelf tekent het spel) en trappelt
## Alles wat een houding anders maakt staat in DOE. Maten: 1 maat is hier 0,9 kunstpixel, en recht opzij 1,25.

const WOL := Color("#F8EAD2")
const WOL_D := Color("#DDBE98")
const NAALD := Color("#DDA262")
const KNOPJE := [Color("#F2C14E"), Color("#EE7B68")]
const BRIL := Color("#F0B94A")
const WEB := Color("#FFFFFF")
const WEB_D := Color("#A898C6")
const KOEK := Color("#DDA55E")
const KOEK_D := Color("#A56B3C")
## van links naar rechts zoals je haar van voren ziet: een regenboog van kousen
const KOUS := [Color("#E9655A"), Color("#F39A4C"), Color("#F5D055"), Color("#7EC36C"), Color("#4FBDB2"), Color("#5A95DA"), Color("#9C7AD2"), Color("#F08FB6")]

## Een poot per paar, van voren naar achteren: [heup x y z, knie x y z, voet x y z], z = naar buiten. De voet staat op de vloer, en blijft daar als haar lijf beweegt.
const POOT := [
	[3.6, 5.2, 4.6, 7.6, 8.0, 7.6, 10.4, 0.0, 6.6],
	[1.2, 5.6, 5.6, 4.0, 10.6, 10.6, 5.6, 0.0, 11.0],
	[-1.6, 6.0, 5.6, -1.6, 12.6, 12.0, -2.0, 0.0, 14.4],
	[-4.2, 6.4, 5.0, -7.2, 14.0, 11.8, -8.8, 0.0, 15.8],
]
## op: van de vloer; laag: haar lijf zakt; helt: voorover; rol: opzij; draai: erbij; kop: [vooruit, omhoog, opzij]; knik en scheef van haar kop; stap: 1 en 2 is een pas, 3 ertussenin;
## d0 tot d3 en v0 tot v3: een poot die iets anders doet [knie x y z, voet x y z], d = de kant die je ziet; die poot hangt dan aan haar lijf, niet aan de vloer;
## naalden: "knot", "hand" of "los" (ze vliegen omhoog); wijd: haar poten staan verder uit elkaar; knie: haar knieen gaan omhoog of omlaag; koek: ze heeft een koekje; web: hoe ver haar breiwerk is.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "scheef": 0.0, "stap": 0, "naalden": "knot", "wijd": 0.0, "knie": 0.0, "koek": 0, "web": 0}
const DOE := {
	"kijk": {"draai": -0.24, "scheef": -0.10, "kop": [0.2, 0.6, -0.6]},
	"praatA": {"laag": -0.5, "kop": [0.3, 0.5, 0.0], "knik": -0.08, "v0": [8.4, 8.6, 8.4, 12.4, 6.6, 9.6]},
	"praatB": {"kop": [0.2, -0.3, 0.0], "knik": 0.04, "v0": [8.4, 8.0, 8.4, 12.6, 4.6, 9.0]},
	"blijA": {"laag": -0.4, "rol": 0.08, "scheef": 0.08, "d1": [4.0, 12.0, 11.0, 5.0, 16.6, 14.4], "v1": [4.0, 11.4, 11.0, 5.0, 15.0, 15.0]},
	"blijB": {"laag": -0.9, "op": 0.6, "rol": -0.08, "scheef": -0.08, "d1": [4.0, 11.4, 11.0, 5.0, 15.0, 15.0], "v1": [4.0, 12.0, 11.0, 5.0, 16.6, 14.4]},
	"juichA": {"op": 4.6, "knik": -0.14, "kop": [0.0, 0.8, 0.0], "d1": [3.6, 13.0, 9.6, 4.0, 21.0, 11.4], "v1": [3.6, 13.0, 9.6, 4.0, 21.0, 11.4], "d2": [-2.0, 13.8, 12.0, -2.0, 20.6, 16.4], "v2": [-2.0, 13.8, 12.0, -2.0, 20.6, 16.4], "wijd": 1.0},
	"juichB": {"laag": 0.6, "knik": -0.10, "d1": [4.0, 12.2, 11.0, 4.8, 18.4, 14.4], "v1": [4.0, 12.2, 11.0, 4.8, 18.4, 14.4], "d2": [-2.0, 12.6, 13.0, -2.0, 17.0, 18.0], "v2": [-2.0, 12.6, 13.0, -2.0, 17.0, 18.0]},
	"schrikA": {"op": 5.0, "helt": -0.10, "kop": [-0.6, 1.0, 0.0], "wijd": 2.6, "knie": 2.0, "naalden": "los"},
	"schrikB": {"laag": 0.8, "helt": -0.06, "kop": [-0.8, 0.0, 0.0], "wijd": -1.4, "knie": 1.0, "d0": [9.0, 6.0, 7.4, 9.6, 5.0, 3.6], "v0": [9.0, 6.0, 7.4, 9.6, 5.0, 3.6]},
	"sip": {"laag": 2.6, "helt": 0.06, "kop": [0.8, -0.6, 0.0], "knik": 0.16, "knie": -2.4, "wijd": 1.4},
	"wijs": {"rol": -0.05, "draai": -0.06, "scheef": -0.05, "v1": [4.6, 9.6, 11.6, 6.0, 9.6, 20.4]},
	"wuifA": {"rol": 0.05, "scheef": 0.06, "v1": [4.0, 12.4, 10.6, 4.4, 20.6, 10.6]},
	"wuifB": {"rol": 0.03, "scheef": 0.02, "v1": [4.0, 12.0, 11.4, 4.4, 18.6, 16.4]},
	"zit": {"laag": 3.6, "wijd": 1.0, "knie": -0.6},
	"loopA": {"stap": 1, "rol": 0.03, "kop": [0.3, 0.0, 0.0]},
	"loopM": {"stap": 3, "laag": -0.7, "kop": [0.3, 0.2, 0.0]},
	"loopB": {"stap": 2, "rol": -0.03, "kop": [0.3, 0.0, 0.0]},
	"hap1": {"koek": 1, "d0": [8.6, 5.0, 7.0, 11.4, 5.8, 2.6], "v0": [8.6, 5.0, 7.0, 11.4, 5.8, 2.6], "knik": 0.06},
	"hap2": {"koek": 2, "d0": [8.4, 5.4, 7.0, 10.8, 6.6, 2.4], "v0": [8.4, 5.4, 7.0, 10.8, 6.6, 2.4], "knik": -0.02, "kop": [0.2, 0.3, 0.0]},
	"slaaptA": {"laag": 4.4, "kop": [0.6, -1.0, 0.6], "knik": 0.14, "scheef": 0.16, "knie": -4.4, "wijd": 2.0},
	"slaaptB": {"laag": 4.0, "kop": [0.6, -0.8, 0.6], "knik": 0.12, "scheef": 0.16, "knie": -4.4, "wijd": 2.0},
	"breitA": {"laag": -4.0, "knie": 1.6, "knik": 0.10, "naalden": "hand", "web": 1, "d0": [7.4, 2.2, 8.4, 11.0, 3.0, 6.0], "v0": [7.4, 1.8, 8.4, 11.0, 1.6, 6.6]},
	"breitB": {"laag": -3.6, "knie": 1.4, "knik": 0.12, "scheef": 0.05, "naalden": "hand", "web": 2, "d0": [7.4, 1.8, 8.4, 11.0, 1.6, 6.6], "v0": [7.4, 2.2, 8.4, 11.0, 3.0, 6.0]},
	"bungeltA": {"op": 11.0, "d0": [6.6, 6.6, 7.0, 8.0, -3.4, 5.4], "v0": [6.6, 6.6, 7.0, 9.6, -1.4, 7.4], "d1": [3.0, 9.6, 10.4, 4.0, -1.2, 10.0], "v1": [3.0, 9.6, 10.4, 4.0, 1.2, 12.4], "d2": [-2.0, 11.8, 12.0, -2.0, 1.4, 12.6], "v2": [-2.0, 11.8, 12.0, -2.0, 4.0, 15.4], "d3": [-6.0, 13.0, 11.0, -7.0, 3.4, 12.4], "v3": [-6.0, 13.0, 11.0, -7.0, 6.0, 15.0]},
	"bungeltB": {"op": 11.0, "rol": 0.06, "d0": [6.6, 6.6, 7.0, 9.6, -1.4, 7.4], "v0": [6.6, 6.6, 7.0, 8.0, -3.4, 5.4], "d1": [3.0, 9.6, 10.4, 4.0, 1.2, 12.4], "v1": [3.0, 9.6, 10.4, 4.0, -1.2, 10.0], "d2": [-2.0, 11.8, 12.0, -2.0, 4.0, 15.4], "v2": [-2.0, 11.8, 12.0, -2.0, 1.4, 12.6], "d3": [-6.0, 13.0, 11.0, -7.0, 6.0, 15.0], "v3": [-6.0, 13.0, 11.0, -7.0, 3.4, 12.4]},
}

func _init(_pak := "") -> void:
	groot = 0.60
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#6C5F7C"), "d": Color("#4E4460"), "e": Color("#EFA0B2"), "l": Color("#D5C8E0"), "t": Color("#6C5F7C")},
		"loop": [1.1, 0.24, 1.0],                     # acht poten: vlug en zonder wip
		"staat": "twee",
		"plek": "moestuin",
		"ankers": ["draad"],
		"eigen": {"breitA": {"oog": -1}, "breitB": {"oog": -1, "mond": 1}, "bungeltA": {}, "bungeltB": {"oog": 1, "mond": 1}}.merged(ZITTEND),
		"ook": {"hangt": "bungeltA"}.merged(ZIT_OOK),
	}

func _begin(naam: String) -> Dictionary: return _stand_van(naam, STIL, DOE)

func model() -> void:
	var s := doet
	var draai: float = (0.66 + s["draai"]) if not achter else (-0.56 - s["draai"])
	var kant := 1.0 if not achter else -1.0                                                # van achteren doet ze het gebaar aan dezelfde kant van het beeld
	var t := _stelsel(Vector3(0, s["op"] - s["laag"], 0), s["helt"], draai, s["rol"] * kant)
	var vloer := Transform3D(Basis(Vector3.UP, -draai), Vector3.ZERO)
	# haar achterlijf, met een gebreid truitje: twee zigzaggen
	_T = t
	var m := Vector3(-6.0, 8.0, 0)
	_bol(m, Vector3(6.6, 6.0, 7.0), C["b"], "lijf")
	_wijs("rug", m + Vector3(0, 6.2, 0))
	_wijs("draad", m + Vector3(0, 6.0, 0))
	_T = t * Transform3D(Basis.IDENTITY, m)
	_patroon("lijf", _truitje)
	for zij: float in [-1.0, 1.0]:
		for i in 4: _poot(t, vloer, i, zij, kant, s)
	var k: Array = s["kop"]
	_kop(t * _stelsel(Vector3(2.0 + k[0], 8.6 + k[1], k[2] * kant), s["knik"], 0.0, s["scheef"] * kant), s)
	_T = t
	if s["naalden"] == "hand": _breiwerk(s, kant)
	if int(s["koek"]) > 0:
		_bol(Vector3(12.0, 6.4 if s["koek"] == 1 else 7.0, 0), Vector3(1.3, 2.5, 2.6), KOEK, "koek")
		for q: Vector3 in [Vector3(13.2, 7.6, 0.9), Vector3(13.2, 6.0, -1.0), Vector3(13.2, 5.6, 1.0)]: _kleur(q, Vector3.ONE * 0.7, KOEK_D, "koek")
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 30, 0), Vector3(-15, 0, 15), Vector3(15, 0, -15), Vector3(13, 0, 13)])

## Twee zigzaggen om haar achterlijf, zoals in een trui.
func _truitje(l: Vector3, k: Color) -> Color:
	var om := atan2(l.z, l.y) * 7.0 / TAU
	var tand := absf(fposmod(om, 1.0) - 0.5) * 2.0
	var x := -l.x + tand * 2.4
	return WOL if (x > 1.2 and x < 2.6) else (KOUS[4].lerp(Color.WHITE, 0.15) if x > 3.9 and x < 5.3 else k)

func _poot(t: Transform3D, vloer: Transform3D, i: int, zij: float, kant: float, s: Dictionary) -> void:
	var naam := "%s%d" % ["d" if zij * kant > 0.0 else "v", i]
	var q: Array = POOT[i]
	var knie := _v(q, 3, zij)
	var voet := _v(q, 6, zij)
	knie += Vector3(0, s["knie"], float(s["wijd"]) * zij * 0.6)
	voet.z += float(s["wijd"]) * zij
	var los: bool = s.has(naam)
	if los:
		knie = _v(s[naam], 0, zij)
		voet = _v(s[naam], 3, zij)
	var stap: int = s["stap"]
	if stap in [1, 2]:
		var mee := ((i % 2 == 0) == (zij > 0.0)) == (stap == 1)
		voet.x += 2.0 if mee else -1.8
		knie.x += 1.3 if mee else -1.0
		if mee: voet.y += 1.0
	elif stap == 3 and (i % 2 == 0) == (zij > 0.0): voet.y += 1.6; knie.y += 0.8
	var g := "poot_" + naam
	var stof: Color = KOUS[(3 - i) if zij * kant > 0.0 else (4 + i)]
	_T = Transform3D.IDENTITY
	var h := t * _v(q, 0, zij)
	var n := t * knie
	var e := t * voet if los else vloer * (voet + Vector3(0, 1.2 + s["op"] * 0.7, 0))
	_staf(h, n, 1.10, 1.00, C["t"], g)
	var w := n.lerp(e, 0.16)
	_staf(n, w, 1.0, 1.0, C["t"], g, 0.3)
	_staf(w, e, 1.40, 1.25, stof, g, 0.3)
	_kleur(w, Vector3.ONE * 1.75, stof.lerp(Color.WHITE, 0.50), g)                          # het boord
	_bol(e + (vloer.basis * Vector3(0.9, 0.0, 0.3 * zij) if not los else Vector3.ZERO), Vector3(1.9, 1.25, 1.45), stof, g, 0.4)

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: Color = C["b"]
	_bol(Vector3(0, 0.3, 0), Vector3(6.5, 7.0, 8.2), b, "kop")
	_bol(Vector3(1.0, -1.8, 0), Vector3(5.8, 5.2, 7.9), b, "kop", 1.5)
	_kleur(Vector3(6.6, -0.5, 0), Vector3(4.8, 5.8, 7.1), C["l"], "kop")
	_wijs("oog", Vector3(5.5, 2.2, 3.5))
	_wijs("oog_ver", Vector3(5.5, 2.2, -3.5))
	_wijs("neus", Vector3(6.4, 2.2, 0))
	_wijs("bek", Vector3(6.8, -3.0, 0))
	_wijs("wang", Vector3(5.0, -2.4, 5.6))
	_wijs("wang_ver", Vector3(5.2, -2.4, -5.4))
	# haar knot wol, met de naalden erin
	_bol(Vector3(-1.6, 9.2, 0), Vector3(3.4, 3.2, 3.9), WOL, "knot")
	_T = t * Transform3D(Basis(Vector3.RIGHT, 0.5) * Basis(Vector3.BACK, 0.3), Vector3(-1.6, 9.2, 0))
	_patroon("knot", func(l: Vector3, k: Color) -> Color: return WOL_D if fposmod(l.z * 0.42 + 0.1, 1.0) < 0.34 else k)
	_T = t
	match s["naalden"]:
		"knot":
			_draad([Vector3(-0.8, 7.0, 7.6), Vector3(-2.2, 13.6, -6.8)], NAALD, KNOPJE[0])
			_draad([Vector3(-0.8, 7.0, -7.6), Vector3(-2.2, 13.6, 6.8)], NAALD, KNOPJE[1])
		"los":
			_draad([Vector3(-1.4, 14.6, 1.6), Vector3(-1.4, 21.6, 9.0)], NAALD, KNOPJE[1])
			_draad([Vector3(-1.4, 14.6, -1.6), Vector3(-1.4, 21.6, -9.0)], NAALD, KNOPJE[0])

## Ze breit een web: twee naalden die elkaar kruisen, een draad uit haar knot, en eronder het stuk dat al klaar is.
func _breiwerk(s: Dictionary, kant: float) -> void:
	var b: bool = s["web"] == 2
	var x := 12.0
	var mid := Vector3(x, 3.4, 0)
	var lang := 10.6 if b else 9.8
	var stralen: Array = []
	for i in 4:
		var h := (i - 1.5) * 0.76 + (0.05 if b else -0.05)
		stralen.append(Vector3(0.4, -cos(h) * lang, sin(h) * lang))
	for laag in 2:                                                                          # eerst een schaduw, dan zie je haar web ook voor iets lichts
		var af := Vector3(0, -1.1, 0) if laag == 0 else Vector3.ZERO
		var k := WEB_D if laag == 0 else WEB
		for ring: float in ([1.0] if laag == 0 else [0.52, 1.0]):
			for i in 3:
				var p0: Vector3 = stralen[i] * ring
				var p1: Vector3 = stralen[i + 1] * ring
				_draad([mid + p0 + af, mid + (p0 + p1) * 0.5 * 0.86 + af, mid + p1 + af], k)
		for st: Vector3 in stralen: if laag == 1: _draad([mid, mid + st], k)
	_draad([Vector3(0.0, 17.4, 3.0 * kant), Vector3(4.0, 14.0, 9.4 * kant), Vector3(10.0, 7.0, 8.2 * kant), mid + Vector3(0.4, 1.4, 0.0)], WOL)
	_draad([Vector3(x + 0.6, 2.2, -7.0), Vector3(x + 1.0, 6.8 if b else 5.4, 4.6)], NAALD, KNOPJE[0])
	_draad([Vector3(x + 0.6, 2.2, 7.0), Vector3(x + 1.0, 5.4 if b else 6.8, -4.6)], NAALD, KNOPJE[1])

# ------------------------------------------------------------------------------ haar gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver], met haar bril erom
	0: [[".ggggg.", "gwXXXwg", "gXXooXg", "gXXooXg", "gXXXXXg", "gwXXXwg", ".ggggg."], [".gggg.", "gwXXwg", "gXXoXg", "gXXoXg", "gXXXXg", "gwXXwg", ".gggg."]],
	-1: [[".ggggg.", "gwwwwwg", "gwXXXwg", "gXXooXg", "gXXXXXg", "gXXXXXg", ".ggggg."], [".gggg.", "gwwwwg", "gwXXwg", "gXXoXg", "gXXXXg", "gXXXXg", ".gggg."]],
	1: [[".ggggg.", "gbbbbbg", "gbXXXbg", "gXXbXXg", "gXbbbXg", "gbbbbbg", ".ggggg."], [".gggg.", "gbbbbg", "gbXXbg", "gXXXXg", "gXbbXg", "gbbbbg", ".gggg."]],
	2: [[".ggggg.", "gdddddg", "gdddddg", "gXXooXg", "gXXXXXg", "gwXXXwg", ".ggggg."], [".gggg.", "gddddg", "gddddg", "gXXoXg", "gXXXXg", "gwXXwg", ".gggg."]],
	3: [[".ggggg.", "gbbbbbg", "gbbbbbg", "gXbbbXg", "gXXXXXg", "gbXXXbg", ".ggggg."], [".gggg.", "gbbbbg", "gbbbbg", "gXbbXg", "gXXXXg", "gbXXbg", ".gggg."]],
	4: [[".ggggg.", "gwwwwwg", "gwwwwwg", "gwXXwwg", "gwXXwwg", "gwwwwwg", ".ggggg."], [".gggg.", "gwwwwg", "gwwwwg", "gwXXwg", "gwXXwg", "gwwwwg", ".gggg."]],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["mmmmm", ".mtm."], 2: [".lll.", "l...l"], 3: [".mmm.", ".mtm.", ".mmm."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var licht: Color = C["l"]
	var K := {"X": Color("#2F2536"), "o": Color.WHITE, "w": Color("#FFFDF6"), "g": BRIL, "r": C["e"], "l": Color("#5B3A5E"), "m": Color("#70294F"), "t": TONG, "b": licht, "d": licht.darkened(0.16)}
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	var oog := int(p["oog"])
	_erop(img, z, "neus", ["gg"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1))
