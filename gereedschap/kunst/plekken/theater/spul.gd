# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er los in het theater is: de schijnwerper, het voetlicht, de souffleur in zijn hokje, de staart onder het gordijn, de muizen in de loge, en de stoelen waar je tussendoor kijkt.
const Vel := preload("res://plekken/bibliotheek/vel.gd")
const R := preload("res://plekken/bibliotheek/rijen.gd")
const M := preload("maten.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Zaal := preload("zaal.gd")
const VLAK := {"kant": false, "lijn": false}
const OOG := Color("#4A3F47")

## De schijnwerper hangt rechtsboven. "aan": een bundel, en een cirkel licht op het toneel. Het licht is doorzichtig, en ligt over alles heen.
static func spot(p := {}) -> Art.Plaat:
	var aan: bool = p.get("stand", "uit") == "aan"
	var v := Vel.new()
	var m := Vector2(M.SPOT)
	v.st([[m.x + 5, m.y - 16], [m.x + 4, m.y - 4]], 3.0, R.IJZER, 4)
	v.blok(m.x - 3, m.y - 19, m.x + 13, m.y - 15, R.IJZER, 3, {"rond": 1.0})
	v.ovs(m.x + 2, m.y, 12.0, 8.4, -58.0, R.IJZER, func(x: int, y: int) -> int: return 3 if x - m.x > (y - m.y) * 0.4 else 5)
	v.ovs(m.x - 4.5, m.y + 7.5, 4.0, 8.6, 32.0, R.IJZER, 6)
	v.ovs(m.x - 5.0, m.y + 8.2, 2.8, 7.0, 32.0, R.GOUD, 0 if aan else 5, VLAK)
	v.omlijn(8)
	var plaat := v.plaat(M.SPOT, func(_x: int, _y: int) -> float: return 0.6)
	if not aan: return plaat
	var img := Image.create_empty(270, 236, false, Image.FORMAT_RGBA8)
	var a := m + Vector2(-5, 8)
	var c: Vector2 = M.CIRKEL
	for y in 236: for x in range(30, 262):
		var q := Vector2(x + 0.5, y + 0.5)
		var cirkel := Vector2((q.x - c.x) / 38.0, (q.y - c.y) / 30.0).length()
		if cirkel < 1.0: img.set_pixel(x, y, Color(1.0, 0.93, 0.62, 0.50) if cirkel < 0.93 or (x + y) % 2 == 0 else Color(1.0, 0.93, 0.62, 0.20)); continue
		var t := (q - a).dot((c - a).normalized()) / a.distance_to(c)
		if t < 0.02 or t > 1.0: continue
		var af := absf((q - a).dot((c - a).normalized().orthogonal()))
		if af < lerpf(5.0, 34.0, t): img.set_pixel(x, y, Color(1.0, 0.93, 0.62, 0.20))
	var vol := Image.create_empty(270, 236, false, Image.FORMAT_RGBA8)
	vol.blit_rect(img, Rect2i(0, 0, 270, 236), Vector2i.ZERO)
	for y in plaat.img.get_height(): for x in plaat.img.get_width():
		var k := plaat.img.get_pixel(x, y)
		if k.a > 0.0 and M.SPOT.y + plaat.dy + y >= 0 and M.SPOT.x + plaat.dx + x < 270: vol.set_pixel(M.SPOT.x + plaat.dx + x, M.SPOT.y + plaat.dy + y, k)
	var r := vol.get_used_rect()
	return Art.Plaat.new(vol.get_region(r), r.position.x - M.SPOT.x, r.position.y - M.SPOT.y)

## Het voetlicht: acht schelpen langs de rand. "aan" of "uit".
static func voetlicht(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var aan: bool = p.get("stand", "aan") == "aan"
	for i in 8:
		var x := 48.0 + i * 21.5
		if absf(x - M.HOKJE.x) < 20.0 or x > M.TRAPJE[0] - 4: continue
		v._vorm(Rect2(x - 7, M.RAND - 8, 14, 9), func(q: Vector2) -> bool: return q.y < M.RAND + 0.5 and Vector2((q.x - x) / 7.0, (q.y - M.RAND - 1) / 8.0).length() < 1.0, R.GOUD, func(px: int, _y: int) -> int: return 3 + int(posmod(px - int(x), 3) == 0) * 2, {})
		v.blok(x - 7, M.RAND - 1, x + 7, M.RAND + 1, R.GOUD, 5, {"lijn": false})
		if aan:
			for j in range(-5, 6): for i2 in 4: if absi(j) + i2 * 1.5 < 6.0: v.kleur(int(x) + j, M.RAND - 9 - i2, Color("#FFF6CC") if i2 < 2 and absi(j) < 4 else Color("#FFE08C"))
			for q: Array in [[-7, -12], [-3, -15], [0, -17], [4, -15], [8, -12], [-10, -9], [10, -9]]: v.kleur(int(x) + q[0], M.RAND + q[1], Color("#FFE9A6"))
	return v.plaat(Vector2i(135, M.RAND), func(_x: int, _y: int) -> float: return 0.3)

## Het hokje van de souffleur, voor aan het toneel. beeld 0: twee ogen, 1: ze knipperen, 2: ze kijken naar het toneel, 3: er steekt een briefje uit.
static func souffleur(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.HOKJE)
	v._vorm(Rect2(m.x - 20, m.y - 26, 40, 36), func(q: Vector2) -> bool: return q.y < m.y + 9 and (q.y > m.y - 6 and absf(q.x - m.x) < 19.0 or Vector2((q.x - m.x) / 19.0, (q.y - m.y + 6) / 18.0).length() < 1.0), R.GOUD, func(x: int, y: int) -> int:
		var a := atan2(y - m.y + 2.0, x + 0.5 - m.x)
		return 3 + int(fposmod(a * 5.2, 1.0) < 0.22) * 2 - int(x > m.x + 4 and y < m.y - 12), {})
	v._vorm(Rect2(m.x - 14, m.y - 18, 28, 26), func(q: Vector2) -> bool: return q.y < m.y + 7 and (q.y > m.y - 3 and absf(q.x - m.x) < 13.5 or Vector2((q.x - m.x) / 13.5, (q.y - m.y + 3) / 13.0).length() < 1.0), R.PRUIM, 9, {"kant": false})
	for s: int in [-1, 1]:
		var x := m.x + s * 6.0
		if k == 1: v.st([[x - 4, m.y - 4], [x, m.y - 2], [x + 4, m.y - 4]], 1.6, R.GOUD, 2, VLAK)
		else:
			v.ov(x, m.y - 4, 4.9, 4.9, R.PAPIER, 0, VLAK)
			var d := Vector2(0.8, 0.6) if k != 2 else Vector2(1.4, -1.8)
			v.ov(x + d.x, m.y - 4 + d.y, 3.0, 3.1, R.NOOT, 7, VLAK)
			for e: Vector2i in [Vector2i(0, -2), Vector2i(1, -2), Vector2i(1, -1), Vector2i(0, -1)]: v.kleur(int(x + d.x) + e.x, int(m.y - 4 + d.y) + e.y, Color("#FFFFFF"))
	v.blok(m.x - 20, m.y + 6, m.x + 20, m.y + 11, R.NOOT, 3, {"rond": 1.5})
	if k == 3:
		v.vh([[m.x + 2, m.y - 2], [m.x + 24, m.y - 15], [m.x + 30, m.y - 5], [m.x + 8, m.y + 7]], R.PAPIER, 1)
		for i in 3: v.st([[m.x + 9 + i * 2, m.y - 2 + i * 3], [m.x + 21 + i * 2, m.y - 9 + i * 3]], 1.0, R.PAPIER, 4, VLAK)
	v.omlijn(8)
	return v.plaat(M.HOKJE, func(_x: int, y: int) -> float: return 0.2 + 0.3 * float(y > m.y))

## Een grote groene staart die onder het dichte gordijn uit komt, met stekels op zijn rug en een krul omhoog. beeld 0, 1 en 2: het puntje gaat heen en weer; "weg": hij schiet naar binnen, alleen het puntje is er nog.
static func staart(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: float = p.get("beeld", 0)
	var m := Vector2(M.STAART)
	var weg: bool = p.get("stand", "") == "weg"
	var lijn := [[m.x - 36, m.y - 30], [m.x - 36, m.y - 14], [m.x - 29, m.y - 4], [m.x - 9, m.y - 1], [m.x + 10, m.y - 6], [m.x + 19 + k, m.y - 18], [m.x + 15 + k * 2.4, m.y - 31 - k * 0.6], [m.x + 5 + k * 3.4, m.y - 35 - k]]
	if weg: lijn = [[m.x - 36, m.y - 26], [m.x - 35, m.y - 12], [m.x - 28, m.y - 5], [m.x - 20, m.y - 6], [m.x - 16, m.y - 12]]
	var c := Curve2D.new()
	for q: Array in Vel.vloeiend(lijn): c.add_point(Vector2(q[0], q[1]))
	var n := 44
	var pad := []
	for i in n + 1: pad.append(c.sample_baked(c.get_baked_length() * i / n))
	var dik := func(f: float) -> float: return lerpf(9.5, 2.4, pow(f, 0.85)) if not weg else lerpf(6.5, 2.4, f)
	var richting := func(i: int) -> Vector2: return (pad[mini(n, i + 1)] - pad[maxi(0, i - 1)] as Vector2).normalized()
	# de stekels staan op zijn rug: links van de loop, dus boven en daarna aan de binnenkant van de krul
	for i in range(13 if not weg else 22, n - 3, 4):
		var d: Vector2 = richting.call(i)
		var op := Vector2(d.y, -d.x)
		var a: Vector2 = pad[i]
		var r: float = dik.call(float(i) / n)
		var s := lerpf(6.5, 3.0, float(i) / n)
		v.vh([[a.x - d.x * s * 0.7 + op.x * (r - 2), a.y - d.y * s * 0.7 + op.y * (r - 2)], [a.x + op.x * (r + s) - d.x * 1.5, a.y + op.y * (r + s) - d.y * 1.5], [a.x + d.x * s * 0.7 + op.x * (r - 2), a.y + d.y * s * 0.7 + op.y * (r - 2)]], R.GOUD, 2)
	var punt: Vector2 = pad[n]                                          # het puntje: een ruit
	var e: Vector2 = richting.call(n)
	var o := Vector2(e.y, -e.x)
	v.vh([[punt.x - e.x * 3, punt.y - e.y * 3], [punt.x + e.x * 3 + o.x * 6.5, punt.y + e.y * 3 + o.y * 6.5], [punt.x + e.x * 12, punt.y + e.y * 12], [punt.x + e.x * 3 - o.x * 6.5, punt.y + e.y * 3 - o.y * 6.5]], R.GOUD, 2)
	for y in range(int(m.y) - 50, int(m.y) + 14): for x in range(int(m.x) - 60, int(m.x) + 42):
		var q := Vector2(x + 0.5, y + 0.5)
		var beste := 999.0
		var wie := 0
		for i in n + 1:
			var af := q.distance_to(pad[i])
			if af < beste: beste = af; wie = i
		var r: float = dik.call(float(wie) / n)
		if beste > r: continue
		var d: Vector2 = richting.call(wie)
		var zij := (q - (pad[wie] as Vector2)).dot(Vector2(d.y, -d.x)) / r      # 1 = de rug, -1 = de buik
		if zij < -0.34: v.zet(x, y, R.BLAD, 1 + int(wie % 4 == 0) * 2 + int(zij < -0.86))
		else: v.zet(x, y, R.GROEN, (2 if zij > 0.45 and zij < 0.86 else 3) + int(zij < -0.16) + int(posmod(wie * 3 + int(zij * 5.0), 7) == 0 and zij < 0.7))
	for y in range(0, 223): for x in range(0, int(m.x) - 17): v.wis(x, y)          # wat achter het doek zit
	v.omlijn(7)
	return v.plaat(M.STAART, func(_x: int, _y: int) -> float: return 0.3)

## De linker loge. beeld 0: leeg (een toneelkijker op de rand), 1: twee muizen komen op, 2: een van hen kijkt door de kijker.
static func loge(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.LOGE) + Vector2(0, -7)
	if k > 0:
		for s: int in [-1, 1]:
			var x := m.x + s * 5.0
			var y := m.y - 5.0 + (2.0 if k == 1 else 0.0) + (1.0 if s > 0 else 0.0)
			for d: int in [-1, 1]: v.ov(x + d * 3.6, y - 4, 2.6, 2.6, R.BERK, 3); v.ov(x + d * 3.6, y - 4, 1.3, 1.3, R.ROZE, 2, VLAK)
			v.ov(x, y, 4.6, 4.2, R.BERK, 2)
			if k == 2 and s > 0:
				for d: int in [-1, 1]: v.ov(x + d * 2.1, y, 2.0, 2.0, R.GOUD, 2); v.ov(x + d * 2.1, y, 0.9, 0.9, R.BLAUW, 1, VLAK)
			else: for d: int in [-2, 1]: v.kleur(int(x) + d, int(y) - 1, OOG)
			if not (k == 2 and s > 0): v.kleur(int(x), int(y) + 1, Color("#D08C97"))
		for y in range(int(m.y), int(m.y) + 8): for x in range(0, 40): v.wis(x, y)
	else:
		for s: int in [-1, 1]: v.ov(m.x + 5 + s * 2.2, m.y - 2, 2.1, 2.1, R.GOUD, 2)
	v.omlijn(7)
	return v.plaat(M.LOGE, func(_x: int, _y: int) -> float: return 0.6)

## De voorste rij stoelen, van achteren: jij staat ervoor. Op een ervan ligt een stapel kussens (voor wie klein is), op een andere een hoed.
static func stoelen(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var licht := func(x: int, y: int) -> float: return 1.5 + 1.3 * clampf((y - 332.0) / 30.0, 0.0, 1.0) + 0.5 * clampf((absf(x - 135.0) - 60.0) / 70.0, 0.0, 1.0)
	for i in M.STOELEN.size():
		var q: Array = M.STOELEN[i]
		var m: float = (q[0] + q[1]) / 2.0
		if i == 1:                                                   # de kussens, hoog opgestapeld
			for j in 3: v.blok(m - 12 + j, 330 - j * 7, m + 12 - j, 338 - j * 7, [R.GOUD, R.PETROL, R.LILA][j], 3, {"rond": 3.5})
		if i == 4:                                                   # een hoed met een veer
			v.ov(m, 329, 13.0, 4.0, R.KAFT, 4)
			v.blok(m - 8, 316, m + 8, 329, R.KAFT, 3, {"rond": 4.0})
			v.blok(m - 8, 324, m + 8, 328, R.ROOD, 4, {"lijn": false})
			v.blad(m + 6, 326, m + 20, 308, 2.6, 2.0, R.BLAUW, 3)
		var vorm := func(g: float) -> Callable: return func(p_: Vector2) -> bool:
			if p_.x < q[0] - g or p_.x > q[1] + g: return false
			var u: float = (p_.x - m) / ((q[1] - q[0]) / 2.0 + g)
			return p_.y > 340.0 - g - 9.0 * sqrt(maxf(0.0, 1.0 - u * u)) - (4.0 if absf(u) < 0.2 else 0.0) * 0.0
		v._vorm(Rect2(q[0] - 1, 326, q[1] - q[0] + 2, 36), vorm.call(0.0), R.GOUD, 4, {})
		v._vorm(Rect2(q[0] + 2, 328, q[1] - q[0] - 4, 34), vorm.call(-2.6), R.ROOD, func(x: int, y: int) -> int:
			var d := absf(fposmod((x - m) / 9.0 + 0.5, 1.0) - 0.5) * 9.0 + absf(fposmod((y - 346.0) / 9.0 + 0.5, 1.0) - 0.5) * 9.0
			return 4 - int(x > m + 5) + int(x < m - 9) + int(d < 1.2) * 2, {})
		v.ov(m, 328.5, 2.8, 2.6, R.GOUD, 2, {"bol": true})
	v.omlijn(8)
	return v.plaat(Vector2i(135, 360), licht)

## Stof in het licht van het toneel.
static func stof(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 236, false, Image.FORMAT_RGBA8)
	for i in 22:
		var x := 50.0 + Ruis.punt(i, 1, 9) * 170.0
		var y := 86.0 + Ruis.punt(i, 2, 9) * 130.0
		var fase := posmod(k + i * 3, 6)
		if fase > 4: continue
		var q := Vector2i(int(x + 2.6 * sin((k + i * 3) / 6.0 * TAU)), int(y - fase))
		img.set_pixel(q.x, q.y, Color(Color("#FFF8DC"), 0.85 if fase in [1, 2] else 0.5))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)
