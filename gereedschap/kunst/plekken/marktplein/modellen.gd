# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het marktplein: de kiosk, de huizen met hun luiken, de bakker, de twee kramen, het schip aan de kade en het havenkantoor.
## Raam, deur, luik en de vorm van een gevel komen uit plekken/gracht/gevels.gd (dezelfde stad), de meeuw uit plekken/gracht/meeuw.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const G := preload("res://plekken/gracht/gevels.gd")
const Meeuw := preload("res://plekken/gracht/meeuw.gd")
const Duif := preload("res://plekken/marktplein/duif.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const WIT: Array = Palet.WITHOUT
const GROEN: Array = G.GROEN
const INKT := Color("#575B70")
const GRIJS := Color("#B9B6BE")
const ZEIL := [Color("#D9A083"), Color("#BF7D68"), Color("#A3655A"), Color("#83504F")]
const MARINE := [Color("#9DB4CF"), Color("#6F8BB0"), Color("#4E6A92"), Color("#3C5378"), Color("#2F4161")]
const ROEST := [Color("#F4D3B4"), Color("#E2A983"), Color("#C9835F"), Color("#A66650")]
const VIS := [Color("#DCE6EA"), Color("#AFC3D0"), Color("#8AA3B6"), Color("#E9B3A0")]

## Per huis: waar de ramen met luiken zitten, [x, y, breed, hoog].
const RAMEN := {"a": [[3, 27, 6, 10], [15, 27, 6, 10], [3, 9, 6, 11]], "bakker": [[4, 29, 6, 10], [18, 29, 6, 10]], "c": [[3, 27, 6, 10], [15, 27, 6, 10], [3, 9, 6, 11]]}

static func tabel() -> Dictionary:
	return {"gevel": gevel, "luiken": luiken, "planken_ervoor": planken_ervoor, "krakeling": krakeling, "kiosk": kiosk, "krantje": krantje, "kranten": kranten,
		"viskraam": viskraam, "fruitkraam": fruitkraam, "touwrij": touwrij, "schip": schip, "wimpels": wimpels, "havenkantoor": havenkantoor, "windvaan": windvaan,
		"spandoek": spandoek, "slingers": slingers, "vrijedag": vrijedag, "bankje": bankje, "duiven": duiven, "meeuwtje": meeuwtje, "emmer": emmer, "rook": rook, "bolder": bolder,
		"schaduw": func(p := {}) -> Art.Plaat: return met_schaduw(tabel()[p["van"]].call(p))}

static func _om(v: Array, p: Dictionary) -> Array: return Vorm.draai(v) if p.get("om", false) else v

## Plaatjes op elkaar, elk met een verschuiving in pixels: [[Plaat, Vector2i], ...].
static func samen(lijst: Array) -> Art.Plaat:
	var r := Rect2i()
	for q: Array in lijst:
		var vak := Rect2i(Vector2i(q[0].dx, q[0].dy) + q[1], q[0].img.get_size())
		r = vak if r.size == Vector2i.ZERO else r.merge(vak)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Array in lijst: img.blend_rect(q[0].img, Rect2i(Vector2i.ZERO, q[0].img.get_size()), Vector2i(q[0].dx, q[0].dy) + q[1] - r.position)
	return Art.Plaat.new(img, r.position.x, r.position.y)

## Het model met zijn eigen schaduw eronder, op de grond: voor iets dat het verhaal weg kan halen. `waar`: [[x, z], ...] is waar geen schaduw hoeft.
static func met_schaduw(v: Array) -> Art.Plaat:
	var pl := Art.bak(v)
	var zien := {}
	for q: Dictionary in v:
		var y: float = q["y"]
		if y < 0.0: continue
		zien[Vector2i(roundi(q["x"] - 0.14 * (y + 1.0)), roundi(q["z"] + 0.36 * (y + 1.0)))] = true
	var r := Rect2i(0, 0, 0, 0)
	for q: Vector2i in zien: r = r.expand(Vector2i((q.x - q.y) * 2, q.x + q.y))
	r = r.grow(3)
	var img := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	for q: Vector2i in zien:
		var m := Vector2i((q.x - q.y) * 2, q.x + q.y) - r.position
		for rij in 2: for x in range(-1 - rij, 1 + rij): _zet(img, m.x + x, m.y + rij, Color(0.0, 0.0, 0.45, 0.2))
	return samen([[Art.Plaat.new(img, r.position.x, r.position.y), Vector2i.ZERO], [pl, Vector2i.ZERO]])

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _lijn(img: Image, a: Vector2, b: Vector2, k: Color, zak := 0.0) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		var t := i / float(n)
		var q := a.lerp(b, t) + Vector2(0, sin(PI * t) * zak)
		_zet(img, roundi(q.x), roundi(q.y), k)

# ------------------------------------------------------------------ de huizen

## wie ("a" "bakker" "c"), breed, hoog, top, muur, dak, zaad. Voorkant op z = 0, breed langs x; met "om" kijkt hij naar +x.
static func gevel(p := {}) -> Array:
	var v: Array = []
	var wie: String = p.get("wie", "a")
	var b: int = p.get("breed", 24)
	var h: int = p.get("hoog", 42)
	var vorm: String = p.get("top", "klok")
	var muur: Array = p.get("muur", G.ROOD_STEEN)
	var dak: Array = p.get("dak", G.LEI)
	var zaad: int = p.get("zaad", 1)
	var glad: bool = p.get("glad", false)
	var nacht: bool = p.get("nacht", false)
	var c := (b - 1) / 2.0
	var tops := PackedInt32Array()
	var hoogst := h
	for x in b:
		tops.append(h + G.top(vorm, x, b))
		hoogst = maxi(hoogst, tops[x])
	var nok := maxi(hoogst - 4, h + 5)
	for z in range(-16, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var k: Color = dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2]
			Vorm.bx(v, x, h - 5 + roundi(t * (nok - h + 3)), z, 1, 3, 1, k)
		Vorm.bx(v, b - 1, 0 if z > -3 else h - 16, z, 1, h - 4 if z > -3 else 12, 1, muur[2])
	for x in b:
		for y in tops[x]:
			var rij := y / 2
			var t := Ruis.punt(floori((x + (rij % 2) * 2) / 4.0), rij, zaad)
			var k: Color = muur[1]
			if y < 4: k = Palet.STEEN[4] if (x + zaad) % 7 == 0 or y == 3 else Palet.STEEN[3]
			elif glad: k = muur[1] if Ruis.vlek(x + zaad * 40, y, 11.0, zaad) > 0.30 else muur[1].lerp(muur[2], 0.45)
			elif t < 0.13: k = muur[2]
			elif t > 0.90: k = muur[0].lerp(muur[1], 0.5)
			v.append({"x": x, "y": y, "z": 0, "k": k})
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		Vorm.bx(v, x, mini(tops[x] - 2, buur - 1), 1, 1, tops[x] - mini(tops[x] - 2, buur - 1) + 1, 1, WIT[1])
		v.append({"x": x, "y": tops[x], "z": 0, "k": WIT[0]})
	Vorm.bx(v, 0, h - 1, 1, b, 1, 1, WIT[1])
	if hoogst - h > 9 and wie != "bakker":
		for x in b: for y in range(h, hoogst):
			var d := Vector2(x - c, y - h - 4.0).length()
			if d < 2.3: Vorm.bx(v, x, y, 1, 1, 1, 1, G.glas(nacht, x, y, zaad % 2 == 0))
			elif d < 3.4: Vorm.bx(v, x, y, 1, 1, 1, 1, WIT[0])
	if p.get("schoorsteen", false):
		Vorm.bx(v, b - 8, h - 2, -11, 5, 15, 5, G.ROOD_STEEN[2])
		Vorm.bx(v, b - 9, h + 13, -12, 7, 2, 7, Palet.STEEN[2])
	for r: Array in RAMEN[wie]: G.raam(v, r[0], r[1], r[2], r[3], nacht, {"zaad": zaad + r[0], "gordijn": true})
	if wie == "bakker": _bakker(v, b, nacht)
	else: G.deur(v, 11, p.get("luik", GROEN), nacht)
	return _om(v, p)

## De bakker beneden: een deur, een grote etalage vol brood, en een gestreept doek over allebei.
static func _bakker(v: Array, b: int, nacht: bool) -> void:
	G.deur(v, 1, G.BORDEAUX, nacht)
	const X := 15
	const B := 11
	Vorm.bx(v, X - 1, 4, 1, B + 2, 18, 1, WIT[1])
	for i in B:
		for j in range(7, 21): Vorm.bx(v, X + i, j, 1, 1, 1, 1, (Color("#FFEFC9") if posmod(i - j, 9) in [0, 1] else Color("#EFD3A4")) if not nacht else (Palet.LICHT if j % 7 > 1 else Palet.LICHT_D))
	for y: int in [6, 13]: Vorm.bx(v, X, y, 1, B, 1, 2, Palet.HOUT[4])
	for q: Array in [[0, 7, 4, 3, 0], [5, 7, 3, 4, 1], [9, 7, 2, 3, 0], [0, 14, 2, 3, 1], [3, 14, 3, 2, 0], [7, 14, 4, 3, 1]]:
		var rij: Array = [Palet.HERFST[2], Palet.HERFST[3]]
		Vorm.bx(v, X + q[0], q[1], 2, q[2], q[3], 1, rij[q[4]])
		Vorm.bx(v, X + q[0], q[1] + q[3] - 1, 2, q[2], 1, 1, Palet.HERFST[1])
	Vorm.bx(v, X - 1, 4, 1, B + 2, 2, 3, WIT[0])
	for z in range(1, 9):
		var y := 27 - z * 2 / 3
		for x in range(-1, b + 1):
			var k: Color = G.BORDEAUX[2] if posmod(x + 1, 6) < 3 else WIT[0]
			Vorm.bx(v, x, y, z, 1, 1, 1, k)
			if z == 8:
				Vorm.bx(v, x, y - 2, z, 1, 2, 1, k)
				if posmod(x + 1, 3) != 2: Vorm.bx(v, x, y - 3, z, 1, 1, 1, k)
	Vorm.bx(v, 0, 26, 1, b, 2, 1, WIT[1])

## Alle luiken van de drie huizen, [open of dicht]; zelfde voetpunt als het eerste huis. `waar`: [[wie, x-verschuiving, kleur], ...].
static func luiken(p := {}) -> Array:
	var v: Array = []
	var dicht: bool = p.get("stand", "open") == "dicht"
	for q: Array in p["waar"]:
		var rij: Array = {"groen": GROEN, "marine": MARINE, "bordeaux": G.BORDEAUX}[q[2]]
		for r: Array in RAMEN[q[0]]:
			var half: int = r[2] / 2
			for kant in 2:
				var x0: int = q[1] + (r[0] - half if kant == 0 else r[0] + r[2]) if not dicht else q[1] + r[0] + kant * half
				for i in half:
					for j in r[3]:
						var k: Color = rij[2] if j % 2 else rij[3]
						if j in [0, r[3] - 1, r[3] / 2] or i == (0 if kant == 0 else half - 1): k = rij[2].lerp(rij[1], 0.35)
						Vorm.bx(v, x0 + i, r[1] + j, 2, 1, 1, 1, k)
			if dicht: Vorm.bx(v, q[1] + r[0] + half - 1, r[1] + r[3] / 2, 3, 2, 1, 1, Palet.GEEL[3])
	return _om(v, p)

## Planken voor de bakker: haastig, scheef, met spijkers. Zelfde voetpunt als het huis van de bakker.
static func planken_ervoor(p := {}) -> Array:
	var v: Array = []
	var plank := func(x0: int, y0: int, x1: int, y1: int, k: Color, z: int) -> void:
		for x in range(x0, x1 + 1):
			var y := roundi(lerpf(y0, y1, (x - x0) / float(x1 - x0)))
			for j in 3: Vorm.bx(v, x, y + j, z, 1, 1, 1, k if j < 2 or Ruis.punt(x / 3, y0, 4) > 0.3 else k.lerp(Palet.HOUT[1], 0.5))
		for x: int in [x0 + 1, x1 - 1]: Vorm.bx(v, x, roundi(lerpf(y0, y1, (x - x0) / float(x1 - x0))) + 1, z + 1, 1, 1, 1, INKT)
	plank.call(0, 5, 12, 6, Palet.HOUT[3], 2)
	plank.call(0, 11, 13, 11, Palet.HOUT[2], 2)
	plank.call(1, 17, 12, 16, Palet.HOUT[3], 2)
	plank.call(13, 5, 27, 5, Palet.HOUT[3], 4)
	plank.call(13, 10, 27, 11, Palet.HOUT[2], 4)
	plank.call(13, 16, 27, 15, Palet.HOUT[3], 4)
	plank.call(15, 5, 25, 17, Palet.HOUT[1], 5)
	return _om(v, p)

## De krakeling van de bakker, boven in de gevel aan twee haakjes. beeld 0 hangt, 1 en 2 schommelt. Voetpunt: zijn linkeronderhoek op de gevel.
static func krakeling(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var schuif: int = [0, 1, -1][k]
	var vorm := ["...ooo...ooo...", "..oOwOo.oOwOo..", ".oOO.OOoOO.OOo.", ".oO...OwO...Oo.", "oOO...OOO...OOo", "oO...OO.OO...Oo", "oOw.OO...OO.wOo", "oOOOO.....OOOOo", ".oOOO.....OOOo.", "..OOwOOOOOwOO..", "....OOOOOOO...."]
	for j in vorm.size():
		for i in 15:
			var t: String = vorm[j][i]
			if t != ".": Vorm.bx(v, i + (schuif if j > 5 else 0), 10 - j, 1, 1, 1, 1, {"o": Palet.HERFST[2], "O": Palet.HERFST[3], "w": Palet.GEEL[0]}[t])
	for x: int in [4, 10]: Vorm.bx(v, x, 11, 1, 1, 1, 1, G.IJZER[2])
	return _om(v, p)

static func bankje(_p := {}) -> Array:
	var v: Array = []
	for z: int in [1, 13]:
		Vorm.bx(v, 1, 0, z, 1, 4, 1, G.IJZER[2])
		Vorm.bx(v, 4, 0, z, 1, 4, 1, G.IJZER[2])
		Vorm.bx(v, 0, 4, z, 1, 6, 1, G.IJZER[2])
	for x: int in [1, 3, 5]: Vorm.bx(v, x, 4, 0, 1, 1, 15, Palet.HOUT[2])
	Vorm.bx(v, 2, 4, 0, 1, 1, 15, Palet.HOUT[3])
	Vorm.bx(v, 4, 4, 0, 1, 1, 15, Palet.HOUT[3])
	for y: int in [6, 8]: Vorm.bx(v, 1, y, 0, 1, 2, 15, Palet.HOUT[2] if y == 6 else Palet.HOUT[1])
	return v

# ------------------------------------------------------------------ de kiosk

## Een krant recht van voren, vier breed en vijf hoog, op het vlak x = vast of z = vast.
static func _blad(v: Array, x: int, y: int, z: int, langs_x: bool, nr: int) -> void:
	var foto: Color = [MARINE[1], G.KOPER[3], ROEST[2], MARINE[2], G.BORDEAUX[1]][nr % 5]
	var rijen: Array = [["iii.", "....", "ffgg", "ff..", "gg.g"], [".iii", "gg..", "..ff", "ggff", "...."], ["iiii", ".ff.", ".ff.", "....", "ggg."]][nr % 3]
	for i in 4:
		for j in 5: Vorm.bx(v, x + (i if langs_x else 0), y + 4 - j, z + (0 if langs_x else 3 - i), 1, 1, 1, {"i": INKT, "f": foto, "g": GRIJS, ".": WIT[0]}[rijen[j][i]])

## De kiosk. Links (naar +z) de toonbank, rechts (naar +x) het rek met kranten. stand: "vol", "leeg" of "dicht".
static func kiosk(p := {}) -> Array:
	var v: Array = []
	var stand: String = p.get("stand", "vol")
	var nacht: bool = p.get("nacht", false)
	const R := 9
	const D := 27                                                        ## hier begint het dak
	Vorm.bx(v, -R - 1, 0, -R - 1, 2 * R + 3, 1, 2 * R + 3, Palet.STEEN[2])
	for x in range(-R, R + 1):
		for z in range(-R, R + 1):
			if absi(x) < R and absi(z) < R: continue
			var links := z == R
			var u := x if links else z
			for y in range(1, D - 1):
				var k: Color = GROEN[3]
				if y < 3: k = GROEN[4]
				elif absi(u) == R: k = GROEN[2] if y % 8 else Palet.GEEL[3]
				elif y > 22: k = GROEN[2] if posmod(u, 4) or y != 24 else Palet.GEEL[2]
				elif links:
					if y == 9: k = Palet.GEEL[3]
					elif y < 9: k = GROEN[2] if absi(u) in [2, 3, 4, 5, 6] and y in [4, 5, 6, 7] else GROEN[3]
					elif absi(u) == 8: k = GROEN[2]
					elif stand == "dicht": k = [Color("#AAB2BC"), Color("#C3C9CE")][y % 2] if y > 10 else Color("#8C95A4")
					elif stand == "vol":
						k = (Color("#FFE7B0") if y > 11 else Color("#E9BE85")) if not nacht else (Palet.LICHT if y > 11 else Palet.LICHT_D)
						if y == 17: k = Palet.HOUT[3]
						elif y > 17 and posmod(u, 3) != 2: k = [MARINE[1], ROEST[1], G.KOPER[2], WIT[0], G.BORDEAUX[1]][posmod(floori(u / 3.0), 5)] if y < 22 else (Color("#FFE7B0") if not nacht else Palet.LICHT)
					else: k = Palet.GROT[5] if y != 17 else Palet.HOUT[5]
				else:
					if absi(u) == 8: k = GROEN[2]
					elif stand == "dicht":
						k = GROEN[2] if absi(u) in [2, 3, 4, 5, 6] and (y in [4, 5, 6, 7, 8] or y in range(11, 22)) else GROEN[3]
						if u == 0: k = GROEN[4]
					else: k = Palet.HOUT[5] if y % 2 else Palet.HOUT[6]
				Vorm.bx(v, x, y, z, 1, 1, 1, k)
	# de toonbank en het rek
	Vorm.bx(v, -R + 1, 9, R + 1, 2 * R - 1, 1, 3, Palet.HOUT[1] if stand != "dicht" else Palet.HOUT[2])
	for x: int in [-6, 6]: Vorm.bx(v, x, 7, R + 1, 1, 2, 2, Palet.GEEL[4])
	if stand == "dicht":
		Vorm.bx(v, R + 1, 13, -1, 1, 3, 3, Palet.GEEL[3])
		Vorm.bx(v, -2, 11, R + 1, 4, 1, 1, INKT)
	else:
		for s in 3:
			Vorm.bx(v, R + 1, 3 + s * 6, -7, 2, 1, 15, Palet.HOUT[2])
			for i in 3: if stand == "vol": _blad(v, R + 1, 4 + s * 6, -7 + i * 5, false, i * 2 + s * 3)
	if stand == "vol":
		for q: Array in [[-7, 4, 0], [5, 3, 1]]:                                # stapels op de toonbank
			for j in q[1]: Vorm.bx(v, q[0], 10 + j, R + 1, 3, 1, 3, WIT[0] if j % 2 else WIT[2])
			Vorm.bx(v, q[0], 10 + q[1], R + 1, 3, 1, 3, WIT[0])
			Vorm.bx(v, q[0], 10 + q[1], R + 1, 3, 1, 1, INKT)
			Vorm.bx(v, q[0] + 1, 10 + q[1], R + 3, 2, 1, 1, MARINE[1])
	else:
		if stand == "leeg":                                              # het laatste krantje hangt scheef aan het rek
			for q: Array in [[14, -2], [13, -1], [13, 0], [12, 1]]: Vorm.bx(v, R + 1, q[0] - 3, q[1], 1, 5, 1, WIT[0])
			for q: Array in [[15, -2], [14, -1], [14, 0]]: Vorm.bx(v, R + 1, q[0], q[1], 1, 1, 1, INKT)
			Vorm.bx(v, 2, 10, R + 2, 3, 1, 2, WIT[2])
	# de dakrand met schulpen, en daarboven een koepel van groen koper
	const S := R + 3
	for x in range(-S, S + 1):
		for z in range(-S, S + 1):
			var rand := maxi(absi(x), absi(z)) == S
			Vorm.bx(v, x, D - 1, z, 1, 1, 1, GROEN[2])
			Vorm.bx(v, x, D, z, 1, 1, 1, WIT[1] if rand else G.KOPER[2])
			if rand:
				var u := x if absi(z) == S else z
				var kl: Color = G.BORDEAUX[2] if posmod(u + 12, 6) < 3 else WIT[0]
				Vorm.bx(v, x, D - 2, z, 1, 1, 1, kl)
				if posmod(u + 12, 3) != 2: Vorm.bx(v, x, D - 3, z, 1, 1, 1, kl)
	Vorm.bx(v, -S, D - 5, S, 1, 4, 1, G.IJZER[2])                               # links aan de dakrand een haakje: daar hangt Enzo
	Vorm.bx(v, -S - 1, D - 6, S, 3, 1, 1, G.IJZER[1])
	for j in 3: Vorm.bx(v, -R - 1 + j, D + 1 + j, -R - 1 + j, 2 * R + 3 - 2 * j, 1, 2 * R + 3 - 2 * j, G.KOPER[2 if j != 1 else 3])
	for j in 9:
		var r := 7.6 * sqrt(1.0 - pow(j / 9.6, 2.0))
		for x in range(-9, 10):
			for z in range(-9, 10):
				if Vector2(x, z).length() > r + 0.15: continue
				var a := int(fposmod(rad_to_deg(Vector2(x, z).angle()), 360.0)) % 45
				Vorm.bx(v, x, D + 4 + j, z, 1, 1, 1, G.KOPER[3] if a < 7 or j == 0 else (G.KOPER[1] if x - z > 3 else G.KOPER[2]))
	Vorm.cil(v, 0, D + 13, 0, 1.6, 2, WIT[1])
	Vorm.cil(v, 0, D + 15, 0, 2.3, 1, G.KOPER[3])
	Vorm.ell(v, 0, D + 17, 0, 1.6, 1.8, 1.6, Palet.GEEL[2], {"e": 2.0})
	Vorm.bx(v, 0, D + 19, 0, 1, 3, 1, Palet.GEEL[3])
	return v

const LEZER := {"open": [".EE.......EE.", "EzeE.....EezE", "EzeeEEEEEeezE", ".EeeeeeeeeeE.", ".EewwwewwweE.", ".EewkkewkkeE.", ".EewkkewkkeE.", ".EeeeeeeeeeE.", ".EeeeeeeeeeE."],
	"knipoog": [".EE.......EE.", "EzeE.....EezE", "EzeeEEEEEeezE", ".EeeeeeeeeeE.", ".EewwweeeeeE.", ".EewkkeeeeeE.", ".EewkkekkkeE.", ".EeeeeeeeeeE.", ".EeeeeeeeeeE."]}

## Wie er achter de toonbank staat en de krant leest. beeld 0: alleen de krant, 1: twee oren erboven, 2: hij kijkt over de rand, 3: hij knipoogt, 4 en 5: twee gaatjes in de krant, met ogen erachter
## die heen en weer gaan. Voetpunt: dat van de kiosk.
static func krantje(p := {}) -> Art.Plaat:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	const Z := 11
	for i in range(-4, 4):
		for j in 5:
			var kl: Color = WIT[0]
			if i == 0: kl = WIT[2]
			elif k > 3 and j in [2, 3]: kl = WIT[0]
			elif j == 4: kl = INKT if i < -1 or i in [1, 2] else WIT[0]
			elif j in [1, 2] and i in [-3, -2]: kl = MARINE[1]
			elif j % 2 == 0 and i != -4: kl = GRIJS
			Vorm.bx(v, i, 10 + j, Z, 1, 1, 1, kl)
	var krant := Art.bak(v)
	if k == 0: return krant
	if k < 4:
		var kop: Art.Plaat = preload("res://kern/teken.gd").vel(LEZER["knipoog" if k == 3 else "open"], {"e": Color("#CFA479"), "E": Color("#8A6549"), "z": Color("#EBC5AE"), "k": INKT})
		return samen([[kop, Vector2i(-21, -12 if k == 1 else -19)], [krant, Vector2i.ZERO]])
	for i0: int in [-3, 1]:                                                # de gaatjes lopen schuin mee met de krant
		for dx in 4: for dy in 5:
			var oog := Vector2i((i0 - Z) * 2 - 2 + dx, i0 + Z - 2 * 14 + 2 + dx / 2 + dy)
			var kl := Color("#8A6549") if dy == 0 else (INKT if dy in [2, 3] and (dx < 2) == (k == 4) else Color("#FFFDF6"))
			_zet(krant.img, oog.x - krant.dx, oog.y - krant.dy, kl)
	return krant

## De stapel bij de kiosk. stand: "hoog" of "laag". Streepjes, geen letters.
static func kranten(p := {}) -> Array:
	var v: Array = []
	var bundel := func(x0: int, y0: int, z0: int, n: int) -> void:
		for y in n: Vorm.bx(v, x0, y0 + y, z0, 10, 1, 8, WIT[1] if y % 2 else WIT[2])
		for y in n:
			Vorm.bx(v, x0 + 4, y0 + y, z0 + 7, 1, 1, 1, Palet.HOUT[3])
			Vorm.bx(v, x0 + 9, y0 + y, z0 + 4, 1, 1, 1, Palet.HOUT[3])
		Vorm.bx(v, x0, y0 + n - 1, z0, 10, 1, 8, WIT[0])
		Vorm.bx(v, x0 + 1, y0 + n - 1, z0 + 1, 8, 1, 1, INKT)
		Vorm.bx(v, x0 + 1, y0 + n - 1, z0 + 3, 4, 1, 3, Palet.STEEN[3])
		for z: int in [3, 5]: Vorm.bx(v, x0 + 6, y0 + n - 1, z0 + z, 3, 1, 1, GRIJS)
	if p.get("stand", "hoog") == "hoog":
		bundel.call(-5, 0, -4, 6)
		bundel.call(-4, 6, -5, 5)
		bundel.call(-5, 11, -4, 5)
		bundel.call(5, 0, -1, 6)
		bundel.call(5, 6, -2, 3)
	else: bundel.call(-5, 0, -4, 3)
	return v

# ------------------------------------------------------------------ de kramen

static func _kraam(v: Array, a: Array, b: Array, hoog := 31) -> void:
	Vorm.bx(v, -13, 0, 0, 26, 8, 5, Palet.HOUT[3])
	for x in range(-13, 13, 5): Vorm.bx(v, x, 0, 4, 1, 8, 1, Palet.HOUT[4])
	Vorm.verf(v, -13, 12, 0, 0, 0, 5, Palet.HOUT[5])
	Vorm.bx(v, -14, 8, -2, 28, 1, 8, Palet.HOUT[2])
	for x: int in [-14, 13]:
		Vorm.bx(v, x, 0, -8, 1, hoog - 1, 1, Palet.HOUT[5])
		Vorm.bx(v, x, 9, 5, 1, hoog - 14, 1, Palet.HOUT[5])
	for z in range(-10, 9):
		var y := hoog + 2 - roundi(pow((z + 10) / 18.0, 1.5) * 7.0)
		for x in range(-16, 16):
			var k: Color = a[2] if posmod(x + 16, 8) < 4 else b[0]
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, k)
			if z == 8:
				Vorm.bx(v, x, y - 3, z, 1, 2, 1, k)
				if posmod(x + 16, 4) in [1, 2]: Vorm.bx(v, x, y - 4, z, 1, 1, 1, k)

static func _vis(v: Array, x: int, y: int, z: int, lang: int, k: Color, rug: Color) -> void:
	for i in lang:
		var b := 2 if i in range(1, lang - 2) else 1
		Vorm.bx(v, x + i, y, z, 1, 1, b, k)
		if i < lang - 2: Vorm.bx(v, x + i, y, z, 1, 1, 1, rug)
	Vorm.bx(v, x + lang - 1, y, z - 1, 1, 1, 3, rug)
	Vorm.bx(v, x + 1, y, z + 1, 1, 1, 1, INKT)

## De visser: een blauw met wit doek, een bak ijs met vis op een rij, citroenen, een weegschaal, en een tobbe mosselen voor de kraam.
static func viskraam(p := {}) -> Array:
	var v: Array = []
	_kraam(v, MARINE, WIT)
	Vorm.bx(v, -13, 9, -1, 21, 1, 7, Color("#EAF3F5"))
	Vorm.bx(v, -13, 9, 5, 21, 2, 1, WIT[1])
	for i in 24: Vorm.bx(v, -13 + Ruis.heel(i, 1, 3) % 21, 10, -1 + Ruis.heel(i, 2, 3) % 6, 1, 1, 1, [WIT[0], Color("#CFE2EA")][i % 2])
	for q: Array in [[-12, 0, 6, 1, 2], [-12, 3, 6, 1, 2], [-5, 0, 7, 3, 1], [-5, 3, 7, 0, 2], [3, 0, 4, 1, 2], [3, 3, 4, 3, 1]]: _vis(v, q[0], 10, q[1], q[2], VIS[q[3]], VIS[q[4]] if q[3] != 3 else ROEST[1])
	for q: Array in [[-6, 4], [2, 1], [2, 5]]: Vorm.bx(v, q[0], 11, q[1], 1, 1, 1, Palet.GEEL[2])
	# de weegschaal
	Vorm.bx(v, 9, 9, 1, 4, 2, 3, G.IJZER[2])
	Vorm.bx(v, 10, 11, 2, 1, 3, 1, G.IJZER[1])
	Vorm.bx(v, 9, 14, 1, 4, 1, 3, Palet.GEEL[3])
	# een bord met een vis erop
	Vorm.bx(v, -10, 1, 5, 12, 6, 1, WIT[0])
	var vis := ["....bbb...", "b.bbbbbbb.", "bbbbbbbkbb", "b.bbbbbb.."]
	for j in 4: for i in 10: if vis[j][i] != ".": Vorm.bx(v, -9 + i, 5 - j, 5, 1, 1, 1, MARINE[2] if vis[j][i] == "b" else WIT[0])
	# een sliert drooggemaakte visjes onder het doek
	for i in 5:
		Vorm.bx(v, -10 + i * 5, 21, 4, 1, 3, 1, VIS[2] if i % 2 else ROEST[1])
		Vorm.bx(v, -10 + i * 5, 20, 4, 1, 1, 2, VIS[1])
	return _om(v, p)

static func _krat(v: Array, x: int, y: int, z: int, b: int, rij: Array, zaad: int) -> void:
	Vorm.bx(v, x, y, z, b, 3, 5, Palet.HOUT[1])
	Vorm.bx(v, x, y + 1, z + 4, b, 1, 1, Palet.HOUT[3])
	for i in b - 1:
		for j in 4:
			var t := Ruis.heel(i, j, zaad) % 3
			Vorm.bx(v, x + i, y + 3, z + j, 1, 1 + int((i + j) % 2 == 0), 1, rij[t])

## Groente en fruit: kratten op een schuine rij, pompoenen ervoor, een tros uien aan de paal.
static func fruitkraam(p := {}) -> Array:
	var v: Array = []
	_kraam(v, ROEST, Palet.PLEISTER, 30)
	_krat(v, -13, 9, -1, 6, [Palet.ROOD[2], Palet.ROOD[1], Palet.ROOD[3]], 2)
	_krat(v, -6, 9, -1, 6, [Palet.WEI[2], Palet.WEI[1], Palet.LOOF[3]], 3)
	_krat(v, 1, 9, -1, 6, [Palet.HERFST[2], Palet.HERFST[1], Palet.HERFST[2]], 4)
	_krat(v, 8, 9, -1, 5, [Palet.LILA[3], Palet.LILA[4], Palet.LILA[3]], 5)
	for i in 3: Vorm.ell(v, -10 + i * 7, 11, 5, 2.3, 1.9, 1.6, [Palet.LOOF[2], Palet.WEI[1], Palet.LOOF[2]][i], {"e": 2.1, "ymin": 9})
	# pompoenen en een krat wortels op de grond
	for q: Array in [[-9, 9, 3.6], [-3, 10, 2.8]]:
		Vorm.ell(v, q[0], 2, q[1], q[2], q[2] * 0.72, q[2], Palet.HERFST[2], {"e": 2.3, "ymin": 0})
		for w in v.slice(v.size() - 90): if w["k"] == Palet.HERFST[2] and (int(w["x"]) - int(q[0]) + 20) % 3 == 0: w["k"] = Palet.HERFST[3]
		Vorm.bx(v, q[0], roundi(q[2] * 0.72) + 2, q[1], 1, 2, 1, GROEN[2])
	Vorm.bx(v, 4, 0, 7, 9, 5, 6, Palet.HOUT[1])
	for x in range(4, 13, 4): Vorm.bx(v, x, 0, 12, 1, 5, 1, Palet.HOUT[3])
	Vorm.bx(v, 4, 2, 12, 9, 1, 1, Palet.HOUT[3])
	for i in 7:
		Vorm.bx(v, 5 + i, 5, 8 + i % 3, 1, 1, 3, Palet.HERFST[2 + i % 2])
		Vorm.bx(v, 5 + i, 5 + i % 2, 7 + i % 2, 1, 2, 1, Palet.LOOF[2 + i % 2])
	for j in 5: Vorm.bx(v, 13 + j % 2, 19 - j * 2, 6, 2, 2, 1, Palet.HERFST[1] if j % 2 else ROEST[1])
	return _om(v, p)

## Vier koperen paaltjes met een rood touw: hier komt de rij te staan. Het touw hangt door.
static func touwrij(_p := {}) -> Array:
	var v: Array = []
	for x: int in [-6, 6]:
		for z: int in [-10, 10]:
			Vorm.cil(v, x, 0, z, 1.6, 1, Palet.GEEL[5])
			Vorm.bx(v, x, 1, z, 1, 6, 1, Palet.GEEL[4])
			Vorm.bx(v, x, 7, z, 1, 1, 1, Palet.GEEL[2])
		for z in range(-9, 10): Vorm.bx(v, x, 6 - roundi(sin((z + 10) / 20.0 * PI) * 3.0), z, 1, 1, 1, G.BORDEAUX[2])
	return v

static func bolder(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.3, 1, G.IJZER[3])
	Vorm.cil(v, 0, 1, 0, 1.5, 4, G.IJZER[2])
	Vorm.cil(v, 0, 5, 0, 2.4, 2, G.IJZER[1])
	for y: int in [2, 3]: Vorm.cil(v, 0, y, 0, 2.1, 1, Palet.ZAND[3 if y == 2 else 2])
	return v

## De emmer van de visser. beeld 0: water, 1 tot 3: een krab komt over de rand kijken, en knipt met zijn scharen.
static func emmer(p := {}) -> Art.Plaat:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 2.6, 7, Palet.STEEN[3], 3.6)
	Vorm.cil(v, 0, 7, 0, 3.8, 1, Palet.STEEN[2])
	Vorm.cil(v, 0, 7, 0, 2.7, 1, MARINE[2])
	var pl := Art.bak(v)
	if k == 0: return pl
	var krab: Art.Plaat = Beestjes.plaat("krab", ["", "rust", "knipA", "knipB"][k], 0)
	var img: Image = krab.img.duplicate()
	var hoog: int = [0, 1, 6, 6][k]
	for y in img.get_height():                                              # wat achter de voorste rand van de emmer zit zie je niet
		for x in img.get_width():
			var px := krab.dx + x
			var py := krab.dy + y - 9 - hoog
			if py > -12 + roundi(5.0 * sqrt(maxf(0.0, 1.0 - pow(px / 12.0, 2.0)))) - 2: img.set_pixel(x, y, Color(0, 0, 0, 0))
	return samen([[pl, Vector2i.ZERO], [Art.Plaat.new(img, krab.dx, krab.dy - 9 - hoog), Vector2i.ZERO]])

# ------------------------------------------------------------------ het schip en het havenkantoor

static func _iso(q: Vector3) -> Vector2: return Vector2((q.x - q.z) * 2.0, q.x + q.z - q.y * 2.0)

const MASTEN := [[-10, 41], [14, 46]]                  ## van het schip: waar langs de romp, en hoe hoog

## Een zeilend vrachtschip langs de kade, met zijn zeilen opgedoekt. Romp langs x, het dek een voet boven de kade. Voxels voor de romp, en het want met lijntjes erop.
static func schip(p := {}) -> Art.Plaat:
	var v: Array = []
	const L := 34
	for x in range(-L, L + 1):
		var half := 6.4 * (1.0 - pow(maxf(0.0, absf(x) - 18.0) / 18.0, 2.2) * 0.70)
		var op := roundi(pow(absf(x) / float(L), 3.0) * 4.0)
		for z in range(-8, 9):
			if absf(z) > half: continue
			var rand := absf(z) > half - 1.2 or absi(x) == L
			if not rand:
				Vorm.bx(v, x, 1 + op, z, 1, 1, 1, Palet.HOUT[2] if posmod(z, 3) else Palet.HOUT[3])
				continue
			for y in range(-6, 5 + op):
				var k: Color = MARINE[3]
				if y == 4 + op: k = Palet.HOUT[1]
				elif y == 3 + op: k = WIT[0]
				elif y == 1 + op: k = ROEST[2]
				elif Ruis.punt(x / 3, y, 5) < 0.12: k = MARINE[2]
				Vorm.bx(v, x, y, z, 1, 1, 1, k)
	# luiken op het ruim, een roef met raampjes, het stuurrad
	Vorm.bx(v, -5, 2, -3, 16, 3, 7, GROEN[3])
	for x in range(-5, 11): Vorm.bx(v, x, 5, -3, 1, 1, 7, GROEN[2] if posmod(x, 4) else GROEN[1])
	for q: Array in [[-24, 2], [-20, -2], [-17, 2]]: Vorm.cil(v, q[0], 2, q[1], 1.9, 4, ROEST[2])
	Vorm.cil(v, -28, 4, 0, 2.6, 2, Palet.ZAND[3])
	Vorm.bx(v, 18, 2, -3, 9, 5, 7, Palet.HOUT[2])
	Vorm.bx(v, 17, 7, -4, 11, 1, 9, WIT[1])
	for x: int in [20, 24]: Vorm.bx(v, x, 4, 4, 2, 2, 1, G.glas(p.get("nacht", false), 1, 1))
	for m: Array in MASTEN:
		Vorm.bx(v, m[0], 2, 0, 1, m[1], 1, Palet.HOUT[2])
		Vorm.bx(v, m[0], m[1] - 6, 0, 1, 6, 1, WIT[1])
		Vorm.bx(v, m[0], m[1] + 2, 0, 1, 1, 1, Palet.GEEL[2])
		for y in range(2, 9): Vorm.bx(v, m[0], y, 0, 2, 1, 2, Palet.HOUT[3])
		# het opgedoekte zeil: een bruine rol op de giek
		for i in 19:
			var x: int = m[0] + 2 + i
			var d := 2 if i in range(2, 13) else 1
			Vorm.bx(v, x, 11 + i / 7, 0, 1, d + 1, 2, ZEIL[1] if i % 6 else ZEIL[2])
			Vorm.bx(v, x, 10 + i / 7, 0, 1, 1, 1, Palet.HOUT[3])
	Vorm.tak(v, Vector3(-L, 5, 0), Vector3(-L - 11, 10, 0), 0.0, Palet.HOUT[3])     # de boegspriet
	var romp := Art.bak(v)
	# het want
	var img := Image.create_empty(300, 200, false, Image.FORMAT_RGBA8)
	var nul := Vector2(150, 150)
	var touw := Color("#7C6A6A")
	for m: Array in MASTEN:
		var top := Vector3(m[0], m[1] - 3, 0)
		for s: int in [-7, 7]:
			for dx: int in [-3, 1, 5]: _lijn(img, nul + _iso(top), nul + _iso(Vector3(m[0] + dx, 5, s)), touw)
			for t: float in [0.30, 0.45, 0.60, 0.75, 0.90]:                     # de weeflijnen
				var w := top.lerp(Vector3(m[0], 5, s), t)
				_lijn(img, nul + _iso(w + Vector3(-3 * t, 0, 0)), nul + _iso(w + Vector3(5 * t, 0, 0)), touw)
		_lijn(img, nul + _iso(top), nul + _iso(Vector3(m[0] + 20, 14, 0)), touw)
	_lijn(img, nul + _iso(Vector3(MASTEN[0][0], MASTEN[0][1] - 3, 0)), nul + _iso(Vector3(-L - 11, 10, 0)), touw)
	_lijn(img, nul + _iso(Vector3(MASTEN[0][0], MASTEN[0][1] - 1, 0)), nul + _iso(Vector3(MASTEN[1][0], MASTEN[1][1] - 1, 0)), touw, 5.0)
	_lijn(img, nul + _iso(Vector3(MASTEN[0][0], MASTEN[0][1] - 12, 0)), nul + _iso(Vector3(-L - 2, 8, 0)), touw)
	return samen([[Art.Plaat.new(img, -150, -150), Vector2i.ZERO], [romp, Vector2i.ZERO]])

## De lange wimpels in de toppen van het schip. beeld 0 tot 3: ze kronkelen.
static func wimpels(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(150, 110, false, Image.FORMAT_RGBA8)
	for n in 2:
		var m: Array = MASTEN[n]
		var q := Vector2(75, 100) + _iso(Vector3(m[0], m[1] + 1, 0))
		for i in 19:
			var y := q.y + 1 + sin(i * 0.55 - k * PI / 2.0 + n) * (0.4 + i * 0.13) + i * 0.16
			var half := 2.3 * (1.0 - i / 20.0)
			for d in range(-2, 3): if absf(d) <= half: _zet(img, roundi(q.x) - 2 - i, roundi(y) + d, [G.BORDEAUX[2], Palet.GEEL[3]][n] if i % 7 > 1 else WIT[0])
	return Art.Plaat.new(img, -75, -100)

const HK := 41                      ## zo hoog is de vloer van het weerkamertje boven in het havenkantoor

## Het havenkantoor: een vierkante toren van baksteen met witte banden, bovenin een kamertje van glas met een balkon eromheen, en een koperen dak. Midden onder = (0, 0, 0).
static func havenkantoor(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	const R := 9
	for x in range(-R, R + 1):
		for z in range(-R, R + 1):
			if x < R and z < R: continue
			var links := z == R
			var u := x if links else z
			for y in HK:
				var rij := y / 2
				var t := Ruis.punt(floori((u + 20 + (rij % 2) * 2) / 4.0), rij, 6)
				var k: Color = G.ROOD_STEEN[1] if t > 0.14 else G.ROOD_STEEN[2]
				if t > 0.9: k = G.ROOD_STEEN[0].lerp(G.ROOD_STEEN[1], 0.5)
				if y < 4: k = Palet.STEEN[3] if y < 3 else Palet.STEEN[2]
				elif y % 10 in [3, 4]: k = WIT[1]
				elif absi(u) == R and y / 3 % 2: k = WIT[1]
				Vorm.bx(v, x, y, z, 1, 1, 1, k)
	for kant in 2:
		var w: Array = []
		for y: int in [17, 28]: G.raam(w, -7, y, 5, 8, nacht, {"zaad": y}); G.raam(w, 3, y, 5, 8, nacht, {"zaad": y + 3})
		if kant == 0: G.deur(w, -6, MARINE, nacht)
		else: G.raam(w, -3, 7, 7, 8, nacht)
		for q in w: q["z"] = int(q["z"]) + R
		v.append_array(w if kant == 0 else Vorm.draai(w))
	# het balkon met een hekje
	Vorm.bx(v, -R - 3, HK, -R - 3, 2 * R + 7, 2, 2 * R + 7, WIT[1])
	for x in range(-R - 3, R + 4):
		for z in range(-R - 3, R + 4):
			if x < R + 3 and z < R + 3: continue
			Vorm.bx(v, x, HK + 6, z, 1, 1, 1, G.IJZER[2])
			if posmod(x if z == R + 3 else z, 3) == 0: Vorm.bx(v, x, HK + 2, z, 1, 4, 1, G.IJZER[2])
	# het kamertje: glas rondom
	const K := 7
	for x in range(-K, K + 1):
		for z in range(-K, K + 1):
			if x < K and z < K: continue
			var u := x if z == K else z
			for y in range(HK + 2, HK + 14):
				var k: Color = WIT[0] if absi(u) == K or u == 0 or y in [HK + 2, HK + 3, HK + 13] else G.glas(nacht, u, y)
				if y == HK + 4 and absi(u) != K and u != 0: k = [MARINE[2], ROEST[2], GROEN[2], ROEST[1]][posmod(u, 4)]       # een rij dikke boeken voor het raam
				Vorm.bx(v, x, y, z, 1, 1, 1, k)
	for j in 7: Vorm.bx(v, -K - 2 + j, HK + 14 + j, -K - 2 + j, 2 * K + 5 - 2 * j, 1, 2 * K + 5 - 2 * j, G.KOPER[2] if j else WIT[1])
	Vorm.bx(v, 0, HK + 21, 0, 1, 9, 1, G.IJZER[2])
	return v

## De windvaan op het havenkantoor: 0 tot 3, een kwartslag verder. Voetpunt: de top van de stang.
static func windvaan(p := {}) -> Array:
	var v: Array = []
	for i in range(-4, 5): Vorm.bx(v, i, 2, 0, 1, 1, 1, Palet.GEEL[3])
	Vorm.bx(v, 4, 1, 0, 1, 3, 1, Palet.GEEL[2])
	Vorm.bx(v, 5, 2, 0, 1, 1, 1, Palet.GEEL[2])
	Vorm.bx(v, -5, 1, 0, 2, 3, 1, G.BORDEAUX[2])
	Vorm.bx(v, 0, 0, 0, 1, 4, 1, G.IJZER[2])
	for _i in p.get("beeld", 0): v = Art.kwartslag(v)
	return v

# ------------------------------------------------------------------ plat getekend, en wat leeft

## Het spandoek tussen het huis en het havenkantoor: wit doek, leeg en rustig, met een zoom van zeegroen. Voetpunt: het midden.
static func spandoek(_p := {}) -> Art.Plaat:
	const B := 118
	const H := 40
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var zak := func(x: float) -> float: return sin(x / B * PI) * 4.0
	for y0: int in [6, 27]: _lijn(img, Vector2(0, y0 - 5), Vector2(8, y0 + 1), Color("#8A7568"))
	for y0: int in [6, 27]: _lijn(img, Vector2(B - 9, y0 + 1), Vector2(B - 1, y0 - 5), Color("#8A7568"))
	for x in range(8, B - 8):
		var z: float = zak.call(x)
		for y in 24:
			var k: Color = WIT[0]
			if x in [8, 9, B - 9, B - 10]: k = WIT[2]
			elif (x < 15 or x > B - 16) and absi(y - 12) < 9 - mini(absi(x - 8), absi(B - 9 - x)) : k = WIT[1]
			if y in [2, 21]: k = G.KOPER[3]
			elif y in [0, 23]: k = WIT[2]
			_zet(img, x, int(y + 5 + z), k)
		_zet(img, x, int(4 + z), Color("#8A7568"))
		_zet(img, x, int(29 + z), Color("#A79A96"))
	return Art.Plaat.new(img, -B / 2, -H / 2)

static func _ligstoel(v: Array, x0: int, z0: int, rij: Array) -> void:
	for z: int in [0, 9]:                                                    # het houten raam: laag voor, hoog achter
		Vorm.tak(v, Vector3(x0 + 9, 0, z0 + z), Vector3(x0 - 5, 13, z0 + z), 0.0, Palet.HOUT[3])
		Vorm.tak(v, Vector3(x0 - 3, 0, z0 + z), Vector3(x0 + 7, 7, z0 + z), 0.0, Palet.HOUT[4])
	for i in 15:                                                             # het doek hangt door
		var t := i / 14.0
		var x := lerpf(x0 + 7, x0 - 5, t)
		var y := lerpf(6.0, 13.0, t) - sin(t * PI) * 3.4
		for z in range(1, 9): Vorm.bx(v, x, y, z0 + z, 1, 1, 1, rij[2] if z in [1, 2, 5, 6] else WIT[0])

## De stad neemt een dag vrij: een parasol, twee ligstoelen, een mand met broodjes en een strandbal, midden op het plein.
static func vrijedag(_p := {}) -> Array:
	var v: Array = []
	_ligstoel(v, 2, 6, MARINE)
	_ligstoel(v, 4, -13, G.BORDEAUX)
	Vorm.cil(v, -6, 0, 1, 2.6, 2, Palet.STEEN[2])
	Vorm.bx(v, -6, 2, 1, 1, 29, 1, Palet.HOUT[2])
	for j in 7:                                                              # de parasol, met banen
		var r := 14.0 - j * 2.0
		for x in range(-15, 16): for z in range(-15, 16):
			var d := Vector2(x, z).length()
			if d > r + 0.2 or (j < 6 and d < r - 3.2): continue
			var baan := int(fposmod(rad_to_deg(Vector2(x, z).angle()), 360.0) / 45.0) % 2
			Vorm.bx(v, -6 + x, 27 + j, 1 + z, 1, 1, 1, Palet.GEEL[2] if baan else WIT[0])
	Vorm.bx(v, -6, 34, 1, 1, 2, 1, G.BORDEAUX[2])
	for x in range(-3, 4): for z in range(-2, 3): Vorm.bx(v, 14 + x, 0, 2 + z, 1, 4 if absi(x) == 3 or absi(z) == 2 else 2, 1, Palet.HOUT[2] if (x + z) % 2 else Palet.HOUT[3])      # de mand
	for q: Array in [[12, 1], [14, 2], [16, 1], [13, 3]]: Vorm.ell(v, q[0], 3.4, q[1], 1.6, 1.3, 1.5, Palet.HERFST[2], {"e": 2.1, "ymin": 3})
	for x in range(-4, 5): for y in range(0, 9): for z in range(-4, 5):       # de strandbal
		if Vector3(x, y - 4, z).length() > 4.1: continue
		Vorm.bx(v, -6 + x, y, 25 + z, 1, 1, 1, [WIT[0], G.BORDEAUX[1], WIT[0], MARINE[1]][int(fposmod(rad_to_deg(Vector2(x, z).angle()) + 20.0, 360.0) / 90.0)])
	return v

## Vlaggetjes voor als de stad iets te vieren heeft: van gevel naar kiosk naar havenkantoor. `van` en `naar` in pixels vanaf het voetpunt (de punt van de kiosk). beeld 0 en 1: ze wapperen.
const LIJNEN := [[Vector2(-154, 24), Vector2(-52, 40), 9.0], [Vector2(-36, -32), Vector2(0, -4), 8.0], [Vector2(0, -4), Vector2(46, -20), 8.0], [Vector2(52, 36), Vector2(114, 4), 7.0]]
static func slingers(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(290, 110, false, Image.FORMAT_RGBA8)
	var nul := Vector2(160, 46)
	var kleur := [G.KOPER[3], WIT[0], G.BORDEAUX[2], Palet.GEEL[2], MARINE[1]]
	var nr := 0
	for l: Array in LIJNEN:
		var lang: float = (l[1] as Vector2).distance_to(l[0])
		_lijn(img, nul + l[0], nul + l[1], Color("#8A7568"), l[2])
		var n := int(lang / 9.0)
		for i in n:
			var t := (i + 0.5) / n
			var q: Vector2 = nul + (l[0] as Vector2).lerp(l[1], t) + Vector2(0, sin(PI * t) * float(l[2]))
			var wind := 1 if (i + k) % 2 else 0
			var kl: Color = kleur[nr % 5]
			nr += 1
			for y in 7:
				var half := (7 - y) * 0.5
				for x in range(-3, 4):
					if absf(x + 0.0) > half: continue
					_zet(img, roundi(q.x) + x + (wind if y > 3 else 0), roundi(q.y) + 1 + y, kl if x > -2 else kl.darkened(0.14))
	return Art.Plaat.new(img, -int(nul.x), -int(nul.y))

static var _duif = null
## Drie duiven. beeld 0 en 1: ze pikken om de beurt; 2 en 3: ze vliegen op.
static func duiven(p := {}) -> Art.Plaat:
	if _duif == null: _duif = Duif.new()
	var k: int = p.get("beeld", 0)
	var doet: Array = [["rust", "pik", "kijk"], ["pik", "kijk", "rust"], ["vliegA", "vliegB", "vliegA"], ["vliegB", "vliegA", "vliegB"]][k]
	var hoog := [0, 0, -7, -18][k] as int
	return samen([[_duif.plaat(doet[1], 1), Vector2i(20, -6 + hoog * 2)], [_duif.plaat(doet[0], 0), Vector2i(0, 0 + hoog)], [_duif.plaat(doet[2], 3), Vector2i(22, 8 + hoog)]])

static func meeuwtje(p := {}) -> Art.Plaat:
	var pl := Meeuw.new().plaat(p.get("doet", "rust"), p.get("kijkt", 0))
	if not p.get("vis", false): return pl
	var img := Image.create_empty(13, 6, false, Image.FORMAT_RGBA8)
	var vis := ["...bbbb..b.", ".bbbbbbbbb.", "bkbwwwwwbb.", ".bbwwww..b."]
	for y in 4: for x in 11: if vis[y][x] != ".": _zet(img, x, y, {"b": VIS[2], "w": VIS[0], "k": INKT}[vis[y][x]])
	return samen([[pl, Vector2i.ZERO], [Art.Plaat.new(img, 0, 0), Vector2i(8 if p.get("kijkt", 0) < 2 else -19, -14)]])

static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(34, 40, false, Image.FORMAT_RGBA8)
	for i in 5:
		var t := (i + k / 4.0) / 5.0
		var r := 1.2 + sin(t * PI) * 3.0
		var m := Vector2(6 + t * t * 18.0 + sin(i * 2.2) * 1.2, 38 - t * 33.0)
		for y in 40: for x in 34:
			if Vector2(x - m.x, y - m.y).length() < r: _zet(img, x, y, Color(WIT[1] if x - m.x + (m.y - y) > -1.0 else WIT[2], 0.9 if t < 0.6 else 0.6))
	return Art.Plaat.new(img, -6, -39)
