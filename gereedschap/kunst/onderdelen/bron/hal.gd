# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dingen van binnen, recht van voren (Bron): de kroonluchter in de hal waar Enzo aan hangt, het petje van Zeehond aan de bel, de dikke stift en de opgerolde foto op het bureau.
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const GOUD := ["#FFF0B8", "#FBD673", "#E8B44D", "#C99142", "#A47140", "#764640", "#4A2C2F"]

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

## Koper en glas, met acht kaarslampjes. n = welk kristal er glinstert (0 tot 3). (0, 0) = het haakje onderaan waar Enzo aan hangt. Erboven loopt een ketting door tot in de bovenste 120 rijen.
static func luchter(n: int) -> Art.Plaat:
	const M := 50
	const T := 172
	var img := Image.create_empty(M * 2 + 1, T + 8, false, Image.FORMAT_RGBA8)
	var z := func(x: int, y: int, k: Color) -> void: if x >= -M and x <= M and y >= -T and y < 8: img.set_pixel(x + M, y + T, k)
	# de ketting
	for y in range(-T, -38):
		var s := posmod(y, 8)
		if s < 5:
			z.call(-1, y, _uit(GOUD, 3.4, 0, y)); z.call(1, y, _uit(GOUD, 1.6, 0, y))
			if s == 0 or s == 4: z.call(0, y, _uit(GOUD, 2.4, 0, y))
		else: z.call(0, y, _uit(GOUD, 2.0, 0, y))
	# de stang met bollen
	for y in range(-40, 1):
		var r: float = 2.0
		for q: Array in [[-38, 4.5], [-28, 3.2], [-15, 7.0], [-5, 4.0]]:
			var d := (y - float(q[0])) / float(q[1])
			if absf(d) < 1.0: r = maxf(r, float(q[1]) * sqrt(1.0 - d * d) * 1.05)
		for x in range(-ceili(r), ceili(r) + 1): if absf(x) <= r: z.call(x, y, _uit(GOUD, 2.0 - x / maxf(r, 1.0) * 1.5 + (1.6 if absf(x) > r - 1.0 else 0.0), x, y))
	# de armen: acht, waarvan je er zes ziet, op een ovale ring
	for s: float in [-1.0, 1.0]:
		for a: Array in [[40.0, -18.0], [25.0, -12.0]]:
			var b := Curve2D.new()
			b.add_point(Vector2(3.0 * s, -14.0), Vector2.ZERO, Vector2(10.0 * s, 12.0))
			b.add_point(Vector2(a[0] * s, a[1]), Vector2(-3.0 * s, 12.0), Vector2.ZERO)
			for q in b.tessellate(5, 2.0):
				pass
			var l := b.get_baked_points()
			for q in l:
				for dx in 2: for dy in 2: z.call(roundi(q.x) + dx, roundi(q.y) + dy, _uit(GOUD, 2.4 - dx * 0.9 + dy * 1.0, roundi(q.x), roundi(q.y)))
	for x in range(-41, 42):                                              # de ring
		var y0 := -11.0 + 5.0 * sqrt(maxf(0.0, 1.0 - pow(x / 42.0, 2)))
		for d in 3: z.call(x, roundi(y0) + d - 2, _uit(GOUD, [0.8, 2.0, 4.2][d] - x / 50.0, x, d))
	# kaarsen met vlammetjes
	for q: Array in [[-40, -20], [40, -20], [-25, -14], [25, -14], [-9, -10], [9, -10]]:
		for x in range(-3, 4): for y in range(0, 3): if absi(x) < 4 - y: z.call(q[0] + x, q[1] + y, _uit(GOUD, 1.4 + y * 1.3 - x * 0.2, x, y))
		for x in range(-1, 2): for y in range(-8, 0): z.call(q[0] + x, q[1] + y, Color(["#DCCDB4", "#F8EFDA", "#FFFBEE"][x + 1]))
		for y in range(-15, -8):
			var w := [0.4, 0.9, 1.3, 1.7, 1.9, 1.6, 0.9][y + 15] as float
			for x in range(-2, 3): if absf(x) <= w: z.call(q[0] + x, q[1] + y, Color("#FFFDF0") if absf(x) < w - 0.9 else (Color("#FFEBAA") if y > -13 else Color("#FFD27A")))
	# kristallen aan de ring
	for i in 9:
		var x := -36 + i * 9
		var y0 := roundi(-10.0 + 5.0 * sqrt(maxf(0.0, 1.0 - pow(x / 42.0, 2))))
		var blink := posmod(i * 3 + n, 4) == 0
		for y in 6:
			var w := [0, 1, 1, 1, 1, 0][y] as int
			for dx in range(-w, w + 1): z.call(x + dx, y0 + 1 + y, Color("#FFFFFF") if blink and y in [1, 2] else (Color("#DCEBF0") if dx >= 0 else Color("#A9C4D2")))
		if blink: for o: Vector2i in [Vector2i(0, 0), Vector2i(0, 5), Vector2i(-2, 2), Vector2i(2, 2)]: z.call(x + o.x, y0 + 1 + o.y, Color("#FFFFFF"))
	for q: Array in [[0, 0], [0, 1], [0, 2], [1, 3], [2, 3], [-1, 3]]: z.call(q[0], q[1], _uit(GOUD, 2.6, q[0], q[1]))
	# een donkere rand om het geheel, zoals om alles
	var uit := img.duplicate() as Image
	for y in img.get_height(): for x in img.get_width():
		if img.get_pixel(x, y).a > 0.0: continue
		for o: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var w := Vector2i(x, y) + o
			if w.x < 0 or w.y < 0 or w.x >= img.get_width() or w.y >= img.get_height() or img.get_pixelv(w).a == 0.0: continue
			var k := img.get_pixelv(w)
			uit.set_pixel(x, y, Color("#6B4638") if k.get_luminance() < 0.86 else Color("#B98C50"))
			break
	var u := uit.get_used_rect()
	return Art.Plaat.new(uit.get_region(u), u.position.x - M, u.position.y - T)

## Het rode petje van Zeehond, boven op de bel: nu heeft de bel een pet op. (0, 0) = het midden onder de bel.
static func pet_bel() -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.82
	v.bus(Vector3(0, 0.5, 0), 0.5, 4.2, 3.9, "hout_d", "voet", {"rond": 0.2})
	v.draai(Vector3(0, 1.0, 0), [[0, 0.0], [3.6, 0.0], [3.5, 0.9], [2.9, 2.6], [1.8, 3.9], [0, 4.3]], "goud", "bel", {"rond": 0.15, "toon": 1})
	v.T = Transform3D(Basis(B.VOOR, -0.34) * Basis(B.RECHTS, -0.16), B.RECHTS * 1.1 + Vector3(0, 4.3, 0))      # te groot voor de bel: hij zakt schuin over een kant
	v.bus(Vector3(0, 0.3, 0), 0.42, 4.5, 4.5, "kaft_r", "rand", {"rond": 0.2, "toon": 2})
	v.bus(Vector3(0, 1.0, 0), 0.40, 4.3, 4.3, "band", "bies", {"rond": 0.1, "toon": -1})
	v.bus(Vector3(0, 3.0, 0), 1.8, 4.2, 3.9, "rood", "pet", {"rond": 0.5, "kl": func(q: Vector3, n: Vector3) -> Variant: return 2 if q.y > 1.5 and absf(Vector2(q.x, q.z).length() - 3.0) < 0.3 else 0})
	v.bol(Vector3(0, 5.0, 0), Vector3(0.9, 0.6, 0.9), "band", "petknop")
	return v.klaar()

## De dikke zwarte stift, van boven, een beetje scheef; vier beeldjes om hem te laten rollen. open = zonder dop.
static func stift(n: int, open := false) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 1.0
	var r := B.RECHTS
	var as_ := Basis(r, Vector3.UP, r.cross(Vector3.UP))
	v.T = Transform3D(as_ * Basis(Vector3.UP, 0.12), Vector3(0, 2.6, 0))
	var d := n * TAU / 12.0
	var om := Basis(Vector3.BACK, PI / 2)
	v.bus(Vector3(-1.5, 0, 0), 8.5, 2.5, 2.5, "stift", "lijf", {"as": om, "rond": 0.4, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var a := fposmod(atan2(q.z, q.x) + d, TAU)
		if q.y > -4.5 and q.y < 4.5 and a < 2.3: return ["vel", 3] if a > 0.3 and a < 2.0 and absf(q.y) < 3.6 else ["oranje", 3]
		return 0})
	v.bus(Vector3(-10.6, 0, 0), 0.8, 2.2, 2.2, "stift", "kont", {"as": om, "rond": 0.3})
	if open:
		v.bus(Vector3(8.0, 0, 0), 1.2, 1.9, 1.5, "ijzer", "hals", {"as": Basis(Vector3.BACK, -PI / 2), "rond": 0.2})
		v.bus(Vector3(10.2, 0, 0), 1.4, 1.2, 0.8, "inkt", "punt", {"as": Basis(Vector3.BACK, -PI / 2), "rond": 0.2, "toon": 2})
	else:
		v.bus(Vector3(10.4, 0, 0), 3.4, 2.75, 2.6, "stift", "dop", {"as": Basis(Vector3.BACK, -PI / 2), "rond": 0.5, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -1 if fposmod(atan2(q.z, q.x) + d, 0.52) < 0.2 and q.y < 1.8 else 0})
		v.T = v.T * Transform3D(Basis(Vector3.RIGHT, d), Vector3.ZERO)
		v.doos(Vector3(10.0, 3.0, 0), Vector3(3.2, 0.5, 0.7), "stift", "clip", {"rond": 0.3})
	return B.op_grond(v.klaar(), -2.0, 2.0, 32.0, 4.0)

## De hele foto, opgerold (0), en half open (1).
static func fotorol(n: int) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.9
	var r := B.RECHTS
	var as_ := Basis(r, Vector3.UP, r.cross(Vector3.UP))
	v.T = Transform3D(as_ * Basis(Vector3.UP, 0.16 if n == 0 else 0.0), Vector3(0, 2.4, 0))
	var om := Basis(Vector3.BACK, PI / 2)
	if n == 1: v.doos(Vector3(0, -2.0, 6.4), Vector3(9.0, 0.25, 7.2), "foto", "vel", {"rond": 0.05, "kl": func(q: Vector3, nn: Vector3) -> Variant:
		if nn.y < 0.5: return 0
		if absf(q.x) > 8.2 or q.z > 6.4: return ["wit", 2]
		if Vector2(q.x / 5.4, (q.z - 1.0) / 2.6).length() < 1.0: return ["nacht", 5]
		return ["steen", 3] if fposmod(q.z * 1.2 + sin(q.x) * 0.3, 2.0) < 0.6 else 0})
	v.bus(Vector3.ZERO, 9.3, 2.3, 2.3, "wit", "rol", {"as": om, "rond": 0.2, "kl": func(q: Vector3, nn: Vector3) -> Variant:
		if absf(nn.y) > 0.7: return ["foto", 3] if fposmod(Vector2(q.x, q.z).length() + atan2(q.z, q.x) / TAU * 0.9, 0.9) < 0.4 else ["wit", 3]
		return -1 if fposmod(atan2(q.z, q.x), TAU) > 2.9 and fposmod(atan2(q.z, q.x), TAU) < 3.1 else 0})
	if n == 0: v.ring(Vector3(0.6, 0, 0), 2.5, 0.42, "elastiek", "elastiek", {"as": om})
	return B.op_grond(v.klaar(), -2.0, 2.0, 22.0, 4.0) if n == 0 else B.op_grond(v.klaar(), -2.0, 8.0, 24.0, 9.0)

static func dingen() -> Dictionary:
	var d := {"pet_bel": pet_bel, "fotorol#dicht": fotorol.bind(0), "fotorol#half": fotorol.bind(1), "stift_open": stift.bind(0, true)}
	for n in 4:
		d["kroonluchter#%d" % n] = luchter.bind(n)
		d["stift#%d" % n] = stift.bind(n)
	return d
