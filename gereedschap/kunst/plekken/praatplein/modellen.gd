# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het praatplein: de klokkentoren, het cafe, de fontein, de telefooncel, en wat er onder het zeil staat.
## Alles met een voorkant kijkt naar +z (linksonder); met "om": true naar +x (rechtsonder), in het licht.
## De hulpjes _plat, _raam en de luifel komen van de markt van Leesspel (zelfde licentie, GPL-3.0).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Glad := preload("glad.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const STEEN: Array = [Color("#F0B58F"), Color("#E39F7B"), Color("#D28A6C"), Color("#BC7562"), Color("#985F58")]     # baksteen in de late zon
const BAND: Array = [Color("#FFF1D6"), Color("#F6E2C0"), Color("#E4CBA6"), Color("#CBAE8E")]                        # lichte natuursteen
const LEI: Array = [Color("#A9BCCB"), Color("#8AA2B6"), Color("#6F879F"), Color("#597088"), Color("#475A72")]       # leien
const PETROL: Array = [Color("#8FC7C4"), Color("#5FA6A8"), Color("#3F8790"), Color("#326D7A"), Color("#2B5766")]    # de cel
const GROEN: Array = [Color("#A9C79B"), Color("#7FA884"), Color("#5B8A71"), Color("#467262"), Color("#385C54")]     # het cafe
const BRONS: Array = [Color("#F2D08A"), Color("#D9A85C"), Color("#B58048"), Color("#8A5F40")]
const DONKER := Color("#4C4766")
const TOUW: Array = [Color("#F6E6BE"), Color("#E5CB98"), Color("#CBAA78"), Color("#A98660"), Color("#86694F")]

static func tabel() -> Dictionary:
	return {"toren": toren, "wijzerplaat": wijzerplaat, "wijzers": wijzers, "haan": haan, "touw": touw, "touw_kapot": touw_kapot, "cafe": cafe, "stoelen": stoelen, "stoelvorm": stoelvorm,
		"tafeltje": tafeltje, "fontein": fontein, "kaartjes": kaartjes, "cel": cel, "celvorm": celvorm, "mussen": mussen, "zeil": zeil, "zeilvorm": zeilvorm, "fonteinvorm": fonteinvorm, "typemachine": typemachine, "muurtje": muurtje,
		"lantaarn": lantaarn, "bootje": bootje, "fles": fles, "duif": duif, "niets": niets}

## Alles wat in een verhaal weg kan zijn neemt zijn schaduw zelf mee (naar plekken/kade/modellen.gd van Baab). `v`: voxels voor de schaduw.
const GRONDSCHADUW := Color("#5c4d8552")
static func _met_schaduw(pl: Art.Plaat, v: Array) -> Art.Plaat:
	var plek := {}
	for q: Dictionary in v:
		for f: float in [1.0, 1.25, 1.5, 1.8]:
			var x := roundi(q["x"] - 0.14 * f * (q["y"] + 1.0))
			var z := roundi(q["z"] + 0.36 * f * (q["y"] + 1.0))
			for r: Array in [[-1, 0], [0, 0], [-2, 1], [-1, 1], [0, 1], [1, 1]]: plek[Vector2i((x - z) * 2 + r[0], x + z + r[1])] = true
	var om := Rect2i(pl.dx, pl.dy, pl.img.get_width(), pl.img.get_height())
	for q: Vector2i in plek: om = om.merge(Rect2i(q, Vector2i.ONE))
	var img := Image.create_empty(om.size.x, om.size.y, false, Image.FORMAT_RGBA8)
	for q: Vector2i in plek: img.set_pixelv(q - om.position, GRONDSCHADUW)
	img.blit_rect_mask(pl.img, pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(pl.dx, pl.dy) - om.position)
	return Art.Plaat.new(img, om.position.x, om.position.y)

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
static func _om(v: Array, p: Dictionary) -> Array: return Vorm.draai(v) if p.get("om", false) else v

## Een plat plaatje van voxels: regels letters, `kl` geeft per letter een kleur of [kleur, z, dik]. Linksonder in (x, y).
static func _plaatje(v: Array, rijen: Array, x: int, y: int, z: int, kl: Dictionary) -> void:
	for j in rijen.size():
		var r: String = rijen[j]
		for i in r.length():
			var k = kl.get(r[i])
			if k == null: continue
			if k is Array: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z + k[1], 1, 1, k[2], k[0])
			else: Vorm.bx(v, x + i, y + rijen.size() - 1 - j, z, 1, 1, 1, k)

static func _glas(nacht: bool, x: int, y: int) -> Color:
	if nacht: return Palet.LICHT if (x + y) % 5 else Palet.LICHT_D
	return Color("#FFF0C8") if posmod(x - y, 9) in [0, 1] else (Color("#BCD3DC") if posmod(x - y, 9) < 6 else Color("#CFE0DF"))

# ------------------------------------------------------------------ de toren

const B := 22                ## zo breed en diep is de toren
const KLOK_Y := 34           ## het midden van de wijzerplaat

## De klokkentoren, van (0, 0) tot (21, 21). De deur en de klok zitten aan de zonkant (+x), het touw hangt aan de schaduwkant (+z).
static func toren(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	const TOP := 44
	for y in TOP:
		for a in B:
			v.append({"x": B - 1, "y": y, "z": a, "k": _muur(a, y, 1)})
			if a < B - 1: v.append({"x": a, "y": y, "z": B - 1, "k": _muur(a, y, 2)})
	_band(v, 0, 3, 1, Palet.STEEN[2], Palet.STEEN[1])
	_band(v, 22, 2, 1, BAND[1], BAND[0])
	_band(v, TOP - 2, 2, 1, BAND[2], BAND[1])
	_band(v, TOP, 2, 2, BAND[1], BAND[0])
	# een smal raampje aan elke kant
	_spleet(v, false, 14, 28, nacht)
	_deur(v)
	_muizendeur(v, nacht)
	_klokkenhuis(v, TOP + 2, nacht)
	return v

## Een steen van de muur: rijen van drie hoog, hoekblokken om en om, en om de tien hoog een lichte band.
static func _muur(a: int, y: int, kant: int) -> Color:
	var hoek := mini(a, B - 1 - a)
	var blok := y / 4
	if hoek < (4 if blok % 2 == 0 else 2): return BAND[2] if y % 4 == 0 else BAND[1]
	if y in [14, 15]: return BAND[2] if y == 14 else BAND[1]
	var rij := y / 2
	var x := a + (3 if rij & 1 else 0)
	var t := Ruis.punt(x / 5, rij, 4 + kant)
	var k: Color = STEEN[1]
	if t < 0.16: k = STEEN[2]
	elif t > 0.88: k = STEEN[0]
	if y % 2 == 0 and x % 5 == 0: k = k.lerp(STEEN[3], 0.35)
	return k

static func _band(v: Array, y: int, h: int, uit: int, k: Color, boven: Color) -> void:
	for j in h:
		for a in range(0, B + uit):
			for u in range(0, uit):
				v.append({"x": B + u, "y": y + j, "z": a, "k": boven if j == h - 1 else k})
				v.append({"x": a, "y": y + j, "z": B + u, "k": boven if j == h - 1 else k})

static func _spleet(v: Array, licht: bool, a: int, y: int, nacht: bool) -> void:
	for i in range(-1, 5):
		for j in range(-1, 9):
			var rand := i in [-1, 4] or j in [-1, 8] or (j == 7 and i in [0, 3])
			var k: Color = BAND[0] if rand else (Palet.LICHT_D if nacht else (Color("#7C86A8") if (i + j) % 5 else Color("#A9B6CC")))
			if licht: v.append({"x": B, "y": y + j, "z": a + i, "k": k})
			else: v.append({"x": a + i, "y": y + j, "z": B, "k": k})
	if licht: Vorm.bx(v, B, y - 2, a - 2, 2, 1, 8, BAND[0])
	else: Vorm.bx(v, a - 2, y - 2, B, 8, 1, 2, BAND[0])

## De deur van de toren: oud hout met ijzeren banden, onder een boog, met twee treden.
static func _deur(v: Array) -> void:
	for a in range(-6, 7):
		for y in range(2, 21):
			var r := Vector2(a, maxf(0.0, y - 13.0)).length()
			if r > 6.4: continue
			var k: Color = BAND[0]
			if r > 5.0: k = BAND[0] if (y / 3 + absi(a)) % 2 == 0 or y > 13 and (a + 20) % 3 else BAND[2]
			elif y in [6, 13]: k = Palet.GROT[3]
			elif posmod(a, 3) == 0: k = Palet.HOUT[5]
			else: k = Palet.HOUT[4] if Ruis.punt(a, y / 4, 3) < 0.7 else Palet.HOUT[3]
			v.append({"x": B, "y": y, "z": 11 + a, "k": k})
	Vorm.bx(v, B + 1, 9, 13, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, B, 0, 4, 3, 2, 14, Palet.STEEN[1])
	Vorm.bx(v, B + 3, 0, 5, 2, 1, 12, Palet.STEEN[1])

## Een deurtje voor de muizen, onderaan in de schaduw, met een lampje ernaast.
static func _muizendeur(v: Array, nacht: bool) -> void:
	for a in range(-3, 4):
		for y in range(2, 10):
			var r := Vector2(a, maxf(0.0, y - 5.0)).length()
			if r > 3.5: continue
			v.append({"x": 17 + a, "y": y, "z": B, "k": BAND[0] if r > 2.3 else (PETROL[1] if y != 5 else PETROL[2])})
	Vorm.bx(v, 18, 4, B + 1, 1, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, 14, 0, B + 1, 7, 1, 2, Palet.HOUT[3])
	Vorm.bx(v, 12, 7, B + 1, 1, 2, 1, Palet.LICHT if nacht else Palet.GEEL[1])

## Boven: open bogen rondom, met de klok erin, en een dak van leien dat onderaan uitloopt.
static func _klokkenhuis(v: Array, y0: int, nacht: bool) -> void:
	const H := 15
	var binnen: Color = Color("#7A6A8C") if not nacht else Palet.VUUR
	for y in H:
		for a in range(1, B - 1):
			var m := absf(fposmod(a - 1.5, 6.0) - 3.0)                     # drie bogen naast elkaar, net als van binnen (klokkamer)
			var open := y > 2 and Vector2(m, maxf(0.0, y - 9.5)).length() < 2.1
			var rand := not open and y > 2 and Vector2(m, maxf(0.0, y - 9.5)).length() < 3.1
			var k: Color = BAND[0] if rand else (BAND[1] if y < 2 or (a < 3 or a > 18) and y / 3 % 2 == 0 else STEEN[1])
			if y == 2: k = BAND[0]
			for kant in 2:
				if not open: v.append({"x": B - 2, "y": y0 + y, "z": a, "k": k} if kant == 0 else {"x": a, "y": y0 + y, "z": B - 2, "k": k})
				elif y < 5: v.append({"x": B - 2, "y": y0 + y, "z": a, "k": BAND[2]} if kant == 0 else {"x": a, "y": y0 + y, "z": B - 2, "k": BAND[2]})
			if a < 6:                                         # de achterwand, in het donker
				for c in range(1, B - 2):
					v.append({"x": 2, "y": y0 + y, "z": c, "k": binnen})
					v.append({"x": c, "y": y0 + y, "z": 2, "k": binnen.darkened(0.08) if not nacht else binnen})
	for x in range(2, B - 2): for z in range(2, B - 2): v.append({"x": x, "y": y0 + 2, "z": z, "k": binnen.darkened(0.12) if not nacht else Palet.VUUR})      # de vloer erin
	# de klok
	for y in range(3, 12):
		var r: float = [5.4, 5.0, 4.5, 4.2, 4.0, 3.9, 3.6, 3.0, 1.8][y - 3]
		for x in range(4, 18):
			for z in range(4, 18):
				if Vector2(x - 10.5, z - 10.5).length() <= r: v.append({"x": x, "y": y0 + y, "z": z, "k": BRONS[2] if y == 3 else (BRONS[0] if x - z > 1 and y > 5 else BRONS[1])})
	var top := y0 + H
	for j in 2:
		for a in range(0, B + j):
			for u in 3:
				v.append({"x": B - 2 + j - u, "y": top + j, "z": a, "k": BAND[1 - j]})
				v.append({"x": a, "y": top + j, "z": B - 2 + j - u, "k": BAND[1 - j]})
	# het dak: eerst vlak, dan steil omhoog; vierkant, met lichte hoeken
	for j in 13:
		var r := [11.6, 10.4, 9.2, 8.1, 7.2, 6.4, 5.7, 5.0, 4.3, 3.6, 2.8, 1.9, 1.0][j] as float
		var m := 10.5
		for a in range(ceili(m - r), floori(m + r) + 1):
			var k: Color = LEI[2] if j % 2 else LEI[3].lerp(LEI[2], 0.3)
			if j % 2 and (a + (j / 2 % 2) * 2) % 4 == 0: k = LEI[3]
			elif Ruis.punt(a / 2, j, 6) > 0.86: k = LEI[1]
			if absf(a - m) > r - 1.2: k = LEI[1]
			for u in 2:
				v.append({"x": floori(m + r) - u, "y": top + 2 + j, "z": a, "k": k})
				v.append({"x": a, "y": top + 2 + j, "z": floori(m + r) - u, "k": k})
	Vorm.ell(v, 10.5, top + 15.4, 10.5, 1.5, 1.4, 1.5, BRONS[1])

## Een plat vlak met de voorkant naar +x, op de pixel precies (van het station van Leesspel): `f(z, y)` geeft een kleur of null.
static func _vlak(r: float, f: Callable) -> Art.Plaat:
	var n := ceili(r * 2.0) + 2
	var hoog := ceili(r * 3.0) + 4
	var img := Image.create_empty(n * 2 + 1, hoog * 2 + 1, false, Image.FORMAT_RGBA8)
	for px in range(-n, n + 1):
		for py in range(-hoog, hoog + 1):
			var z := -px / 2.0
			var k = f.call(z, (z - py) / 2.0)
			if k != null: img.set_pixel(px + n, py + hoog, k)
	return Art.Plaat.new(img, -n, -hoog)

static func _lijn(z: float, y: float, a: Vector2, b: Vector2) -> float:
	return Vector2(z, y).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(z, y), a, b))

## De grote wijzerplaat, zonder wijzers: een ring van brons, twaalf streepjes, geen cijfers.
static func wijzerplaat(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	return _vlak(11.0, func(z: float, y: float):
		var d := Vector2(z, y).length()
		if d > 10.4: return null
		if d > 9.9: return Color("#7E5A48")
		if d > 8.6: return BRONS[0] if y - z * 0.8 > 5.0 else (BRONS[1] if d < 9.5 else BRONS[2])
		if d > 8.2: return Color("#8A6A58")
		var hoek := fposmod(rad_to_deg(atan2(-z, y)), 30.0)
		var af := minf(hoek, 30.0 - hoek)
		var kwart := fposmod(rad_to_deg(atan2(-z, y)) + 45.0, 90.0) - 45.0
		if d > 5.8 and d < 7.8 and absf(kwart) < 6.5: return Color("#5E4F74")
		if d > 6.6 and d < 7.8 and af < 4.0: return Color("#8478A0")
		if nacht: return Palet.LICHT
		return Color("#FFF8E2") if d < 5.2 or y - z > -4.0 else Color("#F3E3C2"))

## De wijzers. 0: precies vier uur; 1: kwart over vier, en elk kwartier hoort er een BOINK te komen.
static func wijzers(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var groot: float = [0.0, 90.0][k]
	var klein: float = [120.0, 127.5][k]
	var tik := func(g: float, l: float) -> Vector2: return Vector2(-sin(deg_to_rad(g)), cos(deg_to_rad(g))) * l
	return _vlak(9.0, func(z: float, y: float):
		var d := Vector2(z, y).length()
		if d < 0.9: return BRONS[0]
		if d < 1.6: return DONKER
		if _lijn(z, y, tik.call(groot, -1.6), tik.call(groot, 7.2)) < 0.52: return DONKER
		if _lijn(z, y, tik.call(klein, -1.2), tik.call(klein, 4.4)) < 0.76: return DONKER
		if (Vector2(z, y) - tik.call(klein, 4.6)).length() < 1.1: return DONKER
		return null)

## De windhaan op de spits: een ekster van koper, die met de wind meedraait. 0 tot 3: een kwartslag verder.
static func haan(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"b": BRONS[1], "l": BRONS[0], "d": BRONS[2], "k": BRONS[3], "s": BRONS[3]}
	var opzij := ["...........bll...", "..........bbklkk.", ".........bbbbl...", "......bbbbbbl....", "....dbbbbbbb.....", "..dddddbbbb......", "ddd.....s........", "........s........", "........s........"]
	var naar := ["....bl...", "...bkkl..", "...bbbl..", "..bbbbbl.", "..dbbbbl.", "...ddbb..", "....s....", "....s....", "....s...."]
	var rij: Array = opzij if k % 2 == 0 else naar
	if k == 2: rij = opzij.map(func(r: String) -> String: return r.reverse())
	var img := Image.create_empty(rij[0].length() + 2, rij.size() + 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(Teken.vel(rij, kl).img, Rect2i(0, 0, rij[0].length(), rij.size()), Vector2i(1, 1))
	return Art.Plaat.new(Glad.omlijn(img), -9 if k != 1 and k != 3 else -5, -8)
## Het touw van de klok, buiten langs de muur, met een dikke knoop op bekhoogte. Voetpunt: op de grond onder het touw.
static func touw(_p := {}) -> Art.Plaat:
	var t := Penseel.new(20, 92)
	_koord(t, [[10, 2], [9.6, 30], [10.4, 56], [9.4, 74]])
	t.ov(9.4, 75.5, 3.2, 3.0, TOUW, {"bol": true})
	t.stip([[8, 74], [9, 75], [10, 76], [11, 77]], TOUW[4])
	for q: Array in [[7.4, 79, 6.2, 84], [9.4, 79, 9.2, 86], [11.2, 79, 12.6, 84]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.7, TOUW, {"toon": 1})
	_beugel(t)
	return Art.Plaat.new(t.klaar(), -10, -90)

static func _beugel(t: Penseel) -> void:
	t.bk(6, 0, 14, 3, [Color("#8A93A6"), Color("#6E778C"), Color("#565F75")], {"toon": 1})

static func _koord(t: Penseel, punten: Array) -> void:
	t.slinger(punten, 2.9, TOUW, {"toon": 1, "glad": true})
	t.verf(Rect2i(0, 0, 40, 92), func(x: int, y: int, k: Color): return TOUW[3] if posmod(y + x, 4) == 0 else (TOUW[0] if posmod(y + x, 4) == 2 else k))

## Hetzelfde touw, doorgebeten: boven bungelt een rafelig eind, beneden ligt de rest in een hoopje.
static func touw_kapot(_p := {}) -> Art.Plaat:
	var t := Penseel.new(44, 100)
	_koord(t, [[14, 2], [13.6, 20], [14.8, 40], [15.6, 50]])
	for q: Array in [[15, 50, 11.6, 57], [15.4, 50, 14.6, 60], [16, 50, 17.6, 58], [16.4, 50, 20, 55]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.2, TOUW, {"toon": 0, "lijn": false})
	t.schuif = Vector2(4, 0)
	_beugel(t)
	t.schuif = Vector2.ZERO
	for i in 3: t.ring(18, 91 - i * 2.4, 11.0 - i * 1.4, 5.0 - i * 0.6, 2.4, TOUW, {"toon": 1})
	t.slinger([[28, 90], [33, 93], [38, 92]], 2.6, TOUW, {"toon": 1})
	for q: Array in [[38, 92, 42, 89], [38, 92, 43, 93], [38, 92, 41, 96]]: t.st([[q[0], q[1]], [q[2], q[3]]], 1.2, TOUW, {"toon": 0, "lijn": false})
	return Art.Plaat.new(t.klaar(), -14, -90)

# ------------------------------------------------------------------ het cafe

## Het cafe van Geit, 30 breed: een houten pui met een grote ruit, een gestreepte luifel, en een klokgevel. De voorkant staat op z = 0.
static func cafe(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	const BR := 31
	const H := 41
	const OKER := [Color("#FBE3AE"), Color("#F2CF8E"), Color("#DFB274"), Color("#C2935F")]
	var c := (BR - 1) / 2.0
	var tops := PackedInt32Array()
	for x in BR:
		var r := mini(x, BR - 1 - x)
		var t := (r + 1.0) / (BR / 2.0)
		tops.append(H + (roundi(1 + t * 6.0) if t < 0.30 else roundi(4.0 + 12.0 * sqrt(clampf((t - 0.30) / 0.62, 0.0, 1.0)))))
	for z in range(-16, 0):                                  # het dak erachter
		for x in BR:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := H - 3 + roundi(t * 14)
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, Palet.DAKPAN[3] if posmod(z, 4) == 0 else Palet.DAKPAN[2 + Ruis.heel(x / 3, floori(z / 4.0), 3) % 2].lerp(Palet.DAKPAN[2], 0.5))
	for x in BR:
		for y in tops[x]:
			var k: Color = OKER[1]
			if Ruis.vlek(x + 50, y, 11.0, 5) < 0.32: k = OKER[1].lerp(OKER[2], 0.45)
			elif y % 4 == 1 and Ruis.punt(x / 3, y, 8) < 0.08: k = OKER[2]
			if y < 26: k = GROEN[3]
			v.append({"x": x, "y": y, "z": 0, "k": k})
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(BR - 1, x + 1)])
		var van := mini(tops[x] - 2, buur - 1)
		Vorm.bx(v, x, van, 1, 1, tops[x] - van + 1, 1, BAND[0])
		v.append({"x": x, "y": tops[x], "z": 0, "k": BAND[0]})
	Vorm.bx(v, 0, H - 1, 1, BR, 1, 1, BAND[0])
	# een rond raampje in de top
	for x in BR:
		for y in range(H, H + 16):
			var d := Vector2(x - c, y - H - 5.0).length()
			if d < 2.4: v.append({"x": x, "y": y, "z": 1, "k": _glas(nacht, x, y)})
			elif d < 3.6: v.append({"x": x, "y": y, "z": 1, "k": BAND[0]})
	# boven: twee ramen met groene luiken, en een bak met bloemen
	for x: int in [4, 19]:
		_raam(v, x, 28, 8, 9, nacht)
	Vorm.bx(v, 0, 25, 1, BR, 2, 1, BAND[1])
	# de pui: deur rechts, dan de ruit
	Vorm.bx(v, 0, 0, 1, BR, 3, 1, Palet.STEEN[3])
	for x: int in [0, 12, 30]: Vorm.bx(v, x, 0, 1, 1, 25, 2, GROEN[2])
	for x in range(2, 11):
		for y in range(1, 22):
			var rand := x in [2, 10] or y > 20 or y in [8, 9] or y < 3
			v.append({"x": x, "y": y, "z": 1, "k": GROEN[2] if rand else (_glas(nacht, x, y) if y > 9 else GROEN[4])})
	Vorm.bx(v, 9, 10, 2, 1, 3, 1, Palet.GEEL[2])
	Vorm.bx(v, 1, 0, 2, 11, 1, 3, Palet.STEEN[1])
	for x in range(13, 30):
		for y in range(6, 22):
			if y > 20 or y < 7: v.append({"x": x, "y": y, "z": 1, "k": GROEN[2]})
			else: v.append({"x": x, "y": y, "z": 1, "k": _etalage(x - 13, y - 7, nacht)})
	for x in range(13, 30): for y in range(3, 6): v.append({"x": x, "y": y, "z": 1, "k": GROEN[4] if y == 4 and x % 6 != 3 else GROEN[2]})
	Vorm.bx(v, 12, 6, 2, 18, 1, 2, GROEN[1])
	# de luifel
	for z in range(2, 10):
		var y := 26 - (z - 2) * 4 / 8
		for x in range(0, BR):
			var kl: Color = GROEN[2] if x / 4 % 2 == 0 else BAND[0]
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, kl)
			if z == 9:
				Vorm.bx(v, x, y - 2, z, 1, 1, 1, kl)
				if x % 4 in [1, 2]: Vorm.bx(v, x, y - 3, z, 1, 1, 1, kl)
	return _om(v, p)

## Wat je door de ruit ziet: een plank met kopjes, een taart onder een stolp, warm licht.
static func _etalage(x: int, y: int, nacht: bool) -> Color:
	var rij := ["..................", "..................", ".ww..ww..ww..ww...", ".ww..ww..ww..ww...", "hhhhhhhhhhhhhhhhhh", "..................", "......ssss........", ".....swwwws.......", "....spppppps......", "....sPwPwPPs..tt..", "....spppppps..tt..", "hhhhhhhhhhhhhhhhhh", "aaaaaaaaaaaaaaaaaa"]
	var c: String = rij[clampi(12 - y, 0, 12)][clampi(x, 0, 17)]
	var licht := {"w": WIT[0], "h": Palet.HOUT[4], "s": Color("#DDE6DE"), "p": Palet.ROZE[1], "P": Palet.ROZE[2], "t": Palet.ROOD[2], "a": Palet.HOUT[3]}
	if licht.has(c): return licht[c]
	if nacht: return Palet.LICHT if (x + y) % 6 else Palet.LICHT_D
	return Color("#F4D9A6") if posmod(x - y, 11) in [0, 1, 2] else Color("#DDBB8C")

static func _raam(v: Array, x: int, y: int, b: int, h: int, nacht: bool) -> void:
	Vorm.bx(v, x - 1, y - 1, 1, b + 2, h + 2, 1, BAND[0])
	for i in b:
		for j in h:
			if i in [3, 4] and i == b / 2 or j == h * 2 / 3: continue
			Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, _glas(nacht, x + i, y + j))
	for x0: int in [x - 4, x + b + 1]:
		for i in 3:
			for j in h + 1: v.append({"x": x0 + i, "y": y + j, "z": 1, "k": GROEN[3] if i == 1 and j % 3 else GROEN[2]})
	Vorm.bx(v, x - 1, y - 2, 1, b + 2, 1, 2, BAND[1])
	Vorm.bx(v, x - 1, y - 1, 2, b + 2, 2, 2, Palet.HOUT[4])
	for i in b + 2: Vorm.bx(v, x - 1 + i, y + 1, 2 + i % 2, 1, 1 + int(i % 3 == 0), 1, [Palet.LOOF[3], Palet.ROOD[1], Palet.LOOF[2], Palet.ROOD[2]][Ruis.heel(i, x, 2) % 4])

## Een caféstoel van gebogen staal, zitting op 7 hoog. `kant` 0: leuning achter (-x), 1: leuning links (+z achter is -z).
static func _stoel(v: Array, x: int, z: int, kant: int) -> void:
	var s: Array = []
	for q: Array in [[0, 0], [6, 0], [0, 6], [6, 6]]: Vorm.bx(s, q[0], 0, q[1], 1, 6, 1, GROEN[3])
	Vorm.bx(s, 0, 6, 0, 7, 1, 7, GROEN[1])
	Vorm.bx(s, 1, 7, 1, 5, 1, 5, Palet.ROOD[1])
	for z0: int in [0, 6]: Vorm.bx(s, 0, 7, z0, 1, 8, 1, GROEN[2])
	Vorm.bx(s, 0, 15, 1, 1, 1, 5, GROEN[1])
	Vorm.bx(s, 0, 14, 0, 1, 1, 7, GROEN[2])
	Vorm.bx(s, 0, 11, 1, 1, 1, 5, GROEN[2])
	for _i in kant: s = Art.kwartslag(s)
	for q in s:
		var dx := 0 if kant in [0, 1] else 6
		var dz := 0 if kant in [0, 3] else 6
		v.append({"x": int(q["x"]) + x + dx, "y": q["y"], "z": int(q["z"]) + z + dz, "k": q["k"]})

## De drie stoelen, om een plek heen waar het tafeltje staat.
static func stoelen(_p := {}) -> Art.Plaat:
	var v := stoelvorm()
	return _met_schaduw(Art.bak(v), v)

static func stoelvorm(_p := {}) -> Array:
	var v: Array = []
	_stoel(v, -16, -4, 0)
	_stoel(v, -4, -16, 3)
	_stoel(v, 8, 7, 2)
	return v

## Een rond tafeltje met twee kopjes en een bordje kruimels.
static func tafeltje(_p := {}) -> Art.Plaat:
	var t := Penseel.new(36, 40)
	t.ov(18, 34, 7.5, 3.6, GROEN, {"toon": 3})
	t.st([[18, 14], [18, 34]], 2.4, GROEN, {"toon": 2})
	t.ov(18, 12.4, 13.0, 6.6, BAND, {"toon": 3, "glad": true})
	t.ov(18, 11, 13.0, 6.6, BAND, {"toon": 0, "glad": true, "lijn": false})
	t.ov(22.5, 9.4, 4.2, 2.2, [Color("#FFFFFF"), Color("#E3EAF2")], {"toon": 1, "glad": true})
	t.vh([[20, 9.5], [25, 7.6], [25, 10.4]], [Palet.ROZE[0], Palet.ROZE[1], Palet.ROZE[2]], {"toon": 1})
	t.bk(9, 8, 14, 13, WIT, {"toon": 1, "rond": 1})
	t.ov(11.5, 8.6, 2.2, 1.0, [Palet.HOUT[5]], {"toon": 0, "glad": true, "lijn": false})
	t.st([[14.4, 9.6], [15.6, 10.6], [14.4, 11.6]], 1.0, WIT, {"toon": 2, "lijn": false})
	return Art.Plaat.new(t.klaar(), -18, -33)

# ------------------------------------------------------------------ de fontein

const FR := 14.0             ## de buitenkant van de rand
const FB := 9.2             ## de binnenkant: de rand is breed genoeg om op te zitten

## Een ronde bak met een brede rand, met mos, en een stenen reiger op een been die water spuugt. 4 beeldjes.
static func fontein(p := {}) -> Art.Plaat:
	var b: int = p.get("beeld", 0)
	var S: Array = [Color("#F8EEDD"), Color("#E9DCCA"), Color("#D3C5B8"), Color("#B8A9A9"), Color("#978998")]
	var bak := Glad.bak(FB, FR, 5.4, 3.4, func(deel: String, x: float, z: float, y: float, l: float) -> Color:
		var d := Vector2(x, z).length()
		var a := fposmod(Vector2(x, z).angle() / TAU, 1.0)
		var naad := fposmod(a * 12.0 + 0.3, 1.0) * TAU * d / 12.0 < 0.55
		var mos := Ruis.vlek(x + 30.0, z + 30.0, 6.0, 12) > 0.69 and d > FB + 0.8
		match deel:
			"voet": return S[3] if l < 0.5 else S[2]
			"rand":
				if mos: return Palet.MOS[2] if Ruis.punt(roundi(x * 2.0), roundi(z * 2.0), 3) < 0.6 else Palet.MOS[1]
				if naad: return S[2]
				if d > FR - 0.8 or d < FB + 0.7: return S[1] if d < FB + 0.7 else Color("#FFF8EA")
				return S[0]
			"buiten":
				if mos and y > 3.2 - Ruis.punt(roundi(a * 300.0), 1, 5) * 2.2: return Palet.MOS[3]
				var nr := clampi(int((1.0 - l) * 4.4), 0, 3)
				if naad or absf(y - 4.3) < 0.22: nr += 1
				return S[clampi(nr + 1, 1, 4)]
			"binnen": return S[3] if l < 0.55 else S[2]
		var r := Vector2(x - 6.0, z + 2.0).length()
		if d > FB - 1.0: return Color("#69A9BA")
		if fposmod(r * 0.62 - b * 0.25, 1.0) < 0.26 and r < 7.0: return Color("#C2E8E6")
		return Color("#8ACBD3") if d < FB - 2.6 else Color("#79BBC7"))
	var z2: Array = []
	Vorm.cil(z2, 0, 3, 0, 3.2, 3, S[2])
	Vorm.cil(z2, 0, 6, 0, 2.2, 4, S[1])
	Vorm.cil(z2, 0, 10, 0, 3.4, 1, S[0])
	var t := Penseel.new(56, 66)
	_steenreiger(t)
	var w := Penseel.new(56, 66)
	# het water: een boog uit de snavel tot in de bak
	for i in 42:
		var u := i / 41.0
		var x := 39.0 + 7.0 * u
		var y := 10.4 - 5.0 * u + 52.0 * u * u
		if (i + 50 - b * 2) % 8 == 7: continue
		w.stip([[roundi(x), roundi(y)], [roundi(x) + 1, roundi(y)]], Color("#FBFFFA") if (i + 50 - b * 2) % 8 < 5 else Color("#CFEDEC"))
	for q: Array in [[42, 57], [44, 59], [47, 60], [50, 58], [49, 55], [43, 55]]: if (q[0] + q[1] + b) % 2 == 0: w.stip([[q[0], q[1]], [q[0] + 1, q[1]]], Color("#FBFFFA"))
	return _met_schaduw(_samen([[bak, 0, 0], [Art.bak(z2), 0, 0], [Art.Plaat.new(t.klaar(), -28, -65), 0, 0], [Art.Plaat.new(w.klaar(false), -28, -65), 0, 0]]), fonteinvorm())

## Plaatjes over elkaar: [[Plaat, dx, dy], ...] wordt een Plaat met hetzelfde voetpunt.
static func _samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	for i in lijst.size():
		var p: Art.Plaat = lijst[i][0]
		var q := Rect2i(p.dx + lijst[i][1], p.dy + lijst[i][2], p.img.get_width(), p.img.get_height())
		r = q if i == 0 else r.merge(q)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for l in lijst:
		var p: Art.Plaat = l[0]
		img.blend_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(p.dx + l[1], p.dy + l[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## De burgemeester in steen, op een been. Hij kijkt naar +x.
static func _steenreiger(t: Penseel) -> void:
	var S := [Color("#D9D2D6"), Color("#BDB3BF"), Color("#A096A8"), Color("#847A92"), Color("#6A617B")]
	var D := [S[1], S[2], S[3], S[4], Color("#574F69")]
	t.st([[27.5, 32], [27.5, 43.5]], 2.0, D, {"toon": 2})
	t.st([[25.4, 43.6], [31, 43.6]], 1.6, D, {"toon": 1})
	t.st([[29.5, 31], [32, 34], [30, 36.4]], 1.6, D, {"toon": 2})          # de andere poot heeft hij opgetrokken
	t.vh([[9, 32], [20, 23], [23, 30]], D, {"toon": 2})
	t.ov(23.6, 26.2, 9.0, 6.0, S, {"bol": true, "hoek": -24})
	t.slinger([[29.6, 23], [32.6, 19], [27.8, 14.6], [30.4, 9.4]], 4.2, S, {"toon": 1})
	t.vh([[33, 7.6], [41.6, 10.6], [33, 11.8]], D, {"toon": 1})
	t.ov(31.6, 8.8, 3.8, 3.1, S, {"bol": true})
	t.st([[29.6, 7.0], [23.6, 4.6]], 1.6, D, {"toon": 2})
	t.stip([[32, 8], [33, 8]], Color("#574F69"))
	t.st([[16, 28.8], [25, 25.4]], 1.0, D, {"toon": 2, "lijn": false})

## De tramkaartjes op de bodem: kleine schuine vakjes, bleek onder water. Hetzelfde voetpunt als de fontein.
static func kaartjes(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(60, 40, false, Image.FORMAT_RGBA8)
	var o := Vector2(30, 26)
	for q: Array in [[-8.6, 2.0, 0, 0], [-6.4, 5.0, 1, 1], [-3.0, 4.6, 0, 2], [-9.2, -1.8, 1, 2], [3.4, -5.6, 0, 1], [6.4, -2.6, 1, 0], [-4.8, 7.4, 0, 0], [1.4, -8.6, 1, 2], [-0.6, 3.9, 1, 0]]:
		var kl: Color = [Color("#FBE7A6"), Color("#F6C6B2"), Color("#F8F1DA")][q[3]]
		for px in range(0, 60):
			for py in range(0, 40):
				var u := (px + 0.5 - o.x) / 2.0
				var s := py + 0.5 - o.y + 7.0
				var i: float = (s + u) / 2.0 - q[0]
				var j: float = (s - u) / 2.0 - q[1]
				if q[2] == 1:
					var w := i
					i = j
					j = w
				if i < 0.0 or i > 3.4 or j < 0.0 or j > 1.7: continue
				var k := kl.lerp(Color("#86C4CD"), 0.16)
				if i > 2.3 and i < 2.8: k = kl.lerp(Color("#B0605C"), 0.55)
				img.set_pixel(px, py, k)
	return Art.Plaat.new(img, -30, -26)

# ------------------------------------------------------------------ de telefooncel

## Het kantoortje van de speler: een oude telefooncel met ruitjes, een bol dak, en een plantje. Voetpunt: het midden. beeld 0 dicht, 1 open.
static func celvorm(p := {}) -> Array:
	var v: Array = []
	var open: bool = int(p.get("beeld", 0)) == 1
	var nacht: bool = p.get("nacht", false)
	const R := 5
	const H := 31
	Vorm.bx(v, -R - 1, 0, -R - 1, R * 2 + 3, 2, R * 2 + 3, Palet.STEEN[3])
	Vorm.bx(v, -R, 2, -R, R * 2 + 1, 1, R * 2 + 1, Palet.HOUT[4])
	# binnen: twee warme wanden, en achterin de telefoon
	var wand: Color = Color("#F3D9A4") if not nacht else Palet.LICHT
	var wand2: Color = Color("#E6C48C") if not nacht else Palet.LICHT_D
	for y in range(3, H):
		for a in range(-R, R + 1):
			v.append({"x": -R, "y": y, "z": a, "k": wand if y > 9 else PETROL[3]})
			v.append({"x": a, "y": y, "z": -R, "k": wand2 if y > 9 else PETROL[3]})
	Vorm.bx(v, -R + 1, 12, -3, 2, 9, 6, Color("#4D4358"))
	Vorm.bx(v, -R + 3, 13, -2, 1, 4, 4, Color("#F3EBDD"))
	Vorm.bx(v, -R + 4, 14, -1, 1, 2, 2, Palet.GEEL[2])
	Vorm.bx(v, -R + 2, 22, -4, 2, 2, 8, Color("#5E5270"))
	for z: int in [-4, 3]: Vorm.bx(v, -R + 2, 20, z, 2, 2, 1, Color("#5E5270"))
	for q: Array in [[11, 3], [10, 4], [9, 4], [8, 3], [9, 2]]: Vorm.bx(v, -R + 1, q[0], q[1], 1, 1, 1, Color("#5E5270"))
	# de twee kanten die je ziet, met ruitjes: rechts (+x) dicht, links (+z) is de deur
	_ruiten(v, func(a: int, y: int, d: int, k: Color): v.append({"x": R + d, "y": y, "z": a, "k": k}), R, H, nacht)
	if not open: _ruiten(v, func(a: int, y: int, d: int, k: Color): v.append({"x": a, "y": y, "z": R + d, "k": k}), R, H, nacht, true)
	else:
		for y in range(3, H): for x: int in [-R, R]: v.append({"x": x, "y": y, "z": R, "k": PETROL[2]})
		Vorm.bx(v, -R, H - 3, R, R * 2 + 1, 3, 1, PETROL[2])
		_ruiten(v, func(a: int, y: int, d: int, k: Color): v.append({"x": -R - 1 - d, "y": y, "z": R * 2 + 1 + a, "k": k}), R - 1, H - 3, nacht, true)
	# de kap: een lichte band voor een bordje, een bol dak, een plantje
	Vorm.bx(v, -R - 1, H, -R - 1, R * 2 + 3, 1, R * 2 + 3, PETROL[1])
	Vorm.bx(v, -R, H + 1, -R, R * 2 + 1, 4, R * 2 + 1, PETROL[3])
	var bord: Color = Palet.PLEISTER[0] if not nacht else Palet.LICHT
	Vorm.bx(v, R + 1, H + 1, -R + 1, 1, 4, R * 2 - 1, bord)
	Vorm.bx(v, -R + 1, H + 1, R + 1, R * 2 - 1, 4, 1, bord)
	Vorm.bx(v, -R - 1, H + 5, -R - 1, R * 2 + 3, 1, R * 2 + 3, PETROL[1])
	for j in 4:
		var r := [7.4, 6.6, 5.2, 3.2][j] as float
		for x in range(-8, 9):
			for z in range(-8, 9):
				if pow(absf(x) / r, 3.0) + pow(absf(z) / r, 3.0) <= 1.05: v.append({"x": x, "y": H + 6 + j, "z": z, "k": PETROL[2] if j < 3 else PETROL[1]})
	return v

## Een wand met ruitjes: `f(plek, hoogte, dikte, kleur)`. De deur heeft een klink.
static func _ruiten(_v: Array, f: Callable, r: int, h: int, _nacht: bool, deur := false) -> void:
	for y in range(3, h):
		for a in range(-r, r + 1):
			var hoek := absi(a) == r
			var rand := hoek or y > h - 3 or y < 10
			var spijl := a == 0 or y in [16, 23]
			if rand:
				f.call(a, y, 0, PETROL[3] if y < 9 and y > 4 and absi(a) < r - 1 and absi(a) > 0 else PETROL[2])
			elif spijl: f.call(a, y, 0, PETROL[1])
	if deur:
		for y in range(13, 17): f.call(r - 1, y, 1, Palet.GEEL[2])

## De cel met op het dak een grote gouden hoorn: zo weet iedereen wat het is. 's Avonds brandt hij.
static func cel(p := {}) -> Art.Plaat:
	var t := Penseel.new(34, 20)
	var G: Array = [Palet.GEEL[1], Palet.GEEL[2], Palet.GEEL[3], Palet.GEEL[4], Palet.GEEL[5]] if not p.get("nacht", false) else [Palet.LICHT, Palet.LICHT, Palet.LICHT_D, Palet.LICHT_D, Palet.VUUR]
	t.st([[17, 13], [17, 18]], 3.0, PETROL, {"toon": 3})
	t.ring(17, 15.5, 13.5, 12.0, 4.4, G, {"van": 200, "tot": 340, "toon": 1})
	t.ov(5.6, 11.2, 4.2, 3.4, G, {"bol": true, "hoek": -28})
	t.ov(28.4, 11.2, 4.2, 3.4, G, {"bol": true, "hoek": 28})
	var v := celvorm(p)
	return _met_schaduw(_samen([[Art.bak(v), 0, 0], [Art.Plaat.new(t.klaar(), -17, -19), 0, -76]]), v)

# ------------------------------------------------------------------ iets groots, midden op het plein

## Hoe hoog het zeil hangt boven (x, z): je raadt er een vorm onder, maar niet welke.
static func _zeilhoogte(x: float, z: float, k: int) -> float:
	var op := 0.9 if k == 1 else 0.0
	var rond := func(ax: float, az: float, hoog: float, steil: float) -> float:      # een blok met slappe randen
		var d := Vector2(maxf(0.0, absf(x) - ax), maxf(0.0, az)).length()
		return hoog - d * steil - 0.035 * d * d
	var h: float = rond.call(9.5, absf(z - 1.0) - 7.0, 11.0, 1.05)
	h = maxf(h, rond.call(12.0, absf(z + 5.0) - 1.6, 18.0 + op, 1.9))
	h = maxf(h, 21.0 + op - Vector2(x + 13.0, z + 4.0).length() * 1.9)
	h = maxf(h, 17.4 + op * 1.6 - Vector2(x - 5.0, (z + 7.0) * 1.4).length() * 0.5 if absf(x - 5.0) < 7.0 and absf(z + 7.0) < 2.0 else -9.0)
	var hoek := atan2(z * 1.25, x)
	var laag := clampf((11.0 - h) / 9.0, 0.0, 1.0)
	h += (sin(hoek * 13.0 + k * 0.5) * 1.5 + sin(hoek * 7.0 + 1.0) * 0.8) * laag                     # de plooien onderaan
	h += sin(x * 0.55 + z * 0.3) * 0.25
	return h

const DOEK: Array = [Color("#F4F2EA"), Color("#DDE2E4"), Color("#C2CAD6"), Color("#A3ADC2"), Color("#8690AB"), Color("#6C7594")]

static func zeil(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var touw_ := func(x: float, y: float, z: float):
		if absf(y - 4.6) < 0.75: return TOUW[2] if posmod(roundi((x - z) * 1.5 + y), 3) else TOUW[4]
		if absf(x - 3.0) < 0.55 and y > 4.0: return TOUW[2] if posmod(roundi(z * 2.0), 3) else TOUW[4]
		if absf(absf(x + 0.3 * sin(z)) - 11.0) < 0.16: return 1                       # een naad: een trap donkerder
		return null
	var pl := Glad.hoogteveld(func(x: float, z: float) -> float: return _zeilhoogte(x, z, k), Rect2(-19, -14, 38, 30), 24.0, DOEK, touw_)
	# de knoop, en twee losse eindjes
	var t := Penseel.new(20, 20)
	for q: Array in [[9, 8, 5, 16], [10, 8, 14, 15]]: t.slinger([[q[0], q[1]], [(q[0] + q[2]) / 2.0 - 1, (q[1] + q[3]) / 2.0], [q[2], q[3]]], 2.0, TOUW, {"toon": 2})
	t.ov(9.6, 7, 3.6, 3.0, TOUW, {"bol": true, "toon": 2})
	t.stip([[9, 6], [10, 7], [11, 8]], TOUW[4])
	return _met_schaduw(_samen([[pl, 0, 0], [Art.Plaat.new(t.klaar(), -10, -8), -18, 5]]), zeilvorm())

## Alleen voor de slagschaduw: een plaatje heeft er zelf geen.
static func zeilvorm(_p := {}) -> Array:
	var v: Array = []
	for x in range(-18, 19): for z in range(-14, 15):
		var h := floori(_zeilhoogte(x, z, 0))
		if h >= 1: v.append({"x": x, "y": h - 1, "z": z, "k": DOEK[1]})
	return v

static func fonteinvorm(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, FR, 5, DOEK[1])
	for y in range(10, 30): Vorm.cil(v, 0, y, 0, 1.0 if y < 17 or y > 24 else 3.0, 1, DOEK[1])
	return v

## Een typemachine zo groot als een kar. Ze kijkt naar +z. 0: de wagen staat rechts; 1: een toets is ingedrukt, de wagen schoof op, er is een regel bij.
static func typemachine(p := {}) -> Art.Plaat:
	var v := typevorm(p)
	return _met_schaduw(Art.bak(v), v)

static func typevorm(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	const L := [Color("#7C8FB0"), Color("#5F7298"), Color("#4C5C82"), Color("#3E4A6C"), Color("#343C58")]
	# onderstel en lijf
	for q: Array in [[-12, 8], [9, 8], [-12, -9], [9, -9]]: Vorm.bx(v, q[0], 0, q[1], 4, 2, 3, Palet.STEEN[4])
	Vorm.bx(v, -14, 2, -10, 28, 3, 22, L[2])
	Vorm.verf(v, -14, 13, 4, 4, -10, 11, L[1])
	for z in range(-10, 1): Vorm.bx(v, -14, 5, z, 28, 8 if z > -9 else 7, 1, L[2])
	for x: int in [-14, 13]:
		for z in range(1, 12): Vorm.bx(v, x, 5, z, 1, maxi(1, 7 - (z - 1) * 6 / 10), 1, L[1])
	Vorm.verf(v, -14, 13, 12, 12, -8, 0, L[1])
	# drie rijen ronde toetsen, als een trappetje; zonder letters
	for z in range(1, 12): Vorm.bx(v, -13, 5, z, 26, maxi(1, 6 - (z - 1) * 6 / 10), 1, L[4])
	for r in 3:
		for i in 6:
			var x := -11 + i * 4 + r % 2
			var z := 9 - r * 4
			var y := 7 + r * 2 - (1 if k == 1 and r == 1 and i == 3 else 0)
			Vorm.bx(v, x, y - 1, z - 1, 2, 1, 2, Palet.STEEN[4])
			Vorm.bx(v, x, y, z - 1, 2, 1, 2, Palet.PLEISTER[0] if not (r == 0 and i == 5) else Palet.ROOD[1])
	Vorm.bx(v, -8, 6, 11, 16, 1, 1, WIT[1])
	# de mand met armpjes: een halve kring
	for x in range(-9, 10):
		for y in range(5, 14):
			var d := Vector2(x, (y - 5) * 1.05).length()
			if d > 9.0: continue
			v.append({"x": x, "y": y, "z": 1, "k": (Palet.STEEN[1] if posmod(roundi(rad_to_deg(atan2(y - 5, x)) / 9.0), 2) else Palet.STEEN[4]) if d < 7.6 else BRONS[1]})
	if k == 1: Vorm.tak(v, Vector3(1, 7, 2), Vector3(0, 14, -1), 0.0, Palet.STEEN[0])
	# de wagen met de rol, het papier, de hendel
	var w := 4 if k == 0 else -3
	Vorm.bx(v, -16 + w, 13, -9, 30, 2, 7, Palet.STEEN[3])
	for x in range(-15 + w, 13 + w):
		for y in range(-3, 4):
			for z in range(-3, 4):
				var d := Vector2(y, z).length()
				if d < 3.2 and d > 1.6: v.append({"x": x, "y": 17 + y, "z": -5 + z, "k": OOG if absi(x - w) < 12 else BRONS[1]})
	for x: int in [-17 + w, 13 + w]: Vorm.bx(v, x, 14, -8, 2, 6, 6, BRONS[1])
	Vorm.tak(v, Vector3(-18 + w, 18, -3), Vector3(-21 + w, 21, 4), 0.6, Palet.STEEN[1])
	Vorm.ell(v, -21 + w, 21.6, 4.6, 1.4, 1.4, 1.4, Palet.ROOD[2])
	var hoog := 13 if k == 0 else 15
	for x in range(-7 + w, 8 + w):
		for y in hoog:
			var z := -7 - (1 if y > 5 else 0) - (1 if y > 9 else 0)
			var inkt := y in [4, 7, 10] and x > -6 + w and x < (6 if y != 4 else 1) + w and (x + y * 3) % 7 != 0 and y > (4 if k == 0 else 3)
			v.append({"x": x, "y": 17 + y, "z": z, "k": WIT[4] if inkt else (WIT[0] if y < hoog - 1 else WIT[2])})
	# de slinger opzij, en de bel
	Vorm.bx(v, 14, 7, -4, 2, 2, 2, BRONS[1])
	Vorm.bx(v, 16, 4 if k == 0 else 7, -4, 1, 5, 1, Palet.STEEN[2])
	Vorm.bx(v, 16, 3 if k == 0 else 11, -4, 3, 2, 2, Palet.ROOD[2])
	Vorm.ell(v, 10, 13.4, -1, 2.0, 1.8, 2.0, Palet.GEEL[2], {"ymin": 13})
	# het snoer
	for i in 17: Vorm.bx(v, -15 - i, 0, roundi(-2 + sin(i * 0.5) * 2.4), 1, 1, 1, OOG)
	return v

# ------------------------------------------------------------------ langs de kade

## Het lage muurtje langs de rivier, `lang` voxels langs x, met een platte bovenkant.
static func muurtje(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 60)
	for x in lang:
		for y in 5:
			var rij := y / 3
			var naad := (x + rij * 5) % 11 == 0
			for z in range(0, 3): v.append({"x": x, "y": y, "z": z, "k": Palet.ROTS[3] if naad else Palet.ROTS[2].lerp(Palet.ZAND[2], 0.35 if Ruis.punt((x + rij * 5) / 11, rij, 6) > 0.5 else 0.15)})
		for z in range(-1, 4): v.append({"x": x, "y": 5, "z": z, "k": BAND[2] if x % 15 == 0 else BAND[0]})
	return v

## Een straatlantaarn van gietijzer met een glazen kap.
static func lantaarn(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	var M: Array = [Color("#7D8798"), Color("#667082"), Color("#545C70"), Color("#454B5E")]
	Vorm.cil(v, 0, 0, 0, 2.4, 2, M[2])
	Vorm.cil(v, 0, 2, 0, 1.4, 3, M[2])
	Vorm.bx(v, 0, 5, 0, 1, 24, 1, M[1])
	Vorm.bx(v, -2, 24, 0, 5, 1, 1, M[2])
	Vorm.cil(v, 0, 29, 0, 1.6, 1, M[2])
	for y in 6:
		var r := 1.6 + y * 0.22
		Vorm.cil(v, 0, 30 + y, 0, r, 1, Palet.LICHT if nacht else (Color("#FFF1CF") if y % 3 else Color("#EED9A8")))
	Vorm.cil(v, 0, 36, 0, 3.4, 1, M[2])
	Vorm.cil(v, 0, 37, 0, 2.2, 1, M[1])
	Vorm.bx(v, 0, 38, 0, 1, 2, 1, BRONS[1])
	return v

# ------------------------------------------------------------------ klein leven, getekend

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Een zeilbootje in de verte.
static func bootje(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	return Teken.vel([".....w......", ".....ww.....", "....eww.....", "...oewww....", "..ooewwww...", "..ooewwwww..", ".oooewwwwww.", "....e.......", "aaaaaaaaaaa.", ".AAAAAAAAA..", "..zz.zzz.z.." if k == 0 else ".z.zzz.zz..."], {"z": Color("#F6E3C0"), "o": Color("#F0C08A")}, -6, -10)

## Een fles met een briefje erin, die voorbij drijft. Buiten bereik.
static func fles(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var rij := [["........aa", ".cccccccaa", "cwwWwwmcc.", "cwwwwwmc..", ".zzcczzz.."], [".......aa.", "..ccccccaa", ".cwwWwmcc.", "ccwwwwmc..", "zz.zzz.zz."]][k % 2] as Array
	return Teken.vel(rij, {"c": Color("#8FC7A8"), "m": Color("#C9E6CF"), "z": Color("#E6F3EA")}, -5, -4)

## Een duif die op het muurtje zit. 0 en 1: rust en kijkt; 2 schrikt, 3 vliegt.
static func duif(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl := {"g": Color("#B9B4C6"), "G": Color("#9992AB"), "d": Color("#77708C"), "n": Color("#8FB7A6"), "o": Palet.GEEL[3], "x": OOG, "r": Palet.ROZE[3], "w": WIT[0]}
	match k:
		0: return Teken.vel(["...ggg....", "..ggxgo...", "...nng....", "..ggggg...", ".gGGggg...", "dGGGgg....", "dd.gg.....", "...r.r...."], kl, -4, -7)
		1: return Teken.vel(["....ggg...", "...ggxgo..", "...nnn....", "..ggggg...", ".gGGggg...", "dGGGgg....", "dd.gg.....", "...r.r...."], kl, -4, -7)
		2: return Teken.vel(["....ggg...", "w..ggxgo..", "gw.nnn..w.", ".ggggggwg.", ".gGGggGg..", "dGGGgg....", "dd.gg.....", "...r.r...."], kl, -4, -7)
	return Teken.vel(["w........w", "gw..ggg.wg", ".gwggxgwg.", "..Gnnnog..", "...gggg...", "..dgg.....", ".dd......."], kl, -4, -9)

## Drie mussen die de kruimels onder het tafeltje opruimen. 3 beeldjes: er pikt er steeds een ander.
static func mussen(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl := {"b": Color("#A9805F"), "d": Color("#7E5C4B"), "l": Color("#E9D3B2"), "x": OOG, "s": Color("#5D4C52"), "g": Palet.GEEL[3]}
	var op := ["...bbb..", "..bbxbg.", "ddbbll..", ".ddlll..", "...s.s.."]
	var pik := ["........", "dd.bbb..", ".dbbbbb.", "..dllxb.", "...s.s.g"]
	var om := ["..bbb...", ".gbxbb..", "..llbbdd", "..llldd.", "..s.s..."]
	var lijst: Array = []
	for i in 3:
		var q: Array = [pik if k == 0 else op, om, pik if k == 1 else op][i]
		lijst.append([Teken.vel(q, kl), [-12, 2, 14][i], [0, 7 - (1 if k == 2 else 0), 2][i]])
	return _samen(lijst)

