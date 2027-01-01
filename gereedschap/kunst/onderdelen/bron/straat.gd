# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dingen voor de ochtend na jouw kop (Bron): wat de stad bij zich heeft langs het hek, en wat er bij verhaal 3 op de redactie ligt. Ze heten zoals de bouwer ze noemt (`spul_<naam>`); (0, 0) = het midden onderaan.
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const PLAT := PI / 4

static func vat(m := 1.0) -> Object:
	var v := T7.Vat.new()
	v.maat = m
	return v

# ------------------------------------------------------------------ op straat

static func klapstoel() -> Art.Plaat:
	var v := vat(0.84)
	for s: float in [-1.0, 1.0]:
		v.staf(Vector3(-4.0, 0.4, s * 4.2), Vector3(4.2, 7.0, s * 4.2), 0.6, 0.6, "hout", "a%d" % int(s))
		v.staf(Vector3(4.2, 0.4, s * 3.6), Vector3(-5.2, 15.0, s * 3.6), 0.6, 0.6, "hout", "b%d" % int(s))
	v.staf(Vector3(-4.0, 0.5, -4.2), Vector3(-4.0, 0.5, 4.2), 0.5, 0.5, "hout", "c")
	v.staf(Vector3(4.2, 0.5, -3.6), Vector3(4.2, 0.5, 3.6), 0.5, 0.5, "hout", "c2")
	var streep := func(q: Vector3, _n: Vector3) -> Variant: return ["wit", 3] if fposmod(q.z + 20.0, 2.6) < 1.0 else 0
	v.doos(Vector3(0.4, 7.0, 0), Vector3(4.4, 0.35, 3.9), "rood", "zit", {"rond": 0.2, "kl": streep, "hoek": Vector3(0, 0, 0.06)})
	v.doos(Vector3(-4.2, 12.6, 0), Vector3(0.35, 2.6, 3.8), "rood", "rug", {"rond": 0.2, "kl": streep, "hoek": Vector3(0, 0, 0.55)})
	return B.op_grond(v.klaar(), -3.0, 0.5, 12.0, 5.0)

static func roeispaan() -> Art.Plaat:
	var v := vat(0.9)
	var x := Vector3(20, -6.0, 0).normalized()
	v.staf(Vector3(-11, 9.0, 0), Vector3(9, 3.0, 0), 0.75, 0.75, "hout", "steel")
	v.T = T7.stel(Vector3(9, 3.0, 0) + x * 4.2, x, Vector3(0.6, 0.9, 0.6))
	v.plaat(Vector3.ZERO, [[-5.0, -0.7], [-2.4, -2.1], [4.6, -2.3], [5.4, -1.2], [5.4, 1.2], [4.6, 2.3], [-2.4, 2.1], [-5.0, 0.7]], 0.35, "hout", "blad", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["rood", 3] if q.x > 2.6 else (1 if absf(q.y) < 0.35 else 0)})
	return v.klaar()

## Een oude fiets, net uit de gracht: roest, wier, en een plas. kant = 0 of 1.
static func fiets(kant: int) -> Art.Plaat:
	var v := vat(0.86)
	v.dun = true
	v.T = Transform3D(Basis(Vector3.UP, 0.0 if kant == 0 else PI / 2), Vector3.ZERO)
	var roest := func(q: Vector3, _n: Vector3) -> Variant: return ["koper", 4] if Ruis.vlek(q.x * 1.1 + 30.0, q.y * 1.1 + 30.0, 2.2, 7) > 0.55 else 0
	for x: float in [-7.4, 7.4]:
		v.ring(Vector3(x, 4.9, 0), 4.3, 0.55, "ijzer", "wiel%d" % int(x), {"hoek": Vector3(PI / 2, 0, 0), "kl": roest})
		v.bol(Vector3(x, 4.9, 0), Vector3(0.8, 0.8, 0.8), "staal", "naaf%d" % int(x))
		for i in 4: v.staf(Vector3(x, 4.9, 0) + Vector3(cos(i * PI / 4), sin(i * PI / 4), 0) * 4.0, Vector3(x, 4.9, 0) - Vector3(cos(i * PI / 4), sin(i * PI / 4), 0) * 4.0, 0.16, 0.16, "steen", "spaak%d" % int(x))
	for q: Array in [[Vector3(-7.4, 4.9, 0), Vector3(-2.2, 10.6, 0)], [Vector3(-2.2, 10.6, 0), Vector3(5.0, 11.0, 0)], [Vector3(-1.4, 11.8, 0), Vector3(0.2, 4.8, 0)], [Vector3(0.2, 4.8, 0), Vector3(5.0, 11.0, 0)], [Vector3(-7.4, 4.9, 0), Vector3(0.2, 4.8, 0)], [Vector3(4.6, 13.0, 0), Vector3(7.4, 4.9, 0)]]: v.staf(q[0], q[1], 0.6, 0.6, "blauw_d", "frame", {"kl": roest})
	v.bol(Vector3(-2.4, 12.4, 0), Vector3(2.0, 0.8, 1.3), "hout_d", "zadel")
	v.staf(Vector3(4.4, 13.4, -2.6), Vector3(4.4, 13.4, 2.6), 0.5, 0.5, "staal", "stuur")
	for z: float in [-2.9, 2.9]: v.staf(Vector3(4.4, 13.4, z), Vector3(3.2, 13.2, z), 0.6, 0.6, "hout_d", "hand%d" % int(z))
	for q: Array in [[-4.6, 8.2, 5.0], [1.6, 10.9, 6.4], [3.6, 13.2, 4.6], [-7.0, 9.0, 3.4]]: v.draad([Vector3(q[0], q[1], 0.5), Vector3(q[0] + 0.6, q[1] - q[2] * 0.5, 0.9), Vector3(q[0] - 0.3, q[1] - q[2], 0.7)], 0.55, "groen_d", "wier%d" % int(q[0] * 10))
	var p: Art.Plaat = v.klaar()
	return B.stapel([[B.vlek(-1.0, 1.0, 21.0, 6.0, Color(0.36, 0.50, 0.60, 0.34)), 0, 0], [p, 0, 0]])

## Een lange haak om mee te vissen naar fietsen.
static func haak() -> Art.Plaat:
	var v := vat(0.9)
	v.dun = true
	v.staf(Vector3(-5, 0.6, 5), Vector3(5, 20.0, -5), 0.6, 0.6, "hout", "stok")
	v.draad([Vector3(5, 20.0, -5), Vector3(5.8, 21.8, -5.8), Vector3(7.6, 21.8, -7.2), Vector3(8.4, 20.0, -7.8), Vector3(7.4, 18.6, -7.0)], 0.5, "ijzer", "haak")
	return v.klaar()

static func broodje() -> Art.Plaat:
	var v := vat(0.66)
	v.T = Transform3D(Basis(Vector3.UP, PLAT), Vector3.ZERO)
	v.bol(Vector3(0, 1.5, 0), Vector3(4.6, 1.5, 2.4), "brood", "onder")
	v.bol(Vector3(0, 2.3, 0.2), Vector3(4.9, 0.8, 2.9), "groen", "sla")
	v.bol(Vector3(0, 3.3, 0), Vector3(4.7, 1.7, 2.4), "brood", "boven", {"kl": func(q: Vector3, n: Vector3) -> Variant: return -2 if n.y > 0.5 and fposmod(q.x + 10.0, 2.3) < 0.5 else 0})
	return v.klaar()

## Een opengeslagen krant, op de grond of in iemands handen.
static func krantje() -> Art.Plaat:
	var v := vat(0.78)
	v.T = Transform3D(Basis(Vector3.UP, PLAT) * Basis(Vector3.RIGHT, -0.16), Vector3(0, 5.6, 0))
	for s: float in [-1.0, 1.0]: v.doos(Vector3(s * 3.9, 0, 0.6), Vector3(3.9, 5.4, 0.22), "vel", "blad%d" % int(s), {"hoek": Vector3(0, s * 0.30, 0), "rond": 0.05, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.z < 0.4: return 0
		if s > 0.0 and absf(q.x - 1.4) < 1.5 and absf(q.y + 1.0) < 1.5: return ["foto", 3]
		if q.y > 3.0 and q.y < 4.2 and absf(q.x) < 3.1: return ["inkt", 3]
		return ["inkt", 1] if q.y < 2.4 and absf(q.x) < 3.1 and fposmod(q.y + 10.0, 1.25) < 0.45 else 0})
	return v.klaar()

static func handdoek() -> Art.Plaat:
	var v := vat(0.80)
	v.T = Transform3D(Basis(Vector3.UP, PLAT), Vector3(0, 6.4, 0))
	v.eigen(Vector3.ZERO, func(q: Vector3) -> float: return (maxf(maxf(absf(q.x) - 4.4, absf(q.y) - 6.2 - 0.3 * sin(q.x * 1.4)), absf(q.z - 0.5 * sin(q.x * 1.5 + 0.6)) - 0.45)) * 0.66, 8.0, "blauw", "doek", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["wit", 3] if absf(q.y + 4.0) < 0.5 or absf(q.y + 2.6) < 0.3 else 0})
	return v.klaar()

static func verrekijker() -> Art.Plaat:
	var v := vat(0.86)
	var kijk := (B.VOOR + Vector3(0, 0.30, 0)).normalized()                  # de glazen naar je toe
	var as_ := Basis(B.RECHTS, kijk, B.RECHTS.cross(kijk))
	for s: float in [-1.0, 1.0]:
		var m := B.RECHTS * s * 3.1 + Vector3(0, 3.0, 0)
		v.bus(m + kijk * 2.0, 1.7, 2.7, 3.0, "nacht", "glas%d" % int(s), {"as": as_, "rond": 0.25, "kl": func(q: Vector3, n: Vector3) -> Variant:
			if n.dot(kijk) < 0.7: return ["goud", 3] if absf(q.y - 1.0) < 0.3 else 0
			var r := Vector2(q.x, q.z).length()
			if r > 2.25: return 0
			return ["glas", 0] if Vector2(q.x - 0.7, q.z + 0.8).length() < 0.8 else ["water", 3 if r < 1.6 else 5]})
		v.bus(m * 0.94 - kijk * 1.8, 2.4, 1.5, 2.1, "hout_d", "buis%d" % int(s), {"as": as_, "rond": 0.3})
	v.bus(Vector3(0, 3.4, 0), 1.8, 0.9, 0.9, "goud", "brug", {"as": as_, "rond": 0.2})
	v.draad([-B.RECHTS * 5.0 + Vector3(0, 3.0, 0) - kijk, -B.RECHTS * 7.0 + Vector3(0, 0.6, 0) + B.VOOR, -B.RECHTS * 4.0 + Vector3(0, 0.4, 0) + B.VOOR * 6.5, B.RECHTS * 3.0 + Vector3(0, 0.4, 0) + B.VOOR * 6.8, B.RECHTS * 7.0 + Vector3(0, 0.6, 0) + B.VOOR, B.RECHTS * 5.0 + Vector3(0, 3.0, 0) - kijk], 0.42, "hout_d", "riem")
	return B.op_grond(v.klaar(), -1.0, 2.0, 15.0, 5.0)

## Een leeg kartonnen bord op een stok, om omhoog te houden.
static func bord() -> Art.Plaat:
	var v := vat(0.92)
	v.staf(Vector3(0, 0, 0), Vector3(0, 12, 0), 0.7, 0.7, "hout", "stok")
	v.doos(Vector3(0, 15.6, 0) + B.VOOR * 0.8, Vector3(9.0, 5.2, 0.4), "karton", "bord", {"as": Basis(Vector3.UP, PLAT) * Basis(Vector3.BACK, 0.04), "rond": 0.3, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["vel", 1] if n.z > 0.4 and absf(q.x) < 8.0 and absf(q.y) < 4.2 else 0})
	return v.klaar()

static func emmer_munten() -> Art.Plaat:
	var v := vat(0.74)
	v.draai(Vector3.ZERO, [[0, 0.1], [4.4, 0.0], [5.9, 8.0], [6.3, 8.4], [5.6, 8.6], [0, 7.4]], "blik", "emmer", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -1 if absf(q.y - 2.4) < 0.3 or absf(q.y - 6.0) < 0.3 else 0})
	for i in 17:
		var a := i * 2.4
		var r := 0.6 + i * 0.29
		v.bus(Vector3(cos(a) * r, 8.2 + maxf(0.0, 2.6 - r * 0.6), sin(a) * r), 0.3, 1.35, 1.35, "goud" if i % 4 != 1 else "koper", "m%d" % i, {"rond": 0.12, "hoek": Vector3(sin(a) * 0.35, 0, -cos(a) * 0.35)})
	for s: float in [-1.0, 1.0]: v.draad([B.RECHTS * 6.1 * s + Vector3(0, 7.8, 0), B.RECHTS * 7.0 * s + Vector3(0, 4.6, 0) + B.VOOR * 1.6, B.RECHTS * 2.0 * s + Vector3(0, 2.6, 0) + B.VOOR * 5.4], 0.35, "ijzer", "hengsel")
	return B.op_grond(v.klaar(), -2.0, 0.5, 12.0, 5.0)

## Een thermoskan en een opgevouwen deken, die iemand voor Otter neerzette.
static func thermos() -> Art.Plaat:
	var v := vat(0.80)
	for i in 3: v.doos(Vector3(-1.6, 0.9 + i * 1.5, 2.6), Vector3(4.6, 0.75, 3.6), ["rood", "doek", "rood"][i], "laag%d" % i, {"rond": 0.6, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["nacht", 3] if i != 1 and (fposmod(q.x + 20.0, 3.4) < 0.5 or fposmod(q.z + 20.0, 3.4) < 0.5) else 0})
	v.bus(Vector3(3.8, 4.4, -3.6), 4.2, 2.3, 2.2, "groen_d", "kan", {"rond": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["staal", 3] if absf(q.y - 2.9) < 0.35 or absf(q.y + 3.2) < 0.3 else 0})
	v.bus(Vector3(3.8, 9.8, -3.6), 1.4, 1.9, 1.6, "staal", "dop", {"rond": 0.3})
	return B.op_grond(v.klaar(), -2.0, 1.0, 15.0, 6.0)

## Een echte tak, met een strik erom (voor Meeuw).
static func tak_strik() -> Art.Plaat:
	var v := vat(0.84)
	v.staf(Vector3(-7, 1.0, 4), Vector3(7.5, 1.4, -4.5), 1.0, 0.7, "hout_d", "tak")
	v.staf(Vector3(1.0, 1.3, -0.6), Vector3(3.6, 4.6, -5.4), 0.6, 0.4, "hout_d", "tak")
	v.staf(Vector3(-3.0, 1.2, 1.8), Vector3(-1.0, 3.8, 4.4), 0.55, 0.4, "hout_d", "tak")
	for q: Array in [[4.2, 5.2, -5.8], [-0.6, 4.4, 4.8], [8.6, 1.8, -5.0]]: v.bol(Vector3(q[0], q[1], q[2]), Vector3(1.6, 0.8, 1.0), "groen", "b%d" % int(q[0] * 10))
	for s: float in [-1.0, 1.0]: v.ring(Vector3(-0.8, 2.9, 0.6) + B.RECHTS * 1.7 * s, 1.3, 0.55, "rood", "strik%d" % int(s), {"hoek": Vector3(0.9, 0, 0.3 * s)})
	v.bol(Vector3(-0.8, 2.6, 0.8), Vector3(0.9, 0.9, 0.9), "rood", "knoop")
	return B.op_grond(v.klaar(), -1.0, 0.5, 13.0, 4.0)

# ------------------------------------------------------------------ verhaal 3: de redactie

## De krant op de mat bij de deur, met een lintje van krantenpapier erom (los = zonder lintje).
static func krant_mat(los: bool) -> Art.Plaat:
	var v := vat(0.92)
	v.T = Transform3D(Basis(Vector3.UP, PLAT), Vector3.ZERO)
	v.doos(Vector3(0, 0.35, 0), Vector3(12.5, 0.35, 6.8), "riet_d", "mat", {"rond": 0.1, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(q.x) > 11.6 or absf(q.z) > 5.9: return ["hout_d", 3]
		return -1 if posmod(floori(q.x * 1.2) + floori(q.z * 1.2), 2) == 0 else 0})
	v.doos(Vector3(0.4, 1.3, 0.2), Vector3(7.4, 0.55, 4.9), "vel", "krant", {"rond": 0.15, "hoek": Vector3(0, 0.10, 0), "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y < 0.6: return ["inkt", 1] if absf(q.y) < 0.2 else 0
		if not los and absf(q.x + 0.3) < 1.0: return ["etiket", 3] if fposmod(q.z, 1.2) > 0.4 else ["inkt", 1]
		if q.z < -2.9 and q.z > -4.1 and absf(q.x) < 6.2: return ["inkt", 4]
		if q.x > 0.8 and q.x < 6.0 and q.z > -2.0 and q.z < 2.2: return ["foto", 3 + int(Vector2((q.x - 3.4) / 1.8, (q.z - 0.6) / 1.2).length() < 1.0) * 3]
		return ["inkt", 1] if q.z > -2.2 and absf(q.x) < 6.4 and q.z < 4.2 and fposmod(q.z + 10.0, 1.2) < 0.42 else 0})
	return v.klaar()

## Het groene veertje dat uit het plafond dwarrelt (0 tot 3), en zoals het ligt (4).
static func veertje(n: int) -> Art.Plaat:
	var img := Image.create_empty(26, 20, false, Image.FORMAT_RGBA8)
	var h: float = [0.5, 0.05, -0.5, 0.0, 0.16][n]
	var m := Vector2(13, 10)
	for y in 20: for x in 26:
		var q := (Vector2(x + 0.5, y + 0.5) - m).rotated(-h)
		q.y -= 0.045 * q.x * q.x * (0.7 if n != 1 else -0.7)
		var w := 3.1 * sqrt(maxf(0.0, 1.0 - pow((q.x - 1.0) / 7.6, 2)))
		if absf(q.y) < 0.62 and q.x > -10.5 and q.x < 7.6: img.set_pixel(x, y, Color("#EAF3D8") if q.x < -5.0 else Color("#4F8A5C"))
		elif absf(q.y) < w:
			if fposmod(q.x + absf(q.y) * 0.9 + 20.0, 4.6) < 0.7 and absf(q.y) > w - 1.4: continue      # een kiertje in de baard
			img.set_pixel(x, y, Color("#9AD08A") if q.y < 0.0 else Color("#6FB273"))
	var uit := img.duplicate() as Image
	for y in 20: for x in 26:
		if img.get_pixel(x, y).a > 0.0: continue
		for o: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var w := Vector2i(x, y) + o
			if w.x >= 0 and w.y >= 0 and w.x < 26 and w.y < 20 and img.get_pixelv(w).a > 0.0: uit.set_pixel(x, y, Color("#3F6E4C"))
	var u := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(u), u.position.x - 13, u.position.y - 10)

## Drie stempels die Aanhaal niet gebruikte: rond en rood (wie zag het), vierkant en groen (hoe laat), driehoekig en blauw (waar stond hij). n = welke; neer = hij wordt ingedrukt.
static func stempel(n: int, neer: bool) -> Art.Plaat:
	var v := vat(0.78)
	var k: String = ["rood", "groen_d", "blauw_d"][n]
	var y := 0.0 if neer else 1.2
	match n:
		0: v.bus(Vector3(0, y + 1.0, 0), 1.0, 4.2, 4.0, "hout", "voet", {"rond": 0.2})
		1: v.doos(Vector3(0, y + 1.0, 0), Vector3(3.9, 1.0, 3.9), "hout", "voet", {"rond": 0.2, "as": Basis(Vector3.UP, PLAT)})
		2: v.plaat(Vector3(0, y + 1.0, 0), [[-4.6, -3.0], [4.6, -3.0], [0, 4.8]], 1.0, "hout", "voet", {"as": Basis(Vector3.UP, PLAT) * Basis(Vector3.RIGHT, -PI / 2), "rond": 0.2})
	v.draai(Vector3(0, y + 2.0, 0), [[0, 0.0], [1.8, 0.0], [1.3, 2.0], [1.2, 3.8], [2.4, 5.4], [2.6, 6.8], [1.8, 8.0], [0, 8.4]], k, "greep", {"rond": 0.2})
	v.ring(Vector3(0, y + 2.6, 0), 1.7, 0.4, "goud", "ring")
	return B.op_grond(v.klaar(), -2.0 if neer else -3.0, 0.5 if neer else 1.5, 9.0, 4.0)

static func kussen(open: bool) -> Art.Plaat:
	var v := vat(0.84)
	v.T = Transform3D(Basis(Vector3.UP, PLAT), Vector3.ZERO)
	v.doos(Vector3(0, 1.0, 0), Vector3(6.4, 1.0, 4.0), "blik", "doos", {"rond": 0.5})
	if open:
		v.doos(Vector3(0, 1.9, 0), Vector3(5.5, 0.35, 3.2), "groen_d", "inkt", {"rond": 0.2, "toon": 2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -1 if Ruis.vlek(q.x + 20.0, q.z + 20.0, 2.0, 3) > 0.58 else 0})
		v.doos(Vector3(0, 4.6, -4.6), Vector3(6.4, 0.5, 4.0), "blik", "deksel", {"rond": 0.3, "hoek": Vector3(1.2, 0, 0), "toon": -1})
	else: v.doos(Vector3(0, 2.3, 0), Vector3(6.6, 0.6, 4.2), "blik", "deksel", {"rond": 0.5, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["groen_d", 3] if n.y > 0.7 and Vector2(q.x / 3.6, q.z / 1.9).length() < 1.0 else 0})
	return B.op_grond(v.klaar(), -2.0, 1.0, 14.0, 5.5)

## Het lintje van Reiger: 0 voorkant, 1 half, 2 achterkant (daar staat iets op), 3 half terug. (0, 0) = waar de speld zit.
static func lintje(n: int) -> Art.Plaat:
	var img := Image.create_empty(15, 24, false, Image.FORMAT_RGBA8)
	var w: int = [4, 2, 4, 2][n]
	for y in 10: for x in range(-w, w + 1): img.set_pixel(7 + x, 1 + y, Color("#F4ECDC") if absi(x) < maxi(w - 2, 1) else (Color("#5C8CC2") if x > 0 else Color("#426B9E")))
	var r: float = [5.4, 3.0, 5.4, 3.0][n]
	for y in range(-6, 7): for x in range(-6, 7):
		var d := Vector2(x * 5.4 / r, y).length()
		if d > 5.6: continue
		var k := Color("#F4C95E") if x - y > -1 else Color("#D69C48")
		if d > 4.5: k = Color("#9A6A42")
		elif n == 0 and d < 2.6: k = Color("#E8824A") if d > 1.3 else Color("#FFF6DC")
		elif n == 2 and absi(x) < 4 and y in [-2, 0, 2]: k = Color("#8A5E3C")
		img.set_pixel(7 + x, 16 + y, k)
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - 7, u.position.y - 1)

## De mand met bollen van Zeehond: zoveel liggen er nog in (5 tot 0). Hij houdt hem voor zich: (0, 0) = de onderkant van de mand.
static func bollen(n: int) -> Art.Plaat:
	var v := vat(0.80)
	v.draai(Vector3.ZERO, [[0, 0.2], [4.6, 0.1], [6.2, 4.4], [6.6, 5.0], [5.8, 5.1], [0, 3.6]], "riet", "mand", {"rond": 0.3, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if q.y > 4.2: return ["riet_d", 3] if fposmod(atan2(q.z, q.x) * 9.0, 1.6) < 0.5 else ["riet", 2]
		return 1 if posmod(floori(atan2(q.z, q.x) * 7.0) + floori(q.y / 1.2), 2) == 0 else -1})
	v.bol(Vector3(0, 4.3, 0), Vector3(5.4, 0.8, 5.4), "doek", "doek")
	for i in n:
		var q: Vector3 = [Vector3(-2.4, 5.6, 1.6), Vector3(2.0, 5.6, 2.4), Vector3(2.4, 5.6, -2.2), Vector3(-1.8, 5.6, -2.6), Vector3(0.2, 7.6, 0.2)][i]
		v.bol(q, Vector3(2.5, 2.0, 2.5), "brood", "bol%d" % i, {"kl": func(l: Vector3, nn: Vector3) -> Variant: return -2 if nn.y > 0.6 and (absf(l.x) < 0.3 or absf(l.z) < 0.3) and Vector2(l.x, l.z).length() < 1.5 else 0})
	return v.klaar()

static func dingen() -> Dictionary:
	var d := {"klapstoel": klapstoel, "roeispaan": roeispaan, "fiets": fiets.bind(0), "fiets#1": fiets.bind(1), "haak": haak, "broodje": broodje, "krantje": krantje, "handdoek": handdoek, "verrekijker": verrekijker,
		"bord_leeg": bord, "emmer_munten": emmer_munten, "thermos": thermos, "tak_strik": tak_strik, "krant_mat#dicht": krant_mat.bind(false), "krant_mat#los": krant_mat.bind(true), "veertje": veertje.bind(4),
		"stempelkussen#dicht": kussen.bind(false), "stempelkussen#open": kussen.bind(true)}
	for n in 3:
		d["stempel_%s" % ["wie", "laat", "waar"][n]] = stempel.bind(n, false)
		d["stempel_%s#neer" % ["wie", "laat", "waar"][n]] = stempel.bind(n, true)
	for n in 4:
		d["veertje#%d" % n] = veertje.bind(n)
		d["lintje#%d" % n] = lintje.bind(n)
	for n in 6: d["bollen#%d" % n] = bollen.bind(n)
	return d
