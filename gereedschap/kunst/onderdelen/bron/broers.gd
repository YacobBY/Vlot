# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dingen van Huib en Siem (Bron, verhaal 2): de stijve jas aan de lamp, twee pakjes, twee belkoorden, het schrift van moeder, het trommeltje met zeven knopen en een tramkaartje, de kartonnen poppetjes, de speld en de map.
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const PLAT := PI / 4
const R := Vector3(0.7071, 0, -0.7071)
const N := Vector3(0.7071, 0, 0.7071)

static func vat(m := 1.0) -> Object:
	var v := T7.Vat.new()
	v.maat = m
	return v

# ------------------------------------------------------------------ de jas

static func _wol(q: Vector3, _n: Vector3) -> Variant:                 # visgraat
	var a := floori((q.x - q.z) * 0.9 + 40.0)
	return -1 if posmod(floori(q.y * 1.5 + (a if posmod(a / 3, 2) == 0 else -a) * 0.9), 3) == 0 else 0

## De wollen jas op een hanger: hij staat vanzelf overeind, alsof er iemand in zit. draai in radialen; wijst = een mouw naar rechts; papier 0 tot 2 uit de linkerzak. (0, 0) = het haakje van de hanger.
static func jas(draai: float, wijst := false, papier := 0) -> Art.Plaat:
	var v := vat(0.90)
	v.T = Transform3D(Basis(Vector3.UP, PLAT - PI / 2 + draai), Vector3(0, -24.5, 0))      # x = naar rechts, z = naar je toe
	v.T.basis = Basis(R, Vector3.UP, N) * Basis(Vector3.UP, draai)
	# hanger
	v.staf(Vector3(-4.6, 19.6, 0), Vector3(0, 21.2, 0), 0.5, 0.5, "hout", "hanger")
	v.staf(Vector3(4.6, 19.6, 0), Vector3(0, 21.2, 0), 0.5, 0.5, "hout", "hanger")
	v.staf(Vector3(0, 21.2, 0), Vector3(0, 23.4, 0), 0.35, 0.35, "ijzer", "haak")
	v.staf(Vector3(0, 23.4, 0), Vector3(1.0, 24.6, 0), 0.35, 0.35, "ijzer", "haak")
	# het lijf: een stijve klok, aan de voorkant open tot het eerste knoopsgat
	v.eigen(Vector3(0, 9.4, 0), func(q: Vector3) -> float:
		var t := clampf((q.y + 10.0) / 20.0, 0.0, 1.0)
		var rx := lerpf(8.0, 6.0, t) * (1.0 if t < 0.86 else sqrt(maxf(0.05, 1.0 - pow((t - 0.86) / 0.2, 2) * 0.5)))
		var rz := lerpf(5.6, 3.9, t)
		var d := (Vector2(q.x / rx, q.z / rz).length() - 1.0) * minf(rx, rz) + 0.16 * sin(q.x * 1.5) * (1.0 - t)
		return maxf(d, absf(q.y) - 10.0) * 0.72, 13.0, "jas_wol", "jas", {"kl": func(q: Vector3, n: Vector3) -> Variant:
			if n.y < -0.5: return ["jas_d", 6]
			if n.z > 0.1:
				if absf(q.x - 0.5) < 0.30: return ["jas_d", 5]                             # de sluiting
				if q.y > 5.4 and absf(q.x - 0.2) < (q.y - 5.4) * 0.55: return ["jas_d", 6]      # de open hals
			return _wol(q, n)})
	for s: float in [-1.0, 1.0]:                                                          # revers
		v.plaat(Vector3(s * 2.1 + 0.2, 16.4, 3.5), [[-1.8 * s, -3.4], [2.2 * s, 1.6], [1.0 * s, 3.4], [-0.6 * s, 2.6]], 0.45, "jas_d", "revers%d" % int(s), {"hoek": Vector3(-0.28, 0, 0), "toon": -1})
	for i in 4: if i != 2: v.bol(Vector3(1.9, 13.2 - i * 3.4, [4.9, 5.3, 5.6, 5.9][i]), Vector3(0.85, 0.85, 0.5), "hout_d", "knoop%d" % i, {"toon": -1})      # de derde ontbreekt
	v.stempel(Vector3(1.9, 6.4, 5.8), ["xx"], {"x": ["jas_d", 7]}, {"diep": 2.0})
	# zakken, en het papier in de linker (rechts in beeld zit de andere)
	for s: float in [-1.0, 1.0]: v.doos(Vector3(s * 4.9, 5.2, 4.3), Vector3(1.9, 0.55, 0.5), "jas_d", "zak%d" % int(s), {"hoek": Vector3(0, s * 0.35, -0.08 * s), "rond": 0.2})
	if papier > 0: v.doos(Vector3(-4.7, 5.6 + papier * 0.9, 4.2), Vector3(1.2, 0.6 + papier * 0.7, 0.16), "vel", "papier", {"hoek": Vector3(0, -0.35, 0.22), "rond": 0.05})
	# de mouwen: stijf, een eindje van het lijf af
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * 9.6, 11.4, 1.6)
		var h := Vector3(s * 10.6, 5.6, 4.0)
		if wijst and s > 0.0:
			e = Vector3(11.0, 14.6, 1.0)
			h = Vector3(16.6, 16.4, 1.0)
		v.staf(Vector3(s * 5.4, 16.8, 0), e, 2.5, 2.3, "jas_wol", "mouw%d" % int(s), {"kl": _wol})
		v.staf(e, h, 2.3, 2.4, "jas_wol", "mouw%d" % int(s), {"vloei": 0.5, "kl": _wol})
		v.staf(h, h + (h - e).normalized() * 0.7, 2.5, 2.5, "jas_d", "boord%d" % int(s))
	v.ring(Vector3(0, 18.5, 0.1), 2.5, 1.05, "jas_d", "kraag")
	return v.klaar()

## Zijn schaduw op de muur: met een kop erboven, als van een derde schildpad. Twee standen: hij knikt. Half doorzichtig.
static func schaduw(n: int) -> Art.Plaat:
	var img := Image.create_empty(64, 78, false, Image.FORMAT_RGBA8)
	var k := Color(0.16, 0.13, 0.24, 0.42)
	var in_ := func(x: int, y: int) -> bool:
		var q := Vector2(x - 32.0, y - 46.0)
		if Vector2((q.x + 2.0) / 15.0, (q.y - 2.0) / 27.0).length() < 1.0 and q.y < 29.0: return true
		if Vector2((q.x - 9.0) / 15.0, (q.y + 1.0) / 21.0).length() < 1.0: return true                          # het schild
		if Vector2((q.x + 4.0 + n * 2.0) / 9.5, (q.y + 31.0 - n * 2.0) / 9.0).length() < 1.0: return true         # de kop
		if Vector2((q.x + 12.0 + n * 2.0) / 5.0, (q.y + 28.0 - n * 3.0) / 4.0).length() < 1.0: return true        # de snuit
		return Geometry2D.get_closest_point_to_segment(q, Vector2(-12, -14), Vector2(-21, 10)).distance_to(q) < 4.5   # een mouw
	for y in 78: for x in 64:
		if not in_.call(x, y): continue
		var rand: bool = not (in_.call(x - 2, y) and in_.call(x + 2, y) and in_.call(x, y - 2) and in_.call(x, y + 2))
		if not rand or (x + y) % 2 == 0: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -32, -20)

## Het zand dat eruit valt.
static func zand(n: int) -> Art.Plaat:
	var img := Image.create_empty(14, 26, false, Image.FORMAT_RGBA8)
	for i in 16:
		var y := fposmod(Ruis.punt(i, 3, 5) * 26.0 + n * 7.0, 26.0)
		img.set_pixel(3 + int(Ruis.punt(i, 7, 5) * (4.0 + y * 0.18)), int(y), Color(["#E6CE9C", "#CDB07C", "#B3946A"][i % 3]))
	return Art.Plaat.new(img, -7, 0)

# ------------------------------------------------------------------ pakjes, koorden, schrift

static func pakje(k: String) -> Art.Plaat:
	var v := vat(0.82)
	v.T = Transform3D(Basis(Vector3.UP, 0.22 if k == "touw_r" else -0.16), Vector3.ZERO)
	v.doos(Vector3(0, 2.3, 0), Vector3(6.6, 2.3, 4.9), "kraft", "pak", {"rond": 0.5, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y > 0.7 and absf(q.x - q.z * 0.5 - 3.6) < 0.22: return -1                     # een vouw
		if absf(q.x + 0.6) < 0.6 or (absf(q.z) < 0.6 and absf(n.z) < 0.5): return [k, 3]
		return 0})
	for s: float in [-1.0, 1.0]:
		v.ring(Vector3(-0.6 + s * 1.5, 5.1, s * 0.4), 1.3, 0.48, k, "strik%d" % int(s), {"hoek": Vector3(0.3, 0, s * 0.35)})
		v.staf(Vector3(-0.6, 4.9, 0), Vector3(-0.6 + s * 2.2, 4.9, 2.8), 0.45, 0.4, k, "eind%d" % int(s))
	v.bol(Vector3(-0.6, 5.1, 0), Vector3(0.9, 0.8, 0.9), k, "knoop")
	return B.op_grond(v.klaar(), -2.0, 1.0, 14.0, 6.0)

## Een belkoord met een kwast, 74 lang; n = 0 recht, 1 naar links, 2 naar rechts, 3 er wordt aan getrokken. (0, 0) = waar het aan het plafond hangt.
static func koord(k: Array, n: int) -> Art.Plaat:
	var img := Image.create_empty(41, 92, false, Image.FORMAT_RGBA8)
	var lang := 74 if n < 3 else 82
	var s := [0.0, -7.0, 7.0, 0.0][n] as float
	for y in lang:
		var x := 20 + roundi(s * pow(y / float(lang), 2))
		var t := posmod(y - x, 4)
		for dx in range(-1, 2): img.set_pixel(x + dx, y, Color(k[1 if t < 2 else 2] if dx == 0 else (k[2] if dx < 0 else k[0 if t < 2 else 1])))
		for dx in [-2, 2]: if img.get_pixel(x + dx, y).a == 0.0: img.set_pixel(x + dx, y, Color(k[3]))
	var x0 := 20 + roundi(s)
	for y in range(-2, 16):
		var w := [2, 3, 3, 2, 2, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 5, 5, 4][y + 2] as int
		for dx in range(-w - 1, w + 2):
			var q := Vector2i(x0 + dx + roundi(s * y * 0.03), lang + y)
			if q.y >= 92 or q.x < 0 or q.x > 40: continue
			if absi(dx) == w + 1: img.set_pixelv(q, Color(k[3]))
			elif y < 3: img.set_pixelv(q, Color("#F4C95E") if dx >= 0 else Color("#C99142"))
			else: img.set_pixelv(q, Color(k[3]) if y == 15 and posmod(dx, 2) == 0 else Color(k[0 if dx > 1 else (1 if dx > -2 else 2)] if posmod(dx, 3) != 0 else k[2]))
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - 20, u.position.y)
const ROOD := ["#EE8F7C", "#D2594F", "#A83F45", "#6B2F3C"]
const BLAUW := ["#8FB9E0", "#5C8CC2", "#426B9E", "#2F466E"]

## Het huishoudboek: een schrift met een gemarmerde kaft en een wit etiket.
static func schrift() -> Art.Plaat:
	var v := vat(0.80)
	v.doos(Vector3(0, 0.8, 0), Vector3(5.2, 0.8, 6.6), "nacht", "schrift", {"rond": 0.2, "as": Basis(Vector3.UP, 0.12), "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y < 0.6: return ["blad", 3] if absf(q.y) < 0.5 and q.x > -4.6 else ["hout_d", 4]
		if q.x < -3.9: return ["stof_r", 4]
		if absf(q.x - 0.6) < 2.9 and absf(q.z + 2.2) < 1.7: return ["inkt", 1] if absf(q.z + 2.2) < 0.25 and absf(q.x - 0.6) < 2.2 else ["vel", 2]
		return 2 if Ruis.vlek(q.x * 2.2 + 40.0, q.z * 2.2 + 40.0, 2.4, 3) > 0.56 else 0})
	return B.op_grond(v.klaar(), -2.0, 1.0, 13.0, 6.0)

# ------------------------------------------------------------------ het trommeltje

const KNOPEN := ["#C4615C", "#5C8CC2", "#F0E3C8", "#6E9E62", "#8E7BBF", "#D9A050", "#6B5648"]

## Rond en goud, met een rode streep: hetzelfde blik als Siem tegen zijn borst houdt (kern/dieren/schildpad@trommel.gd).
static func trommel(open: bool) -> Art.Plaat:
	var v := vat(0.94)
	var wand := func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.y) > 0.75: return 0
		if absf(q.y + 0.6) < 0.55: return ["stof_r", 3]
		var b := Vector2(fposmod(atan2(q.z, q.x) * 2.6 + 20.0, 2.0) - 1.0, (q.y - 1.5) * 0.7)           # boogjes: een brug, steeds opnieuw
		return ["band", 5] if absf(b.length() - 0.62) < 0.16 and b.y > -0.1 else 0
	if not open:
		v.bus(Vector3(0, 2.6, 0), 2.6, 5.4, 5.4, "blikgoud", "bus", {"rond": 0.5, "kl": wand})
		v.bus(Vector3(0, 5.5, 0), 0.8, 5.8, 5.6, "blikgoud", "deksel", {"rond": 0.5, "toon": 1, "kl": func(q: Vector3, n: Vector3) -> Variant:
			var r := Vector2(q.x, q.z).length()
			if n.y > 0.7 and r < 3.7: return ["vel", 3 if r < 3.2 else 5]
			return ["band", 4] if n.y < 0.7 and absf(q.y + 0.4) < 0.2 else 0})
		v.bol(Vector3(0, 6.7, 0), Vector3(1.0, 0.9, 1.0), "goud", "knopje")
		return B.op_grond(v.klaar(), -2.0, 1.0, 15.0, 6.5)
	v.draai(Vector3.ZERO, [[0, 0.1], [5.2, 0.0], [5.4, 0.4], [5.4, 4.8], [4.9, 4.8], [4.9, 2.2], [0, 2.2]], "blikgoud", "bus", {"rond": 0.2, "kl": func(q: Vector3, n: Vector3) -> Variant: return wand.call(q - Vector3(0, 2.6, 0), n) if Vector2(q.x, q.z).length() > 5.0 else 2})
	v.bus(B.RECHTS * 9.6 + Vector3(0, 0.9, 0) + B.VOOR * 1.0, 0.8, 5.6, 5.8, "blikgoud", "deksel", {"rond": 0.4, "hoek": Vector3(0.10, 0, 0.10), "kl": func(q: Vector3, n: Vector3) -> Variant:
		var r := Vector2(q.x, q.z).length()
		return ["vel", 3 if r < 3.2 else 5] if n.y > 0.7 and r < 3.7 else 0})
	v.bol(B.RECHTS * 9.6 + Vector3(0, 2.1, 0) + B.VOOR * 1.0, Vector3(1.0, 0.9, 1.0), "goud", "knopje")
	v.doos(Vector3(1.0, 4.3, -0.6), Vector3(3.2, 0.2, 1.8), "papier", "kaartje", {"hoek": Vector3(0.14, 0.5, 0.10), "rond": 0.05, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["stof_r", 4] if absf(q.z) < 0.35 and absf(q.x) < 2.3 else 0})
	v.draad([Vector3(-4.0, 3.6, 1.0), Vector3(-2.0, 4.4, -1.4), Vector3(-0.6, 3.8, 1.8), Vector3(1.0, 4.4, 3.0), Vector3(3.2, 3.6, 2.6)], 0.5, "touw_b", "lint")
	var n := 0
	for q: Array in [[-3.2, 0.2], [-1.6, 2.2], [-2.4, -2.4], [0.2, -3.6], [-1.0, 0.2], [1.8, 2.0], [3.4, 0.8]]:
		v.bus(Vector3(q[0], 3.5 + 0.2 * (n % 3), q[1]), 0.35, 1.15, 1.1, ["stof_r", "blauw", "vel", "groen", "paars", "goud", "hout_d"][n], "k%d" % n, {"rond": 0.2, "kl": func(l: Vector3, _n: Vector3) -> Variant: return ["nacht", 6] if Vector2(absf(l.x) - 0.35, l.z).length() < 0.25 else 0})
		n += 1
	return B.op_grond(v.klaar(), 8.0, 1.0, 29.0, 7.5)

## Een losse knoop, van voren; n = 0 tot 6. Nummer 6, de bruine, is van de wollen jas.
static func knoop(n: int) -> Art.Plaat:
	var img := Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	var k := Color(KNOPEN[n])
	var r: float = [5.0, 4.6, 5.4, 4.2, 5.0, 4.6, 5.6][n]
	for y in 13: for x in 13:
		var q := Vector2(x - 6, y - 6)
		var d := q.length()
		if d > r: continue
		var l := q.normalized().dot(Vector2(0.6, -0.8)) if d > 0.0 else 0.0
		var c := k
		if d > r - 1.0: c = k.darkened(0.42)
		elif d > r - 2.2: c = k.lightened(0.34) if l > 0.25 else (k.darkened(0.16) if l < -0.35 else k.lightened(0.10))
		for g: Vector2 in ([Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)] if n % 2 == 0 else [Vector2(-1, 0), Vector2(1, 0)]): if q.distance_to(g) < 0.6: c = k.darkened(0.62)
		img.set_pixel(x, y, c)
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - 6, u.position.y - 6)

## Het tramkaartje: voor (met een verbleekt stempel) en achter (potlood), plat op tafel.
static func kaartje(achter: bool) -> Art.Plaat:
	var v := vat(0.80)
	v.doos(Vector3(0, 0.25, 0), Vector3(5.6, 0.22, 3.3), "papier", "kaart", {"as": Basis(Vector3.UP, PLAT), "rond": 0.05, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y < 0.6: return 0
		if Vector2(q.x - 4.6, q.z).length() < 0.8: return ["nacht", 6]
		if achter: return ["inkt", 1] if absf(q.x) < 3.8 - 0.8 * (floori(q.z + 10.0) % 3) and fposmod(q.z + 10.0 + q.x * 0.10, 1.4) < 0.42 else 0
		if absf(absf(q.z) - 2.6) < 0.25 and absf(q.x) < 5.0: return ["stof_r", 3]
		if absf(q.z + 1.0) < 0.45 and absf(q.x + 0.8) < 2.8: return ["stof_r", 4]
		if absf(Vector2(q.x - 1.6, q.z - 0.8).length() - 1.3) < 0.25: return ["blauw", 1]
		return ["inkt", 2] if absf(q.z - 0.9) < 0.25 and q.x < -0.6 and q.x > -4.0 else 0})
	return B.op_grond(v.klaar(), -1.0, 0.8, 11.0, 4.4)

# ------------------------------------------------------------------ de poppetjes, de speld, de map

## Een kartonnen poppetje: de broer uitgeknipt, met een witte rand en een voetje. kleur: rood of blauw. (0, 0) = het voetje.
static func poppetje(kleur: String) -> Art.Plaat:
	var p: Art.Plaat = B.uit_kast("beeld/dieren/schildpad@" + kleur, "schildpad@%s/rust/%d" % [kleur, 0 if kleur == "rood" else 3])
	const M := 4
	var b := p.img.get_width() + M * 2
	var h := p.img.get_height() + M * 2
	var img := Image.create_empty(b, h + 4, false, Image.FORMAT_RGBA8)
	var vol := func(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < p.img.get_width() and y < p.img.get_height() and p.img.get_pixel(x, y).a > 0.0
	for y in h: for x in b:
		var d := 99.0
		for dy in range(-3, 4): for dx in range(-3, 4): if vol.call(x - M + dx, y - M + dy): d = minf(d, Vector2(dx, dy).length())
		if d <= 2.2: img.set_pixel(x, y, Color("#FFFBF0") if x < b * 0.62 or y < h * 0.5 else Color("#EFE6D6"))
		elif d <= 3.1: img.set_pixel(x, y, Color("#8C7A78"))
	for y in p.img.get_height(): for x in p.img.get_width():
		var k := p.img.get_pixel(x, y)
		if k.a > 0.0: img.set_pixel(x + M, y + M, Color(roundf(k.r * 10.0) / 10.0, roundf(k.g * 10.0) / 10.0, roundf(k.b * 10.0) / 10.0))      # gedrukt, in minder kleuren
	var m := M - p.dx
	for x in range(-11, 12):                                                                # het voetje
		for y in 5:
			var q := Vector2i(m + x, h - 4 + y)
			if q.x < 0 or q.x >= b or q.y >= h + 4 or absi(x) > 11 - absi(y - 2): continue
			img.set_pixelv(q, Color("#8A6549") if y == 4 or absi(x) == 11 - absi(y - 2) else Color(["#E2BD8C", "#C9A06E", "#C9A06E", "#A9815A"][mini(y, 3)]))
	return Art.Plaat.new(img, -m, -h + 1)

## De speld met een vlaggetje (*twaalf uur 's nachts*): een donkerblauw vlaggetje met een maan. (0, 0) = de punt.
static func speld(n: int) -> Art.Plaat:
	var img := Image.create_empty(24, 32, false, Image.FORMAT_RGBA8)
	for y in range(6, 31): img.set_pixel(6, y, Color("#C9D2DE") if y % 5 != 0 else Color("#8E9AB0")); img.set_pixel(5, y, Color("#6A7390")) if y < 28 else null
	for y in 12: for x in 15:
		var w := roundi(sin(x * 0.5 + n * 1.6) * 0.9)
		if x > 11 and absi(y - 6) < x - 10: continue
		var k := Color("#4A4F86") if y > 0 and y < 11 else Color("#31345E")
		var d := Vector2(x - 6, y - 6).length()
		if d < 3.2 and Vector2(x - 7.4, y - 5.2).length() > 2.5: k = Color("#FFE9A0")
		img.set_pixel(7 + x, 7 + y + w, k)
	for q: Array in [[5, 4], [6, 4], [7, 4], [4, 5], [5, 5], [6, 5], [7, 5], [8, 5], [5, 6], [6, 6], [7, 6], [6, 3]]: img.set_pixel(q[0], q[1], Color("#F08A78") if q[0] > 5 and q[1] < 5 else Color("#CF5B54"))
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - 6, u.position.y - 31)

## De kartonnen map met een elastiek: dicht, of open met papieren erin.
static func map_(open: bool) -> Art.Plaat:
	var v := vat(0.92)
	v.T = Transform3D(Basis(Vector3.UP, PLAT), Vector3.ZERO)
	if open:
		v.doos(Vector3(-8.0, 0.4, 0), Vector3(7.6, 0.35, 5.6), "karton", "flap", {"rond": 0.1, "toon": -1})
		v.doos(Vector3(7.8, 0.4, 0), Vector3(7.6, 0.35, 5.6), "karton", "map", {"rond": 0.1})
		for i in 4: v.doos(Vector3(7.4 + [0.4, -0.8, 0.9, -0.2][i], 1.0 + i * 0.35, [0.3, -0.5, 0.4, 0.1][i]), Vector3(5.6, 0.14, 4.3), ["creme", "vel", "etiket", "vel"][i], "p%d" % i, {"hoek": Vector3(0, [0.1, -0.12, 0.2, -0.05][i], 0), "rond": 0.03, "kl": func(q: Vector3, n: Vector3) -> Variant: return ["inkt", 1] if i == 3 and n.y > 0.5 and absf(q.x) < 4.2 and absf(q.z) < 3.2 and fposmod(q.z + 10.0, 1.35) < 0.45 else 0})
		return B.op_grond(v.klaar(), -2.0, 1.0, 40.0, 8.0)
	v.doos(Vector3(0, 0.9, 0), Vector3(7.6, 0.9, 5.6), "karton", "map", {"rond": 0.25, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y < 0.6: return ["vel", 3] if absf(q.y) < 0.45 and q.x > -7.0 else 0
		if absf(q.x - 5.0) < 0.42: return ["elastiek", 3]
		if absf(q.x + 1.2) < 3.6 and absf(q.z + 1.0) < 1.5: return ["vel", 3]
		return 0})
	return B.op_grond(v.klaar(), -2.0, 1.0, 20.0, 7.0)

static func dingen() -> Dictionary:
	var d := {"jas_lamp": jas.bind(0.0), "jas_lamp#draait": jas.bind(-0.5), "jas_lamp#wijst": jas.bind(-0.25, true), "jas_lamp#papier1": jas.bind(0.0, false, 1), "jas_lamp#papier2": jas.bind(0.0, false, 2),
		"pakje_rood": pakje.bind("touw_r"), "pakje_blauw": pakje.bind("touw_b"), "schrift": schrift, "trommel#dicht": trommel.bind(false), "trommel#open": trommel.bind(true), "tramkaart#voor": kaartje.bind(false), "tramkaart#achter": kaartje.bind(true),
		"poppetje_rood": poppetje.bind("rood"), "poppetje_blauw": poppetje.bind("blauw"), "map#dicht": map_.bind(false), "map#open": map_.bind(true)}
	for n in 2:
		d["jas_schaduw#%d" % n] = schaduw.bind(n)
		d["speld#%d" % n] = speld.bind(n)
	for n in 3: d["zand#%d" % n] = zand.bind(n)
	for n in 4:
		d["koord_rood#%d" % n] = koord.bind(ROOD, n)
		d["koord_blauw#%d" % n] = koord.bind(BLAUW, n)
	for n in 7: d["knoop#%d" % n] = knoop.bind(n)
	return d
