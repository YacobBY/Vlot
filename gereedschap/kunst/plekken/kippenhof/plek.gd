# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het erf van Kip (Los, verhaal 3, hoofdstukje 1). Links het hok met zijn trapje, rechts de grote berg: een hoop stro waar een nest hoort. Uit het stro loopt een spoor
## van heel kleine pootjes, en midden op het erf houdt dat zomaar op. Van achter naar voren: lucht, het dorp met de molen, de wei, de ren in een hoek, het erf van zand.
const Lente := preload("res://plekken/kippenhof/lente.gd")
const O := Vector2i(135, 96)

const HOK := [37, 67]                           ## in voxels
const HOEK := [18, 10]                          ## de hoek van de ren
const BERG := Vector2(197, 234)                 ## de rest in pixels
const BERGTOP := 12                             ## zo hoog zit Kip (voxels)

static func v(px: float, py: float) -> Array: return Lente.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return Lente.b_(naam, rij)
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "Het erf van Kip", "gebied": "dorp", "geluid": "wind",
		"vloer": vv([[14, 286], [60, 262], [104, 262], [140, 240], [152, 262], [196, 276], [238, 262], [262, 262], [262, 344], [14, 344]]),
		"staan": {"speler": v(64, 312) + [1], "maatje": v(170, 324) + [3], "vos": v(222, 302) + [3], "kip": v(BERG.x, BERG.y) + [3, BERGTOP, 8]},
		"eigen_zit": ["kip"],
		"uitgangen": [{"id": "wei", "naar": "lentewei", "vlak": [236, 262, 34, 62], "loop": v(250, 290), "richting": "rechts"}],
		"grapjes": [
			{"id": "deurtje", "ding": "deurtje", "vlak": [80, 166, 38, 40], "geluid": "deur", "doet": b_("deurtje", [[1, 900], [0, 260], [1, 400], [2, 900], [1, 260], [0, 100]])},
			{"id": "ton", "ding": "ton", "vlak": [4, 196, 50, 60], "geluid": "plop", "doet": b_("ton", [[1, 700], [0, 200], [1, 300], [2, 600], [3, 260], [2, 200], [3, 260], [2, 500], [1, 200], [0, 100]]),
				"derde": b_("ton", [[1, 300], [2, 300]]) + [{"geluid": "piep"}, {"hop": 4}] + b_("ton", [[3, 300]]) + [{"hop": 4}] + b_("ton", [[2, 260], [3, 500], [1, 200], [0, 100]])},
			{"id": "kuiken", "ding": "kuiken", "vlak": [104, 236, 36, 36], "geluid": "piep", "doet": b_("kuiken", [[3, 260], [0, 120], [3, 260]]) + [{"hop": 5}] + b_("kuiken", [[2, 200], [0, 200], [1, 260], [0, 160], [1, 260], [0, 100]]),
				"derde": b_("kuiken", [[3, 200]]) + [{"schuif": [8, 4], "ms": 260}] + b_("kuiken", [[2, 160]]) + [{"schuif": [8, 4], "ms": 260}] + b_("kuiken", [[1, 300], [3, 400], [2, 160]]) + [{"schuif": [-16, -8], "ms": 500}] + b_("kuiken", [[0, 100]])},
			{"id": "windhaan", "ding": "windhaan", "vlak": [34, 72, 40, 40], "geluid": "haan_kraait", "doet": b_("windhaan", [[1, 90], [2, 90], [3, 90], [2, 90], [1, 90], [0, 90], [1, 90], [2, 90], [3, 90], [2, 90], [1, 90], [0, 200], [4, 900], [0, 100]])},
			{"id": "boom", "ding": "bui", "vlak": [200, 54, 66, 68], "geluid": "blaadjes", "doet": b_("bui", range(10).map(func(i): return [i, 150]))},
			{"id": "stro", "ding": "stro", "vlak": [146, 190, 82, 62], "geluid": "poef", "doet": [{"schud": 1}, {"deeltjes": "stof"}, {"wacht": 300}, {"schud": 1}]},
			{"id": "drinkbak", "ding": "drinkbak", "vlak": [232, 166, 36, 36], "geluid": "druppel", "doet": [{"schud": 1}, {"deeltjes": "druppel"}]}],
		"verstop": [plekje("bij_ton", 46, 268), plekje("onder_trapje", 120, 250), plekje("voor_berg", 196, 282), plekje("vooraan", 176, 336)],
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
	lucht("dag", 112, {"zon": Vector2i(150, 30)})
	wolk(212, 30, 50, 3)
	wolk(40, 42, 40, 6)
	wolk(112, 66, 28, 5)
	verte("bergen", 100, 30, {"nevel": 0.52, "zaad": 9, "schuif": 120})
	verte("heuvels/ver", 102, 28, {"nevel": 0.26, "zaad": 14, "schuif": 60})
	verte("heuvels/velden", 110, 30, {"zaad": 8, "nevel": 0.08, "schuif": 150})
	verte("huizen/toren", 107, 28, {"zaad": 11, "schuif": 70, "nevel": 0.06})
	Lente.heuveltje(self, 100, 110, 46, 15)
	verte("bos/bloesem", 113, 12, {"zaad": 5, "schuif": 60, "nevel": 0.14})
	# --- de grond
	grond("gras", 106, {"golf": 3.0})
	vlak(ovaal(v(250, 150)[0], v(250, 150)[1], 30, 24).ruw(5.0), "gras/bloem", {"rafel": 0.9})
	vlak(vak(HOEK[0] + 1, HOEK[1] + 1, 200, 200), "gras/kort", {"rafel": 0.3})
	var erf := samen(samen(ovaal(66, 58, 40, 33), ovaal(v(150, 296)[0], v(150, 296)[1], 36, 27)), strook(vv([[170, 290], [230, 298], [300, 316]]), 17)).ruw(4.0, 12.0, 4)
	vlak(erf, "aarde/pad", {"rand": "gras/wei", "randbreed": 1.8, "rafel": 0.45})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 170, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein", "boterbloem"], overal(), 26, {"op": ["gras"], "groep": 4})
	strooi(Lente.BLAADJES, ovaal(v(232, 160)[0], v(232, 160)[1], 34, 26), 46, {})
	strooi(Lente.BLAADJES, overal(), 30, {"zaad": 5})
	strooi(["hooi_l", "hooi_r", "hooi_d", "halm_licht", "halm_l"], ovaal(v(BERG.x, BERG.y)[0], v(BERG.x, BERG.y)[1], 27, 27), 50, {})
	strooi(["hooi_l", "hooi_r", "halm_r"], ovaal(HOK[0] + 24, HOK[1] + 4, 16, 12), 26, {})
	strooi(["kiezel", "steentje"], erf, 12, {"op": ["aarde"]})
	# --- achter de ren
	vast("bloesem", Vector2(238, 156), {"p": {"maat": 1.06, "zaad": 3}, "los": false, "blok": false})
	vast("bloesem", Vector2(16, 166), {"p": {"maat": 0.72, "zaad": 8, "wit": true}, "los": false, "blok": false})
	# --- de ren, in een hoek
	zet("ren", HOEK[0], HOEK[1], {"p": {"lang": 75}, "los": false, "d": 40})
	zet("ren", HOEK[0], HOEK[1], {"p": {"lang": 75, "om": true}, "los": false})
	for i in 75:
		if i % 15 < 2:
			for h_ in 7:
				_schaduwvlek(HOEK[0] + i, HOEK[1] + 2 + h_)
				_schaduwvlek(HOEK[0] + h_ / 3, HOEK[1] + i + h_)
	for q in [[[142, 142], 9, 5], [[176, 150], 10, 7], [[214, 172], 9, 9], [[252, 192], 8, 4]]:
		var w0 := v(q[0][0], q[0][1])
		strooi(["narcis", "tulp_geel", "narcis", "tulp_roze", "druifje", "krokus"], strook([[w0[0] - 7, w0[1]], [w0[0] + 7, w0[1]]], 6), q[1], {"zaad": q[2], "op": ["gras"]})
	# --- het hok
	zet("hok", HOK[0], HOK[1], {})
	ding("deurtje", "deurtje", HOK[0], HOK[1], 4, {"lus": false, "d": 1, "blok": false, "schaduw": false})
	platen["deurtje#dicht"] = platen["deurtje#0"]
	platen["deurtje#open"] = platen["deurtje#3"]
	ding("windhaan", "windhaan", HOK[0] - 11, HOK[1], 5, {"y": 36, "lus": false, "d": 2})
	for d in dingen: if d.id == "windhaan": d.merge({"beeld": ["windhaan#0", "windhaan#0", "windhaan#0", "windhaan#1", "windhaan#0", "windhaan#1", "windhaan#0"], "ms": 420, "lus": true}, true)
	los("ton", "ton_", Vector2(30, 244), 4, {"lus": false})
	_schaduw_en_blok("tonvorm", v(30, 244)[0], v(30, 244)[1], {}, {})
	# --- de grote berg: een hoop stro, of een nest
	var w := v(BERG.x, BERG.y)
	ding("stro", "hoop", w[0], w[1], 1, {"als": "stro", "lus": false})
	ding("nest", "nest", w[0], w[1], 1, {"lus": false})
	beeldje("niets", "niets")
	for i in 3: beeldje("wordtnest#%d" % i, "wordt", {"beeld": i})
	dingen.append({"id": "wordtnest", "plaat": "niets", "x": w[0], "z": w[1], "y": 0, "d": 1, "ver": false, "beeld": ["niets"], "ms": 170, "lus": false})      # van stro naar nest: wordtnest#0, #1, #2
	ding("ei", "ei", w[0], w[1], 3, {"y": 8, "d": 6, "lus": false})
	los("pootjes", "pootjes", Vector2(176, 268), 1, {"lus": false, "ver": true})
	# --- op het erf
	los("emmer", "emmer_", Vector2(82, 250), 1, {"lus": false, "p": {"vol": true}})
	los("emmer_leeg", "emmer_", Vector2(82, 250), 1, {"lus": false, "p": {"vol": false}, "schaduw": false, "blok": false})
	los("kuiken", "kuiken", Vector2(124, 258), 4, {"lus": false, "blok": false})
	los("drinkbak", "drinkbak", Vector2(238, 194), 1, {"lus": false})
	los("molen", "verre_molen", Vector2(100, 97), 6, {"ver": true, "ms": 210})
	los("bui", "bui", Vector2(238, 98), 1, {"als": "bui_leeg", "p": {"beeld": -1}, "lus": false, "y": 0, "d": 190, "schaduw": false, "blok": false})
	for i in 10: beeldje("bui#%d" % i, "bui", {"beeld": i, "breed": 72.0, "hoog": 44.0, "diep": 86.0})
	los("blaadjes", "waait", Vector2(238, 110), 4, {"p": {"sporen": [[-14, -14], [6, 4], [-26, 14], [20, -30]]}, "ver": false, "d": 200, "ms": 170})
	# --- helemaal vooraan
	vooraan("bosje", 16, 364, {"breed": 60, "hoog": 28, "zaad": 3, "bloemen": ["narcis", "madelief"], "n": 8})
	vooraan("bosje", 254, 364, {"breed": 58, "hoog": 27, "zaad": 14, "bloemen": ["madelief", "tulp"], "n": 7})

func _schaduwvlek(x: float, z: float) -> void:
	if _in(roundi(x), roundi(z)): _sch[_i(roundi(x), roundi(z))] = 1

func maak_af() -> Image: return Lente.zuinig(super())

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	Lente.minder(self)

func bouw_boven() -> void: Lente.boven(self, [[70, 36, 56, 4], [206, 76, 40, 9]])
