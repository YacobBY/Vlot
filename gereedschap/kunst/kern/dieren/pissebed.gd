# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## DE PISSEBED (Hup). Hij woont in het brievenbusje bij Krul, houdt het klepje van binnen vast, en is in verhaal 2 de tweede die in de bus stapt. Klein, rond en leigrijs, met een schild van
## zeven platen, twee lange sprieten, een vriendelijk gezicht en veertien poten die allemaal tegelijk haast hebben.
##   rol (A, M, B)     doe("rol"): hij rolt zich op, en blijft een balletje. Zo rolt Mier hem de bus in
##   pissebed@bal      voor het spel een eigen dier, in hetzelfde vel: alleen het balletje (rust), het gluurt (kijk, praat) en het slaapt
##   drijft (A, B)     op zijn rug, met zijn poten omhoog: zo ligt hij in zee
## Anker: kop (voor een hoedje of een wolkje). Maten zoals bij Krul: vanaf het voetpunt, x naar voren, y omhoog, z opzij; 1 maat is 1,5 kunstpixel.
const Zet := preload("res://kern/dieren/_zet.gd")
const SCHILD := Color("#8E95B4")
const SCHILD_L := Color("#AEB5CE")
const NAAD := Color("#646A8C")
const ZOOM := Color("#CDD2E2")                 ## de lichte rand van elke plaat
const KOP := Color("#F0DFCB")
const POTEN := Color("#C9A98E")
const SPRIET := Color("#6B5A66")
const PLAAT := 2.75                            ## hoe breed een plaat is

## kop: [vooruit, omhoog]; lijf: [vooruit, omhoog, voorover]; stap: waar de poten zijn in hun golf; spriet: waar ze heen wijzen [vooruit, omhoog, naar buiten] van de verre en de nabije; bal: 0 plat, 1 helemaal rond; op: van de vloer
const STIL := {"kop": [8.0, 5.2], "knik": 0.0, "draai": 0.50, "scheef": 0.0, "lijf": [-1.4, 4.9, 0.0], "stap": 0.0, "ver": [3.6, 5.6, 1.0], "dicht": [2.8, 5.4, 1.9], "bal": 0.0, "op": 0.0, "adem": 0.0, "gluurt": 0.0}
const DOE := {
	"kijk": {"kop": [8.2, 6.2], "knik": -0.14, "scheef": -0.14, "ver": [5.0, 5.4, 0.4], "dicht": [1.0, 6.6, 2.2]},
	"praatA": {"kop": [8.2, 5.9], "knik": -0.10, "ver": [4.0, 5.6, 1.6], "dicht": [3.2, 5.4, 2.4]},
	"praatB": {"kop": [8.0, 5.0], "knik": 0.04},
	"blijA": {"kop": [8.0, 6.2], "knik": -0.10, "scheef": 0.10, "ver": [2.6, 6.4, 2.2], "dicht": [1.8, 6.2, 3.2], "stap": 0.5, "lijf": [-1.4, 5.2, -0.06]},
	"blijB": {"kop": [8.0, 6.6], "knik": -0.10, "scheef": -0.10, "ver": [3.2, 6.0, 1.4], "dicht": [2.4, 5.8, 2.4], "op": 1.2, "lijf": [-1.4, 5.2, -0.06]},
	"juichA": {"kop": [6.8, 10.4], "knik": -0.10, "lijf": [-1.6, 6.4, -0.52], "ver": [2.0, 6.8, 2.4], "dicht": [1.2, 6.6, 3.4], "stap": 0.25},
	"juichB": {"kop": [7.0, 9.4], "knik": -0.04, "lijf": [-1.6, 6.0, -0.44], "ver": [3.2, 6.0, 1.6], "dicht": [2.4, 5.8, 2.6], "stap": 0.75},
	"schrikA": {"kop": [7.4, 6.8], "knik": -0.16, "op": 2.6, "ver": [1.0, 7.0, 1.4], "dicht": [0.2, 6.8, 2.2], "stap": 0.5},
	"schrikB": {"bal": 1.0},
	"sip": {"kop": [8.2, 4.0], "knik": 0.24, "ver": [5.4, 0.6, 1.6], "dicht": [4.6, 0.4, 2.6], "lijf": [-1.4, 4.5, 0.04]},
	"wijs": {"kop": [8.4, 5.6], "draai": 0.36, "ver": [7.6, 2.2, -0.2], "dicht": [1.6, 5.8, 2.0]},
	"wuifA": {"kop": [8.0, 5.6], "scheef": -0.08, "dicht": [0.6, 5.2, 5.0]},
	"wuifB": {"kop": [8.0, 5.6], "scheef": -0.04, "dicht": [3.6, 6.2, 0.6]},
	"loopA": {"stap": 0.0, "kop": [8.3, 5.0], "ver": [4.4, 4.8, 1.0], "dicht": [3.6, 4.6, 1.8]},
	"loopM": {"stap": 0.33, "kop": [8.2, 5.3], "lijf": [-1.4, 5.1, 0.0], "ver": [4.0, 5.2, 1.0], "dicht": [3.2, 5.0, 1.8]},
	"loopB": {"stap": 0.66, "kop": [8.1, 5.1], "ver": [3.6, 5.6, 1.0], "dicht": [2.8, 5.4, 1.8]},
	"zit": {"kop": [7.8, 4.5], "lijf": [-1.4, 4.1, 0.0], "ver": [3.2, 5.0, 1.0], "dicht": [2.4, 4.8, 1.9]},
	"slaaptA": {"bal": 1.0}, "slaaptB": {"bal": 1.0, "adem": 1.0},
	"hap1": {"kop": [8.4, 4.2], "knik": 0.22, "ver": [3.0, 5.6, 1.4], "dicht": [2.2, 5.4, 2.2]},
	"hap2": {"kop": [8.6, 3.6], "knik": 0.34, "ver": [2.4, 6.0, 1.6], "dicht": [1.6, 5.8, 2.4]},
	"rolA": {"bal": 0.5, "kop": [6.8, 4.0], "knik": 0.5, "ver": [3.0, 1.6, 1.4], "dicht": [2.2, 1.4, 2.2]},
	"rolM": {"bal": 1.0, "op": 1.4}, "rolB": {"bal": 1.0},
	"bal_gluurt": {"bal": 1.0, "gluurt": 1.0}, "bal_praat": {"bal": 1.0, "gluurt": 1.0, "op": 0.7},
	"drijftA": {"om": 1, "stap": 0.0}, "drijftB": {"om": 1, "stap": 0.5},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": KOP, "d": Color("#CDB294"), "e": SCHILD, "l": Color("#FBF1E2")},
		"loop": [0.9, 0.16, 0.6],
		"staat": "twee",
		"plek": "beekweg",
		"eigen": {"rolA": {"oog": 3}, "rolM": {}, "rolB": {}, "bal_gluurt": {"oog": 0}, "bal_praat": {"oog": 0}, "bal_knipper": {"oog": 3}, "drijftA": {"oog": 1, "mond": 1}, "drijftB": {"oog": 1, "mond": 1}},
		"ook": {"pissebed@bal/rust": "rolB", "pissebed@bal/knipper": "rolB", "pissebed@bal/kijk": "bal_gluurt", "pissebed@bal/praatA": "bal_praat", "pissebed@bal/praatB": "bal_gluurt", "pissebed@bal/schrikA": "rolM", "pissebed@bal/schrikB": "rolB",
			"pissebed@bal/slaaptA": "slaaptA", "pissebed@bal/slaaptB": "slaaptB", "pissebed@bal/blijA": "bal_praat", "pissebed@bal/blijB": "bal_gluurt", "pissebed@bal/loopA": "rolB", "pissebed@bal/loopM": "rolM", "pissebed@bal/loopB": "rolB"},
	}

func _begin(naam: String) -> Dictionary:
	if naam == "knipper": naam = "rust"
	if naam == "bal_knipper": naam = "bal_gluurt"
	return STIL.merged(DOE.get(naam, {}), true)

var _plank := Transform3D.IDENTITY              ## van een punt in de wereld naar een punt op zijn schild
var _rond := false

func model() -> void:
	var s := doet
	_rond = float(s["bal"]) >= 1.0
	for n: String in ["bek", "oog", "oog_ver", "wang", "wang_ver"]: _wijs(n, Vector3(0, -60, 0))
	_plank = Transform3D(Basis.IDENTITY, Vector3(0, -60, 0))
	if _rond: _bal(s)
	elif s.has("om"): _op_zijn_rug(s)
	else: _loopt(s)
	if float(s["op"]) > 0.0: Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(0, s["op"], 0)))
	_ruim.assign([Vector3(14, 20, 0), Vector3(-14, 16, 0), Vector3(12, 0, 8)])

func _loopt(s: Dictionary) -> void:
	var l: Array = s["lijf"]
	var half: float = 1.0 - float(s["bal"]) * 0.25
	var t := Transform3D(Basis(Vector3.BACK, -float(l[2])), Vector3(l[0], l[1], 0))
	_T = t
	_bol(Vector3(0, 0.3, 0), Vector3(9.4 * half, 5.0 / half, 5.9), SCHILD, "schild")
	_bol(Vector3(-0.1, -1.7, 0), Vector3(9.9 * half, 2.7, 6.7), SCHILD, "schild", 1.2)
	for kant: float in [-1.0, 1.0]: _staf(Vector3(-8.2 * half, -2.2, kant * 1.5), Vector3(-10.8 * half, -2.9, kant * 2.3), 0.9, 0.45, SCHILD_L, "staart%d" % kant)
	_plank = t.affine_inverse()
	_wijs("rug", Vector3(-0.6, 5.4 / half, 0))
	# zeven paar poten, in een golf
	for i in 7:
		var x := (6.0 - i * 2.35) * half
		var g := sin(TAU * (i / 3.5 + float(s["stap"])))
		for kant: float in [-1.0, 1.0]:
			var q := Vector3(x + g * 0.9 * kant, 0.35 + maxf(0.0, g * kant) * 0.7, kant * 7.3)
			if float(l[2]) < -0.3 and i < 3: q = t * Vector3(x + 1.0 + g, -4.6, kant * (5.6 + i * 0.3))       # juichen: de voorste zijn los van de grond
			_T = Transform3D.IDENTITY
			_staf(t * Vector3(x, -2.6, kant * 4.4), q, 0.62, 0.50, POTEN, "poot", 0.2)
	_kop(_stelsel(Vector3(s["kop"][0], s["kop"][1], 0), s["knik"], float(s["draai"]) if not achter else -0.4, s["scheef"]), s)

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	_bol(Vector3(0, 0, 0), Vector3(3.5, 3.7, 4.0), KOP, "kop")
	_bol(Vector3(0.8, -0.9, 0), Vector3(3.1, 2.7, 3.7), KOP, "kop", 1.4)
	_bol(Vector3(-1.0, 1.5, 0), Vector3(3.3, 2.9, 4.3), SCHILD_L, "kapje")          # de voorste plaat, als een petje
	for kant: float in [-1.0, 1.0]:
		var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
		var van := Vector3(1.6, 3.0, kant * 1.7)
		var naar := van + Vector3(float(w[0]) - ((2.0 if kant < 0.0 else 3.4) if float(w[1]) > 4.0 else 0.0), w[1], (float(w[2]) + 0.5) * kant)      # omhoog en opzij: recht naar voren zie je ze niet
		var knie := van.lerp(naar, 0.5) + Vector3(-0.5, 1.5, 0.3 * kant)
		_staf(van, knie, 0.52, 0.46, SPRIET, "spriet%d" % kant)
		_staf(knie, naar, 0.46, 0.40, SPRIET, "spriet%d" % kant)
		_bol(naar, Vector3.ONE * 0.85, SPRIET, "spriet%d" % kant)
	_wijs("oog_ver", Vector3(3.1, 0.4, -2.2))
	_wijs("oog", Vector3(3.0, 0.4, 2.3))
	_wijs("bek", Vector3(3.8, -1.7, 0))
	_wijs("wang", Vector3(2.7, -1.2, 3.1))
	_wijs("wang_ver", Vector3(3.0, -1.2, -2.9))
	_wijs("kop", Vector3(0, 4.4, 0))

## Een balletje: de platen lopen eromheen. Met `gluurt` staat er een kier open, met twee ogen erin.
func _bal(s: Dictionary) -> void:
	var r := 6.5 + float(s["adem"]) * 0.25
	_T = Transform3D(Basis(Vector3.UP, 0.34 if not achter else -0.34), Vector3(0, r, 0))
	_bol(Vector3.ZERO, Vector3(r, r, r * 0.94), SCHILD, "schild")
	_plank = _T.affine_inverse()
	_wijs("rug", Vector3(0, r + 0.3, 0))
	_wijs("bek", Vector3(r, 0, 0))
	_wijs("kop", Vector3(0, r + 0.6, 0))
	_T = Transform3D.IDENTITY
	if float(s["gluurt"]) <= 0.0 or achter:
		_bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, KOP, "kop")
		return
	var t := Transform3D(Basis(Vector3.UP, -0.10), Vector3(0, r, 0))
	_T = t
	_bol(Vector3(3.6, 0.5, 1.2), Vector3(3.4, 2.6, 4.9), Color("#4D4560"), "kier")
	_bol(Vector3(4.2, 0.3, 1.2), Vector3(3.5, 2.1, 4.4), KOP, "kop")
	_wijs("oog_ver", Vector3(7.2, 0.9, -0.7))
	_wijs("oog", Vector3(6.6, 0.9, 3.4))

func _op_zijn_rug(s: Dictionary) -> void:
	_T = Transform3D(Basis.IDENTITY, Vector3(-1.0, 1.0, 0))
	_bol(Vector3(0, 0, 0), Vector3(9.4, 3.9, 6.4), SCHILD, "schild")
	_plank = _T.affine_inverse()
	_bol(Vector3(0.2, 1.9, 0), Vector3(8.2, 2.8, 5.0), KOP, "buik")
	for i in 5: _kleur(Vector3(4.8 - i * 2.4, 2.2, 0), Vector3(0.35, 4, 7), C["d"], "buik")
	for i in 6:
		var x := 5.0 - i * 2.1
		for kant: float in [-1.0, 1.0]:
			var g := sin(TAU * (i / 3.0 + float(s["stap"])) + kant)
			_staf(Vector3(x, 3.2, kant * 2.9), Vector3(x + g * 1.0, 7.0 + g * 0.6, kant * 4.3), 0.6, 0.5, POTEN, "poot", 0.2)
	_wijs("rug", Vector3(0, 5, 0))
	_kop(_stelsel(Vector3(8.0, 3.6, 0), -0.55, 0.5 if not achter else -0.4, 0.0), STIL.merged({"ver": [3.4, 3.4, 1.8], "dicht": [2.8, 3.0, 2.8]}, true))

## De platen: elke plaat is een bolle band met een lichte zoom, en ertussen een donkere naad.
func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	var delen: Array = []
	for w: Dictionary in _vorm: if not w["g"] in delen: delen.append(w["g"])
	var gn := delen.find("schild")
	if gn < 0: return z
	var om := _plank.basis.inverse()
	for y: int in z["h"]:
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] != gn: continue
			var u: float = (x + z["x0"] + 0.5) / SX
			var i: float = (y + z["y0"] + 0.5) / SY
			var som: float = z["t"][j] * 3.0
			var qy := (som - i) / 3.0
			var q := Vector3((som - qy + u) * 0.5, qy, (som - qy - u) * 0.5)
			if zicht == 1: q = Vector3(-q.z, q.y, q.x)
			if doet["op"] > 0.0: q.y -= doet["op"]
			var l := _plank * q
			var f: float
			var langs: Vector3
			if _rond:
				f = fposmod(atan2(l.y, l.x) / TAU * 9.0 + 0.15, 1.0)
				langs = (om * Vector3(-l.y, l.x, 0)).normalized()
			else:
				f = fposmod(l.x / PLAAT + 0.5 + absf(l.z) * 0.03, 1.0)
				langs = om * Vector3.RIGHT
			z["kl"][j] = NAAD if f < 0.16 else (ZOOM if f < 0.34 else (SCHILD_L if f < 0.62 else SCHILD))
			var n: Vector3 = z["n"][j]
			if zicht == 1: n = Vector3(-n.z, n.y, n.x)
			n = (n + langs * (0.5 - f) * 0.9).normalized()
			z["n"][j] = n if zicht == 0 else Vector3(n.z, n.y, -n.x)
	return z

const OOG := {
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", ".XX."]],
	-1: [[".....", ".XXX.", "XXooX", "XXXXX", ".XXX."], ["....", ".XX.", "XXoX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [[".....", "XXXXX", "XXooX", "XXXXX", ".XXX."], ["....", "XXXX", "XXoX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [[".XXXX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XXXX."], [".XXX.", "XwwwX", "XwXXX", "XwXXX", ".XXX."]],
}
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mmmm", "mttm", ".mm."], 2: [".ll.", "l..l"], 3: [".mm.", "mttm", ".mm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Ogen.OOG, "o": Color.WHITE, "w": Color.WHITE, "p": Color("#F2A99C"), "l": Color("#9C7458"), "m": MOND, "t": TONG}
	var oog := int(p["oog"])
	if not _rond:
		_erop(img, z, "wang", ["pp", "pp"], K, o, spiegel)
		_erop(img, z, "wang_ver", ["p", "p"], K, o, spiegel)
		_rij(img, z, "bek", MOND_RIJ.get(int(p["mond"]), MOND_RIJ[0]), K, o, spiegel)
	elif float(doet["gluurt"]) <= 0.0: return
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "kop": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
