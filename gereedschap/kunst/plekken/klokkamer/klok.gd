# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De klok van Praatum: brons, groter dan een dier, met een barst waar een plaatje overheen geschroefd zit (daarom klinkt hij vals).
## En wat erbij hoort: de klepel, met en zonder sok, de tandwielen en de duif. Alle platen hebben hun hoek in beeldpixels.
const Art := preload("res://kern/art.gd")
const Doek := preload("res://plekken/torentrap/doek.gd")
const R := preload("res://plekken/torentrap/rijen.gd")
const Ruis := preload("res://kern/ruis.gd")
const Penseel := preload("res://tas/penseel.gd")
const M := preload("maten.gd")

const OKER: Array = [Color("#FFF0B4"), Color("#FDD986"), Color("#F0BC5C"), Color("#D99B48"), Color("#B87B42"), Color("#935F40"), Color("#70483E"), Color("#52363B"), Color("#3B2934"), Color("#291E2C")]
const BLAUW: Array = [Color("#DDECFB"), Color("#B4D3F4"), Color("#86B1E4"), Color("#628DCB"), Color("#4D70AB"), Color("#3F588A"), Color("#34446C"), Color("#2A3553"), Color("#21293F"), Color("#191F30")]
const NACHTBRONS: Array = [Color("#FBF6FF"), Color("#D3CCF0"), Color("#A49BCB"), Color("#8077A8"), Color("#665D8B"), Color("#514971"), Color("#3F385B"), Color("#302A47"), Color("#241F36"), Color("#1A1628")]
static var _nachtrij := {}

## Dezelfde rij kleuren in de nacht, zoals plekbouw.gd ze ook kleurt. Brons krijgt een eigen rij: daar glijdt de maan overheen.
static func nacht(rij: Array) -> Array:
	if rij == R.BRONS: return NACHTBRONS
	if not _nachtrij.has(rij): _nachtrij[rij] = rij.map(func(c: Color) -> Color: return Color(c.r * 0.50 + 0.04, c.g * 0.59 + 0.03, c.b * 0.86 + 0.09))
	return _nachtrij[rij]

const SCHUIN := 13.0                        ## zoveel graden zwaait hij naar elke kant

const PROFIEL := [[0.0, 14.0], [0.03, 27.0], [0.08, 35.0], [0.16, 40.0], [0.35, 43.0], [0.55, 46.5], [0.70, 51.0], [0.82, 57.0], [0.92, 64.0], [1.0, 69.0]]

static func straal(v: float) -> float:
	for i in PROFIEL.size() - 1:
		if v <= PROFIEL[i + 1][0]: return lerpf(PROFIEL[i][1], PROFIEL[i + 1][1], clampf((v - PROFIEL[i][0]) / (PROFIEL[i + 1][0] - PROFIEL[i][0]), 0.0, 1.0))
	return PROFIEL[-1][1]

## Waar op de klok is dit punt? (opzij -1 .. 1, omlaag 0 .. 1), of x = 9 als het ernaast is.
static func op_klok(p: Vector2, hoek: float) -> Vector2:
	var q := (p - M.SPIL).rotated(-deg_to_rad(hoek)) + M.SPIL
	var x := q.x - M.SPIL.x
	var hg: float = M.KLOK_RAND - M.KLOK_TOP
	var v := (q.y - M.KLOK_TOP) / hg
	for _i in 5:
		var r := straal(clampf(v, 0.0, 1.0))
		if absf(x) >= r: break
		v = (q.y - M.KLOK_TOP - r * 0.13 * sqrt(1.0 - x * x / (r * r))) / hg
	if v > 1.0 or v < -0.02: return Vector2(9, 0)
	var s := straal(clampf(v, 0.0, 1.0))
	return Vector2(x / s, v) if absf(x) < s else Vector2(9, 0)

static func raakt(p: Vector2, hoek: float) -> bool: return op_klok(p, hoek).x < 2.0

static func _toon(k: Vector2) -> float:
	var n := k.x
	var v := k.y
	var t := 2.9 - 2.5 * exp(-pow((n - 0.42) / 0.24, 2.0)) - 0.8 * exp(-pow((n + 0.58) / 0.13, 2.0))
	t += 1.5 * smoothstep(0.66, 1.0, -n) + 1.0 * smoothstep(0.84, 1.0, n)
	t += 0.5 * smoothstep(0.1, 0.0, v)
	for ring: float in [0.155, 0.19, 0.315, 0.63, 0.665, 0.90]:            # richels: boven licht, onder donker
		if absf(v - ring) < 0.007: t -= 1.1
		elif v > ring and v - ring < 0.021: t += 1.0
	if v > 0.90: t -= 0.5
	if v > 0.978: t += 1.3
	# een rand van golven en druppels tussen de twee bovenste richels
	var a := asin(clampf(n, -1.0, 1.0)) * 5.2
	var in_a := a - floorf(a)
	var hg := (v - 0.255) / 0.05
	if absf(hg) < 1.0:
		var golf := absf(hg - sin(in_a * TAU) * 0.55)
		if golf < 0.26: t -= 0.9
		elif golf < 0.52 and hg > sin(in_a * TAU) * 0.55: t += 0.7
	return t

static func _draai(x: int, y: int, hoek: float) -> Vector2:
	return (Vector2(x + 0.5, y + 0.5) - M.SPIL).rotated(-deg_to_rad(hoek)) + M.SPIL

static func _snij(img: Image) -> Art.Plaat:
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

## stand: -1 naar links, 0 stil, 1 naar rechts.
static func klok(stand: int, donker := false) -> Art.Plaat:
	var d := Doek.new()
	var HOUT: Array = nacht(R.HOUT) if donker else R.HOUT
	var IJZER: Array = nacht(R.IJZER) if donker else R.IJZER
	var BRONS: Array = NACHTBRONS if donker else R.BRONS
	var hoek := -SCHUIN * stand                                              # de klok hangt onder de spil: naar links is met de klok mee
	# de houten balk waar hij aan hangt, met ijzeren banden
	for y in range(20, 66):
		for x in range(80, 192):
			var q := _draai(x, y, hoek) - M.SPIL
			if absf(q.x) < 30.0 and q.y > -9.0 and q.y < 14.0:
				var t := 2.9 + (-1.2 if q.y < -7.0 else (2.6 if q.y > 12.0 else (0.7 if int(q.y + 30.0) % 6 == 0 else 0.0)))
				if absf(absf(q.x) - 19.0) < 3.6: d.zet(x, y, IJZER, 1.6 + (1.6 if absf(absf(q.x) - 19.0) > 2.7 else 0.0) - (1.2 if absf(q.y - 2.0) < 1.4 and absf(absf(q.x) - 19.0) < 1.4 else 0.0))
				else: d.zet(x, y, HOUT, t + (1.8 if q.x < -28.6 else 0.0))
			elif absf(absf(q.x) - 11.0) < 3.4 and q.y >= 13.0 and q.y < 23.0: d.zet(x, y, BRONS, 2.4 if q.x > 0.0 else 3.4)
			if q.length() < 4.6: d.zet(x, y, IJZER, 0.8 + q.length() * 0.5 - q.x * 0.2)
	for y in range(46, 200):
		for x in range(30, 241):
			var k := op_klok(Vector2(x + 0.5, y + 0.5), hoek)
			if k.x > 2.0: continue
			var t := _toon(k)
			if op_klok(Vector2(x - 0.5, y + 0.5), hoek).x > 2.0 or op_klok(Vector2(x + 0.5, y + 1.5), hoek).x > 2.0: t = maxf(t, 5.2)
			d.zet(x, y, BRONS, t)
			# wat groen uitgeslagen onder de richels, heel weinig
			# de barst, en het ijzeren plaatje met vier schroeven
			var w := _draai(x, y, hoek) - Vector2(155, 156)
			if absf(w.x - sin(w.y * 0.8) * 1.3) < 0.8 and w.y > -32.0 and w.y < 22.0: d.zet(x, y, BRONS, 6.4)
			if absf(w.x) < 10.0 and absf(w.y + 8.0) < 8.0:
				var rand := absf(w.x) > 8.8 or absf(w.y + 8.0) > 6.8
				var t2 := (1.6 - w.x * 0.05 + (w.y + 8.0) * 0.06) if not rand else (0.4 if w.y < -14.0 or w.x > 8.8 else 4.0)
				if Vector2(absf(w.x) - 6.0, absf(w.y + 8.0) - 4.0).length() < 1.5: t2 = 3.6 if Vector2(absf(w.x) - 6.0, absf(w.y + 8.0) - 4.0).length() < 0.8 else 0.2
				d.zet(x, y, IJZER, t2)
	return _snij(d.klaar(func(_x: int, _y: int) -> float: return 0.9 if not donker else 1.5))

# ------------------------------------------------------------------ de klepel

## Een slappe buis langs punten met een straal: [[x, y, r], ...]. Geeft (hoe ver erlangs, hoe ver opzij -1..1), of x < 0.
static func _buis(p: Vector2, punten: Array) -> Vector2:
	var beste := Vector2(-1, 0)
	var af := 1.0
	var tot := 0.0
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var c := Vector2(punten[i + 1][0], punten[i + 1][1])
		var lang := a.distance_to(c)
		var q := Geometry2D.get_closest_point_to_segment(p, a, c)
		var f := a.distance_to(q) / lang
		var r := lerpf(punten[i][2], punten[i + 1][2], f)
		if p.distance_to(q) / r < af:
			af = p.distance_to(q) / r
			beste = Vector2(tot + f * lang, af * signf((c - a).cross(p - a)) * -1.0)
		tot += lang
	return beste

static func klepel(stand: int, sok: bool, donker := false) -> Art.Plaat:
	var d := Doek.new()
	var hoek := -SCHUIN * 1.05 * stand
	var o: Array = nacht(OKER) if donker else OKER
	var bl: Array = nacht(BLAUW) if donker else BLAUW
	var wol := [[135, 158, 7.4], [135, 180, 8.4], [135, 190, 10.6], [135, 199, 12.6], [135.5, 207, 10.6], [139, 216, 9.0], [148, 222, 8.2], [158, 224, 6.6]]
	if not sok:
		var ijz: Array = nacht(R.IJZER) if donker else R.IJZER
		var c := Vector2(135, 199)
		var deel := func(x: int, y: int) -> int:                                # 1 de staaf, 2 de bol, 3 het staartje
			var q := _draai(x, y, hoek)
			if q.distance_to(c) < 11.4: return 2
			if absf(q.x - 135.0) < 3.4 and q.y > 120.0 and q.y < 190.0: return 1
			return 3 if absf(q.x - 135.0) < 3.0 and q.y > 190.0 and q.y < 217.0 else 0
		for y in range(112, 226):
			for x in range(70, 200):
				var wat: int = deel.call(x, y)
				if wat == 0: continue
				var q := _draai(x, y, hoek)
				var t := 2.6 - (q.x - 135.0) * 0.5
				if wat == 2: t = 0.4 + ((q - c) - Vector2(4.0, -4.2)).length() * 0.30
				if deel.call(x - 1, y) != wat or deel.call(x, y + 1) != wat: t += 1.9
				d.zet(x, y, ijz, t + 0.8)
		return _snij(d.klaar(func(_x: int, _y: int) -> float: return 0.8))
	for y in range(112, 246):
		for x in range(60, 214):
			var q := _draai(x, y, hoek)
			var b := _buis(q, wol)
			if b.x < 0.0: continue
			var rand := _buis(_draai(x - 1, y, hoek), wol).x < 0.0 or _buis(_draai(x, y + 1, hoek), wol).x < 0.0
			var n := -b.y                                                        # 1 = rechts
			var t := 2.0 - 1.5 * exp(-pow((n - 0.35) / 0.45, 2.0)) + 1.0 * smoothstep(0.55, 1.0, -n)
			var rij: Array = o if int(b.x / 6.5) % 2 == 0 else bl
			if b.x > 79.0: rij = bl                                             # de teen
			if Vector2(q.x - 133.0, q.y - 212.0).length() < 6.0: rij = bl                    # de hiel
			if (int(q.x + 200.0) + int(b.x)) % 3 == 0: t += 0.35                  # gebreid
			d.zet(x, y, rij, t + (2.2 if rand else 0.0))
			if b.x > 23.0 and b.x < 25.4: d.zet(x, y, nacht(R.TOUW) if donker else R.TOUW, 0.4 if int(q.x) % 3 else 2.6)      # een touwtje erom, anders zakt hij af
	return _snij(d.klaar(func(_x: int, _y: int) -> float: return 0.8))

# ------------------------------------------------------------------ de tandwielen

const WIELEN := [[Vector2(38, 224), 26.0, 18, 1.0, 0.0], [Vector2(66, 192), 15.5, 11, -1.0, 0.35], [Vector2(47, 169), 11.0, 8, 1.0, 0.1], [Vector2(71, 245), 11.5, 8, -1.0, 0.6]]

## Vier tandwielen die in elkaar grijpen. 4 beeldjes, samen precies een tand.
static func raderen(k: int, donker := false) -> Art.Plaat:
	var d := Doek.new()
	for w: Array in [WIELEN[2], WIELEN[3], WIELEN[1], WIELEN[0]]:
		_rad(d, w[0], w[1], w[2], float(w[3]) * k / 4.0 + float(w[4]), NACHTBRONS if donker else R.BRONS)
	return _snij(d.klaar(func(_x: int, _y: int) -> float: return 1.0 if not donker else 1.7))

static func _rad(d: Doek, c: Vector2, r: float, n: int, fase: float, brons: Array) -> void:
	var binnen := func(x: int, y: int) -> bool:
		var q := Vector2(x + 0.5, y + 0.5) - c
		var tand := cos((q.angle() / TAU * n - fase) * TAU)
		return q.length() < r + (2.6 if tand > 0.0 else 0.0)
	d.vorm(Rect2i(int(c.x - r) - 4, int(c.y - r) - 4, int(r * 2) + 9, int(r * 2) + 9), brons, binnen, func(x: int, y: int) -> float:
		var q := Vector2(x + 0.5, y + 0.5) - c
		var l := q.length()
		var zon := q.normalized().dot(Vector2(0.75, -0.66))
		if l > r - 4.0: return 1.3 - zon * 1.3
		if l > r - 5.2: return 3.6 + zon
		if l < r * 0.17: return 4.6
		if l < r * 0.32: return 0.9 - zon * 1.0
		if l < r * 0.40: return 3.8
		var a := fposmod(q.angle() / TAU * n - fase, 1.0) - 0.5                  # evenveel gaatjes als tanden, dan loopt het rond
		var g := Vector2(a * TAU * l / n, l - r * 0.62).length()
		if g < minf(r * 0.085, 2.0): return 4.8
		return 2.3 + zon * 0.5, 2.6)

# ------------------------------------------------------------------ de duif

## Een duif op het muurtje. 0 zit, 1 kijkt om, 2 slaat haar vleugels uit.
static func duif(k: int) -> Art.Plaat:
	var t := Penseel.new(40, 34)
	var g := [Color("#E6E1EC"), Color("#CBC5D8"), Color("#ADA6C0"), Color("#8E87A5"), Color("#716A89")]
	var d := [Color("#B4ACC8"), Color("#958DAE"), Color("#776F92"), Color("#5E5778"), Color("#494360")]
	var nek := [Color("#BFE0CC"), Color("#93C2B2"), Color("#6F9F9C"), Color("#5A7F89"), Color("#4B6475")]
	for x: float in [18.0, 22.0]: t.st([[x, 27], [x, 32]], 1.4, [Palet_.ROZE[3]], {"toon": 0, "lijn": false})
	t.vh([[3, 25], [14, 20], [15, 26], [5, 29]], d, {"toon": 2})
	t.ov(18, 22, 9.4, 6.6, g, {"bol": true, "hoek": -14})
	if k < 2: t.ov(14.6, 21.4, 8.0, 4.4, d, {"bol": true, "hoek": 14})
	else:
		t.vh([[12, 20], [4, 2], [13, 6], [20, 19]], d, {"toon": 1})
		t.vh([[18, 20], [30, 3], [33, 12], [24, 21]], g, {"toon": 1})
	var s := 1.0 if k != 1 else -1.0
	t.st([[24, 19], [25, 12]], 5.6, nek, {"toon": 1})
	t.ov(25.4, 10, 4.0, 3.8, g, {"bol": true})
	t.vh([[25.4 + 3.4 * s, 9], [25.4 + 7.4 * s, 11], [25.4 + 3.2 * s, 12]], [Palet_.GEEL[2], Palet_.GEEL[3], Palet_.GEEL[4]], {"toon": 1})
	t.stip([[25 + int(1.0 * s), 9], [25 + int(1.0 * s), 10]], Color("#4A3F47"))
	return Art.Plaat.new(t.klaar(), 190, 176)

const Palet_ := preload("res://kern/palet.gd")
