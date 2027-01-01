# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er los in het klaslokaal hangt en staat.
const Vel := preload("res://plekken/bibliotheek/vel.gd")
const R := preload("res://plekken/bibliotheek/rijen.gd")
const K := preload("rijen2.gd")
const M := preload("maten.gd")
const Lokaal := preload("lokaal.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const VLAK := {"kant": false, "lijn": false}
const OOG := Color("#4A3F47")

static func rustig(tot := 1.2, erbij := 0.0) -> Callable: return func(x: int, y: int) -> float: return clampf(Lokaal.licht(x, y) * 0.7 + erbij, -0.6, tot)

# ------------------------------------------------------------------ het bord

## Het schoolbord: groot, donkergroen en leeg. Het licht is er overal gelijk, zodat krijt er rustig op staat.
static func schoolbord(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.BORD
	var nerf := func(t: int) -> Callable: return func(x: int, y: int) -> int: return t + int(Ruis.punt(floori((x + y * 7) / 11.0), y, 4) < 0.2)
	v.blok(q[0] - 6, q[1] - 6, q[2] + 6, q[3] + 6, R.HOUT, nerf.call(3), {"rond": 1.5})
	v.blok(q[0] - 2, q[1] - 2, q[2] + 2, q[3] + 2, R.HOUT, 6, VLAK)
	v.blok(q[0], q[1], q[2], q[3], K.BORD, 5, VLAK)
	for y in range(q[1], q[3]): for x in range(q[0], q[2]):            # vegen van de spons, alleen langs de rand
		var rand := minf(minf(x - q[0], q[2] - x), minf(y - q[1], q[3] - y))
		if rand < 11.0 and Ruis.vlek((x + y * 1.6) * 0.5, (x * 0.2 - y) * 1.6, 5.0, 3) > 0.60 + rand * 0.016: v.tint(x, y, -1)
	for x in range(q[0], q[2]): v.tint(x, q[1], 1); v.tint(x, q[1] + 1, 1)
	for s: Array in [[q[0] - 3, q[1] - 3], [q[2] + 2, q[1] - 3], [q[0] - 3, q[3] + 2], [q[2] + 2, q[3] + 2]]: v.zet(s[0], s[1], R.GOUD, 2)
	v.blok(q[0] - 8, q[3] + 6, q[2] + 8, q[3] + 10, R.HOUT, 2, {"rond": 1.0})
	v.blok(q[0] - 8, q[3] + 9, q[2] + 8, q[3] + 11, R.HOUT, 5, VLAK)
	v.omlijn(7)
	return v.plaat(Vector2i(123, 120), func(_x: int, _y: int) -> float: return 0.3)

## De aanwijsstok ligt op het randje, met een handje dat wijst.
static func wijzer(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var y: float = M.BORD[3] + 4.5
	v.st([[116, y + 1], [184, y - 1]], 2.2, R.GOUD, 3, {"kant": false})
	for x in [122, 126]: v.blok(x, y, x + 2, y + 2, R.ROOD, 3, VLAK)
	v.blok(182, y - 4, 190, y + 3, R.PAPIER, 1, {"rond": 2.0})
	v.blok(189, y - 3.5, 197, y - 1, R.PAPIER, 1, {"rond": 1.0})
	for j in 2: v.st([[186, y + 0.0 + j * 2 - 0.5], [189.5, y + 0.0 + j * 2 - 0.5]], 1.0, R.PAPIER, 5, VLAK)
	v.blok(180, y - 3, 183, y + 2.4, R.ROOD, 3)
	v.omlijn(7)
	return v.plaat(Vector2i(150, 114), rustig())

static func krijt(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var y: int = M.BORD[3] + 6
	v.blok(66, y - 3, 76, y, R.PAPIER, 1, {"rond": 1.0})
	v.blok(78, y - 3, 86, y, R.ROZE, 3, {"rond": 1.0})
	v.blok(72, y - 6, 81, y - 3, R.BLAUW, 2, {"rond": 1.0})
	v.blok(92, y - 7, 106, y, R.GOUD, func(x: int, yy: int) -> int: return 2 + int(Ruis.punt(x, yy, 3) < 0.2) * 2, {"rond": 2.0})
	v.blok(92, y - 7, 106, y - 5, R.GROEN, 4, {"rond": 1.0, "lijn": false})
	v.omlijn(7)
	return v.plaat(Vector2i(86, 115), rustig())

# ------------------------------------------------------------------ de kachel

## De kachel, met een ketel erop. beeld 0 tot 3: het vuur danst en de ketel stoomt. "open": het deurtje staat open.
static func kachel(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: int = p.get("beeld", 0)
	var open: bool = p.get("stand", "") == "open"
	var m := Vector2(M.KACHEL)
	v.blok(m.x - 27, m.y - 5, m.x + 27, m.y + 2, R.POT, func(x: int, _y: int) -> int: return 4 + int(posmod(x, 9) == 0) * 2)      # een plaat van tegels
	for x: float in [-17, 13]: v.vh([[m.x + x, m.y - 14], [m.x + x + 5, m.y - 14], [m.x + x + 6, m.y - 4], [m.x + x - 1, m.y - 4]], R.IJZER, 5)
	var buik := func(x: int, _y: int) -> int:
		var u := (x + 0.5 - m.x) / 20.0
		return 7 if u < -0.72 else 6 if u < -0.2 else 5 if u < 0.38 else 3 if u < 0.74 else 5
	v.blok(m.x - 19, m.y - 56, m.x + 19, m.y - 11, R.IJZER, buik, {"rond": 7.0, "kant": false})
	for y: float in [-56.0, -19.0, -13.0]: v.blok(m.x - 21, m.y + y, m.x + 21, m.y + y + 3.4, R.IJZER, buik, {"rond": 1.4})
	v.blok(m.x - 23, m.y - 61, m.x + 23, m.y - 56, R.IJZER, 4, {"rond": 2.0})
	# het ruitje met het vuur
	var vuur := [Color("#FFF3B8"), Color("#FFD673"), Color("#FFAE54"), Color("#EE7F4C"), Color("#B4504E")]
	v.blok(m.x - 13, m.y - 48, m.x + 13, m.y - 24, R.GOUD, 4, {"rond": 4.0})
	for y in range(-46, -25): for x in range(-11, 12):
		if absf(x + 0.5) > 11.0 - maxf(0.0, -43.0 - y) * 1.3: continue
		var h := 13.0 + 4.5 * sin(x * 0.7 + k * 1.7) + 2.6 * sin(x * 1.6 - k * 2.3) - absf(x) * 0.55
		var f := (-25.0 - y) / h
		v.kleur(int(m.x) + x, int(m.y) + y, vuur[clampi(int(f * 4.0), 0, 4)] if f < 1.0 else Color("#7A3F4A") if y > -44 else Color("#5B3142"))
	for q: Array in [[-8, 4], [0, 6], [6, 3]]: v.st([[m.x + q[0] - q[1], m.y - 26.5], [m.x + q[0] + q[1], m.y - 27.5]], 2.0, R.NOOT, 7, VLAK)
	if open:
		v.vh([[m.x - 13, m.y - 48], [m.x - 25, m.y - 44], [m.x - 25, m.y - 20], [m.x - 13, m.y - 24]], R.IJZER, 5)
		v.vh([[m.x - 15, m.y - 44], [m.x - 23, m.y - 41], [m.x - 23, m.y - 24], [m.x - 15, m.y - 27]], R.GOUD, 3, VLAK)
		for i in 9:
			var q := Vector2(m.x - 9 + 20 * Ruis.punt(i, 1, 3), m.y - 62 - 16 * Ruis.punt(i, 2, 3))
			v.kleur(int(q.x), int(q.y), Color("#FFD27A"))
	else:
		v.st([[m.x - 0.5, m.y - 47], [m.x - 0.5, m.y - 25]], 1.4, R.IJZER, 5, VLAK)
		v.st([[m.x - 12, m.y - 36.5], [m.x + 12, m.y - 36.5]], 1.4, R.IJZER, 5, VLAK)
		v.ov(m.x + 16, m.y - 36, 1.7, 1.7, R.GOUD, 1)
	# de ketel staat voor de pijp
	v.ov(m.x + 9, m.y - 67, 9.5, 7.6, R.BLAUW, 3, {"bol": true})
	v.blok(m.x + 1, m.y - 63, m.x + 17, m.y - 60, R.BLAUW, 5, {"rond": 1.0, "lijn": false})
	v.st([[m.x + 17, m.y - 66], [m.x + 22, m.y - 72]], 2.6, R.BLAUW, 3)
	v.ov(m.x + 9, m.y - 75, 1.9, 1.7, R.GOUD, 2)
	v.slinger([[m.x + 1, m.y - 71], [m.x + 4, m.y - 80], [m.x + 14, m.y - 80], [m.x + 17, m.y - 71]], 1.5, R.NOOT, 5, {"kant": false})
	v.omlijn(7)
	for i in 5:                                                    # stoom
		var f := fposmod(i / 5.0 + k / 4.0, 1.0)
		var q := Vector2(m.x + 23 + 3.0 * sin(f * 7.0) + f * 3.0, m.y - 74 - f * 22.0)
		var r := 1.0 + 1.8 * sin(PI * f)
		for y in range(-3, 4): for x in range(-3, 4): if Vector2(x, y).length() < r: v.kleur(int(q.x) + x, int(q.y) + y, Color("#FFFDF6") if f < 0.6 else Color("#F4EADB"))
	return v.plaat(M.KACHEL, rustig(1.6))

# ------------------------------------------------------------------ tafels

## Een tafeltje in perspectief: van kolom x0 tot x1 op rij `voet`, `hoog` pixels hoog. Geeft [de rij van de voorrand, die van de achterrand, hoeveel kleiner het achteraan is].
static func _tafel(v: Vel, x0: float, voet: float, x1: float, hoog: float, diep := 0.20) -> Array:
	var r := 1.0 - diep
	var naar := func(x: float) -> float: return M.VP.x + (x - M.VP.x) * r
	var achter := M.VP.y + (voet - M.VP.y) * r
	var top := voet - hoog
	var topa := achter - hoog * r
	for x: float in [x0 + 3, x1 - 6]: v.blok(naar.call(x), topa, naar.call(x) + 3, achter, R.HOUT, 6)
	v.vh([[naar.call(x0 + 4), topa + hoog * 0.55], [naar.call(x1 - 4), topa + hoog * 0.55], [x1 - 4, top + hoog * 0.58], [x0 + 4, top + hoog * 0.58]], R.HOUT, 6)      # het plankje eronder
	v.vh([[naar.call(x0), topa], [naar.call(x1), topa], [x1, top], [x0, top]], R.HOUT, func(x: int, y: int) -> int: return 1 + int(Ruis.punt(floori((x - M.VP.x) / maxf(1.0, y - M.VP.y) * 60.0 / 5.0), 2, 6) < 0.34) + int(Ruis.punt(floori(x / 9.0), y, 8) < 0.1))
	v.blok(x0, top, x1, top + 4, R.HOUT, 2, {"lijn": false})
	v.blok(x0 + 3, top + 4, x1 - 3, top + 9, R.HOUT, 4)
	for x: float in [x0 + 2, x1 - 6]: v.blok(x, top + 4, x + 4, voet, R.HOUT, 3)
	return [top, topa, r]

static func _kruk(v: Vel, x: float, y: float, rij: Array) -> void:
	for q: Array in [[-7, 0], [7, 0], [0, 2]]: v.st([[x + q[0] * 0.6, y - 15], [x + q[0], y + q[1]]], 2.4, R.HOUT, 4)
	v.ov(x, y - 15, 11.0, 4.6, rij, 4)
	v.ov(x, y - 17, 11.0, 4.6, rij, 2)

## De tafel van de vis, met zijn lei en zijn krijtje.
static func vistafel(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.VISTAFEL
	var t := _tafel(v, q[0], q[1], q[2], q[3])
	v.vh([[q[0] + 5, t[0] - 3], [q[0] + 18, t[0] - 5], [q[0] + 18, t[0] - 15], [q[0] + 5, t[0] - 13]], R.HOUT, 3)
	v.vh([[q[0] + 7, t[0] - 5], [q[0] + 16, t[0] - 6.6], [q[0] + 16, t[0] - 13], [q[0] + 7, t[0] - 11.4]], K.BORD, 6, VLAK)
	for s: Array in [[9, -9], [10, -10], [11, -9], [12, -10], [13, -9]]: v.zet(q[0] + s[0], t[0] + s[1], R.PAPIER, 1)          # een golfje: dat is wat hij schreef
	v.omlijn(7)
	return v.plaat(Vector2i(214, q[1]), Lokaal.licht)

## Het aquarium. beeld 0 tot 3: de vis zwemt op zijn plek, de planten wuiven, er gaan bellen omhoog. "wuift": hij steekt zijn vin op.
static func aquarium(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: int = p.get("beeld", 0)
	var wuift: bool = p.get("stand", "") == "wuift"
	var x0 := 204
	var x1 := 242
	var y1: int = M.VISTAFEL[1] - M.VISTAFEL[3] - 3
	var y0 := y1 - 33
	v.blok(x0 - 1, y0 - 1, x1 + 1, y1 + 1, R.KOPER, 4, {"rond": 1.0})
	var water := [Color("#D3F0EE"), Color("#B2E0E6"), Color("#93CDDC"), Color("#7AB8CF")]
	for y in range(y0 + 1, y1): for x in range(x0 + 1, x1):
		var w := clampi(int((y - y0) / 9.0 + 0.5 * sin(x * 0.3 + y * 0.2)), 0, 3)
		var c: Color = water[w]
		if y < y0 + 4: c = Color("#F2F7EE") if y < y0 + 3 else Color("#FFFFFF")
		if posmod(x * 2 + y, 37) < 3 and y > y0 + 4: c = c.lightened(0.25)
		v.kleur(x, y, c)
	for x in range(x0 + 1, x1):                                     # het grind
		var h := 3 + int(1.4 * sin(x * 0.4) + 1.0)
		for y in range(y1 - h, y1): v.zet(x, y, R.POT if Ruis.punt(x, y, 3) < 0.25 else R.KAFT, 1 + Ruis.heel(x, y, 4) % 3)
	for i in 4:                                                     # planten
		var x: float = [x0 + 4.0, x0 + 31.0, x0 + 35.0, x0 + 8.0][i]
		var h: float = [19.0, 22.0, 13.0, 11.0][i]
		var bocht := sin(k * PI / 2.0 + i * 1.3) * 1.8
		v.slinger([[x, y1 - 3], [x + bocht * 0.4, y1 - 3 - h * 0.5], [x + bocht, y1 - 3 - h]], 2.0, R.GROEN, 3 + i % 2, VLAK)
		for j in 3: v.ov(x + bocht * (0.3 + j * 0.25) + (2.0 if j % 2 else -2.0), y1 - 6 - h * (0.25 + j * 0.24), 1.8, 1.2, R.GROEN, 2 + i % 2, VLAK)
	# de vis: hij kijkt naar het bord, en hij heeft een petje van een schelp
	var f := Vector2(x0 + 18 + [0, -1, 0, 1][k], y0 + 17 + [0, 1, 1, 0][k])
	var st: float = [2.0, 0.0, -2.0, 0.0][k]
	v.vh([[f.x + 6, f.y], [f.x + 12, f.y - 5 + st], [f.x + 11, f.y + st * 0.5], [f.x + 12, f.y + 5 + st]], R.POT, 3)
	v.vh([[f.x - 3, f.y - 5], [f.x + 3, f.y - 9], [f.x + 5, f.y - 4]], R.POT, 3)
	v.ov(f.x, f.y, 8.0, 5.8, R.POT, 2, {"bol": true})
	for x in [2, 5]: v.st([[f.x + x, f.y - 4], [f.x + x + 0.6, f.y + 4]], 1.2, R.PAPIER, 1, {"kant": false, "lijn": false, "op": true})
	if wuift: v.vh([[f.x + 1, f.y + 1], [f.x - 2, f.y - 11], [f.x + 4, f.y - 10]], R.POT, 1)
	else: v.vh([[f.x + 1, f.y + 1], [f.x + 5, f.y + 4 + st * 0.5], [f.x, f.y + 5]], R.POT, 1)
	v.ov(f.x - 4, f.y - 1.2, 2.3, 2.3, R.PAPIER, 0, VLAK)
	v.kleur(int(f.x) - 5, int(f.y) - 2, OOG); v.kleur(int(f.x) - 5, int(f.y) - 1, OOG); v.kleur(int(f.x) - 4, int(f.y) - 2, OOG); v.kleur(int(f.x) - 4, int(f.y) - 1, OOG)
	v.kleur(int(f.x) - 8, int(f.y) + 2, Color("#AA6262"))
	for i in 3:                                                     # bellen
		var b := fposmod(i / 3.0 + k / 4.0, 1.0)
		var q := Vector2(f.x - 8 - 1.5 * sin(b * 8.0 + i), f.y - 2 - b * 13.0)
		if q.y > y0 + 4: v.kleur(int(q.x), int(q.y), Color("#FFFFFF")); v.kleur(int(q.x) + 1, int(q.y), Color("#E2F6F4"))
	for y in range(y0 + 2, y1): v.kleur(x0 + 1, y, Color("#E2F6F4") if y % 7 else Color("#FFFFFF"))      # glas
	for j in 12: v.kleur(x1 - 4, y0 + 6 + j, Color("#F2FBFA"))
	v.blok(x0 - 2, y0 - 2, x1 + 2, y0 + 1, R.KOPER, 3, {"rond": 1.0})
	v.blok(x0 - 2, y1 - 1, x1 + 2, y1 + 2, R.KOPER, 4, {"rond": 1.0})
	v.omlijn(7)
	return v.plaat(Vector2i(214, M.VISTAFEL[1]), rustig(0.9, -0.2))

## De tafel linksvoor: met een schriftje en een pot potloden, en een kruk.
static func tafel1(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.TAFEL
	var t := _tafel(v, q[0], q[1], q[2], q[3])
	var m := Vector2(20, t[0] - 8)
	v.vh([[m.x - 15, m.y - 4], [m.x + 8, m.y - 4], [m.x + 8, m.y + 6], [m.x - 17, m.y + 6]], R.PAPIER, 1)
	v.st([[m.x - 4, m.y - 4], [m.x - 5, m.y + 6]], 1.0, R.PAPIER, 4, VLAK)
	for i in 3: for x in range(-14, 6): if absi(x + 4) > 1 and x < 4 - i * 2 and (x > -4 or x < -6 - i): v.zet(int(m.x) + x, int(m.y) - 2 + i * 3, R.LILA, 3)
	v.blok(40, t[0] - 15, 49, t[0] - 3, R.PETROL, 3, {"rond": 1.5})
	for i in 4: v.st([[42 + i * 2, t[0] - 14], [39.5 + i * 3.6, t[0] - 24 + (i * 5) % 4]], 1.8, [R.ROOD, R.GOUD, R.BLAUW, R.GROEN][i], 2)
	v.blok(40, t[0] - 15, 49, t[0] - 12, R.PETROL, 2, {"rond": 1.5})
	v.omlijn(7)
	return v.plaat(Vector2i(20, q[1]), Lokaal.licht)

## De tafel rechtsvoor: met een vouwbootje en een appel waar een hap uit is.
static func tafel2(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.TAFEL2
	var t := _tafel(v, q[0], q[1], q[2], q[3])
	var m := Vector2(242, t[0] - 8)
	v.vh([[m.x - 12, m.y - 3], [m.x + 12, m.y - 3], [m.x + 7, m.y + 5], [m.x - 7, m.y + 5]], R.PAPIER, func(x: int, _y: int) -> int: return 1 if x > m.x else 2)
	v.vh([[m.x - 7, m.y - 2], [m.x, m.y - 13], [m.x + 7, m.y - 2]], R.PAPIER, func(x: int, _y: int) -> int: return 1 if x > m.x else 3)
	v.ov(262, t[0] - 8, 5.4, 5.4, R.ROOD, 2, {"bol": true})
	v.ov(257.5, t[0] - 9, 2.8, 2.8, R.PAPIER, 1, {"kant": false, "lijn": false, "op": true})
	v.st([[262, t[0] - 13], [263, t[0] - 16]], 1.2, R.NOOT, 5, {"kant": false})
	v.blad(263, t[0] - 15, 268, t[0] - 18, 1.6, 0.3, R.BLAD, 3)
	v.omlijn(7)
	return v.plaat(Vector2i(250, q[1]), Lokaal.licht)

static func kruk(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var x: float = p.get("x", 60.0)
	var y: float = p.get("y", 300.0)
	_kruk(v, x, y, p.get("rij", R.ROOD))
	v.omlijn(7)
	return v.plaat(Vector2i(int(x), int(y)), Lokaal.licht)

# ------------------------------------------------------------------ tassen en de sjaal

static func _haak(v: Vel, x: float, y: float) -> void:
	v.blok(x - 2.5, y - 4, x + 2.5, y + 2, R.GOUD, 4, {"rond": 1.0})
	v.ov(x, y + 1, 1.8, 1.8, R.GOUD, 1)

## De drie tassen onder het bord. `open`: de klep gaat omhoog en er kijkt iets uit.
static func tas(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var nr: int = p.get("nr", 0)
	var open: bool = p.get("open", false)
	var h := Vector2(M.TASSEN[nr])
	_haak(v, h.x, h.y)
	var m := h + Vector2(0, 11)
	match nr:
		0:                                                       # een rode leren boekentas
			v.slinger([[h.x - 7, m.y + 3], [h.x, h.y + 2], [h.x + 7, m.y + 3]], 1.8, R.NOOT, 4, {"kant": false})
			v.blok(m.x - 13, m.y, m.x + 13, m.y + 21, R.ROOD, 4, {"rond": 2.5})
			if open:
				v.vh([[m.x - 12, m.y + 2], [m.x + 12, m.y + 2], [m.x + 13, m.y - 8], [m.x - 13, m.y - 8]], R.ROOD, 6)
				_kikker(v, m.x, m.y - 2)
				v.blok(m.x - 13, m.y + 1, m.x + 13, m.y + 21, R.ROOD, 4, {"rond": 2.5})
			else: v.blok(m.x - 13, m.y, m.x + 13, m.y + 12, R.ROOD, 3, {"rond": 2.5})
			for x: float in [-7.0, 7.0]:
				v.blok(m.x + x - 1.5, m.y + (6 if not open else 11), m.x + x + 1.5, m.y + 16, R.NOOT, 4, {"lijn": false})
				v.blok(m.x + x - 2.5, m.y + 11, m.x + x + 2.5, m.y + 15, R.GOUD, 2, {"rond": 0.5})
		1:                                                       # een blauwe rugzak met een opgerold dekentje
			v.slinger([[h.x - 4, m.y + 2], [h.x, h.y + 2], [h.x + 4, m.y + 2]], 1.8, R.NOOT, 4, {"kant": false})
			v.blok(m.x - 11, m.y, m.x + 11, m.y + 25, R.BLAUW, 4, {"rond": 6.0})
			v.blok(m.x - 8, m.y + 13, m.x + 8, m.y + 23, R.BLAUW, 3, {"rond": 3.0})
			v.st([[m.x - 6, m.y + 15.5], [m.x + 6, m.y + 15.5]], 1.2, R.GOUD, 2, VLAK)
			v.blok(m.x - 11, m.y + (0 if not open else -3), m.x + 11, m.y + 9, R.BLAUW, 2, {"rond": 4.0})
			v.ov(m.x, m.y + 9, 1.8, 1.8, R.GOUD, 2)
			v.blok(m.x - 14, m.y - 4, m.x + 14, m.y + 3, R.ROOD, func(x: int, _y: int) -> int: return 2 if posmod(x, 7) < 3 else 4, {"rond": 3.0})
			for x: float in [-14.0, 11.5]: v.ov(m.x + x + 1.4, m.y - 0.5, 2.2, 3.2, R.PAPIER, 2)
		2:                                                       # een gele, met een lap erop en een wortel die eruit steekt
			v.slinger([[h.x - 8, m.y + 4], [h.x, h.y + 2], [h.x + 8, m.y + 4]], 1.8, R.NOOT, 4, {"kant": false})
			var d := -5.0 if open else 0.0
			for q: Array in [[-6, -12], [-1, -15], [5, -13]]: v.blad(m.x + 6, m.y - 4 + d, m.x + 6 + q[0], m.y + q[1] + d, 2.0, 0.4, R.BLAD, 3)
			v.vh([[m.x + 1.5, m.y - 4 + d], [m.x + 4, m.y - 6 + d], [m.x + 8.5, m.y - 6 + d], [m.x + 11, m.y - 4 + d], [m.x + 8, m.y + 9], [m.x + 5, m.y + 9]], R.POT, 2)
			for q: Array in [[4, -1], [7, 1]]: v.st([[m.x + q[0], m.y + q[1] + d], [m.x + q[0] + 2.5, m.y + q[1] + d]], 1.0, R.POT, 5, VLAK)
			v.blok(m.x - 13, m.y + 2, m.x + 13, m.y + 24, R.GOUD, 3, {"rond": 4.0})
			v.blok(m.x - 13, m.y + 2, m.x + 13, m.y + 6, R.GOUD, 4, {"rond": 2.0, "lijn": false})
			v.vh([[m.x - 8, m.y + 11], [m.x + 1, m.y + 10], [m.x + 2, m.y + 18], [m.x - 7, m.y + 19]], R.GROEN, func(x: int, y: int) -> int: return 3 if posmod(x + y, 4) else 5)
			for q: Array in [[-9, 12], [-9, 16], [3, 12], [3, 16], [-5, 9], [-1, 9], [-5, 20], [-1, 20]]: v.zet(int(m.x) + q[0], int(m.y) + q[1], R.ROOD, 4)
	v.omlijn(7)
	return v.plaat(Vector2i(h), rustig(1.4))

static func _kikker(v: Vel, x: float, y: float) -> void:
	v.ov(x, y, 7.0, 5.0, R.GROEN, 2, {"bol": true})
	for s: float in [-1.0, 1.0]:
		v.ov(x + s * 4, y - 4.4, 2.8, 2.8, R.GROEN, 2)
		v.ov(x + s * 4, y - 4.6, 1.7, 1.7, R.PAPIER, 0, VLAK)
		v.kleur(int(x + s * 4), int(y) - 5, OOG)
	for i in range(-3, 4): v.kleur(int(x) + i, int(y) + (2 if absi(i) < 3 else 1), Color("#477671"))

## Een heel lange gestreepte sjaal aan een haakje vlak onder het plafond: in deze klas zit iemand die daarbij kan. beeld 1 en 2: hij zwaait.
static func sjaal(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: int = p.get("beeld", 0)
	var h := Vector2(M.SJAAL)
	_haak(v, h.x, h.y)
	var w: float = [0.0, 5.0, -5.0][k]
	for s: Array in [[-3.0, 94.0, 0], [3.0, 116.0, 5]]:                                 # achter het korte eind, voor het lange
		var punten := []
		for i in 11:
			var f := i / 10.0
			punten.append([h.x + s[0] * minf(1.0, f * 6.0) + w * f * f + 1.1 * sin(f * 5.0 + s[2]), h.y + 1 + (s[1] as float) * f])
		v.st(Vel.vloeiend(punten), 8.4, R.POT, func(x: int, y: int) -> int:
			var baan := posmod(floori((y - h.y + s[2]) / 8.0), 3)
			return 3 + (1 if x < h.x + s[0] + w * 0.4 - 2 else 0) + baan * 0, {})
		for y in range(int(h.y) + 2, int(h.y + s[1]) + 1):
			var baan := posmod(floori((y - h.y + s[2]) / 8.0), 3)
			var f: float = (y - h.y - 1) / s[1]
			var mx: float = h.x + s[0] * minf(1.0, f * 6.0) + w * f * f + 1.1 * sin(f * 5.0 + s[2])
			for x in range(roundi(mx - 4.0), roundi(mx + 4.0)):
				if baan != 0: v.zet(x, y, R.PAPIER if baan == 1 else R.PETROL, (1 if baan == 1 else 4) + int(x < mx - 2) + int(posmod(y - int(h.y), 8) == 7) - int(x > mx + 2))
		var e: Array = punten[-1]
		for i in 4: v.st([[e[0] - 3.2 + i * 2.1, e[1]], [e[0] - 3.6 + i * 2.3, e[1] + 6]], 1.1, R.POT, 3, {"kant": false, "lijn": false})
	v.ov(h.x, h.y, 2.0, 2.0, R.GOUD, 1)
	v.omlijn(7)
	return v.plaat(M.SJAAL, rustig(1.5))

# ------------------------------------------------------------------ de wereldbol

## De wereldbol. beeld 0 tot 3: hij draait door (elk kwart is hetzelfde, dus na vier beeldjes is hij rond).
static func wereldbol(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.BOL.x, M.BOL.y - 17)
	v.blok(m.x - 9, m.y + 14, m.x + 9, m.y + 17, R.NOOT, 3, {"rond": 1.4})
	v.blok(m.x - 1.5, m.y + 10, m.x + 1.5, m.y + 15, R.GOUD, 3)
	var r := 11.5
	var land := [[0.15, 0.42, 0.42], [0.55, 0.05, 0.36], [0.35, -0.5, 0.30], [1.15, 0.30, 0.34], [1.05, -0.30, 0.26], [0.9, 0.95, 0.30]]
	for y in range(-12, 13): for x in range(-12, 13):
		var d := Vector2(x + 0.5, y + 0.5) / r
		if d.length() > 1.0: continue
		var q := d.rotated(-0.35)
		var z := sqrt(maxf(0.0, 1.0 - q.length_squared()))
		var lon := fposmod(atan2(q.x, z) - k * PI / 8.0, PI / 2.0)
		var lat := asin(clampf(-q.y, -1.0, 1.0))
		var aan := false
		for l: Array in land:
			for e: float in [-PI / 2.0, 0.0, PI / 2.0]: if Vector2((lon - l[0] + e) * cos(lat), lat - l[1]).length() < l[2] + 0.07 * sin(lon * 11.0 + lat * 9.0): aan = true
		var t := 2 + int((d - Vector2(0.34, -0.40)).length() > 0.9) + int((d - Vector2(0.34, -0.40)).length() > 1.24) - int((d - Vector2(0.34, -0.40)).length() < 0.36)
		v.zet(int(m.x) + x, int(m.y) + y, R.GROEN if aan else R.BLAUW, t + (1 if aan else 0))
	var boog := []                                                  # de beugel
	for i in 17:
		var a := -PI / 2.0 - 0.55 + (PI + 0.4) * i / 16.0
		boog.append([m.x + (r + 2.2) * cos(a), m.y + (r + 2.2) * sin(a)])
	v.st(boog, 1.9, R.GOUD, 2, {"kant": false})
	v.omlijn(7)
	return v.plaat(M.BOL, rustig(1.2))

# ------------------------------------------------------------------ het raam

static func _buiten(u: float, q: float, x: int, y: int) -> Color:
	var s := Color("#A6D3EF") if q < 62.0 else Color("#BFE0F2") if q < 78.0 else Color("#D9EBEE") if q < 92.0 else Color("#F4EFDC")
	var wolk := Vector2((u - 0.30) * 3.4, (q - 66.0) / 6.0).length()
	if wolk < 1.0 or Vector2((u - 0.5) * 4.4, (q - 69.0) / 4.0).length() < 1.0: s = Color("#FFFFFF")
	if q > 104.0: s = Color("#B6D98F") if Ruis.punt(x / 2, y, 2) > 0.2 else Color("#C9E4A0")
	if q > 98.0 and q < 112.0 and posmod(x, 4) < 2: s = Color("#FFFDF6")                     # het hek
	if absf(q - 102.0) < 1.0 or absf(q - 108.0) < 1.0: s = Color("#F1E8DC")
	if q > 118.0: s = Color("#E8D2B4")
	# de klimboom
	if absf(u - 0.74 + 0.05 * sin(q * 0.1)) < 0.07 and q > 66.0: s = Color("#9A7450") if u < 0.74 else Color("#B98F62")
	var l := Ruis.wolk(u * 30.0 + 60.0, q * 0.9, 7.0, 9)
	if Vector2((u - 0.78) * 2.3, (q - 58.0) / 21.0).length() < 0.8 + l * 0.5: s = Color("#8CC27A") if l > 0.55 else Color("#A9D586") if l > 0.36 else Color("#C8E59A")
	return s

## Het schuifraam in de zijwand. stand "dicht" of "open": dan is de onderste helft omhoog geschoven, en waait het gordijn naar binnen.
static func raam(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var open: bool = p.get("stand", "dicht") == "open"
	var a: float = M.RAAM[0]
	var z: float = M.RAAM[1]
	var b: float = M.RAAM[2]
	var o: float = M.RAAM[3]
	var hoek := func(s0: float, s1: float, r0: float, r1: float) -> Array: return [M.zij(s0, r0), M.zij(s1, r0), M.zij(s1, r1), M.zij(s0, r1)]
	v.vh(hoek.call(a - 0.045, z + 0.06, b - 5.0, o + 5.0), R.PAPIER, 2)
	v.vh(hoek.call(a - 0.01, z + 0.015, b - 1.0, o + 1.0), R.PAPIER, 5, VLAK)
	for x in range(int(M.zij(a, 0)[0]), int(M.zij(z, 0)[0])):
		var s: float = (x + 0.5 - M.VP.x) / (M.HOEK - M.VP.x)
		var u := (s - a) / (z - a)
		for y in range(int(M.zij(s, b)[1]), int(M.zij(s, o)[1])):
			var q: float = M.VP.y + (y + 0.5 - M.VP.y) / s
			var k := _buiten(u, q, x, y)
			var mid := (b + o) / 2.0
			var glas := not open or q < mid
			if glas and posmod(x + y, 23) in [3, 4, 7]: k = k.lightened(0.35)
			v.kleur(x, y, k)
			var lijst := false
			if glas: lijst = u < 0.07 or u > 0.93 or absf(u - 0.5) < 0.05 or q < b + 2.4 or (absf(q - mid) < 2.4 if not open else q > mid - 5.0) or (not open and q > o - 2.6)
			if open and absf(q - (b + (mid - b) * 0.5)) < 1.0 and glas: lijst = true
			if not open and (absf(q - (b + (mid - b) * 0.5)) < 0.9 or absf(q - (mid + (o - mid) * 0.5)) < 0.9): lijst = true
			if lijst: v.zet(x, y, R.PAPIER, 3 if absf(u - 0.5) < 0.05 or u < 0.07 else 2)
	v.vh([M.zij(a - 0.08, o + 1.0), M.zij(z + 0.10, o + 1.0), M.zij(z + 0.10, o + 6.0), M.zij(a - 0.08, o + 6.0)], R.PAPIER, 1)
	# een potje met een sprietje op de vensterbank
	var pot: Array = M.zij(1.13, o + 2.0)
	v.vh([[pot[0] - 4, pot[1] - 8], [pot[0] + 4, pot[1] - 8], [pot[0] + 3, pot[1]], [pot[0] - 3, pot[1]]], R.POT, 3)
	for q: Array in [[-5, -9], [0, -13], [5, -8]]: v.blad(pot[0], pot[1] - 8, pot[0] + q[0], pot[1] - 8 + q[1], 1.9, 0.5, R.BLAD, 3)
	# de roede en het gordijn
	var g0: Array = M.zij(a - 0.06, b - 7.0)
	var g1: Array = M.zij(z + 0.09, b - 7.0)
	var w := 1.0 if open else 0.0
	var plooi := func(x: int, y: int) -> int: return 1 + int(posmod(floori(x * 0.9 + sin(y * 0.05) * 2.0), 5) < 2) * 2
	v.vh([[g0[0], g0[1]], [g0[0] + 8, g0[1] - 1.6], [g0[0] + 5 - 14 * w, lerpf(g0[1], 142, 0.5)], [g0[0] + 3 - 22 * w, 138 - 8 * w], [g0[0] - 4 - 26 * w, 136 - 12 * w], [g0[0] - 2 - 12 * w, 88]], R.ROOD, plooi)
	v.vh([[g1[0] - 7, g1[1] + 1.6], [g1[0] + 4, g1[1] - 1.0], [g1[0] + 4, 148], [g1[0] - 5 - 8 * w, 147 - 3 * w], [g1[0] - 4 - 3 * w, 88]], R.ROOD, plooi)
	v.st([g0, g1], 2.0, R.NOOT, 4)
	v.ov(g0[0], g0[1], 2.2, 2.2, R.GOUD, 2)
	v.omlijn(7)
	return v.plaat(Vector2i(246, 140), rustig(1.0, -0.2))

# ------------------------------------------------------------------ de muizenklas

## In de plint zit een deurtje. stand "dicht" of "open": daarachter is ook een klas, met een bord en drie muizen. "om": een muis kijkt om.
static func muizenklas(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var stand: String = p.get("stand", "dicht")
	var q: Array = M.MUIZEN
	var in_ := func(pt: Vector2, g: float) -> bool:
		var m: float = (q[0] + q[2]) / 2.0
		var r: float = (q[2] - q[0]) / 2.0
		if absf(pt.x - m) > r + g or pt.y > q[3]: return false
		var t: float = q[1] + r * 0.8
		return pt.y > t or Vector2((pt.x - m) / (r + g), (pt.y - t) / (r * 0.8 + g)).length() <= 1.0
	v._vorm(Rect2(q[0] - 3, q[1] - 3, 28, 25), func(pt: Vector2) -> bool: return in_.call(pt, 2.0), R.HOUT, 3, {})
	if stand == "dicht":
		v._vorm(Rect2(q[0], q[1], 22, 21), func(pt: Vector2) -> bool: return in_.call(pt, 0.0), K.SALIE, func(x: int, _y: int) -> int: return 4 + 2 * int(posmod(x - q[0], 5) == 4), {})
		v.ov(q[2] - 5.0, q[3] - 9.0, 1.3, 1.3, R.GOUD, 1, {"kant": false})
	else:
		v._vorm(Rect2(q[0], q[1], 22, 21), func(pt: Vector2) -> bool: return in_.call(pt, 0.0), R.GOUD, func(_x: int, y: int) -> int: return 2 if y < q[3] - 6 else 4, {"kant": false})
		v.blok(q[0] + 5, q[1] + 3, q[2] - 5, q[1] + 10, R.NOOT, 4, {"kant": false, "lijn": false})
		v.blok(q[0] + 6, q[1] + 4, q[2] - 6, q[1] + 9, K.BORD, 5, VLAK)
		for x in range(q[0] + 8, q[2] - 8, 2): v.zet(x, q[1] + 6, R.PAPIER, 1)
		for i in 3:
			var m := Vector2(q[0] + 4 + i * 7, q[3] - 4)
			var om := stand == "om" and i == 1
			for s: int in [-1, 1]: v.ov(m.x + s * 2, m.y - 4, 1.6, 1.6, R.LILA, 3, {"kant": false, "lijn": false})
			v.ov(m.x, m.y - 1.6, 2.6, 2.4, R.LILA, 2, {"kant": false, "lijn": false})
			v.blok(m.x - 3, m.y + 0.6, m.x + 3, q[3], R.HOUT, 3 + i % 2, {"kant": false, "lijn": false})
			if om: v.kleur(int(m.x) - 2, int(m.y) - 2, OOG); v.kleur(int(m.x) + 1, int(m.y) - 2, OOG)
		v.vh([[q[0] - 1, q[1] + 8], [q[0] - 7, q[1] + 6], [q[0] - 7, q[3] + 2], [q[0] - 1, q[3]]], K.SALIE, 4)
	v.omlijn(7)
	return v.plaat(Vector2i(174, 198), func(_x: int, _y: int) -> float: return 0.6 if stand == "dicht" else 0.2)
