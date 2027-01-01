# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in het huisje van Krul staat en hangt. Aan de wand recht van voren (penseel), op de vloer in blokjes.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Beek := preload("res://plekken/beekweg/modellen.gd")
const Tex := preload("res://plekken/slakkenhuis/texturen.gd")
const Geit := preload("res://plekken/geitwei/modellen.gd")

const WIT := Palet.WITHOUT
const OOG := Color("#4A3F47")

static func tabel() -> Dictionary:
	return {"kapstok_": kapstok_, "schilderijtje": schilderijtje, "lampje_": lampje_, "maan_": maan_, "mat_": mat_, "muts_": muts_, "mand_": mand_, "koffer_": koffer_, "voetjes_": voetjes_, "glinster_": glinster_}

# ------------------------------------------------------------------ aan de wand

static func _plaat(t: Penseel, x: int, y: int, rand := true) -> Art.Plaat:
	var img := t.klaar(rand)
	return Art.Plaat.new(img, -x, -y)

const SCHIM := Color(0.36, 0.16, 0.34, 0.26)
## Dezelfde plaat met een zachte schaduw op de wand erachter, een paar pixels naar links en omlaag.
static func _met_schim(pl: Art.Plaat, op := Vector2i(-3, 3)) -> Art.Plaat:
	var s := Image.create_empty(pl.img.get_width(), pl.img.get_height(), false, Image.FORMAT_RGBA8)
	for y in s.get_height(): for x in s.get_width(): if pl.img.get_pixel(x, y).a > 0.9: s.set_pixel(x, y, SCHIM)
	return Beek._stapel([[Art.Plaat.new(s, pl.dx + op.x, pl.dy + op.y), 0, 0], [pl, 0, 0]])

## Een lat met vier knoppen: drie heel kleine hoedjes, en een lege haak. Voetpunt: het midden van de lat.
static func kapstok_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)                            # 1: de hoedjes springen op van schrik
	var t := Penseel.new(80, 62)
	t.schuif = Vector2(40, 24)
	t.bk(-29, -5, 29, 3, Palet.HOUT, {"rond": 3, "toon": 3})
	t.verf(Rect2i(10, 20, 60, 6), func(x: int, y: int, c: Color): return Palet.HOUT[4] if Ruis.punt(floori(x / 7.0), y, 5) < 0.25 and c in Palet.HOUT else c)
	for x in [-26, 25]: t._stip(x, -1, Palet.GEEL[2])
	for x in [-20, -5, 9, 21]: t.ov(x, 1.5, 2.1, 2.1, Palet.HOUT, {"toon": 1})
	t.schuif.y -= [0, 13][k]
	# een hoge hoed
	t.bk(-23, 3, -17, 11, Palet.LILA, {"toon": 3})
	t.bk(-26, 10, -14, 13, Palet.LILA, {"toon": 4, "rond": 1})
	t.bk(-23, 8, -17, 10, Palet.GEEL, {"toon": 2, "lijn": false, "glad": true})
	t.schuif.y -= [0, 4][k]
	# een strohoed met een lint
	t.ov(-5, 10.5, 6.9, 2.8, Palet.GEEL, {"toon": 3})
	t.ov(-5, 7.4, 4.0, 4.2, Palet.GEEL, {"toon": 1})
	t.bk(-9, 8, -1, 10, Palet.ROOD, {"toon": 2, "lijn": false, "glad": true})
	t.schuif.y += [0, 3][k]
	# een petje
	t.ov(13, 10.6, 5.0, 2.0, Palet.BLAUW, {"toon": 4})
	t.vh([[4, 11], [4, 7], [6, 4], [9, 3], [12, 4], [14, 7], [14, 11]], Palet.BLAUW, {"toon": 2})
	t._stip(9, 2, Palet.GEEL[1])
	return _met_schim(_plaat(t, 40, 24), Vector2i(-2, 2))

## Een schilderijtje van een blaadje sla, een beetje scheef. beeld 1, 2, 3: er is steeds een hap meer uit, tot alleen de nerf er nog is. Voetpunt: het midden.
static func schilderijtje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(44, 44)
	t.schuif = Vector2(22, 22)
	t.st([[-6, -12], [0, -17], [6, -11]], 1.2, [Palet.HOUT[5]], {"lijn": false})
	t.bk(-14, -11, 14, 12, Palet.GEEL, {"toon": 3, "hoek": 4, "rond": 1})
	t.bk(-11, -8, 11, 9, [Color("#FFF8EA"), Color("#FDF0D8"), Color("#F5E3C6")], {"toon": 1, "hoek": 4, "glad": true})
	t.ov(0.5, 0, 7.4, 5.6, Palet.LOOF, {"toon": 2, "hoek": -24, "bol": true})
	t.st([[-6, 4], [0, 0.5], [6, -3]], 1.0, [Palet.LOOF[0]], {"lijn": false})
	for q in [[-2, 2, -3, -2], [1, 0, 1, -4], [1, 1, 4, 2]]: t.st([[q[0], q[1]], [q[2], q[3]]], 0.9, [Palet.LOOF[1]], {"lijn": false})
	t._stip(-7, 4, Palet.LOOF[4])
	for h in [[5.5, -5.0, 4.4], [-2.0, 4.6, 5.0], [0.0, -3.0, 8.6]].slice(0, k):
		t.verf(Rect2i(10, 12, 24, 20), func(x: int, y: int, c: Color):
			if c in Palet.GEEL: return c
			var d := Vector2(x - 21.5 - h[0], y - 21.5 - h[1])
			return Color("#FDF0D8") if d.length() < h[2] + 0.9 * absf(sin(d.angle() * 3.0)) else c)
	if k > 0: t.st([[-6, 4], [0, 0.5], [6, -3]], 1.0, [Palet.LOOF[2]], {"lijn": false})
	return _met_schim(_plaat(t, 22, 22))

## Een lampje aan een draadje. 0 uit, 1 aan (met een zachte kring licht op de wand). Voetpunt: waar het draadje vastzit.
static func lampje_(p := {}) -> Art.Plaat:
	var aan: bool = int(p.get("beeld", 0)) == 1
	var t := Penseel.new(40, 60)
	t.schuif = Vector2(20, 4)
	t.bk(-3, -2, 3, 1, Palet.HOUT, {"toon": 4, "rond": 1})
	t.ov(0, 30.4, 4.2, 4.6, [Palet.LICHT] if aan else Palet.STEEN, {"toon": 0 if aan else 1})
	var kap: Array = [Color("#FFE0A0"), Palet.LICHT_D, Color("#F7B968"), Color("#E39A57"), Color("#C98050")] if aan else [Color("#F7D8C0"), Color("#E9B79B"), Color("#D99A82"), Color("#BE7F72"), Color("#9C6666")]
	t.vh([[-4, 16], [4, 16], [7, 20], [11.5, 29], [-11.5, 29], [-7, 20]], kap, {"toon": 2})
	for x in [-9, -4, 1, 6]: t.ov(x + 1.5, 29, 2.7, 1.8, kap, {"toon": 1 if aan else 2, "lijn": false})
	t.bk(-4, 14, 4, 17, Palet.HOUT, {"toon": 3, "rond": 1})
	var pl := _plaat(t, 20, 4)
	for y in range(1, 13): pl.img.set_pixel(20, 4 + y, Palet.HOUT[5])
	if not aan: return _met_schim(pl)
	var img := Image.create_empty(170, 150, false, Image.FORMAT_RGBA8)
	for y in 150:
		for x in 170:
			var d := Vector2((x + 0.5 - 85.0) / 84.0, (y + 0.5 - 66.0) / 74.0).length()
			if d >= 1.0: continue
			var k := clampi(Tex.trap((1.0 - d) * 9.0, x, y), 0, 9)
			if k > 0: img.set_pixel(x, y, Color(Color("#FFDC96"), 0.06 * k))
	return Beek._stapel([[Art.Plaat.new(img, -85, -36), 0, 0], [pl, 0, 0]])

## Een maan van geel papier aan een draadje, met een vouw erin. 0 en 1: hij draait een beetje. Voetpunt: boven aan het draadje.
static func maan_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(60, 120)
	t.schuif = Vector2(30, 2)
	var m := Vector2(0, 78)
	var s: float = [1.0, 0.86, 1.0, 1.1][k]
	t._vorm(func(q: Vector2) -> bool:
		var d := Vector2((q.x - m.x) / s, q.y - m.y)
		return d.length() < 17.0 and (d - Vector2(8.4, -4.0)).length() > 13.4, [Color("#FFF7D2"), Color("#FFEFB4"), Color("#FFE08A"), Color("#F2C766"), Color("#D9A551")], {"toon": 2}, Rect2(m.x - 22, m.y - 20, 44, 40))
	# de vouw: de onderste helft is een tint donkerder
	t.verf(Rect2i(8, 60, 44, 40), func(x: int, y: int, c: Color):
		var l := (y - 2 - m.y) + (x - 30) * 0.35
		if c == Color("#FFE08A") and l > 2.0: return Color("#FAD477")
		if c == Color("#FFE08A") and l < -6.0: return Color("#FFE99F")
		return c)
	t.ov(0, 62, 1.8, 1.8, Palet.ROOD, {"toon": 2})
	# een slapend oogje
	for q in [[-10, 78], [-9, 79], [-8, 79], [-7, 78]]: t._stip(int(q[0] * s), q[1], Palet.HOUT[5])
	var pl := _plaat(t, 30, 2)
	for y in 61: pl.img.set_pixel(30, y, Palet.HOUT[4])
	return _met_schim(pl, Vector2i(-4, 3))

# ------------------------------------------------------------------ op de vloer

## Een gestreept matje met franje.
static func mat_(_p := {}) -> Array:
	var v: Array = []
	for x in range(-12, 13):
		for z in range(-7, 8):
			var c: Color = Palet.BLAUW[2] if posmod(x + 1, 6) < 3 else WIT[1]
			if absi(z) == 7 or absi(x) == 12: c = Palet.BLAUW[3]
			v.append({"x": x, "y": 0, "z": z, "k": c})
	for z in range(-7, 8, 2): for x in [-13, 13]: v.append({"x": x, "y": 0, "z": z, "k": WIT[1]})
	return v

## De gebreide muts die ook aan de lijn van Geit hangt, nu op de vloer. Voetpunt: middenonder.
static func muts_(_p := {}) -> Art.Plaat:
	var t := Penseel.new(50, 44)
	t.schuif = Vector2(25, 8)
	Geit._muts(t, func(l: Array) -> Array: return l)
	var s := Image.create_empty(40, 12, false, Image.FORMAT_RGBA8)
	for y in 12: for x in 40: if Vector2((x - 19.5) / 19.0, (y - 5.5) / 5.5).length() < 1.0: s.set_pixel(x, y, SCHIM)
	return Beek._stapel([[Art.Plaat.new(s, -24, -6), 0, 0], [_plaat(t, 25, 36), 0, 0]])

## Een mand met een hengsel.
static func mand_(_p := {}) -> Array:
	var v: Array = []
	for y in 9:
		var r := 6.2 + y * 0.32
		for x in range(-10, 11):
			for z in range(-10, 11):
				var d := Vector2(x, z).length()
				if d > r or (d < r - 1.5 and y > 0): continue
				v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[1] if y == 8 else ((Palet.HOUT[5] if x + z < -2 else Palet.HOUT[3]) if posmod(x - z + (y / 2) * 2, 4) < 2 else (Palet.HOUT[4] if x + z < -2 else Palet.HOUT[2]))})
	for i in 21:
		var h := PI * i / 20.0
		Vorm.bx(v, 0, 8 + roundi(sin(h) * 9.0), roundi(cos(h) * 8.0), 2, 1, 1, Palet.HOUT[2 if i % 4 < 2 else 4])
	return v

## De koffer van Mier. 0 dicht, 1 open: een strandbal, een schepje en een handdoek, want ze gaat naar zee.
static func koffer_(p := {}) -> Array:
	var v: Array = []
	var open: bool = int(p.get("beeld", 0)) == 1
	var r: Array = [Palet.HOUT[1], Color("#C98A62"), Color("#AE6F52"), Color("#8C5647")]
	var hoog := 5 if open else 8
	for x in range(-7, 8):
		for y in hoog:
			for z in range(-4, 5):
				if open and y > 1 and absi(x) < 6 and absi(z) < 3: continue
				var c: Color = r[1]
				if x in [-4, 4]: c = r[3]
				if y == 4 or y == 0: c = r[2]
				if absi(x) > 5 and (absi(z) > 2 or y < 1 or y > hoog - 2): c = Palet.GEEL[3]
				v.append({"x": x, "y": y, "z": z, "k": c})
	if not open:
		for x in [-2, 2]: Vorm.bx(v, x, 8, 0, 1, 2, 1, r[3])
		Vorm.bx(v, -2, 10, 0, 5, 1, 1, r[3])
		for x in [-4, 4]: Vorm.bx(v, x, 3, 5, 1, 3, 1, Palet.GEEL[1])
		Vorm.bx(v, -1, 1, 5, 3, 2, 1, Palet.BLAUW[1])
		Vorm.bx(v, -1, 1, 5, 3, 1, 1, Palet.BLAUW[3])
		return v
	for x in range(-7, 8):                                    # het deksel staat achterover
		for y in range(5, 14):
			var z := -4 - (y - 5) / 4
			var rand := absi(x) > 5 or y > 11
			v.append({"x": x, "y": y, "z": z, "k": (Palet.GEEL[3] if absi(x) > 5 and y > 11 else r[2]) if rand else Palet.ROZE[1 if (x + y) % 4 else 2]})
			v.append({"x": x, "y": y, "z": z - 1, "k": r[1]})
	for x in range(-5, 1): for z in range(-2, 3): Vorm.bx(v, x, 2, z, 1, 3 + int(absi(z) < 2), 1, Palet.BLAUW[2] if posmod(x, 4) < 2 else WIT[0])
	var n := v.size()
	Vorm.ell(v, 3.4, 6.0, 0, 3.0, 3.0, 3.0, Palet.ROOD[1], {"e": 2.0})
	for i in range(n, v.size()): if posmod(int(v[i]["x"]) + int(v[i]["z"]), 4) < 2: v[i]["k"] = Palet.GEEL[1]
	Vorm.tak(v, Vector3(-3, 5, 2), Vector3(-6, 11, 2), 0.0, Palet.HOUT[2])
	Vorm.bx(v, -8, 11, 1, 3, 3, 2, Palet.MINT[3])
	return v

## Natte pootafdrukjes van een mier: van voor op de vloer de hele krul rond, tot in het donker. [hoek langs de gang, in kwart rondjes vanaf de vloer; u]. Voetpunt: de pixel van voxel nul.
const LOOP := [[0.28, 0.93], [-0.1, 0.62], [-0.5, 0.36], [-1.0, 0.17], [-1.5, 0.22], [-2.0, 0.34], [-2.6, 0.42], [-3.0, 0.30], [-3.5, 0.45], [-4.0, 0.56], [-5.0, 0.5], [-6.0, 0.5], [-7.0, 0.5], [-8.0, 0.5], [-9.0, 0.5], [-10.0, 0.5]]
static func _op_loop(t: float) -> Vector2:
	for i in LOOP.size() - 1:
		if t <= LOOP[i][0] and t >= LOOP[i + 1][0]:
			var f: float = (LOOP[i][0] - t) / (LOOP[i][0] - LOOP[i + 1][0])
			f = f * f * (3.0 - 2.0 * f)
			return Tex.punt(PI / 2.0 + t * PI / 2.0, lerpf(LOOP[i][1], LOOP[i + 1][1], f))
	return Tex.MIDDEN

static func voetjes_(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var t := 0.28
	var nr := 0
	while t > -9.4:
		var q := _op_loop(t)
		var af := (q - Tex.MIDDEN).length()
		var maat := clampf(af / 190.0, 0.22, 1.0)
		var d := (_op_loop(t - 0.02) - q).normalized()
		for kant: int in [-1, 1]:
			var w: Vector2 = q + Vector2(-d.y, d.x) * kant * 4.4 * maat + d * (2.2 if (nr + kant) % 4 in [0, 1] else -1.4) * maat
			var r := 2.1 * maat
			if r < 0.75: img.set_pixel(clampi(int(w.x), 0, 269), clampi(int(w.y), 0, 359), Color(Color("#8CC4DF"), 0.85))
			else:
				for y in range(floori(w.y - r), ceili(w.y + r) + 1):
					for x in range(floori(w.x - r), ceili(w.x + r) + 1):
						if x < 0 or y < 0 or x > 269 or y > 359 or Vector2(x + 0.5, y + 0.5).distance_to(w) > r: continue
						img.set_pixel(x, y, Color(Color("#62A6CB"), 0.82))
				if w.x > 0 and w.y > 1 and w.x < 269 and w.y < 359: img.set_pixel(int(w.x), int(w.y - r * 0.4), Color("#EAF8FC"))
		t -= (8.0 * maat + 1.2) / af / (PI / 2.0)
		nr += 1
	var k := img.get_used_rect()
	return Art.Plaat.new(img.get_region(k), k.position.x - Tex.O.x, k.position.y - Tex.O.y)

## Hier en daar fonkelt het parelmoer. Voetpunt: het midden.
static func glinster_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var r: int = [0, 1, 3, 1][k]
	var img := Image.create_empty(9, 9, false, Image.FORMAT_RGBA8)
	for j in range(-r, r + 1):
		img.set_pixel(4 + j, 4, Color("#FFFFFF"))
		img.set_pixel(4, 4 + j, Color("#FFFFFF"))
	if k == 0: img.set_pixel(4, 4, Color(1, 1, 1, 0.5))
	return Art.Plaat.new(img, -4, -4)
