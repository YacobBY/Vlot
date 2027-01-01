# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## SCHOL praat plat, en is het ook. Zandbruin met oranje stippen, een zoom van vinnen, een platte pet, en zijn twee ogen aan een kant, scheef boven elkaar. Van achteren is hij wit. Hij loopt op zijn staart, als een speelkaart die een wandeling maakt.
##   plat (A en B)     zijn grapje: hij valt achterover, en ligt er als een kleedje bij. Zo slaapt hij ook
##   smal (A en B)     hij draait zich opzij, en is er bijna niet meer: een streepje met twee ogen
## Van schrik maakt hij zich ook smal (schrikB). Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt; zijn platte kant kijkt naar +x, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel (recht opzij 2,1).

const PET := Color("#4C7C8C")
const PET_D := Color("#355E6E")
const STIP := Color("#F0834A")
const BUIK_D := Color("#DCCDB8")
const BUIK := Color("#FBF3E6")                  ## zijn achterkant: een platvis is van onderen wit

## op: van de vloer; laag: hij zakt; helt: voorover (min = achterover); rol: opzij; draai: erbij, naar de kijker; buig: hoe ver zijn bovenkant naar voren knikt; ver en dicht: waar zijn zijvinnen heen wijzen [vooruit, omhoog, opzij];
## voetv en voetd: [vooruit, omhoog]; pet: hoe ver die losraakt; ligt: 1 = plat op de vloer.
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "ver": [0.1, -0.5, 1.0], "dicht": [0.1, -0.5, 1.0], "voetv": [0.0, 0.0], "voetd": [0.0, 0.0], "pet": 0.0, "petscheef": 0.0, "ligt": 0, "golf": 0.0}
const DOE := {
	"kijk": {"rol": 0.08, "draai": -0.20, "petscheef": 0.10}, "praatA": {"rol": 0.03, "helt": -0.05, "ver": [0.5, 0.45, 1.0]}, "praatB": {"helt": 0.04, "ver": [0.5, -0.05, 1.0], "golf": 1.0},
	"blijA": {"rol": 0.10, "ver": [0.1, 0.6, 1.0], "dicht": [0.1, 0.3, 1.0], "petscheef": -0.08}, "blijB": {"rol": -0.10, "op": 0.8, "ver": [0.1, 0.3, 1.0], "dicht": [0.1, 0.6, 1.0], "petscheef": 0.08, "golf": 1.0},
	"juichA": {"op": 4.0, "helt": -0.08, "ver": [0.1, 1.3, 0.7], "dicht": [0.1, 1.3, 0.7], "pet": 3.0, "voetv": [1.4, 0.4], "voetd": [-1.0, 0.0]}, "juichB": {"ver": [0.1, 0.6, 1.0], "dicht": [0.1, 0.6, 1.0], "pet": 0.4, "golf": 1.0},
	"schrikA": {"op": 2.8, "helt": -0.14, "ver": [0.2, 0.9, 1.0], "dicht": [0.2, 0.9, 1.0], "pet": 4.2, "voetv": [1.6, 0.4]}, "schrikB": {"draai": -1.12, "ver": [0.1, -1.2, 0.3], "dicht": [0.1, -1.2, 0.3], "pet": 0.8},
	"sip": {"laag": 0.8, "helt": 0.34, "ver": [0.5, -1.2, 0.5], "dicht": [0.5, -1.2, 0.5], "petscheef": 0.0},
	"wijs": {"rol": -0.06, "ver": [0.35, 0.22, 1.5]}, "wuifA": {"ver": [0.1, 1.5, 0.9], "rol": 0.05}, "wuifB": {"ver": [0.2, 0.6, 1.3], "rol": 0.02, "golf": 1.0},
	"zit": {"laag": 4.6, "helt": -0.04, "voetv": [5.4, 0.9], "voetd": [5.4, 0.9], "ver": [0.4, -0.9, 0.8], "dicht": [0.4, -0.9, 0.8]},
	"loopA": {"rol": 0.17, "helt": 0.06, "voetv": [2.4, 1.2], "voetd": [-1.4, 0.0], "ver": [-0.3, -0.5, 1.0], "dicht": [0.5, -0.4, 1.0]}, "loopM": {"op": 0.7, "helt": 0.05, "voetd": [0.4, 1.0], "golf": 0.5}, "loopB": {"rol": -0.17, "helt": 0.06, "voetd": [2.4, 1.2], "voetv": [-1.4, 0.0], "ver": [0.5, -0.4, 1.0], "dicht": [-0.3, -0.5, 1.0], "golf": 1.0},
	"hap1": {"helt": 0.42, "ver": [1.0, 0.5, -0.1], "dicht": [0.6, -0.8, 0.6]}, "hap2": {"helt": 0.18, "ver": [1.0, 0.9, -0.5], "dicht": [0.6, -0.8, 0.6], "golf": 1.0},
	"slaaptA": {"ligt": 1}, "slaaptB": {"ligt": 1, "golf": 1.0},
	"platA": {"helt": -0.72, "op": 1.2, "ver": [0.1, 1.2, 0.9], "dicht": [0.1, 1.2, 0.9], "pet": 2.4, "voetv": [2.6, 1.6], "voetd": [2.2, 0.8]}, "platB": {"ligt": 1, "golf": 0.5},
	"smalA": {"draai": -0.78, "ver": [0.1, -1.0, 0.5], "dicht": [0.1, -1.0, 0.5]}, "smalB": {"draai": -1.22, "ver": [0.1, -1.2, 0.3], "dicht": [0.1, -1.2, 0.3]},
}

func _init(_pak := "") -> void:
	groot = 0.95
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#AC9560"), "d": Color("#7C6A42"), "e": Color("#EBCB8E"), "l": Color("#F3E4BA"), "t": Color("#BF9A5C")},
		"loop": [1.1, 0.34, 1.8],
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"platA": {"oog": 4, "mond": 3}, "platB": {"oog": 0, "mond": 1}, "smalA": {"oog": 0}, "smalB": {"oog": 0}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)                        # van achteren is rechts zijn andere kant
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var om := 1.0 if not achter else -1.0
	var draai: float = (0.70 + s["draai"]) if not achter else (-0.66 - s["draai"])
	var t: Transform3D
	if s["ligt"]:                                                                            # op zijn rug, met zijn ogen naar boven, en zijn kop van ons af
		t = Transform3D(Basis(Vector3.UP, -PI * 0.25 if not achter else -PI * 0.75) * Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
		t.origin = Vector3(0, 1.5, 0) - t.basis * Vector3(0, 12.0, 0)
	else:
		t = _stelsel(Vector3(0, 1.2 + s["op"] - s["laag"], 0), s["helt"], draai, float(s["rol"]) * om)
		_voeten(Transform3D(Basis(Vector3.UP, -draai), Vector3.ZERO), t, s)
	_schijf(t, s)
	for kant: float in [-1.0, 1.0]: _zijvin(t, s["ver"] if kant < 0.0 else s["dicht"], kant)
	_pet(t, s)
	if s["ligt"]: _staartje(t)
	_T = t
	_wijs("rug", Vector3(-1.4, 15.0, 0))
	_ruim.assign([Vector3(0, 40, 0), Vector3(-13, 12, 13), Vector3(13, 12, -13), Vector3(8, 0, 8)])

## Zijn lijf: een blad zo dik als een boterham, met stippen, en daarachter een zoom van vinnen die helemaal rondloopt, met stralen erin.
func _schijf(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 13.4, 0), Vector3(1.7, 8.8, 7.0), C["b"], "kop")
	_bol(Vector3(0.1, 17.8, 0), Vector3(1.7, 5.4, 5.6), C["b"], "kop", 1.0)
	_bol(Vector3(0, 7.2, 0), Vector3(1.5, 4.2, 3.6), C["b"], "kop", 2.0)
	_kleur(Vector3(-4.3, 13.0, 0), Vector3(4.0, 30, 30), BUIK, "kop")
	if achter:                                                                               # een kieuw opzij, en een paar vlekjes; geen lijn in het midden, want dan lijkt het een bil
		for k in 5: _kleur(Vector3(-2.0, 18.2 - k * 0.95, 2.5 + sin(k * 0.8) * 1.0), Vector3(1.6, 0.62, 0.42), BUIK_D, "kop")
		for q: Array in [[9.6, -3.0, 0.9], [7.4, 1.6, 0.7], [13.2, -4.4, 0.6], [11.4, 4.2, 0.75], [17.0, -2.4, 0.6]]: _kleur(Vector3(-2.0, q[0], q[1]), Vector3(1.6, q[2], q[2]), BUIK_D, "kop")
	# de zoom: het breedst in het midden, en weg bij zijn kop en zijn staart
	var hart := Vector3(-0.35, 12.6, 0)
	_bol(hart, Vector3(0.8, 8.2, 9.6), C["e"], "zoom")
	for i in 9:
		for kant: float in [-1.0, 1.0]:
			var a := lerpf(-0.98, 0.66, i / 8.0)
			var golf: float = sin(i * 1.0 + float(s["golf"]) * PI) * 0.4
			_bol(hart + Vector3(golf, sin(a) * 8.1, kant * cos(a) * 9.5), Vector3(0.75, 1.25, 1.25), C["e"], "zoom", 0.6)            # een geschulpte rand
			_kleur(hart + Vector3(0, sin(a) * 7.2, kant * cos(a) * 8.6), Vector3(4, 0.30, 2.0), C["t"], "zoom", Vector3(-a * kant, 0, 0))      # een straal
	for q: Array in [[9.6, 3.0, 1.35], [6.8, 0.2, 1.15], [10.4, -1.6, 1.0], [8.2, -4.2, 1.25], [12.6, 5.4, 0.95], [12.4, -5.2, 0.9], [21.4, 1.6, 1.0], [20.0, 4.4, 0.8], [5.6, 3.0, 0.8]]: _kleur(Vector3(1.7, q[0], q[1]), Vector3(1.7, q[2], q[2] * 0.80), STIP, "kop")
	_kleur(Vector3(2.0, 14.0, 0.2), Vector3(1.5, 2.2, 3.8), C["l"], "kop")                       # een lichte snuit
	# zijn ogen: twee bulten naast elkaar, de ene hoger dan de andere
	for q: Array in [["oog", 16.8, 2.9], ["oog_ver", 18.5, -2.0]]:
		if not achter: _bol(Vector3(1.7, q[1], q[2]), Vector3(2.0, 2.3, 2.1), C["b"], "kop", 0.6)
		_wijs(q[0], Vector3(3.6, float(q[1]) + 0.2, q[2]))
	_wijs("bek", Vector3(3.2, 13.9, 0.4))
	_wijs("wang", Vector3(2.0, 14.2, 4.8))
	_wijs("wang_ver", Vector3(2.0, 15.4, -4.6))

## Een zijvin: klein en donker, zodat je hem voor de lichte zoom ziet.
func _zijvin(t: Transform3D, w_: Array, kant: float) -> void:
	_T = t
	var w := Vector3(w_[0], w_[1], float(w_[2]) * kant)
	var lang := 2.5 * clampf(w.length(), 1.0, 1.7)
	w = w.normalized()
	var g := "vin%d" % int(kant)
	var kijker := t.basis.inverse() * (Vector3(1, 1, 1) if not achter else Vector3(-1, 1, 1)).normalized()
	var dw := kijker.cross(w).normalized() if kijker.cross(w).length() > 0.25 else Vector3(1, 0, 0)
	var m := Vector3(1.7, 11.8, kant * 6.2)
	_blad(m + w * lang * 0.95, w, dw, Vector3(lang, lang * 0.48, 0.6), C["b"], g, 0.5)
	for i: int in [-1, 0, 1]: for k in 3: _kleur(m + (w + dw * i * 0.32).normalized() * lang * (1.1 + k * 0.26), Vector3.ONE * 0.74, C["d"], g)
	_kleur(m + w * lang * 2.0, Vector3.ONE * 1.1, C["l"], g)

## Zijn staart: een steeltje en een waaier van vijf stralen. Daar loopt hij op: om de beurt met de linker en de rechter helft.
func _voeten(vloer: Transform3D, t: Transform3D, s: Dictionary) -> void:
	var punten: Array = []
	for i: int in [-2, -1, 0, 1, 2]:
		var d: Array = s["voetd"]
		var v: Array = s["voetv"]
		var q: Array = [(float(d[0]) + float(v[0])) * 0.5, (float(d[1]) + float(v[1])) * 0.5] if i == 0 else (d if (i > 0) != achter else v)
		punten.append(vloer * Vector3(0.8 + q[0], 0.6 + q[1] + s["op"] * 0.7, i * 2.3))
	_waaier(t, punten)

func _waaier(t: Transform3D, punten: Array) -> void:
	_T = Transform3D.IDENTITY
	var steel := t * Vector3(0, 3.4, 0)
	_staf(t * Vector3(0, 6.0, 0), steel, 2.1, 1.5, C["b"], "staart")
	for i: int in [0, 4, 1, 3, 2]:
		_staf(steel, punten[i], 1.0, 1.05, C["e"], "staart", 1.3)
		for k in 3: _kleur(steel.lerp(punten[i], 0.45 + k * 0.17), Vector3.ONE * 0.44, C["t"], "staart")

func _staartje(t: Transform3D) -> void: _waaier(t, [-2, -1, 0, 1, 2].map(func(i: int) -> Vector3: return t * Vector3(0, -0.6 + absf(i) * 0.3, i * 2.3)))

## Een platte pet, want wat anders.
func _pet(t: Transform3D, s: Dictionary) -> void:
	_T = t * _stelsel(Vector3(-0.2, 23.4 + float(s["pet"]), 0.2), -0.24, 0.0, 0.12 + float(s["petscheef"]))
	_bol(Vector3(-0.3, 0.3, 0), Vector3(3.2, 1.8, 4.7), PET, "pet")
	_kleur(Vector3(0, -1.0, 0), Vector3(20, 0.7, 20), PET_D, "pet")
	_blad(Vector3(2.9, -0.6, 0), Vector3(1, -0.10, 0), Vector3(0, 0, 1), Vector3(1.9, 3.3, 0.6), PET_D, "klep")
	_bol(Vector3(-0.3, 2.2, 0), Vector3(0.9, 0.6, 0.9), PET_D, "knop")
	for z: float in [-2.3, 0.0, 2.3]: _kleur(Vector3(0, 1.0, z), Vector3(9, 9, 0.28), PET_D, "pet")

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {
	0: [".www.", "wwXXw", "wXooX", "wXXXX", ".wXX."],
	-1: ["ddddd", "wwwww", "wXXXw", "wXooX", ".XXX."],
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: ["ddddd", "ddddd", "wXooX", "wXXXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."],
}
## Zijn mond staat scheef: aan de ene kant hoger dan aan de andere.
const MOND_RIJ := {0: [".....l", "....ll", "llll.."], 1: [".....m", "mmmmmm", "mMMMMm", ".mttm."], 2: [".llll.", "l....l"], 3: ["..mmm.", ".mMMMm", "mMttMm", ".mmmm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var b: Color = C["b"]
	var K := {"X": Color("#3A2C26"), "o": Color.WHITE, "w": Color("#FFF9EA"), "r": Color("#E79B76"), "d": b.darkened(0.16), "l": Color("#7E5640"), "m": Color("#7A3B3A"), "M": Color("#5C2A2E"), "t": TONG}
	var oog := int(p["oog"])
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)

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
