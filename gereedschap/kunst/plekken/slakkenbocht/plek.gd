# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Een bocht verder in het huisje van Krul (Hup, verhaal 2, hoofdstukje 3): tussen het gangetje (slakkenhuis) en het kamertje van Mier (mierkamer). Overdag de middelste bocht; `avond` is de laatste,
## bijna donker, met twee oogjes erin. Los: `stap1` tot `stap4` (groepjes natte voetstapjes, steeds dieper; beeld 1 glimt) en `oogjes` (open, dicht, boos; alleen in de laatste bocht).
const Tex := preload("res://plekken/slakkenbocht/texturen.gd")
const Mod := preload("res://plekken/slakkenbocht/modellen.gd")
const O := Vector2i(135, 96)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var gr: Array = []
	for i in 4:
		var q := Mod.plek(i)
		gr.append({"id": "stap%d" % (i + 1), "ding": "stap%d" % (i + 1), "vlak": [maxi(int(q.x) - 22, 0), int(q.y) - 20, 44, 40], "geluid": "tik", "doet": b_("stap%d" % (i + 1), [[1, 420], [0, 100]])})
	return {
		"naam": "Een bocht verder", "gebied": "dorp", "binnen": true, "geluid": "binnen", "avond": true,
		"vloer": vv([[20, 290], [250, 290], [262, 346], [8, 346]]),
		"staan": {"speler": v(186, 330) + [1], "maatje": v(92, 322) + [0], "links": v(40, 330) + [0]},
		"eigen_zit": ["links"],
		"uitgangen": [{"id": "terug", "naar": "slakkenhuis", "vlak": [0, 300, 60, 60], "loop": v(40, 326), "richting": "voor"}, {"id": "verder", "naar": "mierkamer", "vlak": [84, 108, 56, 56], "loop": v(150, 300), "richting": "achter"}],
		"grapjes": gr + [{"id": "wand", "vlak": [196, 30, 70, 60], "geluid": "ting", "doet": [{"deeltjes": "ster"}, {"wacht": 200}]}],
		"verstop": [
			{"id": "onder1", "x": v(70, 318)[0], "z": v(70, 318)[1], "y": 0, "achter": ""}, {"id": "onder2", "x": v(130, 336)[0], "z": v(130, 336)[1], "y": 0, "achter": ""},
			{"id": "onder3", "x": v(200, 316)[0], "z": v(200, 316)[1], "y": 0, "achter": ""}, {"id": "onder4", "x": v(236, 336)[0], "z": v(236, 336)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "ver": true, "blok": false, "schaduw": false, "lus": false}.merged(op, true))

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in BOVEN: for x in b: punt(x, y, Tex.bocht(x, y - BOVEN, avond))

func bouw() -> void:
	tint = Vector3(0.72, 0.66, 0.78)
	maat(270, 360, O)
	for y in h: for x in b: punt(x, y, Tex.bocht(x, y, avond))
	for i in 4: los("stap%d" % (i + 1), "stap_", Mod.plek(i), 2, {"p": {"nr": i}})
	los("oogjes", "oogjes_", Tex.MIDDEN[1], 3)
	for i in 5: los("glinster%d" % i, "glinster_", [Vector2(40, 60), Vector2(214, 72), Vector2(238, 196), Vector2(60, 232), Vector2(186, 262)][i], 4, {"als": "glinster", "lus": true, "ms": [300, 360, 420, 340, 390][i]})
