# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het eethuisje van binnen, recht van voren: een perzikkleurige wand met het brede raam, links in de zijwand de glazen deur, een geblokte vloer, en de toog met zijn krukken (die zijn los: er staat iemand achter).
const Doek := preload("res://plekken/nachttrein/doek.gd")
const R := preload("res://plekken/nachttrein/rijen.gd")
const M := preload("maten.gd")
const Buiten := preload("buiten.gd")
const Ruis := preload("res://kern/ruis.gd")

const ZEE: Array = [Color("#E6F3EA"), Color("#CFE6DC"), Color("#B4D3CB"), Color("#98BCB8"), Color("#7EA2A4"), Color("#678790"), Color("#546E7B"), Color("#445766"), Color("#364453"), Color("#2A3341")]       ## de donkere tegels: petrol, maar zacht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
static func _om(x: float, y: float, mx: float, my: float, rx: float, ry: float) -> float: return _val(Vector2((x - mx) / rx, (y - my) / ry).length())

static func licht(x: int, y: int) -> float:
	var l := 1.15
	if y < M.VLOER:
		l += 0.9 * clampf((30.0 - y) / 90.0, 0.0, 1.0) + 0.5 * clampf((x - 196.0) / 74.0, 0.0, 1.0)
		l -= 0.7 * _om(x, y, 123, 92, 110, 80)
	else:
		l += 0.9 * clampf((y - 300.0) / 60.0, 0.0, 1.0) - 1.5 * zon(x, y)
		l -= 0.5 * _om(x, y, 234, 236, 60, 34)
	l -= 0.9 * _om(x, y, 234, 172, 58, 70)
	return l
static func stil(x: int, y: int) -> float: return minf(1.2, licht(x, y) + 1.5 * (zon(x, y) if y >= M.VLOER else 0.0))

## De zon door het raam, op de vloer voor de toog: drie vakken, schuin naar rechts. En een streep door de deur.
static func zon(x: float, y: float) -> float:
	var s := (y - M.VP.y) / (M.VLOER - M.VP.y)
	if s <= 1.0: return 0.0
	var u := M.VP.x + (x - M.VP.x) / s - (s - 1.0) * 44.0
	var rij := M.VLOER - (s - 1.0) * 190.0
	if rij < 116.0 and Buiten.in_ruit(int(u), int(rij)): return 1.0
	# de deur: een smalle strook, van de drempel naar binnen
	var w := (x - 34.0) * 0.30 + 226.0
	if x < 150.0 and y > w and y < w + 9.0 + (34.0 + 0.16 * (150.0 - x)) * clampf((150.0 - x) / 150.0, 0.0, 1.0) * 0.9: return 1.0
	return 0.0

static func teken() -> Doek:
	var d := Doek.new(0, -M.BOVEN, 270, 360 + M.BOVEN)
	for y in range(-M.BOVEN, 360):
		for x in 270:
			var sz := (M.VP.x - x - 0.5) / (M.VP.x - M.HOEK)
			var sv := (y + 0.5 - M.VP.y) / (M.VLOER - M.VP.y)
			var sp := (M.VP.y - y - 0.5) / (M.VP.y - M.PLAFOND)
			if maxf(sz, maxf(sv, sp)) <= 1.0: _wand(d, x, y)
			elif sz >= sv and sz >= sp: _zijwand(d, x, y, sz)
			elif sv > 1.0: _vloer(d, x, y, sv)
			else: _plafond(d, x, y, sp)
	_raam(d)
	_deur(d)
	_lijstjes(d)
	# het bord hangt aan twee stangen
	for x: int in [78, 154]: d.blok(x - 1, M.PLAFOND, x + 1, 8, R.CHROOM, 2.4, {})
	# de stang van de ventilator, tot aan het plafond
	d.blok(M.WAAIER.x - 1.5, M.PLAFOND - 12, M.WAAIER.x + 1.5, 12, R.CHROOM, 2.6, {})
	d.ov(M.WAAIER.x, M.PLAFOND - 10, 7, 3, R.CHROOM, 2.0, {})
	for y in range(M.PLAFOND, M.VLOER): for i in 5: d.tint(M.HOEK + i, y, 1.0 - i * 0.2)
	for x in range(M.HOEK, 270): for i in 7: d.tint(x, M.VLOER + i, 1.7 - i * 0.24)
	return d

static func _wand(d: Doek, x: int, y: int) -> void:
	if y < M.PLAFOND + 6: d.zet(x, y, R.PAPIER, [3.2, 1.2, 1.8, 2.8, 1.4, 3.6][y - M.PLAFOND]); return
	if y < 142:
		# brede verticale banen, twee tinten perzik, en een sierrand
		var t := 1.5 + (0.55 if posmod(x + 4, 24) < 12 else 0.0)
		if y in [-18, -14]: d.zet(x, y, R.WIJN, 2.6); return
		if y > -18 and y < -14: d.zet(x, y, R.PAPIER if posmod(x, 8) < 4 else R.PETROL, 2.2); return
		d.zet(x, y, R.PERZIK, t + (0.4 if Ruis.punt(x / 3, y / 3, 3) < 0.06 else 0.0))
	elif y < 147: d.zet(x, y, R.WIJN, [1.4, 2.2, 2.8, 3.4, 4.8][y - 142])
	else:
		# tegels tot aan de vloer: roomwit, met een rij petrol ertussen
		var rij := floori((y - 147) / 11.0)
		var fx := posmod(x, 11)
		var fy := posmod(y - 147, 11)
		var k: Array = R.PETROL if rij == 1 and posmod(floori(x / 11.0), 2) == 0 else R.PAPIER
		d.zet(x, y, k, (3.9 if k == R.PAPIER else 4.4) if fx == 0 or fy == 0 else ((1.5 if k == R.PAPIER else 2.6) + (-0.6 if fx == 10 or fy == 1 else 0.0) + 0.3 * (Ruis.heel(x / 11, rij, 4) % 2)))
		if y >= 207: d.zet(x, y, R.WIJN, 2.4 if y == 207 else 4.0)

static func _zijwand(d: Doek, x: int, y: int, s: float) -> void:
	var v := M.VP.y + (y + 0.5 - M.VP.y) / s
	var a := (1.0 - 1.0 / s) * 300.0
	if v < M.PLAFOND + 6: d.zet(x, y, R.PAPIER, [3.6, 1.8, 2.4, 3.2, 2.0, 4.0][clampi(int(v) - M.PLAFOND, 0, 5)]); return
	if v > 207.0: d.zet(x, y, R.WIJN, 4.0)
	elif v >= 142.0 and v < 147.0: d.zet(x, y, R.WIJN, 3.0)
	elif v >= 147.0: d.zet(x, y, R.PAPIER, 4.2 if fposmod(v - 147.0, 11.0) < 0.9 or fposmod(a, 11.0) < 0.9 else 2.2)
	elif v < -14.0 and v > -18.0: d.zet(x, y, R.WIJN, 2.8)
	else: d.zet(x, y, R.PERZIK, 2.0 + (0.45 if fposmod(a, 24.0) < 12.0 else 0.0))

static func _plafond(d: Doek, x: int, y: int, s: float) -> void:
	var u := (x + 0.5 - M.VP.x) / s
	var a := (1.0 - 1.0 / s) * 190.0
	var vak_ := Vector2(fposmod(u, 30.0) - 15.0, fposmod(a, 26.0) - 13.0)
	var rand := minf(15.0 - absf(vak_.x), 13.0 - absf(vak_.y))
	d.zet(x, y, R.PAPIER, 3.4 if rand < 0.9 else (1.4 if rand < 2.4 else (2.6 if absf(rand - 5.0) < 0.6 else 1.9)))

static func _vloer(d: Doek, x: int, y: int, s: float) -> void:
	var u := (x + 0.5 - M.VP.x) / s / 21.0 + 20.5
	var a := (1.0 - 1.0 / s) * 11.6
	var fu := fposmod(u, 1.0)
	var fa := fposmod(a, 1.0)
	var licht_ := posmod(floori(u) + floori(a), 2) == 0
	var t := 1.5 if licht_ else 1.5
	if minf(fu, 1.0 - fu) * 21.0 * s < 0.7 or fa < 0.05: t += 0.8
	var vlek := Ruis.wolk(u * 30.0 + floori(a) * 17.0, a * 40.0, 16.0, 5)
	if vlek > 0.66: t += 0.35
	d.zet(x, y, R.PAPIER if licht_ else ZEE, t)

# ------------------------------------------------------------------ het raam en de deur

static func _raam(d: Doek) -> void:
	var g := M.RAAM
	d.blok(g.position.x - 7, g.position.y - 7, g.end.x + 7, g.end.y + 7, R.CHROOM, 2.4, {"rond": 11.0})
	d.blok(g.position.x - 4, g.position.y - 4, g.end.x + 4, g.end.y + 4, R.WIJN, 2.8, {"rond": 9.0, "lijn": 1.0})
	d.blok(g.position.x - 1, g.position.y - 1, g.end.x + 1, g.end.y + 1, R.CHROOM, 3.4, {"rond": 7.0, "lijn": 1.0})
	for y in range(g.position.y, g.end.y):
		for x in range(g.position.x, g.end.x):
			if Buiten.in_ruit(x, y): d.kleur(x, y, Buiten.kleur(x, y))
			elif Doek.in_blok(Vector2(x + 0.5, y + 0.5), g.position.x, g.position.y, g.end.x, g.end.y, 6.0):
				for s: int in M.STIJLEN: if x >= s - 1 and x < s + 2: d.zet(x, y, R.CHROOM, [4.0, 2.0, 1.2][x - s + 1])
	# de schittering op het glas
	for y in range(g.position.y, g.end.y): for x in range(g.position.x, g.end.x):
		if Buiten.in_ruit(x, y) and posmod(x + y, 74) in [3, 4, 5, 6, 11, 12] and y < g.end.y - 30: d.kleur(x, y, Buiten.kleur(x, y).lerp(Color.WHITE, 0.22))
	d.blok(g.position.x - 10, g.end.y + 6, g.end.x + 10, g.end.y + 11, R.CHROOM, 1.6, {"rond": 1.0})
	# een kopje van neon in de bovenhoek
	var n := Color("#FF7F9C")
	for q: Array in [[[176, 60], [176, 69], [179, 72], [186, 72], [189, 69], [189, 60], [176, 60]], [[189, 62], [193, 63], [193, 67], [189, 68]]]:
		for i in q.size() - 1:
			var a := Vector2(q[i][0], q[i][1])
			var b := Vector2(q[i + 1][0], q[i + 1][1])
			for j in int(a.distance_to(b)) + 1:
				var p := a.lerp(b, j / maxf(1.0, a.distance_to(b)))
				if Buiten.in_ruit(int(p.x), int(p.y)): d.kleur(int(p.x), int(p.y), n)
	for x in [179, 183, 187]: for j in 4: d.kleur(x + (j % 2), 57 - j, Color("#5FC9C0"))

## Een punt van de linker zijwand: s = hoe ver naar voren, v = de rij op de achterwand.
static func wandpunt(s: float, v: float) -> Array: return [M.VP.x - (M.VP.x - M.HOEK) * s, M.VP.y + (v - M.VP.y) * s]

static func _deur(d: Doek) -> void:
	deurblad(d)

static func deurblad(d: Doek) -> void:
	var a := 1.06
	var b := 1.375
	d.vh([wandpunt(b + 0.02, 84), wandpunt(a - 0.02, 84), wandpunt(a - 0.02, 214), wandpunt(b + 0.02, 214)], R.CHROOM, 2.6, {})
	d.vh([wandpunt(b, 88), wandpunt(a, 88), wandpunt(a, 213), wandpunt(b, 213)], R.WIJN, 2.6, {})
	var g := [wandpunt(b - 0.045, 97), wandpunt(a + 0.045, 97), wandpunt(a + 0.045, 190), wandpunt(b - 0.045, 190)]
	d.vh(g, R.CHROOM, 2.0, {})
	var ruit := PackedVector2Array(g.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	for y in range(90, 220):
		for x in range(0, 36):
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), ruit): continue
			if not Geometry2D.is_point_in_polygon(Vector2(x + 2.0, y + 0.5), ruit) or not Geometry2D.is_point_in_polygon(Vector2(x - 1.0, y + 0.5), ruit): continue
			var s := (M.VP.x - x - 0.5) / (M.VP.x - M.HOEK)
			var v := M.VP.y + (y + 0.5 - M.VP.y) / s
			var k: Color = Buiten.LUCHT[clampi(int((v - 84.0) / 7.0) + 2, 2, 6)] if v < 132.0 else (Color("#EFCB77") if v < 146.0 else (Color("#C9B9A4") if Ruis.punt(x, y, 3) < 0.8 else Color("#B9A894")))
			if v > 128.0 and v < 133.0: k = Color("#8FAE62")
			d.kleur(x, y, k.lerp(Color.WHITE, 0.25 if posmod(x * 2 + y, 40) < 7 else 0.05))
	# de duwstang
	var p := wandpunt(b - 0.06, 154)
	var q2 := wandpunt(a + 0.06, 154)
	d.st([p, q2], 3.0, R.CHROOM, 1.4, {})

## Drie foto's in een lijstje aan de wand, boven de jukebox: een vis, een berg, en een kampeerwagentje.
static func _lijstjes(d: Doek) -> void:
	for q: Array in [[206, 56, 22, 18, 0], [234, 52, 26, 22, 1], [208, 80, 24, 18, 2], [238, 80, 20, 20, 3]]:
		d.blok(q[0], q[1], q[0] + q[2], q[1] + q[3], [R.HOUT, R.GOUD, R.PETROL, R.WIJN][q[4]], 3.0, {})
		d.blok(q[0] + 2, q[1] + 2, q[0] + q[2] - 2, q[1] + q[3] - 2, R.PAPIER, 1.0, {"kant": 0.0, "lijn": 1.0})
		var c := Vector2(q[0] + q[2] * 0.5, q[1] + q[3] * 0.5)
		match q[4]:
			0:
				d.ov(c.x - 1, c.y, 5.0, 2.8, R.BLAUW, 2.6, {})
				d.vh([[c.x + 3, c.y], [c.x + 7, c.y - 3], [c.x + 7, c.y + 3]], R.BLAUW, 3.0, {})
			1:
				d.vh([[c.x - 9, c.y + 7], [c.x - 1, c.y - 5], [c.x + 3, c.y + 1], [c.x + 5, c.y - 2], [c.x + 9, c.y + 7]], R.GRIJS, 3.0, {})
				d.vh([[c.x - 3, c.y - 2], [c.x - 1, c.y - 5], [c.x + 1, c.y - 2]], R.PAPIER, 0.0, {"kant": 0.0, "lijn": 0.0})
				d.ov(c.x + 6, c.y - 5, 2.0, 2.0, R.GOUD, 1.4, {"kant": 0.0, "lijn": 0.0})
			2:
				d.blok(c.x - 7, c.y - 4, c.x + 6, c.y + 3, R.GROEN, 2.4, {"rond": 3.0})
				d.blok(c.x - 4, c.y - 2, c.x - 1, c.y + 1, R.GOUD, 1.0, {"kant": 0.0, "lijn": 0.0})
				for s: int in [-4, 3]: d.ov(c.x + s, c.y + 4, 1.8, 1.8, R.HOUT, 6.0, {"kant": 0.0, "lijn": 0.0})
			3:
				d.ov(c.x, c.y + 1, 5.0, 5.0, R.VACHT, 2.4, {"bol": true})
				for s: float in [-4.0, 4.0]: d.ov(c.x + s, c.y - 4, 2.2, 2.2, R.VACHT, 2.6, {})
				for s: int in [-2, 2]: d.zet(int(c.x) + s, int(c.y), R.HOUT, 8.0)
				d.zet(int(c.x), int(c.y) + 2, R.HOUT, 7.0)
