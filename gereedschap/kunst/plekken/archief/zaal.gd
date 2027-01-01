# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het archief zelf: de wand van laden, de boog met de gang erachter, de schildpad van koper, de visgraatvloer met de loper, en het licht.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## Zonder de baan zon: voor wat rustig moet blijven.
static func stil(x: int, y: int) -> float:
	var l := 2.1
	l += 1.5 * clampf((60.0 - y) / 170.0, 0.0, 1.0)
	l -= 0.5 * _om(x, y, Vector2(236, 236), Vector2(92, 84))                            # bij het bureau
	l -= 0.9 * _om(x, y, Vector2(135, 250), Vector2(70, 46))                            # licht uit de gang
	l -= 0.9 * _om(x, y, Vector2(135, 40), Vector2(90, 60))
	l += 0.9 * clampf((y - 318.0) / 60.0, 0.0, 1.0)
	l += 0.5 * clampf((30.0 - x) / 60.0, 0.0, 1.0)
	return l

static func licht(x: int, y: int) -> float: return maxf(-0.6, stil(x, y) - 1.7 * baan(x + 0.5, y + 0.5))

## Zon door een hoog raam dat je niet ziet: twee banen van rechtsboven naar linksonder, over de linkerkast en de vloer.
static func baan(x: float, y: float) -> float:
	var k := x + (y + 60.0) * 0.62 if y < M.VLOER else x + (M.VLOER + 60.0) * 0.62 + (y - M.VLOER) * 1.5
	var a := 0.0
	for q: Array in [[226.0, 17.0], [262.0, 9.0]]: a = maxf(a, clampf((q[1] - absf(k - q[0])) * 0.5, 0.0, 1.0))
	return a * clampf((322.0 - y) / 90.0, 0.0, 1.0)

# ------------------------------------------------------------------ tekenen

static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_wand(v, M.BOVEN)
	_gang(v, M.BOVEN)
	_boog(v, M.BOVEN)
	_schild(v, M.BOVEN)
	_rail(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	_schaduwen(v, M.BOVEN)
	return v

## Een kleine lade: [rij, toon] op plek (i, j) van een vakje van 14 bij 9. Sommige staan op een kier, en uit een paar steekt een kaartje.
static func _klein(i: int, j: int, h: int) -> Array:
	if i == 0 or j == 0: return [R.NOOT, 7]
	var open := h % 23 == 0
	if open and j <= 2 and i > 2 and i < 11: return [R.PAPIER, 2 + int(i % 3 == 0)]
	if i >= 4 and i <= 9 and j >= 3 and j <= 5: return [R.PAPIER, 3 + int(h % 5 == 0) + int(j == 5)] if i > 4 and i < 9 and j < 6 and j > 2 else [R.GOUD, 4]
	if j == 7 and (i == 6 or i == 7): return [R.GOUD, 2 + int(i == 6)]
	var t: int = 4 + [0, 0, 1, 0, 0, -1, 1][h % 7]
	if j == 1 or i == 13: t -= 1
	elif j == 8 or i == 1: t += 1
	if open: t -= 1
	return [R.HOUT, t]

static func _wand(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in 270:
			var q := [R.NOOT, 5]
			var in_kast := x < M.KAST[0][1] or x >= M.KAST[1][0]
			var kx := x if x < 100 else x - M.KAST[1][0]
			if in_kast:
				if y >= M.VLOER - 7:                                                     # de plint
					q = [R.NOOT, 3 if y == M.VLOER - 7 else 6 if y == M.VLOER - 1 else 5]
				elif y >= M.RAND[0] and y < M.RAND[1]: q = [R.NOOT, [2, 1, 3, 4, 4, 6, 7][y - M.RAND[0]]]
				elif y >= M.RAND[1]:                                                     # de grote laden
					q = grote_lade(posmod(kx, 28), posmod(y - M.RAND[1], M.GROOT), Ruis.heel(kx / 28 + (9 if x > 100 else 0), (y - M.RAND[1]) / M.GROOT, 5))
				else:
					var w: int = M.RAND[0] - 1 - y
					var vak := posmod(w, 58)                                              # om de zes rijen laden een lijst
					if vak >= 54: q = [R.NOOT, [6, 4, 2, 3][vak - 54]]
					else:
						var laag := w / 58 * 6 + vak / 9
						q = _klein(posmod(kx, 14), 8 - vak % 9, Ruis.heel(kx / 14 + (11 if x > 100 else 0), laag, 7))
						if vak > 50: q[1] += 1
			else:
				var j: int = M.VLOER - 1 - y
				var s: Array = M.STIJL[0] if x < 135 else M.STIJL[1]
				if x < s[0] or x >= s[1]:                                                # boven de boog: panelen van hout
					var vak := posmod(j, 58)
					var bx := x - int(M.BOOG[0])
					var t := 4 + int(Ruis.punt(x / 9, y, 6) < 0.14)
					var rand := mini(mini(posmod(bx, 38), 37 - posmod(bx, 38)), mini(posmod(j + 20, 58), 57 - posmod(j + 20, 58)))
					if rand < 3: t = [6, 3, 5][rand]
					q = [R.NOOT, t]
					if vak < 0: q[1] += 1
				else:                                                                    # de stijlen, gegroefd, met een voet en een ring
					var u := x - int(s[0])
					var t: int = [6, 3, 2, 5, 3, 3, 5, 3, 3, 5, 3, 4, 6][u]
					if j < 12: t = 2 if j == 11 else 6 if j == 0 or j == 10 else 4 + int(u == 0)
					q = [R.NOOT, t]
					if j in [100, 101, 102]: q = [R.GOUD, [5, 2, 3][j - 100] + int(u < 3)]
					elif j > 102 and j < 108: q = [R.NOOT, [6, 4, 3, 2, 1][j - 103]]
			v.zet(x, y + o, q[0], q[1])
	for s: Array in M.STIJL: for y in range(-o, M.VLOER): v.tint(s[0] - 1, y + o, 1); v.tint(s[0] - 2, y + o, 1)

## Een grote lade op plek (i, j) van een vak van 28 bij 18: met een plaatje en een koperen greep.
static func grote_lade(i: int, j: int, h: int) -> Array:
	if i == 0 or j == 0: return [R.NOOT, 7]
	if i >= 8 and i <= 19 and j >= 4 and j <= 8: return [R.GOUD, 4] if i in [8, 19] or j in [4, 8] else [R.PAPIER, 2 + int(h % 4 == 0) + int(j == 5)]
	if j == 11 and i >= 10 and i <= 17: return [R.GOUD, 2 + int(i < 12)]
	if j == 12 and (i == 10 or i == 17): return [R.GOUD, 3]
	if j == 13 and i >= 11 and i <= 16: return [R.HOUT, 6]
	var t := 4 + int(h % 3 == 0) + int(Ruis.punt(i / 6, j + h % 50, 3) < 0.15)
	if j == 1 or i == 27: t -= 2
	elif j == 17 or i == 1: t += 1
	elif j == 2 or i == 26 or j == 16 or i == 2: t += 1
	return [R.HOUT, t]

## Hoeveel keer verder dan de voorkant je door de boog tegen iets aan kijkt (1 tot EIND), en waar op de doorsnede: [t, plek]
const EIND := 4.6
static func _in_gang(q: Vector2) -> bool:
	var half: float = (M.BOOG[1] - M.BOOG[0]) * 0.5
	var spring: float = M.BOOG[2] - M.VP.y
	if absf(q.x) > half or q.y > M.VLOER - M.VP.y: return false
	return q.y >= spring or Vector2(q.x, q.y - spring).length() <= half

static func _raak(p: Vector2) -> float:
	if _in_gang(p * EIND): return EIND
	var a := 1.0
	var z := EIND
	for _k in 14:
		var m := (a + z) * 0.5
		if _in_gang(p * m): a = m
		else: z = m
	return a

static func _gang(v: Vel, o: int) -> void:
	var half: float = (M.BOOG[1] - M.BOOG[0]) * 0.5
	var spring: float = M.BOOG[2] - M.VP.y
	for y in range(int(M.BOOG[2] - half) - 1, M.VLOER): for x in range(int(M.BOOG[0]), int(M.BOOG[1])):
		var p := Vector2(x + 0.5, y + 0.5) - M.VP
		if not _in_gang(p): continue
		var t := _raak(p)
		var q := p * t
		var diep := (t - 1.0) * 22.0                                                 # zoveel laden ver
		var donker := int((t - 1.0) * 1.0)
		if t >= EIND - 0.01:                                                         # het eind: een rond raam, en daaronder een deurtje
			var d := Vector2(q.x, q.y + 54.0).length()
			if d < 27.0: v.kleur(x, y + o, Color("#FFF6D2") if d < 21.0 else Color("#F3D9A0"))
			else: v.zet(x, y + o, R.HOUT, 2 + int(d < 34.0) * -1)
			continue
		if q.y > M.VLOER - M.VP.y - 0.6:                                             # de vloer, met de loper
			var loper := absf(q.x) < 15.0
			v.zet(x, y + o, R.PETROL if loper else R.NOOT, (4 if absf(q.x) < 12.5 else 2) if loper else 4 + int(fposmod(diep * 0.5, 1.0) < 0.3))
			continue
		if q.y < spring:                                                            # het gewelf: zeskanten, zoals op een schild
			var hoek := atan2(q.x, -(q.y - spring)) * 6.0
			var rijnr := floori(diep / 5.0)
			var fx := fposmod(hoek * 0.62 + 0.5 * (rijnr & 1), 1.0)
			var fz := fposmod(diep / 5.0, 1.0)
			v.zet(x, y + o, R.NOOT, 4 + int(fx < 0.12 or fz < 0.16) * 2 + donker / 2)
			continue
		var kolom := diep / 2.6
		var fk := fposmod(kolom, 1.0)
		var fr := fposmod(q.y / 9.0, 1.0)
		if fposmod(diep, 16.0) < 1.6: v.zet(x, y + o, R.NOOT, 3 + donker / 2)                 # een stijl
		elif absf(q.y + 21.0) < 2.5: v.zet(x, y + o, R.NOOT, 2 + donker / 2)
		elif fr < 0.13 or fk < 0.12: v.zet(x, y + o, R.NOOT, 6)
		elif fk > 0.32 and fk < 0.72 and fr > 0.3 and fr < 0.62: v.zet(x, y + o, R.PAPIER, 3 + donker)
		else: v.zet(x, y + o, R.HOUT, 4 + Ruis.heel(floori(kolom), floori(q.y / 9.0), 4) % 2 + donker / 2 + int(p.x > 0.0))
	# drie lampen aan het gewelf, steeds kleiner
	for t: float in [3.3, 2.15, 1.45]:
		var s := 1.0 / t
		var m := M.VP + Vector2(0.0, -56.0) * s
		for y in range(int(m.y - 22.0 * s), int(m.y - 4.0 * s)): v.zet(int(m.x), y + o, R.NOOT, 7)
		for y in range(int(m.y - 30 * s), int(m.y + 60 * s)): for x in range(int(m.x - 34 * s), int(m.x + 34 * s)):
			if not _in_gang(Vector2(x + 0.5, y + 0.5) - M.VP): continue
			var d := Vector2((x + 0.5 - m.x) / (30.0 * s), (y + 0.5 - m.y - 8.0 * s) / (36.0 * s)).length()
			if d < 1.0 and y > m.y - 6.0 * s: v.tint(x, y + o, -1 if d > 0.55 else -2)
		v.vh([[m.x - 2.5 * s, m.y - 6.0 * s + o], [m.x + 2.5 * s, m.y - 6.0 * s + o], [m.x + 9.0 * s, m.y + o], [m.x - 9.0 * s, m.y + o]], R.PETROL, 3, {"lijn": false})
		for x in range(int(m.x - 7.0 * s), int(m.x + 7.0 * s) + 1): for j in maxi(1, int(2.4 * s)): v.kleur(x, int(m.y) + j + o, Color("#FFF1BE"))

## De omlijsting van de boog: blokken hout, met een sluitsteen.
static func _boog(v: Vel, o: int) -> void:
	var half: float = (M.BOOG[1] - M.BOOG[0]) * 0.5
	var m := Vector2(135.0, M.BOOG[2])
	for y in range(80, int(M.BOOG[2])): for x in range(84, 186):
		var d := Vector2(x + 0.5, y + 0.5) - m
		var r := d.length() - half
		if r < 0.0 or r > 8.0: continue
		var hoek := fposmod(atan2(d.x, -d.y) * 5.0 + 0.5, 1.0)
		v.zet(x, y + o, R.HOUT, 6 if r < 1.0 or r > 7.0 else 5 if hoek < 0.07 else 2 if r > 5.8 else 3 + int(d.x < 0.0))
	v.vh([[129, 86 + o], [141, 86 + o], [139, 97 + o], [131, 97 + o]], R.GOUD, 3)
	for y in range(int(M.BOOG[2]) - int(half), M.VLOER):                                 # de schaduw van de boog, aan de binnenkant links
		for x in range(97, 101): if _in_gang(Vector2(x + 0.5, y + 0.5) - M.VP): v.tint(x, y + o, 1 + int(x < 99))

## Het ronde schild boven het bord; de koperen schildpad die erop ligt is los (los.gd).
static func _schild(v: Vel, o: int) -> void:
	var m := Vector2(M.SCHILD) + Vector2(0, o)
	v.ov(m.x, m.y, 20, 20, R.NOOT, 3)
	v.ov(m.x, m.y, 17.6, 17.6, R.NOOT, 5)
	v.ov(m.x, m.y, 16.6, 16.6, R.PETROL, 5, {"kant": false, "lijn": false})

## De koperen rail waar de ladder aan hangt, van links naar rechts langs de hele wand.
static func _rail(v: Vel, o: int) -> void:
	for x in 270:
		for j in 3: v.zet(x, M.RAIL + j + o, R.GOUD, [2, 3, 5][j])
		v.tint(x, M.RAIL + 3 + o, 2); v.tint(x, M.RAIL + 4 + o, 1)
	for x in range(13, 270, 54): v.blok(x - 2, M.RAIL - 3 + o, x + 2, M.RAIL + 4 + o, R.GOUD, 4)

## Hoe ver (x, y) van de dichtstbijzijnde rand van een honingraat met zijde r ligt.
static func zeskant(x: float, y: float, r: float) -> float:
	var q := Vector2(x / (r * sqrt(3.0)), y / (r * 3.0))
	var a := (Vector2(fposmod(q.x + 0.5, 1.0) - 0.5, fposmod(q.y + 0.5, 1.0) - 0.5)) * Vector2(r * sqrt(3.0), r * 3.0)
	var b := (Vector2(fposmod(q.x, 1.0) - 0.5, fposmod(q.y, 1.0) - 0.5)) * Vector2(r * sqrt(3.0), r * 3.0)
	var d := a if a.length_squared() < b.length_squared() else b
	d = d.abs()
	return r * sqrt(3.0) * 0.5 - maxf(d.x, d.x * 0.5 + d.y * sqrt(3.0) * 0.5)

## Visgraat van eikenhout, met een loper die uit de gang komt.
static func _vloer(v: Vel, o: int) -> void:
	for y in range(M.VLOER, 360):
		var s := (y + 0.5 - M.VP.y) / (M.VLOER - M.VP.y)
		var diep := 150.0 / s
		for x in 270:
			var wx := (x + 0.5 - M.VP.x) / s
			var rij: Array = R.HOUT
			var t := 4
			var a := (wx + diep) * 0.7071 / 2.7 + 400.0
			var b := (wx - diep) * 0.7071 / 2.7 + 400.0
			var i := floori(a)
			var j := floori(b)
			var k := posmod(i - j, 8)
			var nr := 0
			var naad := false
			if k < 4:
				nr = Ruis.heel(i - k, j, 3)
				naad = b - j < 0.24 or k == 0 and a - i < 0.20
				t = 4
			else:
				var l := posmod(j - i - 1, 8)
				nr = Ruis.heel(i, j - l, 9)
				naad = a - i < 0.24 or l == 0 and b - j < 0.20
				t = 5
			t += [0, 0, 1, 0, -1, 0][nr % 6]
			if y < 262: t = 4 + int(t > 4 and y > 246)                                   # in de verte is het patroon te fijn om te tekenen
			if naad and y > 250: t += 2 if y > 272 else 1
			var g := absf(wx)
			if g < 17.5 and y < 352:                                                     # de loper
				rij = R.PETROL
				t = 4
				if g > 16.4: rij = R.GOUD; t = 4
				elif g > 13.6: t = 5
				elif g > 12.8: rij = R.GOUD; t = 3
				else:
					var h := zeskant(wx, diep - 46.0, 6.3)
					if h < 0.55 / maxf(0.9, s * 0.55): t = 3
					elif h > 4.2: rij = R.GOUD if h > 4.9 else R.PETROL; t = 4 if h > 4.9 else 3
				if (x + y * 2) % 5 == 0: t += 1
			elif g < 17.5 and y < 356 and x % 2 == 0: rij = R.PAPIER; t = 3
			v.zet(x, y + o, rij, t)

static func _schaduwen(v: Vel, o: int) -> void:
	for x in 270:
		if x >= M.BOOG[0] and x < M.BOOG[1]: continue
		for y in range(M.VLOER, M.VLOER + 8): v.tint(x, y + o, 2 if y < M.VLOER + 3 else 1)
	for q: Array in [[M.BUREAU.x - 6, M.BUREAU.y - 2, 60, 8], [M.STOEL.x - 4, M.STOEL.y - 1, 18, 5], [M.DOZEN.x + 2, M.DOZEN.y - 2, 30, 6]]:
		for y in range(q[1] - q[3], q[1] + q[3] + 1): for x in range(q[0] - q[2], q[0] + q[2] + 1):
			var af := Vector2((x + 0.5 - q[0]) / float(q[2]), (y + 0.5 - q[1]) / float(q[3])).length()
			if af < 1.0: v.tint(x, y + o, 1 if af > 0.74 else 2)
