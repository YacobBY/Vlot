# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ezel.gd"
## PAARD (voor alle spellen): groot en warmbruin, met lange blonde manen en een witte bles. Aan elk been draagt ze een gebreide sok, alle vier in een andere kleur.
##   steigert (A en B)   ze steigert, maar heel voorzichtig: bij A ogen dicht en oren plat, met haar voorpoten nog net op de grond. Bij B is ze een stukje los, en gaan haar ogen open: het lukt
##   kwispel (A en B)    haar staart zwiept (dat doet het spel uit zichzelf)
##   sokken (A en B)     ze tilt een voorpoot op en kijkt ernaar: mooi, die sok
## Houdingen, lopen en zitten komen van de ezel (ezel.gd, lees daar hoe het werkt); hier staat wat anders is: haar maten, haar kop, haar manen, haar staart en de sokken.

const HOEF_P := Color("#6B5048")
const MANEN_P := Color("#F3DDAE")
const MANEN_D := Color("#D9B97F")
const MANEN_M := Color("#EACF9C")                             ## ertussen: de lokken die achteraan liggen
const STREEP := Color("#FFF3DF")
## De sokken: 0 en 1 achter, 2 en 3 voor; even = de verre kant. [kleur, streep of stip, boord, patroon]
const SOKKEN := {
	0: [Color("#8E7CC3"), Color("#D9CCF2"), Color("#7464A8"), "streep"],
	1: [Color("#EDB63F"), STREEP, Color("#CF9130"), "stip"],
	2: [Color("#4FA694"), STREEP, Color("#3C877B"), "ruit"],
	3: [Color("#DC6660"), STREEP, Color("#B94D50"), "streep"],
}

func _init() -> void:
	groot = 1.04
	maat = {
		"heup": Vector3(-7.4, 18.4, 0), "borst": Vector3(4.2, 18.8, 0), "rh": 5.3, "rb": 5.2, "buik": Vector3(7.6, 5.2, 5.6), "kop": Vector3(10.6, 31.6, 0),
		"nek": [4.7, 3.6], "achter": -8.6, "voor": 5.4, "wijd": 3.5, "been": 1.08, "pas": 3.6,
	}

func gegevens() -> Dictionary:
	return super().merged({
		"kleuren": {"b": Color("#B5764A"), "d": Color("#8E5838"), "e": Color("#E8AE97"), "l": Color("#FBF2E4"), "t": HOEF_P},
		"loop": [1.5, 0.40, 2.4],
		"eigen": {"kwispelA": {"staart": "l", "oor": "perk"}, "kwispelB": {"staart": "r"}, "steigertA": {"oog": 3, "oor": "plat", "mond": 2}, "steigertB": {"oog": 9, "oor": "perk", "mond": 1, "staart": "r"},
			"sokkenA": {"oog": -1, "oor": "vooruit"}, "sokkenB": {"oog": 1, "oor": "perk", "mond": 1, "staart": "l"}},
		"ook": {"steigert": "steigertA", "sokken": "sokkenA"},
	}, true)

# ------------------------------------------------------------------------------ houdingen

func _houding(s: Dictionary, naam: String) -> void:
	match naam:
		"steigertA": _steiger(s, 0.10, 1.6)
		"steigertB": _steiger(s, 0.64, 11.0)
		"juichA":
			_rechtop(s, 0.74)
			_til(s, 1.2)
			s["poot"][0] += Vector3(1.8, -0.6, 0)
			s["poot"][1] += Vector3(-1.6, -1.2, 0)
		"juichB": _rechtop(s, 0.46)
		"hap1", "hap2":
			super(s, naam)
			var t := 0.0 if naam == "hap1" else 1.0
			s["kop"] = Vector3(13.6 + t * 0.4, 13.4 - t * 3.0, 0)
			s["borst"].y -= 1.4
			s["knik"] = 0.44
		"sip":
			super(s, naam)
			s["kop"] = maat["kop"] + Vector3(2.4, -8.0, 0)
			s["knik"] = 0.34
		"sokkenA", "sokkenB":
			var a := naam == "sokkenA"
			s["knie"][3] = s["borst"] + (Vector3(6.0, -3.6, 4.4) if a else Vector3(6.4, -1.0, 4.8))
			s["poot"][3] = s["borst"] + (Vector3(9.6, -9.0, 8.0) if a else Vector3(11.6, -3.6, 10.0))
			s["los"] = [3]
			if a: s["kop"] += Vector3(0.0, -2.6, 0); s["knik"] = 0.26
			else: s["scheef"] = 0.08; s["knik"] = -0.06; s["kop"] += Vector3(-0.6, 0.6, -0.4)
		_: super(s, naam)

## Steigeren zoals zij het durft: `op` = hoe ver haar voorpoten van de grond komen.
func _steiger(s: Dictionary, t: float, op: float) -> void:
	_rechtop(s, t)
	s["kwast"] = 0.0
	s["knik"] = 0.06
	for i in [2, 3]:
		var kant := -1.0 if i == 2 else 1.0
		s["poot"][i] = Vector3(s["borst"].x + 2.6 + (1.0 if i == 2 else 0.0), op + (0.8 if i == 2 else 0.0), kant * maat["wijd"])
		s["knie"][i] = (s["borst"] as Vector3).lerp(s["poot"][i], 0.5) + Vector3(1.8 + t * 3.0, t * 2.0, kant * 1.0)

func _zittend(s: Dictionary) -> void:
	super(s)
	s["heup"] = Vector3(-5.0, 6.6, 0)
	s["borst"] = Vector3(1.0, 16.4, 0)
	s["kop"] = Vector3(6.0 + hx * 0.5, 28.6 + hy * 0.5, 0)
	s["poot"] = {0: Vector3(3.2, 0, -7.8), 1: Vector3(2.8, 0, 8.2), 2: Vector3(6.8, 0, -2.3), 3: Vector3(6.8, 0, 2.3)}

func _slaap(s: Dictionary) -> void:
	super(s)
	s["heup"] += Vector3(-0.6, 0.8, 0)
	s["borst"] += Vector3(0.4, 1.0, 0)
	s["kop"] += Vector3(1.2, 0.2, 0)
	s["poot"] = {0: Vector3(-1.0, 0, -6.4), 1: Vector3(-0.4, 0, 6.8), 2: Vector3(7.8, 0, -5.4), 3: Vector3(9.8, 0, 7.4)}

# ------------------------------------------------------------------------------ het lijf

## Haar manen vallen over haar hals, aan de kant die je ziet.
func _tekening(h: Vector3, b: Vector3, langs: Vector3, op: Vector3, n: Vector3) -> void:
	var t := Transform3D(Basis(langs, op, langs.cross(op)), (h + b) * 0.5)
	if S["soort"] == "zit": _kleur(b + Vector3(3.8, -3.6, 0), Vector3(2.8, 7.0, 3.4), C["b"].lerp(C["l"], 0.42), "lijf")
	else: _vlek.append([t.translated_local(Vector3(0.4, -6.2, 0)).affine_inverse(), Vector3(9.0, 2.8, 7.0), C["b"].lerp(C["l"], 0.42), "lijf"])
	# langs de bovenkant van haar hals, hoe die ook staat: eerst de kam, dan de lokken die opzij vallen
	var as_ := (n - b).normalized()
	var rug := Vector3(-as_.y, as_.x, 0)
	var wind: float = {"l": -0.9, "r": 0.9}.get(p["staart"], 0.0)
	var boven := n + as_ * 1.6
	var onder := b + as_ * 1.8
	for i in 6:
		var f := i / 5.0
		var m := boven.lerp(onder, f)
		var r := lerpf(maat["nek"][1], maat["nek"][0], f)
		var kam := m + rug * (r + 0.1)
		_staf(kam, kam + rug * 1.5, 2.0, 1.3, MANEN_P, "manen", 0.6)
		var kant := 1.0 if not p["achter"] or i % 2 == 0 else -1.0
		var af := m + rug * 1.0 + Vector3(wind * 0.5, -3.2 - (i % 2) * 1.5, kant * (r + 1.3))
		if p["achter"]:
			if i < 3 and float(S["knik"]) > 0.25: continue                          # haar hoofd omlaag: dan prikken de bovenste lokken door haar wang
			af = kam + rug * 0.3 + Vector3(0, -4.2 + f, kant * 4.6)
		_staf(kam + Vector3(0, 0.4, kant * 1.2), af, 1.9, 0.75, MANEN_P if i % 2 == 0 else MANEN_M, "lok%d" % (i % 2), 0.4)

func _borstel(_van: Vector3, _naar: Vector3) -> void: pass

## Een lange blonde staart, tot vlak boven de grond.
func _staart() -> void:
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	var kw: float = S["kwast"]
	var z: float = S["staart"]
	var van := h + (Vector3(-S["rh"] + 0.8, 2.4, 0) if S["soort"] != "zit" else Vector3(-4.8, -1.4, 0))
	var q: Array[Vector3] = [van, van + Vector3(-3.4, 1.2 + kw * 1.6, z * 0.3), van + Vector3(-5.0, -3.8 + kw * 3.4, z * 0.8), van + Vector3(-5.2 - kw * 1.6, -10.6 + kw * 4.0, z * 1.3)]
	if S["soort"] in ["zit", "lig"]: q = [van, Vector3(van.x - 2.8, 3.2, 1.6), Vector3(van.x - 3.0, 1.9, 5.4), Vector3(van.x - 0.4, 1.4, 9.4)]
	for i in 3: q[i + 1].y = maxf(q[i + 1].y, 1.4)
	_staf(q[0], q[1], 1.5, 2.1, MANEN_P, "staart")
	_staf(q[1], q[2], 2.1, 2.5, MANEN_P, "staart", 0.5)
	_staf(q[2], q[3], 2.5, 0.7, MANEN_P, "staart", 0.5)
	_staf(q[1] + Vector3(0.4, -0.6, 1.4), q[3] + Vector3(1.0, 1.4, 1.2), 1.3, 0.6, MANEN_M, "staart2")

## De sok: van haar hoef tot vlak onder haar knie, met een dikke boord en een patroon.
func _been_af(i: int, g: String, knie: Vector3, voet: Vector3, r: Vector3) -> void:
	_hoef(voet, r, g)
	var d: float = maat["been"]
	var q: Array = SOKKEN[i]
	var plat: bool = S["soort"] in ["lig", "zit"] and absf(r.y) < 0.8          # een gevouwen been is dikker: dan de sok ook, en tot op haar hoef
	if plat: d *= 1.16
	var van := voet - r * (0.3 if plat else 1.5)
	var tot := voet.lerp(knie, 0.94)
	var l := van.distance_to(tot)
	var as_ := (tot - van).normalized()
	var s := "sok%d" % i
	_staf(van, tot, 1.95 * d, 2.15 * d, q[0], s)
	var t := Transform3D(_vlak(as_, Vector3(0, 0, 1) if absf(as_.z) < 0.8 else Vector3(0, 1, 0)), van)
	match str(q[3]):
		"streep": for k in 3: _vlek.append([t.translated_local(Vector3(0.5 + k * 2.1, 0, 0)).affine_inverse(), Vector3(0.52, 5, 5), q[1], s])
		"ruit": for k in 3: for w in 4:
			var h := TAU * (w + 0.5 * (k % 2)) / 4.0 + 0.3
			_vlek.append([t.translated_local(Vector3(0.6 + k * 1.9, cos(h) * 2.2 * d, sin(h) * 2.2 * d)).affine_inverse(), Vector3.ONE * 0.95, q[1], s])
		"stip": for k in 3: for w in 5:
			var h := TAU * (w + 0.5 * (k % 2)) / 5.0
			_vlek.append([t.translated_local(Vector3(0.5 + k * 2.0, cos(h) * 2.2 * d, sin(h) * 2.2 * d)).affine_inverse(), Vector3.ONE * 0.72, q[1], s])
	_vlek.append([t.translated_local(Vector3(l + 1.6, 0, 0)).affine_inverse(), Vector3(1.7, 6, 6), q[2], s])
	_staf(tot - as_ * 0.5, tot + as_ * 0.7, 2.35 * d, 2.35 * d, q[2], s, 0.3)

func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	var d: float = maat["been"]
	_staf(m - r * 0.8, m + r * 0.7, 1.7 * d, 2.05 * d, HOEF_P, g)
	_bol(m + r * 0.9, (Vector3(2.15, 1.0, 2.1) if absf(r.y) > 0.8 else Vector3(1.5, 1.95, 1.9)) * d, HOEF_P, g, 0.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var k: Color = C["b"]
	var mond := int(p["mond"])
	var open: float = {1: 1.0, 3: 1.9, 4: 0.9}.get(mond, 0.0)
	_bol(Vector3(0.0, 0.8, 0), Vector3(4.8, 5.0, 4.9), k, "kop")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(1.0, -1.6, kant * 1.8), Vector3(3.8, 3.8, 3.0), k, "kop", 1.0)      # haar ronde kaken
	_staf(Vector3(1.8, -0.4, 0), Vector3(8.6, -4.8, 0), 4.0, 3.0, k, "kop", 1.6)                       # haar lange gezicht
	_bol(Vector3(9.4, -5.4, 0), Vector3(3.1, 2.9, 3.5), k, "kop", 0.8)
	_bol(Vector3(8.0, -7.2 - open, 0), Vector3(3.0, 1.9, 2.8), C["b"].lerp(C["l"], 0.42), "kop", 0.8)         # haar onderlip
	_kleur(Vector3(5.6, 1.0, 0), Vector3(6.0, 7.0, 1.25), C["l"], "kop")                               # de bles
	_kleur(Vector3(4.0, 3.4, 0), Vector3(2.4, 2.4, 1.9), C["l"], "kop")
	_kleur(Vector3(10.9, -6.5, 0), Vector3(3.6, 2.7, 4.6), C["b"].lerp(C["l"], 0.42), "kop")             # een zachte lichte neus, en de bles loopt erin door
	_kleur(Vector3(10.4, -3.6, 0), Vector3(2.4, 2.2, 0.95), C["l"], "kop")
	_oren()
	_kuif()
	_T = t
	_wijs("neus", Vector3(12.0, -4.6, 0))
	_wijs("bek", Vector3(11.0, -7.0 - open * 0.4, 0))
	_wijs("wang", Vector3(3.8, -2.8, 4.5))
	_wijs("wang_ver", Vector3(3.8, -2.8, -4.5))
	_wijs("oog_ver", Vector3(4.6, 1.6, -3.3))
	_wijs("oog", Vector3(4.4, 1.6, 3.7))

func _oren() -> void:
	for kant: float in [-1.0, 1.0]:
		var w: Array = {"perk": [1.0, 0.12, 0.14], "hang": [0.30, -0.30, 1.0], "vooruit": [0.95, 0.34, 0.20], "plat": [0.55, -0.85, 0.5]}.get(p["oor"], [1.0, -0.04, 0.30])
		if p["lig"]: w = [0.55, -0.6, 0.7]
		var langs := Vector3(w[1], w[0], kant * float(w[2])).normalized()
		var voet := Vector3(-0.8, 4.6, kant * 2.9)
		var g := "oor%d" % kant
		var dwars := langs.cross(_T.basis.inverse() * (Vector3(-1, 0.8, 1) if p["achter"] else Vector3(1, 0.8, 1)))
		_blad(voet + langs * 2.6, langs, dwars, Vector3(3.9, 1.9, 1.1), C["b"], g, 0.5)
		if p["achter"]: continue
		var b := _vlak(langs, dwars)
		var plat := b.z if (b.z.x + b.z.z) > 0.0 else -b.z
		_vlek.append([(_T * Transform3D(b, voet + langs * 2.9 + plat * 1.0)).affine_inverse(), Vector3(2.5, 1.05, 1.5), C["e"], g])

## Haar kuif valt tussen haar oren naar voren, half over haar bles.
func _kuif() -> void:
	_staf(Vector3(-2.2, 5.6, 0), Vector3(1.0, 6.4, 0.2), 2.2, 2.1, MANEN_P, "kuif")
	_staf(Vector3(1.0, 6.4, 0.2), Vector3(4.6, 4.0, 1.4), 1.9, 0.7, MANEN_P, "kuif", 0.5)
	_staf(Vector3(0.8, 6.2, -0.6), Vector3(4.2, 4.4, -1.6), 1.6, 0.6, MANEN_M, "kuif2", 0.5)

func _hoed() -> void: pass

# ------------------------------------------------------------------------------ gezicht, in pixels

func _ogen(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	if oog == 0: oog = 9                                            # zij kijkt altijd met grote ogen de wereld in
	_oogpaar(img, z, o, spiegel, oog)
	if oog in [9, -1]:                                              # wimpers
		_erop(img, z, "oog", ["X..", ".X."], _kl(), o, spiegel, Vector2i(-3, -3 if oog == 9 else -1))
		_erop(img, z, "oog_ver", ["..X", ".X."], _kl(), o, spiegel, Vector2i(3, -3 if oog == 9 else -1))

## Neusgaten als kommaatjes, ver uit elkaar.
func _neusgaten(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void: _erop(img, z, "neus", ["nn....nn", ".n....n."], _kl(), o, spiegel, Vector2i(0, 1))

func _kl() -> Dictionary: return super().merged({"n": Color("#74443A"), "m": Color("#8A5146"), "p": Color("#EE9C86")}, true)
