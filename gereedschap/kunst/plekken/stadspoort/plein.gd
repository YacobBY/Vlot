# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De stadspoort zelf: de lucht, de daken van de stad, de muur met zijn kantelen, de toren met de poort, en het plein. Midden op de dag, zonnig; de regen is los (los.gd).
## In de avond maakt kern/plekbouw.gd het donker; `avond` verandert hier alleen de lucht en wat licht geeft.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const Huis := preload("res://plekken/letterpad/huis.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

const HEMEL: Array = [Color("#6CABDF"), Color("#7DB7E5"), Color("#92C4EA"), Color("#AAD2ED"), Color("#C3DFEE"), Color("#DBE9E8"), Color("#EEEEDC"), Color("#FBEED0"), Color("#FFF1CF")]

const NACHT: Array = [Color("#1A2150"), Color("#222B5D"), Color("#2C386C"), Color("#394780"), Color("#4C5890"), Color("#66659B"), Color("#8878A4"), Color("#AC90AC"), Color("#CBA6AA")]

static func hemel(x: int, y: int, avond := false) -> Color:
	var t := 0.5 + 6.6 * pow(clampf((y + 80.0) / 230.0, 0.0, 1.0), 1.3) + minf(0.0, y + 80.0) / 60.0
	return (NACHT if avond else HEMEL)[clampi(Vel.trap(t, x, y), 0, 8)]

## Sterren tussen rij `van` en `tot`: [x, y, dekking].
static func sterren(van: int, tot: int, zaad: int) -> Array:
	var uit := []
	for i in (tot - van) / 3: uit.append([Ruis.heel(i, 1, zaad) % 270, van + Ruis.heel(i, 2, zaad) % (tot - van), [0.9, 0.5, 0.35, 0.5, 0.3][i % 5]])
	return uit

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

static func licht(x: int, y: int) -> float:
	var l := 0.9
	if y < M.VLOER:
		if x >= M.TOREN[0]: l += 1.5 * clampf((212.0 - x) / 40.0, 0.0, 1.0) - 0.5 * clampf((x - 236.0) / 20.0, 0.0, 1.0)      # de toren is rond: links in de schaduw
		else: l += 1.1 * clampf((x - 150.0) / 22.0, 0.0, 1.0)                                                       # en hij houdt de zon van de muur
	else:
		l += 1.3 * clampf((13.0 + (x - 150.0) * 0.16 - (y - M.VLOER)) / 5.0, 0.0, 1.0) * clampf((x - 120.0) / 30.0, 0.0, 1.0)      # zijn schaduw op het plein
		l -= 0.5 * _om(x, y, Vector2(120, 312), Vector2(110, 40))
		l += 0.8 * clampf((y - 332.0) / 40.0, 0.0, 1.0)
	return l

# ------------------------------------------------------------------ tekenen

## Ver: de daken van de stad boven de muur uit. In het midden het stadhuis, met een koepel die op een stempel lijkt.
static func ver(o: int, avond := false) -> Vel:
	var v := Vel.new(270, 360 + o)
	_stadhuis(v, o, avond)
	var huizen := [
		[-8, 26, 30, "trap", R.ROZE, 24.0], [18, 20, 24, "klok", R.ZANDSTEEN, 20.0], [38, 26, 36, "dak", R.BAKSTEEN, 20.0], [92, 24, 30, "trap", R.WAND, 24.0], [116, 24, 22, "klok", R.ROZE, 20.0], [140, 22, 34, "punt", R.ZANDSTEEN, 24.0], [160, 22, 20, "dak", R.LILA, 18.0]]
	for i in huizen.size():
		var q: Array = huizen[i]
		var x: float = q[0]
		var b: float = q[1]
		var n := 2 if b > 22 else 1
		var ramen := []
		for k in n: ramen.append({"u": b * (k + 0.5) / n - 3.0, "w": q[2] - 14.0, "b": 6.0, "h": 9.0, "ruit": 2, "brandt": (i * 3 + k) % 5 < 3})
		if q[3] != "dak": ramen.append({"u": b * 0.5 - 2.5, "w": q[2] + 3.0, "b": 5.0, "h": 6.0, "ruit": 2})
		Huis.new({"voet": M.MUUR + 2, "top": float(q[2]), "l": [[0, x], [90, x + (i % 3 - 1) * 1.5]], "r": [[0, x + b], [90, x + b + (i % 3 - 1) * 1.5]], "rij": q[4], "toon": 1, "kap": q[3], "kaph": q[5], "kaprij": R.PAPIER if q[3] != "dak" else R.POT, "zaad": i * 7 + 3, "avond": avond, "ramen": ramen, "stof": "pleister"}).teken(v, o)
	for q: Array in [[66, 116, 5, 8], [124, 100, 5, 7]]: v.blok(q[0], q[1] + o, q[0] + q[2], q[1] + q[3] + 6 + o, R.BAKSTEEN, 3)      # schoorstenen
	for q: Array in [[86, 130, 9], [112, 132, 7], [36, 132, 8]]: v.ov(q[0], q[1] + o, q[2], q[2] * 0.9, R.GROEN, func(x: int, y: int) -> int: return 3 + int(Ruis.vlek(x, y, 5.0, 4) < 0.4) - int(Ruis.vlek(x, y, 4.0, 8) > 0.66), {"bol": true})
	# ook op de daken staan borden
	for q: Array in [[6, 84, 20, 11, 0], [98, 80, 16, 12, 1], [146, 78, 20, 11, 2]]:
		for k: int in [3, q[2] - 5]: v.blok(q[0] + k, q[1] + q[3] + o, q[0] + k + 1, q[1] + q[3] + 10 + o, R.IJZER, 3, {"kant": false, "lijn": false})
		v.blok(q[0], q[1] + o, q[0] + q[2], q[1] + q[3] + o, [R.ROOD, R.PETROL, R.GOUD][q[4]], 3)
		v.blok(q[0] + 2, q[1] + 2 + o, q[0] + q[2] - 2, q[1] + q[3] - 2 + o, R.PAPIER, 1, {"kant": false, "lijn": false})
	return v

static func _stadhuis(v: Vel, o: int, avond: bool) -> void:
	var m := 76.0
	v.blok(m - 20, 96 + o, m + 20, M.MUUR + 2 + o, R.MARMER, 2)
	for i in 4:
		v.blok(m - 16 + i * 9, 106 + o, m - 11 + i * 9, 122 + o, R.BLAUW, 4, {"lijn": true})
		if avond and i != 2: for y in range(107, 121): for x in range(int(m) - 15 + i * 9, int(m) - 12 + i * 9): v.kleur(x, y + o, Palet.LICHT if y > 111 else Palet.LICHT_D)
	v.vh([[m - 23, 96 + o], [m + 23, 96 + o], [m, 84 + o]], R.MARMER, 2)
	v.blok(m - 12, 70 + o, m + 12, 88 + o, R.MARMER, 3)                                  # de stempel: een voet, een steel en een knop
	v.blok(m - 15, 68 + o, m + 15, 73 + o, R.PETROL, 3)
	v.vh([[m - 12, 68 + o], [m + 12, 68 + o], [m + 4, 56 + o], [m - 4, 56 + o]], R.PETROL, 3)
	v.blok(m - 3, 46 + o, m + 3, 57 + o, R.PETROL, 4)
	v.ov(m, 41 + o, 7.0, 7.6, R.PETROL, 3, {"bol": true})
	v.ov(m, 78 + o, 5.4, 5.4, R.GOUD, 3)
	v.ov(m, 78 + o, 4.0, 4.0, R.PAPIER, 1, {"kant": false})
	if avond: for y in range(-4, 4): for x in range(-4, 4): if Vector2(x + 0.5, y + 0.5).length() < 3.8: v.kleur(int(m) + x, 78 + y + o, Palet.LICHT)
	v.st([[m, 78 + o], [m, 75 + o]], 1.0, R.NOOT, 7, {"kant": false, "lijn": false})
	v.st([[m, 78 + o], [m + 2, 79 + o]], 1.0, R.NOOT, 7, {"kant": false, "lijn": false})

static func dichtbij(o: int, avond := false) -> Vel:
	var v := Vel.new(270, 360 + o)
	_muur(v, o)
	_toren(v, o, avond)
	_plein(v, o)
	return v

## Blokken zandsteen in lagen van `hoog`, met voegen; elke steen zijn eigen toon.
static func _blok(x: float, y: float, hoog: float, breed: float, zaad: int) -> int:
	var laag := floori(y / hoog)
	var q := x + (laag & 1) * breed * 0.5 + Ruis.heel(laag, 3, zaad) % 5
	var nr := floori(q / breed)
	if fposmod(y, hoog) < 1.0 or fposmod(q, breed) < 1.0: return 4
	var t := 1 + int(Ruis.punt(nr, laag, zaad) < 0.24) + int(Ruis.punt(nr, laag, zaad + 9) < 0.10)
	if fposmod(y, hoog) < 2.0: t -= 1
	if Ruis.punt(floori(q / 3.0), floori(y / 2.0), zaad + 5) < 0.05: t += 1
	return t

static func _muur(v: Vel, o: int) -> void:
	for i in 10:                                                                     # de kantelen
		var x := -6 + i * 19
		if x + 12 > M.TOREN[0]: continue
		v.blok(x, M.MUUR - 11 + o, x + 12, M.MUUR + 1 + o, R.ZANDSTEEN, func(xx: int, y: int) -> int: return _blok(xx, y - o, 6.0, 12.0, 8))
		for xx in range(x - 1, x + 13): v.zet(xx, M.MUUR - 12 + o, R.ZANDSTEEN, 0)
	for y in range(M.MUUR, M.VLOER): for x in 270:
		if x >= M.TOREN[0] and x < M.TOREN[1]: continue
		var j: int = y - M.MUUR
		var t := _blok(x, j, 11.0, 23.0, 3)
		if j < 5: t = [0, 1, 2, 3, 5][j]
		elif j < 8: t += 1
		elif y > M.VLOER - 7: t = [2, 3, 3, 4, 4, 5, 6][y - M.VLOER + 7] if y > M.VLOER - 8 else t
		v.zet(x, y + o, R.ZANDSTEEN, t)
	# klimop, links en rechts langs de muur
	for i in 420:
		var links := i % 3 != 0
		var t := Ruis.punt(i, 1, 51)
		var x := int(-2.0 + pow(Ruis.punt(i, 2, 51), 1.6) * (26.0 - 14.0 * t)) if links else int(M.TOREN[0] - 2 - pow(Ruis.punt(i, 2, 51), 1.6) * (17.0 - 10.0 * t))
		var y := M.VLOER - 3 - int(t * (104.0 if links else 66.0))
		var k := 3 + Ruis.heel(i, 3, 2) % 3
		for q: Array in [[0, 0, 0], [1, 0, 0], [0, 1, 1], [1, 1, 1], [-1, 1, 1], [0, 2, 2]]: v.zet(x + q[0], y + q[1] + o, R.GROEN, k + q[2] - 1)

## De ronde toren: zandsteen met banden baksteen, een klok, een raam met een bel, en onderin de poort.
static func _toren(v: Vel, o: int, avond: bool) -> void:
	var x0: int = M.TOREN[0]
	var x1: int = M.TOREN[1]
	var half := (x1 - x0) * 0.5
	var mid := (x0 + x1) * 0.5
	for y in range(M.TOP, M.VLOER): for x in range(x0, x1):
		var d := (x + 0.5 - mid) / half
		var u := asin(clampf(d, -0.999, 0.999)) * half * 1.05                          # de stenen buigen met de ronding mee
		var buig := int(3.0 * (1.0 - d * d))                                         # en hangen in het midden een beetje door
		var j := y - buig
		var rij: Array = R.ZANDSTEEN
		var t := _blok(u + 200.0, j + 220.0, 9.0, 17.0, 6)
		var band := posmod(j - 30, 47)
		if band < 9 and y < 150 and y > M.TOP + 6:
			rij = R.BAKSTEEN
			t = _blok(u + 200.0, j + 220.0, 4.5, 9.0, 12) + int(band == 0)
		if y < M.TOP + 7: rij = R.ZANDSTEEN; t = [0, 1, 1, 2, 3, 4, 6][y - M.TOP]
		if y > M.VLOER - 8: rij = R.ZANDSTEEN; t = 1 if y == M.VLOER - 7 else 5 if y > M.VLOER - 3 else 3
		v.zet(x, y + o, rij, t)
	v.blok(x0 - 5, M.TOP - 2 + o, x1 + 5, M.TOP + 4 + o, R.ZANDSTEEN, 1)
	for x in range(x0 - 5, x1 + 5): for j in 3: v.tint(x, M.TOP + 4 + j + o, 2 if j < 2 else 1)
	# een spits dak van leien binnen de kantelen, met een dakraampje
	var punten := [[mid - 41, M.TOP - 10 + o], [mid + 41, M.TOP - 10 + o], [mid + 24, 30 + o], [mid + 3, 6 + o], [mid - 3, 6 + o], [mid - 24, 30 + o]]
	v.vh(punten, R.PETROL, func(x: int, y: int) -> int: return 3 + int(posmod(y - o, 5) == 0) + int(posmod(x + ((y - o) / 5) * 4, 8) == 0) + int(x < mid - 14) - int(x > mid + 6 and x < mid + 16))
	v.ov(mid, 4 + o, 3.0, 3.0, R.GOUD, 2, {"bol": true})
	v.vh([[mid - 8, 29 + o], [mid + 8, 29 + o], [mid, 20 + o]], R.PETROL, 4)
	v.blok(mid - 5, 28 + o, mid + 5, 39 + o, R.MARMER, 2)
	v.blok(mid - 3, 30 + o, mid + 3, 38 + o, R.BLAUW, 5, {"kant": false})
	if avond: for y in range(30, 38): for x in range(int(mid) - 3, int(mid) + 3): v.kleur(x, y + o, Palet.LICHT if y > 32 else Palet.LICHT_D)
	for i in 6:                                                                      # de kantelen staan ervoor
		var x := x0 - 5 + i * 18
		v.blok(x, M.TOP - 13 + o, x + 12, M.TOP + 1 + o, R.ZANDSTEEN, func(xx: int, y: int) -> int: return _blok(xx + 200, y - o + 200, 6.0, 12.0, 9))
	# het raam waar de bel in hangt
	var b: Array = M.BEL
	_boog(v, o, b, 3.0, R.MARMER)
	for y in range(b[1], b[3]): for x in range(b[0], b[2]): if _in_boog(b, x + 0.5, y + 0.5, 0.0): v.zet(x, y + o, R.PRUIM, 7 + int(x < b[0] + 5))
	v.blok(b[0] - 5, b[3] + o, b[2] + 5, b[3] + 4 + o, R.MARMER, 2)
	# twee schietgaten
	for x: int in [186, 250]:
		v.blok(x, 96 + o, x + 4, 116 + o, R.PRUIM, 7)
		if avond: for y in range(97, 115): for i in range(1, 3): v.kleur(x + i, y + o, Palet.LICHT_D)
	# de poort: een dikke boog van lichte stenen, met daarboven het valhek
	var m: float = (M.POORT[0] + M.POORT[1]) * 0.5
	for y in range(130, M.VLOER): for x in range(M.POORT[0] - 11, M.POORT[1] + 11):
		if not M.in_poort(x + 0.5, y + 0.5, 9.0): continue
		if M.in_poort(x + 0.5, y + 0.5):
			v.zet(x, y + o, R.PRUIM, 8)
			continue
		var t := 1
		if y < M.POORT[2]:
			var hoek := fposmod(atan2(x + 0.5 - m, M.POORT[2] - y) * 4.4 + 0.5, 1.0)
			t = 4 if hoek < 0.08 else 1 + int(floori(atan2(x + 0.5 - m, M.POORT[2] - y) * 4.4 + 0.5) % 2 == 0)
		else: t = 4 if posmod(y - int(M.POORT[2]), 12) == 0 else 1 + posmod((y - int(M.POORT[2])) / 12, 2)
		if M.in_poort(x + 0.5, y + 0.5, 1.2): t = 5
		elif not M.in_poort(x + 0.5, y + 0.5, 7.8): t += 2
		v.zet(x, y + o, R.MARMER, t)
	v.vh([[m - 7, 137 + o], [m + 7, 137 + o], [m + 5, 152 + o], [m - 5, 152 + o]], R.MARMER, 1)       # de sluitsteen

static func _in_boog(q: Array, x: float, y: float, groei: float) -> bool:
	var m: float = (q[0] + q[2]) * 0.5
	var r: float = (q[2] - q[0]) * 0.5
	if absf(x - m) > r + groei or y > q[3]: return false
	return y >= q[1] + r or Vector2(x - m, y - q[1] - r).length() <= r + groei

static func _boog(v: Vel, o: int, q: Array, dik: float, rij: Array) -> void:
	for y in range(int(q[1] - dik) - 1, q[3]): for x in range(int(q[0] - dik) - 1, int(q[2] + dik) + 1):
		if _in_boog(q, x + 0.5, y + 0.5, dik): v.zet(x, y + o, rij, 1 + int(x < q[0]) + int(not _in_boog(q, x + 0.5, y + 0.5, dik - 1.0)) * 2)

## Het plein: grote platen die naar de poort lopen, en een baan van kinderkopjes waar de rij staat.
static func _plein(v: Vel, o: int) -> void:
	for y in range(M.VLOER, 360):
		var s := (y + 0.5 - M.VP.y) / (M.VLOER - M.VP.y)
		var diep := 210.0 / s
		for x in 270:
			var wx := (x + 0.5 - M.VP.x) / s
			var rij: Array = R.STOEP
			var t := 1
			# de baan: recht uit de poort, en dan naar links
			var baan := absf(wx - lerpf(-25.0, 13.0, smoothstep(70.0, 205.0, diep)))
			if baan < 25.0:
				rij = R.KLINKER
				var rijnr := floori(diep / 5.2)
				var kx := wx / 7.6 + 0.5 * (rijnr & 1)
				var k := Ruis.heel(floori(kx), rijnr, 5)
				t = 2 + [0, 0, 1, 0, 1, 0][k % 6]
				if fposmod(kx, 1.0) < 0.16 or fposmod(diep / 5.2, 1.0) < 0.2: t += 1
				if baan > 22.4: rij = R.STOEP; t = 1 + int(fposmod(diep / 11.0, 1.0) < 0.1) * 2
			else:
				var tz := diep / 17.0
				var laag := floori(tz)
				var tu := wx / 24.0 + 0.5 * (laag & 1)
				var k := Ruis.heel(floori(tu), laag, 7)
				t = 1 + int(k % 4 == 0) + int(k % 9 == 0)
				if fposmod(tu, 1.0) * 24.0 < 1.0 / s * 1.1 or fposmod(tz, 1.0) * 17.0 < diep / (y - M.VP.y) * 1.1: t += 2
				elif absf(Ruis.vlek(x * 0.9, y * 1.8, 12.0, 3) - 0.5) < 0.012: t += 1
			v.zet(x, y + o, rij, t)
	for x in 270:                                                                     # onder de muur is het donkerder
		if M.in_poort(x, M.VLOER - 1): continue
		for j in 7: v.tint(x, M.VLOER + j + o, 2 if j < 3 else 1)
