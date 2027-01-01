# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## De tuin achter het huis van Das, als het schemert (verhaal 1, hoofdstukje 4). De gewone plaat is de schemering; `avond` is het donker erna.
## Van achter naar voren: veel lucht met de haan waar de maan hoort, de heuvel en het dorp, het witte hekje in een hoek, links het schuurtje, rechts het bloembed, in het midden de vijver.
const Tex := preload("res://plekken/dorpstuin/texturen.gd")
const Kleur := preload("res://plekken/dashuis/kleur.gd")
const Licht := preload("res://texturen/licht.gd")
const O := Vector2i(135, 148)

const VIJVER := [51, 50]
const STRAAL := 25
const HEMEL := Vector2i(196, 50)                 ## hier hoort de maan
const SCHEMER := Vector3(0.95, 0.85, 0.90)       ## zo kleurt het lage licht alles wat niet zelf licht geeft
const LUCHT_S := [Color("#7F8ACB"), Color("#9399D0"), Color("#ADA9D6"), Color("#C9B9D9"), Color("#E3C6D2"), Color("#F6D3C4"), Color("#FFE0B6")]
const LUCHT_N := [Color("#272E62"), Color("#313A72"), Color("#3E4783"), Color("#505692"), Color("#67679F"), Color("#837AA9"), Color("#A28FB2")]

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func b_(naam: String, rij: Array) -> Array: return rij.map(func(q): return {"beeld": "%s#%d" % [naam, q[0]], "ms": q[1]})

func gegevens() -> Dictionary:
	return {
		"naam": "De tuin van Das", "gebied": "dorp", "geluid": "krekels", "avond": true,
		"vloer": [v(14, 268), v(64, 268), v(84, 290), v(110, 300), v(137, 303), v(166, 300), v(196, 288), v(214, 270), v(232, 266), v(262, 282), v(262, 346), v(12, 346)],
		"staan": {"speler": v(104, 334) + [1], "maatje": v(160, 332) + [2], "das": v(232, 290) + [3], "schuur": v(28, 298) + [0], "kant": v(190, 297) + [0]},
		"eigen_zit": ["kant"],
		"uitgangen": [
			{"id": "huis", "naar": "dashuis", "vlak": [0, 262, 34, 70], "loop": v(24, 300), "richting": "links"},
			{"id": "plein", "naar": "dorpsplein", "vlak": [236, 262, 34, 48], "loop": v(250, 300), "richting": "rechts"}],
		"grapjes": [
			{"id": "kikker", "ding": "kikker", "geluid": "kwaak", "doet": b_("kikker", [[2, 420], [0, 200], [2, 420], [1, 180], [0, 100]]),
				"derde": [{"geluid": "boing"}] + b_("kikker", [[3, 420]]) + [{"geluid": "plons"}] + b_("kikker", [[0, 240], [1, 200], [2, 600], [0, 100]])},
			{"id": "vogel", "ding": "vogel", "vlak": [72, 124, 36, 32], "geluid": "vleugels", "doet": b_("vogel", [[2, 130], [3, 130], [2, 130], [3, 130], [2, 130], [0, 260]]) + [{"geluid": "noot"}] + b_("vogel", [[1, 300], [0, 160], [1, 400], [0, 100]])},
			{"id": "schuurdeur", "ding": "schuurdeur", "geluid": "knars", "doet": b_("schuurdeur", [[1, 700], [2, 800], [1, 300], [0, 100]]),
				"derde": [{"geluid": "knars"}] + b_("schuurdeur", [[1, 400], [2, 500]]) + [{"geluid": "klik"}] + b_("schuurdeur", [[3, 1500], [2, 260], [0, 100]])},
			{"id": "gieter", "ding": "gieter", "geluid": "druppel", "doet": b_("gieter", [[1, 220], [2, 220], [1, 220], [2, 220], [1, 220], [3, 1400], [0, 100]])},
			{"id": "molshoop", "ding": "molshoop", "geluid": "rommel", "doet": b_("molshoop", [[1, 200], [0, 160], [1, 200], [2, 1000], [1, 200], [0, 100]]),
				"derde": b_("molshoop", [[1, 200], [0, 160], [1, 200], [3, 1500], [1, 200], [0, 100]])}],
		"verstop": [
			{"id": "bij_ton", "x": v(62, 274)[0], "z": v(62, 274)[1], "y": 0, "achter": ""},
			{"id": "bij_perk", "x": v(222, 268)[0], "z": v(222, 268)[1], "y": 0, "achter": ""},
			{"id": "voor_links", "x": v(40, 330)[0], "z": v(40, 330)[1], "y": 0, "achter": ""},
			{"id": "voor_rechts", "x": v(230, 334)[0], "z": v(230, 334)[1], "y": 0, "achter": ""}],
	}

func los(ding_id: String, naam: String, px: float, py: float, beeld := 1, op := {}) -> void:
	var w := v(px, py)
	ding(ding_id, naam, w[0], w[1], beeld, {"als": ding_id}.merged(op, true))

func vast(naam: String, px: float, py: float, op := {}) -> void:
	var w := v(px, py)
	zet(naam, w[0], w[1], op)

## Iets dat zelf licht geeft: 's avonds blijft het zoals het is.
func _licht() -> void: dingen[-1]["avond"] = dingen[-1]["beeld"][0]

func bouw() -> void:
	maat(270, 360, O)
	tint = Vector3(0.42, 0.49, 0.80)
	# --- ver weg
	lucht(LUCHT_S, 140, {"avond": LUCHT_N})
	var nk := Color("#F0CFCF") if not avond else Color("#7E78A8")
	_sluier(58, 96, 84)
	_sluier(150, 112, 60)
	_sluier(30, 62, 46)
	verte("bergen", 128, 30, {"nevel": 0.55, "zaad": 9, "schuif": 60, "nevelkleur": nk})
	verte("heuvels/ver", 130, 30, {"nevel": 0.30, "zaad": 14, "nevelkleur": nk})
	verte("heuvels/velden", 137, 30, {"zaad": 6, "nevel": 0.12, "schuif": 10, "nevelkleur": nk})
	verte("huizen/toren", 135, 28, {"zaad": 11, "schuif": 10, "nevel": 0.06, "nevelkleur": nk})
	verte("bos", 142, 13, {"zaad": 5, "schuif": 40})
	# --- de grond
	grond("gras", 134, {"golf": 2.0})
	vlak(vak(0, 0, 200, 200), "gras/kort", {"rafel": 0.5})
	pad([v(-10, 306), v(46, 298), v(108, 316), v(176, 314), v(236, 300), v(290, 318)], 15, "eigen/pad")
	pad([v(44, 298), v(62, 272), v(70, 252)], 11, "eigen/pad")
	var vijver := ovaal(VIJVER[0], VIJVER[1], STRAAL, STRAAL)
	vlak(ovaal(VIJVER[0], VIJVER[1], STRAAL + 5, STRAAL + 5).ruw(1.5), "gras/bos", {"rafel": 0.6})
	water(vijver, {"diep": 5, "soort": "eigen/vijver", "oever": ""})
	strooi(["spriet", "spriet_hoog", "pol"], overal(), 190, {"op": ["gras"]})
	strooi(["madelief_klein", "boterbloem", "madelief"], overal(), 20, {"op": ["gras"], "groep": 3})
	strooi(["blad_oranje", "blad_geel", "blad_rood", "blad_goud"], overal(), 40, {"op": ["gras", "eigen"]})
	# --- achter het hek
	vast("loofboom", 252, 166, {"p": {"zaad": 3, "maat": 0.86, "kleur": "herfst"}, "schaduw": false})
	vast("populier", 20, 158, {"p": {"maat": 0.86}, "schaduw": false})
	vast("populier", 44, 152, {"p": {"maat": 0.70, "zaad": 4}, "schaduw": false})
	vast("struik", 176, 158, {"p": {"zaad": 7, "maat": 0.6}, "schaduw": false})
	# --- het hekje, in een hoek
	zet("hekje", 1, 0, {"p": {"lang": 82}, "blok": false, "los": false})
	zet("hekje", 0, 1, {"p": {"lang": 46, "om": true}, "blok": false, "los": false})
	# --- links het schuurtje
	zet("schuurtje", 13, 60, {"los": false})
	ding("schuurdeur", "schuurdeur", 24, 60, 4, {"lus": false, "d": 8, "blok": false, "schaduw": false})
	zet("regenton", 31, 75, {"los": false})
	# --- de vijver
	zet("steenrand", VIJVER[0], VIJVER[1], {"p": {"straal": STRAAL}, "blok": [VIJVER[0] - STRAAL - 2, VIJVER[1] - STRAAL - 2, VIJVER[0] + STRAAL + 2, VIJVER[1] + STRAAL + 2], "spiegel": false, "los": false, "schaduw": false})
	for q in [[33, 55, 4.6, ""], [37, 63, 3.4, "roze"], [43, 68, 3.0, ""], [58, 32, 3.4, "wit"]]: zet("lelie", q[0], q[1], {"y": -2.5, "p": {"maat": q[2], "bloem": q[3]}, "schaduw": false, "spiegel": false, "blok": false})
	ding("kikker", "lelieblad", 69, 42, 4, {"als": "kikker", "lus": false, "y": -2.5, "blok": false, "d": -6})
	ding("vis", "vis", VIJVER[0], VIJVER[1], 4, {"y": -2.5, "ms": 420, "blok": false})
	ding("vos", "kringen", VIJVER[0], VIJVER[1], 4, {"als": "vos", "y": -2.5, "ms": 260, "blok": false})
	zet("riet", 30, 39, {"p": {"zaad": 2, "hoog": 13, "n": 12}, "y": -1, "blok": false, "los": false})
	# --- rechts het bloembed
	zet("perk", 61, 13, {"p": {"b": 38, "d": 15}, "los": false})
	for q in [["asterpol", 46, 16, 2], ["lavendel", 50, 10, 3], ["asterpol", 53, 18, 1], ["tulpen", 69, 11, 4], ["asterpol", 70, 18, 4], ["lavendel", 76, 15, 5]]: zet(q[0], q[1], q[2], {"y": 3, "d": 6, "p": {"zaad": q[3]}, "blok": false, "los": false})
	ding("roos", "roos", 61, 14, 1, {"y": 3, "d": 8, "blok": false})
	ding("doos", "doos", 61, 14, 1, {"y": 3, "d": 8, "blok": false})
	ding("vogel", "vogeltje", 1, 24, 4, {"als": "vogel", "lus": false, "y": 14, "blok": false, "d": 2})
	# --- vooraan: de bloem (of het ding met het lontje), het mutsje, de gieter, de molshoop
	los("bloem", "bloem", 62, 330, 1, {"blok": false})
	los("boem", "boem", 62, 330, 3, {"ms": 170, "blok": false})
	los("muts", "muts", 198, 340, 1, {"blok": false})
	los("gieter", "gieter", 158, 200, 4, {"lus": false, "blok": false})
	los("molshoop", "molshoop", 240, 328, 4, {"lus": false})
	# --- de lucht
	ding("maan", "maan", v(HEMEL.x, HEMEL.y)[0], v(HEMEL.x, HEMEL.y)[1], 1, {"ver": true, "blok": false})
	_licht()
	ding("haan_lucht", "haan", v(HEMEL.x, HEMEL.y)[0], v(HEMEL.x, HEMEL.y)[1], 4, {"als": "haan_lucht", "ver": true, "lus": false, "blok": false})
	_licht()
	for i in 4:
		los("vuurvlieg%d" % i, "vuurvlieg", [90, 206, 150, 28][i], [200, 250, 300, 268][i], 6, {"als": "vuurvlieg", "ms": [420, 380, 460, 400][i], "d": 30, "blok": false})
		_licht()
	vooraan("gras_voor", -12, 367, {"zaad": 2, "breed": 24})
	vooraan("gras_voor", 214, 368, {"zaad": 6, "breed": 24})
	# --- licht
	lichtje(27, 49, 15, 56)
	lichtje(34, 50, 0, 62)
	if not avond: Licht.schijn(self, 32, 50, 40, {"kleur": Palet.LICHT_D, "sterk": 0.30})

## Een dunne wolk, roze van onderen, zoals ze er aan het eind van de dag hangen.
func _sluier(x: int, y: int, breed: int) -> void:
	var licht := Color("#FBDCD0") if not avond else Color("#6F6BA4")
	var onder := Color("#F2B9B4") if not avond else Color("#5B5A96")
	for laag in 3:
		var w: float = breed * float([0.62, 1.0, 0.44][laag]) / 2.0
		var dx: float = breed * float([-0.12, 0.0, 0.2][laag])
		for py in range(-2, 3):
			for px in range(-int(w), int(w) + 1):
				var q := Vector2(px / w, py / (2.4 if laag == 1 else 1.7))
				if q.length() > 1.0: continue
				if absf(q.x) > 0.7 and (px + py) % 2: continue
				punt(x + int(dx) + px, y - 4 + laag * 4 + py, licht if py < 1 else onder, 0.85)

# ------------------------------------------------------------------ het lage licht

static func _schemer(c: int) -> int: return Art._donker(c, SCHEMER)

func maak_af() -> Image:
	var img := super()
	if avond: return img
	var gloei := Kleur.gloei()
	for i in b * h: if _laag[i] != LUCHT and not gloei.has(_kl[i]): _kl[i] = _schemer(_kl[i])
	return _naar_image()

func naar_voren(vloer: Array, avond_ = null) -> void:
	super(vloer, avond_)
	var gloei := Kleur.gloei()
	for n: String in platen:
		if "@" in n or n.begins_with("maan") or n.begins_with("haan") or n.begins_with("vuurvlieg"): continue
		var oud: Art.Plaat = platen[n]
		var img: Image = oud.img.duplicate()
		for y in img.get_height():
			for x in img.get_width():
				var k := img.get_pixel(x, y)
				if k.a == 0.0 or gloei.has(Art.rgb(k)): continue
				var c := _schemer(Art.rgb(k))
				img.set_pixel(x, y, Color8(c >> 16 & 255, c >> 8 & 255, c & 255, k.a8))
		platen[n] = Art.Plaat.new(img, oud.dx, oud.dy)
	Kleur.minder(self)

func bouw_boven() -> void:
	maat(270, BOVEN)
	lucht([Color("#5F6BB2"), Color("#6D79BD"), LUCHT_S[0]], BOVEN, {"avond": [Color("#1B2150"), Color("#212859"), LUCHT_N[0]]})
