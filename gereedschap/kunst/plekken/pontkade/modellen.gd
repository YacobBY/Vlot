# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de pontkade: de ronde pont, de snackbar op palen met zijn luik, de bank, de paal, touwen, en de fles met het briefje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const G := preload("res://plekken/gracht/gevels.gd")
const Ver := preload("res://plekken/pontkade/ver.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Meeuw := preload("res://plekken/gracht/meeuw.gd")
const WIT: Array = Palet.WITHOUT
const OKER := [Color("#FBE3A8"), Color("#F2C873"), Color("#DFA951"), Color("#BF8844"), Color("#99693F")]
const MARINE := [Color("#9DB4CF"), Color("#6F8BB0"), Color("#4E6A92"), Color("#3C5378"), Color("#2F4161")]
const KORAAL := [Color("#F7CDB8"), Color("#EBAA93"), Color("#D98A78"), Color("#BC6D63"), Color("#955653")]
const DONKER := Color("#3E4459")

static func tabel() -> Dictionary:
	return {"pont": pont, "pont_weg": pont_weg, "snackbar": snackbar, "luik": luik, "bankje_zee": bankje_zee, "zeepaal": zeepaal, "bolder": bolder, "touwrol": touwrol,
		"kreeftenkorf": kreeftenkorf, "kraantje": kraantje, "viskist": viskist, "fles": fles, "lichtjes": lichtjes, "vuurlicht": vuurlicht, "meeuwtje": meeuwtje, "rook": rook, "boei": boei,
		"vis": func(p := {}) -> Art.Plaat: return Beestjes.plaat("vis", ["op", "boog", "neer"][p.get("beeld", 0)], 0),
		"krabje": func(p := {}) -> Art.Plaat: return Beestjes.plaat("krab", p.get("doet", "rust"), 0), "vogel": vogel, "ladder_": ladder_, "lampjes": lampjes}

static func _hoek(x: float, z: float) -> float: return fposmod(rad_to_deg(Vector2(x, z).angle()), 360.0)

static func _ring(v: Array, y: int, r0: float, r1: float, f: Callable) -> void:
	for x in range(-ceili(r1), ceili(r1) + 1):
		for z in range(-ceili(r1), ceili(r1) + 1):
			var d := Vector2(x, z).length()
			if d <= r1 + 0.15 and d > r0:
				var k = f.call(x, z, _hoek(x, z), d)
				if k != null: v.append({"x": x, "y": y, "z": z, "k": k})

# ------------------------------------------------------------------ de pont

## De pont: zo rond als een theekop. Het dek ligt op y = 0, gelijk met de steiger; de romp gaat door tot in het water (y = -11). De opening in het hek zit aan de kant van de steiger (+x).
## `nacht`: de lampen branden. beeld 1: de toeter blaast een wolkje.
static func pont(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	const R := 15.0
	for y in range(-11, 1):
		var r := R + [-2.6, -1.8, -1.2, -0.8, -0.5, -0.2, 0.0, 0.0, 0.2, 0.3, 0.4, 0.0][y + 11] as float
		_ring(v, y, r - 2.2, r, func(x: int, z: int, a: float, _d: float) -> Variant:
			var k: Color = OKER[2]
			if y < -7: k = G.BORDEAUX[3]
			elif y == -7: k = G.BORDEAUX[2]
			elif y in [-3, -2]: k = MARINE[3] if int(a / 9.0) % 8 else MARINE[2]
			elif y == -1: k = WIT[0]
			elif y == 0: k = Palet.HOUT[2]
			elif Ruis.punt(int(a / 7.0), y, 4) < 0.14: k = OKER[3]
			elif Ruis.vlek(a, y * 3.0, 9.0, 6) > 0.72: k = Color("#B07355")
			return k)
	_ring(v, 0, -1.0, R - 2.0, func(x: int, z: int, _a: float, _d: float) -> Variant: return Palet.HOUT[4] if posmod(z, 4) == 0 else (Palet.HOUT[1] if (x * 7 + z * 3) % 11 else Palet.HOUT[2]))
	# oude autobanden als stootkussens
	for a: int in [18, 62, 106, 150]:
		var h := deg_to_rad(a)
		var m := Vector2(cos(h), sin(h)) * (R + 0.9)
		for i in 12:
			var b := TAU * i / 12.0
			var u := Vector2(-sin(h), cos(h)) * cos(b) * 2.3
			for d in 2: Vorm.bx(v, m.x + u.x + cos(h) * d, -4 + roundi(sin(b) * 2.3), m.y + u.y + sin(h) * d, 1, 1, 1, G.IJZER[3 if d == 0 else 2])
	# het hek, met een opening naar de steiger
	for y in range(1, 7):
		_ring(v, y, R - 1.4, R - 0.3, func(_x: int, _z: int, a: float, _d: float) -> Variant:
			if a < 20.0 or a > 334.0: return null
			if y == 6: return Palet.HOUT[1]
			if y == 3: return WIT[1]
			return WIT[1] if int(a) % 24 < 5 else null)
	# een ronde bank langs het hek, achterin
	for y in [1, 2]:
		_ring(v, y, R - 4.4, R - 1.6, func(_x: int, _z: int, a: float, d: float) -> Variant:
			if a < 120.0 or a > 300.0: return null
			if y == 1: return Palet.HOUT[4] if d < R - 3.9 and int(a) % 30 < 8 else null
			return Palet.HOUT[2] if int(a / 6.0) % 2 else Palet.HOUT[1])
	# het stuurhuis, ook rond, met ramen rondom en een koepeltje
	for y in range(1, 15):
		_ring(v, y, 4.4, 5.6, func(_x: int, _z: int, a: float, _d: float) -> Variant:
			var k: Color = WIT[0] if y > 5 else MARINE[2]
			if y in [5, 6]: k = WIT[1]
			if y == 1: k = MARINE[4]
			if y in range(7, 13) and int(a + 8.0) % 45 > 8: k = (Palet.LICHT if y > 8 else Palet.LICHT_D) if nacht else (Color("#DCEBEE") if (int(a / 5.0) + y) % 6 < 2 else Color("#9FBFCF"))
			if y < 12 and a > 30.0 and a < 74.0: k = Palet.HOUT[4] if y != 6 or a > 40.0 else Palet.GEEL[2]      # het deurtje
			if y in range(7, 11) and a > 40.0 and a < 64.0: k = Palet.LICHT if nacht else Color("#9FBFCF")
			return k)
	_ring(v, 15, -1.0, 7.0, func(_x: int, _z: int, _a: float, d: float) -> Variant: return WIT[0] if d > 5.9 else OKER[2])
	for j in 4:
		_ring(v, 16 + j, -1.0, [6.2, 5.2, 3.8, 1.8][j], func(x: int, _z: int, a: float, _d: float) -> Variant: return OKER[3] if int(a) % 45 < 6 else (OKER[1] if x > 1 else OKER[2]))
	# een lamp en een vlaggetje op het dak, en achter het stuurhuis de pijp
	Vorm.bx(v, 0, 20, 0, 2, 1, 2, G.IJZER[2])
	Vorm.bx(v, 0, 21, 0, 2, 2, 2, Palet.LICHT if nacht else Palet.GEEL[1])
	Vorm.bx(v, 0, 23, 0, 2, 1, 2, G.IJZER[2])
	for y in range(0, 21): Vorm.cil(v, -8, y, -3, 1.7, 1, [G.BORDEAUX[2], WIT[0]][1 if y in [15, 16] else 0] if y < 19 else DONKER)
	# een reddingsboei aan het stuurhuis en een bel
	for i in 16:
		var b := TAU * i / 16.0
		Vorm.bx(v, roundi(-1 + cos(b) * 2.2), 4 + roundi(sin(b) * 2.2), 6, 1, 1, 1, G.BORDEAUX[1] if i / 2 % 2 else WIT[0])
	Vorm.bx(v, 6, 12, -1, 2, 1, 1, G.IJZER[1])
	Vorm.bx(v, 7, 10, -1, 1, 2, 1, Palet.GEEL[3])
	# de touwen naar de steiger
	for q: Array in [[14, -7, 22, -10], [13, 8, 22, 14]]: _touw(v, Vector3(q[0], 2, q[1]), Vector3(q[2], 4, q[3]), 2.0)
	# de loopplank
	for x in range(14, 21): Vorm.bx(v, x, 1, -2, 1, 1, 6, Palet.HOUT[2] if x % 2 else Palet.HOUT[3])
	if p.get("beeld", 0) == 1:
		for q: Array in [[-8, 24, -3, 2.4], [-10, 28, -3, 3.0], [-12, 32, -4, 2.2]]: Vorm.ell(v, q[0], q[1], q[2], q[3], q[3] * 0.8, q[3], WIT[0], {"e": 2.1})
	return v

static func _touw(v: Array, a: Vector3, b: Vector3, zak: float) -> void:
	var n := ceili(a.distance_to(b)) * 2
	for i in n + 1:
		var t := i / float(n)
		var q := a.lerp(b, t) - Vector3(0, sin(PI * t) * zak, 0)
		Vorm.bx(v, q.x, q.y, q.z, 1, 1, 1, Palet.ZAND[2] if i / 3 % 2 else Palet.ZAND[4])

## De pont is weg: aan de twee bolders hangen alleen de touwen nog, met het eind in het water. Zelfde voetpunt als de pont.
static func pont_weg(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	_touw(v, Vector3(22, 4, -10), Vector3(19, -11, -11), -1.0)
	_touw(v, Vector3(22, 4, 14), Vector3(18, -11, 12), -1.0)
	for i in 15:                                                         # het losse eind drijft in een slinger
		var q := Vector2(18 - i, 12 + sin(i * 0.7 + k * 1.2) * 1.6)
		Vorm.bx(v, q.x, -11, q.y, 1, 1, 1, Palet.ZAND[2] if i / 2 % 2 else Palet.ZAND[4])
	for i in 9: Vorm.bx(v, 19 - i, -11, -11 + roundi(sin(i * 0.9 - k) * 1.2), 1, 1, 1, Palet.ZAND[2] if i / 2 % 2 else Palet.ZAND[4])
	return v

# ------------------------------------------------------------------ de snackbar

## De snackbar, met zijn voorkant naar +x. Hij staat op een platje van planken (dat is grond). Planken in koraal en room, een plat dak met een bol randje,
## en daarop een puntzak friet zo groot als jij. In de voorkant zit een gat voor het luik (een los ding).
static func snackbar(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	const D := 15                                     # diep (x), de voorkant is x = 0
	for z in range(-13, 14):
		for y in range(0, 24):
			for x in range(-D, 1):
				if x < 0 and x > -D and absi(z) < 13: continue
				var k: Color = KORAAL[2] if posmod(z if x in [0, -D] else x, 6) < 3 else KORAAL[0]
				if y < 2: k = Palet.HOUT[5]
				elif y == 2: k = Palet.HOUT[4]
				elif posmod(z if x in [0, -D] else x, 3) == 0: k = k.lerp(KORAAL[3], 0.28)
				if Ruis.vlek(z + x * 2.0 + 60.0, y, 6.0, 5) > 0.74: k = k.lerp(WIT[2], 0.4)
				if absi(z) == 13 and x == 0: k = WIT[0]
				Vorm.bx(v, x, y, z, 1, 1, 1, k)
	# het dak: een rand van golfplaat met een lampjesrij
	for x in range(-D - 2, 5):
		for z in range(-15, 16):
			var rand := x == 4 or absi(z) == 15 or x == -D - 2
			Vorm.bx(v, x, 24, z, 1, 1, 1, MARINE[2] if not rand else MARINE[1])
			if rand: Vorm.bx(v, x, 25, z, 1, 2, 1, MARINE[2] if posmod(x + z, 4) < 2 else WIT[0])
			else: Vorm.bx(v, x, 25, z, 1, 1, 1, Palet.STEEN[3] if posmod(z, 3) else Palet.STEEN[4])
	# een uithangbord zonder woorden: een ster
	Vorm.bx(v, -3, 27, 4, 2, 11, 10, WIT[0])
	Vorm.bx(v, -3, 27, 4, 2, 1, 10, WIT[2])
	for i in 9:
		for j in 9:
			var vis: String = [".........", "...bbb...", "b.bbbbbb.", "bbbbbbkbb", "bbbbbbbb.", "b.bbbbb..", "...bb....", ".........", "........."][8 - j]
			if vis[i] != ".": Vorm.bx(v, -1, 28 + j, 13 - i, 1, 1, 1, MARINE[2] if vis[i] == "b" else WIT[0])
	# de puntzak friet op het dak
	for j in 12:
		var r := 1.0 + j * 0.42
		_ring_op(v, -7, 26 + j, -5, r, func(a: float) -> Color: return WIT[0] if int(a + j * 6.0) % 60 < 30 else KORAAL[3])
	for i in 11:
		var a := i * 2.4
		var r := 0.9 + (i % 4) * 1.15
		var hoog := 5 + Ruis.heel(i, 3, 5) % 5
		Vorm.bx(v, roundi(-7 + cos(a) * r), 37, roundi(-5 + sin(a) * r), 2, hoog, 2, [OKER[1], Palet.GEEL[2], OKER[2]][i % 3])
	# een regenpijp en een klein raam opzij
	for y in range(0, 24): Vorm.bx(v, -D + 2, y, 14, 1, 1, 1, G.IJZER[1])
	Vorm.bx(v, -10, 9, 13, 7, 8, 2, WIT[0])
	for i in 5:
		for j in 6: if i != 2 and j != 3: Vorm.bx(v, -9 + i, 10 + j, 14, 1, 1, 1, G.glas(nacht, i, j))
	# de toonbank onder het luik
	for z in range(-10, 11): Vorm.bx(v, 1, 9, z, 4, 1, 1, Palet.HOUT[1] if posmod(z, 7) else Palet.HOUT[3])
	for z: int in [-9, 9]: Vorm.bx(v, 1, 6, z, 2, 3, 1, Palet.HOUT[4])
	return v

static func _ring_op(v: Array, cx: int, y: int, cz: int, r: float, f: Callable) -> void:
	for x in range(-ceili(r), ceili(r) + 1):
		for z in range(-ceili(r), ceili(r) + 1):
			if Vector2(x, z).length() <= r + 0.15: v.append({"x": cx + x, "y": y, "z": cz + z, "k": f.call(_hoek(x, z))})

## Het luik in de voorkant (z van -9 tot 9, hoog 10 tot 21). `stand`: "dicht", "kier" (er kijkt iemand), "open": het luik staat omhoog als een afdak, en binnen is licht.
static func luik(p := {}) -> Array:
	var v: Array = []
	var stand: String = p.get("stand", "dicht")
	var nacht: bool = p.get("nacht", false)
	for z in range(-10, 11):
		for y in range(-1, 13):
			if absi(z) == 10 or y in [-1, 12]: Vorm.bx(v, 1, y, z, 1, 1, 1, WIT[0])
	if stand != "open":
		var op := 5 if stand == "kier" else 0
		for z in range(-9, 10):
			for y in range(0, 12):
				if y < op:
					Vorm.bx(v, 0, y, z, 1, 1, 1, Palet.LICHT_D if nacht else Palet.GROT[5])
					continue
				var k: Color = MARINE[2] if posmod(y, 4) else MARINE[3]
				if z in [-9, 9] or y in [op, 11]: k = MARINE[1]
				if absi(z) < 2 and y in [5, 6]: k = Palet.GEEL[3]                 # de knip
				Vorm.bx(v, 1, y, z, 1, 1, 1, k)
		if stand == "kier":
			for z: int in [-4, 2]:                                         # twee ogen
				Vorm.bx(v, 1, 1, z, 1, 3, 3, WIT[0])
				Vorm.bx(v, 1, 1, z, 1, 2, 2, DONKER)
		return v
	# open: binnen is het warm en licht. Een plank met potten, een frituur, en een puntzak op de toonbank
	for z in range(-9, 10):
		for y in range(0, 12):
			var k: Color = (Palet.LICHT if y > 2 else Palet.LICHT_D) if nacht else (Color("#FFE9B4") if y > 2 else OKER[1])
			if y == 6: k = Palet.HOUT[4]
			elif y in [7, 8]:
				var pot := [-7, -6, -3, -2, 1, 2, 5, 6].find(z)
				if pot >= 0: k = [KORAAL[3], G.GROEN[2], MARINE[2], OKER[3]][pot / 2]
			Vorm.bx(v, 0, y, z, 1, 1, 1, k)
	Vorm.bx(v, 1, 0, -7, 1, 4, 7, G.IJZER[1])                                # de frituur
	Vorm.bx(v, 1, 3, -6, 1, 1, 5, Palet.GEEL[2])
	Vorm.cil(v, 3, 0, 4, 0.8, 3, WIT[0], 1.5)                                # de puntzak
	for q: Array in [[2, 4, 2], [3, 5, 3], [3, 3, 2], [4, 4, 2]]: Vorm.bx(v, q[0], 3, q[1], 1, q[2], 1, Palet.GEEL[2])
	# het luik zelf staat omhoog als een afdak, met een gestreepte rand
	for z in range(-10, 11):
		for i in 8:
			var k: Color = MARINE[2] if posmod(z, 7) else MARINE[1]
			if absi(z) == 10: k = MARINE[1]
			Vorm.bx(v, 2 + i, 12 + i / 3, z, 1, 1, 1, k)
		Vorm.bx(v, 9, 13, z, 1, 2, 1, WIT[0] if posmod(z + 10, 6) < 3 else KORAAL[2])
	for z: int in [-10, 10]: Vorm.tak(v, Vector3(1, 3, z), Vector3(8, 13, z), 0.0, G.IJZER[1])
	return v

## Gekleurde lampjes aan een draad onder de rand van het dak. `aan`: ze branden.
static func lampjes(p := {}) -> Array:
	var v: Array = []
	for i in 29:
		var y := 0 - roundi(absf(sin(i * PI / 7.0)) * 1.6)
		Vorm.bx(v, 0, y, i - 14, 1, 1, 1, Palet.HOUT[5])
		if i % 4 == 2: Vorm.bx(v, 0, y - 2, i - 14, 1, 2, 1, ([Palet.LICHT, Palet.VUUR, Palet.LICHT_D] if p.get("aan", false) else [Palet.GEEL[1], KORAAL[1], Palet.MINT[2]])[i / 4 % 3])
	return v

# ------------------------------------------------------------------ op de kade

## Een bank die naar zee kijkt: je ziet de rugleuning.
static func bankje_zee(_p := {}) -> Array:
	var v: Array = []
	for x: int in [-10, 9]:
		Vorm.bx(v, x, 0, -4, 1, 5, 1, G.IJZER[2])
		Vorm.bx(v, x, 0, 3, 1, 14, 1, G.IJZER[2])
		Vorm.bx(v, x, 5, -5, 1, 1, 9, G.IJZER[1])
		Vorm.bx(v, x, 8, -4, 1, 1, 8, G.IJZER[1])
	for z: int in [-4, -2, 0]: Vorm.bx(v, -12, 6, z, 24, 1, 2, [Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[1]][(z + 4) / 2])
	for y: int in [8, 11, 14]: Vorm.bx(v, -12, y, 4, 24, 2, 1, [Palet.HOUT[3], Palet.HOUT[2], Palet.HOUT[1]][(y - 8) / 3])
	for q in v: if q["k"] in [Palet.HOUT[1], Palet.HOUT[2], Palet.HOUT[3]] and Ruis.punt(int(q["x"]) / 4, int(q["y"]) + int(q["z"]), 3) < 0.16: q["k"] = Palet.HOUT[4]
	return v

## Een dikke paal in het water, met een platte kop waar een meeuw op past. y = 0 is de hoogte van de kade.
static func zeepaal(p := {}) -> Array:
	var v: Array = []
	var hoog: int = p.get("hoog", 16)
	for y in range(-12, hoog):
		Vorm.cil(v, 0, y, 0, 3.6, 1, Palet.HOUT[4] if y > -4 else (Palet.MOS[5] if y > -7 else Palet.HOUT[6]))
	for q in v:
		var a := int(_hoek(q["x"], q["z"]))
		if q["y"] > -4 and a % 40 < 9: q["k"] = Palet.HOUT[5]
		elif q["y"] in range(-7, -1) and Ruis.punt(a / 20, q["y"], 3) < 0.4: q["k"] = Palet.MOS[4]
		elif q["y"] in range(-3, 1) and Ruis.punt(a / 14, q["y"], 8) < 0.22: q["k"] = WIT[2]      # zeepokken
	for y: int in [hoog - 8, hoog - 7, hoog - 5]: Vorm.cil(v, 0, y, 0, 4.2, 1, Palet.ZAND[2] if y % 2 else Palet.ZAND[3])
	Vorm.cil(v, 0, hoog, 0, 3.9, 1, Palet.HOUT[2])
	Vorm.cil(v, 0, hoog, 0, 1.6, 1, Palet.HOUT[3])
	for q: Array in [[2, 1], [-1, 2], [3, -1]]: Vorm.bx(v, q[0], hoog, q[1], 1, 1, 1, WIT[0])
	return v

static func bolder(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.3, 1, G.IJZER[3])
	Vorm.cil(v, 0, 1, 0, 1.5, 4, G.IJZER[2])
	Vorm.cil(v, 0, 5, 0, 2.4, 2, G.IJZER[1])
	for y: int in [2, 3]: Vorm.cil(v, 0, y, 0, 2.1, 1, Palet.ZAND[3 if y == 2 else 2])
	return v

## Een opgerold touw. Met "gat": true zie je het donkere midden waar iets in past.
static func touwrol(_p := {}) -> Array:
	var v: Array = []
	for j in 4:
		var r := 7.0 - j * 0.4
		for x in range(-8, 9):
			for z in range(-8, 9):
				var d := Vector2(x, z).length()
				if d > r + 0.2 or d < 2.6: continue
				var k: Color = Palet.ZAND[2] if int(d * 1.0) % 2 else Palet.ZAND[3]
				if int(_hoek(x, z) + d * 20.0) % 24 < 5: k = Palet.ZAND[4]
				Vorm.bx(v, x, j, z, 1, 1, 1, k)
	_ring_op(v, 0, 0, 0, 2.8, func(_a: float) -> Color: return Palet.HOUT[6])
	for i in 9: Vorm.bx(v, 6 + i, 0, 3 + roundi(sin(i * 0.8) * 1.6), 1, 1, 1, Palet.ZAND[3 if i % 3 else 4])
	return v

## Een oud hijskraantje van hout, met een lange arm naar rechts voor (22 lang, op hoogte 37). Aan het eind kan een vleermuis hangen.
static func kraantje(p := {}) -> Array:
	var v: Array = []
	var aan: bool = p.get("aan", false)
	Vorm.bx(v, -3, 0, -3, 7, 2, 7, Palet.STEEN[3])
	Vorm.bx(v, -1, 2, -1, 3, 38, 3, Palet.HOUT[4])
	for q in v: if q["k"] == Palet.HOUT[4] and Ruis.punt(int(q["x"]) + int(q["z"]) * 3, int(q["y"]) / 5, 4) < 0.3: q["k"] = Palet.HOUT[5]
	for y: int in [8, 9, 30]: Vorm.bx(v, -2, y, -2, 5, 1, 5, G.IJZER[2])
	for x in range(-5, 24): Vorm.bx(v, x, 37, 0, 1, 2, 2, Palet.HOUT[2 if x % 7 else 4])
	Vorm.tak(v, Vector3(1, 25, 0), Vector3(11, 36, 0), 0.6, Palet.HOUT[4])
	Vorm.bx(v, -8, 35, -1, 4, 5, 4, G.IJZER[2])                              # het tegengewicht
	Vorm.bx(v, 22, 35, 0, 1, 2, 1, G.IJZER[1])                               # de haak
	for z: int in [2, 3]: for q: Array in [[0, -2], [0, 2], [-2, 0], [2, 0], [-1, -2], [1, 2], [-2, 1], [2, -1], [0, 0], [1, -2], [-1, 2], [2, 1], [-2, -1]]: if z == 2: Vorm.bx(v, q[0], 16 + q[1], z, 1, 1, 1, G.BORDEAUX[2])      # het wiel
	Vorm.bx(v, 0, 16, 3, 1, 1, 2, Palet.HOUT[2])
	Vorm.bx(v, 2, 27, -1, 3, 1, 1, G.IJZER[2])                               # een stormlamp aan de paal
	Vorm.bx(v, 3, 20, -2, 3, 1, 3, G.IJZER[2])
	for y in range(21, 26): for x in range(3, 6): for z in range(-2, 1): Vorm.bx(v, x, y, z, 1, 1, 1, (Palet.LICHT if y < 24 else Palet.LICHT_D) if aan else (Palet.GEEL[1] if x == 4 or z == -1 else Palet.GEEL[0]))
	Vorm.bx(v, 3, 26, -2, 3, 1, 3, G.IJZER[1])
	return v

## Een kreeftenkorf: latten en een net.
static func kreeftenkorf(_p := {}) -> Array:
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-5, 6):
			var boog := 8.6 - z * z * 0.20
			for y in range(0, int(boog) + 1):
				var schil := y == int(boog) or absi(z) == 5 or absi(x) == 7
				if y == 0: Vorm.bx(v, x, 0, z, 1, 1, 1, Palet.HOUT[4])
				elif absi(x) == 7:                                       # de koppen: een boog van hout, en een net erin
					if y >= int(boog) - 1 or absi(z) == 5: Vorm.bx(v, x, y, z, 1, 1, 1, Palet.HOUT[2])
					elif posmod(y + z, 3) == 0 or posmod(y - z, 3) == 0: Vorm.bx(v, x, y, z, 1, 1, 1, G.GROEN[2])
				elif schil and (x == 0 or posmod(x + y + z, 3) == 0 or posmod(x - y - z, 4) == 0): Vorm.bx(v, x, y, z, 1, 1, 1, Palet.HOUT[2] if x == 0 else G.GROEN[1 if (x + z) % 2 else 2])
	Vorm.cil(v, 7, 3, 0, 1.6, 1, Palet.ROOD[2])
	return v

static func viskist(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -7, 0, -5, 14, 6, 10, MARINE[1])
	Vorm.bx(v, -6, 5, -4, 12, 1, 8, Color("#E6F1F2"))
	for q: Array in [[-5, -3, 0], [-2, 0, 1], [1, -2, 0], [3, 1, 1], [-4, 2, 1]]:
		Vorm.bx(v, q[0], 6, q[1], 4, 1, 1, Palet.STEEN[2] if q[2] else Palet.BLAUW[2])
		Vorm.bx(v, q[0] + 4, 6, q[1], 1, 1, 2, Palet.STEEN[3])
		Vorm.bx(v, q[0], 6, q[1], 1, 1, 1, DONKER)
	Vorm.bx(v, 7, 2, -2, 1, 2, 4, MARINE[3])
	return v

static func ladder_(_p := {}) -> Array:
	var v: Array = []
	for z: int in [0, 5]: Vorm.bx(v, 0, -12, z, 1, 15, 1, G.IJZER[1])
	for y in range(-10, 1, 3): Vorm.bx(v, 0, y, 1, 1, 1, 4, G.IJZER[2])
	return v

## Een boei, schuin in de golven, ver van de kant.
static func boei(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, -2, 0, 2.3, 3, G.BORDEAUX[2])
	Vorm.cil(v, 0, 0, 0, 2.4, 1, WIT[0])
	for j in 5: Vorm.cil(v, j / 3, 1 + j, 0, 1.4 - j * 0.2, 1, G.BORDEAUX[2] if j % 3 < 2 else WIT[0])
	Vorm.bx(v, 1, 6, 0, 1, 1, 1, Palet.GEEL[1])
	return v

# ------------------------------------------------------------------ plat getekend

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## De fles met het briefje, op zijn kant in het water: groen glas, een kurk, en een rolletje papier met een draadje erin. beeld 0 tot 2: hij wiegt, en het water staat hoger of lager.
## Zijn voetpunt is het midden, op de waterlijn.
static func fles(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	const B := 54
	const H := 32
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var hoek: float = [-0.22, -0.13, -0.30][k]
	var m := Vector2(25, 15 + [0, 1, 0][k])
	var half := func(u: float) -> float:                                   # de dikte langs de fles, van bodem naar hals
		if u < -16.0 or u > 18.5: return -1.0
		if u < -13.0: return 6.6 - pow(-13.0 - u, 2.0) * 0.34
		if u < 1.0: return 6.6
		if u < 7.0: return lerpf(6.6, 2.4, sin((u - 1.0) / 6.0 * PI / 2.0))
		if u > 12.0 and u < 14.0: return 3.3
		return 2.3
	for y in H:
		for x in B:
			var d := (Vector2(x + 0.5, y + 0.5) - m).rotated(-hoek)
			var r: float = half.call(d.x)
			if r < 0.0: continue
			var t := d.y / r
			if absf(d.y) > r + 1.0: continue
			if absf(d.y) > r or d.x < -15.3:
				_zet(img, x, y, Color("#2F6659"))
				continue
			var kl: Color = [Color("#CDEBD6"), Color("#9FD1B6"), Color("#79B79D"), Color("#579A85")][clampi(int((t + 1.0) * 2.0), 0, 3)]
			if d.x > 14.4: kl = Palet.HOUT[2] if t < 0.0 else Palet.HOUT[3]                  # de kurk
			elif d.x > -12.0 and d.x < 1.5 and absf(d.y - 0.8) < 3.2:                         # het rolletje papier
				kl = Color("#FFFBEA") if d.y < 1.6 else Color("#E7DABF")
				if absf(d.x + 5.0) < 1.1: kl = G.BORDEAUX[2]
				elif posmod(int(d.x + 40.0), 4) == 0 and d.y > -1.0 and d.y < 2.0 and d.x > -3.0: kl = Color("#B9AC9C")
			if t < -0.45 and t > -0.72 and d.x > -12.0 and d.x < 1.0: kl = Color("#F6FFF8")     # de glans
			_zet(img, x, y, kl)
	var water: int = 21 + [0, 1, -1][k]                                          # alles onder de waterlijn schemert door het water heen
	for y in range(water, H):
		for x in B:
			var c := img.get_pixel(x, y)
			if c.a < 0.5: continue
			_zet(img, x, y, c.lerp(Color("#5E93A4"), 0.62 if y > water + 1 else 0.40))
	for x in range(2, B - 2):                                                # een randje schuim om hem heen
		var u := absf(x - 25.0) / 23.0
		var y: int = water + roundi(u * u * 2.0 + sin(x * 0.7 + k * 2.0) * 0.8)
		if (x + k * 3) % 7 < 5 and (u > 0.66 or img.get_pixel(x, mini(H - 1, y)).a > 0.5): _zet(img, x, y, Color("#F4F8EC"))
		if u > 0.35 and (x + k * 2) % 9 < 4: _zet(img, x, y + 4, Color("#BFDCD8"))
	return Art.Plaat.new(img, -25, -water)

## De lichtjes aan de overkant. Zijn voetpunt is pixel (0, EINDER). `nacht`: ook hun streepjes op het water.
static func lichtjes(p := {}) -> Art.Plaat:
	var ramen: Array = []
	Ver.overkant(ramen)
	var img := Image.create_empty(270, 90, false, Image.FORMAT_RGBA8)
	for i in ramen.size():
		var q: Vector2i = ramen[i]
		_zet(img, q.x, 40 + q.y, Palet.LICHT if i % 3 else Palet.LICHT_D)
		if p.get("nacht", false) and i % 2 == 0:
			for y in range(2, 28, 2):                                        # om de andere rij een streepje, steeds ijler
				if Ruis.punt(q.x, y, 5) < 0.80 - y * 0.022:
					for x in range(-y / 9, 1 + y / 9 + int(Ruis.punt(q.x, y, 8) * 2.0)): _zet(img, q.x + x, 40 + y, Palet.LICHT_D if y < 14 else Palet.VUUR)
	var vak := img.get_used_rect()
	return Art.Plaat.new(img.get_region(vak), vak.position.x, vak.position.y - 40)

## Het licht van de vuurtoren: 0 gewoon, 1 naar links, 2 naar je toe, 3 naar rechts. Voetpunt: de lamp.
static func vuurlicht(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(171, 41, false, Image.FORMAT_RGBA8)
	for kant: int in [-1, 1]:
		if k == 0 or k == 2 or (k == 1) != (kant == -1): continue
		for i in range(3, 84):
			var half := 1.0 + i * 0.13
			for y in range(-20, 21):
				if absf(y + i * 0.05) > half: continue
				_zet(img, 85 + kant * i, 20 + y, Color(Palet.GEEL[1], snappedf((0.75 if absf(y + i * 0.05) < half * 0.5 else 0.48) * (1.0 - i / 88.0), 0.09)))
	if k == 2:
		for y in range(-13, 14):
			for x in range(-13, 14):
				var d := Vector2(x, y).length()
				if d < 13.0: _zet(img, 85 + x, 20 + y, Color(Palet.GEEL[1], 0.75 if d < 5.0 else (0.42 if d < 9.0 else 0.18)))
	for y in range(-2, 3): for x in range(-1, 2): _zet(img, 85 + x, 20 + y, Palet.LICHT)
	return Art.Plaat.new(img, -85, -20)

static func meeuwtje(p := {}) -> Art.Plaat: return Meeuw.new().plaat(p.get("doet", "rust"), p.get("kijkt", 0))

static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(34, 40, false, Image.FORMAT_RGBA8)
	for i in 5:
		var t := (i + k / 4.0) / 5.0
		var r := 1.2 + sin(t * PI) * 3.2
		var m := Vector2(28 - t * t * 20.0 + sin(i * 2.2) * 1.2, 38 - t * 32.0)
		for y in 40:
			for x in 34:
				var d := Vector2(x - m.x, y - m.y).length()
				if d < r: _zet(img, x, y, Color(WIT[1] if x - m.x + (m.y - y) > -1.0 else WIT[2], 0.9 if t < 0.6 else 0.6))
	return Art.Plaat.new(img, -28, -39)

## Een meeuw die ver weg rondjes zweeft (van de haven van Leesspel).
static func vogel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var a := k * TAU / 12.0
	var vormen := [["ww.....ww", "..ww.ww..", "....s...."], [".........", "wwwwswwww", "....w...."], ["....w....", "..wwsww..", "ww.....ww"], [".........", "wwwwswwww", "....w...."]]
	var pl: Art.Plaat = preload("res://kern/teken.gd").vel(vormen[k % 4])
	return Art.Plaat.new(pl.img, pl.dx + roundi(cos(a) * 17.0), pl.dy + roundi(sin(a) * 6.0))
