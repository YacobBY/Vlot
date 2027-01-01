# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## DAS, MAAR DAN ZONDER ZIJN D (Hup, het latere winterverhaal *Das is zijn d kwijt*): wat je voor *as* zet, dat is hij. Zeven dingen, elk met zijn witte gezicht, zijn twee donkere strepen en zijn ogen: `das@jas`, `das@tas`, `das@was`, `das@plas`,
## `das@glas`, `das@gras` en `das@pluis` (dat is *as*: een pluisje dat niest). Ze staan allemaal in dit bestand; de andere zes zetten alleen `ding`.
##   niest (A en B)     haaa, en tsjie
##   ijs, ijs_knipper   alleen bij de plas: hij is bevroren
## Ze bewegen door te rekken, in te zakken, scheef te gaan en te hupsen (STIL en DOE). De jas wijst en zwaait met zijn lege mouwen. Geen portret: dat is dat van Das. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij.
const GRIJS := Color("#A5A1B0")
const DONKER := Color("#565064")
const WIT_ := Color("#FBF6F0")
const GOUD := Color("#F4CB58")
const HOUT := Color("#B98A5E")
const WATER := Color("#9CC6DC")
const WATER_L := Color("#D2EAF2")
const IJS := Color("#CFE9F3")
const GLAS_ := Color("#E1F3F6")
const GLAS_D := Color("#B4DAE5")
const GROEN := Color("#7FB069")
const GROEN_D := Color("#5E9054")
const GROEN_L := Color("#A3CC7F")

var ding := "jas"

const STIL := {"op": 0.0, "sq": 1.0, "scheef": 0.0, "draai": 0.0, "knik": 0.0, "mouw": [], "mouwd": [], "ijs": 0}
const DOE := {
	"kijk": {"draai": -0.42, "sq": 1.02}, "praatA": {"sq": 1.06, "knik": -0.05}, "praatB": {"sq": 0.98},
	"blijA": {"scheef": 0.12, "sq": 1.05}, "blijB": {"scheef": -0.10, "op": 1.2, "sq": 1.03}, "juichA": {"op": 4.0, "sq": 1.12, "mouw": [0.1, 1.0, 0.5], "mouwd": [0.1, 1.0, 0.5]}, "juichB": {"sq": 0.90, "mouw": [0.2, 0.7, 0.9], "mouwd": [0.2, 0.7, 0.9]},
	"schrikA": {"op": 1.8, "sq": 1.15, "knik": -0.10, "mouw": [0.4, 0.5, 0.9], "mouwd": [0.4, 0.5, 0.9]}, "schrikB": {"sq": 1.05, "knik": -0.06}, "sip": {"sq": 0.89, "knik": 0.14, "scheef": 0.05},
	"wijs": {"scheef": -0.10, "draai": -0.10, "mouw": [0.5, 0.25, 1.0]}, "wuifA": {"scheef": 0.13, "mouw": [0.1, 1.0, 0.6]}, "wuifB": {"scheef": -0.07, "mouw": [0.1, 0.6, 1.0]},
	"zit": {"sq": 0.93}, "loopA": {"scheef": 0.10, "op": 0.3}, "loopM": {"op": 1.8, "sq": 1.07}, "loopB": {"scheef": -0.10, "op": 0.3}, "hap1": {"knik": 0.18, "sq": 0.97}, "hap2": {"knik": 0.28, "sq": 0.93},
	"slaaptA": {"sq": 0.90, "scheef": 0.10}, "slaaptB": {"sq": 0.95, "scheef": 0.10}, "niestA": {"sq": 1.14, "knik": -0.18}, "niestB": {"sq": 0.84, "knik": 0.26, "op": 1.0}, "ijs": {"ijs": 1}, "ijs_knipper": {"ijs": 1},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": GRIJS, "d": DONKER, "e": GRIJS, "l": WIT_},
		"loop": [0.7, 0.24, 2.4], "staat": "twee", "plek": "dashal",
		"eigen": {"niestA": {"oog": 3, "mond": 3}, "niestB": {"oog": 1, "mond": 3}}, "ook": {"niest": "niestA"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het ding

var _h := 1.0                      ## hoogte
var _w := 1.0                      ## breedte: wat je rekt wordt smaller

func q(x: float, y: float, z: float) -> Vector3: return Vector3(x * _w, y * _h, z * _w)
func maat(x: float, y: float, z: float) -> Vector3: return Vector3(x * _w, y * _h, z * _w)

func model() -> void:
	var s := doet
	_h = s["sq"]
	_w = 1.0 / sqrt(_h)
	var t := _stelsel(Vector3(0, float(s["op"]), 0), s["knik"], (0.60 if not achter else -0.44) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"])
	_T = t
	call("_" + ding, s)
	_T = t
	_wijs("rug", q(-2.0, 10.0, 0))
	_T = Transform3D.IDENTITY
	_ruim.append(Vector3(0, 22.0, 0))

## Zijn gezicht op de voorkant: wit, met een donkere streep door elk oog. m = het midden, b = halve breedte, h = halve hoogte; de streep loopt `lang` ver naar onderen en boven door.
func _snoet(m: Vector3, b: float, h: float, lang: float, g := "kop", diep := 2.2, oog := 0.50) -> void:
	_kleur(m, maat(diep, h, b), WIT_, g)
	for kant: float in [-1.0, 1.0]: _kleur(m + q(0.1, 0.0, kant * b * oog), maat(diep, lang, b * 0.27), DONKER, g)
	_gezichtspunten(m, b, h, oog)

func _gezichtspunten(m: Vector3, b: float, h: float, oog: float) -> void:
	_wijs("kop", m)
	_wijs("oog", m + q(0.9, h * 0.10, b * oog))
	_wijs("oog_ver", m + q(0.9, h * 0.10, -b * oog))
	_wijs("neus", m + q(1.0, -h * 0.34, 0))
	_wijs("bek", m + q(1.0, -h * 0.66, 0))

func _oortje(m: Vector3, kant: float, r := 1.9) -> void:
	_bol(m, maat(1.1, r, r), WIT_, "oor%d" % kant)
	_kleur(m + q(0.9, -0.2, 0), maat(1.3, r * 0.68, r * 0.68), DONKER, "oor%d" % kant)

## Een jas die vanzelf blijft staan, met een kraag als oren en lege mouwen.
func _jas(s: Dictionary) -> void:
	_bol(q(0, 9.6, 0), maat(3.0, 7.0, 5.3), GRIJS, "kop")
	_bol(q(0, 4.2, 0), maat(3.5, 4.2, 6.2), GRIJS, "kop", 2.0)
	_kleur(q(3.0, 4.0, 0), maat(2.4, 7.0, 1.0), WIT_, "kop")
	_snoet(q(2.5, 11.6, 0), 4.6, 4.0, 14.0)
	_kleur(q(0, 0.6, 0), maat(9, 0.8, 9), DONKER, "kop")
	for kant: float in [-1.0, 1.0]:
		_blad(q(1.4, 16.4, kant * 2.9), Vector3(0.1, 0.55, kant * 0.9), Vector3(0.2, 1, -kant * 0.5), Vector3(2.5, 1.6, 0.8), WIT_, "kraag%d" % kant)
		_kleur(q(2.0, 16.4, kant * 3.2), Vector3(1.0, 1.0, 1.4), DONKER, "kraag%d" % kant)
		var w: Array = s["mouw"] if (kant < 0.0) != achter else s["mouwd"]
		var van := q(0, 13.4, kant * 4.6)
		var naar := q(0.8, 6.4, kant * 8.0) if w.is_empty() else van + Vector3(w[0], w[1], float(w[2]) * kant).normalized() * 7.6
		_staf(van, naar, 2.1, 1.9, GRIJS, "mouw%d" % kant)
		_kleur(naar, Vector3.ONE * 2.2, WIT_, "mouw%d" % kant)
		_bol(naar + (naar - van).normalized() * 1.2, Vector3.ONE * 1.25, DONKER, "mouwgat%d" % kant)
	for y: float in [5.6, 2.6]: _bol(q(3.7, y, 0), Vector3.ONE * 0.78, GOUD, "knoop%d" % int(y))

func _tas(_s: Dictionary) -> void:
	_doos(q(0, 5.6, 0), maat(2.9, 5.0, 6.2), GRIJS, "kop", 2.0)
	_bol(q(0, 4.4, 0), maat(3.9, 4.4, 7.0), GRIJS, "kop", 1.6)
	_snoet(q(3.2, 5.8, 0), 5.0, 4.0, 9.0, "kop", 2.6)
	var was := q(0, 10.0, -3.6)
	for i in 10:                                                                                            # het hengsel
		var a := PI * (i + 1) / 10.0
		var nu := q(0, 10.0 + sin(a) * 5.6, -cos(a) * 3.6)
		_staf(was, nu, 0.85, 0.85, DONKER, "hengsel")
		was = nu
	for kant: float in [-1.0, 1.0]: _oortje(q(0.2, 11.0, kant * 5.4), kant)
	_bol(q(3.2, 10.0, 0), Vector3(0.9, 0.9, 1.1), GOUD, "slotje")

## De was: een laken aan een lijn tussen twee stokken.
func _was(_s: Dictionary) -> void:
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(0, 0.6, kant * 9.4), Vector3(0, 18.6, kant * 9.4), 0.72, 0.60, HOUT, "stok%d" % kant)
		_staf(Vector3(0, 18.0, kant * 9.4), q(0, 16.8, kant * 5.6), 0.34, 0.34, DONKER, "lijn")
	_staf(q(0, 16.8, -5.6), q(0, 16.8, 5.6), 0.34, 0.34, DONKER, "lijn")
	_doos(q(0, 10.2, 0), maat(0.9, 6.4, 6.4), WIT_, "kop", 0.5)
	for i in 3: _bol(q(0.3 if i % 2 else -0.3, 4.0, (i - 1) * 4.2), maat(1.2, 1.5, 2.3), WIT_, "kop", 0.6)
	for kant: float in [-1.0, 1.0]: _kleur(q(0, 10.0, kant * 6.6), maat(3.0, 9.0, 1.3), GRIJS, "kop")
	_snoet(q(0.8, 11.6, 0), 4.8, 4.0, 14.0, "kop", 1.6)
	for kant: float in [-1.0, 1.0]: _staf(q(0.4, 15.4, kant * 4.2), q(0.4, 18.0, kant * 4.2), 0.66, 0.50, HOUT, "knijper%d" % kant)

## Een plas: zijn gezicht drijft erop. Plat op de grond, dus hier is omhoog van je af.
func _plas(s: Dictionary) -> void:
	var ijs: bool = int(s["ijs"]) == 1
	_T = Transform3D(Basis(Vector3.UP, (-PI / 4.0 if not achter else -PI * 0.75) + float(s["draai"]) * 0.4 + float(s["scheef"])), Vector3.ZERO)      # x wijst naar jou toe, z naar links
	var b := 1.0 / _h
	_bol(Vector3(0, 0.1, 0), Vector3(10.0 * b, 0.9, 9.6 * b), WATER if not ijs else IJS, "kop")
	for p_: Array in [[-3.0, 8.4, 3.2], [5.0, 7.4, 2.6], [1.0, -8.8, 3.4], [-6.4, -5.0, 3.0], [7.4, -3.6, 3.0]]: _bol(Vector3(float(p_[0]) * b, 0.1, float(p_[1]) * b), Vector3(float(p_[2]) * b, 0.8, float(p_[2]) * b), WATER if not ijs else IJS, "kop", 1.0)
	for kant: float in [-1.0, 1.0]:                                                                         # oortjes van water
		_kleur(Vector3(-6.4 * b, 0.9, kant * 4.4 * b), Vector3(2.6, 2.0, 1.7), WATER_L if not ijs else WIT_, "kop")
		_kleur(Vector3(-6.2 * b, 0.9, kant * 4.4 * b), Vector3(1.5, 2.0, 0.8), DONKER, "kop")
	_kleur(Vector3(-0.2, 0.9, 0), Vector3(6.6 * b, 2.0, 5.2 * b), WIT_ if ijs else Color("#EEF6F8"), "kop")
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(-0.8, 0.9, kant * 2.7 * b), Vector3(6.4 * b, 2.0, 1.35 * b), DONKER, "kop")
	_wijs("kop", Vector3(0, 1.0, 0))
	_wijs("oog", Vector3(-1.6, 1.0, 2.7 * b))
	_wijs("oog_ver", Vector3(-1.6, 1.0, -2.7 * b))
	_wijs("neus", Vector3(2.0, 1.0, 0))
	_wijs("bek", Vector3(4.2, 1.0, 0))
	if ijs: for i in 3: _staf(Vector3(3.0 - i * 4.0, 1.0, 7.4 - i * 0.6), Vector3(5.0 - i * 4.0, 1.0, 5.4 - i * 0.6), 0.26, 0.26, Color.WHITE, "glim")
	elif float(s["op"]) > 1.0:                                                                              # hij spat op
		for i in 7: _bol(Vector3(cos(i * 0.9) * 8.0, 2.0 + float(s["op"]) * (0.5 + 0.3 * (i % 3)), sin(i * 0.9) * 8.0), Vector3.ONE * 0.8, WATER, "spat")

func _glas(_s: Dictionary) -> void:
	_bus(q(0, 8.6, 0), 8.0 * _h, 4.9 * _w, 6.0 * _w, GLAS_, "kop", 0.6)
	_kleur(q(0, 1.4, 0), maat(9, 1.5, 9), GLAS_D, "kop")
	_kleur(q(0, 16.9, 0), maat(5.3, 1.0, 5.3), GLAS_D, "kop")
	for i in 20:                                                                                            # de rand
		var a := TAU * i / 20.0
		var b := TAU * (i + 1) / 20.0
		_staf(q(cos(a) * 6.0, 16.6, sin(a) * 6.0), q(cos(b) * 6.0, 16.6, sin(b) * 6.0), 0.46, 0.46, Color.WHITE, "rand")
	_snoet(q(4.6, 9.4, 0), 4.3, 4.6, 6.0, "kop", 2.6)
	_staf(q(3.2, 4.0, 4.5), q(3.5, 13.6, 4.8), 0.42, 0.42, Color.WHITE, "glim")
	_staf(q(3.4, 11.0, -4.9), q(3.5, 13.8, -5.0), 0.34, 0.34, Color.WHITE, "glim")
	_staf(q(-2.0, 16.9, -3.6), q(-4.0, 16.9, 1.0), 0.36, 0.36, Color.WHITE, "glim2")

## Een pol gras: de sprieten in het midden zijn wit en donker, en daar kijkt hij tussendoor.
func _gras(_s: Dictionary) -> void:
	_bol(q(0, 1.2, 0), maat(6.8, 2.2, 7.4), GROEN_D, "pol")
	for i in 34:
		var a := i * 2.399963
		var r := 1.0 + 5.6 * sqrt(i / 34.0)
		var v := Vector3(cos(a) * r * 0.9, 0.8, sin(a) * r)
		var l := 7.6 + fposmod(i * 1.73, 3.4) - r * 0.30
		_staf(q(v.x, v.y, v.z), q(v.x * 1.35 + 0.2, l, v.z * 1.38), 0.95, 0.24, [GROEN, GROEN_L, GROEN_D][i % 3], "gras%d" % (i % 4))
	for i in 11:                                                                                            # de voorste rij is zijn gezicht
		var z := (i - 5) * 0.92
		var k: Color = WIT_ if absf(z) < 1.1 or absf(z) > 3.5 else DONKER
		_staf(q(4.8 - z * z * 0.06, 0.8, z), q(5.6 - z * z * 0.09, 9.0 - absf(z) * 0.25 + (0.9 if i % 2 else 0.0), z * 1.12), 1.05, 0.34, k, "kop", 0.3)
	_gezichtspunten(q(5.2, 5.4, 0), 4.4, 3.6, 0.52)

## Een grijs pluisje: alles wat er van *das* over is zonder zijn d.
func _pluis(_s: Dictionary) -> void:
	_bol(q(0, 4.4, 0), maat(4.3, 3.9, 4.6), GRIJS, "kop")
	for i in 30:
		var y := 1.0 - 2.0 * (i + 0.5) / 30.0
		var r := sqrt(1.0 - y * y)
		var a := i * 2.399963
		var v := Vector3(cos(a) * r, y, sin(a) * r)
		if v.x > 0.55 and absf(v.y) < 0.75: continue                                                        # niet voor zijn gezicht
		_staf(q(v.x * 3.4, 4.4 + v.y * 3.0, v.z * 3.6), q(v.x * 5.6, maxf(4.4 + v.y * 5.2, 0.3), v.z * 6.0), 1.35, 0.24, GRIJS, "kop", 0.5)
	_snoet(q(3.0, 4.6, 0), 3.9, 3.1, 7.0, "kop", 2.4, 0.52)
	for kant: float in [-1.0, 1.0]: _oortje(q(0.2, 8.4, kant * 2.9), kant, 1.5)

# ------------------------------------------------------------------------------ in pixels

const OGEN := {
	0: [".rrrr.", "rXXXXr", "rXXooX", "rXXooX", "rXXXXr", ".rrrr."], -1: ["......", ".rrrr.", "rddddr", "rXXooX", "rXXXXr", ".rrrr."], 1: ["..cc..", ".c..c.", "c....c"], 2: ["......", ".rrrr.", "rddddr", "rXXooX", "rXXXXr", ".rrrr."],
	3: ["c....c", ".c..c.", "..cc.."], 4: [".wwww.", "wwwwww", "wwXXww", "wwXXww", "wwwwww", ".wwww."],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter and ding != "plas": return
	var K := {"X": Color("#2F2A33"), "o": Color.WHITE, "r": Color("#C9C2D0"), "c": WIT_, "w": Color.WHITE, "d": Color("#8A8496"), "N": Color("#3B3036"), "n": Color("#8C7B7F"), "l": Color("#7C5E60"), "m": Color("#8E4650"), "t": TONG}
	var oog := int(p["oog"]) if OGEN.has(int(p["oog"])) else 0
	for naam: String in ["oog_ver", "oog"]: _rij(img, z, naam, OGEN[oog], K, o, spiegel)
	_rij(img, z, "neus", [".NN.", "NnNN", ".NN."], K, o, spiegel)
	_rij(img, z, "bek", {1: ["l...l", ".lll."], 2: [".ll.", "l..l"], 3: [".mmm.", "mmmmm", ".ttt."], 4: [".mm.", "mmmm", ".mm."]}.get(int(p["mond"]), ["l..l", ".ll."]), K, o, spiegel)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var v := _naar(_punt.get(k, _punt["rug"]), 1 if achter else 0)
			uit[k].append([roundi(-v.x if rot >= 2 else v.x), roundi(v.y)])
	_kas = ["", {}]
	return uit
