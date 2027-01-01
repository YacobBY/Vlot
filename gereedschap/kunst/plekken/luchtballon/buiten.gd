# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat je vanuit de mand ziet: de lucht, en ver beneden het land met de rivier. Vlakbij is ze een beekje bij een dorp, en ze slingert naar de havenstad aan zee, aan de einder. Zes plaatsen liggen eraan.
## Alles krijgt hier zijn eigen kleur voor de dag en voor de avond.
const M := preload("maten.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://plekken/nachttrein/doek.gd")

const DAG := [Color("#6CB0E3"), Color("#7CBBE9"), Color("#8CC6EE"), Color("#9FD1F1"), Color("#B4DDF4"), Color("#CAE8F4"), Color("#DFF0EE"), Color("#F1F3E2"), Color("#FCF0D8")]
const AVOND := [Color("#3B3E7E"), Color("#4B4C92"), Color("#5E5CA4"), Color("#776DB0"), Color("#957FBB"), Color("#B890BF"), Color("#DBA0B6"), Color("#F5B7A2"), Color("#FFD299")]
const ZON_D := Vector2(226, 52)
const ZON_A := Vector2(214, 103)
const WOLK_D := [Color("#FFFFFF"), Color("#F5F9FD"), Color("#E4EDF8"), Color("#CEDBF0"), Color("#B7C5E5"), Color("#A3B0D8")]
const WOLK_A := [Color("#FFE6C4"), Color("#FBC5AC"), Color("#E3A0AE"), Color("#BC84B0"), Color("#9170A8"), Color("#6E5E98")]
## De rivier: [x, y, halve breedte].
const RIVIER := [[-10, 200, 1.6], [22, 205, 1.7], [56, 203, 1.9], [92, 197, 2.1], [126, 196, 2.4], [160, 199, 2.7], [192, 193, 2.8], [202, 183, 2.6], [182, 174, 2.3], [140, 169, 2.1], [102, 165, 1.9], [82, 157, 1.7], [98, 149, 1.5],
	[138, 145, 1.4], [170, 141, 1.3], [178, 135, 1.2], [160, 130, 1.1], [146, 126, 1.0], [156, 122, 1.2], [166, 119, 2.2]]
static var _bochten: Array = []
static var _wolken: Array = []

static func rivier() -> Array:
	if _bochten.is_empty():
		var lijn := Doek.vloeiend(RIVIER.map(func(q: Array) -> Array: return [q[0], q[1]]))
		for p: Array in lijn:
			var beste := 1e9
			var br := 1.0
			for q: Array in RIVIER:
				var af := Vector2(p[0] - q[0], (p[1] - q[1]) * 2.0).length()
				if af < beste:
					beste = af
					br = q[2]
			_bochten.append([p[0], p[1], br])
	return _bochten

static func _bij_rivier(x: float, y: float) -> Vector2:                     # [afstand, halve breedte]
	var beste := 1e9
	var br := 1.0
	var r := rivier()
	for i in r.size() - 1:
		if absf(r[i][1] - y) > 14.0: continue
		var a := Vector2(r[i][0], r[i][1] * 1.7)
		var c := Vector2(r[i + 1][0], r[i + 1][1] * 1.7)
		var p := Vector2(x, y * 1.7)
		var af := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, c))
		if af < beste:
			beste = af
			br = r[i][2]
	return Vector2(beste, br)

static func lucht(x: int, y: int, avond: bool) -> Color:
	var rij: Array = AVOND if avond else DAG
	var t := clampf((y + 26.0) / (M.EINDER + 26.0), 0.0, 1.0) * (rij.size() - 0.01)
	var z: Vector2 = ZON_A if avond else ZON_D
	var af := Vector2(x + 0.5 - z.x, y + 0.5 - z.y).length()
	if af < (11.0 if avond else 9.0): return Color("#FFF9E4") if not avond else Color("#FFF0B4")
	if af < 30.0: t += (2.0 if af < 18.0 else 1.0) * (1.0 if avond else 1.0)
	if avond and y < 62 and Ruis.punt(x, y + 200, 5) < 0.006: return Color("#FFF6D8")
	return rij[clampi(Doek.trap(t, x, y), 0, rij.size() - 1)]

static func _nevel(c: Color, d: float, avond: bool) -> Color:
	var t := pow(clampf(1.0 - d / 74.0, 0.0, 1.0), 1.3) * 0.80
	t = floorf(t * 7.0) / 7.0                                                # in trapjes: dat houdt het palet klein
	return c.lerp(Color("#CFE4EC") if not avond else Color("#D9A3B4"), t)

static func land(x: int, y: int, avond: bool) -> Color:
	var d := float(y - M.EINDER)
	var diep := 98.0 / maxf(1.0, d)
	# de zee, aan de einder; de kust loopt schuin weg
	var kust := 3.0 + 0.030 * (x - 120.0) + 1.3 * sin(x * 0.11) + 0.8 * sin(x * 0.23 + 1.0)
	if d < kust and x > 96:
		var glans: float = absf(x - (ZON_A if avond else ZON_D).x)
		if glans < 20.0 and Ruis.punt(x / 2, y, 4) < 0.7 - glans * 0.02: return Color("#FFFBE8") if not avond else Color("#FFE3A8")
		if d + 1.0 >= kust: return Color("#F3EBCB") if not avond else Color("#E8B7A6")
		return (Color("#9CCDE2") if Ruis.punt(x / 5, y, 3) < 0.7 else Color("#BFE2EC")) if not avond else (Color("#B58DB8") if Ruis.punt(x / 5, y, 3) < 0.7 else Color("#E3A9B0"))
	var wx := (x - 135.0) * diep
	var wz := diep * 160.0
	var c: Color
	# de rivier
	var r := _bij_rivier(x + 0.5, y + 0.5)
	if r.x < r.y:
		c = (Color("#7DBEDD") if r.x > r.y * 0.45 or Ruis.punt(x / 4, y, 9) < 0.55 else Color("#C9EAF0")) if not avond else (Color("#C48FB4") if r.x > r.y * 0.45 or Ruis.punt(x / 4, y, 9) < 0.5 else Color("#FFCFA8"))
		return _nevel(c, d + 24.0, avond)
	# akkers: een lappendeken, schuin op de blik
	var a := wx * 0.94 + wz * 0.30 + 7.0 * sin(wz * 0.011)
	var b := wz * 0.95 - wx * 0.26
	var k := floori(a / 34.0)
	var l := floori(b / 24.0 + Ruis.heel(k, 2, 3) % 7 * 0.14)
	var h := Ruis.heel(k, l, 12) % 9
	c = [Palet.GRAS[1], Palet.GRAS[2], Palet.GRAS[3], Palet.WEI[1], Palet.WEI[2], Palet.GRAS[2], Palet.ZAND[2], Palet.GRAS[3], Palet.WEI[3]][h]
	if d > 26.0:
		var fa := fposmod(a, 34.0)
		if h in [3, 6, 8] and posmod(floori(a / 3.0), 2) == 0: c = c.darkened(0.06)
		if fa < 1.6: c = Palet.GRAS[4]
		elif Ruis.punt(floori(a / 4.0), floori(b / 5.0), 21) < 0.035: c = Palet.GRAS[5]
	# bossen
	var bos := Ruis.wolk(wx * 0.8 + 900.0, wz * 0.5, 62.0, 6)
	if bos > 0.63: c = Palet.LOOF[4] if Ruis.punt(x / 2, y, 2) < 0.55 else (Palet.LOOF[3] if Ruis.punt(x / 2, y, 2) < 0.85 else Palet.LOOF[5])
	if r.x < r.y + 1.4: c = Palet.GRAS[4] if d > 20.0 else c.darkened(0.08)
	for s: Array in [[70, 148, 30, 4.0], [214, 160, 34, 5.0], [136, 184, 26, 5.0]]:                       # schaduw van de wolken
		if Vector2((x - s[0]) / float(s[2]), (y - s[1]) / float(s[3])).length() < 1.0: c = c * Color(0.84, 0.87, 0.94)
	if avond: c = Color(c.r * 0.60 + 0.06, c.g * 0.50 + 0.04, c.b * 0.74 + 0.16)
	return _nevel(c, d, avond)

## Een wolk van ronde bollen. Elk bolletje is [x, y, straal]; `bodem` = de rij waar hij plat ophoudt. Het licht komt van rechtsboven.
static func wolk(img: Image, bollen: Array, bodem: float, rij: Array, x0 := 0, y0 := 0) -> void:
	var k := Rect2(bollen[0][0], bollen[0][1], 0, 0)
	for q: Array in bollen: k = k.merge(Rect2(q[0] - q[2], q[1] - q[2], q[2] * 2, q[2] * 2))
	for y in range(floori(k.position.y), mini(ceili(k.end.y), int(bodem) + 1)):
		for x in range(floori(k.position.x), ceili(k.end.x) + 1):
			if x - x0 < 0 or y - y0 < 0 or x - x0 >= img.get_width() or y - y0 >= img.get_height(): continue
			var hoog := -INF
			var n := Vector2.ZERO
			var erbij := 0.0
			for q: Array in bollen:
				var v := Vector2(x + 0.5 - q[0], y + 0.5 - q[1]) / float(q[2])
				var s := v.length_squared()
				if s > 1.0: continue
				var z: float = sqrt(1.0 - s) * q[2] + q[1] * 0.35 + (q[3] * 500.0 if q.size() > 3 else 0.0)              # wat lager hangt is dichterbij
				if z > hoog:
					hoog = z
					n = v
					erbij = q[4] if q.size() > 4 else 0.0
			if hoog == -INF: continue
			var t := 1.25 + erbij - n.dot(Vector2(0.55, -0.83)) * 1.7 + clampf(1.0 - (bodem - y) / 13.0, 0.0, 1.0) * 1.9
			img.set_pixel(x - x0, y - y0, rij[clampi(Doek.trap(t, x, y), 0, rij.size() - 1)])

static func bank(zaad: int, x0: float, x1: float, bodem: float, hoog: float) -> Array:       # een rij bollen, in het midden het hoogst
	var uit := []
	var n := int((x1 - x0) / (hoog * 0.42))
	for i in n:
		var t := (i + 0.5) / n
		var r := hoog * (0.34 + 0.30 * sin(t * PI) + 0.16 * Ruis.punt(i, 1, zaad))
		uit.append([lerpf(x0, x1, t), bodem - r * (0.45 + 0.5 * Ruis.punt(i, 2, zaad)), r])
	for i in n / 2:
		var t := 0.2 + 0.6 * Ruis.punt(i, 5, zaad)
		var r := hoog * (0.24 + 0.14 * Ruis.punt(i, 6, zaad))
		uit.append([lerpf(x0, x1, t), bodem - hoog * (0.55 + 0.25 * sin(t * PI)), r])
	return uit

## Een grote stapelwolk: drie rijen bollen achter elkaar, de voorste het laagst.
static func stapel(zaad: int, x0: float, x1: float, bodem: float, hoog: float, r: float) -> Array:
	var uit := []
	for j in 4:
		var n := int((x1 - x0) / (r * 1.05))
		for i in n + 1:
			var t := (i + 0.5 * (j % 2) + 0.4 * (Ruis.punt(i, j, zaad) - 0.5)) / n
			if t < 0.0 or t > 1.0: continue
			var top := hoog * pow(maxf(0.0, sin(t * PI)), 0.62) * (0.80 + 0.24 * Ruis.punt(i, j + 9, zaad))
			var rr := r * (0.72 + 0.55 * Ruis.punt(i, j + 20, zaad)) * (1.12 - j * 0.10)
			uit.append([lerpf(x0, x1, t), bodem - top * (1.0 - j * 0.25) + rr * 0.7, rr, j, [0.55, 0.20, 0.0, 0.10][j]])
	return uit

const ROOD := Color("#D9725F")
const ORANJE := Color("#EE9C72")
const BLAUW := Color("#6F93BE")
const MUUR := Color("#FFF2DC")
const MUUR2 := Color("#E6D2BC")

## Een huisje van `b` breed en `h` hoog, met een puntdak.
static func _huis(img: Image, x: int, y: int, b: int, h: int, dak: Color, avond: bool) -> void:
	for i in b:
		for j in h: _stip(img, x + i, y - j, (MUUR if i > b / 3 else MUUR2), avond)
		var top := mini(i, b - 1 - i)
		for j in mini(top + 1, (b + 1) / 2): _stip(img, x + i, y - h - j, dak if i >= b / 2 else dak.darkened(0.16), avond)
	if h > 2:
		img.set_pixel(x + b / 2, y - 1, Palet.LICHT if avond else Color("#7F95AC"))
		if avond: img.set_pixel(x + 1, y - 1 - h / 4, Palet.LICHT_D)
	elif avond: img.set_pixel(x + b / 2, y, Palet.LICHT)

static func _stip(img: Image, x: int, y: int, k: Color, avond: bool) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): return
	img.set_pixel(x, y, Color(k.r * 0.62 + 0.05, k.g * 0.50 + 0.03, k.b * 0.70 + 0.14) if avond else k)

static func _boom(img: Image, x: int, y: int, r: int, avond: bool) -> void:
	for j in range(-r, r + 1): for i in range(-r, r + 1):
		if i * i + j * j <= r * r + 1: _stip(img, x + i, y - r + j, Palet.LOOF[2] if i - j > 0 else Palet.LOOF[4], avond)

## De zes plaatsen aan de rivier.
static func plaatsen(img: Image, avond: bool) -> void:
	# het beekje: een huisje op een heuveltje
	_huis(img, 30, 197, 7, 4, ROOD, avond)
	for q: Array in [[24, 198, 2], [42, 199, 2], [47, 199, 1]]: _boom(img, q[0], q[1], q[2], avond)
	# het dorp: vijf daken bij een plas
	for q: Array in [[76, 189, 7, 4, ORANJE], [85, 191, 6, 4, ROOD], [93, 188, 8, 5, ROOD], [103, 191, 6, 3, BLAUW], [88, 184, 6, 3, ORANJE], [110, 188, 5, 3, ROOD]]: _huis(img, q[0], q[1], q[2], q[3], q[4], avond)
	for q: Array in [[72, 190, 2], [100, 185, 2], [117, 190, 2]]: _boom(img, q[0], q[1], q[2], avond)
	# Klaverdal: een molen, een stationnetje en een treintje
	for q: Array in [[146, 188, 7, 4, BLAUW], [155, 190, 6, 3, ROOD], [163, 187, 7, 4, ROOD], [172, 189, 6, 3, ORANJE]]: _huis(img, q[0], q[1], q[2], q[3], q[4], avond)
	for j in 9: for i in range(-2 + j / 4, 3 - j / 4): _stip(img, 184 + i, 187 - j, MUUR if i > 0 else MUUR2, avond)
	for i in range(-6, 7):
		_stip(img, 184 + i, 179 - i * 2 / 3, Color("#8B6A5A"), avond)
		_stip(img, 184 + i * 2 / 3, 179 + i, Color("#8B6A5A"), avond)
	# het stadje, met een klokkentoren
	for q: Array in [[108, 161, 5, 3, ROOD], [114, 162, 5, 3, BLAUW], [120, 160, 5, 4, ORANJE], [131, 162, 5, 3, ROOD], [137, 160, 5, 3, ROOD], [143, 162, 4, 2, ORANJE], [113, 157, 4, 2, ROOD], [135, 156, 4, 2, BLAUW]]: _huis(img, q[0], q[1], q[2], q[3], q[4], avond)
	for j in 13: for i in 4: _stip(img, 126 + i, 161 - j, MUUR if i > 1 else MUUR2, avond)
	for j in 4: for i in range(j / 2, 4 - j / 2): _stip(img, 126 + i, 148 - j, BLAUW if i > 1 else BLAUW.darkened(0.15), avond)
	img.set_pixel(127, 151, Palet.LICHT if avond else Color("#FFFDF2"))
	# de stad van de sluis: blokken in rechte rijen
	for i in 7: _huis(img, 96 + i * 5, 143 + (i % 2), 4, 2 + i % 3, [BLAUW, ROOD, BLAUW][i % 3], avond)
	for i in 5: _huis(img, 104 + i * 5, 139, 3, 2, [ROOD, BLAUW][i % 2], avond)
	# de havenstad aan zee, met een vuurtoren
	for i in 13: _huis(img, 168 + i * 4, 124 - (i % 3), 3, 2 + Ruis.heel(i, 1, 4) % 3, [ROOD, ORANJE, BLAUW, ROOD][Ruis.heel(i, 2, 4) % 4], avond)
	for j in 9: for i in 2: _stip(img, 163 + i, 122 - j, Color("#FFFDF6") if j % 4 < 2 else ROOD, avond)
	img.set_pixel(163, 112, Palet.LICHT if avond else Color("#FFF6CC"))
	img.set_pixel(164, 112, Palet.LICHT if avond else Color("#FFF6CC"))
	for q: Array in [[196, 117], [226, 118], [246, 118]]: for i in 3: _stip(img, q[0], q[1] - i, Color("#FFFDF6"), avond)

	if avond:                                                                 # lantaarns in de straten
		for q: Array in [[74, 118, 184, 193, 16], [144, 190, 181, 191, 12], [106, 148, 153, 164, 20], [95, 132, 138, 146, 16], [166, 220, 120, 126, 26], [26, 50, 195, 200, 4]]:
			for i in q[4]:
				var px: int = q[0] + Ruis.heel(i, 31, 8) % (q[1] - q[0])
				var py: int = q[2] + Ruis.heel(i, 32, 8) % (q[3] - q[2])
				if img.get_pixel(px, py).a > 0.0: img.set_pixel(px, py, Palet.LICHT if i % 3 else Palet.VUUR)

static func teken(avond: bool) -> Image:
	var img := Image.create_empty(270, 226 + M.BOVEN, false, Image.FORMAT_RGBA8)
	for y in range(-M.BOVEN, 226):
		for x in 270: img.set_pixel(x, y + M.BOVEN, lucht(x, y, avond) if y < M.EINDER else Color.WHITE)
	var on := Image.create_empty(270, 226, false, Image.FORMAT_RGBA8)
	for y in range(M.EINDER, 226): for x in 270: on.set_pixel(x, y, land(x, y, avond))
	# bergen links aan de einder
	for x in range(0, 130):
		var top := 116.0 - maxf(0.0, (11.0 + 5.0 * sin(x * 0.10 + 1.0) + 3.0 * sin(x * 0.27)) * (1.0 - x / 130.0))
		for y in range(int(top), M.EINDER + 1): on.set_pixel(x, y, (Color("#B9CFE6") if y > top + 2.0 or sin(x * 0.27) < 0.2 else Color("#F4F8FC")) if not avond else (Color("#9C82B6") if y > top + 2.0 or sin(x * 0.27) < 0.2 else Color("#F2B8AE")))
	plaatsen(on, avond)
	var rij: Array = WOLK_A if avond else WOLK_D
	# kleine wolken, boven het land
	wolk(on, stapel(3, 48, 98, 139, 13, 7.0), 139, rij)
	wolk(on, stapel(8, 190, 252, 151, 16, 8.0), 151, rij)
	# grote, vlak onder de mand
	wolk(on, stapel(5, -26, 62, 232, 62, 17.0), 240, rij)
	wolk(on, stapel(11, 196, 306, 232, 74, 19.0), 240, rij)
	img.blend_rect(on, Rect2i(0, 0, 270, 226), Vector2i(0, M.BOVEN))
	# en een paar hoog in de lucht
	wolk(img, stapel(21, 8, 66, 97, 21, 9.0), 97, rij, 0, -M.BOVEN)
	wolk(img, stapel(24, 222, 286, 93, 17, 8.0), 93, rij, 0, -M.BOVEN)
	return img
