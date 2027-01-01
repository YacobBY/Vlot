# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles in het magazijn wat het verhaal kan laten bewegen, verwisselen of weghalen.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const S := preload("spullen.gd")
const Magazijn := preload("magazijn.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

## Jouw sleutel, nummer 13: groot, oud en van goud, met een leeg kaartje eraan. Hij staat tegen de achterkant van de plank.
static func sleutel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.SLEUTEL)
	v.ov(m.x, m.y - 27, 7.4, 7.0, R.GOUD, 3)
	v.ov(m.x, m.y - 27, 3.8, 3.4, R.PRUIM, 5, {"kant": false, "lijn": true})
	v.blok(m.x - 1.7, m.y - 21, m.x + 1.7, m.y, R.GOUD, 3, {"lijn": true})
	v.blok(m.x - 3, m.y - 20, m.x + 3, m.y - 17.6, R.GOUD, 2)
	v.blok(m.x + 1, m.y - 5, m.x + 7, m.y - 2, R.GOUD, 3)
	v.blok(m.x + 1, m.y - 10, m.x + 5.4, m.y - 7, R.GOUD, 3)
	v.omlijn(6)
	v.st([[m.x + 4, m.y - 23], [m.x + 9, m.y - 17]], 1.0, R.KAFT, 2, {"kant": false, "lijn": false})
	v.blok(m.x + 3, m.y - 18, m.x + 16, m.y - 8, R.PAPIER, 1, {"rond": 1.0})
	v.zet(int(m.x) + 9, int(m.y) - 17, R.ROOD, 4)
	v.omlijn(6)
	return v.plaat(M.SLEUTEL, Magazijn.licht)

## De paraplu naast jou. stand: "dicht", "half" (hij schiet los) of "open".
static func paraplu(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	var m := Vector2(M.PARAPLU)
	if stand == "dicht":
		S.paraplu(v, m.x, m.y, 3.0, 66.0, R.ROOD, 3)
		S.kaartje(v, m.x - 1, m.y - 48, -5, 7)
	else:
		var wijd := 31.0 if stand == "open" else 15.0
		var hoog := 21.0 if stand == "open" else 25.0
		var top := Vector2(m.x - 4, m.y - 62)
		v.st([[m.x + 1, m.y - 6], [top.x, top.y + 6]], 2.0, R.IJZER, 2)
		v.slinger([[m.x + 1, m.y - 8], [m.x + 1.6, m.y - 3], [m.x - 1, m.y - 0.6], [m.x - 5, m.y - 1], [m.x - 6, m.y - 4]], 2.6, R.HOUT, 3)
		var rand := top.y + hoog
		v._vorm(Rect2(top.x - wijd, top.y, wijd * 2, hoog + 4), func(q: Vector2) -> bool:
			var u := (q.x - top.x) / wijd
			if absf(u) >= 1.0: return false
			var boog := rand - hoog * sqrt(1.0 - pow(absf(u), 2.2))
			var golf := rand + 3.2 - 5.4 * absf(sin(u * PI * 2.0))                       # vier bogen onderlangs
			return q.y > boog and q.y < golf, R.ROOD, func(x: int, y: int) -> int:
			var u := (x + 0.5 - top.x) / wijd
			var d := clampf((y - top.y) / hoog, 0.0, 1.0)
			var baan := absf(u) / maxf(0.25, sqrt(d))
			return (3 if u > 0.0 else 4) + (1 if baan > 0.47 and baan < 0.56 or absf(u) < 0.02 else 0) - (1 if u > 0.22 and u < 0.5 and d < 0.6 else 0), {})
		v.st([[top.x, top.y + 1], [top.x, top.y - 5]], 1.4, R.IJZER, 2)
	v.omlijn(6)
	return v.plaat(M.PARAPLU, Magazijn.licht)

## Het kaartje dat onder jouw plek aan de plank hangt. Leeg: het spel zet er een nummer op. stand: "", "wieg0", "wieg1".
static func kaartje(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.KAARTJE)
	var q: Array = M.KAARTVAK
	var dx: float = {"": 0.0, "wieg0": -2.0, "wieg1": 2.0}[p.get("stand", "")]
	v.st([[m.x, m.y], [m.x - 5 + dx * 0.5, q[1] - 1]], 1.0, R.KAFT, 1, {"kant": false, "lijn": false})
	v.st([[m.x, m.y], [m.x + 5 + dx * 0.5, q[1] - 1]], 1.0, R.KAFT, 1, {"kant": false, "lijn": false})
	v.vh([[q[0] - 2 + dx, q[1] + 3], [q[0] + 2 + dx, q[1] - 2], [q[2] - 2 + dx, q[1] - 2], [q[2] + 2 + dx, q[1] + 3], [q[2] + 2 + dx * 1.5, q[3] + 2], [q[0] - 2 + dx * 1.5, q[3] + 2]], R.PAPIER, 1)
	for k: float in [-5.0, 5.0]: v.ov(m.x + k + dx * 0.8, q[1] + 0.6, 1.3, 1.3, R.ROOD, 4, {"kant": false, "lijn": false})
	v.omlijn(6)
	v.ov(m.x, m.y, 1.5, 1.5, R.KOPER, 2)
	return v.plaat(M.KAARTJE, func(_x: int, _y: int) -> float: return 0.6)

## Een handschoen die naar je zwaait. beeld: 0 recht, 1 naar links, 2 naar rechts.
static func handschoen(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.HANDSCHOEN)
	v.blok(m.x - 7, m.y - 4, m.x + 7, m.y, R.NOOT, 3, {"rond": 1.0})               # een houten voet met een stokje
	v.blok(m.x - 1.5, m.y - 12, m.x + 1.5, m.y - 3, R.NOOT, 3)
	S.handschoen(v, m.x, m.y - 11, [0.0, -24.0, 20.0][int(p.get("beeld", 0))], R.BLAUW, 2, false, R.PAPIER)
	v.omlijn(6)
	return v.plaat(M.HANDSCHOEN, func(x: int, y: int) -> float: return Magazijn.licht(x, y) - 0.5)

static func gebit(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	S.gebit(v, M.GEBIT.x, M.GEBIT.y, 3.0 * int(p.get("beeld", 0)))
	v.omlijn(6)
	return v.plaat(M.GEBIT, Magazijn.licht)

static func buste(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	S.buste(v, M.BUSTE.x, M.BUSTE.y + (1 if p.get("niest", false) else 0), p.get("niest", false))
	if p.get("neus", false): v.ov(M.BUSTE.x, M.BUSTE.y - 33.4, 4.2, 4.0, R.ROOD, 2, {"bol": true})
	S.kaartje(v, M.BUSTE.x + 11, M.BUSTE.y - 17, 3, 4)
	v.omlijn(6)
	for y in range(M.BUSTE.y, M.BUSTE.y + 3): for x in range(0, 70): v.wis(x, y)
	return v.plaat(M.BUSTE, func(x: int, y: int) -> float: return Magazijn.licht(x, y) - 0.6)

static func tuba(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	S.tuba(v, M.TUBA.x, M.TUBA.y, 2.4 * int(p.get("beeld", 0)))
	S.kaartje(v, M.TUBA.x + 13, M.TUBA.y - 22, 4, 5)
	v.omlijn(6)
	return v.plaat(M.TUBA, func(x: int, y: int) -> float: return Magazijn.licht(x, y) - 0.4)

static func wekker(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	S.wekker(v, M.WEKKER.x + [0, -1, 1][int(p.get("beeld", 0))], M.WEKKER.y, 8.0, R.PETROL, TAU * 0.86)
	v.omlijn(6)
	return v.plaat(M.WEKKER, Magazijn.licht)

## Een koffer. beeld 1: hij gaat op een kier, en er kijken twee ogen uit; 2: ze knipperen.
static func koffer(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.KOFFER)
	var k: int = p.get("beeld", 0)
	if k == 0: S.koffer(v, m.x, m.y, 44, 30, R.GROEN, 5)
	else:
		v.blok(m.x - 21, m.y - 30, m.x + 21, m.y - 4, R.NOOT, 8, {"rond": 2.0})
		for kant: float in [-1.0, 1.0]:
			if k >= 3: break
			if k == 1:
				v.ov(m.x + kant * 5, m.y - 23, 3.2, 2.8, R.PAPIER, 0, {"kant": false, "lijn": false})
				v.blok(m.x + kant * 5 - 1, m.y - 24, m.x + kant * 5 + 1, m.y - 21, R.NOOT, 9, {"kant": false, "lijn": false})
			else: v.blok(m.x + kant * 5 - 3, m.y - 23, m.x + kant * 5 + 3, m.y - 22, R.NOOT, 4, {"kant": false, "lijn": false})
		var onder := Vel.new(270, 360)
		S.koffer(onder, m.x, m.y, 44, 30, R.GROEN, 5)
		for y in range(int(m.y) - 36, int(m.y)): for x in range(int(m.x) - 23, int(m.x) + 23):
			if not onder.vol(x, y): continue
			var i := y * 270 + x
			if y >= m.y - 19: v.zet(x, y, onder._rijen[onder._rij[i]], onder._toon[i])
			elif y < m.y - 20: v.zet(x, y - 7, onder._rijen[onder._rij[i]], onder._toon[i])
		if k >= 3:                                                                   # een sok die denkt dat hij een slang is, uit de kier over het deksel heen
			var s := 0.0 if k == 3 else 3.0
			v.slinger([[m.x + 2, m.y - 19], [m.x - 1, m.y - 24], [m.x + 1 + s, m.y - 34], [m.x - 6 + s * 1.5, m.y - 40]], 7.6, R.ROOD, func(x: int, y: int) -> int: return 2 if posmod(y + x / 3, 6) < 3 else 4)
			v.ovs(m.x - 9 + s * 1.5, m.y - 39.5, 6.4, 4.2, -14.0, R.GOUD, 2)                # zijn neus is de teen van de sok, met twee knopen als ogen
			for d: float in [-3.0, 2.4]:
				v.ov(m.x - 7.5 + d + s * 1.5, m.y - 44, 2.5, 2.5, R.PAPIER, 0)
				v.zet(int(m.x - 8.5 + d + s * 1.5), int(m.y) - 44, R.NOOT, 9)
			v.st([[m.x - 15 + s * 1.5, m.y - 38], [m.x - 10 + s * 1.5, m.y - 36.5], [m.x - 5 + s * 1.5, m.y - 38]], 1.0, R.ROOD, 5, {"kant": false, "lijn": false})
	S.kaartje(v, m.x + 17, m.y - 20 - (7 if k > 0 else 0), 2, 4)
	v.omlijn(6)
	return v.plaat(M.KOFFER, Magazijn.licht)

## De lamp boven de open plek. aan: met een kegel van warm licht tot op de plank.
static func lamp(p := {}) -> Art.Plaat:
	var aan: bool = p.get("aan", false)
	var v := Vel.new(270, 360 + M.BOVEN)
	var o := M.BOVEN
	var m := Vector2(M.LAMP) + Vector2(0, o)
	for y in range(o - 30, int(m.y) - 16): v.zet(int(m.x), y, R.NOOT, 6)
	v.blok(m.x - 2.5, m.y - 19, m.x + 2.5, m.y - 13, R.KOPER, 3)
	if aan: 
		for y in range(int(m.y) - 2, int(m.y) + 5): for x in range(int(m.x) - 6, int(m.x) + 6): if Vector2(x + 0.5 - m.x, y + 0.5 - m.y).length() < 4.6: v.kleur(x, y, Palet.LICHT)
	else: v.ov(m.x, m.y, 4.4, 4.4, R.MARMER, 3, {"bol": true})
	v.vh([[m.x - 3, m.y - 14], [m.x + 3, m.y - 14], [m.x + 8, m.y - 8], [m.x + 17, m.y - 2], [m.x + 17, m.y], [m.x - 17, m.y], [m.x - 17, m.y - 2], [m.x - 8, m.y - 8]], R.GROEN, func(x: int, _y: int) -> int: return 5 if x < m.x - 6 else 3 if x > m.x + 1 and x < m.x + 7 else 4)
	if aan: for x in range(int(m.x) - 16, int(m.x) + 16): v.kleur(x, int(m.y) - 1, Palet.LICHT_D)
	else: for x in range(int(m.x) - 16, int(m.x) + 16): v.zet(x, int(m.y) - 1, R.PAPIER, 3)
	v.omlijn(6)
	var pl := v.plaat(Vector2i(M.LAMP.x, M.LAMP.y + o), func(x: int, y: int) -> float: return Magazijn.licht(x, y - o) - (1.0 if aan else 0.3))
	if not aan: return pl
	var img := Image.create_empty(132, 190, false, Image.FORMAT_RGBA8)             # de kegel: (66, 62) is de lamp
	for y in 190:
		for x in 132:
			var q := Vector2(x + 0.5 - 66, y + 0.5 - 62)
			var a := 0.0
			if q.y > -2.0 and y + M.LAMP.y - 62 < M.PLEK[3]:
				var half := 15.0 + q.y * 0.40
				a = 0.30 * clampf((half - absf(q.x)) * 0.16, 0.0, 1.0) * clampf(1.25 - q.y / 190.0, 0.0, 1.0)
			a = maxf(a, 0.50 * (1.0 - q.length() / 26.0))
			a = floorf(a * 16.0 + (0.5 if (x + y) % 2 == 0 else 0.0)) / 16.0
			if a > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, a))
	var uit := Image.create_empty(132, maxi(190, 62 - pl.dy + 190), false, Image.FORMAT_RGBA8)
	var hoog := -pl.dy - 62                                                        # het snoer steekt boven de gloed uit
	uit.blit_rect(img, Rect2i(0, 0, 132, 190), Vector2i(0, maxi(0, hoog)))
	uit.blend_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(66 + pl.dx, maxi(0, -hoog)))
	var r := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(r), -66 + r.position.x, -62 - maxi(0, hoog) + r.position.y)

## De ladder op wieltjes, met koperen haken aan de rail.
static func ladder(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LADDER2)
	var t := float(M.LADDERTOP)
	for y in range(int(m.y) - 15, int(t) + 4, -15): v.blok(m.x - 9, y, m.x + 9, y + 3, R.HOUT, 2)
	for kant: float in [-1.0, 1.0]:
		v.blok(m.x + kant * 9.5 - 2, t, m.x + kant * 9.5 + 2, m.y - 5, R.HOUT, func(x: int, y: int) -> int: return 2 + int(kant < 0) + int(Ruis.punt(x, y / 9, 3) < 0.2))
		v.ov(m.x + kant * 9.5, m.y - 3.4, 3.4, 3.4, R.IJZER, 4)
		v.ov(m.x + kant * 9.5, m.y - 3.4, 1.3, 1.3, R.KOPER, 2, {"kant": false, "lijn": false})
		v.slinger([[m.x + kant * 9.5, t + 2], [m.x + kant * 9.5, t - 5], [m.x + kant * 9.5 - 3, t - 7]], 2.0, R.KOPER, 2)
	v.omlijn(6)
	return v.plaat(M.LADDER2, func(x: int, y: int) -> float: return minf(3.0, Magazijn.licht(x, y)))

## Het luikje naar de hal. stand: "dicht" (er piept licht langs de randen), "kier", "open": je ziet de hal met zijn groene wand en een loket.
static func luikje(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "dicht")
	var v := Vel.new(270, 360)
	var q: Array = M.LUIKJE
	v.blok(q[0] - 5, q[1] - 5, q[2] + 5, q[3] + 3, R.NOOT, 3, {"rond": 1.0})
	v.blok(q[0] - 1, q[1] - 1, q[2] + 1, q[3], R.NOOT, 7, {"kant": false, "lijn": false})
	for y in range(q[1], q[3]):
		for x in range(q[0], q[2]):
			var k: Color
			var u: int = x - q[0]
			var w: int = y - q[1]
			# de hal van achter het loket: de groene wand met een zuil, de tegelvloer, en een koperen paaltje met een rood koord
			if w < 20: k = R.MARMER[1 + int(posmod(u, 3) == 0) * 2] if u > 6 and u < 15 else R.WAND[1 if u + w > 44 else 2 if u + w > 26 else 3]
			elif w < 23: k = R.NOOT[3 if w < 22 else 5]
			else:
				var s := w - 8.0
				var tu := (u - 30.0) * 2.6 / s + 20.0
				var tw := 62.0 / s
				k = (R.TEGEL if (floori(tu) + floori(tw)) % 2 == 0 else R.TEGELD)[0 if u > 18 + w * 0.3 else 1]
			if absi(u - 33) < 2 and w > 16 and w < 42: k = R.KOPER[2 if u > 32 else 4]
			elif Vector2(u - 32.5, w - 15.0).length() < 2.8: k = R.KOPER[2]
			elif absi(u - 33) < 5 and w > 40 and w < 44: k = R.KOPER[3]
			elif absf(w - 20.0 - 9.0 * sin(clampf((32.0 - u) / 32.0, 0.0, 1.0) * 1.9)) < 1.6 and u < 32: k = R.ROOD[4]
			v.kleur(x, y, k)
	if stand != "open":
		var tot: int = q[2] - (16 if stand == "kier" else 1)
		for y in range(q[1] + 1, q[3] - 1):
			for x in range(q[0] + 1, tot):
				var u: int = x - q[0]
				var t := 4 + int(posmod(u, 11) == 0) * 2 + int(Ruis.punt(x, y / 6, 5) < 0.15)
				if y - q[1] in [6, 7, 8, 9, q[3] - q[1] - 10, q[3] - q[1] - 9, q[3] - q[1] - 8, q[3] - q[1] - 7]: t = 3 + int(y - q[1] in [9, q[3] - q[1] - 7]) * 2
				v.zet(x, y, R.NOOT, t)
		for x in range(q[0], tot): v.kleur(x, q[1], Palet.LICHT_D); v.kleur(x, q[3] - 1, Palet.LICHT_D)
		for y in range(q[1], q[3]): v.kleur(q[0], y, Palet.LICHT_D); if stand == "dicht": v.kleur(tot, y, Palet.LICHT)
		v.ov(tot - 6, (q[1] + q[3]) * 0.5, 2.4, 2.4, R.KOPER, 2, {"bol": true})
	else:                                                                           # het deurtje staat naar ons toe open, links
		v.vh([[q[0] - 1, q[1]], [q[0] - 9, q[1] - 5], [q[0] - 9, q[3] + 5], [q[0] - 1, q[3]]], R.NOOT, func(_x: int, y: int) -> int: return 4 + int(posmod(y, 9) == 0))
	v.blok(q[0] - 8, q[3], q[2] + 8, q[3] + 5, R.HOUT, 2)                            # een plankje eronder
	v.omlijn(6)
	return v.plaat(Vector2i((q[0] + q[2]) / 2, q[3]), func(x: int, y: int) -> float: return Magazijn.licht(x, y) - 0.4)

## De oudste regel van de stad: een licht, verweerd stuk hout op de achterkant van de plank. Leeg: het spel zet er de letters op. stand "stof": er hangt nog een web voor.
static func regel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.REGEL
	v._vorm(Rect2(q[0] - 4, q[1] - 4, q[2] - q[0] + 8, q[3] - q[1] + 8), func(w: Vector2) -> bool:
		var r := 1.6 * (Ruis.vlek(w.x * 1.0, w.y * 1.0, 5.0, 4) - 0.5)
		return w.x > q[0] - 3 + r and w.x < q[2] + 3 + r and w.y > q[1] - 3 + r and w.y < q[3] + 3 + r, R.KAFT, func(x: int, y: int) -> int: return 1 + int(Ruis.punt(floori((x + y * 7) / 17.0), y, 8) < 0.16), {})
	for s: Array in [[q[0] - 1, q[1] - 1], [q[2] + 0, q[1] - 1], [q[0] - 1, q[3] + 0], [q[2] + 0, q[3] + 0]]: v.zet(s[0], s[1], R.NOOT, 6)
	v.omlijn(6)
	if p.get("stand", "") == "stof":
		for i in 5:
			var d := Vector2(-1, 0).rotated(-i * PI / 8.0) * 40.0
			v.st([[q[2] + 2, q[1] - 2], [q[2] + 2 + d.x, q[1] - 2 - d.y * 0.7]], 0.8, R.PAPIER, 1, {"op": true, "kant": false})
		for r: float in [10.0, 18.0, 27.0]:
			for i in 30:
				var a := PI * 0.5 * i / 29.0
				v.zet(int(q[2] + 2 - cos(a) * r), int(q[1] - 2 + sin(a) * r * 0.7), R.PAPIER, 1) if v.vol(int(q[2] + 2 - cos(a) * r), int(q[1] - 2 + sin(a) * r * 0.7)) else null
	return v.plaat(Vector2i((q[0] + q[2]) / 2, q[3]), func(_x: int, _y: int) -> float: return 0.0)

## De straal laag zonlicht, van het raampje naar de open plek: half doorzichtig, over de planken heen. Los, zodat het verhaal het avond kan laten worden. Voetpunt: links boven in het beeld.
static func straal(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(270, 250, false, Image.FORMAT_RGBA8)
	for y in range(6, 250):
		for x in 270:
			var s := Magazijn.straal(x + 0.5, y + 0.5)
			if s <= 0.0 or (Vector2(x + 0.5, y + 0.5) - Vector2(M.RAAM)).length() < M.RAAM_R + 4.0: continue
			if s < 1.0 and (x + y) % 2 == 0: continue
			var af := Vector2(x, y).distance_to(Vector2(M.RAAM)) / 220.0
			img.set_pixel(x, y, Color(Color("#FFD48C"), 0.25 if af < 0.34 else 0.20 if af < 0.68 else 0.15))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## Stofjes in de straal, acht beeldjes. Voetpunt: links boven in het beeld.
static func stof(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 260, false, Image.FORMAT_RGBA8)
	for i in 60:
		var x := 90.0 + Ruis.punt(i, 1, 9) * 150.0
		var y := 20.0 + Ruis.punt(i, 2, 9) * 220.0
		var fase := posmod(k + i * 3, 8)
		if fase > 5: continue
		var f := (k + i * 3) / 8.0 * TAU
		var q := Vector2i(int(x + 2.4 * sin(f)), int(y - fase))
		if Magazijn.straal(q.x, q.y) > 0.5: img.set_pixel(q.x, q.y, Color(Color("#FFF0C4"), 0.9 if fase in [2, 3] else 0.5))
	var r := img.get_used_rect()                        # alleen wat er echt is: dat scheelt geheugen
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## Een motje dat om de lamp draait. beeld 0 tot 7.
static func mot(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var a := TAU * k / 8.0
	var q := Vector2(cos(a) * 21.0, sin(a) * 6.0 + sin(a * 2.0) * 3.0)
	var v := Vel.new(80, 60)
	var m := Vector2(40, 30) + q
	var op := k % 2 == 0
	for kant: float in [-1.0, 1.0]: v.ov(m.x + kant * (2.2 if op else 1.4), m.y - (1.0 if op else 0.0), 2.4 if op else 1.4, 1.8, R.KAFT, 2, {"kant": false, "lijn": false})
	v.zet(int(m.x), int(m.y), R.NOOT, 5); v.zet(int(m.x), int(m.y) + 1, R.NOOT, 5)
	return v.plaat(Vector2i(40, 30), func(_x: int, _y: int) -> float: return 0.0)
