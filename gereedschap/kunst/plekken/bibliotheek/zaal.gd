# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De binnenkant van de boom: kasten van levend hout die met de stam zijn meegegroeid, de gaanderij met twee deurtjes, het ronde raam, de deur naar buiten, de glijbaan en de vloer van jaarringen.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

static var _beeld: Image = null

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## De baan zon van het ronde raam naar de lessenaar, 0 tot 1.
static func baan(x: float, y: float) -> float:
	var t := (y - M.RAAM.y) / (M.LESSENAAR.y - M.RAAM.y)
	if t < 0.0 or t > 1.06: return 0.0
	var af := absf(x - lerpf(M.RAAM.x, M.LESSENAAR.x - 6.0, t))
	return clampf((lerpf(13.0, 32.0, t) - af) * 0.34, 0.0, 1.0) * lerpf(1.0, 0.72, t)

static func licht(x: int, y: int) -> float:
	var l := 2.5
	l += clampf((70.0 - y) / 120.0, 0.0, 1.5) * 1.5
	l += 1.0 * clampf((64.0 - x) / 70.0, 0.0, 1.0) + 0.5 * clampf((x - 236.0) / 34.0, 0.0, 1.0)
	l -= 1.7 * _om(x, y, M.RAAM, Vector2(70, 62))
	l -= 1.3 * _om(x, y, Vector2(108, 214), Vector2(54, 54))
	l -= 1.5 * _om(x, y, Vector2(138, 284), Vector2(138, 66))
	l -= 1.95 * baan(x + 0.5, y + 0.5) * (1.0 if y < 236 else clampf(1.0 - (y - 236.0) / 40.0, 0.0, 1.0))
	l += 1.1 * clampf((y - 328.0) / 44.0, 0.0, 1.0)
	return maxf(-1.0, l)

# ------------------------------------------------------------------ de kasten

const STAPPEN := 58.0
const RUGGEN: Array = [R.PETROL, R.ROOD, R.KAFT, R.GROEN, R.BLAUW, R.GOUD, R.PRUIM, R.NOOT, R.LILA, R.POT, R.PETROL, R.KAFT, R.ROOD, R.BLAUW, R.PAPIER]
static var _boeken := {}

static func _plank(b: int, j: int, u: float) -> float:
	return 12.0 + 30.0 * j + (Ruis.punt(b, 5, 3) - 0.5) * 15.0 + (Ruis.punt(b, j, 8) - 0.5) * 4.0 + (u - 0.5) * (Ruis.punt(b, j, 9) - 0.5) * 9.0 - 1.6 * sin(PI * u)

static func _stijl(k: int, y: float) -> Vector2:            # [midden, halve breedte] van stijl k op hoogte y
	return Vector2((k - 4) * STAPPEN + 29.0 + 4.6 * sin(y * 0.017 + k * 1.9) + 2.2 * sin(y * 0.047 + k * 2.7), 4.0 + 9.0 * exp(-y / 15.0) + 1.3 * sin(y * 0.05 + k * 4.1) + 0.8)

## De boeken op een plank: [van, tot, hoog, rij, toon, soort]; soort 1 = met bandjes, 2 = een stapel die ligt, 3 = scheef.
static func _rij_boeken(b: int, j: int) -> Array:
	var sl := b * 100 + j
	if _boeken.has(sl): return _boeken[sl]
	var uit := []
	var x := 5.0
	var i := 0
	while x < STAPPEN - 7.0:
		var q := Ruis.punt(b * 31 + i, j, 21)
		var w := 4.0 + 5.0 * Ruis.punt(b * 31 + i, j, 22)
		if q < 0.11: x += 5.0 + 10.0 * Ruis.punt(b * 31 + i, j, 23)
		elif q < 0.20:
			w = 15.0 + 5.0 * Ruis.punt(i, j, 24)
			uit.append([x, x + w, 5.0 * (2 + Ruis.heel(b + i, j, 25) % 3), RUGGEN[Ruis.heel(b * 7 + i, j, 26) % RUGGEN.size()], 3, 2, Ruis.heel(b * 3 + i, j, 27)])
			x += w
		else:
			# een paar van dezelfde reeks naast elkaar geeft rust
			var reeks := 1 + (Ruis.heel(b * 31 + i, j, 28) % 4 if Ruis.punt(b * 31 + i, j, 29) < 0.45 else 0)
			var rij: Array = RUGGEN[Ruis.heel(b * 7 + i, j, 26) % RUGGEN.size()]
			var hoog := 15.0 + 9.0 * Ruis.punt(b * 31 + i, j, 30)
			var toon := 3 + Ruis.heel(b + i, j, 31) % 2
			var soort := 1 if Ruis.punt(b * 31 + i, j, 32) < 0.5 else 0
			for _k in reeks:
				if x + w > STAPPEN - 3.0: break
				uit.append([x, x + w, hoog, rij, toon, soort, 0])
				x += w
		i += 1
	_boeken[sl] = uit
	return uit

## De rij waar de boeken van plank `j` op staan, op kolom x.
static func plankrij(x: int, j: int) -> float:
	var q := M.kolom(x + 0.5)
	var k := floori((q.z - 29.0) / STAPPEN) + 4
	var s0 := _stijl(k, 30.0 * j + 14.0)
	var s1 := _stijl(k + 1, 30.0 * j + 14.0)
	return M.rij(q.y, _plank(k, j, clampf((q.z - s0.x) / (s1.x - s0.x), 0.0, 1.0)) + 3.8)

static func _wand(v: Vel, o: int) -> void:
	var nr := PackedInt32Array()
	nr.resize(271 * (360 + o))
	nr.fill(-1)
	for x in 271:
		var q := M.kolom(x + 0.5)
		for y in range(-o, mini(360, ceili(M.rij(q.y, 0.0)))):
			var hoog := M.H - (y + 0.5 - M.OY) / q.y
			var k := floori((q.z - 29.0) / STAPPEN) + 4            # de stijl links van hier
			var s0 := _stijl(k, hoog)
			var s1 := _stijl(k + 1, hoog)
			if q.z < s0.x - s0.y:                                    # een stijl slingert: dan hoort dit nog bij de kast ernaast
				k -= 1
				s1 = s0
				s0 = _stijl(k, hoog)
			elif q.z > s1.x + s1.y:
				k += 1
				s0 = s1
				s1 = _stijl(k + 1, hoog)
			var rij: Array = R.SCHORS
			var t := 5
			var id_ := 0
			var in0 := q.z - s0.x
			var in1 := s1.x - q.z
			if in0 < s0.y or in1 < s1.y:                            # levend hout, met lange vezels
				var m := in0 / s0.y if in0 < s0.y else -in1 / s1.y
				id_ = 1
				t = 4 if m < -0.45 else 2 if m > 0.3 else 3
				var vezel := Ruis.vlek(q.z * 1.6 + 2.0 * sin(hoog * 0.06) + 400.0, hoog * 0.13, 2.0, 7 + k)
				if vezel > 0.72: t += 1
				elif vezel < 0.22: t -= 1
			else:
				var u := in0 / maxf(1.0, s1.x - s0.x)
				var j := floori((hoog - 12.0) / 30.0)
				var laag := _plank(k, j, u)
				if hoog < laag: j -= 1; laag = _plank(k, j, u)
				elif hoog >= _plank(k, j + 1, u): j += 1; laag = _plank(k, j, u)
				var h := hoog - laag
				if j < 0:                                           # onder de onderste plank: de wortels en het donker
					id_ = 2
					rij = R.NOOT
					t = 7
				elif h < 3.8:
					id_ = 3
					t = 2 if h > 2.6 else 4
					if Ruis.vlek(q.z * 0.5 + 300.0, hoog * 1.4, 4.0, 3) > 0.7: t += 1
				else:
					rij = R.PRUIM
					t = 7 if h < 20.0 else 8
					id_ = 4
					h -= 3.8
					var p := q.z - ((k - 4) * STAPPEN + 29.0)
					for bk: Array in _rij_boeken(k, j):
						if p < bk[0] or p >= bk[1] or h > bk[2]: continue
						var f: float = (p - bk[0]) / (bk[1] - bk[0])
						rij = bk[3]
						t = bk[4]
						id_ = 10 + int(bk[0] * 7.0) + j * 1000 + k * 100000
						if bk[5] == 2:                              # een liggend stapeltje
							var n := floori(h / 5.0)
							rij = RUGGEN[(int(bk[6]) + n * 5) % RUGGEN.size()]
							id_ += n + 1
							if f > 0.9 or f < 0.07: t += 1
							if fposmod(h, 5.0) > 3.9: t -= 1
						else:
							if f < 0.2: t += 1
							elif f > 0.62 and f < 0.86: t -= 1
							var g: float = h / bk[2]
							if bk[5] == 1 and (absf(g - 0.80) < 0.05 or absf(g - 0.22) < 0.05): rij = R.GOUD if bk[3] != R.GOUD and bk[3] != R.PAPIER else R.ROOD; t = 3 + int(f < 0.2)
							if h > bk[2] - 1.4: t -= 1
						if h < 1.6: t += 1
						break
			if x < 270: v.zet(x, y + o, rij, t + (1 if rij != R.SCHORS else 0))
			nr[(y + o) * 271 + x] = id_
	# een donker lijntje tussen alles wat verschilt
	for y in 360 + o: for x in 270:
		var i := y * 271 + x
		if nr[i] < 0: continue
		if nr[i] != nr[i + 1] and nr[i] >= 3: v.tint(x, y, 2)
		elif y + 1 < 360 + o and nr[i + 271] >= 0 and nr[i] != nr[i + 271] and nr[i] in [3, 4] and nr[i + 271] in [3, 4]: v.tint(x, y, 1)
		if nr[i] == 4 and y > 0 and nr[i - 271] == 3: v.tint(x, y, 1)

## Jonge twijgjes die uit de stijlen groeien: de kast leeft nog.
static func twijg(v: Vel, x: float, y: float, kant: float, groot := 1.0, toon := 3) -> void:
	v.slinger([[x, y], [x + kant * 5 * groot, y - 4 * groot], [x + kant * 10 * groot, y - 5 * groot]], 1.4, R.SCHORS, 4)
	for q: Array in [[4, -3, 6, -10], [7, -5, 13, -11], [10, -5, 17, -3], [5, -3, 9, 3]]:
		v.blad(x + kant * q[0] * groot, y + q[1] * groot, x + kant * q[2] * groot, y + q[3] * groot, 2.1 * groot, 0.6, R.BLAD, toon)

# ------------------------------------------------------------------ gaanderij, raam en deuren

static func _deurtje(v: Vel, x0: float, x1: float, voet: float, hoog: float, rij: Array) -> void:
	var r := (x1 - x0) / 2.0
	var vorm := func(g: float) -> Callable: return func(q: Vector2) -> bool:
		if q.x < x0 - g or q.x > x1 + g or q.y > voet: return false
		var top := voet - hoog + r
		return q.y > top or Vector2((q.x - (x0 + x1) / 2.0) / (r + g), (q.y - top) / (r + g)).length() <= 1.0
	v._vorm(Rect2(x0 - 3, voet - hoog - 3, x1 - x0 + 6, hoog + 4), vorm.call(2.6), R.SCHORS, 2, {})
	v._vorm(Rect2(x0, voet - hoog, x1 - x0, hoog + 1), vorm.call(0.0), rij, func(x: int, _y: int) -> int: return 4 if posmod(x - int(x0), 4) else 6, {})
	v.ov(x0 + (x1 - x0) * 0.76, voet - hoog * 0.42, 1.3, 1.3, R.GOUD, 1, {"kant": false})

static func _gaanderij(v: Vel, o: int, hoog: float, kier: Array) -> void:
	for x in 270:
		var q := M.kolom(x + 0.5)
		var g := M.kolom(x + 0.5, M.RG)
		if not kier.is_empty() and g.x > kier[0] and g.x < kier[1]: continue
		var onder := M.rij(g.y, hoog - 7.0)
		var wand := M.rij(q.y, hoog - 7.0)
		for y in range(roundi(onder), roundi(wand)): v.zet(x, y + o, R.SCHORS, 5 if posmod(roundi(g.x * 2.0), 9) else 6)        # de onderkant
		for y in range(roundi(M.rij(g.y, hoog)), roundi(onder)):
			var t := 3
			if y == roundi(M.rij(g.y, hoog)): t = 1
			elif y == roundi(onder) - 1: t = 5
			elif Ruis.punt(floori(x / 5.0), y, 14) < 0.2: t = 4
			v.zet(x, y + o, R.SCHORS, t)
		for y in range(roundi(wand), roundi(wand) + 7): v.tint(x, y + o, 2 if y < roundi(wand) + 3 else 1)                       # schaduw op de kast eronder
	# de leuning: spijltjes van takken, met een dikke tak erop
	for i in range(-16, 17):
		var a := i * 5.6
		if not kier.is_empty() and a > kier[0] - 1.0 and a < kier[1] + 1.0: continue
		var p := M.proj(a, M.RG, hoog)
		var t := M.proj(a + 1.6 * sin(i * 2.3), M.RG, hoog + 27.0)
		if p.x < -4 or p.x > 274: continue
		v.st([[p.x, p.y + o], [(p.x + t.x) / 2.0 + sin(i * 1.7), (p.y + t.y) / 2.0 + o], [t.x, t.y + o]], 1.7, R.SCHORS, 3, {"kant": false})
	for x in 270:
		var g := M.kolom(x + 0.5, M.RG)
		if not kier.is_empty() and g.x > kier[0] and g.x < kier[1]: continue
		var y := roundi(M.rij(g.y, hoog + 27.0) + 0.8 * sin(x * 0.19))
		for j in 4: v.zet(x, y + j - 1 + o, R.SCHORS, [1, 2, 3, 5][j])

static func _raam(v: Vel, o: int) -> void:
	var m := M.RAAM
	v.ov(m.x, m.y + o, 19.5, 23.0, R.SCHORS, func(x: int, y: int) -> int: return 2 + int(Ruis.vlek(x * 0.8, y * 0.8, 3.0, 4) > 0.62), {})
	v.ov(m.x, m.y + o, 15.5, 19.0, R.SCHORS, 5, {"kant": false, "lijn": false})
	var lucht := [Color("#BFE2F4"), Color("#D3ECF2"), Color("#E9F3E4"), Color("#FBF3D6"), Color("#FFF0C0")]
	for y in range(int(m.y) - 20, int(m.y) + 20):
		for x in range(int(m.x) - 17, int(m.x) + 17):
			if Vector2((x + 0.5 - m.x) / 14.2, (y + 0.5 - m.y) / 17.8).length() > 1.0: continue
			var k: Color = lucht[clampi(int((y - m.y + 18) / 7.2 + 0.5 * sin(x * 0.4)), 0, 4)]
			var loof := Ruis.wolk(x * 1.3 + 50, y * 1.3 + 50, 7.0, 12)
			if loof > 0.50 and (y < m.y - 4 + 7 * sin(x * 0.23) or x > m.x + 6): k = Color("#B9D98A") if loof > 0.60 else Color("#D6EBA4")
			v.kleur(x, y + o, k)
	v.blok(m.x - 1.2, m.y - 18 + o, m.x + 1.2, m.y + 18 + o, R.SCHORS, 3, {"kant": false, "lijn": false})
	v.blok(m.x - 14, m.y - 1.2 + o, m.x + 14, m.y + 1.2 + o, R.SCHORS, 3, {"kant": false, "lijn": false})

## Wat je door de deur ziet: de zon tussen de stammen, een paadje.
static func bos(x: float, y: float, top: float, voet: float) -> Color:
	var g := (y - top) / (voet - top)
	if g > 0.76: return Color("#F6E3B4") if absf(x - 6.0 * (1.0 - g) - 13.0) < 2.0 + (g - 0.76) * 22.0 else Color("#A9D37F") if Ruis.punt(int(x), int(y), 3) > 0.2 else Color("#C3E291")
	for s: Array in [[3.5, 1.6, Color("#9C8468")], [20.0, 2.2, Color("#8A7260")], [11.0, 0.9, Color("#C8BE94")], [16.0, 0.7, Color("#D2CBA0")]]:
		if absf(x - s[0] + sin(y * 0.1) * 0.4) < s[1]: return s[2]
	var l := Ruis.wolk(x * 1.1 + 30, y * 1.1 + 30, 6.0, 5) + (0.34 - g) * 0.9
	return Color("#8FC274") if l > 0.66 else Color("#B5D888") if l > 0.50 else Color("#DDEBA8") if l > 0.36 else Color("#FDF4CE")

static func _deur(v: Vel, o: int) -> void:
	var q: Array = M.DEUR
	var voet := M.vloerrij((q[0] + q[2]) / 2.0) + 1.0
	var r: float = (q[2] - q[0]) / 2.0
	var mid: float = (q[0] + q[2]) / 2.0
	var in_ := func(p: Vector2, g: float) -> bool:
		if absf(p.x - mid) > r + g or p.y > voet + o: return false
		var t: float = q[1] + o + r * 1.1
		return p.y > t or Vector2((p.x - mid) / (r + g), (p.y - t) / (r * 1.1 + g)).length() <= 1.0
	v._vorm(Rect2(q[0] - 7, q[1] - 7 + o, r * 2 + 14, voet - q[1] + 8), func(p: Vector2) -> bool: return in_.call(p, 6.0 + 1.1 * sin(p.y * 0.3)), R.SCHORS, func(x: int, y: int) -> int: return 2 + int(Ruis.vlek(x * 1.4, y * 0.4, 3.0, 6) > 0.62), {})
	v._vorm(Rect2(q[0] - 2, q[1] - 2 + o, r * 2 + 4, voet - q[1] + 3), func(p: Vector2) -> bool: return in_.call(p, 1.6), R.SCHORS, 5, {"kant": false, "lijn": false})
	for y in range(q[1], int(voet) + 1): for x in range(q[0], q[2]): if in_.call(Vector2(x + 0.5, y + 0.5 + o), 0.0): v.kleur(x, y + o, bos(x - q[0], y, q[1], voet))
	# de deur zelf staat open, tegen de kast aan
	v.vh([[q[2] + 5, q[1] + 13 + o], [q[2] + 13, q[1] + 2 + o], [q[2] + 17, q[1] + 6 + o], [q[2] + 17, voet + 5 + o], [q[2] + 5, voet + o]], R.GROEN, func(x: int, y: int) -> int: return 6 if posmod(x - int(q[2]), 4) == 0 else 5)
	for yy: float in [q[1] + 20.0, voet - 9.0]: v.blok(q[2] + 5, yy + o, q[2] + 15, yy + 2 + o, R.IJZER, 5, {"lijn": false})
	v.ov(q[2] + 14.5, (q[1] + voet) / 2.0 + 5 + o, 1.4, 1.4, R.GOUD, 1, {"kant": false})

# ------------------------------------------------------------------ vloer

static func _vloer(v: Vel, o: int) -> void:
	for y in range(216, 360):
		for x in 270:
			if y < floori(M.vloerrij(x)): continue
			var s := (y + 0.5 - M.OY) / M.H
			var wx := (x + 0.5 - M.OX) / s
			var wz := M.D / s - M.D
			var a := atan2(wx, wz)
			var r := Vector2(wx, wz).length() + 3.4 * sin(a * 3.0 + 0.6) + 2.0 * sin(a * 7.0 + 2.0) + 2.2 * (Ruis.vlek(wx + 300, wz + 300, 17.0, 3) - 0.5)
			var n := floori(r / 9.4)
			var f := r / 9.4 - n
			var t := 2 + int(Ruis.punt(n, 1, 44) < 0.34)
			if f < 0.17: t += 1
			elif f > 0.86 and Ruis.punt(n, 4, 44) < 0.5: t -= 1
			for b: Array in [[0.4, 18.0, 88.0], [1.9, 30.0, 140.0], [-2.3, 22.0, 120.0], [3.0, 40.0, 150.0], [-0.9, 60.0, 148.0]]:          # barsten van het midden naar de rand
				var da := wrapf(a - b[0] - 0.05 * sin(r * 0.13), -PI, PI)
				if absf(da) * r < 0.35 + (r - b[1]) * 0.008 and r > b[1] and r < b[2]: t += 2
			var kant := M.R - Vector2(wx, wz).length()
			if kant < 13.0 and wz > -40.0: t += 1 if kant > 6.0 else 2
			v.zet(x, y + o, R.RING, t)

static func schaduw(v: Vel, o: int, x: float, y: float, rx: float, ry: float, toon := 2) -> void:
	for yy in range(int(y - ry), int(y + ry) + 1): for xx in range(int(x - rx), int(x + rx) + 1):
		var af := Vector2((xx + 0.5 - x) / rx, (yy + 0.5 - y) / ry).length()
		if af < 1.0 and yy >= M.vloerrij(xx): v.tint(xx, yy + o, toon if af < 0.72 else toon - 1)

# ------------------------------------------------------------------ de glijbaan naar het luik

static func _glijbaan(v: Vel, o: int) -> void:
	# twee poten van krom hout
	for q: Array in [[158, 168, 155, 231], [192, 182, 196, 236]]: v.slinger([[q[0], q[1] + o], [(q[0] + q[2]) / 2.0 + 2, (q[1] + q[3]) / 2.0 + o], [q[2], q[3] + o]], 3.2, R.SCHORS, 4)
	v.vh([[146, 158 + o], [151, 153 + o], [212, 175 + o], [212, 185 + o], [206, 186 + o]], R.SCHORS, func(x: int, y: int) -> int: return 2 + int(Ruis.punt(floori((x + y * 3) / 8.0), y - x / 3, 8) < 0.2))
	v.vh([[149, 158 + o], [152, 156 + o], [211, 178 + o], [207, 182 + o]], R.SCHORS, 1, {"kant": false, "lijn": false})
	v.st([[146, 159 + o], [207, 185 + o]], 3.0, R.SCHORS, 3)

## Het hele beeld, met de rijen erboven; een keer uitgerekend, want plek.gd heeft het twee keer nodig.
static func beeld() -> Image:
	if _beeld == null: _beeld = teken().klaar(func(x: int, y: int) -> float: return licht(x, y - M.BOVEN))
	return _beeld

static func teken() -> Vel:
	var o := M.BOVEN
	var v := Vel.new(270, 360 + o)
	_wand(v, o)
	_raam(v, o)
	_deurtje(v, 11, 27, 60 + o, 36, R.BLAUW)
	_deurtje(v, 137, 156, 72 + o, 31, R.ROOD)
	_gaanderij(v, o, 402.0, [])
	_gaanderij(v, o, M.GAANDERIJ, M.KIER)
	_deur(v, o)
	_vloer(v, o)
	# het licht van de deur ligt op de vloer
	for y in range(226, 262): for x in range(70, 130):
		var t := (y - 226) / 36.0
		if x > 97 - t * 34 and x < 121 - t * 16 and y >= M.vloerrij(x): v.tint(x, y + o, -1)
	_glijbaan(v, o)
	for q: Array in [[78, 205, 1.0, 1.0], [128, 142, -1.0, 0.8], [176, 128, 1.0, 1.0], [200, 110, -1.0, 0.7], [23, 168, -1.0, 1.1], [255, 133, 1.0, 1.0], [30, 104, 1.0, 1.0], [170, 20, 1.0, 1.0], [100, 24, -1.0, 1.0], [243, 90, -1.0, 0.9], [60, 20, 1.0, 1.0], [74, -12, 1.0, 1.0], [190, -32, -1.0, 1.1], [150, -104, 1.0, 1.0]]: twijg(v, q[0], q[1] + o, q[2], q[3])
	schaduw(v, o, 60, 262, 38, 9, 2)
	schaduw(v, o, M.LESSENAAR.x - 7, M.LESSENAAR.y + 1, 22, 5)
	schaduw(v, o, M.STOEL.x - 8, M.STOEL.y - 1, 42, 8)
	schaduw(v, o, M.STRONK.x - 5, M.STRONK.y - 1, 17, 5)
	schaduw(v, o, M.KAT.x - 3, M.KAT.y - 2, 36, 8)
	return v
