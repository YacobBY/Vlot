# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat los is op de dorpskermis: de acht kegels, de kegel die Punt is, de bal, de tafel en de wafel, de slinger met lampjes, de draaimolen, het bord en de luchtballon.
## Alles komt als plaat terug met zijn hoek op de pixel van het beeld (dx, dy zijn beeldpixels; plek.gd trekt er het voetpunt af).
## Wat 's avonds brandt heeft precies de kleuren Palet.LICHT, LICHT_D of VUUR: die blijven dan helder.
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Hal := preload("res://plekken/torenhal/spul.gd")
const R := preload("res://plekken/zomerstoep/rijen.gd")
const M := preload("maten.gd")

static func _nul(_x: int, _y: int) -> float: return 0.0
static func af(d: Doek, omlijnen := true, hoe := 0.58) -> Art.Plaat:
	var img := d.klaar(_nul)
	return Hal.snij(Hal.rand(img, hoe) if omlijnen else img, d.oy)
static func vlak(d: Doek, p: Array, rij: Array, toon, lijn := 1.8) -> void: Hal._vlak(d, p, rij, toon, lijn)

# ------------------------------------------------------------------ kegels

## Halve breedte van een kegel op hoogte f (0 = de voet, 1 = de kruin).
static func _vorm(f: float) -> float:
	if f < 0.0 or f > 1.0: return -1.0
	if f < 0.34: return lerpf(4.6, 7.2, sin(f / 0.34 * PI * 0.5))
	if f < 0.66: return lerpf(7.2, 2.9, smoothstep(0.34, 0.66, f))
	if f < 0.72: return 2.9
	var q := (f - 0.86) / 0.145
	return maxf(2.9 if f < 0.80 else 0.0, 4.7 * sqrt(maxf(0.0, 1.0 - q * q)))

const LANG := 35.0

## Een kegel met zijn voet op `v`, gedraaid over `a` (0 = rechtop, PI / 2 = hij ligt naar rechts).
static func _kegel(d: Doek, v: Vector2, a: float, nr := 0) -> void:
	for y in range(floori(v.y - 40), ceili(v.y + 12)):
		for x in range(floori(v.x - 12), ceili(v.x + 42)):
			var q := (Vector2(x + 0.5, y + 0.5) - v).rotated(-a)
			var f := -q.y / LANG
			var half := _vorm(f)
			if half < 0.0 or absf(q.x) > half: continue
			var u := q.x / half
			if cos(a) < 0.3: u = -(q.x / half) * 1.0
			var t := 1.5 - u * 1.1 + (1.0 if u < -0.62 else 0.0) + (1.0 if f < 0.05 else 0.0)
			var band := f > 0.58 and f < 0.64 or f > 0.69 and f < 0.75
			d.zet(x, y, R.ROOD if band else R.WIT, t + (0.8 if band else 0.0))

## De rij van acht. `om`: zoveel zijn er al omgevallen, van links af; de laatste daarvan valt nog, tegen de volgende aan.
static func kegels(om: int) -> Art.Plaat:
	var d := Doek.new()
	for i in 8:                                                  # wat ligt, ligt achter wat staat
		if i >= om: continue
		var v := Vector2(M.KEGEL + i * M.TUSSEN, M.STA)
		if i == om - 1 and om < 8: _kegel(d, v + Vector2(1, 0), 0.62)
		else: _kegel(d, v + Vector2(3, [-3.0, 2.0, -5.0, 1.0, -2.0, 3.0, -4.0, 0.0][i] - 1.0), 1.36 + [0.0, 0.14, 0.05, 0.2, -0.05, 0.1, 0.16, 0.0][i])
	for i in range(om, 8): _kegel(d, Vector2(M.KEGEL + i * M.TUSSEN, M.STA), 0.0)
	return af(d)

## Alle acht wiebelen ze: 0 naar links, 1 naar rechts.
static func wiebel(k: int) -> Art.Plaat:
	var d := Doek.new()
	for i in 8: _kegel(d, Vector2(M.KEGEL + i * M.TUSSEN, M.STA), (0.13 if (i + k) % 2 else -0.13))
	return af(d)

## De negende kegel is Punt, glad en wit met een rode streep, en zijn sjaal om: 0 hij kijkt naar de bal, 1 hij schrikt, 2 hij lacht.
static func kegelpunt(k: int) -> Art.Plaat:
	var d := Doek.new()
	var v := Vector2(M.KEGEL + 8 * M.TUSSEN + 5, M.STA + 1)
	const HOOG := 44.0
	var half := func(f: float) -> float:
		if f < 0.0 or f > 1.0: return -1.0
		if f < 0.30: return lerpf(7.0, 9.6, sin(f / 0.30 * PI * 0.5))
		if f < 0.52: return lerpf(9.6, 6.6, smoothstep(0.30, 0.52, f))
		var q := (f - 0.76) / 0.245
		return maxf(6.6 if f < 0.62 else 0.0, 11.0 * sqrt(maxf(0.0, 1.0 - q * q)))
	# stekels om zijn kop en langs zijn rug
	for i in 17:
		var a := lerpf(-2.45, 2.45, i / 16.0)
		var c := v + Vector2(0, -HOOG * 0.76)
		var r := Vector2(sin(a), -cos(a))
		vlak(d, [c + r * 8.0 + r.orthogonal() * 3.0, c + r * 8.0 - r.orthogonal() * 3.0, c + r * (14.6 + (1.6 if i % 2 else 0.0) + (2.0 if k == 1 else 0.0))], R.STEKEL, 1.0 + (i % 2) * 0.8 - sin(a) * 0.5, 1.0)
	const HUID := [Color("#FFF6E4"), Color("#FCE9D1"), Color("#F3DFC6"), Color("#E6CDB4"), Color("#D0B5A4"), Color("#B3978F")]
	for y in range(int(v.y - HOOG) - 1, int(v.y) + 2):
		for x in range(int(v.x) - 13, int(v.x) + 14):
			var f := (v.y - y - 0.5) / HOOG
			var h: float = half.call(f)
			if h < 0.0 or absf(x + 0.5 - v.x) > h: continue
			var u := (x + 0.5 - v.x) / h
			var t := 1.2 - u * 0.8 + (1.2 if u < -0.72 else 0.0) + (1.0 if f < 0.04 else 0.0)
			d.zet(x, y, HUID if f > 0.50 else R.WIT, t)                # van onderen is hij net zo glad en wit als de andere acht
			if f > 0.10 and f < 0.15 or f > 0.19 and f < 0.24: d.zet(x, y, R.ROOD, t + 0.8)
			if f > 0.88 - 0.05 * absf(fposmod((x - v.x) / 4.6, 1.0) * 2.0 - 1.0) - 0.04 * absf(u): d.zet(x, y, R.STEKEL, 2.2 - u * 0.6)
	for s: float in [-1.0, 1.0]:
		var o := v + Vector2(s * 9.6, -HOOG * 0.90)
		d.ovaal(o.x, o.y, 3.6, 3.4, R.STEKEL, 1.6 if s > 0 else 2.2, 1.4)
		d.ovaal(o.x, o.y + 0.4, 1.9, 1.8, [Color("#F4B9AE"), Color("#E29E95")], 0.0, 0.6)
	var m := v + Vector2(-1.0 if k != 2 else 0.0, -HOOG * 0.772)
	var donker := [Color("#4F3D37")]
	for s: float in [-1.0, 1.0]:
		var o := m + Vector2(s * 4.8, -0.6)
		if k == 0:
			var l := Vector2i(floori(o.x) - 2, floori(o.y) - 3)              # een rond oog van vijf bij zes, met twee glimmertjes
			for j in 6: for i in 5: if not (j in [0, 5] and i in [0, 4]): d.zet(l.x + i, l.y + j, donker, 0.0)
			for q: Vector2i in [Vector2i(2, 1), Vector2i(3, 1), Vector2i(3, 2), Vector2i(1, 4)]: d.zet(l.x + q.x, l.y + q.y, R.WIT, 0.0)
		elif k == 1:
			d.ovaal(o.x, o.y, 3.6, 4.0, R.WIT, 0.0, 1.2)
			d.ovaal(o.x - 0.8, o.y + 0.2, 1.5, 1.8, donker, 0.0, 0.0)
		else:
			d.streep(o + Vector2(-2.4, 1.0), o + Vector2(0, -1.6), 1.6, donker, 0.0, 0.0)
			d.streep(o + Vector2(0, -1.6), o + Vector2(2.4, 1.0), 1.6, donker, 0.0, 0.0)
		d.ovaal(m.x + s * 7.6, m.y + 3.4, 1.9, 1.3, [Color("#F2A9A6")], 0.0, 0.0)
	d.ovaal(m.x, m.y + 2.2, 2.2, 1.7, [Color("#8A6A5E"), Color("#6E5148"), Color("#56403A")], 1.0, 0.6)
	if k == 0: for p: Vector2i in [Vector2i(-2, 5), Vector2i(-1, 6), Vector2i(0, 6), Vector2i(1, 5)]: d.zet(roundi(m.x) + p.x, roundi(m.y) + p.y, [Color("#7B5B52")], 0.0)
	else: d.ovaal(m.x, m.y + 5.9, 2.3 if k == 1 else 3.0, 2.4 if k == 1 else 1.7, [Color("#74303C")], 0.0, 0.0)
	for y in range(int(v.y - HOOG * 0.55), int(v.y - HOOG * 0.38)):       # zijn sjaal, om het smalste stuk
		for x in range(int(v.x) - 11, int(v.x) + 11):
			var h: float = float(half.call((v.y - y - 0.5) / HOOG)) + 1.6
			if absf(x + 0.5 - v.x) > h: continue
			d.zet(x, y, R.ORANJE if posmod(floori((x + y * 0.8) / 3.2), 2) else R.SJAALWIT, 1.8 - (x - v.x) / h * 0.9 + (1.2 if y >= int(v.y - HOOG * 0.38) - 1 else 0.0))
	for j in 10: for i in 6: d.zet(int(v.x) + 2 + i, int(v.y - HOOG * 0.40) + j, R.ORANJE if j / 2 % 2 else R.SJAALWIT, 1.6 + (1.2 if i < 1 else 0.0) - (0.8 if i > 4 else 0.0))
	return af(d)

## De bal rolt: een houten bal met een rode band. 3 beeldjes.
static func bal(k: int) -> Art.Plaat:
	var d := Doek.new()
	const S := 13.5
	var c := M.BAL
	for y in range(int(c.y - S) - 1, int(c.y + S) + 2):
		for x in range(int(c.x - S) - 1, int(c.x + S) + 2):
			var q := Vector2(x + 0.5 - c.x, y + 0.5 - c.y) / S
			if q.length() > 1.0: continue
			var z := sqrt(maxf(0.0, 1.0 - q.length_squared()))
			var w := Vector3(q.x, q.y, z).rotated(Vector3(0, 0, 1), -k * TAU / 6.0).rotated(Vector3(0, 1, 0), 0.5)
			var t := 2.4 - q.x * 1.3 + q.y * 1.5 + (1.0 if q.length() > 0.86 and q.x < 0.3 else 0.0)
			var rij: Array = R.BLAUW
			if absf(w.y) < 0.20: rij = R.WIT
			for g: Vector3 in [Vector3(0.25, -0.62, 0.74), Vector3(-0.12, -0.72, 0.68), Vector3(0.10, -0.46, 0.88)]: if w.distance_to(g) < 0.15: t += 2.6
			d.zet(x, y, rij, t)
	d.ovaal(c.x + 4.6, c.y - 6.0, 2.4, 1.8, R.WIT, 0.0, 0.0)
	return af(d)

# ------------------------------------------------------------------ tafel en wafel

static func _blad(u: float, w: float, hoog: float) -> Vector2:          ## een punt op het blad: u -1 tot 1, w 0 (achter) tot 1 (voor)
	return M.TAFEL + Vector2(u * lerpf(36.0, 44.0, w), -hoog - 17.0 * (1.0 - w))

static func _poot(d: Doek, x: float, y0: float, y1: float, rij: Array, dik := 5.0) -> void:
	for y in range(roundi(y0), roundi(y1)): for i in int(dik): d.zet(roundi(x - dik / 2.0) + i, y, rij, [3.6, 2.4, 1.8, 1.4, 1.0, 0.8][i] + (1.0 if y < y0 + 4 else 0.0))

## Het kleedje: rood geblokt, met een punt die over de rand hangt. Het ligt op de tafel, en op de wafel precies zo.
static func _kleed(d: Doek, hoog: float) -> void:
	var p := PackedVector2Array([_blad(-0.52, 0.10, hoog), _blad(0.52, 0.10, hoog), _blad(0.56, 1.0, hoog), _blad(0.56, 1.0, hoog) + Vector2(1, 9), M.TAFEL + Vector2(0, -hoog + 17), _blad(-0.56, 1.0, hoog) + Vector2(-1, 9), _blad(-0.56, 1.0, hoog)])
	var voor := M.TAFEL.y - hoog
	d.vorm(Rect2i(0, int(voor) - 24, 130, 50), R.WIT, func(x: int, y: int) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), p), func(x: int, y: int) -> float: return 0.6 + (1.2 if y >= voor else 0.0), 1.8)
	for y in range(int(voor) - 17, int(voor) + 17):
		for x in range(int(M.TAFEL.x) - 30, int(M.TAFEL.x) + 30):
			if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), p): continue
			var w := 1.0 - (voor - y) / 17.0
			var u := (x + 0.5 - M.TAFEL.x) / (lerpf(36.0, 44.0, minf(w, 1.0)) / 40.0)
			var a := posmod(floori(u / 5.0 + 40.0), 2)
			var b := posmod(floori((y - voor) / (4.0 if y < voor else 4.6) + 40.0), 2)
			if a + b > 0: d.zet(x, y, R.ROOD, ([2.6, 1.0, 3.2][a + b]) * 1.0 + (1.0 if y >= voor else 0.0) + (0.9 if not Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 1.5), p) else 0.0))

static func tafel(_k := 0) -> Art.Plaat:
	var d := Doek.new()
	const HOOG := 33.0
	for s: float in [-1.0, 1.0]: _poot(d, M.TAFEL.x + s * 30.0, M.TAFEL.y - HOOG, M.TAFEL.y - 7.0, R.HOUT, 4.0)
	for s: float in [-1.0, 1.0]: _poot(d, M.TAFEL.x + s * 38.0, M.TAFEL.y - HOOG, M.TAFEL.y, R.HOUT, 6.0)
	vlak(d, [_blad(-1.0, 1.0, HOOG), _blad(1.0, 1.0, HOOG), _blad(0.98, 1.0, HOOG) + Vector2(0, 6), _blad(-0.98, 1.0, HOOG) + Vector2(0, 6)], R.HOUT, 2.6, 1.6)
	vlak(d, [_blad(-1.0, 0.0, HOOG), _blad(1.0, 0.0, HOOG), _blad(1.03, 1.0, HOOG), _blad(-1.03, 1.0, HOOG)], R.HOUT, func(x: int, y: int) -> float: return 0.9 + (0.9 if posmod(int(M.TAFEL.y - HOOG) - y, 6) == 0 else 0.0) + (0.5 if Ruis.punt(x / 9, y, 4) > 0.75 else 0.0), 1.6)
	_kleed(d, HOOG)
	return af(d)

## Een wafel op vier poten, met het kleedje van de tafel erop, en poedersuiker.
static func wafel(_k := 0) -> Art.Plaat:
	var d := Doek.new()
	const HOOG := 33.0
	const DEEG: Array = [Color("#FFF0B8"), Color("#FBD98A"), Color("#F0BE68"), Color("#DD9F51"), Color("#C18144"), Color("#9F663E"), Color("#7C4F3B"), Color("#5E3E36")]
	for s: float in [-1.0, 1.0]: _poot(d, M.TAFEL.x + s * 30.0, M.TAFEL.y - HOOG, M.TAFEL.y - 7.0, DEEG, 5.0)
	for s: float in [-1.0, 1.0]: _poot(d, M.TAFEL.x + s * 37.0, M.TAFEL.y - HOOG, M.TAFEL.y, DEEG, 6.0)
	for i in 9:                                                      # de zijkant, met bolle randjes
		var q := _blad(-0.9 + i * 0.225, 1.0, HOOG)
		d.ovaal(q.x, q.y + 2.0, 6.2, 6.4, DEEG, func(x: int, y: int) -> float: return 3.2 + (y - q.y) * 0.16 - (x - q.x) * 0.06, 1.4)
	for s: float in [-1.0, 1.0]: for i in 4:
		var q := _blad(s, i / 3.0, HOOG)
		d.ovaal(q.x, q.y + 0.5, 4.4, 4.4, DEEG, 2.2 if s > 0.0 else 3.2, 1.4)
	for i in 8:
		var q := _blad(-0.88 + i * 0.25, 0.0, HOOG)
		d.ovaal(q.x, q.y, 5.0, 3.0, DEEG, 1.6, 1.0)
	var voor := M.TAFEL.y - HOOG
	for y in range(int(voor) - 17, int(voor) + 1):
		for x in range(int(M.TAFEL.x) - 46, int(M.TAFEL.x) + 46):
			var w := 1.0 - (voor - y - 0.5) / 17.0
			var breed := lerpf(36.0, 44.0, clampf(w, 0.0, 1.0))
			var u := (x + 0.5 - M.TAFEL.x) / breed
			if absf(u) > 1.0 or w < 0.0 or w > 1.0: continue
			var a := fposmod(u * 4.0 + 8.0, 1.0)                       # acht bij drie kuiltjes
			var b := fposmod(w * 3.0, 1.0)
			var t := 1.0 if a < 0.26 or b < 0.28 else 3.0
			if t > 2.0 and (b < 0.48 or a < 0.40): t = 4.2              # de schaduw in het kuiltje
			elif t > 2.0 and a > 0.86: t = 2.2
			d.zet(x, y, DEEG, t)
			if t < 1.5 and Ruis.vlek(x, y * 1.6, 7.0, 5) > 0.50 and Ruis.punt(x, y, 6) > 0.25: d.zet(x, y, R.WIT, 0.6)
	_kleed(d, HOOG)
	return af(d)

## Het kopje op het kleedje. 0 het staat, 1 het zakt (een wafel is zacht), 2 alleen het oor en de rand steken er nog uit.
static func kopje(k: int) -> Art.Plaat:
	var d := Doek.new()
	var g := _blad(0.0, 0.52, 33.0) + Vector2(0, [0.0, 0.0, 0.0][k])
	var hoog: int = [11, 7, 3][k]
	if k > 0: d.ovaal(g.x, g.y, 10.0, 3.6, R.ROOD, 4.0, 1.0)                              # het kuiltje in het kleed
	else: d.ovaal(g.x, g.y, 9.0, 3.0, R.WIT, 1.6, 1.4)                                     # een schoteltje
	d.ovaal(g.x + 7.0, g.y - hoog + 3.5, 3.4, 3.2, R.WIT, 2.0, 1.2)
	d.ovaal(g.x + 7.0, g.y - hoog + 3.5, 1.4, 1.4, R.ROOD, 3.0, 0.0)
	for y in range(int(g.y) - hoog, int(g.y) + 1):
		var half := 6.4 if y < g.y - 2 else 5.4
		for x in range(int(g.x - half), int(g.x + half) + 1): d.zet(x, y, R.BLAUW if y in [int(g.y) - hoog + 4, int(g.y) - hoog + 5] else R.WIT, 1.0 - (x - g.x) * 0.16 + 0.8)
	d.ovaal(g.x + 0.5, g.y - hoog, 6.6, 2.2, R.WIT, 0.6, 1.0)
	d.ovaal(g.x + 0.5, g.y - hoog, 4.8, 1.3, R.HOUT, 4.0, 0.0)
	return af(d)

## Wat Vos opeet, met een hap eruit: een houten tafeltje (0), of een wafel (1). Hij staat er rechts van; daar is de hap.
static func hap(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := Vector2(113, 322)
	if k == 0:
		for s: float in [-1.0, 1.0]: _poot(d, c.x + s * 11.0, c.y - 2.0, c.y + 11.0, R.HOUT, 4.0)
		vlak(d, [c + Vector2(-17, -1), c + Vector2(17, -1), c + Vector2(17, 4), c + Vector2(-17, 4)], R.HOUT, 3.0, 1.4)
		vlak(d, [c + Vector2(-14, -11), c + Vector2(14, -11), c + Vector2(18, 0), c + Vector2(-18, 0)], R.HOUT, func(x: int, y: int) -> float: return 1.0 + (1.0 if posmod(y - int(c.y), 4) == 0 else 0.0) + (0.6 if Ruis.punt(x / 7, y, 4) > 0.75 else 0.0), 1.4)
	else:
		for y in range(int(c.y) - 15, int(c.y) + 12): for x in range(int(c.x) - 17, int(c.x) + 18):
			var q := Vector2(absf(x + 0.5 - c.x) - 12.5, absf(y + 0.5 - c.y + 2.0) - 9.0)
			if Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() > 4.2: continue
			var gat := posmod(x - int(c.x) + 40, 6) > 1 and posmod(y - int(c.y) + 40, 6) > 1
			d.zet(x, y, R.GOUD, (4.0 if gat else 2.0) + (1.0 if x < c.x - 13.0 or y > c.y + 8.0 else 0.0))
			if not gat and Ruis.vlek(x, y, 6.0, 5) > 0.55: d.zet(x, y, R.WIT, 0.0)
	# de hap: vier tanden breed, met een licht randje vers hout (of zacht deeg)
	var hapjes: Array = [[9.0, -13.5, 3.9], [15.4, -10.0, 4.0], [17.4, -2.6, 4.0], [20.0, 4.2, 3.9]] if k == 0 else [[6.4, -18.6, 4.2], [13.0, -15.0, 4.2], [17.2, -8.4, 4.2], [20.2, -1.2, 4.2]]
	for y in range(int(c.y) - 26, int(c.y) + 14): for x in range(int(c.x), int(c.x) + 28):
		var af_ := 99.0
		for q: Array in hapjes: af_ = minf(af_, Vector2(x + 0.5 - c.x - q[0], y + 0.5 - c.y - q[1]).length() - q[2])
		var hoek := x + 0.5 - c.x > (15.5 if k == 0 else 13.5) and y + 0.5 - c.y < (-7.0 if k == 0 else -11.0)        # wat buiten de hap overblijft is ook weg
		if af_ < 0.0 or hoek: d._rij[y * d.b + x] = Doek.LEEG
		elif af_ < 1.3 and d._rij[y * d.b + x] != Doek.LEEG: d.zet(x, y, R.HOUT if k == 0 else R.GEEL, 0.0)
	for q: Array in [[24, 4], [27, 9], [20, 11], [30, 6]]: for a in 2: d.zet(int(c.x) + q[0] + a, int(c.y) + q[1], R.HOUT if k == 0 else R.GOUD, 2.0 + a)      # kruimels
	return af(d)

# ------------------------------------------------------------------ de slinger

const LAMPJE := [[Color("#E58A7C"), Color("#C4685F")], [Color("#E9C27A"), Color("#C69A58")], [Color("#8FC7B0"), Color("#6BA08F")], [Color("#8DB6DC"), Color("#688FB8")], [Color("#D79BB6"), Color("#B3768F")]]

## Lampjes aan een draad, van paal naar paal. 0 uit, 1 aan.
static func slinger(k: int) -> Art.Plaat:
	var img := Image.create_empty(270, 170, false, Image.FORMAT_RGBA8)
	for x in range(int(M.PAAL_L.x), int(M.PAAL_R.x) + 1):
		var y := roundi(M.slinger_y(x + 0.5))
		img.set_pixel(x, y, Color("#5E5570"))
		if x % 2: img.set_pixel(x, y + 1, Color("#7A7088"))
	for i in 17:
		var x := 20 + i * 14
		var y := roundi(M.slinger_y(x + 0.5)) + 2
		var kl: Array = LAMPJE[i % 5]
		for q: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: img.set_pixel(x + q.x, y + q.y, Color("#5E5570"))
		if k == 1:                                                    # een zachte gloed eromheen
			for gy in range(-7, 12): for gx in range(-8, 10):
				var r := Vector2(gx - 0.5, gy - 5.0).length()
				if r < 8.4 and x + gx >= 0 and x + gx < 270 and y + gy >= 0 and img.get_pixel(x + gx, y + gy).a == 0.0 and (r < 5.6 or (gx + gy) % 2 == 0): img.set_pixel(x + gx, y + gy, Color(Palet.LICHT_D, 0.34 if r < 5.6 else 0.26))
		for gy in range(2, 9): for gx in range(-3, 5):
			var r := Vector2((gx - 0.5) / 3.1, (gy - 5.0) / 3.7).length()
			if r > 1.0: continue
			var c: Color = kl[1 if gx < -1 or gy > 6 else 0]
			if k == 1: c = Palet.LICHT if r < 0.62 else (Palet.LICHT_D if i % 2 else Palet.VUUR)
			elif gx == 1 and gy == 3: c = Color("#FFF6EA")
			img.set_pixel(x + gx, y + gy, c)
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

# ------------------------------------------------------------------ de draaimolen, ver weg

const PAARD := ["........gw...", "g......gwww..", "gg....gwwkww.", ".gwwwwwwwwww.", "g.wwrrrwww...", "..wwrrrww....", "..wwwwwww....", ".ww.....ww...", ".w.......w...", "ww......ww..."]

## Zes paarden onder een gestreept dak. 4 beeldjes: in vier stappen draait hij precies een paard verder.
static func draaimolen(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := M.MOLEN
	const B := 33.0
	var draai := k / 4.0 * TAU / 6.0
	d.ovaal(c.x, c.y - 3.0, B - 1.0, 6.4, R.ROZE, 2.6, 1.4)                                # de vloer
	d.ovaal(c.x, c.y - 5.5, B - 1.0, 6.2, R.HOUT, 1.2, 1.0)
	for x in range(int(c.x) - 7, int(c.x) + 8): for y in range(int(c.y) - 46, int(c.y) - 5): d.zet(x, y, R.WIT if posmod(floori((asin(clampf((x + 0.5 - c.x) / 7.5, -1.0, 1.0)) + draai) / TAU * 12.0 + 24.0), 2) else R.BLAUW, 1.6 - (x - c.x) * 0.12)
	var lijst: Array = []
	for i in 6: lijst.append(i * TAU / 6.0 + draai)
	lijst.sort_custom(func(a: float, b: float) -> bool: return cos(a) < cos(b))
	for a: float in lijst:                                                               # achter de zuil langs, en ervoor
		var x := c.x + sin(a) * (B - 8.0)
		var y := c.y - 9.0 + cos(a) * 4.0
		var op := 3.0 * sin(a * 3.0)
		d.streep(Vector2(x, c.y - 46.0), Vector2(x, y + 2.0), 1.6, R.GOUD, 2.0, 0.0)
		var om := cos(a) < 0.0
		for j in PAARD.size():
			for i in PAARD[j].length():
				var l: String = PAARD[j][PAARD[j].length() - 1 - i if om else i]
				if l == ".": continue
				d.zet(roundi(x) - 6 + i, roundi(y - 14.0 + op) + j, R.WIT if l == "w" else (R.ROOD if l == "r" else (R.GOUD if l == "g" else R.IJZER)), (1.0 if not om else 2.6) if l == "w" else (3.0 if l != "k" else 5.0))
	for y in range(int(c.y) - 74, int(c.y) - 42):                                          # het dak: een kegel met banen die meedraaien
		var f := (y - (c.y - 74.0)) / 25.0
		var half := minf(1.0, f) * B + 1.5
		for x in range(int(c.x - half), int(c.x + half) + 1):
			var u := clampf((x + 0.5 - c.x) / half, -1.0, 1.0)
			var nr := floori((asin(u) + draai) / TAU * 12.0 + 24.0)
			if y >= c.y - 49.0:
				var in_ := fposmod((asin(u) + draai) / TAU * 12.0, 1.0) - 0.5
				if y - (c.y - 49.0) > 6.5 * sqrt(maxf(0.0, 1.0 - 4.0 * in_ * in_)): continue
			d.zet(x, y, R.ROOD if posmod(nr, 2) else R.WIT, (1.6 if posmod(nr, 2) else 0.8) - u * 1.0 + (1.0 if y >= c.y - 49.0 else 0.0))
	for i in 9:                                                                          # lampjes langs de rand
		var u := (i - 4) / 4.4
		d.kleur(roundi(c.x + u * B), int(c.y) - 50, Palet.LICHT if (i + k) % 2 else Palet.LICHT_D)
		d.kleur(roundi(c.x + u * B) + 1, int(c.y) - 50, Palet.LICHT if (i + k) % 2 else Palet.LICHT_D)
	# een slak kruipt tegen de draairichting in over de vloer: hij komt dus nergens
	var slak := ["....nnnn..k.k", "...nroorn.s.s", "..nrorrorns.s", "..nrorrorsss.", ".nnrroornsss.", "ssssssssssss."]
	for j in slak.size(): for i in slak[j].length():
		var l: String = slak[j][i]
		if l != ".": d.kleur(roundi(c.x) + 3 + i + (1 if k == 2 and l in ["k", "s"] and j < 3 else 0), int(c.y) - 9 + j, {"n": Color("#8A6650"), "r": Color("#DB8A5E"), "o": Color("#FBC97F"), "s": Color("#F8E4BD"), "k": Color("#4A3F47")}[l])
	d.streep(Vector2(c.x, c.y - 74.0), Vector2(c.x, c.y - 82.0), 1.8, R.IJZER, 2.0, 0.0)
	var w: float = [0.0, 1.0, 0.0, -1.0][k]
	vlak(d, [Vector2(c.x + 1, c.y - 82.0), Vector2(c.x + 11, c.y - 79.0 + w), Vector2(c.x + 1, c.y - 76.0)], R.GOUD, 2.0, 1.2)
	return af(d, true, 0.66)

# ------------------------------------------------------------------ bord en ballon

## Een groot licht bord op twee palen, met een lampje erboven. Het is leeg: het spel schrijft erop.
static func bord(_k := 0) -> Art.Plaat:
	var d := Doek.new()
	var b := M.BORD
	for x: int in [b.position.x + 5, b.end.x - 11]: for y in range(b.end.y, 234): for i in 6: d.zet(x + i, y, R.HOUT, [4.0, 2.8, 2.2, 1.8, 1.4, 1.2][i] + (1.2 if y < b.end.y + 7 else 0.0))
	d.vorm(b.grow(5), R.HOUT, func(x: int, y: int) -> bool: return b.grow(5).has_point(Vector2i(x, y)), func(x: int, y: int) -> float: return 1.9 + (0.6 if Ruis.punt(x / 7, y, 3) > 0.75 else 0.0), 2.0)
	for y in range(b.position.y, b.end.y): for x in range(b.position.x, b.end.x): d.zet(x, y, R.WIT, 2.4 if y < b.position.y + 2 or x < b.position.x + 2 else (1.0 if Ruis.vlek(x, y, 22.0, 4) < 0.66 else 1.3))
	for q: Vector2i in [Vector2i(-3, -3), Vector2i(b.size.x + 1, -3), Vector2i(-3, b.size.y + 1), Vector2i(b.size.x + 1, b.size.y + 1)]: for i in 2: for j in 2: d.zet(b.position.x + q.x + i, b.position.y + q.y + j, R.GOUD, 1.0 + j * 1.6)
	for s: float in [-1.0, 0.0, 1.0]:                                             # drie ronde bollen op de rand, als versiering
		var c := Vector2(b.get_center().x + s * 34.0, b.position.y - 7.0)
		d.ovaal(c.x, c.y, 4.6 if s != 0.0 else 6.4, 4.4 if s != 0.0 else 6.0, [R.ROOD, R.GOUD, R.MINT][int(s) + 1], 2.2, 1.8)
	return af(d)

## Een luchtballon, hoog en ver. 2 beeldjes: het vlammetje.
static func ballon(k: int) -> Art.Plaat:
	var d := Doek.new()
	var c := Vector2(206, 42)
	for y in range(int(c.y) - 19, int(c.y) + 24):
		var f := (y - c.y) / 17.0
		var half := 16.0 * sqrt(maxf(0.0, 1.0 - f * f)) if f < 0.25 else lerpf(15.5, 4.0, clampf((f - 0.25) / 1.0, 0.0, 1.0))
		if f > 1.25: continue
		for x in range(int(c.x - half), int(c.x + half) + 1):
			var u := clampf((x + 0.5 - c.x) / maxf(half, 1.0), -1.0, 1.0)
			var nr := posmod(floori((asin(u) / PI + 0.5) * 7.0), 3)
			d.zet(x, y, [R.ROOD, R.GOUD, R.BLAUW][nr], 1.6 - u * 1.2 + maxf(0.0, f) * 0.9)
	for s: float in [-3.0, 3.0]: d.streep(Vector2(c.x + s * 1.1, c.y + 20), Vector2(c.x + s, c.y + 28), 1.0, R.HOUT, 4.0, 0.0)
	d.blok(int(c.x) - 4, int(c.y) + 27, int(c.x) + 5, int(c.y) + 33, R.HOUT, func(x: int, y: int) -> float: return 2.0 + float((x + y) % 2) + (0.8 if x < c.x - 1 else 0.0))
	for j in 3 + k * 2: d.kleur(int(c.x), int(c.y) + 26 - j, Palet.VUUR if j < 2 else Palet.LICHT)
	return af(d, true, 0.68)
