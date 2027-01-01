# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Op het dak, in het holst van de nacht (verhaal 1, hoofdstukje 5). Je staat op de loopplank onder de nok, naast de schoorsteen. Het is hier alleen nacht.
## Recht van voren geschilderd (schilder.gd), met losse dingen in nachtkleuren (modellen.gd). Van ver naar dichtbij: lucht, heuvel met lichtjes, daken en toren, onze nok, de pannen met de ladder.
const Schilder := preload("res://plekken/nachtdak/schilder.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")
const O := Vector2i(135, 96)

const LOOP := 287                ## op deze rij staan de voeten

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "Het dak", "gebied": "dorp", "geluid": "nacht", "grond": "hout",
		"vloer": [v(82, 281), v(264, 281), v(264, 293), v(82, 293)],
		"staan": {"speler": v(104, LOOP) + [1], "maatje": v(161, LOOP + 1) + [2], "vos": v(243, LOOP) + [3], "ladder": v(206, LOOP - 1) + [2]},
		"eigen_zit": ["ladder"],
		"uitgangen": [{"id": "omlaag", "naar": "dorpstuin", "vlak": [187, 296, 40, 62], "loop": v(206, LOOP), "richting": "voor"}],
		"grapjes": [
			{"id": "uil", "ding": "uil", "vlak": [22, 126, 36, 40], "geluid": "oehoe", "doet": b_("uil", [[1, 500], [2, 600], [3, 1200], [2, 300], [0, 100]])},
			{"id": "raam", "ding": "raam", "geluid": "klop", "doet": b_("raam", [[1, 600], [3, 500], [1, 260], [2, 1300], [0, 100]])},
			{"id": "ster", "ding": "ster", "vlak": [20, 30, 78, 52], "geluid": "glinster", "doet": b_("ster", [[1, 90], [2, 90], [3, 100], [4, 120], [5, 900], [0, 100]])},
			{"id": "dakpan", "ding": "dakpan", "vlak": [96, 312, 44, 44], "geluid": "klik", "doet": b_("dakpan", [[1, 700], [2, 600], [3, 300], [2, 220], [3, 300], [1, 300], [0, 100]])},
			{"id": "rook", "ding": "rook", "vlak": [63, 88, 38, 62], "geluid": "poef", "doet": [{"beeld": "rook#kring", "ms": 900}, {"beeld": "rook#0", "ms": 100}, {"deeltjes": "stof"}]}],
		"verstop": [
			{"id": "bij_schoorsteen", "x": v(86, 284)[0], "z": v(86, 284)[1], "y": 0, "achter": ""},
			{"id": "midden", "x": v(140, 290)[0], "z": v(140, 290)[1], "y": 0, "achter": ""},
			{"id": "bij_ladder", "x": v(198, 284)[0], "z": v(198, 284)[1], "y": 0, "achter": ""},
			{"id": "rechts", "x": v(254, 290)[0], "z": v(254, 290)[1], "y": 0, "achter": ""}],
	}

## Een los ding op een pixel. `rij`: sorteer hem alsof hij op die rij staat.
func los(ding_id: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var w := v(px, py)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "blok": false, "d": (float(op["rij"]) - py) if op.has("rij") else 0.0}.merged(op, true))

func bouw() -> void:
	maat(270, 360, O)
	na_grond(_schilder)
	# --- in de lucht
	var m := Schilder.MAAN
	for q in [[24, 20], [108, 42], [64, 70]]: los("twinkel%d" % q[0], "twinkel", q[0], q[1], 3, {"als": "twinkel", "ver": true, "ms": 520 + int(q[0]) * 3})
	los("ster", "ster", 34, 44, 6, {"ver": true, "lus": false})
	los("maan", "maan", m.x, m.y, 1, {"ver": true})
	los("haan", "haan", m.x, m.y, 3, {"ver": true, "ms": 520})
	los("letters", "letters", 168, 176, 4, {"ver": true, "ms": 360})
	los("raam", "raam", 236, 268, 4, {"ver": true, "lus": false})
	# --- bij de schoorsteen
	los("rook", "rook", 62, 152, 4, {"ms": 340, "rij": 262})
	beeldje("rook#kring", "rook", {"kring": true})
	los("uil", "uil", 40, 151, 4, {"lus": false, "rij": 263})
	# --- tegen het dak
	los("ladder", "ladder", 206, NOK_LADDER, 1, {"rij": 283})
	los("adder", "adder", 206, NOK_LADDER, 1, {"rij": 283})
	los("dakpan", "dakpan", 117, 343, 4, {"lus": false})
	# --- voor alles langs
	los("sneeuw", "sneeuw", 0, 0, 4, {"ms": 300, "rij": 900})
	Kleur.minder(self)

const NOK_LADDER := 264

func _schilder() -> void: _plak(Schilder.teken(), 0, 0, GROND)

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in h: for x in b: punt(x, y, Color("#181D46") if y < 40 or (y < 46 and (x + y) % 2) else (Color("#1A204B") if y < 92 or (y < 98 and (x + y) % 2) else Schilder.LUCHT[0]))
	for s in Schilder.sterren(44, BOVEN, 23): punt(s[0].x, s[0].y, Color("#FFF8E0"), s[1])
