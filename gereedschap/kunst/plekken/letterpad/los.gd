# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in het Letterpad wat los is: het bord, de deur van Uil, het tafeltje met thee, de lantaarn, het hoopje letters, de zwarte deur van Raaf met zijn
## vel papier, zijn brievenbus en zijn emmer, de bak voor wat valt, de was, en de letters die naar beneden dwarrelen.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Steeg := preload("steeg.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _vlak(l: float) -> Callable: return func(_x: int, _y: int) -> float: return l

static func midden(q: Array) -> Vector2i: return Vector2i((q[0] + q[2]) / 2, (q[1] + q[3]) / 2)

## Het grote bord, aan twee kettingen aan een ijzeren stang tussen de huizen, met een lampje erboven. Leeg, licht en overal even rustig.
static func bord(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.BORD
	var sy := M.STANG
	v.st([[64, sy + 2], [208, sy - 2]], 3.0, R.IJZER, 4)
	for x: int in [66, 206]: v.ov(x, sy + (2 if x < 100 else -2), 3.2, 3.2, R.IJZER, 3, {"bol": true})
	for x: int in [q[0] + 17, q[2] - 18]:
		for y in range(sy + 2, q[1] - 5): for i in 2: if posmod(y, 4) != 3 or i == 0: v.zet(x + i + (1 if posmod(y / 4, 2) else 0), y, R.IJZER, 2 + i)
	v.blok(q[0] - 7, q[1] - 7, q[2] + 7, q[3] + 7, R.NOOT, func(x: int, y: int) -> int: return 3 + int(Ruis.punt(floori((x + y * 9) / 13.0), y, 4) < 0.25), {"rond": 2.0})
	v.blok(q[0] - 2, q[1] - 2, q[2] + 2, q[3] + 2, R.GOUD, 4, {"kant": false, "rond": 1.0})
	v.blok(q[0], q[1], q[2], q[3], R.PAPIER, 1, {"kant": false, "rond": 1.0})
	for x in range(q[0], q[2]): v.tint(x, q[1], 1)
	for s: Array in [[q[0] - 5, q[1] - 5], [q[2] + 4, q[1] - 5], [q[0] - 5, q[3] + 4], [q[2] + 4, q[3] + 4]]: v.ov(s[0] + 0.5, s[1] + 0.5, 1.6, 1.6, R.GOUD, 1)
	# het lampje
	v.slinger([[135, sy], [135, sy + 6], [135, sy + 9]], 1.8, R.IJZER, 4)
	v.vh([[129, sy + 15], [141, sy + 15], [138, sy + 9], [132, sy + 9]], R.PETROL, 4)
	for x in range(130, 140): v.zet(x, sy + 15, R.GOUD, 1)
	# een paar letters zijn op de lijst blijven liggen
	for i in 9: Steeg.krul(v, q[0] + 4 + int(Ruis.punt(i, 4, 3) * 146.0), q[3] + 2 + i % 2, i * 3 + 1, i * 7, i % 2 == 1)
	v.omlijn(6)
	return v.plaat(midden(q), _vlak(0.6))

## De deur van Uil. stand: "dicht", "kier" (twee ogen), "open": je kijkt in een warme gang vol boeken, met een trap.
static func deuruil(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	var d: Array = M.DEUR
	var m: float = (d[0] + d[2]) * 0.5
	var r: float = (d[2] - d[0]) * 0.5
	var in_ := func(x: float, y: float) -> bool: return Vector2(x - m, minf(0.0, y - d[1] - r)).length() <= r
	var tot: int = {"dicht": d[2], "kier": d[2] - 15, "open": d[0] + 7}[stand]
	for y in range(d[1], d[3]): for x in range(d[0], d[2]):
		if not in_.call(x + 0.5, y + 0.5): continue
		if x >= tot:
			if stand == "kier": v.zet(x, y, R.NOOT, 9 if x > tot else 8)
			else: _gang(v, x, y, d)
			continue
		var u: float = (x + 0.5 - d[0]) / float(tot - d[0]) * float(d[2] - d[0])                 # de deur draait naar binnen: hij wordt smaller
		var t := 3 + int(Ruis.punt(floori(u), y / 9, 5) < 0.12)
		if fposmod(u, 9.0) < 1.0: t = 5
		if not in_.call(x - 1.0, y + 0.5) or not in_.call(x + 0.5, y - 1.5): t = 2
		for j: int in [d[1] + 24, d[1] + 52]: if y >= j and y < j + 3 and u < 27.0: t = 6 if y == j + 2 else 4      # hengsels
		v.zet(x, y, R.PETROL if t != 6 and not (t == 4 and u < 27.0 and (y in range(d[1] + 24, d[1] + 27) or y in range(d[1] + 52, d[1] + 55))) else R.IJZER, t + int(stand == "open"))
	if stand != "open":
		v.ov(m, d[1] + 17, 5.0, 5.0, R.GOUD, 3)                                            # een rond raampje
		v.ov(m, d[1] + 17, 3.2, 3.2, R.BLAUW, 4, {"kant": false})
		v.ov(d[2] - (6 if stand == "dicht" else 19), d[1] + 38, 2.0, 2.0, R.GOUD, 1)        # de knop
		v.vh([[m - 3.6, d[1] + 35], [m, d[1] + 30], [m + 3.6, d[1] + 35], [m, d[1] + 41]], R.GOUD, 2)      # de klopper: een ruitje, want hier hangt niets dat op een letter lijkt
	if stand == "kier":                                                                  # twee ogen en een snavel
		for kant: int in [0, 1]:
			var ex: float = d[2] - 11.0 + kant * 6.6
			v.ov(ex, d[1] + 23.5, 3.2, 3.4, R.GOUD, 1, {"kant": false, "lijn": false})
			v.ov(ex - 0.5, d[1] + 23.5, 1.7, 2.0, R.NOOT, 9, {"kant": false, "lijn": false})
			v.zet(int(ex) - 1, d[1] + 22, R.PAPIER, 0)
		v.vh([[d[2] - 9.4, d[1] + 27], [d[2] - 6.2, d[1] + 27], [d[2] - 7.8, d[1] + 31]], R.KOPER, 3, {"lijn": false})
	return v.plaat(Vector2i(31, d[3]), _vlak(0.9 if stand != "open" else 0.4))

static func _gang(v: Vel, x: int, y: int, d: Array) -> void:
	var j: int = y - d[1]
	if y >= d[3] - 7:                                                                     # de vloer, met een loper
		v.zet(x, y, R.ROOD if x > d[0] + 12 and x < d[2] - 5 else R.HOUT, 3 + int(y == d[3] - 7))
		return
	var tree: int = (x - int(d[0]) - 15) / 4                                                     # een trap naar rechtsboven
	var hoog: int = d[3] - 7 - maxi(0, tree + 1) * 7
	if x > d[0] + 15 and y >= hoog:
		v.zet(x, y, R.HOUT if y < hoog + 2 else R.NOOT, 1 if y < hoog + 1 else 3 if y < hoog + 2 else 5)
		return
	if x <= d[0] + 16 and j > 15:                                                        # een kast vol boeken
		var plank := posmod(j, 13)
		if plank > 10: v.zet(x, y, R.NOOT, 3 if plank == 11 else 6)
		elif x == d[0] + 16: v.zet(x, y, R.NOOT, 4)
		else:
			var k := Ruis.heel(x / 2, j / 13, 7)
			if plank < k % 4: v.zet(x, y, R.NOOT, 7)
			else: v.zet(x, y, [R.ROOD, R.PETROL, R.GOUD, R.KAFT, R.BLAUW][k % 5], 3 + (x & 1))
		return
	if Vector2(x + 0.5 - 38.0, j - 13.0).length() < 3.6: v.kleur(x, y, Palet.LICHT)        # een lampje
	elif Vector2(x + 0.5 - 38.0, j - 13.0).length() < 9.0: v.kleur(x, y, Palet.LICHT_D)
	else: v.zet(x, y, R.GOUD, 3 + int(Ruis.punt(x / 4, y / 5, 3) < 0.25))

## De deur van Raaf: zwart, met een klopper als een snavel en een brievenbus. stand: "dicht" (er steekt een krant uit de bus), "leeg" (zonder krant), of "open": een kamer vol boeken, met een leeslamp.
static func deurraaf(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var d: Array = M.DEURRAAF
	var stand: String = p.get("stand", "dicht")
	var open := stand == "open"
	var tot: int = d[2] if not open else d[0] + 6
	for y in range(d[1], d[3]): for x in range(d[0], d[2]):
		if x >= tot:                                                                 # de kamer
			var j: int = y - d[1]
			var i: int = x - d[0]
			if y >= d[3] - 6: v.zet(x, y, R.PRUIM, 5 + int(posmod(x, 5) == 0))
			elif i > 15 and posmod(j, 12) < 2: v.zet(x, y, R.NOOT, 5 + posmod(j, 12))
			elif i > 15:
				var k := Ruis.heel(x / 2, j / 12, 9)
				if posmod(j, 12) < 2 + k % 4: v.zet(x, y, R.NOOT, 8)
				else: v.zet(x, y, [R.ROOD, R.PETROL, R.GOUD, R.KAFT, R.LILA][k % 5], 4 + (x & 1))
			elif Vector2(i - 11.0, j - 29.0).length() < 6.0: v.kleur(x, y, Palet.LICHT_D)
			else: v.zet(x, y, R.PRUIM, 6 - int(Vector2(i - 11.0, j - 27.0).length() < 12.0) * 2)
			continue
		var t := 7 + int(Ruis.punt(x, y / 9, 4) < 0.15)
		if posmod(x - d[0], 6) == 0: t = 9
		elif posmod(x - d[0], 6) == 1: t = 6
		if y < d[1] + 2 or x >= tot - 1: t = 5
		v.zet(x, y, R.IJZER, t)
	if open:
		v.st([[d[0] + 11, d[3] - 7], [d[0] + 11, d[1] + 28]], 1.6, R.GOUD, 5, {"lijn": false})
		v.vh([[d[0] + 7, d[1] + 28], [d[0] + 15, d[1] + 28], [d[0] + 13, d[1] + 21], [d[0] + 9, d[1] + 21]], R.GROEN, 2, {"lijn": false})
		for x in range(d[0] + 7, d[0] + 15): v.kleur(x, d[1] + 28, Palet.LICHT)
		v.blok(d[0] + 7, d[3] - 18, d[0] + 16, d[3] - 6, R.ROOD, 5, {"rond": 1.0, "lijn": false})      # zijn stoel
	else:
		for y: int in [d[1] + 3, d[1] + 60]: v.blok(d[0], y, d[2] - 4, y + 3, R.IJZER, 4, {"lijn": false})      # de hengsels
		v.vh([[d[0] + 11, d[1] + 36], [d[0] + 19, d[1] + 36], [d[0] + 15, d[1] + 43]], R.GOUD, 2)
		v.ov(d[2] - 4, d[1] + 39, 1.8, 1.8, R.GOUD, 1)
		_brievenbus(v, stand != "leeg")
	return v.plaat(Vector2i(241, d[3]), _vlak(0.5))

static func _brievenbus(v: Vel, krant: bool) -> void:
	var m := Vector2(M.KRANT)
	v.blok(m.x - 9, m.y - 3, m.x + 9, m.y + 4, R.GOUD, 4, {"rond": 1.0})
	v.blok(m.x - 7, m.y - 1, m.x + 7, m.y + 2, R.NOOT, 9, {"kant": false, "lijn": false})
	if not krant: return
	v.vh([[m.x - 7, m.y + 1], [m.x + 6, m.y], [m.x + 8, m.y + 12], [m.x - 5, m.y + 14]], R.PAPIER, 2)
	for i in 3: for k in 9 - i % 2 * 3: v.zet(int(m.x) - 4 + k, int(m.y) + 4 + i * 3, R.PAPIER, 6 if i == 0 else 5)

## Het raam van Raaf als hij thuis is: licht aan, en daar staat hij. Met een emmer op zijn kop, zo te zien. Valt precies over het donkere raam van zijn huis.
static func raamraaf(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var h := Steeg.huis_raaf(false)
	var r: Dictionary = h.c.ramen[0].merged({"aan": true})
	for w in range(int(r.w) - 1, int(r.w + r.h) + 2):
		var y: int = h.voet - 1 - w
		for x in range(200, 270):
			var q: Variant = h._raam(r, h.u_van(x + 0.5, w) - r.u, w - r.w)
			if q is Color: v.kleur(x, y, q)
			elif q != null: v.zet(x, y, q[0], q[1])
	var m := h.px(25.0, 101.0)
	var schim := {"kant": false, "lijn": false, "op": true}
	v.ov(m.x + 1, m.y - 4, 5.4, 7.0, R.NOOT, 7, schim)
	v.ov(m.x, m.y - 12, 4.2, 4.0, R.NOOT, 7, schim)
	v.vh([[m.x - 3, m.y - 14], [m.x - 9, m.y - 10], [m.x - 3, m.y - 10]], R.NOOT, 7, schim)
	v.vh([[m.x - 4.4, m.y - 14], [m.x + 4.8, m.y - 14.6], [m.x + 3.6, m.y - 23], [m.x - 2.8, m.y - 22.6]], R.NOOT, 7, schim)
	return v.plaat(Vector2i(230, 168), _vlak(1.0))

## Het vel papier dat op zijn deur geprikt zit: een plan in drie regels.
static func vel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.VEL)
	v.vh([[m.x - 11, m.y - 13], [m.x + 10, m.y - 14], [m.x + 11, m.y + 12], [m.x - 10, m.y + 13]], R.PAPIER, 1)
	for i in 3: for k in [13, 15, 11][i]: v.zet(int(m.x) - 7 + k, int(m.y) - 5 + i * 5, R.PAPIER, 5)
	for i in 9: v.zet(int(m.x) - 5 + i, int(m.y) - 9, R.ROOD, 4)
	v.ov(m.x, m.y - 12, 1.8, 1.8, R.ROOD, 2)
	v.omlijn(7)
	return v.plaat(M.VEL, _vlak(0.5))

## De bak voor wat valt, aan het eind van de laan: een ton met een leeg bordje, tot de rand vol letters. beeld 1: er springen er een paar op.
static func bak(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.BAK)
	var k: int = p.get("beeld", 0)
	for i in 54:
		var x := m.x + (Ruis.punt(i, 1, 63) - 0.5) * 20.0
		var y := m.y - 25.0 - 7.0 * Ruis.punt(i, 2, 63) * (1.0 - pow(absf(x - m.x) / 11.0, 2.0))
		Steeg.krul(v, int(x) - 2, int(y) - (k * 5 if i % 9 == 0 else 0), i * 3, i * 7, i % 2 == 0)
	v.vh([[m.x - 12, m.y - 23], [m.x + 12, m.y - 23], [m.x + 13, m.y - 11], [m.x + 10, m.y], [m.x - 10, m.y], [m.x - 13, m.y - 11]], R.NOOT, func(x: int, y: int) -> int: return 4 + int(posmod(x - int(m.x), 6) == 0) * 2 + int(x < m.x - 7) - int(x > m.x + 3 and x < m.x + 8))
	for y: int in [-21, -4]: v.blok(m.x - 12, m.y + y, m.x + 12, m.y + y + 2, R.IJZER, 3, {"lijn": false})
	v.blok(m.x - 8, m.y - 16, m.x + 8, m.y - 7, R.PAPIER, 1)
	v.omlijn(6)
	return v.plaat(M.BAK, _vlak(1.0))

static func tafel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.TAFEL)
	v.st([[m.x, m.y - 20], [m.x, m.y - 6]], 3.0, R.IJZER, 4)
	for s: Array in [[-9, 0], [9, 0], [2, 2]]: v.slinger([[m.x, m.y - 7], [m.x + s[0] * 0.6, m.y - 5 + s[1]], [m.x + s[0], m.y - 1 + s[1]]], 2.0, R.IJZER, 4)
	v.ov(m.x, m.y - 20, 16.0, 5.0, R.ZANDSTEEN, 4)
	v.ov(m.x, m.y - 21.4, 16.0, 4.6, R.ZANDSTEEN, 1, {"lijn": false})
	v.omlijn(6)
	return v.plaat(M.TAFEL, _vlak(1.0))

## De vlag die Uil voor je gemaakt heeft, aan een stok tegen het tafeltje: wit met een groene zoom, precies zoals hij straks aan je badkuip hangt (plekken/startsteiger). Het midden is leeg:
## daar borduurt Uil wat er van de naam van je boot overblijft.
static func vlag(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.VLAG)
	v.st([[m.x - 4, m.y], [m.x + 4, m.y - 62]], 2.4, R.HOUT, 3)
	for x in range(0, 30): for y in range(-4, 24):
		var j := y + 0.5 - 1.7 * sin((x + 0.5) * 0.27) * clampf(x / 20.0, 0.0, 1.0) - x * 0.10
		if j < 0.0 or j >= 19.0: continue
		var zoom := x > 27 or j < 2.0 or j >= 17.0
		v.zet(int(m.x) + 5 + x, int(m.y) - 61 + y, R.GROEN if zoom else R.PAPIER, (3 if zoom else 1) + int(cos(x * 0.27) > 0.35))
	v.omlijn(6)
	return v.plaat(M.VLAG, _vlak(0.6))

## Het kopje met warm sap van blad: er steekt een blaadje uit, en er komt damp af (vier beeldjes).
static func thee(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.THEE)
	var k: int = p.get("beeld", 0)
	v.ov(m.x, m.y - 0.5, 8.0, 2.4, R.PAPIER, 2)
	v.blad(m.x + 1, m.y - 8, m.x + 8, m.y - 15, 2.2, 1.0, R.GROEN, 2)
	v.vh([[m.x - 6, m.y - 9], [m.x + 6, m.y - 9], [m.x + 4, m.y - 1], [m.x - 4, m.y - 1]], R.PAPIER, 1)
	v.st([[m.x - 6, m.y - 7], [m.x - 9, m.y - 6], [m.x - 8, m.y - 3], [m.x - 5, m.y - 3]], 1.4, R.PAPIER, 2)
	for x in range(int(m.x) - 5, int(m.x) + 5): v.zet(x, int(m.y) - 9, R.KOPER, 3); if absi(x - int(m.x)) < 5: v.zet(x, int(m.y) - 5, R.PETROL, 3)
	v.omlijn(6)
	for i in 3:
		var f := fposmod(k / 4.0 + i / 3.0, 1.0)
		for j in 4:
			var y := m.y - 13 - f * 16.0 - j
			var x := m.x - 3 + i * 2.4 + 2.0 * sin(f * 5.0 + i * 2.0 + j * 0.5)
			v.kleur(int(x), int(y), Color(Color("#FFFBEE"), 0.95 - 0.75 * f))
	return v.plaat(M.THEE, _vlak(0.5))

## De lantaarn, op een paal die zelf ook scheef gegroeid is. aan: hij brandt.
static func lantaarn(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LANTAARN)
	var q := Vector2(M.LICHT)
	v.slinger([[m.x, m.y - 2], [m.x + 1, m.y - 30], [q.x - 2, q.y + 30], [q.x, q.y + 12]], 3.2, R.IJZER, func(x: int, y: int) -> int: return 3 + int(posmod(y, 23) == 0))
	v.blok(m.x - 5, m.y - 7, m.x + 5, m.y, R.IJZER, 4, {"rond": 1.2})
	v.blok(m.x - 3.5, m.y - 11, m.x + 3.5, m.y - 7, R.IJZER, 3)
	v.st([[q.x - 6, q.y + 15], [q.x + 6, q.y + 14]], 2.0, R.IJZER, 4)
	v.vh([[q.x - 5, q.y + 11], [q.x + 5, q.y + 11], [q.x + 8, q.y - 8], [q.x - 8, q.y - 8]], R.IJZER, 4)
	for y in range(int(q.y) - 7, int(q.y) + 10): for x in range(int(q.x) - 7, int(q.x) + 7):
		var half := 6.2 - (y - q.y + 7) * 0.15
		var dx := x + 0.5 - q.x
		if absf(dx) > half or absf(dx) < 0.6 and y < q.y + 1 and not p.get("aan", false): continue
		if p.get("aan", false): v.kleur(x, y, Palet.LICHT if Vector2(dx, y - q.y - 1).length() < 5.4 else Palet.LICHT_D)
		else: v.zet(x, y, R.BLAUW, 3 + int(dx < -1.0) - int(absf(dx * 1.0 + (y - q.y) * 0.5 - 2.0) < 1.2))
	if not p.get("aan", false): v.blok(q.x - 1, q.y + 3, q.x + 1, q.y + 10, R.PAPIER, 2, {"lijn": false})
	v.vh([[q.x - 9, q.y - 8], [q.x + 9, q.y - 8], [q.x + 3, q.y - 15], [q.x - 3, q.y - 15]], R.IJZER, 3)
	v.ov(q.x, q.y - 17, 2.2, 2.2, R.GOUD, 2)
	v.omlijn(6)
	return v.plaat(M.LANTAARN, _vlak(1.0))

## Het hoopje gevallen letters. stand: "klein", "middel", "groot", of "muis": er kijkt iemand uit het grote.
static func hoopje(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "klein")
	var v := Vel.new(270, 360)
	var m := Vector2(M.HOOP)
	var maat: int = {"klein": 0, "middel": 1}.get(stand, 2)
	var rx: float = [17.0, 25.0, 33.0][maat]
	var ry: float = [9.0, 16.0, 25.0][maat]
	var n: int = [60, 115, 190][maat]
	var in_ := func(x: float, y: float, g: float) -> float:
		var u := (x - m.x) / (rx + g)
		return m.y - (ry + g) * (1.0 - pow(absf(u), 1.7)) - y if absf(u) < 1.0 else 99.0      # onder nul: binnen de bult
	for y in range(int(m.y - ry) - 1, int(m.y) + 1): for x in range(int(m.x - rx), int(m.x + rx) + 1):
		if in_.call(x + 0.5, y + 0.5, 0.0) < 0.0: v.zet(x, y, R.KOPER, 5 + int(x < m.x - rx * 0.3) + int(y > m.y - 3))
	var lijst := []
	for i in n * 3:
		var x := m.x + (Ruis.punt(i, 1, 61) - 0.5) * 2.0 * rx
		var y := m.y - Ruis.punt(i, 2, 61) * ry
		if in_.call(x, y, 1.0) < 0.0: lijst.append([y, x, i])
	lijst.sort_custom(func(a: Array, z: Array) -> bool: return a[0] < z[0])
	for q: Array in lijst.slice(0, n * 2):
		var h := Ruis.heel(q[2], 3, 61)
		var x := int(q[1]) - 2
		var y := int(q[0]) - 2
		for i in 3: v.tint(x + i, y + 3, 1) if v.vol(x + i, y + 3) else null
		var k: Array = Steeg.KLEUREN[h % 9]
		var bron: Array = Steeg.GROOT if (h >> 4) % 3 else Steeg.KRUL
		var s: Array = bron[(h >> 7) % bron.size()]
		var licht := -1 if q[1] > m.x + rx * 0.2 and q[0] < m.y - ry * 0.4 else 1 if q[1] < m.x - rx * 0.45 else 0
		for j in s.size(): for i in s[j].length(): if s[j][i] != "." and y + j <= int(m.y): v.zet(x + i, y + j, k[0], k[1] + 1 + licht + int(s[j][i] == "b"))
	if stand == "muis":                                                                   # twee oren, twee ogen en een neus
		var t := m + Vector2(-3, -ry + 3)
		for kant: int in [-1, 1]:
			v.ov(t.x + kant * 5.4, t.y - 8, 3.8, 3.8, R.KAFT, 4)
			v.ov(t.x + kant * 5.2, t.y - 7.6, 2.0, 2.2, R.ROZE, 3, {"lijn": false, "kant": false})
		v.ov(t.x, t.y - 3, 7.0, 6.0, R.KAFT, 3, {"bol": true})
		for kant: int in [-1, 1]: v.blok(t.x + kant * 2.6 - 1, t.y - 5, t.x + kant * 2.6 + 1, t.y - 2, R.NOOT, 9, {"kant": false, "lijn": false})
		v.zet(int(t.x), int(t.y) - 1, R.ROZE, 4); v.zet(int(t.x) - 1, int(t.y) - 1, R.ROZE, 4)
		for i in 26: Steeg.krul(v, int(t.x) - 9 + Ruis.heel(i, 5, 2) % 16, int(t.y) + 1 + i % 4, i * 5, i * 3, i % 2 == 0)
	v.omlijn(6)
	return v.plaat(M.HOOP, _vlak(0.9))

## De emmer van Raaf, aan een haak naast zijn deur. beeld 0 tot 2: hij zwaait.
static func emmer(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.EMMER)
	var a: float = [0.0, 0.34, -0.30][int(p.get("beeld", 0))]
	var d := Vector2.DOWN.rotated(a)
	var n := d.orthogonal()
	v.st([[m.x - 3, m.y - 23], [m.x + 1, m.y - 23], [m.x + 1, m.y - 19]], 1.6, R.IJZER, 3)
	var top := Vector2(m.x + 1, m.y - 20)
	var q := top + d * 8.0
	v.st([[q.x + n.x * 6, q.y + n.y * 6], [top.x + n.x * 3, top.y + n.y * 3 + 1], [top.x - n.x * 3, top.y - n.y * 3 + 1], [q.x - n.x * 6, q.y - n.y * 6]], 1.2, R.IJZER, 3, {"kant": false})
	var z := top + d * 21.0
	v.vh([[q.x + n.x * 7, q.y + n.y * 7], [q.x - n.x * 7, q.y - n.y * 7], [z.x - n.x * 5, z.y - n.y * 5], [z.x + n.x * 5, z.y + n.y * 5]], R.ROOD, 3)
	v.st([[q.x + n.x * 7.5, q.y + n.y * 7.5], [q.x - n.x * 7.5, q.y - n.y * 7.5]], 2.2, R.ROOD, 2)
	v.omlijn(6)
	return v.plaat(M.EMMER, _vlak(1.1))

## De was tussen de huizen: een hemd met strepen en drie sokken, want de vierde is zoek. Vier beeldjes.
static func was(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k := sin(int(p.get("beeld", 0)) / 4.0 * TAU)
	var a: Array = M.WAS[0]
	var z: Array = M.WAS[1]
	var lijn := func(t: float) -> Vector2: return Vector2(lerpf(a[0], z[0], t), lerpf(a[1], z[1], t) + 12.0 * t * (1.0 - t))
	for q: Array in [[0.16, "sok", R.ROOD], [0.50, "hemd", R.PAPIER], [0.78, "sok", R.GOUD], [0.91, "sok", R.GOUD]]:
		var w: Vector2 = lijn.call(q[0])
		var s := k * 1.6 * (0.6 + 0.4 * sin(q[0] * 9.0))
		if q[1] == "sok":
			v.vh([[w.x - 2, w.y], [w.x + 2, w.y], [w.x + 2 + s, w.y + 7], [w.x + 5 + s, w.y + 9], [w.x + 4 + s, w.y + 11], [w.x - 2 + s, w.y + 10]], q[2], 3)
			v.blok(w.x - 2, w.y, w.x + 2, w.y + 2, R.PAPIER, 2, {"lijn": false})
		else:
			v.vh([[w.x - 6, w.y], [w.x + 6, w.y], [w.x + 10 + s * 0.5, w.y + 5], [w.x + 6 + s * 0.6, w.y + 8], [w.x + 6 + s, w.y + 17], [w.x - 6 + s, w.y + 17], [w.x - 6 + s * 0.6, w.y + 8], [w.x - 10 + s * 0.5, w.y + 5]], q[2], func(_x: int, y: int) -> int: return 1, {})
			for y in range(int(w.y) + 1, int(w.y) + 17): for x in range(int(w.x) - 11, int(w.x) + 12): if v.vol(x, y) and posmod(y - int(w.y), 5) < 2: v.zet(x, y, R.BLAUW, 4)
	v.omlijn(5)
	for i in 73: v.zet(a[0] + i, int(lijn.call(i / 73.0).y), R.NOOT, 5)
	return v.plaat(Vector2i(a[0], a[1]), _vlak(0.9))

## Letters die naar beneden dwarrelen: acht beeldjes, elk met een paar krulletjes.
static func valt(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	for i in 7:
		var f := fposmod(k / 8.0 + Ruis.punt(i, 1, 71), 1.0)
		var x := 88.0 + Ruis.punt(i, 2, 71) * 108.0 + 7.0 * sin(f * 9.0 + i)
		Steeg.krul(v, int(x), int(112.0 + f * 150.0), i * 5 + (k / 2) % 3, i * 4, (k / 2) % 2 == 1)
	return v.plaat(Vector2i(0, 0), _vlak(0.5))
