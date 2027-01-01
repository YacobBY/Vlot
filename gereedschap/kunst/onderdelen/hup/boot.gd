# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/basis.gd"
## De boot van papier (Hup, verhaal 1). Haas vouwt hem open, hij vaart, hij wordt te zwaar, hij wordt zacht, hij hangt aan een tak te drogen, en bij Das is hij een kom.
## u = naar rechts op het scherm, y = omhoog, v = naar je toe. (0, 0) van de plaat = midden onder de boot, op het water.
## De boot is twee platen: `_achter` (de binnenkant en de punt in het midden) en `_voor` (de kant die je ziet). Ertussen zitten de dieren.

const L2 := 26.0                        ## halve lengte boven
const L1 := 17.0                        ## en onder
const RAND_Y := 11.0                    ## hoe hoog de rand in het midden is
const TIP_Y := 14.5                     ## en aan de punten
const BUIK := 9.0                       ## hoe ver de rand in het midden naar voren komt
const PUNT_Y := 31.0

## stand: 0 gewoon, 1 te zwaar (het water staat tot aan de rand), 2 zacht (de punt zakt en er vouwt een hoek om)
static func _maak(wat: String, stand := 0, maat := 1.0, diep := 2.4, soep := false) -> Art.Plaat:
	var v := Vouw.new()
	var zak: float = [diep, 9.0, 4.6][stand]
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR).scaled(Vector3.ONE * maat), Vector3(0, -zak * maat, 0))
	if not soep: v.water = 0.0
	var slap := stand == 2
	var tip := Vector3(L2, TIP_Y, 0) if not slap else Vector3(L2 - 4.5, 7.2, 3.4)
	var tip2 := Vector3(-L2, TIP_Y, 0)
	var k1 := Vector3(L1, 0, 0)
	var k2 := Vector3(-L1, 0, 0)
	var s := "papier_w"
	if wat != "voor":
		var c := Vector3(0, RAND_Y, -BUIK)
		var kc := Vector3(0, 0, -3)
		v.vlak([c, tip if not slap else Vector3(L2 - 6.0, TIP_Y - 1.5, 0), k1, kc], s, "binnen", {"toon": 1})
		v.vlak([c, tip2, k2, kc], s, "binnen", {"toon": 0})
		v.vlak([k1, kc, k2, Vector3(0, 0, 3)], s, "binnen", {"toon": 2})
		if soep: v.vlak([Vector3(L2 * 0.90, 12.0, 0), Vector3(0, 10.6, -BUIK * 0.92), Vector3(-L2 * 0.90, 12.0, 0), Vector3(0, 10.6, BUIK * 0.92)], "soep", "soep", {"kl": _soepvlek})
		var is_kom := maat < 1.0 and maat > 0.5
		var bij_soep := 1.0 if not is_kom else 0.62
		var a := Vector3(0, PUNT_Y if not is_kom else 25.0, 0) if not slap else Vector3(3.4, PUNT_Y - 5.0, 0.8)
		var m := Vector3(0, 7.0 if not soep else 11.0, 2.2)
		v.vlak([a, Vector3(13.5 * bij_soep, m.y, 0), m], s, "punt", {"toon": -1})
		v.vlak([a, Vector3(-13.5 * bij_soep, m.y, 0), m], s, "punt", {"toon": 0})
		v.lijn(a + Vector3(0, -2, 0.1), m, 1)
	if wat != "achter":
		var c := Vector3(0, RAND_Y, BUIK)
		var kc := Vector3(0, 0, 3)
		if not slap:
			v.vlak([c, tip, k1, kc], s, "voor", {"toon": -1})
			v.lijn(c.lerp(tip, 0.06) + Vector3(0, -1.6, 0), tip.lerp(k1, 0.14), 1)            # de omgevouwen rand
		else:
			var m := Vector3(L2 - 7.5, TIP_Y - 1.5, 1.2)
			v.vlak([c, m, k1 + Vector3(0.5, 3.5, 0), k1, kc], s, "voor", {"toon": -1})
			v.vlak([m, tip, k1 + Vector3(0.5, 3.5, 0.3)], s, "hoek", {"toon": 1})
			v.vlak([m + Vector3(-3.0, -0.2, 0.8), m, tip + Vector3(-1.5, -1.0, 1.5), tip + Vector3(-5.0, -1.4, 2.2)], "papier_nat", "flap", {"toon": -1})
		v.vlak([c, tip2, k2, kc], s, "voor", {"toon": -1})
		v.lijn(c.lerp(tip2, 0.06) + Vector3(0, -1.6, 0), tip2.lerp(k2, 0.14), 1)
		v.lijn(c, kc, 1)
	return v.klaar()

static func _soepvlek(p: Vector3, px: Vector2i) -> Variant:
	var n := Ruis.punt(px.x / 3, px.y / 2, 11)
	if n < 0.07: return ["wortel", 3]
	if n < 0.12: return ["kruid", 3]
	return -1 if posmod(px.y * 2 + px.x / 5, 11) == 0 else 0

## Lichte streepjes op het water, langs de onderrand van de romp. `n` schuift ze.
static func _golf(p: Art.Plaat, n: int, ver := true, romp: Art.Plaat = null) -> Art.Plaat:
	if romp != null:                                              # eerst het water, dan de rimpels langs de romp, en dan de romp zelf
		return stapel([[p, 0, 0], [_golf(romp, n, ver), 0, 0]])
	var b := p.img.get_width()
	var h := p.img.get_height()
	var img := Image.create_empty(b + 20, h + 8, false, Image.FORMAT_RGBA8)
	var onder := PackedInt32Array()
	for x in b:
		var y := h - 1
		while y > 0 and p.img.get_pixel(x, y).a < 0.5: y -= 1
		onder.append(y)
	var diepst := 0
	for y in onder: diepst = maxi(diepst, y)
	for x in range(-9, b + 9):
		var y: int = onder[clampi(x, 0, b - 1)]
		if y < diepst - 9:                                      # hier hangt de punt boven het water: alleen nog een streepje ernaast
			if onder[clampi(x - 9, 0, b - 1)] < diepst - 9 and onder[clampi(x + 9, 0, b - 1)] < diepst - 9: continue
			y = diepst - 5
		var k := posmod(x + n * 4, 23)
		if k < 15: img.set_pixel(x + 10, mini(h + 7, y + 1), Palet.WATER[0])
		if k > 8 and k < 20 and ver: img.set_pixel(x + 10, mini(h + 7, y + 3), Palet.WATER[1])
		if k > 16 and ver and x > 8 and x < b - 8: img.set_pixel(x + 10, mini(h + 7, y + 5), Palet.WATER[1])
	return stapel([[Art.Plaat.new(img, p.dx - 10, p.dy), 0, 0], [p, 0, 0]])

## Een strook water voor de romp langs, zo diep als de dieren erin hangen: anders zie je hun poten onder de boot uitkomen. Dezelfde tinten als het meer van beekweg.
static func _water(p: Art.Plaat, diep: int, n: int) -> Art.Plaat:
	var b := p.img.get_width()
	var h := p.img.get_height()
	var img := Image.create_empty(b, h + diep, false, Image.FORMAT_RGBA8)
	for x in range(5, b - 5):
		var y := h - 1
		while y > 0 and p.img.get_pixel(x, y).a < 0.5: y -= 1
		var t := minf(x - 5, b - 6 - x) / 26.0
		var tot := y + int(diep * clampf(sqrt(maxf(t, 0.0)), 0.0, 1.0))
		for j in range(y - 1, mini(tot, h + diep)):
			if j >= tot - 2 and (x + j) % 2 == 0: continue
			var v := Ruis.vlek((x + n * 2) * 0.35, j * 2.4, 6.0, 5)
			img.set_pixel(x, j, Palet.WATER[3] if v > 0.42 and v < 0.66 else (Palet.WATER[4] if v <= 0.42 else Palet.WATER[2]))
	return stapel([[Art.Plaat.new(img, p.dx, p.dy), 0, 0], [p, 0, 0]])

static func voor(stand: int, n: int) -> Art.Plaat: return _golf(_water(_maak("voor", stand), [9, 20, 13][stand], n), n, true, _maak("voor", stand))
## In het klein, voor in een ballon.
static func klein() -> Art.Plaat: return _maak("", 0, 0.40, 0.0)
static func achter(stand: int) -> Art.Plaat: return _maak("achter", stand)
static func heel(stand: int, n: int) -> Art.Plaat: return _golf(_maak("", stand), n)

## Op tafel, als kom. Leeg, vol, en vol met een druppel die er net langs loopt.
static func kom(hoe: int) -> Art.Plaat:
	var p := _maak("", 0, 0.60, 0.0, hoe > 0)
	p = stapel([[vlek(-2, 2, 32, 6), 0, 0], [p, 0, 0]])
	if hoe > 0:
		var img := p.img
		for q: Array in [[17, -9], [17, -8], [17, -7], [18, -6], [18, -5]]: img.set_pixel(q[0] - p.dx, q[1] - p.dy, Color("#F2A24C"))
		if hoe == 2: for q: Array in [[18, -4], [18, -3], [18, -2], [17, -2], [18, -1]]: img.set_pixel(q[0] - p.dx, q[1] - p.dy, Color("#F2A24C"))
	return p

## Haas vouwt het open, en nog eens, en nog eens. 0 een pakje (in zijn poot), 1 een strook, 2 een groot vel, 3 een hoed, en dan is het de boot.
static func vouwen(n: int) -> Art.Plaat:
	var v := Vouw.new()
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Vector3.ZERO)
	var s := "papier_w"
	match n:
		0:
			for i in 3: v.vlak([Vector3(-2.2, 0.5 + i * 0.9, -1.8), Vector3(2.2, 0.5 + i * 0.9, -1.8), Vector3(2.4, 0.5 + i * 0.9, 1.9), Vector3(-2.3, 0.5 + i * 0.9, 1.9)], s, "l%d" % i, {"toon": 2 - i})
			v.vlak([Vector3(-2.3, 2.4, 1.9), Vector3(2.4, 2.4, 1.9), Vector3(2.4, 0.2, 1.9), Vector3(-2.3, 0.2, 1.9)], s, "kant", {"kl": func(_p: Vector3, px: Vector2i) -> Variant: return 2 if px.y % 2 == 0 else 0})
		1:
			v.vlak([Vector3(-6.4, 0.3, -3.2), Vector3(0, 1.8, -3.6), Vector3(0, 1.8, 3.2), Vector3(-6.4, 0.3, 3.6)], s, "a", {"toon": 1})
			v.vlak([Vector3(6.6, 0.3, -3.0), Vector3(0, 1.8, -3.6), Vector3(0, 1.8, 3.2), Vector3(6.8, 0.3, 3.4)], s, "a", {"toon": -1})
			v.lijn(Vector3(0, 1.9, -3.6), Vector3(0, 1.9, 3.2), 2)
		2:
			for i in 4:
				var x0 := -13.0 + i * 6.5
				var y0 := 1.5 if i % 2 == 0 else 0.3
				var y1 := 0.3 if i % 2 == 0 else 1.5
				for j in 2:
					var z0 := -8.0 + j * 8.0
					v.vlak([Vector3(x0, y0 + j * 0.5, z0), Vector3(x0 + 6.5, y1 + j * 0.5, z0), Vector3(x0 + 6.5, y1 + 0.5 - j * 0.5, z0 + 8.0), Vector3(x0, y0 + 0.5 - j * 0.5, z0 + 8.0)], s, "vel", {"toon": (1 if i % 2 else -1) + j})
				v.lijn(Vector3(x0, y0 + 0.3, -8), Vector3(x0, y0 + 0.3, 8), 1)
			v.lijn(Vector3(-13, 1.0, 0), Vector3(13, 1.0, 0), 1)
		3: return hoed(0.0)
	return op_grond(v.klaar(), -1, 2, [6.0, 19.0, 37.0][n], [3.0, 6.0, 12.0][n]) if n > 0 else v.klaar()

## Dezelfde vouw, een slag anders: een hoed. (0, 0) = de bovenkant van het hoofd waar hij op staat.
static func hoed(scheef := 0.0) -> Art.Plaat:
	var v := Vouw.new()
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR) * Basis(Vector3.BACK, scheef), Vector3(0, 0.0, 0))
	var s := "papier_w"
	var a := Vector3(0, 13.0, 0)
	for k: float in [-1.0, 1.0]: v.vlak([a, Vector3(10.0 * k, 1.0, 0), Vector3(0, 0.5, -3.4)], s, "ver", {"toon": 2})
	for k: float in [-1.0, 1.0]: v.vlak([a, Vector3(10.0 * k, 1.4, 0), Vector3(0, 1.0, 3.2)], s, "voor", {"toon": -1 if k > 0.0 else 1})
	v.lijn(a + Vector3(0, -1, 0), Vector3(0, 1.2, 3.3), 1)
	for k: float in [-1.0, 1.0]: v.vlak([Vector3(11.0 * k, 3.6, 0.2), Vector3(0, 3.2, 3.8), Vector3(0, -0.6, 4.1), Vector3(10.0 * k, -0.4, 0.2)], s, "band", {"toon": 0 if k > 0.0 else 1})
	return v.klaar()

## Plat en nat aan een tak. n: 0 en 1 een druppel die valt, 2 de hele plens. (0, 0) = waar de tak uit het beeld (of de boom) komt, rechts.
static func aan_tak(n: int) -> Art.Plaat:
	var t := T7.Vat.new()
	t.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Vector3.ZERO)
	t.draad([Vector3(0, 0, 0), Vector3(-9, 0.8, 0), Vector3(-19, -0.6, 0), Vector3(-30, 0.9, 0)], 1.05, "stronk", "tak", {"vloeiend": true})
	t.draad([Vector3(-24, 0.3, 0), Vector3(-28, 3.4, 0), Vector3(-31, 4.2, 0)], 0.55, "stronk", "tak")
	for q: Array in [[-31.0, 1.4, 0.5], [-32.0, 4.6, 0.2], [-27.0, 4.6, 0.9], [-5.0, 2.8, 0.7], [-2.5, -1.8, -0.5]]:
		t.bol(Vector3(q[0], q[1], 0.4), Vector3(2.5, 1.3, 0.5), "groen_d", "blad%d" % int(q[0]), {"hoek": Vector3(0, 0, q[2])})
	var v := Vouw.new()
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Basis(RECHTS, Vector3.UP, VOOR) * Vector3(-15.5, 0.4, 1.2))
	var s := "papier_nat"
	# ondersteboven: de romp over de tak, met slappe punten, en daaronder hangt de punt uit het midden
	v.vlak([Vector3(-6.2, -5.6, 1.0), Vector3(0.2, -6.4, 1.5), Vector3(1.0, -16.6, 1.8)], s, "punt", {"toon": 2})
	v.vlak([Vector3(6.4, -5.4, 1.0), Vector3(0.2, -6.4, 1.5), Vector3(1.0, -16.6, 1.8)], s, "punt", {"toon": 0})
	v.vlak([Vector3(-7.4, 1.5, 0.6), Vector3(0, 1.0, 1.0), Vector3(0.2, -7.2, 1.6), Vector3(-7.0, -6.4, 1.2), Vector3(-12.2, -5.2, 1.0)], s, "romp", {"toon": 1})
	v.vlak([Vector3(7.4, 1.2, 0.6), Vector3(0, 1.0, 1.0), Vector3(0.2, -7.2, 1.6), Vector3(7.2, -6.2, 1.2), Vector3(12.8, -4.6, 1.0)], s, "romp", {"toon": -1})
	v.lijn(Vector3(0, 1.0, 1.1), Vector3(0.2, -7.2, 1.7), 1)
	v.lijn(Vector3(-10.8, -3.8, 1.2), Vector3(0.1, -4.9, 1.6), 1)
	v.lijn(Vector3(11.2, -3.2, 1.2), Vector3(0.1, -4.9, 1.6), 1)
	var p := stapel([[v.klaar(), 0, 0], [t.klaar(), 0, 0], [_overslag(), 0, 0]])
	var extra := Image.create_empty(70, 60, false, Image.FORMAT_RGBA8)
	var druk := func(x: int, y: int, g: int) -> void:
		for j in g + 2: for i in range(-g / 2, g / 2 + 1):
			if j == 0 and i != 0: continue
			extra.set_pixel(clampi(x + i, 0, 69), clampi(y + j, 0, 59), Palet.WATER[1] if i <= 0 else Palet.WATER[3])
	match n:
		0: druk.call(28, 37, 2)
		1:
			druk.call(28, 52, 2)
			druk.call(2, 16, 1)
		2: for q: Array in [[22, 28, 2], [27, 32, 3], [33, 26, 2], [25, 42, 2], [30, 46, 3], [37, 38, 2], [21, 50, 1], [34, 53, 2], [41, 30, 1], [44, 46, 1]]: druk.call(q[0], q[1], q[2])
	return stapel([[p, 0, 0], [Art.Plaat.new(extra, -70, -4), 0, 0]])

## Het stuk papier dat over de tak heen slaat.
static func _overslag() -> Art.Plaat:
	var v := Vouw.new()
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Basis(RECHTS, Vector3.UP, VOOR) * Vector3(-15.5, 0.4, 2.6))
	v.vlak([Vector3(-7.6, 1.9, 0), Vector3(0, 1.5, 0), Vector3(0, -2.0, 0.5), Vector3(-8.8, -1.6, 0.4)], "papier_nat", "slag", {"toon": 0})
	v.vlak([Vector3(7.6, 1.6, 0), Vector3(0, 1.5, 0), Vector3(0, -2.0, 0.5), Vector3(8.8, -1.4, 0.4)], "papier_nat", "slag", {"toon": -1})
	return v.klaar()
