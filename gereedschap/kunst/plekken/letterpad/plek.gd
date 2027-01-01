# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## Het Letterpad in Regelrecht (Tenzij, groep 7), recht van voren gezien: een smal steegje met scheve huizen, op een herfstmiddag en in de avond. Hier is de vijfde letter verboden, dus er is
## nergens een letter te zien; wel ligt er overal een laagje gevallen krulletjes en haakjes. Links het huis van Uil (twee ronde ramen als ogen), rechts dat van Raaf.
## Naar verhalen/uitgeschreven/tenzij-3.md, hoofdstukje 2: de Laan vol a, i, o, u. Uil kan op de lantaarn zitten (staan.uil_lantaarn), op het bord (uil_bord), of in haar deur staan. Op de zwarte deur van
## Raaf (`deurraaf`, met een krant in de bus) zit een `vel` papier geprikt dat hij er later af trekt, en verderop staat de `bak` voor wat valt. Zijn raam is donker, want hij is uit; gaat hij aan het eind naar
## binnen, zet dan zijn licht aan met zet_beeld("raamraaf", "raamraaf"). `vlag` is de vlag die Uil maakt; eerst "niets", zet_beeld("vlag", "vlag").
##   maten.gd   waar alles staat     huis.gd   scheve huizen     steeg.gd   lucht, huizen, keien, letters, licht     los.gd   het bord, de deur, de thee en alles wat verder los is
## Het doek, de kleuren en basis.gd komen uit plekken/loketten.
const M := preload("maten.gd")
const Steeg := preload("steeg.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, 264)

func gegevens() -> Dictionary:
	return {
		"naam": "Het letterpad", "gebied": "regelrecht", "geluid": "stad", "grond": "steen", "avond": true,
		"vloer": [_v(12, 346), _v(258, 346), _v(258, 284), _v(196, 278), _v(176, 236), _v(158, 214), _v(122, 214), _v(108, 250), _v(104, 280), _v(12, 280)],
		"staan": {
			"speler": _sta(138, 324, 1), "maatje": _sta(84, 330, 0),
			"uil": _sta(44, 286, 0), "uil_deur": _op(31, 262, 264, 0), "raaf": _sta(204, 296, 3), "aan_tafel": _sta(112, 297, 3), "steeg": _sta(146, 246, 3),
			"uil_lantaarn": _op(185, 161, M.LANTAARN.y + 1, 3), "uil_bord": _op(98, 46, 120, 0), "raaf_deur": _op(241, 268, 270, 3)},
		"eigen_zit": ["uil_deur", "uil", "steeg", "raaf", "aan_tafel", "uil_lantaarn", "uil_bord", "raaf_deur"],
		"uitgangen": [
			{"id": "straat", "naar": "rechtstraat", "vlak": [0, 300, 40, 56], "loop": _v(20, 326), "richting": "links", "binnen": _v(84, 330)},
			{"id": "steeg", "naar": "", "vlak": [118, 172, 46, 44], "loop": _v(141, 220), "richting": "achter", "binnen": _v(140, 262)}],
		"grapjes": [
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [167, 158, 36, 40], "geluid": "klik", "doet": [{"beeld": "lantaarn#aan", "ms": 500}, {"beeld": "lantaarn#uit", "ms": 160}, {"beeld": "lantaarn#aan", "ms": 700}, {"geluid": "klik"}, {"beeld": "lantaarn#uit", "ms": 100}]},
			# er kijkt iemand
			{"id": "deuruil", "ding": "deuruil", "vlak": [10, 198, 42, 66], "geluid": "knars", "doet": [{"beeld": "deuruil#kier", "ms": 1100}, {"geluid": "luikje_dicht"}, {"beeld": "deuruil#dicht", "ms": 100}],
				"derde": [{"beeld": "deuruil#kier", "ms": 400}, {"beeld": "deuruil#open", "ms": 1200}, {"deeltjes": "blad", "aantal": 2}, {"geluid": "luikje_dicht"}, {"beeld": "deuruil#dicht", "ms": 100}]},
			{"id": "thee", "ding": "thee", "vlak": [64, 236, 36, 36], "geluid": "plop", "doet": [{"schud": 1}, {"deeltjes": "blad", "aantal": 2}]},
			{"id": "was", "ding": "was", "vlak": [102, 120, 74, 36], "geluid": "blaadjes", "doet": [{"schud": 2}, {"deeltjes": "blad", "aantal": 2}]},
			{"id": "emmer", "ding": "emmer", "vlak": [196, 204, 30, 40], "geluid": "klok", "doet": [{"beeld": "emmer#1", "ms": 180}, {"beeld": "emmer#2", "ms": 180}, {"geluid": "klop"}, {"beeld": "emmer#1", "ms": 160}, {"beeld": "emmer#2", "ms": 160}, {"beeld": "emmer#0", "ms": 100}]},
			{"id": "bak", "ding": "bak", "vlak": [95, 212, 34, 37], "geluid": "ratel", "doet": [{"beeld": "bak#1", "ms": 180}, {"beeld": "bak#0", "ms": 160}, {"beeld": "bak#1", "ms": 180}, {"deeltjes": "blad", "aantal": 3}, {"beeld": "bak#0", "ms": 100}]},
			{"id": "brievenbus", "ding": "deurraaf", "vlak": [222, 237, 40, 36], "geluid": "papier", "doet": [{"beeld": "deurraaf#leeg", "ms": 500}, {"geluid": "papier"}, {"beeld": "deurraaf#dicht", "ms": 260}, {"beeld": "deurraaf#leeg", "ms": 180}, {"beeld": "deurraaf#dicht", "ms": 100}]},
			{"id": "hoopje", "ding": "hoopje", "vlak": [196, 306, 62, 36], "geluid": "blaadjes", "doet": [{"schud": 2}, {"deeltjes": "blad", "aantal": 4}]}],
		"verstop": [_verstop("bij_de_tafel", 104, 300, "tafel"), _verstop("bij_de_lantaarn", 172, 276, "lantaarn"), _verstop("voor_links", 46, 338), _verstop("voor_rechts", 176, 338), _verstop("in_de_steeg", 146, 232)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = Vector3(0.45, 0.50, 0.80)
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(Steeg.hemel(x, y, avond))
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("was", Vector2i(M.WAS[0][0], M.WAS[0][1]), Los.was, _reeks(4), ver)
	_lus("was", range(4), 380)
	_los("deuruil", Vector2i(31, M.DEUR[3]), Los.deuruil, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, ver)
	_los("deurraaf", Vector2i(241, M.DEURRAAF[3]), Los.deurraaf, {"dicht": {}, "leeg": {"stand": "leeg"}, "open": {"stand": "open"}}, ver)
	_straks("raamraaf", Vector2i(230, 168), Los.raamraaf, {"": {}}, ver)
	_los("vel", M.VEL, Los.vel, {"": {}}, ver)
	_los("emmer", M.EMMER, Los.emmer, _reeks(3), ver)
	_los("bord1", Los.midden(M.BORD), Los.bord, {"": {}}, ver)
	_los("lantaarn", M.LANTAARN, Los.lantaarn, {"uit": {}, "aan": {"aan": true}})
	_los("bak", M.BAK, Los.bak, _reeks(2))
	_los("tafel", M.TAFEL, Los.tafel)
	_los("thee", M.THEE, Los.thee, _reeks(4), {"rij": M.TAFEL.y + 1})
	_lus("thee", range(4), 260)
	_straks("vlag", M.VLAG, Los.vlag, {"": {}})
	_los("hoopje", M.HOOP, Los.hoopje, {"klein": {}, "middel": {"stand": "middel"}, "groot": {"stand": "groot"}, "muis": {"stand": "muis"}})
	_los("valt", Vector2i(0, 0), Los.valt, _reeks(8), {"rij": 900})
	_lus("valt", range(8), 300)
	_schrijf("bord1", M.BORD)
	_schrijf("bak", [M.BAK.x - 7, M.BAK.y - 15, M.BAK.x + 7, M.BAK.y - 8])
	_schrijf("vlag", [M.VLAG.x + 7, M.VLAG.y - 57, M.VLAG.x + 31, M.VLAG.y - 43])
	_schrijf("vel", [M.VEL.x - 9, M.VEL.y - 9, M.VEL.x + 9, M.VEL.y + 11])
	_lampen(0)
	platen["lantaarn@avond"] = nachtplaat(platen["lantaarn#aan"], M.LANTAARN)
	# wat licht geeft en pas later komt, heeft ook een plaat voor de avond: het spel pakt die vanzelf
	for q: Array in [["lantaarn#aan", M.LANTAARN], ["raamraaf", Vector2i(230, 168)], ["deuruil#open", Vector2i(31, M.DEUR[3])], ["deurraaf#open", Vector2i(241, M.DEURRAAF[3])]]: platen[q[0] + "@avond"] = nachtplaat(platen[q[0]], q[1])
	for d in dingen: if d.id == "lantaarn": d["avond"] = "lantaarn@avond"
	for q: Array in [[M.BAK.x - 8, M.BAK.y - 2, 16], [M.TAFEL.x - 8, M.TAFEL.y, 16], [M.LANTAARN.x - 4, M.LANTAARN.y, 8], [M.HOOP.x - 14, M.HOOP.y - 2, 28]]: _bezet(q[0], q[1], q[2])

## Waar op een bord letters passen, in pixels van het beeld: [links, boven, breed, hoog]. Komt als `schrijfvak` bij het ding in plek.json; in het spel: Opschrift.hang_in(wereld, Rect2(...), tekst).
func _schrijf(id_: String, q: Array) -> void:
	for d in dingen: if d.id == id_: d["schrijfvak"] = [q[0], q[1], q[2] - q[0], q[3] - q[1]]

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(Steeg.hemel(x, y - BOVEN, avond))
	_lagen(0)
	_lampen(BOVEN)
	if avond: for i in b * h: if _laag[i] == GROND: _kl[i] = _avondkleur(_kl[i], i % b, i / b)

func _schilder() -> void: _lagen(M.BOVEN)

## Wat er in de avond licht geeft: de lantaarn, het raampje van Uil, het poortje achterin, en het lampje boven het bord.
func _lampen(dy: int) -> void:
	for q: Array in [[M.LICHT, 84], [Vector2i(34, 226), 46], [Vector2i(142, 196), 34], [Vector2i(135, 66), 104], [M.LANTAARN + Vector2i(-14, 8), 66]]: lichtjes.append([q[0] + Vector2i(0, dy), q[1], Palet.LICHT_D])

static var _klaar := {}                       ## avond -> [[beeld, nevel], ...]: hetzelfde beeld is ook nodig voor wat erboven zit

func _lagen(vanaf: int) -> void:
	var nevel := Color("#F3DCC0") if not avond else Color("#8C80B0")
	if not _klaar.has(avond): _klaar[avond] = Steeg.lagen(avond).map(func(q: Array) -> Array: return [q[0].klaar(func(x: int, y: int) -> float: return Steeg.licht(x, y - M.BOVEN)), q[1]])
	for q: Array in _klaar[avond]:
		var img: Image = q[0]
		for y in h: for x in b:
			var k := img.get_pixel(x, y + vanaf)
			if k.a < 0.5: continue
			if q[1] > 0.0 and not k in Palet.GLOEI: k = k.lerp(nevel, q[1])
			_kl[y * b + x] = Art.rgb(k)
			_laag[y * b + x] = GROND
