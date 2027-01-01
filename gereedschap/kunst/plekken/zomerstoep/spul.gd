# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat los is op de zomerstoep: de tegel die Punt is, de ijskar, het krijt, de brievenbus, de brief, het gordijn, het dekbed en de kat.
## Alles komt als plaat terug met zijn hoek op de pixel van het beeld (dx, dy zijn beeldpixels; plek.gd trekt er het voetpunt af).
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Palet := preload("res://kern/palet.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Hal := preload("res://plekken/torenhal/spul.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")
const Gevels := preload("gevels.gd")

static func _nul(_x: int, _y: int) -> float: return 0.0
static func _af(d: Doek, omlijnen := true, hoe := 0.58) -> Art.Plaat:
	var img := d.klaar(_nul)
	return Hal.snij(Hal.rand(img, hoe) if omlijnen else img)
static func _vlak(d: Doek, p: Array, rij: Array, toon, lijn := 1.8) -> void: Hal._vlak(d, p, rij, toon, lijn)

# ------------------------------------------------------------------ Punt is een tegel

## 0 hij kijkt, 1 hij zegt au, 2 hij lacht. Hij heeft zijn stekels langs de rand, en zijn sjaal nog om.
## 3: de steen barst, hij is half egel en half tegel. 4: nog niet gevonden, een gewone tegel waar het eind van een sjaal onderuit steekt.
static func tegelpunt(k: int) -> Art.Plaat:
	if k == 4: return _sjaaleind()
	var half := k == 3
	if half: k = 0
	var d := Doek.new()
	var op: float = [3.0, 7.0, 4.0][k] + (3.0 if half else 0.0)
	var q := func(u: float, w: float) -> Vector2: return M.op(M.PUNT.x, M.PUNT.y, u, w) - Vector2(0, op)
	if k > 0 or half:                                            # hij komt even los van de stoep: daaronder is het donker
		var g := func(u: float, w: float) -> Vector2: return M.op(M.PUNT.x, M.PUNT.y, u, w)
		_vlak(d, [g.call(0.02, 0.1), g.call(0.98, 0.1), g.call(0.98, 1.0), g.call(0.02, 1.0)], R.TEGEL, 6.0, 0.0)
	# stekels langs de achterkant en opzij
	for i in 15:
		var f := i / 14.0
		var b: Vector2 = q.call(f, 0.02)
		var h := (5.5 + 2.0 * sin(PI * f) + (1.5 if i % 2 else 0.0)) * (1.9 if half else 1.0)
		_vlak(d, [b + Vector2(-3.4, 3.0), b + Vector2(3.4, 3.0), b + Vector2((f - 0.5) * 9.0, -h)], R.STEKEL, 0.8 if i % 2 else 1.6, 1.0)
	for s: int in [0, 1]:
		for i in 6:
			var b: Vector2 = q.call(float(s), 0.10 + i * 0.13)
			var kant := 1.0 if s else -1.0
			_vlak(d, [b + Vector2(-kant * 3.0, -3.0), b + Vector2(-kant * 3.0, 3.0), b + Vector2(kant * (5.0 - i * 0.3) * (1.8 if half else 1.0), -2.4)], R.STEKEL, (0.8 if s else 2.2) + (i % 2) * 0.6, 1.0)
	# de dikte van de tegel, en de tegel zelf: dezelfde steen als de rest, maar warmer
	var v0: Vector2 = q.call(0.0, 1.0)
	var v1: Vector2 = q.call(1.0, 1.0)
	_vlak(d, [v0, v1, v1 + Vector2(-1, 5), v0 + Vector2(1, 5)], R.STEKEL, 1.4, 1.2)
	const LICHT := [Color("#FFF6E4"), Color("#FCE9D1"), Color("#F3DFC6"), Color("#E6CDB4"), Color("#D0B5A4"), Color("#B3978F")]
	_vlak(d, [q.call(0.0, 0.0), q.call(1.0, 0.0), v1, v0], LICHT, func(x: int, y: int) -> float: return 1.0 + (0.6 if Ruis.vlek(x, y, 8.0, 3) > 0.66 else 0.0) + (0.9 if x < v0.x + 11 else 0.0), 1.4)
	if half:                                                      # barsten in de steen, en twee pootjes over de rand
		for b: Array in [[[0.02, 0.50], [0.10, 0.60], [0.08, 0.72], [0.17, 0.80]], [[0.98, 0.42], [0.91, 0.52], [0.94, 0.64], [0.86, 0.74]], [[0.30, 0.98], [0.33, 0.84], [0.29, 0.76]], [[0.72, 0.98], [0.69, 0.86], [0.73, 0.74]]]:
			for i in b.size() - 1: d.streep(q.call(b[i][0], b[i][1]), q.call(b[i + 1][0], b[i + 1][1]), 1.6, R.STEKEL, 3.0, 0.0)
	# zijn kuif: een bruine rand met punten, zoals op zijn voorhoofd
	var kuif: Array = [q.call(0.02, 0.0), q.call(0.98, 0.0), q.call(0.97, 0.30)]
	for i in 9: kuif.append(q.call(0.90 - i * 0.10, 0.40 if i % 2 else 0.17 + 0.05 * absf(i - 4) / 4.0))
	kuif.append(q.call(0.03, 0.30))
	_vlak(d, kuif, R.STEKEL, func(x: int, y: int) -> float: return 2.0 - (0.8 if posmod(x + y, 7) < 2 else 0.0), 0.8)
	for u: float in [0.11, 0.89]:                                # twee ronde oortjes
		var o: Vector2 = q.call(u, 0.06)
		d.ovaal(o.x, o.y - 1.0, 5.6, 5.0, R.STEKEL, 1.6 if u > 0.5 else 2.2, 1.6)
		d.ovaal(o.x, o.y - 0.4, 3.1, 2.8, [Color("#F4B9AE"), Color("#E29E95")], 0.0, 1.0)
	# het gezicht
	var m: Vector2 = q.call(0.5, 0.52)
	var donker := [Color("#4F3D37")]
	for s: float in [-1.0, 1.0]:
		var o := m + Vector2(s * 12.5, -1.5)
		if k == 0:
			d.ovaal(o.x, o.y, 4.6, 5.2, donker, 0.0, 0.0)
			d.blok(roundi(o.x), roundi(o.y) - 4, roundi(o.x) + 3, roundi(o.y) - 1, R.WIT, 0.0)
			d.blok(roundi(o.x) - 3, roundi(o.y) + 1, roundi(o.x) - 1, roundi(o.y) + 3, R.WIT, 0.0)
		elif k == 1:                                                  # dichtgeknepen: > <
			d.streep(o + Vector2(s * 4.0, -4.0), o + Vector2(-s * 3.5, 0.2), 2.0, donker, 0.0, 0.0)
			d.streep(o + Vector2(s * 4.0, 4.0), o + Vector2(-s * 3.5, -0.2), 2.0, donker, 0.0, 0.0)
		else:                                                         # blij dicht: ^ ^
			d.streep(o + Vector2(-4.4, 2.0), o + Vector2(0, -2.6), 2.0, donker, 0.0, 0.0)
			d.streep(o + Vector2(0, -2.6), o + Vector2(4.4, 2.0), 2.0, donker, 0.0, 0.0)
		d.ovaal(m.x + s * 20.0, m.y + 4.6, 3.8, 2.3, [Color("#F2A9A6")], 0.0, 0.0)
	d.ovaal(m.x, m.y + 1.6, 3.8, 2.9, [Color("#8A6A5E"), Color("#6E5148"), Color("#56403A")], 1.0, 1.0)
	d.zet(roundi(m.x), roundi(m.y), [Color("#B49486")], 0.0)
	match k:
		0: for p: Vector2i in [Vector2i(-3, 6), Vector2i(-2, 7), Vector2i(-1, 7), Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 6)]: d.zet(roundi(m.x) + p.x, roundi(m.y) + p.y, [Color("#7B5B52")], 0.0)
		1:
			d.ovaal(m.x, m.y + 8.2, 4.0, 3.8, [Color("#74303C")], 0.0, 0.0)
			d.ovaal(m.x, m.y + 10.0, 2.4, 1.6, [Color("#E87F88")], 0.0, 0.0)
		2:
			_vlak(d, [m + Vector2(-6.5, 5.0), m + Vector2(6.5, 5.0), m + Vector2(3.6, 10.2), m + Vector2(-3.6, 10.2)], [Color("#74303C")], 0.0, 0.0)
			d.ovaal(m.x, m.y + 9.4, 2.8, 1.4, [Color("#E87F88")], 0.0, 0.0)
	# zijn sjaal: schuine banen, met een eind dat over de rand hangt
	var sjaal := func(x: int, y: int) -> Array: return R.ORANJE if posmod(floori((x + y * 0.8) / 5.2), 2) else R.SJAALWIT
	var w0: Vector2 = q.call(-0.015, 0.80)
	var w1: Vector2 = q.call(1.015, 0.80)
	var band := PackedVector2Array([w0, Vector2(M.OOG.x, w0.y + 2.6), w1, v1 + Vector2(1.5, 1), Vector2(M.OOG.x, v1.y + 3.5), v0 + Vector2(-1.5, 1)])
	for y in range(int(w0.y) - 1, int(v0.y) + 6):
		for x in range(int(v0.x) - 3, int(v1.x) + 4):
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), band): continue
			var t := 2.0
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y - 0.5), band): t = 0.8
			elif not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 1.5), band): t = 3.6
			d.zet(x, y, sjaal.call(x, y), t)
	var e := Vector2(v1.x - 17.0, v1.y)
	for y in range(int(e.y), int(e.y) + 12):
		for x in range(int(e.x), int(e.x) + 10):
			var b := x - int(e.x)
			d.zet(x, y, R.ORANJE if (y - int(e.y)) / 3 % 2 == 0 else R.SJAALWIT, (3.0 if b < 2 else (1.0 if b > 7 else 1.8)) if y < int(e.y) + 10 or b % 2 else 2.6)
	if half:
		for s: float in [-1.0, 1.0]:
			var w := Vector2(M.OOG.x + s * 21.0, v1.y + 4.0)
			d.ovaal(w.x, w.y, 6.0, 4.4, LICHT, 1.0, 1.6)
			for i in 2: d.streep(w + Vector2(-1.6 + i * 3.2, 1.0), w + Vector2(-1.6 + i * 3.2, 3.6), 1.1, R.STEKEL, 2.0, 0.0)
	var img := Hal.rand(d.klaar(_nul), 0.60)
	if k == 1:                                                       # au! Streepjes eromheen
		for s: Array in [[-38, -20, -45, -25], [-41, -8, -49, -9], [38, -20, 45, -25], [41, -8, 49, -9], [0, -32, 0, -39], [-15, -30, -18, -36], [15, -30, 18, -36]]:
			for i in 8:
				var p := m + Vector2(lerpf(s[0], s[2], i / 7.0), lerpf(s[1], s[3], i / 7.0))
				for b in 2: img.set_pixel(roundi(p.x) + b, roundi(p.y), Color("#E07A52"))
	return Hal.snij(img)

## Alleen het eind van een sjaal, tussen twee tegels.
static func _sjaaleind() -> Art.Plaat:
	var d := Doek.new()
	var v := M.op(M.PUNT.x, M.PUNT.y, 1.0, 1.0)
	for y in range(int(v.y) - 1, int(v.y) + 13):
		for x in range(int(v.x) - 18, int(v.x) - 7):
			var b := x - int(v.x) + 18
			var j := y - int(v.y) + 1
			if j > 11 and b % 2 == 0: continue
			d.zet(x + j / 5, y, R.ORANJE if j / 3 % 2 == 0 else R.SJAALWIT, (4.0 if j == 0 else (3.0 if b < 2 else (1.0 if b > 8 else 2.0))))
	return _af(d, true, 0.62)

const MIER := {"r": Color("#8E4238"), "n": Color("#5E2F33"), "t": Color("#4FA596"), "T": Color("#3B7F78"), "y": Color("#F3D26A"), "m": Color("#C9694F"), "M": Color("#AC523F"), "k": Color("#3F2A30"), "w": Color("#FFF6EC"), "g": Color("#E7BE4C"), "G": Color("#BE9138"), "h": Color("#8A6434")}

## Een losse tegel. 0 hij ligt scheef, 1 hij wipt, 2 hij staat open: eronder woont een mier met een koffer, handen in de zij. 3 knippert.
static func lossetegel(k: int) -> Art.Plaat:
	var d := Doek.new()
	var q := func(u: float, w: float) -> Vector2: return M.op(M.LOS.x, M.LOS.y, u, w)
	var hoeken := [q.call(0.0, 0.0), q.call(1.0, 0.0), q.call(1.0, 1.0), q.call(0.0, 1.0)]
	_vlak(d, hoeken, R.BINNEN if k > 0 else R.TEGEL, 5.0 if k > 0 else 6.0, 0.0)
	if k < 2:
		var op := 1.0 if k == 0 else 7.0
		var t := [q.call(0.05, 0.04), q.call(1.0, 0.0), q.call(0.98, 0.90) - Vector2(0, op), q.call(0.04, 0.86) - Vector2(0, op * 0.7)]
		_vlak(d, [t[3], t[2], t[2] + Vector2(0, 4), t[3] + Vector2(0, 4)], R.TEGEL, 4.0, 1.0)
		_vlak(d, t, R.TEGEL, 2.0, 1.4)
		return _af(d, false)
	# open: de tegel staat rechtop tegen de achterkant, als een luik
	var a: Vector2 = q.call(0.02, 0.02)
	var b: Vector2 = q.call(0.98, 0.02)
	for x in range(int(a.x) + 1, int(b.x) + 3):                                          # een holletje in het zand, met een lampje
		for y in range(int(a.y) + 2, int(q.call(0.0, 1.0).y)):
			var l := Vector2(x + 0.5 - a.x - 13.0, (y + 0.5 - a.y - 10.0) * 1.3).length()
			if x < lerpf(a.x, hoeken[3].x, (y - a.y) / 26.0) + 2 or x > lerpf(b.x, hoeken[2].x, (y - a.y) / 26.0) - 3: continue
			d.zet(x, y, R.BINNEN, clampf(1.6 + floorf(l / 8.0), 1.0, 5.0) - (1.0 if y > a.y + 21 else 0.0))
	d.streep(a + Vector2(13, 2), a + Vector2(13, 6), 1.2, R.IJZER, 5.0, 0.0)
	d.ovaal(a.x + 13.0, a.y + 9.0, 2.8, 3.0, R.GOUD, 0.0, 1.0)
	_vlak(d, [a, b, b + Vector2(3, -27), a + Vector2(-3, -27)], R.TEGEL, func(x: int, y: int) -> float: return 4.0 + (1.0 if Ruis.vlek(x, y, 6.0, 8) > 0.62 else 0.0) - (1.0 if Ruis.punt(x, y, 9) > 0.96 else 0.0), 1.6)
	for w: Array in [[12, -8, 17, -11, 22, -9], [34, -16, 40, -19, 45, -15]]:                  # een worm en een worteltje aan de onderkant
		for h in 2: d.streep(a + Vector2(w[h * 2], w[h * 2 + 1]), a + Vector2(w[h * 2 + 2], w[h * 2 + 3]), 2.2, R.ROZE if w[0] == 12 else R.HOUT, 4.0 if w[0] == 12 else 3.0, 1.0)
	_vlak(d, [a + Vector2(-3, -27), b + Vector2(3, -27), b + Vector2(3, -31), a + Vector2(-3, -31)], R.TEGEL, 1.0, 1.0)
	var img := d.klaar(_nul)
	var rijen := ["...r..........r....", "....r........r.....", ".....r.nnnn.r......", "......nttttn.......", ".....nttttTTn......", ".....nyyyyyyn......", "...nntttttTTTnn....", "....nnnnnnnnnn.....", "...nmmmmmmmmmMn....", "...nmwkkmmwkkMn....", "...nmkkkmmkkkMn....", "...nmkkkmmkkkMn....", "....nmmmkkmmMn.....", "..nn.nmmmmmMn.nn...", ".nmmn.nmmmMn.nmmn..", ".nm.nnmmmmmMnn.mn..", ".nmn.nmmmmMMn.nmn..", "..nmnnmmmmMMnnmn...", "...nnmmmmmMMMnn....", "......nmmMMn.......", ".....nn.nn.nn......"]
	if k == 3:
		rijen[9] = "...nmmmmmmmmmMn...."
		rijen[10] = "...nmkkkmmkkkMn...."
		rijen[11] = "...nmmmmmmmmmMn...."
	var mier := Teken.vel(rijen, MIER).img
	var m: Vector2 = q.call(0.42, 0.90)
	img.blend_rect(mier, Rect2i(Vector2i.ZERO, mier.get_size()), Vector2i(int(m.x) - 8, int(m.y) - 20))
	var koffer := Teken.vel(["...hhh...", "..h...h..", "ggggggggG", "ggGggGggG", "gggggggGG", "ggGggGggG", "GGGGGGGGG"], MIER).img
	img.blend_rect(koffer, Rect2i(Vector2i.ZERO, koffer.get_size()), Vector2i(int(m.x) + 12, int(m.y) - 6))
	for x in range(int(hoeken[3].x), int(hoeken[2].x)): for j in 2: img.set_pixel(x, int(hoeken[3].y) + j - 1, R.TEGEL[3 if j == 0 else 5])      # de rand van de stoep ervoor
	return Hal.snij(img)

# ------------------------------------------------------------------ de ijskar

## Een ijskar met een gele parasol. 0 staat, 1 een deksel gaat open, 2 er piept een bol ijs uit, 3 er zit een muis in.
static func ijskar(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := Vector2(50, 262)
	# de steel van de parasol, met een belletje
	d.streep(c + Vector2(4, -50), c + Vector2(4, -94), 3.0, R.HOUT, 2.0, 1.6)
	# de wielen achter de bak
	for x: float in [-20.0, 22.0]:
		var w := c + Vector2(x, -12.0)
		for y in range(int(w.y) - 14, int(w.y) + 14):
			for px in range(int(w.x) - 14, int(w.x) + 14):
				var v := Vector2(px + 0.5, y + 0.5) - w
				var r := v.length()
				if r < 12.6 and r > 10.0: d.zet(px, y, R.IJZER, 4.6 if v.x < 0.0 or v.y > 4.0 else 3.4)
				elif r <= 10.0 and r > 8.6: d.zet(px, y, R.HOUT, 1.4)
				elif r <= 8.6 and absf(fposmod(v.angle() / TAU * 8.0 + 0.5, 1.0) - 0.5) < 0.14 / maxf(r / 6.0, 0.5): d.zet(px, y, R.HOUT, 2.4)
		d.ovaal(w.x, w.y, 3.4, 3.4, R.ROOD, 2.4, 1.6)
	# de bak: roze planken met een witte rand, en groot op de voorkant een hoorntje
	for y in range(int(c.y) - 48, int(c.y) - 15):
		for x in range(int(c.x) - 36, int(c.x) + 38):
			var u := x - int(c.x) + 36
			var v := y - int(c.y) + 48
			if (u in [0, 73]) and (v in [0, 32]): continue
			var t := 2.0 + (1.0 if u < 3 else 0.0) - (0.8 if u > 70 else 0.0) + (1.3 if v > 29 else 0.0) + (0.8 if posmod(u, 12) == 0 else (-0.4 if posmod(u, 12) == 1 else 0.0)) + (1.3 if v < 3 else 0.0)
			d.zet(x, y, R.ROZE, t)
			if v > 26 and v < 30: d.zet(x, y, R.WIT, [0.6, 1.4, 2.6][v - 27])
	d.ovaal(c.x + 1, c.y - 32, 14.5, 12.5, R.WIT, 0.8, 1.8)
	_vlak(d, [c + Vector2(-6.0, -33), c + Vector2(8.0, -33), c + Vector2(1.0, -21.5)], R.GOUD, func(x: int, y: int) -> float: return 3.0 + (1.4 if posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0 else 0.0), 1.6)
	d.ovaal(c.x - 3.0, c.y - 35.4, 4.4, 4.2, R.ROZE, 3.0, 1.6)
	d.ovaal(c.x + 5.0, c.y - 35.4, 4.4, 4.2, R.MINT, 3.0, 1.6)
	d.ovaal(c.x + 1.0, c.y - 39.6, 4.6, 4.2, R.GEEL, 1.6, 2.0)
	d.ovaal(c.x + 1.0, c.y - 44.0, 1.7, 1.7, R.ROOD, 2.0, 1.0)
	# het blad bovenop, met drie deksels, een stapel hoorntjes en een pot met spikkels
	for x in range(int(c.x) - 39, int(c.x) + 41): for j in 5: d.zet(x, int(c.y) - 52 + j, R.WIT, [0.0, 0.8, 1.6, 2.8, 4.4][j])
	for i in 3:
		var m := c + Vector2(-27.0 + i * 15.0, -53.0)
		var op: float = [0.0, 7.0, 11.0, 15.0][k] if i == 1 else 0.0
		if op > 0.0:
			d.ovaal(m.x, m.y, 6.4, 2.2, R.BINNEN, 4.0, 0.0)
			if k == 2: d.ovaal(m.x, m.y - 3.0, 5.0, 5.0, R.MINT, func(x: int, y: int) -> float: return 1.8 + (1.6 if Ruis.punt(x / 2, y / 2, 4) > 0.8 else 0.0), 2.0)
		m.y -= op
		for y in range(int(m.y) - 7, int(m.y) + 1):
			for x in range(int(m.x) - 7, int(m.x) + 7):
				if Vector2((x + 0.5 - m.x) / 6.6, (y + 0.5 - m.y) / 6.4).length() < 1.0: d.zet(x, y, R.IJZER, 2.2 - (x - m.x) * 0.22 + (1.0 if y == int(m.y) else 0.0) - (1.0 if x in [int(m.x) + 2, int(m.x) + 3] and y < m.y - 2 else 0.0))
		d.ovaal(m.x, m.y - 7.6, 1.9, 1.9, R.GOUD, 2.0, 1.2)
	for i in 4: _vlak(d, [c + Vector2(17.0, -58.0 - i * 4.0), c + Vector2(25.0, -58.0 - i * 4.0), c + Vector2(21.0, -50.0 - i * 4.0)], R.GOUD, 2.6 + (i % 2) * 0.8, 1.6)
	d.blok(int(c.x) + 28, int(c.y) - 64, int(c.x) + 37, int(c.y) - 52, R.GLAS, func(x: int, y: int) -> float: return 0.6 if x == int(c.x) + 34 else (1.6 if y < c.y - 60 else 1.0))
	for i in 26: d.zet(int(c.x) + 29 + i % 7, int(c.y) - 60 + i / 4 + i % 2, [R.ROZE, R.GOUD, R.MINT, R.BLAUW, R.ROOD][Ruis.heel(i, 2, 5) % 5], 3.0)
	d.blok(int(c.x) + 27, int(c.y) - 66, int(c.x) + 38, int(c.y) - 63, R.ROOD, func(_x: int, y: int) -> float: return 1.6 if y == int(c.y) - 66 else 3.0)
	# de duwstang
	d.streep(c + Vector2(37, -42), c + Vector2(50, -52), 3.0, R.HOUT, 2.0, 1.8)
	d.streep(c + Vector2(48, -54), c + Vector2(54, -50), 3.6, R.ROOD, 2.4, 1.6)
	# de parasol
	var p := c + Vector2(4, -94)
	for y in range(int(p.y) - 27, int(p.y) + 10):
		for x in range(int(p.x) - 48, int(p.x) + 48):
			var ry := (p.y - y) / 26.0
			var half := 46.0 * sqrt(maxf(0.0, 1.0 - ry * ry)) if ry > 0.0 else 46.0
			var u := (x + 0.5 - p.x) / maxf(1.0, half)
			if absf(u) > 1.0: continue
			var baan := (asin(u) / PI + 0.5) * 9.0
			var nr := floori(baan)
			if y >= p.y:                                            # een geschulpte rand
				var b0 := p.x + 46.0 * sin((float(nr) / 9.0 - 0.5) * PI)
				var b1 := p.x + 46.0 * sin((float(nr + 1) / 9.0 - 0.5) * PI)
				var mid := (b0 + b1) / 2.0
				if Vector2((x + 0.5 - mid) / maxf(1.0, (b1 - b0) / 2.0), (y + 0.5 - p.y) / 7.5).length() > 1.0: continue
			var t := 1.9 - u * 1.3 - maxf(0.0, ry) * 0.5 + (1.1 if y >= p.y else 0.0) + (0.9 if baan - nr < 0.10 else 0.0)
			d.zet(x, y, R.GOUD if nr % 2 else R.WIT, t + (0.8 if nr % 2 else -0.2))
	d.ovaal(p.x, p.y - 28.0, 3.0, 3.0, R.ROOD, 2.0, 1.6)
	if k < 3: return _af(d)
	var img := Hal.rand(d.klaar(_nul), 0.58)                         # een muis met een likje ijs op zijn neus
	var muis := Teken.vel([".nnn...nnn.", "nbpbn.nbpbn", "nbppnnnppbn", ".nbbbbbbbn.", ".nbkbbbkbn.", ".nbbbmbbbn.", "..nbmmmbn.."], {"n": Color("#6B5560"), "b": Color("#DCC9C2"), "p": Color("#F3A9BA"), "k": Color("#4A3F47"), "m": Color("#AFD8C9")}).img
	img.blend_rect(muis, Rect2i(Vector2i.ZERO, muis.get_size()), Vector2i(33, 202))
	return Hal.snij(img)

# ------------------------------------------------------------------ post

## De rode brievenbus. 0 dicht, 1 de klep staat open.
static func brievenbus(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := Vector2(229, 248)
	d.blok(int(c.x) - 10, int(c.y) - 4, int(c.x) + 10, int(c.y), R.IJZER, func(x: int, y: int) -> float: return 1.0 + (y - c.y + 4) * 0.9 + (0.8 if x < c.x - 7 else 0.0))
	d.blok(int(c.x) - 4, int(c.y) - 26, int(c.x) + 4, int(c.y) - 3, R.IJZER, func(x: int, _y: int) -> float: return [4.4, 3.4, 2.6, 2.0, 1.6, 1.2, 1.0, 1.6][x - int(c.x) + 4])
	for y in range(int(c.y) - 66, int(c.y) - 24):
		for x in range(int(c.x) - 18, int(c.x) + 18):
			var v := Vector2(x + 0.5 - c.x, y + 0.5 - c.y + 48.0)
			if absf(v.x) > 16.5 or v.y < 0.0 and Vector2(v.x / 16.5, v.y / 16.5).length() > 1.0: continue
			var t := 2.3 - v.x * 0.075 + (1.2 if y > c.y - 27 else 0.0) + (1.0 if v.x < -14.0 else 0.0) - (0.7 if v.y < -11.0 else 0.0)
			d.zet(x, y, R.ROOD, t)
			if y > c.y - 31 and y < c.y - 27: d.zet(x, y, R.WIT, 1.0 - v.x * 0.04)
	# de klep
	if k == 0:
		d.blok(int(c.x) - 12, int(c.y) - 53, int(c.x) + 12, int(c.y) - 45, R.ROOD, func(x: int, y: int) -> float: return (4.4 if y == int(c.y) - 46 or x == int(c.x) - 12 else (0.8 if y == int(c.y) - 53 else 1.8)))
		for x in range(int(c.x) - 4, int(c.x) + 4): for j in 2: d.zet(x, int(c.y) - 49 + j, R.GOUD, 0.6 if j == 0 else 3.0)
	else:
		d.blok(int(c.x) - 12, int(c.y) - 54, int(c.x) + 12, int(c.y) - 43, R.BINNEN, func(_x: int, y: int) -> float: return 5.4 if y < c.y - 50 else 4.6)
		_vlak(d, [c + Vector2(-13, -54), c + Vector2(13, -54), c + Vector2(15, -63), c + Vector2(-15, -63)], R.ROOD, 0.8, 1.8)
		for x in range(int(c.x) - 4, int(c.x) + 4): for j in 2: d.zet(x, int(c.y) - 61 + j, R.GOUD, 0.6 if j == 0 else 3.0)
	# een witte envelop op de voorkant, als teken
	d.blok(int(c.x) - 7, int(c.y) - 41, int(c.x) + 7, int(c.y) - 32, R.WIT, 0.6)
	for i in 7: for s: int in [-1, 1]: d.zet(int(c.x) - (1 if s < 0 else 0) + s * i, int(c.y) - 36 - i * 5 / 7, R.ROOD, 3.0)
	return _af(d)

## Een brief op de stoep. Rechtsboven is nog een leeg vakje: daar hoort een zegel.
static func brief(_k := 0) -> Art.Plaat:
	var d := Doek.new()
	var om := func(a: float, b: float) -> Vector2:
		var v := Vector2(a, b).rotated(-0.13)
		return M.plat(48.0 + v.x, 156.0 + v.y)
	_vlak(d, [om.call(-19, -11), om.call(19, -11), om.call(19, 11), om.call(-19, 11)], R.WIT, 0.6, 2.0)
	var streep := func(a: Vector2, b: Vector2, rij: Array, t: float, dik: int) -> void:
		for i in 60:
			var p: Vector2 = om.call(lerpf(a.x, b.x, i / 59.0), lerpf(a.y, b.y, i / 59.0))
			for j in dik: d.zet(roundi(p.x), roundi(p.y) + j, rij, t)
	for i in 10:                                                   # een randje rood en blauw
		for z: float in [-10.2, 10.0]: streep.call(Vector2(-18.4 + i * 3.7, z), Vector2(-16.6 + i * 3.7, z), R.ROOD if i % 2 else R.BLAUW, 2.6, 1)
	for i in 3: streep.call(Vector2(-13, -2.0 + i * 4.0), Vector2([5.0, 2.0, -3.0][i], -2.0 + i * 4.0), R.BLAUW, 5.0, 1)
	for a: Array in [[8, -8, 16, -8], [16, -8, 16, 0.6], [16, 0.6, 8, 0.6], [8, 0.6, 8, -8]]:
		for i in 7: if i % 2 == 0:
			var f := i / 7.0
			streep.call(Vector2(lerpf(a[0], a[2], f), lerpf(a[1], a[3], f)), Vector2(lerpf(a[0], a[2], f + 0.13), lerpf(a[1], a[3], f + 0.13)), R.IJZER, 3.4, 1)
	return _af(d, true, 0.66)

## Punt als postzegel, met een kartelrand.
static func _zegel(d: Doek, z: Rect2i, k: int) -> void:
	for y in range(z.position.y, z.end.y): for x in range(z.position.x, z.end.x):
		var rand := mini(mini(x - z.position.x, z.end.x - 1 - x), mini(y - z.position.y, z.end.y - 1 - y))
		if rand == 0 and posmod((x - z.position.x) + (y - z.position.y), 4) < 2: d.zet(x, y, R.WIT, 3.6)
		else: d.zet(x, y, R.WIT if rand < 3 else R.MINT, 0.2 if rand < 3 else 2.0)
	var c := Vector2(z.position.x + 15.5, z.position.y + 18.0)
	for i in 15:                                                          # stekels om zijn kop
		var a := lerpf(-2.3, 2.3, i / 14.0)
		var v := Vector2(sin(a), -cos(a))
		_vlak(d, [c + v * 7.0 + v.orthogonal() * 2.6, c + v * 7.0 - v.orthogonal() * 2.6, c + v * (11.8 + (1.2 if i % 2 else 0.0))], R.STEKEL, 1.0 + (i % 2) * 0.8, 0.8)
	d.ovaal(c.x, c.y + 0.6, 9.2, 8.6, [Color("#FFF6E4"), Color("#FCE9D1"), Color("#F3DFC6"), Color("#E6CDB4"), Color("#D0B5A4")], 1.0, 1.4)
	for x in range(int(c.x) - 8, int(c.x) + 9):                            # zijn kuif, met drie punten
		var diep := -5.4 + (1.6 if posmod(x - int(c.x) + 1, 6) in [2, 3, 4] else 0.0)
		for y in range(int(c.y) - 9, int(c.y) + 1): if y + 0.5 - c.y < diep and Vector2((x + 0.5 - c.x) / 9.2, (y - 0.1 - c.y) / 8.6).length() < 1.0: d.zet(x, y, R.STEKEL, 2.0)
	for s: float in [-1.0, 1.0]:
		d.ovaal(c.x + s * 7.8, c.y - 6.0, 3.0, 2.8, R.STEKEL, 1.8, 1.2)
		d.ovaal(c.x + s * 7.8, c.y - 5.6, 1.6, 1.5, [Color("#F4B9AE")], 0.0, 0.0)
		var o := c + Vector2(s * 4.4, 0.4)
		if k == 0:
			var l := Vector2i(floori(o.x) - 1, floori(o.y) - 2)              # een rond oog van vier bij vijf, met een glimmertje
			for j in 5: for i in 4: if not (j in [0, 4] and i in [0, 3]): d.zet(l.x + i, l.y + j, [Color("#4F3D37")], 0.0)
			d.zet(l.x + 2, l.y + 1, R.WIT, 0.0)
			d.zet(l.x + 1, l.y + 3, R.STEKEL, 1.0)
		elif k == 1:
			d.ovaal(o.x, o.y, 2.9, 3.3, R.WIT, 0.0, 1.0)
			d.ovaal(o.x, o.y, 1.1, 1.4, [Color("#4F3D37")], 0.0, 0.0)
		else:
			d.streep(o + Vector2(-2.0, 0.8), o + Vector2(0, -1.4), 1.4, [Color("#4F3D37")], 0.0, 0.0)
			d.streep(o + Vector2(0, -1.4), o + Vector2(2.0, 0.8), 1.4, [Color("#4F3D37")], 0.0, 0.0)
		d.ovaal(c.x + s * 6.4, c.y + 3.6, 1.6, 1.1, [Color("#F2A9A6")], 0.0, 0.0)
	d.ovaal(c.x, c.y + 2.6, 1.8, 1.4, [Color("#6E5148")], 0.0, 0.0)
	if k > 0: d.ovaal(c.x, c.y + 5.8, 1.9 if k == 1 else 2.6, 1.9 if k == 1 else 1.3, [Color("#74303C")], 0.0, 0.0)
	else: for q: Vector2i in [Vector2i(-2, 5), Vector2i(-1, 6), Vector2i(0, 6), Vector2i(1, 5)]: d.zet(floori(c.x) + q.x, floori(c.y) + q.y, [Color("#7B5B52")], 0.0)
	for y in range(int(c.y) + 8, int(c.y) + 13): for x in range(int(c.x) - 9, int(c.x) + 10): d.zet(x, y, R.ORANJE if posmod(floori((x + y * 0.8) / 2.8), 2) else R.SJAALWIT, 1.6 + (1.0 if y == int(c.y) + 12 else 0.0))

## De losse zegel, voor hij op de brief plakt: 0 kijkt, 1 schrikt, 2 lacht; 3 en 4 zijn dezelfde zegel die dwarrelt (half en bijna helemaal op zijn kant).
static func zegelpunt(k: int) -> Art.Plaat:
	var d := Doek.new()
	_zegel(d, Rect2i(120, 214, 31, 36), k if k < 3 else 1)
	var q := _af(d, true, 0.66)
	if k < 3: return q
	var img: Image = q.img.duplicate()
	var b := img.get_width()
	var nieuw := 19 if k == 3 else 7
	img.resize(nieuw, img.get_height(), Image.INTERPOLATE_NEAREST)
	return Art.Plaat.new(img, q.dx + (b - nieuw) / 2, q.dy)

## Het ijsje van Vos: 0 met twee bollen, 1 er is er een af gevallen. En die bol zelf (2), boven op Punt.
static func ijsje(k: int) -> Art.Plaat:
	var d := Doek.new()
	if k == 2:
		var b := Vector2(128, 258)
		d.ovaal(b.x + 1.0, b.y + 5.0, 9.0, 3.0, R.MINT, 2.0, 1.0)
		d.ovaal(b.x, b.y, 7.0, 6.6, R.MINT, func(x: int, y: int) -> float: return 1.6 + (1.8 if Ruis.punt(x / 2, y / 2, 4) > 0.82 else 0.0) - (x - b.x) * 0.08, 1.8)
		d.streep(b + Vector2(-5, 5), b + Vector2(-6, 10), 2.4, R.MINT, 2.4, 1.0)
		return _af(d)
	var c := Vector2(178, 296)
	_vlak(d, [c + Vector2(-5.5, -6), c + Vector2(5.5, -6), c + Vector2(0, 8)], R.GOUD, func(x: int, y: int) -> float: return 3.0 + (1.4 if posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0 else 0.0), 1.6)
	d.ovaal(c.x, c.y - 9.0, 6.0, 5.4, R.ROZE, 3.0, 1.6)
	if k == 0: d.ovaal(c.x + 0.5, c.y - 16.0, 5.8, 5.4, R.MINT, func(x: int, y: int) -> float: return 1.6 + (1.8 if Ruis.punt(x / 2, y / 2, 4) > 0.82 else 0.0), 1.6)
	return _af(d)

## Dezelfde brief, groot en rechtop: Punt is de postzegel (e-gel, ze-gel). Het midden is leeg: daar zet het spel waar hij heen gaat.
## 0 hij kijkt, 1 hij schrikt, 2 hij lacht. De slak kan hem op zijn rug nemen.
static func briefpunt(k: int) -> Art.Plaat:
	var d := Doek.new()
	var r := Rect2i(86, 236, 100, 62)
	d.vorm(r, R.WIT, func(x: int, y: int) -> bool: return r.has_point(Vector2i(x, y)), func(x: int, y: int) -> float: return 1.0 if Ruis.vlek(x, y, 24.0, 3) < 0.7 else 1.3, 1.6)
	for i in 100:                                                          # een rand van schuine strepen rood en blauw
		for j in 4:
			var t := posmod(floori((i + j) / 4.0), 4)
			if t % 2 == 0: for y: int in [r.position.y + 1 + j, r.end.y - 5 + j]: if i > 0 and i < 99: d.zet(r.position.x + i, y, R.ROOD if t == 0 else R.BLAUW, 2.4)
	_zegel(d, Rect2i(r.end.x - 37, r.position.y + 7, 31, 36), k)
	return _af(d, true, 0.62)

# ------------------------------------------------------------------ krijt

const KRIJT := {"r": Color("#EF7F9B"), "b": Color("#5FA9DE"), "g": Color("#F2AE3C"), "m": Color("#63B77F"), "p": Color("#A98BD8"), "w": Color("#FFFFFF")}

static func _kras(img: Image, punten: Array, kl: String, dik := 2) -> void:
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var b := Vector2(punten[i + 1][0], punten[i + 1][1])
		var n := maxi(2, roundi(a.distance_to(b) * 2.4))
		for j in n + 1:
			var p := M.plat(lerpf(a.x, b.x, float(j) / n), lerpf(a.y, b.y, float(j) / n))
			for q in dik:
				var x := roundi(p.x) + q
				var y := roundi(p.y)
				if x < 0 or y < 0 or x >= 270 or y >= 349: continue
				if Ruis.punt(x, y, 17) > 0.16: img.set_pixel(x, y, KRIJT[kl])
				if q == 0 and Ruis.punt(x, y, 19) > 0.45 and y + 1 < 349: img.set_pixel(x, y + 1, KRIJT[kl])

static func _rond(cx: float, cz: float, r: float, van := 0.0, tot := TAU, n := 20) -> Array:
	var uit: Array = []
	for i in n + 1:
		var a := lerpf(van, tot, float(i) / n)
		uit.append([cx + cos(a) * r, cz + sin(a) * r])
	return uit

## Stoepkrijt: een hinkelbaan met plaatjes erin, een zon en een bloem, en drie krijtjes die zijn blijven liggen.
static func krijt(_k := 0) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	const BX := -51.0
	const Z0 := 134.0
	const V := 18.0
	for q: Array in [[0.0, 0, "r"], [-0.5, 1, "b"], [0.5, 1, "g"], [0.0, 2, "m"], [-0.5, 3, "r"], [0.5, 3, "b"]]:
		var x0: float = BX + (q[0] - 0.5) * 21.0
		var z0: float = Z0 + q[1] * V
		_kras(img, [[x0, z0], [x0 + 21, z0], [x0 + 21, z0 + V], [x0, z0 + V], [x0, z0]], q[2])
	# in elk vak een plaatje: een gezicht, een vis, een bootje, een slak, een boom en een wolk
	_kras(img, _rond(BX, Z0 + 9.0, 6.0), "g")
	for s: float in [-2.2, 2.2]: _kras(img, [[BX + s, Z0 + 6.6], [BX + s, Z0 + 7.8]], "g")
	_kras(img, _rond(BX, Z0 + 9.2, 3.2, 0.5, PI - 0.5, 6), "g", 1)
	_kras(img, _rond(BX - 11.5, Z0 + 27.0, 4.6, 0.0, TAU, 14), "r")
	_kras(img, [[BX - 7.4, Z0 + 27], [BX - 3.4, Z0 + 23.6], [BX - 3.4, Z0 + 30.4], [BX - 7.4, Z0 + 27]], "r")
	_kras(img, [[BX + 4.0, Z0 + 29], [BX + 17.0, Z0 + 29], [BX + 14.0, Z0 + 33], [BX + 7.0, Z0 + 33], [BX + 4.0, Z0 + 29]], "b")
	_kras(img, [[BX + 10.0, Z0 + 28], [BX + 10.0, Z0 + 20.6], [BX + 15.6, Z0 + 27], [BX + 10.0, Z0 + 27]], "b")
	_kras(img, _rond(BX + 1.0, Z0 + 44.0, 2.0, 0.0, TAU, 8) + _rond(BX + 1.0, Z0 + 44.0, 5.0, 0.0, TAU * 0.95, 14), "p")
	_kras(img, [[BX + 6.0, Z0 + 49.4], [BX - 7.0, Z0 + 49.4], [BX - 7.6, Z0 + 44.0]], "p")
	_kras(img, _rond(BX - 10.5, Z0 + 59.6, 4.6, 0.0, TAU, 14), "m")
	for q: Array in [[-12.6, 58.6], [-9.0, 57.8], [-10.4, 61.6]]: _kras(img, [[BX + q[0], Z0 + q[1]], [BX + q[0] + 0.5, Z0 + q[1] + 0.4]], "r")      # appels erin
	_kras(img, [[BX - 11.4, Z0 + 64.2], [BX - 11.4, Z0 + 69.0]], "m")
	_kras(img, [[BX - 9.2, Z0 + 64.2], [BX - 9.2, Z0 + 69.0]], "m")
	_kras(img, [[BX - 16.0, Z0 + 69.6], [BX - 5.0, Z0 + 69.6]], "m")
	_kras(img, _rond(BX + 7.0, Z0 + 64.4, 2.8, PI * 0.5, PI * 1.6, 7) + _rond(BX + 11.0, Z0 + 61.6, 3.6, PI * 1.05, PI * 1.95, 7) + _rond(BX + 14.4, Z0 + 64.4, 2.8, -PI * 0.6, PI * 0.5, 7) + [[BX + 7.0, Z0 + 67.2]], "b")
	# een zon die lacht
	var z := Vector2(50.0, 189.0)
	_kras(img, _rond(z.x, z.y, 8.4, 0.0, TAU, 30), "g", 3)
	for i in 10:
		var a := i * TAU / 10.0 + 0.1
		_kras(img, [[z.x + cos(a) * 11.5, z.y + sin(a) * 11.5], [z.x + cos(a) * 16.5, z.y + sin(a) * 16.5]], "g")
	for s: float in [-3.0, 3.0]: _kras(img, [[z.x + s, z.y - 3.0], [z.x + s, z.y - 1.5]], "r")
	_kras(img, _rond(z.x, z.y + 0.6, 4.4, 0.3, PI - 0.3, 9), "r")
	# en een bloem bij de gevel
	for i in 6: _kras(img, _rond(-8.0 + cos(i * TAU / 6.0) * 5.4, 74.0 + sin(i * TAU / 6.0) * 5.4, 2.8, 0.0, TAU, 8), "p")
	_kras(img, _rond(-8.0, 74.0, 2.4, 0.0, TAU, 8), "g")
	_kras(img, [[-8.0, 82.0], [-7.0, 92.0]], "m")
	# de krijtjes zelf
	var d := Doek.new()
	for q: Array in [[92, 333, 101, 336, R.ROZE], [103, 328, 111, 331, R.BLAUW], [99, 342, 109, 340, R.GOUD]]: d.streep(Vector2(q[0], q[1]), Vector2(q[2], q[3]), 4.0, q[4], 2.8, 1.8)
	var s := Hal.rand(d.klaar(_nul), 0.62)
	img.blend_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), Vector2i.ZERO)
	return Hal.snij(img)

# ------------------------------------------------------------------ uit de ramen

## Het gordijn van het mintgroene huis waait naar buiten. 4 beeldjes.
static func gordijn(k: int) -> Art.Plaat:
	var d := Doek.new()
	var z: float = [0.0, 3.0, 5.0, 2.5][k]
	var p: Array = [Vector2(23, 87), Vector2(41, 87)]
	for i in 7:
		var f := (i + 1) / 7.0
		p.append(Vector2(41 + f * f * (7.0 + z) - 5.0 * sin(f * 2.6 + k * 0.5), 87 + f * 41.0))
	for i in 5: p.append(Vector2(lerpf(46 + z, 27 + z * 0.9, (i + 0.5) / 5.0), 128.0 + (2.0 if i % 2 else 0.0) - z * 0.3))
	for i in 5:
		var f := 1.0 - (i + 1) / 6.0
		p.append(Vector2(23 + f * f * (4.0 + z * 0.9), 87 + f * 40.0))
	_vlak(d, p, R.WIT, func(x: int, y: int) -> float:
		var f := (y - 87) / 41.0
		var u := (x - 23 - f * f * (5.0 + z)) * 0.62
		return 1.0 + 1.2 * maxf(0.0, sin(u + f * 1.5)) + (0.9 if y > 122 and y < 125 else 0.0), 1.4)
	return _af(d, true, 0.66)

## Een dekbed dat uit het raam hangt te luchten, van lapjes. 0 hangt, 1 en 2 schudden.
static func dekbed(k: int) -> Art.Plaat:
	var d := Doek.new()
	var z: float = [0.0, -2.0, 2.0][k]
	d.ovaal(128, 111, 9.0, 5.0, R.WIT, 1.0, 1.8)                                          # twee kussens
	d.ovaal(146, 110, 9.5, 5.4, R.WIT, 0.6, 1.8)
	var p: Array = [Vector2(117, 113), Vector2(157, 113), Vector2(158 + z, 141)]
	for i in 6: p.append(Vector2(lerpf(158 + z, 116 + z, (i + 1) / 6.0), 141.0 + (2.5 if i % 2 == 0 else 0.0)))
	var lap := [R.BLAUW, R.GOUD, R.ROZE, R.MINT, R.WIT]
	for y in range(112, 146):
		for x in range(112, 164):
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), PackedVector2Array(p)): continue
			var u := x - 117 - z * (y - 113) / 28.0
			var a := floori(u / 8.0)
			var b := floori((y - 113) / 8.0)
			var t := 1.6 + (1.3 if y < 116 else 0.0) + 0.5 * sin(u * 0.33) + (1.0 if posmod(floori(u), 8) == 0 or posmod(y - 113, 8) == 0 else 0.0)
			d.zet(x, y, lap[posmod(a * 2 + b * 3, 5)], t)
	return _af(d)

## Drie zwaluwen, hoog in de lucht. 4 beeldjes: ze zwenken, en slaan af en toe met hun vleugels.
static func zwaluwen(k: int) -> Art.Plaat:
	var img := Image.create_empty(270, 60, false, Image.FORMAT_RGBA8)
	const V := [["n.......n", ".nn...nn.", "..nnnnn..", "...nwn..."], [".........", "nnn...nnn", "..nnnnn..", "...nwn..."], ["...nnn...", "..nnnnn..", ".nn.w.nn.", "n.......n"]]
	for i in 3:
		var p := Vector2([158.0, 170.0, 182.0][i], [40.0, 48.0, 37.0][i]) + Vector2(3.0 * sin(k * TAU / 4.0 + i), 2.0 * cos(k * TAU / 4.0 + i))
		var v := Teken.vel(V[[0, 1, 2, 1][(k + i) % 4]], {"n": Color("#5B6A92"), "w": Color("#EAF0F6")}).img
		img.blend_rect(v, Rect2i(Vector2i.ZERO, v.get_size()), Vector2i(p))
	return Hal.snij(img)

const KAT := {"n": Color("#7A4A3A"), "o": Color("#F0A868"), "O": Color("#DB8A52"), "w": Color("#FFF6E6"), "k": Color("#4A3A3A"), "p": Color("#E98F8A"), "y": Color("#9CC069")}
## Een rode kat op de vensterbank. 0 en 1: hij slaapt, zijn staart zwaait; 2: een oog open; 3: kijkt je aan.
static func kat(k: int) -> Art.Plaat:
	var kop: Array = [[".nn....nn...", ".nonnnnon...", ".nooOOOoon..", "nooooooooonn", "nokkooookkoo", "nooowppwoooo", ".nwwwwwwwnoo"], [".nn....nn...", ".nonnnnon...", ".nooOOOoon..", "nooyyooyyonn", "nooykooykooo", "nooowppwoooo", ".nwwwwwwwnoo"]]
	var q: Array = kop[1 if k == 3 else 0].duplicate()
	if k == 2: q[4] = "noykooookkoo"
	var lijf := ["..nnnnnnnn....", "nnoOOooOOonn..", "ooOOooOOoooon.", "oooOoooOooooon", "ooooooooooooon", "ooooooooooooon", "ooooooooooooon"]
	var rijen: Array = []
	for i in 7: rijen.append(q[i] + lijf[i])
	rijen.append(".nwwwwwnnwwwwwwoooooooonn.")
	rijen.append("..nnnnn..nnnnnnnnnnnnnoOn.")
	for i in 9: rijen.append("......................".substr(0, 22 + ([0, 0, 0, 0, 0, 1, 1, 2, 2][i] if k % 2 else 0)) + (["noOn", "noon", "nOon", "noOn", "noon", "nOon", "noOn", "nwwn", ".nn."][i]))
	return Art.Plaat.new(Teken.vel(rijen, KAT).img, 220, 124)

## Een hortensia, vooraan in de hoek.
static func hortensia() -> Art.Plaat:
	var d := Doek.new(120, 90)
	for i in 70:
		var x := 14.0 + 92.0 * Ruis.punt(i, 1, 6)
		var y := 84.0 - (52.0 * sin(PI * clampf((x - 10.0) / 100.0, 0.0, 1.0))) * Ruis.punt(i, 2, 6)
		d.ovaal(x, y, 8.0, 4.6, R.GROEN, 2.4 + (i % 4) * 0.7, 1.4)
	for q: Array in [[32, 46, 15, 0], [62, 32, 17, 1], [90, 50, 15, 0], [50, 66, 14, 1], [78, 72, 13, 0]]:
		var c := Vector2(q[0], q[1])
		var rij: Array = R.BLAUW if q[3] else R.ROZE
		d.ovaal(c.x, c.y, q[2], q[2] * 0.88, rij, func(x: int, y: int) -> float: return 3.2 - (x - c.x) / q[2] * 1.2 + (y - c.y) / q[2] * 1.3, 1.2)
		for i in 34:
			var a := i * 2.399
			var r: float = float(q[2]) * 0.92 * sqrt(i / 34.0)
			var p := c + Vector2(cos(a) * r, sin(a) * r * 0.86)
			var t: float = 1.8 - (p.x - c.x) / q[2] * 1.2 + (p.y - c.y) / q[2] * 1.3
			for b: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, 0)]: d.zet(roundi(p.x) + b.x, roundi(p.y) + b.y, rij if b != Vector2i.ZERO else R.WIT, t if b != Vector2i.ZERO else 1.0)
	var s := _af(d)
	return Art.Plaat.new(s.img, s.dx - 60, s.dy - 84)
