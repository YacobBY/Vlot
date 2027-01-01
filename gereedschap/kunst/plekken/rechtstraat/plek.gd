# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## De Rechtstraat in Regelrecht (Tenzij, groep 7), recht van voren gezien, laat in de middag en in de avond. Een kaarsrechte straat met rails, die eindigt bij de sluisdeur; links een gemaaid
## veldje achter een hekje, rechts een hoekhuis met een snackbar, en overal borden: aan palen, aan muren, en een bord aan een bord.
##   maten.gd    waar alles staat, en hoe de grond in perspectief ligt      straat.gd   lucht, huizen, grond en licht      los.gd   de borden en alles wat verder los is
## Het doek, de kleuren en basis.gd komen uit plekken/loketten.
const M := preload("maten.gd")
const Straat := preload("straat.gd")
const Los := preload("los.gd")

const TINT := Vector3(0.42, 0.46, 0.72)      ## zo donker wordt het in de avond

func _nul() -> Vector2i: return Vector2i(135, 270)

func gegevens() -> Dictionary:
	return {
		"naam": "De Rechtstraat", "gebied": "regelrecht", "geluid": "stad", "grond": "steen", "avond": true,
		"vloer": [_v(12, 345), _v(258, 345), _v(258, 274), _v(86, 274), _v(86, 316), _v(12, 316)],
		"staan": {
			"speler": _sta(148, 318, 1), "maatje": _sta(96, 328, 0), "otter": _sta(210, 340, 3),
			"snackbar": _sta(206, 288, 1),
			"gras": _sta(60, 238, 0), "slagboom": _sta(122, 276, 2), "achter_slagboom": _sta(124, 240, 3), "bankje": _op(50, 300, 308, 0),
			"in_de_snackbar": _op(206, 259, 264, 3)},
		"eigen_zit": ["gras", "slagboom", "achter_slagboom", "bankje", "in_de_snackbar"],
		"uitgangen": [
			{"id": "loketten", "naar": "loketten", "vlak": [234, 314, 36, 44], "loop": _v(250, 332), "richting": "rechts", "binnen": _v(196, 322)},
			{"id": "sluis", "naar": "sluiskade", "vlak": [0, 314, 40, 40], "loop": _v(22, 332), "richting": "links", "binnen": _v(76, 330)}],
		"grapjes": [
			{"id": "slagboom", "ding": "slagboom", "vlak": [92, 214, 46, 40], "geluid": "bel", "doet": [{"beeld": "slagboom#half", "ms": 160}, {"beeld": "slagboom#op", "ms": 500}, {"geluid": "klik"}, {"beeld": "slagboom#half", "ms": 140}, {"beeld": "slagboom#neer", "ms": 100}]},
			{"id": "snackbar", "ding": "snackbar", "vlak": [174, 200, 46, 44], "geluid": "luikje_open", "doet": [{"beeld": "snackbar#kier", "ms": 900}, {"geluid": "luikje_dicht"}, {"beeld": "snackbar#dicht", "ms": 100}],
				"derde": [{"beeld": "snackbar#kier", "ms": 300}, {"beeld": "snackbar#open", "ms": 1500}, {"geluid": "luikje_dicht"}, {"beeld": "snackbar#dicht", "ms": 100}]},
			{"id": "friet", "ding": "friet", "vlak": [226, 204, 36, 40], "geluid": "plop", "doet": [{"beeld": "friet#1", "ms": 240}, {"geluid": "plop"}, {"beeld": "friet#0", "ms": 160}, {"beeld": "friet#1", "ms": 240}, {"beeld": "friet#0", "ms": 100}]},
			# de bloem die hier niet mag staan: hij bukt
			{"id": "bloem", "ding": "bloem", "vlak": [234, 272, 36, 36], "geluid": "blaadjes", "doet": [{"beeld": "bloem#1", "ms": 120}, {"beeld": "bloem#2", "ms": 1100}, {"beeld": "bloem#1", "ms": 160}, {"beeld": "bloem#0", "ms": 100}]},
			{"id": "duif", "ding": "duif", "vlak": [76, 84, 36, 36], "geluid": "duif", "doet": [{"beeld": "duif#vliegt0", "ms": 110}, {"schuif": [6, -10], "ms": 200}, {"beeld": "duif#vliegt1", "ms": 110}, {"beeld": "duif#vliegt0", "ms": 110}, {"terug": true}, {"beeld": "duif#kijkt", "ms": 700}, {"beeld": "duif#zit", "ms": 100}]},
			{"id": "tram", "ding": "tram", "vlak": [106, 146, 36, 42], "geluid": "ting", "doet": [{"beeld": "tram#aan", "ms": 180}, {"beeld": "tram#hik", "ms": 120}, {"beeld": "tram#aan", "ms": 180}, {"geluid": "ting"}, {"beeld": "tram#hik", "ms": 120}, {"beeld": "tram#0", "ms": 100}]},
			{"id": "boom", "ding": "boom", "vlak": [34, 166, 36, 42], "geluid": "blaadjes", "doet": [{"schud": 1}, {"deeltjes": "blad", "aantal": 1}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [134, 106, 36, 36], "geluid": "klik", "doet": [{"beeld": "lantaarn#aan", "ms": 400}, {"beeld": "lantaarn#uit", "ms": 160}, {"beeld": "lantaarn#aan", "ms": 500}, {"beeld": "lantaarn#uit", "ms": 100}]},
			{"id": "bord5", "ding": "bord5", "vlak": [202, 118, 52, 36], "geluid": "klop", "doet": [{"schud": 2}, {"deeltjes": "stof", "aantal": 2}]}],
		"verstop": [_verstop("bij_het_bankje", 84, 312, "bankje"), _verstop("bij_de_paal", 104, 282, "paal"), _verstop("voor_de_snackbar", 232, 290), _verstop("voor_links", 60, 336), _verstop("voor_rechts", 190, 338)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = TINT
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("gras", Vector2i(45, M.HEK), Los.gras, {"recht": {}, "spoor": {"stand": "spoor"}}, ver)
	_los("tram", M.TRAM, Los.tram, {"0": {}, "aan": {"aan": true}, "hik": {"aan": true, "hik": true}}, ver)
	_los("snackbar", Vector2i(215, M.HOEKHUIS[1]), Los.snackbar, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, ver)
	_los("scherm", Vector2i(215, M.HOEKHUIS[1]), Los.scherm, {"": {}}, ver)
	_los("lantaarn", M.LANTAARN, Los.lantaarn, {"uit": {}, "aan": {"aan": true}}, ver)
	for nr: int in [3, 4, 5]: _los("bord%d" % nr, Los.midden(Los.VAKKEN[nr]), Los.bord, {"": {"nr": nr}}, ver)
	_los("toonbank", Vector2i(215, M.HOEKHUIS[1]), Los.toonbank)
	_los("friet", M.FRIET, Los.friet, _reeks(2), {"rij": 269})
	_los("boom", M.BOOM, Los.boom)
	_los("bloem", M.BLOEM, Los.bloem, _reeks(3))
	_los("bord1", Los.midden(M.BORD1), Los.bord, {"": {"nr": 1}}, {"rij": M.HEK + 1})
	_los("slagboom", M.SLAGBOOM, Los.slagboom, {"neer": {}, "half": {"stand": "half"}, "op": {"stand": "op"}})
	_los("rondpaal", M.RONDPAAL, Los.rondpaal)
	_los("bord2", Los.midden(M.BORD2), Los.bord, {"": {"nr": 2}}, {"rij": M.RONDPAAL.y + 1})
	_los("hekje", Vector2i(45, M.HEK), Los.hekje)
	_los("paal", M.PAAL, Los.paal)
	_los("bord7", Los.midden(M.BORD7), Los.bord, {"": {"nr": 7}}, {"rij": M.PAAL.y + 1})
	_los("bord8", Los.midden(M.BORD8), Los.bord, {"": {"nr": 8}}, {"rij": M.PAAL.y + 1})
	_los("duif", M.DUIF, Los.duif, {"zit": {}, "kijkt": {"doet": "kijkt"}, "knikt": {"doet": "knikt"}, "vliegt0": {"doet": "vliegt0"}, "vliegt1": {"doet": "vliegt1"}}, {"rij": M.PAAL.y + 2})
	_lus("duif", ["zit", "zit", "zit", "kijkt", "kijkt", "zit", "knikt", "zit", "knikt", "zit", "zit"], 420)
	_los("halte", M.HALTE, Los.halte)
	_los("bord6", Los.midden(M.BORD6), Los.bord, {"": {"nr": 6}}, {"rij": M.HALTE.y + 1})
	_los("bankje", M.BANK, Los.bankje)
	lichtjes.append([M.LANTAARN, 74, Palet.LICHT_D])
	lichtjes.append([Vector2i(215, 222), 58, Palet.LICHT_D])
	lichtjes.append([Vector2i(214, 256), 74, Palet.LICHT_D])                       # wat er uit de snackbar op de tegels valt
	lichtjes.append([M.TRAM + Vector2i(0, -8), 26, Palet.LICHT_D])
	# in de avond brandt de lantaarn, en is de snackbar open
	for q: Array in [["lantaarn", "lantaarn#aan", M.LANTAARN], ["snackbar", "snackbar#open", Vector2i(215, M.HOEKHUIS[1])]]:
		platen[q[0] + "@avond"] = nachtplaat(platen[q[1]], q[2])
		for d in dingen: if d.id == q[0]: d["avond"] = q[0] + "@avond"
	for q: Array in [[M.HALTE.x - 4, M.HALTE.y, 8], [26, M.BANK.y - 4, 48], [M.PAAL.x - 2, M.PAAL.y, 4]]: _bezet(q[0], q[1], q[2])

func bouw_boven() -> void:
	maat(270, BOVEN)
	tint = TINT
	for y in BOVEN: for x in b: punt(x, y, Straat.hemel(x, y - BOVEN, avond))
	if avond: for s: Array in Straat.sterren(BOVEN, 23): punt(s[0], s[1], Color("#FFF3D8"), s[2])
	else: wolk(70, 64, 52, 6)
	_plak(Straat.teken(avond).klaar(func(x: int, y: int) -> float: return Straat.licht(x, y - M.BOVEN, avond)), 0, 0, SPUL)
	if avond: for i in b * h: if _laag[i] == SPUL: _kl[i] = _avondkleur(_kl[i], i % b, i / b)

func _schilder() -> void:
	for y in range(0, 200): for x in b: punt(x, y, Straat.hemel(x, y, avond))
	if avond: for s: Array in Straat.sterren(96, 11): punt(s[0], s[1], Color("#FFF3D8"), s[2])
	else:
		wolk(44, 58, 46, 4)
		wolk(118, 30, 34, 9)
	_plak(Straat.teken(avond).klaar(func(x: int, y: int) -> float: return Straat.licht(x, y - M.BOVEN, avond)), 0, -M.BOVEN, GROND)
	for y in range(60, M.HUIZEN - 1):                                                  # wat verder weg is ligt in een beetje nevel
		for x in range(0, 84):
			var i := y * b + x
			if _laag[i] == GROND and not _kl[i] in [Art.rgb(Palet.LICHT), Art.rgb(Palet.LICHT_D)]: _kl[i] = _meng(_kl[i], 0xE6E4DC, 0.16)
