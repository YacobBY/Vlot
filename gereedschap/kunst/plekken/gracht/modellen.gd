# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de gracht: de lekke woonboot, de sloepjes, de stam in het water, de hekken, het kraampje met monsterdingen, de vlaggen en het bruggetje.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const G := preload("res://plekken/gracht/gevels.gd")
const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const MONSTER := [Color("#C9E3C0"), Color("#93C39C"), Color("#67A083"), Color("#4B806F"), Color("#3A6460")]

static func tabel() -> Dictionary:
	return {"huis": G.huis, "hotel": G.hotel, "luifel": G.luifel, "woonboot": woonboot, "emmertje": emmertje, "bootjes": bootjes, "boomstam": boomstam,
		"hekken": hekken, "monsterkraam": monsterkraam, "knuffel": knuffel, "vlaggen": vlaggen, "bruggetje": bruggetje, "straatlamp": straatlamp, "kranten": kranten,
		"meerpaaltje": meerpaaltje, "kuipboom": kuipboom, "fototouw": fototouw, "meeuwtje": meeuwtje, "rook": rook, "gluurder": gluurder, "statief": statief}

static func _om(v: Array, p: Dictionary) -> Array: return Vorm.draai(v) if p.get("om", false) else v

# ------------------------------------------------------------------ de woonboot

const ROMP := [Color("#8FB3B0"), Color("#6E9797"), Color("#567F83"), Color("#45686F"), Color("#37545D")]

## De lekke woonboot, langs x, met zijn boeg rechtsonder. Lapjes hout op de romp, een scheve schoorsteen, en uit een gaatje spuit een straaltje.
## beeld 1: een pixel dieper, en het straaltje springt verder.
static func woonboot(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var nacht: bool = p.get("nacht", false)
	const L := 25                                   # halve lengte
	for x in range(-L, L + 1):
		var half := 8.4 * (1.0 - pow(maxf(0.0, absf(x) - 15.0) / 11.5, 2.2) * 0.72)
		for z in range(-9, 10):
			if absf(z) > half: continue
			for y in range(0, 8):
				var rand := absf(z) > half - 1.3 or absi(x) == L
				if y > 5 and not rand: continue
				if y < 5 and not rand: continue
				var kl: Color = ROMP[2]
				if y == 0: kl = G.BORDEAUX[3]
				elif y == 1: kl = G.BORDEAUX[2]
				elif y == 7: kl = WIT[1]
				elif y == 4: kl = ROMP[3]
				elif Ruis.vlek(x + 90.0, y * 2.0, 6.0, 4) > 0.68: kl = Color("#9C7466")            # roest
				elif Ruis.punt(x / 2, y, 7) < 0.15: kl = ROMP[1]
				if y == 5 and not rand: kl = Palet.HOUT[2] if posmod(z, 3) else Palet.HOUT[3]   # het dek
				Vorm.bx(v, x, y, z, 1, 1, 1, kl)
	# opgespijkerde lapjes
	for q: Array in [[-14, 3, 6, 4], [3, 2, 5, 3], [13, 3, 4, 3]]:
		for i in q[2]:
			for j in q[3]: Vorm.bx(v, q[0] + i, q[1] + j - 1, 9, 1, 1, 1, Palet.HOUT[1 if (i + j) % 3 else 2] if i > 0 and i < q[2] - 1 or j % 2 else Palet.HOUT[4])
	# de kajuit: schots en scheef, met een dak van planken
	for x in range(-17, 9):
		for z in range(-6, 6):
			for y in range(6, 17):
				if x > -17 and x < 8 and z > -6 and z < 5: continue
				var kl: Color = Color("#E8D3AE") if (x + 40) % 4 else Color("#D3B890")
				if y == 6: kl = Palet.HOUT[4]
				if x == 8 and Ruis.punt(z, y, 3) < 0.2: kl = Color("#D3B890")
				Vorm.bx(v, x, y, z, 1, 1, 1, kl)
	for x in range(-19, 11):
		for z in range(-8, 8):
			var y := 17 + (1 if z > -5 and z < 4 else 0) + (1 if z > -2 and z < 2 else 0)
			var kl: Color = G.BORDEAUX[2] if posmod(x, 5) else G.BORDEAUX[3]
			if x in range(-9, -4) and z > 1: kl = Palet.HOUT[2] if posmod(z, 2) else Palet.HOUT[3]           # een lap op het dak
			Vorm.bx(v, x, y, z, 1, 1, 1, kl)
	# ramen en een deurtje
	for x: int in [-14, -5]:
		Vorm.bx(v, x - 1, 9, 6, 7, 6, 1, WIT[0])
		for i in 5:
			for j in 4:
				var kl := G.glas(nacht, x + i, j)
				if i in [0, 4] and j > 0: kl = Color("#E9B9A4") if not nacht else Palet.VUUR
				Vorm.bx(v, x + i, 10 + j, 6, 1, 1, 1, kl)
		Vorm.bx(v, x - 1, 8, 6, 7, 1, 2, Palet.HOUT[4])
		for i in 6: if i % 2 == 0: Vorm.bx(v, x + i - 1 + i % 3, 9, 7, 1, 2, 1, Palet.LOOF[3])
	Vorm.bx(v, 2, 6, 6, 5, 9, 1, G.GROEN[3])
	Vorm.bx(v, 3, 11, 6, 3, 3, 1, G.glas(nacht, 1, 1))
	Vorm.bx(v, 8, 9, -3, 1, 5, 5, WIT[0])                                     # raam aan de boegkant
	for i in 3:
		for j in 3: Vorm.bx(v, 8, 10 + j, -2 + i, 1, 1, 1, G.glas(nacht, i, j))
	# de schoorsteen staat scheef
	for j in 9: Vorm.bx(v, -12 - j / 3, 19 + j, -3, 2, 1, 2, G.IJZER[1 if j % 4 else 2])
	Vorm.bx(v, -16, 28, -4, 4, 1, 4, G.IJZER[2])
	# spullen op het dek: een bloembak, een autoband als stootkussen, een vlonder
	Vorm.bx(v, 12, 6, -5, 6, 3, 3, Palet.HOUT[3])
	for i in 6: Vorm.bx(v, 12 + i, 9, -4 + i % 2, 1, 1 + i % 2, 1, Palet.LOOF[3] if i % 2 else Palet.LOOF[2])
	for a in 14:
		var h := TAU * a / 14.0
		for d in 2: Vorm.bx(v, -21 + roundi(cos(h) * 2.4), 4 + roundi(sin(h) * 2.4), 7 + d, 1, 1, 1, G.IJZER[3 - d])
	Vorm.bx(v, 20, 8, 0, 1, 5, 1, Palet.HOUT[4])
	# het lek: een boogje water uit de romp
	var boog: Array = [[0, 3, 10], [0, 3, 11], [0, 2, 12], [0, 1, 12]] if k == 0 else [[0, 3, 10], [0, 4, 11], [0, 3, 12], [0, 2, 13], [0, 1, 13], [0, 0, 13]]
	for q: Array in boog: Vorm.bx(v, q[0] - 16, q[1], q[2] - 1, 1, 1, 1, Palet.WATER[0])
	Vorm.bx(v, -17, 3, 8, 2, 1, 1, G.IJZER[3])
	return _om(v, p)

## De emmer op het dek. beeld 0 leeg, 1 een druppel komt eraan, 2 plons, 3 een visje steekt zijn kop boven water, 4 hij blaast een bel.
static func emmertje(p := {}) -> Art.Plaat:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.cil(v, 0, 0, 0, 1.9, 5, Palet.BLAUW[2], 2.6)
	Vorm.cil(v, 0, 5, 0, 2.7, 1, Palet.BLAUW[1])
	Vorm.cil(v, 0, 5, 0, 1.8, 1, Palet.WATER[3])
	if k < 3: for i in 5: Vorm.bx(v, i - 2, 6 + [0, 2, 2, 2, 0][i], 0, 1, 1, 1, G.IJZER[1])
	if k == 1: Vorm.bx(v, 1, 12, 1, 1, 2, 1, Palet.WATER[0])
	if k == 2: for q: Array in [[2, 7, 2], [-1, 8, 2], [3, 8, 0], [1, 9, 3]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, Palet.WATER[0])
	var pl := Art.bak(v)
	if k < 3: return pl
	var vis := preload("res://kern/teken.gd").vel([
		"....OO......", "...OooO.....", "..OooooO....", ".OoowwooO...", ".OoowkooOo..", "OooowwoooOOo", "OoRRoooooOoO", ".OooooooO.OO", "..oooooo...."], {}, -6, -8)
	var img := Image.create_empty(pl.img.get_width(), pl.img.get_height() + 12, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(0, 12))
	var rand := Vector2i(-pl.dx, 12 - pl.dy - 10)                            # het midden van het water in de emmer
	img.blend_rect(vis.img, Rect2i(0, 0, 12, 9), rand + Vector2i(-6, -7))
	if k == 4:
		for y in range(-3, 3):
			for x in range(-3, 3):
				var d := Vector2(x + 0.5, y + 0.5).length()
				if d < 2.9: _zet(img, rand.x - 9 + x, rand.y - 6 + y, Palet.WATER[0] if d > 2.0 or x > 0 and y < -1 else Palet.WATER[1])
	return Art.Plaat.new(img, pl.dx, pl.dy - 12)

## Een lijntje boven het dek met natte foto's eraan: hier woont de fotograaf. beeld 0 tot 3: ze wiegen.
static func fototouw(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for i in 17:
		var y := 13 - roundi(sin(PI * i / 16.0) * 2.0)
		Vorm.bx(v, i, y, 0, 1, 1, 1, Palet.ZAND[3])
	for i in 4:
		var x := 2 + i * 4
		var y := 13 - roundi(sin(PI * x / 16.0) * 2.0)
		var scheef: int = [0, 1, 0, 0][(k + i) % 4]
		Vorm.bx(v, x - 1, y - 5, scheef, 3, 5, 1, WIT[0])
		Vorm.bx(v, x - 1, y - 4, scheef, 3, 3, 1, [Palet.BLAUW[3], Palet.STEEN[3], Palet.MINT[3], Palet.STEEN[4]][i])
		Vorm.bx(v, x, y, 0, 1, 1, 1, Palet.ROOD[2])
	return v

## Een fototoestel op drie poten.
static func statief(_p := {}) -> Array:
	var v: Array = []
	for q: Array in [[-3, 0], [2, 3], [2, -3]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(0, 9, 0), 0.0, Palet.HOUT[4])
	Vorm.bx(v, -2, 10, -2, 4, 4, 5, G.IJZER[3])
	Vorm.bx(v, 2, 11, -1, 1, 2, 3, G.IJZER[2])
	Vorm.bx(v, 3, 11, 0, 1, 2, 1, Palet.BLAUW[1])
	Vorm.bx(v, -1, 14, -1, 2, 1, 2, Palet.GEEL[3])
	return v

# ------------------------------------------------------------------ in het water

static func _sloep(v: Array, x0: int, z0: int, rij: Array, zeil: bool) -> void:
	for x in range(-9, 10):
		var half := 4.2 * (1.0 - pow(maxf(0.0, absf(x) - 3.0) / 6.8, 2.0) * 0.8)
		for z in range(-4, 5):
			if absf(z) > half: continue
			var rand := absf(z) > half - 1.1 or absi(x) == 9
			if rand:
				Vorm.bx(v, x0 + x, 0, z0 + z, 1, 4, 1, rij[3])
				Vorm.bx(v, x0 + x, 4, z0 + z, 1, 1, 1, WIT[1])
				Vorm.bx(v, x0 + x, 2, z0 + z, 1, 1, 1, rij[2])
			else: Vorm.bx(v, x0 + x, 1, z0 + z, 1, 1, 1, Palet.HOUT[2 if posmod(x, 3) else 3])
	if zeil:
		for x in range(-7, 8):
			for z in range(-3, 4):
				if absf(z) > 3.6 - absf(x) * 0.2: continue
				Vorm.bx(v, x0 + x, 5 + (1 if absi(z) < 2 else 0), z0 + z, 1, 1, 1, Palet.BLAUW[3] if (x + 9) % 6 else Palet.BLAUW[4])
	else:
		for x: int in [-4, 3]: Vorm.bx(v, x0 + x, 3, z0 - 3, 2, 1, 7, Palet.HOUT[1])
		Vorm.tak(v, Vector3(x0 - 6, 5, z0 + 2), Vector3(x0 + 6, 5, z0 - 1), 0.0, Palet.HOUT[3])

## Drie sloepjes aan de kade, met hun touwen: een rode, een groene, en een onder een blauw zeil.
static func bootjes(p := {}) -> Array:
	var v: Array = []
	_sloep(v, 0, 0, G.BORDEAUX, false)
	_sloep(v, 21, 1, G.GROEN, true)
	_sloep(v, 43, 0, Palet.GEEL, false)
	return _om(v, p)

## De boomstam: recht door het water, met een tak die omhoog steekt en nog drie blaadjes heeft. beeld 0 tot 2: hij deint.
static func boomstam(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var h: Array = Palet.HOUT
	for x in range(-12, 13):
		var r := 3.5 - absf(x) * 0.05 + 0.3 * sin(x * 0.7)
		for z in range(-4, 5):
			for y in range(-4, 5):
				var d := Vector2(z, y).length()
				if d > r: continue
				var kl: Color = h[5] if (x * 2 + z * 5 + y) % 7 < 2 else h[4]
				if y > 1: kl = h[3] if Ruis.punt(x / 2, z, 4) < 0.6 else h[4]
				if x == 12: kl = h[1] if d < 1.2 or (d > 2.0 and d < 2.8) else h[2]
				if y > 1 and Ruis.vlek(x + 30.0, z + 9.0, 5.0, 6) > 0.62: kl = Palet.MOS[3]
				Vorm.bx(v, x, y, z, 1, 1, 1, kl)
	Vorm.tak(v, Vector3(3, 2, -1), Vector3(-1, 12, -3), 1.0, h[4])
	Vorm.tak(v, Vector3(-1, 12, -3), Vector3(-6, 17, -2), 0.6, h[4])
	Vorm.tak(v, Vector3(0, 10, -3), Vector3(5, 15, -5), 0.0, h[3])
	Vorm.tak(v, Vector3(-8, 2, 1), Vector3(-10, 6, 2), 0.6, h[5])
	for q: Array in [[-7, 17, -2], [-5, 18, -3], [5, 15, -5]]: Vorm.bx(v, q[0], q[1] + (k & 1), q[2], 2, 1, 2, Palet.LOOF[3])
	return v.filter(func(q: Dictionary) -> bool: return q["y"] >= (-1 if k != 1 else 0)).map(func(q: Dictionary) -> Dictionary: return {"x": q["x"], "y": q["y"] - (0 if k != 1 else 1), "z": q["z"], "k": q["k"]})

# ------------------------------------------------------------------ op de kade

## Rood met witte hekken, zoals bij een wegafzetting: twee rijtjes langs de waterkant, om de hoek van de kade heen.
static func hekken(_p := {}) -> Array:
	var v: Array = []
	var rood: Array = Palet.ROOD
	var stuk := func(x0: int, z0: int, langs_x: bool) -> void:
		for i in 13:
			for y: int in [5, 6, 8, 9]:
				var kl: Color = rood[2] if (i / 3) % 2 == 0 else WIT[0]
				Vorm.bx(v, x0 + (i if langs_x else 0), y, z0 + (0 if langs_x else i), 1, 1, 1, kl)
		for i: int in [0, 12]:
			Vorm.bx(v, x0 + (i if langs_x else 0), 0, z0 + (0 if langs_x else i), 1, 11, 1, G.IJZER[1])
			Vorm.bx(v, x0 + (i if langs_x else -2), 0, z0 + (-2 if langs_x else i), 1 if langs_x else 5, 1, 5 if langs_x else 1, G.IJZER[2])
		var m := 6
		Vorm.bx(v, x0 + (m if langs_x else 0), 10, z0 + (0 if langs_x else m), 1, 2, 1, Palet.GEEL[2])
	for i in 3: stuk.call(22 + i * 15, 2, true)
	for i in 3: stuk.call(2, 22 + i * 15, false)
	return v

## Het kraampje: een groen gestreept doek met een tandenrand, en op de toonbank monsters van stof, mutsen met hoorns, en een bak friet.
static func monsterkraam(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	Vorm.bx(v, -12, 0, 0, 24, 9, 5, Palet.HOUT[3])
	for x in range(-12, 12, 4): Vorm.bx(v, x, 0, 4, 1, 9, 1, Palet.HOUT[4])
	Vorm.verf(v, -12, 11, 0, 0, 0, 5, Palet.HOUT[5])
	Vorm.bx(v, -13, 9, -1, 26, 1, 7, Palet.HOUT[2])
	for x: int in [-13, 12]:
		Vorm.bx(v, x, 0, -7, 1, 30, 1, Palet.HOUT[5])
		Vorm.bx(v, x, 10, 4, 1, 17, 1, Palet.HOUT[5])
	for z in range(-8, 7):
		var y := 33 - roundi(pow((z + 8) / 14.0, 1.6) * 5.0)
		for x in range(-15, 15):
			var kl: Color = MONSTER[2] if posmod(x + 15, 10) < 5 else MONSTER[0]
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, kl)
			if z == 6:                                                   # de rand is een rij tanden
				Vorm.bx(v, x, y - 2, z, 1, 1, 1, MONSTER[3])
				var t := posmod(x + 15, 5)
				if t < 4: Vorm.bx(v, x, y - 3, z, 1, 1, 1, WIT[0])
				if t in [1, 2]: Vorm.bx(v, x, y - 4, z, 1, 1, 1, WIT[0])
	# een bord met een tekening: een bult met twee ogen in de golven
	Vorm.bx(v, -11, 1, 5, 11, 7, 1, WIT[0])
	for i in 9:
		var hoog: int = [0, 1, 2, 3, 3, 3, 2, 1, 0][i]
		Vorm.bx(v, -10 + i, 3, 5, 1, hoog, 1, MONSTER[3])
		Vorm.bx(v, -10 + i, 2, 5, 1, 1, 1, Palet.BLAUW[2 + i % 2])
	for i: int in [3, 5]: Vorm.bx(v, -10 + i, 4, 5, 1, 1, 1, Palet.GEEL[1])
	# wimpels aan een touwtje
	for i in 5: Vorm.bx(v, 2 + i * 2, 5 + [1, 0, 0, 0, 1][i], 5, 1, 2, 1, [Palet.ROOD[2], MONSTER[2], Palet.GEEL[2], Palet.LILA[3], MONSTER[1]][i])
	# de waren: stoffen monsters, een muts met hoorns, puntzakken
	for q: Array in [[-10, MONSTER, 4], [-4, Palet.LILA, 3]]:
		Vorm.ell(v, q[0], 12, 2, 2.4, q[2] - 0.6, 2.2, q[1][3] if q[1] == Palet.LILA else q[1][2], {"e": 2.4, "ymin": 10})
		for s: int in [-1, 1]:
			Vorm.bx(v, q[0] + s, 13, 4, 1, 1, 1, WIT[0])
			Vorm.bx(v, q[0] + s * 2, 9 + q[2] + 2, 2, 1, 2, 1, Palet.GEEL[2])
	for j in 2:                                                         # een stapel mutsen met hoorntjes
		Vorm.cil(v, 2, 10 + j * 2, 2, 2.4, 2, [Palet.ROOD[2], MONSTER[2]][j])
	for s: int in [-1, 1]: Vorm.bx(v, 2 + s * 2, 14, 2, 1, 2, 1, WIT[0])
	for i in 2:                                                         # puntzakken friet
		Vorm.cil(v, 7 + i * 4, 10, 2, 0.8, 4, WIT[0], 1.8)
		for q: Array in [[-1, 0, 2], [0, 1, 3], [1, 0, 2], [0, -1, 3], [1, 1, 1]]: Vorm.bx(v, 7 + i * 4 + q[0], 13, 2 + q[1], 1, q[2], 1, Palet.GEEL[2 if q[2] > 2 else 1])
	Vorm.bx(v, 0, 25, -3, 1, 2, 1, Palet.HOUT[5])
	Vorm.ell(v, 0, 23, -3, 1.5, 1.9, 1.5, Palet.LICHT if nacht else Palet.GEEL[1], {"e": 2.2})
	return _om(v, p)

## Een monster van stof dat achter de toonbank vandaan komt: 0 alleen de hoorntjes, 1 zijn ogen, 2 helemaal, met een zwaaiend pootje, 3 het andere pootje. Plat getekend; zijn voetpunt is de rand van de toonbank.
static func knuffel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var kl := {"g": MONSTER[1], "G": MONSTER[2], "H": MONSTER[3], "D": MONSTER[4], "w": WIT[0], "W": WIT[2], "k": OOG, "y": Palet.GEEL[2], "Y": Palet.GEEL[3], "r": Palet.ROOD[3]}
	var lijf := ["..yy..........yy..", ".yyY..........yyY.", ".yYHHgggggggHHyY..", "..HggggggggggggH..", ".HgwwwwggggwwwwGH.", ".HwwwwwwggwwwwwwH.", "HgwwkkwwggwwkkwwGH", "HgwwkkwwggwwkkwwGH", "HggwwwwGGGGwwwwGGH",
		"HgggggGGGGGGGGGGGH", "HggDDDDDDDDDDDDGGH", "HggDwDwDwDwDwDDGGH", "HGgDrrrrrrrrrrDGGH", "HGGGDDDDDDDDDDGGHH", ".HGGGGGGGGGGGGGHH.", ".HHGGGGHHHHGGGGHH."]
	var hoog: int = [4, 9, 16, 16][k]
	var img := Image.create_empty(34, 22, false, Image.FORMAT_RGBA8)
	for y in hoog:
		for x in 18: if kl.has(lijf[y][x]): _zet(img, 8 + x, 21 - hoog + y, kl[lijf[y][x]])
	if k >= 2:
		for s: int in [-1, 1]:
			var op := (s == 1) == (k == 2)
			for a in 8:
				for c in 3: _zet(img, (7 - a if s < 0 else 26 + a), (15 - a if op else 14 + a / 3) + c, kl["g"] if c == 0 else (kl["G"] if a < 7 else kl["H"]))
	return Art.Plaat.new(img, -17, -20)

## Een bundel kranten met een touwtje eromheen; de bovenste ligt los. Er staan streepjes op, geen letters. beeld 1: de wind tilt hem op, 2: hij vouwt open.
static func kranten(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for y in 7: Vorm.bx(v, -5, y, -4, 11, 1, 9, WIT[1] if y % 2 else WIT[2])
	for y in 7:
		Vorm.bx(v, 0, y, 4, 1, 1, 1, Palet.HOUT[3])
		Vorm.bx(v, 5, y, 0, 1, 1, 1, Palet.HOUT[3])
	var krant := func(y: int, dx: int) -> void:
		Vorm.bx(v, -5 + dx, y, -4, 11, 1, 9, WIT[0])
		for x in range(-4, 5): Vorm.bx(v, x + dx, y, -3, 1, 1, 1, G.IJZER[1])            # de kop
		for z: int in [-1, 1, 3]:
			for x in range(-4, 5): if x < 0 and x != -1 or x > 0 and z > 0: Vorm.bx(v, x + dx, y, z, 1, 1, 1, Palet.STEEN[3])
		Vorm.bx(v, 1 + dx, y, -1, 4, 1, 2, Palet.STEEN[4])
	if k == 0: krant.call(7, 0)
	elif k == 1:
		krant.call(7, 0)
		for x in range(2, 6): for z in range(-4, 5): Vorm.bx(v, x, 7 + (x - 1), z, 1, 1, 1, WIT[0])
	else:
		krant.call(7, 0)
		for x in range(-1, 5): for z in range(-4, 5): Vorm.bx(v, x, 9 + absi(x - 2), z, 1, 1, 1, WIT[0] if (x + z) % 3 else Palet.STEEN[3])
	return v

## De straatlantaarn van Monding: gietijzer, met een vierkante kap. Aan de arm opzij (10 naar rechts voor, op hoogte 30) kan een vleermuis hangen; zonder: "arm": false. Ook de overkant gebruikt deze lantaarn.
static func straatlamp(p := {}) -> Array:
	var v: Array = []
	var aan: bool = p.get("aan", false)
	var y: Array = G.IJZER
	Vorm.cil(v, 0, 0, 0, 3.2, 2, y[2])
	Vorm.cil(v, 0, 2, 0, 2.2, 5, y[2], 1.4)
	Vorm.cil(v, 0, 7, 0, 1.0, 24, y[2])
	Vorm.cil(v, 0, 15, 0, 1.7, 1, y[1])
	Vorm.cil(v, 0, 30, 0, 1.9, 1, y[1])
	if p.get("arm", true):
		Vorm.bx(v, 1, 30, 0, 10, 1, 1, y[1])
		for q: Array in [[2, 26], [3, 27], [4, 28], [5, 29], [10, 29], [10, 31]]: Vorm.bx(v, q[0], q[1], 0, 1, 1, 1, y[2])
	Vorm.bx(v, -2, 31, -2, 5, 1, 5, y[2])
	for j in 7:
		for x in range(-2, 3):
			for z in range(-2, 3):
				if absi(x) < 2 and absi(z) < 2: continue
				var hoek := absi(x) == 2 and absi(z) == 2
				Vorm.bx(v, x, 32 + j, z, 1, 1, 1, y[2] if hoek else ((Palet.LICHT if j < 5 else Palet.LICHT_D) if aan else (Palet.GEEL[0] if j in [2, 3] else Color("#D8DCCB"))))
	Vorm.bx(v, -3, 39, -3, 7, 1, 7, y[1])
	Vorm.bx(v, -2, 40, -2, 5, 1, 5, y[2])
	Vorm.bx(v, -1, 41, -1, 3, 1, 3, y[2])
	Vorm.bx(v, 0, 42, 0, 1, 2, 1, y[1])
	return v

## Een ijzeren paaltje aan de kade, met een touw naar het water als `touw` = [dx, dy, dz] er is.
static func meerpaaltje(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.3, 1, G.IJZER[3])
	Vorm.cil(v, 0, 1, 0, 1.5, 5, G.IJZER[2])
	Vorm.cil(v, 0, 6, 0, 2.4, 2, G.IJZER[1])
	if p.has("touw"):
		var t: Array = p["touw"]
		for i in 15:
			var u := i / 14.0
			var q := Vector3(2, 4, 0).lerp(Vector3(t[0], t[1], t[2]), u) - Vector3(0, sin(PI * u) * 3.0, 0)
			Vorm.bx(v, q.x, q.y, q.z, 1, 1, 1, Palet.ZAND[3] if i % 2 else Palet.ZAND[4])
		Vorm.cil(v, 0, 3, 0, 1.9, 1, Palet.ZAND[3])
	return v

## Een boompje in een bak, bolrond geknipt, voor naast de ingang van het hotel.
static func kuipboom(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -3, 0, -3, 6, 6, 6, G.GROEN[3])
	Vorm.bx(v, -3, 5, -3, 6, 1, 6, G.GROEN[2])
	Vorm.bx(v, 0, 6, 0, 1, 5, 1, Palet.HOUT[4])
	Vorm.loof(v, 0, 14, 0, 4.6, 4.8, 4.6, Palet.LOOF.slice(2), {"zaad": p.get("zaad", 2), "ruw": 0.18})
	return v

## Drie vlaggen aan het hotel, aan schuine stokken: zeegroen met een witte golf, het wapen van Monding. beeld 0 tot 3: ze wapperen.
static func vlaggen(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	for n in 3:
		var x0 := -14 + n * 14
		Vorm.tak(v, Vector3(x0, 0, 1), Vector3(x0, 11, 10), 0.0, Palet.GEEL[3])
		Vorm.bx(v, x0, 12, 10, 1, 1, 1, Palet.GEEL[2])
		for j in 9:                                                     # het doek hangt schuin onder de stok, en golft
			var q := Vector3(x0, 10.4, 9.6).lerp(Vector3(x0, 2.6, 3.4), j / 8.0)
			for i in 9:
				var golf := roundi(sin((i * 0.8 + j * 0.3) - k * PI / 2.0 + n) * (0.3 + i * 0.13))
				var kl: Color = [Palet.MINT[4], G.BORDEAUX[2], Palet.MINT[4]][n]
				if i < 8 and absf(i - 3.8 - sin(j * 0.85 - k * PI / 2.0) * 1.4) < 1.1: kl = WIT[0]
				Vorm.bx(v, x0 + golf, roundi(q.y) - i, roundi(q.z), 1, 1, 1, kl if i < 8 else Palet.GEEL[2])
	return _om(v, p)

## Iemand achter het gordijn van het huis aan de overkant: 0 niets bijzonders, 1 een kier, 2 een snuit met een verrekijker. Precies op een raam van 5 x 8.
static func gluurder(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var nacht: bool = p.get("nacht", false)
	for i in 5:
		for j in 8:
			var kl: Color = [Color("#E3AE96"), Color("#D0957F"), Color("#E3AE96"), Color("#D0957F"), Color("#E3AE96")][i]      # het gordijn, met plooien
			if nacht: kl = [Palet.VUUR, Palet.LICHT_D][i % 2]
			if k > 0 and i in ([2] if k == 1 else [1, 2, 3]): kl = Palet.GROT[4] if not nacht else Palet.LICHT
			Vorm.bx(v, i, j, 0, 1, 1, 1, kl)
	if k == 2:
		Vorm.bx(v, 1, 0, 0, 3, 5, 1, Palet.HERFST[2])
		for i: int in [1, 3]: Vorm.bx(v, i, 5, 0, 1, 2, 1, Palet.HERFST[3])
		for i: int in [0, 3]:
			Vorm.bx(v, i, 2, 1, 2, 2, 2, G.IJZER[2])
			Vorm.bx(v, i, 2, 3, 2, 2, 1, Palet.BLAUW[1])
	return _om(v, p)

const Meeuw := preload("res://plekken/gracht/meeuw.gd")
static func meeuwtje(p := {}) -> Art.Plaat:
	var m := Meeuw.new()
	return m.plaat(p.get("doet", "rust"), p.get("kijkt", 0))

# ------------------------------------------------------------------ plat getekend

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(30, 40, false, Image.FORMAT_RGBA8)
	for i in 5:
		var t := (i + k / 4.0) / 5.0
		var r := 1.2 + sin(t * PI) * 3.0
		var m := Vector2(22 - t * t * 15.0 + sin(i * 2.2) * 1.2, 38 - t * 33.0)
		for y in 40:
			for x in 30:
				var d := Vector2(x - m.x, y - m.y).length()
				if d < r: _zet(img, x, y, Color(WIT[1] if x - m.x + (m.y - y) > -1.0 else WIT[2], 0.9 if t < 0.6 else 0.6))
	return Art.Plaat.new(img, -22, -39)

## Het bruggetje achterin, recht van voren: een boog van steen, een ijzeren hekje en twee lampjes. Zijn voetpunt is het midden van de boog, op het water.
static func bruggetje(p := {}) -> Art.Plaat:
	var nacht: bool = p.get("nacht", false)
	const B := 112
	const H := 46
	const C := 56
	const W := 40                                                        # hier begint het water
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var steen: Array = G.OKER_STEEN
	for x in B:
		var u := absf(x + 0.5 - C) / 56.0
		var dek := 15 + roundi(u * u * 7.0)                                 # de weg loopt bol
		var boog := W - roundi(19.0 * sqrt(maxf(0.0, 1.0 - pow((x + 0.5 - C) / 27.0, 2.0)))) if absf(x + 0.5 - C) < 27.0 else 99
		for y in range(dek, H):
			if y >= boog and y < W + 6:
				continue
			if y >= W + roundi(maxf(0.0, u - 0.5) * 8.0): continue
			var rij := (y - dek) / 3
			var t := Ruis.punt(floori((x + rij % 2 * 3) / 6.0), rij, 8)
			var kl: Color = steen[2] if t > 0.3 else steen[3]
			if t > 0.8: kl = steen[1]
			if (y - dek) % 3 == 2 or (x + rij % 2 * 3) % 6 == 0: kl = kl.lerp(steen[4], 0.35)
			if y == dek: kl = Palet.STEEN[0]
			elif y == dek + 1: kl = Palet.STEEN[1]
			elif y == dek + 2: kl = Palet.STEEN[3]
			# de stenen van de boog zelf
			var d := Vector2((x + 0.5 - C) / 27.0, (W - y) / 19.0).length()
			if d < 1.17 and y < W:
				var a := atan2((W - y) / 19.0, (x + 0.5 - C) / 27.0)
				kl = Palet.STEEN[1] if int(a * 7.0) % 2 else Palet.STEEN[2]
			if y > W - 3: kl = Palet.MOS[4].lerp(Palet.STEEN[4], 0.4)
			_zet(img, x, y, kl)
		# het hekje
		if x > 3 and x < B - 4:
			_zet(img, x, dek - 8, G.IJZER[1])
			_zet(img, x, dek - 7, G.IJZER[2])
			_zet(img, x, dek - 2, G.IJZER[2])
			if x % 4 == 0: for y in range(dek - 7, dek): _zet(img, x, y, G.IJZER[2])
			if x % 4 == 2: _zet(img, x, dek - 5, G.IJZER[1])
	for x0: int in [C - 24, C + 23]:                                      # de lampjes
		var dek := 15 + roundi(pow(absf(x0 + 0.5 - C) / 56.0, 2.0) * 7.0)
		for y in range(dek - 11, dek): for i in 2: _zet(img, x0 + i, y, G.IJZER[3 - i])
		for y in range(-3, 4):
			for x in range(-3, 5):
				if Vector2(x - 0.5, y).length() < 3.1: _zet(img, x0 + x, dek - 13 + y, (Palet.LICHT if x + 1 > -y else Palet.LICHT_D) if nacht else (WIT[0] if x + 1 > -y else Palet.GEEL[1]))
	return Art.Plaat.new(img, -C, -W)
