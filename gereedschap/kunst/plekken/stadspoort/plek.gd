# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## De stadspoort van Regelrecht (Tenzij, groep 7), recht van voren gezien, midden op een zonnige dag. Rechts de ronde toren met de poort, links de stadsmuur met een heel groot leeg bord, waar het kind
## een zin op bouwt; ervoor een plein waar een rij kan staan. Achter de muur de daken van de stad, met een stadhuis waarvan de koepel op een stempel lijkt.
## Het weer is los: nu schijnt de zon. Laat het regenen met zet_beeld("regenwolk", "regenwolk"), zet_beeld("regen", "regen", true) en zet_beeld("plassen", "plassen", true), en haal `zon` en `parasol` weg.
## In de avond hangt er een maan waar de zon stond, branden er ramen in de stad, en is de lantaarn in de poort aan.
##   maten.gd   waar alles staat     plein.gd   lucht, stad, muur, toren, plein, licht     los.gd   de poort, het bord, de rij, het weer en alles wat verder los is
## Het doek, de kleuren en basis.gd komen uit plekken/loketten, de huizen uit plekken/letterpad/huis.gd.
const M := preload("maten.gd")
const Plein := preload("plein.gd")
const Los := preload("los.gd")

func _nul() -> Vector2i: return Vector2i(135, M.VLOER)

func gegevens() -> Dictionary:
	return {
		"naam": "De stadspoort", "gebied": "regelrecht", "geluid": "stad", "grond": "steen", "avond": true,
		"vloer": [_v(12, 348), _v(258, 348), _v(258, 262), _v(12, 262)],
		"staan": {
			"speler": _sta(140, 328, 1), "maatje": _sta(84, 334, 0),
			"rij1": _sta(160, 280, 0), "rij2": _sta(122, 281, 0), "rij3": _sta(84, 282, 0), "rij4": _sta(46, 283, 0),
			"in_de_poort": _sta(220, 246, 3), "wachter": _sta(251, 255, 3)},
		"eigen_zit": ["rij1", "rij2", "rij3", "rij4", "in_de_poort", "wachter"],
		"uitgangen": [
			{"id": "poort", "naar": "rechtstraat", "vlak": [192, 160, 56, 78], "loop": _v(220, 264), "richting": "achter", "binnen": _v(196, 292)},
			{"id": "rivier", "naar": "startsteiger", "vlak": [0, 312, 40, 46], "loop": _v(22, 336), "richting": "links", "binnen": _v(84, 334)}],
		"grapjes": [
			# er kijkt iemand door het luikje
			{"id": "luikje", "ding": "poort", "vlak": [222, 176, 36, 32], "geluid": "luikje_open", "doet": [{"beeld": "poort#kijkt", "ms": 1200}, {"geluid": "luikje_dicht"}, {"beeld": "poort#dicht", "ms": 100}],
				"derde": [{"beeld": "poort#kijkt", "ms": 500}, {"beeld": "poort#briefje", "ms": 1500}, {"geluid": "luikje_dicht"}, {"beeld": "poort#dicht", "ms": 100}]},
			{"id": "bel", "ding": "bel", "vlak": [202, 84, 36, 40], "geluid": "klok", "doet": [{"beeld": "bel#1", "ms": 260}, {"beeld": "bel#0", "ms": 140}, {"beeld": "bel#2", "ms": 260}, {"geluid": "klok"}, {"beeld": "bel#0", "ms": 140}, {"beeld": "bel#1", "ms": 260}, {"beeld": "bel#0", "ms": 100}]},
			{"id": "touw", "ding": "touw", "vlak": [0, 222, 172, 34], "geluid": "touw", "doet": [{"beeld": "touw#1", "ms": 160}, {"beeld": "touw#2", "ms": 160}, {"beeld": "touw#1", "ms": 160}, {"beeld": "touw#0", "ms": 100}]},
			{"id": "parasol", "ding": "parasol", "vlak": [202, 259, 68, 40], "geluid": "doek", "doet": [{"beeld": "parasol#1", "ms": 260}, {"beeld": "parasol#0", "ms": 260}, {"beeld": "parasol#1", "ms": 260}, {"beeld": "parasol#0", "ms": 100}]},
			{"id": "duif", "ding": "duif", "vlak": [12, 98, 36, 32], "geluid": "duif", "doet": [{"beeld": "duif#vliegt0", "ms": 110}, {"schuif": [6, -10], "ms": 200}, {"beeld": "duif#vliegt1", "ms": 110}, {"beeld": "duif#vliegt0", "ms": 110}, {"terug": true}, {"beeld": "duif#kijkt", "ms": 700}, {"beeld": "duif#zit", "ms": 100}]},
			# de slak gaat even naar binnen
			{"id": "slak", "ding": "slak", "vlak": [0, 268, 42, 34], "geluid": "plop", "doet": [{"beeld": "slak#in", "ms": 1100}, {"beeld": "slak#0", "ms": 100}]},
			{"id": "vlag", "ding": "vlag", "vlak": [152, 4, 36, 36], "geluid": "doek", "doet": [{"schud": 2}]}],
		"verstop": [_verstop("bij_de_parasol", 206, 338, "parasol"), _verstop("bij_de_poort", 182, 268), _verstop("bij_de_slak", 40, 312, "slak"), _verstop("midden", 120, 304), _verstop("rechts", 222, 300)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = Vector3(0.45, 0.50, 0.80)
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(Plein.hemel(x, y, avond))
	if avond: for s: Array in Plein.sterren(2, 96, 11): punt(s[0], s[1], Color("#FFF3D8"), s[2])
	wolk(30, 34, 44, 3)
	wolk(146, 24, 30, 5)
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("zon", M.ZON, Los.zon, _reeks(3), ver)
	_lus("zon", range(3), 520)
	_straks("regenwolk", Vector2i(135, 60), Los.regenwolk, {"": {}}, ver)
	_los("stad", Vector2i(0, 0), func(_p: Dictionary) -> Art.Plaat: return _stad(false), {"": {}}, ver)
	_los("vlag", M.VLAG, Los.vlag, _reeks(4), ver)
	_lus("vlag", range(4), 240)
	_los("bel", Vector2i(220, 122), Los.bel, _reeks(3), ver)
	_los("poort", Los.PVOET, Los.poort, {"dicht": {}, "open": {"stand": "open"}, "kijkt": {"stand": "kijkt"}, "briefje": {"stand": "briefje"}}, ver)
	_los("lantaarn", M.LAMP, Los.lantaarn, {"uit": {}, "aan": {"aan": true}}, ver)
	_los("bord1", Los.midden(M.BORD), Los.bord, {"": {}}, ver)
	_los("duif", M.DUIF, Los.duif, {"zit": {}, "kijkt": {"doet": "kijkt"}, "knikt": {"doet": "knikt"}, "vliegt0": {"doet": "vliegt0"}, "vliegt1": {"doet": "vliegt1"}}, ver)
	_lus("duif", ["zit", "zit", "kijkt", "zit", "knikt", "zit", "knikt", "zit", "zit", "kijkt", "kijkt"], 440)
	_straks("plassen", Vector2i(0, 0), Los.plassen, _reeks(4), ver)
	dingen[-1]["ms"] = 130
	verschoven("plassen", "plassen#0", Vector2i.ZERO)                                  # een plas die stil ligt: zo vraagt het spelletje Mits hem
	_los("touw", Vector2i(90, M.TOUWRIJ), Los.touw, _reeks(3).merged({"los": {"stand": "los"}}))
	_los("slak", M.SLAK, Los.slak, _reeks(2).merged({"in": {"stand": "in"}}))
	_lus("slak", range(2), 900)
	_los("parasol", M.PARASOL, Los.parasol, _reeks(2))
	_straks("regen", Vector2i(0, 0), Los.regen, {"0": {}}, {"rij": 900})
	for k in range(1, 4): verschoven("regen#%d" % k, "regen#0", Los.VAL * k)
	dingen[-1]["ms"] = 80
	_schrijf("bord1", M.BORD)
	# de avond: het lampje boven het bord, de lantaarn, en het licht uit de stad
	for q: Array in [[Vector2i(96, 150), 112], [M.LAMP, 96], [Vector2i(78, 112), 52], [Vector2i(150, 118), 34], [Vector2i(206, 264), 66]]: lichtjes.append([q[0], q[1], Palet.LICHT_D])
	platen["lantaarn@avond"] = nachtplaat(platen["lantaarn#aan"], M.LAMP)
	platen["lantaarn#aan@avond"] = platen["lantaarn@avond"]
	platen["poort#open@avond"] = nachtplaat(Los.poort({"stand": "open", "avond": true}), Los.PVOET)
	platen["stad@avond"] = nachtplaat(_stad(true), Vector2i(0, 0))
	for k in 3: platen["zon#%d@avond" % k] = Los.maan()
	for d in dingen: if d.id in ["lantaarn", "stad", "zon"]: d["avond"] = {"lantaarn": "lantaarn@avond", "stad": "stad@avond", "zon": "zon#0@avond"}[d.id]
	for q: Array in [[M.PARASOL.x - 8, M.PARASOL.y - 2, 16], [0, M.SLAK.y - 2, 34]]: _bezet(q[0], q[1], q[2])

## Waar op een bord letters passen, in pixels van het beeld: [links, boven, breed, hoog]. Komt als `schrijfvak` bij het ding in plek.json; in het spel: Opschrift.hang_in(wereld, Rect2(...), tekst).
func _schrijf(id_: String, q: Array) -> void:
	for d in dingen: if d.id == id_: d["schrijfvak"] = [q[0], q[1], q[2] - q[0], q[3] - q[1]]

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(Plein.hemel(x, y - BOVEN, avond))
	if avond: for s: Array in Plein.sterren(2, BOVEN, 23): punt(s[0], s[1], Color("#FFF3D8"), s[2])
	wolk(60, 70, 60, 12)
	wolk(214, 44, 44, 2)
	_plak(_voorkant(avond), 0, 0)

## Alles wat dichterbij is dan de lucht staat op een eigen plaat, zodat de regenwolken erachter kunnen hangen. Alleen het stuk boven de muur: de rest zit in de achtergrond.
func _stad(nacht: bool) -> Art.Plaat:
	var heel := _beeld(nacht)
	var img := heel.get_region(Rect2i(0, 0, 270, M.MUUR + 4))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)

static var _klaar := {}                       ## avond -> het hele beeld zonder de lucht; en wat dichtbij is apart, want dat is ook nodig voor wat erboven zit
func _voorkant(nacht: bool) -> Image:
	var k := "voor%s" % nacht
	if not _klaar.has(k): _klaar[k] = Plein.dichtbij(M.BOVEN, nacht).klaar(func(x: int, y: int) -> float: return Plein.licht(x, y - M.BOVEN))
	return _klaar[k]

func _beeld(nacht: bool) -> Image:
	if _klaar.has(nacht): return _klaar[nacht]
	var uit := Image.create_empty(270, 360, false, Image.FORMAT_RGBA8)
	var nevel := Color("#E6EBE6") if not nacht else Color("#8C80B0")
	for q: Array in [[Plein.ver(M.BOVEN, nacht).klaar(func(_x: int, _y: int) -> float: return 0.6), 0.24], [_voorkant(nacht), 0.0]]:
		var img: Image = q[0]
		for y in 360: for x in 270:
			var k := img.get_pixel(x, y + M.BOVEN)
			if k.a > 0.5: uit.set_pixel(x, y, k if k in Palet.GLOEI else k.lerp(nevel, q[1]))
	_klaar[nacht] = uit
	return uit

func _schilder() -> void:
	var img := _beeld(avond)
	for y in h: for x in b:
		var k := img.get_pixel(x, y)
		if k.a < 0.5: continue
		_kl[y * b + x] = Art.rgb(k)
		_laag[y * b + x] = GROND
