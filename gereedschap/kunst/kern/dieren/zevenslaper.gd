# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## ZEVENSLAPER (Klopt, het latere verhaal *De getuige slaapt tot april*): een relmuis, grijs en rond, met donkere kringen om zijn ogen en een pluimstaart die hij om zich heen vouwt. Hij slaapt van oktober tot april onder een eikenblad,
## in het bakje van de telefooncel, en praat in zijn slaap. Zijn ogen zijn hier altijd dicht, ook als hij praat, wijst of schrikt.
##   zucht (A en B)     hij wordt eerst een stuk dikker, en dan een stuk platter
##   eikel              hij houdt een eikel vast, in zijn slaap; het midden staat bij `anker` als `hand`. Ook eikel_praatA en eikel_praatB
## Staand en lopend, in zijn eigen herfst of in april, is hij `zevenslaper@op`. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const GRIJS := Color("#A9A7B3")
const GRIJS_D := Color("#85828F")
const GRIJS_L := Color("#E9E5E6")
const KRING := Color("#827E8D")
const PLUIM := Color("#96939F")
const PLUIM_L := Color("#C4C1CA")
const ROZE := Color("#EBA9A4")
const ROZE_D := Color("#CF8484")
const EIK := Color("#C28140")
const EIK_D := Color("#94602F")
const EIK_L := Color("#E8BE7C")
const INKT := Color("#2F2B36")

## dik: hoe vol hij is (1 = gewoon); kop: [naar voren, omhoog, opzij]; knik; draai; scheef; oren: 1 = omhoog; punt: het puntje van zijn staart omhoog; poot: waar hij heen wijst; rol: hij rolt opzij; op: van de grond.
const STIL := {"dik": 1.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "oren": 0.0, "punt": 0.0, "poot": [], "rol": 0.0, "op": 0.0, "bek": 0.0}
const DOE := {
	"kijk": {"kop": [-0.3, 1.4, -0.8], "draai": -0.45, "oren": 0.6},
	"praatA": {"kop": [-0.2, 2.2, 0.0], "knik": -0.16, "bek": 1.8, "oren": 0.3}, "praatB": {"kop": [-0.1, 1.7, 0.0], "knik": -0.06, "bek": 0.5},
	"blijA": {"kop": [0.0, 0.9, 0.0], "punt": 1.6, "scheef": 0.08}, "blijB": {"kop": [0.0, 1.1, 0.0], "punt": -0.3, "scheef": -0.04, "dik": 1.03},
	"juichA": {"op": 2.4, "rol": 0.14, "kop": [-0.2, 2.0, 0.0], "punt": 2.6, "poot": [0.0, 1.0, 0.7], "bek": 1.2, "oren": 0.8}, "juichB": {"rol": -0.10, "kop": [-0.2, 1.7, 0.0], "punt": 1.0, "poot": [0.4, 0.8, 1.0], "bek": 0.5},
	"schrikA": {"op": 1.8, "dik": 1.06, "kop": [-0.8, 2.4, 0.0], "knik": -0.14, "oren": 1.3, "punt": 3.2, "bek": 1.2}, "schrikB": {"dik": 1.02, "kop": [-0.6, 1.8, 0.0], "oren": 1.0, "punt": 2.0, "bek": 0.8},
	"sip": {"kop": [0.2, -0.3, 0.0], "knik": 0.14, "oren": -0.8, "dik": 0.97},
	"wijs": {"kop": [-0.2, 1.2, 0.0], "poot": [0.9, 0.34, 1.0], "oren": 0.3},
	"wuifA": {"kop": [-0.2, 1.2, 0.0], "poot": [0.1, 1.0, 0.8]}, "wuifB": {"kop": [-0.2, 1.0, 0.0], "poot": [0.6, 0.7, 1.0]},
	"loopA": {"rol": 0.16, "kop": [0.1, 0.2, 0.0]}, "loopM": {"op": 1.0}, "loopB": {"rol": -0.16, "kop": [0.1, 0.2, 0.0]},
	"hap1": {"kop": [0.1, 1.2, 0.0], "knik": 0.06, "bek": 0.9}, "hap2": {"kop": [0.1, 0.9, 0.0], "knik": 0.12, "bek": 0.2},
	"slaaptA": {"dik": 1.0}, "slaaptB": {"dik": 1.06, "kop": [0.0, 0.4, 0.0], "punt": 0.5},
	"zuchtA": {"dik": 1.20, "kop": [0.3, 1.9, 0.0], "knik": -0.16, "oren": 0.4, "punt": 1.0}, "zuchtB": {"dik": 0.88, "kop": [0.1, 0.5, 0.0], "knik": 0.02, "bek": 0.8, "oren": -0.5, "punt": -0.3, "puf": 1},
	"eikel": {"kop": [-0.3, 1.9, 0.0], "houdt": 1}, "eikel_praatA": {"kop": [-0.3, 2.7, 0.0], "houdt": 1, "knik": -0.16, "bek": 1.8}, "eikel_praatB": {"kop": [-0.3, 2.2, 0.0], "houdt": 1, "bek": 0.5},
}

func _init(_pak := "") -> void:
	groot = 1.0
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": GRIJS, "d": GRIJS_D, "e": ROZE, "l": GRIJS_L},
		"loop": [0.5, 0.20, 2.0], "staat": "twee", "plek": "telefooncel",
		"alleen_voor": ["eikel", "eikel_praatA", "eikel_praatB"],
		"eigen": {"zuchtA": {}, "zuchtB": {"mond": 4}, "eikel": {}, "eikel_praatA": {"mond": 3}, "eikel_praatB": {}},
		"ook": {"zucht": "zuchtA"},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var d_: float = s["dik"]
	var t := Transform3D(Basis(Vector3.RIGHT, float(s["rol"])), Vector3(0, float(s["op"]), 0))
	_T = t
	_bol(Vector3(-1.6, 4.3 * d_, 0), Vector3(6.0 * d_, 4.4 * d_, 5.6 * d_), GRIJS, "lijf")
	_staart(t, s)
	_het_blad(t, d_)
	var k: Array = s["kop"]
	var kop := t * Vector3(4.4 + float(k[0]) + (d_ - 1.0) * 4.0, 4.0 + float(k[1]), 0.4 + float(k[2]))
	_kop(_stelsel(kop, s["knik"], (0.10 if not achter else -0.20) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	_pootje(t, s)
	_T = t
	_wijs("rug", Vector3(-2.0, 8.0 * d_, 0))
	_T = Transform3D.IDENTITY
	_ruim.append(Vector3(0, 15.0, 0))

## Zijn pluimstaart: van achteren langs de kant die je ziet, tot onder zijn kin.
func _staart(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var z := 1.0 if not achter else -1.0
	var d_: float = s["dik"]
	var l: Array = [Vector3(-6.2 * d_, 3.0, -1.0 * z), Vector3(-5.4 * d_, 2.7, 5.2 * z * d_), Vector3(0.2, 2.6, 7.6 * z * d_), Vector3(5.8, 2.5, 6.0 * z), Vector3(9.4, 2.4 + float(s["punt"]), 2.0 * z)]
	var was: Vector3 = l[0]
	for i in 20:
		var v := (i + 1.0) / 20.0 * 4.0
		var n := mini(int(v), 3)
		var w := (l[n] as Vector3).cubic_interpolate(l[n + 1], l[maxi(n - 1, 0)], l[mini(n + 2, 4)], v - n)
		var u := (i + 1) / 20.0
		var dik := lerpf(1.5, 2.9, smoothstep(0.0, 0.35, u)) * (1.0 - 0.52 * smoothstep(0.72, 1.0, u))
		_staf(was, w, dik, dik, PLUIM, "staart", 0.5)
		if i % 2 == 0 and i > 2:                                                                            # plukjes langs de buitenkant
			var uit := Vector3(w.x + 1.0, 0, w.z).normalized()
			_bol(w + uit * dik * 0.70 + Vector3(0, 0.5 if i % 4 else -0.6, 0), Vector3.ONE * dik * 0.58, PLUIM_L, "staart", 0.3)
		was = w

## Een eikenblad als deken: een droog, stijf blad met lobben, een nerf en een steeltje. Het ligt op zijn rug, steekt er aan alle kanten over uit, en gaat mee omhoog als hij ademt.
func _het_blad(t: Transform3D, d_: float) -> void:
	_T = t * Transform3D(Basis(Vector3.BACK, -0.06) * Basis(Vector3.RIGHT, 0.26 if not achter else -0.26), Vector3(-1.8, 8.9 * d_ + 0.1, 0.4 if not achter else -0.4))
	_blad_los()
	_T = Transform3D.IDENTITY

## Het blad zelf, plat in _T: de punt naar +x, het steeltje naar -x. Alleen de middennerf: meer wordt op deze maat een wafel.
func _blad_los() -> void:
	var op := func(u: float, v: float) -> Vector3: return Vector3(u, 0.5 - v * v * 0.020 - u * u * 0.012, v)
	_blad(Vector3(-0.4, 0.4, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(5.8, 2.3, 0.5), EIK, "eikenblad", 0.2)
	_blad(Vector3(5.2, 0.2, 0), Vector3(1, -0.1, 0), Vector3(0, 0, 1), Vector3(1.9, 1.5, 0.5), EIK, "eikenblad", 0.2)
	for q: Array in [[3.0, 2.9, 2.0], [-0.9, 3.5, 2.5], [-4.6, 2.5, 1.7]]:                                       # [waar langs de nerf, hoe ver opzij, hoe lang]: drie lobben aan elke kant
		for k: float in [-1.0, 1.0]:
			var van: Vector3 = op.call(float(q[0]) - 0.7, 0.0)
			var naar: Vector3 = op.call(float(q[0]) + 0.7, k * (float(q[1]) + 1.0))
			_blad(van.lerp(naar, 0.56), naar - van, Vector3(1, 0, 0), Vector3(q[2], 1.62, 0.5), EIK, "eikenblad", 0.1)
	_staf(Vector3(6.0, 0.55, 0), Vector3(-6.0, 0.60, 0), 0.34, 0.42, EIK_L, "nerf")
	_staf(Vector3(-6.0, 0.60, 0), Vector3(-8.4, 1.6, 0.2), 0.48, 0.42, EIK_D, "steel")

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var o: float = s["bek"]
	_bol(Vector3(0, 0, 0), Vector3(3.9, 3.5, 3.9), GRIJS, "kop")
	_bol(Vector3(2.9, -1.0, 0), Vector3(2.1, 1.7, 2.2), GRIJS_L, "kop", 1.2)
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(1.5, -1.3, kant * 1.9), Vector3(2.1, 1.7, 1.9), GRIJS_L, "kop", 1.0)
		_kleur(Vector3(2.5, 0.9, kant * 2.3), Vector3(2.1, 1.5, 1.7), KRING, "kop")                          # de donkere kringen om zijn ogen
		var h: float = s["oren"]
		var m := Vector3(-1.2, 3.1 + h * 0.5, kant * (3.2 - h * 0.1))
		_bol(m, Vector3(0.9, 1.9 + maxf(h, 0.0) * 0.3, 1.8), GRIJS, "oor%d" % kant)
		_kleur(m + Vector3(0.8, 0, 0), Vector3(1.1, 1.3, 1.2), ROZE, "oor%d" % kant)
	_bol(Vector3(4.9, -0.5, 0), Vector3(0.80, 0.75, 0.95), ROZE_D, "neus")
	if o > 0.3:
		_bol(Vector3(3.5, -2.3 - o * 0.3, 0), Vector3(1.4, 0.5 + o * 0.42, 1.2), MOND, "keel")
		_bol(Vector3(2.8, -2.8 - o * 0.8, 0), Vector3(1.7, 0.8, 1.5), GRIJS_L, "kaak", 0.3)
		if o > 1.0: _bol(Vector3(4.1, -2.4 - o * 0.5, 0), Vector3(0.9, 0.45, 0.9), TONG, "tong")
	_wijs("kop", Vector3(0, 0, 0))
	_wijs("oog", Vector3(3.0, 0.9, 2.5))
	_wijs("oog_ver", Vector3(3.7, 0.9, -2.0))
	_wijs("bek", Vector3(4.1, -2.0, 0.3))
	_wijs("snor", Vector3(3.3, -1.1, 2.0))
	_wijs("blos", Vector3(1.9, -0.9, 3.5))
	_T = Transform3D.IDENTITY

## Een pootje dat onder het blad uitkomt.
func _pootje(t: Transform3D, s: Dictionary) -> void:
	_T = t
	if s.has("houdt"):
		for kant: float in [-1.0, 1.0]:
			_staf(Vector3(3.6, 3.4, kant * 3.2), Vector3(8.0, 4.3, kant * 1.9), 1.15, 0.95, GRIJS, "arm%d" % kant)
			_bol(Vector3(8.5, 4.5, kant * 1.5), Vector3.ONE * 1.05, ROZE, "hand%d" % kant)
		_bol(Vector3(9.5, 5.3, 0), Vector3(1.55, 2.0, 1.55), Color("#C99A5A"), "eikel")
		_bol(Vector3(9.5, 6.9, 0), Vector3(1.85, 1.05, 1.85), Color("#7F5C40"), "dop")
		_staf(Vector3(9.5, 7.6, 0), Vector3(9.2, 8.8, 0), 0.38, 0.34, Color("#7F5C40"), "steeltje")
		_wijs("hand", Vector3(9.5, 5.6, 0))
	var q: Array = s["poot"]
	if q.is_empty(): return
	var ver := -1.0 if not achter else 1.0                                                                  # aan de andere kant van zijn kop, anders zit het voor zijn gezicht
	var w := Vector3(q[0], q[1], float(q[2]) * ver).normalized()
	var a := Vector3(3.0, 5.0, 3.4 * ver)
	_staf(a, a + w * 4.6, 1.30, 1.00, GRIJS, "arm")
	_bol(a + w * 5.2, Vector3.ONE * 1.15, ROZE, "hand")
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ in pixels

const OGEN := {                       ## [dichtbij, ver]: altijd dicht, met wimpers
	0: [["X...X", ".XXX."], ["X..X", ".XX."]], 1: [[".XXX.", "X...X"], [".XX.", "X..X"]], 2: [["...XX", "XXX.."], ["XX..", "..XX"]], 4: [["X...X", ".X.X.", "..X.."], ["X..X", ".XX."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": INKT, "p": Color("#E7A3A0"), "m": Color("#6B5A62"), "s": Color("#73707D"), "w": Color("#F4F4F2"), "W": Color("#D9DCE2")}
	_rij(img, z, "blos", [".pp", "ppp"], K, o, spiegel)
	var oog := {1: 1, 2: 2, 4: 4}.get(int(p["oog"]), 0) as int
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN[oog][q[1]], K, o, spiegel)
	if float(doet["bek"]) <= 0.3: _rij(img, z, "bek", {2: [".mm.", "m..m"], 1: ["m..m", ".mm."]}.get(int(p["mond"]), ["m...", ".mmm"]), K, o, spiegel)
	_erop(img, z, "snor", ["..s", "ss.", "..s", "ss."] if not spiegel else ["s..", ".ss", "s..", ".ss"], K, o, spiegel, Vector2i(-4 if not spiegel else 4, 1), true)
	if doet.has("puf"):                                                                                     # een wolkje adem
		var wolk := [".ww..", "wwwW.", "wwwWW", ".WWW."]
		_erop(img, z, "bek", wolk if not spiegel else wolk.map(func(r: String) -> String: return r.reverse()), K, o, spiegel, Vector2i(7 if not spiegel else -7, -1), true)

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not _punt.has(naam): return
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": []}
	if naam.begins_with("eikel"): uit["hand"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt.get(k, _punt["rug"]), 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
