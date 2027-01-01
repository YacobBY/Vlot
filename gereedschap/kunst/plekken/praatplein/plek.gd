# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het praatplein van Praatum, laat in de middag. Links het cafe van Geit, daarnaast de klokkentoren, rechts de rivier met de zon laag erboven;
## een fontein met een steen geworden burgemeester, en rechtsvoor de oude telefooncel: het kantoortje van de speler.
## Wat er pas later is (het touw dat kapot is, de typemachine, de fles die voorbij drijft) begint als `niets`: zet_beeld("touw_kapot", "touw_kapot#0").
const Modellen := preload("modellen.gd")
const O := Vector2i(112, 150)
const KADE := -22                    ## hier eindigt het plein en begint de rivier (z)
const LANG := 1.8                    ## zoveel langer zijn de schaduwen dan gewoonlijk: de zon staat laag
const FONTEIN := [45, -5]
const ZEIL := [48, 35]
const CEL := [104, 41]
const TAFEL := [26, 60]

const DAG := [Color("#9DB6E2"), Color("#B3C2E6"), Color("#CCCCE6"), Color("#E6D3DC"), Color("#F8DBCB"), Color("#FFE2B6"), Color("#FFE9AE")]
const AVOND := [Color("#4E5499"), Color("#5E62A6"), Color("#7C73B5"), Color("#9C85BF"), Color("#C097C2"), Color("#E0A8B8"), Color("#F5BEA6")]

## Een plek op de grond in voxels, van een pixel.
static func _v(px: float, py: float) -> Array:
	var s := py - O.y
	var q := (px - O.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	# `rij1` tot `rij4`: wie er voor de cel in de rij staat; `reiger` staat bij de fontein, aan de overkant van de rij
	for q: Array in [["speler", 176, 306, 2], ["maatje", 124, 318, 0], ["geit", 74, 278, 0], ["cel", 200, 280, 0], ["toren", 158, 202, 1], ["fontein", 176, 220, 1], ["reiger", 190, 240, 3],
			["rij1", 158, 274, 0], ["rij2", 112, 272, 0], ["rij3", 66, 284, 0], ["rij4", 28, 308, 0]]:
		staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "Het praatplein", "gebied": "praatum", "binnen": false, "geluid": "markt", "avond": true,
		"vloer": [[140, 190], [170, 172], [264, 219], [264, 334], [14, 334], [14, 268], [92, 212], [116, 204]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["rij1", "rij2", "rij3", "rij4", "cel", "toren", "reiger", "fontein"],
		"uitgangen": [
			{"id": "toren", "naar": "torentrap", "vlak": [116, 140, 44, 50], "loop": _v(150, 196), "richting": "deur"},
			{"id": "straat", "naar": "praatstraat", "vlak": [0, 288, 40, 60], "loop": _v(22, 306), "richting": "links"},
			{"id": "schuur", "naar": "remise", "vlak": [232, 304, 38, 50], "loop": _v(252, 324), "richting": "rechts"}],
		"grapjes": [
			{"id": "haan", "ding": "haan", "vlak": [90, 0, 44, 40], "geluid": "zwiep", "doet": [{"beeld": "haan#1", "ms": 110}, {"beeld": "haan#2", "ms": 110}, {"beeld": "haan#3", "ms": 130}, {"beeld": "haan#0", "ms": 170}, {"beeld": "haan#1", "ms": 230}, {"beeld": "haan#0", "ms": 100}]},
			{"id": "klok", "ding": "wijzers", "geluid": "tik", "doet": [{"schud": 1}, {"beeld": "wijzers#1", "ms": 1100}, {"schud": 2}, {"beeld": "wijzers#0", "ms": 100}]},
			{"id": "fontein", "ding": "fontein", "vlak": [184, 140, 60, 66], "geluid": "plons", "doet": [{"deeltjes": "druppel"}, {"wacht": 200}, {"geluid": "plop"}, {"deeltjes": "druppel"}]},
			{"id": "zeil", "ding": "zeil", "vlak": [84, 176, 112, 84], "geluid": "doek", "doet": [{"beeld": "zeil#1", "ms": 260}, {"beeld": "zeil#0", "ms": 240}, {"beeld": "zeil#1", "ms": 320}, {"beeld": "zeil#0", "ms": 100}],
				"derde": [{"beeld": "zeil#1", "ms": 300}, {"geluid": "bel"}, {"deeltjes": "ster"}, {"beeld": "zeil#0", "ms": 100}]},
			{"id": "cel", "ding": "cel", "vlak": [210, 204, 56, 104], "geluid": "bel", "doet": [{"schud": 2}, {"deeltjes": "noot"}, {"wacht": 260}, {"schud": 2}],
				"derde": [{"schud": 2}, {"beeld": "cel#1", "ms": 1200}, {"deeltjes": "noot"}, {"beeld": "cel#0", "ms": 100}]},
			{"id": "stoelen", "ding": "stoelen", "vlak": [2, 182, 78, 86], "geluid": "tik", "doet": [{"schud": 1}]},
			{"id": "duif", "ding": "duif", "vlak": [228, 128, 40, 40], "geluid": "vleugels", "doet": [{"beeld": "duif#2", "ms": 200}, {"beeld": "duif#3", "ms": 60}, {"schuif": [40, -50], "ms": 520}, {"weg": true}, {"wacht": 1200}, {"terug": true}, {"beeld": "duif#1", "ms": 400}, {"beeld": "duif#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_toren", "x": 31, "z": 20, "y": 0, "achter": ""},
			{"id": "bij_cafe", "x": 16, "z": 42, "y": 0, "achter": ""},
			{"id": "bij_fontein", "x": 64, "z": -2, "y": 0, "achter": ""},
			{"id": "bij_cel", "x": 92, "z": 46, "y": 0, "achter": ""},
			{"id": "voor", "x": 100, "z": 88, "y": 0, "achter": ""}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#7F9CD2"), Color("#8EA9DA"), DAG[0]], BOVEN, {"avond": [Color("#343B7C"), Color("#414789"), AVOND[0]]})
	wolk(196, BOVEN - 48, 44, 5)

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg: de rivier, de overkant, en de zon die zakt
	lucht(DAG, 118, {"avond": AVOND, "zon": Vector2i(226, 72), "maan": Vector2i(226, 46)})
	wolk(196, 30, 46, 3)
	wolk(252, 52, 30, 8)
	wolk(26, 40, 40, 6)
	verte("heuvels/ver", 116, 30, {"nevel": 0.30, "zaad": 6, "schuif": 40, "nevelkleur": Color("#FBE3C8") if not avond else Color("#B493BC")})
	verte("huizen/toren", 118, 20, {"nevel": 0.10, "zaad": 14, "schuif": -20, "nevelkleur": Color("#FBDDBE") if not avond else Color("#B493BC")})
	verte("bos", 119, 8, {"zaad": 8, "schuif": 40, "kleur": Color("#9DB07E"), "nevel": 0.12, "nevelkleur": Color("#FBDDBE") if not avond else Color("#B493BC")})
	# --- de grond
	grond("gras", 116)
	vlak(vak(-60, KADE, 400, 400), "eigen/plein")
	water(veelhoek([[KADE - 10 - (KADE - 2), KADE - 2], [60, -92], [160, -92], [160, KADE - 2]]), {"diep": 8, "soort": "water/zee", "oever": ""})
	vlak(vak(-60, KADE - 2, 400, KADE + 9), "eigen/kade")
	vlak(vak(6, 24, 15, 200), "eigen/stoep")
	vlak(ovaal(FONTEIN[0], FONTEIN[1], 19.5, 19.5), "eigen/kring")
	na_grond(_avondlicht)
	# --- links het cafe, dan de toren
	zet("cafe", 6, 30, {"los": false, "p": {"om": true, "nacht": avond}})
	zet("toren", 0, 0, {"p": {"nacht": avond}})
	zet("wijzerplaat", 22.5, 10.5, {"y": Modellen.KLOK_Y, "d": 2, "los": false, "blok": false, "p": {"nacht": avond}})
	# --- langs de kade
	zet("muurtje", -4, KADE, {"p": {"lang": 110}, "los": false})
	zet("lantaarn", 18, KADE + 7, {"p": {"nacht": avond}, "los": false})
	# --- op het plein
	zet("tafeltje", TAFEL[0], TAFEL[1])
	ding("stoelen", "stoelen", TAFEL[0], TAFEL[1], 1, {"als": "stoelen"})
	_schaduw_en_blok("stoelvorm", TAFEL[0], TAFEL[1], {"schaduw": false}, {})
	ding("fontein", "fontein", FONTEIN[0], FONTEIN[1], 4, {"ms": 200})
	_schaduw_en_blok("fonteinvorm", FONTEIN[0], FONTEIN[1], {"schaduw": false}, {})
	ding("kaartjes", "kaartjes", FONTEIN[0], FONTEIN[1], 1, {"d": 0.5})
	ding("zeil", "zeil", ZEIL[0], ZEIL[1], 2, {"lus": false})
	_schaduw_en_blok("zeilvorm", ZEIL[0], ZEIL[1], {"schaduw": false, "blok": [ZEIL[0] - 15, ZEIL[1] - 9, ZEIL[0] + 15, ZEIL[1] + 11]}, {})
	ding("typemachine", "typemachine", ZEIL[0], ZEIL[1], 2, {"lus": false, "schaduw": false, "blok": false})
	ding("cel", "cel", CEL[0], CEL[1], 2, {"lus": false})
	_schaduw_en_blok("celvorm", CEL[0], CEL[1], {"schaduw": false}, {})
	ding("mussen", "mussen", 46, 76, 3, {"ms": 420, "blok": false})
	# --- aan de toren
	ding("wijzers", "wijzers", 23, 10.5, 2, {"y": Modellen.KLOK_Y, "d": 4, "lus": false, "blok": false})
	ding("touw", "touw", 7, 24, 1)
	ding("touw_kapot", "touw_kapot", 7, 24, 1)
	ding("haan", "haan", 10.5, 10.5, 4, {"y": 79, "d": 20, "lus": false, "blok": false, "schaduw": false})
	# --- wat leeft
	ding("duif", "duif", 44, KADE + 1, 2, {"y": 6, "d": 2, "ms": 1500, "blok": false})
	for k in [2, 3]: beeldje("duif#%d" % k, "duif", {"beeld": k})
	ding("bootje", "bootje", voxel(186, 124).x, voxel(186, 124).y, 2, {"ver": true, "ms": 700})
	ding("fles", "fles", voxel(240, 152).x, voxel(240, 152).y, 2, {"ver": true, "ms": 500})
	_straks("fles")
	_straks("touw_kapot")
	_straks("typemachine")
	# --- 's avonds
	lichtje(CEL[0], CEL[1], 18, 76)
	lichtje(18, KADE + 7, 33, 50)
	lichtje(12, 46, 14, 60)
	if not avond: _avondplaten()

## Tot het verhaal het zegt is dit ding er niet; zijn platen staan wel klaar.
func _straks(id_: String) -> void:
	if not platen.has("niets"): beeldje("niets", "niets")
	for d in dingen: if d.id == id_: d.merge({"plaat": "niets", "beeld": ["niets"]}, true)

## De cel geeft 's avonds zelf licht, open en dicht. Al het andere kleurt het spel zelf.
func _avondplaten() -> void:
	for d in dingen:
		if d.id == "cel":
			var bewaar := lichtjes
			lichtjes = []
			for k in 2: platen["cel#%d@avond" % k] = uitsnede(_plaat("cel", {"beeld": k, "nacht": true}), pixel(d.x, d.z, d.y))
			lichtjes = bewaar
			d["avond"] = "cel#0@avond"

## Langer dan in plekbouw.gd: de zon staat laag.
func _schaduw_en_blok(naam: String, x: float, z: float, op: Dictionary, p: Dictionary) -> void:
	super(naam, x, z, op, p)
	if op.get("ver", false) or not op.get("schaduw", true): return
	var v = _model(naam, p)
	if not v is Array: return
	var y0: float = op.get("y", 0.0)
	for q in v:
		var y: float = q["y"] + y0
		if y < 0.0: continue
		for f: float in [1.25, 1.5, LANG]:
			var xi := roundi(x + q["x"] + SCHADUW_X * f * (y + 1.0))
			var zi := roundi(z + q["z"] + SCHADUW_Z * f * (y + 1.0))
			if _in(xi, zi): _sch[_i(xi, zi)] = 1

## Laag licht: een gouden baan op het water onder de zon, en warme vlakken op de keien waar geen schaduw valt.
func _avondlicht() -> void:
	if not avond: _boomschaduw()
	for y in range(112, h):
		for x in b:
			var i := y * b + x
			if _laag[i] == WATER:
				var af := absf(x - 226.0) / (7.0 + (y - 112) * 0.22)
				if avond:
					if af < 1.0 and (y % 3 == 0) and Ruis.punt(x / 4, y, 3) < 0.6 - af * 0.4: punt(x, y, Palet.LICHT, 0.5)
				else:
					punt(x, y, Color("#FFD9A6"), 0.30)
					if af < 1.0 and y % 2 == 0 and Ruis.punt(x / 5, y, 3) < 0.75 - af * 0.5: punt(x, y, Color("#FFF3CC"), 0.85)
			elif _laag[i] == GROND and not avond and _cel[i] >= 0 and _sch[_cel[i]] == 0:
				punt(x, y, Color("#FFD48F"), 0.10)

## De schaduw van een boom die net buiten beeld staat, rechts: twee takken met bladeren, lang uitgerekt over de keien vooraan.
func _boomschaduw() -> void:
	var vorm: Array = []                                      # [midden, half lang, half breed, hoek]
	for tak: Array in [[Vector2(276, 340), Vector2(120, 347), 12], [Vector2(276, 322), Vector2(196, 313), 6]]:
		var van: Vector2 = tak[0]
		var r: Vector2 = (tak[1] - van).normalized()
		var lang: float = van.distance_to(tak[1])
		vorm.append([(van + (tak[1] as Vector2)) / 2.0, lang / 2.0, 1.3, r.angle()])
		for i in int(tak[2]):
			for kant: float in [-1.0, 1.0]:
				var t := (i + (0.5 if kant > 0.0 else 0.0) + 0.4) / float(tak[2])
				var maat := lerpf(10.0, 6.0, t)
				var a := r.rotated(kant * 0.55)
				a.y *= 0.8
				vorm.append([van.lerp(tak[1], t) + a * (maat + 1.0), maat, maat * 0.30, a.angle()])
		vorm.append([(tak[1] as Vector2) + r * 6.0, 7.0, 2.0, r.angle()])
	for y in range(290, h):
		for x in b:
			var i := y * b + x
			if _laag[i] != GROND or _cel[i] < 0 or _sch[_cel[i]] == 1: continue
			for q: Array in vorm:
				var d: Vector2 = (Vector2(x + 0.5, y + 0.5) - (q[0] as Vector2)).rotated(-float(q[3]))
				if absf(d.x) < q[1] and absf(d.y) < float(q[2]) * (1.0 - pow(absf(d.x) / float(q[1]), 2.0) * (0.0 if float(q[1]) > 20.0 else 1.0)):
					_kl[i] = Art._donker(_kl[i], Vector3(0.85, 0.84, 0.93))
					break
