# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De luifel van het hotel van dichtbij, recht van voren: de achtergrond voor het gerucht. 270 x 480: rij 0 tot 119 is het stuk boven het beeld (hoge telefoons), daarna komen de 360 rijen van een gewone plek.
## De mussen zitten op de voorrand: voetpunten in VOET (in rijen van de plek, dus tel er 120 bij op in de plaat).
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const RAND := 296
const VOET := [[24, 297], [68, 297], [113, 297], [157, 297], [201, 297], [246, 297]]
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

const MUUR := ["#FFFDF7", "#F7F5EF", "#EEE8DD", "#E0D8D2", "#CFC6CB", "#B9B0BE", "#9C95AB"]
const GLAS := ["#EAF1F0", "#CFDFE4", "#B7CDD8", "#9DB9CA", "#839FB8", "#6C86A4"]
const ROOD := ["#DD8F88", "#C9726F", "#B65F63", "#A34D54", "#873E4C", "#6A3141", "#4C2636"]
const ROZE := ["#F0B7AC", "#E29C93", "#D08480", "#BC6E6E", "#9C5560", "#7A4150", "#573043"]
const GOUD := ["#FFF0B8", "#FBD673", "#EDB952", "#D0964A", "#A97648", "#7E5642"]
const DONKER := ["#8E7C8E", "#75647D", "#5D4E69", "#483B56", "#382E47", "#2C2439"]
const GROEN := ["#C2E08E", "#A3CE7E", "#7FB374", "#5E9769", "#477B60", "#385F56"]

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

static func plaat() -> Art.Plaat:
	var img := Image.create_empty(270, 480, false, Image.FORMAT_RGBA8)
	for j in 480: for x in 270: img.set_pixel(x, j, _pixel(x, j - 120))
	return Art.Plaat.new(img, 0, -120)

static func _pixel(x: int, y: int) -> Color:
	var schulp := 320.0 + 7.5 * sqrt(maxf(0.0, 1.0 - pow((fposmod(x - 0.0, 18.0) - 8.5) / 9.0, 2)))
	if y >= RAND and y <= schulp: return _rand(x, y, schulp)
	if y > schulp: return _onder(x, y, schulp)
	if y >= 200: return _doek(x, y)
	return _gevel(x, y)

## Het doek: banen die naar achteren smaller worden, met een bolling tussen de baleinen.
static func _doek(x: int, y: int) -> Color:
	var t := (y - 200) / float(RAND - 200)
	var u := (x - 135.0) / lerpf(0.84, 1.0, t) + 135.0
	var baan := posmod(floori(u / 18.0), 2)
	var bol := sin(fposmod(u, 54.0) / 54.0 * PI)
	var toon := 1.9 - bol * 0.9 - t * 0.5 + (0.9 if x < 90 else 0.0) * (1.0 - x / 90.0)
	if y < 212: toon += (212 - y) / 12.0 * 2.0                          # de schaduw van de lijst
	if fposmod(u, 54.0) < 1.2: toon += 1.0
	if y >= RAND - 2: toon -= 1.0
	return _uit(ROOD if baan == 0 else ROZE, toon, x, y)

static func _rand(x: int, y: int, schulp: float) -> Color:
	if y < RAND + 3: return _uit(GOUD, [0.0, 1.0, 2.6][y - RAND] + (0.6 if x < 60 else 0.0), x, y)
	if y > schulp - 2.4: return _uit(GOUD, 1.2 + (1.4 if y > schulp - 1.0 else 0.0) + (0.5 if x < 70 else 0.0), x, y)
	var f := fposmod(x, 18.0)
	var toon := 2.0 + (y - RAND) / 30.0 * 1.1 + absf(f - 9.0) / 9.0 * 0.9 + (0.5 if x < 70 else 0.0)
	if y < RAND + 6: toon += 1.2
	return _uit(ROOD if posmod(x / 18, 2) == 0 else ROZE, toon, x, y)

## Onder de luifel: schaduw, twee koperen palen, en de warme ruit van de draaideur.
static func _onder(x: int, y: int, schulp: float) -> Color:
	for p: int in [16, 248]:
		if x >= p and x < p + 7: return _uit(GOUD, [3.0, 1.0, 0.4, 1.4, 2.4, 3.2, 4.4][x - p] + (1.6 if y < schulp + 6 else 0.0), x, y)
	var diep := clampf((y - 322) / 30.0, 0.0, 1.0)
	if x > 86 and x < 184:
		if x < 90 or x > 180 or absi(x - 135) < 2: return _uit(DONKER, 4.0, x, y)
		return _uit(["#FFE3A6", "#F6C67E", "#DFA069", "#B5775C", "#865756", "#5D404F"], 4.0 - diep * 2.4 + absf(x - 135) / 60.0, x, y)
	if fposmod(x + (9 if posmod(floori(y / 14.0), 2) == 0 else 0), 36.0) < 1.0 or posmod(y, 14) == 0: return _uit(DONKER, 4.2 - diep, x, y)
	return _uit(DONKER, 3.6 - diep * 1.6, x, y)

static func _gevel(x: int, y: int) -> Color:
	# de lijst boven het doek
	if y >= 184:
		if y < 186: return _uit(MUUR, 0.0, x, y)
		if y < 191: return _uit(MUUR, 1.4, x, y)
		if y < 193: return _uit(MUUR, 3.6, x, y)
		return _uit(MUUR, 4.4 + (y - 193) * 0.12, x, y)
	if y < -58 and y >= -74:                                               # een lijst tussen de verdiepingen
		return _uit(MUUR, [0.0, 0.2, 1.0, 1.2, 1.2, 1.4, 3.4, 4.0, 2.0, 1.2, 1.2, 1.4, 1.6, 3.0, 4.4, 4.8][y + 74], x, y)
	for m: int in [66, 204]:
		var k: Variant = _raam(x - m, y, m == 204)
		if k != null: return k
		k = _raam(x - m, y + 212, false)
		if k != null: return k
	var k2: Variant = _lamp(x - 135, y - 92)
	if k2 != null: return k2
	# blokken natuursteen, met zon die er schuin over valt
	var rij := floori((y + 300) / 20.0)
	var fy := posmod(y + 300, 20)
	var fx := posmod(x + (22 if rij % 2 == 0 else 0), 45)
	var zon := clampf((x * 0.9 - y * 0.55 - 20.0) / 26.0, 0.0, 1.0) * clampf((300.0 - x * 0.9 + y * 0.55) / 26.0, 0.0, 1.0)
	var toon := 2.5 - zon * 1.3 + (Ruis.punt(rij, floori((x + (22 if rij % 2 == 0 else 0)) / 45.0), 5) - 0.5) * 0.7
	if fy == 0 or fx == 0: toon += 1.5
	elif fy == 1 or fx == 44: toon -= 0.8
	return _uit(MUUR, toon, x, y)

## Een hoog raam met een boog, en een bloembak. kijkt = er staat iemand achter met een verrekijker (kamer 4).
static func _raam(x: int, y: int, kijkt: bool) -> Variant:
	var b := 28
	if absi(x) > b + 6 or y < 6 or y > 178: return null
	# de bloembak
	if y >= 150 and y <= 170 and absi(x) <= b + 3:
		if y >= 159: return _uit(GROEN, 2.6 + (1.2 if y == 159 or y > 168 else 0.0) - (0.8 if y == 160 else 0.0) + (0.7 if x < -12 else 0.0), x, y)
		var h := 151.0 + 4.0 * Ruis.punt(floori(x / 3.0) + 40, 2, 9)
		if y > h:
			if Ruis.punt(floori(x / 2.0) + 60, floori(y / 2.0), 21) < 0.42: return _uit(["#F6A79B", "#E0685F", "#B84A52"], 0.8 + (y - h) * 0.12, x, y)
			return _uit(GROEN, 1.0 + (y - h) * 0.3, x, y)
	if y > 170:
		if absi(x) > b + 5: return null
		return _uit(MUUR, [0.0, 0.6, 1.2, 2.6, 4.2, 4.6, 4.8, 5.0][mini(y - 171, 7)], x, y) if y < 176 else null
	var top := 34.0 - 26.0 * sqrt(maxf(0.0, 1.0 - pow(x / float(b + 6), 2)))      # de boog van de lijst
	if y < top: return null
	var in_ := 36.0 - 24.0 * sqrt(maxf(0.0, 1.0 - pow(x / float(b), 2)))
	if absi(x) > b or y < in_:
		if y < top + 1.0: return _uit(MUUR, 4.0, x, y)
		return _uit(MUUR, 0.5 + (1.6 if x < -b else 0.0) + (2.2 if absi(x) == b + 1 or y > in_ - 1.5 else 0.0) + (3.0 if absi(x) == b + 6 else 0.0), x, y)
	if absi(x) < 2 or absi(y - 62) < 2 or absi(y - 106) < 2: return _uit(MUUR, 0.4 + (1.6 if x == -1 or posmod(y, 44) == 19 else 0.0), x, y)
	if absi(x) > b - 2 or y < in_ + 2.0: return _uit(GLAS, 4.4, x, y)
	# gordijnen, een gast, en de lucht in het glas
	var gor := 15.0 + 5.0 * sin(clampf((y - 40) / 80.0, 0.0, 1.0) * PI) * -1.0 + (4.0 if y < 50 else 0.0)
	if kijkt:
		var g := Vector2(x + 1, y - 19)
		var k: Variant = _gast(g)
		if k != null: return k
	if absi(x) > gor + 4.0 - (y - 40) * 0.02: return _uit(["#F3EBDD", "#E2D8D2", "#C6BECA", "#A9A5BC"], 0.6 + 1.3 * absf(sin((absi(x) + y * 0.04) * 0.9)) + (0.5 if y > 120 else 0.0), x, y)
	var streep := fposmod(x * 1.0 + y * 0.8 + 400.0, 62.0)
	return _uit(GLAS, 1.3 + clampf((120.0 - y) / 60.0, -0.6, 1.9) - (1.1 if streep < 9.0 or (streep > 13.0 and streep < 16.0) else 0.0), x, y)

## Mevrouw van kamer 4, met een verrekijker: een das in een ochtendjas, zacht achter het glas. Op de hele foto van Meeuw (krantfoto) staat ze er ook, met dezelfde ronde oren.
static func _gast(q: Vector2) -> Variant:
	var x := int(q.x)
	var y := int(q.y)
	for s: float in [-1.0, 1.0]:                                          # de verrekijker
		var d := Vector2(q.x - s * 4.6, q.y - 103.0).length()
		if d < 2.2: return _uit(GLAS, 0.2, x, y)
		if d < 4.1: return _uit(["#55607C", "#465069"], 0.4 if s > 0 else 1.0, x, y)
	if absf(q.x) < 2.0 and absf(q.y - 102.0) < 1.6: return Color("#465069")
	if Vector2(q.x / 10.5, (q.y - 103.0) / 9.6).length() < 1.0:
		if absf(absf(q.x) - 5.0) < 2.3 and q.y < 108.0: return _uit(["#8C879E", "#77738E", "#656280"], 0.8 - q.x * 0.05, x, y)      # de strepen van een das
		return _uit(["#F1ECE6", "#DDD8DE", "#BFBBCB"], 0.9 - q.x * 0.06, x, y)
	for s: float in [-1.0, 1.0]:                                          # ronde oren
		var d := Vector2(q.x - s * 8.2, q.y - 95.0).length()
		if d < 2.0: return Color("#D9B5BE")
		if d < 3.9: return _uit(["#8C879E", "#77738E", "#656280"], 0.7 - s * 0.4, x, y)
	for s: float in [-1.0, 1.0]: if Vector2((q.x - s * 7.5) / 3.4, (q.y - 110.0) / 3.6).length() < 1.0: return _uit(["#8C879E", "#77738E"], 0.5, x, y)
	if q.y > 111.0 and absf(q.x) < 11.0 + (q.y - 112.0) * 0.10 and q.y < 140.0: return _uit(["#E3B9BC", "#CFA0AC", "#B0879C"], 0.8 - q.x * 0.05 + (1.0 if absf(q.x - 1.0) < 1.0 else 0.0), x, y)
	return null

## De lamp tussen de ramen: een melkglazen bol aan een koperen arm.
static func _lamp(x: int, y: int) -> Variant:
	var d := Vector2(x, y).length()
	if d < 9.0: return _uit(["#FFFEF8", "#FFF6DE", "#F4E3C2", "#DCC6AE"], 0.6 + (Vector2(x - 3, y + 3).length()) * 0.20, x, y)
	if d < 10.2: return _uit(GOUD, 4.2, x, y)
	if absi(x) < 6 and y > 7 and y < 13: return _uit(GOUD, 2.0 - x * 0.2, x, y)
	if absi(x) < 2 and y >= 13 and y < 30: return _uit(GOUD, 2.6 - x * 0.8, x, y)
	if Vector2(x / 7.0, (y - 33) / 5.0).length() < 1.0: return _uit(GOUD, 2.4 - x * 0.2, x, y)
	if y < -9 and y > -14 and absi(x) < 4 - (-9 - y) * 0.6: return _uit(GOUD, 1.6, x, y)
	return null

static func dingen() -> Dictionary: return {"achter": plaat}
