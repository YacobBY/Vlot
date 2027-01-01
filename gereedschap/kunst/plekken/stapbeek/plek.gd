# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De stapbeek (Hup, het spelletje Stapstenen): een brede, rustige beek van links naar rechts. Krul begint linksvoor en wil naar de overkant, waar het weggetje verder gaat
## naar het huis van Das. Vijf stenen, elk een eigen kleur, liggen in een rij over het water; op `blad` en `eendrug` belandt hij als hij zich verteld heeft.
## Waar alles staat is `maten.gd`, in kunstpixels.
## Voor het spel: `plons#0` tot `plons#2` is wat je ziet vlak voor een steen bovenkomt (zelfde voetpunt als de steen), en `steen<nr>#1` is een steen waar iemand op stapt.
const M := preload("res://plekken/stapbeek/maten.gd")
const Mijn := preload("res://plekken/stapbeek/modellen.gd")
const Tex := preload("res://plekken/stapbeek/texturen.gd")
const Water := preload("res://texturen/water.gd")

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var staan := {"speler": M.v(164, 322) + [1], "maatje": M.v(104, 300) + [0], "krul": M.v(M.KANT.x, M.KANT.y + 6) + [1], "over": M.v(M.OVER.x, M.OVER.y - 3) + [1],
		"op_blad": M.v(M.BLAD.x, M.BLAD.y) + [0], "op_eend": M.v(M.EEND.x - 10, M.EEND.y + 3) + [0]}
	for i in 5: staan["steen%d" % (i + 1)] = M.v(M.STEEN[i].x, M.STEEN[i].y) + [1]
	return {
		"naam": "De stapbeek", "gebied": "dorp", "geluid": "water", "vloer_op_water": true,
		"vloer": M.vv([[10, 284], [34, 262], [66, 260], [92, 272], [150, 282], [212, 276], [262, 262], [262, 346], [10, 346]]),
		"staan": staan,
		"eigen_zit": ["krul", "over", "op_blad", "op_eend", "steen1", "steen2", "steen3", "steen4", "steen5"],
		"uitgangen": [{"id": "weg", "naar": "beekweg", "vlak": [0, 292, 44, 52], "loop": M.v(26, 314), "richting": "links"}],
		"grapjes": [
			{"id": "eend", "ding": "eendrug", "geluid": "kwak", "doet": b_("eendrug", [[1, 420], [0, 160], [1, 620], [0, 100]])},
			{"id": "blad", "ding": "blad", "geluid": "druppel", "doet": b_("blad", [[1, 180], [0, 120], [2, 180], [0, 120], [1, 180], [2, 180], [0, 100]])},
			{"id": "riet", "ding": "riet", "vlak": [0, 190, 38, 52], "geluid": "ritsel", "doet": [{"schud": 3}, {"wacht": 220}, {"schud": 2}]},
			{"id": "libel", "ding": "libel", "vlak": [232, 152, 36, 38], "geluid": "vleugels", "doet": [{"schuif": [-26, -18], "ms": 300}, {"wacht": 200}, {"schuif": [-30, 22], "ms": 340}, {"wacht": 300}, {"schuif": [56, -4], "ms": 460}, {"terug": true}], "derde": [{"schuif": [-26, 24], "ms": 520}, {"wacht": 1300}, {"schuif": [26, -24], "ms": 420}, {"terug": true}]},
			{"id": "vis", "ding": "vis", "vlak": [124, 148, 40, 36], "geluid": "plons", "doet": b_("vis", [[1, 130], [2, 140], [3, 170], [4, 140], [5, 130], [6, 340], [0, 100]]) + [{"deeltjes": "druppel"}]},
			{"id": "vlinder", "ding": "vlinder", "vlak": [222, 292, 40, 36], "geluid": "vleugels", "doet": [{"schuif": [-18, -26], "ms": 420}, {"wacht": 160}, {"schuif": [-20, 10], "ms": 380}, {"wacht": 160}, {"schuif": [38, 16], "ms": 560}, {"terug": true}]}],
		"verstop": [
			_schuil("bij_het_pad", 34, 300), _schuil("in_het_gras", 226, 330), _schuil("aan_de_kant", 128, 282), _schuil("bij_de_bloemen", 62, 336)],
	}

static func _schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := M.v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := M.v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "y": 0, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := M.v(q.x, q.y)
	zet(naam, w[0], w[1], {"los": false, "blok": false, "spiegel": false}.merged(op, true))

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [Color("#8CC6EE"), Color("#7FBDEA"), Color("#74B3E5"), Color("#6AA9DF")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 36.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	wolk(196, BOVEN - 30, 46, 5)
	wolk(58, BOVEN - 76, 36, 4)

func bouw() -> void:
	maat(270, 360, M.O)
	# --- ver weg
	lucht("dag", 108, {"zon": Vector2i(146, 32)})
	wolk(56, 34, 50, 3)
	wolk(226, 56, 34, 7)
	verte("heuvels/ver", 98, 24, {"nevel": 0.42, "zaad": 11, "schuif": 24})
	verte("heuvels/velden", 104, 18, {"nevel": 0.18, "zaad": 5, "schuif": 70})
	verte("bos", 107, 10, {"zaad": 6, "schuif": 12, "nevel": 0.14})
	# --- de grond: de overkant, het water, onze kant
	grond("gras", 102, {"golf": 2.0})
	var h := M.v(M.HUIS.x, M.HUIS.y + 14)
	verhoog(ovaal(h[0], h[1], 16, 16), 10, 14.0)
	var rand: Array = []
	for x in range(-60, 340, 10): rand.append(M.v(x, M.achter_y(x)))
	for x in range(330, -70, -10): rand.append(M.v(x, M.voor_y(x)))
	water(veelhoek(rand), {"diep": 4, "soort": "eigen/beek", "oever": "zand", "oeverbreed": 2.6, "zij": "zand/nat"})
	na_grond(_steentjes)
	pad(M.vv([[236, 156], [238, 146], [226, 137], [200, 131], [178, 125], [176, 119], [188, 113], [201, 106]]), 4.6, "aarde/pad", {"rafel": 0.2, "rand": "gras/wei", "randbreed": 0.8})
	pad(M.vv([[-30, 334], [14, 320], [40, 298], [54, 276], [60, 258]]), 15, "aarde/pad", {"rafel": 0.3, "rand": "gras/wei", "randbreed": 1.0})
	vlak(ovaal(M.v(M.OVER.x, M.OVER.y)[0], M.v(M.OVER.x, M.OVER.y)[1], 8, 8).ruw(1.0), "aarde/pad", {"rafel": 0.2})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 130, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein"], overal(), 20, {"op": ["gras"], "groep": 4})
	strooi(["boterbloem"], overal(), 10, {"op": ["gras"], "groep": 3, "zaad": 6})
	strooi(["kiezel", "kiezels"], overal(), 12, {"op": ["zand", "aarde"]})
	_golfjes()
	# --- ver: het huis van Das, met bomen
	vast("dashuisje", M.HUIS)
	var top := hoogte(M.v(M.HUIS.x, M.HUIS.y)[0], M.v(M.HUIS.x, M.HUIS.y)[1])
	los("damp", "damp", Vector2(M.HUIS.x - 3, M.HUIS.y), 4, {"ms": 420, "ver": true, "y": top / 2.0 + 13})
	vast("boompje", Vector2(24, 127), {"p": {"zaad": 3, "maat": 0.82}})
	vast("boompje", Vector2(74, 116), {"p": {"zaad": 6, "maat": 0.56, "rij": Palet.WILG}})
	vast("struik", Vector2(96, 120), {"p": {"zaad": 4, "maat": 0.55}})
	vast("boompje", Vector2(258, 111), {"p": {"zaad": 8, "maat": 0.36}})
	vast("struik", Vector2(264, 128), {"p": {"zaad": 9, "maat": 0.55}})
	# --- op het water, alles plat: wie erop stapt staat er altijd voor
	los("vis", "vis", Vector2(142, 172), 7, {"lus": false, "ver": true})
	for i in 5: los("steen%d" % (i + 1), "steen_", M.STEEN[i], 2, {"p": {"nr": i}, "lus": false, "ver": true})
	for k in 3: beeldje("plons#%d" % k, "plons", {"beeld": k})
	los("blad", "blad_", M.BLAD, 3, {"ms": 520, "ver": true})
	los("eendrug", "eendrug", M.EEND, 2, {"lus": false, "ver": true})
	# --- riet, libel, vlinder
	los("riet", "riet_", Vector2(14, 236), 4, {"ms": 420, "p": {"zaad": 6, "breed": 17.0, "kolven": 3}})
	los("riet2", "riet_", Vector2(260, 222), 4, {"ms": 460, "p": {"zaad": 3, "breed": 11.0, "kolven": 2, "hoog": 0.9}})
	los("libel", "libel", Vector2(250, 172), 2, {"ms": 90, "d": 30})
	los("vlinder", "vlinder", Vector2(240, 318), 4, {"ms": 140, "y": 4, "d": 20})
	# --- helemaal vooraan
	vooraan("pol", 232, 358, {"breed": 42, "hoog": 32, "zaad": 8, "bloem": Palet.ROZE, "bloemen": 5})
	vooraan("pol", 14, 362, {"breed": 30, "hoog": 24, "zaad": 3, "bloem": Palet.GEEL, "bloemen": 3})

## Ronde kiezels in het ondiepe water en op het zand.
func _steentjes() -> void:
	for i in 26:
		var x := int(6 + 258 * Ruis.punt(i, 1, 31))
		var y := int(M.voor_y(x) - 1 - 13 * Ruis.punt(i, 2, 31))
		if absf(x - M.KANT.x) < 20.0: continue
		var nat := y < M.voor_y(x) - 4
		var rij: Array = [Palet.STEEN, Palet.ROTS, Palet.ZAND][Ruis.heel(i, 3, 31) % 3]
		var br := 2 + Ruis.heel(i, 4, 31) % 3
		for k in br:
			punt(x + k, y, rij[1], 0.55 if nat else 1.0)
			punt(x + k, y + 1, rij[3], 0.45 if nat else 1.0)
		for k in range(1, br - 1): punt(x + k, y - 1, rij[0], 0.55 if nat else 1.0)

# ------------------------------------------------------------------ de golfjes

## [x, y, breed, wanneer]: zachte boogjes die met de stroom mee naar links schuiven, groeien en weer verdwijnen.
const GOLF := [[30, 160, 9, 0], [96, 162, 8, 2], [152, 162, 9, 1], [18, 212, 8, 2], [112, 196, 7, 3], [60, 216, 10, 1], [136, 240, 10, 0], [176, 212, 7, 2], [232, 176, 8, 3], [166, 250, 9, 3], [244, 238, 8, 1], [94, 180, 7, 0], [214, 244, 9, 2], [250, 166, 7, 0]]

func _golfjes() -> void:
	var z: WeakRef = weakref(self)
	na_grond(func() -> void: z.get_ref()._teken_golfjes())

func _teken_golfjes() -> void:
	if avond: return
	var bij: Array = [{}, {}, {}, {}]
	for g in GOLF:
		for k in 4:
			var f := (k + int(g[3])) % 4
			var half := int(g[2] * [0.5, 1.0, 1.0, 0.6][f])
			for kant in 2:                                      # twee boogjes naast elkaar
				var cx: int = g[0] - f * 2 + (kant * 2 - 1) * (half / 2 + 1)
				for u in range(-half / 2, half / 2 + 1):
					var dy := roundi(2.0 * u * u / maxf(1.0, half * half / 4.0))
					if f == 3 and u % 2: continue
					var q := Vector2i(cx + u, g[1] + dy)
					if q.x < 0 or q.x >= b or _laag[q.y * b + q.x] != WATER: continue
					bij[k][q] = Tex.W[0]
					if f in [1, 2] and absi(u) < half / 2: bij[k][q + Vector2i(0, 1)] = Tex.W[5]
	Water.los_ding(self, "golfjes", bij, 420)
	dingen.push_front(dingen.pop_back())
