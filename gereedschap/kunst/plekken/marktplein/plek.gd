# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het marktplein van Monding, 's ochtends, en in de avond met licht uit de ramen en de kiosk. Hier zie je wat de stad gelooft: wat er in de krant staat, staat de volgende dag op dit plein.
## Links de huizen en de bakker, in het midden de kiosk op zijn windroos van keien, achterin een schip aan de kade, rechts het havenkantoor (bovenin zit het weerkamertje).
##   texturen.gd  keien, kade, water      modellen.gd  al het andere      duif.gd  de duiven      lucht, gevels en meeuw komen van plekken/gracht/
## Standen (zet_beeld): `kiosk` "kiosk#vol", "kiosk#leeg", "kiosk#dicht"; `kranten` "kranten#hoog", "kranten#laag"; `luiken` "luiken#open", "luiken#dicht".
## Wat er pas is als het verhaal het zegt begint als `niets`: `plankenervoor` ("plankenervoor#0"), `spandoek` ("spandoek#0") `slingers` ("slingers#0" en "#1": feest) en `vrijedag` ("vrijedag#0": ligstoelen en een parasol, als de voorpagina leeg was). `krantje` is wie er in de kiosk de krant leest: weg bij leeg en dicht.
const Weer := preload("res://plekken/gracht/weer.gd")
const Mod := preload("res://plekken/marktplein/modellen.gd")
const Water := preload("res://texturen/water.gd")

const O := Vector2i(128, 108)
const KIOSK := Vector2(49, 35)
const KADE := -9                   ## hier houdt het plein op (z), en begint de haven
const DIEP := 18
const HUIS := 6                    ## waar de rij huizen begint, langs z
const BAKKER := HUIS + 24
const SCHIP := Vector2(9, -19)
const KANTOOR := Vector2(61, 0)
const VIS := Vector2(47, 99)
const STAPEL := Vector2(67, 53)

func gegevens() -> Dictionary:
	return {
		"naam": "Het marktplein", "gebied": "monding", "geluid": "markt", "avond": true,
		"vloer": [[12, 4], [40, 2], [68, 16], [100, 18], [124, 66], [124, 108], [96, 128], [66, 124], [60, 84], [40, 80], [12, 62]],
		# het maatje is Enzo: hij hangt aan het haakje links onder de dakrand van de kiosk (zijn poten zitten 56 pixels boven zijn voetpunt); `naast` is voor iemand die loopt. [x, z, kijkt, hoog]
		"staan": {"speler": [90, 93, 2], "maatje": [44, 55, 0], "naast": [66, 104, 0], "krantenjongen": [67, 53, 0, 16], "gast": [88, 62, 3], "rij1": [52, 62, 1], "rij2": [52, 78, 1], "bakker": [14, 46, 0], "kraam1": [64, 97, 2], "kraam2": [101, 72, 1], "kade": [26, 2, 1], "bank": [12, 18, 0]},
		"eigen_zit": ["maatje", "naast", "krantenjongen", "rij1", "rij2", "kraam1", "kraam2", "bank", "bakker", "kade"],
		"uitgangen": [
			{"id": "gracht", "naar": "gracht", "vlak": [0, 300, 36, 60], "loop": [72, 120], "richting": "links"},
			{"id": "redactie", "naar": "redactie", "vlak": [234, 300, 36, 60], "loop": [120, 72], "richting": "rechts"},
			{"id": "weerkamer", "naar": "weerkamer", "vlak": [214, 126, 40, 56], "loop": [56, 16], "richting": "deur"}],
		"grapjes": [
			{"id": "kiosk", "ding": "krantje", "vlak": [110, 168, 46, 42], "geluid": "papier", "doet": [{"beeld": "krantje#1", "ms": 420}, {"beeld": "krantje#2", "ms": 800}, {"beeld": "krantje#3", "ms": 260}, {"beeld": "krantje#2", "ms": 500}, {"beeld": "krantje#1", "ms": 260}, {"beeld": "krantje#0", "ms": 100}],
				"derde": [{"wacht": 300}, {"beeld": "krantje#4", "ms": 600}, {"beeld": "krantje#5", "ms": 500}, {"beeld": "krantje#4", "ms": 500}, {"beeld": "krantje#5", "ms": 700}, {"geluid": "papier"}, {"beeld": "krantje#0", "ms": 100}]},
			{"id": "meeuw", "ding": "meeuw", "vlak": [14, 148, 42, 38], "geluid": "krijs",
				"doet": [{"beeld": "meeuw#kijk", "ms": 600}, {"beeld": "meeuw#vliegA", "schuif": [10, 12], "ms": 170}, {"beeld": "meeuw#vliegB", "schuif": [12, 20], "ms": 170}, {"geluid": "hap"}, {"beeld": "meeuw#visA", "schuif": [-4, -12], "ms": 190}, {"beeld": "meeuw#visB", "schuif": [-12, -14], "ms": 190},
					{"beeld": "meeuw#visA", "schuif": [-6, -6], "ms": 190}, {"terug": true}, {"beeld": "meeuw#vis", "ms": 1100}, {"beeld": "meeuw#rust", "ms": 100}]},
			{"id": "duiven", "ding": "duiven", "geluid": "vleugels", "doet": [{"beeld": "duiven#2", "ms": 150}, {"beeld": "duiven#3", "schuif": [6, -14], "ms": 150}, {"beeld": "duiven#2", "schuif": [8, -18], "ms": 150}, {"beeld": "duiven#3", "schuif": [4, -8], "ms": 180}, {"beeld": "duiven#2", "schuif": [-8, 18], "ms": 180}, {"terug": true}, {"beeld": "duiven#1", "ms": 300}, {"beeld": "duiven#0", "ms": 100}]},
			{"id": "krakeling", "ding": "krakeling", "vlak": [24, 40, 40, 38], "geluid": "piep", "doet": [{"beeld": "krakeling#1", "ms": 220}, {"beeld": "krakeling#0", "ms": 160}, {"beeld": "krakeling#2", "ms": 220}, {"beeld": "krakeling#0", "ms": 160}, {"beeld": "krakeling#1", "ms": 260}, {"deeltjes": "kruimel"}, {"beeld": "krakeling#0", "ms": 100}]},
			{"id": "emmer", "ding": "emmer", "vlak": [62, 228, 36, 38], "geluid": "plop", "doet": [{"beeld": "emmer#1", "ms": 260}, {"beeld": "emmer#2", "ms": 700}, {"beeld": "emmer#3", "ms": 220}, {"beeld": "emmer#2", "ms": 220}, {"beeld": "emmer#3", "ms": 300}, {"beeld": "emmer#1", "ms": 200}, {"beeld": "emmer#0", "ms": 100}]},
			{"id": "windvaan", "ding": "windvaan", "vlak": [226, 24, 44, 46], "geluid": "zwiep", "doet": [{"beeld": "windvaan#1", "ms": 90}, {"beeld": "windvaan#2", "ms": 90}, {"beeld": "windvaan#3", "ms": 110}, {"beeld": "windvaan#0", "ms": 130}, {"beeld": "windvaan#1", "ms": 170}, {"beeld": "windvaan#2", "ms": 230}, {"beeld": "windvaan#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_kiosk", "x": 74, "z": 46, "y": 0, "achter": ""},
			{"id": "bij_bakker", "x": 12, "z": 56, "y": 0, "achter": ""},
			{"id": "voor", "x": 104, "z": 104, "y": 0, "achter": ""},
			{"id": "kade", "x": 34, "z": -3, "y": 0, "achter": ""},
			{"id": "bij_vis", "x": 68, "z": 112, "y": 0, "achter": ""}],
	}

func _hemel(omlaag := 0) -> void:
	for q: Array in [[134, 94, 62, 4, 2], [214, 96, 70, 9, 2], [176, 74, 74, 14, 1], [60, 62, 92, 21, 1], [236, 42, 104, 12, 0], [110, 26, 84, 17, 0], [16, 20, 74, 31, 0]]:
		Weer.wolk(self, q[0], q[1] + omlaag, q[2], q[3], q[4])

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(Weer.DAG_HOGER, BOVEN, {"avond": Weer.AVOND_HOGER})
	_hemel(BOVEN)
	Weer.wolk(self, 196, BOVEN - 46, 80, 41, 0)
	Weer.veeg(self, 90, BOVEN - 78, 120, 3, Weer.DAG[3] if not avond else Weer.AVOND[3], 0.4)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	# --- ver weg: lucht, de zee tot de einder, en de masten van andere schepen
	lucht(Weer.DAG, 98, {"avond": Weer.AVOND})
	_hemel()
	verte("zee", 108, 14, {"zaad": 3, "kleur": Color("#A9CCCD")})
	_masten()
	# --- de grond: het plein, de stoep langs de huizen, de kade en de haven
	grond("eigen/plein", 98, {"zij": "eigen/muur"})
	water(vak(-80, -120, 400, KADE), {"soort": "eigen/water", "diep": DIEP, "oever": ""})
	vlak(vak(-60, HUIS - 3, 8, 200), "eigen/stoep")
	vlak(vak(8, HUIS - 3, 10, 200), "eigen/goot")
	_rand(vak(-80, KADE, 400, 300), 3.4)
	vlak(ovaal(74, 122, 4, 6).ruw(2.0), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.5})
	strooi(["grasje", "grasje", "blaadje", "blaadje2"], vak(12, 0, 130, 150), 22, {"zaad": 3})
	strooi(["kruimel"], ovaal(106, 76, 8, 8), 14, {"zaad": 6})
	strooi(["snipper"], ovaal(66, 60, 16, 12), 7, {"zaad": 8})
	if not n: na_grond(_zonlicht)
	Water.beweeg(self, {"dicht": 15, "ms": 480, "zaad": 3})
	# --- het schip en het havenkantoor
	zet("schip", SCHIP.x, SCHIP.y, {"los": false, "d": -30, "p": {"nacht": n}})
	ding("wimpels", "wimpels", SCHIP.x, SCHIP.y, 4, {"ver": true, "ms": 240})
	zet("bolder", 30, KADE + 4, {"blok": false, "los": false})
	zet("havenkantoor", KANTOOR.x, KANTOOR.y, {"los": false, "p": {"nacht": n}})
	ding("windvaan", "windvaan", KANTOOR.x, KANTOOR.y, 4, {"y": Mod.HK + 30, "lus": false, "d": 30, "blok": false, "schaduw": false})
	# --- de huizen
	zet("gevel", 0, HUIS, {"los": false, "p": {"om": true, "wie": "a", "breed": 24, "hoog": 42, "top": "klok", "muur": Mod.G.BRUIN_STEEN, "dak": Mod.G.LEI, "zaad": 4, "schoorsteen": true, "nacht": n}})
	zet("gevel", 0, BAKKER, {"los": false, "p": {"om": true, "wie": "bakker", "breed": 28, "hoog": 44, "top": "trap", "muur": Mod.G.OKER_STEEN, "dak": Palet.DAKPAN, "zaad": 2, "glad": true, "nacht": n}})
	zet("gevel", 0, BAKKER + 28, {"los": false, "p": {"om": true, "wie": "c", "breed": 24, "hoog": 40, "top": "tuit", "muur": Mod.G.ROOD_STEEN, "dak": Mod.G.LEI, "zaad": 5, "luik": Mod.G.GROEN, "nacht": n}})
	for stand: String in ["open", "dicht"]: beeldje("luiken#" + stand, "luiken", {"om": true, "stand": stand, "waar": [["a", 0, "groen"], ["bakker", 24, "marine"], ["c", 52, "bordeaux"]]})
	_los("luiken", 0, HUIS, ["luiken#open"], {"ver": true})
	ding("krakeling", "krakeling", 0, BAKKER + 6, 3, {"y": 41, "ver": true, "lus": false, "p": {"om": true}})
	ding("rook", "rook", -9, HUIS + 18, 4, {"y": 56, "ver": true, "ms": 320})
	zet("bankje", 2, HUIS + 2, {"los": true})
	beeldje("plankenervoor#0", "planken_ervoor", {"om": true})
	_los("plankenervoor", 1, BAKKER, ["niets"], {"ver": true})
	# --- de kiosk
	for stand: String in ["vol", "leeg", "dicht"]: beeldje("kiosk#" + stand, "kiosk", {"stand": stand, "nacht": n})
	_los("kiosk", KIOSK.x, KIOSK.y, ["kiosk#vol"])
	_schaduw_en_blok("kiosk", KIOSK.x, KIOSK.y, {}, {"stand": "vol"})
	ding("krantje", "krantje", KIOSK.x, KIOSK.y, 6, {"lus": false, "d": 14, "blok": false, "schaduw": false})
	for stand: String in ["hoog", "laag"]: beeldje("kranten#" + stand, "schaduw", {"van": "kranten", "stand": stand})
	_los("kranten", STAPEL.x, STAPEL.y, ["kranten#hoog"])
	_schaduw_en_blok("kranten", STAPEL.x, STAPEL.y, {"schaduw": false}, {"stand": "hoog"})
	ding("rij", "schaduw", 48, 65, 1, {"als": "rij", "p": {"van": "touwrij"}})
	# --- de kramen
	for k: Array in [["kraam1", "viskraam", VIS.x, VIS.y, {"om": true}], ["kraam2", "fruitkraam", 105, 47, {}]]:          # die twee kunnen weg, met hun schaduw
		ding(k[0], "schaduw", k[2], k[3], 1, {"als": k[0], "p": (k[4] as Dictionary).merged({"van": k[1]})})
		_schaduw_en_blok(k[1], k[2], k[3], {"schaduw": false}, k[4])
	ding("emmer", "emmer", 62, 86, 4, {"lus": false})
	_meeuw()
	# --- wat leeft
	ding("duiven", "duiven", 106, 77, 2, {"ms": 620, "blok": false})
	for k in [2, 3]: beeldje("duiven#%d" % k, "duiven", {"beeld": k})
	# --- over de straat
	beeldje("spandoek#0", "spandoek")
	var s := voxel(166, 64)
	_los("spandoek", s.x, s.y, ["niets"], {"ver": true})
	beeldje("vrijedag#0", "schaduw", {"van": "vrijedag"})
	_los("vrijedag", 94, 49, ["niets"])
	for k in 2: beeldje("slingers#%d" % k, "slingers", {"beeld": k})
	_los("slingers", KIOSK.x, KIOSK.y, ["niets"], {"y": 46, "d": 70})
	platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	# --- 's avonds
	tint = Vector3(0.44, 0.51, 0.80)
	lichtje(KIOSK.x + 2, KIOSK.y + 12, 14, 52)
	lichtje(KIOSK.x + 2, KIOSK.y + 24, 0, 62)
	lichtje(3, BAKKER + 20, 12, 46)
	lichtje(12, BAKKER + 19, 0, 50)
	lichtje(3, HUIS + 16, 12, 34)
	lichtje(KANTOOR.x - 3, KANTOOR.y + 14, 10, 44)
	lichtje(KANTOOR.x, KANTOOR.y, Mod.HK + 8, 34)

## Een los ding met platen die al gemaakt zijn (beeldje): het eerste staat er, zijn het er meer dan lopen ze rond.
func _los(id_: String, x: float, z: float, beelden: Array, op := {}) -> void:
	dingen.append({"id": id_, "plaat": beelden[0], "x": x, "z": z, "y": op.get("y", 0), "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": beelden, "ms": op.get("ms", 0), "lus": beelden.size() > 1})

func _meeuw() -> void:
	for d: String in ["rust", "knipper", "kijk", "roept", "vliegA", "vliegB"]: beeldje("meeuw#" + d, "meeuwtje", {"doet": d, "kijkt": 0})
	beeldje("meeuw#vis", "meeuwtje", {"doet": "kijk", "kijkt": 0, "vis": true})
	beeldje("meeuw#visA", "meeuwtje", {"doet": "vliegA", "kijkt": 0, "vis": true})
	beeldje("meeuw#visB", "meeuwtje", {"doet": "vliegB", "kijkt": 0, "vis": true})
	_los("meeuw", VIS.x - 4, VIS.y - 9, ["meeuw#rust", "meeuw#rust", "meeuw#kijk", "meeuw#rust", "meeuw#knipper"], {"y": 32, "d": 20, "ms": 800})

## De kiosk geeft 's avonds zelf licht, open en leeg; wat ernaast staat vangt er iets van.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		if not d.id in ["kiosk", "kranten", "krantje"]: continue
		for naam: String in platen.keys():
			if naam.begins_with(d.id + "#") and not naam.contains("@"): platen[naam + "@avond"] = avond_.nachtplaat(avond_.platen[naam], avond_.pixel(d.x, d.z, d.y))
		d["avond"] = d.beeld[0] + "@avond"

func _rand(g: Gebied, breed: float) -> void:
	var m := _stof("eigen/rand")
	_elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void: if a > -breed: _mt[i] = m)

## Masten van andere schepen, ver weg in de haven.
func _masten() -> void:
	var k: Color = Palet.HOUT[5].lerp(Color("#C9CDCB"), 0.45) if not avond else Color("#4A4677")
	for q: Array in [[118, 60, 5], [131, 70, 4], [206, 58, 6], [217, 72, 4]]:
		for y in range(q[1], 99): punt(q[0], y, k)
		for i in range(-q[2], q[2] + 1):
			punt(q[0] + i, q[1] + 8, k)
			if absi(i) < q[2] - 1: punt(q[0] + i, q[1] + 16, k)
		for y in range(q[1], q[1] + 24):
			if y % 2 == 0:
				punt(q[0] - (y - q[1]) / 3, y, k, 0.6)
				punt(q[0] + (y - q[1]) / 3, y, k, 0.6)

## De zon staat laag en schijnt over de haven het plein op.
func _zonlicht() -> void:
	for y in range(190, 350):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var d := Vector2((x - 140.0) / 136.0, (y - 278.0 - (x - 140.0) * 0.12) / 52.0).length()
			if d < 1.0: punt(x, y, Color("#FFE2A8"), 0.25 if d < 0.70 else (0.15 if (x + y) % 2 else 0.07))
