# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het weggetje van Krul langs de beek (Hup), in de ochtend en bij maanlicht. Linksvoor woont Krul onder een rabarberblad; heel ver weg, op zijn heuveltje onder de zon, staat het huis van Das.
## Het pad en de beek slingeren er samen heen en worden steeds smaller: zo lijkt het ver. Halverwege gaat het pad met vijf stapstenen door de beek.
## Alles staat hier in kunstpixels (270 x 360); `v` maakt er voxels van.
## Voor het spel: `plas` (het weggetje is een meer; laat dan de stenen weg) en `spoor` (zilver, voor de nacht) staan er gewoonlijk niet. `damp` kan los van het huis weg.
const Water := preload("res://texturen/water.gd")
const Lint := preload("res://plekken/beekweg/lint.gd")
const O := Vector2i(135, 96)

## [x, y, breedte in voxels]: van Krul naar de beek, en van de beek naar Das.
const PAD_VOOR := [[-30, 326, 20], [30, 318, 20], [84, 308, 19], [122, 292, 17], [126, 274, 14], [112, 260, 12], [106, 250, 11]]
const PAD_ACHTER := [[203, 193, 9], [214, 184, 8.6], [210, 173, 7.6], [186, 164, 6.6], [152, 157, 5.6], [134, 148, 4.8], [142, 138, 4.0], [170, 131, 3.4], [190, 124, 2.9], [196, 116, 2.4], [203, 109, 2.2]]
## De beek komt achter de heuvel vandaan en gaat links het beeld uit. De breedste plek is waar de stenen liggen.
const BEEK := [[272, 116, 3], [258, 122, 3.6], [242, 130, 4.6], [236, 139, 6], [250, 149, 8], [260, 162, 11], [254, 180, 15], [222, 198, 23], [158, 220, 34], [98, 236, 28], [40, 247, 21], [-24, 262, 20]]
const STEEN := [[110, 243], [133, 232], [156, 221], [179, 209], [201, 198]]
const HUIS := Vector2(207, 106)
const BLAD := Vector2(24, 268)                ## de voet van de rabarber
const KRUL := Vector2(46, 289)                ## hier zit Krul, onder zijn blad
const BUSJE := Vector2(98, 290)
const PUT := Vector2(228, 291)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var staan := {"speler": v(150, 316) + [1], "maatje": v(KRUL.x, KRUL.y) + [0], "krul_beek": v(110, 262) + [1], "bij_put": v(190, 318) + [1], "over": v(212, 185) + [1], "weg": v(96, 322) + [0]}
	for i in 5: staan["steen%d" % (i + 1)] = v(STEEN[i][0], STEEN[i][1] + 2) + [1]              # midden op de steen
	return {
		"naam": "Het weggetje langs de beek", "gebied": "dorp", "geluid": "beek", "avond": true, "vloer_op_water": true,
		"vloer": vv([[14, 300], [40, 276], [76, 276], [90, 254], [104, 246], [124, 256], [140, 270], [176, 288], [190, 306], [262, 310], [262, 344], [14, 344]]),
		"staan": staan,
		"eigen_zit": ["steen1", "steen2", "steen3", "steen4", "steen5", "krul_beek", "bij_put", "over", "weg"],
		"uitgangen": [{"id": "das", "naar": "dashuis", "vlak": [176, 60, 70, 58], "loop": v(110, 256), "richting": "achter"}],
		"grapjes": [
			{"id": "put", "ding": "put", "geluid": "plons", "doet": b_("put", [[1, 700], [0, 300], [1, 400], [2, 1500], [1, 260], [0, 100]]),
				"derde": b_("put", [[1, 400], [0, 200], [1, 300], [3, 1900], [1, 260], [0, 100]])},
			{"id": "busje", "ding": "busje", "vlak": [82, 260, 36, 36], "geluid": "klik", "doet": b_("busje", [[1, 900], [0, 200], [1, 700], [0, 100]])},
			{"id": "blad", "ding": "rabarber", "vlak": [2, 188, 98, 46], "geluid": "blaadjes", "doet": [{"schud": 2}, {"deeltjes": "druppel"}, {"wacht": 200}, {"schud": 1}]},
			{"id": "vis", "ding": "vis", "vlak": [214, 148, 46, 38], "geluid": "plons", "doet": b_("vis", [[1, 130], [2, 140], [3, 170], [4, 140], [5, 130], [6, 340], [0, 100]]) + [{"deeltjes": "druppel"}]},
			{"id": "riet", "ding": "riet1", "geluid": "blaadjes", "doet": [{"schud": 3}, {"wacht": 200}, {"schud": 2}]}],
		"verstop": [
			{"id": "onder_blad", "x": v(40, 280)[0], "z": v(40, 280)[1], "y": 0, "achter": "rabarber"},
			{"id": "achter_put", "x": v(196, 300)[0], "z": v(196, 300)[1], "y": 0, "achter": "put"},
			{"id": "bij_busje", "x": v(98, 292)[0], "z": v(98, 292)[1], "y": 0, "achter": "busje"},
			{"id": "in_gras", "x": v(236, 330)[0], "z": v(236, 330)[1], "y": 0, "achter": ""}],
	}

## Een ding op een plek in kunstpixels.
func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], op)

## Een plat vel zo groot als het beeld, onder alle figuren.
func plat(ding_id: String, naam: String, beeld := 1, op := {}) -> void:
	ding(ding_id, naam, 0, 0, beeld, {"als": ding_id, "y": 0, "ver": true, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

## Een stuk van het pad of de beek: van punt `van` tot en met punt `tot`.
func lint(l: Array, van := 0, tot := 99) -> Gebied:
	return Lint.new(l.slice(van, tot + 1).map(func(q): return v(q[0], q[1]) + [q[2]]))

func _hemel(tot: int) -> void:
	lucht("ochtend", tot, {"zon": Vector2i(228, 46), "maan": Vector2i(236, 34), "avond": "nacht"})

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [Color("#A9C9EC"), Color("#9CC1EA"), Color("#8FB8E7"), Color("#83AFE3")] if not avond else [Color("#232A58"), Color("#1F2650"), Color("#1B2148"), Color("#171C40")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 38.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	if avond:
		for i in 34:
			var q := Vector2i(Ruis.heel(i, 5, 7) % b, Ruis.heel(i, 6, 7) % BOVEN)
			punt(q.x, q.y, Color("#FFF6D8"), 0.9 if i % 3 == 0 else 0.45)
	else:
		wolk(70, BOVEN - 34, 48, 5)
		wolk(206, BOVEN - 78, 34, 4)

func bouw() -> void:
	tint = Vector3(0.45, 0.52, 0.76)
	maat(270, 360, O)
	# --- ver weg
	_hemel(112)
	if not avond:
		wolk(64, 30, 48, 3)
		wolk(150, 62, 30, 7)
		wolk(14, 66, 24, 4)
	var waas := Color("#DDEBF2") if not avond else Color("#C6CFE0")
	verte("heuvels/ver", 104, 26, {"nevel": 0.42, "zaad": 14, "schuif": 60, "nevelkleur": waas})
	verte("heuvels/velden", 111, 24, {"zaad": 6, "nevel": 0.16, "schuif": 40, "nevelkleur": waas})
	verte("bos", 114, 12, {"zaad": 5, "schuif": 60, "nevel": 0.14, "nevelkleur": waas})
	# --- de grond
	grond("gras", 108, {"golf": 2.0})
	var h := v(HUIS.x, 121)
	verhoog(ovaal(h[0], h[1], 17, 17), 12, 15.0)
	vlak(ovaal(v(60, 150)[0], v(60, 150)[1], 34, 20).ruw(6.0), "gras/wei", {"rafel": 0.8})
	pad_in(lint(PAD_VOOR), 0.35, 1.6)
	pad_in(lint(PAD_ACHTER, 0, 4), 0.25, 0.8)
	pad_in(lint(PAD_ACHTER, 4), 0.1, 0.3)
	# steeds een pixel dieper: dan zie je geen randje tussen twee stukken
	water(lint(BEEK, 0, 3), {"diep": 2, "soort": "water/beek", "oever": "zand", "oeverbreed": 0.7})
	water(lint(BEEK, 3, 5), {"diep": 3, "soort": "water/beek", "oever": "zand", "oeverbreed": 1.0})
	water(lint(BEEK, 5, 7), {"diep": 4, "soort": "water/beek", "oever": "zand", "oeverbreed": 1.8})
	water(lint(BEEK, 7).ruw(2.0, 14.0, 4), {"diep": 5, "soort": "water/beek", "oever": "zand", "oeverbreed": 2.6})
	Water.beweeg(self, {"soort": "beek", "stroom": -1, "dicht": 40, "ms": 420})
	na_grond(_glans_onderop)
	# --- op de grond
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 190, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein"], overal(), 22, {"op": ["gras"], "groep": 4})
	strooi(["boterbloem"], overal(), 12, {"op": ["gras"], "groep": 3, "zaad": 6})
	strooi(["kiezel", "kiezels"], overal(), 20, {"op": ["aarde"]})
	na_grond(_nevel)
	# --- ver: het huis van Das, met boompjes
	vast("dashuisje", HUIS, {"schaduw": true, "los": false, "blok": false})
	var top := hoogte(v(HUIS.x, HUIS.y)[0], v(HUIS.x, HUIS.y)[1])
	los("damp", "damp", Vector2(HUIS.x - 3, HUIS.y), 4, {"ms": 420, "ver": true, "schaduw": false, "blok": false, "y": top / 2.0 + 13})
	# --- bomen die naar achteren steeds kleiner worden
	vast("loofboom", Vector2(26, 180), {"p": {"zaad": 3, "maat": 0.74}, "los": false, "blok": false})
	vast("loofboom", Vector2(84, 141), {"p": {"zaad": 6, "maat": 0.42, "kleur": "geel"}, "los": false, "blok": false})
	vast("struik", Vector2(104, 132), {"p": {"zaad": 4, "maat": 0.5}, "los": false, "blok": false})
	vast("loofboom", Vector2(124, 121), {"p": {"zaad": 8, "maat": 0.25}, "los": false, "blok": false})
	vast("struik", Vector2(264, 212), {"p": {"zaad": 9, "maat": 0.62}, "los": false, "blok": false})
	# --- in de beek
	los("riet1", "lis", Vector2(160, 196), 4, {"p": {"zaad": 6}, "ms": 340, "y": -1, "schaduw": false, "blok": false})
	los("riet2", "lis", Vector2(250, 198), 4, {"p": {"zaad": 3, "kolven": 2}, "ms": 300, "y": -1, "schaduw": false, "blok": false})
	los("vis", "vis", Vector2(238, 182), 7, {"lus": false, "ver": true, "schaduw": false, "blok": false, "y": -2})
	# --- plat op de grond, van onder naar boven: het meer (soms), de stenen, en het spoor van Krul (soms) dat eroverheen loopt
	plat("plas", "meer", 4, {"ms": 400})
	for i in 5: los("steen%d" % (i + 1), "stapsteen_", Vector2(STEEN[i][0], STEEN[i][1]), 2, {"p": {"nr": i}, "lus": false, "blok": false, "schaduw": false, "y": -2, "ver": true})
	plat("spoor", "slakkenspoor", 4, {"ms": 300})
	dingen[-1]["avond"] = "spoor#0"
	# --- vooraan
	los("rabarber", "rabarber", BLAD, 1, {"blok": false, "d": -40})      # wie op de eerste steen staat komt voor de punt van het blad
	los("busje", "busje", BUSJE, 2, {"lus": false})
	los("put", "put_", PUT, 3, {"lus": false})
	beeldje("put#3", "put_", {"beeld": 3})
	vooraan("pol", 18, 358, {"breed": 40, "hoog": 30, "zaad": 3, "bloem": Palet.GEEL})
	vooraan("pol", 250, 360, {"breed": 38, "hoog": 32, "zaad": 8, "bloem": Palet.ROZE})
	# --- bij maanlicht
	lichtje(v(HUIS.x, HUIS.y)[0] + 3, v(HUIS.x, HUIS.y)[1] + 3, top / 2.0 + 4, 26)
	if avond: na_grond(_maanlicht)

## Een pad met een grillige rand.
func pad_in(g: Gebied, rafel: float, ruw: float) -> void:
	vlak(g.ruw(ruw), "aarde/pad", {"rafel": rafel, "rand": "gras/wei", "randbreed": 0.9})

## Een zweem ochtendnevel over de verre wei: zo lijkt Das nog verder weg.
func _nevel() -> void:
	for y in range(106, 172):
		for x in b:
			if _laag[y * b + x] not in [GROND, WATER]: continue
			var n := Ruis.wolk(x * 0.42, y * 3.4, 22.0, 9)
			var s := (1.0 - smoothstep(108.0, 170.0, y)) * (0.55 + 0.6 * smoothstep(0.40, 0.62, n))
			var k := floorf(minf(1.0, s) * 5.0 + 0.45 * float((x + y) % 2)) / 5.0
			if k > 0.0: punt(x, y, Color("#FFF0E6") if not avond else Color("#D5DEF2"), k * 0.42)

## De glinstering op de beek hoort onder het meer en de stenen.
func _glans_onderop() -> void:
	if not dingen.is_empty() and dingen[-1].id == "water_beweegt": dingen.push_front(dingen.pop_back())

## De maan staat rechts boven de heuvel: het water eronder glinstert.
func _maanlicht() -> void:
	for y in range(108, h):
		for x in b:
			var i := y * b + x
			if _laag[i] != WATER: continue
			var af := absf(x - 226 + (y - 180) * 0.7) / (10.0 + (y - 108) * 0.24)
			if af < 1.6 and y % 2 == 0 and Ruis.punt(floori(x / 5.0), y, 9) < 0.26 - af * 0.13: punt(x, y, Palet.LICHT)
