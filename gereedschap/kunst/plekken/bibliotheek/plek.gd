# SPDX-License-Identifier: GPL-3.0-or-later
extends "basis.gd"
## Een oude bibliotheek in een boom (voor later, voor alle spellen). De kasten zijn levende takken die met de stam zijn meegegroeid. De wenteltrap kan draaien: hij komt links uit, bij het blauwe
## deurtje, of rechts, bij het rode. Op de lessenaar ligt een boek waar een boompje uit klapt met een lichtje achter het raam, over de glijbaan gaan boeken door het luik naar buiten, en
## onder in de kast is een rij groene boeken een deur.
##   vel.gd  het doek      rijen.gd  de kleuren      basis.gd  dingen neerzetten (ook voor klaslokaal en theater)
##   maten.gd  waar alles staat      zaal.gd  de stam, de kasten, de vloer, het licht      trap.gd  de wenteltrap      spul.gd  wat los is
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Trap := preload("trap.gd")
const Spul := preload("spul.gd")

func _nul() -> Vector2i: return M.NUL

func gegevens() -> Dictionary:
	return {
		"naam": "De bibliotheek in de boom", "gebied": "bos", "binnen": true, "geluid": "binnen", "grond": "hout",
		"vloer": [_v(92, 246), _v(122, 240), _v(168, 252), _v(190, 292), _v(190, 312), _v(262, 312), _v(262, 346), _v(74, 346), _v(74, 284), _v(96, 270)],
		"staan": {"speler": _sta(142, 324, 1), "maatje": _sta(90, 334, 0), "gast": _sta(222, 332, 3), "lezer": _sta(106, 288, 0), "deur": _sta(110, 250, 0),
			"luiestoel": _op(231, 279, 298, 3), "gaanderij_links": _sta(22, 62, 0), "gaanderij_rechts": _sta(178, 70, 3)},
		"eigen_zit": ["lezer", "deur", "luiestoel", "gaanderij_links", "gaanderij_rechts"],
		"uitgangen": [{"id": "buiten", "naar": "", "vlak": [90, 172, 36, 56], "loop": _v(110, 250), "richting": "deur"}],
		"grapjes": [
			{"id": "boek1", "ding": "boek1", "vlak": [130, 210, 40, 40], "geluid": "papier", "doet": [{"beeld": "boek1#kier", "ms": 360}, {"geluid": "ster"}, {"beeld": "boek1#open", "ms": 1500}, {"deeltjes": "blad", "aantal": 3}, {"beeld": "boek1#open", "ms": 700}, {"beeld": "boek1#kier", "ms": 220}, {"geluid": "plof"}, {"beeld": "boek1#dicht", "ms": 100}]},
			{"id": "trap", "ding": "trap", "vlak": [34, 96, 50, 150], "geluid": "kraak", "doet": [{"schud": 2}, {"geluid": "kraak"}, {"beeld": "trap#draait1", "ms": 260}, {"beeld": "trap#draait2", "ms": 260}, {"beeld": "trap#rechts", "ms": 1500}, {"geluid": "kraak"}, {"beeld": "trap#draait2", "ms": 260}, {"beeld": "trap#draait1", "ms": 260}, {"beeld": "trap#links", "ms": 100}]},
			{"id": "kat", "ding": "kat", "vlak": [6, 268, 58, 56], "geluid": "spin", "doet": [{"beeld": "kat#oog", "ms": 1100}, {"beeld": "kat#0", "ms": 300}],
				"derde": [{"beeld": "kat#oog", "ms": 400}, {"beeld": "kat#gaap", "ms": 1200}, {"beeld": "kat#oog", "ms": 500}, {"beeld": "kat#0", "ms": 300}]},
			{"id": "luik", "ding": "luik", "vlak": [202, 146, 46, 42], "geluid": "luikje_open", "doet": [{"beeld": "luik#open", "ms": 1500}, {"deeltjes": "blad", "aantal": 2}, {"geluid": "luikje_dicht"}, {"beeld": "luik#dicht", "ms": 100}]},
			{"id": "boek3", "ding": "boek3", "vlak": [142, 140, 40, 36], "geluid": "papier", "doet": [{"beeld": "boek3#open", "ms": 700}, {"beeld": "boek3#dicht", "ms": 260}, {"geluid": "zwiep"}, {"schuif": [34, 13], "ms": 620}, {"wacht": 500}, {"terug": true}]},
			{"id": "lampje", "ding": "lampje", "vlak": [174, 232, 36, 38], "geluid": "klik", "doet": [{"beeld": "lampje#aan", "ms": 1700}, {"geluid": "klik"}, {"beeld": "lampje#uit", "ms": 100}]},
			{"id": "boek2", "ding": "boek2", "vlak": [214, 250, 40, 36], "geluid": "papier", "doet": [{"beeld": "boek2#open", "ms": 1400}, {"beeld": "boek2#dicht", "ms": 100}]},
			{"id": "geheim", "ding": "geheim", "vlak": [176, 192, 36, 36], "geluid": "klik", "doet": [{"beeld": "geheim#kier", "ms": 800}, {"beeld": "geheim#dicht", "ms": 100}],
				"derde": [{"beeld": "geheim#kier", "ms": 500}, {"geluid": "luikje_open"}, {"beeld": "geheim#open", "ms": 2000}, {"geluid": "luikje_dicht"}, {"beeld": "geheim#dicht", "ms": 100}]},
			{"id": "bord1", "ding": "bord1", "vlak": [88, 84, 110, 50], "geluid": "klop", "doet": [{"schud": 1}]}],
		"verstop": [_verstop("bij_de_kat", 76, 322, "kat"), _verstop("bij_de_stronk", 176, 300, "stronk"), _verstop("bij_de_lessenaar", 126, 276, "lessenaar"), _verstop("voor_rechts", 232, 334), _verstop("bij_de_trap", 92, 274, "trap")],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	_los("geheim", Vector2i(182, 225), Spul.geheim, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"ver": true})
	_los("luik", Vector2i(223, 190), Spul.luik, {"dicht": {}, "open": {"stand": "open"}}, {"ver": true})
	_los("bord1", Vector2i(143, 134), Spul.bord, {"": {}}, {"ver": true})
	_los("boek3", Vector2i(161, 161), Spul.boek, {"dicht": {"nr": 2}, "open": {"nr": 2, "stand": "open"}}, {"rij": 232})
	_los("trap", Vector2i(60, 262), Trap.trap, {"links": {"top": -90.0}, "rechts": {"top": 60.0}, "draait1": {"top": -40.0}, "draait2": {"top": 10.0}})
	_los("lessenaar", M.LESSENAAR, Spul.lessenaar)
	_los("boek1", M.LESSENAAR, Spul.boek1, {"dicht": {}, "kier": {"stand": "kier"}, "open": {"stand": "open"}}, {"rij": M.LESSENAAR.y + 1})
	_los("stronk", M.STRONK, Spul.stronk)
	_los("lampje", M.STRONK, Spul.lampje, {"uit": {}, "aan": {"stand": "aan"}}, {"rij": M.STRONK.y + 1})
	_los("stoel", M.STOEL, Spul.stoel)
	_los("boek2", Vector2i(M.STOEL.x - 2, M.STOEL.y - 24), Spul.boek, {"dicht": {"nr": 1}, "open": {"nr": 1, "stand": "open"}}, {"rij": M.STOEL.y + 1})
	_los("mot", M.STRONK, Spul.mot, _reeks(4), {"rij": M.STRONK.y + 2})
	_lus("mot", range(4), 130)
	_los("kat", M.KAT, Spul.kat, {"0": {}, "1": {"stand": "1"}, "oog": {"stand": "oog"}, "gaap": {"stand": "gaap"}})
	_lus("kat", [0, 1], 1300)
	_los("stof", Vector2i(0, 0), Spul.stof, _reeks(6), {"rij": 900})
	_lus("stof", range(6), 420)
	for q: Array in [[38, 258, 44], [M.LESSENAAR.x - 10, M.LESSENAAR.y, 20], [M.STOEL.x - 28, M.STOEL.y - 2, 56], [M.STRONK.x - 9, M.STRONK.y, 18], [M.KAT.x - 24, M.KAT.y - 2, 48]]: _bezet(q[0], q[1], q[2])

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Zaal.beeld()
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Zaal.beeld()
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.vloerrij(x) else MUUR
