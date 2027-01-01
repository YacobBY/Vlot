# SPDX-License-Identifier: GPL-3.0-or-later
extends "basis.gd"
## Een slaapcoupe in de nachttrein, recht van voren. Links twee bedden in een kast van mahonie, in het midden het raam waar de nacht voorbij schuift, met een klaptafeltje en thee voor twee, rechts de
## deur naar de coupe hiernaast. Iets vreemds: uit de dichte koffer lekt licht. Doe je hem open, dan rijdt er een klein treintje rond, met de lampjes aan.
##   coupe.gd  de kamer en het licht     buiten.gd  de nacht     spul.gd  alles wat los is     doek.gd, basis.gd, rijen.gd  het gereedschap van de plekken onderweg (ook luchtballon, woonwagen en wegrestaurant)
## Standen (zet_beeld): `bed1` en `bed2` zijn #leeg of #vol; `koffer` #dicht of #open; `deur` #dicht of #kier; `lampje` #aan of #uit; `uitzicht` #0 heuvels, #1 een brug, #2 lichtjes, #3 de zee.
const M := preload("maten.gd")
const Coupe := preload("coupe.gd")
const Buiten := preload("buiten.gd")
const Spul := preload("spul.gd")

func nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "De nachttrein", "gebied": "onderweg", "binnen": true, "geluid": "trein", "grond": "hout",
		"vloer": [[116, 238], [214, 238], [256, 300], [256, 342], [14, 342], [14, 312], [92, 300]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": {"speler": _sta(162, 316, 2), "maatje": _sta(106, 324, 0), "raam": _sta(168, 252, 1), "deur": _sta(226, 286, 1), "bed": _sta(126, 268, 2), "koffer": _sta(60, 326, 1),
			"op_bed1": _op(60, 201, 205, 0)},
		"eigen_zit": ["op_bed1", "bed", "koffer"],
		"uitgangen": [{"id": "deur", "naar": "", "vlak": [230, 86, 40, 176], "loop": _v(222, 268), "richting": "rechts"}],
		"grapjes": [
			{"id": "raam", "ding": "uitzicht", "vlak": [128, 52, 84, 80], "geluid": "trein", "doet": [{"deeltjes": "ster"}],
				"derde": [{"geluid": "trein"}, {"beeld": "uitzicht#trein0", "ms": 150}, {"beeld": "uitzicht#trein1", "ms": 150}, {"beeld": "uitzicht#trein2", "ms": 150}, {"beeld": "uitzicht#trein0", "ms": 150}, {"beeld": "uitzicht#trein1", "ms": 150}, {"beeld": "uitzicht#trein2", "ms": 150}, {"beeld": "uitzicht#0", "ms": 100}]},
			{"id": "lampje", "ding": "lampje", "vlak": [176, 132, 38, 38], "geluid": "klik", "doet": [{"beeld": "lampje#uit", "ms": 900}, {"geluid": "klik"}, {"beeld": "lampje#aan", "ms": 100}]},
			{"id": "thee", "ding": "thee", "vlak": [136, 138, 36, 36], "geluid": "ting", "doet": [{"schud": 1}, {"beeld": "thee#1", "ms": 200}, {"beeld": "thee#0", "ms": 200}]},
			{"id": "koffer", "ding": "koffer", "vlak": [10, 250, 84, 48], "geluid": "klik", "doet": [{"beeld": "koffer#open", "ms": 420}, {"beeld": "koffer#open1", "ms": 420}, {"beeld": "koffer#open2", "ms": 420}, {"beeld": "koffer#open", "ms": 420}, {"beeld": "koffer#open1", "ms": 420}, {"geluid": "klap"}, {"beeld": "koffer#dicht", "ms": 100}]},
			{"id": "deur", "ding": "deur", "vlak": [232, 90, 38, 166], "geluid": "deur", "doet": [{"beeld": "deur#kier", "ms": 900}, {"beeld": "deur#dicht", "ms": 100}],
				"derde": [{"beeld": "deur#kier", "ms": 400}, {"beeld": "deur#oog", "ms": 800}, {"beeld": "deur#oog2", "ms": 130}, {"beeld": "deur#oog", "ms": 500}, {"beeld": "deur#kier", "ms": 260}, {"beeld": "deur#dicht", "ms": 100}]},
			{"id": "hoedendoos", "ding": "hoedendoos", "vlak": [126, 0, 40, 36], "geluid": "plof", "doet": [{"beeld": "hoedendoos#1", "ms": 700}, {"beeld": "hoedendoos#2", "ms": 130}, {"beeld": "hoedendoos#1", "ms": 600}, {"beeld": "hoedendoos#0", "ms": 100}]},
			{"id": "onder_het_bed", "ding": "ogen", "vlak": [36, 206, 40, 36], "geluid": "muis", "doet": [{"beeld": "ogen#1", "ms": 700}, {"beeld": "ogen#2", "ms": 130}, {"beeld": "ogen#1", "ms": 800}, {"beeld": "ogen#0", "ms": 100}]},
			{"id": "bed2", "ding": "bed2", "vlak": [8, 62, 78, 64], "geluid": "zucht", "doet": [{"beeld": "bed2#vol2", "ms": 500}, {"beeld": "bed2#vol", "ms": 400}, {"deeltjes": "ster"}]},
			{"id": "bed1", "ding": "bed1", "vlak": [8, 152, 78, 50], "geluid": "plof", "doet": [{"schud": 1}, {"deeltjes": "stof"}]}],
		"verstop": [_verstop("onder_het_tafeltje", 176, 236), _verstop("op_het_kleed", 190, 322), _verstop("bij_de_koffer", 92, 306), _verstop("bij_de_deur", 232, 274), _verstop("links_vooraan", 30, 330)],
	}

static var _doek: Image = null
static func _beeld() -> Image:
	if _doek == null:
		_doek = Coupe.teken().beeld(Coupe.licht)
		Coupe.maanlicht(_doek)
	return _doek

func bouw_boven() -> void:
	maat(270, BOVEN)
	_plak(_beeld().get_region(Rect2i(0, 0, 270, M.BOVEN)), 0, 0, MUUR)

func bouw() -> void:
	maat(270, 360, nul())
	_plak(_beeld().get_region(Rect2i(0, M.BOVEN, 270, 360)), 0, 0, GROND)
	# --- de nacht: een lus van 32 beeldjes, waarvan er vier een naam van een cijfer hebben
	var nacht := []
	for k in Buiten.N:
		var naam := "uitzicht#%d" % (k / 8) if k % 8 == 0 else "uitzicht#%d_%d" % [k / 8, k % 8]
		_plaat_erbij(naam, Art.Plaat.new(Buiten.beeld(k), M.GLAS.position.x, M.GLAS.position.y))
		nacht.append(naam)
	for k in 3: _plaat_erbij("uitzicht#trein%d" % k, Art.Plaat.new(Buiten.trein(k), M.GLAS.position.x, M.GLAS.position.y))
	_los("uitzicht", nacht, 205, {"ver": true, "ms": 180})
	# --- de bedden
	for s: String in ["leeg", "vol", "vol2"]:
		_plaat_erbij("bed1#" + s, Spul.bed(1, s))
		_plaat_erbij("bed2#" + s, Spul.bed(2, s))
	_los("bed2", ["bed2#vol", "bed2#vol2"], 205, {"ver": true, "ms": 1100})
	_los("bed1", ["bed1#leeg"], 205, {"ver": true})
	for k in 3: _plaat_erbij("ogen#%d" % k, Spul.ogen(k))
	_los("ogen", ["ogen#0"], 205, {"ver": true})
	for s: String in ["dicht", "kier", "oog", "oog2"]: _plaat_erbij("deur#" + s, Spul.deur(s))
	_los("deur", ["deur#dicht"], 205, {"ver": true})
	for k in 3: _plaat_erbij("hoedendoos#%d" % k, Spul.hoedendoos(k))
	_los("hoedendoos", ["hoedendoos#0"], 205, {"ver": true})
	# --- op het tafeltje
	for k in 2: _plaat_erbij("thee#%d" % k, Spul.thee(k))
	_los("thee", ["thee#0", "thee#1"], 221, {"ms": 520})
	for s: String in ["aan", "uit"]: _plaat_erbij("lampje#" + s, Spul.lampje(s))
	_los("lampje", ["lampje#aan"], 220)
	# --- op de vloer
	_plaat_erbij("trapje", Spul.trapje())
	_los("trapje", ["trapje"], 242)
	for s: String in ["dicht", "open", "open1", "open2"]: _plaat_erbij("koffer#" + s, Spul.koffer(s))
	_los("koffer", ["koffer#dicht"], 290)
	_dicht(18, 284, 74, 292)
