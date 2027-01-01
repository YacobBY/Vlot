# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Nog meer voor de tas van Tenzij, in beeld/tas7b.png + .json: wat de veertig straatborden (verhalen/uitgeschreven/tenzij-borden.md) en de drie verhalen nog meer in je poten leggen.
## `bak.sh tas7b`. Zelfde namen en zelfde gereedschap als tas7.gd: <naam>, <naam>#boven, <naam>#tas, en `anker` met de hand. Lees eerst wat daar bovenin staat.
## Vlug kijken: TAS7=bal,bezem BAK_UIT=<map> ./bak.sh tas7b
const D := preload("res://onderdelen/tas7.gd")
const Ruis := preload("res://kern/ruis.gd")
const RECHTS := D.RECHTS
const VOOR := D.VOOR
const LANGS := D.LANGS

const BEWEEGT := ["badkuip", "gieter", "wekker", "hengel", "laars", "friet", "zeep", "bal", "sjaal"]
const SCHUIN := {"bezem": 46, "hamer": 40, "stok": 44, "bot": 34, "veer": 30, "wortel": 30, "schepnet": 40, "toeter": 24}

static func dingen() -> Dictionary:
	return {
		"badkuip": _badkuip, "bal": _bal, "bezem": _bezem, "brood": _brood, "krant": _krant, "hamer": _hamer, "karretje": _karretje, "tegel": _tegel,
		"stok": _stok, "klompen": _klompen, "pet": _pet, "laars": _laars, "formulier": _formulier, "friet": _friet, "hengel": _hengel, "lijst": _lijst,
		"bot": _bot, "doos": _doos, "gieter": _gieter, "wekker": _wekker, "bril": _bril, "toeter": _toeter, "schoenen": _schoenen, "wortel": _wortel,
		"veer": _veer, "zeep": _zeep, "bord": _bord, "schepnet": _schepnet, "slee": _slee, "sjaal": _sjaal, "stopbord": _stopbord, "rolplank": _rolplank,
		"diploma": _diploma, "kaartje": _kaartje,
	}

static func bak(uit: String) -> void: D.vel(uit, "tas7b", dingen(), BEWEEGT, SCHUIN)

## Ondersteboven, `hoog` maten boven de kop, met een slag van `draai`.
static func _om(hoog: float, draai := 0.0, scheef := 0.0) -> Transform3D: return Transform3D(Basis(RECHTS, PI + scheef) * Basis(Vector3.UP, draai), Vector3(0, hoog, 0))

static func _badkuip(v: D.Vat, b: bool) -> void:
	v.hand = Vector3(6.2, 6.8, -2.4)
	if b: v.T = _om(6.4, 0.0, -0.06)
	var as_ := Basis(RECHTS, Vector3.UP, RECHTS.cross(Vector3.UP))
	if not b: as_ = Basis(Vector3.UP, 0.14) * as_
	v.draai(Vector3.ZERO, [[0, 1.0]] + D.lijn([[2.6, 1.0], [3.9, 1.9], [4.5, 4.0], [4.7, 6.6]]) + [[5.2, 6.8], [5.2, 7.5], [4.3, 7.5], [3.9, 4.0], [3.2, 2.4], [0, 1.9]], "room", "kuip", {"as": as_, "rek": Vector3(1.62, 1.0, 1.0), "rond": 0.12, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if Vector2(q.x, q.z).length() < 4.35 and q.y > 1.5 and q.y < 7.2 and n.dot(Vector3(as_ * Vector3(q.x, 0, q.z))) < 0.0: return 2
		return ["blauw", 3] if absf(q.y - 5.4) < 0.30 and not b or (b and absf(q.y - 5.4) < 0.30) else 0})
	for k: float in [-1.0, 1.0]: for i: float in [-1.0, 1.0]: v.bol(as_ * Vector3(4.9 * k, 0.7, 2.6 * i), Vector3(1.05, 1.0, 1.05), "goud", "poot%d%d" % [int(k), int(i)])
	v.draad([as_ * Vector3(7.6, 6.4, 0), as_ * Vector3(7.7, 9.6, 0), as_ * Vector3(6.6, 10.6, 0), as_ * Vector3(5.5, 9.8, 0), as_ * Vector3(5.4, 9.0, 0)], 0.52, "goud", "kraan")
	v.staf(as_ * Vector3(7.6, 8.4, -1.3), as_ * Vector3(7.6, 8.4, 1.3), 0.5, 0.5, "goud", "kraan")
	if b:
		v.T = Transform3D.IDENTITY
		D.druppels(v, Vector3.ZERO, [[-22, 9], [-10, 13], [20, 10], [9, 16], [-17, 19]] if v.tel == 0 else [[-22, 15], [-10, 19], [20, 16], [8, 9], [-15, 10]])

static func _bal(v: D.Vat, b: bool) -> void:
	v.hand = Vector3(3.6, 4, 3.6)
	var as_ := Basis(RECHTS, 0.5) * Basis(Vector3.UP, 0.55) * Basis(Vector3(1, 0, 1).normalized(), 0.35) if not b else Basis(RECHTS, -0.4) * Basis(Vector3(1, 0, 1).normalized(), -0.5 + 0.55 * v.tel)
	v.bol(Vector3(0, 7.0 if not b else 6.6, 0), Vector3(5.7, 7.0, 5.7), "wit", "bal", {"kl": func(q: Vector3, n: Vector3) -> Variant:
		var p := as_ * Vector3(q.x / 5.7, q.y / 7.0, q.z / 5.7)
		if p.y > 0.93 or p.y < -0.93: return ["room", 2]
		var i := posmod(floori(atan2(p.z, p.x) / TAU * 6.0), 6)
		return [["rood", 3], ["room", 2], ["blauw_d", 2], ["room", 2], ["geel", 3], ["room", 2]][i]})

static func _bezem(v: D.Vat, b: bool) -> void:
	v.maat = 0.88
	v.hand = Vector3(-3.4, 2.4, 1.8)
	v.T = D.stel(Vector3(0.6, 2.0, -0.6), Vector3(0.84, -0.03, -0.54), Vector3(0.1, 1, 0.1)) if not b else D.stel(Vector3(-0.6, 1.3, 0.6), Vector3(0.70, 0.06, -0.71), Vector3(0.45, 0.8, 0.45))
	v.staf(Vector3(-11.6, 0, 0), Vector3(6.0, 0, 0), 0.60, 0.60, "hout", "steel", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["stof_r", 3] if q.x < -10.0 else 0})
	v.doos(Vector3(6.6, 0, 0), Vector3(0.95, 3.5, 1.15), "stof_r", "kop", {"rond": 0.3})
	v.plaat(Vector3.ZERO, [[7.4, -3.3], [7.4, 3.3], [11.4, 4.3], [11.9, 2.0], [11.4, 0.4], [12.0, -1.6], [11.3, -4.3]], 0.95, "deeg", "haren", {"rond": 0.25, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if fposmod(q.y * (1.0 - (q.x - 7.4) * 0.05) + 0.3, 1.1) < 0.36 else (-1 if q.x > 10.6 else 0)})

static func _brood(v: D.Vat, b: bool) -> void:
	v.hand = Vector3(2.4, 1.6, 4.4)
	v.T = D.stel(Vector3(0, 3.0, 0), Vector3(0.90, 0, -0.44), Vector3(0, 1, 0)) if not b else D.stel(Vector3(0, 2.6, 0), Vector3(0.70, -0.06, -0.71), Vector3(0, 1, 0))
	var kl := func(q: Vector3, n: Vector3) -> Variant:
		var s := fposmod(q.x + q.y * 0.55 + 1.3, 3.3)
		if q.z > 0.7 and absf(q.y) < 2.7 and s < 0.95: return ["deeg", 2]
		return 1 if n.y < 0.1 and q.z < -1.0 else 0
	v.bol(Vector3(0, 0, 0), Vector3(8.0, 4.0, 3.5), "korst", "brood", {"kl": kl})
	if b: v.T = Transform3D.IDENTITY
	v.stempel(Vector3(0, 0, 0), ["k....", "..k.k", "....."], {"k": ["korst", 4]}, {"vrij": true, "rand": false, "schuif": Vector2i(19, 9) if b else Vector2i(16, 10)})

static func _krant(v: D.Vat, b: bool) -> void:
	v.hand = Vector3(2.4, 1.0, 5.0)
	var regels := func(x: float, y: float, kol: float) -> Variant:      # streepjes, geen letters
		return 3 if fposmod(y, 1.15) < 0.42 and absf(x) < kol * (0.92 if fposmod(floorf(y / 1.15) * 0.37, 1.0) < 0.7 else 0.6) else 0
	if not b:
		v.maat = 1.04
		v.T = D.plat(Vector3(0, 0.9, 0), -26.0, 0.14)
		v.doos(Vector3(0, 0, 0), Vector3(5.2, 6.0, 0.62), "room", "krant", {"rond": 0.2, "toon": 0, "kl": func(q: Vector3, n: Vector3) -> Variant:
			if n.dot(v.T.basis.z) < 0.7: return 1 if fposmod(q.z, 0.5) < 0.25 else 0
			if q.y > 3.3: return ["oog", 3] if absf(q.y - 4.3) < 0.55 and absf(q.x) < 4.0 and fposmod(q.x + 4.0, 2.3) < 1.8 else 0
			if q.y > 2.6 and q.y < 2.95: return 4
			if q.y < 2.0 and q.y > -2.2 and q.x < 0.2 and q.x > -4.4: return ["steen", 4 if Vector2(q.x + 2.1, (q.y + 1.0) * 0.9).length() < 1.5 else 2]
			return regels.call(q.x - 2.6, q.y, 1.9) if q.x > 0.6 else (regels.call(q.x + 2.1, q.y, 2.3) if q.y < -2.6 else 0)})
	else:                                          # boven je hoofd is het een steek
		v.T = D.stel(Vector3(0, -0.6, 0), Vector3(0.72, 0, -0.69), Vector3(0.69, 0.10, 0.72))
		for k: float in [-1.0, 1.0]:
			v.plaat(Vector3(0, 0, 0.9 * k), [[-7.4, 0.2], [7.4, 0.2], [0, 10.6]], 0.24, "room", "vel%d" % int(k), {"rond": 0.1, "as": Basis(Vector3.RIGHT, -0.16 * k), "kl": func(q: Vector3, _n: Vector3) -> Variant: return regels.call(q.x, q.y + 0.3, 6.6 - q.y * 0.72) if q.y > 3.4 and q.y < 8.4 else 0})
			v.plaat(Vector3(0, 0, 1.6 * k), [[-7.2, -0.2], [7.2, -0.2], [6.5, 2.6], [-6.5, 2.6]], 0.24, "room", "omslag%d" % int(k), {"rond": 0.1, "toon": -1})

static func _hamer(v: D.Vat, b: bool) -> void:
	v.maat = 1.06
	v.hand = Vector3(-3.4, 1.8, 2.0)
	v.T = D.stel(Vector3(-1.4, 1.7, 1.2), Vector3(0.84, 0, -0.54), Vector3(0.3, 1, 0.3)) if not b else D.stel(Vector3(0, 1.0, 0), Vector3(0.05, 1, -0.05), Vector3(0.7, 0.1, 0.7))
	var o := 0.0 if not b else 7.6
	v.staf(Vector3(o - 7.6, 0, 0), Vector3(o + 7.0, 0, 0), 0.95, 0.70, "hout", "steel", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["stof_r", 3] if q.x < o - 2.4 else 0})
	v.doos(Vector3(o + 7.4, 0.6, 0), Vector3(1.35, 2.2, 1.3), "staal", "kop", {"rond": 0.3})
	v.bus(Vector3(o + 7.4, -2.6, 0), 0.9, 1.75, 1.55, "staal", "slag", {"rond": 0.25})
	v.plaat(Vector3.ZERO, [[o + 6.4, 2.6], [o + 8.5, 2.6], [o + 7.6, 5.4], [o + 6.0, 6.0]], 0.9, "staal", "klauw", {"rond": 0.2})

static func _karretje(v: D.Vat, b: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(9.0, 8.6, -1.0)
	if b: v.T = _om(6.6, 0.35)
	for x: float in [-4.6, 4.6]: for z: float in [-3.9, 3.9]:
		v.bus(Vector3(x, 2.1, z), 0.55, 2.1, 2.1, "nacht", "wiel%d%d" % [int(x), int(z)], {"as": Basis(Vector3.RIGHT, PI / 2), "rond": 0.25, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["geel", 3] if Vector2(q.x, q.z).length() < 1.1 else 0})
	v.doos(Vector3(0, 3.5, 0), Vector3(6.8, 0.55, 3.5), "stof_r", "bodem", {"rond": 0.14})
	for q: Array in [[Vector3(0, 5.3, 3.4), Vector3(6.8, 1.5, 0.34)], [Vector3(0, 5.3, -3.4), Vector3(6.8, 1.5, 0.34)], [Vector3(6.7, 5.3, 0), Vector3(0.34, 1.5, 3.5)], [Vector3(-6.7, 5.3, 0), Vector3(0.34, 1.5, 3.5)]]:
		v.doos(q[0], q[1], "stof_r", "bak", {"rond": 0.14, "kl": func(p: Vector3, _n: Vector3) -> Variant: return 1 if absf(p.y - 0.1) < 0.18 else 0})
	v.staf(Vector3(7.0, 3.6, 0), Vector3(11.0, 8.6, 0) if not b else Vector3(12.4, 5.0, 0), 0.42, 0.42, "ijzer", "stang")
	v.staf(Vector3(11.0, 8.7, -1.5) if not b else Vector3(12.5, 5.1, -1.5), Vector3(11.0, 8.7, 1.5) if not b else Vector3(12.5, 5.1, 1.5), 0.55, 0.55, "hout_d", "greep")

static func _tegel(v: D.Vat, b: bool) -> void:             # de gele tegel waar je op moet staan
	v.hand = Vector3(3, 0.8, 5.4)
	v.T = Transform3D(Basis(Vector3.UP, 0.16), Vector3(0, 1.0, 0)) if not b else Transform3D(Basis(Vector3.UP, 0.30) * Basis(VOOR, 0.05), Vector3(0, 0.7, 0))
	v.doos(Vector3.ZERO, Vector3(5.9, 0.95, 5.9), "geel", "tegel", {"rond": 0.22, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y < 0.7: return 1
		if absf(maxf(absf(q.x), absf(q.z)) - 4.7) < 0.22: return 2
		for k: float in [-1.0, 1.0]:                       # twee voetjes: hier sta je
			var p := Vector2(q.x + q.z, q.z - q.x) * 0.7071 - Vector2(0.2, 1.5 * k)
			if Vector2((p.x + 0.5) / 1.5, p.y / 0.95).length() < 1.0 or Vector2((p.x - 1.9) / 0.75, p.y / 0.85).length() < 1.0: return ["deeg", 5]
		return -1 if Ruis.punt(floori(q.x), floori(q.z), 3) < 0.08 else 0})

static func _stok(v: D.Vat, b: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(-3.6, 1.6, 2.4)
	v.T = D.stel(Vector3(0, 1.3, 0), Vector3(0.84, 0, -0.54), Vector3(0, 1, 0)) if not b else D.stel(Vector3(0, 1.1, 0), Vector3(0.70, 0.05, -0.71), Vector3(0, 1, 0))
	v.draad([Vector3(-9.4, -0.6, 0), Vector3(-5.0, 0.2, 0.2), Vector3(-0.4, -0.2, 0), Vector3(4.6, 0.5, 0.2), Vector3(9.2, -0.1, 0)], 0.78, "hout_d", "stok", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if Ruis.vlek(q.x + 30.0, q.y * 4.0 + q.z * 4.0, 1.1, 5) > 0.68 else 0})
	v.bol(Vector3(-9.8, -0.6, 0), Vector3(0.5, 0.7, 0.7), "hout", "snee")
	v.staf(Vector3(3.4, 0.4, 0.2), Vector3(5.8, 2.6, 1.0), 0.50, 0.34, "hout_d", "twijg")
	v.staf(Vector3(-3.6, 0.1, 0.2), Vector3(-5.0, -2.2, 0.6), 0.48, 0.34, "hout_d", "twijg")
	v.bol(Vector3(7.2, 3.6, 1.4), Vector3(1.9, 1.0, 0.35), "groen", "blad", {"hoek": Vector3(0, 0, 0.5)})
	v.bol(Vector3(6.3, 4.4, 1.2), Vector3(1.6, 0.9, 0.35), "groen_d", "blad2", {"hoek": Vector3(0, 0, 1.5)})

static func _klompen(v: D.Vat, b: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(3.6, 2, 3.0)
	var i := 0
	for q: Array in ([[Vector3(-0.2, 0, -3.4), 0.10], [Vector3(0.6, 0, 3.2), -0.16]] if not b else [[Vector3(-4.2, 0, 2.6), 0.75], [Vector3(3.4, 0, -3.0), 0.30]]):
		v.T = Transform3D(Basis(Vector3.UP, q[1]), q[0])
		var g := "klomp%d" % i
		var kl := func(p: Vector3, n: Vector3) -> Variant: return 0
		v.bol(Vector3(1.8, 1.9, 0), Vector3(4.9, 2.4, 2.5), "geel", g, {"vloei": 1.4})
		v.bol(Vector3(5.6, 3.0, 0), Vector3(1.6, 1.3, 1.3), "geel", g, {"vloei": 2.2, "hoek": Vector3(0, 0, 0.7)})
		v.bol(Vector3(-2.6, 2.4, 0), Vector3(3.0, 3.0, 2.4), "geel", g, {"vloei": 1.6})
		v.bol(Vector3(-2.4, 4.9, 0), Vector3(2.9, 2.5, 1.7), "hout", g, {"weg": true, "toon": 2})
		v.doos(Vector3(1, -2.0, 0), Vector3(9, 2.05, 5), "", g, {"weg": true, "rond": 0.0})
		v.stempel(Vector3(3.6, 4.1, 0.6), [".r.r.", "r.r.r", ".g.g."], {"r": ["rood", 3], "g": ["groen_d", 3]}, {"diep": 1.6})
		i += 1

static func _pet(v: D.Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(4.4, 1.2, 3.0)
	v.T = Transform3D(Basis(Vector3.UP, -0.35), Vector3.ZERO) if not b else Transform3D(Basis(VOOR, 0.14) * Basis(Vector3.UP, -0.35), Vector3(0.2, -1.8, -0.2))
	var kl := func(q: Vector3, n: Vector3) -> Variant:
		var a := atan2(q.z, q.x) / TAU * 6.0
		return 1 if absf(a - roundf(a)) < 0.045 * 5.0 / maxf(0.6, Vector2(q.x, q.z).length()) and q.y > 0.5 else 0
	v.bol(Vector3(-0.6, 1.4, 0), Vector3(5.4, 5.0, 5.2), "blauw_d", "bol", {"kl": kl})
	v.doos(Vector3(0, -4.0, 0), Vector3(12, 4.1, 12), "", "bol", {"weg": true, "rond": 0.0})
	v.bol(Vector3(4.6, 0.9, 0), Vector3(4.8, 0.75, 4.2), "blauw_d", "klep", {"hoek": Vector3(0, 0, -0.14), "toon": 1})
	v.bus(Vector3(-0.6, 1.0, 0), 0.75, 5.45, 5.35, "nacht", "band", {"rond": 0.2})
	v.bol(Vector3(-0.6, 6.5, 0), Vector3(0.9, 0.6, 0.9), "geel", "knoopje")

static func _laars(v: D.Vat, b: bool) -> void:             # een linker
	v.maat = 1.12
	v.hand = Vector3(-2.0, 10.4, 1.4)
	if b: v.T = Transform3D(Basis(RECHTS, PI - 0.06) * Basis(Vector3.UP, 2.2), Vector3(0.4, 11.6, -0.4))
	v.draai(Vector3(-2.4, 0, 0), D.lijn([[0, 0.9], [2.4, 0.9], [2.7, 3.0], [2.6, 7.0], [3.1, 11.0]]) + [[3.5, 11.1], [3.5, 12.1], [2.7, 12.1], [2.2, 7.0], [0, 6.6]], "groen_d", "schacht", {"rond": 0.14, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["groen", 3] if q.y > 11.0 and Vector2(q.x, q.z).length() > 2.7 else (2 if Vector2(q.x, q.z).length() < 2.6 and q.y > 7.0 else 0)})
	v.bol(Vector3(1.4, 2.2, 0), Vector3(4.7, 2.5, 2.7), "groen_d", "voet", {"vloei": 1.4})
	v.bol(Vector3(-2.0, 2.4, 0), Vector3(2.8, 2.6, 2.6), "groen_d", "voet", {"vloei": 1.4})
	v.doos(Vector3(0, -2.6, 0), Vector3(12, 3.0, 8), "", "voet", {"weg": true, "rond": 0.0})
	v.doos(Vector3(0.7, 0.6, 0), Vector3(5.5, 0.65, 2.7), "hout_d", "zool", {"rond": 0.5, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if fposmod(q.x, 1.3) < 0.4 and q.y < 0.1 else 0})
	if b:
		v.T = Transform3D.IDENTITY
		D.druppels(v, Vector3.ZERO, [[-3, 12], [5, 9], [1, 18]] if v.tel == 0 else [[-3, 17], [5, 14], [0, 9]])

static func _formulier(v: D.Vat, b: bool) -> void:
	v.hand = Vector3(2.6, 0.6, 5.0)
	var vel := func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) < 0.35: return 1
		if absf(maxf(absf(q.x) - 4.0, absf(q.y) - 5.6)) < 0.20 and absf(q.x) < 4.3 and absf(q.y) < 5.9: return ["blauw", 3]
		if Vector2(q.x - 2.0, (q.y + 3.9) * 0.9).length() < 1.25: return ["rood", 3] if Vector2(q.x - 2.0, (q.y + 3.9) * 0.9).length() > 0.75 or absf(q.y + 3.9) < 0.2 else 0      # een stempel
		if q.y > 3.4 and q.y < 4.4 and absf(q.x) < 2.6: return ["oog", 3]
		if q.y < 2.7 and q.y > -2.6 and fposmod(q.y + 0.2, 1.5) < 0.42: return 3 if q.x > -3.2 and q.x < (3.2 if fposmod(floorf((q.y + 0.2) / 1.5) * 0.37, 1.0) < 0.6 else 1.0) else 0
		return 0
	if not b:
		v.maat = 1.1
		v.T = D.plat(Vector3(0, 0.6, 0), -30.0, 0.22)
		v.doos(Vector3.ZERO, Vector3(5.0, 6.6, 0.16), "papier", "vel", {"rond": 0.04, "toon": -1, "kl": vel})
	else:                                          # het vel buigt over je hoofd
		v.T = Transform3D(Basis(RECHTS, Vector3.UP, RECHTS.cross(Vector3.UP)), Vector3(0, 1.6, 0))
		var op: Array = []
		var onder: Array = []
		for i in 13:
			var x := -6.8 + i * 13.6 / 12.0
			op.append([x, 0.9 - 0.072 * x * x])
			onder.push_front([x, 0.9 - 0.072 * x * x - 0.28])
		v.plaat(Vector3.ZERO, op + onder, 4.9, "papier", "vel", {"rond": 0.04, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant: return vel.call(Vector3(-q.z, q.x * (1.0 + absf(q.x) * 0.012), 0), n)})

static func _friet(v: D.Vat, b: bool) -> void:
	v.maat = 1.14
	v.hand = Vector3(1.0, 4.0, 1.0)
	if b: v.T = Transform3D(Basis(VOOR, -0.20), Vector3(-0.2, 0.2, 0.2))
	v.draai(Vector3.ZERO, [[0, 0], [0.7, 0], [4.4, 9.4], [4.0, 9.5], [0, 7.6]], "room", "zak", {"rond": 0.12, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y > 0.6: return 2
		return ["rood", 3] if posmod(floori(atan2(q.z, q.x) / TAU * 14.0), 2) == 0 else 0})
	for i in 15:
		var a := i * 2.4
		var r := 0.55 + 3.2 * sqrt(i / 15.0)
		var uit := Vector3(cos(a), 0, sin(a))
		var hoog := 3.6 + Ruis.punt(i, 2, 7) * 2.6 - i * 0.08
		v.staf(uit * r + Vector3(0, 7.8, 0), uit * (r * 1.22) + Vector3(0, 9.0 + hoog, 0), 0.62, 0.60, "geel", "friet%d" % (i % 5), {"toon": [0, -1, 1][i % 3]})
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3.ZERO, ["g....", ".gg..", "..ggg", "....g"], {"g": ["geel", 3]}, {"vrij": true, "schuif": Vector2i(19, 9) if v.tel == 0 else Vector2i(21, 16)})

static func _hengel(v: D.Vat, b: bool) -> void:
	v.dun = true
	v.maat = 0.84
	v.hand = Vector3(-7.4, 3.4, 7.2)
	var p0 := Vector3(-8.0, 1.6, 8.0) if not b else Vector3(-8.2, 1.4, 8.2)
	var p1 := Vector3(6.6, 19.6, -6.6) if not b else Vector3(8.2, 3.4, -8.2)
	v.staf(p0, p0.lerp(p1, 0.24), 0.78, 0.66, "hout_d", "greep")
	v.draad([p0.lerp(p1, 0.22), p0.lerp(p1, 0.6) + Vector3(0, 0.3, 0), p1, p1 + Vector3(1.0, -0.9, -1.0)], 0.40, "deeg", "stok")
	v.bus(p0.lerp(p1, 0.28) + Vector3(0.6, -1.3, 0.6), 0.55, 1.25, 1.25, "staal", "molen", {"as": Basis(RECHTS, VOOR, RECHTS.cross(VOOR))})
	var e := p1 + Vector3(1.0, -0.9, -1.0)
	var zak := e + Vector3(0.4 if v.tel == 0 else -0.5, -11.0 if not b else -7.0, -0.4 if v.tel == 0 else 0.5)
	v.draad([e, e.lerp(zak, 0.5) + Vector3(0.2, 0, -0.2), zak], 0.14, "papier", "snoer")
	v.bol(zak + Vector3(0, -0.6, 0), Vector3(1.1, 1.4, 1.1), "rood", "dobber", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["room", 2] if q.y < -0.1 else 0})
	v.draad([zak + Vector3(0, -1.8, 0), zak + Vector3(0, -3.4, 0), zak + Vector3(0.6, -4.1, -0.6), zak + Vector3(1.1, -3.3, -1.1)], 0.22, "staal", "haak")

static func _lijst(v: D.Vat, b: bool) -> void:             # een plankje met een klem en een lijst erop
	v.maat = 1.06
	v.hand = Vector3(2.4, 0.8, 5.0)
	v.T = D.plat(Vector3(0, 0.8, 0), -34.0, 0.26) if not b else D.stel(Vector3(0, 0.7, 0), Vector3(0.56, 0.0, 0.83), Vector3(0.06, 1, 0.0))
	v.doos(Vector3.ZERO, Vector3(4.8, 6.6, 0.42), "hout", "plank", {"rond": 0.3})
	v.doos(Vector3(0, -0.5, 0.45), Vector3(4.0, 5.5, 0.16), "papier", "vel", {"rond": 0.04, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var r := fposmod(q.y + 0.1, 1.7)
		if absf(q.y) > 4.6: return 0
		if q.x < -2.0 and q.x > -3.2: return ["blauw_d", 3] if r < 1.0 and (r > 0.72 or r < 0.28 or q.x < -2.9 or q.x > -2.3) else 0
		return 3 if r > 0.25 and r < 0.70 and q.x > -1.5 and q.x < (3.0 if fposmod(floorf((q.y + 0.1) / 1.7) * 0.41, 1.0) < 0.5 else 1.4) else 0})
	v.doos(Vector3(0, 5.5, 0.7), Vector3(2.3, 0.8, 0.5), "staal", "klem", {"rond": 0.2})
	v.bol(Vector3(0, 6.6, 0.7), Vector3(0.95, 0.95, 0.55), "staal", "klem")

static func _bot(v: D.Vat, b: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(2.0, 1.4, 1.6)
	v.T = D.stel(Vector3(0, 1.6, 0), Vector3(0.84, 0, -0.54), Vector3(0.35, 1, 0.35)) if not b else D.stel(Vector3(0, 1.6, 0), Vector3(0.70, -0.05, -0.71), Vector3(0.4, 0.7, 0.4))
	v.staf(Vector3(-6.0, 0, 0), Vector3(6.0, 0, 0), 1.25, 1.25, "room", "bot", {"vloei": 1.0})
	for x: float in [-1.0, 1.0]: for y: float in [-1.0, 1.0]: v.bol(Vector3(7.0 * x, 1.75 * y, 0), Vector3(2.1, 2.1, 1.7), "room", "bot", {"vloei": 1.0})

static func _doos(v: D.Vat, b: bool) -> void:
	v.hand = Vector3(3.4, 3.4, 3.4)
	if b: v.T = Transform3D(Basis(RECHTS, PI) * Basis(Vector3.UP, 0.12), Vector3(0, 6.0, 0))
	else: v.T = Transform3D(Basis(Vector3.UP, 0.10), Vector3.ZERO)
	v.doos(Vector3(0, 4.0, 0), Vector3(5.4, 4.0, 4.8), "deeg", "doos", {"rond": 0.12, "toon": 1, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(q.z) < 0.7 and absf(q.x) > 5.2: return -1                   # plakband
		return 1 if fposmod(q.x + q.z * 0.5, 1.6) < 0.12 else 0})
	v.doos(Vector3(0, 4.9, 0), Vector3(4.9, 4.2, 4.3), "deeg", "doos", {"weg": true, "toon": 3, "rond": 0.0})
	for q: Array in [[Vector3(6.6, 7.9, 0), Vector3(1.9, 0.22, 4.6), -0.55], [Vector3(-6.6, 7.9, 0), Vector3(1.9, 0.22, 4.6), 0.55]]: v.doos(q[0], q[1], "deeg", "klep%d" % int(q[0].x), {"rond": 0.08, "hoek": Vector3(0, 0, q[2]), "toon": 0})
	for q: Array in [[Vector3(0, 7.9, 5.9), Vector3(5.2, 0.22, 1.7), 0.60], [Vector3(0, 7.9, -5.9), Vector3(5.2, 0.22, 1.7), -0.60]]: v.doos(q[0], q[1], "deeg", "klep%d" % int(q[0].z * 10), {"rond": 0.08, "hoek": Vector3(q[2], 0, 0), "toon": 0})

static func _gieter(v: D.Vat, b: bool) -> void:
	v.maat = 1.06
	v.hand = Vector3(-4.6, 9.6, 0)
	v.T = Transform3D(Basis(Vector3.UP, 0.35), Vector3(-1.0, 0, 0)) if not b else Transform3D(Basis(VOOR, -0.42) * Basis(Vector3.UP, 0.62), Vector3(-1.6, 2.0, 1.2))
	v.draai(Vector3.ZERO, [[0, 0], [4.0, 0], [4.2, 0.5], [3.9, 7.4], [4.1, 7.8], [3.5, 8.0], [3.2, 7.0], [0, 6.6]], "mint", "lijf", {"rond": 0.16, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["water", 2] if n.y > 0.8 and Vector2(q.x, q.z).length() < 3.2 and q.y > 5.0 else (1 if absf(q.y - 2.0) < 0.22 or absf(q.y - 6.0) < 0.22 else 0)})
	v.staf(Vector3(3.4, 2.0, 0), Vector3(9.4, 8.4, 0), 1.1, 0.72, "mint", "tuit")
	v.bus(Vector3(10.1, 9.1, 0), 0.5, 1.0, 1.9, "mint", "broes", {"as": Basis(Vector3.BACK, -0.80), "toon": -1})
	v.draad([Vector3(3.2, 7.8, 0), Vector3(1.4, 11.0, 0), Vector3(-3.0, 11.4, 0), Vector3(-6.0, 8.0, 0), Vector3(-5.4, 3.6, 0), Vector3(-3.8, 2.2, 0)], 0.58, "mint", "oor", {"toon": -1})
	if b:
		v.T = Transform3D.IDENTITY
		D.druppels(v, Vector3(7.6, 6.0, -6.0), [[-3, 4], [2, 6], [5, 2], [0, 12], [5, 11]] if v.tel == 0 else [[-2, 9], [3, 12], [5, 7], [-1, 3], [1, 17]])

static func _wekker(v: D.Vat, b: bool) -> void:
	v.maat = 1.12
	v.hand = Vector3(3.0, 5, 3.0)
	var scheef := (-0.14 if v.tel == 0 else 0.14) if b else 0.0
	v.T = Transform3D(Basis(Vector3(0.80, 0, 0.60), scheef), Vector3(0, 0.4, 0))
	var naar := Vector3(0.80, 0.10, 0.60).normalized()
	var x := Vector3.UP.cross(naar).normalized()
	var as_ := Basis(x, naar, x.cross(naar))
	v.bus(Vector3(0, 6.4, 0), 1.9, 5.0, 5.0, "rood", "kast", {"as": as_, "rond": 0.5, "rek": Vector3(1.0, 1.0, 1.18)})
	v.bus(Vector3(0, 6.4, 0) + naar * 1.7, 0.4, 4.0, 4.0, "room", "wijzerplaat", {"as": as_, "rond": 0.1, "toon": -1, "rek": Vector3(1.0, 1.0, 1.18), "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var p := Vector2(q.x, -q.z)
		var a := atan2(p.y, p.x) / TAU * 12.0
		if p.length() > 2.9 and p.length() < 3.6 and absf(a - roundf(a)) < 0.16: return 4
		if absf(p.x) < 0.34 and p.y > -0.4 and p.y < 2.6: return ["oog", 3]                                      # de grote wijzer
		if absf(p.y - p.x * 0.3) < 0.36 and p.x < 0.3 and p.x > -2.0: return ["oog", 3]                            # en de kleine
		return ["rood", 3] if p.length() < 0.6 else 0})
	for k: float in [-1.0, 1.0]:
		v.bol(Vector3(0, 12.6, 0) + x * 3.0 * k, Vector3(2.2, 1.9, 2.2), "goud", "bel%d" % int(k))
		v.doos(Vector3(0, 10.9, 0) + x * 3.0 * k, Vector3(3, 1.0, 3), "", "bel%d" % int(k), {"weg": true, "rond": 0.0})
		v.staf(Vector3(0, 2.2, 0) + x * 2.6 * k, Vector3(0, 0.2, 0) + x * 4.0 * k, 0.7, 0.6, "ijzer", "poot%d" % int(k))
	v.staf(Vector3(0, 11.8, 0), Vector3(0, 14.2, 0), 0.34, 0.34, "ijzer", "hamertje")
	v.bol(Vector3(0, 14.5, 0), Vector3(0.9, 0.9, 0.9), "ijzer", "hamertje")
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3(0, 11, 0), ["..l...................l..", ".l.....................l.", "l..l.................l..l", "..l...................l..", ".l.....................l."], {"l": ["geel", 2]}, {"vrij": true, "rand": false})

static func _bril(v: D.Vat, b: bool) -> void:
	v.maat = 1.2 if not b else 1.1
	v.hand = Vector3(3.0, 2.0, 3.0)
	v.T = Transform3D(Basis(Vector3(0.80, 0, -0.60), Vector3.UP, Vector3(0.80, 0, -0.60).cross(Vector3.UP)), Vector3(0.6, 3.1, 0.8)) if not b else Transform3D(Basis(Vector3(0.74, 0.02, -0.67).normalized(), Vector3(0.0, 1, 0.0), Vector3(0.67, 0, 0.74)) * Basis(Vector3.RIGHT, -0.45), Vector3(0, 1.6, 0))
	var rond := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
	for k: float in [-1.0, 1.0]:
		v.bus(Vector3(3.3 * k, 0, 0), 0.16, 2.3, 2.3, "glas", "glas%d" % int(k), {"as": rond, "rond": 0.05, "toon": -1, "rek": Vector3(1, 1, 1.2), "kl": func(q: Vector3, _n: Vector3) -> Variant: return -2 if absf(q.x - q.z - 0.6) < 0.5 else 0})
		v.ring(Vector3(3.3 * k, 0, 0), 2.45, 0.55, "rood", "rand%d" % int(k), {"as": rond, "rek": Vector3(1, 1, 1.2)})
		v.draad([Vector3(5.8 * k, 0.8, -0.2), Vector3(6.1 * k, 0.9, -3.5), Vector3(6.0 * k, 0.6, -6.5), Vector3(5.8 * k, -1.2, -8.2)], 0.48, "rood", "poot%d" % int(k))
	v.draad([Vector3(-1.1, 0.5, 0), Vector3(0, 1.1, 0.1), Vector3(1.1, 0.5, 0)], 0.5, "rood", "brug")

static func _toeter(v: D.Vat, b: bool) -> void:
	v.maat = 1.06
	v.hand = Vector3(-4.8, 3.4, 3.4)
	v.T = D.stel(Vector3(0.4, 3.0, -0.4), Vector3(0.88, 0.05, -0.47), Vector3(0.4, 0.2, 0.9)) if not b else D.stel(Vector3(0, 2.8, 0), Vector3(0.66, 0.34, -0.67), Vector3(0.67, 0.1, 0.66))
	var uit := v.T.basis.x
	v.bol(Vector3(-6.6, 0, 0), Vector3(3.3, 2.9, 2.9), "stof_r", "bal")
	v.bus(Vector3(-3.4, 0, 0), 0.5, 1.5, 1.3, "goud", "ring", {"as": LANGS})
	v.draai(Vector3(-3.2, 0, 0), [[0, 0]] + D.lijn([[0.9, 0], [1.0, 3.6], [1.6, 7.0], [3.0, 9.4], [4.6, 10.4]]) + [[4.7, 10.9]] + D.lijn([[4.0, 10.9], [2.3, 9.2], [1.0, 6.6]]) + [[0, 6.0]], "goud", "beker", {"as": LANGS, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.dot(uit) < 0.12 or q.y < 6.0: return 0
		return ["hout_d", 5] if Vector2(q.x, q.z).length() < 2.0 else 2})

static func _schoenen(v: D.Vat, b: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(3.6, 2, 3.0)
	var i := 0
	for q: Array in ([[Vector3(-0.2, 0, -3.4), 0.10], [Vector3(0.6, 0, 3.0), -0.14]] if not b else [[Vector3(-4.0, 0, 2.6), 0.70], [Vector3(3.2, 0, -3.0), 0.34]]):
		v.T = Transform3D(Basis(Vector3.UP, q[1]), q[0])
		var g := "schoen%d" % i
		v.bol(Vector3(2.6, 1.9, 0), Vector3(4.0, 2.2, 2.3), "stof_r" if i < 2 else "", g, {"vloei": 1.2})
		v.bol(Vector3(-2.4, 2.7, 0), Vector3(3.0, 3.1, 2.3), "stof_r", g, {"vloei": 1.6})
		v.bol(Vector3(-2.8, 5.6, 0), Vector3(2.3, 2.0, 1.6), "nacht", g, {"weg": true})
		v.doos(Vector3(0, -2.0, 0), Vector3(9, 2.9, 5), "", g, {"weg": true, "rond": 0.0})
		v.doos(Vector3(0.6, 0.65, 0), Vector3(5.9, 0.65, 2.35), "room", "zool%d" % i, {"rond": 0.5})
		v.vlek(Vector3(5.6, 1.9, 0), Vector3(1.7, 1.5, 2.2), "room", g)
		for k in 3: v.staf(Vector3(0.2 + k * 1.2, 4.1 - k * 0.42, -0.9), Vector3(0.5 + k * 1.2, 4.0 - k * 0.42, 1.0), 0.28, 0.28, "room", "veter%d" % i)
		i += 1

static func _wortel(v: D.Vat, b: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(-2.6, 2, 2.4)
	v.T = D.stel(Vector3(0.6, 2.0, -0.4), Vector3(0.88, 0, -0.47), Vector3(0, 1, 0)) if not b else D.stel(Vector3(0, 1.9, 0), Vector3(0.70, 0.0, -0.71), Vector3(0, 1, 0))
	v.draai(Vector3.ZERO, [[0, -4.6]] + D.lijn([[1.0, -4.5], [2.2, -3.6], [2.3, -1.0], [1.7, 3.0], [0.9, 7.0], [0.2, 9.4]]) + [[0, 9.5]], "oranje", "wortel", {"as": LANGS, "rond": 0.14, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if fposmod(q.y * 0.55 + Ruis.punt(floori(q.y * 0.55), 1, 3) * 0.3, 1.0) < 0.16 and atan2(q.z, q.x) * (1.0 if int(floor(q.y * 0.55)) % 2 else -1.0) > -0.4 else 0})
	for q: Array in [[0.0, 0.2, 5.2], [0.9, 1.5, 4.4], [-0.9, 1.3, 4.6], [0.5, -0.9, 4.6], [-0.5, -0.9, 4.2]]:
		v.staf(Vector3(-4.2, 0, 0), Vector3(-4.4 - q[2], q[1] * 1.6 + 0.4, q[0] * 2.0), 0.42, 0.62, "groen" if q[0] > 0.0 else "groen_d", "loof%d" % int(q[0] * 10.0))
		for k in 3: v.bol(Vector3(-4.8 - q[2] * (0.45 + k * 0.24), (q[1] * 1.6 + 0.4) * (0.45 + k * 0.24), q[0] * 2.0 * (0.45 + k * 0.24)), Vector3(0.9, 0.9, 1.1), "groen" if q[0] > 0.0 else "groen_d", "loof%d" % int(q[0] * 10.0))

static func _veer(v: D.Vat, b: bool) -> void:             # van Raaf: blauwzwart, met een glans en een paar happen eruit
	v.maat = 1.10
	v.hand = Vector3(-5.0, 1.2, 4.2)
	v.T = D.plat(Vector3(0, 1.6, 0), -52.0, 0.62) if not b else D.stel(Vector3(0.1, 0.4, -0.1), Vector3(0.22, 1, -0.22), Vector3(0.66, 0.1, 0.72))
	var o := 0.0 if not b else 9.0
	var k := 1.0 if not b else 0.8
	var omtrek := [[-5.4, -0.5], [-3.6, -1.7], [-1.0, -2.5], [0.4, -2.6], [0.9, -1.7], [1.7, -2.7], [4.0, -2.6], [6.6, -1.7], [8.6, -0.2], [9.4, 1.4], [7.6, 1.9], [4.6, 2.2], [3.6, 1.3], [3.1, 2.3], [0.0, 2.2], [-3.0, 1.5], [-5.2, 0.5]]
	for q: Array in omtrek:
		q[0] += o
		q[1] = (q[1] + 0.022 * (q[0] - o) * (q[0] - o) * 0.5) * k
	v.plaat(Vector3.ZERO, omtrek, 0.16, "nacht", "veer", {"rond": 0.16, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var m := q.y / k - 0.011 * (q.x - o) * (q.x - o)
		if absf(m) < 0.24: return ["blauw", 2]
		return 2 if fposmod((q.x - o) * 0.95 - absf(m) * 1.2, 1.5) < 0.30 else (["blauw_d", 4] if m > 0.3 else -1)})
	v.draad([Vector3(o - 5.0, 0.2 * k, 0), Vector3(o - 7.2, 0.5 * k, 0), Vector3(o - 9.0, 0.9 * k, 0)], 0.36, "room", "pen")

static func _zeep(v: D.Vat, b: bool) -> void:
	v.maat = 1.1
	v.hand = Vector3(2.0, 1.6, 3.6)
	v.T = Transform3D(Basis(Vector3.UP, 0.42), Vector3(0, 0, 0)) if not b else Transform3D(Basis(VOOR, -0.10) * Basis(Vector3.UP, 0.60), Vector3(0, -0.2, 0))
	v.doos(Vector3(0, 2.1, 0), Vector3(6.0, 2.1, 3.9), "roze", "zeep", {"rond": 1.7, "toon": -1, "kl": func(q: Vector3, n: Vector3) -> Variant:
		var r := Vector2(q.x / 3.9, q.z / 2.2).length()
		return 2 if n.y > 0.7 and absf(r - 1.0) < 0.10 else 0})
	for q: Array in [[4.6, 4.9, 2.2, 1.5], [6.4, 3.3, 3.2, 1.1], [3.0, 5.0, 3.0, 1.0], [-5.4, 4.3, -1.8, 1.3], [-4.0, 5.0, 0.6, 0.8]]: v.bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3] * 1.2, q[3]), "glas", "bel%d" % int(q[0] * 10.0), {"toon": -1, "kl": func(p: Vector3, n: Vector3) -> Variant: return -1 if n.dot(D.GLIM) > 0.8 else 0})
	if b:
		v.T = Transform3D.IDENTITY
		v.stempel(Vector3.ZERO, [".gg.", "gwgg", "gggg", ".gg."], {"g": ["glas", 2], "w": ["glas", 0]}, {"vrij": true, "schuif": Vector2i(20, 9) if v.tel == 0 else Vector2i(23, 3)})
		v.stempel(Vector3.ZERO, [".g.", "gwg", ".g."], {"g": ["glas", 2], "w": ["glas", 0]}, {"vrij": true, "schuif": Vector2i(-19, 8) if v.tel == 0 else Vector2i(-22, 1)})

static func _bord(v: D.Vat, b: bool) -> void:             # een bord om van te eten
	v.hand = Vector3(4.6, 1.0, 4.0)
	v.maat = 1.04
	if b: v.T = Transform3D(Basis(RECHTS, PI) * Basis(VOOR, 0.10), Vector3(0, 2.0, 0))
	v.draai(Vector3.ZERO, [[0, 0], [3.6, 0], [4.2, 0.5], [7.2, 1.5], [7.3, 1.9], [4.4, 1.2], [3.6, 0.7], [0, 0.7]], "room", "bord", {"rond": 0.16, "kl": func(q: Vector3, n: Vector3) -> Variant:
		var ro := Vector2(q.x, q.z).length()
		if b: return 1 if absf(ro - 3.8) < 0.24 else 0
		if absf(ro - 6.5) < 0.30: return ["blauw_d", 2]
		if absf(ro - 5.5) < 0.42 and fposmod(atan2(q.z, q.x) / TAU * 14.0, 1.0) < 0.36: return ["blauw", 3]
		return 1 if absf(ro - 4.2) < 0.22 else 0})

static func _schepnet(v: D.Vat, b: bool) -> void:
	v.maat = 0.94
	v.hand = Vector3(-4.4, 1.8, 3.2)
	v.T = D.stel(Vector3(-0.4, 1.8, 0.4), Vector3(0.84, 0, -0.54), Vector3(0.45, 0.9, 0.45)) if not b else D.stel(Vector3(0, 1.8, 0), Vector3(0.70, 0.04, -0.71), Vector3(0.5, 0.7, 0.5))
	v.staf(Vector3(-10.4, 0, 0), Vector3(2.4, 0, 0), 0.62, 0.58, "hout", "steel", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["blauw_d", 3] if q.x < -7.0 else 0})
	var rond := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
	v.bol(Vector3(7.0, -0.2, -1.6), Vector3(4.2, 4.0, 3.0), "room", "net", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if fposmod(q.x + q.y * 0.8, 1.5) < 0.34 or fposmod(q.x - q.y * 0.8, 1.5) < 0.34 else 0})
	v.doos(Vector3(7.0, 0, 3.4), Vector3(6, 6, 3.4), "", "net", {"weg": true, "rond": 0.0})
	v.ring(Vector3(7.0, 0, 0), 4.3, 0.55, "staal", "ring", {"as": rond})

static func _slee(v: D.Vat, b: bool) -> void:
	v.maat = 1.0
	v.hand = Vector3(6.4, 4.6, 0)
	v.T = Transform3D(Basis(Vector3.UP, 0.12), Vector3.ZERO) if not b else _om(5.6, 0.45)
	for z: float in [-3.0, 3.0]:
		v.draad([Vector3(-7.4, 0.5, z), Vector3(0, 0.4, z), Vector3(6.0, 0.5, z), Vector3(8.6, 1.9, z), Vector3(9.0, 4.0, z), Vector3(7.6, 5.0, z)], 0.50, "ijzer", "ijzer%d" % int(z))
		for x: float in [-5.0, 0.4, 5.4]: v.staf(Vector3(x, 0.7, z), Vector3(x, 3.6, z * 0.86), 0.45, 0.45, "hout_d", "poot%d" % int(z))
	for i in 4: v.doos(Vector3(0, 4.1, -2.85 + i * 1.9), Vector3(7.0, 0.42, 0.80), "hout", "plank%d" % (i % 2), {"rond": 0.14, "toon": -1 if i % 2 else 0})
	v.draad([Vector3(7.8, 4.9, -2.8), Vector3(10.6, 5.2, -0.8), Vector3(11.0, 5.0, 0.8), Vector3(7.8, 4.9, 2.8)], 0.34, "stof_r", "touw")

static func _sjaal(v: D.Vat, b: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(2.8, 1.6, 3.4)
	var streep := func(q: Vector3, n: Vector3) -> Variant:
		var s := fposmod((q.x - q.z) * 0.36 + q.y * 0.10, 1.0)
		return ["geel", 3] if s < 0.34 else (1 if fposmod((q.x + q.z) * 1.3, 1.0) < 0.3 else 0)
	if not b:
		v.ring(Vector3(-0.8, 1.6, -0.6), 4.0, 1.65, "blauw_d", "lus", {"kl": streep})
		v.ring(Vector3(-0.4, 3.8, -0.9), 3.5, 1.5, "blauw_d", "lus2", {"kl": streep, "hoek": Vector3(0.10, 0.5, 0.08)})
		v.draad([Vector3(2.4, 3.6, 1.6), Vector3(4.6, 1.8, 3.4), Vector3(7.0, 1.1, 3.0), Vector3(9.4, 0.9, 0.8)], 1.30, "blauw_d", "eind", {"kl": streep})
		for i in 4: v.staf(Vector3(9.7 + (i - 1.5) * 0.5, 0.8, 0.4 + (i - 1.5) * 0.6), Vector3(11.2 + (i - 1.5) * 0.7, 0.4, -0.6 + (i - 1.5) * 0.8), 0.32, 0.26, "geel", "franje")
	else:                                          # als een tulband, met een eind naar beneden
		v.ring(Vector3(0, 0.6, 0), 4.2, 1.7, "blauw_d", "lus", {"kl": streep, "hoek": Vector3(0.06, 0.2, 0.0)})
		v.ring(Vector3(0, 2.9, 0), 3.2, 1.6, "blauw_d", "lus2", {"kl": streep, "hoek": Vector3(-0.08, 0.9, 0.06)})
		v.bol(Vector3(0, 4.3, 0), Vector3(3.0, 1.7, 3.0), "blauw_d", "top", {"kl": streep})
		v.draad([Vector3(3.6, 1.4, -2.4), Vector3(5.8, -0.6, -4.0), Vector3(6.3, -4.0, -4.5), Vector3(6.0 + 0.9 * v.tel, -7.2, -4.2 - 0.9 * v.tel)], 1.25, "blauw_d", "eind", {"kl": streep})
		for i in 4: v.staf(Vector3(6.0 + 1.1 * v.tel, -8.0, -4.2 - 1.1 * v.tel) + RECHTS * (i - 1.5) * 0.7, Vector3(6.0 + 1.7 * v.tel, -9.8, -4.2 - 1.7 * v.tel) + RECHTS * (i - 1.5) * 0.9, 0.32, 0.26, "geel", "franje")

static func _stopbord(v: D.Vat, b: bool) -> void:         # leeg: het spel zet er zelf iets op
	v.maat = 1.04
	v.hand = Vector3(0.2, 5.4, 0.2)
	v.T = Transform3D(Basis(VOOR, 0.0 if not b else -0.16), Vector3.ZERO)
	var x := Vector3(0.74, 0, -0.67)
	var as_ := Basis(x, Vector3.UP, x.cross(Vector3.UP))
	v.staf(Vector3(0, 0, 0), Vector3(0, 11.0, 0), 0.62, 0.62, "staal", "paal", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod(q.y, 3.0) < 1.5 else -1})
	var acht: Array = []
	var binnen: Array = []
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		acht.append([cos(a) * 5.6, 16.0 + sin(a) * 7.4])
		binnen.append([cos(a) * 4.5, 16.0 + sin(a) * 6.0])
	v.plaat(Vector3.ZERO, acht, 0.42, "room", "rand", {"as": as_, "rond": 0.16})
	v.plaat(Vector3(0, 0, 0) + (as_ * Vector3(0, 0, 0.35)), binnen, 0.30, "rood", "vlak", {"as": as_, "rond": 0.10})

static func _rolplank(v: D.Vat, b: bool) -> void:
	v.maat = 1.04
	v.hand = Vector3(2.6, 2.6, 4.0)
	v.T = Transform3D(Basis(Vector3.UP, 0.16), Vector3.ZERO) if not b else _om(3.6, 0.5)
	for x: float in [-4.6, 4.6]:
		v.staf(Vector3(x, 1.4, -2.2), Vector3(x, 1.4, 2.2), 0.5, 0.5, "staal", "as%d" % int(x))
		for z: float in [-2.6, 2.6]: v.bus(Vector3(x, 1.3, z), 0.6, 1.35, 1.35, "room", "wiel%d%d" % [int(x), int(z)], {"as": Basis(Vector3.RIGHT, PI / 2), "rond": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["rood", 3] if Vector2(q.x, q.z).length() < 0.6 else 0})
	var plank := func(q: Vector3) -> float:        # de twee punten gaan omhoog
		var y := q.y - 0.14 * maxf(0.0, absf(q.x) - 5.6) * maxf(0.0, absf(q.x) - 5.6) * 2.0
		var d := Vector2(maxf(absf(q.x) - 5.4, 0.0), absf(q.z)).length() - 3.0
		return Vector2(maxf(d, 0.0), maxf(absf(y) - 0.34, 0.0)).length() * 0.8 - 0.14
	v.eigen(Vector3(0, 2.9, 0), plank, 10.0, "mint", "plank", {"kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) < 0.5: return ["hout", 3]
		return ["geel", 3] if absf(q.z) < 0.55 or absf(absf(q.z) - 1.6) < 0.22 else 0})

static func _diploma(v: D.Vat, b: bool) -> void:          # los, zonder hond
	v.hand = Vector3(2.4, 0.8, 4.4)
	v.maat = 1.1
	v.T = D.plat(Vector3(0, 0.6, 0), -26.0, 0.30) if not b else D.stel(Vector3(0, 0.5, 0), Vector3(0.88, 0, -0.48), Vector3(0.05, 1, 0.05))
	v.doos(Vector3.ZERO, Vector3(6.6, 4.7, 0.18), "papier", "vel", {"rond": 0.05, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if absf(maxf(absf(q.x) - 5.8, absf(q.y) - 3.9)) < 0.24 and absf(q.x) < 6.1 and absf(q.y) < 4.2: return ["geel", 4]
		if absf(q.y - 1.4 - 0.55 * sin(q.x * 2.0)) < 0.36 and absf(q.x) < 3.6: return ["blauw_d", 2]      # een golf: het is een zwemdiploma
		if absf(q.y + 0.4) < 0.26 and absf(q.x) < 3.8 or absf(q.y + 1.7) < 0.26 and q.x > -3.8 and q.x < 1.6: return 3
		return 0})
	v.bol(Vector3(4.0, -2.6, 0.4), Vector3(1.35, 1.35, 0.5), "rood", "zegel")
	for k: float in [-1.0, 1.0]: v.staf(Vector3(4.0 + 0.4 * k, -3.4, 0.3), Vector3(4.0 + 1.1 * k, -5.8, 0.2), 0.42, 0.5, "blauw_d", "lint")

static func _kaartje(v: D.Vat, b: bool) -> void:          # aan een touwtje, zoals in het magazijn van gevonden voorwerpen
	v.maat = 1.16
	v.hand = Vector3(1.6, 0.8, 4.2)
	v.T = D.plat(Vector3(0.6, 0.6, 0.4), -30.0, 0.30) if not b else D.stel(Vector3(0, 0.5, 0), Vector3(0.80, 0, -0.60), Vector3(0.1, 1, 0.1))
	v.plaat(Vector3.ZERO, [[-5.2, -3.3], [5.6, -3.3], [5.6, 3.3], [-5.2, 3.3], [-7.0, 1.6], [-7.0, -1.6]], 0.18, "papier", "kaart", {"rond": 0.08, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if Vector2(q.x + 5.2, q.y).length() < 0.62: return ["hout_d", 6]
		if Vector2(q.x + 5.2, q.y).length() < 1.15: return ["stof_r", 3]
		return 3 if q.x > -3.2 and q.x < (4.6 if fposmod(floorf((q.y + 3.0) / 1.9), 2.0) < 1.0 else 2.6) and fposmod(q.y + 3.0, 1.9) > 0.7 and fposmod(q.y + 3.0, 1.9) < 1.15 and absf(q.y) < 2.6 else 0})
	v.draad([Vector3(-5.2, 0, 0.2), Vector3(-7.6, 1.6, 0.8), Vector3(-9.6, 0.6, 0.6), Vector3(-9.0, -1.4, 0.4), Vector3(-6.8, -0.8, 0.4), Vector3(-5.2, 0, 0.2)], 0.30, "deeg", "touwtje")
