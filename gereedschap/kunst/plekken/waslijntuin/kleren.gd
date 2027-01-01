# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er aan de lijn hangt, recht van voren: het reusachtige vest (rood gebreid, met een knoop: kern/dieren/beest@vest.gd trekt het later aan), de vent die een vest hoort te zijn,
## een bevroren sok, en de knijpers. Voetpunt van elke plaat: het punt op de lijn waar hij hangt.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Spul := preload("res://plekken/torenhal/spul.gd")
const R := preload("res://plekken/torenhal/rijen.gd")
const M := preload("maten.gd")

const WOL: Array = [Color("#F7A38E"), Color("#EC8271"), Color("#DF6A5B"), Color("#CF5148"), Color("#BC4440"), Color("#A4383B"), Color("#873038"), Color("#6A2A36"), Color("#502533"), Color("#3E202E")]
const BOORD: Array = [Color("#D9675C"), Color("#C4504B"), Color("#B04143"), Color("#9A373E"), Color("#842F3A"), Color("#6E2A36"), Color("#582633"), Color("#46222F")]
const STOF: Array = [Color("#FFF6E2"), Color("#FCE9CC"), Color("#F4D8B6"), Color("#E6C2A0"), Color("#CFA68C"), Color("#AF877A"), Color("#8D6A69"), Color("#6B5159")]
const BROEK: Array = [Color("#AFC6E6"), Color("#93AED6"), Color("#7C98C5"), Color("#6783B2"), Color("#556E9B"), Color("#465A82"), Color("#394868"), Color("#2F3A54")]
const SNOR: Array = [Color("#C48A5E"), Color("#A97049"), Color("#8D5A3E"), Color("#724737"), Color("#5A3833"), Color("#462D2E")]
const X := Color("#3F3340")
const B := 190
const H := 170
const C := Vector2(95, 62)                 ## hier ligt het voetpunt op het doek

static func _af(d: Doek) -> Art.Plaat:
	var q := Spul.snij(Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.56))
	return Art.Plaat.new(q.img, q.dx - int(C.x), q.dy - int(C.y))

static func _in(p: PackedVector2Array, x: float, y: float) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x, y), p)

## Een stuk gebreid goed: `punten` om C heen, `zwaai` waait de onderkant opzij. rij en toon; `plooi` maakt zachte banen licht en donker; steken zijn kleine v'tjes.
static func _brei(d: Doek, punten: Array, rij: Array, toon: float, op := {}) -> void:
	var z: float = op.get("zwaai", 0.0)
	var p := PackedVector2Array()
	for q: Array in punten: p.append(C + Vector2(q[0] + _waai(q[1], z), q[1]))
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p: r = r.expand(q)
	d.vorm(Rect2i(r.grow(1.0)), rij, func(x: int, y: int) -> bool: return _in(p, x + 0.5, y + 0.5), func(x: int, y: int) -> float:
		var q := Vector2(x + 0.5, y + 0.5) - C
		var u := q.x - _waai(q.y, z)
		var t := toon
		if op.get("rib", false): return t + (1.1 if posmod(floori(u), 3) == 0 else 0.0)
		var steek := posmod(floori(u), 4)
		if (steek in [0, 3]) and posmod(y, 3) == 0 or (steek in [1, 2]) and posmod(y, 3) == 1: t += 0.55
		if op.has("baan") and posmod(floori(u / 8.0 + 100.0), 2) == 0: t -= 0.8
		t += 0.8 * sin(u * 0.17 + q.y * 0.02 + 0.7) * op.get("plooi", 1.0)
		for k: float in [-1.0, 1.0]:                          # waar de knijper hem vasthoudt trekt hij plooien
			if op.has("knijp"):
				var w := Vector2(u - k * M.KNIJP, q.y)
				if w.length() < 26.0 and w.y > 0.0 and absf(fposmod(w.angle() * 3.2, 1.0) - 0.5) < 0.16: t += 1.0 * (1.0 - w.length() / 26.0)
		return t, op.get("lijn", 2.2))

static func _waai(y: float, z: float) -> float: return z * pow(maxf(0.0, y) / 80.0, 1.3)

static func _draad(d: Doek, a: Vector2, naar: Array, rij: Array, toon: float) -> void:
	var w := a
	for q: Array in naar:
		d.streep(w, a + Vector2(q[0], q[1]), 1.3, rij, toon, 0.0)
		w = a + Vector2(q[0], q[1])

static func _knoop(d: Doek, q: Vector2, r: float) -> void:
	d.ovaal(q.x, q.y, r, r, STOF, 1.4, 2.4)
	if r > 5.0: d.ovaal(q.x, q.y, 3.9, 3.9, STOF, 2.0, 0.0)
	for i: Vector2 in [Vector2(-1.6, -1.6), Vector2(1.4, -1.6), Vector2(-1.6, 1.4), Vector2(1.4, 1.4)]: d.zet(floori(q.x + i.x), floori(q.y + i.y), STOF, 5.5)

# ------------------------------------------------------------------ het vest

## Zo groot dat er een huis in past. 0 tot 3: hij schommelt.
static func vest(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var z: float = [0.0, 3.0, 0.0, -3.0][k]
	var d := Doek.new(B, H)
	# de binnenkant van de rug, in de hals
	_brei(d, [[-15, -2], [15, -2], [12, 14], [0, 26], [-12, 14]], BOORD, 4.2, {"plooi": 0.4, "zwaai": z})
	for s: float in [-1.0, 1.0]:                               # de mouwen hangen opzij
		_brei(d, [[s * 27, -1], [s * 38, 4], [s * 47, 18], [s * 59, 46], [s * 57.5, 53], [s * 46, 57], [s * 40, 52], [s * 33, 30]], WOL, 3.6 if s < 0.0 else 2.9, {"plooi": 0.5, "zwaai": z * 1.5})
		_brei(d, [[s * 59.5, 46], [s * 61, 55], [s * 47.5, 62], [s * 42.5, 54]], BOORD, 2.4 if s < 0.0 else 1.8, {"rib": true, "zwaai": z * 1.5})
	for s: float in [-1.0, 1.0]:                               # de twee panden
		_brei(d, [[0, 27], [s * 13, -2], [s * 29, -2], [s * 35, 6], [s * 36, 26], [s * 39, 52], [s * 42, 78], [0, 82]], WOL, 3.2 if s < 0.0 else 2.6, {"baan": true, "knijp": true, "zwaai": z})
	_brei(d, [[-42.5, 76], [0, 80], [42.5, 76], [43.5, 86], [0, 91], [-43.5, 86]], BOORD, 1.9, {"rib": true, "zwaai": z})
	for s: float in [-1.0, 1.0]:                               # de boord langs de hals
		_brei(d, [[s * 10, -2], [s * 15.5, -2], [s * 3.0, 29], [0, 32], [0, 24]], BOORD, 1.9, {"plooi": 0.0, "zwaai": z})
	_brei(d, [[-3, 27], [3.4, 27], [3.6, 90], [-3, 90]], BOORD, 1.7, {"plooi": 0.0, "zwaai": z})
	# twee grote knopen (daar zaten zijn ogen), en onderaan het draadje van een derde
	_draad(d, C + Vector2(0.5 + _waai(72.0, z), 72.0), [[2, 2], [1, 5], [3, 7]], STOF, 1.0)
	for y: float in [39.0, 57.0]: _knoop(d, C + Vector2(0.4 + _waai(y, z), y), 6.2)
	return _af(d)

# ------------------------------------------------------------------ de vent

## Een platte man van stof, en hij is het er niet mee eens. 0 handen in de zij; 1 hij praat; 2 hij schudt zijn vuist; 3 praat en schudt; 4 is 0, met zijn benen de andere kant op; 5 en 6: hij heeft het koud, en rilt; 7: over de lijn geslagen, ondersteboven.
static func vent(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var d := Doek.new(B, H)
	if k == 7:                                                    # de lijn draait hem helemaal om: dezelfde man, op zijn kop
		var q := vent({"beeld": 1})
		var om_: Image = q.img.duplicate()
		om_.flip_y()
		return Art.Plaat.new(om_, q.dx, -q.dy - om_.get_height() + 2)
	var z: float = [0.0, 1.0, -1.5, 1.5, 1.6, 0.0, 0.0][k]
	if k == 4: k = 0
	var koud := k >= 5
	# zijn benen bungelen: ze zijn plat, met een naad langs de rand, en zijn schoenen wijzen omlaag
	for s: float in [-1.0, 1.0]:
		var w: float = z * (2.0 if s > 0.0 else 1.4)
		_lap(d, [[s * 9 + w, 71], [s * 20 + w, 70], [s * 23 + w * 1.6, 79], [s * 20 + w * 2.0, 90], [s * 15 + w * 2.2, 93], [s * 10 + w * 2.0, 88]], SNOR, 1.2 if s > 0.0 else 1.9, z)
		_lap(d, [[s * 1.0, 50], [s * 23, 49], [s * 22 + w * 0.5, 62], [s * 21.5 + w, 73], [s * 7 + w, 74.5], [s * 4 + w * 0.5, 62]], BROEK, 2.4 if s > 0.0 else 3.2, z)
	# armen: links in zijn zij, rechts ook, of met een vuist omhoog
	var armen := [[[-28, 6], [-47, 24], [-50, 30], [-29, 46], [-25, 37], [-36, 29], [-25, 20]], [[28, 6], [47, 24], [50, 30], [29, 46], [25, 37], [36, 29], [25, 20]]]
	if koud:                                                      # zijn armen om zich heen
		armen = [[[-28, 6], [-36, 18], [-30, 32], [6, 36], [8, 27], [-20, 23], [-22, 18]], [[28, 6], [36, 20], [30, 40], [-8, 44], [-10, 35], [20, 31], [23, 20]]]
	elif k >= 2: armen[1] = [[26, 4], [40, 10], [47, 4], [45, -22], [56, -24], [60, 6], [47, 24], [27, 20]]
	if not koud: for i in 2: _brei(d, armen[i], WOL, 3.8 if i == 0 else 3.0, {"plooi": 0.4})
	for i in 2:
		if koud: break
		var h := Vector2(-28, 41) if i == 0 else (Vector2(28, 41) if k < 2 else Vector2(51, -29))
		if i == 1 and k >= 2:
			d.ovaal(C.x + h.x, C.y + h.y, 9.0, 8.0, STOF, func(x: int, y: int) -> float: return 1.6 + (y - C.y - h.y) * 0.10, 2.0)
			for j in 3: d.streep(C + h + Vector2(-4.5 + j * 4.0, -4.5), C + h + Vector2(-5.0 + j * 4.0, 1.5), 1.2, STOF, 4.0, 0.0)
			d.ovaal(C.x + h.x - 5.0, C.y + h.y + 4.0, 4.0, 3.0, STOF, 1.2, 2.0)
		else: d.ovaal(C.x + h.x, C.y + h.y, 5.6, 5.0, STOF, 1.8, 2.2)
	# zijn lijf is het vest
	for s: float in [-1.0, 1.0]:
		_brei(d, [[0, 12], [s * 8, -2], [s * 24, -2], [s * 31, 7], [s * 28, 26], [s * 29, 48], [0, 50]], WOL, 3.2 if s < 0.0 else 2.6, {"baan": true, "knijp": true})
	_brei(d, [[-29.5, 46], [0, 48], [29.5, 46], [30, 55], [0, 58], [-30, 55]], BOORD, 1.9, {"rib": true})
	_lap(d, [[-9, -4], [9, -4], [0, 13]], STOF, 2.4, 0.0)
	for s: float in [-1.0, 1.0]: _brei(d, [[s * 6.5, -3], [s * 11.5, -3], [s * 2.6, 15], [0, 17], [0, 11]], BOORD, 1.9, {"plooi": 0.0})
	_brei(d, [[-2.4, 14], [2.8, 14], [2.8, 57], [-2.4, 57]], BOORD, 1.7, {"plooi": 0.0})
	d.ovaal(C.x + 0.4, C.y + 31.0, 5.0, 5.0, STOF, 1.4, 2.4)
	for i: Vector2 in [Vector2(-1.4, -1.4), Vector2(1.2, -1.4), Vector2(-1.4, 1.2), Vector2(1.2, 1.2)]: d.zet(floori(C.x + 0.4 + i.x), floori(C.y + 31.0 + i.y), STOF, 5.5)
	if koud:
		for i in 2:
			_brei(d, armen[i], WOL, 4.0 if i == 0 else 3.2, {"plooi": 0.4})
			var h: Vector2 = C + [Vector2(10, 31), Vector2(-12, 40)][i]
			d.ovaal(h.x, h.y, 5.4, 4.8, STOF, 1.8, 2.2)
	_kop(d, C + Vector2((1 if k == 6 else 0) - (1 if k == 5 else 0), -24 - (1 if k in [1, 3] else 0) + (2 if koud else 0)), k)
	var uit := _af(d)
	if koud:                                                      # twee rimpeltjes naast hem: brr
		var img := Image.create_empty(uit.img.get_width() + 20, uit.img.get_height(), false, Image.FORMAT_RGBA8)
		img.blit_rect(uit.img, Rect2i(Vector2i.ZERO, uit.img.get_size()), Vector2i(10, 0))
		for s: int in [0, 1]:
			for j in 14:
				var x := (3 if s == 0 else img.get_width() - 5) + roundi(1.6 * sin(j * 0.9 + k * PI))
				for b in 2: img.set_pixel(x + b, 46 + j, Color("#8FB4DC"))
		return Art.Plaat.new(img, uit.dx - 10, uit.dy)
	return uit

## Een lap stof met een rijgdraad langs de rand.
static func _lap(d: Doek, punten: Array, rij: Array, toon: float, _z: float) -> void:
	var p := PackedVector2Array()
	for q: Array in punten: p.append(C + Vector2(q[0], q[1]))
	_vlak(d, p, rij, toon)

static func _vlak(d: Doek, p: PackedVector2Array, rij: Array, toon: float, naad := true) -> void:
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p: r = r.expand(q)
	d.vorm(Rect2i(r.grow(1.0)), rij, func(x: int, y: int) -> bool: return _in(p, x + 0.5, y + 0.5), func(x: int, y: int) -> float:
		var af := 99.0
		var m := Vector2(x + 0.5, y + 0.5)
		if naad:
			for i in p.size(): af = minf(af, m.distance_to(Geometry2D.get_closest_point_to_segment(m, p[i], p[(i + 1) % p.size()])))
			if af > 2.0 and af < 3.1 and posmod(x + y * 2, 5) < 3: return toon + 1.3
		return toon + (0.4 if Ruis.vlek(x, y, 9.0, 4) > 0.64 else 0.0), 2.0)

static func _kop(d: Doek, c: Vector2, k: int) -> void:
	for s: float in [-1.0, 1.0]: d.ovaal(c.x + s * 21.0, c.y + 3.0, 5.0, 6.0, STOF, 2.2 if s > 0.0 else 3.0, 2.0)      # oren
	var p := PackedVector2Array()
	for i in 28:
		var a := i * TAU / 28.0
		p.append(c + Vector2(cos(a) * 20.0, sin(a) * 19.5 if sin(a) < 0.0 else sin(a) * 21.0))
	_vlak(d, p, STOF, 1.0)
	for q: Array in [[-5, -19, -9, -26, -13, -27], [0, -20, 0, -28, 4, -30], [5, -19, 9, -26, 14, -26]]:                   # drie haren van wol
		d.streep(c + Vector2(q[0], q[1]), c + Vector2(q[2], q[3]), 2.0, SNOR, 1.6, 0.0)
		d.streep(c + Vector2(q[2], q[3]), c + Vector2(q[4], q[5]), 2.0, SNOR, 1.0, 0.0)
	var koud := k >= 5
	var boos := 0.0 if k in [0, 1] else (-1.5 if not koud else 0.0)
	for s: float in [-1.0, 1.0]:
		var o := c + Vector2(s * 8.0, -2.0)
		d.ovaal(o.x, o.y, 5.2, 6.0, R.WIT, 0.0, 1.6)
		d.ovaal(o.x - s * 0.6 + 0.4, o.y + 1.4, 2.5, 3.2, [X], 0.0, 0.0)
		d.zet(floori(o.x + 1.0), floori(o.y - 0.5), R.WIT, 0.0)
		for j in 13:                                                       # bovenaan het oog valt een zwaar ooglid, en daarboven de wenkbrauw
			var bx := o.x - 6.0 + j
			var by := o.y - 6.6 + boos + (j if s > 0.0 else 12 - j) * -0.44 + 3.4 if not koud else o.y - 10.0 + (j if s > 0.0 else 12 - j) * 0.36
			for h in 4: d.zet(floori(bx), floori(by) + h - 1, SNOR, [1.2, 2.2, 2.8, 4.0][h])
		d.ovaal(c.x + s * 14.0, c.y + 7.5, 3.6, 2.4, [Color("#F2A79B")], 0.0, 0.0)
	d.ovaal(c.x, c.y + 4.6, 4.2, 3.6, [Color("#F7BBA6"), Color("#EE9F8C"), Color("#DD8577"), Color("#C06D66"), Color("#A05A59")], 1.2, 1.8)
	if k in [1, 3]:                                                         # hij praat: een grote open mond onder zijn snor
		d.ovaal(c.x, c.y + 14.5, 6.8, 5.6, [Color("#8A3644"), Color("#6E2B3B")], 0.0, 1.0)
		d.ovaal(c.x, c.y + 17.4, 4.0, 2.2, [Color("#E88A8C")], 0.0, 0.0)
	elif koud: for j in 9: d.zet(floori(c.x) - 4 + j, floori(c.y) + 15 + (j % 2), STOF, 6.4)        # hij klappertandt
	else: for j in 9: d.zet(floori(c.x) - 4 + j, floori(c.y) + 16 - (1 if j in [3, 4, 5] else 0), STOF, 6.4)
	for s: float in [-1.0, 1.0]:                                            # en de snor, van draadjes wol
		var s_ := PackedVector2Array()
		var punten := [[0, 7.4], [6, 7.0], [12, 9.4], [18, 6.6], [17, 12.0], [11, 14.6], [4, 13.4], [0, 11.6]] if not koud else [[0, 7.4], [5, 7.2], [10, 9.6], [13, 15.0], [14, 21.5], [10, 20.0], [6, 14.4], [0, 12.0]]      # dan hangt zijn snor
		for q: Array in punten: s_.append(c + Vector2(q[0] * s, q[1]))
		var r := Rect2(s_[0], Vector2.ZERO)
		for q in s_: r = r.expand(q)
		d.vorm(Rect2i(r.grow(1.0)), SNOR, func(x: int, y: int) -> bool: return _in(s_, x + 0.5, y + 0.5), func(x: int, y: int) -> float: return 1.5 + (1.1 if posmod(floori(absf(x - c.x) + y * 1.6), 4) == 0 else 0.0), 1.6)

# ------------------------------------------------------------------ klein goed

## De twee knijpers waar hij aan hangt: groot, want hij is zwaar.
static func knijpers(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	for s: float in [-1.0, 1.0]: _knijper(d, C + Vector2(s * M.KNIJP, 1), s * 0.06, 1.0)
	return _af(d)

static func _knijper(d: Doek, c: Vector2, a: float, m: float) -> void:
	for s: float in [-1.0, 1.0]:
		var om := func(x: float, y: float) -> Vector2: return c + Vector2(x, y).rotated(a) * m
		d.streep(om.call(s * 2.4, -7.0), om.call(s * 1.5, 7.5), 3.4, R.HOUT, 1.4 if s > 0.0 else 2.4, 1.6)
	for j in 2: d.streep(c + Vector2(-3.6, -0.6 + j * 2.0) * m, c + Vector2(3.6, -1.0 + j * 2.0) * m, 1.1, R.IJZER, 1.4, 0.0)

## Een sok die stijf bevroren is: hij staat schuin in de wind en beweegt niet. 1 en 2: er steekt een teen door een gat, en die wiebelt.
static func sok(p_ := {}) -> Art.Plaat:
	var k: int = p_.get("beeld", 0)
	var d := Doek.new(B, H)
	var p := PackedVector2Array()
	for q: Array in [[-6, 0], [6, 1], [1, 21], [6, 25], [5, 31], [-3, 33], [-12, 28], [-10, 18]]: p.append(C + Vector2(q[0], q[1]))
	if k > 0:
		var t := C + Vector2(5.0 + k, 30.0 + (1.0 if k == 2 else -1.0))
		d.ovaal(t.x, t.y, 4.2, 3.6, [Color("#FBD3C4"), Color("#F2B8A8"), Color("#DD9A90")], 0.0, 1.4)
		d.zet(roundi(t.x) + 2, roundi(t.y) - 2, STOF, 0.0)
	d.vorm(Rect2i(int(C.x) - 16, int(C.y) - 2, 30, 40), Palet.BLAUW, func(x: int, y: int) -> bool: return _in(p, x + 0.5, y + 0.5) and (k == 0 or Vector2(x + 0.5 - C.x - 5.5, y + 0.5 - C.y - 29.5).length() > 3.4), func(x: int, y: int) -> float:
		var q := Vector2(x + 0.5, y + 0.5) - C
		return (0.8 if posmod(floori((q.y - q.x * 0.1) / 4.0), 2) else 2.6) + (0.9 if q.x < -4.0 - q.y * 0.1 else 0.0), 1.6)
	for q: Array in [[-10, 31, 6], [-5, 34, 9], [0, 33, 5], [4, 31, 7]]:            # ijspegels aan zijn tenen
		if k > 0 and q[0] > 0: continue
		for j in int(q[2]): d.zet(int(C.x) + q[0], int(C.y) + q[1] + j, R.SNEEUW, 1.0 if j < q[2] - 2 else 0.0)
		for j in int(q[2]) - 3: d.zet(int(C.x) + q[0] + 1, int(C.y) + q[1] + j, R.SNEEUW, 3.0)
	_knijper(d, C + Vector2(0, 1), 0.04, 0.8)
	return _af(d)

static func _pegeltjes(d: Doek, lijst: Array) -> void:
	for q: Array in lijst:
		for j in int(q[2]): d.zet(int(C.x) + q[0], int(C.y) + q[1] + j, R.SNEEUW, 1.0 if j < q[2] - 2 else 0.0)
		for j in int(q[2]) - 3: d.zet(int(C.x) + q[0] + 1, int(C.y) + q[1] + j, R.SNEEUW, 3.0)

## Een gebreide muts met een bol, ook bevroren.
static func muts(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	_brei(d, [[-10, 15], [-10, 9], [-8, 3], [-4, 0], [4, 0], [8, 3], [10, 9], [10, 15]], Palet.GEEL, 2.4, {"plooi": 0.4})
	_brei(d, [[-11.5, 14], [11.5, 14], [12, 20], [-12, 20]], Palet.LILA, 2.4, {"rib": true})
	for i in 24:
		var a := i * 2.399
		var r := 5.2 * sqrt(i / 24.0)
		d.ovaal(C.x + cos(a) * r, C.y - 4.0 + sin(a) * r, 1.8, 1.7, Palet.LILA, 1.0 + (i % 3) * 0.8 - cos(a) * 0.6, 0.0)
	_pegeltjes(d, [[-9, 21, 6], [-3, 21, 8], [5, 21, 5]])
	_knijper(d, C + Vector2(-6, 2), -0.1, 0.72)
	_knijper(d, C + Vector2(7, 2), 0.1, 0.72)
	return _af(d)

## Een rok, stijf als een plank.
static func rok(_p := {}) -> Art.Plaat:
	var d := Doek.new(B, H)
	var p := PackedVector2Array()
	for q: Array in [[-7, 2], [7, 2], [13, 25], [9, 27], [5, 25], [1, 27], [-3, 25], [-7, 27], [-13, 25]]: p.append(C + Vector2(q[0], q[1]))
	d.vorm(Rect2i(int(C.x) - 15, int(C.y), 30, 30), Palet.ROZE, func(x: int, y: int) -> bool: return _in(p, x + 0.5, y + 0.5), func(x: int, y: int) -> float:
		var q := Vector2(x + 0.5, y + 0.5) - C
		var u := q.x / (7.0 + 6.0 * (q.y - 2.0) / 23.0)
		return 2.0 + (1.0 if sin(u * 9.0) < -0.3 else 0.0) + (-2.0 if q.y > 21.0 and q.y < 24.0 else 0.0), 1.6)
	d.vorm(Rect2i(int(C.x) - 9, int(C.y) - 1, 18, 7), Palet.ROZE, func(x: int, y: int) -> bool: return absf(x + 0.5 - C.x) < 8.0 and y >= C.y and y < C.y + 5, 3.0, 1.0)
	_pegeltjes(d, [[-11, 27, 5], [-6, 28, 8], [1, 28, 6], [8, 27, 7]])
	_knijper(d, C + Vector2(-5, 1), -0.08, 0.72)
	_knijper(d, C + Vector2(6, 1), 0.08, 0.72)
	return _af(d)

# ------------------------------------------------------------------ het vest valt over iedereen heen

## Het vest ligt over drie bulten. 0, 1, 2: steeds komt er een ander omhoog. Voetpunt: middenonder.
static func berg(p_ := {}) -> Art.Plaat:
	var k: int = p_.get("beeld", 0)
	var d := Doek.new(B, H)
	var c := Vector2(95, 120)
	var bult := [[-34.0, 30.0, 27.0], [2.0, 40.0, 32.0], [38.0, 27.0, 24.0]]
	var hoog := func(x: float) -> float:
		var h := 9.0 * sqrt(maxf(0.0, 1.0 - pow(x / 66.0, 2.0)))
		for i in 3:
			var q := (x - float(bult[i][0])) / float(bult[i][2])
			var op: float = float(bult[i][1]) + (7.0 if i == k else -2.0)
			if absf(q) < 1.0: h = maxf(h, op * pow(1.0 - q * q, 0.62))
		return h
	for x in range(int(c.x) - 66, int(c.x) + 67):
		var u := x + 0.5 - c.x
		var h: float = hoog.call(u)
		if h <= 0.5: continue
		var helling: float = (float(hoog.call(u + 1.5)) - float(hoog.call(u - 1.5))) / 3.0
		var bodem := c.y + 4.0 * sqrt(maxf(0.0, 1.0 - pow(u / 66.0, 2.0)))
		for y in range(floori(c.y - h), ceili(bodem)):
			var steek := posmod(floori(u), 4)
			var t := 2.6 + clampf(helling * 1.1, -1.2, 1.6) + (0.9 if c.y - y < 7.0 else 0.0) + (0.55 if (steek in [0, 3]) and posmod(y, 3) == 0 or (steek in [1, 2]) and posmod(y, 3) == 1 else 0.0) + (0.0 if posmod(floori(u / 8.0 + 100.0), 2) else 0.8)
			if y == floori(c.y - h): t -= 1.0
			d.zet(x, y, BOORD if y >= bodem - 5.0 else WOL, t if y < bodem - 5.0 else 1.9 + (1.1 if posmod(x, 3) == 0 else 0.0))
	for i in 2: _knoop(d, c + Vector2([-12.0, 20.0][i], [-9.0, -8.0][i]), 5.4)
	for s: float in [-1.0, 1.0]:                                     # twee lege mouwen in de sneeuw
		var q := c + Vector2(s * 66.0, 1.0)
		d.streep(q + Vector2(-s * 10.0, -2.0), q + Vector2(s * 9.0, 2.0), 11.0, WOL, 2.6 if s > 0 else 3.4, 1.8)
		d.streep(q + Vector2(s * 11.0, 2.0), q + Vector2(s * 15.0, 2.6), 11.0, BOORD, 2.0, 1.8)
	var q_ := Spul.snij(Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.56))
	return Art.Plaat.new(q_.img, q_.dx - int(c.x), q_.dy - int(c.y))

## Wie het vest aantrekt verdwijnt erin: het loopt als een tent op poten. wie "kat": een staart uit een mouw; "das": zijn kop komt uit een mouw. beeld 0 en 1: het loopt.
static func tent(p_ := {}) -> Art.Plaat:
	var k: int = p_.get("beeld", 0)
	var kat: bool = p_.get("wie", "kat") == "kat"
	var d := Doek.new(B, H)
	var c := Vector2(95, 120)
	var poot := [[Color("#E8AD6C"), Color("#D8965A"), Color("#FBE8D2")], [Color("#6E6880"), Color("#56516A"), Color("#6E6880")]][0 if kat else 1] as Array
	for i in (4 if kat else 2):                                                     # de poten
		var x: float = c.x + ([-26.0, -14.0, 12.0, 25.0][i] if kat else [-9.0, 10.0][i])
		var op := 3.0 if (i % 2 == 0) == (k == 0) else 0.0
		d.blok(int(x) - 4, int(c.y) - 12, int(x) + 5, int(c.y) - int(op), [poot[0], poot[1]], func(px: int, _y: int) -> float: return 1.0 if px < x - 1 else 0.0)
		d.ovaal(x + 0.5, c.y - 2.0 - op, 5.6, 3.0, [poot[2], poot[1]], 0.0, 1.0)
	var zw := 1.5 if k == 0 else -1.5
	for s: float in [-1.0, 1.0]:                                                     # de mouwen hangen leeg op de grond
		if kat and s > 0 or not kat and s < 0: continue
		_brei(d, [[s * 24, 16], [s * 36, 22], [s * 52, 44], [s * 50, 56], [s * 38, 56], [s * 28, 40]], WOL, 3.4 if s < 0 else 2.8, {"plooi": 0.5})
		_brei(d, [[s * 52, 48], [s * 52, 59], [s * 38, 60], [s * 38, 52]], BOORD, 2.0, {"rib": true})
	_brei(d, [[-12, 6], [12, 6], [26, 14], [34, 34], [38 + zw, 50], [-38 + zw, 50], [-34, 34], [-26, 14]], WOL, 2.8, {"baan": true})
	_brei(d, [[-38.5 + zw, 46], [38.5 + zw, 46], [39 + zw, 54], [-39 + zw, 54]], BOORD, 1.9, {"rib": true})
	_brei(d, [[-3, 10], [3.4, 10], [3.6 + zw * 0.5, 53], [-3 + zw * 0.5, 53]], BOORD, 1.7, {"plooi": 0.0})
	for y: float in [20.0, 37.0]: _knoop(d, C + Vector2(0.4, y), 5.6)
	_brei(d, [[-13, 2], [13, 2], [10, 9], [-10, 9]], BOORD, 2.4, {"plooi": 0.2})             # de hals is dichtgezakt
	if kat:
		_brei(d, [[24, 16], [40, 20], [58, 12], [62, 20], [46, 34], [30, 38]], WOL, 2.8, {"plooi": 0.5})
		_brei(d, [[56, 10], [63, 7], [68, 17], [60, 22]], BOORD, 2.0, {"rib": true})
		var t := C + Vector2(65, 11)                                                        # het puntje van een staart
		for i in 14:
			var q := t + Vector2(i * 0.9, -i * 1.5 + 0.06 * i * i) + Vector2(sin(i * 0.4 + k * 2.0) * 1.2, 0)
			d.ovaal(q.x, q.y, 3.8 - i * 0.07, 3.8 - i * 0.07, [Color("#F6C88E"), Color("#E8AD6C"), Color("#D8965A"), Color("#FFF1DF")], 3.0 if i > 9 else (1.0 if i % 5 < 3 else 2.0), 0.0)
	else:
		_brei(d, [[-24, 16], [-40, 20], [-56, 10], [-62, 22], [-46, 36], [-30, 38]], WOL, 3.4, {"plooi": 0.5})
		_brei(d, [[-54, 7], [-63, 11], [-66, 25], [-57, 25]], BOORD, 2.4, {"rib": true})
		_dassenkop(d, C + Vector2(-70, 9 + k))
	var q_ := Spul.snij(Spul.rand(d.klaar(func(_x: int, _y: int) -> float: return 0.0), 0.56))
	return Art.Plaat.new(q_.img, q_.dx - int(c.x), q_.dy - int(c.y))

## De kop van Das, met zijn pet op, klein en recht van voren.
static func _dassenkop(d: Doek, c: Vector2) -> void:
	const VEL: Array = [Color("#FFFFFF"), Color("#F1EEF2"), Color("#D5D0DA"), Color("#A7A0B2"), Color("#6E6880"), Color("#4B4660")]
	for s: float in [-1.0, 1.0]:
		d.ovaal(c.x + s * 11.0, c.y - 5.0, 4.0, 4.0, VEL, 1.0, 1.0)
		d.ovaal(c.x + s * 11.0, c.y - 4.6, 2.0, 2.0, VEL, 4.0, 0.0)
	d.ovaal(c.x, c.y, 12.0, 11.0, VEL, 0.0, 1.6)
	for s: float in [-1.0, 1.0]:
		Spul._vlak(d, [c + Vector2(s * 3.4, -11), c + Vector2(s * 9.0, -9), c + Vector2(s * 8.4, 3), c + Vector2(s * 4.6, 7), c + Vector2(s * 2.6, 2)], VEL, 4.0, 0.6)
		d.ovaal(c.x + s * 5.4, c.y - 0.6, 2.9, 3.3, VEL, 5.0, 0.0)
		for q: Vector2i in [Vector2i(0, -2), Vector2i(1, -2), Vector2i(0, -1)]: d.zet(roundi(c.x + s * 5.4) + q.x, roundi(c.y) + q.y, VEL, 0.0)
	d.ovaal(c.x, c.y + 7.4, 3.4, 2.6, VEL, 5.0, 0.0)
	d.zet(roundi(c.x), roundi(c.y) + 6, VEL, 2.0)
	Spul._vlak(d, [c + Vector2(-12, -8), c + Vector2(12, -8), c + Vector2(13, -14), c + Vector2(8, -18), c + Vector2(-8, -18), c + Vector2(-13, -14)], Palet.BLAUW, 2.4, 1.6)
	for i in 24: for j in 2: d.zet(int(c.x) - 12 + i, int(c.y) - 9 + j, Palet.GEEL, 2.0 + j)
