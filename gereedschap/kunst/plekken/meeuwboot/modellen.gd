# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de boot van Meeuw: de werktafel met de bakken, de foto's aan de lijn, de lamp, de emmers, de druppels, de hangmat, de camera en het trapje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const G := preload("res://plekken/gracht/gevels.gd")
const Markt := preload("res://plekken/marktplein/modellen.gd")
const WIT: Array = Palet.WITHOUT
const INKT := Color("#4C5166")
const ZINK := [Color("#D3D9DF"), Color("#B5BECA"), Color("#96A1B2"), Color("#778397"), Color("#5F6A80")]
const ROOD := Color("#FF6A50")
const WARM := Color("#FFE9AE")

static func tabel() -> Dictionary:
	return {"tafel_": tafel, "fotos": fotos, "afdruk": afdruk, "lamp_": lamp, "emmers": emmers, "druppels": druppels, "hangmat": hangmat, "camera": camera, "trapje": trapje,
		"balk": balk, "gemist": gemist, "krat_": krat, "munten": munten, "kaars_": kaars, "eendje": eendje, "schaduw_camera": func(_p := {}) -> Art.Plaat: return camera_met_schaduw(), "poten": poten}

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _vlak(img: Image, x: int, y: int, b: int, h: int, k: Color) -> void: img.fill_rect(Rect2i(x, y, b, h), k)

# ------------------------------------------------------------------ de foto's

const FB := 36
const FH := 28
const NACHT := [Color("#26324B"), Color("#33435F"), Color("#465A78"), Color("#62799A"), Color("#8FA5BE")]

## Een foto recht van voren, met een witte rand. soort: "leeg" (nog wit), "schim" (er komt iets op), "vlek" (donker water met een bult: de foto die in de krant stond) of "heel" (er staat een tak op).
static func foto(soort: String) -> Image:
	var b := FB if soort != "heel" else FB + 10
	var img := Image.create_empty(b, FH, false, Image.FORMAT_RGBA8)
	_vlak(img, 0, 0, b, FH, WIT[0])
	for x in b: _zet(img, x, FH - 1, WIT[2])
	for y in FH: _zet(img, 0, y, WIT[1])
	if soort == "leeg":
		for i in 5: _vlak(img, 3 + i * 2, 3 + i, 7, 1, WIT[1])
		return img
	for y in range(2, FH - 3):
		for x in range(2, b - 2):
			var v := Ruis.vlek(x * 1.0, y * 3.0, 11.0, 4)
			var k: Color = NACHT[1] if v < 0.45 else NACHT[2]
			if y > 9 and (y * 7 + x / 5) % 11 == 0: k = NACHT[3]
			if y < 8: k = NACHT[0] if (x / 6 + y / 3) % 3 else NACHT[1]                          # de kademuur
			if y == 8: k = NACHT[3]
			if y > 9 and absi(x - b + 9) < 3 - absi(y - 14) / 4 and y % 2 == 0: k = Color("#E9D9A4")        # het licht van een raam op het water
			_zet(img, x, y, k)
	if soort == "schim":
		for y in range(2, FH - 3): for x in range(2, b - 2): _zet(img, x, y, img.get_pixel(x, y).lerp(WIT[0], 0.66))
	var m := Vector2(15, 17)
	for y in range(9, FH - 3):
		for x in range(2, b - 2):
			var d := Vector2((x - m.x) / 11.0, (y - m.y) / 3.6).length()
			var bult := Vector2((x - m.x + 1) / 5.5, (y - m.y + 2.4) / 4.4).length()
			if minf(d, bult) < 1.0:
				var k: Color = Color("#151D30") if soort != "heel" else ([Color("#5D4A45"), Color("#75604F"), Color("#8D7660")][clampi(int((m.y + 3 - y) * 0.45) + (x + y) % 2, 0, 2)])
				_zet(img, x, y, k if soort != "schim" else Color("#9DA6B6"))
			elif minf(d, bult) < 1.22 and (x + y) % 2: _zet(img, x, y, img.get_pixel(x, y).lerp(Color("#151D30"), 0.5 if soort != "schim" else 0.15))
	if soort == "heel":                                                                     # de tak die eraf geknipt was, met drie blaadjes
		for q: Array in [[20, 14, 26, 8], [26, 8, 32, 5], [25, 9, 30, 11]]:
			for i in 9:
				var t := i / 8.0
				for dy in 2: _zet(img, roundi(lerpf(q[0], q[2], t)), roundi(lerpf(q[1], q[3], t)) + dy, Color("#8D7660") if dy == 0 else Color("#5D4A45"))
		for q: Array in [[32, 3], [29, 3], [31, 11]]: _vlak(img, q[0], q[1], 3, 2, Color("#8DB07A")); _zet(img, q[0] + 1, q[1] - 1, Color("#A9C78F"))
		for x in range(24, 38): if x % 3: _zet(img, x, 15, NACHT[4])
	return img

static func _knijper(img: Image, x: int, y: int) -> void:
	_vlak(img, x, y - 2, 2, 5, Palet.HOUT[2])
	_zet(img, x + 1, y, Palet.HOUT[4])

const LIJN := 196                          ## zo lang is de lijn, van wand tot wand
const HANGT := [[22, "leeg"], [70, "vlek"], [122, "heel"]]

static func _zak(x: float) -> float: return sin(x / LIJN * PI) * 7.0

## De lijn met drie foto's: wit papier, de vlek, en de hele foto met de tak. beeld 0 tot 3: ze wiegen een beetje. Met "stuks" hangen er alleen de eerste zoveel. Voetpunt: het begin van de lijn.
static func fotos(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(LIJN, 48, false, Image.FORMAT_RGBA8)
	for x in LIJN: _zet(img, x, 6 + roundi(_zak(x)), Palet.ZAND[3] if x % 5 else Palet.ZAND[1])
	for i in mini(3, p.get("stuks", 3)):
		var f := foto(HANGT[i][1])
		var b := f.get_width()
		var x0: int = HANGT[i][0]
		var wieg: int = [0, 1, 0, -1][(k + i) % 4]
		for y in FH:
			var dx := roundi(wieg * y / float(FH) * 1.4)
			for x in b:
				var y1 := 8 + roundi(_zak(x0 + x)) + y
				_zet(img, x0 + x + dx, y1, f.get_pixel(x, y))
				if y == FH - 1: _zet(img, x0 + x + dx, y1 + 1, Color(0.16, 0.18, 0.30, 0.25))
		for x: int in [x0 + 4, x0 + b - 6]: _knijper(img, x, 7 + roundi(_zak(x)))
	return Art.Plaat.new(img, 0, -6)

## Een plaatje plat op een tafel gelegd: (u, v) loopt over x en z. `b` en `d` in voxels.
static func _plat(bron: Image, b: float, d: float) -> Art.Plaat:
	var img := Image.create_empty(int((b + d) * 2) + 4, int(b + d) + 4, false, Image.FORMAT_RGBA8)
	var x0 := int(d * 2) + 2
	for py in img.get_height():
		for px in img.get_width():
			var s := py - 1.0
			var q := (px - x0) / 2.0
			var x := (s + q) / 2.0
			var z := (s - q) / 2.0
			if x < 0.0 or z < 0.0 or x >= b or z >= d: continue
			img.set_pixel(px, py, bron.get_pixel(clampi(int(x / b * bron.get_width()), 0, bron.get_width() - 1), clampi(int(z / d * bron.get_height()), 0, bron.get_height() - 1)))
	return Art.Plaat.new(img, -x0, -1)

## De foto in de middelste bak. beeld 0: wit papier, 1: er komt iets op, 2: de vlek, 3: de hele foto met de tak. Voetpunt: de hoek van de bak, op het water.
static func afdruk(p := {}) -> Art.Plaat:
	var f := foto(["leeg", "schim", "vlek", "heel"][p.get("beeld", 0)])
	var pl := _plat(f, 11.0, 9.0)
	for y in pl.img.get_height(): for x in pl.img.get_width():                                 # er staat een laagje water op
		var c := pl.img.get_pixel(x, y)
		if c.a > 0.5: pl.img.set_pixel(x, y, c.lerp(Color("#9FC0C0"), 0.16 if (x + y * 2) % 13 > 2 else 0.5))
	return pl

## Foto's die hij aan de wand prikte. Op elke foto is iets net weg: een staart, een vleugel, een plons, een voet. Schuin, zoals de rechterwand loopt. `nr` 0 tot 5.
static func gemist(p := {}) -> Art.Plaat:
	var nr: int = p.get("nr", 0)
	var b := 20
	var h := 16
	var v := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	_vlak(v, 0, 0, b, h, WIT[0])
	var lucht: Color = [Color("#A9C6D6"), Color("#C9D8D2"), Color("#E3CDA9"), Color("#9DB4C4"), Color("#B9CBB2"), Color("#8E97B4")][nr]
	_vlak(v, 2, 2, b - 4, h - 5, lucht)
	_vlak(v, 2, 9, b - 4, 4, lucht.darkened(0.22))
	match nr:
		0: for i in 6: _vlak(v, b - 4 - i, 7 - i / 2, 2, 3, Color("#D9835A") if i < 4 else WIT[0])            # de staart van een vos
		1: for i in 7: _zet(v, 2 + i, 6 - i / 2, WIT[0]); _zet(v, 2 + i, 7 - i / 2, WIT[2])                     # het puntje van een vleugel
		2:                                                                                                  # een plons
			for q: Array in [[9, 5], [7, 6], [12, 6], [6, 8], [13, 8], [10, 3]]: _vlak(v, q[0], q[1], 1, 2, WIT[0])
			_vlak(v, 6, 10, 9, 1, WIT[0])
		3: _vlak(v, 2, 6, 3, 6, Color("#6C5A58")); _vlak(v, 2, 11, 5, 1, Color("#6C5A58"))                       # de hak van een laars
		4:                                                                                                  # een leeg bankje met kruimels
			_vlak(v, 5, 8, 10, 1, Palet.HOUT[4]); _vlak(v, 6, 9, 1, 3, Palet.HOUT[5]); _vlak(v, 13, 9, 1, 3, Palet.HOUT[5])
			for x: int in [8, 10, 11]: _zet(v, x, 7, Palet.HERFST[2])
		5: _vlak(v, 3, 3, 8, 7, Color("#E6BBA6")); _vlak(v, 3, 3, 8, 2, Color("#D69F8C"))                        # een duim voor de lens
	var img := Image.create_empty(b, h + b / 2 + 2, false, Image.FORMAT_RGBA8)
	for x in b:
		for y in h: _zet(img, x, y + x / 2, v.get_pixel(x, y).lerp(Color("#8C86A8"), 0.12))
		_zet(img, x, h + x / 2, Color(0.16, 0.18, 0.30, 0.3))
	_vlak(img, 9, 4, 2, 2, [G.BORDEAUX[2], Palet.GEEL[3], G.KOPER[3]][nr % 3])
	return Art.Plaat.new(img, 0, 0)

# ------------------------------------------------------------------ de lamp

## De lamp boven de tafel, recht van voren, aan zijn snoer, met zijn licht erbij: dat valt half doorzichtig over alles heen. stand: "rood", "gewoon" of "uit".
## `gloed`: false laat de schijn weg; `nacht`: de kap staat in rood licht. Voetpunt: de haak in de balk.
static func lamp(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "rood")
	var nacht: bool = p.get("nacht", false)
	var img := Image.create_empty(36, 80, false, Image.FORMAT_RGBA8)
	const M := 18
	var kap: Array = [Color("#9CCBB4"), Color("#6FA48F"), Color("#4F8375"), Color("#3A655D"), Color("#2C4E4A")]
	if nacht: kap = [Color("#C05A50"), Color("#8C3B40"), Color("#692C36"), Color("#4E222E"), Color("#3A1B26")]
	for y in 49: _zet(img, M, y, INKT if not nacht else Color("#3A1B26"))
	_vlak(img, M - 3, 46, 7, 5, kap[4])
	_vlak(img, M + 1, 46, 2, 4, kap[2])
	for y in 11:                                                             # de kap, van email
		var half := 5.0 + 10.0 * sin((y + 1) / 11.0 * PI / 2.0)
		for x in range(-16, 17):
			if absf(x) > half: continue
			var u := x / half
			var k: Color = kap[1] if u > 0.45 else (kap[2] if u > -0.35 else kap[3])
			if u > 0.62 and u < 0.80 and y > 2: k = kap[0]
			if absf(x) > half - 1.0 or y == 0: k = kap[4]
			_zet(img, M + x, 51 + y, k)
	for x in range(-16, 17):                                                 # de witte rand, en de binnenkant eronder
		_zet(img, M + x, 62, (Color("#FFF1E6") if not nacht else Color("#FF9C80")) if x > -6 else (Color("#D9C9C4") if not nacht else Color("#B8564E")))
		if absi(x) < 14: _zet(img, M + x, 63, {"rood": Color("#8E2B30"), "gewoon": Color("#D9A860"), "uit": Color("#55616B")}[stand])
		if absi(x) < 11: _zet(img, M + x, 64, {"rood": Color("#C43A34"), "gewoon": Color("#F2CC84"), "uit": Color("#6B7782")}[stand])
	var peer: Array = {"rood": [Color("#FFE2CC"), Color("#FF8A66"), Color("#F2452F"), Color("#B92A26")], "gewoon": [Color("#FFFFF2"), Palet.LICHT, Palet.LICHT_D, Color("#D99B4E")], "uit": [Color("#FFFDF6"), Color("#E4E0DC"), Color("#C9C5C6"), Color("#A5A2AA")]}[stand]
	for y in range(-7, 8): for x in range(-6, 7):
		var d := Vector2(x / 5.6, y / 6.4).length()
		if d > 1.0: continue
		var e := Vector2(x - 1.0, y + 1.0).length()
		_zet(img, M + x, 69 + y, peer[3] if d > 0.84 else (peer[0] if e < 2.2 else (peer[1] if e < 3.8 else peer[2])))
	var pl := Art.Plaat.new(img, -M, 0)
	if stand == "uit": return pl
	if not p.get("gloed", true): return Markt.samen([[_halo(stand == "rood"), Vector2i(0, 69)], [pl, Vector2i.ZERO]])
	return Markt.samen([[_gloed(stand == "rood"), Vector2i(0, 69)], [_halo(stand == "rood"), Vector2i(0, 69)], [pl, Vector2i.ZERO]])

static func _halo(rood: bool) -> Art.Plaat:
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64: for x in 64:
		var d := Vector2(x - 32, y - 32).length() + ((x + y) % 2) * 1.5
		if d < 30.0: img.set_pixel(x, y, Color(Color("#FF6E4A") if rood else Color("#FFE9B0"), 0.16 if d > 20.0 else 0.30))
	return Art.Plaat.new(img, -32, -32)

## De schijn van de lamp: ringen, steeds ijler, met een rafelrand van om en om pixels. Diep rood: het maakt de hoek donkerder, niet bleker.
static func _gloed(rood: bool) -> Art.Plaat:
	const RX := 128.0
	const RY := 112.0
	var img := Image.create_empty(256, 224, false, Image.FORMAT_RGBA8)
	var k := Color("#A8141C") if rood else Color("#FFD98C")
	for y in 224:
		for x in 256:
			var t := 1.0 - Vector2((x - RX) / RX, (y - RY) / RY).length()
			if t <= 0.0: continue
			var trap := minf(5.0, floorf(t * 6.2 + ((x + y) % 2) * 0.5))
			if trap > 0.0: img.set_pixel(x, y, Color(k, [0.0, 0.10, 0.19, 0.27, 0.34, 0.40][int(trap)] * (1.0 if rood else 0.55)))
	return Art.Plaat.new(img, -128, -96)

# ------------------------------------------------------------------ water dat binnenkomt

## Waar het lekt: [x, z, wat eronder staat]. Alles staat achterin, dan loopt er nooit iemand achterlangs.
const LEK := [[17, 33, "emmer"], [41, 24, "teil"], [20, 56, "pan"], [72, 26, "emmer"]]

static func _bak(v: Array, x: int, z: int, soort: String, vol: bool) -> void:
	var water := Palet.WATER[3] if vol else Palet.WATER[5]
	match soort:
		"emmer":
			Vorm.cil(v, x, 0, z, 3.2, 8, Palet.BLAUW[2], 4.2)
			Vorm.cil(v, x, 7, z, 4.3, 1, Palet.BLAUW[1])
			Vorm.cil(v, x, 7, z, 3.3, 1, water if vol else Palet.BLAUW[4])
			if not vol: Vorm.cil(v, x, 7, z, 1.5, 1, water)
			for i in 9: Vorm.bx(v, x - 4 + i, 8 + [0, 2, 3, 4, 4, 4, 3, 2, 0][i], z, 1, 1, 1, ZINK[3])
		"teil":
			for j in 6: Vorm.cil(v, x, j, z, 7.2 + j * 0.35, 1, ZINK[1] if j != 2 else ZINK[2])
			Vorm.cil(v, x, 5, z, 9.2, 1, ZINK[0])
			Vorm.cil(v, x, 5, z, 8.0, 1, water if vol else ZINK[3])
			if not vol: Vorm.cil(v, x, 5, z, 5.0, 1, water)
			for s: int in [-1, 1]: Vorm.bx(v, x + s * 10 - 1, 4, z - 2, 2, 1, 4, ZINK[2])
		"pan":
			Vorm.cil(v, x, 0, z, 4.6, 6, G.BORDEAUX[2])
			Vorm.cil(v, x, 5, z, 4.8, 1, G.BORDEAUX[1])
			Vorm.cil(v, x, 5, z, 3.8, 1, water if vol else G.BORDEAUX[4])
			if not vol: Vorm.cil(v, x, 5, z, 2.0, 1, water)
			Vorm.bx(v, x - 1, 4, z + 5, 2, 1, 7, INKT)

## Onder elk lek staat iets: een emmer, een teil, een steelpan en nog een emmer. stand: "laag" of "vol" (het water staat tot de rand, en er ligt een plasje omheen). Voetpunt: (0, 0, 0) van de kamer.
static func emmers(p := {}) -> Art.Plaat:
	var vol: bool = p.get("stand", "laag") == "vol"
	var v: Array = []
	for q: Array in LEK: _bak(v, q[0], q[1], q[2], vol)
	var pl := Art.bak(v)
	if not vol: return pl
	var nat := Image.create_empty(300, 160, false, Image.FORMAT_RGBA8)                         # het loopt over
	for q: Array in LEK:
		var m := Vector2(150 + (q[0] - q[1]) * 2 - 4, q[0] + q[1] + 4)
		for y in range(-11, 12): for x in range(-26, 27):
			var d := Vector2(x / (22.0 if q[2] == "teil" else 17.0), y / (10.0 if q[2] == "teil" else 8.0)).length() + (Ruis.vlek(x + 40.0, y * 2.0, 6.0, int(q[0])) - 0.5) * 0.3
			if d < 1.0: _zet(nat, int(m.x) + x, int(m.y) + y, Color("#A9C6CB") if d < 0.9 and (x + y * 3) % 17 < 3 else Color("#7FA3AF"))
	return Markt.samen([[Art.Plaat.new(nat, -150, 0), Vector2i.ZERO], [pl, Vector2i.ZERO]])

## Druppels uit de naden van het dek, boven elk lek een. beeld 0 tot 3: hij hangt, valt, valt verder, en spat. Ze lopen niet gelijk. Voetpunt: (0, 0, 0) van de kamer.
static func druppels(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(300, 300, false, Image.FORMAT_RGBA8)
	var licht := Color("#E4F4F4")
	var blauw := Color("#9FC8D6")
	for i in LEK.size():
		var q: Array = LEK[i]
		var x := 150 + (int(q[0]) - int(q[1])) * 2
		var onder: int = 200 + int(q[0]) + int(q[1]) - {"emmer": 16, "teil": 11, "pan": 11}[q[2]]
		var boven := 62 + i * 3                                                          # rij 0 van de kamer ligt op 60
		match (k + i) % 4:
			0: for d: Array in [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2]]: _zet(img, x + d[0], boven + d[1] + 2, blauw)
			1, 2:
				var y := roundi(lerpf(boven, onder, 0.34 if (k + i) % 4 == 1 else 0.80))
				for j in 6: _zet(img, x, y + j, licht if j > 2 else blauw)
				for j in 3: _zet(img, x + 1, y + 3 + j, blauw)
			3:
				for d: Array in [[-4, -3], [-3, -5], [4, -3], [5, -5], [0, -6], [1, -3]]: _zet(img, x + d[0], onder + d[1], licht)
				for d in range(-5, 7): if d not in [0, 1]: _zet(img, x + d, onder + (1 if absi(d) < 4 else 0), licht)
	var vak := img.get_used_rect()
	return Art.Plaat.new(img.get_region(vak), vak.position.x - 150, vak.position.y - 200)

## Een badeendje in de teil. beeld 0 en 1: het dobbert, 2: het kijkt om.
static func eendje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var rijen: Array = [["...yyy...", "..yykyy..", "..yyyoo..", "y.yyy....", "yyyyyyy..", "YyyyyyyY.", ".YYYYYY.."], ["...yyy...", "..ykyyy..", ".ooyyy...", "...yyy..y", "..yyyyyyy", ".Yyyyyyy.", "..YYYYYY."]][1 if k == 2 else 0]
	var pl: Art.Plaat = preload("res://kern/teken.gd").vel(rijen)
	return Art.Plaat.new(pl.img, pl.dx, pl.dy + (1 if k == 1 else 0))

# ------------------------------------------------------------------ de spullen

## De werktafel tegen de rechterwand, met drie bakken, flessen, een wekker en een vergroter.
static func tafel(_p := {}) -> Array:
	var v: Array = []
	const B := 42
	const D := 14
	const H := 13
	Vorm.bx(v, 0, H, 0, B, 1, D, Palet.HOUT[2])
	for x in range(0, B, 7): Vorm.bx(v, x, H, 0, 1, 1, D, Palet.HOUT[3])
	Vorm.bx(v, 0, H - 2, D - 1, B, 2, 1, Palet.HOUT[4])
	for x: int in [1, B - 3]: for z: int in [1, D - 3]: Vorm.bx(v, x, 0, z, 2, H - 2, 2, Palet.HOUT[5])
	Vorm.bx(v, 1, 4, 1, B - 2, 1, D - 3, Palet.HOUT[4])
	# onder de tafel: dozen papier en een rol
	Vorm.bx(v, 6, 5, 4, 9, 4, 8, Palet.GEEL[3]); Vorm.bx(v, 6, 8, 4, 9, 1, 8, Palet.GEEL[2])
	Vorm.bx(v, 17, 5, 5, 8, 3, 7, WIT[2]); Vorm.bx(v, 18, 8, 5, 7, 2, 7, WIT[1])
	for i in 3: Vorm.cil(v, 30 + i * 3, 5, 8, 1.2, 5 + i % 2, [G.BORDEAUX[2], ZINK[2], G.KOPER[3]][i])
	# de bakken: ontwikkelen, spoelen, vastleggen
	for i in 3:
		var x0 := 1 + i * 13
		Vorm.bx(v, x0, H + 1, 2, 13 if i < 2 else 12, 2, 11, [ZINK[1], WIT[1], G.BORDEAUX[1]][i])
		Vorm.bx(v, x0 + 1, H + 2, 3, 11 if i < 2 else 10, 1, 9, [Color("#A9C2B4"), Color("#9FC0C0"), Color("#C2B59B")][i])
	Vorm.bx(v, 10, H + 3, 8, 6, 1, 1, Palet.HOUT[3])                                            # een tang op de rand
	return v

static func trapje(_p := {}) -> Array:
	var v: Array = []
	for i in 5:
		var h := 14 - i * 3
		Vorm.bx(v, 0, h - 2, i * 4, 15, 2, 4, Palet.HOUT[2])
		Vorm.bx(v, 0, h - 1, i * 4 + 3, 15, 1, 1, Palet.HOUT[1])
		if h > 2: Vorm.bx(v, 1, 0, i * 4, 13, h - 2, 3, Palet.HOUT[5])
	for x: int in [0, 14]:
		for i in 20: Vorm.bx(v, x, maxi(0, 11 - i * 3 / 4), i, 1, 2, 1, Palet.HOUT[4])
	return v

## Een hangmat langs de linkerwand, langs z, leeg, met een kussen en een opgevouwen deken. beeld 0 hangt, 1 en 2 schommelt.
static func hangmat(p := {}) -> Array:
	var v: Array = []
	var s: int = [0, 1, -1][p.get("beeld", 0)]
	const L := 48
	for z in L:
		var t := z / float(L - 1)
		var boog := sin(t * PI)
		var y := 22.0 - boog * 9.0
		var half := 5.6 * smoothstep(0.0, 0.24, t) * smoothstep(0.0, 0.24, 1.0 - t)
		if z < 9 or z > L - 10:                                             # twee touwen die uit elkaar lopen
			for q: float in [-1.0, 1.0]: Vorm.bx(v, 6.0 - (1.0 - boog * 1.6) * 4.0 * float(boog < 0.62) + q * half + s * boog, y + 2.2 * smoothstep(0.0, 0.2, boog), z, 1, 1, 1, Palet.ZAND[3] if z % 3 else Palet.ZAND[4])
			continue
		for x in range(-7, 8):
			if absf(x) > half + 0.4: continue
			var u := absf(x) / maxf(half, 1.0)
			var k: Color = Color("#F3E7D0") if absi(x) > 1 else Color("#D8877C")
			if absi(x) in [3, 4]: k = Color("#8FB3BA")
			if u > 0.84: k = Color("#C9726F")
			Vorm.bx(v, 6 + x + s * boog, roundi(y + u * u * 4.0), z, 1, 1, 1, k)
	Vorm.ell(v, 6 + s, 16.0, 35, 3.4, 1.7, 3.4, WIT[0], {"e": 2.8})
	for j in 3: Vorm.bx(v, 4 + s, 14 + j, 15, 5, 1, 6, [Color("#7FA08C"), Color("#9DB9A4"), Color("#7FA08C")][j])
	for z: int in [-1, L]: Vorm.bx(v, 0, 21, z, 2, 2, 1, Palet.GEEL[3])
	return v

## Alleen de poten, voor wat je niet in kunt lopen.
static func poten(_p := {}) -> Array:
	var v: Array = []
	for q: Array in [[-7, 4], [7, 6], [1, -8]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(0, 22, 0), 0.0, Palet.HOUT[3])
	return v

static func camera_met_schaduw() -> Art.Plaat:
	var sch := Markt.met_schaduw(poten())
	return Markt.samen([[sch, Vector2i.ZERO], [camera(), Vector2i.ZERO]])

## De oude camera op drie poten, met een balg en een koperen lens. beeld 0 gewoon, 1 hij flitst, 2 tot 4 er zakt een foto uit.
static func camera(p := {}) -> Art.Plaat:
	var v: Array = []
	for q: Array in [[-7, 4], [7, 6], [1, -8]]:
		Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(0, 22, 0), 0.0, Palet.HOUT[3])
		Vorm.tak(v, Vector3(q[0] * 0.5 + 1, 11, q[1] * 0.5), Vector3(1, 22, 0), 0.0, Palet.HOUT[4])
	Vorm.bx(v, -3, 22, -3, 8, 1, 7, Palet.GEEL[4])
	Vorm.bx(v, -5, 23, -4, 4, 10, 9, Palet.HOUT[3])
	Vorm.bx(v, -5, 32, -4, 4, 1, 9, Palet.HOUT[2])
	for i in 5:                                                             # de balg
		var r := 4 - i / 2
		Vorm.bx(v, -1 + i, 28 - r, -r, 1, r * 2, r * 2 + 1, INKT if i % 2 else Color("#6D7389"))
	Vorm.bx(v, 4, 24, -3, 2, 8, 7, Palet.HOUT[3])
	Vorm.cil(v, 6, 27, 0.0, 0.0, 1, Palet.GEEL[3])
	for x: int in [6, 7]: for y in range(-2, 3): for z in range(-2, 3): if Vector2(y, z).length() < 2.4: Vorm.bx(v, x, 28 + y, z, 1, 1, 1, (Palet.GEEL[2] if Vector2(y, z).length() > 1.3 else Palet.BLAUW[4]))
	Vorm.bx(v, 8, 29, 0, 1, 1, 1, Palet.BLAUW[0])
	Vorm.bx(v, -4, 33, 0, 1, 4, 1, INKT)                                       # de flitser: een schaaltje op een steel
	for z in range(-4, 5): Vorm.bx(v, -4 + int(absi(z) > 2), 37 + int(absi(z) > 2), z, 2, 1, 1, ZINK[0])
	var pl := Art.bak(v)
	if p.get("beeld", 0) == 0: return pl
	if p.get("beeld", 0) >= 2:                                              # er zakt een foto uit: wie er stond is net weg
		var lang: int = [5, 11, 17][int(p["beeld"]) - 2]
		var f := Image.create_empty(17, 17, false, Image.FORMAT_RGBA8)
		_vlak(f, 0, 0, 17, lang, WIT[0])
		_vlak(f, 2, lang - 15, 13, 11, Color("#A9C6D6"))
		_vlak(f, 2, lang - 9, 13, 5, Color("#8FAE8C"))
		for i in 5: _vlak(f, 14 - i, lang - 9 - i / 2, 1, 3, Color("#E0894F") if i < 3 else WIT[0])
		f.fill_rect(Rect2i(0, 0, 17, 1), Color("#4C5166"))
		for y in range(lang, 17): for x in 17: f.set_pixel(x, y, Color(0, 0, 0, 0))
		return Markt.samen([[pl, Vector2i.ZERO], [Art.Plaat.new(f, -2, -42), Vector2i.ZERO]])
	var img := Image.create_empty(70, 70, false, Image.FORMAT_RGBA8)
	for y in 70: for x in 70:
		var d := Vector2(x - 35, y - 35)
		var r := 15.0 + 15.0 * pow(absf(cos(d.angle() * 4.0)), 7.0)
		if d.length() < r: _zet(img, x, y, Color(Color("#FFFDF0"), 1.0 if d.length() < r * 0.5 else 0.62))
	return Markt.samen([[pl, Vector2i.ZERO], [Art.Plaat.new(img, -42, -115), Vector2i.ZERO]])

## De dekbalk bovenin, met een natte naad. Recht van voren, over de hele breedte; de lijn en de lamp hangen eraan.
static func balk(p := {}) -> Art.Plaat:
	var b: int = p.get("breed", 270)
	var img := Image.create_empty(b, 18, false, Image.FORMAT_RGBA8)
	for x in b:
		for y in 14:
			var k: Color = Palet.HOUT[4] if y > 2 else Palet.HOUT[3]
			if y > 10: k = Palet.HOUT[5]
			var nerf := Ruis.punt(x >> 4, y >> 1, 7)
			if nerf < 0.16 and y > 2: k = Palet.HOUT[5]
			elif nerf > 0.90: k = Palet.HOUT[3]
			_zet(img, x, y, k)
		_zet(img, x, 14, Palet.HOUT[6])
		if (x + 7) % 5 < 3: _zet(img, x, 15, Color(0.16, 0.18, 0.30, 0.35))
		if x % 46 in [3, 5]: _zet(img, x, 6, Palet.HOUT[6])
	return Art.Plaat.new(img, 0, 0)

## De kist waar Meeuw aan zit: rolletjes film achterop, en voorop plaats voor een kaars (`kaars`) en zijn munten (`munten`).
static func krat(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 20, 10, 15, Palet.HOUT[2])
	for y: int in [2, 6]: Vorm.bx(v, 0, y, 14, 20, 1, 1, Palet.HOUT[4]); Vorm.bx(v, 19, y, 0, 1, 1, 15, Palet.HOUT[4])
	for z in 15: Vorm.bx(v, 0, 10, z, 20, 1, 1, Palet.HOUT[1] if z % 5 else Palet.HOUT[3])
	for q: Array in [[3, 2, 0], [7, 3, 1], [11, 2, 2]]:                                  # rolletjes film
		Vorm.cil(v, q[0], 11, q[1], 1.5, 3, [G.BORDEAUX[2], Palet.GEEL[3], ZINK[2]][q[2]])
		Vorm.cil(v, q[0], 14, q[1], 1.5, 1, INKT)
	return v

## De munten van Meeuw, netjes op een rij. `aantal`: 8 (wat de krant hem gaf) of 10. Voetpunt: dat van de kist.
static func munten(p := {}) -> Array:
	var v: Array = []
	for i in int(p.get("aantal", 8)):
		var q := Vector2i(7 + (i % 5) * 2, 9 + (i / 5) * 3)
		Vorm.bx(v, q.x, 11, q.y, 1, 1, 2, Palet.GEEL[2] if i % 2 else Palet.GEEL[3])
	return v

## Een stompje kaars op een schoteltje. stand: "uit" of "aan", met een kleine kring licht eromheen.
static func kaars(p := {}) -> Art.Plaat:
	var aan: bool = p.get("stand", "uit") == "aan"
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.3, 1, Palet.GEEL[4])
	Vorm.bx(v, 0, 1, 0, 2, 4, 2, WIT[0])
	Vorm.bx(v, 1, 3, 1, 1, 2, 1, WIT[2])
	Vorm.bx(v, 0, 5, 0, 1, 1, 1, INKT)
	if aan: Vorm.bx(v, 0, 5, 0, 1, 2, 1, Palet.LICHT); Vorm.bx(v, 0, 7, 0, 1, 1, 1, Palet.VUUR)
	var pl := Art.bak(v)
	if not aan: return pl
	var img := Image.create_empty(72, 56, false, Image.FORMAT_RGBA8)
	for y in 56: for x in 72:
		var d := Vector2((x - 36) / 36.0, (y - 28) / 28.0).length() + ((x + y) % 2) * 0.05
		if d < 1.0: img.set_pixel(x, y, Color(Color("#FFCF7A"), 0.10 if d > 0.66 else (0.18 if d > 0.36 else 0.28)))
	return Markt.samen([[Art.Plaat.new(img, -36, -38), Vector2i.ZERO], [pl, Vector2i.ZERO]])
