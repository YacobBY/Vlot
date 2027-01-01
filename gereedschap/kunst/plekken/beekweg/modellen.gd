# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het weggetje: de rabarber van Krul, zijn brievenbusje, de put, de stapstenen, het huisje van Das in de verte met zijn rook,
## het meer (als het weggetje onder water staat) en het zilveren spoor.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const WaterStof := preload("res://texturen/water.gd")
const Penseel := preload("res://tas/penseel.gd")

const WIT := Palet.WITHOUT
const OOG := Color("#4A3F47")

static func tabel() -> Dictionary:
	return {"rabarber": rabarber, "busje": busje, "put_": put_, "stapsteen_": stapsteen_, "dashuisje": dashuisje, "damp": damp, "vis": vis, "lis": lis, "pol": pol, "meer": meer, "slakkenspoor": slakkenspoor}

# ------------------------------------------------------------------ hulpjes

## Platen op elkaar, van onder naar boven; elk is [Plaat, dx, dy].
static func _stapel(l: Array) -> Art.Plaat:
	var r := Rect2i(l[0][0].dx + l[0][1], l[0][0].dy + l[0][2], 1, 1)
	for q in l: r = r.merge(Rect2i(q[0].dx + q[1], q[0].dy + q[2], q[0].img.get_width(), q[0].img.get_height()))
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q in l:
		var bron: Image = q[0].img.duplicate()
		bron.convert(Image.FORMAT_RGBA8)
		img.blend_rect(bron, Rect2i(Vector2i.ZERO, bron.get_size()), Vector2i(q[0].dx + q[1], q[0].dy + q[2]) - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

# ------------------------------------------------------------------ de rabarber

## Hoe ver het blad reikt in richting `h` (0 = de punt), in voxels: een hart met een golvende rand.
static func _reikt(h: float) -> float:
	const R := [28.5, 24.0, 20.5, 18.5, 17.5, 16.0, 5.0]
	var t := absf(h) / PI * 6.0
	var i := mini(int(t), 5)
	var bij := 9.0
	for n: float in NERF: bij = minf(bij, absf(wrapf(h - n, -PI, PI)))
	return lerpf(R[i], R[i + 1], t - i) + 2.6 * exp(-pow(bij / 0.20, 2.0)) - 0.5 + 0.45 * sin(h * 17.0)

const NERF := [0.0, 0.66, -0.66, 1.36, -1.36, 2.15, -2.15]

## Een groot blad op een roze steel. as = waar de punt heen wijst (rechts op het scherm is (1, -1)), m = maat, a = waar de steel aan het blad zit.
static func _blad(v: Array, a: Vector3, as_: Vector2, m: float, zaad: int) -> void:
	var dwars := Vector2(-as_.y, as_.x)
	var hoogte := {}
	var kleur := {}
	var r := ceili(30 * m)
	for x in range(-r, r + 1):
		for z in range(-r, r + 1):
			var d := Vector2(x, z)
			var af := d.length()
			var h := atan2(d.dot(dwars), d.dot(as_))
			var rand := _reikt(h) * m
			if af > rand: continue
			var t := af / rand
			var y := 2.6 * m - 7.5 * m * pow(t, 2.6) + 1.1 * sin(h * 8.0 + 1.0) * pow(t, 4.0)
			# tussen de nerven bolt het blad op
			var bij := 9.0
			for n in NERF: bij = minf(bij, absf(wrapf(h - n, -PI, PI)) * af)
			y += minf(1.0, bij * 0.28)
			hoogte[Vector2i(x, z)] = roundi(y)
			var k := 0.50 - 0.16 * d.dot(Vector2(0.7, -0.7)) / (24.0 * m) + 0.20 * pow(t, 3.0) + (Ruis.vlek(x + 40, z + 40, 4.0, zaad) - 0.5) * 0.30
			var c: Color = Palet.LOOF[clampi(int(k * 7.0), 1, 5)]
			if bij < (1.15 if t < 0.45 else 0.8) and t < 0.94: c = [Palet.ROZE[3], Palet.ROZE[2], Palet.ROZE[1], Palet.LOOF[0]][clampi(int(t * 5.0), 0, 3)]
			elif bij < 2.0 and t < 0.86: c = Palet.LOOF[4]
			elif t > 0.92: c = Palet.LOOF[2]
			kleur[Vector2i(x, z)] = c
	for q: Vector2i in hoogte:
		var laag: int = hoogte[q] - 1
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			if hoogte.has(q + d): laag = mini(laag, hoogte[q + d])
		for y in range(laag, hoogte[q] + 1): v.append({"x": roundi(a.x) + q.x, "y": roundi(a.y) + y, "z": roundi(a.z) + q.y, "k": kleur[q] if y == hoogte[q] else Palet.LOOF[5]})

static func _steel(v: Array, punten: Array, r: float) -> void:
	for i in punten.size() - 1:
		var n := v.size()
		Vorm.tak(v, punten[i], punten[i + 1], r, Palet.ROZE[3])
		for k in range(n, v.size()):
			var q: Dictionary = v[k]
			if (int(q["x"]) - int(q["z"]) + 60) % 3 == 0: q["k"] = Palet.ROZE[2]
			elif int(q["y"]) < 4: q["k"] = Palet.ROZE[4]

static func rabarber(_p := {}) -> Array:
	var v: Array = []
	var a := Vector3(3, 32, 2)
	_steel(v, [Vector3(0, 0, 0), Vector3(-2, 12, 1), Vector3(-1, 24, 2), a], 1.5)
	_blad(v, a, Vector2(0.94, -0.34), 1.0, 2)
	return v

# ------------------------------------------------------------------ het brievenbusje

## Heel klein, op een paaltje, met een vlaggetje erop. 1: het klepje open, met een briefje eruit.
static func busje(p := {}) -> Array:
	var v: Array = []
	var open: bool = int(p.get("beeld", 0)) == 1
	var r: Array = Palet.ROOD
	Vorm.bx(v, 0, 0, 0, 1, 5, 1, Palet.HOUT[4])
	for x in range(-3, 3):
		for z in range(-1, 2):
			for y in 4:
				if y == 3 and z != 0: continue
				v.append({"x": x, "y": 5 + y, "z": z, "k": r[1] if y > 1 else (r[3] if x == -3 else r[2])})
	if open:
		Vorm.bx(v, 3, 5, -1, 2, 1, 3, r[3])
		Vorm.bx(v, 3, 6, -1, 2, 2, 2, WIT[0])
	else:
		Vorm.bx(v, 3, 5, -1, 1, 3, 3, r[1])
		Vorm.bx(v, 4, 6, 0, 1, 1, 1, WIT[0])
	Vorm.bx(v, -3, 9, 0, 1, 4, 1, WIT[2])
	Vorm.bx(v, -2, 11, 0, 2, 2, 1, Palet.GEEL[2])
	return v

# ------------------------------------------------------------------ de put

const PR := 8.4
static func _put_deel(voor: bool) -> Array:
	var v: Array = []
	for y in 11:
		for x in range(-10, 11):
			for z in range(-10, 11):
				var d := Vector2(x, z).length()
				var dik := 0.0 if y < 10 else 0.7
				if d > PR + dik + 0.2: continue
				if d < PR - 2.6:
					if y == 4 and not voor: v.append({"x": x, "y": y, "z": z, "k": Palet.WATER[5] if d > 3.6 else Palet.WATER[4]})
					continue
				if (x + z > 1) != voor: continue
				var c: Color
				if y == 10: c = Palet.STEEN[0] if Ruis.heel(x >> 1, z >> 1, 3) % 5 else Palet.STEEN[1]
				else:
					var h := atan2(z, x) / TAU * 15.0 + (0.5 if (y / 3) % 2 else 0.0)
					var u := h - floorf(h)
					c = Palet.STEEN[3].lerp(Palet.STEEN[4], 0.5) if y % 3 == 2 or u < 0.15 else [Palet.STEEN[2], Palet.STEEN[1], Palet.ROTS[1], Palet.STEEN[2], Palet.STEEN[3]][Ruis.heel(floori(h), y / 3, 7) % 5]
					if y < 3 and Ruis.vlek(x * 1.7 + 30, z * 1.7 + y, 4.0, 5) > 0.55: c = Palet.MOS[2 + (x + y) % 2 if x + y >= 0 else 2]
				v.append({"x": x, "y": y, "z": z, "k": c})
	var px := 8 if voor else -9
	Vorm.bx(v, px, 8, -1, 2, 19, 2, Palet.HOUT[3])
	return v

static func _put_dak() -> Array:
	var v: Array = []
	Vorm.bx(v, -8, 22, 0, 17, 1, 1, Palet.HOUT[4])
	Vorm.bx(v, 10, 21, 0, 1, 1, 1, Palet.HOUT[5])
	Vorm.bx(v, 11, 18, 0, 1, 4, 1, Palet.HOUT[5])
	Vorm.bx(v, 12, 18, 0, 2, 1, 1, Palet.HOUT[4])
	for j in 8:
		for x in range(-10, 11):
			for kant in 2:
				var z := -9 + j if kant == 0 else 9 - j
				var pan: Color = Palet.LILA[3] if j % 2 == 0 else Palet.LILA[2]
				if j % 2 == 1 and posmod(x + (j / 2) * 2, 4) == 0: pan = Palet.LILA[3]
				if x in [-10, 10]: pan = Palet.LILA[1]
				Vorm.bx(v, x, 25 + j, z - 1, 1, 1, 2, pan)
	Vorm.bx(v, -11, 33, -1, 23, 1, 2, Palet.LILA[1])
	return v

## De put met zijn dakje. 0 stil, 1 twee ogen boven de rand, 2 de kikker kijkt eruit, 3 (elke derde tik) met de emmer als hoed.
static func put_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var l: Array = [[Art.bak(_put_deel(false)), 0, 0]]
	var emmer: Array = []
	var y: int = [11, 13, 13, 15][k]
	Vorm.bx(emmer, 0, y + 5, 0, 1, 20 - y, 1, Palet.ZAND[3])
	Vorm.cil(emmer, 0, y, 0, 2.6, 5, Palet.HOUT[2])
	Vorm.cil(emmer, 0, y + 1, 0, 2.7, 1, Palet.STEEN[3])
	if k < 3: l.append([Art.bak(emmer), 0, 0])
	if k > 0: l.append([Beestjes.plaat("kikker", "kwaak" if k == 3 else "rust", 0), -2, [0, -7, -15, -9][k]])
	if k == 3: l.append([Art.bak(emmer), -1, 3])
	l.append([Art.bak(_put_deel(true)), 0, 0])
	l.append([Art.bak(_put_dak()), 0, 0])
	return _stapel(l)

# ------------------------------------------------------------------ de stapstenen

## Een platte steen in het water, met een lichte kring eromheen. 1 = er stapt iemand op: hij zakt, en de kring wordt wijder.
static func stapsteen_(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var op := int(p.get("beeld", 0)) == 1
	var r: float = [4.0, 3.7, 4.2, 3.8, 3.9][nr]
	var v: Array = []
	for y in 4:
		for x in range(-8, 9):
			for z in range(-8, 9):
				var h := atan2(z, x)
				var rr := r + 0.35 * sin(h * 3.0 + nr * 1.7) + 0.25 * sin(h * 5.0 + nr) - (0.7 if y == 3 else 0.0)
				if Vector2(x, z).length() > rr: continue
				var c: Color = Palet.STEEN[1] if y == 3 else Palet.STEEN[3 if y == 0 else 2]
				if y == 3:
					if Ruis.vlek(x + nr * 20, z, 3.0, 4) > 0.72: c = Palet.STEEN[2]
					if Ruis.vlek(x + nr * 31, z + 9, 3.0, 8) > 0.80: c = Palet.MOS[2]
				v.append({"x": x, "y": y, "z": z, "k": c})
	var pl := Art.bak(v)
	var b := roundi(r * 5.7) + (13 if op else 7)
	var img := Image.create_empty(b + 6, b / 2 + 6, false, Image.FORMAT_RGBA8)
	var m := Vector2(img.get_width(), img.get_height()) / 2.0
	for y in img.get_height():
		for x in img.get_width():
			var d := ((Vector2(x + 0.5, y + 0.5) - m) / Vector2(b / 2.0, b / 4.0)).length()
			if d <= 1.0 and d > 0.88 and Ruis.punt(x / 3, y, nr) > 0.22: img.set_pixel(x, y, Color(Palet.WATER[0], 0.9))
			elif d <= 0.88: img.set_pixel(x, y, Color(Palet.WATER[5], 0.42))
	return _stapel([[Art.Plaat.new(img, -img.get_width() / 2, -img.get_height() / 2 + 4), 0, 0], [pl, 0, 1 if op else 0]])

# ------------------------------------------------------------------ ver weg: Das

## Het huisje van Das, zoals je het van heel ver ziet.
static func dashuisje(_p := {}) -> Array:
	var v: Array = []
	var m: Array = Palet.PLEISTER
	for x in range(-5, 5):
		for z in range(-4, 4):
			for y in 6:
				if x < 4 and z < 3: continue
				v.append({"x": x, "y": y, "z": z, "k": Palet.STEEN[2] if y == 0 else m[1]})
	for j in 5:
		for z in range(-4 + j, 4 - j): v.append({"x": 4, "y": 6 + j, "z": z, "k": m[1]})
	for j in 6:
		for x in range(-6, 6):
			for kant in 2:
				var z := -5 + j if kant == 0 else 4 - j
				v.append({"x": x, "y": 5 + j, "z": z, "k": Palet.DAKPAN[2 if j % 2 == 0 else 1]})
				v.append({"x": x, "y": 5 + j, "z": z + (-1 if kant else 1), "k": Palet.DAKPAN[2]})
	Vorm.bx(v, -3, 8, 0, 2, 7, 2, Palet.BAKSTEEN[2])
	Vorm.bx(v, -3, 14, 0, 2, 1, 2, WIT[1])
	# de deur, rond van boven, en twee raampjes met licht
	Vorm.bx(v, 5, 0, -2, 1, 4, 3, Palet.MINT[4])
	Vorm.bx(v, 5, 4, -1, 1, 1, 1, Palet.MINT[4])
	Vorm.bx(v, 5, 7, -1, 1, 2, 2, Palet.LICHT)
	for x in [-4, 0]: Vorm.bx(v, x, 2, 4, 2, 2, 1, Palet.LICHT)
	return v

## Rook uit de schoorsteen: bolletjes die omhoog gaan, groter worden en verdwijnen. Voetpunt: de schoorsteen.
static func damp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(56, 66, false, Image.FORMAT_RGBA8)
	for i in range(5, -1, -1):
		var t := (i + k / 4.0) / 6.0
		var m := Vector2(44.0 - 26.0 * pow(t, 1.5) + 2.0 * sin(t * 8.0), 63.0 - 52.0 * t)
		var r := 2.0 + 6.6 * pow(t, 0.8)
		for y in 66:
			for x in 56:
				var q := Vector2(x + 0.5, y + 0.5) - m
				var bol := minf(q.length() - r, minf((q - Vector2(-r * 0.8, r * 0.3)).length() - r * 0.72, (q - Vector2(r * 0.75, r * 0.35)).length() - r * 0.6))
				if bol > 0.0: continue
				if t > 0.9 and (x + y) % 2 == 0: continue
				if t > 0.96 and y % 2 == 0: continue
				var c: Color = WIT[0]
				if q.y > r * 0.35: c = Color("#D9D3EA")
				elif q.x < -r * 0.9: c = Color("#ECE8F4")
				img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -44, -63)

# ------------------------------------------------------------------ in de beek

const Leven := preload("res://plekken/beekweg/leven.gd")
static func vis(p := {}) -> Art.Plaat: return Leven.vis(p)

## Lisdodde met dunne bladen die wuiven. kolven = hoeveel bruine sigaren.
static func lis(p := {}) -> Art.Plaat:
	var t := Penseel.new(44, 44)
	var zaad: int = p.get("zaad", 1)
	var waai: float = [0.0, 1.2, 2.0, 1.0][int(p.get("beeld", 0)) % 4]
	for i in 15:
		var r := Ruis.heel(i, 1, zaad)
		var x := 22.0 - 11.0 + 22.0 * fposmod(i * 0.618, 1.0)
		var lang := 11.0 + r % 13 - absf(x - 22.0) * 0.3
		var naar := (r / 13 % 9 - 4) * 1.1 + waai
		var toon := 1 + r / 7 % 3
		for j in int(lang):
			var f := j / lang
			t._stip(int(x + naar * f * f), 40 - j + i % 3, Palet.LOOF[clampi(toon + (1 if f < 0.35 else 0), 0, 5)])
			if f < 0.6: t._stip(int(x + naar * f * f) + 1, 40 - j + i % 3, Palet.LOOF[clampi(toon + 1, 0, 5)])
	for i in int(p.get("kolven", 3)):
		var x: float = [17.0, 24.0, 29.0][i]
		var lang: int = [25, 31, 21][i]
		for j in lang:
			var q := int(x + waai * 1.2 * j * j / (lang * lang))
			if j > lang - 10 and j < lang - 2:
				for w in 3: t._stip(q - 1 + w, 40 - j, Palet.HOUT[[5, 4, 3][w]])
			else: t._stip(q, 40 - j, Palet.LOOF[3])
	return Art.Plaat.new(t.klaar(), -22, -40)

## Hoog gras met bloemen, helemaal vooraan. Uit Leesspel (plekken/beek/modellen.gd), GPL-3.0-or-later, zelfde eigenaar.
static func pol(p := {}) -> Art.Plaat:
	var t := Penseel.new(100, 54)
	var br: float = p.get("breed", 30.0)
	var h: float = p.get("hoog", 24.0)
	var z: int = p.get("zaad", 1)
	for i in int(br * 1.7):
		var r := Ruis.heel(i, 1, z)
		var x := -br + 2.0 * br * fposmod(i * 0.618, 1.0)
		var lang := h * (0.55 + 0.45 * Ruis.punt(i, 2, z)) * (1.0 - 0.45 * absf(x) / br)
		var naar := (r % 13 - 6) * 0.9
		var toon := 2 + r / 13 % 3
		for j in int(lang):
			var f := j / lang
			for w in (2 if f < 0.6 else 1): t._stip(50 + int(x + naar * f * f) + w, 50 - j, Palet.GRAS[clampi(toon + (1 if f < 0.35 else 0) - w, 0, 6)])
		if p.has("bloem") and i % 9 == 0:
			t.ov(50 + x + naar, 50 - lang, 2.6, 2.2, p.bloem, {"toon": 1, "lijn": false})
			t._stip(50 + int(x + naar), int(50 - lang), Palet.GEEL[2] if p.bloem != Palet.GEEL else Palet.GEEL[4])
	return Art.Plaat.new(t.klaar(false), -50, -44)

# ------------------------------------------------------------------ het hele weggetje een meer (voetpunt: de pixel van voxel nul)

const O := Vector2i(135, 96)
const MEER := [[-20, 236], [20, 226], [62, 206], [78, 186], [118, 172], [160, 164], [206, 166], [246, 158], [300, 160], [300, 262], [262, 262], [214, 258], [186, 270], [182, 290], [158, 304], [118, 310], [92, 300], [72, 304], [64, 300], [74, 284], [92, 272], [78, 258], [46, 256], [-20, 268]]

static var _diep := PackedFloat32Array()         ## hoe ver elke pixel van de oever ligt (onder nul = droog); een keer uitgerekend voor alle beeldjes
static func _meet() -> void:
	var pt := PackedVector2Array()
	for q in MEER: pt.append(Vector2(q[0], q[1] * 2.0))
	_diep.resize(270 * 360)
	_diep.fill(-1.0)
	for y in range(150, 320):
		for x in 270:
			var q := Vector2(x + 0.5, y * 2.0 + 1.0)
			var af := 1e9
			for i in pt.size(): af = minf(af, q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, pt[i], pt[(i + 1) % pt.size()])))
			_diep[y * 270 + x] = sqrt(af) * (1.0 if Geometry2D.is_point_in_polygon(q, pt) else -1.0) + (Ruis.wolk(x + 90, y * 2.0, 22.0, 5) - 0.5) * 12.0

## 0 tot en met 3: het water glinstert.
static func meer(p := {}) -> Art.Plaat:
	if _diep.is_empty(): _meet()
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for y in range(150, 320):
		for x in 270:
			var af := _diep[y * 270 + x]
			if af < 0.0: continue
			var px := Vector2i(x - O.x, y - O.y)
			var c := WaterStof.kleur(Vector2i.ZERO, px, 1, "beek")
			if af < 2.2: c = c.lightened(0.62 if Ruis.punt(x / 3, y, 4) > 0.3 else 0.34)
			elif af < 7.0: c = c.lightened(0.24)
			elif af < 13.0: c = c.lightened(0.10)
			elif af > 34.0: c = Color(c.r * 0.93, c.g * 0.965, c.b * 0.985)
			if af > 9.0 and WaterStof._glans(px, 3, k, 4, 30, 0): c = Palet.WATER[0]
			img.set_pixel(x, y, c)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - O.x, r.position.y - O.y)

# ------------------------------------------------------------------ het zilveren spoor (voetpunt: de pixel van voxel nul)

## Twee stukken weg; ertussen ligt op elke steen een veegje.
const SPOOR := [[[52, 293], [74, 306], [104, 302], [122, 290], [122, 274], [112, 261], [109, 250]],
	[[204, 193], [213, 185], [209, 174], [186, 164], [154, 157], [137, 148], [143, 139], [170, 131], [189, 124], [196, 116], [203, 109]]]
const VEEG := [[110, 240], [133, 229], [156, 218], [179, 206], [201, 195]]

static func _lijn(l: Array) -> Curve2D:
	var c := Curve2D.new()
	for i in l.size():
		var a := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var e := Vector2(l[mini(l.size() - 1, i + 1)][0], l[mini(l.size() - 1, i + 1)][1])
		c.add_point(Vector2(l[i][0], l[i][1]), (a - e) / 6.0, (e - a) / 6.0)
	return c

static func slakkenspoor(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var lijnen: Array = SPOOR.map(_lijn)
	for w in VEEG: lijnen.append(_lijn([[w[0] - 5, w[1] + 2], [w[0], w[1]], [w[0] + 5, w[1] - 2]]))
	for c: Curve2D in lijnen:
		var lang := c.get_baked_length()
		var n := int(lang * 2.0)
		for i in n + 1:
			var q := c.sample_baked(lang * i / n)
			var ver := clampf((q.y - 104.0) / 200.0, 0.0, 1.0)
			var dik := lerpf(0.7, 3.4, ver)
			q.x += sin(i * 0.06) * 1.4 * ver * float(lang > 40.0)
			for y in range(floori(q.y - dik * 0.6), ceili(q.y + dik * 0.6) + 1):
				for x in range(floori(q.x - dik), ceili(q.x + dik) + 1):
					if x < 0 or y < 0 or x > 269 or y > 359: continue
					var d := Vector2((x + 0.5 - q.x) / dik, (y + 0.5 - q.y) / (dik * 0.62)).length()
					if d > 1.0: continue
					var kl := Color("#B4C4E8") if d > 0.62 else (Color("#F4F9FF") if Ruis.vlek(x, y * 2.0, 9.0, 6) > 0.42 else Color("#D6E2F8"))
					if img.get_pixel(x, y).a == 0.0 or kl.r > img.get_pixel(x, y).r: img.set_pixel(x, y, kl)
	# twinkels die om de beurt oplichten
	var nr := 0
	for c: Curve2D in lijnen:
		var lang := c.get_baked_length()
		for i in maxi(1, int(lang / 17.0)):
			nr += 1
			if nr % 4 != k: continue
			var q := c.sample_baked(lang * (i + 0.5) / maxi(1, int(lang / 17.0)))
			var s := 1 + int(q.y > 180) + 2 * int(q.y > 250)
			for j in range(-s, s + 1):
				for z: Vector2i in [Vector2i(j, 0), Vector2i(0, j)]:
					var w := Vector2i(q) + z
					if w.x >= 0 and w.y >= 0 and w.x < 270 and w.y < 360: img.set_pixelv(w, Color("#FFFFFF"))
	return Art.Plaat.new(img.get_region(Rect2i(30, 98, 200, 218)), 30 - O.x, 98 - O.y)
