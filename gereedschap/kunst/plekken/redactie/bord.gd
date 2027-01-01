# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het prikbord dat de hele muur vult. Leeg is het rustig kurk, met hier en daar een gaatje en een lichtere plek waar lang iets hing. Vol hangt het vol foto's, knipsels en briefjes met
## rode draden ertussen; er staat nergens tekst op, alleen streepjes.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Ruis := preload("res://kern/ruis.gd")

## Wat er hangt: soort, midden, maat, hoek, kleur van de punaise.
const KNIPSELS := [
	["krant", 46, 55, 37, 48, 0.05, "r"], ["brief", 163, 46, 31, 35, -0.09, "g"], ["foto", 105, 58, 50, 36, -0.04, "r"], ["kaart", 169, 97, 46, 33, 0.05, "g"],
	["brug", 72, 108, 33, 27, 0.08, "r"], ["kaartje", 122, 98, 27, 13, 0.16, "g"], ["stuk", 101, 138, 34, 25, -0.05, "r"], ["geel", 139, 128, 17, 17, -0.10, "r"],
	["stuk2", 181, 140, 25, 31, 0.07, "r"], ["roze", 140, 74, 15, 15, 0.12, "g"], ["brief", 38, 112, 29, 33, -0.06, "r"], ["eend", 190, 64, 15, 19, 0.10, "r"]]
const DRADEN := [[0, 2], [2, 1], [2, 5], [5, 4], [1, 3], [3, 7], [7, 6], [3, 8], [2, 9], [4, 10]]

static func teken(vol: bool) -> Vel:
	var v := Vel.new()
	var b: Array = M.BORD
	var k: Array = M.KURK
	v.blok(b[0], b[1], b[2], b[3], R.HOUT, 3)
	v.blok(b[0] + 2, b[1] + 2, b[2] - 2, b[3] - 2, R.HOUT, func(x: int, y: int) -> int: return 2 + int(Ruis.punt(x / 9 + y, y / 9 + x, 4) < 0.12), {"lijn": false})
	for y in range(k[1] - 1, k[3] + 1):
		for x in range(k[0] - 1, k[2] + 1):
			if x < k[0] or y < k[1] or x >= k[2] or y >= k[3]:
				v.zet(x, y, R.HOUT, 5 if x < k[0] or y < k[1] else 1)
				continue
			var t := 2
			if Ruis.wolk(x, y, 17.0, 5) > 0.58: t = 1
			var r := Ruis.punt(x, y, 9)
			if r < 0.012: t += 2
			elif r < 0.07: t += 1
			elif r > 0.96: t -= 1
			if y < k[1] + 3 or x < k[0] + 2: t += 1                             # de lijst geeft schaduw
			v.zet(x, y, R.KURK, t)
	# lichtere plekken, en losse punaises
	for q: Array in [[34, 34, 62, 70], [88, 36, 132, 72], [146, 84, 186, 112], [104, 118, 128, 148]]:
		for y in range(q[1], q[3]): for x in range(q[0], q[2]): if not (x in [q[0], q[2] - 1] and y in [q[1], q[3] - 1]) and Ruis.punt(x, y, 9) > 0.10: v.zet(x, y, R.KURK, 1)
	if not vol:
		for q: Array in [[48, 36, "r"], [110, 38, "g"], [166, 86, "r"], [186, 30, "g"], [182, 34, "r"], [188, 38, "r"], [116, 120, "g"]]: _punaise(v, q[0], q[1], q[2])
		return v
	for q: Array in KNIPSELS: _knipsel(v, q)
	for d: Array in DRADEN: _draad(v, _pin(KNIPSELS[d[0]]), _pin(KNIPSELS[d[1]]))
	for q: Array in KNIPSELS:
		var p := _pin(q)
		_punaise(v, int(p.x), int(p.y), q[6])
	return v

static func _pin(q: Array) -> Vector2:
	return (Vector2(q[1], q[2]) + Vector2(0, -q[4] / 2.0 + 3.0).rotated(q[5])).round()

static func _punaise(v: Vel, x: int, y: int, wat: String) -> void:
	var rij: Array = R.ROOD if wat == "r" else R.MESSING
	v.ov(x, y + 0.5, 2.4, 2.4, rij, 2, {"lijn": false})
	v.zet(x, y - 1, rij, 0)
	v.tint(x - 2, y + 2, 2)
	v.tint(x - 3, y + 3, 2)

static func _draad(v: Vel, a: Vector2, b: Vector2) -> void:
	var n := int(a.distance_to(b) * 1.5) + 1
	for i in n + 1:
		var q := a.lerp(b, float(i) / n) + Vector2(0, sin(PI * i / n) * 2.0)
		v.tint(roundi(q.x) - 1, roundi(q.y) + 2, 1)
	for i in n + 1:
		var q := a.lerp(b, float(i) / n) + Vector2(0, sin(PI * i / n) * 2.0)
		v.zet(roundi(q.x), roundi(q.y), R.ROOD, 2)
		if i % 3 == 0: v.zet(roundi(q.x), roundi(q.y) + 1, R.ROOD, 4)

static func _knipsel(v: Vel, q: Array) -> void:
	var m := Vector2(q[1], q[2])
	var maat := Vector2(q[3], q[4])
	var r := ceili(maat.length() / 2.0) + 3
	for laag in 2:                                                          # eerst de schaduw op het kurk, dan het papier
		for y in range(q[2] - r, q[2] + r + 1):
			for x in range(q[1] - r, q[1] + r + 1):
				var d := (Vector2(x, y) - m - (Vector2(-2, 3) if laag == 0 else Vector2.ZERO)).rotated(-q[5]) + maat / 2.0
				if d.x < 0.0 or d.y < 0.0 or d.x >= maat.x or d.y >= maat.y: continue
				if laag == 0:
					if x > M.KURK[0] and y < M.KURK[3]: v.tint(x, y, 2)
					continue
				var u := int(d.x)
				var w := int(d.y)
				var rand := 1 if u == 0 or w == int(maat.y) - 1 else 0
				var k: Variant = _vlak(q[0], u, w, int(maat.x), int(maat.y))
				if k is Color: v.kleur(x, y, k)
				elif k != null: v.zet(x, y, k[0], k[1] + rand)

## Wat er op pixel (u, w) van een knipsel te zien is: [rij, toon].
static func _vlak(soort: String, u: int, w: int, b: int, h: int) -> Variant:
	var P: Array = R.PAPIER
	match soort:
		"krant":                                                            # een hele voorpagina: een kop, een foto en kolommen
			if u < 2 or u > b - 3 or w < 3 or w > h - 3: return [P, 1]
			if w < 9: return [P, 6] if (u > 3 and u < b - 5 and w in [5, 6, 7]) else [P, 1]
			if w == 11: return [P, 4]
			if u > 3 and u < 20 and w > 13 and w < 27: return [R.STAAL, 3 if Vector2(u - 11, (w - 24) * 1.4).length() > 6.0 else 5]
			if w > 28 or u > 21:
				var kolom := (u - 3) % 11
				return [P, 3] if kolom < 9 and w % 3 == 0 and not (kolom > 5 and w % 9 == 0) and w > 13 else [P, 1]
			return [P, 1]
		"foto":                                                             # donker water, mist, en een bult: wat is dat?
			if u < 3 or w < 3 or u >= b - 3 or w >= h - 3: return [P, 0]
			var bult := Vector2((u - 27.0) / 11.0, (w - 22.0) / 8.0).length() < 1.0 and w < 23
			var bult2 := Vector2((u - 14.0) / 5.0, (w - 23.0) / 4.0).length() < 1.0 and w < 24
			if bult or bult2: return [R.STAAL, 7 if Vector2((u - 30.0) / 7.0, (w - 18.0) / 3.0).length() < 1.0 else 8]
			if w > 19: return [R.STAAL, 6 if (u / 5 + w) % 4 > 0 else 5]
			if w > 13 and w < 20: return [R.STAAL, 4 if Ruis.vlek(u, w, 6.0, 3) > 0.5 else 3]
			return [R.STAAL, 3 if (u > 8 and u < 13 and w > 6) or (u > 33 and u < 40 and w > 8) else 2]
		"brug":                                                             # een boogbrug in de regen, met twee figuurtjes ver uit elkaar
			if u < 2 or w < 2 or u >= b - 2 or w >= h - 2: return [P, 0]
			var boog := 15.0 - sin(PI * (u - 2.0) / (b - 4.0)) * 5.0
			if (u in [7, 8] or u in [24, 25]) and w > boog - 6.0 and w < boog: return [R.STAAL, 8]
			if w >= boog and w < boog + 2.5: return [R.STAAL, 7]
			if w > boog + 2.5 and Vector2((u - 16.5) / 9.0, (w - 25.0) / 7.5).length() > 1.0: return [R.STAAL, 6]
			return [R.STAAL, 4 if (u * 2 + w) % 7 == 0 else 3]
		"kaart":                                                            # de haven van boven: land, water, een stippellijn en een kruis
			if u < 1 or w < 1 or u >= b - 1 or w >= h - 1: return [P, 2]
			var kust := 13.0 + sin(u * 0.28) * 4.0
			if absf(u - 31.0) + absf(w - 23.0) < 5.0 and (absi(u - 31) == absi(w - 23)): return [R.ROOD, 3]
			if w > 17 and u < 30 and absf(w - 18.0 - u * 0.17) < 0.8 and u % 4 < 2: return [R.ROOD, 3]
			if w > kust: return [R.INKT, 2 if (w + u / 4) % 5 > 0 else 1]
			if absf(w - kust) < 1.2: return [R.INKT, 4]
			return [R.GROEN, 2 if Ruis.vlek(u, w, 7.0, 2) > 0.5 else 1] if (u - 20) * (u - 20) + w * w * 3 > 90 else [P, 2 if (u + w) % 4 else 4]
		"brief":
			if w < 6: return [P, 0]
			return [P, 4] if w % 4 == 2 and u > 3 and u < b - 4 - (w * 7) % 9 and w < h - 5 else ([R.INKT, 3] if w in [h - 5, h - 4] and u > b / 2 and u < b - 5 else [P, 0])
		"kaartje":                                                          # een tramkaartje met een stempel
			if (u == 0 or u == b - 1) and w % 4 < 2: return null
			if u in [6]: return [R.MESSING, 4]
			if Vector2(u - 18, w - 6).length() < 4.2 and Vector2(u - 18, w - 6).length() > 2.9: return [R.ROOD, 3]
			return [R.MESSING, 4] if w in [4, 8] and u > 8 and u < 13 else [R.MESSING, 1]
		"geel", "roze":
			var rij: Array = R.MESSING if soort == "geel" else R.ROOD
			if w % 4 == 2 and u > 2 and u < b - 3 and w > 4 and w < h - 3: return [rij, 3]
			return [rij, 0 if w > 3 else 1]
		"eend":                                                             # een kindertekening van een boot
			if absf(u - 7.0) < 1.0 and w > 4 and w < 12: return [R.LEER, 4]
			if w > 11 and w < 15 and u > 2 + (w - 12) and u < 12 - (w - 12): return [R.ROOD, 2]
			if u > 7 and w > 4 and w < 11 and u < 7 + (w - 4) * 0.8: return [R.INKT, 2]
			return [R.INKT, 1] if w == 15 and u % 3 else [P, 0]
	# een uitgeknipt stukje krant
	if (w * 5 + u) % 17 == 0 and (u == 0 or u == b - 1): return null
	if w in [3, 4, 5] and u > 2 and u < b - 4: return [P, 6]
	return [P, 4] if w > 7 and w % 3 == 0 and u > 2 and u < b - 3 - (w * 3) % 7 and u % 12 != 1 else [P, 1]
