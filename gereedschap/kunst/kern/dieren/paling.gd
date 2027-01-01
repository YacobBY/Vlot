# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## PALING, verkoper: zo glad als een aal, en hij praat zich overal uit. Pruimblauw en glimmend, met een lichte buik, een achterovergekamde kuif, een geruite strik en een gouden tand. Aan zijn staart hangt een koffertje. Over land kruipen kan hij echt, dat kunnen palingen.
##   glipt (A en B)    zijn grapje: hij zakt als water in elkaar, en schiet ergens anders weer omhoog
##   toont (A en B)    hij haalt zijn koffertje naar voren, en doet het open: daar blinkt van alles;  het ankerpunt `koffer` zegt waar
##   kronkelt (A en B) hij draait eromheen
## Ankers in de .json: bek, rug en koffer. Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const GLANS := Color("#A9A6D8")
const KUIF := Color("#4A3048")
const KUIF_L := Color("#A07C9A")
const STRIK := Color("#F0BC4E")
const STRIK_D := Color("#B9603F")
const GOUD := Color("#FFD45E")
const KOFFER := Color("#B4574E")
const KOFFER_D := Color("#8A3F42")
const VOERING := Color("#FFF0C9")

## De weg van zijn staart: [vooruit, omhoog, opzij], van zijn buik naar het puntje. Daar hangt zijn koffer aan.
const STAART := [[-3.6, 1.7, 1.8], [-7.6, 1.5, -0.8], [-10.8, 2.4, 2.0], [-10.2, 6.0, 4.8], [-8.6, 6.6, 5.8]]
const VOOR := [[-3.4, 1.7, 2.6], [-4.0, 1.6, 6.4], [-0.6, 1.8, 9.6], [2.8, 4.6, 10.0], [4.4, 7.4, 8.8]]
## hoog: hoe ver hij zich opricht; naar en opzij: waar zijn kop heen gaat; bocht: hoe diep de S in zijn hals is; kop: knik, draai (erbij, naar de kijker) en scheef; bek: hoe ver open; ver en dicht: waar zijn vinnen heen wijzen (gebaren doet hij met `dicht`, de vin aan onze kant: de andere zit achter zijn snuit);
## staart: zijn weg over de grond; golf: erbij, tijdens het kruipen; koffer: 1 dicht, 2 open, 0 weg; kuif: hoe ver die omhoog veert; wenk: welke wenkbrauw omhoog staat.
const STIL := {"hoog": 0.0, "naar": 0.0, "opzij": 0.0, "bocht": 0.5, "knik": 0.0, "draai": 0.0, "scheef": 0.0, "bek": 0.0, "ver": [0.3, -0.5, 1.0], "dicht": [0.3, -0.5, 1.0], "staart": STAART, "golf": 0.0, "koffer": 1, "kuif": 0.0, "op": 0.0, "plat": 0.0, "wenk": 1}
const DOE := {
	"kijk": {"opzij": -2.0, "draai": -0.26, "scheef": -0.14, "hoog": 0.8}, "praatA": {"hoog": 0.8, "naar": 0.8, "knik": -0.10, "bek": 1.0, "dicht": [-0.5, 0.55, 1.4]}, "praatB": {"hoog": -0.2, "naar": 1.0, "knik": 0.06, "bek": 0.15, "dicht": [-0.2, -0.15, 1.5], "scheef": 0.08},
	"blijA": {"opzij": 1.4, "scheef": 0.16, "bek": 0.7, "ver": [0.4, 0.7, 1.0], "dicht": [0.4, 0.4, 1.0], "bocht": 0.6}, "blijB": {"opzij": -1.4, "scheef": -0.16, "bek": 0.7, "hoog": 1.0, "ver": [0.4, 0.4, 1.0], "dicht": [0.4, 0.7, 1.0], "bocht": -0.4},
	"juichA": {"hoog": 3.0, "bocht": -0.8, "knik": -0.24, "bek": 1.3, "ver": [0.1, 1.3, 0.8], "dicht": [0.1, 1.3, 0.8], "kuif": 0.5, "op": 1.2}, "juichB": {"hoog": 1.4, "bocht": 0.6, "bek": 0.9, "ver": [0.2, 0.7, 1.0], "dicht": [0.2, 0.7, 1.0]},
	"schrikA": {"hoog": 3.0, "naar": -2.0, "bocht": -1.0, "bek": 1.0, "ver": [0.5, 0.8, 1.0], "dicht": [0.5, 0.8, 1.0], "kuif": 1.0, "wenk": 0}, "schrikB": {"hoog": 1.6, "naar": -2.4, "bocht": 0.8, "bek": 0.6, "ver": [1.0, 0.3, 0.3], "dicht": [1.0, 0.3, 0.3], "kuif": 0.6, "wenk": 0},
	"sip": {"hoog": -9.0, "naar": 2.6, "knik": 0.34, "bocht": 0.6, "ver": [0.2, -1.2, 0.6], "dicht": [0.2, -1.2, 0.6], "kuif": -0.3, "wenk": 0},
	"wijs": {"naar": -0.6, "opzij": 0.8, "dicht": [1.7, -0.06, -0.85], "scheef": 0.06}, "wuifA": {"dicht": [-0.9, 1.3, 1.0], "scheef": 0.10, "bek": 0.5}, "wuifB": {"dicht": [-1.1, 0.35, 1.3], "scheef": 0.05, "bek": 0.5},
	"zit": {"hoog": -7.4, "bocht": 1.0, "naar": 0.6},
	"loopA": {"naar": 2.6, "hoog": -5.0, "opzij": 1.6, "bocht": -0.4, "golf": 1.0, "ver": [-0.5, -0.5, 1.0], "dicht": [-0.5, -0.5, 1.0], "kuif": 0.1}, "loopM": {"naar": 3.2, "hoog": -4.0, "opzij": 0.0, "bocht": 0.2, "golf": 2.6, "ver": [-0.5, -0.4, 1.0], "dicht": [-0.5, -0.4, 1.0]}, "loopB": {"naar": 2.6, "hoog": -5.0, "opzij": -1.6, "bocht": -0.4, "golf": 4.2, "ver": [-0.5, -0.5, 1.0], "dicht": [-0.5, -0.5, 1.0], "kuif": 0.1},
	"hap1": {"naar": 4.6, "hoog": -11.0, "knik": 0.44, "bek": 1.0}, "hap2": {"naar": 0.4, "hoog": 1.0, "knik": -0.40, "bek": 0.1},
	"slaaptA": {"hoog": -20.4, "naar": 2.6, "opzij": 3.0, "knik": 0.10, "scheef": 0.16, "plat": 1.0, "ver": [0.3, -0.9, 0.6], "dicht": [0.3, -0.9, 0.6], "wenk": 0}, "slaaptB": {"hoog": -19.8, "naar": 2.6, "opzij": 3.0, "knik": 0.06, "scheef": 0.16, "plat": 1.0, "ver": [0.3, -0.8, 0.7], "dicht": [0.3, -0.8, 0.7], "wenk": 0},
	"gliptA": {"hoog": -21.0, "naar": 5.0, "opzij": -2.0, "plat": 1.0, "ver": [-1.0, 0.1, 0.5], "dicht": [-1.0, 0.1, 0.5], "golf": 1.5, "kuif": -0.2}, "gliptB": {"hoog": 3.6, "naar": 1.0, "opzij": 1.0, "bocht": -0.9, "bek": 0.8, "ver": [0.6, 0.6, 1.0], "dicht": [0.6, 0.6, 1.0], "golf": 3.0, "scheef": 0.14},
	"toontA": {"staart": VOOR, "opzij": 1.6, "naar": 0.6, "knik": 0.10, "scheef": 0.10, "dicht": [0.8, -0.3, 1.0]}, "toontB": {"staart": VOOR, "koffer": 2, "opzij": 1.0, "hoog": 0.8, "knik": -0.04, "bek": 0.8, "scheef": 0.14, "dicht": [0.7, 0.3, 1.2], "ver": [0.5, 0.5, 1.0]},
	"kronkeltA": {"bocht": 1.6, "opzij": 2.4, "scheef": 0.26, "hoog": -1.0, "ver": [0.9, 0.2, 0.4], "dicht": [0.9, 0.2, 0.4], "golf": 1.0}, "kronkeltB": {"bocht": -1.4, "opzij": -2.4, "scheef": -0.26, "hoog": 0.6, "bek": 0.5, "ver": [0.9, 0.2, 0.4], "dicht": [0.9, 0.2, 0.4], "golf": 2.6},
}

func _init(_pak := "") -> void:
	groot = 0.96
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#6C6A9E"), "d": Color("#4B4A78"), "e": Color("#8C86BE"), "l": Color("#E6E0F2"), "t": Color("#8C86BE")},
		"loop": [1.3, 0.34, 0.5],                    # hij kruipt
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"gliptA": {"oog": 0}, "gliptB": {"oog": 0, "mond": 1}, "toontA": {"oog": 0}, "toontB": {"oog": 0, "mond": 1}, "kronkeltA": {"oog": 0}, "kronkeltB": {"oog": 0, "mond": 1}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	if achter and naam == "wijs": s["dicht"] = [1.9, 0.10, 0.30]                            # van achteren zou hij anders van ons af wijzen
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var om := 1.0 if not achter else -1.0
	_T = Transform3D.IDENTITY
	var op: float = s["op"]
	# zijn lijf is een lijn: van zijn kop, in een S naar beneden, en over de grond naar het puntje van zijn staart
	var kop := Vector3(3.4 + s["naar"], maxf(25.0 + s["hoog"] + op, 3.6), float(s["opzij"]) * om)
	var f := clampf((kop.y - 3.6) / 17.0, 0.0, 1.4)                                          # hoe ver hij overeind staat
	var bocht: float = s["bocht"]
	var l: Array = [kop + Vector3(-1.4, -0.8 if f < 0.1 else -1.6, 0)]
	if f > 0.1:
		l.append(Vector3(0.4 + s["naar"] * 0.55 - bocht * 0.8, 3.0 + 11.2 * f + op, kop.z * 0.55 - bocht * 1.2 * om))
		l.append(Vector3(3.0 + s["naar"] * 0.25 + bocht * 0.7, 2.6 + 4.6 * f + op, kop.z * 0.2 + bocht * 1.0 * om))
	else: l.append(Vector3(1.0 + s["naar"] * 0.3, 2.2, -1.8 * om))
	l.append(Vector3(0.0, 2.3 + op * 0.5, 0.0))
	var weg: Array = s["staart"]
	for i in weg.size():
		var g: float = sin(float(s["golf"]) * 1.0 + i * 1.5) * 1.5 if float(s["golf"]) > 0.0 and i < 3 else 0.0
		l.append(Vector3(weg[i][0], weg[i][1], (float(weg[i][2]) + g) * om))
	_lijf(l, 3 if f > 0.1 else 2)
	if int(s["koffer"]) > 0: _koffer(l[-1], int(s["koffer"]), om)
	_T = Transform3D.IDENTITY
	var borst: Vector3 = (l[0] as Vector3).lerp(l[1], 0.98)
	for kant: float in [-1.0, 1.0]: _vin(borst + Vector3(0.6, -0.4, kant * 2.0), s["ver"] if kant < 0.0 else s["dicht"], kant)
	var draai: float = (0.42 + s["draai"]) if not achter else (-0.34 - s["draai"])
	if f > 0.1: _strik((l[0] as Vector3).lerp(l[1], 0.66) + Vector3(0.7, 0, 0), draai + (0.10 if not achter else 0.0))
	_kop(_stelsel(kop, s["knik"], draai, float(s["scheef"]) * om), s)
	_T = Transform3D.IDENTITY
	_wijs("rug", borst + Vector3(-2.4, 0, 0))
	_ruim.assign([Vector3(0, 40, 0), Vector3(-12, 12, 10), Vector3(12, 0, -8), Vector3(8, 0, 10)])

## Het gladde lijf: dik bij zijn borst, en steeds dunner naar zijn staart, met een lichte buik, een streep glans, en een zoom van een vin over zijn rug.
func _lijf(l: Array, recht: int) -> void:
	var n := l.size() - 1
	const N := 30
	var vorig: Vector3 = l[0]
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		var t0 := float(i) / N
		var t1 := (i + 1.0) / N
		var r0 := lerpf(2.5, 2.75, t0 / 0.3) if t0 < 0.3 else lerpf(2.75, 0.75, pow((t0 - 0.3) / 0.7, 1.15))
		var r1 := lerpf(2.5, 2.75, t1 / 0.3) if t1 < 0.3 else lerpf(2.75, 0.75, pow((t1 - 0.3) / 0.7, 1.15))
		_staf(vorig, w, r0, r1, C["b"], "lijf", 0.5)
		var m := vorig.lerp(w, 0.5)
		if u < recht - 0.3: _kleur(m + Vector3(0.90, 0, 0.44 if not achter else -0.3) * r0 * 1.06, Vector3(r0 * 0.84, r0 * 1.0, r0 * 0.74), C["l"], "lijf")       # zijn lichte buik, zolang hij overeind staat
		elif u > recht + 0.4: _kleur(m + Vector3(0, r0 * 0.95, 0), Vector3(r0 * 1.0, r0 * 0.34, r0 * 0.34), GLANS, "lijf")        # glans over zijn rug
		_kleur(m + Vector3(0.1, 0.4, -r0 * 0.9), Vector3(r0 * 0.5, r0 * 0.9, r0 * 0.5), GLANS, "lijf")
		if i % 2 == 0 and i > 2 and i < N - 3:                                                   # de vin over zijn rug
			var langs := (w - vorig).normalized()
			var uit := (Vector3(0, 1, 0) if u > recht + 0.2 else Vector3(-1, 0.25, 0))
			_blad(m + uit * (r0 + 0.3), uit, langs, Vector3(1.0, 1.5, 0.45), C["e"], "rugvin", 0.5)
		vorig = w

func _vin(m: Vector3, w_: Array, kant: float) -> void:
	_T = Transform3D.IDENTITY
	var w := Vector3(w_[0], w_[1], float(w_[2]) * kant)
	var lang := 2.5 * clampf(w.length(), 1.0, 1.7)
	w = w.normalized()
	if w.x > 0.8:                                                                            # wijst hij, dan steekt zijn vin voorbij zijn hals
		var naar_ := m + Vector3(3.4, -0.9, kant * 0.6)
		_staf(m, naar_, 1.3, 1.15, C["e"], "vin%d" % int(kant))
		m = naar_ - w * 0.8
		lang = 4.4
	var kijker := (Vector3(1, 1, 1) if not achter else Vector3(-1, 1, 1)).normalized()
	var dw := kijker.cross(w).normalized() if kijker.cross(w).length() > 0.25 else Vector3(1, 0, 0)
	_blad(m + w * lang, w, dw, Vector3(lang, lang * 0.52, 0.6), C["e"], "vin%d" % int(kant), 0.5)
	for i: int in [-1, 0, 1]: for k in 3: _kleur(m + (w + dw * i * 0.3).normalized() * lang * (1.15 + k * 0.26), Vector3.ONE * 0.74, C["d"], "vin%d" % int(kant))

## Een geruite strik.
func _strik(m: Vector3, draai: float) -> void:
	_T = _stelsel(m, 0.0, draai, 0.0)
	_bus(Vector3(0, 0, 0), 0.6, 2.9, 2.8, WIT_, "boord", 0.3)
	if achter: return
	for kant: float in [-1.0, 1.0]: _staf(Vector3(3.0, -0.4, 0), Vector3(2.9, -0.2, kant * 3.0), 0.7, 1.75, STRIK, "strik")
	_bol(Vector3(3.5, -0.4, 0), Vector3(0.9, 1.0, 0.9), STRIK_D, "knoop")
	_wijs("ruit", Vector3(4.4, -0.2, 2.6))
	_wijs("ruit_ver", Vector3(4.4, -0.2, -2.6))

const WIT_ := Color("#FBF8F2")

## Zijn koffertje hangt aan het puntje van zijn staart. Is het open, dan staat het deksel omhoog en blinkt er van alles.
func _koffer(punt: Vector3, hoe: int, om: float) -> void:
	_T = Transform3D(Basis(Vector3.UP, (-PI * 0.25 if not achter else -PI * 0.75) + 0.10 * om), punt + Vector3(0, -3.9, 0))
	_wijs("koffer", Vector3(0.8, 0.4 if hoe == 1 else 1.6, 0))
	_doos(Vector3(0, 0, 0), Vector3(1.3, 2.4, 3.5), KOFFER, "koffer", 0.4)
	for z: float in [-3.1, 3.1]: for y: float in [-2.0, 2.0]: _kleur(Vector3(0, y, z), Vector3(3, 0.8, 0.8), GOUD, "koffer")
	_kleur(Vector3(0, 0.6, 0), Vector3(5, 0.28, 9), KOFFER_D, "koffer")
	if hoe == 1:
		_staf(Vector3(0, 2.4, -1.1), Vector3(0, 3.6, -0.9), 0.42, 0.42, KOFFER_D, "hengsel")
		_staf(Vector3(0, 3.6, -0.9), Vector3(0, 3.6, 0.9), 0.42, 0.42, KOFFER_D, "hengsel")
		_staf(Vector3(0, 3.6, 0.9), Vector3(0, 2.4, 1.1), 0.42, 0.42, KOFFER_D, "hengsel")
		_kleur(Vector3(1.3, 0.6, 0), Vector3(0.6, 0.6, 0.6), GOUD, "koffer")
	else:
		_doos(Vector3(-1.3, 4.3, 0), Vector3(0.6, 2.2, 3.5), KOFFER, "deksel", 0.4, Vector3(0, 0, 0.22))
		_kleur(Vector3(-0.7, 4.3, 0), Vector3(0.7, 1.7, 3.0), VOERING, "deksel")
		_kleur(Vector3(0.2, 2.4, 0), Vector3(1.2, 0.8, 3.0), VOERING, "koffer")
		for q: Array in [[-2.0, 1.0, "g"], [0.0, 1.3, "r"], [2.0, 1.0, "b"]]: _bol(Vector3(0.3, 2.3 + float(q[1]) * 0.3, q[0]), Vector3.ONE * 0.95, {"g": GOUD, "r": Color("#7FC8B4"), "b": Color("#E98FA0")}[q[2]], "waar%d" % int(q[0]))
		_wijs("blink", Vector3(0.6, 4.6, 0))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var open_: float = s["bek"]
	_bol(Vector3(0, 0, 0), Vector3(3.9, 3.3, 3.5), C["b"], "kop")
	_blad(Vector3(3.2, -0.5, 0), Vector3(1, -0.08, 0), Vector3(0, 0, 1), Vector3(4.4, 2.5, 1.7), C["b"], "kop", 1.6)               # een spitse snuit
	_kleur(Vector3(1.0, 2.0, -1.4), Vector3(1.8, 1.3, 0.9), GLANS, "kop")
	_T = t * _stelsel(Vector3(0.8, -1.7, 0), 0.02 + open_ * 0.34)
	_blad(Vector3(3.0, -0.2, 0), Vector3(1, 0.05, 0), Vector3(0, 0, 1), Vector3(4.1, 2.2, 1.1), C["l"], "kaak", 1.0)
	if open_ > 0.3: _kleur(Vector3(3.8, 0.8, 0), Vector3(3.0, 0.8, 1.4), MOND, "kaak")
	_wijs("tand", Vector3(5.2, 0.7, 1.5))
	_T = t
	# zijn vetkuif: van achteren naar voren gekamd, omhoog, en met een krul over zijn voorhoofd
	var k: float = s["kuif"]
	var q: Array = [Vector3(-3.6, 1.6, 0), Vector3(-1.8, 3.4 + k * 0.6, 0), Vector3(0.9, 4.9 + k * 2.2, 0), Vector3(3.1, 5.2 + k * 3.4, 0), Vector3(4.0, 3.9 + k * 3.8, 0)]
	for i in 4: _staf(q[i], q[i + 1], [1.0, 1.55, 1.75, 1.35][i], [1.55, 1.75, 1.35, 0.7][i], KUIF, "kuif", 0.4)
	for z: float in [-1.0, 1.0]: _staf(Vector3(-2.2, 2.4, z * 1.5), Vector3(1.0, 3.6 + k * 1.2, z * 1.3), 0.9, 1.0, KUIF, "kuif", 0.5)
	_kleur(Vector3(1.0, 6.3 + k * 2.2, -0.5), Vector3(2.2, 0.8, 0.7), KUIF_L, "kuif")
	_wijs("oog", Vector3(2.5, 1.2, 2.7))
	_wijs("oog_ver", Vector3(3.2, 1.2, -2.3))
	_wijs("bek", Vector3(7.0, -1.0, 0))
	_wijs("neus", Vector3(6.6, 0.3, 0.8))
	_wijs("hoek", Vector3(2.2, -1.9, 2.9))
	_wijs("wang", Vector3(1.4, -0.8, 3.2))

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]: met een half ooglid, want hij heeft alles al gezien
	0: [["ddddd", "wXXXw", "wXooX", "wXXXX", ".XXX."], ["dddd", "wXXw", "wXoX", "wXXX", ".XX."]],
	-1: [["ddddd", "ddddd", "wXXXw", "wXooX", ".XXX."], ["dddd", "dddd", "wXXw", "wXoX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "wXooX", "wXXXX", ".XXX."], ["dddd", "dddd", "wXoX", "wXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var K := {"X": Color("#25233B"), "o": Color.WHITE, "w": Color("#FFFBEF"), "d": C["e"], "b": KUIF, "r": Color("#C98AB0"), "n": C["d"], "l": Color("#3C3A60"), "y": GOUD, "Y": STRIK_D, "s": Color.WHITE}
	if oog != 4: _erop(img, z, "wang", ["rr", "rr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if int(doet["wenk"]) == 1 and oog != 4:       # een wenkbrauw omhoog: "voor jou een speciale prijs"
		_erop(img, z, "oog", [".bbb.", "b...b"], K, o, spiegel, Vector2i(0, -5))
		_erop(img, z, "oog_ver", ["bbbb"], K, o, spiegel, Vector2i(0, -3))
	elif oog == 2:
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -4))
	_erop(img, z, "neus", ["n"], K, o, spiegel)
	if oog != 2 and oog != 4: _erop(img, z, "hoek", ["l..", ".ll"], K, o, spiegel, Vector2i(-1, 0))       # een mondhoek die altijd lacht
	if float(doet["bek"]) > 0.3: _erop(img, z, "tand", ["y", "y"], K, o, spiegel, Vector2i.ZERO, true)
	if _punt.has("ruit"): for n: String in ["ruit", "ruit_ver"]: _erop(img, z, n, ["Y.Y.", ".Y.Y"], K, o, spiegel)               # twee rijen blokjes: met drie rijen staat er een x
	if _punt.has("blink") and int(doet["koffer"]) == 2: for q: Array in [[-7, -6], [6, -8], [0, -11]]: _erop(img, z, "blink", [".s.", "sys", ".s."], K, o, spiegel, Vector2i(q[0], q[1]), true)

## {bek, rug, koffer}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "koffer": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
