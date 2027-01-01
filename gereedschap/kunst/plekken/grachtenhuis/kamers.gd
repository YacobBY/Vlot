# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vijf kamers boven elkaar, van binnen: behang, vloer, trap en alles wat er vast staat. Wie er woont en wat er beweegt staat in los.gd. Overal brandt een peertje; het donker tekent los.gd eroverheen.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Buiten := preload("buiten.gd")
const AARDE: Array = [Color("#FBE3B8"), Color("#EDC795"), Color("#D5A678"), Color("#B98765"), Color("#9C6E58"), Color("#7F5950"), Color("#664849"), Color("#503A42"), Color("#3F2F39"), Color("#302530")]

static func kamer(y: int) -> int:
	for k in 5: if y < M.VLOER[k] and y >= M.PLAFOND[k]: return k
	return -1

static func licht(x: int, y: int) -> float:
	var k := kamer(y)
	if k < 0: return 1.0
	var q: Vector2i = M.LAMPEN[k]
	var d := Vector2((x - q.x) / 82.0, (y - q.y) / 44.0).length()
	return -0.9 + 2.5 * clampf(d - 0.18, 0.0, 1.1) + (0.5 if y < M.PLAFOND[k] + 2 and k < 4 else 0.0)

static func teken() -> Vel:
	var v := Vel.new(270, 360)
	_wanden(v)
	_een(v)
	_twee(v)
	_drie(v)
	_vier(v)
	_vijf(v)
	for y in range(30, 104):                                              # wat buiten het dak steekt hoort er niet bij
		var q: Array = M.dak(y)
		for x in range(20, 210): if x < ceili(q[0]) or x >= floori(q[1]) or y < 48: v.wis(x, y)
	for k in range(1, 5):                                                # de vloeren: witte randen met een naad
		var y: int = M.VLOER[k]
		v.blok(M.X0 - 1, y, M.X1 + 1, y + 5, R.PAPIER, func(x: int, yy: int) -> int: return 1 if yy < y + 2 else (4 if yy == y + 4 else 2), {"kant": false})
	v.blok(M.X0 - 1, 291, M.X1 + 1, 294, R.PAPIER, 3, {"kant": false})
	return v

static func _wanden(v: Vel) -> void:
	for k in 5:
		var y0: int = M.PLAFOND[k]
		var y1: int = M.VLOER[k]
		for y in range(y0, y1):
			var van: int = M.X0
			var tot: int = M.X1
			if k == 4:
				var q: Array = M.dak(y)
				van = maxi(van, ceili(q[0]))
				tot = mini(tot, floori(q[1]))
			for x in range(van, tot):
				if y >= y1 - 6:                                             # de vloer, met planken naar achteren
					var a := (x - 112.0) / (1.0 + (y - y1 + 6) * 0.05)
					v.zet(x, y, R.HOUT if k != 2 else R.PAPIER, (3 if k != 2 else 2) + int(posmod(int(a + 300.0), 13) == 0) * 2 - int(y == y1 - 1) + int(k == 4) * 2)
					continue
				var t: int = [3, 3, 1, 4, 5][k]
				var rij: Array = Buiten.BEHANG[k]
				match k:
					0:
						t += int(posmod(x, 10) < 5)
						if posmod(x, 10) == 7 and posmod(y, 6) == 2: t -= 2
						if y > y1 - 16: rij = R.PAPIER
						if y > y1 - 16: t = 2 + int(posmod(x, 9) == 0) * 2 + int(y == y1 - 15) * -1
					1:
						var sx := posmod(x + (5 if (y - y0) / 8 % 2 else 0), 10)
						var sy := posmod(y - y0, 8)
						if sy == 3 and sx in [4, 5, 6] or sx == 5 and sy in [2, 3, 4]: t -= 2
					2:
						var tx := posmod(x, 7)
						var ty := posmod(y - y0, 7)
						if tx == 0 or ty == 0: t += 2
						if y > y0 + 14 and y < y0 + 22:
							rij = R.BLAUW
							t = 1 if tx in [1, 6] or ty in [1, 6] else (3 if (tx + ty) % 3 else 2)
							if tx == 0 or ty == 0: t = 3
					3:
						var mx := posmod(x, 12)
						var my := posmod(y - y0 + (6 if x / 12 % 2 else 0), 12)
						if Vector2(mx - 6, my - 6).length() < 3.4 and (mx + my) % 2 == 0 or my == 0 and mx == 0: t -= 1
					4: t += int(posmod(x, 9) == 0) * 2 - int(Ruis.punt(x / 9, 1, 3) > 0.6)
				v.zet(x, y, rij, t)
			if k != 4 and y == y1 - 7: for x in range(M.X0, M.X1): v.zet(x, y, R.PAPIER if k != 2 else R.BLAUW, 3)
	# de trappen, steil en smal, van verdieping naar verdieping
	for k in 4:
		var y1: int = M.VLOER[k]
		var y0: int = M.PLAFOND[k]
		var naar := 1 if k % 2 == 0 else -1
		var a := Vector2(M.TRAP + 2 if naar > 0 else M.X1 - 5, y1 - 2)
		var b := Vector2(M.X1 - 6 if naar > 0 else M.TRAP + 3, y0 - 1)
		v.blok(M.TRAP, y0, M.X1, y0 + 2, R.PRUIM, 7, {"kant": false, "lijn": false})                      # het gat in het plafond
		for i in 8:
			var t := (i + 0.5) / 8.0
			var p := a.lerp(b, t)
			v.blok(p.x - 1, p.y - 1, p.x + 7 * naar if naar > 0 else p.x + 1, p.y + 1, R.HOUT, 2, {"kant": false})
			if naar < 0: v.blok(p.x - 7, p.y - 1, p.x + 1, p.y + 1, R.HOUT, 2, {"kant": false})
		for dx: float in [0.0, 7.0 * naar]: v.st([[a.x + dx, a.y + 1], [b.x + dx, b.y + 1]], 2.0, R.NOOT, 3)
		for q: Array in [[0.16, 11.0], [0.5, 11.0], [0.84, 8.0]]:                  # de leuning
			var p := a.lerp(b, q[0])
			v.st([[p.x, p.y], [p.x, p.y - float(q[1])]], 1.0, R.NOOT, 2, {"lijn": false})
		var l0 := a.lerp(b, 0.10) - Vector2(0, 11)
		var l1 := a.lerp(b, 0.84) - Vector2(0, 9)
		v.st([[l0.x, l0.y], [l1.x, l1.y]], 1.6, R.NOOT, 1)

static func _lijst(v: Vel, x: float, y: float, b: float, h: float, scheef: float, rij: Array) -> void:
	var m := Vector2(x, y)
	var hoek := func(dx: float, dy: float) -> Array:
		var q := m + Vector2(dx, dy).rotated(deg_to_rad(scheef))
		return [q.x, q.y]
	v.vh([hoek.call(-b, -h), hoek.call(b, -h), hoek.call(b, h), hoek.call(-b, h)], R.GOUD, 3)
	v.vh([hoek.call(2 - b, 2 - h), hoek.call(b - 2, 2 - h), hoek.call(b - 2, h - 2), hoek.call(2 - b, h - 2)], rij, 2, {"kant": false})

# ------------------------------------------------------------------ beneden: de mol

static func _een(v: Vel) -> void:
	_lijst(v, 62, 263, 9, 7, 11, R.BLAUW)
	v.ov(61, 266, 5, 2.6, R.GROEN, 2, {"kant": false, "op": true})
	v.ov(65, 260, 1.6, 1.6, R.GOUD, 1, {"kant": false})
	_lijst(v, 84, 260, 5, 6, -7, R.ROZE)
	# het opgerolde kleed en een kruiwagen vol zand
	v.blok(47, 276, 56, 289, R.ROOD, func(x: int, y: int) -> int: return 3 if posmod(y, 4) else 1, {"rond": 3.0})
	v.ov(51, 276, 4.4, 2.6, R.ROOD, 2)
	v.ov(51, 276, 1.8, 1.0, R.ROOD, 6, {"kant": false, "lijn": false})
	# een kastje met weckpotten
	v.blok(122, 268, 146, 288, R.NOOT, 3)
	for y: int in [270, 279]: v.blok(124, y, 144, y + 7, R.PRUIM, 6, {"kant": false, "lijn": false})
	for i in 5:
		v.blok(125 + i * 4, 272, 128 + i * 4, 277, [R.ROOD, R.GOUD, R.GROEN, R.KOPER, R.LILA][i], 2, {"lijn": false})
		v.zet(126 + i * 4, 271, R.PAPIER, 1)
		if i % 2 == 0: v.blok(125 + i * 4, 281, 128 + i * 4, 286, [R.KOPER, R.ROOD, R.GROEN, R.GOUD, R.LILA][i], 3, {"lijn": false})
	v.blok(126, 258, 142, 268, R.KOPER, 4, {"rond": 2.0})                       # de radio
	v.ov(131, 263, 3.2, 3.2, R.PRUIM, 6, {"kant": false})
	v.blok(136, 260, 140, 266, R.PAPIER, 2, {"kant": false})
	v.st([[140, 258], [145, 250]], 0.9, R.IJZER, 2, {"lijn": false})

# ------------------------------------------------------------------ de slaapkamer van de beer

static func _twee(v: Vel) -> void:
	# de vlek in het plafond: hierboven staat het bad
	for x in range(64, 96): for y in range(202, 207): if Vector2((x - 80) / 15.0, (y - 202) / 4.2).length() < 1.0 + 0.3 * Ruis.punt(x, y, 2): v.tint(x, y, 2)
	v.blok(50, 222, 54, 242, R.NOOT, 3)
	v.blok(50, 220, 55, 224, R.NOOT, 1, {"rond": 1.5})
	v.blok(116, 229, 120, 242, R.NOOT, 3)
	v.blok(52, 234, 118, 240, R.NOOT, 4)
	v.blok(54, 230, 116, 236, R.PAPIER, 1)
	v.blok(55, 225, 73, 232, R.PAPIER, 0, {"rond": 3.0})                        # het kussen
	# een paraplu aan het bed: het lekt hier
	v.st([[52, 236], [70, 210]], 1.6, R.HOUT, 2)
	v._vorm(Rect2(50, 206, 40, 13), func(q: Vector2) -> bool:
		var u := (q.x - 70.0) / 19.5
		return absf(u) < 1.0 and q.y > 217.0 - 10.0 * sqrt(1.0 - u * u) and q.y < 217.6 - 2.6 * absf(sin(u * PI * 2.0)), R.ROOD, func(x: int, _y: int) -> int: return 2 if posmod(int((x - 50) / 9.8), 2) else 4, {})
	# een nachtkastje met een wekker, en een emmer voor als het nog harder lekt
	v.blok(126, 229, 140, 242, R.HOUT, 4)
	v.blok(125, 227, 141, 230, R.HOUT, 2)
	v.ov(133, 235, 1.2, 1.2, R.GOUD, 1)
	v.ov(132, 222, 4.6, 4.6, R.ROOD, 3, {"bol": true})
	v.ov(132, 222, 3.0, 3.0, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.st([[132, 222], [132, 220]], 0.9, R.PRUIM, 7, {"lijn": false})
	v.st([[132, 222], [134, 222]], 0.9, R.PRUIM, 7, {"lijn": false})
	for x: int in [129, 135]: v.ov(x, 217, 1.8, 1.4, R.GOUD, 2)
	_lijst(v, 101, 215, 8, 6, 0, R.ZANDSTEEN)
	v.ov(101, 217, 4.0, 2.6, R.NOOT, 3, {"kant": false, "lijn": false})          # een portret van een andere beer
	v.ov(101, 214, 2.6, 2.2, R.NOOT, 3, {"kant": false, "lijn": false})
	for x: int in [99, 103]: v.ov(x, 212, 1.1, 1.1, R.NOOT, 4, {"kant": false, "lijn": false})
	for x: int in [62, 71]: v.blok(x, 240, x + 8, 244, R.PETROL, 3, {"rond": 2.0})         # sloffen

# ------------------------------------------------------------------ de badkamer

static func _drie(v: Vel) -> void:
	# de plas op de vloer
	for x in range(50, 126): for y in range(191, 197): if Vector2((x - 87) / 38.0, (y - 194.5) / 3.6).length() < 1.0 + 0.12 * Ruis.punt(x / 3, y, 4): v.zet(x, y, R.BLAUW, 1 if (x * 2 + y) % 13 < 3 else 2)
	# een kraan met een lange pijp
	v.st([[53, 190], [53, 166], [56, 162], [61, 162], [62, 166]], 2.4, R.KOPER, 3)
	v.blok(50, 172, 57, 174, R.KOPER, 1)
	# een handdoekenrek en een spiegel
	v.ov(132, 164, 0.1, 0.1, R.GOUD, 2)
	v.blok(124, 176, 144, 178, R.KOPER, 3)
	v.blok(126, 176, 133, 189, R.ROOD, func(_x: int, y: int) -> int: return 2 if posmod(y, 5) else 0)
	v.blok(135, 176, 142, 186, R.GOUD, func(_x: int, y: int) -> int: return 2 if posmod(y, 4) else 4)
	v.ov(141, 165, 5.4, 6.6, R.GOUD, 3)
	v.ov(141, 165, 3.6, 4.8, R.BLAUW, func(x: int, y: int) -> int: return 1 if posmod(x + y, 9) < 3 else 2, {"kant": false})

# ------------------------------------------------------------------ de kamer van de uil

static func _vier(v: Vel) -> void:
	# de boekenkast
	v.blok(47, 112, 72, 148, R.NOOT, 4)
	for n in 3:
		var y := 114 + n * 11
		v.blok(49, y, 70, y + 10, R.PRUIM, 7, {"kant": false, "lijn": false})
		var x := 50
		var i := 0
		while x < 68:
			var b := 2 + Ruis.heel(i, n, 5) % 2
			var h := 6 + Ruis.heel(i, n, 6) % 3
			v.blok(x, y + 10 - h, x + b, y + 10, [R.ROOD, R.PETROL, R.GOUD, R.LILA, R.PAPIER, R.GROEN][Ruis.heel(i, n, 8) % 6], 3, {"lijn": false})
			x += b + int(Ruis.punt(i, n, 9) < 0.14) * 2
			i += 1
	v.ov(59, 110, 4.0, 2.4, R.POT, 3)
	# hier stond een piano: het behang is er lichter, en de kruk staat er nog
	for x in range(121, 147): for y in range(120, 143): v.tint(x, y, -1)
	v.st([[133, 148], [133, 139]], 2.0, R.NOOT, 4)
	v.st([[128, 148], [133, 142], [138, 148]], 1.6, R.NOOT, 3)
	v.ov(133, 138, 6.6, 2.4, R.ROOD, 3)
	# het kleedje
	v.blok(74, 146, 118, 149, R.ROOD, func(x: int, _y: int) -> int: return 3 if posmod(x, 6) < 4 else 1, {"kant": false})
	# de leunstoel: de rug; de leuningen staan in los.gd, want daar zit de uil tussen
	v.blok(80, 120, 106, 146, R.POT, 4, {"rond": 7.0})
	v.blok(83, 124, 103, 144, R.POT, 3, {"rond": 5.0, "kant": false})
	for q: Array in [[89, 130], [97, 130], [93, 136]]: v.zet(q[0], q[1], R.POT, 6)

# ------------------------------------------------------------------ de zolder

static func _vijf(v: Vel) -> void:
	# spanten en een hanebalk
	for kant: int in [-1, 1]: v.st([[M.NOK.x + kant * 5, 53], [M.NOK.x + kant * 62, 102]], 3.0, R.NOOT, 4, {"lijn": false})
	# dozen links, een hutkoffer rechts
	v.blok(58, 92, 72, 100, R.KAFT, 4)
	v.blok(60, 85, 70, 92, R.KAFT, 3)
	v.blok(64, 92, 66, 100, R.PAPIER, 3, {"kant": false, "lijn": false})
	v.blok(148, 90, 168, 101, R.PETROL, 4, {"rond": 1.5})
	v.blok(148, 93, 168, 95, R.GOUD, 4, {"kant": false, "lijn": false})
	for x: int in [152, 163]: v.blok(x, 90, x + 2, 101, R.GOUD, 4, {"kant": false, "lijn": false})
	v.st([[160, 89], [166, 84], [172, 88]], 1.4, R.NOOT, 3)
	# de hijsbalk, van binnen
	v.blok(96, M.BALK - 1, 138, M.BALK + 5, R.HOUT, 3)
	v.st([[116, 78], [137, M.BALK - 2]], 1.0, R.KAFT, 2, {"lijn": false, "kant": false})
	# de bok waar het rad op staat
	for kant: int in [-1, 1]:
		v.st([[M.RAD.x, M.RAD.y], [M.RAD.x + kant * 15, 102]], 3.0, R.HOUT, 4)
