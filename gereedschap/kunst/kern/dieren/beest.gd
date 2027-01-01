# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## HET BEEST OP HET PLEIN (Los, winter): zo groot als een huis, en heel verlegen. Een berg lang zacht blauwgrijs haar tot op de grond, twee kleine horentjes, ogen half achter zijn pony, en een
## lange staart met een strik erin. Die staart houdt hij vast, zoals een kind zijn knuffel.
## Hij loopt nergens heen. Wat hij kan: rust knipper kijk sip, praat blij juich schrik slaapt en wuif (A en B), zit. Schrikt hij, dan maakt hij zich klein; is hij blij, dan laat hij zijn staart los en zwiept ermee.
##
## Zo is hij gemaakt: PROFIEL is de vorm van de berg, van kruin tot grond. _lok() legt een lok haar langs die berg naar beneden, in drie kransen over elkaar heen, zoals pannen op een dak.
##   _stand()   hoe hoog en breed hij is, en waar kop, poten en staart zijn: hier verander je een houding
##   _vacht() de kransen;  _kop() snuit, pony en horens;  _poten() _staart() _strik();  _gezicht() ogen, neus en mond, in pixels
##   _kleed()   leeg: beest@vest trekt daar zijn vest aan
## Bakken duurt een tot drie minuten: BAK_TIJD=600 ./bak.sh dier beest
## Maten: x naar je toe, y omhoog, z naar links op het beeld (zo staat hij in _L, en _L staat een beetje gedraaid). Een maat is anderhalf beeldpunt.
const Geit := preload("res://kern/dieren/geit.gd")

const HAAR := [Color("#90A5C6"), Color("#A3B6D3"), Color("#8499BC")]
const DIEP := Color("#6C80A6")                ## onder de lokken
const PUNT := Color("#B9CAE2")                ## de punten van zijn haar
const PLUIM := Color("#D3DEEE")
const SNUIT := Color("#F0E1DC")
const NEUS_B := Color("#C07F8C")
const HORN := Color("#F4E6CB")
const ZOOL := Color("#E7B7B4")
const STRIK := Color("#F0BE4A")

const HEEFT := ["rust", "knipper", "kijk", "zit", "slaaptA", "slaaptB", "blijA", "blijB", "sip", "schrikA", "schrikB", "juichA", "juichB", "praatA", "praatB", "wuifA", "wuifB"]
## [straal, hoogte] van kruin tot grond
const PROFIEL := [[0.0, 47.0], [12.5, 43.5], [19.5, 32.0], [22.5, 16.0], [24.5, 1.2]]

## De kransen: [hoeveel lokken, verschoven, van en tot waar (t), hoe dik, hoe ver naar buiten]
var kransen := [[21, 0.0, 0.56, 1.0, 4.2, 0.4], [18, 0.5, 0.32, 0.80, 4.4, 1.6], [13, 0.0, 0.06, 0.52, 4.7, 2.2]]
var S := {}
var _L := Transform3D.IDENTITY     ## zijn eigen stelsel
var _kassen := {}
var _gezien := {}

func _init() -> void: groot = 0.79

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": HAAR[0], "d": DIEP, "e": ZOOL, "l": SNUIT, "t": SNUIT},
		"loop": [0.5, 0.3, 1.0],
		"staat": "twee",
		"huid": HAAR[1],
		"plek": "dorpsplein",
		"eigen": {},
	}

func houdingen() -> Array: return HEEFT

# ------------------------------------------------------------------------------ houdingen

func plaat(naam: String, rot: int) -> Art.Plaat: return super(naam + ("~" if rot in [1, 2] else ""), rot)

func houding(naam: String) -> Dictionary:
	var kort := naam.trim_suffix("~")
	return super(kort).merged({"naam": kort, "achter": naam.ends_with("~")}, true)

func _bouw(naam: String) -> Dictionary:
	if not _kassen.has(naam):
		if _kassen.size() > 3: _kassen.clear()
		_kas = ["", {}]
		super(naam)
		_kassen[naam] = [_kas, p, _punt, S]
	_kas = _kassen[naam][0]
	p = _kassen[naam][1]
	_punt = _kassen[naam][2]
	S = _kassen[naam][3]
	return _kas[1]

func kanten(_naam: String) -> Array: return [0, 1]

## Hij is zo groot dat een kant rekenen een paar tellen duurt: dat gaat vooraf, op een paar kernen tegelijk (geit.gd).
func _kijk(zicht: int) -> Dictionary:
	if _gezien.is_empty(): _gezien = Geit.vooruit(self)
	var k := Geit.sleutel(self, zicht)
	if not _gezien.has(k): _gezien[k] = super(zicht)
	return _gezien[k]

func ankerpunten(naam: String) -> Dictionary:
	var uit := {}
	for rot in 4:
		var zicht := 1 if rot in [1, 2] else 0
		_bouw(naam + ("~" if zicht == 1 else ""))
		for w: String in ["bek", "rug", "strik"]:
			var q := _naar(_punt[w], zicht)
			uit.get_or_add(w, []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

## hoog en breed: hoeveel de berg ineenzakt of uitzet; leun: opzij; kop: [vooruit, omhoog, opzij]; draai: zijn kop opzij; pony: zoveel hoger hangt zijn pony;
## hand: ver en dichtbij [vooruit, omhoog, opzij]; staart: de punten van zijn staart, en strik = waar de strik zit (0 tot 1 langs die punten)
func _stand() -> Dictionary:
	var naam: String = p["naam"]
	var s := {"hoog": 1.0, "breed": 1.0, "leun": 0.0, "kop": Vector3(19.0, 26.5, 0), "draai": 0.0, "scheef": 0.0, "knik": 0.0, "pony": 0.0, "voet": "staat",
		"hand": [Vector3(29.0, 12.6, -8.0), Vector3(29.0, 12.8, 0.6)],
		"staart": [Vector3(-12, 7, -20), Vector3(6, 3.5, -30), Vector3(21, 4.0, -26), Vector3(27.0, 8.0, -15), Vector3(27.6, 12.0, -4.0), Vector3(27.4, 13.0, 6.0), Vector3(25.0, 18.5, 15.0)], "strik": 0.78}
	match naam:
		"kijk": s["draai"] = 0.30; s["scheef"] = 0.10; s["pony"] = 1.6; s["kop"] += Vector3(0, 0.8, -1.0)
		"praatA": s["kop"].y += 0.9; s["pony"] = 0.6; s["hoog"] = 1.01
		"praatB": s["kop"].y -= 0.2
		"sip": s["hoog"] = 0.94; s["kop"] += Vector3(0.6, -3.4, 0); s["knik"] = 0.14; s["hand"] = [Vector3(25.5, 15.0, -4.6), Vector3(25.5, 14.0, 4.6)]
		"blijA", "blijB", "juichA", "juichB":
			var a := naam.ends_with("A")
			s["hoog"] = 1.05 if a else 1.0
			s["leun"] = 0.05 if a else -0.05
			s["scheef"] = 0.08 if a else -0.08
			s["kop"] += Vector3(0, 2.0 if a else 0.6, 0)
			s["pony"] = 1.8
			s["staart"] = _zwiep(-1.0 if a else 1.0)
			s["strik"] = 0.72
			s["hand"] = [Vector3(29.0, 15.0 if a else 13.6, -3.6), Vector3(29.0, 14.6 if a else 13.2, 4.4)]
			if naam.begins_with("juich"): s["hand"] = [Vector3(20.0, 35.0 if a else 30.0, -20.0 if a else -22.5), Vector3(20.0, 34.0 if a else 29.0, 20.0 if a else 22.5)]
		"wuifA", "wuifB":
			s["hand"][0] = Vector3(21.0, 32.0, -19.0) if naam == "wuifA" else Vector3(20.0, 32.0, -24.0)
			s["scheef"] = 0.06
			s["pony"] = 1.0
		"schrikA", "schrikB":                       # hij maakt zich klein, achter zijn eigen staart
			var a := naam == "schrikA"
			s["hoog"] = 0.71 if a else 0.67
			s["breed"] = 0.92 if a else 0.94
			s["kop"] = Vector3(18.0, 18.8 if a else 17.8, 0)
			s["pony"] = 1.4
			s["voet"] = "weg"
			s["hand"] = [Vector3(26.5, 13.4 if a else 13.0, -6.6), Vector3(26.5, 12.4 if a else 12.0, 6.6)]
			s["staart"] = [Vector3(-12, 6, -18), Vector3(6, 3.5, -27), Vector3(21, 5.0, -22), Vector3(27.5, 9.6, -12.5), Vector3(29.0, 12.2, -2.0), Vector3(28.5, 12.6, 7.0), Vector3(25.5, 11.6, 14.0)]
			s["strik"] = 0.70
		"zit":
			s["hoog"] = 0.90
			s["breed"] = 1.03
			s["kop"] = Vector3(19.6, 24.6, 0)
			s["voet"] = "zit"
			s["hand"] = [Vector3(29.6, 13.6, -8.0), Vector3(29.6, 13.8, 0.6)]
			s["staart"] = [Vector3(-12, 7, -20), Vector3(6, 4.5, -30), Vector3(21, 7.0, -25), Vector3(27.6, 11.0, -15), Vector3(28.2, 13.6, -4.0), Vector3(28.0, 14.6, 6.0), Vector3(25.6, 19.5, 15.0)]
		"slaaptA", "slaaptB":
			var ad := 1.0 if naam == "slaaptB" else 0.0
			s["hoog"] = 0.66 + ad * 0.02
			s["breed"] = 1.05 + ad * 0.01
			s["kop"] = Vector3(21.0, 13.6 + ad * 0.5, 1.0)
			s["knik"] = 0.10
			s["scheef"] = 0.16
			s["pony"] = -0.6
			s["voet"] = "weg"
			s["hand"] = [Vector3(28.6, 3.4, -9.0), Vector3(28.6, 3.4, 9.6)]
			s["staart"] = [Vector3(-12, 5, -20), Vector3(6, 3.2, -31), Vector3(22, 3.2, -27), Vector3(32, 3.2, -15), Vector3(35, 3.2, -2.0), Vector3(33.5, 3.4, 10), Vector3(29, 4.0, 19)]
			s["strik"] = 0.66
	return s

## De staart hoog in de lucht, naast zijn kop, met een zwaai. Niet opzij: op het plein staat daar een bord voor.
func _zwiep(k: float) -> Array: return [Vector3(-11, 8, -15), Vector3(-9, 20, -28), Vector3(-6, 33, -35 - k * 0.8), Vector3(-4, 45, -34 - k * 2.0), Vector3(-3, 56, -29 - k * 5.0)]

func model() -> void:
	S = _stand()
	var achter: bool = p["achter"]
	_L = Transform3D(Basis(Vector3.UP, 0.55 if achter else -0.62) * Basis(Vector3.RIGHT, S["leun"]), Vector3(-1.5, 0, -1.5) if not achter else Vector3(1.5, 0, 1.5))
	_vacht()
	_poten()
	_staart()
	_T = _L
	_kop()
	_T = Transform3D.IDENTITY
	_kleed()
	for q: Vector3 in [Vector3(0, 60, -34), Vector3(0, 0, 30), Vector3(32, 0, 0)]: _ruim.append(_L * q)

func _kleed() -> void: pass

# ------------------------------------------------------------------------------ haar

## Een punt op de berg: t = 0 de kruin, 1 de grond; a = welke kant (0 = voor); uit = zoveel verder naar buiten.
func _berg(t: float, a: float, uit := 0.0) -> Vector3:
	var i := clampf(t, 0.0, 1.0) * 4.0
	var n := mini(int(i), 3)
	var w: Array = []
	for k: int in [maxi(n - 1, 0), n, n + 1, mini(n + 2, 4)]: w.append(Vector2(PROFIEL[k][0], PROFIEL[k][1]))
	var q: Vector2 = (w[1] as Vector2).cubic_interpolate(w[2], w[0], w[3], i - n)
	var r := (q.x + uit) * float(S["breed"])
	return Vector3(cos(a) * r, q.y * float(S["hoog"]), sin(a) * r)

## Een lok langs de berg, van t0 naar t1: vol in het midden, en een lichte punt die een beetje opwipt.
func _lok(a: float, t0: float, t1: float, dik: float, k: Color, g: String, slag := 0.0, uit := 0.0) -> void:
	_T = _L
	const N := 5
	var was := _berg(t0, a, uit - 1.0)
	var rw := dik * 0.8
	for i in N:
		var f := (i + 1.0) / N
		var nu := _berg(lerpf(t0, t1, f), a + slag * f * f, uit + 1.2 * sin(f * PI * 0.5) + [0.0, 0.0, 0.3, 1.2, 2.6][i])
		var r := dik * ([0.96, 1.0, 0.92, 0.66, 0.26][i] as float)
		nu.y = maxf(nu.y, r + 0.2)
		_staf(was, nu, rw, r, k if i < N - 2 else k.lerp(PUNT, 0.35 if i == N - 2 else 0.8), g, 0.9)
		was = nu
		rw = r

func _vacht() -> void:
	_T = _L
	var h: float = S["hoog"]
	var b: float = S["breed"]
	_bol(Vector3(0, 20.0 * h, 0), Vector3(20.5 * b, 24.0 * h, 20.5 * b), DIEP, "lijf")
	_bol(Vector3(0, 8.0 * h, 0), Vector3(22.0 * b, 9.0, 22.0 * b), DIEP, "lijf", 4.0)
	_wijs("rug", Vector3(-4, 46.0 * h, 0))
	# drie kransen, van onder naar boven; waar zijn gezicht is hangt zijn pony
	for krans: Array in kransen:
		for i: int in krans[0]:
			var a: float = wrapf(TAU * (i + krans[1]) / krans[0], -PI, PI)
			if not p["achter"]:
				if krans[2] < 0.5 and absf(a) < (0.62 if krans[2] > 0.2 else 0.50): continue        # hier zit zijn kop
			var wieg := sin(i * 2.7 + krans[2] * 9.0)
			_lok(a, krans[2] + wieg * 0.02, krans[3] + wieg * 0.03, krans[4], HAAR[(i * 2 + int(krans[2] * 10.0)) % 3], "lok%d_%d" % [int(krans[2] * 100.0), i], wieg * 0.07, krans[5])

# ------------------------------------------------------------------------------ de kop

func _kop() -> void:
	var s: Vector3 = S["kop"]
	var t := _L * _stelsel(s, S["knik"], -float(S["draai"]), S["scheef"])
	_T = t
	_bol(Vector3(-3.0, 1.0, 0), Vector3(7.6, 10.5, 12.6), HAAR[1], "kop")
	var mond := int(p["mond"])
	var open: float = {1: 0.8, 3: 1.8}.get(mond, 0.0)
	_bol(Vector3(3.0, -7.0 - open, 0), Vector3(5.0, 3.8, 6.4), SNUIT, "kop", 1.0)
	_bol(Vector3(4.4, -4.0, 0), Vector3(5.2, 4.6, 7.0), SNUIT, "kop", 1.0)
	for kant: float in [-1.0, 1.0]: _bol(Vector3(3.6, -4.8, kant * 4.6), Vector3(5.2, 4.4, 5.6), SNUIT, "kop", 1.2)
	_wijs("neus", Vector3(9.6, -1.4, 0))
	_wijs("bek", Vector3(9.4, -6.4 - open * 0.4, 0))
	_wijs("oog_ver", Vector3(4.8, 4.0, -7.2))
	_wijs("oog", Vector3(4.8, 4.0, 7.2))
	_wijs("wang_ver", Vector3(5.0, -3.4, -9.4))
	_wijs("wang", Vector3(5.0, -3.4, 9.4))
	if not p["achter"]: _pony()
	_horens()

## Zijn pony: een scheiding in het midden, met lokken die schuin over de buitenkant van zijn ogen hangen. In het midden hoog en opzij laag: andersom kijkt hij boos.
func _pony() -> void:
	var op: float = S["pony"]
	var i := 0
	for q: Array in [[-3.6, 10.6, -5.4, 2.9], [3.2, 9.8, 5.2, 2.9], [-7.4, 6.2, -12.2, 3.1], [6.8, 5.2, 11.8, 3.1], [-0.4, 12.0, 0.6, 2.2]]:      # [waar hij begint, tot hoe laag, waar hij eindigt, hoe dik]
		var van := Vector3(-4.0, 18.0, q[0] * 0.5)
		var mid := Vector3(4.0, 12.4, q[0])
		var tot := Vector3(6.0, float(q[1]) + op, q[2])
		var g := "pony%d" % i
		_staf(van, mid, q[3], q[3], HAAR[(i + 1) % 3], g)
		_staf(mid, mid.lerp(tot, 0.6), q[3], float(q[3]) * 0.78, HAAR[(i + 1) % 3], g, 0.6)
		_staf(mid.lerp(tot, 0.6), tot, float(q[3]) * 0.78, 0.5, PUNT, g, 0.6)
		i += 1
	for kant: float in [-1.0, 1.0]:
		var g := "zij%d" % kant
		var l := [Vector3(-3.0, 15.0, kant * 8.0), Vector3(1.0, 6.0, kant * 14.0), Vector3(2.0, -4.0, kant * 14.8), Vector3(2.8, -12.5, kant * 13.4)]
		for j in 3: _staf(l[j], l[j + 1], [3.6, 3.9, 3.0][j], [3.9, 3.0, 0.7][j], HAAR[0 if kant < 0.0 else 2] if j < 2 else PUNT, g, 0.8)

func _horens() -> void:
	for kant: float in [-1.0, 1.0]:
		var g := "horen%d" % kant
		var l := [Vector3(-10.0, 19.0, kant * 11.0), Vector3(-10.0, 28.0, kant * 14.6), Vector3(-8.4, 33.5, kant * 13.8)]
		_staf(l[0], l[1], 3.1, 2.3, HORN, g)
		_staf(l[1], l[2], 2.3, 0.7, HORN, g, 0.5)
		for f: float in [0.55, 0.85]: _kleur((l[0] as Vector3).lerp(l[1], f), Vector3(4, 0.45, 4), HORN.darkened(0.16), g)

# ------------------------------------------------------------------------------ poten, staart en strik

func _poten() -> void:
	_T = _L
	for kant: float in [-1.0, 1.0]:
		var g := "voet%d" % kant
		if S["voet"] == "zit":                          # je ziet zijn zolen
			_staf(Vector3(16.0, 6.0, kant * 12.0), Vector3(26.0, 5.6, kant * 15.5), 5.6, 5.2, HAAR[2], g)
			_bol(Vector3(28.6, 6.2, kant * 16.0), Vector3(3.2, 6.4, 6.0), SNUIT, "zool%d" % kant)
			_kleur(Vector3(31.0, 4.6, kant * 16.0), Vector3(3.0, 2.7, 3.3), ZOOL, "zool%d" % kant)
			for i in 3: _kleur(Vector3(31.0, 9.6 - absf(i - 1) * 0.9, kant * 16.0 + (i - 1) * 3.4), Vector3(3.0, 1.25, 1.3), ZOOL, "zool%d" % kant)
		elif S["voet"] == "staat":
			_bol(Vector3(23.5, 2.6, kant * 10.0), Vector3(6.4, 3.4, 6.0), HAAR[1], g)
			for i in 3: _bol(Vector3(28.6 - absf(i - 1) * 0.9, 1.9, kant * 10.0 + (i - 1) * 3.6), Vector3(2.0, 1.9, 1.9), SNUIT, g, 0.5)
	if p["achter"]: return                              # zijn armen zitten aan de andere kant
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		var hand: Vector3 = S["hand"][i]
		var g := "arm%d" % i
		var sch := Vector3(12.0, 27.0 * float(S["hoog"]), kant * 15.5)
		var elle := sch.lerp(hand, 0.55) + Vector3(2.0, -3.0, kant * 3.4)
		if hand.y > 24.0: elle = Vector3(24.0, hand.y - 11.0, hand.z * 0.94)      # een poot omhoog: dan zie je zijn onderarm
		_staf(sch, elle, 4.4, 4.0, _armkleur(i), g)
		_staf(elle, hand - (hand - elle).normalized() * 2.4, 4.0, 3.6, HAAR[2 - i], g, 0.6)
		_bol(hand, Vector3(3.9, 3.7, 3.9), SNUIT, "hand%d" % i)
		var r := (hand - elle).normalized()
		var dwars := r.cross(Vector3(1, 0.3, 0)).normalized()
		for k in 3: _bol(hand + r * (3.5 - absf(k - 1) * 1.3) + dwars * (k - 1) * 2.7, Vector3.ONE * 1.75, SNUIT, "hand%d" % i, 0.4)      # drie ronde tenen, de middelste het verst
		if hand.y > 24.0: _kleur(hand + Vector3(3.6, -0.6, 0), Vector3(2.4, 1.7, 2.0), ZOOL, "hand%d" % i)      # omhoog: dan zie je het kussentje

## De kleur van zijn bovenarm: met een vest aan is dat de mouw.
func _armkleur(i: int) -> Color: return HAAR[2 - i]

func _staart() -> void:
	_T = _L
	var l: Array = S["staart"]
	var n := l.size() - 1
	const DEEL := 30
	var was: Vector3 = l[0]
	var knoop := roundi(float(S["strik"]) * DEEL)
	var bij := was
	var langs := Vector3.UP
	var voor_eind := was
	for i in DEEL:
		var t := (i + 1.0) / DEEL * n
		var a := mini(int(t), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
		var pluim := i >= knoop                                 # voorbij de strik is het een pluim
		var r: float = lerpf(3.6, 2.7, float(i) / DEEL) if not pluim else [2.6, 3.6, 4.2, 4.2, 3.8, 3.2, 2.6, 2.0, 1.5, 1.1, 0.8, 0.6, 0.6, 0.6][mini(i - knoop, 13)]
		w.y = maxf(w.y, r + 0.1)
		_staf(was, w, r, r, (HAAR[0] if (i / 3) % 2 == 0 else HAAR[1]) if not pluim else PLUIM, "staart" if not pluim else "pluim", 0.5)
		if i == knoop: bij = w; langs = (w - was).normalized()
		if i == DEEL - 7: voor_eind = w
		was = w
	# het eind van de pluim: drie punten haar
	var r_ := (was - voor_eind).normalized()
	var dwars := r_.cross(Vector3(1, 0.4, 0)).normalized()
	_staf(was, was + r_ * 2.0, 1.0, 0.3, PLUIM, "pluim", 0.4)
	for kant: float in [-1.0, 1.0]: _staf(voor_eind, was + dwars * kant * 5.2 + r_ * (0.4 if kant > 0.0 else -1.4), 2.8, 0.35, PLUIM if kant > 0.0 else PLUIM.lerp(HAAR[1], 0.35), "pluim%d" % kant, 0.0)
	_strik(bij, langs)

## De strik: recht naar voren, zodat je hem altijd goed ziet.
func _strik(m: Vector3, _langs: Vector3) -> void:
	var v := m + Vector3(5.4 if not p["achter"] else -3.4, 0, 0.6)
	for kant: float in [-1.0, 1.0]:
		for hoog: float in [-1.0, 1.0]: _staf(v + Vector3(0, 0, kant * 1.0), v + Vector3(0, hoog * 2.8, kant * 6.4), 1.5, 2.3, STRIK, "strik", 1.0)
		_staf(v, v + Vector3(0.2, -6.6, kant * 3.4), 1.3, 1.6, STRIK, "lint%d" % kant)
		_kleur(v + Vector3(1.6, 0, kant * 3.4), Vector3(2.0, 0.8, 2.0), STRIK.darkened(0.16), "strik")
	_bol(v + Vector3(1.1, 0, 0), Vector3(2.1, 2.4, 2.1), STRIK.darkened(0.12), "knoop")
	_wijs("strik", v)

# ------------------------------------------------------------------------------ gezicht, in pixels

const X := Color("#3F3450")
const OGEN := {
	0: ["..XXXXX..", ".XXXXXXX.", "XXXXXooXX", "XXXXXoooX", "XXXXXoooX", "XXXXXXXXX", "XXoXXXXXX", "XooXXXXXX", ".XXXXXXX.", "..XXXXX.."],
	1: [".........", "..XXXXX..", ".XXXXXXX.", "XXX...XXX", "XX.....XX", "X.......X"],
	2: [".........", ".........", "XXXXXXXXX", "XXXXXooXX", "XXXXXooXX", "XXXXXXXXX", "XXoXXXXXX", "XXXXXXXXX", ".XXXXXXX.", "..XXXXX.."],
	3: [".........", ".........", ".........", ".........", "X.......X", "XX.....XX", ".XXXXXXX.", "...XXX..."],
	4: ["..wwwww..", ".wwwwwww.", "wwwXXXwww", "wwXXXXoww", "wwXXXXoww", "wwXXXXXww", "wwXXXXXww", "wwwXXXwww", ".wwwwwww.", "..wwwww.."],
}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": X, "o": Color.WHITE, "w": Color.WHITE, "N": NEUS_B, "n": NEUS_B.lightened(0.34), "D": NEUS_B.darkened(0.25), "m": Color("#8E6A76"), "M": MOND, "t": TONG, "p": Color("#EFA9AE")}
	var oog := int(p["oog"])
	for naam: String in ["wang_ver", "wang"]: _rij(img, z, naam, [".pppp.", "pppppp", ".pppp."], K, o, spiegel)
	for naam: String in ["oog_ver", "oog"]: _rij(img, z, naam, OGEN.get(oog, OGEN[0]), K, o, spiegel)
	_rij(img, z, "neus", [".NNnnnNN.", "NNnnnNNNN", "NNNNNNNNN", ".NNNNNNN.", "..DDNDD.."], K, o, spiegel)
	var mond := int(p["mond"])
	var bek: Array = {1: ["....m....", "mm..m..mm", ".mmmmmmm.", "..MttMM..", "...ttt..."], 2: ["....m....", "...mmm...", ".mm...mm.", "m.......m"], 3: ["....m....", "..mmmmm..", ".MMMMMMM.", ".MMMMMMM.", "..MtttM..", "...ttt..."]}.get(mond, ["....m....", "m...m...m", ".mmm.mmm."])
	if oog == 4: bek = ["...mmm...", "..mMMMm..", "..mMMMm..", "...mmm..."]
	_rij(img, z, "bek", bek, K, o, spiegel)
