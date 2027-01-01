# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## EZEL (voor alle spellen): zegt nee tegen alles, en doet het daarna toch. Grijs, met een lichte snuit en lichte kringen om zijn ogen, een donker kruis over zijn schouders,
## en een strohoed met twee gaten: daar steken zijn oren doorheen. Achter het lint zit een distel, voor onderweg.
##   nee (A en B)    hij schudt met zijn hele kop, ogen dicht; zijn oren komen er achteraan
##   kwispel (A en B) een vlieg: eerst klapt het ene oor, dan het andere (dat doet het spel uit zichzelf)
##   zucht (A en B)  hij blaast zijn wangen bol en laat alles hangen: nou, goed dan. Daarna doet hij het
##   sjok (A en B)   en zo loopt hij er dan heen: kop omlaag, oren slap
## Getekend met gladde vormen, zie kern/dier_rond.gd. Zo werkt het hier:
##   maat         de maten van het lijf: het paard (paard.gd) erft van hem en zet hier grotere neer
##   _stand()     waar heup, borst, kop en poten zijn in elke houding: hier verander je een houding
##   _lijf() _poot() _staart()   het lijf;  _kop() kop, oren en hoed;  _gezicht() ogen, neusgaten en mond, in pixels
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).

const HOEF := Color("#62555F")
const MANEN := Color("#736877")
const STRO := Color("#F2D17E")
const STRO_D := Color("#D3A857")
const LINT := Color("#D9685F")
const DISTEL := Color("#B57FCB")
const DISTEL_G := Color("#7FAE72")

var S := {}                        ## de stand van nu, zie _stand()
var _kassen := {}                  ## van voren en van achteren is hij anders gebouwd: allebei bewaren
var maat := {
	"heup": Vector3(-6.2, 13.0, 0), "borst": Vector3(3.6, 13.2, 0), "rh": 4.5, "rb": 4.6, "buik": Vector3(6.4, 4.9, 5.2), "kop": Vector3(9.0, 22.4, 0),
	"nek": [4.0, 3.3], "achter": -7.0, "voor": 4.6, "wijd": 3.1, "been": 1.0, "pas": 3.0,
}

func _init() -> void: groot = 1.0

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#ABA5AD"), "d": Color("#8A8390"), "e": Color("#E9B9B4"), "l": Color("#F6EFE6"), "t": HOEF},
		"loop": [1.0, 0.42, 1.6],
		"staat": "twee",
		"plek": "erf",
		"eigen": {"kwispelA": {"staart": "l", "oor": "flapV"}, "kwispelB": {"staart": "r", "oor": "flapD"}, "neeA": {"oog": 3, "oor": "zwaaiR", "mond": 2}, "neeB": {"oog": 3, "oor": "zwaaiL", "mond": 2, "staart": "r"},
			"zuchtA": {"oog": 3, "oor": "rust", "mond": 0, "bol": 1}, "zuchtB": {"oog": 2, "oor": "hang", "mond": 4, "staart": "laag", "hy": -2},
			"sjokA": Gasten.POSE_EXTRA["sjokA"], "sjokB": Gasten.POSE_EXTRA["sjokB"]},
		"ook": {"nee": "neeA", "zucht": "zuchtA"},
	}

# ------------------------------------------------------------------------------ houdingen

## Van achteren draait de kop een beetje van je weg: dan zie je allebei de oren. Die stand heet <houding>~.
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

func ankerpunten(naam: String) -> Dictionary:
	var uit := {}
	for rot in 4:
		var zicht := 1 if rot in [1, 2] else 0
		_bouw(naam + ("~" if zicht == 1 else ""))
		for w: String in ["bek", "rug"]:
			var q := _naar(_punt[w], zicht)
			uit.get_or_add(w, []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func model() -> void:
	S = _stand()
	_lijf()
	_staart()
	for i in 4: _poot(i)
	_kop(_stelsel(S["kop"], S["knik"], S["draai"], S["scheef"]))
	_T = Transform3D.IDENTITY
	_kleed()

func _kleed() -> void: pass

## heup en borst met hun dikte, de kop, de poten (0 en 1 achter, 2 en 3 voor; even = ver weg): waar de hoef staat, en `knie` = waar hij buigt.
func _stand() -> Dictionary:
	var naam: String = p["naam"]
	var s := {"soort": "vier", "heup": maat["heup"], "borst": maat["borst"], "rh": maat["rh"], "rb": maat["rb"], "kop": maat["kop"], "knik": 0.04, "scheef": 0.0,
		"draai": -0.30 if p["achter"] else 0.52, "poot": {}, "knie": {}, "los": [], "staart": {"l": -2.2, "r": 2.2}.get(p["staart"], 0.0), "kwast": 0.0, "hoed": 0.0, "kantel": 0.0}
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var kant := -1.0 if i % 2 == 0 else 1.0
		var voet := Vector3((maat["voor"] if i > 1 else maat["achter"]) + duw[i] * maat["pas"], 0.0, kant * maat["wijd"])
		if int(duw[i]) > 0: voet.y = 1.2
		if p.get("zweef", 0) and i in [0, 3]: voet += Vector3(0.6, 2.0, 0)
		s["poot"][i] = voet
	s["kop"] += Vector3(hx * 0.6, hy * 0.6, 0)
	if p.get("zweef", 0): for k: String in ["heup", "borst"]: s[k].y += 0.6
	_houding(s, naam)
	if p["lig"]: _slaap(s)
	elif p["zit"]: _zittend(s)
	if p["achter"] and s["soort"] == "vier": s["kop"] += Vector3(-1.2, -1.0, 0)
	return s

## Wat elke houding anders doet dan gewoon staan.
func _houding(s: Dictionary, naam: String) -> void:
	match naam:
		"kijk": s["scheef"] = 0.10; s["kop"] += Vector3(-0.4, 0.8, 0.4)
		"blijA": s["scheef"] = 0.08; s["knik"] = -0.10
		"blijB": s["scheef"] = -0.06; s["knik"] = -0.10
		"praatA": s["knik"] = -0.10
		"praatB": s["knik"] = 0.10
		"sip":
			s["kop"] = maat["kop"] + Vector3(1.8, -5.6, 0)
			s["knik"] = 0.26
			s["kwast"] = -1.0
			s["kantel"] = 0.24
		"hap1", "hap2":
			var t := 0.0 if naam == "hap1" else 1.0
			s["kop"] = Vector3(maat["voor"] + 7.0 + t * 0.6, 11.6 - t * 2.8, 0)
			s["knik"] = 0.34 + t * 0.10
			s["borst"].y -= 0.8 + t * 0.8
			s["poot"][2].x += 2.4
			s["poot"][3].x -= 0.8
		"neeA", "neeB":                          # met zijn hele kop, en zijn poten schrap
			var a := naam == "neeA"
			s["draai"] = (1.28 if a else -0.20) if not p["achter"] else (0.30 if a else -0.95)
			s["scheef"] = 0.16 if a else -0.16
			s["kop"] += Vector3(-0.4, -0.2, 1.6 if a else -1.4)
			s["knik"] = 0.08
			for i in [2, 3]: s["poot"][i] += Vector3(2.0, 0, -0.8 if i == 2 else 0.8)
			for i in [0, 1]: s["poot"][i] += Vector3(-0.6, 0, -0.8 if i == 0 else 0.8)
		"sjokA", "sjokB":
			s["kop"] = maat["kop"] + Vector3(2.2, -4.6 if naam == "sjokA" else -5.4, 0.5 if naam == "sjokA" else -0.5)
			s["knik"] = 0.22
			s["kwast"] = -1.0
			s["kantel"] = 0.24
		"zuchtA": s["knik"] = -0.16; s["kop"] += Vector3(-0.6, 0.8, 0)
		"zuchtB": s["knik"] = 0.24; s["kop"] += Vector3(1.4, -3.0, 0); s["kwast"] = -1.0; s["kantel"] = 0.24
		"schrikA", "schrikB":                    # alle vier zijn poten recht opzij, en zijn hoed gaat de lucht in
			var a := naam == "schrikA"
			s["heup"] += Vector3(0.2, 0.4, 0)
			s["borst"] += Vector3(-0.2, 1.0, 0)
			s["kop"] = maat["kop"] + Vector3(-2.0, 1.6 if a else 0.8, 0)
			s["knik"] = -0.18
			s["kwast"] = 1.0
			s["stijf"] = true
			s["hoed"] = 4.4 if a else 1.6
			for i in 4: s["poot"][i] = Vector3((maat["voor"] + 3.2) if i > 1 else (maat["achter"] - 2.2), 0.0, (-1.0 if i % 2 == 0 else 1.0) * (maat["wijd"] + 1.6))
			if a: _til(s, 3.2)
		"juichA": _bokt(s)
		"juichB": _rechtop(s, 0.5)
		"wijs":
			s["poot"][2] = s["borst"] + Vector3(12.0, 1.2, -6.0)
			s["knie"][2] = s["borst"] + Vector3(5.8, -0.6, -4.6)
			s["los"] = [2]
			s["kop"] += Vector3(-0.8, 0.8, 0.6)
		"wuifA", "wuifB":
			var a := naam == "wuifA"
			s["knie"][2] = s["borst"] + Vector3(4.6, 1.4, -6.4)
			s["poot"][2] = s["borst"] + (Vector3(6.6, 9.6, -11.4) if a else Vector3(9.6, 6.8, -11.0))
			s["los"] = [2]
			s["kop"] += Vector3(-0.8, 0.6, 1.0)
			s["scheef"] = 0.08 if a else -0.02

func _til(s: Dictionary, op: float) -> void:
	for k: String in ["heup", "borst", "kop"]: s[k].y += op
	for i: int in s["poot"]: s["poot"][i].y += op
	for i: int in s["knie"]: s["knie"][i].y += op

## Bokken van plezier: zijn voorpoten op de grond, en zijn achterpoten hoog de lucht in.
func _bokt(s: Dictionary) -> void:
	s["soort"] = "bok"
	s["heup"] = Vector3(-3.6, 19.4, 0)
	s["borst"] = Vector3(4.0, 13.2, 0)
	s["kop"] = Vector3(10.2, 19.6, 0)
	s["knik"] = -0.10
	s["kwast"] = 1.0
	s["poot"] = {0: Vector3(-15.0, 24.6, -4.6), 1: Vector3(-13.6, 22.6, 5.0), 2: Vector3(4.0, 0, -3.0), 3: Vector3(5.6, 0, 3.2)}
	s["knie"] = {0: Vector3(-9.4, 18.6, -3.8), 1: Vector3(-8.8, 17.4, 4.0)}
	s["los"] = [0, 1]

## Op zijn achterpoten, met zijn voorpoten gevouwen: `t` = hoe ver (0 staan, 1 recht omhoog).
func _rechtop(s: Dictionary, t: float) -> void:
	var h: Vector3 = maat["heup"]
	var b: Vector3 = maat["borst"]
	s["soort"] = "op"
	s["heup"] = h + Vector3(2.4, -0.6, 0) * t
	var as_ := (b - h).rotated(Vector3(0, 0, 1), 1.15 * t)
	s["borst"] = s["heup"] + as_
	s["kop"] = s["borst"] + (maat["kop"] - b) + Vector3(-1.6, 0.4, 0) * t
	s["knik"] = -0.14
	s["kwast"] = 1.0
	for i in [0, 1]: s["poot"][i] = Vector3(s["heup"].x + (0.6 if i == 0 else -1.0), 0, (-1.0 if i == 0 else 1.0) * maat["wijd"])
	for i in [2, 3]:
		var kant := -1.0 if i == 2 else 1.0
		s["knie"][i] = s["borst"] + Vector3(5.0, -1.0 if i == 2 else -2.4, kant * 3.4)
		s["poot"][i] = s["knie"][i] + Vector3(0.6, -4.6, kant * 0.2)
	s["los"] = [2, 3]

## Op zijn billen, met zijn voorpoten recht: zo zit een ezel die niet verder wil.
func _zittend(s: Dictionary) -> void:
	s["soort"] = "zit"
	s["heup"] = Vector3(-4.8, 5.6, 0)
	s["borst"] = Vector3(0.8, 12.6, 0)
	s["rh"] = maat["rh"] + 0.9
	s["rb"] = maat["rb"] - 0.1
	s["kop"] = Vector3(5.2 + hx * 0.5, 21.6 + hy * 0.5, 0)
	s["poot"] = {0: Vector3(2.2, 0, -6.8), 1: Vector3(1.8, 0, 7.2), 2: Vector3(5.8, 0, -2.0), 3: Vector3(5.8, 0, 2.0)}

## Slapen: poten onder zich, zijn kin op de grond, en zijn hoed over zijn ogen.
func _slaap(s: Dictionary) -> void:
	var ad := 0.6 if p.get("adem", 0) else 0.0
	s["soort"] = "lig"
	s["heup"] = Vector3(-6.6, 5.2 + ad * 0.4, 0)
	s["borst"] = Vector3(2.2, 5.2 + ad * 0.4, 0)
	s["rh"] = maat["rh"] + 0.5 + ad
	s["rb"] = maat["rb"] + ad * 0.6
	s["kop"] = Vector3(8.4, 8.2 + ad * 0.3, 0.6)
	s["knik"] = 0.26
	s["scheef"] = 0.06
	s["kwast"] = -1.0
	s["poot"] = {0: Vector3(-1.0, 0, -5.6), 1: Vector3(-0.4, 0, 6.0), 2: Vector3(7.0, 0, -4.8), 3: Vector3(9.0, 0, 6.8)}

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
	_bol((h + b) * 0.5 - op * 0.9, maat["buik"], k, "lijf", 2.0, Vector3(0, 0, atan2(langs.y, langs.x)))      # een rond buikje
	var n: Vector3 = (S["kop"] as Vector3) + Vector3(-1.4, -1.8, 0)
	_staf(b + langs * 0.4 + op * 0.8, n, maat["nek"][0], maat["nek"][1], k, "lijf", 2.0)
	for kant: float in [-1.0, 1.0]:
		if soort == "zit": _bol(Vector3(-2.0, 4.6, kant * 3.9), Vector3(4.9, 4.5, 2.6), k, "bil%d" % kant if kant > 0.0 else "lijf", 0.5)
		if soort == "lig": _bol(h + Vector3(1.6, -1.0, kant * 3.6), Vector3(5.0, 4.0, 2.8), k, "bil%d" % kant if kant > 0.0 else "lijf", 0.6)
	_tekening(h, b, langs, op, n)
	_wijs("rug", (h + b) * 0.5 + op * S["rh"])

## Een lichte buik, een donkere streep over zijn rug en een dwars over zijn schouders; en zijn manen staan rechtop als een borstel.
func _tekening(h: Vector3, b: Vector3, langs: Vector3, op: Vector3, n: Vector3) -> void:
	var t := Transform3D(Basis(langs, op, langs.cross(op)), (h + b) * 0.5)
	if S["soort"] != "zit": _vlek.append([t.translated_local(Vector3(0.4, -5.4, 0)).affine_inverse(), Vector3(8.4, 2.8, 7.0), C["l"], "lijf"])
	else: _kleur(b + Vector3(3.4, -2.6, 0), Vector3(2.6, 6.4, 3.2), C["l"], "lijf")
	_vlek.append([t.translated_local(Vector3(-1.0, S["rh"], 0)).affine_inverse(), Vector3(9.0, 2.2, 0.9), MANEN, "lijf"])
	_vlek.append([Transform3D(t.basis, b + op * 1.6).affine_inverse(), Vector3(0.95, 5.0, 6.2), MANEN, "lijf"])
	_borstel(b + op * (S["rb"] + 0.2) + langs * 0.6, n + Vector3(-2.6, 2.0, 0))

func _borstel(van: Vector3, naar: Vector3) -> void:
	var uit := Vector3(van.y - naar.y, naar.x - van.x, 0).normalized()
	if uit.x > 0.0: uit = -uit
	for i in 6:
		var m := van.lerp(naar, i / 5.0)
		_staf(m, m + uit * 2.3 + Vector3(0, 0.5, 0), 1.35, 0.8, MANEN, "manen", 0.5)

## Dun, met een kwast. `kwast`: -1 hangt, 1 omhoog.
func _staart() -> void:
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	var kw: float = S["kwast"]
	var z: float = S["staart"]
	var van := h + (Vector3(-S["rh"] + 0.6, 1.6, 0) if S["soort"] != "zit" else Vector3(-4.6, -1.6, 0))
	var mid := van + Vector3(-2.6, 0.6 + kw * 2.0, z * 0.4)
	var eind := van + Vector3(-3.6, -4.2 + kw * 8.0 if kw > 0.0 else -4.6, z)
	if S["soort"] in ["zit", "lig"]:
		mid = Vector3(van.x - 2.4, 1.6, 1.8)
		eind = Vector3(van.x - 1.2, 1.4, 6.4)
	_staf(van, mid, 1.1, 0.9, C["b"], "staart")
	_staf(mid, eind, 0.9, 0.8, C["b"], "staart", 0.3)
	_bol(eind + (eind - mid).normalized() * 1.4, Vector3(1.7, 2.3, 1.7) if absf(eind.y - mid.y) > 2.0 else Vector3(1.8, 1.6, 2.4), MANEN, "kwast")

func _poot(i: int) -> void:
	_T = Transform3D.IDENTITY
	var voor := i > 1
	var kant := -1.0 if i % 2 == 0 else 1.0
	var voet: Vector3 = S["poot"][i]
	var soort: String = S["soort"]
	var g := "poot%d" % i
	var d: float = maat["been"]
	var w: float = maat["wijd"] - 0.4
	var van_: Vector3 = S["borst"] + Vector3(0.8, -1.8, kant * w) if voor else S["heup"] + Vector3(-0.2, -1.6, kant * w)
	var k: Color = C["b"]
	if i in S["los"]:                             # wijst, zwaait of bokt: de hoef voorop
		var knie: Vector3 = S["knie"][i]
		var r := (voet - knie).normalized()
		_staf(van_, knie, 2.5 * d, 1.75 * d, k, g)
		_staf(knie, voet, 1.7 * d, 1.5 * d, k, g, 0.3)
		_been_af(i, g, knie, voet, r)
		return
	if soort == "lig":                            # gevouwen onder zich: je ziet een knie en een hoef
		_staf(voet + Vector3(-5.0, 2.6, 0), voet + Vector3(0.2, 2.0, 0), 2.2 * d, 1.8 * d, k, g)
		_been_af(i, g, voet + Vector3(-4.0, 2.4, 0), voet + Vector3(1.0, 1.8, 0), Vector3(1, 0, 0))
		return
	if soort == "zit" and not voor:
		_staf(voet + Vector3(-4.2, 2.4, 0), voet + Vector3(0, 2.0, 0), 2.1 * d, 1.8 * d, k, g)
		_been_af(i, g, voet + Vector3(-4.0, 2.4, 0), voet + Vector3(1.0, 1.9, 0), Vector3(1, 0.1, 0))
		return
	var knie := van_.lerp(voet, 0.54) + (Vector3.ZERO if S.has("stijf") else Vector3(0.6 if voor else -1.3, 0, 0))
	if soort == "op": knie = van_.lerp(voet, 0.5) + Vector3(-1.5, 0, 0)
	var enkel := voet + Vector3(0, 2.2, 0)
	if not voor: _staf(van_ + Vector3(0.4, 0.6, 0), van_.lerp(knie, 0.6), 3.1 * d, 2.1 * d, k, g)       # de dij
	_staf(van_, knie, 2.5 * d, 1.7 * d, k, g)
	_staf(knie, enkel, 1.7 * d, 1.5 * d, k, g, 0.3)
	_been_af(i, g, knie, voet + Vector3(0.2, 1.3, 0), Vector3(0.10, -1, 0))

## Het einde van een been: de hoef, en twee dunne streepjes erboven (die heeft een ezel). Het paard trekt hier zijn sokken aan.
func _been_af(i: int, g: String, _knie: Vector3, voet: Vector3, r: Vector3) -> void: _hoef(voet, r, g)

## Een donkere hoef: `r` = de kant waar het heen wijst.
func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	var d: float = maat["been"]
	_staf(m - r * 0.8, m + r * 0.7, 1.7 * d, 2.05 * d, HOEF, g)
	_bol(m + r * 0.9, (Vector3(2.15, 1.0, 2.1) if absf(r.y) > 0.8 else Vector3(1.5, 1.95, 1.9)) * d, HOEF, g, 0.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var k: Color = C["b"]
	var mond := int(p["mond"])
	var open: float = {1: 1.0, 3: 1.9, 4: 0.9}.get(mond, 0.0)
	var bol_: float = p.get("bol", 0)
	_bol(Vector3(0.0, 0.8, 0), Vector3(4.9, 5.1, 5.2), k, "kop")
	_staf(Vector3(1.6, -0.2, 0), Vector3(7.2, -3.2, 0), 4.3, 3.5, k, "kop", 1.6)                       # het lange gezicht
	_bol(Vector3(7.9, -3.7, 0), Vector3(3.5, 3.3, 4.1), C["l"], "kop", 0.8)                            # zijn lichte snuit
	_bol(Vector3(6.6, -5.9 - open, 0), Vector3(3.5, 2.1, 3.3), C["l"], "kop", 0.8)                     # zijn onderkaak
	if bol_ > 0.0: for kant: float in [-1.0, 1.0]: _bol(Vector3(5.2, -3.4, kant * 3.4), Vector3(3.0, 3.0, 2.6), k, "kop", 0.8)
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(4.3, 1.5, kant * 3.5), Vector3(2.6, 2.9, 2.6), C["l"], "kop")      # lichte kringen om zijn ogen
	_oren()
	_hoed()
	_T = t
	_wijs("neus", Vector3(11.0, -2.9, 0))
	_wijs("bek", Vector3(10.2, -5.7 - open * 0.4, 0))
	_wijs("wang", Vector3(4.6, -2.4, 4.6))
	_wijs("wang_ver", Vector3(4.6, -2.4, -4.6))
	_wijs("oog_ver", Vector3(5.0, 1.5, -3.2))
	_wijs("oog", Vector3(4.8, 1.5, 3.6))

## Lange oren, door de gaten in zijn hoed. [omhoog, naar voren, opzij] van het deel boven de hoed.
func _oorstand(kant: float) -> Array:
	match str(p["oor"]):
		"perk": return [1.0, 0.05, 0.16]
		"hang": return [-0.52, 0.10, 1.0]
		"vooruit": return [0.9, 0.42, 0.22]
		"zwaaiL": return [0.72, 0.0, 0.95 if kant > 0.0 else -0.70]
		"zwaaiR": return [0.72, 0.0, 0.95 if kant < 0.0 else -0.70]
		"flapV": return [0.30, 0.0, 1.0] if kant < 0.0 else [1.0, -0.16, 0.38]      # een vlieg: eerst klapt het ene oor, dan het andere
		"flapD": return [0.30, 0.0, 1.0] if kant > 0.0 else [0.72, -0.10, 0.74]
	if p["lig"]: return [0.16, -0.5, 0.8]
	return [1.0, -0.16, 0.38] if kant > 0.0 else [0.72, -0.10, 0.74]           # in rust staat er altijd een scheef

func _oren() -> void:
	for kant: float in [-1.0, 1.0]:
		var w := _oorstand(kant)
		var langs := Vector3(w[1], w[0], kant * float(w[2])).normalized()
		var voet := Vector3(-0.9, 4.0, kant * 3.5)
		var top := voet + Vector3(-0.2, 3.2, kant * 0.6)
		var g := "oor%d" % kant
		var lang := 6.9
		_staf(voet, top, 1.6, 1.7, C["b"], g)
		var dwars := langs.cross(_T.basis.inverse() * (Vector3(-1, 0.8, 1) if p["achter"] else Vector3(1, 0.8, 1)))      # met de platte kant naar wie kijkt
		var m := top + langs * (lang - 1.4)
		_blad(m, langs, dwars, Vector3(lang, 2.35, 1.1), C["b"], g, 0.6)
		var b := _vlak(langs, dwars)
		_vlek.append([(_T * Transform3D(b, m + langs * lang)).affine_inverse(), Vector3(2.6, 4, 4), MANEN, g])      # donkere punten
		if not p["achter"]:
			var plat := b.z if (b.z.x + b.z.z) > 0.0 else -b.z
			_vlek.append([(_T * Transform3D(b, m - langs * 0.5 + plat * 1.0)).affine_inverse(), Vector3(lang * 0.66, 1.25, 1.6), C["e"], g])

## De strohoed: een slappe rand met een rafel hier en daar, een rood lint en een distel.
func _hoed() -> void:
	var op: float = S["hoed"]
	var lig: bool = p["lig"]
	_T = _T * _stelsel(Vector3(-0.5 + (1.6 if lig else 0.0), 5.7 + op - (0.9 if lig else 0.0), 0), (-0.13 if not lig else 0.20) - float(S["kantel"]))
	_bus(Vector3(0, 0, 0), 0.5, 8.0, 7.7, STRO, "rand", 0.5)
	for q: Array in [[6.7, STRO.lerp(STRO_D, 0.45)], [6.0, STRO]]: _kleur(Vector3.ZERO, Vector3(q[0], 3, q[0]), q[1], "rand")       # gevlochten
	for kant: float in [-1.0, 1.0]: _kleur(Vector3(-0.4, 0.2, kant * 4.3), Vector3(2.5, 2.0, 2.6), STRO_D.darkened(0.16), "rand")      # de gaten
	_bus(Vector3(0.2, 2.1, 0), 2.1, 3.9, 3.5, STRO, "bol", 1.3)
	_kleur(Vector3(0.2, 1.1, 0), Vector3(20, 0.85, 20), LINT, "bol")
	for q: Array in [[7.4, 1.4], [6.6, -4.4], [-2.0, 8.0], [3.2, 7.4]]:                          # rafels
		var r := Vector3(q[0], 0, q[1]).normalized()
		_staf(r * 7.4, r * 9.4 + Vector3(0, -0.5, 0), 0.55, 0.3, STRO_D, "rand")
	_staf(Vector3(3.6, 1.0, 1.0), Vector3(4.6, 3.8, 1.4), 0.55, 0.5, DISTEL_G, "distel")
	_bol(Vector3(4.7, 4.2, 1.5), Vector3(1.3, 1.1, 1.3), DISTEL_G, "distel", 0.3)
	_bol(Vector3(4.9, 5.6, 1.6), Vector3(1.6, 1.3, 1.6), DISTEL, "distel", 0.2)

# ------------------------------------------------------------------------------ gezicht, in pixels

## [dichtbij, ver]. D = ooglid: helemaal open gaan ze alleen als hij schrikt of iets hoort.
const OGEN := {
	0: [[".DDDD.", "DDDDDD", "XXXXXX", "XXXooX", "XXXooX", ".XXXX."], [".DDD.", "DDDDD", "XXXXX", "XXooX", "XXooX", ".XXX."]],
	9: [[".XXXX.", "XXXooX", "XXXooX", "XXXXXX", "XoXXXX", ".XXXX."], [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."]],
	-1: [["......", ".DDDD.", "DDDDDD", "XXXooX", "XXXXXX", ".XXXX."], [".....", ".DDD.", "DDDDD", "XXooX", "XXXXX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......", "......"], [".....", ".XXX.", "XX.XX", "X...X", ".....", "....."]],
	2: [["..DDDD", "DDDDDD", "DDDXXX", "DXXooX", "XXXXXX", ".XXXX."], ["DDD..", "DDDDD", "XXDDD", "XooXD", "XXXXX", ".XXX."]],      # verdrietig: de buitenkant hangt
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	4: [["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."], ["..XX..", ".XwwX.", "XwwwwX", "XwXXwX", "XwXXwX", ".XwwX.", "..XX.."]],
}

## Zoals _erop, maar in spiegelbeeld blijft het plaatje zelf hetzelfde: het licht komt altijd van rechts.
func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _kl() -> Dictionary:
	return {"X": Ogen.OOG, "o": Color.WHITE, "w": Color.WHITE, "D": (C["b"] as Color).darkened(0.16), "n": Color("#7A6068"), "m": Color("#8C6E74"), "M": MOND, "t": TONG, "p": Color("#F0B2AE")}

func _ogen(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var oog := int(p["oog"])
	if oog == 0 and str(p["naam"]) in ["kijk", "praatA", "wuifA", "wuifB", "wijs"]: oog = 9
	_oogpaar(img, z, o, spiegel, oog)

## Een verdrietig oog is niet symmetrisch: dat gaat wel mee in spiegelbeeld, met glans en al.
func _oogpaar(img: Image, z: Dictionary, o: Vector2i, spiegel: bool, oog: int) -> void:
	for q: Array in [["oog_ver", 1], ["oog", 0]]:
		if oog == 2: _erop(img, z, q[0], OGEN[2][q[1]], _kl(), o, spiegel)
		else: _rij(img, z, q[0], OGEN[oog][q[1]], _kl(), o, spiegel)

func _neusgaten(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void: _erop(img, z, "neus", ["n....n", "n....n"], _kl(), o, spiegel)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := _kl()
	if int(p["oog"]) == 1 or p.get("bol", 0): for w: String in ["wang", "wang_ver"]: _erop(img, z, w, [".pp.", "pppp"], K, o, spiegel)
	_ogen(img, z, o, spiegel)
	_neusgaten(img, z, o, spiegel)
	var schrik := int(p["oog"]) == 4
	var bek: Array = {1: ["m......m", ".mMMMMm.", "..tttt.."], 2: [".mmmmm.", "m.....m"], 3: [".MMMMMM.", "MMMMMMMM", "MMttttMM", ".MttttM."], 4: [".mm.", "mMMm", ".mm."]}.get(int(p["mond"]), ["mmmmmmm"])
	if schrik: bek = [".MMMM.", "MMMMMM", "MMttMM", ".MMMM."]
	_erop(img, z, "bek", bek, K, o, spiegel)
