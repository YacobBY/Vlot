# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## NEUSHOORN, voor alle spellen: balletleraar. Groot, rond en zwaar, en hij staat altijd op de punten van zijn roze balletschoenen. Een tutu om zijn middel, een klein strikje om zijn hoorn, en zijn kin omhoog:
## zo hoort het. Alleen als hij sip is staat hij gewoon plat op zijn voeten.
##   danst (A en B)   A: op een teen, zijn andere been recht naar achteren; B: een draai, met zijn armen in een ring boven zijn hoofd
##   telt (A en B)    hij geeft les: zijn arm gaat op en neer op de maat, en een, en twee
## Waar alles is staat in STIL en DOE: armen vanaf zijn schouders, voeten vanaf het voetpunt (de punt van zijn schoen). Zitten doet hij met zijn benen wijd, zoals een danser.
## Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const NAGEL := Color("#EFE6F0")
const HOORN := Color("#F8EBCF")
const HOORN_D := Color("#E0C9A0")
const TUTU := Color("#F6B4C6")
const TUTU_L := Color("#FCDCE4")
const STRIK := Color("#DE5A7C")
const SCHOEN := Color("#F29DB4")
const LINT := Color("#F8C6D3")

## op: van de vloer; heup en borst: [vooruit, omhoog, opzij] erbij; kop: erbij; knik (+ = snuit omlaag), draai (+ = naar je toe) en scheef; oor: hoe ver ze opzij hangen;
## e0 h0 en e1 h1: elleboog en hand, vanaf de schouder (0 = ver, 1 = dichtbij; opzij is naar buiten); v0 en v1: de punt van zijn schoenen; k0 en k1: erbij aan zijn knie; plat: hij staat gewoon op zijn voeten;
## tu: [knik, scheef] van de tutu; staart: [achteruit, omhoog, opzij].
const STIL := {"op": 0.0, "heup": [0.0, 0.0, 0.0], "borst": [0.0, 0.0, 0.0], "kop": [0.0, 0.0, 0.0], "knik": -0.02, "draai": 0.0, "scheef": 0.05, "oor": 0.35,
	"e0": [1.6, -2.4, 4.8], "h0": [3.4, 1.4, 9.6], "e1": [2.6, -5.2, 3.8], "h1": [7.8, -6.6, 1.0], "v0": [2.6, 0.0, -3.4], "v1": [0.6, 0.0, 3.4], "k0": [0.0, 0.0, 0.0], "k1": [0.0, 0.0, 0.0],
	"plat": false, "tu": [0.0, 0.0], "staart": [-3.0, 0.6, 1.0], "stand": "op", "wijst": [0.0, 0.0]}
const DOE := {
	"kijk": {"kop": [-0.6, 0.6, 0.6], "knik": -0.10, "draai": -0.44, "scheef": -0.10, "oor": 0.15},
	"praatA": {"kop": [0.2, 0.5, 0.0], "knik": -0.12, "oor": 0.15, "h1": [8.0, -4.4, 2.6]}, "praatB": {"kop": [0.2, -0.3, 0.0], "knik": 0.06},
	"blijA": {"op": 0.0, "kop": [0.0, 0.5, 0.6], "knik": -0.10, "scheef": 0.16, "oor": 0.1, "e0": [1.0, 2.2, 4.4], "h0": [2.0, 8.6, 5.4], "e1": [1.6, 1.0, 5.0], "h1": [3.4, 7.0, 7.4], "staart": [-3.0, 2.4, 1.6]},
	"blijB": {"op": 2.4, "kop": [0.0, 0.4, -0.4], "knik": -0.08, "scheef": -0.08, "oor": 0.3, "e0": [1.0, 1.0, 5.0], "h0": [2.4, 6.0, 8.2], "e1": [1.6, 2.0, 4.6], "h1": [3.0, 8.8, 5.2], "v0": [0.2, 0.6, -2.0], "v1": [1.6, 0.0, 1.8], "tu": [0.0, 0.10], "staart": [-3.0, 3.0, -1.4]},
	"juichA": {"op": 7.0, "borst": [0.4, 0.4, 0.0], "kop": [0.2, 0.8, 0.0], "knik": -0.16, "scheef": 0.0, "oor": 0.05, "e0": [1.0, 3.0, 4.6], "h0": [1.6, 9.6, 6.4], "e1": [1.0, 2.6, 5.0], "h1": [2.0, 9.0, 7.6], "v0": [13.0, 5.6, -3.2], "v1": [-13.4, 5.0, 3.0], "k0": [0.6, 2.4, 0.0], "k1": [-0.6, 1.8, 0.0], "wijst": [1.2, -1.2], "staart": [-3.0, 3.6, 0.6]},
	"juichB": {"heup": [0.0, -1.6, 0.0], "kop": [0.2, 0.2, 0.0], "knik": -0.10, "scheef": 0.08, "oor": 0.2, "e0": [1.2, 0.8, 5.0], "h0": [2.4, 5.4, 9.4], "e1": [1.6, 0.4, 5.4], "h1": [3.6, 4.4, 9.4], "v0": [0.0, 0.0, -4.4], "v1": [2.2, 0.0, 4.4], "k0": [1.0, 0.0, -1.4], "k1": [1.0, 0.0, 1.4], "staart": [-3.0, 2.0, 1.0]},
	"schrikA": {"op": 3.6, "borst": [-0.8, 0.6, 0.0], "kop": [-1.4, 1.2, 0.0], "knik": -0.16, "scheef": -0.05, "oor": -0.05, "e0": [0.6, 1.0, 5.2], "h0": [3.0, 6.6, 8.4], "e1": [1.0, 0.6, 5.4], "h1": [4.4, 6.0, 8.0], "v0": [-1.4, 0.0, -2.0], "v1": [3.6, 1.0, 2.0], "k1": [1.6, 1.0, 0.0], "tu": [-0.12, 0.0], "staart": [-2.6, 3.8, 0.0]},
	"schrikB": {"borst": [-0.6, 0.2, 0.0], "kop": [-1.0, 0.6, 0.0], "knik": -0.10, "scheef": -0.05, "oor": 0.05, "e0": [0.8, -1.0, 5.2], "h0": [4.0, 4.0, 8.0], "e1": [1.2, -1.4, 5.4], "h1": [5.2, 3.4, 7.4], "v0": [-0.6, 0.0, -2.6], "v1": [1.8, 0.0, 2.4], "staart": [-2.8, 3.0, 0.4]},
	"sip": {"plat": true, "heup": [0.0, -3.4, 0.0], "borst": [0.8, -1.0, 0.0], "kop": [2.0, -3.0, 0.0], "knik": 0.36, "scheef": 0.06, "oor": 0.95, "e0": [1.0, -4.6, 1.8], "h0": [2.6, -9.4, 1.8], "e1": [1.0, -4.6, 2.0], "h1": [2.8, -9.4, 1.6], "v0": [1.6, 0.0, -3.0], "v1": [2.6, 0.0, 3.2], "tu": [0.10, 0.0], "staart": [-2.2, -2.6, 0.4]},
	"wijs": {"kop": [0.0, 0.4, 0.4], "knik": -0.06, "scheef": 0.10, "oor": 0.15, "e0": [6.0, 0.4, 2.6], "h0": [13.4, 2.4, 2.0], "e1": [0.0, -4.0, 4.8], "h1": [1.4, -7.8, 6.6]},
	"wuifA": {"kop": [-0.2, 0.3, 0.6], "scheef": 0.14, "oor": 0.15, "e0": [2.0, 1.4, 5.4], "h0": [3.0, 9.0, 6.0]}, "wuifB": {"kop": [-0.2, 0.3, 0.6], "scheef": 0.02, "oor": 0.3, "e0": [2.0, 1.0, 5.4], "h0": [4.4, 7.6, 10.0]},
	"loopA": {"op": 0.0, "kop": [0.4, -0.1, 0.0], "borst": [0.3, 0.0, 0.0], "v0": [5.4, 0.0, -1.6], "v1": [-3.2, 1.0, 1.6], "tu": [0.0, 0.08], "scheef": 0.09, "h0": [3.0, 0.8, 9.8], "staart": [-3.0, 0.4, 1.8]},
	"loopM": {"op": 0.3, "kop": [0.2, 0.6, 0.0], "v0": [1.8, 0.0, -1.8], "v1": [1.0, 1.6, 1.8], "k1": [1.4, 0.8, 0.0], "h0": [3.4, 1.8, 9.4], "staart": [-3.0, 1.0, 0.2]},
	"loopB": {"op": 0.0, "kop": [0.4, -0.1, 0.0], "borst": [0.3, 0.0, 0.0], "v0": [-3.2, 1.0, -1.6], "v1": [5.4, 0.0, 1.6], "tu": [0.0, -0.08], "scheef": 0.01, "h0": [3.0, 2.0, 9.6], "staart": [-3.0, 0.4, -1.2]},
	"hap1": {"heup": [-0.8, -1.4, 0.0], "borst": [3.2, -2.6, 0.0], "kop": [4.4, -6.4, 0.0], "knik": 0.44, "scheef": 0.0, "oor": 0.4, "e0": [0.0, -2.0, 5.4], "h0": [-2.0, 0.6, 9.4], "e1": [0.0, -2.0, 5.4], "h1": [-2.0, 0.6, 9.4], "tu": [0.16, 0.0], "staart": [-3.0, 2.4, 0.0]},
	"hap2": {"heup": [-1.0, -1.8, 0.0], "borst": [3.8, -3.6, 0.0], "kop": [5.0, -8.8, 0.0], "knik": 0.56, "scheef": 0.04, "oor": 0.5, "e0": [0.0, -2.0, 5.4], "h0": [-2.4, 1.6, 9.0], "e1": [0.0, -2.0, 5.4], "h1": [-2.4, 1.6, 9.0], "tu": [0.20, 0.0], "staart": [-3.0, 3.0, 0.4]},
	"zit": {"stand": "zit", "h1": [6.8, -5.4, 2.0], "e0": [2.6, -5.2, 3.8], "h0": [6.8, -5.4, 2.0], "knik": 0.0}, "slaaptA": {"stand": "zit", "knik": 0.40, "kop": [1.6, -2.4, 0.0], "scheef": 0.10, "oor": 0.8, "e0": [2.4, -5.4, 3.0], "h0": [6.6, -6.4, 0.4], "e1": [2.4, -5.4, 3.0], "h1": [7.0, -6.8, 0.4]},
	"slaaptB": {"stand": "zit", "adem": 0.5, "knik": 0.44, "kop": [1.7, -2.9, 0.0], "scheef": 0.10, "oor": 0.85, "e0": [2.4, -5.4, 3.2], "h0": [6.8, -6.4, 0.6], "e1": [2.4, -5.4, 3.2], "h1": [7.2, -6.8, 0.6]},
	"danstA": {"heup": [0.0, 1.0, 0.0], "borst": [2.8, -0.8, 0.0], "kop": [1.2, 0.2, 0.0], "knik": -0.18, "scheef": 0.0, "oor": 0.2, "e0": [6.0, 2.6, 1.4], "h0": [12.6, 7.0, 0.6], "e1": [5.4, -2.6, 2.0], "h1": [12.4, -3.4, 1.4], "v0": [1.0, 0.0, -0.6], "v1": [-18.0, 27.0, 2.6], "k1": [-1.0, 2.0, 0.0], "wijst": [0.0, -1.0], "tu": [0.42, 0.0], "staart": [-2.0, 3.4, -2.4]},
	"danstB": {"heup": [0.0, 1.2, 0.0], "kop": [0.0, -0.6, 0.0], "knik": 0.02, "draai": -0.10, "scheef": 0.10, "oor": 0.2, "e0": [0.6, 5.0, 6.8], "h0": [1.6, 17.0, 5.0], "e1": [0.2, 6.4, 7.8], "h1": [0.6, 18.0, 6.2], "v0": [0.8, 0.0, -0.4], "v1": [3.4, 10.4, 1.2], "k1": [6.8, 2.6, 7.0], "wijst": [0.0, 0.3], "tu": [0.0, 0.12], "staart": [-3.0, 2.0, 2.0]},
	"teltA": {"kop": [0.0, 0.4, 0.2], "knik": -0.08, "scheef": 0.08, "oor": 0.15, "e1": [3.6, -1.6, 4.6], "h1": [8.6, 4.6, 5.4]}, "teltB": {"kop": [0.3, -0.4, 0.0], "knik": 0.10, "scheef": -0.02, "oor": 0.35, "e1": [3.8, -3.8, 4.4], "h1": [9.6, -2.8, 5.2]},
}

func _init(_pak := "") -> void:
	groot = 0.97
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#A9A3BC"), "d": Color("#857E9C"), "e": Color("#E9A9B4"), "l": Color("#DCD4E0"), "t": NAGEL},
		"loop": [1.2, 0.26, 2.6],
		"staat": "twee",
		"plek": "hotelhal",
		"eigen": {"danstA": {"oog": 1, "mond": 1}, "danstB": {"oog": 1, "mond": 1}, "teltA": {"oog": 0, "mond": 3}, "teltB": {"oog": 0, "mond": 1}},
		"ook": {"danst": "danstA", "telt": "teltA"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het hele dier

const ACHTER := -1.6
static func _v3(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])

func model() -> void:
	var s := doet
	var zit: bool = s["stand"] == "zit"
	var adem: float = s.get("adem", 0.0)
	var heup := Vector3(-0.6 + ACHTER, (18.8 if not zit else 6.0) + float(s["op"]), 0) + _v3(s["heup"])
	var borst := heup + Vector3(1.0, 9.0 + adem, 0) + _v3(s["borst"])
	var kop := borst + Vector3(2.4, 10.0, 0) + _v3(s["kop"])
	if achter: kop += Vector3(-0.8, 0, 0)
	_romp(heup, borst, adem)
	_tutu(heup, s)
	for i in 2: _been(i, heup, s, zit)
	for i in 2: _arm(i, borst, s)
	_staart(heup, s)
	_kop(_stelsel(kop, s["knik"], (0.70 if not achter else -0.34) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = Transform3D.IDENTITY
	_wijs("rug", borst + Vector3(-5.0, 2.0, 0))
	_ruim.assign([Vector3(-14, 40, 0), Vector3(14, 0, 0)])

func _romp(heup: Vector3, borst: Vector3, adem: float) -> void:
	_T = Transform3D.IDENTITY
	var k: Color = C["b"]
	_bol(heup + Vector3(0, 1.6, 0), Vector3(7.0 + adem * 0.4, 6.0, 7.2 + adem * 0.4), k, "lijf")
	_bol(borst + Vector3(-0.2, -0.6, 0), Vector3(6.6, 6.8, 7.0), k, "lijf", 3.0)
	_staf(borst + Vector3(0.6, 2.0, 0), borst + Vector3(2.0, 7.0, 0), 5.0, 4.6, k, "lijf", 2.5)          # een dikke nek
	_kleur(borst + Vector3(5.2, -2.2, 0), Vector3(3.4, 7.4, 4.6), C["l"], "lijf")                       # een lichte buik
	for y: float in [3.6, 5.8]: _kleur(borst + Vector3(1.4, y, 0), Vector3(9.0, 0.42, 9.0), C["d"].lerp(k, 0.4), "lijf")      # plooien in zijn nek

## De tutu: twee lagen, met een golvende rand.
func _tutu(heup: Vector3, s: Dictionary) -> void:
	var tu: Array = s["tu"]
	var t := Transform3D(Basis(Vector3.BACK, -float(tu[0])) * Basis(Vector3.RIGHT, float(tu[1])), heup + Vector3(0, 1.2, 0))
	_T = t
	_bus(Vector3(0, -0.5, 0), 0.55, 9.8, 7.4, TUTU_L, "tutu0", 0.5)
	for i in 11:
		var h := TAU * i / 11.0
		_bol(Vector3(cos(h) * 9.6, -0.9 + 0.55 * (i % 2), sin(h) * 9.6), Vector3(2.5, 0.85, 2.5), TUTU_L, "tutu0", 0.5)
	_bus(Vector3(0, 0.9, 0), 0.7, 8.4, 7.2, TUTU, "tutu1", 0.5)
	for i in 9:
		var h := TAU * (i + 0.4) / 9.0
		_bol(Vector3(cos(h) * 8.0, 0.7 + 0.5 * (i % 2), sin(h) * 8.0), Vector3(2.4, 0.8, 2.4), TUTU, "tutu1", 0.5)
	_bus(Vector3(0.1, 2.3, 0), 0.9, 7.5, 7.2, STRIK, "band", 0.6)
	_T = Transform3D.IDENTITY

## Dikke benen die naar onderen toe heel smal worden, op de punt van een schoen met kruislinten.
func _been(i: int, heup: Vector3, s: Dictionary, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var g := "been%d" % i
	var k: Color = C["b"]
	if zit:                                       # met zijn benen wijd, en zijn tenen gestrekt
		var voet_ := Vector3(9.4, 1.9, kant * 9.4) + Vector3(ACHTER, 0, 0)
		var van_ := heup + Vector3(1.0, -2.6, kant * 4.0)
		_staf(van_, van_.lerp(voet_, 0.55), 3.5, 2.5, k, g)
		_staf(van_.lerp(voet_, 0.5), voet_, 2.5, 1.9, k, g, 0.4)
		_schoen(voet_, (voet_ - van_).normalized(), g, van_)
		return
	var punt := _v3(s["v%d" % i]) + Vector3(ACHTER, float(s["op"]), 0)
	var van := heup + Vector3(-0.2, -1.6, kant * 3.4)
	var w: float = s["wijst"][i]
	var r := Vector3(0.22, -1, kant * 0.05).normalized()                 # waar zijn tenen heen wijzen
	if s["plat"]: r = Vector3(1, -0.1, kant * 0.35).normalized()
	elif w != 0.0: r = (punt - van).normalized()
	var enkel := punt - r * 4.6 if not s["plat"] else punt + Vector3(0, 2.6, 0)
	var knie := van.lerp(enkel, 0.5) + _v3(s["k%d" % i]) + (Vector3(0.9, 0, kant * 0.3) if not s["plat"] else Vector3(0.6, 0, kant * 0.4))
	_staf(van, knie, 4.0, 2.7, k, g)
	_staf(knie, enkel, 2.7, 1.75, k, g, 0.5)
	_schoen(enkel, r, g, knie)

func _schoen(enkel: Vector3, r: Vector3, _g: String, knie: Vector3) -> void:
	var g := "schoen%d" % int(signf(knie.z + 0.001) * 1.0 + 1.0)
	var been := (enkel - knie).normalized()
	_staf(enkel - been * 0.2, enkel + r * 2.4, 1.95, 1.75, SCHOEN, g)
	_staf(enkel + r * 2.0, enkel + r * 4.0, 1.7, 1.0, SCHOEN, g, 0.5)
	_kleur(enkel + r * 4.2, Vector3.ONE * 1.25, LINT, g)
	# kruislinten om zijn enkel
	var b := _vlak(-been, Vector3(0, 0, 1) if absf(been.z) < 0.8 else Vector3(0, 1, 0))
	for q: Array in [[1.7, 0.34], [1.7, -0.34], [4.0, 0.30], [4.0, -0.30]]:
		_vlek.append([Transform3D(b * Basis(Vector3(0, 1, 0), q[1]) * Basis(Vector3(0, 0, 1), q[1]), enkel - been * q[0]).affine_inverse(), Vector3(0.50, 6, 6), LINT, _g])

## Een arm die nooit zomaar hangt: schouder, elleboog, pols, en drie nagels.
func _arm(i: int, borst: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var g := "arm%d" % i
	var k: Color = C["b"]
	var sch := borst + Vector3(0.4, 1.6, kant * 5.4)
	var e := _v3(s["e%d" % i])
	var h := _v3(s["h%d" % i])
	var el := sch + Vector3(e.x, e.y, e.z * kant)
	var ha := sch + Vector3(h.x, h.y, h.z * kant)
	_staf(sch, el, 2.9, 2.2, k, g)
	_staf(el, ha, 2.2, 1.7, k, g, 0.5)
	var r := (ha - el).normalized()
	_bol(ha + r * 0.6, Vector3(1.9, 1.8, 1.9), k, g, 0.5)
	var b := _vlak(r, Vector3(0, 1, 0) if absf(r.y) < 0.8 else Vector3(1, 0, 0))
	for n in 3:
		var w := TAU * n / 3.0 + 0.5
		_kleur(ha + r * 2.0 + (b.y * cos(w) + b.z * sin(w)) * 1.0, Vector3.ONE * 0.95, NAGEL, g)
	if i == 1: _wijs("hand", ha + r * 2.0)

func _staart(heup: Vector3, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var van := heup + Vector3(-6.2, 3.6, 0)
	var q := _v3(s["staart"])
	if s["stand"] == "zit": q = Vector3(-2.6, 1.0, 1.0)
	var mid := van + Vector3(q.x * 0.8, q.y * 0.4 + 0.8, q.z * 0.5)
	var naar := van + q + Vector3(-1.4, -0.4, 0)
	_staf(van, mid, 1.0, 0.8, C["b"], "staart")
	_staf(mid, naar, 0.8, 0.65, C["b"], "staart", 0.3)
	_bol(naar + (naar - mid).normalized() * 0.8, Vector3(1.3, 1.3, 1.3), C["d"], "kwast")

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var k: Color = C["b"]
	var open: float = {1: 1.0, 3: 1.8, 4: 1.2}.get(int(p["mond"]), 0.0)
	_bol(Vector3(0, 0.4, 0), Vector3(5.8, 5.6, 6.0), k, "kop")
	_staf(Vector3(1.8, -0.6, 0), Vector3(7.0, -2.4, 0), 5.0, 4.1, k, "kop", 2.0)
	_bol(Vector3(8.6, -3.2, 0), Vector3(3.4, 3.7, 4.9), k, "kop", 1.0)
	_bol(Vector3(7.4, -6.2 - open, 0), Vector3(3.5, 2.0, 3.9), C["l"], "kop", 0.8)
	_kleur(Vector3(8.6, -6.4, 0), Vector3(5.0, 2.3, 5.6), C["l"], "kop")
	# zijn grote hoorn, een beetje krom
	var weg := [Vector3(8.8, 0.0, 0), Vector3(10.4, 4.6, 0), Vector3(11.0, 9.4, 0), Vector3(10.2, 15.0, 0)]
	var dik := [2.6, 2.05, 1.4, 0.45]
	for i in 3: _staf(weg[i], weg[i + 1], dik[i], dik[i + 1], HOORN, "hoorn", 0.4)
	for y: float in [5.4, 7.6, 9.8]: _kleur(Vector3(10.6, y, 0), Vector3(4, 0.36, 4), HOORN_D, "hoorn", Vector3(0, 0, -0.12))
	_strik()
	for kant: float in [-1.0, 1.0]: _oor(kant, s)
	_wijs("oog_ver", Vector3(4.6, 1.7, -4.3))
	_wijs("oog", Vector3(4.4, 1.7, 4.5))
	_wijs("neus", Vector3(11.7, -2.9, 0))
	_wijs("bek", Vector3(10.7, -6.2 - open * 0.3, 0))
	_wijs("wang", Vector3(4.0, -1.8, 5.0))
	_wijs("wang_ver", Vector3(4.8, -1.8, -4.6))
	_wijs("hoorn", Vector3(10.2, 15.4, 0))

## Het strikje om zijn hoorn.
func _strik() -> void:
	var opzij := (_T.basis.inverse() * (Vector3(1, 0, -1) if not achter else Vector3(1, 0, 1))).normalized()
	var op := (_T.basis.inverse() * Vector3.UP).normalized()
	var naar := (_T.basis.inverse() * (Vector3(1, 0, 1) if not achter else Vector3(-1, 0, 1))).normalized()      # naar wie kijkt
	_bus(Vector3(9.9, 2.5, 0), 0.8, 2.75, 2.6, STRIK, "strikband", 0.4)
	var m := Vector3(9.9, 2.4, 0) + naar * 2.3
	for kant: float in [-1.0, 1.0]: _blad(m + opzij * kant * 2.0 + op * 0.2, opzij * kant + op * 0.22, op, Vector3(1.85, 1.45, 0.8), STRIK, "strik", 0.2)
	_bol(m + naar * 0.5, Vector3.ONE * 0.9, TUTU, "knoop")

## Kleine oren als trechtertjes.
func _oor(kant: float, s: Dictionary) -> void:
	var g := "oor%d" % kant
	var af: float = s["oor"]
	var w := Vector3(-0.10, 1.0 - af * 0.9, kant * (0.35 + af)).normalized()
	var voet := Vector3(-1.8, 4.2, kant * 3.9)
	var dwars := w.cross(_T.basis.inverse() * (Vector3(-1, 0.8, 1) if achter else Vector3(1, 0.8, 1)))
	_blad(voet + w * 1.9, w, dwars, Vector3(2.9, 1.75, 1.3), C["b"], g, 0.0)
	if achter: return
	var b := _vlak(w, dwars)
	var plat := b.z if (_T.basis * b.z).dot(Vector3.ONE) > 0.0 else -b.z
	_vlek.append([(_T * Transform3D(b, voet + w * 2.1 + plat * 1.2)).affine_inverse(), Vector3(1.6, 0.85, 1.5), C["e"], g])

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

## [dichtbij, ver]. D = ooglid: hij kijkt een beetje langs zijn neus naar beneden.
const OOG := {
	0: [["DDDDD", "XXXXX", "XXooX", "XXooX", "XXXXX", ".XXX."], ["DDDD", "XXXX", "XXoX", "XXoX", "XXXX", ".XX."]],
	9: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["DDDDD", "DDDDD", "XXXXX", "XXooX", ".XXX."], ["DDDD", "DDDD", "XXXX", "XXoX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["DDDDD", "DDDDD", "XXooX", "XXXXX", ".XXX."], ["DDDD", "DDDD", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const MOND_RIJ := {0: ["l.....l", ".lllll."], 1: ["lmmmmml", ".mtttm.", "..mmm.."], 2: [".lllll.", "l.....l"], 3: [".mmmmm.", "mmmmmmm", "mmtttmm", ".mtttm."], 4: [".mmm.", "mmmmm", "mtttm", ".mmm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#3E3446"), "o": Color.WHITE, "w": Color("#FFFDF6"), "D": huid.darkened(0.18), "r": Color("#EBA0B2"), "N": Color("#6F6686"), "l": Color("#7C6F8C"), "m": MOND, "t": TONG}
	if oog == 0: oog = 9
	if oog != 4:
		_erop(img, z, "wang", [".rr.", "rrrr", ".rr."], K, o, spiegel)
		_erop(img, z, "wang_ver", ["rr", "rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog in [0, 9, -1, 2, 3]:                   # lange wimpers
		var y: int = {0: -1, 9: -1, -1: 0, 2: 0, 3: 1}[oog]
		_erop(img, z, "oog", ["X.", ".X"], K, o, spiegel, Vector2i(-3, y - 1))
		_erop(img, z, "oog", ["X"], K, o, spiegel, Vector2i(-4, y + 1))
		_erop(img, z, "oog_ver", ["X"], K, o, spiegel, Vector2i(2, y - 1))
	_erop(img, z, "neus", ["NN....NN", ".N....N."], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [1, 3, 4] else 0))

## {bek, rug, hoorn, hand}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "hoorn": [], "hand": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
