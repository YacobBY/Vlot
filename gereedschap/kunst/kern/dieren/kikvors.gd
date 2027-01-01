# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## KIKVORS, een reus van een oude brulkikker: de orgelspeler van de haven. Breed, groenbruin en vol wratten, met grijze wenkbrauwen, zware oogleden over gouden ogen, en een wijnrood vest dat al jaren te klein is. Hij hupt niet als een kikkertje: hij ploft.
##   zwelt (A en B)     zijn grapje: eerst zijn keel, dan hij helemaal, en de knopen springen van zijn vest
##   speelt (A en B)    zijn vingers lopen over een orgel dat er niet staat, met zijn ogen dicht
##   brult (A en B)     de laagste noot van de haven: zijn bek wijd open
## In het water is hij kikvors@water (alleen zijn ogen en zijn kruin steken eruit), en met een draaiorgel op zijn buik kikvors@orgel: die twee erven alles van hier.
## Bij hap1 schiet zijn tong uit naar een vlieg. Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel (recht opzij 2,1). Hij is een reus door grotere maten, niet door `groot`.

const VEST := Color("#9C4454")
const VEST_D := Color("#762F42")
const GOUD := Color("#F6CD5A")
const IRIS := Color("#F4CF62")
const BRAUW := Color("#EFE9DC")
const LIJN := Color("#565233")
const KEELGAT := Color("#7C3444")
const TONG_K := Color("#EE8C9C")

## Een arm: [elleboog x y z, hand x y z, waar de vingers heen wijzen x y z]; z = naar buiten.
const BUIK := [6.0, 8.8, 15.2, 11.4, 6.6, 8.0, 0.15, -0.20, -1.0]
const VLOER := [6.6, 8.0, 14.8, 9.8, 1.7, 11.4, 0.8, -0.1, 0.45]
## op: van de vloer; plof: hoe plat hij zakt (en hoe breed hij dan wordt); helt: voorover; rol: opzij; draai: erbij, naar de kijker; kop: [vooruit, omhoog, opzij] vanaf rust; keel: hoe bol zijn keel staat (1 = gewoon); bek: hoe ver open;
## dik: hoe ver hij opgeblazen is; ver en dicht: de armen; poot: hoe ver zijn achterpoten gestrekt zijn; lid: hoe ver zijn oogleden hangen (0 tot 1); blik: [opzij, omhoog] van zijn ogen in beeldpunten; knoop: 1 = er vliegen knopen; tong: 1 = zijn tong is uit.
const STIL := {"op": 0.0, "plof": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0, 0.0], "keel": 1.0, "bek": 0.0, "dik": 0.0, "ver": BUIK, "dicht": BUIK, "poot": 0.0, "lid": 0.46, "blik": [0, 0], "knoop": 0, "tong": 0, "lach": 1.0, "noot": 0}
const DOE := {
	"kijk": {"draai": -0.16, "kop": [0.0, 0.5, -0.8], "lid": 0.28, "blik": [2, -1], "rol": 0.03},
	"praatA": {"bek": 1.7, "keel": 1.2, "kop": [0.0, 0.2, 0.0], "ver": [7.4, 10.4, 15.6, 11.6, 13.6, 15.4, 0.5, 0.7, 0.5], "lid": 0.4},
	"praatB": {"bek": 0.15, "keel": 0.9, "kop": [0.2, -0.2, 0.0], "ver": [7.4, 9.6, 15.6, 12.2, 11.0, 15.4, 0.8, 0.2, 0.5], "lid": 0.5},
	"blijA": {"rol": 0.06, "keel": 1.3, "kop": [0.0, 0.3, 0.9], "lach": 2.0}, "blijB": {"rol": -0.06, "keel": 1.1, "kop": [0.0, 0.8, -0.9], "lach": 2.0, "plof": -0.4},
	"juichA": {"op": 3.0, "plof": -0.8, "bek": 2.0, "keel": 1.3, "kop": [0.0, 1.0, 0.0], "ver": [5.0, 16.0, 16.6, 6.0, 23.4, 18.0, 0.1, 1.0, 0.3], "dicht": [5.0, 16.0, 16.6, 6.0, 23.4, 18.0, 0.1, 1.0, 0.3], "poot": 0.5, "lach": 2.0},
	"juichB": {"plof": 1.4, "bek": 1.3, "keel": 1.1, "ver": [5.0, 14.0, 17.0, 7.0, 19.0, 20.0, 0.2, 0.8, 0.8], "dicht": [5.0, 14.0, 17.0, 7.0, 19.0, 20.0, 0.2, 0.8, 0.8], "lach": 2.0},
	"schrikA": {"op": 2.6, "plof": -1.0, "bek": 1.2, "keel": 0.7, "kop": [-0.6, 1.4, 0.0], "ver": [7.0, 12.6, 14.6, 11.0, 17.0, 12.6, 0.2, 1.0, 0.1], "dicht": [7.0, 12.6, 14.6, 11.0, 17.0, 12.6, 0.2, 1.0, 0.1], "poot": 0.4, "lid": 0.0, "lach": 0.0},
	"schrikB": {"plof": 0.6, "bek": 0.8, "keel": 0.8, "kop": [-0.6, 0.4, 0.0], "ver": [7.2, 11.6, 14.0, 12.0, 14.2, 9.6, 0.2, 1.0, -0.2], "dicht": [7.2, 11.6, 14.0, 12.0, 14.2, 9.6, 0.2, 1.0, -0.2], "lid": 0.0, "lach": 0.0},
	"sip": {"plof": 1.6, "helt": 0.05, "kop": [0.8, -1.8, 0.0], "keel": 0.6, "ver": VLOER, "dicht": VLOER, "lid": 0.66, "lach": -1.6, "blik": [0, 1]},
	"wijs": {"rol": -0.03, "ver": [7.0, 11.6, 16.6, 10.6, 13.0, 21.6, 0.5, 0.10, 1.0], "lid": 0.36, "blik": [2, 0], "kop": [0.0, 0.4, -0.5]},
	"wuifA": {"ver": [5.6, 14.6, 17.0, 7.0, 21.4, 18.6, 0.1, 1.0, 0.7], "rol": 0.03, "lach": 1.6}, "wuifB": {"ver": [5.6, 14.6, 16.6, 7.0, 21.8, 16.0, 0.1, 1.0, -0.3], "rol": 0.01, "lach": 1.6},
	"zit": {"plof": 1.2, "ver": VLOER, "dicht": VLOER},
	"loopA": {"plof": 1.5, "helt": 0.08, "ver": VLOER, "dicht": VLOER, "kop": [0.8, -0.4, 0.0], "keel": 0.9},
	"loopM": {"op": 3.4, "plof": -1.0, "helt": -0.04, "poot": 1.0, "ver": [7.0, 11.0, 15.4, 12.0, 7.0, 13.0, 0.8, -0.6, 0.2], "dicht": [7.0, 11.0, 15.4, 12.0, 7.0, 13.0, 0.8, -0.6, 0.2], "kop": [0.4, 0.8, 0.0], "lid": 0.35},
	"loopB": {"plof": 2.0, "helt": 0.03, "ver": VLOER, "dicht": VLOER, "kop": [0.2, -0.8, 0.0], "keel": 1.25, "lid": 0.6},
	"hap1": {"helt": 0.05, "bek": 1.7, "keel": 0.8, "tong": 1, "lid": 0.2, "blik": [1, 0]}, "hap2": {"keel": 1.15, "bek": 0.0, "kop": [0.0, 0.3, 0.0], "lach": 2.0, "plof": 0.5},
	"slaaptA": {"plof": 2.4, "kop": [0.8, -2.2, 0.0], "keel": 0.9, "ver": [7.2, 8.0, 14.6, 12.0, 7.6, 6.0, 0.1, -0.2, -1.0], "dicht": [7.2, 8.0, 14.6, 12.0, 7.6, 6.0, 0.1, -0.2, -1.0], "lach": 0.6},
	"slaaptB": {"plof": 2.0, "kop": [0.8, -1.6, 0.0], "keel": 1.3, "ver": [7.2, 8.4, 14.8, 12.4, 8.2, 6.2, 0.1, -0.2, -1.0], "dicht": [7.2, 8.4, 14.8, 12.4, 8.2, 6.2, 0.1, -0.2, -1.0], "lach": 0.6, "bek": 0.2},
	"zweltA": {"keel": 1.75, "dik": 0.5, "kop": [-0.5, 1.4, 0.0], "lid": 0.1, "lach": 0.0, "plof": -0.4, "ver": [5.6, 11.0, 17.0, 10.6, 11.0, 12.6, 0.3, -0.3, -0.5], "dicht": [5.6, 11.0, 17.0, 10.6, 11.0, 12.6, 0.3, -0.3, -0.5]},
	"zweltB": {"keel": 2.35, "dik": 1.0, "kop": [-1.2, 3.0, 0.0], "lid": 0.0, "lach": 0.0, "plof": -0.6, "ver": [3.0, 15.0, 20.0, 4.0, 17.0, 25.0, 0.1, 0.5, 1.0], "dicht": [3.0, 15.0, 20.0, 4.0, 17.0, 25.0, 0.1, 0.5, 1.0], "knoop": 1},
	"speeltA": {"helt": 0.04, "rol": 0.05, "kop": [0.2, 0.0, 0.9], "ver": [7.6, 11.0, 16.0, 13.4, 13.6, 10.4, 0.5, -0.9, -0.3], "dicht": [7.6, 9.6, 16.0, 13.4, 10.4, 9.6, 0.5, -0.9, -0.3], "keel": 0.9, "lach": 1.8, "noot": 1},
	"speeltB": {"helt": 0.04, "rol": -0.05, "kop": [0.2, 0.5, -0.9], "ver": [7.6, 9.6, 16.0, 13.4, 10.4, 8.4, 0.5, -0.9, -0.3], "dicht": [7.6, 11.0, 16.0, 13.4, 13.6, 12.0, 0.5, -0.9, -0.3], "keel": 1.1, "lach": 1.8, "noot": 2},
	"brultA": {"bek": 0.5, "keel": 1.7, "dik": 0.3, "kop": [-0.4, 1.0, 0.0], "lid": 0.3}, "brultB": {"bek": 2.6, "keel": 1.3, "dik": 0.1, "kop": [-0.6, 2.2, 0.0], "helt": -0.04, "ver": [7.0, 11.0, 16.4, 10.6, 9.6, 14.0, 0.4, -0.5, -0.5], "dicht": [7.0, 11.0, 16.4, 10.6, 9.6, 14.0, 0.4, -0.5, -0.5]},
}

func _init(_pak := "") -> void:
	groot = 0.96
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#94995A"), "d": Color("#73713F"), "e": Color("#B9B672"), "l": Color("#F1E8BE"), "t": Color("#A6A765")},
		"loop": [1.5, 0.24, 3.0],                    # een plof, en weer een plof
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"zweltA": {"oog": 0}, "zweltB": {"oog": 4}, "speeltA": {"oog": 3}, "speeltB": {"oog": 3}, "brultA": {"oog": 0}, "brultB": {"oog": 3, "mond": 3}},
	}

var zwemt := false                ## kikvors@water.gd

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)                        # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var dik: float = s["dik"]
	var plof: float = s["plof"]
	var draai: float = (0.62 + s["draai"]) if not achter else (-0.60 - s["draai"])
	var t := _stelsel(Vector3(-1.0, float(s["op"]) - (_diep() if zwemt else 0.0), 0), s["helt"], draai, float(s["rol"]) * (1.0 if not achter else -1.0))
	var breed := 1.0 + plof * 0.03 + dik * 0.16
	if not zwemt: _poten(Transform3D(Basis(Vector3.UP, -draai), Vector3(-1.0, 0, 0)), s)
	_T = t
	# zijn buik, en zijn vest eroverheen: te klein, dus er piept een rand buik onderuit
	var hoog := 10.0 - plof * 0.8 + dik * 1.2
	_bol(Vector3(0, hoog, 0), Vector3(10.4 * breed, 9.6 - plof * 0.5 + dik * 1.4, 13.0 * breed), C["b"], "lijf")
	_kleur(Vector3(9.0, hoog - 3.0, 0), Vector3(9.0, 10.0, 9.6 * breed), C["l"], "lijf")
	_bol(Vector3(-0.1, hoog + 1.7, 0), Vector3(11.0 * breed, 8.2 - plof * 0.3 + dik * 0.9, 13.5 * breed), VEST, "vest")
	_kleur(Vector3(0, hoog - 4.6 + dik * 0.2, 0), Vector3(40, 1.0, 40), VEST_D, "vest")
	if not achter:
		var spleet: float = 0.55 + maxf(dik - 0.4, 0.0) * 6.5                                # bij het zwellen gaat zijn vest open
		_kleur(Vector3(10.6, hoog, 0), Vector3(4.0, 9.0, spleet), VEST_D if spleet < 1.0 else C["l"], "vest")
	else:                                                                                    # van achteren: tot in zijn nek, met een naad en een bandje met een gesp
		_bol(Vector3(-3.4, hoog + 7.0, 0), Vector3(8.0, 6.4, 11.4 * breed), VEST, "vest", 3.0)
		_kleur(Vector3(-9.0, hoog + 3.0, 0), Vector3(7.0, 12.0, 0.34), VEST_D, "vest")
		_kleur(Vector3(-9.6, hoog - 0.4, 0), Vector3(4.0, 0.75, 6.4), VEST_D, "vest")
		_kleur(Vector3(-9.8, hoog - 0.4, 0), Vector3(4.0, 1.15, 1.25), GOUD, "vest")
		_kleur(Vector3(-9.8, hoog - 0.4, 0), Vector3(4.2, 0.45, 0.55), VEST_D, "vest")
	# zijn kop: breed en plat, zonder hals
	var k := Vector3(s["kop"][0], s["kop"][1] - plof * 1.15 + dik * 1.4, float(s["kop"][2]) * (1.0 if not achter else -1.0))
	var b: Color = C["b"]
	var open_: float = s["bek"]
	var keel: float = s["keel"]
	var kb := k + Vector3(-0.3 * open_, 1.7 * open_, 0)                                     # zijn bovenkop klapt omhoog als zijn bek opengaat
	_bol(Vector3(4.6 + keel * 1.3, 17.6 - keel * 1.2 - open_ * 0.5, 0) + k, Vector3(3.9 + keel * 1.1, 1.4 + keel * 2.3, 6.4 + keel * 2.4), C["l"], "keel")
	_bol(Vector3(0.6, 17.6 - open_ * 0.5, 0) + k, Vector3(9.0, 4.2 + open_ * 0.6, 12.2), b, "kop")
	_bol(Vector3(1.0, 21.4, 0) + kb, Vector3(9.0, 5.2, 12.0), b, "kop", 3.0)
	_kleur(Vector3(6.0, 15.6 - open_, 0) + k, Vector3(7.0, 3.4, 10.4), C["l"], "kop")           # zijn lichte kin
	for kant: float in [-1.0, 1.0]: _bol(Vector3(2.6, 25.0, kant * 6.4) + kb, Vector3(4.2, 3.9, 4.3), b, "kop", 2.0)
	_mondlijn(k, open_, s["lach"])
	_wratten(kb)
	_ogen_bol(kb, s["lid"])
	_T = t
	_wijs("rug", Vector3(-6.0, 20.0, 0) + k)
	_wijs("bek", Vector3(10.2, 18.6, 0) + k)
	_wijs("gaatje", Vector3(9.4, 22.6, 0) + kb)
	_wijs("wang", Vector3(6.6, 20.6, 8.4) + kb)
	_wijs("wang_ver", Vector3(6.6, 20.6, -8.4) + kb)
	for i in 3: _wijs("knoop%d" % i, Vector3(10.9 * breed, hoog + 3.9 - i * 3.7, -0.1))
	for kant: float in [-1.0, 1.0]: _arm(t, s["ver"] if kant < 0.0 else s["dicht"], kant, plof, hoog, breed)
	_erbij(t)
	_T = t
	if s["tong"] and not achter:
		var a := Vector3(9.0, 18.4, -0.4) + k
		var e := Vector3(19.0, 21.4, -6.4) + k
		_staf(a, a.lerp(e, 0.5) + Vector3(0, -0.8, 0), 1.3, 1.0, TONG_K, "tong")
		_staf(a.lerp(e, 0.5) + Vector3(0, -0.8, 0), e, 1.0, 1.2, TONG_K, "tong", 0.3)
		_bol(e, Vector3.ONE * 1.7, TONG_K, "tong", 0.5)
		_wijs("vlieg", e + Vector3(1.6, 1.6, 0))
	_ruim.assign([Vector3(0, 42, 0), Vector3(-14, 0, 14), Vector3(14, 0, -14), Vector3(13, 0, 13)])

## Hoe diep hij in het water ligt (kikvors@water.gd), en wat hij bij zich heeft (kikvors@orgel.gd).
func _diep() -> float: return 0.0
func _erbij(_t: Transform3D) -> void: pass

## Zijn achterpoten: dikke dijen opzij, en lange voeten met ronde tenen naar voren. In een sprong hangen ze eronder.
func _poten(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var los: float = s["poot"]
	var op: float = s["op"]
	var plof: float = s["plof"]
	for kant: float in [-1.0, 1.0]:
		var g := "dij%d" % kant
		_bol(Vector3(-2.0, 5.2 + op * 0.9 - plof * 0.2, kant * (12.8 + plof * 0.4)), Vector3(6.8, 5.2, 4.6), C["d"], g, 0.0, Vector3(0, 0, 0.18))
		var v := Vector3(2.6 - los * 3.0, 1.2 + op * 0.55, kant * (14.6 + plof * 0.4))
		_staf(v + Vector3(-3.4, 1.0, 0), v + Vector3(3.0, 0, kant * 0.4), 1.8, 1.5, C["t"], "voet%d" % kant)
		for i in [-1, 0, 1]:
			var e := v + Vector3(7.8 - absf(i) * 0.9, -0.3 - los * 1.0, kant * 0.5 + i * 2.5)
			_staf(v + Vector3(2.6, 0, kant * 0.4), e, 1.05, 0.8, C["t"], "voet%d" % kant, 0.5)
			_bol(e, Vector3(1.25, 0.95, 1.25), C["t"], "voet%d" % kant, 0.3)

func _arm(t: Transform3D, a: Array, kant: float, plof: float, _hoog: float, breed: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var zak := Vector3(0, -plof * 0.9 if a[4] > 4.0 else 0.0, 0)
	var e := (Vector3(a[0], a[1], a[2]) + zak * 0.8) * sp
	var h := (Vector3(a[3], a[4], a[5]) + zak) * sp
	h.x = maxf(h.x, h.x * (breed if absf(a[5]) < 10.0 else 1.0))
	var w := (Vector3(a[6], a[7], a[8]) * sp).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(3.0, 15.0 - plof * 0.9, kant * 11.2 * breed), e, 2.9, 2.4, C["b"], g)
	_staf(e, h, 2.4, 1.9, C["b"], g, 0.8)
	_kleur(e.lerp(h, 0.25) + Vector3(1.4, 1.2, 0), Vector3.ONE * 0.95, C["e"], g)
	_kleur(e.lerp(Vector3(3.0, 15.0, kant * 11.2), 0.35) + Vector3(1.6, 1.2, kant * 1.0), Vector3.ONE * 1.05, C["e"], g)
	# een hand met vier lange vingers met ronde toppen
	var dw := Vector3(0, 1, 0) if absf(w.y) < 0.7 else Vector3(0, 0, 1)
	dw = (dw - w * dw.dot(w)).normalized()
	_bol(h + w * 0.6, Vector3.ONE * 2.1, C["t"], g, 0.6)
	for i in 4:
		var v := (w + dw * (i - 1.5) * 0.42).normalized()
		_staf(h + v * 1.4, h + v * (5.0 - absf(i - 1.5) * 0.5), 0.78, 0.95, C["t"], g, 0.3)

## Waar een punt op zijn gezicht zit: a = hoek opzij, y = hoogte.
func _gelaat(a: float, y: float, k: Vector3) -> Vector3:
	var f := sqrt(maxf(1.0 - pow((y - 20.0) / 7.4, 2), 0.05))
	return Vector3(0.9 + cos(a) * 9.0 * f, y, sin(a) * 12.2 * f) + k

## Van wang tot wang. `lach` > 0: zijn mondhoeken gaan omhoog.
func _mondlijn(k: Vector3, open_: float, lach: float) -> void:
	if open_ > 0.3:
		_kleur(Vector3(10.0, 18.5 + open_ * 0.85, 0) + k, Vector3(6.0, 0.5 + open_ * 1.15, 7.8 + open_ * 0.6), KEELGAT, "kop")
		_kleur(Vector3(11.0, 18.5 + open_ * 0.1, 0) + k, Vector3(5.0, 0.3 + open_ * 0.45, 4.6), TONG, "kop")
	for i in 23:
		var a := (i - 11) / 11.0 * 1.12
		if open_ > 0.3 and absf(a) < 0.55: continue                                          # daar is zijn mond open
		_kleur(_gelaat(a, 18.5 + a * a * 0.95 * lach + open_ * 0.5, k), Vector3(1.7, 0.50, 1.5), LIJN, "kop", Vector3(0, -a, 0))

const WRAT := [[-0.9, 23.6, 1.15], [0.75, 24.2, 1.0], [0.05, 25.6, 1.2], [-0.35, 22.8, 0.8], [1.25, 21.6, 1.1], [-1.35, 21.0, 1.2], [0.5, 22.4, 0.7]]

func _wratten(k: Vector3) -> void:
	for q: Array in WRAT:
		var m := _gelaat(q[0], q[1], k)
		_bol(m, Vector3.ONE * q[2], C["e"], "kop", 0.4)
	for q: Array in [[-5.4, 23.2, 4.2, 1.5], [-6.6, 21.6, -3.6, 1.4], [-4.0, 25.0, -1.2, 1.3], [-8.0, 18.6, 1.6, 1.5], [-5.6, 20.8, 8.6, 1.3], [-5.6, 20.4, -8.8, 1.3]]: _bol(Vector3(q[0], q[1], q[2]) + k, Vector3.ONE * q[3], C["e"], "kop", 0.5)

## Zijn gouden ogen, met een zwaar lid erover en een grijze wenkbrauw.
func _ogen_bol(k: Vector3, lid: float) -> void:
	var oog := int(p["oog"])
	var dicht := oog in [1, 3] or achter
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(4.3, 25.5, kant * 6.5) + k
		var g := "bol%d" % kant
		var r := 3.3 if oog != 4 else 3.7
		_bol(m, Vector3.ONE * r, IRIS if not dicht else C["t"], g)
		if not dicht and lid > 0.05: _kleur(m + Vector3(-0.4, r * 1.9 - lid * r * 1.5, 0), Vector3(6, r, 6), C["d"], g)
		_wijs("oog_ver" if kant < 0.0 else "oog", m + Vector3(r * 0.86, -0.2, kant * -0.3))
		if not achter: for i in 3: _staf(m + Vector3(0.4, 3.3 + (0.9 if oog == 4 else 0.0), kant * (-2.4 + i * 2.1)), m + Vector3(1.0, 4.3 + (0.9 if oog == 4 else 0.0) - i * 0.5, kant * (-1.0 + i * 2.2)), 0.85, 0.55, BRAUW, "brauw%d" % kant, 0.4)

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const KNOOP := [".yW", "yyy", "YY."]
const OOG := {
	0: [".XXXXX.", "XXXXooX", "XXXXooX", "XXXXXXX", ".XoXXX."],
	-1: [".......", ".XXXXX.", "XXXXooX", "XXXXXXX", ".XXXXX."],
	1: ["..XXX..", ".XX.XX.", "XX...XX", "......."],
	2: [".......", ".XXXXX.", "XXXXooX", "XXXXXXX", ".XoXXX."],
	3: [".......", "XX...XX", ".XX.XX.", "..XXX.."],
	4: [".XXX.", "XXooX", "XXXXX", ".XXX."],
}

const NOOT := [["..pp", "..p.", "..p.", ".pp.", "ppp.", ".p.."], [".ppppp", ".p...p", ".p...p", "pp..pp", "pp..pp"]]

## Van achteren heeft hij geen gezicht, maar zijn muziek zie je ook dan: hij zit vaak met zijn rug naar ons toe achter een orgel.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if zicht == 0 or int(doet["noot"]) == 0: return pl
	const R := 34
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var m := _naar(_punt["rug"], zicht)
	var c := Vector2i(floori(-m.x if spiegel else m.x) - pl.dx + R, floori(m.y) - pl.dy + R)
	for q: Array in [[], [[30, -18, 0], [36, -30, 1]], [[32, -25, 1], [39, -15, 0], [25, -34, 0]]][int(doet["noot"])]:
		var rijen: Array = NOOT[q[2]]
		for j in rijen.size():
			for i in (rijen[j] as String).length():
				if rijen[j][i] == "p": img.set_pixel(c.x + ((int(q[0]) + i) if not spiegel else -(int(q[0]) + (rijen[j] as String).length() - 1 - i)), c.y + int(q[1]) + j, VEST_D)
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#352A22"), "o": Color.WHITE, "w": Color.WHITE, "r": Color("#D9A276"), "n": C["d"].darkened(0.25), "y": GOUD, "Y": GOUD.darkened(0.25), "W": Color("#F9E7A6"), "v": Color("#4A4754"), "g": Color("#DCE8EE")}
	var oog := int(p["oog"])
	var blik := Vector2i(int(doet["blik"][0]), int(doet["blik"][1]))
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rrr", "rrr"], K, o, spiegel)
	_erop(img, z, "gaatje", ["n...n"], K, o, spiegel)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel, blik)
	for i in 3:
		if doet["knoop"] and i < 2: continue
		_rij(img, z, "knoop%d" % i, KNOOP, K, o, spiegel)
	if doet["knoop"]:                             # daar gaan ze
		_rij(img, z, "knoop0", KNOOP, K, o, spiegel, Vector2i(13, 7), true)
		_rij(img, z, "knoop1", KNOOP, K, o, spiegel, Vector2i(-8, 12), true)
		for q: Array in [["knoop0", Vector2i(8, 4)], ["knoop1", Vector2i(-4, 7)]]: _rij(img, z, q[0], ["w.w", ".w.", "w.w"], K, o, spiegel, q[1], true)
	var noten: Array = [[], [[29, -12, 0], [35, -24, 1]], [[31, -19, 1], [38, -9, 0], [25, -29, 0]]][int(doet["noot"])]
	for q: Array in noten: _rij(img, z, "gaatje", NOOT[q[2]], K.merged({"p": VEST_D}), o, spiegel, Vector2i(q[0], q[1]), true)
	if doet["tong"]: _rij(img, z, "vlieg", ["g...g", ".gvg.", ".vvv.", "..v.."], K, o, spiegel, Vector2i(0, -1), true)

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
