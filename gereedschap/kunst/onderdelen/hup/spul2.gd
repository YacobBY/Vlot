# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/spul1.gd"
## Verhaal 2 van Hup: er woont iemand in Krul. De paddenstoelen waar de bus stopt, wat er onder de rand van zijn huisje uit steekt, wat Mier bij zich heeft, en een dag aan zee bij een plas.
## Dingen uit het slakkenhuis (mat, muts, mand, papiermaan, koffer) komen daar vandaan: dezelfde platen, in stukken.
const Raampje := preload("res://onderdelen/hup/raampje.gd")
const RUPS := [Color("#B9DE62"), Color("#A3CF52"), Color("#8ABD4A"), Color("#6FA145"), Color("#54803F"), Color("#3F5E35")]

static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _rij(img: Image, x: int, y: int, rijen: Array, kl: Dictionary) -> void:
	for j in rijen.size(): for i in (rijen[j] as String).length():
		if rijen[j][i] != "." and x + i >= 0 and y + j >= 0 and x + i < img.get_width() and y + j < img.get_height(): img.set_pixel(x + i, y + j, kl[rijen[j][i]])

static func uit_huis(naam: String) -> Art.Plaat: return uit_kast("plekken/slakkenhuis/dingen", naam)

# ------------------------------------------------------------------ de haltes

## Een paddenstoel als bushalte: een dak om onder te staan, een rond bord met een slakkenhuis erop, en een belletje aan een draadje. n: 0 stil, 1 en 2 het belletje slaat (ting).
## nr 0 de rode met witte stippen, 1 de oranje, platter en met een tweede kleintje ernaast. (0, 0) = de voet.
static func halte(nr: int, n: int, maat := 1.0) -> Art.Plaat:
	var v := _vat(maat)
	var rood := nr == 0
	var onder := 23.0 if rood else 20.5
	# de steel, met een rokje
	v.draai(Vector3.ZERO, lijn_([[0, 0], [4.1, 0.0], [3.7, 1.6], [2.7, 6.0], [2.4, 13.0], [2.7, onder + 1.0]]) + [[0, onder + 1.0]], "steel_w", "steel", {"rond": 0.3})
	v.draai(Vector3(0, onder - 4.6, 0), [[2.0, 1.6], [4.6, -0.9], [4.9, -0.5], [2.6, 2.4]], "room_w", "rokje", {"rond": 0.25})
	# de hoed: onder de lamellen, boven een bol met stippen
	var r := Vector3(11.8, 8.8, 11.8) if rood else Vector3(12.6, 6.6, 12.6)
	var stippen: Array = [[0.10, 0.95, 0.05, 2.6], [0.75, 0.55, 0.45, 2.3], [-0.25, 0.60, 0.80, 2.0], [0.90, 0.42, -0.30, 1.8], [0.30, 0.45, 0.95, 1.5], [-0.75, 0.60, 0.35, 1.9], [0.20, 0.72, -0.62, 1.6], [0.62, 0.20, 0.80, 1.2], [-0.62, 0.28, 0.85, 1.4]]
	var kl := func(q: Vector3, nn: Vector3) -> Variant:
		if nn.y < -0.5: return ["lamel", 5 if absf(fposmod(atan2(q.z, q.x) * 7.0, 1.0) - 0.5) < 0.18 else 4]
		for s: Array in stippen:
			var m := Vector3(s[0], s[1], s[2]).normalized() * r
			if q.distance_to(m) < float(s[3]): return ["stip_w", 3]
		return 0
	v.bol(Vector3(0, onder, 0), r, "hoedrood" if rood else "oranje", "hoed", {"kl": kl})
	v.doos(Vector3(0, onder - 10.0, 0), Vector3(20, 10.0, 20), "", "hoed", {"weg": true, "rond": 0.0})
	# het bord: een slakkenhuis, want hier stopt de slak
	var bord := Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Basis(RECHTS, Vector3.UP, VOOR) * Vector3(0, 9.2, 3.2))
	v.T = bord
	v.bus(Vector3.ZERO, 0.35, 3.9, 3.9, "blauw_d", "bord", {"as": Basis(Vector3.RIGHT, PI / 2.0), "rond": 0.15, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var s := Vector2(q.x, q.z)
		if s.length() > 3.15: return 0
		if s.length() > 2.5: return ["stip_w", 3]
		var f := fposmod(s.length() / 1.25 - s.angle() / TAU + 0.35, 1.0)
		return ["oranje", 6] if f < 0.30 or s.length() < 0.35 else ["oranje", 2]})
	# het belletje
	var zwaai: float = [0.0, 0.34, -0.34][n]
	var hang := Basis(RECHTS, Vector3.UP, VOOR) * Vector3(8.6, onder - 0.2, 1.0)
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR) * Basis(Vector3.BACK, zwaai), hang)
	v.staf(Vector3(0, 0, 0), Vector3(0, -3.2, 0), 0.22, 0.22, "hout_d", "touwtje")
	v.draai(Vector3(0, -6.6, 0), lijn_([[0, 3.6], [0.9, 3.5], [1.4, 2.6], [1.6, 1.2], [2.5, 0.1]]) + [[2.2, 0], [0, 0.2]], "goud", "bel", {"rond": 0.15})
	v.bol(Vector3(0.0 - zwaai * 1.6, -6.9, 0), Vector3(0.75, 0.75, 0.75), "goud", "klepel", {"toon": 2})
	v.T = Transform3D.IDENTITY
	if not rood:                                                 # een kleintje ernaast, als bankje
		var m := Vector3(-3.2, 0, 8.4)
		v.draai(m, [[0, 0], [1.7, 0], [1.3, 1.2], [1.3, 4.0], [0, 4.0]], "steel_w", "steeltje", {"rond": 0.2})
		v.bol(m + Vector3(0, 3.8, 0), Vector3(4.2, 2.6, 4.2), "oranje", "hoedje", {"kl": func(q: Vector3, nn: Vector3) -> Variant: return ["lamel", 4] if nn.y < -0.5 else (["stip_w", 3] if q.distance_to(Vector3(1.6, 1.9, 1.4)) < 1.1 or q.distance_to(Vector3(-1.9, 1.7, 1.8)) < 0.9 else 0)})
		v.doos(m + Vector3(0, -0.2, 0), Vector3(6, 4.0, 6), "", "hoedje", {"weg": true, "rond": 0.0})
	if maat < 1.0: return v.klaar()
	var p := op_grond(v.klaar(), -6, 2, 20, 7)
	if n > 0:
		var img := _leeg(9, 9)
		_rij(img, 0, 0, [["..a..", ".a...", "a...."], ["a....", ".a...", "..a.."]][n - 1], {"a": Color("#FFF6CC")})
		p = stapel([[p, 0, 0], [Art.Plaat.new(img, 33 if n == 1 else 15, -32 if rood else -28), 0, 0]])
	return p

# ------------------------------------------------------------------ onder de rand van het huisje

## (0, 0) = de onderrand van Kruls huisje, aan de achterkant (links als hij naar rechts kijkt); alles steekt naar links uit, en het huisje zit eroverheen. Spiegelen mag.
static func uit_mat(n: int) -> Art.Plaat:
	var img := _leeg(34, 26)
	var b := [Palet.BLAUW[2], Palet.BLAUW[1], Palet.BLAUW[3]]
	for x in 30:
		var t := x / 29.0                                          # 0 = het vrije eind, 1 = bij het huisje
		var golf: float = sin(t * 4.0 + n * 2.1) * (1.0 - t) * 4.5 + (1.0 - t) * [-3.0, 1.0, -5.0][n]
		var y0 := 12.0 + golf
		for j in 7:
			var y := int(y0) + j
			var streep := posmod(x + 1, 10) < 5
			var k: Color = (Palet.WITHOUT[0] if streep else b[0])
			if j == 0: k = b[1] if not streep else Color.WHITE
			elif j >= 5: k = b[2] if not streep else Palet.WITHOUT[2]
			if y >= 0 and y < 26: img.set_pixel(x + 3, y, k)
		if y0 > 1: img.set_pixel(x + 3, int(y0) - 1, Color("#44658F"))
		if int(y0) + 7 < 26: img.set_pixel(x + 3, int(y0) + 7, Color("#44658F"))
	var e: int = int(12.0 + sin(n * 2.1) * 4.5 + [-3.0, 1.0, -5.0][n])
	for j in 8:                                                    # de franje
		if e + j < 1 or e + j > 24: continue
		img.set_pixel(2, e + j, Palet.WITHOUT[0] if j % 2 == 0 else Color("#8E82A8"))
		if j % 2 == 0: for i in 2: img.set_pixel(i, e + j, Palet.WITHOUT[0] if i == 1 else Palet.WITHOUT[2])
	return Art.Plaat.new(img, -32, -17)

static func _gekanteld(p: Art.Plaat, links := true) -> Image:       # een kwartslag
	var i := p.img.duplicate() as Image
	i.convert(Image.FORMAT_RGBA8)
	for y in i.get_height(): for x in i.get_width(): if i.get_pixel(x, y).a < 0.9: i.set_pixel(x, y, Color(0, 0, 0, 0))      # zonder schaduw
	i.rotate_90(COUNTERCLOCKWISE if links else CLOCKWISE)
	return i.get_region(i.get_used_rect())

## Eerst alleen de punt met het bolletje, dan de hele muts. n: 0 en 1 de punt (hij zwaait), 2 bijna helemaal.
static func uit_muts(n: int) -> Art.Plaat:
	var i := _gekanteld(uit_huis("muts#0"))
	var b: int = [15, 15, 27][n]
	return Art.Plaat.new(i.get_region(Rect2i(0, 0, b, i.get_height())), -b, -i.get_height() + [4, 1, 5][n])

## De mand blijft halverwege steken.
static func uit_mand() -> Art.Plaat:
	var p := uit_huis("mand#0")
	return Art.Plaat.new(p.img.get_region(Rect2i(0, 0, 30, p.img.get_height())), -30, -p.img.get_height() + 9)

## De maan van papier op een stok: n 0 en 1 zwaait hij; met `zon` zie je de achterkant. Zonder `los` steekt hij uit het huisje; met `los` staat hij rechtop (in het zand, of tegen de wand) en is (0, 0) zijn voet.
static func papiermaan(n: int, zon: bool, los := false) -> Art.Plaat:
	var v := _vat()
	var om: float = ([0.50, 0.86] if not los else [0.05, -0.08])[n]
	var b := Basis(RECHTS, Vector3.UP, VOOR) * Basis(Vector3.BACK, om)
	v.T = Transform3D(b, Vector3.ZERO)
	var l := 15.0 if not los else 17.0
	v.staf(Vector3(0, -1.0 if not los else 0.0, 0), Vector3(0, l, 0), 0.55, 0.50, "hout_d", "stok")
	v.T = Transform3D(b, b * Vector3(0, l + 3.4, 0.4))
	if zon:
		for i in 10:
			var a := TAU * i / 10.0
			v.plaat(Vector3(cos(a) * 5.4, sin(a) * 5.4, 0), [[-1.3, -0.6], [1.3, -0.6], [0, 2.3]], 0.3, "oranje", "straal%d" % i, {"hoek": Vector3(0, 0, a - PI / 2.0), "rond": 0.1, "toon": -1})
		v.bus(Vector3.ZERO, 0.45, 4.9, 4.9, "zongeel", "zon", {"as": Basis(Vector3.RIGHT, PI / 2.0), "rond": 0.2, "toon": -2})
		v.stempel(Vector3(0, 0.3, 0.9), ["X...X", "X...X", ".....", "r...r", ".lll."], {"X": Color("#4F3D37"), "r": Color("#F39A6A"), "l": Color("#B4603C")}, {"diep": 3.0})
	else:
		var om2: Array = []
		for i in 15: om2.append([cos(PI * 0.62 + i * PI * 1.24 / 14.0) * 5.8 + 1.0, sin(PI * 0.62 + i * PI * 1.24 / 14.0) * 5.8])
		for i in 13: om2.append([cos(PI * 1.72 - i * PI * 1.00 / 12.0) * 4.5 + 3.4, sin(PI * 1.72 - i * PI * 1.00 / 12.0) * 4.5 + 0.4])
		v.plaat(Vector3(-1.4, 0, 0), om2, 0.4, "maangeel", "maan", {"rond": 0.12, "toon": -2})
		v.stempel(Vector3(-3.3, 0.6, 0.9), ["X.X", ".X."], {"X": Color("#8A6434")}, {"diep": 3.0})
	return v.klaar() if not los else op_grond(v.klaar(), -3, 1, 9, 3)

## De mand, en nu zit de poes erin. n: 0 ze kijkt, 1 ze knippert.
static func mand_poes(n: int) -> Art.Plaat:
	var mand := uit_huis("mand#0")
	var poes := uit_kast("beeld/dieren/hup_poes", "hup_poes/%s/0" % ["zit", "knipper"][0])
	var kop := tot(schuif(poes, 1, -4), -20)
	if n == 1:
		var i := (kop.img as Image).duplicate()
		kop = Art.Plaat.new(i, kop.dx, kop.dy)
	var vo := (mand.img as Image).duplicate() as Image                # de voorkant van de mand, zonder wat er achter de rand ligt
	for y in vo.get_height(): for x in vo.get_width():
		var d := Vector2((x - 27.0) / 25.5, (y - 22.0) / 9.5)
		if y < 22 or d.length() < 0.86: vo.set_pixel(x, y, Color(0, 0, 0, 0))
	return stapel([[mand, 0, 0], [kop, 0, 0], [Art.Plaat.new(vo, mand.dx, mand.dy), 0, 0]])

# ------------------------------------------------------------------ binnen

## Het schilderijtje van het verhaal: de zee, met een parasol, en er rolt een golf doorheen. In plaats van `schilderijtje` in het slakkenhuis, op precies dezelfde plek.
static func zeeschilderij(n: int) -> Art.Plaat:
	var p := uit_huis("schilderijtje#3")
	var img := (p.img as Image).duplicate() as Image
	var rij: Array[Vector2i] = [Vector2i(img.get_width() / 2 - 4, img.get_height() / 2 + 2)]
	var zien := {}
	while not rij.is_empty():
		var q: Vector2i = rij.pop_back()
		if zien.has(q) or q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
		var k := img.get_pixelv(q)
		if k.a < 0.9 or (k.r - k.b > 0.30 and k.g < k.r) or k.get_luminance() < 0.45: continue
		zien[q] = true
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: rij.append(q + o)
	var x0 := 99
	var y0 := 99
	var x1 := 0
	var y1 := 0
	for q: Vector2i in zien:
		x0 = mini(x0, q.x); y0 = mini(y0, q.y); x1 = maxi(x1, q.x); y1 = maxi(y1, q.y)
	for q: Vector2i in zien:
		var u := float(q.x - x0) / maxf(1.0, x1 - x0)
		var w := float(q.y - y0) / maxf(1.0, y1 - y0)
		var k: Color = Color("#CBE9F4")
		var top := 0.40 - 0.34 * exp(-pow((u - (n * 0.34 - 0.02)) / 0.13, 2.0)) * float(n > 0)
		if w > top: k = Palet.WATER[3] if w < 0.62 else Palet.WATER[4]
		if w > top and w < top + 0.12: k = Color("#F4FCFF")
		if w > 0.74 - u * 0.10: k = Palet.ZAND[1]
		img.set_pixelv(q, k)
	_rij(img, x1 - 9, y0 + 4, [".rwrwr.", "rwwrwwr", "...b...", "...b...", "...b...", "...b..."], {"r": Color("#E4685C"), "w": Color("#FFFDF6"), "b": Color("#9A7450")})
	return Art.Plaat.new(img, p.dx, p.dy)

## De riem (`r · ie · m`): n 0 hij valt, 1 hij ligt op de vloer, 2 een pootje trekt hem weg (naar rechts). (0, 0) = het midden.
static func riem(n: int) -> Art.Plaat:
	var v := _vat()
	var p: Array = [[Vector3(-4, 12, 4), Vector3(-1, 8, 2), Vector3(3, 10, -1), Vector3(5, 5, -3), Vector3(2, 2, -2), Vector3(6, 0, -6)],
		[Vector3(-7, 0.6, 5), Vector3(-5, 0.6, 1), Vector3(0, 0.6, 3), Vector3(2, 0.6, -1), Vector3(6, 0.6, -1), Vector3(8, 0.6, -6)],
		[Vector3(-6, 0.6, 6), Vector3(-2, 0.6, 2), Vector3(2, 0.6, -1), Vector3(6, 1.0, -5), Vector3(10, 2.0, -9)]][n]
	v.draad(p, 0.95, "bruin", "riem")
	var e: Vector3 = p[0]
	v.ring(e + Vector3(-0.8, 0.4, 0.8), 1.7, 0.45, "goud", "gesp", {"as": Basis(RECHTS, VOOR, RECHTS.cross(VOOR))})
	for i in 3: v.stempel((p[p.size() - 2] as Vector3).lerp(p[p.size() - 1], i * 0.3) + Vector3(0, 1, 0), ["d"], {"d": ["bruin", 7]})
	if n == 2:
		v.staf(Vector3(10, 2.2, -9), Vector3(15, 5.0, -14), 0.8, 0.9, "stof_r", "pootje")
		v.bol(Vector3(9.8, 2.2, -8.8), Vector3(1.5, 1.4, 1.5), "stof_r", "pootje")
	return v.klaar() if n != 1 else op_grond(v.klaar(), -3, 2, 15, 6)

## Twee oogjes in het donker van de laatste bocht: Mier. n: 0 open, 1 dicht, 2 boos. (0, 0) = ertussenin.
static func oogjes(n: int) -> Art.Plaat:
	var img := _leeg(20, 10)
	var K := {"w": Color("#FFF6D8"), "x": Color("#2B1E30"), "l": Color("#8A6A7C")}
	var r: Array = [[".ww.", "wwxw", "wwxw", ".ww."], ["....", "....", "l..l", ".ll."], ["lll.", "wwxw", "wwxw", ".ww."]][n]
	_rij(img, 2, 3, r, K)
	_rij(img, 13, 3, r if n != 2 else [".lll", "wwxw", "wwxw", ".ww."], K)
	return Art.Plaat.new(img, -9, -5)

## Het lampje wordt een raampje, rond, met een gordijntje. In plaats van `lampje` in het slakkenhuis; n: 0 dicht, 1 open (het weggetje), 2 open bij avond, met een ster.
static func raam_binnen(n: int) -> Art.Plaat:
	var img := _leeg(46, 46)
	for y in 46: for x in 46:
		var d := Vector2(x + 0.5 - 23.0, y + 0.5 - 23.0)
		var r := d.length()
		if r > 21.0: continue
		var k: Color
		if r > 20.0: k = Color("#7A4A3A")
		elif r > 16.5: k = Palet.HOUT[2] if d.x - d.y > 0 else Palet.HOUT[3]
		elif r > 15.5: k = Color("#7A4A3A")
		elif n == 0 or absf(d.x) > 9.5 - absf(d.y) * 0.16: k = (Color("#F6EFE2") if posmod(x, 5) < 3 else Color("#E58C83")) if posmod(x + 1, 5) != 0 else Color("#D9BFB4")
		elif n == 2: k = Color("#2C3568") if d.y < 2 else (Color("#3E5F6E") if d.y > 7 else Color("#374379"))
		elif d.y > 6.0 + sin(d.x * 0.4) * 1.4: k = Palet.GRAS[2] if absf(d.x + d.y * 0.6 - 4.0) > 2.4 else Palet.ZAND[2]
		elif d.y > 2.5 + cos(d.x * 0.5) * 1.5: k = Palet.GRAS[4]
		else: k = Color("#BFE3F2") if d.y > -7 else Color("#A4D4EE")
		img.set_pixel(x, y, k)
	if n == 1: _rij(img, 17, 15, ["..www...", "wwwwwww."], {"w": Color("#FFFDF6")})
	if n == 2: _rij(img, 24, 14, [".w.", "www", ".w."], {"w": Color("#FFF6D8")})
	for x in range(6, 40): if Vector2(x - 23, -15).length() < 16.5: img.set_pixel(x, 8, Color("#9A7450"))
	return Art.Plaat.new(stapel([[vlek(20, 26, 21, 21, Color(0.36, 0.16, 0.34, 0.24)), 0, 0], [Art.Plaat.new(img, 0, 0), 0, 0]]).img, -24, -4)

## De streepjes die Mier in de wand kraste: drie dagen. n = hoeveel (3, of even 4).
static func streepjes(n: int) -> Art.Plaat:
	var img := _leeg(22, 14)
	for i in n:
		for j in 11:
			var x := 2 + i * 5 + (1 if j < 4 else 0)
			img.set_pixel(x, j + 1, Color("#9A5A64"))
			img.set_pixel(x + 1, j + 1, Color("#FFF0EC"))
	return Art.Plaat.new(img, -10, -7)

# ------------------------------------------------------------------ wat Mier bij zich heeft

## Haar kaartje: een blad. n = zoveel keer is er geknipt (0 tot 5): aan het eind is er meer gat dan blad. (0, 0) = de steel, in haar hand.
static func kaartje(n: int) -> Art.Plaat:
	var img := _leeg(36, 26)
	var in_ := func(x: float, y: float) -> bool:
		var t := (x - 5.0) / 29.0
		return t > 0.0 and t < 1.0 and absf(y - 12.5) < 11.0 * pow(sin(PI * pow(t, 0.72)), 0.8)
	var gaten: Array = [[13, 12.5, 3.0], [20.5, 7.5, 3.3], [21, 17, 3.5], [27.5, 12, 3.3], [13.5, 5.5, 2.9], [13.5, 19.5, 3.0]]
	var gat := func(x: float, y: float, m: float) -> bool:
		for i in n + 1: if Vector2(x - gaten[i][0], y - gaten[i][1]).length() < float(gaten[i][2]) + m: return true
		return false
	for y in 26: for x in 36:
		var px := x + 0.5
		var py := y + 0.5
		if in_.call(px, py) and not gat.call(px, py, 0.0):
			var k: Color = Palet.LOOF[2]
			if not in_.call(px + 1.0, py - 1.2): k = Palet.LOOF[0]
			elif not in_.call(px - 1.0, py + 1.4): k = Palet.LOOF[4]
			elif absf(py - 12.5) < 0.8: k = Palet.LOOF[1]
			elif posmod(int(px + absf(py - 12.5) * 0.7), 6) == 0: k = Palet.LOOF[3]
			elif py > 12.5: k = Palet.LOOF[3] if Ruis.punt(x, y, 3) < 0.15 else Palet.LOOF[2]
			else: k = Palet.LOOF[1] if Ruis.punt(x, y, 5) < 0.2 else Palet.LOOF[2]
			img.set_pixel(x, y, k)
		elif (in_.call(px, py) and gat.call(px, py, 0.0) and not gat.call(px, py, -1.0)) or (not in_.call(px, py) and (in_.call(px + 1, py) or in_.call(px - 1, py) or in_.call(px, py + 1) or in_.call(px, py - 1))): img.set_pixel(x, y, Palet.LOOF[6])
	for i in 5: img.set_pixel(i, 13 + (1 if i < 2 else 0), Palet.LOOF[5])
	return Art.Plaat.new(img, 0, -14)

## Uit de koffer: emmertje, schepje, zwemband. Zo groot als een zandkorrel, maar je moet ze kunnen aantikken. (0, 0) = de grond.
static func emmertje() -> Art.Plaat:
	var v := _vat(0.92)
	v.draai(Vector3.ZERO, [[0, 0], [2.9, 0], [3.9, 6.2], [4.3, 6.3], [4.3, 7.0], [3.6, 7.0], [2.6, 0.7], [0, 0.7]], "rood", "emmer", {"rond": 0.12, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if Vector2(q.x, q.z).length() < 2.7 + q.y * 0.15 and n.y > -0.3 and q.y < 6.8: return 2
		return ["zongeel", 3] if absf(q.y - 3.2) < 1.0 and Vector2(q.x - q.z, 0).length() < 2.6 and q.x + q.z > 0 else 0})
	v.draad([RECHTS * 4.0 + Vector3(0, 6.6, 0), RECHTS * 3.2 + Vector3(0, 9.6, 0), Vector3(0, 11.2, 0), RECHTS * -3.2 + Vector3(0, 9.6, 0), RECHTS * -4.0 + Vector3(0, 6.6, 0)], 0.34, "wit", "hengsel")
	return op_grond(v.klaar(), -2, 1, 11, 4)

static func schepje() -> Art.Plaat:
	var v := _vat(0.92)
	v.T = T7.plat(Vector3(0, 0.9, 0), -30.0, 0.35)
	v.plaat(Vector3(4.6, 0, 0), T7.rondom([[-2.2, 1.9], [1.4, 1.9], [3.4, 0], [1.4, -1.9], [-2.2, -1.9]]), 0.4, "blauw", "blad")
	v.staf(Vector3(2.6, 0, 0.2), Vector3(-4.6, 0, 0.5), 0.62, 0.62, "blauw", "steel", {"toon": 1})
	v.ring(Vector3(-5.8, 0, 0.5), 1.5, 0.5, "blauw", "greep", {"as": Basis(Vector3.RIGHT, PI / 2.0), "toon": 1})
	return op_grond(v.klaar(), -1, 3, 13, 4)

static func zwemband(n := 0) -> Art.Plaat:
	var v := _vat(0.96 if n == 0 else 1.06)
	v.ring(Vector3(0, 1.9, 0), 4.0, 1.9, "zongeel", "band", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["room_w", 3] if posmod(floori(atan2(q.z, q.x) / TAU * 8.0), 2) == 0 else ["hoedrood", 3]})
	return op_grond(v.klaar(), -2, 2, 17, 7)

## De reistas van de muis, open: er zit een kaas in. n: 0 heel, 1 er is een hap uit. (0, 0) = de grond.
static func muistas(n: int) -> Art.Plaat:
	var v := _vat()
	v.T = Transform3D(Basis(Vector3.UP, 0.10), Vector3.ZERO)
	v.doos(Vector3(0, 3.2, 0), Vector3(6.6, 3.2, 3.6), "bruin", "tas", {"rond": 1.0})
	v.doos(Vector3(0, 6.2, 0), Vector3(5.6, 2.6, 2.6), "", "tas", {"weg": true, "rond": 0.6, "toon": 3})
	# een punt kaas met gaten, recht naar je toe, die er een flink eind bovenuit steekt
	var was := v.T
	v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Vector3(0.2, 5.4, 0.2))
	v.plaat(Vector3.ZERO, [[-4.6, 0], [4.4, 0], [4.4, 6.0], [3.4, 7.0]], 1.7, "geel", "kaas", {"rond": 0.4, "toon": -2, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if absf(n.z) < 0.7: return ["korst", 2]
		for g: Array in [[2.4, 4.4, 1.0], [0.0, 2.6, 0.85], [3.4, 1.9, 0.7], [-2.0, 1.1, 0.55]]: if Vector2(q.x - g[0], (q.y - g[1]) * 0.75).length() < float(g[2]): return ["korst", 3]
		return 0})
	if n == 1: for g: Array in [[4.4, 7.0, 2.5], [1.9, 6.4, 1.6], [5.4, 4.0, 1.9]]: v.bol(Vector3(g[0], g[1], 0), Vector3(g[2], g[2] * 1.2, 6.0), "", "kaas", {"weg": true, "toon": 0})
	v.T = was
	v.draad([Vector3(-2.6, 5.4, 3.4), Vector3(-2.2, 2.6, 5.0), Vector3(2.0, 2.6, 5.0), Vector3(2.4, 5.4, 3.4)], 0.5, "bruin", "hengsel", {"toon": 2})
	v.stempel(Vector3(0, 4.0, 3.9), ["gg", "gg"], {"g": ["goud", 2]})
	return op_grond(v.klaar(), -3, 2, 17, 7)

# ------------------------------------------------------------------ de bus

static func raam(wie: String) -> Art.Plaat:
	var img := _leeg(17, 17)
	_rij(img, 0, 0, Raampje.rijen(wie), Raampje.KL)
	return Art.Plaat.new(img, -8, -8)

## Het licht van zijn twee ogen, als hij 's avonds rijdt: leg het voor hem op het weggetje. (0, 0) = tussen zijn ogen; hij kijkt naar rechtsonder (kijkt 0); spiegelen mag.
static func koplamp() -> Art.Plaat:
	var img := _leeg(96, 66)
	for y in 66: for x in 96:
		var q := Vector2(x + 0.5, (y + 0.5) * 1.5)
		for o: Vector2 in [Vector2(2, 4), Vector2(14, 2)]:
			var d := q - o
			var langs := d.dot(Vector2(0.84, 0.54))
			var dwars := absf(d.dot(Vector2(-0.54, 0.84)))
			if langs < 3.0 or langs > 92.0 or dwars > 3.0 + langs * 0.24: continue
			var a := 0.34 if langs < 34.0 else (0.24 if langs < 64.0 else 0.13)
			if img.get_pixel(x, y).a < a: img.set_pixel(x, y, Color(1.0, 0.94, 0.66, a))
	return Art.Plaat.new(img, 0, 0)

## Het pootje van Mier, uit het raampje: n 0 het komt eruit, 1 helemaal gestrekt, naar de muts toe (naar rechts). (0, 0) = het midden van het raampje.
static func pootje(n: int) -> Art.Plaat:
	var v := _vat(0.8)
	var e: float = [6.0, 11.5][n]
	v.draad([Vector3(0, -0.6, 0), RECHTS * e * 0.5 + Vector3(0, 1.8 + n, 0), RECHTS * e + Vector3(0, 1.6 + n * 2.0, 0)], 0.85, "mier", "poot")
	v.bol(RECHTS * (e + 0.9) + Vector3(0, 1.5 + n * 2.0, 0), Vector3(1.4, 1.3, 1.4), "mier", "hand")
	return v.klaar()

## Een oog van Krul als koplamp, met een krans van licht. (0, 0) = anker `oog` en `oog_ver` van krul@bus. Zonder avondtint.
static func ooglicht() -> Art.Plaat:
	var img := _leeg(25, 25)
	for y in 25: for x in 25:
		var r := Vector2(x - 12, y - 12).length()
		if r <= 3.7: img.set_pixel(x, y, Color("#FFF8D0"))
		elif r <= 4.5: img.set_pixel(x, y, Color("#FFE08A"))
		elif r <= 7.6: img.set_pixel(x, y, Color(1.0, 0.92, 0.60, 0.40))
		elif r <= 11.6: img.set_pixel(x, y, Color(1.0, 0.92, 0.60, 0.17))
	_rij(img, 11, 10, [".X.", "XXw", "XXX", ".X."], {"X": Color("#4F3D37"), "w": Color("#FFFFFF")})
	return Art.Plaat.new(img, -12, -12)

## De rups gaat naar binnen, en gaat naar binnen. n 0 tot 3: steeds minder rups hangt er nog buiten. (0, 0) = het midden van het raampje; hij komt van linksonder.
static func rups_staart(n: int) -> Art.Plaat:
	var v := _vat(0.86)
	var l := func(u: float, y: float) -> Vector3: return RECHTS * u + Vector3(0, y, 0)
	var lijn: Array = [l.call(-0.5, 0.0), l.call(-3.4, 2.2), l.call(-6.4, 1.4), l.call(-8.2, -1.6), l.call(-9.0, -4.8), l.call(-11.4, -6.6), l.call(-14.6, -6.8), l.call(-17.8, -6.6), l.call(-20.8, -6.9)]
	var aantal: int = [9, 7, 5, 3][n]
	for i in range(aantal - 1, -1, -1):
		var m: Vector3 = lijn[i]
		v.bol(m, Vector3.ONE * (2.5 if i < aantal - 1 else 2.1), "rups", "ring%d" % i, {"toon": i % 2})
		if i > 3: for k: float in [-1.0, 1.0]: v.staf(m + Vector3(0.2, -1.2, 0) + VOOR * k * 1.4, m + Vector3(0.2, -2.9, 0) + VOOR * k * 1.9, 0.62, 0.55, "oranje", "poot%d" % i)
	return v.klaar()

## Zijn kop komt er aan de andere kant alweer uit: uit de opening, voor Krul langs. (0, 0) = de opening.
static func rups_kop() -> Art.Plaat:
	var p := uit_kast("beeld/dieren/rups", "rups/blijA/0")
	var b := p.img.get_width()
	var k := p.img.get_region(Rect2i(b - 25, 0, 25, p.img.get_height()))
	return Art.Plaat.new(k, -4, -k.get_height() + 6)

## `p · a · l · m`: een palm in een pot, zo hoog als een hoedje. Hij staat naast de kapstok in het huisje, en blijft daar: hij is van iemand die naar zee wil. n: 0 stil, 1 hij wiegt. (0, 0) = de voet van de pot.
static func palm(n: int, maat := 0.62) -> Art.Plaat:
	var v := _vat(maat)
	v.draai(Vector3.ZERO, [[0, 0], [2.5, 0], [3.3, 3.5], [3.9, 3.7], [3.9, 4.9], [3.1, 4.9], [2.9, 4.2], [0, 4.2]], "bruin", "pot", {"rond": 0.15, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if absf(q.y - 2.0) < 0.4 else 0})
	v.bus(Vector3(0, 4.3, 0), 0.2, 2.9, 2.9, "hout_d", "aarde", {"rond": 0.05})
	var wieg := 0.0 if n == 0 else 0.7
	var top := RECHTS * (0.9 + wieg * 0.4) + Vector3(0, 13.6, 0)
	v.draad([Vector3(0, 4.0, 0), RECHTS * -0.9 + Vector3(0, 7.4, 0), RECHTS * -0.4 + Vector3(0, 10.8, 0), top], 0.95, "riet_d", "stam", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if fposmod(q.y, 1.7) < 0.5 else 0})
	for i in 7:
		var a := TAU * i / 7.0 + 0.35
		var d := Vector3(cos(a), 0, sin(a))
		var w := RECHTS * wieg
		var k := "groen" if i % 2 == 0 else "gras_d"
		var p: Array = [top, top + d * 2.6 + Vector3(0, 2.3, 0), top + d * 5.4 + Vector3(0, 1.5, 0) + w * 0.5, top + d * 7.4 + Vector3(0, -1.8, 0) + w]
		for j in 3: v.staf(p[j], p[j + 1], [0.7, 1.25, 1.0][j], [1.25, 1.0, 0.3][j], k, "blad%d" % i, {"vloei": 0.3})
	v.bol(top + Vector3(0, 0.3, 0), Vector3(1.3, 1.1, 1.3), "hout_d", "hart")
	return v.klaar() if maat == 1.0 else op_grond(v.klaar(), -2, 0.5, 7, 2.6)

const HOED1 := [".....oooo......", "....oYYLLo.....", "...oYYYYYLo....", "...oYYYYYLo....", "...oRRRRRRo....", ".oooYRRRRYooo..", "oYYYyYYYYYYYLo.", ".ooyyyyyyyyoo..", "...oooooooo...."]
const HOED2 := ["...oooo...", "..oMMWWo..", "..oMMMWo..", "..oPPPPo..", ".oMMMMMWo.", "..oooooo.."]
const HOED3 := ["..oo..", ".oKWo.", ".oKKo.", "oKKKKo", ".oooo."]
const HOEDKLEUR := {"o": Color("#7A5A52"), "Y": Color("#F8D773"), "L": Color("#FFF1BE"), "y": Color("#E9A94A"), "R": Color("#DE6A62"), "M": Color("#8FCDB8"), "W": Color("#D6F1E4"), "P": Color("#A98BD0"), "K": Color("#EFA2B2")}

## De kapstok in het huisje, als je tegen een hoedje tikt: n 0 het gele hoedje wipt op, en eronder hangt een kleiner hoedje; n 1 dat wipt ook op, en daaronder hangt er nog een. In plaats van `kapstok`, op dezelfde plek.
static func kapstok(n: int) -> Art.Plaat:
	var p := uit_kast("plekken/slakkenhuis/dingen", "kapstok#0")
	var op := uit_kast("plekken/slakkenhuis/dingen", "kapstok#1")
	var erbij := 14
	var img := _leeg(p.img.get_width(), p.img.get_height() + erbij)
	img.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(0, erbij))
	for x in range(29, 46): for y in p.img.get_height():          # het gele hoedje eraf: een leeg stuk plank, en het vrije haakje van het eind
		img.set_pixel(x, y + erbij, p.img.get_pixel(67, y))
	for x in range(60, 67): for y in range(21, 32): img.set_pixel(x - 26, y + erbij, op.img.get_pixel(x, y))
	_rij(img, 30, 9 if n == 0 else 5, HOED1, HOEDKLEUR)
	if n == 0: _rij(img, 32, erbij + 26, HOED2, HOEDKLEUR)
	else:
		_rij(img, 32, erbij + 7, HOED2, HOEDKLEUR)
		_rij(img, 34, erbij + 26, HOED3, HOEDKLEUR)
	return Art.Plaat.new(img, p.dx, p.dy - erbij)
