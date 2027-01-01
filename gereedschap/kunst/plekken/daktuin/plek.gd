# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De daktuin: een tuin op een plat dak midden in de stad, op een heldere zomerochtend. Links een kas van oude ramen, in het midden de duiventil, de was en de schoorstenen, en daarachter alle daken.
## Het vreemde: in de badkuip groeit een tomaat zo groot als een vos. Het geheim: rechts staat een schoorsteen die geen schoorsteen is. Er zit een deurtje in, en er steekt een periscoop uit.
##   stad.gd  het uitzicht      modellen.gd  alles van blokjes      plat.gd  gieter, duiven en planten vooraan      texturen.gd  grind, latten, vetkruid
const Stad := preload("res://plekken/daktuin/stad.gd")
const Mod := preload("res://plekken/daktuin/modellen.gd")
const Weer := preload("res://plekken/gracht/weer.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")
const O := Vector2i(128, 134)
const KAS := Vector2(4, 30)
const TIL := Vector2(58, 7)
const HUISJE := Vector2(72, 38)
const BAD := Vector2(50, 92)
const LANG := 1.5
const DAG := [Color("#79B9E3"), Color("#90C7E8"), Color("#ABD5EA"), Color("#C7E2E8"), Color("#E1EBDF"), Color("#F5ECD0"), Color("#FFE4BE")]
const AVOND := [Color("#252D62"), Color("#323A72"), Color("#474984"), Color("#645B94"), Color("#8A74A2"), Color("#B890A8"), Color("#E4AFA2")]

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%s" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De daktuin", "gebied": "later", "geluid": "stad", "avond": true,
		"vloer": [v(108, 210), v(140, 188), v(178, 214), v(196, 262), v(262, 268), v(206, 300), v(196, 346), v(8, 346), v(8, 318), v(92, 290), v(104, 250)],
		"staan": {"speler": v(104, 326) + [1], "maatje": v(162, 334) + [2], "kas": v(118, 222) + [2], "til": v(172, 214) + [1], "bad": v(110, 290) + [2], "huisje": v(184, 282) + [1]},
		"eigen_zit": ["kas", "bad", "til", "huisje"],
		"uitgangen": [
			{"id": "kas", "naar": "", "vlak": [68, 156, 36, 50], "loop": v(114, 224), "richting": "deur"},
			{"id": "omlaag", "naar": "grachtenhuis", "vlak": [0, 312, 36, 46], "loop": v(24, 334), "richting": "links"}],
		"grapjes": [
			{"id": "til", "ding": "til", "vlak": [212, 84, 46, 60], "geluid": "duif", "doet": b_("til", [["open", 1300], ["dicht", 300], ["open", 900], ["dicht", 100]])},
			{"id": "tomaat", "ding": "tomaat", "vlak": [28, 214, 56, 52], "geluid": "plof", "doet": [{"schud": 2}, {"wacht": 300}, {"deeltjes": "blad"}]},
			{"id": "periscoop", "ding": "periscoop", "vlak": [176, 168, 40, 82], "geluid": "piep", "doet": b_("periscoop", [["1", 500], ["0", 700], ["3", 900], ["2", 500], ["0", 100]]),
				"derde": b_("periscoop", [["3", 1500], ["0", 200], ["1", 200], ["2", 200], ["0", 200], ["1", 200], ["3", 900], ["0", 100]])},
			{"id": "gieter", "ding": "gieter", "geluid": "water", "doet": b_("gieter", [["1", 1100], ["0", 100]])},
			{"id": "antenne", "ding": "antenne", "vlak": [106, 62, 46, 40], "geluid": "ruis", "doet": b_("antenne", [["1", 400], ["2", 700], ["1", 300], ["0", 100]])},
			{"id": "duiven", "ding": "duiven", "geluid": "vleugels", "doet": b_("duiven", [["2", 130], ["3", 130], ["2", 130], ["3", 130], ["2", 130], ["3", 200], ["1", 500], ["0", 100]])},
			{"id": "wasgoed", "ding": "wasgoed", "vlak": [146, 112, 58, 48], "geluid": "wind", "doet": b_("wasgoed", [["1", 120], ["2", 120], ["3", 120], ["0", 120], ["1", 120], ["2", 120], ["3", 120], ["0", 100]])}],
		"verstop": [
			{"id": "bij_kas", "x": v(118, 212)[0], "z": v(118, 212)[1], "y": 0, "achter": ""},
			{"id": "bij_bad", "x": v(104, 300)[0], "z": v(104, 300)[1], "y": 0, "achter": ""},
			{"id": "bij_huisje", "x": v(214, 272)[0], "z": v(214, 272)[1], "y": 0, "achter": ""},
			{"id": "vooraan", "x": v(190, 338)[0], "z": v(190, 338)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, x: float, z: float, beeld := 1, op := {}) -> void:
	ding(ding_id, naam, x, z, beeld, {"als": ding_id, "blok": false}.merged(op, true))

## Een ding met standen in plaats van nummers: de eerste staat er. Met `nacht` maakt de avond een eigen plaat.
func standen(ding_id: String, naam: String, x: float, z: float, lijst: Array, op := {}) -> void:
	for s: String in lijst: beeldje("%s#%s" % [ding_id, s], naam, {"stand": s})
	los(ding_id, naam, x, z, 1, {"p": {"stand": lijst[0]}}.merged(op, true))
	platen.erase(ding_id + "#0")
	dingen[-1].beeld = ["%s#%s" % [ding_id, lijst[0]]]
	dingen[-1].plaat = dingen[-1].beeld[0]

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#5FA4D6"), Color("#6CAEDD"), DAG[0]], BOVEN, {"avond": [Color("#171E4A"), Color("#1E2656"), AVOND[0]]})
	if not avond: Weer.wolk(self, 60, 96, 84, 5, 0)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	tint = Vector3(0.45, 0.51, 0.80)
	# --- de lucht en de stad
	lucht(DAG, 112, {"avond": AVOND, "zon": Vector2i(178, 40), "maan": Vector2i(178, 40)})
	for q: Array in [[52, 92, 90, 3, 2], [214, 94, 76, 8, 2], [84, 40, 78, 12, 1], [6, 62, 56, 6, 1], [262, 36, 60, 9, 1]]: Weer.wolk(self, q[0], q[1], q[2], q[3], q[4])
	Stad.teken(self, n)
	# --- het dak
	grond("eigen/grind", -1, {"kamer": true})
	vlak(vak(26, 41, 99, 52), "eigen/vlonder", {"rand": "eigen/schaduw", "randbreed": 1.2})
	for q: Array in [[12, 78, 18, 14], [34, 4, 26, 5], [92, 8, 30, 8], [4, 14, 6, 14], [30, 112, 16, 16], [124, 50, 20, 12], [78, 26, 12, 6]]: vlak(ovaal(q[0], q[1], q[2], q[3]).ruw(3.0), "eigen/kruid", {"rafel": 0.35})
	strooi(["madelief_klein", "klaver", "kiezel"], overal(), 26, {"zaad": 4})
	na_grond(_ochtendlicht)
	# --- de rand van het dak
	zet("rand_", 0, 0, {"los": false, "p": {"lang": 110}, "d": -20})
	zet("rand_", 0, 0, {"los": false, "p": {"lang": 110, "om": true}, "d": -20})
	for q: Array in [[20, 1, 1, 0.8], [27, 1, 2, 0.7], [74, 1, 0, 0.8], [82, 1, 3, 0.9]]: zet("pot_", q[0], q[1], {"y": 6, "los": false, "blok": false, "p": {"zaad": q[2], "maat": q[3]}})
	# --- schoorstenen, met de was ertussen
	zet("schoorsteen_", 9, 9, {"los": false, "p": {"hoog": 20, "zaad": 2}})
	los("antenne", "antenne", 9, 9, 3, {"y": 22, "d": 3, "lus": false, "schaduw": false})
	los("wasgoed", "wasgoed", 14, 7, 4, {"ms": 340, "lus": true, "d": -4})
	# --- de kas
	zet("kas_", KAS.x, KAS.y, {"los": false, "p": {"nacht": n}})
	standen("kasdeur", "kasdeur", KAS.x, KAS.y, ["dicht", "open"], {"d": 2, "schaduw": false})
	blok.append([24, 40, 27, 52])
	for q: Array in [[29, 32, 3, 1.0], [34, 34, 1, 0.8], [29, 57, 0, 1.0]]: zet("pot_", q[0], q[1], {"p": {"zaad": q[2], "maat": q[3]}})
	# --- de til
	standen("til", "til_", TIL.x, TIL.y, ["dicht", "open"])
	blok.append([TIL.x - 3, TIL.y - 3, TIL.x + 4, TIL.y + 4])
	los("duiven", "duiven", v(160, 208)[0], v(160, 208)[1], 4, {"ms": 560})
	# --- de schoorsteen die geen schoorsteen is
	zet("huisje_", HUISJE.x, HUISJE.y, {"los": true, "p": {"nacht": n}})
	los("periscoop", "periscoop", HUISJE.x, HUISJE.y, 4, {"y": 26, "d": 2, "lus": false, "schaduw": false})
	# --- de badkuipen
	zet("bad_", BAD.x, BAD.y, {"p": {"plant": "reus"}, "los": true})
	standen("tomaat", "tomaat", BAD.x, BAD.y, ["rood", "groen", "weg"], {"d": 1, "y": 0})
	zet("bad_", v(244, 318)[0], v(244, 318)[1], {"p": {"plant": "klein", "kleur": 1, "om": true}})
	los("gieter", "gieter_", v(132, 262)[0], v(132, 262)[1], 2, {"lus": false})
	blok.append([v(132, 262)[0] - 4, v(132, 262)[1] - 4, v(132, 262)[0] + 4, v(132, 262)[1] + 4])
	los("bijen", "bijen", v(240, 290)[0], v(240, 290)[1], 6, {"ms": 220, "d": 60})
	vooraan("tomaten_voor", 14, 378, {"zaad": 5, "om": true})
	# --- licht
	lichtje(24, 46, 14, 84)
	lichtje(30, 52, 0, 64)
	lichtje(HUISJE.x + 7, HUISJE.y + 2, 7, 38)
	if not n: _avondplaten()
	Kleur.minder(self)

## De kas geeft 's avonds licht, en de deur dus ook.
func _avondplaten() -> void:
	for s: String in ["dicht", "open"]: platen["kasdeur#%s@avond" % s] = _plaat("kasdeur", {"stand": s, "nacht": true})
	for d in dingen: if d.id == "kasdeur": d["avond"] = "kasdeur#dicht@avond"

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for s: String in ["dicht", "open"]: platen["kasdeur#%s@avond" % s] = avond_.nachtplaat(platen["kasdeur#%s@avond" % s], avond_.pixel(KAS.x, KAS.y))

## De zon komt net over de daken: een warme baan over het grind, en een koeler stuk waar hij nog niet is.
func _ochtendlicht() -> void:
	for y in range(134, h):
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND or _cel[i] < 0 or _sch[_cel[i]] == 1 or avond: continue
			var d := (x - 150.0) * 0.36 + (y - 250.0) * 0.5
			var baan := sin(d * 0.045 + 0.9)
			if baan > 0.15: punt(x, y, Color("#FFE0A4"), 0.20 if baan > 0.45 else (0.20 if (x + y) % 2 == 0 else 0.08))
			elif baan < -0.55: punt(x, y, Color("#B9B5D6"), 0.10)

## De zon staat nog laag: wat langere schaduwen dan in plekbouw.gd.
func _schaduw_en_blok(naam: String, x: float, z: float, op: Dictionary, p: Dictionary) -> void:
	super(naam, x, z, op, p)
	if op.get("ver", false) or not op.get("schaduw", true): return
	var vx = _model(naam, p)
	if not vx is Array: return
	var y0: float = op.get("y", 0.0)
	for q in vx:
		var y: float = q["y"] + y0
		if y < 0.0 or (int(q["x"]) + int(q["y"]) + int(q["z"])) & 1: continue
		for f: float in [1.22, LANG]:
			var xi := roundi(x + q["x"] + SCHADUW_X * f * (y + 1.0))
			var zi := roundi(z + q["z"] + SCHADUW_Z * f * (y + 1.0))
			if _in(xi, zi): _sch[_i(xi, zi)] = 1
