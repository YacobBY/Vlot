# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De klokkamer zelf: de muur met drie open bogen, het balkenplafond, de houten vloer met lange banen licht, en het trapgat.
const Doek := preload("res://plekken/torentrap/doek.gd")
const Toren := preload("res://plekken/torentrap/toren.gd")
const R := preload("res://plekken/torentrap/rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("maten.gd")
const Klok := preload("klok.gd")

static func in_boog(x: float, y: float, groei := 0.0) -> int:
	for i in 3:
		var r: Rect2i = M.BOGEN[i]
		var str_ := r.size.x / 2.0 + groei
		var m := r.position.x + r.size.x / 2.0
		if absf(x - m) >= str_ or y >= r.end.y or y < r.position.y - groei: continue
		var as_ := r.position.y + r.size.x / 2.0
		if y >= as_ or Vector2(x - m, y - as_).length() < str_: return i
	return -1

## Hoe ver de vloer hier naar voren komt: 1 tegen de muur, groter naar voren.
static func schaal(y: float) -> float: return (y - M.OOG.y) / (M.VLOER - M.OOG.y)

## Valt hier op de vloer licht door een boog? 0 nee, 1 ja, ertussen: de rand. De klok staat ervoor, en die zie je dus als schaduw.
static func zon(x: float, y: float) -> float:
	var s := schaal(y)
	if s < 1.0: return 0.0
	var u := M.OOG.x + (x - M.OOG.x) / s
	var som := 0.0
	for d: Vector2 in [Vector2(-0.8, -0.8), Vector2(0.8, -0.8), Vector2(-0.8, 0.8), Vector2(0.8, 0.8)]:
		var a := u + d.x + (s - 1.0) * 74.0
		var hoog := (s - 1.0) * 104.0 + d.y
		var b := M.VLOER - hoog
		if in_boog(a, b) >= 0 and not Klok.raakt(Vector2(a, b + 14.0), 0.0): som += 0.25
	return som

static func plint(x: int) -> float:
	var s := 1.0
	if x < M.LINKS: s = (x - M.OOG.x) / (M.LINKS - M.OOG.x)
	elif x >= M.RECHTS: s = (x - M.OOG.x) / (M.RECHTS - M.OOG.x)
	return M.OOG.y + (M.VLOER - M.OOG.y) * s

static func licht(x: float, y: float, avond := false, staat := false) -> float:
	var t := 4.1
	if staat and y >= plint(int(x)): t = 3.0
	elif y >= plint(int(x)):
		var z := zon(x, y)
		t = 4.0 - z * (2.9 if not avond else 2.6) + clampf((y - 300.0) / 120.0, 0.0, 0.5)
		if z < 0.1 and x > 150.0: t -= 0.3
	else:
		t -= 1.5 * clampf(1.0 - Vector2(x - M.ZON.x, (y - 150.0) * 0.7).length() / 120.0, 0.0, 1.0)
		if y < 60.0: t += (60.0 - y) / 60.0 * 1.0
		if y < 0.0: t += minf(1.8, -y / 50.0)
		if x < 60.0: t += (60.0 - x) / 60.0 * 0.7
	return t

static func _muur(d: Doek, x: int, y: int) -> void:
	var s := 1.0
	var u := float(x)
	var extra := 0.0
	if x < M.LINKS or x >= M.RECHTS:
		var rand := float(M.LINKS if x < M.LINKS else M.RECHTS)
		s = (x - M.OOG.x) / (rand - M.OOG.x)
		u = rand + (s - 1.0) * 190.0 * (-1.0 if x < M.LINKS else 1.0)
		extra = 0.2 if x < M.LINKS else 1.6
	var v := M.OOG.y + (y - M.OOG.y) / s
	var rij := floori(v / 8.0)
	var a := u + (10.0 if rij & 1 else 0.0) + 400.0
	var k := floori(a / 20.0)
	var in_v := v - rij * 8.0
	var in_a := a - k * 20.0
	if in_v < 1.0 or in_a < 1.0: return d.zet(x, y, R.VOEG, extra + 0.5)
	var h := Ruis.heel(k, rij, 23) % 9
	var t := extra + 0.2 + (0.9 if h == 0 else (-0.7 if h == 1 else (0.5 if h == 2 else 0.0)))
	if in_v < 2.0 or in_a > 19.0: t -= 0.5
	elif in_v > 7.0: t += 0.6
	d.zet(x, y, R.STEEN, t)

## Brede planken, recht naar achteren.
static func _vloer(d: Doek, x: int, y: int) -> void:
	var s := schaal(y + 0.5)
	var u := M.OOG.x + (x + 0.5 - M.OOG.x) / s + 300.0
	var diep := 1.0 - 1.0 / s                                  # 0 bij de muur, oplopend naar voren
	var nr := floori(u / 13.0)
	var in_u := (u - nr * 13.0) * s
	var langs := diep * 260.0 + Ruis.heel(nr, 1, 5) % 90
	var stuk := floori(langs / 74.0)
	var t := 0.2 + 0.55 * (Ruis.heel(nr, stuk, 3) % 3 - 1)
	if in_u < 1.0: t = 2.6
	elif in_u < 2.2: t -= 0.5
	elif fposmod(langs, 74.0) < 0.9 / s * 1.2: t = 2.4
	elif Ruis.punt(floori(u * 1.6), floori(langs / 7.0), 7) < 0.10: t += 0.7
	elif fposmod(langs, 74.0) < 5.0 and fposmod(langs, 74.0) > 3.4 and (absf(in_u - 3.0 * s) < 0.8 or absf(in_u - 10.0 * s) < 0.8): t = 2.2
	d.zet(x, y, R.HOUT, t)

static func balk(d: Doek, y0: int, dik: int, zaad: int, x0 := 0, x1 := 270) -> void:
	for x in range(x0, x1):
		for i in dik:
			var t := 1.3
			if i == 0: t = -0.2
			elif i < 3: t = 0.6
			elif i > dik - 3: t = 2.6 if i < dik - 1 else 4.4
			d.zet(x, y0 + i, R.HOUT, Toren.nerf(x, y0 + i, t, zaad))
		for i in 8: if d.vol(x, y0 + dik + i): d.tint(x, y0 + dik + i, 1.3 - i * 0.15)

static func teken() -> Doek:
	var d := Doek.new()
	for y in 360:
		for x in 270:
			if y >= plint(x): _vloer(d, x, y)
			elif in_boog(x + 0.5, y + 0.5) < 0: _muur(d, x, y)
	# de bogen: een rand van lichte steen, en links en onder de dikte van de muur
	for i in 3:
		var r: Rect2i = M.BOGEN[i]
		Toren._lijst(d, r, 6, -0.3)
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if in_boog(x + 0.5, y + 0.5) < 0: continue
				if in_boog(x - 4.5, y + 0.5) != i or in_boog(x + 0.5, y - 3.5) != i and x < r.get_center().x: d.zet(x, y, R.KALK, 0.8 if y % 9 else 2.0)
		# het muurtje, met een platte steen erop
		for x in range(r.position.x - 3, r.end.x + 3):
			for y in range(r.end.y - 2, M.VLOER):
				var q := y - r.end.y
				if q < 6: d.zet(x, y, R.KALK, -1.2 if q < 2 else (0.3 if q < 5 else 3.0))
				elif x >= r.position.x - 1 and x < r.end.x + 1: d.zet(x, y, R.KALK, 1.3 + (1.0 if (x + (7 if q > 17 else 0)) % 14 == 0 or q == 17 else 0.0))
	# rechts, in de zijmuur, nog een open boog: daar valt de zon recht naar binnen
	for x in range(253, 265):
		var s := (x + 0.5 - M.OOG.x) / (M.RECHTS - M.OOG.x)
		var u := (x - 253.0) / 12.0
		var boog := 1.0 - sqrt(maxf(0.0, 1.0 - pow(u * 2.0 - 1.0, 2.0)))
		var y0 := M.OOG.y + (62.0 + 22.0 * boog - M.OOG.y) * s
		var y1 := M.OOG.y + (M.BORST - M.OOG.y) * s
		for y in range(roundi(y0) - 4, roundi(y1) + 4):
			if y < y0 or y > y1: d.zet(x, y, R.KALK, 0.0)
			else: d.kleur(x, y, Color("#FFF3C8") if x > 255 else Color("#FFDFA6"))
	for x in 270:
		var p := roundi(plint(x))
		for i in 3: if p + i < 360: d.tint(x, p + i, [1.9, 1.1, 0.5][i])
	for y in 238:
		for i in 5:
			d.tint(M.LINKS + i, y, [0.9, 0.6, 0.4, 0.2, 0.1][i])
			if y < plint(M.LINKS - 1 - i): d.tint(M.LINKS - 1 - i, y, [1.3, 0.9, 0.5, 0.3, 0.1][i])
			d.tint(M.RECHTS - 1 - i, y, [1.2, 0.8, 0.5, 0.3, 0.1][i])
	# het touw van de trap komt hier boven uit, door een gat in de vloer
	for y in range(36, 248):
		for i in 4: d.zet(95 + i, y, R.TOUW, 3.4 if i == 0 else (1.4 if posmod(y + i, 5) < 2 else 0.2 + 0.3 * i))
	for x in range(88, 106): for y in range(244, 252): if Vector2((x - 96.5) / 8.0, (y - 248.0) / 3.4).length() < 1.0 and (y > 247 or x < 95 or x > 98): d.zet(x, y, R.HOUT, 5.6)
	balk(d, -6, 18, 4)
	balk(d, 20, 24, 8)
	trapgat(d)
	return d

## Het gat in de vloer, met de eerste treden naar beneden, en een leuning erachter.
static func trapgat(d: Doek) -> void:
	var g := M.GAT
	var links := func(y: int) -> int: return roundi(lerpf(g.position.x + 5.0, g.position.x, float(y - g.position.y) / g.size.y))
	var rechts := func(y: int) -> int: return roundi(lerpf(g.end.x - 2.0, g.end.x + 8.0, float(y - g.position.y) / g.size.y))
	d.merk = 1                                                    # in het gat valt de zon niet
	for y in range(g.position.y, g.end.y):
		for x in range(links.call(y) - 3, mini(270, rechts.call(y) + 3)):
			if x < links.call(y): d.zet(x, y, R.HOUT, -1.0 if x < links.call(y) - 1 else 2.6)
			elif x >= rechts.call(y): d.zet(x, y, R.HOUT, 0.6)
			else:
				# de trap daalt naar rechts: elke trede ligt een stap lager, en begint dus lager in beeld; erboven zie je de achterwand
				var nr := (x - links.call(y)) / 12 as int
				var a := (x - links.call(y)) % 12 as int
				var q: int = y - g.position.y - 3 - nr * 6
				if q < 0: d.zet(x, y, R.HOUT, 4.6 + (0.9 if x % 9 == 0 else 0.0))
				else:
					var t := -0.4 + nr * 1.05 + (1.5 if q < 2 else 0.0) + (-0.9 if a == 11 else (1.9 if a < 2 and nr > 0 else 0.0))
					d.zet(x, y, R.HOUT, Toren.nerf(y, x, t, 4))
	d.merk = 0
	for x in range(g.position.x - 1, g.end.x + 8):
		for i in 3:
			if x < g.end.x + 1: d.zet(x, g.position.y - 3 + i, R.HOUT, [-0.6, 0.6, 3.0][i])
			d.zet(x - 1, g.end.y + i, R.HOUT, [-0.8, 0.8, 3.4][i])
	d.merk = 1
	for x in range(g.position.x + 4, g.end.x - 2):                   # de leuning
		for i in 4: d.zet(x, g.position.y - 25 + i, R.HOUT, Toren.nerf(x, i, [-0.4, 0.8, 1.6, 3.8][i], 2))
	for x0: int in [g.position.x + 2, g.end.x - 6]: Toren.stijl(d, x0, g.position.y - 30, g.position.y)
	d.merk = 0

## Boven het beeld: het dak van binnen. Schuine planken en vier zware sparren die naar de punt toe lopen.
static func dak(hoog: int) -> Doek:
	var d := Doek.new(270, hoog)
	var top := Vector2(135, -190)
	for y in hoog:
		for x in 270:
			var v := y - hoog
			var s := (x + 0.5 - top.x) / (v - top.y)
			var rij := floori((v + 400.0) / 9.0)
			var t := 1.6 + 0.5 * (Ruis.heel(rij, floori(s * 4.0 + 20.0 + (rij % 3) * 0.3), 5) % 3 - 1)
			if posmod(v, 9) == 0: t = 4.0
			elif posmod(v, 9) == 1: t -= 0.5
			for k: float in [-0.62, -0.22, 0.22, 0.62]:
				var af := (s - k) * (v - top.y)
				if absf(af) < 6.0: t = 0.6 - af * 0.12
				elif absf(af) < 7.0: t = 4.2
				elif af < 0.0 and af > -14.0: t += 1.2
			d.zet(x, y, R.HOUT, t)
	return d
