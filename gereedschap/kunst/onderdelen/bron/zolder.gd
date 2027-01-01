# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Dingen bij verhaal 3 van Bron: de handpers van Aanhaal met groene inkt, de lijst aan de balk, wat er van jouw prikbord verdween, bladen die wegwaaien, het luik in het plafond van de redactie; en de lantaarn op de pontkade (verhaal 2).
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const PLAT := PI / 4
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

## De oude handpers, recht van voren. n: 0 rust, 1 de hefboom omlaag en de plaat erop, 2 er ligt een vel met een regel. (0, 0) = het midden onderaan.
static func handpers(n: int) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.86
	v.T = Transform3D(Basis(Vector3.UP, PLAT), Vector3.ZERO)             # x = naar rechts, z = naar je toe
	var neer := 1.5 if n == 1 else 0.0
	for s: float in [-1.0, 1.0]:
		v.draai(Vector3(s * 7.2, 0, 0), [[0, 0], [2.0, 0], [1.7, 1.2], [1.0, 2.2], [1.0, 9.0], [1.5, 10.0], [1.0, 11.0], [1.0, 24.0], [1.6, 25.0], [0, 25.4]], "ijzer", "zuil%d" % int(s), {"rond": 0.15})
		for z: float in [-3.4, 3.4]: v.staf(Vector3(s * 7.2, 1.6, 0), Vector3(s * 8.4, 0.6, z), 1.0, 0.8, "ijzer", "zuil%d" % int(s), {"vloei": 0.4})
	# de kroon: een boog met een gouden krul
	v.eigen(Vector3(0, 26.0, 0), func(q: Vector3) -> float: return (maxf(maxf(absf(q.x) - 9.4, absf(q.z) - 1.7), absf(q.y - 1.6 + q.x * q.x * 0.022) - 2.0)) * 0.8 - 0.2, 11.0, "ijzer", "kroon", {"kl": func(q: Vector3, nn: Vector3) -> Variant: return ["goud", 3] if nn.y < 0.5 and absf(q.y - 1.6 + q.x * q.x * 0.022) < 0.45 and absf(q.x) < 8.0 else 0})
	v.bol(Vector3(0, 30.4, 0), Vector3(1.7, 1.9, 1.7), "goud", "bol")
	# de schroef en de drukplaat
	v.bus(Vector3(0, 21.6 - neer, 0), 3.2, 1.5, 1.5, "staal", "schroef", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -2 if fposmod(q.y + 20.0, 1.1) < 0.4 else 0})
	v.doos(Vector3(0, 17.0 - neer, 0), Vector3(5.8, 1.2, 4.4), "ijzer", "plaat", {"rond": 0.3, "kl": func(q: Vector3, nn: Vector3) -> Variant: return ["goud", 4] if nn.y < 0.5 and absf(q.y) < 0.25 else 0})
	# het bed, met groene inkt, en een vel
	v.doos(Vector3(0, 11.0, 1.4), Vector3(6.6, 0.9, 6.2), "hout", "bed", {"rond": 0.25})
	v.doos(Vector3(0, 12.4, 1.4), Vector3(5.4, 0.5, 5.0), "groen_d", "inkt", {"rond": 0.15, "kl": func(q: Vector3, nn: Vector3) -> Variant: return 2 if nn.y > 0.5 and Ruis.vlek(q.x * 1.4 + 20.0, q.z * 1.4 + 20.0, 2.2, 5) > 0.6 else 0})
	if n == 2: v.doos(Vector3(0.3, 13.2, 3.0), Vector3(4.4, 0.16, 4.2), "vel", "vel", {"rond": 0.03, "hoek": Vector3(0.05, 0.08, 0), "kl": func(q: Vector3, nn: Vector3) -> Variant: return ["groen_d", 4] if nn.y > 0.5 and absf(q.x) < 3.6 and absf(q.z) < 0.5 else 0})
	# de hefboom met een houten greep
	var h := Vector3(13.6, 23.4, 3.0) if n != 1 else Vector3(10.6, 15.0, 8.4)
	v.staf(Vector3(0.6, 20.4 - neer, 0.6), h, 0.8, 0.75, "ijzer", "boom")
	v.staf(h, h + (h - Vector3(0.6, 20.4, 0.6)).normalized() * 3.4, 1.25, 1.1, "hout", "greep")
	# een rol met inkt tegen de voet
	v.bus(Vector3(-10.4, 2.0, 4.0), 2.8, 1.8, 1.8, "groen_d", "rol", {"as": Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, PI / 2), "rond": 0.3})
	v.staf(Vector3(-10.4, 2.0, 4.0), Vector3(-13.6, 5.6, 2.4), 0.5, 0.6, "hout", "rolsteel")
	return B.op_grond(v.klaar(), -3.0, 1.0, 29.0, 8.0)

## De lijst aan de balk: een lang vel met regels in groene inkt (*Buiten*). (0, 0) = de punaise. n = 0 stil, 1 hij waait op.
static func lijst(n: int) -> Art.Plaat:
	var img := Image.create_empty(60, 60, false, Image.FORMAT_RGBA8)
	for y in range(2, 54):
		var w := roundi(sin(y * 0.16) * (y / 16.0) * (1.0 if n == 1 else 0.15) + (y * 0.10 if n == 1 else 0.0))
		for x in range(-14, 15):
			var k := Color("#FBF3DF") if x > -11 else Color("#E5D9C6")
			if y > 50 and absi(x) > 12: continue
			if y in [7, 8] and absi(x) < 8: k = Color("#3E7B58")
			elif y > 12 and y < 50 and y % 4 == 1 and x > -12 and x < 12 - int(Ruis.punt(y, 3, 7) * 9.0): k = Color("#5E9C74") if Ruis.punt(x, y, 5) > 0.14 else k
			if absi(x) == 14 or y in [2, 53]: k = Color("#B8A68F")
			img.set_pixel(22 + x + w, y, k)
	for q: Array in [[21, 2], [22, 2], [23, 2], [21, 3], [22, 3], [23, 3], [22, 1], [22, 4]]: img.set_pixel(q[0], q[1], Color("#E58A7C") if q[1] < 3 else Color("#C5524F"))
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - 22, u.position.y - 2)

## Alles wat ooit op jouw prikbord hing, op een hoop, met de gaten er nog in.
static func resten() -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.80
	var n := 0
	for q: Array in [[-5.0, -2.0, 0.3, "creme", 3.6, 4.6], [3.6, -3.4, -0.4, "vel", 3.8, 4.8], [-1.6, 2.6, 0.9, "etiket", 4.2, 3.0], [5.2, 2.6, 0.2, "vel", 3.2, 4.2], [0.4, -0.6, -0.2, "creme", 3.8, 4.8]]:
		var gat := Vector2(Ruis.punt(n, 1, 4) * 3.0 - 1.5, Ruis.punt(n, 2, 4) * 3.0 - 1.5)
		v.doos(Vector3(q[0], 0.5 + n * 0.5, q[1]), Vector3(q[4], 0.15, q[5]), q[3], "p%d" % n, {"hoek": Vector3(0.04 * (n % 3 - 1), q[2], 0.04), "rond": 0.03, "kl": func(l: Vector3, nn: Vector3) -> Variant:
			if nn.y < 0.5: return 0
			if absf(l.x - gat.x) < 1.5 and absf(l.z - gat.y) < 0.6: return ["hout_d", 6]                # hier is een woord uitgeknipt
			return ["inkt", 1] if absf(l.x) < float(q[4]) - 0.8 and absf(l.z) < float(q[5]) - 0.9 and fposmod(l.z + 10.0, 1.4) < 0.45 else 0})
		n += 1
	v.T = Transform3D(Basis(Vector3.UP, -0.3), Vector3(-6.6, 1.6, 5.6))
	v.doos(Vector3(0, 0.9, 0), Vector3(4.0, 0.9, 3.2), "kaft_r", "boek", {"rond": 0.25, "kl": func(l: Vector3, nn: Vector3) -> Variant: return ["blad", 3] if nn.y < 0.5 and absf(l.y) < 0.5 and l.x > -3.4 else (["goud", 3] if nn.y > 0.7 and absf(l.x) < 2.0 and absf(l.z) < 0.9 else 0)})
	return B.op_grond(v.klaar(), -2.0, 1.0, 19.0, 9.0)

## Een krantenblad in de wind, vier standen.
static func blad(n: int) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.84
	v.T = Transform3D(Basis(Vector3.UP, PLAT) * Basis.from_euler([Vector3(0.9, 0.2, 0.3), Vector3(0.3, -0.3, -0.5), Vector3(-0.5, 0.1, 0.2), Vector3(1.5, 0.4, -0.3)][n]), Vector3(0, 7, 0))
	var bol: float = [0.05, -0.05, 0.06, 0.04][n]
	v.eigen(Vector3.ZERO, func(q: Vector3) -> float: return maxf(maxf(absf(q.x) - 6.4, absf(q.z) - 4.6), absf(q.y - bol * q.x * q.x + 0.9) - 0.22) * 0.55, 8.5, "vel", "blad", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
		if absf(q.x) < 0.3: return -1
		if absf(q.x) > 5.7 or absf(q.z) > 3.9: return 0
		if q.z < -2.5: return ["inkt", 3]
		if q.x > 1.0 and q.z > -1.6 and q.z < 1.4: return ["foto", 3]
		return ["inkt", 1] if fposmod(q.z + 10.0, 1.2) < 0.44 else 0})
	return v.klaar()

const HOUT := ["#B98A68", "#9C6E55", "#7E5547", "#62403C", "#482F33", "#332328"]
## Het luik in het plafond van de redactie, boven het raam: dicht, kier (er steekt een groen veertje uit) of open (het hangt omlaag). Op pixel (0, 0) van de plek; Enzo hangt met open aan (236, 31).
static func luik(stand: String) -> Art.Plaat:
	var img := Image.create_empty(270, 64, false, Image.FORMAT_RGBA8)
	for y in range(6, 30):
		var t := (y - 6) / 23.0
		var half := lerpf(23.0, 30.0, t)
		for x in range(200, 268):
			var q := x - 236.0
			if absf(q) > half: continue
			var k: Color
			if absf(q) > half - 3.0 or y < 9 or y > 26: k = _uit(HOUT, 1.2 + (1.4 if q < 0.0 else 0.0) + (1.5 if absf(q) > half - 1.0 or y in [6, 29] else 0.0) - (1.0 if y in [27] else 0.0), x, y)
			elif stand == "open": k = _uit(["#3A2A30", "#2A2028", "#1E1822"], 0.4 + (1.0 - t) * 1.6 + absf(q) / 40.0, x, y) if y > 12 else _uit(["#F6C67E", "#B5775C", "#5D404F"], 0.6 + absf(q) / 16.0 + (y - 9) * 0.3, x, y)
			elif stand == "kier" and y > 22: k = Color("#241C26")
			else:
				var plank := fposmod(q / lerpf(0.78, 1.0, t) + 40.0, 13.0)
				k = _uit(HOUT, 2.0 + (1.6 if plank < 1.0 else 0.0) + (Ruis.vlek(x * 0.16, y * 0.9, 2.5, 6) - 0.5) * 1.2, x, y)
				if absf(q) < 5.0 and y > 15 and y < 21 and Vector2(q / 4.6, (y - 17.8) / 2.8).length() < 1.0 and Vector2(q / 3.2, (y - 17.8) / 1.5).length() > 1.0: k = Color("#C9A25E") if q > 0.0 else Color("#8E6A48")
			img.set_pixel(x, y, k)
	if stand == "open":                                                  # het deurtje hangt naar beneden, recht naar je toe
		for y in range(27, 50): for x in range(209, 264):
			var q := x - 236.0
			if absf(q) > 26.0: continue
			var plank := fposmod(q + 39.0, 13.0)
			var k := _uit(HOUT, 1.0 + (1.8 if plank < 1.0 else 0.0) + (Ruis.vlek(x * 0.16, y * 0.9, 2.5, 6) - 0.5) * 1.2 + (2.2 if absf(q) > 25.0 or y in [27, 49] else 0.0), x, y)
			if y in [31, 32, 44, 45] and absf(q) < 24.0: k = _uit(HOUT, 2.4 if y in [31, 44] else 3.6, x, y)
			if Vector2(q / 4.6, (y - 38.5) / 3.4).length() < 1.0 and Vector2(q / 3.0, (y - 38.5) / 1.9).length() > 1.0: k = Color("#C9A25E") if q > 0.0 else Color("#8E6A48")
			img.set_pixel(x, y, k)
	if stand == "kier":                                                  # het veertje
		for i in 9:
			var p := Vector2i(244 + i / 2, 25 + i)
			img.set_pixel(p.x, p.y, Color("#4F8A5C"))
			for d in range(1, [1, 2, 3, 3, 3, 3, 2, 2, 1][i] + 1):
				img.set_pixel(p.x + d, p.y, Color("#9AD08A")); img.set_pixel(p.x - d, p.y, Color("#6FB273"))
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x, u.position.y)

## De lantaarn op de pontkade: die van de gracht, uit of aan, ook overdag.
static func lantaarn(aan: bool) -> Art.Plaat:
	var p: Art.Plaat = B.uit_kast("plekken/gracht/dingen", "lantaarn#0")
	if not aan: return p
	var img: Image = p.img.duplicate()
	for y in mini(40, img.get_height()): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.0 and k.get_luminance() > 0.66: img.set_pixel(x, y, Color("#FFF3C4") if k.get_luminance() > 0.84 else Color("#FFD98A"))
	return Art.Plaat.new(img, p.dx, p.dy)

static func dingen() -> Dictionary:
	var d := {"prikbordresten": resten, "lantaarn_kade#uit": lantaarn.bind(false), "lantaarn_kade#aan": lantaarn.bind(true)}
	for n in 3: d["handpers#%d" % n] = handpers.bind(n)
	for n in 2: d["lijst_balk#%d" % n] = lijst.bind(n)
	for n in 4: d["blad_waait#%d" % n] = blad.bind(n)
	for s: String in ["dicht", "kier", "open"]: d["luik_plafond#" + s] = luik.bind(s)
	return d
