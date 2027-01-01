# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Een groene woonwagen aan de rand van een herfstbos. Hij staat hier al lang: een wiel leunt tegen de wagen, en op die plek staat hij op houtblokken. Ervoor een vuur met een pannetje, rechts het
## paard met de gebreide sokken (kast/beeld/dieren/paard: verandert dat, bak deze plek dan opnieuw), dat graast, en aan de lijn hangen nog vier van die sokken. Iets vreemds: de muziekdoos draait
## vanzelf. Een geheim: aan een tak hangt een vogelhuisje dat precies deze woonwagen is, maar dan heel klein.
## Standen (zet_beeld): `luik` #0 (dicht), #1 (open), #2 (er kijkt iemand uit); `wiel` #0 (los) en `wiel#onder` (weer onder de wagen); `huisje` #0 en #1 (licht aan); `vuur#uit`.
const DAG := [Color("#7FBDE8"), Color("#93C8EA"), Color("#ABD3EA"), Color("#C6DEE6"), Color("#E0E6DC"), Color("#F5E7CC"), Color("#FFE4B8")]
const AVOND := [Color("#3A3F80"), Color("#4C4E94"), Color("#6661A6"), Color("#8878B2"), Color("#B08FBB"), Color("#DBA3B0"), Color("#F8BC9C"), Color("#FFD59A")]
const HOEK := Vector2(84, 238)                ## de voorste hoek van de wagen, in pixels

func vv(px: float, py: float) -> Array:
	var q := voxel(px, py)
	return [snappedf(q.x, 0.5), snappedf(q.y, 0.5)]
func _sta(px: float, py: float, kijkt: int) -> Array: return vv(px, py) + [kijkt]
func _verstop(id_: String, px: float, py: float, achter := "") -> Dictionary: return {"id": id_, "x": vv(px, py)[0], "z": vv(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "De woonwagen", "gebied": "onderweg", "geluid": "bos", "avond": true,
		"vloer": [vv(20, 342), vv(262, 342), vv(262, 258), vv(196, 254), vv(176, 236), vv(140, 250), vv(98, 264), vv(86, 308), vv(20, 324)],
		"staan": {"speler": _sta(134, 306, 2), "maatje": _sta(88, 328, 0), "vuur": _sta(186, 336, 1), "deur": _sta(150, 262, 2), "paard": _sta(244, 268, 2)},
		"eigen_zit": ["paard"],
		"uitgangen": [{"id": "wei", "naar": "", "vlak": [234, 246, 36, 44], "loop": vv(254, 268), "richting": "rechts"}, {"id": "pad", "naar": "", "vlak": [106, 322, 60, 38], "loop": vv(140, 336), "richting": "voor"}],
		"grapjes": [
			{"id": "luik", "ding": "luik", "vlak": [86, 152, 42, 46], "geluid": "luikje_open", "doet": [{"beeld": "luik#1", "ms": 1100}, {"geluid": "luikje_dicht"}, {"beeld": "luik#0", "ms": 100}],
				"derde": [{"beeld": "luik#1", "ms": 500}, {"beeld": "luik#2", "ms": 1300}, {"beeld": "luik#1", "ms": 300}, {"beeld": "luik#0", "ms": 100}]},
			{"id": "muziekdoos", "ding": "muziekdoos", "geluid": "orgel", "doet": [{"schud": 1}, {"deeltjes": "noot"}, {"hop": 5}, {"deeltjes": "noot"}]},
			{"id": "paard", "ding": "paard", "geluid": "hinnik", "doet": [{"beeld": "paard#1", "ms": 300}, {"beeld": "paard#0", "ms": 200}, {"beeld": "paard#1", "ms": 400}, {"deeltjes": "blad"}, {"beeld": "paard#0", "ms": 100}]},
			{"id": "vuur", "ding": "vuur", "geluid": "vuur", "doet": [{"schud": 1}, {"deeltjes": "ster"}]},
			{"id": "was", "ding": "was", "geluid": "wind", "doet": [{"schud": 2}, {"deeltjes": "druppel"}]},
			{"id": "wiel", "ding": "wiel", "geluid": "klop", "doet": [{"beeld": "wiel#1", "ms": 160}, {"beeld": "wiel#0", "ms": 160}, {"beeld": "wiel#1", "ms": 120}, {"beeld": "wiel#0", "ms": 100}]},
			{"id": "huisje", "ding": "huisje", "vlak": [0, 104, 36, 40], "geluid": "piep", "doet": [{"schud": 1}, {"beeld": "huisje#1", "ms": 1300}, {"beeld": "huisje#0", "ms": 100}]}],
		"verstop": [_verstop("bij_het_trapje", 166, 246), _verstop("links_vooraan", 40, 332), _verstop("bij_het_vuur", 190, 318, "vuur"), _verstop("rechts_vooraan", 250, 334)],
	}

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [DAG[0], Color("#70B2E3"), Color("#63A8DE"), Color("#589FD8")] if not avond else [AVOND[0], Color("#31366F"), Color("#292E60"), Color("#222752")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 36.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	if avond: for i in 34: punt(Ruis.heel(i, 5, 7) % b, Ruis.heel(i, 6, 7) % BOVEN, Color("#FFF6D8"), 0.9 if i % 3 == 0 else 0.45)
	else: wolk(196, BOVEN - 46, 50, 5)

func op(naam: String, px: float, py: float, o_ := {}) -> void:
	var q := vv(px, py)
	zet(naam, q[0], q[1], o_)

func bouw() -> void:
	maat(270, 360, Vector2i(135, 110))
	lucht(DAG, 118, {"avond": AVOND, "zon": Vector2i(232, 74), "maan": Vector2i(232, 40)})
	if not avond:
		wolk(206, 42, 40, 4)
		wolk(250, 98, 26, 9)
	var waas := Color("#F6E4CC") if not avond else Color("#C79AB8")
	verte("heuvels/ver", 114, 18, {"nevel": 0.45, "zaad": 4, "schuif": 60, "nevelkleur": waas})
	verte("veld/koren", 122, 12, {"nevel": 0.25, "nevelkleur": waas})
	verte("bos/herfst", 120, 20, {"nevel": 0.30, "zaad": 6, "nevelkleur": waas})
	grond("gras/wei", 116, {"golf": 2.0, "zij": "gras"})
	vlak(veelhoek([vv(-40, 110), vv(150, 110), vv(190, 200), vv(120, 380), vv(-60, 380)]).ruw(7.0), "gras/herfst", {"rafel": 0.8})
	# platgelopen aarde om het vuur, en een pad van voren naar het trapje
	pad([vv(124, 380), vv(134, 322), vv(158, 280), vv(164, 232)], 13, "aarde/pad", {"rafel": 0.5, "rand": "gras/wei", "randbreed": 1.5})
	vlak(ovaal(vv(212, 302)[0], vv(212, 302)[1], 20, 19).ruw(4.0), "aarde/pad", {"rafel": 0.5, "rand": "gras/wei", "randbreed": 1.5})
	strooi(["blad_oranje", "blad_geel", "blad_rood", "blad_goud"], veelhoek([vv(-40, 110), vv(160, 110), vv(200, 210), vv(140, 380), vv(-60, 380)]), 150, {"groep": 2})
	strooi(["blad_oranje", "blad_geel"], overal(), 34, {})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 120, {"op": ["gras"]})
	strooi(["paddo_bruin", "eikel", "takje"], veelhoek([vv(0, 250), vv(90, 250), vv(90, 360), vv(0, 360)]), 9, {"op": ["gras"]})
	# --- het bos achter de wagen
	for q: Array in [["den", 20, 150, 5, 1.05], ["loofboom", 62, 146, 2, 1.0], ["den", 104, 138, 8, 1.1], ["loofboom", 142, 146, 6, 0.90], ["loofboom", 2, 196, 11, 1.06], ["loofboom", 104, 168, 4, 1.0]]:
		op(q[0], q[1], q[2], {"p": {"zaad": q[3], "maat": q[4]}.merged({} if q[0] == "den" else {"kleur": "herfst"}), "los": false, "blok": false})
	op("berk", 258, 186, {"p": {"zaad": 3, "maat": 0.94, "kleur": "geel"}, "los": false})
	# --- de wagen
	var w := vv(HOEK.x, HOEK.y)
	zet("wagen", w[0], w[1], {"p": {"avond": avond}, "d": -14, "los": false, "blok": [w[0] - 24, w[1] - 50, w[0] + 1, w[1] + 1]})
	zet("trap", w[0] + 2, w[1] - 28, {"d": 2})
	ding("luik", "luik", w[0], w[1], 3, {"lus": false, "d": -6, "blok": false, "schaduw": false})
	ding("rook", "rook", w[0] - 18, w[1] - 36, 4, {"y": 57, "ms": 420, "d": 20, "blok": false, "schaduw": false, "p": {"zonder_rand": true}})
	ding("wiel", "wiel", w[0] - 13, w[1] + 5, 2, {"lus": false, "d": 2})
	beeldje("wiel#vast", "wiel", {"vast": true})
	verschoven("wiel#onder", "wiel#vast", pixel(w[0], w[1] - 9) - pixel(w[0] - 13, w[1] + 5))
	# --- de was, van de wagen naar de berk
	ding("was", "was", w[0] + 3, w[1] - 50, 3, {"y": 35, "ms": 460, "d": 40, "blok": false, "schaduw": false, "p": {"dx": 14, "dy": -3, "dz": -21}})
	# --- het huisje aan de tak
	var q := vv(19, 138)
	ding("huisje", "huisje", q[0], q[1], 2, {"lus": false, "d": 120, "blok": false, "schaduw": false, "p": {"touw": 40}})
	# --- het paard, uit de kast
	for k in 2: platen["paard#%d" % k] = _uit_de_kast("paard", "paard/hap%d/3" % (k + 1))
	q = vv(228, 218)
	dingen.append({"id": "paard", "plaat": "paard#1", "x": q[0], "z": q[1], "y": 0, "d": 0, "ver": false, "beeld": ["paard#1", "paard#1", "paard#0"], "ms": 900, "lus": true})
	blok.append([q[0] - 8, q[1] - 12, q[0] + 8, q[1] + 12])
	var vlek := ovaal(q[0] - 2, q[1] + 2, 8, 15)
	_elke(vlek, 0.0, func(i: int, _a: float, _x: int, _z: int) -> void: _sch[i] = 1)
	# --- wat eromheen staat
	var p := vv(212, 302)
	ding("vuur", "vuur", p[0], p[1], 4, {"ms": 170})
	beeldje("vuur#uit", "vuur", {"uit": true})
	p = vv(44, 294)
	ding("muziekdoos", "muziekdoos", p[0], p[1], 2, {"ms": 420})
	op("stoeltje", 252, 322, {})
	op("bladerhoop", 14, 256, {"p": {"maat": 0.8, "zaad": 3}})
	op("paddengroep", 12, 322, {"p": {"maat": 0.6, "kleur": "bruin"}})
	vooraan("gras_voor", -14, 372, {"breed": 24})
	vooraan("tak_voor", -8, 14, {"kleur": "herfst", "zaad": 4})
	# --- het licht van de avond
	lichtje(vv(212, 302)[0], vv(212, 302)[1], 8, 108, Color("#FFC27A"))
	lichtje(w[0] + 2, w[1] - 28, 24, 46)
	lichtje(w[0] + 2, w[1] - 42, 24, 34)
	lichtje(w[0] + 2, w[1] - 12, 30, 40, Palet.LICHT)
	lichtje(w[0] - 12, w[1], 31, 30)

## Een plaat van een dier zoals het in de kast ligt (kast/beeld/dieren/<id>.png): zo is het hier precies hetzelfde dier als in een verhaal.
func _uit_de_kast(dier: String, naam: String) -> Art.Plaat:
	var pad_ := ProjectSettings.globalize_path("res://").path_join("../../kast/beeld/dieren/" + dier)
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad_ + ".json")).platen[naam]
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(pad_ + ".png"))
	img.convert(Image.FORMAT_RGBA8)
	return Art.Plaat.new(img.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)
