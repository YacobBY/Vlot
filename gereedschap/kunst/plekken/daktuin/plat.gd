# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat in de daktuin plat getekend is: de gieter, de duiven, en de tomatenplanten vlak voor je neus.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const ZINK := [Color("#F4F7FA"), Color("#D9E0E9"), Color("#B9C4D3"), Color("#98A5BA"), Color("#7988A2"), Color("#606E8A")]
const VEER := [Color("#E6EBF5"), Color("#C6CFE2"), Color("#A5B0CB"), Color("#8792B3"), Color("#6C7799")]
const ROOD := [Color("#FFD0B8"), Color("#F58F74"), Color("#E36553"), Color("#C34A4A"), Color("#9B3C4A")]
const OOG := Color("#3F3546")

static func tabel() -> Dictionary: return {"gieter_": gieter_, "duiven": duiven, "tomaten_voor": tomaten_voor, "bijen": bijen, "antenne": antenne}

static func _knip(img: Image, dx: int, dy: int) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), dx + r.position.x, dy + r.position.y)

## De gieter staat, of giet (beeld 1).
static func gieter_(p := {}) -> Art.Plaat:
	var t := Penseel.new(60, 50)
	if int(p.get("beeld", 0)) == 0:
		t.ring(24, 26, 10, 13, 2.2, ZINK, {"toon": 3, "van": 180, "tot": 360})
		t.st([[33, 40], [45, 28], [48, 22]], 3.6, ZINK, {"toon": 2})
		t.vh([[44, 23], [47, 17], [54, 20], [51, 26]], ZINK, {"toon": 1})
		t.vh([[13, 26], [35, 26], [36, 45], [12, 45]], ZINK, {"toon": 2})
		t.ov(24, 45, 12, 2.6, ZINK, {"toon": 4, "lijn": false, "glad": true})
		t.bk(12.5, 34, 35.5, 36, ZINK, {"toon": 3, "lijn": false, "glad": true})
		t.ov(24, 26, 11, 3.0, ZINK, {"toon": 1})
		t.ov(24, 26, 8.6, 1.9, Palet.BLAUW, {"toon": 3, "glad": true, "lijn": false})
	else:
		t.ring(16, 16, 11, 11, 2.2, ZINK, {"toon": 3, "van": 140, "tot": 320})
		t.vh([[8, 16], [28, 6], [36, 23], [17, 33]], ZINK, {"toon": 2})
		t.ov(18, 11, 10.5, 3.0, ZINK, {"toon": 1, "hoek": -27})
		t.st([[32, 21], [46, 23], [50, 21]], 3.6, ZINK, {"toon": 2})
		t.vh([[48, 24], [49, 17], [56, 20], [54, 27]], ZINK, {"toon": 1})
		for q: Array in [[54, 30], [57, 33], [53, 35], [56, 38], [58, 42], [54, 42], [57, 46], [52, 46]]: t.stip([[q[0], q[1]], [q[0], int(q[1]) + 1]], Palet.WATER[1])
	return Art.Plaat.new(t.klaar(), -24, -46)

static func _duif(t: Penseel, x: float, y: float, doet: String, links: bool) -> void:
	var s := -1.0 if links else 1.0
	var op := 4.0 if doet == "op" else 0.0
	y -= op
	t.st([[x - 1, y - 2], [x - 1, y + 1 + op * 0.4]], 1.2, Palet.ROZE, {"toon": 3, "lijn": false, "glad": true})
	t.st([[x + 2, y - 2], [x + 2, y + 1 + op * 0.4]], 1.2, Palet.ROZE, {"toon": 3, "lijn": false, "glad": true})
	t.vh([[x - s * 4, y - 7], [x - s * 12, y - 5], [x - s * 11, y - 3], [x - s * 3, y - 3]], VEER, {"toon": 3})
	t.ov(x, y - 6.4, 6.6, 4.8, VEER, {"toon": 1, "bol": true})
	var k := Vector2(x + s * 5.0, y - 13.0)
	if doet == "pik": k = Vector2(x + s * 8.0, y - 3.4)
	elif doet == "kijk": k = Vector2(x + s * 4.0, y - 14.0)
	t.st([[x + s * 3.4, y - 8], [k.x, k.y + 1]], 4.6, [Color("#A9D0BE"), Color("#8AB6B4"), Color("#8F90BE"), Color("#7D74A6")], {"toon": 2, "lijn": false})
	t.ov(k.x, k.y, 3.1, 2.9, VEER, {"toon": 2})
	var b := Vector2(s * 4.6, 0.8) if doet != "pik" else Vector2(s * 2.6, 3.4)
	t.st([[k.x + b.x * 0.6, k.y + b.y * 0.6], [k.x + b.x, k.y + b.y]], 1.5, Palet.HERFST, {"toon": 2, "lijn": false, "glad": true})
	t.stip([[int(k.x + s * 0.6), int(k.y - 1)]], OOG)
	if doet == "op":
		t.vh([[x - s * 3, y - 9], [x - s * 9, y - 21], [x - s * 2, y - 19], [x + s * 4, y - 9]], VEER, {"toon": 1})
		t.vh([[x - s * 1, y - 9], [x + s * 2, y - 22], [x + s * 7, y - 18], [x + s * 5, y - 9]], VEER, {"toon": 2})
	elif doet == "neer": t.vh([[x - s * 4, y - 8], [x - s * 10, y + 1], [x - s * 1, y - 1], [x + s * 4, y - 7]], VEER, {"toon": 2})
	else:
		t.ov(x - s * 1.6, y - 6.4, 5.0, 2.9, VEER, {"toon": 2, "hoek": s * 12.0})
		t.st([[x - s * 5, y - 6.6], [x - s * 1, y - 4.4]], 1.1, VEER, {"toon": 0, "lijn": false, "glad": true})

## Drie duiven op het dak; een heeft een tasje om. beeld 0 tot 3: ze pikken, kijken, en een fladdert op.
static func duiven(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(84, 52)
	_duif(t, 18, 34, ["pik", "staat", "kijk", "pik"][k], false)
	_duif(t, 62, 30, ["staat", "kijk", "op", "neer"][k], true)
	_duif(t, 42, 46, ["staat", "pik", "pik", "staat"][k], false)
	var d := 0.0
	t.st([[39 + d, 36], [44 + d, 41]], 1.0, Palet.HOUT, {"toon": 4, "lijn": false, "glad": true})      # het tasje van de postduif
	t.bk(42, 40, 47, 44, Palet.ROOD, {"toon": 2})
	return _knip(t.klaar(), -42, -46)

static func bijen(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(60, 50, false, Image.FORMAT_RGBA8)
	for i in 3:
		var a := TAU * (k / 6.0 + i / 3.0)
		var x := int(30 + cos(a) * (16 + i * 4))
		var y := int(24 + sin(a * 2.0 + i) * (8 + i * 3))
		for q: Array in [[0, 0, "#F2C14E"], [1, 0, "#5B4A55"], [2, 0, "#F2C14E"], [1, -1, "#F4FAFB"], [0, -1, "#DCECF2"]]: img.set_pixel(x + int(q[0]), y + int(q[1]), Color(q[2]))
	return Art.Plaat.new(img, -30, -30)

## Tomatenplanten vooraan in beeld.
static func tomaten_voor(p := {}) -> Art.Plaat:
	var z: int = p.get("zaad", 1)
	var om_: bool = p.get("om", false)
	var t := Penseel.new(110, 96)
	var groen: Array = [Color("#DDEFA2"), Color("#B7D98A"), Color("#8DBD76"), Color("#68A06C"), Color("#4F8566"), Color("#3E6B5E")]
	for s: Array in [[[30, 96], [26, 60], [34, 24]], [[62, 96], [66, 66], [58, 44]], [[86, 96], [90, 76], [84, 62]]]: t.slinger(s, 3.0, groen, {"toon": 4})
	var blad := func(x: float, y: float, a: float, m: float, toon: int) -> void:
		for q: Array in [[0, 1.0], [-46, 0.72], [46, 0.72], [-80, 0.5], [80, 0.5]]:
			var r := deg_to_rad(a + float(q[0]))
			t.ov(x + cos(r) * 8.0 * m * float(q[1]), y + sin(r) * 8.0 * m * float(q[1]), 8.0 * m * float(q[1]), 3.6 * m * float(q[1]), groen, {"toon": toon, "hoek": a + float(q[0]), "lijn": true})
	for q: Array in [[26, 62, 200, 1.1, 3], [30, 46, -20, 1.0, 2], [34, 24, -80, 1.0, 1], [28, 78, 160, 1.1, 4], [34, 70, 10, 1.1, 3], [64, 66, 190, 1.0, 3], [60, 46, -60, 1.0, 1], [66, 74, -10, 1.1, 2], [62, 88, 200, 1.1, 4], [86, 64, -70, 0.9, 1], [90, 78, 0, 1.0, 2], [84, 86, 180, 1.0, 4]]:
		blad.call(float(q[0]), float(q[1]), float(q[2]) + (Ruis.punt(int(q[0]), int(q[1]), z) - 0.5) * 24.0, q[3], q[4])
	for q: Array in [[40, 58, 5.6, 0], [47, 66, 5.0, 0], [72, 86, 5.4, 1], [22, 88, 5.2, 0], [80, 92, 4.6, 0]]:
		t.ov(q[0], q[1], q[2], float(q[2]) * 0.94, ROOD if q[3] == 0 else Palet.LOOF, {"toon": 2, "bol": true})
		for i in 3: t.st([[q[0], float(q[1]) - float(q[2]) + 0.6], [float(q[0]) - 3 + i * 3, float(q[1]) - float(q[2]) + 1.8]], 1.2, groen, {"toon": 3, "lijn": false, "glad": true})
	var img := t.klaar()
	if om_: img.flip_x()
	return Art.Plaat.new(img, -55, -92)

## De oude antenne, in drie standen: dunne buizen, schuin van boven gezien.
static func antenne(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(90, 76, false, Image.FORMAT_RGBA8)
	var lijn := func(a: Vector2, c: Vector2, kl: Color, dik: int) -> void:
		var n := int(a.distance_to(c)) * 2 + 1
		for i in n:
			var q := a.lerp(c, i / float(n))
			for d in dik: if q.x >= 0 and q.y + d >= 0 and q.x < 90 and q.y + d < 76: img.set_pixel(int(q.x), int(q.y) + d, kl if d == 0 else kl.darkened(0.28))
	var voet := Vector2(44, 74)
	var top := Vector2(44, 30)
	for y in range(18, 75): for d in 2: img.set_pixel(44 + d, y, Color("#5C607A") if d == 0 else Color("#8F95AC"))
	var hoek: float = [0.46, -0.10, 2.62][k]                               # waar hij heen wijst
	var r := Vector2(cos(hoek), sin(hoek) * 0.62)
	var d := Vector2(-sin(hoek), cos(hoek) * 0.62)
	lijn.call(top - r * 24.0, top + r * 28.0, Color("#7C8199"), 2)
	for i in 7:
		var m := top + r * (-22.0 + i * 8.0)
		var half := 17.0 - i * 1.9
		lijn.call(m - d * half, m + d * half, Color("#B4BACB"), 2)
	lijn.call(Vector2(44, 46), top + r * 12.0, Color("#7C8199"), 1)
	lijn.call(Vector2(38, 20), Vector2(51, 20), Color("#B4BACB"), 2)
	for q: Array in [[38, 62], [50, 64]]: lijn.call(Vector2(44, 44), Vector2(q[0], 74), Color("#9AA0B4"), 1)       # tuidraden
	return Art.Plaat.new(img, -44, -74)
