# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/vos_glad.gd"
## HET VOSJE DAT DE WIND IS (Los, lente): heel klein, een kind nog. Hetzelfde oranje als Vos, maar met een grote ronde kop, oren waar hij nog in moet groeien, bolle witte wangen, korte pootjes, en een
## sjaal die veel te lang is: die sleept achter hem aan, en wappert als hij blaast.
##   blaast (A, M en B)      A hij zuigt zijn longen vol, M zijn wangen zijn zo bol als ze kunnen, B hij blaast: wangen bol, lijf naar achteren, en een wolkje lucht.
##                           Met doe("blaast") is het eerst A, dan M, en dan blijft het B
##   zitblaast (A, M en B)   hetzelfde, maar zittend: onder het bordje op de molen
##   poten (+ _praatA _praatB _knipper)    hij zit, en kijkt naar zijn eigen twee poten: "Dat ben ik."
##   kijkop (+ _praatA _praatB _knipper)   hij zit, en kijkt omhoog naar het bord boven zijn kop
## Van Vos (kern/gast/vos_glad.gd) komen de motor, de staart en de pootjes die iets doen; de rest is van hemzelf. Maten zoals daar.

const Geit := preload("res://kern/dieren/geit.gd")

const SJAAL := Color("#6FB4DC")
const SJAAL_L := Color("#EFF8FD")
const LUCHT := Color("#F2FAFF")

var _gezien := {}

func _init() -> void: groot = 0.645

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#EC8752"), "d": Color("#CF6D3E"), "e": Color("#7E4D3C"), "l": Color("#FFF4E8")},      # die van Vos (gast/vos.gd)
		"loop": [1.1, 0.24, 2.0],
		"staat": "twee",
		"plek": "lentewei",
		"eigen": {"blaastA": {}, "blaastM": {}, "blaastB": {}, "zitblaastA": {}, "zitblaastM": {}, "zitblaastB": {},
			"poten": {}, "poten_knipper": {}, "poten_praatA": {}, "poten_praatB": {}, "kijkop": {}, "kijkop_knipper": {}, "kijkop_praatA": {}, "kijkop_praatB": {}},
		"ook": {"blaast": "blaastB", "zitblaast": "zitblaastB"},
	}

func houding(naam: String) -> Dictionary:
	var stam := naam.get_slice("_", 0)
	if stam in ["poten", "kijkop"]:
		return super("zit").merged({"naam": naam, "blik": stam, "oog": 3 if naam.ends_with("knipper") else 5 if stam == "poten" else 6, "mond": 3 if naam.ends_with("praatA") else 0, "oor": "vooruit" if stam == "poten" else "perk", "staart": "mid"}, true)
	if not naam.contains("blaast"): return super(naam).merged({"naam": naam, "adem_": 0}, true)
	var deel := naam.right(1)
	var q: Dictionary = super("zit" if naam.begins_with("zit") else "rust")
	q.merge({"naam": naam, "blaas": {"A": 1, "M": 2, "B": 3}[deel], "oog": {"A": 0, "M": 3, "B": 1}[deel], "mond": 0, "oor": {"A": "perk", "M": "vooruit", "B": "wind"}[deel], "staart": "mid"}, true)
	return q

## Van achteren heet een houding hier ook <houding>~: zo kan geit.gd alles vooraf op een paar kernen tegelijk uitrekenen.
func _bouw(naam: String) -> Dictionary:
	if naam.ends_with("~"): _achter = true
	return super(naam.trim_suffix("~"))

func kanten(_naam: String) -> Array: return [0, 1]

func _kijk(zicht: int) -> Dictionary:
	if _gezien.is_empty(): _gezien = Geit.vooruit(self)
	var k := Geit.sleutel(self, zicht)
	if not _gezien.has(k): _gezien[k] = super(zicht)
	return _gezien[k]

## Hoe bol zijn wangen zijn: 0 gewoon (dat is al bol), 1 zo bol als het kan.
func _bol_() -> float: return [0.0, 0.45, 1.0, 0.85][int(p.get("blaas", 0))]
func _leun() -> float: return [0.0, 0.16, 0.34, 0.26][int(p.get("blaas", 0))]

# ------------------------------------------------------------------------------ het lijf

func _pootje(a: Vector3, voet: Vector3, g: String, dik := 1.8) -> void:
	_T = Transform3D.IDENTITY
	var m := a.lerp(voet, 0.45)
	_staf(a, m, dik, 1.65, C["b"], g)
	_staf(m, voet + Vector3(0, 1.3, 0), 1.65, 1.5, C["e"], g, 0.3)
	_bol(voet + Vector3(0.7, 1.15, 0), Vector3(2.2, 1.3, 1.75), C["e"], g, 0.4)

## Zijn kop is groot voor zijn lijf: wijzen, zwaaien en juichen gaan dus verder opzij dan bij Vos.
func _arm(s: Vector3, wat: int, kant: float, g: String) -> void:
	var w: Array = {1: [[4.0, -0.6, 3.0], [9.6, 1.4, 5.6]], 2: [[0.8, 0.0, 4.6], [0.6, 7.4, 11.4]], 3: [[1.0, 0.0, 4.6], [3.4, 5.4, 11.4]],
		4: [[0.4, 0.8, 4.6], [-0.4, 6.6, 11.6]], 5: [[0.6, -0.2, 4.8], [0.8, 3.0, 11.8]]}[wat]
	var e := s + Vector3(w[0][0], w[0][1], w[0][2] * kant)
	var h := s + Vector3(w[1][0], w[1][1], w[1][2] * kant)
	_T = Transform3D.IDENTITY
	_staf(s, e, 1.75, 1.6, C["b"], g)
	_staf(e, e.lerp(h, 0.35), 1.6, 1.5, C["b"], g)
	_staf(e.lerp(h, 0.35), h, 1.55, 1.6, C["e"], g)
	_bol(h, Vector3.ONE * 1.9, C["e"], g, 0.4)

func _op_vier() -> void:
	var hop := float(p.get("hop", 0))
	var schrik := int(p["oog"]) == 4
	var laag: bool = p["staart"] == "laag"
	var hy_ := float(hy)
	var y := 7.0 + hop + (0.5 if p.get("zweef", 0) else 0.0) - (0.5 if laag else 0.0)
	var leun := _leun()
	_lijf = _stelsel(Vector3(-1.2 - leun * 4.0, y, 0), (-0.18 if schrik else 0.0) - leun)
	_T = _lijf
	_staf(Vector3(-3.4, 0.1, 0), Vector3(2.8, 0.6, 0), 3.5, 3.5, C["b"], "lijf")
	_bol(Vector3(3.4, 0.9, 0), Vector3(3.0, 3.9, 3.6), C["b"], "lijf", 1.6)
	_kleur(Vector3(6.0, -0.8, 0), Vector3(3.2, 4.8, 2.9), C["l"], "lijf")
	_wijs("rug", Vector3(-2.0, 3.6, 0))
	var duw := Deel.duwen(int(p["stap"]))
	for i in 4:
		var voor := i >= 2
		var kant := -1.0 if i % 2 == 0 else 1.0
		var a: Vector3 = _lijf * Vector3(3.2 if voor else -3.2, -0.8, kant * 2.1)
		var voet := Vector3((3.0 if voor else -4.8) + float(duw[i]) * 2.4, hop * 0.6, kant * (2.5 + (1.0 if schrik else 0.0)))
		if int(duw[i]) > 0: voet.y += 0.9
		elif p.get("zweef", 0) and i in [0, 3]: voet.y += 1.2
		if schrik and voor: voet.y += 1.2
		if leun > 0.0: voet.x += 1.2 if voor else -1.0                # schrap
		_pootje(a, voet, "poot%d" % i, 1.8 if voor else 2.2)
	var tz: float = {"l": -2.4, "r": 2.4}.get(p["staart"], 0.0)
	var s: Vector3 = _lijf * Vector3(-5.6, 1.0, 0)
	if laag: _pluim([s, s + Vector3(-2.4, -1.6, 0.8), s + Vector3(-3.6, -3.6, 3.0), s + Vector3(-2.4, -5.0, 6.6)], 0.78)
	elif schrik: _pluim([s, s + Vector3(-1.8, 3.2, 0), s + Vector3(-2.4, 7.2, 0), s + Vector3(-1.8, 11.4, 0)], 1.0)
	else: _pluim([s, s + Vector3(-2.6, 0.2, tz * 0.2), s + Vector3(-5.0, 3.0, tz * 0.7), s + Vector3(-5.8, 7.8, tz * 1.3)], 0.84)
	var kop := Vector3(5.6 + hx * 0.6, 8.0 + hy_ * (0.9 if hy_ < 0.0 else 0.5), 0)
	if hy_ < -3.0: kop = Vector3(8.6 + hx * 0.3, 4.6 + (hy_ + 4.0) * 0.5, 0)
	if p.has("achter"): kop += Vector3(-1.4, -1.4, 0)
	_T = _lijf
	_staf(Vector3(3.4, 2.0, 0), kop + Vector3(-1.2, -2.4, 0), 3.0, 2.9, C["b"], "lijf", 1.4)
	_kop(_lijf * _stelsel(kop, (0.18 if schrik else 0.0) + leun * 0.7 + maxf(0.0, -hy_ - 2.0) * 0.06, _draai(), _scheef()))
	_sjaal(_lijf * Vector3(3.9, 3.9, 0), _lijf.basis * Vector3(0.45, 1, 0))

func _scheef() -> float: return {"kijk": 0.18, "blijA": 0.12, "blijB": -0.10}.get(str(p["naam"]).trim_suffix("~"), 0.0)

func _zittend() -> void:
	var sip := int(p["mond"]) == 2
	var leun := _leun()
	_lijf = _stelsel(Vector3(-3.0, 3.4, 0), -1.14 - leun * 0.8)
	_T = _lijf
	_staf(Vector3(0, 0, 0), Vector3(7.0, 0.4, 0), 4.0, 3.3, C["b"], "lijf")
	_kleur(Vector3(6.6, -3.0, 0), Vector3(5.0, 3.0, 2.6), C["l"], "lijf")
	_wijs("rug", Vector3(3.0, 3.6, 0))
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var g := "bil%d" % kant
		_bol(Vector3(-1.8, 3.2, kant * 3.2), Vector3(3.5, 3.2, 2.1), C["b"], g)
		_bol(Vector3(2.2, 1.15, kant * 4.2), Vector3(2.4, 1.25, 1.6), C["e"], g)
	var s: Vector3 = _lijf * Vector3(6.0, -0.6, 0)
	var arm := int(p.get("poot", 0))
	var blik := str(p.get("blik", ""))
	if blik == "poten":                                  # allebei zijn poten voor zijn neus
		for kant: float in [-1.0, 1.0]:
			var q := s + Vector3(0.6, 0.0, kant * 2.2)
			var h := s + Vector3(7.8, -0.6, kant * 3.0)
			_T = Transform3D.IDENTITY
			_staf(q, q.lerp(h, 0.5) + Vector3(0, -1.4, kant * 0.8), 1.7, 1.55, C["b"], "poot%d" % (3 if kant > 0.0 else 2))
			_staf(q.lerp(h, 0.5) + Vector3(0, -1.4, kant * 0.8), h, 1.55, 1.6, C["e"], "poot%d" % (3 if kant > 0.0 else 2))
			_bol(h, Vector3(1.9, 2.0, 1.9), C["e"], "poot%d" % (3 if kant > 0.0 else 2), 0.4)
	else: _pootje(s + Vector3(0.4, -0.6, 2.0), Vector3(s.x + 1.8, 0, 2.0), "poot3", 1.6)
	if blik == "poten": pass
	elif arm == 0: _pootje(s + Vector3(0.4, -0.6, -2.0), Vector3(s.x + 1.8, 0, -2.0), "poot2", 1.6)
	else: _arm(s + Vector3(0.4, 0.2, -2.2), arm, -1.0, "poot2")
	_pluim([Vector3(-5.6, 2.2, 0.8), Vector3(-8.2, 2.6, 4.0), Vector3(-6.2, 2.8, 8.0), Vector3(-0.8, 2.6, 9.4)], 0.80)
	var kop := s + Vector3(1.0 + hx * 0.5 - leun * 2.0, 6.6 + hy * 0.4 - (1.2 if sip else 0.0), 0) + (Vector3(-1.2, -0.8, 0) if p.has("achter") else Vector3.ZERO)
	_T = Transform3D.IDENTITY
	_staf(s + Vector3(-0.6, 0.6, 0), kop + Vector3(-0.8, -1.8, 0), 3.1, 2.9, C["b"], "lijf", 1.4)
	if blik == "kijkop": kop += Vector3(-0.8, 0.6, 0)
	elif blik == "poten": kop += Vector3(-0.2, 0.6 + (0.3 if int(p["mond"]) == 3 else 0.0), 0)
	_kop(_stelsel(kop, (0.16 if sip else 0.0) - leun * 0.4 + {"kijkop": -0.42, "poten": 0.10}.get(blik, 0.0), _draai(), 0.08 if arm > 1 else 0.06 if blik == "poten" else 0.0))
	_sjaal(s + Vector3(0.0, 2.6, 0), Vector3(0.12, 1, 0))

func _rechtop() -> void:
	var hop := float(p.get("hop", 0))
	_lijf = _stelsel(Vector3(-1.4, 5.6 + hop, 0), -1.42)
	_T = _lijf
	_staf(Vector3(0, 0, 0), Vector3(6.6, 0.2, 0), 3.8, 3.3, C["b"], "lijf")
	_kleur(Vector3(4.4, -3.2, 0), Vector3(6.4, 2.9, 2.6), C["l"], "lijf")
	_wijs("rug", Vector3(3.0, 3.6, 0))
	for kant: float in [-1.0, 1.0]:
		var voet := Vector3((1.6 if kant < 0.0 else -1.6) if hop > 0.0 else -0.2, hop * (0.9 if kant < 0.0 else 0.6), kant * 3.0)
		_pootje(_lijf * Vector3(0.0, -0.4, kant * 2.0), voet, "poot%d" % kant, 2.3)
	var s: Vector3 = _lijf * Vector3(6.0, 0, 0)
	for kant: float in [-1.0, 1.0]: _arm(s + Vector3(0.4, 0.2, kant * 2.5), int(p.get("poot", 4)), kant, "arm%d" % kant)
	var tz: float = {"l": -1.6, "r": 1.6}.get(p["staart"], 0.0)
	var a: Vector3 = _lijf * Vector3(-1.2, 2.2, 0)
	_pluim([a, a + Vector3(-3.4, 0.4, tz * 0.3), a + Vector3(-5.8, 3.4, tz), a + Vector3(-6.0, 8.0, tz * 1.6)], 0.84)
	var kop := s + Vector3(0.8, 6.4 + hy * 0.4, 0) + (Vector3(-1.0, -0.6, 0) if p.has("achter") else Vector3.ZERO)
	_T = Transform3D.IDENTITY
	_staf(s, kop + Vector3(-0.6, -1.8, 0), 3.1, 2.9, C["b"], "lijf", 1.4)
	_kop(_stelsel(kop, -0.10, _draai()))
	_sjaal(s + Vector3(0.0, 2.4, 0), Vector3(0.06, 1, 0))

func _opgerold() -> void:
	var adem := 0.5 if p.get("adem", 0) else 0.0
	_lijf = _stelsel(Vector3(-2.2, 3.5, -0.4), 0.10)
	_T = _lijf
	_bol(Vector3(-0.8, adem * 0.5, 0), Vector3(5.6, 3.8 + adem, 4.6), C["b"], "lijf")
	_wijs("rug", Vector3(-1.6, 3.8, 0))
	_T = Transform3D.IDENTITY
	_bol(Vector3(-3.4, 2.9, 3.2), Vector3(3.2, 2.9, 2.1), C["b"], "bil")
	_pluim([Vector3(-7.0, 2.2, 1.2), Vector3(-7.4, 2.4, 5.8), Vector3(-2.6, 2.6, 8.6), Vector3(4.2, 2.4, 8.8)], 0.84)
	_kop(_stelsel(Vector3(4.6 if not p.has("achter") else 3.4, 5.2 + adem * 0.3, 0.4), 0.12, _draai(), 0.08))
	_sjaal(Vector3(1.2, 3.6, 0.2), Vector3(0.9, 0.7, 0))

func _kleed(_t: Transform3D, _nek: Vector3, _helling: float) -> void: pass

# ------------------------------------------------------------------------------ de sjaal

## Een paar slagen om zijn nek, en twee einden. Die zijn veel te lang: het ene hangt voor hem op de grond, het andere sleept achter hem aan. Blaast hij, dan wapperen ze.
func _sjaal(m: Vector3, op: Vector3) -> void:
	_T = Transform3D(_vlak(op, Vector3(0, 0, 1)) * Basis(Vector3.BACK, -PI * 0.5), m)
	_bus(Vector3(0, 0.3, 0), 1.35, 4.3, 3.9, SJAAL, "sjaal", 1.1)
	_kleur(Vector3(0, 1.0, 0), Vector3(9, 0.5, 9), SJAAL_L, "sjaal")
	_T = Transform3D.IDENTITY
	var naam := str(p["naam"]).trim_suffix("~")
	var hop := float(p.get("hop", 0))
	var wind := int(p.get("blaas", 0))
	var v := m + Vector3(3.2, -0.8, 2.6)
	var a := m + Vector3(-2.6, 0.2, 2.8)
	var k: float = {"loopA": 1.0, "loopB": -1.0, "blijA": 1.0, "blijB": -1.0, "juichA": 1.0, "juichB": -1.0, "schrikA": 1.0}.get(naam, 0.0)
	if wind >= 2:                                      # alles waait naar achteren
		var z := 1.0 if wind == 3 else -1.0
		_eind([v, v + Vector3(-1.0, -2.6, 3.4), v + Vector3(-6.0, -2.4 + z * 0.6, 5.2), v + Vector3(-11.0, -1.0 - z, 5.0), v + Vector3(-15.0, -0.4 + z * 1.4, 5.8)])
		_eind([a, a + Vector3(-4.0, 1.0 + z * 0.8, 1.6), a + Vector3(-8.6, 1.4 - z * 1.2, 1.4), a + Vector3(-13.6, 2.6 + z * 1.2, 1.8), a + Vector3(-18.6, 2.4 - z * 1.0, 2.0)])
		return
	if naam.begins_with("loop") or naam.begins_with("schrik"):
		_eind([v, v + Vector3(-0.6, -2.6, 2.4), v + Vector3(-3.4, -4.4 + k * 0.6, 4.2), v + Vector3(-7.6, -5.0 - k * 0.6, 4.6)])
		_eind([a, a + Vector3(-3.8, 0.4 + k * 0.5, 2.0), a + Vector3(-8.2, -1.4 - k * 0.9, 2.6), a + Vector3(-12.6, -2.2 + k * 1.1, 2.4), a + Vector3(-16.6, -3.6 - k * 0.6, 2.8)])
		return
	var grond := 1.25 + hop * 0.5
	if p["stand"] == "lig":
		_eind([a + Vector3(0, -0.4, 0), a + Vector3(-3.0, 0.2, 3.4), Vector3(-7.4, grond, 9.6), Vector3(-12.6, grond, 9.4), Vector3(-16.6, grond, 6.4)])
		return
	_eind([v, Vector3(v.x + 1.2, (v.y + grond) * 0.52, v.z + 1.4), Vector3(v.x + 1.4, grond, v.z + 2.6), Vector3(v.x - 0.6, grond, v.z + 6.4 + k * 0.6)])
	_eind([a, a + Vector3(-3.4, -1.0, 2.2), Vector3(a.x - 6.6, grond + 1.4, a.z + 3.0), Vector3(a.x - 10.8, grond, a.z + 2.4 + k * 0.8), Vector3(a.x - 15.4, grond, a.z + 0.4 - k * 0.8)])

## Een eind van de sjaal langs een paar punten: om en om blauw en wit, met franje.
func _eind(l: Array) -> void:
	var n := l.size() - 1
	var g := "eind%d" % _vorm.size()
	var was: Vector3 = l[0]
	var deel := n * 4
	for i in deel:
		var t := (i + 1.0) / deel * n
		var a := mini(int(t), n - 1)
		var w := (l[a] as Vector3).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], t - a)
		w.y = maxf(w.y, 1.2)
		_staf(was, w, 1.3, 1.3, SJAAL if (i / 2) % 2 == 0 else SJAAL_L, g, 0.3)
		was = w
	var r := (was - (l[n - 1] as Vector3)).normalized()
	for z: float in [-0.8, 0.8]: _staf(was, was + r * 2.0 + Vector3(0, 0, z), 0.55, 0.4, SJAAL.darkened(0.12), g)

# ------------------------------------------------------------------------------ de kop

func _kop(t: Transform3D) -> void:
	_T = t
	var bol := _bol_()
	var licht: Color = C["l"]
	_bol(Vector3(-0.2, 1.8, 0), Vector3(5.7, 5.5, 6.6), C["b"], "kop")
	# een kort snuitje, en wangen waar je in zou willen knijpen
	_staf(Vector3(3.0, 0.2, 0), Vector3(7.0, -0.5, 0), 3.0, 1.5, C["b"], "kop", 1.2)
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(2.4 + bol * 0.8, -1.6, kant * (4.3 + bol * 1.1)), Vector3(3.2 + bol * 1.1, 3.0 + bol * 1.3, 2.9 + bol * 1.5), licht, "kop", 1.0)
		_staf(Vector3(0.8, -1.0, kant * 5.4), Vector3(-0.6, -2.2, kant * 8.4), 1.9, 0.4, licht, "kop", 1.0)
	if int(p["mond"]) in [1, 3]: _staf(Vector3(3.4, -2.2, 0), Vector3(6.0, -3.0 - (0.5 if p["mond"] == 3 else 0.0), 0), 1.6, 1.0, licht, "kop", 0.4)
	_kleur(Vector3(6.4, -2.2, 0), Vector3(4.2, 2.1, 3.4), licht, "kop")
	_oren()
	for q: Array in [[0.0, 0.4, 0.4], [0.6, -1.6, -0.5]]: _staf(Vector3(0.8, 6.4, q[1]), Vector3(2.4 + q[0], 8.4, q[1] + q[2] * 2.0), 1.0, 0.25, C["b"], "kop", 0.6)      # een plukje
	_wijs("neus", Vector3(7.9, 0.3, 0))
	_wijs("bek", Vector3(7.3, -1.7, 0))
	_wijs("wang", Vector3(5.0 + bol, -1.2, 4.9 + bol))
	_wijs("wang_ver", Vector3(5.0 + bol, -1.2, -4.9 - bol))
	_wijs("oog_ver", Vector3(5.1, 2.3, -3.2))
	_wijs("oog", Vector3(4.9, 2.3, 3.6))
	if int(p.get("blaas", 0)) == 3 and not p.has("achter"): _wolkje(t)

## Het wolkje lucht dat hij wegblaast: recht opzij, groter naarmate het verder weg is, met een krul eraan.
func _wolkje(t: Transform3D) -> void:
	_T = Transform3D(Basis(Vector3.UP, PI * 0.25), t * Vector3(7.6, -1.9, 0))      # x is nu naar rechts op het beeld
	for q: Array in [[4.6, 0.2, 1.1], [7.6, 0.9, 1.5]]: _bol(Vector3(q[0], q[1], 0), Vector3.ONE * float(q[2]), LUCHT, "pufje%d" % int(q[0]), 0.0)
	for q: Array in [[13.0, 0.8, 2.6], [16.6, 2.6, 3.0], [17.0, -1.0, 2.5], [20.6, 1.0, 2.7]]: _bol(Vector3(q[0], q[1], 0), Vector3.ONE * float(q[2]), LUCHT, "wolk", 1.0)
	var was := Vector3(22.6, 3.0, 0)
	for i in 7:
		var a := -0.5 + i * 0.62
		var nu := Vector3(25.2 + cos(a) * (2.6 - i * 0.18), 3.4 + sin(a) * (2.6 - i * 0.18), 0)
		if i > 0: _staf(was, nu, 0.62, 0.62, LUCHT, "krul")
		was = nu
	_T = Transform3D.IDENTITY

## Grote oren: daar moet hij nog in groeien.
func _oren() -> void:
	var w: Array = {"perk": [Vector3(-1.2, 15.4, 7.4), 4.0], "vooruit": [Vector3(0.6, 14.6, 7.4), 4.0], "hang": [Vector3(-4.0, 6.4, 12.6), 3.5], "schrik": [Vector3(-1.0, 16.4, 6.4), 4.0], "wind": [Vector3(-6.4, 12.8, 9.4), 3.8]}.get(p["oor"], [Vector3(-1.6, 14.4, 8.2), 4.0])
	if p["stand"] == "lig": w = [Vector3(-7.4, 9.0, 8.4), 3.6]      # slapend liggen ze in zijn nek
	for kant: float in [-1.0, 1.0]:
		var hang: bool = p["oor"] == "hang" and p["stand"] != "lig"
		var voet := Vector3(-0.6, 4.6, kant * 3.9) if not hang else Vector3(-1.2, 4.2, kant * 4.6)
		var top := Vector3(w[0].x, w[0].y, w[0].z * kant)
		if hy < -3 and p["stand"] == "vier": top.x -= 3.4
		var g := "oor%d" % kant
		_staf(voet, top, w[1], 0.5, C["b"], g)
		var r := (top - voet).normalized()
		var as_ := _vlak(r, Vector3(0, 0, 1) if absf(r.z) < 0.75 else Vector3(0, 1, 0))
		_vlek.append([(_T * Transform3D(as_, top)).affine_inverse(), Vector3(voet.distance_to(top) * 0.40, 9, 9), C["e"], g])
		_vlek.append([(_T * Transform3D(as_, voet.lerp(top, 0.34) + Vector3(3.2, 0, 0))).affine_inverse(), Vector3(3.5, 1.8, 2.4), C["l"], g])

# ------------------------------------------------------------------------------ gezicht, in pixels

## [dichtbij, ver]: even groot als die van Vos, en dat is op zo'n kopje heel groot
const KIJKERS := {
	0: [[".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."], [".XX.", "XXoX", "XXoX", "XXXX", "XoXX", ".XX."]],
	1: [[".....", ".XXX.", "XX.XX", "X...X", "....."], ["....", ".XX.", "XXXX", "X..X", "...."]],
	3: [[".....", ".....", ".....", "X...X", "XX.XX", ".XXX."], ["....", "....", "....", "X..X", "XXXX", ".XX."]],
	5: [["hhhhh", ".XXX.", "XXXXX", "XXooX", "XXooX", ".XXX."], ["hhhh", ".XX.", "XXXX", "XXoX", "XXoX", ".XX."]],      # hij kijkt naar beneden
	6: [[".XoX.", "XXooX", "XXXXX", "XXXXX", "XXoXX", ".XXX."], [".Xo.", "XXoX", "XXXX", "XXXX", "XoXX", ".XX."]],      # en hier omhoog
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	oogkaart = KIJKERS
	_ogen_erop(img, z, o, spiegel)
	var K := {"N": Color("#5E463E"), "n": Color("#9A7F74"), "l": Color("#8A6456"), "m": MOND, "t": TONG, "p": Color("#F7B3A6"), "b": (C["d"] as Color).darkened(0.38)}
	if int(p["oog"]) == 2:
		_erop(img, z, "oog", ["..bb", "bb.."], K, o, spiegel, Vector2i(0, -4))
		_erop(img, z, "oog_ver", ["bb..", "..bb"], K, o, spiegel, Vector2i(0, -4))
	for naam: String in ["wang", "wang_ver"]: _erop(img, z, naam, ["ppp", "ppp"] if int(p.get("blaas", 0)) == 0 else [".ppp.", "ppppp", ".ppp."], K, o, spiegel)
	var blaas := int(p.get("blaas", 0))
	var bek: Array = {1: ["m..m", "mttm", ".tt."], 2: [".ll.", "l..l"], 3: ["mmmm", "mttm", ".mm."]}.get(int(p["mond"]), ["l..l", ".ll."])
	if blaas == 1: bek = [".mm.", ".mm."]                 # hij zuigt zich vol
	elif blaas == 2: bek = ["llll"]                        # dicht geknepen
	elif blaas == 3: bek = [".ll.", "lmml", ".ll."]       # een tuitje
	_erop(img, z, "bek", bek, K, o, spiegel)
	_erop(img, z, "neus", ["NnN", "NNN", ".N."], K, o, spiegel)
