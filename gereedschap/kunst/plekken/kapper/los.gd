# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in de kapsalon wat het verhaal kan laten bewegen, verwisselen of weghalen.
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

static func _boog(q: Vector2, g: Array, groei: float) -> bool:
	var r: float = (g[2] - g[0]) * 0.5
	var m := Vector2(g[0] + r, g[1] + r)
	if q.y > m.y: return absf(q.x - m.x) <= r + groei and q.y <= g[3] + groei
	return q.distance_to(m) <= r + groei

## Een grote spiegel met een leeg glas. welke: 1 of 2; glans: er glijdt een streep licht overheen (0 = de gewone streep, 1 en 2 = verder).
static func spiegel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var g: Array = M.GLAS1 if int(p.get("welke", 1)) == 1 else M.GLAS2
	var m := Vector2((g[0] + g[2]) * 0.5, g[1] + (g[2] - g[0]) * 0.5)
	var kader := Rect2(g[0] - 7, g[1] - 7, g[2] - g[0] + 14, g[3] - g[1] + 14)
	v._vorm(kader, func(q: Vector2) -> bool: return _boog(q, g, 5.0), R.GOUD, 3, {})
	v._vorm(kader, func(q: Vector2) -> bool: return _boog(q, g, 2.4), R.GOUD, 5, {"lijn": false})
	var s: int = [20, 52, 84][int(p.get("glans", 0))]
	v._vorm(kader, func(q: Vector2) -> bool: return _boog(q, g, 0.0), Kamer.GLAS, func(x: int, y: int) -> int:
		var u: int = x - g[0] + (y - g[1]) / 2
		return 1 + int(y > g[1] + 52) - int(u > s and u < s + 7 or u > s + 10 and u < s + 12), {"kant": false})
	for k: float in [-1.0, 1.0]:                                             # een krul aan allebei de kanten, en een schelp bovenop
		v.slinger([[m.x + k * 6, g[1] - 7], [m.x + k * 14, g[1] - 6], [m.x + k * 18, g[1] - 1], [m.x + k * 14, g[1] + 1]], 2.4, R.GOUD, 3)
	for i in 5: v.vh([[m.x - 1.4, g[1] - 2], [m.x + (i - 2) * 3.0 - 1.6, g[1] - 11 + absf(i - 2) * 1.6], [m.x + (i - 2) * 3.0 + 1.6, g[1] - 11 + absf(i - 2) * 1.6], [m.x + 1.4, g[1] - 2]], R.GOUD, 2 + i % 2, {"kant": false})
	v.omlijn()
	return v.plaat(M.SPIEGEL1 if int(p.get("welke", 1)) == 1 else M.SPIEGEL2, Kamer.licht)

## De hoge spiegel. Je ziet er de kamer in, met een deur erbij die er in de kamer niet is. stand: "dicht", "kier" of "open" (er komt iemand aan: je ziet al een schaduw).
static func deurspiegel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.DEURSPIEGEL)
	var stand: String = p.get("stand", "dicht")
	var x0 := m.x - 17
	var x1 := m.x + 17
	var y0 := m.y - 176
	var y1 := m.y - 8
	v.blok(x0 - 6, y0 + 4, x1 + 6, m.y - 2, R.NOOT, 3, {"rond": 3.0})
	v.ov(m.x, y0 + 4, 17, 10, R.NOOT, 3)
	v.ov(m.x, y0 - 2, 5, 5, R.GOUD, 2, {"bol": true})
	for k: float in [-1.0, 1.0]: v.blok(m.x + k * 19 - 4, m.y - 6, m.x + k * 19 + 4, m.y, R.NOOT, 4, {"rond": 2.0})
	v.blok(x0 - 2, y0 + 8, x1 + 2, y1 + 2, R.GOUD, 4, {"lijn": false})
	var voet := 176.0
	var mid := m.x + 1
	for y in range(int(y0) + 10, int(y1)):
		for x in range(int(x0), int(x1)):
			var q := Vector2(x + 0.5, y + 0.5)
			if y < voet:
				v.zet(x, y, Kamer.PERZIK, 4 if y > voet - 3 else 3 + int(posmod(x, 12) < 6) * -1)
			else:                                                             # de vloer, met dezelfde blokken
				var z := 60.0 / (q.y - voet + 26.0)
				var t := posmod(floori((q.x - mid) * z / 7.0 + 50.0) + floori(z * 9.0), 2)
				v.zet(x, y, Kamer.TEGELB if t else R.PAPIER, 3)
	# de deur
	var dy0 := voet - 58.0
	v._vorm(Rect2(mid - 14, dy0 - 4, 28, 64), func(q: Vector2) -> bool: return q.x > mid - 13 and q.x < mid + 13 and q.y > dy0 + 9 and q.y < voet or q.distance_to(Vector2(mid, dy0 + 10)) < 13.0 and q.y <= dy0 + 10, R.PAPIER, 2, {})
	var in_deur := func(q: Vector2) -> bool: return q.x > mid - 10 and q.x < mid + 10 and q.y > dy0 + 10 and q.y < voet or q.distance_to(Vector2(mid, dy0 + 11)) < 10.0 and q.y <= dy0 + 11
	if stand == "dicht":
		v._vorm(Rect2(mid - 11, dy0, 22, 60), in_deur, R.GROEN, 4, {})
		for k: Array in [[-7, 14, 0, 30], [1, 14, 8, 30], [-7, 34, 0, 53], [1, 34, 8, 53]]: v.blok(mid + k[0], dy0 + k[1], mid + k[2] - 1, dy0 + k[3], R.GROEN, 5, {"lijn": false})
		v.ov(mid + 7, dy0 + 33, 1.6, 1.6, R.GOUD, 1)
		for x in range(int(mid) - 10, int(mid) + 10): v.kleur(x, int(voet) - 1, Color("#FFEBAA"))      # er schijnt licht onderdoor
	else:
		v._vorm(Rect2(mid - 11, dy0, 22, 60), in_deur, R.GOUD, 0, {"kant": false})
		for y in range(int(dy0), int(voet)):
			for x in range(int(mid) - 10, int(mid) + 10):
				if in_deur.call(Vector2(x + 0.5, y + 0.5)): v.kleur(x, y, [Color("#FFFBE4"), Color("#FFF2C2"), Color("#FFE59C")][clampi(Vel.trap(Vector2((x - mid) / 9.0, (y - voet + 14) / 34.0).length() * 2.0, x, y), 0, 2)])
		var b := 15.0 if stand == "kier" else 5.0
		v.vh([[mid - 10, dy0 + 4], [mid - 10 + b, dy0 + (2 if stand == "kier" else 7)], [mid - 10 + b, voet + (1 if stand == "kier" else 4)], [mid - 10, voet]], R.GROEN, 4)
		for y in range(int(voet), int(y1)):                                   # de baan licht op de vloer
			for x in range(int(x0), int(x1)):
				var s := y - voet
				var l := mid - 10 + b - s * (0.12 if stand == "kier" else 0.30)
				var r := mid + 10 + s * 0.34
				if x > l and x < r and s < 52 and (s < 40 or (x + y) % 2): v.tint(x, y, -2)
		if stand == "open":                                                   # iemand met lange oren: je ziet alleen zijn schaduw
			v._vorm(Rect2(mid - 12, voet, 32, 46), func(q: Vector2) -> bool:
				var s := q.y - voet
				var u := (q.x - mid - 1 - s * 0.12) / (1.0 + s * 0.02)
				if s < 20: return absf(u) < 4.5
				if s < 31: return Vector2(u / 6.2, (s - 25.0) / 6.4).length() < 1.0
				return s < 44 and absf(absf(u) - 3.0) < 1.6, R.LILA, 6, {"kant": false, "lijn": false})
	for i in 46:                                                            # een streep glans over het glas
		var y := int(y0) + 16 + i
		for d: int in [0, 1, 2, 5]: if x0 + 26 - i * 0.6 + d > x0: v.tint(int(x0 + 26 - i * 0.6) + d, y, -1)
	v.omlijn()
	return v.plaat(M.DEURSPIEGEL, Kamer.licht)

# ------------------------------------------------------------------ pruiken

static func _krul(v: Vel, x: float, y: float, r: float, rij: Array, toon: int, draai := 0.0) -> void:
	v.ov(x, y, r, r, rij, toon, {"bol": true})
	var s := []
	for i in 10: s.append([x + cos(draai + i * 0.85) * (r - 1.4) * (1.0 - i * 0.09), y + sin(draai + i * 0.85) * (r - 1.4) * (1.0 - i * 0.09)])
	v.st(s, 0.9, rij, toon + 2, {"kant": false, "lijn": false})

## nr 1: een toren van krullen, met bovenop een bootje. 2: een bos krullen ("wakker": het was helemaal geen pruik). 3: lang en blond, met een pony en een strik. 4: blauw, met twee knotten.
static func pruik(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var nr: int = p.get("nr", 1)
	var x := float(M.PRUIKEN[nr - 1])
	var y := float(M.PLANK)
	match nr:
		1:
			var s: float = p.get("schommel", 0.0)
			v.blok(x - 7, y - 16, x + 7, y - 1, R.ROZE, 5, {"rond": 2.0})
			for q: Array in [[-8, -10, 4.4], [8, -10, 4.4], [-9, -4, 3.6], [9, -4, 3.6]]: _krul(v, x + q[0], y + q[1], q[2], R.ROZE, 2, q[0])
			v.ov(x, y - 19, 11.5, 8.5, R.ROZE, 2, {"bol": true})
			v.ov(x, y - 27, 9.0, 6.4, R.ROZE, 2, {"bol": true})
			for q: Array in [[-6, -21, 4.0], [6, -21, 4.0], [0, -23, 4.2], [-4, -29, 3.4], [4, -29, 3.4]]: _krul(v, x + q[0], y + q[1], q[2], R.ROZE, 2, q[0] * 0.7)
			v.vh([[x - 7, y - 34 + s], [x + 7, y - 34 - s], [x + 4, y - 30], [x - 4, y - 30]], R.BLAUW, 3)
			v.st([[x, y - 33], [x + s * 0.6, y - 43]], 1.0, R.NOOT, 4, {"kant": false})
			v.vh([[x + 1 + s * 0.5, y - 43], [x + 6 + s * 0.3, y - 35], [x + 1, y - 35]], R.PAPIER, 1)
		2:
			var wakker: bool = p.get("wakker", false)
			if wakker:
				for k: float in [-1.0, 1.0]: v.ov(x + k * 5, y - 0.6, 3.4, 1.8, R.ROZE, 3)
			for q: Array in [[-10, -12, 5.4], [-11, -20, 5.4], [-7, -28, 5.4], [0, -31, 5.6], [7, -28, 5.4], [11, -20, 5.4], [10, -12, 5.4], [-5, -7, 4.6], [5, -7, 4.6], [-5, -20, 6.0], [5, -20, 6.0], [0, -13, 5.6]]: _krul(v, x + q[0], y + q[1], q[2], R.KOPER, 2, q[0] + q[1])
			if wakker:
				for k: float in [-1.0, 1.0]:
					v.ov(x + k * 4.4, y - 18, 3.5, 3.9, R.PAPIER, 0, {"kant": false})
					v.ov(x + k * 4.4 + 0.3, y - 17.6, 2.0, 2.6, R.NOOT, 9, {"kant": false, "lijn": false})
					v.kleur(int(x + k * 4.4 + 1), int(y - 19), Color("#FFFDF2"))
				v.ov(x, y - 13, 2.0, 1.5, R.NOOT, 8, {"kant": false, "lijn": false})
				v.slinger([[x - 3, y - 10.5], [x, y - 9.4], [x + 3, y - 10.5]], 1.0, R.NOOT, 7, {"kant": false, "lijn": false})
		3:
			v.blok(x - 9, y - 18, x + 9, y - 1, R.GEELV, func(px: int, _py: int) -> int: return 5 + int(posmod(px, 3) == 0), {"rond": 2.0})
			for k: float in [-1.0, 1.0]:
				v.vh([[x + k * 4, y - 24], [x + k * 11, y - 20], [x + k * 12, y - 9], [x + k * 15, y - 2], [x + k * 12, y], [x + k * 6, y], [x + k * 7, y - 9]], R.GEELV, func(px: int, _py: int) -> int: return 2 + int(posmod(px, 3) == 0) + int(k < 0))
				v.ov(x + k * 14, y - 3, 2.6, 2.6, R.GEELV, 1, {"bol": true})
			v._vorm(Rect2(x - 12, y - 31, 24, 20), func(q: Vector2) -> bool: return ((q - Vector2(x, y - 18)) / Vector2(11.6, 12.6)).length() < 1.0 and q.y < y - 12, R.GEELV, func(px: int, py: int) -> int: return 2 + int(posmod(px, 3) == 0) + int(py > y - 15) - int(px > x + 1 and px < x + 6 and py < y - 22), {})
			for k: float in [-1.0, 1.0]: v.vh([[x + 6, y - 27], [x + 6 + k * 7, y - 31], [x + 6 + k * 7, y - 23]], R.BLAUW, 3)
			v.ov(x + 6, y - 27, 2.0, 2.0, R.BLAUW, 2)
		4:
			v.blok(x - 9, y - 18, x + 9, y - 4, R.BLAUW, 6, {"rond": 2.0})
			for k: float in [-1.0, 1.0]:
				_krul(v, x + k * 11, y - 31, 6.4, R.BLAUW, 2, k)
				v.st([[x + k * 7, y - 27], [x + k * 11.5, y - 24]], 2.6, R.ROOD, 2)
				v.vh([[x + k * 5, y - 24], [x + k * 12, y - 19], [x + k * 13, y - 8], [x + k * 9, y - 3], [x + k * 5, y - 5], [x + k * 7, y - 10]], R.BLAUW, 3 if k < 0 else 2)
			v._vorm(Rect2(x - 13, y - 29, 26, 18), func(q: Vector2) -> bool: return ((q - Vector2(x, y - 15)) / Vector2(12.6, 13.0)).length() < 1.0 and q.y < y - 12.5 + absf(q.x - x) * 0.2, R.BLAUW, func(px: int, py: int) -> int: return 3 + int(posmod(px, 4) == 0) - int(px > x + 1 and px < x + 7 and py < y - 20) + int(py > y - 15), {})
	v.omlijn()
	return v.plaat(Vector2i(int(x), M.PLANK), Kamer.licht)

# ------------------------------------------------------------------ de rest

## De paal voor de deur: strepen die omhoog lijken te draaien. beeld 0 tot 3.
static func paal(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.PAAL)
	var k: int = p.get("beeld", 0)
	v.blok(m.x + 4, m.y - 66, m.x + 15, m.y - 62, R.GOUD, 4)
	v.blok(m.x + 4, m.y - 16, m.x + 15, m.y - 12, R.GOUD, 4)
	for y in range(int(m.y) - 78, int(m.y) - 4):
		for x in range(int(m.x) - 8, int(m.x) + 8):
			var u := (x + 0.5 - m.x) / 8.0
			var s := fposmod(y + asin(clampf(u, -1.0, 1.0)) * 7.0 + k * 6.0, 24.0)
			var rij: Array = R.ROOD if s < 7.0 else R.PAPIER if s < 12.0 else R.BLAUW if s < 19.0 else R.PAPIER
			v.zet(x, y, rij, (3 if rij != R.PAPIER else 1) + (2 if u < -0.7 else 1 if u < -0.3 else 0 if u < 0.25 else -1 if u < 0.6 else 1))
	for q: Array in [[-82, -76], [-6, 0]]: v.blok(m.x - 10, m.y + q[0], m.x + 10, m.y + q[1], R.GOUD, 3, {"rond": 2.0})
	v.ov(m.x, m.y - 89, 8, 8, R.GOUD, 0, {"bol": true})
	v.ov(m.x, m.y + 2, 4.0, 3.4, R.GOUD, 3, {"bol": true})
	v.omlijn()
	return v.plaat(M.PAAL, Kamer.licht)

## De droogkap. aan: hij gloeit, en trilt een beetje.
static func droogkap(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.DROOGKAP)
	var aan: bool = p.get("aan", false)
	var d := float(p.get("tril", 0))
	v.st([[m.x - 23, m.y - 2], [m.x - 23, m.y - 104], [m.x - 14, m.y - 112]], 3.4, R.LOOD, 2)
	v.ov(m.x - 23, m.y - 2, 8, 3, R.LOOD, 3)
	var c := Vector2(m.x + d, m.y - 100)
	v._vorm(Rect2(c.x - 19, c.y - 20, 38, 42), func(q: Vector2) -> bool: return ((q - c) / Vector2(18.5, 20)).length() < 1.0 and q.y < c.y + 9, R.LOOD, 1, {"bol": true})
	v.blok(c.x - 19, c.y + 6, c.x + 19, c.y + 12, R.ROOD, 3, {"rond": 2.0})
	if aan:
		for x in range(int(c.x) - 15, int(c.x) + 15): for y in 5: if y < 2 or (x + y) % 2 == 0: v.kleur(x, int(c.y) + 12 + y, [Color("#FFF3C4"), Color("#FFE29A"), Color("#FFC877"), Color("#FFC877"), Color("#FFB866")][y])
	for i in 4: v.st([[c.x - 9 + i * 6, c.y - 10], [c.x - 9 + i * 6, c.y - 2]], 1.6, R.NOOT if not aan else R.GOUD, 7 if not aan else 1, {"kant": false, "lijn": false})
	v.ov(c.x, c.y - 20, 4, 3, R.ROOD, 3, {"bol": true})
	v.ov(c.x + 13, c.y + 9, 1.6, 1.6, R.GROEN if aan else R.NOOT, 1 if aan else 7, {"kant": false, "lijn": false})
	v.omlijn()
	return v.plaat(M.DROOGKAP, Kamer.licht)

## De schaar op het marmeren blad. open: 0, 1 of 2.
static func schaar(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.SCHAAR.x - 1, M.SCHAAR.y - 5)
	var a: float = [0.10, 0.30, 0.55][int(p.get("open", 0))]
	for k: float in [-1.0, 1.0]:
		var d := Vector2.from_angle(-0.14 + k * a * 0.8)
		var n := d.orthogonal() * k
		var t := m + d * 17.0
		v.vh([[m.x - n.x * 2.2, m.y - n.y * 2.2], [t.x, t.y], [m.x + n.x * 1.6, m.y + n.y * 1.6]], R.LOOD, 1 if k < 0 else 2)
		var g := m - d.rotated(-k * 0.34) * 10.0
		v.st([[m.x, m.y], [g.x, g.y]], 2.4, R.ROOD, 3)
		v.ov(g.x - d.x * 3, g.y - d.y * 3 + k * -1.0, 5.0, 4.4, R.ROOD, 3)
		v.ov(g.x - d.x * 3, g.y - d.y * 3 + k * -1.0, 2.6, 2.1, R.PAPIER, 3, {"kant": false, "lijn": false})
	v.ov(m.x, m.y, 1.6, 1.6, R.GOUD, 2, {"kant": false})
	v.omlijn()
	return v.plaat(M.SCHAAR, Kamer.licht)

const HAAR := [R.KOPER, R.GEELV, R.NOOT, R.ROZE, R.KAFT, R.GROEN]

## Haren op de vloer. stand: "weinig" (een paar plukjes), "berg" (een hele berg) of "ogen" (en daar zit iemand in).
static func haren(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.HAREN)
	var stand: String = p.get("stand", "weinig")
	if stand == "weinig":
		for i in 74:                                                        # knipsels, op drie hoopjes en ertussen
			var hoop: Array = [[-16, -5, 13, 4.6], [6, -8, 12, 4.2], [22, -3, 10, 3.6]][i % 3]
			var a := Ruis.punt(i, 1, 6) * TAU
			var ver := sqrt(Ruis.punt(i, 2, 6)) * (1.0 if i % 5 else 1.5)
			var q := Vector2(m.x + hoop[0] + cos(a) * hoop[2] * ver, m.y + hoop[1] + sin(a) * hoop[3] * ver)
			var s := 1.6 + Ruis.punt(i, 3, 6) * 2.2
			var h := Ruis.punt(i, 4, 6) * PI
			var d := Vector2(cos(h), sin(h) * 0.5) * s
			v.slinger([[q.x - d.x, q.y - d.y], [q.x + d.y * 0.7, q.y - 1.2], [q.x + d.x, q.y + d.y]], 1.15, HAAR[(i * 5 + i / 7) % 6], 3, {"kant": false})
		return v.plaat(M.HAREN, Kamer.licht)
	var hoog := func(x: float) -> float: return 43.0 * pow(maxf(0.0, 1.0 - pow(absf(x) / 40.0, 2.2)), 0.8) + sin(x * 0.5) * 1.6
	v._vorm(Rect2(m.x - 42, m.y - 50, 84, 54), func(q: Vector2) -> bool: return absf(q.x - m.x) < 40 and q.y < m.y and m.y - q.y < hoog.call(q.x - m.x), R.NOOT, 5, {})
	for i in 150:                                                            # pluk over pluk
		var x := (Ruis.punt(i, 1, 16) - 0.5) * 76.0
		var h: float = hoog.call(x)
		var y := h * (1.0 - float(i) / 150.0) * 0.98
		var s := 4.0 + Ruis.punt(i, 3, 16) * 5.0
		var b := -1.0 if Ruis.punt(i, 4, 16) < 0.5 else 1.0
		v.slinger([[m.x + x - s, m.y - y + 2], [m.x + x - s * 0.3, m.y - y - 2.0 * b], [m.x + x + s * 0.5, m.y - y + 1], [m.x + x + s, m.y - y - 1.5 * b + 1]], 2.2, HAAR[Ruis.heel(i, 5, 16) % 6], 3 + int(x < -14) - int(x > 10 and y > 16), {"kant": false, "lijn": i % 3 == 0})
	for y in range(int(m.y) + 1, int(m.y) + 6): for x in range(int(m.x) - 46, int(m.x) + 46): v.wis(x, y)
	if stand == "ogen":
		v.ov(m.x + 2, m.y - 20, 14, 8, R.NOOT, 8, {"kant": false})
		for k: float in [-1.0, 1.0]:
			v.ov(m.x + 2 + k * 6, m.y - 20, 4.4, 4.8, R.PAPIER, 0, {"kant": false, "lijn": false})
			v.ov(m.x + 2.6 + k * 6, m.y - 19.6, 2.4, 3.0, R.NOOT, 9, {"kant": false, "lijn": false})
			v.kleur(int(m.x + 3 + k * 6), int(m.y - 22), Color("#FFFDF2"))
	v.omlijn()
	return v.plaat(M.HAREN, Kamer.licht)

## Een kappersstoel, van achteren: wie erin zit kijkt in de spiegel. hoog: zoveel pixels omhoog gepompt.
static func stoel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.STOEL1 if int(p.get("welke", 1)) == 1 else M.STOEL2)
	var h := float(p.get("hoog", 0))
	v.ov(m.x, m.y - 4, 18, 5.4, R.LOOD, 2)
	v.ov(m.x, m.y - 6, 12, 3.4, R.LOOD, 1, {"lijn": false})
	v.blok(m.x - 4, m.y - 30 - h, m.x + 4, m.y - 6, R.LOOD, func(x: int, _y: int) -> int: return 3 if x < m.x - 2 else 1 if x < m.x + 1 else 2)
	v.st([[m.x + 4, m.y - 18 - h], [m.x + 17, m.y - 13 - h]], 2.2, R.LOOD, 2)
	v.ov(m.x + 18, m.y - 13 - h, 2.4, 2.4, R.ROOD, 2)
	for k: float in [-1.0, 1.0]:                                             # armleuningen
		v.blok(m.x + k * 23 - 2, m.y - 56 - h, m.x + k * 23 + 2, m.y - 33 - h, R.LOOD, 2)
		v.blok(m.x + k * 23 - 4, m.y - 59 - h, m.x + k * 23 + 4, m.y - 53 - h, R.ROOD, 3, {"rond": 2.0})
	v.blok(m.x - 23, m.y - 39 - h, m.x + 23, m.y - 29 - h, R.ROOD, 4, {"rond": 3.0})
	v.blok(m.x - 23, m.y - 32 - h, m.x + 23, m.y - 28 - h, R.LOOD, 2, {"rond": 1.0})
	v.blok(m.x - 19, m.y - 76 - h, m.x + 19, m.y - 34 - h, R.LOOD, 2, {"rond": 10.0})
	v.blok(m.x - 16.5, m.y - 73.5 - h, m.x + 16.5, m.y - 36 - h, R.ROOD, func(x: int, y: int) -> int: return 3 + int(x < m.x - 9) - int(x > m.x + 5 and y < m.y - 50 - h), {"rond": 8.0})
	for q: Array in [[-8, -63], [8, -63], [0, -56], [-8, -48], [8, -48]]:
		v.ov(m.x + q[0], m.y + q[1] - h, 1.5, 1.5, R.ROOD, 6, {"kant": false, "lijn": false})
		v.zet(int(m.x + q[0]) + 1, int(m.y + q[1] - h) - 2, R.ROOD, 1)
	v.blok(m.x - 5, m.y - 80 - h, m.x + 5, m.y - 74 - h, R.LOOD, 2)
	v.blok(m.x - 11, m.y - 90 - h, m.x + 11, m.y - 78 - h, R.ROOD, 3, {"rond": 4.0})
	v.omlijn()
	return v.plaat(M.STOEL1 if int(p.get("welke", 1)) == 1 else M.STOEL2, Kamer.licht)

## Het licht van het water op de muur: dunne lijnen die langzaam golven. beeld 0 tot 5.
static func waterlicht(p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 232, false, Image.FORMAT_RGBA8)
	var f: float = int(p.get("beeld", 0)) * TAU / 6.0
	for y in 176:
		for x in range(82, 270):
			var sterk := clampf(1.0 - (y - 20.0) / 150.0, 0.0, 1.0) * clampf(1.0 - (x - 84.0) / 230.0, 0.0, 1.0)
			if sterk < 0.12: continue
			var n := sin(x * 0.085 + 1.8 * sin(y * 0.10 + f) + 0.6 * sin(f)) + sin(y * 0.15 + 1.5 * sin(x * 0.055 - f))
			if absf(n) < 0.17: img.set_pixel(x, y, Color("#FFFDEB", snappedf(0.50 * sterk, 0.1)))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 135, r.position.y - 100)
