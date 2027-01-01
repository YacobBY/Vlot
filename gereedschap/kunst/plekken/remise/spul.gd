# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de remise nog meer staat en hangt: de grote deuren, de lantaarn, de emmer met sop, de pet, de werkbank en de ladder. Alles in beeldpixels.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const Doek := preload("res://plekken/torentrap/doek.gd")
const Toren := preload("res://plekken/torentrap/toren.gd")
const Schuur := preload("schuur.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")

static func _snij(img: Image) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

# ------------------------------------------------------------------ de deuren

static func deuren_dicht() -> Art.Plaat:
	var d := Doek.new()
	var g := M.DEUR
	for y in range(g.position.y - 6, g.end.y):
		for x in range(g.position.x - 7, g.end.x + 7):
			if x < g.position.x or x >= g.end.x or y < g.position.y:          # het kozijn
				var b := y - g.position.y + 6 if y < g.position.y else (x - g.position.x + 7 if x < g.position.x else x - g.end.x)
				d.zet(x, y, R.HOUT, Toren.nerf(x if y < g.position.y else y, y if y < g.position.y else x, [-0.4, 0.4, 0.9, 1.0, 1.2, 1.8, 3.4][clampi(b, 0, 6)], 8))
				continue
			var blad := 0 if x < 135 else 1
			var a := x - g.position.x - blad * 92                              # 0 .. 91 in dit blad
			var v := y - g.position.y
			var nr := a / 11
			var t := 0.9 + 0.45 * (Ruis.heel(nr + blad * 20, 1, 5) % 3 - 1)
			if a % 11 == 0: t = 3.6
			elif a % 11 == 1: t -= 0.5
			elif Ruis.punt(a + blad * 100, v / 14, 6) < 0.10: t += 0.7
			var rand := a < 7 or a > 84 or v < 8 or v > 203 or absi(v - 106) < 5
			var buiten := a if blad == 0 else 91 - a                            # afstand tot de scharnieren
			var schoor := absf(buiten - (91.0 - (fposmod(v, 106.0) - 8.0) * 0.86)) < 5.0 and not rand
			if rand or schoor:
				t = Toren.nerf(x, y, 0.3, 7)
				if a in [0, 84] or v in [7, 211, 110] or schoor and absf(buiten - (91.0 - (fposmod(v, 106.0) - 8.0) * 0.86)) > 4.0: t += 2.0
			for s: int in [26, 176]:                                            # lange ijzeren gehengen
				if absi(v - s) < 4 and buiten < 52 - absi(v - s) * 2: d.zet(x, y, R.IJZER, [3.8, 1.8, 1.4, 1.4, 1.2, 0.8, 0.2][v - s + 3] - (1.2 if buiten % 14 == 7 and absi(v - s) < 2 else 0.0))
			if absi(v - 26) < 4 and buiten < 52 - absi(v - 26) * 2 or absi(v - 176) < 4 and buiten < 52 - absi(v - 176) * 2: continue
			d.zet(x, y, R.HOUT, t)
	for y in range(g.position.y + 2, g.end.y): if Ruis.punt(y / 4, 2, 4) > 0.15: d.kleur(134, y, R.MAANLICHT)       # de kier tussen de deuren
	for x in range(g.position.x + 2, g.end.x - 2): if Ruis.punt(x / 5, 3, 4) > 0.10: d.kleur(x, g.end.y - 1, R.MAANLICHT)
	for q: Array in [[56, 70, 150], [211, 150, 240], [78, 190, 250]]:
		for y in range(q[1], q[2]): if Ruis.punt(y / 4, q[0], 3) > 0.25: d.kleur(q[0], y, Color("#7683BC"))
	return _snij(d.klaar(func(x: int, y: int) -> float: return Schuur.licht(x, y)))

## Open: de straat van Praatum in het eerste licht, de twee deuren naar binnen geslagen, en lange banen ochtend op de vloer.
## `tram`: staat hij er nog, dan valt zijn schaduw naar je toe.
static func deuren_open(tram := true) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var g := M.DEUR
	var zon := Vector2(140, 122)
	const LUCHT := [Color("#AEC6EE"), Color("#C6D3EF"), Color("#E3DBE8"), Color("#F9DED2"), Color("#FFE5BC"), Color("#FFEFC4")]
	for y in range(g.position.y, g.end.y):
		for x in range(g.position.x, g.end.x):
			var t := (y - g.position.y) / 100.0 * 6.0
			if t - floorf(t) > 0.8 and (x + y) % 2 == 0: t += 0.3
			var nr := clampi(int(t), 0, 5)
			var l := Vector2(x + 0.5 - zon.x, y + 0.5 - zon.y).length()
			var k: Color = LUCHT[nr]
			if y < 152:
				if l < 11.0: k = Color("#FFFDF2")
				elif l < 22.0: k = Color("#FFF7DA")
				elif l < 36.0: k = LUCHT[mini(nr + 1, 5)]
				if y > 138 + 3.0 * sin(x * 0.11) + 2.0 * sin(x * 0.31): k = Color("#C7CFB4") if y < 145 else Color("#A9BE93")       # heuvels aan het eind van de straat
			else:                                                            # de straat, met de rails de stad uit
				var s := (y + 0.5 - 150.0) / 112.0
				var u := (x + 0.5 - 135.0) / s
				var diep := 60.0 / s
				k = Palet.ZAND[1].lerp(Palet.BAKSTEEN[0], 0.25)
				if Ruis.heel(floori((u + 300.0 + (7.0 if int(diep / 9.0) % 2 else 0.0)) / 15.0), int(diep / 9.0), 3) % 4 == 0: k = k.lerp(Palet.ZAND[0], 0.6)
				if fposmod(diep, 9.0) < 1.6 or fposmod(u + (7.0 if int(diep / 9.0) % 2 else 0.0), 15.0) < 1.4: k = k.lerp(Palet.ROTS[2], 0.42)
				if absf(u) > 70.0: k = Palet.STEEN[1].lerp(Palet.ZAND[0], 0.4) if fposmod(diep, 14.0) > 1.5 else Palet.STEEN[2]
				elif absf(u) > 67.5: k = Palet.STEEN[3]
				if absf(absf(u) - M.SPOOR) < 2.0: k = Color("#8C8AA2") if absf(absf(u) - M.SPOOR) > 1.0 else Color("#FFF8E8")
				if absf(x - zon.x) < 4.0 + (y - 150) * 0.16 and absf(u) < 67.0: k = k.lerp(Color("#FFF8DA"), 0.42)
			img.set_pixel(x, y, k)
	_huizen(img, g)
	# de deuren zelf, naar binnen geslagen: smalle planken in het verkort
	for kant: float in [-1.0, 1.0]:
		for x in range(20, 250):
			var s := (x + 0.5 - 135.0) / (kant * 92.0)
			if s < 1.0 or s > 1.20: continue
			for y in range(int(150.0 - 100.0 * s), mini(360, int(150.0 + 112.0 * s))):
				var w := (y - 150.0) / s + 100.0
				var t := 2.2
				if int((s - 1.0) * 60.0) % 3 == 0: t += 1.2
				if absf(w - 106.0) < 5.0 or w < 8.0 or w > 203.0: t -= 0.9
				if absf(w - 26.0) < 3.0 or absf(w - 176.0) < 3.0: t += 3.0
				if s < 1.02: t = 0.2                                                 # de rand vangt de zon
				elif s > 1.185: t += 1.6
				img.set_pixel(x, y, R.HOUT[clampi(int(t + 0.5), 0, 9)])
	# banen licht op de vloer: dezelfde keien, maar dan in de zon
	var d := Doek.new()
	for y in range(M.VLOER, 360):
		for x in 270:
			if img.get_pixel(x, y).a > 0.9: continue
			var s := Schuur.schaal(y + 0.5)
			var u := 135.0 + (x + 0.5 - 135.0) / s
			var rand := minf(u - 46.0, 224.0 - u)
			if tram and s > 1.30: rand = minf(rand, absf(u - 135.0) - 46.0)
			if rand < 0.0 or rand < 1.4 and (x + y) % 2: continue
			Schuur._vloer(d, x, y, 0)
	var licht := d.klaar(func(_x: int, y: int) -> float: return 0.7 + (y - 262.0) / 70.0)
	for y in range(M.VLOER, 360):
		for x in 270:
			var k := licht.get_pixel(x, y)
			if k.a > 0.5: img.set_pixel(x, y, k.lerp(Color("#FFD890"), 0.16))
	return _snij(img)

## Twee rijen huizen die naar het licht toe lopen; links staan ze in de zon, rechts in de schaduw.
static func _huizen(img: Image, g: Rect2i) -> void:
	var muur := [Palet.BAKSTEEN[1], Palet.PLEISTER[1], Palet.MINT[1], Palet.GEEL[1], Palet.ROZE[1], Palet.PLEISTER[2], Palet.BAKSTEEN[2], Palet.LILA[1]]
	var dak := [Palet.LILA[3], Palet.DAKPAN[2], Palet.BLAUW[3], Palet.DAKPAN[3], Palet.BLAUW[4]]
	var deur := [Palet.BLAUW[4], Palet.ROOD[3], Palet.MINT[4], Palet.HOUT[4], Palet.LILA[4]]
	for kant: float in [-1.0, 1.0]:
		for i in range(5, -1, -1):
			var z0 := 0.98 + i * 0.52
			var z1 := z0 + 0.52
			var nr := i * 3 + (1 if kant > 0.0 else 0)
			var hoog := 78.0 + 16.0 * (Ruis.heel(nr, 4, 2) % 3)
			for x in range(g.position.x, g.end.x):
				var s := (x + 0.5 - 135.0) / (kant * 82.0)
				if s <= 1.0 / z1 or s > 1.0 / z0: continue
				var f := (1.0 / s - z0) / 0.52                                      # 0 dichtbij, 1 ver, langs de gevel
				var voet := 150.0 + 110.0 * s
				var top := 150.0 - hoog * s
				var gevel := top - 16.0 * s * (1.0 - absf(f - 0.5) * 2.0)
				for y in range(maxi(g.position.y, int(gevel) - 2), mini(g.end.y, int(voet))):
					var w := (voet - y) / s                                             # hoogte in de maat van vooraan
					var k: Color = muur[nr % 8]
					if y < gevel + 2.0: k = dak[nr % 5]
					elif y < top and y < gevel + 4.0: k = Palet.WITHOUT[0]
					elif f < 0.03 or f > 0.97: k = k.darkened(0.16)
					elif w < 8.0: k = Palet.STEEN[2]
					else:
						var a := f * 30.0
						if w < 52.0:
							if a > 17.0 and a < 25.0 and w < 44.0: k = deur[nr % 5] if a > 18.0 and a < 24.0 and w < 42.0 else Palet.WITHOUT[0]
							elif a > 4.0 and a < 13.0 and w > 18.0 and w < 42.0: k = (Palet.BLAUW[1] if absf(a - 8.5) > 0.6 else Palet.WITHOUT[0]) if a > 5.0 and a < 12.0 and w > 20.0 and w < 40.0 else Palet.WITHOUT[0]
						elif w < 62.0 and w > 59.0: k = k.lerp(Palet.WITHOUT[0], 0.5)
						else:
							var b := fposmod(a, 13.0)
							if b > 3.0 and b < 11.0 and w > 70.0 and w < 96.0 and a < 26.0: k = (Palet.BLAUW[1] if absf(b - 7.0) > 0.6 and absf(w - 86.0) > 1.0 else Palet.WITHOUT[0]) if b > 4.0 and b < 10.0 and w > 72.0 and w < 94.0 else Palet.WITHOUT[0]
							elif b > 1.4 and b < 3.0 and w > 70.0 and w < 96.0 and a < 26.0: k = deur[(nr + 2) % 5]
					if kant > 0.0: k = Color(k.r * 0.82, k.g * 0.80, k.b * 0.92)
					img.set_pixel(x, y, k.lerp(Color("#FFEFCB"), 0.11 * i))

# ------------------------------------------------------------------ lantaarn, emmer, pet

static func lantaarn(aan: bool) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	if aan:
		for y in range(20, 176):
			for x in range(140, 270):
				var l := Vector2(x + 0.5 - M.LAMP.x, (y + 0.5 - M.LAMP.y)).length()
				var a := 0.34 * (1.0 - l / 70.0) if l < 70.0 else 0.0
				a = ceilf(a * 12.0 + (0.5 if (x + y) % 2 else 0.0) - 0.5) / 12.0
				if a > 0.0: img.set_pixel(x, y, Color(Color("#FFDF9C"), a))
	var t := Penseel.new(30, 70)
	var m: Array = [Color("#9AA0B8"), Color("#757B96"), Color("#565B76"), Color("#3F4359"), Color("#2C2F42")]
	for y in range(0, 26, 4): t.ring(15, y + 2, 1.8, 2.6, 1.1, m, {"toon": 2, "lijn": false})
	t.ring(15, 30, 7.5, 7.0, 1.5, m, {"van": 180, "tot": 360, "toon": 1})
	t.vh([[8, 36], [22, 36], [19, 30], [11, 30]], m, {"toon": 2})
	t.bk(8, 36, 22, 54, [Palet.LICHT, Palet.LICHT, Palet.LICHT_D] if aan else [Color("#8C90A8"), Color("#6C7089"), Color("#565A74")], {"toon": 1, "glad": true})
	if aan:
		t.ov(15, 46, 3.2, 5.2, [Color("#FFFDF0")], {"toon": 0, "lijn": false, "glad": true})
		t.ov(15, 48, 2.0, 3.0, [Palet.VUUR], {"toon": 0, "lijn": false, "glad": true})
	else: t.stip([[18, 40], [18, 41], [17, 42], [17, 43]], Color("#C8CCDE"))
	for x: float in [8.0, 22.0]: t.st([[x, 36], [x, 54]], 1.6, m, {"toon": 2, "lijn": false})
	t.st([[8, 45], [22, 45]], 1.0, m, {"toon": 3, "lijn": false})
	t.bk(6, 54, 24, 58, m, {"toon": 1})
	var l := t.klaar()
	for y in l.get_height():
		for x in l.get_width(): if l.get_pixel(x, y).a > 0.5: img.set_pixel(x + int(M.LAMP.x) - 15, y + 43, l.get_pixel(x, y))
	return _snij(img)

## Alleen nodig als de lantaarn uit is: dan ligt er een laag nacht over alles heen.
static func donker() -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	img.fill(Color(Color("#1B1F4A"), 0.46))
	return Art.Plaat.new(img, 0, 0)

static func emmer() -> Art.Plaat:
	var t := Penseel.new(40, 40)
	var zink := [Color("#D6DAE8"), Color("#AEB4CC"), Color("#8A90AE"), Color("#6A6F8F"), Color("#50546F")]
	t.ring(19, 16, 11.5, 13, 1.5, zink, {"van": 185, "tot": 355, "toon": 2})
	t.vh([[7, 17], [31, 17], [28, 36], [10, 36]], zink, {"toon": 2})
	t.ov(19, 36, 9, 2.4, zink, {"toon": 3, "glad": true})
	for y: int in [22, 30]: t.st([[8.5, y], [29.5, y]], 1.2, zink, {"toon": 3, "lijn": false})
	t.st([[26, 19], [25, 34]], 1.6, zink, {"toon": 0, "lijn": false})
	t.ov(19, 17, 12, 3.8, zink, {"toon": 3, "glad": true})
	var sop := [Color("#FFFFFF"), Color("#EEF4FB"), Color("#CFDDEE"), Color("#AFC2DC")]
	for q: Array in [[11, 15, 3.6], [17, 12.6, 4.6], [24, 13.6, 4.2], [28, 16.4, 2.8], [20, 16.6, 4.0], [13, 18.4, 2.4]]: t.ov(q[0], q[1], q[2], q[2] * 0.86, sop, {"bol": true, "toon": 1, "lijn": false})
	t.bk(21, 15, 32, 22, [Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[4]], {"toon": 1, "rond": 2, "hoek": 14})      # de spons
	t.stip([[24, 17], [28, 19], [26, 20], [30, 18]], Palet.GEEL[4])
	t.ov(6, 27, 1.8, 1.8, sop, {"bol": true, "toon": 1})
	return Art.Plaat.new(t.klaar(), 208, 304)

## De pet van de bestuurster, aan een haakje op de stijl.
static func pet() -> Art.Plaat:
	var t := Penseel.new(44, 34)
	var k := [Color("#7FA0C8"), Color("#5B7CA8"), Color("#456189"), Color("#364C6D"), Color("#2A3A55")]
	t.st([[21, 3], [21, 9]], 2.4, [Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[4]], {"toon": 1})
	t.ov(21, 14, 15, 7.5, k, {"toon": 2, "bol": true})
	t.vh([[9, 15], [33, 15], [32, 22], [10, 22]], k, {"toon": 2})
	t.bk(9, 18, 33, 22, [Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[4]], {"toon": 1, "glad": true})
	t.ov(21, 14.5, 3.4, 3.2, [Palet.GEEL[0], Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[4]], {"toon": 1, "bol": true})
	t.vh([[8, 22], [34, 22], [37, 26], [30, 28.6], [12, 28.6], [5, 26]], [Color("#5C5A78"), Color("#454360"), Color("#33314A"), Color("#262438")], {"toon": 1})
	return Art.Plaat.new(t.klaar(), 5, 124)

# ------------------------------------------------------------------ de werkbank en de ladder

static func werkbank() -> Art.Plaat:
	var d := Doek.new()
	# de werkbank, met een bankschroef, een pot gele lak met een kwast, en een oliekan
	for x0: int in [2, 58]: d.blok(x0, 250, x0 + 8, 308, R.HOUT, func(x: int, y: int) -> float: return Toren.nerf(y, x, [4.0, 2.0, 1.4, 1.2, 1.0, 0.8, 0.5, 0.2][x - x0], 4) + (1.5 if y > 305 else 0.0))
	d.blok(0, 286, 68, 291, R.HOUT, func(x: int, y: int) -> float: return Toren.nerf(x, y, [0.2, 1.0, 1.4, 2.2, 4.2][y - 286], 6))
	d.blok(0, 250, 68, 264, R.HOUT, func(x: int, y: int) -> float: return 4.4 if y == 263 or x in [33, 34] else Toren.nerf(x, y, 1.8 if y > 252 else 3.2, 8))
	for x0: int in [15, 49]: d.blok(x0, 256, x0 + 6, 259, R.BRONS, func(_x: int, y: int) -> float: return [0.4, 1.6, 3.4][y - 256])
	for y in range(238, 250):
		for x in range(0, 72 - (y - 238) / 3): d.zet(x, y, R.HOUT, Toren.nerf(x, y * 3, 0.0 if y < 246 else [0.3, 1.0, 1.8, 3.8][y - 246], 5) - (0.6 if y == 238 else 0.0))
	# een kist op de plank eronder
	d.blok(14, 270, 42, 286, R.HOUT, func(x: int, y: int) -> float: return 3.8 if (y - 270) % 5 == 4 or x == 14 else (0.6 if x < 18 or x > 38 else 1.6))
	var ijz := func(x0: int, y0: int, x1: int, y1: int, t: float) -> void: d.blok(x0, y0, x1, y1, R.IJZER, func(x: int, y: int) -> float: return t + (-0.9 if y == y0 or x == x1 - 1 else (1.8 if y == y1 - 1 or x == x0 else 0.0)))
	ijz.call(46, 230, 62, 236, 1.6)
	ijz.call(50, 236, 58, 241, 2.4)
	ijz.call(60, 226, 66, 237, 1.2)
	ijz.call(44, 226, 49, 237, 1.8)
	ijz.call(66, 230, 72, 232, 1.0)
	d.vorm(Rect2i(18, 222, 18, 20), R.PETROL, func(x: int, y: int) -> bool: return x >= 20 and x < 34 and y >= 226 and y < 241, 1.4)
	d.blok(20, 226, 34, 229, R.GEELLAK, func(_x: int, y: int) -> float: return 0.0 if y == 226 else 1.2)
	for q: Array in [[23, 229], [23, 230], [23, 231], [24, 229], [24, 230], [30, 229], [30, 230], [31, 229]]: d.zet(q[0], q[1], R.GEELLAK, 1.2)
	d.streep(Vector2(29, 227), Vector2(36, 211), 2.6, R.HOUT, 0.6)
	d.vorm(Rect2i(2, 224, 16, 18), R.BRONS, func(x: int, y: int) -> bool: return absf(x + 0.5 - 9.0) < 2.0 + (y - 226) * 0.36 and y >= 226 and y < 241, 1.4)
	d.streep(Vector2(11, 228), Vector2(17, 219), 1.8, R.BRONS, 1.2)
	# gereedschap aan de zijmuur, als schaduwen zo klein
	d.streep(Vector2(9, 186), Vector2(9, 208), 2.4, R.HOUT, 0.8)
	d.blok(4, 183, 15, 189, R.IJZER, func(x: int, y: int) -> float: return 1.0 if y < 185 else (2.0 if y < 188 else 3.8))
	var img := d.klaar(func(x: int, y: int) -> float: return Schuur.licht(x, y) - 1.5)
	for y in range(298, 313):
		for x in range(0, 76):
			var a := 0.44 if y < 305 else (0.30 if y < 309 else 0.16)
			if img.get_pixel(x, y).a < 0.5 and x < 76 - absi(y - 304): img.set_pixel(x, y, Color(Color("#1C1A33"), a))
	return _snij(img)

## De ladder, tegen de rechter stijl.
static func ladder() -> Art.Plaat:
	var d := Doek.new()
	var a0 := Vector2(244, 322)
	var a1 := Vector2(232, 118)
	var b0 := Vector2(263, 332)
	var b1 := Vector2(249, 112)
	for i in 12:
		var f := 0.05 + i * 0.083
		d.streep(a0.lerp(a1, f), b0.lerp(b1, f), 3.4, R.HOUT, 0.6)
	d.streep(a0, a1, 4.6, R.HOUT, 1.0)
	d.streep(b0, b1, 5.0, R.HOUT, 0.6)
	return _snij(d.klaar(func(x: int, y: int) -> float: return Schuur.licht(x, y) - 0.6))

static func stof(k: int) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for i in 34:
		if (i + k) % 5 == 4: continue
		var x: int = 150 + Ruis.heel(i, 1, 4) % 112 + [0, 1, 1, 0][(k + i / 3) % 4]
		var y: int = 62 + Ruis.heel(i, 2, 4) % 190 - [0, 1, 2, 1][(k + i) % 4]
		img.set_pixel(x, y, Color(Color("#FFEFC8"), 0.75 if i % 3 else 0.45))
	return _snij(img)
