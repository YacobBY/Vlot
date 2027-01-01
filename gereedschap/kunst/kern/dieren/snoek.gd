# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## SNOEK, een deftige heer in een aquarium op wieltjes. Groen met gele stippen en een lange platte snuit, een monocle aan een gouden ketting, een wit boordje met een strik. Hij steekt zijn kop boven water als hij praat, en wijst met zijn vin waar hij heen gereden wil worden.
##   bubbelt (A en B)   zijn grapje: hij zakt tot zijn ogen in het water, en blaast bellen
##   bellen (A en B)    hij tikt met zijn vin tegen het glas: waar blijft iedereen?
## Slapen doet hij met zijn kin op de koperen rand, en een bel aan zijn bek die groeit en krimpt. Lopen is rollen: de wielen draaien, en het water klotst.
## Zonder bak, gewoon in de haven, is hij snoek@water.gd: die erft alles van hier, en zet alleen `bak` uit.
## Het glas en het water zijn geen vorm: na het tekenen kijkt _teken() per beeldpunt of er water voor zit, en kleurt dan wat erachter zit. Wat voor de bak langs gaat blijft zoals het is.
## Alles wat een houding anders maakt staat in DOE. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const KOPER := Color("#E3AC4C")
const KOPER_D := Color("#B67E3B")
const HOUT := Color("#A9764E")
const HOUT_D := Color("#7C5440")
const ZAND := Color("#F3DDA6")
const PLANT := Color("#63A878")
const BOORD := Color("#FFFDF6")
const STRIK := Color("#B9475B")
const GOUD := Color("#F7CF5C")
const WATER_R := [Color("#B4E3EA"), Color("#9DD6E2"), Color("#88C8DA")]      ## de lichte kant van het glas: boven, midden, onder
const WATER_L := [Color("#96CEDE"), Color("#82C0D5"), Color("#70B0CB")]      ## de schaduwkant
const WATER_T := Color("#D5F3F2")
const SCHUIM := Color("#F7FEFD")

const BAK := Vector3(8.4, 0.0, 5.8)            ## halve lengte en halve breedte van de bak
const BODEM := 4.4                             ## waar het water begint
const PEIL := 13.5                             ## en hoe hoog het staat
const RAND := 14.5                             ## de koperen rand

## op: van de vloer; kop: [vooruit, omhoog, opzij] vanaf rust; knik (voorover), draai (erbij, naar de kijker) en scheef; bek: hoe ver zijn bek open is; dicht en ver: waar zijn vinnen heen wijzen [vooruit, omhoog, naar buiten];
## klots: hoe scheef het water staat; rol: hoe ver de wielen gedraaid zijn; staart: hoe ver hij zwiept; spat: druppels; bellen: 1 en 4 = de slaapbel, klein en groot, 2 en 3 = het geborrel van `bubbelt`; los: zijn monocle valt van zijn oog.
const STIL := {"op": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "dicht": [-0.30, 0.22, 1.0], "ver": [0.45, 0.10, 1.0], "klots": 0.0, "rol": 0.0, "staart": 0.0, "spat": 0, "bellen": 0, "los": 0}
const DOE := {
	"kijk": {"kop": [-0.6, 0.9, 0.0], "draai": -0.24, "knik": -0.10, "scheef": 0.06, "staart": 0.4},
	"praatA": {"kop": [-0.2, 0.9, 0.0], "knik": -0.12, "bek": 1.0, "ver": [0.55, 0.75, 0.9], "staart": 0.3},
	"praatB": {"kop": [0.1, 0.0, 0.0], "knik": 0.03, "bek": 0.15, "ver": [0.65, 0.35, 1.0], "staart": -0.2},
	"blijA": {"kop": [-0.2, 0.8, 0.5], "scheef": 0.10, "bek": 0.5, "dicht": [0.2, 0.6, 1.0], "ver": [0.2, 0.6, 1.0], "klots": 0.06, "staart": 0.8},
	"blijB": {"kop": [-0.2, 1.4, -0.5], "scheef": -0.10, "bek": 0.5, "dicht": [0.2, 0.9, 1.0], "ver": [0.2, 0.9, 1.0], "klots": -0.06, "staart": -0.8, "spat": 1},
	"juichA": {"op": 2.4, "kop": [-0.8, 4.2, 0.0], "knik": -0.30, "bek": 1.2, "dicht": [0.0, 1.0, 0.7], "ver": [0.0, 1.0, 0.7], "klots": 0.10, "staart": 1.0, "spat": 2},
	"juichB": {"kop": [-0.4, 2.0, 0.0], "knik": -0.14, "bek": 0.8, "dicht": [0.1, 0.7, 1.0], "ver": [0.1, 0.7, 1.0], "klots": -0.08, "staart": -0.6, "spat": 1},
	"schrikA": {"op": 1.8, "kop": [-1.4, 3.6, 0.0], "knik": -0.08, "bek": 0.9, "dicht": [0.1, 0.9, 1.0], "ver": [0.1, 0.9, 1.0], "klots": 0.10, "spat": 2, "los": 1},
	"schrikB": {"kop": [-1.2, 1.2, 0.0], "bek": 0.6, "dicht": [0.3, 0.4, 1.0], "ver": [0.3, 0.4, 1.0], "klots": -0.07, "spat": 1, "los": 1},
	"sip": {"kop": [0.6, -2.6, 0.0], "knik": 0.16, "dicht": [0.6, -0.1, 0.9], "ver": [0.6, -0.1, 0.9], "staart": -0.4},
	"wijs": {"kop": [-0.6, 0.6, 0.5], "ver": [0.95, 0.85, 2.3], "knik": -0.04, "draai": 0.14},
	"wuifA": {"ver": [0.2, 1.9, 1.7], "kop": [-0.4, 0.4, 0.5], "scheef": 0.06, "draai": 0.10},
	"wuifB": {"ver": [0.6, 1.2, 2.3], "kop": [-0.4, 0.4, 0.5], "scheef": 0.02, "draai": 0.10},
	"zit": {"kop": [1.0, -1.6, 0.6], "knik": 0.02, "dicht": [0.9, 0.0, 0.9], "ver": [0.9, 0.0, 0.9], "staart": 0.2},
	"loopA": {"kop": [-0.8, 0.3, 0.0], "knik": -0.05, "klots": 0.08, "rol": 0.30, "staart": 0.9},
	"loopM": {"op": 0.4, "kop": [0.0, 0.6, 0.0], "rol": 0.85, "staart": 0.0},
	"loopB": {"kop": [0.7, 0.2, 0.0], "knik": 0.05, "klots": -0.08, "rol": 1.40, "staart": -0.9},
	"hap1": {"kop": [0.8, -1.4, 0.0], "knik": 0.16, "bek": 1.1, "klots": 0.03},
	"hap2": {"kop": [-0.2, 0.5, 0.0], "knik": -0.14, "bek": 0.1, "spat": 1},
	"slaaptA": {"kop": [1.5, -3.0, 0.7], "knik": 0.12, "scheef": 0.14, "dicht": [0.9, 0.0, 0.9], "ver": [0.9, 0.0, 0.9], "staart": -0.3, "bellen": 1},
	"slaaptB": {"kop": [1.4, -2.3, 0.6], "knik": 0.06, "scheef": 0.12, "dicht": [0.9, 0.0, 0.9], "ver": [0.9, 0.0, 0.9], "staart": -0.1, "bellen": 4},
	"bubbeltA": {"kop": [0.2, -5.0, 0.0], "knik": 0.10, "dicht": [0.3, 0.3, 1.0], "ver": [0.3, 0.3, 1.0], "bellen": 2, "klots": 0.03},
	"bubbeltB": {"kop": [0.2, -4.6, 0.0], "knik": 0.06, "dicht": [0.3, 0.5, 1.0], "ver": [0.3, 0.5, 1.0], "bellen": 3, "klots": -0.03, "staart": 0.5},
	"bellenA": {"kop": [-0.2, 0.6, 0.4], "dicht": [0.5, -0.9, 1.3], "draai": 0.10}, "bellenB": {"kop": [-0.2, 0.7, 0.4], "dicht": [0.7, -0.3, 1.5], "draai": 0.10},
}

var bak := true                   ## uit: hij zwemt (snoek@water.gd)

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#86B394"), "d": Color("#5A8A78"), "e": Color("#F0E6A4"), "l": Color("#F4EAC6"), "t": Color("#EC9160")},
		"loop": [1.5, 0.40, 0.3],                    # hij rolt
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"bubbeltA": {"oog": 0}, "bubbeltB": {"oog": 1}, "bellenA": {"oog": -1}, "bellenB": {"oog": 0}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)                        # het gebaar aan de kant die je ziet
	return s

# ------------------------------------------------------------------------------ de bak

func model() -> void:
	var s := doet
	if bak: _kar(s)
	_snoek(s)
	if not bak: _kringen(s)
	_ruim.assign([Vector3(0, 40, 0), Vector3(-14, 0, 12), Vector3(14, 0, -10), Vector3(12, 0, 10), Vector3(-15, 20, 0)])

func _kar(s: Dictionary) -> void:
	var op: float = s["op"]
	_T = Transform3D(Basis.IDENTITY, Vector3(0, op, 0))
	_doos(Vector3(0, 3.3, 0), Vector3(BAK.x + 1.1, 1.0, BAK.z + 0.9), HOUT, "kar", 0.5)
	_kleur(Vector3(0, 3.1, 0), Vector3(40, 0.34, 40), HOUT_D, "kar")
	_doos(Vector3(0, BODEM + 0.5, 0), Vector3(BAK.x - 0.4, 0.8, BAK.z - 0.4), ZAND, "zand", 0.3)
	# de koperen lijst
	for a: float in [-1.0, 1.0]:
		_staf(Vector3(-BAK.x, RAND, a * BAK.z), Vector3(BAK.x, RAND, a * BAK.z), 0.62, 0.62, KOPER, "lijst")
		_staf(Vector3(a * BAK.x, RAND, -BAK.z), Vector3(a * BAK.x, RAND, BAK.z), 0.62, 0.62, KOPER, "lijst")
		for b: float in [-1.0, 1.0]:
			if b > 0.0 and a == (1.0 if not achter else -1.0): continue                        # de hoek vooraan is alleen glas: anders staat er een paal voor zijn neus
			_staf(Vector3(a * BAK.x, BODEM, b * BAK.z), Vector3(a * BAK.x, RAND, b * BAK.z), 0.50, 0.50, KOPER, "lijst")
	# vier wielen, met een spaak die meedraait
	for x: float in [-5.6, 5.6]:
		for kant: float in [-1.0, 1.0]:
			var g := "wiel%d%d" % [int(x), int(kant)]
			_T = Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, float(s["rol"])), Vector3(x, 2.4 + op * 0.4, kant * (BAK.z + 1.5)))
			_bus(Vector3.ZERO, 0.75, 2.4, 2.4, HOUT_D, g, 0.35)
			_kleur(Vector3(0, kant * 0.8, 0), Vector3(1.75, 0.7, 1.75), HOUT, g)
			_kleur(Vector3(0, kant * 0.8, 0), Vector3(1.8, 0.9, 0.42), HOUT_D, g)
			_kleur(Vector3(0, kant * 0.8, 0), Vector3(0.42, 0.9, 1.8), HOUT_D, g)
			_kleur(Vector3(0, kant * 0.8, 0), Vector3(0.75, 1.0, 0.75), KOPER, g)
	# de duwstang
	_T = Transform3D(Basis.IDENTITY, Vector3(0, op, 0))
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(-BAK.x - 0.4, 3.6, kant * 3.8), Vector3(-BAK.x - 1.8, 9.0, kant * 3.8), 0.62, 0.62, KOPER_D, "stang")
		_staf(Vector3(-BAK.x - 1.8, 9.0, kant * 3.8), Vector3(-BAK.x - 4.6, 17.0, kant * 3.8), 0.62, 0.62, KOPER_D, "stang")
	_staf(Vector3(-BAK.x - 4.6, 17.0, -4.6), Vector3(-BAK.x - 4.6, 17.0, 4.6), 0.95, 0.95, HOUT, "greep")
	_wijs("stang", Vector3(-BAK.x - 4.6, 17.0, 0))
	# een plantje in de hoek
	for q: Array in [[-6.4, -3.6, 11.4, 0.6], [-5.2, -4.2, 9.6, -0.8], [-6.8, -2.4, 8.6, 1.2]]: _staf(Vector3(q[0], BODEM + 1.0, q[1]), Vector3(q[0] + q[3], q[2], q[1]), 0.85, 0.45, PLANT, "plant", 0.2)

# ------------------------------------------------------------------------------ de heer zelf

## Een lijf langs een paar punten: dik in het midden, met een lichte buik en gele stippen.
func _lijf(l: Array, dik: Array, g: String) -> void:
	var n := l.size() - 1
	const N := 12
	var vorig: Vector3 = l[0]
	var rv: float = dik[0]
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		var r := lerpf(dik[a], dik[a + 1], u - a)
		_staf(vorig, w, rv, r, C["b"], g, 1.0)
		if i % 2 == 1 and i < N - 1:
			for kant: float in [-1.0, 1.0]: _kleur(w + Vector3(-0.4, 0.6, kant * r * 0.95), Vector3(0.95, 0.62, 0.8), C["e"], g)
		vorig = w
		rv = r

func _snoek(s: Dictionary) -> void:
	var op: float = s["op"] if bak else float(s["op"]) * 0.5 - PEIL + 0.9                     # zwemt hij, dan ligt het water op de vloer: wat eronder zit tekent dier_rond.gd niet
	var k: Array = s["kop"]
	var st: float = s["staart"]
	_T = Transform3D(Basis.IDENTITY, Vector3(0, op, 0))
	var nek := Vector3(2.0 + k[0] * 0.5, 17.3 + k[1], k[2] * 0.6)
	var sta := Vector3(-6.4, 15.0 + k[1] * 0.2, -1.2 + st * 0.9)                                # zijn staart steekt boven het water uit
	var l: Array = [sta, Vector3(-6.3, 11.0, 0.2 + st * 0.3), Vector3(-3.4, 7.4, 1.2), Vector3(0.4, 8.0, 0.4), Vector3(1.9, 11.6 + k[1] * 0.4, 0.1), nek]
	_lijf(l, [1.0, 1.7, 3.0, 3.3, 3.3, 3.1], "lijf")
	_kleur(Vector3(4.4, 12.0, 0), Vector3(3.0, 7.0, 2.4), C["l"], "lijf")
	_staartvin(sta, st)
	_blad(Vector3(-7.8, 9.6, -0.6), Vector3(-1, 0.5, 0), Vector3(0.3, 1, 0), Vector3(1.9, 1.9, 0.5), C["t"], "rugvin", 0.4)
	var draai: float = (0.30 if not achter else -0.16) + float(s["draai"]) * (1.0 if not achter else -1.0)
	# zijn boordje en zijn strik
	var hals := _stelsel(nek + Vector3(0.2, -0.3, 0), 0.0, draai, 0.0)
	_T = Transform3D(Basis.IDENTITY, Vector3(0, op, 0)) * hals
	_bus(Vector3(0, 0, 0), 1.0, 3.7, 3.5, BOORD, "boord", 0.6)
	if not achter:
		for kant: float in [-1.0, 1.0]: _staf(Vector3(3.9, -0.5, 0), Vector3(3.8, -0.4, kant * 2.3), 0.7, 1.45, STRIK, "strik")
		_bol(Vector3(4.3, -0.5, 0), Vector3(0.9, 1.0, 0.9), STRIK, "knoop")
	_wijs("strik", Vector3(4.2, -0.6, 1.4))
	# zijn vinnen
	_T = Transform3D(Basis.IDENTITY, Vector3(0, op, 0))
	for kant: float in [-1.0, 1.0]: _vin(nek + Vector3(0.6, -2.4, kant * 2.7), s["ver"] if kant < 0.0 else s["dicht"], kant)
	_kop(Transform3D(Basis.IDENTITY, Vector3(0, op, 0)) * _stelsel(nek + Vector3(0.6 + k[0] * 0.5, 4.0, 0), float(s["knik"]) + (0.16 if achter else 0.0), draai, s["scheef"]), s)
	_T = Transform3D.IDENTITY
	_wijs("rug", Vector3(-2.0, RAND + op, 0))
	_wijs("nek", nek + Vector3(0, op, 0))

## Een waaier van vijf stralen: de buitenste zijn het langst, zodat er een inham in zit. Hij staat een beetje naar ons toe gedraaid.
func _staartvin(m: Vector3, st: float) -> void:
	var opzij := Vector3(0.7, 0, -0.7) if not achter else Vector3(0.7, 0, 0.7)
	_staf(m, m + Vector3(0, 1.4, 0), 1.0, 0.9, C["b"], "staart", 0.4)
	for i in 5:
		var h := (i - 2) * 0.36
		var w := (Vector3(st * 0.12, cos(h), st * 0.3) + opzij * sin(h) * 1.15).normalized()
		var lang: float = [6.4, 4.9, 4.0, 4.9, 6.4][i]
		var v := m + Vector3(0, 0.9, 0)
		_staf(v, v + w * lang, 0.85, 0.72, C["t"], "staart", 0.8)
		if i % 2 == 0: _kleur(v + w * lang * 0.66, Vector3.ONE * 0.85, (C["t"] as Color).darkened(0.16), "staart")
		_kleur(v + w * (lang + 0.3), Vector3.ONE * 1.25, (C["t"] as Color).lightened(0.30), "staart")

## Een vin: een waaier op een kort armpje.
func _vin(m: Vector3, w_: Array, kant: float) -> void:
	var w := Vector3(w_[0], w_[1], float(w_[2]) * kant)
	var lang := w.length()
	w = w.normalized()
	var g := "vin%d" % int(kant)
	var dw := Vector3(0, 1, 0) if absf(w.y) < 0.75 else Vector3(1, 0, 0)
	_staf(m, m + w * 2.6, 1.15, 1.0, C["b"], g, 0.4)
	_blad(m + w * (3.0 + lang * 1.5), w, dw, Vector3(3.3, 2.1, 0.7), C["t"], g, 0.6)
	_kleur(m + w * (5.6 + lang * 1.5), Vector3.ONE * 1.7, (C["t"] as Color).lightened(0.25), g)

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var open_: float = s["bek"]
	var b: Color = C["b"]
	_bol(Vector3(0, 0, 0), Vector3(4.9, 4.4, 4.5), b, "kop")
	_blad(Vector3(4.8, -0.8, 0), Vector3(1, -0.13, 0), Vector3(0, 0, 1), Vector3(5.4, 3.3, 2.1), b, "kop", 2.2)               # zijn lange snuit: plat, en spits naar voren
	_kleur(Vector3(-0.8, 4.0, 0), Vector3(6.6, 2.1, 1.7), C["d"], "kop")
	for q: Array in [[3.6, 0.9, 2.3], [5.8, 0.4, 1.5], [3.9, 1.2, -1.6]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3(0.75, 0.7, 0.6), C["e"], "kop")
	for kant: float in [-1.0, 1.0]:                                                          # zijn kieuwen
		_kleur(Vector3(-1.7, -1.0, kant * 4.1), Vector3(0.42, 2.3, 1.5), C["d"], "kop", Vector3(0, 0, -0.16))
		_kleur(Vector3(-3.2, -1.0, kant * 3.7), Vector3(0.36, 1.7, 1.5), C["d"], "kop", Vector3(0, 0, -0.16))
	if achter: for q: Array in [[-4.0, 1.0, 1.0], [-4.2, -0.8, -1.2], [-3.4, 2.2, -1.4], [-2.4, 1.0, 3.2]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * 0.8, C["e"], "kop")
	# zijn onderkaak: licht, en langer dan de bovenkant
	_T = t * _stelsel(Vector3(1.2, -2.8, 0), -0.05 + open_ * 0.36)
	_blad(Vector3(4.4, -0.3, 0), Vector3(1, 0.02, 0), Vector3(0, 0, 1), Vector3(6.3, 3.0, 1.7), C["l"], "kaak", 1.0)
	_bol(Vector3(9.0, 0.3, 0), Vector3(1.5, 1.1, 1.6), C["l"], "kaak", 1.2)
	if open_ > 0.3: _kleur(Vector3(5.0, 1.1, 0), Vector3(4.2, 0.9, 1.6), MOND, "kaak")
	_wijs("tand", Vector3(8.8, 1.6, 0.9))
	_T = t
	_wijs("oog", Vector3(2.9, 1.7, 3.6))
	_wijs("oog_ver", Vector3(4.0, 1.7, -2.8))
	_wijs("bek", Vector3(10.0, -1.6, 0))
	_wijs("gaatje", Vector3(8.2, 0.3, 0.7))
	_wijs("hoek", Vector3(2.6, -2.3, 3.5))
	_wijs("blos", Vector3(1.2, -1.2, 4.4))

# ------------------------------------------------------------------------------ zonder bak: rimpels op het water

## Een kring om zijn hals, een om zijn staart, en golfjes die hij maakt als hij zwemt.
func _kringen(s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var vaart: float = absf(float(s["rol"]))
	for q: Array in [[2.4 + float(s["kop"][0]) * 0.5, 0.0, 5.6, 1], [-6.2, 0.2, 3.2, 1]]:
		for i in 20:
			if (i + int(vaart * 7.0)) % 5 == 4: continue
			var a := TAU * i / 20.0
			var b := TAU * (i + 1) / 20.0
			_staf(Vector3(q[0] + cos(a) * q[2], 0.0, q[1] + sin(a) * q[2] * 0.9), Vector3(q[0] + cos(b) * q[2], 0.0, q[1] + sin(b) * q[2] * 0.9), 0.45, 0.45, WATER_T, "kring")
	if vaart > 0.0 and not achter:
		for kant: float in [-1.0, 1.0]:
			for i in 3: _staf(Vector3(7.0 - i * 4.4 - vaart, 0.0, kant * (3.4 + i * 2.2)), Vector3(4.2 - i * 4.4 - vaart, 0.0, kant * (4.9 + i * 2.2)), 0.45, 0.45, WATER_T, "golf")

# ------------------------------------------------------------------------------ het water

## De plaat van een gewoon dier, en daarna het water eroverheen. Per beeldpunt: waar gaat de kijklijn de bak in, en zit wat we zien daarachter?
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if zicht == 1: _oog_achter(pl, spiegel)
	if not bak: return pl
	var b: int = z["b"]
	var h: int = z["h"]
	var links: int = z["x0"] if not spiegel else -int(z["x0"]) - b
	var img := Image.create_empty(b + 4, h + 4, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx - links + 2, pl.dy - int(z["y0"]) + 2))
	var hx := BAK.x if zicht == 0 else BAK.z
	var hz := BAK.z if zicht == 0 else BAK.x
	var op: float = doet["op"]
	var klots: float = doet["klots"]
	var nek := _punt["nek"] as Vector3
	var delen: Array = []
	for v_: Dictionary in _vorm: if not v_["g"] in delen: delen.append(v_["g"])
	var zand := delen.find("zand")                                                        # het zand ligt diep: daar zit meer water voor
	if zicht == 1: nek = Vector3(nek.z, nek.y, -nek.x)
	for y in h:
		for x in b:
			var u: float = (x + z["x0"] + 0.5) / SX
			var i: float = (y + z["y0"] + 0.5) / SY
			var o := Vector3((i + u) * 0.5, 0.0, (i - u) * 0.5)
			# waar komt de kijklijn de bak binnen: boven, rechts (x) of links (z)
			var t := -999.0
			var kant := 0
			var sx := klots if zicht == 0 else 0.0
			var sz := 0.0 if zicht == 0 else -klots
			var tb := (PEIL + op + sx * o.x + sz * o.z) / (1.0 - sx - sz)
			if absf(o.x + tb) <= hx and absf(o.z + tb) <= hz: t = tb; kant = 1
			var tx := hx - o.x
			if absf(o.z + tx) <= hz and tx >= BODEM + op and tx <= PEIL + op + sx * hx + sz * (o.z + tx) and tx > t: t = tx; kant = 2
			var tz := hz - o.z
			if absf(o.x + tz) <= hx and tz >= BODEM + op and tz <= PEIL + op + sx * (o.x + tz) + sz * hz and tz > t: t = tz; kant = 3
			if kant == 0: continue
			var j := y * b + x
			var vol: bool = z["gr"][j] >= 0
			if vol and z["t"][j] - i / 3.0 > t - 0.05: continue                                # dit zit voor het glas
			var q := o + Vector3(t, t, t)
			var rechts := (kant == 2) != spiegel
			var w: Color
			if kant == 1:
				w = WATER_T
				var r := Vector2(q.x - nek.x, (q.z - nek.z) * 1.1).length()
				if r < 4.6 and r > 3.9: w = SCHUIM
				elif fposmod(q.x * 0.55 + q.z * 0.9 + sin(q.x * 1.3) * 0.5, 3.4) < 0.42: w = SCHUIM
			else:
				var d := clampi(int((PEIL + op - q.y) / 3.4), 0, 2)
				w = (WATER_R if rechts else WATER_L)[d]
				var v := (q.z if kant == 2 else q.x) * (1.0 if kant == 2 else -1.0) + q.y * 0.8            # twee schuine strepen licht op het glas
				var m := fposmod(v, 11.0)
				if m < 1.5 or (m > 2.6 and m < 3.2): w = WATER_T
				if PEIL + op + sx * q.x + sz * q.z - q.y < 0.55: w = SCHUIM
				elif (kant == 2 and q.z > hz - 0.45) or (kant == 3 and q.x > hx - 0.45): w = SCHUIM       # het lijntje van de voorste hoek
			var px := Vector2i((x if not spiegel else b - 1 - x) + 2, y + 2)
			var nu := img.get_pixelv(px)
			if nu.a == 0.0: img.set_pixelv(px, w)
			else:                                                                            # drie tinten water, en afgerond: een vel heeft maar 256 kleuren
				var tint: Color = WATER_T if kant == 1 else ((WATER_R if rechts else WATER_L)[1])
				if w == SCHUIM and kant != 1: img.set_pixelv(px, WATER_T); continue               # een glimlijn op het glas: daar kijk je niet doorheen
				img.set_pixelv(px, _rond(nu.lerp(tint, (0.60 if z["gr"][j] == zand else 0.34) if vol else 0.50)))
	_druppels(img, Vector2i(links - 2, int(z["y0"]) - 2), zicht, spiegel)
	for y in img.get_height():                                                               # ook wat niet in het water zit: bijna gelijke tinten worden een
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0: img.set_pixel(x, y, Color(roundf(c.r * 22.0) / 22.0, roundf(c.g * 22.0) / 22.0, roundf(c.b * 22.0) / 22.0))
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), links - 2 + uit.position.x, int(z["y0"]) - 2 + uit.position.y)

static func _rond(c: Color) -> Color:
	const S_ := 11.0
	return Color(roundf(c.r * S_) / S_, roundf(c.g * S_) / S_, roundf(c.b * S_) / S_)

const BEL := ["..ww..", ".w..w.", "w..w.w", "w....w", ".w..w.", "..ww.."]
const BEL_M := [".ww.", "w.ww", "w..w", ".ww."]
const BEL_K := [".w.", "w.w", ".w."]
const BEL_G := ["...www...", ".ww...ww.", ".w.....w.", "w.......w", "w.......w", "w.......w", ".w.....w.", ".ww...ww.", "...www..."]

## Van achteren zie je nog net zijn oog, met een randje van zijn monocle: zonder dat leek zijn kop op een pet.
func _oog_achter(pl: Art.Plaat, spiegel: bool) -> void:
	var q := _naar(_punt["oog"] as Vector3, 1)
	var c := Vector2i(floori(-q.x if spiegel else q.x) - pl.dx, floori(q.y) - pl.dy)
	var oog := int(p["oog"])
	var rijen: Array = [".yy..", "yhXX.", "yhXoy", "yhXXy", ".yXX.", "..yy."] if not oog in [1, 3] else [".yy..", "yhhh.", "yhhhy", "yXXXy", ".yhh.", "..yy."]
	if doet["los"]: rijen = [".....", "..XX.", "..XoX", "..XXX", "..XX.", "....."]
	var K := {"y": GOUD, "h": (C["b"] as Color).lightened(0.25), "X": Color("#33402F"), "o": Color.WHITE}
	for j in rijen.size():
		for i in 5:
			var t: String = rijen[j][i]
			if t == ".": continue
			var px := c + Vector2i((i - 2) * (-1 if spiegel else 1), j - 3)
			if Rect2i(Vector2i.ZERO, pl.img.get_size()).grow(-1).has_point(px) and pl.img.get_pixelv(px).a > 0.0: pl.img.set_pixelv(px, K[t])

func _stempel_op(img: Image, o: Vector2i, rijen: Array, m: Vector3, zicht: int, spiegel: bool, k: Color, glas := false) -> void:
	var q := _naar(m, zicht)
	var c := Vector2i(floori(-q.x if spiegel else q.x), floori(q.y)) - o
	for j in rijen.size():
		for i in (rijen[j] as String).length():
			var px := c + Vector2i(i - (rijen[j] as String).length() / 2, j - rijen.size() / 2)
			if not Rect2i(Vector2i.ZERO, img.get_size()).has_point(px): continue
			if rijen[j][i] == "w": img.set_pixelv(px, k)
			elif glas and j > 0 and j < rijen.size() - 1 and (rijen[j] as String).substr(0, i).contains("w") and (rijen[j] as String).substr(i).contains("w"):
				var nu := img.get_pixelv(px)
				img.set_pixelv(px, WATER_T)

## Druppels die opspatten, en bellen in en boven het water.
func _druppels(img: Image, o: Vector2i, zicht: int, spiegel: bool) -> void:
	var s := doet
	var op: float = s["op"]
	var blauw := Color("#8FCFE0")
	if s["spat"] > 0:
		for q: Array in [[7.4, 18.0, 5.0], [9.6, 16.6, 3.4], [-3.6, 18.4, 6.0], [3.0, 17.4, 7.6]] + ([[10.4, 20.6, 5.2], [-5.6, 21.4, 5.4], [-7.0, 18.2, -4.6], [6.6, 22.4, 8.0]] if s["spat"] > 1 else []):
			_stempel_op(img, o, ["w.", "ww", "ww"], Vector3(q[0], q[1] + op, q[2]), zicht, spiegel, blauw)
	var n: int = s["bellen"]
	if n in [1, 4]:                                                                          # slapend: een bel aan zijn bek, die groeit als hij uitademt
		var m: Vector3 = _punt["bek"] + (Vector3(1.2, 0.2, 0.6) if n == 1 else Vector3(2.0, 1.2, 0.8))
		if zicht == 0:
			_stempel_op(img, o, BEL_M if n == 1 else BEL_G, m, zicht, spiegel, Color("#5FAFC8"), true)
			_stempel_op(img, o, [".w", "..", ".."] if n == 1 else [".ww", "..w", "...", "...", "..."], m + Vector3(0, 0, 0), zicht, spiegel, Color.WHITE)
	elif n >= 2:
		var lijst: Array = [[9.6, 14.6, 3.6, BEL_M], [6.6, 14.8, 7.0, BEL_K], [10.4, 15.0, -0.4, BEL], [8.4, 10.0, 3.0, BEL_K]] if n == 2 else [[10.6, 15.4, 2.0, BEL], [11.4, 17.6, -0.6, BEL_M], [9.0, 15.0, 5.6, BEL_M], [12.6, 21.0, 0.4, BEL], [11.8, 24.0, -2.4, BEL_K], [12.8, 26.4, 0.6, BEL_M], [5.6, 14.8, 7.6, BEL_K]]
		for q: Array in lijst:
			if zicht == 1: continue
			_stempel_op(img, o, q[3], Vector3(q[0], q[1], q[2]), zicht, spiegel, Color("#7FC3D8") if n == 3 and q[1] > 16.0 else SCHUIM, true)

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}
const MONOCLE := ["..yyyyy..", ".y.....y.", "y.......y", "y.......y", "y.......y", "y.......y", "y.......y", ".Y.....Y.", "..YYYYY.."]

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#33402F"), "o": Color.WHITE, "w": Color.WHITE, "h": huid, "d": huid.darkened(0.14), "r": Color("#EBB483"), "n": (C["d"] as Color).darkened(0.25), "y": GOUD, "Y": GOUD.darkened(0.20), "b": (C["d"] as Color).darkened(0.20), "g": huid.lerp(Color.WHITE, 0.42)}
	_erop(img, z, "blos", ["rr", "rr"], K, o, spiegel, Vector2i(0, 1))
	_erop(img, z, "gaatje", ["n"], K, o, spiegel)
	_erop(img, z, "tand", ["w", "w"], K, o, spiegel, Vector2i.ZERO, true)
	_erop(img, z, "hoek", ["n.", ".n"], K, o, spiegel, Vector2i(-1, 0))
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	if not doet["los"]: _erop(img, z, "oog", ["..ggggg..", ".ggggggg.", ".ggggggg.", ".ggggggg.", ".ggggggg.", ".ggggggg.", "..ggggg.."], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog == 2: _erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	# zijn monocle, aan een ketting
	var van := _pix("oog", z, o, spiegel)
	var naar := _pix("strik", z, o, spiegel)
	var zij := -1 if not spiegel else 1
	if not doet["los"]:
		_rij(img, z, "oog", MONOCLE, K, o, spiegel, Vector2i.ZERO, true)
		if oog in [0, -1, 2]: _rij(img, z, "oog", ["ww", ".w"], K, o, spiegel, Vector2i(3, -2), true)
		if naar.y > van.y: _ketting(img, van + Vector2i(zij * 3, 4), naar, zij * 3)
	elif naar.y > van.y:                          # van schrik valt hij eruit, en bungelt aan zijn ketting
		_ketting(img, naar + Vector2i(zij * 1, 0), naar + Vector2i(zij * 5, 7), zij * 2)
		for q: Array in [[0, 0, "y"], [1, 0, "y"], [2, 0, "y"], [-1, 1, "y"], [3, 1, "y"], [-1, 2, "y"], [3, 2, "Y"], [0, 3, "Y"], [1, 3, "Y"], [2, 3, "Y"], [1, 1, "w"], [0, 1, "g"], [2, 1, "g"], [0, 2, "g"], [1, 2, "g"], [2, 2, "g"]]:
			var px := naar + Vector2i(zij * 5 - 1 + int(q[0]), 7 + int(q[1]))
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(px): img.set_pixelv(px, K[q[2]])

## Een ketting van losse gouden puntjes, die een beetje doorhangt.
func _ketting(img: Image, a: Vector2i, b: Vector2i, bocht: int) -> void:
	var n := maxi(maxi(absi(b.x - a.x), absi(b.y - a.y)), 1)
	for i in n + 1:
		var t := float(i) / n
		var q := Vector2i(roundi(lerpf(a.x, b.x, t) + sin(t * PI) * bocht), roundi(lerpf(a.y, b.y, t)))
		if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q): img.set_pixelv(q, GOUD if i % 2 == 0 else GOUD.darkened(0.24))

## {bek, rug, stang}: stang = het midden van de duwstang, voor wie hem rijdt. Per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		if rot == 0: for k: String in ["stang"]: if _punt.has(k): uit[k] = []
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
