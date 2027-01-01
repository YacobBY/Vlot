# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De oude tram van Praatum, recht van voren: geel met room, een puntdakje, en twee grote ronde lampen als ogen. De ruiten zijn doorzichtig:
## wat erachter staat (tram_binnen, en Schildpad op de staplek `bestuurder`) zie je dus echt zitten. Alles in beeldpixels.
##   Tram.voor(mooi, k)   mooi = opgepoetst, met brandende lampen; anders dof, met spinrag. k 0: gewoon; 1: er gloeit iets in een lamp (oud), de bel klingelt (mooi)
##   Tram.binnen(licht)   het balkon en de bankjes erachter
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://plekken/torentrap/doek.gd")
const Schuur := preload("schuur.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")
const BUIK := 59.0

static func _snij(img: Image) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## De onderkant van het dak: steil bij de punt, dan uitlopend.
static func dak(x: float) -> float: return 62.0 + 44.0 * pow(minf(1.0, absf(x - 135.0) / 74.0), 0.82)

static func _ruit(x: float, y: float, groei := 0.0) -> int:
	for i in 3:
		var r: Rect2i = M.RAAM[i]
		var str_ := r.size.x / 2.0
		var m := r.position.x + str_
		var boog := 7.0 if i == 1 else 6.0
		var top := r.position.y + boog * (1.0 - sqrt(maxf(0.0, 1.0 - pow((x - m) / (str_ + 0.5), 2.0))))
		if absf(x - m) < str_ + groei and y > top - groei and y < r.end.y + groei: return i
	return -1

static func voor(mooi: bool, k: int) -> Art.Plaat:
	var d := Doek.new()
	var geel: Array = R.GEELLAK if mooi else R.DOFGEEL
	var room: Array = R.ROOM if mooi else R.DOFROOM
	var glim := -0.5 if mooi else 0.3
	var rond := func(x: float) -> float:                                   # de neus is een beetje bol
		var n := (x - 135.0) / BUIK
		return 1.3 * smoothstep(0.62, 1.0, -n) + 0.5 * smoothstep(0.84, 1.0, n) - (0.9 * exp(-pow((n - 0.52) / 0.10, 2.0)) if mooi else 0.3 * exp(-pow((n - 0.52) / 0.12, 2.0)))
	# wielen en opstapjes, half onder de bak
	for wx: float in [103.0, 167.0]:
		d.vorm(Rect2i(int(wx) - 16, 272, 33, 31), R.IJZER, func(x: int, y: int) -> bool: return Vector2(x + 0.5 - wx, y + 0.5 - 288.0).length() < 14.0,
			func(x: int, y: int) -> float:
				var l := Vector2(x + 0.5 - wx, y + 0.5 - 288.0).length()
				return (-0.4 if l > 11.6 else (3.4 if l > 10.2 else 1.4)) + glim)
	for kant: int in [-1, 1]:
		for q: Array in [[262, 14], [274, 12]]:
			var x0: int = 135 + kant * 59 - (q[1] if kant < 0 else 0)
			d.blok(x0, q[0], x0 + q[1], q[0] + 5, R.HOUT, func(_x: int, y: int) -> float: return [0.0, 0.8, 1.6, 2.4, 4.4][y - int(q[0])])
		d.blok(135 + kant * 64 - 1, 267, 135 + kant * 64 + 1, 274, R.IJZER, 2.0)
	# de bak
	for y in range(108, 287):
		for x in range(76, 195):
			var hoek := 0 if y < 280 else (y - 280) / 2
			if x < 76 + hoek or x >= 195 - hoek: continue
			var ruit := _ruit(x + 0.5, y + 0.5)
			if ruit >= 0: continue
			var t: float = rond.call(x + 0.5) + glim
			var rij: Array = room
			if y >= 198: rij = geel
			elif y >= 191:
				rij = R.PETROL
				t += [0.2, 1.2, 1.6, 1.6, 1.8, 2.2, 3.4][y - 191]
			elif _ruit(x + 0.5, y + 0.5, 2.0) >= 0: t += 2.0 if _ruit(x + 0.5, y - 1.0) < 0 and _ruit(x + 2.5, y + 0.5) >= 0 else 1.1
			elif _ruit(x + 0.5, y + 0.5, 3.0) >= 0: t -= 0.5
			if y >= 198:
				var ax := absf(x + 0.5 - 135.0)
				if y == 198: t -= 0.9
				if absf(ax - 52.0) < 1.0 and y > 205 and y < 270 or ax < 52.0 and (absf(y - 205.5) < 1.0 or absf(y - 269.5) < 1.0):      # een biesje
					rij = room if mooi else R.DOFROOM
					t += 0.2
				if y > 276: t += 1.1
			if x == 76 + hoek or y == 286: t += 2.2
			if not mooi:
				if y >= 198 and Ruis.wolk(x * 1.0, y * 1.0, 17.0, 6) > 0.71:                        # hier is de lak eraf
					rij = R.HOUT
					t += 1.5
				elif Ruis.punt(x, y, 9) > 0.985: t += 0.9
			d.zet(x, y, rij, t)
	# het puntdak: eerst de gevel eronder, dan de rand
	for x in range(60, 211):
		var y0 := dak(x + 0.5)
		for y in range(int(y0), 116):
			var in_y := y - y0
			if in_y >= 9.0:
				if absf(x + 0.5 - 135.0) < 66.0 and y < 112 + (2 if x % 8 < 4 else 0): d.zet(x, y, room, rond.call(x) * 0.6 + glim + (1.4 if in_y < 12.0 else 0.5) + (1.6 if y >= 110 else 0.0))
			else:
				var t := (0.3 if x >= 135 else 1.5) + (-1.2 if in_y < 1.6 else (2.8 if in_y > 7.4 else (1.0 if in_y > 5.4 else 0.0)))
				if not mooi and in_y < 3.0 and Ruis.punt(x / 2, 1, 4) < 0.5: d.zet(x, y, R.KEI, 0.6)          # een laag stof
				else: d.zet(x, y, R.DAK, t + glim)
	d.vorm(Rect2i(129, 50, 13, 15), R.BRONS, func(x: int, y: int) -> bool: return Vector2(x + 0.5 - 135.0, y + 0.5 - 56.0).length() < 4.2 or absf(x + 0.5 - 135.0) < 1.6 and y < 66, 1.6 + glim)
	# het lege bord boven het raam: daar zet het spel een bestemming op
	for y in range(112, 127):
		for x in range(101, 170):
			var rand := x < 103 or x >= 168 or y < 114 or y >= 125
			d.zet(x, y, R.BRONS if rand else R.ROOM, (1.6 if y < 114 or x >= 168 else 3.0) + glim if rand else (-1.3 if mooi else 1.4))
	# de bel in de punt van het dak
	var bel := Vector2(135 + (2 if mooi and k == 1 else 0), 95)
	d.vorm(Rect2i(124, 84, 23, 24), R.BRONS, func(x: int, y: int) -> bool:
		var q := Vector2(x + 0.5, y + 0.5) - bel
		return q.length() < 6.6 and q.y < 3.0 or absf(q.x) < 8.0 and q.y >= 3.0 and q.y < 5.0 or q.distance_to(Vector2(0, 6.4)) < 2.0,
		func(x: int, y: int) -> float: return 1.8 + glim - (x + 0.5 - bel.x) * 0.24, 2.0)
	# koperen leuningen en het ronde nummerplaatje (leeg)
	for kant: int in [-1, 1]:
		for y in range(204, 262): for i in 2: d.zet(135 + kant * 56 + i - 1, y, R.BRONS, (1.0 if i else 2.8) + glim)
		for y0: int in [203, 261]: d.blok(135 + kant * 56 - 2, y0, 135 + kant * 56 + 2, y0 + 3, R.BRONS, 2.0 + glim)
	d.vorm(Rect2i(122, 208, 27, 18), R.BRONS, func(x: int, y: int) -> bool: return Vector2((x + 0.5 - 135.0) / 11.6, (y + 0.5 - 216.5) / 7.6).length() < 1.0, 1.6 + glim)
	d.vorm(Rect2i(122, 208, 27, 18), R.ROOM, func(x: int, y: int) -> bool: return Vector2((x + 0.5 - 135.0) / 9.4, (y + 0.5 - 216.5) / 5.6).length() < 1.0, -0.6 if mooi else 1.6, 0.8)
	# de bumper: een glimlach van staal, met daaronder het houten baanrek
	for x in range(118, 153):
		if (x - 118) % 6 < 4: for y in range(281, 298): d.zet(x, y, R.HOUT, (0.9 if (x - 118) % 6 == 3 else (3.0 if (x - 118) % 6 == 0 else 1.6)) + (1.6 if y > 295 else 0.0) + glim)
	for x in range(116, 155): for i in 3: d.zet(x, 288 + i, R.IJZER, [0.8, 1.8, 3.4][i])
	for x in range(80, 191):
		var n := (x + 0.5 - 135.0) / 55.0
		var y0 := 277.0 - 9.0 * n * n
		for i in 7: d.zet(x, int(y0) + i, R.IJZER, [0.0, 0.2, 1.0, 1.6, 2.0, 2.8, 4.4][i] + glim + 0.9 * smoothstep(0.5, 1.0, -n))
	for i in 2:
		var c: Vector2 = M.OGEN[i]
		_lamp(d, c, mooi, glim, k == 1 and i == 1)
	if not mooi: _spinrag(d)
	var img := d.klaar(func(x: int, y: int) -> float: return minf(4.4, Schuur.licht(x, y) * 0.86) - 0.9)
	_glas(img, mooi)
	_schaduw(img)
	if mooi: for c: Vector2 in M.OGEN: _gloed(img, c, 1.0 if k == 0 else 1.25)
	elif k == 1: _gloed(img, M.OGEN[1], 0.34)
	return _snij(img)

## De schaduw onder de tram gaat met de tram mee: rijdt hij weg, dan blijft er geen vlek achter.
static func _schaduw(img: Image) -> void:
	for y in range(284, 312):
		for x in range(40, 212):
			var p := Vector2((x - 126.0) / 82.0, (y - 297.0) / 12.5).length()
			var a := 0.50 if p < 0.78 else (0.34 if p < 0.92 else (0.18 if p < 1.06 else 0.0))
			if a > 0.0 and img.get_pixel(x, y).a < 0.5: img.set_pixel(x, y, Color(Color("#1C1A33"), a))

## Een lamp: een ring van koper met bol glas. Bij de oude tram hangt er een laag stof over de bovenkant, als een ooglid.
static func _lamp(d: Doek, c: Vector2, mooi: bool, glim: float, gloeit: bool) -> void:
	for y in range(int(c.y) - 18, int(c.y) + 19):
		for x in range(int(c.x) - 18, int(c.x) + 19):
			var q := Vector2(x + 0.5, y + 0.5) - c
			var l := q.length()
			if l > 16.6: continue
			var zon := q.normalized().dot(Vector2(0.68, -0.73))
			if l > 15.6: d.zet(x, y, R.BRONS, 5.4)
			elif l > 12.0: d.zet(x, y, R.BRONS, 1.9 + glim * 1.4 - zon * 1.5 + (0.9 if l < 13.0 else 0.0))
			elif l > 11.0: d.zet(x, y, R.BRONS, 5.0)
			elif mooi:
				var w := (q - Vector2(2.0, -2.0)).length()
				d.kleur(x, y, Color("#FFFDEB") if w < 4.6 else (Color("#FFF3BE") if w < 8.0 else (Color("#FFE08A") if w < 10.6 else Color("#F6C25E"))))
			else:
				var ooglid := q.y < -1.5 + 0.06 * q.x * q.x * 0.3 + sin(x * 0.9) * 0.6
				if ooglid: d.zet(x, y, R.DOFROOM, 1.7 - zon * 0.5 + (1.3 if q.y > -3.4 else 0.0))
				elif gloeit and q.length() < 6.0: d.kleur(x, y, Color("#FFD98A") if q.length() < 3.4 else Color("#E3A65C"))
				else: d.zet(x, y, R.KEI, 2.6 - zon * 0.9 - (1.8 if Vector2(q.x - 4.5, q.y - 3.0).length() < 2.0 else 0.0) + l * 0.07)

static func _web(d: Doek, hoek: Vector2, van: float, tot: float, maat: float) -> void:
	var zet := func(p: Vector2): if d.vol(int(p.x), int(p.y)) or _ruit(p.x, p.y) >= 0: d.zet(int(p.x), int(p.y), R.ROOM, 2.0)
	for i in 5:
		var a := hoek + Vector2.from_angle(lerpf(van, tot, i / 4.0)) * maat
		for j in int(maat): zet.call(hoek.lerp(a, j / maat))
	for r: float in [0.36, 0.62, 0.90]:
		for i in 4:
			var a := hoek + Vector2.from_angle(lerpf(van, tot, i / 4.0)) * maat * r
			var c := hoek + Vector2.from_angle(lerpf(van, tot, (i + 1) / 4.0)) * maat * r
			for j in 16: zet.call(a.lerp(c, j / 16.0).lerp(hoek, 0.13 * sin(PI * j / 16.0)))

static func _spinrag(d: Doek) -> void:
	_web(d, Vector2(77, 199), 0.05, 1.5, 25.0)
	_web(d, Vector2(187, 133), 1.62, 3.1, 20.0)
	_web(d, Vector2(84, 186), -1.5, -0.1, 15.0)
	for q: Array in [[150, 245, 146, 262], [122, 242, 118, 258]]:          # losse draden, met een blaadje eraan
		for j in 16: d.zet(roundi(lerpf(q[0], q[2], j / 16.0) + sin(j * 0.5)), roundi(lerpf(q[1], q[3], j / 16.0)), R.ROOM, 2.4)
	for q: Array in [[116, 258], [117, 259], [118, 259], [117, 260], [119, 258], [118, 258]]: d.zet(q[0], q[1], R.BRONS, 2.4)
	# een nestje op het dak: hier is al lang niet gereden
	for y in range(70, 90):
		for x in range(160, 188):
			var q := Vector2((x + 0.5 - 174.0) / 11.0, (y + 0.5 - 81.0) / 5.4)
			if q.length() > 1.0 or q.y < -0.25 - 0.12 * sin(x * 1.3): continue
			d.zet(x, y, R.TOUW, 2.4 + (1.4 if (x * 2 + y * 3) % 5 == 0 else 0.0) - (0.9 if (x + y * 2) % 7 == 0 else 0.0) + (1.5 if q.y > 0.6 else 0.0))
	for q: Array in [[163, 78, 156, 74], [184, 78, 191, 75], [168, 76, 164, 71]]: for j in 7: d.zet(roundi(lerpf(q[0], q[2], j / 7.0)), roundi(lerpf(q[1], q[3], j / 7.0)), R.TOUW, 2.0)

## De ruiten: bijna doorzichtig, met een schuine veeg licht; op de oude tram ligt er stof op en zit er een barst in.
static func _glas(img: Image, mooi: bool) -> void:
	for y in range(128, 188):
		for x in range(80, 192):
			var i := _ruit(x + 0.5, y + 0.5)
			if i < 0 or img.get_pixel(x, y).a > 0.5: continue
			var r: Rect2i = M.RAAM[i]
			var u := (x - r.position.x) + (y - r.position.y) * 0.55
			var veeg := fposmod(u, 46.0) > 30.0 and fposmod(u, 46.0) < 36.0 or fposmod(u, 46.0) > 39.0 and fposmod(u, 46.0) < 41.0
			var a := 0.30 if veeg else 0.07
			if not mooi and (y > r.end.y - 6 + int(2.0 * sin(x * 0.5)) or Ruis.vlek(x * 1.0, y * 1.0, 9.0, 4) > 0.72): a = 0.34
			img.set_pixel(x, y, Color(Color("#E9ECF8") if mooi else Color("#B9B3C4"), a))
	if not mooi:
		for q: Array in [[88, 140, 93, 150], [93, 150, 91, 158], [93, 150, 100, 155], [88, 140, 86, 133]]:
			for j in 12:
				var p := Vector2(q[0], q[1]).lerp(Vector2(q[2], q[3]), j / 12.0)
				img.set_pixelv(Vector2i(p), Color(Color("#F3F3FA"), 0.75))

## Het licht van een brandende lamp: een zachte ring eromheen, en een plas op de vloer.
static func _gloed(img: Image, c: Vector2, sterk: float) -> void:
	var warm := Color("#FFE3A0")
	for y in range(maxi(0, int(c.y) - 62), 360):
		for x in range(maxi(0, int(c.x) - 76), mini(270, int(c.x) + 77)):
			var l := Vector2(x + 0.5 - c.x, y + 0.5 - c.y).length()
			var a := 0.0
			if l > 12.0 and l < 54.0: a = 0.60 * pow(1.0 - (l - 12.0) / 42.0, 1.4)
			var plas := Vector2((x + 0.5 - (135.0 + (c.x - 135.0) * 1.7)) / 50.0, (y + 0.5 - 330.0) / 22.0).length()
			var k := warm
			if plas < 1.0 and y > 300 and 0.46 * (1.0 - plas * plas) > a:
				a = 0.46 * (1.0 - plas * plas)
				k = Color("#FFC08A")                                          # op paarse keien geeft geel licht groen; dit niet
			a = ceilf(a * sterk * 7.0 + (0.5 if (x + y) % 2 else 0.0) - 0.5) / 7.0
			if a <= 0.0: continue
			var oud := img.get_pixel(x, y)
			if oud.a > 0.9: img.set_pixel(x, y, oud.lerp(k, a * 0.8))
			else: img.set_pixel(x, y, Color(k, minf(0.9, oud.a + a * (1.0 - oud.a))))

## Het balkon en wat erachter is: twee bankjes, lussen aan een stang, en een raampje achterin.
static func binnen(aan: bool) -> Art.Plaat:
	var d := Doek.new()
	for y in range(127, 191):
		for x in range(80, 191):
			var n := absf(x + 0.5 - 135.0)
			var wand := n > 34.0
			var t := 2.6 + (0.9 if wand else 0.0) + (1.8 if int(n) % 12 == 10 else 0.0)
			if y < 136: t += 1.0
			d.zet(x, y, R.HOUT, t)
			if not wand and n < 15.0 and y > 142 and y < 168: d.zet(x, y, R.PETROL if n > 13.0 or y < 144 or y > 165 else R.KEI, 1.6 if n > 13.0 or y < 144 or y > 165 else 3.0 + (0.8 if int(n) == 0 else 0.0))
			if y > 170 and n > 20.0: d.zet(x, y, R.DAK, 1.6 + (1.5 if y == 171 else 0.0) + (1.2 if int(n) % 9 == 0 else 0.0))       # de bankjes
	for x in range(84, 187): for i in 2: d.zet(x, 139 + i, R.BRONS, 2.0 + i * 1.6)
	for x0: int in [92, 104, 166, 178, 122, 148]:
		for y in range(141, 148): d.zet(x0, y, R.HOUT, 1.0)
		for q: Array in [[-2, 148], [-2, 149], [-2, 150], [-1, 151], [0, 152], [1, 151], [2, 150], [2, 149], [2, 148], [-1, 147], [0, 147], [1, 147]]: d.zet(x0 + q[0], q[1], R.BRONS, 0.8)
	return _snij(d.klaar(func(x: int, y: int) -> float: return (4.0 + absf(x - 135.0) / 60.0) if not aan else 0.8 + Vector2(x - 135.0, y - 132.0).length() / 46.0))
