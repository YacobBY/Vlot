# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles uit de werkplaats van Bever. Hout met tandafdrukken, koper, en veel dat nog niet af is.
## Wat plat aan een wand hangt is getekend per pixel op die wand (`_wand`): dan zijn een tandrad en een bouwtekening mooi rond.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const T := preload("res://plekken/beverwerk/texturen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const H: Array = T.HONING
const KOPER := [Color("#FFD9B0"), Color("#F2B184"), Color("#D98B62"), Color("#B56B50"), Color("#8C5147")]
const MESSING := [Color("#FFEFB4"), Color("#F8D684"), Color("#E3B55C"), Color("#C08F47"), Color("#956B3F")]
const DONKER := [Color("#B08A68"), Color("#936F55"), Color("#775848"), Color("#5E463F")]
const ROOD := [Color("#F4A08C"), Color("#DE6F60"), Color("#BE5250"), Color("#94424A")]
const TEAL := [Color("#B5DAD5"), Color("#7FB7B5"), Color("#5C979A"), Color("#467A82")]
const PLAN := [Color("#7FA6D3"), Color("#5E86BA"), Color("#4B6E9F"), Color("#EAF3FA")]
const EEND := [Color("#FFE69A"), Color("#F9CF67"), Color("#E0AC4E")]

static func tabel() -> Dictionary:
	return {"rek": rek, "bandvoet": bandvoet, "band": band, "hendel": hendel, "rad": rad, "toeter": toeter, "slinger": slinger, "lamp": lamp, "bak": bak, "buizen": buizen,
		"balk": balk, "paal": paal, "tekening": tekening, "rommel": rommel, "stronk": stronk, "stoom": stoom, "ladder": ladder, "opwindvogel": opwindvogel, "kist": kist, "riem": riem,
		"plank": plank, "stam": stam, "voorkrat": voorkrat, "niets": niets, "deel": deel, "stokje": stokje}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(_doek(1, 1), 0, 0)

static func _doek(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _px(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _omlijn(img: Image, f := 0.56) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := img.get_pixelv(q)
				if c.a > 0.5:
					uit.set_pixel(x, y, Color(c.r * f, c.g * f * 0.97, c.b * (f + 0.05)))
					break
	return uit

## Tekent per pixel op een wand. `f(u, v)` krijgt de plek in voxels vanaf het midden (u langs de wand, v omhoog) en geeft een kleur of null.
## kant "z" = de rechter wand (u naar rechtsonder), "x" = de linker (u naar linksonder). `dik` = zoveel voxels steekt hij naar voren, met een donkere zijkant.
static func _wand(kant: String, half: Vector2, f: Callable, dik := 0, zij := 0.62) -> Art.Plaat:
	var b := ceili(half.x) * 4 + 4
	var hoog := ceili(half.y) * 4 + ceili(half.x) * 2 + 6
	var img := _doek(b + dik * 2, hoog + dik)
	var m := Vector2i(b / 2, hoog / 2)
	var richt := 1.0 if kant == "z" else -1.0
	for laag in range(0, dik * 2 + 1):                                      # van achter (tegen de wand) naar voren
		var op := Vector2i((dik * 2 - laag) if kant == "x" else laag, roundi(laag / 2.0))
		if kant == "z": op.x = dik * 2 - laag
		else: op.x = laag
		for y in hoog:
			for x in b:
				var a := (x - m.x + 0.5) / 2.0
				var u := a * richt
				var v := -(y - m.y + 0.5 - absf(0.0) - a * richt) / 2.0
				var k = f.call(u, v)
				if k == null: continue
				_px(img, x + op.x, y + op.y, k if laag == dik * 2 else Color(k.r * zij, k.g * zij * 0.96, k.b * (zij + 0.06)))
	var ox := m.x + (dik * 2 if kant == "z" else 0)
	return Art.Plaat.new(_omlijn(img), -ox, -m.y)

# ------------------------------------------------------------------ het rek met de drie lege vakken

## Langs de linker wand (kijkt naar +x), lang langs z. Onder laden, daarboven drie lichte, lege vakken, elk 16 breed en 17 hoog.
static func rek(_p := {}) -> Array:
	var v: Array = []
	const L := 52
	Vorm.bx(v, 0, 0, 0, 9, 2, L, DONKER[2])
	for z in L:
		for y in range(2, 11): Vorm.bx(v, 9, y, z, 1, 1, 1, H[3] if z % 17 in [0] or y in [2, 10] else H[2])
	Vorm.bx(v, 0, 2, L - 1, 10, 30, 1, H[4])
	for i in 3:                                                              # de laden, met een leeg kaartje en een knop
		Vorm.bx(v, 10, 3, i * 17 + 2, 1, 7, 14, H[1])
		Vorm.bx(v, 10, 3, i * 17 + 2, 1, 1, 14, H[2])
		Vorm.bx(v, 11, 6, i * 17 + 5, 1, 3, 8, Color("#FFF8E6"))
		Vorm.bx(v, 11, 4, i * 17 + 8, 1, 1, 2, MESSING[2])
	Vorm.bx(v, 0, 11, 0, 11, 1, L, H[0])                                     # het blad
	Vorm.bx(v, 10, 11, 0, 1, 1, L, H[2])
	for z in L:                                                              # de achterwand van de vakken: licht en rustig
		for y in range(12, 30): Vorm.bx(v, 1, y, z, 1, 1, 1, Color("#F7ECD8") if (y > 13 and y < 28) else Color("#EADBC4"))
	for i in 4:                                                              # de schotten
		var z: int = mini(i * 17, L - 1)
		Vorm.bx(v, 1, 12, z, 9, 18, 1, H[2])
		Vorm.bx(v, 9, 12, z, 1, 18, 1, H[1])
	Vorm.bx(v, 0, 30, -1, 11, 2, L + 2, H[1])
	Vorm.bx(v, 10, 30, -1, 1, 1, L + 2, H[3])
	return v

## Wat er boven op het rek staat.
static func rommel(p := {}) -> Array:
	var v: Array = []
	match p.get("wat", ""):
		"pot":                                                              # een glazen pot met moeren
			Vorm.cil(v, 0, 0, 0, 3.0, 7, Color("#D5EAEC"))
			Vorm.cil(v, 0, 0, 0, 2.9, 4, Color("#B5BAC8"))
			for q in v: if q["y"] < 4 and (int(q["x"]) * 3 + int(q["y"]) * 5 + int(q["z"]) * 2 + 60) % 5 == 0: q["k"] = MESSING[2]
			Vorm.cil(v, 0, 7, 0, 3.2, 1, ROOD[1])
		"klos":                                                             # een klos rood draad
			Vorm.cil(v, 0, 0, 0, 3.2, 1, H[1])
			Vorm.cil(v, 0, 1, 0, 2.6, 5, ROOD[1])
			for q in v: if q["y"] in [2, 4]: q["k"] = ROOD[2]
			Vorm.cil(v, 0, 6, 0, 3.2, 1, H[1])
		"klok":                                                             # een klok zonder wijzers; er springt een veer uit
			Vorm.bx(v, -2, 0, -4, 5, 1, 9, DONKER[1])
			for z in range(-6, 7):
				for y in range(0, 12):
					var d := Vector2(z, y - 6).length()
					if d < 5.6: Vorm.bx(v, -1, y, z, 3, 1, 1, MESSING[2] if d > 4.0 else WIT[1])
					if d < 4.1: Vorm.bx(v, 2, y, z, 1, 1, 1, WIT[0] if not ((absi(z) < 1 and absi(y - 6) == 3) or (y == 6 and absi(z) == 3)) else OOG)
			for i in 7: Vorm.bx(v, 0, 12 + i, [0, 1, 0, -1, 0, 1, 0][i], 1, 1, 1, KOPER[2] if i % 2 else KOPER[1])
			Vorm.ell(v, 0, 20, 0, 1.4, 1.4, 1.4, ROOD[1], {"e": 2.0})
		"boeken":
			for q in [[0, 9, TEAL[2]], [2, 8, ROOD[2]], [4, 7, PLAN[1]]]: Vorm.bx(v, -3, q[0], -q[1] / 2, 6, 2, q[1], q[2])
			Vorm.bx(v, -2, 6, -2, 3, 3, 3, EEND[1])
	return v

## Een opwindvogeltje van hout en koper. 0 rust, 1 vleugels op, 2 vleugels neer, 3 hij kijkt je aan.
static func opwindvogel(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for z in [-1, 1]: Vorm.bx(v, 0, 0, z, 2, 2, 1, KOPER[3])
	Vorm.ell(v, 0, 5, 0, 3.4, 3.0, 2.8, TEAL[1], {"e": 2.3})
	Vorm.ell(v, 0.4, 4, 0, 3.0, 2.0, 2.5, H[1], {"e": 2.3})
	Vorm.bx(v, -6, 6, 0, 3, 1, 1, TEAL[3])
	var hx := 2.6
	Vorm.ell(v, hx, 9, 0, 2.3, 2.1, 2.2, TEAL[1], {"e": 2.3})
	if k == 3:
		Vorm.bx(v, 5, 8, 0, 1, 1, 1, MESSING[2])
		for z in [-1, 2]: Vorm.bx(v, 5, 9, z - 0, 1, 2, 1, OOG)
	else:
		Vorm.bx(v, 5, 8, 0, 2, 1, 1, MESSING[2])
		Vorm.bx(v, 3, 9, 2, 1, 1, 1, OOG)
	Vorm.bx(v, 1, 11, 0, 1, 2, 1, KOPER[2])
	for z in [-1, 1]:
		if k == 1: Vorm.tak(v, Vector3(-1, 6, z * 3), Vector3(-2, 11, z * 5), 0.8, TEAL[2])
		elif k == 2: Vorm.tak(v, Vector3(-1, 6, z * 3), Vector3(-2, 2, z * 5), 0.8, TEAL[2])
		else: Vorm.ell(v, -1, 5.4, z * 3.0, 2.6, 1.6, 0.8, TEAL[2], {"e": 2.3})
	Vorm.bx(v, -3, 5, 4, 1, 1, 2, MESSING[2])                                # het sleuteltje
	Vorm.bx(v, -3, 4, 6, 1, 3, 1, MESSING[1])
	return v

# ------------------------------------------------------------------ de lopende band

const LANG := 50
## Het onderstel, lang langs x, voorkant +z. Op doorgeknaagde boomstammetjes.
static func bandvoet(_p := {}) -> Array:
	var v: Array = []
	for x in [3, 24, 44]:
		for z in [1, 9]:
			for y in 10:
				var r: float = [2.0, 2.0, 1.7, 1.2, 0.8, 0.8, 1.2, 1.7, 2.0, 2.0][y]
				Vorm.cil(v, x, y, z, r, 1, H[0] if y in [3, 4, 5, 6] else (DONKER[0] if (x + y) % 3 else DONKER[1]))
	for z in [0, 11]:
		Vorm.bx(v, 0, 10, z, LANG, 4, 1, TEAL[2] if z else TEAL[3])
		Vorm.bx(v, 0, 13, z, LANG, 1, 1, TEAL[1])
		if z: for x in range(3, LANG, 8): Vorm.bx(v, x, 11, z + 1, 2, 2, 1, MESSING[2])
	for x in [0, LANG - 1]: Vorm.bx(v, x, 10, 0, 1, 3, 12, TEAL[3])
	return v

## Wat er beweegt: de band zelf met latjes, en houten eendjes op wieltjes. 4 beeldjes.
static func band(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for x in range(1, LANG - 1):
		var lat := posmod(x - k * 2, 8) < 2
		for z in range(1, 11): v.append({"x": x, "y": 13, "z": z, "k": Color("#8C7A80") if lat else Color("#6F616F")})
		if lat: Vorm.bx(v, x, 14, 1, 1, 1, 10, Color("#9C8A8C"))
	for i in 3:
		var x := 1 + i * 16 + k * 4
		if x + 10 < LANG + 4: _eendje(v, x + 1, 15, 5, 1.0)
	return v

## Een houten eendje op wieltjes, kijkt naar +x. `echt` 1 = zonder wieltjes, 2 = met een kuifje: die leeft.
static func _eendje(v: Array, x: int, y: int, z: int, _m: float, echt := 0) -> void:
	if echt == 0:
		for a in [1, 7]: for b in [-3, 3]: Vorm.bx(v, x + a, y, z + b, 2, 2, 1, ROOD[2])
		Vorm.bx(v, x, y + 1, z - 2, 11, 1, 5, H[3])
	var n := v.size()
	Vorm.ell(v, x + 4.4, y + 4.6, z, 5.2, 2.9, 3.1, EEND[1], {"e": 2.0})
	for i in range(n, v.size()):
		var hoog: int = v[i]["y"] - y
		if hoog > 5: v[i]["k"] = EEND[0]
		elif hoog < 4: v[i]["k"] = EEND[2]
	Vorm.bx(v, x - 2, y + 6, z - 1, 2, 2, 2, EEND[1])                         # het staartje
	Vorm.bx(v, x - 2, y + 8, z - 1, 1, 1, 2, EEND[0])
	for s in [-3, 3]: Vorm.ell(v, x + 3.4, y + 5.0, z + s, 2.5, 1.5, 0.7, EEND[2], {"e": 2.0})
	Vorm.ell(v, x + 8, y + 10, z, 2.9, 2.8, 2.7, EEND[0], {"e": 2.0})
	Vorm.bx(v, x + 10, y + 9, z - 1, 3, 1, 3, Color("#EE9A55"))
	Vorm.bx(v, x + 10, y + 8, z - 1, 2, 1, 3, Color("#D67F45"))
	Vorm.bx(v, x + 9, y + 11, z + 2, 1, 1, 1, OOG)
	Vorm.bx(v, x + 10, y + 11, z - 1, 1, 1, 1, OOG)
	if echt > 1:
		Vorm.bx(v, x + 7, y + 13, z, 1, 2, 1, EEND[1])
		Vorm.bx(v, x + 6, y + 14, z, 1, 2, 1, EEND[0])

## De bak waar ze in vallen. 0 vol houten eendjes, 1 een ervan kijkt op, 2 het kwaakt: die is echt, 3 het knippert.
static func bak(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.bx(v, 0, 0, 0, 16, 2, 15, DONKER[2])
	for y in [2, 6]:
		for z in [0, 14]: Vorm.bx(v, 0, y, z, 16, 3, 1, H[2] if z else H[4])
		for x in [0, 15]: Vorm.bx(v, x, y, 0, 1, 3, 15, H[2] if x else H[4])
	for q in [[0, 0], [15, 0], [0, 14], [15, 14]]: Vorm.bx(v, q[0], 0, q[1], 1, 10, 1, H[1])
	Vorm.bx(v, 1, 5, 1, 14, 2, 13, Color("#E9CE93"))
	for i in 30: Vorm.bx(v, 1 + Ruis.heel(i, 1, 3) % 13, 7, 1 + Ruis.heel(i, 2, 3) % 13, 2, 1, 1, [Color("#F5E0AC"), Color("#D9B877")][i % 2])
	_eendje(v, 0, 5, 4, 1.0, 1)
	_eendje(v, 2, 4, 11, 1.0, 1)
	_eendje(v, 5, 7 + (3 if k else 0), 7, 1.0, 1 if k == 0 else 2)
	if k:
		for q in [[14, 20, 9], [15, 20, 5]]:
			Vorm.bx(v, q[0], q[1] + 1, q[2], 1, 1, 1, EEND[0])
			if k != 3: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 1, OOG)
		if k == 2:
			Vorm.bx(v, 15, 17, 6, 3, 1, 3, Color("#D67F45"))
			Vorm.bx(v, 15, 18, 6, 2, 1, 3, Color("#8C4A3A"))
			Vorm.bx(v, 15, 19, 6, 4, 1, 3, Color("#EE9A55"))
	return v

## De leren riem van het grote rad naar de band, plat op de wand.
static func riem(_p := {}) -> Art.Plaat:
	return _wand("z", Vector2(8, 20), func(u: float, v: float):
		for s: float in [-1.0, 1.0]:
			if v > -18.0 and v < 18.0 and absf(u - s * (2.0 + (v + 18.0) * 0.10)) < 0.7: return DONKER[3] if int(v + 40.0) % 5 else DONKER[2]
		return null)

# ------------------------------------------------------------------ het rad, de toeter, de hendel, de slinger

## Het grote houten tandrad aan de rechter wand. 4 beeldjes: elk een kwart tand verder.
static func rad(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	const TANDEN := 12
	var draai := k / 4.0 * TAU / TANDEN
	return _wand("z", Vector2(18, 18), func(u: float, v: float):
		var r := Vector2(u, v).length()
		var h := fposmod(Vector2(u, v).angle() + draai, TAU)
		var t := fposmod(h / TAU * TANDEN, 1.0)
		if r > 16.6 or (r > 13.8 and absf(t - 0.5) > 0.27 - (r - 13.8) * 0.03): return null
		if r > 13.8: return ROOD[1] if v > -6.0 else ROOD[2]
		if r > 12.6: return ROOD[2]
		if r > 9.4:                                                         # de velg, uit zes stukken hout
			if fposmod(h / TAU * 6.0, 1.0) < 0.05: return DONKER[2]
			if fposmod(h / TAU * 6.0, 1.0) > 0.90 and absf(r - 11.0) < 0.6: return MESSING[1]
			return H[1] if r > 11.4 else (H[2] if r > 10.0 else H[3])
		if r < 3.4: return MESSING[1] if r > 2.3 else (MESSING[3] if r > 1.2 else OOG)
		var s := fposmod(h / TAU * 6.0 + 0.5, 1.0) - 0.5                     # zes spaken
		if absf(s) * r * TAU / 6.0 < 1.1: return H[2] if s > 0.0 else H[3]
		return null, 2)

## De koperen toeter boven het raam, kijkt de kamer in (+z). 1 = hij schalt.
static func toeter(p := {}) -> Art.Plaat:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var kuiken := k >= 2                                                    # 2: er komt een eendenkuiken uit kijken, 3: het knippert
	if kuiken: k = 0
	var wijd := 1.2 if k else 0.0
	for j in 17 + k * 2:
		var t := j / 16.0
		var r := 1.7 + (5.4 + wijd) * pow(t, 2.6)
		for x in range(-9, 10):
			for y in range(-9, 10):
				var d := Vector2(x, y).length()
				if d > r or (j < 16 + k * 2 and d < r - 1.7): continue
				var c: Color = MESSING[1] if y > 0 else MESSING[2]
				if j in [3, 4]: c = KOPER[3]
				if j == 16 + k * 2: c = MESSING[0] if d > r - 1.3 else (DONKER[3] if d < r - 2.4 else MESSING[3])
				Vorm.bx(v, x, y, j, 1, 1, 1, c)
	if kuiken:
		Vorm.ell(v, 0, -0.6, 17, 3.9, 3.9, 3.4, EEND[0], {"e": 2.0})
		Vorm.bx(v, -1, -2, 20, 3, 1, 3, Color("#EE9A55"))
		Vorm.bx(v, -1, -3, 20, 3, 1, 2, Color("#D67F45"))
		for x in [-2, 2]:
			if int(p.beeld) == 2: Vorm.bx(v, x, 0, 19, 1, 2, 2 if x > 0 else 1, OOG)
			else: Vorm.bx(v, x, 0, 19, 1, 1, 2 if x > 0 else 1, EEND[2])
		Vorm.bx(v, 0, 4, 17, 1, 2, 1, EEND[1])
		Vorm.bx(v, 1, 5, 17, 1, 2, 1, EEND[0])
	var pl := Art.bak(v)
	if k == 0: return pl
	# drie streepjes geluid
	var img := _doek(pl.img.get_width() + 26, pl.img.get_height() + 16)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(24, 2))
	var m := Vector2(24 - pl.dx - 42, 2 - pl.dy + 20)
	for hoek: float in [2.3, 2.8, 3.3]:
		for i in range(12, 19):
			var q := m + Vector2.from_angle(hoek) * i * 0.9
			for d in 2: _px(img, int(q.x), int(q.y) + d, Color("#FFF6DA"))
	return Art.Plaat.new(img, pl.dx - 24, pl.dy - 2)

## De hendel op de band: een kastje met een gleuf en een lange arm met een rode knop. neer: bool.
static func hendel(p := {}) -> Array:
	var v: Array = []
	var neer: bool = p.get("neer", false)
	Vorm.bx(v, -4, 0, -3, 9, 9, 6, DONKER[1])
	Vorm.bx(v, -4, 9, -3, 9, 1, 6, H[1])
	Vorm.bx(v, -3, 2, 3, 7, 5, 1, H[0])
	Vorm.bx(v, -2, 4, 4, 2, 2, 1, ROOD[1] if not neer else ROOD[3])
	Vorm.bx(v, 2, 4, 4, 2, 2, 1, Color("#7FBF8A") if neer else Color("#4F7D62"))
	Vorm.bx(v, 0, 9, -3, 1, 2, 6, OOG)
	var eind := Vector3(0, 21, 0) if not neer else Vector3(0, 12, 12)
	Vorm.tak(v, Vector3(0, 9, 0), eind, 0.4, Color("#9AA3B8"))
	Vorm.ell(v, eind.x, eind.y + 1, eind.z, 2.7, 2.7, 2.7, ROOD[1], {"e": 2.1})
	for q in v: if q["k"] == ROOD[1] and q["y"] > eind.y + 1 and q["x"] > 0: q["k"] = ROOD[0]
	return v

## De slinger aan de voorkant van de band: een wieltje met een handvat, 3 standen.
static func slinger(p := {}) -> Art.Plaat:
	var a: float = [1.9, -0.25, -2.4][int(p.get("beeld", 0))]
	var hand := Vector2(cos(a), sin(a)) * 5.6
	return _wand("z", Vector2(10, 10), func(u: float, v: float):
		var q := Vector2(u, v)
		if q.distance_to(hand) < 1.7: return ROOD[1] if v - hand.y > -0.4 else ROOD[2]
		if q.length() < 1.6: return MESSING[1]
		var langs := q.dot(hand.normalized())
		if langs > 0.0 and langs < 5.6 and absf(q.dot(hand.normalized().orthogonal())) < 0.9: return Color("#A9B2C6")
		if q.length() < 3.4: return Color("#7F89A0") if q.length() > 2.6 else Color("#98A3B8")
		return null, 2)

## De hanglamp: een blikken kap aan een lang snoer. aan: bool (met een kegel licht eronder).
static func lamp(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	const SNOER := 62
	var img := _doek(190, SNOER + 250)
	const X := 95
	if aan:                                                                  # de kegel licht, in trapjes, tot op de vloer
		for y in range(SNOER + 20, SNOER + 236):
			var t := (y - SNOER - 20) / 216.0
			var half := 12.0 + t * 74.0
			for x in range(-94, 95):
				var d := absf(x) / half
				if d > 1.0: continue
				var onder := 1.0 - (x * x) / (half * half)
				if t > 0.80 and (t - 0.80) / 0.20 > sqrt(onder): continue
				var sterk := 0.20 if d < 0.74 or (x + y) % 2 else 0.09
				_px(img, X + x, y, Color(Palet.LICHT, sterk))
	var kap := _doek(190, SNOER + 250)
	for y in range(0, 18):
		var half := 3.0 if y < 4 else 4.0 + pow((y - 4) / 13.0, 0.8) * 12.0
		for x in range(-17, 18):
			if absf(x) > half: continue
			var c: Color = TEAL[2] if x < -half * 0.3 else (TEAL[1] if x < half * 0.55 else TEAL[0])
			if y < 4: c = MESSING[2] if x > 0 else MESSING[3]
			if y > 15: c = TEAL[3]
			_px(kap, X + x, SNOER + y, c)
	for x in range(-13, 14):
		for y in range(0, 4):
			if Vector2(x / 13.5, y / 4.0).length() < 1.0: _px(kap, X + x, SNOER + 18 + y, (Palet.LICHT if y < 2 or absi(x) < 6 else Palet.LICHT_D) if aan else Color("#CFC6B8"))
	kap = _omlijn(kap)
	for y in SNOER: for x in 2: _px(kap, X - 1 + x, y, DONKER[3] if x else DONKER[1])
	img.blend_rect(kap, Rect2i(Vector2i.ZERO, kap.get_size()), Vector2i.ZERO)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - X, r.position.y)

# ------------------------------------------------------------------ buizen en balken

static func _buis_x(v: Array, x0: int, x1: int, y: int, z: int, r: Array) -> void:
	for x in range(x0, x1):
		for a in range(-2, 3):
			for c in range(-2, 3):
				if absi(a) + absi(c) > 3: continue
				Vorm.bx(v, x, y + a, z + c, 1, 1, 1, r[0] if a == 1 and c == 2 else (r[1] if a > 0 else (r[2] if a > -2 else r[3])))

static func _buis_y(v: Array, x: int, y0: int, y1: int, z: int, r: Array) -> void:
	for y in range(y0, y1):
		for a in range(-2, 3):
			for c in range(-2, 3):
				if absi(a) + absi(c) > 3: continue
				Vorm.bx(v, x + a, y, z + c, 1, 1, 1, r[0] if a == 0 and c == 2 else (r[1] if a < 1 else r[2]))

## De koperen buizen langs de rechter wand: omhoog in de hoek, langs het dak naar de toeter, met kranen, een meter en een tak naar beneden.
static func buizen(_p := {}) -> Array:
	var v: Array = []
	_buis_y(v, 5, 0, 62, 4, KOPER)
	_buis_x(v, 9, 62, 65, 4, KOPER)
	Vorm.ell(v, 6, 64, 4, 3.6, 3.6, 3.4, KOPER[1], {"e": 2.4})
	for y in [14, 40]: Vorm.cil(v, 5, y, 4, 3.3, 2, MESSING[2])
	for x in [20, 42]:
		for a in range(-3, 4): for c in range(-3, 4): if absi(a) + absi(c) <= 4: Vorm.bx(v, x, 65 + a, 4 + c, 2, 1, 1, MESSING[1] if a > 0 else MESSING[2])
	Vorm.ell(v, 63, 65, 4, 3.6, 3.6, 3.4, KOPER[1], {"e": 2.4})
	_buis_y(v, 46, 14, 62, 4, KOPER)
	Vorm.ell(v, 46, 65, 4, 3.4, 3.4, 3.4, KOPER[1], {"e": 2.4})
	Vorm.cil(v, 46, 46, 4, 3.3, 2, MESSING[2])
	# de meter
	for x in range(-5, 6):
		for y in range(-5, 6):
			var d := Vector2(x, y).length()
			if d < 5.4: Vorm.bx(v, 46 + x, 30 + y, 7, 1, 1, 1, MESSING[2])
			if d < 4.2: Vorm.bx(v, 46 + x, 30 + y, 8, 1, 1, 1, WIT[0] if d < 3.2 or y > 0 or x < 0 else ROOD[1])
	for i in 4: Vorm.bx(v, 46 + i, 30 + i * 2 / 3, 9, 1, 1, 1, OOG)
	# een rood kraantje
	Vorm.bx(v, 46, 20, 6, 1, 1, 3, MESSING[3])
	for x in range(-3, 4): for y in range(-3, 4):
		var d := Vector2(x, y).length()
		if d < 3.5 and (d > 2.2 or x == 0 or y == 0): Vorm.bx(v, 46 + x, 20 + y, 9, 1, 1, 1, ROOD[1] if y > 0 else ROOD[2])
	return v

## Een zware balk. as "x" "y" of "z", lang, dik. (Uit plekken/zolder/modellen.gd van Leesspel.)
static func balk(p := {}) -> Array:
	var v: Array = []
	var l: int = p.get("lang", 60)
	var d: int = p.get("dik", 5)
	var a: String = p.get("as", "x")
	var zaad: int = p.get("zaad", 1)
	var donker: float = p.get("donker", 0.0)
	for i in l:
		for j in d:
			for k in d:
				if j > 0 and j < d - 1 and k > 0 and k < d - 1 and i > 0 and i < l - 1: continue
				var r := Ruis.punt((i >> 3) + k * 7, j + k * 3, zaad)
				var c: Color = DONKER[0].lerp(DONKER[1], 0.5)
				if r < 0.18: c = DONKER[1]
				elif r > 0.90: c = DONKER[0]
				if (j == 0 or k == 0) and Ruis.punt(i >> 1, j + k, zaad + 9) < 0.08: c = DONKER[2]
				c = c.lerp(Palet.GROT[4], donker)
				match a:
					"x": v.append({"x": i, "y": j, "z": k, "k": c})
					"y": v.append({"x": j, "y": i, "z": k, "k": c})
					_: v.append({"x": j, "y": k, "z": i, "k": c})
	return v

## De paal die het dak draagt. Bever heeft er een flinke hap uit genomen: in het midden is hij nog maar dun.
static func paal(p := {}) -> Array:
	var v: Array = []
	var l: int = p.get("lang", 70)
	var hap: int = p.get("hap", 24)
	for y in l:
		var d := absf(y - hap)
		var r := 3.4 if d > 9 else 1.3 + d * 0.235
		var vers := d < 9.0
		for x in range(-4, 5):
			for z in range(-4, 5):
				if Vector2(x, z).length() > r + 0.15: continue
				var c: Color = DONKER[0] if (x - z + 20) % 4 else DONKER[1]
				if vers: c = H[2] if (y + int(atan2(z, x) * 1.6 + 9.0)) % 3 == 0 else H[0]
				v.append({"x": x, "y": y, "z": z, "k": c})
	return v

## Een plank aan de wand met twee steunen (rechter wand, vlak z = 0).
static func plank(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 20)
	Vorm.bx(v, 0, 0, 0, b, 1, 7, H[1])
	for x in [2, b - 4]: Vorm.bx(v, x, -4, 0, 2, 4, 3, DONKER[1])
	return v

# ------------------------------------------------------------------ bouwtekeningen

const TEKENING := {
	"paraplu": ["..........ww..........", ".......wwwwwwww.......", ".....ww...ww...ww.....", "....w.....ww.....w....", "...w......ww......w...", "...wwwwwwwwwwwwwwww...", "..........ww..........", "....wwwww.ww.wwwww....", "...w.....wwww.....w...", "....wwwww.ww.wwwww....", "..........ww..........", "..........ww..........", "..........w..w........", "...........ww........."],
	"schoen": ["....................", "....wwwwww..........", "....w....w..........", "....w....w..........", "....w....wwwww......", "....w.........ww....", "....w...........w...", "....wwwwwwwwwwwww...", "......ww.....ww.....", ".....ww.....ww......", "......ww.....ww.....", ".....ww.....ww......", "......ww.....ww.....", "....wwwwww.wwwwww..."],
	"machine": ["..................w.....", "...wwwwww.......wwwww...", "...w....w......ww...ww..", "...w.ww.wwwwwwww..w..w..", "...w.ww.w......ww...ww..", "...w....w.......wwwww...", "...wwwwww.........w.....", ".....ww.................", "....wwww................", ".....ww.....w...........", "......w......w..........", "....wwwwwwwwwwwwwwwww...", "....w.w..w..w..w..w.w...", "....wwwwwwwwwwwwwwwww...", ".....w.............w....", "....www...........www..."],
	"bed": ["......................", "..w...................", "..w..wwwww............", "..w.w.....w.......w...", "..w.w.....wwwwwwwww...", "..wwwwwwwwwwwwwwwww...", "..w...............w...", "..ww.............ww...", ".w..w...........w..w..", ".w..w...........w..w..", "..ww.............ww..."]}

## Een bouwtekening op blauw papier, met witte lijnen en twee punaises. wat, kant ("x" links, "z" rechts), geel: op bruin papier met bruine lijnen.
static func tekening(p := {}) -> Art.Plaat:
	var r: Array = TEKENING[p.get("wat", "machine")]
	var geel: bool = p.get("geel", false)
	var b: int = (r[0] as String).length() + 4
	var h: int = r.size() + 5
	var kant: String = p.get("kant", "x")
	var img := _doek(b, h)
	for y in h:
		for x in b:
			var k: Color = PLAN[1] if not geel else Color("#F2DDB2")
			if x == 0 or y == h - 1: k = PLAN[2] if not geel else Color("#DCC193")
			if (x % 6 == 3 or y % 6 == 3) and not geel: k = PLAN[1].lerp(PLAN[0], 0.35)
			if x > b - 4 and y > h - 5 and x - b + y - h > -6: k = PLAN[0] if not geel else Color("#FFF3D6")          # een omgekruld hoekje
			img.set_pixel(x, y, k)
	for y in r.size(): for x in (r[y] as String).length(): if r[y][x] == "w": img.set_pixel(x + 2, y + 2, PLAN[3] if not geel else Color("#8A6650"))
	for x in [1, b - 3]: for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: img.set_pixel(x + q[0], 1 + q[1], ROOD[1] if q[1] else ROOD[0])
	var uit := _doek(b, h + b / 2 + 1)
	for x in b: for y in h: uit.set_pixel(x, y + (x / 2 if kant == "z" else (b - 1 - x) / 2), img.get_pixel(x, y))
	return Art.Plaat.new(_omlijn(uit, 0.62), -b / 2, -uit.get_height() / 2)

# ------------------------------------------------------------------ op de vloer

## Een boomstronk als kruk, met tandafdrukken; `hamer` erop.
static func stronk(p := {}) -> Array:
	var v: Array = []
	var h: int = p.get("hoog", 9)
	Vorm.cil(v, 0, 0, 0, 5.6, h - 1, DONKER[1], 5.0)
	for q in v: if (int(q["x"]) * 2 + int(q["z"]) * 3 + 60) % 5 == 0: q["k"] = DONKER[2]
	for x in range(-5, 6):
		for z in range(-5, 6):
			var d := Vector2(x, z).length()
			if d < 5.2: v.append({"x": x, "y": h - 1, "z": z, "k": H[0] if int(d) % 2 else H[2]})
	if p.get("hamer", false):
		Vorm.bx(v, -3, h, 0, 8, 1, 1, H[2])
		Vorm.bx(v, 3, h, -2, 3, 3, 5, Color("#98A3B8"))
	return v

## Een liggende stam met een half uitgeknaagd wiel eraan: daar was hij net mee bezig.
static func stam(_p := {}) -> Array:
	var v: Array = []
	for x in 24:
		for y in range(-5, 6):
			for z in range(-5, 6):
				var r := 4.4 if x < 15 or x > 19 else 2.2 + absf(x - 17) * 0.5
				var d := Vector2(y, z).length()
				if d > r: continue
				var c: Color = DONKER[1] if (x + y * 2 + z * 3 + 60) % 7 else DONKER[2]
				if x >= 14 and x <= 20: c = H[2] if (x + int(atan2(z, y) * 1.6 + 9.0)) % 3 == 0 else H[0]
				if x == 23: c = H[0] if int(d) % 2 else H[2]
				v.append({"x": x, "y": y + 4, "z": z, "k": c})
	return v

static func kist(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -8, 0, -5, 17, 8, 11, ROOD[2])
	Vorm.bx(v, -8, 7, -5, 17, 1, 11, ROOD[1])
	Vorm.bx(v, -7, 8, -4, 15, 1, 9, DONKER[3])
	for x in [-8, 8]: Vorm.bx(v, x, 0, -5, 1, 8, 11, ROOD[3])
	Vorm.bx(v, -2, 3, 6, 5, 3, 1, MESSING[1])
	for q in [[-7, 15], [8, 15]]: Vorm.bx(v, q[0], 8, 0, 1, 7, 1, DONKER[1])
	Vorm.bx(v, -7, 15, 0, 16, 1, 1, DONKER[0])
	Vorm.tak(v, Vector3(-5, 8, 2), Vector3(-4, 16, 3), 0.5, H[1])            # steel van een hamer
	Vorm.bx(v, -6, 16, 1, 5, 3, 3, Color("#98A3B8"))
	Vorm.tak(v, Vector3(2, 8, -2), Vector3(4, 13, -3), 0.5, TEAL[2])
	Vorm.tak(v, Vector3(5, 8, 2), Vector3(7, 14, 2), 0.5, MESSING[2])
	return v

## Het eind van de ladder die door het luik steekt.
static func ladder(_p := {}) -> Array:
	var v: Array = []
	for z in [0, 11]: Vorm.tak(v, Vector3(4, -6, z), Vector3(-2, 22, z), 0.4, DONKER[0])
	for i in 4: Vorm.bx(v, 3 - roundi(i * 1.3), -1 + i * 6, 0, 2, 1, 12, H[2])
	return v

## Een wolkje stoom uit de buis, 5 beeldjes; in het laatste is er niets.
static func stoom(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := _doek(30, 26)
	if k < 4:
		for i in 3:
			var t := (k + 1) / 4.0
			var m := Vector2(4 + t * (10 + i * 5), 20 - t * (6 + i * 4))
			var r := 1.5 + t * (2.6 + i * 0.7)
			for y in 26: for x in 30:
				var d := Vector2(x - m.x, y - m.y).length()
				if d < r and (k < 2 or (x + y) % 2 == 0 or (k == 2 and d < r * 0.7)): _px(img, x, y, Color("#FFFFFF") if x + y * -1 > m.x - m.y - 1 else Color("#E4EAEE"))
	else: _px(img, 4, 20, Color(1, 1, 1, 0.02))
	return Art.Plaat.new(img, -4, -20)

## Vooraan in de hoek: een krat met opgerolde bouwtekeningen en een grote veer met een knop.
static func voorkrat(_p := {}) -> Array:
	var v: Array = []
	for y in [0, 4, 8]:
		Vorm.bx(v, -12, y, 9, 25, 3, 1, H[2])
		Vorm.bx(v, 12, y, -9, 1, 3, 19, H[2])
		Vorm.bx(v, -12, y, -9, 25, 3, 1, H[4])
		Vorm.bx(v, -12, y, -9, 1, 3, 19, H[4])
	for q in [[-12, 9], [12, 9], [12, -9], [-12, -9]]: Vorm.bx(v, q[0], 0, q[1], 1, 12, 1, H[1])
	Vorm.bx(v, -11, 7, -8, 23, 1, 17, DONKER[3])
	for q in [[-7, -4, 24, 2.3], [-2, -6, 29, 2.3], [-8, 2, 20, 2.0]]:          # opgerolde bouwtekeningen
		for y in range(8, q[2]):
			var sch := roundi((y - 8) * 0.12)
			for x in range(-3, 4):
				for z in range(-3, 4):
					var d := Vector2(x, z).length()
					if d > q[3]: continue
					var c: Color = PLAN[0] if x > 0 else PLAN[1]
					if y == q[2] - 1: c = PLAN[3] if int(d * 1.4) % 2 == 0 else PLAN[1]
					elif y in [12, 13]: c = ROOD[1]
					Vorm.bx(v, q[0] + x - sch, y, q[1] + z, 1, 1, 1, c)
	for i in 34:                                                            # een grote veer
		var a := i * 0.62
		Vorm.bx(v, 5 + roundi(cos(a) * 3.0), 8 + i / 2, 2 + roundi(sin(a) * 3.0), 1, 1, 1, Color("#C3CBDB") if sin(a) + cos(a) > 0.0 else Color("#7F8AA3"))
	Vorm.ell(v, 5, 26, 2, 2.6, 2.2, 2.6, ROOD[1], {"e": 2.0})
	return v

# ------------------------------------------------------------------ onderdelen voor de machine

const DELEN := ["rad", "veer", "toeter", "lamp", "klok", "laars", "magneet", "ketel", "kraan", "propeller", "eend", "borstel"]

## Een los onderdeel dat in een vak van het rek past (en straks in de machine): hoogstens 12 breed, 14 hoog en 7 diep. Het kijkt naar +x. wat = een naam uit DELEN.
static func deel(p := {}) -> Array:
	var v: Array = []
	match p.get("wat", ""):
		"rad":                                                              # een klein messing tandrad, rechtop
			for z in range(-7, 8):
				for y in range(-7, 8):
					var d := Vector2(z, y).length()
					var t := fposmod(Vector2(z, y).angle() / TAU * 8.0 + 0.25, 1.0)
					if d > 6.9 or (d > 5.2 and t > 0.5): continue
					if d < 4.0 and d > 2.0 and absi(z) > 0 and absi(y) > 0: continue
					Vorm.bx(v, -1, y + 7, z, 3, 1, 1, MESSING[1] if d > 5.2 or d < 2.2 else MESSING[2])
			Vorm.bx(v, 2, 7, 0, 1, 1, 1, OOG)
		"veer":
			Vorm.cil(v, 0, 0, 0, 4.0, 1, DONKER[1])
			for i in 62:
				var a := i * 0.42
				Vorm.bx(v, roundi(cos(a) * 3.2), 1 + i / 6, roundi(sin(a) * 3.2), 1, 1, 1, Color("#C3CBDB") if sin(a) + cos(a) > 0.0 else Color("#7F8AA3"))
			Vorm.cil(v, 0, 11, 0, 4.0, 1, ROOD[1])
		"toeter":
			for j in 9:
				var r := 1.4 + 4.4 * pow(j / 8.0, 2.0)
				for z in range(-6, 7): for y in range(-6, 7):
					var d := Vector2(z, y).length()
					if d > r or (j < 8 and d < r - 1.5): continue
					Vorm.bx(v, j - 5, y + 6, z, 1, 1, 1, MESSING[0] if j == 8 and d > r - 1.3 else (DONKER[3] if j == 8 and d < r - 2.0 else MESSING[1 if y > 0 else 2]))
			Vorm.ell(v, -6, 6, 0, 2.2, 2.2, 2.2, ROOD[1], {"e": 2.0})
		"lamp":                                                             # een gloeilamp in een fitting
			Vorm.cil(v, 0, 0, 0, 3.0, 3, MESSING[2])
			Vorm.cil(v, 0, 1, 0, 3.2, 1, MESSING[3])
			Vorm.ell(v, 0, 8, 0, 4.6, 5.0, 4.6, Color("#FFF3C0"), {"e": 2.0})
			Vorm.bx(v, 4, 6, 0, 1, 4, 1, Color("#F0A860"))
			Vorm.bx(v, 4, 9, -1, 1, 1, 3, Color("#F0A860"))
		"klok":                                                             # een wekker met twee bellen
			for z in range(-5, 6): for y in range(-5, 6):
				var d := Vector2(z, y).length()
				if d < 5.4: Vorm.bx(v, -2, y + 6, z, 4, 1, 1, TEAL[1] if d > 3.9 else WIT[0])
			Vorm.bx(v, 2, 6, 0, 1, 3, 1, OOG)
			Vorm.bx(v, 2, 6, -2, 1, 1, 2, OOG)
			for z in [-4, 4]:
				Vorm.ell(v, 0, 12, z, 1.8, 1.8, 2.0, MESSING[1], {"e": 2.0})
				Vorm.bx(v, 0, 0, z - int(z > 0), 2, 2, 2, TEAL[3])
		"laars":
			Vorm.bx(v, -3, 0, -3, 9, 1, 6, DONKER[3])
			Vorm.bx(v, -3, 1, -3, 9, 4, 6, ROOD[1])
			Vorm.bx(v, 4, 4, -3, 2, 1, 6, ROOD[0])
			Vorm.bx(v, -3, 5, -3, 5, 8, 6, ROOD[1])
			Vorm.bx(v, -3, 11, -3, 5, 1, 6, WIT[0])
			Vorm.bx(v, -2, 12, -2, 3, 1, 4, DONKER[3])
		"magneet":
			for z in range(-6, 7): for y in range(0, 14):
				var d := Vector2(z, maxf(0.0, y - 7.0)).length()
				if d > 6.0 or d < 2.6: continue
				Vorm.bx(v, -2, y, z, 4, 1, 1, WIT[0] if y < 3 else ROOD[1])
		"ketel":
			Vorm.ell(v, 0, 5, 0, 4.6, 4.8, 5.0, KOPER[1], {"e": 2.3, "ymin": 0})
			for q in v: if q["y"] in [3]: q["k"] = KOPER[3]
			Vorm.cil(v, 0, 9, 0, 2.6, 1, KOPER[2])
			Vorm.ell(v, 0, 11, 0, 1.2, 1.2, 1.2, DONKER[2], {"e": 2.0})
			Vorm.tak(v, Vector3(3, 5, 4), Vector3(5, 9, 6), 0.7, KOPER[2])
		"kraan":
			Vorm.bx(v, -3, 4, -1, 6, 3, 3, MESSING[1])
			Vorm.bx(v, 3, 1, -1, 3, 6, 3, MESSING[2])
			Vorm.bx(v, 3, 0, -1, 3, 1, 3, MESSING[3])
			Vorm.bx(v, -4, 3, -2, 1, 5, 5, MESSING[3])
			Vorm.bx(v, 0, 7, 0, 1, 3, 1, MESSING[3])
			for z in range(-4, 5): Vorm.bx(v, 0, 10, z, 1, 2, 1, ROOD[1] if absi(z) > 1 else ROOD[2])
			Vorm.bx(v, 4, 0, 0, 1, 1, 1, Color("#8FC7E0"))
		"propeller":
			Vorm.cil(v, 0, 0, 0, 2.6, 2, DONKER[1])
			Vorm.bx(v, 0, 2, 0, 1, 5, 1, DONKER[2])
			for i in 3:
				var a := PI / 2.0 + i * TAU / 3.0
				for j in range(1, 7):
					for w in range(-1, 2):
						if j < 3 and w != 0: continue
						Vorm.bx(v, 1, 7 + roundi(sin(a) * j + cos(a) * w), roundi(cos(a) * j - sin(a) * w), 1, 1, 1, H[1] if w < 1 else H[3])
			Vorm.bx(v, 2, 6, -1, 1, 3, 3, MESSING[1])
		"eend":                                                             # nog niet geverfd
			_eendje(v, -6, -1, 0, 1.0, 1)
			for q in v:
				var k: Color = q["k"]
				if k == EEND[0]: q["k"] = H[0]
				elif k == EEND[1]: q["k"] = H[1]
				elif k == EEND[2]: q["k"] = H[2]
				elif k != OOG: q["k"] = H[3]
			v = v.map(func(q): return {"x": q["x"] + 1, "y": q["y"], "z": q["z"], "k": q["k"]})
		"borstel":                                                          # een rol met haren
			Vorm.bx(v, 0, 5, -6, 1, 1, 13, Color("#98A3B8"))
			for z in range(-5, 6):
				for x in range(-4, 5): for y in range(-4, 5):
					var d := Vector2(x, y).length()
					if d < 4.4 - float((z + 20) % 2) * 0.7: Vorm.bx(v, x, 5 + y, z, 1, 1, 1, TEAL[1] if (z + 20) % 4 < 2 else PLAN[0])
	return v

## Het stokje dat Bever ervoor stak: een afgeknaagd takje tussen de tanden van het grote rad. Zolang het erin zit staat alles stil.
static func stokje(_p := {}) -> Art.Plaat:
	var img := _doek(40, 34)
	for i in 60:
		var t := i / 59.0
		var q := Vector2(4, 28).lerp(Vector2(34, 7), t) + Vector2(0, sin(t * PI) * 1.5)
		for d in 3: _px(img, int(q.x), int(q.y) + d, [H[1], DONKER[0], DONKER[2]][d] if t > 0.10 and t < 0.90 else [H[0], H[1], H[3]][d])
	for i in 7: for d in 2: _px(img, 22 + i, 13 - i + d, DONKER[1 + d])        # een zijtakje met twee blaadjes
	for q in [[28, 4], [25, 7]]:
		for y in range(-2, 3): for x in range(-3, 4): if absf(x) / 3.4 + absf(y) / 2.2 < 1.0: _px(img, q[0] + x + 2, q[1] + y, Palet.LOOF[2 if y < 1 else 4])
	return Art.Plaat.new(_omlijn(img), -19, -18)
