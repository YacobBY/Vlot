# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De kade met de pont, waar de rivier de zee in gaat. Links de snackbar op zijn palen, rechts de steiger met de kleine ronde pont, en verder niets dan water en weer. Heel ver weg de vuurtoren en de overkant.
##   ver.gd  zee, bui en overkant      texturen.gd  kade, steiger, palen      modellen.gd  de pont, de snackbar, de fles ...      de lucht komt van plekken/gracht/weer.gd
## Standen (zet_beeld): `pont` staat er, of "pont_weg": alleen de touwen. `luik`: "luik#dicht" of "luik#open" ("luik#kier" is voor het grapje). `lichtjes`: "lichtjes#aan" of "lichtjes#uit".
const Weer := preload("res://plekken/gracht/weer.gd")
const Ver := preload("res://plekken/pontkade/ver.gd")
const Water := preload("res://texturen/water.gd")

const O := Vector2i(135, 112)
const DIEP := 22                              ## zoveel pixels ligt de zee onder de kade
const PONT := Vector2(58, 23)
const BAR := Vector2(37, 69)                  ## midden van de voorkant van de snackbar
const FLES := Vector2(37, 37)

func gegevens() -> Dictionary:
	return {
		"naam": "De pontkade", "gebied": "monding", "geluid": "zee", "grond": "steen", "avond": true, "vloer_op_water": true,
		"vloer": [[49, 62], [76, 62], [79, 18], [89, 18], [91, 62], [115, 62], [115, 128], [66, 132], [49, 116]],
		# het maatje is Enzo: hij hangt aan de arm van het kraantje (zijn poten zitten 56 pixels boven zijn voetpunt). [x, z, kijkt, hoog]
		"staan": {"speler": [88, 96, 2], "maatje": [73, 115, 0], "gast": [70, 69, 3], "otter": [84, 41, 3], "snackbar": [51, 70, 2], "bank": [103, 76, 2], "rand": [60, 64, 2], "paal": [124, 74, 3, 17], "op_de_pont": [68, 23, 0, 1]},
		"eigen_zit": ["rand", "paal", "snackbar", "bank", "op_de_pont"],
		"uitgangen": [
			{"id": "gracht", "naar": "gracht", "vlak": [0, 300, 36, 60], "loop": [80, 126], "richting": "links"},
			{"id": "overkant", "naar": "overkant", "vlak": [222, 176, 48, 44], "loop": [84, 24], "richting": "achter"}],
		"grapjes": [
			{"id": "pont", "ding": "pont", "vlak": [152, 136, 66, 90], "geluid": "toet", "doet": [{"beeld": "pont_toet", "ms": 420}, {"beeld": "pont#0", "ms": 160}, {"geluid": "toet"}, {"beeld": "pont_toet", "ms": 800}, {"beeld": "pont#0", "ms": 100}]},
			{"id": "luik", "ding": "luik", "geluid": "klop", "doet": [{"schud": 1}, {"wacht": 250}, {"beeld": "luik#kier", "ms": 1100}, {"geluid": "bonk"}, {"beeld": "luik#dicht", "ms": 100}]},
			{"id": "meeuw", "ding": "meeuwtje", "vlak": [216, 242, 40, 38], "geluid": "krijs",
				"doet": [{"beeld": "meeuwtje#roept", "ms": 500}, {"beeld": "meeuwtje#vliegA", "schuif": [-8, -14], "ms": 170}, {"beeld": "meeuwtje#vliegB", "schuif": [-18, -12], "ms": 170}, {"beeld": "meeuwtje#vliegA", "schuif": [-26, -4], "ms": 190}, {"beeld": "meeuwtje#vliegB", "schuif": [-18, 6], "ms": 190},
					{"beeld": "meeuwtje#vliegA", "schuif": [30, 10], "ms": 200}, {"beeld": "meeuwtje#vliegB", "schuif": [40, 14], "ms": 200}, {"terug": true}, {"beeld": "meeuwtje#kijk", "ms": 500}, {"beeld": "meeuwtje#rust", "ms": 100}]},
			{"id": "vuurtoren", "ding": "vuurlicht", "vlak": [108, 82, 40, 42], "geluid": "misthoorn", "doet": [{"beeld": "vuurlicht#1", "ms": 340}, {"beeld": "vuurlicht#2", "ms": 260}, {"beeld": "vuurlicht#3", "ms": 340}, {"beeld": "vuurlicht#0", "ms": 260}, {"beeld": "vuurlicht#1", "ms": 340}, {"beeld": "vuurlicht#2", "ms": 260}, {"beeld": "vuurlicht#3", "ms": 340}, {"beeld": "vuurlicht#0", "ms": 100}]},
			{"id": "touw", "ding": "krabje", "vlak": [14, 262, 42, 36], "geluid": "trippel", "doet": [{"beeld": "krabje#rust", "ms": 500}, {"beeld": "krabje#knipA", "ms": 180}, {"beeld": "krabje#knipB", "ms": 180}, {"beeld": "krabje#knipA", "ms": 180}, {"beeld": "krabje#rust", "ms": 600}, {"beeld": "niets", "ms": 100}]},
			{"id": "fles", "ding": "fles", "vlak": [110, 190, 44, 36], "geluid": "plop", "doet": [{"hop": 3}, {"deeltjes": "druppel"}, {"wacht": 200}, {"schud": 1}]}],
		"verstop": [
			{"id": "bij_touw", "x": 76, "z": 122, "y": 0, "achter": ""},
			{"id": "op_de_steiger", "x": 84, "z": 26, "y": 0, "achter": ""},
			{"id": "onder_de_bank", "x": 104, "z": 72, "y": 0, "achter": ""},
			{"id": "bij_de_snackbar", "x": 52, "z": 84, "y": 0, "achter": ""},
			{"id": "vooraan", "x": 98, "z": 112, "y": 0, "achter": ""}],
	}

func _hemel(omlaag := 0) -> void:
	for q: Array in [[20, 108, 86, 3, 2], [150, 114, 64, 9, 2], [262, 98, 76, 14, 2], [92, 92, 84, 22, 1], [226, 62, 70, 5, 1], [40, 66, 132, 8, 0], [150, 40, 88, 31, 1], [252, 24, 92, 12, 0], [96, 14, 100, 17, 0]]:
		Weer.wolk(self, q[0], q[1] + omlaag, q[2], q[3], q[4], "", Ver.ZON.x)

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(Weer.DAG_HOGER, BOVEN, {"avond": Weer.AVOND_HOGER})
	_hemel(BOVEN)
	Weer.wolk(self, 30, BOVEN - 40, 88, 41, 0)
	Weer.wolk(self, 196, BOVEN - 62, 70, 15, 0)
	Weer.veeg(self, 120, BOVEN - 96, 130, 3, Weer.DAG[3] if not avond else Weer.AVOND[3], 0.4)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	# --- de lucht: de zon staat laag, en links hangt een bui boven zee
	lucht(Weer.DAG, Ver.EINDER + 2, {"avond": Weer.AVOND, "zon": Ver.ZON, "maan": Ver.ZON})
	_hemel()
	Ver.bui(self, 6, 74, 66, Color("#8FA6BE") if not n else Color("#4B4880"))
	_plak(Ver.overkant([]), 0, Ver.EINDER - 64, VERTE)
	# --- de zee, en daarin de kade en de steiger
	grond("eigen/steen", Ver.EINDER + 1 - DIEP, {"zij": "eigen/muur"})
	var kade := vak(44.5, 57.5, 119.5, 400)          # op een half: dan hoort elke voxel bij een van de twee
	var steiger := vak(77.5, 9.5, 91.5, 57.5)
	var plat := vak(19.5, 53.5, 44.5, 84.5)
	water(zonder(overal(), samen(kade, samen(steiger, plat))), {"soort": "water/zee", "diep": DIEP, "oever": ""})
	_rand(kade, 4.2)
	for g: Gebied in [steiger, plat]: _planken(g)
	vlak(ovaal(98, 104, 10, 6).ruw(2.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 2.0})
	vlak(ovaal(63, 84, 4, 6).ruw(2.0), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.5})
	strooi(["grasje", "schelpje", "wiertje", "steentje", "veertje"], vak(48, 62, 118, 150), 24, {"zaad": 5})
	na_grond(_schilder_zee)
	if not n: na_grond(_zonlicht)
	Water.beweeg(self, {"soort": "zee", "id": "golven", "ms": 420, "dicht": 20})
	# --- de snackbar
	zet("snackbar", BAR.x, BAR.y, {"los": false, "p": {"nacht": n}, "blok": [20, 54, 46, 84]})
	for stand: String in ["dicht", "open", "kier"]: beeldje("luik#" + stand, "luik", {"stand": stand, "nacht": n})
	_los("luik", BAR.x, BAR.y, ["luik#dicht"], {"y": 10, "d": 20})
	ding("lampjes", "lampjes", BAR.x + 5, BAR.y, 1, {"y": 24, "d": 21, "p": {"aan": n, "zonder_rand": true}, "blok": false, "schaduw": false})
	# --- de pont aan de steiger
	_pont()
	for z: int in [17, 41]: zet("bolder", 79, z, {"blok": false})
	zet("ladder_", 92, 30, {"blok": false, "schaduw": false})
	# --- op de kade
	ding("bank", "bankje_zee", 104, 70, 1, {"als": "bank"})
	zet("zeepaal", 124, 74, {"blok": false, "los": true, "p": {"hoog": 16}})
	_meeuw()
	zet("touwrol", 61, 111, {"blok": [54, 104, 68, 118]})
	zet("kreeftenkorf", 51, 99, {"p": {"draai": 1}})
	ding("kraantje", "kraantje", 60, 124, 1, {"als": "kraantje", "p": {"aan": n}, "blok": [56, 120, 64, 128]})
	zet("bolder", 50, 88, {"blok": false})
	for d: String in ["rust", "knipA", "knipB"]: beeldje("krabje#" + d, "krabje", {"doet": d})
	_los("krabje", 61, 111, ["niets"], {"y": 4, "d": 1})
	# --- in het water
	ding("fles", "fles", FLES.x, FLES.y, 3, {"y": -DIEP / 2.0, "ms": 520, "d": -40, "blok": false})
	dingen[-1].beeld = ["fles#0", "fles#1", "fles#0", "fles#2"]
	ding("boei", "boei", 12, 5, 1, {"y": -DIEP / 2.0, "deint": 1, "ms": 460, "d": -60, "blok": false})
	# --- ver weg
	var e := voxel(0, Ver.EINDER)
	_los("lichtjes", e.x, e.y, ["lichtjes#aan"], {"ver": true})
	beeldje("lichtjes#aan", "lichtjes", {"nacht": n})
	platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	platen["lichtjes#uit"] = platen["niets"]
	var l := voxel(Ver.TOREN.x, Ver.TOREN.y - 30)
	ding("vuurlicht", "vuurlicht", l.x, l.y, 4, {"lus": false, "ver": true})
	var w := voxel(86, 52)
	ding("vogel", "vogel", w.x, w.y, 12, {"ver": true, "ms": 260})
	# --- 's avonds
	tint = Vector3(0.44, 0.51, 0.80)
	lichtje(BAR.x + 6, BAR.y, 12, 70)
	lichtje(BAR.x + 22, BAR.y + 4, 0, 62)
	lichtje(LAMP.x, LAMP.z, LAMP.y, 38)
	lichtje(70, 120, 20, 66)
	lichtjes.append([Vector2i(Ver.TOREN.x, Ver.TOREN.y - 30), 22, Palet.LICHT_D])

## Een los ding met platen die al gemaakt zijn (beeldje): het eerste staat er, zijn het er meer dan lopen ze rond.
func _los(id_: String, x: float, z: float, beelden: Array, op := {}) -> void:
	dingen.append({"id": id_, "plaat": beelden[0], "x": x, "z": z, "y": op.get("y", 0), "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": beelden, "ms": op.get("ms", 0), "lus": beelden.size() > 1})

# ------------------------------------------------------------------ grond en zee

func _rand(g: Gebied, breed: float) -> void:
	var m := _stof("eigen/rand")
	_elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void: if a > -breed: _mt[i] = m)

func _planken(g: Gebied) -> void:
	var dek := _stof("eigen/dek")
	var zij := _stof("eigen/palen")
	_elke(g, 0.0, func(i: int, _a: float, _x: int, _z: int) -> void:
		_mt[i] = dek
		_zy[i] = zij)

## De zee krijgt haar eigen kleuren, in de verte licht en dichtbij diep, met de glinstering van de zon erin. Langs de kant blijft het schuim van de gewone zee staan.
func _schilder_zee() -> void:
	for y in range(Ver.EINDER + 1, h):
		for x in b:
			var q := y * b + x
			if y < Ver.EINDER + 4 and _laag[q] != WATER:                     # de eerste rijen hebben gaatjes
				_laag[q] = WATER
				if _cel[q] < 0: _cel[q] = _cel[(y + 3) * b + x]
			if _laag[q] != WATER: continue
			var d := _oev[_cel[q]]
			var c := Ver.zee(x, y)
			if d < 5 and (x * 3 + y) % 5 > 1: c = c.lerp(Color("#F6F8EC"), 0.62)
			elif d < 15: c = c.lerp(Color("#BFDCD8"), 0.34)
			elif d < 26: c = c.lerp(Color("#BFDCD8"), 0.14)
			if _sch[_cel[q]] == 1: c = c.lerp(Color("#33505F"), 0.20)
			punt(x, y, c)
			if avond:
				var t := clampf(1.0 - (y - Ver.EINDER) / 46.0, 0.0, 1.0)            # de gloed van de avondlucht op het water
				if t > 0.0 and (Ruis.punt(x / 6, y, 9) < 0.35 + t * 0.5): punt(x, y, Color("#FFC7A2"), 0.50 * t)
				if Ver.pad(x, y) > 0.0: punt(x, y, Palet.LICHT_D if y < Ver.EINDER + 34 else Palet.VUUR, 1.0)
			elif Ver.pad(x, y) > 0.0: punt(x, y, Color("#FFF0C8"), 0.85 if y < Ver.EINDER + 50 else 0.55)

func _zonlicht() -> void:
	for y in range(232, 350):
		for x in b:
			if _laag[y * b + x] != GROND or _stoffen[_mt[_cel[y * b + x]]].soort in ["plas", "nat"]: continue
			var d := Vector2((x - 130.0) / 130.0, (y - 284.0 - (x - 130.0) * 0.12) / 42.0).length()
			if d < 1.0: punt(x, y, Color("#FFE2A8"), 0.26 if d < 0.70 else (0.16 if (x + y) % 2 else 0.08))

# ------------------------------------------------------------------ de pont en de meeuw

func _pont() -> void:
	var n := avond
	ding("pont", "pont", PONT.x, PONT.y, 1, {"als": "pont", "p": {"nacht": n}, "lus": false, "d": -14, "blok": false, "schaduw": false, "spiegel": false})
	beeldje("pont_toet", "pont", {"nacht": n, "beeld": 1})
	for k in 2: beeldje("pont_weg#%d" % k, "pont_weg", {"beeld": k})
	verschoven("pont#1", "pont#0", Vector2i(0, 1))
	verschoven("pont#2", "pont#0", Vector2i(0, -1))
	dingen[-1].merge({"beeld": ["pont#0", "pont#1", "pont#0", "pont#2"], "plaat": "pont#0", "ms": 620, "lus": true}, true)
	ding("rook", "rook", PONT.x - 8, PONT.y - 3, 4, {"y": 21, "ms": 320, "d": -13, "blok": false, "schaduw": false})

func _meeuw() -> void:
	for d: String in ["rust", "knipper", "kijk", "roept", "vliegA", "vliegB"]: beeldje("meeuwtje#" + d, "meeuwtje", {"doet": d, "kijkt": 3})
	_los("meeuwtje", 124, 74, ["meeuwtje#rust", "meeuwtje#rust", "meeuwtje#kijk", "meeuwtje#rust", "meeuwtje#knipper"], {"y": 17, "d": 1, "ms": 800})

const LAMP := Vector3(PONT.x + 2, 8, PONT.y + 2)          ## de lampen van de pont: x, y, z

## Zoals in plekbouw.gd, maar op het water schijnen de lampen van de pont niet: is hij weg, dan is zijn licht ook weg. De gloed om hem heen zit in zijn eigen avondplaat.
func _maak_avond() -> void:
	var alle := lichtjes
	var m := pixel(LAMP.x, LAMP.z, LAMP.y)
	lichtjes = alle.filter(func(l: Array) -> bool: return l[0] != m)
	for i in b * h: if _laag[i] == WATER: _kl[i] = _avondkleur(_kl[i], i % b, i / b)
	lichtjes = alle
	for i in b * h: if _laag[i] != LUCHT and _laag[i] != WATER: _kl[i] = _avondkleur(_kl[i], i % b, i / b)

## De pont in de avond, met een half doorzichtige gloed op het water achter hem.
func _met_gloed(pont: Art.Plaat, avond_) -> Art.Plaat:
	const R := 50
	var m := pixel(LAMP.x, LAMP.z, LAMP.y) + Vector2i(0, 12)
	var voet := pixel(PONT.x, PONT.y)
	var hoek := Vector2i(mini(m.x - R, voet.x + pont.dx), mini(m.y - R, voet.y + pont.dy))
	var eind := Vector2i(maxi(m.x + R, voet.x + pont.dx + pont.img.get_width()), maxi(m.y + R, voet.y + pont.dy + pont.img.get_height()))
	var img := Image.create_empty(eind.x - hoek.x, eind.y - hoek.y, false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var q := hoek + Vector2i(x, y)
			if q.x < 0 or q.y < 0 or q.x >= b or q.y >= h or avond_._laag[q.y * b + q.x] != WATER: continue
			var t := 1.0 - Vector2(q.x - m.x, (q.y - m.y) * 1.25).length() / R
			if t > 0.0: img.set_pixel(x, y, Color(Palet.LICHT_D, snappedf(0.34 * ceilf(t * 5.0 + ((q.x + q.y) % 2) * 0.4 - 0.2) / 5.0, 0.02)))
	img.blend_rect(pont.img, Rect2i(Vector2i.ZERO, pont.img.get_size()), voet + Vector2i(pont.dx, pont.dy) - hoek)
	return Art.Plaat.new(img, hoek.x - voet.x, hoek.y - voet.y)

## Wat zelf licht geeft krijgt ook een avondplaat (<plaat>@avond), met de lampen aan.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		if not d.id in ["pont", "luik", "lampjes", "lichtjes", "vuurlicht", "kraantje"]: continue
		for naam: String in platen.keys():
			if not (naam.begins_with(d.id + "#") or naam == "pont_toet" and d.id == "pont") or naam.contains("@") or naam == "lichtjes#uit": continue
			platen[naam + "@avond"] = avond_.nachtplaat(avond_.platen[naam], avond_.pixel(d.x, d.z, d.y)) if d.id != "lichtjes" else avond_.platen[naam]
		d["avond"] = d.beeld[0] + "@avond"
	for naam: String in ["pont#0@avond", "pont_toet@avond"]: platen[naam] = _met_gloed(platen[naam], avond_)
	for k in [1, 2]: verschoven("pont#%d@avond" % k, "pont#0@avond", Vector2i(0, 1 if k == 1 else -1))
