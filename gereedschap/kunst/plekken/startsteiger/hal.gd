# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Twee dingen die niet hier staan maar in de hal met de loketten (verhalen/uitgeschreven/tenzij-3.md, hoofdstukje 1), en die hier getekend worden omdat het precies dezelfde badkuip is:
## het schilderij van de oprichters in hun boot, en jouw badkuip op een karretje. Ze zitten als losse platen in dingen.png van startsteiger.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const K := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Los := preload("los.gd")

## Het schilderij, in een gouden lijst met een leeg koperen plaatje eronder. Een gans en een das met hoge hoeden, in een witte boot met vier pootjes; de das heeft een rol papier in zijn hand.
## maat 1.0: groot, om van dichtbij te bekijken (192 x 156); 0.34: zoals het in de hal aan de muur hangt. Voetpunt: middenonder.
static func schilderij(p := {}) -> Art.Plaat:
	var s: float = p.get("maat", 1.0)
	var v := Vel.new(220, 190)
	var m := Vector2(110, 84)
	var px := func(x: float, y: float) -> Array: return [m.x + x * s, m.y + y * s]
	var vlak := func(punten: Array, rij: Array, toon: Variant, o := {}) -> void: v.vh(punten.map(func(q: Array) -> Array: return px.call(q[0], q[1])), rij, toon, {"lijn": s > 0.6}.merged(o, true))
	var rond := func(x: float, y: float, rx: float, ry: float, rij: Array, toon: Variant, o := {}) -> void: v.ov(m.x + x * s, m.y + y * s, maxf(0.8, rx * s), maxf(0.8, ry * s), rij, toon, {"lijn": s > 0.6}.merged(o, true))
	var lijn := func(punten: Array, dik: float, rij: Array, toon: Variant, o := {}) -> void: v.st(punten.map(func(q: Array) -> Array: return px.call(q[0], q[1])), maxf(1.0, dik * s), rij, toon, {"lijn": s > 0.6, "kant": s > 0.6}.merged(o, true))
	# het doek: een oude lucht, een dorpje in de verte, en donker water
	for y in range(int(m.y - 52 * s), int(m.y + 52 * s) + 1): for x in range(int(m.x - 76 * s), int(m.x + 76 * s) + 1):
		var q := (Vector2(x + 0.5, y + 0.5) - m) / s
		var rand := maxf(absf(q.x) / 76.0, absf(q.y) / 52.0)
		var t := 2.2 + 2.6 * pow(rand, 3.0) + (Ruis.wolk(q.x + 200.0, q.y * 2.2 + 90.0, 26.0, 4) - 0.5) * 2.2
		if q.y > 6.0: v.zet(x, y, R.PETROL, clampi(Vel.trap(t + 1.6 - int(posmod(y, 3) == 0 and Ruis.heel(x / 5, y, 3) % 4 == 0) * 2, x, y), 1, 8))
		else: v.zet(x, y, R.KAFT, clampi(Vel.trap(t, x, y), 1, 8))
	for q: Array in [[-62, 12, 9], [-50, 9, 11], [-40, 13, 7], [44, 10, 8], [54, 12, 11], [66, 10, 8]]:
		vlak.call([[q[0], 7], [q[0], 7 - q[2]], [q[0] + q[1] * 0.5, 7 - q[2] - 6], [q[0] + q[1], 7 - q[2]], [q[0] + q[1], 7]], R.KAFT, 5, {"lijn": false, "kant": false})
	# de twee oprichters
	vlak.call([[-36, 24], [-34, 2], [-26, -5], [-12, -5], [-4, 2], [-2, 24]], R.ROOD, 5)                                          # de gans, in een rode jas
	lijn.call([[-20, 0], [-21, -14], [-18, -24]], 9.0, R.PAPIER, 2)
	rond.call(-17, -27, 9, 8, R.PAPIER, 2, {"bol": s > 0.6})
	vlak.call([[-9, -30], [3, -25], [-9, -22]], R.KOPER, 3)
	vlak.call([[-28, -33], [-7, -33], [-7, -36], [-28, -36]], R.NOOT, 7)
	vlak.call([[-25, -36], [-10, -36], [-11, -49], [-24, -49]], R.NOOT, 7)
	rond.call(-14, -28, 1.4, 1.6, R.NOOT, 9, {"kant": false, "lijn": false})
	vlak.call([[-27, -2], [-12, -2], [-19, 6]], R.PAPIER, 1, {"lijn": false})
	vlak.call([[6, 24], [8, 1], [16, -6], [30, -6], [38, 1], [40, 24]], R.BLAUW, 6)                                                 # de das, in een blauwe
	rond.call(23, -17, 12.5, 11, R.PAPIER, 2, {"bol": s > 0.6})
	for kant: int in [-1, 1]:
		vlak.call([[23 + kant * 3, -27], [23 + kant * 8, -25], [23 + kant * 7, -14], [23 + kant * 3.4, -12]], R.NOOT, 7, {"lijn": false, "kant": false})
		rond.call(23 + kant * 12, -24, 3.4, 3.4, R.NOOT, 6)
		rond.call(23 + kant * 5.4, -18, 1.1, 1.3, R.PAPIER, 0, {"kant": false, "lijn": false})
	rond.call(23, -11, 3.4, 2.4, R.NOOT, 8, {"lijn": false})
	vlak.call([[11, -28], [35, -28], [35, -31], [11, -31]], R.NOOT, 7)
	vlak.call([[14, -31], [32, -31], [31, -46], [15, -46]], R.NOOT, 7)
	lijn.call([[14, -34], [32, -34]], 2.4, R.ROOD, 5, {"lijn": false})
	lijn.call([[36, 4], [45, -2]], 6.0, R.BLAUW, 6)                                                                              # met een rol papier in zijn hand
	vlak.call([[42, -12], [51, -9], [48, 6], [39, 3]], R.PAPIER, 1)
	# de boot: wit, met vier pootjes
	for q: Array in [[-22, 41], [20, 41]]: rond.call(q[0], q[1], 4.0, 3.6, R.GOUD, 6)
	vlak.call([[-50, 8], [48, 11], [46, 24], [40, 36], [28, 43], [-28, 43], [-41, 35], [-48, 23]], R.MARMER, func(x: int, y: int) -> int: return 1 + Los._email((x + 0.5 - m.x) / (50.0 * s), ((y + 0.5 - m.y) / s - 26.0) / 18.0, x, y))
	lijn.call([[-54, 5], [-38, 8], [30, 10], [52, 10]], 6.0, R.MARMER, 2)
	for q: Array in [[-34, 42], [33, 42]]: rond.call(q[0], q[1], 6.0, 5.4, R.GOUD, 4, {"bol": s > 0.6})
	for i in 9: lijn.call([[-52 + i * 12, 47 + i % 2], [-44 + i * 12, 47 + i % 2]], 1.4, R.PAPIER, 3, {"lijn": false, "kant": false})
	# de lijst
	for y in range(int(m.y - 62 * s), int(m.y + 62 * s) + 1): for x in range(int(m.x - 86 * s), int(m.x + 86 * s) + 1):
		var q := ((Vector2(x + 0.5, y + 0.5) - m) / s).abs()
		if q.x < 76.0 and q.y < 52.0: continue
		var d := maxf(q.x - 76.0, q.y - 52.0) / 10.0
		var op := q.x - 76.0 < q.y - 52.0
		var t := 3 + int(d < 0.16) * 3 + int(d > 0.84) * 2 - int(d > 0.42 and d < 0.62) * 2
		if s > 0.6 and absf(d - 0.3) < 0.1 and posmod(int(q.x if op else q.y), 9) < 3: t = 5
		v.zet(x, y, R.GOUD, t)
	for h: Array in [[-1, -1], [1, -1], [-1, 1], [1, 1]]: rond.call(h[0] * 81, h[1] * 57, 9.0, 9.0, R.GOUD, 3, {"bol": s > 0.6}); rond.call(h[0] * 81, h[1] * 57, 3.6, 3.6, R.GOUD, 5, {"kant": false, "lijn": false})
	v.blok(m.x - 42 * s, m.y + 59 * s, m.x + 42 * s, m.y + 74 * s, R.KOPER, 3, {"rond": 2.0 * s})
	if s > 0.6: v.blok(m.x - 38, m.y + 62, m.x + 38, m.y + 71, R.KOPER, 1, {"kant": false, "lijn": false})
	v.omlijn(7)
	return v.plaat(Vector2i(int(m.x), int(m.y + 74 * s)), func(_x: int, _y: int) -> float: return 0.5)

## Jouw badkuip op een laag karretje, om hem de hal in te rijden. eend: er zit iemand in. Voetpunt: middenonder, op de grond.
static func kar(p := {}) -> Art.Plaat:
	var bad: Art.Plaat = Los.badkuip({"droog": true, "stand": "eend" if p.get("eend", false) else ""})
	var v := Vel.new(270, 360)
	var m := Vector2(M.BAD)
	v.blok(m.x - 34, m.y + 1, m.x + 34, m.y + 6, R.HOUT, 3)
	v.st([[m.x - 34, m.y + 3], [m.x - 50, m.y - 14], [m.x - 54, m.y - 16]], 2.6, R.HOUT, 3)
	for x: int in [-24, 24]:
		v.ov(m.x + x, m.y + 8, 5.4, 5.4, R.IJZER, 4, {"bol": true})
		v.ov(m.x + x, m.y + 8, 1.8, 1.8, R.GOUD, 2, {"kant": false, "lijn": false})
	v.omlijn(6)
	var onder := v.plaat(Vector2i(M.BAD) + Vector2i(0, 13), func(_x: int, _y: int) -> float: return 0.6)
	var x0 := mini(onder.dx, bad.dx)
	var y0 := bad.dy - 13
	var img := Image.create_empty(maxi(onder.dx + onder.img.get_width(), bad.dx + bad.img.get_width()) - x0, 1 - y0 + 1, false, Image.FORMAT_RGBA8)
	img.blend_rect(onder.img, Rect2i(Vector2i.ZERO, onder.img.get_size()), Vector2i(onder.dx - x0, onder.dy - y0))
	img.blend_rect(bad.img, Rect2i(Vector2i.ZERO, bad.img.get_size()), Vector2i(bad.dx - x0, 0))
	return Art.Plaat.new(img, x0, y0)
