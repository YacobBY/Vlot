# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De sluisdeur: twee vleugels van geteerd hout met ijzer, drie dieren hoog. Erbovenop loopt een plank met een leuning.
##   Deur.deur({})                       heel      "stand": "scheur" er loopt een barst door de linkervleugel; "straal" de barst is open en het hout eromheen is nat
##   Deur.straal({"beeld": 0})           de straal water die uit de barst spuit, vier beeldjes
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Sluis := preload("sluis.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const BALKEN := [90, 136, 182, 222]

static func deur(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "heel")
	var v := Vel.new(270, 360)
	var q: Array = M.DEUR
	for y in range(q[1], q[3] + 3):
		for x in range(q[0], q[2]):
			var links := x < M.NAAD
			var u: int = (x - q[0]) if links else (q[2] - 1 - x)                       # van de muur naar de naad
			var plank := floori(u / 11.0) + (0 if links else 20)
			var f := posmod(u, 11)
			var t: int = 4 + [0, 1, 0, 1, 0, 0, 1][Ruis.heel(plank, 1, 5) % 7]
			if f == 0: t = 7
			elif f == 1: t -= 1 if not links else 0
			elif f == 10: t -= 1 if links else 0
			elif Ruis.punt(x, floori(y / 9.0), 6) < 0.13: t += 1
			elif Ruis.punt(x, floori(y / 13.0), 7) < 0.06: t -= 1
			# onderaan is het hout nat en groen
			var nat: float = q[3] - y - 9.0 * Ruis.vlek(x * 1.0, 2.0, 7.0, 3)
			var rij: Array = R.ZWART
			if nat < 9.0: rij = R.GRAS; t = 6 + int(f == 0)
			elif nat < 20.0: t += 1
			v.zet(x, y, rij, t)
	# een schoor van ijzer schuin over elke vleugel
	for s: Array in [[q[0] + 8, 94, M.NAAD - 9, 222], [q[2] - 9, 94, M.NAAD + 9, 222]]:
		v.st([[s[0], s[1]], [s[2], s[3]]], 6.0, R.IJZER, 4)
		for i in 9:
			var w := Vector2(s[0], s[1]).lerp(Vector2(s[2], s[3]), (i + 0.5) / 9.0)
			v.zet(int(w.x), int(w.y), R.IJZER, 1)
	# dikke balken dwars, met bouten; eronder een roestige veeg
	for y0: int in BALKEN:
		for x in range(q[0], q[2]):
			for d in 10:
				var t: int = [2, 3, 3, 4, 4, 4, 4, 5, 6, 7][d] + int(Ruis.punt(floori((x + d * 7) / 13.0), y0 + d, 3) < 0.16)
				v.zet(x, y0 + d, R.ZWART, t)
			for d in 3: v.tint(x, y0 + 10 + d, 2 if d < 2 else 1)
		for x in range(q[0] + 9, q[2] - 4, 19):
			if absi(x - M.NAAD) < 8: continue
			v.ov(x + 0.5, y0 + 4.5, 2.4, 2.4, R.IJZER, 2, {"bol": true})
			for d in 7 + Ruis.heel(x, y0, 2) % 9: if y0 + 11 + d < q[3] - 12: v.zet(x, y0 + 10 + d, R.BAKSTEEN, 7 + d / 5)
	# de naad in het midden: twee zware stijlen tegen elkaar
	for y in range(q[1], q[3] - 4):
		for x in range(M.NAAD - 7, M.NAAD + 7):
			var u := x - M.NAAD
			var t: int = [5, 3, 3, 4, 4, 5, 8, 8, 3, 3, 4, 4, 5, 6][u + 7]
			if u not in [-1, 0] and Ruis.punt(x, floori(y / 8.0), 12) < 0.14: t += 1
			v.zet(x, y, R.ZWART, t)
	for y0: int in [100, 160, 206]: v.blok(M.NAAD - 9, y0, M.NAAD + 9, y0 + 6, R.IJZER, 3); v.ov(M.NAAD - 5, y0 + 3, 1.4, 1.4, R.IJZER, 1, {"kant": false, "lijn": false}); v.ov(M.NAAD + 5, y0 + 3, 1.4, 1.4, R.IJZER, 1, {"kant": false, "lijn": false})
	for k: int in [q[0], q[2] - 5]: for y0: int in [104, 196]: v.blok(k, y0, k + 5, y0 + 20, R.IJZER, 3, {"rond": 1.0})      # de scharnieren
	# er sijpelt altijd een beetje water langs de naad
	for y in range(166, q[3] - 2): if Ruis.punt(y / 3, 4, 2) < 0.7: v.zet(M.NAAD - 1 + int(Ruis.punt(y / 7, 1, 3) < 0.4), y, R.KANAAL, 3)
	# twee tanden in het hout, onder het oude bord
	for k: int in [0, 5]: for y in range(155, 163): for d in 3: if d < 2 or y > 156: v.zet(M.NAAD - 21 + k + d, y + k / 5, R.HOUT, 2 + int(d == 2) + int(y > 160))
	if stand != "heel": _barst(v, stand == "straal")
	# de plank erbovenop, met een leuning
	v.blok(q[0] - 3, q[1] - 5, q[2] + 3, q[1] + 1, R.HOUT, func(x: int, _y: int) -> int: return 3 + int(posmod(x, 13) == 0) * 2)
	for x in range(q[0], q[2] + 1, 23): v.blok(x, q[1] - 21, x + 2, q[1] - 5, R.IJZER, 3)
	for y0: int in [q[1] - 21, q[1] - 13]: v.blok(q[0] - 2, y0, q[2] + 2, y0 + 1.6, R.IJZER, 3, {"kant": false})
	return v.plaat(Vector2i(M.NAAD, q[3]), Sluis.licht)

static func _barst(v: Vel, open: bool) -> void:
	var lijn: Array = M.SCHEUR
	if open:                                                                        # nat hout om het gat heen, en water dat langs de deur loopt
		for y in range(112, 230): for x in range(104, 148):
			var af := Vector2((x - 124.0) / 15.0, (y - 156.0) / 30.0).length()
			if af < 1.0 or y > 160 and absf(x - 123.0 - 3.0 * sin(y * 0.1)) < 5.0: v.tint(x, y, 1)
			if y > 162 and y < 228 and absf(x - 121.0 - 2.0 * sin(y * 0.13)) < 1.2 and Ruis.punt(y / 4, x, 3) < 0.75: v.zet(x, y, R.KANAAL, 3)
	v.st(lijn, 4.6 if open else 2.6, R.ZWART, 9, {"kant": false, "lijn": false})
	for i in lijn.size() - 1:                                                       # splinters van licht hout langs de rand
		var a := Vector2(lijn[i][0], lijn[i][1])
		var b := Vector2(lijn[i + 1][0], lijn[i + 1][1])
		var d := (b - a).orthogonal().normalized() * (3.0 if open else 2.0)
		v.st([[a.x + d.x, a.y + d.y], [b.x + d.x, b.y + d.y]], 1.0, R.HOUT, 4, {"kant": false, "lijn": false})
		v.st([[b.x, b.y], [b.x + (7 if i % 2 else -7), b.y + 5]], 1.4, R.ZWART, 9, {"kant": false, "lijn": false})
	if open:
		v.ov(M.GAT.x, M.GAT.y, 5.0, 6.0, R.ZWART, 9, {"kant": false, "lijn": false})
		v.ov(M.GAT.x + 0.5, M.GAT.y + 0.5, 3.6, 4.4, R.KANAAL, 1, {"kant": false, "lijn": false})

## De baan van de straal: t van 0 (het gat) tot 1 (het water).
static func _baan(t: float) -> Vector2: return Vector2(M.GAT.x + 40.0 * t, M.GAT.y - 10.0 * t + 104.0 * t * t)

static func straal(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new(270, 360)
	var punten: Array = range(33).map(func(i: int) -> Vector2: return _baan(i / 32.0))
	for y in range(M.GAT.y - 8, 262):
		for x in range(M.GAT.x - 6, M.GAT.x + 60):
			var w := Vector2(x + 0.5, y + 0.5)
			var beste := INF
			var langs := 0.0                                                        # hoe ver in de straal, in pixels
			var opzij := 0.0
			var weg := 0.0
			for i in 32:
				var a: Vector2 = punten[i]
				var b: Vector2 = punten[i + 1]
				var c := Geometry2D.get_closest_point_to_segment(w, a, b)
				if c.distance_to(w) < beste:
					beste = c.distance_to(w)
					langs = weg + c.distance_to(a)
					opzij = beste * signf((w - c).dot((b - a).orthogonal()))
				weg += a.distance_to(b)
			var dik := 2.6 + langs * 0.042
			var baan := floori(opzij / 1.3)                                          # lange slierten, die elk beeldje een stuk verder zijn
			var sliert := Ruis.punt(floori((langs + Ruis.heel(baan, 1, 4) % 40 - k * 6.0) / 11.0), baan, 9)
			if beste > dik - 1.2 + 1.6 * sliert: continue
			var t := 0 if sliert > 0.62 else 1 if sliert > 0.28 else 2
			if opzij * (1.0 if langs < 40.0 else -1.0) > dik * 0.55: t += 1
			v.zet(x, y, R.KANAAL, mini(t, 3))
	var eind := _baan(1.0)
	for i in 16:                                                                    # het spat op
		var a := PI + PI * (i + 0.5) / 16.0
		var r := 7.0 + 9.0 * Ruis.punt(i, k, 7)
		var w := eind + Vector2(cos(a) * r * 1.5, sin(a) * r)
		v.ov(w.x, w.y, 1.5, 1.5, R.KANAAL, 0 if i % 2 else 1, {"kant": false, "lijn": false})
	v.ov(eind.x, eind.y + 1, 15.0 + k % 2, 4.0, R.KANAAL, 1, {"kant": false, "lijn": false})
	v.ov(eind.x, eind.y + 1, 10.0 - k % 2, 2.4, R.KANAAL, 0, {"kant": false, "lijn": false})
	return v.plaat(M.GAT, func(_x: int, _y: int) -> float: return 0.4)
