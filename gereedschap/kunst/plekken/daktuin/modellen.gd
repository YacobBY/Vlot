# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De daktuin: de kas van oude ramen, de duiventil, de badkuipen met tomaten, de schoorstenen (en die ene die geen schoorsteen is), de antenne, het wasgoed en de rand van het dak.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Plat := preload("res://plekken/daktuin/plat.gd")
const H: Array = Palet.HOUT
const WIT: Array = Palet.WITHOUT
const LOOF: Array = Palet.LOOF
const IJZER := [Color("#9BA0B4"), Color("#7C8199"), Color("#61657F"), Color("#4B4E68"), Color("#3B3C55")]
const ROOD := [Color("#FFC2A6"), Color("#F58F74"), Color("#E36553"), Color("#C34A4A"), Color("#9B3C4A"), Color("#773245")]
const GROEN := [Color("#EAF2A8"), Color("#CCE28C"), Color("#A9CC79"), Color("#86B170"), Color("#68966A"), Color("#517C63")]
const STEEN := [Color("#F0B89A"), Color("#DE9A80"), Color("#C77C6C"), Color("#A9645E"), Color("#874F53")]
const OOG := Color("#3F3546")

static func tabel() -> Dictionary:
	return Plat.tabel().merged({"kas_": kas_, "kasdeur": kasdeur, "til_": til_, "bad_": bad_, "tomaat": tomaat, "schoorsteen_": schoorsteen_, "huisje_": huisje_, "periscoop": periscoop, "wasgoed": wasgoed, "rand_": rand_, "pot_": pot_, "stokken": stokken})

static func _om(v: Array, p: Dictionary) -> Array: return Vorm.draai(v) if p.get("om", false) else v

## Een gladde bol: elke voxel krijgt zijn tint van hoe hij naar het licht ligt (rechtsboven).
static func _bol(v: Array, c: Vector3, r: Vector3, rij: Array, ribben := 0) -> void:
	for x in range(floori(c.x - r.x), ceili(c.x + r.x) + 1):
		for y in range(floori(c.y - r.y), ceili(c.y + r.y) + 1):
			for z in range(floori(c.z - r.z), ceili(c.z + r.z) + 1):
				var n := Vector3((x - c.x) / r.x, (y - c.y) / r.y, (z - c.z) / r.z)
				var d := n.length()
				if ribben > 0: d += 0.05 * absf(sin(atan2(n.z, n.x) * ribben * 0.5)) * -1.0 + 0.04
				if d > 1.02 or d < 0.72: continue
				n = n.normalized()
				var l := n.x * 0.50 + n.y * 0.72 - n.z * 0.22
				var t := 0.56 - l * 0.52 + (Ruis.punt(x + y * 3, z, 5) - 0.5) * 0.05
				if Vector3(0.50, 0.72, -0.10).normalized().distance_to(n) < 0.30: t = 0.0
				v.append({"x": x, "y": y, "z": z, "k": rij[clampi(int(t * rij.size()), 0, rij.size() - 1)]})

# ------------------------------------------------------------------ de kas

const KX := 20                     ## zo diep en zo lang is de kas
const KZ := 31
const KH := 24
const VERF := {"wit": ["#FFFDF6", "#F5EFE4", "#DDD3CC"], "groen": ["#B9D9C2", "#8DBBA1", "#6A9A86"], "blauw": ["#C4DEF0", "#93BCDD", "#6C97C0"], "geel": ["#FFEBAF", "#F4CF7C", "#D3A457"], "rood": ["#F6B3A0", "#E0836F", "#B95F58"], "hout": ["#E8CBA0", "#CDA67A", "#A27E5A"]}

static func _glas(a: int, y: int, nacht: bool, z: int) -> Color:
	var n := Ruis.vlek(a + z * 17, y * 1.1, 3.6, z) + (10.0 - y) * 0.016
	var blad := n > 0.50
	if nacht:
		if blad: return Color("#7FA65A") if n > 0.62 else Color("#98B765")
		return Palet.LICHT if posmod(a - y, 9) > 2 else Palet.LICHT_D
	if blad: return (LOOF[3] if n > 0.66 else (LOOF[2] if n > 0.57 else LOOF[1])).lerp(Color("#CFE8E4"), 0.22)
	return Color("#EEF8F4") if posmod(a - y, 11) in [0, 1, 4] else Color("#BFDEE2")

## Een oud raam op de wand: `vlak` "x" (op x = KX, langs z) of "z" (op z = KZ, langs x).
static func _raam(v: Array, vlak: String, a0: int, y0: int, b: int, h: int, verf: String, kol: int, rijen: int, nacht: bool) -> void:
	var r: Array = VERF[verf].map(func(q: String) -> Color: return Color(q))
	for a in b:
		for y in h:
			var k: Color
			if a == 0 or a == b - 1 or y == 0 or y == h - 1: k = r[1] if (a + y) % 7 else r[2]
			elif kol > 1 and posmod(a * kol, b - 1) < kol and a * kol >= b - 1: k = r[0]
			elif rijen > 1 and posmod(y * rijen, h - 1) < rijen and y * rijen >= h - 1: k = r[0]
			else: k = _glas(a0 + a, y0 + y, nacht, 3 if vlak == "x" else 8)
			if vlak == "x": Vorm.bx(v, KX, y0 + y, a0 + a, 1, 1, 1, k)
			else: Vorm.bx(v, a0 + a, y0 + y, KZ, 1, 1, 1, k)

static func kas_(p := {}) -> Array:
	var v: Array = []
	var n: bool = p.get("nacht", false)
	Vorm.bx(v, -1, 0, -1, KX + 3, 1, KZ + 3, H[4])
	# de lange kant, naar de zon: geen raam is hetzelfde
	for q: Array in [[0, 1, 10, 12, "wit", 2, 2], [0, 13, 10, 11, "groen", 3, 2], [10, 21, 11, 3, "geel", 4, 1], [21, 1, 11, 8, "blauw", 2, 1], [21, 9, 11, 15, "rood", 2, 3]]: _raam(v, "x", q[0], q[1], q[2], q[3], q[4], q[5], q[6], n)
	# de korte kant
	for q: Array in [[0, 1, 11, 14, "blauw", 2, 2], [11, 1, 10, 9, "wit", 2, 1], [0, 15, 11, 9, "hout", 3, 1], [11, 10, 10, 14, "groen", 2, 3]]: _raam(v, "z", q[0], q[1], q[2], q[3], q[4], q[5], q[6], n)
	Vorm.bx(v, KX, 1, KZ, 1, KH, 1, H[3])
	# de top van de korte kant, en het glazen dak
	for y in range(KH, KH + 11):
		var half := (KH + 11 - y) * 1.0
		for x in range(ceili(10 - half), floori(10 + half) + 1): Vorm.bx(v, x, y, KZ, 1, 1, 1, WIT[1] if x == 10 or absf(x - 10) > half - 1.0 or y == KH else _glas(x, y, n, 5))
	for z in range(-1, KZ + 2):
		for x in range(-2, KX + 3):
			var y := KH + 11 - absi(x - 10)
			var spijl := posmod(z + 1, 8) == 0 or x in [10, KX + 2, -2] or x == 16
			var k := WIT[0] if spijl else _glas(z * 1, x * 2, n, 11)
			if z in range(16, 23) and x in range(11, 16): k = H[2] if x % 2 else H[3]          # een ruit is een plank geworden
			Vorm.bx(v, x, y, z, 1, 1, 1, k)
	# een raampje op een kier, en daar groeit iets uit
	for z in range(1, 7): for x in range(17, KX + 2): Vorm.bx(v, x, KH + 6 - (x - 17) / 3, z, 1, 1, 1, WIT[0] if z in [1, 6] or x in [17, KX + 1] else Color("#DFF1EF") if not n else Palet.LICHT)
	for q: Array in [[20, 27, 4, 2.6], [22, 24, 5, 2.2], [22, 21, 3, 2.0], [23, 18, 5, 1.8], [22, 15, 4, 1.6]]: Vorm.loof(v, q[0], q[1], q[2], q[3], float(q[3]) * 0.9, q[3], LOOF.slice(1, 6), {"zaad": q[1], "ruw": 0.4})
	for q: Array in [[24, 22, 5], [24, 17, 6], [23, 26, 6]]: Vorm.bx(v, q[0], q[1], q[2], 1, 2, 2, Palet.GEEL[2])
	return v

## De deur van de kas is een oude voordeur. Dicht, of open: dan zie je hoe groen het binnen is. Zelfde voetpunt als de kas.
static func kasdeur(p := {}) -> Array:
	var v: Array = []
	var n: bool = p.get("nacht", false)
	var rij := [Color("#8FC0C4"), Color("#5F9CA6"), Color("#457F8C"), Color("#356673")]
	for y in range(1, 21): for z: int in [10, 20]: Vorm.bx(v, KX, y, z, 2, 1, 1, WIT[1])
	Vorm.bx(v, KX, 20, 10, 2, 1, 11, WIT[0])
	if p.get("stand", "dicht") == "dicht":
		for y in range(1, 20):
			for z in range(11, 20):
				var k: Color = rij[1]
				if z in [11, 19] or y in [1, 10, 19]: k = rij[2]
				elif y > 11: k = _glas(z, y, n, 2) if z != 15 else rij[2]
				elif z in [13, 14, 15, 16, 17] and y in range(3, 9): k = rij[2] if z in [13, 17] or y in [3, 8] else rij[1]
				Vorm.bx(v, KX + 1, y, z, 1, 1, 1, k)
		Vorm.bx(v, KX + 2, 9, 12, 1, 2, 1, Palet.GEEL[2])
		Vorm.bx(v, KX + 2, 8, 15, 1, 1, 2, Palet.GEEL[3])               # de brievenbus
	else:
		for y in range(1, 20):
			for z in range(11, 20):
				var t := Ruis.vlek(z * 1.2, y, 3.0, 9)
				var k: Color = LOOF[5] if t < 0.4 else (LOOF[4] if t < 0.6 else LOOF[3])
				if n: k = Palet.LICHT_D if t < 0.34 else Color("#86A95A")
				Vorm.bx(v, KX - 3, y, z, 1, 1, 1, k)
		for z in range(11, 20): for x in range(KX - 3, KX + 1): Vorm.bx(v, x, 1, z, 1, 1, 1, H[2] if z % 3 else H[3])
		Vorm.ell(v, KX - 1, 15, 13, 1.6, 1.8, 1.6, Palet.LICHT if n else Palet.GEEL[1], {"e": 2.0})
		for q: Array in [[17, 4], [18, 7], [17, 10]]: Vorm.loof(v, KX - 2, q[1], q[0], 1.8, 1.8, 1.8, LOOF.slice(1, 5), {"zaad": q[1]})
		for y in range(1, 20):                                            # de deur staat naar buiten
			for x in range(KX + 2, KX + 11):
				var k: Color = rij[1]
				if x in [KX + 2, KX + 10] or y in [1, 10, 19]: k = rij[2]
				elif y > 11: k = Color("#DCEFF0") if (x + y) % 5 else Color("#FFFFFF")
				Vorm.bx(v, x, y, 20, 1, 1, 1, k)
		Vorm.bx(v, KX + 9, 9, 21, 1, 2, 1, Palet.GEEL[2])
	return v

# ------------------------------------------------------------------ de duiventil

## Een duiventil op een paal. stand "dicht": alle luikjes dicht. "open": er kijken twee duiven uit.
static func til_(p := {}) -> Array:
	var v: Array = []
	var open_: bool = p.get("stand", "dicht") == "open"
	var n: bool = p.get("nacht", false)
	Vorm.bx(v, -1, 0, -1, 3, 25, 3, WIT[2])
	for q: Array in [[1, 0], [-1, 0], [0, 1], [0, -1]]: Vorm.tak(v, Vector3(0, 17, 0), Vector3(q[0] * 6, 24, q[1] * 6), 0.0, WIT[1])
	Vorm.bx(v, -3, 0, -3, 7, 2, 7, H[4])
	Vorm.bx(v, -8, 25, -8, 17, 1, 17, H[3])
	for x in range(-7, 8):
		for z in range(-7, 8):
			if absi(x) + absi(z) > 11: continue
			for y in range(26, 42):
				if not (absi(x) == 7 or absi(z) == 7 or absi(x) + absi(z) == 11 or y == 41): continue
				Vorm.bx(v, x, y, z, 1, 1, 1, WIT[1] if y % 4 else WIT[2])
	# twee verdiepingen met twee gaten aan elke kant, elk met een stokje
	for kant in 2:
		for rij in 2:
			for m: int in [-2, 2]:
				var y := 28 + rij * 7
				for j in 5:
					for i in range(-1, 2):
						if j == 4 and i != 0: continue
						var k: Color = Color("#55506A") if not n else Palet.LICHT_D
						if not open_: k = Palet.MINT[3] if (i + j) % 3 else Palet.MINT[4]
						if kant == 0: Vorm.bx(v, 7 + (0 if open_ else 1), y + j, m + i, 1, 1, 1, k)
						else: Vorm.bx(v, m + i, y + j, 7 + (0 if open_ else 1), 1, 1, 1, k)
				if kant == 0: Vorm.bx(v, 8, y - 1, m - 1, 2, 1, 3, H[2])
				else: Vorm.bx(v, m - 1, y - 1, 8, 3, 1, 2, H[2])
	if open_:
		for q: Array in [[8, 29, 2, 0], [8, 36, -2, 0], [2, 36, 8, 1]]:
			Vorm.ell(v, q[0], q[1], q[2], 1.5, 1.8, 1.5, Color("#B9C2D8"), {"e": 2.0})
			Vorm.bx(v, int(q[0]) + (1 if q[3] == 0 else 0), int(q[1]), int(q[2]) + (0 if q[3] == 0 else 1), 1, 1, 1, Color("#F0A860"))
			Vorm.bx(v, int(q[0]) + 1, int(q[1]) + 1, int(q[2]) + (0 if q[3] == 0 else 1), 1, 1, 1, OOG)
	# het dak: een puntmuts van leien
	for j in 13:
		var r := 10.0 - j * 0.78
		for x in range(-10, 11): for z in range(-10, 11):
			if maxf(absf(x), absf(z)) > r or absi(x) + absi(z) > r * 1.55: continue
			if maxf(absf(x), absf(z)) < r - 1.9 and absi(x) + absi(z) < r * 1.55 - 2.2 and j < 12: continue
			Vorm.bx(v, x, 42 + j, z, 1, 1, 1, Palet.DAKPAN[1 if j % 3 else 2] if Ruis.punt(x, z + j * 5, 3) < 0.8 else Palet.DAKPAN[2])
	Vorm.cil(v, 0, 55, 0, 0.6, 3, H[4])
	Vorm.ell(v, 0, 58, 0, 1.3, 1.3, 1.3, Palet.GEEL[2], {"e": 2.0})
	return v

# ------------------------------------------------------------------ badkuipen

## Een badkuip op pootjes, vol aarde. plant "reus": een dikke steel met reuzenbladeren (de tomaat zelf is los). plant "klein": stokken met tomaatjes.
static func bad_(p := {}) -> Array:
	var v: Array = []
	var emaille: Array = [WIT[0], WIT[1], WIT[2], WIT[3]] if p.get("kleur", 0) == 0 else [Color("#F9CFC4"), Color("#EFB4A8"), Color("#D99690"), Color("#BB7B7D")]
	const L := 13.0
	const B := 6.6
	for x in range(-14, 15):
		for z in range(-8, 9):
			for y in range(2, 11):
				var wijd := 0.80 + 0.20 * (y - 2) / 8.0
				var d := pow(absf(x) / (L * wijd), 3.0) + pow(absf(z) / (B * wijd), 3.0)
				if d > 1.0: continue
				var binnen := pow(absf(x) / (L * wijd - 1.3), 3.0) + pow(absf(z) / (B * wijd - 1.3), 3.0) < 1.0
				if y == 10 and binnen: continue
				if y == 9 and binnen: Vorm.bx(v, x, y, z, 1, 1, 1, Palet.AARDE[4] if Ruis.punt(x, z, 2) < 0.7 else Palet.AARDE[3])
				elif not binnen or y == 2: Vorm.bx(v, x, y, z, 1, 1, 1, emaille[0] if y > 8 else (emaille[2] if y < 4 else emaille[1]))
	for x: int in [-10, 9]: for z: int in [-5, 4]: Vorm.bx(v, x, 0, z, 2, 3, 2, Palet.GEEL[3])
	if p.get("plant", "") == "reus":
		Vorm.tak(v, Vector3(-8, 9, 0), Vector3(-9, 22, -1), 1.3, GROEN[3])
		Vorm.tak(v, Vector3(-9, 22, -1), Vector3(-4, 29, -1), 1.1, GROEN[3])
		Vorm.tak(v, Vector3(-4, 29, -1), Vector3(3, 27, 0), 0.9, GROEN[3])
		for q: Array in [[-13, 20, 4, 4.4], [-12, 27, -4, 4.0], [-5, 33, -3, 4.2], [-14, 13, -3, 3.4], [-4, 31, 4, 3.4], [-11, 15, 6, 3.0]]:
			Vorm.loof(v, q[0], q[1], q[2], q[3], float(q[3]) * 0.55, q[3], LOOF.slice(1, 6), {"zaad": q[1], "ruw": 0.5})
		for q: Array in [[-9, 31, 2], [-15, 23, 0]]: Vorm.bx(v, q[0], q[1], q[2], 2, 1, 2, Palet.GEEL[1])
	elif p.get("plant", "") == "klein":
		for q: Array in [[-8, 0], [0, -1], [8, 0]]:
			Vorm.tak(v, Vector3(q[0], 9, q[1]), Vector3(int(q[0]), 31, q[1]), 0.0, H[1])
			for j in 4: Vorm.loof(v, int(q[0]) + [1, -1, 1, 0][j], 13 + j * 5, int(q[1]) + [1, 0, -1, 0][j], 3.6 - j * 0.5, 2.7 - j * 0.2, 3.4 - j * 0.5, LOOF.slice(1, 6), {"zaad": j + int(q[0]), "ruw": 0.45})
		for i in 15:
			var x: int = int([-8, 0, 8][i % 3]) + int([3, 2, 4, 1, 3][i % 5])
			var y := 11 + i * 17 % 16
			Vorm.ell(v, x, y, [3, 2, 4, 1, 3][(i + 2) % 5], 1.2, 1.2, 1.2, ROOD[2] if i % 4 else (Palet.HERFST[1] if i % 8 else GROEN[2]), {"e": 2.0})
	return _om(v, p)

## De reuzentomaat, op een kussen in het bad. stand "groen", "rood" of "weg": dan is er alleen nog een kuil in het kussen, en een spoor van druppels naar het deurtje in de schoorsteen.
static func tomaat(p := {}) -> Array:
	var v: Array = []
	var s: String = p.get("stand", "rood")
	if s == "weg":
		for x in range(-3, 11): for z in range(-5, 6): if Vector2((x - 4) / 7.0, z / 4.8).length() < 1.0: Vorm.bx(v, x, 10, z, 1, 1, 1, Palet.BLAUW[1] if (x + z) % 4 else Palet.BLAUW[2])
		for q: Array in [[16, 3, 3], [19, -2, 2], [21, -8, 2], [22, -14, 1], [24, -20, 2], [25, -27, 1], [27, -33, 2], [28, -39, 1], [30, -45, 1]]:       # een spoor van tomaat, naar het deurtje in de schoorsteen
			Vorm.bx(v, q[0], 0, q[1], q[2], 1, 1, ROOD[2])
			if int(q[2]) > 1: Vorm.bx(v, q[0], 0, int(q[1]) + 1, int(q[2]) - 1, 1, 1, ROOD[3])
		Vorm.bx(v, 3, 25, 0, 1, 2, 1, GROEN[1])
		return v
	Vorm.ell(v, 4, 10, 0, 9.4, 2.0, 7.4, Palet.BLAUW[1], {"e": 2.6})
	_bol(v, Vector3(4, 18, 0), Vector3(10.4, 8.6, 9.6), GROEN if s == "groen" else ROOD, 7)
	for i in 6:                                                          # het kroontje
		var a := TAU * i / 6.0 + 0.3
		Vorm.tak(v, Vector3(4, 27, 0), Vector3(4 + cos(a) * 6.0, 25.4, sin(a) * 5.6), 0.5, GROEN[4] if i % 2 else GROEN[3])
	Vorm.cil(v, 4, 26, 0, 1.6, 2, GROEN[4])
	return v

static func stokken(_p := {}) -> Array:
	var v: Array = []
	for i in 5:
		var a := TAU * i / 5.0 + 0.4
		Vorm.tak(v, Vector3(cos(a) * 6.0, 0, sin(a) * 6.0), Vector3(cos(a + PI) * 1.2, 33, sin(a + PI) * 1.2), 0.0, H[1])
	Vorm.cil(v, 0, 27, 0, 1.4, 2, Palet.ZAND[3])
	for j in 22:
		var a := j * 0.9
		var r := 6.0 * (1.0 - j / 30.0)
		Vorm.loof(v, cos(a) * r, 2 + j * 1.25, sin(a) * r, 2.1, 1.7, 2.1, LOOF.slice(1, 6), {"zaad": j, "ruw": 0.5})
		if j % 4 == 1: Vorm.bx(v, roundi(cos(a) * r) + 1, 2 + roundi(j * 1.25), roundi(sin(a) * r) + 2, 1, 1, 1, ROOD[2])
		if j % 5 == 2: Vorm.bx(v, roundi(cos(a) * r) + 2, 1 + roundi(j * 1.25), roundi(sin(a) * r) + 1, 1, 3, 1, GROEN[1])
	return v

# ------------------------------------------------------------------ schoorstenen

static func _stenen(v: Array, b: int, h: int, d: int, zaad: int) -> void:
	for x in b: for z in d: for y in h:
		if x < b - 1 and z < d - 1 and y < h - 1: continue
		var rij := y / 2
		var a := (x if z == d - 1 else z) + (rij % 2) * 2
		var t := Ruis.punt(floori(a / 4.0), rij * 7 + int(z == d - 1), zaad)
		var k: Color = STEEN[1] if t < 0.5 else (STEEN[2] if t < 0.9 else STEEN[0])
		if y % 2 == 0 and a % 4 == 0: k = STEEN[3]
		Vorm.bx(v, x - b / 2, y, z - d / 2, 1, 1, 1, k)

static func schoorsteen_(p := {}) -> Array:
	var v: Array = []
	var h: int = p.get("hoog", 20)
	var b: int = p.get("breed", 9)
	_stenen(v, b, h, 8, p.get("zaad", 1))
	Vorm.bx(v, -b / 2 - 1, h, -5, b + 2, 2, 10, Palet.STEEN[2])
	for i in p.get("potten", 2):
		var x: int = -b / 2 + 2 + int(i) * 5
		Vorm.cil(v, x, h + 2, 0, 1.7, 5, Palet.DAKPAN[2], 1.4)
		Vorm.cil(v, x, h + 7, 0, 1.9, 1, Palet.DAKPAN[1])
	return v

## Geen schoorsteen: er zit een voordeurtje in, een raampje, en een stoepje. In de pot bovenop past de periscoop.
static func huisje_(p := {}) -> Array:
	var v: Array = []
	var n: bool = p.get("nacht", false)
	_stenen(v, 11, 19, 11, 4)
	Vorm.bx(v, -6, 19, -6, 13, 2, 13, Palet.STEEN[2])
	Vorm.cil(v, 0, 21, 0, 2.6, 5, Palet.DAKPAN[2], 2.1)
	Vorm.cil(v, 0, 26, 0, 2.5, 1, Palet.DAKPAN[1])
	for z in range(-2, 3): for y in 10:                                    # het deurtje, aan de zonkant
		if y == 9 and absi(z) == 2: continue
		Vorm.bx(v, 6, y, z + 2, 1, 1, 1, WIT[0] if absi(z) == 2 or y == 9 else (Palet.MINT[3] if y != 5 else Palet.MINT[4]))
	Vorm.bx(v, 7, 4, 3, 1, 1, 1, Palet.GEEL[2])
	for z in range(1, 4): Vorm.bx(v, 6, 7, z, 1, 1, 1, Palet.LICHT if n else Color("#CFE6EA"))
	Vorm.bx(v, 7, 0, -1, 3, 1, 7, Palet.STEEN[1])
	for y in range(-2, 3): for x in range(-2, 3):                          # een rond raampje aan de andere kant
		var d := Vector2(x, y).length()
		if d < 2.5: Vorm.bx(v, x, 12 + y, 6, 1, 1, 1, WIT[0] if d > 1.5 else (Palet.LICHT if n else Color("#B7D2E2")))
	Vorm.bx(v, 6, 12, -4, 1, 3, 3, Palet.ROOD[2])                          # een brievenbusje
	Vorm.bx(v, 7, 14, -4, 1, 1, 3, Palet.ROOD[1])
	return v

## De periscoop draait rond: hij kijkt naar voren (0), naar rechts (1) of naar achteren (2). beeld 3: hij is ingetrokken.
static func periscoop(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	if k == 3:
		Vorm.cil(v, 0, 0, 0, 1.4, 1, IJZER[2])
		return v
	Vorm.cil(v, 0, 0, 0, 1.1, 10, Palet.GEEL[3])
	Vorm.cil(v, 0, 3, 0, 1.5, 1, Palet.GEEL[2])
	Vorm.bx(v, -1, 9, -1, 3, 3, 3, Palet.GEEL[2])
	match k:
		0:
			Vorm.bx(v, -1, 9, 2, 3, 3, 2, Palet.GEEL[2])
			Vorm.bx(v, 0, 10, 4, 1, 1, 1, Palet.BLAUW[1])
			Vorm.bx(v, -1, 9, 3, 3, 3, 1, Palet.GEEL[3])
			Vorm.bx(v, 0, 10, 4, 1, 1, 1, Color("#DDF2FA"))
		1:
			Vorm.bx(v, 2, 9, -1, 2, 3, 3, Palet.GEEL[2])
			Vorm.bx(v, 3, 9, -1, 1, 3, 3, Palet.GEEL[1])
			Vorm.bx(v, 4, 10, 0, 1, 1, 1, Color("#DDF2FA"))
		2: Vorm.bx(v, -1, 9, -3, 3, 3, 2, Palet.GEEL[2])
	return v

# ------------------------------------------------------------------ wasgoed, rand, potten

## De waslijn, langs x. beeld 0 tot 3: de was bolt op in de wind.
static func wasgoed(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	const LANG := 44
	for i in LANG + 1: Vorm.bx(v, i, 25 - roundi(sin(PI * i / LANG) * 3.0), 0, 1, 1, 1, Palet.ZAND[2])
	# [begin, breed, hoog, kleuren, streep]
	for q: Array in [[2, 6, 10, [Color("#A8D4F4"), Palet.BLAUW[2]], 0], [10, 9, 12, [Color("#FFFFFA"), Color("#F58F74")], 3], [21, 3, 7, [Color("#FFE58A"), Color("#E36553")], 2], [25, 3, 7, [Color("#FFE58A"), Color("#E36553")], 2], [30, 9, 10, [Color("#BFEBD8"), Palet.GEEL[2]], 0]]:
		for a in q[1]:
			var x: int = int(q[0]) + a
			var top := 25 - roundi(sin(PI * x / LANG) * 3.0)
			for j in q[2]:
				var bol := roundi(sin(k * PI / 2.0 + x * 0.34) * 1.3 * j / float(q[2]) + 0.4 * j / float(q[2]))
				var kl: Color = q[3][0]
				if int(q[4]) > 0 and (a if int(q[1]) > 8 else j) % int(q[4]) == int(q[4]) - 1: kl = q[3][1]
				if int(q[0]) == 30 and j in [4, 5] and a in [3, 4, 5]: kl = q[3][1]
				if int(q[0]) == 30 and j > 6 and a in [0, 8]: continue
				if int(q[0]) in [21, 25] and j > 4 and a == 2: Vorm.bx(v, x + 1, top - j, bol, 1, 1, 1, q[3][1])
				Vorm.bx(v, x, top - j, bol, 1, 1, 1, kl)
			if a in [0, int(q[1]) - 1]: Vorm.bx(v, x, top, 0, 1, 2, 1, H[3])
	return v

## De rand van het dak, langs x (of met "om" langs z): een laag muurtje met een zinken afdekking.
static func rand_(p := {}) -> Array:
	var v: Array = []
	for x in p.get("lang", 100):
		for y in 5:
			var rij := y / 2
			Vorm.bx(v, x, y, 0, 1, 1, 3, STEEN[3] if y % 2 == 0 and (x + rij * 2) % 5 == 0 else (STEEN[1] if Ruis.punt((x + rij * 2) / 5, rij, 7) < 0.55 else STEEN[2]))
		Vorm.bx(v, x, 5, -1, 1, 1, 5, Color("#D4DBE4") if x % 24 else Color("#A9B4C6"))
	return _om(v, p)

static func pot_(p := {}) -> Array:
	var v: Array = []
	var z: int = p.get("zaad", 1)
	var m: float = p.get("maat", 1.0)
	Vorm.cil(v, 0, 0, 0, 2.3 * m, roundi(4 * m), Palet.DAKPAN[2], 3.0 * m)
	Vorm.cil(v, 0, roundi(4 * m), 0, 3.3 * m, 1, Palet.DAKPAN[1])
	Vorm.loof(v, 0, 7.5 * m, 0, 3.4 * m, 3.0 * m, 3.4 * m, LOOF.slice(1, 6), {"zaad": z, "ruw": 0.45})
	var bloem: Array = [[Palet.ROZE[1], Palet.ROZE[2]], [Palet.GEEL[1], Palet.GEEL[2]], [Palet.LILA[1], Palet.LILA[2]], [Palet.ROOD[1], Palet.ROOD[2]]][z % 4]
	for i in int(8 * m):
		var a := i * 2.4
		Vorm.bx(v, roundi(cos(a) * 2.6 * m), roundi((8.0 + 2.2 * Ruis.punt(i, 1, z)) * m), roundi(sin(a) * 2.6 * m), 1, 1, 1, bloem[i % 2])
	return v
