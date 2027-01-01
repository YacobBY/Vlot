# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat mensen allemaal kwijtraken: paraplu's, hoeden, koffers, een tuba, een buste zonder neus ... Elke functie tekent een ding op een doek, met (x, y) midden onder, en bijna alles krijgt een kaartje.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const Ruis := preload("res://kern/ruis.gd")

static func _punt(x: float, y: float, a: float, langs: float, dwars: float) -> Array:
	return [x + sin(a) * langs + cos(a) * dwars, y - cos(a) * langs + sin(a) * dwars]

## Een kaartje aan een touwtje: van (x, y) hangt het dx opzij en dy omlaag.
static func kaartje(v: Vel, x: float, y: float, dx := 3.0, dy := 6.0) -> void:
	v.st([[x, y], [x + dx, y + dy]], 1.0, R.KAFT, 2, {"kant": false, "lijn": false})
	v.blok(x + dx - 3, y + dy, x + dx + 3, y + dy + 8, R.PAPIER, 1, {"rond": 0.8})
	v.zet(int(x + dx), int(y + dy) + 1, R.ROOD, 4)
	for i in 2: for k in 3 - i: v.zet(int(x + dx) - 1 + k, int(y + dy) + 4 + i * 2, R.PAPIER, 5)

## Een dichte paraplu die met zijn punt op (x, y) staat en `graden` scheef leunt. greep: "haak" of "knop".
static func paraplu(v: Vel, x: float, y: float, graden: float, lang: float, rij: Array, toon := 4, greep := "haak", hout: Array = R.HOUT) -> void:
	var a := deg_to_rad(graden)
	var p := func(l: float, d: float) -> Array: return _punt(x, y, a, l, d)
	v.st([p.call(0.0, 0.0), p.call(6.0, 0.0)], 1.4, R.IJZER, 2)
	v.st([p.call(lang * 0.66, 0.0), p.call(lang * 0.88, 0.0)], 1.8, R.IJZER, 2)
	var om := [p.call(5.0, -1.0), p.call(lang * 0.25, -2.6), p.call(lang * 0.5, -3.9), p.call(lang * 0.66, -3.4), p.call(lang * 0.72, -1.4), p.call(lang * 0.72, 1.4), p.call(lang * 0.66, 3.4), p.call(lang * 0.5, 3.9), p.call(lang * 0.25, 2.6), p.call(5.0, 1.0)]
	v.vh(om, rij, func(px: int, py: int) -> int:
		var q := (Vector2(px + 0.5 - x, py + 0.5 - y)).rotated(-a)      # q.x dwars, -q.y langs
		var t := toon + (2 if q.x < -1.8 else 0 if q.x < 0.4 else -1 if q.x < 1.8 else 0)
		if absf(fposmod(q.x * 1.3 - q.y * 0.16, 3.0) - 1.5) < 0.42: t += 1      # de plooien draaien een beetje mee
		if absf(-q.y - lang * 0.47) < 1.2: t += 2                                 # het bandje
		return t)
	if greep == "haak":
		var h := lang * 0.88
		v.slinger([p.call(h - 2, 0.0), p.call(h + 5, 0.0), p.call(h + 9, 2.2), p.call(h + 10, 5.0), p.call(h + 8, 7.4), p.call(h + 5, 7.6)], 2.6, hout, 3)
	else: 
		var k: Array = p.call(lang * 0.92, 0.0)
		v.ov(k[0], k[1], 3.0, 3.0, hout, 3, {"bol": true})

static func hoed(v: Vel, x: float, y: float, soort: String, rij: Array, toon := 4) -> void:
	match soort:
		"bolhoed":
			v._vorm(Rect2(x - 9, y - 14, 18, 26), func(q: Vector2) -> bool: return q.y < y - 2 and ((q - Vector2(x, y - 2)) / Vector2(9, 12)).length() < 1.0, rij, toon, {"bol": true})
			for xx in range(int(x) - 9, int(x) + 9): v.zet(xx, int(y) - 4, R.NOOT, 7); v.zet(xx, int(y) - 5, R.NOOT, 6)
			v.blok(x - 14, y - 3, x + 14, y, rij, toon, {"rond": 1.4})
		"hoog":
			v.vh([[x - 8, y - 2], [x - 9, y - 21], [x + 9, y - 21], [x + 8, y - 2]], rij, func(px: int, _y: int) -> int: return toon + (2 if px < x - 5 else -1 if px > x + 1 and px < x + 5 else 0))
			v.ov(x, y - 21, 9, 2.0, rij, toon - 1)
			v.blok(x - 8, y - 7, x + 8, y - 3, R.ROOD, 4, {"lijn": false})
			v.blok(x - 14, y - 3, x + 14, y, rij, toon, {"rond": 1.4})
		"stro":
			v.blok(x - 8, y - 11, x + 8, y - 2, R.KAFT, func(px: int, py: int) -> int: return 2 + int(posmod(px + py, 3) == 0), {"rond": 2.0})
			v.blok(x - 8, y - 6, x + 8, y - 3, rij, toon, {"lijn": false})
			v.blok(x - 15, y - 3, x + 15, y, R.KAFT, func(px: int, _y: int) -> int: return 2 + int(posmod(px, 3) == 0), {"rond": 1.4})
		"pet":
			v.ov(x - 1, y - 6, 11, 6, rij, toon, {"bol": true})
			v.blok(x + 4, y - 4, x + 15, y - 1, rij, toon + 1, {"rond": 1.4})
			v.ov(x - 1, y - 12, 1.6, 1.4, rij, toon - 1)

static func koffer(v: Vel, x: float, y: float, b: float, h: float, rij: Array, toon := 4) -> void:
	v.slinger([[x - 6, y - h], [x - 5, y - h - 4], [x + 5, y - h - 4], [x + 6, y - h]], 2.0, R.NOOT, 5)
	v.blok(x - b * 0.5, y - h, x + b * 0.5, y, rij, func(px: int, py: int) -> int: return toon + int(Ruis.punt(px / 3, py / 2, int(b)) < 0.14), {"rond": 2.4})
	for s: float in [-0.30, 0.30]:
		v.blok(x + b * s - 1.5, y - h, x + b * s + 1.5, y, R.NOOT, 5, {"lijn": false})
		v.blok(x + b * s - 2, y - h * 0.62, x + b * s + 2, y - h * 0.62 + 3, R.KOPER, 2, {"lijn": false})
	for yy in [int(y - h * 0.72)]: for xx in range(int(x - b * 0.5) + 1, int(x + b * 0.5) - 1): v.tint(xx, yy, 2)
	for s: Array in [[x - b * 0.5, y - h], [x + b * 0.5 - 4, y - h], [x - b * 0.5, y - 4], [x + b * 0.5 - 4, y - 4]]: v.blok(s[0], s[1], s[0] + 4, s[1] + 4, R.NOOT, 4, {"lijn": false, "rond": 1.4})

## Een losse handschoen, met de vingers omhoog; (x, y) = het midden van de manchet.
static func handschoen(v: Vel, x: float, y: float, graden: float, rij: Array, toon := 3, want := false, rand: Array = R.PAPIER) -> void:
	var a := deg_to_rad(graden)
	var p := func(l: float, d: float) -> Array: return _punt(x, y, a, l, d)
	if want: v.st([p.call(8.0, 0.0), p.call(16.0, 0.0)], 11.0, rij, toon)
	else:
		for f: Array in [[-4.2, 19.0, -5.4], [-1.4, 22.0, -1.8], [1.6, 22.0, 2.0], [4.4, 19.4, 5.6]]: v.st([p.call(11.0, f[0]), p.call(f[1], f[2])], 3.2, rij, toon)
		v.st([p.call(7.0, 0.0), p.call(11.0, 0.0)], 11.4, rij, toon, {"lijn": false})
	v.st([p.call(7.0, 4.0), p.call(11.0, 8.6), p.call(13.0, 9.4)], 3.6, rij, toon)
	v.st([p.call(1.5, -3.2), p.call(1.5, 3.2)], 4.4, rand, 2)

static func laars(v: Vel, x: float, y: float, rij: Array, toon := 4, kant := 1.0) -> void:
	v.vh([[x - 6 * kant, y - 26], [x + 4 * kant, y - 26], [x + 4 * kant, y - 10], [x + 12 * kant, y - 7], [x + 14 * kant, y - 2], [x - 6 * kant, y - 2]], rij, func(px: int, _y: int) -> int: return toon + (1 if px < x - 3 else -1 if px > x and px < x + 3 else 0))
	v.vh([[x - 7 * kant, y - 2], [x + 15 * kant, y - 2], [x + 15 * kant, y], [x - 7 * kant, y]], R.NOOT, 7)
	v.blok(minf(x - 7 * kant, x + 5 * kant), y - 27, maxf(x - 7 * kant, x + 5 * kant), y - 23, rij, toon - 1)

static func wekker(v: Vel, x: float, y: float, r: float, rij: Array, wijzer := 0.0) -> void:
	for k: float in [-1.0, 1.0]:
		v.st([[x + k * r * 0.5, y - r], [x + k * r * 0.8, y]], 2.0, R.KOPER, 4)
		v.ov(x + k * r * 0.62, y - r * 2.0 - 0.5, r * 0.46, r * 0.36, R.KOPER, 2, {"bol": true})
	v.ov(x, y - r - 1, r, r, rij, 4)
	v.ov(x, y - r - 1, r - 2.2, r - 2.2, R.PAPIER, 1, {"kant": false})
	var d := Vector2.UP.rotated(wijzer) * (r - 4.0)
	v.st([[x, y - r - 1], [x + d.x, y - r - 1 + d.y]], 1.2, R.NOOT, 7, {"kant": false, "lijn": false})
	v.st([[x, y - r - 1], [x + 2.4, y - r - 1]], 1.2, R.NOOT, 7, {"kant": false, "lijn": false})

static func bal(v: Vel, x: float, y: float, r: float, rij: Array, ander: Array) -> void:
	v.ov(x, y - r, r, r, rij, 3, {"bol": true})
	for yy in range(int(y - 2 * r), int(y)): for xx in range(int(x - r), int(x + r) + 1):
		var u := (Vector2(xx + 0.5 - x, yy + 0.5 - y + r) / r).rotated(0.5)
		if u.length() < 0.96 and absf(u.x - 0.3 * u.x * u.y * u.y) < 0.30: v.zet(xx, yy, ander, 1 + int(u.length() > 0.72) + int(u.y > 0.4))

## Een knuffelbeer die al heel lang wacht.
static func beer(v: Vel, x: float, y: float) -> void:
	for k: float in [-1.0, 1.0]:
		v.ov(x + k * 7.4, y - 37, 3.8, 3.6, R.KAFT, 4)
		v.ov(x + k * 7.4, y - 37, 1.7, 1.6, R.ROOD, 3, {"kant": false, "lijn": false})
		v.st([[x + k * 7, y - 19], [x + k * 11, y - 11]], 6.2, R.KAFT, 4)
	v.ov(x, y - 12, 9.0, 11.0, R.KAFT, 3, {"bol": true})
	v.ov(x, y - 10, 5.2, 6.6, R.KAFT, 2, {"kant": false, "lijn": false})
	for k: float in [-1.0, 1.0]:
		v.ov(x + k * 9, y - 4.6, 5.4, 4.6, R.KAFT, 3, {"bol": true})
		v.ov(x + k * 9.4, y - 4.2, 2.4, 2.2, R.KAFT, 1, {"kant": false, "lijn": false})
	v.ov(x, y - 29, 10.0, 9.0, R.KAFT, 3, {"bol": true})
	v.ov(x, y - 26, 4.4, 3.4, R.KAFT, 1, {"kant": false, "lijn": false})
	v.blok(x - 1.5, y - 28, x + 1.5, y - 26, R.NOOT, 7, {"kant": false, "lijn": false})
	v.zet(int(x), int(y) - 25, R.NOOT, 6)
	for k: int in [-5, 3]: v.blok(x + k, y - 32, x + k + 2, y - 30, R.NOOT, 8, {"kant": false, "lijn": false})
	v.st([[x - 6, y - 20], [x, y - 18.6], [x + 6, y - 20]], 2.6, R.ROOD, 3)

static func kooi(v: Vel, x: float, y: float) -> void:
	v.ov(x, y - 41, 2.0, 2.0, R.GOUD, 3)
	var op := func(u: float) -> float: return -24.0 - 14.0 * sqrt(maxf(0.0, 1.0 - u * u))
	for i in range(-5, 6):
		var u := i / 5.0
		v.st([[x + u * 12, y - 3], [x + u * 12, y - 24], [x + u * 8.6, y + op.call(u * 0.72)], [x, y - 39]], 1.0, R.GOUD, 4 if i < 0 else 3, {"kant": false, "lijn": false})
	for yy: float in [-24.0, -13.0]: v.blok(x - 12.5, y + yy, x + 12.5, y + yy + 1, R.GOUD, 3, {"kant": false, "lijn": false})
	v.blok(x - 13, y - 4, x + 13, y, R.GOUD, 4, {"rond": 1.0})
	v.st([[x - 3, y - 20], [x + 4, y - 20]], 1.0, R.HOUT, 3, {"lijn": false})

static func wereldbol(v: Vel, x: float, y: float) -> void:
	v.blok(x - 8, y - 3, x + 8, y, R.NOOT, 3, {"rond": 1.2})
	v.blok(x - 1.5, y - 9, x + 1.5, y - 2, R.NOOT, 3)
	v.slinger([[x + 7, y - 30], [x + 14, y - 19], [x + 9, y - 8], [x, y - 6]], 1.8, R.KOPER, 3)
	v.ov(x, y - 19, 11, 11, R.BLAUW, 3, {"bol": true})
	for yy in range(int(y) - 30, int(y) - 8): for xx in range(int(x) - 11, int(x) + 11):
		var q := Vector2(xx + 0.5 - x, yy + 0.5 - y + 19)
		if q.length() < 10.2 and Ruis.vlek(xx * 1.0, yy * 1.2, 6.0, 9) > 0.55: v.zet(xx, yy, R.GROEN, 3 + int(q.x < -4) - int(q.x > 2 and q.y < 0))

## Een krat van latten; wat erin zit teken je eerst.
static func krat(v: Vel, x0: float, y0: float, x1: float, y1: float, rij: Array = R.HOUT, toon := 4) -> void:
	var hoog := (y1 - y0) / 3.0
	for i in 3: v.blok(x0, y0 + i * hoog + 0.6, x1, y0 + (i + 1) * hoog - 0.4, rij, func(px: int, py: int) -> int: return toon + int(Ruis.punt(floori((px + i * 7) / 7.0), py, int(x0)) < 0.2))
	for x: float in [x0, x1 - 4]: v.blok(x, y0, x + 4, y1, rij, toon - 1)
	for q: Array in [[x0 + 1, y0 + 3], [x1 - 3, y0 + 3], [x0 + 1, y1 - 4], [x1 - 3, y1 - 4]]: v.zet(int(q[0]), int(q[1]), R.NOOT, 7)

static func sok(v: Vel, x: float, y: float, kant: float, rij: Array, ander: Array) -> void:
	v.st([[x, y], [x, y - 11], [x + 5 * kant, y - 14]], 5.4, rij, func(_x: int, py: int) -> int: return 3 + int(posmod(py, 4) < 2) * 2)
	v.ov(x + 6 * kant, y - 14, 2.8, 2.6, ander, 2, {"lijn": false})

## De tuba: een dikke bocht van koper, met een grote beker naar rechtsboven. (x, y) = midden onder. bol: zoveel groter is de beker (hij toetert).
static func tuba(v: Vel, x: float, y: float, bol := 0.0) -> void:
	v.slinger([[x + 12, y - 30], [x + 13, y - 12], [x + 7, y - 4.6], [x - 4, y - 4], [x - 13, y - 9], [x - 15, y - 20], [x - 12, y - 32], [x - 4, y - 36], [x + 4, y - 32], [x + 5, y - 20], [x, y - 14]], 6.4, R.GOUD, 4)
	for i in 3:
		v.blok(x - 8 + i * 5, y - 29, x - 5 + i * 5, y - 14, R.GOUD, 3)
		v.blok(x - 8.5 + i * 5, y - 32, x - 4.5 + i * 5, y - 29, R.PAPIER, 2)
	v.slinger([[x - 12, y - 30], [x - 17, y - 36], [x - 20, y - 36]], 2.4, R.GOUD, 3)      # het mondstuk
	v.blok(x - 23, y - 38, x - 20, y - 33, R.GOUD, 2)
	v.vh([[x + 8.6, y - 24], [x + 15.4, y - 24], [x + 17, y - 36], [x + 25 + bol, y - 47 - bol * 0.4], [x - 1 - bol, y - 47 - bol * 0.4], [x + 7, y - 36]], R.GOUD, func(px: int, _y: int) -> int: return 4 if px < x + 7 else 2 if px > x + 11 and px < x + 15 else 3)
	v.ov(x + 12, y - 47 - bol * 0.4, 13.4 + bol, 4.6 + bol * 0.3, R.GOUD, 2)
	v.ov(x + 12, y - 46.6 - bol * 0.4, 11.0 + bol, 3.2 + bol * 0.3, R.NOOT, 7, {"kant": false, "lijn": false})

## Een deftige meneer van marmer. Zijn neus is ergens onderweg gebleven. niest: zijn ogen dicht.
static func buste(v: Vel, x: float, y: float, niest := false) -> void:
	v.blok(x - 9, y - 6, x + 9, y, R.MARMER, 4, {"rond": 1.0})
	v.blok(x - 5, y - 11, x + 5, y - 5, R.MARMER, 4)
	v.vh([[x - 16, y - 13], [x - 14, y - 19], [x - 5, y - 23], [x + 5, y - 23], [x + 14, y - 19], [x + 16, y - 13], [x + 9, y - 10], [x - 9, y - 10]], R.MARMER, func(px: int, py: int) -> int: return 3 + int(px < x - 6) + int(posmod(px + py * 2, 9) == 0))
	v.blok(x - 4, y - 28, x + 4, y - 20, R.MARMER, 4)
	v.ov(x, y - 35, 9.0, 11.0, R.MARMER, 2, {"bol": true})
	for q: Array in [[-8, -41], [-4, -45], [1, -46], [6, -44], [9, -40], [-9, -36], [9, -35]]: v.ov(x + q[0], y + q[1], 3.2, 3.0, R.MARMER, 3, {"bol": true})      # krullen
	for k: float in [-1.0, 1.0]:
		v.st([[x + k * 2, y - 39.4], [x + k * 6, y - 39.0 + (0.8 if niest else 0.0)]], 1.2, R.MARMER, 6, {"kant": false, "lijn": false})
		if niest: v.st([[x + k * 2, y - 36.4], [x + k * 6, y - 37.2]], 1.2, R.MARMER, 7, {"kant": false, "lijn": false})
		else: v.ov(x + k * 4, y - 36.6, 1.9, 1.4, R.MARMER, 5, {"kant": false, "lijn": false})
	v.vh([[x - 2, y - 36], [x + 2, y - 36.4], [x + 3, y - 32.6], [x + 0.6, y - 31], [x - 2.6, y - 32]], R.MARMER, 6, {"kant": false, "lijn": false})      # hier zat een neus
	v.zet(int(x), int(y) - 34, R.MARMER, 8); v.zet(int(x) + 1, int(y) - 33, R.MARMER, 7)
	if niest: v.ov(x, y - 28.4, 2.4, 1.8, R.MARMER, 7, {"kant": false, "lijn": false})
	else: v.st([[x - 3, y - 28.6], [x + 3, y - 29.0]], 1.2, R.MARMER, 6, {"kant": false, "lijn": false})

## Een gebit in een glas water. open: het klappert.
static func gebit(v: Vel, x: float, y: float, open := 0.0) -> void:
	v.blok(x - 7, y - 17, x + 7, y, R.BLAUW, 4, {"rond": 1.4})
	v.blok(x - 6, y - 12, x + 6, y - 1, R.BLAUW, 3, {"kant": false, "lijn": false})
	for xx in range(int(x) - 6, int(x) + 6): v.zet(xx, int(y) - 13, R.BLAUW, 1)
	v.blok(x - 4.5, y - 9 - open, x + 4.5, y - 7 - open, R.ROOD, 2, {"kant": false, "lijn": false, "rond": 1.0})
	v.blok(x - 4.5, y - 7 - open, x + 4.5, y - 5 - open, R.PAPIER, func(px: int, _y: int) -> int: return 0 if posmod(px, 2) else 2, {"kant": false, "lijn": false})
	v.blok(x - 4.5, y - 5, x + 4.5, y - 3, R.PAPIER, func(px: int, _y: int) -> int: return 2 if posmod(px, 2) else 0, {"kant": false, "lijn": false})
	v.blok(x - 4.5, y - 3, x + 4.5, y - 1, R.ROOD, 2, {"kant": false, "lijn": false, "rond": 1.0})
	for yy in range(int(y) - 15, int(y) - 3): v.zet(int(x) + 5, yy, R.BLAUW, 0)
