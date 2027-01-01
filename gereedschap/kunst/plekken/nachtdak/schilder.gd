# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De achtergrond van het dak bij nacht, recht van voren geschilderd: de lucht, de heuvel met zijn lichtjes, de daken van het dorp, en ons eigen dak met de nok, de loopplank en de schoorsteen.
## Het is hier altijd nacht, dus dit zijn meteen de nachtkleuren. Het licht komt van de maan: van rechtsboven, net als bij de dieren.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const B := 270
const H := 360
const MAAN := Vector2(184, 92)
const NOK := 268                 ## de bovenkant van de nok
const PLANK := 280               ## de loopplank vlak onder de nok, tot PLANK + 13
const PAN0 := 293                ## hier beginnen de rijen pannen

const LUCHT := [Color("#1D2351"), Color("#242B5D"), Color("#2C356B"), Color("#36417A"), Color("#434F89"), Color("#545F97"), Color("#6A71A4"), Color("#8584AE"), Color("#A197B6")]
const HEUVEL := [Color("#8D98C6"), Color("#6673A8"), Color("#556197"), Color("#485389"), Color("#3C467A"), Color("#333C6C")]
const PAN := [Color("#B98CA0"), Color("#9A7190"), Color("#84607F"), Color("#6E4F70"), Color("#573F60"), Color("#443252")]
const PLANKEN := [Color("#C3AAB4"), Color("#A48E9F"), Color("#8C788D"), Color("#70607A"), Color("#544765")]
const STEEN := [Color("#B88698"), Color("#9C6C84"), Color("#835874"), Color("#6C4964"), Color("#553B57"), Color("#42304A")]
const VOEG := Color("#5A4463")

# ------------------------------------------------------------------ lucht

## De kleur van de lucht op een rij. Onder nul loopt hij door voor een lange telefoon.
static func lucht(x: int, y: int) -> Color:
	var t := clampf(y / 250.0, 0.0, 0.9999) * LUCHT.size()
	var i := int(t)
	var rest := t - i
	if i + 1 < LUCHT.size() and ((rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and posmod(x, 4) == (y / 2 % 2) * 2)): i += 1
	var d := Vector2(x + 0.5, y + 0.5).distance_to(MAAN)
	if d < 62.0: i += 2
	elif d < 84.0: i += 1
	return LUCHT[mini(i, LUCHT.size() - 1)]

static func sterren(n: int, hoog: int, zaad: int) -> Array:
	var uit: Array = []
	for i in n:
		var q := Vector2i(Ruis.heel(i, 3, zaad) % B, Ruis.heel(i, 4, zaad) % hoog)
		if Vector2(q).distance_to(MAAN) < 60.0: continue
		uit.append([q, 0.95 if i % 4 == 0 else (0.6 if i % 2 else 0.38), i % 9 == 0])
	return uit

static func _mengkleur(img: Image, x: int, y: int, k: Color, t := 1.0) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): return
	img.set_pixel(x, y, k if t >= 1.0 else img.get_pixel(x, y).lerp(k, t))

## Een rustige nachtwolk: plat van onderen, met een rand van maanlicht.
static func _wolk(img: Image, x: int, y: int, breed: int, zaad: int) -> void:
	var bol: Array = []
	var n := 3 + breed / 24
	for i in n:
		var t := (i + 0.5) / n
		bol.append(Vector3(x - breed / 2.0 + breed * t, y - 1.0, breed * (0.11 + 0.10 * sin(t * PI) + 0.05 * Ruis.punt(i, 1, zaad))))
	for py in range(y - breed / 3, y + 1):
		for px in range(x - breed, x + breed):
			var beste := -9.0
			for q: Vector3 in bol: beste = maxf(beste, 1.0 - Vector2(px - q.x, (py - q.y) * 1.1).length() / q.z)
			if beste < 0.0: continue
			_mengkleur(img, px, py, Color("#A7ACD2") if beste < 0.22 and py < y - 2 else (Color("#7F87B8") if beste < 0.5 else Color("#656EA3")), 0.80)

# ------------------------------------------------------------------ heuvel en dorp

const TOP := Vector2(116, 262)
const STRAAL := Vector2(132, 88)

static func _heuvel(img: Image) -> void:
	# verre bergen
	for x in B:
		var berg := 236.0 - 20.0 * Ruis.vlek(x + 50, 0, 52.0, 4) - 8.0 * Ruis.vlek(x, 0, 19.0, 6)
		for y in range(int(berg), 264): img.set_pixel(x, y, Color("#6F76A8") if y > berg + 1 else Color("#8A8FB8"))
	for x in B:
		for y in range(170, 276):
			var q := (Vector2(x + 0.5, y + 0.5) - TOP) / STRAAL
			if q.length() > 1.0: continue
			var l := q.x * 0.62 - q.y * 0.86
			var w := (Ruis.wolk(x, y * 2.0, 15.0, 3) - 0.5) * 0.34
			var i := 5
			if q.length() > 0.985 and q.x > -0.5: i = 0
			elif l + w > 0.86: i = 1
			elif l + w > 0.60: i = 2
			elif l + w > 0.28: i = 3
			elif l + w > -0.1: i = 4
			if i > 0 and Ruis.punt(x, y, 8) < 0.05: i = maxi(1, i - 1)
			img.set_pixel(x, y, HEUVEL[i])
	# het pad naar de top
	for y in range(182, 270):
		var t := (y - 182) / 88.0
		var m := 122.0 + sin(t * 9.0) * (4.0 + 26.0 * t)
		for x in range(int(m - 0.8 - 2.4 * t), int(m + 0.8 + 2.4 * t) + 1): img.set_pixel(x, y, Color("#9AA2CB") if x > m - 1.0 else Color("#7C86B5"))
	# bomen: een grote op de top, kleine op de helling
	for h in range(174, 186): for x in 2: _mengkleur(img, 101 + x, h, Color("#2A315E") if x == 0 else Color("#4A5488"))
	_boom(img, [[102, 165, 8.0], [95, 169, 5.6], [109, 168, 6.2], [102, 159, 5.6]])
	for q in [[60, 201], [176, 206], [36, 225], [214, 233], [150, 200]]:
		_boom(img, [[q[0], q[1], 4.4], [int(q[0]) + 6, int(q[1]) + 3, 3.4]])
		for h in 3: _mengkleur(img, q[0], int(q[1]) + 4 + h, Color("#2A315E"))
	# huisjes op de heuvel, zo klein als een nagel, en lantaarntjes langs het pad
	for q in [[134, 190, 7], [84, 214, 8], [156, 226, 8], [58, 236, 9]]:
		var b: int = q[2]
		for y in b - 2: for x in b: _mengkleur(img, int(q[0]) + x, int(q[1]) + y, Color("#5B6699") if x > b - 3 else Color("#434D80"))
		for y in b / 2 + 1: for x in range(-1 + y, b + 1 - y): _mengkleur(img, int(q[0]) + x, int(q[1]) - 1 - y, Color("#6A5A86") if x < b / 2 else Color("#8A78A0"))
		for y in 2: for x in 2: _mengkleur(img, int(q[0]) + 2 + x, int(q[1]) + 1 + y, Palet.LICHT_D)
	for q in LICHTJES:
		for y in range(-2, 3): for x in range(-2, 3): if absi(x) + absi(y) < 3: _mengkleur(img, int(q[0]) + x, int(q[1]) + y, Palet.LICHT_D, 0.30)
		_mengkleur(img, q[0], q[1], Palet.LICHT)

static func _boom(img: Image, bollen: Array) -> void:
	var m := Vector2(bollen[0][0], bollen[0][1])
	for y in range(int(m.y) - 16, int(m.y) + 14):
		for x in range(int(m.x) - 16, int(m.x) + 18):
			var beste := 9.0
			var wie: Array = bollen[0]
			for b: Array in bollen:
				var d := Vector2(x - b[0], y - b[1]).length() / float(b[2])
				if d < beste:
					beste = d
					wie = b
			if beste > 1.0 + (Ruis.punt(x, y, 2) - 0.5) * 0.16: continue
			var q := Vector2(x - wie[0], y - wie[1]) / float(wie[2]) - Vector2(0.5, -0.5)
			_mengkleur(img, x, y, Color("#7C88B9") if q.length() < 0.42 else (Color("#4C578C") if q.length() < 0.95 else (Color("#394375") if q.length() < 1.3 else Color("#2C3563"))))

const LICHTJES := [[127, 186], [120, 195], [131, 203], [113, 214], [126, 222], [143, 231], [110, 238], [96, 246], [140, 251], [70, 228], [170, 220], [188, 238], [46, 246], [202, 246]]

## Een huis van achteren: [x, breed, top van de muur, hoogte van het dak, kleur]. De ramen zijn aan: niemand slaapt.
static func _huis(img: Image, x0: int, b: int, y0: int, dak: int, muur: Color, pan: Color, ramen: Array) -> void:
	for x in b:
		var t := 1.0 - absf(x + 0.5 - b / 2.0) / (b / 2.0)
		var top := y0 - roundi(t * dak)
		for y in range(top, 276):
			var k := muur
			if y < top + 3: k = pan.lightened(0.16) if x > b / 2 else pan
			elif x >= b - 2: k = muur.lightened(0.14)
			elif (y - top) % 5 == 0 and y > y0: k = muur.darkened(0.06)
			_mengkleur(img, x0 + x, y, k)
	for r in ramen:
		for y in range(-1, int(r[3]) + 1):
			for x in range(-1, int(r[2]) + 1):
				var rand: bool = x < 0 or y < 0 or x >= int(r[2]) or y >= int(r[3])
				var kruis: bool = x == int(r[2]) / 2 or y == int(r[3]) / 2
				_mengkleur(img, x0 + int(r[0]) + x, int(r[1]) + y, muur.darkened(0.25) if rand else (Palet.LICHT_D if kruis else Palet.LICHT))

static func _dorp(img: Image) -> void:
	var a := Color("#47507F")
	var c := Color("#3A4271")
	var d := Color("#5B4A72")
	var e := Color("#6A557C")
	_huis(img, -8, 34, 244, 20, a, d, [[14, 246, 6, 7], [24, 248, 4, 6]])
	_huis(img, 78, 26, 258, 15, c, d, [[10, 259, 5, 6]])
	_huis(img, 104, 30, 262, 13, a, e, [[7, 262, 5, 5], [18, 262, 5, 5]])
	_huis(img, 150, 28, 257, 16, c, d, [[6, 259, 5, 6], [17, 259, 5, 6]])
	_toren(img)
	_huis(img, 176, 30, 252, 18, a, e, [[12, 250, 6, 7]])
	_huis(img, 200, 28, 260, 14, c, d, [[6, 261, 5, 6], [17, 261, 5, 6]])
	_huis(img, 246, 34, 256, 15, a, d, [[14, 256, 6, 7]])
	# schoorstenen
	for q in [[90, 238, 5, 10], [194, 234, 5, 10], [10, 224, 6, 11], [160, 240, 5, 8]]: for y in q[3]: for x in q[2]: _mengkleur(img, int(q[0]) + x, int(q[1]) + y, Color("#6E5B80") if x == int(q[2]) - 1 or y == 0 else Color("#4C4169"))

## De toren van het plein, met een verlichte klok.
static func _toren(img: Image) -> void:
	for y in range(196, 276):
		for x in range(226, 252): _mengkleur(img, x, y, Color("#6C76A6") if x > 248 else (Color("#434C7E") if x < 232 else (Color("#4E588B") if (y - 196) % 6 or (x + y / 6 * 5) % 11 else Color("#454E80"))))
	for y in range(192, 197): for x in range(223, 255): _mengkleur(img, x, y, Color("#8089B6") if y == 192 else Color("#5A6496"))
	for y in range(152, 192):
		var half := 14.0 * pow((y - 152) / 40.0, 0.80)
		for x in range(int(239 - half), int(239 + half) + 1): _mengkleur(img, x, y, Color("#8A78A4") if x > 239 + half * 0.5 else (Color("#6B5A88") if x > 239 - half * 0.3 else Color("#564873")))
	for y in range(144, 153): _mengkleur(img, 239, y, Color("#8089B6"))
	for y in range(-8, 9):
		for x in range(-8, 9):
			var r := Vector2(x, y).length()
			if r < 8.2: _mengkleur(img, 239 + x, 210 + y, Color("#3A4271") if r > 6.8 else Palet.LICHT)
	for q in [[0, 0], [0, -1], [0, -2], [0, -3], [0, -4], [1, 0], [2, 1], [3, 1]]: _mengkleur(img, 239 + int(q[0]), 210 + int(q[1]), Color("#5B4A55"))
	for y in range(226, 240): for x in range(235, 244): if y > 228 or Vector2(x - 239, y - 230).length() < 4.6: _mengkleur(img, x, y, Color("#2E3566"))

# ------------------------------------------------------------------ ons dak

static func rijen() -> Array:                 ## [van, tot] van elke rij pannen: hoe lager in beeld, hoe groter
	var uit: Array = []
	var y := float(PAN0)
	var h := 11.0
	while y < H + 20:
		uit.append([int(y), int(y + h)])
		y += h
		h += 0.9
	return uit

## Een pan: golvend van links naar rechts, rond van onderen, met de schaduw van de rij erboven.
static func pan(x: int, y: int, r: int, rij: Array) -> Color:
	var b := 15.0 + r * 0.9
	var q := fposmod(x - 135.0 + (b * 0.5 if r % 2 else 0.0), b) / b
	var nr := floori((x - 135.0 + (b * 0.5 if r % 2 else 0.0)) / b)
	var v := (y - int(rij[0])) / float(int(rij[1]) - int(rij[0]))
	var t := 2 + int(Ruis.punt(nr, r, 5) < 0.34)
	if Ruis.punt(nr, r, 6) > 0.86: t -= 1
	if q < 0.08: t = 5
	elif q > 0.58 and q < 0.82: t -= 1
	elif q > 0.92 or q < 0.18: t += 1
	if v < 0.16: t += 2
	elif v < 0.30: t += 1
	if v > 0.86 - 0.16 * sin(q * PI): t = t - 1 if v < 0.94 - 0.10 * sin(q * PI) else 5
	return PAN[clampi(t, 0, 5)]

static func _dak(img: Image) -> void:
	var rr := rijen()
	for r in rr.size():
		for y in range(int(rr[r][0]), mini(H, int(rr[r][1]))):
			for x in B: img.set_pixel(x, y, pan(x, y, r, rr[r]))
	# de nok: halfronde vorsten, achter elkaar
	for x in B:
		var q := fposmod(x - 6.0, 21.0) / 21.0
		var hoog := NOK + (1 if q < 0.10 else 0)
		for y in range(hoog, PLANK):
			var v := (y - NOK) / float(PLANK - NOK)
			var t := 1 if v < 0.24 else (2 if v < 0.52 else (3 if v < 0.80 else 4))
			if y == hoog: t = 0
			if q < 0.07: t = 5
			elif q < 0.16: t = maxi(0, t - 1)
			elif q > 0.90: t += 1
			img.set_pixel(x, y, PAN[clampi(t, 0, 5)])
	# de loopplank
	for x in B:
		for y in range(PLANK, PAN0):
			var h := y - PLANK
			var t := 2
			var stuk := floori((x + (30 if h > 5 else 0)) / 74.0)
			if h == 0 or h == 6: t = 0
			elif h == 5: t = 4
			elif h == 12: t = 4
			elif h == 11: t = 3
			elif Ruis.punt(x >> 4, h + stuk * 20, 4) < 0.22: t = 1 if Ruis.punt(x >> 4, h, 9) < 0.5 else 3
			if posmod(x + (30 if h > 5 else 0), 74) == 0: t = 4
			if posmod(x + (30 if h > 5 else 0), 74) in [4, 70] and h in [3, 9]: t = 4
			img.set_pixel(x, y, PLANKEN[t])
		for y in range(PAN0, PAN0 + 3): img.set_pixel(x, y, img.get_pixel(x, y).lerp(PAN[5], 0.55))
	for x0 in [22, 96, 170, 244]:                          # de beugels
		for y in range(PAN0 - 1, PAN0 + 6): for x in 4: img.set_pixel(x0 + x, y, Color("#8189B2") if x == 3 else Color("#555C8A"))

const SCHOOR := Rect2i(28, 176, 46, 108)

static func _schoorsteen(img: Image) -> void:
	for y in range(SCHOOR.position.y, SCHOOR.end.y):
		for x in range(SCHOOR.position.x, SCHOOR.end.x):
			var a := x - SCHOOR.position.x
			var laag := (y - SCHOOR.position.y) / 6
			var in_ := (y - SCHOOR.position.y) % 6
			var langs := a + (6 if laag % 2 else 0)
			var nr := langs / 12
			var t := 2 + int(Ruis.punt(nr, laag, 7) < 0.3) - int(Ruis.punt(nr, laag, 8) < 0.22)
			if a > SCHOOR.size.x - 8: t -= 1                    # de kant van de maan
			elif a < 8: t += 1
			var k: Color = STEEN[clampi(t, 0, 5)]
			if in_ == 5 or langs % 12 == 0: k = VOEG if a <= SCHOOR.size.x - 8 else VOEG.lightened(0.10)
			elif in_ == 0: k = k.lightened(0.07)
			if a == 0: k = STEEN[5]
			if a == SCHOOR.size.x - 1: k = STEEN[0]
			if laag < 2 and y < SCHOOR.position.y + 6: k = k.darkened(0.14)
			img.set_pixel(x, y, k)
	# de dekplaat, en twee potten erop
	for y in range(168, 177):
		for x in range(23, 80): img.set_pixel(x, y, Color("#B3B0CC") if y == 168 or x > 76 else (Color("#8D8BB0") if y < 174 else Color("#6A6992")))
	for x0 in [32, 54]:
		for y in range(151, 168):
			var uit := 1 if y < 155 else 0
			for x in range(-uit, 15 + uit):
				var t := 1 if x > 10 else (2 if x > 4 else 3)
				if y == 151: t = 0
				if y == 155: t = 4
				img.set_pixel(x0 + x, y, PAN[t])
		for x in range(1, 14): img.set_pixel(x0 + x, 151, PAN[5] if x > 1 and x < 13 else PAN[0])
	# lood aan de voet
	for x in range(26, 77):
		for y in range(NOK + 6, NOK + 13): img.set_pixel(x, y, Color("#8A90B6") if y == NOK + 6 else (Color("#6A719C") if y < NOK + 11 else Color("#535A86")))
	for x in range(20, 83): for y in range(NOK + 13, NOK + 15): img.set_pixel(x, y, img.get_pixel(x, y).lerp(PAN[5], 0.5))

## Alles samen.
static func teken() -> Image:
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for y in range(0, 280): for x in B: img.set_pixel(x, y, lucht(x, y) if y < 262 else HEUVEL[5])
	for s in sterren(84, 170, 11):
		_mengkleur(img, s[0].x, s[0].y, Color("#FFF8E0"), s[1])
		if s[2]: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _mengkleur(img, s[0].x + d.x, s[0].y + d.y, Color("#FFF8E0"), 0.34)
	_wolk(img, 118, 138, 50, 3)
	_wolk(img, 14, 112, 46, 8)
	_wolk(img, 258, 150, 40, 5)
	_heuvel(img)
	_dorp(img)
	_dak(img)
	_schoorsteen(img)
	return img
