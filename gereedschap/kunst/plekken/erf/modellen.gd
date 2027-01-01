# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het erf: de stal met zijn halve deur en de neus van Koe, de paal van Haan, de drinkbak, het opgevouwen vest en het reuzennest, het strooi, en de zon met zijn gezicht.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Beek := preload("res://plekken/beekweg/modellen.gd")
const M := preload("res://plekken/erf/maten.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Spul := preload("res://plekken/torenhal/spul.gd")
const Kleren := preload("res://plekken/waslijntuin/kleren.gd")

const WIT := Palet.WITHOUT
const OOG := Color("#4A3F47")
const DONKER := Color("#4C3A47")
const MUUR := [Color("#F0A58C"), Color("#DD8672"), Color("#C96F62"), Color("#AE5A55"), Color("#8D4A4C")]
const RIET := [Color("#F3DDAE"), Color("#E3C48E"), Color("#CFAA76"), Color("#B58F66"), Color("#96745A")]

static func tabel() -> Dictionary:
	return {"stal": stal, "staldeur_": staldeur_, "luik_": luik_, "paal_": paal_, "drinkbak_": drinkbak_, "vest_": vest_, "nest_": nest_, "strooi_": strooi_, "zon_": zon_, "dauw": dauw, "lantaarntje": lantaarntje, "pol": Beek.pol}

# ------------------------------------------------------------------ de stal

const L := 30                 ## hij loopt van x = -L tot x = D
const D := 20
const Z := 18                 ## halve diepte
const H := 32                 ## hoogte van de muur
const DEUR := 7               ## halve breedte van de deur
const DEURHOOG := 26

static func _plank(a: int, y: int, zaad: int) -> Color:
	if posmod(a, 4) == 0: return MUUR[4]
	var r := Ruis.heel(floori(a / 4.0), zaad, 3) % 4
	return MUUR[3 if r == 0 else 2] if Ruis.punt(a, y / 5, zaad) > 0.1 else MUUR[3]

## De stal van rood geverfde planken, met witte randen en een rieten dak. De deur en het luik zijn aparte dingen.
static func stal(_p := {}) -> Array:
	var v: Array = []
	for y in H:
		for x in range(-L, D + 1): v.append({"x": x, "y": y, "z": Z, "k": Palet.STEEN[3 if posmod(x, 5) == 0 or y == 2 else 2] if y < 3 else (WIT[1] if x > D - 3 else _plank(x, y, 1))})
		for z in range(-Z, Z):
			var c := _plank(z, y, 2)
			if y < 3: c = Palet.STEEN[3 if posmod(z, 5) == 0 or y == 2 else 2]
			elif z > Z - 3 or z < -Z + 2: c = WIT[1]
			if absi(z) <= DEUR and y <= DEURHOOG: c = DONKER
			v.append({"x": D, "y": y, "z": z, "k": c})
	for j in Z + 1:                                            # de puntgevel
		for z in range(-Z + j, Z - j + 1): v.append({"x": D, "y": H + j, "z": z, "k": _plank(z, H + j, 2)})
	# wit om de deur
	for y in range(0, DEURHOOG + 4):
		for z in range(-DEUR - 3, DEUR + 4):
			if absi(z) > DEUR or y > DEURHOOG: v.append({"x": D + 1, "y": y, "z": z, "k": WIT[1]})
	Vorm.bx(v, D + 1, 0, -DEUR - 2, 3, 1, DEUR * 2 + 5, Palet.STEEN[1])
	# een lat langs de gevel
	for z in range(-Z + 2, Z - 2): if absi(z) > DEUR + 3: v.append({"x": D + 1, "y": H - 2, "z": z, "k": WIT[2]})
	# het dak: dik riet, in lagen
	for j in Z + 4:
		for x in range(-L - 2, D + 5):
			for kant in 2:
				var r := Ruis.punt(x, j / 3, 5 + kant)
				var t := 1.6 + 1.1 * float(j % 5 == 0) + (r - 0.5) * 1.6
				if x >= D + 3: t -= 0.8
				var c: Color = RIET[clampi(int(t), 0, 4)]
				var z := -Z - 3 + j if kant == 0 else Z + 3 - j
				for k in 3: v.append({"x": x, "y": H - 3 + j, "z": z + (-k if kant == 1 else k), "k": c if k == 0 else RIET[3]})
	for x in range(-L - 2, D + 5):                            # de nok
		for z in range(-3, 4): v.append({"x": x, "y": H + Z + 1 - absi(z) / 2, "z": z, "k": RIET[1 if posmod(x, 6) < 4 else 3]})
	return v

## De halve deur. 0 dicht; 1 de bovenste helft open, en de neus van Koe hangt over de onderste. Zelfde voetpunt als de stal.
static func staldeur_(p := {}) -> Art.Plaat:
	var v: Array = []
	var open: bool = int(p.get("beeld", 0)) == 1
	var g: Array = Palet.MINT
	var paneel := func(y0: int, y1: int) -> void:
		for y in range(y0, y1 + 1):
			for z in range(-DEUR, DEUR + 1):
				var rand: bool = y - y0 < 2 or y1 - y < 2 or absi(z) > DEUR - 2
				var c: Color = g[4 if posmod(z, 3) == 0 else 3]
				if rand: c = WIT[1]
				elif absi(roundi(float(y - y0) / (y1 - y0) * (DEUR * 2)) - DEUR - z) < 2: c = WIT[1]
				v.append({"x": D + 1, "y": y, "z": z, "k": c})
	paneel.call(1, 12)
	Vorm.bx(v, D + 2, 7, DEUR - 3, 1, 2, 2, Palet.STEEN[4])
	if not open:
		paneel.call(14, DEURHOOG)
		Vorm.bx(v, D + 2, 18, DEUR - 3, 1, 2, 2, Palet.STEEN[4])
		return Art.bak(v)
	# de bovenhelft is naar buiten geklapt, aan de rechterkant
	for y in range(14, DEURHOOG + 1):
		for x in range(D + 2, D + 11): v.append({"x": x, "y": y, "z": -DEUR - 2, "k": WIT[1] if y < 16 or y > DEURHOOG - 2 or x > D + 8 or x < D + 4 else g[3]})
	# Koe: haar kop blijft in het donker van de deur, haar neus komt eruit. In pixels vanaf het voetpunt.
	var gat := PackedVector2Array([Vector2(28, 3), Vector2(28, -24), Vector2(58, -39), Vector2(58, -12)])
	var t := Penseel.new(60, 60)
	t.schuif = Vector2(-14, 46)
	var room := [Color("#FFF8EC"), Color("#FBEEDD"), Color("#F1DFCB"), Color("#DDC6B4"), Color("#BFA49A")]
	t.ov(43, -15, 12.6, 14.0, room, {"toon": 2, "bol": true, "hoek": -8})
	t.ov(51.5, -22, 6.4, 7.6, [Color("#C89A78"), Color("#B9855F"), Color("#A87353")], {"toon": 1, "lijn": false, "op": true})
	for q in [[36.5, -17.0], [48.0, -21.0]]:
		t.ov(q[0], q[1], 1.9, 2.9, [OOG], {"lijn": false})
		t._stip(int(q[0]) + 1, int(q[1]) - 2, WIT[0])
		for i in 3: t._stip(int(q[0]) - 3 + i, int(q[1]) - 3 - i % 2, OOG)
	t.verf(Rect2i(0, 0, 60, 60), func(x: int, y: int, c: Color): return c if Geometry2D.is_point_in_polygon(Vector2(x + 14.5, y - 45.5), gat) else null)
	t.ov(42, -4, 12.4, 8.2, [Color("#FFD9D2"), Color("#FBC6C1"), Color("#F3B2AF"), Color("#E29C9F"), Color("#C98389")], {"toon": 2, "bol": true, "hoek": -8})
	for q in [[37.4, -5.4], [46.6, -6.8]]: t.ov(q[0], q[1], 1.5, 2.1, [Color("#9A5A66")], {"lijn": false})
	t.st([[36, 1.0], [41, 2.4], [47, 0.6]], 1.0, [Color("#B46E78")], {"lijn": false})
	return Beek._stapel([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), 14, -46), 0, 0]])

## Het hooiluik boven de deur. 0 dicht hooi, 1 twee oogjes, 2 een kuikentje kijkt naar buiten. Zelfde voetpunt als de stal.
static func luik_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for y in range(-6, 7):
		for z in range(-6, 7):
			var d := Vector2(y, z).length()
			if d > 6.3: continue
			var c: Color = WIT[1] if d > 4.9 else DONKER
			if d <= 4.9 and y < 0: c = Palet.GEEL[2 if Ruis.punt(z, y, 4) > 0.3 else 3]
			v.append({"x": D + 1, "y": H + 7 + y, "z": z, "k": c})
	var l: Array = [[Art.bak(v), 0, 0]]
	var m := Vector2i((D + 1) * 2, D + 1 - (H + 7) * 2)
	var s := Penseel.new(40, 30)                              # hooi dat over de rand hangt
	s.schuif = Vector2(20, 6)
	for i in 22:
		var x := -9 + i * 17 / 21
		var y := 3.0 - x * 0.5 + Ruis.heel(i, 1, 6) % 4
		for j in 5 + Ruis.heel(i, 2, 6) % 5: s._stip(x + (j * (i % 3 - 1)) / 4, int(y) + j, Palet.GEEL[[1, 2, 3, 2, 4][i % 5]])
	l.append([Art.Plaat.new(s.klaar(false), -20, -6), m.x, m.y])
	if k == 1:
		var t := Penseel.new(14, 8)
		for x in [3, 9]: t.ov(x, 4, 1.8, 2.2, [WIT[0]], {"lijn": false})
		for x in [3, 9]: t._stip(x, 4, OOG)
		l.append([Art.Plaat.new(t.klaar(false), -6, -5), m.x, m.y])
	elif k == 2: l.append([Beestjes.plaat("kuiken", "piep", 0), m.x + 2, m.y + 5])
	return Beek._stapel(l)

# ------------------------------------------------------------------ op het erf

## Een lantaarn aan een haakje naast de staldeur (aan de rechter gevel).
static func lantaarntje(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 20, 0, 4, 1, 1, Palet.STEEN[5])
	Vorm.bx(v, 3, 17, 0, 1, 3, 1, Palet.STEEN[5])
	Vorm.bx(v, 2, 16, -1, 3, 1, 3, Palet.STEEN[4])
	Vorm.bx(v, 2, 12, -1, 3, 4, 3, Palet.LICHT)
	Vorm.bx(v, 2, 11, -1, 3, 1, 3, Palet.STEEN[4])
	return v

## De paal van Haan: dik, oud, met een platte kop.
static func paal_(_p := {}) -> Array:
	var v: Array = []
	var h: Array = Palet.HOUT
	for y in M.PAALHOOG:
		for x in range(-3, 4):
			for z in range(-3, 4):
				if absi(x) == 3 and absi(z) == 3: continue
				if absi(x) < 3 and absi(z) < 3 and y < M.PAALHOOG - 1: continue
				var c: Color = h[4] if Ruis.punt(x * 3 + z, y / 6, 4) < 0.35 else h[3]
				if y == M.PAALHOOG - 1:
					var d := Vector2(x, z).length()
					c = h[1] if d < 1.2 else (h[2] if d < 2.4 else h[1])
				v.append({"x": x, "y": y, "z": z, "k": c})
	for y in [9, 10, 20]:                                     # een touw eromheen
		for x in range(-4, 5):
			for z in range(-4, 5):
				if maxi(absi(x), absi(z)) == 4 and absi(x) + absi(z) < 7: v.append({"x": x, "y": y, "z": z, "k": Palet.ZAND[2 if (x + z) % 2 else 3]})
	return v

## Een stenen drinkbak; er drijft een blaadje in.
static func drinkbak_(_p := {}) -> Array:
	var v: Array = []
	for x in range(-13, 14):
		for z in range(-6, 7):
			for y in 9:
				var rand := absi(x) > 11 or absi(z) > 4
				if absi(x) == 13 and absi(z) == 6: continue
				if not rand and y > 1:
					if y == 6: v.append({"x": x, "y": y, "z": z, "k": Palet.WATER[2] if Ruis.vlek(x * 0.5 + 20, z * 1.6, 3.0, 2) > 0.45 else Palet.WATER[3]})
					continue
				var c: Color = Palet.STEEN[1] if y == 8 else (Palet.STEEN[3] if Ruis.punt(x / 3, y / 3 + z, 6) < 0.25 else Palet.STEEN[2])
				if y < 3 and Ruis.vlek(x + 30, y + z, 4.0, 5) > 0.58: c = Palet.MOS[3]
				v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.bx(v, 4, 7, -1, 3, 1, 2, Palet.LOOF[2])
	return v

static func _hoop(v: Array, rij: Array, hoog: float) -> void:
	for x in range(-14, 15):
		for z in range(-12, 13):
			var d := Vector2(x / 13.5, z / 11.5).length() + (Ruis.vlek(x + 50, z + 50, 5.0, 3) - 0.5) * 0.26
			if d > 1.0: continue
			var top := roundi(hoog * (1.0 - pow(d, 2.0)) + (Ruis.punt(x, z, 6) - 0.5) * 1.5)
			for y in range(maxi(0, top - 4), top + 1): v.append({"x": x, "y": y, "z": z, "k": rij[1 + Ruis.heel((x + y) >> 1, (z - y) >> 1, 8) % 3]})

## Het vest uit de winter, opgevouwen tot een stapel die even breed is als het nest. De grote knoop steekt rechts naast Kip uit.
static func vest_(_p := {}) -> Art.Plaat:
	var d := Doek.new(100, 64)
	for i in 3:
		var y := 54.0 - i * 10.5
		d.vorm(Rect2i(10 - i, int(y) - 13, 80, 15), Kleren.WOL, func(x: int, py: int) -> bool: return Vector2(maxf(0.0, absf(x + 0.5 - 50.0) - 30.0 + i * 2.0) / 7.0, (py + 0.5 - y + 5.5) / 6.6).length() <= 1.0, func(x: int, py: int) -> float: return 2.8 + (0.6 if posmod(x + py, 4) < 2 else 0.0) + (1.2 if py > y - 2 else 0.0) - (0.8 if x > 68 else 0.0), 1.8)
	d.blok(61, 20, 75, 31, Kleren.BOORD, func(x: int, _y: int) -> float: return 1.9 + (1.0 if x % 3 == 0 else 0.0))
	d.ovaal(68, 25.5, 5.6, 5.0, Kleren.STOF, 1.4, 2.2)
	for q: Vector2i in [Vector2i(66, 24), Vector2i(69, 24), Vector2i(66, 27), Vector2i(69, 27)]: d.zet(q.x, q.y, Kleren.STOF, 5.5)
	var q_ := Spul.snij(Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.56))
	return Art.Plaat.new(q_.img, q_.dx - 50, q_.dy - 45)

## Een nest, even groot als het vest, met drie eieren.
static func nest_(_p := {}) -> Art.Plaat:
	var v: Array = []
	for x in range(-15, 16):
		for z in range(-13, 14):
			var d := Vector2(x / 14.5, z / 12.5).length()
			if d > 1.0: continue
			var rand := 11.0 * (1.0 - pow(absf(d - 0.74) / 0.30, 2.0))
			var top := roundi(maxf(3.0, rand) + (Ruis.punt(x, z, 6) - 0.5) * 2.0) if d > 0.45 else 3
			if d > 0.92: top = mini(top, 6)
			for y in range(maxi(0, top - 6), top + 1):
				var r := Ruis.heel((x * 2 + y) >> 1, (z * 2 - y) >> 1, 8) % 5
				v.append({"x": x, "y": y, "z": z, "k": ([Palet.HOUT[3], Palet.HOUT[4], Palet.HOUT[2], Palet.GEEL[3], Palet.HOUT[3]] if d > 0.52 else [Palet.HOUT[5], Palet.HOUT[4], Palet.GEEL[4], Palet.HOUT[5], Palet.HOUT[4]])[r]})
	var achter := v.filter(func(q): return q["x"] + q["z"] < 3)
	var voor := v.filter(func(q): return q["x"] + q["z"] >= 3)
	var eieren := Penseel.new(70, 40)
	eieren.schuif = Vector2(35, 32)
	for q in [[-12, -7, Color("#F7EAD6")], [11, -8, Color("#CFE4EE")], [0, -3, Color("#FBDDC6")]]:
		var k: Color = q[2]
		eieren.ov(q[0], q[1], 8.2, 10.4, [k.lightened(0.5), k.lightened(0.22), k, k.darkened(0.12), k.darkened(0.24)], {"toon": 2, "bol": true})
		for i in 5: eieren._stip(int(q[0] - 4 + 8 * Ruis.punt(i, int(q[0]) + 30, 3)), int(q[1] - 6 + 11 * Ruis.punt(i, int(q[0]) + 31, 3)), k.darkened(0.22))
	var t := Penseel.new(100, 70)
	t.schuif = Vector2(50, 50)
	for i in 40:                                              # takjes en sprieten die uitsteken
		var h := TAU * (i + Ruis.punt(i, 1, 5)) / 40.0
		var a := Vector2(cos(h) * 38.0, sin(h) * 17.0 - 12.0)
		var lang := 5 + Ruis.heel(i, 4, 5) % 6
		var hoek := Ruis.punt(i, 3, 5) * 1.2 - 0.6 + (0.0 if cos(h) > 0 else PI)
		for j in lang: t._stip(int(a.x + cos(hoek) * j), int(a.y - sin(hoek) * j - j * 0.2), [Palet.HOUT[4], Palet.GEEL[2], Palet.HOUT[5], Palet.GEEL[3]][i % 4])
	return Beek._stapel([[Art.bak(achter), 0, 0], [Art.Plaat.new(eieren.klaar(), -35, -38), 0, 0], [Art.bak(voor), 0, 0], [Art.Plaat.new(t.klaar(false), -50, -50), 0, 0]])

## Gestrooid stro met graantjes, plat op de grond. Voetpunt: het midden.
static func strooi_(_p := {}) -> Art.Plaat:
	var t := Penseel.new(110, 52)
	t.schuif = Vector2(55, 26)
	for i in 150:
		var h := TAU * Ruis.punt(i, 1, 14)
		var r := sqrt(Ruis.punt(i, 2, 14))
		var a := Vector2(cos(h) * 48.0 * r, sin(h) * 20.0 * r)
		if i % 3 == 0:
			t._stip(int(a.x), int(a.y), Palet.GEEL[1])
			t._stip(int(a.x) + 1, int(a.y), Palet.GEEL[4])
			continue
		var hoek := (Ruis.punt(i, 3, 14) - 0.5) * 2.4
		for j in 4 + Ruis.heel(i, 4, 14) % 5:
			t._stip(int(a.x + cos(hoek) * j), int(a.y - sin(hoek) * j * 0.6) + 1, Palet.HOUT[3])
			t._stip(int(a.x + cos(hoek) * j), int(a.y - sin(hoek) * j * 0.6), Palet.GEEL[[1, 2, 3, 2][i % 4]])
	return Art.Plaat.new(t.klaar(false), -55, -26)

## Een dauwdruppel die even oplicht.
static func dauw(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r: int = [0, 1, 2, 1][k]
	var img := Image.create_empty(7, 7, false, Image.FORMAT_RGBA8)
	for j in range(-r, r + 1):
		img.set_pixel(3 + j, 3, Color("#FFFFFF"))
		img.set_pixel(3, 3 + j, Color("#FFFFFF"))
	img.set_pixel(3, 3, Color("#FFFFFF") if k > 0 else Color("#CFE8F4"))
	return Art.Plaat.new(img, -3, -3)

# ------------------------------------------------------------------ de zon

const ZONR := 25.0
const ZAK := 40                                ## zoveel lager staat hij als hij half op is
## De zon met een gezicht. 0 recht, 1 scheef, 2 ondersteboven, 3 half op: hij gluurt over de einder. Voetpunt: zijn midden (bij 0, 1 en 2).
static func zon_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var draai: float = [0.0, 0.62, PI, 0.0][k]
	const B := 156
	var img := Image.create_empty(B, B, false, Image.FORMAT_RGBA8)
	var half := k == 3
	for y in B:
		for x in B:
			var s := Vector2(x + 0.5 - B / 2.0, y + 0.5 - B / 2.0)
			if half and s.y > 3.0: continue
			var q := s.rotated(-draai)
			var d := s.length()
			var c := Color(0, 0, 0, 0)
			# een zachte gloed in drie ringen
			if d < 76.0: c = Color(Color("#FFE0A6"), 0.10)
			if d < 60.0: c = Color(Color("#FFE0A6"), 0.22)
			if d < 46.0: c = Color(Color("#FFE4AE"), 0.38)
			# stralen: om en om lang en kort, met ronde punten
			var h := fposmod(q.angle() + PI / 2.0, TAU) / TAU * 14.0
			var af := absf(h - roundf(h)) / 14.0 * TAU * d
			var lang := ZONR + (14.0 if int(roundf(h)) % 2 == 0 else 9.5)
			if d > ZONR + 2.0 and d < lang:
				var br := 4.0 * (1.0 - (d - ZONR - 2.0) / (lang - ZONR)) + 1.0
				if af < br: c = Color("#FFCF6A") if af < br - 1.3 else Color("#EBA24F")
			if d < ZONR + 1.2: c = Color("#DE8F47")
			if d < ZONR:
				var licht := (s - Vector2(7.0, -8.0)).length() / ZONR
				c = Color("#FFF0B0") if licht < 0.52 else (Color("#FFE38C") if licht < 0.92 else (Color("#FFD36E") if licht < 1.22 else Color("#F8BE5C")))
				# het gezicht
				var o := Vector2(absf(q.x) - 8.6, q.y + (5.0 if not half else 9.0))
				if Vector2(o.x / 2.9, o.y / 4.2).length() < 1.0: c = Color("#5F3B38")
				if Vector2(absf(q.x) * signf(q.x) - (8.6 * signf(q.x) + 0.9), q.y + (6.6 if not half else 10.6)).length() < 1.3: c = Color("#FFFFFF")
				var wang := Vector2((absf(q.x) - 15.0) / 4.0, (q.y - (3.0 if not half else -1.0)) / 2.7).length()
				if wang < 1.0: c = Color("#FFAE86")
				var mond := Vector2(q.x, q.y - 1.0)
				if not half and mond.y > 1.0 and mond.length() < 9.6 and absf(mond.x) < 8.4:
					c = Color("#9A4A44") if mond.length() < 8.2 else Color("#6E3A3A")
					if mond.y > 5.2 and mond.length() < 8.2: c = Color("#F08E86")
					if mond.y < 2.6: c = Color("#6E3A3A")
			if c.a > 0.0: img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -B / 2, -B / 2 + (ZAK if half else 0))
