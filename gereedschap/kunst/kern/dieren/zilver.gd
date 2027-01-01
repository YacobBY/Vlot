# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## MENEER ZILVER (Leesspel, het latere verhaal *Dit dal is te koop*): een naaktslak, zilvergrijs, met een bolhoed, een strik en een koffer die groter is dan hijzelf. Die draagt hij op zijn rug, op de plek waar een ander zijn huis heeft. Hij leest alles, met een oog per woord.
##   leest              zijn twee ogen kunnen elk een andere kant op. In deze houding zijn ze wit: het spel zet er zelf twee pupillen in, op `anker` `oog1` (dichtbij) en `oog2` (ver)
##   groet (A en B)     hij licht zijn hoed op, met een oogsteel
##   krimp              hij kruipt onder zijn hoed, want het is hem te droog en te licht; ook krimp_knipper
## Zonder koffer is hij `zilver@kaal`, en aan het eind, met het dak op zijn rug, `zilver@dak`. De koffer los (dicht, en open vol knopen) is `zilver@koffer`. Waar het handvat van de koffer zit staat bij `anker` als `handvat`: daar hoort een rode k.
## Hij lijkt met opzet niet op Krul: geen huis, geen ronde vormen, en altijd netjes. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const ZILVER := Color("#B4BDCB")
const ZILVER_D := Color("#8792A6")
const ZILVER_L := Color("#E2E9F0")
const HOED := Color("#4A4050")
const HOED_L := Color("#6B5E72")
const LINT := Color("#9C4A55")
const STRIK := Color("#3F8089")
const LEER := Color("#B5764A")
const LEER_D := Color("#86502F")
const LEER_L := Color("#D29A66")
const KOPER := Color("#F0C660")
const ROODK := Color("#D9534B")
const INKT := Color("#2E2A38")
const KEEL := Color("#9C4A58")
const DAKR := Color("#C9654C")
const DAKR_D := Color("#A04A3B")

## rek: hoe lang hij zich maakt; kop: [naar voren, omhoog, opzij]; oog1 en oog2: waar zijn oogstelen heen gaan (dichtbij en ver), en hoe lang; kijk1, kijk2: waar de pupil zit [x, y] in pixels; hoed: [omhoog, scheef, naar voren].
const STIL := {"rek": 0.0, "bult": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "oog1": [0.10, 1.0, 0.34, 6.4], "oog2": [0.14, 1.0, 0.34, 6.4], "kijk1": [1, 0], "kijk2": [1, 0], "hoed": [0.0, 0.0, 0.0], "bek": 0.0, "wit": 0}
const DOE := {
	"kijk": {"draai": -0.30, "oog1": [-0.50, 0.9, 0.6, 6.4], "oog2": [0.75, 0.8, 0.5, 6.8], "kijk1": [-1, 0], "kijk2": [1, 0]},
	"praatA": {"kop": [0.1, 0.4, 0.0], "bek": 1.4, "knik": -0.06, "kijk1": [0, 0], "kijk2": [1, 0]}, "praatB": {"bek": 0.4},
	"blijA": {"oog1": [0.0, 1.0, 0.20, 7.6], "oog2": [0.0, 1.0, 0.20, 7.0], "scheef": 0.08, "hoed": [0.3, 0.10, 0.0]}, "blijB": {"oog1": [0.1, 1.0, 0.44, 7.0], "oog2": [0.1, 1.0, 0.44, 7.8], "scheef": -0.06, "kop": [0.0, 0.6, 0.0], "hoed": [0.5, -0.08, 0.0]},
	"juichA": {"kop": [-0.6, 3.4, 0.0], "oog1": [-0.10, 1.0, 0.50, 8.4], "oog2": [0.10, 1.0, 0.50, 8.4], "bek": 1.2, "hoed": [3.0, 0.20, -0.4]}, "juichB": {"kop": [-0.2, 1.4, 0.0], "oog1": [0.0, 1.0, 0.40, 7.4], "oog2": [0.1, 1.0, 0.40, 7.4], "bek": 0.6, "hoed": [0.8, -0.10, 0.0]},
	"schrikA": {"kop": [-2.0, -1.6, 0.0], "oog1": [0.1, 1.0, 0.6, 3.6], "oog2": [0.1, 1.0, 0.6, 3.6], "bek": 0.9, "hoed": [2.2, 0.30, 0.0], "kijk1": [0, 0], "kijk2": [0, 0]}, "schrikB": {"kop": [-1.6, -1.0, 0.0], "oog1": [0.1, 1.0, 0.6, 4.4], "oog2": [0.1, 1.0, 0.6, 4.4], "bek": 0.6, "hoed": [0.2, 0.16, 0.0], "kijk1": [0, 0], "kijk2": [0, 0]},
	"sip": {"kop": [0.8, -3.0, 0.0], "knik": 0.18, "oog1": [0.75, 0.40, 0.75, 5.0], "oog2": [0.85, 0.35, 0.60, 5.0], "kijk1": [1, 1], "kijk2": [1, 1]},
	"wijs": {"oog1": [0.0, 1.0, 0.30, 6.4], "oog2": [1.0, 0.16, 0.80, 9.0], "kijk1": [1, 0], "kijk2": [2, 0]}, "wuifA": {"oog2": [0.30, 1.0, 1.10, 8.0], "scheef": 0.05}, "wuifB": {"oog2": [0.0, 1.0, -0.10, 7.6], "scheef": -0.03},
	"zit": {"rek": -0.16, "kop": [-0.8, -0.8, 0.0]},
	"loopA": {"rek": 0.16, "kop": [0.8, -0.5, 0.0], "streep": 1}, "loopM": {"rek": -0.14, "bult": 1.0, "kop": [0.0, 0.2, 0.0], "streep": 1}, "loopB": {"rek": 0.05, "kop": [0.3, 0.0, 0.0], "streep": 1, "scheef": 0.03},
	"hap1": {"kop": [3.0, -8.4, 0.0], "knik": 0.44, "bek": 0.8, "oog1": [0.3, 1.0, 0.5, 5.4], "oog2": [0.3, 1.0, 0.5, 5.4]}, "hap2": {"kop": [3.2, -9.6, 0.0], "knik": 0.54, "bek": 0.2, "oog1": [0.4, 1.0, 0.5, 5.4], "oog2": [0.4, 1.0, 0.5, 5.4]},
	"slaaptA": {"rek": -0.10, "kop": [1.0, -8.2, 1.0], "knik": 0.20, "oog1": [0.6, 0.35, 0.9, 2.8], "oog2": [0.7, 0.35, 0.8, 2.8], "hoed": [-0.6, 0.10, 1.6]}, "slaaptB": {"rek": -0.10, "kop": [1.0, -7.7, 1.0], "knik": 0.16, "oog1": [0.6, 0.35, 0.9, 3.0], "oog2": [0.7, 0.35, 0.8, 3.0], "hoed": [-0.4, 0.06, 1.6]},
	"leest": {"oog1": [0.55, 0.85, 0.55, 7.0], "oog2": [0.55, 0.85, 0.55, 7.0], "wit": 1, "kop": [0.2, -0.3, 0.0]},
	"groetA": {"kop": [0.6, -1.0, 0.0], "knik": 0.16, "oog1": [-0.20, 1.0, 0.10, 6.0], "oog2": [0.2, 1.0, 0.44, 6.2], "hoed": [5.0, 0.34, -1.6]}, "groetB": {"kop": [1.2, -2.4, 0.0], "knik": 0.28, "oog1": [-0.20, 1.0, 0.10, 6.4], "oog2": [0.3, 1.0, 0.44, 5.8], "hoed": [5.8, 0.42, -2.0]},
	"krimp": {"rek": -0.24, "kop": [-2.6, -7.6, 0.0], "oog1": [0.9, 0.16, 0.9, 2.6], "oog2": [1.0, 0.16, 0.8, 2.6], "hoed": [-1.0, 0.0, 1.0]}, "krimp_knipper": {"als": "krimp"},
}

var rug := "koffer"                ## wat hij op zijn rug heeft: "koffer", "dak" of niets ("")
var los := false                   ## de koffer staat los op de grond (zilver@koffer.gd): dan zonder riemen eronder

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": ZILVER, "d": ZILVER_D, "e": ZILVER_L, "l": ZILVER_L},
		"loop": [0.5, 0.10, 0.9], "staat": "twee", "plek": "marktplein",
		"alleen_voor": ["leest", "krimp", "krimp_knipper", "groetA", "groetB"],
		"eigen": {"leest": {}, "groetA": {"oog": 1, "mond": 1}, "groetB": {"oog": 1, "mond": 1}, "krimp": {"oog": -1}, "krimp_knipper": {"oog": 3}},
		"ook": {"groet": "groetA"},
	}

func _begin(naam: String) -> Dictionary:
	var q: Dictionary = DOE.get(naam, {})
	if q.has("als"): q = (DOE[q["als"]] as Dictionary).merged(q, true)
	return STIL.merged(q, true)

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var r: float = 1.0 + float(s["rek"])
	var b: float = s["bult"]
	_T = Transform3D.IDENTITY
	_staf(Vector3(-6.0 * r, 2.4 + b, 0), Vector3(-13.6 * r, 0.9, 0), 2.7, 0.75, ZILVER, "lijf", 0.6)
	_staf(Vector3(-6.0 * r, 2.8 + b, 0), Vector3(3.2 * r, 3.4 + b * 0.6, 0), 2.9, 3.2, ZILVER, "lijf", 0.8)
	_bol(Vector3(-1.0, 1.1, 0), Vector3(9.6 * r, 1.2, 3.9), ZILVER_D, "voet")                                # de zoom van zijn voet
	_kleur(Vector3(-1.0, 1.6, 0), Vector3(12 * r, 0.42, 6), ZILVER_L, "voet")
	for q: Array in [[-8.0, 3.0, 2.2, 1.0], [-3.0, 3.4, 2.8, 1.2], [1.6, 4.4, 2.9, 0.9], [-5.4, 2.0, 2.6, 0.7]]: _kleur(Vector3(float(q[0]) * r, float(q[1]) + b, q[2]), Vector3.ONE * float(q[3]), ZILVER_D, "lijf")
	var k: Array = s["kop"]
	var kop := Vector3(8.2 * r + float(k[0]), 14.4 + float(k[1]), k[2] if not achter else -float(k[2]))
	var a := Vector3(3.0 * r, 4.0 + b * 0.5, 0)
	var was := a
	for i in 7:                                                                                             # zijn hals: rechtop, zoals het hoort
		var u := (i + 1) / 7.0
		var nu := a.bezier_interpolate(a + Vector3(4.6, 1.6, 0), kop + Vector3(-1.4, -5.0, 0), kop + Vector3(-0.3, -0.8, 0), u)
		_staf(was, nu, lerpf(3.3, 2.5, u - 0.14), lerpf(3.3, 2.5, u), ZILVER, "lijf", 0.9)
		if i == 3: _strik(nu, (nu - was).normalized())
		was = nu
	_kop(_stelsel(kop, s["knik"], (0.30 if not achter else -0.20) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = Transform3D(Basis.IDENTITY, Vector3(-4.6 * r, 5.4 + b, 0))
	if rug == "koffer": _koffer(false)
	elif rug == "dak": _dak()
	_T = Transform3D.IDENTITY
	if s.has("streep"):                                                                                     # de streep die hij achterlaat
		_staf(Vector3(-13.0 * r, 0.2, 0), Vector3(-19.0, 0.1, 0.6), 0.9, 0.4, ZILVER_L, "streep")
	_wijs("rug", Vector3(-4.6, 6.0, 0))
	_ruim.append(Vector3(0, 27.0, 0))

func _strik(m: Vector3, langs: Vector3) -> void:
	var v := Vector3(langs.y, -langs.x, 0).normalized()                                                      # naar voren
	for kant: float in [-1.0, 1.0]: _blad(m + v * 2.9 + Vector3(0, 0, kant * 1.5), Vector3(0, 0.15, kant), langs, Vector3(1.7, 1.25, 0.6), STRIK, "strik%d" % kant)
	_bol(m + v * 3.2, Vector3.ONE * 0.80, STRIK.lightened(0.25), "strikknoop")

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var o: float = s["bek"]
	_bol(Vector3(0, 0, 0), Vector3(3.2, 3.0, 3.2), ZILVER, "kop")
	_bol(Vector3(2.0, -1.1, 0), Vector3(2.2, 1.9, 2.6), ZILVER, "kop", 1.0)
	_kleur(Vector3(2.6, -2.0, 0), Vector3(2.6, 1.3, 2.9), ZILVER_L, "kop")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(3.2, -1.2, kant * 1.4), Vector3(5.2, -2.3, kant * 2.2), 0.50, 0.44, ZILVER, "voeler%d" % kant)
	if o > 0.25:
		_bol(Vector3(3.2, -2.5 - o * 0.25, 0), Vector3(1.5, 0.5 + o * 0.45, 1.5), KEEL, "keel")
		_bol(Vector3(2.4, -2.9 - o * 0.75, 0), Vector3(1.8, 0.8, 1.7), ZILVER_L, "kaak", 0.3)
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("bek", Vector3(3.9, -2.0, 0.4))
	_wijs("blos", Vector3(1.9, -0.9, 2.6))
	for i in 2:                                                                                             # zijn ogen, op stelen
		var kant := 1.0 if i == 0 else -1.0
		var w: Array = s["oog1"] if i == 0 else s["oog2"]
		var voet := Vector3(1.2, 2.2, kant * 1.5)
		var v := Vector3(w[0], w[1], float(w[2]) * kant).normalized()
		var tip := voet + v * float(w[3])
		_staf(voet, voet.lerp(tip, 0.5) + Vector3(0.3, 0, 0), 0.95, 0.72, ZILVER, "steel%d" % i, 0.3)
		_staf(voet.lerp(tip, 0.5) + Vector3(0.3, 0, 0), tip, 0.72, 0.72, ZILVER, "steel%d" % i, 0.3)
		_bol(tip + v * 0.9, Vector3.ONE * 2.05, Color("#FDFCF6"), "oogbal%d" % i)
		_wijs("oog" if i == 0 else "oog_ver", tip + v * 0.9 + Vector3(1.4, 0.0, 1.0))
		_wijs("oog1" if i == 0 else "oog2", tip + v * 0.9 + Vector3(1.4, 0.0, 1.0))
	var h: Array = s["hoed"]
	_T = t * _stelsel(Vector3(-1.4 + float(h[2]), 2.9 + float(h[0]), 0), -0.14, 0.0, h[1])
	_bus(Vector3(0, 0, 0), 0.36, 3.5, 3.7, HOED, "hoed", 0.3)
	_bol(Vector3(0, 1.4, 0), Vector3(2.55, 2.7, 2.55), HOED, "bol")
	_kleur(Vector3(0, 0.9, 0), Vector3(4, 0.62, 4), LINT, "bol")
	_kleur(Vector3(-0.4, 3.6, 0.9), Vector3(1.3, 0.8, 1.2), HOED_L, "bol")
	_T = Transform3D.IDENTITY

## De koffer: van leer, met riemen, koperen hoeken en twee plakplaatjes. Groter dan hijzelf. Vanuit _T: het midden van de onderkant.
func _koffer(open_: bool) -> void:
	_doos(Vector3(0, 6.6, 0), Vector3(6.9, 6.2, 3.3), LEER, "koffer", 0.9)
	_kleur(Vector3(0, 6.6, 0), Vector3(20, 0.34, 20), LEER_D, "koffer")                                     # de naad
	for x: float in [-3.6, 3.6]:
		_kleur(Vector3(x, 6.6, 0), Vector3(0.85, 20, 20), LEER_D, "koffer")
		for kant: float in [-1.0, 1.0]: _bol(Vector3(x, 7.6, kant * 3.4), Vector3(0.75, 0.85, 0.5), KOPER, "gesp")
	for x: float in [-6.6, 6.6]: for y: float in [0.8, 12.4]: for z: float in [-3.0, 3.0]: _bol(Vector3(x, y, z), Vector3.ONE * 1.05, KOPER, "hoek")
	_kleur(Vector3(0.2, 9.6, 3.4), Vector3(1.7, 1.3, 1.2), Color("#7FB0C9"), "koffer")                     # plakplaatjes van onderweg, zonder letters
	_kleur(Vector3(-0.6, 3.4, 3.4), Vector3(1.4, 1.4, 1.2), Color("#E6C873"), "koffer")
	if not open_:
		var was := Vector3(-2.0, 12.8, 0)
		for i in 6:                                                                                         # het handvat: rood
			var a := PI * (i + 1) / 6.0
			var nu := Vector3(-cos(a) * 2.0, 12.8 + sin(a) * 2.4, 0)
			_staf(was, nu, 0.62, 0.62, ROODK, "handvat")
			was = nu
	_wijs("handvat", Vector3(0, 15.0, 0))
	if los: return
	_staf(Vector3(-3.6, 0.4, 3.4), Vector3(-3.6, -3.0, 3.0), 0.5, 0.5, LEER_D, "riem")
	_staf(Vector3(3.6, 0.4, 3.4), Vector3(3.6, -3.0, 3.2), 0.5, 0.5, LEER_D, "riem")

## Het dak van de schuur: rode pannen, een nok en een schoorsteentje. Eindelijk een huis.
func _dak() -> void:
	for i in 7:                                                                                             # rijen pannen, van onderen naar de nok
		var u := i / 6.0
		for kant: float in [-1.0, 1.0]:
			_staf(Vector3(-7.4, 0.8 + u * 8.4, kant * (5.6 - u * 5.2)), Vector3(7.0, 0.8 + u * 8.4, kant * (5.6 - u * 5.2)), 1.15, 1.15, DAKR if i % 2 == 0 else DAKR_D, "dak%d" % kant, 0.2)
	_staf(Vector3(-7.8, 9.8, 0), Vector3(7.4, 9.8, 0), 0.95, 0.95, LEER_L, "nok")
	_doos(Vector3(0, 3.8, 0), Vector3(6.4, 4.2, 2.6), LEER_L, "gevel", 0.3)
	_doos(Vector3(-3.6, 11.0, 0), Vector3(1.2, 2.2, 1.2), DAKR_D, "schoorsteen", 0.3)
	_doos(Vector3(-3.6, 13.2, 0), Vector3(1.6, 0.5, 1.6), ZILVER_L, "schoorsteen2", 0.2)
	_wijs("handvat", Vector3(0, 10.6, 0))

# ------------------------------------------------------------------------------ in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var s := doet
	var K := {"X": INKT, "o": Color.WHITE, "l": ZILVER, "L": ZILVER_D, "p": Color("#E2A9AE"), "m": Color("#6A6F80")}
	var oog := int(p["oog"])
	for i: int in [1, 0]:
		var naam := "oog" if i == 0 else "oog_ver"
		var q: Array = s["kijk1"] if i == 0 else s["kijk2"]
		var w := Vector2i(int(q[0]) if not spiegel else -int(q[0]), int(q[1]))
		if int(s["wit"]) == 1: continue
		match oog:
			1: _rij(img, z, naam, [".XXX.", "X...X"], K, o, spiegel)
			3: _rij(img, z, naam, ["lllll", "lllll", "X...X", ".XXX."], K, o, spiegel, Vector2i(0, -1))
			4: _rij(img, z, naam, ["XX", "XX"], K, o, spiegel)
			_:
				_rij(img, z, naam, [".XX.", "XXoX", "XXXX", ".XX."], K, o, spiegel, w)
				if oog in [-1, 2]: _rij(img, z, naam, ["lllll", "LLLLL"], K, o, spiegel, Vector2i(0, -2))
	_rij(img, z, "blos", [".pp", "ppp"], K, o, spiegel)
	if float(s["bek"]) <= 0.25: _rij(img, z, "bek", {2: [".mm.", "m..m"], 1: ["m...m", ".mmm."]}.get(int(p["mond"]), ["m...", ".mmm"]), K, o, spiegel)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	if rug != "": uit["handvat"] = []
	if naam == "leest": uit.merge({"oog1": [], "oog2": []})
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt.get(k, _punt["rug"]), 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
