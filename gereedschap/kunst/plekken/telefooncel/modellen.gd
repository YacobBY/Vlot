# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in het kantoor staat. Wat plat aan een wand hangt is per beeldpunt getekend (H.wand), de rest is van voxels.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Penseel := preload("res://tas/penseel.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const P: Array = H.PETROL
const WIT: Array = Palet.WITHOUT
const LAPJES := [Color("#EBA48D"), Color("#F0CD8C"), Color("#8FC0BE"), Color("#FBF0DA"), Color("#C3B2D3"), Color("#DD8672")]

static func tabel() -> Dictionary:
	return {"telefoon": telefoon, "bord1": bord1, "bed": bed, "bedplaat": bedplaat, "bureau": bureau, "lamp": lamp, "dossier": dossier, "taart": taart, "stapel": stapel, "stapelvorm": stapelvorm, "ladder": ladder,
		"voorstapel": voorstapel, "duif": duif, "deurpaneel": deurpaneel, "laatje": laatje, "hoorn": hoorn, "lichtband": lichtband, "stof": stof, "niets": H.niets}

# ------------------------------------------------------------------ de telefoon

## Groot, van pruimkleurig ijzer, met twee bellen als ogen en een draaischijf als buik. beeld 1: hij rinkelt, en de hoorn springt van de haak.
static func telefoon(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var Q: Array = H.PRUIM
	var M: Array = H.MESSING
	var kast := H.wand("z", Rect2(-10, -1, 20, 30), func(u: float, v: float):
		var q := Vector2(u, v)
		if H.rondvak(q, Vector2(0, 11), Vector2(8.6, 11.0), 2.6) > 0.0 and H.rondvak(q, Vector2(0, 22.6), Vector2(5.4, 2.6), 1.6) > 0.0: return null
		if H.rondvak(q, Vector2(0, 11), Vector2(7.6, 10.0), 2.0) > 0.0 and v < 21.0: return Q[1]
		return Q[2] if v > 3.2 else Q[3], 3.0)
	# de draaischijf: een messing rand, een crème schijf met tien gaten
	var schijf := H.wand("z", Rect2(-8, -8, 16, 16), func(u: float, v: float):
		var q := Vector2(u, v)
		var d := q.length()
		if d > 6.9: return null
		if d > 6.0: return M[1] if u + v > 0.0 else M[3]
		for i in 10:
			var a := deg_to_rad(-62.0 + i * 30.5 + (9.0 if k == 1 else 0.0))
			var g := q.distance_to(Vector2(cos(a), sin(a)) * 4.25)
			if g < 1.05: return Q[2] if g < 0.75 else H.CREME[3]
		if d < 2.1: return M[2] if d > 1.5 else H.KORAAL[1]
		return WIT[0] if u - v * 0.4 > -3.5 else H.CREME[1], 1.0)
	var bel := H.wand("z", Rect2(-4, -4, 8, 8), func(u: float, v: float):
		var d := Vector2(u, v).length()
		if d > 3.3: return null
		if Vector2(u - 1.0, v - 1.1).length() < 0.9: return M[0]
		if d < 0.8: return M[4]
		return M[1] if d < 2.4 else (M[2] if u + v > -1.0 else M[3]), 1.5)
	var gleuf := H.wand("z", Rect2(-3, -2, 6, 4), func(u: float, v: float):
		if H.rondvak(Vector2(u, v), Vector2.ZERO, Vector2(2.6, 1.3), 0.6) > 0.0: return null
		return Q[4] if absf(v) < 0.5 and absf(u) < 1.6 else Color("#D9D3DE"), 0.5)
	var bak := H.wand("z", Rect2(-4, -2, 8, 4), func(u: float, v: float):
		if H.rondvak(Vector2(u, v), Vector2.ZERO, Vector2(3.1, 1.4), 0.7) > 0.0: return null
		return Color("#D9D3DE") if absf(v) > 0.8 or absf(u) > 2.5 else Q[4], 1.0)
	# de hoorn aan de haak, links; op beeld 1 springt hij op
	var hoorn_ := H.wand("z", Rect2(-5, -2, 10, 24), func(u: float, v: float):
		var q := Vector2(u, v - 10.0).rotated(-0.16 if k == 1 else 0.0) + Vector2(0, 10.0)
		for e: float in [2.6, 17.4]:
			if H.rondvak(q, Vector2(0.9, e), Vector2(2.9, 2.5), 1.4) <= 0.0: return Q[1] if q.x < 2.7 else M[2]
		if H.rondvak(q, Vector2(-1.0, 10.0), Vector2(1.25, 7.6), 1.0) <= 0.0: return Q[0] if q.x > -1.0 else Q[1]
		return null, 2.0)
	var haak := H.wand("z", Rect2(-4, -2, 8, 4), func(u: float, v: float):
		return M[2] if (absf(v) < 0.7 and absf(u) < 3.0) or (u < -2.0 and absf(u + 2.4) < 0.7 and v > 0.0 and v < 1.8) else null, 1.0)
	# het krulsnoer: van de onderkant van de hoorn met een boog naar de kast, in lichte en donkere windingen
	var t := Penseel.new(44, 40)
	var boog := Curve2D.new()
	var bij := Vector2(0, -5) if k == 1 else Vector2.ZERO
	boog.add_point(Vector2(5, 4) + bij, Vector2.ZERO, Vector2(0, 20))
	boog.add_point(Vector2(32, 13), Vector2(1, 17), Vector2.ZERO)
	var lang := boog.get_baked_length()
	var w := 0.0
	while w < lang:
		var m := boog.sample_baked(w)
		var r := (boog.sample_baked(minf(lang, w + 1.0)) - boog.sample_baked(maxf(0.0, w - 1.0))).normalized().orthogonal()
		var even := int(w / 2.0) % 2 == 0
		t.st([[m.x - r.x * 1.7, m.y - r.y * 1.7], [m.x + r.x * 1.7, m.y + r.y * 1.7]], 1.5, [Q[0], Q[2]], {"toon": 0 if even else 1, "glad": true, "lijn": false})
		w += 1.0
	var snoer := Art.Plaat.new(H.omlijn(t.klaar(false), 0.72), 0, 0)
	var lagen := [[kast, 0, 0], [snoer, -31, -12], [haak, -20, -34 - 10], [schijf, -6 + 2, 3 - 20 + 1], [gleuf, -6 + 8, 3 - 39 + 4], [bak, -6, 3 - 4]]
	var dy := -3 if k == 1 else 0
	lagen.append([bel, -6 - 8, 3 - 52 - 4 + dy])
	lagen.append([bel, -6 + 8, 3 - 52 + 4 - dy])
	lagen.append([hoorn_, -24 - (1 if k == 1 else 0), -2 - 12 + (-5 if k == 1 else 0)])
	if k == 1:
		var r := Penseel.new(76, 30)
		for kant: float in [-1.0, 1.0]:
			for i in 2:
				var mid := 0.0 if kant > 0.0 else 180.0
				r.ring(38.0 + kant * 14.0, 17.0 + kant * 4.0, 13.0 + i * 6.0, 13.0 + i * 6.0, 1.6, [M[1], M[2], M[2]], {"van": mid - 34.0 - (14 if kant > 0.0 else -8), "tot": mid + 34.0 - (14 if kant > 0.0 else -8), "toon": 0, "glad": true, "lijn": false})
		lagen.append([Art.Plaat.new(H.omlijn(r.klaar(false), 0.78), -38, -17), -6, 3 - 52])
	return H.samen(lagen)

# ------------------------------------------------------------------ aan de linker wand

const BORD := Vector2(44, 26)
## Het prikbord: groot, licht en leeg. Alleen een paar spelden in de hoek en een bolletje rood draad aan een haakje.
static func bord1(_p := {}) -> Art.Plaat:
	var n := BORD
	var plaat := H.wand("x", Rect2(0, 0, n.x, n.y), func(u: float, v: float):
		var d := minf(minf(u, n.x - u), minf(v, n.y - v))
		if d < 1.8:
			if d < 0.5: return H.HONING[3]
			return H.HONING[2] if (v < 1.8 or u > n.x - 1.8) else H.HONING[1]
		if d < 2.4 and (v > n.y - 2.4 or u < 2.4): return H.HONING[2].lerp(H.CREME[3], 0.5)
		var r := Ruis.punt(int(u * 2.0), int(v * 2.0), 6)
		var k := Color("#F8E6C4")
		if Ruis.wolk(u, v, 9.0, 3) > 0.60: k = Color("#F4DFB8")
		if r < 0.05: return k.lerp(H.HONING[2], 0.35)
		if r > 0.97: return k.lerp(WIT[0], 0.6)
		return k, 1.0)
	var t := Penseel.new(40, 30)
	for q: Array in [[6, 5, H.KORAAL], [11, 8, Palet.GEEL], [15, 5, P]]:
		t.st([[q[0], q[1]], [q[0] - 1, q[1] + 3]], 1.0, [Color("#B9A58C")], {"toon": 0, "glad": true, "lijn": false})
		t.ov(q[0], q[1], 1.7, 1.7, [q[2][0], q[2][1], q[2][2]], {"toon": 1})
	return H.samen([[plaat, 0, 0], [Art.Plaat.new(t.klaar(), 0, 0), -26, -43]])

## Het opklapbed aan twee kettingen. beeld 1: het staat omhoog, plat tegen de wand, en je ziet de latten.
static func bed(p := {}) -> Array:
	var v: Array = []
	const L := 36
	if int(p.get("beeld", 0)) == 1:
		Vorm.bx(v, 1, 9, 0, 3, 17, L, H.HONING[3])
		for z in range(2, L - 2, 5): Vorm.bx(v, 4, 11, z, 1, 13, 3, H.HONING[1])
		for z in [0, L - 1]: Vorm.bx(v, 4, 9, z, 1, 17, 1, H.HONING[2])
		Vorm.bx(v, 4, 25, 0, 1, 1, L, H.HONING[1])
		Vorm.bx(v, 4, 9, 0, 1, 1, L, H.HONING[2])
		for z in range(4, 30): if z % 7 < 4: Vorm.bx(v, 1, 26, z, 2, 1, 1, LAPJES[z / 7 % 6])
		return v
	Vorm.bx(v, 0, 8, 0, 17, 2, L, H.HONING[2])                                # het raam
	Vorm.bx(v, 16, 8, 0, 1, 3, L, H.HONING[1])
	Vorm.bx(v, 1, 10, 1, 15, 2, L - 2, WIT[1])                                 # de matras
	Vorm.ell(v, 8, 13.0, 5.5, 6.4, 1.9, 3.6, WIT[0], {"e": 2.6})
	for x in range(0, 18):                                                     # de lapjesdeken
		for z in range(11, L):
			var nr := Ruis.heel(x / 5, z / 5, 4) % 6
			var bult := 1 if Ruis.wolk(x, z, 9.0, 2) > 0.52 and x in range(3, 15) else 0
			var k: Color = LAPJES[nr]
			if x % 5 == 0 or z % 5 == 0: k = k.darkened(0.08)
			if x < 17: Vorm.bx(v, x, 12, z, 1, 1 + bult, 1, k)
			else: for y in range(6 + Ruis.heel(z / 3, 1, 3) % 2, 13): v.append({"x": 17, "y": y, "z": z, "k": (LAPJES[3] if z / 5 == 7 else LAPJES[Ruis.heel(3 + (12 - y) / 5, z / 5, 4) % 6]).darkened(0.08 if z % 5 == 0 or (12 - y) % 5 == 4 else 0.0)})
	for x in range(0, 17): Vorm.bx(v, x, 12, 9, 1, 2, 2, LAPJES[3])            # omgeslagen
	return v

## Het bed met zijn twee kettingen: die zijn te dun voor blokjes.
static func bedplaat(p := {}) -> Art.Plaat:
	var lijst := [[H.met_schaduw(bed(p), null, [1.0], Vector2i(0, -99)), 0, 0]]
	if int(p.get("beeld", 0)) == 1: return Art.bak(bed(p))
	for z: int in [1, 34]:
		var van := Vector2(2.0 * (16 - z), 16 + z - 23)
		var tot := Vector2(2.0 * (0 - z), z - 50)
		var img := H.doek(40, 50)
		var hoek := Vector2(minf(van.x, tot.x) - 3.0, minf(van.y, tot.y) - 3.0)
		for i in 41:
			var q := van.lerp(tot, i / 40.0) - hoek
			var schakel := i % 4 < 2
			H.px(img, int(q.x), int(q.y), H.MESSING[1] if schakel else H.MESSING[3])
			if schakel: H.px(img, int(q.x) + 1, int(q.y), H.MESSING[2])
		for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 0), Vector2i(0, -1)]: H.px(img, int(tot.x - hoek.x) + d.x, int(tot.y - hoek.y) + d.y, H.MESSING[2])
		lijst.append([Art.Plaat.new(H.omlijn(img, 0.62), int(hoek.x), int(hoek.y)), 0, 0])
	return H.samen(lijst)

## Een ladder die tegen de laatjes leunt, tot boven uit beeld.
static func ladder(_p := {}) -> Array:
	var v: Array = []
	const HG := 160
	for z: int in [0, 8]:
		for y in HG:
			var x := roundi(13.0 * (1.0 - y / float(HG)))
			Vorm.bx(v, x, y, z, 1, 1, 1, H.HONING[2] if y % 9 else H.HONING[3])
			Vorm.bx(v, x + 1, y, z, 1, 1, 1, H.HONING[1])
		Vorm.bx(v, 13, 0, z, 2, 1, 1, H.MESSING[3])
	for y in range(5, HG, 7):
		var x := roundi(13.0 * (1.0 - y / float(HG)))
		Vorm.bx(v, x + 1, y, 1, 1, 1, 7, H.HONING[0])
	return v

# ------------------------------------------------------------------ papier

static func _toren(v: Array, x0: int, z0: int, hoog: int, zaad: int, zwaai := 0.0, y0 := 0) -> void:
	var y := y0
	var i := 0
	while y < y0 + hoog:
		var r := Ruis.heel(i, 3, zaad)
		var dik := 1 + int(r % 5 == 0)
		var map := r % 7 in [0, 3]
		var k: Color = [H.KORAAL[1], Palet.GEEL[2], P[1], Palet.LILA[2], H.HONING[2]][(r >> 4) % 5] if map else [WIT[0], WIT[1], H.CREME[1], H.CREME[0], Palet.BLAUW[0]][(r >> 4) % 5]
		var s := float(y - y0) / hoog
		var dx := roundi(Ruis.punt(i, 7, zaad) * 2.0 - 1.0 + zwaai * s * s)
		var dz := roundi(Ruis.punt(i, 8, zaad) * 2.0 - 1.0 - zwaai * s * s * 0.5)
		Vorm.bx(v, x0 + dx, y, z0 + dz, 9, dik, 11, k)
		if map: Vorm.bx(v, x0 + dx + 8, y, z0 + dz + 3, 2, 1, 3, k.lightened(0.25))
		y += dik
		i += 1

## Een toren van papier, hoger dan jij. beeld 1 en 2: hij wiebelt.
static func stapel(p := {}) -> Art.Plaat: return H.met_schaduw(stapelvorm(p), null, [1.0], Vector2i(-6, -99))

static func stapelvorm(p := {}) -> Array:
	var v: Array = []
	var z: float = [0.0, 3.0, -3.0][int(p.get("beeld", 0))]
	_toren(v, 0, 0, 33, 5, z)
	_toren(v, 10, 3, 17, 8, z * 0.3)
	_toren(v, 2, 12, 11, 12)
	var x := roundi(z) + 2
	Vorm.cil(v, x + 2, 33, 5, 2.4, 4, H.KORAAL[1])                              # bovenop: een kopje
	Vorm.cil(v, x + 2, 36, 5, 1.5, 1, Palet.HOUT[5])
	Vorm.bx(v, x + 5, 34, 5, 1, 2, 1, H.KORAAL[2])
	return v

## Vooraan, half buiten beeld.
static func voorstapel(_p := {}) -> Array:
	var v: Array = []
	_toren(v, 0, 0, 20, 21)
	_toren(v, 12, 2, 12, 24)
	_toren(v, 11, -12, 15, 27)
	return v

# ------------------------------------------------------------------ het bureau en wat erop ligt

static func bureau(_p := {}) -> Array:
	var v: Array = []
	var C: Array = H.HONING
	Vorm.bx(v, 1, 0, 1, 19, 2, 17, C[4])
	Vorm.bx(v, 1, 2, 1, 19, 11, 17, C[2])
	for i in 2:                                                                 # laden aan de lichte kant
		for j in 2:
			var z := 2 + i * 8
			Vorm.bx(v, 20, 3 + j * 5, z, 1, 4, 7, C[1])
			Vorm.bx(v, 20, 3 + j * 5, z, 1, 1, 7, C[2])
			Vorm.bx(v, 21, 5 + j * 5, z + 3, 1, 1, 1, H.MESSING[1])
	for j in 2:                                                                 # en links
		Vorm.bx(v, 11, 3 + j * 5, 18, 8, 4, 1, C[1])
		Vorm.bx(v, 14, 5 + j * 5, 19, 2, 1, 1, H.MESSING[1])
	Vorm.bx(v, 2, 2, 18, 8, 10, 1, Color("#7D5B49"))                            # waar je knieën in passen
	Vorm.bx(v, 0, 13, 0, 22, 2, 20, C[1])
	Vorm.bx(v, 0, 13, 0, 22, 1, 20, C[3])
	for x in range(2, 20):                                                      # een petrol onderlegger met een gouden lijn
		for z in range(2, 18):
			Vorm.bx(v, x, 14, z, 1, 1, 1, H.MESSING[2] if x in [2, 19] or z in [2, 17] else P[2])
	return v

## De bureaulamp met zijn groene kap. beeld 1: aan, met een plas licht op het blad.
static func lamp(p := {}) -> Art.Plaat:
	var v: Array = []
	var aan := int(p.get("beeld", 0)) == 1
	Vorm.cil(v, 0, 0, 0, 3.0, 1, H.MESSING[2])
	Vorm.cil(v, 0, 1, 0, 1.4, 1, H.MESSING[1])
	Vorm.bx(v, 0, 2, 0, 1, 12, 1, H.MESSING[1])
	for z in range(-6, 7):
		var e := 1.0 if absi(z) < 5 else 0.74
		for x in range(-3, 4):
			for y in range(0, 4):
				var d := Vector2(x, y * 1.05).length() / (3.3 * e)
				if d <= 1.0 and d > 0.5:
					var k: Color = H.GROEN[1] if y > 1 else H.GROEN[2]
					if y == 0 and absi(z) != 6: k = H.MESSING[1]
					if aan: k = Color("#D3EAA6") if y > 1 else Color("#E9F3B4")
					v.append({"x": x, "y": 13 + y, "z": z, "k": k})
		if absi(z) < 5:
			for x in range(-2, 3): v.append({"x": x, "y": 13, "z": z, "k": Palet.LICHT if aan else H.CREME[1]})
	Vorm.bx(v, 0, 17, 0, 1, 1, 1, H.MESSING[2])
	for y in 4: v.append({"x": 1, "y": 12 - y, "z": 5, "k": H.MESSING[2] if y < 3 else H.KORAAL[2]})
	var lijst := []
	if aan: lijst.append([H.gloed(30.0, Palet.LICHT, 0.50, 0.55), 2, 6])
	lijst.append([Art.bak(v), 0, 0])
	if aan: lijst.append([H.gloed(20.0, Palet.LICHT_D, 0.34), 0, -26])
	return H.samen(lijst)

## Een dikke map met een elastiek. beeld 0, 1, 2: koraal, oker, blauw.
static func dossier(p := {}) -> Array:
	var v: Array = []
	var k: Color = [H.KORAAL[1], Palet.GEEL[3], Palet.BLAUW[3]][int(p.get("beeld", 0))]
	Vorm.bx(v, 0, 0, 0, 10, 1, 8, k.darkened(0.16))
	Vorm.bx(v, 1, 1, 1, 9, 1, 7, WIT[0])
	Vorm.bx(v, 4, 1, 2, 4, 1, 7, H.CREME[2])
	Vorm.bx(v, 0, 2, 0, 10, 1, 8, k)
	Vorm.bx(v, 10, 2, 1, 1, 1, 3, k.lightened(0.15))
	Vorm.bx(v, 2, 2, 2, 5, 1, 4, WIT[0])
	Vorm.bx(v, 8, 2, 0, 1, 1, 8, k.darkened(0.28))
	return v

## De taart op een voet. beeld 0 heel, 1 aangesneden, 2 kruimels met een vork.
static func taart(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 2.6, 1, Palet.BLAUW[1])
	Vorm.cil(v, 0, 1, 0, 1.2, 2, Palet.BLAUW[0])
	Vorm.cil(v, 0, 3, 0, 7.2, 1, WIT[0])
	if k == 2:
		for q: Array in [[-3, -2], [1, 3], [4, -1], [-1, 0], [2, -4], [-4, 3], [0, -5]]: Vorm.bx(v, q[0], 4, q[1], 1 + int(q[0] > 1), 1, 1, H.HONING[2] if q[1] % 2 else H.KORAAL[1])
		for i in 7: Vorm.bx(v, -2 + i, 4, 5 - i, 1, 1, 1, Color("#C9C4D2"))
		for z in [-3, -1]: Vorm.bx(v, 4, 4, z, 2, 1, 1, Color("#C9C4D2"))
		return v
	for y in 6:
		for x in range(-6, 7):
			for z in range(-6, 7):
				var d := Vector2(x, z).length()
				if d > 5.9: continue
				if k == 1 and x >= 0 and z >= 0 and not (x == 0 and z == 0) and absf(atan2(z, x) - PI / 4.0) < 0.62: continue
				var c: Color = [H.HONING[1], H.HONING[1], WIT[0], H.HONING[1], H.KORAAL[1], H.KORAAL[0]][y]
				if y == 3 and d > 4.9 and posmod(int(Vector2(x, z).angle() * 4.0), 3) == 0: c = H.KORAAL[1]
				if d > 4.9 and y < 3: c = [H.HONING[2], H.HONING[2], WIT[0]][y]
				v.append({"x": x, "y": 4 + y, "z": z, "k": c})
	for i in 8:
		var a := i * TAU / 8.0 + 0.4
		if k == 1 and absf(a - PI / 4.0) < 0.75: continue
		Vorm.bx(v, roundi(cos(a) * 4.2), 10, roundi(sin(a) * 4.2), 1, 1, 1, WIT[0])
	Vorm.ell(v, 0 if k == 0 else -2, 11, 0 if k == 0 else -2, 1.5, 1.5, 1.5, Palet.ROOD[2], {"e": 2.0})
	return v

# ------------------------------------------------------------------ aan de rechter wand

## De gouden hoorn van het dak, zoals je hem van binnen ziet.
static func hoorn(_p := {}) -> Art.Plaat:
	return H.wand("z", Rect2(-13, -2, 26, 14), func(u: float, v: float):
		var M: Array = H.MESSING
		for s: float in [-1.0, 1.0]:
			if H.rondvak(Vector2(u, v).rotated(s * 0.35), Vector2(s * 9.3, 2.0).rotated(s * 0.35), Vector2(2.7, 2.1), 1.2) <= 0.0: return M[1] if v > 1.6 else M[2]
		var d := Vector2(u, v + 5.5).length()
		return (M[1] if d > 11.4 else M[2]) if d < 13.0 and d > 10.0 and v > 2.0 else null, 1.5)

## De witte band boven de deur, met licht erachter.
static func lichtband(_p := {}) -> Art.Plaat:
	return H.wand("z", Rect2(0, 0, 24, 8), func(u: float, v: float):
		var d := minf(minf(u, 24.0 - u), minf(v, 8.0 - v))
		if d < 1.2: return P[2] if d < 0.6 else P[1]
		return WIT[0] if v > 3.0 else H.CREME[0], 1.0)

## Een laatje hoog in de wand. beeld 0 dicht, 1 open: er piept iets uit, 2 een hand vol papiertjes de lucht in.
static func laatje(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 0: return Art.Plaat.new(H.doek(1, 1), 0, 0)
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 11, 5, 8, P[1])
	Vorm.bx(v, 1, 4, 0, 9, 1, 7, Color("#3B5F6B"))
	Vorm.bx(v, 3, 2, 8, 5, 2, 1, H.CREME[0])
	Vorm.bx(v, 5, 1, 8, 1, 1, 1, H.MESSING[1])
	for i in 5: Vorm.bx(v, 2, 4, 1 + i, 7, 2 + i % 2, 1, WIT[i % 2])
	if k == 2:
		for q: Array in [[3, 11, 2], [7, 14, 4], [1, 16, 6], [9, 9, 7]]: Vorm.bx(v, q[0], q[1], q[2], 3, 1, 2, WIT[0])
	return Art.bak(v)

## Het onderste stuk van de deur: een ijzeren paneel met een messing greep ernaast.
static func deurpaneel(_p := {}) -> Art.Plaat:
	return H.wand("z", Rect2(0, 0, 15, 22), func(u: float, v: float):
		if v > 9.6:
			return (H.MESSING[1] if u < 2.6 else H.MESSING[3]) if u > 1.6 and u < 3.2 and v > 12.5 and v < 19.0 else null
		if v > 8.6: return P[0]
		var d := minf(minf(u, 15.0 - u), minf(v, 8.6 - v))
		if d > 2.0 and d < 2.6: return P[1] if u > 12.0 or v < 2.7 else P[4]
		return P[2] if d <= 2.0 else P[3], 0.5)

## Een duif die door het raampje naar binnen gluurt. beeld 0 er is niemand, 1 een kuifje, 2 hij kijkt, 3 hij kijkt scheef.
static func duif(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	if k == 0: return Art.Plaat.new(H.doek(1, 1), 0, 0)
	var y := 4.6 if k == 1 else 8.2
	var s := 0.5 if k == 3 else 0.0
	return H.wand("z", Rect2(3, 3, 8, 11), func(u: float, v: float):
		var q := Vector2(u - 7.0, v - y)
		for x: float in [-1.5 + s, 1.3 + s]: if absf(q.x - x) < 0.55 and absf(q.y - 0.9 - (0.6 if k == 3 and x > 0.0 else 0.0)) < 0.6: return H.OOG
		if absf(q.x - s) < 0.8 and q.y < 0.3 and q.y > -1.0: return Palet.GEEL[3]
		if q.length() < 2.9: return Color("#D3D9E8") if q.x > -0.6 else Color("#B7BFD6")
		if Vector2(q.x / 4.2, (q.y + 5.4) / 4.0).length() < 1.0: return Palet.MINT[2] if q.y > -3.3 else Color("#A6AECA")
		return null, 0.0, false)

## Stof in de baan licht: 4 beeldjes.
static func stof(p := {}) -> Art.Plaat:
	var img := H.doek(110, 130)
	var k: int = p.get("beeld", 0)
	for i in 15:
		var x := 104.0 - Ruis.punt(i, 1, 9) * 96.0
		var y := (Ruis.punt(i, 2, 9) * 120.0 - k * 1.5)
		var aan := (i + k) % 4
		if aan == 3: continue
		var q := Vector2i(int(x + sin(k * TAU / 4.0 + i) * 1.6), int(y + 4))
		H.px(img, q.x, q.y, Color(1, 0.98, 0.88, 0.85 if aan == 1 else 0.5))
	return Art.Plaat.new(img, -55, -130)
