# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het stadhuis van Monding, recht van voren: een gevel die net iets te deftig is voor zo'n kleine stad. Rekent per pixel uit wat je ziet; rij -120 tot -1 is het stuk boven het beeld.
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const STEEN := ["#FBF4E8", "#F0E5D7", "#E2D4C7", "#CFBFB7", "#B7A7A9", "#9A8C97", "#7C7082", "#5F566C"]
const DAK := ["#AEB9CC", "#8E9AB5", "#7683A1", "#606D8C", "#4D5877", "#3E4762"]
const LUCHT := ["#8DBBE0", "#A5CBE6", "#BFDAE8", "#DAE7E3", "#F2EBD4", "#FBE8C4"]
const NACHT := ["#2C3A78", "#38478A", "#47589C", "#5B6BAB", "#7480B8", "#9093C0"]
const PLEIN := ["#F0DCC8", "#E2C9B6", "#D1B3A4", "#BC9C93", "#A08384", "#846C74", "#695766"]
const GLAS := ["#E4EEEF", "#C6D9E1", "#A9C3D2", "#8BA8BF", "#6F8BA8", "#586F90"]
const WARM := ["#FFF6CC", "#FFEBAA", "#FFD27A", "#EDA968", "#B77C5F"]
const GOUD := ["#FFF0B8", "#FBD673", "#EDB952", "#D0964A", "#A97648", "#7E5642"]
const IJZER := ["#7E8496", "#636A7E", "#4E556A", "#3E4459", "#2F3448"]

const GROND := 262                          ## hier raakt het stadhuis het plein
const STOEP := 232                          ## de bovenste trede, voor de deur
const DEUR := Rect2i(114, 160, 43, 72)
const BALKON := [70, 200, 92, 118]          ## links, rechts, de bovenkant van de leuning, de onderkant van de vloer
const ZAAL := Rect2i(114, 54, 43, 58)       ## het grote raam boven het balkon
const ZUILEN := [82, 104, 166, 188]

static func uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

static func teken(avond: bool, van: int, hoog: int) -> Image:
	var img := Image.create_empty(270, hoog, false, Image.FORMAT_RGBA8)
	for j in hoog: for x in 270: img.set_pixel(x, j, kleur(x, j + van, avond))
	return img

static func kleur(x: int, y: int, avond: bool) -> Color:
	if y >= GROND: return _plein(x, y)
	var t: Variant = _trap(x, y)
	if t != null: return t
	var p: Variant = _portiek(x, y, avond)
	if p != null: return p
	return _muur(x, y, avond) if y >= 36 else _dak(x, y, avond)

# ------------------------------------------------------------------ plein en trap

static func _plein(x: int, y: int) -> Color:
	var z := 30.0 / (y - 214.0)                                            # verder weg = kleiner
	var rij := floori(18.0 * log((y - 214.0) / 48.0) / log(3.0))
	var wx := (x - 135.0) * z
	var s := 0.5 if posmod(rij, 2) == 0 else 0.0
	var vx := wx / 9.0 + s
	var t := 1.9 + (Ruis.punt(rij, floori(vx) + 60, 5) - 0.5) * 1.1
	var ry := pow(3.0, rij / 18.0) * 48.0 + 214.0
	if y - ry < 1.0 or absf(fposmod(vx, 1.0)) < 0.9 * z / 9.0 * 1.3: t += 1.0
	# zon van rechts; links de schaduw van de trap en het bord
	t -= clampf((x * 0.9 + (y - 262) * 0.7 - 120.0) / 90.0, -0.5, 0.9)
	if y < GROND + 8: t += 1.3 - (y - GROND) * 0.16
	if absf(x - 135.0) < 24.0 + (y - 262) * 0.16 and y < 360:             # een loper van gladde stenen naar de trap
		t -= 0.5
		if absf(absf(x - 135.0) - 23.0 - (y - 262) * 0.16) < 1.0: t += 1.4
	return uit(PLEIN, t, x, y)

static func _trap(x: int, y: int) -> Variant:
	if y < STOEP: return null
	var i := (y - STOEP) / 6
	var half := 68.0 + i * 5.0
	var q := x - 135.0
	if absf(q) < half:
		var r := (y - STOEP) % 6
		var t: float = [0.2, 0.7, 3.0, 2.3, 2.5, 3.0][r]
		t += 0.7 if q < -20.0 else 0.0
		if absf(q) > half - 1.5: t += 1.0
		if absf(q) < 17.0 + i * 1.2:                                        # de rode loper
			return uit(["#E58A7C", "#CC6660", "#AE4F55", "#8A3D4B", "#6A3041"], [0.3, 0.6, 2.4, 1.8, 1.9, 2.3][r] + (0.9 if absf(q) > 14.5 + i * 1.2 else 0.0), x, y) if absf(absf(q) - 15.4 - i * 1.2) > 0.8 else uit(GOUD, 1.6 + (1.6 if r > 1 else 0.0), x, y)
		return uit(STEEN, t, x, y)
	for s: float in [1.0]:                                                  # het blok waar de lantaarn op staat; links staat het bord
		var d := q - s * 101.0
		if absf(d) < 10.0 and y > 240:
			var t := 1.2 - d * 0.07 + (0.9 if y > 257 else 0.0)
			if y < 244: t = 0.3 if y < 242 else 2.4
			if absf(d) > 8.5: t += 1.0
			return uit(STEEN, t, x, y)
	return null

# ------------------------------------------------------------------ de portiek: zuilen, balkon, deurlijst

static func _portiek(x: int, y: int, avond: bool) -> Variant:
	var q := x - 135.0
	if y >= BALKON[2] and y < 92 + 20 and x >= BALKON[0] and x < BALKON[1]:        # de leuning van het balkon
		if y < 95: return uit(STEEN, [0.0, 0.8, 2.6][y - 92], x, y)
		if y >= 109: return uit(STEEN, [0.8, 1.2, 2.2][y - 109], x, y)
		var pil := absf(absf(q) - 61.0) < 4.0 or absf(q) < 4.0
		if pil: return uit(STEEN, 1.0 - fposmod(q + 4.0, 61.0) * 0.02 + (0.8 if absf(absf(q) - 61.0) > 3.0 and absf(q) > 10.0 else 0.0), x, y)
		var v := fposmod(q + 3.5, 7.0) - 3.5
		var w: float = [1.0, 1.4, 2.0, 2.6, 2.8, 2.6, 2.1, 1.5, 1.0, 1.0, 1.3, 1.8, 2.2, 2.2][clampi(y - 95, 0, 13)]
		if absf(v) <= w: return uit(STEEN, 1.2 - v * 0.35, x, y)
		return null                                                          # hier kijk je erdoorheen
	if y >= 112 and y < 118 and x >= 66 and x < 204: return uit(STEEN, [0.2, 1.0, 1.4, 1.6, 3.2, 4.0][y - 112], x, y)
	for c: int in ZUILEN:
		var d := x - c + 0.5
		if y >= 118 and y < 126 and absf(d) < 8.5 - (0.0 if y < 121 else (y - 120) * 0.45): return uit(STEEN, 0.9 - d * 0.10 + (1.2 if y in [120, 125] else 0.0), x, y)
		if y >= 126 and y < 226 and absf(d) < 5.5:
			return uit(STEEN, 1.6 - d * 0.34 + (0.8 if posmod(int(d + 6), 3) == 0 else 0.0) + (0.7 if y < 134 else 0.0), x, y)
		if y >= 226 and y < STOEP and absf(d) < 7.5: return uit(STEEN, 1.0 - d * 0.12 + (1.3 if y in [228, 231] else 0.0), x, y)
	if x >= 74 and x < 196 and y >= 118:                                       # de muur erachter, in de schaduw van het balkon
		if absf(q + 0.5) < 26.0 and y >= 136:                                    # de deurlijst, met een waaier van glas erboven
			var boog := 160.0 - 22.0 * sqrt(maxf(0.0, 1.0 - pow((q + 0.5) / 22.0, 2)))
			if absf(q + 0.5) < 21.5 and y < 160 and y >= boog:
				var a := atan2(160.0 - y, q + 0.5)
				var l := Vector2(q + 0.5, 160.0 - y).length()
				if absf(fposmod(a * 7.0 / PI, 1.0) - 0.5) > 0.44 or l < 5.0 or absf(l - 13.0) < 0.8: return uit(STEEN, 1.6, x, y)
				return uit(WARM, 0.6 + l * 0.07, x, y) if avond else uit(GLAS, 2.6 + l * 0.05 - (0.9 if a < 1.2 else 0.0), x, y)
			if y >= 160 and absf(q + 0.5) < 22.0: return uit(DAK, 4.0, x, y)            # achter de deur: dat is een los ding
			if absf(q + 0.5) < 26.0 and y >= 160 or Vector2((q + 0.5) / 26.0, (160.0 - y) / 26.0).length() < 1.0: return uit(STEEN, 1.2 + (0.9 if q < 0.0 else 0.0) + (1.0 if absf(q + 0.5) > 24.5 else 0.0), x, y)
		var t := 3.8 + (0.8 if y < 130 else 0.0) - clampf((y - 180) / 60.0, 0.0, 0.5) + (1.0 if posmod(y, 14) == 0 or posmod(x + (20 if posmod(y / 14, 2) == 0 else 0), 40) == 0 else 0.0)
		for c: int in ZUILEN: if x < c - 4 and x > c - 11: t += 0.7                 # de schaduw van een zuil
		return uit(STEEN, t, x, y)
	return null

# ------------------------------------------------------------------ de gevel

static func _muur(x: int, y: int, avond: bool) -> Color:
	var q := x - 135.0
	var midden := absf(q) < 71.0
	if y < 46: return uit(STEEN, [0.0, 0.2, 1.0, 1.2, 1.4, 2.8, 1.4, 2.0, 3.4, 4.2][y - 36] + (0.0 if midden else 0.5), x, y)      # de kroonlijst
	# het grote raam van de zaal, met een lijst (het glas is een los ding)
	if absf(q + 0.5) < 26.0 and y >= 46 and y < 112:
		var boog := 54.0 - 4.0 + 14.0 * (1.0 - sqrt(maxf(0.0, 1.0 - pow((q + 0.5) / 26.0, 2))))
		if y >= boog: return uit(STEEN, 0.7 + (0.9 if q < 0.0 else 0.0) + (1.2 if absf(q + 0.5) > 24.5 or y < boog + 1.0 else 0.0), x, y) if not (absf(q + 0.5) < 21.5 and y >= 54) else uit(DAK, 4.0, x, y)
	# de ramen opzij
	for m: int in [33, 237]:
		var d := x - m
		if absi(d) < 17 and y > 52 and y < 112:
			var r: Variant = _raam(d, y - 58, 46, avond and m == 237, x, y)
			if r != null: return r
		if absi(d) < 17 and y > 152 and y < 216:
			var r: Variant = _raam(d, y - 158, 50, avond, x, y)
			if r != null: return r
	if y >= 236:                                                               # de plint
		return uit(STEEN, 2.9 + (Ruis.punt(floori((y - 236) / 13.0), x / 34, 8) - 0.5) * 0.9 + (1.1 if posmod(y - 236, 13) == 0 or posmod(x + (17 if (y - 236) / 13 == 0 else 0), 34) == 0 else 0.0), x, y)
	if y >= 232: return uit(STEEN, [0.4, 1.2, 2.8, 3.6][y - 232], x, y)
	if y >= 124 and y < 130 and not midden: return uit(STEEN, [0.2, 0.8, 1.4, 1.8, 3.0, 3.8][y - 124], x, y)    # een band tussen de verdiepingen
	var hoek := absf(absf(q) - 67.0) < 4.5 or absf(q) > 126.0                     # hoekblokken
	var rij := floori((y + 2) / 14.0)
	var b := 40
	var vx := posmod(x + (20 if posmod(rij, 2) == 0 else 0), b)
	var t := 1.5 + (0.5 if not midden else 0.0) + (Ruis.punt(rij, (x + (20 if posmod(rij, 2) == 0 else 0)) / b, 6) - 0.5) * 0.8
	if hoek: t = 0.9 + (0.8 if posmod(rij, 2) == 0 else 0.0)
	if posmod(y + 2, 14) == 0 or (vx == 0 and not hoek): t += 1.1
	elif posmod(y + 2, 14) == 1: t -= 0.6
	if y >= 95 and y < 109 and x >= BALKON[0] and x < BALKON[1]: t += 2.0           # achter de leuning is het donkerder: dan zie je de spijlen
	elif midden and y >= 84 and y < 92 and x >= BALKON[0]: t += 0.5
	# zon die schuin over de gevel valt, en de schaduw onder de lijst en het balkon
	t -= clampf((x - y * 0.5 - 60.0) / 80.0, 0.0, 0.9) * 0.8
	if y < 54: t += (54 - y) * 0.28
	if x < 64 and x > 56 and y > 60: t += 0.7                                       # het middendeel springt naar voren, en geeft schaduw naar links
	if midden and y > 118 and y < 126: t += 0.8
	return uit(STEEN, t, x, y)

static func _raam(d: int, y: int, hoog: int, aan: bool, px: int, py: int) -> Variant:
	if y >= hoog and y < hoog + 5 and absi(d) < 17: return uit(STEEN, [0.0, 0.6, 1.4, 3.2, 4.0][y - hoog], px, py)
	var boog := 7.0 * (1.0 - sqrt(maxf(0.0, 1.0 - pow(d / 15.0, 2))))
	if y < boog - 4.0 or y >= hoog or absi(d) > 14: return null
	if absi(d) > 11 or y < boog: return uit(STEEN, 0.5 + (1.1 if d < 0 else 0.0) + (1.0 if absi(d) == 14 else 0.0), px, py)
	if absi(d) < 1 or posmod(y, 16) == 15: return uit(STEEN, 1.0, px, py)
	if aan: return uit(WARM, 0.5 + Vector2(d / 11.0, (y - hoog * 0.5) / (hoog * 0.6)).length() * 1.9, px, py)
	var gor := absi(d) > 7 - (2 if y > hoog / 2 else 0)
	if gor: return uit(["#E9DFD3", "#CDC3C4", "#A9A1B0"], 0.8 + absf(sin(d * 1.3)), px, py)
	return uit(GLAS, 2.4 + y / float(hoog) - (1.3 if posmod(d + y, 21) < 4 else 0.0), px, py)

# ------------------------------------------------------------------ dak, fronton en lucht

static func _dak(x: int, y: int, avond: bool) -> Color:
	var q := x - 135.0
	# het fronton: een driehoek met een rond raam erin
	var top := -24.0 + absf(q) * 0.80
	if y >= top and absf(q) < 76.0:
		if y < top + 7.0: return uit(STEEN, [0.0, 0.4, 1.2, 1.4, 1.8, 3.2, 4.0][clampi(int(y - top), 0, 6)] + (0.7 if q < 0.0 else 0.0), x, y)
		if y >= 30: return uit(STEEN, [0.3, 0.9, 1.2, 1.4, 3.0, 3.8][y - 30], x, y)
		var l := Vector2(q + 0.5, y - 12.0).length()
		if l < 11.5:
			if l > 8.6: return uit(GOUD, 1.6 - (q - (y - 12.0)) * 0.10, x, y)
			if absf(q + 0.5) < 1.0 or absi(y - 12) < 1: return uit(STEEN, 1.0, x, y)
			return uit(WARM, 0.4 + l * 0.2, x, y) if avond else uit(GLAS, 2.0 + l * 0.12 - (1.2 if q > 1.0 and y < 11 else 0.0), x, y)
		var golf := absf(fposmod(y - 24.0 + 2.2 * sin(q * 0.32), 7.0) - 3.5)           # golven in steen: de stad ligt aan zee
		return uit(STEEN, 3.0 + (-1.3 if golf < 0.9 and absf(q) < 50.0 and l > 15.0 else 0.0), x, y)
	# leien, en twee schoorstenen
	for s: float in [-1.0, 1.0]:
		var d := q - s * 98.0
		if absf(d) < 9.0 and y > -66 and y < -6:
			if y < -60: return uit(STEEN, 1.2 + (1.8 if y == -61 else 0.0) - d * 0.06, x, y)
			return uit(["#DDA891", "#C78674", "#AF6F64", "#8E5A57", "#704A4C"], 1.5 - d * 0.10 + (0.9 if posmod(y, 5) == 0 or posmod(x + (4 if posmod(y / 5, 2) == 0 else 0), 8) == 0 else 0.0), x, y)
	var nok := -40.0 + absf(q) * 0.05
	if y >= nok:
		if y < nok + 2.0: return uit(DAK, 0.3, x, y)
		var rij := floori((y + 200) / 6.0)
		var vx := posmod(x + (4 if posmod(rij, 2) == 0 else 0), 8)
		return uit(DAK, 1.7 + (Ruis.punt(rij, (x + 4 * posmod(rij, 2)) / 8, 3) - 0.5) * 1.3 + (1.2 if posmod(y + 200, 6) == 5 or vx == 0 else 0.0) - clampf((x - 150.0) / 120.0, 0.0, 0.7), x, y)
	return lucht(x, y, avond)

## Zie je hier de lucht? Die kiest haar nachtkleur zelf; de rest krijgt 's avonds de tint van de plek.
static func is_lucht(x: int, y: int) -> bool:
	var q := x - 135.0
	if y >= -40.0 + absf(q) * 0.05 or (y >= -24.0 + absf(q) * 0.80 and absf(q) < 76.0): return false
	return not (absf(absf(q) - 98.0) < 9.0 and y > -66 and y < -6)

static func lucht(x: int, y: int, avond: bool) -> Color:
	if avond:
		for i in 46: if int(Ruis.punt(i, 4, 21) * 270.0) == x and int(Ruis.punt(i, 8, 21) * 84.0) - 120 == y: return Color("#FFF6DC") if i % 4 else Color("#FFE9A6")
		return uit(NACHT, (y + 120) / 84.0 * 4.0, x, y)
	for w: Array in [[52, -84, 40, 9], [76, -93, 24, 12], [30, -90, 18, 8], [214, -68, 46, 8], [232, -76, 22, 11], [150, -106, 36, 6]]:
		var d := Vector2((x - w[0]) / float(w[2]), (y - w[1]) / float(w[3])).length()
		if d < 1.0 and y < w[1] + 4: return uit(["#FFFDF6", "#F7F1E8", "#E2E0E6"], 0.1 + (y - w[1] + w[3]) / float(w[3]) * 0.9, x, y)
	return uit(LUCHT, (y + 120) / 90.0 * 3.6, x, y)
