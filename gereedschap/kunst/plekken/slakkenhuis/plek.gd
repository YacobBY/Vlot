# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Binnen in het huisje van Krul (Hup, verhaal 2): een gangetje van parelmoer dat naar binnen toe rond krult en steeds kleiner en donkerder wordt. De achtergrond is een som: texturen.gd.
## Toch is het een echt huisje: een kapstok met heel kleine hoedjes, een schilderijtje van een blaadje sla, een lampje en een matje. Alles wat met mmm begint is los.
const Tex := preload("res://plekken/slakkenhuis/texturen.gd")
const O := Tex.O

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "Het huisje van Krul", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": false,
		"vloer": vv([[22, 284], [60, 268], [110, 262], [170, 262], [222, 268], [254, 286], [262, 344], [10, 344]]),
		"staan": {"speler": v(150, 326) + [1], "maatje": v(104, 300) + [0], "mier": v(224, 290) + [3], "midden": v(150, 276) + [0]},        # mier: boven op haar koffer
		"eigen_zit": ["midden", "mier"],
		"uitgangen": [{"id": "buiten", "naar": "beekweg", "vlak": [0, 322, 44, 36], "loop": v(34, 336), "richting": "voor"}],
		"grapjes": [
			{"id": "lampje", "ding": "lampje", "vlak": [171, 46, 39, 44], "geluid": "tik", "doet": b_("lampje", [[1, 1400], [0, 200], [1, 300], [0, 100]])},
			{"id": "kapstok", "ding": "kapstok", "geluid": "klik", "doet": [{"schud": 1}] + b_("kapstok", [[1, 190], [0, 120], [1, 160], [0, 100]])},
			{"id": "schilderijtje", "ding": "schilderijtje", "vlak": [54, 82, 40, 42], "geluid": "hap", "doet": b_("schilderijtje", [[1, 420], [2, 420], [3, 1100], [0, 100]]) + [{"deeltjes": "blad"}]},
			{"id": "koffer", "ding": "koffer", "geluid": "klik", "doet": b_("koffer", [[1, 1500], [0, 100]]) + [{"deeltjes": "stof"}]},
			{"id": "maan", "ding": "papiermaan", "vlak": [222, 0, 48, 98], "geluid": "papier", "doet": b_("papiermaan", [[1, 200], [2, 200], [3, 200], [2, 200], [1, 200], [0, 100]])}],
		"verstop": [
			{"id": "achter_mand", "x": v(44, 288)[0], "z": v(44, 288)[1], "y": 0, "achter": "mand"},
			{"id": "achter_koffer", "x": v(226, 290)[0], "z": v(226, 290)[1], "y": 0, "achter": "koffer"},
			{"id": "onder_mat", "x": v(140, 312)[0], "z": v(140, 312)[1], "y": 0, "achter": ""},
			{"id": "in_de_krul", "x": v(150, 264)[0], "z": v(150, 264)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Tex.parel(x, y - BOVEN))

const PLAT := {"ver": true, "blok": false, "schaduw": false, "lus": false}

func bouw() -> void:
	maat(270, 360, O)
	for y in 3: for x in b: punt(x, y, Tex.parel(x, y))
	grond("eigen/parel", 0)
	# --- plat op de vloer en aan de wand
	ding("voetjes", "voetjes_", 0, 0, 1, {"als": "voetjes", "y": 0}.merged(PLAT))
	los("kapstok", "kapstok_", Vector2(74, 152), 2, PLAT)
	los("schilderijtje", "schilderijtje", Vector2(74, 104), 4, PLAT)
	los("lampje", "lampje_", Vector2(190, 50), 2, PLAT)
	los("papiermaan", "maan_", Vector2(246, 0), 4, PLAT.merged({"lus": true, "ms": 520}, true))
	los("mat", "mat_", Vector2(140, 312), 1, {"ver": true, "blok": false, "schaduw": false})
	for i in 6: los("glinster%d" % i, "glinster_", [Vector2(30, 60), Vector2(118, 30), Vector2(222, 178), Vector2(96, 190), Vector2(178, 214), Vector2(36, 214)][i], 4, {"als": "glinster", "ver": true, "blok": false, "schaduw": false, "ms": [300, 360, 420, 340, 390, 450][i]})
	# --- op de vloer
	los("mand", "mand_", Vector2(54, 300), 1, {})
	los("muts", "muts_", Vector2(84, 332), 1, {"blok": false})
	los("koffer", "koffer_", Vector2(224, 306), 2, {"lus": false, "d": -24})
	# dezelfde beeldjes met een naam
	for q in [["lampje#uit", "lampje#0"], ["lampje#aan", "lampje#1"], ["koffer#dicht", "koffer#0"], ["koffer#open", "koffer#1"]]: verschoven(q[0], q[1], Vector2i.ZERO)
