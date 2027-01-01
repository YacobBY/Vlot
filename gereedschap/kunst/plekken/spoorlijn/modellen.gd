# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/spoorlijn/trein.gd"
## Het stationnetje, het sein, het klokje, het bankje, de rails, en het spook dat daar languit onder de trein ligt. (De trein zelf: trein.gd.)
const Penseel := preload("res://tas/penseel.gd")

const HOUT: Array = Palet.HOUT
const OOG := Color("#4A3F47")
const LEVEND := ["spook_", "stoom", "trein_", "rijdt"]

static func tabel() -> Dictionary:
	return {"trein_": trein, "rijdt": rijdt, "wagon_": wagon, "wagonrijdt_": wagonrijdt, "stoom": stoom, "rookring_": rookring, "station": station, "klokje_": klokje, "sein_": sein, "bank_": bank, "lantaarn_": lantaarn,
		"spoor_": rails, "spook_": spook, "smelt_": smelt, "sjaal": sjaal, "koffer_": koffer, "kist_": kist, "zak_": zak, "slagboom_": slagboom, "struikje": struikje, "bloesem": Lente.bloesem, "verre_molen": Lente.molen, "waait": waait, "niets": niets, "bosje": Lente.bosje}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Lente.leeg(1, 1), 0, 0)
static func waait(p := {}) -> Art.Plaat: return Lente.waait(int(p.get("beeld", 0)), 4, p["sporen"], p.get("lang", 40), Vector2(7.0, 2.2), p.get("zaad", 1))

# ------------------------------------------------------------------ de rails, of het spook

const VOOR := 78                 ## zo ver loopt het naar linksvoor door vanaf het voetpunt (langs z)
const ACHTER := 78

## Gewone rails: bielzen en twee spijlen die glimmen, op de pixel precies. Het grind eronder ligt in de achtergrond.
static func rails(_p := {}) -> Art.Plaat:
	var b := (VOOR + ACHTER) * 2 + 44
	var h := VOOR + ACHTER + 26
	var img := Lente.leeg(b, h)
	var dx := -VOOR * 2 - 22
	var dy := -ACHTER - 12
	for y in h:
		for x in b:
			var px := x + dx
			var py := y + dy
			var o := (py + px / 2.0) / 2.0
			var l := (py - px / 2.0) / 2.0
			if l < -ACHTER or l > VOOR: continue
			var k = null
			# de rails liggen een pixel hoger dan de bielzen
			var o2 := (py + 2 + px / 2.0) / 2.0
			for r in [-5.6, 5.6]:
				if absf(o2 - r) < 0.55: k = Palet.STEEN[0]
				elif k == null and o2 - r >= 0.55 and o2 - r < 1.5: k = Palet.STEEN[5]
			if k == null and absf(o) <= 9.4:
				var w := fposmod(l, 9.0)
				if w < 4.4: k = HOUT[5] if w > 3.6 or o > 8.6 else (HOUT[3] if Ruis.punt(floori(l / 9.0), 1, 5) > 0.4 else HOUT[3].lerp(HOUT[4], 0.5))
				elif w < 5.2: k = Palet.ROTS[3]
			if k != null: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, dx, dy)

const KOP := Vector2(-101, 38)   ## hier ligt zijn hoofd, in pixels vanaf het voetpunt
const LAKEN := [Color("#FFFFFF"), Color("#F3F6FC"), Color("#E1E7F4"), Color("#C9D2E8"), Color("#ACB7D6")]

## Het spook: lang, wit en languit op zijn buik, precies waar de rails horen. Onder het laken bobbelen de bielzen. 0 kijkt vriendelijk en een beetje verlegen, 1 "au!", 2 ligt weer lekker, 3 zucht.
static func spook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	const B := 288
	const H := 184
	var t := Penseel.new(B, H)
	t.schuif = Vector2(143, 104)
	var deel: String = p.get("deel", "")                       # alleen "lijf" of alleen "kop": voor smelt()
	# het lijf: een lang laken over de baan, met een golvende zoom aan onze kant
	for px in range(-142, 145):
		if deel == "kop": break
		var rand := -999
		for py in range(-104, 80):
			var o := (py + 7 + px / 2.0) / 2.0
			var l := (py + 7 - px / 2.0) / 2.0
			if l < -ACHTER or l > 52.0: continue
			var w := 9.4 + 1.1 * sin(l * 0.34) + 0.6 * sin(l * 0.81 + 1.0)
			if absf(o) > w: continue
			rand = py
			var f := fposmod(l, 9.0)
			var c: Color = LAKEN[0]
			if f > 5.0: c = LAKEN[1] if f < 7.2 else LAKEN[2]
			if absf(absf(o) - 5.8) < 0.7: c = LAKEN[2] if f > 5.0 else LAKEN[1]
			if o < -w + 1.8: c = LAKEN[2]
			elif o > w - 1.2: c = LAKEN[0]
			t._stip(px, py, c)
		if rand < -900: continue
		var zoom := 8 + roundi(2.2 * sin(px * 0.42) + 1.2 * sin(px * 0.19))
		for j in range(1, zoom + 1):
			var pl := posmod(px + j / 3, 13)
			t._stip(px, rand + j, LAKEN[3] if j == zoom or pl in [0, 1] else (LAKEN[2] if pl in [2, 3, 12] else LAKEN[1]))
	if deel == "lijf": return Art.Plaat.new(t.klaar(false), -143, -104)
	# de armen en het hoofd: een laken met een puntje bovenop en een golvende zoom
	var m := KOP
	t.ov(m.x + 35, m.y + 8, 12, 7.5, LAKEN, {"toon": 1, "hoek": -32.0})
	t.ov(m.x + 37, m.y + 5, 7, 3.8, LAKEN, {"toon": 0, "lijn": false, "glad": true, "hoek": -32.0})
	t.ov(m.x - 31, m.y + 12, 9, 7, LAKEN, {"toon": 1, "hoek": 24.0})
	t.vh([[m.x - 9, m.y - 31], [m.x - 15, m.y - 39], [m.x - 14, m.y - 43], [m.x - 5, m.y - 41], [m.x + 6, m.y - 34]], LAKEN, {"toon": 1})
	var vorm: Array = []
	for i in 25:
		var g := PI + PI * i / 24.0
		vorm.append([m.x + cos(g) * 28.0, m.y - 5 + sin(g) * 31.0])
	vorm.append([m.x + 31, m.y + 17])
	for i in 13: vorm.append([m.x + 31 - i * 62.0 / 12.0, m.y + 21.5 + 3.6 * cos(i * PI / 2.0 * 1.34)])
	vorm.append([m.x - 31, m.y + 17])
	t.vh(vorm, LAKEN, {"toon": 2})
	t.ov(m.x + 2, m.y - 5, 26, 28, LAKEN, {"toon": 1, "lijn": false, "glad": true, "op": true})
	t.ov(m.x + 5, m.y - 9, 21, 22, LAKEN, {"toon": 0, "lijn": false, "glad": true, "op": true})
	# plooien naar de zoom
	for x in [-20, -7, 7, 20]: t.st([[m.x + x, m.y + 15], [m.x + x * 1.1, m.y + 23]], 1.6, LAKEN, {"toon": 3, "lijn": false, "glad": true, "op": true})
	# het gezicht
	var zwart := [Color("#5A5470"), Color("#474260"), Color("#3A3650")]
	var roze := [Color("#FFD3DC"), Color("#FBBFCD"), Color("#EFA3B6")]
	for x in [-16.0, 15.0]: t.ov(m.x + x, m.y + 4, 5.4, 3.8, roze, {"toon": 0, "lijn": false, "glad": true})
	match k:
		0, 3:
			for x in [-10.0, 9.0]:
				t.ov(m.x + x, m.y - 6, 4.8, 7.6, zwart, {"toon": 1, "lijn": false, "glad": true})
				t.ov(m.x + x + 1.8, m.y - 9.5, 1.8, 2.4, [Color.WHITE, Color.WHITE], {"toon": 0, "lijn": false, "glad": true})
				t.ov(m.x + x - 1.6, m.y - 1.8, 1.1, 1.3, [Color("#B9C2E0"), Color("#B9C2E0")], {"toon": 0, "lijn": false, "glad": true})
			t.st([[m.x - 17, m.y - 15], [m.x - 9, m.y - 19]], 1.9, zwart, {"toon": 0, "lijn": false, "glad": true})
			t.st([[m.x + 8, m.y - 19], [m.x + 16, m.y - 15]], 1.9, zwart, {"toon": 0, "lijn": false, "glad": true})
			if k == 0: t.slinger([[m.x - 6, m.y + 5], [m.x - 3.6, m.y + 8], [m.x - 0.5, m.y + 9], [m.x + 2.6, m.y + 8], [m.x + 5, m.y + 5]], 2.0, zwart, {"toon": 1, "lijn": false, "glad": true})
			else: t.slinger([[m.x - 6, m.y + 8], [m.x - 3.4, m.y + 6], [m.x - 0.6, m.y + 8], [m.x + 2.2, m.y + 6], [m.x + 5, m.y + 8]], 1.8, zwart, {"toon": 1, "lijn": false, "glad": true})
		1:
			for s in [-1.0, 1.0]: t.st([[m.x - 0.5 + s * 14, m.y - 10], [m.x - 0.5 + s * 6, m.y - 5], [m.x - 0.5 + s * 14, m.y]], 2.3, zwart, {"toon": 1, "lijn": false, "glad": true})
			t.ov(m.x - 0.5, m.y + 8, 6.2, 6.4, zwart, {"toon": 2, "lijn": false, "glad": true})
			t.ov(m.x - 0.5, m.y + 11.4, 4.0, 2.4, [ROOD[1], ROOD[1]], {"toon": 0, "lijn": false, "glad": true})
		2:
			for x in [-9.0, 8.0]: t.slinger([[m.x + x - 4.5, m.y - 3], [m.x + x, m.y - 9], [m.x + x + 4.5, m.y - 3]], 2.3, zwart, {"toon": 1, "lijn": false, "glad": true})
			t.slinger([[m.x - 8, m.y + 4], [m.x - 4.5, m.y + 8.4], [m.x - 0.5, m.y + 9.6], [m.x + 3.5, m.y + 8.4], [m.x + 7, m.y + 4]], 2.2, zwart, {"toon": 1, "lijn": false, "glad": true})
	# een pleister op zijn voorhoofd
	var pl := [Color("#FCE6CC"), Color("#F4CFA6"), Color("#DDB188")]
	t.st([[m.x - 19, m.y - 21], [m.x - 6, m.y - 29]], 6.4, pl, {"toon": 1})
	t.st([[m.x - 14.2, m.y - 24], [m.x - 10.8, m.y - 26]], 4.6, pl, {"toon": 0, "lijn": false, "glad": true})
	t.stip([[roundi(m.x - 18), roundi(m.y - 21)], [roundi(m.x - 17), roundi(m.y - 23)], [roundi(m.x - 8), roundi(m.y - 27)], [roundi(m.x - 7), roundi(m.y - 29)]], pl[2])
	var img := t.klaar(false)
	# de omlijning is hier zachter dan om de rest: hij is van laken
	var uit: Image = img.duplicate()
	for y in H:
		for x in B:
			if img.get_pixel(x, y).a > 0.0: continue
			for q in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
				var a: int = x + q[0]
				var c: int = y + q[1]
				if a >= 0 and c >= 0 and a < B and c < H and img.get_pixel(a, c).a > 0.0:
					uit.set_pixel(x, y, Color("#8D94BC"))
					break
	return Art.Plaat.new(uit, -143, -104)

## "Aaah. Dag.": het spook wordt weer een spoor. 0 en 1: het laken wordt smal en zijn hoofd zakt in, 2: er blinkt nog wat wit op de rails, die er dan al liggen.
static func smelt(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var lijf := spook({"beeld": 2, "deel": "lijf"})
	var kop := spook({"beeld": 2, "deel": "kop"})
	var baan := rails()
	var uit := Lente.leeg(288, 184)
	uit.blend_rect(baan.img, Rect2i(Vector2i.ZERO, baan.img.get_size()), Vector2i(baan.dx + 143, baan.dy + 104))
	var breed: float = [7.6, 4.4, 0.0][k]
	var voet := KOP.y + 22.0
	var hoog: float = [0.66, 0.36, 0.14][k]
	for y in 184:
		for x in 288:
			var px := x - 143
			var py := y - 104
			var o := (py + 7 + px / 2.0) / 2.0
			var l := (py + 7 - px / 2.0) / 2.0
			var c := lijf.img.get_pixel(x, y)
			if k < 2:
				var w := breed + 0.9 * sin(l * 0.34) + 0.5 * sin(l * 0.81 + 1.0)
				if c.a > 0.0 and absf(o) < w: uit.set_pixel(x, y, c if absf(o) < w - 0.7 else LAKEN[3])
			elif l > -ACHTER and l < 54.0 and absf(absf((py + 2 + px / 2.0) / 2.0) - 5.6) < 0.8 and Ruis.punt(floori(l / 4.0), 3, 7) < 0.72: uit.set_pixel(x, y, LAKEN[0])
			# zijn hoofd zakt in, naar de zoom toe
			var van := roundi(voet - (voet - py) / hoog) + 104 if py < voet else y
			if van < 0 or van >= 184: continue
			var q := kop.img.get_pixel(x, van)
			if q.a > 0.0: uit.set_pixel(x, y, q)
	return Art.Plaat.new(uit, -143, -104)

# ------------------------------------------------------------------ het station

const SL := 15                   ## de halve lengte langs het perron
const SD := 19                   ## hoe diep het is
const SH := 24                   ## de hoogte van de muur

static func _wand(a: int, y: int) -> Color:
	if y < 5: return Palet.BAKSTEEN[2] if posmod(a + (y / 2) * 3, 6) == 0 else Palet.BAKSTEEN[1]
	if y == 5: return WIT[0]
	return Palet.PLEISTER[0] if Ruis.vlek(a + 40.0, y, 8.0, 3) > 0.34 else Palet.PLEISTER[1]

static func _pan(a: int, j: int) -> Color:
	if j % 3 == 0: return Palet.DAKPAN[3]
	var q := posmod(a + (2 if (j / 3) % 2 else 0), 5)
	return Palet.DAKPAN[2] if q == 0 else (Palet.DAKPAN[0] if Ruis.punt(floori((a + 2.0 * (j / 3 % 2)) / 5.0), j / 3, 6) < 0.25 else Palet.DAKPAN[1])

## Wit met een rood dak, zoals de huisjes van het dorp. De voorkant is x = 0, langs het perron; in de punt boven de deur hangt het klokje (een los ding).
static func station(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	for y in SH:
		for z in range(-SL, SL + 1): v.append({"x": 0, "y": y, "z": z, "k": _wand(z, y)})
		for x in range(-SD, 0): v.append({"x": x, "y": y, "z": SL, "k": _wand(x, y)})
	for z in [-SL, SL - 1]: Vorm.bx(v, 1, 5, z, 1, SH - 6, 2, WIT[0])
	# het grote dak, met de nok langs het perron
	for j in 13:
		for x in range(-SD + j, 1 - j): v.append({"x": x, "y": SH + j - 1, "z": SL, "k": Palet.PLEISTER[1]})
		for z in range(-SL - 3, SL + 4):
			for s in 2:
				var c: Color = WIT[0] if z > SL + 2 else _pan(z, j)
				v.append({"x": 4 - j - s, "y": SH - 2 + j, "z": z, "k": c})
				v.append({"x": -SD - 4 + j + s, "y": SH - 2 + j, "z": z, "k": c})
	Vorm.bx(v, -SD / 2 - 2, SH + 11, -SL - 3, 4, 1, SL * 2 + 6, Palet.DAKPAN[3])
	# de punt boven de deur
	for z in range(-10, 11):
		for y in range(SH - 2, SH + 13 - absi(z)): v.append({"x": 2, "y": y, "z": z, "k": Palet.PLEISTER[0] if y > SH - 1 else WIT[0]})
		for x in range(-9, 5):
			var c: Color = WIT[0] if x == 4 else _pan(x, absi(z))
			for s in 2: v.append({"x": x, "y": SH + 13 - absi(z) - s, "z": z, "k": c})
	# deur, ramen met luikjes en bloembakken
	var ruit: Color = Palet.LICHT if nacht else BLAUW[1]
	for z in range(-5, 6):
		for y in range(0, 20):
			var boog := 14.0 + sqrt(maxf(0.0, 25.0 - z * z)) * 1.1
			if y > boog: continue
			var rand := absi(z) > 3 or y > boog - 1.5
			v.append({"x": 1, "y": y, "z": z, "k": WIT[0] if rand else ((ruit if (z + y) % 5 > 1 or nacht else BLAUW[0]) if y > 9 and z != 0 else (TEAL[2] if z == 0 or y in [1, 9] else TEAL[1]))})
	Vorm.bx(v, 2, 8, -2, 1, 1, 1, GEEL[1])
	Vorm.bx(v, 1, 0, -6, 3, 1, 13, Palet.STEEN[1])
	for m in [-11, 11]:
		for z in range(-4, 5):
			for y in range(8, 20):
				var luik := absi(z) > 2
				var c: Color = (TEAL[1] if y % 2 else TEAL[0]) if luik else WIT[0]
				if not luik and absi(z) < 2 and y > 8 and y < 19 and y != 14: c = Palet.LICHT if nacht else (BLAUW[0] if (z + y) % 5 < 2 else BLAUW[1])
				v.append({"x": 1, "y": y, "z": m + z, "k": c})
		Vorm.bx(v, 1, 5, m - 4, 3, 3, 9, HOUT[3])
		for i in 5:
			Vorm.bx(v, 2, 8, m - 4 + i * 2, 2, 1, 1, Palet.GRAS[4])
			Vorm.bx(v, 2, 9, m - 4 + i * 2, 2, 2, 1 + i % 2, [Palet.ROZE[2], Palet.GEEL[2], Palet.ROZE[1]][i % 3])
	# een raam aan de zijkant
	for x in range(-13, -6):
		for y in range(9, 19): v.append({"x": x, "y": y, "z": SL + 1, "k": WIT[0] if x in [-13, -10, -7] or y in [9, 14, 18] else ruit})
	# de schoorsteen
	Vorm.bx(v, -15, SH + 4, 5, 5, 15, 5, Palet.BAKSTEEN[1])
	for y in [SH + 8, SH + 12, SH + 16]: Vorm.verf(v, -15, -10, y, y, 5, 10, Palet.BAKSTEEN[2])
	Vorm.bx(v, -16, SH + 19, 4, 7, 2, 7, WIT[1])
	return v

## Een rond klokje, recht op de zonkant. 0 staat op drie uur, 1 tot 3 de wijzers gaan rond.
static func klokje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var groot: float = [0.0, 60.0, 160.0, 250.0][k]
	var klein: float = [90.0, 120.0, 200.0, 310.0][k]
	var n := 13
	var hoog := 19
	var img := Lente.leeg(n * 2 + 1, hoog * 2 + 1)
	var wijs := func(q: Vector2, graden: float, lang: float, dik: float) -> bool:
		var d := Vector2(-sin(deg_to_rad(graden)), cos(deg_to_rad(graden)))
		return q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2.ZERO, d * lang)) < dik
	for py in range(-hoog, hoog + 1):
		for px in range(-n, n + 1):
			var z := -px / 2.0
			var q := Vector2(z, (z - py) / 2.0)
			var l := q.length()
			if l > 5.9: continue
			var c: Color = Palet.LICHT
			if l > 5.3: c = TEAL[4]
			elif l > 4.5: c = TEAL[1]
			elif wijs.call(q, groot, 3.5, 0.42) or wijs.call(q, klein, 2.3, 0.55): c = DONKER
			elif l > 3.5:
				var a := fposmod(rad_to_deg(atan2(-q.x, q.y)), 90.0)
				if minf(a, 90.0 - a) < 8.0: c = ROOD[2]
			if l < 0.6: c = ROOD[2]
			img.set_pixel(px + n, py + hoog, c)
	return Art.Plaat.new(img, -n, -hoog)

## Een sein met een arm en twee lampen. rood: de arm staat dwars. groen: de arm wijst omhoog.
static func sein(p := {}) -> Art.Plaat:
	var groen: bool = p.get("groen", false)
	var v: Array = []
	Vorm.bx(v, -2, 0, -2, 5, 2, 5, Palet.STEEN[3])
	for y in range(2, 40): Vorm.bx(v, 0, y, 0, 2, 1, 2, WIT[0] if posmod(y / 6, 2) else TEAL[3])
	Vorm.bx(v, -1, 40, -1, 4, 1, 4, TEAL[4])
	Vorm.ell(v, 0.5, 42, 0.5, 1.6, 1.6, 1.6, GEEL[1])
	# het kastje met de lampen
	Vorm.bx(v, 1, 20, -2, 2, 13, 6, TEAL[4])
	for q in [[27, not groen, ROOD[2], Color("#7A4650")], [21, groen, Color("#6CCB8A"), Color("#3F6A5C")]]:
		for z in range(-1, 3): for y in range(0, 4): if not (z in [-1, 2] and y in [0, 3]): v.append({"x": 3, "y": q[0] + y, "z": z, "k": q[2] if q[1] else q[3]})
	var uit := Art.bak(v)
	# de arm: rood met een witte streep, recht op de zonkant
	var g := deg_to_rad(0.0 if not groen else 48.0)
	var b := 44
	var h := 70
	var img := Lente.leeg(b * 2 + 1, h * 2 + 1)
	for py in range(-h, h + 1):
		for px in range(-b, b + 1):
			var q := Vector2(-px / 2.0, (-px / 2.0 - py) / 2.0).rotated(-g)
			var l := q.x
			if l < -2.0 or l > 15.0 or absf(q.y) > 1.9 + (0.5 if l > 12.5 else 0.0): continue
			var rand := absf(q.y) > 1.5 or l < -1.5 or l > 14.5
			img.set_pixel(px + b, py + h, ROOD[4] if rand else (WIT[0] if l > 9.6 and l < 11.6 else (GEEL[1] if l < 1.0 and absf(q.y) < 0.9 else ROOD[2])))
	return Lente.stapel([[uit, 0, 0], [Art.Plaat.new(img, -b, -h), 4, -70]])

## Het bankje op het perron, met de rug naar het station. Langs z.
static func bank(_p := {}) -> Array:
	var v: Array = []
	for z in [-10, 9]:
		Vorm.bx(v, 0, 0, z, 2, 7, 2, TEAL[3])
		Vorm.bx(v, 5, 0, z, 2, 7, 2, TEAL[3])
		Vorm.bx(v, 1, 7, z, 1, 9, 2, HOUT[3])
	for x in [0, 2, 4, 6]: Vorm.bx(v, x, 7, -12, 2, 1, 25, HOUT[1] if x % 4 else HOUT[2])
	for y in [10, 14]: Vorm.bx(v, 2, y, -12, 1, 3, 25, HOUT[1])
	return v

static func lantaarn(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -2, 0, -2, 5, 2, 5, TEAL[4])
	Vorm.bx(v, 0, 2, 0, 1, 27, 1, TEAL[3])
	Vorm.bx(v, -2, 29, -2, 5, 1, 5, TEAL[4])
	Vorm.bx(v, -1, 30, -1, 3, 5, 3, Palet.LICHT)
	for q in [[-2, -2], [2, -2], [-2, 2]]: Vorm.bx(v, q[0], 30, q[1], 1, 5, 1, TEAL[3])
	Vorm.bx(v, -2, 35, -2, 5, 1, 5, TEAL[4])
	Vorm.bx(v, -1, 36, -1, 3, 1, 3, TEAL[3])
	return v

## Het eind van een veel te lange sjaal, die uit de wagon hangt. 1: hij wappert.
static func sjaal(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl := {"b": Color("#6CAFD5"), "B": Color("#5B90C2"), "w": Color("#F1F9FD"), "W": Color("#C4C6DF"), "r": Color("#3F657C")}
	return Teken.vel([
		".rrrr...", "rbbbBr..", "rwwwWr..", "rwwwWr..", ".rbbBr..", ".rbbBr..", ".rwwWr..", ".rwwWr..", ".rbbBr..", ".rbbBr..", "..rwwWr.", "..rwwWr.", "..rbbBr.", "..rbbBr.", "..r.r.r."] if k == 0 else [
		".rrrr....", "rbbbBr...", "rwwwWr...", ".rwwWr...", ".rbbBr...", "..rbbBr..", "..rwwWr..", "...rwwWr.", "...rbbBr.", "....rbbBr", "....rwwWr", "...rwwWr.", "...rbbBr.", "....rrr.."], kl, -3, 0)

## Een klein koffertje. 0 dicht, 1 kier met oogjes, 2 open: er zit een kikker in.
static func koffer(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var r: Array = Palet.ROZE
	Vorm.bx(v, -3, 0, -4, 6, 4, 9, r[3])
	for z in [-3, 3]: Vorm.bx(v, 3, 0, z, 1, 4, 1, GEEL[3])
	if k < 2:
		var op: int = [4, 6][k]
		if k == 1:
			Vorm.bx(v, -2, 4, -3, 5, 2, 7, Palet.GROT[5])
			for z in [-2, 1]: Vorm.bx(v, 2, 4, z, 1, 2, 1, WIT[0])
		Vorm.bx(v, -3, op, -4, 6, 3, 9, r[2])
		for z in [-3, 3]: Vorm.bx(v, -3, op, z, 7, 3, 1, GEEL[2])
		Vorm.bx(v, 0, op + 3, -1, 1, 1, 3, r[4])
		return Art.bak(v)
	Vorm.bx(v, -2, 3, -3, 5, 1, 7, Palet.GROT[4])
	Vorm.bx(v, -4, 4, -4, 2, 7, 9, r[2])
	Vorm.bx(v, -2, 5, -3, 1, 5, 7, r[1])
	var kikker := Teken.vel(["...rrr...rrr....", "..rgwwr.rgwwr...", "..rgwkr.rgwkr...", "..rgkkrrrgkkr...", ".rgggggggggggr..", "rgghhhhhhhhhggr.", "rggppghhhgppggr.", "rgrhhhhhhhhhrgr.", ".rgrrhhhhhrrgr..", ".rgghrrrrrhggr..", "..rgghhhhhggr...", "..rGggggggGr....", ".rggrGGGGrggr..."], {"r": Color("#4E7A56"), "g": Palet.GRAS[3], "G": Palet.GRAS[4], "h": Palet.GRAS[1], "w": Color("#FFFFFF"), "k": OOG, "p": Color("#F3B7B0")}, -6, -20)
	var rand: Array = []
	Vorm.bx(rand, 2, 0, -4, 1, 4, 9, r[3])
	for z in [-3, 3]: Vorm.bx(rand, 3, 0, z, 1, 4, 1, GEEL[3])
	return Lente.stapel([[Art.bak(v), 0, 0], [kikker, 0, 0], [Art.bak(rand), 0, 0]])

# ------------------------------------------------------------------ in de laatste wagon, en bij de overweg

const KISTHOUT := [Color("#E3A978"), Color("#CF8F62"), Color("#B6764F"), Color("#975C42"), Color("#784637")]

## Een houten kist met ijzeren banden, de voorkant naar +x. 0 dicht, 1 open: er ligt alleen een heel klein mutsje in, 2 het deksel klappert, 3 open en leeg. groot (true): zoals hij bij de molen op de grond staat.
static func kist(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var g: bool = p.get("groot", false)
	var hx: int = 4 if g else 2
	var hz: int = 6 if g else 3
	var h: int = 7 if g else 5
	var v: Array = []
	for x in range(-hx, hx + 1):
		for z in range(-hz, hz + 1):
			for y in h:
				var rand := x in [-hx, hx] or z in [-hz, hz]
				if not rand and y > 0: continue
				var c: Color = KISTHOUT[3] if y == (h / 2) or y == 0 else KISTHOUT[2]
				if absi(z) == hz - 1 and x == hx: c = Palet.STEEN[4]
				if not rand: c = Palet.GROT[5]
				v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.bx(v, hx + 1, h - 2, 0, 1, 2, 1, GEEL[1])
	var open := k in [1, 3]
	if open:                                                          # het deksel staat achterover
		for z in range(-hz, hz + 1):
			for y in range(h, h + hx * 2 + 1): v.append({"x": -hx - 1, "y": y, "z": z, "k": Palet.STEEN[4] if absi(z) == hz - 1 else KISTHOUT[1 if y < h + hx * 2 else 0]})
	var l := []
	if open:
		l.append([Art.bak(v), 0, 0])
		if k == 1:
			var muts := Teken.vel(["rr.......rr", "rgrrrrrrrgr", ".rgggggggr.", ".rwwwwwwwr.", "rggggggggGr", "rwwwwwwwwWr"], {"r": Color("#3F657C"), "g": Color("#6CAFD5"), "G": Color("#5B90C2"), "w": Color("#F1F9FD"), "W": Color("#D7DDE9")}, 0, 0)
			l.append([muts, -6, -h * 2 - (5 if g else 4)])
			var voor: Array = []                                      # de voorste wanden vallen er weer voor
			for q in v: if (q["x"] == hx or q["z"] == hz or q["x"] > hx) and q["y"] < h: voor.append(q)
			l.append([Art.bak(voor, false), 0, 0])
		return Lente.stapel(l)
	var op: int = h + (2 if k == 2 else 0)
	if k == 2: Vorm.bx(v, -hx + 1, h, -hz + 1, hx * 2 - 1, 2, hz * 2 - 1, Palet.GROT[5])
	for x in range(-hx, hx + 1):
		var y := op + (1 if absi(x) < hx else 0)
		for z in range(-hz, hz + 1): Vorm.bx(v, x, op, z, 1, y - op + 1, 1, Palet.STEEN[4] if absi(z) == hz - 1 else KISTHOUT[1 if absi(x) < hx else 2])
	return Art.bak(v)

## Een bolle zak van jute, met een rood touwtje. 0 staat, 1 hupt scheef omhoog, 2 is open: een warm kuiltje met een pluisje oranje haar. groot (true): voor op de grond.
static func zak(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var g: float = 1.55 if p.get("groot", false) else 1.0
	var b := int(36 * g)
	var h := int(40 * g)
	var t := Penseel.new(b, h)
	t.schuif = Vector2(b / 2, h - 3)
	var j := [Color("#F6E3BE"), Color("#EBD0A2"), Color("#DBBB88"), Color("#C29F70"), Color("#A3835B")]
	var hel: float = 0.20 if k == 1 else 0.0
	var op: float = -4.0 if k == 1 else 0.0
	var pt := func(l: Array) -> Array: return l.map(func(q):
		var w := Vector2(q[0], q[1]).rotated(hel) * g
		return [w.x, w.y + op * g])
	t.vh(pt.call([[-7, 0], [-9.5, -4], [-9, -10], [-6, -15], [-3, -17.5], [3, -17.5], [6, -15], [9, -10], [9.5, -4], [7, 0], [0, 1.4]]), j, {"toon": 2})
	t.vh(pt.call([[-3, -2], [-5, -6], [-4, -12], [-1, -16], [3, -16], [6.5, -11], [7.5, -5], [5, -1.5]]), j, {"toon": 1, "lijn": false, "glad": true, "op": true})
	# het weefsel
	for i in 16:
		var q: Array = pt.call([[-7.0 + (i * 5) % 15, -2.0 - (i * 7) % 13]])[0]
		t.st([q, [q[0] + 1.4, q[1]]], 0.9, j, {"toon": 3 if i % 3 else 0, "lijn": false, "glad": true, "op": true})
	if k < 2:
		t.vh(pt.call([[-3, -18], [-6.5, -23], [-3.5, -21.6], [-1.4, -24.4], [0.6, -21.8], [3.4, -24.2], [4, -21.4], [7, -22], [3, -18]]), j, {"toon": 1})
		t.st(pt.call([[-3.4, -17.8], [3.4, -17.8]]), 2.6 * g, ROOD, {"toon": 2})
		t.st(pt.call([[2.6, -17.4], [5.4, -13.6]]), 1.4 * g, ROOD, {"toon": 2})
	else:
		t.ov(0, -16.5 * g, 7.4 * g, 3.8 * g, j, {"toon": 1})
		t.ov(0, -16.6 * g, 5.4 * g, 2.5 * g, Palet.AARDE, {"toon": 4})
		for q in [[-1, -17, -2.4, -20], [0.4, -17, 0.6, -21.4], [1.6, -17, 3.4, -19.6]]: t.st([[q[0] * g, q[1] * g], [q[2] * g, q[3] * g]], 1.7 * g, Palet.HERFST, {"toon": 2, "lijn": false})
	return Art.Plaat.new(t.klaar(), -b / 2, -h + 3)

## De slagboom van de overweg, langs de baan. 0 dicht, 1 open.
static func slagboom(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	Vorm.bx(v, -2, 0, -2, 4, 1, 4, Palet.STEEN[3])
	Vorm.bx(v, -1, 1, -1, 2, 10, 2, TEAL[3])
	Vorm.bx(v, -2, 11, -2, 4, 2, 4, TEAL[2])
	Vorm.bx(v, -1, 9, 2, 2, 4, 3, Palet.STEEN[3])
	for i in 20:
		var c: Color = ROOD[2] if posmod(i / 4, 2) == 0 else WIT[0]
		if k == 0: Vorm.bx(v, 0, 9, -3 - i, 1, 2, 1, c)
		else: Vorm.bx(v, 0, 11 + i, -3 - i / 5, 1, 1, 2, c)
	return v

static func struikje(_p := {}) -> Array: return load("res://voorwerpen/natuur.gd").struik({"maat": 0.72, "zaad": 5, "bloem": Palet.ROZE[1]})
