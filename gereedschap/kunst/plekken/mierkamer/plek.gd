# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het middelste kamertje van het huisje van Krul (Hup, verhaal 2, hoofdstukje 4): rond, klein, roze. Hier zit Mier al drie dagen op haar koffer op de bus te wachten.
## De wand en de vloer zijn een som (texturen.gd). Los: `koffer` (dicht, open), `streepjes` (drie, vier, half uitgeveegd), `stokmaan` (maan, en de achterkant is een zon), `lampje / raampje` (dezelfde plek:
## een lampje, of een rond raampje met een gordijntje), `voetstapjes`, `plankje`.
const Tex := preload("res://plekken/mierkamer/texturen.gd")
const O := Tex.O
const LAMP := Vector2(212, 66)
const KOFFER := Vector2(140, 276)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "Het middelste kamertje", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": false,
		"vloer": vv([[20, 262], [60, 244], [110, 236], [170, 236], [222, 246], [256, 268], [262, 344], [10, 344]]),
		"staan": {"speler": v(176, 328) + [2], "maatje": v(104, 322) + [1], "mier": v(KOFFER.x + 1, KOFFER.y - 16) + [0], "links": v(58, 296) + [0], "bij_raam": v(216, 288) + [2]},
		"eigen_zit": ["mier", "links", "bij_raam"],
		"uitgangen": [{"id": "gang", "naar": "slakkenhuis", "vlak": [0, 142, 56, 104], "loop": v(44, 262), "richting": "links"}],
		"grapjes": [
			{"id": "koffer", "ding": "koffer", "geluid": "klik", "doet": b_("koffer", [[1, 1500], [0, 100]]) + [{"deeltjes": "stof"}]},
			{"id": "streepjes", "ding": "streepjes", "vlak": [70, 178, 46, 38], "geluid": "krijt", "doet": b_("streepjes", [[1, 1300], [2, 400], [0, 100]])},
			{"id": "stokmaan", "ding": "stokmaan", "vlak": [214, 176, 50, 68], "geluid": "papier", "doet": b_("stokmaan", [[2, 120], [3, 1400], [2, 120], [0, 100]])},
			{"id": "lampje", "ding": "lampje", "vlak": [192, 62, 40, 44], "geluid": "tik", "doet": b_("lampje", [[0, 300], [1, 300], [0, 200], [1, 100]])},
			{"id": "plankje", "ding": "plankje", "vlak": [104, 128, 56, 40], "geluid": "tik", "doet": b_("plankje", [[1, 120], [0, 120], [1, 120], [0, 300], [2, 900], [0, 100]])},
			{"id": "wand", "vlak": [110, 30, 74, 70], "geluid": "ting", "doet": [{"deeltjes": "ster"}, {"wacht": 200}]}],
		"verstop": [
			{"id": "achter_koffer", "x": v(140, 262)[0], "z": v(140, 262)[1], "y": 0, "achter": "koffer"},
			{"id": "bij_maan", "x": v(236, 258)[0], "z": v(236, 258)[1], "y": 0, "achter": "stokmaan"},
			{"id": "op_kleedje", "x": v(110, 300)[0], "z": v(110, 300)[1], "y": 0, "achter": ""},
			{"id": "bij_gang", "x": v(50, 274)[0], "z": v(50, 274)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Tex.kamer(x, y - BOVEN))

const PLAT := {"ver": true, "blok": false, "schaduw": false, "lus": false}

func bouw() -> void:
	maat(270, 360, O)
	for y in 3: for x in b: punt(x, y, Tex.kamer(x, y))
	grond("eigen/kamer", 0)
	zet("kleedje_", v(KOFFER.x, KOFFER.y + 12)[0], v(KOFFER.x, KOFFER.y + 12)[1], {"ver": true, "blok": false, "schaduw": false, "los": false})
	# --- aan de wand
	los("plankje", "plankje_", Vector2(132, 156), 3, PLAT)
	los("streepjes", "streepjes_", Vector2(92, 197), 3, PLAT)
	los("lampje", "lampje_", LAMP, 2, PLAT)
	los("raampje", "raampje_", LAMP, 2, PLAT)
	los("voetstapjes", "voetstapjes_", Vector2(O), 1, PLAT)
	for i in 5: los("glinster%d" % i, "glinster_", [Vector2(74, 64), Vector2(176, 30), Vector2(248, 138), Vector2(118, 112), Vector2(40, 108)][i], 4, {"als": "glinster", "ver": true, "blok": false, "schaduw": false, "ms": [300, 360, 420, 340, 390][i]})
	los("stofjes", "stofje_", Vector2(196, 150), 8, {"ver": true, "blok": false, "schaduw": false, "ms": 380})
	# --- op de vloer
	los("stokmaan", "stokmaan_", Vector2(238, 252), 4, {"lus": false, "blok": false, "schaduw": false})
	los("koffer", "koffer_", KOFFER, 2, {"lus": false, "d": -20})
	for q in [["lampje#uit", "lampje#0"], ["lampje#aan", "lampje#1"], ["koffer#dicht", "koffer#0"], ["koffer#open", "koffer#1"], ["raampje#dicht", "raampje#0"], ["raampje#open", "raampje#1"], ["stokmaan#maan", "stokmaan#0"], ["stokmaan#zon", "stokmaan#3"]]: verschoven(q[0], q[1], Vector2i.ZERO)
