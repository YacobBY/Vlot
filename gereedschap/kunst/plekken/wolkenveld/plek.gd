# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Boven op de wolken, in de ochtend. Hier wordt het weer gemaakt: links de klos waar de regenboog op zit, vooraan de kist met onweer, rechts de grote gieter voor de regen, en achteraan het bed van de zon.
## In het midden staat een ladder die tegen de maan leunt. Door het gat zie je heel diep beneden het dorp aan de rivier.
##   wolk.gd  het veld, de torens en de kussens     modellen.gd  alles wat los staat     beesten.gd  de gieter
## Standen (zet_beeld): `regenboog` "regenboog#half" of "regenboog#heel"; `onweerskist` "onweerskist#dicht" "#kier" "#open"; `zon` "zon#slaapt" "zon#wakker" "zon#knipoog"; `wolkenschaap` "wolkenschaap#slaapt" "#kijkt" "#blaat"; `gieter` "gieter#0" staat, "gieter#1" "gieter#2" "gieter#3" giet; `maan` "maan#slaapt" "maan#kijkt".
const K := preload("res://plekken/onderwater/kwast.gd")
const Wolk := preload("res://plekken/wolkenveld/wolk.gd")
const O := Vector2i(135, 104)

const LUCHT_ := [Color("#7DB0E6"), Color("#92BEEB"), Color("#A9CCEF"), Color("#C1D9F2"), Color("#D8E2F1"), Color("#ECE3EC"), Color("#FBE4DD"), Color("#FFE8CC"), Color("#FFF0C6")]
const HOGER := [Color("#4F82C8"), Color("#5E91D2"), Color("#6DA0DC"), Color("#7DB0E6")]

const KLOS := Vector2(30, 232)
const KIST := Vector2(46, 314)
const ZON := Vector2(206, 198)
const GAT := Vector2(186, 268)
const GIETER := Vector2(241, 250)
const SCHAAP := Vector2(150, 224)
const MAAN := Vector2(131, 33)

static func v(px: float, py: float) -> Array: return K.v(px, py, O)
static func vv(l: Array) -> Array: return l.map(func(q: Array) -> Array: return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%s" % [naam, q[0]], "ms": q[1]})
static func plekje(naam: String, px: float, py: float, achter := "") -> Dictionary: return {"id": naam, "x": v(px, py)[0], "z": v(px, py)[1], "y": 0, "achter": achter}

func gegevens() -> Dictionary:
	return {
		"naam": "Het wolkenveld", "gebied": "wild", "geluid": "wind",
		"vloer": vv([[66, 252], [112, 236], [126, 250], [124, 280], [150, 302], [214, 304], [246, 300], [254, 344], [70, 346], [84, 320], [78, 296]]),
		"staan": {"speler": v(110, 298) + [0], "maatje": v(160, 328) + [0], "gast": v(98, 342) + [0], "gat": v(218, 320) + [2], "ladder": v(98, 250) + [1]},
		"uitgangen": [{"id": "ladder", "naar": "", "vlak": [88, 70, 48, 150], "loop": v(100, 246), "richting": "achter"}],
		"grapjes": [
			{"id": "zon", "ding": "zon", "vlak": [162, 112, 88, 84], "geluid": "gaap", "doet": b_("zon", [["wakker", 900], ["knipoog", 420], ["wakker", 600]]) + [{"deeltjes": "ster"}] + b_("zon", [["slaapt", 100]])},
			{"id": "gieter", "ding": "gieter", "geluid": "regen", "doet": b_("gieter", [[1, 180], [2, 180], [3, 180], [1, 180], [2, 180], [3, 180], [1, 180], [2, 180], [0, 100]])},
			{"id": "onweerskist", "ding": "onweerskist", "geluid": "donder", "doet": [{"schud": 2}] + b_("onweerskist", [["kier", 320], ["dicht", 200], ["kier", 260], ["open", 1500]]) + [{"deeltjes": "druppel"}] + b_("onweerskist", [["kier", 160], ["dicht", 100]])},
			{"id": "regenboog", "ding": "regenboog", "vlak": [2, 72, 60, 106], "geluid": "tinkel", "doet": b_("regenboog", [["half1", 160], ["half", 160], ["half1", 160], ["heel", 1700], ["half", 100]]) + [{"deeltjes": "ster"}]},
			{"id": "klos", "ding": "klos", "geluid": "ratel", "doet": b_("klos", [[1, 110], [2, 110], [3, 110], [0, 110], [1, 110], [2, 110], [3, 110], [0, 100]])},
			{"id": "maan", "ding": "maan", "geluid": "tinkel", "doet": b_("maan", [["kijkt", 900], ["slaapt", 100]])},
			{"id": "wolkenschaap", "ding": "wolkenschaap", "geluid": "bee", "doet": b_("wolkenschaap", [["kijkt", 700], ["blaat", 500], ["kijkt", 500], ["slaapt", 100]])},
			{"id": "gat", "ding": "gat", "vlak": [140, 272, 84, 26], "geluid": "klok", "doet": [{"deeltjes": "blad"}]}],
		"verstop": [plekje("bij_klos", 70, 256), plekje("bij_kist", 92, 322), plekje("bij_gat", 134, 290), plekje("vooraan", 196, 338), plekje("voor_ladder", 116, 244)],
	}

# ------------------------------------------------------------------ bouwen

func los(ding_id: String, naam: String, q: Vector2, beelden := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beelden, {"als": ding_id, "blok": false, "schaduw": false}.merged(op, true))

func standen(ding_id: String, model: String, q: Vector2, beelden: Dictionary, op := {}) -> void:
	for n in beelden: beeldje("%s#%s" % [ding_id, n], model, beelden[n])
	var w := v(q.x, q.y)
	var lus: Array = op.get("lus", [beelden.keys()[0]]).map(func(k: Variant) -> String: return "%s#%s" % [ding_id, k])
	dingen.append({"id": ding_id, "plaat": lus[0], "x": w[0], "z": w[1], "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": lus, "ms": op.get("ms", 200), "lus": lus.size() > 1})

func vast(naam: String, q: Vector2, op := {}) -> void:
	var w := v(q.x, q.y)
	zet(naam, w[0], w[1], {"schaduw": false, "blok": false, "los": false}.merged(op, true))

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht(HOGER, BOVEN)
	for i in 26:                                          # hier boven zie je de laatste sterren van de nacht nog
		var q := Vector2i(Ruis.heel(i, 3, 5) % b, Ruis.heel(i, 4, 5) % 92)
		punt(q.x, q.y, Color("#FFF9E0"), 0.75 * (1.0 - q.y / 110.0))
		if i % 6 == 0: for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: punt(q.x + d.x, q.y + d.y, Color("#FFF9E0"), 0.3)

func bouw() -> void:
	maat(270, 360, O)
	lucht(LUCHT_, Wolk.EINDER + 2)
	for q: Array in [[210, 22, 120, 3, 0.5], [40, 40, 110, 7, 0.45], [226, 62, 90, 11, 0.5], [84, 92, 130, 5, 0.45]]: K.veeg(self, q[0], q[1], q[2], q[3], Color("#FFF8F0"), q[4])
	_gloed()
	grond("eigen/wolk", Wolk.EINDER, {"golf": 2.0})
	na_grond(_schaduwen)
	# --- torens van wolk in de verte
	vast("toren", Vector2(252, 142), {"ver": true, "p": {"breed": 96.0, "hoog": 70.0, "zaad": 4, "toon": 2.4}})
	vast("toren", Vector2(150, 138), {"ver": true, "p": {"breed": 70.0, "hoog": 22.0, "zaad": 9, "toon": 2.6}})
	vast("toren", Vector2(26, 142), {"ver": true, "p": {"breed": 104.0, "hoog": 56.0, "zaad": 7, "toon": 3.4}})
	los("ganzen", "ganzen", Vector2(212, 78), 4, {"ver": true, "ms": 240})
	# --- de regenboog, de maan en de ladder
	standen("regenboog", "regenboog", Vector2(0, 0), {"half": {}, "half1": {"beeld": 1}, "heel": {"heel": true}, "heel1": {"heel": true, "beeld": 1}}, {"ver": true, "lus": ["half", "half1"], "ms": 900})
	standen("maan", "maan_", MAAN, {"slaapt": {}, "kijkt": {"doet": "kijkt"}}, {"ver": true})
	standen("ladder", "ladder_", Vector2(0, 0), {"0": {}}, {"d": 222})
	los("klos", "klos", KLOS, 4, {"lus": false})
	# --- de zon in zijn bed
	vast("kussen", Vector2(200, 168), {"p": {"breed": 130.0, "hoog": 30.0, "zaad": 3, "toon": 2.2}})
	standen("zon", "zon_", ZON, {"slaapt": {}, "ademt": {"doet": "ademt"}, "wakker": {"doet": "wakker"}, "knipoog": {"doet": "knipoog"}}, {"lus": ["slaapt", "ademt"], "ms": 1300})
	# --- het gat, en de gieter erboven
	standen("gat", "gat_", GAT, {"0": {}}, {"ver": true})
	los("gieter", "gieter_", GIETER, 4, {"lus": false, "d": 30})
	# --- het onweer
	standen("onweerskist", "kist_", KIST, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}})
	for q: Array in [[KLOS, 8], [KIST, 10], [GIETER, 9]]:
		var w := voxel(q[0].x, q[0].y)
		blok.append([w.x - q[1], w.y - q[1], w.x + q[1], w.y + q[1]])
	# --- kussens langs de rand
	vast("kussen", Vector2(-2, 270), {"p": {"breed": 60.0, "hoog": 26.0, "zaad": 5}})
	standen("wolkenschaap", "wolkenschaap", SCHAAP, {"slaapt": {}, "kijkt": {"doet": "kijkt"}, "blaat": {"doet": "blaat"}})
	vast("kussen", Vector2(98, 226), {"p": {"breed": 50.0, "hoog": 13.0, "zaad": 8, "toon": 2.2}, "los": true, "d": 6})
	vooraan("kussen", 6, 366, {"breed": 110.0, "hoog": 30.0, "zaad": 11, "toon": 3.4})
	vooraan("kussen", 262, 368, {"breed": 120.0, "hoog": 34.0, "zaad": 14, "toon": 2.9})

## Waar de zon ligt is de hele lucht warm.
func _gloed() -> void:
	for y in range(30, Wolk.EINDER + 4):
		for x in b:
			var d := Vector2(x + 0.5 - ZON.x, (y + 0.5 - 146.0) * 1.2).length()
			var t := clampf(1.0 - d / 118.0, 0.0, 1.0)
			t = floorf(t * 5.0 + (0.5 if (x + y) % 2 else 0.0)) / 5.0
			if t > 0.0: punt(x, y, Color("#FFF0B8"), t * 0.55)

func _schaduwen() -> void:
	for q: Array in [[KLOS.x - 8, KLOS.y, 34, 11], [KIST.x - 9, KIST.y + 1, 40, 14], [GIETER.x - 6, GIETER.y + 2, 32, 12], [92, 224, 22, 6], [GAT.x, GAT.y + 2, 60, 31], [SCHAAP.x - 4, SCHAAP.y, 40, 10]]:
		for y in range(int(q[1] - q[3]) - 2, int(q[1] + q[3]) + 3):
			for x in range(int(q[0] - q[2]) - 2, int(q[0] + q[2]) + 3):
				var d := Vector2((x + 0.5 - q[0]) / q[2], (y + 0.5 - q[1]) / q[3]).length() + (Ruis.vlek(x, y * 2.0, 7.0, 3) - 0.5) * 0.25
				if d < 1.0: punt(x, y, Color("#A9A6D6"), 0.42 if d < 0.66 else (0.28 if d < 0.85 or (x + y) % 2 else 0.14))
