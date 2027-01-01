# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De bloemenwei (Los, verhaal 3, hoofdstukje 2). Rechts vooraan staat een ding met een lontje, waar een bloem hoort. Een pad gaat door het witte hek naar de
## molen op de heuvel. Van achter naar voren: lucht, heuvel met de molen, tulpenveld, het hek (schuin, langs z), de wei, en in het gras een mutsje.
const Lente := preload("res://plekken/kippenhof/lente.gd")
const Water := preload("res://texturen/water.gd")
const O := Vector2i(135, 96)

const HEK := 43                                 ## het hek loopt langs z, op deze x
const POORT := [46, 66]                         ## tussen deze z zit het poortje
const BLOEM := Vector2(196, 272)
const MUTSJE := Vector2(226, 320)
const MOLEN := Vector2(92, 82)
const VIJVER := Vector2(47, 266)

static func v(px: float, py: float) -> Array: return Lente.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return Lente.b_(naam, rij)
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De bloemenwei", "gebied": "dorp", "geluid": "wind",
		"vloer": vv([[14, 288], [64, 286], [88, 270], [92, 238], [110, 226], [136, 206], [170, 204], [262, 232], [262, 344], [14, 344]]),
		"staan": {"speler": v(106, 314) + [0], "maatje": v(160, 327) + [0], "gast": v(36, 298) + [0], "ruik": v(154, 282) + [0], "ruik2": v(242, 290) + [3], "hek": v(128, 222) + [2]},
		"uitgangen": [
			{"id": "molen", "naar": "molenberg", "vlak": [56, 112, 46, 44], "loop": v(132, 214), "richting": "achter"},
			{"id": "hof", "naar": "kippenhof", "vlak": [0, 276, 34, 62], "loop": v(24, 304), "richting": "links"}],
		"grapjes": [
			{"id": "bloem", "ding": "bloem", "vlak": [158, 162, 78, 112], "geluid": "glinster", "doet": b_("bloem", [[1, 260], [0, 200], [2, 260], [0, 100]]) + [{"deeltjes": "ster"}]},
			{"id": "mutsje", "ding": "mutsje", "vlak": [208, 296, 38, 36], "geluid": "giechel", "doet": b_("mutsje", [[1, 260], [0, 160], [1, 260], [0, 100]]) + [{"hop": 4}]},
			{"id": "hek", "ding": "hek", "vlak": [90, 160, 44, 46], "geluid": "deur", "doet": b_("hek", [[1, 300], [2, 700], [1, 260], [0, 100]])},
			{"id": "boem", "ding": "boem", "vlak": [158, 162, 78, 112], "geluid": "giechel", "doet": [{"schud": 2}, {"deeltjes": "ster"}, {"wacht": 200}, {"schud": 1}]},
			{"id": "lam", "ding": "lam", "vlak": [106, 106, 44, 46], "geluid": "schaap", "doet": b_("lam", [[3, 500], [0, 160]]) + b_("lam", [[2, 260], [0, 160]]) + [{"hop": 6}] + b_("lam", [[2, 260], [1, 900], [0, 100]]),
				"derde": [{"geluid": "schaap"}] + b_("lam", [[3, 400]]) + [{"hop": 7}] + b_("lam", [[2, 220], [0, 120]]) + [{"hop": 7}] + b_("lam", [[2, 220], [0, 120]]) + [{"hop": 7}] + b_("lam", [[2, 220], [0, 200], [3, 700], [0, 100]])},
			{"id": "sjaaltje", "ding": "sjaaltje", "vlak": [8, 170, 40, 40], "geluid": "giechel", "doet": b_("sjaaltje", [[2, 110], [3, 110], [4, 1600], [3, 200], [2, 200], [0, 100]])},      # er zit iemand achter de boom
			{"id": "vijver", "ding": "vis", "vlak": [14, 238, 68, 38], "geluid": "plonsje", "doet": b_("vis", [[0, 420], [1, 110], [2, 110], [3, 130], [4, 110], [5, 110], [6, 260], [0, 420]]),
				"derde": b_("vis", [[0, 300], [1, 110], [2, 110], [3, 130], [4, 110], [5, 110], [6, 240], [0, 500]]) + [{"geluid": "plonsje"}] + b_("vis", [[1, 110], [2, 110], [3, 240], [4, 110], [5, 110], [6, 260], [0, 420]])},
			{"id": "vogel", "ding": "vogel", "vlak": [163, 102, 36, 40], "geluid": "noot", "doet": b_("vogel", [[1, 300], [0, 160], [1, 400]]) + [{"deeltjes": "noot"}] + b_("vogel", [[2, 130], [3, 130], [2, 130], [3, 130], [0, 100]])},
			{"id": "boom", "ding": "bui", "vlak": [0, 96, 50, 72], "geluid": "blaadjes", "doet": b_("bui", range(10).map(func(i): return [i, 150]))}],
		"verstop": [plekje("bij_hek", 100, 250), plekje("achter_bloem", 224, 262, "bloem"), plekje("voor_rechts", 190, 338), plekje("voor_links", 40, 330)],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], op)

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg
	lucht("dag", 112, {"zon": Vector2i(214, 34)})
	wolk(152, 28, 48, 3)
	wolk(28, 40, 42, 6)
	wolk(184, 70, 30, 5)
	verte("bergen", 100, 28, {"nevel": 0.52, "zaad": 9, "schuif": 200})
	verte("heuvels/ver", 103, 28, {"nevel": 0.26, "zaad": 4, "schuif": 30})
	verte("heuvels/velden", 110, 26, {"zaad": 3, "nevel": 0.10, "schuif": 40})
	verte("huizen/toren", 108, 26, {"zaad": 11, "schuif": 120, "nevel": 0.10})
	verte("bos/bloesem", 113, 9, {"zaad": 7, "schuif": 10, "nevel": 0.14})
	Lente.heuveltje(self, 78, 126, 112, 46, 0.05)
	_slingerpad()
	# --- de grond
	grond("gras", 110, {"golf": 2.0})
	vlak(veelhoek(vv([[168, 114], [214, 96], [300, 84], [300, 92], [176, 152], [154, 158], [152, 136]])), "eigen/tulpen", {"rand": "gras/bos", "randbreed": 1.5, "rafel": 0.3})
	vlak(ovaal(v(222, 216)[0], v(222, 216)[1], 30, 20).ruw(6.0), "gras/bloem", {"rafel": 0.9})
	vlak(ovaal(v(54, 318)[0], v(54, 318)[1], 24, 30).ruw(6.0), "gras/bloem", {"rafel": 0.9})
	vlak(ovaal(v(200, 320)[0], v(200, 320)[1], 24, 30).ruw(6.0), "gras/wei", {"rafel": 0.9})
	pad(vv([[72, 108], [80, 122], [90, 136]]), 7, "aarde/pad", {"rafel": 0.4, "rand": "gras/wei", "randbreed": 1.0})
	pad(vv([[86, 130], [92, 142], [86, 158], [92, 176], [112, 196], [128, 216], [122, 244], [104, 270], [110, 300], [126, 330], [122, 372]]), 11, "aarde/pad", {"rafel": 0.45, "rand": "gras/wei", "randbreed": 1.4})
	var w := v(VIJVER.x, VIJVER.y)
	water(ovaal(w[0], w[1], 10.0, 12.6).ruw(2.0, 9.0), {"diep": 4, "oever": "zand", "oeverbreed": 1.3})
	Water.beweeg(self, {"id": "vijver", "ms": 400, "dicht": 46})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 170, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], overal(), 34, {"op": ["gras"], "groep": 4})
	strooi(["klaproos", "korenbloem", "madelief"], overal(), 12, {"op": ["gras"], "groep": 5, "zaad": 9})
	strooi(["tulp_roze", "tulp_geel", "tulp_rood"], ovaal(v(238, 240)[0], v(238, 240)[1], 16, 12), 10, {"op": ["gras"], "groep": 3, "zaad": 4})
	strooi(["druifje", "krokus", "krokus_wit", "narcis"], ovaal(v(36, 262)[0], v(36, 262)[1], 15, 12), 10, {"op": ["gras"], "groep": 3, "zaad": 5})
	strooi(["paardenbloem", "klokje"], overal(), 9, {"op": ["gras"], "groep": 2, "zaad": 12})
	strooi(Lente.BLAADJES, ovaal(v(16, 206)[0], v(16, 206)[1], 30, 26), 46, {})
	strooi(Lente.BLAADJES, overal(), 34, {"zaad": 5})
	strooi(["kiezel"], overal(), 8, {"op": ["aarde"]})
	# --- achter het hek
	vast("bloesem", Vector2(12, 204), {"p": {"maat": 1.16, "zaad": 5}, "los": false, "blok": false})
	vast("bloesem", Vector2(262, 108), {"p": {"maat": 0.5, "zaad": 2, "wit": true}, "los": false, "blok": false})
	los("sjaaltje", "sjaaltje_", Vector2(21, 190), 2, {"ms": 420, "blok": false, "schaduw": false})
	for i in [2, 3, 4]: beeldje("sjaaltje#%d" % i, "sjaaltje_", {"beeld": i})
	los("lam", "lam", Vector2(128, 148), 4, {"lus": false, "blok": false})
	los("molen", "verre_molen", MOLEN, 6, {"ver": true, "ms": 210})
	# --- het hek met het poortje
	for q in [[-34, POORT[0]], [POORT[1], 126]]: zet("schutting", HEK, q[0], {"p": {"lang": q[1] - q[0]}, "d": 20})
	ding("hek", "poortje", HEK, POORT[1] - 1, 3, {"als": "hek", "lus": false, "d": -10, "blok": false})
	platen["hek#dicht"] = platen["hek#0"]
	platen["hek#open"] = platen["hek#2"]
	ding("vogel", "vogeltje", HEK, 20, 4, {"als": "vogel", "lus": false, "y": 14, "d": 30, "blok": false, "schaduw": false})
	# --- de bloem, of de boem
	los("bloem", "bloem_", BLOEM, 3, {"lus": false})
	los("boem", "boem_", BLOEM, 4, {"ms": 170})
	_schaduw_en_blok("zuil", v(BLOEM.x, BLOEM.y)[0], v(BLOEM.x, BLOEM.y)[1], {}, {"hoog": 24, "r": 8.0})
	beeldje("niets", "niets")
	los("vouwt", "vouwt", BLOEM, 3, {"d": 2, "lus": false, "schaduw": false, "blok": false})      # hier wordt de boem een bloem: vouwt#0, #1, #2, en dan het ding bloem
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"], "ms": 260}, true)
	beeldje("hommel_bloem", "hommel", {"beeld": 2})
	los("hommel_bloem", "hommel", BLOEM + Vector2(-14, 0), 1, {"y": 44, "d": 4, "lus": false, "schaduw": false, "blok": false})      # de bij zit op de bloem: dan gaat het ding hommel zolang weg
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	los("knal", "knal", BLOEM, 4, {"d": 30, "lus": false})
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"], "ms": 140}, true)
	# --- de vijver: er springt een vis uit
	for q in [[-17, 0, 2.4], [16, 5, 2.4], [-7, 7, 1.6]]:
		var l := v(VIJVER.x + q[0], VIJVER.y + q[1])
		zet("lelie", l[0], l[1], {"y": -1.5, "p": {"maat": q[2]}, "schaduw": false, "spiegel": false, "blok": false, "los": false})
	vast("waterlelie", VIJVER + Vector2(-17, 1), {"schaduw": false, "spiegel": false, "blok": false, "los": false})
	los("vis", "vis", VIJVER + Vector2(3, -2), 7, {"y": -1, "lus": false, "schaduw": false, "blok": false, "spiegel": false})
	for i in 8: beeldje("zwemt#%d" % i, "zwemt", {"beeld": i})
	dingen[-1].merge({"plaat": "zwemt#0", "beeld": range(8).map(func(i: int) -> String: return "zwemt#%d" % i), "ms": 430, "lus": true}, true)      # zolang niemand tikt zwemt hij onder water
	# --- in het gras
	los("mutsje", "mutsje", MUTSJE, 2, {"lus": false, "blok": false})
	los("mutsweg", "vliegt", MUTSJE, 8, {"d": 200, "lus": false, "schaduw": false, "blok": false})      # het mutsje waait over het hek naar de molen: dan gaat het ding mutsje weg
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"], "ms": 110}, true)
	los("hommel", "hommel", Vector2(146, 246), 2, {"y": 14, "deint": 2, "ms": 90, "d": 20, "blok": false, "spiegel": false})
	beeldje("hommel#zit", "hommel", {"beeld": 2})      # hij zit: op de bloem, of op een neus
	los("vlinder", "vlinder", Vector2(232, 196), 4, {"ms": 150, "y": 4, "blok": false, "d": 20})
	# --- de wind
	los("bui", "bui", Vector2(16, 134), 1, {"als": "bui_leeg", "p": {"beeld": -1}, "lus": false, "y": 0, "d": 190, "schaduw": false, "blok": false})
	for i in 10: beeldje("bui#%d" % i, "bui", {"beeld": i, "breed": 74.0, "hoog": 50.0, "diep": 96.0})
	los("bloesem", "waait", Vector2(30, 130), 4, {"p": {"sporen": [[-40, -24], [-36, 10], [-44, 44], [-30, 84], [60, -40], [-40, 120]], "lang": 44}, "d": 200, "ms": 160})
	# --- bloemen bij elkaar: klein in de wei, groot vooraan
	for q in [[252, 214, 26, 17, ["tulp"], 6, 3], [226, 210, 18, 14, ["tulp"], 4, 8], [10, 262, 20, 15, ["druifje", "madelief"], 5, 4], [58, 244, 16, 13, ["narcis"], 4, 6], [256, 292, 24, 17, ["klaproos", "madelief"], 6, 5], [34, 322, 22, 15, ["madelief"], 5, 9]]:
		vast("bosje", Vector2(q[0], q[1]), {"p": {"breed": q[2], "hoog": q[3], "bloemen": q[4], "n": q[5], "zaad": q[6], "kop": 0.66, "zacht": true}, "blok": false, "los": false})
	# de bloem staat tussen de tulpen: twee bosjes erachter, een laag bosje voor zijn voet
	for q in [[172, 270, 24, 20, 5, 12, false], [221, 269, 24, 19, 5, 27, false], [198, 280, 34, 12, 6, 33, true]]:
		vast("bosje", Vector2(q[0], q[1]), {"p": {"breed": q[2], "hoog": q[3], "bloemen": ["tulp"], "n": q[4], "zaad": q[5], "kop": 0.72, "zacht": true}, "blok": false, "los": q[6]})
	vooraan("bosje", 18, 364, {"breed": 66, "hoog": 32, "zaad": 5, "bloemen": ["tulp", "narcis", "tulp"], "n": 9})
	vooraan("bosje", 252, 364, {"breed": 62, "hoog": 30, "zaad": 11, "bloemen": ["madelief", "klaproos", "druifje"], "n": 9})

## Het paadje tegen de heuvel op, naar de molen.
func _slingerpad() -> void:
	for y in range(82, 126):
		var t := (y - 82) / 30.0
		var m := MOLEN.x + 3 - 30.0 * sin(minf(1.0, t) * 2.3) * (1.0 - t * 0.35)
		var w := 0.9 + t * 3.8
		for x in range(floori(m - w), ceili(m + w) + 1):
			if absf(x - m) <= w: punt(x, y, Palet.ZAND[1] if absf(x - m) < w * 0.6 else Palet.ZAND[2])

func maak_af() -> Image: return Lente.zuinig(super())

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	Lente.minder(self)

func bouw_boven() -> void: Lente.boven(self, [[186, 34, 56, 4], [60, 78, 40, 9]])
