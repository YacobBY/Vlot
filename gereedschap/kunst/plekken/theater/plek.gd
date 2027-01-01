# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/bibliotheek/basis.gd"
## Een klein theater, gezien vanuit de zaal (voor later, voor alle spellen). Het rode gordijn is dicht, en eronder steekt een grote groene staart uit. Is het open, laat dan `staart` weg.
## `gordijn` dicht, half of open; erachter hangt `decor1` (bos). `decor2` (zee) en `decor3` (kamer) hangen op dezelfde plek en staan eerst op niets: laat er een zien met zet_beeld("decor2", "decor2").
## Wie op `voor_doek` staat, staat voor het gordijn; wie op `toneel1` en `toneel2` staat, staat erachter.
##   maten.gd  waar alles staat      zaal.gd  lijst, loges, plafond, tapijt, licht      gordijn.gd      decor.gd      spul.gd
##   het doek, de kleuren en de helpers komen uit plekken/bibliotheek
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Gordijn := preload("gordijn.gd")
const Decor := preload("decor.gd")
const Spul := preload("spul.gd")

func _nul() -> Vector2i: return M.NUL

func gegevens() -> Dictionary:
	return {
		"naam": "Het theater", "gebied": "stad", "binnen": true, "geluid": "hal", "grond": "hout",
		"vloer": [_v(44, 206), _v(226, 206), _v(232, 234), _v(232, 262), _v(256, 264), _v(256, 322), _v(14, 322), _v(14, 264), _v(198, 262), _v(198, 236), _v(38, 236)],
		"staan": {"speler": _sta(152, 306, 1), "maatje": _sta(94, 314, 0), "gast": _sta(226, 300, 3), "voor_doek": _sta(166, 232, 0), "toneel1": _sta(88, 214, 0), "toneel2": _sta(180, 214, 3), "zaal_links": _sta(40, 296, 0)},
		"eigen_zit": ["voor_doek", "toneel1", "toneel2"],
		"uitgangen": [{"id": "gang", "naar": "", "vlak": [0, 192, 36, 70], "loop": _v(26, 280), "richting": "links"}],
		"grapjes": [
			{"id": "gordijn", "ding": "gordijn", "vlak": [60, 84, 110, 110], "geluid": "zwiep", "doet": [{"beeld": "gordijn#beweegt", "ms": 260}, {"beeld": "gordijn#dicht", "ms": 200}, {"beeld": "gordijn#beweegt", "ms": 260}, {"beeld": "gordijn#dicht", "ms": 100}]},
			{"id": "staart", "ding": "staart", "vlak": [178, 190, 48, 46], "geluid": "zwiep", "doet": [{"beeld": "staart#weg", "ms": 900}, {"beeld": "staart#0", "ms": 300}, {"beeld": "staart#1", "ms": 160}, {"beeld": "staart#2", "ms": 260}, {"beeld": "staart#0", "ms": 100}]},
			{"id": "souffleur", "ding": "souffleur", "vlak": [91, 212, 42, 40], "geluid": "sst", "doet": [{"beeld": "souffleur#2", "ms": 700}, {"beeld": "souffleur#1", "ms": 140}, {"beeld": "souffleur#0", "ms": 300}],
				"derde": [{"beeld": "souffleur#2", "ms": 300}, {"geluid": "papier"}, {"beeld": "souffleur#3", "ms": 1600}, {"beeld": "souffleur#0", "ms": 300}]},
			{"id": "spot", "ding": "spot", "vlak": [230, 10, 40, 42], "geluid": "klik", "doet": [{"beeld": "spot#aan", "ms": 1700}, {"geluid": "klik"}, {"beeld": "spot#uit", "ms": 100}]},
			{"id": "voetlicht", "ding": "voetlicht", "vlak": [137, 226, 36, 36], "geluid": "klik", "doet": [{"beeld": "voetlicht#uit", "ms": 400}, {"beeld": "voetlicht#aan", "ms": 160}, {"beeld": "voetlicht#uit", "ms": 160}, {"beeld": "voetlicht#aan", "ms": 100}]},
			{"id": "loge", "ding": "loge", "vlak": [0, 106, 36, 72], "geluid": "piep", "doet": [{"beeld": "loge#1", "ms": 500}, {"beeld": "loge#2", "ms": 1500}, {"beeld": "loge#1", "ms": 300}, {"beeld": "loge#0", "ms": 100}]},
			{"id": "stoelen", "ding": "stoelen", "vlak": [4, 316, 96, 44], "geluid": "knars", "doet": [{"hop": 2}, {"wacht": 140}, {"hop": 2}]}],
		"verstop": [_verstop("bij_de_deur", 42, 274), _verstop("bij_het_trapje", 212, 276), _verstop("links_op_toneel", 54, 222), _verstop("voor_rechts", 244, 316), _verstop("midden", 128, 288)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	platen["niets"] = niets()
	_los("decor1", Vector2i(135, 198), Decor.bos, {"": {}}, ver)
	_straks("decor2", Vector2i(135, 198), Decor.zee, {"": {}}, ver)
	_straks("decor3", Vector2i(135, 198), Decor.kamer, {"": {}}, ver)
	_los("loge", M.LOGE, Spul.loge, _reeks(3), ver)
	_los("gordijn", Vector2i(135, 224), Gordijn.doek, {"dicht": {}, "beweegt": {"stand": "beweegt"}, "half": {"stand": "half"}, "open": {"stand": "open"}})
	_los("lambrekijn", Vector2i(135, 224), Gordijn.lambrekijn, {"": {}}, {"rij": 225})
	_los("staart", M.STAART, Spul.staart, _reeks(3).merged({"weg": {"stand": "weg"}}), {"rij": 226})
	_lus("staart", [0, 0, 1, 2, 1, 0, 0, 0], 320)
	_los("voetlicht", Vector2i(135, M.RAND), Spul.voetlicht, {"aan": {}, "uit": {"stand": "uit"}})
	_los("souffleur", M.HOKJE, Spul.souffleur, _reeks(4))
	_lus("souffleur", [0, 0, 0, 0, 0, 1, 0, 0, 0], 300)
	_los("stoelen", Vector2i(135, 360), Spul.stoelen)
	_los("spot", M.SPOT, Spul.spot, {"uit": {}, "aan": {"stand": "aan"}}, {"rij": 900})
	_los("stof", Vector2i(0, 0), Spul.stof, _reeks(6), {"rij": 901})
	_lus("stof", range(6), 420)
	_bezet(M.HOKJE.x - 16, M.HOKJE.y - 2, 32)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = Zaal.beeld()
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _schilder() -> void:
	var img: Image = Zaal.beeld()
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.ZAAL or y >= M.ACHTER and x >= M.OPEN[0] and x < M.OPEN[2] else MUUR
