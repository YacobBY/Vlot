# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De slaapcoupe zelf, recht van voren: links twee bedden in een kast van mahonie, in het midden het raam met het klaptafeltje, rechts in de zijwand de deur naar de coupe hiernaast.
## Het licht komt van de lampen (warm) en van de maan (koel, op de vloer).
const Doek := preload("doek.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const CREME: Array = [Color("#FFF7E0"), Color("#F8E8CA"), Color("#EAD4B4"), Color("#D2B89E"), Color("#B3998B"), Color("#927B79"), Color("#736069"), Color("#584A58"), Color("#423848"), Color("#302939")]

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, mx: float, my: float, rx: float, ry: float) -> float: return _val(Vector2((x - mx) / rx, (y - my) / ry).length())

static func licht(x: int, y: int) -> float:
	var l := 1.75
	l -= 1.9 * _om(x, y, M.LAMP.x, 150, 78, 74)
	l -= 1.7 * _om(x, y, 30, 66, 72, 52)
	l -= 1.5 * _om(x, y, 30, 164, 72, 50)
	l -= 0.7 * _om(x, y, 150, 292, 140, 60)
	if y < 20: l += minf(1.6, (20.0 - y) / 46.0)
	if y > 312: l += (y - 312.0) / 48.0
	l += 0.5 * clampf((x - 226.0) / 44.0, 0.0, 1.0)
	return l

## Het licht op wat op de vloer staat: overal ongeveer gelijk.
static func stil(x: int, y: int) -> float: return minf(1.3, licht(x, y))

## Valt hier op de vloer de maan? 0 tot 1. De straal loopt van de vloer schuin omhoog door het raam.
static func maan(x: float, y: float) -> float:
	var s := (y - M.VP.y) / (M.VLOER - M.VP.y)
	if s < 1.0: return 0.0
	var u := M.VP.x + (x - M.VP.x) / s + (s - 1.0) * 34.0
	var rij := M.VLOER - (s - 1.0) * 196.0
	var r := Rect2(M.GLAS).grow(-1.0)
	if not Doek.in_blok(Vector2(u, rij), r.position.x, r.position.y, r.end.x, r.end.y, 8.0): return 0.0
	if absf(rij - 82.0) < 2.6: return 0.0
	return 1.0

static func nerf(langs: int, dwars: int, t: float, zaad: int) -> float:
	var r := Ruis.punt(floori((langs + Ruis.heel(dwars, 1, zaad) % 40) / 11.0), dwars, zaad)
	return t + (0.5 if r < 0.17 else (-0.35 if r > 0.9 else 0.0))

static func teken() -> Doek:
	var d := Doek.new(0, -M.BOVEN, 270, 360 + M.BOVEN)
	for y in range(-M.BOVEN, 360):
		for x in 270:
			var sz := (x + 0.5 - M.VP.x) / (M.HOEK - M.VP.x)
			var sv := (y + 0.5 - M.VP.y) / (M.VLOER - M.VP.y)
			var sp := (M.VP.y - y - 0.5) / (M.VP.y - M.PLAFOND)
			if maxf(sz, maxf(sv, sp)) <= 1.0: _wand(d, x, y)
			elif sz >= sv and sz >= sp: _zijwand(d, x, y, sz)
			elif sv > 1.0: _vloer(d, x, y, sv)
			else: _plafond(d, x, y, sp)
	_deur(d)
	_raam(d)
	_rek(d)
	_tafel(d)
	_kast(d)
	# hoeken: donkerder
	for y in range(M.PLAFOND, M.VLOER): for i in 4: d.tint(M.HOEK - 1 - i, y, 1.0 - i * 0.25)
	for x in range(M.KAST, 270):
		var voet := M.VLOER if x < M.HOEK else roundi(M.VP.y + (M.VLOER - M.VP.y) * (x + 0.5 - M.VP.x) / (M.HOEK - M.VP.x))
		for i in 4: d.tint(x, voet + i, 1.5 - i * 0.35)
	for x in range(0, M.KAST + 6): for i in 9: d.tint(x, M.KASTVOET + i, 1.9 - i * 0.22 - (0.0 if x < M.KAST else 0.7))
	return d

# ------------------------------------------------------------------ wand, plafond en vloer

static func _paneel(u: float, w: float, breed: float, hoog: float, t: float) -> float:       # u, w = plek in het paneel
	var rand := minf(minf(u, breed - u), minf(w, hoog - w))
	if rand < 0.0: return t
	if rand < 1.0: return t + (1.5 if u < 1.0 or w < 1.0 else -1.2)
	if rand >= 3.0 and rand < 4.0: return t - 1.5
	return t - 0.2

static func _wand(d: Doek, x: int, y: int) -> void:
	if y < M.PLAFOND + 5: d.zet(x, y, R.HOUT, [3.6, 1.6, 2.6, 3.8, 5.2][y - M.PLAFOND]); return
	if y < 152:
		var t := nerf(y, x, 3.0, 4)
		d.zet(x, y, R.HOUT, t)
	elif y < 157: d.zet(x, y, R.GOUD if y == 154 else R.HOUT, [1.8, 2.6, 2.4, 3.8, 5.2][y - 152])
	elif y < 205: d.zet(x, y, R.HOUT, nerf(y, x, _paneel(fposmod(x - 112.0, 38.0) - 3.0, y - 162.0, 32.0, 38.0, 3.2), 7))
	else: d.zet(x, y, R.HOUT, [1.8, 3.6, 4.2, 4.4, 4.4, 4.6, 5.0, 5.6, 6.4][y - 205])

static func _zijwand(d: Doek, x: int, y: int, s: float) -> void:
	var v := M.VP.y + (y + 0.5 - M.VP.y) / s                        # de rij op de achterwand
	var a := (1.0 - 1.0 / s) * 330.0                                # hoe ver naar voren
	if v < M.PLAFOND + 5: d.zet(x, y, R.HOUT, [3.0, 1.2, 2.2, 3.4, 4.8][clampi(int(v) - M.PLAFOND, 0, 4)]); return
	var t := 2.7
	if v > 205.0: t = 4.2 if v > 207.0 else 1.8
	elif v > 152.0 and v < 157.0: t = 2.0 if v < 153.5 else 4.0
	d.zet(x, y, R.GOUD if v >= 154.0 and v < 155.2 else R.HOUT, nerf(y, int(a / 3.0), t, 9))

static func _plafond(d: Doek, x: int, y: int, s: float) -> void:
	var u := (x + 0.5 - M.VP.x) / s
	var a := (1.0 - 1.0 / s) * 200.0
	var balk := fposmod(a, 42.0)
	if balk < 7.0: d.zet(x, y, R.HOUT, nerf(x, int(a), 1.8 if balk > 1.4 else 4.4, 3))
	elif absf(fposmod(u + 10.0, 20.0) - 10.0) * s < 0.8: d.zet(x, y, CREME, 3.2)
	else: d.zet(x, y, CREME, 1.5 + (0.9 if balk < 11.0 else 0.0) + (0.4 if fposmod(u + 10.0, 20.0) > 14.0 else 0.0))

static func _vloer(d: Doek, x: int, y: int, s: float) -> void:
	var u := (x + 0.5 - M.VP.x) / s
	var a := (1.0 - 1.0 / s) * 300.0
	# het kleed
	var ku := (u - 13.0) / 54.0                                      # -1 tot 1 over de breedte
	var ka := (s - 1.62) / 0.42                                      # -1 tot 1 naar voren
	if absf(ku) <= 1.0 and absf(ka) <= 1.0:
		var ru := (1.0 - absf(ku)) * 54.0
		var ra := (1.0 - absf(ka)) * 30.0
		var rand := minf(ru, ra)
		if rand < 1.2: d.zet(x, y, R.GOUD, 3.0)
		elif rand < 6.5:
			var langs := u if ra < ru else a * 0.9
			var ruit := absf(fposmod(langs, 9.0) - 4.5) + absf(rand - 3.8) * 1.3
			d.zet(x, y, R.OKER if ruit < 2.4 else R.WIJN, 2.4 if ruit < 2.4 else 4.0)
		elif rand < 7.6: d.zet(x, y, R.GOUD, 3.4)
		else:
			var m := Vector2(ku * 54.0, ka * 52.0)
			var ster := atan2(m.y, m.x)
			var r := m.length()
			var punt_ := 8.0 + 9.0 * absf(cos(ster * 4.0)) ** 3.0
			var t := 4.1 + (0.35 if posmod(int(floorf(u * 0.8)) + int(floorf(a * 0.8)), 2) == 0 else 0.0)
			if r < 5.0: d.zet(x, y, R.OKER, 2.6)
			elif r < punt_: d.zet(x, y, R.GOUD if fposmod(ster * 4.0 / PI, 1.0) < 0.5 else R.OKER, 2.6 if fposmod(ster * 4.0 / PI, 1.0) < 0.5 else 4.0)
			elif absf(r - 20.0) < 0.9: d.zet(x, y, R.GOUD, 3.2)
			else:
				var v := Vector2(fposmod(u + 2.0, 14.0) - 7.0, fposmod(a + 4.0, 13.0) - 6.5)
				if r > 22.0 and (absf(v.x) + absf(v.y) < 1.7): d.zet(x, y, R.GOUD, 3.0)
				else: d.zet(x, y, R.PETROL, t)
		return
	# smalle planken naar het raam toe
	var nr := floori(u / 9.0 + 40.0)
	var fu := fposmod(u / 9.0 + 40.0, 1.0) * 9.0 * s
	var langs2 := a + Ruis.heel(nr, 2, 5) % 60
	var t2 := 3.0 + 0.5 * (Ruis.heel(nr, floori(langs2 / 44.0), 6) % 3 - 1)
	if fu < 1.0: t2 += 1.6
	elif fu < 2.0: t2 -= 0.5
	elif fposmod(langs2, 44.0) < 1.0: t2 += 1.4
	elif Ruis.punt(floori(u * 1.4), floori(langs2 / 6.0), 8) < 0.12: t2 += 0.5
	d.zet(x, y, R.LICHTHOUT, t2)
	if absf(ku) < 1.05 and absf(ka) < 1.07: d.tint(x, y, 1.0)          # de schaduw van het kleed

# ------------------------------------------------------------------ het raam

static func _raam(d: Doek) -> void:
	var g := M.GLAS
	d.blok(g.position.x - 11, g.position.y - 11, g.end.x + 11, g.end.y + 10, R.HOUT, func(x: int, y: int) -> float: return nerf(x if y < 60 or y > 124 else y, y if y < 60 or y > 124 else x, 2.4, 12), {"rond": 14.0})
	d.blok(g.position.x - 6, g.position.y - 6, g.end.x + 6, g.end.y + 6, R.GOUD, 2.8, {"rond": 11.0, "lijn": 1.6})
	d.blok(g.position.x - 3, g.position.y - 3, g.end.x + 3, g.end.y + 3, R.HOUT, 6.0, {"rond": 9.0, "kant": 0.0, "lijn": 1.0})
	d.blok(g.position.x, g.position.y, g.end.x, g.end.y, R.BLAUW, 6.0, {"rond": 7.0, "kant": 0.0, "lijn": 0.0})
	var y0: int = g.position.y + 26                                   # de dwarslijst, met twee koperen grepen
	d.blok(g.position.x - 2, y0, g.end.x + 2, y0 + 4, R.GOUD, 3.0, {"lijn": 0.0})
	for x: int in [g.position.x + 16, g.end.x - 22]: d.blok(x, y0 - 2, x + 7, y0 + 2, R.GOUD, 1.8, {"rond": 1.0})
	# de vensterbank
	d.blok(114, 141, 224, 147, R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 1.6 if y < 144 else 3.4, 2), {})
	# de roede en de gordijnen
	d.st([[115, 39], [224, 39]], 2.6, R.GOUD, 2.6, {})
	for q: Array in [[115, 38], [224, 38]]: d.ov(q[0], q[1] + 1, 2.8, 2.8, R.GOUD, 2.2, {"bol": true})
	_gordijn(d, 113, 134, 40, 116, 152, -1)
	_gordijn(d, 206, 226, 40, 116, 152, 1)

## Een gordijn van (xa) tot (xb), met een koord op rij `knoop`. kant -1: bijeengebonden aan de linkerkant.
static func _gordijn(d: Doek, xa: float, xb: float, y0: int, knoop: int, y1: int, kant: int) -> void:
	var grens := func(y: float) -> Array:
		var t := clampf((y - y0) / (knoop - y0), 0.0, 1.0)
		var dicht := pow(t, 1.6)
		if y > knoop: dicht = 1.0 - 0.45 * sin(clampf((y - knoop) / (y1 - knoop), 0.0, 1.0) * PI * 0.62)
		var br := lerpf(xb - xa, 7.0, dicht)
		return [xa, xa + br] if kant < 0 else [xb - br, xb]
	d.vorm(Rect2(xa, y0, xb - xa, y1 - y0), func(q: Vector2) -> bool:
		var r: Array = grens.call(q.y)
		return q.x >= r[0] and q.x <= r[1] and q.y >= y0 and q.y <= y1 - 2.0 * absf(sin(q.x * 0.9)), R.PETROL, func(x: int, y: int) -> float:
			var r: Array = grens.call(y + 0.5)
			var u: float = (x + 0.5 - r[0]) / maxf(1.0, r[1] - r[0])
			return 3.6 - 1.5 * sin(u * PI * 5.0 + 0.6) + (1.0 if y < y0 + 4 else 0.0), {"kant": 0.7})
	var r2: Array = grens.call(float(knoop))
	d.blok(r2[0] - 1, knoop - 2, r2[1] + 1, knoop + 2, R.GOUD, 2.6, {"rond": 1.0})
	var kx: float = r2[1] if kant < 0 else r2[0]
	d.vh([[kx - 2, knoop + 2], [kx + 2, knoop + 2], [kx + 3, knoop + 11], [kx - 3, knoop + 11]], R.GOUD, func(x: int, _y: int) -> float: return 2.4 + (x % 2) * 1.2, {})

## Het bagagerek boven het raam: twee koperen beugels, drie stangen en een net.
static func _rek(d: Doek) -> void:
	# een vioolkist, half achter de stang
	d.blok(174, 12, 196, 23, R.LEER, 3.4, {"rond": 3.0})
	d.ov(194, 15.5, 8.0, 7.5, R.LEER, 3.0, {})
	d.ov(206, 15, 10.5, 9.5, R.LEER, 2.8, {})
	d.ov(200, 15.5, 6.0, 6.0, R.LEER, 2.9, {"kant": 0.0, "lijn": 0.0})
	d.slinger([[190, 6], [193, 2], [199, 2], [202, 6]], 1.8, R.HOUT, 3.6, {})
	for x: int in [182, 208]: d.blok(x, 12, x + 4, 16, R.GOUD, 1.8, {"rond": 1.0})
	for y in range(24, 32):
		for x in range(121, 219):
			if posmod(x + y, 5) == 0 or posmod(x - y, 5) == 0: d.zet(x, y, R.GOUD, 3.8)
	for y: int in [23, 32]: d.st([[118, y + 0.5], [222, y + 0.5]], 1.8, R.GOUD, 2.2, {})
	for x: int in [122, 218]:
		d.vh([[x - 2, 16], [x + 2, 16], [x + 2, 35], [x - 2, 38]], R.GOUD, 2.4, {})
		d.ov(x, 15.5, 2.6, 2.6, R.GOUD, 2.0, {"bol": true})

## Het klaptafeltje onder het raam, op een koperen beugel.
static func _tafel(d: Doek) -> void:
	var y := float(M.TAFEL)
	d.vh([[166, 178], [174, 178], [172, 198], [168, 198]], R.GOUD, 3.0, {})
	d.vh([[150, 176], [190, 176], [172, 194], [168, 194]], R.GOUD, func(x: int, yy: int) -> Variant: return 3.4 if absf(absf(x - 170.0) - (194 - yy) * 1.1) < 2.0 or yy < 178 else null, {"kant": 0.0, "lijn": 0.0})
	d.vh([[135, 160], [207, 160], [215, y], [132, y]], R.HOUT, func(x: int, yy: int) -> float: return nerf(x, yy, 1.5, 15), {})
	d.vak(132, int(y), 215, int(y) + 1, R.GOUD, 1.4)
	d.blok(132, y + 1, 215, y + 6, R.HOUT, func(x: int, yy: int) -> float: return nerf(x, yy, 3.0, 16), {})
	for i in 7: for x in range(138 - i, 214 + i / 2): d.tint(x, int(y) + 7 + i, 1.5 - i * 0.2)

# ------------------------------------------------------------------ de deur

## Waar een punt van de zijwand op het scherm ligt: s = hoe ver naar voren (1 = de hoek), v = de rij op de achterwand.
static func wandpunt(s: float, v: float) -> Array: return [M.VP.x + (M.HOEK - M.VP.x) * s, M.VP.y + (v - M.VP.y) * s]
const DEUR := [1.085, 1.395, 92.0, 212.0]       ## [s links, s rechts, bovenkant, onderkant]

static func _deur(d: Doek, kier := false) -> void:
	var q := DEUR
	d.vh([wandpunt(q[0] - 0.035, q[2] - 5), wandpunt(q[1] + 0.035, q[2] - 5), wandpunt(q[1] + 0.035, 214), wandpunt(q[0] - 0.035, 214)], R.HOUT, 1.7, {})
	# een bovenlicht: een laag ruitje waar de lamp van de gang doorheen schijnt
	d.vh([wandpunt(q[0] - 0.01, 72), wandpunt(q[1] + 0.01, 72), wandpunt(q[1] + 0.01, 85), wandpunt(q[0] - 0.01, 85)], R.GOUD, 3.0, {})
	d.vh([wandpunt(q[0] + 0.01, 74), wandpunt(q[1] - 0.01, 74), wandpunt(q[1] - 0.01, 83), wandpunt(q[0] + 0.01, 83)], R.OKER, 0.2, {"kant": 0.0})
	deurblad(d, q[0], q[1])

static func deurblad(d: Doek, sa: float, sb: float) -> void:
	var q := DEUR
	d.vh([wandpunt(sa, q[2]), wandpunt(sb, q[2]), wandpunt(sb, q[3]), wandpunt(sa, q[3])], R.HOUT, func(x: int, y: int) -> float: return nerf(y, x, 2.9, 21), {})
	var br := sb - sa
	for p: Array in [[106, 150], [158, 204]]:                                     # twee panelen
		d.vh([wandpunt(sa + br * 0.16, p[0]), wandpunt(sb - br * 0.14, p[0]), wandpunt(sb - br * 0.14, p[1]), wandpunt(sa + br * 0.16, p[1])], R.HOUT, func(x: int, y: int) -> float: return nerf(y, x, 3.9, 22), {"kant": -1.2, "lijn": 0.0})
	# een rond ruitje van melkglas
	var c := wandpunt(sa + br * 0.52, 128.0)
	d.ov(c[0], c[1], 9.0 * br / 0.31, 17.0, R.GOUD, 2.4, {})
	d.ov(c[0], c[1], 6.6 * br / 0.31, 14.0, R.OKER, func(x: int, y: int) -> float: return 0.6 + (0.9 if (x + y) % 7 < 2 else 0.0) + absf(y - c[1]) * 0.05, {"kant": 0.0})
	var g := wandpunt(sa + br * 0.09, 156.0)
	d.blok(g[0] - 1.6, g[1] - 7, g[0] + 1.8, g[1] + 7, R.GOUD, 2.4, {"rond": 1.0})
	d.ov(g[0] + 2.4, g[1] - 1, 2.6, 2.4, R.GOUD, 1.4, {"bol": true})

# ------------------------------------------------------------------ de bedden

static func in_bed(q: Vector2, r: Array, groei := 0.0) -> bool: return Doek.in_blok(q, r[0] - groei, r[1] - groei, r[2] + groei, r[3] + 40.0, 13.0 + groei) and q.y < r[3] + groei

static func _kast(d: Doek) -> void:
	# de zijkant van de kast, die je net ziet, en haar schaduw op de wand
	for y in range(M.PLAFOND - 4, M.KASTVOET):
		for i in 5: if y < M.VLOER: d.tint(M.KAST + 3 + i, y, 1.5 - i * 0.28)
		for i in 3: if y < M.KASTVOET - i * 6: d.zet(M.KAST + i, y, R.HOUT, 4.2)
	for y in range(-M.BOVEN, M.KASTVOET):
		for x in range(0, M.KAST):
			var t := nerf(y, x, 2.5, 31)
			if y < 4: t = 3.0 + (1.2 if posmod(y, 40) < 2 else 0.0)
			d.zet(x, y, R.HOUT, t)
	for y in range(4, 10): for x in range(0, M.KAST + 2): d.zet(x, y, R.GOUD if y == 6 else R.HOUT, [3.8, 1.2, 2.4, 2.4, 3.6, 5.2][y - 4])
	# een boog van lichter hout ingelegd boven het bovenste bed, met een leeg koperen plaatje
	d.slinger([[10, 30], [30, 22], [55, 19], [80, 22], [100, 30]], 1.6, R.LICHTHOUT, 1.8, {"lijn": 0.0, "kant": 0.0})
	d.blok(44, 22, 66, 31, R.GOUD, 2.0, {"rond": 2.0})
	for n in 2:
		var r: Array = [M.BED2, M.BED1][n]
		d.vorm(Rect2(r[0] - 4, r[1] - 4, r[2] - r[0] + 8, r[3] - r[1] + 8), func(q: Vector2) -> bool: return in_bed(q, r, 3.0), R.LICHTHOUT, 2.2, {})
		d.vorm(Rect2(r[0], r[1], r[2] - r[0], r[3] - r[1] + 4), func(q: Vector2) -> bool: return in_bed(q, r), R.HOUT, func(x: int, y: int) -> float: return _nis(x, y, r), {"kant": 0.0, "lijn": 1.0})
		for y in range(r[1], r[3] + 2): for x in range(r[0], r[2]):             # de dikte van de kast geeft schaduw
			if not in_bed(Vector2(x + 0.5, y + 0.5), r): continue
			if not in_bed(Vector2(x + 0.5, y - 5.5), r): d.tint(x, y, 1.3)
			elif not in_bed(Vector2(x + 0.5, y - 8.5), r): d.tint(x, y, 0.6)
			if x > r[2] - 7: d.tint(x, y, 0.9)
		for y in range(r[1] + 30, r[3]):                                     # tegen de achterkant: een rugkussen van fluweel met knopen
			for x in range(r[0], r[2]):
				if d.vol(x, y) and in_bed(Vector2(x + 0.5, y + 0.5), r):
					var a := posmod(x + y, 12)
					var c := posmod(x - y, 12)
					d.zet(x, y, R.PETROL, 3.6 + (1.1 if a == 0 or c == 0 else 0.0) - (0.9 if a in [1, 2] and c in [1, 2] else 0.0) + (-1.0 if y == r[1] + 30 else 0.0) + (0.9 if x > r[2] - 7 else 0.0))
		_bedlamp(d, r[0] + 20, r[1] + 12)
	# een rond raampje in het bovenste bed: sterren
	d.ov(68, 62, 13, 11, R.GOUD, 2.4, {})
	d.ov(68, 62, 10.5, 8.6, R.BLAUW, 6.4, {"kant": 0.0})
	for q: Array in [[62, 59], [70, 57], [74, 64], [66, 66], [64, 63]]: d.kleur(q[0], q[1], Color("#FFF6D8") if q[0] % 4 else Color("#A9B4DE"))
	# de bodem van het onderste bed: daar kijk je op
	for y in range(190, M.BED1[3]): for x in range(M.BED1[0], M.BED1[2]): d.zet(x, y, R.PAPIER, 2.6 + (1.0 if y < 192 else 0.0))
	# de bedplanken, met een koperen lijn
	for q: Array in [[112, 134], [204, 214]]:
		d.blok(0, q[0], M.KAST, q[1], R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 1.7 if y < q[0] + 3 else 2.7, 33), {})
		for x in range(0, M.KAST): d.zet(x, q[1] - 3, R.GOUD, 2.8)
	# onder het bed: twee laden en een donker gat
	for x0: int in [6, 74]:
		d.blok(x0, 217, x0 + 32, 230, R.HOUT, func(x: int, y: int) -> float: return nerf(x, y, 2.5, 34), {})
		d.ov(x0 + 16, 223, 3.4, 3.0, R.GOUD, 1.8, {})
		d.ov(x0 + 16, 223.6, 1.7, 1.3, R.HOUT, 4.6, {"kant": 0.0, "lijn": 0.0})
	var g := M.HOL
	d.vorm(Rect2(g.position.x - 2, g.position.y - 2, g.size.x + 4, g.size.y + 2), func(q: Vector2) -> bool: return Doek.in_blok(q, g.position.x - 2, g.position.y - 2, g.end.x + 2, g.end.y + 20, 9.0) and q.y < g.end.y, R.LICHTHOUT, 2.4, {})
	d.vorm(Rect2(g), func(q: Vector2) -> bool: return Doek.in_blok(q, g.position.x, g.position.y, g.end.x, g.end.y + 20, 8.0) and q.y < g.end.y, R.HOUT, 8.6, {"kant": 0.0})

static func _nis(x: int, y: int, r: Array) -> float:
	var t := nerf(y, x, 3.6, 41)
	if posmod(x - int(r[0]), 16) == 0: t += 1.0
	return t

## Een leeslampje van koper, als een schelp.
static func _bedlamp(d: Doek, x: int, y: int) -> void:
	d.ov(x, y + 1, 4.0, 3.0, R.GOUD, 3.0, {})
	d.vorm(Rect2(x - 6, y - 7, 12, 10), func(q: Vector2) -> bool: return q.y < y + 1.5 and Vector2((q.x - x) / 6.0, (q.y - y - 1.5) / 8.0).length() < 1.0, R.GOUD, func(xx: int, yy: int) -> float: return 1.2 + (1.1 if posmod(roundi(atan2(xx + 0.5 - x, y + 3.0 - yy) * 6.0), 2) == 0 else 0.0), {})
	for i in range(-4, 5): d.kleur(x + i, y + 2, Color("#FFF2C0"))
	for i in range(-2, 3): d.kleur(x + i, y + 3, Color("#FFE49A"))

## De maan op de vloer: koel licht, na het gewone licht.
static func maanlicht(img: Image) -> void:
	for y in range(M.VLOER, 360):
		for x in 270:
			var z := maan(x + 0.5, y + 0.5)
			if z <= 0.0: continue
			var c := img.get_pixel(x, y + M.BOVEN)
			var l := (c.r + c.g + c.b) / 3.0
			img.set_pixel(x, y + M.BOVEN, c.lerp(Color(0.52 + l * 0.52, 0.62 + l * 0.50, 0.86 + l * 0.30), 0.42))
