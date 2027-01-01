# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De schuur van de tram: een wand van staande planken met kieren waar de maan doorheen komt, spanten, een vloer van keien met rails erin,
## links een werkbank, rechts een ladder. `o` = zoveel rijen boven rij 0 (voor boven.png).
const Doek := preload("res://plekken/torentrap/doek.gd")
const Toren := preload("res://plekken/torentrap/toren.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("maten.gd")
const R := preload("rijen.gd")

static func schaal(y: float) -> float: return (y - M.OOG.y) / (M.VLOER - M.OOG.y)

static func plint(x: float) -> float:
	var s := 1.0
	if x < M.LINKS: s = (x - M.OOG.x) / (M.LINKS - M.OOG.x)
	elif x >= M.RECHTS: s = (x - M.OOG.x) / (M.RECHTS - M.OOG.x)
	return M.OOG.y + (M.VLOER - M.OOG.y) * s

## De lantaarn hangt rechts boven; verder is het nacht.
static func licht(x: float, y: float) -> float:
	var af := Vector2(x - M.LAMP.x, (y - M.LAMP.y) * 0.86).length()
	var t := 6.5 - 4.6 * pow(clampf(1.0 - af / 250.0, 0.0, 1.0), 1.15)
	if y >= plint(x):
		var p := Vector2((x - 158.0) / 120.0, (y - 312.0) / 46.0).length()
		t -= 1.9 * clampf(1.2 - p, 0.0, 1.0)
	if y < 40.0: t += (40.0 - y) / 40.0 * 0.6
	if y < 0.0: t += minf(1.4, -y / 70.0)
	return t

static func _plank(d: Doek, x: int, y: int, o: int, u: float, v: float, extra: float, zaad: int) -> void:
	var nr := floori(u / 12.0)
	var a := u - nr * 12.0
	var t := 0.2 + extra + 0.55 * (Ruis.heel(nr, 3, zaad) % 4 - 1.5)
	if a < 1.0: t += 2.6
	elif a < 2.0: t -= 0.5
	elif Ruis.punt(floori(a * 1.3) + nr * 9, floori(v / 13.0), zaad + 2) < 0.12: t += 0.8
	elif Ruis.punt(nr, floori(v / 46.0), zaad + 4) < 0.28:                   # een kwast
		var q := Vector2(a - 6.5, (fposmod(v, 46.0) - 20.0) * 0.6).length()
		if q < 1.2: t += 2.4
		elif q < 2.3: t += 1.0
	d.zet(x, y + o, R.HOUT, t)

## De achterwand heeft een puntgevel; daarboven zie je het dak van onderen.
static func gevel(x: float) -> float: return -34.0 + absf(x - 135.0) * 0.72

static func wanden(d: Doek, o: int) -> void:
	for y in range(-o, d.h - o):
		for x in d.b:
			if y >= plint(x): _vloer(d, x, y, o)
			elif x < M.LINKS or x >= M.RECHTS:
				var s := (x + 0.5 - 135.0) / ((M.LINKS if x < M.LINKS else M.RECHTS) - 135.0)
				var v := M.OOG.y + (y - M.OOG.y) / s
				if v < gevel(M.LINKS): _dak(d, x, y, o)
				else: _plank(d, x, y, o, (s - 1.0) * 420.0 + (0.0 if x < 135 else 300.0), v, 0.9 if x < 135 else 1.5, 9)
			elif y < gevel(x): _dak(d, x, y, o)
			else: _plank(d, x, y, o, float(x) + 300.0, float(y), 0.0, 5)
	# kieren waar de maan doorheen schijnt
	for q: Array in [[36, 62, 150], [240, 120, 214], [12, 70, 170], [72, 4, 40], [180, -2, 38], [258, 130, 250], [132, -26, 30]]:
		for y in range(q[1], q[2]):
			if y + o < 0 or y + o >= d.h or y >= plint(q[0]): continue
			if Ruis.punt(y / 3, q[0], 4) < 0.16: continue
			d.kleur(q[0], y + o, R.MAANLICHT if Ruis.punt(y / 9, q[0], 7) > 0.35 else Color("#7683BC"))

static func _dak(d: Doek, x: int, y: int, o: int) -> void:
	var s := (y + 0.5 - M.OOG.y) / (gevel(clampf(x, M.LINKS, M.RECHTS)) - M.OOG.y)
	var rij := floori(s * 15.0)
	var t := 1.9 + 0.5 * (Ruis.heel(rij, 1 if x < 135 else 2, 6) % 3 - 1)
	if fposmod(s * 15.0, 1.0) < 0.16: t += 1.8
	d.zet(x, y + o, R.HOUT, t)

static func _vloer(d: Doek, x: int, y: int, o: int) -> void:
	var s := schaal(y + 0.5)
	var u := M.OOG.x + (x + 0.5 - M.OOG.x) / s
	var diep := (1.0 - 1.0 / s) * 250.0
	var af := absf(u - 135.0)
	var t: float
	if absf(af - M.SPOOR) < 1.9:                                          # de rails: een gleuf en een blinkende kop
		var q := (af - M.SPOOR) * (1.0 if u > 135.0 else -1.0)
		return d.zet(x, y + o, R.IJZER, 2.8 if absf(af - M.SPOOR) > 1.3 else (-2.6 if q > 0.0 else -1.2))
	var rij := floori(diep / 9.0)
	var a := u + (7.0 if rij & 1 else 0.0) + 280.0
	var k := floori(a / 14.0)
	t = 0.4 + 0.5 * (Ruis.heel(k, rij, 7) % 3 - 1)
	if fposmod(diep, 9.0) < 1.5 / s * 1.3 or (a - k * 14.0) * s < 1.1: t = 2.2
	elif fposmod(diep, 9.0) > 7.6: t -= 0.5
	elif Ruis.vlek(u, diep, 9.0, 9) > 0.76: t += 0.8
	if af < M.SPOOR and Ruis.vlek(u, diep, 16.0, 12) > 0.62: t += 0.9      # oude olievlekken tussen de rails
	d.zet(x, y + o, R.KEI, t)

static func balk(d: Doek, a: Vector2, c: Vector2, dik: float, toon: float, o: int) -> void:
	d.streep(a + Vector2(0, o), c + Vector2(0, o), dik, R.HOUT, toon, 2.4)

static func spanten(d: Doek, o: int) -> void:
	# een spant ver weg en een dichtbij: een trekbalk, een stijl en twee schoren
	balk(d, Vector2(135, -30), Vector2(135, 34), 7.0, 1.6, o)
	for k: float in [-1.0, 1.0]: balk(d, Vector2(135 + k * 62, 32), Vector2(135 + k * 4, -20), 6.0, 1.7, o)
	for x in d.b:
		for i in 16:
			if 27 + i + o < 0 or 27 + i + o >= d.h: continue
			d.zet(x, 27 + i + o, R.HOUT, Toren.nerf(x, 27 + i, [-0.5, 0.3, 0.9, 1.1, 1.1, 1.2, 1.2, 1.3, 1.3, 1.3, 1.4, 1.4, 1.6, 2.0, 2.8, 4.6][i], 6))
		for i in 9: if 43 + i + o < d.h: d.tint(x, 43 + i + o, 1.4 - i * 0.15)
	for x0: int in [21, 239]:                                   # twee zware stijlen tegen de wand
		for y in range(43, 264):
			if y + o >= d.h: break
			for i in 11: d.zet(x0 + i, y + o, R.HOUT, Toren.nerf(y, x0 + i, [4.4, 2.3, 1.6, 1.3, 1.2, 1.1, 1.0, 0.8, 0.5, 0.1, -0.3][i], 7))
		for i in 11: if 264 + o < d.h: d.zet(x0 + i, 263 + o, R.HOUT, 4.4)
	for k: float in [-1.0, 1.0]: balk(d, Vector2(135 + k * 106, 78), Vector2(135 + k * 74, 42), 6.0, 1.5, o)

static func teken() -> Doek:
	var d := Doek.new()
	wanden(d, 0)
	for x in d.b:
		var p := roundi(plint(x))
		for i in 4: d.tint(x, p + i, [2.0, 1.3, 0.8, 0.3][i])
	for y in 262:
		for i in 5:
			d.tint(M.LINKS + i, y, [0.9, 0.6, 0.4, 0.2, 0.1][i])
			d.tint(M.RECHTS - 1 - i, y, [1.2, 0.8, 0.5, 0.3, 0.1][i])
	spanten(d, 0)
	return d

static func boven(hoog: int) -> Doek:
	var d := Doek.new(270, hoog)
	wanden(d, hoog)
	balk(d, Vector2(135, -30), Vector2(135, 40), 7.0, 1.6, hoog)
	for k: float in [-1.0, 1.0]:
		balk(d, Vector2(135 + k * 62, 32), Vector2(135 + k * 4, -20), 6.0, 1.7, hoog)
		for s: float in [1.0, 1.32, 1.9]:                              # de sparren van het dak, steeds dichterbij
			balk(d, M.OOG + (Vector2(135, -34) - M.OOG) * s, M.OOG + (Vector2(135 + k * 150, gevel(135 + 150)) - M.OOG) * s, 6.0 * s, 1.2, hoog)
	return d
