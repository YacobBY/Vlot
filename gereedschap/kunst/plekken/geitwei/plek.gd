# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De wei van Geit (Hup): een lange waslijn tussen twee scheve palen, met zes plekken om iets op te hangen. Achter de lijn is vooral lucht, zodat je goed ziet wat er hangt.
## Uit het hek, het dak van het hok en het laken heeft Geit een hap genomen. Waar alles staat: maten.gd.
const M := preload("res://plekken/geitwei/maten.gd")

## Wie waar hangt als je de plek opent; het spel verhangt ze. `vent` en `vest` hangen op dezelfde plek.
const WAS := {"sok": 0, "rok": 1, "muts": 2, "laken": 3, "vest": 4, "vent": 4, "blok": 5}

static func heel(px: float, py: float) -> Array: return M.v(px, py).map(func(q): return roundi(q))
static func vv(l: Array) -> Array: return l.map(func(q): return heel(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var staan := {"speler": heel(150, 326) + [1], "maatje": heel(92, 322) + [0], "geit": heel(166, 262) + [3], "geit_hok": heel(112, 288) + [0], "haas": heel(206, 322) + [2]}
	for i in 6: staan["hang%d" % (i + 1)] = M.v(M.HANG[i], roundi(M.lijn_y(M.HANG[i]))) + [0]        # [x, z] van de pixel waar de was hangt
	return {
		"naam": "De wei van Geit", "gebied": "dorp", "geluid": "wind", "avond": false,
		"vloer": vv([[100, 268], [112, 244], [214, 244], [262, 262], [262, 346], [14, 346], [14, 330], [90, 314]]),
		"staan": staan, "eigen_zit": ["hang1", "hang2", "hang3", "hang4", "hang5", "hang6", "geit_hok", "haas"],
		"uitgangen": [{"id": "weggetje", "naar": "beekweg", "vlak": [0, 318, 40, 40], "loop": heel(30, 336), "richting": "links"}],
		"grapjes": [
			{"id": "hek", "ding": "hek", "vlak": [146, 176, 46, 40], "geluid": "hap", "doet": [{"schud": 2}, {"deeltjes": "kruimel"}, {"wacht": 200}, {"schud": 1}]},
			{"id": "vogel", "ding": "vogel", "vlak": [228, 64, 40, 36], "geluid": "noot", "doet": b_("vogel", [[1, 300], [2, 260], [1, 160], [2, 420]]) + [{"deeltjes": "noot"}] + b_("vogel", [[3, 120], [4, 120], [3, 120], [4, 120], [0, 100]])},
			{"id": "hooi", "ding": "hooi", "vlak": [190, 274, 78, 54], "geluid": "blaadjes", "doet": [{"schud": 2}] + b_("hooi", [[1, 800], [0, 300], [1, 300], [2, 1400], [1, 200], [0, 100]])},
			{"id": "hok", "ding": "hok", "geluid": "deur", "doet": [{"schud": 2}, {"deeltjes": "stof"}, {"wacht": 300}, {"schud": 1}]},
			{"id": "mand", "ding": "mand", "vlak": [184, 224, 44, 46], "geluid": "plof", "doet": [{"hop": 7}, {"hop": 4}, {"deeltjes": "stof"}]}],
		"verstop": [
			{"id": "achter_hok", "x": heel(100, 272)[0], "z": heel(100, 272)[1], "y": 0, "achter": "hok"},
			{"id": "achter_hooi", "x": heel(212, 276)[0], "z": heel(212, 276)[1], "y": 0, "achter": "hooi"},
			{"id": "bij_mand", "x": heel(190, 252)[0], "z": heel(190, 252)[1], "y": 0, "achter": "mand"},
			{"id": "in_gras", "x": heel(40, 336)[0], "z": heel(40, 336)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := heel(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := heel(q.x, q.y)
	zet(naam, w[0], w[1], op)

const BLAUW := [Color("#86C2EE"), Color("#93CAF0"), Color("#A2D2F2"), Color("#B3DBF4"), Color("#C6E4F5"), Color("#DAEDF1"), Color("#EDF3E4")]

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [BLAUW[0], Color("#7ABAEB"), Color("#6EB1E7"), Color("#63A8E2")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 38.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	wolk(190, BOVEN - 30, 54, 6)
	wolk(60, BOVEN - 72, 38, 3)

func bouw() -> void:
	maat(270, 360, M.O)
	# --- een grote lucht
	lucht(BLAUW, 160, {"zon": Vector2i(206, 34)})
	wolk(64, 40, 56, 2)
	wolk(150, 72, 34, 7)
	wolk(262, 84, 30, 4)
	verte("heuvels/ver", 150, 24, {"nevel": 0.34, "zaad": 11, "schuif": 30})
	verte("heuvels/velden", 160, 20, {"nevel": 0.10, "zaad": 7, "schuif": 120})
	# --- de wei
	grond("gras", 156, {"golf": 3.0, "zij": "gras"})
	vlak(ovaal(heel(206, 190)[0], heel(206, 190)[1], 40, 22).ruw(6.0), "gras/wei", {"rafel": 0.9})
	vlak(ovaal(heel(60, 186)[0], heel(60, 186)[1], 26, 16).ruw(5.0), "gras/wei", {"rafel": 0.9})
	pad([heel(-30, 346), heel(40, 330), heel(96, 312), heel(132, 292), heel(150, 268)], 13, "aarde/pad", {"rafel": 0.5, "rand": "gras/wei", "randbreed": 1.4})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 190, {"op": ["gras"]})
	strooi(["madelief", "madelief_klein"], overal(), 20, {"op": ["gras"], "groep": 4})
	strooi(["klaver", "boterbloem"], overal(), 16, {"op": ["gras"], "groep": 3, "zaad": 6})
	strooi(["hooi_l", "hooi_r", "hooi_d", "hooi_e"], ovaal(heel(226, 300)[0], heel(226, 300)[1], 24, 18), 34, {})
	strooi(["hooi_l", "hooi_r", "hooi_d"], ovaal(heel(96, 300)[0], heel(96, 300)[1], 12, 10), 14, {})
	strooi(["kiezel"], overal(), 8, {"op": ["aarde"]})
	# --- achter de lijn
	vast("loofboom", Vector2(16, 178), {"p": {"zaad": 5, "maat": 0.42}, "los": false, "blok": false})
	vast("struik", Vector2(38, 184), {"p": {"zaad": 3, "maat": 0.5}, "los": false, "blok": false})
	ding("hek", "hek_", 0, 0, 1, {"y": 0, "d": 212 - M.O.y, "blok": false, "schaduw": false})
	for x in range(-4, 280, 10): schaduw(Vector2(x, M.hek_y(x)), Vector3(0, 11, 0), 1.0)
	# --- de palen en de lijn
	for i in 2:
		var voet: Vector2 = M.PALEN[i]
		var top: Vector2 = [M.LINKS, M.RECHTS][i] - voet - Vector2(0, 9)
		vast("paal_", voet, {"p": {"top": top, "kant": 1.0 if i == 0 else -1.0}, "blok": false})
		schaduw(voet, Vector3(top.x / 4.0, -top.y / 2.0 * 0.5, -top.x / 4.0), 1.4)
		var w := heel(voet.x, voet.y)
		blok.append([w[0] - 2, w[1] - 2, w[0] + 2, w[1] + 2])
	ding("lijn", "lijn", 0, 0, 4, {"y": 0, "d": 240 - M.O.y, "ms": 380, "blok": false, "schaduw": false})
	for wat: String in WAS:
		var i: int = WAS[wat]
		var y := roundi(M.lijn_y(M.HANG[i]))
		var w := M.v(M.HANG[i], y)
		ding(wat, "was", w[0], w[1], 3 if wat == "vent" else 4, {"als": wat, "p": {"wat": wat}, "y": 0, "d": 242 - y, "ms": 380 if wat != "vent" else 260, "blok": false, "schaduw": false})
	los("vogel", "vogel", M.RECHTS + Vector2(3, -2), 5, {"lus": false, "d": 150, "blok": false, "schaduw": false, "y": 0})
	# --- om de wei
	los("hok", "hok_", Vector2(56, 290), 1, {})
	_egaal(platen["hok#0"].img, Color("#54424C"))
	los("hooi", "hooi_", Vector2(232, 306), 3, {"lus": false})
	schaduw(Vector2(232, 306), Vector3(0, 7, 0), 9.0)
	los("mand", "mand_", Vector2(206, 256), 1, {})
	los("vlinder", "vlinder", Vector2(118, 236), 4, {"ms": 140, "blok": false, "schaduw": false, "y": 0, "d": 30})
	# --- vooraan
	vooraan("pol", 14, 362, {"breed": 34, "hoog": 28, "zaad": 5, "bloem": Palet.BLAUW})
	vooraan("pol", 254, 362, {"breed": 36, "hoog": 30, "zaad": 9, "bloem": Palet.GEEL})

## De schaduw op het gras van iets dat plat getekend is.
func schaduw(q: Vector2, naar: Vector3, r: float) -> void:
	var w := heel(q.x, q.y)
	_schaduw_en_blok("zuil", w[0], w[1], {"blok": false}, {"naar": naar, "r": r})

## Het hok staat scheef, en dan komen er in het donker van de ingang lichte richeltjes: die worden weer donker.
func _egaal(img: Image, donker: Color) -> void:
	var k := Art.rgb(donker)
	var top := Art._licht(k, Art.P_TOP)
	var rand := Art._licht(top, Art.P_RAND)
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0 and Art.rgb(img.get_pixel(x, y)) in [top, rand]: img.set_pixel(x, y, Color.hex((Art._donker(k, Art.P_RECHTS) << 8) | 255))
