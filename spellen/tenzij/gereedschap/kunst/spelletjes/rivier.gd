# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sluizenvaart: stukken rivier van bovenaf, die aan elkaar passen. Elk stuk is 430 x 430; de rivier komt onderaan binnen op kolom 215 (dat is 135 op het scherm) en gaat bij een splitsing
## links of rechts verder op kolom 135 of 295. Aan de boven- en onderrand is het gras effen, zodat je geen naad ziet.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const S := 430
const M := 215.0
const BREED := 30.0                      ## halve breedte van het water
const STAM := [[215, 440], [209, 372], [214, 300], [215, 232], [215, 206]]
const LINKS := [[215, 214], [207, 176], [176, 136], [145, 92], [135, 44], [135, -12]]
const WATER: Array = [Color("#E4F7F3"), Color("#B9E6EC"), Color("#93D2E4"), Color("#74BEDB"), Color("#5CA8CF"), Color("#4B92BF"), Color("#417CAB"), Color("#3A6893"), Color("#34567B"), Color("#2C4463")]
const GRAS: Array = [Color("#F0F2AE"), Color("#D6E48F"), Color("#BBD580"), Color("#A0C579"), Color("#86B276"), Color("#6D9B73"), Color("#587F70"), Color("#48686B"), Color("#3C5264"), Color("#333F55")]

static func rechts() -> Array: return LINKS.map(func(q: Array) -> Array: return [430 - q[0], q[1]])

static func _punten(l: Array) -> PackedVector2Array:
	var uit := PackedVector2Array()
	for q: Array in Vel.vloeiend(l): uit.append(Vector2(q[0], q[1]))
	return uit

static func _af(q: Vector2, l: PackedVector2Array) -> float:
	var d := INF
	for i in l.size() - 1:
		if absf(q.y - l[i].y) > 90.0 and absf(q.y - l[i + 1].y) > 90.0: continue
		d = minf(d, q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, l[i], l[i + 1])))
	return sqrt(d)

## Gras, met onder en boven een effen rand.
static func _gras(v: Vel, zaad: int) -> void:
	for y in S:
		var rand := clampf(minf(y, S - 1 - y) / 26.0, 0.0, 1.0)
		for x in S:
			var t := 3
			var w := Ruis.wolk(x, y * 1.5, 34.0, zaad)
			if w > 0.5 + 0.5 * (1.0 - rand) + 0.10 and rand > 0.2: t = 2
			elif w < 0.5 - 0.5 * (1.0 - rand) - 0.14 and rand > 0.2: t = 4
			var p := Ruis.punt(x, y, 77)
			if p < 0.012: t += 1
			elif p > 0.993: t -= 1
			v.zet(x, y, GRAS, t)
	for i in 120:                                # pollen en bloemetjes
		var x := Ruis.heel(i, 1, zaad) % S
		var y := 30 + Ruis.heel(i, 2, zaad) % (S - 60)
		if i % 4 == 0:
			var k: Array = [R.GOUD, R.PAPIER, R.ROZE][i % 3]
			v.zet(x, y, k, 2); v.zet(x + 1, y, k, 3); v.zet(x, y + 1, GRAS, 5)
		else: for q: Array in [[-2, 0], [0, -1], [2, 0]]: v.zet(x + q[0], y + q[1], GRAS, 5); v.zet(x + q[0], y + q[1] - 1, GRAS, 4)

## Water, met een zandrand en een donkere waterlijn. `af`(q) = hoe ver een punt buiten (+) of binnen (-) het water ligt.
static func _water(v: Vel, af: Callable, zaad: int, oever: Array = R.ZANDSTEEN) -> void:
	for y in S:
		for x in S:
			var d: float = af.call(Vector2(x + 0.5, y + 0.5))
			if d > 7.0: continue
			if d > 3.6:
				if Ruis.punt(x, y, 9) < 0.4: v.zet(x, y, oever, 4)
			elif d > 0.0: v.zet(x, y, oever, 2 + int(d < 1.4) * 2 + int(Ruis.punt(x, y, 8) < 0.2))
			else:
				var t := 4
				if d > -2.2: t = 6
				elif d > -5.0: t = 5
				elif d < -13.0 and Ruis.wolk(x * 1.2, y * 0.6, 17.0, zaad) > 0.47: t = 3
				var g := Ruis.vlek(x * 0.8, y * 3.0, 9.0, zaad + 5)
				if g > 0.80 and d < -6.0: t = 2
				v.zet(x, y, WATER, t)

static func vork_af() -> Callable:
	var a := _punten(STAM)
	var b := _punten(LINKS)
	var c := _punten(rechts())
	return func(q: Vector2) -> float: return minf(_af(q, a), minf(_af(q, b), _af(q, c))) - BREED

# ------------------------------------------------------------------ wat er langs staat

static func schaduw(v: Vel, x: float, y: float, rx: float, ry: float) -> void:
	for j in range(int(y - ry), int(y + ry) + 1): for i in range(int(x - rx), int(x + rx) + 1): if Vector2((i + 0.5 - x) / rx, (j + 0.5 - y) / ry).length() < 1.0: v.tint(i, j, 2)

static func boom(v: Vel, x: float, y: float, r := 15.0, rij: Array = R.GROEN, zaad := 1) -> void:
	schaduw(v, x - 4, y, r * 0.95, r * 0.4)
	v.blok(x - 2, y - r * 0.8, x + 2, y + 1, R.NOOT, 4)
	for q: Array in [[0, -1.35, 1.0], [-0.55, -0.9, 0.72], [0.6, -0.95, 0.72]]: v.ov(x + q[0] * r, y + q[1] * r, r * q[2], r * q[2] * 0.9, rij, func(px: int, py: int) -> int: return 3 + int(Ruis.vlek(px, py, 4.0, zaad) < 0.36) - int(Ruis.vlek(px, py, 3.5, zaad + 4) > 0.70), {"bol": true})

static func den(v: Vel, x: float, y: float, h := 34.0) -> void:
	schaduw(v, x - 3, y, h * 0.34, h * 0.14)
	v.blok(x - 1.5, y - 6, x + 1.5, y + 1, R.NOOT, 5)
	for i in 3: v.vh([[x - h * (0.34 - i * 0.07), y - 4 - i * h * 0.24], [x, y - h * (0.5 + i * 0.25)], [x + h * (0.34 - i * 0.07), y - 4 - i * h * 0.24]], R.PETROL, func(px: int, py: int) -> int: return 4 + int(px < x - 1) + int(Ruis.punt(px, py, 3) < 0.2))

static func struik(v: Vel, x: float, y: float, r := 7.0) -> void:
	schaduw(v, x - 2, y, r, r * 0.4)
	v.ov(x, y - r * 0.5, r, r * 0.7, R.GROEN, func(px: int, py: int) -> int: return 3 + int(Ruis.vlek(px, py, 3.0, 2) < 0.4), {"bol": true})

static func huis(v: Vel, x: float, y: float, b: float, h: float, muur: Array, dak: Array) -> void:
	schaduw(v, x - 8, y, b * 0.6, 5)
	v.blok(x - b / 2, y - h, x + b / 2, y, muur, func(_px: int, py: int) -> int: return 2 + int(posmod(py, 4) == 0))
	v.vh([[x - b / 2 - 3, y - h + 2], [x - b / 2 + 5, y - h - b * 0.42], [x + b / 2 - 5, y - h - b * 0.42], [x + b / 2 + 3, y - h + 2]], dak, func(px: int, py: int) -> int: return 2 + int(posmod(py, 4) == 0) + int(posmod(px + (py / 4) * 3, 7) == 0))
	v.blok(x - 3.5, y - 12, x + 3.5, y, R.NOOT, 4)
	for k: float in [-1.0, 1.0]: if b > 26: v.blok(x + k * b * 0.3 - 3, y - h + 5, x + k * b * 0.3 + 3, y - h + 12, R.BLAUW, 3)
	v.blok(x + b * 0.2, y - h - b * 0.42 - 5, x + b * 0.2 + 5, y - h - b * 0.42 + 3, R.BAKSTEEN, 3)

static func molen(v: Vel, x: float, y: float) -> void:
	schaduw(v, x - 8, y, 22, 6)
	v.vh([[x - 14, y], [x - 9, y - 40], [x + 9, y - 40], [x + 14, y]], R.PAPIER, func(px: int, _py: int) -> int: return 2 + int(px < x - 5))
	v.ov(x, y - 41, 10, 7, R.ROOD, 3, {"bol": true})
	v.blok(x - 4, y - 13, x + 4, y, R.NOOT, 4)
	v.blok(x - 3, y - 30, x + 3, y - 24, R.BLAUW, 4)

static func riet(v: Vel, x: float, y: float, n := 5) -> void:
	for i in n:
		var px := x + i * 3.0 - n * 1.5
		var h := 9.0 + Ruis.heel(i, int(x), 3) % 7
		v.st([[px, y], [px + 1.5, y - h]], 1.2, GRAS, 5, {"lijn": false, "kant": false})
		if i % 2 == 0: v.blok(px + 0.5, y - h - 3, px + 2.5, y - h + 1, R.NOOT, 3, {"lijn": false})

static func hek(v: Vel, x0: float, x1: float, y: float) -> void:
	for h: float in [4.0, 9.0]: v.blok(x0, y - h, x1, y - h + 2, R.PAPIER, 2)
	var x := x0
	while x <= x1:
		v.blok(x - 1, y - 12, x + 1.5, y + 1, R.PAPIER, 1)
		x += 11.0

static func hooi(v: Vel, x: float, y: float) -> void:
	schaduw(v, x - 3, y, 13, 4)
	v.ov(x, y - 7, 11, 9, R.GOUD, func(px: int, py: int) -> int: return 3 + int(posmod(px * 3 + py * 5, 7) < 2), {"bol": true})

static func akker(v: Vel, r: Rect2i, rij: Array) -> void:
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x):
		var k := posmod(x + y / 3, 9)
		v.zet(x, y, R.NOOT if k > 5 else rij, 3 if k > 5 else 3 + int(k == 0) + int(Ruis.punt(x, y, 4) < 0.25))

# ------------------------------------------------------------------ de stukken

static func licht(x: int, y: int) -> float: return 0.0 if (x + y) % 1 == 0 else 0.0

static func _sluis(v: Vel) -> void:                # stenen wanden naast de sluisdeur
	for k: float in [-1.0, 1.0]:
		var x0 := M + k * BREED - (13.0 if k < 0.0 else 0.0)
		v.blok(x0, 250, x0 + 13, 300, R.MARMER, func(x: int, y: int) -> int: return 3 + int(posmod(y, 8) == 0) * 2 + int(Ruis.punt(x / 4, y / 8, 3) < 0.2))
		v.blok(x0 - 1, 246, x0 + 14, 252, R.MARMER, 2)

static func stad() -> Image:
	var v := Vel.new(S, S)
	_gras(v, 11)
	# een stenen kade langs de stam
	for y in range(210, S): for x in range(118, 312): if y > 232 + absf(x - M) * 0.3 and y < S - 2 + 4: v.zet(x, y, R.STOEP, 2 + int(posmod(y, 9) == 0 or posmod(x + (y / 9) * 7, 15) == 0) * 2 + int(Ruis.punt(x / 15, y / 9, 6) < 0.2))
	for y in range(396, S):                        # naar de onderrand toe weer gras
		for x in range(118, 312): if Ruis.punt(x, y, 2) < (y - 396) / 26.0: v.zet(x, y, GRAS, 3)
	_water(v, vork_af(), 21, R.MARMER)
	_sluis(v)
	for q: Array in [[106, 262, 34, 26, R.ROZE, R.ROOD], [70, 300, 38, 30, R.ZANDSTEEN, R.PETROL], [118, 336, 32, 28, R.BAKSTEEN, R.LILA], [64, 372, 36, 30, R.MARMER, R.ROOD], [330, 268, 36, 30, R.ZANDSTEEN, R.ROOD], [368, 312, 34, 26, R.BAKSTEEN, R.BLAUW], [318, 344, 38, 30, R.ROZE, R.PETROL], [366, 384, 34, 28, R.MARMER, R.LILA]]: huis(v, q[0], q[1], q[2], q[3], q[4], q[5])
	for q: Array in [[28, 290, 15], [30, 352, 17], [404, 282, 16], [402, 350, 15], [92, 190, 14], [338, 186, 15], [214, 84, 17], [188, 50, 13], [244, 52, 14], [60, 110, 15], [372, 104, 16], [26, 190, 14], [402, 200, 13]]: boom(v, q[0], q[1], q[2], R.GROEN, int(q[0]))
	for q: Array in [[150, 196], [282, 198], [214, 128], [96, 74], [336, 66]]: struik(v, q[0], q[1])
	for q: Array in [[112, 128], [318, 130], [100, 36], [330, 36]]: riet(v, q[0], q[1])
	return v.klaar(licht)

## Het begin: een recht stuk, met een steigertje. Het past onder het eerste stuk.
static func beginstuk() -> Image:
	var v := Vel.new(S, S)
	_gras(v, 17)
	var a := _punten([[215, -20], [215, 120], [221, 240], [215, 360], [215, 450]])
	_water(v, func(q: Vector2) -> float: return _af(q, a) - BREED, 23)
	for i in 6: v.blok(246 + i * 7, 64, 252 + i * 7, 82, R.HOUT, 3 + i % 2)
	for q: Array in [[250, 84], [284, 84]]: v.blok(q[0], q[1] - 4, q[0] + 4, q[1] + 6, R.NOOT, 4)
	for q: Array in [[120, 60, 36, 28, R.ROZE, R.PETROL], [330, 70, 38, 30, R.ZANDSTEEN, R.ROOD], [90, 150, 34, 28, R.MARMER, R.LILA]]: huis(v, q[0], q[1], q[2], q[3], q[4], q[5])
	for q: Array in [[150, 110, 15], [300, 130, 16], [350, 180, 14], [60, 90, 14], [130, 210, 15], [310, 250, 16]]: boom(v, q[0], q[1], q[2], R.GROEN, int(q[0]))
	for q: Array in [[176, 90], [262, 160], [174, 180]]: riet(v, q[0], q[1])
	return v.klaar(licht)

static func land() -> Image:
	var v := Vel.new(S, S)
	_gras(v, 31)
	akker(v, Rect2i(20, 250, 96, 60), R.GROEN)
	akker(v, Rect2i(322, 60, 84, 66), R.GOUD)
	akker(v, Rect2i(18, 60, 70, 50), R.GROEN)
	_water(v, vork_af(), 41)
	_sluis(v)
	hek(v, 18, 120, 246); hek(v, 18, 120, 316); hek(v, 316, 412, 250)
	molen(v, 342, 236)
	for q: Array in [[86, 372, 44, 30, R.BAKSTEEN, R.ROOD], [364, 352, 46, 28, R.NOOT, R.GOUD]]: huis(v, q[0], q[1], q[2], q[3], q[4], q[5])
	for q: Array in [[44, 380, 15], [392, 300, 14], [214, 86, 16], [188, 56, 12], [248, 60, 14], [94, 190, 15], [404, 190, 14], [40, 170, 15], [306, 180, 12]]: boom(v, q[0], q[1], q[2], R.GROEN, int(q[0]))
	for q: Array in [[300, 300], [320, 322], [138, 340]]: hooi(v, q[0], q[1])
	for q: Array in [[152, 200], [286, 204], [214, 130], [130, 290]]: struik(v, q[0], q[1])
	for q: Array in [[178, 340], [252, 380], [180, 400], [108, 96], [322, 140], [104, 40], [326, 30], [250, 320]]: riet(v, q[0], q[1], 6)
	return v.klaar(licht)

static func bos() -> Image:
	var v := Vel.new(S, S)
	_gras(v, 51)
	_water(v, vork_af(), 61)
	_sluis(v)
	var i := 0
	for q: Array in [[30, 70], [62, 50], [90, 92], [40, 120], [76, 150], [22, 176], [100, 196], [56, 214], [26, 250], [96, 252], [62, 284], [130, 300], [28, 318], [98, 336], [60, 364], [132, 366], [30, 392], [90, 398], [214, 70], [192, 44], [238, 46], [214, 104], [338, 60], [376, 44], [404, 84], [350, 104], [384, 134], [336, 158], [410, 174], [362, 196], [330, 232], [392, 236], [304, 300], [350, 282], [404, 296], [326, 336], [376, 342], [300, 376], [410, 366], [350, 396]]:
		i += 1
		if i % 3 == 0: boom(v, q[0], q[1], 13 + i % 4, R.GROEN if i % 2 else R.PETROL, i)
		else: den(v, q[0], q[1], 32 + (i * 7) % 12)
	for q: Array in [[150, 204], [284, 206], [214, 134]]: struik(v, q[0], q[1])
	for q: Array in [[178, 330], [252, 360], [180, 404], [110, 110], [324, 120], [100, 40], [330, 36]]: riet(v, q[0], q[1], 6)
	return v.klaar(licht)

## Een meer: hier eindigt de tocht. De boot komt van onderen en blijft in het midden liggen.
static func meer(soort: int) -> Image:
	var v := Vel.new(S, S)
	_gras(v, 71 + soort)
	var a := _punten([[215, 440], [209, 372], [214, 300]])
	_water(v, func(q: Vector2) -> float:
		var hoek := (q - Vector2(215, 190)).angle()
		var r := 1.0 + 0.06 * sin(hoek * 3.0 + soort) + 0.04 * sin(hoek * 5.0 + 1.0)
		return minf(_af(q, a) - BREED, (((q - Vector2(215, 196)) / Vector2(118, 96)).length() / r - 1.0) * 96.0), 81 + soort)
	for q: Array in [[24, 80, 16], [60, 44, 15], [110, 34, 14], [330, 36, 15], [376, 60, 17], [408, 110, 14], [26, 340, 16], [60, 392, 14], [392, 360, 16], [350, 396, 14], [404, 300, 13], [30, 280, 13]]: boom(v, q[0], q[1], q[2], R.GROEN, int(q[0]))
	for q: Array in [[108, 262], [322, 260], [140, 110], [292, 108], [180, 320], [252, 322]]: riet(v, q[0], q[1], 7)
	for q: Array in [[90, 330], [340, 330], [150, 78], [280, 76]]: struik(v, q[0], q[1], 8)
	return v.klaar(licht)

## Wat er boven het laatste stuk ligt op een hoog scherm: gras met bomen, of water.
static func gras() -> Image:
	var v := Vel.new(S, S)
	_gras(v, 88)
	for q: Array in [[40, 60, 16], [90, 120, 15], [150, 50, 14], [205, 100, 17], [262, 44, 15], [310, 110, 16], [370, 60, 15], [404, 140, 16], [30, 180, 15], [120, 210, 16], [188, 190, 14], [250, 230, 16], [330, 200, 15], [390, 260, 16], [60, 290, 16], [150, 300, 15], [290, 310, 14], [360, 340, 15], [40, 370, 14], [210, 350, 15]]: boom(v, q[0], q[1], q[2], R.GROEN, int(q[0]))
	return v.klaar(licht)
static func water() -> Image:
	var v := Vel.new(S, S)
	_water(v, func(q: Vector2) -> float: return -60.0, 95)
	return v.klaar(licht)

## Het eilandje van de friet.
static func eiland() -> Vel:
	var v := Vel.new(190, 90)
	v.ov(95, 50, 90, 36, R.ZANDSTEEN, func(x: int, y: int) -> int: return 2 + int(y > 76) + int(Ruis.punt(x, y, 4) < 0.15))
	v.ov(95, 44, 76, 27, GRAS, func(x: int, y: int) -> int: return 3 + int(Ruis.vlek(x, y * 2, 9.0, 3) < 0.4), {"lijn": false})
	return v

## De zee: de rivier gaat open, en dan is er alleen nog water.
static func zee() -> Image:
	var v := Vel.new(S, S)
	_gras(v, 91)
	for y in S: for x in S:                         # strand
		var d := (y - 262.0) - 14.0 * sin(x * 0.03) - absf(x - M) * 0.10
		if d < 26.0 + 5.0 * Ruis.vlek(x, y, 12.0, 4): v.zet(x, y, R.ZANDSTEEN, 2 + int(Ruis.punt(x, y, 3) < 0.10) + int(Ruis.vlek(x, y * 2, 14.0, 6) < 0.3))
	var a := _punten(STAM)
	_water(v, func(q: Vector2) -> float: return minf(_af(q, a) - BREED, (q.y - 236.0) - 14.0 * sin(q.x * 0.03) - absf(q.x - M) * 0.10), 95)
	for q: Array in [[40, 330, 14], [90, 372, 16], [350, 350, 15], [396, 392, 14], [30, 396, 13]]: boom(v, q[0], q[1], q[2], R.GROEN, int(q[0]))
	# een vuurtoren
	schaduw(v, 326, 286, 20, 6)
	for i in 5: v.vh([[336 - 13 + i * 1.4, 288 - i * 13], [336 - 11.6 + i * 1.4, 275 - i * 13], [336 + 11.6 - i * 1.4, 275 - i * 13], [336 + 13 - i * 1.4, 288 - i * 13]], R.ROOD if i % 2 == 0 else R.PAPIER, 2)
	v.blok(326, 212, 346, 224, R.BLAUW, 1); v.vh([[323, 213], [336, 200], [349, 213]], R.ROOD, 3); v.blok(324, 222, 348, 226, R.PAPIER, 3)
	v.blok(332, 276, 340, 288, R.NOOT, 4)
	for q: Array in [[96, 268, R.ROOD], [120, 276, R.BLAUW]]: v.ov(q[0], q[1], 12, 7, q[2], func(x: int, _y: int) -> int: return 2 if posmod(x, 8) < 4 else 4)
	return v.klaar(licht)

# ------------------------------------------------------------------ de boot en de rest

## De boot, schuin van voren: een ronde houten schuit.
static func boot() -> Vel:
	var v := Vel.new(80, 50)
	v._vorm(Rect2(12, 8, 56, 34), func(q: Vector2) -> bool: return ((q - Vector2(40, 18)) / Vector2(26, 20)).length() < 1.0 and q.y > 16.0 or ((q - Vector2(40, 17)) / Vector2(26, 8)).length() < 1.0, R.ROOD, func(_x: int, y: int) -> int: return 2 + int(y > 26) + int(y > 32), {})
	v.ov(40, 17, 26, 8, R.NOOT, 2)
	v.ov(40, 18, 22.5, 5.8, R.NOOT, 5)
	v.blok(22, 15, 58, 18, R.HOUT, 2)
	for x in range(10, 70): if v.vol(x, 26): v.zet(x, 26, R.PAPIER, 1)
	for x in range(10, 70): if v.vol(x, 27): v.zet(x, 27, R.PAPIER, 3)
	v.omlijn(7)
	return v

static func voorkant() -> Vel:            # de rand vooraan, over wie erin zit
	var v := boot()
	for y in 50: for x in 80: if y < 20 or y < 23 and absf(x - 40) < 21: v.wis(x, y)
	return v

static func mast(op: bool) -> Vel:
	var v := Vel.new(70, 90)
	if op: v.st([[35, 80], [35, 14]], 3.0, R.NOOT, 3); v.ov(35, 12, 2.6, 2.6, R.GOUD, 2)
	else: v.st([[10, 76], [64, 62]], 3.0, R.NOOT, 3); v.ov(64, 62, 2.6, 2.6, R.GOUD, 2)
	v.omlijn(7)
	return v

static func vlag(nat: bool, k: int) -> Vel:
	var v := Vel.new(44, 44)
	if nat:
		v.vh([[8, 6], [18, 8], [20, 20], [17, 32 + k], [12, 33 - k], [8, 30]], R.BLAUW, func(x: int, _y: int) -> int: return 4 + int(posmod(x, 5) < 2))
		for q: Array in [[11, 36 + k * 2], [16, 38 - k]]: v.blok(q[0], q[1], q[0] + 1.5, q[1] + 3, WATER, 2, {"lijn": false})
	else:
		for x in range(8, 34):
			var g := sin(x * 0.34 + k * 1.57) * 2.2 * (x - 8) / 20.0
			for y in range(6, 23): v.zet(x, int(y + g), R.BLAUW if y < 14 else R.PAPIER, 2 + int(cos(x * 0.34 + k * 1.57) > 0.3))
	v.omlijn(7)
	return v

static func lamp(aan: bool) -> Vel:
	var v := Vel.new(24, 30)
	v.st([[12, 4], [12, 8]], 2.0, R.IJZER, 3)
	v.blok(6, 8, 18, 22, R.GOUD if aan else R.BLAUW, 1 if aan else 6, {"rond": 2.0})
	v.blok(5, 6, 19, 9, R.IJZER, 3); v.blok(5, 21, 19, 24, R.IJZER, 3)
	if aan: v.ov(12, 15, 3, 4, R.PAPIER, 0, {"kant": false, "lijn": false})
	v.omlijn(7)
	return v

static func deur(open: int) -> Vel:            # de sluisdeuren van voren: 0 dicht, 1 half, 2 open
	var v := Vel.new(80, 46)
	var b: float = [29.5, 16.0, 4.0][open]
	for k: float in [-1.0, 1.0]:
		var x := 40 + k * 29.5
		v.blok(minf(x, x - k * b), 10, maxf(x, x - k * b), 38, R.NOOT, func(px: int, _py: int) -> int: return 3 + int(posmod(px, 5) == 0))
		if open < 2: for y: float in [14.0, 32.0]: v.blok(minf(x, x - k * b), y, maxf(x, x - k * b), y + 2.5, R.IJZER, 3)
	v.omlijn(7)
	return v

static func bordje(kant: int) -> Vel:        # een pijlbord aan een paal; kant -1 links, 1 rechts
	var v := Vel.new(100, 50)
	v.st([[50, 20], [50, 48]], 3.0, R.NOOT, 4)
	var p := [[14, 6], [78, 6], [90, 17], [78, 28], [14, 28]]
	if kant < 0: p = p.map(func(q: Array) -> Array: return [100 - q[0], q[1]])
	v.vh(p, R.PAPIER, 1)
	v.omlijn(6)
	return v

static func lelie(k: int) -> Vel:
	var v := Vel.new(40, 24)
	v._vorm(Rect2(6, 6, 28, 14), func(q: Vector2) -> bool: return ((q - Vector2(20, 13)) / Vector2(13, 6)).length() < 1.0 and not (q.x > 20 and absf(q.y - 13.0) < (q.x - 20.0) * 0.35), R.GROEN, 3, {})
	if k == 1: v.ov(18, 9, 4, 3.4, R.ROZE, 1); v.ov(18, 8, 1.5, 1.3, R.GOUD, 2)
	v.omlijn(6)
	return v

static func kikker(k: int) -> Vel:
	var v := Vel.new(34, 30)
	v.ov(17, 19, 10, 7.5, R.GROEN, 2, {"bol": true})
	v.ov(8, 24, 5, 3, R.GROEN, 3); v.ov(26, 24, 5, 3, R.GROEN, 3)
	for x: float in [12.0, 22.0]:
		v.ov(x, 10.5, 3.8, 3.8, R.GROEN, 2); v.ov(x, 10, 2.3, 2.3, R.PAPIER, 0, {"lijn": false}); v.blok(x - 0.5, 9.5, x + 1.0, 11.5, R.NOOT, 8, {"lijn": false, "kant": false})
	if k == 0: v.st([[12, 19], [17, 21], [22, 19]], 1.3, R.NOOT, 6, {"lijn": false, "kant": false})
	else: v.ov(17, 20, 5, 4, R.ROOD, 5, {"lijn": false}); v.ov(17, 22, 3, 1.5, R.ROZE, 2, {"lijn": false, "kant": false})
	v.omlijn(7)
	return v

static func kraam() -> Vel:               # de frietkraam
	var v := Vel.new(90, 90)
	v.blok(14, 40, 76, 82, R.PAPIER, 2)
	v.blok(18, 46, 72, 64, R.NOOT, 6)
	v.blok(10, 64, 80, 70, R.HOUT, 2)
	for i in 6: v.vh([[10 + i * 12, 26], [22 + i * 12, 26], [22 + i * 12 - (1 if i > 2 else 0), 42], [10 + i * 12, 42]], R.ROOD if i % 2 == 0 else R.PAPIER, 2)
	v.vh([[33, 24], [30, 6], [60, 6], [57, 24]], R.ROOD, 3)
	for i in 6: v.blok(33 + i * 4, 0 + (i * 3) % 5, 36 + i * 4, 10, R.GOUD, 2)
	v.omlijn(7)
	return v

static func lampions() -> Vel:            # een slinger met lampions tussen twee palen
	var v := Vel.new(200, 70)
	for x: float in [8.0, 192.0]: v.st([[x, 12], [x, 66]], 3.0, R.NOOT, 4)
	for i in 23: 
		var a := Vector2(8 + i * 8, 14 + sin(i / 23.0 * PI) * 16.0)
		v.st([[a.x, a.y], [a.x + 8, 14 + sin((i + 1) / 23.0 * PI) * 16.0]], 1.2, R.NOOT, 5, {"lijn": false, "kant": false})
	for i in 7:
		var x := 26.0 + i * 24.6
		var y := 20.0 + sin(x / 200.0 * PI) * 16.0
		v.ov(x, y + 5, 7, 7.5, [R.GOUD, R.ROOD, R.BLAUW, R.GROEN, R.ROZE, R.GOUD, R.LILA][i], 1, {"bol": true})
	v.omlijn(7)
	return v

static func zeilboot(k: int) -> Vel:
	var v := Vel.new(40, 44)
	v.st([[20, 4], [20, 32]], 1.6, R.NOOT, 4)
	v.vh([[21, 5], [34, 27], [21, 27]], [R.PAPIER, R.ROOD][k], 1)
	v.vh([[18, 9], [18, 27], [8, 27]], [R.GOUD, R.PAPIER][k], 2)
	v.vh([[5, 31], [35, 31], [30, 39], [10, 39]], R.NOOT, 3)
	v.omlijn(7)
	return v

## Kleine prentjes van de zes bestemmingen, voor op de pijlborden (20 x 18).
static func prent(k: int) -> Vel:
	var v := Vel.new(24, 22)
	match k:
		0: # zee
			for j in 3: v.slinger([[3, 6 + j * 5], [7, 3.5 + j * 5], [11, 6 + j * 5], [15, 3.5 + j * 5], [20, 6 + j * 5]], 2.2, R.BLAUW, 3 + j)
		1: # wei: hooi en gras
			v.ov(12, 10, 8, 7, R.GOUD, func(x: int, y: int) -> int: return 3 + int(posmod(x * 3 + y * 5, 7) < 2), {"bol": true}); v.blok(2, 16, 22, 19, GRAS, 3)
		2: # eenden
			v.ov(11, 13, 8, 5.5, R.GOUD, 2, {"bol": true}); v.ov(16, 7, 4.5, 4.5, R.GOUD, 2); v.vh([[19, 7], [23, 8.5], [19, 10]], R.KOPER, 2); v.blok(15.5, 5.5, 17, 7, R.NOOT, 8, {"lijn": false, "kant": false})
		3: # feest
			v.ov(12, 11, 7, 7.5, R.ROOD, 2, {"bol": true}); v.blok(9, 2, 15, 4, R.NOOT, 4); v.blok(9, 18, 15, 20, R.NOOT, 4)
		4: # kikkers
			v.ov(12, 13, 8, 6, R.GROEN, 2, {"bol": true}); for x: float in [8.0, 16.0]: v.ov(x, 6.5, 3.2, 3.2, R.GROEN, 2); v.ov(x, 6.5, 1.5, 1.5, R.PAPIER, 0, {"lijn": false})
		5: # friet
			v.vh([[6, 9], [18, 9], [16, 20], [8, 20]], R.ROOD, 2)
			for i in 4: v.blok(6.5 + i * 3, 2 + (i * 5) % 4, 8.7 + i * 3, 10, R.GOUD, 2)
	v.omlijn(7)
	return v
