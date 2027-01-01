# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat vast staat op de dorpskermis, recht van voren: de kraam met zijn luifel, de kegelbaan, de twee palen en de vlaggetjes ertussen.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Spul := preload("spul.gd")
const R := preload("res://plekken/zomerstoep/rijen.gd")
const M := preload("maten.gd")

static var _klaar: Array = []                ## de avond gebruikt dezelfde platen nog eens: dat scheelt de helft van het bakken

static func alles() -> Array:
	if _klaar.is_empty(): _klaar = [palen(), kraam(), baan()]
	return _klaar

static func nerf(x: int, y: int, toon: float, zaad: int) -> float:
	var n := Ruis.punt(floori((x + y * 13) / 17.0), y, zaad)
	return toon + (0.6 if n < 0.16 else (-0.5 if n > 0.92 else 0.0))

# ------------------------------------------------------------------ de kegelbaan

static func baan() -> Art.Plaat:
	var d := Doek.new()
	var y0: int = M.BAAN[0]
	var y1: int = M.BAAN[1]
	for x in range(0, 270):
		for y in range(y0, y1):
			var f := float(y - y0) / (y1 - y0)
			var plank := floori(pow(f, 0.86) * 6.0)
			var onder := floori(pow(float(y + 1 - y0) / (y1 - y0), 0.86) * 6.0)
			var t := nerf(x, y, 0.9 + [0.0, 0.4, -0.2, 0.25, 0.0, 0.35][clampi(plank, 0, 5)], 7)
			if onder != plank: t = 2.8
			elif (x + plank * 53) % 97 == 0: t = 3.0
			elif (x + plank * 53) % 97 in [3, 94] and y % 3 == 0: t = 3.4
			d.zet(x, y, R.HOUT, t)
		for j in 5: d.zet(x, y0 - 5 + j, R.MINT, [1.0, 2.2, 2.8, 3.4, 5.0][j])                     # een randje achter
		for j in 9: d.zet(x, y1 + j, R.MINT, [0.6, 1.8, 2.4, 2.6, 2.8, 3.0, 3.2, 4.0, 5.4][j] + (1.2 if x % 44 in [0, 1] else 0.0))      # en een balk ervoor
	for i in 3:                                                             # drie pijlen op het hout, waar de bal langs gaat
		for j in 9:
			var h := 6 - absi(j - 4) * 3 / 2
			for q in maxi(0, h): d.zet(58 + i * 9 - 2 + q / 2, 256 + j, R.WIT, 1.0)
	return Spul.af(d)

# ------------------------------------------------------------------ de kraam

static func wafeltje(d: Doek, x: float, y: float, r: float) -> void:
	d.ovaal(x, y, r, r * 0.92, R.GOUD, func(px: int, py: int) -> float: return 2.0 + (1.8 if posmod(px - int(x), 4) == 2 or posmod(py - int(y), 4) == 2 else 0.0) - (px - x) / r * 0.5, 2.2)

static func kraam() -> Art.Plaat:
	var d := Doek.new()
	var c := M.KRAAM
	var l := int(c.x) - 46
	var r := int(c.x) + 46
	var voet := int(c.y)
	# binnen: een warme achterwand met een plank voor de vier prijzen (die zijn los: prijs())
	for y in range(voet - 96, voet - 36): for x in range(l + 4, r - 4): d.zet(x, y, R.BINNEN, 2.2 + (0.9 if y < voet - 84 else 0.0) + (0.7 if posmod(x - l, 11) == 0 else 0.0) + (0.5 if x < l + 9 else 0.0))
	for y: int in [voet - 62]: for x in range(l + 7, r - 7): for j in 3: d.zet(x, y + j, R.HOUT, [0.8, 2.0, 4.2][j])
	# de palen en de toonbank
	for x0: int in [l, r - 5]: for y in range(voet - 100, voet): for i in 5: d.zet(x0 + i, y, R.WIT if posmod(floori((y + i * 1.2) / 6.0), 2) else R.ROOD, [3.2, 2.2, 1.6, 1.2, 0.8][i])
	for y in range(voet - 34, voet):
		for x in range(l - 3, r + 3):
			var u := x - l + 3
			d.zet(x, y, R.MINT if posmod(u / 14, 2) == 0 else R.WIT, 2.0 + (0.9 if u < 3 else 0.0) + (1.0 if posmod(u, 14) == 0 else 0.0) + (1.5 if y < voet - 31 else 0.0) + (0.8 if y > voet - 4 else 0.0))
	for i in 7:                                                             # een sierrand van halve rondjes
		var x := l + 5 + i * 14
		for py in range(voet - 32, voet - 22): for px in range(x - 7, x + 8):
			if Vector2((px + 0.5 - x) / 7.0, (py - voet + 32.0) / 8.0).length() < 1.0: d.zet(px, py, R.ROOD if i % 2 else R.GOUD, 2.0 + (1.0 if Vector2((px + 0.5 - x) / 7.0, (py + 1.0 - voet + 32.0) / 8.0).length() >= 1.0 else 0.0))
	for x in range(l - 7, r + 7): for j in 6: d.zet(x, voet - 38 + j, R.HOUT, nerf(x, j, [0.0, 0.5, 0.9, 1.8, 2.4, 4.4][j], 3))
	# op de toonbank: een wafelijzer, een stapel wafels, een schaal aardbeien en een kan
	var t := voet - 38
	d.ovaal(l + 13, t - 3, 9.5, 4.0, R.IJZER, 4.0, 1.4)
	d.ovaal(l + 13, t - 8, 9.5, 5.0, R.IJZER, 2.4, 1.6)
	d.streep(Vector2(l + 21, t - 8), Vector2(l + 29, t - 11), 2.6, R.ROOD, 2.4, 1.4)
	d.ovaal(l + 43, t - 1.5, 11.0, 2.6, R.WIT, 1.0, 1.6)
	for i in 4: d.ovaal(l + 43 + (i % 2) * 1.5 - 0.7, t - 4.0 - i * 3.4, 8.6, 2.9, R.GOUD, 2.6 + (i % 2) * 0.5, 1.6)
	d.ovaal(l + 43, t - 18.0, 3.4, 3.2, R.ROOD, 2.4, 1.4)
	Spul.vlak(d, [Vector2(l + 60, t - 8), Vector2(l + 80, t - 8), Vector2(l + 76, t), Vector2(l + 64, t)], R.BLAUW, 2.0, 1.8)
	for q: Array in [[63, -9], [68, -10], [73, -9], [77, -9], [66, -13], [71, -14], [75, -12]]: d.ovaal(l + q[0], t + q[1], 3.0, 3.0, R.ROOD, 2.0, 1.6)
	# de luifel
	for y in range(voet - 128, voet - 84):
		var f := clampf((y - (voet - 128.0)) / 34.0, 0.0, 1.0)
		var half := lerpf(39.0, 54.0, f)
		for x in range(int(c.x - half), mini(270, int(c.x + half) + 1)):
			var u := (x + 0.5 - c.x) / half * 4.5 + 4.5
			var nr := floori(u)
			if nr < 0 or nr > 8: continue
			if y >= voet - 94 and y - (voet - 94.0) > 8.5 * sqrt(maxf(0.0, 1.0 - pow((u - nr) * 2.0 - 1.0, 2.0))): continue
			d.zet(x, y, R.ROOD if nr % 2 else R.WIT, (1.9 if nr % 2 else 0.9) + (1.1 if y >= voet - 94 else f * 0.5) + (0.8 if u - nr < 0.07 else 0.0) - (x - c.x) / half * 0.5)
	for x in range(int(c.x) - 40, int(c.x) + 41): for j in 3: d.zet(x, voet - 130 + j, R.HOUT, [0.6, 2.0, 3.6][j])
	# lampjes onder de luifel: die branden altijd
	for i in 8:
		var x := l + 8 + i * 11
		d.zet(x, voet - 86, R.IJZER, 4.0)
		for q: Vector2i in [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 2)]: d.kleur(x + q.x, voet - 85 + q.y, Palet.LICHT if q != Vector2i(-1, 0) else Palet.LICHT_D)
	# en bovenop een wafel zo groot als een wiel
	wafeltje(d, c.x, voet - 140.0, 13.0)
	d.ovaal(c.x + 3.0, voet - 145.0, 5.0, 3.6, R.WIT, 0.6, 1.4)
	d.ovaal(c.x + 4.0, voet - 149.0, 3.0, 3.0, R.ROOD, 2.2, 1.4)
	return Spul.af(d)

# ------------------------------------------------------------------ de prijzen op de plank

const PRIJS := [187, 208, 229, 249]             ## het midden van elke prijs; eronder, op de toonbank, is plaats voor een bordje
const PLANK := 172

## Een schrift waar een regel in geschreven is.
static func regel(_k := 0) -> Art.Plaat:
	var d := Doek.new()
	var x0: int = PRIJS[0] - 8
	for y in range(PLANK - 21, PLANK):
		for x in range(x0, x0 + 17):
			var u := x - x0
			var v := y - PLANK + 21
			if u < 3: d.zet(x, y, R.ROOD, 2.0 + (1.0 if u == 0 else 0.0))
			elif v == 0 or v == 20 or u == 16: d.zet(x, y, R.ROOD, 2.0)
			else: d.zet(x, y, R.WIT if v % 4 != 3 else R.BLAUW, 0.0 if v % 4 != 3 else 1.0)
	for i in 11: d.zet(x0 + 5 + i, PLANK - 11 + [0, -1, -1, 0, 1, 0, -1, 0, 1, 1, 0][i], R.BLAUW, 5.0)      # de regel zelf, in een krabbel
	return Spul.af(d)

## De vlegel: een pop van lappen die zijn tong uitsteekt. 1: nog verder, met zijn armen omhoog.
static func vlegel(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := Vector2(PRIJS[1] + 0.5, PLANK - 13.0)
	for s: float in [-1.0, 1.0]:
		d.streep(c + Vector2(s * 3.0, 9.0), c + Vector2(s * 4.0, 12.0), 3.4, R.BLAUW, 3.0, 1.2)
		d.streep(c + Vector2(s * 4.0, 4.0), c + (Vector2(s * 9.0, 7.0) if k == 0 else Vector2(s * 9.0, -3.0)), 3.0, R.GOUD, 2.0, 1.4)
	d.blok(int(c.x) - 5, int(c.y) + 3, int(c.x) + 6, int(c.y) + 11, R.GOUD, func(x: int, y: int) -> float: return 2.0 if posmod(y, 3) else 4.0)
	for i in 9:                                                          # haren van wol
		var a := lerpf(-2.0, 2.0, i / 8.0)
		d.streep(c + Vector2(sin(a), -cos(a)) * 5.0 + Vector2(0, -2), c + Vector2(sin(a), -cos(a)) * 8.6 + Vector2(0, -2), 2.2, R.ORANJE, 1.0 + i % 2, 0.0)
	d.ovaal(c.x, c.y - 2.0, 6.6, 6.2, [Color("#FFF1DC"), Color("#FBDDBE"), Color("#EEC3A0"), Color("#D9A485")], 0.6, 1.4)
	d.zet(int(c.x) - 3, int(c.y) - 4, R.IJZER, 7.0)
	d.zet(int(c.x) - 3, int(c.y) - 3, R.IJZER, 7.0)
	for i in 3: d.zet(int(c.x) + 2 + i, int(c.y) - 3 - (1 if i == 1 else 0), R.IJZER, 7.0)      # en een knipoog
	d.blok(int(c.x) - 2, int(c.y) + 1, int(c.x) + 3, int(c.y) + 2, R.ROOD, 6.0)
	d.blok(int(c.x) - 1, int(c.y) + 2, int(c.x) + 2, int(c.y) + (5 if k == 0 else 8), R.ROOD, func(x: int, _y: int) -> float: return 2.0 if x != int(c.x) else 3.0)
	return Spul.af(d)

## Een postzegel in een gouden lijstje: een bootje op zee.
static func zegel(_k := 0) -> Art.Plaat:
	var d := Doek.new()
	var x0: int = PRIJS[2] - 9
	for y in range(PLANK - 22, PLANK):
		for x in range(x0, x0 + 18):
			var r := mini(mini(x - x0, x0 + 17 - x), mini(y - PLANK + 22, PLANK - 1 - y))
			if r < 2: d.zet(x, y, R.GOUD, (1.0 if x > x0 + 9 or y < PLANK - 14 else 3.0) + r)
			elif r == 2: d.zet(x, y, R.BINNEN, 3.0)
			elif r == 3: d.zet(x, y, R.WIT if posmod(x + y, 2) else R.BINNEN, 0.0 if posmod(x + y, 2) else 3.0)
			else: d.zet(x, y, R.WIT if r == 4 else (R.MINT if y < PLANK - 9 else R.BLAUW), 0.0 if r == 4 else (1.0 if y < PLANK - 9 else 3.0))
	for q: Array in [[6, 12], [7, 12], [8, 12], [9, 12], [10, 12], [11, 12], [7, 13], [8, 13], [9, 13], [10, 13]]: d.zet(x0 + q[0], PLANK - 22 + q[1], R.ROOD, 3.0)
	for j in 5: for i in range(0, 1 + j / 2 + 1): d.zet(x0 + 9 + i, PLANK - 22 + 6 + j, R.WIT, 0.0)
	return Spul.af(d)

## Een houten vogel op een stokje. 1: hij tjilpt.
static func vogel(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := Vector2(PRIJS[3] + 0.5, PLANK - 13.0)
	d.streep(c + Vector2(0, 5), c + Vector2(0, 11), 1.8, R.HOUT, 3.0, 0.0)
	d.blok(int(c.x) - 4, PLANK - 3, int(c.x) + 5, PLANK, R.HOUT, func(_x: int, y: int) -> float: return 1.0 if y == PLANK - 3 else 3.0)
	d.streep(c + Vector2(5, 2), c + Vector2(9, -2 if k == 0 else -4), 3.2, R.BLAUW, 3.0, 1.2)
	d.ovaal(c.x + 0.5, c.y + 1.0, 6.4, 5.2, R.BLAUW, 2.0, 1.6)
	d.ovaal(c.x - 3.5, c.y - 4.5, 4.4, 4.2, R.BLAUW, 1.6, 1.4)
	d.ovaal(c.x - 1.5, c.y + 3.0, 3.6, 2.8, R.GOUD, 1.6, 0.0)
	Spul.vlak(d, [c + Vector2(0, -1), c + Vector2(6, 0 if k == 0 else -6), c + Vector2(3, 4 if k == 0 else -1)], R.BLAUW, 4.0, 0.8)
	d.zet(int(c.x) - 5, int(c.y) - 6, R.IJZER, 7.0)
	if k == 0: for q: Array in [[-9, -4], [-10, -4], [-9, -3]]: d.zet(int(c.x) + q[0], int(c.y) + q[1], R.GOUD, 3.0)
	else: for q: Array in [[-9, -6], [-10, -7], [-9, -3], [-10, -2], [-9, -5], [-9, -4]]: d.zet(int(c.x) + q[0], int(c.y) + q[1], R.GOUD if q[1] not in [-5, -4] else R.ROOD, 3.0)
	return Spul.af(d)

## De vijfde prijs: een vlag, opgerold om zijn stok. Hij staat tegen de kraam; 1 ligt hij in het gras.
static func vlag(k: int) -> Art.Plaat:
	var d := Doek.new()
	var a := Vector2(163, 232) if k == 0 else Vector2(150, 322)
	var b := Vector2(171, 180) if k == 0 else Vector2(194, 312)
	d.streep(a, b, 2.4, R.HOUT, 2.0, 1.4)
	var langs := (b - a).normalized()
	for i in 30:
		var p := a.lerp(b, 0.30 + 0.62 * i / 29.0)
		var w := 3.6 - 1.2 * absf(i - 14.5) / 14.5
		for s in range(-4, 5):
			var q := p + langs.orthogonal() * s
			if absf(s) <= w: d.zet(floori(q.x), floori(q.y), [R.ROOD, R.WIT, R.BLAUW][posmod(floori((i + s * 1.4) / 5.0), 3)], 2.0 + (1.0 if s * (1.0 if k == 0 else -1.0) < -1.5 else 0.0))
	d.ovaal(b.x, b.y, 2.6, 2.6, R.GOUD, 1.4, 1.4)
	return Spul.af(d)

# ------------------------------------------------------------------ palen en vlaggetjes

static func palen() -> Art.Plaat:
	var d := Doek.new()
	for q: Array in [[M.PAAL_L, 236], [M.PAAL_R, 236]]:
		var p: Vector2 = q[0]
		for y in range(int(p.y) - 6, q[1]): for i in 5: d.zet(int(p.x) - 2 + i, y, R.WIT if posmod(floori((y + i * 1.3) / 8.0), 2) else R.BLAUW, [3.2, 2.0, 1.4, 1.0, 0.8][i])
		d.ovaal(p.x + 0.5, p.y - 8.0, 4.2, 4.2, R.GOUD, 1.8, 1.8)
	return Spul.af(d)

## De vlaggetjes wapperen: 4 beeldjes.
static func vlaggetjes(k := 0) -> Art.Plaat:
	var d := Doek.new()
	var op := func(x: float) -> float:
		var u := (x - M.PAAL_L.x) / (M.PAAL_R.x - M.PAAL_L.x)
		return lerpf(M.PAAL_L.y - 2.0, M.PAAL_R.y - 2.0, u) + 9.0 * (1.0 - pow(u * 2.0 - 1.0, 2.0))
	for i in 15:
		var x := 18.0 + i * 16.6
		var y: float = op.call(x)
		var zwaai := 2.2 * sin(i * 0.9 + k * TAU / 4.0)
		Spul.vlak(d, [Vector2(x - 5.0, op.call(x - 5.0)), Vector2(x + 5.0, op.call(x + 5.0)), Vector2(x + zwaai, y + 12.0)], [R.ROOD, R.GOUD, R.MINT, R.BLAUW, R.ROZE][i % 5], 2.0, 1.2)
	var s := Spul.af(d)
	var img := Image.create_empty(270, 120, false, Image.FORMAT_RGBA8)
	img.blit_rect(s.img, Rect2i(Vector2i.ZERO, s.img.get_size()), Vector2i(s.dx, s.dy))
	for x in range(int(M.PAAL_L.x), int(M.PAAL_R.x) + 1): img.set_pixel(x, roundi(op.call(x + 0.5)), Color("#8C7A86"))
	for y in range(70, 112): for x in range(200, 236):                  # de grote wafel op de kraam hangt ervoor
		if Vector2((x + 0.5 - M.KRAAM.x) / 14.6, (y + 0.5 - M.KRAAM.y + 140.0) / 13.6).length() < 1.0 or Vector2(x + 0.5 - M.KRAAM.x - 4.0, y + 0.5 - M.KRAAM.y + 149.0).length() < 4.4: img.set_pixel(x, y, Color(0, 0, 0, 0))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## Damp van het wafelijzer. 4 beeldjes.
static func damp(k: int) -> Art.Plaat:
	var img := Image.create_empty(270, 240, false, Image.FORMAT_RGBA8)
	for i in 3:
		for j in 20:
			var t := (j + k * 5) % 20
			var x := M.KRAAM.x - 46 + 9 + i * 4 + 2.0 * sin(j * 0.55 + i * 1.9 + k * 1.57)
			var y := M.KRAAM.y - 50 - j
			if t > 14 or j > 15 - i * 3: continue
			for b in 2: img.set_pixel(int(x) + b, int(y), Color(1, 1, 1, 0.75 - j * 0.035))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)
