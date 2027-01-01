# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kleine leven in de keuken van Das: de slak in de koekoeksklok, de kikker in de laars, de muis achter het gordijntje, de mol in de mand en de ketel. `beeld` kiest het beeldje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Plaatwerk := preload("res://plekken/dashuis/plaatwerk.gd")

const OOG := Color("#4A3F47")
const HOUT: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const LEER := [Color("#A9C48F"), Color("#6F9A72"), Color("#567F62")]
const VACHT := [Color("#D9C6BE"), Color("#BDA79F"), Color("#9C8782")]

static func tabel() -> Dictionary:
	return {"niets": niets, "klok": klok, "laarzen": laarzen, "gordijntje": gordijntje, "ketel": ketel}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een koekoeksklok aan de rechter muur. 0 en 1: de slinger. 2 het deurtje gaat open, 3 twee steeltjes, 4 een halve slak, 5 een hele slak (en het is alweer later).
static func klok(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	Vorm.bx(v, -6, 0, 0, 13, 15, 3, HOUT[3])
	Vorm.bx(v, -5, 1, 3, 11, 13, 1, HOUT[2])
	for i in 9:                                                    # het dak
		var b := 9 - i
		if i < 8: Vorm.bx(v, -b + 1, 14 + i, 0, 1, 2, 5, HOUT[5])
		if i < 8: Vorm.bx(v, b - 1, 14 + i, 0, 1, 2, 5, HOUT[5])
		if b > 2: Vorm.bx(v, -b + 2, 14 + i, 0, b * 2 - 3, 1, 3, HOUT[3])
	Vorm.bx(v, 0, 22, 0, 1, 2, 5, HOUT[5])
	for y in range(-4, 5):                                         # de wijzerplaat
		for x in range(-4, 5):
			var d := Vector2(x, y).length()
			if d < 4.4: Vorm.bx(v, x, 6 + y, 4, 1, 1, 1, WIT[0] if d < 3.5 else Palet.GEEL[3])
	Vorm.bx(v, 0, 6, 5, 1, 3, 1, OOG)
	Vorm.bx(v, 0, 6, 5, 3 if k < 5 else 1, 1, 1, OOG)
	var open := k >= 2
	Vorm.bx(v, -2, 13, 4, 5, 6, 1, Color("#54403E") if open else Palet.ROOD[2])
	if open:
		Vorm.bx(v, -4, 13, 4, 1, 6, 3, Palet.ROOD[2])
		Vorm.bx(v, 4, 13, 4, 1, 6, 3, Palet.ROOD[2])
		Vorm.bx(v, -2, 12, 4, 5, 1, 2 if k < 4 else 7, HOUT[2])
	else: Vorm.bx(v, 0, 15, 5, 1, 1, 1, Palet.GEEL[2])
	# de slinger en twee gewichten
	var s := 0.0 if k >= 2 else (-2.0 if k == 0 else 2.0)
	Vorm.tak(v, Vector3(0, -1, 2), Vector3(s, -9, 2), 0.0, Palet.GEEL[3])
	for y in range(-2, 3): for x in range(-2, 3): if Vector2(x, y).length() < 2.4: Vorm.bx(v, roundi(s * 1.2) + x, -11 + y, 2, 1, 1, 1, Palet.GEEL[1] if x - y < 0 else Palet.GEEL[2])
	for q in [[-4, -7], [4, -5]]:
		Vorm.bx(v, q[0], q[1], 2, 1, -int(q[1]), 1, HOUT[4])
		Vorm.ell(v, q[0], int(q[1]) - 2, 2, 1.0, 2.2, 1.0, HOUT[5], {"e": 2.0})
	if k < 3: return v
	var slak := Plaatwerk.slak()
	var lang: int = [0, 0, 0, 2, 9, 21][k]                          # zoveel pixels is hij al naar buiten
	var deel := Art.Plaat.new(slak.img.get_region(Rect2i(0, 0, lang + (4 if k == 3 else 0), 12)), 0, 0)
	return Plaatwerk.stapel([[Art.bak(v), 0, 0], [deel, 1 - lang - (1 if k == 3 else 0), -34 + [0, 0, 0, 0, 4, 9][k]]])

## De laarzen van Das, bij het vuur om te drogen. 0 stil, 1 twee oogjes boven de rand, 2 een kikker, 3 hij kwaakt, 4 hij springt eruit en weer terug.
static func laarzen(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	for i in 2:
		var z := i * 9 - 5
		var x := i * 2 - 1
		Vorm.bx(v, x - 3, 0, z - 2, 12, 1, 6, HOUT[5])                 # zool
		Vorm.ell(v, x + 4.5, 2.6, z + 0.5, 4.6, 2.6, 2.9, LEER[1], {"e": 2.5, "ymin": 1})
		for y in range(1, 13):
			for xx in range(-3, 4):
				for zz in range(-3, 4):
					var d := Vector2(xx, zz).length()
					if d > 3.2 or (y > 6 and d < 2.3): continue
					v.append({"x": x + xx, "y": y, "z": z + zz, "k": LEER[0] if y > 10 else (Color("#3F5648") if y == 6 and d < 2.3 else (LEER[2] if y < 3 or y == 10 else LEER[1]))})
		for y in range(5, 9): Vorm.bx(v, x + 3, y, z - 1, 1, 1, 1, LEER[0])      # een glimlicht op het rubber
	if k == 0: return v
	var basis := Art.bak(v)
	if k == 1:                                                     # alleen zijn ogen boven de rand
		var kop := Plaatwerk.kikker()
		return Plaatwerk.stapel([[basis, 0, 0], [Art.Plaat.new(kop.img.get_region(Rect2i(0, 0, 15, 5)), kop.dx, -4), -6, -21]])
	return Plaatwerk.stapel([[basis, 0, 0], [Plaatwerk.kikker([0, 0, 0, 2, 3][k]), -6, -17 - (13 if k == 4 else 0)]])

## Het rechter gordijntje van de toog. 0 dicht, 1 op een kier met een neusje, 2 open: een muis met een steelpan op haar kop, 3 ze zwaait met een lepel.
static func gordijntje(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	const B := 13
	if k > 0: Vorm.bx(v, 0, 0, -1, B, 13, 1, Color("#54403E"))
	for x in B:
		if k == 1 and x in [5, 6, 7, 8]: continue
		if k > 1 and x > 1 and x < B - 2: continue
		for y in range(0, 12):
			var plooi := posmod(x + 16, 4)
			var baan := posmod(y + 1, 4) < 2
			var c: Color = Palet.ROOD[1] if baan else WIT[0]
			if plooi == 0: c = Palet.ROOD[2] if baan else WIT[2]
			if posmod(x + 16, 8) < 2 and baan: c = Palet.ROOD[2]
			Vorm.bx(v, x, y, 1 if plooi in [1, 2] else 0, 1, 1, 1, c)
	for x in B: Vorm.bx(v, x, 12, 1, 1, 1, 1, Palet.GEEL[3])
	if k == 0: return v
	var basis := Art.bak(v)
	if k == 1:                                                     # op een kier: je ziet net haar snuit
		var kop := Plaatwerk.muis(2)
		return Plaatwerk.stapel([[basis, 0, 0], [Art.Plaat.new(kop.img.get_region(Rect2i(5, 8, 8, 6)), 0, 0), 10, -4]])
	return Plaatwerk.stapel([[basis, 0, 0], [Plaatwerk.muis(k - 2), 15, 9]])

## Een blauwe ketel, met zijn tuit naar rechts. 0 stil, 1 en 2 het deksel klappert en hij fluit.
static func ketel(p := {}):
	var v: Array = []
	var k := int(p.get("beeld", 0))
	var b: Array = Palet.BLAUW
	Vorm.ell(v, 0, 3.0, 0, 5.0, 4.8, 5.0, b[2], {"e": 2.3, "ymin": 0})
	for q in v:
		if q["y"] == 0: q["k"] = b[4]
		elif q["y"] == 1: q["k"] = b[3]
		elif q["y"] in [4, 5] and q["x"] > 2: q["k"] = b[1]
	var op: int = [0, 2, 3][k]
	Vorm.cil(v, 0, 8 + op, 0, 2.6, 1, b[1])
	Vorm.cil(v, 0, 9 + op, 0, 0.8, 2, Palet.GEEL[3])
	Vorm.tak(v, Vector3(3, 3, -3), Vector3(7, 8, -7), 0.9, b[3])           # de tuit
	for i in range(-5, 6):                                                 # het hengsel: een boog recht voor ons
		var h := 8 + roundi(7.0 * sqrt(maxf(0.0, 1.0 - pow(i / 5.4, 2.0))))
		Vorm.bx(v, i, h, -i, 1, 2 if absi(i) < 4 else 3, 1, HOUT[5])
	if k == 0: return v
	return Plaatwerk.stapel([[Art.bak(v), 0, 0], [Plaatwerk.pluim(k), 27, -24]])

## Een molletje dat tussen de knollen uit komt. 1 alleen zijn voorhoofd, 2 zijn kop, 3 hij heeft een knol op zijn hoofd.
static func mol_erin(v: Array, k: int) -> Art.Plaat:
	var l: Array = [[Art.bak(v), 0, 0]]
	var m := Plaatwerk.mol()
	if k == 1: l.append([Art.Plaat.new(m.img.get_region(Rect2i(0, 0, 15, 6)), m.dx, -5), 3, -27])
	else: l.append([m, 3, -26])
	if k == 3:
		var knol: Array = []
		Vorm.ell(knol, 0, 2.6, 0, 3.4, 3.0, 3.4, WIT[0], {"e": 2.2})
		for q in knol: if q["y"] > 2: q["k"] = Palet.LILA[3] if q["y"] > 3 else Palet.LILA[2]
		for h in 3: Vorm.tak(knol, Vector3(0, 5, 0), Vector3(-3 + h * 3, 10 + (h % 2), 2 - h * 2), 0.4, Palet.LOOF[3])
		l.append([Art.bak(knol), 3, -40])
	return Plaatwerk.stapel(l)
