# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het hunebed op de paarse hei, heel vroeg in de ochtend. De zon komt net op en er ligt nog mist. Voor het gat ligt een ronde steen; er loopt een spoor van poten naartoe, en daar houdt het op.
## In de avond brandt het vuur, er komt licht door de kieren van het hunebed, en in de grote steen licht de kras op die erin zit.
##   stenen.gd  het hunebed en de ronde steen     modellen.gd  schaapskooi, schapen, vuur, hol, spoor, mist     texturen.gd  hei en zand
## Standen (zet_beeld): `steen` "steen#ligt" "steen#wiebelt" "steen#rolt" "steen#opzij" (dan zie je het gat); `vuurkuil` "vuurkuil#uit" "vuurkuil#0" tot "#3"; `spoor` "spoor#aan" "spoor#weg"; `oogjes` "niets" "oogjes#open" "oogjes#dicht".
const K := preload("res://plekken/onderwater/kwast.gd")
const T := preload("res://plekken/hunebed/texturen.gd")
const O := Vector2i(135, 104)
const EINDER := 126
const ZON := Vector2i(178, 104)

const OCHTEND := [Color("#90AADB"), Color("#A3B5E0"), Color("#B9C1E4"), Color("#D0CCE5"), Color("#E6D3E0"), Color("#F7D7D3"), Color("#FFDEC2"), Color("#FFE8B8"), Color("#FFF1C6")]
const OCHTEND_HOGER := [Color("#6F90CC"), Color("#7C9AD2"), Color("#869FD7"), Color("#90AADB")]
const AVONDLUCHT := [Color("#232A5C"), Color("#2C336A"), Color("#383C79"), Color("#4A4787"), Color("#625494"), Color("#82669E"), Color("#AA7DA3"), Color("#D399A2"), Color("#F2B99B")]
const AVOND_HOGER := [Color("#161B42"), Color("#1A2049"), Color("#1E2552"), Color("#232A5C")]

const STEEN := Vector2(158, 260)
const VUUR := Vector2(44, 292)
const HOL := Vector2(236, 326)

static func v(px: float, py: float) -> Array: return K.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q: Array) -> Array: return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%s" % [naam, q[0]], "ms": q[1]})
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "Het hunebed", "gebied": "wild", "geluid": "wind", "avond": true,
		"vloer": vv([[26, 318], [72, 282], [128, 276], [184, 274], [202, 244], [232, 226], [258, 236], [238, 274], [200, 300], [206, 346], [30, 346]]),
		"staan": {"speler": v(112, 306) + [0], "maatje": v(160, 328) + [0], "gast": v(56, 334) + [0], "steen": v(186, 284) + [2], "vertrek": v(226, 244) + [2]},
		"uitgangen": [
			{"id": "kooi", "naar": "", "vlak": [190, 96, 72, 58], "loop": v(226, 244), "richting": "achter"},
			{"id": "pad", "naar": "", "vlak": [70, 322, 92, 38], "loop": v(112, 338), "richting": "voor"}],
		"grapjes": [
			{"id": "steen", "ding": "steen", "geluid": "bonk", "doet": b_("steen", [["wiebelt", 260], ["ligt", 200], ["wiebelt", 420]]) + [{"deeltjes": "stof"}] + b_("steen", [["ligt", 100]]),
				"derde": b_("steen", [["wiebelt", 200], ["rolt", 220], ["opzij", 1600], ["rolt", 220], ["wiebelt", 160], ["ligt", 100]]) + [{"deeltjes": "stof"}]},
			{"id": "konijnenhol", "ding": "konijnenhol", "geluid": "trippel", "doet": b_("konijnenhol", [[1, 620], [0, 260], [2, 1100], [0, 100]])},
			{"id": "vuurkuil", "ding": "vuurkuil", "geluid": "vuur", "doet": b_("vuurkuil", [[0, 160], [1, 160], [2, 160], [3, 160], [0, 160], [1, 160], [2, 160], [3, 160], [0, 160], [1, 160], ["uit", 100]])},
			{"id": "vogel", "ding": "vogel", "vlak": [124, 104, 40, 36], "geluid": "tjilp", "doet": b_("vogel", [[1, 300], [0, 140], [1, 420]]) + [{"deeltjes": "noot"}] + b_("vogel", [["op", 130], ["neer", 130], ["op", 130], ["neer", 130], [0, 100]])},
			{"id": "schapen", "ding": "schapen", "vlak": [200, 158, 66, 40], "geluid": "bee", "doet": b_("schapen", [[1, 900], [0, 200], [1, 500], [0, 100]])},
			{"id": "kras", "vlak": [134, 148, 52, 40], "geluid": "tinkel", "doet": [{"deeltjes": "ster"}]}],
		"verstop": [plekje("bij_vuur", 84, 290), plekje("voor_steen", 128, 284), plekje("bij_hol", 194, 318), plekje("vooraan", 44, 342), plekje("pad_kooi", 232, 232)],
	}

# ------------------------------------------------------------------ bouwen

func los(ding_id: String, naam: String, q: Vector2, beelden := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beelden, {"als": ding_id, "blok": false, "schaduw": false}.merged(op, true))

func standen(ding_id: String, model: String, q: Vector2, beelden: Dictionary, op := {}) -> void:
	for n in beelden: beeldje("%s#%s" % [ding_id, n], model, beelden[n])
	var w := v(q.x, q.y)
	var eerste := "%s#%s" % [ding_id, beelden.keys()[0]]
	dingen.append({"id": ding_id, "plaat": eerste, "x": w[0], "z": w[1], "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": [eerste], "ms": op.get("ms", 200), "lus": false})

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], {"schaduw": false, "blok": false, "los": false}.merged(op, true))

func _wolkjes(omlaag := 0) -> void:
	var n := avond
	for q: Array in [[62, 30, 150, 3, 0.55], [196, 46, 130, 7, 0.5], [110, 66, 170, 11, 0.6], [236, 78, 110, 5, 0.55], [30, 88, 120, 15, 0.5], [170, 96, 120, 19, 0.45]]:
		K.veeg(self, q[0], q[1] + omlaag, q[2], q[3], Color("#FFE9DC") if not n else Color("#B98AA8"), q[4])

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(OCHTEND_HOGER, BOVEN, {"avond": AVOND_HOGER})
	K.veeg(self, 80, BOVEN - 26, 150, 4, Color("#C9CDEA") if not avond else Color("#4A4787"), 0.45)
	K.veeg(self, 210, BOVEN - 58, 120, 9, Color("#B9C4E8") if not avond else Color("#3A3E7A"), 0.4)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	lucht(OCHTEND, EINDER + 2, {"avond": AVONDLUCHT})
	_wolkjes()
	if n: _maan(Vector2(206, 40))
	else: _zon_laag()
	_verte()
	# --- de grond
	grond("eigen/hei", EINDER, {"golf": 3.0})
	pad(vv([[232, 150], [240, 166], [224, 184], [236, 206], [226, 232], [204, 252]]), 6.5, "eigen/zand", {"rafel": 0.5, "rand": "eigen/kort", "randbreed": 1.4})
	vlak(ovaal(v(126, 300)[0], v(126, 300)[1], 31, 24).ruw(7.0), "eigen/zand", {"rafel": 0.6, "rand": "eigen/kort", "randbreed": 2.0})
	pad(vv([[204, 250], [168, 284], [120, 312], [112, 372]]), 17, "eigen/zand", {"rafel": 0.5, "rand": "eigen/kort", "randbreed": 1.6})
	strooi(["grasje", "dor", "steentje_a", "steentje_b"], ovaal(v(126, 300)[0], v(126, 300)[1], 34, 30), 26, {"zaad": 4})
	strooi(["heipolletje", "heipol"], ovaal(v(120, 306)[0], v(120, 306)[1], 46, 40), 30, {"zaad": 7, "op": ["eigen"]})
	na_grond(_schaduwen)
	# --- achter het hunebed
	for q: Array in [[14, 150, 30, 6.0, 3], [252, 152, 26, 5.4, 5], [262, 172, 40, 8.0, 7], [6, 176, 44, 8.6, 9]]: vast("jeneverbes", Vector2(q[0], q[1]), {"p": {"hoog": float(q[2]), "breed": q[3], "zaad": q[4]}})
	vast("schaapskooi", Vector2(224, 154), {"p": {"nacht": n}})
	los("schapen", "schapen", Vector2(232, 192), 2, {"lus": false})
	los("mist_ver", "mist", Vector2(135, 200), 4, {"ms": 900, "d": -30, "p": {"hoog": 66, "zaad": 3, "sterk": 1.5}})
	# --- het hunebed zelf
	vast("hunebed_", Vector2(0, 0), {"d": 232, "los": true, "p": {"nacht": n}})
	standen("oogjes", "oogjes", Vector2(157, 222), {"open": {}, "dicht": {"doet": "dicht"}}, {"d": 20})
	beeldje("niets", "niets")
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	standen("steen", "rolsteen", STEEN, {"ligt": {}, "wiebelt": {"stand": "wiebelt"}, "rolt": {"stand": "rolt"}, "opzij": {"stand": "opzij"}})
	beeldje("vogel#0", "vogel_", {"rot": 3})
	beeldje("vogel#1", "vogel_", {"doet": "zingt", "rot": 3})
	beeldje("vogel#op", "vogel_", {"doet": "vliegA", "rot": 3})
	beeldje("vogel#neer", "vogel_", {"doet": "vliegB", "rot": 3})
	var w := v(144, 135)
	dingen.append({"id": "vogel", "plaat": "vogel#0", "x": w[0], "z": w[1], "y": 0, "d": 200, "ver": false, "beeld": ["vogel#0"], "ms": 500, "lus": false})
	los("mist", "mist", Vector2(135, 274), 4, {"ms": 800, "d": -22, "p": {"hoog": 62, "zaad": 11, "breed": 330, "sterk": 1.35}})
	# --- vooraan
	standen("spoor", "spoor_", Vector2(120, 306), {"aan": {"pad": [[-28, 32, -60], [-14, 25, -52], [-10, 11, -30], [2, 8, -46], [5, -7, -30], [17, -9, -44], [20, -24, -30], [31, -27, -40]]}}, {"ver": true})
	platen["spoor#weg"] = platen["niets"]
	standen("vuurkuil", "vuurkuil", VUUR, {"uit": {}, "0": {"aan": 0}, "1": {"aan": 1}, "2": {"aan": 2}, "3": {"aan": 3}})
	los("konijnenhol", "hol", HOL, 3, {"lus": false})
	for q: Array in [[VUUR, 8], [HOL, 9], [STEEN, 6]]:
		var m := voxel(q[0].x, q[0].y)
		blok.append([m.x - q[1], m.y - q[1], m.x + q[1], m.y + q[1]])
	vooraan("heipol", 18, 372, {"breed": 74, "hoog": 36, "zaad": 3})
	vooraan("heipol", 232, 376, {"breed": 84, "hoog": 34, "zaad": 8})
	# --- in de avond
	tint = Vector3(0.46, 0.50, 0.80)
	lichtje(VUUR.x, 0, 0, 1)
	lichtjes.clear()
	lichtjes.append([Vector2i(int(VUUR.x), int(VUUR.y) - 12), 96, Palet.VUUR])
	lichtjes.append([Vector2i(160, 242), 52, Palet.LICHT_D])
	lichtjes.append([Vector2i(232, 146), 20, Palet.LICHT_D])

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	for d in dingen:
		if d.id == "vuurkuil": d["avond"] = "vuurkuil#0"
		if avond_ != null and d.plaat.begins_with("hunebed_"):            # in de avond komt er licht uit de kieren, en licht de kras op
			platen["hunebed_@avond"] = avond_.nachtplaat(_plaat("hunebed_", {"nacht": true}), pixel(d.x, d.z, d.y))
			d["avond"] = "hunebed_@avond"

# ------------------------------------------------------------------ lucht en verte

## De zon net boven de rand van de hei: groot, zacht, en met een brede gloed.
func _zon_laag() -> void:
	for y in range(20, EINDER + 2):
		for x in b:
			var d := Vector2(x + 0.5 - ZON.x, (y + 0.5 - ZON.y) * 1.25).length()
			if d < 12.0: punt(x, y, Color("#FFFBE4"))
			else:
				var t := clampf(1.0 - (d - 12.0) / 74.0, 0.0, 1.0)
				t = floorf(t * 5.0 + (0.5 if (x + y) % 2 else 0.0)) / 5.0
				if t > 0.0: punt(x, y, Color("#FFF0B4"), t * 0.55)

func _maan(m: Vector2) -> void:
	for y in range(int(m.y) - 40, int(m.y) + 41):
		for x in range(int(m.x) - 40, int(m.x) + 41):
			var d := Vector2(x + 0.5 - m.x, y + 0.5 - m.y).length()
			if d < 10.0: punt(x, y, Color("#FFF6DA") if Vector2(x - m.x + 3.0, y - m.y - 2.0).length() < 9.0 else Color("#EBDCC6"))
			elif d < 36.0: punt(x, y, Color("#F4DDE0"), 0.20 if d < 20.0 else 0.10)

func _verte() -> void:
	var n := avond
	# heuvels van hei, steeds dichterbij
	for laag in 3:
		var k: Color = ([Color("#DDBFDA"), Color("#CFA6CD"), Color("#BC8DC0")] if not n else [Color("#7D6AA0"), Color("#665A94"), Color("#544C86")])[laag]
		var licht: Color = ([Color("#F6D5DC"), Color("#EBBFD6"), Color("#D9A9D0")] if not n else [Color("#A583A6"), Color("#7D6AA0"), Color("#665A94")])[laag]
		for x in b:
			var top: float = EINDER - [14.0, 8.0, 2.0][laag] - 9.0 * Ruis.wolk(x + laag * 200.0, 0.0, [62.0, 46.0, 34.0][laag], 4 + laag)
			for y in range(int(top), EINDER + 6): punt(x, y, licht if y < top + 1.6 else k)
		if laag == 1:                                   # een rij bomen aan de rand
			for i in 44:
				var x0 := Ruis.heel(i, 3, 8) % 290 - 10
				if x0 > 60 and x0 < 190 and i % 3: continue
				var r := 2.0 + 2.6 * Ruis.punt(i, 4, 8)
				for y in range(-4, 5): for x in range(-5, 6): if Vector2(x, y * 1.1).length() < r + (Ruis.punt(x + i, y, 3) - 0.5): punt(x0 + x, EINDER - 13 - int(r) + y, (Color("#B08FBE") if not n else Color("#4E4A80")) if x < 1 else (Color("#C7A3C6") if not n else Color("#5D558C")))

## Zachte lange schaduwen: de zon staat laag, dus ze vallen ver naar links.
func _schaduwen() -> void:
	var s := Color("#6B5A93")
	for y in range(150, 330):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var t := 0.0
			# het hunebed: een lange zachte vlek langs zijn voet
			var af := Vector2((x - 62.0) / 100.0, (y - (203.0 + x * 0.42)) / 17.0).length() + (Ruis.vlek(x, y * 2.0, 12.0, 3) - 0.5) * 0.25
			if af < 1.0: t = maxf(t, minf(1.0, (1.0 - af) * 3.0))
			for q: Array in [[VUUR.x - 16, VUUR.y + 2, 34, 9], [HOL.x - 20, HOL.y - 1, 48, 12], [STEEN.x - 10, STEEN.y - 1, 28, 7]]:
				var d := Vector2((x - q[0]) / q[2], (y - q[1]) / q[3]).length()
				if d < 1.0: t = maxf(t, minf(1.0, (1.0 - d) * 3.0))
			if t > 0.0: punt(x, y, s, 0.40 if t > 0.6 or ((x + y) % 2 and t > 0.25) else 0.20)
