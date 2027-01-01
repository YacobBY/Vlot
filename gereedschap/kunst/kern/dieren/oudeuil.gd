# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@tram.gd"
## DE OUDE UIL van het letterpad (Tenzij, 3.2), een zij, en de vlaggenmaakster. Ze heet `oudeuil`, want `uil` is al van de paarse uil uit Leesspel. Een bosuil: een rond hoofd zonder oortjes, overal dons dat alle
## kanten op staat, witte wenkbrauwen, en ogen die nooit helemaal open zijn. Ze loopt in een gestreepte kamerjas met een koord, op rode sloffen. Achter haar oor steekt een naald met een rode draad, en ze heeft altijd een
## kop dampend blad in haar vleugel (hetzelfde kopje als op het tafeltje in het letterpad).
##   slaap (A en B)     een oog dicht; en dan het andere. Ook slaap_praatA en slaap_praatB
##   slurp (A en B)     een slok: A wat te heet, B heel tevreden
##   geeft              ze houdt je het kopje voor (het midden staat bij `anker` als `kopje`); met _knipper, _praatA en _praatB
##   naait (A en B)     de naald door een witte doek, met een rode steek; het kopje is dan weg. Met _knipper, _praatA en _praatB; het midden van de doek staat bij `anker` als `doek`
##   leeg               zonder kopje, als jij het hebt: voor het spel is dat een dier als elk ander, `oudeuil@leeg` (rust, knipper, kijk, praatA, praatB, blijA, blijB)
##   slaaptA en B       dan slaapt ze echt: staand, met haar kopje recht. Zo zit ze ook boven op een paal
## Hoe ze van voren en van achteren apart gebouwd wordt, en hoe een houding een regel in een tabel is, komt van schildpad@tram.gd.
const JAS := Color("#5F86BE")
const JAS_D := Color("#41639A")
const JAS_L := Color("#F3EBDD")
const KOORD := Color("#E2B765")
const KOORD_D := Color("#B58A42")
const SLOF := Color("#C25B52")
const SLOF_D := Color("#913E42")
const PLUS := Color("#FBF1E0")
const HOORN := Color("#E3A955")
const KOP := Color("#FFFDF6")
const KOP_B := Color("#3F8E92")
const THEE := Color("#B6793F")
const BLAD := Color("#7FB85E")
const DONS := Color("#FFFCF4")
const NAALD := Color("#D6DEE8")
const DRAAD := Color("#C8453F")
const DOEK := Color("#FFFEFA")

const ARMEN := {
	"netjes": [Vector3(1.0, 2.8, 7.4), Vector3(5.6, 2.2, 5.6)], "kop": [Vector3(1.0, 2.8, 7.4), Vector3(5.6, 2.2, 5.6)],
	"slurp": [Vector3(2.6, 5.8, 7.4), Vector3(8.0, 9.6, 2.8)], "blaas": [Vector3(2.4, 4.8, 7.4), Vector3(8.4, 6.4, 3.4)],
	"riem": [Vector3(0.6, 3.0, 7.4), Vector3(4.2, 1.6, 5.2)], "leeg": [Vector3(0.8, 3.0, 7.4), Vector3(4.8, 1.8, 4.4)],
	"geeft": [Vector3(3.0, 4.6, 7.2), Vector3(9.4, 5.4, 4.0)], "doekD": [Vector3(2.0, 4.0, 7.4), Vector3(6.4, 4.4, 4.2)], "naaldA": [Vector3(3.2, 5.0, 6.8), Vector3(8.4, 6.0, 1.4)], "naaldB": [Vector3(3.0, 7.0, 8.0), Vector3(7.0, 11.0, 6.4)],
	"praat": [Vector3(2.0, 4.8, 7.8), Vector3(5.8, 7.2, 8.8)], "praat_laag": [Vector3(2.0, 4.2, 7.8), Vector3(6.2, 4.6, 8.0)],
	"wijst": [Vector3(4.0, 6.8, 7.2), Vector3(9.4, 8.2, 9.0)],
	"zwaaitA": [Vector3(0.6, 9.0, 9.0), Vector3(1.0, 14.0, 11.0)], "zwaaitB": [Vector3(0.8, 8.2, 9.4), Vector3(2.0, 11.6, 13.6)],
	"juichtA": [Vector3(0.4, 10.0, 8.6), Vector3(0.6, 15.6, 10.6)], "juichtB": [Vector3(0.6, 9.0, 9.2), Vector3(1.2, 13.6, 12.4)],
	"schrikt": [Vector3(2.6, 6.2, 7.8), Vector3(4.6, 10.0, 8.0)], "slap": [Vector3(0.4, 3.2, 7.0), Vector3(1.8, -0.4, 6.4)],
	"stapt": [Vector3(0.6, 3.4, 7.4), Vector3(3.4, 0.6, 7.0)], "stapt_ver": [Vector3(-1.0, 3.4, 7.4), Vector3(-0.8, 0.0, 7.2)],
}
const R := ["kop", "riem"]
const HOUD := {
	"rust": {"arm": R}, "knipper": {"arm": R}, "kijk": {"arm": R, "draai": -0.34, "scheef": 0.16, "kop": [0.2, 0.2, -0.3]},
	"praatA": {"arm": ["kop", "praat"], "kop": [0.2, 0.3, 0.0], "knik": -0.08}, "praatB": {"arm": ["kop", "praat_laag"], "knik": 0.05},
	"wijs": {"arm": ["kop", "wijst"], "helt": 0.03, "kop": [0.3, 0.1, 0.0]},
	"wuifA": {"arm": ["kop", "zwaaitA"], "scheef": 0.07}, "wuifB": {"arm": ["kop", "zwaaitB"], "scheef": -0.04},
	"blijA": {"arm": R, "scheef": 0.14, "zij": 0.05, "kop": [0.1, 0.3, 0.0]}, "blijB": {"arm": R, "scheef": -0.12, "zij": -0.05, "op": 0.8, "kop": [0.1, 0.5, 0.0]},
	"juichA": {"arm": ["kop", "juichtA"], "op": 2.4, "knik": -0.14, "kop": [0.0, 0.5, 0.0], "mors": 1}, "juichB": {"arm": ["kop", "juichtB"], "knik": -0.08, "kop": [0.0, 0.3, 0.0]},
	"schrikA": {"arm": ["kop", "schrikt"], "op": 2.2, "helt": -0.10, "kop": [-0.5, 1.0, 0.0], "pluis": 1.0, "mors": 1}, "schrikB": {"arm": ["kop", "schrikt"], "helt": -0.07, "kop": [-0.5, 0.5, 0.0], "pluis": 0.7},
	"sip": {"arm": ["kop", "slap"], "helt": 0.10, "kop": [0.8, -1.3, 0.0], "knik": 0.24},
	"zit": {"stand": "zit", "arm": R}, "zit_knipper": {"als": "zit"}, "zit_praatA": {"als": "zit", "arm": ["kop", "praat"], "kop": [0.2, 0.3, 0.0], "knik": -0.08}, "zit_praatB": {"als": "zit", "arm": ["kop", "praat_laag"], "knik": 0.05},
	"hap1": {"arm": ["blaas", "riem"], "knik": 0.16, "kop": [0.5, -0.2, 0.0]}, "hap2": {"arm": ["slurp", "riem"], "knik": 0.06, "kop": [0.4, 0.1, 0.0], "kantel": 0.5},
	"slurpA": {"arm": ["blaas", "riem"], "knik": 0.16, "kop": [0.5, -0.2, 0.0]}, "slurpB": {"arm": ["slurp", "riem"], "knik": -0.10, "kop": [0.1, 0.3, 0.0], "kantel": 0.7, "scheef": 0.06},
	"geeft": {"arm": ["geeft", "riem"], "helt": 0.07, "kop": [0.4, 0.1, 0.0]}, "geeft_knipper": {"als": "geeft"}, "geeft_praatA": {"als": "geeft", "knik": -0.08, "kop": [0.5, 0.4, 0.0]}, "geeft_praatB": {"als": "geeft", "knik": 0.05},
	"naaitA": {"arm": ["doekD", "naaldA"], "doek": 1, "knik": 0.20, "kop": [0.6, -0.4, 0.0]}, "naaitB": {"arm": ["doekD", "naaldB"], "doek": 2, "knik": 0.14, "kop": [0.5, -0.1, 0.0], "scheef": 0.05}, "naait_knipper": {"als": "naaitA"}, "naait_praatA": {"als": "naaitA", "knik": 0.02, "kop": [0.4, 0.4, 0.0]}, "naait_praatB": {"als": "naaitA"},
	"leeg": {"arm": ["leeg", "riem"], "zonder": 1}, "leeg_knipper": {"als": "leeg"}, "leeg_kijk": {"als": "leeg", "draai": -0.34, "scheef": 0.16, "kop": [0.2, 0.2, -0.3]}, "leeg_praatA": {"als": "leeg", "arm": ["leeg", "praat"], "kop": [0.2, 0.3, 0.0], "knik": -0.08}, "leeg_praatB": {"als": "leeg", "arm": ["leeg", "praat_laag"], "knik": 0.05},
	"leeg_blijA": {"als": "leeg", "scheef": 0.14, "zij": 0.05, "kop": [0.1, 0.3, 0.0]}, "leeg_blijB": {"als": "leeg", "scheef": -0.12, "zij": -0.05, "op": 0.8, "kop": [0.1, 0.5, 0.0]},
	"slaaptA": {"arm": R, "helt": 0.04, "kop": [0.6, -2.0, 0.0], "knik": 0.28, "scheef": 0.10}, "slaaptB": {"arm": R, "helt": 0.03, "kop": [0.6, -1.5, 0.0], "knik": 0.24, "scheef": 0.10, "pluis": 0.35},
	"slaapA": {"arm": R, "scheef": 0.20, "kop": [0.2, -0.5, 0.3], "knik": 0.08, "zij": 0.03, "dicht": [3, 7]}, "slaapB": {"arm": R, "scheef": -0.16, "kop": [0.2, -0.3, -0.3], "knik": 0.06, "zij": -0.03, "dicht": [7, 3]},
	"slaap_praatA": {"als": "slaapA"}, "slaap_praatB": {"als": "slaapA"},
	"loopA": {"arm": ["kop", "stapt"], "voetd": [1.8, 0.4], "voetv": [-1.6, 0.0], "zij": 0.08}, "loopM": {"arm": R, "voetd": [0.2, 0.8], "op": 0.4}, "loopB": {"arm": ["kop", "stapt_ver"], "voetd": [-1.6, 0.0], "voetv": [1.8, 0.4], "zij": -0.08},
}

func _init() -> void:
	BOUW = {"groot": 1.0, "hoog": 6.5, "zit": 4.8, "nek": 3.4, "draai": 0.48}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B59A80"), "d": Color("#87705C"), "e": HOORN, "l": Color("#F7ECDA"), "i": Color("#F2A945")},
		"loop": [0.65, 0.30, 0.9], "staat": "twee", "plek": "letterpad",
		"alleen_voor": ["slaapA", "slaapB", "slaap_praatA", "slaap_praatB", "slurpA", "slurpB", "geeft", "geeft_knipper", "geeft_praatA", "geeft_praatB", "naaitA", "naaitB", "naait_knipper", "naait_praatA", "naait_praatB", "leeg_knipper", "leeg_kijk", "leeg_blijA", "leeg_blijB", "zit_knipper", "zit_praatA", "zit_praatB"],
		"eigen": {"geeft": {}, "geeft_knipper": {"oog": 3}, "geeft_praatA": {"mond": 3}, "geeft_praatB": {}, "naaitA": {"oog": -1}, "naaitB": {"oog": -1}, "naait_knipper": {"oog": 3}, "naait_praatA": {"mond": 3}, "naait_praatB": {"oog": -1},
			"leeg": {}, "leeg_knipper": {"oog": 3}, "leeg_kijk": {}, "leeg_praatA": {"mond": 3}, "leeg_praatB": {}, "leeg_blijA": {"oog": 1, "mond": 1}, "leeg_blijB": {"oog": 1, "mond": 1},
			"slaapA": {}, "slaapB": {}, "slaap_praatA": {"mond": 3}, "slaap_praatB": {}, "slurpA": {"oog": -1}, "slurpB": {"oog": 1},
			"zit_knipper": {"oog": 3}, "zit_praatA": {"mond": 3}, "zit_praatB": {}},
		"ook": {"slaap": "slaapA", "slaap_knipper": "slaaptA", "slurp": "slurpA", "naait": "naaitA", "oudeuil@leeg/rust": "leeg", "oudeuil@leeg/knipper": "leeg_knipper", "oudeuil@leeg/kijk": "leeg_kijk", "oudeuil@leeg/praatA": "leeg_praatA", "oudeuil@leeg/praatB": "leeg_praatB",
			"oudeuil@leeg/blijA": "leeg_blijA", "oudeuil@leeg/blijB": "leeg_blijB", "oudeuil@leeg/praat": "leeg_praatA", "oudeuil@leeg/blij": "leeg_blijA"},
	}

func doe() -> Dictionary: return HOUD
func armen() -> Dictionary: return ARMEN

# ------------------------------------------------------------------------------ het lijf en de kamerjas

## Geen schild: een kort staartje, onder zijn jas uit.
func _schild(t: Transform3D) -> void:
	_T = t
	for i in [-1, 0, 1]: _blad(Vector3(-6.6, -1.8, i * 1.5), Vector3(-1, -0.5, i * 0.2), Vector3(0, 0, 1), Vector3(2.6, 1.2, 0.8), C["d"] if i == 0 else C["b"], "staart%d" % i)
	_T = Transform3D.IDENTITY

func _kleed(t: Transform3D, zit: bool) -> void:
	_T = t
	# de jas: wijd van onderen, met strepen van boven naar beneden
	_bus(Vector3(0, 0.6, 0), 3.4 if not zit else 2.6, 6.4 if not zit else 7.0, 5.8, JAS, "jas", 1.4)
	_bol(Vector3(0, 5.2, 0), Vector3(6.0, 6.0, 6.3), JAS, "jas", 2.0)
	for i in 14:
		var a := TAU * (i + 0.5) / 14.0
		_kleur(Vector3(cos(a) * 6.2, 2.0, sin(a) * 6.4), Vector3(3.4, 9.0, 0.52), JAS_L, "jas", Vector3(0, -a, 0))
	_kleur(Vector3(0, -2.6, 0), Vector3(12, 0.55, 12), JAS_D, "jas")
	# zijn borst vol dons, in de hals van de jas
	_bol(Vector3(3.2, 7.8, 0), Vector3(3.5, 4.2, 3.8), C["l"], "borst")
	for q: Array in [[6.0, 7.6, 1.1], [6.2, 5.8, -0.5], [5.8, 8.8, -1.4], [6.1, 4.8, 0.9], [5.6, 9.6, 1.0]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(1.2, 0.55, 0.7), C["b"], "borst")
	# de kraag: twee banen die naar het koord toe lopen
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(-2.0, 10.8, kant * 4.0), Vector3(3.4, 9.4, kant * 4.2), 1.4, 1.4, JAS_D, "kraag%d" % kant, 0.3)
		_staf(Vector3(3.4, 9.4, kant * 4.2), Vector3(6.0, 3.4, kant * 1.2), 1.4, 1.05, JAS_D, "kraag%d" % kant, 0.3)
	# het koord, met een knoop en twee kwastjes
	_bus(Vector3(0.1, 2.0, 0), 0.6, 6.5, 6.4, KOORD, "koord", 0.5)
	_bol(Vector3(6.4, 1.9, -0.2), Vector3(0.9, 1.0, 1.2), KOORD, "knoopje")
	for kant: float in [-1.0, 1.0]:
		var e := Vector3(6.9, -1.0 + kant * 0.5, -0.2 + kant * 0.9)
		_staf(Vector3(6.6, 1.4, -0.2 + kant * 0.4), e, 0.34, 0.34, KOORD, "eind%d" % kant)
		_bol(e + Vector3(0, -0.5, 0), Vector3(0.5, 0.85, 0.5), KOORD_D, "eind%d" % kant)
	_T = Transform3D.IDENTITY

## Geen nek: een kraag van dons.
func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(-0.2, 9.0, 0), kop + Vector3(-0.4, -1.0, 0), 4.4, 4.8, C["b"], "nek", 1.0)
	if achter:
		for i in 7:
			var a := lerpf(0.9, TAU - 0.9, i / 6.0)
			var m := t * Vector3(cos(a) * 4.6, 10.4, sin(a) * 4.9)
			_staf(m, m + Vector3(cos(a) * 1.5, -1.9, sin(a) * 1.5), 1.35, 0.4, C["b"] if i % 2 else C["d"], "nek", 0.4)

## Rode sloffen met een witte pluizige rand.
func _benen(heup: Vector3, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "slof%d" % kant
		if zit:
			var w := Vector3(7.8, 1.9, kant * 3.2)
			_staf(heup + Vector3(1.0, -1.4, kant * 2.6), w, 2.2, 1.8, C["b"], "been%d" % kant)
			_bol(w + Vector3(0.9, 0.6, 0), Vector3(1.5, 2.7, 2.1), SLOF, g, 0.5)
			_bol(w + Vector3(0.2, -0.4, 0), Vector3(1.5, 1.6, 2.2), PLUS, "rand%d" % kant)
			continue
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var v := Vector3(0.6 + float(q[0]), float(q[1]) + float(s["op"]) * 0.8, kant * 2.8)
		_staf(heup + Vector3(0.2, -1.6, kant * 2.3), v + Vector3(0, 1.6, 0), 1.9, 1.7, C["b"], "been%d" % kant)
		_bol(v + Vector3(1.3, 1.25, 0), Vector3(3.0, 1.5, 2.2), SLOF, g, 0.5)
		_kleur(v + Vector3(1.3, 0.0, 0), Vector3(4.2, 0.55, 3.2), SLOF_D, g)
		_bol(v + Vector3(-0.2, 2.1, 0), Vector3(2.1, 0.95, 2.1), PLUS, "rand%d" % kant)

# ------------------------------------------------------------------------------ zijn vleugels, in wijde mouwen, en het kopje

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(0.0, 7.4, 4.7) * sp, e, 2.3, 2.2, JAS, g)
	_staf(e, h - r * 1.0, 2.2, 2.5, JAS, g, 0.8)
	for q: float in [0.25, 0.8]: _kleur(e.lerp(h, q * 0.8), Vector3(0.55, 3.2, 3.2), JAS_L, g, Vector3(0, -atan2(r.z, r.x), 0))
	_kleur(h - r * 0.5, Vector3.ONE * 1.5, JAS_D, g)
	# drie veren als vingers
	var d := r.cross(Vector3(0.5, 0.2, 0.8)).normalized()
	if absf(d.y) < 0.3: d = Vector3(0, 1, 0)
	for i in [-1, 1, 0]: _staf(h - r * 0.4 + d * i * 0.8, h + r * (2.0 - absf(i) * 0.4) + d * i * 1.35, 1.15, 0.62, C["b"] if i == 0 else C["d"], "hand%d" % kant, 0.4)
	if kant > 0.0 and not s.has("doek") and not s.has("zonder"): _kopje(t, h + r * 0.9)
	if kant < 0.0 and s.has("doek"): _naait(t, h + r * 1.6)
	_T = Transform3D.IDENTITY

## Een witte doek (daar wordt een vlag van) in haar ene vleugel, de naald in haar andere.
func _naait(t: Transform3D, h: Vector3) -> void:
	var m := t * Vector3(8.2, 3.4, 2.2)
	_T = Transform3D(Basis(Vector3.UP, PI / 4.0 if not achter else -PI / 4.0) * Basis(Vector3.RIGHT, -0.42), m)
	_doos(Vector3(0, 0.6, 0), Vector3(3.6, 2.4, 0.40), DOEK, "doek", 0.3)
	_doos(Vector3(-0.5, -1.9, -0.1), Vector3(2.9, 1.4, 0.36), DOEK, "doek", 0.5, Vector3(0, 0, 0.16))
	_wijs("doek", Vector3(0, 0.8, 0.6))
	_T = Transform3D.IDENTITY
	var n := t * h
	var punt := m + (Vector3(1.0, 0.8, 0.0) if int(s["doek"]) == 1 else Vector3(0.6, 1.0, 0.4))
	_staf(n, n + (punt - n).normalized() * (3.4 if int(s["doek"]) == 1 else 2.6), 0.34, 0.22, NAALD, "naald")
	var laag := n.lerp(punt, 0.5) + Vector3(0.8, -1.6, 0.8)
	if int(s["doek"]) == 2:
		_staf(n, laag, 0.24, 0.24, DRAAD, "draad")
		_staf(laag, punt, 0.24, 0.24, DRAAD, "draad")

## Een wit kopje op een schoteltje, met een blauwgroene rand en een blaadje erin. Het blijft recht, wat hij ook doet.
func _kopje(t: Transform3D, h: Vector3) -> void:
	var m := t * h + Vector3(0.6, 1.0, 0.3)
	_T = Transform3D(Basis(Vector3.BACK, float(s.get("kantel", 0.0))), m)
	_bus(Vector3(0, -0.1, 0), 0.32, 2.3, 2.8, KOP, "schotel", 0.25)
	_bus(Vector3(0, 1.7, 0), 1.35, 1.45, 2.15, KOP, "kopje", 0.35)
	_kleur(Vector3(0, 1.9, 0), Vector3(5, 0.42, 5), KOP_B, "kopje")
	_kleur(Vector3(0, 3.3, 0), Vector3(1.75, 0.6, 1.75), THEE, "kopje")
	for q: Array in [[Vector3(0.6, 2.2, 1.8), Vector3(0.9, 2.2, 3.1)], [Vector3(0.9, 2.2, 3.1), Vector3(0.7, 1.0, 2.9)], [Vector3(0.7, 1.0, 2.9), Vector3(0.4, 0.9, 1.5)]]: _staf(q[0], q[1], 0.36, 0.36, KOP, "oortje", 0.1)
	_blad(Vector3(-0.5, 4.0, -1.2), Vector3(-0.3, 1, -0.5), Vector3(0.6, 0, 0.6), Vector3(1.5, 0.85, 0.35), BLAD, "blaadje")
	_wijs("damp", Vector3(0.3, 5.2, 0.5))
	_wijs("kopje", Vector3(0, 2.0, 0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ zijn hoofd

func _kop(t: Transform3D) -> void:
	_T = t
	var pl: float = s.get("pluis", 0.0)
	_bol(Vector3(0, 1.6, 0), Vector3(6.1, 5.9 + pl * 0.4, 6.6 + pl * 0.3), C["b"], "kop")
	_bol(Vector3(0.6, -0.6, 0), Vector3(5.6, 4.6, 6.4), C["b"], "kop", 2.0)
	# dons: plukjes rondom, niet een gelijk
	for i in 15:
		var a := lerpf(-2.3, 2.3, i / 14.0)
		var l: float = [1.7, 2.4, 1.3, 2.0][i % 4] + pl * 1.5
		var n := Vector3(-0.10, cos(a), sin(a) * 1.08)
		var m := Vector3(-0.3, 1.0, 0) + Vector3(n.x * 4, n.y * (5.3 + pl * 0.4), n.z * 5.7)
		_staf(m, m + (n + Vector3(-0.15, 0.10, 0.18 * (1 if i % 2 else -1))).normalized() * l, 1.25, 0.30, C["b"] if i % 3 else C["d"], "kop", 0.3)
	for q: Array in [[1.6, 6.6, 0.0], [0.4, 7.2, 1.7], [0.2, 7.2, -1.9], [-1.8, 7.0, 0.3], [-2.6, 6.0, 2.6], [-2.8, 6.0, -2.4], [-4.6, 4.2, 0.8], [-4.8, 1.8, 2.4], [-5.2, 1.6, -1.6], [-4.4, -0.8, 1.0]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.9, 1.0, 0.62), C["d"], "kop")
	if not s.has("doek"):                                                                        # haar naald, in het dons achter haar oor, met een eindje rode draad
		var l: Array = [Vector3(2.0, 5.9, 4.6), Vector3(-2.6, 9.2, 5.8), Vector3(-5.6, 7.4, 7.0)]      # in pixels getekend (_slinger): in vormen valt zoiets duns soms weg
		for i in 3:
			_wijs("naald%d" % i, l[i])
			_ruim.append(_T * (l[i] + Vector3(-1.0, 1.0, 1.0)))
	# haar gezicht: twee lichte schijven met een donkere rand
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(5.4, 1.1, kant * 2.9), Vector3(4.4, 5.0, 4.2), C["d"], "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(5.6, 1.1, kant * 2.9), Vector3(4.4, 4.3, 3.6), C["l"], "kop")
	_kleur(Vector3(5.6, 4.9, 0), Vector3(2.6, 2.3, 0.9), C["b"], "kop")
	# een klein krom snaveltje
	var o: float = {1: 0.5, 3: 1.5}.get(int(p["mond"]), 0.0) if int(p["oog"]) != 4 else 1.2
	if o > 0.3: _bol(Vector3(5.6, -1.7 - o * 0.5, 0), Vector3(1.2, 0.5 + o * 0.5, 1.0), MOND, "keel")
	if o > 0.3: _staf(Vector3(5.2, -2.0 - o * 0.9, 0), Vector3(6.3, -2.4 - o * 1.0, 0), 0.85, 0.45, HOORN.darkened(0.15), "onder")
	_staf(Vector3(5.4, 0.4, 0), Vector3(6.7, -0.7, 0), 1.0, 0.95, HOORN, "snavel", 0.3)
	_staf(Vector3(6.7, -0.7, 0), Vector3(6.8, -2.3 + o * 0.2, 0), 0.95, 0.34, HOORN, "snavel", 0.3)
	# witte wenkbrauwen, zo lang dat ze omhoog en opzij krullen
	var oog := int(p["oog"])
	var hoog: float = {4: 1.3, 1: 0.6, 2: 0.3}.get(oog, 0.0)
	var droef: float = {2: 1.0}.get(oog, 0.0)
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(5.9, 5.0 + hoog + droef * 0.6, kant * 1.1), Vector3(5.0, 5.9 + hoog, kant * 3.3), 0.66, 0.90, DONS, "brauw%d" % kant, 0.3)
		_staf(Vector3(5.0, 5.9 + hoog, kant * 3.3), Vector3(3.5, 5.0 + hoog - droef * 0.8, kant * 5.8), 0.90, 0.62, DONS, "brauw%d" % kant, 0.3)
		_staf(Vector3(3.5, 5.0 + hoog - droef * 0.8, kant * 5.8), Vector3(2.6, 3.6 + hoog - droef, kant * 7.2), 0.62, 0.30, DONS, "brauw%d" % kant, 0.3)
	_wijs("kop", Vector3(0, 1.4, 0))
	_wijs("oog_ver", Vector3(5.3, 1.4, -3.0))
	_wijs("oog", Vector3(4.7, 1.4, 3.3))
	_wijs("bek", Vector3(6.6, -1.6, 0))
	_wijs("blos", Vector3(4.0, -1.7, 4.9))
	_wijs("blos_ver", Vector3(5.0, -1.7, -4.2))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN_U := {                       ## [dichtbij, ver]: i = de ring, L = het ooglid (altijd een beetje dicht), 7 = nog net open
	0: [["..LLL..", ".LLLLL.", "iXXXooi", "iXXXooi", "iXXXXXi", ".iXXXi.", "..iii.."], ["..LL..", ".LLLL.", "iXXooi", "iXXooi", "iXXXXi", ".iXXi.", "..ii.."]],
	-1: [["..LLL..", ".LLLLL.", "LLLLLLL", "iXXXXXi", "iXXXooi", ".iXXXi.", "..iii.."], ["..LL..", ".LLLL.", "LLLLLL", "iXXXXi", "iXXooi", ".iXXi.", "..ii.."]],
	1: [[".......", "..XXX..", ".XX.XX.", "XX...XX", ".......", ".......", "......."], ["......", "..XX..", ".XXXX.", "XX..XX", "......", "......", "......"]],
	2: [["..LLL..", ".LLLLL.", "LLLLLXi", "iXXXooi", "iXXXXXi", ".iXXXi.", "..iii.."], ["..LL..", ".LLLL.", "iXLLLL", "iXXooi", "iXXXXi", ".iXXi.", "..ii.."]],
	3: [["..LLL..", ".LLLLL.", "LLLLLLL", "XLLLLLX", ".XXXXX.", "..X.X..", "......."], ["..LL..", ".LLLL.", "LLLLLL", "XLLLLX", ".XXXX.", "..X.X.", "......"]],
	4: [["..iii..", ".iiiii.", "iiiXiii", "iiXXXii", "iiiXiii", ".iiiii.", "..iii.."], ["..ii..", ".iiii.", "iiXXii", "iiXXii", "iiiiii", ".iiii.", "..ii.."]],
	7: [["..LLL..", ".LLLLL.", "LLLLLLL", "iXXXooi", "iXXXXXi", ".iXXXi.", "..iii.."], ["..LL..", ".LLLL.", "LLLLLL", "iXXooi", "iXXXXi", ".iXXi.", "..ii.."]],
}
const DAMP := [["..d..", ".d...", ".d..d", "..d..", "...d."], [".d...", "..d..", "..d..", ".d..d", ".d..."]]

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": Color("#3A2A26"), "o": Color.WHITE, "i": C["i"], "L": (C["b"] as Color).lerp(C["l"], 0.25), "p": Color("#EDB49C"), "d": Color("#FFFFFF"), "t": THEE}
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	var wie: Array = s["dicht"] if s.has("dicht") else [int(p["oog"]), int(p["oog"])]
	_rij(img, z, "oog_ver", OGEN_U[wie[1]][1], K, o, spiegel)
	_rij(img, z, "oog", OGEN_U[wie[0]][0], K, o, spiegel)
	var naam := str(s["naam"])
	if not s.has("doek"): _slinger(img, z, o, spiegel)
	if s.has("doek"): return _rij(img, z, "doek", ["........", "rr.rr...", "........"], {"r": DRAAD}, o, spiegel)
	if s.has("zonder"): return
	if s.has("mors"): _erop(img, z, "damp", ["t..t.", "..t..", "....t"], K, o, spiegel, Vector2i(2, -1), true)
	elif float(s.get("kantel", 0.0)) < 0.4: _erop(img, z, "damp", DAMP[1 if naam.ends_with("B") or naam == "knipper" else 0], K, o, spiegel, Vector2i(1, -2), true)

## De naald met een eindje rode draad: lijntjes van een pixel.
func _slinger(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var q: Array = []
	for i in 2: q.append(_pix("naald%d" % i, z, o, spiegel))
	var wieg := 1 if str(s["naam"]).ends_with("B") else 0                                       # de draad slingert, en wiegt een beetje mee
	for w: Array in [[-1, 0], [-2, 1], [-3, 2], [-3, 3], [-2 - wieg, 4], [-2 - wieg, 5], [-3 - wieg, 6], [-4 + wieg, 7], [-4 + wieg, 8]]:
		var v: Vector2i = (q[1] as Vector2i) + Vector2i(int(w[0]) * (-1 if spiegel else 1), w[1])
		if v.x >= 0 and v.y >= 0 and v.x < img.get_width() and v.y < img.get_height(): img.set_pixelv(v, DRAAD)
	_lijntje(img, (q[0] as Vector2i) + Vector2i(0, 1), (q[1] as Vector2i) + Vector2i(0, 1), Color("#8592A6"))
	_lijntje(img, q[0], q[1], Color("#F1F5FA"))

static func _lijntje(img: Image, a: Vector2i, b: Vector2i, k: Color) -> void:
	var n := maxi(1, maxi(absi(b.x - a.x), absi(b.y - a.y)))
	for i in n + 1:
		var q := Vector2i(roundi(lerpf(a.x, b.x, float(i) / n)), roundi(lerpf(a.y, b.y, float(i) / n)))
		if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height(): img.set_pixelv(q, k)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	var n: String = "kopje" if naam.begins_with("geeft") else ("doek" if naam.begins_with("naait") else "")
	if n == "": return uit
	uit[n] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt[n], 1 if achter else 0)
		uit[n].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
