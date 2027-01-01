# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/basis.gd"
## Nog meer plaatjes voor in een ballon van Hup: waar Krul heen gaat (het weggetje en het huisje van Das, zoals ze echt ver weg op beekweg staan), wat er gebeurt (regen, een drup, water, hup, stap voor stap), en vier woorden die ontstaan als Eend er een omdraait (lip en pil, pot en top, maan en naam).
## Hoogstens 60 breed en 48 hoog. Geen letters: een naamplaatje heeft een gezichtje.
const RECHT := Basis(RECHTS, Vector3.UP, VOOR)

static func _vat(maat := 1.0) -> T7.Vat:
	var v := T7.Vat.new()
	v.maat = maat
	v.T = Transform3D(RECHT, Vector3.ZERO)
	return v

static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _rij(img: Image, x: int, y: int, rijen: Array, kl: Dictionary) -> void:
	for j in rijen.size(): for i in (rijen[j] as String).length():
		if rijen[j][i] != ".": img.set_pixel(x + i, y + j, kl[rijen[j][i]])

## Het huisje van Das, uit de achtergrond van beekweg geknipt langs zijn eigen randje.
static func huis() -> Art.Plaat:
	var bron := beeld("plekken/beekweg/achter.png")
	var om := PackedVector2Array()
	for q: Array in [[606, 110], [626, 94], [668, 94], [690, 116], [692, 148], [744, 164], [790, 182], [826, 206], [836, 226], [836, 252], [862, 260], [884, 280], [884, 302], [866, 320], [850, 322], [850, 380], [834, 404], [800, 428], [756, 436], [728, 448], [692, 448], [662, 436], [598, 404], [550, 378], [542, 368], [542, 306], [518, 294], [508, 274], [518, 252], [542, 228], [558, 196], [556, 158], [578, 140], [606, 132]]:
		om.append(Vector2(q[0], q[1]) / 8.0)
	var img := _leeg(50, 46)
	for y in 46: for x in 50:
		var q := Vector2i(62 + x, 11 + y)
		if Geometry2D.is_point_in_polygon(Vector2(q) + Vector2(0.5, 0.5), om): img.set_pixel(x, y, bron.get_pixelv(Vector2i(120, 60) + q))
	for n in 2:                                                 # wat er langs de rand nog van lucht en gras aan zit gaat eraf
		var uit := img.duplicate() as Image
		for y in range(1, 45): for x in range(1, 49):
			var k := img.get_pixel(x, y)
			if k.a == 0.0 or k.get_luminance() < 0.56: continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if img.get_pixelv(Vector2i(x, y) + d).a == 0.0:
					uit.set_pixel(x, y, Color(0, 0, 0, 0))
					break
		img = uit
	return Art.Plaat.new(img, -25, -45)

const HUISJE := ["........oo....", ".....oooco....", "....oRRRRoo...", "...oRRRRRRRo..", "..oRrRRRRrRRo.", ".orrrrrrrrrrro", "..oWWwwwwwwo..", "..oWgWwddwwo..", "..oWWWwddwwo..", "..ooooooooo..."]

## Het weggetje: het slingert over het gras naar het huisje.
static func weg() -> Art.Plaat:
	var b := 58
	var h := 46
	var img := _leeg(b, h)
	for y in h: for x in b:
		var d := Vector2(maxf(absf(x + 0.5 - b * 0.5) - (b * 0.5 - 8.0), 0.0), maxf(absf(y + 0.5 - h * 0.5) - (h * 0.5 - 8.0), 0.0)).length()
		if d > 8.0: continue
		if d > 6.9 or x < 1 or y < 1 or x >= b - 1 or y >= h - 1:
			img.set_pixel(x, y, Color("#6F7E62"))
			continue
		var kim := 16.0 + sin(x * 0.085 + 0.6) * 2.4
		var k := Color("#DCEBF4") if y < 9 else Color("#EEE6EA")
		if y > 11.5 + sin(x * 0.12 + 2.0) * 1.6: k = Color("#A9D3C6")
		if y >= kim:
			var t := (y - kim) / (h - kim)
			k = Color("#C3E3A0") if Ruis.vlek(x * 0.6, y * 1.5, 7.0, 3) < 0.56 else Color("#AFD78F")
			if y - kim < 1.5: k = Color("#9CCB8C")
			var mid := 41.0 - 2.0 * t + sin(t * 5.4) * -15.0 * (0.45 + 0.55 * t)
			var w := 1.5 + 5.6 * t
			var naast := absf(x + 0.5 - mid)
			if naast < w + 0.9: k = Color("#CDAA78")
			if naast < w: k = Color("#F0D6A8") if x + 0.5 - mid > -w * 0.45 else Color("#E3C391")
			if naast > w + 2.0 and Ruis.punt(x, y, 31) < 0.022: k = Color("#FFF6D8") if Ruis.punt(y, x, 7) < 0.5 else Color("#F6C85C")
		img.set_pixel(x, y, k)
	_rij(img, 34, 7, HUISJE, {"o": Color("#7B4A4A"), "R": Color("#E88F78"), "r": Color("#C9675C"), "W": Color("#FBF1DF"), "w": Color("#DCCFD6"), "g": Color("#FBD673"), "d": Color("#5A9A86"), "c": Color("#F4EFE6")})
	return Art.Plaat.new(img, -29, -h)

const DRUP := ["..o..", "..o..", ".obo.", ".obo.", "obbbo", "obwbo", ".ooo."]
const DRUPKLEUR := {"o": Color("#4E86B8"), "b": Color("#86C6EA"), "w": Color("#EAF9FF")}

static func regen() -> Art.Plaat:
	var v := _vat(0.94)
	v.bol(Vector3(-5.2, 14.2, 0), Vector3(4.2, 3.7, 3.2), "wolk", "wolk", {"vloei": 0.6})
	v.bol(Vector3(0.4, 16.2, 0), Vector3(5.4, 5.2, 4.0), "wolk", "wolk", {"vloei": 0.6})
	v.bol(Vector3(5.6, 14.0, 0), Vector3(4.0, 3.4, 3.0), "wolk", "wolk", {"vloei": 0.6})
	v.bol(Vector3(0.2, 12.6, 0), Vector3(8.4, 2.3, 3.2), "wolk", "wolk", {"vloei": 0.6})
	var p := v.klaar()
	var img := _leeg(50, 24)
	for q: Array in [[2, 1], [13, 7], [22, 0], [32, 8], [42, 2], [6, 15], [25, 15]]: _rij(img, q[0], q[1], DRUP, DRUPKLEUR)
	return stapel([[Art.Plaat.new(img, -25, -18), 0, 0], [p, 0, 0]])

## `Een drup?`
static func drup() -> Art.Plaat:
	var v := _vat(1.12)
	v.draai(Vector3.ZERO, T7.lijn([[0, 0], [2.5, 0.7], [3.9, 3.0], [3.7, 5.8], [2.3, 9.4], [0.9, 13.2], [0, 16.4]]), "water", "drup", {"rond": 0.2})
	v.stempel(Vector3(-1.5, 4.6, 3.2), [".w", "ww", "ww", "w."], {"w": ["water", 0]}, {"rand": false})
	return v.klaar()

## Een stuk van het meer, met een randje zand.
static func water() -> Art.Plaat:
	var p := uit_kast("plekken/beekweg/dingen", "plas#0")
	var img := _leeg(58, 34)
	for y in 34: for x in 58:
		var d := Vector2((x + 0.5 - 29.0) / 29.0, (y + 0.5 - 17.0) / 17.0).length() + sin(atan2(y - 17.0, x - 29.0) * 5.0) * 0.025
		if d > 0.985: continue
		var k := p.img.get_pixel(118 + x, 44 + y)
		if d > 0.93: k = Color("#B08E62")
		elif d > 0.84: k = Color("#F2DDB0")
		elif d > 0.80: k = Color("#E8F7FA")
		img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -29, -30)

static func muziek() -> Art.Plaat:
	var v := _vat(1.14)
	for q: Array in [[-4.4, 2.0, -2.4], [3.6, 3.2, 5.6]]:
		v.bol(Vector3(q[0], q[1], 0), Vector3(2.7, 2.1, 1.9), "paars", "noot", {"as": Basis(Vector3.BACK, 0.32), "vloei": 0.3})
		v.staf(Vector3(q[2], q[1] + 0.4, 0), Vector3(q[2], q[1] + 11.6, 0), 0.62, 0.62, "paars", "noot", {"vloei": 0.3})
	v.staf(Vector3(-2.4, 13.0, 0), Vector3(5.6, 14.2, 0), 1.25, 1.25, "paars", "noot", {"vloei": 0.3})
	return v.klaar()

## Krul, midden in een hupje.
static func hup() -> Art.Plaat:
	var p := uit_kast("beeld/dieren/krul", "krul/hupjeM/0")
	var img := _leeg(60, 48)
	for q: Array in [[1, 41], [3, 34], [7, 28]]: _rij(img, q[0], q[1], [".o.", "ogo", ".o."], {"o": Color("#C9763A"), "g": Color("#F6B45C")})
	for q: Array in [[14, 44, 9], [28, 45, 12], [44, 44, 8]]: for i in int(q[2]): img.set_pixel(q[0] + i, q[1], Color("#C9763A") if i in [0, int(q[2]) - 1] else Color("#F6B45C"))
	img.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(12, 1))
	return Art.Plaat.new(img, -30, -44)

static func slaap() -> Art.Plaat: return uit_kast("beeld/dieren/krul", "krul/slaaptA/0")

## Stap voor stap: drie stenen uit de beek.
static func stapjes() -> Art.Plaat:
	var l: Array = []
	for i in 3:
		var p := uit_kast("plekken/beekweg/dingen", "steen%d#0" % (3 - i))
		l.append([Art.Plaat.new(p.img, 0, 0), 24 - i * 12, i * 9])
	return stapel(l)

static func lip() -> Art.Plaat:
	var v := _vat(0.98)
	v.plaat(Vector3(0, 6, 0), T7.rondom([[-9.4, 1.2], [-5.0, 3.6], [-1.6, 4.6], [0, 3.6], [1.6, 4.6], [5.0, 3.6], [9.4, 1.2], [4.4, 0.2], [0, -0.4], [-4.4, 0.2]]), 0.9, "lip", "boven", {"rond": 0.9})
	v.plaat(Vector3(0, 6, 0.4), T7.rondom([[-9.0, 0.8], [-4.4, -0.6], [0, -1.2], [4.4, -0.6], [9.0, 0.8], [5.6, -3.6], [0, -5.6], [-5.6, -3.6]]), 1.1, "lip", "onder", {"rond": 1.0})
	v.stempel(Vector3(2.4, 3.4, 2.2), ["wwww"], {"w": ["lip", 0]}, {"rand": false})
	return v.klaar()

static func pil() -> Art.Plaat:
	var v := _vat(1.1)
	v.staf(Vector3(-4.2, 3.6, 0), Vector3(4.2, 9.6, 0), 3.3, 3.3, "rood", "pil", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
		var u := RECHTS.dot(q)
		return ["email", 3] if u * 0.814 + (q.y - 6.6) * 0.581 < 0.0 else 0})
	v.stempel(Vector3(2.6, 11.0, 2.2), ["..w", ".ww", "ww."], {"w": ["rood", 0]}, {"rand": false})
	return v.klaar()

## De top van een berg, met sneeuw en een vlaggetje.
static func top() -> Art.Plaat:
	var v := _vat(0.84)
	var sneeuw := func(q: Vector3, _n: Vector3) -> Variant:
		var a := atan2(q.z, q.x)
		if q.y > 8.8 + sin(a * 5.0 + 0.8) * 1.5 + sin(a * 11.0) * 0.6: return ["email", 3]
		return 1 if fposmod(a * 2.2 + q.y * 0.16, 1.0) < 0.22 else 0
	v.draai(Vector3.ZERO, [[0, 0], [10.6, 0], [8.8, 2.6], [7.4, 5.0], [5.4, 8.6], [3.6, 11.0], [2.0, 14.4], [0, 16.0]], "rots", "berg", {"rond": 0.3, "kl": sneeuw})
	v.bol(Vector3(-6.6, 0.4, 2.0), Vector3(4.6, 4.0, 4.0), "rots", "berg", {"vloei": 1.0})
	v.staf(Vector3(0, 14.8, 0), Vector3(0, 23.6, 0), 0.42, 0.42, "hout_d", "stok")
	v.plaat(Vector3(0, 0, 0), [[0.3, 23.4], [6.0, 21.4], [0.3, 19.2]], 0.25, "oranje", "vlag")
	return v.klaar()

## Een naamplaatje, met een speld erboven.
static func naam() -> Art.Plaat:
	var v := _vat(1.0)
	v.plaat(Vector3(0, 7.6, 0), T7.rondom([[-9.0, 6.0], [9.0, 6.0], [9.4, 5.6], [9.4, -5.6], [9.0, -6.0], [-9.0, -6.0], [-9.4, -5.6], [-9.4, 5.6]], 1), 0.5, "blauw_d", "kaart", {"rond": 0.5, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.z < 0.5: return 0
		if Vector2(q.x * 1.414, q.y + 1.2).length() < 4.5: return ["deeg", 2]
		return ["papier_w", 2] if absf(q.x) < 8.0 and q.y > -5.0 and q.y < 2.8 else 0})
	v.stempel(Vector3(0, 6.3, 0.9), ["X....X", "X....X", "......", "pX..Xp", "..XX.."], {"X": Color("#4F3A4C"), "p": Color("#F0A08A")}, {"rand": false})
	v.doos(Vector3(0, 14.4, 0.2), Vector3(2.4, 1.0, 0.7), "staal", "speld", {"rond": 0.4})
	return v.klaar()
