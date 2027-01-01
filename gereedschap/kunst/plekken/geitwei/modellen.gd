# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de wei van Geit: de waslijn en alles wat eraan kan hangen (recht van voren, met het penseel), het hek met een hap eruit,
## en het scheve hok, het hooi en de mand (blokjes).
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Beek := preload("res://plekken/beekweg/modellen.gd")
const M := preload("res://plekken/geitwei/maten.gd")

const WIT := Palet.WITHOUT
const OOG := Color("#4A3F47")
const TOUW := Color("#A5805F")

static func tabel() -> Dictionary:
	return {"lijn": lijn, "was": was, "hek_": hek_, "hok_": hok_, "hooi_": hooi_, "mand_": mand_, "paal_": paal_, "pol": Beek.pol, "zuil": zuil,
		"vogel": func(p := {}): return Beestjes.plaat("vogeltje@mees", ["rust", "kijk", "zingt", "vliegA", "vliegB"][p.get("beeld", 0)], 3),
		"vlinder": func(p := {}): return Beestjes.plaat("vlinder@geel", ["vliegA", "vliegB", "vliegC", "vliegB"][p.get("beeld", 0)], 0)}

# ------------------------------------------------------------------ hulpjes

## Onzichtbaar: alleen voor de schaduw van iets plats.
static func zuil(p := {}) -> Array:
	var v: Array = []
	Vorm.tak(v, Vector3.ZERO, p.get("naar", Vector3(0, 40, 0)), p.get("r", 1.0), Palet.HOUT[3])
	return v

## Vult een veelhoek op vel `t`; f(x, y) geeft de kleur. Rechts en boven vangt hij licht, links en onder is hij donkerder; waar hij over iets heen valt komt een donker lijntje.
static func _vul(t: Penseel, punten: Array, f: Callable, lijn_ := true) -> void:
	var p := PackedVector2Array()
	for q in punten: p.append(Vector2(q[0], q[1]))
	var k := Rect2(p[0], Vector2.ZERO)
	for q in p: k = k.expand(q)
	var vol := {}
	for y in range(floori(k.position.y) - 1, ceili(k.end.y) + 1):
		for x in range(floori(k.position.x) - 1, ceili(k.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), p): vol[Vector2i(x, y)] = true
	if lijn_:
		for q: Vector2i in vol:
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var w: Vector2i = q + d
				if vol.has(w): continue
				var oud = t._haal(w.x, w.y)
				if oud != null and not vol.has(Vector2i(-9999, w.x * 1000 + w.y)):
					vol[Vector2i(-9999, w.x * 1000 + w.y)] = false
					t._stip(w.x, w.y, (oud as Color).darkened(0.26))
	for q: Vector2i in vol:
		if q.x == -9999: continue
		var c: Color = f.call(q.x, q.y)
		if not vol.has(q + Vector2i(-1, 0)) or not vol.has(q + Vector2i(0, 1)): c = c.darkened(0.12)
		elif not vol.has(q + Vector2i(1, 0)) or not vol.has(q + Vector2i(0, -1)): c = c.lightened(0.20)
		t._stip(q.x, q.y, c)

static func _rij(r: Array, t: float) -> Color: return r[clampi(int(t), 0, r.size() - 1)]

# ------------------------------------------------------------------ de palen en de lijn

## Een scheve paal met een dwarslat. Voetpunt: waar hij in de grond staat. top = de bovenkant, in pixels vanaf de voet.
static func paal_(p := {}) -> Art.Plaat:
	var top: Vector2 = p.top
	var kant: float = p.get("kant", 1.0)
	var t := Penseel.new(90, 160)
	t.schuif = Vector2(45, 148)
	var n := Vector2(-top.y, top.x).normalized() * 3.6
	var h: Array = Palet.HOUT
	_vul(t, [[-n.x * 1.15, 2], [n.x * 1.15, 2], [top.x + n.x, top.y], [top.x - n.x, top.y]], func(x: int, y: int) -> Color:
		var u := (x + 0.5 - top.x * float(y) / top.y) / n.x
		var r := Ruis.punt(int(u * 2.0) + 9, floori((y + int(u * 3.0) * 5) / 9.0), 5)
		return _rij(h, (4.0 if u < -0.35 else (3.0 if u < 0.4 else 2.0)) + (1.0 if r < 0.22 else 0.0)))
	var m := Vector2(top.x, top.y + 9)
	var d := Vector2(1.0, -0.14 * kant)
	_vul(t, [[m.x - d.x * 15, m.y - d.y * 15 - 3], [m.x + d.x * 15, m.y + d.y * 15 - 3], [m.x + d.x * 15, m.y + d.y * 15 + 3], [m.x - d.x * 15, m.y - d.y * 15 + 3]],
		func(x: int, y: int) -> Color: return _rij(h, 2.0 + float(Ruis.punt(floori(x / 6.0), y, 8) < 0.3) + float(y - m.y > 1.0)))
	for q in [-2, 2]: t._stip(int(m.x) + q, int(m.y), Palet.STEEN[4])
	# een plukje gras om de voet
	for i in 9:
		var x := -9 + i * 2
		for j in 3 + Ruis.heel(i, 2, 4) % 5: t._stip(x + (j / 3) * (1 if i % 2 else -1), 3 - j, Palet.GRAS[4 if i % 3 else 3])
	return Art.Plaat.new(t.klaar(), -45, -148)

static func _knijper(t: Penseel, x: float, y: float) -> void:
	var h: Array = Palet.HOUT
	for j in 9:
		for i in 3: t._stip(int(x) - 1 + i, int(y) - 4 + j, h[[2, 1, 0][i]] if j not in [3, 4] else (Palet.STEEN[3] if i != 1 else h[4]))
	t._stip(int(x), int(y) + 4, h[4])

## De lijn zelf, met op elk van de zes plekken twee knijpers die wachten. beeld 0 tot en met 3: hij schommelt. Voetpunt: de pixel van voxel nul.
static func lijn(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(270, 180)
	for q: Vector2 in [M.LINKS, M.RECHTS]:                    # de knoop om de lat
		for i in 3: t.st([[q.x - 2, q.y - 2 + i * 2], [q.x + 2, q.y - 1 + i * 2]], 1.6, [TOUW.lightened(0.3), TOUW], {"lijn": false})
	for x: int in M.HANG:
		for d in [-7, 7]: _knijper(t, x + d, M.lijn_y(x + d, k) + 1)
	var img := t.klaar()
	for x in range(int(M.LINKS.x), int(M.RECHTS.x) + 1):
		var y := roundi(M.lijn_y(x + 0.5, k))
		for j in 2: if img.get_pixel(x, y + j).a == 0.0: img.set_pixel(x, y + j, TOUW.lightened(0.10) if j == 0 else TOUW.darkened(0.22))
	for q: Vector2 in [M.LINKS, M.RECHTS]:                    # het eindje dat er nog aan hangt
		for j in 9: img.set_pixel(int(q.x) + (3 if q.x < 135 else -3) + int(j % 4 > 1), int(q.y) + 3 + j, TOUW.darkened(0.12))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - M.O.x, r.position.y - M.O.y)

# ------------------------------------------------------------------ de was. Voetpunt: waar hij aan de lijn hangt, tussen zijn twee knijpers

## wat: sok rok muts laken vest vent blok. beeld 0 tot en met 3: hij wappert mee met de lijn (bij vent: 0 armen omlaag, 1 opzij, 2 omhoog).
static func was(p := {}) -> Art.Plaat:
	var wat: String = p.wat
	var k: int = p.get("beeld", 0)
	var t := Penseel.new(90, 90)
	t.schuif = Vector2(45, 24)
	var z: float = [0.0, 2.4, 0.0, -2.4][k] if wat != "vent" else 0.0
	var op: int = M.OP[k] if wat != "vent" else 0
	t.schuif.y += op
	var s := func(l: Array) -> Array: return l.map(func(q: Array) -> Array: return [q[0] + z * pow(maxf(0.0, q[1]) / 34.0, 1.4) * 1.6, q[1]])
	match wat:
		"sok": _sok(t, s, z)
		"rok": _rok(t, s, z)
		"muts": _muts(t, s)
		"laken": _laken(t, s, z)
		"vest", "vent": _vest(t, s, wat == "vent", k, z)
		"blok": _blok_(t, s)
	for d in [-7, 7]: _knijper(t, d, 1)
	if wat == "laken": for d in [-14, 14]: _knijper(t, d, 1)
	var img := t.klaar()
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 45, r.position.y - 24)

static func _waai(x: float, y: float, z: float) -> float: return x - z * pow(maxf(0.0, y) / 34.0, 1.4) * 1.6

## Een lange gestreepte sok, oker met blauw: die draagt de reiger later.
static func _sok(t: Penseel, s: Callable, z: float) -> void:
	_vul(t, s.call([[-9, 0], [9, 0], [9, 21], [17, 25], [22, 30], [21, 37], [15, 39], [-2, 39], [-9, 34]]), func(x: int, y: int) -> Color:
		var u := _waai(x, y, z)
		var donker := 1 if u < -4 else 0
		if y < 6: return Palet.GEEL[(2 if x % 3 else 3) + donker]
		if u > 13.0 or (u < -1.0 and y > 30): return Palet.BLAUW[3 + donker]                # de neus en de hak
		var l := y if u < 9.0 else int(21 + (u - 9.0) * 1.0)
		return Palet.BLAUW[2 + donker] if posmod(l - 6, 10) >= 5 else Palet.GEEL[2 + donker])
	t.st(s.call([[-9, 6], [9, 6]]), 1.0, [Palet.GEEL[4]], {"lijn": false})

static func _rok(t: Penseel, s: Callable, z: float) -> void:
	var zoom: Array = []
	for i in 13: zoom.append([18.0 - 3.0 * i, 31.0 + (2.0 if i % 2 else 0.0)])
	_vul(t, s.call([[-9, 3], [9, 3]] + zoom), func(x: int, y: int) -> Color:
		var u := _waai(x, y, z) / (9.0 + 9.0 * (y - 3) / 28.0)
		if y > 27: return WIT[0 if y > 28 else 2]
		var plooi := sin(u * 9.0 + 0.6)
		if posmod(x + 40, 9) < 2 and posmod(y + (floori((x + 40) / 9.0) % 2) * 4, 8) < 2: return WIT[0]
		return Palet.ROZE[3 if plooi < -0.5 else 2])
	_vul(t, s.call([[-10, 0], [10, 0], [10, 5], [-10, 5]]), func(x: int, _y: int) -> Color: return Palet.ROZE[4 if x % 4 == 0 else 3])

## Een gebreide muts met een bolletje; rechtop, zoals je hem opzet.
static func _muts(t: Penseel, s: Callable) -> void:
	_vul(t, s.call([[-14, 21], [-14, 14], [-12, 8], [-8, 3], [-3, 1], [3, 1], [8, 3], [12, 8], [14, 14], [14, 21]]), func(x: int, y: int) -> Color:
		if y in [12, 13, 17]: return WIT[0] if posmod(x + y, 4) < 2 or y == 17 else Palet.MINT[2]
		return Palet.MINT[(3 if posmod(x + 30, 5) == 0 else 2) + (1 if x < -7 else 0)])
	_vul(t, s.call([[-15, 20], [15, 20], [16, 24], [15, 28], [-15, 28], [-16, 24]]), func(x: int, _y: int) -> Color: return Palet.LILA[3 if posmod(x + 40, 4) == 0 else 2])
	t.ov(0, 1, 5.4, 5.2, Palet.GEEL, {"bol": true, "toon": 2})
	for q in [[-3, -1], [2, -3], [3, 2], [-1, 3]]: t._stip(q[0], q[1], Palet.GEEL[1])

## Een wit laken; onderaan is er een hap uit.
static func _laken(t: Penseel, s: Callable, z: float) -> void:
	var l: Array = [[-17, 0], [17, 0], [17, 32], [13, 31.0], [12, 35.0], [8, 35.0], [7, 39.0], [3, 40.0], [2, 46]]
	for i in 7: l.append([0.0 - i * 2.9, 46.0 + 1.4 * sin(i * 1.3)])
	_vul(t, s.call(l), func(x: int, y: int) -> Color:
		var u := _waai(x, y, z)
		if y in [29, 30, 31] or y == 34: return Palet.BLAUW[1] if sin(u * 0.5) > -0.4 else Palet.BLAUW[2]
		var plooi := sin(u * 0.5 + y * 0.03) + 0.4 * sin(u * 0.21 + 1.0)
		return WIT[0] if plooi > 0.1 else (Color("#EEF3FA") if plooi > -0.6 else Color("#D8E3F2")))
	t.st(s.call([[-17, 4], [17, 4]]), 1.0, [Color("#D8E3F2")], {"lijn": false})

const ARM := [[[11, 4], [15, 14], [15.5, 26]], [[12, 4], [23, 8], [31, 3]], [[12, 3], [22, -1], [26, -13]]]
static func _vest(t: Penseel, s: Callable, vent: bool, k: int, z: float) -> void:
	var r: Array = Palet.ROOD
	var hoek: int = k if vent else 0
	for kant in [-1, 1]:
		var a: Array = ARM[hoek if kant > 0 or hoek < 2 else 2].map(func(q: Array) -> Array: return [q[0] * kant, q[1]])
		a = s.call(a)
		t.st(a, 8.0, r, {"toon": 3 if kant < 0 else 2})
		var e := Vector2(a[2][0], a[2][1])
		var d := (e - Vector2(a[1][0], a[1][1])).normalized()
		t.st([[e.x - d.x * 1.0, e.y - d.y * 1.0], [e.x + d.x * 2.0, e.y + d.y * 2.0]], 8.4, Palet.GEEL, {"toon": 2})
	_vul(t, s.call([[-12, 0], [-5, 0], [0, 10], [5, 0], [12, 0], [13, 7], [12.5, 32], [-12.5, 32], [-13, 7]]), func(x: int, y: int) -> Color:
		var u := _waai(x, y, z)
		if y > 27: return Palet.GEEL[3 if posmod(x + 40, 3) == 0 else 2]
		if u > -1.0 and u < 1.0: return r[3]
		return r[(3 if posmod(x + 40, 4) == 0 and posmod(y, 2) == 0 else 2) + (1 if u < -9.0 else 0)])
	# de boord langs de hals
	t.st(s.call([[-5, 0], [0, 10], [5, 0]]), 2.4, Palet.GEEL, {"toon": 2})
	if not vent:
		for y in [14, 19, 24]:
			var q: Array = s.call([[2, y]])[0]
			t.ov(q[0], q[1], 1.9, 1.9, WIT, {"toon": 1})
		for kant in [-1, 1]:
			var q: Array = s.call([[7.5 * kant, 22]])[0]
			t.bk(q[0] - 3.5, q[1] - 1, q[0] + 3.5, q[1] + 1, Palet.GEEL, {"toon": 3, "lijn": false})
		return
	# meneer Vent: twee ogen, een snor en een tevreden mond
	for kant in [-1, 1]:
		t.ov(5.0 * kant, 14.5, 3.4, 3.8, WIT, {"toon": 0, "lijn": true})
		t.ov(5.0 * kant + 0.6, 15.0, 1.7, 2.1, [OOG], {"lijn": false})
		t._stip(int(5.0 * kant) + 1, 13, WIT[0])
		t.st([[7.0 * kant, 9.6 - float(k > 0)], [9.4 * kant, 10.0 - float(k > 0)], [10.4 * kant, 11.4 - float(k > 0)]], 1.6, [Palet.HOUT[6]], {"lijn": false})
	t.ov(0, 23.4, 4.6, 3.2, [Color("#7E3B48")], {"lijn": false})
	t.ov(0, 25.0, 2.8, 1.5, [Color("#F2A0AB")], {"lijn": false})
	for kant in [-1, 1]: t.vh([[0, 18.0], [4.0 * kant, 18.4], [8.5 * kant, 21.0], [10.5 * kant, 18.4], [10.0 * kant, 22.6], [6.0 * kant, 23.6], [1.0 * kant, 21.6]], Palet.HOUT, {"toon": 5, "lijn": false, "glad": true})

## Een houten blok aan een touwtje.
static func _blok_(t: Penseel, s: Callable) -> void:
	var z: float = s.call([[0, 30]])[0][0]
	for kant in [-1, 1]: t.st([[7.0 * kant, 2], [z * 0.5, 9]], 1.2, [TOUW.darkened(0.15)], {"lijn": false})
	var v: Array = []
	for x in 8:
		for y in 8:
			for zz in 8:
				var c: Color = Palet.HOUT[1]
				if y == 7: c = Palet.HOUT[0]
				if zz == 7 and Vector2(x - 3.5, y - 3.5).length() < 2.4: c = Palet.ROOD[1]
				if x == 7 and Vector2(zz - 3.5, y - 3.5).length() < 2.4: c = Palet.BLAUW[2]
				if zz == 7 and x == 7: c = Palet.HOUT[0]
				v.append({"x": x, "y": y, "z": zz, "k": c})
	var pl := Art.bak(v)
	t.plak(pl.img, int(z * 0.5) - pl.img.get_width() / 2, 7)
	t.st([[z * 0.5, 8], [z * 0.5, 16]], 1.2, [TOUW.darkened(0.15)], {"lijn": false})

# ------------------------------------------------------------------ het hek

## Een wit hek over de hele breedte, recht van voren; er is een hap uit. Voetpunt: de pixel van voxel nul.
static func hek_(_p := {}) -> Art.Plaat:
	var t := Penseel.new(290, 250)
	t.schuif = Vector2(10, 0)
	var hap := M.HAP
	var hap_uit := func(x: float, y: float) -> bool:
		var d := Vector2(x + 0.5, y + 0.5) - hap
		var h := atan2(d.y, d.x)
		return d.length() < 14.5 + 3.0 * pow(absf(sin(h * 4.0 + 0.4)), 0.7)
	# twee latten, en daarvoor de planken
	for l: float in [7.0, 17.0]:
		for x in range(-8, 278):
			var y0 := M.hek_y(x) - l - 1.6
			for j in 4:
				var y := int(y0) + j
				if hap_uit.call(x, y): continue
				t._stip(x, y, WIT[2 if j < 2 else 3])
	var i := 0
	var x := -9
	while x < 278:
		var br := 7 + Ruis.heel(i, 1, 5) % 2
		var voet := M.hek_y(x + 4) + 1.0
		var hoog := 24.0 + Ruis.heel(i, 2, 5) % 4
		var scheef := (Ruis.punt(i, 3, 5) - 0.5) * 3.0 + (5.0 if i == 6 else 0.0)
		_vul(t, [[x, voet], [x + br, voet], [x + br + scheef, voet - hoog + 4], [x + br / 2.0 + scheef, voet - hoog], [x + scheef, voet - hoog + 4]], func(px: int, py: int) -> Color:
			var nerf := Ruis.punt(px, floori(py / 7.0), 7)
			return WIT[0 if nerf > 0.35 else (1 if nerf > 0.1 else 2)])
		x += br + 3
		i += 1
	# de hap: weg ermee, en een randje kaal hout met tandafdrukken
	var weg: Array = []
	var kaal: Array = []
	for y in range(int(hap.y) - 20, int(hap.y) + 22):
		for px in range(int(hap.x) - 20, int(hap.x) + 21):
			if t._haal(px, y) == null: continue
			if hap_uit.call(px, y): weg.append(Vector2i(px, y))
			else:
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, -2), Vector2i(2, 0), Vector2i(-2, 0)]:
					if hap_uit.call(px + d.x, y + d.y):
						kaal.append(Vector2i(px, y))
						break
	for q: Vector2i in weg: t._stip(q.x, q.y, null)
	for q: Vector2i in kaal: t._stip(q.x, q.y, Palet.HOUT[1 if (q.x + q.y) % 3 else 2])
	for n in 120:                                             # gras dat tegen de planken groeit
		var gx := -8 + int(286.0 * Ruis.punt(n, 1, 12))
		var gy := int(M.hek_y(gx)) + 2
		for j in 2 + Ruis.heel(n, 2, 12) % 5: t._stip(gx + (j / 3) * (1 if n % 2 else -1), gy - j, Palet.GRAS[3 if n % 3 else 4])
	var img := t.klaar()
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x - 10 - M.O.x, r.position.y - M.O.y)

# ------------------------------------------------------------------ het scheve hok

static func hok_(_p := {}) -> Array:
	var v: Array = []
	const X := 10
	const Z := 9
	const H := 20
	var plank := [Palet.HOUT[2], Palet.HOUT[3], Palet.HOUT[2].lerp(Palet.STEEN[2], 0.35), Palet.HOUT[3].lerp(Palet.STEEN[2], 0.25)]
	for y in H:
		for x in range(-X, X + 1):
			var c: Color = plank[Ruis.heel((x + 30) / 3, 1, 3) % 4]
			if (x + 30) % 3 == 0: c = Palet.HOUT[4]
			v.append({"x": x, "y": y, "z": Z, "k": c})
		for z in range(-Z, Z):
			var c: Color = plank[Ruis.heel((z + 30) / 3, 2, 3) % 4]
			if (z + 30) % 3 == 0: c = Palet.HOUT[4]
			v.append({"x": X, "y": y, "z": z, "k": c})
	for j in Z + 1:
		for z in range(-Z + j, Z - j + 1): v.append({"x": X, "y": H + j, "z": z, "k": plank[Ruis.heel((z + 30) / 3, 2, 3) % 4] if (z + 30) % 3 else Palet.HOUT[4]})
	# onder het dak is het donker: dat zie je door de hap
	for j in Z:
		for x in range(-X, X):
			for z in [Z - j - 1, Z - j - 2]: v.append({"x": x, "y": H + j - 1, "z": z, "k": Color("#54424C")})
	# de ingang: een donkere boog met stro
	for y in 18:
		for z in range(-7, 8):
			var d := Vector2(z, maxf(0.0, y - 11)).length()
			if d <= 5.4: v.append({"x": X, "y": y, "z": z, "k": Color("#54424C") if y > 2 + (z + 9) % 3 / 2 else Palet.GEEL[3 if (z + y) % 2 else 2]})
			elif d <= 7.0: v.append({"x": X + 1, "y": y, "z": z, "k": WIT[1]})
	# een lap van een andere plank, scheef gespijkerd, en een klein raampje
	for x in range(-9, 4):
		for h in 3: Vorm.bx(v, x, 5 + h + (x + 9) / 3, Z + 1, 1, 1, 1, Palet.BLAUW[2])
	for q in [[-8, 6], [2, 10]]: Vorm.bx(v, q[0], q[1], Z + 2, 1, 1, 1, Palet.STEEN[3])
	# het dak: planken met een hap uit de rand
	for j in Z + 3:
		for x in range(-X - 2, X + 4):
			for kant in 2:
				var z := -Z - 2 + j if kant == 0 else Z + 2 - j
				if kant == 1 and Vector2(x - X - 1, j).length() < 7.6 + 1.2 * absf(sin(atan2(j, X + 1.0 - x) * 5.0)): continue        # ook hier heeft Geit geproefd
				var c: Color = Palet.MINT[3 if posmod(x + 30, 4) == 0 else (2 if Ruis.heel((x + 30) / 4, 1, 9) % 3 else 1)]
				for k in 2: v.append({"x": x, "y": H - 2 + j, "z": z + (-k if kant == 1 else k), "k": c})
	Vorm.bx(v, -X - 2, H + Z + 1, -1, X * 2 + 6, 1, 3, Palet.MINT[4])
	# alles een beetje scheef
	for q in v:
		var s := roundi(maxf(0.0, q["y"]) * 0.17)
		q["x"] -= s
		q["z"] += s
	return v

# ------------------------------------------------------------------ hooi en een mand

## Een berg hooi. 1: twee oogjes, 2: er komt een kuikentje uit.
static func hooi_(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v: Array = []
	for x in range(-13, 14):
		for z in range(-11, 12):
			var d := Vector2(x / 12.5, z / 10.5).length()
			d += (Ruis.vlek(x + 50, z + 50, 4.0, 3) - 0.5) * 0.22
			if d > 1.0: continue
			var top := roundi(15.0 * (1.0 - pow(d, 2.2)) + (Ruis.punt(x, z, 6) - 0.5) * 1.6)
			for y in range(maxi(0, top - 4), top + 1):
				var r := Ruis.punt(x + y * 3, z - y * 2, 8)
				v.append({"x": x, "y": y, "z": z, "k": Palet.GEEL[1] if r > 0.82 else (Palet.GEEL[3] if r < 0.26 else Palet.GEEL[2])})
	var l: Array = [[Art.bak(v), 0, 0]]
	var s := Penseel.new(90, 70)                                # losse sprieten, dun
	s.schuif = Vector2(45, 52)
	for i in 64:
		var h := TAU * Ruis.punt(i, 1, 21)
		var r := sqrt(Ruis.punt(i, 2, 21))
		var a := Vector2(cos(h) * 36.0 * r, sin(h) * 17.0 * r - 26.0 * (1.0 - r * r) + 2.0)
		var hoek := Ruis.punt(i, 3, 21) * PI
		var lang := 4 + Ruis.heel(i, 4, 21) % 5
		for j in lang: s._stip(int(a.x + cos(hoek) * j), int(a.y - sin(hoek) * j * 0.8), Palet.GEEL[[0, 1, 4, 3][i % 4]])
	l.append([Art.Plaat.new(s.klaar(false), -45, -52), 0, 0])
	if k == 1:
		var t := Penseel.new(20, 12)
		for x in [5, 12]: t.ov(x, 6, 2.4, 2.8, [OOG], {"lijn": false})
		for x in [5, 12]: t._stip(x, 4, WIT[0])
		l.append([Art.Plaat.new(t.klaar(false), -2, -12), 0, 0])
	elif k == 2: l.append([Beestjes.plaat("kuiken", "piep", 0), 4, -24])
	return Beek._stapel(l)

## De wasmand, met nog wat in de rand.
static func mand_(_p := {}) -> Array:
	var v: Array = []
	for y in 8:
		for x in range(-9, 10):
			for z in range(-7, 8):
				var d := Vector2(x / (6.6 + y * 0.22), z / (4.8 + y * 0.2)).length()
				if d > 1.0 or (d < 0.76 and y > 0): continue
				var c: Color = Palet.HOUT[1] if y == 7 else (Palet.HOUT[3] if (x - z + y / 2 * 2 + 40) % 4 < 2 else Palet.HOUT[2])
				v.append({"x": x, "y": y, "z": z, "k": c})
	Vorm.ell(v, -2, 6.6, 0, 4.4, 2.6, 3.4, WIT[1], {"e": 2.2})
	Vorm.ell(v, 3, 6.4, 1, 3.0, 2.2, 2.8, Palet.BLAUW[1], {"e": 2.2})
	for q in [[-9, 7, 0], [9, 7, 0]]: Vorm.bx(v, q[0], q[1], q[2] - 1, 1, 2, 3, Palet.HOUT[4])
	return v
