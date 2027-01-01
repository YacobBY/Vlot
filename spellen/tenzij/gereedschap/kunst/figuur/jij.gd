# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## De speler van Tenzij: een wasbeer van een jaar of elf, met een masker van zichzelf en een trui met een grote zak. Hij is gemaakt om dingen mee te doen: op twee benen, op een been, plat, en bij
## elke stand met lege handen, met iets in zijn hand (_h), met iets boven zijn hoofd (_b), of allebei (_bh). Waar die dingen horen staat in `anker`: boven, hand, kop.
## Maten: x naar voren, y omhoog, z opzij (+ = de kant die je ziet), vanaf het voetpunt. Naar het voorbeeld van wezel.gd.
const TRUI := Color("#E9735B")
const TRUI_D := Color("#BF4F41")
const TRUI_L := Color("#F6A488")
const MASKER := Color("#4B4459")
const WIT := Color("#FBF6EC")

## [elleboog, hand] vanaf de schouder, voor de arm aan jouw kant; aan de andere kant gespiegeld.
const ARM := {
	"slap": [Vector3(0.0, -4.6, 1.5), Vector3(1.4, -8.8, 1.2)],
	"voor": [Vector3(2.6, -2.6, 3.0), Vector3(7.4, -1.4, 6.4)],
	"boven": [Vector3(-0.2, 6.2, 3.2), Vector3(1.0, 14.8, 2.2)],
	"juich": [Vector3(0.0, 5.6, 3.4), Vector3(0.4, 12.0, 6.0)],
	"schrik": [Vector3(2.4, 1.0, 3.0), Vector3(4.0, 5.6, 3.0)],
	"balans": [Vector3(0.0, -0.6, 4.6), Vector3(0.8, 0.8, 9.0)],
	"praat": [Vector3(2.0, -3.0, 2.6), Vector3(6.0, -0.4, 3.6)],
	"schoot": [Vector3(1.6, -4.0, 1.4), Vector3(4.6, -6.6, 0.4)],
}
## stand: staan been plat zit loopA loopM loopB;  kijkt (de ogen): 0 recht, 1 omhoog, 2 naar zijn hand, 3 dicht, 4 schrik, 5 blij;  mond: 0 recht, 1 lacht, 2 sip, 3 open, 4 tong
const STIL := {"stand": "staan", "h": 0, "b": 0, "kijkt": 0, "mond": 0, "op": 0.0, "scheef": 0.0, "knik": 0.0, "zij": 0.0, "arm": "slap"}

var s := {}

func _init() -> void: groot = 0.98

func gegevens() -> Dictionary:
	return {"kleuren": {"b": Color("#A7A2B4"), "d": Color("#7B758C"), "e": Color("#EBA7A4"), "l": Color("#FBF6EC"), "t": Color("#5A5369")}, "loop": [1.9, 0.34, 2.0], "staat": "twee"}

## rust been plat loopA loopM loopB, met _h _b _bh; _k erachter is met zijn ogen dicht. En los: juichA juichB schrikA schrikB praatA praatB sip zit.
static func alle() -> Array:
	var uit: Array = []
	for st: String in ["rust", "been", "plat"]: for a: String in ["", "_h", "_b", "_bh"]: for k: String in ["", "_k"]: uit.append(st + a + k)
	for st: String in ["loopA", "loopM", "loopB"]: for a: String in ["", "_h", "_b", "_bh"]: uit.append(st + a)
	return uit + ["juichA", "juichB", "schrikA", "schrikB", "praatA", "praatB", "sip", "zit", "zit_k"]

func houding(naam: String) -> Dictionary:
	var uit := super("rust").merged(STIL)
	var d := naam.split("_")
	uit["stand"] = d[0] if d[0] != "rust" else "staan"
	for q in d.slice(1):
		if "h" in q: uit["h"] = 1
		if "b" in q: uit["b"] = 1
		if "k" in q: uit["kijkt"] = 3
	if int(uit["kijkt"]) != 3: uit["kijkt"] = 1 if uit["b"] else 2 if uit["h"] else 0
	match d[0]:
		"been": uit.merge({"mond": 4, "zij": -0.10, "scheef": 0.16, "arm": "balans", "op": 2.6}, true)
		"juichA": uit.merge({"stand": "staan", "op": 4.2, "kijkt": 5, "mond": 3, "arm": "juich", "knik": -0.14}, true)
		"juichB": uit.merge({"stand": "staan", "op": 0.6, "kijkt": 5, "mond": 1, "arm": "juich", "scheef": 0.1}, true)
		"schrikA": uit.merge({"stand": "staan", "op": 2.6, "kijkt": 4, "mond": 3, "arm": "schrik", "knik": -0.1}, true)
		"schrikB": uit.merge({"stand": "staan", "op": 0.2, "kijkt": 4, "mond": 3, "arm": "schrik"}, true)
		"praatA": uit.merge({"stand": "staan", "mond": 3, "arm": "praat"}, true)
		"praatB": uit.merge({"stand": "staan", "mond": 1, "arm": "slap"}, true)
		"sip": uit.merge({"stand": "staan", "mond": 2, "knik": 0.22}, true)
	uit["naam"] = naam
	return uit

# ------------------------------------------------------------------------------ het lijf

func model() -> void:
	s = p
	match s["stand"]:
		"plat": _plat()
		_: _staat()
	for r: Vector3 in [Vector3(8, 40, -8), Vector3(-8, 40, 8), Vector3(10, 0, 10)]: _ruim.append(r)

func _staat() -> void:
	var op: float = s["op"]
	var stand: String = s["stand"]
	var zit := stand == "zit"
	var hup: float = {"loopM": 0.9}.get(stand, 0.0)
	var heup := Vector3(-0.4, (8.0 if not zit else 3.4) + op + hup, 0)
	_benen(heup, stand, op)
	_staart(heup)
	var L := _stelsel(heup, 0.05 if stand.begins_with("loop") else 0.0, 0.0, s["zij"])
	_T = L
	# de trui: een ronde zak met een boord, en een grote zak voor zijn buik
	_bol(Vector3(0, 0.6, 0), Vector3(4.6, 3.6, 4.9), TRUI, "trui")
	_staf(Vector3(0, 1.4, 0), Vector3(0.1, 8.4, 0), 4.9, 3.9, TRUI, "trui", 1.6)
	_kleur(Vector3(0, -2.0, 0), Vector3(9, 1.0, 9), TRUI_D, "trui")
	_kleur(Vector3(4.6, 2.2, 0.4), Vector3(2.6, 2.3, 3.3), TRUI_L, "trui")
	_staf(Vector3(-1.6, 9.0, -2.6), Vector3(-1.6, 9.0, 2.6), 1.9, 1.9, TRUI_D, "kap", 0.6)
	_wijs("rug", Vector3(-4.0, 5.0, 0))
	_wijs("koord", Vector3(3.9, 7.0, 0.3))
	var sch := Vector3(0.1, 7.6, 3.5)
	for i in 2: _arm(L, sch, _arm_van(i), 1.0 if i == 0 else -1.0)
	_kop(_stelsel(L * Vector3(0.7, 10.2, 0), s["knik"], 0.46, float(s["scheef"])))
	_T = Transform3D.IDENTITY
	_wijs("boven", L * Vector3(1.0, 24.0, 0))
	_wijs("hand", L * ((sch + (ARM["voor"][1] as Vector3) + Vector3(1.2, 1.0, 1.2)) * Vector3(1, 1, -1)))

## De arm die naar rechts wijst (1) houdt iets vast; dan blijft die aan jouw kant (0) alleen over voor boven zijn hoofd.
func _arm_van(i: int) -> String:
	if i == 1 and s["h"]: return "voor"
	if s["b"]: return "boven"
	if s["h"] and s["stand"] != "been": return "slap"
	var a: String = s["arm"]
	if a == "praat" and i == 1: return "slap"
	return a if s["stand"] != "zit" else "schoot"

func _arm(t: Transform3D, sch: Vector3, soort: String, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var a: Array = ARM[soort]
	var z := sch * sp
	var e := z + (a[0] as Vector3) * sp
	var h := z + (a[1] as Vector3) * sp
	var r := (h - e).normalized()
	var g := "arm%d" % kant
	if str(s["stand"]).begins_with("loop") and soort == "slap":
		var zw: float = {"loopA": 3.2, "loopB": -3.2}.get(s["stand"], 0.0) * kant
		e.x += zw * 0.5
		h.x += zw
	_staf(z, e, 1.75, 1.7, TRUI, g)
	_staf(e, h, 1.7, 1.9, TRUI, g, 0.8)
	_kleur(h + r * 1.2, Vector3.ONE * 1.7, TRUI_D, g)
	_bol(h + r * 1.9, Vector3.ONE * 1.75, C["t"], "hand%d" % kant)

func _benen(heup: Vector3, stand: String, op: float) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		var h := heup + Vector3(0.2, -1.6, kant * 2.4)
		var voet := Vector3(0.4, 1.0 + op * (0.75 if stand != "been" else 0.0), kant * 2.9)
		var knie := h.lerp(voet, 0.5) + Vector3(0.5, 0, 0)
		match stand:
			"been":
				if kant > 0.0:                                                     # dit been is opgetrokken, als bij een boom: knie opzij, voet tegen zijn andere knie
					knie = Vector3(1.6, 7.4, 9.6)
					voet = Vector3(1.6, 5.0, 2.6)
				else: voet = Vector3(0.8, 1.0, -1.2)
			"zit":
				knie = heup + Vector3(4.0, 0.6, kant * 3.4)
				voet = Vector3(8.0, 1.4, kant * 3.6)
			"loopA", "loopB":
				var v := kant * (1.0 if stand == "loopA" else -1.0)
				voet = Vector3(0.4 + v * 4.4, 1.0 + (1.4 if v < 0.0 else 0.0), kant * 2.5)
				knie = h.lerp(voet, 0.5) + Vector3(0.9, 0.5, 0)
			"loopM": if kant > 0.0:
				voet = Vector3(-0.6, 3.0, kant * 2.5)
				knie = h.lerp(voet, 0.5) + Vector3(2.0, 0.6, 0)
		_staf(h, knie, 2.3, 1.9, C["b"], g)
		_staf(knie, voet, 1.9, 1.7, C["b"], g, 0.6)
		var punt := Vector3(1.3, 0.0, 0.0) if not (stand == "been" and kant > 0.0) else Vector3(0.9, -1.0, 0.4)
		_bol(voet + punt, Vector3(2.7, 1.3, 1.9) if stand != "zit" else Vector3(1.4, 2.5, 1.9), C["t"], "voet%d" % kant, 0.4)

## Een dikke staart met ringen, schuin omhoog achter hem.
func _staart(heup: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var op: float = float(s["op"]) * 0.5 + (2.6 if s["stand"] == "been" else 0.0)
	var l: Array = [heup + Vector3(-2.6, -0.8, 0.4), Vector3(-7.0, heup.y - 1.8 + op * 0.4, 2.4), Vector3(-10.0, heup.y + 1.8 + op, 5.0), Vector3(-11.0, heup.y + 6.6 + op, 7.2)]
	_slang(l)

func _slang(l: Array) -> void:
	var n := l.size() - 1
	var vorig: Vector3 = l[0]
	const N := 15
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], u - a)
		var dik := func(t: float) -> float: return lerpf(1.7, 3.0, minf(t / 0.55, 1.0)) if t < 0.8 else lerpf(3.0, 1.7, (t - 0.8) / 0.2)
		_staf(vorig, w, dik.call(float(i) / N), dik.call((i + 1.0) / N), C["b"] if i < 5 or i in [7, 8, 11, 12] else MASKER, "staart", 0.0)
		vorig = w

## Plat als een plank, op zijn buik, dwars in beeld; en hij kijkt je gewoon aan.
func _plat() -> void:
	var D := Transform3D(Basis(Vector3.UP, PI / 4.0), Vector3(-1.0, 0, 1.0))
	_T = D
	for kant: float in [-1.0, 1.0]:
		var g := "been%d" % kant
		_staf(Vector3(-6.0, 2.6, kant * 2.3), Vector3(-15.0, 1.9, kant * 2.7), 2.2, 1.7, C["b"], g)
		_bol(Vector3(-16.6, 2.0, kant * 2.8), Vector3(1.5, 2.1, 1.8), C["t"], "voet%d" % kant, 0.4)
	_slang([Vector3(-6.0, 4.0, 0.2), Vector3(-9.0, 7.0, 0.6), Vector3(-9.6, 11.6, 1.0), Vector3(-7.4, 15.6, 1.2)])
	_staf(Vector3(-5.0, 3.4, 0), Vector3(4.6, 3.6, 0), 4.1, 3.9, TRUI, "trui", 1.0)
	_bol(Vector3(-4.6, 3.2, 0), Vector3(3.8, 3.2, 4.6), TRUI, "trui", 1.0)
	_kleur(Vector3(-7.9, 3.4, 0), Vector3(1.0, 9, 9), TRUI_D, "trui")
	_staf(Vector3(6.2, 5.4, -2.4), Vector3(6.2, 5.4, 2.4), 1.7, 1.7, TRUI_D, "kap", 0.6)
	_wijs("rug", Vector3(-3, 8.0, 0))
	_wijs("koord", Vector3(0, -40, 0))
	for kant: float in [1.0, -1.0]:
		var voor: bool = s["h"] and kant > 0.0
		var ver: bool = s["b"] and not voor
		var z := Vector3(4.2, 2.8, kant * 3.6)
		var e := Vector3(0.0, 2.0, kant * 5.4)
		var h := Vector3(-5.0, 1.9, kant * 5.6)
		if voor:
			e = Vector3(4.6, 2.0, 8.0)
			h = Vector3(3.6, 2.0, 12.6)
		elif ver:
			e = Vector3(10.0, 2.6, kant * 7.4)
			h = Vector3(19.0, 2.4, kant * 5.0)
		var r := (h - e).normalized()
		var g := "arm%d" % kant
		_staf(z, e, 1.75, 1.7, TRUI, g)
		_staf(e, h, 1.7, 1.9, TRUI, g, 0.8)
		_kleur(h + r * 1.2, Vector3.ONE * 1.7, TRUI_D, g)
		_bol(h + r * 1.9, Vector3.ONE * 1.75, C["t"], "hand%d" % kant)
	_wijs("boven", Vector3(26.0, 0.6, 1.0))
	_wijs("hand", Vector3(3.4, 0.6, 17.0))
	_kop(_stelsel(D * Vector3(11.0, 0.9, 0.0), 0.0, 0.60, 0.10))

# ------------------------------------------------------------------------------ de kop

## Breed, met een puntig snuitje, een donker masker over zijn ogen, witte wenkbrauwen en ronde oren met een wit randje.
func _kop(t: Transform3D) -> void:
	_T = t
	_bol(Vector3(0.0, 5.6, 0), Vector3(5.9, 5.3, 6.5), C["b"], "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.2, 3.6, kant * 4.0), Vector3(3.6, 3.0, 3.2), C["b"], "kop", 1.2)
	_staf(Vector3(3.6, 3.4, 0), Vector3(8.2, 2.7, 0), 3.0, 1.6, WIT, "kop", 1.4)
	_kleur(Vector3(4.6, 1.4, 0), Vector3(5.0, 2.4, 5.4), WIT, "kop")
	_kleur(Vector3(4.2, 8.3, 0), Vector3(4.6, 1.5, 6.6), WIT, "kop")                                         # de wenkbrauwen
	_kleur(Vector3(5.4, 9.4, 0), Vector3(3.4, 3.2, 0.95), C["d"], "kop")                                     # de streep over zijn neus
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(4.2, 5.3, kant * 4.0), Vector3(4.4, 2.35, 3.6), MASKER, "kop", Vector3(kant * 0.28, 0, 0))
	_kleur(Vector3(8.0, 3.2, 0), Vector3(3.0, 1.9, 2.2), WIT, "kop")
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(-0.8, 10.6, kant * 4.9)
		var g := "oor%d" % kant
		_bol(m, Vector3(1.3, 2.5, 2.3), C["d"], g)
		_kleur(m + Vector3(1.3, -0.3, 0), Vector3(1.5, 1.7, 1.5), WIT, g)
	_wijs("kop", Vector3(0.0, 11.4, 0))
	_wijs("neus", Vector3(9.6, 3.7, 0))
	_wijs("bek", Vector3(8.0, 1.1, 0.2))
	_wijs("oog_ver", Vector3(5.0, 5.5, -3.3))
	_wijs("oog", Vector3(5.0, 5.5, 3.3))

const OOG := {                       ## [dichtbij, ver]: wit met een zwarte pupil, anders zie je ze niet op het masker
	0: [[".wwww.", "wwwwww", "wwXXow", "wwXXXw", "wwXXXw", ".wwww."], [".www.", "wwwww", "wXXow", "wXXXw", "wXXXw", ".www."]],
	1: [[".wwXo.", "wwXXXw", "wwXXXw", "wwwwww", "wwwwww", ".wwww."], [".wXo.", "wXXXw", "wXXXw", "wwwww", "wwwww", ".www."]],
	2: [[".wwww.", "wwwwww", "wwwwww", "wwwXXo", "wwwXXX", ".wwXX."], [".www.", "wwwww", "wwwww", "wwXXo", "wwXXX", ".wXX."]],
	3: [["......", "......", "gggggg", "wwwwww", ".gggg.", "......"], [".....", ".....", "ggggg", "wwwww", ".ggg.", "....."]],
	4: [[".wwwww.", "wwwwwww", "wwwwwww", "wwwXXww", "wwwXXww", "wwwwwww", ".wwwww."], [".wwww.", "wwwwww", "wwwwww", "wwXXww", "wwXXww", "wwwwww", ".wwww."]],
	5: [["......", ".wwww.", "ww..ww", "w....w", "......", "......"], [".....", ".www.", "ww.ww", "w...w", ".....", "....."]],
}
const BEK := {0: [".....", "mmmmm"], 1: ["m....m", ".mmmm."], 2: [".mmmm.", "m....m"], 3: [".mmmm.", "mMMMMm", "mMTTMm", ".mmmm."], 4: ["mmmmm.", "..mTTm", "...TT."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#1E1926"), "o": Color.WHITE, "w": WIT, "g": Color("#6C6480"), "N": Color("#2E2836"), "n": Color("#8C86A0"), "m": Color("#6A4650"), "M": MOND, "T": TONG, "k": WIT, "K": Color("#D9CDBE")}
	var oog := int(s["kijkt"])
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OOG[oog][q[1]], K, o, spiegel)
	_rij(img, z, "bek", BEK[int(s["mond"])], K, o, spiegel, Vector2i(0, 1))
	_rij(img, z, "neus", [".nN.", "NNNN", ".NN."], K, o, spiegel)
	_rij(img, z, "koord", ["k...k", "k...k", "K...k", "....K"], K, o, spiegel)

func punten() -> Dictionary:
	var uit := {}
	for k: String in ["boven", "hand", "kop", "bek"]:
		var q := _naar(_punt[k], 0)
		uit[k] = [roundi(q.x), roundi(q.y)]
	return uit
