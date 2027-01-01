# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De put (Hup, het spelletje De put), van dichtbij, in een bosje. Je kijkt erin: laag na laag stenen, steeds donkerder, en heel diep het water met een cirkel lucht erin.
## Boven de put hangt een emmer aan een tak. Het licht valt door de bladeren precies op de rand.
## Voor het spel: `water#1` tot `#3` is de rimpel van een stem (`water#0` is stil). `echo` en `kikker` beginnen als `niets`: zet_beeld("echo", "echo", true) laat de kringen stijgen, en
## `kikker#0` (twee ogen) tot `kikker#3` (hij kwaakt) laat hem over de rand kijken. `emmer#omhoog` en `emmer#omlaag` zijn `emmer#0` en `emmer#1`; in `emmer#2` zit de kikker. Alles in kunstpixels.
const Mijn := preload("res://plekken/put/modellen.gd")
const Bos := preload("res://texturen/bos.gd")
const Licht := preload("res://texturen/licht.gd")
const O := Vector2i(135, 92)
const PUT := Vector2(138, 196)
const GLOED := Color("#F6F5D6")

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De put in het bosje", "gebied": "dorp", "geluid": "wind",
		"vloer": vv([[4, 268], [36, 262], [52, 282], [92, 300], [138, 306], [184, 300], [224, 282], [240, 262], [266, 266], [266, 350], [4, 350]]),
		"staan": {"speler": v(106, 336) + [1], "maatje": v(166, 328) + [2], "links": v(30, 292) + [0], "rechts": v(244, 292) + [3], "op_de_rand": v(196, 236) + [3]},
		"eigen_zit": ["op_de_rand"],
		"uitgangen": [{"id": "weg", "naar": "beekweg", "vlak": [226, 300, 44, 50], "loop": v(246, 326), "richting": "rechts"}],
		"grapjes": [
			{"id": "emmer", "ding": "emmer", "vlak": [140, 88, 46, 72], "geluid": "plons", "doet": [{"schud": 1}, {"beeld": "emmer#1", "ms": 1500}, {"geluid": "druppel"}, {"beeld": "emmer#0", "ms": 100}],
				"derde": [{"beeld": "emmer#1", "ms": 1200}, {"geluid": "druppel"}, {"beeld": "emmer#2", "ms": 900}, {"geluid": "kwaak"}, {"schud": 1}, {"beeld": "emmer#2", "ms": 900}, {"geluid": "plons"}, {"beeld": "emmer#1", "ms": 900}, {"beeld": "emmer#0", "ms": 100}]},
			{"id": "water", "ding": "water", "vlak": [116, 192, 60, 36], "geluid": "druppel", "doet": b_("water", [[1, 150], [2, 150], [3, 150], [1, 150], [2, 150], [3, 150], [0, 100]])},
			{"id": "vogel", "ding": "vogel", "vlak": [76, 24, 40, 38], "geluid": "piep", "doet": b_("vogel", [[1, 400], [2, 500], [0, 200], [2, 500], [3, 120], [0, 100]])},
			{"id": "varen", "ding": "varen", "vlak": [224, 214, 46, 40], "geluid": "ritsel", "doet": b_("varen", [[1, 160], [2, 160], [1, 160], [2, 160], [0, 100]])},
			{"id": "paddo", "ding": "paddo", "vlak": [16, 236, 42, 36], "geluid": "plop", "doet": b_("paddo", [[1, 120], [2, 700], [1, 120], [0, 100]])},
			{"id": "vlinder", "ding": "vlinder", "vlak": [214, 162, 40, 38], "geluid": "vleugels", "doet": [{"schuif": [-22, -24], "ms": 420}, {"wacht": 160}, {"schuif": [-24, 10], "ms": 380}, {"wacht": 200}, {"schuif": [46, 14], "ms": 560}, {"terug": true}]},
			{"id": "kikker", "ding": "kikker", "vlak": [60, 188, 52, 44], "altijd": true, "geluid": "kwaak", "doet": b_("kikker", [[0, 500], [1, 700], [2, 500], [3, 420], [1, 300], [3, 420], [1, 400], [0, 300]]) + [{"beeld": "niets", "ms": 100}]}],
		"verstop": [
			_schuil("bij_de_boom", 46, 290), _schuil("bij_de_put", 90, 304), _schuil("rechts_van_de_put", 232, 276), _schuil("in_het_mos", 200, 338)],
	}

static func _schuil(id_: String, px: float, py: float, achter := "") -> Dictionary:
	var q := v(px, py)
	return {"id": id_, "x": q[0], "z": q[1], "y": 0, "achter": achter}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "y": 0, "blok": false, "schaduw": false, "spiegel": false}.merged(op, true))

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], {"blok": false, "spiegel": false, "y": 0}.merged(op, true))

func _ov(px: float, py: float, r: float) -> Gebied:
	var q := v(px, py)
	return ovaal(q[0], q[1], r, r)

## Boven het beeld gaat het dak van blad door: dezelfde boom, en daarachter nog meer plukken.
func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Palet.LOOF[5])
	for rij in 6:
		for i in 7:
			var n := Ruis.heel(i, rij, 9)
			var pl := _plaat("kroon", {"zaad": 1 + n % 4})
			var diep := 1.0 - 0.05 * (5 - rij)                                # naar boven toe steeds meer in de schaduw
			_plak(pl.img, i * 48 - 14 + rij % 2 * 24 + n % 19 - 9 + pl.dx, rij * 20 - 2 + n / 19 % 15 - 7 + pl.dy, -1, Vector3(diep - 0.02, diep, diep))
	var boom := _plaat("boom", {})
	var w := v(14, 212)
	var q := Vector2i(O.x + (w[0] - w[1]) * 2, O.y + w[0] + w[1] + BOVEN)
	_plak(boom.img, q.x + boom.dx, q.y + boom.dy)

func bouw() -> void:
	maat(270, 360, O)
	# --- ver weg: warm licht achter de bomen
	lucht([Color("#B4DFE6"), Color("#C8E8DF"), Color("#DDF0D4"), Color("#EFF5CC"), Color("#FBF4C6"), Color("#FFF1C0")], 124, {"zaad": 4})
	verte("bos/ver", 116, 30, {"nevel": 0.60, "zaad": 3, "nevelkleur": GLOED})
	verte("eigen/poort_ver", 122, 122, {"nevel": 0.50, "zaad": 5, "nevelkleur": GLOED})
	verte("eigen/poort", 126, 126, {"zaad": 2, "nevel": 0.10, "nevelkleur": GLOED})
	# --- de grond
	grond("mos", 118, {"golf": 2.0})
	vlak(_ov(140, 250, 60).ruw(6.0, 20.0), "gras", {"rand": "gras/bos", "randbreed": 6.0, "rafel": 0.6})
	vlak(_ov(PUT.x, PUT.y + 42, 31).ruw(2.0, 12.0), "aarde/bospad", {"kleur": Color("#DDC59C"), "rafel": 0.5, "rand": "gras/wei", "randbreed": 1.2})
	pad(vv([[150, 296], [196, 314], [236, 322], [300, 318]]), 9, "aarde/bospad", {"kleur": Color("#DDC59C"), "rafel": 0.5})
	strooi(["spriet", "spriet_hoog", "pol", "klaver"], overal(), 150, {"op": ["gras", "mos"]})
	strooi(["madelief", "madelief_klein", "klokje"], _ov(140, 300, 60), 16, {"op": ["gras"], "groep": 3})
	strooi(["paddo_bruin", "takje", "blad_geel"], overal(), 12, {"op": ["mos"]})
	Licht.vlekjes(self, _ov(140, 270, 90), {"dicht": 0.42, "sterk": 0.30})
	na_grond(_schaduw_put)
	# --- om de put heen
	vast("struik", Vector2(214, 132), {"p": {"zaad": 4, "maat": 0.8}, "los": false})
	vast("struik", Vector2(262, 150), {"p": {"zaad": 9, "maat": 1.0}, "los": false})
	vast("varen_", Vector2(70, 158), {"p": {"zaad": 3, "maat": 0.8}, "los": false})
	vast("boom", Vector2(14, 212), {"los": false})
	vast("put_groot", PUT, {"los": true})
	los("water", "water", PUT, 4, {"lus": false, "d": 1})
	# --- boven en in de put
	los("stofjes", "stofjes", PUT + Vector2(6, 20), 4, {"ms": 520, "d": 2})
	los("emmer", "emmer_", PUT, 3, {"lus": false, "d": 4})
	for n in ["omhoog", "omlaag"]: verschoven("emmer#" + n, "emmer#%d" % ["omhoog", "omlaag"].find(n), Vector2i.ZERO)
	beeldje("niets", "niets")
	los("kikker", "kikker_", PUT + Vector2(-44, 31), 4, {"lus": false, "d": 6})
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	los("echo", "echo", PUT, 4, {"ms": 170, "d": 40})
	dingen[-1].merge({"plaat": "niets", "beeld": ["niets"]}, true)
	los("vogel", "vogel", Vector2(96, 58), 4, {"lus": false, "d": 200})
	los("varen", "varen_", Vector2(254, 250), 3, {"lus": false, "p": {"zaad": 5, "maat": 0.95}})
	los("paddo", "paddo", Vector2(38, 264), 3, {"lus": false})
	los("vlinder", "vlinder", Vector2(232, 184), 4, {"ms": 140, "d": 60})
	# --- vooraan
	vooraan("varen_", 4, 366, {"zaad": 3, "maat": 1.15})
	vooraan("varen_", 268, 368, {"zaad": 7, "maat": 1.05})
	Licht.stralen(self, 214, -40, {"hoek": 0.36, "lang": 300, "sterk": 0.22, "over": false, "aantal": 5, "open": 0.42})

## De put staat zwaar op de grond: een zachte schaduw links en onder.
func _schaduw_put() -> void:
	for y in range(200, 306):
		for x in range(20, 250):
			var q := Vector2(x - PUT.x + 9, y - PUT.y - 47)
			if (q / Vector2(103, 54)).length() < 1.0 and _laag[y * b + x] == GROND: punt(x, y, Color("#4C5C7C"), 0.30 if (q / Vector2(98, 50)).length() < 1.0 else 0.18)
