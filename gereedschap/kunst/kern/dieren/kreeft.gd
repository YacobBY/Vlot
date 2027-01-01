# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## KREEFT loopt achteruit, en leest dus ook alles van achter naar voren. Lepel, negen, kok: bij zulke woorden is hij gelukkig. Diepblauw (zo zijn kreeften die leven) met oranje naden, zijn rode pet achterstevoren, en een achteruitkijkspiegel.
## Lopen: hij kijkt de andere kant op dan hij gaat. Dat zit in de platen: plaat() draait hem bij loopA, loopM en loopB een halve slag om. Komt hij naar je toe, dan zie je zijn rug, en in zijn spiegel een oog.
##   keert (A en B)    zijn grapje: je ziet zijn rug, en dan draait hij zich met een sprong om
##   leest (A en B)    hij leest in een boek, van achter naar voren;  leest_knipper
## Hoe zijn scharen in elkaar zitten komt van Krab (krab.gd). Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const NAAD := Color("#EE9A5E")
const PET := Color("#D65F57")
const PET_D := Color("#A8444A")
const GLAS := Color("#DDF1F4")
const LIJST := Color("#5B5570")
const CHROOM := Color("#C6CFDB")
const OOGWIT := Color("#FFFDF6")
const KAFT := Color("#4E9A84")
const BLAD := Color("#FFF6DF")
const SPRIET := Color("#C9713F")

## Een arm, vanaf het midden van zijn lijf: [elleboog x y z, schaar x y z, waar hij heen wijst x y z, hoe ver open]; z = naar buiten.
const RUST := [1.8, -1.0, 7.0, 3.4, 1.0, 9.4, 0.15, 1.0, 0.04, 0.18]
## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; draai: erbij, naar de kijker; kop: [omhoog, opzij]; steelv en steeld: zijn oogsteeltjes [vooruit, omhoog, opzij]; ver en dicht: de armen; staart: hoe ver die omhoog krult;
## stap: 1 en 2 een pas, 3 ertussenin; spriet: hoe zijn voelsprieten staan [omhoog, opzij]; pet: hoe ver die losraakt; boek: 1 = hij heeft een boek vast.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0], "steelv": [0.8, 2.6, 0.6], "steeld": [0.8, 2.6, 0.6], "ver": RUST, "dicht": RUST, "staart": 0.0, "stap": 0, "spriet": [12.5, 9.0], "pet": 0.0, "boek": 0}
const DOE := {
	"kijk": {"steelv": [1.0, 3.0, 1.5], "steeld": [1.0, 2.6, -0.6], "draai": -0.16, "rol": 0.04, "spriet": [10.0, 5.0]},
	"praatA": {"kop": [0.6, 0.0], "ver": [2.0, 0.6, 7.4, 3.8, 3.6, 10.2, 0.2, 1.0, 0.4, 0.55], "spriet": [10.0, 8.0], "staart": 0.3}, "praatB": {"kop": [-0.1, 0.0], "ver": [2.0, -0.2, 7.2, 4.0, 2.0, 9.8, 0.45, 0.85, 0.4, 0.15]},
	"blijA": {"rol": 0.07, "kop": [0.4, 0.5], "ver": [1.4, 1.8, 6.8, 2.2, 5.6, 8.8, 0.1, 1.0, 0.2, 0.5], "dicht": [1.4, 1.2, 7.4, 2.2, 4.6, 9.6, 0.1, 1.0, 0.2, 0.45], "staart": 1.2}, "blijB": {"rol": -0.07, "op": 0.8, "kop": [0.8, -0.5], "ver": [1.4, 2.0, 6.8, 2.2, 6.2, 8.8, 0.1, 1.0, 0.2, 0.12], "dicht": [1.4, 1.4, 7.4, 2.2, 5.2, 9.6, 0.1, 1.0, 0.2, 0.12], "staart": 0.2},
	"juichA": {"op": 3.6, "kop": [0.6, 0.0], "ver": [0.8, 3.2, 7.0, 1.2, 8.8, 8.8, 0.1, 1.0, 0.2, 0.6], "dicht": [0.8, 2.8, 7.6, 1.2, 8.0, 9.8, 0.1, 1.0, 0.2, 0.55], "staart": 2.2, "pet": 2.2, "spriet": [11.0, 9.0]}, "juichB": {"ver": [1.2, 2.2, 7.4, 2.0, 5.8, 10.4, 0.2, 1.0, 0.5, 0.2], "dicht": [1.2, 1.6, 8.0, 2.0, 4.8, 11.0, 0.2, 1.0, 0.5, 0.2], "staart": 0.8},
	"schrikA": {"op": 2.8, "helt": -0.12, "steelv": [0.4, 5.2, 1.0], "steeld": [0.4, 5.2, 1.0], "ver": [1.8, 1.6, 6.6, 3.4, 5.2, 8.0, 0.2, 1.0, 0.1, 0.8], "dicht": [1.8, 1.0, 7.0, 3.4, 4.2, 8.8, 0.2, 1.0, 0.1, 0.8], "staart": 2.6, "pet": 3.6, "spriet": [13.0, 4.0]}, "schrikB": {"helt": -0.08, "steelv": [0.6, 4.0, 0.6], "steeld": [0.6, 4.0, 0.6], "ver": [2.6, 0.4, 6.2, 5.0, 2.6, 6.4, 0.3, 1.0, -0.2, 0.1], "dicht": [2.6, -0.2, 6.8, 5.0, 1.8, 7.2, 0.3, 1.0, -0.2, 0.1], "staart": 1.4, "pet": 0.8},
	"sip": {"laag": 1.4, "helt": 0.14, "kop": [-0.8, 0.0], "steelv": [2.2, 0.6, 1.6], "steeld": [2.2, 0.6, 1.6], "ver": [2.0, -2.0, 6.0, 4.4, -3.4, 7.4, 0.9, -0.3, 0.0, 0.05], "dicht": [2.0, -2.2, 6.4, 4.6, -3.6, 8.0, 0.9, -0.2, 0.0, 0.05], "staart": -0.4, "spriet": [1.0, 10.0]},
	"wijs": {"rol": -0.03, "ver": [1.8, 0.8, 7.4, 3.0, 1.6, 10.6, 0.4, 0.15, 1.0, 0.0], "steelv": [1.0, 2.6, 1.4], "steeld": [1.0, 2.6, -0.5]}, "wuifA": {"ver": [1.0, 2.8, 7.0, 1.6, 7.6, 9.0, 0.1, 1.0, 0.6, 0.45], "rol": 0.04}, "wuifB": {"ver": [1.0, 2.8, 6.8, 1.6, 8.0, 7.2, 0.1, 1.0, -0.35, 0.45], "rol": 0.01},
	"zit": {"laag": 2.4, "ver": [2.2, -1.0, 6.2, 4.6, -0.6, 7.2, 0.4, 0.9, -0.3, 0.08], "dicht": [2.2, -1.4, 6.8, 4.6, -1.2, 8.2, 0.4, 0.9, -0.3, 0.08], "staart": -0.2},
	"loopA": {"stap": 1, "rol": 0.07, "helt": -0.10, "staart": 1.0, "steelv": [-0.4, 3.0, 1.2], "steeld": [-0.4, 3.0, 1.2], "spriet": [10.0, 4.0]}, "loopM": {"stap": 3, "laag": -0.7, "helt": -0.08, "staart": 0.3, "spriet": [9.0, 5.0]}, "loopB": {"stap": 2, "rol": -0.07, "helt": -0.10, "staart": 1.0, "steelv": [-0.4, 3.0, 1.2], "steeld": [-0.4, 3.0, 1.2], "spriet": [10.0, 4.0]},
	"hap1": {"dicht": [3.4, -0.8, 6.0, 6.2, 1.0, 3.8, 0.1, 0.9, -0.7, 0.1], "helt": 0.06}, "hap2": {"ver": [3.4, -0.6, 5.8, 6.2, 1.2, 3.6, 0.1, 0.9, -0.7, 0.1], "helt": 0.06},
	"slaaptA": {"laag": 3.6, "helt": 0.20, "kop": [-1.4, 0.0], "steelv": [1.8, 0.4, 1.8], "steeld": [1.8, 0.4, 1.8], "ver": [2.8, -1.6, 5.8, 5.6, -2.6, 5.4, 0.8, 0.0, -0.5, 0.05], "dicht": [2.8, -1.8, 6.2, 5.8, -2.8, 6.0, 0.8, 0.0, -0.5, 0.05], "staart": -0.5, "spriet": [0.0, 10.0]},
	"slaaptB": {"laag": 3.1, "helt": 0.18, "kop": [-1.2, 0.0], "steelv": [1.8, 0.7, 1.8], "steeld": [1.8, 0.7, 1.8], "ver": [2.8, -1.8, 5.8, 5.6, -3.0, 5.4, 0.8, 0.0, -0.5, 0.05], "dicht": [2.8, -2.0, 6.2, 5.8, -3.2, 6.0, 0.8, 0.0, -0.5, 0.05], "staart": -0.3, "spriet": [1.0, 10.0]},
	"keertA": {"rol": 0.05, "staart": 1.4, "ver": [1.4, 1.0, 6.8, 2.4, 4.0, 9.0, 0.1, 1.0, 0.2, 0.3], "dicht": [1.4, 1.0, 6.8, 2.4, 4.0, 9.0, 0.1, 1.0, 0.2, 0.3]}, "keertB": {"op": 2.4, "ver": [1.0, 2.6, 7.4, 1.6, 7.0, 10.0, 0.1, 1.0, 0.4, 0.6], "dicht": [1.0, 2.2, 8.0, 1.6, 6.2, 10.8, 0.1, 1.0, 0.4, 0.6], "staart": 2.0, "pet": 1.4},
	"leestA": {"boek": 1, "helt": 0.05, "kop": [0.0, 0.5], "ver": [3.0, -1.2, 6.4, 5.0, -2.6, 7.6, 0.55, 0.75, -0.55, 0.14], "dicht": [3.0, -1.4, 6.8, 5.0, -2.8, 8.0, 0.55, 0.75, -0.55, 0.14], "steelv": [1.6, 2.2, 0.9], "steeld": [1.6, 2.2, 0.1]}, "leestB": {"boek": 1, "helt": 0.05, "kop": [0.1, -0.5], "ver": [3.0, -1.2, 6.4, 5.0, -2.4, 7.6, 0.55, 0.75, -0.55, 0.14], "dicht": [3.0, -1.4, 6.8, 5.4, -1.2, 7.2, 0.5, 0.5, -0.8, 0.14], "steelv": [1.6, 2.2, 0.1], "steeld": [1.6, 2.2, 0.9]},
	"leest_knipper": {"boek": 1, "helt": 0.05, "kop": [0.0, 0.5], "ver": [3.0, -1.2, 6.4, 5.0, -2.6, 7.6, 0.55, 0.75, -0.55, 0.14], "dicht": [3.0, -1.4, 6.8, 5.0, -2.8, 8.0, 0.55, 0.75, -0.55, 0.14], "steelv": [1.6, 2.2, 0.9], "steeld": [1.6, 2.2, 0.1]},
}
## Deze houdingen kijken de andere kant op.
const OM := ["loopA", "loopM", "loopB", "keertA"]

func _init(_pak := "") -> void:
	groot = 0.95
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#4E7FC0"), "d": Color("#35599A"), "e": Color("#85ADDF"), "l": Color("#F6E2BE"), "t": Color("#416DAE")},
		"loop": [1.1, 0.30, 1.6],
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"keertA": {"oog": 0}, "keertB": {"oog": 4, "mond": 1}, "leestA": {"oog": -1}, "leestB": {"oog": -1}, "leest_knipper": {"oog": 3}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter: s.merge({"ver": s["dicht"], "dicht": s["ver"], "steelv": s["steeld"], "steeld": s["steelv"]}, true)
	return s

func plaat(naam: String, rot: int) -> Art.Plaat: return super(naam, (rot + 2) % 4 if naam in OM else rot)

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var om := 1.0 if not achter else -1.0
	var draai: float = (0.56 + s["draai"]) if not achter else (-0.52 - s["draai"])
	var t := _stelsel(Vector3(0.8, 8.6 - s["laag"] + s["op"], 0), s["helt"], draai, float(s["rol"]) * om)
	_poten(Transform3D(Basis(Vector3.UP, -draai), Vector3(0.8, 0, 0)), s)
	_staart(Transform3D(Basis(Vector3.UP, -draai * 0.55), Vector3(0.8, 0, 0)), s)
	_T = t
	var b: Color = C["b"]
	var k := Vector3(0, s["kop"][0], float(s["kop"][1]) * om)
	_bol(Vector3(-0.6, 0.0, 0), Vector3(3.9, 4.6, 4.6), b, "kop")
	_bol(Vector3(0.8, 4.4, 0) + k, Vector3(4.2, 4.0, 4.8), b, "kop", 2.0)
	_kleur(Vector3(3.6, -1.2, 0), Vector3(2.4, 3.4, 2.8), C["l"], "kop")
	for y: float in [-2.6, -0.8, 1.0]: _kleur(Vector3(3.6, y, 0), Vector3(2.6, 0.32, 2.7), NAAD, "kop")
	_kleur(Vector3(0, 2.0, 0), Vector3(20, 0.42, 20), NAAD, "kop")
	if achter:                                                                               # een naad over zijn rug, en stippen
		_kleur(Vector3(-4.4, -0.6, 0), Vector3(1.6, 3.0, 0.34), NAAD, "kop")
		for q: Array in [[0.8, 2.2], [-1.6, -2.4], [-1.0, 2.8], [1.0, -1.9]]: _kleur(Vector3(-4.0, q[0], q[1]), Vector3(1.6, 0.6, 0.6), C["e"], "kop")
	_steeltjes(Vector3(2.4, 6.6, 0) + k, s)
	_T = t
	_wijs("bek", Vector3(5.0, 3.2, 0) + k)
	_wijs("wang", Vector3(4.0, 3.6, 3.4) + k)
	_wijs("wang_ver", Vector3(4.0, 3.6, -3.4) + k)
	_wijs("rug", Vector3(-3.6, 3.0, 0))
	for kant: float in [-1.0, 1.0]:                                                          # voelsprieten: dunne lijntjes, _teken() trekt ze
		var n := "v" if kant < 0.0 else "d"
		var q: Array = s["spriet"]
		_wijs("spriet_%s0" % n, Vector3(3.6, 6.2, kant * 0.9) + k)
		_wijs("spriet_%s1" % n, Vector3(5.0, 6.4 + float(q[0]) * 0.62, kant * (1.0 + float(q[1]) * 0.42)) + k)
		_wijs("spriet_%s2" % n, Vector3(2.6, 6.2 + float(q[0]), kant * (1.0 + float(q[1]))) + k)
	_pet(t * Transform3D(Basis.IDENTITY, k), s)
	_spiegel(t * Transform3D(Basis.IDENTITY, k))
	for kant: float in [-1.0, 1.0]: _arm(t, s["ver"] if kant < 0.0 else s["dicht"], kant, 1.14 if (kant > 0.0) != achter else 0.94)
	if s["boek"]: _boek(t)
	_ruim.assign([Vector3(0, 44, 0), Vector3(-14, 20, 10), Vector3(14, 20, -10), Vector3(10, 0, 10)])

func _poten(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var stap: int = s["stap"]
	var op: float = s["op"]
	for kant: float in [-1.0, 1.0]:
		for i in 3:
			var x := 2.4 - i * 2.5
			var y := 0.45 + op * 0.75
			if stap in [1, 2]:
				var voor: bool = (i % 2 == 0) == ((stap == 1) == (kant < 0.0))
				x += 1.4 if voor else -1.2
				if voor: y += 1.2
			elif stap == 3 and i == 1: y += 1.4
			var g := "poot%d%d" % [int(kant), i]
			var knie := Vector3(x * 0.95, 5.0 - float(s["laag"]) * 0.7 + op, kant * 6.2)
			_staf(Vector3(x * 0.4, 5.2 - float(s["laag"]) * 0.9 + op, kant * 2.8), knie, 1.15, 0.95, C["t"], g)
			_staf(knie, Vector3(x * 1.15, y, kant * 7.8), 0.95, 0.48, C["t"], g, 0.3)
			_kleur(Vector3(x * 1.15, y, kant * 7.8), Vector3.ONE * 1.2, NAAD, g)

## Zijn staart: vijf ringen achter elkaar, en een waaier aan het eind. Krult omhoog als het hem goed gaat.
func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var op: float = float(s["op"]) * 0.8
	var krul: float = s["staart"]
	var l: Array = [Vector3(-2.4, 6.4 - float(s["laag"]) * 0.8 + op, 0), Vector3(-5.2, 4.0 - float(s["laag"]) * 0.3 + op, 0), Vector3(-8.2, 2.5 + op * 0.9 + maxf(krul, 0.0) * 0.5, 0), Vector3(-10.8, 2.1 + op * 0.8 + maxf(krul, 0.0) * 1.4, 0), Vector3(-12.8, 2.0 + op * 0.8 + maxf(krul, 0.0) * 2.6, 0)]
	var opzij := 1.0 if not achter else -0.35                                                 # hij zwaait naar de kant die je ziet, anders zit hij van voren achter zijn lijf
	for i in 5: l[i] = (l[i] as Vector3) + Vector3(i * 0.55 if not achter else 0.0, 0, pow(i, 1.5) * 1.25 * opzij)
	var eind := ((l[4] as Vector3) - (l[3] as Vector3)).normalized()
	for i in 5:
		var r := 3.5 - i * 0.42
		_bol(l[i], Vector3(1.9, r * 0.86, r), C["b"] if i % 2 == 0 else C["t"], "ring%d" % i, 0.0, Vector3(0, 0, 0.5 - i * 0.16))
		_kleur((l[i] as Vector3) + Vector3(-1.2, 0.0, 0), Vector3(0.6, 9, 9), NAAD, "ring%d" % i)
	for i: int in [-2, 2, -1, 1, 0]:
		var w := (Vector3(eind.x, 0.12 + maxf(krul, 0.0) * 0.28, eind.z) + Vector3(-eind.z, 0, eind.x) * i * 0.52).normalized()
		_blad((l[4] as Vector3) + w * 2.9, w, Vector3(-w.z, 0, w.x), Vector3(2.5, 1.35, 0.62), C["b"], "waaier%d" % absi(i), 0.5)
		_kleur((l[4] as Vector3) + w * 5.0, Vector3.ONE * 1.2, NAAD, "waaier%d" % absi(i))

func _steeltjes(voet: Vector3, s: Dictionary) -> void:
	var t := _T
	var oog := int(p["oog"])
	for kant: float in [-1.0, 1.0]:
		_T = t
		var w: Array = s["steelv"] if kant < 0.0 else s["steeld"]
		var van := voet + Vector3(0, 0, kant * 2.0)
		var m := van + Vector3(w[0], w[1], w[2] * kant)
		_staf(van, m, 1.15, 0.95, C["b"], "kop", 0.8)
		var r := 2.2 if oog != 4 else 2.55
		var dicht := oog in [1, 3] or achter
		_bol(m + Vector3(0, 0.4, 0), Vector3.ONE * r, OOGWIT if not dicht else C["b"], "bol%d" % int(kant))
		if oog == 2 and not achter: _kleur(m + Vector3(0, 2.2, 0), Vector3(4, 1.7, 4), C["d"], "bol%d" % int(kant))
		_wijs("oog_ver" if kant < 0.0 else "oog", m + Vector3(r * 0.82, 0.6, 0))

## Zijn pet zit achterstevoren: de klep hangt in zijn nek.
func _pet(t: Transform3D, s: Dictionary) -> void:
	_T = t * _stelsel(Vector3(-1.5, 7.4 + float(s["pet"]), 0), -0.34, 0.0, 0.06)
	_bol(Vector3(0, 0.2, 0), Vector3(3.5, 2.3, 3.9), PET, "pet")
	_kleur(Vector3(0, -1.0, 0), Vector3(20, 0.7, 20), PET_D, "pet")
	_blad(Vector3(-4.1, -0.9, 0), Vector3(-1, -0.14, 0), Vector3(0, 0, 1), Vector3(2.2, 3.2, 0.6), PET_D, "klep")
	_bol(Vector3(0, 2.4, 0), Vector3(0.8, 0.5, 0.8), PET_D, "knop")

## Zijn achteruitkijkspiegel, op een stang aan zijn pet. Het glas kijkt naar achteren.
func _spiegel(t: Transform3D) -> void:
	var z := -4.6 if not achter else 4.6                                                     # hij zit altijd aan de kant die in beeld rechts is
	_T = t
	_staf(Vector3(-1.4, 6.8, z * 0.66), Vector3(-1.2, 9.8, z * 1.25), 0.42, 0.42, LIJST, "stang")
	_bol(Vector3(-1.2, 11.2, z * 1.30), Vector3(0.75, 2.1, 2.4), LIJST, "spiegel")
	_kleur(Vector3(-2.1, 11.2, z * 1.30), Vector3(1.0, 1.55, 1.85), GLAS, "spiegel")
	_kleur(Vector3(-0.4, 11.2, z * 1.30), Vector3(0.8, 1.6, 1.9), CHROOM, "spiegel")
	_wijs("glas", Vector3(-2.0, 11.2, z * 1.30))

func _arm(t: Transform3D, a: Array, kant: float, maat: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := Vector3(a[0], a[1], a[2]) * sp
	var h := Vector3(a[3], a[4], a[5]) * sp
	var w := (Vector3(a[6], a[7], a[8]) * sp).normalized()
	var g := "arm%d" % int(kant)
	_staf(Vector3(0.6, 0.6, kant * 3.8), e, 1.6, 1.45, C["t"], g)
	_staf(e, h, 1.45, 1.35, C["t"], g, 0.4)
	_kleur(e, Vector3.ONE * 1.1, NAAD, g)
	_schaar(h, w, Vector3(0, 0, kant), a[9], "schaar%d" % int(kant), maat)
	_T = t

func _schaar(m: Vector3, w: Vector3, opzij: Vector3, hoek: float, g: String, maat: float) -> void:
	var z := opzij - w * opzij.dot(w)
	if z.length() < 0.3: z = Vector3.UP * signf(opzij.z) - w * (Vector3.UP * signf(opzij.z)).dot(w)
	z = z.normalized()
	var as_ := w.cross(z)
	_blad(m + w * 1.7 * maat, w, z, Vector3(3.0, 2.9, 2.2) * maat, C["b"], g, 0.6)
	_kleur(m + w * 1.4 + Vector3(1.2, 1.1, -0.7) * maat, Vector3.ONE * 1.1 * maat, C["e"], g)
	for t: float in [-1.0, 1.0]:
		var dik := (1.0 if t < 0.0 else 0.84) * maat
		var van := m + (w * 2.8 + z * t * 1.55) * maat
		var draai := Basis(as_, t * hoek)
		var bol := van + draai * (w * 2.2 + z * t * 1.05) * maat
		var punt := van + draai * (w * 6.2 - z * t * 0.95) * maat
		_staf(van, bol, 1.7 * dik, 1.6 * dik, C["b"], g, 0.6)
		_staf(bol, punt, 1.6 * dik, 0.42, C["b"], g, 0.4)
		_kleur(punt, Vector3.ONE * 2.4 * maat, NAAD, g)

func _boek(t: Transform3D) -> void:
	for kant: float in [-1.0, 1.0]:                                                          # wij zien de kaft: hij leest aan de binnenkant
		_T = t * Transform3D(Basis(Vector3.BACK, 0.30) * Basis(Vector3.UP, -kant * 0.26), Vector3(8.2, 0.5, kant * 2.2))
		_doos(Vector3(0.3, 0, 0), Vector3(0.40, 3.0, 2.4), KAFT, "kaft", 0.3)
		_doos(Vector3(-0.3, 0.2, 0), Vector3(0.40, 2.8, 2.1), BLAD, "blad", 0.3)
	_T = t * Transform3D(Basis(Vector3.BACK, 0.30), Vector3(8.2, 0.5, 0))
	_kleur(Vector3(0.8, 0.2, 2.4), Vector3(0.8, 1.2, 1.1), BLAD, "kaft")
	_kleur(Vector3(0.6, 0, 0), Vector3(2, 9, 0.5), KAFT.darkened(0.25), "kaft")

# ------------------------------------------------------------------------------ zijn sprieten en zijn spiegel, en zijn gezicht, in pixels

func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	const R := 26
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var nul := Vector2(pl.dx - R, pl.dy - R)
	var naar := func(n: String) -> Vector2:
		var q := _naar(_punt[n], zicht)
		return Vector2(-q.x if spiegel else q.x, q.y) - nul
	for n: String in ["v", "d"]:
		var a: Vector2 = naar.call("spriet_%s0" % n)
		var k: Vector2 = naar.call("spriet_%s1" % n)
		var b: Vector2 = naar.call("spriet_%s2" % n)
		var vorig := a
		for i in 10:
			var u := (i + 1) / 10.0
			var q := a.lerp(k, u).lerp(k.lerp(b, u), u)
			_lijn(img, vorig, q)
			vorig = q
	if zicht == 1:                                # in zijn spiegel zie je zijn oog
		var c := Vector2i((naar.call("glas") as Vector2).floor())
		var rijen: Array = ["XX", "Xo", "XX"] if not int(p["oog"]) in [1, 3] else ["..", "XX", ".."]
		for j in 3: for i in 2: if rijen[j][i] != ".": img.set_pixelv(c + Vector2i(i - 1 if not spiegel else -i, j - 1), {"X": Color("#2E2A48"), "o": Color.WHITE}[rijen[j][i]])
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)

func _lijn(img: Image, a: Vector2, b: Vector2) -> void:
	var n := maxi(ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))), 1)
	for i in n + 1:
		var q := Vector2i(a.lerp(b, float(i) / n).floor())
		if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a == 0.0: img.set_pixelv(q, SPRIET)

const OOG := {
	0: [".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."],
	-1: [".....", ".XXX.", "XXXXX", "XXooX", ".XXX."],
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: [".....", ".....", "XXooX", "XXXXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: [".XX.", "XXoX", "XXXX", ".XX."],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["mmmmm", "mMMMm", ".mtm."], 2: [".lll.", "l...l"], 3: [".mmm.", "mMMMm", "mtttm", ".mmm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#2E2A48"), "o": Color.WHITE, "r": Color("#EFA0A0"), "l": Color("#27406F"), "m": Color("#6E2D42"), "M": Color("#54203A"), "t": TONG}
	var oog := int(p["oog"])
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)

## {bek, rug}: per richting [x, y] in kunstpixels vanaf het voetpunt. Ook hier is hij bij OM een halve slag gedraaid.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot_ in 4:
		var rot: int = (rot_ + 2) % 4 if naam in OM else rot_
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
