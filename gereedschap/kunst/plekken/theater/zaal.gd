# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het theater zelf: de gouden lijst om het toneel, de wand met twee loges, het plafond met de kroonluchter, de toneelvloer, en het tapijt in de zaal. Het licht komt van het toneel.
const Vel := preload("res://plekken/bibliotheek/vel.gd")
const R := preload("res://plekken/bibliotheek/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const VLAK := {"kant": false, "lijn": false}
const ROOM: Array = [Color("#FFF8E2"), Color("#FBEBCB"), Color("#F2D9B2"), Color("#E2C19C"), Color("#CBA58C"), Color("#AE8980"), Color("#8F7076"), Color("#70596A"), Color("#55455A"), Color("#3F3449")]      ## pleisterwerk in lamplicht

static var _beeld: Image = null

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## Hoeveel trappen onder vol licht: het voetlicht en het toneel verlichten de zaal.
static func licht(x: int, y: int) -> float:
	var l := 2.9
	l -= 2.1 * _om(x, y, Vector2(135, 252), Vector2(180, 92))
	l -= 1.1 * _om(x, y, Vector2(135, 40), Vector2(150, 80))
	l += 1.0 * clampf((-10.0 - y) / 110.0, 0.0, 1.0)
	l += 0.8 * clampf((y - 306.0) / 54.0, 0.0, 1.0)
	l -= 1.3 * _om(x, y, Vector2(M.LOGE.x, M.LOGE.y - 8), Vector2(26, 26))
	l -= 1.3 * _om(x, y, Vector2(270 - M.LOGE.x, M.LOGE.y - 8), Vector2(26, 26))
	return maxf(-1.0, l)

## Op het toneel is het licht, en in de hoeken iets minder.
static func toneellicht(x: int, y: int) -> float:
	return 0.35 + 1.0 * clampf((absf(x - 135.0) - 70.0) / 40.0, 0.0, 1.0) + 0.8 * clampf((92.0 - y) / 50.0, 0.0, 1.0) - 0.5 * _om(x, y, Vector2(135, 214), Vector2(90, 40))

static func beeld() -> Image:
	if _beeld == null:
		_beeld = teken().klaar(func(x: int, y: int) -> float:
			var py := y - M.BOVEN
			if x >= M.OPEN[0] and x < M.OPEN[2] and py > M.OPEN[1] and py < M.RAND: return toneellicht(x, py)
			return licht(x, py))
	return _beeld

static func teken() -> Vel:
	var o := M.BOVEN
	var v := Vel.new(270, 360 + o)
	_wand(v, o)
	_plafond(v, o)
	_toneel(v, o)
	_lijst(v, o)
	_loge(v, o, float(M.LOGE.x), 1.0)
	_loge(v, o, 270.0 - M.LOGE.x, -1.0)
	_deur(v, o)
	_affiche(v, o)
	_voorkant(v, o)
	_tapijt(v, o)
	_trapje(v, o)
	return v

# ------------------------------------------------------------------ wand en plafond

static func _wand(v: Vel, o: int) -> void:
	for y in range(-o, M.ZAAL): for x in 270:
		var t := 4
		var u := posmod(x, 12)
		var w := posmod(y + (6 if posmod(floori(x / 12.0), 2) else 0), 12)
		if absi(u - 6) + absi(w - 6) in [3]: t = 3                      # behang met ruitjes
		elif u == 6 and w == 6: t = 2
		if y > 236: t += 1
		v.zet(x, y + o, R.PETROL, t)

## Boven het beeld: een plafond dat op de lucht lijkt, in een gouden ring, met de kroonluchter.
static func _plafond(v: Vel, o: int) -> void:
	var m := Vector2(135, -128)
	for y in range(-o, 8): for x in 270:
		var d := Vector2((x + 0.5 - m.x) / 1.55, y + 0.5 - m.y).length()
		if d > 118.0: continue
		if d > 110.0: v.zet(x, y + o, R.GOUD, 3 if d > 116.0 else 1 if d > 113.5 else 4)
		elif d > 98.0:
			var a := Vector2((x + 0.5 - m.x) / 1.55, y + 0.5 - m.y).angle() * 26.0
			v.zet(x, y + o, ROOM, 3 + int(fposmod(a, 3.0) < 0.5) * 2 - int(d > 107.0))
		elif d > 94.0: v.zet(x, y + o, R.GOUD, 2 if d < 96.0 else 5)
		else:
			var beste := -1.0                                              # geschilderde wolken, roze van onderen
			var hoogte := 0.0
			for w: Array in [[50, -80, 1.0], [216, -76, 1.0], [98, -102, 0.8], [186, -106, 0.9], [20, -106, 0.9], [250, -108, 0.9]]:
				for c: Array in [[-15, 3, 9], [-5, -3, 12], [8, -1, 11], [18, 4, 8]]:
					var f: float = 1.0 - Vector2((x - w[0]) / w[2] - c[0], ((y - w[1]) / w[2] - c[1]) * 1.25).length() / c[2]
					if f > beste and y < w[1] + 7.0 * w[2]: beste = f; hoogte = (y - w[1]) / w[2]
			if beste > 0.0: v.zet(x, y + o, R.ROZE if hoogte > 1.5 else R.PAPIER, 1 if hoogte > 1.5 else 0)
			else: v.zet(x, y + o, R.BLAUW, 1 + int(d > 62.0))
	# de kroonluchter: een ketting, twee ringen met kaarsjes, en druppels van glas
	v.st([[135, 0], [135, -58 + o]], 1.8, R.GOUD, 3)
	for q: Array in [[-54, 15.0, 5], [-40, 27.0, 9]]:
		var y: float = q[0] + o
		v.ov(135, y, q[1], 4.2, R.GOUD, 4)
		v.ov(135, y - 1.4, q[1] - 1.4, 3.0, R.GOUD, 2, VLAK)
		for i in q[2]:
			var a: float = PI * (i + 0.5) / q[2]
			var kx: float = 135.0 - cos(a) * (q[1] - 1.0)
			var ky: float = y + sin(a) * 3.2
			v.blok(kx - 1, ky - 8, kx + 1, ky - 1, R.PAPIER, 1, {"lijn": false})
			v.kleur(int(kx), int(ky) - 10, Color("#FFF3C0")); v.kleur(int(kx) - 1, int(ky) - 9, Color("#FFD27A")); v.kleur(int(kx), int(ky) - 9, Color("#FFEBAA")); v.kleur(int(kx), int(ky) - 11, Color("#FFD27A"))
			for j in 3: v.zet(int(kx), int(ky) + 4 + j * 2, R.BLAUW, 0 if j < 2 else 2)
	v.st([[120, -54 + o], [109, -41 + o]], 1.2, R.GOUD, 4, VLAK)
	v.st([[150, -54 + o], [161, -41 + o]], 1.2, R.GOUD, 4, VLAK)
	v.ov(135, -31 + o, 4.0, 5.0, R.GOUD, 2, {"bol": true})
	v.ov(135, -24 + o, 1.6, 2.4, R.BLAUW, 1, VLAK)

# ------------------------------------------------------------------ de lijst om het toneel

## Hoe ver een punt buiten de opening ligt (onder nul: erin). De hoeken boven zijn rond.
static func _buiten(x: float, y: float) -> float:
	var q: Array = M.OPEN
	var r := 20.0
	var d := Vector2(maxf(q[0] + r - x, x - q[2] + r), q[1] + r - y)
	if d.x > 0.0 and d.y > 0.0: return d.length() - r
	return maxf(d.x, d.y) - r

static func _lijst(v: Vel, o: int) -> void:
	for y in range(16, M.RAND + 2): for x in 270:
		var d := _buiten(x + 0.5, y + 0.5)
		if d < 0.0 or d > 20.0: continue
		var links := x < 135
		var langs := float(y) if d == float(M.OPEN[0]) - x - 0.5 or absf(x - 135.0) > 99.0 else float(x)
		if d < 1.6: v.zet(x, y + o, R.GOUD, 6)
		elif d < 6.0:                                                  # een gedraaid koord van goud
			var k := posmod(floori(langs + (d * 1.4 if links else -d * 1.4)), 7)
			v.zet(x, y + o, R.GOUD, [1, 2, 3, 3, 4, 5, 2][k] + int(d > 5.0) + int(d < 2.4))
		elif d < 7.4: v.zet(x, y + o, R.NOOT, 6)
		elif d < 16.0:                                                 # pleisterwerk met rozetten
			var k := Vector2(d - 11.7, fposmod(langs + 3.0, 18.0) - 9.0)
			var t := 2
			if k.length() < 2.0: v.zet(x, y + o, R.GOUD, 2); continue
			elif k.length() < 4.0: t = 1 if k.y < 0.0 else 4
			elif absf(k.y) > 8.0: t = 3
			if d < 8.6: t += 1
			if d > 15.0: t += 2
			v.zet(x, y + o, ROOM, t)
		elif d < 19.0: v.zet(x, y + o, R.GOUD, 2 if d < 17.2 else 4)
		else: v.zet(x, y + o, R.GOUD, 7)
	# een schaduw op het doek, onder de lijst; en een gouden zon bovenaan
	for i in 15:
		var a := PI + PI * (i + 0.5) / 15.0
		v.vh([[135 + cos(a - 0.07) * 13, 34 + sin(a - 0.07) * 11 + o], [135 + cos(a) * (28 if i % 2 == 0 else 22), 34 + sin(a) * (22 if i % 2 == 0 else 17) + o], [135 + cos(a + 0.07) * 13, 34 + sin(a + 0.07) * 11 + o]], R.GOUD, 2 if i > 7 else 4)
	v._vorm(Rect2(118, 20 + o, 34, 18), func(q: Vector2) -> bool: return q.y < 36 + o and Vector2((q.x - 135) / 15.0, (q.y - 35 - o) / 14.0).length() < 1.0, R.GOUD, 2, {"bol": true})
	for q: Array in [[-6, -7], [5, -7]]:                                 # de zon heeft haar ogen dicht
		for d: Vector2i in [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 0)]: v.zet(135 + q[0] + d.x, 35 + q[1] + d.y + o, R.GOUD, 7)
	for d: Vector2i in [Vector2i(-3, -3), Vector2i(-2, -2), Vector2i(-1, -2), Vector2i(0, -2), Vector2i(1, -2), Vector2i(2, -3)]: v.zet(135 + d.x, 35 + d.y + o, R.GOUD, 7)
	v.blok(104, 35 + o, 166, 39 + o, R.GOUD, 3, {"rond": 2.0})

## Een loge: een balkonnetje van pleister met goud, een rood gordijntje, en een lampje.
static func _loge(v: Vel, o: int, x: float, kant: float) -> void:
	var y := float(M.LOGE.y) + o
	v._vorm(Rect2(x - 18, y - 46, 36, 48), func(q: Vector2) -> bool: return q.y < y and (q.y > y - 30 and absf(q.x - x) < 15.5 or Vector2((q.x - x) / 15.5, (q.y - y + 30) / 15.0).length() < 1.0), R.GOUD, 3, {})
	v._vorm(Rect2(x - 15, y - 44, 30, 46), func(q: Vector2) -> bool: return q.y < y and (q.y > y - 29 and absf(q.x - x) < 13.0 or Vector2((q.x - x) / 13.0, (q.y - y + 29) / 12.6).length() < 1.0), R.PRUIM, func(_x: int, py: int) -> int: return 6 if py > y - 22 else 7, VLAK)
	for s: float in [-1.0, 1.0]:                                        # de gordijntjes
		v.vh([[x + s * 13, y - 34], [x + s * 4, y - 41], [x + s * 5, y - 30], [x + s * 9, y - 20], [x + s * 9.5, y], [x + s * 13, y]], R.ROOD, func(px: int, _y: int) -> int: return 4 + int(posmod(px, 3) == 0) * 2)
	v.ov(x - kant * 1.0, y - 28, 2.6, 2.6, R.GOUD, 0, VLAK)
	v.blok(x - kant * 1.0 - 0.6, y - 41, x - kant * 1.0 + 0.6, y - 30, R.GOUD, 4, VLAK)
	# de borstwering, bol
	v.vh([[x - 18, y - 4], [x + 18, y - 4], [x + 19, y + 6], [x + 14, y + 18], [x + 5, y + 25], [x - 5, y + 25], [x - 14, y + 18], [x - 19, y + 6]], ROOM, func(px: int, py: int) -> int:
		var u := absf(px + 0.5 - x) / 18.0
		return 2 + int(u > 0.55) + int(u > 0.8) + int(py > y + 16))
	v.blok(x - 19, y - 7, x + 19, y - 2, R.ROOD, 3, {"rond": 2.0})
	v.st([[x - 15, y + 4], [x - 8, y + 9], [x, y + 11], [x + 8, y + 9], [x + 15, y + 4]], 2.2, R.GOUD, 2)
	v.ov(x, y + 10, 3.0, 3.0, R.GOUD, 1, {"bol": true})
	v.ov(x, y + 26, 3.4, 3.0, R.GOUD, 3, {"bol": true})

## De deur naar de gang, links onder de loge, met een patrijspoort.
static func _deur(v: Vel, o: int) -> void:
	v.blok(0, 190 + o, 31, M.ZAAL + o, R.GOUD, 4, {"lijn": true})
	v.blok(0, 193 + o, 28, M.ZAAL + o, R.NOOT, func(x: int, y: int) -> int: return 3 + int(Ruis.punt(x, floori(y / 11.0), 5) < 0.2) + int(x == 1) * 2, {})
	v.blok(4, 226 + o, 25, 252 + o, R.NOOT, 4, {})
	v.ov(14.5, 210 + o, 8.0, 8.0, R.GOUD, 3, {})
	v.ov(14.5, 210 + o, 6.0, 6.0, R.GOUD, 1, VLAK)
	v.st([[10, 213 + o], [17, 206 + o]], 1.2, R.PAPIER, 0, {"op": true, "kant": false, "lijn": false})
	v.blok(23, 218 + o, 26, 228 + o, R.GOUD, 2, {"rond": 1.0})

## Een leeg affiche in een gouden lijstje, rechts onder de loge.
static func _affiche(v: Vel, o: int) -> void:
	var q: Array = M.AFFICHE
	v.blok(q[0] - 3, q[1] - 3 + o, q[2] + 3, q[3] + 3 + o, R.GOUD, 3, {"rond": 1.0})
	v.blok(q[0] - 1, q[1] - 1 + o, q[2] + 1, q[3] + 1 + o, R.NOOT, 6, VLAK)
	v.blok(q[0], q[1] + o, q[2], q[3] + o, R.PAPIER, 1, VLAK)

# ------------------------------------------------------------------ toneel, voorkant en zaal

## De toneelvloer van planken, en erachter de donkere achterwand met touwen.
static func _toneel(v: Vel, o: int) -> void:
	var q: Array = M.OPEN
	for y in range(q[1] - 2, M.RAND + 2): for x in range(q[0] - 2, q[2] + 2):
		if y < M.ACHTER:
			v.zet(x, y + o, R.PRUIM, 7 + int(posmod(x, 22) in [0, 1]) - int(posmod(x, 22) == 1))
			continue
		var s := y + 0.5 - M.VP.y
		var u := (x + 0.5 - M.VP.x) * 9.0 / s + 50.0
		var iu := floori(u)
		var t := 2 + int(Ruis.punt(iu, 1, 9) < 0.35) - int(Ruis.punt(iu, 1, 9) > 0.85)
		if (u - iu) * s / 9.0 < 1.0: t += 2
		elif Ruis.punt(floori(x / 5.0), y, 3) < 0.10: t += 1
		if y < M.ACHTER + 4: t += 2
		v.zet(x, y + o, R.HOUT, t)

## De voorkant van het toneel: een houten rand, panelen met goud.
static func _voorkant(v: Vel, o: int) -> void:
	for y in range(M.RAND, M.ZAAL): for x in range(0, 270):
		if x < 31: continue
		var j := y - M.RAND
		if j < 3: v.zet(x, y + o, R.HOUT, [0, 2, 5][j]); continue
		if j == 3: v.zet(x, y + o, R.NOOT, 7); continue
		var u := posmod(x - 31, 34)
		var t := 2
		if j == 4 or j > 17: t = 4
		if u in [0, 33] : t = 4
		if u > 3 and u < 30 and j > 6 and j < 16:
			if u in [4, 29] or j in [7, 15]: v.zet(x, y + o, R.GOUD, 3 if j == 7 or u == 29 else 5); continue
			t = 3
		v.zet(x, y + o, ROOM, t)

## Petrolblauw tapijt met gouden ruitjes, die naar voren groter worden.
static func _tapijt(v: Vel, o: int) -> void:
	for y in range(M.ZAAL, 360): for x in 270:
		var t := 4 + int(Ruis.punt(floori(x / 3.0), y, 4) < 0.05)
		if y < M.ZAAL + 4: t += 2 if y < M.ZAAL + 2 else 1
		v.zet(x, y + o, R.PETROL, t)
	for iw in range(10, 20):
		var s := 2600.0 / iw
		var y := M.VP.y + s
		if y > 372.0 or y < M.ZAAL + 2: continue
		for iu in range(-10, 11):
			if posmod(iu + iw, 2) != 0: continue
			var m := Vector2i(roundi(M.VP.x + iu * s / 8.4), roundi(y))
			var r := 2 + int(s > 200.0)
			for j in range(-r - 1, r + 2): for i in range(-r * 2, r * 2 + 1):
				var d := absf(i) * 0.72 + absf(j)
				if d <= r: v.zet(m.x + i, m.y + j + o, R.GOUD, 3 + int(j > 0))
				elif d <= r + 1.2: v.zet(m.x + i, m.y + j + o, R.PETROL, 6)

## Drie treden naar het toneel.
static func _trapje(v: Vel, o: int) -> void:
	for i in 3:
		var y: float = M.RAND + 2 + i * 7.0 + o
		var b := i * 2.0
		v.vh([[M.TRAPJE[0] - b, y], [M.TRAPJE[1] + b, y], [M.TRAPJE[1] + b + 1.5, y + 3.4], [M.TRAPJE[0] - b - 1.5, y + 3.4]], R.HOUT, 1)
		v.blok(M.TRAPJE[0] - b - 1.5, y + 3, M.TRAPJE[1] + b + 1.5, y + 8, R.HOUT, 4)
	for x in range(M.TRAPJE[0] - 8, M.TRAPJE[1] + 6): for j in 3: v.tint(x, M.RAND + 24 + j + o, 1)
