# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## SNEEUWDRAAK (Hup, het latere winterverhaal *Das is zijn d kwijt*): een draak van sneeuwballen, rond en wit, met hoorns van ijspegels en vleugels die veel te klein zijn. Hij is verlegen, hij is verkouden, en hij blaast geen vuur maar vlokken.
## Hij staat op vier poten; op zijn rug is plaats voor wie mee wil (`anker` `rug`, en `neus` voor Krul, op het puntje van zijn neus).
##   blaast (A en B)    vlokken in plaats van vuur
##   niest (A en B)     A: haaa... B: tsjie
##   verlegen           hij verstopt zich achter zijn vleugel, en die is veel te klein; ook verlegen_knipper
##   glijdt             op zijn buik over het ijs, met zijn poten opzij
##   bal, half          opgerold tot een sneeuwbal, en half open: zo vouwt hij zich uit (`bal`, `half`, `rust`)
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const SNEEUW := Color("#F5F7FA")
const SNEEUW_D := Color("#CBD9E8")
const IJS := Color("#B5DCEC")
const IJS_D := Color("#86BBD6")
const IJS_L := Color("#DDF1F7")
const ROOD := Color("#F6BDB8")
const INKT := Color("#33384A")
const KEEL := Color("#B9808E")

## op: van de grond; laag: door zijn poten; kop: [naar voren, omhoog, opzij]; knik; draai; scheef; vl: vleugels omhoog; staart: opzij; bek; poot: een voorpoot van de grond, [naar voren, omhoog, naar buiten]; stap: hoe zijn poten staan, [voor dichtbij, voor ver, achter dichtbij, achter ver].
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "zij": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "vl": 0.0, "staart": 0.0, "bek": 0.0, "poot": [], "stap": [[0, 0], [0, 0], [0, 0], [0, 0]], "vorm": ""}
const DOE := {
	"kijk": {"draai": -0.50, "kop": [-0.4, 0.4, -0.8], "scheef": 0.10, "staart": 0.5},
	"praatA": {"kop": [0.0, 0.5, 0.0], "knik": -0.08, "bek": 1.5, "vl": 0.2}, "praatB": {"bek": 0.4, "knik": 0.03},
	"blijA": {"vl": 0.9, "scheef": 0.12, "staart": 0.8, "kop": [0.0, 0.6, 0.0]}, "blijB": {"vl": -0.2, "op": 1.0, "scheef": -0.08, "staart": -0.6, "kop": [0.0, 1.0, 0.0]},
	"juichA": {"op": 3.6, "vl": 1.1, "kop": [-0.6, 1.6, 0.0], "knik": -0.16, "bek": 1.4, "staart": 0.9, "stap": [[1.2, 0.8], [0.6, 0.4], [-1.0, 0.2], [-0.6, 0.6]]}, "juichB": {"vl": -0.3, "kop": [-0.2, 0.8, 0.0], "knik": -0.08, "bek": 0.8, "staart": -0.5, "laag": 0.6},
	"schrikA": {"op": 2.0, "vl": 1.2, "kop": [-2.6, 1.4, 0.0], "knik": -0.14, "bek": 0.9, "staart": 0.9}, "schrikB": {"vl": 0.9, "kop": [-2.2, 0.4, 0.0], "bek": 0.6, "laag": 0.5},
	"sip": {"kop": [1.4, -6.4, 0.0], "knik": 0.30, "vl": -0.6, "laag": 0.6, "staart": -0.3},
	"wijs": {"poot": [7.4, 5.4, 2.4], "kop": [0.0, 0.4, 0.6], "draai": -0.10}, "wuifA": {"poot": [3.4, 11.0, 4.6], "kop": [-0.6, 0.2, 1.0], "scheef": 0.10}, "wuifB": {"poot": [6.0, 8.0, 5.6], "kop": [-0.6, 0.2, 1.0], "scheef": -0.02, "vl": 0.5},
	"zit": {"laag": 2.6, "stap": [[1.6, 0.0], [1.6, 0.0], [1.0, 0.0], [1.0, 0.0]], "kop": [0.0, 0.4, 0.0]},
	"loopA": {"stap": [[1.8, 0.9], [-1.4, 0.0], [-1.4, 0.0], [1.6, 0.9]], "zij": 0.04, "staart": 0.4, "kop": [0.4, -0.2, 0.0]}, "loopM": {"op": 0.4}, "loopB": {"stap": [[-1.4, 0.0], [1.8, 0.9], [1.6, 0.9], [-1.4, 0.0]], "zij": -0.04, "staart": -0.4, "kop": [0.4, -0.2, 0.0]},
	"hap1": {"kop": [3.0, -12.0, 0.0], "knik": 0.44, "bek": 1.0}, "hap2": {"kop": [3.2, -14.0, 0.0], "knik": 0.54, "bek": 0.3},
	"slaaptA": {"laag": 3.0, "kop": [1.0, -17.4, 5.0], "knik": 0.10, "draai": 0.34, "vl": -0.7, "staart": 1.4}, "slaaptB": {"laag": 2.6, "kop": [1.0, -16.9, 5.0], "knik": 0.06, "draai": 0.34, "vl": -0.5, "staart": 1.4},
	"blaastA": {"kop": [0.4, 1.2, 0.0], "knik": -0.22, "bek": 1.9, "vl": 0.6, "vlok": 1}, "blaastB": {"kop": [0.6, 1.0, 0.0], "knik": -0.18, "bek": 1.9, "vl": 0.4, "vlok": 2},
	"niestA": {"kop": [-2.4, 2.0, 0.0], "knik": -0.50, "bek": 1.1, "vl": 0.8, "staart": 0.3}, "niestB": {"kop": [2.6, -4.6, 0.0], "knik": 0.36, "bek": 1.8, "vl": -0.5, "staart": -0.9, "op": 0.8, "vlok": 3},
	"verlegen": {"voor": 1, "kop": [-1.8, -6.0, 4.6], "knik": 0.10, "scheef": 0.16, "draai": 0.16, "vl": -0.2, "laag": 0.6, "staart": 0.9}, "verlegen_knipper": {"als": "verlegen"},
	"glijdt": {"laag": 5.0, "helt": 0.0, "spreid": 1, "kop": [1.2, -1.0, 0.0], "vl": 1.0, "staart": 0.3},
	"bal": {"vorm": "bal"}, "half": {"vorm": "half", "laag": 2.6, "kop": [-6.0, -9.6, 1.0], "knik": 0.20, "vl": -0.5, "staart": 1.4},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": SNEEUW, "d": SNEEUW_D, "e": ROOD, "l": Color.WHITE},
		"loop": [1.0, 0.30, 1.4], "staat": "vier", "plek": "geitwei",
		"alleen_voor": ["verlegen", "verlegen_knipper", "niestA", "niestB"],
		"eigen": {"blaastA": {"mond": 3}, "blaastB": {"mond": 3}, "niestA": {"oog": 3, "mond": 3}, "niestB": {"oog": 1, "mond": 3}, "verlegen": {"oog": -1}, "verlegen_knipper": {"oog": 3}, "glijdt": {"oog": 1, "mond": 1}, "bal": {}, "half": {"oog": -1}},
		"ook": {"blaast": "blaastA", "niest": "niestA"},
	}

func _begin(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): q = (DOE[q["als"]] as Dictionary).merged(q, true)
	return STIL.merged(q, true)

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	if s["vorm"] == "bal": return _bal()
	var t := Transform3D(Basis(Vector3.RIGHT, float(s["zij"])) * Basis(Vector3.BACK, -float(s["helt"])), Vector3(0, float(s["op"]) - float(s["laag"]), 0))
	_poten(s)
	_staart(t, s)
	_T = t
	_bol(Vector3(-1.5, 9.0, 0), Vector3(8.6, 7.6, 8.2), SNEEUW, "lijf")
	_bol(Vector3(3.2, 7.6, 0), Vector3(6.2, 6.0, 6.8), SNEEUW, "lijf", 2.5)
	for q: Array in [[-6.4, 12.6, 3.4, 1.9], [0.6, 15.6, -3.2, 1.8], [-3.0, 6.4, 7.0, 2.2], [4.0, 10.8, 4.6, 1.8]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * float(q[3]), SNEEUW_D, "lijf")       # waar de ballen op elkaar geplakt zijn
	_vleugels(t, s)
	var k: Array = s["kop"]
	var kop := t * Vector3(10.0, 24.0, 0) + Vector3(k[0], k[1], k[2] if not achter else -float(k[2]))
	kop.y = maxf(kop.y, 4.0)
	_hals(t, kop)
	_kop(_stelsel(kop, s["knik"], (0.34 if not achter else -0.24) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = t
	_wijs("rug", Vector3(-3.0, 15.6, 0))
	_T = Transform3D.IDENTITY
	_ruim.append(Vector3(0, 36.0, 0))
	if s.has("vlok"): _ruim.append(Vector3(25.0, 16.0, -6.0)); _ruim.append(Vector3(24.0, 4.0, 2.0))         # ruimte voor de vlokken

func _poten(s: Dictionary) -> void:
	_T = Transform3D.IDENTITY
	var st: Array = s["stap"]
	var op: float = float(s["op"]) * 0.9
	for i in 4:
		var kant := 1.0 if i in [0, 2] else -1.0
		var voor := i < 2
		var q: Array = st[i]
		var m := Vector3((5.4 if voor else -6.2) + float(q[0]), 1.9 + float(q[1]) + op, kant * (4.9 if voor else 5.4))
		if s.has("spreid"): m = Vector3(8.0 if voor else -9.0, 2.0, kant * 9.0)
		var g := "poot%d" % i
		var w: Array = s["poot"]
		var hier := i == (1 if not achter else 0)                                                           # de poot die buiten zijn lijf uitsteekt: wit op wit zie je niet
		if voor and hier and not w.is_empty():
			m += Vector3(w[0], w[1], float(w[2]) * kant)
			_staf(Vector3(4.6, 7.4 - float(s["laag"]), kant * 5.2), m, 2.3, 2.1, SNEEUW, g, 0.6)
		elif not s.has("spreid"): _staf(m + Vector3(-0.4, 4.0, -kant * 0.4), m, 2.5, 2.3, SNEEUW, g, 0.6)
		_bol(m, Vector3(2.7, 2.0, 2.5), SNEEUW, g, 0.6)
		for j in 3: _bol(m + Vector3(2.1, -0.9, (j - 1) * 1.4), Vector3(0.8, 0.7, 0.62), IJS, "nagel%d" % i)

## Zijn staart: sneeuwballen op een rij, van groot naar klein.
func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var z := 1.0 if not achter else -1.0
	var u: float = float(s["staart"]) * z
	var laag: float = s["laag"]
	for i in 5:
		var v := i / 4.0
		var m := Vector3(-9.6 - v * 7.6 + maxf(float(s["staart"]) - 1.0, 0.0) * v * 9.0, 5.2 - v * 1.6 + v * v * 3.6 + laag * (1.0 if v > 0.2 else 0.4), u * v * 6.0 + maxf(absf(u) - 1.0, 0.0) * signf(u) * v * 8.0)
		_bol(m, Vector3.ONE * lerpf(4.0, 1.5, v), SNEEUW, "staart%d" % (i % 2), 0.4)
	_T = t

## Vleugels die veel te klein zijn.
func _vleugels(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var h: float = s["vl"]
	for kant: float in [-1.0, 1.0]:
		var voet := Vector3(-2.4, 14.4, kant * 5.2)
		if s.has("voor") and kant > 0.0 and not achter:                                                     # hij houdt hem voor zijn gezicht
			for i in 3:
				var v := Vector3(1.0, 0.95 - i * 0.40, -0.06).normalized()
				_blad(Vector3(4.6, 13.4, 9.0) + v * (5.0 - i * 0.4), v, Vector3(-0.3, 1, 0), Vector3(5.0 - i * 0.6, 1.8, 0.6), IJS if i % 2 == 0 else IJS_L, "vleugel1", 0.3)
			continue
		for i in 3:
			var a := 1.02 + h * 0.50 + i * -0.42
			var w := Vector3(-0.55 - i * 0.12, sin(a), cos(a) * kant * 0.95).normalized()
			_blad(voet + w * (2.9 - i * 0.35), w, Vector3(1, 0.3, 0), Vector3(3.3 - i * 0.45, 1.5, 0.6), IJS if i % 2 == 0 else IJS_L, "vleugel%d" % kant, 0.3)
		_staf(voet, voet + Vector3(-0.6, sin(1.02 + h * 0.5), cos(1.02 + h * 0.5) * kant).normalized() * 5.6, 0.7, 0.4, IJS_D, "vleugel%d" % kant, 0.2)

func _hals(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var a := t * Vector3(4.0, 12.4, 0)
	var b := kop + Vector3(-1.4, -1.0, 0)
	var v1 := a + Vector3(3.6, 2.6, 0)
	var v2 := b + Vector3(-3.2, -4.6, 0)
	if b.y < a.y: v2 = b + Vector3(-5.0, 3.0, 0)
	var was := a
	for i in 8:
		var u := (i + 1) / 8.0
		var nu := a.bezier_interpolate(v1, v2, b, u)
		_staf(was, nu, lerpf(4.2, 2.7, u - 0.125), lerpf(4.2, 2.7, u), SNEEUW, "lijf", 1.0)
		if i in [1, 3, 5]:                                                                                  # ijspegels op zijn nek
			var w := (nu - was).normalized()
			var op := Vector3(-w.y, w.x, 0).normalized()
			_staf(nu + op * 2.4, nu + op * 5.2 + Vector3(-0.5, 0, 0), 1.05, 0.20, IJS, "pegel%d" % i)
		was = nu
	for i in 2: _staf(t * Vector3(-1.0 - i * 4.0, 16.0 - i * 1.4, 0), t * Vector3(-2.2 - i * 4.6, 19.4 - i * 1.8, 0), 1.2, 0.22, IJS, "rugpegel%d" % i)

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var o: float = s["bek"]
	_bol(Vector3(0, 0.6, 0), Vector3(4.9, 4.5, 4.9), SNEEUW, "kop")
	_staf(Vector3(2.4, -0.6, 0), Vector3(7.2, -1.5, 0), 3.2, 2.35, SNEEUW, "kop", 1.4)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(8.0, -0.2, kant * 1.2), Vector3(1.0, 0.9, 0.95), SNEEUW, "kop", 0.5)      # twee bultjes voor zijn neusgaten
	_kleur(Vector3(7.0, 0.9, 0), Vector3(1.9, 0.9, 1.5), ROOD, "kop")                                       # een beetje verkouden
	if o > 0.2:
		_bol(Vector3(5.2, -3.1 - o * 0.35, 0), Vector3(2.9, 0.5 + o * 0.55, 2.2), KEEL, "keel")
		_bol(Vector3(4.6, -3.7 - o * 0.95, 0), Vector3(3.4, 1.1, 2.3), SNEEUW, "kaak", 0.4)
		if o > 1.0: _bol(Vector3(6.2, -3.3 - o * 0.55, 0), Vector3(1.5, 0.5, 1.3), TONG, "tong")
	for kant: float in [-1.0, 1.0]:                                                                         # hoorns van ijs, naar achteren gebogen, en een waaiertje als oor
		_staf(Vector3(-1.2, 4.0, kant * 2.2), Vector3(-3.4, 6.8, kant * 2.9), 1.25, 0.85, IJS, "hoorn%d" % kant, 0.3)
		_staf(Vector3(-3.4, 6.8, kant * 2.9), Vector3(-6.6, 7.9, kant * 3.3), 0.85, 0.28, IJS_D, "hoorn%d" % kant, 0.3)
		for i in 3: _blad(Vector3(-1.8, 1.2, kant * 4.6) + Vector3(-0.9, 0.55 - i * 0.55, kant * 0.9) * 1.5, Vector3(-0.9, 0.55 - i * 0.55, kant * 0.9), Vector3(0.3, 1, 0), Vector3(2.0, 0.85, 0.5), IJS_L if i == 1 else IJS, "oor%d" % kant, 0.3)
	_wijs("kop", Vector3(0, 1.0, 0))
	_wijs("oog", Vector3(3.6, 1.9, 3.3))
	_wijs("oog_ver", Vector3(4.6, 1.9, -2.5))
	_wijs("bek", Vector3(7.0, -2.9, 0.6))
	_wijs("neus", Vector3(7.4, 1.6, 0))
	_wijs("gat1", Vector3(8.8, -0.1, 1.3))
	_wijs("gat2", Vector3(8.8, -0.1, -1.3))
	_wijs("blos", Vector3(2.6, -1.0, 4.5))
	_wijs("blos_ver", Vector3(4.6, -0.7, -3.6))
	_T = Transform3D.IDENTITY

## Opgerold: een grote sneeuwbal, met twee takjes en het puntje van zijn staart eruit.
func _bal() -> void:
	_T = Transform3D.IDENTITY
	_bol(Vector3(0, 9.6, 0), Vector3(10.0, 9.8, 10.0), SNEEUW, "kop")
	for q: Array in [[-4.0, 15.6, 5.0, 2.4], [5.4, 13.4, 5.6, 2.0], [3.0, 5.4, 8.6, 2.6], [7.8, 8.0, 2.0, 1.8], [-6.0, 6.0, 6.6, 2.0], [0.0, 18.0, -3.0, 2.4]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * float(q[3]), SNEEUW_D, "kop")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(0.0, 18.4, kant * 2.4), Vector3(-2.6, 22.0, kant * 3.2), 1.15, 0.30, IJS, "hoorn%d" % kant)
	_bol(Vector3(6.2, 2.0, 7.0), Vector3(2.0, 1.8, 2.0), SNEEUW, "punt")
	_wijs("kop", Vector3(0, 10, 0))
	_wijs("bek", Vector3(7.0, 8.0, 6.0))
	_wijs("neus", Vector3(0, 19.0, 0))
	_wijs("oog", Vector3(6.4, 11.4, 5.4))
	_wijs("oog_ver", Vector3(8.4, 11.4, -0.4))
	_wijs("rug", Vector3(0, 19.0, 0))
	_ruim.append(Vector3(0, 26.0, 0))

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]: hij kijkt een beetje weg
	0: [[".XXX.", "XXXXX", "XXXoo", "XXXoo", "XoXXX", ".XXX."], [".XX.", "XXXX", "XXoo", "XXoo", "XXXX", ".XX."]],
	-1: [[".....", ".ddd.", "XXXXX", "XXXXX", "XXXoo", ".XXX."], ["....", ".dd.", "XXXX", "XXXX", "XXoo", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", ".....", "....."], ["....", ".XX.", "XXXX", "X..X", "....", "...."]],
	2: [["...dd", ".ddX.", "XXXXX", "XXXoo", "XoXXX", ".XXX."], ["dd..", ".Xdd", "XXXX", "XXoo", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX.", "....."], ["....", "....", "X..X", "XXXX", ".XX.", "...."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": INKT, "o": Color.WHITE, "w": Color("#FDFEFF"), "d": Color("#9FB3CB"), "p": Color("#F6B7B2"), "m": Color("#7F8CA6"), "n": Color("#8496B2"), "s": Color.WHITE, "S": IJS}
	if doet["vorm"] == "bal": return
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".ppp", "pppp"], K, o, spiegel)
	var oog := int(p["oog"]) if OGEN.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	for naam: String in ["gat1", "gat2"]: _rij(img, z, naam, ["n"], K, o, spiegel)
	var mo := int(p["mond"])
	if float(doet["bek"]) <= 0.2: _rij(img, z, "bek", {2: [".mmm.", "m...m"], 1: ["m...m", ".mmm."]}.get(mo, ["m....", ".mmmm"]), K, o, spiegel)
	var n: int = doet.get("vlok", 0)
	if n > 0:                                                                                               # vlokken: kleine sterretjes, steeds verder weg
		var vl: Array = {1: [[7, 1, 1], [11, -2, 0], [14, 3, 1], [17, -1, 0]], 2: [[9, 2, 0], [13, -3, 1], [17, 1, 1], [20, 5, 0], [19, -5, 0]], 3: [[6, 4, 1], [10, 8, 1], [13, 3, 0], [15, 10, 1], [18, 6, 0], [9, 12, 0]]}[n]
		for q: Array in vl:
			var ster: Array = [".S.", "SsS", ".S."] if int(q[2]) == 1 else ["S"]
			_erop(img, z, "bek", ster, K, o, spiegel, Vector2i(int(q[0]) if not spiegel else -int(q[0]), int(q[1])), true)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "neus": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt.get(k, _punt["rug"]), 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
