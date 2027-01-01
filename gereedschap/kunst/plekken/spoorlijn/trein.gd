# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het treintje van het dorp, als speelgoed: een gele locomotief, een rood rijtuig en een blauwe goederenwagon. Alles is langs x gebouwd (neus naar +x, onze kant is +z)
## en wordt aan het eind omgeklapt: in beeld rijdt hij naar linksvoor en is de zonkant naar ons toe. Het wiel komt uit voorwerpen/rijden.gd.
const Vorm := preload("res://kern/vorm.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Rijden := preload("res://voorwerpen/rijden.gd")
const Lente := preload("res://plekken/kippenhof/lente.gd")

const WIT: Array = Palet.WITHOUT
const ROOD: Array = Palet.ROOD
const BLAUW: Array = Palet.BLAUW
const GEEL := [Color("#FFEBAE"), Color("#FBDA80"), Color("#F2C55F"), Color("#DEA650"), Color("#BC8446")]
const TEAL := [Color("#8FC7BE"), Color("#6BA9A3"), Color("#4F8A88"), Color("#3E6F72"), Color("#34595F")]
const DONKER := Color("#55506A")

## Waar elk deel staat, langs de trein, in voxels vanaf het voetpunt (het midden van de locomotief).
const RIJTUIG := -31
const WAGON := -60

static func _wielen(v: Array, xs: Array, y: float, r: float, k: int) -> void:
	for x in xs: Rijden.wiel(v, x, y, 5, r, ROOD[2], 2, 6 if r > 4.0 else 4, GEEL[1], -k * TAU / 24.0 * (1.0 if r > 4.0 else 1.6))

## De locomotief. k: stand van de wielen (0 tot 3). nacht: licht in het hok.
static func _loco(k: int, nacht: bool) -> Array:
	var v: Array = []
	Vorm.bx(v, -16, 4, -5, 33, 4, 10, TEAL[4])
	_wielen(v, [-9, 2], 5.0, 5.0, k)
	_wielen(v, [12], 3.2, 3.2, k)
	# de drijfstang gaat met de wielen rond
	var g := -k * TAU / 4.0 + 0.6
	var sx := roundi(cos(g) * 2.4)
	var sy := roundi(sin(g) * 2.4)
	Vorm.bx(v, -9 + sx, 5 + sy, 7, 12, 1, 1, Palet.STEEN[1])
	for x in [-9, 2]: Vorm.bx(v, x + sx, 4 + sy, 7, 2, 2, 1, Palet.STEEN[3])
	# de plank boven de wielen
	Vorm.bx(v, -16, 10, -7, 33, 1, 15, ROOD[3])
	Vorm.bx(v, -16, 10, 7, 33, 1, 1, GEEL[1])
	# de ketel, met banden en een donkere rookkast voorop
	for x in range(-6, 15):
		for y in range(-7, 8):
			for z in range(-7, 8):
				var d := Vector2(y, z).length()
				if d > 6.3 or (d < 4.8 and x < 14): continue
				var c: Color = GEEL[2]
				if x in [-1, 5]: c = TEAL[2]
				elif x > 9: c = TEAL[3]
				if x == 14: c = TEAL[4] if d > 5.2 else (Palet.STEEN[3] if d > 4.0 else (TEAL[2] if d > 1.2 and not (absi(y) == absi(z)) else GEEL[1]))
				v.append({"x": x, "y": 17 + y, "z": z, "k": c})
	# schoorsteen, dom en belletje
	for j in 11:
		var r: float = [2.2, 2.2, 2.2, 2.4, 2.9, 3.5, 3.9, 4.0, 3.6, 3.9, 3.9][j]
		Vorm.cil(v, 11, 22 + j, 0, r, 1, GEEL[1] if j in [3, 9] else (TEAL[3] if j < 8 else TEAL[2]))
	Vorm.cil(v, 11, 32, 0, 2.5, 1, DONKER)
	Vorm.ell(v, 2, 22.5, 0, 2.7, 3.6, 2.7, Color("#E39A6A"), {"ymin": 21})
	Vorm.bx(v, 2, 26, 0, 1, 1, 1, GEEL[0])
	Vorm.ell(v, -3, 24.0, 0, 1.6, 1.8, 1.6, GEEL[1], {"ymin": 22})
	# de lamp en de rode bumper
	Vorm.bx(v, 14, 23, -2, 3, 5, 5, TEAL[2])
	Vorm.bx(v, 17, 24, -1, 1, 3, 3, Palet.LICHT)
	Vorm.bx(v, 16, 4, -8, 2, 5, 17, ROOD[2])
	Vorm.verf(v, 17, 17, 4, 4, -8, 8, ROOD[3])
	for z in [-6, 4]:
		Vorm.bx(v, 18, 5, z, 1, 2, 2, Palet.STEEN[4])
		Vorm.bx(v, 19, 4, z - 1, 1, 4, 4, Palet.STEEN[1])
	# het hok van de machinist
	var ruit: Color = Palet.LICHT if nacht else BLAUW[1]
	for y in range(11, 27):
		for x in range(-16, -6):
			var gat := x > -15 and x < -8 and y > 17 and y < 25
			var rand := x > -16 and x < -7 and y > 16 and y < 26
			v.append({"x": x, "y": y, "z": 7, "k": (ruit if (x + y) % 5 > 1 or nacht else BLAUW[0]) if gat else (WIT[0] if rand else GEEL[2])})
			v.append({"x": x, "y": y, "z": -7, "k": GEEL[3]})
		for z in range(-7, 8):
			v.append({"x": -6, "y": y, "z": z, "k": ruit if y > 19 and y < 25 and absi(z) in range(2, 6) else GEEL[2]})
			v.append({"x": -16, "y": y, "z": z, "k": GEEL[3]})
	Vorm.verf(v, -16, -6, 12, 12, 7, 7, TEAL[2])
	_dak(v, -18, -4, 27, 9, TEAL)
	return v

## Een bol dak van x0 tot x1, op hoogte y.
static func _dak(v: Array, x0: int, x1: int, y: int, half: int, rij: Array) -> void:
	for x in range(x0, x1 + 1):
		for z in range(-half, half + 1):
			var h := y + roundi(2.6 * sqrt(maxf(0.0, 1.0 - pow(float(z) / (half + 0.5), 2.0))))
			Vorm.bx(v, x, h - 1, z, 1, 2, 1, rij[1] if x > x0 and x < x1 and absi(z) < half else rij[2])

static func _onderstel(v: Array, k: int, half := 12) -> void:
	Vorm.bx(v, -half, 4, -5, half * 2 + 1, 3, 10, TEAL[4])
	_wielen(v, [-half + 5, half - 4], 3.4, 3.4, k)
	Vorm.bx(v, half + 1, 5, -1, 4, 2, 2, DONKER)                         # de koppeling, naar voren

## Het rode rijtuig: drie ramen met gordijntjes.
static func _rijtuig(k: int, nacht: bool) -> Array:
	var v: Array = []
	_onderstel(v, k)
	for y in range(7, 24):
		for x in range(-12, 13):
			var c: Color = ROOD[2] if y < 13 else WIT[0]
			if y == 7: c = ROOD[3]
			elif y in [13, 23]: c = GEEL[1]
			var m := posmod(x + 12, 8)
			if y > 14 and y < 22 and m > 0 and m < 8:
				c = Palet.LICHT if nacht else (BLAUW[0] if (x + y) % 6 < 2 else BLAUW[1])
				if (m in [1, 7] and y > 16) or y == 21: c = ROOD[1]
			if y > 7 and y < 13 and m == 0: c = ROOD[3]
			v.append({"x": x, "y": y, "z": 7, "k": c})
			v.append({"x": x, "y": y, "z": -7, "k": WIT[1]})
		for z in range(-6, 7):
			var c: Color = ROOD[2] if y < 13 else (GEEL[1] if y in [13, 23] else WIT[0])
			if absi(z) < 3 and y > 8 and y < 22: c = ROOD[3] if y < 14 else (Palet.LICHT if nacht else BLAUW[2])
			for x in [-12, 12]: v.append({"x": x, "y": y, "z": z, "k": c})
	_dak(v, -14, 14, 24, 9, [WIT[0], Color("#F0E3CF"), Color("#D9C8B2"), Color("#BDAA98")])
	return v

const WH := 14                   ## de halve lengte van de laatste wagon

## De laatste wagon: blauwe planken met een brede schuifdeur. Open: de deur staat naar achteren, en voorin zie je de vloer met stro. Daar staan de kist en de zak.
static func _wagon(k: int, open: bool) -> Array:
	var v: Array = []
	_onderstel(v, k, WH)
	for y in range(7, 24):
		for x in range(-WH, WH + 1):
			var c: Color = BLAUW[3] if posmod(x, 4) == 0 else BLAUW[2]
			if y in [7, 23] or x in [-WH, WH]: c = WIT[0]
			if x >= 0 and x < WH - 1 and y > 7 and y < 22:
				if open: continue
			v.append({"x": x, "y": y, "z": 7, "k": c})
		for z in range(-6, 7):
			for x in [-WH, WH]: v.append({"x": x, "y": y, "z": z, "k": WIT[0] if y in [7, 23] else (BLAUW[3] if posmod(z, 4) == 0 else BLAUW[2])})
	if open:
		for x in range(-1, WH):
			for y in range(8, 23): v.append({"x": x, "y": y, "z": -2, "k": Palet.GROT[5] if posmod(x, 4) == 0 else Palet.GROT[4]})
			for z in range(-2, 7): v.append({"x": x, "y": 7, "z": z, "k": [GEEL[2], GEEL[3], GEEL[4]][Ruis.heel(x, z, 3) % 3]})
			if x % 3 != 1: v.append({"x": x, "y": 8, "z": -1, "k": GEEL[3]})
		for y in range(8, 23): for x in [-1, WH - 1]: Vorm.bx(v, x, y, -1, 1, 1, 8, Palet.GROT[4])
	# de deur zelf, aan een rail
	var dx := -WH if open else 0
	for x in range(0, 14):
		for y in range(8, 22):
			var rand := x in [0, 13] or y in [8, 21]
			var kruis := absf(x - (y - 8.5)) < 0.9 or absf(x - (21.5 - y)) < 0.9
			v.append({"x": dx + x, "y": y, "z": 8, "k": WIT[0] if rand or kruis else BLAUW[1]})
	Vorm.bx(v, -WH, 22, 8, WH * 2 + 1, 1, 1, DONKER)
	Vorm.bx(v, dx + 12, 14, 9, 1, 2, 1, GEEL[1])
	_dak(v, -WH - 2, WH + 2, 24, 9, BLAUW.slice(2))
	# het rode lampje achterop
	Vorm.bx(v, -WH - 2, 18, 4, 1, 3, 2, ROOD[2])
	return v

static func _schuif(v: Array, dx: int, dy := 0) -> Array:
	for q in v:
		q["x"] += dx
		q["y"] += dy
	return v

## De trein die staat: locomotief en rijtuig. Met zijn schaduw erin, want die rijdt mee.
static func trein(p := {}) -> Art.Plaat:
	var n: bool = p.get("nacht", false)
	return Lente.met_schaduw(Vorm.draai(_loco(0, n) + _schuif(_rijtuig(0, n), RIJTUIG)))

static func wagon(p := {}) -> Art.Plaat: return Lente.met_schaduw(Vorm.draai(_wagon(0, not p.get("dicht", false))))

## De laatste wagon die er alleen vandoor gaat, met de deur open. 0 tot 3: de wielen draaien. Voetpunt: dat van `wagon`.
static func wagonrijdt(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v := Vorm.draai(_wagon(k, true))
	var l := [[Lente.schaduw(v), 0, 0], [Art.bak(v.filter(func(q): return q["y"] <= 7)), 0, 0], [Art.bak(v.filter(func(q): return q["y"] >= 7)), 0, [0, -1, 0, -1][k]]]
	if p.get("sjaal", false): l.append([wimpel(k), -12, -18])
	return Lente.stapel(l)

## Een lange gestreepte sjaal die uit de open deur achter de wagon aan wappert, naar linksvoor. 0 tot 3: hij golft. Nulpunt: de deur.
static func wimpel(k: int) -> Art.Plaat:
	const LANG := 74
	var kl := [[Color("#8CC6E4"), Color("#6CAFD5"), Color("#5B90C2")], [Color("#FFFFFF"), Color("#F1F9FD"), Color("#D0D5E8")]]
	var img := Lente.leeg(80, 66)
	for x in LANG:
		var m := 10.0 + x * 0.40 + sin(x * 0.17 - k * TAU / 4.0) * (0.6 + x * 0.055)
		for y in range(floori(m - 4.5), ceili(m + 4.5) + 1):
			var d := absf(y - m)
			if d > 4.2 or (x > LANG - 5 and posmod(y, 2) == 1): continue
			var s: Array = kl[posmod(x / 7, 2)]
			Lente.stip(img, 79 - x, y, Color("#3F657C") if d > 3.3 else (s[0] if y < m - 1.3 else (s[2] if y > m + 1.5 else s[1])))
	return Art.Plaat.new(img, -79, -10)

## De hele trein onderweg, met de deur dicht. 0 tot 3: de wielen draaien, de stoom waait naar achteren. Voetpunt: dat van `trein`.
static func rijdt(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var n: bool = p.get("nacht", false)
	var l := [[null, 0, 0]]
	var alles: Array = []
	var i := 0
	for d in [[_wagon(k, false), WAGON, 7], [_rijtuig(k, n), RIJTUIG, 7], [_loco(k, n), 0, 10]]:
		# de wielen blijven op het spoor, de bak erboven veert
		var onder: Array = []
		var bak: Array = []
		for q in Vorm.draai(_schuif(d[0], d[1])):
			if q["y"] <= d[2]: onder.append(q)
			if q["y"] >= d[2]: bak.append(q)
			alles.append(q)
		l.append([Art.bak(onder), 0, 0])
		l.append([Art.bak(bak), 0, [0, -1, 0, -1][(k + i) % 4]])
		i += 1
	l[0][0] = Lente.schaduw(alles)
	l.append([stoom({"beeld": k, "n": 4, "ver": true}), -22, 11 - 64])
	return Lente.stapel(l)

## Wolkjes uit de schoorsteen. Staat hij stil, dan gaan ze recht omhoog; rijdt hij (`ver`), dan waaien ze naar rechtsachter. Voetpunt: de top van de schoorsteen.
static func stoom(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var n: int = p.get("n", 6)
	var ver: bool = p.get("ver", false)
	const B := 130
	const H := 86
	var m := Vector2(20, H - 4)
	var bol: Array = []
	var m_ := 4 if ver else 3
	for i in m_:
		var t := fposmod((k / float(n) + i) / m_, 1.0)
		var r := (2.6 + (11.0 if ver else 8.0) * sqrt(t)) * (1.0 if t < 0.72 else maxf(0.0, 1.0 - (t - 0.72) * 3.2))
		var q := m + (Vector2(96.0 * t, -58.0 * t - 14.0 * sin(t * PI)) if ver else Vector2(50.0 * t + sin(t * 7.0 + i) * 1.5, -56.0 * t))
		if r < 1.6: continue
		for w in [[0.0, 0.0, 1.0], [-0.75, 0.25, 0.66], [0.8, 0.15, 0.7], [0.15, -0.6, 0.62]]: bol.append(Vector3(q.x + w[0] * r, q.y + w[1] * r, r * w[2]))
	var img := Lente.leeg(B, H)
	for y in H:
		for x in B:
			var d := -9.0
			var laag := 0.0
			var rand := 9.0
			for q: Vector3 in bol:
				var a := 1.0 - Vector2(x - q.x, y - q.y).length() / q.z
				if a > d:
					d = a
					rand = a * q.z
					laag = (y - q.y) / q.z - (x - q.x) / q.z * 0.5
			if d < 0.0: continue
			img.set_pixel(x, y, Color("#BFC6DA") if rand < 1.0 else (Color("#DCE3EF") if laag > 0.42 else (Color("#F0F4FA") if laag > 0.0 else Color("#FFFFFF"))))
	return Art.Plaat.new(img, -int(m.x), -int(m.y))

## Een rookwolk zo rond als een o, uit de fluit van de trein. 0 klein, 1 groter, 2 groot en dun.
static func rookring(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var r: float = [9.0, 14.0, 19.0][k]
	var dik: float = [4.4, 5.0, 4.2][k]
	var n := int(r + dik) + 3
	var img := Lente.leeg(n * 2 + 1, n * 2 + 1)
	for y in range(-n, n + 1):
		for x in range(-n, n + 1):
			var g := atan2(y, x)
			var l := Vector2(x, y * 1.06).length()
			var d := dik * (0.86 + 0.20 * sin(g * 7.0 + k))                      # bolletjes langs de ring
			var a := absf(l - r)
			if a > d: continue
			var laag := (float(y) / (r + dik)) * 0.9 + (0.3 if l < r else -0.1) * signf(-y)
			img.set_pixel(x + n, y + n, Color("#BFC6DA") if a > d - 1.0 else (Color("#DCE3EF") if laag > 0.45 else (Color("#F0F4FA") if laag > 0.0 else Color.WHITE)))
	return Art.Plaat.new(img, -n, -n)
