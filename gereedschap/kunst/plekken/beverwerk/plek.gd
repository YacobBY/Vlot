# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De werkplaats van Bever, de uitvinder van Praatum: een zolderhoek onder een schuin dak. Links een rek met drie lichte, lege vakken (daar passen straks onderdelen in),
## achterin een groot tandrad dat een lopende band vol houten eendjes trekt, koperen buizen naar een toeter, en een raam over de daken. Alles is van hout met tandafdrukken.
## Midden vooraan staat met krijt op de vloer waar de machine komt.
## Het schuine dak (`_dak`) komt uit plekken/zolder/plek.gd van Leesspel (zelfde licentie), met andere maten en kleuren.
const T := preload("res://plekken/beverwerk/texturen.gd")
const Mo := preload("res://plekken/beverwerk/modellen.gd")
const NUL := Vector2i(112, 146)
const HK := 67.0                 ## zo hoog is de linker wand (voxels); daarboven begint het dak
const TAN := 1.75                ## het dak stijgt zoveel voxels per voxel naar rechts
const SPAR := 5.0
const SPAR_OM := 26.0
const RAAM := [54.0, 22.0, 20.0, 24.0]      ## het raam in de rechter wand: x, y, breed, hoog
const VAK := [52.0, 40.0, 84.0, 72.0]       ## het krijtvak voor de machine: x0, z0, x1, z1

func gegevens() -> Dictionary:
	return {
		"naam": "De werkplaats van Bever", "gebied": "praatum", "binnen": true, "geluid": "werkplaats", "avond": true, "grond": "hout",
		"vloer": [[16, 40], [30, 34], [62, 32], [84, 32], [86, 42], [112, 46], [114, 62], [86, 96], [70, 100], [70, 86], [46, 86], [34, 78], [16, 64]],
		"staan": {"speler": [80, 84, 1], "maatje": [44, 66, 0], "bever": [100, 54, 3], "gast": [40, 42, 0], "machine": [68, 56, 0]},
		"uitgangen": [{"id": "ladder", "naar": "praatstraat", "vlak": [0, 262, 60, 66], "loop": [64, 84], "richting": "links"}],
		"grapjes": [
			{"id": "toeter", "ding": "toeter", "geluid": "toeter",
				"doet": [{"beeld": "toeter#1", "ms": 500}, {"beeld": "toeter#0", "ms": 160}, {"beeld": "toeter#1", "ms": 800}, {"deeltjes": "noot"}, {"beeld": "toeter#0", "ms": 100}],
				"derde": [{"schud": 2}, {"wacht": 400}, {"geluid": "plop"}, {"beeld": "toeter#2", "ms": 900}, {"beeld": "toeter#3", "ms": 150}, {"beeld": "toeter#2", "ms": 500}, {"geluid": "kwak"}, {"beeld": "toeter#2", "ms": 900}, {"beeld": "toeter#0", "ms": 100}]},
			{"id": "hendel", "ding": "hendel", "vlak": [126, 170, 36, 62], "geluid": "klik",
				"doet": [{"beeld": "hendel#neer", "ms": 900}, {"geluid": "ratel"}, {"schud": 1}, {"beeld": "hendel#op", "ms": 100}]},
			{"id": "slinger", "ding": "slinger", "vlak": [84, 160, 38, 42], "geluid": "ratel",
				"doet": [{"beeld": "slinger#1", "ms": 130}, {"beeld": "slinger#2", "ms": 130}, {"beeld": "slinger#0", "ms": 130}, {"beeld": "slinger#1", "ms": 130}, {"beeld": "slinger#2", "ms": 130}, {"beeld": "slinger#0", "ms": 100}]},
			{"id": "bak", "ding": "bak", "geluid": "kwak",
				"doet": [{"schud": 1}, {"beeld": "bak#1", "ms": 700}, {"beeld": "bak#3", "ms": 160}, {"beeld": "bak#1", "ms": 400}, {"geluid": "kwak"}, {"beeld": "bak#2", "ms": 600}, {"beeld": "bak#1", "ms": 300}, {"beeld": "bak#2", "ms": 400}, {"beeld": "bak#1", "ms": 500}, {"beeld": "bak#0", "ms": 100}]},
			{"id": "lamp", "ding": "lamp", "vlak": [92, 46, 40, 40], "geluid": "klik",
				"doet": [{"beeld": "lamp#aan", "ms": 1600}, {"geluid": "klik"}, {"beeld": "lamp#uit", "ms": 100}]},
			{"id": "opwindvogel", "ding": "opwindvogel", "vlak": [50, 78, 38, 40], "geluid": "ratel",
				"doet": [{"beeld": "opwindvogel#1", "ms": 120}, {"beeld": "opwindvogel#2", "ms": 120}, {"beeld": "opwindvogel#1", "ms": 120}, {"beeld": "opwindvogel#2", "ms": 120}, {"beeld": "opwindvogel#1", "ms": 120}, {"beeld": "opwindvogel#2", "ms": 160}, {"geluid": "tjilp"}, {"beeld": "opwindvogel#3", "ms": 1100}, {"beeld": "opwindvogel#0", "ms": 100}]}],
		"verstop": [
			{"id": "onder_de_band", "x": 40, "z": 34, "y": 0, "achter": ""},
			{"id": "bij_de_bak", "x": 84, "z": 34, "y": 0, "achter": ""},
			{"id": "in_het_krijtvak", "x": 68, "z": 56, "y": 0, "achter": ""},
			{"id": "bij_het_rek", "x": 18, "z": 46, "y": 0, "achter": ""},
			{"id": "bij_de_stam", "x": 106, "z": 54, "y": 0, "achter": ""}],
	}

func _huis() -> void:
	kamer("eigen/muur", "eigen/vloer", {"hoog": 400, "zij": "eigen/kant"})

func bouw() -> void:
	maat(270, 360, NUL)
	# --- door het raam: de daken van Praatum
	lucht("ochtend", 190, {"avond": "avond"})
	wolk(236, 126, 26, 4)
	verte("huizen/daken", 214, 74, {"zaad": 8, "nevel": 0.16, "schuif": 20})
	_huis()
	gat("z", RAAM[0], RAAM[1], RAAM[2], RAAM[3], {"ruit": [3, 2], "lijst": T.HONING[1], "dik": 3.0})
	for i in 3: verhoog(vak(48.5, 93.5 + i * 5, 64.5, 98.5 + i * 5), -14 - i * 12, 0.0, {"zij": "eigen/kant"})
	na_grond(_dak)
	na_grond(_zonneplek)
	na_grond(_krijt)
	strooi(["krul", "krul2", "spaan", "spaan2"], vak(14, 30, 110, 92), 34, {"zaad": 5, "op": ["eigen"], "groep": 2})
	strooi(["krul", "krul2", "spaan"], ovaal(98, 50, 14, 10), 16, {"zaad": 9, "op": ["eigen"], "groep": 2})
	# --- het dak
	zet("balk", 0, 0, {"y": 67, "d": -500, "p": {"as": "z", "lang": 64, "zaad": 2}, "schaduw": false, "blok": false, "los": false})
	# --- links: het rek en wat erop staat, en de bouwtekeningen
	zet("rek", 0, 8, {"blok": [0, 8, 12, 60], "los": false})
	zet("rommel", 6, 13, {"y": 32, "d": 30, "p": {"wat": "pot"}, "schaduw": false, "blok": false, "los": false})
	ding("opwindvogel", "opwindvogel", 6, 26, 4, {"y": 32, "d": 30, "lus": false, "schaduw": false, "blok": false})
	zet("rommel", 6, 40, {"y": 32, "d": 30, "p": {"wat": "klok"}, "schaduw": false, "blok": false, "los": false})
	zet("rommel", 5, 52, {"y": 32, "d": 30, "p": {"wat": "boeken"}, "schaduw": false, "blok": false, "los": false})
	zet("tekening", 0, 20, {"y": 54, "ver": true, "p": {"wat": "machine", "kant": "x"}})
	zet("tekening", 0, 35, {"y": 55, "ver": true, "p": {"wat": "schoen", "kant": "x", "geel": true}})
	zet("tekening", 0, 49, {"y": 54, "ver": true, "p": {"wat": "paraplu", "kant": "x"}})
	# --- rechts: buizen, het rad, de band
	zet("buizen", 0, 0, {"d": 4, "blok": false, "los": false, "schaduw": false})
	zet("riem", 24, 0, {"y": 24, "ver": true})
	ding("rad", "rad", 24, 0, 4, {"y": 41, "ver": true, "ms": 260})
	_straks("stokje", 17, 0, {"y": 27, "ver": true})              # Bever stak er een stokje voor: zet_beeld("stokje", "stokje"), en zet `rad` en `band` dan stil
	beeldje("stokje", "stokje")
	zet("tekening", 68, 0, {"y": 55, "ver": true, "p": {"wat": "bed", "kant": "z", "geel": true}})
	ding("toeter", "toeter", 65, 7, 4, {"y": 63, "lus": false, "schaduw": false, "blok": false, "d": 6})
	zet("bandvoet", 18, 12, {"los": false})
	ding("band", "band", 18, 12, 4, {"ms": 260, "schaduw": false, "blok": false, "d": 8})
	ding("slinger", "slinger", 27, 25, 3, {"y": 7, "lus": false, "d": 20, "blok": false})
	_standen("hendel", "hendel", 46, 30, {"op": {}, "neer": {"neer": true}}, {})
	ding("bak", "bak", 70, 12, 4, {"lus": false})
	# --- op de vloer
	zet("stam", 88, 34, {"blok": [88, 29, 112, 39]})
	zet("stronk", 21, 45, {"p": {"hamer": true}})
	zet("kist", 27, 70, {"p": {"draai": 1}})
	zet("ladder", 50, 96, {"los": false, "blok": false, "schaduw": false})
	# --- lege plekken waar het spel iets neerzet: de drie vakken van het rek, en het krijtvak
	for i in 3: _straks("vak%d" % (i + 1), 7, 8 + (2 - i) * 17 + 8, {"y": 12, "d": 24})
	_straks("machine", 68, 56)
	for d: String in Mo.DELEN: beeldje("deel_" + d, "deel", {"wat": d})       # twaalf onderdelen: zet_beeld("vak1", "deel_rad")
	# --- wat hangt en dampt
	_standen("lamp", "lamp", 0, 0, {"uit": {}, "aan": {"aan": true}}, {"y": 73, "d": 400, "schaduw": false, "blok": false})
	dingen[-1].x = -4
	dingen[-1].z = 0
	ding("stoom", "stoom", 47, 5, 5, {"y": 64, "ms": 300, "d": 10, "blok": false})
	dingen[-1].beeld = ["stoom#0", "stoom#1", "stoom#2", "stoom#3", "stoom#4", "stoom#4", "stoom#4", "stoom#4", "stoom#4"]
	vooraan("voorkrat", 246, 368)
	lichtje(52, 42, 10, 130)
	lichtje(-4, 0, 24, 60)
	if not avond:                                          # 's avonds brandt de lamp
		platen["lamp#aan@avond"] = nachtplaat(platen["lamp#aan"], pixel(-4, 0, 73))
		for d in dingen: if d.id == "lamp": d["avond"] = "lamp#aan@avond"

func bouw_boven() -> void:
	maat(270, BOVEN, NUL + Vector2i(0, BOVEN))
	lucht("dag", BOVEN)
	_huis()
	na_grond(_dak)
	maak_af()

## Een ding dat er nog niet is: zijn plek staat klaar op de plaat `niets`; met zet_beeld("<id>", "<plaat>") verschijnt het.
func _straks(id_: String, x: float, z: float, op := {}) -> void:
	ding(id_, "niets", x, z, 1, op.merged({"schaduw": false, "blok": false}))
	platen["niets"] = platen["niets#0"]
	platen.erase("niets#0")
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)

## Een ding met standen die een naam hebben (hendel#op, hendel#neer); de eerste staat er.
func _standen(id_: String, model: String, x: float, z: float, standen: Dictionary, op: Dictionary) -> void:
	var namen: Array = standen.keys()
	ding(id_, model, x, z, 1, op.merged({"als": id_, "p": standen[namen[0]]}))
	platen.erase(id_ + "#0")
	for n: String in namen: beeldje("%s#%s" % [id_, n], model, standen[n])
	dingen[-1].plaat = "%s#%s" % [id_, namen[0]]
	dingen[-1].beeld = [dingen[-1].plaat]

# ------------------------------------------------------------------ het dak

func _dak() -> void:
	for py in h:
		for px in b:
			var i := py * b + px
			if _laag[i] == GROND: continue
			var u := (px - o.x) / 2.0
			var uv := (u + py - o.y) / 2.0
			var xo := -(HK + uv) / (TAN - 1.0)          # waar de kijklijn de dakplanken raakt ...
			var xi := -(HK - SPAR + uv) / (TAN - 1.0)   # ... en waar hij het vlak van de sparren raakt
			var zo := xo - u
			var zi := xi - u
			var c := Color(0, 0, 0, 0)
			var x := xi
			var z := zi
			var nr := floori(zi / SPAR_OM)
			var in_spar := zi - nr * SPAR_OM
			if xi > 0.0 and zi >= 0.0 and in_spar < 5.0 and xi - uv > HK - 1.0:
				c = Mo.DONKER[0].lerp(Mo.DONKER[1], 0.3 + 0.5 * Ruis.punt(nr, int(xi) >> 4, 4))
				if in_spar < 0.8: c = c.lerp(T.HONING[2], 0.45)
				elif Ruis.punt(int(xi) >> 2, int(zi), 5) < 0.08: c = c.lerp(Mo.DONKER[2], 0.4)
			else:
				var ze := nr * SPAR_OM + 5.0
				var xe := ze + u
				if ze >= maxf(0.0, zo) and ze <= zi and xe > 0.0 and xe - uv > HK - 1.0:
					c = Mo.DONKER[2]
					x = xe
					z = ze
				elif xo >= 0.0 and zo >= 0.0:
					x = xo
					z = zo
					var s := x * sqrt(1.0 + TAN * TAN)
					var pl := floori(s / 12.0)
					c = T.HONING[4].lerp(T.HONING[5], 0.15 + 0.5 * Ruis.punt(pl, floori((z + pl * 17) / 40.0), 3))
					var rest := s - pl * 12.0
					if rest < 1.6: c = c.lerp(Mo.DONKER[3], 0.5)
					elif Ruis.punt(int(rest) + pl * 9, int(z) >> 3, 8) < 0.06: c = c.lerp(T.HONING[3], 0.35)
			if c.a > 0.0:
				_laag[i] = MUUR
				_kl[i] = Art.rgb(c)
			else:
				x = maxf(0.0, u)
				z = maxf(0.0, -u)
			if _laag[i] != MUUR: continue
			var y := x - uv                              # hoe hoger hoe donkerder, in trapjes
			var d := (y - 66.0) / 18.0 + (0.5 if (px + py) % 2 else 0.0)
			if d > 0.0: _kl[i] = Art._donker(_kl[i], Vector3(0.94, 0.91, 0.94).lerp(Vector3(0.62, 0.56, 0.66), clampf(floorf(d) / 5.0, 0.0, 1.0)))

# ------------------------------------------------------------------ de vloer

## Het licht van het raam op de planken.
func _zonneplek() -> void:
	if avond: return
	for py in range(o.y, h):
		for px in b:
			var i := py * b + px
			if _laag[i] != GROND or _hg[_cel[i]] < 0: continue
			var v := voxel(px, py)
			var q := Vector2(v.x + 0.12 * v.y, v.y / 1.35) - Vector2(RAAM[0], RAAM[1])
			if q.x < -1.0 or q.y < -1.0 or q.x > RAAM[2] + 1.0 or q.y > RAAM[3] + 1.0: continue
			var rand := q.x < 0.0 or q.y < 0.0 or q.x > RAAM[2] or q.y > RAAM[3]
			var roede := fposmod(q.x, RAAM[2] / 3.0) < 0.9 or fposmod(q.y, RAAM[3] / 2.0) < 0.9
			if rand or roede:
				if (px + py) % 2: punt(px, py, Color("#FFF6D8"), 0.28)
			else: punt(px, py, Color("#FFF6D8"), 0.58)

## Met krijt op de vloer: hier komt de machine. Vier hoeken, een tandrad en een pijl.
func _krijt() -> void:
	var k := Color("#FFFDF4")
	for py in range(o.y, h):
		for px in b:
			var i := py * b + px
			if _laag[i] != GROND: continue
			var v := voxel(px + 0.5, py + 0.5)
			var dx := minf(absf(v.x - VAK[0]), absf(v.x - VAK[2]))
			var dz := minf(absf(v.y - VAK[1]), absf(v.y - VAK[3]))
			var in_x: bool = v.x > VAK[0] - 0.8 and v.x < VAK[2] + 0.8
			var in_z: bool = v.y > VAK[1] - 0.8 and v.y < VAK[3] + 0.8
			var t := 0.0
			if (dx < 0.8 and in_z and dz < 8.0) or (dz < 0.8 and in_x and dx < 8.0): t = 0.85
			elif (dx < 0.5 and in_z or dz < 0.5 and in_x) and int(v.x + v.y) % 6 < 3: t = 0.55
			if t > 0.0 and Ruis.punt(px >> 1, py, 7) > 0.14: punt(px, py, k, t)

func _niets() -> void: pass
