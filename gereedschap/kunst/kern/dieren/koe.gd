# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/geit.gd"
## KOE (Hup, Los): groot, rond en gewillig. Roomwit met bruine vlekken, een grote roze neus, lange wimpers, korte horens, een kuif, en een gouden bel aan een rode band. Ze wil graag helpen.
##   kraait (A en B)   ze doet de haan na: kop in de lucht, borst vooruit, staart omhoog, en alles eruit
##   kwispel (A en B)  haar staart slaat heen en weer; dat doet ze ook uit zichzelf
## Het geraamte (plaat, houding, model) is dat van geit.gd. Van haarzelf: _stand() waar alles is, _lijf() _staart() _poot() _kop() _bel() en het gezicht.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).

const BRUIN := Color("#B27A55")
const BRUIN_D := Color("#8C5C43")
const ROZE := Color("#F3B9B2")
const UIER := Color("#F5C3BC")
const GOUD := Color("#F2C04E")
const RIEM := Color("#CF5F55")
const HOEF_K := Color("#74594E")

func _init() -> void: groot = 1.08

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#FBF0E0"), "d": Color("#DCC9B6"), "e": Color("#F0AFA8"), "l": Color("#FFF9EE"), "t": HOEF_K},
		"loop": [0.95, 0.40, 1.4],
		"staat": "twee",
		"plek": "erf",
		"eigen": {"kraaitA": {"mond": 4, "oog": 1, "oor": "hang", "staart": "l"}, "kraaitB": {"mond": 5, "oog": 1, "oor": "hang", "staart": "r"},
			"kwispelA": {"staart": "l"}, "kwispelB": {"staart": "r", "oor": "perk"}},
		"ook": {"kraait": "kraaitA"},
	}

# ------------------------------------------------------------------------------ houdingen

func _stand() -> Dictionary:
	var naam: String = p["naam"]
	var tz: float = {"l": -3.4, "r": 3.4}.get(p["staart"], 0.6)
	var s := {"soort": "vier", "heup": Vector3(-7.6, 14.2, 0), "borst": Vector3(4.2, 14.2, 0), "rh": 6.6, "rb": 6.4, "kop": Vector3(11.4, 23.6, 0), "knik": 0.02, "scheef": 0.0,
		"draai": -0.28 if p["achter"] else 0.46, "poot": {}, "knie": {}, "staart": [Vector3(-3.0, 1.4, tz * 0.5), Vector3(-4.2, -5.6, tz)]}
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var voor := i > 1
		var kant := -1.0 if i % 2 == 0 else 1.0
		var voet := Vector3((5.4 if voor else -8.4) + duw[i] * 2.8, 0.0, kant * 4.3)
		if int(duw[i]) > 0: voet.y = 1.1
		if p.get("zweef", 0) and i in [0, 3]: voet += Vector3(0.6, 1.8, 0)
		s["poot"][i] = voet
	s["kop"] += Vector3(hx * 0.7, hy * 0.6, 0)
	if p.get("zweef", 0): for k: String in ["heup", "borst"]: s[k].y += 0.6
	match naam:
		"kijk": s["scheef"] = 0.13; s["kop"] += Vector3(-0.4, 0.8, 0.5); s["draai"] += 0.10 if not p["achter"] else 0.0
		"blijA": s["scheef"] = 0.10; s["knik"] = -0.08
		"blijB": s["scheef"] = -0.08; s["knik"] = -0.08
		"praatA": s["knik"] = -0.08
		"sip":
			s["kop"] = Vector3(13.0, 18.4, 0)
			s["knik"] = 0.30
			s["staart"] = [Vector3(-2.2, 0.6, 0), Vector3(-2.8, -7.0, 0.4)]
		"hap1", "hap2":
			var t := 0.0 if naam == "hap1" else 1.0
			s["kop"] = Vector3(14.2 + t * 0.4, 10.6 - t * 3.0, 0)
			s["knik"] = 0.34 + t * 0.06
			s["borst"].y -= 0.8 + t * 0.6
		"schrikA", "schrikB":
			var a := naam == "schrikA"
			s["heup"] = Vector3(-7.4, 14.2, 0)
			s["borst"] = Vector3(4.2, 15.4, 0)
			s["kop"] = Vector3(10.0, 25.8 if a else 24.8, 0)
			s["knik"] = -0.16
			s["staart"] = [Vector3(-2.2, 4.6, 0), Vector3(-3.2, 9.4, 0.4)]
			for i in 4: s["poot"][i] = Vector3(8.4 if i > 1 else -10.4, 0.0, (-1.0 if i % 2 == 0 else 1.0) * 5.8)
			if a: _til(s, 3.0)
		"kraaitA", "kraaitB":                      # als een haan: borst vooruit, kop in de nek, staart in de lucht
			var a := naam == "kraaitA"
			s["heup"] = Vector3(-7.2, 13.0, 0)
			s["borst"] = Vector3(4.8, 17.0 if a else 17.4, 0)
			s["rb"] = 7.0
			s["kop"] = Vector3(8.6, 27.6 if a else 28.4, 0)
			s["knik"] = -0.66 if a else -0.76
			s["draai"] = 0.40 if not p["achter"] else -0.28
			s["scheef"] = 0.05 if a else -0.05
			s["staart"] = [Vector3(-3.2, 4.0, tz * 0.3), Vector3(-5.6, 9.6, tz)]
			s["poot"][2] = Vector3(7.8, 1.8 if a else 0.0, -4.3)
			s["poot"][3] = Vector3(7.0, 0.0, 4.3)
	if p["lig"]: _slaap(s)
	elif naam in ["juichA", "juichB"]: _rechtop(s)
	elif p["zit"] or p.get("poot", 0): _zittend(s)
	if p["achter"] and s["soort"] == "vier" and not naam.begins_with("kraait"): s["kop"] += Vector3(-2.0, -0.6, 0)
	return s

func _zittend(s: Dictionary) -> void:
	s["soort"] = "zit"
	s["heup"] = Vector3(-4.8, 7.0, 0)
	s["borst"] = Vector3(0.2, 14.0, 0)
	s["rh"] = 7.4
	s["rb"] = 6.0
	s["kop"] = Vector3(6.4 + hx * 0.5, 23.0 + hy * 0.5, 0)
	s["staart"] = [Vector3(-3.4, -2.4, 3.4), Vector3(-1.6, -3.6, 9.4)]
	s["poot"] = {0: Vector3(3.4, 0, -9.0), 1: Vector3(2.6, 0, 9.8), 2: Vector3(7.0, 0, -2.8), 3: Vector3(7.0, 0, 2.8)}
	match int(p.get("poot", 0)):
		1:
			s["poot"][2] = Vector3(16.6, 16.4, -6.4)
			s["knie"][2] = Vector3(9.4, 12.6, -6.6)
			s["los"] = [2]
		2, 3:
			var een: bool = int(p["poot"]) == 2
			s["knie"][2] = Vector3(6.0, 12.6, -11.0)
			s["poot"][2] = Vector3(7.6, 21.6, -16.6) if een else Vector3(11.6, 18.2, -16.2)
			s["los"] = [2]
			s["kop"] += Vector3(-0.4, 0, 0.8)
			s["scheef"] = 0.08 if een else -0.02

func _rechtop(s: Dictionary) -> void:
	var a: bool = p["naam"] == "juichA"
	s["soort"] = "op"
	s["heup"] = Vector3(-2.0, 10.0, 0)
	s["borst"] = Vector3(0.2, 17.6, 0)
	s["rh"] = 7.0
	s["rb"] = 6.0
	s["kop"] = Vector3(5.2, 26.6, 0)
	s["knik"] = -0.16
	s["staart"] = [Vector3(-3.6, 1.0, 2.4 if a else -1.4), Vector3(-7.0, 4.4, 5.4 if a else -2.6)]
	s["poot"] = {0: Vector3(1.0, 0, -4.4), 1: Vector3(0.4, 0, 4.4), 2: Vector3(9.0, 23.0, -11.4), 3: Vector3(2.6, 22.4, 15.8)}
	s["knie"] = {2: Vector3(6.0, 16.6, -8.8), 3: Vector3(2.6, 16.0, 10.4)}
	s["los"] = [2, 3]
	if a: _til(s, 3.0); s["poot"][0] += Vector3(2.4, 0.4, 0); s["poot"][1] += Vector3(-2.0, -1.0, 0)
	else:
		s["poot"][2] = Vector3(10.6, 19.6, -11.8)
		s["poot"][3] = Vector3(4.4, 18.6, 16.0)

func _slaap(s: Dictionary) -> void:
	var ad := 0.6 if p.get("adem", 0) else 0.0
	s["soort"] = "lig"
	s["heup"] = Vector3(-6.6, 6.0 + ad * 0.4, 0)
	s["borst"] = Vector3(4.0, 5.8 + ad * 0.4, 0)
	s["rh"] = 6.4 + ad
	s["rb"] = 5.6 + ad * 0.6
	s["kop"] = Vector3(12.4, 7.6 + ad * 0.3, 1.0)
	s["knik"] = 0.20
	s["scheef"] = 0.08
	s["staart"] = [Vector3(-2.6, -2.0, 3.6), Vector3(-0.6, -3.4, 9.0)]
	s["poot"] = {0: Vector3(-2.0, 0, -7.0), 1: Vector3(-1.4, 0, 7.4), 2: Vector3(10.0, 0, -6.4), 3: Vector3(11.6, 0, 8.2)}

# ------------------------------------------------------------------------------ het lijf

func _lijf() -> void:
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	var b: Vector3 = S["borst"]
	var soort: String = S["soort"]
	var k: Color = C["b"]
	var langs := (b - h).normalized()
	var op := Vector3(-langs.y, langs.x, 0)
	_staf(h, b, S["rh"], S["rb"], k, "lijf")
	_bol((h + b) * 0.5 - op * 0.5, Vector3(7.6, 7.3, 7.9), k, "lijf", 3.0, Vector3(0, 0, atan2(langs.y, langs.x)))          # haar ronde buik
	var n: Vector3 = (S["kop"] as Vector3) + Vector3(-1.8, -2.2, 0)
	_staf(b + langs * 1.0 + op * 1.0, n, 5.2, 4.2, k, "lijf", 2.4)
	if soort == "zit": for kant: float in [-1.0, 1.0]: _bol(Vector3(-1.0, 5.4, kant * 5.4), Vector3(5.6, 5.2, 3.4), k, "bil%d" % kant if kant > 0.0 else "lijf", 0.6)
	if soort == "lig": for kant: float in [-1.0, 1.0]: _bol(h + Vector3(1.8, -1.4, kant * 4.8), Vector3(5.2, 4.4, 3.2), k, "bil%d" % kant if kant > 0.0 else "lijf", 0.6)
	if soort == "vier":
		var u := h.lerp(b, 0.22) - op * 7.2
		_bol(u, Vector3(3.2, 2.0, 3.4), UIER, "uier")
		for q: Array in [[1.6, 2.0], [-1.4, 2.2], [1.6, -2.0]]: _staf(u + Vector3(q[0], -1.0, q[1]), u + Vector3(q[0], -2.6, q[1]), 0.8, 0.6, UIER, "uier", 0.4)
	_vlekken(h, b, langs, op)
	_bel(b, n)
	_wijs("rug", (h + b) * 0.5 + op * 7.0)

func _vlekken(h: Vector3, b: Vector3, langs: Vector3, op: Vector3) -> void:
	var t := Transform3D(Basis(langs, op, langs.cross(op)), h.lerp(b, 0.5))
	for q: Array in [[-3.4, 4.6, 4.4, 4.6, 3.8, 4.4], [-6.2, 1.6, 6.0, 3.0, 3.0, 3.0], [4.6, 2.6, 6.4, 2.6, 3.0, 3.2], [1.0, 6.6, -3.6, 3.2, 2.8, 3.4], [-9.0, 3.0, -2.6, 3.4, 3.4, 3.4], [0.6, -3.2, 7.4, 2.0, 1.6, 2.4]]:
		_vlek.append([t.translated_local(Vector3(q[0], q[1], q[2])).affine_inverse(), Vector3(q[3], q[4], q[5]), BRUIN, "lijf"])
	if S["soort"] in ["zit", "lig"]: _kleur((Vector3(-1.0, 5.4, 5.4) if S["soort"] == "zit" else h + Vector3(1.8, -1.4, 4.8)) + Vector3(-2.0, 2.2, 1.6), Vector3(3.6, 3.0, 3.0), BRUIN, "bil1")

## Een rode band om haar hals met een gouden bel, die recht naar beneden hangt.
func _bel(b: Vector3, n: Vector3) -> void:
	var nek := (n - b).normalized()
	var m := b.lerp(n, 0.62)
	_vlek.append([Transform3D(_vlak(nek, Vector3(0, 0, 1)), m).affine_inverse(), Vector3(0.95, 9, 9), RIEM, "lijf"])
	if S["soort"] == "lig" or p["achter"]: return
	var voor := Vector3(nek.y, -nek.x, 0)                  # de kant van haar keel
	var q := m + voor * 5.4 + Vector3(0.4, -3.2, 1.4)
	_T = Transform3D(Basis(Vector3.BACK, 0.16 if p["staart"] == "l" else -0.10 if p["staart"] == "r" else 0.0), q)
	_bus(Vector3(0, 0, 0), 1.9, 2.7, 1.5, GOUD, "bel", 0.7)
	_bus(Vector3(0, -1.9, 0), 0.5, 3.1, 2.9, GOUD.darkened(0.10), "bel", 0.4)
	_bol(Vector3(0.4, -2.8, 0.4), Vector3(0.9, 0.9, 0.9), BRUIN_D, "klepel")
	_staf(Vector3(-0.6, 3.4, 0), Vector3(0, 1.8, 0), 0.8, 0.8, RIEM, "lus")
	_T = Transform3D.IDENTITY

## Een lange staart met een kwast.
func _staart() -> void:
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	var l: Array = S["staart"]
	var van := h + (Vector3(-5.8, 3.0, 0) if S["soort"] in ["vier", "op"] else Vector3(-6.0, -1.0, 0))
	var mid: Vector3 = van + l[0]
	var eind: Vector3 = van + l[1]
	mid.y = maxf(mid.y, 1.0)
	eind.y = maxf(eind.y, 1.6)
	_staf(van, mid, 1.3, 1.0, C["b"], "staart")
	_staf(mid, eind, 1.0, 0.9, C["b"], "staart")
	var r := (eind - mid).normalized()
	_staf(eind, eind + r * 1.6, 1.3, 1.8, BRUIN_D, "kwast")
	_staf(eind + r * 1.6, eind + r * 3.8, 1.8, 0.4, BRUIN_D, "kwast", 0.4)

func _poot(i: int) -> void:
	_T = Transform3D.IDENTITY
	var voor := i > 1
	var kant := -1.0 if i % 2 == 0 else 1.0
	var voet: Vector3 = S["poot"][i]
	var soort: String = S["soort"]
	var g := "poot%d" % i
	var k: Color = C["b"]
	var van_: Vector3 = S["borst"] + Vector3(0.6, -2.6, kant * 3.8) if voor else S["heup"] + Vector3(-0.4, -2.6, kant * 4.0)
	if i in S.get("los", []):
		var knie: Vector3 = S["knie"][i]
		var r := (voet - knie).normalized()
		_staf(van_, knie, 2.9, 2.4, k, g)
		_staf(knie, voet, 2.4, 2.1, k, g, 0.4)
		_hoef(voet, r, g)
		return
	if soort == "lig":
		_staf(voet + Vector3(-5.0, 2.4, 0), voet + Vector3(0, 2.0, 0), 2.5, 2.1, k, g)
		_hoef(voet + Vector3(1.4, 1.9, 0), Vector3(1, 0, 0), g)
		return
	if soort == "zit" and not voor:
		_staf(voet + Vector3(-4.6, 2.6, 0), voet + Vector3(0, 2.4, 0), 2.9, 2.3, k, g)
		_hoef(voet + Vector3(1.4, 2.3, 0), Vector3(1, 0.12, 0), g)
		return
	_staf(van_, voet + Vector3(0, 2.6, 0), 3.2, 2.2, k, g)
	if i == 3 or i == 0: _kleur(van_ + Vector3(0.6, -1.4, kant * 1.4), Vector3(2.4, 2.8, 2.4), BRUIN, g)
	_hoef(voet + Vector3(0.2, 1.5, 0), Vector3(0.10, -1, 0), g)

func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	_staf(m - r * 0.9, m + r * 0.5, 2.1, 2.5, HOEF_K, g)
	_bol(m + r * 0.8, Vector3(2.6, 1.1, 2.4) if absf(r.y) > 0.8 else Vector3(1.4, 2.4, 2.3), HOEF_K, g, 0.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var k: Color = C["b"]
	var mond := int(p["mond"])
	var open: float = {1: 0.7, 3: 1.6, 4: 2.8, 5: 3.6}.get(mond, 0.0)
	_bol(Vector3(0.0, 1.2, 0), Vector3(5.2, 5.4, 5.6), k, "kop")
	_bol(Vector3(3.2, -1.0, 0), Vector3(4.4, 4.4, 4.9), k, "kop", 1.8)
	if open > 1.0: _bol(Vector3(5.2, -4.4, 0), Vector3(3.0, 2.0 + open * 0.3, 3.4), MOND, "kop")
	_bol(Vector3(5.4, -4.6 - open, 0), Vector3(3.3, 2.0, 4.0), ROZE, "kop", 0.6 if open < 1.0 else 0.2)          # onderlip
	_bol(Vector3(6.6, -2.6, 0), Vector3(3.5, 3.2, 5.3), ROZE, "kop", 0.8)                                         # de grote neus
	_kleur(Vector3(2.0, 2.6, 4.6), Vector3(4.6, 4.2, 3.4), BRUIN, "kop")                                          # een vlek om haar oog
	# haar kuif
	for q: Array in [[-1.6, 0.0, 1.9], [0.4, -1.8, 1.7], [1.4, 1.5, 1.7]]: _staf(Vector3(-0.8, 6.0, q[1] * 0.6), Vector3(3.2 + q[0] * 0.4, 4.8, q[1]), q[2], 0.8, BRUIN.lightened(0.10), "kuif", 0.8)
	_oren()
	_hoorns()
	_wijs("neus", Vector3(9.9, -1.9, 0))
	_wijs("bek", Vector3(9.3, -4.4 - open * 0.5, 0))
	_wijs("wang", Vector3(5.0, -1.0, 4.9))
	_wijs("wang_ver", Vector3(5.0, -1.0, -4.9))
	_wijs("oog_ver", Vector3(5.2, 2.2, -3.4))
	_wijs("oog", Vector3(5.0, 2.2, 3.7))

func _oren() -> void:
	var w: Array = {"perk": [0.22, 0.10, 5.2], "hang": [-0.55, -0.45, 5.0], "vooruit": [-0.05, 0.40, 5.0]}.get(p["oor"], [-0.30, 0.0, 5.2])      # [omhoog, naar voren, lengte]
	if p["lig"]: w = [-0.10, -0.60, 4.8]
	for kant: float in [-1.0, 1.0]:
		var langs := Vector3(w[1] - 0.12, w[0], kant).normalized()
		var voet := Vector3(-1.4, 2.8, kant * 4.6)
		var g := "oor%d" % kant
		var dwars := langs.cross(_T.basis.inverse() * (Vector3(-1, 1, 1) if p["achter"] else Vector3(1, 1, 1)))
		_blad(voet + langs * w[2] * 0.84, langs, dwars, Vector3(w[2], 2.9, 1.1), BRUIN if kant > 0.0 else C["b"], g)
		if not p["achter"]:
			var b := _vlak(langs, dwars)
			var plat := b.z if (b.z.x + b.z.z) > 0.0 else -b.z
			_vlek.append([(_T * Transform3D(b, voet + langs * w[2] * 0.92 + plat * 1.0)).affine_inverse(), Vector3(w[2] * 0.66, 1.7, 1.6), C["e"], g])

func _hoorns() -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "hoorn%d" % kant
		_staf(Vector3(-1.2, 5.6, kant * 3.4), Vector3(-1.0, 7.4, kant * 5.6), 1.45, 1.15, HOORN.lightened(0.30), g)
		_staf(Vector3(-1.0, 7.4, kant * 5.6), Vector3(-0.6, 10.0, kant * 6.0), 1.15, 0.45, HOORN.lightened(0.30), g, 0.4)
		_kleur(Vector3(-0.6, 10.4, kant * 6.0), Vector3(1.6, 1.6, 1.6), HOORN_D, g)

# ------------------------------------------------------------------------------ gezicht, in pixels

const KOEOGEN := {                       ## [dichtbij, ver]
	0: [[".XXXX.", "XXXXXX", "XXXooX", "XXXooX", "XXXXXX", "XXoXXX", ".XXXX."], [".XXX.", "XXXXX", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	-1: [["dddddd", ".XXXX.", "XXXXXX", "XXXooX", "XXXXXX", "XXoXXX", ".XXXX."], ["ddddd", ".XXX.", "XXXXX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["ddd...", "dddddd", "XXXddd", "XXXooX", "XXXXXX", "XXoXXX", ".XXXX."], ["..ddd", "ddddd", "dddXX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	var mond := int(p["mond"])
	var K := {"X": Ogen.OOG, "o": Color.WHITE, "N": Color("#C9827F"), "m": Color("#B06C6E"), "M": MOND, "t": TONG, "p": Color("#F2A9A4")}
	for naam: String in ["wang_ver", "wang"]: _rij(img, z, naam, [".pp.", "pppp"], K, o, spiegel)
	if oog == 4: _ogen_erop(img, z, o, spiegel)
	else:
		for n in 2:
			var naam: String = ["oog", "oog_ver"][n]
			K["d"] = (BRUIN if n == 0 else C["b"] as Color).darkened(0.12)
			_rij(img, z, naam, KOEOGEN.get(oog, KOEOGEN[0])[n], K, o, spiegel)
	# lange wimpers, aan de buitenkant; zijn haar ogen dicht, dan wijzen ze omlaag
	K["X"] = Ogen.OOG.darkened(0.15)
	var w: Array = ["X..", ".X.", "X..", ".X."] if not oog in [1, 3] else ["X.X", ".X."] if oog == 1 else ["X.X", "X.."]
	var y: int = {1: -2, 3: 3}.get(oog, -3)
	_erop(img, z, "oog", w, K, o, spiegel, Vector2i(-4 if oog != 3 else -3, y))
	_erop(img, z, "oog_ver", w.map(func(q: String) -> String: return q.reverse()), K, o, spiegel, Vector2i(3, y))
	_rij(img, z, "neus", ["NN....NN", ".N....N."], K, o, spiegel)
	var bek: Array = {1: ["m......m", ".mmmmmm.", "..MttM.."], 2: ["..mmmm..", ".m....m."], 3: [".MMMMMM.", ".MMMMMM.", "..tttt.."], 4: [], 5: []}.get(mond, ["m......m", ".mmmmmm."])
	if oog == 4: bek = [".MMMM.", "MMMMMM", "MttttM", ".MMMM."]
	_rij(img, z, "bek", bek, K, o, spiegel)
	if mond in [4, 5]: _rij(img, z, "bek", [".MMMMMM.", "MMMMMMMM", "MMMMMMMM", "MMttttMM", ".tttttt."], K, o, spiegel, Vector2i(0, -1))
