# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/los/basis.gd"
## Hoofdstukje 9 en 10: wat het grote vest nog meer doet (het hangt in plekken/waslijntuin), de muts over Punt heen, en het feest.
const Kok := preload("res://onderdelen/los/kok.gd")
const ZO := Basis(V.RECHTS, Vector3.UP, V.VOOR)          ## x = naar rechts op het scherm, z = naar je toe

static func _w(x: float, y: float, z: float) -> Vector3: return V.RECHTS * x + Vector3(0, y, 0) + V.VOOR * z

## Gebreid: staande ribbels. `u` = de richting waarin ze naast elkaar liggen.
static func _brei(u: Vector3, stap := 1.5) -> Callable:
	return func(q: Vector3, _n: Vector3) -> Variant: return 1 if posmod(floori((q.dot(u) + 60.0) / stap), 2) == 0 else 0

static func _mouw(v: V.Vat, a: Vector3, b: Vector3, r: float, naam: String, vloei := 2.0) -> void:
	var w := (b - a).normalized()
	v.staf(a, b - w * 2.0, r, r * 0.84, "vest", "vest", {"vloei": vloei})
	v.staf(b - w * 1.4, b, r * 0.94, r * 0.90, "vest_d", "boord_" + naam, {"kl": _brei(V.RECHTS, 0.8)})

static func _knoop(v: V.Vat, q: Vector3) -> void:
	v.stempel(q, [".KKKKK.", "KkkkkkK", "KkdkdkK", "KkkkkkK", "KkdkdkK", ".KKKKK."], {"k": ["knoop", 2], "K": ["knoop", 4], "d": ["hout_d", 5]}, {"diep": 3.0})

## In de tuin met de waslijn hangt en valt het vest al (plekken/waslijntuin: vest, vestberg, vest_kat, vest_das). Deze twee horen daarbij en zijn met hetzelfde brei getekend.
const Brei := preload("res://plekken/waslijntuin/kleren.gd")

## Het ligt leeg op een hoopje, en dan gaat er langzaam een mouw omhoog, en wijst: naar links, naar het plein. 3 beeldjes. (0, 0) = middenonder.
static func wijst(k: int) -> Art.Plaat:
	var d := Brei.Doek.new(Brei.B, Brei.H)
	var c := Vector2(95, 120)
	var hoog := func(x: float) -> float: return 24.0 * pow(maxf(0.0, 1.0 - pow(x / 50.0, 2.0)), 0.55) * (0.86 + 0.14 * sin(x * 0.13 + 1.0))
	for x in range(int(c.x) - 50, int(c.x) + 51):
		var u := x + 0.5 - c.x
		var h: float = hoog.call(u)
		if h <= 0.5: continue
		var helling: float = (float(hoog.call(u + 1.5)) - float(hoog.call(u - 1.5))) / 3.0
		var bodem := c.y + 4.0 * sqrt(maxf(0.0, 1.0 - pow(u / 50.0, 2.0)))
		for y in range(floori(c.y - h), ceili(bodem)):
			var steek := posmod(floori(u), 4)
			var t := 2.6 + clampf(helling * 1.1, -1.2, 1.6) + (0.9 if c.y - y < 7.0 else 0.0) + (0.55 if (steek in [0, 3]) and posmod(y, 3) == 0 or (steek in [1, 2]) and posmod(y, 3) == 1 else 0.0) + (0.0 if posmod(floori(u / 8.0 + 100.0), 2) else 0.8)
			if y == floori(c.y - h): t -= 1.0
			d.zet(x, y, Brei.BOORD if y >= bodem - 5.0 else Brei.WOL, t if y < bodem - 5.0 else 1.9 + (1.1 if posmod(x, 3) == 0 else 0.0))
	for i in 2: Brei._knoop(d, c + Vector2([2.0, 24.0][i], [-10.0, -8.0][i]), 5.4)
	var q := c + Vector2(50.0, 1.0)                            # de andere mouw ligt in de sneeuw
	d.streep(q + Vector2(-8, -2), q + Vector2(9, 2), 11.0, Brei.WOL, 2.6, 1.8)
	d.streep(q + Vector2(11, 2), q + Vector2(15, 2.6), 11.0, Brei.BOORD, 2.0, 1.8)
	var s0 := c + Vector2(-32, -12)
	var elleboog: Vector2 = s0 + [Vector2(-14, 8), Vector2(-20, -4), Vector2(-16, -18)][k]
	var hand: Vector2 = elleboog + [Vector2(-17, 4), Vector2(-16, -12), Vector2(-19, -19)][k]
	d.streep(s0, elleboog, 12.0, Brei.WOL, 3.2, 1.8)
	d.streep(elleboog, hand, 11.0, Brei.WOL, 2.8, 1.8)
	var w := (hand - elleboog).normalized()
	d.streep(hand + w * 1.0, hand + w * 5.0, 11.4, Brei.BOORD, 2.0, 1.8)
	if k == 2: d.streep(hand + w * 7.0, hand + w * 13.0, 5.0, Brei.BOORD, 1.4, 1.2)      # de boord wordt een vinger
	var p = Brei.Spul.snij(Brei.Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.56))
	return Art.Plaat.new(p.img, p.dx - int(c.x), p.dy - int(c.y))

## `vest_das` van de waslijntuin, met zijn bril op: die draagt hij sinds hoofdstukje 7. Zelfde nulpunt.
static func das_bril(k: int) -> Art.Plaat:
	var p := uit_kast("plekken/waslijntuin/dingen", "vest_das#%d" % k)
	var t := Penseel.new(40, 20)
	for x: float in [14.6, 25.4]: t.ring(x, 10, 5.0, 5.0, 1.3, [Color("#D9534A")], {"toon": 0, "glad": true, "lijn": false})
	t.st([[18.6, 9], [21.6, 9]], 1.2, [Color("#D9534A")], {"toon": 0, "glad": true, "lijn": false})
	for q: Array in [[16, 7], [17, 8], [27, 7], [28, 8]]: t.stip([q], Color("#F7FCFF"))
	return stapel([[p, 0, 0], [van_beeld(t.klaar(false), 0, 0), -90, -60 + k]])

## Het vest als nest: een rand van wol waar het beest in ligt. Twee platen, `achter` en `voor`; het beest (houding slaapt) ertussen, op hetzelfde punt. `mouw` vouwt zich over hem heen.
static func nest(deel: String) -> Art.Plaat:
	var v := V.Vat.new()
	if deel == "mouw":
		v.draad([_w(21, 4, 3), _w(18, 13, 4), _w(10, 17, 5), _w(2, 15.5, 6.5)], 3.2, "vest", "vest", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if posmod(floori((q.dot(V.RECHTS) + 60.0) / 1.6), 2) == 0 else 0})
		v.staf(_w(1.4, 15.3, 6.6), _w(-0.8, 14.4, 7.0), 3.1, 2.9, "vest_d", "boord")
		return v.klaar()
	var rib := func(q: Vector3, _n: Vector3) -> Variant: return 1 if posmod(floori(atan2(q.z, q.x) * 14.0), 2) == 0 else 0
	v.ring(Vector3(0, 3.0, 0), 21.0, 3.9, "vest", "vest", {"kl": rib})
	v.ring(Vector3(0, 1.0, 0), 22.6, 2.4, "vest_d", "zoom", {"kl": rib})
	if deel == "achter": v.bus(Vector3(0, 0.6, 0), 0.5, 21.0, 21.0, "vest_d", "bodem", {"toon": 1})
	_mouw(v, _w(-20, 4.0, 8.0), _w(-29, 2.0, 13.0), 2.9, "l", 1.5)
	_knoop(v, _w(3.0, 5.4, 22.0))
	var p := v.klaar()
	var img: Image = p.img.duplicate()
	for y in img.get_height(): for x in img.get_width():
		if deel == "voor" and y + p.dy < 2: img.set_pixel(x, y, Color(0, 0, 0, 0))
	var uit := van_beeld(img, p.dx, p.dy)
	return stapel([[vlek(-3, 4, 68, 33), 0, 0], [uit, 0, 0]]) if deel == "achter" else uit

static func _mutsvorm(t: Penseel, x: float, y: float, s: float, z := 0.0, bij := 0.0) -> void:
	# de kleuren van de muts aan de waslijn: geel, met een paarse rand en een paars bolletje
	var wol := [Color("#FCE7A6"), Color("#F5C95C"), Color("#DDA63E"), Color("#B98436")]
	var paars := [Color("#C9B4EC"), Color("#AC95D8"), Color("#8E78BD"), Color("#735F9F")]
	t.vh([[x - 10 * s, y + 14 * s], [x - 9.4 * s, y + 6 * s], [x - 5.6 * s, y + 0.6 * s], [x + z, y - 1.4 * s], [x + 5.6 * s, y + 0.6 * s], [x + 9.4 * s, y + 6 * s], [x + 10 * s, y + 14 * s]], wol, {"toon": 1})
	for i in range(-3, 4): t.st([[x + i * 2.6 * s, y + (1.6 + absf(i) * 0.9) * s], [x + i * 2.9 * s, y + 13 * s]], 0.9, [wol[2]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.st([[x - 9 * s, y + 9 * s], [x - 4.5 * s, y + 7.4 * s], [x, y + 9 * s], [x + 4.5 * s, y + 7.4 * s], [x + 9 * s, y + 9 * s]], 1.3 * s, [Color("#FFFBF0")], {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.bk(x - 11 * s, y + 12.6 * s, x + 11 * s, y + 18 * s, paars, {"toon": 1, "rond": 2.2 * s})
	for i in range(-4, 5): t.st([[x + i * 2.5 * s, y + 13.4 * s], [x + i * 2.5 * s, y + 17 * s]], 0.9, [paars[2]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	t.ov(x + z + bij, y - 2.4 * s + absf(bij) * 0.3, 3.6 * s, 3.4 * s, paars, {"bol": true, "toon": 1})

## De muts is over Punt heen gevallen: je ziet alleen zijn voeten nog. (0, 0) = zijn voetpunt. 1 = hij beweegt.
static func muts_punt(k: int) -> Art.Plaat:
	var t := Penseel.new(64, 64)
	for x: float in [22.0 - k, 40.0 + k]: t.ov(x, 52.4, 5.0, 3.2, [Color("#F0CBB6"), Color("#E3B39C"), Color("#C4927F")], {"bol": true, "toon": 1})
	_mutsvorm(t, 31, 17 - k, 1.95, 1.0 - 2.0 * k)
	return op_grond(van_beeld(t.klaar(), -31, -50), -1, 2, 24, 7)

# ------------------------------------------------------------------------------------------ het feest

## De lange tafel, recht van voren: een wit kleed met een rood randje, vijf kommen, brood, en de pan van Koe in het midden. (0, 0) = midden onder de voorkant.
static func tafel(leeg := false) -> Art.Plaat:
	var v := V.Vat.new()
	var hg := 9.6
	for x: float in [-24.0, 24.0]: v.staf(_w(x, hg - 2.0, 4.0), _w(x, 0.6, 4.0), 0.95, 0.85, "hout_d", "poot%d" % x)
	v.doos(_w(0, hg, 0), Vector3(27.5, 0.8, 6.2), "room2", "kleed", {"as": ZO, "rond": 0.5})
	v.doos(_w(0, hg - 2.4, 6.1), Vector3(27.4, 2.3, 0.35), "room2", "val", {"as": ZO, "rond": 0.2, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if posmod(floori(q.x + 60.0), 7) == 0 else 0})
	for i in 14: v.bol(_w(-25.4 + i * 3.9, hg - 4.7, 6.3), Vector3(1.95, 1.3, 0.4), "stof_r", "rand", {"as": ZO})
	var l: Array = [[vlek(-4, 9, 84, 13), 0, 0], [v.klaar(), 0, 0]]
	if not leeg:
		var op := func(x: float, z: float) -> Vector2i:
			var q := v.naar(_w(x, hg + 0.8, z))
			return Vector2i(roundi(q.x), roundi(q.y))
		for q: Array in [[-21.0, 1.0], [-11.5, 2.2], [11.5, 2.2], [21.0, 1.0]]: l.append([Kok.kom("soep"), op.call(q[0], q[1]).x, op.call(q[0], q[1]).y])
		l.append([Kok.pan("soep"), op.call(0.0, -0.6).x, op.call(0.0, -0.6).y])
		var b := V.Vat.new()
		b.bol(_w(0, 1.4, 0), Vector3(3.6, 1.7, 1.9), "korst", "brood", {"as": ZO, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["deeg", 2] if posmod(floori(q.x * 0.9 + q.z * 0.4 + 20.0), 2) == 0 and q.y > 0.7 else 0})
		l.append([b.klaar(), op.call(-16.2, -2.6).x, op.call(-16.2, -2.6).y])
		l.append([b.klaar(), op.call(16.4, -2.6).x, op.call(16.4, -2.6).y])
	return stapel(l)

## Het tweede blad van Das: 0 een prop uit zijn jas, 1 half open, 2 open en gekreukt (leeg: het spel zet de letters erop).
static func blad(k: int) -> Art.Plaat:
	var papier := [Color("#FFFDF6"), Color("#FFF6E4"), Color("#EFE0CB"), Color("#D5C2B0"), Color("#B9A59A")]
	if k == 0:
		var t := Penseel.new(24, 22)
		t.vh([[5, 9], [9, 4], [15, 5], [19, 10], [18, 16], [12, 19], [6, 16]], papier, {"toon": 1})
		for q: Array in [[[9, 5], [11, 10], [7, 14]], [[11, 10], [18, 11]], [[11, 10], [13, 18]], [[15, 6], [14, 9]]]: t.st(q, 1.0, [papier[3]], {"toon": 0, "glad": true, "lijn": false, "op": true})
		return van_beeld(t.klaar(), -12, -12)
	var t := Penseel.new(60, 42)
	if k == 1: t.vh([[8, 12], [22, 6], [33, 10], [48, 5], [53, 24], [40, 32], [28, 28], [13, 34]], papier, {"toon": 1})
	else: t.vh([[4, 6], [20, 4], [38, 6], [56, 4], [55, 20], [57, 36], [38, 35], [21, 37], [3, 35], [5, 20]], papier, {"toon": 1})
	for q: Array in ([[[22, 6], [26, 18], [28, 28]], [[8, 12], [26, 18], [53, 24]], [[33, 10], [26, 18]], [[48, 5], [40, 20], [40, 32]]] if k == 1 else [[[20, 4], [22, 20], [21, 37]], [[38, 6], [37, 20], [38, 35]], [[5, 20], [22, 20], [37, 20], [55, 20]]]):
		t.st(q, 1.0, [papier[2]], {"toon": 0, "glad": true, "lijn": false, "op": true})
	return van_beeld(t.klaar(), -30, -21)

## De dooi: een druppel aan de onderkant van de sneeuw op een bord, die groeit, valt en spat. 4 beeldjes. (0, 0) = waar hij hangt.
static func drup(k: int) -> Art.Plaat:
	var kl := {"b": Color("#8FB8E0"), "l": Color("#D9ECFA"), "d": Color("#6A93C4")}
	match k:
		0: return van_beeld(Teken.vel([".b.", "blb"], kl).img, -1, 0)
		1: return van_beeld(Teken.vel([".b.", "blb", "blb", "bbd", ".d."], kl).img, -1, 0)
		2: return van_beeld(Teken.vel(["b..", ".b.", "blb", "blb", "bbd", ".d."], kl).img, -1, 16)
	return van_beeld(Teken.vel([".b...b.", "...b...", "b..l..b", ".bbbbb."], kl).img, -3, 42)

## Waar de staart over het plein veegde: een schone streep, met een randje sneeuw. (0, 0) = het midden.
static func streep() -> Art.Plaat:
	var img := Image.create_empty(132, 46, false, Image.FORMAT_RGBA8)
	for y in 46: for x in 132:
		var u := (x + 0.5) / 132.0
		var m := 12.0 + sin(u * PI) * 17.0
		var w := 8.6 * pow(sin(u * PI), 0.45)
		var d := (y + 0.5 - m) + (Ruis.wolk(x * 1.0, y * 2.0, 8.0, 3) - 0.5) * 3.0
		if absf(d) < w:
			var steen := Vector2i(floori((x + (5 if (y / 5) & 1 else 0)) / 10.0), y / 5)
			var c := Color("#CFC6CF").lerp(Color("#E2DAD6"), Ruis.punt(steen.x, steen.y, 4))
			if posmod(x + (5 if (y / 5) & 1 else 0), 10) == 0 or y % 5 == 4: c = Color("#B9B0C2")
			if d < -w + 2.0: c = Color("#A9B4CF")
			img.set_pixel(x, y, c)
		elif d >= w and d < w + 2.4: img.set_pixel(x, y, Color("#FFFFFF"))
	return van_beeld(img, -66, -23)

static func dingen() -> Dictionary:
	var d := {}
	for n in 2: d["vest_das_bril#%d" % n] = das_bril.bind(n)
	for n in 3: d["vest_wijst#%d" % n] = wijst.bind(n)
	for h in ["achter", "voor", "mouw"]: d["vestnest_" + h] = nest.bind(h)
	for n in 2: d["muts_punt#%d" % n] = muts_punt.bind(n)
	d["feesttafel"] = tafel
	d["feesttafel_leeg"] = tafel.bind(true)
	for n in 3: d["blad#%d" % n] = blad.bind(n)
	for n in 4: d["drup#%d" % n] = drup.bind(n)
	d["veegstreep"] = streep
	return d
