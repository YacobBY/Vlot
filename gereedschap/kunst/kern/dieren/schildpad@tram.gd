# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## SCHILDPAD, bestuurster van de tram van Praatum (Klopt). Die rijdt al jaren niet. Zij is er elke dag, met haar pet op: oud, deftig, en kaarsrecht. Een lange rimpelnek uit een wit kraagje, zware oogleden met wimpers,
## een zilveren knotje onder haar pet, een wijnrood uniform met twee rijen gouden knopen, witte handschoenen, en een schild dat ze elke ochtend poetst.
##   bel (A en B)       ze trekt aan het touwtje van de bel. Er is geen touwtje
##   stuurt (A en B)    ze zit, en draait aan een kruk die er ook niet is. Met _knipper, _praatA en _praatB
##   pet (A en B)       ze zet haar pet recht: dan is het weer gewoon een dienstregeling
##   leest (A en B)     een blad papier in allebei haar handschoenen; B kijkt eroverheen. Met _knipper, _praatA en _praatB. Het midden van het blad staat bij `anker` als `blad`
##   omlaag             ze kijkt lang naar de keien (er liggen geen rails). Met _knipper, _praatA en _praatB
##   poetst (A en B)    een lamp, met haar mouw;  raapt (A en B)  A: diep naar de emmer bij de deur, B: overeind, met de sleutel
##   zit_bel (A en B)   zittend aan het koord van de bel;  zit_pet (A en B)  zittend haar pet recht
##   stil               zittend, als de lampen aangaan: een handschoen op haar borst, en haar ogen glimmen. Ook stil_knipper, stil_praatA en stil_praatB
##   zit                met haar handen in haar schoot; ook zit_knipper, zit_praatA en zit_praatB
## Zonder pet (ze hangt hem aan het haakje en loopt naar huis) is ze schildpad@zonderpet.gd.
## DIT IS OOK DE GRONDVORM van schildpad@rood.gd en schildpad@blauw.gd: een schildpad die rechtop staat. Die veranderen `BOUW`, `doe()` en tekenen hun eigen kleren (_kleed) en kop (_kop). Verander je hier iets aan de
## houdingen, bak die twee dan ook opnieuw. Hoe een dier van voren en van achteren apart gebouwd wordt komt van de wezel (wezel.gd).
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is anderhalve kunstpixel.
const ROOD := Color("#93404F")
const ROOD_D := Color("#6E2C3E")
const ROOD_L := Color("#B4606A")
const GOUD := Color("#F2C862")
const GOUD_D := Color("#B88738")
const WIT := Color("#FFFBF2")
const ZILVER := Color("#E9E6EF")
const ZILVER_D := Color("#BDB8CB")
const SCHILD := Color("#7C5140")
const PLAAT := Color("#A8744F")
const PLAAT_L := Color("#D29E70")
const RAND := Color("#C99B6A")
const KLEP := Color("#4E2434")

## [elleboog, hand] vanaf haar heup, voor de arm aan jouw kant; aan de andere kant gespiegeld.
const ARM := {
	"netjes": [Vector3(1.4, 4.9, 6.2), Vector3(5.6, 3.2, 1.3)],
	"praat": [Vector3(2.0, 5.4, 6.4), Vector3(6.4, 7.6, 6.0)], "praat_laag": [Vector3(2.0, 5.0, 6.4), Vector3(6.6, 5.4, 5.2)],
	"wijst": [Vector3(4.2, 7.8, 5.6), Vector3(10.2, 9.2, 7.2)],
	"zwaaitA": [Vector3(1.0, 9.8, 8.0), Vector3(1.6, 15.4, 10.0)], "zwaaitB": [Vector3(1.2, 9.2, 8.2), Vector3(2.6, 13.6, 12.6)],
	"juichtA": [Vector3(0.6, 11.4, 7.6), Vector3(1.0, 17.8, 9.4)], "juichtB": [Vector3(0.8, 10.2, 8.2), Vector3(1.6, 15.6, 11.6)],
	"schrikt": [Vector3(3.0, 6.6, 6.4), Vector3(5.8, 11.0, 5.2)], "slap": [Vector3(0.4, 4.4, 5.8), Vector3(1.8, -0.8, 5.2)],
	"zit": [Vector3(1.6, 4.4, 6.0), Vector3(5.8, 1.8, 1.5)], "hap": [Vector3(2.8, 5.2, 6.0), Vector3(7.0, 9.8, 2.0)],
	"stapt": [Vector3(0.6, 4.6, 6.0), Vector3(3.4, 0.6, 5.6)], "stapt_ver": [Vector3(-1.0, 4.6, 6.0), Vector3(-0.8, 0.0, 5.8)],
	"belA": [Vector3(0.0, 15.4, 7.6), Vector3(0.6, 23.4, 8.6)], "belB": [Vector3(1.4, 8.0, 9.2), Vector3(1.0, 14.0, 9.4)],
	"petA": [Vector3(2.0, 13.0, 8.6), Vector3(4.0, 21.2, 5.4)], "petB": [Vector3(2.2, 12.6, 8.8), Vector3(4.6, 20.8, 6.0)], "leestD": [Vector3(2.0, 4.8, 6.4), Vector3(6.2, 5.6, 3.6)], "leestV": [Vector3(3.4, 5.0, 5.4), Vector3(8.8, 5.8, 2.6)],
	"poetsA": [Vector3(3.2, 8.4, 6.4), Vector3(7.8, 13.0, 5.6)], "poetsB": [Vector3(3.6, 7.0, 7.0), Vector3(8.6, 9.8, 8.4)], "raapt": [Vector3(2.6, 3.2, 5.6), Vector3(3.8, -3.4, 4.0)], "sleutel": [Vector3(2.4, 5.6, 6.6), Vector3(6.0, 10.4, 7.0)],
	"zitbelA": [Vector3(0.4, 14.6, 7.6), Vector3(1.6, 22.0, 8.4)], "zitbelB": [Vector3(1.6, 7.8, 9.0), Vector3(2.4, 13.6, 9.2)], "borst": [Vector3(1.8, 5.2, 6.4), Vector3(5.6, 8.0, 0.8)],
	"krukA": [Vector3(3.2, 5.2, 6.0), Vector3(8.2, 6.0, 3.4)], "krukB": [Vector3(3.0, 4.4, 6.4), Vector3(7.6, 3.4, 6.2)],
}
## stand: op of zit; op: van de vloer; helt: het lijf voorover; zij: opzij; kop: [vooruit, omhoog, opzij] erbij; knik (+ = omlaag), draai (+ = naar je toe), scheef; arm: een naam, of [dichtbij, ver]; voetd en voetv: [vooruit, omhoog];
## in: hoe ver haar kop in haar schild zit; lid: hoe zwaar haar oogleden zijn.
const STIL := {"stand": "op", "op": 0.0, "helt": 0.0, "zij": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "arm": "netjes", "voetd": [0.0, 0.0], "voetv": [0.0, 0.0], "in": 0.0}
const DOE := {
	"kijk": {"draai": -0.26, "kop": [0.2, 0.6, -0.4], "scheef": 0.06},
	"praatA": {"arm": ["netjes", "praat"], "kop": [0.1, 0.4, 0.0], "knik": -0.06}, "praatB": {"arm": ["netjes", "praat_laag"], "knik": 0.03},
	"wijs": {"arm": ["netjes", "wijst"], "helt": 0.04, "kop": [0.3, 0.2, 0.0]},
	"wuifA": {"arm": ["netjes", "zwaaitA"], "scheef": 0.05}, "wuifB": {"arm": ["netjes", "zwaaitB"], "scheef": -0.03},
	"blijA": {"kop": [0.0, 0.7, 0.0], "scheef": 0.09, "zij": 0.03}, "blijB": {"kop": [0.0, 1.0, 0.0], "scheef": -0.07, "zij": -0.03, "op": 0.5},
	"juichA": {"arm": "juichtA", "op": 2.4, "kop": [-0.2, 0.9, 0.0], "knik": -0.12}, "juichB": {"arm": "juichtB", "kop": [-0.1, 0.5, 0.0], "knik": -0.06},
	"schrikA": {"arm": "schrikt", "op": 1.8, "helt": -0.06, "in": 1.0}, "schrikB": {"arm": "schrikt", "helt": -0.03, "in": 0.6},
	"sip": {"arm": "slap", "helt": 0.10, "kop": [1.8, -2.8, 0.0], "knik": 0.30},
	"zit": {"stand": "zit", "arm": "zit"}, "zit_knipper": {"als": "zit"}, "zit_praatA": {"als": "zit", "arm": ["zit", "praat"], "kop": [0.1, 0.4, 0.0], "knik": -0.06}, "zit_praatB": {"als": "zit", "arm": ["zit", "praat_laag"], "knik": 0.03},
	"hap1": {"arm": ["netjes", "hap"], "knik": 0.10, "kop": [0.3, -0.2, 0.0]}, "hap2": {"arm": ["netjes", "hap"], "knik": 0.18, "kop": [0.6, -0.5, 0.0]},
	"slaaptA": {"stand": "zit", "arm": "zit", "helt": 0.06, "kop": [1.6, -4.4, 0.0], "knik": 0.40}, "slaaptB": {"stand": "zit", "arm": "zit", "helt": 0.04, "kop": [1.5, -3.8, 0.0], "knik": 0.36},
	"loopA": {"arm": ["stapt_ver", "stapt"], "voetd": [2.4, 0.5], "voetv": [-2.2, 0.0], "zij": 0.02}, "loopM": {"arm": ["netjes", "netjes"], "voetd": [0.2, 0.9], "op": 0.3}, "loopB": {"arm": ["stapt", "stapt_ver"], "voetd": [-2.2, 0.0], "voetv": [2.4, 0.5], "zij": -0.02},
	"belA": {"arm": ["belA", "netjes"], "op": 0.7, "zij": -0.04, "kop": [0.0, 1.0, -0.5], "knik": -0.14, "scheef": -0.06}, "belB": {"arm": ["belB", "netjes"], "kop": [0.1, 0.1, 0.0], "knik": 0.05, "scheef": 0.06, "zij": 0.03},
	"petA": {"arm": ["netjes", "petA"], "kop": [0.5, -3.0, 0.0], "knik": 0.16, "pet": 0.18}, "petB": {"arm": ["netjes", "petB"], "kop": [0.2, -1.8, 0.0], "knik": -0.06},
	"leestA": {"arm": ["leestD", "leestV"], "blad": 1, "knik": 0.20, "kop": [0.4, -0.2, 0.0]}, "leestB": {"arm": ["leestD", "leestV"], "blad": 1, "knik": 0.0, "kop": [0.1, 0.7, 0.0], "draai": -0.06}, "leest_knipper": {"als": "leestA"}, "leest_praatA": {"als": "leestA", "knik": 0.10, "kop": [0.4, 0.3, 0.0]}, "leest_praatB": {"als": "leestA"},
	"omlaag": {"kop": [1.4, -1.0, 0.0], "knik": 0.30, "helt": 0.04, "draai": 0.10}, "omlaag_knipper": {"als": "omlaag"}, "omlaag_praatA": {"als": "omlaag", "knik": 0.18, "kop": [1.2, -0.4, 0.0]}, "omlaag_praatB": {"als": "omlaag"},
	"poetstA": {"arm": ["netjes", "poetsA"], "helt": 0.06, "kop": [0.5, 0.2, 0.0], "draai": -0.10}, "poetstB": {"arm": ["netjes", "poetsB"], "helt": 0.09, "kop": [0.7, -0.2, 0.0], "draai": -0.14, "knik": 0.08},
	"raaptA": {"arm": "raapt", "helt": 0.72, "kop": [1.0, -3.4, 0.0], "knik": 0.36}, "raaptB": {"arm": ["netjes", "sleutel"], "sleutel": 1, "kop": [0.2, 0.2, 0.0], "draai": -0.10},
	"zit_belA": {"stand": "zit", "arm": ["zitbelA", "zit"], "kop": [0.0, 0.8, -0.3], "knik": -0.12, "scheef": -0.05}, "zit_belB": {"stand": "zit", "arm": ["zitbelB", "zit"], "kop": [0.1, 0.1, 0.0], "knik": 0.05, "scheef": 0.06},
	"zit_petA": {"stand": "zit", "arm": ["zit", "petA"], "kop": [0.5, -3.0, 0.0], "knik": 0.16, "pet": 0.18}, "zit_petB": {"stand": "zit", "arm": ["zit", "petB"], "kop": [0.2, -1.8, 0.0], "knik": -0.06},
	"stil": {"stand": "zit", "arm": ["zit", "borst"], "kop": [0.1, 1.0, 0.0], "knik": -0.10}, "stil_knipper": {"als": "stil"}, "stil_praatA": {"als": "stil", "kop": [0.1, 1.2, 0.0], "knik": -0.14}, "stil_praatB": {"als": "stil"},
	"stuurtA": {"stand": "zit", "arm": ["krukA", "zit"], "kop": [0.3, 0.4, 0.0], "draai": -0.20}, "stuurtB": {"stand": "zit", "arm": ["krukB", "zit"], "kop": [0.3, 0.6, 0.0], "draai": -0.20, "zij": 0.03}, "stuurt_knipper": {"als": "stuurtA"}, "stuurt_praatA": {"als": "stuurtA", "knik": -0.05}, "stuurt_praatB": {"als": "stuurtA"},
}
const LEEST := {"leestA": {"oog": -1}, "leestB": {}, "leest_knipper": {"oog": 3}, "leest_praatA": {"oog": -1, "mond": 3}, "leest_praatB": {"oog": -1}}
const ACHTEROM := -0.34           ## van achteren draait haar kop een beetje van je weg

var BOUW := {"groot": 1.0, "hoog": 6.6, "zit": 4.4, "nek": 10.4, "draai": 0.46}
var s := {}
var achter := false
var _kasten := {}

func _init() -> void: groot = BOUW["groot"]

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

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#BDB68C"), "d": Color("#8F8862"), "e": Color("#E3A48F"), "l": Color("#E9E1BC")},
		"loop": [0.7, 0.34, 0.5], "staat": "twee", "plek": "praatplein",
		"alleen_voor": ["petA", "petB", "leestA", "leestB", "leest_knipper", "leest_praatA", "leest_praatB", "omlaag_knipper", "omlaag_praatA", "omlaag_praatB", "stil", "stil_knipper", "stil_praatA", "stil_praatB", "stuurtA", "stuurtB", "stuurt_knipper", "stuurt_praatA", "stuurt_praatB",
			"zit_knipper", "zit_praatA", "zit_praatB", "zit_belA", "zit_belB", "zit_petA", "zit_petB"],
		"eigen": {"belA": {"oog": 0}, "belB": {"oog": 1, "mond": 1}, "stuurtA": {}, "stuurtB": {}, "stuurt_knipper": {"oog": 3}, "stuurt_praatA": {"mond": 3}, "stuurt_praatB": {}, "zit_knipper": {"oog": 3}, "zit_praatA": {"mond": 3}, "zit_praatB": {},
			"petA": {"oog": -1}, "petB": {"oog": 3, "mond": 1}, "poetstA": {"oog": 0}, "poetstB": {"oog": 0, "mond": 1}, "raaptA": {"oog": -1}, "raaptB": {"mond": 1}, "zit_belA": {"oog": 0}, "zit_belB": {"oog": 1, "mond": 1}, "zit_petA": {"oog": -1}, "zit_petB": {"oog": 3, "mond": 1},
			"stil": {"oog": 6}, "stil_knipper": {"oog": 3}, "stil_praatA": {"oog": 6, "mond": 3}, "stil_praatB": {"oog": 6}, "omlaag": {"oog": -1}, "omlaag_knipper": {"oog": 3}, "omlaag_praatA": {"oog": -1, "mond": 3}, "omlaag_praatB": {"oog": -1}}.merged(LEEST),
		"ook": {"bel": "belA", "stuurt": "stuurtA", "pet": "petA", "leest": "leestA", "poetst": "poetstA", "raapt": "raaptA", "zit_bel": "zit_belA", "zit_pet": "zit_petA"},
	}

## De houdingen; wie hiervan erft: `return super().merged({...}, true)`.
func doe() -> Dictionary: return DOE

func houding(naam: String) -> Dictionary:
	var tabel := doe()
	var q: Dictionary = tabel.get(naam, {})
	if q.has("als"): q = (tabel[q["als"]] as Dictionary).merged(q, true)
	return super(naam).merged(STIL).merged(q, true).merged({"naam": naam}, true)

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	s = p
	var zit: bool = s["stand"] == "zit"
	var heup := Vector3(-0.6, (float(BOUW["zit"]) if zit else float(BOUW["hoog"])) + float(s["op"]), 0)
	_benen(heup, zit)
	var t := _stelsel(heup, s["helt"], 0.0, s["zij"])
	_schild(t)
	_kleed(t, zit)
	var k: Array = s["kop"]
	var in_: float = s["in"]
	var kop: Vector3 = t * Vector3(1.0 - in_ * 1.4, 10.4 + float(BOUW["nek"]) - in_ * 6.0, 0) + Vector3(k[0], k[1], k[2])
	_nek(t, kop)
	var arm: Variant = s["arm"]
	if arm is String: arm = [arm, arm]
	if achter and str(s["naam"]) in ["wijs", "wuifA", "wuifB", "praatA", "praatB"]: arm = [arm[1], arm[0]]           # het gebaar aan de kant die je ziet
	for i in 2: _arm(t, armen()[arm[i]], 1.0 if i == 0 else -1.0)
	if s.has("blad"): _blad_papier(t)
	_erbij_hem(t)
	_kop(_stelsel(kop, s["knik"], (float(BOUW["draai"]) + float(s["draai"])) if not achter else ACHTEROM - float(s["draai"]), float(s["scheef"]) + float(s["zij"]) * 0.5))
	_T = t
	_wijs("rug", Vector3(-5.0, 9.0, 0))
	_T = Transform3D.IDENTITY
	_ruim.append(t * Vector3(0, 24, 0))

func armen() -> Dictionary: return ARM
## Wat iemand nog meer vasthoudt (het trommeltje van Siem).
func _erbij_hem(_t: Transform3D) -> void: pass

## Een getypt blad, tussen haar handen, naar haar toe gekanteld. De regels zijn streepjes.
const PAPIER := Color("#FFFCF2")
func _blad_papier(t: Transform3D) -> void:
	_T = Transform3D(Basis(Vector3.UP, PI / 4.0 if not achter else -PI / 4.0) * Basis(Vector3.RIGHT, -0.62), t * Vector3(8.0, 6.8, 0.6))
	_doos(Vector3(0, 0, 0), Vector3(2.9, 3.4, 0.36), PAPIER, "blad", 0.12)
	_wijs("blad", Vector3(0, 0, 0.5))
	_T = Transform3D.IDENTITY

## Haar schild: hoog en glimmend gepoetst, met een lichte rand, en ruiten in twee tinten.
const PLATEN := [[0.0, 0.0], [0.98, 0.0], [0.98, 1.05], [0.98, 2.09], [0.98, 3.14], [0.98, 4.19], [0.98, 5.24]]
func _schild(t: Transform3D) -> void: _schild_van(t, Vector3(-3.6, 5.4, 0), Vector3(5.2, 7.9, 7.0))

func _schild_van(t: Transform3D, m: Vector3, r: Vector3) -> void:
	_T = t
	_bol(m, r, SCHILD, "schild")
	for i in 22:
		var a := TAU * i / 22.0
		var b := TAU * (i + 1) / 22.0
		_staf(Vector3(m.x + 1.4, m.y + sin(a) * (r.y - 0.1), cos(a) * (r.z - 0.1)), Vector3(m.x + 1.4, m.y + sin(b) * (r.y - 0.1), cos(b) * (r.z - 0.1)), 1.0, 1.0, RAND, "schildrand", 0.3)
	for q: Array in PLATEN:
		var n := Vector3(-cos(q[0]), sin(q[0]) * sin(q[1] + 0.52), sin(q[0]) * cos(q[1] + 0.52))
		var w := m + Vector3(n.x * (r.x - 0.1), n.y * (r.y - 0.3), n.z * (r.z - 0.2))
		var langs := n.cross(Vector3(0.1, 1, 0.2)).normalized()
		_blad(w, langs, n.cross(langs), Vector3(3.1, 3.1, 0.9), PLAAT, "plaat", 0.0)
		_kleur(w + n * 0.4 + Vector3(0.3, 0.8, 0.0), Vector3(1.5, 1.3, 1.5), PLAAT_L, "plaat")
	_staf(Vector3(-4.6, -2.0, 0), Vector3(-7.8, -3.6, 0.4), 1.2, 0.4, C["b"], "staart")
	_T = Transform3D.IDENTITY

func _benen(heup: Vector3, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		if zit:
			var voet := Vector3(7.6, 1.6, kant * 3.0)
			_staf(heup + Vector3(0.8, -1.0, kant * 2.4), voet, 2.4, 2.0, been_kleur(), g)
			_bol(voet + Vector3(0.8, 0.8, 0), Vector3(1.5, 2.4, 2.0), C["b"], "voet%d" % kant, 0.5)
			for i in 3: _bol(voet + Vector3(1.5, 2.6, (i - 1) * 1.25), Vector3.ONE * 0.58, WIT, "nagel%d" % kant)
			continue
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var v := Vector3(0.4 + float(q[0]), float(q[1]) + float(s["op"]) * 0.8, kant * 2.6)
		_staf(heup + Vector3(0.2, -1.0, kant * 2.3), v + Vector3(-0.2, 2.0, 0), 2.3, 2.0, been_kleur(), g)
		_bol(v + Vector3(0.7, 1.2, 0), Vector3(2.7, 1.35, 2.1), C["b"], "voet%d" % kant, 0.6)
		for i in 3: _bol(v + Vector3(3.0 - absf(i - 1) * 0.5, 0.8, (i - 1) * 1.25), Vector3.ONE * 0.58, WIT, "nagel%d" % kant)

func been_kleur() -> Color: return C["b"]

# ------------------------------------------------------------------------------ haar uniform

## Een lange jas tot over haar knieen, met een wit kraagje, gouden biezen en twee rijen knopen.
func _kleed(t: Transform3D, zit: bool) -> void:
	_T = t
	if zit:
		_bol(Vector3(1.0, 0.4, 0), Vector3(5.0, 3.6, 5.2), ROOD, "jas")
		for kant: float in [-1.0, 1.0]: _staf(Vector3(1.0, -0.2, kant * 2.6), Vector3(6.2, -1.0, kant * 3.0), 2.9, 2.7, ROOD, "jas", 1.0)
	else:
		_bus(Vector3(0, 0.6, 0), 3.5, 5.2, 4.2, ROOD, "jas", 1.0)
		_kleur(Vector3(0, -2.4, 0), Vector3(9, 0.55, 9), GOUD, "jas")
	_staf(Vector3(0, 2.0, 0), Vector3(0.1, 8.2, 0), 4.3, 4.0, ROOD, "jas", 1.6)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(0.0, 9.0, kant * 2.9), Vector3(2.7, 1.9, 2.5), ROOD, "jas", 1.6)
	_bus(Vector3(0, 3.0, 0), 0.75, 4.75, 4.65, KLEP, "riem", 0.3)
	_bus(Vector3(0.5, 10.9, 0), 1.0, 3.5, 3.1, WIT, "kraag", 0.5)
	for kant: float in [-1.0, 1.0]:                                     # epauletten
		_bol(Vector3(0.1, 10.3, kant * 4.3), Vector3(1.7, 0.6, 1.5), GOUD, "epaulet%d" % kant)
	for i in 3:
		_wijs("knoop%d" % i, Vector3(4.5, 8.4 - i * 2.9 - (0.6 if i == 2 else 0.0), 1.9))
		_wijs("knoopv%d" % i, Vector3(4.5, 8.4 - i * 2.9 - (0.6 if i == 2 else 0.0), -1.5))
	_wijs("gesp", Vector3(4.9, 3.0, 0.2))
	_wijs("strik", Vector3(3.9, 10.6, 0.2))
	_T = Transform3D.IDENTITY

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(0.1, 8.8, 4.2) * sp, e, 1.9, 1.8, mouw(), g)
	_staf(e, h - r * 1.2, 1.8, 1.9, mouw(), g, 0.8)
	_kleur(h - r * 0.9, Vector3.ONE * 1.1, omslag(), g)
	_hand(h + r * 0.7, r, kant)
	if kant < 0.0 and s.has("sleutel"):
		_wijs("sleutel", h + r * 1.6)
		_ruim.append(_T * (h + r * 1.6 + Vector3(5.0, 4.0, -3.0)))
	_T = Transform3D.IDENTITY

func mouw() -> Color: return ROOD
func omslag() -> Color: return GOUD
## Witte handschoenen.
func _hand(h: Vector3, r: Vector3, kant: float) -> void:
	_bol(h, Vector3.ONE * 1.75, WIT, "hand%d" % kant)
	_bol(h + r * 0.4 + Vector3(0.9, 0.6, -kant * 0.7), Vector3.ONE * 0.85, WIT, "hand%d" % kant, 0.4)

# ------------------------------------------------------------------------------ nek en kop

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var van := t * Vector3(0.4, 9.6, 0)
	var naar := kop + Vector3(-0.8, -1.2, 0)
	var v1 := van + Vector3(0.2, 3.0, 0)
	var v2 := naar + Vector3(-0.5, -3.4, 0)
	var was := van
	for i in 9:
		var u := (i + 1) / 9.0
		var nu := van.bezier_interpolate(v1, v2, naar, u)
		_staf(was, nu, lerpf(2.7, 2.2, u - 0.11), lerpf(2.7, 2.2, u), C["b"], "nek", 0.8)
		if i > 0 and i < 8 and i % 2 == 1:
			var r := (nu - was).normalized()
			if r.length() > 0.1: _vlek.append([Transform3D(_vlak(r, Vector3(0, 0, 1)), nu).affine_inverse(), Vector3(0.34, 5, 5), C["d"], "nek"])
		was = nu

## De vorm van haar kop, zonder pet: ook voor de broers.
func _schedel() -> void:
	_bol(Vector3(0.0, 1.2, 0), Vector3(4.3, 4.1, 4.3), C["b"], "kop")
	_bol(Vector3(2.7, -0.3, 0), Vector3(3.5, 2.7, 3.2), C["b"], "kop", 1.6)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.7, -1.0, kant * 2.6), Vector3(2.2, 1.9, 1.7), C["b"], "kop", 1.0)
	var mo := int(p["mond"])
	_bol(Vector3(3.2, -1.9 - (0.9 if mo == 3 else 0.3 if mo == 1 else 0.0), 0), Vector3(3.0, 1.5, 2.6), C["l"], "kop", 0.8)
	_kleur(Vector3(5.2, -2.2, 0), Vector3(3.4, 1.5, 3.6), C["l"], "kop")

func _kop(t: Transform3D) -> void:
	_T = t
	_schedel()
	# een zilveren knotje, laag op haar achterhoofd
	_bol(Vector3(-1.3, 3.9, 0), Vector3(3.9, 2.2, 4.6), ZILVER, "haar")
	_bol(Vector3(-4.6, 1.2, 0), Vector3(2.5, 2.5, 2.6), ZILVER, "knot")
	for i in 3: _kleur(Vector3(-5.2, 2.6 - i * 1.3, 0), Vector3(3.0, 0.24, 3.0), ZILVER_D, "knot", Vector3(0.35, 0, 0.3))
	_punten()
	if zonder_pet(): return _haar(t)
	_pet(t * _stelsel(Vector3(-0.5, 5.7, 0), -0.10 + float(s.get("pet", 0.0)) * 0.6, 0.0, float(s.get("pet", 0.0))))
	_T = Transform3D.IDENTITY

func zonder_pet() -> bool: return false

## Zonder pet: haar zilveren haar, met een scheiding, strak naar achteren naar het knotje.
func _haar(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-1.5, 3.0, 0), Vector3(4.0, 2.8, 4.7), ZILVER, "haar")
	for kant: float in [-1.0, 1.0]:                                     # twee golven, met een scheiding ertussen waar je haar voorhoofd ziet
		_staf(Vector3(-1.6, 5.2, kant * 0.5), Vector3(1.9, 4.6, kant * 2.3), 1.1, 1.2, ZILVER, "haar", 0.5)
		_staf(Vector3(1.9, 4.6, kant * 2.3), Vector3(1.7, 2.9, kant * 4.3), 1.2, 0.8, ZILVER, "haar", 0.5)
		_staf(Vector3(1.0, 2.0, kant * 4.6), Vector3(1.6, -0.4, kant * 4.6), 0.62, 0.30, ZILVER, "lok%d" % kant)
		_kleur(Vector3(0.0, 5.0, kant * 2.9), Vector3(3.4, 2.0, 0.26), ZILVER_D, "haar", Vector3(0, kant * 0.45, 0))
	_T = Transform3D.IDENTITY

func _punten() -> void:
	_wijs("kop", Vector3(0, 1.0, 0))
	_wijs("oog_ver", Vector3(3.9, 1.2, -2.5))
	_wijs("oog", Vector3(3.3, 1.2, 3.0))
	_wijs("neus", Vector3(6.2, 0.6, 0.2))
	_wijs("bek", Vector3(5.9, -1.5, 0.8))
	_wijs("blos", Vector3(3.0, -0.7, 3.9))
	_wijs("blos_ver", Vector3(4.2, -0.7, -3.2))

## Haar pet: recht op haar kop, een platte bol met een gouden bies, een glimmende klep en een wit knoopje.
func _pet(t: Transform3D) -> void:
	_T = t
	_bus(Vector3(0, 0.3, 0), 1.2, 4.2, 4.3, ROOD_D, "band", 0.4)
	_kleur(Vector3(0, 1.0, 0), Vector3(9, 0.45, 9), GOUD, "band")
	_bus(Vector3(-0.1, 2.2, 0), 1.0, 4.5, 5.1, ROOD, "pet", 0.9)
	_kleur(Vector3(-0.2, 3.5, 0), Vector3(3.9, 0.8, 3.9), ROOD_L, "pet")
	_blad(Vector3(4.2, -0.5, 0), Vector3(1, -0.10, 0), Vector3(0, 0, 1), Vector3(2.1, 3.2, 0.5), KLEP, "klep")
	_wijs("embleem", Vector3(4.7, 1.7, 0.1))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]: L = het zware ooglid, k = de wimpers
	0: [["..LLLL.", "k.LLLL.", ".qqqqqq", "k.XXooX", "..XXooX", "..XXXXX", "...XXX."], [".LLL.", ".LLL.", "qqqqq", "XXoX.", "XXoX.", "XXXX.", ".XX.."]],
	-1: [["..LLLL.", "..LLLL.", "..LLLLL", "k.qqqqq", ".kXXooX", "..XXXXX", "...XXX."], [".LLL.", ".LLL.", "LLLL.", "qqqq.", "XXoX.", "XXXX.", ".XX.."]],
	1: [[".......", "...kkk.", "k.kk.kk", ".kk...k", ".......", "......."], [".....", ".kkk.", "kk.kk", "k...k", ".....", "....."]],
	2: [["..LLLL.", "..LLLLL", ".LLLLkk", "kkkkoXX", "k.XXXXX", "...XXX."], [".LLL.", "LLLL.", "kkLL.", "XokkL", "XXXX.", ".XX.."]],
	3: [["..LLLL.", "..LLLL.", "..LLLL.", "k.LLLLk", ".kkkkk.", "k......"], [".LLL.", ".LLL.", ".LLL.", "kLLLk", ".kkk.", "....."]],
	6: [["..LLLL.", "k.qqqqq", ".kXooXX", "..XooXX", "..XXXXo", "..XoXXX", "...XXX."], [".LLL.", "qqqqq", "XooX.", "XooX.", "XXXo.", "XoXX.", ".XX.."]],
	4: [["..kkkk.", "k.wwww.", ".kwXXwk", "k.wXXwk", "..wwww.", "..kkkk."], [".kkk.", ".www.", "kXXwk", "kXXwk", ".www.", ".kkk."]],
}
const MOND_RIJ := {0: ["m.....", ".mmmmm"], 1: ["m....m", ".mmmm.", "..TT.."], 2: [".mmmm.", "m....m"], 3: [".mmmm.", "mMMMMm", ".mTTm.", "..mm.."], 4: [".mm.", "mMMm", "mMMm", ".mm."]}

func kleurtjes() -> Dictionary:
	return {"X": Color("#3B2B2E"), "k": Color("#3B2B2E"), "q": Color("#6F5A45"), "o": Color.WHITE, "w": Color("#FFFDF4"), "L": (C["d"] as Color).lerp(C["b"], 0.35), "m": Color("#6E5A44"), "M": MOND, "T": TONG, "p": Color("#DFA08A"), "n": Color("#7C7350"),
		"g": GOUD, "G": GOUD_D, "y": Color("#FFF1B8"), "s": Color("#3F5E7C"), "S": Color("#2F4862")}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func ogen_kaart() -> Dictionary: return OGEN

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := kleurtjes()
	var oog := int(p["oog"])
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], ogen_kaart()[oog][q[1]], K, o, spiegel)
	_rij(img, z, "neus", ["n.n"], K, o, spiegel)
	var mond := int(p["mond"]) if oog != 4 else 4
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, 1 if mond in [1, 3] else 0))
	_in_pixels(img, z, o, spiegel, K)

## Knopen, gesp, strikje en het embleem op haar pet.
func _in_pixels(img: Image, z: Dictionary, o: Vector2i, spiegel: bool, K: Dictionary) -> void:
	for i in 3:
		_rij(img, z, "knoop%d" % i, ["yg", "gG"], K, o, spiegel)
		_rij(img, z, "knoopv%d" % i, ["yg", "gG"], K, o, spiegel)
	_op_het_blad(img, z, o, spiegel)
	if s.has("sleutel"): _erop(img, z, "sleutel", [".gg...", "g..ggg", ".gG.gG"], K, o, spiegel, Vector2i(3, -3), true)
	_rij(img, z, "gesp", ["ggg", "g.g", "GGG"], K, o, spiegel)
	_rij(img, z, "strik", ["ss.ss", "sSSSs", "ss.ss"], K, o, spiegel)
	_rij(img, z, "embleem", [".g.", "gyg", "gGg", ".G."], K, o, spiegel)

func _op_het_blad(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if s.has("blad"): _rij(img, z, "blad", ["lllllll", ".......", "lllll..", ".......", "llllll.", ".......", "lll...."], {"l": Color("#A9A3AE")}, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	if naam.begins_with("leest"): uit["blad"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
