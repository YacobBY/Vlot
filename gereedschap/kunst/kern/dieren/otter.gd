# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## Otter bezorgt alles, en leest niets. Glad en nat: donkerbruin met glans, een lichte kin en keel, een brede snuit met snorharen, een dikke staart die spits toeloopt, en altijd vrolijk.
## Hier met zijn posttas en zijn petje (Tenzij). Otter van de pont, met een kapiteinspet en een gestreepte trui (Bron), is otter@pont.gd: die erft alles van hier, en zet alleen `pont` aan.
##   glijdtA en glijdtB   zijn grapje: op zijn buik, met zijn tas op zijn rug
##   geeft                (alleen hier) hij houdt je een brief voor (zonder te kijken voor wie hij is);  geeft_praatA en geeft_praatB
## Slapen doet hij op zijn rug, met zijn poten op zijn buik, zoals otters dat op het water doen.
## Een houding is een regel in DOE (alleen wat anders is dan in STIL). Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt.
const TAS := Color("#E0703F")
const TAS_D := Color("#B5512F")
const BRIEF := Color("#FFFBEF")
const ZEGEL := Color("#D9605A")
const PET := Color("#E0703F")
const PET_D := Color("#A9482B")
const WIT := Color("#FBF7EE")
const MARINE := Color("#48639C")
const MARINE_D := Color("#35497A")
const GOUD := Color("#F4CB58")
const GLANS := Color("#A98675")

## [elleboog, hand] vanaf zijn heupen, voor de arm aan jouw kant; aan de andere kant gespiegeld.
const ARM := {
	"hangt": [Vector3(0.4, 6.8, 7.6), Vector3(2.4, 2.2, 7.4)],
	"tas": [Vector3(1.6, 7.0, 8.6), Vector3(5.6, 5.6, 8.6)],
	"heup": [Vector3(0.0, 7.0, 9.4), Vector3(3.4, 3.6, 6.8)],
	"buik": [Vector3(2.4, 6.8, 7.8), Vector3(6.4, 5.8, 2.8)],
	"praat": [Vector3(3.0, 8.4, 7.8), Vector3(7.4, 11.0, 8.2)],
	"praat_laag": [Vector3(3.0, 7.2, 8.0), Vector3(8.0, 6.8, 8.2)],
	"wijst": [Vector3(4.0, 11.2, 7.2), Vector3(9.8, 12.8, 9.4)],
	"zwaaitA": [Vector3(1.2, 13.4, 8.4), Vector3(2.2, 19.6, 10.2)],
	"zwaaitB": [Vector3(1.2, 12.6, 8.8), Vector3(3.2, 17.6, 13.4)],
	"juichtA": [Vector3(0.8, 15.0, 8.0), Vector3(1.0, 21.8, 9.0)],
	"juichtB": [Vector3(0.8, 13.8, 8.8), Vector3(1.6, 19.8, 11.8)],
	"schrikt": [Vector3(3.2, 10.2, 7.8), Vector3(6.8, 14.6, 7.4)],
	"slap": [Vector3(0.8, 6.2, 7.0), Vector3(3.2, 1.2, 6.6)],
	"voor": [Vector3(2.6, 7.2, 7.6), Vector3(6.0, 5.0, 6.8)],
	"achter": [Vector3(-2.0, 7.0, 7.6), Vector3(-3.6, 3.2, 7.8)],
	"hap": [Vector3(4.0, 8.2, 7.4), Vector3(8.0, 12.0, 2.4)],
	"zit": [Vector3(2.2, 6.2, 7.6), Vector3(6.6, 3.2, 5.6)],
	"geeft": [Vector3(4.0, 8.0, 7.4), Vector3(9.4, 9.2, 7.6)],
	"pet": [Vector3(3.0, 14.0, 9.8), Vector3(2.0, 21.4, 7.8)],
}
## heup [vooruit, omhoog]; helt: voorover; hoek: opzij; kop [vooruit, omhoog], knik, kijk, scheef; arm "" = zijn gewone stand; staart: rust op slap
## mond: 0 dicht (hij lacht een beetje), 1 lacht, 2 sip, 3 praat, 4 rond;  oog: 0 open, -1 omlaag, 1 blij, 2 sip, 3 dicht, 4 schrik
const STIL := {"stand": "staat", "heup": [-0.8, 6.4], "helt": 0.0, "hoek": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "kijk": 0.0, "scheef": 0.0, "arm": ["", ""], "staart": "rust", "op": 0.0, "loop": 0, "brief": 0}
const DOE := {
	"rust": {"scheef": 0.05}, "knipper": {"scheef": 0.05}, "kijk": {"kijk": -0.34, "scheef": 0.12, "kop": [0.2, 0.6]},
	"praatA": {"arm": ["", "praat"], "kop": [0.2, 0.5], "knik": -0.08}, "praatB": {"arm": ["", "praat_laag"], "knik": 0.05, "scheef": 0.05},
	"wijs": {"arm": ["", "wijst"], "helt": 0.06}, "wuifA": {"arm": ["", "zwaaitA"], "scheef": 0.08}, "wuifB": {"arm": ["", "zwaaitB"], "scheef": 0.02},
	"blijA": {"arm": ["buik", "buik"], "scheef": 0.10, "hoek": 0.06, "staart": "op"}, "blijB": {"arm": ["buik", "buik"], "scheef": -0.10, "hoek": -0.06, "op": 0.8},
	"juichA": {"arm": ["juichtA", "juichtA"], "op": 4.2, "knik": -0.12, "staart": "op"}, "juichB": {"arm": ["juichtB", "juichtB"], "knik": -0.06},
	"schrikA": {"arm": ["schrikt", "schrikt"], "op": 2.6, "helt": -0.10, "knik": -0.06, "kop": [-0.4, 1.0], "staart": "op"}, "schrikB": {"arm": ["schrikt", "schrikt"], "helt": -0.08, "kop": [-0.3, 0.4], "staart": "op"},
	"sip": {"arm": ["slap", "slap"], "helt": 0.16, "knik": 0.26, "kop": [0.5, -1.4], "staart": "slap"},
	"zit": {"stand": "zit", "heup": [-2.4, 4.4], "arm": ["zit", "zit"]},
	"slaaptA": {"stand": "rug"}, "slaaptB": {"stand": "rug"},
	"hap1": {"arm": ["hap", "hap"], "knik": 0.06}, "hap2": {"arm": ["hap", "hap"], "knik": 0.16, "kop": [0.5, -0.6]},
	"loopA": {"loop": 1, "arm": ["voor", "achter"], "hoek": 0.05, "helt": 0.16, "staart": "op"}, "loopM": {"loop": 3, "arm": ["", "hangt"], "helt": 0.14, "op": 1.2}, "loopB": {"loop": 2, "arm": ["achter", "voor"], "hoek": -0.05, "helt": 0.16, "staart": "op"},
	"glijdtA": {"stand": "buik", "golf": 0.0}, "glijdtB": {"stand": "buik", "golf": 1.0},
	"bangA": {"arm": ["pet", "pet"], "heup": [-0.8, 5.4], "hoek": 0.04, "knik": 0.14, "kop": [0.3, -1.0], "staart": "slap"}, "bangB": {"arm": ["pet", "pet"], "heup": [-0.8, 5.4], "hoek": -0.04, "knik": 0.14, "kop": [0.3, -1.0], "staart": "slap"},
	"bang_praatA": {"arm": ["pet", "pet"], "heup": [-0.8, 5.4], "hoek": 0.03, "knik": 0.06, "kop": [0.3, -0.5], "staart": "slap"}, "bang_praatB": {"arm": ["pet", "pet"], "heup": [-0.8, 5.4], "hoek": -0.03, "knik": 0.12, "kop": [0.3, -1.0], "staart": "slap"},
	"geeft": {"arm": ["", "geeft"], "brief": 1, "helt": 0.05}, "geeft_praatA": {"arm": ["", "geeft"], "brief": 1, "helt": 0.05, "kop": [0.2, 0.5]}, "geeft_praatB": {"arm": ["", "geeft"], "brief": 1, "helt": 0.05},
}

var s := {}
var pont := false                 ## de pontbaas van Bron
var achter := false               ## zie je hem van achteren?
var _glimt := 0
var _kasten := {}

func _init() -> void: groot = 0.96

func gegevens() -> Dictionary:
	var eigen := {"glijdtA": {"oog": 1, "mond": 1}, "glijdtB": {"oog": 1, "mond": 3}}
	if pont: eigen.merge({"bangA": {"oog": 5, "mond": 5, "oor": "hang"}, "bangB": {"oog": 5, "mond": 5, "oor": "hang"}, "bang_praatA": {"oog": 0, "mond": 3, "oor": "hang"}, "bang_praatB": {"oog": 0, "mond": 5, "oor": "hang"}})
	else: eigen.merge({"geeft": {"mond": 1}, "geeft_praatA": {"mond": 3}, "geeft_praatB": {"mond": 0}})
	return {
		"kleuren": {"b": Color("#7A5644"), "d": Color("#56392D"), "e": Color("#B9826E"), "l": Color("#F0DDC2"), "t": Color("#4C3228")},
		"loop": [1.6, 0.46, 3.2], "staat": "twee", "plek": "rechtstraat", "eigen": eigen,
		"ook": {"glijdt": "glijdtA"}.merged({"bang": "bangA"} if pont else {}),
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

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	_glimt = 0
	match s["stand"]:
		"buik": _op_zijn_buik()
		"rug": _op_zijn_rug()
		_: _rechtop()
	for r: Vector3 in [Vector3(8, 40, -8), Vector3(-8, 40, 8), Vector3(12, 0, 12)]: _ruim.append(r)

func _rechtop() -> void:
	var op: float = s["op"]
	var ROND := Transform3D(Basis(Vector3.UP, -0.10 if not achter else 0.0), Vector3.ZERO)
	var heup := Vector3(s["heup"][0], s["heup"][1] + op, 0)
	_staart(heup)
	_benen(ROND, heup)
	var LIJF := ROND * _stelsel(heup, s["helt"], 0.0, s["hoek"])
	_T = LIJF
	_bol(Vector3(0, 1.8, 0), Vector3(5.5, 5.8, 6.1), C["b"], "lijf")
	_bol(Vector3(0, 8.8, 0), Vector3(4.7, 6.0, 5.3), C["b"], "lijf", 4.0)
	_staf(Vector3(0.1, 11.6, 0), Vector3(0.6 + s["kop"][0] * 0.5, 16.6 + s["kop"][1] * 0.6, 0), 3.9, 4.0, C["b"], "lijf", 2.0)
	_kleur(Vector3(4.6, 9.4, 0), Vector3(3.6, 10.4, 3.5), C["l"], "lijf")
	_glansje(Vector3(1.4, 10.0, -4.6), Vector3(1.2, 3.0, 1.4), "lijf")
	_wijs("rug", Vector3(-4.8, 8, 0))
	if pont: _trui("lijf", Vector3(0, 0, 0), 12.6)
	else: _tas(LIJF)
	var kop: Vector3 = LIJF * Vector3(0.9 + s["kop"][0], 16.4 + s["kop"][1], 0)
	_kop(_stelsel(kop, float(s["knik"]) + float(s["helt"]) * 0.3, (0.46 + s["kijk"]) if not achter else -0.30, float(s["scheef"]) + float(s["hoek"]) * 0.4))
	var armen: Array = (s["arm"] as Array).duplicate()
	if armen[0] == "": armen[0] = "tas" if not pont else "heup"
	if armen[1] == "": armen[1] = "hangt" if not pont else "heup"
	if achter and s["naam"] in ["wijs", "praatA", "praatB", "geeft", "geeft_praatA", "geeft_praatB"]: armen.reverse()           # dan gebaart hij met de arm die je ziet
	for i in 2: _arm(LIJF, ARM[armen[i]], 1.0 if i == 0 else -1.0)
	if s["brief"]: _brief(LIJF * ((ARM["geeft"][1] as Vector3) * Vector3(1, 1, -1.0 if not achter else 1.0) + Vector3(2.0, 1.6, 0)))

## Waar zijn natte vacht glimt: van voren een streepje licht in pixels (_gezicht), van achteren een lichte plek.
func _glansje(m: Vector3, r: Vector3, g: String) -> void:
	if achter: _kleur(m, r, GLANS, g)
	else: _wijs("glans%d" % _glimt, m + Vector3(r.x, r.y * 0.6, r.z * 0.6)); _glimt += 1

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(0.1, 11.4, 4.2) * sp, e, 2.3, 2.0, C["b"] if not pont else WIT, g)
	_staf(e, h, 2.0, 1.8, C["b"] if not pont else WIT, g, 0.8)
	if pont: for i in 4: _kleur((Vector3(0.1, 11.4, 4.2) * sp).lerp(e, 0.35 + i * 0.5) if i < 2 else e.lerp(h, 0.35 + (i - 2) * 0.5), Vector3.ONE * 1.1 + Vector3(2, 0, 2), MARINE, g)
	elif kant > 0.0: _glansje((Vector3(0.1, 11.4, 4.2) * sp).lerp(e, 0.45) + Vector3(0.6, 1.6, 1.0), Vector3(0.9, 1.5, 0.9), g)
	_bol(h + r * 0.9, Vector3.ONE * 2.0, C["t"], "hand%d" % kant if pont else g, 0.5)

func _benen(t: Transform3D, heup: Vector3) -> void:
	var loop: int = s["loop"]
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_T = t
		if s["stand"] == "zit":
			_staf(heup + Vector3(2.0, -1.6, kant * 3.4), Vector3(7.0, 2.6, kant * 5.2), 2.8, 2.2, C["b"], g)
			_bol(Vector3(9.4, 2.9, kant * 5.6), Vector3(1.6, 2.9, 2.6), C["t"], g, 0.5)
			continue
		var x := 0.0
		var y: float = s["op"] * 0.8
		if loop in [1, 2]:
			var voor := (loop == 1) == (kant < 0.0)
			x = 3.4 if voor else -3.0
			if voor: y += 1.2
		elif loop == 3 and kant > 0.0: y += 1.4
		_staf(heup + Vector3(0.4, -2.0, kant * 2.8), Vector3(0.0 + x, 2.4 + y, kant * 3.4), 3.0, 2.2, C["b"], g)
		_bol(Vector3(1.6 + x, 1.3 + y, kant * 3.6), Vector3(3.9, 1.45, 2.7), C["t"], g, 0.5)

func _slang(l: Array, g: String, ra: float, midden: float, rb: float) -> void:
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	const N := 12
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		var dik := func(t: float) -> float: return lerpf(ra, midden, t / 0.5) if t < 0.5 else lerpf(midden, rb, (t - 0.5) / 0.5)
		_staf(vorig, w, dik.call(float(i) / N), dik.call((i + 1.0) / N), C["b"], g, 0.3)
		vorig = w

## Een dikke staart die spits toeloopt, en aan de kant die je ziet naar buiten ligt.
func _staart(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var op: float = s["op"] * 0.6
	var l: Array = [heup + Vector3(-1.6, -1.2, 0.4), Vector3(-7.0, 3.0 + op, 2.6), Vector3(-9.6, 2.0 + op, 7.0), Vector3(-9.8, 1.5 + op, 12.0)]
	match s["staart"]:
		"op": l = [heup + Vector3(-1.6, -1.2, 0.4), Vector3(-7.2, 3.6 + op, 2.8), Vector3(-10.6, 5.0 + op, 6.8), Vector3(-12.4, 9.0 + op, 10.0)]
		"slap": l = [heup + Vector3(-1.6, -1.2, 0.4), Vector3(-6.4, 2.6, 2.2), Vector3(-8.8, 1.7, 5.6), Vector3(-11.4, 1.3, 8.6)]
	if achter: for i in range(1, 4): l[i] = Vector3(l[i].x * 1.06, l[i].y, l[i].z * 0.40)
	_slang(l, "staart", 3.4, 2.5, 0.7)
	_glansje((l[1] as Vector3).lerp(l[2], 0.8 if not achter else 0.0) + Vector3(-0.6, 1.8, -0.6), Vector3(2.4, 1.0, 1.2), "staart")

# ------------------------------------------------------------------------------ wat hij draagt

## Zijn posttas: een band schuin over zijn borst, en een tas op zijn heup waar de brieven uitsteken.
func _tas(t: Transform3D) -> void:
	_T = t
	_kleur(Vector3(0, 7.6, 0), Vector3(20, 0.95, 20), TAS_D, "lijf", Vector3(0.92, 0, 0))
	var m := Vector3(1.8, 1.4, 7.6)
	_T = t * Transform3D(Basis(Vector3.UP, 0.30), m)
	for i in 3: _doos(Vector3(-2.4 + i * 2.3, 3.4 + (i % 2) * 0.8, 0.1), Vector3(1.5, 1.8, 0.5), BRIEF, "brief%d" % i, 0.2, Vector3(0, 0, -0.16 + i * 0.15))
	_doos(Vector3(0, 0, 0), Vector3(4.8, 3.5, 1.7), TAS, "tas", 0.9)
	_kleur(Vector3(0, 3.0, 0.6), Vector3(9, 2.3, 9), TAS_D, "tas")
	_wijs("sluiting", Vector3(0, 0.6, 1.8))
	_T = t

## De gestreepte trui van de pontbaas: wit met blauw, tot aan zijn kin.
func _trui(g: String, m: Vector3, tot: float) -> void:
	_kleur(m + Vector3(0, tot * 0.5 - 1.6, 0), Vector3(40, tot * 0.5 + 3.0, 40), WIT, g)
	for i in 4: _kleur(m + Vector3(0, 0.4 + i * 3.1, 0), Vector3(40, 0.85, 40), MARINE, g)
	_bus(m + Vector3(0.3, 13.0, 0), 1.2, 4.9, 4.6, MARINE, "kraag", 0.9)

func _brief(m: Vector3) -> void:
	_T = Transform3D(Basis(Vector3.UP, PI * 0.25) if not achter else Basis(Vector3.UP, PI * 0.75), m)
	_doos(Vector3.ZERO, Vector3(3.6, 2.4, 0.5), BRIEF, "brief", 0.3, Vector3(0, 0, 0.10))
	_wijs("zegel", Vector3(0, 0.2, 0.8))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ glijden en slapen

## Plat op zijn buik: zijn voorpoten langs zijn lijf (A) of vooruit (B), en zijn tas op zijn rug.
func _op_zijn_buik() -> void:
	var golf: float = s["golf"]
	_T = Transform3D(Basis(Vector3.BACK, 0.05 + golf * 0.06), Vector3(-2.0, golf * 0.8, 0))
	_bol(Vector3(-5.0, 4.4, 0), Vector3(7.0, 4.3, 5.6), C["b"], "lijf")
	_bol(Vector3(3.0, 5.2, 0), Vector3(6.4, 4.4, 5.0), C["b"], "lijf", 4.0)
	_staf(Vector3(6.0, 6.4, 0), Vector3(10.4, 8.2, 0), 3.8, 3.8, C["b"], "lijf", 2.0)
	_kleur(Vector3(8.0, 3.6, 0), Vector3(7.0, 3.4, 4.0), C["l"], "lijf")
	_glansje(Vector3(-3.6, 8.4, -1.6), Vector3(4.0, 1.0, 1.5), "lijf")
	_slang([Vector3(-10.0, 4.0, 0), Vector3(-15.0, 3.0, 1.4), Vector3(-19.0, 3.0 + golf * 1.6, -0.6), Vector3(-23.0, 3.4 + golf * 3.0, 1.0)], "staart", 3.2, 2.3, 0.7)
	_wijs("rug", Vector3(-3, 9, 0))
	if pont:
		_kleur(Vector3(0.4, 5, 0), Vector3(7.4, 20, 20), WIT, "lijf")
		for i in 4: _kleur(Vector3(-5.6 + i * 3.5, 5, 0), Vector3(0.9, 20, 20), MARINE, "lijf")
	else:
		_kleur(Vector3(0.2, 5.0, 0), Vector3(0.95, 20, 20), TAS_D, "lijf", Vector3(0, 0.5, 0))
		var was := _T
		_T = was * Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.25) * Basis(Vector3.UP, 0.2), Vector3(-3.4, 9.6, 1.0))
		_doos(Vector3(0, 0, 0), Vector3(4.8, 3.5, 1.6), TAS, "tas", 0.9)
		_kleur(Vector3(0, 3.0, 0.6), Vector3(9, 2.3, 9), TAS_D, "tas")
		_wijs("sluiting", Vector3(0, 0.6, 1.7))
		_T = was
	for kant: float in [-1.0, 1.0]:
		var g := "arm%d" % kant
		if golf > 0.5: _staf(Vector3(6.4, 4.0, kant * 4.2), Vector3(12.6, 2.6, kant * 6.4), 2.2, 1.8, C["b"] if not pont else WIT, g); _bol(Vector3(14.0, 2.3, kant * 6.8), Vector3.ONE * 1.9, C["t"], g, 0.4)
		else: _staf(Vector3(5.6, 4.4, kant * 4.4), Vector3(0.4, 3.0, kant * 8.0), 2.2, 1.8, C["b"] if not pont else WIT, g); _bol(Vector3(-1.0, 2.6, kant * 8.8), Vector3.ONE * 1.9, C["t"], g, 0.4)
		_staf(Vector3(-9.0, 3.4, kant * 3.4), Vector3(-13.6, 2.2, kant * 5.2), 2.6, 1.8, C["b"], "been%d" % kant)
		_bol(Vector3(-15.4, 2.0 + golf, kant * 5.6), Vector3(2.8, 1.3, 2.2), C["t"], "been%d" % kant, 0.5)
	_kop(_T * _stelsel(Vector3(11.0, 7.4, 0), -0.06 - golf * 0.06, 0.46 if not achter else 0.20, 0.06))

## Op zijn rug, met zijn poten op zijn buik en zijn pet eronder. Zijn voeten wijzen naar ons.
func _op_zijn_rug() -> void:
	var adem := 0.7 if p.get("adem", 0) else 0.0
	_T = Transform3D(Basis(Vector3.UP, -0.10), Vector3(1.0, 0, 0))
	_bol(Vector3(3.6, 4.6 + adem * 0.4, 0), Vector3(6.6, 4.8 + adem, 6.0), C["b"], "lijf")
	_bol(Vector3(-4.0, 4.6, 0), Vector3(6.0, 4.5 + adem * 0.5, 5.3), C["b"], "lijf", 4.0)
	_kleur(Vector3(0.6, 9.0, 0), Vector3(9.4, 4.2, 3.6), C["l"], "lijf")
	_wijs("rug", Vector3(0, 9, 0))
	if pont:
		_kleur(Vector3(-3.4, 5, 0), Vector3(7.0, 20, 20), WIT, "lijf")
		for i in 3: _kleur(Vector3(-7.6 + i * 3.6, 5, 0), Vector3(0.9, 20, 20), MARINE, "lijf")
	_slang([Vector3(8.0, 3.0, 0), Vector3(12.6, 2.4, 1.6), Vector3(15.6, 1.9, 4.6), Vector3(16.0, 1.4, 8.6)], "staart", 3.0, 2.1, 0.7)
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(7.6, 4.0, kant * 3.6), Vector3(10.0, 4.6, kant * 5.6), 2.6, 2.0, C["b"], "been%d" % kant)
		_bol(Vector3(11.6, 5.8, kant * 6.0), Vector3(1.5, 3.0, 2.3), C["t"], "been%d" % kant, 0.5)
		_staf(Vector3(-6.0, 6.0, kant * 4.6), Vector3(-1.4, 8.4 + adem, kant * 5.0), 2.2, 1.9, C["b"] if not pont else WIT, "arm%d" % kant)
		_staf(Vector3(-1.4, 8.4 + adem, kant * 5.0), Vector3(1.0, 10.2 + adem, kant * 1.8), 1.9, 1.7, C["b"] if not pont else WIT, "arm%d" % kant, 0.5)
		_bol(Vector3(1.6, 10.6 + adem, kant * 1.5), Vector3.ONE * 1.8, C["t"], "arm%d" % kant, 0.4)
	var t := _T
	if not pont:
		_T = t * Transform3D(Basis(Vector3.UP, 0.4), Vector3(-3.0, 2.2, 8.6))
		_doos(Vector3.ZERO, Vector3(4.6, 2.2, 2.6), TAS, "tas", 0.9)
		_kleur(Vector3(0, 2.0, 0), Vector3(9, 1.4, 9), TAS_D, "tas")
		_wijs("sluiting", Vector3(0, 0.2, 2.7))
	_kop(t * _stelsel(Vector3(-8.6, 5.2, 0), -0.92, 0.0, 0.10))

# ------------------------------------------------------------------------------ de kop

## Breed en plat, met een brede lichte snuit, een lichte kin, en kleine oren laag opzij.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 4.4, 0), Vector3(5.7, 4.7, 6.7), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.8, 2.6, kant * 3.5), Vector3(4.0, 3.3, 4.0), C["b"], "kop", 1.5)
	if not (achter and s["stand"] in ["staat", "zit"]):                                    # van achteren zou zijn snuit alleen een licht randje zijn
		for kant: float in [-1.0, 1.0]: _bol(Vector3(5.4, 2.5, kant * 1.9), Vector3(2.9, 2.3, 2.8), C["l"], "kop", 0.8)
		_bol(Vector3(4.6, 0.7, 0), Vector3(2.9, 1.9 + (0.8 if int(p["mond"]) in [3, 4] else 0.0), 3.0), C["l"], "kop", 0.8)
		_kleur(Vector3(4.4, 0.4, 0), Vector3(5.6, 2.9, 7.6), C["l"], "kop")
		_kleur(Vector3(6.4, 2.4, 0), Vector3(3.2, 2.1, 4.6), C["l"], "kop")
	_glansje(Vector3(3.4, 7.4, 1.0), Vector3(1.0, 0.9, 2.0), "kop")
	_glansje(Vector3(3.4, 7.4, -1.9), Vector3(0.9, 0.7, 0.6), "kop")
	for kant: float in [-1.0, 1.0]:
		var m: Vector3 = {"perk": Vector3(-0.8, 7.2, 6.0), "hang": Vector3(-1.2, 4.2, 6.9), "vooruit": Vector3(0.0, 6.4, 6.2)}.get(p["oor"], Vector3(-1.0, 6.2, 6.4))
		m.z *= kant
		var g := "oor%d" % kant
		_bol(m, Vector3(1.2, 1.8, 1.7), C["d"], g)
		_kleur(m + Vector3(1.2, -0.1, 0), Vector3(1.3, 1.0, 1.0), C["e"], g)
	if s["stand"] != "rug":
		if pont: _kapiteinspet(t)
		else: _petje(t)
	_T = t
	_wijs("neus", Vector3(8.5, 3.9, 0))
	_wijs("bek", Vector3(8.0, 1.3, 0))
	_wijs("snor", Vector3(7.0, 2.2, 3.6))
	_wijs("snor_ver", Vector3(7.0, 2.2, -3.6))
	_wijs("oog_ver", Vector3(5.0, 5.5, -3.5))
	_wijs("oog", Vector3(5.0, 5.5, 3.5))
	_wijs("blos", Vector3(4.2, 2.7, 6.0))
	_wijs("blos_ver", Vector3(4.2, 2.7, -6.0))

func _wip() -> float: return {"schrikA": 2.2, "schrikB": 0.8, "juichA": 1.2, "loopM": 0.5, "glijdtB": 0.8}.get(str(p.get("naam", "")), 0.0)

## Een petje met een klep, een beetje scheef.
func _petje(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-1.7, 8.9 + _wip(), -0.5), -0.40, 0.0, -0.14)                 # achter op zijn kop: zijn ogen blijven vrij
	_bol(Vector3(0, 0.5, 0), Vector3(4.9, 3.0, 5.4), PET, "pet")
	_kleur(Vector3(0, -0.8, 0), Vector3(20, 1.1, 20), PET_D, "pet")
	_blad(Vector3(4.9, -0.9, 0), Vector3(1, -0.10, 0), Vector3(0, 0, 1), Vector3(2.5, 3.9, 0.65), PET_D, "klep")
	_bol(Vector3(0, 3.4, 0), Vector3(1.0, 0.7, 1.0), PET_D, "knop")
	_wijs("teken", Vector3(4.6, 1.5, 0))

## Een witte kapiteinspet met een blauwe band, een donkere klep en een gouden teken.
func _kapiteinspet(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-1.7, 9.0 + _wip(), -0.3), -0.38, 0.0, -0.08)
	_bus(Vector3(0, 0, 0), 1.1, 4.8, 5.0, MARINE, "band", 0.4)
	_bus(Vector3(-0.2, 2.1, 0), 1.2, 5.3, 5.8, WIT, "pet", 1.1)
	_blad(Vector3(4.8, -0.9, 0), Vector3(1, -0.10, 0), Vector3(0, 0, 1), Vector3(2.4, 3.9, 0.65), MARINE_D, "klep")
	_wijs("teken", Vector3(5.0, 0.6, 0))

# ------------------------------------------------------------------------------ ogen, neus, snorharen en mond, in pixels

const OGEN := {                       ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [[".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["....", ".XX.", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [[".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."], ["....", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
	5: [[".XXXX.", "XwwXoX", "XwwXoX", "XwwXXX", "XwwXXX", ".XXXX."], [".XXX.", "XwXoX", "XwXoX", "XwXXX", "XwXXX", ".XXX."]],
}
const MOND_RIJ := {
	0: ["m...m...m", ".mmm.mmm."], 1: ["m.....m", "mmmmmmm", ".mMMMm.", ".mTTTm.", "..mmm.."], 2: [".mmmm.", "m....m"],
	3: [".mmmmm.", "mMMMMMm", "mMMMMMm", ".mTTTm.", "..mmm.."], 4: [".mmm.", "mMMMm", "mMMMm", ".mmm."], 5: [".mm..mm.", "m..mm..m"],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#2E1F1B"), "o": Color.WHITE, "w": Color.WHITE, "d": C["d"], "N": Color("#35231F"), "n": Color("#8A6B62"), "m": Color("#6E473C"), "M": MOND, "T": TONG, "p": Color("#E9A390"),
		"s": Color("#8F7263"), "y": GOUD, "Y": Color("#B98436"), "W": WIT, "G": Color("#D9BFB0"), "h": Color("#AE8D7D"), "r": ZEGEL}
	var oog := int(p["oog"])
	if oog != 4: for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	_erop(img, z, "snor", ["ss.....", "..sss..", ".......", ".ssss..", "s......"], K, o, spiegel, Vector2i(-3, 0), true)
	_erop(img, z, "snor_ver", [".....ss", "..sss..", ".......", "..ssss.", "......s"], K, o, spiegel, Vector2i(3, 0), true)
	var mond := int(p["mond"])
	_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, {1: 1, 3: 1, 4: 1}.get(mond, 0)))
	_rij(img, z, "neus", [".NnnN.", "NNNNNN", ".NNNN.", "..NN.."], K, o, spiegel)
	for i in _glimt: _rij(img, z, "glans%d" % i, ["hG..", ".GG.", "..Gh"] if i % 2 == 0 else ["GG.", ".Gh"], K, o, spiegel)
	if _punt.has("teken"): _rij(img, z, "teken", [".WWW.", "WWWWW", ".WWW."] if not pont else [".yy.", "yyyY", ".YY."], K, o, spiegel)
	if _punt.has("sluiting"): _rij(img, z, "sluiting", ["yy", "YY"], K, o, spiegel)
	if _punt.has("zegel"): _rij(img, z, "zegel", ["rr", "rr"], K, o, spiegel)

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
