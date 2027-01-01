# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Straatspul voor de veertig borden van Tenzij (verhalen/uitgeschreven/tenzij-borden.md, de tabel onderaan), in beeld/straat7.png + .json. `bak.sh straat7`.
## Recht van voren, zoals plekken/rechtstraat; een beetje van boven gezien. (0, 0) = midden onder, waar het de grond raakt. Borden zijn leeg: het spel zet er letters op, in het vlak dat bij `anker` staat.
##   standbeeld#0 #brood (5: het beeld krijgt het brood)     winkeldeur#dicht #open (6 en 26: met een streep op de deurpost, en hij gaat naar buiten open)     raam#dicht #open (3, 6, 26)
##   deur_luik#dicht #luik #open (3: met een kattenluik)     deur_bel#dicht #open (33)     liftdeur#dicht #kier #open (24)     ijskar (9)     schommel#0 #1 #2 (38: midden, naar je toe, van je af)
##   bord_pijl#rechts #links #op #neer (28)     bord_rond (22: daar komt de grote 12 op)     hinkelbaan (29: plat op de grond)     hek#dicht #open (16, 32, 35)     hekstuk (16 en 32: zet ze naast elkaar)     plas#0 #1 (14)
const D := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Ruis := preload("res://kern/ruis.gd")
const RECHTS := D.RECHTS
const VOOR := D.VOOR

static func platen() -> Dictionary:
	return {
		"standbeeld#0": _standbeeld.bind(false), "standbeeld#brood": _standbeeld.bind(true), "ijskar": _ijskar, "schommel#0": _schommel.bind(0.0), "schommel#1": _schommel.bind(0.42), "schommel#2": _schommel.bind(-0.42),
		"bord_pijl#rechts": _bord_pijl.bind(0), "bord_pijl#op": _bord_pijl.bind(1), "bord_pijl#links": _bord_pijl.bind(2), "bord_pijl#neer": _bord_pijl.bind(3), "bord_rond": _bord_rond,
		"liftdeur#dicht": _liftdeur.bind(0.0), "liftdeur#kier": _liftdeur.bind(0.4), "liftdeur#open": _liftdeur.bind(1.0),
		"deur_luik#dicht": _deur_luik.bind(0), "deur_luik#luik": _deur_luik.bind(1), "deur_luik#open": _deur_luik.bind(2), "deur_bel#dicht": _deur_bel.bind(false), "deur_bel#open": _deur_bel.bind(true),
		"winkeldeur#dicht": _winkeldeur.bind(false), "winkeldeur#open": _winkeldeur.bind(true), "raam#dicht": _raam.bind(false), "raam#open": _raam.bind(true),
		"hek#dicht": _hek.bind(false), "hek#open": _hek.bind(true), "hekstuk": _hekstuk, "plas#0": _plas.bind(0), "plas#1": _plas.bind(1),
	}

static func bak(uit: String) -> void:
	var d := platen()
	var kies := OS.get_environment("STRAAT7")
	var namen: Array = d.keys().filter(func(n: String) -> bool: return kies == "" or n.get_slice("#", 0) in kies.split(","))
	for n: String in D.STOF: D.Stof.haal(n)
	var klaar := []
	klaar.resize(namen.size())
	var een := func(i: int) -> void:
		var v := D.Vat.new()
		v.T = Transform3D(Basis(RECHTS, Vector3.UP, VOOR), Vector3.ZERO)      # x langs het scherm, y omhoog, z naar je toe
		v.maat = MAAT.get((namen[i] as String).get_slice("#", 0), 1.0)
		(d[namen[i]] as Callable).call(v)
		klaar[i] = v.klaar()
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, namen.size(), 6))
	var p := {}
	for i in namen.size(): p[namen[i]] = klaar[i]
	if kies == "" or "hinkelbaan" in kies.split(","): p["hinkelbaan"] = _hinkelbaan()
	D.Stof.alle.clear()
	var at := Teken.atlas(p)
	Teken.bewaar(at[0], uit + "/straat7.png")
	load("res://kern/bak.gd")._schrijf(uit + "/straat7.json", {"platen": at[1], "anker": _ankers()})

const MAAT := {"winkeldeur": 1.18, "deur_luik": 1.18, "deur_bel": 1.18, "liftdeur": 1.18, "raam": 1.08}      ## zo past Otter met zijn pet op erdoor

static func _ankers() -> Dictionary:                       # ANKER staat in maat 1
	var uit := {}
	for n: String in ANKER:
		var m: float = MAAT.get(n, 1.0)
		var keer := func(w: Array) -> Array: return w.map(func(g: float) -> int: return roundi(g * m))
		uit[n] = {}
		for k: String in ANKER[n]: uit[n][k] = ANKER[n][k].map(keer) if ANKER[n][k][0] is Array else keer.call(ANKER[n][k])
	return uit

## Waar het spel iets op of in zet, in pixels vanaf (0, 0). Een plek is [x, y], een vlak is [x, y, breed, hoog] met x en y linksboven.
const ANKER := {
	"standbeeld": {"hand": [24, -41]},                     # wat je hem geeft komt hier, op zijn hand
	"winkeldeur": {"bord": [-18, -63, 37, 6], "streep": [18, -29], "in": [-15, -58, 31, 55]},
	"deur_luik": {"luik": [-6, -17, 11, 11], "in": [-15, -56, 30, 53]},
	"deur_bel": {"bel": [31, -38], "in": [-14, -52, 28, 49]},
	"liftdeur": {"in": [-19, -55, 37, 54], "wijzer": [0, -60], "knop": [22, -27]},
	"ijskar": {"bord": [-13, -19, 26, 12], "ijs": [[-18, -34], [-6, -34], [5, -34], [16, -34]]},
	"schommel": {"zit0": [0, -18], "zit1": [0, -7], "zit2": [0, -36]},
	"raam": {"in": [-18, -43, 36, 32], "dorpel": [0, -7]},
	"bord_rond": {"vlak": [-15, -73, 30, 30]},
	"bord_pijl": {"as": [0, -53]},
	"hek": {"door": [-20, -2, 40, 4]},
	"hinkelbaan": {"vak": [[0, -8], [0, -23], [-11, -39], [11, -39], [0, -55], [-10, -70], [10, -70], [0, -86]], "keer": [0, -101]},      # van voor naar achter
}

## Recht van voren is alles opzij 2,83 pixel per maat, en omhoog 2. Een cirkel moet dus hoger zijn dan breed.
const HOOG := 1.415
const SCHIJF := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))      ## de as van een bus naar de kijker

static func _spikkel(k: int, zaad: int) -> Callable:
	return func(q: Vector3, n: Vector3) -> Variant:
		if Ruis.punt(floori(q.x * 1.7), floori(q.y * 1.7) * 17 + floori(q.z * 1.7) * 131, zaad) < 0.09: return k
		return ["groen", 4] if n.y > 0.5 and Ruis.vlek(q.x + 9.0, q.z + q.y + 4.0, 2.4, zaad) > 0.72 else 0

static func _standbeeld(v: D.Vat, brood: bool) -> void:    # een oude burgemeester, met zijn hand open
	var s := _spikkel(1, 5)
	v.doos(Vector3(0, 0.8, 0), Vector3(7.0, 0.8, 5.0), "steen", "trede", {"rond": 0.2, "kl": s})
	v.doos(Vector3(0, 5.0, 0), Vector3(5.6, 3.6, 3.8), "steen", "voetstuk", {"rond": 0.2, "toon": -1, "kl": s})
	v.doos(Vector3(0, 8.8, 0), Vector3(6.2, 0.6, 4.3), "steen", "rand", {"rond": 0.2, "toon": -1})
	v.doos(Vector3(0, 5.0, 3.9), Vector3(3.2, 1.9, 0.16), "koper", "plaatje", {"rond": 0.08})
	for k: float in [-1.0, 1.0]:
		v.staf(Vector3(1.45 * k, 9.6, 0.3), Vector3(1.25 * k, 16.0, 0), 1.20, 1.30, "steen", "been%d" % int(k), {"kl": s})
		v.bol(Vector3(1.7 * k, 9.9, 1.3), Vector3(1.25, 0.8, 1.9), "steen", "schoen%d" % int(k))
	v.T = v.T * Transform3D(Basis.IDENTITY, Vector3(0, 3.6, 0))
	v.bol(Vector3(0, 18.6, 0), Vector3(3.3, 6.0, 2.9), "steen", "jas", {"kl": s})
	v.draai(Vector3(0, 11.6, 0), [[0, 0], [3.5, 0], [2.9, 4.4], [0, 4.4]], "steen", "jas", {"vloei": 1.0, "rond": 0.2, "kl": s})
	for y: float in [15.6, 18.2, 20.8]: v.stempel(Vector3(0.2, y, 3.0), ["d"], {"d": ["steen", 6]}, {"diep": 1.6})
	v.bol(Vector3(0, 27.0, 0.3), Vector3(2.9, 3.9, 2.8), "steen", "kop", {"kl": s})
	v.bol(Vector3(0, 25.6, 2.8), Vector3(1.35, 1.4, 1.1), "steen", "kop", {"vloei": 0.6})
	for k: float in [-1.0, 1.0]:
		v.bol(Vector3(2.5 * k, 30.0, 0), Vector3(0.95, 1.2, 0.7), "steen", "oor%d" % int(k))
		v.stempel(Vector3(1.15 * k, 27.4, 2.9), ["d", "d"], {"d": ["steen", 6]}, {"diep": 1.6})
	v.stempel(Vector3(0, 26.4, 3.9), ["dd"], {"d": ["steen", 6]}, {"diep": 1.6})
	v.draai(Vector3(0, 30.6, 0.2), [[0, 0], [3.6, 0], [3.7, 0.5], [2.3, 0.7], [2.5, 5.6], [0, 5.7]], "steen", "hoed", {"rond": 0.16, "kl": s})
	v.staf(Vector3(3.0, 21.4, 0.6), Vector3(5.2, 17.6, 2.0), 1.2, 1.05, "steen", "arm", {"kl": s})
	v.staf(Vector3(5.2, 17.6, 2.0), Vector3(7.6, 18.6, 3.2), 1.05, 0.9, "steen", "arm", {"vloei": 0.5})
	v.bol(Vector3(8.5, 18.9, 3.5), Vector3(1.4, 0.7, 1.3), "steen", "arm", {"vloei": 0.5})
	v.staf(Vector3(-3.0, 21.4, 0.4), Vector3(-4.4, 15.6, 1.4), 1.2, 1.0, "steen", "arm2", {"kl": s})
	v.staf(Vector3(-4.6, 15.8, 1.8), Vector3(-5.2, 9.6, 2.4), 0.42, 0.42, "steen", "stok")
	if brood: v.bol(Vector3(8.6, 20.6, 3.6), Vector3(2.5, 1.7, 1.5), "korst", "brood", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return ["deeg", 2] if fposmod(q.x + q.y * 0.5 + 0.6, 1.7) < 0.55 and q.y > -0.4 else 0})

static func _ijskar(v: D.Vat) -> void:
	v.doos(Vector3(0, 9.6, 0), Vector3(9.4, 5.0, 4.4), "mint", "kar", {"rond": 0.5, "kl": func(q: Vector3, n: Vector3) -> Variant:
		if n.y > 0.7: return -1
		if absf(q.x) < 4.6 and absf(q.y + 0.1) < 2.9 and q.z > 4.0: return ["room", 2]                 # een leeg vlak, voor een bordje
		return ["room", 3] if fposmod(q.x + 1.3, 2.6) < 1.3 else 0})
	v.doos(Vector3(0, 14.9, 0), Vector3(10.0, 0.6, 5.0), "room", "blad", {"rond": 0.25})
	var i := 0
	for q: Array in [[-6.2, "roze"], [-2.2, "geel"], [1.8, "hout_d"], [5.8, "blauw"]]:
		v.bus(Vector3(q[0], 15.9, -0.4), 0.7, 1.7, 1.8, "staal", "bak%d" % i, {"rond": 0.2})
		v.bol(Vector3(q[0], 16.5, -0.4), Vector3(1.45, 1.5, 1.45), q[1], "ijs%d" % i, {"toon": -1})
		i += 1
	for x: float in [-6.0, 6.0]:
		v.ring(Vector3(x, 4.4, 4.9), 2.9, 0.52, "nacht", "wiel%d" % int(x), {"as": SCHIJF, "rek": Vector3(1, 1, HOOG)})
		for k in 3: v.staf(Vector3(x + cos(PI * k / 3.0 + 0.5) * 2.6, 4.4 + sin(PI * k / 3.0 + 0.5) * 2.6 * HOOG, 4.9), Vector3(x - cos(PI * k / 3.0 + 0.5) * 2.6, 4.4 - sin(PI * k / 3.0 + 0.5) * 2.6 * HOOG, 4.9), 0.24, 0.24, "rood", "spaak%d" % int(x))
		v.bol(Vector3(x, 4.4, 5.2), Vector3(0.85, 1.2, 0.7), "goud", "naaf%d" % int(x))
	v.draad([Vector3(9.2, 12.4, 0), Vector3(12.2, 13.4, 0), Vector3(13.4, 15.4, 0)], 0.5, "staal", "duwstang")
	v.staf(Vector3(13.4, 15.5, -2.2), Vector3(13.4, 15.5, 2.2), 0.62, 0.62, "hout_d", "greep")
	v.staf(Vector3(-0.2, 15, -3.2), Vector3(-0.2, 37.0, -3.2), 0.46, 0.46, "hout", "paal")
	var f := func(q: Vector3) -> float:                    # de parasol
		var rho := Vector2(q.x, q.z).length()
		var c := absf(cos(4.0 * atan2(q.z, q.x)))
		var s := Vector2(rho / (11.4 * (0.955 + 0.045 * c)), q.y / 6.6)
		var l := s.length()
		return maxf(absf(l * (l - 1.0) / maxf(Vector2(s.x / 11.4, s.y / 6.6).length(), 1e-4)) - 0.18, (1.0 - sqrt(c)) * 1.5 - q.y) * 0.75
	v.eigen(Vector3(-0.2, 31.0, -3.2), f, 13.4, "rood", "parasol", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
		if Vector2(Vector2(q.x, q.z).length() / 11.1, q.y / 6.5).length() < 1.0: return 2
		return ["room", 2] if posmod(floori(atan2(q.z, q.x) / TAU * 8.0), 2) == 0 else 0})
	v.bol(Vector3(-0.2, 38.2, -3.2), Vector3(0.8, 1.1, 0.8), "goud", "knop")
	v.draai(Vector3(0, 6.8, 4.7), [[0, 0], [0.2, 0], [1.3, 2.9], [0, 2.9]], "deeg", "hoorntje", {"rond": 0.1})
	v.bol(Vector3(0, 10.6, 4.9), Vector3(1.6, 1.9, 0.9), "roze", "bolletje", {"toon": -1})

static func _schommel(v: D.Vat, hoek: float) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]: v.staf(Vector3(10.6 * x, 0, 5.4 * z), Vector3(9.0 * x, 33.0, 0), 0.72, 0.66, "stof_r" if z > 0 else "stof_r", "paal%d%d" % [int(x), int(z)], {"toon": 0 if z > 0 else 2})
		v.staf(Vector3(10.1 * x, 9.0, 3.9), Vector3(10.1 * x, 9.0, -3.9), 0.46, 0.46, "stof_r", "dwars%d" % int(x), {"toon": 1})
	v.staf(Vector3(-10.2, 33.2, 0), Vector3(10.2, 33.2, 0), 0.85, 0.85, "stof_r", "balk")
	var lang := 24.6
	var zit := Vector3(0, 33.0 - cos(hoek) * lang, sin(hoek) * lang)
	for x: float in [-3.1, 3.1]:
		v.staf(Vector3(x, 33.0, 0), zit + Vector3(x, 0, 0), 0.26, 0.26, "papier", "touw%d" % int(x), {"kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if fposmod(q.y, 1.6) < 0.7 else 0})
		v.ring(Vector3(x, 33.2, 0), 1.0, 0.28, "staal", "oog%d" % int(x), {"as": Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1))})
	v.doos(zit, Vector3(4.0, 0.5, 1.7), "hout", "plank", {"rond": 0.2, "hoek": Vector3(hoek, 0, 0), "kl": func(q: Vector3, n: Vector3) -> Variant: return 1 if fposmod(q.z * 1.2 + 0.3, 1.1) < 0.2 and n.y > 0.5 else 0})

static func _paal(v: D.Vat, top: float) -> void:
	v.draai(Vector3.ZERO, [[0, 0], [2.0, 0], [1.9, 0.7], [0.9, 1.1], [0, 1.1]], "ijzer", "voet", {"rond": 0.1})
	v.staf(Vector3(0, 0.8, 0), Vector3(0, top, 0), 0.62, 0.62, "staal", "paal", {"toon": 1})

static func _bord_pijl(v: D.Vat, kant: int) -> void:       # de pijl zit los op zijn as
	_paal(v, 22.0)
	v.bus(Vector3(0, 27.0, 0.4), 0.45, 6.4, 6.4, "room", "rand", {"as": SCHIJF, "rek": Vector3(1, 1, HOOG), "rond": 0.16})
	v.bus(Vector3(0, 27.0, 0.8), 0.40, 5.6, 5.6, "blauw_d", "vlak", {"as": SCHIJF, "rek": Vector3(1, 1, HOOG), "rond": 0.10})
	var pijl: Array = []                                   # in pixels getekend, en dan omgerekend
	for q: Array in [[-10.5, -2.6], [1.5, -2.6], [1.5, -7.6], [11.0, 0.0], [1.5, 7.6], [1.5, 2.6], [-10.5, 2.6]]:
		var p := Vector2(q[0], q[1]).rotated(PI * 0.5 * kant)
		pijl.append([p.x / 2.83, p.y / 2.0])
	v.plaat(Vector3(0, 27.0, 1.35), pijl, 0.16, "room", "pijl", {"rond": 0.06})
	v.bol(Vector3(0, 27.0, 1.6), Vector3(0.5, 0.7, 0.4), "staal", "as")

static func _bord_rond(v: D.Vat) -> void:
	_paal(v, 21.0)
	v.bus(Vector3(0, 29.0, 0.4), 0.45, 8.8, 8.8, "rood", "rand", {"as": SCHIJF, "rek": Vector3(1, 1, HOOG), "rond": 0.16})
	v.bus(Vector3(0, 29.0, 0.8), 0.40, 7.4, 7.4, "room", "vlak", {"as": SCHIJF, "rek": Vector3(1, 1, HOOG), "rond": 0.10, "toon": -1})

## Een deur in een kozijn: k = kleur; open 0 tot 1 draait hem naar binnen (weg) of naar buiten (naar je toe). Geeft het stelsel van de deur, met x = 0 bij het scharnier.
static func _kozijn(v: D.Vat, half_: float, hoog: float, k: String, binnen: String) -> void:
	v.doos(Vector3(0, 0.7, 1.6), Vector3(half_ + 1.8, 0.7, 2.2), "steen", "stoep", {"rond": 0.2, "toon": -1})
	v.doos(Vector3(0, hoog * 0.5 + 1.2, -0.4), Vector3(half_ + 1.3, hoog * 0.5 + 1.2, 1.0), k, "kozijn", {"rond": 0.2})
	v.doos(Vector3(0, hoog * 0.5 + 1.2, 0.4), Vector3(half_, hoog * 0.5, 1.3), binnen, "kozijn", {"weg": true, "rond": 0.0, "toon": 4, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var y := q.y + hoog * 0.5                          # onderaan zie je de vloer van de gang, en dan pas de muur
		if y > 8.6: return 0
		return ["hout_d", 5 if fposmod(q.x * (1.0 + y * 0.03), 2.6) > 0.3 else 6]})

## De deur staat open, naar binnen: je ziet hem smal, en de onderkant loopt mee omhoog de gang in. Wat boven de post uit zou komen zit achter de muur.
static func _naar_binnen(v: D.Vat, half_: float, hoog: float, k: String, kl: Callable) -> void:
	var w := half_ * 0.80
	var op := half_ * 1.18
	v.plaat(Vector3(-half_ + 0.1, 1.2, -0.72), [[0, 0], [w, op], [w, hoog], [0, hoog]], 0.16, k, "deur", {"rond": 0.03, "toon": 1, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		var u := q.x / w
		return -2 if u > 0.90 else kl.call(u, q.y - op * u)})
	v.bol(Vector3(-half_ + w - 0.5, 1.2 + op + hoog * 0.44, -0.3), Vector3(0.6, 0.95, 0.5), "goud", "knop", {"toon": 1})

static func _paneel(half_: float, hoog: float, vakken: Array) -> Callable:      # vakken: [x, y, halve breedte, halve hoogte] in het stelsel van de deur
	return func(q: Vector3, n: Vector3) -> Variant:
		for p: Array in vakken:
			var d := Vector2(absf(q.x - p[0]) - p[2], absf(q.y - p[1]) - p[3])
			if maxf(d.x, d.y) < 0.0: return 2 if (q.y - p[1] > p[3] - 0.6 or q.x - p[0] < -p[2] + 0.42) else (-1 if (q.y - p[1] < -p[3] + 0.6 or q.x - p[0] > p[2] - 0.42) else 0)
		return 0

static func _deur_luik(v: D.Vat, stand: int) -> void:
	_kozijn(v, 5.4, 27.0, "room", "nacht")
	if stand == 2:
		_naar_binnen(v, 5.4, 27.0, "blauw_d", func(u: float, y: float) -> Variant:
			if absf(u - 0.46) < 0.26 and absf(y - 5.6) < 3.4: return ["hout", 4 if absf(y - 7.0) > 0.3 else 5]
			return 2 if (absf(u - 0.24) < 0.16 or absf(u - 0.66) < 0.16) and absf(y - 20.0) < 5.0 else 0)
		return
	v.T = v.T * Transform3D(Basis.IDENTITY, Vector3(-5.2, 14.7, -0.2))
	v.doos(Vector3(5.2, 0, 0), Vector3(5.15, 13.4, 0.45), "blauw_d", "deur", {"rond": 0.1, "kl": _paneel(5.2, 13.4, [[-2.5, 7.0, 1.9, 4.9], [2.5, 7.0, 1.9, 4.9]])})
	v.bol(Vector3(9.2, -0.6, 0.9), Vector3(0.8, 1.1, 0.7), "goud", "knop")
	v.doos(Vector3(5.2, -8.6, 0.5), Vector3(2.7, 3.5, 0.28), "hout", "luiklijst", {"rond": 0.12})      # het kattenluik
	if stand == 0:
		v.doos(Vector3(5.2, -8.8, 0.8), Vector3(2.0, 2.8, 0.20), "hout", "luik", {"rond": 0.08, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 2 if absf(q.y - 1.0) < 0.22 else 0})
		return
	v.doos(Vector3(5.2, -8.8, 0.8), Vector3(2.0, 2.8, 0.20), "nacht", "luik", {"rond": 0.08, "toon": 3})
	v.doos(Vector3(5.2, -5.9, 2.0), Vector3(2.1, 0.26, 2.0), "hout", "klep", {"rond": 0.08, "hoek": Vector3(0.10, 0, 0), "toon": -1})

static func _deur_bel(v: D.Vat, open: bool) -> void:
	_kozijn(v, 5.0, 25.0, "hout", "nacht")
	# de bel, aan een krul, met een koordje
	v.draad([Vector3(7.4, 22.0, 0), Vector3(8.6, 24.6, 0.6), Vector3(10.6, 24.8, 1.2), Vector3(11.0, 23.0, 1.4)], 0.38, "ijzer", "krul")
	v.draai(Vector3(11.0, 18.4, 1.4), [[0, 4.4]] + D.lijn([[1.0, 4.3], [1.5, 3.2], [1.7, 1.4], [2.4, 0.2]]) + [[0, 0.2]], "goud", "bel", {"rond": 0.12})
	v.staf(Vector3(11.0, 18.4, 1.4), Vector3(11.0, 12.6, 1.4), 0.24, 0.24, "papier", "koord")
	v.bol(Vector3(11.0, 12.0, 1.4), Vector3(0.8, 1.1, 0.8), "rood", "kwastje")
	if open:
		_naar_binnen(v, 5.0, 25.0, "stof_r", func(u: float, y: float) -> Variant:
			if absf(u - 0.46) < 0.30 and absf(y - 18.4) < 4.4: return ["stof_r", 6] if absf(u - 0.46) < 0.05 or absf(y - 18.4) < 0.4 else ["water", 4]
			return 2 if absf(u - 0.46) < 0.32 and absf(y - 6.2) < 3.9 else 0)
		return
	v.T = v.T * Transform3D(Basis.IDENTITY, Vector3(-4.8, 13.7, -0.2))
	v.doos(Vector3(4.8, 0, 0), Vector3(4.75, 12.4, 0.45), "stof_r", "deur", {"rond": 0.1, "kl": _paneel(4.8, 12.4, [[0.0, -6.4, 3.3, 3.9]])})
	v.doos(Vector3(4.8, 5.6, 0.4), Vector3(3.0, 4.4, 0.22), "water", "ruit", {"rond": 0.06, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["stof_r", 2] if absf(q.x) < 0.3 or absf(q.y) < 0.4 else (-1 if absf(q.x + q.y * 0.5 - 1.0) < 0.35 else 0)})
	v.bol(Vector3(8.6, -0.8, 0.9), Vector3(0.75, 1.05, 0.7), "goud", "knop")

static func _winkeldeur(v: D.Vat, open: bool) -> void:      # met een streep op de post: zo groot moet je zijn
	_kozijn(v, 5.8, 28.0, "groen_d", "nacht")
	v.doos(Vector3(0, 30.6, 0.6), Vector3(7.6, 2.3, 0.7), "groen_d", "bord", {"rond": 0.2, "toon": 1})
	v.doos(Vector3(0, 30.6, 1.35), Vector3(6.6, 1.6, 0.14), "room", "bordvlak", {"rond": 0.06, "toon": -1})
	var t := v.T
	v.T = t * Transform3D(Basis(Vector3.UP, -1.05 if open else 0.0), Vector3(-5.6, 15.2, 0.2))      # naar buiten, naar je toe
	v.doos(Vector3(5.6, 0, 0), Vector3(5.5, 13.9, 0.45), "groen_d", "deur", {"rond": 0.1, "toon": -1, "kl": _paneel(5.6, 13.9, [[0.0, -9.4, 3.9, 2.7]])})
	v.doos(Vector3(5.6, 4.0, 0.3), Vector3(4.1, 8.4, 0.34), "water", "ruit", {"rond": 0.06, "toon": -1, "kl": func(q: Vector3, _n: Vector3) -> Variant: return -2 if absf(q.x + q.y * 0.45 - 1.6) < 0.5 or absf(q.x + q.y * 0.45 + 1.0) < 0.28 else 0})
	v.staf(Vector3(9.9, -4.6, 0.9), Vector3(9.9, 1.0, 0.9), 0.44, 0.44, "goud", "greep")
	v.T = t
	v.doos(Vector3(6.5, 15.0, 0.75), Vector3(0.78, 0.5, 0.14), "rood", "streep", {"rond": 0.04})
	for y: float in [5.0, 7.5, 10.0, 12.5, 17.5, 20.0]: v.stempel(Vector3(6.5, y, 0.7), ["dd"], {"d": ["room", 2]}, {"diep": 1.0})

static func _raam(v: D.Vat, open: bool) -> void:
	var y := 14.0
	v.doos(Vector3(0, y, 0), Vector3(7.6, 9.4, 0.9), "room", "kozijn", {"rond": 0.2})
	v.doos(Vector3(0, y, 0.6), Vector3(6.4, 8.0, 1.0), "nacht", "kozijn", {"weg": true, "rond": 0.0, "toon": 4})
	var ruit := func(q: Vector3, _n: Vector3) -> Variant: return -2 if absf(q.x + q.y * 0.6 - 1.4) < 0.5 or absf(q.x + q.y * 0.6 + 2.6) < 0.3 else 0
	for k in 2:                                            # het onderste raam schuift omhoog
		var h := y + 4.1 if k == 0 else (y - 3.9 if not open else y + 3.3)
		v.doos(Vector3(0, h, 0.0 + k * 0.5), Vector3(6.4, 4.1, 0.30), "room", "raam%d" % k, {"rond": 0.1, "toon": 1 - k})
		v.doos(Vector3(0, h, 0.25 + k * 0.5), Vector3(5.5, 3.2, 0.12), "water", "ruit%d" % k, {"rond": 0.04, "toon": -1, "kl": ruit})
		v.doos(Vector3(0, h, 0.35 + k * 0.5), Vector3(0.30, 3.3, 0.12), "room", "ruit%d" % k, {"rond": 0.04})
	v.doos(Vector3(0, y - 10.0, 1.6), Vector3(8.6, 0.7, 2.2), "steen", "dorpel", {"rond": 0.2, "toon": -1})
	v.hand = Vector3.ZERO
	for q: Array in [[-5.2, "rood"], [-3.2, "geel"], [4.6, "roze"]]:      # bloemen op de dorpel
		v.bus(Vector3(q[0], y - 8.3, 2.2), 1.0, 0.8, 1.05, "koper", "pot%d" % int(q[0] * 10.0), {"rond": 0.14})
		v.bol(Vector3(q[0], y - 6.3, 2.2), Vector3(1.3, 1.3, 1.1), "groen", "blad%d" % int(q[0] * 10.0))
		v.bol(Vector3(q[0] + 0.3, y - 5.2, 2.5), Vector3(0.75, 0.85, 0.6), q[1], "bloem%d" % int(q[0] * 10.0))

static func _liftdeur(v: D.Vat, open: float) -> void:
	v.doos(Vector3(0, 16.6, 0), Vector3(8.8, 16.6, 0.9), "koper", "lijst", {"rond": 0.25})
	v.doos(Vector3(0, 14.2, 0.5), Vector3(6.6, 13.6, 1.0), "hout_d", "lijst", {"weg": true, "rond": 0.0, "toon": 2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return 1 if fposmod(q.x, 2.2) < 0.24 else (-2 if q.y > 9.0 else 0)})
	for k: float in [-1.0, 1.0]: v.doos(Vector3((3.3 + open * 3.0) * k, 14.2, 0.2), Vector3(3.25 - open * 1.55, 13.5, 0.30), "staal", "deur%d" % int(k), {"rond": 0.08, "toon": 1, "kl": func(q: Vector3, _n: Vector3) -> Variant:
		if absf(q.y - 1.0) < 9.4 and absf(q.y - 1.0) > 8.8 and absf(q.x) < 2.3: return 2
		return 1 if absf(absf(q.x) - 2.3) < 0.18 and absf(q.y - 1.0) < 9.2 else 0})
	v.bus(Vector3(0, 30.6, 0.9), 0.24, 2.7, 2.7, "room", "wijzer", {"as": SCHIJF, "rek": Vector3(1, 1, 1.0), "rond": 0.06, "toon": -1})
	v.doos(Vector3(0, 28.6, 1.0), Vector3(3.4, 1.9, 0.6), "koper", "wijzer", {"weg": true, "rond": 0.0})
	v.staf(Vector3(0, 30.6, 1.3), Vector3(-1.5 + open * 3.0, 32.4, 1.3), 0.26, 0.20, "rood", "naald")
	v.bol(Vector3(7.7, 14.0, 1.0), Vector3(0.62, 0.85, 0.4), "licht" if open > 0.0 else "room", "knop")

static func _hekvorm(v: D.Vat, x0: float, n: int, g: String) -> void:      # witte latten met een puntje
	for i in n: v.plaat(Vector3(x0 + i * 2.3, 0, 0.3), [[-0.72, 2.0], [0.72, 2.0], [0.72, 11.6], [0, 13.0], [-0.72, 11.6]], 0.22, "room", "%s%d" % [g, i % 2], {"rond": 0.08})
	for y: float in [4.6, 9.4]: v.doos(Vector3(x0 + (n - 1) * 1.15, y, -0.2), Vector3((n - 1) * 1.15 + 0.9, 0.62, 0.26), "room", g + "lat", {"rond": 0.08, "toon": 1})

static func _hek(v: D.Vat, open: bool) -> void:            # een hek, helemaal alleen: er zit niets naast
	for k: float in [-1.0, 1.0]:
		v.doos(Vector3(8.0 * k, 7.4, 0), Vector3(0.95, 7.4, 0.95), "room", "post%d" % int(k), {"rond": 0.18, "toon": 1})
		v.bol(Vector3(8.0 * k, 15.8, 0), Vector3(1.25, 1.5, 1.25), "room", "bolletje%d" % int(k))
	var t := v.T
	v.T = t * Transform3D(Basis(Vector3.UP, -1.0 if open else 0.0), Vector3(-6.9, 0, 0))
	_hekvorm(v, 0.9, 6, "lat")
	v.staf(Vector3(0.6, 4.4, -0.3), Vector3(12.4, 9.6, -0.3), 0.40, 0.40, "room", "schoor", {"toon": 2})
	v.bol(Vector3(12.9, 8.4, 0.8), Vector3(0.6, 0.85, 0.5), "ijzer", "klink")
	v.T = t

static func _hekstuk(v: D.Vat) -> void:
	_hekvorm(v, -5.75, 6, "lat")
	v.doos(Vector3(7.6, 6.9, 0), Vector3(0.80, 6.9, 0.80), "room", "post", {"rond": 0.18, "toon": 1})

static func _plas(v: D.Vat, i: int) -> void:
	var f := func(q: Vector3) -> float:
		var a := atan2(q.z, q.x)
		var r := Vector2(q.x / 8.6, q.z / 7.0).length() - (1.0 + 0.10 * sin(a * 3.0 + 0.6) + 0.06 * sin(a * 5.0))
		return Vector2(maxf(r * 5.0, 0.0), maxf(absf(q.y) - 0.10, 0.0)).length() * 0.7 - 0.06
	v.eigen(Vector3(0, 0.1, 0), f, 10.5, "water", "plas", {"kl": func(q: Vector3, _n: Vector3) -> Variant:
		var d := (q.x - 1.0 + i * 1.3) * 0.8 - q.z * 1.1
		if absf(d) < 0.55 and absf(q.x) < 4.6 or absf(d - 2.0) < 0.25 and absf(q.x) < 3.0: return -2
		return 1 if Vector2(q.x / 8.6, q.z / 7.0).length() > 0.82 else 0})

## Met krijt op de stenen, zonder cijfers. Geen omlijning: het is geen ding.
static func _hinkelbaan() -> Art.Plaat:
	var b := 76
	var h := 112
	var img := Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
	var krijt := [Color("#6F9FD2"), Color("#8DB6DF"), Color("#E3879F"), Color("#EDA5B6")]      # blauw en roze: wit zie je niet op lichte stenen
	var vakken: Array = []                                 # [midden, rij, halve breedte]
	var y := 0.0
	for r in [1, 1, 2, 1, 2, 1]:
		if r == 1: vakken.append([0.0, y, 11.0])
		else: for k: float in [-11.5, 11.5]: vakken.append([k, y, 11.0])
		y += 1.0
	for py in h:
		for px in b:
			var t := (h - 4 - py) / 15.6                   # welke rij; naar achteren wordt alles wat smaller
			var s := 1.0 - 0.022 * t
			var x := (px - b * 0.5 + 0.5) / s + sin(py * 0.21) * 0.5
			var af := 9.0
			var k := 0
			for q: Array in vakken:
				var dx: float = absf(x - q[0]) - q[2]
				var dy: float = (absf(t - q[1] - 0.5) - 0.5) * 15.6
				var d: float = absf(maxf(dx, dy))
				if d < af:
					af = d
					k = 2 if q[0] != 0.0 else 0
			var maan: float = absf(Vector2(x / 15.0, (t - 6.0) * 15.6 / 11.0).length() - 1.0) * 11.0 if t > 6.0 else 9.0      # bovenaan een halve maan
			if maan < af:
				af = maan
				k = 2
			if af < 1.05 and Ruis.punt(px, py, 3) > 0.16 and Ruis.vlek(px, py, 5.0, 8) > 0.22: img.set_pixel(px, py, krijt[k + (0 if Ruis.punt(px, py, 9) < 0.7 else 1)])
	return Art.Plaat.new(img, -b / 2, -h + 4)
