# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## GEIT (Hup, Los, Klopt): eet alles op, ook bewijs. Mager en hoekig op dunne poten met knokige knieen, wit met een grijze vlek, een rechte en een scheve hoorn, een sikje.
## Ze kauwt altijd: haar onderkaak staat scheef, en er steekt een paardenbloem uit haar bek die meewipt.
##   kauwt (A en B)   haar kaak gaat heen en weer. Zet houding = "kauwt" en ze houdt niet op; het spel doet het ook uit zichzelf (het heet daar kwispel)
##   hap (A en B)     er steekt een halve sok uit haar bek: oker met blauw, die van de burgemeester
## Getekend met gladde vormen, zie kern/dier_rond.gd. Zo werkt het hier:
##   _stand()     waar heup, borst, kop en poten zijn in elke houding: hier verander je een houding
##   _lijf() _poot() _staart()   het lijf;  _kop() kop, oren, hoorns, kaak en sik;  _gezicht() ogen, neus en bek, in pixels
##   _kleed()     leeg: geit@cafe tekent daar haar schort
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet). De koe (koe.gd) bouwt hierop voort.

const HOEF := Color("#6B5C64")
const HOORN := Color("#D2BC98")
const HOORN_D := Color("#A98F70")
const VLEK := Color("#A7A5B8")
const STEEL := Color("#86B86E")
const BLOEM := Color("#F4CB4E")
const SOK := Color("#DDA63E")
const SOK_B := Color("#4F78B4")

var S := {}                        ## de stand van nu, zie _stand()
var _kassen := {}                  ## van voren en van achteren is ze anders gebouwd: allebei bewaren

func _init() -> void: groot = 0.94

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F3EEEA"), "d": Color("#C9C0CC"), "e": Color("#EDB7B0"), "l": Color("#FFFCF6"), "t": HOEF},
		"loop": [1.2, 0.40, 1.8],
		"staat": "twee",
		"plek": "geitwei",
		"eigen": {"kauwtA": {"kaak": -1}, "kauwtB": {}, "hapA": {"oor": "vooruit", "sok": 1, "kaak": -1}, "hapB": {"oog": 1, "oor": "perk", "sok": 2, "staart": "r"}},
		"ook": {"kauwt": "kauwtA", "kwispelA": "kauwtA", "kwispelB": "kauwtB"},
	}

# ------------------------------------------------------------------------------ houdingen

## Van achteren draait de kop een beetje van je weg: dan zie je allebei de oren en de hoorns. Die stand heet <houding>~.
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

## Een kant van een houding uitrekenen kost rekentijd. Dat gaat daarom vooraf, voor alles wat gevraagd wordt, op een paar kernen tegelijk; en wat dezelfde vorm heeft (knipperen
## verandert alleen de ogen) maar een keer. Het beeld blijft er op het beeldpunt gelijk bij. Ook luiaard.gd en beest.gd gebruiken dit.
var _gezien := {}

func _kijk(zicht: int) -> Dictionary:
	if _gezien.is_empty(): _gezien = vooruit(self)
	var k := sleutel(self, zicht)
	if not _gezien.has(k): _gezien[k] = super(zicht)
	return _gezien[k]

func kanten(_naam: String) -> Array: return [0, 1]

static func sleutel(d: Object, zicht: int) -> String: return "%d %d %d" % [zicht, d._vorm.map(func(w: Dictionary) -> Array: return w.values()).hash(), d._vlek.hash()]

static func vooruit(d: Object, kernen := 4) -> Dictionary:
	var a := OS.get_cmdline_user_args()                       # bak.gd krijgt ["dier", uit, id], dier_snel.gd [id, uit, houding ...]
	var namen: Array = d.houdingen() if a.size() > 0 and a[0] == "dier" else Array(a.slice(2)).filter(func(h: String) -> bool: return h in d.houdingen())
	var werk := {}
	for naam: String in namen:
		for zicht: int in d.kanten(naam):
			var e: Object = d.get_script().new()
			e.id = d.id
			e.geg = d.geg
			e.C = d.C
			e._gezien = {"": {}}                              # die rekent zelf niets vooruit
			e._bouw(naam + ("~" if zicht == 1 else ""))
			var k := sleutel(e, zicht)
			if not werk.has(k): werk[k] = [e, zicht]
	var sleutels := werk.keys()
	var uit: Array = []
	uit.resize(sleutels.size())
	if not sleutels.is_empty(): WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(func(i: int) -> void: uit[i] = werk[sleutels[i]][0]._kijk(werk[sleutels[i]][1]), sleutels.size(), kernen))
	var klaar := {"": {}}
	for i in sleutels.size(): klaar[sleutels[i]] = uit[i]
	return klaar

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
	var s := {"soort": "vier", "heup": Vector3(-6.4, 14.6, 0), "borst": Vector3(4.2, 14.6, 0), "rh": 3.2, "rb": 3.5, "kop": Vector3(10.0, 25.2, 0), "knik": 0.0, "scheef": 0.0,
		"draai": -0.30 if p["achter"] else 0.50, "poot": {}, "knie": {}, "staart": Vector3(-2.4, 4.6, {"l": -1.8, "r": 1.8}.get(p["staart"], 0.0))}
	var duw := Gasten.duwen(int(p["stap"]))
	for i in 4:
		var voor := i > 1
		var kant := -1.0 if i % 2 == 0 else 1.0
		var voet := Vector3((5.2 if voor else -7.6) + duw[i] * 3.0, 0.0, kant * 2.7)
		if int(duw[i]) > 0: voet.y = 1.2
		if p.get("zweef", 0) and i in [0, 3]: voet += Vector3(0.6, 2.0, 0)
		s["poot"][i] = voet
	s["kop"] += Vector3(hx * 0.7, hy * 0.6, 0)
	if p.get("zweef", 0): for k: String in ["heup", "borst"]: s[k].y += 0.6
	match naam:
		"kijk": s["scheef"] = 0.10; s["kop"] += Vector3(-0.2, 0.6, 0.4)
		"blijA": s["scheef"] = 0.08; s["knik"] = -0.08
		"blijB": s["scheef"] = -0.06; s["knik"] = -0.08
		"praatA": s["knik"] = -0.08
		"sip":
			s["kop"] = Vector3(11.6, 18.6, 0)
			s["knik"] = 0.36
			s["staart"] = Vector3(-2.6, -3.0, 0)
		"hap1", "hap2":
			var t := 0.0 if naam == "hap1" else 1.0
			s["kop"] = Vector3(12.2 + t * 0.6, 12.4 - t * 3.2, 0)
			s["knik"] = 0.36 + t * 0.10
			s["borst"].y -= 1.0 + t * 0.8
			s["poot"][2].x += 2.4
			s["poot"][3].x -= 0.6
		"hapB": s["scheef"] = 0.10; s["knik"] = -0.10; s["kop"].y += 0.6
		"schrikA", "schrikB":                    # stokstijf: alle vier haar poten recht opzij
			var a := naam == "schrikA"
			s["heup"] = Vector3(-6.0, 14.8, 0)
			s["borst"] = Vector3(4.0, 15.6, 0)
			s["kop"] = Vector3(8.0, 27.0 if a else 26.0, 0)
			s["knik"] = -0.16
			s["staart"] = Vector3(-1.6, 6.2, 0)
			s["stijf"] = true
			for i in 4: s["poot"][i] = Vector3(8.6 if i > 1 else -9.8, 0.0, (-1.0 if i % 2 == 0 else 1.0) * 4.6)
			if a: _til(s, 3.4)
	if p["lig"]: _slaap(s)
	elif naam in ["juichA", "juichB"]: _rechtop(s)
	elif p["zit"] or p.get("poot", 0): _zittend(s)
	if p["achter"] and s["soort"] == "vier": s["kop"] += Vector3(-1.4, -1.4, 0)
	return s

func _til(s: Dictionary, op: float) -> void:
	for k: String in ["heup", "borst", "kop"]: s[k].y += op
	for i: int in s["poot"]: s["poot"][i].y += op
	for i: int in s["knie"]: s["knie"][i].y += op

## Op haar billen, met haar voorpoten recht. Met `poot` wijst of zwaait ze.
func _zittend(s: Dictionary) -> void:
	s["soort"] = "zit"
	s["heup"] = Vector3(-4.8, 5.0, 0)
	s["borst"] = Vector3(0.4, 13.0, 0)
	s["rh"] = 4.2
	s["rb"] = 3.3
	s["kop"] = Vector3(4.8 + hx * 0.5, 24.0 + hy * 0.5, 0)
	s["staart"] = Vector3(-3.4, 1.0, 0.6)
	s["poot"] = {0: Vector3(1.4, 0, -6.0), 1: Vector3(1.0, 0, 6.4), 2: Vector3(5.4, 0, -1.7), 3: Vector3(5.4, 0, 1.7)}
	match int(p.get("poot", 0)):
		1:
			s["poot"][2] = Vector3(14.4, 16.0, -4.6)
			s["knie"][2] = Vector3(7.6, 12.0, -4.6)
			s["los"] = [2]
		2, 3:
			var een: bool = int(p["poot"]) == 2
			s["knie"][2] = Vector3(4.8, 13.0, -8.8)
			s["poot"][2] = Vector3(6.4, 20.6, -15.4) if een else Vector3(9.8, 18.0, -14.6)
			s["los"] = [2]
			s["kop"] += Vector3(-0.4, 0, 0.8)
			s["scheef"] = 0.08 if een else -0.02

## Op haar achterpoten, zoals een geit die bij de was kan: voorpoten in de lucht.
func _rechtop(s: Dictionary) -> void:
	var a: bool = p["naam"] == "juichA"
	s["soort"] = "op"
	s["heup"] = Vector3(-2.4, 9.6, 0)
	s["borst"] = Vector3(0.6, 18.0, 0)
	s["rh"] = 3.7
	s["rb"] = 3.7
	s["kop"] = Vector3(4.8, 26.8, 0)
	s["knik"] = -0.14
	s["staart"] = Vector3(-3.6, 3.4, 1.2 if a else -1.2)
	s["poot"] = {0: Vector3(0.2, 0, -3.0), 1: Vector3(-0.6, 0, 3.0), 2: Vector3(9.4, 25.0, -7.6), 3: Vector3(2.0, 22.4, 14.6)}
	s["knie"] = {2: Vector3(6.2, 17.4, -5.4), 3: Vector3(2.6, 15.8, 8.6)}
	s["los"] = [2, 3]
	if a: _til(s, 3.6); s["poot"][0] += Vector3(2.6, 0.6, 0); s["poot"][1] += Vector3(-2.2, -1.2, 0)
	else:
		s["poot"][2] = Vector3(11.0, 20.6, -7.0)
		s["poot"][3] = Vector3(3.6, 18.8, 15.0)

## Slapen: poten onder zich, haar kin op de grond.
func _slaap(s: Dictionary) -> void:
	var ad := 0.6 if p.get("adem", 0) else 0.0
	s["soort"] = "lig"
	s["heup"] = Vector3(-6.4, 4.8 + ad * 0.4, 0)
	s["borst"] = Vector3(2.4, 4.8 + ad * 0.4, 0)
	s["rh"] = 4.4 + ad
	s["rb"] = 4.2 + ad * 0.6
	s["kop"] = Vector3(8.6, 8.4 + ad * 0.3, 0.6)
	s["knik"] = 0.30
	s["scheef"] = 0.06
	s["staart"] = Vector3(-3.0, -1.2, 1.4)
	s["poot"] = {0: Vector3(-1.0, 0, -5.0), 1: Vector3(-0.4, 0, 5.4), 2: Vector3(7.0, 0, -4.4), 3: Vector3(9.0, 0, 6.4)}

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
	_bol((h + b) * 0.5 - op * 0.9, Vector3(5.2, 3.7, 3.9), k, "lijf", 2.0, Vector3(0, 0, atan2(langs.y, langs.x)))      # een klein buikje
	# hoekig: schouderbladen en heupen steken een beetje uit
	if soort in ["vier", "op"]:
		for kant: float in [-1.0, 1.0]:
			_bol(h + op * 2.5 - langs * 1.6 + Vector3(0, 0, kant * 2.0), Vector3(1.8, 1.5, 1.4), k, "lijf", 0.8)
			_bol(b + op * 2.6 + langs * 0.4 + Vector3(0, 0, kant * 1.6), Vector3(1.9, 1.7, 1.4), k, "lijf", 0.8)
	var n: Vector3 = (S["kop"] as Vector3) + Vector3(-1.6, -2.4, 0)
	_staf(b + langs * 0.6 + op * 0.8, n, 2.9, 2.2, k, "lijf", 1.8)
	if soort == "zit": for kant: float in [-1.0, 1.0]: _bol(Vector3(-2.2, 4.2, kant * 3.4), Vector3(4.6, 4.1, 2.1), k, "bil%d" % kant if kant > 0.0 else "lijf", 0.5)
	if soort == "lig": for kant: float in [-1.0, 1.0]: _bol(h + Vector3(1.6, -1.0, kant * 3.2), Vector3(4.6, 3.6, 2.4), k, "bil%d" % kant if kant > 0.0 else "lijf", 0.6)
	_vlekken(h, b, langs, op)
	_wijs("rug", (h + b) * 0.5 + op * 3.8)

## De grijze vlek: over haar rug en haar flank.
func _vlekken(h: Vector3, b: Vector3, langs: Vector3, op: Vector3) -> void:
	var m := h.lerp(b, 0.20) + op * 1.4 + Vector3(0, 0, 2.0)
	var t := Transform3D(Basis(langs, op, langs.cross(op)), m)
	_vlek.append([t.affine_inverse(), Vector3(4.0, 3.6, 4.4), VLEK, "lijf"])
	_vlek.append([t.translated_local(Vector3(2.8, 1.6, -1.6)).affine_inverse(), Vector3(2.6, 2.6, 3.2), VLEK, "lijf"])
	if S["soort"] in ["zit", "lig"]: _kleur(h + Vector3(0.4, 1.8, 4.6), Vector3(3.0, 2.2, 3.0), VLEK, "bil1")

## Een kort staartje, recht omhoog.
func _staart() -> void:
	_T = Transform3D.IDENTITY
	var h: Vector3 = S["heup"]
	var van := h + (Vector3(-3.0, 1.6, 0) if S["soort"] != "zit" else Vector3(-4.0, -1.0, 0))
	var naar: Vector3 = van + S["staart"]
	_staf(van, van.lerp(naar, 0.55), 1.4, 1.5, C["b"], "staart")
	_staf(van.lerp(naar, 0.55), naar, 1.5, 0.5, C["b"], "staart", 0.3)

func _poot(i: int) -> void:
	_T = Transform3D.IDENTITY
	var voor := i > 1
	var kant := -1.0 if i % 2 == 0 else 1.0
	var voet: Vector3 = S["poot"][i]
	var soort: String = S["soort"]
	var g := "poot%d" % i
	var van_: Vector3 = S["borst"] + Vector3(0.6, -1.4, kant * 2.3) if voor else S["heup"] + Vector3(-0.2, -1.4, kant * 2.3)
	var k: Color = C["b"]
	if i in S.get("los", []):                     # wijst, zwaait of juicht: de hoef voorop
		var knie: Vector3 = S["knie"][i]
		var r := (voet - knie).normalized()
		_staf(van_, knie, 1.6, 1.25, k, g)
		_staf(knie, voet, 1.2, 1.05, k, g, 0.3)
		_hoef(voet, r, g)
		return
	if soort == "lig":                            # gevouwen onder zich: je ziet een knie en een hoefje
		_staf(voet + Vector3(-4.6, 2.2, 0), voet + Vector3(0.2, 1.7, 0), 1.7, 1.4, k, g)
		_hoef(voet + Vector3(1.4, 1.3, 0), Vector3(1, 0, 0), g)
		return
	if soort == "zit" and not voor:
		_staf(voet + Vector3(-4.0, 1.8, 0), voet + Vector3(0, 1.5, 0), 1.6, 1.3, k, g)
		_hoef(voet + Vector3(1.2, 1.4, 0), Vector3(1, 0.1, 0), g)
		return
	var knie := van_.lerp(voet, 0.52) + (Vector3.ZERO if S.has("stijf") else Vector3(0.7 if voor else -1.3, 0, 0))
	if soort == "op": knie = van_.lerp(voet, 0.5) + Vector3(-1.4, 0, 0)
	var enkel := voet + Vector3(0, 2.0, 0)
	if not voor: _staf(van_ + Vector3(0.4, 0.6, 0), van_.lerp(knie, 0.6), 2.2, 1.4, k, g)       # een smalle dij
	_staf(van_, knie, 1.6, 1.05, k, g)
	_bol(knie, Vector3.ONE * 1.42, k, g, 0.3)     # knokige knie
	_staf(knie, enkel, 1.0, 0.95, k, g, 0.2)
	_hoef(voet + Vector3(0.2, 1.2, 0), Vector3(0.12, -1, 0), g)

## Een donker hoefje: `r` = de kant waar het heen wijst.
func _hoef(m: Vector3, r: Vector3, g: String) -> void:
	_staf(m - r * 0.7, m + r * 0.6, 1.15, 1.5, HOEF, g)
	_bol(m + r * 0.8, Vector3(1.6, 0.9, 1.5) if absf(r.y) > 0.8 else Vector3(1.2, 1.5, 1.4), HOEF, g, 0.2)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var k: Color = C["b"]
	var mond := int(p["mond"])
	var open: float = {1: 0.9, 3: 1.7}.get(mond, 0.0)
	var kaak := 0.0 if open > 0.0 or mond == 2 else 1.1 * float(p.get("kaak", 1))
	_bol(Vector3(0.0, 0.8, 0), Vector3(4.3, 4.5, 4.5), k, "kop")
	_staf(Vector3(1.6, -0.2, 0), Vector3(8.0, -3.0, 0), 3.7, 2.7, k, "kop", 1.4)               # het lange gezicht
	_bol(Vector3(8.6, -3.3, 0), Vector3(2.4, 2.4, 2.9), C["l"], "kop", 0.7)                      # haar neus
	_bol(Vector3(6.9, -5.4 - open, kaak), Vector3(3.0, 1.6, 2.2), C["l"], "kop", 0.8)             # de onderkaak, die kauwt
	if p.get("sok", 0): for kant: float in [-1.0, 1.0]: _bol(Vector3(5.6, -3.4, kant * 2.6), Vector3(2.4, 2.4, 1.6), k, "kop", 0.8)      # bolle wangen
	_kleur(Vector3(2.4, 2.4, 4.2), Vector3(3.4, 3.8, 3.2), VLEK, "kop")                          # ook om een oog een vlek
	var sik := Vector3(6.4, -6.6 - open, kaak * 0.9)
	_staf(sik, sik + Vector3(-0.6, -2.6, 0), 1.5, 1.3, VLEK.lerp(C["d"], 0.4), "sik")
	_staf(sik + Vector3(-0.6, -2.6, 0), sik + Vector3(-1.6, -6.0, kaak * -0.5), 1.3, 0.35, VLEK.lerp(C["d"], 0.4), "sik")
	_oren()
	_hoorns()
	if mond in [0, 3] and not p["achter"] and not p.get("sok", 0) and not p["lig"] and not str(p["naam"]) in ["hap1", "hap2"] and int(p["oog"]) != 4: _bloem(Vector3(9.4, -4.5 - open * 0.5, -2.0), kaak)
	_wijs("neus", Vector3(10.7, -2.4, 0))
	_wijs("bek", Vector3(10.2, -4.6 - open * 0.4, kaak * 0.7))
	_wijs("wang", Vector3(4.6, -2.6, 3.8))
	_wijs("oog_ver", Vector3(4.6, 1.5, -2.7))
	_wijs("oog", Vector3(4.4, 1.5, 3.2))

## Een paardenbloem uit haar mondhoek, aan de kant waar niets achter zit. Hij gaat op en neer als ze kauwt.
func _bloem(m: Vector3, kaak: float) -> void:
	var top := m + (Vector3(2.4, 0.2, -4.4) if kaak > 0.0 else Vector3(2.4, 2.6, -3.8))
	var mid := m.lerp(top, 0.5) + Vector3(0.2, -0.7, 0)
	_staf(m, mid, 0.42, 0.42, STEEL, "steel")
	_staf(mid, top, 0.42, 0.42, STEEL, "steel")
	_bol(top + Vector3(0.3, 0.3, -0.6), Vector3(1.5, 1.4, 1.5), BLOEM, "bloem")
	_kleur(top + Vector3(1.2, 1.0, 0.0), Vector3(0.8, 0.8, 0.8), BLOEM.darkened(0.12), "bloem")

## Smalle oren, recht opzij als het stuur van een fiets.
func _oren() -> void:
	var w: Array = {"perk": [0.30, 0.10, 5.0], "hang": [-0.62, -0.55, 4.8], "vooruit": [0.05, 0.45, 4.8]}.get(p["oor"], [-0.20, 0.0, 5.2])      # [omhoog, naar voren, lengte]
	if p["lig"]: w = [-0.10, -0.75, 4.6]
	for kant: float in [-1.0, 1.0]:
		var langs := Vector3(w[1] - 0.12, w[0], kant).normalized()
		var voet := Vector3(-0.8, 2.2, kant * 3.6)
		var g := "oor%d" % kant
		var kleur: Color = VLEK if kant > 0.0 else C["b"]
		var dwars := langs.cross(_T.basis.inverse() * (Vector3(-1, 1, 1) if p["achter"] else Vector3(1, 1, 1)))      # met de platte kant naar wie kijkt
		_blad(voet + langs * w[2] * 0.86, langs, dwars, Vector3(w[2], 2.1, 0.9), kleur, g)
		if not p["achter"]:
			var b := _vlak(langs, dwars)
			var plat := b.z if (b.z.x + b.z.z) > 0.0 else -b.z
			_vlek.append([(_T * Transform3D(b, voet + langs * w[2] * 0.95 + plat * 0.9)).affine_inverse(), Vector3(w[2] * 0.66, 1.15, 1.5), C["e"], g])

## Een rechte hoorn, en een scheve: die knikt halverwege opzij.
func _hoorns() -> void:
	_hoorn([Vector3(0.0, 4.2, -1.9), Vector3(-0.6, 8.2, -2.6), Vector3(-1.6, 12.4, -3.0)], "hoorn-1")
	_hoorn([Vector3(0.0, 4.2, 1.9), Vector3(-0.2, 7.4, 3.0), Vector3(0.4, 8.6, 6.4), Vector3(0.6, 11.4, 7.8)], "hoorn1")

func _hoorn(l: Array, g: String) -> void:
	var n := l.size() - 1
	for i in n:
		var ra := lerpf(1.65, 0.45, float(i) / n)
		var rb := lerpf(1.65, 0.45, float(i + 1) / n)
		_staf(l[i], l[i + 1], ra, rb, HOORN, g, 0.4)
	for i in n:                                     # ringen
		var r := ((l[i + 1] as Vector3) - (l[i] as Vector3)).normalized()
		for f: float in ([0.15, 0.62] if n == 2 else [0.2, 0.75]):
			if i == n - 1 and f > 0.6: continue
			_vlek.append([(_T * Transform3D(_vlak(r, Vector3(0, 0, 1) if absf(r.z) < 0.8 else Vector3(0, 1, 0)), (l[i] as Vector3).lerp(l[i + 1], f))).affine_inverse(), Vector3(0.5, 4, 4), HOORN_D, g])

# ------------------------------------------------------------------------------ gezicht, in pixels

## [dichtbij, ver]. Een ooglid dat nooit helemaal opengaat: ze is nergens van onder de indruk.
const OGEN := {
	0: [[".dddd.", "dddddd", "XXXXXX", "XXXooX", "XXXooX", "XXXXXX", ".XXXX."], [".ddd.", "ddddd", "XXXXX", "XXooX", "XXooX", "XXXXX", ".XXX."]],
	3: [["......", "......", "......", "X....X", "XX..XX", ".XXXX."], [".....", ".....", ".....", "X...X", "XX.XX", ".XXX."]],
	2: [["ddd...", "dddddd", "XXXddd", "XXXooX", "XXXXXX", ".XXXX."], ["..ddd", "ddddd", "dddXX", "XXooX", "XXXXX", ".XXX."]],
	1: [["......", ".XXXX.", "XX..XX", "X....X", "......"], [".....", ".XXX.", "XX.XX", "X...X", "....."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_ogen(img, z, o, spiegel)
	var K := {"N": Color("#D79C98"), "n": Color("#8E6468"), "m": Color("#8C6E74"), "M": MOND, "t": TONG, "p": Color("#F3B7B0")}
	if int(p["oog"]) == 1 or int(p["mond"]) == 1: _erop(img, z, "wang", [".pp.", "pppp"], K, o, spiegel)
	_erop(img, z, "neus", ["NNNNN", ".nNn.", "..N.."], K, o, spiegel)
	var schrik := int(p["oog"]) == 4
	var bek: Array = {1: ["m....m", ".MMMM.", "..tt.."], 2: [".mmm.", "m...m"], 3: [".MMMM.", ".MMMM.", "..tt.."]}.get(int(p["mond"]), ["m....", ".mmmm"] if int(p.get("kaak", 1)) > 0 else ["....m", "mmmm."])
	if schrik: bek = [".MM.", "MMMM", "MttM", ".MM."]
	_erop(img, z, "bek", bek, K, o, spiegel)
	if p.get("sok", 0): _sok(img, z, o, spiegel, int(p["sok"]))

func _ogen(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	oogkaart = OGEN
	_ogen_erop(img, z, o, spiegel)

## Een halve sok: de teen hangt uit haar bek.
func _sok(img: Image, z: Dictionary, o: Vector2i, spiegel: bool, stand: int) -> void:
	var K := {"g": SOK, "G": SOK.darkened(0.14), "b": SOK_B, "B": SOK_B.darkened(0.14), "k": SOK.darkened(0.42)}
	var rijen: Array = [".kbbbBk...", ".kgggGk...", ".kgggGk...", ".kbbbBk...", ".kgggGk...", ".kgggGk...", ".kbbbBk...", ".kgggGkk..", ".kggggGGk.", ".kgggggbBk", ".kkgggbbBk", "...kkkkkk."]
	if stand == 2: rijen = ["..kbbbBk..", "..kgggGk..", ".kgggGk...", ".kbbbBk...", ".kgggGk...", "kgggGk....", "kbbbBk....", "kgggGkkk..", "kggggGGbk.", ".kgggbbbBk", "..kkgbbBk.", "....kkkk.."]
	_erop(img, z, "bek", rijen, K, o, spiegel, Vector2i(1, 6), true)
