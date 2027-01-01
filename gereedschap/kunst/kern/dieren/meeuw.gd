# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster.gd"
## Meeuw, fotograaf en roddelaar (Bron), en een van de drie meeuwen van Praatum (Klopt). Breed en wit, met grijze vleugels, zwarte punten, gele zwempoten en een haaksnavel met een rode stip. Zijn wenkbrauwen staan
## schuin: brutaal. Praat hij, dan houdt hij een vleugel naast zijn snavel, want het is een geheim. Houdingen, poten en vleugels komen van ekster.gd.
##   krijst (A en B)    kop in de nek, snavel zo wijd als hij gaat
##   glijdt (A en B)    zo landt hij. A: op zijn hakken, achterover; B: hij staat bijna stil, en schiet voorover. Ook `landt`
##   roddelt (A en B)   hij buigt zich naar je toe en fluistert; met _knipper
##   steelt (A en B)    hij kijkt de andere kant op, en zijn vleugel gaat ergens heen
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): krijst 110, glijdt 260, roddelt 220, steelt 420.
## Met een camera om zijn nek: meeuw@foto.gd. De drie meeuwen van Praatum zijn deze, meeuw@jong.gd (gespikkeld, de kleinste) en meeuw@kap.gd (een kokmeeuw met een bruine kap): zij veranderen alleen `kleuren`.
const WIT_M := Color("#FBFAF6")
const GRIJS := Color("#A8B5C8")
const GRIJS_D := Color("#8798B0")
const TOP := Color("#3C4054")
const GEEL := Color("#F4C044")
const GEEL_D := Color("#D39A30")
const STIP_ := Color("#E2503E")

func _init() -> void:
	BOUW = {"groot": 1.0, "hoog": 10.6, "zit": 5.4, "helling": 0.38, "kop": Vector3(7.0, 6.9, 0), "schouder": Vector3(3.0, 2.2, 4.5), "heup": Vector3(-0.5, -3.8, 2.1), "voet": Vector3(0.5, 0.55, 2.4),
		"draai": 0.12, "scheef": 0.0, "knik": -0.10}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": WIT_M, "d": GRIJS, "e": GEEL, "l": WIT_M, "k": WIT_M, "g": GRIJS_D, "t": TOP, "o": GEEL_D, "s": STIP_, "p": GEEL, "w": Color("#77859C")},
		"loop": [1.0, 0.40, 1.4], "staat": "twee", "huid": WIT_M, "plek": "pontkade",
		"eigen": _eigen().merged({"krijstA": {"oog": 1}, "krijstB": {"oog": 1}, "glijdtA": {"oog": 4}, "glijdtB": {"oog": 3}, "roddeltA": {"oog": 5}, "roddeltB": {"oog": 5}, "roddelt_knipper": {"oog": 3}, "steeltA": {"oog": 5}, "steeltB": {"oog": 5}}),
		"ook": {"snuif": "hap1", "krijst": "krijstA", "glijdt": "glijdtA", "landt": "glijdtA", "roddelt": "roddeltA", "steelt": "steeltA"},
	}

func doe() -> Dictionary: return super().merged({
	"kijk": {"kop": [0.6, 1.0, 0.4], "draai": 0.46, "scheef": -0.16, "knik": 0.02},
	"praatA": {"bek": 2.6, "kop": [0.8, 0.5, 0.0], "knik": -0.08, "helt": 0.06, "ver": [0.80, 0.80, 0.30]}, "praatB": {"bek": 0.9, "kop": [0.6, 0.0, 0.0], "knik": 0.02, "helt": 0.06, "ver": [0.84, 0.72, 0.30]},
	"loopA": {"rol": 0.12, "voetv": [2.8, 0.9, 0.35], "voetd": [-1.8, 0.0, -0.1], "kop": [0.9, -0.2, 0.0], "staart": [0.06, -0.10, 1.0]}, "loopM": {"op": 0.4, "voetd": [0.6, 1.4, -0.3], "kop": [-0.3, 0.4, 0.0]}, "loopB": {"rol": -0.12, "voetd": [2.8, 0.9, 0.35], "voetv": [-1.8, 0.0, -0.1], "kop": [0.9, -0.2, 0.0], "staart": [0.06, 0.10, 1.0]},
	"krijstA": {"helt": -0.10, "bol": 0.5, "kop": [0.6, 2.4, 0.0], "knik": -0.46, "draai": -1.24, "bek": 4.4, "dicht": [-0.70, 0.10, 0.90], "ver": [-0.50, 0.20, 1.0], "staart": [0.20, 0.0, 1.3]}, "krijstB": {"helt": -0.06, "bol": 0.3, "kop": [0.9, 1.6, 0.0], "knik": -0.30, "draai": -1.24, "bek": 3.4, "dicht": [-0.70, -0.16, 0.90], "ver": [-0.50, -0.06, 1.0], "staart": [0.14, 0.0, 1.2]},
	"glijdtA": {"helt": -0.62, "laag": 1.8, "kop": [0.6, -0.6, 0.0], "knik": 0.36, "bek": 1.6, "dicht": [-0.55, 0.85, 0.80], "ver": [-0.15, 0.90, 1.0], "voetd": [5.2, 0.0, 0.7], "voetv": [4.4, 0.0, 0.7], "staart": [0.30, 0.0, 1.5]}, "glijdtB": {"helt": 0.44, "laag": 0.6, "kop": [1.0, -1.6, 0.0], "knik": 0.20, "bek": 0.8, "dicht": [-0.85, 0.55, 0.70], "ver": [-0.60, 0.65, 1.0], "voetd": [1.6, 0.0, 0.0], "voetv": [0.8, 0.0, 0.0], "staart": [0.44, 0.0, 1.4]},
	"roddeltA": {"helt": 0.24, "kop": [1.8, -1.6, 1.2], "draai": 0.30, "scheef": 0.20, "bek": 1.6, "ver": [0.80, 0.50, 0.10]}, "roddeltB": {"helt": 0.24, "kop": [1.8, -1.9, 1.2], "draai": 0.30, "scheef": 0.20, "bek": 0.4, "ver": [0.80, 0.50, 0.10]}, "roddelt_knipper": {"als": "roddeltB"},
	"steeltA": {"kop": [-0.6, 0.8, 1.2], "draai": 0.70, "knik": -0.16, "ver": [1.0, -0.30, 0.10]}, "steeltB": {"kop": [-0.6, 1.0, 1.2], "draai": 0.78, "knik": -0.20, "ver": [1.0, -0.62, 0.10], "helt": 0.06},
	"schrikA": {"op": 3.0, "helt": -0.20, "kop": [-0.8, 1.6, 0.0], "dicht": [-0.45, 0.80, 0.85], "ver": [0.15, 0.75, 1.0], "bek": 2.4, "draai": 0.10, "voetd": [1.6, 0.0, 0.5], "voetv": [0.3, 0.8, 0.5], "staart": [0.50, 0.0, 1.5], "bol": 0.4},
	"vliegA": {"stand": "lucht", "op": 7.0, "helt": 0.34, "kop": [1.2, -2.2, 0.0], "dicht": [-0.10, 0.62, 1.0], "ver": [-0.06, 0.62, 1.0], "staart": [-0.10, 0.0, 1.3]}, "vliegB": {"stand": "lucht", "op": 8.2, "helt": 0.34, "kop": [1.2, -2.2, 0.0], "dicht": [-0.10, -0.24, 1.0], "ver": [-0.06, -0.24, 1.0], "staart": [-0.10, 0.0, 1.3]},
}, true)

# ------------------------------------------------------------------------------ lijf

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.6, 0, 0), Vector3(7.0, 5.0 + b * 0.5, 4.9 + b * 0.6), C["b"], "lijf")
	_bol(Vector3(3.2, 1.2, 0), Vector3(4.8 + b * 0.4, 5.0 + b * 0.5, 4.8 + b * 0.5), C["b"], "lijf", 2.6)
	_kleur(Vector3(-3.4, 4.6, 0), Vector3(6.0, 2.6, 3.6), C["d"], "lijf")

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(3.6, 2.8, 0), kop + Vector3(-0.6, 0.4, 0), 4.3, 3.9, C["b"], "lijf", 1.8)

func _staart(t: Transform3D) -> void:
	var w: Array = s["staart"]
	_T = t * Transform3D(Basis.IDENTITY, Vector3(-6.0, 0.6, 0)) * _stelsel(Vector3.ZERO, float(w[0]) + 0.30, 0.0, 0.0)
	for i: int in [-1, 1, 0]:
		var langs := Vector3(-1, 0, i * 0.26 * float(w[2]) + float(w[1])).normalized()
		_blad(langs * 3.2, langs, Vector3(0, 0, 1), Vector3(3.6, 1.7, 0.7), C["b"], "staart%d" % i, -0.1)
	_T = Transform3D.IDENTITY

func pootkleur() -> Color: return C["p"]
func pootmaat() -> Vector2: return Vector2(0.56, 3.0)
func teenwijd() -> float: return 0.60
func _bovenpoot(_t: Transform3D, heup: Vector3, _kant: float) -> void:
	_T = Transform3D.IDENTITY
	_bol(heup + Vector3(0, 0.8, 0), Vector3(2.2, 2.2, 1.9), C["b"], "lijf", 1.6)

## Zwempoten: drie tenen met een vlies ertussen.
func _voet(g: String) -> void:
	super(g)
	_bol(Vector3(1.5, -0.15, 0), Vector3(1.7, 0.45, 1.5), (C["p"] as Color).darkened(0.14), g, 0.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.3, 1.6, 0), Vector3(5.0, 4.5, 4.7), C["k"], "kop")
	_bol(Vector3(1.9, 0.5, 0), Vector3(3.9, 3.2, 4.0), C["k"], "kop", 1.6)
	for i in 2: _blad(Vector3(-2.6 - i * 1.0, 5.6 - i * 0.5, 0.6 - i * 1.0), Vector3(-1, 0.62 - i * 0.3, 0.1), Vector3(0, 0, 1), Vector3(1.9, 0.7, 0.55), C["k"], "kop", 0.4)      # een paar veertjes in de war van de wind
	var o := _bek()
	_T = t * _stelsel(Vector3(5.2, 0.9 + o * 0.12, 0), 0.05 - o * 0.10)
	_staf(Vector3(-0.8, 0.0, 0), Vector3(3.8, 0.1, 0), 1.65, 1.25, C["e"], "snavel", 0.4)
	_staf(Vector3(3.8, 0.1, 0), Vector3(5.5 + o * 0.2, -1.2, 0), 1.25, 0.55, C["e"], "snavel", 0.5)
	_wijs("gat", Vector3(1.8, 0.9, 0.7))
	_wijs("bek", Vector3(4.6, -1.4, 0))
	_T = t * _stelsel(Vector3(5.0, -0.3 - o * 0.16, 0), 0.05 + o * 0.17)
	_staf(Vector3(-0.6, 0.0, 0), Vector3(2.6, 0.0, 0), 1.25, 1.05, C["o"], "onder", 0.4)
	_staf(Vector3(2.6, 0.0, 0), Vector3(4.4 + o * 0.2, -0.1, 0), 1.05, 0.50, C["o"], "onder", 0.4)
	_kleur(Vector3(3.5, -0.3, 0), Vector3(1.1, 1.3, 1.6), C["s"], "onder")
	_T = t
	_keelgat(o, Vector3(5.6, 0.3, 0), 1.35)
	_wijs("kop", Vector3(0, 1.6, 0))
	_wijs("oog_ver", Vector3(4.0, 2.4, -2.5))
	_wijs("oog", Vector3(2.9, 2.4, 3.4))
	_wijs("blos", Vector3(2.6, -0.1, 4.0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	var m: Vector3 = BOUW["schouder"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.24), Vector3(m.x - 2.4, m.y - 1.2, kant * (m.z + til * 0.5 + float(s["bol"]) * 0.4)))
	for i in 2: _blad(Vector3(-7.4 - i * 0.9, -0.6 + i * 0.9, kant * (i * 0.15)), Vector3(-1, 0.02 + i * 0.05, -kant * 0.26), Vector3(0, 1, 0), Vector3(4.6, 1.15, 0.8), C["t"], g + "p%d" % i)
	_blad(Vector3(-1.4, 0.3, kant * 0.5), Vector3(-1, -0.06, 0), Vector3(0, 1, kant * 0.12), Vector3(6.4, 3.3, 1.4), C["d"], g)
	for q: Array in [[-1.6, -0.6], [-3.6, 0.5], [0.4, 0.8]]: _kleur(Vector3(q[0], q[1], kant * 1.7), Vector3(1.5, 0.45, 1.4), C["g"], g, Vector3(0, 0, 0.12))
	_kleur(Vector3(-5.4, -1.6, kant * 1.0), Vector3(2.6, 1.1, 2.0), C["b"], g, Vector3(0, 0, 0.2))

func veren() -> Array: return [[[C["d"], C["t"]], [C["g"], C["t"]]], C["d"], C["b"]]
func spanwijdte() -> Array: return [6.2, 3.9, 1.35, 5] if str(s["stand"]) != "lucht" else [7.8, 4.4, 1.45, 6]

# ------------------------------------------------------------------------------ ogen, in pixels

## Zijn wenkbrauwen lopen schuin naar zijn snavel. Stand 5: hij kijkt opzij, of iemand hem hoort.
const OOG_M := {                               ## [dichtbij, ver]
	0: [["GG....", ".GGGG.", "..XXGG", ".XXoX.", ".XXXX.", "..XX.."], ["...GG", ".GGG.", "GXX..", "XXoX.", "XXXX.", ".XX.."]],
	1: [["......", "......", ".XXXX.", "XX..XX", "X....X", "......"], [".....", ".....", ".XXX.", "XX.XX", "X...X", "....."]],
	2: [["....GG", "..GG..", "GGXX..", ".XXoX.", ".XXXX.", "..XX.."], ["GG...", "..GG.", ".XXGG", "XXoX.", "XXXX.", ".XX.."]],
	3: [["GG....", ".GGGG.", "....GG", "X....X", "XX..XX", ".XXXX."], ["...GG", ".GGG.", "G....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	5: [["GG....", ".GGGGG", ".wwXX.", ".wwXX.", ".wwXX.", "..ww.."], ["...GG", "GGGG.", "wwXX.", "wwXX.", "wwXX.", ".ww.."]],
	-1: [["GG....", ".GGGG.", "..XXGG", ".XXXX.", ".XXoX.", "..XX.."], ["...GG", ".GGG.", "GXX..", "XXXX.", "XXoX.", ".XX.."]],
}

func ogen_kaart() -> Dictionary: return OOG_M
func oog_kleuren() -> Dictionary: return {"X": Color("#4F3D37"), "w": Color("#FFFFFF") if int(p["oog"]) == 4 else Color("#E3DCD8"), "o": Color.WHITE, "G": C["w"], "r": Color("#F6B8A8"), "n": (C["o"] as Color).darkened(0.2)}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_zelf(img, z, o, spiegel)
	_erop(img, z, "gat", ["nn"], oog_kleuren(), o, spiegel)
