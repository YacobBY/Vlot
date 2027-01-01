# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## Het stadhuis van Monding (Bron, groep 8), recht van voren: een trap met een rode loper, vier zuilen, en een balkon waar soms een hoed boven de leuning uitsteekt. Voor de deur is ruimte voor Reiger, op
## een been; ervoor op het plein voor wie in de rij staat.   gevel.gd  alles wat vast zit      los.gd  alles wat kan veranderen
## Standen (zet_beeld): `bord#0` tot `bord#4` (zoveel verklaringen), `deur#dicht #kier #open`, `zaal#dicht #licht #vol` (daar wordt voorgelezen), `koord#dicht #los`.
## Beginnen als "niets", en verschijnen met zet_beeld: `hoed` (hoed#op, #half, #laag, #links, #rechts), `broden` (broden#zes) en `bloemen` (bloemen#berg).
## In de avond branden de lantaarn en de zaal. De grapjes gebruiken geen tekst; op het bord staan alleen streepjes.
const G := preload("gevel.gd")
const Los := preload("los.gd")
const TINT := Vector3(0.44, 0.50, 0.78)

func _nul() -> Vector2i: return Vector2i(135, 276)

func gegevens() -> Dictionary:
	return {
		"naam": "Het stadhuis", "gebied": "monding", "geluid": "stad", "grond": "steen", "avond": true,
		"vloer": [_v(14, 350), _v(256, 350), _v(256, 274), _v(64, 274), _v(64, 284), _v(14, 284)],
		# het maatje is Enzo: hij hangt onder het balkon, tussen de zuilen (zijn poten zitten 56 pixels boven zijn voetpunt)
		"staan": {"speler": _sta(132, 322, 1), "maatje": _op(93, 180, 264, 0), "gast": _sta(60, 338, 0), "reiger": _op(135, 240, 266, 0), "trede": _op(163, 254, 268, 3),
			"rij1": _sta(192, 306, 2), "rij2": _sta(222, 320, 2), "rij3": _sta(246, 338, 2), "bord": _sta(38, 300, 1)},
		"eigen_zit": ["maatje", "reiger", "trede", "bord", "rij1", "rij2", "rij3"],
		"uitgangen": [
			{"id": "gracht", "naar": "gracht", "vlak": [232, 312, 38, 46], "loop": _v(248, 330), "richting": "rechts", "binnen": _v(200, 326)},
			{"id": "markt", "naar": "marktplein", "vlak": [0, 312, 38, 46], "loop": _v(22, 334), "richting": "links", "binnen": _v(72, 334)}],
		"grapjes": [
			{"id": "deur", "ding": "deur", "vlak": [114, 158, 44, 62], "geluid": "deur", "doet": [{"beeld": "deur#kier", "ms": 1300}, {"geluid": "klap"}, {"beeld": "deur#dicht", "ms": 100}],
				"derde": [{"beeld": "deur#kier", "ms": 300}, {"beeld": "deur#open", "ms": 1400}, {"beeld": "deur#kier", "ms": 200}, {"geluid": "klap"}, {"beeld": "deur#dicht", "ms": 100}]},
			{"id": "bord", "ding": "bord", "vlak": [4, 198, 58, 54], "geluid": "papier", "doet": [{"schud": 1}, {"deeltjes": "stof", "aantal": 2}]},
			{"id": "brievenbus", "ding": "brievenbus", "vlak": [202, 176, 30, 36], "geluid": "klik", "doet": [{"beeld": "brievenbus#1", "ms": 260}, {"geluid": "papier"}, {"beeld": "brievenbus#2", "ms": 1200}, {"beeld": "brievenbus#1", "ms": 160}, {"beeld": "brievenbus#0", "ms": 100}]},
			{"id": "zaal", "ding": "zaal", "vlak": [114, 52, 44, 40], "geluid": "klik", "doet": [{"beeld": "zaal#licht", "ms": 700}, {"beeld": "zaal#vol", "ms": 1500}, {"beeld": "zaal#licht", "ms": 300}, {"beeld": "zaal#dicht", "ms": 100}]},
			{"id": "duif", "ding": "duif", "vlak": [202, 14, 40, 36], "geluid": "duif", "doet": [{"beeld": "duif#2", "ms": 130}, {"schuif": [6, -12], "ms": 220}, {"beeld": "duif#3", "ms": 130}, {"beeld": "duif#2", "ms": 130}, {"schuif": [0, 0], "ms": 260}, {"beeld": "duif#0", "ms": 100}]},
			{"id": "vlag", "ding": "vlag", "vlak": [26, 58, 42, 56], "geluid": "wapper", "doet": [{"schud": 1}, {"beeld": "vlag#1", "ms": 120}, {"beeld": "vlag#2", "ms": 120}, {"beeld": "vlag#3", "ms": 120}, {"beeld": "vlag#0", "ms": 120}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [214, 216, 44, 36], "geluid": "klik", "doet": [{"beeld": "lantaarn#aan", "ms": 700}, {"geluid": "klik"}, {"beeld": "lantaarn#uit", "ms": 100}]},
			{"id": "koord", "ding": "koord", "vlak": [170, 256, 40, 34], "geluid": "klik", "doet": [{"beeld": "koord#los", "ms": 1400}, {"geluid": "klik"}, {"beeld": "koord#dicht", "ms": 100}]}],
		"verstop": [_verstop("naast_het_bord", 72, 292), _verstop("onder_de_lantaarn", 226, 284), _verstop("midden_op_het_plein", 150, 346), _verstop("links_vooraan", 30, 344), _verstop("bij_de_trap", 100, 282)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = TINT
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("zaal", Vector2i(135, 112), Los.zaal, {"dicht": {}, "licht": {"stand": "licht"}, "vol": {"stand": "vol"}}, ver)
	_straks("hoed", Vector2i(178, 97), Los.hoed, {"op": {}, "half": {"diep": 7}, "laag": {"diep": 14}, "links": {"kant": 1}, "rechts": {"kant": 2}}, ver)
	_los("deur", Los.DEUR_O, Los.deur, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, ver)
	_los("brievenbus", Vector2i(217, 206), Los.brievenbus, _reeks(3), ver)
	_los("vlag", Vector2i(66, 112), Los.vlag, _reeks(4), ver)
	_lus("vlag", [0, 1, 2, 3], 300)
	_los("duif", Vector2i(222, 36), Los.duif, _reeks(4), ver)
	_lus("duif", [0, 0, 0, 1, 1, 0, 0, 1], 620)
	_los("lantaarn", Vector2i(236, 246), Los.lantaarn, {"uit": {}, "aan": {"aan": true}}, {"rij": 262})
	_straks("broden", Vector2i(135, 258), Los.broden, {"zes": {}}, {"rij": 264})
	_straks("bloemen", Vector2i(135, 258), Los.bloemen, {"berg": {}}, {"rij": 264})
	var borden := {}
	for n in 5: borden[str(n)] = {"n": n}
	_los("bord", Vector2i(33, 266), Los.bord, borden)
	_los("koord", Vector2i(210, 292), Los.koord, {"dicht": {}, "los": {"los": true}})
	lichtjes.append([Vector2i(236, 191), 62, Palet.LICHT_D])
	lichtjes.append([Vector2i(33, 182), 50, Palet.LICHT_D])                          # het raam achter het bord
	lichtjes.append([Vector2i(135, 84), 66, Palet.LICHT_D])
	lichtjes.append([Vector2i(135, 150), 40, Palet.LICHT_D])
	for q: Array in [["lantaarn", "lantaarn#aan", Vector2i(236, 246)], ["zaal", "zaal#licht", Vector2i(135, 112)]]:
		platen[q[0] + "@avond"] = nachtplaat(platen[q[1]], q[2])
		for d in dingen: if d.id == q[0]: d["avond"] = q[0] + "@avond"
	for q: Array in [[8, 266, 50], [176, 284, 4], [210, 292, 4], [246, 300, 4]]: _bezet(q[0], q[1], q[2])
	Los.T7.Stof.alle.clear()                                       # anders struikelt Godot bij het afsluiten

func _schilder() -> void: _plak(G.teken(avond, 0, 360), 0, 0, GROND)

func bouw_boven() -> void:
	maat(270, BOVEN)
	tint = TINT
	_plak(G.teken(avond, -BOVEN, BOVEN), 0, 0, SPUL)
	if avond: for i in b * h: if _laag[i] == SPUL and not G.is_lucht(i % b, i / b - BOVEN): _kl[i] = _avondkleur(_kl[i], i % b, i / b)
