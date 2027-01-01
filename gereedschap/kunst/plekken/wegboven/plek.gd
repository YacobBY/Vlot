# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Het weggetje van boven: het laatste beeld van Hup (verhaal 3, hoofdstukje 5). Bovenin het rabarberblad, de put en de stapstenen, in het midden de waslijn van Geit, en onderaan, waar de beek breed wordt,
## de daken van het dorp van Los. Heel klein kruipt Krul, een stukje voor hem uit rolt een o, en boven het dorp dwarrelt er nog veel meer neer.
## Dit is een stuk van de grote rivierkaart van het startblad (startblad/beeld/staand-dag.webp, getekend door onderdelen/rivier_kaart.gd): verandert die, bak dan deze plek opnieuw.
## Het is een plaat om naar te kijken; de gewone dieren zijn hier veel te groot. Los: `krultje` (2), `otje` (4), `dwarrel` (4).
const VAN := Vector2i(18, 218)                 ## de linkerbovenhoek op de kaart
const O := Vector2i(135, 96)
const PAD := [Vector2(122, 104), Vector2(86, 130), Vector2(42, 156), Vector2(8, 170)]      ## het weggetje, van de stapstenen naar links

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]
static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "Het weggetje, van boven", "gebied": "dorp", "geluid": "beek", "avond": false,
		"vloer": vv([[8, 130], [120, 110], [200, 190], [240, 214], [232, 300], [110, 250], [8, 214]]),
		"staan": {"speler": v(146, 200) + [1], "maatje": v(72, 190) + [0], "ver": v(208, 250) + [3]},
		"uitgangen": [{"id": "terug", "naar": "erf", "vlak": [180, 0, 88, 60], "loop": v(150, 150), "richting": "achter"}],
		"grapjes": [
			{"id": "krultje", "ding": "krultje", "vlak": [66, 104, 44, 40], "geluid": "slijm", "doet": b_("krultje", [[1, 300], [0, 200]])},
			{"id": "waslijn", "vlak": [182, 54, 66, 44], "geluid": "wapper", "doet": [{"deeltjes": "blad"}, {"wacht": 200}]},
			{"id": "koeien", "vlak": [164, 156, 62, 42], "geluid": "praat_koe_1", "doet": [{"deeltjes": "stof"}, {"wacht": 300}]},
			{"id": "toren", "vlak": [60, 226, 44, 70], "geluid": "ting", "doet": [{"deeltjes": "ster"}, {"wacht": 300}]},
			{"id": "vijver", "vlak": [134, 306, 72, 46], "geluid": "plons", "doet": [{"deeltjes": "druppel"}, {"wacht": 300}]},
			{"id": "stenen", "vlak": [120, 72, 54, 32], "geluid": "noot_1", "doet": [{"deeltjes": "druppel"}, {"wacht": 200}]}],
		"verstop": [
			{"id": "bij_bloesem", "x": v(98, 186)[0], "z": v(98, 186)[1], "y": 0, "achter": ""},
			{"id": "bij_koeien", "x": v(160, 186)[0], "z": v(160, 186)[1], "y": 0, "achter": ""},
			{"id": "onder_boom", "x": v(150, 250)[0], "z": v(150, 250)[1], "y": 0, "achter": ""},
			{"id": "op_pad", "x": v(60, 150)[0], "z": v(60, 150)[1], "y": 0, "achter": ""}],
	}

func _kaart() -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://").path_join("../../startblad/beeld/staand-dag.webp"))
	img.convert(Image.FORMAT_RGBA8)
	return img

func bouw_boven() -> void:
	maat(270, BOVEN)
	var k := _kaart()
	for y in BOVEN: for x in b: punt(x, y, k.get_pixel(x + VAN.x, y + VAN.y - BOVEN))

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := v(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id, "ver": true, "blok": false, "schaduw": false}.merged(op, true))

func bouw() -> void:
	maat(270, 360, O)
	var k := _kaart()
	for y in h: for x in b: punt(x, y, k.get_pixel(x + VAN.x, y + VAN.y))
	los("krultje", "krultje_", PAD[1], 2, {"lus": false})
	los("otje", "otje_", PAD[2] + Vector2(4, 0), 4, {"ms": 140})
	los("rook", "rook_", Vector2(21, 330), 4, {"ms": 420})
	los("dwarrel", "dwarrel_", Vector2(3, 205), 4, {"ms": 360})
