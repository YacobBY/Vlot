# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De Sluiskade zelf: de lucht, het hoge water met een schip, de muur van grote stenen met het huisje van de sluiswachter erop, het lage water en de kade. Overdag laat in de middag, en in de avond
## met een volle maan. In de avond kleurt kern/plekbouw.gd alles om, behalve de lucht, de maan en haar licht op het water: die staan hier (nacht_erover).
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

const HEMEL: Array = [Color("#86B4DB"), Color("#9AC2E0"), Color("#B1D0E4"), Color("#C9DCE2"), Color("#E0E2D8"), Color("#F2E0C6"), Color("#FCDAB2"), Color("#FFD9A6"), Color("#FFE3B8")]
const NACHT: Array = [Color("#151B45"), Color("#1A2150"), Color("#21295C"), Color("#2A3468"), Color("#364174"), Color("#465180"), Color("#5A638C"), Color("#737797"), Color("#8F8CA2")]
const MANESCHIJN: Array = [Color("#FFFBEA"), Color("#FBF1D6"), Color("#EFE0C2"), Color("#DCCBB4")]

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func hemel(x: int, y: int, avond: bool) -> Color:
	if avond:
		var q := Vector2(x + 0.5, y + 0.5) - Vector2(M.MAAN)
		var af := q.length()
		if af < M.MAAN_R:
			var u := q / M.MAAN_R
			var t := 0.2 + 0.9 * maxf(0.0, u.dot(Vector2(-0.6, 0.5)))
			for k: Array in [[-0.30, -0.28, 0.30, 0.22], [0.26, -0.40, 0.17, 0.13], [0.10, 0.24, 0.32, 0.20], [-0.42, 0.34, 0.16, 0.13], [0.52, 0.10, 0.14, 0.18]]:
				if Vector2((u.x - k[0]) / k[2], (u.y - k[1]) / k[3]).length() < 1.0: t += 1.0
			return MANESCHIJN[clampi(int(t), 0, 3)]
		var t := 0.4 + 4.4 * pow(clampf((y + 30.0) / 92.0, 0.0, 1.0), 1.5) + minf(0.0, y + 30.0) / 120.0
		var kring := _val((af - M.MAAN_R) / 44.0)
		t += 3.6 * kring * kring + (1.2 if af < M.MAAN_R + 3.0 else 0.0)
		return NACHT[clampi(Vel.trap(t, x, y), 0, 8)]
	var t := 0.3 + 7.4 * pow(clampf((y + 40.0) / 104.0, 0.0, 1.0), 1.4) + minf(0.0, y + 40.0) / 90.0
	return HEMEL[clampi(Vel.trap(t, x, y), 0, 8)]

static func sterren(hoog: int, zaad: int) -> Array:
	var uit := []
	for i in hoog * 2 / 3:
		var q := Vector2i(Ruis.heel(i, 1, zaad) % 270, Ruis.heel(i, 2, zaad) % hoog)
		uit.append([q.x, q.y, [0.9, 0.5, 0.35, 0.5, 0.3][i % 5]])
	return uit

# ------------------------------------------------------------------ licht

## Lange schaduwen op de kade, want de zon staat laag en rechts achter de deur: [voet x, y, lengte naar links, hoe ver naar voren, dikte].
const SCHADUWEN := [[240, 297, 118, 34, 3.4], [66, 232, 60, 14, 2.0], [18, 269, 30, 9, 3.0], [98, 293, 40, 11, 3.0], [216, 293, 40, 11, 3.0], [14, 322, 40, 10, 9.0]]

static func schaduw(x: float, y: float) -> float:
	for q: Array in SCHADUWEN:
		var t: float = (q[0] - x) / float(q[2])
		if t < 0.0 or t > 1.0: continue
		if absf(y - q[1] - q[3] * t) < q[4] * (1.0 + 0.6 * t): return 1.0
	return 0.0

static func licht(x: int, y: int, avond := false) -> float:
	var l := 0.7
	if y >= M.KADEVOET and not avond and (x < M.rand(y) or y >= M.VOOR): l += 1.05 * schaduw(x + 0.5, y + 0.5)
	if y >= M.MUURTOP and y < M.WATERLIJN + 20 and x >= M.DEUR[0]: l += 0.5                # de deur kijkt van de zon af
	l += 0.8 * clampf((y - 330.0) / 50.0, 0.0, 1.0)
	return l

# ------------------------------------------------------------------ tekenen

static func teken(avond: bool) -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	var o := M.BOVEN
	_hoog_water(v, o)
	_schip(v, o)
	_muur(v, o)
	_huisje(v, o, avond)
	_laag_water(v, o)
	_kade(v, o)
	return v

## Het hoge water achter de deur: een strook tot aan de einder, met aan de overkant een rij bomen en een molen.
static func _hoog_water(v: Vel, o: int) -> void:
	for x in range(90, 270):
		var bos := 3.0 + 2.6 * Ruis.vlek(x * 1.0, 3.0, 7.0, 4) + 1.4 * Ruis.punt(x / 2, 1, 5)
		for j in int(bos): v.kleur(x, M.VP.y - 1 - j + o, Color("#A9BDB0") if j < 2 else Color("#BCCBB9"))
		for y in range(int(M.VP.y), M.DEUR[1] + 2):
			var j := y - int(M.VP.y)
			var t := 2 + int(j > 3) + int(j > 8)
			if Ruis.punt(floori((x + y * 7) / 6.0), y, 3) < 0.16: t -= 1
			v.zet(x, y + o, R.KANAAL, t)
	var m := Vector2i(120, 58)                                                     # de molen
	for y in range(m.y - 11, m.y + 2): for x in range(m.x - 2, m.x + 3): if absi(x - m.x) <= 1 + int(y > m.y - 5): v.kleur(x, y + o, Color("#C9A79A") if x < m.x + 1 else Color("#DDBCA8"))
	for d: Vector2i in [Vector2i(1, -1), Vector2i(-1, -1), Vector2i(1, 1), Vector2i(-1, 1)]: for i in range(1, 7): v.kleur(m.x + d.x * i, m.y - 10 + d.y * i + o, Color("#9C8C98"))

## Het schip dat je vanuit de Rechtstraat al zag liggen: een rode romp met een witte rand, twee masten en opgerolde zeilen.
static func _schip(v: Vel, o: int) -> void:
	var m := M.SCHIP
	v.vh([[m.x - 32, m.y - 25 + o], [m.x - 26, m.y - 19 + o], [m.x + 22, m.y - 19 + o], [m.x + 29, m.y - 27 + o], [m.x + 31, m.y - 20 + o], [m.x + 24, m.y + 3 + o], [m.x - 24, m.y + 3 + o]], R.BAKSTEEN, func(x: int, y: int) -> int: return 3 + int(y > m.y - 8 + o) + int(x < m.x - 20))
	v.st([[m.x - 31, m.y - 23 + o], [m.x - 25, m.y - 17 + o], [m.x + 22, m.y - 17 + o], [m.x + 29, m.y - 24 + o]], 3.0, R.PAPIER, 1, {"lijn": false})
	for i in 5: v.ov(m.x - 18 + i * 9, m.y - 9 + o, 2.0, 2.0, R.GOUD, 3)
	for q: Array in [[m.x - 12, -14], [m.x + 11, -2]]:
		v.blok(q[0] - 1, q[1] + o, q[0] + 1, m.y - 18 + o, R.NOOT, 4)
		for k in 3:
			var half := 20.0 - k * 4.0
			var yy: float = m.y - 32 - k * 15 + o
			if yy < q[1] + 4 + o: continue
			v.st([[q[0] - half, yy - 2], [q[0] + half, yy - 2]], 1.6, R.NOOT, 4)
			for i in range(int(-half) + 2, int(half) - 2): v.zet(int(q[0]) + i, int(yy), R.PAPIER, 1 + int(posmod(i, 5) == 0) * 2); v.zet(int(q[0]) + i, int(yy) + 1, R.PAPIER, 2 + int(posmod(i, 5) == 0) * 2)
		v.vh([[q[0] + 1, q[1] + o], [q[0] + 11, q[1] + 3 + o], [q[0] + 1, q[1] + 6 + o]], R.ROOD, 3)
		for kant: int in [-1, 1]: v.st([[q[0], q[1] + 12 + o], [q[0] + kant * 17, m.y - 19 + o]], 0.8, R.NOOT, 3, {"kant": false, "lijn": false})

## De muur van de sluis: grote blokken, met mos in de naden, en groen waar het water soms komt.
static func _muur(v: Vel, o: int) -> void:
	for y in range(M.MUURTOP, M.WATERLIJN + 4):
		for x in 270:
			if x >= M.DEUR[0] and x < M.DEUR[2]: continue
			var laag := floori((y - M.MUURTOP - 8) / 17.0)
			var u := x + (13 if posmod(laag, 2) else 0) + 4
			var steen := floori(u / 27.0)
			var fx := posmod(u, 27)
			var fy := posmod(y - M.MUURTOP - 8, 17)
			var t: int = 3 + [0, 0, 1, 0, -1, 1][Ruis.heel(steen, laag, 7) % 6]
			if fx == 0 or fy == 0: t += 2
			elif fx == 26 or fy == 1: t -= 1
			elif fx == 1 or fy == 16: t += 1
			elif Ruis.punt(x / 2, y, 5) < 0.06: t += 1
			var rij: Array = R.MUUR
			if (fx <= 1 or fy == 0 or fy == 16) and Ruis.vlek(x * 1.0, y * 1.0, 11.0, 6) > 0.60: rij = R.GRAS; t = 5
			if y > M.WATERLIJN - 9 and x >= M.DEUR[2]: rij = R.GRAS; t = 6
			if y < M.MUURTOP + 8:                                                      # de deksteen
				rij = R.MUUR
				t = [0, 1, 2, 2, 2, 3, 5, 6][y - M.MUURTOP] + int(posmod(x + 9, 38) == 0) * 2
			if x in [M.DEUR[0] - 1, M.DEUR[0] - 2]: t += 1
			v.zet(x, y + o, rij, t)
	# een ijzeren ring, en een peilschaal naast de deur
	v.ov(54, 206 + o, 4.6, 4.6, R.IJZER, 3)
	v.ov(54, 206 + o, 2.6, 2.6, R.MUUR, 4, {"kant": false, "lijn": false})
	for y in range(118, M.WATERLIJN + 3): for x in range(89, 94): v.zet(x, y + o, R.ROOD if posmod(floori(y / 6.0), 4) == 0 else R.PAPIER if posmod(floori(y / 6.0), 2) else R.IJZER, 3 if posmod(floori(y / 6.0), 4) == 0 else 1 if posmod(floori(y / 6.0), 2) else 4)

## Het huisje van de sluiswachter, boven op de muur.
static func _huisje(v: Vel, o: int, avond: bool) -> void:
	var q: Array = M.HUIS
	v.blok(36, 9 + o, 43, 28 + o, R.BAKSTEEN, 4)
	v.blok(35, 8 + o, 44, 11 + o, R.ZANDSTEEN, 2)
	v.blok(q[0], q[1] + o, q[2], q[3] + o, R.BAKSTEEN, func(x: int, y: int) -> int:
		var laag := floori((y - o) / 4.0)
		return 4 if posmod(y - o, 4) == 3 or posmod(x + (4 if posmod(laag, 2) else 0), 8) == 0 else 3 - int(Ruis.heel(floori((x + (4 if posmod(laag, 2) else 0)) / 8.0), laag, 6) % 6 == 0))
	v.vh([[q[0] - 5, q[1] + 4 + o], [q[0] + 5, q[1] - 14 + o], [q[2] - 5, q[1] - 14 + o], [q[2] + 5, q[1] + 4 + o]], R.PETROL, func(x: int, y: int) -> int: return 3 + int(posmod(y - o, 4) == 0) * 2 + int(posmod(x + (3 if posmod(floori((y - o) / 4.0), 2) else 0), 6) == 0))
	v.blok(q[0] - 5, q[1] + 3 + o, q[2] + 5, q[1] + 6 + o, R.PAPIER, 1)
	v.blok(32, 46 + o, 44, q[3] + o, R.PETROL, 4)                                  # de deur
	v.blok(34, 48 + o, 42, 56 + o, R.PETROL, 3, {"lijn": false})
	v.zet(41, 60 + o, R.GOUD, 1)
	v.blok(10, 43 + o, 28, 60 + o, R.PAPIER, 1)                                     # het raam
	for y in range(45, 58): for x in range(12, 26):
		if x in [18, 19] or y == 50: continue
		if avond: v.kleur(x, y + o, Palet.LICHT if y > 50 else Palet.LICHT_D)
		else: v.zet(x, y + o, R.BLAUW, 5 - int(x + y < 68) - int(absi(x + y - 74) < 2) * 2)
	v.blok(9, 60 + o, 29, 63 + o, R.ZANDSTEEN, 1)
	for i in 6: v.ov(11.5 + i * 3.0, 59 + o, 1.8, 1.8, R.GROEN if i % 2 else R.ROOD, 3, {"lijn": false})      # bloemen, precies om en om

## Het lage water: donker, want de deur spiegelt erin.
static func _laag_water(v: Vel, o: int) -> void:
	for y in range(M.WATERLIJN, M.VOOR + 2):
		var j := y - M.WATERLIJN
		for x in range(60, 270):
			var golf := Ruis.punt(floori((x + Ruis.heel(y, 1, 3) % 13) / (5.0 + j / 7.0)), y, 8)
			var t := 6.0 - 1.9 * clampf(j / 42.0, 0.0, 1.0) + (Ruis.vlek(x * 0.5, y * 2.6, 13.0, 3) - 0.5) * 1.6
			if golf > 0.92: t -= 1.7
			elif golf < 0.07: t += 1.0
			if x > M.DEUR[2]: t += 0.6
			if j < 2: t = 3.0 if j == 0 and Ruis.punt(x / 3, 2, 4) < 0.6 else 7.0
			v.zet(x, y + o, R.KANAAL, clampi(int(t), 2, 8))

## De kade: links de smalle, langs het water tot aan de muur, en vooraan de brede, van heel grote stenen met een dikke rand.
static func _kade(v: Vel, o: int) -> void:
	for x in range(60, M.DEUR[0]):                                                 # de zijkant van de smalle kade, in de schaduw en met groen onderaan
		var s := (M.VP.x - x - 0.5) / (M.VP.x - M.DEUR[0])
		for y in range(int(M.VP.y + (M.KADEVOET - M.VP.y) * s), mini(M.VOOR, int(M.VP.y + (M.WATERLIJN + 1 - M.VP.y) * s))):
			var d := (y - M.VP.y) / s - (M.KADEVOET - M.VP.y)
			v.zet(x, y + o, R.MUUR if d < 7.0 else R.GRAS, 5 + int(posmod(x, 9) == 0) if d < 7.0 else 6)
	for y in range(M.KADEVOET, 360):
		var z := 104720.0 / (y + 0.5 - M.VP.y)
		var pz := 104720.0 / (y - M.VP.y) - 104720.0 / (y + 1.0 - M.VP.y)
		for x in 270:
			var smal := x < M.rand(y + 0.5)
			if y < M.VOOR and not smal: continue
			var wx := (x + 0.5 - M.VP.x) * z / 476.0
			var px := z / 476.0
			var laag := floori(z / 54.0)
			var u := wx / 76.0 + 0.5 * posmod(laag, 2) + 20.0
			var t: int = 1 + [0, 1, 0, 0, 1, 0, 2][Ruis.heel(floori(u), laag, 9) % 7]
			var fu := fposmod(u, 1.0) * 76.0
			var fz := fposmod(z / 54.0, 1.0) * 54.0
			var rij: Array = R.STOEP
			if fu < px * 1.2 or fz < pz * 1.1:
				t = 5
				if Ruis.vlek(x * 1.0, y * 1.0, 10.0, 3) > 0.60: rij = R.GRAS; t = 4      # mos
			elif fu < px * 2.4 or fz > 54.0 - pz * 1.3: t -= 1
			elif Ruis.punt(x / 2, y, 6) < 0.035: t += 1
			elif absf(Ruis.vlek(x * 0.8, y * 1.7, 14.0, 8) - 0.5) < 0.014: t += 1
			# de rand langs het water: een rij dikke, lichte stenen
			var af := minf(M.rand(y + 0.5) - x if y < M.VOOR else 999.0, 999.0)
			if y < M.VOOR and af < 7.0 * (y - M.VP.y) / 220.0: rij = R.STOEP; t = 0 if af > 1.5 else 1
			if y >= M.VOOR and y < M.VOOR + 9 and x > M.rand(M.VOOR) - 6:
				rij = R.STOEP
				t = 0 if y < M.VOOR + 2 else 1 if y < M.VOOR + 7 else 3 if y < M.VOOR + 8 else 5
				if posmod(x + 12, 41) == 0: t = 4
			# de rode streep op tien stappen van de deur: half weggesleten
			if absf(y - M.STREEP) < 2.0 and smal and af > 5.0 and Ruis.vlek(x * 1.0, y * 1.0, 5.0, 5) > 0.30: rij = R.ROOD; t = 2
			v.zet(x, y + o, rij, maxi(0, t))
	# twee ijzeren bolders
	for bx: int in M.BOLDERS:
		for i in 18: for j in 2: v.tint(bx - 3 - i, M.VOOR + 8 + i / 6 + j + o, 1)
		v.ov(bx, M.VOOR + 7 + o, 6.4, 2.6, R.IJZER, 5)
		v.blok(bx - 3, M.VOOR - 5 + o, bx + 3, M.VOOR + 7 + o, R.IJZER, 3, {"rond": 1.0})
		v.blok(bx - 5.5, M.VOOR - 9 + o, bx + 5.5, M.VOOR - 4 + o, R.IJZER, 2, {"rond": 2.0})
	# schaduwen op de grond, naar links
	for q: Array in [[M.PAAL.x - 10, M.PAAL.y + 1, 13, 2], [M.LANTAARN.x - 9, M.LANTAARN.y + 1, 12, 2], [M.KRAAN.x - 12, M.KRAAN.y + 1, 22, 5], [M.EMMERS.x - 6, M.EMMERS.y, 24, 6]]:
		for y in range(q[1] - q[3], q[1] + q[3] + 1): for x in range(q[0] - q[2], q[0] + q[2] + 1): if y >= M.KADEVOET and Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / q[3]).length() < 1.0: v.tint(x, y + o, 1)
	for x in range(0, M.DEUR[0] - 2): for y in range(M.KADEVOET, M.KADEVOET + 5): v.tint(x, y + o, 2 if y < M.KADEVOET + 2 else 1)

## In de avond: de maan op het water, hoog achter de deur en laag ervoor. [x, y, kleur]
static func maanpad() -> Array:
	var uit := []
	for y in range(int(M.VP.y), M.DEUR[1]):
		for x in range(M.MAAN.x - 22, M.MAAN.x + 23):
			var w := 3.0 + (y - M.VP.y) * 0.5
			var af := absf(x + 0.5 - M.MAAN.x) / w
			if af < 1.0 and Ruis.punt(floori(x / 3.0), y, 5) > 0.25 + af * 0.4: uit.append([x, y, MANESCHIJN[0 if af < 0.4 else 2]])
	for y in range(M.WATERLIJN + 3, M.VOOR):
		var j := y - M.WATERLIJN
		var w := 5.0 + j * 0.34
		for x in range(M.MAAN.x - 30, M.MAAN.x + 31):
			if x < 97: continue
			var mx := M.MAAN.x + 2.4 * sin(y * 0.9) + 1.6 * sin(y * 0.37)
			var af := absf(x + 0.5 - mx) / w
			var streep := Ruis.punt(floori((x + Ruis.heel(y, 4, 2) % 7) / 5.0), y, 12)
			if af < 1.0 and y % 2 == 0 and streep > 0.18 + af * 0.5 or af < 0.45 and streep > 0.55: uit.append([x, y, MANESCHIJN[0 if af < 0.35 else 1 if af < 0.7 else 3]])
	return uit
