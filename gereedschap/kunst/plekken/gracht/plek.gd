# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De gracht van Monding: een bocht water tussen hoge huizen. Jij staat in de binnenbocht, op de hoek van de kade. Links aan de overkant het hotel, rechts de lekke
## woonboot voor een pakhuis, achterin een bruggetje. Van achter naar voren: lucht, het stadje en de masten, het bruggetje, de twee rijen gevels, het water, de kade.
##   weer.gd  de lucht      gevels.gd  de huizen en het hotel      texturen.gd  klinkers, kademuur, water      modellen.gd  al het andere
## `bult` en `boomstam` liggen op dezelfde plek. De bult is een stuk water met iets donkers erin, en dekt de stam helemaal af: haal `bult` weg, en je ziet de stam.
const Weer := preload("res://plekken/gracht/weer.gd")
const Mod := preload("res://plekken/gracht/modellen.gd")
const Gev := preload("res://plekken/gracht/gevels.gd")
const Water := preload("res://texturen/water.gd")

const O := Vector2i(150, 118)
const HOTEL := 21                  ## hier begint het hotel, langs z
const RIJ := 18                    ## hier begint de rij huizen rechts, langs x
const HOEK := 51.0                 ## de hoek van de kade waar jij staat, in x en in z
const ROND := 19.0
const BULT := Vector2(36, 38)
const DIEP := 20                   ## zoveel pixels ligt het water onder de kade

func gegevens() -> Dictionary:
	return {
		"naam": "De gracht", "gebied": "monding", "geluid": "water", "grond": "steen", "avond": true,
		"vloer": [[57, 65], [65, 57], [96, 56], [124, 76], [124, 110], [96, 132], [72, 132], [56, 104]],
		# het maatje is Enzo: hij hangt aan de arm van de lantaarn (zijn poten zitten 56 pixels boven zijn voetpunt). [x, z, kijkt, hoog]
		"staan": {"speler": [84, 97, 2], "maatje": [64, 102, 0], "gast": [70, 70, 3], "rand": [62, 66, 2], "kraam": [108, 67, 3], "hotel": [13, HOTEL + 40, 0], "boot": [54, 23, 0, 9]},
		"eigen_zit": ["rand", "kraam", "hotel", "boot"],
		"uitgangen": [
			{"id": "hotel", "naar": "hotelhal", "vlak": [30, 130, 46, 56], "loop": [62, 96], "richting": "achter"},
			{"id": "redactie", "naar": "redactie", "vlak": [0, 318, 36, 42], "loop": [74, 126], "richting": "links"},
			{"id": "marktplein", "naar": "marktplein", "vlak": [104, 322, 62, 38], "loop": [98, 126], "richting": "voor"},
			{"id": "pontkade", "naar": "pontkade", "vlak": [234, 308, 36, 50], "loop": [120, 92], "richting": "rechts"}],
		"grapjes": [
			{"id": "bult", "ding": "bult", "vlak": [118, 184, 44, 42], "geluid": "pruttel", "doet": [{"beeld": "bult#2", "ms": 260}, {"deeltjes": "druppel"}, {"beeld": "bult#1", "ms": 260}, {"beeld": "bult#2", "ms": 300}, {"beeld": "bult#0", "ms": 100}],
				"derde": [{"beeld": "bult#1", "ms": 500}, {"beeld": "bult#3", "ms": 900}, {"beeld": "bult#1", "ms": 160}, {"beeld": "bult#3", "ms": 600}, {"geluid": "pruttel"}, {"beeld": "bult#2", "ms": 300}, {"beeld": "bult#0", "ms": 100}]},
			{"id": "emmer", "ding": "emmer", "vlak": [166, 166, 38, 36], "geluid": "plop",
				"doet": [{"beeld": "emmer#2", "ms": 260}, {"beeld": "emmer#3", "ms": 800}, {"beeld": "emmer#4", "ms": 700}, {"geluid": "plop"}, {"beeld": "emmer#3", "ms": 350}, {"beeld": "emmer#2", "ms": 200}, {"beeld": "emmer#0", "ms": 100}]},
			{"id": "kraam", "ding": "knuffel", "vlak": [192, 240, 52, 62], "geluid": "giechel",
				"doet": [{"beeld": "knuffel#0", "ms": 300}, {"beeld": "knuffel#1", "ms": 500}, {"beeld": "knuffel#2", "ms": 260}, {"beeld": "knuffel#3", "ms": 260}, {"beeld": "knuffel#2", "ms": 260}, {"beeld": "knuffel#3", "ms": 400}, {"beeld": "knuffel#1", "ms": 300}, {"beeld": "niets", "ms": 100}]},
			{"id": "raam", "ding": "gluurder", "vlak": [196, 84, 40, 44], "geluid": "klop",
				"doet": [{"beeld": "gluurder#1", "ms": 500}, {"beeld": "gluurder#2", "ms": 1200}, {"beeld": "gluurder#1", "ms": 250}, {"beeld": "gluurder#0", "ms": 100}]},
			{"id": "meeuw", "ding": "meeuw", "vlak": [78, 206, 36, 36], "geluid": "krijs",
				"doet": [{"beeld": "meeuw#roept", "ms": 500}, {"beeld": "meeuw#vliegA", "schuif": [-6, -12], "ms": 170}, {"beeld": "meeuw#vliegB", "schuif": [-16, -10], "ms": 170}, {"beeld": "meeuw#vliegA", "schuif": [-20, -2], "ms": 190},
					{"beeld": "meeuw#vliegB", "schuif": [18, 4], "ms": 190}, {"beeld": "meeuw#vliegA", "schuif": [24, 20], "ms": 200}, {"terug": true}, {"beeld": "meeuw#kijk", "ms": 500}, {"beeld": "meeuw#rust", "ms": 100}]},
			{"id": "kranten", "ding": "kranten", "geluid": "ritsel", "doet": [{"beeld": "kranten#1", "ms": 260}, {"beeld": "kranten#2", "ms": 420}, {"beeld": "kranten#1", "ms": 200}, {"beeld": "kranten#0", "ms": 100}]}],
		"verstop": [
			{"id": "bij_lamp", "x": 62, "z": 96, "y": 0, "achter": ""},
			{"id": "onder_kraam", "x": 100, "z": 84, "y": 0, "achter": ""},
			{"id": "bij_kranten", "x": 72, "z": 124, "y": 0, "achter": ""},
			{"id": "waterkant", "x": 70, "z": 62, "y": 0, "achter": ""},
			{"id": "voor", "x": 104, "z": 112, "y": 0, "achter": ""}],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(Weer.DAG_HOGER, BOVEN, {"avond": Weer.AVOND_HOGER})
	_wolken(BOVEN)
	Weer.wolk(self, 214, BOVEN - 46, 84, 9, 0)
	Weer.veeg(self, 96, BOVEN - 78, 110, 3, Weer.DAG[3] if not avond else Weer.AVOND[3], 0.4)

func bouw() -> void:
	maat(270, 360, O)
	var n := avond
	# --- de lucht, en wat je ver weg ziet: daken, een kerk, en masten in de haven
	lucht(Weer.DAG, 126, {"avond": Weer.AVOND})
	_wolken()
	verte("huizen/toren", 124, 30, {"zaad": 7, "schuif": 42, "nevel": 0.30, "nevelkleur": Color("#DAD9D2") if not n else Color("#6E6392")})
	_masten()
	# --- het water, en drie stukken kade erin
	grond("eigen/klinker", 99, {"zij": "eigen/muur"})
	var kade := samen(samen(vak(HOEK + ROND, HOEK, 400, 400), vak(HOEK, HOEK + ROND, 400, 400)), ovaal(HOEK + ROND, HOEK + ROND, ROND, ROND))
	var geul := strook([[44, 42], [-60, -62]], 24)
	var links := zonder(vak(-60, HOTEL - 1, 15, 400), geul)
	var rechts := zonder(vak(RIJ - 1, -60, 400, 12), geul)
	water(zonder(overal(), samen(kade, samen(links, rechts))), {"soort": "eigen/water", "diep": DIEP, "oever": ""})
	for g: Gebied in [links, rechts]: vlak(g, "eigen/stoep")
	_randen(kade, 3.4)
	_randen(links, 2.6)
	_randen(rechts, 2.6)
	vlak(ovaal(112, 112, 11, 7).ruw(2.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 2.0})
	vlak(ovaal(72, 90, 5, 3).ruw(1.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.5})
	vlak(ovaal(98, 92, 4.2, 4.2), "eigen/put", {"rand": "eigen/rand", "randbreed": 1.2})
	strooi(["grasje", "grasje", "blaadje", "blaadje2"], vak(54, 54, 130, 140), 20, {"zaad": 3})
	if not n: na_grond(_zonlicht)
	Water.beweeg(self, {"dicht": 15, "ms": 480, "zaad": 3})
	# --- de gevels
	zet("hotel", 0, HOTEL, {"los": false, "p": {"om": true, "nacht": n}})
	ding("luifel", "luifel", 1, HOTEL + Gev.INGANG, 1, {"als": "luifel", "d": 16, "p": {"om": true, "nacht": n}, "blok": false})      # los, dan kan er iemand onder staan
	zet("huis", RIJ, 0, {"los": false, "p": {"breed": 26, "hoog": 43, "top": "tuit", "muur": Gev.BRUIN_STEEN, "dak": Gev.LEI, "soort": "pakhuis", "luik": Gev.BORDEAUX, "nacht": n, "zaad": 4}})
	zet("huis", RIJ + 26, 0, {"los": false, "p": {"breed": 23, "hoog": 38, "top": "klok", "muur": Gev.ROOD_STEEN, "dak": Gev.LEI, "luik": Gev.GROEN, "nacht": n, "zaad": 3, "schoorsteen": true}})
	zet("bruggetje", 14, 14, {"y": -DIEP / 2.0, "los": false, "p": {"nacht": n}})
	for z: int in [HOTEL + Gev.INGANG - 15, HOTEL + Gev.INGANG + 15]: zet("kuipboom", 7, z, {"los": false, "d": 2, "p": {"zaad": z}})
	# --- in het water
	_woonboot()
	ding("bootjes", "bootjes", 22, 66, 1, {"als": "bootjes", "y": -DIEP / 2.0 + 0.5, "p": {"om": true}, "deint": 1, "ms": 620, "blok": false, "schaduw": false, "d": -30})
	_bult()
	# --- op de kade
	ding("lantaarn", "straatlamp", 55, 103, 1, {"als": "lantaarn", "p": {"aan": n, "arm": true}})
	zet("meerpaaltje", 54, 78, {"blok": false})
	zet("meerpaaltje", 80, 54, {"blok": false})
	ding("hekken", "hekken", HOEK, HOEK, 1, {"als": "hekken", "blok": false, "d": -12})
	ding("kraam", "monsterkraam", 109, 74, 1, {"als": "kraam", "p": {"nacht": n}})
	ding("knuffel", "knuffel", 104, 74, 4, {"als": "knuffel", "lus": false, "y": 11, "d": 6, "blok": false, "schaduw": false})
	dingen[-1].beeld = ["niets"]
	dingen[-1].plaat = "niets"
	ding("kranten", "kranten", 57, 122, 3, {"als": "kranten", "lus": false})
	# --- aan de gevels en in de lucht
	ding("vlaggen", "vlaggen", 1, HOTEL + Gev.INGANG, 4, {"als": "vlaggen", "y": 24, "d": 20, "ms": 260, "p": {"om": true}, "blok": false, "schaduw": false})
	ding("gluurder", "gluurder", RIJ + 26 + 9, 1, 3, {"als": "gluurder", "lus": false, "y": 28, "ver": true, "p": {"nacht": n}})
	_meeuw()
	platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
	# --- 's avonds
	tint = Vector3(0.44, 0.51, 0.80)
	lichtje(55, 103, 34, 78)
	lichtje(60, 108, 0, 60)
	lichtje(8, HOTEL + Gev.INGANG, 14, 62)
	lichtje(3, HOTEL + 12, 12, 40)
	lichtje(3, HOTEL + 56, 12, 40)
	lichtje(107, 76, 20, 60)
	lichtje(50, 32, 4, 40)

# ------------------------------------------------------------------ ver weg

func _wolken(omlaag := 0) -> void:
	for q: Array in [[152, 114, 78, 4, 2], [250, 100, 60, 14, 2], [104, 84, 66, 6, 1], [232, 66, 80, 8, 1], [176, 40, 92, 12, 0], [30, 26, 96, 17, 0]]:
		Weer.wolk(self, q[0], q[1] + omlaag, q[2], q[3], q[4])

## Masten van de haven, achter de daken.
func _masten() -> void:
	var k: Color = Palet.HOUT[5].lerp(Color("#C9CDCB"), 0.35) if not avond else Color("#4A4677")
	for q: Array in [[118, 78, 5], [131, 88, 4], [168, 72, 6], [181, 86, 4]]:
		for y in range(q[1], 112): punt(q[0], y, k)
		for i in range(-q[2], q[2] + 1):
			punt(q[0] + i, q[1] + 9, k)
			if absi(i) < q[2] - 1: punt(q[0] + i, q[1] + 18, k)
		for y in range(q[1], q[1] + 26):                                       # het want: twee schuine lijntjes
			if y % 2 == 0:
				punt(q[0] - (y - q[1]) / 3, y, k, 0.6)
				punt(q[0] + (y - q[1]) / 3, y, k, 0.6)

# ------------------------------------------------------------------ grond en water

## Een rand van hardsteen langs het water.
func _randen(g: Gebied, breed: float) -> void:
	var m := _stof("eigen/rand")
	_elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void: if a > -breed: _mt[i] = m)

## De zon staat laag, en schijnt tussen de huizen door op de kade.
func _zonlicht() -> void:
	for y in range(238, 336):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var d := Vector2((x - 150.0) / 132.0, (y - 284.0 - (x - 150.0) * 0.10) / 38.0).length()
			if d < 1.0: punt(x, y, Color("#FFE2A8"), 0.24 if d < 0.70 else (0.15 if (x + y) % 2 else 0.07))

## 's Avonds liggen er lange strepen licht uit de ramen op het water: elk precies onder zijn eigen lamp.
func _water_af() -> void:
	for q: Array in [[2, HOTEL + 6, 12, 4], [2, HOTEL + 17, 12, 4], [2, HOTEL + 49, 12, 4], [2, HOTEL + 60, 12, 4], [3, HOTEL + 18, 29, 3], [3, HOTEL + 61, 29, 3], [8, HOTEL + 28, 14, 5], [8, HOTEL + 38, 14, 5]]:
		_spiegellicht(q[0], q[1], q[2], q[3], 44)
	for q: Array in [[RIJ + 4, 1, 9, 2], [RIJ + 22, 1, 9, 2], [RIJ + 30, 1, 14, 4]]: _spiegellicht(q[0], q[1], q[2], q[3], 34)
	for x: int in [45, 54]: _spiegellicht(x, 30, 1, 4, 26)                       # de woonboot
	for q: Array in [[126, 152], [174, 152]]: _lichtpad(q[0], q[1], 40, 4)       # het bruggetje

## Waar een lamp op (x, z), `y` voxels hoog, in het water te zien is.
func _spiegellicht(x: float, z: float, y: float, half: int, lang: int) -> void:
	var p := pixel(x, z, -DIEP - y)
	_lichtpad(p.x, p.y - lang / 3, lang, half)

## Licht op het water: liggende streepjes onder een lamp, naar onder toe steeds verder uit elkaar.
func _lichtpad(x0: int, y0: int, lang: int, half: int) -> void:
	for y in range(y0, mini(h, y0 + lang)):
		var t := float(y - y0) / lang
		var b2 := half * (0.55 + 0.6 * sin(t * PI))
		for x in range(x0 - half - 3, x0 + half + 4):
			if x < 0 or x >= b or _laag[y * b + x] != WATER: continue
			var d := absf(x - x0 + (Ruis.punt(0, y, 5) - 0.5) * 3.0)
			if d > b2 or y % 2 == 1 and Ruis.punt(x / 4, y, 7) < 0.55 + t * 0.3: continue
			if Ruis.punt((x + y * 3) / 4, y, 9) < 0.18 + t * 0.5: continue
			punt(x, y, Palet.LICHT if d < b2 * 0.45 and t < 0.5 else (Palet.LICHT_D if t < 0.75 else Palet.VUUR))

# ------------------------------------------------------------------ de woonboot en de bult

func _woonboot() -> void:
	const X := 57
	const Z := 23
	var y := -DIEP / 2.0 - 1.0
	ding("woonboot", "woonboot", X, Z, 2, {"als": "woonboot", "y": y, "ms": 900, "p": {"nacht": avond}, "blok": false, "schaduw": false, "spiegel": true, "d": -20})
	_deint("woonboot", 2)
	ding("emmer", "emmertje", X - 21, Z + 1, 5, {"als": "emmer", "y": y + 6, "d": 2, "lus": false, "blok": false, "schaduw": false, "spiegel": false})
	ding("fotos", "fototouw", X + 10, Z - 3, 4, {"als": "fotos", "y": y + 6, "ms": 420, "d": -19, "blok": false, "schaduw": false, "spiegel": false})
	ding("rook", "rook", X - 15, Z - 3, 4, {"als": "rook", "y": y + 29, "ms": 320, "d": -19, "blok": false, "schaduw": false, "spiegel": false})

## Het tweede beeldje ligt een pixel dieper.
func _deint(als: String, n: int) -> void:
	for k in range(1, n):
		var q: Art.Plaat = platen["%s#%d" % [als, k]]
		platen["%s#%d" % [als, k]] = Art.Plaat.new(q.img, q.dx, q.dy + k % 2)

const BULTVAK := Rect2i(108, 158, 80, 78)          ## zoveel water neemt de bult mee; de stam met zijn tak past er helemaal in

## De stam, en daaroverheen de bult: het echte water van de plek, met een donkere vorm eronder. Pas als alles af is staat vast hoe het water eruitziet (maak_af).
func _bult() -> void:
	ding("boomstam", "boomstam", BULT.x, BULT.y, 3, {"als": "boomstam", "y": -DIEP / 2.0, "ms": 620, "blok": false, "schaduw": false, "spiegel": false, "d": -18})
	dingen.append({"id": "bult", "plaat": "bult#0", "x": BULT.x, "z": BULT.y, "y": -DIEP / 2.0, "d": -17, "ver": false, "beeld": ["bult#0", "bult#1", "bult#2", "bult#1"], "ms": 700, "lus": true})

func maak_af() -> Image:
	var wil_avond := avond
	avond = false                                                        # eerst zonder avondkleur: dan is _kl het gewone beeld
	super()
	avond = wil_avond
	if avond: _water_af()
	_maak_bult()
	if avond: _maak_avond()
	return _naar_image()

func _maak_bult() -> void:
	var m := pixel(BULT.x, BULT.y, -DIEP / 2.0)
	for k in 4:                                                          # het vierde: twee ogen, heel even
		var img := Image.create_empty(BULTVAK.size.x, BULTVAK.size.y, false, Image.FORMAT_RGBA8)
		for y in BULTVAK.size.y:
			for x in BULTVAK.size.x:
				var px := BULTVAK.position.x + x
				var py := BULTVAK.position.y + y
				if _laag[py * b + px] != WATER: continue
				var c: int = _kl[py * b + px]
				# de rug: lang en rond, met een hobbel. Hij ligt schuin, net als de stam, en het water breekt zijn rand
				var golf := sin(py * 0.9 + k * 2.1) * 1.5 + (Ruis.punt(px / 5, py, 3 + k) - 0.5) * 2.2
				var d := Vector2(px - m.x + golf, float(py - m.y) + 1.0).rotated(-0.44)
				var rug := Vector2(d.x / 30.0, d.y / 8.0).length()
				var hobbel := Vector2((d.x + 2.0) / 14.0, (d.y + 7.0) / (10.0 + k * 0.7)).length()
				var nek := Vector2((d.x + 21.0) / 7.0, (d.y + 5.0) / 6.0).length()
				var af := minf(minf(rug, hobbel), nek)
				if af < 1.0:
					var diepte := 0.80 if af < 0.66 else (0.62 if af < 0.86 else 0.36)
					if (py + k) % 6 == 0 and Ruis.punt(px / 7, py, 12) < 0.40: diepte *= 0.5          # een lichte streep water eroverheen
					c = _meng(c, 0x25364A, diepte)
				else:
					var kring := Vector2(d.x / 36.0, (d.y + 2.0) / 17.0).length() - k * 0.07
					if kring > 1.0 and kring < 1.07 and (px + py * 2) % 7 < 5: c = _meng(c, 0xF1F7EE, 0.42)          # kringen eromheen
					elif kring > 1.22 and kring < 1.28 and (px * 2 + py) % 9 < 4: c = _meng(c, 0xF1F7EE, 0.26)
				if k == 3 and af < 1.0:
					for oog: Vector2 in [Vector2(-21, -6), Vector2(-14, -4)]:
						var e := Vector2(d.x - oog.x, (d.y - oog.y) * 1.25).length()
						if e < 2.3: c = 0xE9E2A6 if e < 1.5 else _meng(c, 0xE9E2A6, 0.45)
						if e < 0.8: c = 0x3B4453
				var q := _avondkleur(c, px, py) if avond else c
				img.set_pixel(x, y, Color8(q >> 16 & 255, q >> 8 & 255, q & 255))
		platen["bult#%d" % k] = Art.Plaat.new(img, BULTVAK.position.x - m.x, BULTVAK.position.y - m.y)

## Wat zelf licht geeft of in het licht staat krijgt ook een avondplaat (<plaat>@avond), met de lampen aan.
func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	if avond_ == null: return
	for d in dingen:
		if not d.id in ["lantaarn", "luifel", "woonboot", "kraam", "gluurder", "bult"]: continue
		var als: String = d.beeld[0].split("#")[0]
		for naam: String in platen.keys():
			if not naam.begins_with(als + "#") or naam.contains("@"): continue
			platen[naam + "@avond"] = avond_.platen[naam] if d.id == "bult" else avond_.nachtplaat(avond_.platen[naam], avond_.pixel(d.x, d.z, d.y))
		d["avond"] = d.beeld[0] + "@avond"

func _meeuw() -> void:
	for d: String in ["rust", "knipper", "kijk", "roept", "vliegA", "vliegB"]: beeldje("meeuw#" + d, "meeuwtje", {"doet": d, "kijkt": 3})
	dingen.append({"id": "meeuw", "plaat": "meeuw#rust", "x": 54, "z": 78, "y": 8, "d": 1, "ver": false, "beeld": ["meeuw#rust", "meeuw#rust", "meeuw#kijk", "meeuw#rust", "meeuw#knipper"], "ms": 800, "lus": true})
