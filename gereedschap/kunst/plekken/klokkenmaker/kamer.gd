# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De winkel zelf: blauwgroen behang, een houten beschot, een vloer in visgraat, de werkbank, en zo'n honderd klokken. Het is er schemerig. Het licht komt uit de staande klok
## (daar brandt iets, achter de slinger) en van de lamp boven de werkbank.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const K := preload("klokken.gd")
const Ruis := preload("res://kern/ruis.gd")

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## De plas licht die door de ruit van de klok op de vloer valt. 0 tot 1.
static func plas(x: float, y: float) -> float:
	var s := y - 256.0
	if s < 0.0 or s > 92.0: return 0.0
	var half := 19.0 + s * 0.50
	var af := half - absf(x - 84.0 - s * 0.34)
	if af < 0.0: return 0.0
	return clampf(af * 0.25, 0.0, 1.0) * clampf((92.0 - s) / 46.0, 0.0, 1.0)

static func licht(x: int, y: int) -> float:
	var l := 2.7
	l += 1.7 * clampf((34.0 - y) / 150.0, 0.0, 1.0)
	l += 0.5 * clampf((52.0 - x) / 80.0, 0.0, 1.0)
	l += 0.8 * clampf((y - 300.0) / 70.0, 0.0, 1.0)
	l -= 0.9 * _om(x, y, Vector2(84, 180), Vector2(110, 130))
	l -= 1.9 * _om(x, y, Vector2(226, 186), Vector2(96, 92))
	if y >= M.VLOER: l -= 2.4 * plas(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

# ------------------------------------------------------------------ tekenen

static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_muur(v, M.BOVEN)
	_nis(v, M.BOVEN)
	_klokken(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	_bank(v, M.BOVEN)
	return v

## Behang met een rankje en een blad, om en om; onderaan houten panelen, bovenaan een lijst.
static func _muur(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in 270:
			if y >= M.LAMBRI:
				var u := posmod(x + 9, 30)
				var t := 3
				if y < M.LAMBRI + 5: t = [1, 2, 3, 5, 6][y - M.LAMBRI]
				elif y >= M.VLOER - 6: t = [2, 3, 3, 3, 4, 6][y - M.VLOER + 6]
				elif u < 2: t = 5 - u * 3
				elif u > 5 and u < 26 and y > M.LAMBRI + 8 and y < M.VLOER - 9:
					t = 4
					if y == M.LAMBRI + 9 or u == 6: t = 6
					elif y == M.VLOER - 10 or u == 25: t = 2
				if Ruis.punt(floori((x + y * 3) / 9.0), y, 21) < 0.08: t += 1
				v.zet(x, y + o, R.NOOT, t)
				continue
			var t := 3
			var kol := floori(x / 22.0)
			var px := x - kol * 22 - 11
			var py := posmod(y + 400 + (kol % 2) * 16, 32) - 16
			var b1 := Vector2(px / 3.4, (py + 3) / 8.0).length()
			var b2 := Vector2((absf(px) - 6.0) / 3.0, (py - 4 + absf(px) * 0.5) / 4.0).length()
			if b1 < 1.0: t = 2 if px > -1 or b1 > 0.72 else 3
			elif b2 < 1.0: t = 2
			elif absi(px) < 1 and py > 5: t = 2
			elif py == 15 and absi(px) < 2: t = 2
			v.zet(x, y + o, R.BEHANG, t)
	for x in 270:                                                           # de lijst onder het plafond
		for y in range(-o, -102):
			v.zet(x, y + o, R.NOOT, [3, 3, 3, 4, 2, 3, 3, 5, 6, 1, 2, 3, 3, 4, 4, 5, 7, 8][clampi(y + o, 0, 17)])
		v.tint(x, 18 + o - o, 2)
		v.tint(x, 19, 1)

## De nis achter het gordijn. Er staat een reusachtige klok in, met een slot in het midden. Er zitten geen wijzers op.
static func _nis(v: Vel, o: int) -> void:
	var n: Array = M.NIS
	for y in range(n[1], n[3]):
		for x in range(n[0], n[2]): v.zet(x, y + o, R.NOOT, 7 + int(Ruis.punt(x / 3, y / 9, 4) < 0.2) + int(y < n[1] + 6) + int(x > n[2] - 4))
	var m := M.ZONDER + Vector2(0, o)
	var deel := Vel.new(270, 360 + o)
	deel.ov(m.x, m.y, 72, 72, R.GOUD, 4)
	deel.ov(m.x, m.y, 69, 69, R.GOUD, 2)
	deel.ov(m.x, m.y, 65, 65, R.NOOT, 5)
	deel.ov(m.x, m.y, 63, 63, R.PAPIER, 1, {"kant": false})
	for i in 60:
		var q := m + Vector2.from_angle(i * TAU / 60.0) * 59.0
		if i % 5 == 0: deel.st([[q.x, q.y], [m.x + (q.x - m.x) * 0.84, m.y + (q.y - m.y) * 0.84]], 4.0, R.BLAUW, 5, {"kant": false, "lijn": false})
		else: deel.ov(q.x, q.y, 1.1, 1.1, R.BLAUW, 4, {"kant": false, "lijn": false})
	deel.ov(m.x, m.y, 40, 40, R.PAPIER, 2, {"kant": false, "lijn": false})
	deel.ov(m.x, m.y, 38, 38, R.PAPIER, 1, {"kant": false, "lijn": false})
	deel.ov(m.x, m.y, 12, 12, R.GOUD, 3, {"bol": true})
	deel.ov(m.x, m.y, 9.4, 9.4, R.GOUD, 2, {"kant": false, "lijn": false})
	deel.ov(m.x, m.y - 2, 2.8, 2.8, R.NOOT, 8, {"kant": false, "lijn": false})      # het sleutelgat
	deel.vh([[m.x - 1.5, m.y - 1], [m.x + 1.5, m.y - 1], [m.x + 2.6, m.y + 6], [m.x - 2.6, m.y + 6]], R.NOOT, 8, {"kant": false, "lijn": false})
	for y in range(n[1] + o, n[3] + o): for x in range(n[0], n[2]): if deel.vol(x, y): v.zet(x, y, deel._rijen[deel._rij[y * 270 + x]], deel._toon[y * 270 + x] + int(x > 34) * 2 + int(y < n[1] + o + 8))
	for y in range(n[1] - 3, n[3] + 2):                                      # de stijl ernaast
		for x in range(n[2], n[2] + 4): v.zet(x, y + o, R.NOOT, [5, 3, 2, 6][x - n[2]])
	for x in range(0, n[2] + 4): for d in 4: v.zet(x, n[1] - 4 + d + o, R.NOOT, [1, 3, 3, 6][d])
	for x in range(0, n[2] + 4): for d in 4: v.zet(x, n[3] - 2 + d + o, R.NOOT, [1, 3, 4, 6][d])

## [soort, x, y, straal, zaad, opties]: wat je moet opmerken hangt op een vaste plek; de rest vult de gaten.
const VAST := [
	["gezicht", 145, 50, 13, 3], ["zon", 172, 22, 9, 12], ["schip", 253, 17, 9, 7], ["ei", 207, 25, 7, 21], ["vis", 255, 121, 7, 9], ["slinger", 176, 134, 8, 4],
	["acht", 260, 151, 7, 31], ["maan", 24, 26, 9, 14], ["pan", 16, 71, 7, 16], ["bloem", 148, 144, 6, 25],
	["theepot", 247, -24, 8, 23], ["slak", 120, -24, 8, 41], ["tand", 24, -34, 10, 43], ["zon", 222, -40, 11, 44], ["vis", 168, -50, 9, 45], ["acht", 72, -40, 11, 46], ["slinger", 258, -76, 9, 47], ["huis", 120, -74, 9, 48], ["wolk", 40, -78, 8, 49], ["appel", 192, -84, 8, 50]]
const LEEG := [[45, 38, 123, 270], [60, 2, 108, 40], [-10, 94, 50, 260], [176, 54, 224, 114], [188, 112, 212, 142], [234, 38, 264, 106], [128, 76, 170, 120], [134, 158, 280, 270], [210, 134, 248, 162], [227, -120, 231, 160]]      ## hier hangt al iets anders

static func _klokken(v: Vel, o: int) -> void:
	var staat: Array = []
	for q: Array in VAST:
		v.plak(K.teken(q[0], q[3], q[4]), q[1] - K.MIDDEN, q[2] - K.MIDDEN + o)
		staat.append(Vector3(q[1], q[2], K.ruimte(q[0], q[3])))
	var vrij := func(p: Vector2, r: float) -> bool:
		for l: Array in LEEG: if p.x > l[0] - r and p.x < l[2] + r and p.y > l[1] - r and p.y < l[3] + r: return false
		for s: Vector3 in staat: if p.distance_to(Vector2(s.x, s.y)) < s.z + r - 0.5: return false
		return true
	for ronde: Array in [[8.0, 200, ["rond", "vierkant", "huis", "acht", "bloem", "tand"]], [6.0, 500, ["rond", "vierkant", "appel", "ster", "acht", "rond"]], [5.0, 1200, ["rond", "vierkant", "horloge", "rond", "acht"]], [4.0, 3000, ["rond", "vierkant", "rond", "horloge"]], [3.0, 5000, ["rond", "vierkant", "rond"]]]:
		for i in int(ronde[1]):
			var z: int = i * 7 + int(ronde[0]) * 1000
			var soort: String = ronde[2][Ruis.heel(z, 8, 2) % ronde[2].size()]
			var p := Vector2(int(Ruis.punt(z, 1, 77) * 268.0) + 1, int(Ruis.punt(z, 2, 77) * 250.0) - 98)
			var r := K.ruimte(soort, ronde[0])
			if p.y < -98 + r or not vrij.call(p, r): continue
			v.plak(K.teken(soort, ronde[0], z), int(p.x) - K.MIDDEN, int(p.y) - K.MIDDEN + o)
			staat.append(Vector3(p.x, p.y, r))
	aantal = staat.size()
	for y in range(-102, 0): for x in [228, 229]: v.zet(x, y + o, R.NOOT, 7)      # het snoer van de lamp loopt door tot het plafond
static var aantal := 0

## Visgraat: plankjes die om en om naar links en naar rechts wijzen, hoe dichterbij hoe groter.
static func _vloer(v: Vel, o: int) -> void:
	const B := 21.0
	const N := 4
	for y in range(M.VLOER, 360):
		var z := 226.0 / (y + 0.5 - 134.0)
		for x in 270:
			var wx := (x + 0.5 - 135.0) * z + 900.0
			var wz := 400.0 * z
			var p := (wx + wz) * 0.7071 / B
			var q := (wx - wz) * 0.7071 / B + 400.0
			var i := floori(p)
			var j := floori(q)
			var m := posmod(i - j, 2 * N)
			var plat := m < N
			var langs := (m + p - i) if plat else (2 * N - 1 - m + q - j)
			var dwars := (q - j) if plat else (p - i)
			var nr := Ruis.heel(j if plat else i, floori((i - j) / (2.0 * N)) * 2 + int(plat), 6)
			var t := (2 if plat else 3) + int(nr % 7 < 2)
			var lijn := 0.055 * z
			if dwars < lijn or langs < lijn: t += 2
			elif dwars > 1.0 - lijn * 1.1: t -= 1
			elif Ruis.punt(int(langs * 2.0) + nr % 99, int(dwars * 7.0), 8) < 0.06: t += 1
			v.zet(x, y + o, R.HOUT, t + 1)
	for y in range(M.VLOER, M.VLOER + 7): for x in 270: v.tint(x, y + o, 2 if y < M.VLOER + 3 else 1)
	v.veeg(84, 259 + o, 52, 6, 2)
	v.veeg(206, 262 + o, 80, 7, 2)

## De werkbank: een dik blad, een rij laatjes, en daaronder kisten met klokken die nog beter moeten worden.
static func _bank(v: Vel, o: int) -> void:
	var b: Array = M.BANK
	for y in range(M.BLAD + 6, b[3]): for x in range(b[0] + 6, 270): v.zet(x, y + o, R.NOOT, 7 + int(Ruis.punt(x / 4, y / 7, 3) < 0.2))
	# onder het blad: een kist met een klok erin, en een staander met grote tandwielen
	_kist(v, 156, 258 + o, 30, 20, R.HOUT)
	v.plak(K.teken("rond", 9, 91, {"rij": R.KOPER}), 156 - K.MIDDEN, 232 - K.MIDDEN + o, 0)
	_kist(v, 156, 258 + o, 30, 16, R.HOUT)
	v.plak(K.teken("tand", 8, 95, {"rij": R.GOUD}), 232 - K.MIDDEN, 246 - K.MIDDEN + o, 1)
	_kist(v, 250, 258 + o, 30, 17, R.ROOD)
	for x: float in [b[0] + 2, 190.0, 262.0]: v.blok(x, M.BLAD + 4 + o, x + 7, b[3] + o, R.NOOT, 4)
	v.blok(b[0] + 2, 253 + o, 276, 257 + o, R.NOOT, 4)
	# het blad: van bovenaf zie je het hout
	for y in range(b[1], M.BLAD):
		for x in range(b[0] + int((M.BLAD - y) * 0.4), 270):
			v.zet(x, y + o, R.HOUT, 3 + int(Ruis.punt(floori((x + y * 9) / 17.0), y, 12) < 0.25) - int(y == b[1]))
	v.blok(b[0], M.BLAD + o, 276, M.BLAD + 5 + o, R.HOUT, 4)
	v.blok(b[0] + 4, M.BLAD + 5 + o, 276, M.BLAD + 20 + o, R.NOOT, 4)
	for i in 5:
		var x: int = b[0] + 8 + i * 25
		v.blok(x, M.BLAD + 7 + o, x + 22, M.BLAD + 18 + o, R.NOOT, 3)
		v.ov(x + 11, M.BLAD + 12.5 + o, 1.8, 1.8, R.GOUD, 2)
	for x in range(b[0] + 4, 270): v.tint(x, M.BLAD + 5 + o, 2)
	# klein spul op het blad: een plat bakje met wijzers, en losse radertjes
	v.vh([[168, 200 + o], [171, 196 + o], [181, 196 + o], [180, 200 + o]], R.IJZER, 3)
	for i in 3: v.st([[171 + i * 3, 199 + o], [172 + i * 3, 197 + o]], 1.0, R.GOUD, 2, {"lijn": false, "kant": false})
	for q: Array in [[218, 201], [222, 199], [213, 202], [256, 200], [262, 198]]:
		v.ov(q[0], q[1] + o, 2.2, 1.3, R.GOUD, 2)
		v.zet(q[0], q[1] + o, R.NOOT, 6)

static func _kist(v: Vel, x: float, y: float, b: float, h: float, rij: Array) -> void:
	for i in 2: v.blok(x - b * 0.5, y - h + i * h * 0.5, x + b * 0.5, y - h * 0.5 + i * h * 0.5 - 0.6, rij, 4)
	for k: float in [-1.0, 1.0]: v.blok(x + k * b * 0.5 - (4 if k > 0 else 0), y - h, x + k * b * 0.5 + (4 if k < 0 else 0), y, rij, 3)
