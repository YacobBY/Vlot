# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er om het hunebed heen is: de schaapskooi met zijn schapen, jeneverbessen, de vuurkuil, het konijnenhol, het spoor in het zand, en de mist.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")
const Stenen := preload("res://plekken/hunebed/stenen.gd")
const OOG := Color("#4A3F47")

static var RIET: Array = K.rij(["#FFF0CC", "#EBD0A4", "#D0AE8A", "#B08E7C", "#8E7274", "#6F5C6A"])
static var PLANK: Array = K.rij(["#E3C3A0", "#BF9A80", "#977569", "#735A5E", "#564858"])
static var WOL: Array = K.rij(["#FFFFFF", "#FFF7EC", "#F0E4E0", "#D5C8D2", "#B0A6BC", "#8B84A2"])
static var ZWART: Array = K.rij(["#A59AA8", "#7E7488", "#5F566E", "#4A4359"])
static var JENEVER: Array = K.rij(["#DCE6A6", "#B3C98C", "#86A67A", "#62856E", "#4B6B66", "#3D565C"])
static var HEI: Array = K.rij(["#FBDDF0", "#E3B4E0", "#C48FCB", "#A274B4", "#80609A", "#625083"])
static var STENGEL: Array = K.rij(["#CAD28E", "#9AAC78", "#73896A", "#566B62", "#45555A"])
static var ZAND: Array = K.rij(["#FFF7E0", "#FAE6C4", "#EDD0AC", "#D9B698", "#B9968C", "#967C86"])
static var VACHT: Array = K.rij(["#F3DABB", "#D9B594", "#B98F76", "#93705F", "#6F5653"])

static func tabel() -> Dictionary:
	return {"hunebed_": Stenen.hunebed, "rolsteen": Stenen.rolsteen, "schaapskooi": schaapskooi, "schapen": schapen, "mist": mist, "vuurkuil": vuurkuil, "hol": hol, "spoor_": spoor_, "jeneverbes": jeneverbes,
		"vogel_": func(p := {}) -> Art.Plaat: return Beestjes.plaat("vogeltje", p.get("doet", "rust"), p.get("rot", 0)), "heipol": heipol, "oogjes": oogjes, "niets": niets}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
static func _vlak(_x: int, _y: int) -> float: return 0.0

# ------------------------------------------------------------------ ver weg

## De schaapskooi: planken wanden, een staldeur, en een groot rieten dak tot bijna op de grond.
static func schaapskooi(p := {}) -> Art.Plaat:
	var v := Vel.new(96, 70)
	var nacht: bool = p.get("nacht", false)
	var licht: Array = []
	for i in 10: licht.append(Palet.LICHT_D)
	v.vh([[8, 38], [48, 47], [48, 62], [8, 51]], PLANK, func(x: int, _y: int) -> int: return 7 if x % 4 == 0 else 6, {"kant": false})
	v.vh([[48, 47], [78, 34], [78, 48], [48, 62]], PLANK, func(x: int, _y: int) -> int: return 5 if x % 4 == 0 else 2, {"kant": false})
	v.vh([[57, 40], [69, 36], [69, 52], [57, 58]], PLANK if not nacht else licht, 9, {"kant": false, "lijn": false})
	v.vh([[57, 50], [69, 45], [69, 52], [57, 58]], PLANK, 3, {"lijn": false})                       # de onderste helft van de deur is dicht
	var riet := func(basis: int) -> Callable: return func(x: int, y: int) -> int: return basis + (1 if posmod(y - x / 5, 5) == 0 else 0) + (1 if Ruis.punt(x / 2, y / 3, 4) < 0.22 else 0)
	v.vh([[2, 43], [20, 10], [58, 17], [51, 54], [26, 49]], RIET, riet.call(5), {"kant": false})
	v.vh([[51, 54], [58, 17], [70, 24], [84, 40], [66, 47]], RIET, riet.call(1), {"kant": false})
	v.slinger([[19, 11], [38, 12], [59, 17]], 4.0, RIET, 2)
	v.omlijn(7)
	return v.plaat(Vector2i(48, 62), _vlak)

static func _schaap(v: Vel, x: float, y: float, m: float, zwart: bool, op: bool, kant: float) -> void:
	var w := ZWART if zwart else WOL
	for q: float in [-4.4, -2.0, 2.2, 4.6]: v.st([[x + q * m, y - 4.0 * m], [x + q * m, y - 0.5]], 1.5 * m, ZWART, 7, {"lijn": false, "kant": false})
	for q: Array in [[-4.2, -7.0, 3.6], [-1.0, -8.6, 4.0], [3.0, -8.0, 3.9], [5.0, -6.2, 3.2], [-2.0, -5.6, 4.0], [2.0, -5.4, 4.0]]:
		v.ov(x + q[0] * m, y + q[1] * m, q[2] * m, q[2] * 0.86 * m, w, func(px: int, py: int) -> int:
			var u := (py - y) / m + 7.0
			return clampi(roundi((2.4 if not zwart else 4.0) + u * 0.75 - (px - x) / m * 0.16), 0, 9), {"lijn": false, "kant": false})
	var k := Vector2(x + kant * (8.4 if op else 9.0) * m, y - (10.0 if op else 2.6) * m)
	if op: v.st([[x + kant * 5.0 * m, y - 7.0 * m], [k.x, k.y + 1.0]], 3.6 * m, w, 4, {"lijn": false})
	v.ovs(k.x + kant * 0.8 * m, k.y, 3.0 * m, 2.0 * m, kant * 24.0, ZWART if not zwart else WOL, 6 if not zwart else 5, {})
	v.st([[k.x - kant * 1.6 * m, k.y - 1.2 * m], [k.x - kant * 3.0 * m, k.y - 0.6 * m]], 1.6 * m, ZWART if not zwart else WOL, 7, {"lijn": false})
	v.kleur(int(k.x + kant * 0.6 * m), int(k.y - 0.8 * m), Color("#FFF6E0") if not zwart else OOG)

## Een klein kuddetje, ver weg. Beeld 0: ze grazen. Beeld 1: er kijken er twee op, en het zwarte ook.
static func schapen(p := {}) -> Art.Plaat:
	var v := Vel.new(86, 46)
	var k: bool = p.get("beeld", 0) == 1
	_schaap(v, 58, 17, 0.95, false, false, 1.0)
	_schaap(v, 24, 23, 1.1, true, k, 1.0)
	_schaap(v, 54, 39, 1.25, false, k, -1.0)
	v.omlijn(7)
	return v.plaat(Vector2i(43, 40), _vlak)

## Een jeneverbes: een smalle donkere struik, als iemand die in de hei staat te wachten.
static func jeneverbes(p := {}) -> Art.Plaat:
	var hoog: float = p.get("hoog", 40.0)
	var breed: float = p.get("breed", 9.0)
	var z: int = p.get("zaad", 1)
	var v := Vel.new(40, int(hoog) + 8)
	for i in int(hoog * 0.9):
		var t := i / (hoog * 0.9)
		var w := breed * pow(sin(PI * minf(1.0, 0.16 + t * 0.84)), 0.7) * (1.0 - t * 0.35)
		var y := hoog + 2.0 - t * hoog
		for s in 3:
			var x := 20.0 + (Ruis.punt(i, s, z) - 0.5) * 2.0 * w
			var u := (x - 20.0) / breed
			v.st([[x, y + 1], [x + u * 1.5, y - 3.5]], 2.2, JENEVER, clampi(roundi(5.4 - u * 2.6 - t * 1.0 + (Ruis.punt(i, s + 7, z) - 0.5) * 2.4), 0, 9), {"lijn": false, "kant": false})
	v.omlijn(8)
	return v.plaat(Vector2i(20, int(hoog) + 3), _vlak)

# ------------------------------------------------------------------ dichtbij

## Een grote pol hei, voor vooraan.
static func heipol(p := {}) -> Art.Plaat:
	var breed: int = p.get("breed", 70)
	var hoog: int = p.get("hoog", 34)
	var z: int = p.get("zaad", 1)
	var v := Vel.new(breed + 8, hoog + 10)
	for i in int(breed * 1.5):
		var x := 4.0 + Ruis.punt(i, 1, z) * breed
		var u := (x - 4.0 - breed * 0.5) / (breed * 0.5)
		var top := hoog * sqrt(maxf(0.05, 1.0 - u * u)) * (0.62 + 0.40 * Ruis.punt(i, 2, z))
		var y0 := hoog + 8.0
		v.st([[x, y0], [x + u * 4.0, y0 - top]], 1.4, STENGEL, 5 + i % 3, {"lijn": false, "kant": false})
		for j in int(top * 0.20) + 2:
			var q := Vector2(x + u * 4.0 + (Ruis.punt(i, 20 + j, z) - 0.5) * 3.0, y0 - top + j * 2.1)
			v.blok(q.x - 1.2, q.y - 1.0, q.x + 1.2, q.y + 1.2, HEI, clampi(1 + j + (i % 3) + int(u < -0.3), 0, 9), {"lijn": false, "kant": false})
	v.omlijn(7)
	return v.plaat(Vector2i(breed / 2 + 4, hoog + 8), func(_x: int, y: int) -> float: return 2.0 * clampf((y - hoog * 0.5) / (hoog * 0.5), 0.0, 1.0))

## De vuurkuil: een kring van stenen. `aan`: -1 uit (zwarte blokken, en een sliertje as), 0 tot 3 het vuur.
static func vuurkuil(p := {}) -> Art.Plaat:
	var k: int = p.get("aan", -1)
	var v := Vel.new(70, 76)
	var o := Vector2(35, 58)
	var kool: Array = K.rij(["#B3A3A8", "#8A7A86", "#665A6C", "#4C4458"])
	v.ov(o.x, o.y, 19, 9.0, kool, func(x: int, y: int) -> int: return 5 + (1 if Ruis.punt(x, y, 3) < 0.4 else 0), {"kant": false})
	if k >= 0: v.ov(o.x, o.y, 13, 6.0, [Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.VUUR, Palet.VUUR], 1, {"kant": false, "lijn": false})
	var steen := func(i: int) -> void:
		var h := TAU * i / 10.0 + 0.2
		Stenen.kei(v, o.x + cos(h) * 20.5, o.y + sin(h) * 9.6 - 1.5, 5.6, 4.6, 0.0, {"zaad": 50 + i, "mos": 0.0, "cel": 7.0, "e": 2.2})
	for i in 10: if sin(TAU * i / 10.0 + 0.2) < 0.0: steen.call(i)
	# drie blokken, met de koppen tegen elkaar
	for q: Array in [[-13, -3, 2, -10], [12, -4, -2, -9], [1, 6, 0, -8]]: v.st([[o.x + q[0], o.y + q[1]], [o.x + q[2], o.y + q[3]]], 4.6, PLANK if k >= 0 else kool, 4)
	if k >= 0:
		var vlam := func(x: float, y: float, b: float, h: float, buig: float, rij: Color) -> void:
			for j in int(h):
				var t := j / h
				var w := b * pow(1.0 - t, 0.75) * (0.75 + 0.5 * sin(PI * minf(1.0, t * 1.8 + 0.25)))
				var m := x + buig * t * t + sin(t * 5.0 + k * 1.6) * 1.1
				for px in range(roundi(m - w), roundi(m + w) + 1): v.kleur(px, int(y - j), rij)
		var z: Array = [0.0, 2.0, -1.0, 1.0]
		for q: Array in [[-5, 0, 6.0, 22.0 + z[(k + 1) % 4] * 2.0, -4.0], [5, 0, 5.6, 25.0 + z[(k + 2) % 4] * 2.0, 4.0], [0, 1, 8.0, 34.0 + z[k] * 2.5, z[(k + 3) % 4] * 1.6]]: vlam.call(o.x + q[0], o.y - 2 + q[1], q[2], q[3], q[4], Palet.VUUR)
		for q: Array in [[-4, 1, 3.8, 14.0 + z[k] * 1.5, -2.0], [4, 1, 3.6, 16.0 + z[(k + 1) % 4] * 1.5, 2.0], [0, 2, 5.4, 23.0 + z[(k + 2) % 4] * 2.0, z[k]]]: vlam.call(o.x + q[0], o.y - 2 + q[1], q[2], q[3], q[4], Palet.LICHT_D)
		vlam.call(o.x, o.y + 1, 3.0, 13.0 + z[(k + 3) % 4], 0.0, Palet.LICHT)
		for i in 3:                                       # vonken
			var t := fposmod(i * 0.37 + k * 0.25, 1.0)
			v.kleur(int(o.x - 8 + i * 8 + sin(t * 6.0) * 3.0), int(o.y - 26 - t * 26.0), Palet.LICHT_D)
	else: v.st([[o.x + 2, o.y - 11], [o.x + 5, o.y - 18], [o.x + 1, o.y - 24], [o.x + 4, o.y - 31]], 1.4, K.rij(["#F4EEF2", "#DCD4DE", "#C4BACB"]), 3, {"lijn": false})
	for i in 10: if sin(TAU * i / 10.0 + 0.2) >= 0.0: steen.call(i)
	v.omlijn(7)
	return v.plaat(Vector2i(o), _vlak)

## Het konijnenhol, onder een bult hei. `beeld`: 0 niemand, 1 twee oren en twee ogen, 2 hij komt kijken.
static func hol(p := {}) -> Art.Plaat:
	var v := Vel.new(104, 66)
	var wie: int = p.get("beeld", 0)
	var o := Vector2(52, 50)
	var g := o + Vector2(-8, -7)                                  # midden van het gat
	var rand := func(x: float) -> float:
		var u := (x - o.x - 2.0) / 46.0
		return o.y - 27.0 * pow(maxf(0.0, 1.0 - u * u), 1.25) - 4.0 * Ruis.vlek(x, 3.0, 11.0, 6)
	# de bult: zand om het gat, en de rest is begroeid
	for x in range(6, 100):
		for y in range(int(rand.call(x)), int(o.y + 8)):
			var u := (x - o.x) / 46.0
			if y > o.y + 7.0 * sqrt(maxf(0.0, 1.0 - u * u)) - 2.0 * Ruis.vlek(x, 9.0, 7.0, 3): continue
			var d := Vector2((x - g.x) / 27.0, (y - g.y - 4.0) / 17.0).length() + (Ruis.vlek(x, y * 2.0, 8.0, 5) - 0.5) * 0.35
			if d < 1.0: v.zet(x, y, ZAND, clampi(roundi(2.6 - u * 1.8 + d * 1.2 + (Ruis.wolk(x, y * 1.5, 9.0, 4) - 0.5) * 2.6), 0, 9))
			else: v.zet(x, y, STENGEL, clampi(roundi(5.0 - u * 2.0 + (Ruis.punt(x / 2, y / 2, 4) - 0.5) * 4.0), 1, 9))
	for rij in 5:
		for i in 9:
			var x := 10.0 + i * 10.6 + (rij % 2) * 5.0 + (Ruis.punt(i, rij, 3) - 0.5) * 5.0
			var y: float = rand.call(x) + 5.0 + rij * 7.0
			if y > o.y + 5.0 or Vector2((x - g.x) / 25.0, (y - g.y - 2.0) / 18.0).length() < 1.0: continue
			Stenen.pol(v, x, y, 15.0, 9.0, rij * 20 + i)
	v.ov(g.x, g.y, 14.5, 12.5, ZAND, 7, {"kant": false, "lijn": false})
	v.ov(g.x + 0.5, g.y + 1, 13, 11.5, K.rij(["#6F5B68", "#54465A", "#3E364C"]), func(_x: int, y: int) -> int: return 9 if y < g.y - 2 else 7 if y < g.y + 6 else 4, {"kant": false, "lijn": false})
	if wie > 0:
		var h := 2.0 if wie == 1 else -2.0
		for s: float in [-1.0, 1.0]:
			v.ovs(g.x + s * 4.6, g.y - 8 + h, 3.0, 9.0, s * 12.0, VACHT, 3)
			v.ovs(g.x + s * 4.6, g.y - 7 + h, 1.4, 6.4, s * 12.0, K.rij(["#FFD9D2", "#F3AFAE", "#D08A92"]), 3, {"lijn": false})
		v.ov(g.x, g.y + 5 + h, 9.6, 8.4, VACHT, 3, {"bol": true})
		v.ov(g.x, g.y + 8.5 + h, 5.0, 3.4, VACHT, 1, {"lijn": false, "kant": false})
		for s: int in [-1, 1]:
			for a in 3: for b in 4: v.kleur(int(g.x - 1 + s * 5 + a), int(g.y + 2 + h + b), OOG)
			v.kleur(int(g.x - 1 + s * 5 + 2), int(g.y + 2 + h), Color.WHITE)
		for q: Vector2i in [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(0, 1)]: v.kleur(int(g.x) + q.x, int(g.y + 7 + h) + q.y, Color("#C9707C"))
	# de drempel: zand dat naar buiten is gekrabd, daar zit zijn kin achter
	for y in range(int(g.y) + 10, int(o.y) + 9):
		for x in range(int(g.x) - 24, int(g.x) + 25):
			var u := Vector2((x - g.x) / 23.0, (y - g.y - 16.0) / 7.0)
			if u.length() > 1.0 + (Ruis.vlek(x, y, 5.0, 2) - 0.5) * 0.3: continue
			v.zet(x, y, ZAND, clampi(roundi(1.4 + u.y * 1.4 - u.x * 0.8 + (Ruis.punt(x, y, 4) - 0.5) * 1.6), 0, 9))
	return v.plaat(Vector2i(int(o.x), int(o.y) + 4), _vlak)

## Pootafdrukken in het zand, van het pad naar de steen. Daar houden ze op. `pad`: [[x, y, hoek], ...] in pixels vanaf het voetpunt.
static func spoor_(p := {}) -> Art.Plaat:
	var img := Image.create_empty(240, 160, false, Image.FORMAT_RGBA8)
	var k := Color("#8E6F78")
	for q: Array in p["pad"]:
		var m := Vector2(120 + q[0], 80 + q[1])
		var d := Vector2.from_angle(deg_to_rad(q[2]))
		for y in range(-5, 6): for x in range(-6, 7):
			var w := Vector2(x, y * 1.5)
			var l := Vector2(w.dot(d), w.dot(d.orthogonal()))
			var raak := Vector2((l.x + 1.4) / 2.7, l.y / 2.9).length() < 1.0
			for t: float in [-1.0, 0.0, 1.0]: raak = raak or (l - Vector2(3.2 - absf(t) * 0.9, t * 2.9)).length() < 1.15
			if raak: K.meng(img, int(m.x) + x, int(m.y) + y, k, 0.62)
		for y in range(-5, 6): for x in range(-6, 7):           # een randje licht aan de onderkant: het is een kuiltje
			var a := Vector2i(int(m.x) + x, int(m.y) + y)
			if a.y > 0 and img.get_pixelv(a).a == 0.0 and img.get_pixel(a.x, a.y - 1).a > 0.5: img.set_pixelv(a, Color(Color("#FFF9E6"), 0.38))
	return K.plaat(img, 120, 80)

## Lage mist: zachte banken die langzaam heen en weer schuiven. Vier beeldjes; `hoog` en `breed` in pixels, `zaad` voor een andere bank. Nergens dichter dan de helft: dan blijft hij in de avond ook doorzichtig.
static func mist(p := {}) -> Art.Plaat:
	var breed: int = p.get("breed", 270)
	var hoog: int = p.get("hoog", 40)
	var z: int = p.get("zaad", 1)
	var k: int = p.get("beeld", 0)
	var kl: Color = Color(p.get("kleur", "#FFF1F2"))
	var sterk: float = p.get("sterk", 1.0)
	var img := Image.create_empty(breed, hoog, false, Image.FORMAT_RGBA8)
	var dx := 7.0 * sin(TAU * k / 4.0)
	var dy := 1.0 * cos(TAU * k / 4.0)
	for y in hoog:
		var h := (y + 0.5) / hoog
		var kern := smoothstep(0.0, 0.55, h) * (1.0 - smoothstep(0.72, 1.0, h))
		for x in breed:
			var n := Ruis.vlek(x + dx + 300.0, (y + dy) * 2.4, 46.0, z) * 0.66 + Ruis.vlek(x - dx * 0.7 + 300.0, (y + dy) * 2.8, 19.0, z + 5) * 0.34
			var t := clampf((n - 0.34) * 2.2, 0.0, 1.0) * kern * 4.4 * sterk
			var trap := mini(4, floori(t + (0.5 if (x + y) % 2 else 0.0)))
			if trap > 0: img.set_pixel(x, y, Color(kl, [0.0, 0.13, 0.25, 0.36, 0.46][trap]))
	return K.plaat(img, breed / 2, hoog)

## Twee ogen in het donker van het gat. `doet`: open, dicht.
static func oogjes(p := {}) -> Art.Plaat:
	var img := Image.create_empty(24, 10, false, Image.FORMAT_RGBA8)
	for x0: int in [3, 14]:
		if p.get("doet", "open") == "dicht":
			for x in 6: img.set_pixel(x0 + x, 5, Color("#C9B98E"))
			continue
		for y in 7: for x in 6: if Vector2((x - 2.5) / 3.1, (y - 3.0) / 3.6).length() < 1.0: img.set_pixel(x0 + x, y + 1, Color("#FFF0B8"))
		for y in 4: for x in 2: img.set_pixel(x0 + 2 + x, y + 3, OOG)
		img.set_pixel(x0 + 3, 3, Color.WHITE)
	return K.plaat(img, 12, 8)
