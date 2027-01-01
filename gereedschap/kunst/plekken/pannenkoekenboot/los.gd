# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat los is op de pannenkoekenboot: de stapel, de pan, de stroop, het roer, de toeter, de meeuw, wie er onder de tafel zit, het scheprad, de vlag, de rook en de golven.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Boot := preload("boot.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const KOEK: Array = [Color("#FFF4C4"), Color("#FFE39A"), Color("#F9C971"), Color("#E9A955"), Color("#D08A49"), Color("#AF6D45"), Color("#8C5444"), Color("#6C4040"), Color("#52313A"), Color("#3E2733")]
const STROOP: Array = [Color("#F9C58A"), Color("#DE8E50"), Color("#B9643C"), Color("#944A38"), Color("#743A36"), Color("#5B2F35"), Color("#472734"), Color("#382030"), Color("#2C1A2A"), Color("#221524")]
const OOG := Color("#3F3546")

static func _vol(_x: int, _y: int) -> float: return 0.3

static func _oog(v: Vel, x: int, y: int) -> void:
	for j in 2: for i in 2: v.kleur(x + i, y + j, OOG)
	v.kleur(x + 1, y, Color("#FDFAF2"))

# ------------------------------------------------------------------ de stapel

const TELT := [14, 30, 47]

## De stapel pannenkoeken. hoogte 0 past onder het zeil, 1 steekt erdoorheen, 2 is echt te hoog. scheef: hij zwaait.
static func stapel(p := {}) -> Art.Plaat:
	var n: int = TELT[int(p.get("hoogte", 2))]
	var s: float = p.get("scheef", 0.0)
	var v := Vel.new()
	var top := Vector2.ZERO
	var plek: Array = []
	for i in n:
		var t := i / 46.0
		var x := M.STAPEL.x + sin(i * 0.17 + 0.4) * (1.0 + t * 7.0) + (Ruis.punt(i, 1, 3) - 0.5) * 3.4 + s * t * t * 9.0
		var y := M.STAPEL.y - 2.0 - i * 4.5
		var b := 19.5 + (Ruis.punt(i, 2, 3) - 0.5) * 3.6 - t * 1.6
		v.ov(x, y + 0.9, b, 3.0, KOEK, 5, {"lijn": false, "kant": false})                  # de schaduw eronder
		v.ov(x, y - 0.2, b, 3.0, KOEK, 2 + int(Ruis.punt(i, 9, 3) > 0.7), {"lijn": false, "kant": false})
		v.ov(x + 1.5, y - 1.2, b - 2.2, 1.8, KOEK, 1, {"lijn": false, "kant": false})
		if i % 2: v.ov(x + (Ruis.punt(i, 4, 3) - 0.5) * b * 1.3, y + 0.2, 3.4, 0.8, KOEK, 4, {"lijn": false, "kant": false})
		plek.append([x, y, b])
		top = Vector2(x, y)
	for q: Array in [[0, -0.62, 5], [0, 0.10, 8], [0, 0.66, 4], [13, -0.30, 4], [15, 0.52, 5], [27, 0.0, 4], [30, -0.66, 3]]:      # stroop die over de rand loopt, van bovenaf geteld
		var van := n - 1 - int(q[0])
		if van < 2: continue
		var punten := []
		for i in int(q[2]) + 1:
			var w: Array = plek[maxi(0, van - i)]
			punten.append([w[0] + float(q[1]) * w[2], w[1] + sqrt(maxf(0.0, 1.0 - float(q[1]) * float(q[1]))) * 2.0])
		if punten.size() > 1:
			v.slinger(punten, 3.4, STROOP, 3, {"lijn": false})
			v.ov(punten[-1][0], punten[-1][1], 2.3, 2.5, STROOP, 2, {"lijn": false})
	# bovenop: een klont boter, en op de hoogste stapel een vlaggetje
	v.ov(top.x, top.y - 1.4, 15.5, 2.1, STROOP, 2, {"lijn": false, "kant": false})
	v.blok(top.x - 2, top.y - 6, top.x + 5, top.y - 2, R.GOUD, 1)
	if n == 47:
		v.st([[top.x + 10, top.y - 2], [top.x + 10, top.y - 18]], 1.2, R.HOUT, 3)
		v.vh([[top.x + 11, top.y - 18], [top.x + 21, top.y - 15], [top.x + 11, top.y - 11]], R.ROOD, 3)
	v.omlijn(6)
	# achter de schulprand van het zeil is hij niet te zien
	for y in range(M.ZEIL[0] + 11, M.ZEIL[2] + 1): for x in range(M.STAPEL.x - 40, mini(206, M.STAPEL.x + 40)): if y >= M.ZEIL[0] + 11 and y < Boot.schulp(x + 0.5): v.wis(x, y)
	return v.plaat(M.STAPEL, func(x: int, y: int) -> float: return Boot.licht(x, y) * 0.6 if y > M.ZEIL[1] else -0.1)

# ------------------------------------------------------------------ koken

## De pan op het fornuis. beeld 0: hij bakt. 1: hop, 2: hij draait zich om, 3: hij komt weer neer.
static func pan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var d: int = [0, -2, 0, 1][k]
	v.st([[66, 223 + d], [84, 219 + d * 2]], 2.6, R.NOOT, 4)
	v.vh([[38, 221 + d], [70, 221 + d], [67, 227 + d], [41, 227 + d]], R.IJZER, 5)
	v.ov(54, 221 + d, 16, 2.6, R.IJZER, 3)
	v.ov(54, 221 + d, 13.6, 1.7, R.IJZER, 6, {"kant": false, "lijn": false})
	match k:
		0:
			v.ov(54, 220.6, 11.6, 2.0, KOEK, 2, {"lijn": false})
			for q: Array in [[48, 220], [55, 221], [60, 220]]: v.zet(q[0], q[1], KOEK, 4)
		1: v.ovs(55, 207, 12.0, 2.8, -14, KOEK, 3)
		2:
			v.ovs(52, 194, 4.6, 11.4, 24, KOEK, 3)
			v.ovs(53, 194, 2.4, 8.6, 24, KOEK, 4, {"kant": false, "lijn": false})
		3: v.ovs(53, 206, 12.0, 3.0, 12, KOEK, 4)
	v.omlijn(6)
	if k != 0: for q: Array in [[44, 216], [62, 215], [50, 213]]: v.kleur(q[0], int(q[1]) - k, Color("#FFF1C2"))
	return v.plaat(Vector2i(54, 226), func(x: int, y: int) -> float: return Boot.licht(x, y) * 0.4)

static func damp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	for s in 2:
		for y in range(0, 26):
			var t := 1.0 - y / 26.0
			var x := 44.0 + s * 18.0 + sin(y * 0.30 + k * PI / 2.0 + s * 2.0) * (1.0 + y * 0.10)
			v.kleur(int(x), 215 - y, Color(1.0, 0.97, 0.92, 0.55 * t + 0.08))
	return v.plaat(Vector2i(54, 226), _vol)

## De stroop op de hoek van de tafel. beeld 0 staat, 1 wankelt, 2 ligt om: alles loopt over het kleed.
static func stroop(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	if k < 2:
		var s := 2.6 * k
		v.vh([[121, 231], [122 + s * 0.4, 219], [133 + s * 1.2, 219 + k], [134 + s * 0.4, 231]], STROOP, 2)
		v.blok(122 + s, 221 + k, 133 + s, 227 + k, R.PAPIER, 1, {"lijn": false})
		v.ov(127.5 + s * 1.2, 218 + k, 6.6, 2.0, R.GOUD, 3)
		v.st([[127 + s * 1.3, 217 + k], [131 + s * 2.0, 208 + k]], 1.5, R.HOUT, 2)
	else:
		v.vh([[118, 222], [131, 221], [131, 231], [118, 231]], STROOP, 2)
		v.blok(120, 222, 126, 231, R.PAPIER, 1, {"lijn": false})
		v.ov(131.5, 226, 2.2, 5.2, R.GOUD, 4)
		v.ov(139, 230.4, 9, 1.8, STROOP, 1, {"lijn": false})
		for q: Array in [[133, 246], [136, 254], [139, 242]]: v.st([[q[0], 231], [q[0], q[1]]], 2.6, STROOP, 2, {"lijn": false})
		v.ov(137, 263.5, 11, 2.0, STROOP, 1)
		v.st([[136, 232], [136, 263]], 2.0, STROOP, 1, {"lijn": false})
		v.ov(146, 262, 2.6, 2.0, R.GOUD, 3)
	v.omlijn(6)
	return v.plaat(Vector2i(127, 231), func(x: int, y: int) -> float: return Boot.licht(x, y) * 0.5)

# ------------------------------------------------------------------ varen

## Het roer draait vanzelf: er staat niemand achter.
static func roer(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var m := Vector2(M.ROER)
	v.vh([[m.x - 4, m.y], [m.x + 4, m.y], [m.x + 7, 270], [m.x - 7, 270]], R.NOOT, 4)
	for i in 8:
		var a := TAU * i / 8.0 + k * 0.26
		var r := Vector2(cos(a), sin(a))
		v.st([[m.x, m.y], [m.x + r.x * 20.5, m.y + r.y * 20.5]], 2.4, R.HOUT, 3)
		v.ov(m.x + r.x * 20.0, m.y + r.y * 20.0, 2.0, 2.0, R.HOUT, 2)
	v._vorm(Rect2(m.x - 17, m.y - 17, 34, 34), func(q: Vector2) -> bool:
		var d := q.distance_to(m)
		return d < 15.6 and d > 11.4, R.NOOT, func(x: int, y: int) -> int:
			var a := fposmod((Vector2(x + 0.5, y + 0.5) - m).angle() - k * 0.26, TAU / 8.0)
			return 3 if a > 0.14 else 5, {})
	v.ov(m.x, m.y, 4.0, 4.0, R.GOUD, 3, {"bol": true})
	v.omlijn(6)
	return v.plaat(Vector2i(M.ROER.x, 270), _vol)

## De koperen toeter op het dak van de stuurhut. beeld 1: hij toetert.
static func toeter(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var g := 1.0 * k
	v.blok(216, 178, 224, 186, R.IJZER, 4)
	v.st([[222, 176], [208, 173]], 4.4, R.GOUD, 3)
	v.vh([[212, 170], [212, 177], [200 - g, 184 + g], [196 - g, 184 + g], [196 - g, 163 - g], [200 - g, 163 - g]], R.GOUD, 2)
	v.ov(197 - g, 173.5, 3.0, 11.0 + g, R.GOUD, 4)
	v.ov(197 - g, 173.5, 1.6, 8.0 + g, R.PRUIM, 6, {"kant": false, "lijn": false})
	v.ov(226, 176, 5.2, 5.4, R.ROOD, 3, {"bol": true})
	v.omlijn(6)
	if k == 1:
		for q: Array in [[188, 8.0], [182, 12.0]]:
			for i in range(-6, 7):
				var a := i * 0.13
				v.kleur(int(float(q[0]) + 6.0 - cos(a) * 6.0), int(173.5 + sin(a) * float(q[1]) * 1.4), Color("#FFF6D6"))
	return v.plaat(Vector2i(218, 186), _vol)

## Het scheprad is gemaakt van koekenpannen. beeld 0 tot 3: samen een achtste slag.
static func scheprad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var m := Vector2(M.RAD)
	for i in 8:
		var a := TAU * (i + k / 4.0) / 8.0
		var r := Vector2(cos(a), sin(a))
		v.st([[m.x, m.y], [m.x + r.x * 20, m.y + r.y * 20]], 2.4, R.HOUT, 3)
		v.ov(m.x + r.x * 22.0, m.y + r.y * 22.0, 7.2, 7.2, R.IJZER, 3)
		v.ov(m.x + r.x * 22.0, m.y + r.y * 22.0, 5.4, 5.4, R.IJZER, 6, {"kant": false})
		if i % 2 == 0: v.ov(m.x + r.x * 22.0, m.y + r.y * 22.0, 4.4, 4.4, KOEK, 2, {"bol": true, "lijn": false})
	v._vorm(Rect2(m.x - 18, m.y - 18, 36, 36), func(q: Vector2) -> bool:
		var d := q.distance_to(m)
		return d < 15.0 and d > 12.2, R.GOUD, 3, {})
	v.ov(m.x, m.y, 5.0, 5.0, R.GOUD, 2, {"bol": true})
	v.omlijn(7)
	for y in range(M.WATER + 1, 360): for x in range(0, 90): v.wis(x, y)
	for i in 26:                                                         # schuim
		var x := 10 + Ruis.heel(i, k, 5) % 66
		var y := M.WATER - 4 + Ruis.heel(i, k + 9, 5) % 8 - int(4.0 * sin(PI * (x - 10) / 66.0))
		v.ov(x, y, 1.6 + Ruis.punt(i, k, 7) * 1.6, 1.3, R.PAPIER, 0, {"lijn": false, "kant": false})
	return v.plaat(M.RAD, _vol)

static func vlag(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var m := M.MAST
	v.blok(m.x - 1, 58, m.x + 1.6, m.y + 6, R.PAPIER, 3)
	v.ov(m.x, 57, 2.2, 2.2, R.GOUD, 2)
	for i in 36:
		var x := m.x - 2 - i
		var g := sin(i * 0.26 - k * PI / 2.0) * (0.4 + i * 0.075)
		for j in 23:
			if i > 30 and absi(j - 11) < (i - 30) * 1.5: continue
			var d := Vector2(i - 15, (j - 11) * 1.15).length()
			var t := 3 - int(cos(i * 0.26 - k * PI / 2.0) * 1.3)
			if d < 8.6: v.zet(x, int(62 + j + g), KOEK, t - 1 + int(d > 7.0) * 2)
			else: v.zet(x, int(62 + j + g), R.PETROL, t)
			if absf(d - 2.4) < 1.0 and j < 12: v.zet(x, int(62 + j + g), R.GOUD, 1)
	v.omlijn(7)
	return v.plaat(M.MAST, _vol)

static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	for i in 5:                                                          # ronde wolkjes, net pannenkoeken
		var t := (i + k / 4.0) / 5.0
		var r := 2.4 + sin(t * PI * 0.8) * 6.0
		var m := Vector2(233 - t * t * 46.0 + sin(i * 2.1) * 2.0, 140 - t * 72.0)
		for y in range(int(m.y - r), int(m.y + r) + 1): for x in range(int(m.x - r * 1.4), int(m.x + r * 1.4) + 1):
			var d := Vector2((x - m.x) / 1.35, y - m.y).length() / r
			if d < 1.0: v.kleur(x, y, Color(Color("#FFF8EA") if (x - m.x) * 0.5 - (y - m.y) > -r * 0.62 else Color("#E4DEDC"), 0.92 if t < 0.5 else (0.72 if t < 0.8 else 0.42)))
	return v.plaat(Vector2i(234, 142), _vol)

## De golven langs de boot, en het kielzog. Ze lopen naar links, want de boot vaart naar rechts.
static func golven(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var wit := Color("#F4FBF4")
	for i in 46:
		var y := 206 + Ruis.heel(i, 1, 4) % 152
		if y > 236 and y < 338: continue
		var x := posmod(Ruis.heel(i, 2, 4) % 300 - k * (3 if y < 240 else 7), 300) - 15
		var b := (5 if y < 240 else 12) + Ruis.heel(i, 3, 4) % 9
		for j in b: if j % 9 != 7: v.kleur(x + j, y + int(sin(j * 0.5) * 0.8), Color(wit, 0.42 if y < 240 else 0.62))
	for x in range(8, 258):                                               # schuim langs de romp
		var h := 1.4 + 1.3 * sin(x * 0.21 + k * PI / 2.0) + 1.0 * Ruis.punt(x / 3, k, 6)
		for j in int(maxf(1.0, h)): v.kleur(x, M.WATER + 2 - j, Color(wit, 0.92))
	for i in 20:                                                         # de boeggolf
		var t := i / 20.0
		for j in int(5.0 * (1.0 - t)) + 1: v.kleur(int(250 + t * 19), int(M.WATER - 2 - j + t * 8.0 + sin(t * 9.0 + k) * 1.0), Color(wit, 0.9 - t * 0.3))
	return v.plaat(Vector2i(0, 0), _vol)

# ------------------------------------------------------------------ wie er is

## De meeuw op de rand van het zeil loert naar de stapel. beeld 1: hij strekt zijn nek. 2: hij heeft er een.
static func meeuw(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var wit: Array = R.PAPIER
	for x: int in [204, 209]: v.st([[x, 146], [x, 152]], 1.3, R.KOPER, 2)
	v.vh([[212, 138], [224, 141], [223, 144], [210, 146]], R.IJZER, 1)
	v.ov(207, 141, 8.0, 6.0, wit, 1, {"bol": true})
	v.ovs(210, 140, 7.4, 3.8, 14, R.IJZER, 1)
	var kop := Vector2(200, 130) if k == 0 else Vector2(193, 132)
	v.st([[203, 139], [kop.x, kop.y]], 5.0, wit, 1, {"lijn": false})
	v.ov(kop.x, kop.y, 4.8, 4.5, wit, 0, {"bol": true})
	v.vh([[kop.x - 4, kop.y - 1.4], [kop.x - 11, kop.y + 1.6], [kop.x - 9, kop.y + 3.4], [kop.x - 3, kop.y + 2.4]], R.GOUD, 2)
	v.zet(int(kop.x - 9), int(kop.y + 2), R.ROOD, 3)
	if k == 2: v.ovs(kop.x - 12, kop.y + 5, 9.0, 2.6, 60, KOEK, 2)
	v.omlijn(6)
	for j in 2: for i in 2: v.kleur(int(kop.x) - 2 + i, int(kop.y) - 2 + j, OOG)
	v.kleur(int(kop.x) - 2, int(kop.y) - 2, Color("#FDFAF2"))
	for i in 4: v.kleur(int(kop.x) - 3 + i, int(kop.y) - 3, Color("#6E6A8C"))         # hij kijkt alsof hij niets van plan is
	return v.plaat(Vector2i(207, 152), _vol)

## De verstekeling onder het tafelkleed. beeld 0: alleen het puntje van een staart. 1: een poot op zoek. 2: twee ogen in het donker. 3: hij heeft een pannenkoek.
static func verstekeling(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var vacht: Array = R.MUUR
	v.slinger([[97, 262], [89, 266], [84, 261], [87, 253]], 5.4, vacht, func(x: int, y: int) -> int: return 7 if posmod(int(Vector2(x - 92, y - 256).angle() * 7.0), 4) < 2 else 3)
	v.ov(87.4, 252.6, 2.6, 2.6, vacht, 7, {"lijn": false})
	if k >= 2:
		for y in range(245, 262): for x in range(103, 127): if Vector2((x - 115) / 11.0, (y - 262) / 15.0).length() < 1.0: v.zet(x, y, R.PRUIM, 8)
		for x: int in [110, 118]: for j in 3: for i in 3: v.kleur(x + i, 252 + j, Color("#FFE9A0") if not (i == 1 and j > 0) else OOG)
		for q: Array in [[101, 248, 100, 262], [128, 248, 130, 262]]: v.st([[q[0], q[1]], [q[2], q[3]]], 2.4, R.ROOD, 2)       # het kleed, opzij
	if k == 1: v.slinger([[122, 262], [133, 263], [140, 258]], 5.0, vacht, 3)
	if k == 1: v.ov(141, 257, 3.6, 3.2, R.PAPIER, 1)
	if k == 3:
		v.ov(115, 262, 12.0, 3.4, KOEK, 2)
		for x: int in [105, 125]: v.ov(x, 261, 3.2, 2.8, R.PAPIER, 1)
	v.omlijn(6)
	return v.plaat(Vector2i(114, 264), func(x: int, y: int) -> float: return Boot.licht(x, y) * 0.6)
