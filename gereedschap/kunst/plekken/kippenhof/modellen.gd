# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het erf van Kip: het rode hok met zijn trapje, de ren, de mesthoop die een nest hoort te zijn, en wat er rondscharrelt. `beeld` kiest het beeldje.
const Vorm := preload("res://kern/vorm.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Lente := preload("res://plekken/kippenhof/lente.gd")

const WIT: Array = Palet.WITHOUT
const HOUT: Array = Palet.HOUT
const ROOD: Array = Palet.ROOD
const OOG := Color("#4A3F47")
const LEVEND := ["kuiken", "windhaan", "ton"]

static func tabel() -> Dictionary:
	return {"hok": hok, "deurtje": deurtje, "ren": ren, "hoop": hoop, "nest": nest, "wordt": wordt, "ei": ei, "emmer_": emmer, "kuiken": kuiken, "ton_": ton, "tonvorm": _tonvorm,
		"windhaan": windhaan, "pootjes": pootjes, "waait": waait, "bui": Lente.bui, "bloesem": Lente.bloesem, "verre_molen": Lente.molen, "drinkbak": drinkbak, "niets": niets, "bosje": Lente.bosje}

## Bloesem die van de boom af waait.
static func waait(p := {}) -> Art.Plaat: return Lente.waait(int(p.get("beeld", 0)), 4, p["sporen"], p.get("lang", 18), Vector2(-6.5, 3.6), p.get("zaad", 1))

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Lente.leeg(1, 1), 0, 0)

# ------------------------------------------------------------------ het hok

const HX0 := -13                 ## het hok loopt langs x, het trapje gaat naar rechtsvoor
const HX1 := 12
const HZ := 10
const VLOER := 7
const MUUR := 24

static func _rood(a: int, y: int) -> Color:
	if posmod(a, 4) == 0: return ROOD[2]
	return ROOD[1] if Ruis.punt(floori(a / 4.0), y / 6, 4) > 0.22 else ROOD[1].lerp(ROOD[2], 0.4)

static func _gevel(z: int) -> int: return MUUR + int((HZ + 1 - absi(z)) * 0.92)

static func hok(_p := {}) -> Array:
	var v: Array = []
	# poten en vloer
	for x in [HX0 + 1, HX1 - 2]:
		for z in [-HZ + 1, HZ - 2]: Vorm.bx(v, x, 0, z, 2, VLOER, 2, HOUT[4])
	for x in range(HX0, HX1 + 1): Vorm.bx(v, x, VLOER - 1, -HZ, 1, 1, HZ * 2 + 1, HOUT[3])
	# de lange wand (+z)
	for x in range(HX0, HX1 + 1):
		for y in range(VLOER, MUUR + 1):
			v.append({"x": x, "y": y, "z": HZ, "k": WIT[1] if y == VLOER or x in [HX0, HX1, HX1 - 1, HX0 + 1] else _rood(x, y)})
	# de puntgevel (+x)
	for z in range(-HZ, HZ + 1):
		for y in range(VLOER, _gevel(z) + 1):
			v.append({"x": HX1, "y": y, "z": z, "k": WIT[1] if y == VLOER or absi(z) >= HZ - 1 else _rood(z, y)})
	# het dak: blauwe pannen, met een witte windveer langs de punt
	for z in range(-HZ - 3, HZ + 4):
		var y := MUUR - 1 + roundi((HZ + 3 - absi(z)) * 0.92)
		for x in range(HX0 - 2, HX1 + 4):
			var rand := x >= HX1 + 3
			var k: Color = WIT[0] if rand else _pan(x, absi(z))
			v.append({"x": x, "y": y, "z": z, "k": k})
			v.append({"x": x, "y": y - 1, "z": z, "k": WIT[1] if rand else Palet.BLAUW[4]})
	Vorm.bx(v, HX0 - 2, MUUR + roundi((HZ + 3) * 0.92), -1, HX1 - HX0 + 6, 1, 3, Palet.BLAUW[4])
	# het gat van het deurtje: donker, met stro op de drempel
	for z in range(-5, 6):
		for y in range(VLOER + 1, VLOER + 14):
			if not _in_deur(z, y, 1.0): continue
			v.append({"x": HX1 + 1, "y": y, "z": z, "k": WIT[0]})
			if _in_deur(z, y, 0.0): v[-1] = {"x": HX1, "y": y, "z": z, "k": Palet.GROT[5] if y > VLOER + 3 else (Palet.GEEL[2] if Ruis.punt(z, y, 3) < 0.6 else Palet.GEEL[4])}
	# een rond raampje boven in de punt
	for z in range(-2, 3):
		for y in range(-2, 3):
			var d := Vector2(z, y).length()
			if d < 2.6: v.append({"x": HX1 + 1, "y": MUUR + 5 + y, "z": z, "k": WIT[0] if d > 1.5 else Palet.BLAUW[1]})
	# het raam in de lange wand, met luikjes en een bloembak
	for x in range(-7, 6):
		for y in range(VLOER + 3, VLOER + 12):
			var luik := x < -4 or x > 2
			var k: Color = Palet.BLAUW[3] if luik else WIT[0]
			if luik and (y - VLOER) % 2 == 0: k = Palet.BLAUW[2]
			if not luik and x in [-3, -2, 0, 1] and y > VLOER + 3 and y < VLOER + 11 and y != VLOER + 7: k = Palet.BLAUW[0] if posmod(x + y, 5) < 2 else Palet.BLAUW[1]
			v.append({"x": x, "y": y, "z": HZ + 1, "k": k})
	Vorm.bx(v, -6, VLOER + 1, HZ + 1, 11, 2, 4, HOUT[2])
	for i in 5:
		var x := -5 + i * 2
		Vorm.bx(v, x, VLOER + 3, HZ + 2, 1, 2, 2, Palet.GRAS[4])
		Vorm.bx(v, x, VLOER + 5, HZ + 2 + i % 2, 2, 2, 2, [Palet.GEEL[2], Palet.ROZE[2], WIT[0], Palet.GEEL[2], Palet.ROZE[2]][i])
	# het trapje: een plank met latjes
	for i in 34:
		var t := i / 33.0
		var x := HX1 + 1 + int(t * 17.0)
		var y := int((1.0 - t) * (VLOER - 0.01))
		for z in range(-3, 4): v.append({"x": x, "y": y, "z": z, "k": HOUT[1] if int(t * 17.0) % 3 else HOUT[3]})
		if int(t * 17.0) % 3 == 0: Vorm.bx(v, x, y + 1, -3, 1, 1, 7, HOUT[2])
	return v

static func _pan(x: int, z: int) -> Color:
	var rij := z / 3
	var a := posmod(x + (3 if rij % 2 else 0), 6)
	if z % 3 == 2: return Palet.BLAUW[3]
	if a == 0: return Palet.BLAUW[3]
	return Palet.BLAUW[2] if Ruis.punt(floori((x + (3 if rij % 2 else 0)) / 6.0), rij, 5) > 0.3 else Palet.BLAUW[2].lerp(Palet.BLAUW[1], 0.5)

static func _in_deur(z: float, y: float, ruim: float) -> bool:
	var h := y - VLOER
	if absf(z) > 3.6 + ruim or h < 1: return false
	return h <= 7 or Vector2(z, (h - 7) * 0.9).length() <= 3.9 + ruim

## Het deurtje. 0 dicht, 1 op een kier met twee oogjes erachter, 2 een snaveltje steekt naar buiten, 3 wijd open. Voetpunt: dat van het hok.
static func deurtje(p := {}) -> Art.Plaat:
	var deur := Art.bak(_deurtje(p))
	if int(p.get("beeld", 0)) != 2: return deur
	# een kuiken steekt zijn kopje om de deur
	var kl := {"a": Color("#FFF6CC"), "b": Color("#FFE9A0"), "c": Palet.GEEL[2], "r": Color("#A97648"), "o": Palet.HERFST[3], "k": OOG, "w": WIT[0], "p": Color("#F8C2A8")}
	var kop := Teken.vel(["......rr......", "....rrbbrr....", "...rbaaaabr...", "..rbaaaaaabr..", "..rbwkaawkbr..", "..rbkkaakkbr..", "..rppaooappr..", "..rbbaooaabr..", "..rcbbaaabcr..", "...rcbbbbcr...", "..rcbbbbbbcr..", "..rcbbbbbbcr.."], kl, 0, 0)
	return Lente.stapel([[kop, (HX1 + 2) * 2 - 1, HX1 - 2 * VLOER - 16], [deur, 0, 0]])

static func _deurtje(p := {}) -> Array:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var x := HX1 + 1
	if k == 0:
		for z in range(-4, 5):
			for y in range(VLOER + 1, VLOER + 12):
				if _in_deur(z, y, 0.0): v.append({"x": x, "y": y, "z": z, "k": Palet.BLAUW[3] if posmod(z, 3) == 0 else Palet.BLAUW[2]})
		for y in [VLOER + 3, VLOER + 8]: Vorm.verf(v, x, x, y, y, -4, 4, Palet.BLAUW[4])
		Vorm.bx(v, x + 1, VLOER + 5, -3, 1, 2, 1, Palet.GEEL[2])
		return v
	# open: het deurtje staat naar buiten, met de scharnieren aan de kant van de lange wand
	var ver: int = [0, 4, 6, 8][k]
	for i in range(0, ver):
		for y in range(VLOER + 1, VLOER + 12):
			if _in_deur(i * 7.2 / maxi(1, ver - 1) - 3.6, y, 0.0):
				v.append({"x": x + 1 + i, "y": y, "z": 5, "k": Palet.BLAUW[4] if y in [VLOER + 3, VLOER + 8] else (Palet.BLAUW[3] if i % 3 == 0 else Palet.BLAUW[2])})
	if k == 1:
		for z in [-3, -1]: Vorm.bx(v, x, VLOER + 6, z, 1, 2, 1, WIT[0])
	return v

## De windhaan op de punt, in goud: 0 kijkt naar rechts, 1 half weg, 2 van opzij, 3 naar links. 4: hij kraait.
static func windhaan(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl := {"g": Palet.GEEL[2], "G": Palet.GEEL[3], "d": Palet.GEEL[5], "l": Palet.GEEL[0], "r": ROOD[2], "s": Palet.STEEN[4]}
	var haan: Array = [[
			"..........rr..", ".GG......ggg..", "GggG....gglggG", "GgdgG..ggggg..", ".GgdggggggG...", "..GgggllggG...", "...GgggggG....", ".....GggG.....", "......dd......"], [
			".......rr..", ".GG...ggg..", "GgdG.gglgG.", ".GgdggggG..", "..GggllgG..", "...GgggG...", "....dd....."], [
			"..r..", ".ggg.", ".glg.", ".gGg.", ".gGg.", ".gGg.", "..g..", "..d.."], [
			"..rr..........", "..ggg......GG.", "GgglgG....GggG", "..ggggg..GgdgG", "...GggggggdgG.", "...GggllggGG..", "....GggggGG...", ".....GggG.....", "......dd......"], [
			".........r.r..", ".GG.....gggr.G", "GggG....glggG.", "GgdgG..ggggGG.", ".GgdggggggG..G", "..GgggllggG...", "...GgggggG....", ".....GggG.....", "......dd......"]][k]
	var t := Teken.vel(haan, kl)
	var b := maxi(15, t.img.get_width())
	var img := Lente.leeg(b + 2, 27)
	var m := (b + 2) / 2
	for y in range(13, 27): for x in [m, m + 1]: Lente.stip(img, x, y, Palet.STEEN[4] if x == m else Palet.STEEN[3])
	for x in range(m - 5, m + 7): Lente.stip(img, x, 17, Palet.STEEN[4])
	for q in [[m - 6, 16], [m - 6, 17], [m - 6, 18], [m + 7, 17], [m + 6, 16], [m + 6, 18]]: Lente.stip(img, q[0], q[1], Palet.STEEN[4])
	img.blend_rect(t.img, Rect2i(Vector2i.ZERO, t.img.get_size()), Vector2i(m - t.img.get_width() / 2 + 1, 13 - t.img.get_height()))
	return Art.Plaat.new(img, -m, -26)

# ------------------------------------------------------------------ de ren

## Kippengaas tussen paaltjes, `lang` voxels langs x (of langs z met "om"). Het gaas is heel dun: je kijkt erdoorheen.
static func ren(p := {}) -> Art.Plaat:
	var lang: int = p.get("lang", 40)
	var om: bool = p.get("om", false)
	const H := 15
	var v: Array = []
	for a in range(0, lang + 1, 15):
		Vorm.bx(v, a, 0, 0, 2, H + 1, 2, HOUT[3])
		Vorm.bx(v, a, H + 1, 0, 2, 1, 2, HOUT[1])
	Vorm.bx(v, 0, H - 2, 0, lang, 2, 1, HOUT[2])
	Vorm.bx(v, 0, 1, 0, lang, 1, 1, HOUT[3])
	if om: v = Vorm.draai(v)
	var hout := Art.bak(v)
	var img := Lente.leeg(hout.img.get_width(), hout.img.get_height())
	var s := -1 if om else 1
	for i in lang * 2:
		var x := i * s
		for y in range(3, (H - 2) * 2):
			var py := i / 2 - y
			if posmod(i + y * 1, 7) == 0 or posmod(i - y, 7) == 0: Lente.stip(img, x - hout.dx, py - hout.dy, Color(WIT[0], 0.72))
	return Lente.stapel([[Art.Plaat.new(img, hout.dx, hout.dy), 0, 0], [hout, 0, 0]])

# ------------------------------------------------------------------ de grote berg

const STRAAL := 17.0
const BERG := 14                  ## zo hoog is hij in het midden; daar kan Kip op zitten

static func _hoogte(x: float, z: float) -> float:
	var d := Vector2(x, z).length() / STRAAL
	if d > 1.0: return 0.0
	var h := BERG * (1.0 - pow(d, 2.7))
	return h - 1.6 * maxf(0.0, 1.0 - d * 2.3)            # een kuiltje in het midden

## Een keurige, dampende hoop mest: netjes rond geschept, met stro erin. 0 tot 3: de damp kringelt.
static func hoop(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = []
	var a: Array = [Color("#A97F5F"), Palet.AARDE[3], Color("#90694F"), Palet.AARDE[4], Color("#72534A")]
	for x in range(-18, 19):
		for z in range(-18, 19):
			var h := _hoogte(x, z) + (Ruis.punt(x >> 1, z >> 1, 3) - 0.5) * 1.3
			if h < 0.6: continue
			var top := roundi(h)
			for y in range(maxi(0, top - 4), top):
				var w := Ruis.wolk(x * 1.3 + y * 2.0, z * 1.3 - y, 5.0, 5)
				var c: Color = a[1] if w > 0.55 else (a[2] if w > 0.40 else a[3])
				# de laagjes waarin hij geschept is
				if (y + int(Ruis.vlek(x, z, 9.0, 2) * 3.0)) % 5 == 0: c = a[4]
				var r := Ruis.punt(x * 3 + z, y * 5 + z, 8)
				if r < 0.07: c = Palet.GEEL[3]
				elif r < 0.10: c = Palet.GEEL[1]
				elif r > 0.95: c = a[0]
				v.append({"x": x, "y": y, "z": z, "k": c})
	# lange strootjes die eruit steken
	for q in [[10, 9, 5, 15, 9, 8], [4, 13, 11, 7, 6, 15], [-9, 5, 11, -12, 3, 15], [13, 5, -3, 18, 8, -4], [2, 14, 2, 6, 17, 0], [-6, 13, -4, -10, 16, -3], [12, 3, 11, 16, 1, 13]]:
		Vorm.tak(v, Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]), 0.0, Palet.GEEL[2])
	var berg := Art.bak(v)
	return Lente.stapel([[berg, 0, 0], [Lente.damp(k, 4, [[-25, 34, 0.0], [-6, 46, 2.1], [22, 38, 4.0]]), 0, -BERG * 2 + 4]])

## Het nest: net zo groot, van stro en takjes gevlochten, met een zachte kuil en een paar veertjes.
static func nest(_p := {}) -> Array:
	var v: Array = []
	var g: Array = Palet.GEEL
	var rij: Array = [g[1], g[2], g[2], g[3], g[2].lerp(g[3], 0.5), g[1].lerp(g[2], 0.5)]
	for x in range(-19, 20):
		for z in range(-19, 20):
			var d := Vector2(x, z).length()
			var hoek := atan2(z, x)
			var rafel := (Ruis.punt(int(hoek * 9.0), 3, 2) - 0.5) * 1.6
			if d > 17.4 + rafel: continue
			var rond := 1.0 - pow(absf(d - 11.6) / 6.4, 2.2) if d > 11.6 else 1.0
			var h: float = (13.0 + rafel * 0.9) * pow(maxf(0.0, rond), 0.55) if d > 11.6 else lerpf(2.6, 13.0, pow(d / 11.6, 2.6))
			var top := maxi(1, roundi(h))
			for y in range(maxi(0, top - 6), top):
				# gevlochten: schuine banden die om en om over elkaar gaan
				var vl := posmod(floori(hoek * 7.0 + y * 0.55) + (y / 3), 3)
				var c: Color = rij[posmod(int(hoek * 11.0) + y * 2 + int(d), 6)]
				if d > 11.6: c = [g[2], g[3], g[1]][vl] if Ruis.punt(int(hoek * 20.0), y, 4) > 0.25 else g[4]
				elif y == top - 1:
					# de kuil: donker langs de wand, zacht en licht in het midden
					if d < 5.6: c = g[0] if Ruis.punt(x, z, 6) < 0.6 else g[1]
					elif d < 8.0: c = g[3] if vl else g[4]
					else: c = [g[4], HOUT[4], g[5]][vl]
				v.append({"x": x, "y": y, "z": z, "k": c})
	# strootjes en takjes die uitsteken, rondom
	for i in 46:
		var hoek := TAU * i / 46.0 + Ruis.punt(i, 1, 7) * 0.2
		var r := 14.0 + Ruis.punt(i, 2, 7) * 2.6
		var y := 3.0 + Ruis.punt(i, 3, 7) * 9.0
		var van := Vector3(cos(hoek) * r, y, sin(hoek) * r)
		var schuin := (Ruis.punt(i, 4, 7) - 0.5) * 1.1
		var tot := van + Vector3(cos(hoek + schuin), 0.55 * (Ruis.punt(i, 5, 7) - 0.3), sin(hoek + schuin)) * (4.0 + Ruis.punt(i, 6, 7) * 3.5)
		Vorm.tak(v, van, tot, 0.0, [g[1], g[2], g[3], HOUT[3], g[2]][i % 5])
	# drie veertjes
	for q in [[6, 12, 9, 0.5], [-10, 13, 5, 2.2], [11, 13, -5, 4.0]]:
		for j in 4: Vorm.bx(v, q[0] + int(cos(q[3]) * j), q[1] + j / 2, q[2] + int(sin(q[3]) * j), 1, 1, 2 if j in [1, 2] else 1, WIT[0] if j < 3 else WIT[1])
	return v

const STIPPEN := [[-3.5, -3.0, 1.0], [0.6, -6.6, 0.6], [2.6, -2.6, 1.0], [-0.6, 0.6, 0.6], [4.8, 1.4, 0.6], [-5.0, 2.2, 0.7], [1.6, 3.4, 1.1], [-2.6, 5.2, 0.7], [4.6, 5.0, 0.6], [-2.0, -7.4, 0.5], [5.0, -4.6, 0.5]]

## De mest wordt een nest: het stro groeit er van onderaf doorheen. Drie beeldjes, met het voetpunt van de berg.
static func wordt(p := {}) -> Art.Plaat:
	var tot: float = [0.41, 0.50, 0.60][int(p.get("beeld", 0))]
	var oud := hoop()
	var nieuw := Art.bak(nest())
	var r := Rect2i(oud.dx, oud.dy, oud.img.get_width(), oud.img.get_height()).merge(Rect2i(nieuw.dx, nieuw.dy, nieuw.img.get_width(), nieuw.img.get_height()))
	var img := Lente.leeg(r.size.x, r.size.y)
	var haal := func(pl: Art.Plaat, x: int, y: int) -> Color:
		var q := Vector2i(x - pl.dx, y - pl.dy)
		return pl.img.get_pixelv(q) if Rect2i(Vector2i.ZERO, pl.img.get_size()).has_point(q) else Color(0, 0, 0, 0)
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x):
		var laat := 0.55 * (1.0 - clampf((y + 62.0) / 92.0, 0.0, 1.0)) + 0.45 * Ruis.wolk(x * 0.6 + 100.0, y * 0.8 + 100.0, 7.0, 5)
		var c: Color = haal.call(nieuw if laat < tot else oud, x, y)
		if laat < tot and laat > tot - 0.022 and c.a > 0.0: c = Palet.GEEL[0]
		if c.a > 0.0: img.set_pixel(x - r.position.x, y - r.position.y, c)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Een ei met spikkels. 1 en 2: het wiebelt.
static func ei(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var rij := [Color("#FFFAF0"), Color("#FBEEDA"), Color("#EFDABE"), Color("#DCC2A4")]
	var vlek := [Color("#B98A6C"), Color("#A07660")]
	var schuin: float = [0.0, 0.16, -0.16][k]
	var img := Lente.leeg(21, 23)
	var m := Vector2(10.0, 12.6)
	for y in 23:
		for x in 21:
			var q := (Vector2(x, y) - Vector2(10.0, 21.0)).rotated(-schuin) + Vector2(10.0, 21.0) - m
			# een ei: boven smaller dan onder
			var half := 7.6 - maxf(0.0, -q.y) * 0.17
			var d := Vector2(q.x / half, q.y / (10.4 if q.y < 0.0 else 8.6)).length()
			if d > 1.0: continue
			if d > 0.885:
				img.set_pixel(x, y, Color("#8C6E5E"))
				continue
			var l := Vector2(q.x / 7.6 - 0.32, q.y / 9.5 + 0.34).length()
			var c: Color = rij[0] if l < 0.42 else (rij[1] if l < 0.86 else (rij[2] if l < 1.18 else rij[3]))
			for i in STIPPEN.size():
				var w: Array = STIPPEN[i]
				if Vector2(q.x - w[0], q.y - w[1]).length() <= w[2]: c = vlek[i % 2]
			img.set_pixel(x, y, c)
	return Art.Plaat.new(img, -10, -21)

# ------------------------------------------------------------------ op het erf

## Een zinken emmer vol graan, of leeg.
static func emmer(p := {}) -> Array:
	var v: Array = []
	var vol: bool = p.get("vol", true)
	var z_: Array = [Color("#DCE6EE"), Color("#C3D1DE"), Color("#A7B8CA"), Color("#8799B0"), Color("#6C7D97")]
	for y in 10:
		for x in range(-7, 8):
			for z in range(-7, 8):
				var d := Vector2(x, z).length()
				var r := 4.0 + y * 0.18
				if d > r: continue
				var wand := d > r - 1.3
				if not (wand or y == 0): continue
				v.append({"x": x, "y": y, "z": z, "k": z_[0] if y == 9 else (z_[3] if y in [2, 7] else (z_[1] if posmod(x - z, 7) < 2 else z_[2]))})
	# het hengsel, achterover
	for i in 13:
		var h := PI * i / 12.0
		Vorm.bx(v, roundi(-3.0 * sin(h)), 9 + roundi(5.0 * sin(h)), roundi(cos(h) * 5.6), 1, 1, 1, z_[4])
	if vol:
		var n := v.size()
		Vorm.ell(v, 0, 8.4, 0, 4.9, 4.2, 4.9, Palet.GEEL[2], {"e": 2.1, "ymin": 8})
		Vorm.spikkel(v, n, [Palet.GEEL[1], Palet.GEEL[3], Palet.GEEL[3], Palet.GEEL[0]], 0.62, 5)
	else:
		for q in v: if q["y"] == 0: q["k"] = z_[4]
		Vorm.bx(v, 1, 1, 0, 1, 1, 1, Palet.GEEL[2])
		Vorm.bx(v, -1, 1, 1, 1, 1, 1, Palet.GEEL[2])
	return v

## Een kuiken. 0 staat, 1 pikt, 2 fladdert, 3 piept.
static func kuiken(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var kl := {"a": Color("#FFF6CC"), "b": Color("#FFE9A0"), "c": Palet.GEEL[2], "d": Palet.GEEL[3], "r": Color("#A97648"), "o": Palet.HERFST[3], "O": Palet.HERFST[4], "k": OOG, "w": WIT[0], "p": Color("#F8C2A8"), "m": ROOD[3]}
	return [Teken.vel([
			"..........rr......", "........rrbbrr....", ".......rbaaabbr...", "......rbaaaaaabr..", "......rbaakwaakr..", "......rbaakkaakroo", "......rcbappaaproo", ".rr...rcbbbaaabr..", ".rcrrrrccbbbbbr...", ".rcbbbbbccbbbbr...", "..rcbbcccbcbbbr...", "..rccbbbccbbbbr...", "...rdcccbbbbbr....", "....rddccccdr.....", ".....rrrrrrr......", "......oo.oo.......", ".....ooOooO......."], kl, -9, -16),
		Teken.vel([
			"..................", "..................", "..................", "..................", ".rr...............", ".rcr..............", ".rbcrrrrr.........", "..rbbbbbbrr.......", "..rcbbcbbbbrrr....", "..rccbbccbbbbbrr..", "...rcccbbbbaaaabr.", "...rdccbbbaaakwabr", "....rddccbbaakkaar", ".....rrrrcbaappabo", "......oo.rrbbbbroo", ".....ooOooOrrrrOo."], kl, -9, -15),
		Teken.vel([
			"..........rr......", "........rrbbrr....", ".......rbaaabbr...", "......rbaaaaaabr..", "......rbaakwaakr..", "......rbaakkaakroo", "......rcbappaaproo", "..rrr.rcbbbaaabr..", ".rccbrrccbbbbbr...", "rcdcbbbbcbbbbrbr..", ".rrdccbbbcbbrbccr.", "..rrrdcccbbbrccr..", "...rdcccbbbbbrr...", "....rddccccdr.....", ".....rrrrrrr......", "......o..o........", "..................", "..................", ".................."], kl, -9, -20),
		Teken.vel([
			"..........rr......", "........rrbbrr....", ".......rbaaabbr...", "......rbaaaaaabr..", "......rbaakwaakr.o", "......rbaakkaakroo", "......rcbappaaprm.", ".rr...rcbbbaaabroo", ".rcrrrrccbbbbbr...", ".rcbbbbbccbbbbr...", "..rcbbcccbcbbbr...", "..rccbbbccbbbbr...", "...rdcccbbbbbr....", "....rddccccdr.....", ".....rrrrrrr......", "......oo.oo.......", ".....ooOooO......."], kl, -9, -16)][k]

## De regenton. 0 dicht, 1 het deksel wipt en er kijken twee oogjes, 2 een kuiken met het deksel als hoed, 3 het piept.
static func ton(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var v: Array = _tonvorm()
	for q in v: if q["y"] == 16 and Vector2(q["x"], q["z"]).length() < 4.9: q["k"] = Palet.GROT[5]
	var deksel: Array = []
	Vorm.cil(deksel, 0, 0, 0, 6.6, 1, HOUT[1])
	for q in deksel: if posmod(int(q["z"]), 4) == 0: q["k"] = HOUT[2]
	Vorm.bx(deksel, -1, 1, -1, 3, 1, 3, HOUT[3])
	var l := [[Art.bak(v), 0, 0]]
	var op: int = [0, -6, -25, -27][k]
	if k == 1:
		for x in [-7, 4]: l.append([Teken.vel(["ww", "kw", "ww"], {"k": OOG}, 0, 0), x, -28 + (1 if x > 0 else 0)])
	elif k > 1:
		var kl := {"a": Color("#FFF6CC"), "b": Color("#FFE9A0"), "c": Palet.GEEL[2], "r": Color("#A97648"), "o": Palet.HERFST[3], "O": Palet.HERFST[4], "k": OOG, "w": WIT[0], "p": Color("#F8C2A8"), "m": ROOD[3]}
		var kop := Teken.vel(["....rrrrrrrrrrrrr....", "..rrbbbbaaaaaaaaarr..", ".rbbbbaaaaaaaaaaaabr.", ".rbbbaaaaaaaaaaaaabr.", "rcbbbaaawkaaaaawkaabr", "rcbbbaaakkaaaaakkaabr", "rcbbbaaakkaaoaakkaabr", "rcbbppaaaaaoooaaappbr", "rccbbppaaaaoOoaaapbcr", "rccbbbbaaaaaOaaaaabcr" if k == 2 else "rccbbbbaaaaommaaaabcr", ".rccbbbbbaaaaaaaabcr." if k == 2 else ".rccbbbbbaaaooaaabcr.", ".rccbbbbbbbbbbbbbbcr.", ".rcccbbbbbbbbbbbbccr.", "..rccccbbbbbbbbcccr..", "..rcccccbbbbbbccccr..", "..rcccccbbbbbbccccr..", "..rcccccbbbbbcccccr..", "..rccccccbbbbcccccr..", "..rccccccccccccccr..."], kl, -10, -47 if k == 2 else -49)
		for y in kop.img.get_height(): for x in kop.img.get_width():             # wat achter de rand van de ton zit hoort er niet bij
			var q := Vector2(x + kop.dx, y + kop.dy + 33)
			if q.y > 0.0 and Vector2(q.x / 11.5, q.y / 6.0).length() > 1.0: kop.img.set_pixel(x, y, Color(0, 0, 0, 0))
		l.append([kop, 0, 0])
	l.append([Art.bak(deksel), 0, -34 + op])
	return Lente.stapel(l)

static func _tonvorm(_p := {}) -> Array:
	var v: Array = []
	for y in 17: Vorm.cil(v, 0, y, 0, 5.8 + sin(PI * y / 16.0) * 1.5, 1, Palet.STEEN[4] if y in [3, 13] else HOUT[2])
	for q in v: if q["k"] == HOUT[2] and posmod(int(q["x"]) - int(q["z"]), 4) == 0: q["k"] = HOUT[3]
	return v

## Een rij heel kleine pootafdrukjes, van de berg af, die midden op het erf zomaar ophoudt.
static func pootjes(_p := {}) -> Art.Plaat:
	var img := Lente.leeg(96, 60)
	var k := [Color("#8A6650"), Color("#A37C60")]
	var punten := [[86, 2], [80, 10], [71, 15], [61, 18], [51, 19], [41, 22], [33, 28], [28, 36]]
	for i in punten.size():
		for s in 2:
			var poot: Array = Lente.POOT[s]
			for y in 5: for x in 5: if poot[y][x] == "a": Lente.stip(img, punten[i][0] + x - s * 3, punten[i][1] + y + s * 6, k[0] if y > 1 else k[1])
	return Art.Plaat.new(img, -88, -4)

## Een platte drinkbak met water.
static func drinkbak(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 5.6, 2, Palet.MINT[3])
	Vorm.cil(v, 0, 2, 0, 5.8, 1, Palet.MINT[1])
	Vorm.cil(v, 0, 2, 0, 4.6, 1, Palet.WATER[2])
	for q in [[1, -2], [2, -2], [-2, 1]]: Vorm.bx(v, q[0], 2, q[1], 1, 1, 1, Palet.WATER[0])
	return v
