# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## HEREMIET, een heremietkreeft, en makelaar in de haven: abrikooskleurig, met een stropdas, een grote en een kleine schaar, en een bos sleutels. Hij verhuurt huizen, en woont zelf elke keer in iets anders. Hier in een blauwe emaillen theepot met witte stippen.
## In een laars is hij heremiet@laars, en in een vogelhuisje heremiet@huisje: die erven alles van hier, en tekenen alleen een ander `_huis()`.
##   gluurt (A en B)     hij is weg, en dan gaat het deksel omhoog: twee ogen;  gluurt_knipper
##   verhuist (A en B)   zijn grapje: hij staat ineens buiten, met zijn krulstaartje bloot, en schiet weer naar binnen
## Van schrik trekt hij zich terug, en slapen doet hij binnen: dan wipt alleen het deksel.
## Ankers in de .json: bek, rug (boven op zijn huis) en sleutels. Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const WIT := Color("#FBFAF5")
const BLAUW := Color("#5C90CC")
const BLAUW_D := Color("#3F6BA6")
const KNOP := Color("#E7B552")
const DIEP := Color("#4A3A52")
const DAS := Color("#3F8F86")
const DAS_L := Color("#F3D27A")
const GOUD := Color("#F0C24E")
const OOGWIT := Color("#FFFDF6")

## Een arm, vanaf het midden van zijn lijf: [elleboog x y z, schaar x y z, waar hij heen wijst x y z, hoe ver open]; z = naar buiten. Aan jouw kant zit zijn grote schaar, aan de andere kant zijn kleine, met de sleutels.
const RUST := [1.4, -1.6, 6.4, 2.8, -0.8, 8.6, 0.20, 1.0, 0.10, 0.16]
const KLEIN := [1.4, -0.8, 5.8, 2.8, 0.6, 7.4, 0.25, 1.0, 0.20, 0.16]
## op: van de vloer; laag: het lijf zakt; rol: opzij; draai: erbij, naar de kijker; naar: hoe ver hij naar voren komt (min = naar binnen); in: 1 = helemaal binnen; kop: [omhoog, opzij]; steelv en steeld: zijn oogsteeltjes [vooruit, omhoog, opzij]; ver en dicht: de armen;
## huis: [vooruit, omhoog, voorover, opzij]; deksel: hoe ver het omhoog staat; gluurt: 1 = zijn ogen komen er bovenuit; stap: 1 en 2 een pas, 3 ertussenin; bloot: 1 = hij staat buiten.
const STIL := {"op": 0.0, "laag": 0.0, "rol": 0.0, "draai": 0.0, "naar": 0.0, "in": 0, "kop": [0.0, 0.0], "steelv": [0.7, 3.6, 0.7], "steeld": [0.7, 3.6, 0.7], "ver": KLEIN, "dicht": RUST, "huis": [0.0, 0.0, 0.0, 0.0], "deksel": 0.0, "gluurt": 0, "stap": 0, "bloot": 0, "sleutels": 1}
const DOE := {
	"kijk": {"steelv": [1.0, 4.0, 1.7], "steeld": [1.0, 3.4, -0.7], "draai": -0.14, "naar": 0.4, "rol": 0.04},
	"praatA": {"kop": [0.6, 0.0], "naar": 0.3, "ver": [1.6, 0.6, 6.4, 3.0, 3.2, 8.6, 0.2, 1.0, 0.5, 0.6], "deksel": 0.6, "steelv": [0.7, 4.0, 0.8], "steeld": [0.7, 4.0, 0.8]},
	"praatB": {"ver": [1.6, -0.2, 6.2, 3.4, 1.4, 8.4, 0.5, 0.8, 0.5, 0.2]},
	"blijA": {"rol": 0.07, "huis": [0.0, 0.2, 0.0, 0.10], "kop": [0.4, 0.5], "ver": [1.0, 1.4, 6.0, 1.8, 4.6, 7.6, 0.1, 1.0, 0.2, 0.5], "dicht": [1.0, 0.8, 6.8, 1.8, 3.6, 8.6, 0.1, 1.0, 0.2, 0.45], "deksel": 0.6},
	"blijB": {"rol": -0.07, "huis": [0.0, 0.5, 0.0, -0.10], "kop": [0.8, -0.5], "ver": [1.0, 1.8, 6.0, 1.8, 5.4, 7.6, 0.1, 1.0, 0.2, 0.12], "dicht": [1.0, 1.2, 6.8, 1.8, 4.4, 8.6, 0.1, 1.0, 0.2, 0.12]},
	"juichA": {"op": 3.4, "huis": [0.0, 3.0, -0.10, 0.0], "deksel": 4.0, "kop": [0.6, 0.0], "ver": [0.6, 2.8, 6.2, 1.0, 7.2, 8.0, 0.1, 1.0, 0.2, 0.6], "dicht": [0.6, 2.4, 7.0, 1.0, 6.4, 9.0, 0.1, 1.0, 0.2, 0.55]},
	"juichB": {"huis": [0.0, 0.0, 0.04, 0.0], "deksel": 1.2, "ver": [1.0, 2.0, 6.6, 1.8, 4.8, 9.4, 0.2, 1.0, 0.5, 0.2], "dicht": [1.0, 1.4, 7.4, 1.8, 3.8, 10.2, 0.2, 1.0, 0.5, 0.2]},
	"schrikA": {"op": 1.4, "naar": -1.2, "huis": [0.0, 1.8, -0.14, 0.0], "deksel": 5.2, "steelv": [0.3, 6.4, 1.2], "steeld": [0.3, 6.4, 1.2], "ver": [1.6, 1.4, 5.8, 3.0, 4.2, 7.0, 0.2, 1.0, 0.1, 0.8], "dicht": [1.6, 0.8, 6.4, 3.0, 3.2, 8.0, 0.2, 1.0, 0.1, 0.8]},
	"schrikB": {"naar": -2.4, "laag": 0.8, "huis": [0.0, 0.0, -0.04, 0.0], "deksel": 1.4, "steelv": [0.9, 4.6, 0.6], "steeld": [0.9, 4.6, 0.6], "ver": [2.0, 0.2, 5.4, 4.0, 1.6, 6.0, 0.3, 1.0, -0.2, 0.10], "dicht": [2.0, -0.6, 6.0, 4.0, 0.6, 6.8, 0.3, 1.0, -0.2, 0.10]},
	"sip": {"laag": 1.4, "naar": -0.4, "huis": [0.4, 0.0, 0.10, 0.0], "kop": [-0.6, 0.0], "steelv": [2.4, 0.8, 1.8], "steeld": [2.4, 0.8, 1.8], "ver": [1.8, -1.8, 5.6, 4.0, -2.8, 6.8, 0.9, -0.3, 0.0, 0.05], "dicht": [1.8, -2.0, 6.0, 4.2, -3.0, 7.4, 0.9, -0.2, 0.0, 0.05]},
	"wijs": {"naar": 0.3, "ver": [1.6, 0.6, 6.4, 2.8, 1.2, 9.0, 0.4, 0.15, 1.0, 0.0], "steelv": [1.0, 3.6, 1.6], "steeld": [1.0, 3.6, -0.5], "sleutels": 0},
	"wuifA": {"ver": [0.8, 2.4, 6.2, 1.4, 6.4, 8.0, 0.1, 1.0, 0.6, 0.45], "rol": 0.04}, "wuifB": {"ver": [0.8, 2.4, 6.0, 1.4, 6.8, 6.4, 0.1, 1.0, -0.35, 0.45], "rol": 0.01},
	"zit": {"laag": 1.8, "ver": [1.8, -1.0, 5.4, 3.8, -0.6, 6.2, 0.4, 0.9, -0.3, 0.08], "dicht": [1.8, -1.4, 6.0, 3.8, -1.2, 7.2, 0.4, 0.9, -0.3, 0.08]},
	"loopA": {"stap": 1, "rol": 0.05, "naar": 0.8, "huis": [-0.4, 0.3, 0.05, 0.09], "steelv": [1.2, 3.5, 0.7], "steeld": [1.2, 3.5, 0.7]},
	"loopM": {"stap": 3, "naar": 0.4, "huis": [0.3, 0.8, 0.0, 0.0], "deksel": 0.8, "kop": [0.4, 0.0]},
	"loopB": {"stap": 2, "rol": -0.05, "naar": 0.8, "huis": [-0.4, 0.3, 0.05, -0.09], "steelv": [1.2, 3.5, 0.7], "steeld": [1.2, 3.5, 0.7]},
	"hap1": {"dicht": [3.0, -1.2, 5.8, 5.4, -0.2, 3.8, 0.1, 0.9, -0.7, 0.10], "steelv": [1.4, 3.2, 0.5], "steeld": [1.4, 3.2, 0.5]}, "hap2": {"ver": [3.0, -1.0, 5.4, 5.4, 0.2, 3.6, 0.1, 0.9, -0.7, 0.10], "steelv": [1.4, 3.2, 0.5], "steeld": [1.4, 3.2, 0.5], "sleutels": 0},
	"slaaptA": {"in": 1}, "slaaptB": {"in": 1, "deksel": 1.3, "huis": [0.0, 0.2, 0.0, 0.0]},
	"gluurtA": {"in": 1, "huis": [0.0, 0.0, 0.0, 0.03]}, "gluurtB": {"in": 1, "deksel": 5.6, "gluurt": 1}, "gluurt_knipper": {"in": 1, "deksel": 5.6, "gluurt": 1},
	"verhuistA": {"bloot": 1, "naar": 2.6, "draai": -0.52, "huis": [-3.0, 0.0, 0.0, 0.0], "deksel": 0.8, "ver": [1.6, 1.4, 5.8, 3.0, 4.2, 7.0, 0.2, 1.0, 0.1, 0.5], "dicht": [1.6, 0.8, 6.4, 3.0, 3.2, 8.0, 0.2, 1.0, 0.1, 0.5], "steelv": [0.4, 4.8, 1.0], "steeld": [0.4, 4.8, 1.0]},
	"verhuistB": {"naar": -1.8, "huis": [0.8, 0.4, 0.12, 0.0], "deksel": 2.4, "steelv": [1.4, 2.8, 1.4], "steeld": [1.4, 2.8, 1.4], "ver": [2.0, -0.8, 5.4, 4.0, -1.0, 5.6, 0.6, 0.6, -0.4, 0.05], "dicht": [2.0, -1.2, 6.0, 4.0, -1.4, 6.4, 0.6, 0.6, -0.4, 0.05]},
}

func _init(_pak := "") -> void:
	groot = 0.95
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F3A57C"), "d": Color("#C9745A"), "e": Color("#FFD3B4"), "l": Color("#FFE8D6"), "t": Color("#E38C69")},
		"loop": [0.9, 0.32, 1.0],                    # kleine pasjes: hij sleept een huis mee
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"gluurtA": {"oog": 0}, "gluurtB": {"oog": 0}, "gluurt_knipper": {"oog": 3}, "verhuistA": {"oog": 4, "mond": 3}, "verhuistB": {"oog": 2, "mond": 0}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter and naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)       # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var h: Array = s["huis"]
	var t := Transform3D(Basis(Vector3.UP, -0.16 if not achter else 0.10) * Basis(Vector3.BACK, -float(h[2])) * Basis(Vector3.RIGHT, float(h[3]) * (1.0 if not achter else -1.0)), Vector3(-5.8 + h[0], h[1], 0))
	_T = t
	_huis(s["deksel"])
	_wijs("rug", _boven())
	if s["in"]: _binnen(t, s)
	else: _kreeft(s)
	_ruim.assign([Vector3(0, 36, 0), Vector3(15, 0, -6), Vector3(-12, 0, 12), Vector3(0, 0, -14)])

## Het huis, met de deur naar voren. Het nulpunt is het midden op de vloer; `los` = hoe ver het deksel omhoog staat.
func _huis(los: float) -> void:
	_bus(Vector3(0, 0.9, 0), 0.8, 4.6, 4.9, BLAUW_D, "voet", 0.4)
	_bol(Vector3(0, 7.4, 0), Vector3(7.3, 6.5, 7.3), BLAUW, "pot")
	for rij in 3:                                                                            # witte stippen, om en om
		var y: float = [10.9, 7.4, 4.1][rij]
		var straal: float = [6.2, 7.3, 6.3][rij]
		for i in 10:
			var a := TAU * (i + 0.5 * (rij % 2)) / 10.0
			_kleur(Vector3(cos(a) * straal, y, sin(a) * straal), Vector3.ONE * 0.92, WIT, "pot")
	_bus(Vector3(0, 13.3, 0), 0.7, 3.9, 3.9, BLAUW_D, "hals", 0.4)
	if los > 0.5: _kleur(Vector3(0, 14.2, 0), Vector3(3.1, 0.7, 3.1), DIEP, "hals")
	_bol(Vector3(0, 14.2 + los, 0), Vector3(4.0, 1.9, 4.0), BLAUW, "deksel", 0.0, Vector3(0, 0, los * 0.03))
	_kleur(Vector3(0, 13.0 + los, 0), Vector3(9, 0.6, 9), BLAUW_D, "deksel")
	_bol(Vector3(0, 16.5 + los, 0), Vector3.ONE * 1.3, KNOP, "knop")
	# de tuit en het oor
	_staf(Vector3(0.0, 5.0, 5.6), Vector3(0.2, 7.0, 9.4), 2.3, 1.5, BLAUW, "tuit")
	_staf(Vector3(0.2, 7.0, 9.4), Vector3(0.2, 11.6, 11.2), 1.5, 1.15, BLAUW, "tuit", 0.6)
	_kleur(Vector3(0.2, 12.2, 11.4), Vector3(1.4, 0.9, 1.4), WIT, "tuit")
	var l: Array = [Vector3(0, 11.0, -6.2), Vector3(0, 11.8, -9.8), Vector3(0, 7.2, -11.2), Vector3(0, 4.2, -7.0)]
	for i in 3: _staf(l[i], l[i + 1], 1.0, 1.0, BLAUW_D, "oor", 0.4)
	_deur(Vector3(6.4, 4.2, 0), Vector3(3.4, 3.6, 3.9), "pot", WIT)

func _boven() -> Vector3: return Vector3(0, 17.6 + float(doet["deksel"]), 0)

## Waar zijn ogen zitten als hij gluurt: onder het deksel.
func _kijkgat() -> Transform3D: return _stelsel(_boven() + Vector3(0.4, -4.9, 0), 0.0, 0.42 if not achter else -0.30)

## Een ronde deuropening met een rand.
func _deur(m: Vector3, r: Vector3, g: String, rand: Color) -> void:
	_kleur(m, r + Vector3(0.9, 0.8, 0.8), rand, g)
	_kleur(m, r, DIEP, g)

# ------------------------------------------------------------------------------ de kreeft zelf

func _kreeft(s: Dictionary) -> void:
	var draai: float = (0.58 + s["draai"]) if not achter else (-0.50 - s["draai"])
	var lijf := _stelsel(Vector3(3.0 + s["naar"], 5.4 - s["laag"] + s["op"], 0), 0.0, draai, float(s["rol"]) * (1.0 if not achter else -1.0))
	_pootjes(Transform3D(Basis(Vector3.UP, -draai), Vector3(3.0 + s["naar"], 0, 0)), s)
	_T = lijf
	var b: Color = C["b"]
	if s["bloot"]:                                                                           # zijn achterlijf: zacht en roze, met een krul
		var l: Array = [Vector3(-1.6, 0.2, 0), Vector3(-4.6, 1.2, 1.0), Vector3(-6.2, 4.0, 2.6), Vector3(-5.0, 6.6, 3.8), Vector3(-3.4, 5.6, 3.6)]
		for i in 4: _staf(l[i], l[i + 1], [2.9, 2.5, 1.9, 1.3][i], [2.5, 1.9, 1.3, 0.8][i], C["l"], "staart", 0.6)
		for i in 3: _kleur((l[i] as Vector3).lerp(l[i + 1], 0.6), Vector3(0.5, 3.4, 3.4), C["e"], "staart", Vector3(0, 0, -0.4 - i * 0.4))
	_bol(Vector3(0, -0.4, 0), Vector3(3.4, 3.2, 4.2), b, "kop")
	_bol(Vector3(1.2, 2.6 + s["kop"][0], s["kop"][1] * 0.6), Vector3(3.9, 3.6, 4.7), b, "kop", 1.6)
	_kleur(Vector3(3.6, -1.6, 0), Vector3(2.6, 2.2, 3.0), C["l"], "kop")
	# zijn stropdas
	if not achter:
		_bol(Vector3(4.3, -0.8, 0), Vector3(0.75, 0.75, 0.95), DAS, "das")
		_staf(Vector3(4.5, -1.4, 0), Vector3(4.9, -3.9, 0), 0.55, 1.05, DAS, "das", 0.2)
		_kleur(Vector3(4.8, -2.9, 0), Vector3(2, 0.30, 2), DAS_L, "das", Vector3(0.6, 0, 0))
	_steeltjes(Vector3(1.6, 5.2 + s["kop"][0], float(s["kop"][1]) * 0.6), s)
	_T = lijf
	_wijs("bek", Vector3(5.1, 1.6 + s["kop"][0], s["kop"][1] * 0.6))
	_wijs("wang", Vector3(3.8, 2.4 + s["kop"][0], 3.5))
	_wijs("wang_ver", Vector3(3.8, 2.4 + s["kop"][0], -3.5))
	_wijs("sprietv", Vector3(3.4, 5.0 + s["kop"][0], -0.9))
	_wijs("sprietd", Vector3(3.4, 5.0 + s["kop"][0], 0.9))
	for kant: float in [-1.0, 1.0]: _arm(lijf, s["ver"] if kant < 0.0 else s["dicht"], kant, 1.0 if (kant > 0.0) != achter else 0.74)

func _pootjes(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var stap: int = s["stap"]
	var op: float = s["op"]
	for kant: float in [-1.0, 1.0]:
		for i in 2:
			var x := 2.6 - i * 3.0
			var y := 0.4 + op * 0.75
			if stap in [1, 2]:
				var voor: bool = (i == 0) == ((stap == 1) == (kant < 0.0))
				x += 1.5 if voor else -1.3
				if voor: y += 1.1
			elif stap == 3 and i == 0: y += 1.3
			var g := "poot%d%d" % [int(kant), i]
			var knie := Vector3(x * 0.9 + 0.4, 5.0 - float(s["laag"]) * 0.7 + op, kant * 6.4)
			_staf(Vector3(x * 0.4, 3.8 - float(s["laag"]) * 0.8 + op, kant * 2.6), knie, 1.2, 1.0, C["t"], g)
			_staf(knie, Vector3(x * 1.1 + 0.8, y, kant * 8.6), 1.0, 0.5, C["t"], g, 0.3)
			_kleur(Vector3(x * 1.1 + 0.8, y, kant * 8.6), Vector3.ONE * 1.2, C["d"], g)

func _steeltjes(voet: Vector3, s: Dictionary) -> void:
	var t := _T
	for kant: float in [-1.0, 1.0]:
		_T = t
		var w: Array = s["steelv"] if kant < 0.0 else s["steeld"]
		var van := voet + Vector3(0, 0, kant * 1.7)
		var naar := van + Vector3(w[0], w[1], w[2] * kant)
		_staf(van, naar, 1.05, 0.85, C["b"], "kop", 0.8)
		_oogbol(naar + Vector3(0, 0.4, 0), kant)

func _oogbol(m: Vector3, kant: float) -> void:
	var oog := int(p["oog"])
	var r := 2.15 if oog != 4 else 2.5
	var dicht := oog in [1, 3] or achter
	_bol(m, Vector3.ONE * r, OOGWIT if not dicht else C["b"], "bol%d" % int(kant))
	if oog == 2 and not achter: _kleur(m + Vector3(0, 1.9, 0), Vector3(4, 1.7, 4), C["d"], "bol%d" % int(kant))
	_wijs("oog_ver" if kant < 0.0 else "oog", m + Vector3(r * 0.82, 0.2, 0))

func _arm(t: Transform3D, a: Array, kant: float, maat: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := Vector3(a[0], a[1], a[2]) * sp
	var h := Vector3(a[3], a[4], a[5]) * sp
	var w := (Vector3(a[6], a[7], a[8]) * sp).normalized()
	var g := "arm%d" % int(kant)
	_staf(Vector3(0.8, -0.8, kant * 3.4), e, 1.4, 1.3, C["t"], g)
	_staf(e, h, 1.25, 1.2, C["t"], g, 0.4)
	_schaar(h, w, Vector3(0, 0, kant), a[9], "schaar%d" % int(kant), maat)
	if maat < 1.0 and doet["sleutels"]: _wijs("sleutels", h + w * 0.6 + Vector3(0.6, -2.6, 0))
	_T = t

## Een ronde schaar met twee kromme vingers, zoals die van Krab (krab.gd).
func _schaar(m: Vector3, w: Vector3, opzij: Vector3, hoek: float, g: String, maat: float) -> void:
	var z := opzij - w * opzij.dot(w)
	if z.length() < 0.3: z = Vector3.UP * signf(opzij.z) - w * (Vector3.UP * signf(opzij.z)).dot(w)
	z = z.normalized()
	var as_ := w.cross(z)
	_blad(m + w * 1.4 * maat, w, z, Vector3(2.7, 2.8, 2.1) * maat, C["b"], g, 0.6)
	_kleur(m + w * 1.1 + Vector3(1.1, 1.0, -0.6) * maat, Vector3.ONE * 1.1 * maat, C["e"], g)
	for t: float in [-1.0, 1.0]:
		var dik := (1.0 if t < 0.0 else 0.84) * maat
		var van := m + (w * 2.4 + z * t * 1.5) * maat
		var draai := Basis(as_, t * hoek)
		var bol := van + draai * (w * 1.9 + z * t * 1.0) * maat
		var punt := van + draai * (w * 5.2 - z * t * 0.9) * maat
		_staf(van, bol, 1.65 * dik, 1.55 * dik, C["b"], g, 0.6)
		_staf(bol, punt, 1.55 * dik, 0.42, C["b"], g, 0.4)
		_kleur(punt, Vector3.ONE * 1.8 * maat, C["l"], g)

## Hij is binnen. Bij `gluurt` komen zijn ogen onder het deksel uit.
func _binnen(t: Transform3D, s: Dictionary) -> void:
	for n: String in ["bek", "wang", "wang_ver", "sprietv", "sprietd"]: _punt[n] = Vector3(0, -60, 0)
	_T = Transform3D.IDENTITY
	_wijs("bek", Vector3(4, 5, 0))
	if not s["gluurt"]:
		_bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, C["b"], "kop")
		for n: String in ["oog", "oog_ver"]: _wijs(n, Vector3(0, -60, 0))
		return
	_T = t * _kijkgat()
	_bol(Vector3(0, -2.4, 0), Vector3(2.6, 1.6, 2.8), C["b"], "kop")
	_wijs("bek", Vector3(2.6, -2.2, 0))                                                      # als hij gluurt komt zijn stem daar vandaan
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(0.4, -1.8, kant * 1.5), Vector3(1.4, 0.0, kant * 2.1), 1.0, 0.9, C["b"], "kop", 0.6)
		_oogbol(Vector3(1.6, 0.5, kant * 2.2), kant)

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {
	0: [".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."],
	-1: [".....", ".XXX.", "XXooX", "XXXXX", ".XXX."],
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: [".....", ".....", "XXooX", "XXXXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: [".XX.", "XXoX", "XXXX", ".XX."],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["mmmmm", ".mtm.", "..m.."], 2: [".lll.", "l...l"], 3: [".mmm.", "mMMMm", ".mtm."]}
const SLEUTELS := ["..yyy..", ".y...y.", ".y...y.", "..yyy..", ".Y.y.Y.", ".Y.y.Y.", "YY.y.YY", "...yy.."]

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if doet["in"] and not doet["gluurt"]: return
	var K := {"X": Color("#3A2D3E"), "o": Color.WHITE, "r": Color("#F58F7C"), "l": Color("#8F4A3C"), "m": Color("#7A2F38"), "M": Color("#5E222C"), "t": TONG, "y": GOUD, "Y": GOUD.darkened(0.24), "s": C["d"]}
	var oog := int(p["oog"])
	if not doet["in"]:
		for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
		var mond := int(p["mond"])
		_rij(img, z, "bek", MOND_RIJ[mond], K, o, spiegel, Vector2i(0, {1: 1, 3: 1}.get(mond, 0)))
		# twee dunne voelsprieten, een naar elke kant
		_erop(img, z, "sprietv", ["....ss", "..ss..", ".s....", "s....."], K, o, spiegel, Vector2i(5, -4), true)
		_erop(img, z, "sprietd", ["ss....", "..ss..", "....s.", ".....s"], K, o, spiegel, Vector2i(-4, -4), true)
		if _punt.has("sleutels"): _rij(img, z, "sleutels", SLEUTELS, K, o, spiegel, Vector2i(0, 3), true)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)

## {bek, rug, sleutels}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		if rot == 0: for k: String in ["sleutels"]: if _punt.has(k): uit[k] = []
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
