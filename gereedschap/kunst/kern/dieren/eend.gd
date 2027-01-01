# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## EEND, van het weggetje (Hup en Los). Rond en lichtgeel, met een brede oranje snavel, een blauw zakdoekje om, en een veertje dat altijd overeind staat. Hij verstaat alles verkeerd, en is er blij mee. Hij waggelt.
##   duik (A en B)      kop onder, staart omhoog, en zijn poten trappelen. Zijn voetpunt ligt op het water: wat eronder zit zie je niet
##   eend@water         voor het spel een eigen dier, in hetzelfde vel: hij zit op het water (drijft), en praat, knippert, kijkt, lacht, zwemt en duikt daar
##   duwt (A en B)      hij duwt met twee vleugels iets terug: de klankbollen van Krul
##   luister (A en B)   "Wat zeg je?": een vleugel achter zijn oor, zijn kop scheef
## Hoe zijn vleugels en poten in elkaar zitten komt van de gans (gast/gans.gd). Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.
## Alles wat een houding anders maakt staat in DOE. Kip (kip.gd) erft hiervan.

const DOEK := Color("#5E9FDD")
const DOEK_D := Color("#3F7CBB")
const STIP := Color("#F6FBFF")
const KEEL := Color("#7A3340")
const WATER := Color("#CFEBF6")

## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; kop: [vooruit, omhoog] vanaf rust; knik (voorover), draai (erbij, naar de kijker) en scheef van de kop; bek: hoe ver zijn snavel open is;
## dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; til: een dichte vleugel iets los van het lijf; voetd en voetv: [vooruit, omhoog, tenen omhoog]; staart: [omhoog, opzij];
## veer: hoe ver het veertje op zijn kop naar achteren hangt; stand: "zit" op de grond, "duik" kop onder, "drijft" op het water; bol: adem.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "dicht": [], "ver": [], "til": 0.0,
	"voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "staart": [0.9, 0.0], "veer": 0.15, "stand": "op", "bol": 0.0}
const HOOG := [-0.55, 1.25, 0.40]
const WIJD := [-0.15, 0.25, 1.0]
const DOE := {
	"kijk": {"kop": [-0.2, 0.9], "scheef": -0.26, "draai": -0.14, "veer": -0.1},
	"praatA": {"kop": [0.5, 0.8], "knik": -0.14, "bek": 2.4, "ver": [0.75, 0.10, 0.75], "staart": [1.1, 0.2]},
	"praatB": {"kop": [0.2, -0.3], "knik": 0.05, "bek": 0.5, "ver": [0.65, -0.45, 0.80]},
	"blijA": {"dicht": [-0.25, -0.15, 1.0], "ver": [0.0, 0.0, 1.0], "bek": 1.5, "scheef": 0.13, "rol": 0.06, "staart": [1.2, -0.5]},
	"blijB": {"op": 1.3, "dicht": [-0.25, 0.35, 1.0], "ver": [0.0, 0.50, 1.0], "bek": 1.5, "scheef": -0.13, "rol": -0.06, "kop": [0.0, 0.7], "staart": [1.2, 0.5], "voetd": [0.0, 0.0, -0.3], "voetv": [0.0, 0.0, -0.3]},
	"juichA": {"op": 4.2, "dicht": HOOG, "ver": [0.22, 1.0, 0.85], "bek": 2.8, "kop": [0.0, 0.8], "knik": -0.24, "voetd": [-0.8, 0.0, -0.5], "voetv": [1.0, 0.4, -0.5], "staart": [0.7, 0.0], "veer": -0.2},
	"juichB": {"dicht": WIJD, "ver": WIJD, "bek": 1.6, "knik": -0.12, "kop": [0.0, 0.3], "staart": [1.2, 0.0]},
	"schrikA": {"op": 3.2, "helt": -0.20, "kop": [-1.4, 1.8], "dicht": [-0.3, 0.75, 1.0], "ver": [0.1, 0.75, 1.0], "bek": 2.0, "voetd": [1.6, 0.0, 0.5], "voetv": [0.2, 0.8, 0.5], "staart": [1.6, 0.0], "veer": -0.5},
	"schrikB": {"helt": -0.15, "kop": [-1.4, 1.0], "dicht": [-0.3, -0.05, 1.0], "ver": [0.1, 0.05, 1.0], "bek": 1.4, "staart": [1.5, 0.0], "veer": -0.4, "voetd": [0.6, 0.0, 0.0]},
	"sip": {"laag": 0.6, "helt": 0.06, "kop": [0.9, -1.9], "knik": 0.18, "staart": [-0.25, 0.0], "veer": 1.3, "til": -0.3},
	"wijs": {"helt": 0.06, "kop": [0.1, 0.5], "ver": [1.0, 0.30, 0.45]},
	"wuifA": {"ver": [0.10, 1.0, 0.85], "rol": 0.06, "scheef": 0.10, "bek": 1.2},
	"wuifB": {"ver": [0.55, 0.60, 0.95], "rol": 0.03, "scheef": 0.06, "bek": 1.2},
	"zit": {"stand": "zit", "kop": [-0.2, 0.2]},
	"loopA": {"rol": 0.16, "kop": [0.7, -0.2], "scheef": -0.06, "voetv": [2.8, 1.1, 0.4], "voetd": [-1.6, 0.0, -0.15], "staart": [0.9, -0.5]},
	"loopM": {"op": 0.5, "kop": [0.1, 0.4], "voetd": [0.5, 1.1, -0.2]},
	"loopB": {"rol": -0.16, "kop": [0.7, -0.2], "scheef": 0.06, "voetd": [2.4, 1.0, 0.4], "voetv": [-1.6, 0.0, -0.15], "staart": [0.9, 0.5]},
	"hap1": {"helt": 0.44, "kop": [2.6, -6.6], "knik": 0.34, "bek": 1.4, "staart": [0.8, -0.3]},
	"hap2": {"helt": 0.56, "kop": [3.2, -9.6], "knik": 0.52, "bek": 0.4, "staart": [0.8, 0.3]},
	"slaaptA": {"stand": "zit", "kop": [-1.4, -2.6], "knik": 0.16, "draai": 0.30, "staart": [0.5, 0.0], "veer": 0.9},
	"slaaptB": {"stand": "zit", "kop": [-1.4, -2.1], "knik": 0.12, "draai": 0.30, "staart": [0.6, 0.0], "veer": 0.8, "bol": 0.6},
	"duikA": {"stand": "duik", "staart": [0.5, -0.5], "voetd": [0.0, 1.0, 0.0], "voetv": [0.0, -1.0, 0.0]},
	"duikB": {"stand": "duik", "staart": [0.5, 0.5], "voetd": [0.0, -1.0, 0.0], "voetv": [0.0, 1.0, 0.0], "rol": 0.05},
	"drijftA": {"stand": "drijft"},
	"drijftB": {"stand": "drijft", "laag": 0.5, "rol": 0.04, "staart": [1.0, 0.3]},
	"drijft_praatA": {"stand": "drijft", "kop": [0.5, 0.8], "knik": -0.14, "bek": 2.4, "staart": [1.1, 0.2]},
	"drijft_praatB": {"stand": "drijft", "kop": [0.2, -0.3], "knik": 0.05, "bek": 0.5},
	"drijft_kijk": {"stand": "drijft", "kop": [-0.2, 0.9], "scheef": -0.26, "draai": -0.14, "veer": -0.1},
	"drijft_blijA": {"stand": "drijft", "dicht": [-0.25, -0.05, 1.0], "ver": [0.0, 0.10, 1.0], "bek": 1.5, "scheef": 0.13, "rol": 0.05, "staart": [1.2, -0.5]},
	"drijft_blijB": {"stand": "drijft", "laag": -0.5, "dicht": [-0.25, 0.40, 1.0], "ver": [0.0, 0.55, 1.0], "bek": 1.5, "scheef": -0.13, "rol": -0.05, "kop": [0.0, 0.5], "staart": [1.2, 0.5]},
	"duwtA": {"helt": 0.20, "kop": [0.2, -0.2], "knik": -0.10, "ver": [1.0, 0.12, 0.42], "dicht": [1.0, 0.12, 0.42], "voetv": [2.2, 0.0, 0.0], "voetd": [-2.0, 0.0, -0.2], "staart": [1.1, 0.3]},
	"duwtB": {"helt": 0.30, "kop": [0.9, -0.6], "knik": -0.14, "bek": 1.2, "ver": [1.0, 0.06, 0.30], "dicht": [1.0, 0.06, 0.30], "voetv": [-1.6, 0.0, -0.2], "voetd": [2.4, 0.0, 0.0], "staart": [1.1, -0.3]},
	"luisterA": {"kop": [-0.2, 0.3], "scheef": 0.34, "draai": 0.10, "dicht": [0.10, 0.90, 0.35], "oor": true, "veer": -0.1, "rol": 0.04},
	"luisterB": {"kop": [-0.2, 0.7], "scheef": 0.40, "draai": 0.16, "dicht": [0.10, 0.95, 0.35], "oor": true, "veer": -0.2, "rol": 0.06, "bek": 1.0},
}

func _init(_pak := "") -> void:
	groot = 0.95
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#FFE998"), "d": Color("#F2C964"), "e": Color("#F49A48"), "l": Color("#FFF8D8")},
		"loop": [0.90, 0.42, 1.3],
		"staat": "twee",
		"plek": "beekweg",
		"eigen": {"duikA": {}, "duikB": {}, "drijftA": {}, "drijftB": {}, "drijft_praatA": {}, "drijft_praatB": {}, "drijft_knipper": {"oog": 3}, "drijft_kijk": {}, "drijft_blijA": {"oog": 1}, "drijft_blijB": {"oog": 1}, "duwtA": {}, "duwtB": {}, "luisterA": {}, "luisterB": {"oog": 0}},
		"ook": {
			"eend@water/rust": "drijftA", "eend@water/knipper": "drijft_knipper", "eend@water/kijk": "drijft_kijk", "eend@water/praatA": "drijft_praatA", "eend@water/praatB": "drijft_praatB", "eend@water/blijA": "drijft_blijA", "eend@water/blijB": "drijft_blijB",
			"eend@water/juichA": "drijft_blijA", "eend@water/juichB": "drijft_blijB", "eend@water/loopA": "drijftA", "eend@water/loopM": "drijftA", "eend@water/loopB": "drijftB", "eend@water/zit": "drijftA", "eend@water/duikA": "duikA", "eend@water/duikB": "duikB",
		},
	}

func _begin(naam: String) -> Dictionary:
	if naam == "drijft_knipper": naam = "drijftA"
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

func _heup(s: Dictionary) -> Vector3:
	match s["stand"]:
		"zit": return Vector3(-0.8, 4.8, 0)
		"drijft": return Vector3(-0.8, 2.6 - s["laag"], 0)
	return Vector3(-0.8, 8.0 - s["laag"] + s["op"], 0)

func model() -> void:
	var s := doet
	if s["stand"] == "duik": return _duikt(s)
	var heup := _heup(s)
	var lijf := _stelsel(heup, float(s["helt"]) - 0.10, 0.10 if not achter else 0.0, s["rol"])
	if s["stand"] != "drijft": _poten(lijf, s)
	_romp(lijf, s)
	var kop: Vector3 = lijf * Vector3(4.2, 9.9, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop += Vector3(-0.6, -0.8, 0)
	kop.y = maxf(kop.y, 4.6)
	_hals(lijf, kop, s)
	_kop(_stelsel(kop, s["knik"], (0.46 if not achter else -0.30) + s["draai"] * (1.0 if not achter else -1.0), s["scheef"]))
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
		if w.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	if s["stand"] == "drijft": _kring(9.4)
	_T = lijf
	_wijs("rug", Vector3(-2.6, 5.6, 0))

func _romp(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(0, 0, 0), Vector3(7.2, 5.3 + b, 5.9 + b * 0.5), C["b"], "lijf")
	_bol(Vector3(3.6, 1.2, 0), Vector3(4.6, 5.0 + b * 0.4, 5.2 + b * 0.4), C["b"], "lijf", 3.0)
	_bol(Vector3(-5.2, 1.8, 0), Vector3(3.6, 2.9, 3.6), C["b"], "lijf", 3.0)
	_kleur(Vector3(4.6, -3.2, 0), Vector3(6.0, 3.6, 4.6), C["l"], "lijf")
	_staart(t, s)

## Een kort staartje dat omhoog wipt: drie veertjes.
func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var lang := 1.35 if s["stand"] == "duik" else 1.0
	for i in [-1, 1, 0]:
		var w := Vector3(-1.0, float(s["staart"][0]) - absf(i) * 0.42, float(s["staart"][1]) + i * 0.50).normalized()
		var m := Vector3(-7.0, 2.4 - absf(i) * 0.4, i * 1.0)
		var l := (3.3 - absf(i) * 0.9) * lang
		_blad(m + w * l * 0.62, w, Vector3(0, 0, 1), Vector3(l, 1.6 - absf(i) * 0.2, 1.05), C["b"], "staart", 0.5)
		_kleur(m + w * l * 1.75, Vector3.ONE * 1.7, C["d"], "staart")

func _poten(t: Transform3D, s: Dictionary) -> void:
	var zit: bool = s["stand"] == "zit"
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(0.4 + q[0], 0.85 + q[1] + s["op"] * 0.8, kant * 3.3)
		if achter and kant < 0.0: m.x -= 5.4                                                  # van achteren zou de verre voet achter zijn lijf verdwijnen, en stond hij op een been
		if zit: m = Vector3(5.4, 0.85, kant * 3.0)
		_T = Transform3D.IDENTITY
		if not zit: _staf(t * Vector3(-0.2, -3.6, kant * 2.6), m, 1.25, 1.1, C["e"], g)
		_vliesvoet(_stelsel(m, -q[2], -0.16 * kant), g)

func _vliesvoet(t: Transform3D, g: String) -> void:
	_T = t
	_bol(Vector3(1.1, 0, 0), Vector3(2.4, 0.85, 1.9), C["e"], g, 0.5)
	for i in [-1, 0, 1]: _staf(Vector3(1.0, 0, i * 0.7), Vector3(3.2 - absf(i) * 0.5, -0.1, i * 1.8), 0.82, 0.75, C["e"], g, 0.5)
	_T = Transform3D.IDENTITY

## Een kort halsje, en daarom zijn zakdoek: een punt op zijn borst en een knoop in zijn nek.
func _hals(t: Transform3D, kop: Vector3, _s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var a := t * Vector3(3.2, 3.4, 0)
	_staf(a, kop + Vector3(-0.6, -1.8, 0), 4.3, 3.6, C["b"], "lijf", 2.0)
	_zakdoek(a, kop)

func _zakdoek(a: Vector3, kop: Vector3) -> void:
	var as_ := kop + Vector3(-0.6, 0, 0) - a
	as_.x = maxf(as_.x, -0.2)                                                                # trekt hij zijn kop in, dan blijft zijn doek op zijn borst
	as_ = as_.normalized()
	var m := a.lerp(kop, 0.36) + Vector3(0.1, -0.2, 0)
	m.y = minf(m.y, a.y + 3.0)
	_T = Transform3D(Basis(Vector3.BACK, -atan2(as_.x, as_.y) - 0.16), m)
	_bol(Vector3(0.2, 0.0, 0), Vector3(5.5, 1.9, 5.6), DOEK, "doek")
	var z := 1.2 if not achter else 0.0                                                      # de punt hangt een beetje naar je toe
	for i in [-2, -1, 0, 1, 2]: _staf(Vector3(4.6 - absf(i) * 0.5, -0.4, z + i * 1.9), Vector3(6.3, -5.4, z), 1.2, 0.55, DOEK, "doek", 0.5)      # de punt
	for q: Array in [[5.8, -1.5, z - 2.0], [5.9, -1.5, z + 2.0], [6.4, -3.3, z], [2.6, 0.2, 5.0], [-2.0, 0.3, 5.3]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(1.3, 0.72, 0.72), STIP, "doek")
	if achter:
		_bol(Vector3(-5.2, 0.0, 0.6), Vector3(1.3, 1.5, 1.7), DOEK_D, "knoop")
		for kant: float in [-1.0, 1.0]: _blad(Vector3(-6.0, -1.6, 0.6 + kant * 1.9), Vector3(-0.35, -1, kant * 0.75), Vector3(0, 0, 1), Vector3(2.4, 1.3, 0.7), DOEK, "slip%d" % kant)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = doet["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.35) * Basis(Vector3.BACK, -0.16), Vector3(1.4, 0.9, kant * (5.4 + til * 0.4)))
	_blad(Vector3(-4.6, -1.5, 0.0), Vector3(-1, 0.10, -kant * 0.08), Vector3(0, 1, 0), Vector3(3.3, 1.4, 0.8), C["d"], g + "b")
	_blad(Vector3(-2.4, 0.0, kant * 0.4), Vector3(-1, 0.06, 0), Vector3(0, 1, kant * 0.12), Vector3(4.6, 2.9, 1.5), C["b"], g)
	_kleur(Vector3(-5.6, 0.3, kant * 1.4), Vector3(2.0, 2.6, 2.2), C["d"], g)

## Open: de arm langs `w`, en drie slagpennen in een waaier aan het eind.
func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if achter or w.y > 0.7 else 0.30, 0.0)                    # de kant waar de veren heen hangen
	if absf(w.x) > 0.6: naar = Vector3(0, -1, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(1.6, 2.4, kant * 4.5)
	for i in [2, 1, 0]:
		var h: float = [0.05, 0.50, 0.98][i]
		var v := w * cos(h) + naar * sin(h)
		var l: float = [3.1, 3.1, 2.8][i]
		_blad(m + w * (5.9 - i * 1.3) + v * l * 0.75, v, naar * cos(h) - w * sin(h), Vector3(l, 1.55, 0.8), C["d"], g + "veer", 0.3)
	_blad(m + w * 3.6 + naar * 0.6, w, naar, Vector3(4.7, 2.7, 1.3), C["b"], g)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0, 0, 0), Vector3(5.0, 4.8, 5.0), C["b"], "kop")
	_bol(Vector3(0.9, -1.5, 0), Vector3(4.3, 3.2, 4.7), C["b"], "kop", 1.5)
	_veertje(t)
	_snavel(t)
	_T = t
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("oog_ver", Vector3(4.1, 1.1, -2.7))
	_wijs("oog", Vector3(4.0, 1.1, 2.9))
	_wijs("blos", Vector3(3.3, -1.6, 4.2))
	_wijs("blos_ver", Vector3(3.8, -1.6, -4.0))

## Het veertje op zijn kop: het staat overeind, met een krulletje aan de top.
func _veertje(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(-0.6, 4.4, 0), -float(doet["veer"]))
	var l: Array = [Vector3(0, -0.6, 0), Vector3(-0.5, 2.2, 0), Vector3(0.0, 4.6, 0), Vector3(1.6, 5.9, 0), Vector3(2.9, 5.0, 0), Vector3(2.4, 3.9, 0)]
	for i in 5: _staf(l[i], l[i + 1], [0.95, 0.85, 0.72, 0.62, 0.52][i], [0.85, 0.72, 0.62, 0.52, 0.45][i], C["b"] if i < 2 else C["d"], "veer", 0.3)

## Breed en plat, met een bultje tussen de ogen en een punt die omhoog wipt.
func _snavel(t: Transform3D) -> void:
	var open_: float = doet["bek"]
	var onder: Color = (C["e"] as Color).darkened(0.16)
	_T = t
	if open_ > 0.4:
		_bol(Vector3(4.8, -2.6 - open_ * 0.25, 0), Vector3(2.5, 0.6 + open_ * 0.42, 2.3), KEEL, "keel")
		if open_ > 1.0: _kleur(Vector3(6.4, -3.0 - open_ * 0.50, 0), Vector3(2.2, 0.75, 1.7), TONG, "keel")
	_T = t * _stelsel(Vector3(3.6, -2.4 - open_ * 0.30, 0), open_ * 0.18)
	_bol(Vector3(1.5, -0.5 - open_ * 0.28, 0), Vector3(3.0, 0.85, 2.3), onder, "onder")
	_T = t * _stelsel(Vector3(3.4, -1.0, 0), -open_ * 0.08)
	_bol(Vector3(2.3, -0.5, 0), Vector3(3.5, 1.05, 2.9), C["e"], "snavel")
	_bol(Vector3(0.9, 0.3, 0), Vector3(2.2, 1.5, 2.0), C["e"], "snavel", 1.4)
	_bol(Vector3(5.0, -0.1, 0), Vector3(1.3, 0.8, 1.9), C["e"], "snavel", 1.0)
	_wijs("gaatjes", Vector3(2.9, 0.9, 0.0))
	_wijs("hoek", Vector3(1.4, -0.9, 3.0))
	_wijs("hoek_ver", Vector3(1.8, -0.9, -2.8))
	_wijs("bek", Vector3(5.6, -1.2, 0))

# ------------------------------------------------------------------------------ op en in het water

## Rimpels om hem heen op het water.
func _kring(r: float) -> void:
	_T = Transform3D.IDENTITY
	for i in 24:
		if i % 6 == 5: continue
		var a := TAU * i / 24.0
		var b := TAU * (i + 1) / 24.0
		_staf(Vector3(cos(a) * r - 0.8, 0.0, sin(a) * r * 0.86), Vector3(cos(b) * r - 0.8, 0.0, sin(b) * r * 0.86), 0.45, 0.45, WATER, "water")

## Kop onder: zijn staart wijst naar de lucht, en zijn poten trappelen. Zijn kop zit onder water, en die tekent dier_rond.gd niet.
func _duikt(s: Dictionary) -> void:
	var lijf := _stelsel(Vector3(0.6, 4.2, 0), 1.25, 0.10 if not achter else 0.0, s["rol"])
	_romp(lijf, s)
	for kant: float in [-1.0, 1.0]:
		_vleugel_dicht(lijf, kant)
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var knie := lijf * Vector3(-4.0, -2.6, kant * 3.4)
		var m := knie + Vector3(-1.4, 2.6 + q[1] * 1.9, kant * 3.0)
		if achter: m = knie + Vector3(1.6, 3.4 + q[1] * 1.9, kant * 4.4)                      # naast zijn lijf: recht ervoor lijkt zo'n zool op een hartje
		_T = Transform3D.IDENTITY
		_staf(knie, m, 1.2, 1.0, C["e"], g)
		_vliesvoet(_stelsel(m, -1.45 - q[1] * 0.30, 0.0, kant * (0.35 if not achter else 1.35)), g)
	_kring(9.6)
	_T = Transform3D.IDENTITY
	_bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, C["b"], "kop")
	for n: String in ["oog", "oog_ver", "blos", "blos_ver", "gaatjes", "kop"]: _wijs(n, Vector3(0, -60, 0))
	_wijs("bek", Vector3(4, 0, 0))
	_T = lijf
	_wijs("rug", Vector3(-5.0, 4.0, 0))

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

## Als _erop, maar het plaatje zelf spiegelt niet mee: de glans blijft rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if doet["stand"] == "duik": return
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Ogen.OOG, "o": Color.WHITE, "w": Color.WHITE, "h": huid, "d": huid.darkened(0.12), "r": Color("#F8B08A"), "n": (C["e"] as Color).darkened(0.38), "b": huid.darkened(0.42)}
	if oog != 4:
		_erop(img, z, "blos", ["rrr", "rrr"], K, o, spiegel)
		_erop(img, z, "blos_ver", ["rr", "rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog == 2:                                  # sip: wenkbrauwen die naar buiten afhangen, anders kijkt hij boos
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "gaatjes", ["n..n"], K, o, spiegel)
	if oog != 2 and oog != 4:                     # hij lacht altijd een beetje
		_erop(img, z, "hoek", ["n.", ".n"], K, o, spiegel, Vector2i(-1, 0))
		_erop(img, z, "hoek_ver", [".n", "n."], K, o, spiegel, Vector2i(1, 0))

## {bek, rug}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
