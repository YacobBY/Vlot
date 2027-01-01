# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dorpsplein/leven.gd"
## Het plein van het dorp in de winter: de toren, de huizen met hun sneeuwdaken, de stoep (of de soep), de borden en de lampjes. Wat klein is en iets doet staat in leven.gd.
## Een huis kijkt naar +z (linksonder); met "om": true naar +x (rechtsonder). Ramen, deuren en luiken zijn naar die van de markt van Leesspel (plekken/markt/modellen.gd, zelfde licentie).

static func tabel() -> Dictionary:
	return super().merged({"toren": toren, "woning": woning, "stoep": stoep, "soep": soep, "klok": klok, "staart": staart, "slinger": slinger, "lantaren": lantaren, "bord": bord, "vlokken": vlokken, "klokken": klokken, "poten": poten})

static func _om(v: Array, p: Dictionary) -> Array: return Vorm.draai(v) if p.get("om", false) else v

# ------------------------------------------------------------------ sneeuw

## Sneeuw op een randje: een laag op de bovenkant, met bobbels. f geeft de hoogte.
static func _pak(v: Array, x0: int, x1: int, y: int, z0: int, z1: int, zaad: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var h := 1 + int(Ruis.vlek(x + zaad * 7, z, 4.0, zaad) > 0.5)
			for i in h: v.append({"x": x, "y": y + i, "z": z, "k": S[0] if i == h - 1 else S[1]})

static func _ijspegels(v: Array, x0: int, x1: int, y: int, z: int, zaad: int) -> void:
	for x in range(x0, x1 + 1):
		if Ruis.punt(x, 1, zaad) < 0.34: Vorm.bx(v, x, y - Ruis.heel(x, 2, zaad) % 3, z, 1, 1 + Ruis.heel(x, 2, zaad) % 3, 1, Palet.WATER[0])

# ------------------------------------------------------------------ huizen

static func _glas(nacht: bool, x: int, y: int) -> Color:
	if nacht: return Palet.LICHT if (x + y) % 5 else Palet.LICHT_D
	return Palet.BLAUW[0] if posmod(x - y, 7) in [0, 1] else Palet.BLAUW[1].lerp(Palet.GEEL[0], 0.25)

static func _raam(v: Array, x: int, y: int, b: int, h: int, luik, nacht: bool) -> void:
	Vorm.bx(v, x - 1, y - 1, 1, b + 2, h + 2, 1, WIT[0])
	for i in b:
		for j in h:
			if i == b / 2 or j == h * 2 / 3: continue
			Vorm.bx(v, x + i, y + j, 1, 1, 1, 1, _glas(nacht, x + i, y + j))
	Vorm.bx(v, x - 1, y - 2, 1, b + 2, 1, 2, WIT[1])
	_pak(v, x - 1, x + b, y - 1, 2, 2, x + y)
	if luik != null:
		for x0 in [x - 5, x + b + 1]:
			Vorm.bx(v, x0, y - 1, 1, 4, h + 2, 1, luik[3])
			for i in range(1, 3): for j in range(0, h): if j != h / 2: Vorm.bx(v, x0 + i, y + j, 1, 1, 1, 1, luik[2])

static func _deur(v: Array, x: int, rij: Array, nacht: bool, b := 11) -> void:
	Vorm.bx(v, x, 0, 1, b, 21, 1, WIT[0])
	Vorm.bx(v, x + 1, 0, 1, b - 2, 17, 1, rij[3])
	for i in range(1, b - 3):
		for j in range(2, 15):
			if j in [7, 8] or i == (b - 2) / 2: continue
			Vorm.bx(v, x + 1 + i, j, 1, 1, 1, 1, rij[2])
	for i in b - 2: for j in 2: Vorm.bx(v, x + 1 + i, 18 + j, 1, 1, 1, 1, _glas(nacht, i, j))
	Vorm.bx(v, x + b - 4, 8, 2, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, x - 1, 0, 1, b + 2, 1, 4, Palet.STEEN[1])
	_pak(v, x - 1, x + b, 21, 1, 2, x)

static func _muurkleur(rij: Array, a: int, y: int, zaad: int) -> Color:
	if y < 3: return Palet.STEEN[3 if (a + zaad) % 6 == 0 or y == 2 else 2]
	if Ruis.vlek(a + zaad * 40, y, 10.0, zaad) < 0.30: return rij[1].lerp(rij[2], 0.55)
	return rij[2] if y % 4 == 1 and Ruis.punt(floori(a / 3.0), y, zaad) < 0.10 else rij[1]

## Een huis van het dorp, onder een dik pak sneeuw. lang, hoog (muur), nok (hoe hoog het dak is), muur, dak, luik, deur (plek), ramen [[x, y, b, h]], top ("goot": de goot aan de voorkant, of "punt": een puntgevel), schoorsteen (plek), pot (true: een pan als uithangbord), nacht, zaad.
static func woning(p := {}) -> Array:
	var v: Array = []
	var l: int = p.get("lang", 26)
	var h: int = p.get("hoog", 23)
	var n: int = p.get("nok", 15)
	var muur: Array = p.get("muur", Palet.PLEISTER)
	var dak: Array = p.get("dak", Palet.DAKPAN)
	var luik = p.get("luik")
	var nacht: bool = p.get("nacht", false)
	var zaad: int = p.get("zaad", 1)
	for a in l: for y in h: v.append({"x": a, "y": y, "z": 0, "k": _muurkleur(muur, a, y, zaad)})
	if p.get("top", "goot") == "goot":
		for z in range(-n * 2, 0):                                   # de zijkant, met zijn punt
			var t := h + mini(-z, n * 2 + z)
			for y in t: v.append({"x": l - 1, "y": y, "z": z, "k": _muurkleur(muur, z + 90, y, zaad + 3)})
		for k in range(0, n + 4):
			for x in range(-1, l + 2):
				var y := h - 2 + k
				var z := 3 - k
				var pan: Color = dak[3] if k % 3 == 2 else dak[1 + Ruis.heel(x / 3 + 20, k / 3, zaad) % 2]
				v.append({"x": x, "y": y, "z": z, "k": pan if x < l + 1 else WIT[1]})
				# sneeuw erop: bijna overal, onderaan dikker; bij de nok en de schoorsteen komen de pannen erdoor
				var warm := Vector2((x - float(p.get("schoorsteen", -40)) - 2.5) * 0.8, k - float(n) + 4.0).length() + (Ruis.vlek(x, k, 3.0, zaad + 4) - 0.5) * 4.0
				if (warm < 6.4 or (k > 2 and k < 6 and Ruis.wolk(x + zaad * 31, k, 7.0, zaad + 4) < 0.20)) and k > 1: continue
				var d := 2 if k < 3 else 1
				for i in d: v.append({"x": x, "y": y + 1 + i, "z": z, "k": S[0] if Ruis.vlek(x, k * 1.4, 6.0, zaad + 9) > 0.42 else S[1]})
				if k == 0 and Ruis.punt(x >> 1, 3, zaad) < 0.6: v.append({"x": x, "y": y, "z": z + 1, "k": S[0]})
		_pak(v, -1, l, h + n + 1, -n - 1, -n + 1, zaad)
		_ijspegels(v, 0, l, h - 3, 3, zaad)
	else:
		var half := l / 2
		for j in range(0, half + 1): for a in range(j, l - j): v.append({"x": a, "y": h + j, "z": 0, "k": _muurkleur(muur, a, h + j, zaad)})
		for z in range(-26, 0): for y in h: v.append({"x": l - 1, "y": y, "z": z, "k": _muurkleur(muur, z + 90, y, zaad + 3)})
		for j in range(-2, half + 1):
			for z in range(-26, 4):
				for kant: int in [0, 1]:
					var x: int = l - 1 - j if kant else j
					var y := h + j
					v.append({"x": x, "y": y, "z": z, "k": WIT[1] if z >= 2 else dak[1 + Ruis.heel(z / 3 + 30, j / 3, zaad) % 2]})
					var dun := Ruis.wolk(z + zaad * 31, j * 1.5, 8.0, zaad + 4)
					if z < 2 and dun < 0.26: continue
					v.append({"x": x, "y": y + 1, "z": z, "k": S[0] if Ruis.vlek(z, j * 1.4, 6.0, zaad + 9) > 0.42 else S[1]})
		_pak(v, half - 1, half + 1, h + half + 1, -26, 3, zaad)
		for y in range(-4, 5): for x in range(-4, 5):                  # een rond raampje in de punt
			var d := Vector2(x, y).length()
			if d < 3.9: Vorm.bx(v, half + x, h + 4 + y, 1, 1, 1, 1, WIT[0] if d > 2.6 else _glas(nacht, x, y))
	if p.has("schoorsteen"):
		var cx: int = p["schoorsteen"]
		var cy := h + n - 6
		Vorm.bx(v, cx, cy - 4, -n + 2, 6, 17, 6, Palet.BAKSTEEN[2])
		for q in v: if q["k"] == Palet.BAKSTEEN[2] and (int(q["y"]) % 3 == 0): q["k"] = Palet.BAKSTEEN[3]
		Vorm.bx(v, cx - 1, cy + 13, -n + 1, 8, 1, 8, Palet.STEEN[2])
		_pak(v, cx - 1, cx + 6, cy + 14, -n + 1, -n + 8, zaad)
	if p.has("deur"): _deur(v, p["deur"], p.get("deurrij", Palet.MINT), nacht)
	for r in p.get("ramen", []): _raam(v, r[0], r[1], r[2], r[3], luik, nacht)
	if p.get("pot", false):                                          # het eethuis: een koperen soeppan als uithangbord
		var x := int(p["deur"]) + 13
		Vorm.bx(v, x, 33, 1, 1, 1, 9, Palet.STEEN[5])
		for z in [4, 9]: Vorm.bx(v, x, 30, z, 1, 3, 1, Palet.STEEN[5])
		for y in 8:
			var r: float = [3.4, 4.4, 5.0, 5.2, 5.2, 5.2, 5.2, 5.7][y]
			for xx in range(-6, 7): for zz in range(-6, 7):
				var d := Vector2(xx, zz).length()
				if d <= r + 0.1: v.append({"x": x + xx, "y": 22 + y, "z": 7 + zz, "k": WIT[0] if y == 7 else (Palet.ROOD[3] if y < 2 else (Palet.ROOD[1] if xx - zz > 4 and y < 6 else Palet.ROOD[2]))})
		for xx in range(-4, 5): for zz in range(-4, 5): if Vector2(xx, zz).length() < 4.3: v.append({"x": x + xx, "y": 29, "z": 7 + zz, "k": S[1]})
		for q in [[6, 7], [-7, 7]]: Vorm.bx(v, x + int(q[0]), 27, q[1], 2, 1, 1, Palet.STEEN[5])
	return _om(v, p)

# ------------------------------------------------------------------ de toren

const TB := 19                   ## breed en diep
const TH := 49                   ## hoog, zonder spits
const KLOK_Y := 40
const GAT_Y := 20                ## onderkant van het galmgat waar de staart uit hangt

## De toren: lichte stenen, hoekblokken, een galmgat naar rechts, een deur naar links, en een leien spits onder de sneeuw. De klok is een los ding.
static func toren(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	var steen := func(a: int, y: int, zaad: int) -> Color:
		if a < 3 or a > TB - 4:
			if posmod(y, 8) < 4 or (a in [0, 1, TB - 1, TB - 2]): return Palet.ROTS[1] if posmod(y, 8) != 3 else Palet.ROTS[2]
		if y in [16, 17]: return WIT[1]
		var rij := floori(y / 3.0)
		if posmod(y, 3) == 2 or posmod(a + (3 if rij & 1 else 0), 7) == 0: return Palet.PLEISTER[2]
		return Palet.PLEISTER[0] if Ruis.punt(floori((a + (3 if rij & 1 else 0)) / 7.0), rij, zaad) > 0.4 else Palet.PLEISTER[1]
	for y in TH:
		for a in TB:
			var gat := Vector2(a - 9, maxf(0.0, y - GAT_Y - 8)).length() < 4.6 and y >= GAT_Y and y < GAT_Y + 14
			if gat: v.append({"x": TB - 3, "y": y, "z": a, "k": Color("#5A4E66")})
			else: v.append({"x": TB - 1, "y": y, "z": a, "k": steen.call(a, y, 3)})
			v.append({"x": a, "y": y, "z": TB - 1, "k": steen.call(a, y, 5)})
			if y in [GAT_Y + 1] and absi(a - 9) < 5: for x in [TB - 3, TB - 2]: v.append({"x": x, "y": GAT_Y - 1, "z": a, "k": WIT[1]})
	# een lijstje en een vensterbank om het gat, met sneeuw
	for a in range(3, 16):
		for y in range(GAT_Y, GAT_Y + 15):
			var d := Vector2(a - 9, maxf(0.0, y - GAT_Y - 8)).length()
			if d >= 4.6 and d < 6.0: v.append({"x": TB, "y": y, "z": a, "k": WIT[0]})
	Vorm.bx(v, TB, GAT_Y - 2, 2, 2, 2, 15, WIT[1])
	# dezelfde boog naar links, met luiken ervoor
	for a in range(3, 16):
		for y in range(GAT_Y, GAT_Y + 15):
			var d := Vector2(a - 9, maxf(0.0, y - GAT_Y - 8)).length()
			if d < 6.0: v.append({"x": a, "y": y, "z": TB, "k": WIT[0] if d >= 4.6 else (Palet.BLAUW[3] if y % 3 else Palet.BLAUW[4])})
	Vorm.bx(v, 2, GAT_Y - 2, TB, 15, 2, 2, WIT[1])
	_pak(v, 2, 16, GAT_Y, TB, TB + 1, 3)
	# de deur, links onder
	for a in range(4, 17):
		for y in range(0, 15):
			var d := Vector2(a - 10, maxf(0.0, y - 8)).length()
			if d < 6.4: v.append({"x": a, "y": y, "z": TB, "k": WIT[0] if d >= 5.0 else (Palet.ROOD[3] if (a % 3 == 0) else Palet.ROOD[2])})
			if d < 5.0 and y in [3, 10]: v.append({"x": a, "y": y, "z": TB, "k": Palet.STEEN[5]})
	Vorm.bx(v, 13, 6, TB + 1, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, 3, 0, TB, 15, 1, 4, Palet.STEEN[1])
	# een rand, en de spits
	Vorm.bx(v, -1, TH, -1, TB + 2, 2, TB + 2, WIT[1])
	_pak(v, -1, TB, TH + 2, -1, TB, 2)
	for k in 20:
		var r := 9.6 * pow(1.0 - k / 20.0, 0.86) + (1.4 if k < 2 else 0.0)
		for x in range(-1, TB + 1):
			for z in range(-1, TB + 1):
				var d := maxi(absi(x - 9), absi(z - 9))
				if d > r or (d < r - 2.0 and k < 18): continue
				var sneeuw := Ruis.wolk(x * 1.3 + z * 0.7 + 40, k * 1.3, 7.0, 6) > (0.34 if k > 3 else 0.1)
				v.append({"x": x, "y": TH + 2 + k, "z": z, "k": (S[0] if Ruis.punt(x, k + z, 3) > 0.25 else S[1]) if sneeuw else (Palet.BLAUW[3] if k % 3 else Palet.BLAUW[4])})
	Vorm.ell(v, 9, TH + 23, 9, 1.4, 1.4, 1.4, Palet.GEEL[2])
	Vorm.bx(v, 9, TH + 24, 9, 1, 3, 1, Palet.GEEL[3])
	return v

## De klok van de toren, aan allebei de kanten. beeld 0: vijf over tien; 1 tot 3: de wijzers draaien rond. licht (true): 's avonds brandt er een lamp achter.
static func klok(p := {}) -> Array:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for a in range(-7, 8):
		for y in range(-7, 8):
			var d := Vector2(a, y).length()
			if d > 7.3: continue
			var c: Color = Palet.GEEL[3] if d > 6.2 else (Palet.LICHT if p.get("licht", false) else WIT[0])
			if d > 4.6 and d < 6.0 and (absi(a) < 1 or absi(y) < 1): c = Palet.STEEN[4]
			for q in [[TB, y, 9 - a], [9 + a, y, TB]]: v.append({"x": q[0], "y": KLOK_Y + int(q[1]), "z": q[2], "k": c})
	var grote: Vector2 = Vector2.from_angle(deg_to_rad(90.0 - [30.0, 120.0, 210.0, 300.0][k]))
	var kleine: Vector2 = Vector2.from_angle(deg_to_rad(90.0 - [300.0, 320.0, 340.0, 0.0][k]))
	for w in [[grote, 4.6], [kleine, 3.0]]:
		for i in range(0, int(float(w[1]) * 2.0) + 1):
			var q: Vector2 = w[0] * (i / 2.0)
			for d in [[TB + 1, 9 - roundi(q.x)], [9 + roundi(q.x), TB + 1]]: v.append({"x": d[0], "y": KLOK_Y + roundi(q.y), "z": d[1], "k": OOG})
	return v

const HAAR := [Color("#90A5C6"), Color("#A3B6D3"), Color("#8499BC")]      ## de vacht, de pluim en de strik van kern/dieren/beest.gd
const DIEP := Color("#6C80A6")
const PUNT := Color("#B9CAE2")
const PLUIM := Color("#D3DEEE")
const STRIK := [Color("#FFE49A"), Color("#F5C95C"), Color("#E3AC3E"), Color("#B9802F")]

## Een lok haar van a naar b: breed in het midden, spits aan het eind, licht van rechts, en een donker randje links zodat hij loskomt van de lok eronder.
static func _lok(img: Image, a: Vector2, b: Vector2, w: float, k: Color, punt: Color) -> void:
	var as_ := b - a
	var lang := as_.length()
	as_ /= lang
	var dwars := Vector2(-as_.y, as_.x)
	for y in range(floori(minf(a.y, b.y) - w) - 1, ceili(maxf(a.y, b.y) + w) + 2):
		for x in range(floori(minf(a.x, b.x) - w) - 1, ceili(maxf(a.x, b.x) + w) + 2):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
			var q := Vector2(x + 0.5, y + 0.5) - a
			var t := q.dot(as_) / lang
			if t < -0.12 or t > 1.0: continue
			var buik := 0.0
			if t > 0.3: buik = sin((t - 0.3) * 2.6) * w * 0.16              # hij krult een beetje op
			var d := q.dot(dwars) + buik
			var half := w * (0.86 + 0.14 * sin(t * PI)) * (1.0 if t < 0.45 else pow(maxf(0.0, 1.0 - (t - 0.45) / 0.55), 0.72))
			if absf(d) > half: continue
			var l := -d / maxf(half, 0.6)                                # plus = de rechterkant
			var c := k.lerp(punt, clampf((t - 0.5) * 1.7, 0.0, 0.9))
			if l < -0.55: c = c.lerp(DIEP, 0.62)
			elif l < -0.10: c = c.lerp(DIEP, 0.20)
			elif l > 0.40: c = c.lerp(Color.WHITE, 0.16)
			img.set_pixel(x, y, c)

## De staart van het beest: hij hangt uit het galmgat tot op de stoep, zo lang als een trap, met een gele strik erin. beeld 0 en 1: hij zwaait een beetje.
static func staart(p := {}) -> Art.Plaat:
	var k := 1.0 if int(p.get("beeld", 0)) == 0 else -0.5
	const B := 52
	const H := 82
	const KNOOP := 50.0
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var mid := func(y: float) -> float: return 26.0 + k * 4.0 * sin(y / 74.0 * 3.5) * y / 74.0
	var half := func(y: float) -> float: return 4.2 + 5.4 * pow(clampf(y / KNOOP, 0.0, 1.0), 0.85)
	for y in range(2, int(KNOOP) + 2):                               # eronder is hij dicht
		for x in B: if absf(x + 0.5 - mid.call(y)) < half.call(y): img.set_pixel(x, y, DIEP)
	for j in 7:                                                      # de lichte pluim, van buiten naar binnen
		var q: Array = [[-4.0, 69, -11.0, 3.4], [4.0, 69, 11.0, 3.4], [-3.0, 74, -7.5, 3.8], [3.0, 74, 7.5, 3.8], [-1.5, 78, -3.2, 4.2], [1.5, 77, 3.6, 4.2], [0.0, 80, 0.2, 4.2]][j]
		_lok(img, Vector2(float(mid.call(KNOOP)) + q[0], KNOOP - 2), Vector2(float(mid.call(float(q[1]))) + q[2], q[1]), q[3], PLUIM.lerp(HAAR[1], 0.45 if j < 2 else (0.25 if j < 4 else 0.0)), PLUIM.lerp(Color.WHITE, 0.3))
	for rij in range(7, -1, -1):                                     # kransen van lokken: de bovenste valt over de onderste
		var y0 := -4.0 + rij * 6.4
		var m: float = mid.call(y0 + 2)
		var h0: float = half.call(y0)
		var h1: float = half.call(y0 + 16)
		var w := 2.6 + rij * 0.22
		_lok(img, Vector2(m - h0 * 0.55, y0), Vector2(float(mid.call(y0 + 17)) - h1 - (5.4 if rij % 2 else 2.8), y0 + 17), w, HAAR[(rij + 2) % 3], PUNT)
		_lok(img, Vector2(m + h0 * 0.55, y0), Vector2(float(mid.call(y0 + 17)) + h1 + (2.8 if rij % 2 else 5.4), y0 + 17), w, HAAR[(rij + 1) % 3], PUNT)
		var opzij := 0.34 if rij % 2 else -0.34
		_lok(img, Vector2(m + opzij * h0, y0), Vector2(float(mid.call(y0 + 19)) + opzij * h1 * 1.3, y0 + 19), w + 1.0, HAAR[rij % 3], PUNT)
		if rij > 2: _lok(img, Vector2(m - opzij * h0, y0 + 2), Vector2(float(mid.call(y0 + 19)) - opzij * h1 * 1.2, y0 + 19), w + 0.4, HAAR[(rij + 1) % 3], PUNT)
	for y in 11:                                                     # bovenaan hangt hij nog binnen: daar is het donker
		for x in B:
			var c := img.get_pixel(x, y)
			if c.a > 0.0: img.set_pixel(x, y, c.lerp(Color("#4B4560"), [0.8, 0.8, 0.74, 0.64, 0.54, 0.44, 0.34, 0.26, 0.18, 0.10, 0.05][y]))
	var uit := _rand(img)
	var t := Penseel.new(B, H)                                        # de strik
	var m := Vector2(mid.call(KNOOP), KNOOP)
	t.vh([[m.x - 2, m.y], [m.x - 8, m.y + 11], [m.x - 3, m.y + 13], [m.x + 1, m.y + 2]], STRIK, {"toon": 2})
	t.vh([[m.x + 2, m.y], [m.x + 9, m.y + 10], [m.x + 4, m.y + 13], [m.x - 1, m.y + 2]], STRIK, {"toon": 1})
	t.ov(m.x - 9, m.y - 2.0, 8.4, 5.4, STRIK, {"hoek": 16.0, "toon": 1, "bol": true})
	t.ov(m.x + 9, m.y - 2.0, 8.4, 5.4, STRIK, {"hoek": -16.0, "toon": 1, "bol": true})
	t.ov(m.x, m.y - 0.5, 3.5, 3.6, STRIK, {"toon": 1, "bol": true})
	uit.blend_rect(t.klaar(), Rect2i(0, 0, B, H), Vector2i.ZERO)
	return Art.Plaat.new(uit, -26, -3)

# ------------------------------------------------------------------ de stoep, of de soep

const SL := 62                   ## zo lang langs de huizen, en zo breed
const SD := 12

static func stoep(_p := {}) -> Array:
	var v: Array = []
	for x in SL:
		for z in SD:
			var rand := z == SD - 1 or x == SL - 1
			var nr := Vector2i(floori((x + (4 if (z / 4) & 1 else 0)) / 8.0), z / 4)
			var voeg := posmod(x + (4 if (z / 4) & 1 else 0), 8) == 0 or z % 4 == 3
			var c: Color = Palet.STEEN[1] if rand else (Palet.STEEN[2] if voeg else Palet.PLEISTER[1].lerp(Palet.STEEN[1], 0.35 + 0.5 * Ruis.punt(nr.x, nr.y, 4)))
			v.append({"x": x, "y": 0, "z": z, "k": c})
			# geveegd, maar in de hoekjes ligt nog wat
			if Ruis.wolk(x + 9, z * 2.0, 9.0, 5) > 0.66 and not rand: v.append({"x": x, "y": 1, "z": z, "k": S[0]})
	return v

const BOUILLON := [Color("#FFD98C"), Color("#F7BE62"), Color("#EFA54C"), Color("#DD8B42"), Color("#B96C3C")]

## Precies waar de stoep hoort: een lange plas soep, met worteltjes, prei en damp. 3 beeldjes.
static func soep(p := {}) -> Art.Plaat:
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for x in range(-2, SL + 2):
		for z in range(-1, SD + 3):
			var af := maxf(maxf(-x - 0.0, x - SL + 1.0), maxf(-z + 0.0, z - SD + 1.0)) + (Ruis.wolk(x + 40, z + 20, 6.0, 3) - 0.5) * 4.0
			if af > 1.6: continue
			var golf := Ruis.vlek(x + k * 1.3, z * 1.6 - k, 6.0, 9)
			var c: Color = BOUILLON[0] if af > 0.5 else (BOUILLON[1] if golf > 0.62 else (BOUILLON[2] if golf > 0.3 else BOUILLON[3]))
			v.append({"x": x, "y": 0, "z": z, "k": c})
	for i in 15:                                                      # worteltjes, prei en erwten
		var x := 3 + i * 4 + Ruis.heel(i, 1, 6) % 3
		var z := 2 + Ruis.heel(i, 2, 6) % (SD - 4)
		var op := 1 if (i + k) % 3 == 0 else 0
		match i % 3:
			0:
				Vorm.cil(v, x, 1, z, 1.5, 1 + op, Color("#EE7F3B"))
				Vorm.bx(v, x, 1 + op, z, 1, 1, 1, Color("#FBC07A"))
			1:
				Vorm.cil(v, x, 1, z, 1.3, 1, Palet.GRAS[1])
				Vorm.bx(v, x, 1, z, 1, 1, 1, Palet.WITHOUT[0])
			2: for q in [[0, 0], [2, 1], [-1, 2]]: Vorm.bx(v, x + int(q[0]), 1, z + int(q[1]), 1, 1, 1, Palet.GRAS[4])
	var l: Array = [[Art.bak(v), 0, 0]]
	for i in 4:
		var m := Art.scherm(8 + i * 15, 5, 2)
		l.append([_damp(k, i), int(m.x), int(m.y)])
	return Plaatwerk.stapel(l)

static func _damp(k: int, nr: int) -> Art.Plaat:
	var img := Image.create_empty(22, 30, false, Image.FORMAT_RGBA8)
	for sliert in 2:
		for y in 30:
			var u := (29 - y) / (28.0 if sliert == 0 else 20.0)
			if u > 1.0: continue
			var m := 7.0 + sliert * 8.0 + sin((30 - y) * 0.30 - k * TAU / 3.0 + nr * 1.7 + sliert) * (0.8 + 2.2 * u)
			var w := 2.9 * sin(PI * pow(u, 0.75)) + 0.4
			for x in range(floori(m - w), ceili(m + w) + 1):
				if x < 0 or x >= 22 or absf(x + 0.5 - m) > w: continue
				if u > 0.72 and (x + y) % 2: continue
				img.set_pixel(x, y, Color("#FFFEFA") if x + 0.5 > m - 0.4 else Color("#D9D0DE"))
	return Art.Plaat.new(img, -11, -29)

# ------------------------------------------------------------------ licht en borden

## Lampjes tussen de huizen: twee bogen, van het huis links naar de toren en dan naar het huis rechts. aan: 0 uit, 1 en 2 ze branden om en om.
static func slinger(p := {}) -> Art.Plaat:
	var aan: int = p.get("aan", 0)
	const W := 266
	const H := 104
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var nr := 0
	for boog: Array in BOGEN:
		var a := Vector2(boog[0], boog[1])
		var b := Vector2(boog[2], boog[3])
		var n := int(a.distance_to(b) * 1.6)
		var was := 0.0
		for i in n + 1:
			var u := float(i) / n
			var q := a.lerp(b, u) + Vector2(0, float(boog[4]) * 4.0 * u * (1.0 - u))
			for d in 1: if img.get_pixel(int(q.x), int(q.y) + d).a == 0.0: img.set_pixel(int(q.x), int(q.y) + d, Color("#5D5670"))
			was += a.distance_to(b) / n
			if was > 12.5 and i > 3 and i < n - 3:
				was = 0.0
				_lampje(img, int(q.x), int(q.y) + 1, nr, aan)
				nr += 1
	return Art.Plaat.new(img, 0, 0)

const BOGEN := [[0, 50, 78, 10, 17], [152, 10, 262, 62, 20]]
const GLAS := [[Color("#F3C77C"), Color("#D99B55")], [Color("#E99A8C"), Color("#C66A62")], [Color("#A9CBEA"), Color("#7199C4")], [Color("#A9D3A8"), Color("#73A884")]]

static func _lampje(img: Image, x: int, y: int, nr: int, aan: int) -> void:
	var brandt := aan > 0 and (aan == 1 or nr % 2 == 0)
	if aan > 0:                                                      # de gloed eromheen
		var r := 10.0 if brandt else 6.4
		for dy in range(-10, 15):
			for dx in range(-11, 12):
				var d := Vector2(dx, dy - 3).length()
				if d > r or x + dx < 0 or x + dx >= img.get_width() or y + dy < 0 or y + dy >= img.get_height(): continue
				if img.get_pixel(x + dx, y + dy).a < 0.35: img.set_pixel(x + dx, y + dy, Color(Palet.LICHT_D, 0.36 if d < r * 0.62 else 0.17))
	for q in [[0, 0], [1, 0]]: img.set_pixel(x + int(q[0]), y + int(q[1]), Color("#5D5670"))
	const PEER := [".nn.", "naan", "naab", "nabb", ".bb."]
	for j in 5:
		for i in 4:
			var c: String = PEER[j][i]
			if c == "." or x - 1 + i < 0 or x - 1 + i >= img.get_width() or y + 1 + j >= img.get_height(): continue
			var k: Color = GLAS[nr % 4][0] if c == "a" else GLAS[nr % 4][1]
			if c == "n": k = (GLAS[nr % 4][1] as Color).darkened(0.18)
			if brandt: k = Palet.LICHT if c == "a" else (Palet.LICHT_D if c == "b" else Palet.VUUR)
			elif aan > 0: k = Palet.LICHT_D if c == "a" else Palet.VUUR
			img.set_pixel(x - 1 + i, y + 1 + j, k)

## De lantaarn van de plas (voorwerpen/winkels.gd), met een muts van sneeuw. aan (true).
static func lantaren(p := {}) -> Array:
	var v: Array = []
	var g := [Color("#6B6480"), Color("#564F6B"), Color("#453F58")]
	Vorm.bx(v, -3, 0, -3, 6, 2, 6, g[1])
	Vorm.bx(v, -2, 2, -2, 4, 2, 4, g[1])
	Vorm.bx(v, -1, 4, -1, 2, 28, 2, g[1])
	Vorm.bx(v, -3, 32, -3, 6, 1, 6, g[1])
	for x in range(-3, 3): for z in range(-3, 3): for y in range(33, 39):
		if x in [-3, 2] or z in [-3, 2]: v.append({"x": x, "y": y, "z": z, "k": g[1] if (x in [-3, 2] and z in [-3, 2]) else (Palet.LICHT if p.get("aan", false) else Palet.GEEL[0])})
	Vorm.bx(v, -4, 39, -4, 8, 1, 8, g[1])
	_pak(v, -4, 3, 40, -4, 3, 2)
	Vorm.bx(v, -2, 42, -2, 4, 1, 4, S[0])
	_pak(v, -4, 3, 0, 1, 4, 5)
	return v

## Een aanplakbord dat recht naar je toe staat: groot, licht en leeg. `daknaar`: het mutsje sneeuw. beeld is er niet: het spel zet er zelf letters op.
static func bord(p := {}) -> Art.Plaat:
	var b := 76
	var t := Penseel.new(b + 12, 92)
	t.schuif = Vector2(6, 14)
	var r: Array = Palet.HOUT
	for x in [5, b - 12]:                                               # palen, met sneeuw aan de voet
		t.bk(x, 4, x + 7, 76, r, {"toon": 4})
		t.ov(x + 3.5, 75, 9, 3.4, S, {"toon": 0})
	t.bk(0, 6, b, 54, r, {"toon": 3, "rond": 1.5})
	t.bk(4, 10, b - 4, 50, p.get("vel", Palet.PLEISTER), {"toon": 0, "glad": true})
	t.bk(4, 48, b - 4, 50, p.get("vel", Palet.PLEISTER), {"toon": 2, "glad": true, "lijn": false})
	t.bk(4, 10, b - 4, 11.4, p.get("vel", Palet.PLEISTER), {"toon": 2, "glad": true, "lijn": false})
	for q in [[6.5, 13], [b - 6.5, 13], [6.5, 47], [b - 6.5, 47]]: t.ov(q[0], q[1], 1.2, 1.2, Palet.STEEN, {"toon": 4, "lijn": false, "glad": true})
	# een afdakje met een dik pak sneeuw
	t.vh([[-5, 7], [3, 1], [b - 3, 1], [b + 5, 7]], p.get("dak", Palet.BLAUW), {"toon": 3})
	var zaad: int = p.get("zaad", 1)
	for i in 11:
		var u := i / 10.0
		t.ov(lerpf(-1, b + 1, u), 0.6 + 1.4 * absf(u - 0.5), 6.2, 3.6 + 1.6 * Ruis.punt(i, 2, zaad), S, {"toon": 0, "lijn": false, "glad": true})
	for i in 6: t.st([[6 + i * 12 + Ruis.heel(i, 1, zaad) % 6, 7], [6 + i * 12 + Ruis.heel(i, 1, zaad) % 6, 9 + Ruis.heel(i, 2, zaad) % 4]], 1.5, [Palet.WATER[0]], {"toon": 0, "glad": true})
	for x in [-3.5, b + 3.5]:                                           # aan elke kant hangt een lampje onder het afdak
		t.st([[x, 7], [x, 11]], 1.2, Palet.STEEN, {"toon": 5, "lijn": false, "glad": true})
		t.bk(x - 2.5, 11, x + 2.5, 17, [Palet.LICHT], {"toon": 0, "glad": true})
		t.bk(x - 2.5, 11, x + 2.5, 12.4, Palet.STEEN, {"toon": 5, "glad": true, "lijn": false})
		t.bk(x - 2.5, 16, x + 2.5, 17, Palet.STEEN, {"toon": 5, "glad": true, "lijn": false})
	return Art.Plaat.new(t.klaar(), -44, -90)

# ------------------------------------------------------------------ wat er uit de lucht valt

static func vlokken(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(270, 352, false, Image.FORMAT_RGBA8)
	for i in 96:
		var fase := posmod(k + i, 4)
		var x: int = Ruis.heel(i, 1, 5) % 262 + 4 + int([0, 1, 1, 0][fase]) * (1 if i % 2 else -1)
		var y := Ruis.heel(i, 2, 5) % 322 + 2 + fase * 6
		var a: float = [0.55, 1.0, 1.0, 0.5][fase]
		var vorm: Array = [[0, 0], [1, 0], [0, 1], [1, 1], [-1, 0], [-1, 1], [2, 0], [2, 1], [0, -1], [1, -1], [0, 2], [1, 2]] if i % 6 == 0 else ([[0, 0], [1, 0], [0, 1], [1, 1]] if i % 6 < 4 else [[0, 0]])
		for d in vorm: img.set_pixel(x + int(d[0]), y + int(d[1]), Color(1, 1, 1, a))
		if i % 6 == 0: for d in [[0, 3], [1, 3], [-1, 2], [3, 1]]: img.set_pixel(x + int(d[0]), y + int(d[1]), Color(0.72, 0.78, 0.90, a * 0.6))
	return Art.Plaat.new(img, 0, 0)

const WEKKER := ["..yy...yy..", ".yYYn.nYYy.", ".nnnnnnnnn.", "..nwwwwwn..", ".nwwwkwwwn.", ".nwwwkwwwn.", ".nwwwkkkwn.", ".nwwwwwwwn.", "..nwwwwwn..", "...nnnnn...", "..nn...nn.."]
const BEL := [["y", "#F5C95C"], ["Y", "#D99B3C"], ["n", "#8A4F58"], ["w", "#FFFDF6"], ["k", "#4A3F47"]]

## Het sneeuwt klokken: kleine wekkers die al tikkend omlaag dwarrelen, tussen een paar gewone vlokken. 4 beeldjes.
static func klokken(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(270, 352, false, Image.FORMAT_RGBA8)
	var kl := {}
	for q in BEL: kl[q[0]] = Color(q[1])
	var rood := [Color("#C9656A"), Color("#5E8FC4"), Color("#5FA58C"), Color("#8F78C0")]
	for i in 24:
		var fase := posmod(k + i, 4)
		var kol := i % 6
		var x: int = 8 + kol * 44 + Ruis.heel(i, 1, 9) % 26 + int([0, 1, 2, 1][fase])
		var y := 4 + (i / 6) * 84 + Ruis.heel(i, 2, 9) % 56 + fase * 5
		var eigen := kl.duplicate()
		eigen["n"] = rood[i % 4]
		var w := Teken.vel(WEKKER, eigen)
		if fase in [1, 3]:                                            # hij tikt: even scheef
			var s := Image.create_empty(13, 11, false, Image.FORMAT_RGBA8)
			for yy in 11: for xx in 11: if w.img.get_pixel(xx, yy).a > 0.0: s.set_pixel(xx + 1 + (1 if (yy < 4) == (fase == 1) else -1 if yy > 7 or yy < 4 else 0), yy, w.img.get_pixel(xx, yy))
			w = Art.Plaat.new(s, 0, 0)
		img.blend_rect(w.img, Rect2i(Vector2i.ZERO, w.img.get_size()), Vector2i(x, y))
	for i in 30:
		var fase := posmod(k + i, 4)
		var q := Vector2i(Ruis.heel(i, 5, 5) % 262 + 4, Ruis.heel(i, 6, 5) % 322 + 2 + fase * 6)
		for d in [[0, 0], [1, 0], [0, 1], [1, 1]]: if img.get_pixel(q.x + int(d[0]), q.y + int(d[1])).a == 0.0: img.set_pixel(q.x + int(d[0]), q.y + int(d[1]), Color(1, 1, 1, [0.55, 1.0, 1.0, 0.5][fase]))
	return Art.Plaat.new(img, 0, 0)

## De pootafdrukken van het beest: zo groot dat je erin kunt staan. Van de toren naar het midden van het plein.
static func poten(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(150, 160, false, Image.FORMAT_RGBA8)
	for q: Array in [[38, 12, 0.72], [66, 30, 0.80], [44, 56, 0.90], [80, 80, 1.0], [50, 108, 1.1], [92, 136, 1.2]]:
		var s: float = q[2]
		for deel: Array in [[0.0, 2.0, 10.0, 5.4], [-10.0, -4.4, 3.4, 2.5], [-3.6, -7.0, 3.5, 2.6], [3.8, -7.0, 3.5, 2.6], [10.2, -4.2, 3.4, 2.5]]:
			var m := Vector2(q[0] + deel[0] * s, q[1] + deel[1] * s)
			for y in range(int(m.y - deel[3] * s) - 1, int(m.y + deel[3] * s) + 3):
				for x in range(int(m.x - deel[2] * s) - 1, int(m.x + deel[2] * s) + 2):
					if x < 0 or y < 0 or x >= 150 or y >= 160: continue
					var d := Vector2((x + 0.5 - m.x) / (deel[2] * s), (y + 0.5 - m.y) / (deel[3] * s))
					if d.length() < 1.0: img.set_pixel(x, y, Color("#9DB0D6") if d.y - d.x * 0.4 < -0.30 else Color("#BCCBE6"))
					elif d.length() < 1.24 and d.y > 0.2: img.set_pixel(x, y, Color("#FFFFFF"))
	return Art.Plaat.new(img, 0, 0)
