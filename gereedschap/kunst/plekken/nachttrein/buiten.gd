# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De nacht die voorbij schuift: een lang, rond lopend landschap van vier stukken (heuvels, een brug, lichtjes, de zee), met bergen die langzamer gaan en struiken en palen die sneller gaan.
## De maan en de sterren blijven staan, zoals dat hoort in een trein. Beeldje 0, 8, 16 en 24 laten een heel stuk zien: dat zijn uitzicht#0 tot en met uitzicht#3.
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("doek.gd")
const B := 80
const H := 76
const N := 32
const STAP := 12
const LANG := 384
const DWARS := 26                       ## de dwarslijst van het raam: die is van de coupe, hier blijft het leeg
const MAAN := Vector2(57, 13)
const LUCHT := [Color("#202A5C"), Color("#28346C"), Color("#32417E"), Color("#3F5091"), Color("#5164A3"), Color("#687BB4"), Color("#8493C4")]
const BERG := [Color("#5D6FAC"), Color("#46568F")]
const LAND := [Color("#6377B4"), Color("#34437E"), Color("#2A376C"), Color("#212C59")]
const STEEN := [Color("#A3AFD6"), Color("#7583B8"), Color("#55639A"), Color("#3B477C")]
const ZEE := [Color("#DCE6FF"), Color("#8CA3D8"), Color("#4C66A8"), Color("#3B5293"), Color("#2F437F")]
const DICHTBIJ := [Color("#2B3561"), Color("#161D41")]
const LAMP := Color("#FFD98A")
const LAMP2 := Color("#FFB765")

static func _rond(x: float, per: float, golven: Array) -> float:
	var s := 0.0
	for g: Array in golven: s += g[1] * sin(TAU * x / per * g[0] + g[2])
	return s

static func _glad(a: float, c: float, x: float) -> float:
	var t := clampf((x - a) / (c - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

## Hoe hoog het land ligt (rij) op plek x van het landschap.
static func land(x: float) -> float:
	x = fposmod(x, LANG)
	var y := 47.0 + _rond(x, LANG, [[4, 3.0, 0.4], [7, 1.6, 2.0]])
	y = lerpf(y, 66.0, _glad(98, 116, x) * (1.0 - _glad(172, 190, x)))
	y = lerpf(y, 53.0, _glad(188, 204, x) * (1.0 - _glad(276, 290, x)))
	y = lerpf(y, 80.0, _glad(284, 300, x) * (1.0 - _glad(370, 384, x)))
	return y

static func zee(x: float) -> float:                        # 0 tot 1: hoezeer het hier zee is
	x = fposmod(x, LANG)
	return _glad(284, 300, x) * (1.0 - _glad(370, 384, x))

static func beeld(k: int) -> Image:
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var mid := k * STAP
	for py in H:
		for px in B:
			if not Doek.in_blok(Vector2(px + 0.5, py + 0.5), 0, 0, B, H, 7.0): continue
			if py >= DWARS and py < DWARS + 4: continue
			img.set_pixel(px, py, kleur(px, py, k, mid))
	return img

static func _huis(x: float, y: float, k: Color) -> Color:       # de huizen en de toren van het dorp, in de maat van het landschap
	for q: Array in [[197, 9, 8, 0], [207, 11, 12, 1], [220, 10, 9, 2], [246, 12, 10, 3], [260, 9, 13, 4], [271, 11, 8, 5]]:
		var u: float = x - q[0]
		var w: float = q[1]
		var laag: float = 56.0 - q[2]
		if u < 0.0 or u >= w: continue
		var dak: float = laag - minf(u, w - 1.0 - u) * 1.0
		if y >= laag and y < 57.0:
			if int(u) % 4 in [1, 2] and int(y - laag) % 5 in [2, 3] and Ruis.punt(int(u) / 4, int(y - laag) / 5, int(q[3]) + 3) < 0.72: return LAMP if int(u) % 4 == 2 else LAMP2
			return LAND[2] if u < w - 2.0 else LAND[1]
		if y >= dak and y < laag: return STEEN[2] if u > w * 0.5 else STEEN[3]
	var t := x - 233.0                                            # de kerktoren
	if t >= 0.0 and t < 9.0:
		if y >= 32.0 and y < 57.0:
			if Vector2(t - 4.0, y - 36.0).length() < 2.3: return LAMP
			if y > 42.0 and y < 47.0 and absf(t - 4.0) < 1.2: return LAMP2
			return LAND[2] if t < 6.0 else STEEN[2]
		if y >= 20.0 and y < 32.0 and absf(t - 4.0) <= (y - 20.0) * 0.42: return STEEN[3] if t < 4.5 else STEEN[2]
	return k

static func kleur(px: int, py: int, k: int, mid: int) -> Color:
	var x := fposmod(px + mid, LANG)
	var x2 := fposmod(px + k * 6, 192.0)
	var x3 := fposmod(px + k * 30, 240.0)
	var y := float(py)
	# heel dichtbij: struiken langs de baan, en palen met draden die zakken en weer stijgen
	var struik := 72.0 - 3.4 * (1.0 + _rond(x3, 240, [[5, 0.9, 1.0], [11, 0.7, 0.3], [19, 0.5, 2.0]]))
	if y > struik: return DICHTBIJ[0] if y < struik + 1.2 else DICHTBIJ[1]
	if x3 >= 120.0 and x3 < 123.0 and y > 2.0: return DICHTBIJ[1] if x3 < 122.0 else DICHTBIJ[0]
	if absf(x3 - 121.0) < 8.0 and (py == 6 or py == 7): return DICHTBIJ[1]
	var tus := fposmod(x3 - 121.0, 240.0) / 240.0
	for d: float in [5.0, 9.0]: if int(d + 44.0 * tus * (1.0 - tus)) == py: return DICHTBIJ[1]
	# het dorp staat op het land, de brug steekt het dal over
	if x >= 195.0 and x < 284.0:
		var h := _huis(x, y, Color(0, 0, 0, 0))
		if h.a > 0.0: return h
	if x >= 100.0 and x < 188.0:
		if y >= 38.0 and y < 41.0 and (int(x) % 4 != 0 or y > 39.0): return STEEN[0] if y == 38.0 else STEEN[1]
		if y >= 41.0 and y < 44.0: return STEEN[1] if y < 42.0 else STEEN[2]
		var u := fposmod(x - 104.0, 20.0) - 10.0
		if y >= 44.0 and y < 70.0 and (absf(u) > 7.0 or y < 53.0 and Vector2(u, y - 53.0).length() > 7.2):
			if x > 104.0 and x < 184.0: return STEEN[1] if u < -7.0 else (STEEN[3] if u > 7.0 or y > 47.0 else STEEN[2])
		if absf(x - 141.0) < 1.0 and y >= 31.0 and y < 38.0: return LAND[3]                     # iemand staat op de brug, met een lantaarn
		if absf(x - 141.0) < 1.6 and y >= 29.0 and y < 32.0: return LAND[3]
		if Vector2(x - 145.0, y - 34.5).length() < 1.8: return LAMP
		if Vector2(x - 145.0, y - 34.5).length() < 4.0 and (px + py) % 2 == 0: return LAMP2.lerp(LUCHT[4], 0.5)
	var l := land(x)
	# bomen en een huisje op de heuvels
	if x < 96.0:
		for q: Array in [[8, 5.0], [15, 4.0], [66, 6.0], [75, 4.5], [88, 5.5]]:
			var b: Vector2 = Vector2(x - q[0], (y - land(q[0]) + q[1] * 1.3) * 0.9)
			if b.length() < q[1]: return LAND[1] if b.dot(Vector2(0.7, -0.7)) > q[1] * 0.35 else LAND[3]
			if absf(b.x) < 1.0 and y > land(q[0]) - 4.0 and y < land(q[0]): return LAND[3]
		var hx := x - 36.0
		var hy := y - land(40.0)
		if hx >= 0.0 and hx < 11.0 and hy >= -6.0 and hy < 1.0: return LAMP if hx >= 6.0 and hx < 9.0 and hy >= -4.0 and hy < -1.0 else LAND[3]
		if hy >= -11.0 and hy < -6.0 and absf(hx - 5.0) <= (hy + 12.0) * 1.25: return STEEN[3] if hx < 6.0 else STEEN[2]
		if hx >= 8.0 and hx < 10.0 and hy >= -13.0 and hy < -8.0: return STEEN[3]
	if y >= l:
		if y < l + 1.0: return LAND[0]
		if x > 112.0 and x < 176.0: return ZEE[1] if Ruis.punt(int(x) / 5, py, 8) < 0.25 else ZEE[3]      # het water onder de brug
		if x < 96.0 and absf(x - (44.0 + 9.0 * sin((y - l) * 0.28))) < 1.0 + (y - l) * 0.06: return LAND[0]   # een pad
		return LAND[1] if y < l + 5.0 + 3.0 * Ruis.vlek(x, 3.0, 12.0, 2) else LAND[2]
	# de zee, met de maan erin; een vuurtoren en een bootje
	var z := zee(x)
	if z > 0.5:
		var t := x - 318.0
		if y > 51.0 - 5.0 * sqrt(maxf(0.0, 1.0 - t * t / 90.0)) and absf(t) < 9.5 and y < 52.0: return STEEN[3] if t < 2.0 else STEEN[2]
		if absf(t) < 2.4 - (46.0 - y) * 0.04 and y >= 26.0 and y < 47.0: return STEEN[0] if int((y - 26.0) / 5.0) % 2 == 0 else Color("#C77E86")
		if absf(t) < 2.0 and y >= 21.0 and y < 26.0: return LAMP
		if absf(t) < 2.6 and y >= 19.0 and y < 21.0: return STEEN[3]
		if y > 20.0 and absf(y - 23.5) < minf(absf(t) * 0.10, 2.6) and absf(t) > 3.0 and absf(t) < 24.0: return LUCHT[5] if absf(t) < 14.0 else LUCHT[4]
		var bt := x - 350.0
		if y >= 55.0 and y < 58.0 and absf(bt) < 6.0 - (y - 55.0): return LAND[3]
		if y >= 44.0 and y < 55.0 and bt >= 0.0 and bt < (y - 43.0) * 0.45: return STEEN[0]
		if y >= 46.0 and y < 55.0 and bt < 0.0 and -bt < (y - 45.0) * 0.35: return STEEN[1]
		if Vector2(bt - 5.0, y - 53.5).length() < 1.3: return LAMP
		if y >= 47.0:
			var af := absf(px - MAAN.x)
			if af < 2.5 + (y - 47.0) * 0.28 and Ruis.punt(px / 3, py, 5 + k % 2) < 0.62: return ZEE[0]
			if Ruis.punt(int(x) / 4, py, 11 + k % 2) < 0.16: return ZEE[1]
			return ZEE[2] if y < 52.0 else (ZEE[3] if y < 62.0 else ZEE[4])
	# de bergen in de verte
	var top := 47.0 - (9.0 + _rond(x2, 192, [[2, 4.0, 1.0], [5, 2.6, 2.2], [9, 1.5, 0.5]])) * (1.0 - z)
	if y >= top and y < 60.0: return BERG[0] if y < top + 1.3 else BERG[1]
	# lucht, maan en sterren
	var m := Vector2(px - MAAN.x, y - MAAN.y)
	if m.length() < 7.0: return Color("#FFF7DC") if (m - Vector2(1.5, -1.0)).length() < 5.4 else Color("#EFE2C6")
	var t2 := y / 52.0 * 6.0 - maxf(0.0, 1.0 - m.length() / 26.0) * -2.2
	if y < 44.0 and Ruis.punt(px, py, 31) < 0.016 and m.length() > 12.0: return Color("#FFF6D8") if Ruis.punt(px, py, 32) < 0.5 else Color("#A9B4DE")
	return LUCHT[clampi(Doek.trap(t2, px, py), 0, 6)]

## Een andere trein komt voorbij: licht achter grote ramen, met wie er zit. k: 0, 1, 2.
static func trein(k: int) -> Image:
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for py in H:
		for px in B:
			if not Doek.in_blok(Vector2(px + 0.5, py + 0.5), 0, 0, B, H, 7.0) or py >= DWARS and py < DWARS + 4: continue
			var x := posmod(px + k * 17, 40)
			var nr := (px + k * 17) / 40
			var c: Color = [Color("#3A2F55"), Color("#4B3A5E"), Color("#5E4666")][0 if py < 10 else (1 if py < 58 else 0)]
			if py == 10 or py == 58: c = Color("#B98A63")
			if py > 66: c = DICHTBIJ[1]
			if Doek.in_blok(Vector2(x + 0.5, py + 0.5), 5, 15, 35, 52, 4.0):
				c = Color("#FFE3A0") if py < 34 else Color("#FFCF82")
				if x < 9 or x > 31: c = Color("#C96F63")
				var wie := (nr + k) % 3
				var h := Vector2(x - 19.0, py - 41.0)
				if h.length() < 7.0 or py > 46 and absf(h.x) < 9.0 + (py - 46) * 0.3: c = Color("#6B4A5E")
				if wie == 0 and absf(absf(h.x) - 4.0) < 1.8 and py > 24 and py < 38: c = Color("#6B4A5E")          # lange oren
				if wie == 1 and Vector2(absf(h.x) - 6.0, h.y + 6.0).length() < 3.0: c = Color("#6B4A5E")             # ronde oren
				if wie == 2 and py > 27 and py < 37 and absf(h.x) < 8.0 and (py > 33 or absf(h.x) < 5.0): c = Color("#6B4A5E")   # een hoed
			img.set_pixel(px, py, c)
	return img
