# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## KRAB, de kapper van de haven. Koraalrood en breed, met een wit kappersjasje, een krulsnor die altijd netjes zit, een kam in zijn borstzak, en twee scharen die glimmen.
## Je ziet hem recht van voren, en hij loopt alleen opzij: zijn lijf kijkt dan een andere kant op dan hij gaat, en alleen zijn ogen kijken waar hij heen gaat.
##   knipt (A en B)     zijn grapje: kam in de ene schaar, en met de andere knipt hij. Bij B vallen er haartjes
##   poetst (A en B)    hij wrijft met een doekje over zijn schaar, tot er een sterretje op staat
## Met een pruik op is hij krab@pruik (krab@pruik.gd): die erft alles van hier.
## Alles wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel (recht opzij 2,1).

const JAS := Color("#FBFAF6")
const JAS_D := Color("#D5E0EA")                 ## zijn kraag, zijn zoom en de naad
const BIES := Color("#7FB2D6")
const KNOOP := Color("#5E94C4")
const STAAL := Color("#EDF3F6")                 ## de gepoetste punten van zijn scharen
const SNOR := Color("#5B3430")
const KAM := Color("#3FA294")
const DOEK := Color("#F5D36E")
const OOGWIT := Color("#FFFDF6")

## Een arm: [elleboog x y z, pols x y z, waar de schaar heen wijst x y z, hoe ver hij open is]; z = naar buiten.
const RUST := [2.4, 1.8, 10.8, 3.6, 4.0, 13.8, 0.10, 1.0, 0.0, 0.16]
const HOOG := [1.6, 6.0, 11.4, 2.4, 11.0, 13.8, 0.05, 1.0, 0.10, 0.62]
const LAAG := [3.2, -1.2, 9.4, 6.4, -3.0, 10.2, 0.55, -0.55, -0.20, 0.10]
## op: van de vloer; laag: het lijf zakt; helt: voorover; rol: opzij; draai: erbij, naar de kijker; ver en dicht: de armen; steelv en steeld: zijn oogsteeltjes [vooruit, omhoog, opzij]; stap: 1 en 2 is een pas, 3 ertussenin;
## wijd: hoe ver zijn poten uit elkaar staan; kam, doek: wat hij vasthoudt; snip: er vallen haartjes; ster: zijn schaar glimt
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "ver": RUST, "dicht": RUST, "steelv": [0.9, 4.3, 0.5], "steeld": [0.9, 4.3, 0.5], "stap": 0, "wijd": 0.0, "kam": 0, "doek": 0, "snip": 0, "ster": 0}
const DOE := {
	"kijk": {"steelv": [1.0, 4.6, 1.8], "steeld": [1.0, 4.0, -1.0], "rol": 0.05, "draai": -0.16, "ver": [2.6, 2.6, 10.8, 4.0, 5.6, 13.6, 0.1, 1.0, 0.0, 0.6]},
	"praatA": {"laag": -0.4, "helt": 0.03, "ver": [3.2, 3.6, 11.2, 5.4, 7.4, 13.6, 0.2, 1.0, 0.35, 0.66], "steelv": [0.9, 4.7, 0.6], "steeld": [0.9, 4.7, 0.6]},
	"praatB": {"ver": [3.4, 2.6, 11.0, 5.8, 5.2, 13.2, 0.3, 0.9, 0.40, 0.24]},
	"blijA": {"rol": 0.09, "ver": [2.4, 4.6, 11.0, 4.0, 8.4, 12.8, 0.05, 1.0, 0.16, 0.20], "dicht": [2.4, 4.6, 11.0, 4.0, 8.4, 12.8, 0.05, 1.0, 0.16, 0.20], "steelv": [0.8, 4.6, 1.1], "steeld": [0.8, 4.6, 1.1]},
	"blijB": {"rol": -0.09, "op": 0.8, "ver": [2.4, 4.6, 11.0, 4.0, 8.4, 12.8, 0.05, 1.0, 0.16, 0.62], "dicht": [2.4, 4.6, 11.0, 4.0, 8.4, 12.8, 0.05, 1.0, 0.16, 0.62], "steelv": [0.8, 4.6, 1.1], "steeld": [0.8, 4.6, 1.1], "ster": 1},
	"juichA": {"op": 4.0, "ver": HOOG, "dicht": HOOG, "steelv": [0.6, 5.2, 0.9], "steeld": [0.6, 5.2, 0.9], "wijd": 1.2, "ster": 1},
	"juichB": {"laag": 0.6, "ver": [2.4, 5.0, 11.6, 3.4, 8.6, 14.2, 0.05, 1.0, 0.40, 0.20], "dicht": [2.4, 5.0, 11.6, 3.4, 8.6, 14.2, 0.05, 1.0, 0.40, 0.20], "wijd": 0.8},
	"schrikA": {"op": 3.2, "helt": -0.08, "ver": [3.0, 4.4, 9.6, 4.8, 8.6, 10.8, 0.1, 1.0, 0.05, 0.9], "dicht": [3.0, 4.4, 9.6, 4.8, 8.6, 10.8, 0.1, 1.0, 0.05, 0.9], "steelv": [0.2, 7.4, 1.2], "steeld": [0.2, 7.4, 1.2], "wijd": 1.4},
	"schrikB": {"helt": -0.05, "laag": 0.4, "ver": [3.4, 3.4, 9.4, 5.8, 7.0, 9.8, 0.1, 1.0, -0.15, 0.3], "dicht": [3.4, 3.4, 9.4, 5.8, 7.0, 9.8, 0.1, 1.0, -0.15, 0.3], "steelv": [0.4, 5.8, 0.7], "steeld": [0.4, 5.8, 0.7]},
	"sip": {"laag": 2.0, "helt": 0.08, "ver": LAAG, "dicht": LAAG, "steelv": [3.0, 1.2, 2.6], "steeld": [3.0, 1.2, 2.6], "wijd": 0.8},
	"wijs": {"helt": 0.03, "rol": -0.05, "ver": [3.4, 4.4, 11.6, 5.4, 5.4, 14.6, 0.35, 0.16, 1.0, 0.0], "steelv": [1.4, 4.2, 1.9], "steeld": [1.4, 4.2, -0.9]},
	"wuifA": {"ver": [2.4, 5.4, 11.4, 3.2, 10.4, 13.2, 0.05, 1.0, 0.55, 0.56], "rol": 0.05},
	"wuifB": {"ver": [2.4, 5.4, 11.2, 3.2, 10.6, 11.6, 0.05, 1.0, -0.40, 0.56], "rol": 0.02},
	"zit": {"laag": 3.2, "wijd": 1.6, "ver": [3.4, 1.6, 10.2, 6.0, 3.0, 11.0, 0.3, 1.0, -0.2, 0.16], "dicht": [3.4, 1.6, 10.2, 6.0, 3.0, 11.0, 0.3, 1.0, -0.2, 0.16]},
	"loopA": {"stap": 1, "draai": 0.42, "rol": -0.07, "laag": 0.2, "steelv": [0.6, 4.3, 2.4], "steeld": [0.6, 4.3, -1.5], "ver": [3.2, 2.8, 10.8, 5.0, 5.8, 13.2, 0.1, 1.0, 0.24, 0.44]},
	"loopM": {"stap": 3, "draai": 0.42, "laag": -0.7, "steelv": [0.6, 4.5, 2.2], "steeld": [0.6, 4.5, -1.3]},
	"loopB": {"stap": 2, "draai": 0.42, "rol": 0.07, "laag": 0.2, "steelv": [0.6, 4.3, 2.4], "steeld": [0.6, 4.3, -1.5], "dicht": [3.2, 2.8, 10.8, 5.0, 5.8, 13.2, 0.1, 1.0, 0.24, 0.44]},
	"hap1": {"helt": 0.06, "ver": [5.6, 2.0, 9.6, 8.6, 4.4, 6.6, 0.1, 0.8, -0.75, 0.10], "steelv": [1.4, 4.0, 0.3], "steeld": [1.4, 4.0, 0.3]},
	"hap2": {"helt": 0.06, "dicht": [5.6, 2.0, 9.6, 8.6, 4.4, 6.6, 0.1, 0.8, -0.75, 0.10], "steelv": [1.4, 4.0, 0.3], "steeld": [1.4, 4.0, 0.3]},
	"slaaptA": {"laag": 4.2, "wijd": 1.8, "ver": [4.0, 0.0, 10.0, 6.8, -0.6, 9.0, 0.9, 0.1, -0.5, 0.06], "dicht": [4.0, 0.0, 10.0, 6.8, -0.6, 9.0, 0.9, 0.1, -0.5, 0.06], "steelv": [2.2, 0.6, 2.6], "steeld": [2.2, 0.6, 2.6]},
	"slaaptB": {"laag": 3.7, "wijd": 1.8, "ver": [4.0, 0.0, 10.0, 6.8, -1.1, 9.0, 0.9, 0.1, -0.5, 0.06], "dicht": [4.0, 0.0, 10.0, 6.8, -1.1, 9.0, 0.9, 0.1, -0.5, 0.06], "steelv": [2.2, 0.9, 2.6], "steeld": [2.2, 0.9, 2.6]},
	"kniptA": {"rol": 0.05, "ver": [2.6, 4.6, 11.8, 3.6, 8.4, 14.8, 0.1, 1.0, 0.16, 0.70], "dicht": [2.8, 3.0, 11.0, 4.6, 6.4, 13.4, 0.1, 1.0, 0.05, 0.06], "kam": 1, "steelv": [1.2, 4.4, 1.7], "steeld": [1.2, 4.4, -0.9]},
	"kniptB": {"rol": 0.02, "ver": [2.8, 4.2, 11.2, 4.2, 7.8, 13.2, 0.1, 1.0, -0.14, -0.06], "dicht": [2.8, 3.2, 11.0, 4.6, 6.9, 13.4, 0.1, 1.0, 0.05, 0.06], "kam": 1, "snip": 1, "steelv": [1.2, 4.2, 1.7], "steeld": [1.2, 4.2, -0.9]},
	"poetstA": {"rol": 0.05, "ver": [2.6, 2.6, 10.8, 4.0, 5.4, 13.2, 0.1, 1.0, -0.05, 0.16], "dicht": [7.4, 0.2, 5.4, 8.6, 1.6, -4.0, 0.0, 0.42, -1.0, 0.05], "doek": 1, "steelv": [1.2, 4.3, 1.9], "steeld": [1.2, 4.3, -1.1]},
	"poetstB": {"rol": 0.05, "ver": [2.6, 2.8, 10.8, 4.0, 5.8, 13.2, 0.1, 1.0, -0.05, 0.16], "dicht": [7.4, 0.8, 5.4, 8.6, 3.0, -4.4, 0.0, 0.62, -1.0, 0.05], "doek": 1, "ster": 1, "steelv": [1.2, 4.5, 1.9], "steeld": [1.2, 4.5, -1.1]},
}

func _init(_pak := "") -> void:
	groot = 0.95
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#EA6E55"), "d": Color("#C64F45"), "e": Color("#F9A78A"), "l": Color("#FBC3A4"), "t": Color("#D95C4B")},
		"loop": [1.25, 0.30, 1.6],                   # vlugge pasjes opzij
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"kniptA": {"mond": 0}, "kniptB": {"mond": 1}, "poetstA": {"mond": 0, "oog": 0}, "poetstB": {"mond": 1, "oog": 1}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter: s.merge({"ver": s["dicht"], "dicht": s["ver"], "steelv": s["steeld"], "steeld": s["steelv"]}, true)       # van achteren is rechts zijn andere kant
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var draai: float = (0.60 + s["draai"]) if not achter else (-0.56 - s["draai"])
	var rol: float = s["rol"] * (1.0 if not achter else -1.0)
	var lijf := _stelsel(Vector3(0, 7.5 - s["laag"] + s["op"], 0), s["helt"], draai, rol)
	_poten(Transform3D(Basis(Vector3.UP, -draai), Vector3.ZERO), s)
	_T = lijf
	# zijn jasje: een wijd kieltje, met een kraagje en een zoom
	_bol(Vector3(0, 0.4, 0), Vector3(5.0, 4.8, 7.4), JAS, "jas")
	_bol(Vector3(0.2, -2.6, 0), Vector3(5.4, 2.4, 8.0), JAS, "jas", 1.5)
	_kleur(Vector3(0.2, -4.6, 0), Vector3(20, 0.9, 20), JAS_D, "jas")
	_bol(Vector3(0.6, 3.5, 0), Vector3(5.2, 1.5, 6.6), JAS_D, "kraag")
	if achter:                                    # een split en een bandje op zijn rug
		_kleur(Vector3(-5.4, -0.4, 0), Vector3(1.6, 0.8, 4.2), JAS_D, "jas")
		_kleur(Vector3(-5.6, -3.0, 0), Vector3(1.8, 2.4, 0.45), JAS_D, "jas")
	# zijn schild
	_bol(Vector3(-0.3, 8.5, 0), Vector3(6.3, 5.2, 9.9), C["b"], "kop")
	_bol(Vector3(0.6, 6.4, 0), Vector3(6.0, 3.3, 9.4), C["b"], "kop", 2.0)
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(0.2, 7.2, kant * 8.0), Vector3(0.9, 8.2, kant * 11.3), 1.9, 0.55, C["b"], "kop", 1.0)        # de punten van zijn schild
		_kleur(Vector3(-2.4, 11.6, kant * 3.9), Vector3(1.5, 1.6, 1.5), C["e"], "kop")
		_kleur(Vector3(-4.6, 9.8, kant * 6.6), Vector3(1.2, 1.3, 1.2), C["e"], "kop")
	_kleur(Vector3(-4.6, 11.0, 0.3), Vector3(1.3, 1.4, 1.3), C["e"], "kop")
	_kleur(Vector3(5.8, 5.4, 0), Vector3(3.6, 2.7, 7.2), C["l"], "kop")                        # zijn lichte snuit
	_steeltjes(s)
	_T = lijf
	_wijs("rug", Vector3(-3.0, 13.4, 0))
	_wijs("bek", Vector3(6.6, 5.6, 0))
	_wijs("snor", Vector3(6.2, 8.9, 0))
	_wijs("wang", Vector3(4.6, 8.8, 6.2))
	_wijs("wang_ver", Vector3(4.6, 8.8, -6.2))
	_wijs("knoop", Vector3(5.4, 0.8, -1.9))
	_wijs("knoop2", Vector3(5.6, -1.9, -2.0))
	_wijs("zak", Vector3(4.9, -0.4, 2.9))
	for kant: float in [-1.0, 1.0]: _arm(lijf, s["ver"] if kant < 0.0 else s["dicht"], kant)
	_op_kop(lijf)
	_ruim.assign([Vector3(0, 44, 0), Vector3(-15, 0, 15), Vector3(15, 0, -15), Vector3(13, 0, 13)])

## Wat hij op zijn kop heeft (krab@pruik.gd).
func _op_kop(_t: Transform3D) -> void: pass

## Zes poten, drie aan elke kant. Bij een pas gaan de ene en de andere om de beurt opzij.
func _poten(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var stap: int = s["stap"]
	var op: float = s["op"]
	var heup: float = 4.0 - s["laag"] * 0.55 + op
	for kant: float in [-1.0, 1.0]:
		for i in 3:
			var x: float = 3.6 - i * 3.5
			var uit: float = 12.0 + s["wijd"] - absf(i - 1.0) * 0.5
			var y := 0.5 + op * 0.72
			if stap in [1, 2]:
				var voor: bool = (i % 2 == 0) == ((stap == 1) == (kant < 0.0))
				uit += 1.5 if voor else -1.4
				if voor: y += 1.3
			elif stap == 3 and i == 1: y += 1.6
			var knie := Vector3(x * 1.05, maxf(heup + 1.9, 3.4), kant * (uit - 3.2))
			var g := "poot%d%d" % [kant, i]
			_staf(Vector3(x * 0.55, heup, kant * 5.0), knie, 1.35, 1.10, C["t"], g)
			_staf(knie, Vector3(x * 1.25, y, kant * uit), 1.10, 0.55, C["t"], g, 0.3)
			_kleur(Vector3(x * 1.25, y, kant * uit), Vector3.ONE * 1.3, C["d"], g)

func _steeltjes(s: Dictionary) -> void:
	var t := _T
	var oog := int(p["oog"])
	for kant: float in [-1.0, 1.0]:
		_T = t
		var w: Array = s["steelv"] if kant < 0.0 else s["steeld"]
		var van := Vector3(2.9, 11.6, kant * 2.8)
		var naar := van + Vector3(w[0], w[1], w[2] * kant)
		_staf(van, naar, 1.55, 1.15, C["b"], "kop", 1.2)
		var r := 2.5 if oog != 4 else 2.8
		var dicht := oog in [1, 3] or achter
		_bol(naar + Vector3(0, 0.6, 0), Vector3.ONE * r, OOGWIT if not dicht else C["b"], "bol%d" % kant)
		if oog == 2 and not achter: _kleur(naar + Vector3(0, 2.5, 0), Vector3(4, 1.9, 4), C["d"], "bol%d" % kant)
		_wijs("oog_ver" if kant < 0.0 else "oog", naar + Vector3(r * 0.85, 0.8, 0))

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := Vector3(a[0], a[1], a[2]) * sp
	var h := Vector3(a[3], a[4], a[5]) * sp
	var w := (Vector3(a[6], a[7], a[8]) * sp).normalized()
	var g := "arm%d" % kant
	_staf(Vector3(1.4, 2.4, kant * 6.0), e, 2.3, 2.1, JAS, g)
	_staf(e, h, 2.1, 2.2, JAS, g, 0.6)
	_kleur(h, Vector3.ONE * 2.2, JAS_D, g)                                                  # zijn manchet
	_schaar(h + (h - e).normalized() * 0.4, w, Vector3(0, 0, kant), a[9], "schaar%d" % kant)
	_wijs("glim%d" % int(kant), h + w * 6.2 + Vector3(1.4, 1.0, -0.6))
	if (kant < 0.0) != achter: _wijs("schaar", h + w * 9.0)
	var ver := kant < 0.0
	if s_heeft("kam") and ver == achter:
		_T = t
		_wijs("kam", h + w * 9.6)
	if s_heeft("doek") and ver == achter:
		_bol(h + w * 6.4, Vector3(1.4, 3.2, 2.8), DOEK, "doek")
		_bol(h + w * 6.0 + Vector3(0.3, -3.0, kant * 0.6), Vector3(1.2, 2.2, 1.7), DOEK, "doek", 1.0)
	if s_heeft("snip") and ver != achter: _wijs("snip", h + w * 9.0 + Vector3(2.0, 0, kant * 3.4))
	_T = t

func s_heeft(wat: String) -> bool: return int(doet[wat]) > 0

## Een schaar: een bolle hand, en twee vingers die naar elkaar toe buigen. w = waar hij heen wijst, opzij = de kant waar hij opengaat, hoek = hoe ver hij open is.
func _schaar(m: Vector3, w: Vector3, opzij: Vector3, hoek: float, g: String) -> void:
	var z := opzij - w * opzij.dot(w)
	if z.length() < 0.3: z = Vector3.UP * signf(opzij.z) - w * (Vector3.UP * signf(opzij.z)).dot(w)
	z = z.normalized()
	var as_ := w.cross(z)
	_blad(m + w * 1.9, w, z, Vector3(3.3, 3.5, 2.5), C["b"], g, 0.6)
	_kleur(m + w * 1.4 + Vector3(1.4, 1.2, -0.8), Vector3(1.5, 1.5, 1.2), C["e"], g)
	for t: float in [-1.0, 1.0]:
		var dik := 1.0 if t < 0.0 else 0.84
		var van := m + w * 3.0 + z * t * 1.9
		var draai := Basis(as_, t * hoek)
		var bol := van + draai * (w * 2.3 + z * t * 1.25)                                    # de bolle buitenkant
		var knie := van + draai * (w * 4.8 + z * t * 0.75)
		var punt := van + draai * (w * 7.0 - z * t * 1.15)
		_staf(van, bol, 2.0 * dik, 1.95 * dik, C["b"], g, 0.8)
		_staf(bol, knie, 1.95 * dik, 1.45 * dik, C["b"], g, 0.4)
		_staf(knie, punt, 1.45 * dik, 0.45, C["b"], g, 0.4)
		_kleur(punt, Vector3.ONE * 3.5, STAAL, g)

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {
	0: [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	-1: [".....", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."],
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: [".....", ".....", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: [".XX.", "XXoX", "XXXX", ".XX."],
}
const SNORRIJ := ["kk.............kk", "k.k...........k.k", "k....kkk.kkk....k", "kk..kkkkkkkkk..kk", ".kkkkkkk.kkkkkkk.", "...kkk.....kkk..."]
const SNOR_SIP := [".....kkk.kkk.....", "...kkkkkkkkkkk...", "..kkkk.....kkkk..", ".kkk.........kkk.", "kkk...........kkk", "kk.............kk"]
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mmmmmm", ".mttm.", "..mm.."], 2: [".ll.", "l..l"], 3: ["mmmm", "mttm", ".mm."], "juich": ["mmmmmm", "mMMMMm", "mttttm", ".mmmm."]}
const STER := ["...g...", "...w...", "..gwg..", "gwwwwwg", "..gwg..", "...w...", "...g..."]

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#3D2A2A"), "o": Color.WHITE, "r": C["e"], "k": SNOR, "l": Color("#8C3A34"), "m": Color("#7A2C34"), "M": Color("#5E2029"), "t": TONG, "w": Color.WHITE, "g": Color("#FFE7A0"), "b": KNOOP, "B": BIES, "c": KAM, "C": KAM.darkened(0.2), "s": JAS_D.darkened(0.10), "h": Color("#8A5A3C"), "H": Color("#C98B52")}
	var oog := int(p["oog"])
	var mond := int(p["mond"])
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rrr", "rrr"], K, o, spiegel)
	# de knopen en zijn borstzak met een kam
	for n: String in ["knoop", "knoop2"]: _erop(img, z, n, ["bb", "bb"], K, o, spiegel)
	_erop(img, z, "zak", ["c.c.c.", "cccccc", "ssssss", "s....s", "ssssss"] if not s_heeft("kam") else ["ssssss", "s....s", "s....s", "ssssss"], K, o, spiegel, Vector2i(0, -1))
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ["juich" if oog == 1 and mond == 3 else mond], K, o, spiegel, Vector2i(0, {1: 1, 3: 1}.get(mond, 0)))
	_rij(img, z, "snor", SNORRIJ if oog != 2 else SNOR_SIP, K, o, spiegel)
	for n: String in ["glim-1", "glim1"]: _erop(img, z, n, ["w.", ".w"], K, o, spiegel)
	if s_heeft("kam"): _erop(img, z, "kam", ["cccccccccc", "cccccccccC", "c.c.c.c.cC", "c.c.c.c.cC"], K, o, spiegel, Vector2i(0, -1), true)
	if s_heeft("ster"): _erop(img, z, "glim-1", STER, K, o, spiegel, Vector2i(3, -4), true)
	if s_heeft("snip"): _erop(img, z, "snip", ["hh.......", ".h...HH..", ".....H...", "..hh.....", "...h..hh.", ".HH....h.", ".H.......", "....HH..h", "....H..hh"], K, o, spiegel, Vector2i(3, 6), true)

## {bek, rug, schaar}: schaar = de punt van de schaar waarmee hij knipt en wijst. Per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		if rot == 0: for k: String in ["schaar"]: if _punt.has(k): uit[k] = []
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
