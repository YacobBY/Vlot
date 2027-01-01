# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alle klokken aan de muur. teken(soort, straal, zaad, opties) geeft een klein doek met de klok in het midden (MIDDEN); geen twee wijzen er hetzelfde aan.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const MIDDEN := 36
const C := 36.5
const SOORTEN := ["rond", "acht", "vierkant", "huis", "zon", "ster", "slinger", "horloge", "schip", "maan", "ei", "vis", "pan", "bloem", "gezicht", "slak", "theepot", "appel", "tand", "wolk"]

static func _rand(z: int) -> Array: return [R.NOOT, R.HOUT, R.GOUD, R.KOPER, R.ROOD, R.BLAUW, R.GROEN, R.LILA, R.PAPIER, R.NOOT, R.GOUD, R.IJZER][Ruis.heel(z, 3, 5) % 12]

static func wijzers(v: Vel, x: float, y: float, r: float, a: float, b: float, rij: Array = R.NOOT, toon := 7) -> void:
	var p := Vector2(x, y)
	var q := p + Vector2.from_angle(a) * r * 0.48
	var s := p + Vector2.from_angle(b) * r * 0.76
	v.st([[x, y], [q.x, q.y]], 1.7 if r >= 9 else 1.1, rij, toon, {"kant": false, "lijn": false})
	v.st([[x, y], [s.x, s.y]], 1.1, rij, toon, {"kant": false, "lijn": false})
	if r >= 6: v.zet(int(x), int(y), R.KOPER, 3)

static func plaat(v: Vel, x: float, y: float, r: float, a: float, b: float, rij: Array = R.PAPIER, toon := 1) -> void:
	v.ov(x, y, r, r, rij, toon, {"kant": false})
	for py in range(int(y - r), int(y + r) + 1):                            # de rand werpt een smal schaduwtje op de plaat
		for px in range(int(x - r), int(x + r) + 1):
			var q := Vector2(px + 0.5 - x, py + 0.5 - y)
			if q.length() <= r and (q + Vector2(1.1, -1.1)).length() > r: v.tint(px, py, 2)
	var n := 12 if r >= 8 else 4
	if r >= 4.5:
		for i in n:
			var q := Vector2.from_angle(i * TAU / n) * (r - 1.7)
			v.zet(floori(x + q.x), floori(y + q.y), R.NOOT, 6 if n == 4 or i % 3 == 0 else 4)
	wijzers(v, x, y, r, a, b)

static func teken(soort: String, r: float, z: int, o := {}) -> Vel:
	var v := Vel.new(73, 73)
	var a: float = o.get("a", Ruis.punt(z, 1, 5) * TAU)
	var b: float = o.get("b", Ruis.punt(z, 2, 5) * TAU)
	var rij: Array = o.get("rij", _rand(z))
	match soort:
		"rond":
			v.ov(C, C, r + 3.0, r + 3.0, rij, 4)
			if r > 7: v.ov(C, C, r + 1.2, r + 1.2, rij, 5, {"kant": false, "lijn": false})
			plaat(v, C, C, r, a, b)
		"acht":
			var p := []
			for i in 8: p.append([C + cos((i + 0.5) * TAU / 8.0) * (r + 4.6), C + sin((i + 0.5) * TAU / 8.0) * (r + 4.6)])
			v.vh(p, rij, 4)
			v.ov(C, C, r + 1.4, r + 1.4, R.GOUD, 3, {"kant": false})
			plaat(v, C, C, r, a, b)
		"vierkant":
			v.blok(C - r - 3, C - r - 3, C + r + 3, C + r + 3, rij, 4, {"rond": 2.0})
			for k: Array in [[-1, -1], [1, -1], [-1, 1], [1, 1]]: v.zet(int(C + k[0] * (r + 0.6)), int(C + k[1] * (r + 0.6)), R.GOUD, 2)
			plaat(v, C, C, r, a, b)
		"huis":
			v.blok(C - r - 2, C - r * 0.6, C + r + 2, C + r + 4, rij, 4)
			v.vh([[C - r - 5.5, C - r * 0.45], [C, C - r - 9], [C + r + 5.5, C - r * 0.45]], R.ROOD if rij != R.ROOD else R.BLAUW, 4)
			v.blok(C - r - 4, C + r + 3, C + r + 4, C + r + 6, rij, 3)
			plaat(v, C, C + 1, r, a, b)
		"zon":
			for i in 14:
				var h := i * TAU / 14.0
				var l := r + (10.0 if i % 2 == 0 else 7.0)
				var p := Vector2(C, C)
				var q := [p + Vector2.from_angle(h - 0.2) * (r + 1), p + Vector2.from_angle(h) * l, p + Vector2.from_angle(h + 0.2) * (r + 1)]
				v.vh(q.map(func(w: Vector2) -> Array: return [w.x, w.y]), R.GOUD, 3 + i % 2, {"kant": false})
			v.ov(C, C, r + 2.6, r + 2.6, R.GOUD, 3)
			plaat(v, C, C, r, a, b)
		"ster":
			var p := []
			for i in 10: p.append([C + cos(i * TAU / 10.0 - PI / 2) * (r + (8.0 if i % 2 == 0 else 1.6)), C + sin(i * TAU / 10.0 - PI / 2) * (r + (8.0 if i % 2 == 0 else 1.6))])
			v.vh(p, o.get("rij", R.GOUD), 3)
			plaat(v, C, C, r, a, b)
		"slinger":
			v.vh([[C - r - 5, C - r - 2], [C - r, C - r - 5], [C, C - r - 10], [C + r, C - r - 5], [C + r + 5, C - r - 2]], rij, 3)
			v.blok(C - r - 3, C - r - 3, C + r + 3, C + r * 2.2 + 8, rij, 4)
			v.blok(C - r + 0.5, C + r + 3, C + r - 0.5, C + r * 2.2 + 5, R.NOOT, 8, {"kant": false})
			v.vh([[C - r - 3, C + r * 2.2 + 8], [C + r + 3, C + r * 2.2 + 8], [C + 2, C + r * 2.2 + 13], [C - 2, C + r * 2.2 + 13]], rij, 5)
			var s: float = o.get("slinger", -2.0 if z % 2 else 2.0)
			v.st([[C, C + r + 3], [C + s, C + r * 2.0 + 1]], 1.0, R.GOUD, 4, {"kant": false, "lijn": false})
			v.ov(C + s, C + r * 2.0 + 2, 2.4, 2.4, R.GOUD, 2, {"lijn": false})
			plaat(v, C, C, r, a, b)
		"horloge":
			for i in int(o.get("ketting", 9)): v.zet(int(C) + (i % 2), int(C - r - 10 - i), R.GOUD, 3 + i % 2)
			v.ov(C, C - r - 7, 2.8, 2.6, R.GOUD, 3)
			v.wis(int(C), int(C - r - 7))
			v.blok(C - 1.5, C - r - 5, C + 1.5, C - r - 1, R.GOUD, 2)
			v.ov(C, C, r + 2, r + 2, R.GOUD if z % 3 else R.PAPIER, 3)
			plaat(v, C, C, r, a, b)
		"schip":
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0)
				v.st([[C + d.x * r, C + d.y * r], [C + d.x * (r + 8.0), C + d.y * (r + 8.0)]], 2.2, R.NOOT, 3)
				v.ov(C + d.x * (r + 8.0), C + d.y * (r + 8.0), 1.7, 1.7, R.HOUT, 3)
			v.ov(C, C, r + 4, r + 4, R.NOOT, 3)
			v.ov(C, C, r + 1.4, r + 1.4, R.GOUD, 3)
			plaat(v, C, C, r, a, b)
		"maan":
			var g := r * 1.75
			v._vorm(Rect2(C - g - r * 0.55, C - g, g * 2, g * 2), func(q: Vector2) -> bool: return q.distance_to(Vector2(C - r * 0.55, C)) <= g and q.distance_to(Vector2(C + r * 0.42, C)) > r + 1.0, R.GOUD, 2, {})
			v.st([[C - r * 1.9, C - r * 0.1], [C - r * 1.55, C + r * 0.12], [C - r * 1.2, C]], 1.0, R.NOOT, 5, {"kant": false, "lijn": false})
			plaat(v, C + r * 0.42, C, r, a, b)
		"ei":
			for q: Array in [[0.0, 0.0, 1.9, 1.6], [-1.3, 0.7, 1.0, 0.9], [1.5, -0.6, 1.0, 0.9], [0.9, 1.1, 1.1, 0.8]]: v.ov(C + q[0] * r, C + q[1] * r, q[2] * r, q[3] * r, R.PAPIER, 1, {"kant": false, "lijn": false})
			plaat(v, C, C, r, a, b, R.GOUD, 2)
		"vis":
			var k: Array = o.get("rij", R.KOPER)
			v.vh([[C - r * 1.7, C], [C - r * 2.7, C - r * 0.95], [C - r * 2.4, C], [C - r * 2.7, C + r * 0.95]], k, 4)
			v.vh([[C - r * 0.7, C - r * 0.9], [C + r * 0.1, C - r * 1.9], [C + r * 0.8, C - r * 0.9]], k, 4)
			v.ov(C, C, r * 2.0, r + 3, k, 3, {"bol": true})
			v.ov(C + r * 1.45, C - r * 0.28, 1.6, 1.6, R.PAPIER, 1, {"kant": false, "lijn": false})
			v.zet(int(C + r * 1.45), int(C - r * 0.28), R.NOOT, 8)
			plaat(v, C - r * 0.1, C, r, a, b)
		"pan":
			v.st([[C + r, C - r], [C + r + 9, C - r - 9]], 3.0, R.IJZER, 4)
			v.ov(C, C, r + 3, r + 3, R.IJZER, 4)
			plaat(v, C, C, r, a, b)
		"bloem":
			for i in 8: v.ov(C + cos(i * TAU / 8.0) * (r + 3), C + sin(i * TAU / 8.0) * (r + 3), r * 0.5 + 1.0, r * 0.5 + 1.0, o.get("rij", R.ROZE), 3)
			plaat(v, C, C, r, a, b, R.GOUD, 2)
		"gezicht":                                                            # de wijzers zijn zijn snor
			v.ov(C, C, r + 3, r + 3, R.NOOT, 4)
			v.ov(C, C, r, r, R.ROOM, 1, {"kant": false})
			for k: float in [-1.0, 1.0]:
				v.ov(C + k * r * 0.4, C - r * 0.3, 1.5, 1.9, R.NOOT, 8, {"kant": false, "lijn": false})
				v.zet(int(C + k * r * 0.4), int(C - r * 0.3) - 1, R.PAPIER, 0)
				v.slinger([[C, C + r * 0.2], [C + k * r * 0.35, C + r * 0.12], [C + k * r * 0.68, C + r * 0.34], [C + k * r * 0.82, C + r * 0.05]], 2.0, R.NOOT, 6, {"kant": false, "lijn": false})
				v.ov(C + k * r * 0.62, C + r * 0.02, 1.7, 1.2, R.ROZE, 3, {"kant": false, "lijn": false})
			v.ov(C, C + r * 0.04, 1.8, 1.5, R.KOPER, 3, {"kant": false, "lijn": false})
			v.st([[C - 2, C + r * 0.62], [C + 2, C + r * 0.62]], 1.0, R.ROOD, 5, {"kant": false, "lijn": false})
		"slak":
			v.slinger([[C - r - 6, C + r + 4], [C, C + r + 4], [C + r + 3, C + r + 3], [C + r + 7, C + r * 0.3]], 4.4, R.ROOM, 3)
			for k: float in [0.0, 3.4]: v.st([[C + r + 6 + k, C + r * 0.2], [C + r + 6.5 + k * 1.5, C - r * 0.5]], 1.2, R.ROOM, 4, {"kant": false}); v.zet(int(C + r + 6.5 + k * 1.5), int(C - r * 0.5) - 1, R.NOOT, 8)
			v.ov(C, C, r + 3, r + 3, rij, 4)
			plaat(v, C, C, r, a, b)
		"theepot":
			v.slinger([[C - r, C - r * 0.5], [C - r - 8, C - r * 0.6], [C - r - 7, C + r * 0.5], [C - r, C + r * 0.5]], 2.4, rij, 4)
			v.vh([[C + r, C + 1], [C + r + 9, C - r * 0.8], [C + r + 11, C - r * 0.55], [C + r, C + r * 0.9]], rij, 4)
			v.ov(C, C, r + 3.4, r + 3, rij, 3, {"bol": true})
			v.blok(C - r * 0.7, C - r - 4, C + r * 0.7, C - r - 1, rij, 3, {"rond": 1.0})
			v.ov(C, C - r - 5, 1.6, 1.6, rij, 2)
			plaat(v, C, C, r, a, b)
		"appel":
			v.st([[C, C - r - 2], [C + 2, C - r - 7]], 1.8, R.NOOT, 5)
			v.blad(C + 1, C - r - 4, C + 9, C - r - 7, 2.4, 0.4, R.GROEN, 3)
			v.ov(C - r * 0.4, C + 0.5, r * 0.85 + 2, r + 2.6, R.ROOD, 4)
			v.ov(C + r * 0.4, C + 0.5, r * 0.85 + 2, r + 2.6, R.ROOD, 3, {"lijn": false})
			plaat(v, C, C + 0.5, r - 0.5, a, b)
		"tand":
			v._vorm(Rect2(C - r - 6, C - r - 6, r * 2 + 12, r * 2 + 12), func(q: Vector2) -> bool:
				var d := (q - Vector2(C, C)).length()
				return d <= r + 3.0 or d <= r + 5.6 and fposmod((q - Vector2(C, C)).angle() / TAU * 12.0, 1.0) < 0.52, o.get("rij", R.KOPER), 3, {})
			plaat(v, C, C, r, a, b)
		"wolk":
			for q: Array in [[-1.3, 0.35, 0.9], [-0.6, -0.55, 1.0], [0.55, -0.6, 1.1], [1.35, 0.3, 0.95]]: v.ov(C + q[0] * r, C + q[1] * r, q[2] * r + 1, q[2] * r + 1, R.BLAUW, 2, {"kant": false, "lijn": false})
			v.blok(C - r * 1.7, C, C + r * 1.7, C + r + 2, R.BLAUW, 2, {"kant": false, "lijn": false, "rond": 3.0})
			plaat(v, C, C, r, a, b)
	v.omlijn()
	return v

## Hoeveel ruimte een klok inneemt, rondom het midden.
static func ruimte(soort: String, r: float) -> float:
	return r + {"zon": 9.0, "ster": 7.0, "slinger": 9.0, "horloge": 7.0, "schip": 9.0, "maan": r * 0.9, "ei": r * 0.9, "vis": r * 1.2, "pan": 7.0, "bloem": 6.0, "slak": 7.0, "theepot": 9.0, "appel": 6.0, "wolk": r * 0.9, "tand": 6.0, "huis": 7.0}.get(soort, 4.0)
