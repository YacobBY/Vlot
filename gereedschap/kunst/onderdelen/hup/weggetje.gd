# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://onderdelen/hup/basis.gd"
## Wat er in verhaal 1 van Hup op het weggetje (beekweg) en voor het raam van Das (dashuis) bij komt: plassen, een eilandje, het huis dat in het water staat, de damp als een kom, de pissebed in zijn busje,
## een lus en een kring in het zilveren spoor, de maan los van de lucht, en wat je in het donker ziet. Alles plat getekend, in kunstpixels; waar het hoort staat in PLEK in hup_spul.gd.

static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _meng(img: Image, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): return
	var o := img.get_pixel(x, y)
	img.set_pixel(x, y, k if o.a == 0.0 else o.lerp(Color(k, 1.0), k.a))

## Losse pixels uit letters, linksboven op (x, y).
static func _rij(img: Image, x: int, y: int, rijen: Array, kl: Dictionary) -> void:
	for j in rijen.size(): for i in (rijen[j] as String).length():
		if rijen[j][i] != ".": _zet(img, x + i, y + j, kl[rijen[j][i]])

# ------------------------------------------------------------------ water

## Een plas op het weggetje, na de regen. nr 0, 1, 2: groot, gewoon en klein; n: 0 stil, 1 en 2 een kring (een druppel, of Eend die erin stapt). (0, 0) = het midden.
static func plas(nr: int, n: int) -> Art.Plaat:
	var r: Array = [[25.0, 10.0], [18.0, 7.5], [12.0, 5.0]][nr]
	var b := int(r[0]) * 2 + 10
	var h := int(r[1]) * 2 + 8
	var img := _leeg(b, h)
	var c := Vector2(b / 2.0, h / 2.0)
	var af := func(x: float, y: float) -> float:
		var d := Vector2((x - c.x) / r[0], (y - c.y) / r[1])
		var a := d.angle()
		return d.length() - 1.0 - 0.09 * sin(a * 3.0 + nr * 2.1 + 2.0) - 0.05 * sin(a * 5.0 + nr)
	for y in h: for x in b:
		var d: float = af.call(x + 0.5, y + 0.5)
		if d > 0.0: continue
		var k: Color = Palet.WATER[3]
		if d > -0.12 or af.call(x + 0.5, y - 0.6) > 0.0: k = Palet.WATER[5] if y < c.y else Palet.WATER[1]
		elif Ruis.vlek(x * 0.5, y * 2.2, 6.0, 3 + nr) > 0.62: k = Palet.WATER[2]
		elif Ruis.vlek(x * 0.5 + 40.0, y * 2.2, 6.0, 9) > 0.66: k = Palet.WATER[4]
		img.set_pixel(x, y, k)
	for q: Array in [[-0.35, -0.35, 7], [0.25, 0.30, 5]]:          # een streepje lucht
		for i in maxi(2, int(float(q[2]) * r[0] / 25.0)): _zet(img, int(c.x + float(q[0]) * r[0]) + i, int(c.y + float(q[1]) * r[1]), Palet.WATER[0])
	if n > 0:
		var s := (0.34 if n == 1 else 0.68)
		for i in 60:
			var a := TAU * i / 60.0
			if n == 2 and i % 12 > 8: continue
			var q := Vector2(c.x + 1.0 + cos(a) * r[0] * s, c.y + sin(a) * r[1] * s)
			if af.call(q.x, q.y) < -0.10: _zet(img, int(q.x), int(q.y), Palet.WATER[0])
	return Art.Plaat.new(img, -b / 2, -h / 2)

## Een eilandje zo groot als de pan: wat er van het weggetje over is. (0, 0) = het midden bovenop, waar Krul zit.
static func eilandje(n: int) -> Art.Plaat:
	var b := 86
	var h := 48
	var img := _leeg(b, h)
	var c := Vector2(43, 21)
	var af := func(x: float, y: float, rx: float, ry: float) -> float:
		var d := Vector2((x - c.x) / rx, (y - c.y) / ry)
		return d.length() - 1.0 - 0.06 * sin(d.angle() * 4.0 + 0.7) - 0.03 * sin(d.angle() * 9.0)
	for y in h: for x in b:
		var px := x + 0.5
		var py := y + 0.5
		var gras: float = af.call(px, py, 29.0, 13.0)
		var zand: float = af.call(px, py - 1.0, 33.0, 15.6)
		var zij: float = af.call(px, py - 5.0, 33.5, 16.0)
		var golf: float = af.call(px, py - 6.0, 37.0 + n, 18.4 + n * 0.5)
		if gras <= 0.0:
			var i := 2
			var v := Ruis.vlek(x * 0.9, y * 1.8, 5.0, 4)
			if v > 0.60: i = 1
			elif v < 0.36: i = 3
			if af.call(px, py + 1.0, 29.0, 13.0) > 0.0: i = 4
			if af.call(px, py - 1.4, 29.0, 13.0) > 0.0: i = 1
			img.set_pixel(x, y, Palet.GRAS[i])
		elif zand <= 0.0: img.set_pixel(x, y, Palet.ZAND[2] if Ruis.punt(x, y, 7) > 0.14 else Palet.ZAND[3])
		elif zij <= 0.0: img.set_pixel(x, y, Palet.ZAND[4] if af.call(px, py - 3.4, 33.5, 15.8) <= 0.0 else Palet.AARDE[3])
		elif golf <= 0.0 and golf > -0.055 and posmod(x + n * 5, 19) > 3: img.set_pixel(x, y, Palet.WATER[0])
	for q: Array in [[20, 17], [30, 12], [58, 13], [64, 20], [26, 27], [50, 30], [40, 11]]:                 # sprietjes
		for s: Array in [[0, 0, 4], [0, -1, 3], [1, 0, 4], [2, 0, 4], [2, -1, 2], [-1, -2, 2], [3, -2, 1]]: _zet(img, q[0] + s[0], q[1] + s[1], Palet.GRAS[s[2]])
	for q: Array in [[24, 21], [61, 26]]: _rij(img, q[0], q[1], [".w.", "wyw", ".w."], {"w": Color("#FFFDF6"), "y": Color("#FBD673")})
	return Art.Plaat.new(img, -43, -21)

## Het huis van Das, ondersteboven in het water. (0, 0) = de waterkant waar het onder hangt.
static func spiegelhuis(n: int) -> Art.Plaat:
	var p: Art.Plaat = Art.bak(load("res://plekken/beekweg/modellen.gd").dashuisje({}))
	var bron := p.img.duplicate() as Image
	bron.convert(Image.FORMAT_RGBA8)
	bron.flip_y()
	var b := bron.get_width()
	var h := bron.get_height()
	var img := _leeg(b + 8, h)
	for y in h:
		var schuif := roundi(sin(y * 0.55 + n * PI) * (0.8 + y * 0.03))
		if y > 8 and posmod(y + n * 2, 7) == 0: continue                          # een rimpel
		for x in b:
			var k := bron.get_pixel(x, y)
			if k.a < 0.5: continue
			k = k.lerp(Palet.WATER[3], [0.22, 0.34, 0.46][clampi(y * 3 / h, 0, 2)])
			k.a = 1.0 if y < h * 0.66 else 0.75
			if y > h * 0.82 and (x + y) % 2 == 0: continue
			_zet(img, x + 4 + schuif, y, k)
	return Art.Plaat.new(img, p.dx - 4, 0)

# ------------------------------------------------------------------ damp

## Ver weg, boven de schoorsteen van Das: de damp heeft even de vorm van een kom. (0, 0) = de schoorsteen; hoort op de plek van `damp`. n: 0 hij komt, 1 en 2 de kom (de sliertjes bewegen).
static func damp_kom(n: int) -> Art.Plaat:
	var img := _leeg(60, 70)
	var wit := Color("#FFFDF6")
	var lila := Color("#D9D3EA")
	var bollen: Array = [[46, 64, 2.6], [43, 58, 3.4], [39, 51, 4.2]]
	if n == 0: bollen += [[34, 43, 6.0], [27, 37, 6.8], [36, 35, 6.0]]
	var in_kom := func(x: float, y: float) -> bool:
		if n == 0: return false
		var d := Vector2((x - 29.0) / 21.0, (y - 27.0) / 17.0)
		return (d.length() <= 1.0 and y > 27.0 and y < 42.0) or Vector2((x - 29.0) / 22.5, (y - 26.5) / 5.0).length() <= 1.0 or (absf(x - 29.0) < 8.5 and y >= 41.0 and y < 45.0)
	for y in 70: for x in 60:
		var px := x + 0.5
		var py := y + 0.5
		if in_kom.call(px, py):
			var soep := Vector2((px - 29.0) / 18.0, (py - 26.0) / 3.1).length() <= 1.0
			img.set_pixel(x, y, Color("#F7DDB6") if soep else (lila if (not in_kom.call(px, py + 3.0) or not in_kom.call(px - 3.5, py + 1.0)) else wit))
			continue
		for q: Array in bollen:
			var d := Vector2(px - q[0], py - q[1])
			if d.length() <= q[2] or (d - Vector2(-q[2] * 0.8, q[2] * 0.3)).length() <= q[2] * 0.7 or (d - Vector2(q[2] * 0.75, q[2] * 0.3)).length() <= q[2] * 0.6:
				img.set_pixel(x, y, lila if d.y > q[2] * 0.35 else wit)
				break
	if n > 0:
		for i in 3:
			for j in 15:
				var x := 18.0 + i * 11.0 + sin(j * 0.55 + i * 1.3 + n * 1.6) * 2.2
				var y := 20 - j
				if j > 12 and (j + i) % 2 == 0: continue
				_zet(img, int(x), y, wit)
				_zet(img, int(x) + 1, y, lila if j % 5 == 0 else wit)
	return Art.Plaat.new(img, -46, -66)

# ------------------------------------------------------------------ het brievenbusje

## De pissebed kijkt uit het busje van Krul. n: 0 zijn kop, 1 hij kijkt je aan en zijn sprieten gaan uit elkaar, 2 nog een kiertje. Hoort precies op de plek van `busje`, in plaats van busje#1.
static func busje(n: int) -> Art.Plaat:
	var p := uit_kast("plekken/beekweg/dingen", "busje#1")
	var img := _leeg(34, 42)
	img.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i(3, 8))
	var K := {"d": Color("#4A3340"), "h": Color("#AEB5CE"), "H": Color("#8E95B4"), "k": Color("#F0DFCB"), "K": Color("#D9C2A6"), "X": Color("#4F3D37"), "w": Color.WHITE, "l": Color("#9C7458"), "s": Color("#6B5A66"), "p": Color("#F2A99C"), "r": Color("#BE5555"), "R": Color("#7E3540")}
	if n == 2: _rij(img, 17, 24, [".dddddd.", "dkXkkXkd", "dkXkkXkd", ".dddddd."], K)
	else:
		_rij(img, 16, 23, [".dddddddd.", "dddddddddd", "dddddddddd", "dddddddddd", "dddddddddd", "dddddddddd", ".dddddddd."], K)
		_rij(img, 16, 21, ["..hhhhhhh..", ".hhhhhhhhh.", "HhhhhhhhhhH", "HkkkkkkkkkH", "kkXXkkkXXkk", "kkXwkkkXwkk", "kkXXkkkXXkk", "kpkklllkkpk", ".KkkkkkkkK.", "..KKKKKKK.."], K)
		if n == 0: _rij(img, 15, 13, [".s........s..", "..s......s...", "..s......s...", "...s....s....", "...s....s....", "....s..s.....", "....s..s.....", "....s..s....."], K)
		else: _rij(img, 13, 14, ["ss...........ss", "..s.........s..", "...s.......s...", "....s.....s....", ".....s...s.....", "......s.s......", "......s.s......"], K)
	return Art.Plaat.new(img, p.dx - 3, p.dy - 8)

# ------------------------------------------------------------------ het zilveren spoor

static func _zilver(punten: Array, dik: float, n: int) -> Art.Plaat:
	var c := Curve2D.new()
	for i in punten.size():
		var p := Vector2(punten[i][0], punten[i][1])
		var voor := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var na := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(p, (voor - na) / 6.0, (na - voor) / 6.0)
	var img := _leeg(90, 60)
	var lang := c.get_baked_length()
	for i in int(lang * 2.0) + 1:
		var q := c.sample_baked(i / 2.0) + Vector2(45, 30)
		for y in range(floori(q.y - dik * 0.6), ceili(q.y + dik * 0.6) + 1): for x in range(floori(q.x - dik), ceili(q.x + dik) + 1):
			var d := Vector2((x + 0.5 - q.x) / dik, (y + 0.5 - q.y) / (dik * 0.62)).length()
			if d > 1.0: continue
			var kl := Color("#B4C4E8") if d > 0.62 else (Color("#F4F9FF") if Ruis.vlek(x, y * 2.0, 9.0, 6) > 0.42 else Color("#D6E2F8"))
			if img.get_pixel(x, y).a == 0.0 or kl.r > img.get_pixel(x, y).r: _zet(img, x, y, kl)
	for i in int(lang / 15.0):
		if i % 4 != n: continue
		var q := Vector2i(c.sample_baked(lang * (i + 0.5) / int(lang / 15.0)) + Vector2(45, 30))
		for j in range(-3, 4): for z: Vector2i in [Vector2i(j, 0), Vector2i(0, j)]: _zet(img, q.x + z.x, q.y + z.y, Color("#FFFFFF"))
	return Art.Plaat.new(img, -45, -30)

## Hier ging het spoor even terug: daar kwam de poes. (0, 0) = op het spoor.
static func spoor_lus(n: int) -> Art.Plaat:
	var p: Array = []
	for i in 17:
		var a := PI * 0.5 + TAU * i / 16.0
		p.append([cos(a) * 15.0, -8.5 + sin(a) * 8.5])
	return _zilver([[-9, 1.5], [-4, 1]] + p + [[4, 0], [9, -1]], 2.9, n)

## En hier viel de pan: een kring. (0, 0) = het midden.
static func spoor_kring(n: int) -> Art.Plaat:
	var p: Array = []
	for i in 25: p.append([cos(TAU * i / 24.0) * 27.0, sin(TAU * i / 24.0) * 13.5])
	return _zilver(p, 2.9, n)

# ------------------------------------------------------------------ de nacht

## De volle maan, los van de lucht, met zijn krans: laat hem achter het huis van Das omhoog komen. (0, 0) = het midden. De maan in avond.png staat op (235, 34).
static func maan() -> Art.Plaat:
	var img := _leeg(50, 50)
	for y in 50: for x in 50:
		var d := Vector2(x + 0.5 - 25.0, y + 0.5 - 25.0)
		var r := d.length()
		var hoek := maxf(maxf(absf(d.x), absf(d.y)), (absf(d.x) + absf(d.y)) * 0.74)
		if hoek <= 8.6:
			var vlek := Vector2(d.x + 3.0, d.y - 2.4).length() < 2.2 or Vector2(d.x - 2.0, d.y + 3.4).length() < 1.6 or Vector2(d.x - 2.6, d.y - 4.0).length() < 1.3
			img.set_pixel(x, y, Color("#EBDDC0") if d.x + d.y * 0.25 > 5.0 or vlek else Color("#FFF3CF"))
		elif r <= 14.5: img.set_pixel(x, y, Color(0.80, 0.86, 1.0, 0.26))
		elif r <= 24.4: img.set_pixel(x, y, Color(0.80, 0.86, 1.0, 0.12))
	return Art.Plaat.new(img, -25, -25)

## Een stuk nachtlucht dat precies over de maan in avond.png heen past: zo begint hoofdstukje 4 zonder maan. (0, 0) = de linkerbovenhoek van het beeld.
static func maan_weg() -> Art.Plaat:
	var av := beeld("plekken/beekweg/avond.png")
	var img := _leeg(54, 54)
	img.blit_rect(av, Rect2i(208 - 64, 7, 54, 54), Vector2i.ZERO)
	return Art.Plaat.new(img, 208, 7)

## Wat er voor de maan staat als hij opkomt: het huis van Das en de heuvels uit avond.png, zonder de lucht. Leg het over `maan_vol` heen, op (0, 0): dan komt hij er echt achter vandaan.
static func maan_voor() -> Art.Plaat:
	var av := beeld("plekken/beekweg/avond.png")
	var van := Vector2i(160, 66)
	var img := _leeg(110, 62)
	for y in 62: for x in 110:
		var q := van + Vector2i(x, y)
		if q.x > 269: continue
		var k := av.get_pixelv(q)
		var lucht := false
		if q.y < 88:                                              # dezelfde tinten als ergens anders in deze rijen, waar alleen lucht is
			for i in 24:
				var l := av.get_pixel(128 + i, clampi(q.y - 1 + (i % 3), 0, 359))
				if absf(l.r - k.r) + absf(l.g - k.g) + absf(l.b - k.b) < 0.02 or k.get_luminance() > 0.9 and q.x > 232: lucht = true
		if q.y < 80 and (q.x < 183 or q.x > 231): lucht = true
		if not lucht: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, van.x, van.y)

## Twee ogen op steeltjes in het donker. n: 0 open, 1 dicht, 2 ze kijken omhoog. (0, 0) = de bovenkant van de bult.
static func ogen_krul(n: int) -> Art.Plaat:
	var img := _leeg(24, 20)
	var K := {"s": Color("#4A527F"), "w": Color("#FFFDF6"), "x": Color("#1D2145"), "l": Color("#8790BC")}
	for q: Array in [[4, 0], [14, 1]]:
		_rij(img, q[0], q[1] + [0, 0, 0][n], [[".ww.", "wwxw", "wwxw", ".ww."], ["....", "....", "llll", ".ll."], [".xx.", "wxxw", "wwww", ".ww."]][n], K)
		_rij(img, q[0] + (1 if q[0] == 4 else 0), q[1] + 4, [".s.", ".s.", "ss.", "s..", "ss.", ".s."] if q[0] == 14 else ["s..", "s..", "ss.", ".s.", ".ss", "..s"], K)
	return Art.Plaat.new(img, -11, -11)

## Het groene oog van de poes in het donker. n: 0 een streepje, 1 half, 2 open, 3 open en het kijkt opzij.
static func oog_poes(n: int) -> Art.Plaat:
	var K := {"g": Color("#9BE08F"), "G": Color("#5FB36E"), "x": Color("#1D2A3A"), "w": Color("#F2FFE9")}
	var r: Array = [["GG.GGG", ".GGGG."], [".GGGG.", "GgxxgG", ".GggG."], [".gggg.", "gwxxgg", "ggxxgg", "GgxxgG", ".GGGG."], [".gggg.", "gggwxx", "ggggxx", "GgggxG", ".GGGG."]][n]
	var img := _leeg(8, 6)
	_rij(img, 1, 6 - r.size(), r, K)
	return Art.Plaat.new(img, -4, -3)

## Een bult in het donker: wie er ligt te slapen, net iets lichter dan de nacht. `gloeit`: even licht hij op. De plaat past op het voetpunt van het slapende dier.
static func bult(dier: String, houding: String, gloeit: bool) -> Art.Plaat:
	var p := uit_kast("beeld/dieren/" + dier, "%s/%s/0" % [dier, houding])
	var img := p.img.duplicate() as Image
	var van := Color("#1F2650") if not gloeit else Color("#4B5793")
	var naar := Color("#37427A") if not gloeit else Color("#AFC0F2")
	for y in img.get_height(): for x in img.get_width():
		var k := img.get_pixel(x, y)
		if k.a > 0.0: img.set_pixel(x, y, Color(van.lerp(naar, floorf(clampf((k.get_luminance() - 0.25) * 1.5, 0.0, 1.0) * 4.0) / 4.0), 1.0))
	return Art.Plaat.new(img, p.dx, p.dy)

# ------------------------------------------------------------------ het raam van Das, 's nachts

## Wat je door het raam van dashuis ziet als de maan op is: het zilveren spoor op het pad, en (n = 1, 2, 3) heel ver weg iemand die eraan komt: de pissebed. (0, 0) = de linkerbovenhoek van het beeld.
static func raam(n: int) -> Art.Plaat:
	var dag := beeld("plekken/dashuis/achter.png")
	var vak := Rect2i(144, 72, 46, 74)
	var img := _leeg(vak.size.x, vak.size.y)
	var ruit := {}
	var rij: Array[Vector2i] = [Vector2i(150, 90), Vector2i(150, 112), Vector2i(171, 96), Vector2i(171, 122), Vector2i(184, 112), Vector2i(184, 128)]
	var lijst := func(k: Color) -> bool:                       # het kozijn, en de donkere lijnen van wat ervoor staat
		return (absf(k.r - k.g) < 0.035 and absf(k.g - k.b) < 0.06 and k.r > 0.76 and k.r < 0.90 and k.r >= k.g) or k.get_luminance() < 0.42
	while not rij.is_empty():
		var q: Vector2i = rij.pop_back()
		if ruit.has(q) or not vak.has_point(q) or q.y < 76.5 + (q.x - 147) * 0.5: continue
		if lijst.call(dag.get_pixelv(q)): continue
		if q.y > 131 - (165 - q.x) / 2 and q.x < 166: continue    # de vensterbank
		if q.x > 166 and q.y > 133 + (q.x - 180) * 0.55: continue       # de plant
		ruit[q] = true
		for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: rij.append(q + o)
	for q: Vector2i in ruit:
		var k := dag.get_pixelv(q)
		var i := q - vak.position
		var l := k.get_luminance()
		var uit: Color
		if k.r > k.b + 0.16 and k.r > k.g and l > 0.6: uit = Color("#F1F6FF") if (q.x + q.y) % 5 != 0 else Color("#C9D6F2")       # het pad: nu zijn spoor
		elif k.g > k.b + 0.05: uit = Color("#22405A").lerp(Color("#3F6C80"), floorf(clampf((l - 0.45) * 2.4, 0.0, 1.0) * 4.0) / 4.0)
		else: uit = Color("#232A58").lerp(Color("#3A477E"), floorf(clampf((q.y - 78.0) / 34.0, 0.0, 1.0) * 4.0) / 4.0)
		img.set_pixelv(i, uit)
	for q: Vector2i in [Vector2i(150, 84), Vector2i(158, 88), Vector2i(172, 97), Vector2i(183, 104), Vector2i(154, 96)]: if ruit.has(q): img.set_pixelv(q - vak.position, Color("#FFF6D8"))
	for y in range(-4, 5): for x in range(-4, 5):                # de maan
		var q := Vector2i(179 + x, 98 + y)
		if Vector2(x, y).length() < 4.3 and ruit.has(q): img.set_pixelv(q - vak.position, Color("#FFF3CF") if x < 2 else Color("#EBDDC0"))
	if n > 0:
		var m: Vector2i = [Vector2i(163, 101), Vector2i(171, 111), Vector2i(158, 121)][n - 1]
		var r: Array = [["s.s", "hhk"], ["s..s.", ".hhk.", "hhhkk"], ["s...s..", ".s.s...", ".hhhkk.", "hhhhkXk", ".p.p.p."]][n - 1]
		_rij(img, m.x - vak.position.x - 2, m.y - vak.position.y - r.size(), r, {"s": Color("#8E95B4"), "h": Color("#AEB5CE"), "k": Color("#F0DFCB"), "X": Color("#2E2A44"), "p": Color("#8E95B4")})
	return Art.Plaat.new(img, vak.position.x, vak.position.y)

# ------------------------------------------------------------------ hoofdstukje 3: de put is vol

const Beestjes := preload("res://kern/gasten_beestjes.gd")

## De put als alles onder water staat: tot aan de rand, en het loopt er een beetje overheen. In plaats van `put`, op dezelfde plek. n: twee rimpels.
static func put_vol(n: int) -> Art.Plaat:
	var p := uit_kast("plekken/beekweg/dingen", "put#0")
	var img := p.img.duplicate() as Image
	var m := Vector2(40.5, 62.0)
	for y in range(52, 70): for x in range(26, 55):
		var d := Vector2((x + 0.5 - m.x) / 13.6, (y + 0.5 - m.y) / 6.4).length()
		if d > 1.0: continue
		var k := p.img.get_pixel(x, y)
		if k.a < 0.5 or k.r > k.b * 1.10 and k.get_luminance() < 0.86: continue             # de emmer en de paal staan ervoor
		img.set_pixel(x, y, Color("#E4F6FB") if d > 0.90 or absf(d - 0.62) < 0.05 and (x + n * 3) % 7 < 4 else (Color("#8FD0EA") if (y + n) % 4 != 0 else Color("#78BFE0")))
	for q: Array in [[33, 69, 9], [45, 70, 6], [52, 67, 8]]:                                   # het likt over de rand
		for j in int(q[2]) + n:
			if img.get_pixel(q[0], q[1] + j).a > 0.5: img.set_pixel(q[0], q[1] + j, Color("#BFE6F5") if j % 3 != 1 else Color("#8FD0EA"))
	return Art.Plaat.new(img, p.dx, p.dy)

## De kikker, los: 0 hij zit, 1 kwaak, 2 hij springt. (0, 0) = onder zijn buik. Hij zit op het dakje van de put.
static func kikker(n: int) -> Art.Plaat: return Beestjes.plaat("kikker", ["rust", "kwaak", "sprong"][n], 0)

