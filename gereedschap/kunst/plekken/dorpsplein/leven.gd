# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kleine leven op het winterplein: de sneeuwpop met iemand erin, het raam van de buren, de slee, de sneeuw die van het dak glijdt, en de rook. `beeld` kiest het beeldje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Plaatwerk := preload("res://plekken/dashuis/plaatwerk.gd")
const Penseel := preload("res://tas/penseel.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const S: Array = Palet.SNEEUW

static func tabel() -> Dictionary:
	return {"sneeuwpop": sneeuwpop, "slee": slee, "dakplof": dakplof, "roodborst": roodborst, "rook": rook}

static func _rand(img: Image) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0: continue
			for q in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
				var a: int = x + q[0]
				var b: int = y + q[1]
				if a < 0 or b < 0 or a >= img.get_width() or b >= img.get_height() or img.get_pixel(a, b).a == 0.0: continue
				var c := img.get_pixel(a, b)
				uit.set_pixel(x, y, Color(c.r * Art.P_OMLIJN, c.g * Art.P_OMLIJN, c.b * Art.P_OMLIJN))
				break
	return uit

## Een sneeuwpop met een vergiet op zijn hoofd. 0 staat, 1 zijn hoofd wipt op, 2 er zit een muis in, 3 ze zwaait.
static func sneeuwpop(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var op: int = [0, 8, 27, 29][k]
	var t := Penseel.new(50, 64)
	t.ov(25, 62, 17, 3.0, [S[3], S[3], S[4]], {"toon": 1, "glad": true})
	t.ov(25, 49, 15.5, 13.5, S, {"bol": true, "toon": 1})
	for q in [[[15, 33], [6, 24]], [[9, 27], [9, 22]], [[8, 26], [3, 27]], [[35, 33], [44, 25]], [[41, 28], [41, 22]], [[42, 27], [47, 29]]]: t.st(q, 1.9, HOUT, {"toon": 5})
	t.ov(25, 32, 11.0, 10.0, S, {"bol": true, "toon": 1})
	for y in [30, 36, 45, 52]: t.ov(27, y, 1.7, 1.7, [OOG], {"toon": 0, "lijn": false, "glad": true})
	var l: Array = [[Art.Plaat.new(t.klaar(), -25, -61), 0, 0]]
	if k >= 2: l.append([Plaatwerk.muis(2 if k == 2 else 1), 0 if k == 2 else -1, -36 if k == 2 else -32])
	var h := Penseel.new(50, 44)
	h.ov(25, 24, 9.0, 8.4, S, {"bol": true, "toon": 1})
	h.st([[16, 31], [25, 34], [34, 31]], 4.6, Palet.ROOD, {"toon": 2})
	h.vh([[30, 32], [35, 31], [37, 42], [31, 43]], Palet.ROOD, {"toon": 2})
	for q in [[19, 32], [20, 33], [25, 33], [26, 34], [31, 31], [32, 32]]: h.stip([q, [q[0], q[1] + 1]], Palet.GEEL[1])
	h.st([[31, 38], [36, 37]], 1.6, Palet.GEEL, {"toon": 1, "lijn": false, "glad": true})
	for x in [21, 30]: h.ov(x, 22, 1.5, 1.9, [OOG], {"toon": 0, "lijn": false, "glad": true})
	h.vh([[25, 23.5], [26, 27.5], [37, 27]], Palet.HERFST, {"toon": 2})
	h.ov(21, 27.5, 1.6, 1.0, [Color("#F3B9BE")], {"toon": 0, "lijn": false, "glad": true})
	h.vh([[14, 16], [16, 9], [21, 5], [29, 5], [34, 9], [36, 16]], Palet.STEEN, {"toon": 2})            # het vergiet
	h.bk(12, 15, 38, 18, Palet.STEEN, {"toon": 1, "rond": 1.4})
	for q in [[18, 12], [22, 12], [26, 12], [30, 12], [33, 13], [20, 9], [24, 8], [28, 9], [31, 10]]: h.stip([q], Palet.STEEN[5])
	for x in [9, 38]: h.ring(x + 1.5, 17, 2.8, 2.2, 1.2, Palet.STEEN, {"toon": 4})
	l.append([Art.Plaat.new(h.klaar(), -25, -62), 0, -op])
	return Plaatwerk.stapel(l)

## De rode slee. 0 leeg, 1 en 2 een mol glijdt erop langs, 3 hij valt eraf in de sneeuw.
static func slee(p := {}):
	var k := int(p.get("beeld", 0))
	var v: Array = Art.model("slee", {})
	for x in range(-10, 9): for z in range(-5, 6): if Ruis.vlek(x + 20, z, 5.0, 4) > 0.56: v.append({"x": x, "y": 6, "z": z, "k": S[0]})
	if k == 0: return v
	if k == 3: return Plaatwerk.stapel([[Art.bak(v), 14, 7], [Plaatwerk.mol(), -14, 4], [_hoopje(), -14, 8]])
	return Plaatwerk.stapel([[Art.bak(v), 0, 0], [Plaatwerk.mol(), -2 + k * 2, -12 - k]])

static func _hoopje() -> Art.Plaat:
	return Teken.vel(["....www....ww..", "..wwwwwwwwwwwww", ".wwwwwwwwwwwwws", "wwwwwwwwwwwwsss", ".ssssssssssss.."], {"w": S[0], "s": S[3]})

## Een pak sneeuw dat van het dak glijdt. 0 niets, 1 een streep, 2 het valt, 3 plof, 4 er steken twee oogjes uit.
static func dakplof(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(56, 84, false, Image.FORMAT_RGBA8)
	if k == 0:
		img.set_pixel(28, 83, Color(1, 1, 1, 0.004))
		return Art.Plaat.new(img, -28, -80)
	var blob := func(cx: float, cy: float, rx: float, ry: float) -> void:
		for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
			for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
				if x < 0 or y < 0 or x >= 56 or y >= 84: continue
				var d := Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry)
				if d.length() + (Ruis.punt(x >> 1, y >> 1, 6) - 0.5) * 0.18 < 1.0: img.set_pixel(x, y, S[0] if d.x - d.y > -0.5 else S[2])
	match k:
		1: for q in [[18, 10], [26, 8], [35, 11]]: blob.call(q[0], q[1], 7.0, 5.0)
		2:
			for q in [[20, 40], [28, 36], [36, 42], [28, 46]]: blob.call(q[0], q[1], 7.0, 6.0)
			for q in [[14, 26], [42, 24], [30, 20], [22, 58], [38, 60]]: blob.call(q[0], q[1], 2.0, 2.0)
		_:
			blob.call(28, 74, 18.0, 8.0)
			blob.call(26, 68, 10.0, 7.0)
			if k == 3: for q in [[6, 62], [50, 60], [12, 52], [44, 50], [28, 50]]: blob.call(q[0], q[1], 2.2, 2.2)
	img = _rand(img)
	if k == 4: for q in [[23, 69], [31, 69]]: for d in [[0, 0], [1, 0], [0, 1], [1, 1], [0, 2], [1, 2]]: img.set_pixel(int(q[0]) + int(d[0]), int(q[1]) + int(d[1]), OOG)
	return Art.Plaat.new(img, -28, -80)

## Het roodborstje van de weg (uit plekken/weg/leven.gd van Los), op de lantaarn. 0 zit, 1 zingt, 2 en 3 vliegt even op.
static func roodborst(p := {}) -> Art.Plaat: return load("res://plekken/dorpstuin/modellen.gd").vogeltje(p)

## Rook uit een schoorsteen, recht omhoog. 4 beeldjes.
static func rook(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var img := Image.create_empty(30, 52, false, Image.FORMAT_RGBA8)
	for stap in range(3, -1, -1):
		var t := (stap + k / 4.0) / 4.0
		var m := Vector2(12.0 + 7.0 * t + 1.6 * sin(t * 8.0), 47.0 - t * 40.0)
		var r := 2.2 + 5.0 * sin(minf(1.0, t * 1.5) * PI * 0.5) * (1.0 - 0.4 * maxf(0.0, t - 0.6) / 0.4)
		for y in range(int(m.y - r) - 1, int(m.y + r) + 2):
			for x in range(int(m.x - r) - 1, int(m.x + r) + 2):
				if x < 0 or y < 0 or x >= 30 or y >= 52: continue
				var q := Vector2(x + 0.5 - m.x, y + 0.5 - m.y) / r
				if q.length() > 1.0 or (t > 0.78 and (x + y) % 2): continue
				var s := (q - Vector2(0.45, -0.45)).length()
				img.set_pixel(x, y, Color("#FFFEFA") if s < 0.8 else (Color("#E9E3EC") if s < 1.25 else Color("#CFC8DA")))
	return Art.Plaat.new(img, -12, -48)
