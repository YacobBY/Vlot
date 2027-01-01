# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het weerkamertje boven in het havenkantoor: ramen rondom, met uitzicht op de zee, de havenhoofden en de daken van de stad. In het midden de windwijzer, met een stang naar de vaan op het dak.
## In de hoek is een smal schot, recht van voren: daar hangt het glas (de barometer). Onder de ramen staat een rij dikke weerboeken, een voor elk jaar. Eentje ontbreekt: dat ligt op het bureau.
##   texturen.gd  wand en vloer      modellen.gd  al het andere
## Standen (zet_beeld): `glas` "glas#mooi", "glas#wissel" of "glas#storm"; `lamp` "lamp#aan" of "lamp#uit". `boekdicht` en `boekopen` liggen op dezelfde plek: `boekopen` begint als `niets` ("boekopen#0").
## `windwijzer` zwaait zachtjes; stil in een richting: "windwijzer_zee", "windwijzer_land", "windwijzer_stad", "windwijzer_rivier". `regenraam` weg = droog weer.
const Weer := preload("res://plekken/gracht/weer.gd")
const Ver := preload("res://plekken/pontkade/ver.gd")
const Mod := preload("res://plekken/weerkamer/modellen.gd")
const Meeuw := preload("res://plekken/gracht/meeuw.gd")

const O := Vector2i(135, 150)
const HOEK := 9                     ## zo diep snijdt het schot de hoek af, in voxels
const RAMEN := [13, 40]             ## waar de ramen beginnen, langs elke wand
const RB := 24
const RY := 13
const RH := 62
const WIJZER := Vector2(55, 33)
const TAFEL := Vector2(17, 50)
const BUREAU := 10
const BOEK := Vector2(25, 1)

func gegevens() -> Dictionary:
	return {
		"naam": "Het weerkamertje", "gebied": "monding", "binnen": true, "geluid": "regen", "avond": true,
		"vloer": [[14, 22], [30, 18], [48, 20], [70, 20], [84, 30], [86, 52], [108, 62], [112, 84], [84, 112], [58, 100], [48, 76], [46, 48], [14, 46]],
		# het maatje is Enzo: hij hangt aan de leuning van het trapgat (zijn poten zitten 56 pixels boven zijn voetpunt); `naast` is voor iemand die loopt
		"staan": {"speler": [95, 76, 2], "maatje": [104, 49, 0], "naast": [70, 94, 0], "gast": [62, 69, 3], "boek": [36, 22, 2], "kaart": [52, 64, 2], "raam": [16, 30, 2], "trap": [82, 44, 2]},
		"eigen_zit": ["maatje", "naast", "boek", "kaart", "raam", "trap"],
		"uitgangen": [{"id": "marktplein", "naar": "marktplein", "vlak": [214, 262, 56, 60], "loop": [84, 46], "richting": "rechts"}],
		"grapjes": [
			{"id": "glas", "ding": "glas", "geluid": "tik", "doet": [{"schud": 1}, {"beeld": "glas#storm", "ms": 600}, {"beeld": "glas#mooi", "ms": 600}, {"beeld": "glas#storm", "ms": 300}, {"beeld": "glas#mooi", "ms": 300}, {"beeld": "glas#wissel", "ms": 100}]},
			{"id": "windwijzer", "ding": "windwijzer", "vlak": [152, 188, 62, 64], "geluid": "zwiep", "doet": [{"beeld": "windwijzer_zee", "ms": 130}, {"beeld": "windwijzer_stad", "ms": 130}, {"beeld": "windwijzer_land", "ms": 150}, {"beeld": "windwijzer_rivier", "ms": 190}, {"beeld": "windwijzer_zee", "ms": 260}, {"beeld": "windwijzer#1", "ms": 300}, {"beeld": "windwijzer#0", "ms": 100}]},
			{"id": "ballon", "ding": "weerballon", "geluid": "plop", "doet": [{"schuif": [6, 10], "ms": 300}, {"schuif": [-8, -16], "ms": 420}, {"terug": true}]},
			{"id": "boeken", "ding": "boekje", "vlak": [44, 132, 44, 44], "geluid": "schuif", "doet": [{"beeld": "boekje#1", "ms": 260}, {"beeld": "boekje#2", "ms": 700}, {"deeltjes": "stof"}, {"beeld": "boekje#1", "ms": 260}, {"beeld": "boekje#0", "ms": 100}],
				"derde": [{"beeld": "boekje#1", "ms": 400}, {"geluid": "piep"}, {"beeld": "boekje#3", "ms": 900}, {"beeld": "boekje#4", "ms": 160}, {"beeld": "boekje#3", "ms": 800}, {"beeld": "boekje#1", "ms": 260}, {"beeld": "boekje#0", "ms": 100}]},
			{"id": "raam", "ding": "raamgast", "vlak": [216, 96, 44, 44], "geluid": "krijs", "doet": [{"beeld": "raamgast#1", "ms": 700}, {"beeld": "raamgast#2", "ms": 600}, {"beeld": "raamgast#3", "ms": 500}, {"beeld": "raamgast#1", "ms": 700}, {"beeld": "raamgast#0", "ms": 100}]},
			{"id": "barograaf", "ding": "barograaf", "vlak": [200, 146, 52, 38], "geluid": "tik", "doet": [{"schud": 1}, {"deeltjes": "ster"}]}],
		"verstop": [
			{"id": "onder_kaart", "x": 46, "z": 74, "y": 0, "achter": ""},
			{"id": "bij_wijzer", "x": 64, "z": 42, "y": 0, "achter": ""},
			{"id": "bij_boeken", "x": 14, "z": 40, "y": 0, "achter": ""},
			{"id": "bij_trap", "x": 84, "z": 56, "y": 0, "achter": ""},
			{"id": "voor", "x": 92, "z": 98, "y": 0, "achter": ""}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN, O + Vector2i(0, BOVEN))
	for y in BOVEN:
		for x in b:
			var u := absf(x - 135.0)                                          # het dak loopt naar een punt: planken die naar het midden toe smaller worden
			var t := (BOVEN - y) / float(BOVEN)
			var baan := int((x - 135.0) / (11.0 - t * 6.0) + 100.0)
			var k: Color = [Color("#D8CDBE"), Color("#CFC3B5"), Color("#DDD3C5")][baan % 3]
			if fposmod((x - 135.0) / (11.0 - t * 6.0) + 100.0, 1.0) < 0.10: k = Color("#AFA39C")
			if y > BOVEN - 7: k = Palet.WITHOUT[1] if y > BOVEN - 3 else Color("#B3A79F")
			if y % 52 < 9: k = Mod.MAHONIE[2] if y % 52 > 1 else Mod.MAHONIE[1]
			k = k.darkened(0.10 + 0.10 * t + 0.0006 * u)
			punt(x, y, k)
	var p := pixel(WIJZER.x, WIJZER.y)
	for y in BOVEN: for d: Array in [[-1, Mod.KOPER[4]], [0, Mod.KOPER[2]], [1, Mod.KOPER[1]]]: punt(p.x + d[0], y, d[1])

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	_uitzicht()
	kamer("eigen/wand", "eigen/vloer", {"plint": Mod.MAHONIE[2], "lambri": "eigen/rand", "lambrihoog": RY - 1})
	for kant: String in ["x", "z"]:
		for a: int in RAMEN: gat(kant, a, RY, RB, RH, {"ruit": [2, 3], "lijst": Palet.WITHOUT[0], "dik": 1.5})
	# het trapgat
	for i in 6: verhoog(vak(86.5 + i * 4, 33.5, 90.5 + i * 4 + (20 if i == 5 else 0), 50.5), -6 - i * 7, 0, {"top": "eigen/trede", "zij": "eigen/trede"})
	na_grond(_schot)
	if not n: na_grond(_zon_op_de_vloer)
	# --- onder de ramen
	zet("boekenrij", 0, BUREAU, {"los": false})
	zet("bureau", BUREAU, 0, {"los": false})
	for k: int in [1, 2, 3, 4]: beeldje("boekje#%d" % k, "boekje_", {"beeld": k})
	platen["boekje#0"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	_los("boekje", 0, BUREAU, ["boekje#0"], {"ver": true})
	zet("plant_", 5, 61, {"y": 9, "d": 20, "los": false, "schaduw": false, "blok": false})
	zet("regenmeter", BUREAU + 47, 10, {"y": 13, "d": 20, "los": false, "schaduw": false, "blok": false})
	# --- op het bureau
	ding("barograaf", "barograaf", BUREAU + 33, 2, 4, {"y": 13, "d": 30, "ms": 900, "schaduw": false, "blok": false})
	ding("boekdicht", "boekdicht", BOEK.x, BOEK.y, 1, {"y": 13, "d": 30, "schaduw": false, "blok": false})
	beeldje("boekopen#0", "boekopen")
	_los("boekopen", BOEK.x, BOEK.y, ["niets"], {"y": 13, "d": 31})
	for stand: String in ["aan", "uit"]: beeldje("lamp#" + stand, "lamp_", {"stand": stand, "gloed": not n})
	_los("lamp", BUREAU + 7, 6, ["lamp#aan"], {"y": 13, "d": 60})
	# --- in de hoek het glas
	for stand: String in ["mooi", "wissel", "storm"]: beeldje("glas#" + stand, "glas", {"stand": stand})
	var g := voxel(135, 108)
	_los("glas", g.x, g.y, ["glas#wissel"], {"ver": true})
	# --- in de kamer
	zet("kaartentafel", TAFEL.x, TAFEL.y)
	ding("kaart", "kaart", TAFEL.x + 2, TAFEL.y + 2, 1, {"y": 14, "d": 40, "blok": false})
	ding("windwijzer", "windwijzer", WIJZER.x, WIJZER.y, 4, {"ms": 620})
	_schaduw_en_blok("zuil", WIJZER.x, WIJZER.y, {}, {})
	for q: Array in [["zee", 250.0], ["land", 70.0], ["stad", 180.0], ["rivier", 0.0]]: beeldje("windwijzer_" + q[0], "windwijzer", {"hoek": q[1]})
	zet("hek_", 86, 33, {"blok": [86, 33, 112, 52], "schaduw": false})
	var w := voxel(33, 40)
	ding("weerballon", "weerballon", w.x, w.y, 1, {"deint": 2, "ms": 420, "ver": true, "spiegel": false})
	# --- op en achter het glas: pas te maken als de ramen er zijn (maak_af)
	_los("raamgast", 0, 0, ["raamgast#0"], {"ver": true})
	_los("vuurlicht", 0, 0, ["vuurlicht#1", "vuurlicht#2", "vuurlicht#3", "vuurlicht#0", "vuurlicht#0"], {"ver": true, "ms": 460})
	_los("regenraam", 0, 0, ["regenraam#0", "regenraam#1", "regenraam#2", "regenraam#3"], {"ver": true, "ms": 170})
	platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	# --- 's avonds
	tint = Vector3(0.33, 0.37, 0.60)
	lichtje(BUREAU + 9, 8, 18, 76)
	lichtje(42, 32, 0, 96)
	lichtje(WIJZER.x, WIJZER.y, 16, 44)

func _los(id_: String, x: float, z: float, beelden: Array, op := {}) -> void:
	dingen.append({"id": id_, "plaat": beelden[0], "x": x, "z": z, "y": op.get("y", 0), "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": beelden, "ms": op.get("ms", 0), "lus": beelden.size() > 1})

# ------------------------------------------------------------------ buiten

func _verf(x: int, y: int, k: Color, t := 1.0) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	punt(x, y, k, t)
	_laag[y * b + x] = VERTE

## Van boven naar beneden: de lucht met een bui op komst, de zee met de havenhoofden, en vlak onder de ramen de daken van de stad.
func _uitzicht() -> void:
	lucht(Weer.DAG, Ver.EINDER + 2, {"avond": Weer.AVOND})
	for q: Array in [[40, 112, 82, 4, 2], [214, 108, 76, 9, 2], [92, 96, 66, 14, 2], [252, 92, 80, 6, 1], [176, 84, 84, 21, 1], [20, 76, 96, 8, 0], [224, 58, 112, 12, 0], [88, 44, 88, 17, 0]]: Weer.wolk(self, q[0], q[1], q[2], q[3], q[4])
	for q: Array in [[190, 262], [214, 276]]: Ver.bui(self, q[0], q[1], 58, Color("#8299B4") if not avond else Color("#4B4880"))
	var ramen: Array = []
	_plak(Ver.overkant(ramen), -50, Ver.EINDER - 64, VERTE)
	for y in range(Ver.EINDER + 1, 230): for x in b: _verf(x, y, Ver.zee(x, y))
	# de havenhoofden
	for q: Array in [[Vector2(-4, 160), Vector2(74, 142), 0], [Vector2(280, 158), Vector2(196, 140), 1]]:
		var van: Vector2 = q[0]
		for i in 90:
			var p := van.lerp(q[1], i / 89.0)
			for dy in 5: _verf(roundi(p.x), roundi(p.y) + dy, [Palet.STEEN[0], Palet.STEEN[1], Palet.STEEN[3], Palet.STEEN[4], Color("#55808F")][dy])
		for dy in 9: for dx in 3: _verf(int(q[1].x) - 1 + dx, int(q[1].y) - dy, ([Color("#C8504A"), Palet.WITHOUT[0]] if q[2] == 0 else [Color("#4F8375"), Palet.WITHOUT[0]])[dy / 3 % 2])
	if avond:                                                              # lichtjes aan de overkant, met hun streepjes op het water, en de lamp van de vuurtoren
		for i in ramen.size():
			var q: Vector2i = ramen[i]
			_verf(q.x - 50, Ver.EINDER + q.y, Palet.LICHT)
			for y in range(3, 22, 2): if Ruis.punt(q.x, y, 5) < 0.7 - y * 0.02: _verf(q.x - 50 + y % 3 - 1, Ver.EINDER + y, Palet.LICHT_D)
		for y in range(-2, 3): for x in range(-1, 2): _verf(Ver.TOREN.x - 50 + x, Ver.TOREN.y - 30 + y, Palet.LICHT)
	# scheepjes met een zeil
	for q: Array in [[24, 138, 6, 0], [92, 133, 4, 1], [168, 136, 5, 1], [232, 133, 4, 0], [56, 156, 8, 1], [190, 160, 8, 0]]:
		for y in int(q[2]) * 2: for x in range(0, (int(q[2]) * 2 - y) / 2 + 1): _verf(q[0] + x, q[1] - 2 - int(q[2]) * 2 + y * 1 + y * 0, Palet.WITHOUT[0] if q[3] == 0 else Color("#B5705F"))
		for y in int(q[2]) * 2: for x in range(0, y / 2): _verf(q[0] + x, q[1] - 2 - int(q[2]) * 2 + y, Palet.WITHOUT[0] if q[3] == 0 else Color("#B5705F"))
		for x in range(-int(q[2]) / 2, int(q[2])): for y in 2: _verf(q[0] + x, q[1] - 1 + y, Color("#4B5A7C") if y else Palet.WITHOUT[1])
	verte("huizen/daken", 236, 62, {"zaad": 5, "schuif": 24, "nevel": 0.12, "nevelkleur": Color("#DED9CC")})

# ------------------------------------------------------------------ het schot, en het licht

## Het schot dat de hoek afsnijdt: recht van voren, van de vloer tot het plafond, met een lijst.
func _schot() -> void:
	var x0 := O.x - HOEK * 2
	var x1 := O.x + HOEK * 2
	var voet := O.y + HOEK
	for y in range(0, voet):
		for x in range(x0, x1):
			var k: Color = Color("#E6DCCB") if (x - x0) % 9 else Color("#C2B7AE")
			if (x - x0) % 9 == 1: k = Color("#F2EADB")
			if x - x0 < 4 or x1 - x < 5: k = Palet.WITHOUT[0] if x - x0 in [1, 2] or x1 - x in [2, 3] else Palet.WITHOUT[2]
			if y > voet - 26: k = Color("#5F7C8E") if (x + y) % 2 else Color("#56717F")
			if y in [voet - 27, voet - 26]: k = Palet.WITHOUT[0] if y == voet - 27 else Palet.WITHOUT[2]
			if y > voet - 6: k = Mod.MAHONIE[2] if y > voet - 5 else Mod.MAHONIE[1]
			if y < 44: k = k.darkened(0.05 if y >= 26 else (0.10 if y >= 10 else 0.15))
			punt(x, y, k)
			_laag[y * b + x] = MUUR
	for x in range(x0 - 2, x1 + 2): for y in range(voet, voet + 4): if _laag[y * b + x] == GROND: punt(x, y, Color("#6E6A80"), 0.30)

## De zon schijnt door de rechterramen op de tegels: het raam ligt er nog een keer, schuin en lang.
func _zon_op_de_vloer() -> void:
	for y in range(O.y, 352):
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND or _hg[_cel[i]] != 0: continue
			var v := voxel(x, y)
			var hoog := v.y / 1.30
			var langs := v.x + 0.06 * hoog
			if hoog < RY + 2 or hoog > RY + RH: continue
			for a: int in RAMEN:
				var u := langs - a
				if u < 0.0 or u > RB or absf(u - RB / 2.0) < 0.8: continue
				var r := fposmod((hoog - RY) / RH * 3.0, 1.0)
				if r < 0.05: continue
				punt(x, y, Color("#FFE8B4"), 0.46 if (x + y) % 2 or v.y < 70.0 else 0.30)

# ------------------------------------------------------------------ op en achter het glas

func _glas(x: int, y: int) -> bool: return x >= 0 and y >= 0 and x < b and y < h and _laag[y * b + x] in [LUCHT, VERTE]

func maak_af() -> Image:
	var uit := super()
	for k in 4: platen["regenraam#%d" % k] = _regen(k)
	platen["raamgast#0"] = platen["niets"]
	for k in 4: platen["vuurlicht#%d" % k] = _straal(k) if avond and k > 0 else platen["niets"]                # overdag is er niets te zien
	for k in range(1, 4):
		var pl: Art.Plaat = Meeuw.new().plaat(["rust", "kijk", "roept"][k - 1], 3)
		var img: Image = pl.img.duplicate()
		var p := Vector2i(238, 134)
		for y in img.get_height(): for x in img.get_width():
			if not _glas(p.x + pl.dx + x, p.y + pl.dy + y): img.set_pixel(x, y, Color(0, 0, 0, 0))
		platen["raamgast#%d" % k] = Art.Plaat.new(img, pl.dx + p.x - O.x, pl.dy + p.y - O.y)
	return uit

## Binnen schijnt de lamp, maar niet op de zee buiten.
func _maak_avond() -> void:
	var binnen := lichtjes
	for y in h:
		for x in b:
			var i := y * b + x
			if _laag[i] == LUCHT: continue
			lichtjes = [] if _laag[i] == VERTE else binnen
			_kl[i] = _avondkleur(_kl[i], x, y)
	lichtjes = binnen

## De straal van de vuurtoren, alleen waar glas is: 1 naar links, 2 naar je toe, 3 naar rechts.
func _straal(k: int) -> Art.Plaat:
	var m := Vector2(Ver.TOREN.x - 50, Ver.TOREN.y - 30)
	var img := Image.create_empty(b, 150, false, Image.FORMAT_RGBA8)
	for y in 150:
		for x in b:
			if not _glas(x, y): continue
			var d := Vector2(x, y) - m
			var a := 0.0
			if k == 2: a = 0.66 if d.length() < 7.0 else (0.36 if d.length() < 13.0 else (0.16 if d.length() < 20.0 else 0.0))
			elif signf(d.x) == (-1.0 if k == 1 else 1.0) and absf(d.y + absf(d.x) * 0.05) < 2.0 + absf(d.x) * 0.16: a = maxf(0.0, 0.56 - absf(d.x) * 0.0028) * (1.0 if absf(d.y + absf(d.x) * 0.05) < 1.0 + absf(d.x) * 0.08 else 0.55)
			if a > 0.02: img.set_pixel(x, y, Color(Palet.GEEL[1], snappedf(a, 0.09)))
	return Art.Plaat.new(img, -O.x, -O.y)

## De lamp geeft zelf licht, en in de avond draait de vuurtoren.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		if d.id == "lamp":
			for stand: String in ["aan", "uit"]: platen["lamp#%s@avond" % stand] = avond_.nachtplaat(avond_.platen["lamp#" + stand], avond_.pixel(d.x, d.z, d.y))
			d["avond"] = "lamp#aan@avond"
		elif d.id == "vuurlicht":
			for k in 4: platen["vuurlicht#%d@avond" % k] = avond_.platen["vuurlicht#%d" % k]
			d["avond"] = "vuurlicht#1@avond"

## Regen op het glas: druppels die blijven hangen, en straaltjes die in vier beeldjes een stukje zakken.
func _regen(k: int) -> Art.Plaat:
	var img := Image.create_empty(b, 230, false, Image.FORMAT_RGBA8)
	var zet_ := func(x: int, y: int, c: Color) -> void: if y < 230 and _glas(x, y): img.set_pixel(x, y, c)
	for cy in 46:
		for cx in 45:
			var r := Ruis.heel(cx, cy, 11)
			if r % 100 > 17: continue
			var x := cx * 6 + (r >> 8) % 5
			var y := cy * 5 + (r >> 12) % 4
			zet_.call(x, y, Color("#F4FBFB", 0.85))
			zet_.call(x, y + 1, Color("#8FAFC2", 0.75))
			if r % 3 == 0: zet_.call(x + 1, y + 1, Color("#F4FBFB", 0.55))
	for c in 64:
		var x := 4 + Ruis.heel(c, 1, 21) % (b - 8)
		var y0 := Ruis.heel(c, 2, 21) % 36
		for n in 7:
			if Ruis.punt(c, n, 22) < 0.45: continue
			var kop := n * 36 + y0 + k * 9 - 36
			for j in 9:
				if j > 2 and (j + n) % 3 == 0: continue
				zet_.call(x + int(sin((kop - j) * 0.35) * 1.2), kop - j, Color("#F8FDFD", 0.90) if j == 0 else (Color("#A7C3D2", 0.70) if j < 3 else Color("#E6F2F5", 0.38)))
			zet_.call(x + 1 + int(sin(kop * 0.35) * 1.2), kop, Color("#8FAFC2", 0.75))
	return Art.Plaat.new(img, -O.x, -O.y)
