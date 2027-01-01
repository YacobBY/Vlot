# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de regenbrug: de leuning, de lantaarn, de jas, het dagboek, de regen, de mist en de laatste tram.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const G := preload("res://plekken/gracht/gevels.gd")
const T := preload("res://plekken/regenbrug/texturen.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const WIT: Array = Palet.WITHOUT
## De regenjassen van de twee broers: schildpad@rood en schildpad@blauw.
const JASSEN := {"rood": [Color("#F7B09C"), Color("#E27A69"), Color("#C55C58"), Color("#9A454E"), Color("#6F3340")], "blauw": [Color("#A4CBF2"), Color("#659FDE"), Color("#417EC6"), Color("#2F60A3"), Color("#24477C")]}

static func tabel() -> Dictionary:
	return {"huis": G.huis, "leuning": leuning, "stroombreker": stroombreker, "lantaarnkop": lantaarnkop, "jas": jas, "dagboek": dagboek, "regen": regen, "mist": mist, "tram": tram, "raampje": raampje,
		"kikker": func(p := {}) -> Art.Plaat: return Beestjes.plaat("kikker", p.get("doet", "rust"), 0)}

static func _blok(z: int, y: int, zaad: int) -> Color:
	var rij := y / 4
	var k := z + (5 if rij & 1 else 0)
	if y % 4 == 3 or posmod(k, 10) == 0: return T.MUUR[4]
	var t := Ruis.punt(floori(k / 10.0), rij, zaad)
	return T.MUUR[2] if t > 0.4 else (T.MUUR[1] if t > 0.16 else T.MUUR[3])

## De stenen leuning, langs z vanaf 0, `lang` voxels. Een dik deksel van losse stenen, en om de 44 een pijler (`eerste` = de plek van de eerste).
static func leuning(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 100)
	var eerste: int = p.get("eerste", 8)
	for z in lang:
		var bij := posmod(z - eerste + 22, 44) - 22
		if absi(bij) <= 4:                                                # een pijler
			for x in range(-2, 5):
				for y in 12:
					if x in range(-1, 4) and absi(bij) < 4 and y < 11: if x < 3 and absi(bij) < 3: continue
					Vorm.bx(v, x, y, z, 1, 1, 1, _blok(z + x, y, 5) if y < 10 else (T.MUUR[0] if y == 11 else T.MUUR[1]))
			continue
		for x in 3:
			for y in 8:
				if x == 1 and y < 7: continue
				Vorm.bx(v, x, y, z, 1, 1, 1, _blok(z, y, 4))
		for x in range(-1, 4):
			for y in 2: Vorm.bx(v, x, 8 + y, z, 1, 1, 1, T.MUUR[4] if posmod(z, 13) == 0 else (T.MUUR[0] if y and Ruis.punt(z / 13, 2, 3) > 0.3 else T.MUUR[1]))
	return v

## De punt van een pijler in het water, tegen het ijs. y = 0 is de straat.
static func stroombreker(_p := {}) -> Array:
	var v: Array = []
	for y in range(-25, -8):
		for x in range(0, 6):
			for z in range(-5, 6):
				if absi(z) + x > 5: continue
				Vorm.bx(v, x, y, z, 1, 1, 1, T.MUUR[1] if y == -9 else (Palet.MOS[5] if y < -20 else (T.MUUR[4] if (y + 40) % 4 == 3 else T.MUUR[2 if (z + y) % 7 else 3])))
	return v

## De lantaarn: ijzer, met krullen en een lamp van glas die boven breder is dan onder. y = 0 is de bovenkant van zijn pijler.
static func lantaarnkop(p := {}) -> Array:
	var v: Array = []
	var aan: bool = p.get("aan", false)
	var y: Array = G.IJZER
	Vorm.cil(v, 0, 0, 0, 3.0, 2, y[2])
	Vorm.cil(v, 0, 2, 0, 2.0, 4, y[2], 1.3)
	Vorm.cil(v, 0, 6, 0, 1.0, 21, y[2])
	for h: int in [10, 22]: Vorm.cil(v, 0, h, 0, 1.7, 1, y[1])
	Vorm.bx(v, 0, 24, -5, 1, 1, 11, y[1])                                     # het dwarsstangetje voor de ladder
	for s: int in [-5, 5]: Vorm.bx(v, 0, 23, s, 1, 3, 1, y[1])
	for q: Array in [[2, 25, 0], [-2, 25, 0], [3, 26, 0], [-3, 26, 0]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, y[1])
	Vorm.bx(v, 0, 24, 1, 1, 1, 10, y[1])                                      # en een langere arm: daar kan een vleermuis aan hangen
	Vorm.bx(v, 0, 25, 10, 1, 1, 1, y[2])
	Vorm.cil(v, 0, 27, 0, 2.0, 1, y[1])
	for j in 10:                                                          # de lamp
		var r := 2 + j / 3
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				if absi(x) < r and absi(z) < r: continue
				var k: Color = (Palet.LICHT if j > 1 and j < 8 else Palet.LICHT_D) if aan else (Color("#8FA0BC") if (x + z + j) % 5 == 0 else Color("#6C7A98"))
				if absi(x) == r and absi(z) == r or j == 9: k = y[2]
				Vorm.bx(v, x, 28 + j, z, 1, 1, 1, k)
	for j in 4: Vorm.bx(v, -6 + j + int(j > 0), 38 + j, -6 + j + int(j > 0), 13 - 2 * (j + int(j > 0)), 1, 13 - 2 * (j + int(j > 0)), y[1] if j % 2 == 0 else y[2])
	Vorm.cil(v, 0, 42, 0, 1.2, 2, y[2])
	Vorm.bx(v, 0, 44, 0, 1, 2, 1, y[1])
	return v

## Het dagboek op de leuning: dicht, met een lint. beeld 1: de wind slaat hem open, 2: een bladzij staat rechtop.
static func dagboek(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	if k == 0:
		Vorm.bx(v, -2, 0, -4, 6, 1, 8, G.BORDEAUX[3])
		Vorm.bx(v, -2, 1, -4, 6, 1, 8, WIT[0])
		Vorm.bx(v, -2, 2, -4, 6, 1, 8, G.BORDEAUX[2])
		Vorm.bx(v, -2, 1, -4, 1, 1, 8, G.BORDEAUX[3])
		Vorm.bx(v, 0, 2, -2, 2, 1, 4, G.BORDEAUX[0])
		Vorm.bx(v, -2, 2, 2, 6, 1, 1, Palet.GEEL[2])                           # het elastiek
		Vorm.bx(v, 4, 1, -2, 1, 1, 1, Palet.GEEL[2])                          # het lintje
		Vorm.bx(v, 4, 0, -2, 1, 1, 1, Palet.GEEL[3])
		return v
	Vorm.bx(v, -2, 0, -8, 6, 1, 16, G.BORDEAUX[3])
	Vorm.bx(v, -2, 1, -7, 6, 1, 14, WIT[0])
	for z: int in [-6, -4, -2, 1, 3, 5]: for x in range(-1, 3): if (x + z) % 5: Vorm.bx(v, x, 1, z, 1, 1, 1, Palet.STEEN[3])
	for x in range(-2, 4): Vorm.bx(v, x, 1, 0, 1, 1, 1, WIT[3])
	if k == 2: for y in 6: Vorm.bx(v, -2, 2 + y, y / 2, 6, 1, 1, WIT[0] if y % 2 else WIT[1])
	return v

## Een raam in het huis aan de kade: 0 donker, 1 er gaat licht aan, 2 iemand kijkt naar buiten. 5 breed, 8 hoog.
static func raampje(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for i in 5:
		for j in 8:
			var kl: Color = Palet.GROT[4] if k == 0 else (Palet.LICHT if (i + j) % 5 else Palet.LICHT_D)
			if k == 0 and (i == 2 or j == 5): kl = WIT[2]
			if k > 0 and i in [0, 4]: kl = Palet.VUUR
			if k == 2 and Vector2(i - 2, (j - 3) * 0.8).length() < 1.9: kl = Palet.GROT[5]
			if k == 2 and j == 5 and i in [1, 3]: kl = Palet.GROT[5]
			Vorm.bx(v, i, j, 0, 1, 1, 1, kl)
	return v

# ------------------------------------------------------------------ plat getekend, in nachtkleuren

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

const JASBEELD := ["............aabbbbbbaa............", "..........aabbnnnnnnbbaa..........", "........bbabnnnnnnnnnnbabb........", "......bbbcaabnnnnnnnnbaacbbb......", "....bbbbbcdaaabnnnnbaaadcbbbbb....", "...bbbbbccdbaaabnnbaaabdccbbbbb...", "..cbbbbcc.dbbaaabbaaabbd.ccbbbbb..", "..cbbbcc..dbbbaaaaaabbbd..ccbbbb..", ".ccbbbc...dbbbbaaaabbbbd...cbbbbb.", ".cbbbcc...dbbbbbceebbbbd...ccbbbb.", ".cbbbc....dcbbbbceebbbcd....cbbbb.", "ccbbbc....dcbbebceebbbcd....cbbbbb", "cbbbcc....dcbbebcebbbbcd....ccbbbb", "cbbbc.....dcbbbbcebbbbcd.....cbbbb", "cbbbc.....deeeeeeeeeeeed.....cbbbb", "cbbbc.....deeeeyyyeeeeed.....cbbbb", "cbbcc.....deeeeeeeeeeeed.....ccbbb", "cbbc......dcbbbbceewwwbd......cbbb", "cbbc......dcbbebcebwgwbd......cbbb", "cbbc.....ddcbbebcebwwwbdd.....cbbb", "ebbc.....dccbbbbcebwgwbcd.....cbbe", "eeec.....dccbeeeceeeeeebd.....ceee", "cbb......dcbbbbbcebbbbbbd......bbc", ".bb.....ddcbcbbbcebbbbcbdd.....bb.", "........dccbcbebcebbbbcbcd........", "........dcbbcbebcebbbbcbcd........", ".......ddcbbcbbbcebbbbcbbdd.......", ".......dccbbcbbbcebbbbcbbcd.......", ".......dddddddddddddddddddd......."]

## Een oude regenjas, over de leuning gehangen: zijn kraag ligt op het deksel, zijn voorkant hangt naar je toe, leeg en open, met de mouwen los ernaast. Uit zijn zak steekt een briefje.
## Plat getekend (JASBEELD), scheef langs de leuning: u loopt langs de leuning naar rechts achter, t omlaag. Voetpunt: het midden van het deksel. beeld 1: de mouwen zwaaien, en er valt een druppel.
static func jas(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var JAS: Array = JASSEN[p.get("kleur", "rood")]
	const M := Vector2i(40, 34)                                              # hier ligt het voetpunt in het plaatje
	var kl := {"a": JAS[0], "b": JAS[1], "c": JAS[2], "d": JAS[3], "e": JAS[4], "n": Color("#5E4248"), "y": Palet.GEEL[1], "w": WIT[0], "g": Palet.STEEN[3]}
	var img := Image.create_empty(84, 84, false, Image.FORMAT_RGBA8)
	for d in 9:                                                           # op het deksel: zijn rug, naar achteren weg
		for u in range(9 + d / 3, 25 - d / 3):
			for e in 2: _zet(img, M.x - 11 + u - d - e, M.y + 12 - int(floor(u / 2.0)) - d / 2, JAS[2] if (u + d) % 7 == 0 else JAS[1])
	for t in JASBEELD.size():
		for u in 34:
			var c: String = JASBEELD[t][u]
			if c == ".": continue
			var zw := 0
			if k == 1 and t > 9 and (u < 7 or u > 26): zw = (t - 6) / 7 * (-1 if u < 7 else 1)
			_zet(img, M.x - 11 + u + zw, M.y + 12 - int(floor((u + zw) / 2.0)) + t, kl[c])
	if k == 1: for q: Vector2i in [Vector2i(0, 27), Vector2i(0, 28), Vector2i(20, 32), Vector2i(20, 33)]: _zet(img, M.x - 11 + q.x, M.y + 12 - q.x / 2 + q.y, Palet.WATER[1])
	var uit := Image.create_empty(84, 84, false, Image.FORMAT_RGBA8)          # de donkere rand die om alles in het spel zit
	for y in 84:
		for x in 84:
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				for q: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
					var n := Vector2i(x, y) + q
					if n.x < 0 or n.y < 0 or n.x > 83 or n.y > 83 or img.get_pixelv(n).a < 0.5: continue
					var e := img.get_pixelv(n)
					c = Color(e.r * 0.58, e.g * 0.58, e.b * 0.62)
					break
			if c.a > 0.5: uit.set_pixel(x, y, c)
	var vak := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(vak), vak.position.x - M.x, vak.position.y - M.y)

## De regen over het hele beeld: schuine strepen die vallen, en waar ze neerkomen een spatje op de stenen of een kringetje op het water. `grond`: 0 niets, 1 straat, 2 water, per pixel.
static func regen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	for i in 120:
		var ver := i % 3
		var vaart := [92, 76, 60][ver] as int
		var y0 := posmod(Ruis.heel(i, 2, 7) % 380 + k * vaart, 380) - 16
		var x0 := posmod(Ruis.heel(i, 1, 7) % 300 - int(k * vaart * 0.28), 300) - 8
		var lang: int = [13, 9, 6][ver]
		var kl: Color = [Color("#D3DCF2", 0.52), Color("#B4C1E0", 0.40), Color("#93A2C6", 0.34)][ver]
		for j in lang: _zet(img, x0 - int(j * 0.28), y0 + j, kl)
	for i in 46:                                                         # waar hij neerkomt
		var x := Ruis.heel(i, 20 + k, 9) % 262 + 4
		var y := 128 + Ruis.heel(i, 30 + k, 9) % 226
		var rand := (x - 135) / 2.0
		if y > 212 - rand and y < 290 - rand:                                # op de straat: een kroontje
			for q: Vector2i in [Vector2i(-2, -2), Vector2i(2, -2), Vector2i(0, -3), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0)]: _zet(img, x + q.x, y + q.y, Color("#DCE5FA", 0.55))
		elif y > 358 - rand or y < 182 - rand:                              # op het water: een kringetje
			for a in range(-3, 4): if a != 0: _zet(img, x + a, y + (1 if absi(a) < 3 else 0), Color("#A9B7DC", 0.42))
			for a in range(-2, 3): _zet(img, x + a, y - 1, Color("#A9B7DC", 0.26))
	return Art.Plaat.new(img, 0, 0)

## De laatste tram, heel ver weg op de kade: een geel vierkantje licht, met zijn streep op het water. beeld 0 tot 2: hij rijdt naar rechts weg, en wordt kleiner.
static func tram(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(84, 60, false, Image.FORMAT_RGBA8)
	var x0: int = [6, 32, 58][k]
	var b: int = [22, 16, 10][k]
	var hh: int = [13, 10, 7][k]
	var y0: int = 20 - hh
	for y in range(-6, hh + 4):                                              # een zweem licht eromheen
		for x in range(-7, b + 8):
			var af := maxf(maxf(-x, x - b + 1.0), maxf(-y, y - hh + 1.0))
			if af > 0.0 and af < 7.0 and ((x + y) % 2 == 0 or af < 3.0): _zet(img, x0 + x, y0 + y, Color(Palet.LICHT_D, 0.30 if af < 3.0 else 0.15))
	for y in hh:
		for x in b:
			if y == 0 and (x == 0 or x == b - 1): continue
			var kl: Color = Palet.LICHT if x % 5 else Color("#B98A52")
			if y < 2: kl = Color("#8C6A48") if y else Color("#6E5648")
			elif y >= hh - 4: kl = Palet.LICHT_D if y < hh - 1 else Color("#5A4A50")
			elif x in [0, b - 1]: kl = Palet.LICHT_D
			_zet(img, x0 + x, y0 + y, kl)
	for a: int in [3, b - 5]: _zet(img, x0 + a, y0 + hh, Color("#14182F"))      # wielen
	_zet(img, x0 + b, y0 + hh - 4, Palet.LICHT)
	for a in 3: _zet(img, x0 + b / 2 - a, y0 - 1 - a, Color("#59628A"))         # de stang naar de draad
	for y in range(0, [36, 28, 20][k], 2):                                     # op het water
		for x in range(-1, b + 1):
			if Ruis.punt((x + y) / 3, y + k * 7, 4) < 0.66 - y * 0.014: _zet(img, x0 + x + int(Ruis.punt(0, y, 2) * 3.0) - 1, 23 + y, Palet.LICHT_D if y < 12 else Palet.VUUR)
	return Art.Plaat.new(img, 0, -20)

## Mist: platte banken boven het water, half doorzichtig. `stand` 0 tot 2: ze schuiven een beetje.
static func mist(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 262, false, Image.FORMAT_RGBA8)
	for q: Array in [[16, 26, 0.50, 3], [44, 18, 0.34, 7], [74, 16, 0.26, 11], [214, 22, 0.34, 5], [240, 20, 0.44, 9]]:
		for y in range(q[0] - q[1], q[0] + q[1]):
			for x in 270:
				if q[0] < 200:
					if y > 136 - x / 2 - 6 or x > 166: continue                  # niet over de brug en de huizen heen
				elif y < 236 - (x - 135) / 2.0 + 14: continue
				var t := 1.0 - absf(y - q[0]) / float(q[1])
				var w := Ruis.vlek(x + k * 9, y * 3.4, 52.0, q[3]) * 0.66 + Ruis.vlek(x + k * 9, y * 3.0, 19.0, q[3] + 1) * 0.34
				var d := t * 0.9 + w - 0.86 - (maxf(0.0, x - 136.0) * 0.016 if q[0] < 200 else 0.0)
				if d <= 0.0: continue
				var s := (1.0 if d > 0.36 else (0.66 if d > 0.18 else 0.33)) if (x + y) % 2 or d > 0.10 else 0.0
				if s > 0.0: img.set_pixel(x, clampi(y, 0, 261), Color("#8E9BC2", snappedf(q[2] * s, 0.08)))
	return Art.Plaat.new(img, 0, 0)
