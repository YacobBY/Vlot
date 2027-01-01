# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vijf loketten: hun luiken, wat er achter zit, en de balie ervoor.
##   Loket.luik({"nr": 0})                   dicht      "stand": "open" opgerold, je ziet het kantoortje; "kier" hij gaat een stukje omhoog en er kijken twee ogen; "knipper" die ogen dicht;
##                                           "nog" achter het luik zit nog een luik; "nogeen" en daarachter nog een
##   Loket.balie({})                         de houten voorkant met het marmeren blad: los, zodat wie achter een loket staat er half achter zit
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

## De bovenkant van een loket is een klein beetje rond.
static func _top(nr: int, x: float) -> float:
	var q := M.raam(nr)
	var u: float = (x - (q[0] + q[2]) * 0.5) / 18.0
	return q[1] + 5.0 * u * u

static func voet(nr: int) -> Vector2i:
	var q := M.raam(nr)
	return Vector2i((q[0] + q[2]) / 2, q[3])

static func luik(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var stand: String = p.get("stand", "dicht")
	var q := M.raam(nr)
	var v := Vel.new(270, 360)
	var onder: int = {"dicht": q[3], "open": q[1] + 11, "kier": q[3] - 14, "knipper": q[3] - 14, "snavel": q[3] - 14, "nog": q[1] + 9, "nogeen": q[1] + 9}[stand]
	if onder < q[3]:
		if stand in ["nog", "nogeen"]: _nog_een(v, q, stand == "nogeen")
		elif stand == "open": _kantoor(v, q, nr)
		else:
			for y in range(onder, q[3]): for x in range(q[0], q[2]): v.zet(x, y, R.NOOT, 8)
			for kant: int in [-1, 1]:                                               # twee ogen in het donker
				var ox: int = (q[0] + q[2]) / 2 + kant * 5
				if stand == "snavel": break
				if stand == "kier":
					v.ov(ox, onder + 7, 3.4, 3.0, R.PAPIER, 1, {"kant": false, "lijn": false})
					for j in 3: v.zet(ox - 1, onder + 6 + j, R.NOOT, 9); v.zet(ox, onder + 6 + j, R.NOOT, 9)
				else: for i in range(-3, 3): v.zet(ox + i, onder + 8, R.NOOT, 4)
	_lamellen(v, q, nr, onder, stand != "dicht")
	# de lijst eromheen: notenhout, met een koperen plaatje erboven
	for y in range(q[1] - 3, q[3]):
		for x in range(q[0] - 3, q[2] + 3):
			var top := _top(nr, clampf(x + 0.5, q[0], q[2]))
			var binnen: bool = x >= q[0] and x < q[2] and y >= top
			if binnen: continue
			if y < top - 3.0: 
				v.wis(x, y)
				continue
			var t := 3
			if x < q[0]: t = [3, 2, 6][x - q[0] + 3]
			elif x >= q[2]: t = [3, 2, 5][x - q[2]]
			else: t = 6 if y >= top - 1.0 else 1 if y < top - 2.0 else 3
			v.zet(x, y, R.NOOT, t)
	for y in range(int(q[1]), q[3]):                                               # schaduw van de lijst op het luik
		for x in range(q[0], q[2]):
			if y < _top(nr, x + 0.5) + 2.5 or x < q[0] + 1: v.tint(x, y, 1)
	var m: int = (q[0] + q[2]) / 2
	if stand == "snavel":                                                           # een lange gele snavel, tot over het blad
		v.blok(m + 5, q[3] - 14, m + 17, q[3] - 1, R.PAPIER, 1, {"lijn": false})         # en daarachter Reiger zelf, met een streng oog
		v.blok(m + 9, q[3] - 14, m + 18, q[3] - 11, R.IJZER, 5, {"kant": false, "lijn": false})
		v.ov(m + 10.5, q[3] - 8, 2.2, 2.0, R.GOUD, 1, {"kant": false, "lijn": false})
		v.zet(m + 10, q[3] - 9, R.NOOT, 9); v.zet(m + 10, q[3] - 8, R.NOOT, 9)
		v.vh([[m + 8, q[3] - 9], [m + 7, q[3] - 2], [m - 20, q[3] + 2], [m - 22, q[3] + 1], [m - 20, q[3] - 1]], R.GOUD, 2)
		v.st([[m + 7, q[3] - 5], [m - 19, q[3] + 1]], 1.0, R.GOUD, 5, {"kant": false, "lijn": false})
	v.blok(m - 8, q[1] - 9, m + 8, q[1] - 1, R.KOPER, 2, {"rond": 2.0})
	v.blok(m - 6, q[1] - 7, m + 6, q[1] - 3, R.PAPIER, 2, {"kant": false, "lijn": false})
	return v.plaat(voet(nr), Zaal.licht)

## Het luik: latten van licht hout, onderaan een balk met een koperen greep.
static func _lamellen(v: Vel, q: Array, nr: int, onder: int, op: bool) -> void:
	for y in range(q[1] - 2, onder):
		for x in range(q[0], q[2]):
			if y < _top(nr, x + 0.5): continue
			var j := posmod(onder - 7 - y - 1, 5)
			var lat := floori((onder - 7 - y - 1) / 5.0)
			var t: int = [5, 3, 2, 2, 1][j] + int(Ruis.punt(lat, nr, 3) < 0.35)
			if Ruis.punt(floori((x + lat * 11) / 8.0), y, 4 + nr) < 0.16: t += 1
			if y >= onder - 7: t = 1 if y == onder - 7 else 5 if y == onder - 1 else 3
			v.zet(x, y, R.HOUT, t)
	var m: int = (q[0] + q[2]) / 2
	if not op or onder - q[1] > 14: v.slinger([[m - 5, onder - 5], [m - 3, onder - 2.4], [m + 3, onder - 2.4], [m + 5, onder - 5]], 1.6, R.KOPER, 2, {"lijn": true})

## Een luik achter het luik, en als dat omhoog gaat zit er weer een achter.
static func _nog_een(v: Vel, q: Array, nog: bool) -> void:
	for y in range(q[1], q[3]): for x in range(q[0], q[2]): v.zet(x, y, R.NOOT, 6)
	var a := [q[0] + 4, q[1] + 11, q[2] - 4, q[3]]
	_klein_luik(v, a, a[3] if not nog else a[1] + 7)
	if nog:
		var c := [a[0] + 4, a[1] + 9, a[2] - 4, a[3]]
		_klein_luik(v, c, c[3])

static func _klein_luik(v: Vel, a: Array, onder: int) -> void:
	v.blok(a[0] - 2, a[1] - 2, a[2] + 2, a[3], R.NOOT, 3)
	for y in range(a[1], a[3]): for x in range(a[0], a[2]):
		if y >= onder: v.zet(x, y, R.NOOT, 7)
		else: v.zet(x, y, R.HOUT, [5, 3, 2, 1][posmod(onder - 1 - y, 4)] if y < onder - 5 else 3 if y > onder - 5 else 1)
	v.blok((a[0] + a[2]) / 2 - 3, onder - 3, (a[0] + a[2]) / 2 + 3, onder - 2, R.KOPER, 2, {"kant": false, "lijn": false})

# ------------------------------------------------------------------ wat erachter zit

const MAPPEN := [R.ROOD, R.PETROL, R.KAFT, R.BLAUW, R.GROEN, R.KAFT, R.LILA, R.PETROL, R.ROOD, R.GOUD]

static func _kantoor(v: Vel, q: Array, nr: int) -> void:
	var x0: int = q[0]
	var x1: int = q[2]
	var y1: int = q[3]
	var m := (x0 + x1) / 2
	for y in range(q[1], y1): for x in range(x0, x1): v.zet(x, y, R.PETROL, 5 + int(Ruis.punt(x / 2, y / 6, nr) < 0.2))
	match nr:
		0, 4: _vakjes(v, x0, q[1] + 12, x1, y1, nr)
		1:
			for i in 3: _mappen(v, x0, x1, q[1] + 20 + i * 11, 9, i * 7 + nr)
			# een vis in een kom, op een stapel papier
			_stapel(v, m + 7, y1, 13, 5, 3)
			v.ov(m + 7, y1 - 11, 6.6, 6.0, R.BLAUW, 2, {"bol": true})
			for x in range(m + 2, m + 13): v.zet(x, y1 - 15, R.BLAUW, 0)
			v.ov(m + 6, y1 - 10, 2.4, 1.5, R.KOPER, 2, {"kant": false, "lijn": false})
			v.zet(m + 9, y1 - 11, R.KOPER, 3); v.zet(m + 9, y1 - 9, R.KOPER, 3); v.zet(m + 4, y1 - 11, R.NOOT, 8)
		2:                                                                        # hier zit Reiger: rustig, met zijn portret en een haak met een stempelrek
			for y in range(q[1] + 11, y1): for x in range(x0, x1): if y > y1 - 14: v.zet(x, y, R.NOOT, 4 if y > y1 - 13 else 2)
			v.blok(m - 9, q[1] + 12, m + 9, y1 - 16, R.GOUD, 4)
			v.blok(m - 7, q[1] + 14, m + 7, y1 - 18, R.TEGELD, 3, {"kant": false, "lijn": true})
			v.slinger([[m + 1, y1 - 18], [m + 2, y1 - 22], [m, y1 - 26]], 2.6, R.IJZER, 1, {"lijn": false})
			v.ov(m, y1 - 27, 2.4, 2.0, R.IJZER, 0, {"lijn": false})
			v.st([[m - 2, y1 - 27], [m - 6, y1 - 26]], 1.4, R.GOUD, 3, {"lijn": false, "kant": false})
			v.zet(m, y1 - 28, R.NOOT, 8)
		3:                                                                        # papier tot aan het plafond
			_stapel(v, x0 + 8, y1, 15, 31, 5)
			_stapel(v, x1 - 7, y1, 13, 26, 9)
			_stapel(v, m + 1, y1, 12, 17, 2)
	# een lampje met een groene kap
	var lx := m if nr != 2 else x0 + 6
	if nr == 2: lx = x1 - 6
	for y in range(q[1] + 10, q[1] + 15): v.zet(lx, y, R.KOPER, 5)
	v.vh([[lx - 2, q[1] + 14], [lx + 2, q[1] + 14], [lx + 5, q[1] + 18], [lx - 5, q[1] + 18]], R.GROEN, 4)
	for i in range(-3, 3): v.kleur(lx + i, q[1] + 18, Palet.LICHT)
	for y in range(q[1] + 10, y1): for x in range(x0, x1):
		var af := Vector2((x + 0.5 - lx) / 17.0, (y - q[1] - 20.0) / 22.0).length()
		if af < 1.0 and y > q[1] + 18: v.tint(x, y, -2 if af < 0.55 else -1)

## Een loketje voor muizen, in de plint van de balie: een boogje met een luikje, een bordje erboven en een koordje ervoor. stand: "dicht", "open" er brandt licht en er kijkt een muis, "knipper".
static func muisloket(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	var m := M.MUISGAT
	v.blok(m.x - 7, m.y - 15, m.x + 7, m.y, R.NOOT, 2, {"rond": 3.0})
	v.blok(m.x - 5, m.y - 13, m.x + 5, m.y - 1, R.NOOT, 8, {"rond": 3.0, "kant": false, "lijn": false})
	if stand == "dicht":
		for y in range(m.y - 12, m.y - 1): for x in range(m.x - 4, m.x + 4): v.zet(x, y, R.HOUT, [4, 2, 1][posmod(m.y - 2 - y, 3)])
		v.zet(m.x - 1, m.y - 3, R.KOPER, 2); v.zet(m.x, m.y - 3, R.KOPER, 2)
	else:
		for y in range(m.y - 12, m.y - 1): for x in range(m.x - 4, m.x + 4): v.kleur(x, y, Palet.LICHT_D if y > m.y - 9 else Palet.LICHT)
		for kant: int in [-1, 1]:                                                 # een muis: twee grote oren, twee oogjes
			v.ov(m.x + kant * 3, m.y - 8, 2.2, 2.2, R.LILA, 3, {"lijn": false})
			v.zet(m.x + kant * 3 - int(kant > 0), m.y - 8, R.ROOD, 1)
		v.ov(m.x, m.y - 4, 3.6, 3.4, R.LILA, 2, {"lijn": false})
		for x: int in [m.x - 2, m.x + 1]: v.zet(x, m.y - 5, R.NOOT, 9 if stand == "open" else 4)
		v.zet(m.x - 1, m.y - 3, R.ROOD, 2); v.zet(m.x, m.y - 3, R.ROOD, 2)
	v.blok(m.x - 7, m.y - 22, m.x + 7, m.y - 17, R.KOPER, 3)
	v.blok(m.x - 6, m.y - 21, m.x + 6, m.y - 18, R.PAPIER, 1, {"kant": false, "lijn": false})
	return v.plaat(Vector2i(m.x, m.y), Zaal.licht)

static func _vakjes(v: Vel, x0: int, y0: int, x1: int, y1: int, zaad: int) -> void:
	for y in range(y0, y1): for x in range(x0, x1):
		var kx := posmod(x - x0, 9)
		var ky := posmod(y1 - 1 - y, 9)
		var c := floori((x - x0) / 9.0)
		var r := floori((y1 - 1 - y) / 9.0)
		if kx == 0 or ky == 8:
			v.zet(x, y, R.NOOT, 3 if ky == 8 else 4)
			continue
		var s := Ruis.heel(c, r, zaad + 5) % 5
		var rij: Array = R.NOOT
		var t := 7
		if s == 0 and ky < 6: rij = R.PAPIER; t = 2 + ky % 2 * 2                                              # een hoge stapel
		elif s == 1 and kx > 0 and ky < (7 if kx < 7 else 0) and posmod(kx - 1, 3) < 3:                          # rolletjes, van voren
			rij = R.PAPIER
			t = 6 if posmod(kx, 3) == 2 and posmod(ky, 3) == 1 else 2 + int(posmod(kx, 3) == 1) + int(posmod(ky, 3) == 0)
		elif s == 2 and ky < 3 + kx / 3: rij = R.PAPIER; t = 3 - ky % 2                                        # een stapeltje
		elif s == 3 and kx in [2, 3, 4] and ky < 7: rij = R.ROOD; t = 3 + int(kx == 2)
		v.zet(x, y, rij, t)

static func _mappen(v: Vel, x0: int, x1: int, plank: int, hoog: int, zaad: int) -> void:
	for x in range(x0, x1):
		v.zet(x, plank, R.NOOT, 2)
		if plank + 1 < M.RAAM[1]: v.zet(x, plank + 1, R.NOOT, 5)
	var x := x0
	var i := 0
	while x < x1:
		var dik := 2 + Ruis.heel(i, zaad, 3) % 3
		var rij: Array = MAPPEN[Ruis.heel(i, zaad, 4) % MAPPEN.size()]
		var top := hoog - Ruis.heel(i, zaad, 5) % 3
		for xx in range(x, mini(x + dik, x1)): for y in range(plank - top, plank): v.zet(xx, y, rij, 4 + int(xx == x) - int(y == plank - top) - (2 if y in [plank - 5, plank - 4] and xx > x else 0))
		x += dik
		i += 1

static func _stapel(v: Vel, m: int, onder: int, breed: int, hoog: int, zaad: int) -> void:
	for j in hoog:
		var dx := int((Ruis.punt(j / 2, zaad, 1) - 0.5) * 4.0) + int(sin(j * 0.12) * 2.0)
		for x in range(m - breed / 2 + dx, m + breed / 2 + dx + 1): v.zet(x, onder - 1 - j, R.PAPIER if (j / 2 + zaad) % 7 else R.KAFT, 4 if j % 2 == 0 else 2 - int(x == m + breed / 2 + dx))

# ------------------------------------------------------------------ de balie

static func balie(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var hoek: int = M.HOEK
	for y in range(M.BLAD[2], M.VLOER):
		for x in hoek:
			var u := posmod(x - M.VAK0, M.VAK)
			var k := mini(u, M.VAK - 1 - u)                                          # tot het midden van een stijl
			var t := 4
			var j := y - M.BLAD[2]
			if y >= M.VLOER - 6: t = 2 if y == M.VLOER - 6 else 5 if y < M.VLOER - 1 else 7       # de plint
			elif k < 5: t = 6 if k == 4 else 3 if k == 3 else 4 if k > 0 else 5              # stijl
			else:
				var r := mini(k - 5, mini(j - 5, M.VLOER - 12 - y))                     # het paneel
				t = 4 if r < 0 else 6 if r == 0 else 5 if r < 3 else 2 if r == 3 else 3
			if Ruis.punt(x, floori(y / 8.0), 9) < 0.11: t += 1
			if j < 3: t += 2 - int(j == 2)                                            # de schaduw van het blad
			v.zet(x, y, R.NOOT, t)
	for y in range(M.BLAD[0], M.BLAD[2]):                                         # het blad: marmer, met een lichte rand
		for x in hoek:
			var t := 1
			var ader := absf(Ruis.vlek(x * 0.8, y * 2.0 + 30.0, 13.0, 5) - 0.5)
			if y < M.BLAD[1]: t = 2 if y == M.BLAD[0] else 1
			else: t = 0 if y == M.BLAD[1] else 2 if y < M.BLAD[2] - 1 else 4
			if ader < 0.035 and y != M.BLAD[1]: t += 1
			v.zet(x, y, R.MARMER, t)
	for x in hoek: v.zet(x, M.BLAD[2] + 4, R.KOPER, 3 + int(Ruis.punt(x / 7, 1, 3) < 0.3)) if posmod(x - M.VAK0, M.VAK) not in [0, 45] else null
	return v.plaat(Vector2i(118, M.VLOER), Zaal.licht)
