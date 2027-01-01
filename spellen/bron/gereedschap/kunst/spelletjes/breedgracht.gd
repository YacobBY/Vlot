# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De gracht van Monding, twee keer zo breed, voor een grote foto. Naar plekken/gracht, met dezelfde huizen en boten.
const MAP := "res://plekken/gracht"
const Weer := preload("res://plekken/gracht/weer.gd")
const Gev := preload("res://plekken/gracht/gevels.gd")
const HOTEL := 21
const RIJ := 18
const ROND := 19.0
const DIEP := 20
const KANT := 42.0

func _randen(g: Gebied, breed: float) -> void:
	var m := _stof("eigen/rand")
	_elke(g, 0.0, func(i: int, a: float, _x: int, _z: int) -> void: if a > -breed: _mt[i] = m)

func bouw() -> void:
	maat(540, 360, Vector2i(270, 96))
	lucht(Weer.DAG, 106, {})
	for q: Array in [[60, 40, 110, 17, 0], [250, 88, 78, 4, 2], [330, 72, 60, 14, 2], [200, 60, 66, 6, 1], [420, 46, 110, 8, 1], [300, 24, 92, 12, 0], [505, 78, 90, 5, 1]]: Weer.wolk(self, q[0], q[1], q[2], q[3], q[4])
	verte("huizen/toren", 102, 30, {"zaad": 7, "schuif": 42, "nevel": 0.30, "nevelkleur": Color("#DAD9D2")})
	for q: Array in [[238, 56, 5], [251, 66, 4], [288, 50, 6], [301, 64, 4]]:
		var k: Color = Palet.HOUT[5].lerp(Color("#C9CDCB"), 0.35)
		for y in range(q[1], 90): punt(q[0], y, k)
		for i in range(-q[2], q[2] + 1):
			punt(q[0] + i, q[1] + 9, k)
			if absi(i) < q[2] - 1: punt(q[0] + i, q[1] + 18, k)
	grond("eigen/klinker", 77, {"zij": "eigen/muur"})
	var kade := samen(samen(vak(KANT + ROND, KANT, 400, 400), vak(KANT, KANT + ROND, 400, 400)), ovaal(KANT + ROND, KANT + ROND, ROND, ROND))
	var geul := strook([[44, 42], [-60, -62]], 24)
	var links := zonder(vak(-60, HOTEL - 1, 13, 400), geul)
	var rechts := zonder(vak(RIJ - 1, -60, 400, 10), geul)
	water(zonder(overal(), samen(kade, samen(links, rechts))), {"soort": "eigen/water", "diep": DIEP, "oever": ""})
	for g: Gebied in [links, rechts]: vlak(g, "eigen/stoep")
	_randen(kade, 3.4)
	_randen(links, 2.6)
	_randen(rechts, 2.6)
	vlak(ovaal(104, 84, 9, 6).ruw(2.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 2.0})
	vlak(ovaal(76, 120, 7, 4).ruw(1.5), "eigen/plas", {"rand": "eigen/nat", "randbreed": 1.5})
	vlak(ovaal(92, 104, 4.2, 4.2), "eigen/put", {"rand": "eigen/rand", "randbreed": 1.2})
	strooi(["grasje", "grasje", "blaadje", "blaadje2"], vak(46, 46, 170, 170), 46, {"zaad": 3})
	na_grond(_zon2)
	zet("hotel", 0, HOTEL, {"los": false, "p": {"om": true}})
	zet("luifel", 1, HOTEL + Gev.INGANG, {"los": false, "d": 16, "p": {"om": true}})
	zet("huis", 0, HOTEL + 68, {"los": false, "p": {"om": true, "breed": 25, "hoog": 40, "top": "trap", "muur": Gev.OKER_STEEN, "dak": Gev.LEI, "luik": Gev.GROEN, "zaad": 6}})
	zet("huis", 0, HOTEL + 94, {"los": false, "p": {"om": true, "breed": 23, "hoog": 44, "top": "hals", "muur": Gev.BRUIN_STEEN, "dak": Gev.LEI, "luik": Gev.BORDEAUX, "zaad": 8}})
	zet("huis", RIJ, 0, {"los": false, "p": {"breed": 26, "hoog": 43, "top": "tuit", "muur": Gev.BRUIN_STEEN, "dak": Gev.LEI, "soort": "pakhuis", "luik": Gev.BORDEAUX, "zaad": 4}})
	zet("huis", RIJ + 26, 0, {"los": false, "p": {"breed": 23, "hoog": 38, "top": "klok", "muur": Gev.ROOD_STEEN, "dak": Gev.LEI, "luik": Gev.GROEN, "zaad": 3, "schoorsteen": true}})
	zet("huis", RIJ + 49, 0, {"los": false, "p": {"breed": 25, "hoog": 45, "top": "trap", "muur": Gev.GRIJS_STEEN, "dak": Gev.LEI, "luik": Gev.BORDEAUX, "zaad": 5}})
	zet("huis", RIJ + 74, 0, {"los": false, "p": {"breed": 24, "hoog": 40, "top": "hals", "muur": Gev.OKER_STEEN, "dak": Gev.LEI, "luik": Gev.GROEN, "zaad": 9, "schoorsteen": true}})
	zet("huis", RIJ + 98, 0, {"los": false, "p": {"breed": 24, "hoog": 42, "top": "klok", "muur": Gev.ROOD_STEEN, "dak": Gev.LEI, "luik": Gev.BORDEAUX, "zaad": 2}})
	zet("bruggetje", 14, 14, {"y": -DIEP / 2.0, "los": false, "p": {}})
	for z: int in [HOTEL + Gev.INGANG - 15, HOTEL + Gev.INGANG + 15]: zet("kuipboom", 7, z, {"los": false, "d": 2, "p": {"zaad": z}})
	zet("woonboot", 60, 20, {"y": -DIEP / 2.0 - 1.0, "d": -20, "p": {}, "blok": false, "schaduw": false})
	zet("bootjes", 22, 62, {"y": -DIEP / 2.0 + 0.5, "p": {"om": true}, "blok": false, "schaduw": false, "d": -30})
	zet("straatlamp", 47, 96, {"p": {}})
	zet("straatlamp", 112, 47, {"p": {}})
	for q: Array in [[46, 66], [66, 46], [90, 45], [45, 118]]: zet("meerpaaltje", q[0], q[1], {"blok": false})

func _zon2() -> void:
	for y in range(210, 340):
		for x in b:
			if _laag[y * b + x] != GROND: continue
			var d := Vector2((x - 280.0) / 220.0, (y - 278.0 - (x - 280.0) * 0.06) / 52.0).length()
			if d < 1.0: punt(x, y, Color("#FFE2A8"), 0.24 if d < 0.70 else (0.15 if (x + y) % 2 else 0.07))
