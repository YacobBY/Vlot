# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De toren van binnen: de ronde muur, de vloer van steen in ringen, de open deur met de sneeuw, het raampje, en de trap die langs de muur omhoog draait.
## nerf() komt uit plekken/torentrap/toren.gd (zelfde licentie).
##   Toren.teken(d)            tekent op een doek (ook het stuk boven het beeld, met d.oy)
##   Toren.licht(x, y)         zoveel trappen onder vol licht: de lantaarn links is warm, de deur en het raam rechts zijn koel
const Doek := preload("doek.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")
const B4 := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

static func korrel(x: int, y: int) -> float: return (B4[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0 - 0.5

# ------------------------------------------------------------------ licht

static func lamp(x: float, y: float) -> float: return clampf(1.0 - Vector2(x - M.LAMP.x, (y - M.LAMP.y + 16.0) * 0.92).length() / 150.0, 0.0, 1.0)
static func dag(x: float, y: float) -> float: return clampf(1.0 - Vector2(x - 198.0, (y - 272.0) * 1.15).length() / 104.0, 0.0, 1.0)
static func raamlicht(x: float, y: float) -> float: return clampf(1.0 - Vector2(x - 196.0, (y - 126.0) * 0.86).length() / 74.0, 0.0, 1.0)

static func licht(x: float, y: float) -> float:
	var l := lamp(x, y)
	var k := dag(x, y)
	var r := raamlicht(x, y)
	var t := 3.0 - 2.7 * l * l - 2.1 * k * k - 1.7 * r * r
	t -= 0.9 * clampf(1.0 - Vector2((x - 146.0) / 96.0, (y - 130.0) / 92.0).length(), 0.0, 1.0)
	if y < 84.0: t += (84.0 - y) / 84.0 * 1.5
	if y < 0.0: t += minf(3.4, -y / 34.0)
	if x < 34.0: t += (34.0 - x) / 34.0 * 0.9
	if x > 232.0: t += (x - 232.0) / 38.0 * 0.8
	return t

## Welke rij kleuren de steen hier heeft: goud bij de lantaarn, koel bij de sneeuw, en anders gewoon warm.
static func muurrij(x: int, y: int) -> Array:
	var q := korrel(x, y) * 0.16
	if dag(x, y) + q > 0.84: return R.KOEL
	return R.GLOED if lamp(x, y) + q > 0.60 else R.STEEN

static func vloerrij(x: int, y: int) -> Array: return R.GLOED if lamp(x, y) + korrel(x, y) * 0.16 > 0.70 else R.VLOER

# ------------------------------------------------------------------ rond

## Per kolom van het beeld: de hoek op de muur, hoe groot een maat daar is, en hoe ver langs de muur.
static func kolom(px: float, r := M.R) -> Vector3:
	var u := (px - M.OOG.x) / M.D
	var z := (-u * u * M.D + sqrt(maxf(0.0, r * r * (1.0 + u * u) - u * u * M.D * M.D))) / (1.0 + u * u)
	var a := atan2(u * (z + M.D), z)
	return Vector3(rad_to_deg(a), M.D / (M.D + z), a * r)

static func plint(x: int) -> float: return M.OOG.y + M.H * kolom(x + 0.5).y

static func _in_gat(g: Dictionary, a: float, y: float, groei := 0.0) -> bool:
	var q: float = deg_to_rad(a - float(g.a)) * M.R
	var half: float = float(g.b) / 2.0 + groei
	if absf(q) > half or y < float(g.y) - (groei if g.y > 0.0 else 0.0): return false
	var top: float = float(g.y) + float(g.h) + groei
	var bocht := half * 0.86
	return y <= top - bocht or Vector2(q / half, (y - top + bocht) / bocht).length() <= 1.0

static func muren(d: Doek) -> void:
	var kol: Array = []
	for x in d.b + 1: kol.append(kolom(x + 0.5))
	for x in d.b:
		var q: Vector3 = kol[x]
		for y in range(-d.oy, d.h - d.oy):
			var hoog := M.H - (y + 0.5 - M.OOG.y) / q.y
			if hoog < 0.0: break
			var laag := hoog < 22.0
			var rij := floori(hoog / 17.0) if not laag else -1
			var voet := (hoog - rij * 17.0) * q.y if not laag else hoog * q.y
			var schuif := (20.5 if rij & 1 else 0.0) + Ruis.heel(rij, 5, 3) % 11 + 600.0
			var k := floori((q.z + schuif) / 41.0)
			var t := 0.0
			match Ruis.heel(k, rij, 17) % 11:
				0: t = 0.8
				1: t = -0.5
				2, 3: t = 0.4
				4: t = -0.25
			if floori(((kol[x + 1] as Vector3).z + schuif) / 41.0) != k or voet < 1.0 and not laag: t = 1.15
			elif not laag and voet > 17.0 * q.y - 1.0: t -= 0.45
			elif not laag and voet < 2.0: t += 0.35
			elif Ruis.punt(floori(q.z / 2.0), floori(hoog / 1.5), 3) > 0.974: t += 0.7
			elif Ruis.wolk(q.z + 300.0, hoog * 1.3, 26.0, 21) > 0.70: t += 0.35
			if laag:                                           # een rand van grote stenen onderaan
				if hoog > 22.0 - 1.4 / q.y: t = -0.8
				elif hoog > 22.0 - 2.8 / q.y: t = 1.2
				else: t += 0.35
				if hoog < 9.0: t += (9.0 - hoog) / 9.0 * 1.0
			for r in 3:                                          # de schaduw onder de trap valt naar links
				var af := M.trap(q.x + 5.0, r) - 18.0 - hoog
				if af > -12.0 and af < 34.0: t += 1.7 * (1.0 - maxf(0.0, af) / 34.0)
			d.zet(x, y, muurrij(x, y), t)

# ------------------------------------------------------------------ vloer en sneeuw

static func _steen(x: float, z: float) -> int:
	var r := Vector2(x, z).length()
	if r < 15.0: return 0
	var ring := floori((r - 15.0) / 25.0)
	var n := roundi(TAU * (27.5 + ring * 25.0) / 41.0)
	return 1 + ring * 1000 + int(fposmod(atan2(x, z) / TAU + Ruis.punt(ring, 3, 9), 1.0) * n)

## Waar de sneeuw ligt die door de deur naar binnen waait: boven nul.
static func sneeuw(x: float, z: float) -> float:
	var v := Vector2(x, z) - Vector2(sin(deg_to_rad(M.DEUR.a)), cos(deg_to_rad(M.DEUR.a))) * M.R
	var naar := Vector2(-0.66, -0.75)
	var l := v.dot(naar)
	var q := absf(v.dot(naar.orthogonal()) + 4.0)
	return minf(25.0 + maxf(0.0, l) * 0.30 - q, (104.0 - l) * 0.55) + (Ruis.wolk(x + 200.0, z + 200.0, 21.0, 5) - 0.5) * 34.0

static func vloer(d: Doek) -> void:
	var nr := PackedInt32Array()
	nr.resize((d.b + 1) * (d.h + 1))
	nr.fill(-1)
	var top := 272
	for y in range(top, 361): for x in d.b + 1:
		var s := (y + 0.5 - M.OOG.y) / M.H
		var wx := (x + 0.5 - M.OOG.x) / s
		var wz := M.D / s - M.D
		if Vector2(wx, wz).length() < M.R or s > 1.0 and wz < 0.0: nr[(y - top) * (d.b + 1) + x] = _steen(wx, wz)
	for y in range(top, 360): for x in d.b:
		var i := (y - top) * (d.b + 1) + x
		if nr[i] < 0: continue
		var s := (y + 0.5 - M.OOG.y) / M.H
		var wx := (x + 0.5 - M.OOG.x) / s
		var wz := M.D / s - M.D
		var t := [0.0, 0.5, -0.4, 0.25, 0.0, -0.2, 0.7][Ruis.heel(nr[i], 2, 7) % 7] as float
		if nr[i + 1] != nr[i] or nr[i + d.b + 1] != nr[i]: t = 1.5
		elif y > top and nr[i - d.b - 1] != nr[i]: t -= 0.55
		elif Ruis.vlek(x * 0.6, y * 1.7, 7.0, 9) > 0.78: t += 0.45
		var kant := M.R - Vector2(wx, wz).length()
		if kant < 15.0: t += 1.3 * (1.0 - kant / 15.0)
		var q := sneeuw(wx, wz)
		if q > 0.0:
			t = 0.2 + (0.7 if Ruis.vlek(wx, wz, 13.0, 8) > 0.62 else 0.0)
			if sneeuw(wx - 2.6, wz - 2.2) <= 0.0: t += 2.0            # de onderrand heeft een blauwe schaduw
			elif sneeuw(wx + 2.0, wz + 2.0) <= 0.0: t -= 0.6
			d.zet(x, y, R.SNEEUW, t - 0.6)
		else:
			if q > -3.2 and sneeuw(wx + 2.4, wz + 2.4) > 0.0: t += 0.8
			d.zet(x, y, vloerrij(x, y), t)
	# losse vlokken eromheen
	for i in 90:
		var a := Ruis.punt(i, 1, 41)
		var x := roundi(74.0 + 180.0 * Ruis.punt(i, 2, 41))
		var y := roundi(292.0 + 58.0 * a)
		if d.vol(x, y) and sneeuw((x - M.OOG.x) / ((y - M.OOG.y) / M.H), M.D / ((y - M.OOG.y) / M.H) - M.D) > -24.0: d.zet(x, y, R.SNEEUW, 0.0)

# ------------------------------------------------------------------ deur en raam

## Hier kijk je door een gat in de muur: naar buiten, of tegen de dikte van de muur aan.
static func gat(d: Doek, g: Dictionary, buiten: Callable) -> void:
	var p0 := M.proj(g.a, M.R, float(g.y) + float(g.h) + 8.0)
	for x in range(roundi(p0.x) - 34, mini(270, roundi(p0.x) + 34)):
		var q := kolom(x + 0.5)
		var q2 := kolom(x + 0.5, M.R + float(g.dik))
		for y in range(roundi(p0.y) - 4, 300):
			var hoog := M.H - (y + 0.5 - M.OOG.y) / q.y
			if hoog < -0.6: break
			if not _in_gat(g, q.x, hoog):
				if not _in_gat(g, q.x, hoog, 7.5): continue
				# een lijst van lichte stenen eromheen
				var m: float = deg_to_rad(q.x - float(g.a)) * M.R
				var mid: float = float(g.y) + float(g.h) - float(g.b) * 0.43
				var nr := floori((hoog - float(g.y)) / 11.0) if hoog < mid else 40 + floori(atan2(hoog - mid, m) / 0.50)
				var onder := floori((hoog - 1.3 - float(g.y)) / 11.0) if hoog < mid else 40 + floori((atan2(hoog - mid, m) - 1.5 / float(g.b)) / 0.50)
				var t := (-1.0 if nr & 1 else -0.35) + (1.5 if nr != onder else 0.0)
				if not _in_gat(g, q.x, hoog, 6.2): t += 1.4 if m < 0.0 else 0.5
				elif _in_gat(g, q.x, hoog, 1.3): t -= 0.5
				d.zet(x, y, muurrij(x, y), t)
				continue
			var h2 := M.H - (y + 0.5 - M.OOG.y) / q2.y
			var a2 := rad_to_deg(deg_to_rad(q2.x - float(g.a)) * (M.R + float(g.dik)) / M.R) + float(g.a)
			if h2 < float(g.y):
				if g.y > 0.0: d.zet(x, y, R.SNEEUW, -0.6 if h2 > float(g.y) - 9.0 else 0.6)          # sneeuw op de vensterbank
				else: d.zet(x, y, R.SNEEUW, 0.0)
			elif _in_gat(g, a2, h2): buiten.call(x, y)
			else: d.zet(x, y, R.KOEL, 0.4 if q2.x < float(g.a) else -0.6)

const LUCHT := [Color("#A9CCEC"), Color("#BED9F1"), Color("#D5E6F5"), Color("#EAF0F4"), Color("#FAF1E8")]
const PLEIN := [Color("#FFFFFF"), Color("#F1F6FD"), Color("#DFE9F7"), Color("#C6D6EC"), Color("#A9BEDD")]

## Het plein in de sneeuw: een huis met een lichtje aan, een den, en heel grote pootafdrukken die naar de deur toe komen.
static func plein(d: Doek, x: int, y: int) -> void:
	const E := 262
	var k: Color = LUCHT[clampi((y - 226) / 7, 0, 4)] if y < E else PLEIN[1 if y > E + 4 or (x + y) % 2 else 0]
	if y < E and y > E - 4 - roundi(3.0 * sin(x * 0.16)): k = Color("#D9E5EF")
	var hx := x - 200                                              # het huis
	var dak := E - 22 + absi(hx - 3) * 3 / 4
	if absi(hx - 3) < 12 and y >= dak and y < E - 12 + 2: k = PLEIN[0] if y < dak + 4 else Color("#C77F6C")
	if absi(hx - 3) < 9 and y >= maxi(dak + 4, E - 12) and y < E: k = Color("#F1DCC3") if hx < 6 else Color("#DCC3B2")
	if hx in [0, 1, 2] and y in [E - 9, E - 8, E - 7, E - 6]: k = Color("#FFE49A")
	if hx in [6, 7, 8] and y > E - 9 and y < E: k = Color("#7E93B8")
	var dx := x - 184                                              # de den
	var breed := (y - (E - 20)) * 6 / 20 + posmod(y - E, 6) / 2
	if y >= E - 20 and y < E - 1 and absi(dx) <= breed: k = PLEIN[0] if posmod(y - E, 6) < 2 or dx > breed - 2 else Color("#7FA79B")
	for q: Array in [[207, E + 6, 2.4], [199, E + 11, 3.0], [206, E + 17, 3.8], [196, E + 24, 4.8]]:
		var v := Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / (q[2] * 0.5))
		if v.length() < 1.0: k = PLEIN[3] if v.y > -0.1 else PLEIN[4]
	d.kleur(x, y, k)

static func hemel(d: Doek, x: int, y: int) -> void:
	var k: Color = LUCHT[clampi((y - 92) / 9 + (1 if (x + y) % 2 and posmod(y - 92, 9) > 6 else 0), 0, 4)]
	if Ruis.punt(x, y, 77) > 0.955: k = Color.WHITE
	d.kleur(x, y, k)
	if x == 200 or y == 119: d.zet(x, y, R.HOUT, 4.4)
	elif x == 201 or y == 120: d.zet(x, y, R.HOUT, 2.2)

## De deur staat open, met zijn rug bijna tegen de muur.
static func deurblad(d: Doek) -> void:
	var g := M.DEUR
	var a: float = float(g.a) + rad_to_deg(float(g.b) / 2.0 / M.R)
	var p := Vector2(sin(deg_to_rad(a)), cos(deg_to_rad(a))) * (M.R - 1.0)
	var naar := Vector2(0.27, -0.963) * (float(g.b) - 2.0)
	var van := func(f: float, y: float) -> Vector2:
		var w := p + naar * f
		var s := M.D / (M.D + w.y)
		return Vector2(M.OOG.x + w.x * s, M.OOG.y - (y - M.H) * s)
	var x0 := roundi((van.call(0.0, 0.0) as Vector2).x)
	var x1 := roundi((van.call(1.0, 0.0) as Vector2).x)
	for x in range(x0 - 3, x1 + 2):
		var f := clampf((x + 0.5 - x0) / (x1 - x0), 0.0, 1.0)
		var bocht := 1.0 - sqrt(maxf(0.0, 1.0 - pow(2.0 * f - 1.0, 2.0)))
		var boven: Vector2 = van.call(f, float(g.h) - 2.0 - bocht * 21.0)
		var onder: Vector2 = van.call(f, 1.0)
		var plank := floori(f * 5.0)
		for y in range(roundi(boven.y), roundi(onder.y) + 1):
			var m := (y - boven.y) / (onder.y - boven.y)
			var t := nerf(y, x, 1.4 + [0.0, 0.5, -0.2, 0.3, 0.0][mini(plank, 4)], 12)
			if x < x0: t = 4.2
			elif x == x1 + 1: t = -0.6
			elif floori((x + 1.5 - x0) / (x1 - x0) * 5.0) != plank: t = 3.4
			if y == roundi(boven.y): t -= 1.2
			elif y == roundi(onder.y): t += 2.0
			d.zet(x, y, R.HOUT, t)
			for band: float in [0.30, 0.78]:
				var b0 := roundi(lerpf(boven.y, onder.y, band) if band > 0.5 else (van.call(f, 51.0) as Vector2).y)
				if y >= b0 and y < b0 + 4 and x >= x0 and f < 0.93: d.zet(x, y, R.IJZER, [0.4, 1.7, 2.0, 4.0][y - b0] - (1.4 if floori(f * 5.0 + 0.5) != floori((x + 1.5 - x0) / (x1 - x0) * 5.0 + 0.5) else 0.0))
	var k: Vector2 = van.call(0.84, 36.0)
	for q: Array in [[0, 0], [1, 0], [2, 0], [0, 1], [2, 1], [0, 2], [2, 2], [0, 3], [1, 3], [2, 3]]: d.zet(roundi(k.x) + q[0], roundi(k.y) + q[1], R.IJZER, 0.0 if q[1] < 2 else 2.6)

## Een hoop sneeuw tegen iets aan: (cx, voet), half zo breed als `b`, `hoog` hoog.
static func hoop(d: Doek, cx: float, voet: float, half: float, hoog: float, zaad: int) -> void:
	for x in range(floori(cx - half), ceili(cx + half) + 1):
		var f := (x + 0.5 - cx) / half
		if absf(f) >= 1.0: continue
		var top := voet - hoog * pow(1.0 - f * f, 0.72) * (0.84 + 0.32 * Ruis.vlek(x, 0.0, 6.0, zaad))
		var bodem := voet + 3.2 * sqrt(1.0 - f * f)
		for y in range(roundi(top), roundi(bodem) + 1):
			var m := (y - top) / maxf(1.0, bodem - top)
			var t := -0.9 + m * 2.2 - f * 0.9 + (0.5 if Ruis.vlek(x, y * 1.6, 5.0, zaad + 3) > 0.64 else 0.0)
			if y >= roundi(bodem) - 1: t += 1.3
			d.zet(x, y, R.SNEEUW, t)

# ------------------------------------------------------------------ de trap

static func nerf(x: int, y: int, toon: float, zaad: int) -> float:
	var n := Ruis.punt(floori((x + y * 7) / 11.0), y, zaad)
	return toon + (0.7 if n < 0.14 else (-0.6 if n > 0.93 else 0.0))

## De onderkant van de boom onder de trap; die zakt niet door de vloer.
static func _laagst(a: float, k: int) -> float: return maxf(0.0, M.trap(a, k) - 17.0)

## Een stuk trap: tree `i` van ronde `k`, met de boom eronder en soms een stijl. `a0` en `a1` zijn de hoeken van de tree.
static func _tree(d: Doek, i: int, k: int) -> void:
	var da := 360.0 / M.TREDEN
	var a0 := M.BEGIN + i * da
	var a1 := a0 + da
	var am := (a0 + a1) / 2.0
	var top := (i + 1.0) * M.RONDE / M.TREDEN + k * M.RONDE
	var in_ := M.R - M.BREED
	var p := func(a: float, r: float, y: float) -> Vector2: return M.proj(a, r, y)
	if k > 0:                                                    # hoog boven je: daar zie je alleen de dichte onderkant, van planken
		d.veel([p.call(a0, in_, M.trap(a0, k) - 17.0), p.call(am, in_, M.trap(am, k) - 17.0), p.call(a1, in_, M.trap(a1, k) - 17.0), p.call(a1, M.R, M.trap(a1, k) - 17.0), p.call(am, M.R, M.trap(am, k) - 17.0), p.call(a0, M.R, M.trap(a0, k) - 17.0)], R.HOUT,
			func(x: int, y: int) -> float: return nerf(x, y * 2 + i * 17, 4.1 if i % 2 else 3.6, 9))
		for j in 6:
			var c0 := lerpf(a0, a1, j / 6.0)
			var c1 := lerpf(a0, a1, (j + 1.0) / 6.0)
			d.veel([p.call(c0, in_, M.trap(c0, k) + 11.0), p.call(c1, in_, M.trap(c1, k) + 11.0), p.call(c1, in_, M.trap(c1, k) - 17.0), p.call(c0, in_, M.trap(c0, k) - 17.0)], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 2.5, 5))
			var r0: Vector2 = p.call(c0, in_, M.trap(c0, k) + 11.0)
			var r1: Vector2 = p.call(c1, in_, M.trap(c1, k) + 11.0)
			for q in 9: d.zet(roundi(lerpf(r0.x, r1.x, q / 8.0)), roundi(lerpf(r0.y, r1.y, q / 8.0)), R.HOUT, 0.6)
		var e0: Vector2 = p.call(a0, in_, M.trap(a0, k) - 17.0)
		var e1: Vector2 = p.call(a1, in_, M.trap(a1, k) - 17.0)
		for x in range(roundi(e0.x), roundi(e1.x)):
			var y := roundi(lerpf(e0.y, e1.y, (x + 0.5 - e0.x) / maxf(0.5, e1.x - e0.x)))
			d.zet(x, y, R.HOUT, 5.0)
			d.zet(x, y - 1, R.HOUT, 1.2)
		if i == 0:                                               # links komt de trap naar je toe: daar kijk je tegen zijn kant aan
			d.veel([p.call(a0, in_, M.trap(a0, k) + 11.0), p.call(a0, M.R + 6.0, M.trap(a0, k) + 11.0), p.call(a0, M.R + 6.0, M.trap(a0, k) - 17.0), p.call(a0, in_, M.trap(a0, k) - 17.0)], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 3.1, 11))
			var h0: Vector2 = p.call(a0, in_, M.trap(a0, k) + 11.0)
			var h1: Vector2 = p.call(a0, in_, M.trap(a0, k) - 17.0)
			for x in range(0, roundi(h0.x)):
				for q: Array in [[0, 0.6], [1, 1.4], [7, 4.6], [8, 2.2], [15, 4.6], [16, 2.2]]: if roundi(h0.y) + q[0] < roundi(h1.y): d.zet(x, roundi(h0.y) + q[0], R.HOUT, q[1])
				d.zet(x, roundi(h1.y), R.HOUT, 5.2)
		return
	if am > 0.0:                                                 # rechts loopt de onderkant met de trap mee omhoog, in een vloeiende bocht
		for j in 6:
			var b := lerpf(a0, a1, (j + 1) / 6.0)
			d.veel([p.call(b, in_, top), p.call(b, M.R + 1.0, top), p.call(b, M.R + 1.0, _laagst(b, k)), p.call(b, in_, _laagst(b, k))], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 3.0, 4))
			var o: Vector2 = p.call(b, M.R + 1.0, _laagst(b, k))
			var o_: Vector2 = p.call(lerpf(a0, a1, j / 6.0), M.R + 1.0, _laagst(lerpf(a0, a1, j / 6.0), k))
			for q in 7: d.zet(roundi(lerpf(o_.x, o.x, q / 6.0)), roundi(lerpf(o_.y, o.y, q / 6.0)), R.HOUT, 4.8)
	# de onderkant of de bovenkant
	if top - M.DIK > M.H: d.veel([p.call(a0, in_, top - M.DIK), p.call(a0, M.R, top - M.DIK), p.call(am, M.R, top - M.DIK), p.call(a1, M.R, top - M.DIK), p.call(a1, in_, top - M.DIK), p.call(am, in_, top - M.DIK)], R.HOUT,
		func(x: int, y: int) -> float: return nerf(x, y * 2 + i * 31, 3.3, 9))
	else: d.veel([p.call(a0, in_, top), p.call(a0, M.R, top), p.call(am, M.R, top), p.call(a1, M.R, top), p.call(a1, in_, top), p.call(am, in_, top)], R.HOUT,
		func(x: int, y: int) -> float: return nerf(x, y * 2 + i * 31, -0.5, 9))
	# de kant waar je tegenaan kijkt, dicht: links het stootbord onder de neus van de tree, rechts de achterkant van de trap
	var az := a0 if am < 0.0 else a1
	var laag := top - M.RONDE / M.TREDEN if am < 0.0 else _laagst(a1, k)
	d.veel([p.call(az, in_, top), p.call(az, M.R, top), p.call(az, M.R, laag), p.call(az, in_, laag)], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 2.6 if am < 0.0 else 3.2, 4))
	d.veel([p.call(az, in_, top), p.call(az, M.R, top), p.call(az, M.R, top - M.DIK), p.call(az, in_, top - M.DIK)], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 0.9 if am < 0.0 else 1.3, 4))
	var v0: Vector2 = p.call(az, in_, top - M.DIK)
	var v1: Vector2 = p.call(az, M.R, top - M.DIK)
	for x in range(roundi(minf(v0.x, v1.x)), roundi(maxf(v0.x, v1.x))): d.tint(x, roundi(lerpf(v0.y, v1.y, (x + 0.5 - v0.x) / (v1.x - v0.x))), 1.8)
	# de boom onder de treden: een band die meedraait, met een zaagtand
	var n := 3
	for j in n:
		var b0 := lerpf(a0, a1, float(j) / n)
		var b1 := lerpf(a0, a1, float(j + 1) / n)
		d.veel([p.call(b0, in_, top - M.DIK), p.call(b1, in_, top - M.DIK), p.call(b1, in_, _laagst(b1, k)), p.call(b0, in_, _laagst(b0, k))], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 2.5, 5))
		var q0: Vector2 = p.call(b0, in_, _laagst(b0, k))
		var q1: Vector2 = p.call(b1, in_, _laagst(b1, k))
		for x in range(roundi(minf(q0.x, q1.x)), maxi(roundi(maxf(q0.x, q1.x)), roundi(minf(q0.x, q1.x)) + 1)):
			var y := roundi(lerpf(q0.y, q1.y, (x + 0.5 - q0.x) / (q1.x - q0.x) if absf(q1.x - q0.x) > 0.5 else 0.5))
			d.zet(x, y, R.HOUT, 5.0)
			d.zet(x, y - 1, R.HOUT, 3.4)
	# de neus van de tree, met een lichte bovenrand
	d.veel([p.call(a0, in_, top), p.call(am, in_, top), p.call(a1, in_, top), p.call(a1, in_, top - M.DIK), p.call(am, in_, top - M.DIK), p.call(a0, in_, top - M.DIK)], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 0.9, 7))
	var n0: Vector2 = p.call(a0, in_, top)
	var n1: Vector2 = p.call(a1, in_, top)
	for x in range(roundi(n0.x), roundi(n1.x)):
		var y := roundi(lerpf(n0.y, n1.y, (x + 0.5 - n0.x) / maxf(1.0, n1.x - n0.x)))
		d.zet(x, y, R.HOUT, -0.6)
		d.tint(x, y + roundi(M.DIK * 0.8) + 1, 2.0)

const STIJL := 33.0

static func _stijl(d: Doek, i: int, k: int) -> void:
	var da := 360.0 / M.TREDEN
	var a := M.BEGIN + (i + 0.5) * da
	var top := (i + 1.0) * M.RONDE / M.TREDEN + k * M.RONDE
	var q := M.proj(a, M.R - M.BREED + 2.0, top - 1.0)
	var t := M.proj(a, M.R - M.BREED + 2.0, top + STIJL)
	var dik := 4 if absf(a) > 62.0 else 3
	for y in range(roundi(t.y), roundi(q.y) + 1): for j in dik: d.zet(roundi(q.x) - dik / 2 + j, y, R.HOUT, nerf(y, j, [3.0, 1.2, 0.2, -0.2][j + (0 if dik == 4 else (1 if j == 2 else 0))], 6) + (1.0 if y > roundi(q.y) - 2 else 0.0))
	d.ovaal(q.x + (0.5 if dik == 3 else 0.0), t.y - 2.0, dik * 0.5 + 1.2, dik * 0.5 + 1.0, R.HOUT, 0.3, 2.4)

## De leuning is een touw dat van stijl naar stijl hangt.
static func _leuning(d: Doek, i: int, j: int, k: int) -> void:
	var da := 360.0 / M.TREDEN
	var punt := func(n: int) -> Vector2: return M.proj(M.BEGIN + (n + 0.5) * da, M.R - M.BREED + 2.0, (n + 1.0) * M.RONDE / M.TREDEN + k * M.RONDE + STIJL - 3.0)
	var a: Vector2 = punt.call(i)
	var c: Vector2 = punt.call(j)
	var n := maxi(2, roundi(a.distance_to(c)) * 2)
	for q in n + 1:
		var f := float(q) / n
		var am := M.BEGIN + (lerpf(i, j, f) + 0.5) * da
		var s := M.proj(am, M.R - M.BREED + 2.0, (lerpf(i, j, f) + 1.0) * M.RONDE / M.TREDEN + k * M.RONDE + STIJL - 3.0 - 7.5 * sin(PI * f))
		var x := floori(s.x)
		var y := floori(s.y)
		d.zet(x, y - 1, R.TOUW, 0.0 if posmod(x + y, 3) else 1.2)
		d.zet(x, y, R.TOUW, 1.3 if posmod(x + y, 3) else 2.6)
		d.zet(x, y + 1, R.TOUW, 3.8)

static func trap(d: Doek, k: int) -> void:
	var rij: Array = range(0, 13)
	var da := 360.0 / M.TREDEN
	rij.sort_custom(func(a: int, c: int) -> bool: return absf(M.BEGIN + (a + 0.5) * da) < absf(M.BEGIN + (c + 0.5) * da))
	for i: int in rij: _tree(d, i, k)
	for i: int in rij: if i % 2 == 1 and i < 11: _leuning(d, i, i + 2, k)
	for i: int in rij: if i % 2 == 1: _stijl(d, i, k)

# ------------------------------------------------------------------ alles

static func muizengat(d: Doek, x0: int) -> void:
	var v := roundi(plint(x0))
	for y in range(v - 13, v):
		for x in range(x0 - 7, x0 + 8):
			var r := Vector2(x - x0, maxf(0.0, v - 6.5 - y)).length()
			if r < 4.6: d.kleur(x, y, Color("#FFCF7E") if r < 3.2 and y > v - 9 else Color("#C98B5A"))
			elif r < 6.4: d.zet(x, y, R.HOUT, 1.0 if x > x0 else 2.0)

static func teken(d: Doek) -> void:
	muren(d)
	if d.oy == 0:
		gat(d, M.RAAM, func(x: int, y: int) -> void: hemel(d, x, y))
		gat(d, M.DEUR, func(x: int, y: int) -> void: plein(d, x, y))
		vloer(d)
		muizengat(d, 104)
		deurblad(d)
		hoop(d, 184, 296, 13, 9, 3)
		hoop(d, 236, 306, 17, 12, 5)
	for k: int in [2, 1, 0]: trap(d, k)
