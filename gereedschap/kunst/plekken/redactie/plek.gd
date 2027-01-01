# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De redactie van De Bron, in Monding, recht van voren. De hele muur is prikbord; ervoor een groot bureau met een leeg vel, links de drukpers, rechts een raam over de haven met een lage zon.
## Alles is plat getekend met rijen en tonen (vel.gd), en waar alles staat is maten.gd. Loopplekken schrijf je op in pixels (`_v`).
const M := preload("res://plekken/redactie/maten.gd")
const Kamer := preload("res://plekken/redactie/kamer.gd")
const Spul := preload("res://plekken/redactie/spul.gd")
const NUL := Vector2i(135, 96)
const NACHTTINT := Vector3(0.50, 0.52, 0.72)      ## de muur is al blauw: gewoon avondblauw zou hem fel maken

func _v(px: float, py: float) -> Array:
	var q := Vector2((py - NUL.y + (px - NUL.x) / 2.0) / 2.0, (py - NUL.y - (px - NUL.x) / 2.0) / 2.0)
	return [snappedf(q.x, 0.1), snappedf(q.y, 0.1)]

func _staat(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
func _verstop(wie: String, px: float, py: float) -> Dictionary:
	var q := _v(px, py)
	return {"id": wie, "x": q[0], "z": q[1], "y": 0, "achter": ""}

func gegevens() -> Dictionary:
	return {
		"naam": "De redactie van De Bron", "gebied": "monding", "binnen": true, "geluid": "redactie", "avond": true, "grond": "hout",
		"vloer": [_v(14, 304), _v(104, 282), _v(214, 282), _v(222, 296), _v(258, 300), _v(258, 346), _v(14, 346)],
		"staan": {"speler": _staat(104, 330, 1), "maatje": _staat(154, 308, 0), "gast": _staat(206, 324, 3), "bij_pers": _staat(40, 312, 0), "bij_bord": _staat(150, 286, 1)},
		"eigen_zit": ["bij_bord", "bij_pers"],
		"uitgangen": [{"id": "buiten", "naar": "gracht", "vlak": [226, 300, 44, 60], "loop": _v(250, 330), "richting": "rechts"},
			{"id": "zolder", "naar": "drukzolder", "vlak": [0, 300, 40, 60], "loop": _v(20, 330), "richting": "links"}],
		"grapjes": [
			{"id": "pers", "ding": "pers", "vlak": [0, 124, 90, 168], "geluid": "pers",
				"doet": [{"beeld": "pers#1", "ms": 130}, {"beeld": "pers#2", "ms": 130}, {"beeld": "pers#3", "ms": 130}, {"beeld": "pers#0", "ms": 130}, {"beeld": "pers#1", "ms": 110}, {"beeld": "pers#2", "ms": 110}, {"beeld": "pers#3", "ms": 110}, {"beeld": "pers#0", "ms": 110}, {"beeld": "pers#1", "ms": 150}, {"beeld": "pers#2", "ms": 190}, {"beeld": "pers#3", "ms": 240}, {"beeld": "pers#0", "ms": 100}, {"schud": 1}]},
			{"id": "lamp", "ding": "lamp", "vlak": [146, 136, 62, 56], "geluid": "klik", "doet": [{"beeld": "lamp#aan", "ms": 1800}, {"geluid": "klik"}, {"beeld": "lamp#uit", "ms": 100}]},
			{"id": "schaar", "ding": "schaar", "vlak": [158, 196, 40, 36], "geluid": "knip", "doet": [{"beeld": "schaar#half", "ms": 120}, {"beeld": "schaar#open", "ms": 200}, {"beeld": "schaar#half", "ms": 90}, {"beeld": "schaar#dicht", "ms": 140}, {"beeld": "schaar#half", "ms": 90}, {"beeld": "schaar#open", "ms": 200}, {"beeld": "schaar#dicht", "ms": 100}, {"deeltjes": "blad"}],
				"derde": [{"beeld": "schaar#open", "ms": 90}, {"beeld": "schaar#dicht", "ms": 90}, {"beeld": "schaar#open", "ms": 90}, {"beeld": "schaar#dicht", "ms": 90}, {"beeld": "schaar#open", "ms": 90}, {"beeld": "schaar#dicht", "ms": 90}, {"geluid": "papier"}, {"beeld": "schaar#slinger", "ms": 2200}, {"deeltjes": "blad"}, {"beeld": "schaar#dicht", "ms": 100}]},
			{"id": "camera", "ding": "camera", "vlak": [226, 140, 44, 42], "geluid": "klik", "doet": [{"wacht": 200}, {"beeld": "camera#flits", "ms": 130}, {"beeld": "camera#0", "ms": 500}, {"beeld": "camera#foto", "ms": 1200}, {"beeld": "camera#0", "ms": 100}]},
			{"id": "mand", "ding": "mand", "vlak": [218, 256, 40, 38], "geluid": "papier", "doet": [{"schud": 1}, {"beeld": "mand#1", "ms": 140}, {"beeld": "mand#2", "ms": 140}, {"geluid": "plof"}, {"beeld": "mand#3", "ms": 1000}, {"beeld": "mand#0", "ms": 100}]},
			{"id": "stapel", "ding": "stapel", "vlak": [96, 172, 36, 38], "geluid": "papier", "doet": [{"schud": 2}, {"deeltjes": "stof"}]}],
		"verstop": [_verstop("onder_het_bureau", 152, 276), _verstop("bij_de_pers", 104, 296), _verstop("bij_de_mand", 214, 296), _verstop("vooraan", 150, 340), _verstop("bij_de_kast", 252, 306)],
	}

func bouw() -> void:
	maat(270, 360, NUL)
	tint = NACHTTINT
	Kamer.nacht = avond
	na_grond(_schilder)
	beeldje("niets", "niets")
	_los("prikbord", Vector2i(108, 168), {"leeg": {}, "vol": {"vol": true}}, {"ver": true})
	_los("raam", Vector2i(237, 168), {"dag": {}, "nacht": {"nacht": true}}, {"ver": true})
	_los("glinster", Vector2i(M.GLAS[0] + 22, 141), {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}}, {"ver": true})
	_lus("glinster", [0, 1, 2], 520)
	_los("camera", M.CAMERA, {"0": {}, "flits": {"beeld": 1}, "foto": {"beeld": 2}}, {"rij": 263})
	_los("stapel", M.STAPEL, {"laag": {}, "hoog": {"hoog": true}}, {"rij": 267})
	_los("schaar", M.SCHAAR, {"dicht": {}, "half": {"open": 1}, "open": {"open": 2}, "slinger": {"slinger": true}}, {"rij": 268})
	_los("lamp", M.LAMP, {"uit": {}, "aan": {"aan": true}}, {"rij": 269})
	_los("mand", M.MAND, {"0": {}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}})
	_los("pers", M.PERS, {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}})
	_los("stof", Vector2i(196, 190), {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "3": {"beeld": 3}, "4": {"beeld": 4}, "5": {"beeld": 5}, "6": {"beeld": 6}, "7": {"beeld": 7}}, {"rij": 900})
	_lus("stof", range(8), 320)
	_los("hang", Vector2i(182, 158), {"": {}}, {"model": "niets", "rij": 270})      # aan de arm van de lamp kan Enzo hangen: dit is het punt waar zijn voeten zich vasthouden
	_straal()
	vooraan("rol", 30, 374)
	vooraan("pakket", 236, 372)
	for q: Array in [[8, 290, 84], [96, 264, 116], [224, 288, 30]]: _blok(q[0], q[1], q[2])
	lichtjes.append([Vector2i(150, 214), 158, Palet.LICHT_D])
	if not avond:                                                            # 's avonds brandt de lamp en is het buiten nacht
		platen["lamp#aan@avond"] = nachtplaat(platen["lamp#aan"], M.LAMP)
		for d in dingen:
			match d.id:
				"lamp": d["avond"] = "lamp#aan@avond"
				"raam": d["avond"] = "raam#nacht"
				"straal", "stof": d["avond"] = "niets"

func bouw_boven() -> void:
	Kamer.nacht = avond
	maat(270, BOVEN)
	tint = NACHTTINT
	var img: Image = Kamer.teken().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h: for x in b:
		_kl[y * b + x] = Art.rgb(img.get_pixel(x, y))
		_laag[y * b + x] = MUUR
	if avond: _maak_avond()

func _schilder() -> void:
	var v := Kamer.teken()
	Spul.kast(v, M.BOVEN)
	Spul.bureau(v, M.BOVEN)
	var img: Image = v.klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR

## De baan avondlicht die door het raam de kamer in valt: half doorzichtig, over alles heen.
func _straal() -> void:
	if avond: return
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	for y in range(48, 330):
		for x in b:
			var s := y - 46.0
			var links := 220.0 - s * 0.94
			var rechts := 259.0 - s * 0.46
			if x < links or x > rechts: continue
			var u := (x - links) / (rechts - links)
			var t := 0.17 * (1.0 - s / 300.0)
			if minf(u, 1.0 - u) < 0.05 and (x + y) % 2: t *= 0.4
			if absf(u - 0.5) < 0.03: t *= 0.35
			if t > 0.012: img.set_pixel(x, y, Color(Color("#FFE3A8"), snappedf(t, 0.03)))
	var r := img.get_used_rect()
	platen["straal"] = Art.Plaat.new(img.get_region(r), r.position.x - o.x, r.position.y - o.y)
	dingen.append({"id": "straal", "plaat": "straal", "x": 0, "z": 0, "y": 0, "d": 890, "ver": false, "beeld": ["straal"], "ms": 0, "lus": false})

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
