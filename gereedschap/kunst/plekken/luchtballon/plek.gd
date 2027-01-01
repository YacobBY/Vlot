# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/nachttrein/basis.gd"
## In de mand van een luchtballon, boven de wolken, recht van voren. Ver beneden slingert de rivier van het beekje (vlakbij) naar de havenstad aan zee (aan de einder), met de zes plaatsen eraan.
## Iets vreemds: er zit een nest met twee eieren op de ring. En een geheim: in de derde zandzak zit een verstekeling. Vooraan ligt een kaart waar dezelfde rivier op staat.
##   buiten.gd  lucht, land en wolken, voor dag en avond     mand.gd  de mand en de ballon     spul.gd  alles wat los is     (doek, basis en kleuren: plekken/nachttrein)
## Standen (zet_beeld): `vlam` #groot en #uit; `touwladder` #op (opgerold) en #uit (buiten boord); `nest` #0 tot #2. De `wolk` hangt links, en schuift met een duw van 300 pixels voor alles langs.
const M := preload("maten.gd")
const Buiten := preload("buiten.gd")
const Mand := preload("mand.gd")
const Spul := preload("spul.gd")

func nul() -> Vector2i: return M.NUL

func gegevens() -> Dictionary:
	return {
		"naam": "De luchtballon", "gebied": "onderweg", "binnen": false, "geluid": "wind", "grond": "hout", "avond": true,
		"vloer": [[70, 282], [200, 282], [246, 304], [256, 342], [14, 342], [24, 334], [112, 326], [112, 304], [44, 296]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": {"speler": _sta(150, 324, 2), "maatje": _sta(210, 326, 3), "rand": _sta(146, 286, 1), "kijker": _sta(196, 290, 1), "ladder": _sta(90, 288, 2), "zak": _sta(232, 306, 1)},
		"eigen_zit": ["ladder", "zak", "kijker"],
		"uitgangen": [{"id": "ladder", "naar": "", "vlak": [84, 178, 46, 46], "loop": _v(104, 290), "richting": "achter"}],
		"grapjes": [
			{"id": "vlam", "ding": "vlam", "vlak": [112, 14, 46, 92], "geluid": "vuur", "doet": [{"beeld": "vlam#groot", "ms": 900}, {"beeld": "vlam#1", "ms": 200}, {"beeld": "vlam#0", "ms": 100}]},
			{"id": "nest", "ding": "nest", "vlak": [72, 38, 36, 36], "geluid": "piep", "doet": [{"schud": 1}, {"beeld": "nest#1", "ms": 700}, {"schud": 1}, {"beeld": "nest#2", "ms": 1200}, {"beeld": "nest#0", "ms": 100}]},
			{"id": "verrekijker", "ding": "verrekijker", "vlak": [150, 176, 54, 42], "geluid": "klik", "doet": [{"beeld": "verrekijker#1", "ms": 900}, {"deeltjes": "ster"}, {"beeld": "verrekijker#0", "ms": 100}]},
			{"id": "zandzak3", "ding": "zandzak3", "vlak": [194, 224, 36, 48], "geluid": "zucht", "doet": [{"schud": 1}, {"beeld": "zandzak3#3", "ms": 200}, {"beeld": "zandzak3#0", "ms": 200}, {"beeld": "zandzak3#3", "ms": 200}, {"beeld": "zandzak3#0", "ms": 100}],
				"derde": [{"schud": 1}, {"beeld": "zandzak3#1", "ms": 700}, {"beeld": "zandzak3#2", "ms": 130}, {"beeld": "zandzak3#1", "ms": 800}, {"beeld": "zandzak3#0", "ms": 100}]},
			{"id": "zandzak2", "ding": "zandzak2", "vlak": [40, 224, 36, 46], "geluid": "plof", "doet": [{"schud": 2}, {"deeltjes": "stof"}]},
			{"id": "vogel", "ding": "vogel", "vlak": [84, 84, 56, 48], "geluid": "vleugels", "doet": [{"hop": 6}, {"schuif": [26, -8], "ms": 700}, {"wacht": 500}, {"terug": true}]},
			{"id": "wolk", "ding": "wolk", "vlak": [0, 128, 40, 60], "geluid": "wind", "doet": [{"schuif": [330, 6], "ms": 5200}, {"weg": true}, {"wacht": 400}, {"terug": true}]},
			{"id": "touwladder", "ding": "touwladder", "vlak": [84, 180, 46, 42], "geluid": "touw", "doet": [{"beeld": "touwladder#uit", "ms": 500}, {"beeld": "touwladder#uit1", "ms": 300}, {"beeld": "touwladder#uit", "ms": 700}, {"beeld": "touwladder#op", "ms": 100}]},
			{"id": "kaart", "ding": "kaart", "vlak": [22, 292, 80, 36], "geluid": "papier", "doet": [{"beeld": "kaart#1", "ms": 260}, {"beeld": "kaart#0", "ms": 200}, {"beeld": "kaart#1", "ms": 260}, {"beeld": "kaart#0", "ms": 100}]},
			{"id": "stadjes", "vlak": [134, 134, 62, 42], "geluid": "bel_dof", "doet": [{"deeltjes": "noot"}]}],
		"verstop": [_verstop("bij_de_kaart", 116, 318), _verstop("onder_de_kijker", 176, 284), _verstop("rechts_vooraan", 240, 330), _verstop("links_tegen_de_wand", 74, 288)],
	}

static var _buiten := {}
static var _mand: Image = null

func _lucht() -> Image:
	if not _buiten.has(avond): _buiten[avond] = Buiten.teken(avond)
	return _buiten[avond]

func _mand_() -> Image:
	if _mand == null: _mand = Mand.teken().beeld(Mand.licht)
	return _mand

func bouw_boven() -> void:
	maat(270, BOVEN)
	_plak(_lucht().get_region(Rect2i(0, 0, 270, BOVEN)), 0, 0, LUCHT)
	_plak(_mand_().get_region(Rect2i(0, 0, 270, BOVEN)), 0, 0, MUUR)
	if avond: for y in h: for x in b: if _laag[y * b + x] == MUUR: _kl[y * b + x] = _avondkleur_boven(_kl[y * b + x], x, y)

## Boven het beeld straalt de vlam tegen het doek, net als eronder.
func _avondkleur_boven(c: int, x: int, y: int) -> int:
	if lichtjes.is_empty(): lichtjes.append([Vector2i(M.BRANDER.x, BOVEN + 44), 236, Palet.LICHT_D])
	return _avondkleur(c, x, y)

func bouw() -> void:
	maat(270, 360, nul())
	_plak(_lucht().get_region(Rect2i(0, BOVEN, 270, 226)), 0, 0, LUCHT)
	_plak(_mand_().get_region(Rect2i(0, BOVEN, 270, 360)), 0, 0, MUUR)
	if avond:                                                              # de lantaarn aan de ring brandt
		for y in range(83, 93): for x in range(181, 188): if x != 184: punt(x, y, Palet.LICHT if y > 85 else Palet.LICHT_D)
	lichtjes.append([Vector2i(M.BRANDER.x, 44), 236, Palet.LICHT_D])
	lichtjes.append([Vector2i(184, 90), 54, Palet.LICHT])
	lichtjes.append([Vector2i(138, 292), 104, Color("#F2B48C")])
	for k in 2: _plaat_erbij("vogel#%d" % k, Spul.vogel(k))
	_los("vogel", ["vogel#0", "vogel#1"], 100, {"ver": true, "ms": 340})
	for k: Variant in [0, 1, 2, "groot", "uit"]: _plaat_erbij("vlam#" + str(k), Spul.vlam(k))
	_los("vlam", ["vlam#0", "vlam#1", "vlam#2", "vlam#1"], 101, {"ver": true, "ms": 150})
	dingen[-1]["avond"] = "vlam#0"                                        # geeft zelf licht
	for k in 3: _plaat_erbij("nest#%d" % k, Spul.nest(k))
	_los("nest", ["nest#0"], 102, {"ver": true})
	for k in 2: _plaat_erbij("verrekijker#%d" % k, Spul.verrekijker(k))
	_los("verrekijker", ["verrekijker#0"], 262, {"ver": true})
	_plaat_erbij("touwladder#op", Spul.touwladder("op"))
	_plaat_erbij("touwladder#uit", Spul.touwladder("uit"))
	_plaat_erbij("touwladder#uit1", Spul.touwladder("uit", 1))
	_los("touwladder", ["touwladder#op"], 262, {"ver": true})
	for nr in [1, 2, 4]:
		_plaat_erbij("zandzak%d" % nr, Spul.zandzak(nr))
		_los("zandzak%d" % nr, ["zandzak%d" % nr], 262, {"ver": true})
	for k in 4: _plaat_erbij("zandzak3#%d" % k, Spul.zandzak(3, k))
	_los("zandzak3", ["zandzak3#0"], 262, {"ver": true})
	for k in 2: _plaat_erbij("kaart#%d" % k, Spul.kaart(k))
	_los("kaart", ["kaart#0"], 262, {"ver": true})
	_plaat_erbij("wolk", Spul.wolk(false))
	_plaat_erbij("wolk@avond", Spul.wolk(true))
	var q: Art.Plaat = platen["wolk@avond"]
	platen["wolk@avond"] = Art.Plaat.new(q.img, q.dx - nul().x, q.dy - 400)
	_los("wolk", ["wolk"], 400)
	dingen[-1]["avond"] = "wolk@avond"
