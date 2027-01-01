# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/klokkenmaker/basis.gd"
## Het atelier van een speelgoedmaker, recht van voren (voor later, voor elk spel). Houten dieren aan touwtjes die nog geen gezicht hebben, een kist vol neuzen, een hobbelschaap van houtkrullen,
## en midden in de kamer een tafel met de hele rivier in het klein. Het treintje rijdt daar rondjes, door de berg heen. Vooraan op de tafel staan drie heel kleine poppetjes.
##   maten.gd waar alles staat   kamer.gd muur, raam, plank, bank, vloer en licht   wereld.gd de tafel en het treintje   poppen.gd de dieren   los.gd de rest
## Het doek, de kleuren en basis.gd komen uit plekken/klokkenmaker.
const M := preload("maten.gd")
const Kamer := preload("kamer.gd")
const Wereld := preload("wereld.gd")
const Poppen := preload("poppen.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

const POP := {"kaal": {}, "gezicht": {"gezicht": true}, "dans1": {"gezicht": true, "dans": 1}, "dans2": {"gezicht": true, "dans": -1}}

static func _danst(wie: String) -> Array:
	return [{"beeld": wie + "#gezicht", "ms": 350}, {"beeld": wie + "#dans1", "ms": 200}, {"beeld": wie + "#dans2", "ms": 200}, {"beeld": wie + "#dans1", "ms": 200}, {"beeld": wie + "#dans2", "ms": 200}, {"beeld": wie + "#gezicht", "ms": 900}, {"geluid": "klik"}, {"beeld": wie + "#kaal", "ms": 100}]

func gegevens() -> Dictionary:
	return {
		"naam": "De speelgoedmaker", "gebied": "later", "binnen": true, "geluid": "werkplaats", "grond": "hout",
		"vloer": [_v(12, 346), _v(258, 346), _v(258, 318), _v(196, 312), _v(196, 276), _v(70, 276), _v(70, 300), _v(12, 306)],
		"staan": {"speler": _sta(104, 334, 1), "maatje": _sta(154, 308, 0), "speelgoedmaker": _sta(196, 338, 3), "bij_de_tafel": _sta(118, 284, 1)},
		"eigen_zit": ["bij_de_tafel"],
		"uitgangen": [{"id": "straat", "naar": "", "vlak": [0, 304, 42, 56], "loop": _v(22, 334), "richting": "links", "binnen": _v(70, 330)}],
		"grapjes": [
			{"id": "pop1", "ding": "pop1", "vlak": [10, 60, 44, 66], "geluid": "hout", "doet": _danst("pop1")},
			{"id": "pop2", "ding": "pop2", "vlak": [62, 40, 36, 96], "geluid": "hout", "doet": _danst("pop2")},
			{"id": "pop3", "ding": "pop3", "vlak": [102, 68, 62, 42], "geluid": "hout", "doet": _danst("pop3")},
			{"id": "trein", "ding": "trein", "vlak": [52, 176, 190, 66], "geluid": "fluitje", "doet": [{"geluid": "fluitje"}, {"deeltjes": "stof", "aantal": 4}, {"wacht": 400}]},
			{"id": "verf", "ding": "verf", "vlak": [192, 114, 34, 42], "geluid": "klodder", "doet": [{"beeld": "verf#geel", "ms": 450}, {"beeld": "verf#blauw", "ms": 450}, {"deeltjes": "druppel", "aantal": 4}, {"beeld": "verf#rood", "ms": 100}]},
			{"id": "lijm", "ding": "lijm", "vlak": [230, 116, 36, 42], "geluid": "plak", "doet": [{"beeld": "lijm#1", "ms": 300}, {"beeld": "lijm#2", "ms": 600}, {"beeld": "lijm#0", "ms": 100}]},
			{"id": "hobbeldier", "ding": "hobbeldier", "vlak": [0, 228, 66, 66], "geluid": "piep", "doet": [{"beeld": "hobbeldier#voor", "ms": 260}, {"beeld": "hobbeldier#recht", "ms": 120}, {"beeld": "hobbeldier#achter", "ms": 260}, {"beeld": "hobbeldier#recht", "ms": 120}, {"beeld": "hobbeldier#voor", "ms": 260}, {"beeld": "hobbeldier#recht", "ms": 100}, {"deeltjes": "kruimel", "aantal": 4}]},
			{"id": "kist", "ding": "kist", "vlak": [200, 260, 64, 54], "geluid": "krak", "doet": [{"schud": 1}, {"beeld": "kist#open", "ms": 1700}, {"geluid": "klop"}, {"beeld": "kist#dicht", "ms": 100}],
				"derde": [{"beeld": "kist#open", "ms": 500}, {"hop": 5}, {"hop": 4}, {"deeltjes": "ster"}, {"geluid": "klop"}, {"beeld": "kist#dicht", "ms": 100}]}],
		"verstop": [_verstop("onder_de_tafel", 128, 270), _verstop("bij_het_schaap", 74, 300), _verstop("bij_de_kist", 196, 306), _verstop("vooraan", 62, 346), _verstop("vooraan_rechts", 248, 340)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("pop1", M.POP1, Poppen.olifant, POP, ver)
	_los("pop2", M.POP2, Poppen.giraf, POP, ver)
	_los("pop3", M.POP3, Poppen.krokodil, POP, ver)
	_los("verf", M.VERF, Los.verf, {"rood": {}, "geel": {"kleur": "geel"}, "blauw": {"kleur": "blauw"}}, ver)
	_los("lijm", M.LIJM, Los.lijm, _reeks(3), ver)
	_los("trein", M.TREIN, Wereld.trein, _reeks(Wereld.BEELDEN))
	_lus("trein", range(Wereld.BEELDEN), 110)
	_los("hobbeldier", M.HOBBEL, Los.hobbeldier, {"recht": {}, "voor": {"kant": 1}, "achter": {"kant": -1}})
	_los("kist", M.KIST, Los.kist, {"dicht": {}, "open": {"stand": "open"}})
	_los("stof", Vector2i(146, 300), Los.stof, _reeks(8), {"rij": 900})
	_lus("stof", range(8), 360)
	_bezet(70, 262, 152)
	_bezet(4, 290, 60)
	_bezet(204, 308, 58)

func bouw_boven() -> void:
	maat(270, BOVEN)
	var img: Image = _tafel().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(img.get_pixel(x, y))

func _tafel() -> Kamer.Vel:
	var v := Kamer.teken()
	Wereld.tafel(v, M.BOVEN)
	return v

func _schilder() -> void:
	var img: Image = _tafel().klaar(func(x: int, y: int) -> float: return Kamer.licht(x, y - M.BOVEN))
	for y in h:
		for x in b:
			_kl[y * b + x] = Art.rgb(img.get_pixel(x, y + M.BOVEN))
			_laag[y * b + x] = GROND if y >= M.VLOER else MUUR
