# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De zomerstoep (Los, verhaal 4, hoofdstukje 1 en 2): een straatje in de zomer, recht van voren. Alle ramen staan open, er staat een ijskar, en de stoep is van grote tegels.
## Een van die tegels is Punt (`tegelpunt`, rij 3, recht voor je: maten.gd). In `staan` staat het midden van elke tegel (tegel_<rij>_<kolom>), zodat het spel weet waar het kind op tikt.
## tegelpunt#4 is hoe hij ligt voor je hem vindt (alleen het eind van zijn sjaal steekt uit), tegelpunt#3 is half egel en half tegel.
## Beginnen als `niets`: `zegelpunt` (Punt als losse postzegel; #3 en #4 dwarrelt hij), `briefpunt` (een grote brief met Punt als zegel, het midden is leeg), `ijsje` (van Vos, op staplek
## `vos`; ijsje#1 heeft nog een bol) en `bol` (die ligt boven op Punt).
## `tegels` is de hele stoep als los ding; in de achtergrond ligt dezelfde stoep, zonder het lichte vak van Punt.
const M := preload("maten.gd")
const Gevels := preload("gevels.gd")
const Spul := preload("spul.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")
const Hal := preload("res://plekken/torenhal/spul.gd")

static func _v(px: float, py: float) -> Array:
	var s := py - M.NUL.y
	var q := (px - M.NUL.x) / 2.0
	return [snappedf((s + q) / 2.0, 0.01), snappedf((s - q) / 2.0, 0.01)]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q: Array) -> Dictionary: return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	var staan := {}
	var zit := ["midden", "bij_bus", "bij_ijs", "slak", "vos"]
	for q: Array in [["speler", 70, 326, 1], ["maatje", 172, 334, 3], ["bij_bus", 196, 262, 1], ["bij_ijs", 110, 262, 2], ["midden", 126, 322, 0], ["slak", 176, 300, 0], ["vos", 204, 304, 3], ["deur", 128, 232, 0]]: staan[q[0]] = _v(q[1], q[2]) + [q[3]]
	for k in range(1, 5):
		for j in range(-4, 6):
			var p := M.op(k, j, 0.5, 0.5)
			if p.x < 12 or p.x > 258: continue
			staan["tegel_%d_%d" % [k, j]] = _v(p.x, p.y) + [0]
			zit.append("tegel_%d_%d" % [k, j])
	return {
		"naam": "De stoep in de zomer", "gebied": "dorp", "geluid": "straat", "grond": "steen", "avond": false,
		"vloer": [[100, 224], [206, 224], [212, 256], [262, 262], [262, 344], [8, 344], [8, 276], [98, 270]].map(func(q: Array) -> Array: return _v(q[0], q[1])),
		"staan": staan, "eigen_zit": zit,
		"uitgangen": [{"id": "straat", "naar": "dorpskermis", "vlak": [230, 262, 40, 84], "loop": _v(250, 300), "richting": "rechts"}],
		"grapjes": [
			{"id": "ijskar", "ding": "ijskar", "vlak": [8, 142, 90, 112], "geluid": "belletje", "doet": b_("ijskar", [[1, 260], [2, 900], [1, 200], [0, 100]]),
				"derde": b_("ijskar", [[1, 400], [2, 500], [1, 200]]) + [{"geluid": "piep"}] + b_("ijskar", [[3, 1100], [1, 160], [0, 100]])},
			{"id": "brievenbus", "ding": "brievenbus", "vlak": [210, 184, 38, 64], "geluid": "luikje_open", "doet": b_("brievenbus", [[1, 700], [0, 160], [1, 240], [0, 100]])},
			{"id": "kat", "ding": "kat", "vlak": [214, 100, 42, 50], "geluid": "miauw", "doet": b_("kat", [[2, 500], [3, 900], [2, 300], [0, 100]])},
			{"id": "dekbed", "ding": "dekbed", "vlak": [112, 100, 50, 44], "geluid": "wapper", "doet": b_("dekbed", [[1, 130], [2, 130], [1, 130], [2, 130], [0, 100]]) + [{"deeltjes": "stof"}]},
			{"id": "gordijn", "ding": "gordijn", "vlak": [14, 84, 48, 46], "geluid": "wapper", "doet": b_("gordijn", [[2, 200], [0, 160], [2, 200], [0, 100]])},
			{"id": "lossetegel", "ding": "lossetegel", "vlak": [158, 204, 48, 36], "geluid": "steentoon", "doet": b_("lossetegel", [[1, 260], [0, 160], [1, 200], [2, 900], [3, 130], [2, 700], [1, 180], [0, 100]])},
			{"id": "tegelpunt", "ding": "tegelpunt", "vlak": [100, 262, 70, 46], "geluid": "plop", "doet": b_("tegelpunt", [[1, 900], [0, 300], [2, 900], [0, 100]])}],
		"verstop": [
			{"id": "bij_ijskar", "x": _v(100, 284)[0], "z": _v(100, 284)[1], "y": 0, "achter": ""},
			{"id": "bij_bus", "x": _v(214, 268)[0], "z": _v(214, 268)[1], "y": 0, "achter": ""},
			{"id": "bij_deur", "x": _v(160, 236)[0], "z": _v(160, 236)[1], "y": 0, "achter": ""},
			{"id": "voor_links", "x": _v(30, 338)[0], "z": _v(30, 338)[1], "y": 0, "achter": ""}],
	}

const ZOMER := [Color("#7CBDEC"), Color("#8EC8F0"), Color("#A3D3F3"), Color("#BADFF5"), Color("#D1EAF4"), Color("#E6F2EC"), Color("#F6F4E0")]

func bouw_boven() -> void:
	maat(270, BOVEN)
	var rij: Array = [ZOMER[0], Color("#70B3E8"), Color("#64A9E3"), Color("#599EDD")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 38.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	wolk(188, BOVEN - 26, 62, 6)
	wolk(58, BOVEN - 70, 44, 3)

func _schilder(img: Image) -> void:
	for y in img.get_height(): for x in img.get_width():
		var c := img.get_pixel(x, y)
		if c.a > 0.5: punt(x, y, c)

func bouw() -> void:
	Doek.glad = true
	maat(270, 360, M.NUL)
	lucht(ZOMER, 150, {"zon": Vector2i(196, 24)})
	wolk(104, 24, 40, 2)
	wolk(258, 30, 26, 5)
	var d := Doek.new()
	for q: Array in [[88, 54, 17], [96, 72, 15], [186, 62, 17], [194, 80, 15], [180, 82, 14]]:           # bomen achter de huizen
		d.ovaal(q[0], q[1], q[2], q[2] * 0.94, Spul.R.GROEN, func(x: int, y: int) -> float: return 2.2 - (x - q[0]) * 0.05 + (y - q[1]) * 0.06 + (1.0 if Ruis.punt(x / 3, y / 3, 4) > 0.66 else 0.0), 1.2)
	Gevels.stoep(d, false)
	Gevels.schaduw(d, 42, 262, 52, 9)
	Gevels.schaduw(d, 218, 248, 21, 4.5)
	Gevels.links(d)
	Gevels.rechts(d)
	Gevels.midden(d)
	Gevels.stokroos(d, 94, 62, Spul.R.ROZE, 2)
	Gevels.stokroos(d, 190, 54, Spul.R.GOUD, 5)
	_schilder(d.klaar(func(_x: int, _y: int) -> float: return 0.0))
	# --- wat los is
	var t := Doek.new()
	Gevels.stoep(t, true)
	Gevels.schaduw(t, 42, 262, 52, 9)
	Gevels.schaduw(t, 218, 248, 21, 4.5)
	for y in range(0, 211): for x in range(0, 270): if y < 204 or d.vol(x, y) and _is_gevel(d, t, x, y): t._rij[y * 270 + x] = Doek.LEEG
	var vel: Art.Plaat = Hal.snij(t.klaar(func(_x: int, _y: int) -> float: return 0.0))
	_los("tegels", 1, func(_k: int) -> Art.Plaat: return vel, {"ver": true})
	_los("zwaluwen", 4, Spul.zwaluwen, {"ver": true, "ms": 260, "rij": [0, 1, 2, 3]})
	_los("gordijn", 4, Spul.gordijn, {"ver": true, "ms": 340, "rij": [0, 1, 2, 3]})
	_los("dekbed", 3, Spul.dekbed, {"ver": true})
	_los("kat", 4, Spul.kat, {"ver": true, "ms": 700, "rij": [0, 1]})
	_los("krijt", 1, Spul.krijt, {"ver": true})
	_los("brief", 1, Spul.brief, {"ver": true})
	_los("lossetegel", 4, Spul.lossetegel, {"ver": true})
	_los("tegelpunt", 5, Spul.tegelpunt, {"ver": true})
	_los("ijskar", 4, Spul.ijskar, {"voet": 262})
	_los("brievenbus", 2, Spul.brievenbus, {"voet": 248})
	var w := _v(92, 176)
	ding("vlinder", "vlinder", w[0], w[1], 4, {"ms": 140, "blok": false, "schaduw": false, "y": 0, "d": 60})
	vooraan("hortensia", 284, 374)
	_los("briefpunt", 3, Spul.briefpunt, {"voet": 300, "diep": 40})
	beeldje("niets", "niets")
	_los("zegelpunt", 5, Spul.zegelpunt, {"voet": 300, "diep": 41})
	_los("ijsje", 2, Spul.ijsje, {"voet": 306})
	_los("bol", 1, func(_k: int) -> Art.Plaat: return Spul.ijsje(2), {"voet": 302})
	for q in dingen: if q.id in ["briefpunt", "zegelpunt", "ijsje", "bol"]: q.merge({"plaat": "niets", "beeld": ["niets"]}, true)      # die komen pas later

## Hoort deze pixel bij een gevel of een stoepje, en niet bij de stoep?
func _is_gevel(d: Doek, t: Doek, x: int, y: int) -> bool: return d._rijen[d._rij[y * 270 + x]] != t._rijen[t._rij[y * 270 + x]] if t._rij[y * 270 + x] >= 0 else true

## Een los ding met zijn platen, die hun hoek in beeldpixels hebben. `voet`: de rij waarop het staat (voor de diepte); `rij`: deze beeldjes om de beurt.
func _los(id_: String, hoeveel: int, maak: Callable, op := {}) -> void:
	var w := voxel(M.NUL.x, op.get("voet", 300))
	var p := pixel(w.x, w.y)
	var namen: Array = []
	for i in hoeveel:
		var q: Art.Plaat = maak.call(i)
		platen["%s#%d" % [id_, i]] = Art.Plaat.new(q.img, q.dx - p.x, q.dy - p.y)
		namen.append("%s#%d" % [id_, i])
	var beeld: Array = op["rij"].map(func(i: int) -> String: return namen[i]) if op.has("rij") else [namen[0]]
	dingen.append({"id": id_, "plaat": namen[0], "x": w.x, "z": w.y, "y": 0, "d": op.get("diep", 0), "ver": op.get("ver", false), "beeld": beeld, "ms": op.get("ms", 300), "lus": beeld.size() > 1})
