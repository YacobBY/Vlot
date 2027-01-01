# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## OOR, de goudvis van de fontein in Praatum (Klopt, het latere verhaal *Ik heb de vis niet opgegeten*): de enige in de stad die luistert. Oud, met bleke vlekken en een staart vol rafels, en zijn hoofd altijd een beetje scheef.
## Hij hangt met zijn hoofd boven water. Het voetpunt ligt op het water, en wat eronder zit zie je niet.
##   luistert (A en B)  zijn vin achter zijn oor, zoals iemand die je nog niet helemaal verstond; ook luistert_knipper
##   hapt (A en B)      naar lucht, als het water te warm is
##   duikt (A en B)     weg: alleen zijn staart wuift nog boven water
## In een emmer is hij `goudvis@emmer`, en `goudvis@bek` is alleen zijn staart, voor aan de snavel van de burgemeester. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const GOUD := Color("#F3A03F")
const GOUD_D := Color("#CF7030")
const BLEEK := Color("#FFE6BE")
const VIN := Color("#F4A94C")
const VIN_L := Color("#F9C273")
const RAFEL := Color("#FFE9C4")
const SCHUIM := Color("#DDF3F8")
const WATER := Color("#86C6DA")
const INKT := Color("#3E2A2E")
const KEEL := Color("#9C3E44")

## op: hoe hoog hij uit het water komt; knik (+ = neus omlaag); draai; scheef; zwiep: zijn staart opzij; dicht en ver: waar zijn twee vinnen heen wijzen; bek: hoe ver open; plons: spetters; kring: hoe wijd de rimpel is.
const STIL := {"op": 0.0, "knik": 0.0, "draai": 0.0, "scheef": 0.14, "zwiep": 0.0, "dicht": [-0.30, 0.10, 1.0], "ver": [0.30, 0.10, 1.0], "bek": 0.0, "plons": 0.0, "kring": 1.0}
const DOE := {
	"kijk": {"draai": -0.55, "knik": -0.04, "scheef": 0.20, "zwiep": 0.5},
	"praatA": {"op": 0.5, "knik": -0.05, "zwiep": 0.3, "ver": [0.55, 0.45, 1.0]}, "praatB": {"zwiep": -0.2, "ver": [0.40, 0.15, 1.0]},
	"blijA": {"op": 0.7, "scheef": 0.24, "zwiep": 0.9, "dicht": [-0.20, 0.55, 1.0], "ver": [0.20, 0.55, 1.0]}, "blijB": {"op": 1.1, "scheef": -0.06, "zwiep": -0.9, "dicht": [-0.20, 0.30, 1.0], "ver": [0.20, 0.30, 1.0]},
	"juichA": {"op": 9.5, "knik": -0.10, "scheef": 0.10, "zwiep": 0.6, "dicht": [-0.30, 0.90, 0.9], "ver": [0.20, 0.90, 0.9], "plons": 1.0, "kring": 1.3}, "juichB": {"op": 2.2, "knik": -0.20, "zwiep": -0.6, "dicht": [-0.30, 0.60, 1.0], "ver": [0.20, 0.60, 1.0], "plons": 0.5, "kring": 1.5},
	"schrikA": {"op": 3.0, "knik": -0.16, "scheef": 0.0, "dicht": [-0.30, 0.70, 0.9], "ver": [0.20, 0.70, 0.9], "plons": 0.8, "kring": 1.2}, "schrikB": {"op": -2.2, "scheef": 0.06, "dicht": [-0.30, 0.20, 1.0], "plons": 0.3, "kring": 1.1},
	"sip": {"op": -1.7, "knik": 0.16, "scheef": 0.26, "dicht": [-0.50, -0.30, 1.0], "ver": [0.10, -0.30, 1.0], "slap": 1},
	"wijs": {"op": 0.6, "scheef": 0.04, "ver": [1.0, 0.50, 0.55], "zwiep": 0.3},
	"wuifA": {"op": 0.5, "ver": [0.20, 1.0, 0.70], "zwiep": 0.4}, "wuifB": {"op": 0.5, "ver": [0.55, 0.55, 1.0], "zwiep": -0.1},
	"zit": {"op": -1.4, "knik": 0.04},
	"loopA": {"op": -0.6, "knik": 0.14, "scheef": 0.04, "zwiep": 1.1, "draai": 0.08, "dicht": [-0.70, 0.0, 0.8], "ver": [-0.20, 0.0, 1.0], "kring": 0.0}, "loopM": {"op": -0.3, "knik": 0.10, "scheef": 0.04, "kring": 0.0}, "loopB": {"op": -0.6, "knik": 0.14, "scheef": 0.04, "zwiep": -1.1, "draai": -0.08, "dicht": [-0.10, 0.0, 1.0], "ver": [0.40, 0.0, 0.8], "kring": 0.0},
	"hap1": {"op": -0.8, "knik": 0.34, "scheef": 0.06, "bek": 1.0}, "hap2": {"op": -1.5, "knik": 0.46, "scheef": 0.06},
	"slaaptA": {"op": -2.6, "knik": 0.10, "scheef": 0.34, "slap": 1, "kring": 0.9}, "slaaptB": {"op": -2.1, "knik": 0.08, "scheef": 0.34, "slap": 1, "kring": 1.1},
	"luistertA": {"op": 0.6, "scheef": 0.36, "draai": -0.24, "oorvin": [-0.55, 1.0, 0.10], "zwiep": 0.3}, "luistertB": {"op": 0.9, "scheef": 0.42, "draai": -0.28, "oorvin": [-0.30, 1.0, 0.16], "zwiep": -0.1}, "luistert_knipper": {"als": "luistertA"},
	"haptA": {"op": 0.9, "knik": -0.42, "scheef": 0.06, "bek": 1.0, "dicht": [-0.5, -0.10, 1.0], "ver": [0.0, -0.10, 1.0]}, "haptB": {"op": -0.3, "knik": -0.28, "scheef": 0.10, "dicht": [-0.5, -0.30, 1.0], "ver": [0.0, -0.30, 1.0]},
	"duiktA": {"weg": 1, "zwiep": 0.9, "kring": 0.55}, "duiktB": {"weg": 1, "zwiep": -0.9, "kring": 0.72},
}

var emmer := false                 ## goudvis@emmer.gd zet dit aan: dan hangt hij in een emmer
const RAND := 10.6

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": GOUD, "d": GOUD_D, "e": VIN, "l": BLEEK},
		"loop": [1.0, 0.24, 1.4], "staat": "twee", "plek": "praatplein",
		"alleen_voor": ["luistert_knipper", "haptA", "haptB"],
		"eigen": {"luistertA": {"oog": 0}, "luistertB": {"oog": -1}, "luistert_knipper": {"oog": 3}, "haptA": {"oog": 2, "mond": 4}, "haptB": {"oog": 2, "mond": 3}, "duiktA": {}, "duiktB": {}},
		"ook": {"luistert": "luistertA", "hapt": "haptA", "duikt": "duiktA"},
	}

func _begin(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): q = (DOE[q["als"]] as Dictionary).merged(q, true)
	var s: Dictionary = STIL.merged(q, true)
	if achter and naam in ["wijs", "wuifA", "wuifB"]: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var peil := RAND if emmer else 0.0
	var draai: float = (-0.26 if not achter else 0.30) + float(s["draai"]) * (1.0 if not achter else -1.0)
	var t := _stelsel(Vector3(0.0, peil + 2.5 + float(s["op"]), 0), -0.34 + float(s["knik"]), draai, float(s["scheef"]) * (1.0 if not achter else -1.0))
	if s.has("weg"):
		_waaiert(Vector3(0, peil - 0.6, 0), 1.0, float(s["zwiep"]), "kop")
		_T = Transform3D(Basis.IDENTITY, Vector3(0, peil, 0))
		_wijs("kop", Vector3(0, 3.0, 0))
		_wijs("bek", Vector3(0, 3.0, 0))
		_wijs("oog", Vector3(0, 3.0, 0))
		_wijs("oog_ver", Vector3(0, 3.0, 0))
	else:
		_romp(t, s)
		_staart(t, s)
		if not s.has("oorvin"): _rugvin(t, s)
		for kant: float in [-1.0, 1.0]:
			var w: Array = s["ver"] if kant < 0.0 else s["dicht"]
			if kant > 0.0 and s.has("oorvin"): _oorvin(t, s["oorvin"])
			else: _vin(t, kant, Vector3(w[0], w[1], float(w[2]) * kant))
	_water(s, peil)
	_T = Transform3D.IDENTITY
	_wijs("rug", Vector3(-3.0, peil + 5.0, 0))
	_ruim.append(Vector3(0, peil + 16.0, 0))

func _romp(t: Transform3D, _s: Dictionary) -> void:
	_T = t
	_bol(Vector3(-0.6, -0.2, 0), Vector3(6.4, 5.3, 4.7), GOUD, "kop")
	_bol(Vector3(2.5, 0.3, 0), Vector3(4.7, 4.9, 4.7), GOUD, "kop", 2.0)
	_bol(Vector3(6.1, -0.7, 0), Vector3(1.7, 1.7, 2.1), GOUD, "kop", 1.6)
	_bol(Vector3(-6.2, -0.4, 0), Vector3(3.0, 2.6, 2.0), GOUD, "kop", 2.0)
	_kleur(Vector3(3.0, -3.9, 0), Vector3(6.4, 2.9, 5.0), BLEEK, "kop")                                     # zijn buik, en de bleke vlekken van een oude vis
	_kleur(Vector3(2.2, 4.9, 1.6), Vector3(2.5, 1.5, 2.3), BLEEK, "kop")
	_kleur(Vector3(-3.6, 2.6, 3.9), Vector3(2.0, 1.5, 1.6), BLEEK, "kop")
	_kleur(Vector3(-3.0, 3.4, -3.4), Vector3(1.7, 1.5, 1.6), BLEEK, "kop")
	_wijs("kop", Vector3(3.0, 2.0, 0))
	_wijs("oog", Vector3(4.7, 1.8, 3.3))
	_wijs("oog_ver", Vector3(6.1, 2.1, -1.5))
	_wijs("bek", Vector3(7.7, -0.9, 0.1))
	_wijs("blos", Vector3(4.6, -1.4, 3.7))
	_wijs("schub", Vector3(-3.0, 0.2, 4.1))
	_wijs("kieuw", Vector3(0.9, 0.2, 4.7))

## Een vin is een vlies van brede stralen over elkaar, elk een andere lengte: zo rafelt de rand. Hier en daar mist er een stukje.
func _waaier(voet: Vector3, naar: Vector3, dwars: Vector3, hoeken: Array, lang: Array, breed: float, g: String) -> void:
	naar = naar.normalized()
	dwars = (dwars - naar * dwars.dot(naar)).normalized()
	for i in hoeken.size():
		var h: float = hoeken[i]
		var l: float = lang[i]
		var v := naar * cos(h) + dwars * sin(h)
		var opzij := dwars * cos(h) - naar * sin(h)
		_blad(voet + v * l, v, opzij, Vector3(l, breed, 0.6), VIN if i % 2 == 0 else VIN_L, g, 0.3)
		_kleur(voet + v * l * 1.95, Vector3.ONE * breed * 0.72, RAFEL, g)

func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var z: float = float(s["zwiep"]) * 0.42
	var slap := 0.34 if s.has("slap") else 0.0
	_waaier(Vector3(-7.0, 0.4, 0), Vector3(-0.95, 0.62 - slap, z), Vector3(0.62, 0.95, z * 0.3), [-1.10, -0.76, -0.42, -0.06, 0.30, 0.66, 0.98], [2.9, 3.7, 3.1, 2.5, 3.5, 4.5, 3.6], 1.35, "staart" if not s.has("weg") else "kop")

func _rugvin(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var plat := 0.55 if s.has("slap") else 0.0
	for i in 5:
		var h: float = [1.9, 2.9, 2.2, 2.6, 1.5][i]
		var voet := Vector3(2.0 - i * 1.5, 4.4 - absf(i - 1.0) * 0.30, 0)
		var w := Vector3(-0.50 - i * 0.12 - plat, 0.9, 0.0).normalized()
		_blad(voet + w * h * 0.7, w, Vector3(1, 0.4, 0), Vector3(h, 1.25, 0.5), VIN if i % 2 == 0 else VIN_L, "rugvin", 0.3)
		_kleur(voet + w * h * 1.6, Vector3.ONE * 0.85, RAFEL, "rugvin")

func _vin(t: Transform3D, kant: float, w: Vector3) -> void:
	_T = t
	var hoog := w.normalized().y > 0.7
	var voet := Vector3(1.0 if not hoog else 0.0, -1.0 if not hoog else 0.4, kant * 4.3)
	_waaier(voet, w, Vector3(-1, 0, 0) if not hoog else Vector3(1, 0, 0), [-0.56, -0.14, 0.30], [1.7, 2.4, 2.0], 1.15, "vin%d" % kant)

## Zijn vin achter zijn oor, als een hand. Waar hij heen wijst is hier echt omhoog, hoe scheef zijn hoofd ook staat.
func _oorvin(t: Transform3D, w: Array) -> void:
	_T = Transform3D.IDENTITY
	var naar := Vector3(w[0], w[1], w[2]).normalized()
	_waaier(t * Vector3(0.6, 2.6, 4.2), naar, Vector3(1, 0, -0.6), [-0.62, -0.20, 0.24, 0.66], [2.4, 3.3, 3.6, 2.7], 1.35, "vin1")

## Alleen zijn staart, rechtop (k = 1) of omlaag (k = -1), plat naar jou toe. Twee lobben, en rafels.
func _waaiert(voet: Vector3, k: float, zwiep: float, g: String) -> void:
	_T = Transform3D.IDENTITY
	var opzij := Vector3(1, 0, -1 if not achter else 1).normalized()                                        # plat naar jou toe, van voren en van achteren
	var w := (Vector3(0, k, 0) + opzij * zwiep * 0.30).normalized()
	_staf(voet, voet + w * 2.8, 2.0, 1.1, GOUD, g, 0.6)
	_waaier(voet + w * 2.2, w + opzij * zwiep * 0.20, opzij, [-0.82, -0.52, -0.20, 0.12, 0.44, 0.76], [3.2, 4.3, 3.1, 2.7, 4.4, 3.5], 1.3, g)

## Rimpels om hem heen, en spetters.
func _water(s: Dictionary, peil: float) -> void:
	_T = Transform3D(Basis.IDENTITY, Vector3(0, peil, 0))
	var k: float = s["kring"]
	if k > 0.0 and not emmer:
		for q: Array in [[8.6, -14, 26], [8.6, 38, 104], [11.0, 18, 60], [11.0, 72, 86]]:      # [straal, van, tot] in graden; 45 is recht naar jou toe
			var n := maxi(2, roundi((float(q[2]) - float(q[1])) / 10.0))
			for i in n:
				var a := deg_to_rad(lerpf(q[1], q[2], float(i) / n) + (90.0 if achter else 0.0))
				var b := deg_to_rad(lerpf(q[1], q[2], float(i + 1) / n) + (90.0 if achter else 0.0))
				_staf(Vector3(cos(a), 0.0, sin(a)) * float(q[0]) * k, Vector3(cos(b), 0.0, sin(b)) * float(q[0]) * k, 0.42, 0.42, SCHUIM, "kring")
	elif k <= 0.0 and not emmer:                                                                            # hij zwemt: een boeggolf naar achteren
		for kant: float in [-1.0, 1.0]:
			for i in 3: _staf(Vector3(7.4 - i * 4.2, 0.0, kant * (2.6 + i * 2.1)), Vector3(4.4 - i * 4.2, 0.0, kant * (4.2 + i * 2.1)), 0.42, 0.42, SCHUIM, "golf")
	var pl: float = s["plons"]
	if pl > 0.0:
		for q: Array in [[6.0, 3.0, 5.0], [7.0, 5.0, -3.0], [-4.0, 4.0, 6.0], [1.6, 5.6, 7.0], [7.6, 2.0, 1.6], [-5.4, 5.0, -2.0]]: _bol(Vector3(q[0] * (0.8 + pl * 0.3), 0.4 + q[1] * pl, q[2] * (0.8 + pl * 0.3)), Vector3.ONE * (0.45 + 0.25 * pl), WATER, "spat")

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]: rond, met een gouden randje
	0: [[".gggg.", "gXXXXg", "gXXooX", "gXXooX", "gXXXXg", ".gggg."], [".ggg.", "gXXXg", "gXooX", "gXooX", "gXXXg", ".ggg."]],
	-1: [["......", "dddddd", "gXXXXg", "gXXooX", "gXXXXg", ".gggg."], [".....", "ddddd", "gXXXg", "gXooX", "gXXXg", ".ggg."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["......", "..dddd", "ddgXXg", "gXXooX", "gXXXXg", ".gggg."], [".....", "ddd..", "gXXdd", "gXooX", "gXXXg", ".ggg."]],
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [[".gggg.", "gwwwwg", "gwXXwg", "gwXXwg", "gwwwwg", ".gggg."], [".ggg.", "gwwwg", "gwXXg", "gwXXg", "gwwwg", ".ggg."]],
}
const MONDEN := {0: [".ll.", "lMMl", ".ll."], 1: ["l..l", "lMMl", ".ll."], 2: [".mm.", "m..m"], 3: [".lll.", "lMMMl", "lMMMl", ".lll."], 4: [".lll.", "lMMMl", "lMMMl", "lMMMl", ".lll."]}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if doet.has("weg"): return
	var K := {"X": INKT, "o": Color.WHITE, "w": Color("#FFFDF4"), "g": Color("#FFD36E"), "d": GOUD_D, "l": Color("#F9C98C"), "m": Color("#A04A34"), "M": KEEL, "p": Color("#F0744C"), "s": GOUD.darkened(0.12)}
	_rij(img, z, "schub", ["s...s...", ".sss.sss", "..s...s."], K, o, spiegel)
	if achter: return
	_rij(img, z, "kieuw", [".d", "d.", "d.", "d.", ".d"], K, o, spiegel)
	_rij(img, z, "blos", ["ppp", ".pp"], K, o, spiegel)
	var oog := int(p["oog"]) if OGEN.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	_rij(img, z, "bek", MONDEN[4 if oog == 4 else int(p["mond"])], K, o, spiegel)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt.get(k, _punt["rug"]), 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
