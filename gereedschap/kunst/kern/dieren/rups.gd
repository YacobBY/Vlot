# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/_beestje.gd"
## RUPS is altijd moe en altijd hongerig. Lang en groen, met oranje laarsjes, ogen die half dicht zitten, en een geruit servet om, want je weet maar nooit wanneer er iets te eten is.
## Lopen gaat als een harmonica: lang en plat (loopA), en dan in elkaar geschoven met een bult (loopB); loopM zit ertussenin.
##   gaapt (A en B)     haar grapje: een pootje voor haar mond, en dan een gaap zo groot als haar hele hoofd
##   pop (A en B)       haar pop is een slaapzak: alleen haar gezicht steekt eruit, en ze slaapt. Hij wiebelt. Zo wordt ze een vlinder
## Later is ze een vlinder (vlinder.gd): die heeft dezelfde kop, dezelfde slaperige ogen en hetzelfde servet.
## Alles wat een houding anders maakt staat in DOE. Maten: 1 maat is hier 0,93 kunstpixel, en recht opzij 1,3.

const GROEN := [Color("#B4D84C"), Color("#8FC44F")]                 ## om en om
const LAARS := Color("#F08C46")
const SPRIET := Color("#6B4A7E")
const KNOP := Color("#F08C46")
const ZAK := Color("#B9A0E4")                   ## haar slaapzak: net zo paars als later de rand van haar vleugels
const ZAK_D := Color("#8C6FC4")
const RITS := Color("#F8D067")
const SERVET := Color("#FFFBF2")
const RUIT := Color("#E9665C")
const BLAD := Color("#3E9A6E")
const BLAD_L := Color("#9FDCA4")

## lijf: de lijn waar haar lijf langs loopt, van de hals naar de staart, in punten [x, y, z]; lid: hoe lang een ringetje is (1 = gewoon, minder = in elkaar geschoven); dik: hoe dik ze is;
## kop: waar haar kop is; knik (voorover), draai (erbij, naar de kijker) en scheef; ver en dicht: haar voorpootjes [elleboog x y z, hand x y z] vanaf haar hals; spriet: haar voelsprieten [opzij, omhoog, opzij, omhoog];
## op: van de vloer; blad: 1 een blad, 2 een blad met een hap eruit; voet: tot welk ringetje van voren af haar voeten van de vloer zijn; los: in hoeveel ringetjes.
const ARM := [1.4, -1.6, 2.6, 3.0, -2.8, 2.2]
const STIL := {"lijf": [[3.2, 11.6, 0.0], [2.0, 6.4, 0.0], [-2.8, 4.2, 0.6], [-8.8, 4.0, 2.2], [-14.2, 3.4, 5.2]], "lid": 1.0, "dik": 1.0, "kop": [5.2, 17.8, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "ver": ARM, "dicht": ARM,
	"spriet": [3, 5, 7, 7], "op": 0.0, "blad": 0, "voet": 2, "los": 6}
const DOE := {
	"kijk": {"kop": [5.4, 18.6, -0.4], "draai": -0.26, "scheef": -0.10, "spriet": [2, 6, 5, 9]},
	"praatA": {"kop": [5.5, 18.4, 0.0], "knik": -0.08, "ver": [2.2, 0.0, 3.6, 5.4, 1.4, 5.2]},
	"praatB": {"kop": [5.3, 17.6, 0.0], "knik": 0.05, "ver": [2.2, -0.6, 3.6, 5.6, -0.4, 5.0]},
	"blijA": {"kop": [5.2, 18.4, 0.5], "scheef": 0.10, "ver": [1.4, 0.4, 4.0, 3.0, 3.4, 5.8], "dicht": [1.4, 0.0, 4.0, 3.0, 2.0, 6.0], "spriet": [4, 5, 8, 6]},
	"blijB": {"kop": [5.2, 19.2, -0.5], "scheef": -0.10, "lid": 1.03, "ver": [1.4, 0.0, 4.0, 3.0, 2.0, 6.0], "dicht": [1.4, 0.4, 4.0, 3.0, 3.4, 5.8], "spriet": [3, 6, 6, 8]},
	"juichA": {"lijf": [[1.6, 15.0, 0.0], [1.4, 9.6, 0.0], [-0.8, 4.6, 0.2], [-6.6, 3.8, 1.4], [-12.0, 3.2, 4.2]], "kop": [3.0, 21.2, 0.0], "knik": -0.16, "voet": 3, "ver": [1.0, 2.0, 4.6, 1.6, 7.0, 7.8], "dicht": [1.0, 2.0, 4.6, 1.6, 7.0, 7.8], "spriet": [4, 4, 8, 3]},
	"juichB": {"lijf": [[2.4, 12.4, 0.0], [1.8, 7.4, 0.0], [-2.0, 4.2, 0.4], [-7.8, 3.9, 1.8], [-13.0, 3.3, 4.6]], "kop": [4.2, 18.4, 0.0], "knik": -0.10, "ver": [1.2, 1.4, 4.8, 2.0, 5.0, 8.4], "dicht": [1.2, 1.4, 4.8, 2.0, 5.0, 8.4], "spriet": [4, 5, 8, 5]},
	"schrikA": {"op": 4.0, "lijf": [[1.2, 12.4, 0.0], [0.4, 8.0, 0.0], [-3.0, 5.6, 0.4], [-6.6, 4.6, 1.2], [-10.0, 4.4, 2.6]], "lid": 0.72, "dik": 1.06, "kop": [1.8, 18.8, 0.0], "knik": -0.14, "ver": [1.6, 0.6, 4.2, 3.0, 4.0, 5.6], "dicht": [1.6, 0.6, 4.2, 3.0, 4.0, 5.6], "spriet": [2, 7, 3, 12]},
	"schrikB": {"lijf": [[1.4, 10.6, 0.0], [0.2, 6.2, 0.0], [-3.2, 4.6, 0.4], [-6.8, 4.2, 1.2], [-10.2, 3.8, 2.6]], "lid": 0.72, "dik": 1.06, "kop": [1.8, 16.8, 0.0], "knik": -0.08, "ver": [2.6, 0.0, 3.0, 4.6, 1.6, 2.0], "dicht": [2.6, 0.0, 3.0, 4.6, 1.6, 2.0], "spriet": [2, 7, 4, 11]},
	"sip": {"lijf": [[3.8, 6.6, 0.0], [0.6, 4.2, 0.0], [-4.6, 3.8, 0.8], [-10.2, 3.6, 2.4], [-15.2, 3.0, 5.4]], "kop": [7.0, 10.8, 0.0], "knik": 0.20, "ver": [1.0, -2.2, 2.6, 2.0, -3.6, 2.4], "dicht": [1.0, -2.2, 2.6, 2.0, -3.6, 2.4], "spriet": [5, 2, 8, -4]},
	"wijs": {"kop": [5.4, 18.0, 0.0], "draai": -0.10, "ver": [2.4, 0.2, 4.2, 4.6, 1.4, 9.4]},
	"wuifA": {"kop": [5.2, 18.2, 0.0], "scheef": 0.07, "ver": [1.2, 1.2, 4.8, 1.8, 7.0, 7.0]},
	"wuifB": {"kop": [5.2, 18.2, 0.0], "scheef": 0.03, "ver": [1.2, 1.0, 5.0, 2.0, 5.4, 9.4]},
	"zit": {"lijf": [[2.2, 9.6, 0.0], [1.2, 5.0, 0.0], [-2.6, 4.2, 2.0], [-4.0, 3.8, 7.0], [0.4, 3.2, 10.8]], "kop": [4.2, 15.8, 0.0]},
	"loopA": {"lijf": [[9.0, 6.4, 0.0], [3.6, 3.9, 0.0], [-3.6, 3.7, 0.0], [-10.8, 3.6, 0.0], [-17.4, 2.9, 0.0]], "lid": 1.22, "dik": 0.94, "kop": [12.6, 10.6, 0.0], "knik": 0.08, "voet": 1, "ver": [1.8, -1.8, 2.2, 3.4, -3.4, 2.0], "dicht": [1.8, -1.8, 2.2, 3.4, -3.4, 2.0], "spriet": [4, 3, 8, 3]},
	"loopM": {"lijf": [[6.0, 8.0, 0.0], [2.4, 4.6, 0.0], [-3.2, 4.4, 0.0], [-9.0, 4.2, 0.0], [-14.2, 3.2, 0.0]], "kop": [8.8, 13.2, 0.0], "voet": 1, "spriet": [3, 5, 7, 6]},
	"loopB": {"lijf": [[5.6, 9.0, 0.0], [3.0, 5.0, 0.0], [-1.6, 12.4, 0.0], [-7.0, 12.6, 0.0], [-10.6, 3.4, 0.0]], "los": 7, "lid": 0.70, "dik": 1.04, "kop": [8.0, 14.6, 0.0], "knik": -0.04, "voet": 1, "spriet": [3, 6, 5, 9]},
	"hap1": {"kop": [5.6, 17.4, 0.0], "knik": 0.06, "ver": [2.6, -0.8, 4.2, 7.0, -0.4, 3.6], "dicht": [2.6, -0.8, 4.2, 7.0, -0.4, 3.6], "blad": 1},
	"hap2": {"kop": [5.8, 17.6, 0.0], "knik": 0.02, "ver": [2.6, -0.2, 4.2, 6.8, 0.6, 3.6], "dicht": [2.6, -0.2, 4.2, 6.8, 0.6, 3.6], "blad": 2},
	"slaaptA": {"lijf": [[6.0, 4.4, -3.4], [0.6, 4.0, -6.6], [-5.4, 3.8, -3.6], [-5.6, 3.6, 3.4], [0.6, 3.2, 7.4]], "kop": [7.6, 6.8, 1.0], "knik": 0.14, "scheef": 0.20, "voet": 0, "spriet": [5, 2, 8, -3]},
	"slaaptB": {"lijf": [[6.0, 4.6, -3.4], [0.6, 4.3, -6.6], [-5.4, 4.1, -3.6], [-5.6, 3.9, 3.4], [0.6, 3.4, 7.4]], "dik": 1.05, "kop": [7.6, 7.1, 1.0], "knik": 0.11, "scheef": 0.20, "voet": 0, "spriet": [5, 2, 8, -2]},
	"popA": {"pop": 0.07, "scheef": 0.10, "spriet": [5, 1, 8, -3]}, "popB": {"pop": -0.07, "scheef": -0.02, "spriet": [5, 2, 8, -2]},
	"gaaptA": {"kop": [4.6, 18.8, 0.0], "knik": -0.16, "ver": [3.0, 0.6, 3.6, 6.6, 3.4, 2.2], "spriet": [4, 4, 8, 4]},
	"gaaptB": {"lijf": [[2.6, 11.4, 0.0], [1.6, 6.4, 0.0], [-3.0, 4.2, 0.6], [-8.8, 4.0, 2.2], [-14.0, 3.4, 5.2]], "kop": [3.6, 18.2, 0.0], "knik": -0.30, "ver": [1.0, 1.4, 4.8, 1.4, 4.6, 9.0], "dicht": [1.0, 1.4, 4.8, 1.4, 4.6, 9.0], "spriet": [5, 3, 9, 0]},
}

func _init(_pak := "") -> void:
	groot = 0.62
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#C3E05A"), "d": Color("#7FB34A"), "e": Color("#F6A88E"), "l": Color("#F0F3B0"), "t": LAARS},
		"loop": [0.62, 0.34, 0.6],                    # ze komt er wel, maar ze heeft geen haast
		"staat": "twee",
		"plek": "moestuin",
		"eigen": {"gaaptA": {"oog": 3, "mond": 3}, "gaaptB": {"oog": 3, "mond": 1}, "popA": {"oog": 3}, "popB": {"oog": 3}}.merged(ZITTEND),
		"ook": ZIT_OOK,
	}

func _begin(naam: String) -> Dictionary:
	var s := _stand_van(naam, STIL, DOE)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB", "blijA", "blijB", "gaaptA"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

func model() -> void:
	var s := doet
	if s.has("pop"): return _pop(s)
	var schuif := Transform3D(Basis.IDENTITY, Vector3(3.6, s["op"], 0))
	_T = schuif
	var hals := _lijf(s)
	var naar: float = 0.56 if not achter else -0.30
	_T = schuif
	_armen(Transform3D(Basis(Vector3.UP, -naar), hals), s)
	var k: Array = s["kop"]
	var kop := Vector3(k[0], k[1], k[2])
	if achter: kop += Vector3(-0.8, -0.6, 0)
	_servet(schuif * Transform3D(Basis(Vector3.UP, -naar), hals.lerp(kop, 0.28)))
	_kop(schuif * _stelsel(kop, s["knik"], (0.58 + s["draai"]) if not achter else (-0.38 - s["draai"]), s["scheef"]), s)
	_T = Transform3D.IDENTITY
	_wijs("rug", schuif * (_langs(s["lijf"], 0.5) + Vector3(0, 4.4, 0)))
	_ruim.assign([Vector3(0, 32, 0), Vector3(-16, 0, 0), Vector3(16, 0, 0), Vector3(0, 0, 14)])

## Haar pop: een slaapzak die om haar heen gedraaid zit, met een rits. Hij wiebelt op zijn ronde onderkant.
func _pop(s: Dictionary) -> void:
	var kant := 1.0 if not achter else -1.0
	var t := _stelsel(Vector3.ZERO, 0.0, 0.62 if not achter else -0.46, float(s["pop"]) * kant)
	_T = t
	_bol(Vector3(0, 8.6, 0), Vector3(6.6, 8.6, 7.4), ZAK, "zak")
	_bol(Vector3(0.4, 14.0, 0), Vector3(6.4, 6.0, 7.2), ZAK, "zak", 2.0)
	_patroon("zak", func(l: Vector3, k: Color) -> Color:
		if l.x > 5.0 and absf(l.z) < 0.55 and l.y < 11.0: return RITS                             # de rits
		return ZAK_D if fposmod(l.y * 0.27 + sin(atan2(l.z, l.x) * 2.0) * 0.16, 1.0) < 0.22 else k)
	_bol(Vector3(3.0, 15.0, 0), Vector3(4.4, 5.2, 6.4), ZAK_D, "rand")                         # de rand om haar gezicht
	_wijs("rug", Vector3(0, 20.0, 0))
	_kop(t * _stelsel(Vector3(2.8 if not achter else 0.0, 15.4, 0), 0.06, 0.0, float(s["scheef"]) * kant) * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.86), Vector3.ZERO), s)
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 32, 0), Vector3(-12, 0, 12), Vector3(12, 0, -12), Vector3(8, 0, 8)])

static func _langs(l: Array, t: float) -> Vector3:
	var u := clampf(t, 0.0, 1.0) * (l.size() - 1)
	var a := mini(int(u), l.size() - 2)
	return _v(l[a]).cubic_interpolate(_v(l[a + 1]), _v(l[maxi(a - 1, 0)]), _v(l[mini(a + 2, l.size() - 1)]), u - a)

## Haar lijf: ringetjes langs een lijn, om en om licht en donker, met een lichte buik en aan elk ringetje twee laarsjes. Geeft terug waar haar hals is.
func _lijf(s: Dictionary) -> Vector3:
	var n: int = s["los"]
	var t0 := _T
	for i in range(n - 1, -1, -1):
		var t := float(i) / (n - 1)
		var m := _langs(s["lijf"], t)
		var w := (_langs(s["lijf"], minf(t + 0.05, 1.0)) - _langs(s["lijf"], maxf(t - 0.05, 0.0))).normalized()
		var r := lerpf(4.3, 3.1, pow(t, 2.0)) * float(s["dik"])
		var g := "ring%d" % i
		_T = t0 * Transform3D(_vlak(w, Vector3(0, 1, 0) if absf(w.y) < 0.9 else Vector3(1, 0, 0)), m)
		_bol(Vector3.ZERO, Vector3(3.3 * float(s["lid"]), r, r), GROEN[i % 2], g)
		_T = t0
		if i >= int(s["voet"]):
			_kleur(m + Vector3(0, -r * 1.05, 0), Vector3(5, r * 0.55, 9), C["l"], g)
			var dw := w.cross(Vector3.UP).normalized()
			for kant: float in [-1.0, 1.0]: _bol(Vector3(m.x, 0.9 + (m.y - r) * 0.35, m.z) + dw * kant * r * 0.66 + Vector3(0.5, 0, 0), Vector3(1.5, 1.2, 1.25), LAARS, "laars%d%d" % [i, kant])
		else: _kleur(m + Vector3(r * 1.1, 0, 0), Vector3(r * 0.75, 5, r * 0.8), C["l"], g)
	_T = t0
	return _v(s["lijf"][0])

func _armen(t: Transform3D, s: Dictionary) -> void:
	var t0 := _T
	for kant: float in [-1.0, 1.0]:
		var a: Array = s["ver"] if kant < 0.0 else s["dicht"]
		_T = t0 * t
		var van := Vector3(0.6, 0.4, kant * 3.2)
		var e := van + _v(a, 0, kant)
		var h := van + _v(a, 3, kant)
		var g := "arm%d" % kant
		_staf(van, e, 1.15, 1.05, GROEN[0], g)
		_staf(e, h, 1.05, 1.05, GROEN[0], g, 0.3)
		_bol(h, Vector3.ONE * 1.6, LAARS, g, 0.2)
	if int(s["blad"]) > 0 and not achter:
		_T = t0 * t
		var langs := Vector3(0.10, 0.22, 1.0)
		var m := Vector3(8.8, 0.6 if s["blad"] == 1 else 1.6, 0)
		if s["blad"] == 1: _blad(m, langs, Vector3(0.2, 1, 0), Vector3(7.4, 3.5, 0.8), BLAD, "blad")
		else:                                                                               # er is een hap uit
			for kant: float in [-1.0, 1.0]: _blad(m + Vector3(0, 0.5 + kant * 0.9, kant * 4.3), langs, Vector3(0.2, 1, 0), Vector3(3.2, 2.9, 0.8), BLAD, "blad")
			_blad(m + Vector3(0, -1.9, 0), langs, Vector3(0.2, 1, 0), Vector3(5.0, 1.6, 0.8), BLAD, "blad")
		_T = t0 * t * Transform3D(_vlak(langs, Vector3(0.2, 1, 0)), m)
		_patroon("blad", func(l: Vector3, k: Color) -> Color: return BLAD_L if absf(l.y) < 0.55 or fposmod(l.x * 0.36 + absf(l.y) * 0.30, 1.0) < 0.20 else k)
	_T = t0

## Haar servet: wit met rode ruiten, als een slab onder haar kin. In haar nek zit een knoopje.
func _servet(t: Transform3D) -> void:
	_T = t
	if not achter:
		_blad(Vector3(4.6, -1.0, 0), Vector3(0, 0, 1), Vector3(-0.35, 1, 0), Vector3(5.0, 3.5, 1.0), SERVET, "servet")
		_patroon("servet", func(l: Vector3, k: Color) -> Color: return RUIT if fposmod(floorf(l.z * 0.62) + floorf(l.y * 0.62 + l.z * 0.0), 2.0) < 0.5 else k)
	else:
		for kant: float in [-1.0, 1.0]: _blad(Vector3(-4.4, 1.2, kant * 1.9), Vector3(0, 0.45, kant), Vector3(0, 1, 0), Vector3(2.2, 1.3, 0.8), SERVET, "servet")
		_bol(Vector3(-4.7, 0.9, 0), Vector3(1.0, 1.0, 1.0), RUIT, "servet2")
	_T = Transform3D.IDENTITY

## Haar kop: een grote ronde bol met een lichte snuit, twee voelsprieten, en ogen die half dicht zitten.
func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: Color = C["b"]
	_bol(Vector3.ZERO, Vector3(5.8, 5.7, 6.9), b, "kop")
	_bol(Vector3(1.0, -1.5, 0), Vector3(5.1, 4.4, 6.9), b, "kop", 1.5)
	_wijs("oog", Vector3(5.1, 1.2, 3.2))
	_wijs("oog_ver", Vector3(5.1, 1.2, -3.2))
	_wijs("bek", Vector3(6.1, -2.8, 0))
	_wijs("wang", Vector3(4.6, -2.0, 5.3))
	_wijs("wang_ver", Vector3(4.8, -2.0, -5.1))
	var q: Array = s["spriet"]
	for kant: float in [-1.0, 1.0]:
		var van := Vector3(0.4, 5.0, kant * 2.2)
		_draad([van, van + Vector3(0.6, q[1], kant * float(q[0]) * 0.8), van + Vector3(1.4, q[3], kant * float(q[2]) * 0.8)], SPRIET, KNOP)

# ------------------------------------------------------------------------------ haar gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]: haar oogleden hangen altijd een eindje omlaag, behalve als ze schrikt
	0: [[".dddd.", "dddddd", "LLLLLL", "wXXoXw", "wXXXXw", ".wXXw."], [".ddd.", "ddddd", "LLLLL", "wXoXw", "wXXXw", ".wXw."]],
	-1: [[".dddd.", "dddddd", "dddddd", "LLLLLL", "wXXoXw", ".XXXX."], [".ddd.", "ddddd", "ddddd", "LLLLL", "wXoXw", ".XXX."]],
	1: [["......", "......", ".LLLL.", "LL..LL", "L....L", "......"], [".....", ".....", ".LLL.", "LL.LL", "L...L", "....."]],
	2: [[".dddd.", "dddddd", "ddddLL", "LLLLXw", "wXoXXw", ".wXXw."], [".ddd.", "ddddd", "LLddd", "wXLLL", "wXoXw", ".wXw."]],
	3: [["......", ".dddd.", "dddddd", "LddddL", ".LLLL.", "......"], [".....", ".ddd.", "ddddd", "LdddL", ".LLL.", "....."]],
	4: [[".wwww.", "wwwwww", "wwXXww", "wwXXww", "wwwwww", ".wwww."], [".www.", "wwwww", "wwXww", "wwXww", "wwwww", ".www."]],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["mmmmm", "mMMMm", ".ttt."], 2: [".lll.", "l...l"], 3: [".mm.", "mMMm", ".mm."]}
const GAAP := [".mmmm.", "mMMMMm", "mMMMMm", "mMMMMm", "mttttm", ".mttm."]

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var b: Color = C["b"]
	var K := {"X": Color("#33302A"), "o": Color.WHITE, "w": Color("#FFFDF4"), "d": b.darkened(0.20), "L": Color("#4A5A2A"), "r": C["e"], "l": Color("#5C6E2E"), "m": Color("#7A2C34"), "M": Color("#5E2029"), "t": TONG}
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	var oog := int(p["oog"])
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if _kas[0] == "gaaptB": _rij(img, z, "bek", GAAP, K, o, spiegel, Vector2i(0, 0))
	else: _rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)
