# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## ZEEPAARD, weggelopen van een draaimolen. Lichtblauw met een roomwitte buik in ringen, roze vinnen en een roze kroontje, en een rood zadel. Zijn gouden stang heeft hij nog: zijn staart zit eromheen, en lopen is springen op die stang.
## Stil zijn kan hij niet: hij gaat altijd een beetje op en neer (`hoog`).
##   tolt (A en B)     zijn grapje: hij draait een rondje om zijn stang
##   zweeft (A en B)   op en neer, zoals in de draaimolen: voor als er muziek is
## Alles wat een houding anders maakt staat in DOE. Maten: vanaf de stang, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const GOUD := Color("#F2C653")
const GOUD_D := Color("#CF9440")
const WIT := Color("#FFF8E6")
const ROOD := Color("#DB6259")
const ROOD_D := Color("#B2474B")
const SCHIJF := Color("#7FC4AE")
const SCHIJF_D := Color("#5B9C8C")

## til: de stang is van de vloer; helt: voorover; rol: opzij; tol: gedraaid om de stang; hoog: hoe hoog hij aan zijn stang zit; kop: [vooruit, omhoog] vanaf rust; knik (voorover), draai (erbij, naar de kijker) en scheef van de kop;
## ver en dicht: waar zijn vinnen heen wijzen [vooruit, omhoog, opzij]; bek: hoe ver zijn mondje open is; pluim: hoe ver zijn kroontje naar achteren hangt.
const STIL := {"til": 0.0, "helt": 0.0, "rol": 0.0, "tol": 0.0, "hoog": 0.0, "kop": [0.0, 0.0], "knik": 0.0, "draai": 0.0, "scheef": 0.0, "ver": [-0.35, -0.20, 1.0], "dicht": [-0.45, -0.25, 1.0], "bek": 0.0, "pluim": 0.0}
const DOE := {
	"kijk": {"hoog": 0.8, "draai": -0.30, "scheef": -0.14, "kop": [0.0, 0.4], "pluim": -0.1},
	"praatA": {"hoog": 0.8, "knik": -0.10, "bek": 1.0, "dicht": [-0.9, 0.55, 0.8]}, "praatB": {"hoog": -0.2, "knik": 0.04, "bek": 0.2, "dicht": [-0.7, 0.05, 1.0]},
	"blijA": {"hoog": 1.8, "rol": 0.06, "scheef": 0.10, "bek": 0.6, "ver": [-0.1, 0.45, 1.0], "dicht": [-0.9, 0.5, 0.8]}, "blijB": {"hoog": -1.0, "rol": -0.06, "scheef": -0.10, "bek": 0.6, "ver": [-0.1, 0.05, 1.0], "dicht": [-0.2, -0.05, 1.0], "pluim": -0.25},
	"juichA": {"til": 4.2, "hoog": 1.6, "knik": -0.16, "bek": 1.3, "ver": [0.1, 1.2, 0.8], "dicht": [-0.9, 1.1, 0.6], "pluim": 0.3}, "juichB": {"hoog": 0.4, "knik": -0.08, "bek": 0.8, "ver": [-0.1, 0.5, 1.0], "dicht": [-1.0, 0.4, 0.8], "pluim": -0.3},
	"schrikA": {"til": 3.2, "hoog": 1.8, "helt": -0.10, "kop": [0.2, 0.2], "bek": 0.9, "ver": [0.1, 0.8, 1.0], "dicht": [-0.9, 0.8, 0.8], "pluim": -0.5}, "schrikB": {"hoog": 1.2, "helt": -0.07, "kop": [0.0, 0.2], "bek": 0.6, "ver": [0.3, 0.1, 1.0], "dicht": [-0.8, 0.2, 1.0], "pluim": -0.3},
	"sip": {"hoog": -4.6, "knik": 0.34, "kop": [0.5, -1.0], "ver": [-0.2, -0.9, 0.7], "dicht": [-0.3, -0.9, 0.7], "pluim": 0.7},
	"wijs": {"hoog": 0.8, "dicht": [1.0, -0.20, -0.25], "helt": 0.12, "knik": -0.16}, "wuifA": {"hoog": 0.8, "dicht": [-0.9, 1.1, 0.6], "scheef": 0.08, "bek": 0.5}, "wuifB": {"hoog": 0.2, "dicht": [-1.0, 0.25, 0.9], "scheef": 0.03, "bek": 0.5},
	"zit": {"hoog": -5.0, "ver": [-0.3, -0.5, 0.9], "dicht": [-0.4, -0.5, 0.9]},
	"loopA": {"helt": 0.16, "hoog": -2.2, "knik": -0.08, "pluim": 0.2}, "loopM": {"til": 3.6, "hoog": 1.8, "helt": 0.05, "ver": [-0.3, 0.5, 1.0], "dicht": [-0.4, 0.5, 1.0], "pluim": 0.4}, "loopB": {"helt": -0.10, "hoog": 0.4, "knik": 0.06, "pluim": -0.2},
	"hap1": {"hoog": -2.4, "knik": 0.30, "bek": 1.0, "kop": [0.6, -0.4]}, "hap2": {"hoog": -1.6, "knik": 0.10, "bek": 0.0},
	"slaaptA": {"hoog": -5.4, "knik": 0.26, "scheef": 0.24, "kop": [-0.4, -1.4], "ver": [-0.2, -0.9, 0.6], "dicht": [-0.3, -0.9, 0.6], "pluim": 0.6}, "slaaptB": {"hoog": -4.9, "knik": 0.22, "scheef": 0.24, "kop": [-0.4, -1.2], "ver": [-0.2, -0.8, 0.7], "dicht": [-0.3, -0.8, 0.7], "pluim": 0.5},
	"toltA": {"tol": 2.1, "rol": 0.08, "hoog": 1.0, "bek": 0.9, "ver": [-0.5, 0.35, 1.0], "dicht": [-0.5, 0.35, 1.0], "pluim": 0.5}, "toltB": {"tol": -1.5, "rol": -0.08, "hoog": 2.0, "bek": 0.9, "ver": [-0.5, 0.35, 1.0], "dicht": [-0.5, 0.35, 1.0], "pluim": 0.5},
	"zweeftA": {"hoog": 2.4, "knik": -0.10, "ver": [-0.3, 0.3, 1.0], "dicht": [-0.4, 0.3, 1.0], "pluim": 0.2}, "zweeftB": {"hoog": -3.6, "knik": 0.06, "ver": [-0.3, -0.5, 1.0], "dicht": [-0.4, -0.5, 1.0], "pluim": -0.3},
}

func _init(_pak := "") -> void:
	groot = 0.94
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#9CCBEA"), "d": Color("#6E9FC9"), "e": Color("#F6B0BE"), "l": Color("#FFF4DC"), "t": Color("#DB849C")},
		"loop": [1.2, 0.24, 4.2],                    # hij springt op zijn stang
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"toltA": {"oog": 1, "mond": 1}, "toltB": {"oog": 1, "mond": 1}, "zweeftA": {"oog": 1}, "zweeftB": {"oog": 0}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var staat := _stelsel(Vector3(-2.4, s["til"], 0), s["helt"], 0.0, float(s["rol"]) * (1.0 if not achter else -1.0))
	_stang(staat)
	var t := staat * Transform3D(Basis(Vector3.UP, -float(s["tol"]) + (0.44 if not achter else 0.30)), Vector3(0, s["hoog"], 0))
	_lijf(t)
	_zadel(t)
	for kant: float in [-1.0, 1.0]: _vin(t, s["ver"] if kant < 0.0 else s["dicht"], kant)
	var kop := Vector3(3.4 + s["kop"][0], 31.0 + s["kop"][1], 0)
	_kop(t * _stelsel(kop, s["knik"], (0.48 if not achter else -0.10) + float(s["draai"]) * (1.0 if not achter else -1.0), s["scheef"]), s)
	_T = t
	_wijs("rug", Vector3(-1.0, 24.0, 0))
	_wijs("zadel", Vector3(0.4, 22.0, 4.6))
	_ruim.assign([Vector3(0, 46, 0), Vector3(12, 0, -4), Vector3(-10, 0, 8)])

## Een gouden stang met een wit lint eromheen gedraaid, een knop, en onderaan de houten schijf waar hij uit de draaimolen brak.
func _stang(t: Transform3D) -> void:
	_T = t
	_bus(Vector3(0, 0.9, 0), 0.8, 4.3, 4.0, SCHIJF, "schijf", 0.4)
	_kleur(Vector3(0, 0.7, 0), Vector3(20, 0.34, 20), SCHIJF_D, "schijf")
	_staf(Vector3(0, 1.4, 0), Vector3(0, 42.4, 0), 1.05, 1.05, GOUD, "stang")
	for i in 13: _kleur(Vector3(0, 3.4 + i * 3.1, 0), Vector3(2.4, 0.50, 2.4), WIT, "stang", Vector3(0.62, 0, 0.40))
	_bol(Vector3(0, 43.8, 0), Vector3.ONE * 2.1, ROOD, "knop")
	_bus(Vector3(0, 41.6, 0), 0.5, 1.7, 1.7, GOUD_D, "kraag", 0.3)

## Zijn lijf: een staart die om de stang krult, een ronde buik, en een hals. Lichte ringen op zijn buik.
func _lijf(t: Transform3D) -> void:
	_T = t
	var l: Array = []
	var dik: Array = []
	const KRUL := 14
	var onder := maxf(4.0, 2.4 - float(doet["hoog"]))                                        # zit hij laag, dan veert zijn staart in: hij zakt niet door de schijf
	for k in KRUL + 1:                                                                       # de staart: anderhalve slag om de stang, van onder naar boven
		var a := (float(k) / KRUL - 1.0) * TAU * 1.6
		l.append(Vector3(cos(a) * 2.5, lerpf(onder, 12.4, float(k) / KRUL), sin(a) * 2.5))
		dik.append(lerpf(0.65, 1.7, float(k) / KRUL))
	for q: Array in [[4.2, 14.6, 2.7], [5.4, 18.2, 3.9], [5.4, 22.0, 4.3], [4.2, 25.6, 3.5], [3.0, 28.6, 2.8]]:
		l.append(Vector3(q[0], q[1], 0))
		dik.append(q[2])
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	const N := 44
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		var r0 := lerpf(dik[mini(int(float(i) / N * n), n - 1)], dik[mini(int(float(i) / N * n) + 1, n)], fposmod(float(i) / N * n, 1.0))
		var r1 := lerpf(dik[a], dik[a + 1], u - a)
		_staf(vorig, w, r0, r1, C["b"], "staart" if u < KRUL - 1.5 else "lijf", 0.6)
		vorig = w
	# zijn buik, met ringen
	_kleur(Vector3(8.6, 20.0, 0), Vector3(3.6, 8.6, 2.9), C["l"], "lijf")
	for y: float in [14.8, 17.4, 20.0, 22.6, 25.0]: _kleur(Vector3(8.4, y, 0), Vector3(4.2, 0.36, 2.7), (C["l"] as Color).darkened(0.16), "lijf")
	for y: float in [16.0, 18.8, 21.6, 24.4]: _kleur(Vector3(5.0, y, 4.0), Vector3(1.0, 0.7, 1.4), C["d"], "lijf")
	# een rugvin die wappert
	for i in 4: _blad(Vector3(0.6 - absf(i - 1.5) * 0.3, 17.2 - i * 1.9, 0), Vector3(-1, 0.35 - i * 0.12, 0), Vector3(0, 1, 0), Vector3(2.7, 1.3, 0.55), C["e"], "rugvin", 0.5)

## Een rood zadel met een gouden rand, en een riem om zijn buik.
func _zadel(t: Transform3D) -> void:
	_T = t
	_kleur(Vector3(5.0, 20.2, 0), Vector3(20, 0.72, 20), ROOD_D, "lijf", Vector3(0, 0, -0.20))
	_bol(Vector3(2.0, 21.4, 0), Vector3(2.5, 3.5, 4.9), ROOD, "zadel")
	_kleur(Vector3(2.0, 18.6, 0), Vector3(9, 0.62, 9), GOUD, "zadel")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(3.0, 17.4, kant * 4.6), Vector3(0.9, 1.2, 0.8), GOUD, "kwast%d" % int(kant))

## Een gele vin als een waaiertje: `w_` = waar hij heen wijst.
func _vin(t: Transform3D, w_: Array, kant: float) -> void:
	_T = t
	var w := Vector3(w_[0], w_[1], float(w_[2]) * kant).normalized()
	var g := "vin%d" % int(kant)
	var kijker := t.basis.inverse() * (Vector3(1, 1, 1) if not achter else Vector3(-1, 1, 1)).normalized()
	var dw := kijker.cross(w).normalized() if kijker.cross(w).length() > 0.25 else Vector3(1, 0, 0)                  # altijd met zijn platte kant naar ons toe
	var m := Vector3(3.6, 25.4, kant * 2.6) if w.x < 0.7 else Vector3(7.4, 24.6, kant * 3.4)        # wijst hij, dan steekt zijn vin voorbij zijn snuit
	var lang := 4.4 if w.x > 0.7 else (3.0 if w.y < 0.1 else (5.2 if w.y > 0.65 else 3.9))                                                    # steekt hij hem op, dan is hij groter
	_blad(m + w * lang * 0.95, w, dw, Vector3(lang, lang * (0.78 if w.x < 0.7 else 0.48), 0.7), C["e"], g, 0.5)
	for i: int in [-1, 0, 1]:                                                                # een geschulpte rand, en drie stralen: anders lijkt het een oor
		var v := (w + dw * i * 0.42).normalized()
		if w.x < 0.7: _bol(m + v * lang * 1.72, Vector3.ONE * lang * 0.27, C["e"], g, 0.4)
		for k in 5: _kleur(m + v * lang * (0.80 + k * 0.24), Vector3.ONE * 0.84, C["t"], g)

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: Color = C["b"]
	var open_: float = s["bek"]
	_bol(Vector3(0, 0.3, 0), Vector3(4.3, 4.2, 4.3), b, "kop")
	_bol(Vector3(1.4, -1.3, 0), Vector3(3.5, 2.8, 3.8), b, "kop", 1.5)
	_staf(Vector3(2.4, -1.2, 0), Vector3(8.8, -2.3, 0), 1.95, 1.3, b, "kop", 1.4)                  # zijn lange snuit
	_bol(Vector3(9.3, -2.4, 0), Vector3(1.0, 1.65 + open_ * 0.4, 1.65 + open_ * 0.2), C["l"], "kop", 0.8)
	if open_ > 0.3: _kleur(Vector3(10.3, -2.5, 0), Vector3(1.0, 0.5 + open_ * 0.7, 0.9), MOND, "kop")
	_kleur(Vector3(5.4, -1.8, 0), Vector3(0.62, 9, 9), ROOD, "kop", Vector3(0, 0, -0.16))                                # het toom
	# zijn manen, en zijn kroontje van vijf punten, dat meedoet met hoe hij zich voelt
	for q: Array in [[-3.4, 2.4, -0.7, 2.8], [-4.2, 0.2, -1.2, 2.6], [-4.0, -2.2, -1.5, 2.3]]:
		var w := Vector3(float(q[2]), 0.8, 0).normalized()
		_staf(Vector3(q[0], q[1], 0) - w * 0.6, Vector3(q[0], q[1], 0) + w * (float(q[3]) - 0.8), 1.15, 0.5, C["e"], "maan", 0.3)
	_T = t * _stelsel(Vector3(-0.4, 4.0, 0), -0.12 - float(s["pluim"]))
	for i: int in [-2, -1, 0, 1, 2]:
		var w := Vector3(sin(i * 0.40), cos(i * 0.40), 0)
		var lang: float = [3.4, 4.6, 5.2, 4.6, 3.4][i + 2]
		_staf(Vector3(i * 0.55, -0.4, 0), Vector3(i * 0.55, -0.4, 0) + w * lang, 1.25, 0.30, C["e"], "kroon", 0.7)
		_kleur(Vector3(i * 0.55, -0.4, 0) + w * lang * 0.62, Vector3(0.34, 1.5, 2.0), C["t"], "kroon", Vector3(0, 0, -i * 0.40))
	_T = t
	_wijs("oog", Vector3(2.5, 1.0, 3.3))
	_wijs("oog_ver", Vector3(3.3, 1.0, -2.8))
	_wijs("bek", Vector3(10.2, -2.5, 0))
	_wijs("wang", Vector3(1.8, -1.6, 4.0))
	_wijs("neus", Vector3(8.8, -1.0, 0.8))
	_wijs("ring", Vector3(5.4, -1.9, 1.8))

# ------------------------------------------------------------------------------ zijn gezicht, in pixels

const OOG := {                                 ## [dichtbij, ver]
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XXXX", ".XX."]],
	-1: [["hhhhh", ".XXX.", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["hhhh", ".XX.", "XXoX", "XXXX", "XXXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	2: [["ddddd", "ddddd", "XXooX", "XXXXX", "XXXXX", ".XXX."], ["dddd", "dddd", "XXoX", "XXXX", "XXXX", ".XX."]],
	3: [[".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "X..X", "XXXX", ".XX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var huid: Color = C["b"]
	var K := {"X": Color("#2F3550"), "o": Color.WHITE, "w": Color.WHITE, "h": huid, "d": huid.darkened(0.14), "r": Color("#F3A3A6"), "n": huid.darkened(0.42), "b": huid.darkened(0.45), "y": GOUD, "Y": GOUD_D}
	if absf(float(doet["tol"])) > 1.2 and float(doet["tol"]) > 0.0: return                 # met zijn rug naar ons toe
	if oog != 4: _erop(img, z, "wang", ["rrr", "rrr"], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)
	if oog == 2:                                  # sip: wenkbrauwen die naar buiten afhangen
		_erop(img, z, "oog", ["...bb", ".bb..", "b...."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..b."], K, o, spiegel, Vector2i(0, -5))
	_erop(img, z, "neus", ["n"], K, o, spiegel)
	_rij(img, z, "ring", ["yy", "Yy"], K, o, spiegel)

## {bek, rug, zadel}: zadel = waar iemand kan zitten. Per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "zadel": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
