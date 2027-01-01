# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De waslijntuin (Los, verhaal 2, hoofdstukje 4): een achtertuin in de winter. Aan de lijn hangt wat er op het bordje staat: een vent, plat en verontwaardigd, of een vest waar een heel
## groot beest in past. Rechts het huis met ijspegels aan de goot, erachter de schutting en het dorp, en links een sneeuwpop die nog geen gezicht heeft.
## Aan de lijn hangen ook een `rok`, een `sok` (sok#1 en sok#2: een teen door een gat) en een `muts`, allemaal stijf bevroren.
## Van de lijn af (die beginnen als `niets`): `vestberg` ligt over drie bulten (lus), `vest_kat` en `vest_das` lopen erin rond (lus), en `vestpak` is opgevouwen.
## vent#1 tot vent#3 praat en schudt zijn vuist, vent#5 en vent#6 rilt, vent#7 is over de lijn geslagen.
## In de sneeuw staan pootafdrukken die te groot zijn om een kuil te lijken. `vent` en `vest` hangen op dezelfde plek; `knijpers` horen bij allebei. Waar alles staat: maten.gd.
const M := preload("maten.gd")
const Doek := preload("res://plekken/torenhal/doek.gd")

static func heel(px: float, py: float) -> Array: return M.heel(px, py)
static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De tuin met de waslijn", "gebied": "dorp", "geluid": "winter", "avond": false,
		"vloer": [[104, 262], [140, 236], [196, 222], [236, 222], [262, 240], [262, 346], [90, 346], [92, 300]].map(func(q): return heel(q[0], q[1])),
		"staan": {"speler": heel(128, 316) + [1], "maatje": heel(178, 334) + [3], "deur": heel(232, 268) + [3], "onder_lijn": heel(118, 274) + [1], "midden": heel(168, 286) + [3], "bij_pop": heel(106, 330) + [2]},
		"eigen_zit": ["onder_lijn", "midden", "bij_pop"],
		"uitgangen": [{"id": "deur", "naar": "dorpsplein", "vlak": [232, 126, 38, 76], "loop": heel(240, 236), "richting": "deur"}],
		"grapjes": [
			{"id": "sok", "ding": "sok", "vlak": [43, 122, 24, 44], "geluid": "plop", "doet": b_("sok", [[1, 300], [2, 160], [1, 160], [2, 160], [1, 300], [0, 100]])},
			{"id": "vent", "ding": "vent", "vlak": [86, 72, 56, 112], "geluid": "wapper", "doet": b_("vent", [[1, 220], [3, 220], [2, 260], [3, 220], [1, 240], [0, 100]])},
			{"id": "vest", "ding": "vest", "vlak": [70, 128, 88, 74], "geluid": "wapper", "doet": b_("vest", [[1, 200], [2, 120], [3, 200], [2, 120], [1, 200], [0, 100]])},
			{"id": "sneeuwpop", "ding": "sneeuwpop", "vlak": [34, 214, 64, 102], "geluid": "plof", "doet": [{"schud": 2}, {"deeltjes": "sneeuw"}, {"wacht": 240}, {"schud": 1}]},
			{"id": "ijspegels", "ding": "ijspegels", "vlak": [176, 88, 56, 36], "geluid": "tinkel", "doet": b_("ijspegels", [[1, 160], [2, 160], [1, 160], [0, 120], [3, 260], [0, 100]])},
			{"id": "mand", "ding": "mand", "geluid": "plof", "doet": [{"hop": 5}, {"deeltjes": "sneeuw"}, {"hop": 2}]},
			{"id": "kat", "ding": "kat", "vlak": [0, 150, 40, 44], "geluid": "miauw", "doet": b_("kat", [[1, 380], [2, 700], [3, 130], [2, 400], [4, 500], [2, 300], [3, 130], [1, 220]]) + [{"beeld": "niets", "ms": 100}]},
			{"id": "vogel", "ding": "vogel", "vlak": [12, 98, 38, 36], "geluid": "tjilp", "doet": b_("vogel", [[1, 300], [2, 260], [1, 160], [2, 420]]) + [{"deeltjes": "noot"}] + b_("vogel", [[3, 120], [4, 120], [3, 120], [0, 100]]),
				"derde": [{"geluid": "vleugels"}] + b_("vogel", [[3, 110], [4, 110], [3, 110]]) + [{"schuif": [60, -70], "ms": 700}, {"weg": true}, {"wacht": 1300}, {"terug": true}] + b_("vogel", [[1, 300], [0, 100]])}],
		"verstop": [
			{"id": "bij_mand", "x": heel(196, 272)[0], "z": heel(196, 272)[1], "y": 0, "achter": "mand"},
			{"id": "bij_pop", "x": heel(104, 300)[0], "z": heel(104, 300)[1], "y": 0, "achter": ""},
			{"id": "bij_deur", "x": heel(246, 240)[0], "z": heel(246, 240)[1], "y": 0, "achter": ""},
			{"id": "voor_rechts", "x": heel(240, 330)[0], "z": heel(240, 330)[1], "y": 0, "achter": ""}],
	}

const LUCHT_W := [Color("#9CC7EA"), Color("#ACD0EE"), Color("#BDDAF1"), Color("#CFE4F4"), Color("#E0ECF5"), Color("#EFF2F4"), Color("#FBF4EC")]

func bouw_boven() -> void:
	maat(270, BOVEN, M.O + Vector2i(0, BOVEN))
	var rij: Array = [LUCHT_W[0], Color("#8FBEE6"), Color("#82B4E1"), Color("#76AADC")]
	for y in BOVEN: for x in b:
		var t := (BOVEN - 1 - y) / 38.0
		var i := int(t)
		var rest := t - i
		if (rest > 0.86 and (x + y) % 2 == 0) or (rest > 0.72 and y % 2 == 0 and x % 4 == (y / 2 % 2) * 2): i += 1
		punt(x, y, rij[mini(i, 3)])
	wolk(66, BOVEN - 38, 52, 6)
	wolk(176, BOVEN - 76, 36, 3)
	var q := _plaat("huis_", {})                                  # de nok van het dak steekt er nog net in
	_plak(q.img, o.x + q.dx, o.y + q.dy, SPUL)

func los(ding_id: String, naam: String, q: Vector2, beeld := 1, op := {}) -> void:
	var w := heel(q.x, q.y)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

## Iets dat plat aan de lijn hangt: het voetpunt is een pixel, en `voor` zegt voor welke rij van de grond het hangt.
func aan_lijn(ding_id: String, x: float, beeld := 1, op := {}) -> void:
	var y := roundi(M.lijn_y(x))
	var w := M.v(x, y)
	ding(ding_id, ding_id, w[0], w[1], beeld, {"als": ding_id, "y": 0, "d": 236 - y, "blok": false, "schaduw": false}.merged(op, true))

func bouw() -> void:
	Doek.glad = true
	maat(270, 360, M.O)
	lucht(LUCHT_W, M.EINDER + 4, {"zon": Vector2i(150, 36)})
	wolk(74, 30, 54, 2)
	wolk(20, 62, 30, 7)
	wolk(128, 78, 26, 5)
	verte("bergen", 110, 26, {"nevel": 0.50, "zaad": 9, "schuif": 46})
	verte("heuvels/sneeuw", 116, 24, {"zaad": 8, "schuif": 30})
	verte("eigen/dorp", 124, 34, {"zaad": 6, "schuif": 7})
	_toren(66, 122)
	# --- de sneeuw
	grond("sneeuw", M.EINDER - 2, {"golf": 2.0})
	vlak(strook([heel(238, 214), heel(214, 246), heel(176, 280), heel(150, 330), heel(138, 380)], 19).ruw(3.0), "sneeuw/pad", {"rafel": 0.6})
	na_grond(_poten)
	strooi(["glinster"], overal(), 26, {"op": ["sneeuw"]})
	strooi(["dor_klein", "kei_sneeuw"], overal(), 12, {"op": ["sneeuw"], "zaad": 5})
	# --- het huis, de schutting, de paal en de lijn
	zet("schutting", 0, 0, {"los": false, "blok": [M.HOEK.x - 2, M.HOEK.y, M.HOEK.x + 3, 116], "d": -2})
	zet("huis_", 0, 0, {"los": false, "blok": [M.HOEK.x, M.HOEK.y - 20, 96, M.HOEK.y + 6]})
	zet("huislicht", 0, 0, {"y": 0, "los": false, "blok": false, "d": 1})
	ding("ijspegels", "pegels", 0, 0, 4, {"als": "ijspegels", "y": 0, "lus": false, "blok": false, "schaduw": false, "d": 2})
	var w := heel(M.PAAL.x, M.PAAL.y)
	zet("paal_", w[0], w[1], {"los": false})
	zet("lijn", 0, 0, {"y": 0, "d": 200, "los": false, "blok": false})
	# --- aan de lijn
	aan_lijn("sok", M.SOK, 3, {"lus": false})
	aan_lijn("muts", M.MUTS)
	var r_ := M.v(M.ROK, roundi(M.lijn_l(M.ROK)))
	ding("rok", "rok", r_[0], r_[1], 1, {"als": "rok", "y": 0, "d": 236 - roundi(M.lijn_l(M.ROK)), "blok": false, "schaduw": false})
	aan_lijn("vest", M.HANG, 4, {"ms": 420})
	aan_lijn("vent", M.HANG, 8, {"ms": 620})
	dingen[-1]["beeld"] = ["vent#0", "vent#4"]                     # hij bungelt; 1 tot 3 is praten, 5 en 6 rillen, 7 over de lijn
	aan_lijn("knijpers", M.HANG, 1, {"d": 238 - roundi(M.lijn_y(M.HANG))})
	# --- op de grond
	los("sneeuwpop", "sneeuwpop", Vector2(58, 312), 2, {"lus": false, "schaduw": false})
	los("mand", "mand_", Vector2(184, 250))
	los("kat", "kat", Vector2(19, 231), 5, {"y": 30, "lus": false, "blok": false, "schaduw": false, "d": -6})
	los("vogel", "vogel", Vector2(M.PAAL.x, M.PAAL.y), 5, {"lus": false, "y": 64, "d": 4, "blok": false, "schaduw": false})
	ding("rook", "rook", 55, 1, 4, {"y": M.MUUR + 31, "ms": 380, "blok": false, "schaduw": false})
	ding("schitter", "schitter", 0, 0, 4, {"y": 0, "ms": 420, "ver": true})
	los("vestberg", "vestberg", Vector2(146, 318), 3, {"ms": 380, "blok": false, "schaduw": false})
	for wie: String in ["kat", "das"]: los("vest_" + wie, "tent", Vector2(150, 318), 2, {"p": {"wie": wie}, "ms": 260, "blok": false, "schaduw": false})
	los("vestpak", "vestpak", Vector2(140, 300), 1, {"lus": false, "blok": false, "schaduw": false})
	# --- vooraan
	vooraan("voorhoop", 16, 370, {"breed": 96, "hoog": 30, "zaad": 3})
	vooraan("voorhoop", 262, 372, {"breed": 84, "hoog": 30, "zaad": 8})
	beeldje("niets", "niets")
	for d in dingen: if d.id in ["kat", "vestpak", "vestberg", "vest_kat", "vest_das"]: d.merge({"plaat": "niets", "beeld": ["niets"], "lus": false}, true)

## De toren van het plein, van ver.
func _toren(x0: int, voet: int) -> void:
	for y in range(voet - 46, voet):
		for x in range(x0 - 9, x0 + 10): punt(x, y, Color("#F1E2CB") if x > x0 - 2 else Color("#D9C7BC"))
	for j in 20:                                                  # het dak
		var half := 12 - j * 12 / 20
		for x in range(x0 - half, x0 + half + 1): punt(x, voet - 47 - j, Palet.SNEEUW[0] if x > x0 - 2 else Palet.SNEEUW[2])
	for q: Array in [[4, 50], [5, 50], [6, 50], [4, 51], [5, 51], [1, 58], [2, 58], [-6, 53], [-5, 53]]: punt(x0 + q[0], voet - q[1], Palet.BLAUW[3])
	for j in 3: punt(x0, voet - 68 - j, Palet.GEEL[3])
	for y in range(-5, 6): for x in range(-5, 6):                     # de klok
		var r := Vector2(x, y).length()
		if r < 5.3: punt(x0 + x + 2, voet - 36 + y, Palet.GEEL[3] if r > 4.1 else Palet.WITHOUT[0])
	for q: Array in [[0, 0], [0, -1], [0, -2], [1, 0], [2, 1]]: punt(x0 + 2 + q[0], voet - 36 + q[1], Color("#4A3F47"))
	for y in range(voet - 24, voet - 13): for x in range(x0 + 1, x0 + 7): punt(x, y, Color("#6B6480"))         # een open raam, en daar hangt iets uit
	for j in 15: for x in range(x0 + 2, x0 + 6): punt(x, voet - 20 + j, Color("#A3B6D3") if j % 5 < 3 else Color("#C6D4E8"))
	for x in range(x0 + 1, x0 + 7): punt(x, voet - 8, Color("#F0BE4A"))

## Pootafdrukken in de sneeuw: een kussen en vier tenen, zo groot als een egel. Ze komen van onder de schutting en gaan het beeld uit.
func _poten() -> void:
	for y in range(238, 254): for x in range(40, 170):              # de schaduw van wie er hangt: er zit lucht onder zijn voeten
		var d := Vector2((x + 0.5 - 104.0) / 50.0, (y + 0.5 - 245.0) / 6.4).length()
		if d < 1.0 and (d < 0.84 or (x + y) % 2): punt(x, y, Color("#C9CBE8"), 0.85)
	for q: Array in [[150, 218, 0.92], [194, 218, 0.95], [146, 270, 1.02], [204, 296, 1.06], [150, 312, 1.10], [214, 344, 1.14]]:
		var c := Vector2(q[0], q[1])
		var m: float = q[2]
		for v: Array in [[-2.8, -1.2, 8.6, 5.6], [5.8, 7.4, 3.5, 2.1], [9.9, 3.9, 3.8, 2.3], [10.9, -0.9, 3.8, 2.2], [8.2, -5.4, 3.4, 2.0]]:
			var p := c + Vector2(v[0], v[1]) * m
			var rx: float = v[2] * m
			var ry: float = v[3] * m
			for y in range(floori(p.y - ry) - 2, ceili(p.y + ry) + 3):
				for x in range(floori(p.x - rx) - 2, ceili(p.x + rx) + 3):
					var d := Vector2((x + 0.5 - p.x) / rx, (y + 0.5 - p.y) / ry)
					if d.length() <= 1.0: punt(x, y, Palet.SNEEUW[5].lerp(Palet.SNEEUW[4], 0.4) if d.y < -0.30 else (Palet.SNEEUW[4] if d.y < 0.35 else Palet.SNEEUW[3]))
					elif d.y > 0.5 and Vector2(d.x, (y - 0.5 - p.y) / ry).length() <= 1.0: punt(x, y, Color.WHITE)
