# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat los is in de torenhal: de staart van het beest met de strik erin, de klok en de vlok, het touw met de bel, de lantaarn, de slee, de muis, het vogeltje, en wat er door de lucht dwarrelt.
## Alles komt als plaat terug met zijn hoek op de pixel van het beeld (dx, dy zijn beeldpixels; plek.gd trekt er het voetpunt af).
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Doek := preload("doek.gd")
const Toren := preload("toren.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")

## Een donker lijntje om alles heen, net als om de voxels: de kleur erbinnen, donkerder.
static func rand(img: Image, hoe := Art.P_OMLIJN) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0: continue
			for q: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var p := Vector2i(x, y) + q
				if p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height(): continue
				var c := img.get_pixelv(p)
				if c.a < 1.0: continue
				uit.set_pixel(x, y, Color(c.r * hoe, c.g * hoe, c.b * hoe))
				break
	return uit

static func snij(img: Image, oy := 0) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y - oy)

static func _vlak(d: Doek, p: Array, rij: Array, toon, lijn := 2.4) -> void:
	var v := PackedVector2Array(p)
	var r := Rect2(v[0], Vector2.ZERO)
	for q in v: r = r.expand(q)
	d.vorm(Rect2i(r.grow(1.0)), rij, func(x: int, y: int) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), v), toon, lijn)

# ------------------------------------------------------------------ de staart

const BOVEN := 120
const LIJN := [Vector2(163, -128), Vector2(159, -70), Vector2(162, -10), Vector2(165, 46), Vector2(160, 100), Vector2(157, 142), Vector2(162, 168), Vector2(174, 182), Vector2(187, 177), Vector2(190, 167)]
const KRUL := [Vector2(163, -128), Vector2(159, -70), Vector2(162, -10), Vector2(166, 44), Vector2(163, 92), Vector2(150, 128), Vector2(133, 158), Vector2(140, 190), Vector2(168, 200), Vector2(190, 182)]      ## zo krult hij om iemand heen
const KNOOP := 5.0                       ## bij dit punt van LIJN zit de strik

static func _staartpunt(t: float, k: int) -> Vector2:
	var i := clampi(int(t), 0, LIJN.size() - 2)
	var l: Array = LIJN if k < 3 else KRUL
	var p: Vector2 = (l[i] as Vector2).cubic_interpolate(l[i + 1], l[maxi(0, i - 1)], l[mini(l.size() - 1, i + 2)], t - i)
	if k >= 3: return p + Vector2(0, 2.0 if k == 4 else 0.0)
	var f := clampf((p.y + 120.0) / 300.0, 0.0, 1.0)
	if k == 2: return p + Vector2(-3.0 * f * f, -10.0 * f * f)                       # hij trekt hem een stukje op
	return p + Vector2([-4.0, 4.5][k] * f * f, 0.0 if k == 0 else -1.0 * f)

## Zo zacht als een handdoek, en zo lang als een trap. 0 en 1: hij zwaait; 2: hij trekt even op; 3 en 4: hij krult zich om iemand heen (die zit dan in de bocht, rond pixel 164, 168), en tilt.
static func staart(k: int) -> Art.Plaat:
	var d := Doek.new(270, 330, BOVEN)
	var af := PackedFloat32Array()
	af.resize(d.b * d.h)
	af.fill(9.0)
	const N := 260
	var n := LIJN.size() - 1
	var langs := 0.0
	var was := _staartpunt(0.0, k)
	for i in N + 1:
		var t := float(i) / N * n
		var p := _staartpunt(t, k)
		langs += p.distance_to(was)
		var as_ := (_staartpunt(minf(t + 0.05, n), k) - _staartpunt(maxf(t - 0.05, 0.0), k)).normalized()
		was = p
		var pluim := t > KNOOP
		var s := lerpf(10.6, 8.6, clampf(t / KNOOP, 0.0, 1.0))
		if pluim:
			var q := (t - KNOOP) / (n - KNOOP)
			s = lerpf(7.5, 14.5, clampf(q / 0.30, 0.0, 1.0)) if q < 0.30 else lerpf(14.5, 1.6, pow((q - 0.30) / 0.70, 1.5))
		elif t > KNOOP - 0.25: s -= 1.6 * (t - KNOOP + 0.25) / 0.25
		for y in range(floori(p.y - s) - 2, ceili(p.y + s) + 3):
			for x in range(floori(p.x - s) - 2, ceili(p.x + s) + 3):
				if x < 0 or x >= d.b or y < -d.oy or y >= d.h - d.oy: continue
				var v := Vector2(x + 0.5, y + 0.5) - p
				var dwars := v.dot(as_.orthogonal())
				var ruw := 1.0 + (Ruis.punt(floori(langs / 2.6), signi(int(dwars * 10.0)), 6) - 0.5) * 0.20
				if pluim: ruw = 1.0 + 0.17 * (fposmod(langs / 8.5 + (0.5 if dwars > 0.0 else 0.0), 1.0) - 0.62)
				var m := v.length() / (s * ruw)
				var j := (y + d.oy) * d.b + x
				if m > 1.0 or m >= af[j]: continue
				af[j] = m
				var u := dwars / s
				var haartje := Ruis.punt(floori(u * 5.0 + 20.0), floori(langs / 6.0), 3)
				var toon := 3.9 - 1.5 * (v.normalized().dot(Vector2(0.78, -0.62)) * m) + (0.55 if haartje < 0.2 else (-0.55 if haartje > 0.84 else 0.0))
				if m > 0.80: toon += 0.9
				if pluim:
					var lok := fposmod(langs / 8.5 + absf(u) * 1.1 + (0.5 if dwars > 0.0 else 0.0), 1.0)
					toon -= 2.3 - (1.1 if lok < 0.16 else (-0.4 if lok > 0.78 else 0.0))
				elif posmod(floori((langs + 5.0 * Ruis.punt(floori(u * 4.0 + 20.0), 1, 5)) / 15.0), 2) == 0: toon -= 1.9
				else: toon += 0.5
				d.zet(x, y, R.HAAR, toon)
	return snij(rand(d.klaar(func(_x: int, y: int) -> float: return clampf((40.0 - y) / 46.0, 0.0, 3.4) * 1.1)), BOVEN)

## De strik: los, zodat hij ook weg kan. 0 tot 2 horen bij dezelfde standen van de staart; 3 is de strik alleen, op de grond; 4 en 5: hij fladdert met zijn lussen; 6 en 7: er glinstert iets in (0 en 1 van de staart); 8 en 9 horen bij de krul van de staart (3 en 4).
static func strik(k: int) -> Art.Plaat:
	var d := Doek.new(270, 360)
	var c := _staartpunt(KNOOP, k).round() if k < 3 else (Vector2(112, 322) if k == 3 else ((_staartpunt(KNOOP, 0) + _staartpunt(KNOOP, 1)) / 2.0).round())
	if k >= 6: c = _staartpunt(KNOOP, [0, 1, 3, 4][k - 6]).round()
	var kant: float = [-0.07, 0.07, -0.05, 0.0, 0.0, 0.0, -0.07, 0.07, 0.35, 0.35][k]
	var op_: float = [1.0, 1.0, 1.0, 1.0, 1.8, 0.25, 1.0, 1.0, 1.0, 1.0][k]                # hoe hoog de lussen staan
	var om := func(l: Array) -> Array: return l.map(func(q: Array) -> Vector2: return c + Vector2(q[0], q[1]).rotated(kant))
	for s: float in [-1.0, 1.0]:                            # de linten
		_vlak(d, om.call([[s * 1.0, 1], [s * 5.0, 9], [s * 11.5, 18], [s * 7.6, 18.5], [s * 6.0, 22.5], [s * 2.0, 12], [s * -1.0, 3]]), R.STRIK, 3.4 if s < 0.0 else 2.7)
	for s: float in [-1.0, 1.0]:                            # de lussen
		_vlak(d, om.call([[0, -2.5], [s * 7.0, -9.0 * op_ + 2.0 * (1.0 - op_)], [s * 15.0, -12.0 * op_ + 3.0 * (1.0 - op_)], [s * 19.5, -8.0 * op_ + 5.0 * (1.0 - op_)], [s * 19.0, 2.0 + 9.0 * (1.0 - op_)], [s * 15.5, 8.0 + 7.0 * (1.0 - op_)], [s * 8.0, 6.0 + 3.0 * (1.0 - op_)], [0, 2.5]]), R.STRIK, func(x: int, y: int) -> float:
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-kant)
			return 2.2 + (0.9 if s < 0.0 else 0.0) + clampf(q.y / 9.0, -0.8, 1.2) + (0.9 if absf(q.y * 2.0 + 1.0) < 1.3 and absf(q.x) < 11.0 else 0.0))
		var gat: Vector2 = om.call([[s * 13.0, -2.0 + 6.0 * (1.0 - op_)]])[0]
		d.ovaal(gat.x, gat.y, 3.6, 4.8, R.STRIK, 5.4, 0.0)
	d.ovaal(c.x, c.y, 4.6, 5.2, R.STRIK, func(x: int, y: int) -> float: return 2.4 + (y - c.y) * 0.16 - (x - c.x) * 0.10, 2.2)
	d.zet(roundi(c.x) + 1, roundi(c.y) - 3, R.STRIK, 0.0)
	d.zet(roundi(c.x), roundi(c.y) - 3, R.STRIK, 0.4)
	var img := rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0))
	if k in [6, 7]:                                                  # een glinstering in de knoop
		var g := Vector2i(c) + Vector2i(1, -1)
		for q: Array in [[0, 0, 0], [1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [2, 0, 0], [-2, 0, 0], [0, 2, 0], [0, -2, 0], [3, 0, 1], [-3, 0, 1], [0, 3, 1], [0, -3, 1], [1, 1, 1], [-1, -1, 1], [1, -1, 1], [-1, 1, 1]]:
			if k == 7 and maxi(absi(q[0]), absi(q[1])) > 1: continue
			img.set_pixel(g.x + q[0], g.y + q[1], Color("#FFFFFF") if q[2] == 0 else Color("#FFF6CF"))
	return snij(img)

# ------------------------------------------------------------------ de klok en de vlok

const ZWEEF := Vector2(108, 146)         ## hier dwarrelt wat er op het bordje staat
const SLINGER := [0.0, 0.17, 0.0, -0.17]

## Een kleine wekker, die tikt terwijl hij valt: bij elk beeldje staat zijn wijzer verder.
static func klok(k: int) -> Art.Plaat:
	var d := Doek.new(270, 360)
	var c: Vector2 = ZWEEF + Vector2([0, 2, 0, -2][k], [0, 1, 0, 1][k])
	var a: float = SLINGER[k]
	var om := func(x: float, y: float) -> Vector2: return c + Vector2(x, y).rotated(a)
	for s: float in [-1.0, 1.0]:
		var voet: Vector2 = om.call(s * 8.5, 13.5)
		d.streep(om.call(s * 6.0, 9.0), voet, 3.4, R.ROOD, 4.0)
		var b: Vector2 = om.call(s * 8.2, -13.6)                    # de twee bellen
		d.ovaal(b.x, b.y, 6.0, 5.0, R.STRIK, func(x: int, y: int) -> float: return 2.0 - (x - b.x) * 0.22 + (y - b.y) * 0.34, 2.0)
	d.streep(om.call(0.0, -12.0), om.call([0.0, 2.0, 0.0, -2.0][k], -17.5), 2.0, R.IJZER, 2.0)      # en het hamertje
	d.ovaal((om.call([0.0, 2.6, 0.0, -2.6][k], -18.5) as Vector2).x, (om.call(0.0, -18.5) as Vector2).y, 2.6, 2.2, R.IJZER, 1.0, 2.0)
	d.ovaal(c.x, c.y, 14.0, 14.0, R.ROOD, func(x: int, y: int) -> float: return 2.3 - (x - c.x) * 0.07 + (y - c.y) * 0.09, 2.2)
	d.ovaal(c.x, c.y, 10.4, 10.4, R.WIT, func(x: int, y: int) -> float: return 2.2 if (x - c.x) < -5.0 - (y - c.y) * 0.6 else 0.5, 1.4)
	for i in 12:
		var q: Vector2 = c + Vector2(0, -8.0).rotated(a + i * TAU / 12.0)
		if i % 3 == 0: d.blok(floori(q.x), floori(q.y), floori(q.x) + 2, floori(q.y) + 2, R.WIT, 6.6)
		else: d.zet(floori(q.x), floori(q.y), R.WIT, 5.0)
	var groot: Vector2 = c + Vector2(0, -7.4).rotated(a + k * TAU / 8.0)
	d.streep(c, groot, 1.9, R.WIT, 7.6, 0.0)
	d.streep(c, c + Vector2(0, -4.8).rotated(a + 1.9 + k * 0.10), 2.3, R.ROOD, 4.6, 0.0)
	d.ovaal(c.x, c.y, 1.7, 1.7, R.STRIK, 2.0, 0.0)
	var img := rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.5)
	if k % 2:                                                # tik, tak
		var s := 1.0 if k == 1 else -1.0
		for q: Array in [[20, -9, 24, -12], [21, 0, 26, 0], [20, 9, 24, 12]]:
			for j in 5:
				var p := c + Vector2(lerpf(q[0], q[2], j / 4.0) * s, lerpf(q[1], q[3], j / 4.0))
				img.set_pixelv(Vector2i(p), Color("#FFFDF6"))
				img.set_pixelv(Vector2i(p) + Vector2i(0, 1), Color("#B08E7E"))
	return snij(img)

static func vlok(k: int) -> Art.Plaat:
	var d := Doek.new(270, 360)
	var c: Vector2 = ZWEEF + Vector2([0, 2, 0, -2][k], [0, 1, 0, 1][k])
	var a: float = [0.0, 0.16, 0.0, -0.16][k]
	for i in 6:
		var r := Vector2(0, -1).rotated(a + i * TAU / 6.0)
		d.streep(c, c + r * 16.5, 2.6, R.SNEEUW, 0.0, 0.0)
		for q: Array in [[6.0, 5.4], [11.2, 4.6]]:
			for s: float in [-1.0, 1.0]: d.streep(c + r * q[0], c + r * q[0] + r.rotated(s * 0.96) * q[1], 1.9, R.SNEEUW, 0.0, 0.0)
	d.ovaal(c.x, c.y, 4.4, 4.4, R.SNEEUW, 0.0, 0.0)
	d.ovaal(c.x, c.y, 2.0, 2.0, R.SNEEUW, 3.0, 0.0)
	for i in 6:                                              # een glimmertje dat rondloopt
		var q := c + Vector2(0, -13.0).rotated(a + i * TAU / 6.0)
		if i % 4 != k: d.zet(floori(q.x), floori(q.y), R.SNEEUW, 2.4)
	var img := rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.62)
	return snij(img)

const KLOKJE := ["..y.y..", ".yyyyy.", "..rrr..", ".rwwwr.", "rwwkwwr", "rwwkkwr", "rwwwwwr", ".rwwwr.", "..rrr..", ".r...r."]
const VLOKJES := [["..w..", "w.w.w", ".www.", "wwwww", ".www.", "w.w.w", "..w.."], [".w.", "www", ".w."], ["ww", "ww"], ["w"]]

## Het sneeuwt, overal in de toren: kleine klokjes, of vlokken. Vier beeldjes die in elkaar overlopen.
static func dwarrel(k: int, klokjes: bool) -> Art.Plaat:
	var img := Image.create_empty(270, 420, false, Image.FORMAT_RGBA8)
	var i := 0
	const STAP := 9
	for kolom_ in (10 if klokjes else 22):
		var x0 := (kolom_ * 27 + 13 if klokjes else kolom_ * 12 + 8) + Ruis.heel(kolom_, 1, 9) % 7
		var y0 := Ruis.heel(kolom_, 2, 9) % 36
		for n in range(0, 11):
			i += 1
			var y := y0 + n * STAP * 4 + k * STAP
			if Ruis.punt(kolom_, n, 12) > (0.20 if klokjes else 0.52): continue
			var x := x0 + roundi(4.0 * sin((n * 4 + k) * 0.8 + kolom_))
			var op := y - 110
			if op > 284 + 30 * Ruis.punt(kolom_, n, 4): continue
			if klokjes:
				if Vector2(x - ZWEEF.x, op - ZWEEF.y).length() < 34.0 or op < 206 and absi(x - 168) < 30: continue
				var p := rand(_ruim(Teken.vel(KLOKJE, {"y": Color("#F9CD62"), "r": Color("#DC6359"), "w": Color("#FFF9EC"), "k": Color("#6C647B")}).img))
				img.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x - 4, y - 5))
			else:
				var p := Teken.vel(VLOKJES[[0, 1, 1, 2, 2, 3][Ruis.heel(kolom_, n, 6) % 6]], {"w": Color("#FFFFFF")}).img
				img.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x - 3, y - 3))
	return snij(img, 110)

static func _ruim(img: Image) -> Image:
	var uit := Image.create_empty(img.get_width() + 2, img.get_height() + 2, false, Image.FORMAT_RGBA8)
	img.convert(Image.FORMAT_RGBA8)
	uit.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ONE)
	return uit

## Sneeuw die door de deur naar binnen waait. 4 beeldjes.
static func waai(k: int) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for i in 34:
		var f := fposmod(Ruis.punt(i, 1, 3) + k / 4.0 / 3.0 * 1.0, 1.0)
		for n in 3:
			var g := fposmod(Ruis.punt(i, 1, 3) + (k + n * 4) / 12.0, 1.0)
			if n > 0 and Ruis.punt(i, n, 7) > 0.5: continue
			var x := lerpf(206.0, 96.0 + 50.0 * Ruis.punt(i, 2, 3), g)
			var y := lerpf(232.0 + 40.0 * Ruis.punt(i, 3, 3), 300.0 + 26.0 * Ruis.punt(i, 4, 3), pow(g, 1.3)) + 2.0 * sin(g * 9.0 + i)
			var c := Color("#FFFFFF") if g < 0.8 else Color(1, 1, 1, 0.6)
			img.set_pixel(int(x), int(y), c)
			if i % 3 == 0:
				img.set_pixel(int(x) + 1, int(y), c)
				img.set_pixel(int(x), int(y) + 1, c)
				img.set_pixel(int(x) + 1, int(y) + 1, c)
		f += 0.0
	return snij(img)

# ------------------------------------------------------------------ de bel en het touw

## Een zware balk dwars door de toren, waar de bel aan hangt. Vast.
static func balk(d: Doek) -> void:
	for x in range(0, d.b):
		var zak := 0
		for i in 15: d.zet(x, 2 + zak + i, R.HOUT, Toren.nerf(x, i, [0.6, 1.7, 2.0, 2.0, 2.1, 2.2, 2.2, 2.3, 2.4, 2.4, 2.5, 2.7, 3.0, 3.7, 5.2][i], 4))
	for x0: int in [M.TOUW - 17, M.TOUW + 12]:                            # twee ijzeren beugels
		for y in range(1, 18): for i in 5: d.zet(x0 + i, y, R.IJZER, [3.4, 1.8, 1.0, 1.0, 0.6][i] + (1.6 if y == 17 else 0.0) - (1.0 if y == 1 else 0.0))

static func _klokvorm(f: float) -> float:       ## halve breedte van de bel, f van boven (0) naar onder (1)
	if f < 0.16: return 6.0 + 7.0 * sqrt(f / 0.16)
	if f < 0.70: return 13.0 + 3.2 * (f - 0.16) / 0.54
	return 16.2 + 7.4 * pow((f - 0.70) / 0.30, 1.35)

## 0 hangt stil, 1 zwaait naar links, 2 naar rechts.
static func bel(k: int) -> Art.Plaat:
	var d := Doek.new(270, 360)
	var as_ := Vector2(M.TOUW, 15)
	var a: float = [0.0, 0.30, -0.30][k]
	var klepel := as_ + Vector2(0, 44).rotated(a * 1.9)
	d.streep(as_ + Vector2(0, 20).rotated(a), klepel, 2.4, R.IJZER, 3.6)
	d.ovaal(klepel.x, klepel.y, 4.2, 4.2, R.IJZER, 2.2, 2.0)
	for y in range(10, 66):
		for x in range(M.TOUW - 46, M.TOUW + 46):
			var q := (Vector2(x + 0.5, y + 0.5) - as_).rotated(-a)
			var f := (q.y - 2.0) / 39.0
			if f < 0.0 or f > 1.0:
				if f < 0.0 and f > -0.12 and absf(q.x) < 4.0: d.zet(x, y, R.IJZER, 2.6 - q.x * 0.3)
				continue
			var half := _klokvorm(f)
			if absf(q.x) > half: continue
			var u := q.x / half
			var t := 2.7 - u * 1.5 + 1.7 * maxf(0.0, -u - 0.45)
			if u > 0.28 and u < 0.48 and f > 0.1: t -= 1.5
			for b: float in [0.20, 0.64, 0.70, 0.93]: if absf(f - b) < 0.016: t += 1.5
			if f > 0.96: t += 1.8
			d.zet(x, y, R.BRONS, t)
	return snij(rand(d.klaar(func(_x: int, y: int) -> float: return clampf((34.0 - y) / 30.0, 0.0, 1.0))))

const TOUWEIND := 246

## Het touw van de bel. 0 hangt recht, 1 is naar beneden getrokken, 2 zwaait.
static func touw(k: int) -> Art.Plaat:
	var d := Doek.new()
	var lang: int = TOUWEIND + [0, 9, -6][k]
	var uit: float = [0.0, 1.0, 6.0][k]
	var x0 := M.TOUW - 9.0
	for y in range(17, lang):
		var t := (y - 17.0) / (lang - 17.0)
		var x := x0 + uit * t * t + sin(t * 6.0 + k) * 0.6
		for i in range(-2, 2):
			var p := posmod(y + i, 5)
			d.zet(roundi(x) + i, y, R.TOUW, (4.6 if i == -2 else (1.8 if p in [0, 1] else (-0.2 if p == 3 else 0.6)) + (0.9 if i == -1 else 0.0)))
		d.zet(roundi(x) + 2, y, R.TOUW, 4.8)
	var m := Vector2(x0 + uit, lang + 2)
	d.ovaal(m.x, m.y, 5.0, 4.8, R.TOUW, func(x: int, y: int) -> float: return 2.0 if posmod(x + y, 5) == 0 else (0.4 if posmod(x + y, 5) < 3 else 1.1), 2.6)
	for i in 9:
		for j in range(5, 17 - absi(i - 4) / 2): if (i + j / 5) % 2 == 0 or j < 8: d.zet(roundi(m.x) - 4 + i + (j / 8) * signi(i - 4), roundi(m.y) + j, R.TOUW, 0.6 if i % 2 else 2.0)
	return snij(d.klaar(func(_x: int, y: int) -> float: return clampf((70.0 - y) / 60.0, 0.0, 1.6)))

# ------------------------------------------------------------------ op de vloer

## Een stormlantaarn. 0 en 1: het vlammetje beweegt; 2: even fel.
static func lantaarn(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := Vector2(M.LAMP.x, M.LAMP.y)
	d.ovaal(c.x, c.y - 22.0, 6.2, 8.0, R.IJZER, 2.4, 0.0)                    # het hengsel
	for y in range(int(c.y) - 32, int(c.y) - 18): for x in range(int(c.x) - 5, int(c.x) + 5): if Vector2((x + 0.5 - c.x) / 4.8, (y + 0.5 - c.y + 22.0) / 6.6).length() < 1.0: d._rij[(y + d.oy) * d.b + x] = Doek.LEEG
	d.blok(int(c.x) - 8, int(c.y) - 3, int(c.x) + 8, int(c.y) + 1, R.IJZER, func(x: int, y: int) -> float: return [1.4, 2.6, 3.0, 4.6][y - int(c.y) + 3] + (1.0 if x < c.x - 5.0 else 0.0))
	for y in range(int(c.y) - 19, int(c.y) - 3):
		var half := 6.0 if absf(y - c.y + 11.0) < 6.0 else 5.0
		for x in range(int(c.x - half), int(c.x + half)):
			var v := Vector2((x + 0.5 - c.x) / [3.0, 2.6, 3.6][k], (y + 0.5 - c.y + 9.0 + [0.0, 0.6, 0.4][k]) / [5.0, 5.6, 6.6][k])
			d.kleur(x, y, R.VLAM[0 if v.length() < 0.55 else (1 if v.length() < 1.0 else 2)])
			if x in [int(c.x - half), int(c.x + half) - 1]: d.zet(x, y, R.IJZER, 2.8)
	_vlak(d, [c + Vector2(-8, -18), c + Vector2(8, -18), c + Vector2(4, -24), c + Vector2(-4, -24)], R.IJZER, 1.8)
	return snij(rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.5))

## Een slee tegen de muur, met sneeuw aan de ijzers. 1: hij wiebelt.
static func slee(k: int) -> Art.Plaat:
	var d := Doek.new()
	var v := Vector2(146, 283)
	var a: float = [0.06, -0.02][k]
	var om := func(x: float, y: float) -> Vector2: return v + Vector2(x, y).rotated(a)
	for s: float in [-1.0, 1.0]:
		var l := [om.call(s * 9.0, 0.0), om.call(s * 9.0, -33.0), om.call(s * 7.6, -38.0), om.call(s * 4.0, -39.5)]
		for i in 3: d.streep(l[i], l[i + 1], 2.8, R.ROOD, 2.6 if s > 0.0 else 3.4)
		d.streep(l[0], om.call(s * 9.0, -7.0), 3.0, R.SNEEUW, 0.0, 1.2)
	d.streep(om.call(-4.0, -39.5), om.call(4.0, -39.5), 2.4, R.HOUT, 2.0)
	for x: float in [-5.2, 0.0, 5.2]: d.streep(om.call(x, -4.0), om.call(x, -33.0), 4.0, R.HOUT, func(px: int, py: int) -> float: return Toren.nerf(py, px, 1.3, 3), 2.2)
	for y: float in [-9.0, -26.0]: d.streep(om.call(-8.0, y), om.call(8.0, y), 2.6, R.HOUT, 3.0)
	return snij(rand(d.klaar(func(_x: int, _y: int) -> float: return 0.4), 0.55))

const MUIS := {"n": Color("#6B5560"), "b": Color("#DCC9C2"), "d": Color("#BBA49F"), "p": Color("#F3A9BA"), "k": Color("#4A3F47"), "r": Color("#DC6359"), "R": Color("#9F4049"), "w": Color("#FFF9EC")}

## Een muis met een sjaal om komt kijken. 0 niets, 1 half, 2 helemaal, 3 rilt.
static func muis(k: int) -> Art.Plaat:
	var rij := [".nnn...nnn.", "nbpbn.nbpbn", "nbppnnnppbn", ".nbbbbbbbn.", ".nbkbbbkbn.", ".nbbbpbbbn.", "..nbbbbbn..", "..rrrrrrr..", ".nrRrwrRrn.", ".nbbrrbbbn.", "..nnrrnnn.."]
	var v := roundi(Toren.plint(104))
	var img := Teken.vel(rij.slice(0, 11 if k > 1 else 6), MUIS).img
	return Art.Plaat.new(img, 104 - 5 + (1 if k == 3 else 0), v - img.get_height() + (2 if k > 1 else 0))

const VOGEL := {"n": Color("#6A4A42"), "b": Color("#B58A6E"), "B": Color("#91695A"), "o": Color("#F59A5E"), "O": Color("#DC7B49"), "w": Color("#FFF8EA"), "W": Color("#E3D3C8"), "k": Color("#3F3340"), "s": Color("#E0A04A")}

## Een roodborstje op de vensterbank. 0 zit, 1 kijkt om, 2 zet zich op, 3 fluit.
static func vogel(k: int) -> Art.Plaat:
	var rij: Array = [
		["....nnnnn.......", "...nbbbbbn......", "..nboobbbbn.....", ".snokoobbbn.....", "ssnoooobbbbn....", "..noooooBBBBn...", "..nooooobBBBBnn.", "...noooowbBBBBBn", "...nwwwwwwbBBnn.", "....nwwwwwwnn...", ".....nnsnsn.....", ".......s.s......"],
		["......nnnnn.....", ".....nbbbbbn....", "....nbbbboobn...", "....nbbbookons..", "...nbbbboooonss.", "..nBBBBooooon...", "nnBBBBbooooon...", "nBBBBBbwoooon...", ".nnBBbwwwwwn....", "...nnwwwwwn.....", ".....nsnsnn.....", "......s.s......."],
		["....nnnnn.......", "...nbbbbbnn.....", ".snokoobbbbn....", "ssnoooobbbbbn...", ".noooooobbBBBn..", ".nooooooobBBBBn.", ".nooooooowbBBBBn", ".nowwwwwwwbBBBBn", "..nwwwwwwwwBBnn.", "...nwwwwwwwnn...", "....nnsnnsnn....", "......s..s......"],
		["....nnnnn.......", "s..nbbbbbn......", ".snboobbbbn.....", "..nokoobbbn.....", ".snoooobbbbn....", "s.noooooBBBBn...", "..nooooobBBBBnn.", "...noooowbBBBBBn", "...nwwwwwwbBBnn.", "....nwwwwwwnn...", ".....nnsnsn.....", ".......s.s......"],
		["........nnn.....", ".......nBBBn....", "...nnn.nBBBBn...", "..nbbbnnBBBBn...", ".nbkobbbbBBnnnn.", "ssnooobbbbbbBBBn", "..nooowwwwbbnnn.", "...nnwwwwnn.....", ".....nnnn......."],
		["...nnn..........", "..nbbbnnnnn.....", ".nbkobbbbbbnnnn.", "ssnooobbbBBBBBBn", "..nooowwBBBBnnn.", "...nnwnBBBBn....", ".....nnBBBn.....", "......nBBn......", ".......nn......."]][k]
	var v := M.proj(M.RAAM.a, M.R + 4.0, M.RAAM.y)
	return Art.Plaat.new(Teken.vel(rij, VOGEL).img, roundi(v.x) - 6, roundi(v.y) - 13)

## De sneeuw die aan zijn poten bleef hangen: een spoor van de deur naar de trap. Een kussen en vier tenen, zo groot als een egel.
static func sporen() -> Art.Plaat:
	var d := Doek.new()
	for q: Array in [[168, 314, 0.94, 2.0], [134, 330, 1.04, -1.0], [98, 318, 1.0, 1.0], [62, 334, 1.1, -1.0]]:
		var c := Vector2(q[0], q[1])
		var m: float = q[2]
		for v: Array in [[3.0, 0.0, 7.4, 5.0], [-7.5, -5.6, 3.3, 1.9], [-10.8, -2.1, 3.5, 2.0], [-11.0, 1.9, 3.5, 2.0], [-8.0, 5.6, 3.3, 1.9]]:
			d.ovaal(c.x + v[0] * m, c.y + v[1] * m + 0.5, v[2] * m, v[3] * m, R.SNEEUW, func(x: int, y: int) -> float: return 0.2 + (0.9 if Ruis.punt(x, y, 5) > 0.84 else 0.0), 2.6)
	return snij(d.klaar(func(x: int, y: int) -> float: return 0.5 if Toren.lamp(x, y) < 0.6 else 0.0))
