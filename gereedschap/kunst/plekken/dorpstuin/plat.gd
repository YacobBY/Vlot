# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat in de tuin plat getekend is: de roos, de bloem en het ding met het lontje, de vis met de hoed van Vos, de kringen, de maan, en de haan die hangt waar zij hoort.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Dier := preload("res://kern/dier.gd")
const Plaatwerk := preload("res://plekken/dashuis/plaatwerk.gd")

const OOG := Color("#4A3F47")
const GROEN := [Color("#BFE08E"), Color("#9CCB7C"), Color("#7DB46E"), Color("#5E9A66"), Color("#47805E")]
const ROZEROOD := [Color("#F7A99C"), Color("#EC7E74"), Color("#D95C5C"), Color("#B94452"), Color("#8F3549")]

## Een steel met twee blaadjes, van (x, onder) omhoog tot `top`.
static func _steel(t: Penseel, x: float, onder: float, top: float) -> void:
	t.st([[x + 1.0, onder], [x - 0.6, (onder + top) * 0.5 + 4.0], [x, top]], 2.6, GROEN, {"toon": 3})
	t.ov(x - 7.5, onder - 12.0, 7.0, 3.4, GROEN, {"hoek": 28.0, "bol": true, "toon": 2})
	t.ov(x + 7.5, onder - 17.0, 7.0, 3.4, GROEN, {"hoek": -28.0, "bol": true, "toon": 2})

static func roos(_p := {}) -> Art.Plaat:
	var t := Penseel.new(40, 62)
	_steel(t, 20, 61, 26)
	for h in [-55.0, 0.0, 55.0]: t.ov(20 + h * 0.13, 28 - absf(h) * 0.05, 2.4, 5.0, GROEN, {"hoek": h, "toon": 3})
	t.ov(20, 17, 13.5, 11.5, ROZEROOD, {"toon": 3})
	t.ov(10.0, 17, 6.6, 9.4, ROZEROOD, {"toon": 2, "hoek": -16.0, "bol": true})
	t.ov(30.0, 17, 6.6, 9.4, ROZEROOD, {"toon": 2, "hoek": 16.0, "bol": true})
	t.ov(20, 23, 10.4, 6.6, ROZEROOD, {"toon": 2, "bol": true})
	t.ov(20, 11.5, 9.6, 7.4, ROZEROOD, {"toon": 2})
	t.ov(20, 11.5, 7.2, 5.2, ROZEROOD, {"toon": 4, "lijn": false})
	t.ov(21, 12.5, 6.0, 4.4, ROZEROOD, {"toon": 2, "lijn": false})
	t.ov(20, 11.4, 3.8, 2.8, ROZEROOD, {"toon": 4, "lijn": false})
	t.ov(20.8, 12.2, 2.4, 1.7, ROZEROOD, {"toon": 1, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -21, -59)

static func bloem(_p := {}) -> Art.Plaat:
	var t := Penseel.new(44, 64)
	_steel(t, 22, 63, 24)
	for ring in 2:
		for i in 8:
			var h := 360.0 * (i + ring * 0.5) / 8.0
			var d := Vector2.from_angle(deg_to_rad(h)) * (12.2 - ring * 1.6)
			t.ov(22 + d.x, 20 + d.y, 6.4, 3.9, Palet.ROZE, {"hoek": h, "toon": 2 - ring, "bol": ring == 1})
	t.ov(22, 20, 6.4, 6.4, Palet.GEEL, {"bol": true, "toon": 3})
	t.stip([[20, 18], [23, 17], [25, 20], [21, 22], [18, 21], [24, 23]], Palet.GEEL[4])
	return Art.Plaat.new(t.klaar(), -23, -61)

## Een rond paars ding met gele stippen en een lontje dat knettert. Hij groeit op dezelfde steel als de bloem. beeld 0..2: de vonk.
static func boem(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(50, 78)
	const P := [Color("#B9A3E0"), Color("#9179C6"), Color("#7560AC"), Color("#5E4C92"), Color("#4A3C78")]
	_steel(t, 24, 77, 48)
	for h in [-62.0, -22.0, 22.0, 62.0]: t.ov(24 + h * 0.16, 48 - absf(h) * 0.06, 2.8, 6.4, GROEN, {"hoek": h, "toon": 2})
	t.ov(24, 35, 15.4, 15.0, P, {"bol": true, "toon": 2})
	for q in [[15, 32, 2.6], [25, 40, 2.8], [33, 33, 2.4], [22, 27, 2.2], [14, 42, 2.0], [32, 44, 2.0], [32, 24, 1.8]]: t.ov(q[0], q[1], q[2], q[2], Palet.GEEL, {"toon": 1 if q[0] > 20 else 2, "lijn": false, "glad": true, "op": true})
	t.bk(19, 17, 29, 23, [P[1], P[3], P[4]], {"rond": 1.5, "toon": 1})
	t.slinger([[24, 18], [25, 12], [31, 9], [35, 13], [39, 10]], 2.0, Palet.HOUT, {"toon": 1})
	var r: float = [5.6, 7.4, 6.4][k]
	for i in 8:
		var h := TAU * i / 8.0 + k * 0.4
		var d := Vector2.from_angle(h) * (r if i % 2 == 0 else r * 0.62)
		t.st([[40, 9], [40 + d.x, 9 + d.y]], 1.5, [Palet.VUUR], {"toon": 0, "lijn": false, "glad": true})
	t.ov(40, 9, 3.0, 3.0, [Palet.LICHT], {"toon": 0, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -25, -75)

const HOED := [Color("#B9CC8A"), Color("#93AC70"), Color("#76915F"), Color("#5D7753"), Color("#495F48")]

## De hoed van Vos: groen vilt met een rode band en een veer. Het midden van de rand ligt op (x, y).
static func _hoed(t: Penseel, x: float, y: float, h := -9.0) -> void:
	var k := tan(deg_to_rad(h))
	t.slinger([[x + 6, y - 8], [x + 13, y - 17], [x + 20, y - 20]], 2.6, Palet.ROOD, {"toon": 1})
	t.ov(x, y, 16.0, 4.4, HOED, {"hoek": h, "toon": 2})
	t.vh([[x - 9, y - 1 - k * 9], [x - 8, y - 14 - k * 8], [x - 3, y - 17], [x + 1, y - 15], [x + 5, y - 17 + k * 5], [x + 9, y - 13 + k * 9], [x + 10, y - 1 + k * 10]], HOED, {"toon": 1})
	t.st([[x - 9, y - 3.5 - k * 9], [x + 10, y - 3.5 + k * 10]], 3.4, Palet.ROOD, {"toon": 2, "lijn": false, "op": true})

## Een vis met een hoed op, half boven water. beeld 0..3: hij dobbert, en knippert een keer.
static func vis(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var op: int = [0, 1, 2, 1][k]
	const V := [Color("#FFD79A"), Color("#F8B266"), Color("#EC8F52"), Color("#D26F4C"), Color("#A9554A")]
	var t := Penseel.new(84, 74)
	t.schuif = Vector2(0, -op)
	t.vh([[20, 60], [6, 44], [3, 36], [9, 35], [15, 40], [18, 32], [24, 31], [25, 40], [26, 56]], V, {"toon": 3})
	t.st([[10, 40], [19, 52]], 1.2, V, {"toon": 2, "lijn": false, "op": true})
	t.st([[21, 36], [22, 50]], 1.2, V, {"toon": 2, "lijn": false, "op": true})
	t.ov(45, 55, 25, 20, V, {"bol": true, "toon": 2})
	t.ov(50, 66, 20, 11, V, {"toon": 0, "op": true, "glad": true})
	for q in [[33, 46], [41, 43], [31, 55], [39, 52], [36, 61]]: t.ring(q[0], q[1], 4.0, 3.6, 1.1, V, {"van": -70, "tot": 80, "toon": 3, "lijn": false, "glad": true})
	t.ov(40, 60, 6.6, 4.0, V, {"hoek": 28.0, "toon": 3})
	t.ov(57, 48, 5.8, 6.2, Palet.WITHOUT, {"toon": 0})
	if k == 2: t.st([[53, 49], [57, 50.5], [61, 49]], 1.6, [OOG], {"toon": 0, "lijn": false, "glad": true})
	else:
		t.ov(58.5, 48.8, 3.2, 3.8, [OOG], {"toon": 0, "lijn": false, "glad": true})
		t.stip([[59, 46], [60, 46], [59, 47]], Color.WHITE)
	if k == 2: for x in range(52, 63): for y in range(43, 54): if Vector2((x - 57) / 5.6, (y - 48) / 6.0).length() < 1.0 and not (y == 49 or (y == 50 and x > 53 and x < 61)): t.stip([[x, y]], V[1])
	t.ov(70, 57, 3.6, 2.6, [V[1], V[3], V[4]], {"toon": 1})                 # de mond
	t.st([[63, 62], [69, 60]], 1.2, [V[3]], {"toon": 0, "lijn": false, "glad": true})
	t.ov(61, 57, 2.4, 1.6, [Color("#F59A84")], {"toon": 0, "lijn": false, "glad": true, "op": true})      # een blos
	_hoed(t, 46, 37, -8.0)
	var img := t.klaar()
	# het water staat tot halverwege zijn buik: wat eronder zit haalt het weg, en er lopen kringen om hem heen
	for y in range(50, 74):
		for x in 84:
			var q := Vector2((x - 42) / 31.0, (y - 62) / 5.0)
			if y > 62 + 5.0 * sqrt(maxf(0.0, 1.0 - q.x * q.x)) - 1.0 or y > 66: img.set_pixel(x, y, Color(0, 0, 0, 0))
	for ring in 2:
		var rx := 33.0 + ring * 7.0 + (k % 2) * 1.5
		var ry := 6.4 + ring * 1.6
		for i in 220:
			var h := TAU * i / 220.0
			if ring == 1 and posmod(i + k * 9, 44) > 26: continue
			var x := roundi(42 + cos(h) * rx)
			var y := roundi(63 + sin(h) * ry)
			if x < 0 or x >= 84 or y < 0 or y >= 74 or (sin(h) < 0.1 and img.get_pixel(x, y).a > 0.0): continue
			img.set_pixel(x, y, Color("#FFF1E6") if ring == 0 else Color("#DCD0EA"))
	return Art.Plaat.new(img, -42, -63)

## Kringen in het water waar straks iets uit klimt, met bellen in het midden. beeld 0..3.
static func kringen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(106, 50, false, Image.FORMAT_RGBA8)
	for ring in 4:
		var t := (ring + k / 4.0) / 4.0
		var rx := 8.0 + 43.0 * t
		for i in 300:
			var h := TAU * i / 300.0
			if t > 0.45 and posmod(i + ring * 31, 60) > 64.0 - 46.0 * t: continue
			var x := roundi(53 + cos(h) * rx)
			var y := roundi(25 + sin(h) * rx * 0.44)
			img.set_pixel(x, y, Color("#FFF6EC") if t < 0.5 else (Color("#EAD9E6") if t < 0.8 else Color("#CFC4E4")))
			if t < 0.35: img.set_pixel(x, y + 1, Color("#CFC4E4"))
	var bel := [[[47, 24, 3.4], [57, 21, 2.4], [54, 28, 4.0]], [[46, 22, 4.2], [58, 20, 3.2], [55, 27, 2.0]], [[48, 24, 2.0], [57, 19, 4.0], [52, 27, 3.0], [61, 26, 2.0]], [[50, 20, 3.2], [45, 26, 2.4], [56, 27, 3.8]]]
	for b in bel[k]:
		for y in range(-6, 7):
			for x in range(-6, 7):
				var d := Vector2(x, y).length()
				if d > float(b[2]): continue
				var c := Color("#9AA0D6") if d > float(b[2]) - 1.0 else Color("#D9D2EE")
				if Vector2(x - 1, y + 1).length() < float(b[2]) * 0.34: c = Color("#FFFDF6")
				img.set_pixel(int(b[0]) + x, int(b[1]) + y, c)
	return Art.Plaat.new(img, -53, -25)

## Een gebreid mutsje, zo klein als een ei.
static func muts(_p := {}) -> Art.Plaat:
	var kl := {"t": Palet.MINT[3], "T": Palet.MINT[4], "l": Palet.MINT[1], "y": Palet.GEEL[1], "Y": Palet.GEEL[3], "n": Color("#3F6A66"), "N": Color("#96683E")}
	return Teken.vel([".......NNN......", "......NyyYN.....", "......NyYYN.....", "......nNNNn.....", "....nnltttnn....", "...nltttttTTn...", "..nltyyyyyyTTn..", "..nlyYyYyYyYTn..", ".nlttttttttTTTn.", ".nltttttttttTTn.", "NyyyyyyyyyyyyyYN", "NyYyYyYyYyYyYyYN", ".NNNNNNNNNNNNNN."], kl)

const R_MAAN := 19

static func _gloed(img: Image, m: Vector2, r: float) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var d := Vector2(x + 0.5, y + 0.5).distance_to(m)
			if d < r + 7.0: img.set_pixel(x, y, Color(1.0, 0.95, 0.80, 0.30))
			elif d < r + 14.0: img.set_pixel(x, y, Color(1.0, 0.95, 0.80, 0.15))

## De volle maan, met een krans van licht.
static func maan(p := {}) -> Art.Plaat:
	var r: float = p.get("straal", R_MAAN)
	var b := int(r * 2 + 30)
	var img := Image.create_empty(b, b, false, Image.FORMAT_RGBA8)
	var m := Vector2(b, b) / 2.0
	_gloed(img, m, r)
	for y in b:
		for x in b:
			var q := (Vector2(x + 0.5, y + 0.5) - m) / r
			if q.length() > 1.0: continue
			var c: Color = Palet.LICHT
			if (q - Vector2(0.30, -0.26)).length() > 1.06: c = Color("#F6DE9C")
			for v: Array in [[-0.34, -0.30, 0.24], [0.30, 0.10, 0.30], [-0.20, 0.44, 0.20], [0.44, -0.46, 0.15], [-0.62, 0.12, 0.13], [0.16, 0.66, 0.12], [0.02, -0.62, 0.10]]:
				var d := (q - Vector2(v[0], v[1])).length()
				if d < float(v[2]): c = Color("#F2D48C") if (q - Vector2(v[0], v[1])).dot(Vector2(0.7, -0.7)) < float(v[2]) * 0.45 else Color("#FFF3C8")
			img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -b / 2, -b / 2)

## De haan, in de lucht waar de maan hoort. 0 hij hangt daar maar, 1 hij haalt adem, 2 en 3 hij kraait.
static func haan(p := {}) -> Art.Plaat:
	var d = Dier.laad("haan")
	var q: Art.Plaat = d.plaat(["schrikB", "kraaiM", "kraaitA", "kraaitB"][int(p.get("beeld", 0))], 3)
	var b := R_MAAN * 2 + 46
	var img := Image.create_empty(b, b, false, Image.FORMAT_RGBA8)
	_gloed(img, Vector2(b, b) / 2.0, R_MAAN + 8.0)
	return Plaatwerk.stapel([[Art.Plaat.new(img, -b / 2, -b / 2), 0, 0], [q, 2, 24]])

const ZINK := [Color("#E4EDF4"), Color("#C2D2E0"), Color("#9FB4C8"), Color("#7C93AC"), Color("#5F748E")]

## Een zinken gieter, van opzij. 0 staat, 1 en 2 hij giet (er is niemand die hem vasthoudt), 3 hij staat weer, en er is iets opgekomen.
static func gieter(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var t := Penseel.new(64, 54)
	var h := deg_to_rad(34.0) if k in [1, 2] else 0.0
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x - 18, y - 30).rotated(h) + Vector2(20, 30 if h == 0.0 else 22)
		return [q.x, q.y]
	t.slinger([om.call(9, 36), om.call(2, 32), om.call(3, 22), om.call(11, 21)], 2.4, ZINK, {"toon": 3})
	t.st([om.call(27, 38), om.call(42, 22)], 3.6, ZINK, {"toon": 2})
	t.vh([om.call(38, 23), om.call(44, 27), om.call(48, 20), om.call(41, 15)], ZINK, {"toon": 1})
	t.vh([om.call(10, 21), om.call(28, 21), om.call(30, 44), om.call(8, 44)], ZINK, {"toon": 2})
	t.vh([om.call(10, 21), om.call(15, 21), om.call(14, 44), om.call(8, 44)], ZINK, {"toon": 3, "lijn": false, "glad": true})
	t.st([om.call(23, 24), om.call(24, 41)], 1.6, ZINK, {"toon": 0, "lijn": false, "glad": true})
	for y: float in [27.0, 39.0]: t.st([om.call(9.6, y), om.call(28.6, y)], 1.3, ZINK, {"toon": 3, "lijn": false, "glad": true})
	t.slinger([om.call(12, 21), om.call(14, 12), om.call(23, 11), om.call(26, 21)], 2.4, ZINK, {"toon": 3})
	var img := t.klaar()
	if h != 0.0:                                                       # een boogje druppels
		for i in 9:
			var u := fposmod(i / 9.0 + k * 0.06, 1.0)
			for q in [[49 + u * 9.0, 36 + u * u * 17.0], [47 + u * 6.0, 39 + u * u * 14.0]]:
				for d in 2: if int(q[1]) + d < 54: img.set_pixel(int(q[0]), int(q[1]) + d, Color("#E2F0FA") if d == 0 else Color("#9CC4E4"))
	if k == 3:
		var n := Penseel.new(64, 54)
		for q in [[50, 36, Palet.ROZE], [57, 40, Palet.GEEL], [45, 41, Palet.LILA]]:
			n.st([[q[0], 51], [q[0], q[1]]], 1.6, GROEN, {"toon": 3})
			for i in 5: n.ov(q[0] + cos(TAU * i / 5.0) * 2.6, int(q[1]) + sin(TAU * i / 5.0) * 2.6, 1.9, 1.9, q[2], {"toon": 1, "lijn": false})
			n.ov(q[0], q[1], 1.5, 1.5, Palet.GEEL, {"toon": 3, "lijn": false})
		img.blend_rect(n.klaar(), Rect2i(0, 0, 64, 54), Vector2i.ZERO)
	return Art.Plaat.new(img, -21, -45)

## Een vuurvliegje: een puntje dat aangaat, uitgaat en een eindje verder weer aangaat.
static func vuurvlieg(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(22, 20, false, Image.FORMAT_RGBA8)
	var m: Vector2i = [Vector2i(5, 10), Vector2i(8, 7), Vector2i(12, 6), Vector2i(15, 9), Vector2i(12, 12), Vector2i(8, 12)][k]
	var sterk: float = [0.5, 1.0, 1.0, 0.6, 0.2, 0.3][k]
	for y in range(-4, 5):
		for x in range(-4, 5):
			var d := Vector2(x, y).length()
			if d < 4.3: img.set_pixel(m.x + x, m.y + y, Color(1.0, 0.92, 0.60, (0.34 if d < 2.6 else 0.14) * sterk))
	if sterk > 0.4: for q: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: img.set_pixelv(m + q, Palet.LICHT)
	return Art.Plaat.new(img, -10, -7)
