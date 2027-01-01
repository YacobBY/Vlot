# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kleine dingen uit de drie verhalen van Tenzij (verhalen/uitgeschreven/tenzij-1.md tot en met tenzij-3.md), in beeld/tas7c.png + .json. `bak.sh tas7c`.
## Zelfde namen en zelfde gereedschap als tas7.gd: <naam>, <naam>#boven, <naam>#tas, en `anker` met de hand. Lees eerst wat daar bovenin staat.
##   verhaal 1: neus (van de buste, nummer 8) paperclip (overig) formulieren (de stapel formulier 1) emmertje (van Puntkomma) strookje
##   verhaal 2: kaartrol punaises bundel (dertig waarschuwingen aan een touwtje) bordje_oud (met twee tanden erin) bordje (leeg, nieuw hout) zuidwester
##   verhaal 3: geitenbel (een heel klein beetje geit) soldaatje boekje (het reglement) vlag vlag_nat pakje zakdoek (voor bijzondere dagen) band (van Raaf: hij is een O) drijfplank en trui (van Otter)
##              sok en petje (van Reiger) brilletje (van Raaf: hij legt het op zijn boekje) meetlint (van Bever) regel_een (het vel van onder de badkuip) schilderij (de oprichters in hun boot)
##   de straat (tenzij-borden.md): hoorntje hoorntje_toren hoorntje_plasje (9 en 31) frietzak (leeg, 36) regenjas (van Bever, 38) papier (17 en 21) spijker (27) mat (8)
const D := preload("res://onderdelen/tas7.gd")
const Ruis := preload("res://kern/ruis.gd")
const RECHTS := D.RECHTS
const VOOR := D.VOOR
const LANGS := D.LANGS

const BEWEEGT := ["hoorntje", "hoorntje_toren", "hoorntje_plasje", "vlag", "vlag_nat", "geitenbel", "drijfplank", "punaises", "sok", "trui"]
const SCHUIN := {"spijker": 46, "strookje": 30, "kaartrol": 34, "drijfplank": 24}

static func dingen() -> Dictionary:
	return {
		"neus": _neus, "paperclip": _paperclip, "formulieren": _formulieren, "emmertje": _emmertje, "strookje": _strookje, "kaartrol": _kaartrol, "punaises": _punaises, "bundel": _bundel,
		"bordje_oud": _bordje_oud, "bordje": _bordje, "zuidwester": _zuidwester, "geitenbel": _geitenbel, "soldaatje": _soldaatje, "boekje": _boekje, "vlag": _vlag, "vlag_nat": _vlag_nat,
		"pakje": _pakje, "zakdoek": _zakdoek, "band": _band, "drijfplank": _drijfplank, "trui": _trui, "sok": _sok, "meetlint": _meetlint, "regel_een": _regel_een,
		"petje": _petje, "brilletje": _brilletje, "schilderij": _schilderij,
		"hoorntje": _hoorntje, "hoorntje_toren": _hoorntje_toren, "hoorntje_plasje": _hoorntje_plasje, "frietzak": _frietzak, "regenjas": _regenjas, "papier": _papier, "spijker": _spijker, "mat": _mat,
	}

static func bak(uit: String) -> void: D.vel(uit, "tas7c", dingen(), BEWEEGT, SCHUIN)

## Een slap vel of doek over je hoofd: een boog van `half_` breed, met halve diepte `diep`, in een stelsel met x langs het scherm.
static func _boog(v: D.Vat, half_: float, diep: float, buig: float, dik: float, k: String, kl: Callable, hoog := 1.6, toon := 0) -> void:
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, RECHTS.cross(Vector3.UP)), Vector3(0, hoog, 0))
	var op: Array = []
	var onder: Array = []
	for i in 15:
		var x := -half_ + i * 2.0 * half_ / 14.0
		op.append([x, 0.9 - buig * x * x])
		onder.push_front([x, 0.9 - buig * x * x - dik])
	v.plaat(Vector3.ZERO, op + onder, diep, k, "vel", {"rond": 0.05, "kl": kl, "toon": toon})

static func _neus(v: D.Vat, b: bool) -> void:             # van gips, van opzij: zo herken je een neus. Zijn rug is recht, daar zat hij aan de buste
	v.maat = 1.34
	v.hand = Vector3(0.6, 2.4, 0.4)
	v.T = D.stel(Vector3(-0.6, 0.6, 0.6), Vector3(0.84, 0, -0.54), Vector3(0.56, 0.26, 0.80)) if not b else D.stel(Vector3(-0.4, 0.3, 0.4), Vector3(0.68, -0.08, -0.73), Vector3(0.70, 0.24, 0.66))
	var k := 0.90
	var omtrek := [[-2.6, 12.0], [-0.6, 12.4], [0.6, 11.0], [1.6, 8.6], [3.4, 5.8], [5.6, 3.6], [6.3, 2.2], [5.7, 0.9], [4.2, 0.5], [3.2, 0.9], [2.2, 0.1], [0.2, -0.3], [-2.0, 0.2], [-3.0, 1.4], [-3.2, 6.0]]
	for q: Array in omtrek: q[0] *= k
	v.plaat(Vector3.ZERO, D.rondom(omtrek, 3), 1.1, "steen", "neus", {"rond": 0.9, "toon": -2, "vloei": 0.8})
	v.bol(Vector3(4.5 * k, 2.3, 0.6), Vector3(1.7, 1.7, 1.9), "steen", "neus", {"toon": -2, "vloei": 1.0})
	v.bol(Vector3(0.9 * k, 1.7, 1.5), Vector3(2.0, 1.7, 1.6), "steen", "vleugel", {"toon": -2})
	v.bol(Vector3(2.9 * k, 0.7, 2.2), Vector3(0.95, 0.55, 1.0), "hout_d", "gat", {"toon": 3})
	for y: float in [2.0, 4.6, 7.4, 10.2]: v.stempel(Vector3(-2.9 * k, y, 1.9), ["d", "."], {"d": ["steen", 5]}, {"diep": 2.0})
	v.stempel(Vector3(-0.2, 8.6, 2.0), ["d..", ".d.", ".dd", "..d"], {"d": ["steen", 5]}, {"diep": 2.0})

static func _paperclip(v: D.Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(1.0, 0.6, 2.4)
	v.T = D.plat(Vector3(0, 0.6, 0), -30.0, 0.35) if not b else D.stel(Vector3(0, 0.9, 0), Vector3(0.70, 0.04, -0.71), Vector3(0.45, 0.7, 0.45))
	v.draad([Vector3(-5.6, -2.5, 0), Vector3(4.6, -2.5, 0), Vector3(7.0, -1.6, 0), Vector3(7.4, 0.1, 0), Vector3(7.0, 1.8, 0), Vector3(4.6, 2.6, 0), Vector3(-4.8, 2.6, 0), Vector3(-6.8, 1.9, 0.1), Vector3(-7.2, 0.6, 0.2), Vector3(-6.6, -0.7, 0.3), Vector3(-4.8, -1.2, 0.3), Vector3(3.2, -1.2, 0.3), Vector3(4.6, -0.7, 0.3), Vector3(4.9, 0.1, 0.3), Vector3(4.4, 0.9, 0.3), Vector3(3.0, 1.3, 0.3), Vector3(-2.8, 1.3, 0.3)], 0.46, "staal", "clip")

static func _vulin(q: Vector3) -> Variant:                 # een formulier in het klein: een rand, een kop en regels
	if absf(maxf(absf(q.x) - 4.0, absf(q.y) - 5.4)) < 0.20 and absf(q.x) < 4.3 and absf(q.y) < 5.7: return ["blauw", 3]
	if q.y > 3.2 and q.y < 4.2 and absf(q.x) < 2.6: return ["oog", 3]
	if q.y < 2.5 and q.y > -4.6 and fposmod(q.y + 0.2, 1.5) < 0.42 and q.x > -3.2 and q.x < (3.2 if fposmod(floorf((q.y + 0.2) / 1.5) * 0.37, 1.0) < 0.6 else 1.0): return 3
	return 0

static func _formulieren(v: D.Vat, b: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(2.4, 2.0, 5.0)
	var g := D.plat(Vector3(0, 0, 0), -30.0) if not b else D.plat(Vector3(0, -0.2, 0), -36.0)
	for i in 5:
		v.T = g * Transform3D(Basis(Vector3.BACK, [0.03, -0.05, 0.02, 0.07, -0.02][i]), Vector3([0.1, -0.3, 0.3, -0.1, 0.0][i], [0.0, 0.2, -0.2, 0.1, 0.0][i], 0.7 + i * 1.36))
		v.doos(Vector3.ZERO, Vector3(5.0, 6.4, 0.64), "papier", "vel%d" % (i % 2), {"rond": 0.05, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant:
			if n.y < 0.7: return 1 if fposmod(q.z + 0.6, 0.62) < 0.26 else 0
			return _vulin(q) if i == 4 else 0})
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3.ZERO, ["wwww...", ".www.ww", "...wwww"], {"w": ["papier", 2]}, {"vrij": true, "schuif": Vector2i(22, 8)})

static func _emmertje(v: D.Vat, b: bool) -> void:
	v.maat = 0.80
	v.hand = Vector3(0, 13.6, 0)
	if b: v.T = Transform3D(Basis(RECHTS, PI + 0.10), Vector3(0, 7.2, 0))
	D._emmervorm(v, false)
	D._hengsel(v, 6.0, Vector3(0, 1, 0) if not b else Vector3(-0.35, 0.75, -0.55))

static func _strookje(v: D.Vat, b: bool) -> void:          # een strookje papier met een streepje erop: de ambtenaar plakt het ergens onder
	v.maat = 1.06
	v.hand = Vector3(1.0, 0.6, 1.6)
	var kl := func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) < 0.3: return 1
		return ["oog", 3] if absf(q.z) < 0.30 and absf(q.x) < 5.2 and fposmod(q.x + 5.2, 3.5) < 2.7 else 0
	if not b:
		v.T = Transform3D(D.stel(Vector3.ZERO, Vector3(0.90, 0, -0.43), Vector3(0.43, 0, 0.9)).basis, Vector3(0, 0.2, 0))
		var op: Array = []
		var onder: Array = []
		for i in 13:
			var x := -7.6 + i * 15.2 / 12.0
			var y := 0.5 + 0.9 * maxf(0.0, absf(x) - 5.0) / 2.6 + 0.16 * sin(x * 0.9)
			op.append([x, y])
			onder.push_front([x, y - 0.26])
		v.plaat(Vector3.ZERO, op + onder, 1.9, "papier", "strook", {"rond": 0.05, "toon": -1, "kl": kl})
	else: _boog(v, 7.6, 1.9, 0.052, 0.26, "papier", kl, 0.9, -1)

static func _kaartrol(v: D.Vat, b: bool) -> void:          # de kaart van de kade, opgerold
	v.maat = 1.0
	v.hand = Vector3(1.4, 2.2, 1.4)
	v.T = D.stel(Vector3(0, 2.0, 0), Vector3(0.88, 0, -0.47), Vector3(0, 1, 0)) if not b else D.stel(Vector3(0, 2.0, 0), Vector3(0.70, -0.05, -0.71), Vector3(0, 1, 0))
	v.bus(Vector3.ZERO, 8.4, 1.95, 1.95, "papier", "rol", {"as": LANGS, "rond": 0.10, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(q.y) > 8.2: return 3 if fposmod(Vector2(q.x, q.z).length() / 0.62 + atan2(q.z, q.x) / TAU, 1.0) < 0.36 else 1
		return ["blauw", 3] if fposmod(q.y * 0.5 + atan2(q.z, q.x) * 0.8, 3.1) < 0.30 and absf(q.y) < 7.4 else (1 if absf(atan2(q.z, q.x) + 0.5) < 0.10 else 0)})
	v.bus(Vector3(0.4, 0, 0), 0.62, 2.2, 2.2, "stof_r", "lint", {"as": LANGS, "rond": 0.14})
	for k: float in [-1.0, 1.0]: v.draad([Vector3(0.4, -1.2, 1.9), Vector3(0.4 + 1.7 * k, -1.9, 2.7), Vector3(0.4 + 2.5 * k, -2.9, 2.2)], 0.40, "stof_r", "strik")

static func _punaises(v: D.Vat, b: bool) -> void:
	v.maat = 1.16
	v.hand = Vector3(2.6, 1.6, 3.4)
	v.T = Transform3D(Basis(Vector3.UP, 0.30), Vector3.ZERO) if not b else Transform3D(Basis(VOOR, -0.16) * Basis(Vector3.UP, 0.42), Vector3(0, 0.1, 0))
	v.doos(Vector3(0, 1.8, 0), Vector3(4.8, 1.8, 3.6), "blauw_d", "doosje", {"rond": 0.3, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["room", 2] if absf(n.y) < 0.4 and absf(q.y) < 0.8 and (absf(q.x) < 3.0 or absf(q.z) < 2.0) else 0})
	v.doos(Vector3(0, 3.2, 0), Vector3(4.2, 1.5, 3.0), "blauw_d", "doosje", {"weg": true, "toon": 2, "rond": 0.0})
	var i := 0
	for q: Array in [[-2.8, -1.4], [-0.6, -1.7], [1.7, -1.2], [3.2, 0.4], [-3.0, 0.9], [-1.0, 0.5], [1.0, 1.0], [2.8, 2.0], [-0.4, 2.2], [-2.3, 2.3]]:
		v.bol(Vector3(q[0], 3.3 + 0.25 * (i % 2), q[1]), Vector3(1.05, 0.75, 1.05), ["goud", "rood", "geel", "goud", "groen"][i % 5], "kop%d" % (i % 4))
		i += 1
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3.ZERO, ["rr.", "rrs", "..s"], {"r": ["rood", 2], "s": ["staal", 3]}, {"vrij": true, "schuif": Vector2i(19, 8 + 7 * v.tel)})
		v.stempel(Vector3.ZERO, [".gg", "sgg", "s.."], {"g": ["goud", 2], "s": ["staal", 3]}, {"vrij": true, "schuif": Vector2i(23, 15 - 9 * v.tel)})

static func _bundel(v: D.Vat, b: bool) -> void:            # dertig waarschuwingen aan een touwtje
	v.maat = 1.02
	v.hand = Vector3(2.4, 2.0, 4.8)
	var g := D.plat(Vector3.ZERO, -24.0) if not b else D.plat(Vector3(0, -0.2, 0), -38.0)
	for i in 6:
		v.T = g * Transform3D(Basis(Vector3.BACK, [0.10, -0.08, 0.04, -0.12, 0.09, -0.03][i]), Vector3([0.3, -0.5, 0.5, -0.2, 0.2, 0.0][i], [-0.2, 0.4, 0.0, -0.3, 0.2, 0.0][i], 0.5 + i * 0.92))
		v.doos(Vector3.ZERO, Vector3(5.6, 4.6, 0.42), ["papier", "room", "papier", "deeg", "papier", "room"][i], "vel%d" % (i % 3), {"rond": 0.05, "toon": -1 if i != 3 else -2, "kl": func(q: Vector3, n: Vector3) -> Variant:
			return 3 if i == 5 and n.y > 0.6 and absf(q.x) < 4.4 and absf(q.y) < 3.6 and fposmod(q.y + 0.4, 1.4) < 0.40 and q.x < (4.2 if fposmod(floorf((q.y + 0.4) / 1.4) * 0.41, 1.0) < 0.5 else 1.0) else 0})
	v.T = g
	v.doos(Vector3(0, 0, 2.9), Vector3(6.1, 0.34, 3.0), "stof_r", "touw", {"rond": 0.14})
	v.doos(Vector3(0, 0, 2.9), Vector3(0.34, 5.1, 3.0), "stof_r", "touw", {"rond": 0.14})
	for k: float in [-1.0, 1.0]:
		v.draad([Vector3(0, 0, 5.9), Vector3(1.6 * k, 1.2, 7.2), Vector3(3.0 * k, 0.9, 6.8), Vector3(1.2 * k, 0, 6.0)], 0.34, "stof_r", "strik")
		v.draad([Vector3(0, 0, 5.9), Vector3(1.4 * k, -1.6, 6.1), Vector3(2.2 * k, -3.0, 5.9)], 0.34, "stof_r", "strik")

static func _bordvorm(v: D.Vat, b: bool, oud: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(2.0, 1.0, 4.4)
	v.T = D.stel(Vector3(0, 3.4, 0), Vector3(0.80, 0, -0.60), Vector3(0.56, 0.50, 0.72)) if not b else D.stel(Vector3(0, 0.7, 0), Vector3(0.88, 0, -0.48), Vector3(0.06, 1, 0.06))
	var omtrek := [[-7.0, -3.8], [7.0, -3.9], [7.1, 3.8], [-6.9, 3.9]] if not oud else [[-7.0, -3.4], [-3.0, -3.9], [2.0, -3.5], [7.0, -3.9], [6.6, -1.0], [7.1, 1.6], [6.8, 3.9], [2.6, 3.5], [-2.0, 3.9], [-7.1, 3.5], [-6.7, 0.6]]
	v.plaat(Vector3.ZERO, omtrek, 0.55, "hout" if not oud else "steen", "bord", {"rond": 0.16, "toon": -2 if not oud else 0, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if q.z < 0.3: return 1
		if oud:
			if absf(q.x - q.y * 0.12 - 2.6) < 0.16 and q.y > -0.6: return 3                                  # een barst
			for k: float in [-1.0, 1.0]: if Vector2((q.x + 4.4 - 0.75 * k) / 0.62, (q.y + 2.2) / 0.95).length() < 1.0: return ["hout_d", 7]      # twee tanden
		elif absf(maxf(absf(q.x) - 6.1, absf(q.y) - 3.0)) < 0.17 and absf(q.x) < 6.3 and absf(q.y) < 3.2: return 2
		return (2 if oud else 1) if fposmod(q.y * 0.9 + Ruis.vlek(q.x * 0.5 + 40.0, q.y * 2.0, 2.0, 4) * 1.6, 1.5) < (0.34 if oud else 0.20) else 0})
	for k: float in [-1.0, 1.0]: v.stempel(Vector3(6.0 * k, 2.9 if oud else 0.0, 0.8), ["ld", "dd"], {"l": ["staal", 1], "d": ["staal", 5]}, {"diep": 1.0, "klein": ["d"]})
	if oud: v.vlek(Vector3(5.6, -3.0, 0.5), Vector3(1.9, 1.1, 1.2), "groen_d", "bord")

static func _bordje(v: D.Vat, b: bool) -> void: _bordvorm(v, b, false)
static func _bordje_oud(v: D.Vat, b: bool) -> void: _bordvorm(v, b, true)

static func _zuidwester(v: D.Vat, b: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(3.6, 1.4, 3.6)
	v.T = Transform3D(Basis(Vector3.UP, 0.5), Vector3.ZERO) if not b else Transform3D(Basis(VOOR, 0.12) * Basis(Vector3.UP, 0.5), Vector3(0.2, -1.6, -0.2))
	var rand := func(q: Vector3) -> float:                # van voren kort, van achteren lang
		var a := atan2(q.z, q.x)
		var r := 6.6 - 1.5 * cos(a)
		var rho := Vector2(q.x, q.z).length()
		var y := q.y - 1.7 + 0.16 * maxf(0.0, rho - 3.4) * (1.1 - 0.35 * cos(a))
		return Vector2(maxf(rho - r, 0.0), maxf(absf(y) - 0.20, 0.0)).length() * 0.75 - 0.18
	v.eigen(Vector3.ZERO, rand, 9.5, "geel", "rand", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(Vector2(q.x, q.z).length() - (5.9 - 1.5 * cos(atan2(q.z, q.x)))) < 0.18 else 0})
	v.bol(Vector3(0, 2.4, 0), Vector3(4.2, 4.9, 4.2), "geel", "bol", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
		var a := atan2(q.z, q.x) / TAU * 4.0
		return 1 if absf(a - roundf(a)) < 0.16 / maxf(0.5, Vector2(q.x, q.z).length()) else 0})
	v.doos(Vector3(0, -3.6, 0), Vector3(12, 4.8, 12), "", "bol", {"weg": true, "rond": 0.0})
	v.draad([Vector3(0.4, 0.6, 5.6), Vector3(1.2, -1.2, 6.0), Vector3(2.0, -2.0, 5.2)], 0.34, "hout_d", "bandje")

static func _geitenbel(v: D.Vat, b: bool) -> void:         # een heel klein beetje geit
	v.maat = 1.16
	v.hand = Vector3(0, 11.0, 0)
	var scheef := 0.0 if not b else (-0.24 if v.tel == 0 else 0.24)
	v.T = Transform3D(Basis(VOOR, scheef), Vector3(0, 0.8, 0))
	v.draai(Vector3.ZERO, [[0, 6.6]] + D.lijn([[1.6, 6.5], [2.5, 5.6], [3.0, 3.0], [3.9, 0.6]]) + [[3.5, 0.3], [2.5, 3.0], [1.8, 5.4], [0, 5.8]], "goud", "bel", {"rond": 0.14, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(q.y - 1.5) < 0.22 else 0})
	v.bol(Vector3(0, 0.4, 0), Vector3(1.1, 1.2, 1.1), "ijzer", "klepel")
	v.ring(Vector3(0, 7.5, 0), 1.0, 0.36, "goud", "oog", {"as": Basis(RECHTS, VOOR, RECHTS.cross(VOOR))})
	v.T = Transform3D.IDENTITY
	if not b: v.draad([Vector3(0, 8.8, 0), Vector3(1.8, 12.0, -1.8), Vector3(0.3, 14.0, -0.3), Vector3(-1.9, 11.8, 1.9), Vector3(0, 8.8, 0)], 0.42, "stof_r", "touwtje")
	else: v.draad([Vector3(0, 8.6, 0), Vector3(3.0, 9.6, -3.0), Vector3(5.2, 6.0, -5.2), Vector3(5.6, 1.6, -5.6), Vector3(5.2, -2.0, -5.2)], 0.42, "stof_r", "touwtje")

static func _soldaatje(v: D.Vat, b: bool) -> void:         # van tin; hij salueert
	v.maat = 1.06
	v.hand = Vector3(2.0, 5.0, 2.0)
	v.T = Transform3D(Basis(Vector3.UP, -0.45), Vector3.ZERO) if not b else Transform3D(Basis(VOOR, -0.10) * Basis(Vector3.UP, -0.45), Vector3(0, -0.1, 0))
	v.bus(Vector3(0, 0.6, 0), 0.6, 4.0, 3.8, "groen_d", "voet", {"rond": 0.25})
	for k: float in [-1.0, 1.0]:
		v.staf(Vector3(0, 1.8, 1.15 * k), Vector3(0, 6.0, 1.05 * k), 1.05, 1.1, "blauw_d", "been%d" % int(k))
		v.bol(Vector3(0.7, 1.5, 1.2 * k), Vector3(1.5, 0.7, 1.0), "nacht", "schoen%d" % int(k))
	v.bol(Vector3(0, 8.6, 0), Vector3(2.3, 3.4, 2.5), "rood", "jas")
	for y: float in [7.4, 8.8, 10.2]: v.stempel(Vector3(2.3, y, 0), ["g"], {"g": ["geel", 2]}, {"diep": 1.4})
	v.bus(Vector3(0, 6.3, 0), 0.4, 2.3, 2.3, "room", "riem", {"rond": 0.1})
	v.bol(Vector3(0.2, 13.4, 0), Vector3(2.3, 2.5, 2.3), "deeg", "kop")
	for k: float in [-1.0, 1.0]: v.bol(Vector3(-0.2, 14.6, 2.2 * k), Vector3(0.8, 0.9, 0.7), "deeg", "oor%d" % int(k))
	v.bus(Vector3(0, 17.4, 0), 2.2, 2.2, 2.5, "nacht", "hoed", {"rond": 0.5})
	v.stempel(Vector3(2.5, 17.4, 0), ["g", "g"], {"g": ["geel", 2]}, {"diep": 1.6})
	for k: float in [-1.0, 1.0]: v.stempel(Vector3(2.0, 13.6, 1.0 * k), ["z", "z"], {"z": ["oog", 4]}, {"diep": 1.4})
	v.stempel(Vector3(2.6, 12.4, 0), ["d"], {"d": ["hout_d", 4]}, {"diep": 1.4})
	v.draad([Vector3(0.2, 10.4, 2.4), Vector3(0.6, 11.6, 4.4), Vector3(1.4, 14.6, 2.8)], 0.78, "rood", "armA", {"vloeiend": false})
	v.bol(Vector3(1.5, 15.0, 2.5), Vector3(0.8, 0.8, 0.8), "room", "handA")
	v.staf(Vector3(-0.2, 10.4, -2.4), Vector3(0.2, 6.8, -3.0), 0.78, 0.72, "rood", "armB")

static func _boekje(v: D.Vat, b: bool) -> void:            # het reglement: dik, met ezelsoren en papiertjes ertussen
	v.maat = 1.0
	v.hand = Vector3(0, 2.4, 4.4)
	v.T = D.plat(Vector3.ZERO, -30.0) if not b else D.plat(Vector3(0, -0.2, 0), -40.0)
	v.doos(Vector3(0, 0, 2.4), Vector3(4.4, 5.2, 2.0), "papier", "blad", {"rond": 0.1, "kl": func(q: Vector3, n: Vector3) -> Variant: return 0 if absf(n.y) > 0.9 else (1 if fposmod(q.z, 0.8) < 0.35 else 0)})
	for z: float in [0.3, 4.6]: v.doos(Vector3(-0.1, 0, z), Vector3(4.8, 5.6, 0.34), "groen_d", "kaft%d" % int(z), {"rond": 0.14, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if q.z < 0.2 or n.y < 0.8: return 0
		if absf(minf(4.8 - absf(q.x + 0.1), 5.6 - absf(q.y)) - 0.95) < 0.24 and q.x > -3.4: return ["geel", 3]
		return ["geel", 3] if absf(q.y - 1.6) < 0.34 and absf(q.x) < 2.2 or absf(q.y - 0.4) < 0.24 and absf(q.x) < 1.3 else 0})
	v.staf(Vector3(-4.6, -5.3, 2.45), Vector3(-4.6, 5.3, 2.45), 2.2, 2.2, "groen_d", "rug")
	for q: Array in [[-2.6, "rood", 3.4], [0.2, "geel", 2.2], [2.4, "blauw", 3.0]]: v.doos(Vector3(q[0], -5.8, q[2]), Vector3(0.55, 1.2, 0.14), q[1], "lipje%d" % int(q[0] * 10.0), {"rond": 0.04})

static func _vlagvorm(v: D.Vat, b: bool, nat: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(0, 3.4, 0)
	v.T = Transform3D(Basis(VOOR, 0.0 if not b else -0.10), Vector3(-2.2 if not nat else -0.6, 0, 2.2 if not nat else 0.6))
	v.staf(Vector3(0, 0, 0), Vector3(0, 21.0, 0), 0.52, 0.46, "hout", "stok")
	v.bol(Vector3(0, 21.8, 0), Vector3(0.95, 0.95, 0.95), "goud", "knop")
	var fase := v.tel * 1.7
	var rechts := Basis(RECHTS, Vector3.UP, RECHTS.cross(Vector3.UP))
	if not nat:                                    # hij wappert
		var doek := func(q: Vector3) -> float:
			var z := q.z - 0.55 * sin(q.x * 0.75 + fase) * minf(1.0, q.x * 0.25)
			var y := q.y - 0.55 * sin(q.x * 0.6 + fase + 1.0) * minf(1.0, q.x * 0.2)
			var o := Vector3(absf(q.x - 5.4) - 5.0, absf(y) - 3.9, absf(z) - 0.20)
			return (minf(maxf(o.x, maxf(o.y, o.z)), 0.0) + o.max(Vector3.ZERO).length()) * 0.7 - 0.12
		v.eigen(Vector3(0, 16.6, 0), doek, 12.5, "room", "doek", {"as": rechts, "kl": func(q: Vector3, _n: Vector3) -> Variant:
			var y := q.y - 0.55 * sin(q.x * 0.6 + fase + 1.0) * minf(1.0, q.x * 0.2)
			return ["groen", 3] if absf(y) > 2.9 or q.x > 9.3 or q.x < 1.3 else 0})
	else:                                          # slap, en hij druipt
		v.plaat(Vector3(0, 0, 0), D.rondom([[0.3, 20.2], [1.9, 18.8], [2.9, 15.0], [3.5, 10.4], [2.9, 7.4], [1.9, 8.6], [1.0, 7.8], [0.2, 9.6]], 3), 0.55, "room", "doek", {"as": rechts, "rond": 0.4, "toon": 1, "kl": func(q: Vector3, _n: Vector3) -> Variant:
			if q.y < 9.8 or q.x > 2.5: return ["groen", 4]
			return 2 if absf(q.x - 1.0 - (20.0 - q.y) * 0.06) < 0.28 else 0})
		v.T = Transform3D.IDENTITY
		D.druppels(v, Vector3(2.0, 7.0, -2.0), [[-3, 3], [3, 4], [0, 10]] if v.tel == 0 else [[-3, 8], [3, 10], [0, 3]])

static func _vlag(v: D.Vat, b: bool) -> void: _vlagvorm(v, b, false)
static func _vlag_nat(v: D.Vat, b: bool) -> void: _vlagvorm(v, b, true)

static func _pakje(v: D.Vat, b: bool) -> void:             # in bruin papier, met een touwtje
	v.maat = 1.04
	v.hand = Vector3(2.0, 1.6, 4.4)
	v.T = Transform3D(Basis(Vector3.UP, 0.34), Vector3.ZERO) if not b else Transform3D(Basis(VOOR, -0.10) * Basis(Vector3.UP, 0.50), Vector3(0, -0.1, 0))
	v.doos(Vector3(0, 2.2, 0), Vector3(5.6, 2.2, 4.4), "deeg", "papier", {"rond": 0.5, "toon": 2, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y > 0.7 and absf(q.x - 2.6 + absf(q.z) * 0.35) < 0.14: return 1
		return 1 if Ruis.vlek(q.x * 1.2 + 20.0, q.z * 1.2 + q.y, 1.3, 8) > 0.70 else 0})
	v.doos(Vector3(0, 2.2, 0), Vector3(5.85, 2.45, 0.30), "room", "touw", {"rond": 0.1})
	v.doos(Vector3(-0.4, 2.2, 0), Vector3(0.30, 2.45, 4.65), "room", "touw", {"rond": 0.1})
	for k: float in [-1.0, 1.0]:
		v.draad([Vector3(-0.4, 4.6, 0), Vector3(-0.4 + 1.6 * k, 6.2, 1.6 * k), Vector3(-0.4 + 3.2 * k, 5.4, 2.4 * k), Vector3(-0.4 + 1.2 * k, 4.7, 1.0 * k)], 0.36, "room", "strik")
		v.draad([Vector3(-0.4, 4.6, 0), Vector3(-0.4 + 1.6 * k, 4.9, -1.8 * k), Vector3(-0.4 + 2.6 * k, 4.6, -3.4 * k)], 0.34, "room", "strik")

static func _zakdoek(v: D.Vat, b: bool) -> void:           # voor bijzondere dagen; nog nooit nat geweest
	v.maat = 1.0
	v.hand = Vector3(3.0, 1.0, 4.0)
	var rand := func(q: Vector3, n: Vector3) -> Variant:
		var a := fposmod(q.x + 6.0, 3.0) < 1.15
		var c := fposmod(q.z + 6.0, 3.0) < 1.15
		if a and c: return ["blauw_d", 2]
		return ["blauw", 2] if a or c else 0
	if not b:
		v.T = Transform3D(Basis(Vector3.UP, 0.14), Vector3.ZERO)
		v.eigen(Vector3(0, 0.7, 0), func(q: Vector3) -> float:
			var y := q.y - 0.40 * sin(q.x * 0.62 + 0.8) * cos(q.z * 0.55) - 0.9 * maxf(0.0, (q.x - q.z) * 0.12 - 1.0)
			var o := Vector3(absf(q.x) - 6.0, absf(y) - 0.14, absf(q.z) - 6.0)
			return (minf(maxf(o.x, maxf(o.y, o.z)), 0.0) + o.max(Vector3.ZERO).length()) * 0.7 - 0.10, 9.5, "room", "doek", {"kl": rand})
	else:                                          # met een knoop in elke punt
		v.T = Transform3D(Basis(Vector3.UP, 0.10), Vector3(0, -1.2, 0))
		v.bol(Vector3(0, 0.6, 0), Vector3(5.0, 3.6, 5.0), "room", "doek", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
			var a := fposmod(q.x + 6.0, 3.0) < 1.15
			var c := fposmod(q.z + 6.0, 3.0) < 1.15
			if a and c: return ["blauw_d", 2]
			return ["blauw", 2] if a or c else 0})
		v.doos(Vector3(0, -4.0, 0), Vector3(9, 4.0, 9), "", "doek", {"weg": true, "rond": 0.0})
		for i in 4:
			var r := Vector3(cos(TAU * i / 4.0), 0, sin(TAU * i / 4.0))
			v.bol(r * 5.3 + Vector3(0, 0.8, 0), Vector3(1.05, 1.05, 1.05), "room", "knoop%d" % i)
			v.staf(r * 6.0 + Vector3(0, 1.2, 0), r * 7.4 + Vector3(0, 2.0, 0), 0.5, 0.9, "room", "knoop%d" % i)

static func _band(v: D.Vat, b: bool) -> void:              # de boot van Raaf: rond als een O
	v.maat = 0.98
	v.hand = Vector3(4.6, 1.8, 4.6)
	if b: v.T = Transform3D(Basis(VOOR, 0.12), Vector3(0, -1.2, 0))
	v.ring(Vector3(0, 2.1, 0), 5.6, 2.15, "nacht", "band", {"kl": func(q: Vector3, n: Vector3) -> Variant:
		var a := atan2(q.z, q.x)
		if absf(Vector2(q.x, q.z).length() - 5.6) < 0.34 and q.y > 0.0 and fposmod(a / TAU * 16.0, 1.0) < 0.55: return -1
		return 0})
	v.ring(Vector3(4.1, 3.6, 4.1), 0.95, 0.30, "room", "o", {"as": Basis(RECHTS, (VOOR + Vector3.UP).normalized(), RECHTS.cross((VOOR + Vector3.UP).normalized())), "toon": -1})
	v.staf(Vector3(-3.4, 3.6, -4.2), Vector3(-3.4, 11.4, -4.2), 0.34, 0.34, "hout", "stokje")
	v.plaat(Vector3(-3.4, 9.4, -4.2), [[0.2, -1.6], [4.0, 0.0], [0.2, 1.8]], 0.16, "paars", "vlaggetje", {"as": Basis(RECHTS, Vector3.UP, RECHTS.cross(Vector3.UP)), "rond": 0.1})

static func _drijfplank(v: D.Vat, b: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(2.0, 0.8, 3.0)
	v.T = D.plat(Vector3(0, 0.9, 0), -18.0, 0.10) if not b else D.stel(Vector3(0, 0.8, 0), Vector3(0.78, 0.03, -0.62), Vector3(0.05, 1, 0.05))
	v.plaat(Vector3.ZERO, [[-8.6, -2.9], [8.4, -3.0], [8.8, -1.0], [8.5, 2.9], [-8.4, 3.0], [-8.8, 0.8]], 0.75, "hout", "plank", {"rond": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if q.z < 0.2: return 1
		if Vector2((q.x - 2.0) / 1.1, (q.y + 0.6) / 0.6).length() < 1.0: return ["hout_d", 4]      # een kwast
		return 1 if fposmod(q.y * 0.8 + Ruis.vlek(q.x * 0.4 + 30.0, q.y * 2.0, 2.0, 9) * 1.3, 1.4) < 0.26 else 0})
	if b:
		v.T = Transform3D.IDENTITY
		D.druppels(v, Vector3.ZERO, [[-19, 10], [12, 9], [-8, 14]] if v.tel == 0 else [[-19, 15], [12, 14], [-7, 8]])

static func _trui(v: D.Vat, b: bool) -> void:              # zeven strepen
	v.maat = 1.02
	v.hand = Vector3(2.6, 1.0, 5.0)
	var streep := func(q: Vector3, n: Vector3) -> Variant: return ["blauw_d", 3] if fposmod(q.y + 0.2, 1.9) < 0.95 else 0
	if not b:
		v.T = D.plat(Vector3(0, 0.9, 0), -38.0, 0.30)
		v.plaat(Vector3.ZERO, D.rondom([[-3.9, -6.0], [0, -6.3], [3.9, -6.0], [3.8, 0.0], [4.2, 4.0], [1.8, 5.2], [0, 4.6], [-1.8, 5.2], [-4.2, 4.0], [-3.8, 0.0]], 3), 0.62, "room", "lijf", {"rond": 0.4, "kl": streep})
		for k: float in [-1.0, 1.0]:
			v.staf(Vector3(3.8 * k, 3.2, 0), Vector3(6.6 * k, -2.6, 0.2), 1.5, 1.15, "room", "mouw%d" % int(k), {"kl": func(q: Vector3, n: Vector3) -> Variant: return ["blauw_d", 3] if fposmod(q.y - absf(q.x) * 0.45 + 0.3, 1.9) < 0.95 else 0})
		v.ring(Vector3(0, 4.9, 0.3), 1.35, 0.55, "blauw_d", "boord", {"as": Basis(Vector3(1, 0, 0), Vector3(0, 0.5, 0.86), Vector3(0, -0.86, 0.5))})
	else:                                          # over je hoofd, met twee bungelende mouwen
		_boog(v, 5.8, 4.4, 0.085, 0.9, "room", func(q: Vector3, n: Vector3) -> Variant: return ["blauw_d", 3] if fposmod(q.z + 0.2, 1.9) < 0.95 else 0, 1.4)
		for k: float in [-1.0, 1.0]:
			v.staf(Vector3(5.6 * k, -1.4, 1.0), Vector3(6.6 * k + 1.1 * v.tel, -7.4, 1.6), 1.45, 1.1, "room", "mouw%d" % int(k), {"kl": func(q: Vector3, n: Vector3) -> Variant: return ["blauw_d", 3] if fposmod(q.y + 0.2, 1.9) < 0.95 else 0})
			v.bol(Vector3(6.7 * k + 1.2 * v.tel, -8.2, 1.7), Vector3(1.2, 0.8, 1.2), "blauw_d", "mouw%d" % int(k))

static func _sok(v: D.Vat, b: bool) -> void:               # oker met blauw, en een vogel weet niet hoe lang al
	v.maat = 1.12
	v.hand = Vector3(1.6, 1.2, 3.4)
	var kl := func(q: Vector3, n: Vector3) -> Variant: return ["blauw_d", 2] if fposmod(q.y - (0.0 if not b else q.x * 0.2), 2.6) < 1.05 else 0
	if not b:
		v.T = D.plat(Vector3(0, 1.1, 0), -58.0, 0.55)
		v.plaat(Vector3.ZERO, D.rondom([[-2.1, 6.4], [2.1, 6.4], [2.0, 1.0], [3.4, -1.6], [7.0, -3.2], [7.4, -5.4], [5.2, -6.6], [0.6, -5.8], [-2.2, -3.6], [-2.3, 1.0]], 3), 0.80, "geel", "sok", {"rond": 0.6, "toon": 1, "kl": kl})
		v.doos(Vector3(0, 6.6, 0), Vector3(2.4, 0.95, 1.35), "blauw_d", "boord", {"rond": 0.5, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod(q.x, 0.9) < 0.3 else 0})
		v.bol(Vector3(6.2, -4.9, 0), Vector3(1.9, 1.9, 1.5), "blauw_d", "teen")
	else:                                          # als een slaapmuts
		v.T = Transform3D(Basis(RECHTS, Vector3.UP, RECHTS.cross(Vector3.UP)), Vector3(0, -1.0, 0))
		v.bus(Vector3(0, 0.6, 0), 1.0, 3.7, 3.6, "blauw_d", "boord", {"rond": 0.5})
		v.draad([Vector3(0, 2.2, 0), Vector3(0.2, 5.2, 0), Vector3(2.4, 7.8, 0.4), Vector3(5.2 + 0.5 * v.tel, 6.6, 1.2), Vector3(6.6 + 1.3 * v.tel, 3.4 + 0.5 * v.tel, 1.8)], 2.5, "geel", "sok", {"toon": 1, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["blauw_d", 2] if fposmod(q.y * (1.0 if q.x < 1.6 else -0.6) + q.x * 0.9, 2.8) < 1.15 else 0})
		v.bol(Vector3(6.8 + 1.4 * v.tel, 2.6 + 0.5 * v.tel, 1.9), Vector3(2.0, 2.3, 2.3), "blauw_d", "teen")

static func _meetlint(v: D.Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(-2.0, 3.6, 2.0)
	var mm := func(x: float, z: float) -> Variant: return ["oog", 3] if fposmod(x, 1.3) < 0.32 and z > (0.4 if int(floorf(x / 1.3)) % 4 != 0 else -0.6) else 0
	v.T = Transform3D(Basis(Vector3.UP, 0.30), Vector3(-2.2, 0, 1.0)) if not b else Transform3D(Basis(Vector3.UP, 0.62), Vector3(-1.4, 0, 0.8))
	v.bus(Vector3(0, 1.9, 0), 1.7, 3.9, 3.9, "geel", "rol", {"rond": 0.2, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y > 0.7:
			var s := fposmod(Vector2(q.x, q.z).length() / 0.85 + atan2(q.z, q.x) / TAU, 1.0)
			return ["hout_d", 5] if Vector2(q.x, q.z).length() < 1.0 else (2 if s < 0.30 else 0)
		return mm.call(atan2(q.z, q.x) * 3.9 + 20.0, q.y)})
	if not b: v.doos(Vector3(6.6, 1.9, 3.7), Vector3(6.4, 1.6, 0.14), "geel", "eind", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant: return mm.call(q.x + 20.0, q.y)})
	else: v.draad([Vector3(1.0, 1.9, 3.8), Vector3(5.0, 1.7, 3.6), Vector3(7.4, 0.2, 2.6), Vector3(8.0, -3.4, 2.0), Vector3(8.0, -6.0, 2.2)], 0.85, "geel", "eind", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["oog", 3] if fposmod(q.x - q.y * 1.1, 1.4) < 0.36 else 0})
	v.doos(Vector3(13.2, 1.9, 3.7) if not b else Vector3(8.0, -7.0, 2.2), Vector3(0.45, 1.8, 0.35) if not b else Vector3(1.1, 0.40, 1.1), "staal", "lip", {"rond": 0.1})

static func _regel_een(v: D.Vat, b: bool) -> void:         # geel geworden, met vrolijke krullen in plaats van letters: het spel zet de regel erop
	v.hand = Vector3(2.6, 0.6, 5.0)
	var kl := func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) < 0.35: return 1
		if Vector2(q.x + 2.9, q.y - 4.2).length() < 1.15: return ["stof_r", 3] if Vector2(q.x + 2.9, q.y - 4.2).length() > 0.55 else 0
		for r: float in [1.6, -0.6, -2.8]: if absf(q.y - r - 0.42 * sin(q.x * 2.4 + r)) < 0.26 and q.x > -3.6 and q.x < (3.6 if r > -2.0 else 1.0): return ["blauw_d", 3]
		if absf(q.y - 4.2 - 0.3 * sin(q.x * 2.4)) < 0.30 and q.x > -1.2 and q.x < 3.4: return ["blauw_d", 3]
		return 1 if Ruis.vlek(q.x * 0.8 + 20.0, q.y * 0.8 + 9.0, 2.0, 6) > 0.68 else 0
	if not b:
		v.maat = 1.1
		v.T = D.plat(Vector3(0, 0.6, 0), -26.0, 0.24)
		v.plaat(Vector3.ZERO, [[-4.8, -6.2], [-1.4, -6.5], [0.2, -6.0], [4.9, -6.4], [5.0, 2.0], [4.7, 6.3], [0.6, 6.5], [-4.9, 6.2], [-4.6, 0.4]], 0.16, "geel", "vel", {"rond": 0.06, "toon": -1, "kl": kl})
	else: _boog(v, 6.6, 4.8, 0.068, 0.28, "geel", func(q: Vector3, n: Vector3) -> Variant: return kl.call(Vector3(-q.z, q.x, 0), n), 1.6, -1)

static func _schilderij(v: D.Vat, b: bool) -> void:        # de oprichters in hun boot. De boot is wit, met vier pootjes
	v.maat = 1.04
	v.hand = Vector3(2.0, 1.4, 4.4)
	v.T = D.stel(Vector3(0, 5.0, 0), Vector3(0.78, 0, -0.62), Vector3(0.58, 0.34, 0.74)) if not b else D.stel(Vector3(0, 0.9, 0), Vector3(0.86, 0, -0.50), Vector3(0.05, 1, 0.05))
	v.doos(Vector3.ZERO, Vector3(7.0, 5.6, 0.75), "goud", "lijst", {"rond": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(maxf(absf(q.x) - 6.0, absf(q.y) - 4.6)) < 0.18 else 0})
	v.doos(Vector3(0, 0, 0.62), Vector3(5.5, 4.1, 0.30), "water", "doek", {"rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		for k: float in [-1.0, 1.0]:                            # twee heren met hoge hoeden
			var p := Vector2(q.x - 1.7 * k, q.y)
			if absf(p.x) < 0.75 and p.y > 1.9 and p.y < 3.5 or absf(p.x) < 1.2 and absf(p.y - 1.8) < 0.24: return ["nacht", 3]
			if Vector2(p.x, p.y - 1.0).length() < 0.95: return ["bruin", 3] if k < 0.0 else ["steen", 3]
			if absf(p.x) < 1.15 and p.y > -0.9 and p.y < 0.3: return ["stof_r", 3] if k < 0.0 else ["groen_d", 3]
		if Vector2(q.x / 4.3, (q.y + 0.6) / 2.0).length() < 1.0 and q.y < -0.6: return ["room", 2 if q.y > -1.1 else 3]
		if q.y < -2.2 and q.y > -3.0 and absf(absf(q.x) - 2.4) < 0.42: return ["goud", 2]
		if q.y < -1.9: return 2 if fposmod(q.y + 0.3 * sin(q.x * 2.0), 0.9) < 0.3 else 1
		return ["room", 2] if Vector2((q.x - 3.4) / 1.5, (q.y - 3.0) / 0.6).length() < 1.0 else -2})
	v.doos(Vector3(0, -5.1, 0.85), Vector3(1.6, 0.42, 0.14), "koper", "plaatje", {"rond": 0.05})

static func _wafel(v: D.Vat) -> void:
	v.draai(Vector3.ZERO, [[0, 0], [0.35, 0], [2.35, 6.6], [2.0, 6.9], [0, 6.6]], "deeg", "hoorn", {"rond": 0.14, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y > 0.8: return 1
		var a := atan2(q.z, q.x) * 2.2
		return 2 if fposmod(a + q.y * 0.55, 1.15) < 0.28 or fposmod(a - q.y * 0.55, 1.15) < 0.28 else 0})
	v.ring(Vector3(0, 6.7, 0), 2.25, 0.42, "deeg", "hoorn", {"toon": -1})

static func _bolijs(v: D.Vat, m: Vector3, r: float, k: String, g: String) -> void:
	v.bol(m, Vector3(r, r * 1.10, r), k, g, {"toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if Ruis.vlek(q.x * 1.3 + 20.0, q.z * 1.3 + q.y * 0.8 + 9.0, 1.2, 4) > 0.72 else 0})
	for i in 7:                                      # een kraagje waar de bol op de vorige zit
		var a := TAU * i / 7.0 + 0.3
		v.bol(m + Vector3(cos(a) * r * 0.80, -r * 0.72, sin(a) * r * 0.80), Vector3(0.85, 0.75, 0.85), k, g, {"vloei": 0.6})

static func _hoorntje(v: D.Vat, b: bool) -> void:
	v.maat = 1.42
	v.hand = Vector3(0.4, 3.0, 0.4)
	if b: v.T = Transform3D(Basis(VOOR, -0.14 if v.tel == 0 else 0.10), Vector3.ZERO)
	_wafel(v)
	_bolijs(v, Vector3(0, 9.0, 0), 2.9, "roze", "bol")
	v.doos(Vector3(1.6, 11.6, -1.2), Vector3(0.28, 2.0, 0.95), "deeg", "koekje", {"rond": 0.1, "hoek": Vector3(0.1, 0.3, -0.35), "toon": 1})
	if b:
		v.T = Transform3D.IDENTITY
		D.druppels(v, Vector3.ZERO, [[9, 4], [-7, 7]] if v.tel == 0 else [[9, 10], [-7, 12]], "roze")

static func _hoorntje_toren(v: D.Vat, b: bool) -> void:   # alles wat op dat ene hoorntje zit is samen een ijsje
	v.maat = 0.85
	v.hand = Vector3(0.4, 3.0, 0.4)
	var zwaai := 0.0 if not b else (1.0 if v.tel == 0 else -1.0)
	_wafel(v)
	var m := Vector3(0, 8.9, 0)
	for i in 6:
		_bolijs(v, m, 2.75, ["roze", "room", "mint", "geel", "hout_d", "blauw"][i], "bol%d" % i)
		m += Vector3(0, 3.75, 0) + RECHTS * ([0.5, -0.9, 0.7, -0.5, 0.6, 0.0][i] + zwaai * 0.20 * i)
	v.bol(m + Vector3(0, -0.9, 0), Vector3(0.95, 1.05, 0.95), "rood", "kers")
	v.draad([m, m + Vector3(0.3, 1.4, -0.3)], 0.30, "groen_d", "steeltje", {"vloeiend": false})

static func _hoorntje_plasje(v: D.Vat, b: bool) -> void:  # het is niet meer bevroren
	v.maat = 1.50
	v.hand = Vector3(0.4, 3.0, 0.4)
	if b: v.T = Transform3D(Basis(VOOR, -0.18 if v.tel == 0 else 0.14), Vector3.ZERO)
	_wafel(v)
	v.bus(Vector3(0, 7.0, 0), 0.22, 2.1, 2.1, "roze", "plas", {"rond": 0.1, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -2 if Vector2(q.x - 0.5, q.z + 0.6).length() < 0.55 else 0})
	for q: Array in [[0.9, 3.9, 0.55], [2.3, 2.6, 0.48], [4.1, 4.4, 0.6]]:
		var uit := Vector3(cos(q[0]), 0, sin(q[0]))
		v.staf(uit * 2.45 + Vector3(0, 6.9, 0), uit * lerpf(0.5, 2.5, q[1] / 6.7) + Vector3(0, q[1], 0), q[2] * 0.9, q[2], "roze", "plas", {"vloei": 0.5})
	if not b: v.bol(Vector3(2.9, 0.1, 2.4), Vector3(2.5, 0.35, 1.9), "roze", "vlek", {"toon": -1})
	else:
		v.T = Transform3D.IDENTITY
		D.druppels(v, Vector3.ZERO, [[6, 2], [-5, 7], [2, 11]] if v.tel == 0 else [[6, 8], [-5, 12], [2, 5]], "roze")

static func _frietzak(v: D.Vat, b: bool) -> void:          # leeg, op een likje mayonaise na. Boven je hoofd staat hij rechtop, met de punt op je kruin: omgekeerd is het een feestmuts
	v.maat = 1.12
	v.hand = Vector3(1.0, 2.4, 2.4)
	v.T = D.stel(Vector3(-1.6, 2.7, 1.6), Vector3(0.92, 0.06, -0.38), Vector3(0.38, 0.1, 0.92)) if not b else D.stel(Vector3(0, 4.2, 0), Vector3(0.06, 1.0, -0.06), Vector3(1, 0, 0))
	var uit := v.T.basis.x
	v.draai(Vector3(-4.4, 0, 0), [[0, 0], [0.7, 0], [4.2, 9.6], [3.9, 9.9], [0.4, 1.0], [0, 1.0]], "room", "zak", {"as": LANGS, "rond": 0.12, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if Vector2(q.x, q.z).length() < 0.36 * q.y + 0.42: return 2 if n.dot(uit) < 0.9 else 1
		return ["rood", 3] if posmod(floori(atan2(q.z, q.x) / TAU * 14.0), 2) == 0 else 0})
	v.bol(Vector3(3.4, -2.3, 1.0), Vector3(1.3, 0.8, 1.1), "room", "mayo", {"toon": -2})

static func _brilletje(v: D.Vat, b: bool) -> void:         # klein, rond en van goud
	v.maat = 1.02
	v.hand = Vector3(2.6, 1.6, 2.6)
	v.T = Transform3D(Basis(Vector3(0.80, 0, -0.60), Vector3.UP, Vector3(0.80, 0, -0.60).cross(Vector3.UP)), Vector3(0.6, 3.0, 0.8)) if not b else Transform3D(Basis(Vector3(0.74, 0.02, -0.67).normalized(), Vector3(0.0, 1, 0.0), Vector3(0.67, 0, 0.74)) * Basis(Vector3.RIGHT, -0.45), Vector3(0, 1.6, 0))
	var rond := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
	for k: float in [-1.0, 1.0]:
		v.bus(Vector3(3.4 * k, 0, 0), 0.14, 2.5, 2.5, "glas", "glas%d" % int(k), {"as": rond, "rond": 0.05, "toon": -2, "rek": Vector3(1, 1, 1.2), "kl": func(q: Vector3, _n: Vector3) -> Variant: return -2 if absf(q.x - q.z - 0.6) < 0.5 else 0})
		v.ring(Vector3(3.4 * k, 0, 0), 2.55, 0.36, "goud", "rand%d" % int(k), {"as": rond, "rek": Vector3(1, 1, 1.2)})
		v.draad([Vector3(5.9 * k, 0.6, -0.2), Vector3(6.1 * k, 0.7, -3.5), Vector3(6.0 * k, 0.5, -6.2), Vector3(5.8 * k, -1.2, -7.6)], 0.32, "goud", "poot%d" % int(k))
	v.draad([Vector3(-0.9, 0.5, 0), Vector3(0, 1.2, 0.1), Vector3(0.9, 0.5, 0)], 0.34, "goud", "brug")

static func _petje(v: D.Vat, b: bool) -> void:             # van Reiger: hij legt het op een paal, en gaat het water in
	v.maat = 1.22
	v.hand = Vector3(3.6, 1.0, 3.6)
	if b: v.T = Transform3D(Basis(VOOR, -0.08), Vector3(0, -0.2, 0))
	v.draai(Vector3(0, 0, 0), [[0, 0.2], [5.2, 0.2], [5.15, 2.4], [6.1, 4.7], [5.8, 5.5], [3.0, 6.0], [0, 6.1]], "blauw_d", "pet", {"rond": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if q.y > 1.0 and q.y < 2.0 and Vector2(q.x, q.z).length() > 4.4: return ["goud", 2 if q.y > 1.5 else 3]
		return 1 if q.y < 1.0 and Vector2(q.x, q.z).length() > 4.4 else 0})
	v.bol(Vector3(4.3, 0.35, 2.7), Vector3(3.5, 0.62, 4.3), "nacht", "klep", {"hoek": Vector3(0, -0.57, -0.20)})
	v.bol(Vector3(4.9, 3.1, 3.1), Vector3(0.9, 1.0, 0.9), "goud", "knoop", {"toon": -1})

static func _regenjas(v: D.Vat, b: bool) -> void:          # geel, met een capuchon
	v.maat = 1.02
	v.hand = Vector3(2.6, 1.0, 5.0)
	if not b:
		v.T = D.plat(Vector3(0, 1.0, 0), -38.0, 0.34)
		v.plaat(Vector3.ZERO, D.rondom([[-4.6, -7.6], [0, -7.9], [4.6, -7.6], [3.9, -1.0], [3.7, 3.4], [1.9, 4.6], [-1.9, 4.6], [-3.7, 3.4], [-3.9, -1.0]], 3), 0.62, "geel", "lijf", {"rond": 0.45, "kl": func(q: Vector3, _n: Vector3) -> Variant:
			if absf(q.x) < 0.22: return 2
			return 1 if absf(q.y + 5.9) < 0.20 or absf(absf(q.x) - 2.3) < 1.25 and absf(q.y + 2.6) < 0.18 else 0})
		for k: float in [-1.0, 1.0]: v.staf(Vector3(3.6 * k, 2.8, 0), Vector3(6.7 * k, -3.2, 0.2), 1.45, 1.2, "geel", "mouw%d" % int(k))
		v.bol(Vector3(0, 6.0, 0.3), Vector3(2.9, 2.5, 1.5), "geel", "capuchon")
		v.bol(Vector3(0, 5.4, 1.6), Vector3(1.8, 1.7, 1.0), "nacht", "capuchon", {"weg": true, "toon": 0})
		for y: float in [3.0, 0.8, -1.4, -3.6]: v.stempel(Vector3(0.6, y, 1.1), ["ld"], {"l": ["hout_d", 2], "d": ["hout_d", 5]}, {"diep": 1.4})
	else:
		_boog(v, 5.8, 4.6, 0.075, 0.9, "geel", func(q: Vector3, _n: Vector3) -> Variant: return 2 if absf(q.x) < 0.2 else 0, 1.4)
		for k: float in [-1.0, 1.0]: v.staf(Vector3(5.6 * k, -1.2, 1.0), Vector3(6.5 * k, -7.4, 1.6), 1.45, 1.15, "geel", "mouw%d" % int(k))
		v.bol(Vector3(0, 2.6, 0.6), Vector3(3.2, 2.7, 3.0), "geel", "capuchon")

static func _papier(v: D.Vat, b: bool) -> void:            # leeg: daar kun je zelf iets op zetten
	v.maat = 1.1
	v.hand = Vector3(2.6, 0.6, 5.0)
	var kl := func(q: Vector3, n: Vector3) -> Variant: return 1 if absf(n.y) < 0.35 else 0
	if not b:
		v.T = D.plat(Vector3(0, 0.6, 0), -28.0, 0.22)
		v.plaat(Vector3.ZERO, [[-5.0, -6.6], [3.0, -6.6], [5.0, -4.6], [5.0, 6.6], [-5.0, 6.6]], 0.14, "room", "vel", {"rond": 0.05, "kl": kl})
		v.plaat(Vector3(0, 0, 0.3), [[3.0, -6.6], [5.0, -4.6], [3.2, -4.8]], 0.12, "papier", "hoekje", {"rond": 0.05, "toon": 1})
	else: _boog(v, 6.8, 4.9, 0.070, 0.26, "room", kl, 1.6)

static func _spijker(v: D.Vat, b: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(-2.0, 1.0, 1.4)
	v.T = D.stel(Vector3(0, 1.0, 0), Vector3(0.86, 0, -0.51), Vector3(0, 1, 0)) if not b else D.stel(Vector3(0, 9.0, 0), Vector3(0.04, -1, -0.04), Vector3(0.7, 0.1, 0.7))
	v.draai(Vector3.ZERO, [[0, -8.2], [1.9, -8.2], [2.0, -7.8], [1.9, -7.4], [0.85, -7.2], [0.80, 5.8], [0.1, 8.6], [0, 8.6]], "staal", "spijker", {"as": LANGS, "rond": 0.12, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if q.y < -5.0 and q.y > -7.0 and fposmod(q.y, 0.9) < 0.36 else 0})

static func _mat(v: D.Vat, b: bool) -> void:               # om je voeten op te vegen. Of over
	v.maat = 1.0
	v.hand = Vector3(3.0, 0.8, 4.4)
	var kl := func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) < 0.35: return 1
		if absf(q.x) > 6.3 or absf(q.y) > 3.9: return ["stof_r", 3]
		return 1 if Ruis.punt(floori(q.x * 1.8), floori(q.y * 1.8), 5) < 0.34 else (-1 if Ruis.punt(floori(q.x * 1.8), floori(q.y * 1.8), 6) < 0.16 else 0)
	if not b:
		v.T = D.plat(Vector3(0, 0.6, 0), -24.0, 0.10)
		v.doos(Vector3.ZERO, Vector3(7.2, 4.8, 0.55), "hout", "mat", {"rond": 0.2, "toon": 1, "kl": kl})
	else: _boog(v, 7.0, 4.8, 0.040, 1.0, "hout", func(q: Vector3, n: Vector3) -> Variant: return kl.call(Vector3(q.x, q.z, 0), n), 1.0, 1)
