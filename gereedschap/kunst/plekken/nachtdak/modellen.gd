# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De losse dingen van het dak bij nacht, allemaal plat getekend en meteen in nachtkleuren: de maan en de haan, de rook, de ladder en de adder, de letters boven de heuvel, de sneeuw, en het kleine leven.
const Art := preload("res://kern/art.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Teken := preload("res://kern/teken.gd")
const Penseel := preload("res://tas/penseel.gd")
const Plaatwerk := preload("res://plekken/dashuis/plaatwerk.gd")
const Schilder := preload("res://plekken/nachtdak/schilder.gd")

const OOG := Color("#3E3546")

static func tabel() -> Dictionary:
	return {"maan": maan, "haan": haan, "rook": rook, "ladder": ladder, "adder": adder, "letters": letters, "sneeuw": sneeuw, "uil": uil, "raam": raam, "ster": ster, "dakpan": dakpan, "twinkel": twinkel}

static func _beeld(p: Dictionary) -> int: return int(p.get("beeld", 0))

static func _rand(img: Image, k := Color(0, 0, 0, 0)) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0: continue
			for q in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
				var a: int = x + q[0]
				var b: int = y + q[1]
				if a < 0 or b < 0 or a >= img.get_width() or b >= img.get_height() or img.get_pixel(a, b).a == 0.0: continue
				var c := img.get_pixel(a, b)
				uit.set_pixel(x, y, k if k.a > 0.0 else Color(c.r * Art.P_OMLIJN, c.g * Art.P_OMLIJN, c.b * Art.P_OMLIJN))
				break
	return uit

# ------------------------------------------------------------------ in de lucht

const R := 43.0

## De volle maan, groot en dichtbij: zeeen, kraters met een lichte rand, en een krans van licht.
static func maan(_p := {}) -> Art.Plaat:
	var b := int(R * 2 + 36)
	var img := Image.create_empty(b, b, false, Image.FORMAT_RGBA8)
	var m := Vector2(b, b) / 2.0
	const K := [Color("#FFFBE8"), Color("#FFF1C2"), Color("#FBE3A4"), Color("#F1D090"), Color("#DDB882"), Color("#C49F7E")]
	for y in b:
		for x in b:
			var q := (Vector2(x + 0.5, y + 0.5) - m) / R
			var l := q.length()
			if l > 1.0:
				if l < 1.20: img.set_pixel(x, y, Color(1.0, 0.95, 0.80, 0.34))
				elif l < 1.40: img.set_pixel(x, y, Color(1.0, 0.95, 0.80, 0.16))
				continue
			# bol geschaduwd, het licht van rechtsboven
			var s := (q - Vector2(0.24, -0.26)).length() + (Ruis.vlek(x, y, 9.0, 3) - 0.5) * 0.12
			var t := 1 if s < 0.80 else (2 if s < 1.12 else (3 if s < 1.26 else 4))
			if s < 0.34: t = 0
			# donkere zeeen
			var zee := Ruis.wolk(x + 40, y + 13, 24.0, 21)
			if zee < 0.42 and l < 0.90: t += 1
			if zee < 0.33 and l < 0.86: t += 1
			for v: Array in KRATERS:
				var d := q - Vector2(v[0], v[1])
				var r := d.length() / float(v[2])
				if r < 0.80: t = 3 if d.x - d.y < 0.35 * float(v[2]) else 4
				elif r < 1.10: t = 0 if d.x - d.y < 0.0 else 2
			img.set_pixel(x, y, K[clampi(t, 0, 5)])
	return Art.Plaat.new(img, -b / 2, -b / 2)

const KRATERS := [[-0.42, -0.30, 0.17], [0.34, 0.20, 0.20], [-0.16, 0.50, 0.15], [0.50, -0.36, 0.11], [-0.66, 0.18, 0.11], [0.12, 0.74, 0.09], [0.02, -0.66, 0.10], [0.66, 0.34, 0.08], [-0.30, 0.10, 0.07], [0.14, -0.20, 0.08], [-0.46, 0.62, 0.07], [0.36, 0.60, 0.06]]

## De haan zit vast waar de maan hoort. 0 hij schrikt ervan, 1 hij haalt adem, 2 hij kraait.
static func haan(p := {}) -> Art.Plaat:
	var d = preload("res://plekken/nachtdak/haangroot.gd").new()
	d.id = "haan"
	d.geg = d.gegevens()
	d.C = d.geg["kleuren"]
	var q: Art.Plaat = d.plaat(["schrikB", "kraaiM", "kraaitA"][_beeld(p)], 3)
	var b := 150
	var img := Image.create_empty(b, b, false, Image.FORMAT_RGBA8)
	for y in b:                                                    # dezelfde krans als de maan: hij hangt op haar plaats
		for x in b:
			var l := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(b, b) / 2.0)
			if l < 60.0: img.set_pixel(x, y, Color(1.0, 0.95, 0.80, 0.17))
			elif l < 72.0: img.set_pixel(x, y, Color(1.0, 0.95, 0.80, 0.08))
	var l_: Array = [[Art.Plaat.new(img, -b / 2, -b / 2), 0, 0], [q, 6, 50]]
	if _beeld(p) == 2:                                             # streepjes bij zijn snavel: wat een lawaai
		var s := Image.create_empty(30, 40, false, Image.FORMAT_RGBA8)
		for g: Array in [[28, 14, 14, 4], [26, 21, 8, 19], [28, 29, 12, 34]]:
			var n := 16
			for i in n:
				var t := float(i) / n
				var w := Vector2(g[0], g[1]).lerp(Vector2(g[2], g[3]), t)
				for dy in 2: s.set_pixel(int(w.x), int(w.y) + dy, Color("#FFF1C2"))
		l_.append([Art.Plaat.new(s, -58, -62), 0, 0])
	return Plaatwerk.stapel(l_)

## Rook uit de schoorsteen: ronde wolkjes die groter worden en wegdrijven. 4 beeldjes. kring (true): een losse ring.
static func rook(p := {}) -> Art.Plaat:
	var k := _beeld(p)
	const B := 66
	const H := 110
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	const W := [Color("#C3C5E0"), Color("#A3A8CF"), Color("#8288BA"), Color("#6B71A6")]
	for stap in range(4, -1, -1):
		var t := (stap + k / 4.0) / 5.0
		var m := Vector2(40.0 - 26.0 * t * t - 4.0 * sin(t * 7.0), H - 6 - t * (H - 24))
		var r := 4.0 + 10.5 * sin(minf(1.0, t * 1.5) * PI * 0.5) * (1.0 - 0.35 * maxf(0.0, t - 0.6) / 0.4)
		# een wolkje van drie bollen tegen elkaar
		var bol := [m, m + Vector2(-0.62, 0.30).rotated(stap * 0.5) * r, m + Vector2(0.55, 0.38).rotated(-stap * 0.4) * r]
		var maat_ := [r, r * 0.72, r * 0.66]
		for y in range(int(m.y - r * 1.3) - 2, int(m.y + r * 1.4) + 3):
			for x in range(int(m.x - r * 1.6) - 2, int(m.x + r * 1.6) + 3):
				if x < 0 or y < 0 or x >= B or y >= H: continue
				var beste := 99.0
				var wie := 0
				for i in 3:
					var d: float = (Vector2(x + 0.5, y + 0.5) - bol[i]).length() / maat_[i]
					if d < beste:
						beste = d
						wie = i
				if beste > 1.0: continue
				if t > 0.80 and (x + y) % 2: continue                # bovenaan lost hij op
				var q: Vector2 = (Vector2(x + 0.5, y + 0.5) - bol[0]) / r
				var s := (q - Vector2(0.50, -0.50)).length()
				if wie > 0: s = maxf(s, ((Vector2(x + 0.5, y + 0.5) - bol[wie]) / maat_[wie] - Vector2(0.45, -0.45)).length() + 0.15)
				img.set_pixel(x, y, W[0] if s < 0.72 else (W[1] if s < 1.12 else (W[2] if s < 1.48 else W[3])))
	if p.get("kring", false):
		img.fill(Color(0, 0, 0, 0))
		for y in 40:
			for x in 54:
				var d := Vector2((x - 26) / 22.0, (y - 20) / 13.0).length()
				if absf(d - 0.78) < 0.22: img.set_pixel(x + 4, y + 30, W[0] if x - 26 - (y - 20) * 1.6 > 6 else (W[1] if x - 26 - (y - 20) * 1.6 > -14 else W[2]))
	return Art.Plaat.new(img, -40, -H + 3)

# ------------------------------------------------------------------ tegen het dak

const LAD := Vector2i(36, 118)

const LAT := [Color("#E3C9B4"), Color("#C4A498"), Color("#A5868A"), Color("#85697A"), Color("#63506A")]

## Een ladder tegen het dak, van onder het beeld tot boven de nok. Het voetpunt is het midden van de nok.
static func ladder(_p := {}) -> Art.Plaat:
	var t := Penseel.new(LAD.x + 4, LAD.y)
	for i in 9:
		var y := 12.0 + i * 12.6
		var u := y / LAD.y
		t.bk(lerpf(11, 7, u), y, lerpf(28, 32, u), y + 4.0, LAT, {"toon": 2})
	t.vh([[8, 2], [12.5, 2], [8.5, LAD.y + 4], [2.5, LAD.y + 4]], LAT, {"toon": 2})
	t.vh([[27, 2], [31.5, 2], [37, LAD.y + 4], [31, LAD.y + 4]], LAT, {"toon": 1})
	return Art.Plaat.new(t.klaar(), -20, -18)

const SLANG := [Color("#C9E3B4"), Color("#9CCB9A"), Color("#73AD8C"), Color("#538C7C"), Color("#3D6C6C")]

## Een adder die precies zo ligt als de ladder: zijn bochten zijn de sporten. Zijn kop steekt boven de nok uit.
static func adder(_p := {}) -> Art.Plaat:
	var n := 620
	var lijn := PackedVector2Array()
	for i in n + 1:
		var u := float(i) / n                                      # 0 onderaan, 1 bij zijn nek
		var f := u * 8.0 * PI + 0.5
		var wijd := lerpf(11.6, 8.8, u)
		lijn.append(Vector2(20.0 + wijd * tanh(2.6 * sin(f)) / tanh(2.6), lerpf(LAD.y + 4.0, 20.0, u)))
	var img := Image.create_empty(LAD.x + 6, LAD.y, false, Image.FORMAT_RGBA8)
	var af := PackedFloat32Array()
	for y in LAD.y:
		for x in LAD.x + 4:
			var q := Vector2(x + 0.5, y + 0.5)
			var beste := 99.0
			var wie := 0
			for i in range(maxi(0, int((LAD.y + 4.0 - y - 14.0) / (LAD.y - 16.0) * n)), mini(n, int((LAD.y + 4.0 - y + 14.0) / (LAD.y - 16.0) * n)) + 1, 2):
				var d := q.distance_squared_to(lijn[i])
				if d < beste:
					beste = d
					wie = i
			var dik := 4.9 if wie > 40 else 2.5 + wie * 0.06
			var d := sqrt(beste)
			if d > dik: continue
			var naar := (q - lijn[wie]) / dik
			var l := naar.x * 0.5 - naar.y * 0.9
			var t := 1 if l > 0.35 else (2 if l > -0.35 else 3)
			if d > dik - 1.2 and l < 0.2: t = 4
			elif absi(posmod(wie, 34) - 17) < 7 and d < 2.6: t = 4 if absi(posmod(wie, 34) - 17) < 5 else 3        # het zigzag van een adder
			img.set_pixel(x, y, SLANG[t])
	var plaat := Art.Plaat.new(_rand(img, Color("#2E4A56")), -20, -18)
	# zijn kop: breed, met twee grote ogen naar jou toe en een gespleten tong
	var k := Penseel.new(44, 34)
	k.st([[21, 27], [21, 31]], 1.4, [Color("#E07A86")], {"toon": 0, "glad": true})
	k.st([[21, 31], [18.5, 33]], 1.2, [Color("#E07A86")], {"toon": 0, "glad": true, "lijn": false})
	k.st([[21, 31], [23.5, 33]], 1.2, [Color("#E07A86")], {"toon": 0, "glad": true, "lijn": false})
	k.ov(21, 16, 13.5, 11.0, SLANG, {"bol": true, "toon": 2})
	k.vh([[13, 9], [17, 6], [21, 10], [25, 6], [29, 9], [21, 15]], SLANG, {"toon": 4, "op": true, "glad": true})
	for x: float in [14.0, 28.0]:
		k.ov(x, 14.5, 5.0, 5.4, [Color("#FFFBE8")], {"toon": 0, "glad": true})
		k.ov(x + 0.4, 15.4, 2.8, 3.4, [OOG], {"toon": 0, "glad": true, "lijn": false})
		k.stip([[int(x) + 1, 13], [int(x) + 1, 14], [int(x) + 2, 13]], Color.WHITE)
	k.st([[15, 23], [21, 25], [27, 23]], 1.3, SLANG, {"toon": 4, "glad": true, "lijn": false})
	for x in [18, 24]: k.stip([[x, 20]], SLANG[4])
	return Plaatwerk.stapel([[plaat, 0, 0], [Art.Plaat.new(k.klaar(), -20, -36), 0, 0]])

# ------------------------------------------------------------------ klein en ver

const LETTER := {"a": ["...", "##.", "..#", ".##", "#.#", ".##"], "m": ["", "", "##.#.", "#.#.#", "#.#.#", "#.#.#"], "s": ["", "", ".##", "#..", ".#.", "..#", "##."], "k": ["#..", "#..", "#.#", "##.", "##.", "#.#"], "o": ["", "", ".#.", "#.#", "#.#", ".#."],
	"e": ["", "", ".#.", "#.#", "##.", "#..", ".##"], "t": [".#.", ".#.", "###", ".#.", ".#.", ".##"], "p": ["", "", "##.", "#.#", "##.", "#..", "#.."], "v": ["", "", "#.#", "#.#", "#.#", ".#."], "r": ["", "", "#.#", "##.", "#..", "#.."],
	"n": ["", "", "##.", "#.#", "#.#", "#.#"], "i": ["#", "", "#", "#", "#", "#"], "b": ["#..", "#..", "##.", "#.#", "#.#", "##."], "d": ["..#", "..#", ".##", "#.#", "#.#", ".##"], "u": ["", "", "#.#", "#.#", "#.#", ".##"]}
const ZWEEFT := [["a", 6, 26, 0], ["m", 22, 8, 1], ["s", 30, 34, 2], ["k", 46, 14, 3], ["o", 58, 28, 0], ["e", 74, 18, 2], ["t", 88, 34, 1], ["p", 98, 22, 3], ["v", 16, 46, 2], ["r", 112, 38, 0], ["n", 66, 44, 1], ["i", 104, 50, 3], ["b", 126, 26, 2], ["d", 42, 48, 3], ["u", 134, 46, 1]]

## Heel kleine letters die boven de heuvel waaien en glinsteren in het maanlicht. 4 beeldjes.
static func letters(p := {}) -> Art.Plaat:
	var k := _beeld(p)
	var img := Image.create_empty(168, 72, false, Image.FORMAT_RGBA8)
	for q: Array in ZWEEFT:
		var fase := posmod(k + int(q[3]), 4)
		var x: int = q[1] + [0, 1, 2, 1][fase]
		var y: int = q[2] + [1, 0, 1, 2][fase]
		var c: Color = [Color("#FFF6D8"), Color("#FFE9A8"), Color("#C9CBEC"), Color("#E9E2F0")][fase]
		var rij: Array = LETTER[q[0]]
		for j in rij.size():
			for i in (rij[j] as String).length(): if rij[j][i] == "#": img.set_pixel(x + i, y + j, c)
		if fase == 0:                                              # een glinstering
			for d in [[-2, 0], [-1, 0], [0, 0], [1, 0], [2, 0], [0, -1], [0, -2], [0, 1], [0, 2]]:
				var a := Vector2i(x + 4 + int(d[0]), y - 1 + int(d[1]))
				if a.x >= 0 and a.y >= 0 and a.x < 168 and a.y < 72: img.set_pixelv(a, Color("#FFFFFF") if absi(d[0]) + absi(d[1]) < 2 else Color(1, 0.97, 0.85, 0.6))
	return Art.Plaat.new(img, -84, -36)

## De eerste vlokken. Elk vlokje valt een eindje en is dan weg, en er is meteen weer een ander. 4 beeldjes.
static func sneeuw(p := {}) -> Art.Plaat:
	var k := _beeld(p)
	var img := Image.create_empty(270, 300, false, Image.FORMAT_RGBA8)
	for i in 58:
		var fase := posmod(k + i, 4)
		var x := Ruis.heel(i, 1, 5) % 262 + 4
		var y := Ruis.heel(i, 2, 5) % 270 + 2 + fase * 6
		x += [0, 1, 1, 0][fase] * (1 if i % 2 else -1)
		var groot := i % 5 == 0
		var a: float = [0.55, 1.0, 1.0, 0.5][fase]
		if groot:
			for d in [[0, 0], [1, 0], [0, 1], [1, 1], [-1, 0], [2, 1], [0, -1], [1, 2]]: img.set_pixel(x + int(d[0]), y + int(d[1]), Color(1, 1, 1, a if absi(d[0]) < 2 and absi(d[1]) < 2 else a * 0.6))
		elif i % 5 < 3: for d in [[0, 0], [1, 0], [0, 1], [1, 1]]: img.set_pixel(x + int(d[0]), y + int(d[1]), Color(0.95, 0.96, 1.0, a))
		else: img.set_pixel(x, y, Color(0.93, 0.94, 1.0, a))
	return Art.Plaat.new(img, 0, 0)

## Twee grote sterren die aan en uit gaan.
static func twinkel(p := {}) -> Art.Plaat:
	return Teken.vel([["...w...", "...w...", "..www..", "wwwwwww", "..www..", "...w...", "...w..."], ["...v...", "...w...", "...w...", "vwwwwwv", "...w...", "...w...", "...v..."], [".......", "...v...", "...w...", ".vwwwv.", "...w...", "...v...", "......."]][_beeld(p)], {"w": Color("#FFF8E0"), "v": Color("#B9BCE2")}, -3, -3)

## Een ster die valt. 0 hij staat stil, 1 .. 4 de streep, 5 hij is weg.
static func ster(p := {}) -> Art.Plaat:
	var k := _beeld(p)
	var img := Image.create_empty(96, 60, false, Image.FORMAT_RGBA8)
	if k == 5: return Art.Plaat.new(img, -8, -8)
	var kop: Vector2 = Vector2(8, 8) + Vector2(80, 44) * float([0.0, 0.22, 0.48, 0.74, 1.0][k])
	var lang: float = [0.0, 18.0, 36.0, 34.0, 16.0][k]
	for i in int(lang):
		var q: Vector2 = kop - Vector2(0.876, 0.482) * i
		var t := 1.0 - i / lang
		if q.x < 0 or q.y < 0: continue
		img.set_pixel(int(q.x), int(q.y), Color(1.0, 0.97, 0.82, t))
		if t > 0.5: img.set_pixel(int(q.x), int(q.y) + 1, Color(1.0, 0.92, 0.70, t * 0.8))
	for d in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [2, 0], [-2, 0], [0, 2], [0, -2]]: if k < 4: img.set_pixel(int(kop.x) + int(d[0]), int(kop.y) + int(d[1]), Color("#FFF8E0"))
	return Art.Plaat.new(img, -8, -8)

const UIL := {"n": Color("#3B3358"), "b": Color("#8C7A96"), "B": Color("#6B5C7E"), "d": Color("#544868"), "l": Color("#C6B6C4"), "L": Color("#A493AC"), "w": Color("#FFFBE8"), "k": OOG, "y": Color("#F0B860"), "o": Color("#D89A50")}

## Een uil op de schoorsteen. 0 slaapt, 1 een oog open, 2 twee ogen open, 3 hij houdt zijn vleugels over zijn oren.
static func uil(p := {}) -> Art.Plaat:
	var k := _beeld(p)
	var rijen := [".nn..........nn.", ".nBnnnnnnnnnnBn.", ".nBBBBBBBBBBBBn.", "nBBllllBBllllBBn", "nBllllllllllllBn", "nBllllllllllllBn", "nBlnnnllllnnnlBn", "nBllllllyylllLBn", "nBBlllLlyyLlLBBn", ".nBBLLLooLLLBBn.", "nBnbLlLllLlLbnBn", "nBnblLlLLlLlbnBn", "nBnbLlLllLlLbnBn", "nBnbblLlLlLbbnBn", "ndnnbbLlLlbbnndn", ".nn.nbbbbbbn.nn.", "....nyynnyyn....", "....yy.yy.yy...."]
	if k == 1:
		rijen[4] = "nBllllllllwwwlBn"
		rijen[5] = "nBlllllllwwkkwBn"
		rijen[6] = "nBlnnnllkwwkkwBn".replace("k", "k")
		rijen[6] = "nBlnnnlllwwwwwBn"
	elif k >= 2:
		rijen[4] = "nBlwwwlllwwwllBn"
		rijen[5] = "nBwwkkwlwwkkwlBn"
		rijen[6] = "nBwwkkwlwwkkwlBn"
		rijen[7] = "nBlwwwlyylwwwlBn"
	if k == 3:
		rijen = ["..nnnn....nnnn..", ".nBBdBn..nBdBBn.", "nBBdBBBnnBBBdBBn"] + [rijen[3], rijen[4], rijen[5], rijen[6], rijen[7], rijen[8], ".nBBLLLooLLLBBn.", "..nbLlLllLlLbn..", "..nblLlLLlLlbn..", "..nbLlLllLlLbn..", "..nbblLlLlLbbn..", "...nbbLlLlbbn...", "....nbbbbbbn....", "....nyynnyyn....", "....yy.yy.yy...."]
	return Teken.vel(rijen, UIL)

## Het zolderraam van de buren: het licht is aan, want niemand slaapt. 0 leeg, 1 een mol komt kijken, 2 hij heeft een kussen over zijn oren, 3 hij gaapt.
static func raam(p := {}) -> Art.Plaat:
	var k := _beeld(p)
	var t := Penseel.new(34, 40)
	t.vh([[2, 16], [17, 2], [32, 16], [32, 20], [2, 20]], Schilder.PAN, {"toon": 2})
	t.bk(4, 17, 30, 39, [Color("#6E78A8"), Color("#57618F"), Color("#454E7D")], {"toon": 1})
	t.bk(8, 18, 26, 36, [Palet.LICHT], {"toon": 0, "glad": true})
	var img := t.klaar()
	if k > 0:
		var m := Plaatwerk.mol()
		img.blend_rect(m.img, Rect2i(0, 0, 15, 12), Vector2i(9, 24))
		if k >= 2:
			for y in range(21, 27): for x in range(8, 26): if Vector2((x - 16.5) / 9.0, (y - 24) / 3.2).length() < 1.0: img.set_pixel(x, y, Color("#F4EFF6") if y < 25 else Color("#CFC5DA"))
			for q in [[9, 26], [9, 27], [10, 28], [24, 26], [24, 27], [23, 28]]: for d in 2: img.set_pixel(int(q[0]) + d - int(q[0] > 20), q[1], Color("#F4EFF6"))
		if k == 3: for y in range(31, 35): for x in range(14, 19): img.set_pixel(x, y, Color("#8F3549") if y < 34 else Color("#F3A9BA"))
	# de roeden van het raam, en een vensterbank
	for y in range(18, 36): if k == 0: img.set_pixel(17, y, Color("#57618F"))
	if k == 0: for x in range(8, 26): img.set_pixel(x, 26, Color("#57618F"))
	for x in range(6, 28): for y in 2: img.set_pixel(x, 36 + y, Color("#8089B6") if y == 0 else Color("#57618F"))
	return Art.Plaat.new(img, -17, -39)

## Een losse dakpan. 0 niets te zien, 1 twee oogjes, 2 een muis met haar steelpan, 3 ze zwaait.
static func dakpan(p := {}) -> Art.Plaat:
	var k := _beeld(p)
	var img := Image.create_empty(44, 44, false, Image.FORMAT_RGBA8)
	if k == 0:
		img.set_pixel(22, 30, Color(0, 0, 0, 0.004))
		return Art.Plaat.new(img, -22, -32)
	for y in range(17, 32): for x in range(13, 32): if y < 29 or (x > 14 and x < 30 and y < 30) or (x > 17 and x < 27): img.set_pixel(x, y, Color("#2E2440"))
	var l: Array = [[Art.Plaat.new(img, -22, -32), 0, 0]]
	if k == 1: l.append([Teken.vel(["ww..ww", "wk..wk", "ww..ww"], {"w": Color("#FFFBE8"), "k": OOG}), 0, -2])
	else:
		var m := Plaatwerk.muis(2 if k == 2 else 1)
		l.append([Art.Plaat.new(m.img.get_region(Rect2i(0, 0, m.img.get_width(), 15 if k == 2 else 17)), -m.img.get_width() / 2, -12), 1, -1])
	var t := Penseel.new(44, 24)                                     # de pan zelf ligt er scheef naast
	t.vh([[6, 10], [26, 2], [33, 14], [14, 22]], Schilder.PAN, {"toon": 1})
	t.st([[12, 9], [20, 20]], 2.4, Schilder.PAN, {"toon": 3, "lijn": false, "op": true, "glad": true})
	l.append([Art.Plaat.new(t.klaar(), 12, -12), 0, 6])
	return Plaatwerk.stapel(l)
