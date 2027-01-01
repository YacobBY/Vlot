# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De toren van binnen: de achtermuur van oude baksteen met resten kalk, twee smalle zijmuren, de vloer, drie trappen met hun overlopen, en de twee deuren.
##   Toren.teken(o) -> Doek       `o` = zoveel rijen boven rij 0 (voor boven.png); Toren.licht(x, y) -> zoveel trappen onder vol licht
const Doek := preload("doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")

# ------------------------------------------------------------------ licht

## Binnen de baan licht: 0 (rand) tot 1 (midden), of onder nul. f loopt van het raam (0) naar de vloer (1).
static func baan(x: float, y: float) -> float:
	var f := (y - 104.0) / (M.PLAS.y - 104.0)
	if f < 0.0 or f > 1.04: return -1.0
	var l := lerpf(203.0, M.PLAS.x - 44.0, f)
	var r := lerpf(226.0, M.PLAS.x + 44.0, f)
	var u := (x - l) / (r - l)
	return -1.0 if u < 0.0 or u > 1.0 else 1.0 - absf(u - 0.5) * 2.0

static func licht(x: float, y: float) -> float:
	var t := 3.75
	var raam := clampf(1.0 - Vector2(x - 213.0, (y - 118.0) * 0.9).length() / 92.0, 0.0, 1.0)
	var deur := clampf(1.0 - Vector2(x - 219.0, (y - 46.0) * 0.9).length() / 66.0, 0.0, 1.0)
	t -= 3.0 * raam * raam + 2.3 * deur * deur
	if y < 70.0: t += (70.0 - y) / 70.0 * 1.3
	if y < 0.0: t += minf(2.6, -y / 46.0)
	if x < 62.0: t += (62.0 - x) / 62.0 * 1.1
	if x > 214.0: t += (x - 214.0) / 56.0 * 0.9
	if y > 230.0 and x > 150.0: t += minf(0.7, (x - 150.0) / 120.0)
	return t

static func op_vloer(x: float, y: float) -> float:
	var p := Vector2((x - M.PLAS.x) / 46.0, (y - M.PLAS.y) / 12.5).length()
	return licht(x, y) - (2.6 if p < 0.90 else (1.3 if p < 1.06 else 0.4 * clampf(1.6 - p, 0.0, 1.0)))

# ------------------------------------------------------------------ muur en vloer

static func _muur(d: Doek, x: int, y: int, o: int) -> void:
	var s := 1.0
	var u := float(x)
	var extra := 0.0
	if x < M.LINKS or x >= M.RECHTS:
		var rand := float(M.LINKS if x < M.LINKS else M.RECHTS)
		s = (x - M.OOG.x) / (rand - M.OOG.x)
		u = rand + (s - 1.0) * 190.0 * (-1.0 if x < M.LINKS else 1.0)
		extra = 0.8 if x < M.LINKS else 1.9
	var v := M.OOG.y + (y - M.OOG.y) / s
	var rij := floori(v / 8.0)
	var a := u + (10.0 if rij & 1 else 0.0) + 400.0
	var k := floori(a / 20.0)
	var in_v := v - rij * 8.0
	var in_a := a - k * 20.0
	# resten kalk: grote rustige vlekken, met een rafelige onderkant
	var kalk := _kalk(u, v)
	if kalk > 0.0:
		var t := 0.0 + extra
		if _kalk(u, v + 1.3) <= 0.0: t += 1.5
		elif _kalk(u, v - 1.3) <= 0.0: t -= 0.6
		elif Ruis.vlek(u, v, 15.0, 8) < 0.30: t += 0.6
		elif Ruis.punt(floori(u / 3.0), floori(v), 4) > 0.975: t += 0.8
		return d.zet(x, y + o, R.KALK, t)
	if in_v < 1.0 or in_a < 1.0: return d.zet(x, y + o, R.VOEG, extra + 0.5)
	var t := extra + 0.2
	var h := Ruis.heel(k, rij, 17) % 9
	if h == 0: t += 0.9
	elif h == 1: t -= 0.7
	elif h == 2: t += 0.5
	if in_v < 2.0 or in_a > 19.0: t -= 0.5
	elif in_v > 7.0: t += 0.6
	if Ruis.punt(floori(u / 2.0), floori(v), 3) > 0.96: t += 0.7
	d.zet(x, y + o, R.STEEN, t)

static func _kalk(u: float, v: float) -> float:
	var w := Ruis.wolk(u * 0.9 + 40.0, v * 1.1 + 300.0, 74.0, 31) * 0.84 + Ruis.vlek(u, v, 7.0, 5) * 0.16
	return w - 0.515

static func _vloer(d: Doek, x: int, y: int, o: int) -> void:
	var s := (y + 0.5 - M.OOG.y) / (M.VLOER - M.OOG.y)
	var u := M.OOG.x + (x + 0.5 - M.OOG.x) / s
	const RIJEN := [1.0, 1.055, 1.13, 1.235, 1.37, 1.6]
	var rij := 0
	while rij < 4 and s >= RIJEN[rij + 1]: rij += 1
	var a := u + (16.0 if rij & 1 else 0.0) + 320.0
	var k := floori(a / 32.0)
	var t := 0.3 + 0.5 * (Ruis.heel(k, rij, 7) % 3 - 1)
	var px_rij: float = (s - RIJEN[rij]) * (M.VLOER - M.OOG.y)
	if px_rij < 1.0 or (a - k * 32.0) * s < 1.0: t = 2.1
	elif px_rij < 2.0: t -= 0.5
	elif Ruis.vlek(x * 0.6, y * 1.8, 6.0, 9) > 0.74: t += 0.6
	d.zet(x, y + o, R.VLOER, t)

## Waar de vloer begint, in rijen: bij de zijmuren lager.
static func plint(x: int) -> float:
	var s := 1.0
	if x < M.LINKS: s = (x - M.OOG.x) / (M.LINKS - M.OOG.x)
	elif x >= M.RECHTS: s = (x - M.OOG.x) / (M.RECHTS - M.OOG.x)
	return M.OOG.y + (M.VLOER - M.OOG.y) * s

static func muren(d: Doek, o := 0) -> void:
	for y in range(-o, d.h - o):
		for x in d.b:
			if y < plint(x): _muur(d, x, y, o)
			else: _vloer(d, x, y, o)
	for x in d.b:                                              # een plint van grote steen, en de hoek onderaan
		var p := roundi(plint(x))
		for i in range(1, 12):
			if p - i + o >= d.h: continue
			var voeg := (x + 9) % 31 == 0 or i == 11
			d.zet(x, p - i + o, R.KALK, (2.4 if voeg else (0.2 if i == 10 else 1.0)) + (0.0 if x >= M.LINKS and x < M.RECHTS else 1.2))
		for i in 3: d.tint(x, p + i + o, [1.8, 1.1, 0.5][i])
	for y in range(-o, d.h - o):                                # de twee hoeken van de toren
		for i in 5:
			if y < plint(M.LINKS - 1 - i): d.tint(M.LINKS - 1 - i, y + o, [1.3, 0.9, 0.5, 0.3, 0.1][i])
			if y < M.VLOER: d.tint(M.LINKS + i, y + o, [0.9, 0.6, 0.4, 0.2, 0.1][i])
			if y < M.VLOER: d.tint(M.RECHTS - 1 - i, y + o, [1.2, 0.8, 0.5, 0.3, 0.1][i])

# ------------------------------------------------------------------ trappen

static func nerf(x: int, y: int, toon: float, zaad: int) -> float:
	var n := Ruis.punt(floori((x + y * 7) / 11.0), y, zaad)
	return toon + (0.7 if n < 0.14 else (-0.6 if n > 0.93 else 0.0))

## De onderkant van trap `f` bij kolom x (de schuine lijn van de trapboom).
static func onder(f: int, x: float) -> float:
	var t: Array = M.TRAP[f]
	return lerpf(t[2], t[3], clampf((x - t[0]) / (float(t[1]) - float(t[0])), 0.0, 1.0)) + M.DIEP + 13.0

static func _hoort(f: int, x: int) -> bool: return x >= mini(M.TRAP[f][0], M.TRAP[f][1]) and x < maxi(M.TRAP[f][0], M.TRAP[f][1])

## Onder een trap en een overloop is de muur donkerder, en wat naar links.
static func schaduwen(d: Doek) -> void:
	for x in range(M.LINKS, M.RECHTS):
		for f in 3:
			if _hoort(f, clampi(x + 7, 0, 269)):
				var y0 := roundi(onder(f, x + 7.0))
				for i in range(-14, 24): if y0 + i < M.VLOER: d.tint(x, y0 + i, 1.7 if i < 9 else (1.1 if i < 17 else 0.5))
	for f in 3:
		var links := f == 1
		var x0 := M.LINKS if links else M.TRAP[f][1] as int
		var x1 := M.TRAP[f][1] as int if links else M.RECHTS
		for x in range(x0, x1):
			for i in range(0, 34): d.tint(x, M.BORDES[f] + M.DIEP + 8 + i, 1.9 if i < 12 else (1.2 if i < 24 else 0.5))

## Een trap: eerst de treden van achter naar voren, dan de boom eronder, met een zaagtand erin.
static func trap(d: Doek, f: int, zonder := []) -> void:
	var n: int = M.TRAP[f][4]
	var q0 := mini(M.TRAP[f][0], M.TRAP[f][1])
	var q1 := maxi(M.TRAP[f][0], M.TRAP[f][1])
	for i in n:
		var q: Array = M.trede(f, i)
		for x in range(q[0], q[1]):                                 # de boom
			var y0: int = q[2] + M.DIEP + 4
			var y1 := mini(roundi(onder(f, x + 0.5)), M.VLOER + M.DIEP + 4)
			for y in range(y0, y1 + 1):
				var t := nerf(x, y, 2.3, 5)
				if y == y0: t = 3.9
				elif y >= y1 - 1: t = 4.6 if y == y1 else 3.2
				elif (x - q0) % 24 == 11 and y == y1 - 5: t = 5.0
				d.zet(x, y, R.HOUT, t)
		if not i in zonder: tree(d, f, i, 0)

## Een trede. `zakt` 1: hij buigt door, met een barst en wat stof.
static func tree(d: Doek, f: int, i: int, zakt: int, kraakt := false) -> void:
	var q: Array = M.trede(f, i)
	var naar_rechts := f % 2 == 0
	var x0: int = q[0] - (1 if naar_rechts else 0)
	var x1: int = q[1] + (0 if naar_rechts else 1)
	for x in range(x0, x1):
		var bocht := 0
		if zakt > 0: bocht = 2 + roundi(2.0 * sin(PI * (x - x0 + 0.5) / (x1 - x0)))
		for y in range(q[2] + bocht, q[2] + M.DIEP + bocht):
			var in_y: int = y - bocht - q[2]
			var t := nerf(x, in_y * 2 + i * 31 + f * 77, 0.0, 9)
			if in_y == 7: t += 0.9                                  # twee planken per trede
			if in_y < 2: t += 1.0
			if x == (x0 if naar_rechts else x1 - 1): t -= 0.9          # de neus van de trede vangt licht
			elif x == (x1 - 1 if naar_rechts else x0): t += 1.8
			d.zet(x, y, R.HOUT, t - (0.5 if kraakt else 0.0))
		for j in 4:                                              # de voorkant
			d.zet(x, q[2] + M.DIEP + bocht + j, R.HOUT, [0.9, 1.9, 2.3, 4.6][j] - (0.4 if kraakt else 0.0))
	if kraakt:                                                    # een barst, en een spijker die eruit steekt
		var m := (x0 + x1) / 2
		for j in range(2, M.DIEP + 2): d.zet(m + [0, 1, 1, 0, -1, -1, 0, 1, 0, 0, -1, 0, 1, 1, 0, 0, 0][j], q[2] + j + (4 if zakt > 0 else 0), R.HOUT, 5.2 if zakt > 0 or j % 4 else 3.0)
		d.zet(x1 - 3, q[2] + 3, R.IJZER, 0.0)
		d.zet(x1 - 3, q[2] + 4, R.IJZER, 3.0)

static func overloop(d: Doek, f: int) -> void:
	var links := f == 1
	var y0: int = M.BORDES[f]
	var x0 := M.LINKS if links else M.TRAP[f][1] as int
	var x1 := M.TRAP[f][1] as int if links else M.RECHTS
	# links een schuine schoor naar de muur; rechts twee balkkoppen, want daar zitten het raam en de deur
	if links: d.streep(Vector2(M.LINKS + 3, y0 + M.DIEP + 42), Vector2(x1 - 8, y0 + M.DIEP + 10), 5.0, R.HOUT, 2.9)
	else: for bx: int in [x0 + 3, x1 - 9]: d.blok(bx, y0 + M.DIEP + 9, bx + 6, y0 + M.DIEP + 14, R.HOUT, func(x: int, y: int) -> float: return 4.6 if x == bx or y == y0 + M.DIEP + 13 else 2.6)
	for x in range(x0, x1):
		for y in range(y0, y0 + M.DIEP):
			var in_y := y - y0
			var t := nerf(x, in_y + f * 50, 0.0, 9)
			if in_y % 5 == 4: t = 1.7
			elif in_y % 5 == 0 and in_y > 0: t -= 0.5
			if in_y < 2: t += 1.0
			if (x - x0) % 23 == 3 and in_y % 5 == 2: t = 3.0
			d.zet(x, y, R.HOUT, t)
		for j in 9:
			var t: float = [0.7, 1.8, 2.1, 4.2, 2.7, 2.7, 3.0, 3.2, 5.0][j]
			if j > 3: t = nerf(x, y0 + j, t, 3)
			d.zet(x, y0 + M.DIEP + j, R.HOUT, t)

## Een stijl met een knop, op de hoek waar een trap en een overloop elkaar raken.
static func stijl(d: Doek, x: int, y0: int, y1: int) -> void:
	d.vorm(Rect2i(x - 1, y0 - 7, 9, 9), R.HOUT, func(px: int, py: int) -> bool: return Vector2(px + 0.5 - x - 3.0, py + 0.5 - y0 + 3.0).length() < 3.9, 0.2, 2.6)
	for y in range(y0, y1):
		for i in 6: d.zet(x + i, y, R.HOUT, nerf(y, x + i, [4.2, 2.2, 1.4, 1.0, 0.4, 0.0][i], 6) + (1.0 if y == y0 or y > y1 - 3 else 0.0))

# ------------------------------------------------------------------ raam en deuren

static func _boog(r: Rect2i, x: int, y: int, groei := 0) -> bool:
	var q := r.grow(groei)
	if x < q.position.x or x >= q.end.x or y < q.position.y or y >= r.end.y: return false
	var str_ := q.size.x / 2.0
	var m := q.position.x + str_
	return y >= q.position.y + str_ * 0.92 or Vector2((x + 0.5 - m) / str_, (q.position.y + str_ * 0.92 - y - 0.5) / (str_ * 0.92)).length() <= 1.0

static func _lijst(d: Doek, r: Rect2i, dik: int, toon := 0.0) -> void:
	for y in range(r.position.y - dik, r.end.y):
		for x in range(r.position.x - dik, r.end.x + dik):
			if _boog(r, x, y) or not _boog(r, x, y, dik): continue
			var m := Vector2(x + 0.5 - r.get_center().x, y + 0.5 - r.position.y - r.size.x * 0.46)
			var nr := floori((y - r.position.y) / 9.0) if m.y > 0.0 else 50 + floori(fposmod(m.angle(), TAU) / 0.52)
			var naad: bool = (y - r.position.y) % 9 == 0 if m.y > 0.0 else fposmod(m.angle(), 0.52) * m.length() < 1.1
			var t := toon + (0.5 if nr % 2 else -0.1)
			if naad: t += 1.8
			elif not _boog(r, x - 1, y, dik) or not _boog(r, x, y - 1, dik): t += 0.8 if x < r.get_center().x else -0.5
			d.zet(x, y, R.KALK, t)

static func raam(d: Doek) -> void:
	var r := M.RAAM
	_lijst(d, r, 5, -0.4)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if not _boog(r, x, y): continue
			var diep := not _boog(r, x - 4, y) or y >= r.end.y - 4       # de dikte van de muur: links en onder
			if diep: d.zet(x, y, R.KALK, 0.0 if y < r.end.y - 4 else -1.0)
			elif x == r.position.x + 12 or y == r.position.y + 17: d.zet(x, y, R.IJZER, 3.4)
			else: d.kleur(x, y, R.LICHT[clampi(int((y - r.position.y) / 11.0 + (0.5 if (x + y) % 2 else 0.0)), 0, 3)])
	d.blok(r.position.x - 7, r.end.y, r.end.x + 7, r.end.y + 4, R.KALK, func(_x: int, y: int) -> float: return -1.0 if y == r.end.y else (0.4 if y < r.end.y + 3 else 3.0))

## Boven, naar de klok: een open boog met avondlicht, en een stuk van de grote klok.
static func bovendeur(d: Doek) -> void:
	var r := M.BOVENDEUR
	_lijst(d, r, 5, -0.2)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if not _boog(r, x, y): continue
			if not _boog(r, x - 4, y): d.zet(x, y, R.KALK, -0.4)
			else:
				d.kleur(x, y, [Color("#F9D3BE"), Color("#FCDFC0"), Color("#FFE9BE"), Color("#FFEFCB")][clampi(int((y - r.position.y) / 15.0 + (0.5 if (x + y) % 2 else 0.0)), 0, 3)])
				if y > r.end.y - 11: d.zet(x, y, R.HOUT, 0.2 + (1.4 if (y - r.end.y) % 4 == 0 else 0.0))
	# de rand van de klok hangt in beeld, met de klepel eronder
	for y in range(r.position.y, 40):
		for x in range(r.position.x + 4, r.end.x):
			if not _boog(r, x, y): continue
			var half := 9.0 + (4.5 if y > 31 else (y - 7) * 0.12)
			var q := x - 223.0
			if y < 35 and absf(q) < half: d.zet(x, y, R.BRONS, (2.6 - q / half * 1.9) + (1.6 if y in [29, 34] else 0.0))
			elif y >= 35 and Vector2(q, y - 36.0).length() < 2.9: d.zet(x, y, R.BRONS, 4.4)

static func deur(d: Doek) -> void:
	var r := M.DEUR
	_lijst(d, r, 5, 0.2)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if not _boog(r, x, y): continue
			var a := x - r.position.x
			var t := nerf(y, x, 1.2, 12)
			if a % 7 == 0: t = 4.0
			elif a % 7 == 1: t -= 0.6
			if a < 3 or not _boog(r, x, y - 3): t += 1.6
			d.zet(x, y, R.HOUT, t)
			for band: int in [r.position.y + 20, r.end.y - 16]:
				if y >= band and y < band + 4: d.zet(x, y, R.IJZER, [0.6, 1.8, 2.0, 4.0][y - band] - (1.4 if a % 7 == 4 and y == band + 1 else 0.0))
	for q: Array in [[0, 0], [1, 0], [2, 0], [0, 1], [2, 1], [0, 2], [2, 2], [0, 3], [1, 3], [2, 3], [1, 4]]: d.zet(r.position.x + 5 + q[0], r.position.y + 31 + q[1], R.BRONS, 0.2 if q[1] < 2 else 1.6)
	for x in range(r.position.x, r.end.x): d.kleur(x, r.end.y - 1, Color("#FFDD9A"))              # licht onder de deur door
	for y in range(r.end.y, r.end.y + 3): for x in range(r.position.x - 4, r.end.x + 4): d.zet(x, y, R.KALK, 0.2 if y == r.end.y else 1.9)

# ------------------------------------------------------------------ kleine dingen

## Streepjes van krijt: wie de klok luidt, telt mee. Al veertig jaar.
static func krijt(d: Doek, x0: int, y0: int, groepen: int, zaad: int) -> void:
	for g in groepen:
		var gx := x0 + (g % 3) * 15 + Ruis.heel(g, 1, zaad) % 3
		var gy := y0 + g / 3 * 11 + Ruis.heel(g, 2, zaad) % 2
		for i in 4: for j in 7: d.zet(gx + i * 2 + int(j < 2 and i % 2), gy + j, R.KALK, -1.2 if j % 5 else -0.2)
		if g < groepen - 1: for i in 11: d.zet(gx - 2 + i, gy + 5 - i * 4 / 11, R.KALK, -1.2)

static func muizengat(d: Doek, x0: int) -> void:
	for y in range(287, 300):
		for x in range(x0 - 8, x0 + 9):
			var r := Vector2(x - x0, maxf(0.0, 293.0 - y)).length()
			if r < 5.0: d.kleur(x, y, Color("#FFCF7E") if r < 3.4 and y > 290 else Color("#C98B5A"))
			elif r < 7.0: d.zet(x, y, R.HOUT, 0.6)

static func web(d: Doek, hoek: Vector2, kant: float, maat: float) -> void:
	var af := func(x: float, y: float, t: float): d.zet(roundi(x), roundi(y), R.KALK, t)
	for i in 5:
		var a := hoek + Vector2(cos(0.06 + i * 0.36) * kant, sin(0.06 + i * 0.36)) * maat
		for j in int(maat): af.call(lerpf(hoek.x, a.x, j / maat), lerpf(hoek.y, a.y, j / maat), -0.4)
	for r: float in [0.34, 0.58, 0.84]:
		for i in 4:
			var a := hoek + Vector2(cos(0.06 + i * 0.36) * kant, sin(0.06 + i * 0.36)) * maat * r
			var c := hoek + Vector2(cos(0.06 + (i + 1) * 0.36) * kant, sin(0.06 + (i + 1) * 0.36)) * maat * r
			for j in 14:
				var p := a.lerp(c, j / 14.0).lerp(hoek, 0.12 * sin(PI * j / 14.0))
				af.call(p.x, p.y, 0.3)

# ------------------------------------------------------------------ alles

static func teken() -> Doek:
	var d := Doek.new()
	muren(d)
	schaduwen(d)
	krijt(d, 92, 62, 8, 3)
	web(d, Vector2(M.LINKS, 160), 1.0, 30.0)
	raam(d)
	bovendeur(d)
	deur(d)
	muizengat(d, 166)
	for f: int in [2, 1, 0]:
		overloop(d, f)
		var los: Array = []
		for q: Array in M.KRAAK: if q[0] == f: los.append(q[1])
		trap(d, f, los)
		if f == 2: stijl(d, M.TRAP[2][1] - 4, M.BORDES[2] - 20, M.BORDES[2] + M.DIEP + 7)
		elif f == 1: stijl(d, M.TRAP[1][1] - 2, M.BORDES[1] - 20, M.BORDES[1] + M.DIEP + 7)
	stijl(d, M.TRAP[0][1] - 4, M.BORDES[0] - 20, M.BORDES[0] + M.DIEP + 7)
	stijl(d, M.TRAP[0][0] - 3, M.VLOER - 22, M.VLOER + M.DIEP + 3)
	return d
