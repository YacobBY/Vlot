# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/specht.gd"
## KRAAI, voor alle spellen: verzamelt alles wat glimt. Warm zwart en slordig: zijn veren steken alle kanten op en er hangt er een voor zijn oog. Om zijn hals een ketting van flessendoppen, en zijn ogen zijn van goud.
## Hij is niet de raaf (die is groot, blauwzwart, en heeft een bril en een tas) en niet de ekster (zwart-wit met een lange staart): Kraai staat rechtop, als iemand in een te ruime jas.
##   glimt (A en B)    hij doet zijn vleugels open als een jas: in de paarse voering hangen een lepel, een klokje, een sleutel, een ring, een munt en een knoop, en alles fonkelt om de beurt.
##                     Ook met glimt_praatA, glimt_praatB en glimt_knipper, om iets aan te bieden
##   poetst (A en B)   hij wrijft een dop op, en houdt hem in het licht
##   kwispel (A en B)  hij schudt met zijn ketting
## Het geraamte, de vleugels en de snavel komen van specht.gd: verander je die, bak de kraai dan ook.

const Z := Color("#4C444C")                    ## zijn zwart: warm, met bruin erin
const Z_D := Color("#3A343D")
const Z_L := Color("#6D626A")                  ## de slordige randjes
const VOER := Color("#85699C")                 ## de voering van zijn jas
const BUIK_K := Color("#746872")               ## zijn buik: een tint lichter, dan zie je zijn vleugels
const BEK := Color("#B3A8AE")
const BEK_D := Color("#877C86")
const GOUD := Color("#F7CE5B")
const GOUD_D := Color("#CF9636")
const ZILVER := Color("#DCE3EC")
const ZILVER_D := Color("#A2AEC0")
const DOPPEN := [Color("#E2503F"), Color("#F5C24A"), Color("#4C95D6"), Color("#E4E9F0"), Color("#5BB06C"), Color("#F08C40"), Color("#D9618F")]
const KOORD := Color("#C9A26B")

func _init(_pak := "") -> void:
	super()
	BOUW = {"hoog": 10.6, "zit": 5.8, "helling": 0.06, "kop": Vector3(1.8, 9.8, 0), "schouder": Vector3(0.0, 3.8, 4.7), "heup": Vector3(-0.2, -4.4, 2.2), "voet": Vector3(0.8, 0.6, 2.8), "draai": 0.14, "knik": -0.16, "scheef": 0.0}

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Z, "d": Z_L, "e": BEK, "l": Color("#F6EBDD")},
		"loop": [1.2, 0.40, 2.4],
		"staat": "twee",
		"huid": Z,
		"plek": "dorpstuin",
		"eigen": {"glimtA": {"oog": 6}, "glimtB": {"oog": 6}, "glimt_knipper": {"oog": 3}, "glimt_praatA": {"oog": 6}, "glimt_praatB": {"oog": 0}, "poetstA": {"oog": -1}, "poetstB": {"oog": 6}, "kwispelA": {"oog": 1}, "kwispelB": {"oog": 0}},
		"ook": {"glimt": "glimtA", "poetst": "poetstA"},
	}

const DOET := {
	"rust": {"scheef": 0.06},
	"knipper": {"scheef": 0.06},
	"kijk": {"kop": [0.2, 0.9, 0.4], "draai": 0.16, "scheef": -0.34, "kuif": 1.3},
	"kwispelA": {"rol": 0.06, "til": 0.9, "kuif": 1.5, "slinger": 1.4, "scheef": 0.16}, "kwispelB": {"rol": -0.06, "til": 0.5, "kuif": 1.1, "slinger": -1.4, "scheef": -0.14},
	"zit": {"stand": "zit", "scheef": 0.06},
	"loopA": {"rol": 0.11, "helt": 0.12, "voetv": [3.0, 1.0, 0.35], "voetd": [-1.8, 0.0, -0.1], "kop": [1.0, -0.4, 0.0], "til": 0.6, "slinger": 0.9}, "loopM": {"op": 0.9, "voetd": [0.6, 1.5, -0.3], "kop": [-0.2, 0.3, 0.0], "til": 1.0}, "loopB": {"rol": -0.11, "helt": 0.12, "voetd": [3.0, 1.0, 0.35], "voetv": [-1.8, 0.0, -0.1], "kop": [1.0, -0.4, 0.0], "til": 0.6, "slinger": -0.9},
	"glimtA": {"helt": -0.06, "kop": [0.0, 0.4, 0.0], "knik": -0.06, "draai": 0.16, "scheef": 0.14, "dicht": [-0.30, 0.02, 1.0], "ver": [0.55, 0.06, 1.0], "kuif": 1.5, "voering": 1, "bek": 0.8, "voetd": [0.0, 0.0, 0.0]},
	"glimtB": {"helt": -0.08, "kop": [0.0, 0.8, 0.0], "knik": -0.10, "draai": 0.16, "scheef": -0.10, "dicht": [-0.30, 0.16, 1.0], "ver": [0.55, 0.20, 1.0], "kuif": 1.7, "voering": 2, "bek": 0.8},
	"glimt_knipper": {"als": "glimtA"}, "glimt_praatA": {"als": "glimtA", "bek": 2.4, "knik": -0.16, "kop": [0.2, 0.9, 0.0], "voering": 2}, "glimt_praatB": {"als": "glimtA", "bek": 0.8, "knik": 0.02},
	"poetstA": {"kop": [0.5, -0.7, 0.0], "knik": 0.26, "ver": [1.0, -0.10, -0.10], "dicht": [1.0, -0.16, -0.34], "ding": "dop"}, "poetstB": {"kop": [0.0, 0.5, 0.0], "knik": -0.10, "ver": [0.85, 0.75, 0.40], "ding": "dop_hoog", "kuif": 1.4, "bek": 0.8},
}

func doe() -> Dictionary: return super().merged(DOET, true)

# ------------------------------------------------------------------------------ lijf

func _romp(t: Transform3D) -> void:
	_T = t
	var b: float = s["bol"]
	_bol(Vector3(-0.2, -0.8, 0), Vector3(5.4 + b * 0.3, 5.3 + b * 0.3, 5.4 + b * 0.5), Z, "lijf")
	_bol(Vector3(0.8, 3.8, 0), Vector3(4.6 + b * 0.3, 4.4, 4.7 + b * 0.4), Z, "lijf", 2.6)
	_kleur(Vector3(4.6, -0.6, 0.2), Vector3(3.8, 5.0, 3.9), BUIK_K, "lijf")
	# losse plukken: op zijn buik lichtere randjes, en opzij veren die uitsteken
	for q: Array in [[4.6, 1.2, 1.6], [5.0, -1.4, -0.6], [4.4, -3.4, 2.2], [3.6, -1.0, 3.9], [4.4, 1.6, -2.4], [3.6, -4.4, -1.6]]:
		_kleur(Vector3(q[0], q[1], q[2]), Vector3(1.6, 0.50, 1.15), Z if absf(q[2]) < 2.0 else Z_L, "lijf", Vector3(0.3, 0, 0.5))
	for q: Array in [[-2.6, 2.0, 4.2, -0.5, -0.9, 0.9], [1.4, -4.2, 4.2, 0.4, -1.0, 0.7], [3.8, -4.0, 1.4, 0.8, -0.9, 0.3], [3.4, -3.8, -2.8, 0.7, -1.0, -0.5], [-4.0, 1.0, 1.4, -1.0, -0.4, 0.2], [-4.2, -1.6, 2.4, -1.0, -0.7, 0.6]]:
		var v := Vector3(q[0], q[1], q[2])
		_staf(v, v + Vector3(q[3], q[4], q[5]).normalized() * 3.0, 1.35, 0.28, Z, "lijf", 0.7)

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(0.8, 5.4, 0), kop + Vector3(-0.3, -0.8, 0), 4.0, 3.9, Z, "lijf", 1.8)

func pootkleur() -> Color: return Color("#A2969E")
func pootmaat() -> Vector2: return Vector2(0.58, 2.8)

## Een slobberbroek van veren.
func _bovenpoot(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_bol(heup + Vector3(0, 0.5, 0), Vector3(2.3, 2.3, 2.1), Z, "lijf", 1.4)
	for i in 3: _staf(heup + Vector3(0.6 - i * 1.1, -0.6, signf(heup.z) * 0.6), heup + Vector3(1.0 - i * 1.5, -2.6, signf(heup.z) * 1.0), 1.0, 0.28, Z, "lijf", 0.5)

## Te weinig veren, en een ervan is geknakt.
func _staart(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var van := t * Vector3(-4.0, -2.8, 0)
	var naar := Vector3(van.x - 5.4, maxf(van.y - 4.0, 1.2) + float(s["op"]) * 0.2, 0) + Vector3(0, float(s["staart"][0]) * 14.0, 0)
	var langs := (naar - van).normalized()
	for i: int in [-2, 1, -1, 0]:
		var w := (langs + Vector3(0, [0.0, 0.10, -0.06, 0.16][absi(i) + (1 if i < 0 else 0)], i * 0.24 * float(s["staart"][1]))).normalized()
		var l: float = van.distance_to(naar) * [0.62, 0.50, 0.46][absi(i)]
		_blad(van + w * l, w, Vector3(0, 0, 1), Vector3(l, 1.35, 0.7), Z_D if i % 2 else Z, "staart%d" % i, 0.0)
	var k := van + (langs + Vector3(0, 0.1, 0.44)).normalized() * 5.2
	_staf(van, k, 1.0, 0.9, Z_D, "staart2")
	_staf(k, k + Vector3(-1.0, 2.6, 1.8), 0.95, 0.35, Z_D, "staart2", 0.3)

# ------------------------------------------------------------------------------ de ketting

## Doppen aan een touwtje, in alle kleuren. Hij slingert mee (`slinger`).
func _kleed(t: Transform3D, _kop_: Vector3) -> void:
	_T = t
	var sl: float = s.get("slinger", 0.0)
	var was := Vector3.ZERO
	var n := 13
	var plek: Array = []
	for i in n:
		var h := lerpf(-PI, PI, i / (n - 1.0))
		var diep := maxf(cos(h), -0.5)
		var nu := Vector3(0.6 + cos(h) * (4.7 + maxf(diep, 0.0) * 0.5), 6.4 - maxf(diep, 0.0) * 3.9 - absf(sin(h)) * 0.2, sin(h) * 4.7 + sl * maxf(diep, 0.0))
		plek.append(nu)
		if i > 0: _staf(was, nu, 0.36, 0.36, KOORD, "koord", 0.1)
		was = nu
	for i: int in [0, 2, 4, 5, 6, 7, 8, 10]:                                                      # vijf van voren, en drie op zijn rug
		var nu: Vector3 = plek[i]
		var uit := Vector3(nu.x - 0.4, 0.4, nu.z).normalized()
		_dop(nu + uit * 0.5 + Vector3(0, -1.0, 0), uit, DOPPEN[{0: 5, 2: 1, 10: 6}.get(i, i - 4)], 1.5, "dop%d" % i)
	_T = Transform3D.IDENTITY

## Een flessendop, plat naar `uit`: een gekleurde schijf met een lichte rand.
func _dop(m: Vector3, uit: Vector3, k: Color, r: float, g: String) -> void:
	var was := _T
	var op := Vector3.UP if absf(uit.y) < 0.9 else Vector3.RIGHT
	var x := op.cross(uit).normalized()
	_T = _T * Transform3D(Basis(x, uit, x.cross(uit)), m)
	_bus(Vector3.ZERO, 0.45, r, r * 0.86, k, g, 0.25)
	_kleur(Vector3(0, 0.5, 0), Vector3(r * 0.52, 0.6, r * 0.52), k.lightened(0.34), g)
	_wijs(g, Vector3(0, 0.6, 0))
	_T = was

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(-0.3, 1.1, 0), Vector3(5.0, 4.6, 5.0), Z, "kop")
	_bol(Vector3(1.9, 0.2, 0), Vector3(3.7, 3.2, 4.1), Z, "kop", 1.6)
	_haren()
	_bekdelen(t, BEK, BEK_D, Vector3(4.6, 0.3, 0), 6.0, 1.85, 0.55, 0.6)
	_staf(Vector3(3.4, 1.9, 0), Vector3(6.0, 1.6, 0), 1.3, 0.6, Z, "borstel")                         # veertjes boven op zijn snavel
	_wijs("kop", Vector3(0, 1.1, 0))
	_wijs("oog_ver", Vector3(4.4, 2.2, -2.3))
	_wijs("oog", Vector3(3.4, 2.1, 3.5))
	_wijs("wang", Vector3(3.0, -0.9, 4.4))
	_wijs("wang_ver", Vector3(3.9, -0.9, -3.8))
	_T = Transform3D.IDENTITY

## Alsof hij net wakker is: alle kanten op, en een veer voor zijn voorhoofd.
const HAREN := [[-3.4, 3.6, 2.2, -1.0, 0.7, 0.5, 4.2], [-3.0, 4.2, -1.6, -0.9, 1.0, -0.5, 4.8], [-1.4, 5.0, 0.8, -0.25, 1.0, 0.25, 5.2], [0.4, 5.0, -1.4, 0.35, 1.0, -0.55, 4.0], [1.0, 4.8, 1.2, 0.8, 0.75, 0.5, 3.6], [-4.4, 1.2, 1.4, -1.0, 0.1, 0.4, 3.6], [-4.2, -0.8, -0.6, -1.0, -0.4, 0.1, 3.4], [-1.6, 2.6, 4.2, -0.5, 0.5, 1.0, 3.0]]

func _haren() -> void:
	var k: float = s["kuif"]
	for i in HAREN.size():
		var q: Array = HAREN[i]
		var v := Vector3(q[0], q[1], q[2])
		var w := Vector3(q[3], float(q[4]) * lerpf(0.25, 1.0, clampf(k, 0.0, 2.0)), q[5]).normalized()
		_staf(v, v + w * float(q[6]) * (0.85 + k * 0.15), 1.35, 0.26, Z if i % 2 == 0 else Z_L, "kop" if i % 2 == 0 else "haar", 0.5)

# ------------------------------------------------------------------------------ zijn vleugels: een jas

func veren() -> Array: return [[[Z_D, Z_D], [Z, Z_L]], Z, Z]
func spanwijdte() -> Array: return [5.4, 3.7, 1.35, 4] if not s.has("voering") else [7.4, 4.3, 1.70, 5]

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	var g := "vleugel%d" % kant
	var til: float = s["til"]
	var m: Vector3 = BOUW["schouder"]
	_T = t * Transform3D(Basis(Vector3.RIGHT, -kant * (0.06 + til * 0.22)), Vector3(m.x - 1.0, m.y, kant * (m.z + 0.2 + til * 0.3 + float(s["bol"]) * 0.4)))
	for i in 3: _blad(Vector3(-2.2 + i * 1.5, -5.6 + i * 0.5, kant * (0.1 + i * 0.1)), Vector3(-0.35 + i * 0.16, -1, kant * (0.10 - i * 0.08)), Vector3(1, 0, 0), Vector3(3.6 - i * 0.3, 1.15, 0.7), Z_D if i != 1 else Z_L, g + "p%d" % (i % 2))
	_blad(Vector3(0.0, -1.7, kant * 0.3), Vector3(-0.16, -1, 0), Vector3(1, 0, 0), Vector3(4.8, 3.1, 1.3), Z, g)
	for q: Array in [[1.2, -1.6, 0.4], [-0.9, -0.6, 0.2], [-0.6, -3.4, 0.5]]: _kleur(Vector3(q[0], q[1], kant * 1.3), Vector3(1.35, 0.42, 1.4), Z_L, g, Vector3(0, 0, q[2]))
	_staf(Vector3(-1.4, 1.6, kant * 0.7), Vector3(-3.4, 2.8, kant * 1.8), 1.1, 0.28, Z, g, 0.5)
	_T = Transform3D.IDENTITY

func _vleugel_open(t: Transform3D, kant: float, w: Vector3) -> void:
	super(t, kant, w)
	if not s.has("voering") or achter: return
	# van voren zie je de binnenkant: een paarse voering, met van alles eraan
	_T = t
	w = w.normalized()
	var kijk := t.basis.inverse() * Vector3(1, 1, 1).normalized()
	var naar := w.cross(kijk).normalized()
	if naar.y > 0.0: naar = -naar
	naar = (naar + kijk * 0.18).normalized()
	var g := "vleugel%d" % kant
	var sm: Vector3 = BOUW["schouder"]
	var m := Vector3(sm.x, sm.y, kant * (sm.z - 0.6))
	_blad(m + w * 6.0 + naar * 2.3 + kijk * 1.0, w, naar, Vector3(6.4, 3.6, 0.8), VOER, g + "voer")
	for i in 3:
		var q := m + w * ((2.6 if kant > 0.0 else 4.0) + i * (3.7 if kant > 0.0 else 3.5)) + naar * (1.3 + (i % 2) * 1.2) + kijk * 2.1
		_schat(q, w, naar, kijk, i if kant > 0.0 else i + 3, kant)
	_T = Transform3D.IDENTITY

## Wat er in zijn jas hangt: 0 een sleutel, 1 een lepel, 2 een klokje; 3 een ring, 4 een munt, 5 een knoop.
func _schat(m: Vector3, _w: Vector3, _naar: Vector3, kijk: Vector3, welke: int, _kant: float) -> void:
	var was := _T
	var op := (_T.basis.inverse() * Vector3.UP)
	op = (op - kijk * op.dot(kijk)).normalized()
	var x := op.cross(kijk).normalized()
	_T = _T * Transform3D(Basis(x, op, kijk), m)
	var g := "schat%d" % welke
	match welke:
		0:
			for i in 6: _staf(Vector3(cos(i * TAU / 6), sin(i * TAU / 6), 0) * 1.25 + Vector3(0, 0.9, 0), Vector3(cos((i + 1) * TAU / 6), sin((i + 1) * TAU / 6), 0) * 1.25 + Vector3(0, 0.9, 0), 0.46, 0.46, GOUD, g, 0.1)
			_staf(Vector3(0, -0.4, 0), Vector3(0, -4.0, 0), 0.48, 0.48, GOUD, g, 0.1)
			_staf(Vector3(0, -3.7, 0), Vector3(1.4, -3.7, 0), 0.44, 0.44, GOUD_D, g, 0.1)
		1:
			_bol(Vector3(0, 0.6, 0), Vector3(1.35, 1.85, 0.7), ZILVER, g)
			_staf(Vector3(0, -0.8, 0), Vector3(0, -4.4, 0), 0.46, 0.55, ZILVER_D, g, 0.2)
		2:
			_bol(Vector3(0, -0.8, 0), Vector3(2.1, 2.1, 0.7), GOUD, g)
			_bol(Vector3(0, -0.8, 0.5), Vector3(1.45, 1.45, 0.6), Color("#FFF8E8"), g + "b")
			_staf(Vector3(0, 1.2, 0), Vector3(0, 2.2, 0), 0.6, 0.5, GOUD_D, g, 0.1)
		3:
			for i in 7: _staf(Vector3(cos(i * TAU / 7), sin(i * TAU / 7), 0) * 1.4, Vector3(cos((i + 1) * TAU / 7), sin((i + 1) * TAU / 7), 0) * 1.4, 0.42, 0.42, GOUD, g, 0.1)
			_bol(Vector3(0, 1.9, 0.2), Vector3(1.0, 0.95, 0.9), Color("#63C7D8"), g + "b")
		4:
			_bol(Vector3.ZERO, Vector3(1.9, 1.9, 0.6), ZILVER, g)
			_kleur(Vector3(0, 0, 0.6), Vector3(0.75, 1.1, 0.8), ZILVER_D, g)
		5:
			_bol(Vector3.ZERO, Vector3(1.8, 1.8, 0.6), Color("#E2503F"), g)
			for q: Vector3 in [Vector3(-0.6, 0.6, 0.6), Vector3(0.6, 0.6, 0.6), Vector3(-0.6, -0.6, 0.6), Vector3(0.6, -0.6, 0.6)]: _kleur(q, Vector3(0.34, 0.34, 0.8), Color("#8E2C30"), g)
	_wijs("fonkel%d" % welke, Vector3(0.9, 1.3, 1.0))
	_T = was

func _dingen(t: Transform3D, kop: Transform3D) -> void:
	match str(s["ding"]):
		"dop":                                     # tussen zijn twee vleugels, voor zijn buik
			_T = t
			_dop(Vector3(9.0, 3.0, 1.6), Vector3(0.5, 0.75, 0.5).normalized(), DOPPEN[0], 2.3, "buit")
		"dop_hoog":
			_T = Transform3D.IDENTITY
			var m: Vector3 = _punt.get("hand-1", kop * Vector3(6, 6, -6)) + Vector3(0.4, 1.6, 0.0)
			_dop(m, (Vector3(1, 0.5, 1) if not achter else Vector3(-1, 0.5, 1)).normalized(), DOPPEN[0], 2.3, "buit")
			_wijs("fonkel9", m + Vector3(1.0, 1.8, -0.6))
		_: super(t, kop)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

## G goud, g goud in de schaduw, X zwart, o glans, L ooglid of lijntje. 6 = zijn ogen fonkelen.
const OOG_K := {
	0: [[".GGGG.", "GGXXXG", "GXXXoG", "GXXXXG", "GXXXXG", ".gggg."], [".GGG.", "GXXXG", "GXXoG", "GXXXG", "GXXXG", ".ggg."]],
	-1: [["LLLLLL", "LLLLLL", "GXXXoG", "GXXXXG", "GXXXXG", ".gggg."], ["LLLLL", "LLLLL", "GXXoG", "GXXXG", "GXXXG", ".ggg."]],
	1: [["......", ".LLLL.", "LL..LL", "L....L", "......"], [".....", ".LLL.", "LL.LL", "L...L", "....."]],
	2: [["......", "LLLLLL", "LLLLLL", "GXXXoG", "GXXXXG", ".gggg."], [".....", "LLLLL", "LLLLL", "GXXoG", "GXXXG", ".ggg."]],
	3: [["......", "......", "......", "LLLLLL", ".LLLL.", "......"], [".....", ".....", ".....", "LLLLL", ".LLL.", "....."]],
	4: [["..GGG..", ".GGGGG.", "GGGGGGG", "GGGXXGG", "GGGXXGG", ".GGGGG.", "..ggg.."], ["..GG..", ".GGGG.", "GGGGGG", "GGXXGG", "GGXXGG", ".GGGG.", "..gg.."]],
	6: [[".GGGG.", "GXXoXG", "GXoooG", "GXXoXG", "GXXXXG", ".gggg."], [".GGG.", "GXoXG", "GoooG", "GXoXG", "GXXXG", ".ggg."]],
}
func ogen_kaart() -> Dictionary: return OOG_K
func oog_kleuren() -> Dictionary: return {"X": Color("#2B2329"), "G": GOUD, "g": GOUD_D, "o": Color.WHITE, "L": Color("#A4949E"), "r": Color("#8A5D68"), "b": Color("#A4949E"), "w": Color("#FFFDF6"), "s": Color("#FFFBE2")}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen_zelf(img, z, o, spiegel)
	var K := oog_kleuren()
	for i in range(4, 9):                          # een lichtje op elke dop
		if _punt.has("dop%d" % i): _erop(img, z, "dop%d" % i, ["o"], K, o, spiegel, Vector2i(1, -1))
	var beurt := int(s.get("voering", 0))
	for i in 6:
		if not _punt.has("fonkel%d" % i): continue
		if (i + beurt) % 2 == 0: _erop(img, z, "fonkel%d" % i, ["..s..", "..s..", "sssss", "..s..", "..s.."], K, o, spiegel, Vector2i.ZERO, true)
		else: _erop(img, z, "fonkel%d" % i, [".s.", "sss", ".s."], K, o, spiegel, Vector2i.ZERO, true)
	if _punt.has("fonkel9"): _erop(img, z, "fonkel9", ["...s...", "...s...", "..sss..", "sssssss", "..sss..", "...s...", "...s..."], K, o, spiegel, Vector2i.ZERO, true)
