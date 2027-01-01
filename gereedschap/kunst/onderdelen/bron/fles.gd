# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De fles van boven, van dichtbij (Bron, het slot van verhaal 3). Groen glas waar je doorheen kijkt, dus in lagen: fles_achter, dan wat erin zit (rolletje of rol_terug, op `papier`), dan de kurk (op `hals`), dan fles_voor. (0, 0) = het midden van de fles.
##   kurk (zelf gesneden, met een blaadje erin: die komen van de beek), rolletje (het briefje, opgerold), briefje (uitgerold en leeg: het spel schrijft er HOI op), strookje (smal genoeg voor de hals), rol_terug (jouw zin, opgerold)
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const GLAS := ["#EAF7E6", "#C3E6C9", "#94CCAB", "#66AC8F", "#478B74", "#306759", "#224C45"]
const PAPIER := ["#FFFDF2", "#F8EFD9", "#EBDCC0", "#D3BE9F", "#B39B82", "#8C7668"]
const KURK := ["#EFCF9F", "#DDB582", "#C2966A", "#A07753", "#7B5A44"]

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

const HOEK := -0.13
## De straal van de fles op plek x langs zijn as (-72 = de bodem, 74 = de lip).
static func _straal(x: float) -> float:
	if x < -72.0 or x > 74.0: return -1.0
	if x < -58.0: return 27.0 * sqrt(maxf(0.0, 1.0 - pow((-58.0 - x) / 14.0, 2) * 0.62)) if x > -72.0 else 16.0
	if x < 18.0: return 27.0
	if x < 44.0:
		var t := (x - 18.0) / 26.0
		return lerpf(27.0, 10.0, t * t * (3.0 - 2.0 * t))
	if x < 64.0: return 10.0
	return 12.5 if x < 71.0 else 11.0

static func glas(voor: bool) -> Art.Plaat:
	var img := Image.create_empty(170, 90, false, Image.FORMAT_RGBA8)
	for j in 90: for i in 170:
		var q := Vector2(i - 84.5, j - 44.5).rotated(-HOEK)
		var r := _straal(q.x)
		if r <= 0.0 or absf(q.y) > r: continue
		var n := q.y / r
		var rand := r - absf(q.y)
		var k := _uit(GLAS, 2.4 + n * 1.2, i, j)
		if not voor:                                                          # de achterwand: donkerder, en overal een beetje
			img.set_pixel(i, j, Color(_uit(GLAS, 3.4 + n * 0.8, i, j), 0.62))
			continue
		var a := 0.20
		if rand < 1.2 or q.x < -71.0 or q.x > 73.0: k = Color("#2A574D"); a = 1.0
		elif rand < 3.4: k = _uit(GLAS, 4.2 if n > 0.0 else 3.0, i, j); a = 0.92
		elif rand < 6.5 and n > 0.0: k = _uit(GLAS, 3.6, i, j); a = 0.60
		if n < -0.42 and n > -0.66 and q.x > -56.0 and q.x < 14.0 and absf(q.x + 14.0) > 3.0: k = Color("#FBFFF8"); a = 0.86                 # de lange glans
		elif n < -0.30 and n > -0.38 and q.x > -40.0 and q.x < -6.0: k = Color("#F2FCEF"); a = 0.62
		elif n > 0.52 and n < 0.60 and q.x > -50.0 and q.x < 24.0: k = Color("#CFEFD6"); a = 0.66
		if q.x > 64.0 and q.x < 71.5 and rand > 1.2: k = _uit(GLAS, 2.0 + n * 1.6, i, j); a = 0.95
		if absf(q.x - 64.0) < 0.9 or absf(q.x - 45.0) < 0.7: k = _uit(GLAS, 4.6, i, j); a = 0.85
		if q.x < -60.0 and absf(Vector2((q.x + 60.0) / 8.0, q.y / 20.0).length() - 1.0) < 0.12: k = _uit(GLAS, 4.4, i, j); a = 0.66           # de bolle bodem
		img.set_pixel(i, j, Color(k, a))
	if voor:                                                                 # druppels
		for w: Array in [[52, 58, 2], [96, 66, 2], [30, 42, 1], [112, 52, 1], [74, 24, 1]]: for y in range(-w[2], w[2] + 1): for x in range(-w[2], w[2] + 1):
			if Vector2(x, y).length() <= w[2] + 0.2: img.set_pixel(w[0] + x, w[1] + y, Color("#FFFFFF") if x <= 0 and y < 0 else Color("#B4DED3"))
	return Art.Plaat.new(img, -85, -45)

static func _rand(img: Image, k: Color) -> Art.Plaat:
	var uit := img.duplicate() as Image
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a > 0.0: continue
		for w: Vector2i in [Vector2i(x, y + 1), Vector2i(x, y - 1), Vector2i(x + 1, y), Vector2i(x - 1, y)]:
			if w.x >= 0 and w.y >= 0 and w.x < img.get_width() and w.y < img.get_height() and img.get_pixelv(w).a > 0.0:
				uit.set_pixel(x, y, k)
				break
	var u := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(u), u.position.x - img.get_width() / 2, u.position.y - img.get_height() / 2)

static func kurk() -> Art.Plaat:
	var img := Image.create_empty(40, 34, false, Image.FORMAT_RGBA8)
	for j in 34: for i in 40:
		var q := Vector2(i - 19.5, j - 16.5).rotated(-HOEK)
		var r := 9.0 + q.x * 0.07
		if absf(q.x) > 12.0 or absf(q.y) > r: continue
		var t := 1.3 + q.y / r * 1.3 + (1.4 if Ruis.punt(i / 2, j / 2, 6) < 0.16 else 0.0)
		if q.x > 10.0: t = 0.6 + (1.2 if Ruis.punt(i, j / 2, 8) < 0.2 else 0.0)
		var b := (q - Vector2(0.0, 0.5)).rotated(0.5)                          # een blaadje, erin gesneden
		if absf(b.y) < 3.4 * (1.0 - pow(b.x / 6.0, 2)) and absf(b.x) < 6.0: t = 3.4 if absf(b.y) > 3.4 * (1.0 - pow(b.x / 6.0, 2)) - 1.1 or absf(b.y) < 0.5 else 2.2
		img.set_pixel(i, j, _uit(KURK, t, i, j))
	return _rand(img, Color("#5E4438"))

## Een rolletje papier; terug = jouw zin, met een touwtje.
static func rolletje(terug: bool) -> Art.Plaat:
	var img := Image.create_empty(88, 40, false, Image.FORMAT_RGBA8)
	for j in 40: for i in 88:
		var q := Vector2(i - 43.5, j - 19.5).rotated(-HOEK)
		var half := 30.0
		if absf(q.x) > half + 3.0 * sqrt(maxf(0.0, 1.0 - pow(q.y / 8.5, 2))) or absf(q.y) > 8.5: continue
		var t := 0.8 + q.y / 8.5 * 1.7 + (0.5 if Ruis.vlek(i * 0.3, j * 0.3, 3.0, 4) > 0.62 else 0.0)
		if q.x > half - 3.0:                                                    # het uiteinde: een krul
			var l := Vector2((q.x - half) / 0.42, q.y).length()
			if l < 8.5: t = 1.0 + (2.4 if fposmod(l + atan2(q.y, q.x - half) / TAU * 2.6, 2.6) < 0.9 else 0.0)
		if absf(q.y + 2.0 + 0.04 * q.x) < 0.5 and q.x < half - 3.0: t = 2.8
		if absf(q.x + 4.0) < 1.6: img.set_pixel(i, j, Color("#CC6058") if q.y < 2.0 else Color("#9C4650")); continue
		img.set_pixel(i, j, _uit(PAPIER, t, i, j))
	return _rand(img, Color("#7A6558"))

## Uitgerold, met gekrulde hoeken en een vlek van het water. Het midden is leeg.
static func briefje() -> Art.Plaat:
	var img := Image.create_empty(190, 130, false, Image.FORMAT_RGBA8)
	for j in 130: for i in 190:
		var q := Vector2(i - 94.5, j - 64.5)
		var bx := 84.0 + 2.4 * (Ruis.vlek(3.0, j * 0.22, 1.6, 5) - 0.5) * 2.0
		var by := 54.0 + 2.6 * (Ruis.vlek(i * 0.20, 8.0, 1.6, 7) - 0.5) * 2.0 - 3.0 * pow(q.x / 84.0, 2)
		if absf(q.x) > bx or absf(q.y) > by: continue
		var krul := maxf(0.0, absf(q.x) - 66.0) / 18.0
		var t := 0.7 + krul * krul * 2.6 * (1.0 if q.x < 0.0 else 0.6) + (Ruis.vlek(i * 0.12, j * 0.12, 3.0, 9) - 0.5) * 0.9 + maxf(0.0, q.y) / 120.0
		if absf(absf(q.x) - 42.0) < 0.8 or absf(q.x) < 0.8: t += 0.7                # de vouwen van het oprollen
		var vlek := Vector2((q.x - 56.0) / 22.0, (q.y - 34.0) / 14.0).length()
		if vlek < 1.0: t += 0.9 if vlek > 0.86 else 0.35
		if absf(q.x) > bx - 1.5 or absf(q.y) > by - 1.5: t += 1.4
		img.set_pixel(i, j, _uit(PAPIER, t, i, j))
	return _rand(img, Color("#8A7462"))

static func strookje() -> Art.Plaat:
	var img := Image.create_empty(210, 36, false, Image.FORMAT_RGBA8)
	for j in 36: for i in 210:
		var q := Vector2(i - 104.5, j - 17.5)
		var s := 1.4 * sin(q.x * 0.03)
		if absf(q.x) > 99.0 or absf(q.y - s) > 12.0: continue
		img.set_pixel(i, j, _uit(PAPIER, 0.5 + maxf(0.0, absf(q.x) - 84.0) / 15.0 * 1.4 + (1.3 if absf(q.y - s) > 10.8 else 0.0) + (q.y / 40.0), i, j))
	return _rand(img, Color("#8A7462"))

## Reiger, heel ver weg, tegen de stroom in: drie stippen groot, en steeds kleiner.
static func reiger_ver(n: int) -> Art.Plaat:
	var rijen: Array = [["b.......b", ".bb...bb.", "..bbwwb..", "....wwwoo", "...w....."], [".........", "....wwwoo", ".bbbwwbbb", "b...w...b", "...w....."], ["b...b", ".bwb.", "..wwo"], [".....", ".bwbb", "b.wwo"], ["b.b", ".w."], [".w.", "b.b"]][n]
	var img := Image.create_empty((rijen[0] as String).length(), rijen.size(), false, Image.FORMAT_RGBA8)
	for y in rijen.size(): for x in (rijen[y] as String).length(): if rijen[y][x] != ".": img.set_pixel(x, y, {"b": Color("#6D7FA6"), "w": Color("#DDE3EE"), "o": Color("#E2A652")}[rijen[y][x]])
	return Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2)

static func dingen() -> Dictionary:
	var d := {"fles_achter": glas.bind(false), "fles_voor": glas.bind(true), "kurk": kurk, "rolletje": rolletje.bind(false), "rol_terug": rolletje.bind(true), "briefje": briefje, "strookje": strookje}
	for n in 6: d["reiger_ver#%d" % n] = reiger_ver.bind(n)
	return d
