# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De voordeur van Das: een deur in een oude boom, met een afdakje van rode pannen, een schoorsteen, een bel aan een touwtje en een lantaarn. En het zilveren spoor van Krul,
## dat van de deur over de heuvel terug de verte in loopt.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Vorm := preload("res://kern/vorm.gd")
const Kwast := preload("res://plekken/stapbeek/kwast.gd")
const M := preload("res://plekken/dashal/maten.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const OOG := Color("#4A3F47")
const BAST := [Color("#DCC3A4"), Color("#C2A084"), Color("#A3806B"), Color("#86665A"), Color("#6B4F4E"), Color("#553F43")]
const HOUT := [Color("#F6DDB2"), Color("#E6C393"), Color("#CFA476"), Color("#AF825C"), Color("#8B654C"), Color("#6B4D42")]
const DEUR := [Color("#C9EEDC"), Color("#9FDBC2"), Color("#78C2A8"), Color("#58A490"), Color("#43857A"), Color("#356A66")]
const PAN := [Color("#F9C0A2"), Color("#EFA186"), Color("#DE8470"), Color("#C26B62"), Color("#9D5558"), Color("#7B4650")]
const KEI := [Color("#FBF6EE"), Color("#E6DDDB"), Color("#CCC2C9"), Color("#AAA0B1"), Color("#877D95"), Color("#675F78")]
const GOUD := [Color("#FFF6C8"), Color("#FFE193"), Color("#F5C25F"), Color("#D69B49"), Color("#A87443"), Color("#7D5642")]
const IJZER := [Color("#B9BCD0"), Color("#8E92AC"), Color("#6B6F8D"), Color("#50536F"), Color("#3D3F57")]
const WARM := Color("#FFC873")

static func tabel() -> Dictionary:
	return {"boom": boom, "pijp": pijp, "deur_": deur_, "afdak": afdak, "bel_": bel_, "lamp_": lamp_, "raampje": raampje, "damp": damp, "spoor_": spoor_, "uil": uil, "ster": ster, "rookkrul": rookkrul, "niets": niets, "laarzen": laarzen, "potplant": potplant,
		"pol": load("res://plekken/stapbeek/modellen.gd").pol, "varen_": load("res://plekken/put/modellen.gd").varen_, "kroon": load("res://plekken/put/modellen.gd").kroon,
		"vuurvlieg": func(p := {}) -> Art.Plaat: return Beestjes.plaat("vuurvlieg", ["aan", "half", "uit", "half"][(int(p.get("beeld", 0)) + int(p.get("fase", 0))) % 4], 0)}

# ------------------------------------------------------------------ de boom

## Een dikke, holle boom. Voetpunt = het midden van de stam.
static func boom(_p := {}) -> Array:
	var v: Array = []
	for y in 120:
		var t := y / 120.0
		var r := 15.0 - 3.4 * t + 7.5 * pow(maxf(0.0, 1.0 - y / 15.0), 2.4) + 2.0 * pow(maxf(0.0, (y - 84) / 36.0), 2.0)
		var ruim := ceili(r + 2.0)
		for x in range(-ruim, ruim + 1):
			for z in range(-ruim, ruim + 1):
				var d2 := x * x + z * z
				if d2 > (r + 2.0) * (r + 2.0) or d2 < (r - 4.0) * (r - 4.0): continue
				var h := atan2(z, x)
				var rr := r + 0.9 * sin(h * 7.0 + y * 0.03) + (1.4 * sin(h * 5.0 + 0.6) if y < 13 else 0.0)
				var d := sqrt(d2)
				if d > rr or d < rr - 2.4: continue
				var g := Ruis.vlek(h * 13.0 + 40.0, y * 0.11, 1.6, 7)
				var c: Color = BAST[2]
				if g < 0.34: c = BAST[3]
				elif g > 0.70: c = BAST[1]
				if sin(h * 7.0 + y * 0.03) < -0.74: c = BAST[4]
				if y < 18 and Ruis.vlek(x + 30.0, z + y * 0.6, 6.0, 5) > 0.47 + y * 0.026: c = Palet.MOS[3 if Ruis.punt(x, y, 3) > 0.35 else 2]
				v.append({"x": x, "y": y, "z": z, "k": c})
	for q in [[29, -14, 3.6], [27, -3, 3.2], [-6, 30, 3.4], [8, 27, 2.8]]:                                  # wortels die in de grond verdwijnen
		for s in 15:
			var f := s / 14.0
			var m := Vector3(q[0] * lerpf(0.42, 1.0, f), lerpf(5.0, -1.0, pow(f, 0.7)), q[1] * lerpf(0.42, 1.0, f) + 1.6 * sin(f * 4.0))
			var r: float = q[2] * (1.0 - 0.62 * f)
			for x in range(floori(m.x - r), ceili(m.x + r) + 1):
				for y in range(maxi(0, floori(m.y - r)), ceili(m.y + r) + 1):
					for z in range(floori(m.z - r), ceili(m.z + r) + 1):
						if Vector3(x, y, z).distance_to(m) > r + 0.2: continue
						var k: Color = BAST[1] if (x + z * 2) % 5 == 0 else BAST[2 if (x * 2 + z) % 4 else 3]
						v.append({"x": x, "y": y, "z": z, "k": Palet.MOS[3] if Ruis.vlek(x + 9.0, z + y * 2.0, 5.0, 6) > 0.72 else k})
	# een tak naar rechts, waar de uil op zit
	var l := [[8, 48, -8, 2.8], [15, 52, -15, 2.2], [22, 53, -22, 1.7], [28, 56, -28, 1.2]]
	for i in l.size() - 1:
		for s in 9:
			var f := s / 8.0
			var p := Vector3(l[i][0], l[i][1], l[i][2]).lerp(Vector3(l[i + 1][0], l[i + 1][1], l[i + 1][2]), f)
			var r := lerpf(l[i][3], l[i + 1][3], f)
			for x in range(floori(p.x - r), ceili(p.x + r) + 1):
				for y in range(floori(p.y - r), ceili(p.y + r) + 1):
					for z in range(floori(p.z - r), ceili(p.z + r) + 1):
						if Vector3(x, y, z).distance_to(p) <= r + 0.2: v.append({"x": x, "y": y, "z": z, "k": BAST[1] if (x - z) % 5 == 0 else BAST[2 if (x - z) % 3 else 3]})
	# het dak van blad
	for q in [[-24, 92, 12, 9], [-12, 98, 13, 9], [0, 103, 13, 9], [12, 101, 12, 8], [23, 104, 11, 8], [-18, 110, 13, 9], [-2, 114, 13, 9], [14, 113, 12, 9], [28, 113, 9, 7], [-27, 76, 8, 6], [31, 60, 5, 4]]:
		Vorm.loof(v, q[0], q[1], -q[0], q[2], q[3], q[2], Palet.LOOF.slice(0, 6), {"zaad": 30 + int(q[0]), "ruw": 0.42})
	for q in [[9, 117, 9, 13, 9], [-5, 110, 15, 11, 8], [17, 108, -3, 11, 8], [6, 104, 12, 9, 6]]:            # en voor de stam langs, zodat hij echt in het blad verdwijnt
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[4], q[3], Palet.LOOF.slice(0, 6), {"zaad": 50 + int(q[0]), "ruw": 0.42})
	return v

## De schoorsteen, van baksteen, een beetje scheef. Voetpunt = midden boven, waar de rook begint.
static func pijp(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-24, -8, 24, 60)
	var b := [Color("#F2BFA6"), Color("#E2A08A"), Color("#CB8575"), Color("#AB6B66"), Color("#87555A")]
	t.vlak([[-8, 3], [8, 2], [6, 54], [-16, 54]], b, func(q: Vector2) -> float:
		var laag := int(floorf(q.y / 5.0))
		var voeg := fposmod(q.y, 5.0) < 1.0 or fposmod(q.x + (4.0 if laag % 2 else 0.0) + 40.0, 8.0) < 1.0
		return (3.6 if voeg else 1.6 + float(Ruis.heel(int((q.x + 44.0 + (4.0 if laag % 2 else 0.0)) / 8.0), laag, 5) % 3) * 0.5) - q.x * 0.05)
	t.bk(-10.5, -2, 10.5, 4, KEI, {"toon": 1, "rond": 1.0})
	t.schijf(0, -2, 6.4, 1.7, [IJZER[4]], 0)
	return t.plaat()

static func damp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(76, 78, false, Image.FORMAT_RGBA8)
	for i in range(5, -1, -1):
		var t := (i + k / 4.0) / 6.0
		var m := Vector2(16.0 + 40.0 * pow(t, 1.4) + 3.0 * sin(t * 7.0), 74.0 - 62.0 * t)
		var r := 2.6 + 8.0 * pow(t, 0.8)
		for y in range(maxi(0, int(m.y - r * 1.6)), mini(78, int(m.y + r * 1.6))):
			for x in range(maxi(0, int(m.x - r * 1.8)), mini(76, int(m.x + r * 1.8))):
				var q := Vector2(x + 0.5, y + 0.5) - m
				var bol := minf(q.length() - r, minf((q - Vector2(-r * 0.8, r * 0.3)).length() - r * 0.72, (q - Vector2(r * 0.75, r * 0.35)).length() - r * 0.6))
				if bol > 0.0: continue
				if t > 0.78 and (x + y) % 2 == 0: continue
				if t > 0.92 and y % 2 == 0: continue
				img.set_pixel(x, y, Color("#D9D3EA") if q.y > r * 0.35 else (Color("#ECE8F4") if q.x < -r * 0.9 else Palet.WITHOUT[0]))
	return Art.Plaat.new(img, -16, -74)

## Een wolkje rook in de vorm van een slakkenhuis: 0 heel, 1 het waait weg. Zelfde voetpunt als de rook.
static func rookkrul(p := {}) -> Art.Plaat:
	var weg := int(p.get("beeld", 0)) == 1
	var t := Kwast.nieuw(-20, -84, 70, 6)
	var r := [Palet.WITHOUT[0], Color("#F1EDF7"), Color("#D9D3EA"), Color("#C3BBDC")]
	for q in [[1, -5, 3.0], [6, -13, 3.8], [13, -21, 4.4]]: t.bol(q[0], q[1], q[2] * 1.2, q[2], r, {"lijn": 0.0, "bij": 0.2})
	var n := 46
	for i in n:                                                                       # van buiten naar binnen
		var f := 1.0 - float(i) / n
		var h := 1.1 + f * TAU * 1.75
		var q := Vector2(31, -45) + Vector2(cos(h), sin(h)) * (2.0 + 17.0 * f)
		t.bol(q.x, q.y, 2.5 + 1.8 * f, 2.3 + 1.6 * f, r, {"lijn": 0.10, "bij": 0.3})
	var pl: Art.Plaat = t.plaat(false)
	if weg: for y in pl.img.get_height(): for x in pl.img.get_width(): if (x + y) % 2 == 0: pl.img.set_pixel(x, y, Color(0, 0, 0, 0))
	return pl

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een vallende ster: 0 tot en met 3, van rechtsboven naar linksonder. Voetpunt = het midden van zijn baan.
static func ster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-70, -44, 60, 40)
	var c := Vector2([38.0, 14.0, -12.0, -36.0][k], [-26.0, -14.0, -1.0, 11.0][k])
	var lang: float = [12.0, 26.0, 30.0, 18.0][k]
	for i in int(lang):
		var q := c + Vector2(0.89, -0.45) * (i + 2.0)
		var f := 1.0 - i / lang
		t._stip(floori(q.x), floori(q.y), Color(Color("#FFF9E0"), 0.25 + 0.75 * f))
		if f > 0.45: t._stip(floori(q.x), floori(q.y) + 1, Color(Palet.LICHT, 0.25 + 0.6 * f))
	if k < 3:
		t.vlak([[c.x, c.y - 4], [c.x + 1.2, c.y - 1.2], [c.x + 4, c.y], [c.x + 1.2, c.y + 1.2], [c.x, c.y + 4], [c.x - 1.2, c.y + 1.2], [c.x - 4, c.y], [c.x - 1.2, c.y - 1.2]], [Color("#FFF9E0")], 0, {"lijn": 0.0})
	else: t.stippen([[c.x, c.y], [c.x - 3, c.y + 2], [c.x + 3, c.y + 3]], Palet.LICHT)
	return t.plaat(false)

# ------------------------------------------------------------------ de deur

static func _boog(q: Vector2, r: float, h: float) -> bool: return absf(q.x) < r and q.y < 0.0 and (q.y > -h or Vector2(q.x, q.y + h).length() < r)

## Zacht licht dat naar buiten toe minder wordt, in trappen: een laagje over wat erachter staat.
static func _gloed(b: int, h: int, o: Vector2, f: Callable) -> Art.Plaat:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in b:
			var t: float = f.call(Vector2(x + 0.5, y + 0.5) - o)
			if t <= 0.0: continue
			var trap := ceilf(t * 4.0 + (0.45 if (x + y) % 2 else 0.0) - 0.2) / 4.0
			if trap > 0.0: img.set_pixel(x, y, Color(WARM, clampf(trap, 0.0, 1.0) * 0.46))
	return Kwast.snij(img, -int(o.x), -int(o.y))

## De ronde deur. 0 dicht, 1 open: binnen is het warm, en het licht valt over de stoep en het pad. Voetpunt = midden onder.
static func deur_(p := {}) -> Art.Plaat:
	var open := int(p.get("beeld", 0)) == 1
	var t := Kwast.nieuw(-40, -74, 40, 14)
	# de stoep: twee halve ronde treden
	t.schijf(0, 1, 32, 8.5, KEI, func(q: Vector2) -> float: return 3.0 if q.y > 4.5 * sqrt(maxf(0.0, 1.0 - pow(q.x / 32.0, 2.0))) + 0.5 else 1.4 - q.x * 0.012)
	t.schijf(0, -2, 26, 6.0, KEI, func(q: Vector2) -> float: return 2.6 if q.y > 1.2 else 0.9 - q.x * 0.012)
	# de lijst
	t.schets(Rect2(-28, -72, 56, 74), func(q: Vector2) -> bool: return _boog(q, 25.5, 42.0), func(q: Vector2) -> float:
		var a := atan2(q.y + 42.0, q.x) if q.y < -42.0 else 0.0
		var r := Vector2(q.x, minf(0.0, q.y + 42.0)).length()
		return 1.7 - q.x * 0.03 + (0.9 if r > 24.0 else 0.0) + (1.2 if fposmod(a * 9.0 + 2.0, 7.0) < 0.5 and q.y < -42.0 else 0.0), HOUT)
	if not open:
		t.schets(Rect2(-22, -66, 44, 68), func(q: Vector2) -> bool: return _boog(q, 20.5, 42.0), func(q: Vector2) -> float:
			if fposmod(q.x + 42.0, 8.0) < 1.0: return 4.0
			return 2.1 - q.x * 0.03 + (0.8 if Ruis.vlek(q.x * 1.2, q.y * 0.18, 2.0, 4) > 0.7 else 0.0), DEUR, {"lijn": 0.4})
		for y in [-36, -12]:
			t.koker([[-19, y], [8, y]], 3.0, IJZER, {"bij": 0.2, "lijn": 0.25})
			t.bol(9, y, 2.4, 2.4, IJZER, {"bij": 0.2, "lijn": 0.25})
		# een rond raampje met een kruisje, waar licht achter brandt
		t.schijf(0, -48, 9.2, 9.2, HOUT, func(q: Vector2) -> float: return 1.6 - q.x * 0.08)
		t.schijf(0, -48, 6.8, 6.8, [Palet.LICHT, Palet.LICHT_D], func(q: Vector2) -> float: return 0.0 if (q - Vector2(1.5, -49.5)).length() < 5.0 else 1.0, {"lijn": 0.3})
		t.koker([[0, -55], [0, -41]], 1.4, [HOUT[2]], {"lijn": 0.0})
		t.koker([[-7, -48], [7, -48]], 1.4, [HOUT[2]], {"lijn": 0.0})
		t.bol(13.5, -24, 3.2, 3.2, GOUD, {"bij": 0.6})
		t.ring(13.5, -20, 3.4, 4.0, 1.3, [GOUD[2], GOUD[3]], {"toon": 0})
		return t.plaat()
	# open: een klein halletje vol licht
	t.schets(Rect2(-22, -66, 44, 68), func(q: Vector2) -> bool: return _boog(q, 20.5, 42.0), func(q: Vector2) -> float:
		if q.y > -9.0: return 3.0 if fposmod(q.x + q.y * 0.5 + 40.0, 7.0) < 1.0 else 2.0
		if absf(q.y + 9.0) < 1.2: return 4.0
		return 0.0 if (q - Vector2(4, -44)).length() < 20.0 else 1.0, [Palet.LICHT, Palet.LICHT_D, Palet.VUUR, Color("#D98F4E"), Color("#B9743F")], {"lijn": 0.45})
	# een kapstok met een mutsje en een sjaal, en een krukje met een pan erop
	t.koker([[-3, -40], [14, -40]], 2.0, HOUT, {"bij": 1.6, "lijn": 0.2})
	t.vlak([[0, -39], [6, -39], [6, -33], [3, -29], [0, -33]], Palet.HERFST, 3, {"lijn": 0.2})
	t.koker([[11, -39], [11, -26]], 3.6, Palet.ROOD, {"bij": 1.0, "lijn": 0.2})
	t.koker([[3, -14], [2, -5]], 1.8, HOUT, {"bij": 2.0, "lijn": 0.1})
	t.koker([[13, -14], [14, -5]], 1.8, HOUT, {"bij": 2.0, "lijn": 0.1})
	t.bk(0, -17, 16, -13, HOUT, {"toon": 2, "rond": 1.0})
	t.bk(3, -24, 13, -17, Palet.ROOD, {"toon": 2, "rond": 2.0})
	t.koker([[2, -24], [14, -24]], 1.8, Palet.WITHOUT, {"lijn": 0.2})
	# de deur zelf, naar binnen open, links
	t.vlak([[-20.5, 0], [-20.5, -42], [-18.5, -51], [-15, -57], [-11, -55], [-9.5, -45], [-9.5, -4]], DEUR, func(q: Vector2) -> float: return 3.6 if fposmod(q.x + 41.0, 4.0) < 1.0 else 2.4)
	t.bol(-12, -24, 1.8, 2.2, GOUD, {"bij": 0.6})
	# het licht dat naar buiten valt: zacht om de deur heen, en als een baan over de stoep en het pad
	var g := _gloed(200, 190, Vector2(100, 90), func(q: Vector2) -> float:
		var om := 1.0 - Vector2(q.x / 58.0, (q.y + 30.0) / 56.0).length()
		if q.y <= 0.0: return om * 0.8
		var ver := q.y / 84.0
		var breed := 20.0 + q.y * 0.52
		var rond := clampf((1.0 - Vector2((q.x - q.y * 0.10) / (breed * 1.5), ver).length()) * 2.4, 0.0, 1.0)
		var vloer := (1.0 - ver * 0.55) * rond * clampf((1.0 - absf(q.x - q.y * 0.10) / breed) * 2.6, 0.0, 1.0) if ver < 1.0 else 0.0
		return maxf(om * 0.8, vloer))
	return Kwast.stapel([[g, 0, 0], [t.plaat(), 0, 0]])

## Het afdakje van rode pannen. Voetpunt = midden, recht boven de deur.
static func afdak(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-46, -36, 46, 12)
	for s in [-1, 1]: t.koker([[s * 26, 6], [s * 32, -5]], 3.4, HOUT, {"bij": 1.4})                                 # schoren
	var vorm := Kwast.bocht([[-40, 1], [-30, -9], [-14, -22], [0, -29], [14, -22], [30, -9], [40, 1]])
	var onder := Kwast.bocht([[40, 1], [28, -2], [14, -9], [0, -13], [-14, -9], [-28, -2], [-40, 1]])
	t.vlak(vorm + onder, PAN, func(q: Vector2) -> float:
		var langs := q.y + absf(q.x) * 0.62 + 30.0
		var rij := int(floorf(langs / 4.6))
		var pan := fposmod(q.x + (3.0 if rij % 2 else 0.0) + 42.0, 6.0)
		return 1.5 + (1.4 if fposmod(langs, 4.6) < 1.0 else 0.0) + (0.9 if pan < 1.0 else 0.0) + (0.6 if q.x < 0.0 else 0.0))
	t.koker(onder, 2.4, HOUT, {"bij": 1.2, "lijn": 0.3})
	t.bol(0, -30, 3.6, 3.0, PAN, {"bij": 1.0})
	return t.plaat()

## Een rond raampje in de stam, met licht erachter en een gordijntje. Voetpunt = het midden.
static func raampje(p := {}) -> Art.Plaat:
	var r: float = p.get("r", 9.0)
	var t := Kwast.nieuw(-20, -20, 20, 22)
	t.schijf(0, 0, r + 2.6, r + 2.6, HOUT, func(q: Vector2) -> float: return 1.5 - q.x * 0.07 + q.y * 0.05)
	t.schijf(0, 0, r, r, [Palet.LICHT, Palet.LICHT_D, Palet.VUUR], func(q: Vector2) -> float: return 0.0 if (q - Vector2(1, -1)).length() < r * 0.62 else 1.0, {"lijn": 0.34})
	t.schets(Rect2(-r, -r, r * 2, r * 2), func(q: Vector2) -> bool: return q.length() < r - 0.4 and absf(q.x) > r * 0.45 + (q.y + r) * 0.16, func(q: Vector2) -> float: return 1.0 if int(q.x + 30.0) % 3 else 2.0, Palet.ROOD, {"lijn": 0.14})
	t.koker([[0, -r], [0, r]], 1.3, [HOUT[2]], {"lijn": 0.0})
	t.koker([[-r, 0], [r, 0]], 1.3, [HOUT[2]], {"lijn": 0.0})
	t.bk(-r - 2, r + 1, r + 2, r + 4, HOUT, {"toon": 1, "rond": 1.0})
	return t.plaat()

# ------------------------------------------------------------------ de bel en de lantaarn

## Een koperen bel met een lang touwtje: ook een slak kan erbij. 1: hij klingelt. Voetpunt = waar hij aan de boom hangt.
static func bel_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Kwast.nieuw(-26, -14, 22, 64)
	t.koker(Kwast.bocht([[10, -6], [2, -8], [-5, -6], [-6, -1]]), 2.6, IJZER, {"bij": 0.4})
	t.bol(9, -6, 3.0, 3.0, IJZER, {"bij": 0.6})
	var h := 0.0 if k == 0 else 0.42
	var c := Vector2(-6, 0)
	var naar := func(x: float, y: float) -> Array:
		var q := c + Vector2(x, y).rotated(h)
		return [q.x, q.y]
	t.bol(naar.call(0, 15)[0], naar.call(0, 15)[1], 2.6, 2.8, GOUD, {"bij": 1.6})                                 # de klepel
	t.vlak([naar.call(-3, 1), naar.call(-5, 4), naar.call(-5.4, 9), naar.call(-8, 13), naar.call(8, 13), naar.call(5.4, 9), naar.call(5, 4), naar.call(3, 1)], GOUD, func(q: Vector2) -> float:
		var z := (q - c).rotated(-h)
		return 1.9 - z.x * 0.24 + (1.0 if absf(z.y - 10.4) < 0.7 else 0.0))
	t.koker([naar.call(-8, 13), naar.call(8, 13)], 2.6, GOUD, {"bij": 0.8})
	# het touwtje met een dikke rode knoop onderaan
	var a: Array = naar.call(0, 17)
	var e := Vector2(-6, 50) if k == 0 else Vector2(-9, 53)
	t.koker(Kwast.bocht([a, [lerpf(a[0], e.x, 0.5) + (0.0 if k == 0 else -2.0), lerpf(a[1], e.y, 0.5)], [e.x, e.y]]), 1.9, [Color("#FBEBC6"), Color("#E6CB98"), Color("#C7A574")], {"lijn": 0.2})
	t.bol(e.x, e.y + 3, 4.4, 4.6, Palet.ROOD, {"bij": 0.7})
	if k == 1:
		for l in [[[-20, 2], [-23, 0]], [[-20, 9], [-24, 9]], [[-19, 16], [-22, 18]], [[8, 12], [11, 14]], [[9, 5], [12, 4]]]: t.koker(l, 1.6, [GOUD[1]], {"lijn": 0.0})
	return t.plaat()

## De lantaarn naast de deur. 0 uit, 1 aan. Voetpunt = waar hij aan de boom hangt.
static func lamp_(p := {}) -> Art.Plaat:
	var aan := int(p.get("beeld", 0)) == 1
	var t := Kwast.nieuw(-14, -16, 30, 34)
	t.koker(Kwast.bocht([[-8, 2], [-2, -8], [8, -10], [12, -4]]), 2.6, IJZER, {"bij": 0.6})
	t.koker([[-9, -4], [-9, 8]], 3.0, IJZER, {"bij": 0.8})
	var glas: Array = [Palet.LICHT, Palet.LICHT_D, Palet.VUUR] if aan else [Color("#DDE9EE"), Color("#B7C6D4"), Color("#94A3B8")]
	t.vlak([[7, 4], [17, 4], [19, 18], [5, 18]], glas, func(q: Vector2) -> float: return (0.0 if (q - Vector2(12, 12)).length() < 4.6 else 1.0) if aan else (0.0 if q.x > 13.0 and q.x < 15.5 else 1.0))
	if aan: t.vlak([[12, 6], [15, 12], [12, 16], [9, 12]], [Color("#FFF9E0")], 0, {"lijn": 0.0})
	for l in [[[7, 4], [5, 18]], [[17, 4], [19, 18]], [[12, 4], [12, 18]]]: t.koker(l, 1.5, IJZER, {"bij": 0.8, "lijn": 0.0})
	t.vlak([[4, 4], [12, -4], [20, 4]], IJZER, func(q: Vector2) -> float: return 1.4 - (q.x - 12.0) * 0.12)
	t.bk(3, 17, 21, 21, IJZER, {"toon": 2, "rond": 1.0})
	t.ring(12, -4, 2.6, 2.6, 1.2, IJZER, {"toon": 1})
	if not aan: return t.plaat()
	var g := _gloed(132, 132, Vector2(66, 66), func(q: Vector2) -> float: return 1.0 - q.length() / 62.0)
	return Kwast.stapel([[g, 12, 11], [t.plaat(), 0, 0]])

# ------------------------------------------------------------------ het zilveren spoor

static func _lijn(l: Array) -> Curve2D:
	var c := Curve2D.new()
	for i in l.size():
		var a := Vector2(l[maxi(0, i - 1)][0], l[maxi(0, i - 1)][1])
		var e := Vector2(l[mini(l.size() - 1, i + 1)][0], l[mini(l.size() - 1, i + 1)][1])
		c.add_point(Vector2(l[i][0], l[i][1]), (a - e) / 6.0, (e - a) / 6.0)
	return c

## Het spoor van Krul, van de deur de heuvel over en dan heel dun de verte in. 0 uit: een nat streepje. 1 aan: zilver. 2 tot en met 4: er lopen twinkels overheen. Voetpunt = de pixel van voxel nul.
## Gemaakt zoals dat op het weggetje (plekken/beekweg/modellen.gd, zelfde project).
static func spoor_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var lijnen := [_lijn(M.PAD), _lijn(M.PAD_VER)]
	for nr in 2:
		var c: Curve2D = lijnen[nr]
		var lang := c.get_baked_length()
		var n := int(lang * 2.0)
		for i in n + 1:
			var q := c.sample_baked(lang * i / n)
			var dik := lerpf(1.5, 3.5, clampf((q.y - 200.0) / 84.0, 0.0, 1.0)) if nr == 0 else lerpf(0.6, 1.25, clampf((q.y - 134.0) / 50.0, 0.0, 1.0))
			if nr == 0: q.x += sin(i * 0.055) * 1.3 * clampf((q.y - 200.0) / 84.0, 0.0, 1.0)
			for y in range(floori(q.y - dik * 0.62), ceili(q.y + dik * 0.62) + 1):
				for x in range(floori(q.x - dik), ceili(q.x + dik) + 1):
					if x < 0 or y < 0 or x > 269 or y > 359: continue
					var d := Vector2((x + 0.5 - q.x) / dik, (y + 0.5 - q.y) / (dik * 0.62)).length()
					if d > 1.0: continue
					var kl := Color("#B4C4E8") if d > 0.62 else (Color("#F4F9FF") if Ruis.vlek(x, y * 2.0, 9.0, 6) > 0.42 else Color("#D6E2F8"))
					if k == 0: kl = Color(Color("#59628C") if d > 0.62 else Color("#727CA8"), 0.50)
					if img.get_pixel(x, y).a == 0.0 or kl.r > img.get_pixel(x, y).r: img.set_pixel(x, y, kl)
	if k > 0:
		var t := 0
		for nr in 2:
			var c: Curve2D = lijnen[nr]
			var lang := c.get_baked_length()
			var n := int(lang / (15.0 if nr == 0 else 11.0))
			for i in n:
				t += 1
				if t % 4 != k - 1: continue
				var q := c.sample_baked(lang * (i + 0.5) / n)
				var s := 3 if q.y > 250 else (2 if q.y > 200 else 1)
				for j in range(-s, s + 1):
					for z: Vector2i in [Vector2i(j, 0), Vector2i(0, j)]:
						var w := Vector2i(q) + z
						if w.x >= 0 and w.y >= 0 and w.x < 270 and w.y < 360: img.set_pixelv(w, Color("#FFFFFF"))
	return Kwast.snij(img, -M.O.x, -M.O.y)

# ------------------------------------------------------------------ wie en wat er nog meer is

## Een uiltje op de tak. 0 kijkt, 1 knippert, 2 kijkt opzij, 3 roept. Voetpunt = zijn poten.
static func uil(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := [Color("#F4E4CC"), Color("#DDC3A3"), Color("#BD9C80"), Color("#987867"), Color("#755B57"), Color("#584549")]
	var t := Kwast.nieuw(-18, -32, 18, 6)
	t.bol(0, -10, 9.5, 11.0, v, {"bij": 0.5})
	t.schijf(0, -7, 5.6, 7.0, v, func(q: Vector2) -> float: return 1.0 if (int(q.y + 40.0) % 3 == 0 and int(q.x + 40.0) % 3 != 1) else 0.0, {"lijn": 0.1})
	for s in [-1, 1]: t.bol(s * 8.4, -9, 3.2, 7.6, v, {"bij": 1.5, "hoek": s * -8})
	for s in [-1, 1]: t.vlak([[s * 4, -22], [s * 9.5, -29], [s * 9.6, -19]], v, 3)
	t.bol(0, -18, 10.0, 7.6, v, {"bij": 0.4})
	var dx := 2 if k == 2 else 0
	for s in [-1, 1]:
		var x: float = s * 4.4 + dx * 0.5
		if k == 1: t.koker(Kwast.bocht([[x - 2.6, -19], [x, -17.4], [x + 2.6, -19]]), 1.2, [v[5]], {"lijn": 0.0})
		else:
			t.schijf(x, -18.4, 4.2, 4.2, [Palet.LICHT, Palet.LICHT_D], func(q: Vector2) -> float: return 1.0 if (q - Vector2(x, -18.4)).length() > 3.1 else 0.0, {"lijn": 0.3})
			t.schijf(x + dx, -18.4, 2.0, 2.3, [OOG], 0, {"lijn": 0.0})
	t.vlak([[-1.6, -16], [1.6, -16], [0, -12.4]], GOUD, 3, {"lijn": 0.3})
	if k == 3: t.schijf(0, -11, 1.9, 2.0, [Color("#7A3F45")], 0, {"lijn": 0.2})
	for x in [-4, -2, 2, 4]: t.koker([[x, 0], [x, 2]], 1.6, GOUD, {"bij": 1.2, "lijn": 0.2})
	return t.plaat()

## De laarzen van Das, naast de deur. 1 en 2: er woont een muisje in.
static func laarzen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var g := [Color("#C9E6B4"), Color("#9CCB93"), Color("#74AD7E"), Color("#558E6E"), Color("#41705F"), Color("#325852")]
	var t := Kwast.nieuw(-22, -40, 22, 6)
	if k > 0:
		var y := -21.0 if k == 1 else -26.0
		var gr := [Color("#F7F1F4"), Color("#DFD6DF"), Color("#C0B5C6"), Color("#9C90A8")]
		for s in [-1, 1]:
			t.bol(6 + s * 5, y - 5, 4.0, 4.0, gr, {"bij": 0.8})
			t.schijf(6 + s * 5, y - 4.6, 2.2, 2.3, [Palet.ROZE[1]], 0, {"lijn": 0.0})
		t.bol(6, y, 5.8, 5.4, gr, {"bij": 0.3})
		t.stippen([[3, y - 1], [3, y], [8, y - 1], [8, y]], OOG)
		t.stippen([[5, y + 2], [6, y + 2]], Palet.ROZE[3])
	for q in [[6, 0], [-7, 2]]:
		t.vlak(Kwast.bocht([[q[0] - 5, q[1] - 20], [q[0] - 5.4, q[1] - 6], [q[0] - 6, q[1]], [q[0] + 4, q[1] + 1.4], [q[0] + 11, q[1]], [q[0] + 10, q[1] - 5], [q[0] + 5, q[1] - 8], [q[0] + 5, q[1] - 20]]) + [[q[0] - 5, q[1] - 20]], g, func(z: Vector2) -> float: return 2.3 - (z.x - q[0]) * 0.13 + (1.3 if z.y > q[1] - 1.5 else 0.0))
		t.schijf(q[0], q[1] - 20, 5.4, 1.9, g, 1)
		t.schijf(q[0], q[1] - 20, 3.9, 1.1, [g[5]], 0, {"lijn": 0.0})
	return t.plaat()

static func potplant(_p := {}) -> Art.Plaat:
	var t := Kwast.nieuw(-20, -40, 20, 6)
	for q in [[-7, -18, 6.5], [7, -19, 6.5], [0, -24, 7.5], [0, -15, 7.0]]: t.bol(q[0], q[1], q[2], q[2] * 0.84, Palet.LOOF.slice(0, 6), {"bij": 0.7})
	for q in [[-6, -21], [6, -23], [0, -28], [3, -16], [-3, -17]]:
		for h in 5: t.schijf(q[0] + cos(h * TAU / 5) * 2.0, q[1] + sin(h * TAU / 5) * 1.8, 1.5, 1.4, [Palet.LILA[1]], 0, {"lijn": 0.0})
		t.stippen([[q[0], q[1]]], Palet.GEEL[2])
	t.vlak([[-7.5, -11], [7.5, -11], [5.6, 1], [-5.6, 1]], PAN, func(q: Vector2) -> float: return 2.0 - q.x * 0.12)
	t.bk(-9, -14, 9, -10, PAN, {"toon": 1, "rond": 1.0})
	return t.plaat()
