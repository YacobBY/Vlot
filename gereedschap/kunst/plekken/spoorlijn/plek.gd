# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het spoor van het dorp (Los, verhaal 3, hoofdstukje 4). De baan loopt langs z, van rechtsachter naar linksvoor. Daar liggen rails, of een lang wit spook dat languit onder de trein
## ligt en au zegt. Erachter het perron met het stationnetje, een bankje en een lantaarn; rechtsachter het sein. Uit de laatste wagon hangt het eind van een sjaal.
const Lente := preload("res://plekken/kippenhof/lente.gd")
const Mod := preload("res://plekken/spoorlijn/modellen.gd")
const Licht := preload("res://texturen/licht.gd")
const O := Vector2i(135, 96)

const X := 64                    ## het midden van de baan
const LOCO := 79                 ## het midden van de locomotief, langs z
const PERRON := 38               ## tot hier komt de voorkant van het station
const STATION := 73

static func v(px: float, py: float) -> Array: return Lente.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return Lente.b_(naam, rij)
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "Het spoor", "gebied": "dorp", "geluid": "wind", "avond": true,
		"vloer": vv([[76, 292], [150, 255], [214, 223], [262, 200], [262, 346], [14, 346], [14, 328]]),
		"staan": {"speler": v(150, 318) + [1], "maatje": v(204, 329) + [3], "vos": v(242, 298) + [3], "bij_spook": v(84, 312) + [2], "bij_wagon": v(190, 247) + [1]},
		"eigen_zit": ["bij_spook", "bij_wagon"],
		"uitgangen": [{"id": "berg", "naar": "molenberg", "vlak": [236, 236, 34, 64], "loop": v(252, 268), "richting": "rechts"}],
		"grapjes": [
			{"id": "trein", "ding": "trein", "vlak": [70, 168, 118, 84], "geluid": "toeter", "doet": [{"hop": 2}, {"deeltjes": "stof"}, {"wacht": 200}, {"hop": 2}]},
			{"id": "wagon", "ding": "wagon", "vlak": [192, 110, 76, 76], "geluid": "giechel", "doet": [{"schud": 2}, {"wacht": 300}, {"schud": 2}]},
			{"id": "sein", "ding": "sein", "vlak": [220, 48, 46, 56], "geluid": "klik", "doet": [{"beeld": "sein#groen", "ms": 900}, {"geluid": "klik"}, {"beeld": "sein#rood", "ms": 100}],
				"derde": [{"beeld": "sein#groen", "ms": 260}, {"beeld": "sein#rood", "ms": 260}, {"beeld": "sein#groen", "ms": 260}, {"geluid": "toeter"}, {"beeld": "sein#rood", "ms": 260}, {"beeld": "sein#groen", "ms": 700}, {"beeld": "sein#rood", "ms": 100}]},
			{"id": "klokje", "ding": "klokje", "vlak": [52, 124, 40, 40], "geluid": "koekoek", "doet": b_("klokje", [[1, 140], [2, 140], [3, 140], [1, 120], [2, 120], [3, 120], [0, 100]])},
			{"id": "spook", "ding": "spook", "vlak": [2, 220, 64, 70], "geluid": "plop", "doet": b_("spook", [[1, 700], [0, 300], [2, 900], [0, 100]])},
			{"id": "koffer", "ding": "koffer", "vlak": [224, 192, 40, 38], "geluid": "kwaak", "doet": b_("koffer", [[1, 700], [0, 200], [1, 400], [2, 1100], [1, 240], [0, 100]]),
				"derde": b_("koffer", [[1, 300], [2, 300]]) + [{"geluid": "kwaak"}, {"hop": 5}] + b_("koffer", [[2, 300]]) + [{"hop": 5}] + b_("koffer", [[2, 500], [1, 240], [0, 100]])}],
		"verstop": [plekje("bij_bankje", 236, 282), plekje("langs_de_baan", 190, 246), plekje("voor_links", 64, 334), plekje("voor_rechts", 216, 340)],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], op)

func bouw() -> void:
	maat(270, 360, O)
	later = ["treinrijdt", "rookring", "wagonrijdt", "smelt"]           # dit gaat naar dingen3.png: het spel vindt het daar vanzelf
	# --- ver weg
	lucht("dag", 112, {"zon": Vector2i(226, 24), "maan": Vector2i(226, 24)})
	wolk(84, 34, 46, 3)
	wolk(22, 60, 32, 6)
	verte("bergen", 100, 28, {"nevel": 0.52, "zaad": 9, "schuif": 300})
	verte("heuvels/ver", 103, 28, {"nevel": 0.26, "zaad": 7, "schuif": 90})
	verte("heuvels/velden", 110, 26, {"zaad": 3, "nevel": 0.10, "schuif": 200})
	verte("huizen/toren", 108, 26, {"zaad": 11, "schuif": 190, "nevel": 0.08})
	Lente.heuveltje(self, 166, 114, 50, 24, 0.08)
	verte("bos/bloesem", 114, 10, {"zaad": 9, "schuif": 30, "nevel": 0.12})
	# --- de grond
	grond("gras", 108, {"golf": 2.0})
	vlak(ovaal(v(228, 250)[0], v(228, 250)[1], 30, 26).ruw(6.0), "gras/bloem", {"rafel": 0.9})
	vlak(ovaal(v(60, 330)[0], v(60, 330)[1], 20, 22).ruw(5.0), "gras/bloem", {"rafel": 0.9})
	vlak(ovaal(v(150, 330)[0], v(150, 330)[1], 26, 22).ruw(6.0), "gras/wei", {"rafel": 0.9})
	vlak(vak(X - 11, -60, X + 11, 230).ruw(1.0, 7.0), "spoor/grind", {"rand": "gras/kort", "randbreed": 1.5, "rafel": 0.35})
	vlak(vak(PERRON - 24, 4, X - 13, 240), "steen/plavei", {})
	vlak(vak(X - 15, 4, X - 12, 240), "steen/tegel", {"kleur": Palet.WITHOUT[0]})
	verhoog(vak(PERRON - 24, 4, X - 12, 240), 4, 0.0, {"zij": "baksteen"})
	pad(vv([[196, 252], [208, 276], [196, 300], [160, 322], [120, 342], [96, 380]]), 11, "aarde/pad", {"rafel": 0.45, "rand": "gras/wei", "randbreed": 1.4})
	pad(vv([[206, 280], [238, 270], [290, 262]]), 10, "aarde/pad", {"rafel": 0.45, "rand": "gras/wei", "randbreed": 1.4})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 170, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], overal(), 28, {"op": ["gras"], "groep": 4})
	strooi(["tulp_roze", "tulp_geel", "narcis", "tulp_rood"], strook([[X + 15, 10], [X + 15, 70]], 5), 13, {"op": ["gras"], "groep": 3, "zaad": 4})
	strooi(["klaproos", "korenbloem"], overal(), 7, {"op": ["gras"], "groep": 4, "zaad": 9})
	strooi(Lente.BLAADJES, overal(), 40, {"zaad": 5})
	strooi(["spriet", "pol"], vak(X - 10, -20, X + 10, 130), 16, {"zaad": 21})
	# --- achter het perron
	vast("bloesem", Vector2(112, 136), {"p": {"maat": 0.74, "zaad": 3}, "los": false, "blok": false})
	vast("bloesem", Vector2(4, 156), {"p": {"maat": 0.8, "zaad": 8, "wit": true}, "los": false, "blok": false})
	# --- het perron
	zet("station", PERRON, STATION, {"y": 2, "los": false, "p": {"nacht": avond}})
	ding("klokje", "klokje_", PERRON + 3, STATION, 4, {"als": "klokje", "y": 2 + Mod.SH + 5, "ver": true, "lus": false})
	zet("lantaarn_", PERRON + 5, 12, {"y": 2, "los": false})
	ding("sein", "sein_", X - 15, -7, 1, {"als": "sein", "lus": false, "blok": false})
	platen["sein#rood"] = platen["sein#0"]
	beeldje("sein#groen", "sein_", {"groen": true})
	# --- op de baan: rails, of een spook
	ding("spoor", "spoor_", X, 64, 1, {"als": "spoor", "ver": true})
	ding("spook", "spook_", X, 64, 4, {"als": "spook", "ver": true, "lus": false})
	beeldje("niets", "niets")
	for i in 3: beeldje("smelt#%d" % i, "smelt_", {"beeld": i})
	dingen.append({"id": "smelt", "plaat": "niets", "x": X, "z": 64, "y": 0, "d": 0, "ver": true, "beeld": ["niets"], "ms": 180, "lus": false})      # het spook wordt weer een spoor: smelt#0, #1, #2, en dan het ding spoor
	# --- de trein: wie rijdt is in zijn geheel een ding, wie staat zijn er twee
	ding("wagon", "wagon_", X, LOCO + Mod.WAGON, 1, {"als": "wagon", "blok": false})
	for i in 4: beeldje("wagonrijdt#%d" % i, "wagonrijdt_", {"beeld": i, "sjaal": true})      # als hij wegrolt: zet_beeld("wagon", "wagonrijdt", true)
	ding("zak", "zak_", X + 4, LOCO + Mod.WAGON + 2, 3, {"als": "zak", "y": 8, "d": 4, "lus": false, "schaduw": false, "blok": false})
	ding("kist", "kist_", X + 3, LOCO + Mod.WAGON + 8, 4, {"als": "kist", "y": 8, "d": 2, "lus": false, "schaduw": false, "blok": false})
	ding("sjaaltje", "sjaal", X + 9, LOCO + Mod.WAGON - Mod.WH - 1, 2, {"als": "sjaaltje", "y": 12, "d": 4, "ms": 420, "blok": false})
	ding("trein", "trein_", X, LOCO, 1, {"als": "trein", "blok": false})
	ding("stoom", "stoom", X, LOCO + 11, 6, {"als": "stoom", "y": 33, "d": 6, "ms": 230, "blok": false})
	for i in 3: beeldje("rookring" + ("" if i == 0 else "#%d" % i), "rookring_", {"beeld": i})
	dingen.append({"id": "rookring", "plaat": "niets", "x": X + 2, "z": LOCO + 9, "y": 46, "d": 30, "ver": false, "beeld": ["niets"], "ms": 200, "lus": false})      # met zet_beeld("rookring", "rookring") is hij er
	ding("treinrijdt", "rijdt", X, LOCO, 4, {"als": "treinrijdt", "ms": 130, "d": 1, "blok": false})
	# --- aan onze kant: de overweg, een struik, het bankje
	los("slagboom", "slagboom_", Vector2(120, 280), 2, {"lus": false})
	platen["slagboom#dicht"] = platen["slagboom#0"]
	platen["slagboom#open"] = platen["slagboom#1"]
	los("struik", "struikje", Vector2(26, 322), 1, {"lus": false})
	vast("bank_", Vector2(226, 240), {})
	var w := v(226, 240)
	ding("koffer", "koffer_", w[0] + 3, w[1] - 6, 3, {"als": "koffer", "y": 8, "d": 8, "lus": false, "blok": false})
	ding("molen", "verre_molen", v(166, 92)[0], v(166, 92)[1], 6, {"als": "molen", "ver": true, "ms": 210})
	los("blaadjes", "waait", Vector2(100, 110), 4, {"p": {"sporen": [[-110, -40], [-110, 10], [-60, -60], [-110, 70]], "lang": 46}, "d": 200, "ms": 160})
	vooraan("bosje", 16, 364, {"breed": 62, "hoog": 28, "zaad": 16, "bloemen": ["tulp", "druifje"], "n": 8})
	vooraan("bosje", 254, 364, {"breed": 58, "hoog": 28, "zaad": 9, "bloemen": ["narcis", "madelief", "klaproos"], "n": 8})
	# --- 's avonds
	lichtje(PERRON + 5, 12, 34, 54)
	lichtje(PERRON + 8, 12, 0, 62)
	lichtje(PERRON + 2, STATION, 30, 34)
	for z in [STATION - 11, STATION + 11]: lichtje(PERRON + 3, z, 14, 30)
	lichtje(X, LOCO + 22, 22, 40)
	if not avond:
		for i in 4: _avondplaat("spook#%d" % i, platen["spook#%d" % i], 0.52)
		_avondplaat("sein#0", platen["sein#0"], 0.0, [Palet.ROOD[2]])
		_avondplaat("sein#rood", platen["sein#0"], 0.0, [Palet.ROOD[2]])
		_avondplaat("sein#groen", platen["sein#groen"], 0.0, [Color("#6CCB8A")])
		_avondplaat("trein#0", _plaat("trein_", {"nacht": true}))
		for i in 4: _avondplaat("treinrijdt#%d" % i, _plaat("rijdt", {"beeld": i, "nacht": true}))

## Avondplaten voor wat zelf licht geeft of in het donker wit blijft. Het spel neemt voor elk beeldje vanzelf <plaat>@avond.
## `hoe` 0 = gewoon donker (de ramen branden), 0,5 = maar half zo donker. `aan`: kleuren van lampen die helder blijven.
func _avondplaat(naam: String, bron: Art.Plaat, hoe := 0.0, aan: Array = []) -> void:
	var d: Dictionary = dingen.filter(func(q: Dictionary) -> bool: return naam in q.beeld or naam.begins_with(q.id + "#"))[0]
	var alle := lichtjes
	lichtjes = []                                       # zonder lantaarn erop: dat scheelt honderd kleuren
	var q := uitsnede(bron, pixel(d.x, d.z, d.y))
	lichtjes = alle
	var helder := aan.map(func(k: Color) -> int: return Art._donker(Art.rgb(k), Art.P_RECHTS))
	if hoe > 0.0 or not helder.is_empty():
		for y in q.img.get_height(): for x in q.img.get_width():
			var c := bron.img.get_pixel(x, y)
			if c.a == 0.0: continue
			if helder.has(Art.rgb(c)) and y > 30: q.img.set_pixel(x, y, c.lightened(0.18))
			elif hoe > 0.0: q.img.set_pixel(x, y, q.img.get_pixel(x, y).lerp(c, hoe))
	platen[naam + "@avond"] = q
	if naam == d.plaat: d["avond"] = naam + "@avond"

func maak_af() -> Image: return Lente.zuinig(super())

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	Lente.minder(self)

func bouw_boven() -> void: Lente.boven(self, [[196, 34, 50, 4], [60, 80, 40, 9]])
