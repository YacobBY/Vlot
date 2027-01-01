# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De torenhal (Los, verhaal 2, hoofdstukje 3): onder in de toren van het plein, in de winter. Een ronde ruimte; de trap draait langs de muur omhoog, een touw hangt aan de bel, en door de
## open deur waait de sneeuw naar binnen. Van boven hangt een staart naar beneden, zo lang als een trap. Hij is van het beest (kern/dieren/beest.gd).
## `klok` en `vlok` hangen op dezelfde plek, `klokken` en `vlokken` (klein, door de hele toren) ook: laat er van elk een zien.
## De strik zit los in de staart en zwaait gelijk met hem op: verberg je `staart`, doe dat dan ook met `strik`.
## staart#3 en #4 met strik#8 en #9: de staart krult om iemand heen en tilt hem op. strik#6 en #7: er glinstert iets in de strik.
## Op de trap kan iemand staan, of een bordje hangen: staplek `tree1` (onderaan) tot en met `tree12`.
## De toren is uitgerekend (maten.gd, toren.gd); wat los is staat in spul.gd.
const M := preload("maten.gd")
const Toren := preload("toren.gd")
const Spul := preload("spul.gd")
const Doek := preload("doek.gd")

static func _v(px: float, py: float) -> Array:
	var s := py - M.NUL.y
	var q := (px - M.NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var staan := {}
	for q: Array in [["speler", 104, 334, 1], ["maatje", 162, 344, 3], ["deur", 206, 318, 3], ["midden", 140, 312, 0], ["trap", 50, 336, 1], ["bij_touw", 74, 318, 1]]: staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	var zit := ["midden", "trap", "bij_touw"]
	for i in range(1, 13):                                            # op elke tree kan iemand staan, of een bordje hangen: tree1 (onderaan) tot en met tree12
		var a := M.BEGIN + (i + 0.5) * 360.0 / M.TREDEN
		var t := M.proj(a, M.R - M.BREED * 0.45, (i + 1.0) * M.RONDE / M.TREDEN)
		staan["tree%d" % i] = _v(snappedf(t.x, 0.5), snappedf(t.y, 0.5)) + [1]
		zit.append("tree%d" % i)
	return {
		"naam": "De toren", "gebied": "dorp", "binnen": true, "geluid": "toren", "grond": "steen",
		"vloer": [[74, 300], [134, 292], [192, 300], [232, 316], [256, 336], [256, 350], [14, 350], [22, 330], [46, 312]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": zit,
		"uitgangen": [{"id": "deur", "naar": "dorpsplein", "vlak": [178, 224, 44, 72], "loop": _v(200, 306), "richting": "deur"}],
		"grapjes": [
			{"id": "touw", "ding": "touw", "vlak": [48, 186, 38, 76], "geluid": "touw", "doet": b_("touw", [[1, 260], [0, 160], [2, 260], [0, 160], [1, 240], [0, 100]])},
			{"id": "bel", "ding": "bel", "vlak": [48, 10, 56, 54], "geluid": "bel", "doet": b_("bel", [[1, 320], [0, 110], [2, 320], [0, 110], [1, 300], [0, 110], [2, 260], [0, 100]])},
			{"id": "staart", "ding": "strik", "vlak": [138, 60, 38, 134], "geluid": "wapper", "doet": b_("strik", [[4, 130], [5, 130], [4, 130], [5, 130], [4, 130], [5, 130], [0, 100]])},
			{"id": "muis", "ding": "muis", "vlak": [86, 256, 36, 36], "geluid": "piep", "doet": b_("muis", [[1, 420], [2, 700], [3, 90], [2, 90], [3, 90], [2, 90], [3, 90], [2, 500], [1, 200]]) + [{"beeld": "niets", "ms": 100}]},
			{"id": "vogel", "ding": "vogel", "vlak": [180, 96, 40, 48], "geluid": "tjilp", "doet": b_("vogel", [[1, 400], [0, 200], [3, 220], [0, 120], [3, 300]]) + [{"deeltjes": "noot"}] + b_("vogel", [[2, 700], [0, 100]]),
				"derde": [{"geluid": "vleugels"}] + b_("vogel", [[4, 110], [5, 110], [4, 110]]) + [{"schuif": [-70, -60], "ms": 700}, {"weg": true}, {"wacht": 1300}, {"terug": true}] + b_("vogel", [[1, 400], [0, 100]])},
			{"id": "slee", "ding": "slee", "vlak": [128, 240, 36, 46], "geluid": "hout", "doet": b_("slee", [[1, 120], [0, 120], [1, 120], [0, 120]]) + [{"deeltjes": "sneeuw"}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [44, 272, 36, 38], "geluid": "ster", "doet": b_("lantaarn", [[2, 300], [0, 140], [2, 500], [0, 100]])}],
		"verstop": [
			{"id": "bij_slee", "x": _v(128, 304)[0], "z": _v(128, 304)[1], "y": 0, "achter": ""},
			{"id": "bij_deur", "x": _v(224, 322)[0], "z": _v(224, 322)[1], "y": 0, "achter": ""},
			{"id": "bij_trap", "x": _v(36, 342)[0], "z": _v(36, 342)[1], "y": 0, "achter": ""},
			{"id": "voor_rechts", "x": _v(236, 344)[0], "z": _v(236, 344)[1], "y": 0, "achter": ""}],
	}

func _schilder(img: Image) -> void:
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.5: punt(x, y, c)

## Boven het beeld draait de trap gewoon door, het donker in. De staart en het touw hangen tot daar (hun platen zijn hoger dan het beeld).
func bouw_boven() -> void:
	maat(270, BOVEN)
	var d := Doek.new(270, BOVEN, BOVEN)
	Toren.teken(d)
	_schilder(d.klaar(func(x: int, y: int) -> float: return Toren.licht(x, y)))

func bouw() -> void:
	maat(270, 360, M.NUL)
	var d := Doek.new()
	Toren.teken(d)
	Spul.balk(d)
	_schilder(d.klaar(func(x: int, y: int) -> float: return Toren.licht(x, y)))
	# --- wat los is, van ver naar dichtbij
	_los("vogel", 6, Spul.vogel, {"ver": true})
	_los("muis", 4, Spul.muis, {"ver": true})
	_los("slee", 2, Spul.slee, {"ver": true})
	_los("sporen", 1, func(_k: int) -> Art.Plaat: return Spul.sporen(), {"ver": true})
	_los("lantaarn", 3, Spul.lantaarn, {"voet": 306, "ms": 260, "rij": [0, 1]})
	_los("waai", 4, Spul.waai, {"voet": 306, "ms": 130, "rij": [0, 1, 2, 3]})
	_los("bel", 3, Spul.bel, {"voet": 300})
	_los("touw", 3, Spul.touw, {"voet": 301})
	_los("staart", 5, Spul.staart, {"voet": 302, "ms": 900, "rij": [0, 1]})
	_los("strik", 10, Spul.strik, {"voet": 303, "ms": 900, "rij": [0, 1]})
	_los("klokken", 4, func(k: int) -> Art.Plaat: return Spul.dwarrel(k, true), {"voet": 360, "diep": 900, "ms": 240, "rij": [0, 1, 2, 3]})
	_los("vlokken", 4, func(k: int) -> Art.Plaat: return Spul.dwarrel(k, false), {"voet": 360, "diep": 900, "ms": 240, "rij": [0, 1, 2, 3]})
	_los("klok", 4, Spul.klok, {"voet": 360, "diep": 901, "ms": 240, "rij": [0, 1, 2, 3]})
	_los("vlok", 4, Spul.vlok, {"voet": 360, "diep": 901, "ms": 240, "rij": [0, 1, 2, 3]})
	beeldje("niets", "niets")
	for q in dingen: if q.id == "muis": q.merge({"plaat": "niets", "beeld": ["niets"]}, true)

## Een los ding met zijn platen, die hun hoek in beeldpixels hebben. `voet`: de rij waarop het staat (voor de diepte); `rij`: deze beeldjes om de beurt.
func _los(id_: String, hoeveel: int, maak: Callable, op := {}) -> void:
	var w := voxel(M.NUL.x, op.get("voet", 300))
	var p := pixel(w.x, w.y)
	var namen: Array = []
	for i in hoeveel:
		var q: Art.Plaat = maak.call(i)
		platen["%s#%d" % [id_, i]] = Art.Plaat.new(q.img, q.dx - p.x, q.dy - p.y)
		namen.append("%s#%d" % [id_, i])
	var beeld: Array = op["rij"].map(func(i: int) -> String: return namen[i]) if op.has("rij") else [namen[0]]
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": beeld, "ms": op.get("ms", 300), "lus": beeld.size() > 1})
