# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@tram.gd"
## DE KRANTENJONGEN van Monding (Bron): een kleine rat, met een pet die te groot is en een tas die nog veel groter is. Spitse snuit, twee voortanden, een hap uit een oor, een lange roze staart en een gestreepte trui.
## Hij roept de koppen, en gelooft ze allemaal.
##   roept (A en B)     een krant hoog in de lucht, zijn andere poot als een toeter aan zijn mond. Ook met _knipper
##   geeft              hij houdt je de krant voor. Ook geeft_praatA, geeft_praatB en geeft_knipper
##   leeg               een wit vel hoog in de lucht, en zijn mond dicht: de lege voorpagina. Ook leeg_knipper
##   schrijft (A en B)  hij schrijft mee op een strook, met een stompje potlood. Ook met _knipper
## Het midden van de krant staat bij `anker` als `krant` (in roept, geeft, leeg en schrijft).
##   rent (A, M, B)     zo hard als hij kan, met zijn tas achter hem aan
## Op de krant staan streepjes: het spel zet er zelf letters op. Hoe hij van voren en van achteren apart gebouwd wordt, en hoe een houding een regel in een tabel is, komt van schildpad@tram.gd.
const TRUI := Color("#F6F0E2")
const STREEP := Color("#4A6692")
const BROEK := Color("#6B5A52")
const PET_ := Color("#8C9A64")
const PET_D := Color("#69764C")
const PET_R := Color("#7B8957")
const PET_L := Color("#A89A5E")
const TAS := Color("#E5CD9C")
const TAS_D := Color("#BF9F6C")
const TAS_R := Color("#B9574C")
const RIEM := Color("#8F6344")
const KRANT := Color("#FDF9EC")
const KRANT_D := Color("#D8D2C4")
const ROZE := Color("#EBA79F")
const ROZE_D := Color("#CC8480")

const ARMEN := {
	"netjes": [Vector3(0.6, 3.6, 5.0), Vector3(4.0, 3.6, 3.0)], "riem": [Vector3(0.6, 3.6, 5.0), Vector3(4.0, 3.6, 3.0)], "heup": [Vector3(-0.6, 3.8, 6.4), Vector3(1.8, 1.4, 4.4)],
	"praat": [Vector3(1.6, 4.6, 5.6), Vector3(5.0, 7.0, 6.6)], "praat_laag": [Vector3(1.6, 4.2, 5.6), Vector3(5.4, 4.6, 5.8)],
	"wijst": [Vector3(3.4, 6.4, 5.0), Vector3(8.2, 7.6, 6.8)],
	"zwaaitA": [Vector3(0.8, 8.2, 7.6), Vector3(1.2, 13.2, 10.6)], "zwaaitB": [Vector3(1.0, 7.2, 7.8), Vector3(2.4, 10.4, 12.0)],
	"juichtA": [Vector3(0.6, 9.2, 7.6), Vector3(1.0, 15.0, 10.4)], "juichtB": [Vector3(0.8, 8.0, 7.8), Vector3(1.6, 12.2, 11.4)],
	"schrikt": [Vector3(2.2, 5.4, 5.8), Vector3(4.2, 9.0, 5.4)], "slap": [Vector3(0.4, 3.4, 4.8), Vector3(1.4, -0.4, 4.6)], "zit": [Vector3(1.4, 3.2, 5.2), Vector3(4.8, 1.6, 3.0)],
	"hap": [Vector3(2.2, 4.6, 5.2), Vector3(5.8, 7.4, 1.6)], "toeter": [Vector3(2.0, 6.0, 7.2), Vector3(5.6, 9.6, 7.2)],
	"krantA": [Vector3(0.6, 9.4, 7.6), Vector3(1.2, 15.0, 10.6)], "krantB": [Vector3(0.8, 8.2, 8.0), Vector3(2.0, 12.4, 12.2)], "strookD": [Vector3(1.8, 3.8, 5.2), Vector3(5.2, 4.8, 3.0)], "potloodA": [Vector3(3.0, 4.6, 5.0), Vector3(7.0, 6.0, 0.2)], "potloodB": [Vector3(3.0, 4.6, 5.2), Vector3(7.4, 5.4, 1.2)],
	"geeftD": [Vector3(2.2, 3.8, 5.4), Vector3(5.0, 3.6, 4.4)], "geeftV": [Vector3(4.4, 4.4, 4.2), Vector3(9.4, 4.0, 3.4)],
	"stapt": [Vector3(0.8, 3.6, 5.2), Vector3(3.4, 1.4, 5.0)], "stapt_ver": [Vector3(-1.0, 3.8, 5.4), Vector3(-1.8, 0.6, 5.2)], "rentA": [Vector3(-1.6, 4.4, 5.6), Vector3(-4.2, 6.0, 5.4)], "rentB": [Vector3(2.0, 4.0, 5.0), Vector3(5.0, 6.4, 4.0)],
}
const R := ["riem", "heup"]
const HOUD := {
	"rust": {"arm": R}, "knipper": {"arm": R}, "kijk": {"arm": R, "draai": -0.30, "scheef": 0.12, "kop": [0.3, 0.5, -0.2], "zwiep": 0.5},
	"praatA": {"arm": ["riem", "praat"], "kop": [0.2, 0.4, 0.0], "knik": -0.12, "zwiep": 0.6}, "praatB": {"arm": ["riem", "praat_laag"], "knik": 0.03},
	"wijs": {"arm": ["riem", "wijst"], "helt": 0.06, "kop": [0.4, 0.2, 0.0], "zwiep": 0.7},
	"wuifA": {"arm": ["riem", "zwaaitA"], "scheef": 0.08, "zij": 0.04}, "wuifB": {"arm": ["riem", "zwaaitB"], "scheef": -0.04, "zwiep": 0.6},
	"blijA": {"arm": R, "scheef": 0.12, "zij": 0.07, "kop": [0.1, 0.3, 0.0], "zwiep": 0.8}, "blijB": {"arm": R, "scheef": -0.10, "zij": -0.05, "op": 1.3, "kop": [0.1, 0.5, 0.0], "zwiep": 0.3, "pet": 0.5},
	"juichA": {"arm": ["juichtB", "juichtA"], "op": 3.6, "knik": -0.18, "kop": [0.0, 0.5, 0.0], "pet": 1.8, "zwiep": 1.0, "voetd": [-0.6, 0.0], "voetv": [0.8, 0.4]}, "juichB": {"arm": ["riem", "juichtB"], "knik": -0.10, "kop": [0.0, 0.3, 0.0], "zwiep": 0.5},
	"schrikA": {"arm": "schrikt", "op": 2.6, "helt": -0.12, "kop": [-0.6, 1.2, 0.0], "pet": 2.8, "zwiep": 1.3}, "schrikB": {"arm": "schrikt", "helt": -0.08, "kop": [-0.6, 0.6, 0.0], "pet": 0.7, "zwiep": 1.1},
	"sip": {"arm": ["riem", "slap"], "helt": 0.14, "kop": [0.9, -1.4, 0.0], "knik": 0.28, "zwiep": -0.3, "pet": -0.5},
	"zit": {"stand": "zit", "arm": ["riem", "zit"]}, "zit_knipper": {"als": "zit"}, "zit_praatA": {"als": "zit", "arm": ["riem", "praat"], "kop": [0.2, 0.4, 0.0], "knik": -0.12}, "zit_praatB": {"als": "zit", "arm": ["riem", "praat_laag"]},
	"hap1": {"arm": "hap", "knik": 0.14, "kop": [0.3, -0.3, 0.0]}, "hap2": {"arm": "hap", "knik": 0.24, "kop": [0.6, -0.8, 0.0]},
	"slaaptA": {"stand": "zit", "arm": ["riem", "zit"], "helt": 0.14, "kop": [0.8, -2.0, 0.4], "knik": 0.36, "scheef": 0.18, "pet": -0.6, "zwiep": -0.3}, "slaaptB": {"stand": "zit", "arm": ["riem", "zit"], "helt": 0.12, "kop": [0.8, -1.5, 0.4], "knik": 0.32, "scheef": 0.18, "pet": -0.6, "zwiep": -0.3},
	"loopA": {"arm": ["riem", "stapt"], "voetd": [2.2, 0.6], "voetv": [-2.0, 0.0], "zij": 0.07, "helt": 0.07, "zwiep": 0.3}, "loopM": {"arm": R, "voetd": [0.3, 1.0], "op": 0.5, "helt": 0.05, "zij": 0.03}, "loopB": {"arm": ["riem", "stapt_ver"], "voetd": [-2.0, 0.0], "voetv": [2.2, 0.6], "zij": -0.02, "helt": 0.07, "zwiep": 0.6},
	"roeptA": {"arm": ["toeter", "krantA"], "krant": "hoog", "knik": -0.38, "kop": [0.2, 0.7, 0.2], "draai": 0.04, "scheef": 0.06, "op": 0.6, "bek": 1.0, "zwiep": 0.9, "pet": 0.4}, "roeptB": {"arm": ["toeter", "krantB"], "krant": "hoog", "knik": -0.26, "kop": [0.2, 0.3, 0.2], "draai": 0.00, "scheef": -0.05, "bek": 0.5, "zwiep": 0.5},
	"roept_knipper": {"als": "roeptB"},
	"geeft": {"arm": ["geeftD", "geeftV"], "krant": "voor", "knik": 0.02, "kop": [0.1, 0.6, 0.0], "zwiep": 0.5}, "geeft_knipper": {"als": "geeft"}, "geeft_praatA": {"als": "geeft", "knik": -0.12, "kop": [0.2, 0.9, 0.0]}, "geeft_praatB": {"als": "geeft"},
	"leeg": {"arm": ["riem", "krantA"], "krant": "hoog", "wit": 1, "kop": [0.1, 0.4, 0.0], "zwiep": 0.3}, "leeg_knipper": {"als": "leeg"},
	"schrijftA": {"arm": ["strookD", "potloodA"], "krant": "strook", "knik": 0.22, "kop": [0.5, -0.4, 0.0], "zwiep": 0.5}, "schrijftB": {"arm": ["strookD", "potloodB"], "krant": "strook", "knik": 0.20, "kop": [0.5, -0.4, 0.0], "scheef": 0.06, "zwiep": 0.7}, "schrijft_knipper": {"als": "schrijftA"},
	"rentA": {"arm": ["rentA", "rentB"], "helt": 0.34, "kop": [1.4, -0.6, 0.0], "knik": -0.12, "voetd": [3.6, 1.2], "voetv": [-4.0, 1.6], "op": 1.0, "zwiep": 1.1, "pet": 0.6, "tas": 0.9}, "rentM": {"arm": ["riem", "stapt"], "helt": 0.30, "kop": [1.2, -0.9, 0.0], "knik": -0.10, "voetd": [0.6, 0.0], "voetv": [-0.4, 1.4], "zwiep": 0.8, "tas": 0.4}, "rentB": {"arm": ["rentB", "rentA"], "helt": 0.34, "kop": [1.4, -0.6, 0.0], "knik": -0.12, "voetd": [-4.0, 1.6], "voetv": [3.6, 1.2], "op": 1.0, "zwiep": 1.3, "pet": 0.6, "tas": 1.0},
}

func _init() -> void:
	BOUW = {"groot": 0.98, "hoog": 5.6, "zit": 3.6, "nek": 0.5, "draai": 0.44}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A3968E"), "d": Color("#7A6D68"), "e": ROZE, "l": Color("#F3EADF")},
		"loop": [1.1, 0.36, 1.6], "staat": "twee", "plek": "gracht",
		"alleen_voor": ["roept_knipper", "geeft", "geeft_knipper", "geeft_praatA", "geeft_praatB", "leeg", "leeg_knipper", "schrijftA", "schrijftB", "schrijft_knipper", "zit_knipper", "zit_praatA", "zit_praatB"],
		"eigen": {"roeptA": {"mond": 4}, "roeptB": {"mond": 4}, "roept_knipper": {"oog": 3, "mond": 1}, "geeft": {"mond": 1}, "geeft_knipper": {"oog": 3, "mond": 1}, "geeft_praatA": {"mond": 3}, "geeft_praatB": {"mond": 1},
			"leeg": {}, "leeg_knipper": {"oog": 3}, "schrijftA": {"oog": -1}, "schrijftB": {"oog": -1}, "schrijft_knipper": {"oog": 3},
			"rentA": {"mond": 1}, "rentM": {"mond": 1}, "rentB": {"mond": 1}, "zit_knipper": {"oog": 3}, "zit_praatA": {"mond": 3}, "zit_praatB": {}},
		"ook": {"roept": "roeptA", "rent": "rentA", "schrijft": "schrijftA"},
	}

func doe() -> Dictionary: return HOUD
func armen() -> Dictionary: return ARMEN

# ------------------------------------------------------------------------------ staart, tas en lijf

func _schild(t: Transform3D) -> void:
	_staart(t)
	_de_tas(t)

## Een lange roze staart, met ringetjes; hij krult mee met wat de rat voelt.
func _staart(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var u: float = s.get("zwiep", 0.3)
	var op: float = float(s["op"]) * 0.6
	var zit_: bool = s["stand"] == "zit"
	var a := t * Vector3(-3.0, -1.6, -0.6)
	var l: Array = [a, Vector3(-5.0, 1.2 + op, -4.8), Vector3(-0.6, 0.9 + op, -9.0), Vector3(5.6, 0.8 + op + u * 1.2, -10.2), Vector3(10.4, 1.0 + op + u * 4.2, -7.2)]
	if zit_: l = [a, Vector3(-5.0, 1.2, -4.0), Vector3(-2.4, 0.9, -8.6), Vector3(3.0, 0.9 + maxf(u, 0.0), -10.6), Vector3(7.6, 1.0 + maxf(u, 0.0) * 3.0, -8.8)]
	var vorig: Vector3 = l[0]
	for i in 16:
		var v := (i + 1.0) / 16.0 * 4.0
		var n := mini(int(v), 3)
		var w := (l[n] as Vector3).cubic_interpolate(l[n + 1], l[maxi(n - 1, 0)], l[mini(n + 2, 4)], v - n)
		_staf(vorig, w, lerpf(0.92, 0.36, i / 16.0), lerpf(0.92, 0.36, (i + 1) / 16.0), ROZE if i % 3 else ROZE_D, "staart", 0.1)
		vorig = w

## De tas hangt aan een riem over zijn schouder, aan de kant die je ziet, en sleept bijna over de grond. Er steken kranten uit, opgerold en gevouwen.
func _de_tas(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var w: float = s.get("tas", 0.0)
	var m: Vector3 = t * Vector3(-1.8 - w * 2.6, -0.4 + w * 2.0, 7.4)
	m.y = maxf(m.y, 5.0)
	var schouder := t * Vector3(-0.4, 9.0, -2.4)
	_staf(schouder, t * Vector3(3.4, 6.6, 0.8), 0.62, 0.62, RIEM, "riem", 0.2)                       # over zijn borst
	_staf(t * Vector3(3.4, 6.6, 0.8), m + Vector3(1.6, 3.4, -0.6), 0.62, 0.62, RIEM, "riem", 0.2)
	_staf(schouder, t * Vector3(-3.6, 5.4, 1.2), 0.62, 0.62, RIEM, "riem2", 0.2)                     # en over zijn rug
	_staf(t * Vector3(-3.6, 5.4, 1.2), m + Vector3(-2.0, 3.4, -0.8), 0.62, 0.62, RIEM, "riem2", 0.2)
	_T = Transform3D(Basis(Vector3.BACK, 0.06 + w * 0.5), m)
	var T := _T
	var n := 1
	for q: Array in [[Vector3(2.5, 4.6, -1.0), -0.16, 2.5, KRANT_D], [Vector3(-2.2, 5.0, 0.2), 0.20, 2.7, KRANT], [Vector3(0.9, 4.4, 1.1), -0.10, 2.5, KRANT]]:      # gevouwen kranten, naar jou toe
		_T = T * Transform3D(Basis(Vector3.UP, kijker()) * Basis(Vector3.RIGHT, -0.30) * Basis(Vector3.BACK, q[1]), q[0])
		_doos(Vector3(0, 0, 0), Vector3(2.1, q[2], 0.45), q[3], "krant%d" % n, 0.12)
		_wijs("blad%d" % n, Vector3(0, float(q[2]) * 0.52, 0.5))
		n += 1
	_T = T
	_staf(Vector3(3.9, 2.0, 0.4), Vector3(6.0, 6.6, 0.9), 1.0, 1.0, KRANT, "rol")
	_kleur(Vector3(6.3, 7.2, 1.0), Vector3(0.72, 0.9, 0.72), KRANT_D, "rol")
	_bol(Vector3(0, -0.8, 0.2), Vector3(5.3, 4.1, 3.1), TAS, "tas")
	_doos(Vector3(0, 0.6, 0), Vector3(4.8, 3.3, 2.3), TAS, "tas", 1.4)
	_kleur(Vector3(0, 3.5, 0), Vector3(12, 0.70, 12), TAS_D, "tas")
	_kleur(Vector3(0, 0.2, 0), Vector3(12, 0.62, 12), TAS_R, "tas")
	_kleur(Vector3(0, -4.4, 0), Vector3(12, 1.5, 12), TAS_D, "tas")
	_T = Transform3D.IDENTITY

## Iets plats (een krant) draait zo naar wie kijkt, van voren en van achteren.
func kijker() -> float: return PI / 4.0 if not achter else -PI / 4.0

func _kleed(t: Transform3D, _zit: bool) -> void:
	_T = t
	_bol(Vector3(0, 0.0, 0), Vector3(3.7, 3.4, 3.9), BROEK, "lijf")
	_staf(Vector3(0.0, 2.2, 0), Vector3(0.2, 6.6, 0), 3.7, 3.1, TRUI, "lijf", 1.2)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(0.1, 7.0, kant * 2.3), Vector3(1.9, 1.5, 1.7), TRUI, "lijf", 1.2)
	_kleur(Vector3(0, -2.2, 0), Vector3(9, 3.4, 9), BROEK, "lijf")
	for i in 4: _kleur(Vector3(0, 2.2 + i * 1.9, 0), Vector3(9, 0.48, 9), STREEP, "lijf")
	_T = Transform3D.IDENTITY

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(0.3, 7.6, 0), kop + Vector3(-0.4, -1.0, 0), 2.6, 2.8, C["b"], "nek", 0.8)

func _benen(heup: Vector3, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			_staf(heup + Vector3(0.8, -0.8, kant * 2.0), Vector3(5.0, 1.7, kant * 2.6), 1.8, 1.4, BROEK, g)
			_staf(Vector3(4.6, 1.6, kant * 2.6), Vector3(7.0, 1.0, kant * 2.8), 1.1, 1.0, C["b"], "kuit%d" % kant)
			_staf(Vector3(7.4, 0.9, kant * 2.8), Vector3(8.0, 3.0, kant * 3.0), 1.1, 0.9, ROZE, "voet%d" % kant)
			continue
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var v := Vector3(0.4 + float(q[0]), float(q[1]) + float(s["op"]) * 0.8, kant * 2.2)
		var knie := (heup + Vector3(0.2, -1.0, kant * 1.9)).lerp(v, 0.45) + Vector3(0.5, 0.4, 0)
		_staf(heup + Vector3(0.1, -1.0, kant * 1.8), knie, 1.75, 1.6, BROEK, g)
		_staf(knie, v + Vector3(-0.2, 1.2, 0), 1.0, 0.85, C["b"], "kuit%d" % kant)
		_staf(v + Vector3(-0.6, 0.75, 0), v + Vector3(2.7, 0.65, kant * 0.3), 0.95, 0.85, ROZE, "voet%d" % kant, 0.3)

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	var van := Vector3(0.2, 7.0, 3.2) * sp
	_staf(van, e, 1.45, 1.40, TRUI, g)                                                       # een mouw tot zijn elleboog
	for i in 2: _kleur(van.lerp(e, 0.45 + i * 0.42), Vector3.ONE * 0.1 + Vector3(0.48, 2.4, 2.4), STREEP, g, Vector3(0, 0, atan2((e - van).y, (e - van).x)))
	_staf(e, h, 1.15, 0.95, C["b"], "onderarm%d" % kant)
	_bol(h + r * 0.6, Vector3.ONE * 1.20, ROZE, "hand%d" % kant)
	_bol(h + r * 0.8 + Vector3(0.5, 0.7, -kant * 0.5), Vector3.ONE * 0.60, ROZE, "hand%d" % kant, 0.3)
	if kant < 0.0 and s.has("krant"): _krant(t, h + r * 0.8)
	_T = Transform3D.IDENTITY

## De krant van vandaag, naar jou toe: een grote kop, een foto en streepjes.
func _krant(t: Transform3D, h: Vector3) -> void:
	var hoog: bool = s["krant"] == "hoog"
	if s["krant"] == "strook": return _strook(t, h)
	var m := t * h + (Vector3(0.4, 3.0, 0.4) if hoog else Vector3(0, 0, 0))
	if not hoog: m = t * Vector3(7.8, 5.8, 0.6)
	var zij := 0.10 if str(s["naam"]) != "roeptB" else -0.22
	_T = Transform3D(Basis(Vector3.UP, kijker()) * Basis(Vector3.RIGHT, -0.50) * Basis(Vector3.BACK, zij if hoog else 0.0), m)
	_doos(Vector3(0, 0, 0), Vector3(3.9, 3.3, 0.42), KRANT, "krant", 0.15)
	_doos(Vector3(0.25, -0.25, -0.5), Vector3(3.9, 3.3, 0.35), KRANT_D, "krantachter", 0.15)
	_wijs("krant", Vector3(0, 0, 0.6))
	_T = Transform3D.IDENTITY

## Een strook papier en een stompje potlood: hij schrijft mee.
func _strook(t: Transform3D, h: Vector3) -> void:
	_T = Transform3D(Basis(Vector3.UP, kijker()) * Basis(Vector3.RIGHT, -0.80), t * Vector3(7.2, 4.6, 1.4))
	_doos(Vector3(0, 0, 0), Vector3(3.3, 1.35, 0.36), KRANT, "krant", 0.12)
	_wijs("krant", Vector3(0, 0, 0.5))
	_T = t
	_staf(h + Vector3(0.9, 1.5, 0.3), h + Vector3(-0.2, -0.9, 0.5), 0.46, 0.40, TAS_R, "potlood")
	_bol(h + Vector3(-0.3, -1.3, 0.5), Vector3.ONE * 0.34, BROEK, "potloodpunt")
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ zijn kop en zijn pet

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.2, 1.4, 0), Vector3(4.5, 4.1, 4.5), C["b"], "kop")
	var mo := int(p["mond"])
	_staf(Vector3(1.6, 0.2, 0), Vector3(6.4, -0.9, 0), 3.0, 1.25, C["b"], "kop", 1.4)                 # de spitse snuit
	for kant: float in [-1.0, 1.0]: _bol(Vector3(2.2, -0.8, kant * 2.2), Vector3(2.3, 1.9, 1.8), C["b"], "kop", 1.0)
	_kleur(Vector3(5.2, -2.0, 0), Vector3(3.8, 1.7, 3.2), C["l"], "kop")
	if mo in [1, 3, 4]:
		var laag: float = {1: 0.7, 3: 1.8, 4: 2.1 + float(s.get("bek", 0.0))}[mo]
		_bol(Vector3(4.6, -2.0 - laag * 0.5, 0), Vector3(1.9 + (0.5 if mo == 4 else 0.0), 0.6 + laag * 0.5, 1.5 + (0.6 if mo == 4 else 0.3 if mo == 3 else 0.0)), MOND, "keel")
		_bol(Vector3(4.0, -2.5 - laag, 0), Vector3(2.1, 0.9, 1.6 + (0.4 if mo == 4 else 0.0)), C["l"], "kaak", 0.3)
		if mo == 4: _bol(Vector3(5.4, -2.0 - laag * 0.8, 0), Vector3(1.2, 0.6, 1.2), TONG, "tong")
	_bol(Vector3(7.3, -0.5, 0), Vector3(0.95, 0.85, 1.05), ROZE_D, "neus")
	for kant: float in [-1.0, 1.0]:                                                           # oren: rond, half onder zijn pet
		var st := str(p["oor"])
		var m: Vector3 = {"perk": Vector3(-0.8, 4.0, 5.6), "hang": Vector3(-1.4, 1.6, 5.9), "vooruit": Vector3(0.2, 3.4, 5.6)}.get(st, Vector3(-0.9, 3.2, 5.7))
		m.z *= kant
		_bol(m, Vector3(1.0, 2.3, 2.2), C["b"], "oor%d" % kant)
		_kleur(m + Vector3(0.9, 0.0, 0), Vector3(1.2, 1.6, 1.5), ROZE, "oor%d" % kant)
	_wijs("kop", Vector3(0, 1.2, 0))
	_wijs("oog_ver", Vector3(3.8, 1.9, -2.5))
	_wijs("oog", Vector3(3.6, 1.9, 2.8))
	_wijs("tand", Vector3(6.1, -2.2, 0.0))
	_wijs("bek", Vector3(6.0, -2.0, 0.3))
	_wijs("blos", Vector3(3.2, -0.5, 3.8))
	_wijs("blos_ver", Vector3(4.2, -0.5, -3.2))
	_wijs("snor", Vector3(4.6, -1.0, 3.0))
	_wijs("snor_ver", Vector3(5.4, -1.0, -2.0))
	_de_pet(t * _stelsel(Vector3(-0.9, 5.3 + float(s.get("pet", 0.0)), 0.3), -0.16, 0.0, 0.12))
	_T = Transform3D.IDENTITY

## Een bolle geruite pet, van iemand die groter was.
func _de_pet(t: Transform3D) -> void:
	_T = t
	_bus(Vector3(0.2, -0.1, 0), 0.8, 4.3, 4.5, PET_D, "band", 0.4)
	_bol(Vector3(-0.7, 1.7, 0.2), Vector3(6.3, 2.5, 6.5), PET_, "pet")
	for i in 4:                                                                               # ruitjes, met een oranje draad erdoor
		_kleur(Vector3(-5.0 + i * 3.1, 3.0, 0), Vector3(0.34, 5.0, 12), PET_R if i != 2 else PET_L, "pet")
		_kleur(Vector3(0, 3.0, -4.6 + i * 3.1), Vector3(12, 5.0, 0.34), PET_R if i != 1 else PET_L, "pet")
	_bol(Vector3(-0.7, 4.3, 0.2), Vector3(0.9, 0.6, 0.9), PET_D, "knoop")
	_blad(Vector3(4.5, -0.1, 0), Vector3(1, -0.06, 0), Vector3(0, 0, 1), Vector3(2.2, 3.4, 0.55), PET_D, "klep")
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN_R := {                       ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["....", ".XX.", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [[".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["....", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX.", "....."], ["....", "....", "X..X", "XXXX", ".XX.", "...."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}
const VOORPAGINA := ["kkkkkkkk", "kkkkkk..", "........", "ll.PPPPP", "ll.PPPPP", "ll.PPPPP", "ll......", "ll.lllll"]

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": Color("#33262A"), "o": Color.WHITE, "w": Color("#FFFDF4"), "d": C["d"], "p": Color("#EFA9A0"), "t": Color("#FFFDF6"), "T": Color("#C9BFB4"), "m": Color("#6B544E"), "s": Color("#6A5D5A"), "k": Color("#5B5A66"), "l": Color("#B3AFB2"), "P": Color("#8FA9BE")}
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	var oog := int(p["oog"])
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN_R[oog][q[1]], K, o, spiegel)
	var mo := int(p["mond"]) if oog != 4 else 3
	if mo == 2: _rij(img, z, "bek", [".mmm.", "m...m"], K, o, spiegel, Vector2i(0, 1))
	elif mo == 0: _rij(img, z, "bek", ["m....", ".mmmm"], K, o, spiegel, Vector2i(-1, 1))
	_rij(img, z, "tand", ["tTt", "tTt"] if mo != 2 else ["tTt"], K, o, spiegel, Vector2i(0, 1))      # zijn twee voortanden
	for i in 3: _rij(img, z, "blad%d" % (i + 1), ["kkkk", "....", "ll.l", "ll.l"], K, o, spiegel)
	if s.has("krant") and s["krant"] == "strook": _rij(img, z, "krant", ["k.kk.k..", "........"], K, o, spiegel)
	elif s.has("krant") and not s.has("wit"): _rij(img, z, "krant", VOORPAGINA, K, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	if not ["geeft", "roept", "leeg", "schrij"].any(func(b: String) -> bool: return naam.begins_with(b)): return uit
	uit["krant"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt["krant"], 1 if achter else 0)
		uit["krant"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
