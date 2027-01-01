# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De zolder van de drukkerij, waar Aanhaal de papegaai woont: recht van voren, onder een puntdak. Overal torens van kranten, vellen die aan lijntjes drogen, en een nest van repen in de hoek.
## In het midden hangt zijn schommelstok, precies voor het ronde raam: daarachter is de zee, waar hij nog nooit geweest is. Op de wand hangen plaatjes van buiten, uitgeknipt.
const Ruimte := preload("res://plekken/drukzolder/ruimte.gd")
const Spul := preload("res://plekken/drukzolder/spul.gd")
const NUL := Vector2i(135, 96)

func _v(px: float, py: float) -> Array:
	var q := Vector2((py - NUL.y + (px - NUL.x) / 2.0) / 2.0, (py - NUL.y - (px - NUL.x) / 2.0) / 2.0)
	return [snappedf(q.x, 0.1), snappedf(q.y, 0.1)]

func _staat(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
func _verstop(wie: String, px: float, py: float) -> Dictionary:
	var q := _v(px, py)
	return {"id": wie, "x": q[0], "z": q[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	return {
		"naam": "De drukzolder", "gebied": "monding", "binnen": true, "geluid": "zolder", "avond": false, "grond": "hout",
		"vloer": [_v(88, 250), _v(164, 250), _v(176, 288), _v(244, 294), _v(250, 340), _v(34, 340), _v(34, 326), _v(104, 322), _v(112, 282)],
		"staan": {"speler": _staat(112, 334, 1), "maatje": _staat(160, 308, 0), "gast": _staat(214, 326, 3), "onder_de_stok": _staat(138, 262, 0), "nest": _staat(214, 268, 3)},
		"eigen_zit": ["nest", "onder_de_stok"],
		"uitgangen": [{"id": "luik", "naar": "redactie", "vlak": [24, 280, 82, 42], "loop": _v(108, 326), "richting": "links"}],
		"grapjes": [
			{"id": "stok", "ding": "stok", "vlak": [100, 100, 70, 46], "geluid": "touw",
				"doet": [{"beeld": "stok#1", "ms": 320}, {"beeld": "stok#0", "ms": 160}, {"beeld": "stok#2", "ms": 320}, {"beeld": "stok#0", "ms": 160}, {"geluid": "tinkel"}, {"beeld": "stok#1", "ms": 320}, {"beeld": "stok#0", "ms": 160}, {"beeld": "stok#2", "ms": 320}, {"beeld": "stok#0", "ms": 100}]},
			{"id": "raam", "ding": "raam", "vlak": [96, 52, 78, 44], "geluid": "wind",
				"doet": [{"beeld": "raam#open", "ms": 150}, {"beeld": "raam#open1", "ms": 150}, {"beeld": "raam#open2", "ms": 150}, {"beeld": "raam#open3", "ms": 150}, {"geluid": "papier"}, {"beeld": "raam#open", "ms": 150}, {"beeld": "raam#open1", "ms": 150}, {"beeld": "raam#open2", "ms": 150}, {"beeld": "raam#open3", "ms": 150}, {"beeld": "raam#dicht", "ms": 100}, {"geluid": "bonk"}]},
			{"id": "torens", "ding": "torens", "vlak": [226, 104, 44, 76], "geluid": "papier", "doet": [{"beeld": "torens#wiebel", "ms": 220}, {"beeld": "torens#0", "ms": 160}, {"beeld": "torens#wiebel", "ms": 220}, {"beeld": "torens#0", "ms": 160}, {"deeltjes": "stof"}]},
			{"id": "nest", "ding": "nest", "geluid": "papier", "doet": [{"beeld": "nest#1", "ms": 260}, {"beeld": "nest#0", "ms": 200}, {"beeld": "nest#1", "ms": 260}, {"beeld": "nest#2", "ms": 700}, {"beeld": "nest#0", "ms": 100}]},
			{"id": "hoedje", "ding": "hoedje", "vlak": [189, 184, 36, 36], "geluid": "piep", "doet": [{"beeld": "hoedje#1", "ms": 300}, {"beeld": "hoedje#2", "ms": 900}, {"beeld": "hoedje#3", "ms": 150}, {"beeld": "hoedje#2", "ms": 600}, {"beeld": "hoedje#1", "ms": 200}, {"beeld": "hoedje#0", "ms": 100}],
				"derde": [{"beeld": "hoedje#1", "ms": 300}, {"beeld": "hoedje#2", "ms": 700}, {"geluid": "plop"}, {"beeld": "hoedje#4", "ms": 1000}, {"beeld": "hoedje#5", "ms": 150}, {"geluid": "piep"}, {"beeld": "hoedje#4", "ms": 900}, {"beeld": "hoedje#2", "ms": 300}, {"beeld": "hoedje#1", "ms": 200}, {"beeld": "hoedje#0", "ms": 100}]},
			{"id": "boekenwurm", "ding": "boekenwurm", "vlak": [36, 166, 40, 40], "geluid": "plop", "doet": [{"beeld": "boekenwurm#1", "ms": 400}, {"beeld": "boekenwurm#2", "ms": 900}, {"beeld": "boekenwurm#3", "ms": 150}, {"beeld": "boekenwurm#2", "ms": 700}, {"beeld": "boekenwurm#1", "ms": 250}, {"beeld": "boekenwurm#0", "ms": 100}]}],
		"verstop": [_verstop("in_het_licht", 136, 280), _verstop("bij_het_nest", 178, 292), _verstop("bij_de_torens", 96, 256), _verstop("vooraan", 150, 336), _verstop("bij_het_luik", 40, 332)],
	}

func bouw() -> void:
	maat(270, 360, NUL)
	na_grond(_schilder)
	beeldje("niets", "niets")
	_los("raam", Vector2i(135, 92), {"dicht": {}, "open": {"open": true}, "open1": {"open": true, "beeld": 1}, "open2": {"open": true, "beeld": 2}, "open3": {"open": true, "beeld": 3}}, {"ver": true})
	_los("zeeglans", Vector2i(135, 118), {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}}, {"ver": true})
	_lus("zeeglans", [0, 1, 2], 560)
	_los("lijntjes", Vector2i(135, 60), {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}}, {"rij": 200})
	_lus("lijntjes", [0, 1, 2, 3], 420)
	_los("torens", Vector2i(135, 236), {"0": {}, "wiebel": {"wiebel": 2}}, {"rij": 237})
	_los("boekenwurm", Vector2i(49, 186), {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}}, {"rij": 238, "model": "wurm"})
	_los("hoedje", Vector2i(207, 207), {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}, "4": {"beeld": 4}, "5": {"beeld": 5}}, {"rij": 238})
	_los("stok", Vector2i(135, 126), {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}}, {"rij": 240})
	_los("nest", Vector2i(214, 282), {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}}, {"rij": 262})
	_los("luik", Vector2i(64, 318), {"dicht": {}, "open": {"open": true}}, {"rij": 284})
	_los("stof", Vector2i(135, 210), {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}, "4": {"beeld": 4}, "5": {"beeld": 5}, "6": {"beeld": 6}, "7": {"beeld": 7}}, {"rij": 900})
	_lus("stof", range(8), 320)
	_los("hang", Vector2i(101, 158), {"": {}}, {"model": "niets", "rij": 239})      # aan de dwarsbalk kan Enzo hangen: dit is het punt waar zijn voeten zich vasthouden
	_straal()
	vooraan("voor", 135, 360)
	for q: Array in [[176, 280, 76], [0, 238, 80]]: _blok(q[0], q[1], q[2])

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Ruimte.teken().klaar(func(x: int, y: int) -> float: return Ruimte.licht(x, y - Ruimte.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var v := Ruimte.teken()
	Spul.uitgeknipt(v, Ruimte.BOVEN)
	Spul.op_de_vloer(v, Ruimte.BOVEN)
	var img: Image = v.klaar(func(x: int, y: int) -> float: return Ruimte.licht(x, y - Ruimte.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + Ruimte.BOVEN))
			_laag[y * b + x] = GROND if y >= Ruimte.VLOER else MUUR

## De bundel licht van het raam naar de plas op de vloer, half doorzichtig over alles heen.
func _straal() -> void:
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var m := Ruimte.RAAM
	for y in range(40, 300):
		for x in b:
			var t := clampf((y - m.y) / 172.0, 0.0, 1.0)
			var half := lerpf(36.0, 62.0, t)
			if y < m.y: half = sqrt(maxf(0.0, 37.0 * 37.0 - (y - m.y) * (y - m.y)))
			if y > 264: half = 62.0 * sqrt(maxf(0.0, 1.0 - pow((y - 264.0) / 34.0, 2.0)))
			var d := absf(x + 0.5 - m.x)
			if d > half: continue
			var s := 0.15 * (1.0 - t * 0.45)
			if d > half * 0.82: s *= 0.55 if (x + y) % 2 else 0.25
			if d < 1.6: s *= 0.4
			img.set_pixel(x, y, Color(Color("#FFF8DE"), snappedf(s, 0.03)))
	var r := img.get_used_rect()
	platen["straal"] = Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)
	dingen.append({"id": "straal", "plaat": "straal", "x": 0, "z": 0, "y": 0, "d": 143, "ver": false, "beeld": ["straal"], "ms": 0, "lus": false})

# ------------------------------------------------------------------ dingen neerzetten (zoals in plekken/leeszaal/plek.gd van Baab)

## Een los ding op pixel `px`, met al zijn beeldjes: {naam: instellingen}; het eerste staat er. `rij`: sorteer hem alsof hij op die rij staat.
func _los(id_: String, px: Vector2i, beelden: Dictionary, op := {}) -> void:
	var namen: Array = beelden.keys().map(func(n: String) -> String: return id_ + "#" + n if n != "" else "niets")
	for i in namen.size(): beeldje(namen[i], op.get("model", id_), beelden.values()[i])
	var w := voxel(px.x, px.y)
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op["rij"] - px.y if op.has("rij") else 0, "ver": op.get("ver", false), "beeld": [namen[0]], "ms": 200, "lus": false})

func _lus(id_: String, rij: Array, ms: int) -> void:
	for d in dingen: if d.id == id_: d.merge({"beeld": rij.map(func(k: Variant) -> String: return "%s#%s" % [id_, k]), "ms": ms, "lus": true}, true)

## Tussen deze kolommen kun je niet lopen, op rij `py`.
func _blok(px: float, py: float, breed: float) -> void:
	for x in range(int(px), int(px + breed) + 1, 10):
		var w := voxel(x, py)
		blok.append([w.x - 2.0, w.y - 2.0, w.x + 2.0, w.y + 2.0])
