# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## HAMSTER (voor alle spellen): bakker in het klein. Goudgeel en rond, met wangen die altijd vol zitten, meel op zijn neus, een blauw geruit schort en een scheef mutsje.
##   propt (A en B)   er gaat een heel bolletje in: bij A zit het voor zijn mond, bij B zit het in zijn wangen, en die zijn dan twee keer zo dik
##   niest (A en B)   het meel kriebelt: hatsjoe, een witte wolk
##   kauwt (A en B)   er zit altijd nog wat in: zijn wangen gaan op en neer (dat doet het spel ook uit zichzelf)
##   slikt (A, M, B)  alles wat in zijn wangen zit in een keer door: bol, een bult in zijn keel, en dan zijn ze leeg. Hij blijft op B (Klopt, zaak 2)
##   bolletje         hij houdt een warm bolletje vast, en kijkt ernaar
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
## Met een blad papier in zijn poten: hamster@blad.gd.

const SCHORT := Color("#8FBFE6")
const SCHORT_L := Color("#D5E8F6")
const SCHORT_D := Color("#6397C6")
const MUTS := Color("#FFFDF8")
const MEEL := Color("#FFFFFF")
const POOT := Color("#F3B9A4")
const BROOD := Color("#B96F35")
const BROOD_L := Color("#E3A65C")

## [elleboog, hand] vanaf het midden van zijn lijf, voor de arm aan jouw kant; aan de andere kant gespiegeld.
const ARM := {
	"buik": [Vector3(2.4, 1.4, 8.0), Vector3(6.8, 0.6, 4.4)],
	"hangt": [Vector3(0.8, 1.2, 8.4), Vector3(2.6, -2.4, 8.6)],
	"slap": [Vector3(1.0, 0.8, 7.8), Vector3(3.0, -3.4, 7.6)],
	"bol": [Vector3(3.6, 2.2, 7.6), Vector3(8.4, 2.6, 3.0)],
	"mond": [Vector3(4.6, 4.6, 8.0), Vector3(9.2, 8.6, 3.0)],
	"bold": [Vector3(3.0, 2.2, 8.8), Vector3(7.6, 2.2, 6.9)],
	"bolv": [Vector3(4.6, 2.2, 6.6), Vector3(9.8, 2.4, -0.4)],
	"mondd": [Vector3(4.0, 4.4, 9.0), Vector3(8.6, 7.8, 6.9)],                # van voren: zijn kop is naar je toe gedraaid, dus zijn poten gaan die kant op
	"mondv": [Vector3(5.6, 4.2, 6.6), Vector3(10.6, 8.0, -0.4)],
	"wang": [Vector3(3.4, 3.8, 9.8), Vector3(6.4, 8.2, 8.4)],
	"praat": [Vector3(3.0, 3.0, 9.0), Vector3(7.2, 5.4, 9.6)],
	"praat_laag": [Vector3(3.2, 1.8, 9.0), Vector3(8.0, 1.6, 8.8)],
	"wijst": [Vector3(4.2, 4.0, 8.4), Vector3(9.8, 4.4, 9.8)],
	"zwaaitA": [Vector3(1.0, 5.4, 10.4), Vector3(1.8, 11.4, 12.4)],
	"zwaaitB": [Vector3(1.0, 4.8, 10.8), Vector3(2.8, 9.6, 14.6)],
	"juichtA": [Vector3(0.8, 6.0, 10.4), Vector3(1.0, 12.6, 12.0)],
	"juichtB": [Vector3(0.8, 5.4, 10.8), Vector3(1.8, 10.8, 13.8)],
	"schrikt": [Vector3(2.8, 3.8, 9.8), Vector3(5.4, 8.6, 11.6)],
	"voor": [Vector3(2.4, 2.0, 8.4), Vector3(5.8, 0.4, 8.0)],
	"achter": [Vector3(-1.6, 1.8, 8.6), Vector3(-3.2, -1.6, 8.8)],
}
## laag: hij zakt; op: van de vloer; helt: voorover; rol: opzij; kop [vooruit, omhoog], knik, kijk, scheef; wang: hoe vol; brood: 0 niets, 1 voor zijn buik, 2 voor zijn mond; wolk: een wolk meel;
## voetd en voetv [vooruit, omhoog]; platte: 1 = hij zit
const STIL := {"laag": 0.0, "op": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "arm": "buik", "wang": 1.0, "brood": 0, "wolk": 0, "voetd": [0.0, 0.0], "voetv": [0.0, 0.0], "zit": 0, "bol": 0.0, "muts": 0.0, "slok": 0, "blad": 0}
const DOE := {
	"rust": {}, "knipper": {}, "kijk": {"kijk": -0.26, "kop": [0.2, 0.5], "scheef": 0.12},
	"praatA": {"arm": ["buik", "praat"], "kop": [0.2, 0.5], "knik": -0.08, "wang": 1.06}, "praatB": {"arm": ["buik", "praat_laag"], "kop": [0.1, -0.2], "knik": 0.04},
	"wijs": {"arm": ["buik", "wijst"], "helt": 0.05}, "wuifA": {"arm": ["buik", "zwaaitA"], "scheef": 0.06}, "wuifB": {"arm": ["buik", "zwaaitB"], "scheef": -0.02},
	"blijA": {"arm": "wang", "scheef": 0.09, "rol": 0.05}, "blijB": {"arm": "wang", "scheef": -0.09, "rol": -0.05, "op": 0.8},
	"juichA": {"arm": "juichtA", "op": 3.8, "knik": -0.10, "voetd": [-1.0, 0.0], "voetv": [1.2, 0.3], "muts": 1.8}, "juichB": {"arm": "juichtB", "knik": -0.06},
	"schrikA": {"arm": "schrikt", "op": 2.8, "helt": -0.10, "kop": [-0.3, 0.9], "muts": 3.4, "voetd": [1.0, 0.0], "voetv": [-0.6, 0.0]}, "schrikB": {"arm": "schrikt", "helt": -0.07, "kop": [-0.3, 0.4], "muts": 0.9},
	"sip": {"arm": "slap", "helt": 0.10, "knik": 0.20, "kop": [0.4, -1.1], "wang": 0.92},
	"zit": {"zit": 1, "laag": 1.6, "arm": "buik"},
	"slaaptA": {"zit": 1, "laag": 1.8, "arm": "buik", "knik": 0.26, "kop": [0.7, -1.4], "scheef": 0.10}, "slaaptB": {"zit": 1, "laag": 1.6, "arm": "buik", "knik": 0.22, "kop": [0.6, -0.9], "scheef": 0.10, "bol": 0.5, "wang": 1.05},
	"hap1": {"arm": "mond", "brood": 2, "knik": 0.04}, "hap2": {"arm": "mond", "brood": 2, "knik": 0.14, "kop": [0.3, -0.4], "wang": 1.10},
	"loopA": {"arm": ["voor", "achter"], "rol": 0.08, "voetv": [2.8, 0.8], "voetd": [-1.8, 0.0], "helt": 0.04}, "loopM": {"arm": "hangt", "op": 0.6, "voetd": [0.4, 0.9], "helt": 0.03}, "loopB": {"arm": ["achter", "voor"], "rol": -0.08, "voetd": [2.8, 0.8], "voetv": [-1.8, 0.0], "helt": 0.04},
	"proptA": {"arm": "mond", "brood": 2, "knik": -0.06, "wang": 1.10}, "proptB": {"arm": "wang", "wang": 1.52, "kop": [0.0, 0.5], "op": 0.5},
	"niestA": {"arm": ["hangt", "schrikt"], "knik": -0.26, "kop": [-0.5, 0.9], "helt": -0.06}, "niestB": {"arm": "slap", "knik": 0.24, "kop": [1.1, -1.4], "helt": 0.16, "wolk": 1, "muts": 1.2},
	"bolletje": {"arm": "bol", "brood": 1, "knik": 0.14, "kop": [0.3, -0.3]},
	"sliktA": {"wang": 1.46, "kop": [0.0, 0.6], "arm": "hangt"}, "sliktM": {"wang": 1.04, "kop": [-0.4, 1.8], "knik": -0.20, "arm": "hangt", "slok": 1}, "sliktB": {"wang": 0.66, "bol": 0.7, "arm": "buik", "kop": [0.0, -0.3]},
	"kauwtA": {"wang": 1.16, "scheef": 0.05}, "kauwtB": {"wang": 0.98, "scheef": -0.05, "kop": [0.0, 0.4]},
}

var s := {}
var achter := false
var _kasten := {}

func _init() -> void: groot = 0.87

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#EBAE62"), "d": Color("#C98546"), "e": Color("#F2A99B"), "l": Color("#FDE8C8"), "t": POOT},
		"loop": [0.9, 0.34, 1.8], "staat": "twee", "plek": "praatstraat",
		"eigen": {"proptA": {"mond": 3}, "proptB": {"oog": 1, "mond": 5}, "niestA": {"oog": 3, "mond": 4}, "niestB": {"oog": 1, "mond": 2}, "bolletje": {"oog": -1, "mond": 1}, "sliktA": {"oog": 0, "mond": 5}, "sliktM": {"oog": 3, "mond": 2}, "sliktB": {"oog": 0, "mond": 1}, "kauwtA": {"oog": 0, "mond": 5}, "kauwtB": {"oog": 0, "mond": 0}},
		"ook": {"propt": "proptA", "niest": "niestA", "kauwt": "kauwtA", "slikt": "sliktA", "kwispelA": "kauwtA", "kwispelB": "kauwtB"},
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

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	var ROND := Transform3D(Basis(Vector3.UP, -0.16 if not achter else 0.0), Vector3.ZERO)
	_voeten(ROND)
	var lijf := ROND * _stelsel(Vector3(-0.2, 7.8 - s["laag"] + s["op"], 0), s["helt"], 0.0, s["rol"])
	_T = lijf
	var b: float = s["bol"]
	_bol(Vector3(0, 0, 0), Vector3(6.9 + b, 7.0, 7.5 + b), C["b"], "lijf")
	_bol(Vector3(0.4, 4.6, 0), Vector3(5.8, 4.8, 6.8), C["b"], "lijf", 2.0)
	_schort(b)
	if s["slok"]: _bol(Vector3(4.2, 7.4, 1.4), Vector3(4.0, 3.2, 4.4), C["b"], "slok")                  # daar gaat het
	_bol(Vector3(-6.8, -3.4, 0), Vector3(1.6, 1.5, 1.6), C["l"], "staart")
	_wijs("rug", Vector3(-6.0, 4, 0))
	var kop: Vector3 = lijf * Vector3(1.0 + s["kop"][0], 8.6 + s["kop"][1], 0)
	var hoofd := _stelsel(kop, float(s["knik"]) + float(s["helt"]) * 0.5, (0.52 + s["kijk"]) if not achter else -0.16, float(s["scheef"]) + float(s["rol"]) * 0.4)
	_kop(hoofd)
	var arm: Variant = s["arm"]
	if arm is String and arm in ["mond", "bol", "blad"] and not achter: arm = [arm + "d", arm + "v"]
	if achter and arm is Array and s["naam"] in ["wijs", "praatA", "praatB"]: arm = [arm[1], arm[0]]                 # dan gebaart hij met de arm die je ziet
	for i in 2: _arm(lijf, _armstand(arm if arm is String else arm[i]), 1.0 if i == 0 else -1.0)
	if int(s["blad"]) > 0: _papier(lijf, int(s["blad"]))
	if int(s["brood"]) > 0: _brood(lijf if int(s["brood"]) == 1 else hoofd, int(s["brood"]))
	for r: Vector3 in [Vector3(8, 34, -8), Vector3(-8, 34, 8), Vector3(12, 0, 12)]: _ruim.append(r)
	if s["wolk"]: for r: Vector3 in [Vector3(22, 20, 6), Vector3(18, 4, 18), Vector3(22, 12, -4)]: _ruim.append(r)

## Het schort: blauwe ruitjes voor zijn buik, een zak met een lepel erin, en achter een strik.
func _schort(b: float) -> void:
	_bol(Vector3(1.9 + b, -0.6, 0), Vector3(5.9, 6.0, 6.3), SCHORT, "schort")
	for i in range(-1, 3): _kleur(Vector3(4, -0.4, i * 3.6 - 1.8), Vector3(12, 14, 0.72), SCHORT_L, "schort")
	for i in range(-2, 2): _kleur(Vector3(4, 1.0 + i * 3.4, 0), Vector3(12, 0.72, 14), SCHORT_L, "schort")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(5.4, 4.0, kant * 3.0), Vector3(2.4, 8.8, kant * 4.4), 0.75, 0.7, SCHORT_D, "band%d" % kant)
	_kleur(Vector3(-4.0, 0.6, 0), Vector3(7.0, 0.55, 12), SCHORT_D, "lijf")
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(-7.2, 1.2, kant * 1.8), Vector3(0.9, 1.4, 1.9), SCHORT_D, "strik")
		_staf(Vector3(-7.1, 0.4, kant * 0.6), Vector3(-7.4, -2.6, kant * 1.6), 0.7, 0.5, SCHORT_D, "strik")

func _voeten(t: Transform3D) -> void:
	_T = t
	for kant: float in [-1.0, 1.0]:
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var g := "voet%d" % kant
		if s["zit"]:
			_bol(Vector3(6.6, 2.4, kant * 4.6), Vector3(1.5, 2.6, 2.1), POOT, g)
			continue
		_bol(Vector3(2.2 + q[0], 1.3 + q[1] + s["op"] * 0.8, kant * 3.5), Vector3(3.6, 1.4, 2.2), POOT, g)
		for i in [-1, 0, 1]: _bol(Vector3(5.2 + q[0], 1.1 + q[1] + s["op"] * 0.8, kant * 3.5 + i * 1.3), Vector3(1.1, 0.9, 0.8), POOT, g, 0.2)

func _armstand(wat: String) -> Array: return ARM[wat]

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(0.4, 4.0, 5.6) * sp, e, 2.3, 2.1, C["b"], g)
	_staf(e, h, 2.1, 1.7, C["b"], g, 0.8)
	_bol(h + r * 0.7, Vector3.ONE * 1.75, POOT, g, 0.3)

## Een warm bolletje, met een kruis erin en wat meel.
func _brood(t: Transform3D, hoe: int) -> void:
	_T = t
	var m := Vector3(9.4, 3.0, 0).rotated(Vector3.UP, 0.0 if achter else -0.36) if hoe == 1 else Vector3(9.9, 0.7, 0)
	_bol(m, Vector3(2.7, 2.3, 3.3), BROOD, "brood")
	_kleur(m + Vector3(0.9, 1.9, 0), Vector3(2.4, 1.7, 2.7), BROOD_L, "brood")
	for z: float in [-1.5, 1.5]: _kleur(m + Vector3(1.2, 1.6, z), Vector3(2.6, 2.2, 0.55), MUTS, "brood", Vector3(0, 0.3, 0))

## Wat hij nog meer vasthoudt (hamster@blad.gd).
func _papier(_t: Transform3D, _hoe: int) -> void: pass

# ------------------------------------------------------------------------------ de kop

## Breder dan hoog: twee bolle wangen met een kopje ertussen.
func _kop(t: Transform3D) -> void:
	_T = t
	var w: float = s["wang"]
	_bol(Vector3(0.0, 3.6, 0), Vector3(6.3, 5.6, 6.7), C["b"], "kop")
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(2.0, 1.0 - (w - 1.0) * 1.6, kant * (4.9 + (w - 1.0) * 4.2)), Vector3(4.6, 4.2, 4.3) * lerpf(1.0, w, 0.85), C["l"], "kop", 1.2)
		_kleur(Vector3(-2.6, 2.6, kant * 7.0), Vector3(2.4, 4.2, 4.0), C["d"], "kop", Vector3(kant * 0.3, 0, 0))                  # de donkere streep achter zijn wang
	_bol(Vector3(5.6, 2.4, 0), Vector3(2.6, 2.2, 3.0), C["l"], "kop", 1.0)
	_kleur(Vector3(6.2, 4.9, 0), Vector3(4.0, 2.6, 1.9), C["b"], "kop")
	_oren()
	_muts(t)
	_T = t
	_wijs("neus", Vector3(8.2, 3.3, 0))
	_wijs("bek", Vector3(7.9, 0.9, 0))
	_wijs("blos", Vector3(4.6, 0.6, 7.0 + (w - 1.0) * 5.0))
	_wijs("blos_ver", Vector3(4.6, 0.6, -7.0 - (w - 1.0) * 5.0))
	_wijs("oog_ver", Vector3(5.4, 5.0, -3.6))
	_wijs("oog", Vector3(5.0, 5.0, 4.1))

func _oren() -> void:
	for kant: float in [-1.0, 1.0]:
		var m: Vector3 = {"perk": Vector3(-0.8, 9.0, 5.2), "hang": Vector3(-1.4, 6.8, 7.0), "vooruit": Vector3(0.2, 8.6, 5.6)}.get(p["oor"], Vector3(-1.0, 8.4, 5.8))
		m.z *= kant
		var g := "oor%d" % kant
		_bol(m, Vector3(1.3, 2.3, 2.3), C["d"].lerp(C["b"], 0.4), g)
		if not achter: _kleur(m + Vector3(1.2, -0.2, 0), Vector3(1.4, 1.5, 1.5), C["e"], g)

## Een klein mutsje, scheef op een oor: een geruite band en een bol deeg van stof.
func _muts(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-0.8, 8.6 + float(s["muts"]), -0.6), -0.10, 0.0, -0.22)
	_bus(Vector3(0, 0.3, 0), 1.3, 3.9, 3.8, SCHORT, "muts", 0.5)
	for i in 4:
		var h := TAU * i / 4.0 + 0.4
		_kleur(Vector3(cos(h) * 4, 0.3, sin(h) * 4), Vector3(1.1, 3, 1.1), SCHORT_L, "muts")
	for q: Array in [[0.0, 3.4, 0.0, 3.9], [2.2, 3.1, 1.2, 2.9], [-1.6, 3.2, 2.2, 3.0], [0.6, 3.0, -2.4, 3.0], [-2.2, 3.0, -1.0, 2.9]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 0.84, q[3]), MUTS, "mutsbol", 0.5)

# ------------------------------------------------------------------------------ gezicht, in pixels

const OGEN := {                       ## [dichtbij, ver]: glimmende kraaltjes
	0: [[".XXXX.", "XXXooX", "XXXooX", "XXXXXX", "XoXXXX", ".XXXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	-1: [["......", ".XXXX.", "XXXXXX", "XXXooX", "XXXXXX", ".XXXX."], [".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["..DDDD", "DDDDDD", "DDDXXX", "DXXooX", "XXXXXX", ".XXXX."], ["DDD..", "DDDDD", "XXDDD", "XooXD", "XXXXX", ".XXX."]],      # verdrietig: de buitenkant hangt
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#45322C"), "o": Color.WHITE, "w": Color.WHITE, "D": (C["b"] as Color).darkened(0.16), "N": Color("#E08A84"), "n": Color("#C46E6C"), "m": Color("#96604A"), "M": MOND, "T": TONG, "p": Color("#F6B8A2"), "W": MEEL, "V": Color("#F3ECE6")}
	var oog := int(p["oog"])
	for naam: String in ["blos", "blos_ver"]: _erop(img, z, naam, [".pp.", "pppp", ".pp."], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]:
		if oog == 2: _erop(img, z, q[0], OGEN[2][q[1]], K, o, spiegel)                             # een verdrietig oog is niet symmetrisch: dat gaat wel mee in spiegelbeeld
		else: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	# meel: op zijn neus, en een veeg op zijn wang
	_rij(img, z, "neus", ["..W.WW..", ".WWWWWW.", "WWWWWWWW", ".WWVVWW.", "..W..W.."], K, o, spiegel, Vector2i(0, -2))
	_rij(img, z, "neus", [".NNN.", ".NnN.", "..N.."], K, o, spiegel, Vector2i(0, 1))
	_rij(img, z, "blos", ["W.W", ".WW", "W.."], K, o, spiegel, Vector2i(1, -3))
	var mond: Array = {0: ["..m..", "mm.mm"], 1: ["m..m..m", ".mmMmm.", "..TTT.."], 2: [".mmm.", "m...m"], 3: [".MMMM.", "MMMMMM", "MTTTTM", ".MTTM."], 4: [".MM.", "MMMM", ".MM."], 5: ["m.mm.m", ".m..m."]}.get(int(p["mond"]), ["mm.mm"])
	if int(s["brood"]) != 2: _rij(img, z, "bek", mond, K, o, spiegel)
	if s["wolk"]: _wolk(img, z, o, spiegel)
	_erbij(img, z, o, spiegel)

func _erbij(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass

## Hatsjoe: een wolk meel voor zijn neus.
func _wolk(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var van := _pix("bek", z, o, spiegel)
	var kant := -1 if spiegel else 1
	var bollen := [[7, 2, 4], [13, -2, 6], [15, 5, 5], [21, 0, 5], [20, 6, 4], [26, 3, 3]]
	for laag in 2:                                                # eerst alles lichtgrijs, dan wit erbovenop: zo is hij van onderen in de schaduw
		for q: Array in bollen:
			for y in range(-q[2], q[2] + 1): for x in range(-q[2], q[2] + 1):
				if x * x + y * y > q[2] * q[2] + 1 or laag == 1 and y > q[2] * 0.25: continue
				var u := van + Vector2i(kant * q[0] + x, q[1] + y)
				if u.x >= 0 and u.y >= 0 and u.x < img.get_width() and u.y < img.get_height(): img.set_pixelv(u, MEEL if laag == 1 else Color("#E6DFEA"))
	for i in 16:
		var u := van + Vector2i(kant * r.randi_range(8, 30), r.randi_range(-12, 13))
		if u.x >= 0 and u.y >= 0 and u.x < img.get_width() and u.y < img.get_height(): img.set_pixelv(u, MEEL)
