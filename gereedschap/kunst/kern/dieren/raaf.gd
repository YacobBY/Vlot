# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster.gd"
## Raaf (Tenzij): leest net zo goed als jij, en dat is vervelend. Groter dan de ekster en helemaal blauwzwart, met een zware snavel, ruige veren onder zijn kin, een klein rond brilletje en een leren tas met boeken.
## Rustig en gevaarlijk slim: hij beweegt zo min mogelijk. Houdingen, poten en vleugels komen van ekster.gd.
##   leest (A en B)     zijn neus in een boekje; B: hij kijkt even over de rand. Ook met _praatA, _praatB en _knipper
##   bril (A en B)      hij zet met een veer zijn brilletje recht
##   lachje (A en B)    hij heeft een gat in de regel gevonden
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): leest 1500, bril 420, lachje 300.
## Met een emmer op zijn kop: raaf@emmer.gd.
const BLAUWZWART := Color("#363F60")
const DONKER := Color("#293150")
const GLOED := Color("#4A5A96")
const GLOED_D := Color("#3C4878")
const PAARS := Color("#5A4F92")
const SNAVEL_R := Color("#8088A4")
const SNAVEL_RD := Color("#5C6480")
const GOUD := Color("#E3B04C")
const GLAS_ := Color("#E4F0F4")
const LEER := Color("#A8643E")
const LEER_D := Color("#7E4630")
const LEER_L := Color("#C98556")
const KAFT := Color("#B8473F")
const KAFT2 := Color("#3E8C80")
const PAPIER := Color("#FFF8E6")

func _init() -> void:
	BOUW = {"groot": 1.0, "hoog": 13.6, "zit": 7.6, "helling": 0.82, "kop": Vector3(10.9, 4.8, 0), "schouder": Vector3(4.8, 1.8, 4.5), "heup": Vector3(-0.6, -5.2, 2.0), "voet": Vector3(0.3, 0.55, 2.3),
		"draai": 0.08, "scheef": 0.0, "knik": -0.10}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": BLAUWZWART, "d": DONKER, "e": SNAVEL_R, "l": GLAS_},
		"loop": [0.9, 0.38, 0.9], "staat": "twee", "huid": BLAUWZWART, "plek": "rechtstraat",
		"eigen": _eigen().merged({"leestA": {"oog": -1}, "leestB": {}, "leest_knipper": {"oog": 3}, "leest_praatA": {"oog": -1}, "leest_praatB": {"oog": -1}, "brilA": {"oog": 3}, "brilB": {}, "lachjeA": {"oog": 2}, "lachjeB": {"oog": 1}}),
		"ook": {"snuif": "hap1", "leest": "leestA", "bril": "brilA", "lachje": "lachjeA"},
	}

func doe() -> Dictionary: return super().merged({
	"kijk": {"kop": [0.5, 0.2, 0.8], "draai": 0.36, "scheef": -0.16, "knik": 0.16},
	"kwispelA": {"til": 0.8, "bol": 0.4}, "kwispelB": {"til": 0.2, "staart": [0.10, 0.0, 1.0]},
	"praatA": {"bek": 2.2, "kop": [0.3, 0.5, 0.0], "knik": -0.08}, "praatB": {"bek": 0.7, "knik": 0.05},
	"wijs": {"ver": [1.0, 0.46, 0.35], "kop": [0.0, 0.4, 0.0], "knik": -0.04}, "wijs_praatA": {"als": "wijs", "bek": 2.2, "knik": -0.10, "kop": [0.2, 0.7, 0.0]}, "wijs_praatB": {"als": "wijs", "bek": 0.7},
	"wuifA": {"ver": [0.42, 0.95, 0.90]}, "wuifB": {"ver": [0.85, 0.50, 1.0]},
	"blijA": {"kop": [0.0, 0.4, 0.0], "til": 0.9, "bek": 0.7, "knik": -0.06, "bol": 0.3}, "blijB": {"kop": [0.0, 0.9, 0.0], "til": 1.7, "bek": 0.7, "knik": -0.10, "bol": 0.5},
	"sip": {"laag": 0.6, "helt": 0.10, "kop": [0.9, -2.6, 0.0], "knik": 0.38, "staart": [-0.10, 0.0, 0.8]},
	"zit": {"stand": "zit"}, "zit_knipper": {"stand": "zit"}, "zit_praatA": {"stand": "zit", "bek": 2.2, "kop": [0.3, 0.5, 0.0], "knik": -0.08}, "zit_praatB": {"stand": "zit", "bek": 0.7},
	"hap1": {"helt": 0.62, "kop": [1.0, -3.4, 0.0], "knik": 0.46, "staart": [0.30, 0.0, 1.0]}, "hap2": {"helt": 0.96, "laag": 1.4, "kop": [0.8, -6.4, 0.0], "knik": 0.86, "bek": 0.8, "staart": [0.40, 0.0, 1.0]},
	"loopA": {"rol": 0.07, "helt": 0.05, "voetv": [3.0, 0.9, 0.35], "voetd": [-2.0, 0.0, -0.1], "kop": [0.8, -0.2, 0.0]}, "loopM": {"op": 0.4, "voetd": [0.6, 1.6, -0.3], "kop": [-0.2, 0.3, 0.0]}, "loopB": {"rol": -0.07, "helt": 0.05, "voetd": [3.0, 0.9, 0.35], "voetv": [-2.0, 0.0, -0.1], "kop": [0.8, -0.2, 0.0]},
	"slaaptA": {"stand": "slaapt", "bol": 0.6, "kop": [0.2, -3.0, 0.0], "knik": 0.46}, "slaaptB": {"stand": "slaapt", "bol": 1.1, "kop": [0.2, -2.5, 0.0], "knik": 0.42},
	"vliegA": {"stand": "lucht", "op": 5.0, "helt": 0.84, "kop": [-0.6, -3.0, 0.0], "knik": -0.06, "dicht": [-0.14, 0.80, 1.0], "ver": [-0.08, 0.80, 1.0], "staart": [0.30, 0.0, 1.3]}, "vliegB": {"stand": "lucht", "op": 6.6, "helt": 0.84, "kop": [-0.6, -3.0, 0.0], "knik": -0.06, "dicht": [-0.10, -0.36, 1.0], "ver": [-0.06, -0.36, 1.0], "staart": [0.30, 0.0, 1.3]},
	"leestA": {"kop": [0.4, -0.8, 0.0], "knik": 0.34, "draai": 0.10, "ver": [0.95, 0.10, 0.16], "boek": true}, "leestB": {"kop": [0.0, 0.3, 0.2], "knik": 0.06, "draai": 0.30, "ver": [0.95, 0.10, 0.16], "boek": true}, "leest_knipper": {"als": "leestA"}, "leest_praatA": {"als": "leestA", "bek": 1.8, "knik": 0.22}, "leest_praatB": {"als": "leestA", "bek": 0.6},
	"brilA": {"kop": [0.2, -0.3, 0.0], "knik": 0.16, "draai": -0.10, "ver": [1.0, 0.62, 0.20]}, "brilB": {"kop": [0.1, 0.5, 0.0], "knik": -0.04, "draai": -0.04, "ver": [1.0, 0.74, 0.22]},
	"lachjeA": {"kop": [0.3, 0.2, 0.2], "draai": 0.22, "scheef": 0.14, "bek": 0.6, "til": 0.5}, "lachjeB": {"kop": [0.3, 0.7, 0.2], "draai": 0.22, "scheef": 0.18, "bek": 1.2, "til": 1.2, "bol": 0.3},
}, true)

# ------------------------------------------------------------------------------ lijf

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.6, 0, 0), Vector3(7.4, 4.8 + b * 0.5, 4.7 + b * 0.6), BLAUWZWART, "lijf")
	_bol(Vector3(3.8, 0.6, 0), Vector3(4.8 + b * 0.3, 4.7 + b * 0.5, 4.6 + b * 0.5), BLAUWZWART, "lijf", 2.6)
	_kleur(Vector3(4.2, -3.8, 1.4), Vector3(3.4, 1.8, 2.6), GLOED_D, "lijf")

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(5.6, 1.6, 0), kop + Vector3(-0.8, 0.2, 0), 4.2, 3.7, BLAUWZWART, "lijf", 1.8)
	# de ruige veren onder zijn kin
	for i in 5:
		var z: float = (i - 2) * 1.35
		var a := kop + Vector3(1.9 - absf(z) * 0.35, -2.6 + absf(z) * 0.2, z)
		_staf(a, a + Vector3(1.2, -5.2 + absf(z) * 0.6, z * 0.40), 1.30, 0.34, DONKER if i % 2 else GLOED, "bef%d" % (i % 2), 0.2)

func _staart(t: Transform3D) -> void:
	var w: Array = s["staart"]
	_T = t * Transform3D(Basis.IDENTITY, Vector3(-6.4, 0.9, 0)) * _stelsel(Vector3.ZERO, float(w[0]) + 0.16, 0.0, 0.0)
	for i: int in [-2, 2, -1, 1, 0]:
		var langs := Vector3(-1, 0, i * 0.12 * float(w[2]) + float(w[1])).normalized()
		var l: float = [4.6, 4.0, 3.2][absi(i)]
		_blad(langs * l, langs, Vector3(0, 0, 1), Vector3(l, 1.5, 0.7), DONKER if i % 2 else GLOED_D, "staart%d" % i, 0.1)
	_T = Transform3D.IDENTITY

func pootkleur() -> Color: return Color("#5A627E")
func pootmaat() -> Vector2: return Vector2(0.52, 3.2)
## Een broek van veren.
func _bovenpoot(_t: Transform3D, heup: Vector3, kant: float) -> void:
	_T = Transform3D.IDENTITY
	_bol(heup + Vector3(0, 0.9, 0), Vector3(2.3, 2.6, 1.9), BLAUWZWART, "lijf", 1.6)
	if str(s["stand"]) in ["op"]: _staf(heup, heup + Vector3(0.3, -2.0, kant * 0.1), 1.7, 1.0, BLAUWZWART, "lijf", 0.8)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.4, 1.6, 0), Vector3(4.9, 4.3, 4.5), BLAUWZWART, "kop")
	_bol(Vector3(2.0, 0.8, 0), Vector3(3.8, 3.1, 3.7), BLAUWZWART, "kop", 1.6)
	_kleur(Vector3(-1.6, 5.2, 0.0), Vector3(3.6, 1.6, 2.2), GLOED, "kop", Vector3(0, 0, 0.25))
	for i in 3: _blad(Vector3(-4.2, 2.6 - i * 1.5, (i - 1) * 1.6), Vector3(-1, -0.25 - i * 0.2, (i - 1) * 0.2), Vector3(0, 0, 1), Vector3(1.9, 1.0, 0.7), BLAUWZWART, "kop", 0.5)
	var o := _bek()
	_T = t * _stelsel(Vector3(4.9, 1.0 + o * 0.10, 0), 0.04 - o * 0.10)
	_staf(Vector3(-1.0, 0.2, 0), Vector3(3.2, 0.3, 0), 2.15, 1.80, SNAVEL_R, "snavel", 0.4)
	_staf(Vector3(3.2, 0.3, 0), Vector3(6.6 + o * 0.3, -1.3, 0), 1.80, 0.50, SNAVEL_R, "snavel", 0.5)
	_staf(Vector3(-1.4, 1.7, 0), Vector3(1.5, 1.7, 0), 1.05, 0.55, BLAUWZWART, "borstel")                  # de borstelveertjes op zijn snavel
	_wijs("bek", Vector3(5.2, -1.5, 0))
	_T = t * _stelsel(Vector3(4.7, -0.5 - o * 0.16, 0), 0.04 + o * 0.17)
	_staf(Vector3(-0.8, 0.0, 0), Vector3(2.8, 0.0, 0), 1.5, 1.2, SNAVEL_RD, "onder", 0.4)
	_staf(Vector3(2.8, 0.0, 0), Vector3(5.4 + o * 0.3, 0.0, 0), 1.2, 0.42, SNAVEL_RD, "onder", 0.4)
	_T = t
	_keelgat(o, Vector3(5.2, 0.3, 0), 1.5)
	_wijs("kop", Vector3(0, 1.6, 0))
	_wijs("oog_ver", Vector3(4.2, 2.5, -2.5))
	_wijs("oog", Vector3(3.3, 2.5, 3.3))
	_wijs("brug", Vector3(5.0, 3.2, 0.6))
	# de poot van zijn brilletje, langs zijn wang naar achteren
	_staf(Vector3(2.2, 2.9, 4.0), Vector3(-2.4, 3.2, 4.3), 0.30, 0.28, GOUD, "brilpoot")
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	var m: Vector3 = BOUW["schouder"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.16), Vector3(m.x - 3.2, m.y - 1.0, kant * (m.z - 0.1 + til * 0.4 + float(s["bol"]) * 0.4)))
	for i in 3: _blad(Vector3(-7.0 - i * 0.8, -1.4 + i * 1.2, kant * i * 0.1), Vector3(-1, -0.02 - i * 0.04, -kant * 0.22), Vector3(0, 1, 0), Vector3(4.8, 1.25, 0.8), DONKER if i != 1 else GLOED_D, g + "p%d" % i)
	_blad(Vector3(-1.0, 0.3, kant * 0.5), Vector3(-1, -0.08, -kant * 0.06), Vector3(0, 1, kant * 0.12), Vector3(6.2, 3.3, 1.4), GLOED_D, g)
	for q: Array in [[0.6, 1.2], [-1.6, -0.2], [-3.4, 1.0]]: _kleur(Vector3(q[0], q[1], kant * 1.7), Vector3(2.0, 0.5, 1.5), GLOED, g, Vector3(0, 0, 0.1))

func veren() -> Array: return [[[DONKER, DONKER], [GLOED_D, GLOED_D]], BLAUWZWART, GLOED_D]
func spanwijdte() -> Array: return [5.8, 4.0, 1.40, 5] if str(s["stand"]) != "lucht" else [7.4, 4.8, 1.50, 6]

# ------------------------------------------------------------------------------ zijn tas en zijn boek

func _erbij_aan(t: Transform3D, kop: Vector3) -> void:
	_tas(t)
	if s.has("boek"): _boek(t, kop)
	_T = Transform3D.IDENTITY

## Een leren tas op zijn heup, met een riem schuin over zijn borst, en er steekt een boek uit.
func _tas(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var m: Vector3 = t * Vector3(-2.2, -3.0, 6.2)
	if str(s["stand"]) == "lucht": m = t * Vector3(-1.0, -4.6, 4.0)
	if str(s["stand"]) in ["zit", "slaapt"]: m.y = maxf(m.y, 2.8)
	var weg: Array = [t * Vector3(6.6, 4.4, -2.6), t * Vector3(7.9, 1.8, 0.4), t * Vector3(5.8, -2.0, 3.9), m + Vector3(0.6, 2.2, 0.2)]
	for i in 3: _staf(weg[i], weg[i + 1], 0.62, 0.62, LEER_D, "riem", 0.2)
	_staf(m + Vector3(-0.8, 2.2, 0.0), t * Vector3(1.0, 3.6, 5.0), 0.55, 0.55, LEER_D, "riem", 0.2)
	_T = Transform3D(Basis(Vector3.UP, 0.42), m)
	_doos(Vector3(-0.9, 2.6, -0.1), Vector3(1.0, 1.9, 0.9), KAFT2, "boek1", 0.25)
	_doos(Vector3(0.9, 2.3, -0.1), Vector3(0.9, 1.7, 0.8), KAFT, "boek2", 0.25)
	_doos(Vector3(0, 0, 0), Vector3(3.1, 2.5, 1.5), LEER, "tas", 0.7)
	_doos(Vector3(0, 0.9, 0.5), Vector3(3.2, 1.6, 1.4), LEER_L, "klep", 0.6)
	_wijs("gesp", Vector3(0, -0.5, 2.0))

## Een open boekje, plat voor zijn snavel: je ziet de bladzijden. De regels zijn streepjes, in pixels.
func _boek(_t: Transform3D, kop: Vector3) -> void:
	var m := Vector3(kop.x + 8.8, kop.y - 5.6, 1.6)
	for kant: float in [-1.0, 1.0]:
		_T = Transform3D(Basis(Vector3.UP, 0.16) * Basis(Vector3.BACK, 0.10), m) * Transform3D(Basis(Vector3.RIGHT, -kant * 0.26), Vector3(0, 0, kant * 2.9))
		_doos(Vector3(0, -0.5, 0), Vector3(4.0, 0.40, 3.1), KAFT, "kaft%d" % kant, 0.2)
		_doos(Vector3(0, 0.15, 0), Vector3(3.6, 0.50, 2.8), PAPIER, "blad%d" % kant, 0.2)
		for i in 3: _wijs("regel%d%d" % [kant, i], Vector3(1.9 - i * 1.7, 0.8, 0.0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ ogen en bril, in pixels

## g rand van zijn bril, p glas, L ooglid, X oog, o glans.
const OOG_R := {                               ## [dichtbij, ver]
	0: [["..ggg..", ".gLLLg.", "gLLLLLg", "gpXXopg", "gpXXXpg", ".gpppg.", "..ggg.."], [".gggg.", "gLLLLg", "gpXopg", "gpXXpg", "gppppg", ".gggg."]],
	1: [["..ggg..", ".gpppg.", "gpXXXpg", "gXpppXg", "gpppppg", ".gpppg.", "..ggg.."], [".gggg.", "gppppg", "gpXXpg", "gXppXg", "gppppg", ".gggg."]],
	2: [["..ggg..", ".gLLLg.", "gLLLLLg", "gLLLLLg", "gpXXXpg", ".gpppg.", "..ggg.."], [".gggg.", "gLLLLg", "gLLLLg", "gpXXpg", "gppppg", ".gggg."]],
	3: [["..ggg..", ".gLLLg.", "gLLLLLg", "gLLLLLg", "gXXXXXg", ".gpppg.", "..ggg.."], [".gggg.", "gLLLLg", "gLLLLg", "gXXXXg", "gppppg", ".gggg."]],
	4: [["..ggg..", ".gpppg.", "gpppppg", "gppXppg", "gpppppg", ".gpppg.", "..ggg.."], [".gggg.", "gppppg", "gpXppg", "gppppg", "gppppg", ".gggg."]],
	-1: [["..ggg..", ".gLLLg.", "gLLLLLg", "gLLLLLg", "gpXXXpg", ".gXXXg.", "..ggg.."], [".gggg.", "gLLLLg", "gLLLLg", "gpXXpg", "gpXXpg", ".gggg."]],
}

func ogen_kaart() -> Dictionary: return OOG_R
func oog_kleuren() -> Dictionary: return {"X": Color("#3A2F33"), "p": GLAS_, "o": Color.WHITE, "L": Color("#5B6A9A"), "g": GOUD, "G": GOUD.darkened(0.15)}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_zelf(img, z, o, spiegel)
	_erop(img, z, "brug", ["ggg"], oog_kleuren(), o, spiegel)
	_erop(img, z, "gesp", ["gg", "gg"], oog_kleuren(), o, spiegel)
	if s.has("boek"):
		for kant in [-1, 1]:
			for i in 3: _erop(img, z, "regel%d%d" % [kant, i], ["rr..", "..rr"], {"r": Color("#9C93A6")}, o, spiegel)
