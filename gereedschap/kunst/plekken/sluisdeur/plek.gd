# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## De sluisdeur van dichtbij (Tenzij, verhaal 2, hoofdstukje 4 en 5), in de middag en in de nacht. In sluiskade staat deze deur achter het water; hier sta je er vlak voor, op de stenen, en kun je er met je rug tegenaan duwen.
## De deur, de stenen en alles wat aan het hout hangt tekent onderdelen/tenzij_deur.gd (er is ook een los vel van: beeld/tenzij_deur). De emmer en de lantaarn komen uit de tas (beeld/tas7).
##   scheur                          de barst; weg = de deur is heel
##   straal#klein0 #klein1           het dunne straaltje (loopt vanzelf); straal#0 #1 #2 = zo spuit het als ze loslaten
##   oudbord, oudbord#weg            het oudste bordje met de twee putjes eronder (de letters: `schrijfvak`), en alleen de putjes
##   plank                           van Raaf: dan zie je de scheur niet meer              lap#1 tot en met #6   zo timmert Bever hem dicht
##   kijkgat#0 #1 #2                 achter de deur staat het water, dus er kijkt iemand doorheen; bij de derde tik spuugt hij (#spuugt0 en #spuugt1)
## Zes staplekken met hun rug tegen de deur: duw1 tot en met duw6, voor reiger@duwt, otter@duwt, wezel@duwt, schildpad@duwt, raaf@duwt en bever@duwt.
const T := preload("res://onderdelen/tenzij_deur.gd")
const TINT := Vector3(0.36, 0.42, 0.70)
const LANTAARN := Vector2i(22, 336)
const EMMER := Vector2i(250, 338)
const KIJKGAT := Vector2i(204, 194)

func _nul() -> Vector2i: return Vector2i(135, 300)
static func _op_deur(naam: String) -> Vector2i: return Vector2i(T.ANKER[naam][0], T.ANKER[naam][1])

func gegevens() -> Dictionary:
	var plekken := {"speler": _sta(126, 324, 1), "maatje": _sta(68, 340, 0), "bever": _sta(200, 318, 3)}
	for i in 6: plekken["duw%d" % (i + 1)] = _sta(T.ANKER["staan"][i][0], T.ANKER["staan"][i][1], 0 if i < 3 else 3)
	return {
		"naam": "De sluisdeur", "gebied": "regelrecht", "geluid": "water", "grond": "steen", "avond": true,
		"vloer": [_v(12, 346), _v(258, 346), _v(258, 284), _v(12, 284)],
		"staan": plekken, "eigen_zit": ["duw1", "duw2", "duw3", "duw4", "duw5", "duw6"],
		"uitgangen": [{"id": "kade", "naar": "sluiskade", "vlak": [0, 262, 38, 48], "loop": _v(14, 300), "richting": "links", "binnen": _v(60, 312)}],
		"grapjes": [
			{"id": "straal", "ding": "straal", "vlak": [50, 150, 46, 110], "geluid": "plons", "doet": [{"beeld": "straal#0", "ms": 140}, {"beeld": "straal#1", "ms": 140}, {"deeltjes": "druppel", "aantal": 5}, {"beeld": "straal#2", "ms": 140}, {"beeld": "straal#0", "ms": 140}, {"beeld": "straal#1", "ms": 140}, {"geluid": "druppel"}, {"beeld": "straal#klein0", "ms": 100}]},
			{"id": "oudbord", "ding": "oudbord", "vlak": [106, 58, 104, 52], "geluid": "klop", "doet": [{"schuif": [0, 1], "ms": 120}, {"schuif": [0, -2], "ms": 160}, {"terug": true}, {"deeltjes": "stof", "aantal": 3}]},
			{"id": "kijkgat", "ding": "kijkgat", "vlak": [184, 174, 40, 40], "geluid": "plop", "doet": [{"beeld": "kijkgat#1", "ms": 900}, {"beeld": "kijkgat#2", "ms": 140}, {"beeld": "kijkgat#1", "ms": 700}, {"beeld": "kijkgat#2", "ms": 120}, {"beeld": "kijkgat#0", "ms": 100}],
				# wie drie keer tikt krijgt antwoord
				"derde": [{"beeld": "kijkgat#1", "ms": 700}, {"beeld": "kijkgat#spuugt0", "ms": 160}, {"geluid": "plons"}, {"beeld": "kijkgat#spuugt1", "ms": 160}, {"deeltjes": "druppel", "aantal": 5}, {"beeld": "kijkgat#spuugt0", "ms": 160}, {"beeld": "kijkgat#spuugt1", "ms": 160}, {"beeld": "kijkgat#1", "ms": 800}, {"beeld": "kijkgat#2", "ms": 140}, {"beeld": "kijkgat#0", "ms": 100}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [2, 316, 40, 40], "geluid": "klik", "doet": [{"beeld": "lantaarn#aan", "ms": 500}, {"beeld": "lantaarn#uit", "ms": 140}, {"beeld": "lantaarn#aan", "ms": 600}, {"beeld": "lantaarn#uit", "ms": 100}]},
			{"id": "emmer", "ding": "emmer", "vlak": [230, 304, 40, 44], "geluid": "klop", "doet": [{"hop": 5}, {"geluid": "klop"}, {"schud": 1}]}],
		"verstop": [_verstop("bij_de_lantaarn", 46, 330, "lantaarn"), _verstop("bij_de_emmer", 226, 332, "emmer"), _verstop("onder_de_scheur", 92, 300), _verstop("voor", 158, 342)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = TINT
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("scheur", _op_deur("scheur"), func(_p: Dictionary) -> Art.Plaat: return T._scheur(), {"": {}}, ver)
	_los("kijkgat", KIJKGAT, _kijkgat, {"0": {"beeld": 0}, "1": {"beeld": 1}, "2": {"beeld": 2}, "spuugt0": {"beeld": 3}, "spuugt1": {"beeld": 4}}, ver)
	_los("oudbord", _op_deur("oudbord"), func(p: Dictionary) -> Art.Plaat: return T._oudbord(not p.has("weg")), {"": {}, "weg": {"weg": true}}, ver)
	_straks("plank", _op_deur("plank"), func(_p: Dictionary) -> Art.Plaat: return T._plank(), {"": {}}, ver)
	verschoven("plank#staat", "plank", Vector2i.ZERO)
	_straks("lap", _op_deur("lap"), func(p: Dictionary) -> Art.Plaat: return T._lap(int(p["n"])), {"1": {"n": 1}, "2": {"n": 2}, "3": {"n": 3}, "4": {"n": 4}, "5": {"n": 5}, "6": {"n": 6}}, ver)
	_los("straal", _op_deur("straal"), func(p: Dictionary) -> Art.Plaat: return T._straal(int(p["i"]), p.has("klein")), {"klein0": {"i": 0, "klein": true}, "klein1": {"i": 1, "klein": true}, "0": {"i": 0}, "1": {"i": 1}, "2": {"i": 2}}, {"rij": 272})
	_lus("straal", ["klein0", "klein1"], 260)
	_los("lantaarn", LANTAARN, func(p: Dictionary) -> Art.Plaat: return _uit_de_tas("lantaarn_aan" if p.has("aan") else "lantaarn"), {"uit": {}, "aan": {"aan": true}})
	_los("emmer", EMMER, func(_p: Dictionary) -> Art.Plaat: return _uit_de_tas("emmer"))
	lichtjes.append([LANTAARN - Vector2i(0, 22), 110, Palet.LICHT_D])
	platen["lantaarn@avond"] = nachtplaat(platen["lantaarn#aan"], LANTAARN)
	for d in dingen: if d.id == "lantaarn": d["avond"] = "lantaarn@avond"
	# waar op het oude bordje letters passen, in pixels van het beeld; in het spel: Opschrift.hang_in
	var q: Array = T.ANKER["oudbord_tekst"]
	for d in dingen: if d.id == "oudbord": d["schrijfvak"] = [_op_deur("oudbord").x + q[0], _op_deur("oudbord").y + q[1], q[2], q[3]]
	_bezet(LANTAARN.x - 10, LANTAARN.y, 20)
	_bezet(EMMER.x - 12, EMMER.y, 24)

func _schilder() -> void: _plak(T._achter(0, 360).img, 0, 0, GROND)      # geen lambda: die houdt de plek vast, en dan klaagt Godot bij het afsluiten

func bouw_boven() -> void:
	maat(270, BOVEN)
	tint = TINT
	_plak(T._achter(-BOVEN, BOVEN).img, 0, 0, SPUL)
	if avond: for i in b * h: if _laag[i] == SPUL: _kl[i] = _avondkleur(_kl[i], i % b, i / b)

## De emmer en de lantaarn zoals ze in kast/beeld/tas7 staan: verandert dat vel, bak deze plek dan opnieuw.
static func _uit_de_tas(naam: String) -> Art.Plaat:
	var pad := ProjectSettings.globalize_path("res://").path_join("../../kast/beeld/tas7").simplify_path()
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pad + ".json"))["platen"][naam]
	var img := Image.load_from_file(pad + ".png")
	img.convert(Image.FORMAT_RGBA8)
	return Art.Plaat.new(img.get_region(Rect2i(q.x, q.y, q.b, q.h)), q.dx, q.dy)

## Een kwastgat in het hout. 0 = donker, met een druppel; 1 = een vis kijkt naar buiten; 2 = hij knippert.
static func _kijkgat(p: Dictionary) -> Art.Plaat:
	var i: int = p["beeld"]
	if i > 2: return _spuugt(i - 3)
	var v := T.S.Vel.new(24, 24)
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x + 0.5 - 12.0, (y + 0.5 - 12.0) * 1.08)
		var r := q.length() + (Ruis.vlek(x, y, 3.0, 4) - 0.5) * 1.0
		if r > 11.0: return null
		if r > 9.6: return T.DEUR[7]
		if r > 7.6: return T.DEUR[2] if q.y > 0.0 or q.x < -4.0 else T.DEUR[5]      # de rand van de kwast, met licht op de onderkant
		if i == 0: return Color("#2C4A5E") if r < 7.0 and q.y > 2.5 else Color("#16202E")
		if r > 6.6: return Color("#16202E")
		if i == 2: return Color("#C96A3C") if absf(q.y) < 0.8 else (Color("#E98F52") if q.y < 0.0 else Color("#F2A968"))      # zijn ooglid
		var o := Vector2(q.x - 0.4, q.y - 0.2).length()
		if o > 5.6: return Color("#E98F52")
		if Vector2(q.x - 1.8, q.y + 1.8).length() < 1.1: return Color("#FFFDF6")
		return Color("#2B2530") if o < 3.0 else (Color("#F8D978") if o < 4.4 else Color("#FFF6DC")))
	return v.midden()

## Zijn bek in het gat, rond als een O, en een straaltje dat in een boog op de stenen komt.
static func _spuugt(i: int) -> Art.Plaat:
	var v := T.S.Vel.new(44, 92)
	var W: Array = T.S.WATER
	v.vul(func(x: int, y: int, _w: Variant) -> Variant:
		var q := Vector2(x + 0.5 - 30.0, (y + 0.5 - 12.0) * 1.08)
		var r := q.length() + (Ruis.vlek(x - 18, y, 3.0, 4) - 0.5) * 1.0
		var u := (y - 12.0) / 72.0                         # de straal: eerst naar voren, dan omlaag
		var m := 30.0 - 15.0 * sqrt(clampf(u, 0.0, 1.0)) + sin(y * 0.3 + i * 2.6) * 0.6
		var w := 1.5 + u * 2.2
		if u > 0.0 and u < 1.0 and absf(x + 0.5 - m) < w: return W[0] if (y + i * 4) % 9 < 4 or x + 0.5 > m + w - 1.2 else W[2]
		if y > 78 and Vector2((x - 15.0) / (11.0 + i * 2.0), (y - 84.0) / 3.6).length() + (Ruis.vlek(x + i * 9, y, 3.0, 2) - 0.5) * 0.8 < 1.0: return W[0] if (x + y + i) % 3 == 0 else W[1]
		if r > 11.0: return null
		if r > 9.6: return T.DEUR[7]
		if r > 7.6: return T.DEUR[2] if q.y > 0.0 or q.x < -4.0 else T.DEUR[5]
		if r > 6.6: return Color("#16202E")
		var o := q.length()
		if o < 2.2: return Color("#6B2A30")
		return Color("#F7B98C") if o < 4.0 else Color("#E98F52"))
	return v.plaat(-30, -12)
