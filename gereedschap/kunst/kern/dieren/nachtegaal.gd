# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## NACHTEGAAL, de stadsdichter van Praatum (Klopt). Klein en bruin, met een rossige staart en lichte ringen om zijn ogen. Om zijn kostbare keel zit een sjaal die dikker is dan hijzelf, en op zijn kop een strohoed
## die al jaren op is: een hap uit de rand, een gat in de bol, en een schrijfveer achter de band. Hij praat met zijn vleugels, want hij is dichter. Hij hipt.
##   zingt (A en B)     zijn hele lijf zingt mee: A lang en dun, snavel naar de maan; B rond en diep, de slippen van zijn sjaal vliegen op
##   dicht (A en B)     hij zoekt een woord dat rijmt: een vleugel aan zijn hart, de andere in de lucht
##   buigt (A en B)     B: diep, met zijn hoed in zijn vleugel;  schudt (A en B)  nee;  vlieg (A en B)  naar een dak verderop
##   schuilt            zijn kop half onder zijn vleugel: er is iets dat hij niet zegt. Ook met _praatA, _praatB en _knipper
##   zit_praatA, zit_praatB, zit_knipper en zit_zingtA, zit_zingtB: voor op een dak
## Hoe een vleugel opengaat en hoe een vogel van achteren zijn kop wegdraait komt van de eend (eend.gd) en de gans. Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is anderhalve kunstpixel.

const SJAAL_ := Color("#7C5299")
const SJAAL_D := Color("#5F3E7C")
const STREEP := Color("#EDBB55")
const STRO := Color("#F0CF83")
const STRO_D := Color("#CFA057")
const STRO_L := Color("#FBE6AE")
const BAND := Color("#8C4A4E")
const GAT := Color("#6B4630")
const VEER := Color("#FFFBF0")
const VEER_D := Color("#CFD6E2")
const SNAVEL := Color("#5C4136")
const SNAVEL_L := Color("#D9A06C")
const KEEL := Color("#C9574F")
const POOT_ := Color("#C48C70")
const RING := Color("#F6E4C6")
const INKT := Color("#33241F")

## op: van de vloer; laag: het lijf zakt; lang: hij rekt zich uit; bol: dikke veren; helt: voorover; rol: opzij; kop: [vooruit, omhoog]; knik (+ = snavel omlaag), draai en scheef van zijn kop; bek: hoe ver zijn snavel open is;
## dicht en ver: [] = vleugel dicht, anders waar hij heen wijst [vooruit, omhoog, opzij]; voetd en voetv: [vooruit, omhoog, tenen omhoog]; staart: [omhoog, opzij]; waai: hoe ver de slippen van zijn sjaal opvliegen; hoed: hoe ver zijn hoed
## van zijn kop komt; stand: "op" of "zit".
const STIL := {"op": 0.0, "laag": 0.0, "lang": 0.0, "bol": 0.0, "helt": 0.0, "rol": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "dicht": [], "ver": [], "til": 0.0,
	"voetd": [0.0, 0.0, 0.0], "voetv": [0.0, 0.0, 0.0], "staart": [-0.26, 0.0], "waai": 0.0, "hoed": 0.0, "achterover": 0.0, "stand": "op"}
const DOE := {
	"kijk": {"kop": [0.2, 0.6], "scheef": -0.22, "draai": -0.20, "staart": [0.20, 0.0]},
	"praatA": {"kop": [0.3, 0.8], "knik": -0.20, "bek": 3.2, "ver": [0.85, 0.50, 0.70], "staart": [0.15, 0.1]},
	"praatB": {"kop": [0.1, 0.0], "knik": 0.03, "bek": 0.7, "ver": [0.90, 0.05, 0.75]},
	"blijA": {"dicht": [-0.15, 0.05, 1.0], "ver": [0.10, 0.10, 1.0], "bek": 1.0, "scheef": 0.10, "rol": 0.06, "staart": [0.40, -0.3], "waai": 0.25},
	"blijB": {"op": 1.3, "dicht": [-0.15, 0.45, 1.0], "ver": [0.10, 0.55, 1.0], "bek": 1.0, "scheef": -0.10, "rol": -0.06, "kop": [0.0, 0.5], "staart": [0.40, 0.3], "waai": 0.55, "hoed": 0.5},
	"juichA": {"op": 4.0, "dicht": [-0.40, 1.10, 0.55], "ver": [0.22, 1.0, 0.80], "bek": 3.2, "kop": [0.0, 0.7], "knik": -0.26, "voetd": [-0.6, 0.0, -0.5], "voetv": [0.8, 0.4, -0.5], "staart": [-0.25, 0.0], "waai": 1.0, "hoed": 1.6},
	"juichB": {"dicht": [-0.10, 0.40, 1.0], "ver": [0.05, 0.50, 1.0], "bek": 1.4, "knik": -0.12, "kop": [0.0, 0.3], "staart": [0.40, 0.0], "waai": 0.3},
	"schrikA": {"op": 3.0, "helt": -0.16, "kop": [-0.8, 1.4], "dicht": [-0.35, 0.70, 1.0], "ver": [0.10, 0.70, 1.0], "bek": 1.8, "voetd": [1.4, 0.0, 0.5], "voetv": [0.2, 0.8, 0.5], "staart": [0.70, 0.0], "waai": 0.9, "hoed": 2.6},
	"schrikB": {"helt": -0.12, "kop": [-0.8, 0.6], "dicht": [-0.30, -0.05, 1.0], "ver": [0.10, 0.05, 1.0], "bek": 1.2, "staart": [0.55, 0.0], "waai": 0.3, "hoed": 0.7},
	"sip": {"laag": 0.5, "helt": 0.10, "kop": [0.7, -1.3], "knik": 0.26, "staart": [-0.30, 0.0], "hoed": -0.5},
	"wijs": {"helt": 0.06, "kop": [0.1, 0.4], "ver": [1.0, 0.34, 0.45], "staart": [0.20, 0.0]},
	"wuifA": {"ver": [0.15, 1.0, 0.85], "rol": 0.05, "scheef": 0.10, "bek": 0.8}, "wuifB": {"ver": [0.60, 0.55, 0.95], "rol": 0.02, "scheef": 0.05, "bek": 0.8},
	"zit": {"stand": "zit", "staart": [-0.35, 0.0]},
	"loopA": {"laag": 1.0, "helt": 0.14, "kop": [0.6, -0.5], "voetd": [0.4, 0.0, 0.0], "voetv": [-0.2, 0.0, 0.0], "staart": [0.35, 0.0], "rol": 0.05}, "loopM": {"op": 2.8, "helt": 0.06, "kop": [0.3, 0.4], "voetd": [0.8, 0.3, -0.5], "voetv": [-0.4, 0.0, -0.5], "staart": [-0.25, 0.0], "waai": 0.6, "hoed": 0.5},
	"loopB": {"laag": 0.5, "helt": 0.08, "kop": [0.4, -0.2], "voetd": [1.0, 0.0, 0.2], "voetv": [-0.8, 0.0, 0.0], "staart": [0.15, 0.0], "rol": -0.06, "waai": 0.15},
	"hap1": {"helt": 0.34, "kop": [1.8, -3.4], "knik": 0.34, "staart": [0.35, 0.0]}, "hap2": {"helt": 0.48, "kop": [2.2, -5.4], "knik": 0.52, "bek": 0.8, "staart": [0.45, 0.0]},
	"slaaptA": {"stand": "zit", "kop": [-0.4, -1.7], "knik": 0.20, "staart": [-0.50, 0.0], "hoed": -0.7, "bol": 0.3}, "slaaptB": {"stand": "zit", "kop": [-0.4, -1.2], "knik": 0.16, "staart": [-0.47, 0.0], "hoed": -0.7, "bol": 0.8},
	"zingtA": {"lang": 2.4, "op": 0.5, "helt": -0.10, "kop": [0.2, 0.8], "knik": -0.62, "draai": -1.06, "bek": 4.2, "dicht": [-0.25, -0.25, 1.0], "ver": [0.25, -0.10, 1.0], "staart": [-0.60, 0.0], "waai": 0.2, "voetd": [0.0, 0.0, -0.25], "voetv": [0.0, 0.0, -0.25], "achterover": 0.16},
	"zingtB": {"laag": 0.8, "bol": 1.2, "helt": 0.02, "kop": [0.2, 0.2], "knik": -0.34, "scheef": 0.14, "bek": 3.0, "dicht": [0.20, 0.75, 0.95], "ver": [0.45, 0.80, 0.85], "staart": [0.50, 0.25], "waai": 0.8, "rol": -0.06},
	"buigtA": {"helt": 0.16, "kop": [0.5, -0.6], "knik": 0.16, "dicht": [0.95, 0.10, -0.70], "ver": [-0.10, 0.30, 1.0], "staart": [0.10, 0.0]},
	"buigtB": {"helt": 0.62, "laag": 0.4, "kop": [1.4, -3.8], "knik": 0.50, "dicht": [0.80, 0.05, -0.60], "ver": [0.30, 0.10, 1.0], "hoed_in": true, "staart": [0.55, 0.0], "waai": 0.1},
	"schudtA": {"kop": [0.0, 0.3], "draai": 0.44, "scheef": -0.06, "waai": 0.15}, "schudtB": {"kop": [0.0, 0.3], "draai": -0.62, "scheef": -0.06, "waai": 0.15},
	"schuilt": {"laag": 0.5, "kop": [-0.3, -1.1], "knik": 0.22, "draai": 0.30, "scheef": 0.24, "mouw": 1, "staart": [-0.20, 0.0], "rol": 0.05}, "schuilt_knipper": {"als": "schuilt"}, "schuilt_praatA": {"als": "schuilt", "bek": 2.0, "kop": [-0.2, -0.6], "knik": 0.10}, "schuilt_praatB": {"als": "schuilt", "bek": 0.6},
	"zit_knipper": {"als": "zit"}, "zit_praatA": {"als": "zit", "kop": [0.3, 0.8], "knik": -0.20, "bek": 3.2, "ver": [0.85, 0.50, 0.70]}, "zit_praatB": {"als": "zit", "knik": 0.03, "bek": 0.7, "ver": [0.90, 0.05, 0.75]},
	"zit_zingtA": {"als": "zit", "lang": 1.6, "kop": [0.2, 0.6], "knik": -0.62, "draai": -1.06, "bek": 4.2, "dicht": [-0.25, -0.15, 1.0], "ver": [0.25, 0.0, 1.0], "achterover": 0.16}, "zit_zingtB": {"als": "zit", "bol": 1.0, "kop": [0.2, 0.2], "knik": -0.34, "scheef": 0.14, "bek": 3.0, "dicht": [0.20, 0.65, 0.95], "ver": [0.45, 0.70, 0.85], "waai": 0.3},
	"vliegA": {"stand": "lucht", "op": 5.0, "helt": 0.66, "kop": [0.8, -2.6], "knik": -0.10, "dicht": [-0.18, 0.95, 1.0], "ver": [-0.05, 0.95, 1.0], "staart": [-0.30, 0.0], "waai": 1.2}, "vliegB": {"stand": "lucht", "op": 6.4, "helt": 0.66, "kop": [0.8, -2.6], "knik": -0.10, "dicht": [-0.12, -0.40, 1.0], "ver": [-0.02, -0.40, 1.0], "staart": [-0.25, 0.0], "waai": 1.0},
	"dichtA": {"kop": [0.1, 0.5], "knik": -0.10, "scheef": 0.10, "draai": 0.12, "dicht": [0.95, 0.10, -0.70], "ver": [0.55, 0.95, 0.60], "staart": [0.10, 0.0]},
	"dichtB": {"kop": [0.1, 0.9], "knik": -0.20, "scheef": -0.14, "draai": -0.04, "dicht": [0.95, 0.10, -0.70], "ver": [0.85, 0.80, 0.50], "bek": 0.8, "staart": [0.30, 0.0]},
}

func _init(_pak := "") -> void:
	groot = 0.98
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#AC7850"), "d": Color("#85573B"), "e": Color("#B9613A"), "l": Color("#F4E3C6")},
		"loop": [1.2, 0.20, 3.2], "staat": "twee", "plek": "praatplein",
		"alleen_voor": ["dichtA", "dichtB", "buigtA", "buigtB", "schudtA", "schudtB", "schuilt", "schuilt_knipper", "schuilt_praatA", "schuilt_praatB", "zit_knipper", "zit_praatA", "zit_praatB", "zit_zingtA", "zit_zingtB"],
		"eigen": {"zingtA": {"oog": 1}, "zingtB": {"oog": 1}, "dichtA": {"oog": 3}, "dichtB": {}, "buigtA": {"oog": 0}, "buigtB": {"oog": 3}, "schudtA": {"oog": 3}, "schudtB": {"oog": 3},
			"schuilt": {"oog": -1}, "schuilt_knipper": {"oog": 3}, "schuilt_praatA": {"oog": 0}, "schuilt_praatB": {"oog": 0}, "zit_knipper": {"oog": 3}, "zit_praatA": {}, "zit_praatB": {}, "zit_zingtA": {"oog": 1}, "zit_zingtB": {"oog": 1}, "vliegA": {}, "vliegB": {}},
		"ook": {"zingt": "zingtA", "dicht": "dichtA", "buigt": "buigtA", "schudt": "schudtA"},
	}

func _begin(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): q = (DOE[q["als"]] as Dictionary).merged(q, true)
	var s: Dictionary = STIL.merged(q, true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB", "zit_praatA", "zit_praatB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)      # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var zit: bool = s["stand"] == "zit"
	var lang: float = s["lang"]
	var heup := Vector3(-0.6, (4.7 if zit else 8.0 - float(s["laag"])) + float(s["op"]) + lang * 0.5, 0)
	var lijf := _stelsel(heup, float(s["helt"]) - 0.06, 0.12 if not achter else 0.0, s["rol"])
	_poten(lijf, s, zit)
	_romp(lijf, s)
	_staart(lijf, s)
	var kop: Vector3 = lijf * Vector3(1.7, 9.0 + lang, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	if achter: kop += Vector3(-0.3, -0.3, 0)
	_T = Transform3D.IDENTITY
	_staf(lijf * Vector3(0.8, 2.8, 0), kop + Vector3(-0.2, -1.6, 0), 3.8, 3.5, C["b"], "lijf", 2.0)
	_kop(_stelsel(kop, s["knik"], (0.48 if not achter else -0.30) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	_sjaal(lijf, kop, s)
	if s.has("hoed_in"): _hoed(lijf * _stelsel(Vector3(2.0, 3.4, -11.6 if not achter else -10.6), 1.15, 0.9 if not achter else -0.4, -0.5))      # zijn hoed zwaait uit, met de holle kant naar hem toe
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
		if kant > 0.0 and s.has("mouw"): _vleugel_voor(lijf, kop)
		elif w.is_empty(): _vleugel_dicht(lijf, kant, s)
		else: _vleugel_open(lijf, kant, Vector3(w[0], w[1], w[2] * kant))
	_T = lijf
	_wijs("rug", Vector3(-2.4, 4.8, 0))
	_T = Transform3D.IDENTITY

func _romp(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: float = s["bol"]
	var l: float = s["lang"]
	_bol(Vector3(-0.2, -0.2, 0), Vector3(4.9 + b * 0.6 - l * 0.2, 5.1 + b * 0.5 + l * 0.35, 4.7 + b * 0.7 - l * 0.25), C["b"], "lijf")
	_bol(Vector3(1.1, 1.9 + l * 0.5, 0), Vector3(4.0 + b * 0.5, 4.2 + b * 0.4 + l * 0.3, 4.3 + b * 0.6 - l * 0.2), C["b"], "lijf", 2.4)
	_kleur(Vector3(4.2, -0.8, 1.2), Vector3(4.4, 6.4, 4.2), C["l"], "lijf")

## Zijn staart is rossig, en staat zelden stil.
func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	for i in [-1, 1, 0]:
		var w := Vector3(-1.0, float(s["staart"][0]) - absf(i) * 0.06, float(s["staart"][1]) + i * 0.13).normalized()
		var l := 5.8 - absf(i) * 0.9
		_blad(Vector3(-3.8, -0.4, i * 0.8) + w * l * 0.95, w, Vector3(0, 0, 1), Vector3(l, 1.5, 0.95), C["e"] if i == 0 else (C["e"] as Color).darkened(0.18), "staart%d" % i, 0.2)

func _poten(t: Transform3D, s: Dictionary, zit: bool) -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "poot%d" % kant
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var m := Vector3(0.6 + q[0], 0.55 + q[1] + float(s["op"]) * 0.8, kant * 2.1)
		if zit: m = Vector3(3.9, 0.55, kant * 2.0)
		if s["stand"] == "lucht":                                                                # in de lucht: ingetrokken, met zijn tenen naar achteren
			var h := t * Vector3(-2.0, -4.4, kant * 1.6)
			_T = Transform3D.IDENTITY
			_staf(h, h + Vector3(-2.6, -0.8, 0), 0.60, 0.50, POOT_, g)
			for i in [-1, 0, 1]: _staf(h + Vector3(-2.6, -0.8, 0), h + Vector3(-4.6, -1.0, i * 0.8), 0.46, 0.32, POOT_, g, 0.1)
			continue
		_T = Transform3D.IDENTITY
		if not zit: _staf(t * Vector3(0.2, -4.0, kant * 1.9), m, 0.66, 0.56, POOT_, g)
		_T = _stelsel(m, -float(q[2]), -0.16 * kant)
		for i in [-1, 0, 1]: _staf(Vector3(0, 0.0, i * 0.3), Vector3(2.7 - absf(i) * 0.4, -0.15, i * 1.75), 0.48, 0.34, POOT_, g, 0.1)
		_staf(Vector3(0, 0.0, 0), Vector3(-1.5, -0.15, 0), 0.46, 0.34, POOT_, g, 0.1)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de sjaal

## Drie keer om zijn hals, gebreid, met gele strepen. Een slip hangt van voren bijna tot de grond, de andere over zijn rug.
func _sjaal(t: Transform3D, kop: Vector3, s: Dictionary) -> void:
	var a := t * Vector3(0.9, 3.9, 0)
	var as_ := (kop + Vector3(-0.4, -1.0, 0) - a).normalized()
	var w: float = s["waai"]
	var b: float = s["bol"]
	var hoog := minf((kop - a).length() - 2.9, 2.8) if s["lang"] == 0.0 else 2.9 + float(s["lang"]) * 0.6
	var om := Transform3D(Basis(Vector3.BACK, -atan2(as_.x, as_.y)), Vector3.ZERO)
	for laag in 2:                                                        # onder wijd, boven strak tegen zijn wangen
		var m := a + as_ * (0.3 + laag * maxf(hoog, 1.6))
		_T = Transform3D(om.basis * Basis(Vector3.RIGHT, 0.10 if laag == 0 else -0.10), m)
		var r := Vector2(4.5 + b * 0.5, 4.7 + b * 0.5) if laag == 0 else Vector2(4.2, 4.5)
		var n := 30
		for i in n:
			var h0 := TAU * i / n
			var h1 := TAU * (i + 1) / n
			_staf(Vector3(cos(h0) * r.x, 0, sin(h0) * r.y), Vector3(cos(h1) * r.x, 0, sin(h1) * r.y), 1.90 - laag * 0.10, 1.90 - laag * 0.10, STREEP if (i + laag * 2) % 5 == 0 else SJAAL_, "sjaal%d" % laag, 0.1)
	# de slip van voren: naast zijn buik, zodat je die nog ziet
	_T = Transform3D.IDENTITY
	if not achter:
		var k := a + as_ * 0.2 + Vector3(5.4, -0.2, -0.8)
		_bol(k, Vector3(1.7, 1.8, 1.8), SJAAL_, "knoop")
		_slip(k + Vector3(0.3, -0.8, 0.0), Vector3(0.10 + w * 1.0, -1.0 + w * 0.9, -0.12 - w * 0.6), 7.6, "slip")
	# en de slip over zijn rug
	var h := t * Vector3(-4.3, 4.2, -2.0 if not achter else 0.6)
	_slip(h, Vector3(-0.42 - w * 1.0, -1.0 + w * 0.9, -0.16 if not achter else 0.1), 6.0, "slip2")

func _slip(van: Vector3, w: Vector3, lang: float, g: String) -> void:
	w = w.normalized()
	_T = Transform3D.IDENTITY
	var dwars := Vector3(-0.55, 0.0, 0.85) if absf(w.y) > 0.6 else Vector3(0.0, 0.5, 0.85)
	dwars = (dwars - w * dwars.dot(w)).normalized()
	var dik := w.cross(dwars).normalized()
	var tot := van
	var n := 6
	for i in n:
		var buig := Vector3(0, -0.06 * i, 0)
		var nu := tot + (w + buig).normalized() * lang / n
		for z in [-1.0, 0.0, 1.0]: _staf(tot + dwars * z * 1.05, nu + dwars * z * 1.05, 0.90, 0.90, STREEP if i in [2, 4] else SJAAL_, g, 0.35)
		tot = nu
	for z in [-1.5, -0.5, 0.5, 1.5]: _staf(tot + dwars * z * 0.95, tot + dwars * z * 1.05 + (w + Vector3(0, -0.3, 0)).normalized() * 1.9, 0.42, 0.36, STREEP, g + "f", 0.0)      # franje
	_wijs(g, tot + dik)

# ------------------------------------------------------------------------------ vleugels

func _vleugel_dicht(t: Transform3D, kant: float, s: Dictionary) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * til * 0.3) * Basis(Vector3.BACK, 0.24), Vector3(0.6, 0.6, kant * (4.7 + float(s["bol"]) * 0.5)))
	for i in 2: _blad(Vector3(-4.6, -0.9 + i * 1.3, 0.0), Vector3(-1, 0.06, -kant * 0.14), Vector3(0, 1, 0), Vector3(3.6 - i * 0.5, 1.1, 0.7), C["d"] if i == 0 else (C["e"] as Color).darkened(0.18), g + "p%d" % i)
	_blad(Vector3(-1.9, 0.0, kant * 0.4), Vector3(-1, 0.04, 0), Vector3(0, 1, kant * 0.12), Vector3(4.2, 2.8, 1.3), C["d"], g)
	for q: Array in [[0.4, 0.9], [-1.4, -0.5], [-2.9, 0.7]]: _kleur(Vector3(q[0], q[1], kant * 1.6), Vector3(1.3, 0.55, 1.5), C["b"], g, Vector3(0, 0, 0.1))
	_T = Transform3D.IDENTITY

## Zijn vleugel voor zijn snavel: alleen zijn ogen kijken eroverheen.
func _vleugel_voor(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var van: Vector3 = t * Vector3(0.9, 1.9, 4.6)
	var naar := kop + (Vector3(8.8, 0.6, 2.4) if not achter else Vector3(2.0, -2.0, 5.0))
	var elle := kop + Vector3(2.4, -1.6, 8.6) if not achter else van.lerp(naar, 0.5) + Vector3(1.6, -0.6, 2.4)
	_staf(van, elle, 2.0, 2.0, C["b"], "vleugel1", 0.4)
	_staf(elle, naar, 2.0, 1.5, C["b"], "vleugel1", 0.8)
	var r := (naar - elle).normalized()
	for i in 4: _blad(naar.lerp(elle, 0.30) + r * 1.2 + Vector3(0.3, 1.6 - i * 1.3, 0.2), (r + Vector3(0, 0.34 - i * 0.24, 0)).normalized(), Vector3(0, 1, 0), Vector3(4.0 - absf(i - 1) * 0.5, 1.15, 0.7), C["d"] if i % 2 else (C["e"] as Color).darkened(0.18), "vleugel1v%d" % i, 0.2)

func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	var g := "vleugel%d" % kant
	_T = t
	w = w.normalized()
	var naar := Vector3(-1.0, -0.35 if achter or w.y > 0.7 else 0.15, 0.0)
	if absf(w.x) > 0.6: naar = Vector3(0, -1, 0)
	naar = (naar - w * naar.dot(w)).normalized()
	var m := Vector3(0.9, 1.9, kant * 4.0)
	var gr := 1.0 if doet["stand"] != "lucht" else 1.34                                        # in de lucht gaan ze helemaal open
	if w.z * kant < 0.0: m = Vector3(4.4, 2.6, kant * 5.0)                                     # aan zijn hart: voor zijn sjaal langs
	for i in [3, 2, 1, 0]:
		var h: float = [0.02, 0.38, 0.76, 1.16][i]
		var v := w * cos(h) + naar * sin(h)
		var l: float = [3.0, 3.1, 2.9, 2.5][i] * gr
		_blad(m + w * (5.0 - i * 1.0) * gr + v * l * 0.75, v, naar * cos(h) - w * sin(h), Vector3(l, 1.15 * gr, 0.7), C["d"] if i % 2 else (C["e"] as Color).darkened(0.18), g + "v%d" % i, 0.2)
	_blad(m + w * 3.1 * gr + naar * 0.5, w, naar, Vector3(4.1 * gr, 2.2 * gr, 1.15), C["b"], g)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop en de hoed

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 0.2, 0), Vector3(4.9, 4.6, 4.9), C["b"], "kop")
	_bol(Vector3(0.8, -1.2, 0), Vector3(4.2, 3.0, 4.5), C["b"], "kop", 1.5)
	_kleur(Vector3(3.6, -3.6, 0), Vector3(3.4, 2.4, 4.4), C["l"], "kop")
	# een dunne, spitse snavel
	var o: float = maxf(s["bek"], {1: 0.8, 3: 1.8}.get(int(p["mond"]), 0.0))
	_T = t * _stelsel(Vector3(4.3, -0.9 + o * 0.08, 0), -o * 0.10)
	_staf(Vector3(-0.6, 0.0, 0), Vector3(2.2, -0.1, 0), 1.35, 0.95, SNAVEL, "snavel", 0.3)
	_staf(Vector3(2.2, -0.1, 0), Vector3(5.3 + o * 0.2, -0.4, 0), 0.95, 0.34, SNAVEL, "snavel", 0.3)
	_wijs("bek", Vector3(3.2, -0.6, 0))
	_T = t * _stelsel(Vector3(4.1, -1.8 - o * 0.12, 0), o * 0.20)
	_staf(Vector3(-0.5, 0.0, 0), Vector3(2.0, 0.0, 0), 1.0, 0.72, SNAVEL_L, "onder", 0.3)
	_staf(Vector3(2.0, 0.0, 0), Vector3(4.6 + o * 0.2, 0.1, 0), 0.72, 0.30, SNAVEL_L, "onder", 0.3)
	_T = t
	if o > 0.5: _bol(Vector3(4.7, -1.4 - o * 0.12, 0), Vector3(1.5 + o * 0.16, 0.4 + o * 0.38, 1.0 + o * 0.06), KEEL, "keel")
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("oog_ver", Vector3(4.0, 1.0, -2.7))
	_wijs("oog", Vector3(3.9, 1.0, 2.9))
	_wijs("blos", Vector3(3.2, -1.6, 4.1))
	_wijs("blos_ver", Vector3(3.6, -1.6, -3.9))
	if s.has("hoed_in"):                                                                         # blootshoofds: een plukje dat alle kanten op staat
		_T = t
		for q: Array in [[-0.6, 0.0, 0.3], [0.4, 1.3, 1.0], [-1.4, -1.2, -0.9]]: _staf(Vector3(q[0], 4.2, q[1]), Vector3(q[0] - 0.6, 6.6, q[1] + q[2]), 1.0, 0.30, C["d"], "kop", 0.4)
		_T = Transform3D.IDENTITY
		return
	_hoed(t * _stelsel(Vector3(-0.8 - float(s["achterover"]) * 2.4, 3.7 + float(s["hoed"]) - float(s["achterover"]) * 0.8, 0.2), -0.24 - maxf(float(s["hoed"]), 0.0) * 0.05 - float(s["achterover"]), 0.0, 0.13))
	_T = Transform3D.IDENTITY

## De strohoed: een rand die golft en rafelt, met een hap eruit; een deuk en een gat in de bol; een band, en zijn schrijfveer erachter.
func _hoed(t: Transform3D) -> void:
	_T = t
	var n := 26
	for i in n:
		var a := TAU * i / n
		if i in [3, 4]: continue                                         # de hap
		var golf := sin(a * 3.0 + 0.6) * 0.45
		var r: float = 7.3 + [0.0, 0.35, -0.3, 0.15][i % 4]
		_staf(Vector3(cos(a) * 3.6, 0.2, sin(a) * 3.6), Vector3(cos(a) * (r - 0.9), golf * 0.9, sin(a) * (r - 0.9)), 0.95, 0.72, STRO if i % 2 else STRO.lerp(STRO_D, 0.28), "rand", 0.7)
	for q: Array in [[0.55, 8.9, 0.9], [0.98, 7.4, -0.9], [2.6, 9.0, 0.6], [4.9, 8.8, -0.4]]:      # losse sprieten
		_staf(Vector3(cos(q[0]) * 5.6, 0.1, sin(q[0]) * 5.6), Vector3(cos(q[0]) * q[1], q[2], sin(q[0]) * q[1]), 0.42, 0.30, STRO_L, "spriet", 0.0)
	_bus(Vector3(0, 2.1, 0), 2.4, 4.35, 3.8, STRO, "bol", 1.3)
	_bol(Vector3(-0.3, 4.4, 0.2), Vector3(3.5, 1.1, 3.5), STRO, "bol", 0.9)
	_kleur(Vector3(0, 1.15, 0), Vector3(9, 1.15, 9), BAND, "bol")
	_kleur(Vector3(1.5, 3.9, 3.3), Vector3(1.7, 1.15, 1.5), GAT, "bol")      # het gat
	_staf(Vector3(1.2, 4.7, 3.6), Vector3(0.9, 6.0, 4.8), 0.38, 0.28, STRO_L, "spriet", 0.0)
	_staf(Vector3(2.4, 4.7, 3.0), Vector3(3.3, 5.9, 3.8), 0.38, 0.28, STRO_L, "spriet", 0.0)
	# de schrijfveer, schuin achter de band, met een krul aan de punt
	var l: Array = [Vector3(0.6, 1.0, -4.1), Vector3(0.7, 3.4, -5.2), Vector3(0.6, 5.6, -6.2), Vector3(0.0, 7.5, -7.6), Vector3(-1.0, 8.6, -9.4)]
	for i in 4:
		var w: Vector3 = ((l[i + 1] as Vector3) - (l[i] as Vector3)).normalized()
		if i > 0: _blad((l[i] as Vector3).lerp(l[i + 1], 0.5), w, Vector3(1, 0.2, 0.9), Vector3(2.0, [0.0, 1.75, 2.0, 1.45][i], 0.6), VEER, "pen", 0.5)
		if i > 0: _kleur((l[i] as Vector3).lerp(l[i + 1], 0.25) + Vector3(1.3, -0.5, 1.2), Vector3(1.2, 0.34, 1.2), VEER_D, "pen", Vector3(0, 0, 0.4))
		_staf(l[i], l[i + 1], 0.46, 0.40, VEER_D if i == 0 else VEER, "pen", 0.2)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]; r = de lichte ring
	0: [["..rrr..", ".rXXXr.", "rXXooXr", "rXXooXr", "rXXXXXr", "rXoXXXr", ".rXXXr.", "..rrr.."], ["..rr..", ".rXXr.", "rXXoXr", "rXXoXr", "rXXXXr", "rXXXXr", ".rXXr.", "..rr.."]],
	-1: [[".......", "..rrr..", ".rXXXr.", "rXXXXXr", "rXXooXr", "rXXXXXr", ".rXXXr.", "..rrr.."], ["......", "..rr..", ".rXXr.", "rXXXXr", "rXXoXr", "rXXXXr", ".rXXr.", "..rr.."]],
	1: [[".......", "..XXX..", ".XX.XX.", ".X...X.", ".......", ".......", "......."], ["......", "..XX..", ".XXXX.", ".X..X.", "......", "......", "......"]],
	2: [[".......", ".ddddd.", "rdddddr", "rXXooXr", "rXXXXXr", "rXoXXXr", ".rXXXr.", "..rrr.."], ["......", ".dddd.", "rddddr", "rXXoXr", "rXXXXr", "rXXXXr", ".rXXr.", "..rr.."]],
	3: [[".......", ".......", ".......", ".X...X.", ".XX.XX.", "..XXX..", "......."], ["......", "......", "......", ".X..X.", ".XXXX.", "..XX..", "......"]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", "XwwwwwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", "XwwwwX", ".XwwX.", "..XX.."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": INKT, "o": Color.WHITE, "w": Color("#FFFDF4"), "r": RING, "d": C["d"], "p": Color("#E58F72")}
	var oog := int(p["oog"]) if OGEN.has(int(p["oog"])) else 0
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)
