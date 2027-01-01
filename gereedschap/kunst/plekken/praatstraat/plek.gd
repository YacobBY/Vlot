# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De praatstraat van Praatum, net na een bui. Een flauw gebogen straatje met vijf huizen op een rij, elk van een ander materiaal en met een eigen kleur deur.
## Van links (dichtbij) naar rechts (ver): het pakhuis (groene deur), de kleermaker (paars), het lage huisje (rood), de bakker (blauw) en de schipper (geel).
## Achter het lage dak zie je de klokkentoren van het plein. De keien zijn nat: de huizen spiegelen erin.
## Wat het verhaal zelf laat komen: `streep` (een baan van vlak wit papier door de hele straat) en `pijpen` (een bui van pijpjes). Die beginnen als `niets`.
const M := preload("res://plekken/praatstraat/maten.gd")
const Modellen := preload("res://plekken/praatstraat/modellen.gd")
const NEVEL := Color("#D9CFE0")
const HEMEL := [Color("#8FAED4"), Color("#A3BEDC"), Color("#B9CDE2"), Color("#D0D9E4"), Color("#E6E0E0"), Color("#F6E3D0"), Color("#FDE7C2")]

func gegevens() -> Dictionary:
	return {
		"naam": "De praatstraat", "gebied": "praatum", "binnen": false, "geluid": "straat", "avond": true, "vloer_op_water": true,
		"vloer": [[20, 14], [46, 36], [50, 46], [50, 74], [72, 76], [100, 98], [82, 126], [56, 150], [28, 132], [13, 122], [9, 100], [8, 78], [12, 50], [14, 30]],
		"staan": {"speler": [62, 100, 2], "maatje": [62, 128, 1], "gast": [30, 88, 0], "midden": [34, 58, 3],
			"bij_deur1": [14, 112, 0], "bij_deur2": [11, 78, 0], "bij_deur3": [14, 58, 0], "bij_deur4": [20, 30, 0], "bij_deur5": [25, 20, 0], "onder_goot": [13, 66, 0]},
		"eigen_zit": ["bij_deur1", "bij_deur2", "bij_deur3", "bij_deur4", "bij_deur5", "onder_goot"],
		"uitgangen": [
			{"id": "plein", "naar": "praatplein", "vlak": [232, 168, 38, 36], "loop": [40, 32], "richting": "rechts"},
			{"id": "remise", "naar": "remise", "vlak": [0, 286, 40, 60], "loop": [30, 130], "richting": "links"}],
		"grapjes": [
			{"id": "deur1", "ding": "deur1", "vlak": [0, 187, 40, 68], "geluid": "knars",
				"doet": [{"schud": 1}, {"beeld": "deur1#open", "ms": 500}, {"beeld": "deur1#ogen", "ms": 900}, {"beeld": "deur1#open", "ms": 200}, {"beeld": "deur1#ogen", "ms": 500}, {"geluid": "bonk"}, {"beeld": "deur1#dicht", "ms": 100}, {"deeltjes": "stof"}]},
			{"id": "deur5", "ding": "deur5", "vlak": [220, 108, 44, 54], "geluid": "klop",
				"doet": [{"schud": 2}, {"wacht": 300}, {"beeld": "deur5#ogen", "ms": 1100}, {"geluid": "bonk"}, {"beeld": "deur5#dicht", "ms": 100}]},
			{"id": "goot", "ding": "goot", "vlak": [100, 148, 46, 66], "geluid": "bubbel",
				"doet": [{"beeld": "goot#1", "ms": 260}, {"beeld": "goot#2", "ms": 260}, {"beeld": "goot#3", "ms": 260}, {"geluid": "plop"}, {"beeld": "goot#4", "ms": 1300}, {"deeltjes": "druppel"}, {"beeld": "goot#0", "ms": 100}],
				"derde": [{"beeld": "goot#1", "ms": 320}, {"schud": 1}, {"beeld": "goot#2", "ms": 320}, {"schud": 2}, {"beeld": "goot#3", "ms": 420}, {"geluid": "plop"}, {"beeld": "goot#5", "ms": 700}, {"geluid": "kwak"}, {"deeltjes": "druppel"}, {"beeld": "goot#5", "ms": 1200}, {"beeld": "goot#0", "ms": 100}]},
			{"id": "brood", "ding": "brood", "vlak": [154, 130, 36, 36], "geluid": "piep",
				"doet": [{"beeld": "brood#1", "ms": 500}, {"beeld": "brood#2", "ms": 900}, {"beeld": "brood#1", "ms": 250}, {"geluid": "hap"}, {"beeld": "brood#3", "ms": 1100}, {"deeltjes": "kruimel"}, {"beeld": "brood#0", "ms": 100}]},
			{"id": "klos", "ding": "klos", "vlak": [58, 98, 38, 36], "geluid": "ratel",
				"doet": [{"beeld": "klos#1", "ms": 120}, {"beeld": "klos#0", "ms": 120}, {"beeld": "klos#1", "ms": 120}, {"beeld": "klos#0", "ms": 120}, {"beeld": "klos#1", "ms": 120}, {"beeld": "klos#0", "ms": 120}, {"beeld": "klos#1", "ms": 160}, {"beeld": "klos#0", "ms": 100}]},
			{"id": "kar", "ding": "kar", "vlak": [172, 210, 98, 58], "geluid": "rommel",
				"doet": [{"schud": 2}, {"beeld": "kar#1", "ms": 600}, {"beeld": "kar#2", "ms": 900}, {"beeld": "kar#3", "ms": 600}, {"beeld": "kar#2", "ms": 300}, {"beeld": "kar#1", "ms": 200}, {"geluid": "plop"}, {"beeld": "kar#0", "ms": 100}]},
			{"id": "blikjes", "ding": "blikjes", "vlak": [100, 104, 40, 36], "geluid": "brom",
				"doet": [{"beeld": "blikjes#1", "ms": 160}, {"beeld": "blikjes#2", "ms": 160}, {"beeld": "blikjes#3", "ms": 160}, {"beeld": "blikjes#0", "ms": 500}, {"beeld": "blikjes#3", "ms": 160}, {"beeld": "blikjes#2", "ms": 160}, {"beeld": "blikjes#1", "ms": 160}, {"beeld": "blikjes#0", "ms": 100}]},
			{"id": "mus", "ding": "mus", "vlak": [168, 34, 36, 36], "geluid": "tjilp",
				"doet": [{"beeld": "mus#1", "ms": 400}, {"beeld": "mus#3", "ms": 80}, {"schuif": [-20, -50], "ms": 380}, {"weg": true}, {"wacht": 900}, {"terug": true}, {"beeld": "mus#2", "ms": 300}, {"beeld": "mus#0", "ms": 100}]}],
		"verstop": [
			{"id": "onder_de_pijp", "x": 11, "z": 74, "y": 0, "achter": ""},
			{"id": "bij_kar", "x": 46, "z": 74, "y": 0, "achter": ""},
			{"id": "stoep_bakker", "x": 20, "z": 38, "y": 0, "achter": ""},
			{"id": "bij_lantaarn", "x": 58, "z": 144, "y": 0, "achter": ""},
			{"id": "op_straat", "x": 40, "z": 100, "y": 0, "achter": ""}],
	}

func bouw() -> void:
	maat(270, 360, M.O)
	lucht(HEMEL, 176, {"zon": Vector2i(250, 30), "maan": Vector2i(40, 34)})
	_wolken()
	_verte()
	# --- de straat; achter de gevels is geen grond
	grond("eigen/straat", 100)
	for x in range(_x0, 1): for z in range(_z0, _z0 + _nz): if x < M.boog(z) + 1.0 and z > -3: _mt[_i(x, z)] = -1
	na_grond(_nat)
	na_grond(_streep)
	# --- de huizen
	for wie: String in M.HUIS:
		var q: Array = M.HUIS[wie]
		zet("huis", q[2], q[0], {"los": false, "p": {"wie": wie, "nacht": avond}, "blok": [q[2] - 20, q[0], q[2] + 2, q[0] + q[1]]})
	# --- de deuren: dicht en open
	var soort := {"deur1": {"rij": Modellen.GROEN, "vorm": "dubbel"}, "deur2": {"rij": Modellen.PAARS}, "deur3": {"rij": Modellen.ROOD, "vorm": "boog"}, "deur4": {"rij": Modellen.BLAUW}, "deur5": {"rij": Modellen.GEEL}}
	for d: String in soort:
		var q: Array = M.DEUR[d]
		var p: Dictionary = soort[d].merged({"b": q[1], "h": q[2], "nacht": avond})
		ding(d, "deur", q[3], q[0], 1, {"als": d, "p": p, "ver": true})
		platen[d + "#dicht"] = platen[d + "#0"]
		platen.erase(d + "#0")
		dingen[-1].plaat = d + "#dicht"
		dingen[-1].beeld = [d + "#dicht"]
		beeldje(d + "#open", "deur", p.merged({"open": true}))
		if d in ["deur1", "deur3", "deur5"]: beeldje(d + "#ogen", "deur", p.merged({"open": true, "ogen": true}))
	# --- aan de gevels
	ding("goot", "goot", M.HUIS.laag[2], M.HUIS.laag[0], 6, {"lus": false, "schaduw": false, "blok": false, "d": 4})
	ding("drup", "drup", 8, 70, 5, {"y": 1, "ms": 300, "d": 6, "blok": false})
	ding("brood", "brood", 7, 37, 4, {"y": 8, "lus": false, "schaduw": false, "blok": false, "d": -3})
	ding("klos", "klos", 4, 88, 2, {"y": 57, "lus": false, "schaduw": false, "blok": false, "d": 14})
	zet("broodbord", 7, 38, {"y": 44, "d": 8, "los": false, "schaduw": false, "blok": false})
	zet("ankerbord", 13, 14, {"y": 47, "d": 8, "los": false, "schaduw": false, "blok": false})
	zet("klimop", 4, 48, {"y": 25, "d": -4, "los": false, "schaduw": false, "blok": false})
	_op_pixel("blikjes", Vector2i(98, 132), 4, {"dx": 84, "dy": -50})
	_op_pixel("mus", Vector2i(186, 60), 4)
	ding("haak", "haak", 9, 112, 4, {"y": 67, "ms": 420, "blok": false, "d": -6})
	ding("wimpel", "wimpel", 4, 11, 4, {"y": 48, "ver": true, "ms": 260})
	ding("rook", "rook", -14, 67, 4, {"y": 44, "ver": true, "ms": 340})
	# --- op straat
	ding("kar", "kar", 58, 62, 4, {"lus": false, "p": {"om": true}})
	zet("lantaarn", 55, 157, {"p": {"aan": avond}})
	vooraan("geranium", 262, 372)
	_straks("streep", 0, 0, {"ver": true})                          # plat op straat, onder alles wat er staat
	_straks("pijpen", 0, 0, {"d": 950})      # en regen valt overal voor
	_pijpen()
	# --- 's avonds
	lichtje(55, 157, 36, 66)
	lichtje(58, 142, 4, 118)                                             # de plas licht onder de lantaarn, tot bij de dieren
	lichtje(8, 84, 12, 48)
	lichtje(12, 38, 14, 50)
	lichtje(18, 12, 14, 40)
	lichtje(4, 62, 10, 34)
	lichtje(4, 118, 20, 44)
	if not avond: _deuren_avond(soort)

## Een ding dat er nog niet is: zijn plek staat klaar op de plaat `niets`; met zet_beeld("<id>", "<plaat>") verschijnt het.
func _straks(id_: String, x: float, z: float, op := {}) -> void:
	ding(id_, "niets", x, z, 1, op.merged({"schaduw": false, "blok": false}))
	platen["niets"] = platen["niets#0"]
	platen.erase("niets#0")
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

## Een los ding dat plat in beeld hangt, op een pixel.
func _op_pixel(id_: String, px: Vector2i, n: int, p := {}) -> void:
	for k in n: beeldje("%s#%d" % [id_, k], id_, p.merged({"beeld": k}))
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": id_ + "#0", "x": w.x, "z": w.y, "y": 0, "d": 0, "ver": true, "beeld": [id_ + "#0"], "ms": 200, "lus": false})

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([HEMEL[0].lerp(Color("#6F93C4"), 0.75), HEMEL[0].lerp(Color("#6F93C4"), 0.4), HEMEL[0]], BOVEN, {"avond": [Palet.LUCHT.avond[0].lerp(Color("#3A3F7E"), 0.7), Palet.LUCHT.avond[0].lerp(Color("#3A3F7E"), 0.35), Palet.LUCHT.avond[0]]})
	wolk(70, BOVEN - 40, 44, 5)
	wolk(206, BOVEN - 74, 34, 9)

# ------------------------------------------------------------------ ver weg

func _wolken() -> void:
	_bui()
	wolk(172, 30, 40, 8)
	wolk(214, 54, 26, 6)

## De bui van net trekt weg: een grote, zware wolk links, met een rand van licht aan de kant van de zon en strepen regen eronder.
func _bui() -> void:
	var donker := [Color("#8E9CC4"), Color("#A0ABCE"), Color("#B6BDD9"), Color("#F4E9EA")]
	if avond: donker = [Color("#54508F"), Color("#6A62A2"), Color("#8677B0"), Color("#E9B3BE")]
	var bol := [Vector3(-6, 50, 26), Vector3(22, 38, 27), Vector3(50, 34, 24), Vector3(74, 44, 19), Vector3(92, 53, 12), Vector3(36, 54, 24), Vector3(8, 62, 20), Vector3(66, 58, 15)]
	for y in range(64, 122):
		for x in range(0, 78):
			if posmod(x * 2 + y, 13) < 2 and posmod(y + x / 7 * 5, 11) < 7 and x < 76 - (y - 64) / 3: punt(x, y, donker[2], 0.42)
	for y in range(6, 74):
		for x in range(0, 112):
			var beste := -9.0
			for q: Vector3 in bol: beste = maxf(beste, 1.0 - Vector2(x - q.x, (y - q.y) * 1.12).length() / q.z)
			if beste < 0.0 or y > 68: continue
			var boven := -9.0                                                    # dezelfde wolk, een eindje naar de zon toe: waar hij ophoudt is de rand
			for q: Vector3 in bol: boven = maxf(boven, 1.0 - Vector2(x + 5 - q.x, (y - 6 - q.y) * 1.12).length() / q.z)
			var i := 0
			if boven < 0.0: i = 3 if boven < -0.14 or (x + y) % 2 else 2
			elif boven < 0.22: i = 2
			elif boven < 0.40 and y < 58: i = 1
			if y > 50 + maxi(0, x - 80) and i > 0 and x < 92: i = 0
			punt(x, y, donker[i])

func _ver(x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= b or y >= h: return
	punt(x, y, k)
	_laag[y * b + x] = VERTE

## De rest van de stad in de nevel: heuvels, daken, en de klokkentoren van het plein boven het lage dak.
func _verte() -> void:
	for x in b:
		var top := 128 - roundi(Ruis.vlek(x, 0, 50.0, 4) * 22.0)
		for y in range(top, 200): _ver(x, y, Color("#B9C0D8") if y < top + 2 else Color("#AAB4D0"))
	# daken, drie rijen dik, elke rij dichterbij en warmer
	for r in 3:
		var t := r / 2.0
		for i in range(-1, 14):
			var z := Ruis.heel(i, r, 21)
			var br := 15 + z % 9 + r * 3
			var x0 := i * (16 + r * 4) + (z >> 4) % 7 - r * 6
			var nok := 118 + r * 11 - (z >> 7) % 10
			var dak: Color = [Color("#C9988F"), Color("#9FA3C6"), Color("#B58B97"), Color("#8E9CC2")][(z >> 10) % 4].lerp(NEVEL, 0.52 - t * 0.28)
			var wand: Color = [Color("#F3E2D2"), Color("#EBD3C6"), Color("#E3DCE4")][(z >> 13) % 3].lerp(NEVEL, 0.45 - t * 0.25)
			for x in range(x0, x0 + br):
				var u := absi(x - x0 - br / 2)
				var y0 := nok + (u if z & 1 else 2 + (1 if u > br / 2 - 2 else 0))
				var voet := nok + br / 2 + 2
				for y in range(y0, 210):
					var k := dak if y < voet and (z & 1 == 0 or y < y0 + 3) else wand
					if k == dak and x > x0 + br / 2: k = k.lightened(0.10)
					if k == wand and y > voet + 3 and (x - x0) % 6 in [2, 3] and (y - voet) % 9 in [4, 5, 6]: k = Palet.LICHT_D if avond and z % 3 else wand.darkened(0.22)
					_ver(x, y, k)
			if z % 3 == 0:
				for y in range(nok - 6, nok + 4): for x in range(x0 + br / 2 + 3, x0 + br / 2 + 7): _ver(x, y, Color("#B98A86").lerp(NEVEL, 0.5 - t * 0.28))
	_toren(124)

func _toren(cx: int) -> void:
	var licht := Color("#F2DFCB")
	var donker := Color("#C9B5BE")
	for y in range(44, 190):
		var half := 12 if y > 84 else 13
		for x in range(-half, half + 1):
			var k := licht if x > -3 else donker
			if y in [84, 85, 116, 117]: k = k.lightened(0.25) if y % 2 == 0 else k.darkened(0.10)
			elif (y / 4 + x / 5) % 5 == 0 and y % 4 == 0: k = k.darkened(0.05)
			_ver(cx + x, y, k)
	# de wijzerplaat
	for y in range(-10, 11):
		for x in range(-10, 11):
			var d := Vector2(x, y).length()
			if d > 9.6: continue
			var k: Color = Palet.LICHT if avond else Color("#FFF8E8")
			if d > 8.2: k = Color("#8F86A8")
			elif d > 6.4 and (absi(x) < 1 or absi(y) < 1): k = Color("#8F86A8")
			elif (x == 0 and y <= 0 and y > -6) or (y == 0 and x >= 0 and x < 5): k = Color("#5F5878")
			_ver(cx + x, 64 + y, k)
	# het dak: een spits met een bol erop
	for y in range(8, 46):
		var half := 15 if y > 41 else (y - 8) * 15 / 36
		for x in range(-half, half + 1): _ver(cx + x, y, (Color("#8C93BE") if y % 5 else Color("#7E85B2")) if x > -half / 3 else Color("#747BA9"))
	for y in range(3, 9): for x in range(-1, 2): _ver(cx + x, y, Color("#F0D08C"))
	for y in range(96, 108): for x in [-4, -3, 3, 4]: _ver(cx + x, y, Palet.LICHT_D if avond else Color("#9A90B0"))

# ------------------------------------------------------------------ nat

## Hoe diep je op deze plek in een plas staat: 1 midden in, 0 aan de rand, onder nul = droog.
func _plas(x: float, z: float) -> float:
	var u := x - M.boog(z)
	var diepst := -9.0
	for q: Array in M.PLASSEN:
		var d := 1.0 - Vector2((u - q[0]) / q[2], (z - q[1]) / q[3]).length() + (Ruis.wolk(x + 40.0, z, 5.0, 31) - 0.5) * 0.7
		diepst = maxf(diepst, d)
	return diepst

## De keien zijn nat: er ligt een zachte weerschijn van de gevels op, zonder scherpe lijnen. Alleen in de plassen zie je de huizen echt op hun kop.
func _nat() -> void:
	var spiegel := PackedInt32Array()
	spiegel.resize(b * h)
	spiegel.fill(-1)
	var lijst := _spullen.filter(func(q): return q[0] == "huis")
	lijst.sort_custom(func(p, q): return p[1] + p[2] < q[1] + q[2])
	for s in lijst:
		var w: Array = []
		for q in _model(s[0], s[3].get("p", {})): if q["y"] >= 0: w.append({"x": q["x"], "y": -q["y"], "z": q["z"], "k": q["k"]})
		var pl := Art.bak(w, false)
		var bij := pixel(s[1], s[2], -1.0) + Vector2i(pl.dx, pl.dy)
		for y in range(maxi(0, -bij.y), mini(pl.img.get_height(), h - bij.y)):
			for x in range(maxi(0, -bij.x), mini(pl.img.get_width(), b - bij.x)):
				var c := pl.img.get_pixel(x, y)
				if c.a > 0.5: spiegel[(bij.y + y) * b + bij.x + x] = Art.rgb(c)
	# de weerschijn: het gemiddelde van een breed, hoog vakje
	var zacht := {}
	for y in range(0, h, 2):
		for x in range(0, b, 2):
			var som := Vector3.ZERO
			var n := 0
			for dy in range(-16, 17, 8):
				for dx in range(-12, 13, 4):
					var qx := x + dx
					var qy := y + dy
					if qx < 0 or qy < 0 or qx >= b or qy >= h or spiegel[qy * b + qx] < 0: continue
					var c := spiegel[qy * b + qx]
					som += Vector3(c >> 16 & 255, c >> 8 & 255, c & 255)
					n += 1
			if n > 4: zacht[Vector2i(x >> 1, y >> 1)] = [Art.rgb(Color(som.x / n / 255.0, som.y / n / 255.0, som.z / n / 255.0)), minf(1.0, n / 35.0)]
	var hemel := Art.rgb(Color("#DCE4EE") if not avond else Color("#D9B6C4"))
	for y in range(0, h):
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND: continue
			var v := voxel(x, y)
			var u := v.x - M.boog(v.y)
			if u < M.STOEP or u > M.OVERSTOEP - 1.6: continue
			var plas := _plas(v.x, v.y) if u > M.STOEP + 1.6 else -9.0
			if plas > 0.0:
				var golf: int = [0, 0, 1, 1, 0, -1][y / 2 % 6]
				var k := spiegel[y * b + clampi(x + golf, 0, b - 1)]
				_kl[i] = _meng(_kl[i], hemel, 0.80)
				if k >= 0: _kl[i] = _meng(_kl[i], Art._donker(k, Vector3(0.92, 0.95, 1.0)), 0.42 if y % 5 else 0.18)
				if plas < 0.10: _kl[i] = Art._licht(_kl[i], 0.30)                    # het randje water vangt licht
				elif (x + y * 5) % 31 < 4 and Ruis.punt(x / 9, y, 4) < 0.22: _kl[i] = Art._licht(_kl[i], 0.55)
			elif plas > -0.22: _kl[i] = Art._donker(_kl[i], Vector3(0.88, 0.87, 0.93))      # eromheen zijn de stenen donker van het water
			else:
				var q = zacht.get(Vector2i(x >> 1, y >> 1))
				if q != null: _kl[i] = _meng(_kl[i], q[0], 0.13 * q[1])

# ------------------------------------------------------------------ wat het verhaal laat komen

## Een baan van vlak wit door de hele straat, met een gescheurde papierrand. Hij ligt plat op de grond: wat op straat staat, staat er gewoon overheen.
func _streep() -> void:
	if avond: return
	var vol := preload("res://texturen/water.gd")._bezet(self)
	var bij := {}
	for y in h:
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND or vol[i]: continue
			var v := voxel(x, y)
			var u := absf(v.x - M.boog(v.y) - M.BAAN)
			var rafel := (Ruis.vlek(v.y * 1.0, 3.0 if v.x - M.boog(v.y) > M.BAAN else 40.0, 5.0, 12) - 0.5) * 3.4 + (Ruis.vlek(v.y, 9.0, 1.7, 15) - 0.5) * 1.5
			var d := u - M.BAAN_BREED / 2.0 - rafel
			if d > 1.5: continue
			var k := Color("#FFFEFA")
			if d > 0.2: k = Color("#D8CEC6") if d > 1.0 else Color("#F0E8DE")
			elif d > -0.5 and v.x - M.boog(v.y) < M.BAAN: k = Color("#E3DBDD")           # de rand van het papier geeft een smalle schaduw in het gat
			bij[Vector2i(x, y)] = k
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for q: Vector2i in bij: img.set_pixelv(q, bij[q])
	var r := img.get_used_rect()
	platen["streep"] = Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)

## Het regent pijpenstelen: een hoge plaat vol lange stenen pijpen, schuin als regen. De plaat herhaalt zich om de (-SCHUIN, PERIODE); elk beeldje is dezelfde plaat, een kwart
## daarvan verder. `pijpen#0` tot `#3` om de beurt (90 ms) is een bui zonder naad.
const PERIODE := 132
const SCHUIN := 48
func _pijpen() -> void:
	if avond: return
	var img := Image.create_empty(b + SCHUIN, h + PERIODE, false, Image.FORMAT_RGBA8)
	var pijp: Array = []
	for q: Array in [[-0.50, false], [0.32, false], [PI + 0.50, true], [PI - 0.30, true], [-0.85, false], [PI + 0.85, true], [0.75, false], [-0.10, false]]: pijp.append(Modellen.pijpje(q[0], q[1]))
	var lijst: Array = []
	for i in 30:
		var x := (i % 10) * 47 + (i / 10) * 16 + Ruis.heel(i, 1, 8) % 15 - 30
		var y := (i / 10) * (PERIODE / 3) + Ruis.heel(i, 2, 8) % 26
		for n in range(-1, 5): lijst.append([Vector2i(x - n * SCHUIN, y + n * PERIODE), pijp[Ruis.heel(i, 3, 8) % pijp.size()]])
	for q: Array in lijst: img.blend_rect(q[1], Rect2i(0, 0, 44, 44), q[0])
	platen["pijpen"] = Art.Plaat.new(img, -o.x, -o.y - PERIODE)
	for k in 4: verschoven("pijpen#%d" % k, "pijpen", Vector2i(-k * SCHUIN / 4, k * PERIODE / 4))

## 's Avonds brandt er licht achter de ruiten van de deuren: die krijgen een eigen avondplaat.
func _deuren_avond(soort: Dictionary) -> void:
	for d in dingen:
		if not soort.has(d.id): continue
		var q: Array = M.DEUR[d.id]
		for open: bool in [false, true]:
			var naam: String = d.id + ("#open" if open else "#dicht")
			platen[naam + "@avond"] = uitsnede(_plaat("deur", soort[d.id].merged({"b": q[1], "h": q[2], "nacht": true, "open": open})), pixel(d.x, d.z, d.y))
		d["avond"] = d.id + "#dicht@avond"
