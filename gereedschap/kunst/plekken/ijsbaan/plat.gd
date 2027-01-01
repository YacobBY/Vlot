# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat op de ijsbaan plat getekend is: de molen, het wak en de kikker die eronder woont, de hengel, de muts, het spoor in het ijs, de lampjes, de ganzen, rook en damp, en het riet vooraan.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Tex := preload("res://plekken/ijsbaan/texturen.gd")
const H: Array = Palet.HOUT
const S: Array = Tex.SNEEUW
const OOG := Color("#4A3F47")
const WATER := [Color("#6FA3BC"), Color("#4F86A4"), Color("#3E6F8F"), Color("#335C7C"), Color("#2B4C6B")]
const MESSING := [Color("#FFEFB4"), Color("#F5CB66"), Color("#D9A248"), Color("#A97340")]

static func tabel() -> Dictionary:
	return {"molen": molen, "wieken": wieken, "wak": wak, "hengel": hengel, "muts": muts, "krassen": krassen, "lampjes": lampjes, "ganzen": ganzen, "glinster": glinster, "rook": rook, "damp": damp, "riet_": riet_, "wilg_": wilg_, "schaatsers": schaatsers}

static func _stip(img: Image, x: int, y: int, k: Color, t := 1.0) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): return
	if t >= 1.0: img.set_pixel(x, y, k)
	else:
		var c := img.get_pixel(x, y)
		img.set_pixel(x, y, c.lerp(k, t) if c.a > 0.0 else Color(k, t))

## Snijdt weg wat leeg is: dat scheelt beeld.
static func _knip(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y) if r.size.x > 0 else Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), dx, dy)

# ------------------------------------------------------------------ in de verte

## De molen: een achtkant met riet, sneeuw op zijn kap en op de stelling. Ver weg, dus een beetje nevelig.
static func molen(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	var nevel := Color("#FBDCC4") if not nacht else Color("#8F7DAE")
	var riet: Array = [Color("#D9B08E"), Color("#C29279"), Color("#A97A6C"), Color("#8C6463"), Color("#735258")].map(func(k: Color) -> Color: return k.lerp(nevel, 0.22))
	var steen: Array = [Color("#F3D9C4"), Color("#DDB5A4"), Color("#C09390"), Color("#A07B82")].map(func(k: Color) -> Color: return k.lerp(nevel, 0.18))
	var t := Penseel.new(50, 64)
	t.vh([[11, 62], [14, 44], [36, 44], [39, 62]], steen, {"toon": 1, "lijn": false})
	t.vh([[14, 43], [18, 17], [32, 17], [36, 43]], riet, {"toon": 2, "lijn": false})
	t.vh([[14, 43], [18, 17], [22, 17], [20, 43]], riet, {"toon": 3, "lijn": false, "glad": true})
	t.vh([[30, 17], [32, 17], [36, 43], [32, 43]], riet, {"toon": 1, "lijn": false, "glad": true})
	for y in range(20, 43, 4): t.st([[16, y], [34, y]], 1.0, riet, {"toon": 3, "lijn": false, "glad": true, "op": true})
	t.vh([[16, 18], [18, 10], [24, 7], [30, 8], [34, 18]], riet, {"toon": 3, "lijn": false})
	t.vh([[16, 15], [18, 9], [24, 6], [30, 7], [33, 13], [28, 11], [22, 13]], S, {"toon": 0, "lijn": false, "glad": true})
	t.bk(7, 43, 43, 45, riet, {"toon": 4, "lijn": false})
	t.bk(7, 41, 43, 43, S, {"toon": 0, "lijn": false, "glad": true})
	for x in range(8, 43, 5): t.bk(x, 37, x + 1, 42, riet, {"toon": 3, "lijn": false, "glad": true})
	t.bk(7, 37, 43, 38, riet, {"toon": 3, "lijn": false, "glad": true})
	var licht: Array = [Palet.LICHT, Palet.LICHT_D] if nacht else [Color("#FFE7B0"), Color("#F2C98E")]
	for q: Array in [[23, 24], [23, 33], [17, 50], [31, 50]]: t.bk(q[0], q[1], int(q[0]) + 4, int(q[1]) + 5, licht, {"toon": 0, "glad": true})
	t.bk(23, 50, 28, 62, riet, {"toon": 4, "lijn": false})
	t.ov(25, 63, 20, 2.4, S, {"toon": 1, "lijn": false, "glad": true})
	return Art.Plaat.new(t.klaar(), -25, -61)

## De wieken, langzaam draaiend: beeld 0 tot 3 is samen een kwart slag.
static func wieken(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var hout := Color("#8A5F62")
	for y in 64:
		for x in 64:
			for w in 4:
				var q := (Vector2(x + 0.5, y + 0.5) - Vector2(32, 32)).rotated(-(w * PI / 2.0 + k * PI / 8.0 + 0.22))
				if q.x < 1.0 or q.x > 29.0: continue
				if absf(q.y) < 0.75: _stip(img, x, y, hout)
				elif q.x > 6.0 and q.y > 0.0 and q.y < 5.4:
					var lat := int(q.x) % 5 == 0 or q.y > 4.5
					_stip(img, x, y, Color("#B88780") if lat else Color("#FFF1DD"), 1.0 if lat else 0.86)
			if Vector2(x + 0.5 - 32, y + 0.5 - 32).length() < 2.2: _stip(img, x, y, hout.darkened(0.2))
	return Art.Plaat.new(img, -32, -48 - 32)

## Een vlucht ganzen, op weg naar het zuiden. Het doek is zo groot als het beeld.
static func ganzen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(60, 30, false, Image.FORMAT_RGBA8)
	for i in 9:
		var kant := 1 if i % 2 else -1
		var n := (i + 1) / 2
		var x := 12 + n * 6 + (k & 1)
		var y := 12 + n * 3 * (1 if kant > 0 else -1) + int(kant < 0 and n > 0)
		var op := (i + k) % 4 < 2
		var c := Color("#6F6F9C")
		for j in 2: _stip(img, x + j, y, c)
		for s: int in [-1, 1]:
			_stip(img, x + (2 if s > 0 else -1), y + (-1 if op else 0), c, 0.9)
			_stip(img, x + (3 if s > 0 else -2), y + (-2 if op else 1), c, 0.7)
	return _knip(img, 128, 14)

# ------------------------------------------------------------------ het wak

const GAT := [[9, 40], [14, 33], [22, 30], [33, 28], [44, 29], [53, 33], [58, 39], [55, 46], [45, 51], [34, 52], [22, 51], [13, 47]]

static func _schaal(f: float) -> Array: return GAT.map(func(q: Array) -> Array: return [33 + (q[0] - 33) * f, 40 + (q[1] - 40) * f])

## Het wak. doet: "0" leeg, "bel" de bel gaat, "1" een slaperige kikker komt kijken, "2" hij knippert, "3" en "4" hij zwaait.
static func wak(p := {}) -> Art.Plaat:
	var d: String = p.get("doet", "0")
	var t := Penseel.new(76, 64)
	t.schuif = Vector2(4, 0)
	t.vh(_schaal(1.16), S, {"toon": 1, "lijn": false})
	t.vh(_schaal(1.02), [Color("#E8F4F2"), Color("#C4E2E6"), Color("#9CC9D6"), Color("#7FB2C5")], {"toon": 1})
	t.vh(_schaal(0.97).map(func(q: Array) -> Array: return [q[0], q[1] + 3.0]), WATER, {"toon": 3, "glad": true, "op": true})
	t.vh(_schaal(0.72).map(func(q: Array) -> Array: return [q[0], q[1] + 4.0]), WATER, {"toon": 2, "glad": true, "lijn": false, "op": true})
	for q: Array in [[20, 41, 28], [38, 38, 47], [26, 47, 36], [42, 46, 50]]: t.st([[q[0], q[1]], [q[2], q[1]]], 1.0, WATER, {"toon": 0, "lijn": false, "glad": true})
	# het laddertje
	for x: int in [14, 22]: t.st([[x + 2, 42 + (x - 14) / 4], [x - 1, 16 + (x - 14) / 4]], 2.2, H, {"toon": 2})
	for y: int in [20, 27, 34]: t.st([[13.6 + (y - 19) * 0.1, y], [22.0 + (y - 19) * 0.1, y + 2]], 1.8, H, {"toon": 1})
	t.bk(11, 14, 15, 16, S, {"toon": 0, "glad": true, "lijn": false})
	t.bk(19, 16, 23, 18, S, {"toon": 0, "glad": true, "lijn": false})
	if d in ["1", "2", "3", "4"]:
		t.schuif = Vector2(0, 0)
		_kikker(t, d)
		t.schuif = Vector2(4, 0)
	# de voorste rand gaat over de kikker heen
	t.vh([[10, 47], [13, 47], [22, 50.6], [34, 52], [45, 50.6], [55, 46], [58, 42], [63, 45], [57, 51], [46, 56], [34, 58], [20, 56], [9, 51]], S, {"toon": 1, "lijn": false})
	t.st([[14, 48], [22, 51], [34, 52.5], [45, 51], [54, 47]], 1.0, [Color("#BBDDE0")], {"toon": 0, "lijn": false, "glad": true})
	if d in ["3", "4"]:
		t.schuif = Vector2(0, 0)
		_hand(t, d)
		t.schuif = Vector2(4, 0)
	for q: Array in [[6, 34, 3.4], [61, 31, 2.8], [3, 41, 2.2], [66, 48, 2.6]]: t.ov(q[0], q[1], q[2], float(q[2]) * 0.62, S, {"toon": 1})
	# de bel, aan een haakje
	t.schuif = Vector2.ZERO
	t.st([[4, 60], [4, 36], [6, 33], [10, 33], [11, 36]], 1.6, [Color("#7C8199"), Color("#61657F"), Color("#4B4E68")], {"toon": 1})
	var s := 2.0 if d == "bel" else 0.0
	t.vh([[9 + s * 0.3, 36], [13 + s * 0.3, 36], [15 + s, 43], [7 + s, 43]], MESSING, {"toon": 1})
	t.ov(11 + s * 1.4, 44, 1.2, 1.2, MESSING, {"toon": 3, "lijn": false})
	if d == "bel": for q: Array in [[18, 36], [20, 38], [19, 41], [4, 34], [3, 38]]: t.stip([[q[0], q[1]]], Color("#FFF6DC"))
	return Art.Plaat.new(t.klaar(), -37, -41)

static func _kikker(t: Penseel, d: String) -> void:
	var g: Array = [Color("#DDE9A2"), Color("#BFD986"), Color("#9CC477"), Color("#7AA769"), Color("#5C8A62"), Color("#466E58")]
	t.ov(40, 47, 11.5, 7.0, g, {"toon": 3})
	for i in 7: t.vh([[29.5 + i * 3.2, 42.5 + absf(i - 3) * -0.4], [32.7 + i * 3.2, 42.5 + absf(i - 2) * -0.4], [32.7 + i * 3.2, 48], [29.5 + i * 3.2, 48]], Palet.ROOD if i % 2 else Palet.GEEL, {"toon": 2 if i % 2 else 1, "lijn": false, "glad": true})
	t.ov(40, 36, 12.0, 7.6, g, {"bol": true, "toon": 2})
	for x: float in [33.5, 46.5]:
		t.ov(x, 29, 4.6, 4.6, g, {"toon": 2})
		t.ov(x, 29.4, 3.2, 3.2, [Color("#FFFDF0")], {"toon": 0, "glad": true})
		if d == "2": t.ov(x, 29.2, 3.4, 3.4, g, {"toon": 3, "glad": true, "lijn": false})
		else:
			t.ov(x + 0.5, 30.4, 1.9, 1.9, [OOG], {"toon": 0, "glad": true, "lijn": false})
			t.stip([[int(x + 1), 29]], Color.WHITE)
			if d == "1":                                                 # nog half in slaap
				for yy in range(25, 30): for xx in range(int(x - 3), int(x + 4)): if Vector2(xx + 0.5 - x, yy + 0.5 - 29.4).length() < 3.4: t.stip([[xx, yy]], g[1] if yy < 29 else g[4])
	t.st([[33, 38], [37, 40], [43, 40], [47, 38]], 1.0, [g[5]], {"toon": 0, "glad": true, "lijn": false})
	for x: int in [31, 48]: t.ov(x, 37, 1.8, 1.1, [Color("#EDB0A0")], {"toon": 0, "glad": true, "lijn": false})
	for x: int in [28, 52]: for i in 3: t.ov(x + i * 1.9 - 1.9, 50.5, 1.2, 1.5, g, {"toon": 1, "lijn": i == 1})

static func _hand(t: Penseel, d: String) -> void:
	var g: Array = [Color("#DDE9A2"), Color("#BFD986"), Color("#9CC477"), Color("#7AA769"), Color("#5C8A62")]
	var x := 56.0 if d == "3" else 59.5
	t.st([[51, 47], [x, 36]], 3.0, g, {"toon": 2})
	for i in 3: t.ov(x - 2.4 + i * 2.5, 33.4 - (1.0 if i == 1 else 0.0), 1.3, 1.9, g, {"toon": 1})

## De hengel staat in een hoopje sneeuw, met zijn lijn in het wak. beeld 1: beet! 2: hij buigt helemaal door.
static func hengel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(64, 84)
	var tip: Vector2 = [Vector2(25, 12), Vector2(23, 19), Vector2(22, 30)][k]
	t.ov(50, 78, 12, 5.0, S, {"toon": 1, "lijn": false})
	t.st([[44, 78], [44, 58], [41, 54]], 2.0, H, {"toon": 4})
	t.st([[44, 58], [48, 54]], 2.0, H, {"toon": 4})
	t.slinger([[58, 72], [45, 56], [34, 35 + k * 2.0], [tip.x, tip.y]], 1.8, H, {"toon": 1})
	t.st([[58, 72], [51, 63.5]], 3.0, [Color("#D98B62"), Color("#BE6A4F"), Color("#9A5249")], {"toon": 1})
	t.st([[tip.x, tip.y], [tip.x - 1, 56]], 0.8, [Color("#F6F7F4")], {"toon": 0, "lijn": false, "glad": true})
	if k < 2:
		t.ov(tip.x - 1, 56 + k * 2, 2.0, 2.4, Palet.ROOD, {"toon": 2})
		t.ov(tip.x - 1, 54.4 + k * 2, 1.6, 1.0, [Color("#FFFDF6")], {"toon": 0, "lijn": false, "glad": true})
	if k > 0: for q: Array in [[15, 58], [18, 60], [27, 60], [30, 58], [19, 55], [26, 55]]: t.stip([[q[0], q[1]], [int(q[0]) + 1, q[1]]], Color("#DDF1F1"))
	# een emmer met een staart eruit
	t.vh([[51, 66], [62, 66], [60.5, 78], [52.5, 78]], Palet.BLAUW, {"toon": 2})
	t.ov(56.5, 66, 5.6, 1.7, Palet.BLAUW, {"toon": 4})
	t.vh([[55, 66], [57, 60], [53.6, 55.5], [57.6, 57.5], [61.4, 54.5], [59, 60], [59, 66]], Palet.HERFST, {"toon": 2})
	return Art.Plaat.new(t.klaar(), -44, -77)

# ------------------------------------------------------------------ de muts

## Een gebreide muts die iemand verloren heeft. beeld 1: hij gaat een stukje omhoog, en er kijkt iemand onderuit. 2 en 3: hij loopt.
static func muts(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(38, 46)
	var y: float = [0.0, -5.0, -6.0, -5.0][k]
	var x: float = [0.0, 0.0, 3.0, -2.0][k]
	t.schuif = Vector2(0, 10)
	if k > 0:
		t.ov(18 + x, 30, 8.0, 3.6, Palet.GROT, {"toon": 5, "glad": true})
		for s: int in [-3, 3]: t.ov(18 + x + s, 29.4, 1.7, 1.8, [Color("#FFFDF0")], {"toon": 0, "lijn": false, "glad": true})
		for s: int in [-3, 3]: t.ov(18.4 + x + s, 29.6, 0.8, 1.0, [OOG], {"toon": 0, "lijn": false, "glad": true})
		for s: int in [-5, 5]: t.ov(18 + x + s + (1 if k == 2 else 0), 33, 2.0, 1.3, Palet.ROZE, {"toon": 2})
	t.schuif = Vector2(x, y + 10.0)
	var wol: Array = [[Color("#9ED8CB"), Color("#74BBAF"), Color("#569C95"), Color("#427E7D")], [Color("#FFF8E2"), Color("#F8E8C6"), Color("#E2CBA8"), Color("#C3A98C")], [Color("#FFDD8E"), Color("#F5BE5E"), Color("#D9984C"), Color("#AF7444")]]
	t.vh([[6, 28], [7, 19], [11, 12], [17, 9], [24, 11], [29, 18], [30, 28]], wol[0], {"toon": 1})
	for q: Array in [[21.5, 1], [16.5, 2]]:
		t.slinger([[4, q[0]], [12, float(q[0]) + 2.2], [24, float(q[0]) + 2.2], [32, q[0]]], 2.6, wol[q[1]], {"toon": 1, "lijn": false, "glad": true, "op": true})
	t.bk(4, 25, 32, 31, wol[1], {"toon": 1, "rond": 2.4})
	for i in 7: t.st([[7 + i * 4, 26], [7 + i * 4, 30]], 0.9, wol[1], {"toon": 2, "lijn": false, "glad": true})
	t.ov(17, 7, 4.6, 4.4, wol[2], {"toon": 1, "bol": true})
	for q: Array in [[13, 4], [20, 4], [14, 10], [21, 9], [17, 2]]: t.stip([[q[0], q[1]]], wol[2][0])
	return Art.Plaat.new(t.klaar(), -18, -41)

# ------------------------------------------------------------------ op het ijs

const SPOOR := [[62, 246], [78, 228], [104, 219], [132, 223], [150, 240], [147, 262], [124, 277], [96, 278], [76, 266], [77, 249], [95, 238], [118, 239], [131, 251], [122, 264], [104, 264], [100, 254], [110, 250]]

## Het spoor van een schaats: elk beeld een stuk verder. Het doek is zo groot als het beeld.
static func krassen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var c := Curve2D.new()
	for i in SPOOR.size():
		var a := Vector2(SPOOR[maxi(0, i - 1)][0], SPOOR[maxi(0, i - 1)][1])
		var z := Vector2(SPOOR[mini(SPOOR.size() - 1, i + 1)][0], SPOOR[mini(SPOOR.size() - 1, i + 1)][1])
		c.add_point(Vector2(SPOOR[i][0], SPOOR[i][1]), (a - z) / 6.0, (z - a) / 6.0)
	var img := Image.create_empty(120, 96, false, Image.FORMAT_RGBA8)
	var hoek := Vector2(50, 194)
	var lang := c.get_baked_length()
	var tot: float = lang * [0.26, 0.52, 0.78, 1.0][k]
	for i in int(tot * 2.0):
		var q := c.sample_baked(i / 2.0) - hoek
		_stip(img, int(q.x), int(q.y) + 1, Color("#5B90A9"), 0.34)
	for i in int(tot * 2.0):
		var q := c.sample_baked(i / 2.0) - hoek
		_stip(img, int(q.x), int(q.y), Color("#FFFFFF"))
		if i % 46 < 30: _stip(img, int(q.x), int(q.y) - 1, Color("#F4FBFA"), 0.75)
	var eind := c.sample_baked(tot) - hoek                                  # een wolkje slijpsel waar de schaats is
	for i in 12: _stip(img, int(eind.x + (Ruis.punt(i, 1, k) - 0.3) * 12.0), int(eind.y + (Ruis.punt(i, 2, k) - 0.5) * 6.0), Color("#FFFFFF"), 0.9)
	return _knip(img, int(hoek.x), int(hoek.y))

static func _lijn(t: float, n: int) -> Vector2:
	if n == 0: return Vector2(lerpf(74, 262, t), lerpf(130, 88, t) + sin(PI * t) * 34.0)
	return Vector2(lerpf(-4, 40, t), lerpf(112, 124, t) + sin(PI * t) * 9.0)

## Een snoer lampjes van de tent naar de paal. Aan: ze geven licht, en het ijs geeft het terug.
static func lampjes(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var img := Image.create_empty(270, 180, false, Image.FORMAT_RGBA8)
	for n in 2:
		for i in 700:
			var q := _lijn(i / 699.0, n)
			_stip(img, int(q.x), int(q.y) - 60, Color("#6B6583"))
		var m := 15 if n == 0 else 4
		for i in m:
			var q := _lijn((i + 0.6) / m, n)
			var x := int(q.x)
			var y := int(q.y) - 59
			var verf: Array = [Palet.ROOD[1], Palet.GEEL[2], Palet.MINT[2], Palet.BLAUW[2], Palet.HERFST[2]]
			if aan:
				for dy in range(-7, 11): for dx in range(-8, 9):
					var d := Vector2(dx, dy - 2).length()
					if d < 8.0 and (d < 4.5 or (dx + dy) % 2 == 0): _stip(img, x + dx, y + dy, Palet.LICHT_D, 0.34 if d < 4.5 else 0.20)
			_stip(img, x, y, Color("#4F4A68"))
			for dy in range(1, 5): for dx in range(-1, 2):
				if dy == 4 and dx != 0: continue
				_stip(img, x + dx, y + dy, (Palet.LICHT if dx >= 0 and dy < 4 else Palet.LICHT_D) if aan else (Color(verf[i % 5]).lightened(0.3) if dx == 1 and dy == 1 else Color(verf[i % 5]).darkened(0.12 if dx < 0 else 0.0)))
	return _knip(img, 0, 60)

static func glinster(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 190, false, Image.FORMAT_RGBA8)
	for i in 14:
		if (i + k) % 4 > 1: continue
		var x := 16 + Ruis.heel(i, 1, 9) % 240
		var y := 20 + Ruis.heel(i, 2, 9) % 160
		var wit := Color("#FFFFFF")
		_stip(img, x, y, wit)
		if (i + k) % 4 == 0: for q: Array in [[1, 0], [-1, 0], [0, 1], [0, -1]]: _stip(img, x + q[0], y + q[1], wit, 0.55)
	return _knip(img, 0, 165)

static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(44, 64, false, Image.FORMAT_RGBA8)
	var wit := Color("#FFF7F0")
	var schaduw := Color("#DCD3E2")
	if p.get("kring", false):
		for y in 64: for x in 44:
			var d := Vector2((x - 24) / 11.0, (y - 30) / 7.0).length()
			if d < 1.0 and d > 0.56: _stip(img, x, y, wit if x + (30 - y) > 23 else schaduw, 0.95)
		return Art.Plaat.new(img, -16, -62)
	for i in 6:
		var t := (i + k / 4.0) / 6.0
		var r := 1.6 + sin(t * PI) * 4.0 * (0.6 + t * 0.7)
		var m := Vector2(16 + t * t * 20.0 + sin(i * 2.1 + t * 3.0) * 1.6, 61 - t * 56.0)
		for y in 64: for x in 44:
			var d := Vector2(x - m.x, y - m.y).length()
			if d < r: _stip(img, x, y, wit if (x - m.x) * 0.7 - (y - m.y) > -r * 0.35 else schaduw, 0.95 if t < 0.55 else (0.75 if t < 0.8 else 0.45))
	return Art.Plaat.new(img, -16, -62)

static func damp(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(26, 44, false, Image.FORMAT_RGBA8)
	for s in 3:
		for y in range(0, 40 - s * 8):
			var t := 1.0 - y / (40.0 - s * 8)
			var x := 8.0 + s * 5.0 + sin(y * 0.24 + k * PI / 2.0 + s * 1.9) * (1.0 + y * 0.06)
			if t < 0.06: continue
			for dx in 2 if t > 0.4 else 1: _stip(img, int(x) + dx, 42 - y, Color("#FFF8F0"), 0.80 * t + 0.1)
	return Art.Plaat.new(img, -12, -42)

## Riet vooraan, met sneeuw op de pluimen.
static func riet_(p := {}) -> Art.Plaat:
	var z: int = p.get("zaad", 1)
	var kort: bool = p.get("kort", false)
	var img := Image.create_empty(84, 84, false, Image.FORMAT_RGBA8)
	var kl: Array = [Color("#F3D59C"), Color("#DDB276"), Color("#C0905F"), Color("#9A6E50")]
	for i in 26:
		var x := 8.0 + i * 2.7 + Ruis.punt(i, 1, z) * 3.0
		var hoog := (20.0 if kort else 32.0) + Ruis.punt(i, 2, z) * (20.0 if kort else 32.0)
		var buig := (Ruis.punt(i, 3, z) - 0.5) * 13.0 + 3.0
		var top := Vector2(x + buig, 80 - hoog)
		for j in int(hoog * 2.0):
			var t := j / (hoog * 2.0)
			var q := Vector2(x + buig * t * t, 80 - hoog * t)
			_stip(img, int(q.x), int(q.y), kl[1 + i % 2] if t > 0.25 else kl[3])
			if i % 3 == 0: _stip(img, int(q.x) + 1, int(q.y), kl[0] if t > 0.4 else kl[2])
		if i % 2 == 0:                                                   # een blad dat knikt
			for j in 20:
				var t := j / 19.0
				_stip(img, int(x + buig * 0.3 + t * 9.0), int(80 - hoog * 0.55 - sin(t * 2.6) * 6.0), kl[1])
		if i % 3 != 1:                                                   # de pluim, met een kapje sneeuw
			for dy in range(-5, 6):
				var half := 2.3 * sqrt(maxf(0.0, 1.0 - dy * dy / 30.0))
				for dx in range(-3, 4): if absf(dx) <= half: _stip(img, int(top.x) + dx, int(top.y) + dy, kl[3] if dx < 0 and dy > 0 else (kl[2] if (dx + dy) % 2 else kl[1]))
			for dx in range(-2, 3): for dy in 3: if absi(dx) + dy < 4: _stip(img, int(top.x) + dx, int(top.y) - 6 + dy, S[0] if dx >= 0 else S[2])
	for x in 84:                                                         # de sneeuw waar het in staat
		var r := (x - 42.0) / 42.0
		var hg := 9.0 * sqrt(maxf(0.0, 1.0 - r * r)) + Ruis.vlek(x, 2.0, 7.0, z) * 3.0
		for y in range(int(82 - hg), 84): _stip(img, x, y, S[3] if y < int(82 - hg) + 1 and x < 30 else (S[1] if Ruis.vlek(x, y * 2.0, 8.0, z) > 0.4 else S[2]))
	return Art.Plaat.new(img, -42, -80)

## Een knotwilg in de winter: een stam met een knoest, dunne takken recht omhoog, en sneeuw in zijn haar.
static func wilg_(p := {}) -> Art.Plaat:
	var m: float = p.get("maat", 1.0)
	var z: int = p.get("zaad", 1)
	var nacht: bool = p.get("nacht", false)
	var nevel := Color("#FBDCC4") if not nacht else Color("#8F7DAE")
	var ver := clampf((1.0 - m) * 0.55, 0.0, 0.4)
	var schors: Array = [Color("#C39A82"), Color("#9B7468"), Color("#7C5B5A"), Color("#64494F")].map(func(k: Color) -> Color: return k.lerp(nevel, ver))
	var twijg: Array = [Color("#E0946A"), Color("#B96F57"), Color("#935752")].map(func(k: Color) -> Color: return k.lerp(nevel, ver))
	var b := int(70 * m) + 12
	var h := int(84 * m) + 8
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var cx := b / 2.0
	var knoest := Vector2(cx, h - 30.0 * m)
	for i in 21:                                                         # de takken: een waaier
		var a := lerpf(-0.72, 0.72, i / 20.0) + (Ruis.punt(i, 1, z) - 0.5) * 0.12
		var lang := (34.0 + 12.0 * Ruis.punt(i, 2, z)) * m * (1.0 - absf(a) * 0.22)
		for j in int(lang * 1.6):
			var t := j / (lang * 1.6)
			var q := knoest + Vector2(sin(a * (0.75 + t * 0.35)) * (4.0 * m + lang * t), -cos(a) * (3.0 * m + lang * t))
			_stip(img, int(q.x), int(q.y), twijg[1 if i % 3 else 2] if t < 0.6 else twijg[0 if a > -0.1 else 1])
	for y in range(int(knoest.y), h):                                      # de stam
		var t := (y - knoest.y) / (h - knoest.y)
		var half := (4.0 + 1.4 * absf(t - 0.5) * 2.0) * m
		for x in range(int(cx - half), int(cx + half) + 1):
			var u := (x + 0.5 - cx) / half
			_stip(img, x, y, schors[0] if u > 0.5 else (schors[3] if u < -0.45 else (schors[2] if (x * 3 + y / 3) % 4 == 0 else schors[1])))
	var r := 6.4 * m
	for y in range(int(knoest.y - r), int(knoest.y + r * 0.7)):
		for x in range(int(cx - r * 1.1), int(cx + r * 1.1) + 1):
			var d := Vector2((x + 0.5 - cx) / 1.1, y + 0.5 - knoest.y).length()
			if d > r * (0.88 + 0.16 * Ruis.punt(x / 2, y / 2, z)): continue
			var l := (x - cx) * 0.6 - (y - knoest.y)
			_stip(img, x, y, S[0] if y < knoest.y - r * 0.25 and Ruis.punt(x, y / 2, z) < 0.86 else (schors[1] if l > 0.0 else schors[3]))
	for x in range(int(cx - 7 * m), int(cx + 8 * m)): for y in range(h - int(2.4 * m) - 1, h): _stip(img, x, y, S[1])
	return Art.Plaat.new(img, -int(cx), -h + 2)

## Heel in de verte: drie schaatsers op de vaart, heen en weer.
static func schaatsers(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(44, 30, false, Image.FORMAT_RGBA8)
	var gang: int = [0, 1, 2, 3, 2, 1][k]
	for q: Array in [[20 + gang * 2, 8, 0, Color("#B4594F")], [24 - gang * 2, 14, 1, Color("#4E6E98")], [10 + gang * 3, 25, 0, Color("#5B7F68")]]:
		var x: int = q[0]
		var y: int = q[1]
		var groot := y > 20
		var lijf: Color = q[3]
		var n := 4 if groot else 3
		for j in n: for i in 2: _stip(img, x + i, y - 2 - j, lijf if i == 0 else lijf.lightened(0.18))
		for i in 2: _stip(img, x + i, y - 2 - n, Color("#F0CDB4"))
		if groot: for i in 2: _stip(img, x + i, y - 3 - n, Color("#EDB952"))
		var been := k % 2
		_stip(img, x - been, y - 1, Color("#54506E"))
		_stip(img, x + 1 + been, y - 1, Color("#54506E"))
		_stip(img, x - 1 - been, y, Color("#54506E"))
		_stip(img, x + 2 if been else x + 1, y, Color("#54506E"))
		_stip(img, x + (2 if q[2] == 0 else -1), y - 3, lijf)
	return Art.Plaat.new(img, -22, -16)
