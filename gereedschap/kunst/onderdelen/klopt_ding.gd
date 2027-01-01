# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Klopt, zaak 2 (Zet hem nooit uit): wat er onder het zeil staat, en wat de vijf getuigen denken dat het is, in beeld/klopt_ding.png + .json. `bak.sh klopt_ding`.
## (0, 0) van alles wat groot is = het midden van het ding op het praatplein. In zaak 2 staat het op (116, 254): iets meer naar voren dan het zeil van de plek zelf, zodat er rechts plaats is voor het snoer. Alles kijkt naar +z (linksonder); +x (rechtsonder) ligt in het licht.
##   zeil#0 #1            het ding onder zijn zeil: vier wielen steken eronderuit, opzij een slinger, en een van de touwen is rood       zeil#los: het ligt ernaast
##   machine#0 #1 #2      de typemachine zelf, op wielen: rooster, klep met lint, rol met vel, toetsen, wagen, bel        slinger#0 tot #3: de slinger, los
##   i_rooster i_klep i_rol i_toetsen i_bel i_wagen        dezelfde zes onderdelen in inkt; op (0, 0) liggen ze precies op hun plek
##   oven orgel naai schuur tram        de vijf versies, en wat de getuige er zelf bij bedacht is los: oven_schoorsteen oven_deur orgel_pijpen naai_naald schuur_poten ...
##   snoer (ook als wit gat), stekker, stopcontact, afdruk, sleepspoor, spoor_sok, stof, blad, steen, blad_zes, prop, klontje, briefje ...
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Teken := preload("res://kern/teken.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/praatplein/modellen.gd")
const Glad := preload("res://plekken/praatplein/glad.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const BRONS: Array = M.BRONS
const L := [Color("#7C8FB0"), Color("#5F7298"), Color("#4C5C82"), Color("#3E4A6C"), Color("#343C58")]
const INKT := Color("#2B2433")
const BLAD := Color("#FFFDF4")
const ROODTOUW: Array = [Color("#F0A090"), Color("#DE6F62"), Color("#C4504E"), Color("#A23E46"), Color("#7E3440")]
const OP := 3                            ## zoveel staat de machine hoger dan de grond: zijn wielen

static func bak(uit: String) -> void:
	var p := {}
	for k in 2: p["zeil#%d" % k] = _zeil(k)
	for k in 3: p["machine#%d" % k] = _schaduw(_type(k))
	for k in 4: p["slinger#%d" % k] = Art.bak(_slinger(k))
	var d := _delen(0)
	for n: String in d: p["i_" + n] = inkt(Art.bak(d[n]))
	p["oven"] = _schaduw(_oven())
	p["oven_deur"] = Art.bak(_oven_deur())
	p["oven_schoorsteen"] = Art.bak(_schoorsteen())
	p["brood"] = Art.bak(_brood())
	p["meel"] = _meel(Color("#FFFDF6"), 3)
	p["orgel"] = _schaduw(_orgel())
	p["orgel_pijpen"] = Art.bak(_pijpen(1.0))
	p["orgel_kort"] = Art.bak(_pijpen(0.3))
	p["orgel_bordje"] = _bordje(["VAN", "ONS"])
	p["tranen"] = _plas()
	p["naai"] = _schaduw(_naai())
	p["naai_naald"] = Art.bak(_naald())
	p["naai_lap"] = Art.bak(_lap())
	p["schuur"] = _schaduw(_schuur())
	p["schuur_poten"] = Art.bak(_poten())
	p["stapel"] = Art.bak(_stapel())
	p["zaagsel"] = _meel(Color("#E8C48C"), 8)
	p["klontje"] = Art.bak(_klontje())
	p["tram"] = _schaduw(_tram(1.0))
	p["oude_tram"] = Art.bak(_tram(0.0))
	p["rails"] = _rails()
	p["halte"] = Art.bak(_halte())
	p.merge(_los())
	var at := Teken.atlas(p)
	Teken.bewaar(at[0], uit + "/klopt_ding.png")
	load("res://kern/bak.gd")._schrijf(uit + "/klopt_ding.json", {"platen": at[1], "anker": {"snoer": {"eind": SNOER[-1], "begin": SNOER[0]}}})

static func _schaduw(v: Array) -> Art.Plaat: return M._met_schaduw(Art.bak(v), v)

## Een plaat in inkt: zwart op wit papier. Waar twee vlakken van tint verschillen komt een lijn, en wat heel donker is wordt zwart.
static func inkt(p: Art.Plaat) -> Art.Plaat:
	var b := p.img.get_width() + 2
	var h := p.img.get_height() + 2
	var bron := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	bron.blit_rect(p.img, Rect2i(Vector2i.ZERO, p.img.get_size()), Vector2i.ONE)
	var uit := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var bij := func(x: int, y: int) -> Color: return bron.get_pixel(x, y) if x >= 0 and y >= 0 and x < b and y < h else Color(0, 0, 0, 0)
	for y in h: for x in b:
		var k: Color = bij.call(x, y)
		if k.a < 0.5:
			if (bij.call(x + 1, y) as Color).a > 0.5 or (bij.call(x - 1, y) as Color).a > 0.5 or (bij.call(x, y + 1) as Color).a > 0.5 or (bij.call(x, y - 1) as Color).a > 0.5: uit.set_pixel(x, y, INKT)
			continue
		var lijn := false
		for q: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			var n: Color = bij.call(x + q.x, y + q.y)
			if n.a > 0.5 and absf(n.get_luminance() - k.get_luminance()) > 0.085: lijn = true
		var l := k.get_luminance()
		uit.set_pixel(x, y, INKT if lijn or l < 0.3 else BLAD if l > 0.5 or (x + y) % 2 == 0 else Color("#C9C2CC"))
	return Art.Plaat.new(uit, p.dx - 1, p.dy - 1)

# ------------------------------------------------------------------ het ding

static func _wiel(v: Array, x: int, z: int, langs_x := true, r := 3.2) -> void:
	for a in range(-4, 5): for y in range(-4, 5):
		var d := Vector2(a, y).length()
		if d > r + 0.2: continue
		for k in 2:
			var c: Color = OOG if d > r - 1.1 else Palet.STEEN[3] if d > 1.1 else BRONS[1]
			v.append({"x": x + a, "y": 3 + y, "z": z + k, "k": c} if langs_x else {"x": x + k, "y": 3 + y, "z": z + a, "k": c})

## De zes onderdelen, elk als losse voxels: ze zitten in de machine, en als inkt op het zeil. 0: de wagen staat rechts; 1 en 2: hij schoof op.
static func _delen(k: int) -> Dictionary:
	var d := {"toetsen": [], "klep": [], "rol": [], "wagen": [], "bel": [], "rooster": []}
	for r in 3:                                                        # drie rijen ronde toetsen, als een trappetje; zonder letters
		for i in 6:
			var x := -11 + i * 4 + r % 2
			var z := 9 - r * 4
			var y := OP + 7 + r * 2 - (1 if k == 1 and r == 1 and i == 3 or k == 2 and r == 0 and i == 1 else 0)
			Vorm.bx(d["toetsen"], x, y - 1, z - 1, 2, 1, 2, Palet.STEEN[4])
			Vorm.bx(d["toetsen"], x, y, z - 1, 2, 1, 2, Palet.PLEISTER[0] if not (r == 0 and i == 5) else Palet.ROOD[1])
	Vorm.bx(d["toetsen"], -8, OP + 6, 11, 16, 1, 1, WIT[1])
	var c: Array = d["klep"]                                            # de klep staat half open: twee klossen met een lint ertussen
	for x: int in [-9, 6]:
		Vorm.cil(c, x, OP + 12, 0, 2.6, 2, Palet.STEEN[1])
		Vorm.cil(c, x, OP + 14, 0, 1.1, 1, BRONS[1])
	for x in range(-8, 6): Vorm.bx(c, x, OP + 13, 2, 1, 2, 1, Palet.ROOD[2] if x < -1 else OOG)
	for x in range(-11, 9): Vorm.bx(c, x, OP + 15, -3, 1, 4, 1, L[0])
	var w: int = [4, 0, -4][k]
	var g: Array = d["wagen"]
	Vorm.bx(g, -16 + w, OP + 13, -9, 30, 2, 7, Palet.STEEN[3])
	for x: int in [-17 + w, 13 + w]: Vorm.bx(g, x, OP + 14, -8, 2, 6, 6, BRONS[1])
	Vorm.tak(g, Vector3(-18 + w, OP + 18, -3), Vector3(-21 + w, OP + 21, 4), 0.6, Palet.STEEN[1])
	Vorm.ell(g, -21 + w, OP + 21.6, 4.6, 1.4, 1.4, 1.4, Palet.ROOD[2])
	var q: Array = d["rol"]
	for x in range(-15 + w, 13 + w): for y in range(-3, 4): for z in range(-3, 4):
		var ver := Vector2(y, z).length()
		if ver < 3.2 and ver > 1.6: q.append({"x": x, "y": OP + 17 + y, "z": -5 + z, "k": OOG if absi(x - w) < 12 else BRONS[1]})
	var hoog: int = [13, 15, 16][k]
	for x in range(-7 + w, 8 + w): for y in hoog:
		var z := -7 - (1 if y > 5 else 0) - (1 if y > 9 else 0)
		var letter := y in [4, 7, 10, 13] and x > -6 + w and x < (6 if y != 4 else 1) + w and (x + y * 3) % 7 != 0 and y > 3
		q.append({"x": x, "y": OP + 17 + y, "z": z, "k": WIT[4] if letter else (WIT[0] if y < hoog - 1 else WIT[2])})
	Vorm.ell(d["bel"], 11, OP + 14.0, -1, 2.6, 2.6, 2.6, Palet.GEEL[2], {"ymin": OP + 12})
	Vorm.bx(d["bel"], 11, OP + 16, -1, 1, 2, 1, BRONS[2])
	var s: Array = d["rooster"]                                          # opzij, achteraan: hier komt de warmte uit
	for z in range(-10, 0): for y in range(OP + 3, OP + 12):
		var rand := z == -10 or z == -1 or y == OP + 3 or y == OP + 11
		s.append({"x": 14, "y": y, "z": z, "k": BRONS[1] if rand else (Palet.STEEN[1] if (y - OP) % 2 else OOG)})
	return d

static func _type(k: int) -> Array:
	var v: Array = []
	Vorm.bx(v, -14, OP, -10, 28, 5, 22, L[2])
	Vorm.verf(v, -14, 13, OP + 2, OP + 2, -10, 11, L[1])
	for z in range(-10, 1): Vorm.bx(v, -14, OP + 5, z, 28, 8 if z > -9 else 7, 1, L[2])
	for x: int in [-14, 13]: for z in range(1, 12): Vorm.bx(v, x, OP + 5, z, 1, maxi(1, 7 - (z - 1) * 6 / 10), 1, L[1])
	Vorm.verf(v, -14, 13, OP + 12, OP + 12, -8, 0, L[1])
	for z in range(1, 12): Vorm.bx(v, -13, OP + 5, z, 26, maxi(1, 6 - (z - 1) * 6 / 10), 1, L[4])
	var d := _delen(k)
	for n: String in ["rooster", "toetsen", "klep", "wagen", "rol", "bel"]: v.append_array(d[n])
	for q: Array in [[-11, 11], [9, 11]]: _wiel(v, q[0], q[1], true)
	for q: Array in [[13, 6], [13, -8]]: _wiel(v, q[0], q[1], false)
	return v

static func _slinger(k: int) -> Array:
	var v: Array = []
	var h := [-90.0, 0.0, 90.0, 180.0][k] as float
	var a := Vector3(17, OP + 4, 6)
	var b := a + Vector3(0, sin(deg_to_rad(h)) * 5.0, cos(deg_to_rad(h)) * 5.0)
	Vorm.bx(v, 14, OP + 3, 5, 3, 2, 2, BRONS[1])
	Vorm.tak(v, a, b, 0.4, Palet.STEEN[2])
	Vorm.bx(v, 18, roundi(b.y) - 1, roundi(b.z) - 1, 3, 2, 2, Palet.ROOD[2])
	return v

static func _hoogte(x: float, z: float, k: int) -> float:
	var h: float = M._zeilhoogte(x, z, k)
	return h * 1.1 + 1.0 if h > 3.0 else h + 1.0 * clampf(h / 3.0, 0.0, 1.0)

static func _zeil(k: int) -> Art.Plaat:
	var touw := func(x: float, y: float, z: float):
		if absf(y - 5.4) < 0.75: return M.TOUW[2] if posmod(roundi((x - z) * 1.5 + y), 3) else M.TOUW[4]
		if absf(x - 3.0) < 0.6 and y > 4.8: return ROODTOUW[1] if posmod(roundi(z * 2.0), 3) else ROODTOUW[3]
		if absf(absf(x + 0.3 * sin(z)) - 11.0) < 0.16: return 1
		return null
	var pl := Glad.hoogteveld(func(x: float, z: float) -> float: return _hoogte(x, z, k), Rect2(-19, -14, 38, 30), 27.0, M.DOEK, touw)
	var w: Array = []                                                   # de wielen, onder de rand
	for q: Array in [[-13, 14], [9, 15]]: _wiel(w, q[0], q[1], true, 3.6)
	for q: Array in [[18, 8], [18, -8]]: _wiel(w, q[0], q[1], false, 3.6)
	var vorm: Array = []
	for x in range(-18, 19): for z in range(-14, 15):
		var h := floori(_hoogte(x, z, 0))
		if h >= 1: vorm.append({"x": x, "y": h - 1, "z": z, "k": M.DOEK[1]})
	# het zeil hangt een stukje boven de grond: daaronder is het donker, en staan de wielen
	var knoop := Teken.vel(["..rr.rr.", ".rRRrRRr", "..rRRRr.", "...rRr..", "..rr.rr.", ".rr...rr", ".r.....r"], {"r": ROODTOUW[3], "R": ROODTOUW[1]}, -4, -3)
	return M._met_schaduw(M._samen([[_donker(pl), 0, 0], [Art.bak(w), 0, 0], [pl, 0, -HANGT], [knoop, -20, 3 - HANGT]]), vorm + w)
const HANGT := 6                         ## pixels tussen de rand van het zeil en de grond
static func _donker(p: Art.Plaat) -> Art.Plaat:
	var img: Image = p.img.duplicate()
	for y in img.get_height(): for x in img.get_width(): if img.get_pixel(x, y).a > 0.5: img.set_pixel(x, y, Color("#5A4C5E"))
	return Art.Plaat.new(img, p.dx, p.dy)

# ------------------------------------------------------------------ Bakker: een oven

static func _steen(x: int, y: int, z: int) -> Color:
	var rij := y / 3
	var t := (x + z + rij * 4 + 400) % 8
	return Palet.BAKSTEEN[3] if y % 3 == 0 or t == 0 else Palet.BAKSTEEN[1 if Ruis.punt((x + z + rij * 4 + 400) / 8, rij, 3) > 0.4 else 2]

static func _oven() -> Array:
	var v: Array = []
	Vorm.bx(v, -15, 0, -11, 30, 4, 22, Palet.ROTS[1])
	Vorm.verf(v, -15, 15, 3, 3, -11, 11, Palet.ROTS[0])
	for x in range(-14, 15): for z in range(-10, 10): for y in range(4, 24):
		var d := Vector2(x / 14.0, maxf(0.0, y - 11) / 12.0).length()
		if d > 1.0 or d < 0.72 and y > 11 and z > -9 and z < 8: continue
		var mond := z > 6 and Vector2(x / 6.5, maxf(0.0, y - 9) / 6.5).length() < 1.0 and y > 5
		v.append({"x": x, "y": y, "z": z, "k": (Palet.VUUR if y < 8 else Color("#C7603E") if y < 11 else OOG) if mond else _steen(x, y, z)})
	return v
static func _oven_deur() -> Array:
	var v: Array = []
	for x in range(-7, 8): for y in range(5, 17):
		var d := Vector2(x / 7.4, maxf(0.0, y - 9) / 7.4).length()
		if d >= 1.0: continue
		v.append({"x": x, "y": y, "z": 10, "k": Palet.STEEN[5] if d > 0.84 or y == 5 else Palet.STEEN[3] if (x + 20) % 5 else Palet.STEEN[4]})
	Vorm.bx(v, -4, 10, 11, 8, 1, 1, BRONS[1])
	return v
static func _schoorsteen() -> Array:
	var v: Array = []
	for x in range(-10, -3): for z in range(-8, -1): for y in range(20, 42):
		if x in [-10, -4] or z in [-8, -2] or y > 40: v.append({"x": x, "y": y, "z": z, "k": _steen(x, y, z)})
	Vorm.bx(v, -11, 41, -9, 9, 2, 9, Palet.ROTS[1])
	Vorm.bx(v, -9, 43, -7, 5, 1, 5, OOG)
	return v
static func _brood() -> Array:
	var v: Array = []
	Vorm.ell(v, 0, 2, 0, 6, 3, 3, Color("#DDA05A"), {"ymin": 0})
	for x: int in [-3, 0, 3]: Vorm.verf(v, x, x, 4, 5, -1, 1, Color("#F6D9A4"))
	return v

## Stof op de grond: meel, of zaagsel.
static func _meel(k: Color, zaad: int) -> Art.Plaat:
	var img := Image.create_empty(190, 96, false, Image.FORMAT_RGBA8)
	for y in 96: for x in 190:
		var d := Vector2((x - 95) / 95.0, (y - 48) / 48.0).length()
		if d < 1.0 and Ruis.punt(x, y, zaad) > 0.58 + d * 0.36: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -95, -48)

# ------------------------------------------------------------------ de meeuwen: een orgel

static func _orgel() -> Array:
	var v: Array = []
	var H: Array = [Color("#C98A62"), Color("#AD6E50"), Color("#935A46"), Color("#774740")]
	Vorm.bx(v, -16, 0, -10, 32, 3, 14, H[3])
	Vorm.bx(v, -15, 3, -9, 30, 20, 11, H[2])
	for x: int in [-15, -1, 13]: Vorm.bx(v, x, 3, 2, 2, 20, 1, H[1])
	Vorm.bx(v, -16, 22, -10, 32, 2, 13, H[1])
	Vorm.verf(v, -13, -2, 7, 19, 1, 1, H[3])
	Vorm.verf(v, 1, 12, 7, 19, 1, 1, H[3])
	Vorm.bx(v, -14, 9, 3, 28, 2, 7, H[1])                                # het blad waar de toetsen op liggen
	for x: int in [-14, 12]: Vorm.bx(v, x, 0, 7, 2, 9, 2, H[2])
	for i in 7: Vorm.bx(v, 15, 6 + i * 2, -6, 1, 1, 6, BRONS[1] if i % 2 else H[3])
	Vorm.bx(v, -9, 0, 13, 18, 1, 2, H[3])                                # het bankje
	Vorm.bx(v, -10, 6, 12, 20, 1, 5, H[0])
	for x: int in [-9, 8]: Vorm.bx(v, x, 0, 13, 1, 6, 3, H[2])
	return v
## Pijpen tot ver boven het dak; kort = zoals ze na het scheuren zijn.
static func _pijpen(lang: float) -> Array:
	var v: Array = []
	for i in 9:
		var x := -13 + i * 3
		var h := roundi((30 + [10, 18, 27, 36, 42, 36, 27, 18, 10][i]) * lang)
		for z: int in [-7, -4] if i % 2 else [-6]:
			var top := h - (0 if z != -4 else roundi(8 * lang))
			Vorm.cil(v, x, 24, z, 1.25, top, BRONS[0] if i % 2 else BRONS[1])
			Vorm.verf(v, x - 1, x + 1, 27, 28, z, z + 2, OOG)
			Vorm.cil(v, x, 24 + top, z, 1.6, 1, BRONS[2])
	return v
static func _bordje(regels: Array) -> Art.Plaat:
	var img := Image.create_empty(30, 30, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(13, 18, 4, 12), Palet.HOUT[5])
	img.fill_rect(Rect2i(14, 18, 2, 11), Palet.HOUT[3])
	img.fill_rect(Rect2i(0, 0, 30, 20), Palet.HOUT[5])
	img.fill_rect(Rect2i(1, 1, 28, 18), Color("#FFF6E0"))
	for i in regels.size(): Teken.schrijf(img, regels[i], 15 - regels[i].length() * 2, 4 + i * 7, Palet.ROOD[3])
	return Art.Plaat.new(img, -15, -29)
## Het plein staat blank van de tranen.
static func _plas() -> Art.Plaat:
	var img := Image.create_empty(250, 118, false, Image.FORMAT_RGBA8)
	for y in 118: for x in 250:
		var d := Vector2((x - 125) / 125.0, (y - 59) / 59.0).length() + sin(atan2(y - 59.0, (x - 125) * 0.5) * 9.0) * 0.05
		if d > 0.94: continue
		var golf := posmod(x + y * 3 + roundi(sin(y * 0.4) * 9.0), 46) < 9 and y % 5 == 0
		img.set_pixel(x, y, Color("#E2F6F4E0") if golf or d > 0.91 else Color("#88C8DFA8"))
	return Art.Plaat.new(img, -125, -59)

# ------------------------------------------------------------------ Wolf: een naaimachine

static func _naai() -> Array:
	var v: Array = []
	var Z: Array = [Color("#7A7F96"), Color("#565C76"), Color("#434860"), Color("#33374D")]
	Vorm.bx(v, -17, 0, -8, 34, 4, 16, Palet.HOUT[4])
	Vorm.bx(v, -16, 4, -7, 32, 2, 14, Z[2])
	Vorm.verf(v, -16, 15, 5, 5, 6, 6, BRONS[1])
	Vorm.bx(v, 8, 6, -4, 8, 15, 8, Z[1])
	Vorm.bx(v, -14, 19, -4, 30, 7, 8, Z[1])
	Vorm.verf(v, -14, 15, 25, 25, -4, 3, Z[0])
	Vorm.bx(v, -15, 11, -4, 7, 15, 8, Z[2])
	Vorm.verf(v, -15, 15, 22, 22, 3, 3, BRONS[1])
	for x in range(-5, 7): if (x + 5) % 4 < 2: Vorm.verf(v, x, x, 20, 21, 3, 3, BRONS[1])
	for z in range(-8, 9): for y in range(-8, 9):                         # het wiel opzij
		var d := Vector2(y, z).length()
		if d < 8.2 and (d > 6.2 or absi(y) < 1 or absi(z) < 1 or d < 2.0): Vorm.bx(v, 17, 19 + y, z, 2, 1, 1, BRONS[1] if d > 6.2 else Z[0])
	Vorm.cil(v, 2, 26, 0, 1.6, 4, Palet.ROZE[2])                          # een klosje garen
	return v
static func _naald() -> Array:
	var v: Array = []
	Vorm.bx(v, -12, 6, 0, 1, 46, 1, Palet.STEEN[1])
	Vorm.bx(v, -13, 48, 0, 3, 5, 1, Palet.STEEN[1])
	Vorm.verf(v, -12, -12, 49, 51, 0, 0, OOG)
	return v
## De lap stof komt eruit en stroomt de straat in.
static func _lap() -> Array:
	var v: Array = []
	for z in range(8, 62):
		var y := roundi(maxf(0.0, 5.0 - (z - 8) * 0.9) + (sin(z * 0.45) + 1.0) * 0.8)
		for x in range(-14, -4):
			var xx := x + roundi(sin(z * 0.12) * 2.0)
			v.append({"x": xx, "y": y, "z": z, "k": Palet.ROZE[1] if (x + z) % 6 > 1 else Palet.ROZE[3] if (x - z) % 6 == 0 else WIT[0]})
	return v

# ------------------------------------------------------------------ Specht: een schuurmachine

static func _schuur() -> Array:
	var v: Array = []
	for x in range(-15, 15): for z in range(-10, 11): for y in range(9, 21 if z < 2 else 21 - (z - 2) * 2 / 3):
		if x in [-15, 14] or z in [-10, 10] or y > (18 if z < 2 else 18 - (z - 2) * 2 / 3) or y == 9:
			v.append({"x": x, "y": y, "z": z, "k": Palet.HOUT[3] if (y if x != 14 or true else 0) % 4 == 0 else Palet.HOUT[1 if Ruis.punt(x / 5, y / 4, 4) > 0.5 else 2]})
	for x: int in [-15, 14]: for z: int in [-10, 10]: Vorm.bx(v, x, 9, z, 1, 11 if z < 0 else 7, 1, Palet.HOUT[4])
	Vorm.cil(v, -10, 21, -6, 2.0, 3, Palet.ROOD[2])
	Vorm.bx(v, 15, 12, -2, 1, 5, 5, Palet.STEEN[3])
	for i in 9: Vorm.bx(v, 15 + i / 3, 14 + (i % 2), 0 + i / 4, 1, 1, 1, Palet.STEEN[4])
	return v
static func _poten() -> Array:
	var v: Array = []
	for x: int in [-12, 11]: for z: int in [-7, 7]:
		Vorm.cil(v, x, 0, z, 3.0, 9, Palet.HOUT[4], 2.2)
		Vorm.cil(v, x, 0, z, 3.6, 2, Palet.HOUT[5])
	Vorm.spikkel(v, 0, [Palet.HOUT[3], Palet.HOUT[5]], 0.25, 5)
	return v
static func _stapel() -> Array:
	var v: Array = []
	for i in 6: Vorm.bx(v, -5 + i % 2, i, -4 + (i * 2) % 3, 10, 1, 8, Color("#D9A86C") if i % 2 else Color("#C08A56"))
	Vorm.spikkel(v, v.size() - 80, [Color("#E9C48E"), Color("#A8764A")], 0.4, 2)
	return v
## Zo klaar als een klontje: het heeft een strik om, en een koffertje bij zich.
static func _klontje() -> Array:
	var v: Array = []
	Vorm.bx(v, -4, 1, -4, 8, 8, 8, WIT[0])
	Vorm.spikkel(v, 0, [WIT[1], WIT[2]], 0.3, 6)
	for x: int in [-2, 2]: Vorm.bx(v, x, 0, 3, 1, 1, 2, OOG)
	Vorm.bx(v, -2, 6, 4, 1, 1, 1, OOG)
	Vorm.bx(v, 1, 6, 4, 1, 1, 1, OOG)
	for q: Array in [[-3, 3], [-2, 2], [-2, 3], [-2, 4], [0, 3], [1, 2], [1, 3], [1, 4], [2, 3], [-3, 2], [-3, 4], [2, 2], [2, 4]]: Vorm.bx(v, q[0], q[1], 4, 1, 1, 1, Palet.ROOD[2])
	Vorm.bx(v, 6, 0, 0, 3, 4, 6, Palet.AARDE[2])
	Vorm.verf(v, 6, 8, 2, 2, 0, 5, BRONS[0])
	Vorm.bx(v, 7, 4, 2, 1, 1, 2, Palet.AARDE[4])
	return v

# ------------------------------------------------------------------ Schildpad: een tram

static func _tram(nieuw: float) -> Array:
	var v: Array = []
	var oud := nieuw < 0.5
	var lx := 20 if not oud else 9
	var lz := 8 if not oud else 4
	var h := 24 if not oud else 11
	var G: Array = [Color("#FFE08A"), Color("#F5C04C"), Color("#D99A3A")] if not oud else [Color("#D8C9A8"), Color("#B9A583"), Color("#96846A")]
	for x in range(-lx, lx + 1): for z in range(-lz, lz + 1): for y in range(3 if not oud else 2, h):
		var buiten := absi(x) == lx or absi(z) == lz or y == h - 1
		if not buiten or absi(x) == lx and absi(z) == lz: continue
		var raam := y > h * 0.48 and y < h - 4 and (absi(z) == lz and posmod(x + lx, 8 if not oud else 5) > 1 or absi(x) == lx and absi(z) < lz - 1)
		var k: Color = WIT[0] if y == h - 1 else Palet.ROOD[2] if y == roundi(h * 0.4) else G[1] if y > h * 0.4 else G[0]
		if raam: k = Palet.BLAUW[1] if (x + y) % 5 else Palet.BLAUW[0]
		v.append({"x": x, "y": y, "z": z, "k": k})
	Vorm.bx(v, -lx + 2, h, -lz + 2, lx * 2 - 3, 1, lz * 2 - 3, WIT[2])
	for x in ([-13, -7, 7, 13] if not oud else [-5, 5]):
		for a in range(-3, 4): for y in range(0, 6):
			if Vector2(a, y - 2.6).length() < (3.0 if not oud else 2.2): Vorm.bx(v, x + a, y, lz - 1, 1, 1, 2, OOG if Vector2(a, y - 2.6).length() > 1.4 else Palet.STEEN[2])
	if not oud:
		for z: int in [-5, 4]: Vorm.bx(v, lx + 1, 6, z, 1, 3, 2, Palet.LICHT)
		Vorm.bx(v, lx + 1, 4, -6, 1, 1, 13, Palet.STEEN[3])
	else:                                                               # een slaapmuts op
		for i in 7: Vorm.bx(v, -4 + i, h + 1 + i / 2, -2 + i / 3, maxi(1, 7 - i), 1, maxi(1, 5 - i), Palet.BLAUW[2] if i % 2 else WIT[0])
		Vorm.ell(v, 5, h + 2, 2, 1.3, 1.3, 1.3, WIT[0])
	return v
## Glimmende nieuwe rails, dwars over het plein.
static func _rails() -> Art.Plaat:
	var img := Image.create_empty(262, 150, false, Image.FORMAT_RGBA8)
	var zet := func(px: float, py: float, k: Color) -> void:
		var x := roundi(px) + 131
		var y := roundi(py) + 75
		if x >= 0 and y >= 0 and x < 262 and y < 150: img.set_pixel(x, y, k)
	for i in range(-66, 67, 6): for z in range(-9, 10): for d in 3: for e in 2: zet.call((i + d * 0.5 - z) * 2.0 + e, i + d * 0.5 + z, Palet.HOUT[4] if d else Palet.HOUT[3])
	for a in range(-264, 265):
		var x := a / 4.0
		for z: int in [-5, 5]: for e in 4: zet.call((x - z) * 2.0 + (e % 2), x + z - (e / 2), Palet.STEEN[0] if e / 2 else Palet.STEEN[4])
	return Art.Plaat.new(img, -131, -75)
static func _halte() -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.2, 1, Palet.STEEN[4])
	Vorm.bx(v, 0, 1, 0, 1, 26, 1, Palet.STEEN[3])
	for y in range(-5, 6): for z in range(-5, 6):
		var d := Vector2(y, z).length()
		if d < 5.3: Vorm.bx(v, 1, 28 + y, z, 1, 1, 1, Palet.ROOD[2] if d > 4.0 else OOG if (z == 0 and y > -1 and y < 4) or (y == 0 and z < 1 and z > -3) else WIT[0])
	return v

# ------------------------------------------------------------------ de grond: het snoer, de stekker, de sporen, de bladen

## Van onder het zeil naar de voet van de lantaarn, in pixels vanaf het midden van het zeil.
const SNOER := [[46, 14], [58, 5], [60, -12], [53, -30], [50, -50], [54, -68], [56, -84]]
static func _pad(punten: Array, per := 14) -> PackedVector2Array:
	var uit := PackedVector2Array()
	var p: Array = punten.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
	for i in p.size() - 1:
		for j in per:
			var t := j / float(per)
			var a: Vector2 = p[maxi(0, i - 1)]
			var d: Vector2 = p[mini(p.size() - 1, i + 2)]
			uit.append((p[i] as Vector2).cubic_interpolate(p[i + 1], a, d, t))
	uit.append(p[-1])
	return uit
static func _lijn(punten: Array, dik: int, f: Callable) -> Art.Plaat:
	var l := _pad(punten)
	var v := Rect2(l[0], Vector2.ZERO)
	for q in l: v = v.expand(q)
	v = v.grow(dik + 3).abs()
	var o := Vector2i(v.position.floor())
	var img := Image.create_empty(ceili(v.size.x) + 2, ceili(v.size.y) + 2, false, Image.FORMAT_RGBA8)
	for i in l.size(): f.call(img, Vector2i(l[i].round()) - o, i, l)
	return Art.Plaat.new(img, o.x, o.y)
static func _vlek(img: Image, c: Vector2, rx: float, ry: float, k: Color) -> void:
	for y in range(floori(c.y - ry), ceili(c.y + ry) + 1): for x in range(floori(c.x - rx), ceili(c.x + rx) + 1):
		if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height(): continue
		if pow((x - c.x) / rx, 2) + pow((y - c.y) / ry, 2) <= 1.0 and img.get_pixel(x, y).a < k.a: img.set_pixel(x, y, k)

static func _los() -> Dictionary:
	var p := {}
	var D := Color("#4b3a4466")                                          # een spoor in het stof
	p["snoer"] = _lijn(SNOER, 2, func(img: Image, q: Vector2i, i: int, _l: PackedVector2Array) -> void:
		img.fill_rect(Rect2i(q - Vector2i(1, 1), Vector2i(3, 3)), OOG)
		if i % 3: img.set_pixelv(q - Vector2i(0, 1), Color("#8A7C88")))
	p["stekker"] = Teken.vel(["....kk....", "..kkggk...", "kkgGGGkss.", ".kgGGGk...", "..kGGGkss.", "...kkk...."], {"k": OOG, "g": Color("#8A7C88"), "G": Color("#6B5E6C"), "s": BRONS[0]}, 0, -3)
	p["stekker_in"] = Teken.vel(["..kkk.", ".kgGGk", "kGGGGk", ".kGGk.", "..kk.."], {"k": OOG, "g": Color("#8A7C88"), "G": Color("#6B5E6C")}, -3, -3)
	p["stopcontact"] = Teken.vel([".kkkkkkkkk.", "kwwwwwwwwwk", "kwWWWWWWWwk", "kwWkWWWkWwk", "kwWWWWWWWwk", "kwwwwwwwwwk", ".kkkkkkkkk."], {"k": OOG, "w": WIT[0], "W": WIT[2]}, -5, -3)
	# waar Luiaard viel: een lijf, en twee heel lange armen, wijd
	var img := Image.create_empty(60, 40, false, Image.FORMAT_RGBA8)
	_vlek(img, Vector2(30, 22), 11, 8, D)
	_vlek(img, Vector2(30, 11), 6, 4.6, D)
	for k: int in [-1, 1]:
		for i in 20: _vlek(img, Vector2(30 + k * (8 + i), 18 - i * 0.34 + sin(i * 0.25) * 1.2), 2.3, 1.8, D)
		for i in 3: _vlek(img, Vector2(30 + k * 28.0, 8 + i * 2.6), 1.5, 0.9, D)
		for i in 7: _vlek(img, Vector2(30 + k * (5 + i * 0.3), 28 + i), 2.6, 1.6, D)
	p["afdruk"] = Art.Plaat.new(img, -30, -22)
	p["sleepspoor"] = _lijn([[0, 0], [-3, 16], [-12, 34], [-22, 50], [-28, 66]], 12, func(im: Image, q: Vector2i, i: int, _l: PackedVector2Array) -> void:
		for dx in range(-9, 10):
			var x := q.x + dx
			if x < 0 or x >= im.get_width() or q.y < 0 or q.y >= im.get_height(): continue
			if absi(dx) > 7 or (dx * 3 + i) % 7 < 3: im.set_pixel(x, q.y, Color("#4b3a4450") if absi(dx) <= 7 else Color("#4b3a4478")))
	# een klauw, een sok, een klauw, een sok; het stapt hoog over het snoer heen
	p["spoor_sok"] = _sporen()
	# stof en blaadjes die het snoer verstoppen
	var l := _pad(SNOER)
	var st := Image.create_empty(110, 130, false, Image.FORMAT_RGBA8)
	for i in range(0, l.size(), 2):
		var c := l[i] + Vector2(30, 90)
		for j in 26:
			var h := Ruis.punt(i * 31 + j, j, 9) * TAU
			var q := Vector2i((c + Vector2.from_angle(h) * Vector2(9, 5) * Ruis.punt(j, i, 4)).round())
			if q.x < 1 or q.y < 1 or q.x > 107 or q.y > 127: continue
			st.set_pixelv(q, [Color("#E3C9A2"), Color("#D2B48C"), Color("#F0DDB8")][j % 3])
			if j % 13 == 0:
				var k: Color = [Color("#D98A4E"), Color("#C2693F"), Color("#E5B04F")][i / 2 % 3]
				st.fill_rect(Rect2i(q, Vector2i(3, 2)), k)
				st.set_pixelv(q + Vector2i(0, 0), k.darkened(0.25))
	p["stof"] = Art.Plaat.new(st, -30, -90)
	# een getypt blad op de keien, met een steen erop
	var vel := Image.create_empty(36, 24, false, Image.FORMAT_RGBA8)
	for y in 20: for x in range(roundi((19 - y) * 0.5), 26 + roundi((19 - y) * 0.5)):
		var rand := y in [0, 19] or x == roundi((19 - y) * 0.5) or x == 25 + roundi((19 - y) * 0.5)
		vel.set_pixel(x, y + 2, Color("#A99A86") if rand else WIT[4] if y % 4 == 2 and y > 3 and x > 5 + (19 - y) / 2 and x < 22 + (19 - y) / 2 - (7 if y > 14 else 0) and (x + y) % 6 else WIT[0])
	p["blad"] = Art.Plaat.new(vel, -18, -12)
	var s: Array = []
	Vorm.ell(s, 0, 0.6, 0, 2.6, 1.7, 2.0, Palet.ROTS[2], {"ymin": 0})
	p["steen"] = Art.bak(s)
	var half: Image = vel.get_region(Rect2i(0, 0, 36, 13))
	p["blad_zes"] = Art.Plaat.new(half, -18, -7)
	p["prop"] = Teken.vel(["..kkkk..", ".kwwWwk.", "kwWwwwWk", "kwwWwWwk", "kWwwWwwk", ".kwWwwk.", "..kkkk.."], {"k": Color("#8C7B70"), "w": WIT[0], "W": WIT[2]}, -4, -4)
	var e := Image.create_empty(26, 13, false, Image.FORMAT_RGBA8)
	e.fill(Color("#A99A86"))
	e.fill_rect(Rect2i(1, 1, 24, 11), WIT[0])
	for q: Array in [[1, 0, 3], [0, 1, 1], [4, 1, 1], [0, 2, 5], [0, 3, 1], [1, 4, 4]]: e.fill_rect(Rect2i(10 + q[0], 4 + q[1], q[2], 1), OOG)
	p["strookje_e"] = Art.Plaat.new(e, -13, -6)
	var b := Image.create_empty(13, 16, false, Image.FORMAT_RGBA8)
	b.fill(Color("#A99A86"))
	b.fill_rect(Rect2i(1, 1, 11, 14), WIT[0])
	for y: int in [4, 7, 10]: b.fill_rect(Rect2i(3, y, 7 if y < 10 else 4, 1), WIT[4])
	b.fill_rect(Rect2i(5, 0, 3, 2), Palet.ROOD[2])
	p["briefje"] = Art.Plaat.new(b, -6, -8)
	var w: Array = []
	for i in 4: Vorm.cil(w, 0, i * 3, 0, 2.0, 3, Palet.PLEISTER[1] if i % 2 else Palet.PLEISTER[3])
	p["sok_breiwerk"] = Art.bak(_breiwerk())
	return p

static func _sporen() -> Art.Plaat:
	var D := Color("#4b3a4478")
	var img := Image.create_empty(74, 46, false, Image.FORMAT_RGBA8)
	for i in 5:
		var c := Vector2(8 + i * 14, 8 + i * 7)
		if i % 2 == 0:                                                     # drie tenen en een hak
			for h: float in [-0.5, 0.1, 0.7]: for j in 6: _vlek(img, c + Vector2.from_angle(h) * j * Vector2(1.3, 0.8), 1.0, 0.8, D)
			for j in 4: _vlek(img, c - Vector2(j, j * 0.5), 0.9, 0.7, D)
		else:                                                              # en een sok, met ribbels
			_vlek(img, c, 6.0, 3.0, D)
			for j in 4: img.fill_rect(Rect2i(Vector2i(c) + Vector2i(-5 + j * 3, -1), Vector2i(1, 3)), Color("#4b3a4438"))
	return Art.Plaat.new(img, -37, -23)
static func _breiwerk() -> Array:
	var v: Array = []
	for i in 26: Vorm.bx(v, -1 + roundi(sin(i * 0.3)), 0, i - 13, 4, 1 + (i % 3) / 2, 1, Color("#D9A24A") if i % 4 < 2 else Color("#5B86B8"))
	return v
