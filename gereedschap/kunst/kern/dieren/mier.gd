# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## MIER, van het weggetje (Hup en Los). De kleinste van allemaal, en de baas. Roodbruin, met een groen hoedje, een gele koffer, en haar handen in haar zij. Een dikke bips van achteren, en twee voelsprieten die laten zien hoe ze zich voelt.
##   wijst (A en B)     doe("wijst"): eerst een vinger in de lucht, en dan heel beslist: DAAR
##   stampt (A en B)    ze stampt met haar voet: het duurt haar te lang
##   zit                ze zit op haar koffer (ze wacht op de bus)
##   mier@koffer        voor het spel een eigen dier, in hetzelfde vel: ze zit op haar koffer, en praat, knippert, kijkt, wijst, juicht en moppert daar (sip = armen over elkaar)
##   sjouw (A, M, B)    hetzelfde als lopen: ze heeft haar koffer altijd bij zich
## Zonder koffertje, met een eigen bestand en een eigen vel: mier@los (staat en loopt) en mier@zit (zit ergens op, zoals op haar grote koffer in slakkenhuis; (0, 0) = waar haar billen zijn).
## Haar voelsprieten zijn lijntjes van een beeldpunt, over de plaat heen (_teken): als vorm worden ze op deze maat worstjes.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is hier 0,84 kunstpixel. Alles wat een houding anders maakt staat in DOE.

const HOED := Color("#3F9A8C")
const BAND := Color("#F6DE95")
const KOFFER := Color("#EDB94F")
const KOFFER_D := Color("#A8693A")
const SPRIET := Color("#6B3023")

## op: van de vloer; heup: [vooruit, omhoog]; schuin: voorover; zij: opzij; kop: [vooruit, omhoog] vanaf rust; knik, draai (erbij) en scheef van de kop; ver en dicht: de armen, elk [elleboog x y z, hand x y z] vanaf de schouder, z = naar buiten;
## voetv en voetd: [vooruit, omhoog]; spriet: in beeldpunten vanaf haar hoed: [opzij, omhoog] van de knik, en dan van de punt; hoed: hoeveel hij losraakt; koffer: [vooruit, omhoog, opzij, scheef], of [] als hij er niet is; naar: hoe ver ze zich naar je toe draait.
const ZIJ := [-0.4, -1.5, 6.0, 1.2, -4.2, 1.9]          ## hand in de zij
const STIL := {"op": 0.0, "heup": [0.0, 6.2], "schuin": 0.02, "zij": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "ver": ZIJ, "dicht": ZIJ, "voetv": [0.4, 0.0], "voetd": [0.4, 0.0],
	"spriet": [5, 7, 9, 8], "hoed": 0.0, "koffer": [-3.6, 0.0, 10.2, 0.0], "stand": "op", "bips": 0.0, "naar": 0.62}
const DOE := {
	"kijk": {"kop": [0.0, 0.5], "draai": -0.34, "scheef": -0.10, "spriet": [4, 8, 8, 10]},
	"praatA": {"kop": [0.4, 0.5], "knik": -0.12, "ver": [1.6, -0.4, 3.4, 4.8, 1.0, 5.0], "spriet": [5, 7, 10, 7]},
	"praatB": {"kop": [0.2, -0.3], "knik": 0.05, "ver": [1.6, -1.2, 3.4, 5.0, -1.4, 4.6]},
	"blijA": {"knik": -0.10, "ver": [0.6, 0.0, 4.0, 1.6, 3.0, 6.8], "dicht": ZIJ, "scheef": 0.09, "spriet": [5, 7, 10, 9]},
	"blijB": {"op": 1.6, "knik": -0.12, "kop": [0.0, 0.5], "ver": [0.6, 0.4, 4.0, 1.4, 4.2, 6.4], "dicht": ZIJ, "scheef": -0.09, "spriet": [4, 8, 8, 11]},
	"juichA": {"op": 5.0, "knik": -0.18, "kop": [0.0, 0.6], "ver": [0.4, 1.0, 5.2, 0.8, 6.4, 8.8], "dicht": [0.2, 1.0, 5.4, 0.2, 6.6, 9.8], "voetv": [1.6, 0.6], "voetd": [-1.4, 0.0], "hoed": 2.6, "spriet": [6, 5, 11, 4], "bips": 0.3},
	"juichB": {"knik": -0.12, "ver": [0.6, 0.4, 5.0, 1.4, 4.6, 9.4], "dicht": [0.4, 0.4, 5.2, 0.8, 4.6, 10.4], "hoed": 0.5, "spriet": [5, 7, 10, 9]},
	"schrikA": {"op": 4.0, "schuin": -0.16, "kop": [-0.5, 0.8], "ver": [1.0, 0.0, 4.2, 2.0, 2.8, 6.4], "dicht": [0.8, 0.0, 4.4, 1.6, 2.8, 6.8], "voetv": [1.8, 0.6], "voetd": [0.2, 0.0], "hoed": 4.6, "spriet": [5, 5, 8, 9], "bips": 0.4},
	"schrikB": {"schuin": -0.12, "kop": [-0.5, 0.4], "ver": [1.8, -0.8, 2.6, 3.0, 1.0, 2.2], "dicht": [1.6, -0.8, 2.8, 2.8, 1.0, 2.4], "hoed": 1.8, "spriet": [4, 8, 6, 12]},
	"sip": {"schuin": 0.16, "kop": [0.6, -1.3], "knik": 0.22, "ver": [0.6, -2.2, 1.4, 1.2, -4.6, 1.0], "dicht": [0.4, -2.2, 1.6, 1.0, -4.6, 1.2], "spriet": [6, 4, 9, -3], "hoed": -0.3, "bips": -0.3},
	"wijs": {"naar": 0.36, "schuin": 0.10, "ver": [2.8, 0.0, 2.2, 7.4, 1.0, 2.2]},
	"wijstA": {"schuin": -0.08, "kop": [-0.2, 0.4], "knik": -0.10, "ver": [0.8, 0.8, 4.0, 1.4, 6.8, 5.4], "spriet": [4, 8, 7, 11], "voetv": [0.8, 1.6]},
	"wijstB": {"naar": 0.36, "schuin": 0.26, "kop": [0.6, -0.2], "knik": -0.02, "draai": -0.06, "ver": [3.8, 0.4, 2.0, 10.4, 1.4, 1.8], "spriet": [7, 5, 12, 2], "voetv": [3.8, 0.0], "voetd": [-2.0, 0.0], "bips": 0.3},
	"wuifA": {"ver": [0.6, 0.6, 4.0, 0.8, 4.8, 7.4], "scheef": 0.08},
	"wuifB": {"ver": [0.6, 0.6, 4.0, 3.4, 5.2, 4.8], "scheef": 0.03},
	"stamptA": {"voetv": [1.8, 2.6], "schuin": -0.04, "kop": [0.0, 0.3], "spriet": [5, 8, 8, 11]},
	"stamptB": {"voetv": [1.8, 0.0], "schuin": 0.05, "kop": [0.1, -0.4], "knik": 0.04, "spriet": [6, 6, 11, 5]},
	"loopA": {"naar": 0.26, "schuin": 0.14, "zij": 0.05, "voetv": [3.0, 0.9], "voetd": [-2.4, 0.2], "ver": [-1.0, -1.8, 2.2, -1.8, -3.6, 2.4], "dicht": [0.6, -2.0, 2.4, 1.2, -4.2, 3.2], "koffer": [1.0, 1.2, 6.0, -0.10], "spriet": [5, 6, 10, 6]},
	"loopM": {"naar": 0.26, "schuin": 0.12, "op": 0.8, "voetv": [0.6, 0.9], "voetd": [0.2, -0.7], "dicht": [0.2, -2.1, 2.4, 0.4, -4.4, 3.2], "koffer": [0.2, 1.0, 6.0, 0.0], "spriet": [5, 7, 9, 9]},
	"loopB": {"naar": 0.26, "schuin": 0.14, "zij": -0.05, "voetv": [-2.4, 0.2], "voetd": [3.0, 0.9], "ver": [1.4, -1.6, 2.2, 3.2, -2.6, 1.8], "dicht": [-0.4, -2.0, 2.4, -0.6, -4.2, 3.2], "koffer": [-0.8, 1.2, 6.0, 0.10], "spriet": [5, 6, 10, 6]},
	"hap1": {"naar": 0.20, "schuin": 0.62, "heup": [-1.0, 6.0], "kop": [0.8, -1.2], "knik": -0.02, "ver": [1.6, -1.4, 1.2, 3.4, -2.8, 0.6], "dicht": [1.6, -1.4, 1.4, 3.4, -2.8, 0.8], "spriet": [5, 6, 9, 3], "bips": 0.5},
	"hap2": {"naar": 0.20, "schuin": 0.78, "heup": [-1.2, 6.0], "kop": [0.8, -1.8], "knik": 0.10, "ver": [1.6, -1.2, 1.2, 3.8, -2.2, 0.6], "dicht": [1.6, -1.2, 1.4, 3.8, -2.2, 0.8], "spriet": [5, 6, 10, 4], "bips": 0.6},
	"zit": {"stand": "zit"}, "zit_knipper": {"stand": "zit"},
	"zit_praatA": {"stand": "zit", "kop": [0.4, 0.5], "knik": -0.12, "ver": [1.6, -0.4, 3.4, 4.8, 1.0, 5.0], "spriet": [5, 7, 10, 7]},
	"zit_praatB": {"stand": "zit", "kop": [0.2, -0.3], "knik": 0.05, "ver": [1.6, -1.2, 3.4, 5.0, -1.4, 4.6]},
	"zit_kijk": {"stand": "zit", "kop": [0.0, 0.5], "draai": -0.34, "scheef": -0.10, "spriet": [4, 8, 8, 10]},
	"zit_blijA": {"stand": "zit", "knik": -0.10, "ver": [0.6, 0.0, 4.0, 1.6, 3.0, 6.8], "scheef": 0.09, "spriet": [5, 7, 10, 9]},
	"zit_blijB": {"stand": "zit", "knik": -0.14, "kop": [0.0, 0.5], "ver": [0.4, 1.0, 5.2, 0.8, 6.4, 8.8], "dicht": [0.2, 1.0, 5.4, 0.2, 6.6, 9.8], "scheef": -0.09, "hoed": 1.0, "spriet": [4, 8, 8, 11]},
	"zit_schrik": {"stand": "zit", "schuin": -0.12, "kop": [-0.5, 0.8], "ver": [1.8, -0.8, 2.6, 3.0, 1.0, 2.2], "dicht": [1.6, -0.8, 2.8, 2.8, 1.0, 2.4], "hoed": 2.6, "spriet": [4, 8, 6, 12]},
	"zit_wijs": {"stand": "zit", "schuin": 0.12, "kop": [0.4, 0.0], "ver": [3.4, 0.2, 2.2, 9.0, 1.2, 2.0], "spriet": [6, 6, 11, 4]},
	"zit_boos": {"stand": "zit", "knik": 0.08, "kop": [0.2, -0.3], "ver": [1.8, -1.8, 2.4, 3.2, -1.2, -1.0], "dicht": [1.8, -1.8, 2.6, 3.4, -1.2, -0.8], "spriet": [6, 5, 11, 3]},
	"slaaptA": {"stand": "slaap", "kop": [0.6, -1.0], "knik": 0.24, "scheef": 0.16, "ver": [1.0, -2.0, 1.0, 2.2, -3.4, 0.2], "dicht": [1.0, -2.0, 1.2, 2.2, -3.4, 0.4], "spriet": [6, 4, 9, -2]},
	"slaaptB": {"stand": "slaap", "kop": [0.5, -0.5], "knik": 0.19, "scheef": 0.16, "ver": [1.0, -2.0, 1.0, 2.2, -3.4, 0.2], "dicht": [1.0, -2.0, 1.2, 2.2, -3.4, 0.4], "spriet": [6, 4, 9, -1], "bips": 0.12},
}

func _init(_pak := "") -> void:
	groot = 0.56
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#DB7350"), "d": Color("#84402F"), "e": Color("#F3A488"), "l": Color("#EFAE8C"), "t": Color("#DF8260")},
		"loop": [1.0, 0.30, 1.0],                     # vlugge kleine pasjes
		"staat": "twee",
		"plek": "slakkenhuis",
		"eigen": {"wijstA": {"mond": 0}, "wijstB": {"mond": 3}, "stamptA": {}, "stamptB": {"mond": 2}, "zit_knipper": {"oog": 3}, "zit_praatA": {"mond": 3}, "zit_praatB": {}, "zit_boos": {"mond": 2}, "zit_kijk": {}, "zit_blijA": {"oog": 1, "mond": 1}, "zit_blijB": {"oog": 1, "mond": 1}, "zit_schrik": {"oog": 4, "mond": 3}, "zit_wijs": {"mond": 3}},
		"ook": {
			"mier@koffer/rust": "zit", "mier@koffer/zit": "zit", "mier@koffer/knipper": "zit_knipper", "mier@koffer/kijk": "zit_kijk", "mier@koffer/praatA": "zit_praatA", "mier@koffer/praatB": "zit_praatB", "mier@koffer/blijA": "zit_blijA", "mier@koffer/blijB": "zit_blijB",
			"mier@koffer/juichA": "zit_blijB", "mier@koffer/juichB": "zit_blijA", "mier@koffer/schrikA": "zit_schrik", "mier@koffer/schrikB": "zit_schrik", "mier@koffer/sip": "zit_boos", "mier@koffer/wijs": "zit_wijs", "mier@koffer/wuifA": "zit_blijA", "mier@koffer/wuifB": "zit_blijB",
			"zitpraatA": "zit_praatA", "zitpraatB": "zit_praatB", "zitknipperA": "zit_knipper", "zitknipperB": "zit", "zitblijA": "zit_blijA", "zitblijB": "zit_blijB", "zitkijkA": "zit_kijk", "zitkijkB": "zit_kijk", "zitschrikA": "zit_schrik", "zitschrikB": "zit_schrik",
			"sjouw": "loopM", "sjouwA": "loopA", "sjouwM": "loopM", "sjouwB": "loopB", "draagt": "loopM", "draagtA": "loopA", "draagtM": "loopM", "draagtB": "loopB"},
	}

## Heeft ze haar koffertje bij zich? (mier@los.gd en mier@zit.gd: nee)
func met_koffer() -> bool: return true

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter and naam in ["wijs", "wijstA", "wijstB", "wuifA", "wuifB", "praatA", "praatB", "zit_praatA", "zit_praatB", "blijA", "blijB", "zit_wijs", "zit_blijA"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

static func _v(l: Array, van: int, kant: float) -> Vector3: return Vector3(l[van], l[van + 1], l[van + 2] * kant)

func model() -> void:
	var s := doet
	var heup := Vector3(s["heup"][0], s["heup"][1] + s["op"], 0)
	var koffer: Array = s["koffer"]
	if s["stand"] == "zit": heup = Vector3(-0.8, 9.0, 0); koffer = [0.4, 0.0, 0.6, 0.0]
	if not met_koffer():
		koffer = []
		if s["stand"] == "zit": heup.y = 2.7
	if s["stand"] == "slaap": heup = Vector3(-1.2, 3.8, 0); koffer = [-5.6, 0.0, 1.0, 0.0] if met_koffer() else []
	var lijf := _stelsel(heup, s["schuin"], s["naar"] if not achter else 0.0, s["zij"])
	if not koffer.is_empty(): _koffer(koffer)
	for kant: float in [-1.0, 1.0]: _been(heup, kant, s)
	_T = lijf
	_bol(Vector3(0.0, 0.4, 0), Vector3(2.0, 2.2, 2.0), C["b"], "lijf")
	_bol(Vector3(0.1, 3.6, 0), Vector3(2.2, 2.7, 2.3), C["b"], "lijf", 1.0)
	# haar dikke achterlijf, met twee ringen. Het steekt recht naar achteren, ook als ze zich naar je toe draait: zo zie je het altijd
	var bips := heup + Vector3(-7.0, 0.4 + float(s["bips"]) * 2.4, 1.2 if not achter else 0.0)
	if not met_koffer() and s["stand"] == "zit": bips.y = maxf(bips.y, 3.6)
	_T = Transform3D.IDENTITY
	_staf(lijf * Vector3(-0.8, 0.6, 0), bips + Vector3(2.6, 0.0, 0), 1.0, 1.2, C["b"], "lijf", 0.4)
	_T = Transform3D(Basis(Vector3.BACK, 0.30 - float(s["bips"]) * 0.6), bips)
	_bol(Vector3.ZERO, Vector3(4.6, 3.8, 3.9), C["d"], "bips")
	for x: float in [-1.4, 1.2]: _kleur(Vector3(x, 0, 0), Vector3(0.70, 9, 9), C["b"], "bips")
	for kant: float in [-1.0, 1.0]:
		var a: Array = s["ver"] if kant < 0.0 else s["dicht"]
		_arm(lijf * Vector3(0.3, 4.6, kant * 2.0), _v(a, 0, kant), _v(a, 3, kant), "arm%d" % kant)
	var kop: Vector3 = lijf * Vector3(0.5, 9.9, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop += Vector3(-0.5, -0.5, 0)
	_kop(_stelsel(kop, float(s["knik"]) + float(s["schuin"]) * 0.3, (0.62 if not achter else -0.40) + s["draai"] * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = lijf
	_wijs("rug", Vector3(-4.0, 3.6, 0))
	_ruim.assign([Vector3(0, 32, 0), Vector3(-12, 0, 0), Vector3(12, 0, 0), Vector3(0, 0, 12)])

func _been(heup: Vector3, kant: float, s: Dictionary) -> void:
	var g := "been%d" % kant
	var q: Array = s["voetv"] if kant < 0.0 else s["voetd"]
	var yaw: float = s["naar"] if not achter else 0.0
	_T = Transform3D(Basis(Vector3.UP, -yaw), Vector3.ZERO)
	var m := Vector3(q[0], 0.9 + q[1] + s["op"], kant * 1.9)
	if achter and kant < 0.0: m.x -= 2.4                                                      # anders staat ze van achteren op een been
	if s["stand"] == "zit": m = Vector3(5.0, 7.0, kant * 2.3)                                # haar benen steken naar voren: dan zie je de koffer
	if s["stand"] == "zit" and not met_koffer(): m.y = 0.9
	if s["stand"] == "slaap": m = Vector3(5.0, 1.0, kant * 2.4)
	var h := heup + Vector3(0.1, -1.0, kant * 1.2)
	if s["stand"] in ["zit", "slaap"]:
		var knie := Vector3(2.6, heup.y - 0.9 if s["stand"] == "zit" else 3.6, kant * 2.1)
		_staf(h, knie, 1.1, 1.0, C["t"], g, 0.4)
		h = knie
	_staf(h, m, 1.05, 0.95, C["t"], g, 0.4)
	_bol(m + Vector3(0.9, 0, 0), Vector3(1.9, 0.95, 1.25), C["t"], g, 0.3)

func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	_T = Transform3D.IDENTITY
	e = s + e
	h = s + h
	_staf(s, e, 0.95, 0.85, C["t"], g)
	_staf(e, h, 0.85, 0.85, C["t"], g, 0.3)
	_bol(h, Vector3.ONE * 1.35, C["t"], g, 0.3)

## Haar koffer: [vooruit, omhoog, opzij, scheef]. Geel leer, met twee riemen en een hengsel.
func _koffer(q: Array) -> void:
	_T = Transform3D(Basis(Vector3.BACK, float(q[3])), Vector3(q[0], 3.3 + q[1], q[2]))
	_doos(Vector3.ZERO, Vector3(4.6, 3.3, 1.9), KOFFER, "koffer", 0.9)
	for x: float in [-2.5, 2.5]: _kleur(Vector3(x, 0, 0), Vector3(0.62, 9, 9), KOFFER_D, "koffer")
	_staf(Vector3(-1.4, 3.2, 0), Vector3(-1.2, 4.6, 0), 0.6, 0.6, KOFFER_D, "hengsel")
	_staf(Vector3(-1.2, 4.6, 0), Vector3(1.2, 4.6, 0), 0.6, 0.6, KOFFER_D, "hengsel")
	_staf(Vector3(1.2, 4.6, 0), Vector3(1.4, 3.2, 0), 0.6, 0.6, KOFFER_D, "hengsel")
	_wijs("koffer", Vector3(0, 0, 2.0))

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 0, 0), Vector3(5.6, 5.1, 5.8), C["b"], "kop")
	_bol(Vector3(1.0, -1.4, 0), Vector3(4.8, 3.6, 5.3), C["b"], "kop", 1.2)
	_wijs("oog_ver", Vector3(4.7, -0.2, -3.2))
	_wijs("oog", Vector3(4.6, -0.2, 3.2))
	_wijs("bek", Vector3(5.9, -2.4, 0))
	_wijs("wang", Vector3(3.9, -2.7, 4.8))
	_wijs("wang_ver", Vector3(4.6, -2.7, -4.4))
	# een klein hoedje boven op haar kop, een beetje scheef
	_T = t * _stelsel(Vector3(-1.2, 5.4 + s["hoed"], 0), -0.20, 0.0, 0.08)
	_bus(Vector3(0, 0, 0), 0.55, 6.3, 6.1, HOED, "rand", 0.5)
	_bus(Vector3(-0.1, 2.6, 0), 2.3, 3.5, 3.1, HOED, "hoed", 1.1)
	_wijs("hoed", Vector3(0, 1.0, 0))

# ------------------------------------------------------------------------------ haar voelsprieten, over de plaat heen

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	const R := 16
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var m := _naar(_punt["hoed"], zicht)
	var voet := Vector2i(floori(-m.x if spiegel else m.x) - pl.dx + R, floori(m.y) - pl.dy + R)
	for i in range(-4, 5):                                                                   # het lint om haar hoed, boven de rand
		var u := voet + Vector2i(i, 1 - (1 if absi(i) > 2 else 0) - (1 if absi(i) > 3 else 0))
		if img.get_pixelv(u).a > 0.0 and img.get_pixelv(u).b > img.get_pixelv(u).r: img.set_pixelv(u, BAND if i > -2 else BAND.darkened(0.16))
	var q: Array = doet["spriet"]
	for kant: int in [-1, 1]:
		var a := voet + Vector2i(kant * 2, -1)
		var knie := voet + Vector2i(kant * int(q[0]), -int(q[1]))
		var punt := voet + Vector2i(kant * int(q[2]), -int(q[3]))
		_lijn(img, a, knie)
		_lijn(img, knie, punt)
		for o: Vector2i in [Vector2i(0, 0), Vector2i(kant, 0), Vector2i(0, -1), Vector2i(kant, -1)]: img.set_pixelv(punt + o, SPRIET if o != Vector2i(maxi(kant, 0), -1) else C["b"])
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)

## Een lijntje van een beeldpunt, achter alles wat er al staat: haar sprieten komen achter haar hoed vandaan.
func _lijn(img: Image, a: Vector2i, b: Vector2i) -> void:
	var n := maxi(maxi(absi(b.x - a.x), absi(b.y - a.y)), 1)
	for i in n + 1:
		var q := Vector2i(roundi(lerpf(a.x, b.x, float(i) / n)), roundi(lerpf(a.y, b.y, float(i) / n)))
		if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a == 0.0: img.set_pixelv(q, SPRIET)

# ------------------------------------------------------------------------------ haar gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "X...X", ".....", "....."], ["....", ".XX.", "X..X", "....", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", ".XXX.", "....."], ["....", "....", "X..X", ".XX.", "...."]],
	4: [[".XXX.", "XwwwX", "XwXwX", "XwwwX", ".XXX."], [".XXX.", "XwwwX", "XwXwX", "XwwwX", ".XXX."]],
}
## Haar wenkbrauwen staan altijd een beetje streng, behalve als ze blij, sip of geschrokken is.
const BRAUW := {"streng": [["bb..", "..bb"], ["..b", "bb."]], "boos": [["bbb..", "..bbb"], ["..bb", "bbb."]], "sip": [["..bb", "bb.."], ["bb.", "..b"]]}
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mmmm", ".tt."], 2: [".ll.", "l..l"], 3: ["mmm", "mtm", ".m."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var naam: String = _kas[0]
	var K := {"X": Color("#3A211D"), "o": Color.WHITE, "w": Color("#FFFDF6"), "h": huid, "d": huid.darkened(0.16), "r": C["e"], "b": Color("#5E271C"), "l": Color("#5E271C"), "m": Color("#5A1F24"), "t": TONG}
	_erop(img, z, "wang", ["rr"], K, o, spiegel)
	_erop(img, z, "wang_ver", ["r"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	var b := "boos" if naam in ["wijstB", "stamptB", "zit_boos", "zit_wijs"] else ("sip" if oog == 2 else ("streng" if oog == 0 and int(p["mond"]) != 1 else ""))
	if b != "":
		_erop(img, z, "oog", BRAUW[b][0], K, o, spiegel, Vector2i(0, -3))
		_erop(img, z, "oog_ver", BRAUW[b][1], K, o, spiegel, Vector2i(0, -3))
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1))

## {bek, rug, koffer}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	if met_koffer(): uit["koffer"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
