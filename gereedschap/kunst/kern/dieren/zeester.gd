# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## ZEESTER (Bron, het latere verhaal *Wat de sterren zeggen*): ze schrijft de voorspellingen in de krant, want er werd iemand gezocht met verstand van sterren. Oranje, met lichte noppen, in een zinken emmer met zeewater.
## Ze praat met vijf armen tegelijk, en twee daarvan hangen altijd over de rand. Ze heeft nog nooit omhoog gekeken.
##   vijf (A en B)      het kan vijf kanten op: elke arm wijst een andere kant uit
##   briefje            ze schuift een natte strook over de rand (het midden staat bij `anker` als `strook`); ook briefje_knipper
##   omhoog             voor het eerst: ze kijkt naar de sterren, en die zitten in haar ogen. Ook omhoog_knipper, omhoog_praatA en omhoog_praatB
##   duikt (A en B)     onder water: je ziet twee armpunten en belletjes
## Ze kan niet lopen: haar emmer hobbelt. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const ORANJE := Color("#F18C4C")
const ORANJE_D := Color("#CC6638")
const NOP := Color("#FFC98F")
const PUNT := Color("#F7AE6E")
const ZINK := Color("#AAB6C4")
const ZINK_D := Color("#7F8DA0")
const ZINK_L := Color("#D3DCE5")
const WATER := Color("#86C6DA")
const SCHUIM := Color("#DDF3F8")
const PAPIER := Color("#FFFAEA")
const INKT := Color("#4A2F2C")
const KEEL := Color("#9C3E44")

## hoog: hoe ver haar midden boven het water uitkomt; zij: ze leunt opzij; knik (+ = naar voren); armen: [boven, zij dichtbij, zij ver, rand dichtbij, rand ver], elk een hoek in graden (90 = omhoog, 0 = rechts van haar, 180 = links)
## en hoe ver hij naar voren steekt; rand-armen hangen over de rand (true) of zijn ook in de lucht; emmer: [van de vloer, scheef]; plons: water dat opspat.
const STIL := {"hoog": 7.9, "zij": 0.0, "knik": 0.0, "arm": [[92, 0.0], [18, 0.2], [162, 0.2]], "los": [], "emmer": [0.0, 0.0], "plons": 0.0, "krul": 0.25, "strook": 0, "mond": 0}
const DOE := {
	"kijk": {"zij": 0.10, "arm": [[104, 0.0], [34, 0.4], [170, 0.5]]},
	"praatA": {"hoog": 8.3, "zij": 0.05, "arm": [[78, 0.1], [50, 0.1], [134, 0.1]], "krul": 0.45}, "praatB": {"hoog": 7.9, "zij": -0.04, "arm": [[104, 0.1], [4, 0.5], [178, 0.5]], "krul": -0.20},
	"blijA": {"hoog": 8.3, "zij": 0.12, "arm": [[84, 0.0], [40, 0.3], [150, 0.3]], "krul": 0.5}, "blijB": {"hoog": 8.9, "zij": -0.12, "arm": [[98, 0.0], [30, 0.3], [140, 0.3]], "krul": 0.5},
	"juichA": {"hoog": 10.4, "arm": [[90, 0.0], [34, 0.1], [146, 0.1]], "los": [-40, 220], "krul": 0.1, "plons": 1.0}, "juichB": {"hoog": 8.6, "arm": [[90, 0.0], [46, 0.2], [134, 0.2]], "krul": 0.35, "plons": 0.4},
	"schrikA": {"hoog": 9.7, "knik": -0.14, "arm": [[90, -0.2], [58, 0.0], [122, 0.0]], "krul": -0.15, "plons": 1.0}, "schrikB": {"hoog": 4.7, "arm": [[90, 0.0], [30, 0.5], [150, 0.5]], "krul": 0.2, "plons": 0.4},
	"sip": {"hoog": 5.9, "knik": 0.20, "arm": [[60, -0.3], [-10, 0.5], [190, 0.5]], "krul": -0.5},
	"wijs": {"hoog": 8.1, "zij": -0.06, "arm": [[96, 0.0], [20, 0.5], [172, 0.2]], "krul": 0.0, "wijst": 1},
	"wuifA": {"arm": [[90, 0.0], [20, 0.5], [128, 0.2]], "krul": 0.3}, "wuifB": {"arm": [[90, 0.0], [20, 0.5], [158, 0.2]], "krul": -0.2},
	"zit": {"hoog": 6.3, "arm": [[94, 0.0], [6, 0.5], [174, 0.5]]},
	"loopA": {"emmer": [0.0, 0.10], "zij": 0.08, "hoog": 7.3, "plons": 0.3}, "loopM": {"emmer": [1.8, 0.0], "hoog": 8.3}, "loopB": {"emmer": [0.0, -0.10], "zij": -0.08, "hoog": 7.3, "plons": 0.3},
	"hap1": {"hoog": 7.9, "knik": 0.06, "arm": [[92, 0.0], [18, 0.2], [204, 1.2]], "krul": 0.9}, "hap2": {"hoog": 8.2, "knik": 0.02, "arm": [[92, 0.0], [18, 0.2], [210, 1.6]], "krul": 1.5},
	"slaaptA": {"hoog": 4.9, "zij": 0.16, "arm": [[66, -0.2], [-4, 0.6], [180, 0.6]], "krul": -0.4}, "slaaptB": {"hoog": 5.4, "zij": 0.16, "arm": [[68, -0.2], [-2, 0.6], [178, 0.6]], "krul": -0.4},
	"vijfA": {"hoog": 9.6, "arm": [[90, 0.0], [18, 0.0], [162, 0.0]], "los": [-46, 226], "krul": 0.0}, "vijfB": {"hoog": 9.9, "zij": 0.20, "arm": [[90, 0.0], [18, 0.0], [162, 0.0]], "los": [-46, 226], "krul": 0.0},
	"briefje": {"hoog": 7.9, "zij": -0.05, "knik": 0.06, "arm": [[96, 0.0], [20, 0.5], [200, 1.0]], "krul": 0.0, "strook": 1}, "briefje_knipper": {"als": "briefje"},
	"omhoog": {"hoog": 8.7, "knik": -0.62, "arm": [[90, -0.2], [6, 0.6], [174, 0.6]], "krul": 0.15}, "omhoog_knipper": {"als": "omhoog"}, "omhoog_praatA": {"als": "omhoog", "hoog": 9.0}, "omhoog_praatB": {"als": "omhoog"},
	"duiktA": {"hoog": -3.0, "arm": [[90, 0.0], [60, 0.3], [120, 0.3]], "weg": 1, "plons": 0.6}, "duiktB": {"hoog": -4.4, "arm": [[90, 0.0], [66, 0.3], [114, 0.3]], "weg": 1, "plons": 0.2},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ORANJE, "d": ORANJE_D, "e": NOP, "l": PUNT},
		"loop": [0.7, 0.20, 3.0], "staat": "twee", "plek": "pontkade",
		"alleen_voor": ["vijfA", "vijfB", "briefje", "briefje_knipper", "omhoog_knipper", "omhoog_praatA", "omhoog_praatB", "duiktA", "duiktB"],
		"eigen": {"vijfA": {"oog": 0, "mond": 1}, "vijfB": {"oog": 1, "mond": 1}, "briefje": {"oog": -1}, "briefje_knipper": {"oog": 3}, "omhoog": {"oog": 6}, "omhoog_knipper": {"oog": 3}, "omhoog_praatA": {"oog": 6, "mond": 3}, "omhoog_praatB": {"oog": 6}, "duiktA": {}, "duiktB": {}},
		"ook": {"vijf": "vijfA", "duikt": "duiktA"},
	}

func _begin(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): q = (DOE[q["als"]] as Dictionary).merged(q, true)
	return STIL.merged(q, true)

# ------------------------------------------------------------------------------ het hele dier

const RAND := 10.6                ## zo hoog is de rand van de emmer

func model() -> void:
	var s := doet
	var em := Transform3D(Basis(Vector3.RIGHT, float(s["emmer"][1])), Vector3(0, float(s["emmer"][0]), 0))
	_emmer(em, s)
	# haar vlak kijkt naar jou toe: van voren schuin naar rechts, van achteren zie je haar rug
	var draai := 0.52 if not achter else -0.30
	var t := em * _stelsel(Vector3(0.4, RAND + float(s["hoog"]) - 3.4, 0), float(s["knik"]), draai, 0.0) * Transform3D(Basis(Vector3.RIGHT, float(s["zij"])), Vector3.ZERO)
	_ster(t, s)
	_T = Transform3D.IDENTITY
	_wijs("rug", Vector3(-3.0, RAND + 2.0, 0))
	_ruim.append(Vector3(0, 32, 0))

func _emmer(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bus(Vector3(0, 5.3, 0), 5.2, 5.0, 7.0, ZINK, "emmer", 0.35)
	_kleur(Vector3(0, 10.6, 0), Vector3(6.1, 0.9, 6.1), WATER, "emmer")
	for y: float in [3.0, 7.6]:
		_kleur(Vector3(0, y, 0), Vector3(12, 0.34, 12), ZINK_D, "emmer")
		_kleur(Vector3(0, y + 0.6, 0), Vector3(12, 0.22, 12), ZINK_L, "emmer")
	for i in 20:                                                                                            # de omgekrulde rand
		var a := TAU * i / 20.0
		var b := TAU * (i + 1) / 20.0
		_staf(Vector3(cos(a) * 7.0, 10.4, sin(a) * 7.0), Vector3(cos(b) * 7.0, 10.4, sin(b) * 7.0), 0.62, 0.62, ZINK_L, "emmerrand")
	# het hengsel, omlaag geklapt
	var k := 1.0 if not achter else -1.0
	for i in 8:
		var a := PI * i / 8.0
		var b := PI * (i + 1) / 8.0
		_staf(Vector3(k * (5.2 + sin(a) * 2.6), 9.6 - sin(a) * 4.6, cos(a) * 6.8 - k * 0.0), Vector3(k * (5.2 + sin(b) * 2.6), 9.6 - sin(b) * 4.6, cos(b) * 6.8), 0.36, 0.36, ZINK_D, "hengsel")
	_staf(Vector3(k * 7.8, 5.0, -1.3), Vector3(k * 7.8, 5.0, 1.3), 0.74, 0.74, Color("#B98A55"), "greep")
	# schuim langs haar lijf, en spetters
	for q: Array in [[3.4, 2.0], [4.0, -2.4], [-2.6, 3.6], [1.0, 4.4]]: _bol(Vector3(q[0], 10.9, q[1]), Vector3(0.9, 0.4, 0.9), SCHUIM, "schuim")
	var pl: float = s["plons"]
	if pl > 0.0:
		for q: Array in [[6.0, 3.0, 5.0], [6.6, 5.2, -4.0], [-3.0, 4.0, 6.6], [2.6, 6.6, 7.4], [7.6, 2.0, 0.6], [-5.4, 5.0, 2.0]]: _bol(Vector3(q[0] * (0.8 + pl * 0.3), 10.6 + q[1] * pl, q[2] * (0.8 + pl * 0.3)), Vector3.ONE * (0.45 + 0.25 * pl), WATER, "spat")

## Vijf armen om een rond midden. In haar eigen vlak: u naar links en rechts (z), v omhoog (y), en x is naar jou toe.
func _ster(t: Transform3D, s: Dictionary) -> void:
	_T = t
	if not s.has("weg"):
		_bol(Vector3(0, 0, 0), Vector3(2.5, 4.7, 4.7), ORANJE, "kop")
		_bol(Vector3(1.0, -0.2, 0), Vector3(2.0, 3.9, 3.9), ORANJE, "kop", 1.6)
	var n := 0
	for q: Array in s["arm"]:
		_armpje(deg_to_rad(q[0]), q[1], float(s["krul"]) * (0.0 if n == 0 else (1.0 if n == 1 else -1.0)), n)
		n += 1
	if not (s["los"] as Array).is_empty():
		for h: float in s["los"]: _armpje(deg_to_rad(h), 0.0, 0.0, n); n += 1
	elif not s.has("weg"):
		_over_de_rand(t, 1.0)
		_over_de_rand(t, -1.0)
	_T = t
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("oog_ver", Vector3(2.7, 1.7, -2.0))
	_wijs("oog", Vector3(2.7, 1.7, 2.2))
	_wijs("bek", Vector3(3.0, -1.2, 0.1))
	_wijs("blos", Vector3(2.4, -0.4, 3.5))
	_wijs("blos_ver", Vector3(2.4, -0.4, -3.4))

## Een arm: dik waar hij begint, met een ronde punt die krult, en lichte noppen erop.
func _armpje(h: float, naar_voren: float, krul: float, n: int) -> void:
	var r := Vector3(naar_voren * 0.5, sin(h), -cos(h)).normalized()
	var w := Vector3(0, -sin(h + PI / 2.0) * -1.0, -cos(h + PI / 2.0)).normalized()
	var was := r * 2.2
	for i in 6:
		var u := (i + 1) / 6.0
		var nu := r * (2.2 + u * 8.6) + w * krul * u * u * 5.0
		_staf(was, nu, lerpf(2.5, 1.0, u - 0.166), lerpf(2.5, 1.0, u), ORANJE if i < 5 else PUNT, "kop", 0.9)
		if i in [1, 3]: _kleur(nu + Vector3(1.6, 0, 0), Vector3(1.6, 0.72, 0.72), NOP, "kop")
		was = nu
	if n == 2 and int(doet.get("strook", 0)) == 1:                                                         # een natte strook papier
		_wijs("strook", was + Vector3(1.0, -1.4, 0.2))
		var T := _T
		_T = T * Transform3D(Basis(Vector3.RIGHT, 0.06), was + Vector3(0.9, -1.6, 0.4))
		_doos(Vector3.ZERO, Vector3(0.36, 1.5, 4.0), PAPIER, "strook", 0.15)
		_T = T

## Deze twee hangen altijd over de rand, zoals iemand over een balkon hangt.
func _over_de_rand(t: Transform3D, kant: float) -> void:
	_T = Transform3D.IDENTITY
	var van := t * Vector3(0.4, -2.6, kant * 2.4)
	var hoek := (0.78 if not achter else -0.90) + kant * (-0.62 if not achter else 0.62)
	var em := Transform3D(Basis(Vector3.RIGHT, float(doet["emmer"][1])), Vector3(0, float(doet["emmer"][0]), 0))
	var rand := em * Vector3(cos(hoek) * 7.0, RAND + 0.7, sin(hoek) * 7.0)
	var punt := em * Vector3(cos(hoek) * 8.6, RAND - 4.4, sin(hoek) * 8.6)
	_staf(van, rand, 2.2, 1.7, ORANJE, "randarm%d" % kant, 0.6)
	_staf(rand, rand.lerp(punt, 0.6), 1.7, 1.35, ORANJE, "randarm%d" % kant, 1.0)
	_staf(rand.lerp(punt, 0.6), punt, 1.35, 1.0, PUNT, "randarm%d" % kant, 0.5)
	_kleur(rand.lerp(punt, 0.25) + Vector3(cos(hoek), 0.2, sin(hoek)) * 1.2, Vector3.ONE * 0.85, NOP, "randarm%d" % kant)

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]; 6 = er zitten sterren in
	0: [["k.XXX.", ".XXooX", ".XXooX", ".XXXXX", ".XoXXX", "..XXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	-1: [["......", "k.XXX.", ".XXXXX", ".XXooX", ".XXXXX", "..XXX."], [".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."]],
	1: [["......", "..XXX.", ".XX.XX", ".X...X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["......", ".ddddd", ".XXooX", ".XXXXX", ".XoXXX", "..XXX."], [".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	3: [["......", "......", "......", ".X...X", "kXX.XX", "..XXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwXXwwX", "XwXXwwX", ".XwwwX.", "..XXX.."], ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."]],
	6: [["..XXX..", ".XXsXX.", "XXsssXX", "XXXsXXX", "XsXXXsX", ".XXXXX.", "..XXX.."], ["..XXX..", ".XXsXX.", "XXsssXX", "XXXsXXX", "XsXXXsX", ".XXXXX.", "..XXX.."]],
}
const MONDEN := {0: ["m...m", ".mmm."], 1: ["m....m", "mMMMMm", ".mTTm.", "..mm.."], 2: [".mmm.", "m...m"], 3: [".mmm.", "mMMMm", "mMTTm", ".mmm."], 4: [".mm.", "mMMm", "mMMm", ".mm."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	if doet.has("weg"):                                                                                   # alleen belletjes
		_T = Transform3D.IDENTITY
		return
	var K := {"X": INKT, "k": INKT, "o": Color.WHITE, "w": Color("#FFFDF4"), "s": Color("#FFE9A0"), "d": ORANJE_D, "m": Color("#8C4036"), "M": KEEL, "T": TONG, "p": Color("#F2685A")}
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	var oog := int(p["oog"]) if OGEN.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	var mond := 4 if oog in [4] else int(p["mond"])
	if oog == 6 and mond == 0: mond = 4
	_rij(img, z, "bek", MONDEN[mond], K, o, spiegel)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	if naam.begins_with("briefje"): uit["strook"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
