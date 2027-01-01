# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/nachttrein/basis.gd"
## Een klein eethuisje langs een lange weg, recht van voren, laat in de middag. Een toog met krukken, een taart onder een stolp, koffie die nog dampt, een hoed op de laatste kruk, en niemand. Door het
## raam de weg met zijn populieren, en een vrachtwagen met iets groots onder een zeil: er steekt een groene staart onderuit. Iets vreemds: in de jukebox ligt geen plaat, daar staat een kikker te spelen.
##   zaal.gd  wand, vloer, deur en licht     buiten.gd  de weg en de vrachtwagen     spul.gd  alles wat los is     (doek, basis en kleuren: plekken/nachttrein)
## Standen (zet_beeld): `stolp` #heel, #half en #kruimels; `vrachtwagen` #staat en #weg; `spoor` is er eerst niet (niets), en dan `spoor#kruimels`: van de taart naar de jukebox.
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Buiten := preload("buiten.gd")
const Spul := preload("spul.gd")

func nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "Het wegrestaurant", "gebied": "onderweg", "binnen": true, "geluid": "binnen", "grond": "steen",
		"vloer": [[30, 264], [252, 258], [258, 342], [14, 342], [14, 300]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": {"speler": _sta(142, 318, 2), "maatje": _sta(84, 324, 0), "toog": _op(162, 166, 216, 3), "kruk": _op(100, 206, 247, 2), "jukebox": _sta(222, 276, 1), "deur": _sta(50, 284, 2)},
		"eigen_zit": ["toog", "kruk"],
		"uitgangen": [{"id": "weg", "naar": "", "vlak": [0, 88, 36, 166], "loop": _v(40, 276), "richting": "links"}],
		"grapjes": [
			{"id": "jukebox", "ding": "jukebox", "vlak": [206, 120, 56, 110], "geluid": "trompet", "doet": [{"deeltjes": "noot"}, {"schud": 1}, {"deeltjes": "noot"}]},
			{"id": "stolp", "ding": "stolp", "vlak": [64, 122, 40, 48], "geluid": "ting", "doet": [{"beeld": "stolp#op", "ms": 900}, {"deeltjes": "kruimel"}, {"geluid": "ting"}, {"beeld": "stolp#heel", "ms": 100}]},
			{"id": "koffie", "ding": "koffie", "vlak": [110, 138, 36, 34], "geluid": "slurp", "doet": [{"schud": 1}, {"beeld": "koffie#1", "ms": 240}, {"beeld": "koffie#0", "ms": 240}]},
			{"id": "vrachtwagen", "ding": "vrachtwagen", "vlak": [52, 72, 112, 60], "geluid": "toeter", "doet": [{"beeld": "vrachtwagen#staart", "ms": 180}, {"beeld": "vrachtwagen#staat", "ms": 180}, {"beeld": "vrachtwagen#staart", "ms": 180}, {"beeld": "vrachtwagen#staat", "ms": 100}],
				"derde": [{"beeld": "vrachtwagen#kijkt", "ms": 900}, {"beeld": "vrachtwagen#knipper", "ms": 130}, {"beeld": "vrachtwagen#kijkt", "ms": 700}, {"beeld": "vrachtwagen#staat", "ms": 100}]},
			{"id": "ventilator", "ding": "ventilator", "vlak": [182, 4, 84, 36], "geluid": "wind", "doet": [{"beeld": "ventilator#1", "ms": 60}, {"beeld": "ventilator#2", "ms": 60}, {"beeld": "ventilator#3", "ms": 60}, {"beeld": "ventilator#0", "ms": 60}, {"beeld": "ventilator#1", "ms": 60}, {"beeld": "ventilator#2", "ms": 60}, {"beeld": "ventilator#3", "ms": 60}, {"beeld": "ventilator#0", "ms": 100}]},
			{"id": "kruk", "ding": "kruk", "vlak": [44, 198, 36, 50], "geluid": "draai", "doet": [{"beeld": "kruk#1", "ms": 90}, {"beeld": "kruk#2", "ms": 90}, {"beeld": "kruk#0", "ms": 90}, {"beeld": "kruk#1", "ms": 120}, {"beeld": "kruk#2", "ms": 160}, {"beeld": "kruk#0", "ms": 100}]},
			{"id": "hoed", "ding": "hoed", "vlak": [158, 186, 36, 36], "geluid": "plof", "doet": [{"hop": 9}, {"hop": 4}]},
			{"id": "bel", "ding": "bel", "vlak": [2, 48, 36, 36], "geluid": "belletje", "doet": [{"beeld": "bel#1", "ms": 130}, {"beeld": "bel#2", "ms": 130}, {"beeld": "bel#1", "ms": 130}, {"beeld": "bel#2", "ms": 130}, {"beeld": "bel#0", "ms": 100}]}],
		"verstop": [_verstop("onder_de_kruk", 122, 268), _verstop("bij_de_jukebox", 196, 264), _verstop("bij_de_deur", 34, 296), _verstop("rechts_vooraan", 232, 330), _verstop("links_vooraan", 36, 334)],
	}

static var _doek: Image = null
static func _beeld() -> Image:
	if _doek == null: _doek = Zaal.teken().beeld(Zaal.licht)
	return _doek

func bouw_boven() -> void:
	maat(270, BOVEN)
	_plak(_beeld().get_region(Rect2i(0, 0, 270, M.BOVEN)), 0, 0, MUUR)

func bouw() -> void:
	maat(270, 360, nul())
	_plak(_beeld().get_region(Rect2i(0, M.BOVEN, 270, 360)), 0, 0, GROND)
	_niets()
	var ver := {"ver": true}
	# --- buiten, en aan de wand
	_plaat_erbij("vrachtwagen#staat", Buiten.vrachtwagen(0))
	_plaat_erbij("vrachtwagen#staart", Buiten.vrachtwagen(1))
	_plaat_erbij("vrachtwagen#kijkt", Buiten.vrachtwagen(2))
	_plaat_erbij("vrachtwagen#knipper", Buiten.vrachtwagen(3))
	_plaat_erbij("vrachtwagen#weg", platen["niets"])
	_los("vrachtwagen", ["vrachtwagen#staat"], 205, ver)
	_plaat_erbij("bord1", Spul.bord())
	_los("bord1", ["bord1"], 205, ver)
	for k in 3: _plaat_erbij("bel#%d" % k, Spul.bel(k))
	_los("bel", ["bel#0"], 205, ver)
	for k in 4: _plaat_erbij("ventilator#%d" % k, Spul.ventilator(k))
	_los("ventilator", ["ventilator#0", "ventilator#1", "ventilator#2", "ventilator#3"], 206, {"ver": true, "ms": 170})
	# --- de toog: wie erachter staat zit er tot zijn buik achter
	_plaat_erbij("toog", Spul.toog())
	_los("toog", ["toog"], 232)
	for s: String in ["heel", "half", "kruimels"]: _plaat_erbij("stolp#" + s, Spul.stolp(s))
	_plaat_erbij("stolp#op", Spul.stolp("heel", 12))
	_los("stolp", ["stolp#heel"], 233)
	for k in 2: _plaat_erbij("koffie#%d" % k, Spul.koffie(k))
	_los("koffie", ["koffie#0", "koffie#1"], 234, {"ms": 560})
	# --- de krukken
	for k in 3: _plaat_erbij("kruk#%d" % k, Spul.kruk(0, k))
	_los("kruk", ["kruk#0"], 246)
	for nr in [1, 2, 3]:
		_plaat_erbij("krukje%d" % nr, Spul.kruk(nr))
		_los("krukje%d" % nr, ["krukje%d" % nr], 246)
	_plaat_erbij("hoed", Spul.hoed())
	_los("hoed", ["hoed"], 247)
	for k in 4: _plaat_erbij("jukebox#%d" % k, Spul.jukebox(k))
	_los("jukebox", ["jukebox#0", "jukebox#1", "jukebox#2", "jukebox#3"], 231, {"ms": 260})
	_plaat_erbij("spoor#kruimels", Spul.spoor())
	_los("spoor", ["niets"], 232, ver)
	_dicht(206, 224, 262, 236)
