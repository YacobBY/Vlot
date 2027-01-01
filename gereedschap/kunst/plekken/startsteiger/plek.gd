# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/loketten/basis.gd"
## De start van de grote race (Tenzij, groep 7, verhaal 3), recht van voren gezien, vroeg op een heldere ochtend. Je staat op de steiger en de rivier loopt van je af, naar twee dorpen in de
## verte: rode daken links, blauwe rechts, want die varen tegen elkaar. In het water, naar verhalen/uitgeschreven/tenzij-3.md: jouw badkuip, de band van Raaf (rond
## als een O) en de plank van Otter.
## Voor het verhaal:
##   vlag, vlagraaf      worden nat met zet_beeld("vlag", "vlag#nat", true). Jouw vlag is wit: daar komt de naam van je boot op.
##   bootraaf            is de hele band, achter Raaf; bootraaf_voor is de voorkant, voor hem. Beweeg ze samen (met vlagraaf).
##   knoop               het touw tussen de twee boten; eerst "niets", zet_beeld("knoop", "knoop") legt het
##   badkuip#om0, #om1   het bad ligt ondersteboven in het water, met regel 1 op de bodem; badkuip#onder0, #onder1: iemand tilt het op, en je kijkt eronder. Haal dan `vlag` weg.
##   spat, golf, plons   het water van regel 212 (Raaf spat op jouw vlag, en het water slaat terug op de zijne) en van de sprong aan het eind; eerst "niets", speel ze als beeldjes: spat#0 tot spat#3
##   vlag#zakdoek0, 1    de zakdoek van Puntkomma als nieuwe vlag
##   soldaatje, tomaat, raket     wat je in hoofdstukje 1 aan het loket rijmde; eerst "niets": soldaatje#staat, #groet, #valt; zet_beeld("tomaat", "tomaat", true); raket#staat, #sist, #vliegt
##   voor de hal         badkuip#kar en #kareend (jouw bad op een karretje), schilderij#klein en #groot (de oprichters in hun boot): losse platen voor hoofdstukje 1 in de loketten, zie hal.gd
##   bord2#half          het bordje klapt om (tak-tak-tak)
##   fles                de fles uit 0-de-rivier.md; eerst "niets", zet_beeld("fles", "fles", true), en laat hem wegdrijven
##   avond               de race eindigt waar hij begon: de maan komt op, en er branden lampjes. `streep` kan dan weg: er is er geen
##   maten.gd   waar alles staat     rivier.gd   lucht, dorpen, oevers, water, palen, steiger     los.gd   de boten, de tribune en alles wat verder los is     hal.gd   het schilderij en het karretje     rijen.gd   water en planken
## Het doek, de andere kleuren en basis.gd komen uit plekken/loketten.
const M := preload("maten.gd")
const Rivier := preload("rivier.gd")
const Los := preload("los.gd")
const Hal := preload("hal.gd")

func _nul() -> Vector2i: return Vector2i(135, M.DEK)

func gegevens() -> Dictionary:
	return {
		"naam": "De startsteiger", "gebied": "regelrecht", "geluid": "water", "grond": "hout", "avond": true,
		"vloer": [_v(12, 348), _v(258, 348), _v(258, 336), _v(206, 336), _v(206, 302), _v(62, 302), _v(62, 340), _v(12, 344)],
		"staan": {
			"speler": _sta(148, 326, 2), "maatje": _sta(92, 332, 1),
			"reiger": _op(244, 177, M.STOEL.y + 1, 3), "raaf": _op(44, 243, M.RAAF.y - 2, 0), "otter": _op(243, 247, M.OTTER.y + 1, 3),
			"in_bad": _op(122, 255, M.BAD.y - 2, 0), "voorin_bad": _op(150, 256, M.BAD.y - 3, 0), "drijft": _op(116, 222, 222, 0)},
		"eigen_zit": ["reiger", "raaf", "otter", "in_bad", "voorin_bad", "drijft"],
		"uitgangen": [{"id": "stad", "naar": "sluiskade", "vlak": [0, 300, 40, 56], "loop": _v(66, 340), "richting": "links", "binnen": _v(92, 332)}],
		"grapjes": [
			# er zat al iemand in het bad
			{"id": "badkuip", "ding": "badkuip", "vlak": [96, 232, 78, 44], "geluid": "plons", "doet": [{"beeld": "badkuip#eend0", "ms": 400}, {"beeld": "badkuip#eend1", "ms": 400}, {"beeld": "badkuip#eend0", "ms": 400}, {"deeltjes": "druppel", "aantal": 3}, {"beeld": "badkuip#0", "ms": 100}],
				"derde": [{"beeld": "badkuip#eend0", "ms": 300}, {"beeld": "badkuip#eenden1", "ms": 400}, {"beeld": "badkuip#eenden0", "ms": 400}, {"beeld": "badkuip#eenden1", "ms": 400}, {"deeltjes": "druppel", "aantal": 5}, {"beeld": "badkuip#0", "ms": 100}]},
			{"id": "bootraaf", "ding": "bootraaf", "vlak": [4, 218, 82, 32], "geluid": "boing", "doet": [{"hop": 5}, {"hop": 3}, {"deeltjes": "druppel", "aantal": 3}]},
			{"id": "boototter", "ding": "boototter", "vlak": [180, 214, 88, 40], "geluid": "klop", "doet": [{"beeld": "boototter#wiebel", "ms": 260}, {"beeld": "boototter#0", "ms": 200}, {"beeld": "boototter#wiebel", "ms": 260}, {"deeltjes": "stof", "aantal": 2}, {"beeld": "boototter#0", "ms": 100}]},
			{"id": "tribune", "ding": "tribune", "vlak": [0, 124, 58, 82], "geluid": "juich", "doet": [{"beeld": "tribune#juicht", "ms": 200}, {"beeld": "tribune#0", "ms": 180}, {"beeld": "tribune#juicht", "ms": 200}, {"beeld": "tribune#1", "ms": 180}, {"beeld": "tribune#juicht", "ms": 300}, {"deeltjes": "ster", "aantal": 4}, {"beeld": "tribune#0", "ms": 100}]},
			{"id": "megafoon", "ding": "megafoon", "vlak": [214, 288, 46, 44], "geluid": "toeter", "doet": [{"beeld": "megafoon#toetert", "ms": 500}, {"beeld": "megafoon", "ms": 120}, {"beeld": "megafoon#toetert", "ms": 300}, {"deeltjes": "noot", "aantal": 3}, {"beeld": "megafoon", "ms": 100}]},
			# een boei duikt onder als je kijkt
			{"id": "boeien", "ding": "boeien", "vlak": [100, 168, 40, 36], "geluid": "plons", "doet": [{"beeld": "boeien#weg", "ms": 800}, {"deeltjes": "druppel", "aantal": 3}, {"beeld": "boeien#0", "ms": 100}]},
			{"id": "molen", "ding": "wieken", "vlak": [204, 88, 36, 40], "geluid": "wind", "doet": [{"beeld": "wieken#2", "ms": 90}, {"beeld": "wieken#0", "ms": 90}, {"beeld": "wieken#2", "ms": 90}, {"beeld": "wieken#0", "ms": 90}, {"beeld": "wieken#3", "ms": 90}, {"beeld": "wieken#0", "ms": 100}]},
			{"id": "lantaarn", "ding": "lantaarn", "vlak": [172, 262, 36, 34], "geluid": "klik", "doet": [{"beeld": "lantaarn#aan", "ms": 600}, {"geluid": "klik"}, {"beeld": "lantaarn#uit", "ms": 160}, {"beeld": "lantaarn#aan", "ms": 500}, {"beeld": "lantaarn#uit", "ms": 100}]},
			{"id": "touw", "ding": "touw", "vlak": [0, 288, 44, 52], "geluid": "touw", "doet": [{"hop": 5}, {"schud": 1}]}],
		"verstop": [_verstop("bij_het_touw", 70, 338, "touw"), _verstop("bij_de_kist", 206, 340, "megafoon"), _verstop("midden", 128, 312), _verstop("bij_de_paal", 180, 304), _verstop("links", 80, 308)],
	}

func bouw() -> void:
	maat(270, 360, _nul())
	tint = Vector3(0.45, 0.50, 0.80)
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(Rivier.hemel(x, y, avond))
	if avond: for s: Array in Rivier.sterren(2, 88, 11): punt(s[0], s[1], Color("#FFF3D8"), s[2])
	wolk(40, 40, 54, 3)
	wolk(120, 22, 30, 5)
	wolk(236, 58, 40, 8)
	na_grond(_schilder)
	var ver := {"ver": true}
	_los("wieken", M.MOLEN, Los.wieken, _reeks(4), ver)
	_lus("wieken", range(4), 340)
	_los("glans", Vector2i(0, 0), Los.glans, _reeks(4), ver)
	_lus("glans", range(4), 420)
	_los("maanlicht", Vector2i(0, 0), niets, _reeks(4), ver)                            # overdag is er niets te zien; in de avond ligt er een baan maanlicht op het water
	_lus("maanlicht", range(4), 420)
	_los("slingers", Vector2i(135, 60), Los.slingers, _reeks(3), ver)
	_lus("slingers", range(3), 360)
	_los("boeien", Vector2i(135, 190), Los.boeien, _reeks(4).merged({"weg": {"weg": 1}}), ver)
	_lus("boeien", range(4), 440)
	_los("bord1", Los.midden(M.DOEK), Los.spandoek, {"": {}}, ver)
	_los("streep", Vector2i(136, M.LINT), Los.streep, {"": {}}, ver)
	_straks("fles", M.FLES, Los.fles, _reeks(2), ver)
	dingen[-1]["ms"] = 540
	_los("tribune", M.TRIBUNE, Los.tribune, _reeks(2).merged({"juicht": {"stand": "juicht"}}))
	_lus("tribune", range(2), 520)
	_los("stoel", M.STOEL, Los.stoel)
	_los("bootraaf", M.RAAF, Los.band, _reeks(2), {"rij": M.RAAF.y - 8})
	_los("bootraaf_voor", M.RAAF, Los.band, {"0": {"deel": "voor"}, "1": {"deel": "voor", "beeld": 1}})
	_lus("bootraaf_voor", range(2), 700)
	_los("boototter", M.OTTER, Los.plank, _reeks(2).merged({"wiebel": {"stand": "wiebel"}}))
	_los("badkuip", M.BAD, Los.badkuip, _reeks(2).merged({"eend0": {"stand": "eend"}, "eend1": {"stand": "eend", "beeld": 1}, "eenden0": {"stand": "eenden"}, "eenden1": {"stand": "eenden", "beeld": 1}}))
	for k in 2:
		platen["badkuip#om%d" % k] = Los.bad_om({"beeld": k})
		platen["badkuip#onder%d" % k] = Los.bad_onder({"beeld": k})
	platen["badkuip#kar"] = Hal.kar()
	platen["badkuip#kareend"] = Hal.kar({"eend": true})
	platen["schilderij#klein"] = Hal.schilderij({"maat": 0.34})
	platen["schilderij#groot"] = Hal.schilderij()
	_los("vlag", M.MAST, Los.vlag, {"droog0": {}, "droog1": {"beeld": 1}, "nat0": {"nat": true}, "nat1": {"nat": true, "beeld": 1}, "zakdoek0": {"stof": "zakdoek"}, "zakdoek1": {"stof": "zakdoek", "beeld": 1}}, {"rij": M.BAD.y + 1})
	_lus("vlag", ["droog0", "droog1"], 620)
	_los("vlagraaf", M.SPRIET, Los.vlagraaf, {"droog0": {}, "droog1": {"beeld": 1}, "nat0": {"nat": true}, "nat1": {"nat": true, "beeld": 1}}, {"rij": M.RAAF.y - 7})
	_lus("vlagraaf", ["droog0", "droog1"], 700)
	_straks("knoop", Vector2i(88, 250), Los.knoop, {"": {}}, {"rij": M.BAD.y + 2})
	for q: Array in [["bootraaf", 700], ["boototter", 560], ["badkuip", 620]]: _lus(q[0], range(2), q[1])
	for x: int in [14, 92, 184, 258]: _los("paal_%d" % x, Vector2i(x, M.DEK), Los.paal, {"": {"x": x}}, {"rij": M.DEK + 2})
	_los("lantaarn", M.LAMP, Los.lantaarn, {"uit": {}, "aan": {"aan": true}}, {"rij": M.DEK + 3})
	# de avond: lampen in de knoppen van de startpoort, de stormlamp, en lichtjes in de dorpen en tussen de vlaggetjes
	for q: Array in [[Vector2i(M.PAAL_L.x, M.PAALTOP - 3), 92], [Vector2i(M.PAAL_R.x, M.PAALTOP - 3), 92], [M.LAMP + Vector2i(0, -8), 88], [Vector2i(104, 127), 30], [Vector2i(236, 128), 30], [Vector2i(20, 64), 34], [Vector2i(252, 66), 34]]: lichtjes.append([q[0], q[1], Palet.LICHT_D])
	platen["lantaarn@avond"] = nachtplaat(platen["lantaarn#aan"], M.LAMP)
	platen["lantaarn#aan@avond"] = platen["lantaarn@avond"]
	dingen[-1]["avond"] = "lantaarn@avond"
	for k in 3: platen["slingers#%d@avond" % k] = nachtplaat(Los.slingers({"beeld": k, "lampjes": true}), Vector2i(135, 60))
	for k in 4: platen["maanlicht#%d@avond" % k] = Los.glans({"beeld": k, "maan": true})
	for d in dingen: if d.id in ["slingers", "maanlicht"]: d["avond"] = d.id + "#0@avond"
	for nr: int in [2, 3]: _los("bord%d" % nr, Los.midden(M.BORD2 if nr == 2 else M.BORD3), Los.bordje, {"": {"nr": nr}, "half": {"nr": nr, "half": true}}, {"rij": M.DEK + 3})
	_straks("soldaatje", M.SOLDAAT, Los.soldaatje, {"staat": {}, "groet": {"stand": "groet"}, "valt": {"stand": "valt"}}, {"rij": M.BAD.y + 2})
	_straks("tomaat", M.TOMAAT, Los.tomaat, _reeks(2), {"rij": M.BAD.y - 1})
	dingen[-1]["ms"] = 620
	_straks("raket", M.RAKET, Los.raket, {"staat": {}, "sist": {"stand": "sist"}, "vliegt": {"stand": "vliegt"}})
	_straks("golf", Vector2i(88, 262), Los.golf, _reeks(4), {"rij": M.BAD.y + 3})
	_straks("spat", Vector2i(136, 200), Los.spat, _reeks(4), {"rij": M.BAD.y + 4})
	_straks("plons", M.PLONS, Los.plons, _reeks(5))
	for d in dingen: if d.id in ["golf", "spat", "plons"]: d["ms"] = 110
	_los("touw", M.TOUW, Los.touw)
	_los("megafoon", M.TOETER, Los.megafoon, {"": {}, "toetert": {"stand": "toetert"}})
	_schrijf("bord1", M.DOEK)
	_schrijf("bord2", M.BORD2)
	_schrijf("bord3", M.BORD3)
	_schrijf("badkuip", [M.BAD.x - 26, M.BAD.y - 16, M.BAD.x - 4, M.BAD.y - 10])
	_schrijf("vlag", [M.MAST.x + 3, M.MAST.y - 8, M.MAST.x + 27, M.MAST.y + 7])
	_schrijf("bootraaf_voor", [M.RAAF.x - 9, M.RAAF.y - 15, M.RAAF.x + 9, M.RAAF.y])      # hier past een O, in wit
	for q: Array in [[M.TOUW.x - 18, M.TOUW.y - 2, 40], [M.TOETER.x - 16, M.TOETER.y - 4, 34]]: _bezet(q[0], q[1], q[2])

## Waar op een bord letters passen, in pixels van het beeld: [links, boven, breed, hoog]. Komt als `schrijfvak` bij het ding in plek.json; in het spel: Opschrift.hang_in(wereld, Rect2(...), tekst).
func _schrijf(id_: String, q: Array) -> void:
	for d in dingen: if d.id == id_: d["schrijfvak"] = [q[0], q[1], q[2] - q[0], q[3] - q[1]]

func bouw_boven() -> void:
	maat(270, BOVEN)
	for y in h: for x in b: _kl[y * b + x] = Art.rgb(Rivier.hemel(x, y - BOVEN, avond))
	if avond: for s: Array in Rivier.sterren(2, BOVEN, 23): punt(s[0], s[1], Color("#FFF3D8"), s[2])
	wolk(206, 74, 62, 12)
	wolk(70, 40, 40, 2)

func _schilder() -> void:
	var nevel := Color("#F6E4CE") if not avond else Color("#8C80B0")
	for q: Array in [[Rivier.ver(M.BOVEN, avond), 0.30], [Rivier.dichtbij(M.BOVEN, avond), 0.0]]:
		var img: Image = q[0].klaar(func(x: int, y: int) -> float: return Rivier.licht(x, y - M.BOVEN))
		for y in h: for x in b:
			var k := img.get_pixel(x, y + M.BOVEN)
			if k.a < 0.5: continue
			if q[1] > 0.0 and not k in Palet.GLOEI: k = k.lerp(nevel, q[1])
			_kl[y * b + x] = Art.rgb(k)
			_laag[y * b + x] = GROND
