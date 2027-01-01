# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het raam over de haven: masten, touwen en een lage zon; of dezelfde haven in de nacht.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

const DAG := [Color("#8E93C4"), Color("#A79CC6"), Color("#C6A5C2"), Color("#E3AFB6"), Color("#F5BBA2"), Color("#FDCB94"), Color("#FFDD9C")]
const NACHT := [Color("#1F2750"), Color("#26305E"), Color("#2E3A6C"), Color("#39477B"), Color("#47568A"), Color("#566597"), Color("#6674A2")]
const EINDER := 122

static func in_glas(x: int, y: int) -> bool:
	var g: Array = M.GLAS
	if x < g[0] or x >= g[2] or y < g[1] or y >= g[3]: return false
	var r: float = (g[2] - g[0]) / 2.0
	return y >= g[1] + r or Vector2(x + 0.5 - g[0] - r, y + 0.5 - g[1] - r).length() <= r

static func teken(nacht: bool) -> Vel:
	var v := Vel.new()
	var g: Array = M.GLAS
	var m := Vector2((g[0] + g[2]) / 2.0, g[1] + (g[2] - g[0]) / 2.0)
	# het kozijn: crème geverfd hout, met een boog en een brede vensterbank
	for d: Array in [[7.0, 3], [5.0, 1], [1.5, 3]]:
		v._vorm(Rect2(g[0] - 8, g[1] - 8, 60, g[3] - g[1] + 10), func(q: Vector2) -> bool:
			if q.y > g[3] + d[0] * 0.5: return false
			return absf(q.x - m.x) < 22.0 + d[0] if q.y > m.y else q.distance_to(m) < 22.0 + d[0], R.PAPIER, d[1], {"lijn": false})
	for y in range(g[1], g[3]):
		for x in range(g[0], g[2]):
			if not in_glas(x, y): continue
			var k := buiten(x, y, nacht)
			if (x - g[0] + y) % 37 < 3 and y < 116: k = k.lerp(Color.WHITE, 0.16)          # een streep glans op het glas
			v.kleur(x, y, k)
	for y in range(g[1], g[3]): for x in [236, 237]: if in_glas(x, y): v.zet(x, y, R.PAPIER, 1 if x == 237 else 3)
	for y0 in [78, 118]: for x in range(g[0], g[2]): for d in 2: if in_glas(x, y0 + d): v.zet(x, y0 + d, R.PAPIER, 1 if d == 0 else 4)
	v.blok(g[0] - 8, g[3] + 1, g[2] + 8, g[3] + 7, R.PAPIER, 1)
	for x in range(g[0] - 7, g[2] + 7): v.zet(x, g[3] + 7, R.NOOT, 6)
	return v

static func buiten(x: int, y: int, nacht: bool) -> Color:
	var rij: Array = NACHT if nacht else DAG
	var mast: Color = Color("#141A36") if nacht else Color("#6A4E66")
	var zacht: Color = Color("#232C55") if nacht else Color("#B58AA0")
	# de masten: x, top, dikte, lengte van de ra's
	for q: Array in [[222, 60, 1.0, 9], [231, 50, 1.4, 12], [249, 56, 1.3, 11], [256, 74, 0.9, 7]]:
		if absf(x + 0.5 - q[0]) < q[2] and y > q[1] and y < EINDER + 8: return mast
		for ra: Array in [[10, 0.7], [24, 1.0], [40, 1.15]]:
			var ry: int = q[1] + ra[0]
			if absf(x - q[0]) < q[3] * ra[1] * 0.62:
				if y == ry: return mast
				if y > ry and y <= ry + 2 and q[3] > 8 and absi(x - q[0]) % 5 != 0: return zacht if not nacht else Color("#2C3664")      # opgerolde zeilen
		var t: float = float(y - q[1]) / (EINDER + 6 - q[1])                       # de touwen
		if t > 0.0 and t < 1.0 and absf(absf(x + 0.5 - q[0]) - t * q[3] * 0.9) < 0.5 and y % 3 != 0: return zacht
	# de rompen
	for q: Array in [[226, 15, 0], [253, 11, 1]]:
		var hy: int = y - EINDER - 4
		if hy >= 0 and hy < 9 and absf(x - q[0]) < q[1] - hy * 0.5:
			if nacht and hy in [3, 4] and posmod(x, 6) < 2: return Color("#FFD27A")
			return mast if hy > 1 else (Color("#8C6A78") if not nacht else Color("#2F3965"))
	if y > EINDER + 1:                                                       # het water
		var g := Ruis.punt(x / 3, y, 3)
		if not nacht:
			if absf(x - 240.0) < 3.0 + (y - EINDER) * 0.22 and g < 0.55 and y % 2 == 0: return Color("#FFF0C0")
			return Color("#E9A98F") if g < 0.30 else (Color("#C98F98") if g < 0.72 else Color("#A97F98"))
		if absf(x - 228.0) < 2.5 and g < 0.6 and y % 2: return Color("#F0B968")
		return Color("#33407A") if g < 0.25 else Color("#222B57")
	if not nacht:
		var d := Vector2(x + 0.5 - 241, y + 0.5 - 114).length()              # de zon, laag
		if d < 7.0: return Color("#FFF6D2")
		if d < 11.0: return Color("#FFE7AC")
	else:
		var d := Vector2(x + 0.5 - 246, y + 0.5 - 66).length()
		if d < 5.5 and Vector2(x + 0.5 - 249, y + 0.5 - 64).length() > 4.6: return Color("#FFF0C4")
		if Ruis.punt(x, y, 77) < 0.012 and y < 104: return Color("#FFF6D8")
	# huizen aan de overkant
	var hoog := 4 + Ruis.heel(x / 7, 1, 5) % 6
	if y > EINDER - hoog:
		if nacht and posmod(x, 7) in [2, 3] and y == EINDER - hoog + 3: return Color("#FFD27A")
		return Color("#C48F9E") if not nacht else Color("#1B2348")
	var t: float = clampf(float(y - M.GLAS[1]) / (EINDER - M.GLAS[1]), 0.0, 0.999) * rij.size()
	var i := int(t)
	if t - i > 0.7 and (x + y) % 2 == 0 and i + 1 < rij.size(): i += 1
	return rij[i]
