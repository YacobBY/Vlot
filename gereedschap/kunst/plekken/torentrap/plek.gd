# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De trap in de klokkentoren van Praatum, recht van voren. Drie houten trappen in een zigzag, een touw door het midden, een raampje met een baan
## licht vol stof. Beneden de deur naar het plein, boven een open boog naar de klok. Waar alles staat: maten.gd; het tekenen zelf: toren.gd en spul.gd.
## Wat er pas later is (het witte gat, de sporen in het stof) begint als `niets`: zet_beeld("gat", "gat#0").
const M := preload("maten.gd")
const Toren := preload("toren.gd")
const Spul := preload("spul.gd")

static func _v(px: float, py: float) -> Array:
	var s := py - M.NUL.y
	var q := (px - M.NUL.x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func gegevens() -> Dictionary:
	var staan := {}
	# beneden sta je op de vloer; `halverwege` en `boven` zijn de overlopen, `links` de overloop ertussen; `luiaard` hangt dwars over de middelste trap
	for q: Array in [["speler", 170, 330, 2], ["maatje", 116, 338, 0], ["deur", 212, 312, 3], ["hoek", 66, 330, 0], ["halverwege", 219, 221, 3], ["links", 51, 145, 0], ["boven", 219, 71, 3],
			["luiaard", M.LUIAARD.x, M.LUIAARD.y, 2], ["trap_onder", 98, 290, 1], ["trap_midden", 158, 206, 2], ["trap_hoog", 120, 118, 1]]:
		staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	return {
		"naam": "De torentrap", "gebied": "praatum", "binnen": true, "geluid": "binnen", "grond": "hout",
		"vloer": [[36, 312], [234, 312], [256, 328], [256, 348], [14, 348], [14, 328]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": ["deur", "hoek", "halverwege", "links", "boven", "luiaard", "trap_onder", "trap_midden", "trap_hoog"],
		"uitgangen": [
			{"id": "deur", "naar": "praatplein", "vlak": [192, 242, 48, 62], "loop": _v(214, 316), "richting": "deur"},
			{"id": "boven", "naar": "klokkamer", "vlak": [196, 0, 46, 76], "loop": _v(64, 318), "richting": "achter"}],
		"grapjes": [
			{"id": "touw", "ding": "touw", "vlak": [118, 200, 36, 92], "geluid": "zwiep", "doet": [{"beeld": "touw#1", "ms": 260}, {"beeld": "touw#0", "ms": 160}, {"beeld": "touw#2", "ms": 260}, {"beeld": "touw#0", "ms": 100}]},
			{"id": "spin", "ding": "spin", "vlak": [36, 180, 48, 48], "geluid": "plop", "doet": [{"beeld": "spin#3", "ms": 700}, {"beeld": "spin#1", "ms": 160}, {"beeld": "spin#2", "ms": 400}, {"beeld": "spin#0", "ms": 100}]},
			{"id": "kraak1", "ding": "kraak1", "vlak": [90, 250, 40, 40], "geluid": "krak", "doet": [{"beeld": "kraak1#1", "ms": 260}, {"deeltjes": "stof"}, {"beeld": "kraak1#0", "ms": 120}, {"beeld": "kraak1#1", "ms": 160}, {"beeld": "kraak1#0", "ms": 100}]},
			{"id": "kraak2", "ding": "kraak2", "vlak": [146, 176, 40, 40], "geluid": "krak", "doet": [{"beeld": "kraak2#1", "ms": 260}, {"deeltjes": "stof"}, {"beeld": "kraak2#0", "ms": 120}, {"beeld": "kraak2#1", "ms": 160}, {"beeld": "kraak2#0", "ms": 100}]},
			{"id": "raam", "vlak": [194, 92, 40, 46], "geluid": "vleugels", "doet": [{"deeltjes": "stof"}, {"wacht": 200}, {"deeltjes": "stof"}]},
			{"id": "muizengat", "vlak": [150, 272, 36, 34], "geluid": "piep", "doet": [{"wacht": 300}, {"deeltjes": "kruimel"}]}],
		"verstop": [
			{"id": "bij_deur", "x": _v(184, 318)[0], "z": _v(184, 318)[1], "y": 0, "achter": ""},
			{"id": "bij_emmer", "x": _v(80, 322)[0], "z": _v(80, 322)[1], "y": 0, "achter": ""},
			{"id": "voor_links", "x": _v(40, 342)[0], "z": _v(40, 342)[1], "y": 0, "achter": ""},
			{"id": "voor_rechts", "x": _v(236, 340)[0], "z": _v(236, 340)[1], "y": 0, "achter": ""}],
	}

func _schilder(img: Image, y0 := 0) -> void:
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.5: punt(x, y + y0, c)

## Boven het beeld gaat de toren gewoon door, steeds donkerder, met twee dikke balken.
func bouw_boven() -> void:
	maat(270, BOVEN)
	var d := Toren.Doek.new(270, BOVEN)
	Toren.muren(d, BOVEN)
	for y0: int in [22, 74]:
		for x in 270:
			for i in 15: d.zet(x, y0 + i, Toren.R.HOUT, Toren.nerf(x, y0 + i, [0.8, 2.2, 2.4, 2.4, 2.5, 2.5, 2.6, 2.6, 2.6, 2.7, 2.7, 2.9, 3.0, 3.4, 5.0][i], 4))
			for i in 9: if y0 + 15 + i < BOVEN: d.tint(x, y0 + 15 + i, 1.4 - i * 0.14)
	_schilder(d.klaar(func(x: int, y: int) -> float: return minf(Toren.licht(x, y - BOVEN), 5.9)))
	var t := Spul.touw(0).img
	for y in BOVEN:
		for x in range(-3, 4):
			var k := t.get_pixel(t.get_width() / 2 + x, posmod(y - BOVEN, 10)) if absi(x) < t.get_width() / 2 else Color(0, 0, 0, 0)
			if k.a > 0.5: punt(M.TOUW_X + x, y, k.lerp(Color("#2D263A"), clampf((BOVEN - y) / 130.0, 0.0, 0.8)))

func bouw() -> void:
	maat(270, 360, M.NUL)
	var d := Toren.teken()
	_schilder(d.klaar(func(x: int, y: int) -> float: return Toren.op_vloer(x, y) if y >= Toren.plint(x) else Toren.licht(x, y)))
	var h1 := Spul.hoekje()
	_plak(h1.img, h1.dx, h1.dy)
	# --- wat los is
	_los("kraak1", [Spul.kraak(0, 0), Spul.kraak(0, 1)], {"ver": true})
	_los("kraak2", [Spul.kraak(1, 0), Spul.kraak(1, 1)], {"ver": true})
	_los("spin", [0, 1, 2, 3].map(func(k: int) -> Art.Plaat: return Spul.spin(k)), {"ver": true, "ms": 520, "rij": [0, 1, 2, 1]})
	_los("sporen", [Spul.sporen()], {"ver": true})
	_los("gat", [Spul.gat()], {"ver": true})
	_los("touw", [0, 1, 2].map(func(k: int) -> Art.Plaat: return Spul.touw(k)), {"voet": 306})
	_los("straal", [Spul.straal()], {"voet": 360, "diep": 900})
	_los("stof", [0, 1, 2, 3].map(func(k: int) -> Art.Plaat: return Spul.stof(k)), {"voet": 360, "diep": 901, "ms": 460, "rij": [0, 1, 2, 3]})
	beeldje("niets", "niets")
	for q in dingen: if q.id in ["gat", "sporen"]: q.merge({"plaat": "niets", "beeld": ["niets"]}, true)

## Een los ding met zijn platen, die hun hoek in beeldpixels hebben. `voet`: de rij waarop het staat (voor de diepte); `rij`: deze beeldjes om de beurt.
func _los(id_: String, rij_: Array, op := {}) -> void:
	var w := voxel(M.NUL.x, op.get("voet", 300))
	var p := pixel(w.x, w.y)
	var namen: Array = []
	for i in rij_.size():
		var q: Art.Plaat = rij_[i]
		platen["%s#%d" % [id_, i]] = Art.Plaat.new(q.img, q.dx - p.x, q.dy - p.y)
		namen.append("%s#%d" % [id_, i])
	var beeld: Array = op["rij"].map(func(i: int) -> String: return namen[i]) if op.has("rij") else [namen[0]]
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": beeld, "ms": op.get("ms", 300), "lus": beeld.size() > 1})
