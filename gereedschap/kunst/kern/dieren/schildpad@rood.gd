# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@tram.gd"
## HUIB, de ene broer van de brug (Bron, verhaal 2), in een rode regenjas; schildpad@blauw.gd is Siem, de andere. Even oud, even koppig, dezelfde neus, dezelfde laarzen. Een kaal hoofd met drie witte haren, grote witte wenkbrauwen, en
## een jas die over zijn schild heen zit, zodat hij een bult lijkt te hebben. Uit de borstzak van de rode steekt een opgevouwen briefje; uit die van de blauwe een tramkaartje. En hun haren zijn de andere kant op gekamd.
##   zucht (A en B)     A: heel diep in, met zijn schouders op; B: en alles er weer uit, met een wolkje
##   opzij (A en B)     hij kijkt naar de ander; B: met iets van een lach. Ook met _knipper, _praatA en _praatB (zijn kop wijst dan recht opzij: zet de een links en de ander rechts)
##   omhoog             naar de lantaarn, of naar jouw raam;  omlaag  naar het water;  allebei ook met _knipper
##   telt (A en B)      Huib telt alles, op zijn nagels;  nat (A en B)  kletsnat in de regen: hij wacht, en het druipt van zijn neus
##   leest (A en B)     een blad papier;  Siem met zijn trommeltje is schildpad@trommel.gd
##   mokt (A en B)      armen over elkaar en zijn neus in de lucht; B: hij gluurt even opzij. Zo staan ze met hun rug naar elkaar
## De houdingen, de benen en de armen komen van schildpad@tram.gd.
const NEUS_ := Color("#D99C84")
const NEUS_L := Color("#EDBBA4")
const WENK := Color("#FFFDF8")
const LAARS := Color("#5D6A86")
const LAARS_D := Color("#414B66")
const KNOOP := Color("#F6E7C4")
const KNOOP_D := Color("#B99A6E")

## Wat bij de blauwe anders is: de jas, wat er uit zijn zak steekt, en de kant van zijn haar.
var jas := Color("#CC4F49")
var jas_d := Color("#9C3742")
var jas_l := Color("#E27C6C")
var briefje := ["wwww", "wwww", "wttw"]
var haarkant := 1.0

const ARMEN := {
	"netjes": [Vector3(0.0, 4.0, 7.0), Vector3(1.8, 1.5, 3.4)],
	"zuchtA": [Vector3(-0.4, 6.0, 8.2), Vector3(0.8, 1.6, 7.4)], "zuchtB": [Vector3(0.6, 3.6, 6.6), Vector3(2.0, -1.6, 5.8)],
	"teltD": [Vector3(2.0, 4.4, 7.4), Vector3(6.4, 6.0, 3.6)], "teltA": [Vector3(3.6, 7.0, 6.2), Vector3(7.6, 8.8, -0.6)], "teltB": [Vector3(3.6, 7.2, 6.4), Vector3(8.0, 8.2, -1.8)],
	"leestD": [Vector3(1.8, 4.8, 7.2), Vector3(6.2, 5.6, 3.8)], "leestV": [Vector3(3.2, 5.0, 6.2), Vector3(8.8, 5.8, 2.8)],
	"moktD": [Vector3(1.8, 4.6, 7.4), Vector3(6.0, 6.6, -0.6)], "moktV": [Vector3(1.8, 4.2, 7.4), Vector3(6.2, 4.6, -0.8)],
	"praat": [Vector3(1.8, 5.0, 7.4), Vector3(6.2, 7.4, 7.2)], "praat_laag": [Vector3(1.8, 4.6, 7.4), Vector3(6.4, 5.0, 6.2)],
	"slap": [Vector3(0.4, 3.8, 6.8), Vector3(1.8, -1.2, 6.0)], "zit": [Vector3(1.6, 4.0, 7.0), Vector3(6.2, 1.8, 3.6)],
	"stapt": [Vector3(0.6, 4.2, 7.2), Vector3(3.4, 0.4, 6.6)], "stapt_ver": [Vector3(-1.0, 4.2, 7.2), Vector3(-0.8, -0.2, 6.8)],
}

func _init() -> void:
	BOUW = {"groot": 1.0, "hoog": 6.2, "zit": 4.4, "nek": 7.2, "draai": 0.46}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A9BA96"), "d": Color("#788C6E"), "e": Color("#D99C84"), "l": Color("#DDE3C2"), "j": jas, "jd": jas_d, "jl": jas_l},
		"loop": [0.65, 0.34, 0.7], "staat": "twee", "plek": "gracht",
		"alleen_voor": ["leestA", "leestB", "leest_knipper", "leest_praatA", "leest_praatB", "teltA", "teltB", "natA", "natB", "omhoog_knipper", "omlaag_knipper", "opzij_knipper", "moktB", "mokt_praatA", "mokt_praatB", "zit_knipper", "zit_praatA", "zit_praatB", "geeft", "geeft_knipper", "geeft_praatA", "geeft_praatB"],
		"eigen": {"zuchtA": {"oog": 5}, "zuchtB": {"oog": 3, "mond": 4}, "moktA": {"oog": 3, "mond": 2}, "moktB": {"oog": 6, "mond": 2}, "mokt_praatA": {"oog": 3, "mond": 3}, "mokt_praatB": {"oog": 3, "mond": 2},
			"opzijA": {}, "opzijB": {"mond": 1}, "opzij_knipper": {"oog": 3}, "opzij_praatA": {"mond": 3}, "opzij_praatB": {}, "omhoog": {"oog": 5}, "omhoog_knipper": {"oog": 3}, "omlaag": {"oog": -1}, "omlaag_knipper": {"oog": 3}, "omlaag_praatA": {"oog": -1, "mond": 3}, "omlaag_praatB": {"oog": -1},
			"teltA": {"oog": -1}, "teltB": {"oog": -1, "mond": 3}, "natA": {}, "natB": {"oog": 2},
			"zit_knipper": {"oog": 3}, "zit_praatA": {"mond": 3}, "zit_praatB": {}}.merged(LEEST),
		"ook": {"zucht": "zuchtA", "opzij": "opzijA", "telt": "teltA", "nat": "natA", "leest": "leestA", "mokt": "moktA", "mokt_knipper": "moktA"},
	}

func armen() -> Dictionary: return ARM.merged(ARMEN, true)

func doe() -> Dictionary: return super().merged({
	"rust": {"helt": 0.06}, "knipper": {"helt": 0.06}, "kijk": {"helt": 0.06, "draai": -0.30, "kop": [0.4, 0.3, -0.4], "scheef": 0.06},
	"zuchtA": {"arm": "zuchtA", "helt": -0.06, "bol": 1.0, "kop": [-0.5, 1.0, 0.0], "knik": -0.30}, "zuchtB": {"arm": "zuchtB", "helt": 0.20, "bol": -0.5, "kop": [1.4, -2.0, 0.0], "knik": 0.34, "wolk": 1},
	"moktA": {"arm": ["moktD", "moktV"], "helt": -0.03, "kop": [0.0, 0.6, -0.4], "draai": -0.72, "knik": -0.26}, "moktB": {"arm": ["moktD", "moktV"], "helt": -0.03, "kop": [0.0, 0.4, -0.2], "draai": -0.36, "knik": -0.12},
	"mokt_praatA": {"als": "moktA", "kop": [0.1, 0.9, -0.4]}, "mokt_praatB": {"als": "moktA"},
	"opzijA": {"helt": 0.04, "kop": [0.2, 0.4, -0.5], "draai": -0.80}, "opzijB": {"helt": 0.03, "kop": [0.2, 0.6, -0.5], "draai": -0.80, "scheef": 0.05, "knik": -0.05}, "opzij_knipper": {"als": "opzijA"}, "opzij_praatA": {"als": "opzijA", "kop": [0.3, 0.7, -0.5], "knik": -0.08}, "opzij_praatB": {"als": "opzijA"},
	"omhoog": {"helt": -0.05, "kop": [-0.5, 0.9, 0.0], "knik": -0.36}, "omhoog_knipper": {"als": "omhoog"}, "omlaag": {"helt": 0.14, "kop": [1.2, -1.4, 0.0], "knik": 0.34, "draai": 0.10}, "omlaag_knipper": {"als": "omlaag"}, "omlaag_praatA": {"als": "omlaag", "kop": [1.1, -0.9, 0.0], "knik": 0.22}, "omlaag_praatB": {"als": "omlaag"},
	"teltA": {"arm": ["teltD", "teltA"], "helt": 0.08, "kop": [0.5, -0.3, 0.0], "knik": 0.20}, "teltB": {"arm": ["teltD", "teltB"], "helt": 0.08, "kop": [0.5, 0.0, 0.0], "knik": 0.14},
	"natA": {"helt": 0.09, "kop": [0.3, -0.4, -0.5], "draai": -0.72, "knik": 0.06, "nat": 1}, "natB": {"helt": 0.10, "kop": [0.3, -0.6, -0.4], "draai": -0.64, "knik": 0.10, "nat": 2},
	"blijA": {"kop": [0.1, 0.5, 0.0], "scheef": 0.10, "zij": 0.04}, "blijB": {"kop": [0.1, 0.9, 0.0], "scheef": -0.08, "zij": -0.04, "op": 0.7},
	"sip": {"arm": "slap", "helt": 0.18, "kop": [1.4, -2.0, 0.0], "knik": 0.30},
	"slaaptA": {"stand": "zit", "arm": "zit", "helt": 0.10, "kop": [1.2, -2.6, 0.0], "knik": 0.40}, "slaaptB": {"stand": "zit", "arm": "zit", "helt": 0.08, "bol": 0.5, "kop": [1.1, -2.0, 0.0], "knik": 0.36},
	"loopA": {"arm": ["stapt_ver", "stapt"], "voetd": [2.2, 0.5], "voetv": [-2.0, 0.0], "zij": 0.06, "helt": 0.10}, "loopM": {"voetd": [0.2, 0.9], "op": 0.3, "helt": 0.08}, "loopB": {"arm": ["stapt", "stapt_ver"], "voetd": [-2.0, 0.0], "voetv": [2.2, 0.5], "zij": -0.06, "helt": 0.10},
}, true)

# ------------------------------------------------------------------------------ de regenjas

## Zijn jas is te kort voor zijn schild: dat komt er van onderen uit.
func _schild(t: Transform3D) -> void:
	_schild_van(t, Vector3(-4.0, 4.8, 0), Vector3(5.8, 7.3, 7.6))

func _kleed(t: Transform3D, zit: bool) -> void:
	_T = t
	var b: float = s.get("bol", 0.0)
	_bol(Vector3(-3.5, 9.6, 0), Vector3(6.5 + b * 0.3, 4.5 + b * 0.3, 7.9 + b * 0.2), jas, "jas")                          # de bult: zijn schild eronder
	_kleur(Vector3(-7.0, 6.0, 0), Vector3(6.0, 1.1, 12), jas_d, "jas", Vector3(0, 0, 0.06))
	if zit:
		_bol(Vector3(0.8, 0.6, 0), Vector3(5.4, 3.8, 5.8), jas, "jas", 1.2)
		for kant: float in [-1.0, 1.0]: _staf(Vector3(1.0, 0.0, kant * 2.8), Vector3(5.6, -0.8, kant * 3.2), 3.0, 2.8, jas, "jas", 1.0)
	else:
		_bus(Vector3(0.4, 0.4, 0), 2.9, 5.7, 4.7, jas, "jas", 1.0)
		_kleur(Vector3(0, -2.0, 0), Vector3(12, 0.5, 12), jas_d, "jas")
	_staf(Vector3(0.2, 2.0, 0), Vector3(0.3, 7.4, 0), 4.9 + b * 0.5, 4.5 + b * 0.7, jas, "jas", 2.4)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(0.0, 8.4 + b * 0.5, kant * 3.3), Vector3(2.9, 2.1, 2.8), jas, "jas", 1.8)
	# de capuchon hangt op zijn rug, en de kraag staat op
	_bol(Vector3(-3.7, 12.9, 0), Vector3(3.3, 1.9, 4.2), jas_d, "kap")
	_bus(Vector3(0.5, 10.3, 0), 1.2, 4.0, 3.9, jas_l, "kraag", 0.7)
	_kleur(Vector3(0.6, 11.4, 0), Vector3(3.2, 0.8, 3.2), jas_d, "kraag")
	# de klep van zijn borstzak
	_kleur(Vector3(4.6, 5.0, 3.6), Vector3(3.0, 0.9, 1.7), jas_d, "jas")
	_wijs("zak", Vector3(4.2, 6.9, 3.6))
	_wijs("drup2", Vector3(-0.8, 2.6, 8.4))
	_wijs("drup3", Vector3(5.2, -3.0, 2.0))
	_wijs("drup4", Vector3(0.0, 9.6, -6.0))
	for i in 3: _wijs("knoop%d" % i, Vector3(5.3 + b * 0.5 - (0.0 if i == 1 else 0.3), 7.6 - i * 3.0, 0.3))
	_T = Transform3D.IDENTITY

func mouw() -> Color: return jas
func omslag() -> Color: return jas_d
func _hand(h: Vector3, r: Vector3, kant: float) -> void:
	var g := "hand%d" % kant
	_bol(h, Vector3.ONE * 1.75, C["b"], g)
	var d := r.cross(Vector3(0.6, 0.2, 0.7)).normalized()
	for i in 3: _bol(h + r * 1.5 + d * (i - 1) * 1.15, Vector3.ONE * 0.58, WIT, "nagel" + g)

## Grijsblauwe laarzen (niet groen: met een rode jas erboven wordt dat kerst).
func _benen(heup: Vector3, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			var v := Vector3(8.0, 1.8, kant * 3.3)
			_staf(heup + Vector3(0.8, -1.0, kant * 2.6), v, 2.5, 2.3, LAARS, g)
			_bol(v + Vector3(0.9, 0.9, 0), Vector3(1.5, 2.7, 2.2), LAARS_D, g, 0.4)
			continue
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var v := Vector3(0.4 + float(q[0]), float(q[1]) + float(s["op"]) * 0.8, kant * 2.9)
		_staf(heup + Vector3(0.2, -1.0, kant * 2.6), v + Vector3(-0.2, 2.0, 0), 2.5, 2.3, LAARS, g)
		_bol(v + Vector3(0.9, 1.3, 0), Vector3(3.0, 1.5, 2.3), LAARS, g, 0.6)
		_kleur(v + Vector3(0.6, 0.1, 0), Vector3(4.2, 0.5, 3.4), LAARS_D, g)

# ------------------------------------------------------------------------------ zijn kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.1, 1.3, 0), Vector3(4.7, 4.4, 4.7), C["b"], "kop")
	_bol(Vector3(2.4, -0.5, 0), Vector3(3.5, 2.8, 3.6), C["b"], "kop", 1.6)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.9, -1.3, kant * 2.8), Vector3(2.4, 2.1, 1.9), C["b"], "kop", 1.0)
	var mo := int(p["mond"])
	_bol(Vector3(3.2, -2.5 - (0.9 if mo in [3, 4] else 0.3 if mo == 1 else 0.0), 0), Vector3(3.2, 1.9, 3.1), C["l"], "kop", 0.8)
	_kleur(Vector3(5.0, -2.7, 0), Vector3(3.6, 1.8, 4.2), C["l"], "kop")
	for q: Array in [[-1.4, 5.2, 1.4], [0.8, 5.6, -0.8], [-2.6, 4.4, -1.8]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.8, 1.2, 0.8), C["d"], "kop")
	# de neus: die hebben ze allebei
	_bol(Vector3(5.6, 0.3, 0), Vector3(1.8, 1.55, 1.95), NEUS_, "neus")
	_kleur(Vector3(6.5, 1.3, -0.4), Vector3(1.0, 0.8, 0.9), NEUS_L, "neus")
	# drie haren, naar een kant gekamd
	for i in 3:
		var a := Vector3(-2.6 + i * 1.9, 5.3 - absf(i - 1) * 0.3, haarkant * -1.0)
		if s.has("nat"):                                                                      # het plakt op zijn hoofd
			_staf(a, a + Vector3(0.3, 0.2, haarkant * 2.4), 0.34, 0.30, WENK, "haar%d" % i, 0.2)
			_staf(a + Vector3(0.3, 0.2, haarkant * 2.4), a + Vector3(0.5, -1.4, haarkant * 4.4), 0.30, 0.26, WENK, "haar%d" % i, 0.2)
			continue
		_staf(a, a + Vector3(-0.3, 1.9, haarkant * 0.9), 0.34, 0.30, WENK, "haar%d" % i, 0.2)
		_staf(a + Vector3(-0.3, 1.9, haarkant * 0.9), a + Vector3(-0.5, 1.9, haarkant * 2.7), 0.30, 0.26, WENK, "haar%d" % i, 0.2)
	# grote witte wenkbrauwen
	var oog := int(p["oog"])
	var hoog: float = {4: 1.5, 1: 1.0, 5: 1.0, 2: 0.6, 3: 0.4}.get(oog, 0.95)
	var boos: float = 0.9 if str(s["naam"]).begins_with("mokt") else (-0.8 if oog in [2, 5] or str(s["naam"]).begins_with("zucht") else -0.15)
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(4.0, 3.9 + hoog - boos * 0.5, kant * 1.5), Vector3(2.7, 3.7 + hoog + boos * 0.5, kant * 4.3), 0.95, 0.80, WENK, "brauw%d" % kant)
		_staf(Vector3(2.7, 3.7 + hoog + boos * 0.5, kant * 4.3), Vector3(2.0, 2.9 + hoog + boos * 0.4, kant * 5.3), 0.70, 0.36, WENK, "brauw%d" % kant)
	_wijs("kop", Vector3(0, 1.0, 0))
	_wijs("oog_ver", Vector3(4.0, 1.5, -2.5))
	_wijs("oog", Vector3(3.4, 1.5, 3.1))
	_wijs("bek", Vector3(5.7, -2.9, 0.6))
	_wijs("blos", Vector3(3.0, -0.8, 4.2))
	_wijs("blos_ver", Vector3(4.2, -0.8, -3.6))
	_wijs("wolk", Vector3(12.4, -2.2, -2.4))
	_wijs("drup0", Vector3(6.8, -1.2, 0.0))
	_wijs("drup1", Vector3(-3.6, -1.6, 4.6))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN_B := {                       ## [dichtbij, ver]: met een plooi eronder; 5 = omhoog, 6 = opzij (hij gluurt)
	0: [["LXXXL", "XXooX", "XXooX", "XXXXX", ".XXX.", "d...d"], ["LXXL", "XXoX", "XXoX", "XXXX", ".XX.", "d..d"]],
	-1: [["LLLLL", "LLLLL", "XXXXX", "XXooX", ".XXX.", "d...d"], ["LLLL", "LLLL", "XXXX", "XXoX", ".XX.", "d..d"]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [["LLLLL", "LLLLX", "LXooX", "XXXXX", ".XXX.", "d...d"], ["LLLL", "XLLL", "XXoL", "XXXX", ".XX.", "d..d"]],
	3: [["LLLLL", "LLLLL", "LLLLL", "XLLLX", ".XXX.", "....."], ["LLLL", "LLLL", "LLLL", "XLLX", ".XX.", "...."]],
	4: [[".XXX.", "XwwwX", "XwXwX", "XwwwX", "XwwwX", ".XXX."], [".XX.", "XwwX", "XwXX", "XwwX", "XwwX", ".XX."]],
	5: [["LLLLL", "wXoXw", "wXXXw", "wwwww", ".www.", "d...d"], ["LLLL", "wXoX", "wXXX", "wwww", ".ww.", "d..d"]],
	6: [["LLLLL", "LLLLL", "XXXww", "XoXww", ".XXw.", "d...d"], ["LLLL", "LLLL", "XXww", "XXww", ".Xw.", "d..d"]],
}

func ogen_kaart() -> Dictionary: return OGEN_B

func kleurtjes() -> Dictionary: return super().merged({"d": C["d"], "L": (C["d"] as Color).lerp(C["b"], 0.45), "m": Color("#4F5A42"), "p": Color("#DDA48C"), "n": NEUS_.darkened(0.25),
	"B": KNOOP, "b": KNOOP_D, "W": Color("#F4F7FB"), "V": Color("#D5DFEB"), "t": Color("#9FA9B8"), "q": Color("#F3D678"), "Q": Color("#C79A45")}, true)

func _in_pixels(img: Image, z: Dictionary, o: Vector2i, spiegel: bool, K: Dictionary) -> void:
	_op_het_blad(img, z, o, spiegel)
	for i in 3: _rij(img, z, "knoop%d" % i, ["BB", "Bb"], K, o, spiegel)
	_rij(img, z, "zak", briefje, K, o, spiegel, Vector2i(0, -2))
	if s.has("nat"):
		var k := {"b": Color("#BFE4F6"), "B": Color("#86BEE2")}
		for i in 5: _erop(img, z, "drup%d" % i, [".b.", "bbB", ".B."] if i % 2 == int(s["nat"]) % 2 else ["b", "B"], k, o, spiegel, Vector2i(0, [1, 3, 2, 4, 2][i] + (3 if int(s["nat"]) == 2 else 0)), true)
	if s.has("wolk"): _erop(img, z, "wolk", [".WWW..", "WWWWW.", "WWWWWV", ".VWWV."] if not spiegel else ["..WWW.", ".WWWWW", "VWWWWW", ".VWWV."], K, o, spiegel, Vector2i.ZERO, true)
