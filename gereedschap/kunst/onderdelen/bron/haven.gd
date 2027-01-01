# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dingen van de kade, het hotel en de post (Bron, verhaal 1). (0, 0) = het midden van waar het ding de grond raakt.
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const V := Vector3.ZERO

static func vat(m := 1.0) -> Object:
	var v := T7.Vat.new()
	v.maat = m
	return v

# ------------------------------------------------------------------ brood voor de overkant

static func _vlecht(q: Vector3, _n: Vector3) -> Variant:
	var a := atan2(q.z, q.x) * 7.0
	var r := floori(q.y / 1.25)
	if q.y > 5.4: return ["riet_d", 3] if fposmod(a * 1.4 + q.y, 1.6) < 0.5 else ["riet", 2]
	return 1 if posmod(floori(a) + r, 2) == 0 else -1

static func _mand(v: Object, m := V, k := 1.0) -> void:
	v.draai(m, [[0, 0.2], [5.4 * k, 0.1], [6.9 * k, 5.6 * k], [7.3 * k, 6.4 * k], [6.5 * k, 6.5 * k], [0, 5.2 * k]], "riet", "mand", {"rond": 0.3, "kl": _vlecht})

static func _ruit(q: Vector3, _n: Vector3) -> Variant:
	var a := fposmod(q.x + 20.3, 3.4) < 0.75
	var c := fposmod(q.z + 20.3, 3.4) < 0.75
	return ["doek_r", 3] if a != c else (["doek_r", 4] if a and c else 0)

static func _brood(v: Object, m: Vector3, hoek: float, soort := 0) -> void:
	var b := Basis(Vector3.UP, hoek)
	if soort == 1:                                                  # krenten: rond, met stipjes
		v.bol(m, Vector3(2.9, 2.1, 2.9), "brood", "b%d" % v.vormen.size(), {"kl": func(q: Vector3, n: Vector3) -> Variant: return ["krent", 3] if n.y > -0.1 and Ruis.punt(floori(q.x * 1.7 + 41), floori(q.z * 1.7 + 47), 11) < 0.26 else 0})
		return
	var k := "brood" if soort == 0 else "brood_d"
	v.bol(m, Vector3(4.2, 2.1, 2.3), k, "b%d" % v.vormen.size(), {"as": b, "kl": func(q: Vector3, n: Vector3) -> Variant: return -2 if n.y > 0.45 and fposmod(q.x + q.z * 0.5 + 10.0, 2.1) < 0.62 and absf(q.x) < 3.3 else 0})

## hoog: 0 een mand, 1 er ligt nog een laag op; open: 0 doek eroverheen, 1 doek opgetild.
static func broodmand(hoog: int, open: int) -> Art.Plaat:
	var v := vat(0.94)
	_mand(v)
	var top := 6.0 + hoog * 3.6
	if hoog == 1:
		for i in 7: _brood(v, Vector3(cos(i * 0.9) * 4.6, 6.4, sin(i * 0.9) * 4.6), i * 0.9 + 1.5, [0, 2, 0, 1, 0, 2, 1][i])
	if open == 0:
		v.bol(Vector3(0, top, 0), Vector3(7.7, 3.5, 7.7), "doek", "doek", {"kl": _ruit})
		for i in 7: v.bol(Vector3(cos(i * 0.9 + 0.3) * 6.4, top - 1.0 - 0.5 * (i % 2), sin(i * 0.9 + 0.3) * 6.4), Vector3(2.0, 2.3, 2.0), "doek", "doek", {"vloei": 1.2, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["doek_r", 4] if q.y < -1.1 and q.y > -1.8 else 0})
	else:
		for i in 6: _brood(v, Vector3(cos(i * 1.05) * 3.9, top + 0.4 + 0.5 * (i % 2), sin(i * 1.05) * 3.9), i * 1.05 + 1.3, [0, 1, 2, 0, 1, 0][i])
		_brood(v, Vector3(0.4, top + 2.4, 0.4), -0.7, 0)
		_brood(v, Vector3(-2.0, top + 2.0, 2.4), 0.5, 2)
		for i in 5: v.bol(Vector3(-5.6 + i * 1.5, top + 0.6 - 0.3 * (i % 2), -3.0 - i * 1.1), Vector3(2.1, 1.6, 2.1), "doek", "doek", {"vloei": 1.0, "kl": _ruit})
	return B.op_grond(v.klaar(), -2.0, 0.5, 15.0, 6.5)

## De berg van het hoofdstukje erna: drie manden en zakken brood, een doek erover.
static func broodberg() -> Art.Plaat:
	var l := [[broodmand(1, 0), -17, -3], [broodmand(1, 1), 14, -8], [broodmand(0, 0), 2, 7]]
	return B.stapel(l)

# ------------------------------------------------------------------ boeken

## Een dik boek, dicht, plat neer; `k` = de kaft, met een goudkleurig vlak op de voorkant.
static func _boek(v: Object, m: Vector3, r: Vector3, k: String, g: String, hoek := 0.0) -> void:
	var b := Basis(Vector3.UP, hoek)
	v.doos(m, r, k, g, {"rond": 0.35, "as": b, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(q.y) < r.y - 0.5 and q.x > -r.x + 0.9 and (n.x > 0.5 or n.z > 0.5 or n.z < -0.5): return ["blad", 2 if posmod(floori(q.y * 2.0), 2) == 0 else 4]
		if n.y > 0.7:
			if absf(q.x) < r.x * 0.52 and absf(q.z) < r.z * 0.30: return ["goud", 2]
			if absf(absf(q.x) - r.x + 1.1) < 0.28 or absf(absf(q.z) - r.z + 1.1) < 0.28: return ["goud", 4]
		return 0})

static func boek(k: String, touw := false) -> Art.Plaat:
	var v := vat(0.80)
	_boek(v, Vector3(0, 1.5, 0), Vector3(6.2, 1.5, 4.8), k, "boek", 0.0)
	if touw: v.draad([Vector3(-6.0, 2.6, 2.0), Vector3(-8.6, 2.0, 3.6), Vector3(-10.5, 0.5, 2.2), Vector3(-13.0, 0.4, 3.0)], 0.5, "touw", "touw")
	return B.op_grond(v.klaar(), -2.0, 1.0, 12.5, 5.5)

## Opengeslagen: twee bladen die bol naar de rug lopen, met grijze regeltjes en een leeslint.
static func boek_open(k: String, touw := false) -> Art.Plaat:
	var v := vat(0.80)
	v.T = Transform3D(Basis(Vector3.UP, PI / 4), V)
	v.doos(Vector3(0, 0.5, 0), Vector3(8.0, 0.5, 5.4), k, "kaft", {"rond": 0.25})
	for s: float in [-1.0, 1.0]:
		v.eigen(Vector3(s * 3.9, 1.0, 0), func(q: Vector3) -> float:
			var t := clampf((q.x * s + 3.7) / 7.4, 0.0, 1.0)
			var h := 0.35 + 1.5 * sin(minf(t * 2.4, PI)) * (1.0 - t * 0.35)
			var d := Vector2(maxf(absf(q.x) - 3.6, 0.0), maxf(absf(q.z) - 4.8, 0.0)).length()
			return (maxf(absf(q.y) - h, 0.0) + d) * 0.55 + (minf(maxf(absf(q.y) - h, maxf(absf(q.x) - 3.6, absf(q.z) - 4.8)), 0.0)) * 0.55 - 0.05, 7.0, "blad", "blad%d" % int(s), {"kl": func(q: Vector3, n: Vector3) -> Variant:
			if n.y < 0.5: return -1
			if absf(q.x) < 2.7 and absf(q.z) < 3.8 and fposmod(q.z + 10.0, 1.5) < 0.5 and (q.x * s < 1.6 or posmod(floori(q.z), 3) != 0): return ["inkt", 1]
			return 0})
	v.staf(Vector3(0.1, 1.5, 4.6), Vector3(0.6, 0.5, 7.4), 0.45, 0.4, "rood", "lint")
	if touw:
		v.T = Transform3D.IDENTITY
		v.draad([Vector3(-4.5, 1.6, -6.0), Vector3(-8.0, 1.4, -5.0), Vector3(-10.5, 0.5, -2.2), Vector3(-13.0, 0.4, -1.0)], 0.5, "touw", "touw")
	return B.op_grond(v.klaar(), -1.0, 1.5, 15.0, 6.5)

## De kist onder de bank van Otter, vol havenboeken met dezelfde kaft.
static func kist() -> Art.Plaat:
	var v := vat(0.92)
	v.eigen(Vector3(0, 3.6, 0), func(q: Vector3) -> float:
		var o := q.abs() - Vector3(9.0, 3.6, 5.6)
		var buiten := minf(maxf(o.x, maxf(o.y, o.z)), 0.0) + o.max(V).length()
		var i := (q - Vector3(0, 1.2, 0)).abs() - Vector3(8.2, 3.6, 4.8)
		return maxf(buiten, -maxf(i.x, maxf(i.y, i.z))) * 0.9 - 0.05, 12.0, "hout_d", "kist", {"kl": func(q: Vector3, n: Vector3) -> Variant: return -1 if absf(fposmod(q.y + 20.0, 2.4) - 0.2) < 0.22 and n.y < 0.5 else (1 if n.y > 0.7 else 0)})
	for s: float in [-1.0, 1.0]: v.doos(Vector3(s * 7.0, 3.6, 5.75), Vector3(0.7, 3.5, 0.3), "ijzer", "band")
	for i in 7:
		var x := -6.9 + i * 2.25
		var h := [4.2, 4.7, 4.0, 4.9, 4.3, 4.6, 3.9][i] as float
		v.doos(Vector3(x, h * 0.5 + 2.9, 0.0), Vector3(0.95, h * 0.5 + 1.0, 4.2), "kaft", "b%d" % i, {"rond": 0.3, "hoek": Vector3(0, 0, 0.10 if i == 4 else 0.0), "kl": func(q: Vector3, n: Vector3) -> Variant:
			if n.y > 0.7 and absf(q.x) < 0.62: return ["blad", 3]
			return ["goud", 3] if n.z > 0.6 and absf(q.y - 1.2) < 0.3 else 0})
	return B.op_grond(v.klaar(), -3.0, 2.0, 20.0, 8.0)

# ------------------------------------------------------------------ koffers van gasten

## Een open koffer: 0 sokken, 1 een wekker tussen de sokken, 2 nog meer sokken, 3 vol verrekijkers.
static func koffer_open(n: int) -> Art.Plaat:
	var v := vat(0.92)
	v.T = Transform3D(Basis(Vector3.UP, PI / 4), V)
	var k: String = ["bruin", "blauw_d", "stof_r", "groen_d"][n]
	v.eigen(Vector3(0, 2.6, 0), func(q: Vector3) -> float:
		var o := q.abs() - Vector3(7.6, 2.2, 4.6)
		var d := minf(maxf(o.x, maxf(o.y, o.z)), 0.0) + o.max(V).length() - 0.5
		var i := (q - Vector3(0, 1.4, 0)).abs() - Vector3(7.3, 2.9, 4.3)
		return maxf(d, -maxf(i.x, maxf(i.y, i.z))) * 0.9, 10.5, k, "bak", {"kl": func(q: Vector3, nn: Vector3) -> Variant:
		if nn.y < 0.6 and absf(absf(q.x) - 4.6) < 0.6: return ["hout_d", 3]
		return ["goud", 3] if absf(q.x) < 1.0 and absf(q.y - 1.6) < 0.7 and nn.z > 0.4 else (["doek", 4] if Vector2(maxf(absf(q.x) - 7.0, 0.0), maxf(absf(q.z) - 4.0, 0.0)).length() == 0.0 else 0)})
	v.doos(Vector3(0, 8.6, -6.2), Vector3(7.9, 0.7, 4.9), k, "deksel", {"rond": 0.5, "hoek": Vector3(1.30, 0, 0), "kl": func(q: Vector3, nn: Vector3) -> Variant: return ["doek", 3 if posmod(floori(q.x * 0.9) + floori(q.z * 0.9), 2) == 0 else 4] if nn.z > 0.2 and absf(q.x) < 6.9 and absf(q.z) < 3.9 else 0})
	v.doos(Vector3(0, 3.0, 0), Vector3(7.0, 0.6, 4.0), "doek", "voering", {"rond": 0.3})
	if n == 3:
		for i in 7:
			var m := Vector3(-5.2 + (i % 4) * 3.5 + (1.6 if i > 3 else 0.0), 4.6 + (1.5 if i > 3 else 0.0), -1.8 + (i % 2) * 3.0 - (1.0 if i > 3 else 0.0))
			for s: float in [-0.9, 0.9]: v.bus(m + Vector3(s, 0, 0), 1.6, 1.0, 1.15, "nacht", "kijk%d%d" % [i, int(s * 10)], {"as": Basis(Vector3.RIGHT, 1.0), "rond": 0.15, "kl": func(q: Vector3, nn: Vector3) -> Variant: return ["water", 2] if q.y > 1.3 and Vector2(q.x, q.z).length() < 0.8 else 0})
		return B.op_grond(v.klaar(), -2.0, 1.0, 21.0, 8.0)
	var sok := ["stof_r", "geel", "blauw", "groen", "paars", "oranje", "roze", "mint"]
	for i in (9 if n == 2 else 7):
		var a := i * 2.4 + n
		var m := Vector3(cos(a) * (2.0 + i * 0.52), 4.3 + 0.5 * (i % 3) + (1.3 if n == 2 and i > 5 else 0.0), sin(a) * (1.2 + i * 0.26))
		var h := Vector3(cos(a * 1.7), 0.25, sin(a * 1.7)).normalized()
		var c: String = sok[posmod(i * 3 + n, 8)]
		var c2: String = sok[posmod(i * 3 + n + 2, 8)]
		var streep := func(q: Vector3, _n: Vector3) -> Variant: return [c2, 3] if fposmod((q - m).dot(h) + 20.0, 1.7) < 0.7 else 0
		v.staf(m - h * 1.8, m + h * 1.6, 1.05, 1.1, c, "sok%d" % i, {"kl": streep})
		v.staf(m + h * 1.6, m + h * 1.6 + Vector3(-h.z, 0.2, h.x) * 2.1, 1.1, 0.95, c, "sok%d" % i, {"vloei": 0.5})
	if n == 1:
		v.bus(Vector3(0.6, 6.6, 1.2), 1.0, 2.9, 2.9, "rood", "wekker", {"as": Basis(Vector3.RIGHT, PI / 2 - 0.5), "rond": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant:
			var r := Vector2(q.x, q.z).length()
			if q.y < 0.6 or r > 2.3: return 0
			if (absf(q.x) < 0.3 and q.z < 0.2 and q.z > -1.8) or (absf(q.z) < 0.3 and q.x > -0.2 and q.x < 1.3): return ["inkt", 5]
			return ["vel", 2]})
		for s: float in [-1.0, 1.0]: v.bol(Vector3(0.6 + s * 1.9, 9.1, 0.2), Vector3(1.3, 1.0, 1.1), "goud", "belletje%d" % int(s))
	return B.op_grond(v.klaar(), -2.0, 1.0, 21.0, 8.0)

# ------------------------------------------------------------------ post en papier

## Een plat papier op de grond of op tafel. f(q) geeft de tekening: q.x naar rechts, q.y omhoog, in maten van het papier (-1 tot 1).
static func _vel(v: Object, m: Vector3, bx: float, bz: float, stof: String, g: String, hoek: float, f := Callable(), krul := 0.0) -> void:
	v.doos(m, Vector3(bx, 0.28, bz), stof, g, {"rond": 0.1, "as": Basis(Vector3.UP, hoek) * Basis(Vector3.BACK, krul), "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y < 0.5 or not f.is_valid(): return 0
		return f.call(Vector2(q.x / bx, -q.z / bz))})

const PLAT := PI / 4                                                  ## zo ligt iets recht voor je neus

static func envelop(soort: int, open: int) -> Art.Plaat:
	var v := vat(0.74)
	var stof: String = ["creme", "vel", "etiket"][soort]
	if soort == 2:                                                     # het afgescheurde etiket van een viskist, met potlood
		v.eigen(Vector3(0, 0.3, 0), func(q: Vector3) -> float:
			var r := Vector2(q.x + q.z, q.x - q.z) * 0.7071             # recht voor je
			var rafel := 0.55 * (Ruis.vlek(floori(r.x * 2.0) + 30, floori(r.y * 2.0) + 30, 2, 4) - 0.5)
			return (maxf(maxf(absf(r.x) - 4.3 + rafel, absf(r.y) - 6.4 + rafel * 1.6), absf(q.y) - 0.3)) * 0.6, 9.0, stof, "etiket", {"kl": func(q: Vector3, n: Vector3) -> Variant:
			if n.y < 0.5: return 0
			var r := Vector2(q.x - q.z, -(q.x + q.z)) * 0.7071
			if Vector2((r.x + 2.6) / 2.3, (r.y - 1.6) / 1.15).length() < 1.0 or (r.x > -0.6 and r.x < 0.9 and absf(r.y - 1.6) < (r.x + 0.9) * 0.7): return ["blauw_d", 3]
			if r.y < -0.2 and absf(r.x) < 5.0 and fposmod(r.y + 10.0, 1.3) < 0.42: return ["inkt", 2]
			return ["stof_r", 2] if r.y > 3.3 else 0})
		return B.op_grond(v.klaar(), -1.0, 0.8, 10.0, 4.6)
	_vel(v, Vector3(0, 0.3, 0), 6.6, 4.3, stof, "brief", PLAT, func(q: Vector2) -> Variant:
		if open == 1: return 0
		var flap := q.y - (absf(q.x) * 1.25 - 0.25)
		if absf(flap) < 0.12: return -2                                # de vouw van de flap
		if soort == 1 and q.y < -0.35 and absf(q.x) < 0.5 and fposmod(q.y * 4.0, 1.0) < 0.4: return ["inkt", 1]
		return 0)
	if open == 1:                                                      # de flap staat omhoog, en de brief steekt eruit
		v.T = Transform3D(Basis(Vector3.UP, PLAT), V)
		v.plaat(Vector3(0, 0.6, -4.2), [[-6.4, 0], [6.4, 0], [0.8, 4.2], [-0.8, 4.2]], 0.22, stof, "flap", {"toon": -1, "hoek": Vector3(-0.5, 0, 0)})
		v.doos(Vector3(0, 0.95, -2.6), Vector3(5.6, 0.2, 4.6), "blad", "brief2", {"rond": 0.08, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["inkt", 1] if n.y > 0.5 and q.z < 0.8 and q.z > -3.4 and absf(q.x) < 4.2 and fposmod(q.z + 10.0, 1.4) < 0.45 else 0})
		v.doos(Vector3(0, 1.0, 2.0), Vector3(6.5, 0.3, 2.3), stof, "voor", {"rond": 0.1})
		v.T = Transform3D.IDENTITY
	elif soort == 0:                                                   # een gouden lakzegel met een luifel
		v.bol(Vector3(0.5, 0.7, 0.5), Vector3(1.9, 0.7, 1.9), "goud", "zegel", {"kl": func(q: Vector3, n: Vector3) -> Variant: return -2 if n.y > 0.5 and absf((q.x + q.z) * 0.7071 + 0.1) < 0.4 and absf(q.x - q.z) < 1.5 else 0})
	else:                                                              # het stempel van het stadhuis
		v.ring(Vector3(3.9, 0.62, -0.8), 1.5, 0.34, "blauw_d", "stempel")
		v.bol(Vector3(3.9, 0.62, -0.8), Vector3(0.6, 0.3, 0.6), "blauw_d", "stempel")
	return B.op_grond(v.klaar(), -1.0, 0.8, 14.5, 5.6)

## Het foldertje van de snackbar: groen, met een bakje friet erop. n = 0 tot 3: het dwarrelt; 4 = het ligt.
static func folder(n: int) -> Art.Plaat:
	var v := vat(0.72)
	var teken := func(q: Vector2) -> Variant:
		if q.y > 0.55 and absf(q.x) < 0.75: return ["room", 2]
		if Vector2(q.x * 1.1, q.y + 0.35).length() < 0.34: return ["geel", 2] if q.y > -0.32 else ["rood", 3]
		if absf(q.y - 0.28) < 0.09 and absf(q.x) < 0.6: return ["monster_d", 4]
		return 0
	var h: Vector3 = [Vector3(0.5, 0, 0.3), Vector3(0.1, 0, -0.5), Vector3(-0.5, 0, -0.1), Vector3(-0.1, 0, 0.5), V][n]
	v.T = Transform3D(Basis.from_euler(h), Vector3(0, 0.4 if n == 4 else 5.0, 0))
	_vel(v, V, 3.9, 5.0, "monster", "folder", PLAT, teken, [0.25, -0.2, 0.2, -0.25, 0.0][n])
	var p: Art.Plaat = v.klaar()
	return B.op_grond(p, -1.0, 0.6, 10.0, 5.0) if n == 4 else p

## Een poot in een mouw, met een stuk schort, die van links het foldertje aangeeft. n: 0 met foldertje, 1 leeg (het is losgelaten). (0, 0) = de rand van de deur; alles links daarvan valt weg.
static func hand(n: int) -> Art.Plaat:
	var v := vat(0.9)
	var r := B.RECHTS
	v.staf(-r * 4.0 + Vector3(0, 4.0, 0), r * 6.0 + Vector3(0, 6.2, 0), 2.7, 2.3, "blauw", "mouw", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["wit", 3] if fposmod((q.x - q.z) * 0.7071 + 20.0, 2.6) < 1.1 else 0})
	v.staf(r * 6.0 + Vector3(0, 6.2, 0), r * 7.0 + Vector3(0, 6.4, 0), 2.6, 2.6, "wit", "boord")
	v.bol(r * 9.2 + Vector3(0, 6.9, 0), Vector3(2.6, 2.1, 2.6), "bruin", "poot")
	v.staf(r * 9.4 + Vector3(0, 8.0, 0), r * 11.6 + Vector3(0, 8.3, 0), 0.9, 0.8, "bruin", "poot", {"vloei": 0.4})
	for i in 3: v.staf(r * 10.0 + Vector3(0, 6.9 - i * 0.9, 0) + B.VOOR * 0.8, r * (11.9 - i * 0.4) + Vector3(0, 6.7 - i * 1.0, 0) + B.VOOR * 0.8, 0.8, 0.7, "bruin", "poot", {"vloei": 0.3})
	v.plaat(-r * 2.0 + Vector3(0, 0.0, 0) - B.VOOR * 2.6, [[-4.0, -9.0], [5.2, -9.0], [4.6, 3.0], [2.4, 9.0], [-4.0, 9.0]], 0.5, "doek", "schort", {"as": Basis(Vector3.UP, PLAT), "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["monster", 3] if fposmod(q.x + 20.0, 3.0) < 1.3 else 0})
	var p: Art.Plaat = v.klaar()
	if n == 0: p = B.stapel([[folder(1), roundi(13.5 * 2.55), -6], [p, 0, 0]])
	return B.snij(p, func(x: int, _y: int) -> bool: return x < -6)

## Het vel van Meeuw op zijn paal: 0 recht, 1 scheef (*Toeval.*), met een punaise. Het hangt op de kant van de paal die je ziet; (0, 0) = het midden van het vel.
static func vel_op_paal(n: int) -> Art.Plaat:
	var img := Image.create_empty(19, 24, false, Image.FORMAT_RGBA8)
	var c := Vector2(9.5, 12.0)
	var h := [0.0, 0.16][n] as float
	for y in 24: for x in 19:
		var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-h)
		if absf(q.x) > 6.6 or absf(q.y) > 9.2: continue
		var k := Color("#FBF5E4") if q.x > -4.5 else Color("#E6DCCB")
		if q.y > 7.6 and q.x > 4.2: k = Color("#D6CAB8")               # een omkrullende hoek
		elif n == 0 and y >= 6 and y <= 18 and y % 2 == 0 and x >= 5: k = Color("#6B6474") if x < 6 + [7, 5, 8, 4, 7, 6, 3][(y - 6) / 2] else k
		elif n == 1 and absf(q.y) < 1.3 and absf(q.x) < 4.2: k = Color("#5B5566")
		img.set_pixel(x, y, k)
	for y in 24: for x in 19:
		if img.get_pixel(x, y).a > 0.0: continue
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var w := Vector2i(x, y) + o
			if w.x >= 0 and w.y >= 0 and w.x < 19 and w.y < 24 and img.get_pixelv(w).a == 1.0 and img.get_pixelv(w) != Color("#6E5B52"):
				img.set_pixel(x, y, Color("#6E5B52"))
				break
	for q: Array in [[9, 3, "#D65C58"], [10, 3, "#E98B82"], [9, 4, "#A5444A"], [10, 4, "#C9524F"]]: img.set_pixel(q[0] + n, q[1], Color(q[2]))
	return Art.Plaat.new(img, -9, -12)

# ------------------------------------------------------------------ de rode draad

## Een klos met rode draad die afrolt; (0, 0) = waar hij ligt. De draad loopt naar links weg.
static func klos(n: int) -> Art.Plaat:
	var v := vat(0.82)
	var as_ := Basis(B.VOOR, PI / 2)                                    # de as ligt van links naar rechts
	var d := n * TAU / 12.0
	for s: float in [-1.0, 1.0]: v.bus(Vector3(0, 4.0, 0) + B.RECHTS * 4.0 * s, 0.7, 4.0, 4.0, "klos", "schijf%d" % int(s), {"as": as_, "rond": 0.3, "kl": func(q: Vector3, nn: Vector3) -> Variant:
		var r := Vector2(q.x, q.z)
		if r.length() < 1.0: return ["hout_d", 5]
		return -1 if absf(r.rotated(d).y) < 0.5 and r.length() < 3.3 else 0})
	v.bus(Vector3(0, 4.0, 0), 3.4, 3.1, 3.1, "draad", "draad", {"as": as_, "rond": 0.6, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -2 if fposmod(q.y + atan2(q.z, q.x) * 0.2 + d * 0.3 + 10.0, 1.15) < 0.4 else 0})
	v.draad([B.VOOR * 2.6 + Vector3(0, 2.2, 0), B.VOOR * 4.0 + Vector3(0, 0.5, 0) - B.RECHTS * 1.0, B.VOOR * 3.4 + Vector3(0, 0.4, 0) - B.RECHTS * 5.5, B.VOOR * 5.0 + Vector3(0, 0.4, 0) - B.RECHTS * 9.5, B.VOOR * 3.6 + Vector3(0, 0.4, 0) - B.RECHTS * 13.0], 0.5, "draad", "eind")
	return B.op_grond(v.klaar(), -1.0, 1.0, 13.0, 4.5)

# ------------------------------------------------------------------ friet

static func friet(groen: bool) -> Art.Plaat:
	var v := vat(0.66)
	v.draai(V, [[0, 0.1], [3.4, 0.0], [5.0, 5.6], [5.4, 6.0], [4.6, 6.2], [0, 5.4]], "wit", "bak", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["rood", 3] if posmod(floori(atan2(q.z, q.x) * 3.2 + 30), 2) == 0 else 0})
	for i in 13:
		var a := i * 2.4
		var r := 0.9 + 0.27 * i
		v.staf(Vector3(cos(a) * r * 0.8, 4.6, sin(a) * r * 0.8), Vector3(cos(a) * r * 1.35, 9.4 + 1.9 * Ruis.punt(i, 3, 2), sin(a) * r * 1.35), 0.95, 0.9, "monster" if groen else "geel", "f%d" % i, {"toon": [0, -1, 1][i % 3]})
	return B.op_grond(v.klaar(), -1.0, 0.5, 8.0, 3.6)

static func frietje(n: int) -> Art.Plaat:
	var v := vat(0.66)
	var h := n * 0.8 + 0.3
	v.staf(Vector3(cos(h), sin(h), -cos(h)) * 2.6, -Vector3(cos(h), sin(h), -cos(h)) * 2.6, 0.95, 0.95, "monster", "f")
	return v.klaar()

# ------------------------------------------------------------------ het mandje van Enzo

## Een mandje aan een hengsel met twee brieven erin; (0, 0) = waar zijn poten het hengsel vasthouden.
static func mandje() -> Art.Plaat:
	var v := vat(0.74)
	v.T = Transform3D(Basis.IDENTITY, Vector3(0, -12.6, 0))
	_mand(v, V, 0.72)
	for i in 12:
		var a := PI * i / 12.0
		var b := PI * (i + 1) / 12.0
		v.staf(B.RECHTS * cos(a) * 4.9 + Vector3(0, 4.4 + sin(a) * 7.8, 0), B.RECHTS * cos(b) * 4.9 + Vector3(0, 4.4 + sin(b) * 7.8, 0), 0.6, 0.6, "riet_d", "hengsel", {"vloei": 0.1})
	v.doos(Vector3(0.6, 5.4, -0.6), Vector3(2.8, 2.6, 0.3), "vel", "brief1", {"hoek": Vector3(0.1, PLAT, 0.14), "rond": 0.1})
	v.doos(Vector3(1.6, 4.8, 0.6), Vector3(2.6, 2.4, 0.3), "creme", "brief2", {"hoek": Vector3(0.1, PLAT, -0.18), "rond": 0.1, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["roze", 3] if posmod(floori(q.x * 1.2 + q.y * 1.2 + 30), 3) == 0 else 0})
	return v.klaar()

static func dingen() -> Dictionary:
	var d := {"mand#dicht": broodmand.bind(0, 0), "mand#open": broodmand.bind(0, 1), "mand_hoog#dicht": broodmand.bind(1, 0), "mand_hoog#open": broodmand.bind(1, 1), "broodberg": broodberg,
		"boek_gasten#dicht": boek.bind("kaft_r"), "boek_gasten#open": boek_open.bind("kaft_r"), "boek_haven#dicht": boek.bind("kaft", true), "boek_haven#open": boek_open.bind("kaft", true), "kist_boeken": kist,
		"friet#groen": friet.bind(true), "friet#geel": friet.bind(false), "mandje": mandje, "advertentie#recht": vel_op_paal.bind(0), "advertentie#scheef": vel_op_paal.bind(1), "hand#folder": hand.bind(0), "hand#leeg": hand.bind(1), "folder": folder.bind(4)}
	for n in 4:
		d["klos#%d" % n] = klos.bind(n)
		d["folder#%d" % n] = folder.bind(n)
		d["frietje#%d" % n] = frietje.bind(n)
	for n in 4: d["koffer_open#%s" % ["sokken", "wekker", "meer_sokken", "verrekijkers"][n]] = koffer_open.bind(n)
	for n in 3: for o in (1 if n == 2 else 2): d["envelop_%s#%s" % [["hotel", "stadhuis", "krat"][n], ["dicht", "open"][o]]] = envelop.bind(n, o)
	return d
