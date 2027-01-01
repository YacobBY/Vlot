# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het schoolplein: de school met haar bel, de klimboom met een touw, het witte hek met een poortje, de bal, het springtouw en de blaadjes die ronddraaien.
## De school staat met haar gevel naar +x (rechtsonder); z loopt langs de gevel, naar linksonder.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const WIT := Palet.WITHOUT
const OOG := Color("#4A3F47")

static func tabel() -> Dictionary:
	return {"school": school, "bel": bel, "hekje": hekje, "poortje": poortje, "klimboom": klimboom, "touw": touw, "hol": hol, "plof": bal, "springtouw": springtouw, "bladeren": bladeren, "vlieger": vlieger, "dakbal": dakbal}

const L := 62                    ## zo lang is de gevel
const H := 27                    ## tot de goot
const D := 24
const DEUR := 9                  ## hier begint de deur

static func _steen(z: int, y: int) -> Color:
	if y < 4: return Palet.ROTS[2] if (y == 3 or posmod(z, 9) == 0) else Palet.ROTS[1]
	var rij := floori(y / 2.0)
	if Ruis.vlek(z + 40, y * 1.3, 9.0, 4) < 0.25: return Palet.BAKSTEEN[1].lerp(Palet.BAKSTEEN[2], 0.5)
	return Palet.BAKSTEEN[2] if posmod(y, 2) == 0 and Ruis.punt(floori((z + (2 if rij & 1 else 0)) / 4.0), rij, 2) < 0.30 else Palet.BAKSTEEN[1]

static func _glas(i: int, j: int) -> Color: return Palet.BLAUW[0] if posmod(i + j, 9) in [0, 1, 3] else Palet.BLAUW[1].lerp(Palet.MINT[0], 0.35)

## Hoe breed de klokgevel boven de deur is, `y` boven de goot.
static func _gevel(y: int) -> int: return [10, 10, 10, 10, 9, 8, 8, 8, 8, 8, 8, 8, 8, 7, 6, 5, 4, 2][clampi(y, 0, 17)]

static func school(_p := {}) -> Array:
	var v: Array = []
	for z in L: for y in H: v.append({"x": 0, "y": y, "z": z, "k": _steen(z, y) if y < H - 3 else WIT[0 if y == H - 3 else 1]})
	for y in H: for j in 2: v.append({"x": 0, "y": y, "z": j, "k": WIT[1] if posmod(y, 6) < 4 or j == 0 else _steen(j, y)})      # hoekblokken
	for x in range(-D, 0): for y in H + mini(D + x, -x): v.append({"x": x, "y": y, "z": 0, "k": _steen(x + 60, y)})
	# het dak: pannen, met een goot
	for k in range(0, D / 2 + 4):
		for z in range(-2, L + 2):
			var pan: Color = Palet.DAKPAN[3] if k % 3 == 2 else Palet.DAKPAN[1 + Ruis.heel(z / 3 + 20, k / 3, 3) % 2]
			if Ruis.vlek(z, k * 1.5, 7.0, 6) > 0.74: pan = Palet.DAKPAN[3] if k % 3 == 2 else Palet.DAKPAN[2].lerp(Palet.MOS[2], 0.45)
			v.append({"x": 3 - k, "y": H - 1 + k, "z": z, "k": pan})
	Vorm.bx(v, -D / 2 - 1, H + D / 2 + 3, -2, 3, 1, L + 4, Palet.DAKPAN[3])
	Vorm.bx(v, 3, H - 3, -2, 2, 2, L + 4, WIT[2])
	Vorm.bx(v, 4, H - 1, -2, 1, 1, L + 4, WIT[1])
	# de klokgevel boven de deur, met een poortje waar de bel in hangt
	var m := DEUR + 6
	for y in 18:
		var w := _gevel(y)
		for z in range(-w, w + 1):
			var rand := absi(z) >= w - 1 or y == 17
			var open := Vector2(z, maxf(0.0, y - 9)).length() < 4.6 and y > 2
			var boog := Vector2(z, maxf(0.0, y - 9)).length() < 6.0 and y > 1
			for x in ([1, 2, 3, 4] if not open else [1]): v.append({"x": x, "y": H + y - 1, "z": m + z, "k": Color("#6B5A72") if open else WIT[0] if rand or boog else _steen(z + 30, y + 31)})
	Vorm.bx(v, 1, H + 17, m - 2, 4, 2, 5, WIT[1])
	Vorm.ell(v, 2, H + 20, m, 1.6, 1.6, 1.6, Palet.GEEL[2])
	# de deur: twee groene helften met ruitjes, en een trapje
	Vorm.bx(v, 1, 0, DEUR - 1, 1, 23, 15, WIT[0])
	for z in 13: for y in 21:
		var k: Color = Palet.NAALD[3]
		if z == 6: k = Palet.NAALD[5]
		elif y > 16: k = _glas(z, y) if y < 20 and posmod(z, 4) != 2 else WIT[0]
		elif y > 8 and y < 15 and posmod(z, 7) in [1, 2, 4, 5]: k = _glas(z, y)
		elif y > 2 and y < 7 and posmod(z, 7) in [1, 2, 3, 4]: k = Palet.NAALD[2]
		v.append({"x": 2, "y": y, "z": DEUR + z, "k": k})
	for z in [5, 7]: Vorm.bx(v, 3, 7, DEUR + z, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, 1, 0, DEUR - 3, 7, 1, 19, Palet.STEEN[1])
	Vorm.bx(v, 1, 1, DEUR - 2, 4, 1, 17, Palet.STEEN[0])
	# twee hoge ramen: erachter is het klaslokaal
	for z0: int in [29, 47]:
		Vorm.bx(v, 1, 7, z0 - 1, 1, 17, 14, WIT[0])
		for z in 12: for y in 15:
			if z == 5 or z == 6 or y == 9: continue
			var k := _glas(z, y)
			if z0 == 29 and y < 7 and y > 1 and z > 6: k = Palet.WATER[3] if y < 6 else WIT[1]                     # het aquarium
			if z0 == 29 and y in [3, 4] and z in [8, 9]: k = Palet.HERFST[2]
			if z0 == 47 and y < 6 and absi(z - 3) < 6 - y and z < 5: k = Palet.GRAS[4]
			v.append({"x": 2 if k != WIT[0] else 1, "y": 8 + y, "z": z0 + z, "k": k})
		Vorm.bx(v, 1, 6, z0 - 2, 3, 1, 16, WIT[1])
		for z in range(z0 + 1, z0 + 11, 3): Vorm.loof(v, 3, 8, z, 1.8, 1.9, 1.8, Palet.LOOF, {"zaad": z}); v.append({"x": 4, "y": 9, "z": z, "k": [Palet.ROZE[2], Palet.GEEL[1], Palet.ROOD[1]][z % 3]})
	return v

## De bel in de gevel, als tekening: in blokjes wordt hij een trapje. beeld 0: stil, 1 en 2: hij luidt.
static func bel(p := {}) -> Art.Plaat:
	var a: float = [0.0, 0.34, -0.34][p.get("beeld", 0)]
	return _plaat(40, 36, func(img: Image) -> void:
		var breed := func(y: float) -> float: return 2.6 + 4.6 * sqrt(clampf(y / 7.0, 0.0, 1.0)) + 5.0 * pow(clampf((y - 9.0) / 11.0, 0.0, 1.0), 2.0)
		for laag in 2:                                                # eerst de rand, dan de bel
			for y in 36: for x in 40:
				var q := (Vector2(x + 0.5, y + 0.5) - Vector2(20, 4)).rotated(a)
				var ruim := 1.0 if laag == 0 else 0.0
				if Vector2(q.x, q.y - 22.0).length() < 2.6 + ruim: _stip(img, x, y, Color("#5F4E5C") if laag == 0 else Palet.STEEN[4])
				if q.y < 2.0 - ruim or q.y > 20.5 + ruim or absf(q.x) > float(breed.call(q.y - 2.0)) + ruim: continue
				var u: float = q.x / float(breed.call(q.y - 2.0))
				var k: Color = Palet.GEEL[1] if u > 0.28 and u < 0.62 else Palet.GEEL[2] if u > -0.25 else Palet.GEEL[3] if u > -0.66 else Palet.GEEL[4]
				if q.y > 17.6: k = Palet.GEEL[3] if u > -0.2 else Palet.GEEL[4]
				if q.y > 16.4 and q.y <= 17.6: k = Palet.GEEL[0] if u > 0.1 else Palet.GEEL[2]
				_stip(img, x, y, Color("#8A5F45") if laag == 0 else k)
		for y in range(0, 6): for x in range(13, 28): _stip(img, x, y, Palet.HOUT[6] if y in [0, 5] or x in [13, 27] else Palet.HOUT[3] if y == 1 else Palet.HOUT[4]), -42, -62)

# ------------------------------------------------------------------ het hek

## Een wit hek langs x. lang, en `om` voor langs z.
static func hekje(p := {}) -> Array:
	var v: Array = []
	var l: int = p.get("lang", 20)
	for y in [4, 9]: Vorm.bx(v, 0, y, 0, l, 1, 1, WIT[1])
	for x in range(1, l, 4):
		var hoog := 12 + int(Ruis.punt(x, 1, 5) > 0.75)
		Vorm.bx(v, x, 0, 1, 2, hoog, 1, WIT[0] if Ruis.punt(x, 2, 5) > 0.3 else WIT[1])
		v.append({"x": x, "y": hoog, "z": 1, "k": WIT[0]})
	return Vorm.draai(v) if p.get("om", false) else v

## Het poortje: twee palen met een bol erop, en een deurtje. beeld 0 dicht, 1 op een kier, 2 open.
static func poortje(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var l := 15
	for x in [-2, l]:
		Vorm.bx(v, x, 0, -1, 3, 16, 3, WIT[1])
		Vorm.bx(v, x, 15, -1, 3, 1, 3, WIT[0])
		Vorm.ell(v, x + 1, 18, 0, 2.2, 2.2, 2.2, Palet.ROOD[2])
	for i in l - 1:
		var q: Vector2i = [Vector2i(1 + i, 0), Vector2i(1 + roundi(i * 0.72), -roundi(i * 0.70)), Vector2i(1 + roundi(i * 0.10), -i)][k]
		for y in range(1, 13):
			var plank := posmod(i, 4) in [1, 2]
			if y in [3, 9] or (plank and y < 12 - absi(i - 6) / 3) or absi(roundi(3 + i * 0.46) - y) < 1: v.append({"x": q.x, "y": y, "z": q.y, "k": WIT[0] if plank else WIT[1]})
	var s: Vector2i = [Vector2i(l - 3, 1), Vector2i(10, -8), Vector2i(3, -l + 3)][k]
	Vorm.bx(v, s.x, 8, s.y, 1, 2, 1, Palet.GEEL[3])
	return v

# ------------------------------------------------------------------ de klimboom

const SCHORS := [Color("#C29A6E"), Color("#A98259"), Color("#8D6A4B"), Color("#735541")]
const KRUIN := [Color("#F3EFA4"), Color("#DCE58F"), Color("#BBD57F"), Color("#98C177"), Color("#79AA6F"), Color("#5D8F69"), Color("#477563")]
const GOUD := [Color("#FFF0B0"), Color("#FBD985"), Color("#F2BD6A"), Color("#DF9E5C"), Color("#C07F56"), Color("#9C6752")]

## Een oude boom met plankjes op zijn stam, een gat waar iemand in woont, en een dikke tak opzij waar het touw aan hangt.
static func klimboom(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 8.6, 2, SCHORS[2])
	Vorm.cil(v, 0, 2, 0, 7.2, 3, SCHORS[2])
	Vorm.cil(v, 0, 5, 0, 6.2, 34, SCHORS[2], 4.8)
	for q in [[10, 4], [5, 11], [-8, 7], [9, -5]]: Vorm.tak(v, Vector3(q[0] * 0.4, 5, q[1] * 0.4), Vector3(q[0] * 1.2, 0, q[1] * 1.2), 1.4, SCHORS[2])
	Vorm.tak(v, Vector3(-2, 22, 2), Vector3(-9, 27, 9), 2.2, SCHORS[2])
	Vorm.tak(v, Vector3(-9, 27, 9), Vector3(-17, 29, 17), 1.5, SCHORS[2])
	Vorm.tak(v, Vector3(-12, 28, 12), Vector3(-13, 35, 9), 1.0, SCHORS[2])
	Vorm.tak(v, Vector3(2, 30, 0), Vector3(12, 42, -3), 2.0, SCHORS[2])
	for i in v.size():
		var q: Dictionary = v[i]
		var r := Ruis.punt(int(q["x"]) - int(q["z"]) * 3, int(q["y"]) / 5, 3)
		q["k"] = SCHORS[1 if r > 0.70 else (3 if r < 0.28 else 2)]
	for q in v:                                                      # het gat, aan de kant van +x
		var d := Vector2(q["z"] / 3.4, (q["y"] - 19) / 4.4).length()
		if q["x"] > 2 and d < 1.4: q["k"] = Color("#4E3B45") if d < 1.0 else SCHORS[0]
	for i in 5: Vorm.bx(v, -4 + i % 2, 4 + i * 6, 6 if i < 4 else 5, 8, 2, 2, Palet.HOUT[1 + i % 2])            # de plankjes, aan de kant van +z
	for i in 5: for x in [-2, 2]: v.append({"x": x + i % 2, "y": 5 + i * 6, "z": 8 if i < 4 else 7, "k": Palet.STEEN[5]})
	for q in [[0, 49, 0, 14.0, 11.0, 0], [13, 45, -4, 10.0, 8.5, 0], [3, 43, 11, 9.5, 6.5, 1], [11, 45, 9, 10.0, 8.0, 0], [-9, 48, 0, 10.0, 8.0, 0], [4, 58, -2, 11.0, 8.0, 0], [-5, 55, 3, 9.0, 7.0, 1], [7, 53, 8, 9.0, 7.0, 0]]:
		Vorm.loof(v, q[0], q[1], q[2], q[3], q[4], q[3], GOUD if q[5] == 1 else KRUIN, {"zaad": 3 + int(q[0]), "licht": 0.05 * (q[1] - 47) / 6.0})
	return v

## Het touw met een knoop en een rood plankje, aan de tak: een tekening, want in blokjes wordt het een paal. beeld 0 hangt, 1 en 2 zwaaien. Het voetpunt is waar hij aan de tak zit.
static func touw(p := {}) -> Art.Plaat:
	var s: float = [0.0, 13.0, -13.0][p.get("beeld", 0)]
	return _plaat(60, 62, func(img: Image) -> void:
		var donker := Color("#6E5547")
		var pad := []
		for y in range(3, 47): pad.append(Vector2i(30 + roundi(s * pow((y - 3) / 44.0, 1.7) + 0.9 * sin(y * 0.16)), y))
		for q: Vector2i in pad: for i in [-1, 2]: _stip(img, q.x + i, q.y, donker)
		for q: Vector2i in pad: for i in 2: _stip(img, q.x + i, q.y, Palet.ZAND[4] if (q.y + i) % 4 == 0 else Palet.ZAND[1 if i == 1 else 2])
		for y in range(0, 5): for x in range(25, 37):                                         # om de tak geknoopt
			if absi(x - 30) < 6 - absi(y - 2): _stip(img, x, y, donker if y in [0, 4] or absi(x - 30) == 5 - absi(y - 2) else Palet.ZAND[2 if (x + y) % 3 else 4])
		var e: Vector2i = pad[-1]
		for y in range(-3, 4): for x in range(-3, 5): if Vector2(x - 0.5, y).length() < 3.9: _stip(img, e.x + x, e.y + y, donker if Vector2(x - 0.5, y).length() > 2.7 else Palet.ZAND[2])
		for y in range(0, 9): for x in range(-12, 14):                                        # het plankje, rond
			var d := Vector2((x - 0.5) / 11.5, (y - 3.0) / 3.6).length()
			var onder := Vector2((x - 0.5) / 11.5, (y - 5.0) / 3.6).length()
			if d < 1.0: _stip(img, e.x + x, e.y + 3 + y, Palet.ROOD[1] if d < 0.82 and x > -2 else Palet.ROOD[2] if d < 0.82 else Palet.ROOD[3])
			elif onder < 1.0: _stip(img, e.x + x, e.y + 3 + y, Palet.ROOD[4])
		for y in range(0, 5): for x in range(-1, 3): _stip(img, e.x + x, e.y + y, donker if x in [-1, 2] else Palet.ZAND[2]), -30, -2)

# ------------------------------------------------------------------ platte plaatjes

static func _plaat(b: int, h: int, f: Callable, dx: int, dy: int) -> Art.Plaat:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	f.call(img)
	return Art.Plaat.new(img, dx, dy)

static func _stip(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

## Wie er in het gat van de boom woont. beeld 0 donker, 1 twee ogen, 2 een oog dicht, 3 het uiltje kijkt naar buiten.
static func hol(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _plaat(16, 18, func(img: Image) -> void:
		if k in [1, 2]:
			for s: int in [4, 9]:
				for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
					if k == 1 or s == 4: _stip(img, s + q.x, 8 + q.y, Palet.GEEL[1])
				if k == 1 or s == 4: _stip(img, s + 1, 9, OOG)
				else: for i in 3: _stip(img, s + i - 1, 9, Palet.GEEL[4])
		elif k == 3:
			for y in 15: for x in 14:
				var d := Vector2((x - 6.5) / 6.4, (y - 7.0) / 7.2).length()
				if d < 1.0: _stip(img, x + 1, y + 2, Palet.HOUT[5] if d > 0.84 else Palet.HOUT[2] if y > 8 and (x + y) % 3 else Palet.HOUT[3])
			for s: int in [0, 7]:
				for y in 5: for x in 5: if Vector2(x - 2, y - 2).length() < 2.5: _stip(img, s + 2 + x, 5 + y, WIT[0])
				for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: _stip(img, s + 4 + q.x, 7 + q.y, OOG)
				_stip(img, s + (1 if s == 0 else 7), 2, Palet.HOUT[5]); _stip(img, s + (2 if s == 0 else 6), 3, Palet.HOUT[4])
			for q: Vector2i in [Vector2i(7, 10), Vector2i(8, 10), Vector2i(7, 11), Vector2i(8, 11)]: _stip(img, q.x, q.y, Palet.GEEL[3])
			_stip(img, 7, 12, Palet.GEEL[4]), -8, -9)

## Een bal met banen.
static func bal(_p := {}) -> Array:
	var v: Array = []
	for x in range(-5, 6): for y in range(0, 11): for z in range(-5, 6):
		var q := Vector3(x, y - 5, z)
		if q.length() > 5.2 or q.length() < 3.6: continue
		var a := posmod(floori((atan2(q.y - 1.0, q.z * 0.8 + q.x * 0.6) + PI) / TAU * 6.0), 3)
		v.append({"x": x, "y": y, "z": z, "k": [Palet.ROOD[2], WIT[0], Palet.BLAUW[3]][a]})
	return v

## Een springtouw dat is blijven liggen, met rode handvatten.
static func springtouw(_p := {}) -> Array:
	var v: Array = []
	var lijn := [[-17, 4], [-11, -4], [-3, -6], [2, 1], [-3, 7], [5, 10], [13, 4], [17, -5]]
	for i in lijn.size() - 1: Vorm.tak(v, Vector3(lijn[i][0], 0, lijn[i][1]), Vector3(lijn[i + 1][0], 0, lijn[i + 1][1]), 0.0, Palet.BLAUW[2])
	for q in v: if (int(q["x"]) + int(q["z"])) % 3 == 0: q["k"] = WIT[0]
	Vorm.bx(v, -21, 0, 4, 5, 2, 2, Palet.ROOD[2])
	Vorm.bx(v, 16, 0, -10, 2, 2, 5, Palet.ROOD[2])
	return v

## Een kleine wervelwind van blaadjes: na vier beeldjes is elk blaadje waar het vorige was.
static func bladeren(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _plaat(64, 60, func(img: Image) -> void:
		for s in 3:                                                   # de wind zelf: drie dunne bogen die meedraaien
			for i in 26:
				var a := (s * 1.9 + k * 0.5) + i * 0.09
				var r := 23.0 - s * 6.0
				_stip(img, roundi(32.0 + r * cos(a)), roundi(50.0 - s * 13.0 + r * 0.34 * sin(a)), Color(WIT[0], 0.75 if i > 4 and i < 21 else 0.4))
		for i in 13:
			var t := i + k / 4.0
			var f := t / 13.0
			var a := t * 1.35
			var r := 21.0 - 14.0 * f
			var x := roundi(32.0 + r * cos(a))
			var y := roundi(50.0 - 40.0 * f + r * 0.34 * sin(a))
			if f > 0.96: continue
			var rij: Array = [GOUD[2], GOUD[3], Palet.HERFST[3], GOUD[1], KRUIN[2], Palet.HERFST[2]]
			var c: Color = rij[i % 6] if k < 2 or i % 6 != 5 else rij[1]
			var vorm: Array = [[[0, 0], [1, 0], [2, 1], [1, 1], [-1, 0], [0, 1], [3, 1], [2, 2]], [[0, 0], [0, 1], [1, 1], [1, 2], [0, -1], [1, 0], [0, 2], [1, 3]], [[0, 0], [1, 0], [-1, 1], [0, 1], [2, -1], [1, 1], [-2, 2]], [[0, 0], [1, 0], [2, 0], [1, 1], [-1, 0], [0, 1], [2, 1], [3, 0]]][(i + k) % 4]
			for q: Array in vorm: _stip(img, x + q[0], y + q[1], c)
			_stip(img, x, y, c.darkened(0.16)), -32, -50)

## Een vlieger die in de boom is blijven hangen. beeld 0 en 1: zijn staart wappert.
static func vlieger(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	return _plaat(34, 46, func(img: Image) -> void:
		var lijf := PackedVector2Array([Vector2(16, 1), Vector2(27, 11), Vector2(14, 27), Vector2(4, 9)])
		for y in 46: for x in 34:
			var q := Vector2(x + 0.5, y + 0.5)
			if not Geometry2D.is_point_in_polygon(q, lijf): continue
			var rand := false
			for d: Vector2 in [Vector2(1.2, 0), Vector2(-1.2, 0), Vector2(0, 1.2), Vector2(0, -1.2)]: if not Geometry2D.is_point_in_polygon(q + d, lijf): rand = true
			var boven := (Vector2(27, 11) - Vector2(4, 9)).cross(q - Vector2(4, 9)) < 0.0
			var rechts := (Vector2(14, 27) - Vector2(16, 1)).cross(q - Vector2(16, 1)) < 0.0
			_stip(img, x, y, Palet.ROOD[4] if rand else (Palet.ROOD[2] if boven == rechts else Palet.GEEL[2]))
		for i in 15:
			var x := roundi(14.0 + 3.6 * sin(i * 0.62 + k * 1.4) * (i / 15.0) - i * 0.25)
			_stip(img, x, 27 + i, WIT[0])
			if i in [4, 9, 14]: for q: Array in [[-2, -1], [-1, 0], [-2, 1], [2, -1], [1, 0], [2, 1], [0, 0]]: _stip(img, x + q[0], 27 + i + q[1], [Palet.BLAUW[3], Palet.GEEL[2], Palet.ROOD[2]][i / 5]), -14, -20)

## Wat er in de goot van de school ligt: drie ballen die nooit zijn teruggekomen, en een papieren vliegtuigje. beeld 1: de gele wipt op.
static func dakbal(p := {}) -> Art.Plaat:
	var op: int = 8 if p.get("beeld", 0) == 1 else 0
	return _plaat(72, 52, func(img: Image) -> void:
		for q: Array in [[58, 17, 6.4, Palet.BLAUW, 0], [44, 25 - op, 5.8, Palet.GEEL, 1], [14, 39, 6.6, Palet.ROOD, 2]]:
			for y in range(-8, 9): for x in range(-8, 9):
				var d := Vector2(x, y)
				if d.length() > float(q[2]) + 0.9: continue
				var rij: Array = q[3]
				var l: float = (d / float(q[2]) - Vector2(0.36, -0.42)).length()
				var k: Color = rij[1] if l < 0.5 else rij[2] if l < 1.05 else rij[3]
				var baan: float = absf(d.rotated(0.6).y)
				if q[4] == 0 and baan < 1.7: k = WIT[0] if l < 1.05 else WIT[2]
				elif q[4] == 2 and d.rotated(-0.5).x > 0.4: k = WIT[0] if l < 0.9 else WIT[2]
				elif q[4] == 1 and l < 0.28: k = Palet.GEEL[0]
				_stip(img, q[0] + x, q[1] + y, rij[3].lerp(Color("#5A4450"), 0.5) if d.length() > q[2] - 0.3 else k)
		var vleugel := PackedVector2Array([Vector2(41, 23), Vector2(22, 30), Vector2(29, 32)])      # een papieren vliegtuigje
		var kiel := PackedVector2Array([Vector2(41, 23), Vector2(29, 32), Vector2(31, 37)])
		var rand := Color("#7E6C76")
		for laag in 2: for y in range(20, 40): for x in range(19, 45):
			var q := Vector2(x + 0.5, y + 0.5)
			for v: Array in [[vleugel, WIT[0]], [kiel, WIT[3]]]:
				if laag == 1 and Geometry2D.is_point_in_polygon(q, v[0]): _stip(img, x, y, v[1])
				elif laag == 0: for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]: if Geometry2D.is_point_in_polygon(q + d, v[0]): _stip(img, x, y, rand), -104, -47)
