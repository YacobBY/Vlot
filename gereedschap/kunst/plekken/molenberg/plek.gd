# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Boven op de heuvel, bij de molen (Los, verhaal 3, hoofdstukje 3 en 5). Veel lucht. Das verft de onderkant van de molen blauw, met een hele kast aan een steel.
## Bovenop is een plat stukje met een leeg bordje: daaronder past het vosje. Rechts blaast een wolk. In de diepte het dal met de beek, en het dorp.
## Van rechtsachter komen rails de heuvel op. Wat er pas in hoofdstukje 15 is (wagon, stootblok, kist, meel, meelpootjes) begint als "niets": zet_beeld("wagon", "wagon") laat het zien.
## Dan gaan de kast en de kwast weg, want de wagon staat daarachter, en het bord boven op de molen ook: bordwagon hangt boven de wagon. Het vosje past boven op de molen (staplek vosje) en op het dak van de wagon (vosje_wagon).
const Lente := preload("res://plekken/kippenhof/lente.gd")
const Mod := preload("res://plekken/molenberg/modellen.gd")
const O := Vector2i(135, 140)

const MOLEN := Vector2(104, 256)
const KAST := Vector2(203, 297)
const WOLK := Vector2(206, 62)
const RAILS := 80                                ## de rails lopen langs z, op deze x
const WAGON := 28                                ## en hier staat straks de wagon

static func v(px: float, py: float) -> Array: return Lente.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return Lente.b_(naam, rij)
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	var m := v(MOLEN.x, MOLEN.y)
	# het vierde getal van een staplek is hoe hoog iemand zit, het vijfde hoeveel dichterbij hij getekend wordt (anders zit het vosje achter de paal van het bord)
	return {
		"naam": "De molenberg", "gebied": "dorp", "geluid": "wind",
		"vloer": vv([[14, 282], [44, 300], [84, 306], [150, 292], [176, 262], [214, 250], [262, 262], [262, 346], [14, 346]]),
		"staan": {"speler": v(66, 314) + [1], "maatje": v(120, 323) + [0], "das": v(184, 318) + [3], "ladder": v(28, 314) + [1], "vosje": [m[0] - 2, m[1] + 1, 0, Mod.TOP + 1, 12], "vosje_wagon": [RAILS, WAGON, 3, 27, 6], "deur": v(150, 300) + [2]},
		"eigen_zit": ["vosje", "ladder", "vosje_wagon", "deur"],
		"uitgangen": [
			{"id": "wei", "naar": "lentewei", "vlak": [0, 296, 34, 50], "loop": v(24, 320), "richting": "links"},
			{"id": "spoor", "naar": "spoorlijn", "vlak": [236, 204, 34, 54], "loop": v(252, 268), "richting": "rechts"}],
		"grapjes": [
			{"id": "wolk", "ding": "wolk", "vlak": [172, 28, 84, 62], "geluid": "windvlaag", "doet": b_("wolk", [[0, 400], [1, 900], [0, 200]]) + [{"deeltjes": "stof"}],
				"derde": [{"beeld": "wolk#0", "ms": 300}, {"schud": 1}, {"beeld": "wolk#0", "ms": 300}, {"schud": 1}, {"geluid": "nies"}, {"beeld": "wolk#1", "ms": 500}, {"deeltjes": "druppel"}, {"beeld": "wolk#0", "ms": 100}]},
			{"id": "bordleeg", "ding": "bordleeg", "vlak": [70, 20, 60, 36], "geluid": "klik", "doet": [{"schud": 1}]},      # telt niet als grapje; zo schuift het toneel op een tablet tot het bord te zien is
			{"id": "raam", "ding": "raam", "vlak": [60, 160, 38, 38], "geluid": "piep", "doet": b_("raam", [[1, 400], [2, 500], [3, 260], [2, 260], [3, 260], [2, 300]]) + [{"deeltjes": "stof"}] + b_("raam", [[1, 260], [0, 100]])},
			{"id": "kast", "ding": "kast", "vlak": [154, 174, 64, 84], "geluid": "deur", "doet": b_("kast", [[1, 900], [0, 200], [1, 500], [0, 100]])},
			{"id": "verfpot", "ding": "verfpot", "vlak": [218, 262, 40, 38], "geluid": "plop", "doet": b_("verfpot", [[1, 300], [2, 420], [3, 200], [0, 300], [1, 300], [2, 420], [3, 200], [0, 100]])},
			{"id": "ladder", "ding": "ladder", "vlak": [26, 204, 48, 86], "geluid": "piep", "doet": [{"schud": 2}, {"wacht": 200}, {"schud": 1}]},
			{"id": "sjaaleind", "ding": "sjaaleind", "vlak": [0, 246, 40, 36], "geluid": "giechel", "doet": b_("sjaaleind", [[1, 160], [2, 260], [1, 160], [2, 260], [1, 200], [0, 100]])},
			{"id": "vogel", "ding": "vogel", "vlak": [112, 184, 38, 36], "geluid": "noot", "doet": b_("vogel", [[1, 300], [0, 160], [1, 400]]) + [{"deeltjes": "noot"}] + b_("vogel", [[2, 130], [3, 130], [2, 130], [3, 130], [0, 100]])}],
		"verstop": [plekje("bij_kast", 210, 272), plekje("bij_ladder", 70, 312), plekje("vooraan", 200, 340), plekje("links", 52, 338)],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], op)

func bouw() -> void:
	maat(270, 360, O)
	later = ["wagon", "storm", "stootblok", "kist", "schaduw", "sok#", "sok", "stapjes", "meel", "deur#g", "sjaaleind", "sjaalweg", "krimpt", "bordwagon", "kwast#g", "verfpot#g", "verf#s"]      # dit gaat naar dingen3.png: het spel vindt het daar vanzelf
	# --- ver weg: veel lucht, en het dal
	lucht("dag", 158, {"zon": Vector2i(246, 24)})
	wolk(34, 44, 44, 6)
	wolk(246, 128, 34, 4)
	wolk(22, 112, 30, 9)
	verte("bergen", 148, 28, {"nevel": 0.50, "zaad": 9, "schuif": 250})
	verte("heuvels/ver", 152, 26, {"nevel": 0.26, "zaad": 4, "schuif": 60})
	verte("heuvels/velden", 156, 20, {"zaad": 3, "nevel": 0.16, "schuif": 20})
	verte("eigen/dal", 226, 74, {"nevel": 0.05, "zaad": 6})
	verte("huizen/toren", 170, 22, {"zaad": 11, "schuif": 10, "nevel": 0.08})
	# --- de heuvel: een ronde top
	grond("gras", 190)
	for x in range(_x0, _x0 + _nx):
		for z in range(_z0, _z0 + _nz):
			var px := O.x + (x - z) * 2
			var d := (px - 112) / 150.0
			if O.y + x + z < 198.0 + d * d * 30.0 + 2.0 * Ruis.vlek(px, 0.0, 18.0, 3): _mt[_i(x, z)] = -1
	vlak(ovaal(v(230, 250)[0], v(230, 250)[1], 26, 18).ruw(6.0), "gras/bloem", {"rafel": 0.9})
	vlak(ovaal(v(30, 262)[0], v(30, 262)[1], 24, 20).ruw(6.0), "gras/bloem", {"rafel": 0.9})
	vlak(ovaal(v(130, 342)[0], v(130, 342)[1], 30, 24).ruw(6.0), "gras/wei", {"rafel": 0.9})
	pad(vv([[146, 282], [140, 300], [112, 314], [64, 322], [14, 326], [-30, 330]]), 11, "aarde/pad", {"rafel": 0.45, "rand": "gras/wei", "randbreed": 1.4})
	pad(vv([[138, 298], [168, 284], [190, 270]]), 8, "aarde/pad", {"rafel": 0.45, "rand": "gras/wei", "randbreed": 1.4})
	vlak(veelhoek(vv([[172, 298], [210, 281], [246, 294], [206, 314]])).ruw(0.8), "tapijt", {"kleur": WITDOEK, "rafel": 0.1})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 150, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], overal(), 28, {"op": ["gras"], "groep": 4})
	strooi(["klaproos", "korenbloem", "klokje"], overal(), 8, {"op": ["gras"], "groep": 4, "zaad": 9})
	strooi(["paardenbloem"], overal(), 7, {"op": ["gras"], "groep": 2, "zaad": 12})
	strooi(Lente.BLAADJES, overal(), 40, {"zaad": 5})
	strooi(["kiezel"], overal(), 8, {"op": ["aarde"]})
	na_grond(_rails)
	na_grond(_spetters)
	vast("bloesem", Vector2(4, 240), {"p": {"maat": 0.82, "zaad": 3}, "los": false, "blok": false})
	# --- de molen
	var m := v(MOLEN.x, MOLEN.y)
	zet("molen", m[0], m[1], {"los": true})
	_schaduw_en_blok("molenvorm", m[0], m[1], {}, {})
	ding("verf", "verf_", m[0], m[1], 1, {"als": "verf", "p": {"hoe": 1}, "d": 0.5, "blok": false, "schaduw": false})
	platen["verf#half"] = platen["verf#0"]
	beeldje("verf#heel", "verf_", {"hoe": 2})
	beeldje("verf#streep", "verf_", {"hoe": 3})
	ding("deur", "deur_", m[0], m[1], 1, {"als": "deur", "d": 1, "blok": false, "schaduw": false})
	platen["deur#hout"] = platen["deur#0"]
	for k in ["geel", "groen"]:
		beeldje("deur#" + k, "deur_", {"kleur": k})
		for i in [1, 2]: beeldje("deur#%s%d" % [k, i], "deur_", {"kleur": k, "haal": i})      # in drie grote halen: deur#geel1, deur#geel2, deur#geel
		beeldje("deur#%sveeg" % k, "deur_", {"kleur": k, "veeg": true})      # de vlaag van hoofdstukje 3: de natte verf waait opzij
	ding("sjaal", "sjaal_", m[0] + 3, m[1] + 12, 4, {"als": "sjaal", "y": Mod.TOP + 4, "d": 3, "ms": 260, "blok": false, "schaduw": false})
	for i in 3: beeldje("sjaalweg#%d" % i, "sjaal_", {"beeld": i + 1, "op": [20, 42, 58][i]})      # hij schiet omhoog en is weg
	ding("raam", "raam_", m[0], m[1] + 12, 4, {"als": "raam", "y": 35, "d": 2, "lus": false, "blok": false, "schaduw": false})
	ding("bordleeg", "bordje", m[0] - 3, m[1] - 1, 1, {"als": "bordleeg", "y": Mod.TOP, "d": 6, "blok": false, "schaduw": false})
	ding("wieken", "wieken_", m[0] + Mod.NAAF.x, m[1] + Mod.NAAF.z, 4, {"als": "wieken", "y": Mod.NAAF.y, "d": 8, "ms": 220, "blok": false, "schaduw": false})
	ding("ladder", "ladder_", m[0] - 1, m[1] + 20, 1, {"als": "ladder", "d": 6})
	ding("vogel", "vogeltje", m[0] + 20, m[1] + 2, 4, {"als": "vogel", "lus": false, "y": Mod.OMLOOP + 7, "d": 12, "blok": false, "schaduw": false})
	# --- de kast, of de kwast
	beeldje("niets", "niets")
	los("kast", "kast_", KAST, 2, {"lus": false})
	los("kwast", "kwast_", KAST, 1, {"lus": false})
	_schaduw_en_blok("leun", v(KAST.x, KAST.y)[0], v(KAST.x, KAST.y)[1], {"schaduw": false}, {})      # de schaduw zit in de plaat
	for k in ["geel", "groen"]: beeldje("kwast#" + k, "kwast_", {"kleur": k})
	_straks("krimpt", "krimpt_", v(KAST.x, KAST.y), {"d": 1}, {"krimpt#0": {"beeld": 0}, "krimpt#1": {"beeld": 1}, "krimpt#2": {"beeld": 2}})      # de kast wordt kleiner en kleiner, tot Das een kwast in zijn poot heeft (das@kwast)
	los("verfpot", "verfpot", Vector2(238, 292), 4, {"lus": false})
	for k in ["geel", "groen"]: beeldje("verfpot#" + k, "verfpot", {"kleur": k, "beeld": 0})
	los("sokken", "sokken_", Vector2(228, 318), 2, {"lus": false})
	# --- wat het verhaal er later bij zet
	_straks("schaduw", "schaduw_", [m[0] - 2, m[1] + 1], {"d": 8}, {"schaduw": {}, "schaduw#blaast": {"beeld": 1}})
	dingen[-1]["y"] = Mod.TOP + 1
	_straks("sok", "sok_", v(236, 306), {"d": 6}, {"sok": {"kleur": "geel"}, "sok#groen": {"kleur": "groen"}})
	_straks("stapjes", "stapjes_", v(222, 302), {"ver": true}, {"stapjes": {"kleur": "geel"}, "stapjes#groen": {"kleur": "groen"}})
	_straks("meel", "meel_", v(166, 292), {"ver": true}, {"meel": {}})
	_straks("meelpootjes", "meelpootjes_", v(168, 292), {"ver": true}, {"meelpootjes": {}})
	_straks("sjaaleind", "sjaaleind_", v(54, 262), {"ver": true}, {"sjaaleind#0": {"beeld": 0}, "sjaaleind#1": {"beeld": 1}, "sjaaleind#2": {"beeld": 2}})      # zo lang is de sjaal van het vosje: het eind ligt om de hoek van de molen
	dingen.append({"id": "wiekenhard", "plaat": "niets", "x": m[0] + Mod.NAAF.x, "z": m[1] + Mod.NAAF.z, "y": Mod.NAAF.y, "d": 8, "ver": false, "beeld": ["niets"], "ms": 65, "lus": false})      # de wieken in een vlaag: zet_beeld("wiekenhard", "wieken", true), en het ding wieken zolang weg
	_straks("storm", "storm_", v(135, 180), {"d": 400}, {"storm#0": {"beeld": 0}, "storm#1": {"beeld": 1}, "storm#2": {"beeld": 2}, "storm#3": {"beeld": 3}, "storm#4": {"beeld": 4}})      # het slot: alles wordt wit van de bloesem
	_straks("stootblok", "stootblok", [RAILS, 44], {}, {"stootblok": {}})
	_straks("wagon", "wagon_", [RAILS, WAGON], {}, {"wagon": {}, "wagon#dicht": {"dicht": true}})
	_straks("bordwagon", "bordje", [RAILS - 1, WAGON + 1], {"d": 5}, {"bordwagon": {}})      # hetzelfde bordje, maar dan boven de wagon: in hoofdstukje 5 zit het vosje op het dak, "onder het bordje"
	dingen[-1]["y"] = 26
	for i in 4: beeldje("wagonrijdt#%d" % i, "wagonrijdt_", {"beeld": i})
	_straks("kist", "kist_", v(206, 322), {}, {"kist": {"groot": true, "beeld": 3}, "kist#dicht": {"groot": true}, "kist#mutsje": {"groot": true, "beeld": 1}})
	# --- in de lucht
	los("wolk", "wolk_", WOLK, 2, {"ver": true, "ms": 1100})
	los("blaadjes", "waait", Vector2(200, 180), 4, {"p": {"sporen": [[90, -60], [96, 0], [60, 60], [100, 110]], "lang": 46}, "d": 200, "ms": 160})
	vooraan("bosje", 16, 364, {"breed": 60, "hoog": 28, "zaad": 7, "bloemen": ["klaproos", "madelief"], "n": 8})
	vooraan("bosje", 254, 364, {"breed": 58, "hoog": 28, "zaad": 21, "bloemen": ["druifje", "narcis"], "n": 8})

const WITDOEK := Color("#F3EBDD")

## Een ding dat er nog niet is: zijn plek staat klaar, en met zet_beeld("<id>", "<id>") verschijnt het. `beelden`: {plaatnaam: instellingen}.
func _straks(ding_id: String, naam: String, w: Array, op: Dictionary, beelden: Dictionary) -> void:
	for n: String in beelden: beeldje(n, naam, beelden[n])
	dingen.append({"id": ding_id, "plaat": "niets", "x": w[0], "z": w[1], "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": ["niets"], "ms": 200, "lus": false})

## De rails die achter de heuvel vandaan komen: net zo getekend als op de spoorlijn, maar dan vast in de grond.
func _rails() -> void:
	for y in range(190, 290):
		for x in range(170, b):
			if _laag[y * b + x] != GROND: continue
			var o_ := (y - O.y + (x - O.x) / 2.0) / 2.0 - RAILS
			var l := (y - O.y - (x - O.x) / 2.0) / 2.0
			if l > 42.0 or absf(o_) > 11.0: continue
			var o2 := (y + 2 - O.y + (x - O.x) / 2.0) / 2.0 - RAILS
			var k = null
			for r in [-5.6, 5.6]:
				if absf(o2 - r) < 0.55: k = Palet.STEEN[0]
				elif k == null and o2 - r >= 0.55 and o2 - r < 1.5: k = Palet.STEEN[5]
			if k == null and absf(o_) <= 9.4:
				var w := fposmod(l, 9.0)
				if w < 4.4: k = Palet.HOUT[5] if w > 3.6 or o_ > 8.6 else (Palet.HOUT[3] if Ruis.punt(floori(l / 9.0), 1, 5) > 0.4 else Palet.HOUT[3].lerp(Palet.HOUT[4], 0.5))
				elif w < 5.2 and Ruis.punt(x, y, 3) < 0.6: k = Palet.GRAS[5]
			if k != null: punt(x, y, k)

## Blauwe spetters en vier pootafdrukken van Das, op het doek en in het gras.
func _spetters() -> void:
	for i in 34:
		var x := 198 + int((Ruis.punt(i, 1, 3) - 0.5) * 78.0)
		var y := 296 + int((Ruis.punt(i, 2, 3) - 0.5) * 30.0)
		punt(x, y, Palet.BLAUW[2])
		if i % 3 == 0:
			punt(x + 1, y, Palet.BLAUW[2])
			punt(x, y + 1, Palet.BLAUW[3])
	for q in [[176, 312], [162, 306], [150, 312], [136, 305]]:
		for w in [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [-1, -2], [1, -2], [3, -2]]: punt(q[0] + w[0], q[1] + w[1], Palet.BLAUW[2], 0.85)

func maak_af() -> Image: return Lente.zuinig(super())

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	Lente.minder(self)

func bouw_boven() -> void: Lente.boven(self, [[60, 34, 50, 4], [214, 84, 40, 9]])
