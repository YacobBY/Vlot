# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## STOKSTAART, voor alle spellen: uitkijk van beroep. Smal, zandkleurig en kaarsrecht, met een groene pet en een fluitje aan een rood koord. Zijn werk is opletten, en hij let op: maar altijd de verkeerde kant op.
## Dat zit in al zijn houdingen: zijn lijf staat de ene kant op, en zijn kop kijkt de andere kant op (`mis`). Hij wijst ergens naar en kijkt ergens anders. Alleen van schrik, als hij juicht en als hij sip is kijkt hij goed.
##   kijkt (A en B)   hand boven zijn ogen, op zijn tenen: A de ene verkeerde kant op, B de andere
##   fluit (A en B)   zijn wangen bol, en op zijn fluitje
## Waar alles is staat in STIL en DOE. Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const DONKER := Color("#7C5A48")
const MASKER := Color("#8E6A55")
const PET := Color("#4F9A72")
const PET_D := Color("#3B7B5B")
const PET_L := Color("#F4EBD3")
const KOORD := Color("#D9534F")
const FLUIT := Color("#F0C14E")
const KOPER := Color("#E6B455")
const LEER := Color("#8C5A3C")

## op: van de vloer; heup, borst, kop: erbij; knik scheef: van zijn kop; mis: waar hij heen kijkt (0 = goed, 1 = de verkeerde kant); oor; e0 h0 e1 h1: elleboog en hand vanaf de schouder (0 = ver, 1 = dichtbij;
## opzij is naar buiten); v0 v1: voeten; pet: [omhoog, naar voren, scheef]; staart: de drie punten van zijn staart; fluit: het fluitje zit in zijn mond.
const STIL := {"op": 0.0, "heup": [0.0, 0.0, 0.0], "borst": [0.0, 0.0, 0.0], "kop": [0.0, 0.0, 0.0], "knik": 0.02, "scheef": 0.05, "mis": 1.0, "oor": 0.0,
	"e0": [1.2, -4.8, 1.8], "h0": [3.8, -6.6, 0.0], "e1": [1.4, -4.8, 2.0], "h1": [4.4, -6.4, -0.4], "v0": [1.4, 0.0, -2.0], "v1": [0.8, 0.0, 2.2], "pet": [0.0, 0.0, 0.0],
	"staart": [[-4.8, -3.4, 1.6], [-7.4, -5.6, 5.6], [-5.6, -6.0, 10.4]], "stand": "op", "fluit": 0}
const DOE := {
	"kijk": {"kop": [-0.4, 1.4, 0.0], "borst": [0.0, 0.6, 0.0], "knik": -0.14, "scheef": -0.10, "mis": 1.5},
	"praatA": {"kop": [0.0, 0.5, 0.0], "knik": -0.10, "e1": [2.0, -3.4, 3.0], "h1": [5.4, -1.6, 2.6]}, "praatB": {"kop": [0.0, -0.3, 0.0], "knik": 0.10, "e1": [2.0, -3.8, 2.8], "h1": [5.4, -3.4, 2.2]},
	"blijA": {"kop": [0.0, 0.5, 0.6], "knik": -0.08, "scheef": 0.16, "mis": 0.3, "e0": [1.0, -2.0, 4.0], "h0": [2.0, 2.2, 5.6], "e1": [1.2, -2.2, 4.2], "h1": [2.8, 1.6, 5.8]}, "blijB": {"op": 2.2, "kop": [0.0, 0.4, -0.4], "knik": -0.08, "scheef": -0.10, "mis": 0.3, "e0": [1.0, -1.4, 4.2], "h0": [2.0, 3.6, 5.4], "e1": [1.2, -1.6, 4.4], "h1": [2.8, 3.0, 5.6], "v0": [1.0, 0.0, -1.8], "v1": [0.2, 0.8, 2.0], "staart": [[-4.4, -1.6, 0.4], [-8.0, -2.0, 1.6], [-11.0, 0.6, 3.2]]},
	"juichA": {"op": 6.0, "borst": [0.0, 1.0, 0.0], "kop": [0.0, 1.0, 0.0], "knik": -0.16, "scheef": 0.0, "mis": 0.0, "e0": [0.6, 2.0, 3.4], "h0": [1.0, 8.2, 4.6], "e1": [0.6, 1.8, 3.8], "h1": [1.6, 7.8, 5.6], "v0": [3.0, 1.4, -2.2], "v1": [-2.2, 0.2, 2.4], "pet": [2.4, 0.0, 0.12], "staart": [[-4.6, 1.0, 0.0], [-8.0, 4.4, 0.6], [-9.4, 9.4, 1.0]]},
	"juichB": {"heup": [0.0, -0.8, 0.0], "borst": [0.0, -0.6, 0.0], "knik": -0.10, "scheef": 0.10, "mis": 0.0, "e0": [0.8, 0.6, 4.0], "h0": [1.6, 5.4, 6.4], "e1": [0.8, 0.4, 4.2], "h1": [2.4, 5.0, 6.8], "v0": [1.8, 0.0, -2.8], "v1": [0.6, 0.0, 3.0], "pet": [0.4, 0.0, -0.06], "staart": [[-4.6, 0.0, 0.2], [-8.4, 2.0, 1.4], [-10.6, 6.0, 2.4]]},
	"schrikA": {"op": 3.6, "borst": [-0.3, 1.8, 0.0], "kop": [-0.8, 2.2, 0.0], "knik": -0.08, "scheef": -0.05, "mis": 0.0, "e0": [0.8, -1.0, 4.2], "h0": [2.4, 3.6, 5.2], "e1": [1.0, -1.2, 4.4], "h1": [3.2, 3.0, 5.0], "v0": [2.6, 0.6, -2.8], "v1": [-1.0, 0.0, 3.0], "pet": [5.0, 0.4, 0.22], "staart": [[-4.8, 0.6, 0.0], [-9.0, 1.4, 0.4], [-13.0, 2.2, 0.8]]},
	"schrikB": {"borst": [-0.2, 1.0, 0.0], "kop": [-0.6, 1.2, 0.0], "knik": -0.04, "scheef": -0.05, "mis": 0.0, "e0": [1.0, -2.4, 4.0], "h0": [3.4, 0.8, 4.2], "e1": [1.2, -2.6, 4.0], "h1": [4.2, 0.2, 3.8], "v0": [2.0, 0.0, -2.6], "v1": [0.2, 0.0, 2.8], "pet": [0.8, 0.0, 0.16], "staart": [[-4.8, -0.6, 0.0], [-8.8, -1.0, 1.0], [-12.4, 0.0, 2.2]]},
	"sip": {"heup": [0.0, -0.6, 0.0], "borst": [0.6, -2.0, 0.0], "kop": [1.8, -3.4, 0.0], "knik": 0.40, "scheef": 0.08, "mis": 0.0, "oor": 0.6, "e0": [0.6, -5.0, 0.8], "h0": [1.8, -9.6, 0.8], "e1": [0.6, -5.0, 1.0], "h1": [2.2, -9.6, 0.8], "pet": [0.0, 0.5, 0.0]},
	"wijs": {"kop": [-0.2, 0.5, 0.0], "knik": -0.06, "scheef": 0.08, "e0": [4.2, -0.6, 1.6], "h0": [10.4, 1.4, 1.0], "e1": [0.4, -4.8, 2.6], "h1": [1.0, -7.2, 3.4]},
	"wuifA": {"kop": [-0.1, 0.3, 0.0], "scheef": 0.12, "e0": [1.0, 0.4, 4.0], "h0": [1.8, 6.6, 5.0]}, "wuifB": {"kop": [-0.1, 0.3, 0.0], "scheef": -0.04, "e0": [1.0, 0.0, 4.2], "h0": [3.2, 5.4, 7.6]},
	"loopA": {"kop": [0.5, -0.1, 0.0], "borst": [0.4, 0.0, 0.0], "v0": [4.4, 0.0, -2.0], "v1": [-3.2, 1.0, 2.2], "h0": [2.6, -6.8, 0.6], "staart": [[-4.4, -1.8, 0.6], [-8.4, -3.2, 1.8], [-12.0, -1.8, 3.4]]}, "loopM": {"op": 0.5, "kop": [0.2, 0.3, 0.0], "v0": [1.2, 0.0, -2.0], "v1": [1.0, 2.0, 2.2], "staart": [[-4.4, -1.6, 0.4], [-8.4, -2.8, 1.0], [-12.0, -1.0, 1.6]]}, "loopB": {"kop": [0.5, -0.1, 0.0], "borst": [0.4, 0.0, 0.0], "v0": [-3.2, 1.0, -2.0], "v1": [4.4, 0.0, 2.2], "h1": [3.0, -6.8, 0.2], "staart": [[-4.4, -1.8, 0.0], [-8.4, -3.2, -0.4], [-12.0, -1.8, 0.0]]},
	"hap1": {"heup": [-0.8, -0.8, 0.0], "borst": [3.4, -3.6, 0.0], "kop": [5.4, -8.4, 0.0], "knik": 0.50, "scheef": 0.0, "mis": 0.0, "e0": [2.4, -4.2, 1.2], "h0": [5.0, -6.8, -0.4], "e1": [2.6, -4.2, 1.4], "h1": [5.4, -6.8, -0.4]}, "hap2": {"heup": [-1.0, -1.0, 0.0], "borst": [4.0, -4.8, 0.0], "kop": [6.0, -11.2, 0.0], "knik": 0.62, "scheef": 0.04, "mis": 0.0, "e0": [2.4, -4.2, 1.2], "h0": [5.0, -6.4, -0.4], "e1": [2.6, -4.2, 1.4], "h1": [5.4, -6.4, -0.4]},
	"zit": {"stand": "zit", "e0": [2.0, -5.0, 1.6], "h0": [5.6, -6.6, 1.6], "e1": [2.0, -5.0, 1.8], "h1": [5.6, -6.6, 1.8]}, "slaaptA": {"stand": "zit", "kop": [1.2, -2.2, 0.0], "knik": 0.36, "scheef": 0.16, "mis": 0.35, "oor": 0.4, "pet": [-0.8, 1.8, 0.0], "e0": [1.6, -4.8, 1.2], "h0": [4.4, -6.4, -0.6], "e1": [1.6, -4.8, 1.4], "h1": [4.8, -6.6, -0.8]},
	"slaaptB": {"stand": "zit", "adem": 0.5, "kop": [1.3, -2.7, 0.0], "knik": 0.42, "scheef": 0.18, "mis": 0.35, "oor": 0.4, "pet": [-0.9, 1.9, 0.0], "e0": [1.6, -4.8, 1.3], "h0": [4.6, -6.4, -0.5], "e1": [1.6, -4.8, 1.5], "h1": [5.0, -6.6, -0.7]},
	"kijktA": {"op": 0.0, "borst": [-0.6, 1.0, 0.4], "kop": [-0.6, 0.8, 0.8], "knik": -0.06, "scheef": 0.06, "mis": 1.45, "kijker": 1, "tenen": 1},
	"kijktB": {"op": 0.0, "borst": [-0.4, 1.4, -0.4], "kop": [-0.8, 1.0, -0.6], "knik": -0.34, "scheef": -0.06, "mis": -0.78, "kijker": 1, "tenen": 1},
	"fluitA": {"borst": [-0.4, 0.4, 0.0], "kop": [-0.6, 0.8, 0.0], "knik": -0.10, "scheef": 0.04, "mis": 0.15, "e1": [3.2, -3.0, 3.0], "h1": [7.2, 4.6, -0.8], "fluit": 1}, "fluitB": {"borst": [0.8, 0.0, 0.0], "kop": [1.2, -0.4, 0.0], "knik": 0.12, "scheef": -0.02, "mis": 0.15, "e1": [3.4, -3.0, 3.0], "h1": [7.0, 3.6, -0.8], "pet": [0.9, 0.0, 0.08], "fluit": 2, "staart": [[-4.6, 0.0, 0.0], [-8.4, 2.4, 0.4], [-10.4, 7.0, 0.8]]},
}

func _init(_pak := "") -> void:
	groot = 0.98
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#DDB88B"), "d": Color("#C0936A"), "e": Color("#E8AE97"), "l": Color("#FBEDD6"), "t": DONKER},
		"loop": [1.5, 0.36, 2.4],
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"kijktA": {"oog": 3}, "kijktB": {"oog": 3, "mond": 1}, "fluitA": {"oog": 0, "mond": 0}, "fluitB": {"oog": 1, "mond": 0}},
		"ook": {"kijkt": "kijktA", "fluit": "fluitA"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)
static func _v3(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])

# ------------------------------------------------------------------------------ het hele dier

const ACHTER := 1.0
var om := false                    ## hij kijkt de andere kant op: dan is het andere oog het dichtst bij

func model() -> void:
	var s := doet
	var zit: bool = s["stand"] == "zit"
	var adem: float = s.get("adem", 0.0)
	var heup := Vector3(-0.8 + ACHTER, (7.0 if not zit else 4.0) + float(s["op"]) + (1.0 if s.has("tenen") else 0.0), 0) + _v3(s["heup"])
	var borst := heup + Vector3(0.7, 12.4, 0) + _v3(s["borst"])
	var kop := borst + Vector3(1.0, 10.4, 0) + _v3(s["kop"])
	_romp(heup, borst, kop, adem)
	for i in 2: _been(i, heup, s, zit)
	_staart(heup, s, zit)
	var mis: float = s["mis"]
	om = mis > 0.6
	var draai := 0.55 + 0.64 * mis if not achter else -0.34 - 1.10 * mis
	var t := _stelsel(kop, s["knik"], draai, s["scheef"] * (1.0 if not om else -1.0))
	_kop(t, s)
	_koord(borst, kop, t, s)
	# wat hij vasthoudt: zijn handen gaan erheen
	var vast := {}
	if s.has("kijker"): vast = {0: t * Vector3(8.4, -0.9, 1.5 * (1.0 if not om else -1.0)), 1: t * Vector3(11.4, -1.1, 2.4 * (1.0 if not om else -1.0))}
	elif int(s["fluit"]) > 0: vast = {1: t * Vector3(8.0, -4.6, 1.0)}
	for i in 2: _arm(i, borst, s, vast.get(i))
	_T = Transform3D.IDENTITY
	_wijs("rug", borst + Vector3(-4.0, 0, 0))
	_ruim.assign([Vector3(-12, 34, 0), Vector3(12, 0, 0)])

func _romp(heup: Vector3, borst: Vector3, kop: Vector3, adem: float) -> void:
	_T = Transform3D.IDENTITY
	var k: Color = C["b"]
	_bol(heup + Vector3(0, 0.4, 0), Vector3(4.3 + adem * 0.4, 4.4, 4.6 + adem * 0.3), k, "lijf")
	_staf(heup + Vector3(0, 1.0, 0), borst, 4.0 + adem * 0.3, 3.4, k, "lijf", 1.5)
	_staf(borst, kop + Vector3(-0.8, -2.4, 0), 3.4, 2.7, k, "lijf", 1.5)
	var m := (heup + borst) * 0.5
	var a1 := (borst - heup).normalized()         # alles ligt langs zijn rug, ook als hij bukt
	var a2 := (kop - borst).normalized()
	var v1 := Vector3(a1.y, -a1.x, 0)
	var v2 := Vector3(a2.y, -a2.x, 0)
	_kleur(m + v1 * 4.0 + a1 * 0.4, Vector3(2.9, 9.0, 3.1), C["l"], "lijf", Vector3(0, 0, atan2(a1.y, a1.x) - PI / 2.0))
	_kleur(borst + a2 * 3.0 + v2 * 3.3, Vector3(2.8, 6.0, 2.5), C["l"], "lijf", Vector3(0, 0, atan2(a2.y, a2.x) - PI / 2.0))
	for i in 5: _kleur(heup.lerp(borst, 0.12 + i * 0.22) - v1 * 4.0, Vector3(3.6, 0.52, 5.2), C["d"], "lijf", Vector3(0, 0, atan2(a1.y, a1.x) - PI / 2.0 + 0.16))      # streepjes op zijn rug

func _been(i: int, heup: Vector3, s: Dictionary, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var g := "been%d" % i
	var k: Color = C["b"]
	if zit:                                       # op zijn billen, benen vooruit, voetzolen naar je toe
		var vt := Vector3(8.0 + ACHTER, 1.4, kant * 4.6)
		_staf(heup + Vector3(0.8, -1.4, kant * 2.6), vt + Vector3(-1.0, 0.2, 0), 2.6, 1.5, k, g)
		_blad(vt + Vector3(0.4, 1.0, 0), Vector3(0.1, 1, 0), Vector3(0, 0, 1), Vector3(2.3, 1.35, 0.95), C["d"], g + "v", 0.0)
		return
	var voet := _v3(s["v%d" % i]) + Vector3(ACHTER - 0.6, float(s["op"]), 0)
	var van := heup + Vector3(0, -1.6, kant * 2.1)
	var enkel := voet + Vector3(-0.4, 1.3 if not s.has("tenen") else 2.4, 0)
	var knie := van.lerp(enkel, 0.5) + Vector3(1.2, 0.2, kant * 0.3)
	_staf(van, knie, 2.5, 1.7, k, g)
	_staf(knie, enkel, 1.7, 1.25, k, g, 0.4)
	_staf(enkel + Vector3(0, -0.4, 0), voet + Vector3(2.9, 0.8, kant * 0.3), 1.25, 0.95, C["d"], g, 0.3)

## Lang en dun, met een donkere punt. Hij leunt erop, als op een krukje.
func _staart(heup: Vector3, s: Dictionary, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	var van := heup + Vector3(-2.8, -1.6, 0)
	var q: Array = s["staart"] if not zit else [[-4.0, -1.0, 1.6], [-5.6, -1.6, 6.0], [-2.6, -1.6, 9.4]]
	var l: Array[Vector3] = [van]
	for w: Array in q:
		var m := heup + Vector3(w[0], float(w[1]) + 0.2, w[2])
		if s["stand"] != "zit" and float(s["op"]) < 1.5: m.y = maxf(m.y, 1.0)
		m.y = maxf(m.y, 0.9)
		l.append(m)
	var was := van
	for i in 9:
		var u := (i + 1) / 9.0 * 3.0
		var a := mini(int(u), 2)
		var nu := l[a].cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, 3)], u - a)
		_staf(was, nu, lerpf(1.5, 0.9, i / 9.0), lerpf(1.5, 0.9, (i + 1) / 9.0), C["b"] if i < 7 else DONKER, "staart", 0.2)
		was = nu
	_bol(was, Vector3.ONE * 1.05, DONKER, "staart", 0.3)

func _arm(i: int, borst: Vector3, s: Dictionary, vast: Variant = null) -> void:
	_T = Transform3D.IDENTITY
	var kant := -1.0 if i == 0 else 1.0
	var g := "arm%d" % i
	var k: Color = C["b"]
	var sch := borst + Vector3(0.6, 1.0, kant * 2.9)
	var e := _v3(s["e%d" % i])
	var h := _v3(s["h%d" % i])
	var el := sch + Vector3(e.x, e.y, e.z * kant)
	var ha := sch + Vector3(h.x, h.y, h.z * kant)
	if vast != null:
		ha = vast
		el = (sch + ha) * 0.5 + Vector3(0, -2.6, kant * 1.6)
	_staf(sch, el, 1.7, 1.35, k, g)
	_staf(el, ha, 1.35, 1.1, k, g, 0.4)
	var r := (ha - el).normalized()
	_staf(ha - r * 0.2, ha + r * 1.1, 1.2, 1.15, DONKER, g, 0.3)
	if i == 1: _wijs("hand", ha + r * 1.4)

## Een rood koord om zijn nek met een geel fluitje: op zijn borst, of in zijn mond. Het koord ligt om zijn nek hoe die ook staat, en het fluitje hangt recht naar beneden.
func _koord(borst: Vector3, kop: Vector3, t: Transform3D, s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var as_ := (kop - borst).normalized()
	var voor := Vector3(as_.y, -as_.x, 0).normalized()
	var n := borst + as_ * 4.4
	var l: Array[Vector3] = []
	for i in 9:
		var h := TAU * i / 8.0
		l.append(n + (voor * cos(h) + Vector3(0, 0, 1) * sin(h)) * 3.35 - as_ * 0.9 * cos(h))
	for i in 8: _staf(l[i], l[i + 1], 0.45, 0.45, KOORD, "koord", 0.2)
	var m := n + voor * 3.6 + Vector3(0.5, -4.0, 0.5)
	if s["stand"] == "zit" or absf(as_.y) < 0.9: m = n + voor * 3.2 + Vector3(1.0, -3.6, 0.5)
	if int(s["fluit"]) > 0: m = t * Vector3(7.6, -2.6, 0.2)
	m.y = maxf(m.y, 1.6)
	for i: int in [7, 1]: _staf(l[i], m + Vector3(0, 0.6, 0), 0.45, 0.45, KOORD, "koord", 0.2)
	var r := Vector3(0.3, 0, 1).normalized() if int(s["fluit"]) == 0 else (t.basis * Vector3(1, 0.1, 0)).normalized()
	_bol(m, Vector3.ONE * 1.35, FLUIT, "fluit")
	_staf(m + Vector3(0, 0.5, 0), m + Vector3(0, 0.5, 0) + r * 2.2, 0.8, 0.7, FLUIT, "fluit", 0.2)
	_kleur(m + Vector3(0, 1.1, 0) + r * 0.4, Vector3.ONE * 0.62, Color("#8E6A2E"), "fluit")
	_wijs("fluit", m)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var k: Color = C["b"]
	var open: float = {1: 0.8, 3: 1.5, 4: 1.0}.get(int(p["mond"]), 0.0)
	var bol_ := int(s["fluit"])
	_bol(Vector3(0, 0, 0), Vector3(4.2, 4.0, 4.3), k, "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.2, -1.6, kant * (1.9 + 0.7 * bol_)), Vector3(2.6 + 0.3 * bol_, 2.3 + 0.3 * bol_, 2.2 + 0.35 * bol_), C["l"], "kop", 1.0)
	_staf(Vector3(2.0, -0.9, 0), Vector3(5.5, -2.0, 0), 2.3, 1.35, C["l"], "kop", 1.0)
	_kleur(Vector3(4.6, 0.6, 0), Vector3(3.4, 1.5, 1.2), k, "kop")                                                 # de rug van zijn neus
	_bol(Vector3(3.6, -2.9 - open, 0), Vector3(2.1, 1.1, 1.6), C["l"], "kop", 0.6)
	for kant: float in [-1.0, 1.0]:
		_kleur(Vector3(2.9, 0.5, kant * 2.7), Vector3(2.1, 2.2, 1.9), MASKER, "kop", Vector3(kant * 0.3, 0, 0))      # donker om zijn ogen
		_bol(Vector3(-0.9, 0.7 - float(s["oor"]) * 1.2, kant * 4.2), Vector3(1.5, 1.7, 0.95), DONKER, "oor%d" % kant)
	_pet(s)
	_T = t
	var z := 1.0 if not om else -1.0
	if s.has("kijker"):                           # een koperen verrekijker, voor een oog
		var w := 2.5 * z
		for q: Array in [[4.6, 8.0, 1.15, KOPER], [7.6, 11.4, 1.5, LEER], [11.2, 14.6, 1.85, KOPER]]: _staf(Vector3(q[0], 0.5, w), Vector3(q[1], 0.5, w), q[2], q[2], q[3], "kijker%d" % int(q[0]))
		_kleur(Vector3(16.6, 0.5, w), Vector3(1.0, 1.4, 1.4), Color("#BFE3EE"), "kijker11")
	_wijs("oog_ver", Vector3(3.4, 0.5, -2.6 * z))
	_wijs("oog", Vector3(3.1, 0.5, 2.9 * z))
	_wijs("neus", Vector3(6.7, -1.6, 0))
	_wijs("bek", Vector3(5.4, -3.0, 0))
	_wijs("wang", Vector3(2.6, -2.2, 3.4 * z))
	_wijs("wang_ver", Vector3(3.0, -2.2, -3.2 * z))

## Een groene pet met een klep, een lichte bies en een geel speldje.
func _pet(s: Dictionary) -> void:
	var q: Array = s["pet"]
	_T = _T * _stelsel(Vector3(float(q[1]) - 0.9, 3.7 + float(q[0]), 0), -0.10, 0.0, q[2])
	_bus(Vector3(0, 0.3, 0), 0.8, 4.2, 4.1, PET_L, "petband", 0.5)
	_bus(Vector3(-0.1, 1.9, 0), 1.35, 4.3, 4.7, PET, "pet", 0.9)
	_bol(Vector3(-0.2, 3.3, 0), Vector3(3.9, 0.9, 3.9), PET, "pet", 0.5)
	_bol(Vector3(-0.2, 4.2, 0), Vector3(0.8, 0.6, 0.8), PET_D, "petknop")
	_blad(Vector3(4.5, 0.1, 0), Vector3(1, -0.05, 0), Vector3(0, 0, 1), Vector3(2.2, 3.5, 0.55), PET_D, "klep", 0.0)
	_wijs("speld", Vector3(4.6, 1.9, 0))

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]. w = wit: zo zie je welke kant hij op kijkt
	0: [[".XXX.", "XXXoX", "XXXXX", "XXXXX", ".XXX."], [".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["MMMMM", "XXXXX", "XXXoX", "XXXXX", ".XXX."], ["MMMM", "XXXX", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["MMMMM", "MMMMM", "XXXoX", "XXXXX", ".XXX."], ["MMMM", "MMMM", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], [".XX.", "XwwX", "XwwX", "XwXX", "XwXX", "XwwX", ".XX."]],
}
const MOND_RIJ := {0: [".ll."], 1: ["mmm", ".t."], 2: [".ll.", "l..l"], 3: ["mmmm", "mttm", ".mm."], 4: [".mm.", "mmmm", ".mm."]}

## Kijkt hij de verkeerde kant op, dan wordt alles in zijn gezicht gespiegeld. De glans blijft altijd rechtsboven.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, glans := false) -> void:
	if (spiegel if glans else om): rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, Vector2i(-schuif.x if om else schuif.x, schuif.y))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var K := {"X": Color("#33261F"), "o": Color.WHITE, "w": Color("#FFFDF6"), "M": MASKER.darkened(0.08), "r": Color("#F0A58E"), "N": Color("#4A352C"), "l": Color("#9A6E58"), "m": MOND, "t": TONG, "y": FLUIT, "Y": FLUIT.darkened(0.25)}
	if oog != 4:
		_rij(img, z, "wang", ["rr", "rr"], K, o, spiegel)
		_rij(img, z, "wang_ver", ["r", "r"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel, Vector2i.ZERO, true)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel, Vector2i.ZERO, true)
	_rij(img, z, "speld", ["yy", "yY"], K, o, spiegel)
	_rij(img, z, "neus", ["NNN", "NNN", ".N."], K, o, spiegel)
	if int(doet["fluit"]) == 0: _rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel, Vector2i(0, 1 if int(p["mond"]) in [1, 3, 4] else 0))

## {bek, rug, hand, fluit}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "hand": [], "fluit": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
